using MegaCrit.Sts2.Core.CardSelection;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Gold;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Events;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Runs;
using Sts2BalanceMod.Sts2BalanceModCode.Abstract;
using Sts2BalanceMod.Sts2BalanceModCode.Extensions;
using Sts2BalanceMod.Sts2BalanceModCode.Runtime;
using STS2RitsuLib.Interop.AutoRegistration;

namespace Sts2BalanceMod.Sts2BalanceModCode.Events;

/// <summary>
/// STS1-EVENT-09 - 老乞丐：支付金币后显露牧师身份，并允许移除一张牌。
/// 来源参考 ActsFromThePast.Acts.TheCity.Events.OldBeggar。
/// </summary>
[RegisterSharedEvent]
public sealed class OldBeggar : BalanceEventTemplate
{
  public override bool IsShared => false;
  private const int GoldCost = 75;
  protected override string PortraitFileName => "OldBeggar.png";

  public override EventAssetProfile AssetProfile => base.AssetProfile with
  {
    VfxScenePath = ModAssetPaths.EventVfx("old_beggar"),
  };

  public override void OnRoomEnter() => ClericRite.Enter(Node, Owner?.Gold >= GoldCost, true);

  protected override IEnumerable<DynamicVar> CanonicalVars =>
  [
    new IntVar("GoldCost", GoldCost),
  ];

  public override bool IsAllowed(IRunState runState) => runState.Players.All(p => p.Gold >= GoldCost);

  protected override IReadOnlyList<EventOption> GenerateInitialOptions()
  {
    Player? owner = Owner;
    if (owner == null)
      return [Option(Leave)];

    var options = new List<EventOption>();
    if (owner.Gold >= GoldCost)
    {
      options.Add(Option(GiveGold));
    }
    else
    {
      options.Add(new EventOption(this, null,
        $"{Id.Entry}.pages.INITIAL.options.GIVE_GOLD_LOCKED",
        []));
    }

    options.Add(Option(Leave));
    return options;
  }

  private async Task GiveGold()
  {
    Player? owner = Owner;
    if (owner == null)
    {
      SetEventFinished(PageDescription("LEAVE"));
      return;
    }

    await PlayerCmd.LoseGold(GoldCost, owner, GoldLossType.Spent);
    await ClericRite.Reveal(Node);
    SetEventState(PageDescription("GAVE_GOLD"),
    [
      Option(RemoveCard, "GAVE_GOLD"),
    ]);
  }

  private async Task RemoveCard()
  {
    Player? owner = Owner;
    if (owner == null)
    {
      SetEventFinished(PageDescription("LEAVE"));
      return;
    }

    await ClericRite.BeginPurification(Node);
    var prefs = new CardSelectorPrefs(CardSelectorPrefs.RemoveSelectionPrompt, 1);
    IEnumerable<CardModel> selectedCards = await CardSelectCmd.FromDeckForRemoval(owner, prefs);
    await CardPileCmd.RemoveFromDeck(selectedCards.ToList());
    ClericRite.FinishPurification(Node);
    SetEventFinished(PageDescription("REMOVE_CARD"));
  }

  private Task Leave()
  {
    ClericRite.Leave(Node);
    SetEventFinished(PageDescription("LEAVE"));
    return Task.CompletedTask;
  }
}
