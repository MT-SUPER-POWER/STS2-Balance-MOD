using MegaCrit.Sts2.Core.CardSelection;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Context;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Events;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Cards;
using MegaCrit.Sts2.Core.Random;
using MegaCrit.Sts2.Core.Rewards;
using MegaCrit.Sts2.Core.Saves;
using MegaCrit.Sts2.Core.ValueProps;
using Sts2BalanceMod.Sts2BalanceModCode.Abstract;
using Sts2BalanceMod.Sts2BalanceModCode.Minigames;
using Sts2BalanceMod.Sts2BalanceModCode.Runtime;
using STS2RitsuLib.Interop.AutoRegistration;

namespace Sts2BalanceMod.Sts2BalanceModCode.Events;

/// <summary>
/// STS1-EVENT-07 — 大转盘。事件决定结果，场景只负责表现。
/// 来源参考 ActsFromThePast.SharedEvents.WheelOfChange。
/// </summary>
[RegisterSharedEvent]
public sealed class WheelOfChange : BalanceEventTemplate
{
  public override bool IsShared => false;

  public override EventAssetProfile AssetProfile => base.AssetProfile with
  {
    VfxScenePath = ModAssetPaths.EventVfx("wheel_of_change"),
  };

  private const decimal HpLossPercent = 0.15M;

  protected override IEnumerable<DynamicVar> CanonicalVars =>
  [
    new IntVar("HpLoss", 0),
    new IntVar("GoldAmount", 0),
  ];

  public override void CalculateVars()
  {
    Player? owner = Owner;
    if (owner?.Creature == null)
      return;

    DynamicVars["HpLoss"].BaseValue = (int)(owner.Creature.MaxHp * HpLossPercent);
    DynamicVars["GoldAmount"].BaseValue = GetGoldAmount();
  }

  protected override IReadOnlyList<EventOption> GenerateInitialOptions() => [Option(Play)];

  private async Task Play()
  {
    Player? owner = Owner;
    if (owner == null)
      return;

    int result = Roll(Rng, owner.RunState.CurrentActIndex);
    if (LocalContext.IsMe(owner))
    {
      var settings = SaveManager.Instance.SettingsSave;
      float volume = settings.VolumeMaster * settings.VolumeSfx;
      await NMinigameOverlay.Play("wheel_of_change", Node, board =>
      {
        board.Call("configure", result, volume * volume);
        RandomForeseerEvents.WatchBoard(board, Id.Entry);
      });
    }
    ShowResult(result);
  }

  private int GetGoldAmount()
  {
    return Owner?.RunState.CurrentActIndex switch
    {
      0 => 100,
      1 => 200,
      _ => 300,
    };
  }

  internal static int Roll(Rng rng, int act)
  {
    for (int i = 0; i < act; i++)
      rng.NextInt(1);
    return rng.NextInt(Prizes.Length);
  }

  private static readonly string[] Prizes = ["GOLD", "RELIC", "HEAL", "CURSE", "REMOVE", "DAMAGE"];

  internal string PrizeKey(int result) => $"{Id.Entry}.pages.RESULT.options.PRIZE_{Prizes[result]}";

  private void ShowResult(int result)
  {

    RelicReward? reward = result == 1 ? new RelicReward(Owner!) : null;
    reward?.Populate();
    IEnumerable<IHoverTip> tips = result switch
    {
      1 => HoverTipFactory.FromRelic(reward!.Relic!),
      3 => HoverTipFactory.FromCardWithCardHoverTips<Decay>(),
      _ => []
    };
    var option = new EventOption(this, () => ApplyResult(result, reward),
      PrizeKey(result), tips);
    if (result == 5)
      option.ThatDoesDamage(DynamicVars["HpLoss"].BaseValue);
    SetEventState(PageDescription(Prizes[result]), [option]);
  }

  private async Task ApplyResult(int result, RelicReward? reward)
  {
    Player? owner = Owner;
    if (owner?.Creature == null)
      return;

    switch (result)
    {
      case 0:
        await PlayerCmd.GainGold(DynamicVars["GoldAmount"].IntValue, owner);
        break;
      case 1:
        await RewardsCmd.OfferCustom(owner, [reward!]);
        break;
      case 2:
        await CreatureCmd.Heal(owner.Creature, owner.Creature.MaxHp);
        break;
      case 3:
        await CardPileCmd.AddCurseToDeck<Decay>(owner);
        break;
      case 4:
        var prefs = new CardSelectorPrefs(CardSelectorPrefs.RemoveSelectionPrompt, 1);
        IEnumerable<CardModel> selectedCards = await CardSelectCmd.FromDeckForRemoval(owner, prefs);
        await CardPileCmd.RemoveFromDeck(selectedCards.ToList());
        break;
      default:
        await CreatureCmd.Damage(
          new ThrowingPlayerChoiceContext(),
          owner.Creature,
          DynamicVars["HpLoss"].BaseValue,
          ValueProp.Unblockable | ValueProp.Unpowered,
          null,
          null);
        SetEventFinished(PageDescription("DAMAGE_RESULT"));
        return;
    }

    SetEventFinished(PageDescription("LEAVE"));
  }
}
