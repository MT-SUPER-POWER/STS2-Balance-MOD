using System.Linq.Expressions;
using System.Reflection;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Events;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Modding;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Random;
using Sts2BalanceMod.Sts2BalanceModCode.Events;
using Sts2BalanceMod.Sts2BalanceModCode.Settings;
using STS2RitsuLib.Settings;
using Control = Godot.Control;

namespace Sts2BalanceMod.Sts2BalanceModCode.Runtime;

/// <summary>Optional integration with Random Foreseer's event registry and local display settings.</summary>
internal sealed partial class RandomForeseerEvents(Assembly assembly)
{
  private const string OutOfCombat = "RandomForeseer.OutOfCombat.";
  private const string Tips = "RandomForeseer.HoverTips.";
  private static RandomForeseerEvents? _active;
  private readonly List<string> _warnings = [];
  private Func<string, bool> _allows = _ => false;
  private Func<bool> _fairMode = () => true;
  private Func<bool> _transformEnabled = () => false;
  private Func<Rng, int, Func<CardModel, CardTransformation>>? _transform;

  internal static void Install()
  {
    var mod = ModManager.GetLoadedMods().FirstOrDefault(m => m.manifest?.id == "RandomForeseer");
    var source = mod?.assemblies.FirstOrDefault(a => a.GetName().Name == "RandomForeseer");
    if (source == null)
      return;

    var adapter = new RandomForeseerEvents(source);
    foreach (var warning in adapter.Bind(BalanceModSettings.IsEnabled))
      BalanceModEntry.Logger.Warn($"Random Foreseer events: {warning}");
    _active = adapter;
  }

  internal IReadOnlyList<string> Bind(Func<string, bool> enabled)
  {
    TryBind("local display settings", BindSettings);
    if (enabled("E07"))
      TryBind("deck transform preview", BindTransform);

    // Register before ModelIdsInitialized so the predictor can build its own per-event settings.
    TryBind("event options", () =>
    {
      var registry = Require(OutOfCombat + "EventOptionPrediction")
          .GetField("Registry", BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public)?.GetValue(null)
          ?? throw new MissingFieldException("EventOptionPrediction.Registry");
      Register(registry, enabled);
    });
    return _warnings;
  }

  private void Register(object registry, Func<string, bool> enabled)
  {
    var register = registry.GetType().GetMethods().Single(m => m.Name == "Register" &&
        m.IsGenericMethodDefinition && m.GetGenericArguments().Length == 1 && m.GetParameters().Length == 1);
    var existing = (IEnumerable<Type>?)registry.GetType().GetProperty("RegisteredTypes")?.GetValue(registry);

    void Add<T>(string setting, Func<T, EventOption, IReadOnlyList<IHoverTip>> predict) where T : EventModel
    {
      if (!enabled(setting) || existing?.Contains(typeof(T)) == true)
        return;
      TryBind(typeof(T).Name, () => register.MakeGenericMethod(typeof(T)).Invoke(registry, [predict]));
    }

    Add<CursedTome>("E05", Book);
    Add<Augmenter>("E07", TransformOptions);
    Add<MindBloom>("E09", Bloom);
    Add<WheelOfChange>("E10", Wheel);
    Add<TheLibrary>("E12", Library);
    Add<Colosseum>("E13", Arena);
    Add<PearlDive>("E20", Pearl);
    Add<DeadAdventurer>("E21", Search);
    Add<MatchAndKeep>("E22", Match);
  }

  private Type Require(string name) => assembly.GetType(name, throwOnError: true)!;

  private void TryBind(string feature, Action bind)
  {
    try
    {
      bind();
    }
    catch (Exception ex)
    {
      _warnings.Add($"Skipped {feature}: {ex.GetBaseException().Message}");
    }
  }

  private void BindSettings()
  {
    // C# extension properties compile to static accessors. Use RF's mode check, including replays.
    var settings = Expression.Property(null, Require("RandomForeseer.Data.ModData"), "Settings");
    var extensions = Require("RandomForeseer.Data.ModSettingsExtensions");
    var id = Expression.Parameter(typeof(string));
    var active = Expression.Call(extensions, "get_IsPredictionEnabled", null, settings);
    var allowed = Expression.Call(extensions, "AllowsEventOptionPrediction", null, settings, id);
    _allows = Expression.Lambda<Func<string, bool>>(Expression.AndAlso(active, allowed), id).Compile();
    _fairMode = Expression.Lambda<Func<bool>>(Expression.Property(settings, "FairModeEnabled")).Compile();
    _transformEnabled = Expression.Lambda<Func<bool>>(Expression.Property(settings, "DeckTransformPredictionEnabled")).Compile();
  }

  internal static void WatchBoard(Control board, string eventId)
  {
    if (_active is not { } adapter)
      return;

    void Refresh()
    {
      bool show = false;
      try
      {
        show = adapter._allows(eventId);
      }
      catch (Exception ex)
      {
        BalanceModEntry.Logger.Warn($"Cannot read prediction settings for {eventId}: {ex.Message}");
      }
      board.Call("set_prediction", show);
    }

    board.Ready += () =>
    {
      Refresh();
      ModSettingsBindingWriteEvents.SubscribeValueWrittenWhileNodeAlive(board, _ => Refresh());
    };
  }

  private void BindTransform()
  {
    // Newer selectors accept a factory and older selectors expect a prepared per-selection predictor.
    var factory = Require(OutOfCombat + "DeckTransformPrediction");
    if (factory.GetConstructor([typeof(Rng), typeof(bool)]) is { } constructor &&
        factory.GetMethod("DefaultTransformation", [typeof(CardModel)]) is { } create)
    {
      _transform = (rng, _) => create.CreateDelegate<Func<CardModel, CardTransformation>>(constructor.Invoke([rng, false]));
      return;
    }
    var predictor = Require(OutOfCombat + "DeckTransformPreviewPredictor");
    var legacy = predictor.GetConstructor([typeof(int), typeof(Rng), typeof(bool)])
        ?? throw new MissingMethodException(predictor.FullName, ".ctor");
    var get = predictor.GetMethod("GetTransformation", [typeof(CardModel)])
        ?? throw new MissingMethodException(predictor.FullName, "GetTransformation");
    _transform = (rng, count) => get.CreateDelegate<Func<CardModel, CardTransformation>>(legacy.Invoke([count, rng, false]));
  }

  internal static Func<CardModel, CardTransformation>? TransformPreview(string id, Rng rng, int count)
  {
    try
    {
      if (_active is { } adapter && adapter._allows(id) && adapter._transformEnabled())
        return adapter._transform?.Invoke(Copy(rng), count);
    }
    catch (Exception ex)
    {
      BalanceModEntry.Logger.Warn($"Skipping transform preview: {ex.GetBaseException().Message}");
    }
    return null;
  }

  private static Rng Copy(Rng rng) => new(rng.ToSerializable());
}
