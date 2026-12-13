using HarmonyLib;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Multiplayer.Game;
using Sts2BalanceMod.Sts2BalanceModCode.Events;
using Sts2BalanceMod.Sts2BalanceModCode.Settings;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Events;

/// <summary>
/// E20 — 暗港事件「请勿敲击」联机必须全员选择同一选项，不允许意见分歧时随机抽签。
/// Target: MegaCrit.Sts2.Core.Multiplayer.Game.EventSynchronizer.ChooseSharedEventOption.
/// Reason: 投不同选项时阻止推进并保持选项按钮可改投，直至全员达成一致。
/// WARNING: Verified against D:\Game\Sts2Code\src\MegaCrit.Sts2.Core.Multiplayer.Game\EventSynchronizer.cs;
/// game updates may rename _canonicalEvent or _playerVotes.
/// </summary>
[BalancePatch("E20")]
[HarmonyPatch(typeof(EventSynchronizer), "ChooseSharedEventOption")]
public static class PearlDiveUnanimousVotePatch
{
  private static bool Prefix(EventModel? ____canonicalEvent, List<uint?> ____playerVotes)
  {
    if (____canonicalEvent is not PearlDive || ____playerVotes.Count <= 1)
    {
      return true;
    }

    uint? firstVote = ____playerVotes[0];
    return firstVote.HasValue && ____playerVotes.All(vote => vote == firstVote);
  }
}
