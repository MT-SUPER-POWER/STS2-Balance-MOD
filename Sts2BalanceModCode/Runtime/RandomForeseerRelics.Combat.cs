using System.Reflection;
using System.Runtime.CompilerServices;
using MegaCrit.Sts2.Core.Combat;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Creatures;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Hooks;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.ValueProps;
using Sts2BalanceMod.Sts2BalanceModCode.Relics;

namespace Sts2BalanceMod.Sts2BalanceModCode.Runtime;

internal sealed partial class RandomForeseerRelics
{
  // Every simulator owns a StateStore. A relic may be a live listener, so never write its counters.
  private sealed class RelicState
  {
    public bool Used;
    public int? Shuffles;
    public OrangePill.Played? Played;
    public bool ReduceDamage;
  }

  // Weak keys keep this data scoped to one forecast, without emitting a call to RF's internal generic Get<T>.
  private static readonly ConditionalWeakTable<object, ConditionalWeakTable<RelicModel, RelicState>> States = new();

  private static Func<object, RelicModel, RelicState> StateFor(Type context)
  {
    var store = Read<object>(context, "StateStore");
    return (ctx, relic) => States.GetOrCreateValue(store(ctx)).GetOrCreateValue(relic);
  }

  private Action<object, Player, decimal> GainEnergy(Type context)
  {
    var sim = Read<object>(context, "Simulator");
    var gain = MethodInvoker.Create(Method(Require(Simulator), "GainEnergy", typeof(Player), typeof(decimal)));
    return (ctx, player, amount) => gain.Invoke(sim(ctx), player, amount);
  }

  private void InstallSundial() =>
      Register<Sundial>(Hooks + "Card.AfterShuffleMirrors", context =>
      {
        var player = Read<Player>(context, "Player");
        var stateFor = StateFor(context);
        var gain = GainEnergy(context);
        return (Sundial relic, object ctx) =>
        {
          if (relic.Owner != player(ctx))
            return;
          var state = stateFor(ctx, relic);
          state.Shuffles = relic.NextCount(state.Shuffles ?? relic.ShufflesSeen);
          if (state.Shuffles == 0)
            gain(ctx, relic.Owner, relic.DynamicVars.Energy.BaseValue);
        };
      });

  private void InstallKite() =>
      Register<HoveringKite>(Hooks + "Card.AfterCardDiscardedMirrors", context =>
      {
        var card = Read<CardModel>(context, "PreviewCard");
        var side = Read<CombatSide>(context, "State.CurrentSide");
        var stateFor = StateFor(context);
        var gain = GainEnergy(context);
        return (HoveringKite relic, object ctx) =>
        {
          if (relic.DiscardedThisTurn || card(ctx).Owner != relic.Owner || relic.Owner.Creature.Side != side(ctx))
            return;
          var state = stateFor(ctx, relic);
          if (state.Used)
            return;
          state.Used = true;
          gain(ctx, relic.Owner, relic.DynamicVars.Energy.BaseValue);
        };
      });

  private void InstallNecronomicon()
  {
    const string mirror = Hooks + "Card.ModifyCardPlayCountMirrors";
    var cost = MethodInvoker.Create(Method(Require(Combat + "Simulation.CombatPredictedCardExtensions"),
        "GetEnergyCostWithModifiers", Require(PredictedCard), Require(Simulator)));
    Register<Necronomicon>(mirror, context =>
    {
      var stateFor = StateFor(context);
      return (Necronomicon relic, object ctx) => { stateFor(ctx, relic).Used = true; };
    }, "AfterRegistry");
    Register<Necronomicon>(mirror, context =>
    {
      var count = Read<int>(context, "PlayCount");
      var card = Read<CardModel>(context, "Card.Preview");
      var predicted = Read<object>(context, "Card");
      var sim = Read<object>(context, "Simulator");
      var stateFor = StateFor(context);
      return (Necronomicon relic, object ctx) =>
      {
        var preview = card(ctx);
        int original = count(ctx);
        if (!relic.ReadyToRepeat || !relic.CanRepeat(preview) || stateFor(ctx, relic).Used)
          return original;

        int energy = preview.EnergyCost.CostsX ? preview.EnergyCost.GetResolved()
            : (int)cost.Invoke(null, predicted(ctx), sim(ctx))!;
        return energy >= relic.DynamicVars.Energy.IntValue ? original + relic.DynamicVars.Repeat.IntValue : original;
      };
    });
  }

  private void InstallPills()
  {
    Register<OrangePill>(Hooks + "Card.AfterCardPlayedMirrors", context =>
    {
      var play = Read<CardPlay>(context, "CardPlay");
      var stateFor = StateFor(context);
      var state = Read<object>(context, "State");
      var sim = Read<object>(context, "Simulator");
      var powers = MethodInvoker.Create(Method(Require(Combat + "Simulation.CombatPredictionState"), "GetPowers", typeof(Creature)));
      var remove = MethodInvoker.Create(Method(Require(Simulator), "RemovePower", typeof(PowerModel)));
      return (OrangePill relic, object ctx) =>
      {
        var card = play(ctx).Card;
        if (card.Owner != relic.Owner || OrangePill.ForType(card.Type) == OrangePill.Played.None)
          return;
        var local = stateFor(ctx, relic);
        local.Played = (local.Played ?? relic.PlayedThisTurn) | OrangePill.ForType(card.Type);
        if (local.Played != OrangePill.Played.All)
          return;
        local.Played = OrangePill.Played.None;
        var attached = (IEnumerable<PowerModel>)powers.Invoke(state(ctx), relic.Owner.Creature)!;
        foreach (var power in attached.Where(OrangePill.CanCleanse).ToList())
          remove.Invoke(sim(ctx), power);
      };
    });
    Register<OrangePill>(Hooks + "TurnEnd.BeforeSideTurnEndMirrors", context =>
    {
      var side = Read<CombatSide>(context, "Side");
      var stateFor = StateFor(context);
      return (OrangePill relic, object ctx) =>
      {
        if (side(ctx) == CombatSide.Player)
          stateFor(ctx, relic).Played = OrangePill.Played.None;
      };
    });
  }

  private void InstallCandle() =>
      Register<BlueCandle>(Hooks + "Card.AfterCardPlayedMirrors", context =>
      {
        var play = Read<CardPlay>(context, "CardPlay");
        var sim = Read<object>(context, "Simulator");
        var damage = MethodInvoker.Create(Method(Require(Simulator), "Damage", typeof(IReadOnlyList<Creature>),
            typeof(decimal), typeof(ValueProp), typeof(Creature), Require(PredictedCard), typeof(CardPlay), typeof(ModifyDamageHookType)));
        return (BlueCandle relic, object ctx) =>
        {
          var current = play(ctx);
          if (current.Player != relic.Owner || current.Card.Type != CardType.Curse)
            return;
          Creature[] targets = [relic.Owner.Creature];
          damage.Invoke(sim(ctx), [targets, relic.DynamicVars.HpLoss.BaseValue, ValueProp.Unblockable | ValueProp.Unpowered,
              null, null, current, ModifyDamageHookType.All]);
        };
      });
}
