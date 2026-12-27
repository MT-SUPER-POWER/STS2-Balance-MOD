using System.Linq.Expressions;
using System.Reflection;
using HarmonyLib;
using MegaCrit.Sts2.Core.Modding;
using MegaCrit.Sts2.Core.Models;
using Sts2BalanceMod.Sts2BalanceModCode.Settings;

namespace Sts2BalanceMod.Sts2BalanceModCode.Runtime;

/// <summary>
/// Bind the optional predictor after the workshop loader has selected its assembly.
/// Register custom listeners before the first dispatch, preserving hook order and RF's listener filter.
/// </summary>
internal sealed partial class RandomForeseerRelics(Harmony harmony, Assembly assembly)
{
  private const string Combat = "RandomForeseer.InCombat.";
  private const string Hooks = Combat + "Mirrors.Hooks.";
  private const string Rewards = "RandomForeseer.OutOfCombat.";
  private const string Run = "RandomForeseer.Runtime.Run.";
  private const string PredictedCard = "RandomForeseer.Common.PredictedCard";
  private const string Simulator = Combat + "Simulation.CombatPredictionSimulator";
  private const BindingFlags Static = BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Static;

  internal static void Install()
  {
    var source = ModManager.GetLoadedMods().FirstOrDefault(m => m.manifest?.id == "RandomForeseer")
        ?.assemblies.FirstOrDefault(a => a.GetName().Name == "RandomForeseer");
    if (source == null)
      return;

    var adapter = new RandomForeseerRelics(new Harmony($"{BalanceModEntry.ModId}.RandomForeseer.Relics"), source);
    foreach (var warning in adapter.Bind(BalanceModSettings.IsEnabled))
      BalanceModEntry.Logger.Warn($"Random Foreseer relics: {warning}");
  }

  internal IReadOnlyList<string> Bind(Func<string, bool> enabled)
  {
    List<string> warnings = [];
    void BindIf(string id, string feature, Action install)
    {
      if (!enabled(id))
        return;
      try
      {
        install();
      }
      catch (Exception ex)
      {
        warnings.Add($"Skipped {feature}: {ex.GetBaseException().Message}");
      }
    }

    BindIf("R01", "Sand Castle", InstallCastle);
    BindIf("R09", "Beautiful Bracelet", InstallBracelet);
    BindIf("R21", "Curse Key", InstallChest);
    BindIf("R31", "Question Card", InstallQuestionCard);
    if (assembly.GetType(Run + "Mirrors.Hooks.CardRewardHookMirrors") != null)
      BindIf("R31", "Question Card (run)", InstallRunQuestionCard);
    BindIf("R26", "Strange Spoon", InstallSpoon);
    BindIf("R15", "Dead Branch", InstallBranch);
    BindIf("E05", "Nilry's Codex", InstallCodex);
    BindIf("E05", "Necronomicon", InstallNecronomicon);
    BindIf("R13", "Sundial", InstallSundial);
    BindIf("R24", "Hovering Kite", InstallKite);
    BindIf("R27", "Blue Candle", InstallCandle);
    BindIf("R14", "Orange Pills", InstallPills);
    BindIf("R06", "Diamond Diadem", InstallDiadem);
    return warnings;
  }

  private Type Require(string name) => assembly.GetType(name, throwOnError: true)!;

  private static MethodInfo Method(Type type, string name, params Type[] args) =>
      type.GetMethod(name, Static | BindingFlags.Instance, args) ?? throw new MissingMethodException(type.FullName, name);

  private static Func<object, T> Read<T>(Type owner, string path)
  {
    var arg = Expression.Parameter(typeof(object));
    Expression value = Expression.Convert(arg, owner);
    foreach (var part in path.Split('.'))
      value = Expression.Property(value, part);
    return Expression.Lambda<Func<object, T>>(value, arg).Compile();
  }

  private static object Registry(Type type, string field) =>
      type.GetField(field, Static)?.GetValue(null) ?? throw new MissingFieldException(type.FullName, field);

  // Only custom types can be registered here. Vanilla overrides already have a handler.
  private void Register<T>(string mirror, Func<Type, Delegate> create, string field = "Registry")
      where T : RelicModel
  {
    object registry = Registry(Require(mirror), field);
    var register = registry.GetType().GetMethod("Register")!.MakeGenericMethod(typeof(T));
    var signature = register.GetParameters().Single().ParameterType;
    var context = signature.GenericTypeArguments[1];
    var handler = create(context);
    register.Invoke(registry, [handler]);
  }
}
