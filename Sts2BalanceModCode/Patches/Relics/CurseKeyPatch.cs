using System.Linq;
using System.Threading.Tasks;
using HarmonyLib;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.CardPools;
using MegaCrit.Sts2.Core.Nodes.Rooms;
using MegaCrit.Sts2.Core.Random;
using MegaCrit.Sts2.Core.Runs;
using Sts2BalanceMod.Sts2BalanceModCode.Relics;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Relics;

/// <summary>
/// NTreasureRoom.OpenChest — settle the single-player Curse Key roll only after the relic choice.
/// WARNING: NTreasureRoom.cs awaits RelicPickingFinished inside OpenChest. UpdateText also runs
/// during setup and UI refreshes, so it cannot safely identify a unique chest opening.
/// </summary>
[HarmonyPatch(typeof(NTreasureRoom), "OpenChest")]
public static class CurseKeyPatch
{
  [HarmonyPostfix]
  private static void Postfix(IRunState ____runState, ref Task __result)
  {
    if (____runState.Players is [var player])
      __result = AfterOpening(__result, player);
  }

  private static async Task AfterOpening(Task opening, Player player)
  {
    await opening;
    if (TreasureRoomSkipPatch.SkipChestForCurseKey)
      return;

    CurseKey? curseKey = player.GetRelic<CurseKey>();
    if (curseKey == null)
      return;

    var curses = RollCurses(player, curseKey.DynamicVars.Cards.IntValue, player.RunState.Rng.Niche);
    if (curses.Count == 0)
      return;

    curseKey.Flash();
    foreach (var curse in curses)
    {
      var card = player.RunState.CreateCard(curse, player);
      await Cmd.Wait(0.5f);
      var result = await CardPileCmd.Add(card, PileType.Deck);
      CardCmd.PreviewCardPileAdd(result, 2f);
    }
  }

  internal static IReadOnlyList<CardModel> RollCurses(Player player, int count, Rng rng)
  {
    var availableCurses = ModelDb.CardPool<CurseCardPool>()
        .GetUnlockedCards(player.UnlockState, player.RunState.CardMultiplayerConstraint)
        .Where(c => c.CanBeGeneratedByModifiers)
        .ToList();

    if (availableCurses.Count == 0 || count <= 0)
      return [];
    return Enumerable.Range(0, count).Select(_ => rng.NextItem(availableCurses)!).ToList();
  }
}
