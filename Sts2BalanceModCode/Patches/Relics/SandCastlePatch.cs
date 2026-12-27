using System.Runtime.CompilerServices;
using HarmonyLib;
using MegaCrit.Sts2.Core.CardSelection;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Extensions;
using MegaCrit.Sts2.Core.Localization;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Relics;
using MegaCrit.Sts2.Core.Nodes;
using MegaCrit.Sts2.Core.Nodes.CommonUi;
using MegaCrit.Sts2.Core.Random;
using Sts2BalanceMod.Sts2BalanceModCode.Settings;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Relics;

/// <summary>
/// SandCastle.get_CanonicalVars / AfterObtained — split the upgrades into a choice and a random draw.
/// WARNING: SandCastle.cs supplies six upgrades in Cards. Only the second group consumes Niche.
/// </summary>
[HarmonyPatch(typeof(SandCastle))]
[BalancePatch("R01")]
public static class SandCastlePatch
{
  internal const string RandomCards = "RandomCards";
  internal static readonly ConditionalWeakTable<LocString, SandCastle> Prompts = new();

  [HarmonyPatch("get_CanonicalVars")]
  [HarmonyPostfix]
  public static void SplitUpgrades(ref IEnumerable<DynamicVar> __result)
  {
    var vars = __result.ToList();
    int index = vars.FindIndex(v => v.Name == CardsVar.defaultName);
    if (index < 0 || vars.Any(v => v.Name == RandomCards))
      return;
    var choice = vars[index].Clone();
    int random = choice.IntValue / 2;
    choice.BaseValue -= random;
    vars[index] = choice;
    vars.Add(new CardsVar(RandomCards, random));
    __result = vars;
  }

  [HarmonyPatch(nameof(SandCastle.AfterObtained))]
  [HarmonyPrefix]
  public static bool Prefix(SandCastle __instance, ref Task __result)
  {
    __result = AfterObtainedImpl(__instance);
    return false;
  }

  internal static List<CardModel> Draw(SandCastle relic, Rng rng, IReadOnlySet<CardModel>? pending = null)
  {
    // A card with several upgrade levels can remain eligible after the manual upgrade.
    return relic.Owner.Deck.Cards
        .Where(card => card.IsUpgradable &&
            (pending?.Contains(card) != true || card.CurrentUpgradeLevel + 1 < card.MaxUpgradeLevel))
        .ToList().StableShuffle(rng)
        .Take(relic.DynamicVars[RandomCards].IntValue).ToList();
  }

  private static async Task AfterObtainedImpl(SandCastle relic)
  {
    var player = relic.Owner;
    if (player == null)
      return;

    var prefs = new CardSelectorPrefs(CardSelectorPrefs.UpgradeSelectionPrompt, relic.DynamicVars.Cards.IntValue);
    Prompts.Add(prefs.Prompt, relic);
    List<CardModel> chosen;
    try
    {
      chosen = (await CardSelectCmd.FromDeckForUpgrade(player, prefs)).ToList();
    }
    finally
    {
      Prompts.Remove(prefs.Prompt);
    }

    foreach (var card in chosen)
      CardCmd.Upgrade(card);

    var remaining = Draw(relic, player.RunState.Rng.Niche);
    if (remaining.Count > 0)
      NRun.Instance?.GlobalUi.GridCardPreviewContainer.ForceMaxColumnsUntilEmpty(remaining.Count);
    foreach (var card in remaining)
      CardCmd.Upgrade(card, CardPreviewStyle.GridLayout);
  }
}
