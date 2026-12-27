using MegaCrit.Sts2.Core.Combat;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Creatures;
using MegaCrit.Sts2.Core.Entities.Powers;
using MegaCrit.Sts2.Core.Entities.Relics;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.Helpers;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Powers;
using MegaCrit.Sts2.Core.Models.RelicPools;
using MegaCrit.Sts2.Core.Rooms;
using STS2RitsuLib.Interop.AutoRegistration;

namespace Sts2BalanceMod.Sts2BalanceModCode.Relics;

// ======================== RELIC-02: 药丸 ========================

/// <summary>
/// 橙色药丸 — 你每在同一回合内打出攻击牌、技能牌、能力牌各一张，移除你身上的所有负面效果。
/// </summary>
[RegisterRelic(typeof(SharedRelicPool), FullPublicEntry = "STS2_BALANCEMOD_ORANGE_PILL")]
public sealed class OrangePill : BalanceRelicTemplate
{
  private bool _isActivating;
  [Flags]
  internal enum Played { None = 0, Attack = 1, Skill = 2, Power = 4, All = Attack | Skill | Power }

  internal Played PlayedThisTurn { get; private set; }

  internal static Played ForType(CardType type) => type switch
  {
    CardType.Attack => Played.Attack,
    CardType.Skill => Played.Skill,
    CardType.Power => Played.Power,
    _ => Played.None
  };

  internal static bool CanCleanse(PowerModel power) =>
      power.Type == PowerType.Debuff && power.Id != ModelDb.GetId<ChainsOfBindingPower>();

  public override string FlashSfx => "event:/sfx/ui/relic_activate_general";

  public override RelicRarity Rarity => RelicRarity.Shop;
  private bool IsActivating
  {
    get => _isActivating;
    set
    {
      AssertMutable();
      _isActivating = value;
    }
  }

  public override async Task AfterCardPlayed(PlayerChoiceContext choiceContext, CardPlay cardPlay)
  {
    var flag = ForType(cardPlay.Card.Type);
    if (cardPlay.Card.Owner != Owner || flag == Played.None)
      return;

    AssertMutable();
    PlayedThisTurn |= flag;
    Status = RelicStatus.Active;
    if (PlayedThisTurn == Played.All)
      await TaskHelper.RunSafely(ActivateAndCleanDebuffs());
  }

  public override Task BeforeSideTurnEnd(PlayerChoiceContext choiceContext, CombatSide side, IEnumerable<Creature> participants)
  {
    if (side == CombatSide.Player)
      ResetPlayedFlags();
    return Task.CompletedTask;
  }

  private void ResetPlayedFlags()
  {
    AssertMutable();
    PlayedThisTurn = Played.None;
    Status = RelicStatus.Normal;
  }

  private async Task ActivateAndCleanDebuffs()
  {
    if (IsActivating)
      return;

    IsActivating = true;

    try
    {
      Flash();

      await RemoveAllDebuffs();

      // 给玩家一点点时间看到遗物触发效果
      await Cmd.Wait(0.25f);
    }
    finally
    {
      // 触发一次后重置，允许同一回合内再次凑齐三种牌再触发一次
      ResetPlayedFlags();
      IsActivating = false;
    }
  }

  private async Task RemoveAllDebuffs()
  {
    // 不准清除女王的 魂缚锁链 负面效果
    var debuffs = Owner.Creature.Powers
      .Where(CanCleanse)
      .ToList();

    foreach (PowerModel debuff in debuffs)
    {
      await PowerCmd.Remove(debuff);
    }
  }

  public override Task AfterCombatEnd(CombatRoom _)
  {
    // 只清掉激活状态，否则下一场战斗可能还显示 Active。
    base.Status = RelicStatus.Normal;
    ResetPlayedFlags();

    return Task.CompletedTask;
  }
}
