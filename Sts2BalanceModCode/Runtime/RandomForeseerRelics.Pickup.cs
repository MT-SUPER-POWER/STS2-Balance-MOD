using Godot;
using HarmonyLib;
using MegaCrit.Sts2.Core.CardSelection;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Localization;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Enchantments;
using MegaCrit.Sts2.Core.Models.Relics;
using MegaCrit.Sts2.Core.Nodes.Screens.CardSelection;
using MegaCrit.Sts2.Core.Random;
using Sts2BalanceMod.Sts2BalanceModCode.Patches.Relics;
using Invoker = System.Reflection.MethodInvoker;

namespace Sts2BalanceMod.Sts2BalanceModCode.Runtime;

internal sealed partial class RandomForeseerRelics
{
  private const string Pickup = Rewards + "RelicPickupPrediction";
  private const string Obtained = Run + "Mirrors.AfterObtainedMirrors";
  private static Func<SandCastle, bool>? _allowCastlePreview;
  private static Action<SandCastle, object> _castle = null!;
  private static Action<BeautifulBracelet, object> _bracelet = null!;

  private void InstallCastle()
  {
    SkipLegacy("PredictSandCastle", typeof(Player), typeof(int));
    if (assembly.GetType(Obtained) is { } runtime)
    {
      var context = Require(Run + "RunContext");
      var select = Invoker.Create(Method(Require(Run + "Mirrors.CardSelectCmdMirrors"), "FromDeckForUpgrade",
          context, typeof(Player), typeof(CardSelectorPrefs)));
      var upgrade = Invoker.Create(Method(Require(Run + "Mirrors.CardCmdMirrors"), "Upgrade", context, typeof(CardModel)));
      _castle = (relic, ctx) =>
      {
        var prefs = new CardSelectorPrefs(CardSelectorPrefs.UpgradeSelectionPrompt, relic.DynamicVars.Cards.IntValue);
        var selected = (IReadOnlyList<CardModel>)select.Invoke(null, ctx, relic.Owner, prefs)!;
        // A manual selection is recorded as pending by RF. Never guess which cards will be chosen.
        if (selected.Count == 0)
          return;
        foreach (var card in selected)
          upgrade.Invoke(null, ctx, card);
        foreach (var card in SandCastlePatch.Draw(relic, relic.Owner.RunState.Rng.Niche))
          upgrade.Invoke(null, ctx, card);
      };
      harmony.Patch(Method(runtime, "HandleSandCastle", typeof(SandCastle), context),
          prefix: new HarmonyMethod(typeof(RandomForeseerRelics), nameof(CastlePrefix)));
    }

    _allowCastlePreview = AllowAncientPrediction();
    harmony.Patch(AccessTools.Method(typeof(NDeckUpgradeSelectScreen), "OnCardClicked", [typeof(CardModel)]),
        postfix: new HarmonyMethod(typeof(RandomForeseerRelics), nameof(PreviewCastle)));
  }

  private Func<RelicModel, bool> AllowAncientPrediction()
  {
    var pickup = Require(Pickup);
    var active = Method(pickup, "IsPredictionEnabled", typeof(RelicModel)).CreateDelegate<Func<RelicModel, bool>>();
    var fair = pickup.GetMethods(Static).Single(m => m.Name == "IsSingleplayerUnfairPredictionAllowed" &&
        m.ReturnType == typeof(bool) && m.GetParameters() is [{ HasDefaultValue: true }]);
    var allowed = Invoker.Create(fair);
    return relic => active(relic) && (bool)allowed.Invoke(null, (object?)null)!;
  }

  private void InstallBracelet()
  {
    SkipLegacy("PredictBeautifulBracelet", Require(Rewards + "RunPredictionContext"), typeof(BeautifulBracelet));
    if (assembly.GetType(Obtained) is not { } runtime)
      return;

    var context = Require(Run + "RunContext");
    var record = Invoker.Create(Method(context, "Record", Require(Run + "RunPredictionEvent")));
    var decision = Require(Run + "PlayerDecisionPoint");
    var enchant = Invoker.Create(Require(Run + "Mirrors.CardCmdMirrors").GetMethods(Static)
        .Single(m => m.Name == "Enchant" && m.IsGenericMethodDefinition).MakeGenericMethod(typeof(Swift)));
    _bracelet = (relic, ctx) =>
    {
      var swift = ModelDb.Enchantment<Swift>();
      var cards = relic.Owner.Deck.Cards.Where(swift.CanEnchant).ToList();
      if (cards.Count > relic.DynamicVars.Cards.IntValue)
      {
        record.Invoke(ctx, Activator.CreateInstance(decision));
        return;
      }
      // CardSelectCmd.FromDeckForEnchantment automatically selects all if there is no choice.
      foreach (var card in cards)
        enchant.Invoke(null, ctx, card, relic.DynamicVars["Swift"].BaseValue);
    };
    harmony.Patch(Method(runtime, "HandleBeautifulBracelet", typeof(BeautifulBracelet), context),
        prefix: new HarmonyMethod(typeof(RandomForeseerRelics), nameof(BraceletPrefix)));
  }

  /// <summary>
  /// RelicPickupPrediction.PredictSandCastle / PredictBeautifulBracelet predict vanilla random targets.
  /// WARNING: Skip only the legacy target lists. Pickup visibility and other rewards remain RF's decision.
  /// </summary>
  private void SkipLegacy(string method, params Type[] parameters)
  {
    var target = Method(Require(Pickup), method, parameters);
    if (target.ReturnType != typeof(IReadOnlyList<CardModel>))
      throw new MissingMethodException(method);
    harmony.Patch(target, prefix: new HarmonyMethod(typeof(RandomForeseerRelics), nameof(NoRandomTargets)));
  }

  private static bool NoRandomTargets(ref IReadOnlyList<CardModel> __result)
  {
    __result = [];
    return false;
  }

  /// <summary>
  /// AfterObtainedMirrors.HandleSandCastle / HandleBeautifulBracelet run on copied players.
  /// WARNING: Only the newer RF run simulator supplies these handlers. Never run them on live relics.
  /// </summary>
  private static bool CastlePrefix(SandCastle __0, object __1)
  {
    _castle(__0, __1);
    return false;
  }

  private static bool BraceletPrefix(BeautifulBracelet __0, object __1)
  {
    _bracelet(__0, __1);
    return false;
  }

  /// <summary>
  /// NDeckUpgradeSelectScreen.OnCardClicked — show the random upgrades only on Sand Castle's confirmation.
  /// WARNING: NDeckUpgradeSelectScreen.cs opens the preview when _selectedCards reaches _prefs.MaxSelect.
  /// The prompt instance identifies this particular selection, including multiplayer and cancellation.
  /// </summary>
  private static void PreviewCastle(NDeckUpgradeSelectScreen __instance, CardSelectorPrefs ____prefs,
      HashSet<CardModel> ____selectedCards)
  {
    if (____selectedCards.Count != ____prefs.MaxSelect ||
        !SandCastlePatch.Prompts.TryGetValue(____prefs.Prompt, out var relic))
      return;

    var container = __instance.GetNodeOrNull<Control>("%UpgradeMultiPreviewContainer");
    if (container?.Visible != true)
      container = __instance.GetNodeOrNull<Control>("%UpgradeSinglePreviewContainer");
    if (container?.Visible != true)
      return;

    var label = container.GetNodeOrNull<Label>("SandCastlePrediction");
    label?.Hide();
    try
    {
      if (_allowCastlePreview?.Invoke(relic) != true)
        return;
      var cards = SandCastlePatch.Draw(relic, new Rng(relic.Owner.RunState.Rng.Niche.ToSerializable()), ____selectedCards);
      if (cards.Count == 0)
        return;

      if (label == null)
      {
        label = new Label
        {
          Name = "SandCastlePrediction",
          MouseFilter = Control.MouseFilterEnum.Ignore,
          HorizontalAlignment = HorizontalAlignment.Center,
          VerticalAlignment = VerticalAlignment.Center,
          AutowrapMode = TextServer.AutowrapMode.WordSmart
        };
        container.AddChild(label);
        label.SetAnchorsAndOffsetsPreset(Control.LayoutPreset.FullRect);
        label.AnchorLeft = 0.1f;
        label.AnchorRight = 0.9f;
        label.AnchorTop = 0.06f;
        label.AnchorBottom = 0.21f;
        label.AddThemeFontOverride("font", __instance.GetNode<RichTextLabel>("%BottomLabel").GetThemeFont("bold_font"));
        label.AddThemeFontSizeOverride("font_size", 28);
        label.AddThemeColorOverride("font_color", new Color("ffdf91"));
        label.AddThemeConstantOverride("outline_size", 5);
      }
      var text = new LocString("relics", "SAND_CASTLE.preview");
      text.Add("Targets", string.Join(" · ", cards.Select(c => c.Title)));
      label.Text = text.GetFormattedText();
      label.Show();
    }
    catch (Exception ex)
    {
      BalanceModEntry.Logger.Warn($"Skipped Sand Castle preview: {ex.GetBaseException().Message}");
    }
  }
}
