using System.Linq.Expressions;
using System.Reflection;
using HarmonyLib;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Cards;
using Sts2BalanceMod.Sts2BalanceModCode.Cards;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

internal sealed partial class RandomForeseerCardPatch
{
  private void InstallOnPlay()
  {
    var context = RequireType(OnPlay + "CardOnPlayMirrorContext");
    InstallTyped(typeof(Handlers<,>), context, RequireGetter(context, "Simulator").ReturnType);
  }

  /// <summary>
  /// CardOnPlayInferrer.Infer inspects vanilla IL, missing Harmony changes and compound effects.
  /// WARNING: Keep the predictor's opt-out even when it returns null for an unsupported effect.
  /// Explicitly registered cards bypass this fallback in MethodMirrorRegistry.
  /// </summary>
  private static class Handlers<TContext, TSimulator>
  {
    private static readonly Dictionary<Type, Action<CardModel, TContext>> Overrides = [];
    private static Func<Type, bool> _allowed = null!;
    private static Func<TContext, TSimulator> _simulator = null!;

    public static void Install(RandomForeseerCardPatch api)
    {
      var infer = RequireStatic(api.RequireType(OnPlay + "Inference.CardOnPlayInferrer"), "Infer",
          typeof(Action<CardModel, TContext>), typeof(Type), typeof(MethodInfo));
      _allowed = RequireMethod(api.RequireType("RandomForeseer.Common.CompatibilityUtils"),
          "IsPredictionAllowedForType", typeof(Type)).CreateDelegate<Func<Type, bool>>();
      _simulator = RequireGetter(typeof(TContext), "Simulator").CreateDelegate<Func<TContext, TSimulator>>();
      Overrides.Clear();

      Action<CardModel, TContext> Mirror(string name) =>
          RequireMethod(api.RequireType(OnPlay + "GeneralCardMirrors"), name, typeof(CardModel), typeof(TContext))
              .CreateDelegate<Action<CardModel, TContext>>();

      if (api.Enabled("C30"))
        api.TryBind("Glow", () =>
        {
          var gain = Gain("GainStars");
          Action<CardModel, TContext> stars = (card, ctx) => gain(_simulator(ctx), card.Owner, card.DynamicVars.Stars.BaseValue);
          Overrides[typeof(Glow)] = stars + Mirror("GeneralOwnerDrawOnPlay");
        });
      if (api.Enabled("C20"))
        api.TryBind("Fuel", () =>
        {
          var gain = Gain("GainEnergy");
          Action<CardModel, TContext> energy = (card, ctx) => gain(_simulator(ctx), card.Owner, card.DynamicVars.Energy.BaseValue);
          Overrides[typeof(Fuel)] = energy + Mirror("GeneralOwnerDrawOnPlay");
        });
      if (api.Enabled("E14"))
        api.TryBind("Sorcery", () =>
        {
          var draw = Mirror("GeneralOwnerDrawOnPlay");
          Overrides[typeof(SorceryStrike)] = Mirror("GeneralAttackOnPlay") + draw;
          Overrides[typeof(SorceryDefend)] = Mirror("GeneralBlockOnPlay") + draw;
        });
      if (api.Enabled("C37"))
        api.TryBind("Fission", () => Overrides[typeof(Fission)] = FissionHandler());

      if (Overrides.Count == 0 && !api.Enabled("C11"))
        return;
      api.Patcher.Patch(infer, postfix: new HarmonyMethod(typeof(Handlers<TContext, TSimulator>), nameof(Postfix)));

      if (api.Enabled("C11"))
        api.TryBind("Grand Finale", () =>
        {
          // X determines cost only. GeneralAttackOnPlay would repeat damage X times.
          var attack = RequireMethod(api.RequireType(OnPlay + "CardOnPlayMirrorContextExtensions"),
              "AttackAllOpponents", typeof(TContext), typeof(int));
          var attackAll = attack.CreateDelegate<Action<TContext, int>>();
          int hits = (int)attack.GetParameters()[1].DefaultValue!;
          api.InstallTyped(typeof(Finale<,>), api.RequireType("RandomForeseer.Common.PredictedCard"), typeof(TSimulator));
          Overrides[typeof(GrandFinale)] = (_, ctx) => attackAll(ctx, hits);
        });
    }

    private static void Postfix(Type __0, ref Action<CardModel, TContext>? __result)
    {
      if (Overrides.TryGetValue(__0, out var play) && _allowed(__0))
        __result = play;
    }

    private static Action<TSimulator, Player, decimal> Gain(string name) =>
        RequireMethod(typeof(TSimulator), name, typeof(Player), typeof(decimal)).CreateDelegate<Action<TSimulator, Player, decimal>>();

    private static Action<CardModel, TContext> FissionHandler()
    {
      var context = Expression.Parameter(typeof(TContext));
      var queue = Expression.Property(Expression.Property(context, "OwnerState"), "OrbQueue");
      var orbs = Expression.Lambda<Func<TContext, IReadOnlyList<OrbModel>>>(
          Expression.Property(queue, "Orbs"), context).Compile();
      var orb = Expression.Parameter(typeof(OrbModel));
      var remove = Expression.Lambda<Func<TContext, OrbModel, bool>>(
          Expression.Call(queue, "Remove", null, orb), context, orb).Compile();
      var evoke = RequireMethod(typeof(TSimulator), "OrbEvokeNext", typeof(Player), typeof(int), typeof(bool))
          .CreateDelegate<Action<TSimulator, Player, int, bool>>();
      var gain = Gain("GainEnergy");
      var draw = BindDraw<TSimulator>();

      return (card, ctx) =>
      {
        var fission = (Fission)card;
        var simulator = _simulator(ctx);
        var queueOrbs = orbs(ctx);
        int count = queueOrbs.Count;
        if (count == 0)
          return;

        // EvokeNext(repeat: count) evokes the same orb repeatedly. Fission consumes each orb once.
        for (int i = 0; i < count && queueOrbs.Count > 0; i++)
        {
          if (card.IsUpgraded)
            evoke(simulator, card.Owner, 1, true);
          else
          {
            var first = queueOrbs[0];
            if (remove(ctx, first))
              first.RemoveInternal();
          }
        }
        gain(simulator, card.Owner, fission.EnergyFor(count));
        draw(simulator, card.Owner, fission.DrawFor(count), false);
      };
    }
  }
}
