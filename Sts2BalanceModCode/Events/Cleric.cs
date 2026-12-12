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
/// STS1-EVENT-05 — 牧师：提供付费治疗或付费删牌。
/// 来源参考 ActsFromThePast.Acts.Exordium.Events.Cleric。
/// </summary>
[RegisterSharedEvent]
public sealed class Cleric : BalanceEventTemplate
{
  public override bool IsShared => false;

  private const int HealCost = 35;
  private const int PurifyCost = 75;
  private const decimal HealPercent = 0.25M;

  public override EventAssetProfile AssetProfile => base.AssetProfile with
  {
    VfxScenePath = ModAssetPaths.EventVfx("cleric"),
  };

  private static bool CanPurify(Player owner) =>
    owner.Gold >= PurifyCost && owner.Deck.Cards.Any(c => c.IsRemovable);

  public override void OnRoomEnter() =>
    ClericRite.Enter(Node, Owner?.Gold >= HealCost, Owner is { } owner && CanPurify(owner));

  protected override IEnumerable<DynamicVar> CanonicalVars =>
  [
    new HealVar(0M),
    new IntVar("HealCost", HealCost),
    new IntVar("PurifyCost", PurifyCost),
  ];

  public override void CalculateVars()
  {
    Player? owner = Owner;
    if (owner?.Creature == null)
      return;

    DynamicVars.Heal.BaseValue = Math.Floor(owner.Creature.MaxHp * HealPercent);
  }

  protected override IReadOnlyList<EventOption> GenerateInitialOptions()
  {
    Player? owner = Owner;
    if (owner == null)
      return [Option(Leave)];

    var options = new List<EventOption>();

    if (owner.Gold >= HealCost)
      options.Add(Option(Heal));
    else
      options.Add(new EventOption(this, null,
        $"{Id.Entry}.pages.INITIAL.options.HEAL_LOCKED",
        []));

    if (CanPurify(owner))
      options.Add(Option(Purify));
    else
      options.Add(new EventOption(this, null,
        $"{Id.Entry}.pages.INITIAL.options.PURIFY_LOCKED",
        []));

    options.Add(Option(Leave));
    return options;
  }

  private async Task Heal()
  {
    Player? owner = Owner;
    if (owner?.Creature == null)
    {
      SetEventFinished(PageDescription("LEAVE"));
      return;
    }

    await PlayerCmd.LoseGold(HealCost, owner, GoldLossType.Spent);
    ClericRite.Heal(Node);
    await CreatureCmd.Heal(owner.Creature, DynamicVars.Heal.BaseValue);
    SetEventFinished(PageDescription("HEAL"));
  }

  private async Task Purify()
  {
    Player? owner = Owner;
    if (owner == null)
    {
      SetEventFinished(PageDescription("LEAVE"));
      return;
    }

    await PlayerCmd.LoseGold(PurifyCost, owner, GoldLossType.Spent);
    await ClericRite.BeginPurification(Node);
    var prefs = new CardSelectorPrefs(CardSelectorPrefs.RemoveSelectionPrompt, 1);
    IEnumerable<CardModel> selectedCards = await CardSelectCmd.FromDeckForRemoval(owner, prefs);
    await CardPileCmd.RemoveFromDeck(selectedCards.ToList());
    ClericRite.FinishPurification(Node);
    SetEventFinished(PageDescription("PURIFY"));
  }

  private Task Leave()
  {
    ClericRite.Leave(Node);
    SetEventFinished(PageDescription("LEAVE"));
    return Task.CompletedTask;
  }

  public override bool IsAllowed(IRunState runState) => runState.Players.All<Player>(p => p.Gold >= HealCost);
}
