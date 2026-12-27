using System.Reflection;
using System.Reflection.Emit;
using HarmonyLib;
using MegaCrit.Sts2.Core.Extensions;
using MegaCrit.Sts2.Core.Modding;
using MegaCrit.Sts2.Core.Models.Cards;
using Sts2BalanceMod.Sts2BalanceModCode.Settings;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

/// <summary>
/// Random Foreseer is optional. Resolve its runtime types after the workshop loader has selected
/// the game-specific assembly. A changed signature must not take unrelated predictions down.
/// </summary>
internal sealed partial class RandomForeseerCardPatch(Harmony harmony, Assembly assembly, Func<string, bool> enabled)
{
  private const string Mirrors = "RandomForeseer.InCombat.Mirrors.";
  private const string OnPlay = Mirrors + "Cards.OnPlay.";
  private readonly List<string> _warnings = [];
  private Harmony Patcher => harmony;
  private bool Enabled(string id) => enabled(id);

  internal static void Install()
  {
    var mod = ModManager.GetLoadedMods().FirstOrDefault(m => m.manifest?.id == "RandomForeseer");
    if (mod == null)
      return;

    var patcher = new Harmony($"{BalanceModEntry.ModId}.RandomForeseer");
    foreach (var warning in Bind(patcher, mod, BalanceModSettings.IsEnabled))
      BalanceModEntry.Logger.Warn($"Random Foreseer {mod.manifest?.version}: {warning}");
  }

  internal static IReadOnlyList<string> Bind(Harmony patcher, Mod mod, Func<string, bool> isEnabled)
  {
    var source = mod.assemblies.FirstOrDefault(a => a.GetName().Name == "RandomForeseer");
    if (source == null)
      return ["Missing prediction assembly."];

    var adapter = new RandomForeseerCardPatch(patcher, source, isEnabled);
    if (isEnabled("C21"))
      adapter.TryBind("Coolant", adapter.InstallCoolant);
    if (isEnabled("C25"))
      adapter.TryBind("Drain Power", adapter.InstallDrainPower);
    if (isEnabled("C11") || isEnabled("C20") || isEnabled("C30") || isEnabled("C37") || isEnabled("E14"))
      adapter.TryBind("OnPlay", adapter.InstallOnPlay);
    return adapter._warnings;
  }

  private void TryBind(string feature, Action install)
  {
    try
    {
      install();
    }
    catch (Exception ex)
    {
      _warnings.Add($"Skipped {feature}: {ex.GetBaseException().Message}");
    }
  }

  private Type RequireType(string name) => assembly.GetType(name, throwOnError: true)!;

  private static MethodInfo RequireMethod(Type owner, string name, params Type[] args) =>
      owner.GetMethod(name, args) ?? throw new MissingMethodException(owner.FullName, name);

  private static MethodInfo RequireGetter(Type owner, string name) =>
      owner.GetProperty(name)?.GetMethod ?? throw new MissingMemberException(owner.FullName, name);

  private static MethodInfo RequireStatic(Type owner, string name, Type result, params Type[] args)
  {
    var method = RequireMethod(owner, name, args);
    if (!method.IsStatic || method.ReturnType != result)
      throw new MissingMethodException(owner.FullName, name);
    return method;
  }

  // Each closed class uses the simulator's actual internal parameter types. Only setup needs reflection.
  private void InstallTyped(Type handler, params Type[] arguments) =>
      RequireMethod(handler.MakeGenericType(arguments), "Install", typeof(RandomForeseerCardPatch)).Invoke(null, [this]);

  private void InstallDrainPower()
  {
    var target = RequireStatic(RequireType(OnPlay + "CardSelectionCardMirrors"), "DrainPowerOnPlay",
        typeof(void), typeof(DrainPower), RequireType(OnPlay + "CardOnPlayMirrorContext"));
    harmony.Patch(target, transpiler: new HarmonyMethod(typeof(RandomForeseerCardPatch), nameof(SelectUpgrades)));
  }

  /// <summary>
  /// CardSelectionCardMirrors.DrainPowerOnPlay — preserve the simulated attack, upgrades and history.
  /// WARNING: Only replace the single vanilla TakeRandom call. A postfix cannot undo the RNG advance.
  /// </summary>
  private static IEnumerable<CodeInstruction> SelectUpgrades(IEnumerable<CodeInstruction> instructions)
  {
    var code = instructions.ToList();
    var random = AccessTools.Method(typeof(IEnumerableExtensions), nameof(IEnumerableExtensions.TakeRandom));
    var call = code.Single(i => i.opcode == OpCodes.Call && i.operand is MethodInfo { IsGenericMethod: true } method &&
        method.GetGenericMethodDefinition() == random);
    var select = AccessTools.Method(typeof(DrainPowerPatch), nameof(DrainPowerPatch.SelectUpgrades));
    code.Insert(code.IndexOf(call), new CodeInstruction(OpCodes.Ldarg_0).MoveLabelsFrom(call));
    call.operand = select.MakeGenericMethod(((MethodInfo)call.operand).GetGenericArguments());
    return code;
  }
}
