using Godot;
using MegaCrit.Sts2.Core.Audio.Debug;
using MegaCrit.Sts2.Core.CardSelection;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Events;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models.Acts;
using MegaCrit.Sts2.Core.Models.Powers;
using Sts2BalanceMod.Sts2BalanceModCode.Minigames;
using Sts2BalanceMod.Sts2BalanceModCode.Runtime;

namespace Sts2BalanceMod.Sts2BalanceModCode.Events;

/// <summary>暗港 · 请勿敲击。多人需全员投同一选项方可推进；下水后共用同一棋盘各自采珠，满盘黑珍珠选择在棋盘内同步结算。</summary>
[RegisterActEvent(typeof(Underdocks))]
public sealed class PearlDive : BalanceEventTemplate
{
  private const string Folder = "pearl_dive";
  private const int Bite = 2;
  private const int ShoreGold = 60;
  private const int Sale = 200;
  private const int PearlChoiceSell = 100;
  private const int PearlChoiceTake = 101;
  private static readonly string[] BoardLabels =
  [
    "title", "controls", "loot", "safe", "flags", "rules", "poison", "bites", "loss",
    "stop", "sell", "take", "bitten", "gained", "forced", "found", "cash", "locked"
  ];

  private bool _started;
  private bool _settled;
  private Node2D? Atmosphere => Node?.GetNodeOrNull<Node2D>("%Portrait/MinigameAtmosphere");
  private bool CanRemove => PileType.Deck.GetPile(Owner!).Cards.Any(card => card.IsRemovable);

  public override bool IsShared => true;

  public override EventAssetProfile AssetProfile => new(
    InitialPortraitPath: ModAssetPaths.Resource("scenes", "events", "custom", Folder, "pool.tres"),
    VfxScenePath: ModAssetPaths.EventVfx(Folder));

  public override void OnRoomEnter() => Atmosphere?.Call("prepare");

  protected override IEnumerable<DynamicVar> CanonicalVars =>
  [
    new IntVar("ShoreGold", ShoreGold), new IntVar("Bite", Bite), new IntVar("Sale", Sale),
    new IntVar("Loot", 0), new IntVar("Poison", 0), new IntVar("TotalPoison", 0)
  ];

  protected override IReadOnlyList<EventOption> GenerateInitialOptions() =>
  [
    Option(Scavenge),
    Option(Dive, "INITIAL", HoverTipFactory.FromPower<PoisonPower>(Bite))
  ];

  private Task Scavenge() => Settle("SHORE", ShoreGold, 0);

  private async Task Dive()
  {
    if (_started || _settled)
      return;
    _started = true;
    var script = GD.Load<GDScript>(ModAssetPaths.Resource("scenes", "events", "custom", Folder, "shoal.gd"));
    using var field = script.New(Rng.NextInt(1_000_000_000)).As<RefCounted>();
    var opened = await NMinigameOverlay.PlayForPlayer(Owner!, Folder, Node, (board, indices) =>
    {
      var labels = new Godot.Collections.Dictionary<string, string>();
      foreach (string key in BoardLabels)
        labels[key] = L10NLookup($"{Id.Entry}.board.{key}").GetRawText();
      labels["sell_title"] = L10NLookup($"{Id.Entry}.pages.PEARL.options.SELL.title").GetRawText();
      labels["take_title"] = L10NLookup($"{Id.Entry}.pages.PEARL.options.TAKE.title").GetRawText();
      labels["locked_title"] = L10NLookup($"{Id.Entry}.pages.PEARL.options.TAKE_LOCKED.title").GetRawText();
      var regular = Node!.GetNode<RichTextLabel>("%EventDescription").GetThemeFont("normal_font");
      var bold = Node.GetNode<Label>("%Title").GetThemeFont("font");
      board.Call("configure", field, labels, regular, bold, CanRemove);
      board.Connect("harvested", Callable.From<int[]>(indices.AddRange));
      board.Connect("sound", Callable.From<string>(PlayCue));
      PlayCue("splash");
    });

    var cellIndices = new List<int>(opened.Count);
    int pearlChoice = -1;
    foreach (int value in opened)
    {
      if (value is PearlChoiceSell or PearlChoiceTake)
      {
        if (pearlChoice != -1)
          throw new InvalidOperationException("Duplicate pearl choice in pearl dive selection");
        pearlChoice = value;
      }
      else
      {
        cellIndices.Add(value);
      }
    }

    if (!field.Call("accept_harvest", cellIndices.ToArray()).AsBool())
      throw new InvalidOperationException("Invalid pearl dive selection");

    int gold = field.Call("gold").AsInt32();
    int poison = field.Call("poison").AsInt32();
    if (!field.Call("cleared").AsBool())
    {
      if (pearlChoice != -1)
        throw new InvalidOperationException("Unexpected pearl choice on uncleared board");
      await Settle(field.Call("finished").AsBool() ? "FORCED" : "STOP", gold, poison);
      return;
    }

    PlayCue("pearl");
    Atmosphere?.Call("reveal_pearl");
    if (pearlChoice == PearlChoiceTake)
    {
      if (!CanRemove)
        throw new InvalidOperationException("Cannot take black pearl without removable cards");
      PlayCue("bite");
      var prefs = new CardSelectorPrefs(CardSelectorPrefs.RemoveSelectionPrompt, 1);
      var cards = await CardSelectCmd.FromDeckForRemoval(Owner!, prefs);
      await CardPileCmd.RemoveFromDeck(cards.ToList());
      await Settle("TAKE", gold, poison + Bite);
      return;
    }

    if (pearlChoice == PearlChoiceSell)
    {
      await Settle("SELL", Sale, poison);
      return;
    }

    throw new InvalidOperationException("Missing pearl choice on cleared board");
  }

  private async Task Settle(string page, int gold, int poison)
  {
    if (_settled)
      return;
    _settled = true;
    Atmosphere?.Call("finish", page == "TAKE");
    if (poison > 0)
      PearlDivePoison.Add(Owner!, poison);
    await PlayerCmd.GainGold(gold, Owner!);
    SetEventFinished(PageDescription(page));
  }

  private void PlayCue(string cue)
  {
    if (Atmosphere is not { } scene)
      return;
    if (cue == "bite")
      scene.Call("bite");
    string sample = cue switch
    {
      "bite" => TmpSfx.hiss,
      "flag" => "ui_click.wav",
      "pearl" => "dark_orb_channel.mp3",
      _ => "potion_slosh_1.mp3"
    };
    NDebugAudioManager.Instance?.Play(sample, cue is "pearl" or "bite" ? 0.32f : 0.22f, PitchVariance.Small);
  }
}
