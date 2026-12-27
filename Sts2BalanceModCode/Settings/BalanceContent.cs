using System.Reflection;
using HarmonyLib;
using MegaCrit.Sts2.Core.Localization;
using MegaCrit.Sts2.Core.Models;

namespace Sts2BalanceMod.Sts2BalanceModCode.Settings;

internal static class BalanceContent
{
  private static readonly Dictionary<string, string> Owners = new()
  {
    ["DeathReap"] = "C03",
    ["PowerThought"] = "C04",
    ["Evolve"] = "C05",
    ["BuddySlam"] = "C06",
    ["Concentrate"] = "C15",
    ["Eviscerate"] = "C16",
    ["StepByStep"] = "C17",
    ["Electrodynamics"] = "C22",
    ["Ram"] = "C29",
    ["Sundial"] = "R13",
    ["OrangePill"] = "R14",
    ["DeadBranch"] = "R15",
    ["Omamori"] = "R16",
    ["PeacePipe"] = "R17",
    ["SmilingMask"] = "R18",
    ["CoffieCup"] = "R19",
    ["FusionHammer"] = "R20",
    ["CurseKey"] = "R21",
    ["DwarfAnvil"] = "R22",
    ["WristBlade"] = "R23",
    ["HoveringKite"] = "R24",
    ["SoulContract"] = "R25",
    ["StrangeSpoon"] = "R26",
    ["BlueCandle"] = "R27",
    ["NeowsTalisman"] = "R10",
    ["DelicateDoll"] = "E14",
    ["WitchForm"] = "E14",
    ["SorceryStrike"] = "E14",
    ["SorceryDefend"] = "E14",
    ["OldBeggar"] = "E03",
    ["Cleric"] = "E04",
    ["CursedTome"] = "E05",
    ["MaskedBandits"] = "E06",
    ["Augmenter"] = "E07",
    ["TheDivineFountain"] = "E08",
    ["MindBloom"] = "E09",
    ["WheelOfChange"] = "E10",
    ["TombOfLordRedMask"] = "E11",
    ["TheLibrary"] = "E12",
    ["Colosseum"] = "E13",
    ["PearlDive"] = "E20",
    ["DeadAdventurer"] = "E21",
    ["MatchAndKeep"] = "E22",
    ["Necronomicurse"] = "E05",
    ["Necronomicon"] = "E05",
    ["NilrysCodex"] = "E05",
    ["Enchiridion"] = "E05",
    ["Jax"] = "E07",
    ["MutagenicStrength"] = "E07",
    ["MarkOfTheBloom"] = "E09",
    ["Consume"] = "C34",
    ["Inserter"] = "R28",
    ["Fission"] = "C37",
    ["Bullseye"] = "C38",
    ["LockOnPower"] = "C38",
    ["Recursion"] = "C39",
    ["EchoEnchantment"] = "E17",
    ["QuestionCard"] = "R31"
  };

  internal static void ValidateBindings(IReadOnlyDictionary<string, BalanceChange> catalog)
  {
    foreach (var (model, id) in Owners)
      BalanceCatalog.RequireKnownId(catalog, id, $"Content model '{model}'");
  }

  public static bool IsEnabled(Type type) => type.Assembly != typeof(BalanceContent).Assembly ||
    !Owners.TryGetValue(type.Name, out string? id) || BalanceModSettings.IsEnabled(id);

  internal static IEnumerable<MethodBase> AllowedMethods(Type model) =>
    typeof(BalanceContent).Assembly.GetTypes().Where(t => !t.IsAbstract && model.IsAssignableFrom(t))
      .Select(t => AccessTools.Method(t, "IsAllowed")).Where(m => m != null).Distinct();
}

// WARNING: filter the enumerated choices without removing registered models.
// Existing saves still need to resolve disabled models and their pools.
[HarmonyPatch(typeof(CardPoolModel), nameof(CardPoolModel.GetUnlockedCards))]
internal static class BalanceCardAcquisitionPatch
{
  private static void Postfix(ref IEnumerable<CardModel> __result) =>
    __result = __result.Where(c => BalanceContent.IsEnabled(c.GetType()));
}

[HarmonyPatch(typeof(RelicPoolModel), nameof(RelicPoolModel.GetUnlockedRelics))]
internal static class BalanceRelicAcquisitionPatch
{
  private static void Postfix(ref IEnumerable<RelicModel> __result) =>
    __result = __result.Where(c => BalanceContent.IsEnabled(c.GetType()));
}

[HarmonyPatch(typeof(ModelDb), nameof(ModelDb.AllCards), MethodType.Getter)]
internal static class BalanceAllCardsPatch
{
  private static void Postfix(ref IEnumerable<CardModel> __result) =>
    __result = __result.Where(c => BalanceContent.IsEnabled(c.GetType()));
}

[HarmonyPatch(typeof(ModelDb), nameof(ModelDb.AllRelics), MethodType.Getter)]
internal static class BalanceAllRelicsPatch
{
  private static void Postfix(ref IEnumerable<RelicModel> __result) =>
    __result = __result.Where(r => BalanceContent.IsEnabled(r.GetType()));
}

[HarmonyPatch(typeof(CardModel), nameof(CardModel.ShouldShowInCardLibrary), MethodType.Getter)]
internal static class BalanceCardLibraryVisibilityPatch
{
  private static void Postfix(CardModel __instance, ref bool __result)
  {
    if (__result && !BalanceContent.IsEnabled(__instance.GetType()))
      __result = false;
  }
}

// Target each override as well as inherited base methods; disabling only the base
// EventModel.IsAllowed would miss custom events that implement their own conditions.
[HarmonyPatch]
internal static class BalanceEventAllowedPatch
{
  private static IEnumerable<MethodBase> TargetMethods() => BalanceContent.AllowedMethods(typeof(EventModel));
  private static void Postfix(EventModel __instance, ref bool __result) =>
    __result &= BalanceContent.IsEnabled(__instance.GetType());
}

[HarmonyPatch]
internal static class BalanceRelicAllowedPatch
{
  private static IEnumerable<MethodBase> TargetMethods() => BalanceContent.AllowedMethods(typeof(RelicModel));
  private static void Postfix(RelicModel __instance, ref bool __result) =>
    __result &= BalanceContent.IsEnabled(__instance.GetType());
}

/// <summary>
/// Target: LocManager.LoadTable, before the returned mod table is merged into vanilla.
/// Restore vanilla descriptions when a patch is off; retain custom content text for old saves.
/// WARNING: relies on the decompiled LoadTablesFromPath -> LoadTable -> MergeWith order.
/// </summary>
[HarmonyPatch(typeof(LocManager), "LoadTable")]
internal static class BalanceLocalizationPatch
{
  private static readonly Dictionary<string, string> Owners = new()
  {
    ["EXPECT_A_FIGHT"] = "C02",
    ["WRAITH_FORM"] = "C10",
    ["GLOW"] = "C30",
    ["FUEL"] = "C20",
    ["DRAIN_POWER"] = "C25",
    ["PULL_AGGRO"] = "C26",
    ["GRAND_FINALE"] = "C11",
    ["WELL_LAID_PLANS"] = "C09",
    ["WELL_LAID_PLANS_POWER"] = "C09",
    ["COOLANT"] = "C21",
    ["COOLANT_POWER"] = "C21",
    ["HISTORY_COURSE"] = "R05",
    ["DIAMOND_DIADEM"] = "R06",
    ["TOASTY_MITTENS"] = "R07",
    ["SIGNET_RING"] = "R08",
    ["BEAUTIFUL_BRACELET"] = "R09",
    ["BRILLIANT_SCARF"] = "R29",
    ["SAND_CASTLE"] = "R01",
    ["NEOWS_TALISMAN"] = "R10",
    ["ROYAL_STAMP"] = "R12",
    ["BUGSLAYER"] = "E02",
    ["TINKER_TIME"] = "E15",
    ["THE_FUTURE_OF_POTIONS"] = "E16",
    ["TREASURE_ROOM"] = "G02",
    ["ZEN_WEAVER"] = "E01",
    ["BIASED_COGNITION_POWER"] = "C18",
    ["INFESTED_PRISM"] = "M02",
    ["STS2_BALANCE_MOD_EVENT_SPIRALING_WHIRLPOOL_OBSERVE"] = "E17",
    ["STS2_BALANCE_MOD_ENCHANTMENT_ECHO_ENCHANTMENT"] = "E17",
    ["WAH_SYMPHONY"] = "C42",
    ["ASTROLABE"] = "R30"
  };

  internal static void ValidateBindings(IReadOnlyDictionary<string, BalanceChange> catalog)
  {
    foreach (var (key, id) in Owners)
      BalanceCatalog.RequireKnownId(catalog, id, $"Localization key '{key}'");
  }

  private static void Postfix(string path, Dictionary<string, string> __result)
  {
    if (!path.StartsWith("res://Sts2BalanceMod/localization/", StringComparison.OrdinalIgnoreCase)) return;
    foreach (string key in __result.Keys.ToArray())
      if (Owners.TryGetValue(key.Split('.')[0], out string? id) && !BalanceModSettings.IsEnabled(id))
        __result.Remove(key);
  }
}

/// <summary>
/// Target: CardFactory.FilterForRun (v0.113.0+) / FilterForPlayerCount (legacy) / FilterForCombat, before random selection.
/// Also cover explicit option lists supplied by generation hooks. Direct creation of
/// existing event/witch-form reward cards is intentionally left intact for saved content.
/// WARNING: relies on the vanilla factory filtering before it consumes RNG.
/// </summary>
[HarmonyPatch]
internal static class BalanceGeneratedCardPatch
{
  private static IEnumerable<MethodBase> TargetMethods()
  {
    MethodInfo? mRun = AccessTools.Method(typeof(MegaCrit.Sts2.Core.Factories.CardFactory), "FilterForRun");
    if (mRun != null)
      yield return mRun;

    MethodInfo? mPlayer = AccessTools.Method(typeof(MegaCrit.Sts2.Core.Factories.CardFactory), "FilterForPlayerCount");
    if (mPlayer != null)
      yield return mPlayer;

    MethodInfo? mCombat = AccessTools.Method(typeof(MegaCrit.Sts2.Core.Factories.CardFactory), "FilterForCombat");
    if (mCombat != null)
      yield return mCombat;
  }

  private static void Postfix(ref IEnumerable<CardModel> __result) =>
    __result = __result.Where(c => BalanceContent.IsEnabled(c.GetType()));
}
