using System.Runtime.CompilerServices;
using Godot;
using HarmonyLib;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Localization;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Nodes.HoverTips;
using MegaCrit.Sts2.Core.Nodes.Rooms;
using MegaCrit.Sts2.Core.Random;
using MegaCrit.Sts2.Core.Runs;
using Sts2BalanceMod.Sts2BalanceModCode.Patches.Relics;
using Sts2BalanceMod.Sts2BalanceModCode.Relics;

namespace Sts2BalanceMod.Sts2BalanceModCode.Runtime;

internal sealed partial class RandomForeseerRelics
{
  private static readonly ConditionalWeakTable<NTreasureRoom, Control> ChestTips = new();
  private static Func<RelicModel, bool> _allowChest = null!;
  private static Func<CardModel, Player, CardModel> _copyCard = null!;
  private static Func<IEnumerable<CardModel>, IEnumerable<IHoverTip>> _tips = null!;

  /// <summary>
  /// NTreasureRoom.OnMouseEntered / OnMouseExited / OpenChest — preview the single-player Curse Key cost.
  /// WARNING: The room's %Chest button is disabled on open. Only dismiss tips created by this adapter.
  /// </summary>
  private void InstallChest()
  {
    _allowChest = AllowAncientPrediction();
    _copyCard = Method(Require("RandomForeseer.Common.CardPreviewUtils"), "CreateCard", typeof(CardModel), typeof(Player))
        .CreateDelegate<Func<CardModel, Player, CardModel>>();
    _tips = Method(Require("RandomForeseer.HoverTips.PredictionHoverTipExtensions"), "ToPredictionHoverTips",
        typeof(IEnumerable<CardModel>)).CreateDelegate<Func<IEnumerable<CardModel>, IEnumerable<IHoverTip>>>();
    var room = typeof(NTreasureRoom);
    var hide = new HarmonyMethod(typeof(RandomForeseerRelics), nameof(HideChest));
    harmony.Patch(Method(room, "OnMouseExited"), postfix: hide);
    harmony.Patch(Method(room, "OpenChest"), prefix: hide);
    harmony.Patch(Method(room, "OnMouseEntered"), postfix: new HarmonyMethod(typeof(RandomForeseerRelics), nameof(PreviewChest)));
  }

  private static void HideChest(NTreasureRoom __instance)
  {
    if (ChestTips.TryGetValue(__instance, out var chest))
    {
      ChestTips.Remove(__instance);
      NHoverTipSet.Remove(chest);
    }
  }

  private static void PreviewChest(NTreasureRoom __instance, IRunState ____runState)
  {
    HideChest(__instance);
    if (TreasureRoomSkipPatch.IsAfterChestOpen() || ____runState.Players is not [var player] ||
        player.GetRelic<CurseKey>() is not { } key || __instance.GetNodeOrNull<Control>("%Chest") is not { } chest)
      return;
    try
    {
      if (!_allowChest(key))
        return;
      var cards = CurseKeyPatch.RollCurses(player, key.DynamicVars.Cards.IntValue,
          new Rng(player.RunState.Rng.Niche.ToSerializable()));
      if (cards.Count == 0)
        return;
      var tips = _tips(cards.Select(card => _copyCard(card, player))).ToList();
      if (player.GetRelic<Omamori>() is { CursesRemaining: > 0 } charm)
      {
        var note = new LocString("relics", "STS2_BALANCEMOD_CURSE_KEY.blocked");
        note.Add("Curses", Math.Min(charm.CursesRemaining, cards.Count));
        tips.Insert(0, new HoverTip(charm.Title, note));
      }
      ChestTips.Add(__instance, chest);
      NHoverTipSet.CreateAndShow(chest, tips, HoverTip.GetHoverTipAlignment(chest, 0.55f));
    }
    catch (Exception ex)
    {
      BalanceModEntry.Logger.Warn($"Skipped Curse Key preview: {ex.GetBaseException().Message}");
    }
  }
}
