using HarmonyLib;
using MegaCrit.Sts2.Core.Rewards;
using MegaCrit.Sts2.Core.Rooms;
using Sts2BalanceMod.Sts2BalanceModCode.Encounters;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Events;

/// <summary>
/// 冒险者尸体由事件模型直接管理视觉。这里只保留战后结算去重。
/// WARNING: RewardsSet.WithRewardsFromRoom 会将默认精英奖励和 ExtraRewards 合并。
/// 只移除额外生成的金币与遗物，保留搜查尚未取得的战利品。
/// </summary>
public static class DeadAdventurerCombatPatch
{
  private static readonly HashSet<Type> _encounters =
  [
    typeof(DeadAdventurerNobEncounter),
    typeof(DeadAdventurerLagavulinEncounter),
    typeof(DeadAdventurerSentriesEncounter)
  ];

  [HarmonyPatch(typeof(RewardsSet), nameof(RewardsSet.WithRewardsFromRoom))]
  public static class RewardsPatch
  {
    [HarmonyPostfix]
    private static void Postfix(RewardsSet __result, AbstractRoom room)
    {
      if (room is not CombatRoom combatRoom || combatRoom.Encounter == null)
        return;

      if (!_encounters.Contains(combatRoom.Encounter.GetType()))
        return;

      var extraRewards = combatRoom.ExtraRewards.Values
        .SelectMany(list => list)
        .ToHashSet();

      __result.Rewards.RemoveAll(reward =>
        !extraRewards.Contains(reward) &&
        reward is GoldReward or RelicReward);
    }
  }
}
