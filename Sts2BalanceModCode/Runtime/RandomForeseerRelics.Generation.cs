using HarmonyLib;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Random;
using Sts2BalanceMod.Sts2BalanceModCode.Patches.Relics;
using Sts2BalanceMod.Sts2BalanceModCode.Relics;
using Invoker = System.Reflection.MethodInvoker;

namespace Sts2BalanceMod.Sts2BalanceModCode.Runtime;

internal sealed partial class RandomForeseerRelics
{
  private static Func<object, CardModel> _preview = null!;
  private static Func<object, Rng> _selection = null!;
  private static Func<IEnumerable<AbstractModel>, IEnumerable<AbstractModel>> _filter = null!;

  /// <summary>
  /// CardResultLocationMirrors.GetResultLocation — the predictor bypasses the patched game method.
  /// WARNING: Resolve the spoon only here, before exhaust hooks, using the simulator's selection stream.
  /// </summary>
  private void InstallSpoon()
  {
    var card = Require(PredictedCard);
    var sim = Require(Simulator);
    var target = Method(Require(Combat + "Mirrors.Cards.CardResultLocationMirrors"), "GetResultLocation", sim, card);
    if (!target.IsStatic || target.ReturnType != typeof(CardLocation))
      throw new MissingMethodException(target.Name);
    _preview = Read<CardModel>(card, "Preview");
    _selection = Read<Rng>(sim, "Rng.CombatCardSelection");
    _filter = Method(Require("RandomForeseer.Common.CompatibilityUtils"), "FilterHookListeners", typeof(IEnumerable<AbstractModel>))
        .CreateDelegate<Func<IEnumerable<AbstractModel>, IEnumerable<AbstractModel>>>();
    harmony.Patch(target, postfix: new HarmonyMethod(typeof(RandomForeseerRelics), nameof(SpoonPostfix)));
  }

  private static void SpoonPostfix(object __0, object __1, ref CardLocation __result)
  {
    if (StrangeSpoonPatch.EligibleSpoon(_preview(__1), __result) is { } spoon && _filter([spoon]).Any())
      StrangeSpoonPatch.TryDiscard(spoon, _selection(__0), ref __result);
  }

  private Func<IEnumerable<CardModel>, Player, int, Rng, IEnumerable<object>> Generator(string method) =>
      Method(Require(Combat + "Extensions.CombatCardGenerationExtensions"), method, typeof(IEnumerable<CardModel>),
          typeof(Player), typeof(int), typeof(Rng))
          .CreateDelegate<Func<IEnumerable<CardModel>, Player, int, Rng, IEnumerable<object>>>();

  private void InstallBranch() =>
      Register<DeadBranch>(Hooks + "Card.AfterCardExhaustedMirrors", context =>
      {
        var card = Read<CardModel>(context, "PreviewCard");
        var ethereal = Read<bool>(context, "CausedByEthereal");
        var sim = Read<object>(context, "Simulator");
        var rng = Read<Rng>(context, "Rng.CombatCardGeneration");
        var mutable = Read<CardModel>(Require(PredictedCard), "MutablePreview");
        var generate = Generator("GetForCombat");
        var add = Require(Simulator).GetMethods().Single(m => m.Name == "AddGeneratedCardToCombat" &&
            m.GetParameters() is [var c, var pile, var player, var position, { HasDefaultValue: true }] &&
            c.ParameterType == Require(PredictedCard) && pile.ParameterType == typeof(PileType) &&
            player.ParameterType == typeof(Player) && position.ParameterType == typeof(CardPilePosition));
        var kind = add.GetParameters()[4].DefaultValue;
        var insert = Invoker.Create(add);
        return (DeadBranch relic, object ctx) =>
        {
          if (card(ctx).Owner != relic.Owner || relic.DynamicVars.Cards.IntValue <= 0)
            return;
          foreach (var generated in generate(relic.Candidates(), relic.Owner, relic.DynamicVars.Cards.IntValue, rng(ctx)))
          {
            if (ethereal(ctx))
              mutable(generated).GiveSingleTurnRetain();
            insert.Invoke(sim(ctx), [generated, PileType.Hand, relic.Owner, CardPilePosition.Bottom, kind]);
          }
        };
      });

  private void InstallCodex() =>
      Register<NilrysCodex>(Hooks + "TurnEnd.BeforeFlushMirrors", context =>
      {
        var player = Read<Player>(context, "Player");
        var sim = Read<object>(context, "Simulator");
        var history = Read<object>(context, "History");
        var rng = Read<Rng>(context, "Rng.CombatCardGeneration");
        var generate = Generator("GetDistinctForCombat");
        var card = Require(PredictedCard);
        var upgrade = Invoker.Create(Method(Require(Simulator), "Upgrade", card));
        var offer = Invoker.Create(Method(Require(Combat + "Simulation.CombatPredictionHistory"),
            "CardGenerationOptions", typeof(IReadOnlyList<>).MakeGenericType(card)));
        return (NilrysCodex relic, object ctx) =>
        {
          if (player(ctx) != relic.Owner || relic.DynamicVars.Cards.IntValue <= 0)
            return;
          var choices = generate(relic.Candidates(), relic.Owner, relic.DynamicVars.Cards.IntValue, rng(ctx)).ToList();
          var typed = Array.CreateInstance(card, choices.Count);
          for (int i = 0; i < choices.Count; i++)
          {
            upgrade.Invoke(sim(ctx), choices[i]);
            typed.SetValue(choices[i], i);
          }
          // Choosing or skipping is still up to the player. Do not roll an insertion position.
          offer.Invoke(history(ctx), typed);
        };
      }, "BeforeFlushLateRegistry");
}
