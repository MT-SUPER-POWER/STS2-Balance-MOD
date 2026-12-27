using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Entities.Relics;
using MegaCrit.Sts2.Core.Factories;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.RelicPools;
using STS2RitsuLib.Interop.AutoRegistration;

namespace Sts2BalanceMod.Sts2BalanceModCode.Relics;

/// <summary>
/// STS1-RELIC-01 — 英雄宝典：每场战斗第一回合将一张随机能力牌加入手牌，本回合可免费打出。
/// 来源参考 ActsFromThePast.Relics.Enchiridion。
/// </summary>
[RegisterRelic(typeof(EventRelicPool), FullPublicEntry = "STS2_BALANCEMOD_ENCHIRIDION")]
public sealed class Enchiridion : BalanceRelicTemplate
{
  public override RelicRarity Rarity => RelicRarity.Event;

  protected override IEnumerable<DynamicVar> CanonicalVars => [new CardsVar(1)];

  public override async Task AfterPlayerTurnStart(PlayerChoiceContext choiceContext, Player player)
  {
    if (player != Owner || Owner.Creature?.CombatState?.RoundNumber != 1)
      return;

    Flash();

    var powerCards = Owner.Character.CardPool
      .GetUnlockedCards(Owner.UnlockState, Owner.RunState.CardMultiplayerConstraint)
      .Where(c => c.Type == CardType.Power)
      .ToList();

    var cards = CardFactory.GetDistinctForCombat(
      Owner, powerCards, DynamicVars.Cards.IntValue, Owner.RunState.Rng.CombatCardGeneration).ToList();
    foreach (var card in cards)
    {
      card.SetToFreeThisTurn();
      await CardPileCmd.AddGeneratedCardToCombat(card, PileType.Hand, Owner);
    }
  }
}
