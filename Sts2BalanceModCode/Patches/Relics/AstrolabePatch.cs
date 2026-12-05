using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using HarmonyLib;
using MegaCrit.Sts2.Core.CardSelection;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Context;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Factories;
using MegaCrit.Sts2.Core.Localization;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Relics;
using MegaCrit.Sts2.Core.Nodes.CommonUi;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Relics;

/// <summary>
/// RELIC-ASTROLABE-01 — 先古遗物「星盘」（Astrolabe）变牌升级后增加异步确认环节，允许等待确认或 SL 重新选择
/// Target: MegaCrit.Sts2.Core.Models.Relics.Astrolabe.AfterObtained.
/// Reason: 原版 AfterObtained 在选牌并逐张变化升级后直接结束并触发存盘，无法在看到变牌结果后等待确认或通过 SL 重新选择；
/// 改为在变牌升级完成后弹出结果展示界面（NSimpleCardsViewScreen）并异步等待玩家点击确认，确认前不结束 AfterObtained（不触发存盘）。
/// WARNING: Verified against D:\Game\Sts2Code\src\MegaCrit.Sts2.Core.Models.Relics\Astrolabe.cs.
/// </summary>
[HarmonyPatch(typeof(Astrolabe), nameof(Astrolabe.AfterObtained))]
[Sts2BalanceMod.Sts2BalanceModCode.Settings.BalancePatch("R30")]
public static class AstrolabePatch
{
  [HarmonyPrefix]
  public static bool Prefix(Astrolabe __instance, ref Task __result)
  {
    __result = CustomAfterObtained(__instance);
    return false;
  }

  private static async Task CustomAfterObtained(Astrolabe astrolabe)
  {
    List<CardModel> selectedCards = (await CardSelectCmd.FromDeckForTransformation(
        prefs: new CardSelectorPrefs(CardSelectorPrefs.TransformSelectionPrompt, astrolabe.DynamicVars.Cards.IntValue),
        player: astrolabe.Owner)).ToList();

    List<CardPileAddResult> results = new();
    foreach (CardModel item in selectedCards)
    {
      CardModel cardModel = CardFactory.CreateRandomCardForTransform(item, isInCombat: false, astrolabe.Owner.PlayerRng.Transformations);
      CardCmd.Upgrade(cardModel);
      CardPileAddResult? result = await CardCmd.Transform(item, cardModel, CardPreviewStyle.None);
      if (result is { } addResult)
      {
        results.Add(addResult);
      }
    }

    if (results.Count > 0 && LocalContext.IsMe(astrolabe.Owner))
    {
      var infoText = new LocString("relics", "ASTROLABE.infoText");
      await PandorasBoxPatch.ShowAndAwaitConfirmAsync(results, infoText);
    }
  }
}
