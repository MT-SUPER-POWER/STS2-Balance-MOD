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
using MegaCrit.Sts2.Core.Runs;
using Sts2BalanceMod.Sts2BalanceModCode.Minigames;
using Sts2BalanceMod.Sts2BalanceModCode.Runtime;

namespace Sts2BalanceMod.Sts2BalanceModCode.Events;

/// <summary>暗港 · 请勿敲击。各自采珠，全员清盘后回到事件页一致选择奖励。</summary>
[RegisterActEvent(typeof(Underdocks))]
public sealed class PearlDive : BalanceEventTemplate
{
  private const string Folder = "pearl_dive";
  private const int Bite = 2;
  private const int ShoreGold = 60;
  private const int Sale = 200;
  private const int PearlPoison = 4;
  private static readonly string[] BoardLabels =
  [
    "title", "controls", "loot", "safe", "flags", "rules", "poison", "bites", "loss",
    "stop", "bitten", "gained", "forced", "found", "cash"
  ];

  private TaskCompletionSource<bool> _cleared = null!;
  private int _loot;
  private int _poison;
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
    new IntVar("Loot", 0), new IntVar("Poison", 0), new IntVar("PearlPoison", PearlPoison),
    new IntVar("TotalPoison", 0)
  ];

  protected override IReadOnlyList<EventOption> GenerateInitialOptions()
  {
    // Each mutable player event needs its own result, never shared with the canonical model.
    _cleared = new(TaskCreationOptions.RunContinuationsAsynchronously);
    return [Option(Scavenge), Option(Dive, "INITIAL", HoverTipFactory.FromPower<PoisonPower>(Bite))];
  }

  private Task Scavenge() => Settle("SHORE", ShoreGold, 0);

  private async Task Dive()
  {
    // The shared vote applies one option index to every model. Wait for the same set
    // of validated boards on every peer before enabling any further votes.
    var party = RunManager.Instance.EventSynchronizer.Events.OfType<PearlDive>().ToArray();
    string result;
    try
    {
      result = await PlayBoard();
      _cleared.SetResult(result == "PEARL");
    }
    catch
    {
      _cleared.TrySetCanceled();
      throw;
    }

    var boards = Task.WhenAll(party.Select(player => player._cleared.Task));
    if (!boards.IsCompleted)
      SetEventState(PageDescription("WAIT"), [new EventOption(this, null, ModOptionKey("WAIT", "WAIT"))]);

    if (!(await boards).All(cleared => cleared))
    {
      await Settle(result == "PEARL" ? "PARTIAL" : result, _loot, _poison);
      return;
    }

    Atmosphere?.Call("reveal_pearl");
    var take = party.All(player => player.CanRemove)
      ? Option(Take, "PEARL", HoverTipFactory.FromPower<PoisonPower>(PearlPoison))
      : new EventOption(this, null, ModOptionKey("PEARL", "TAKE_LOCKED"));
    SetEventState(PageDescription("PEARL"), [Option(Sell, "PEARL"), take]);
  }

  private async Task<string> PlayBoard()
  {
    var script = GD.Load<GDScript>(ModAssetPaths.Resource("scenes", "events", "custom", Folder, "shoal.gd"));
    using var field = script.New(Rng.NextInt(1_000_000_000)).As<RefCounted>();
    var opened = await NMinigameOverlay.PlayForPlayer(Owner!, Folder, Node, (board, indices) =>
    {
      var labels = new Godot.Collections.Dictionary<string, string>();
      foreach (string key in BoardLabels)
        labels[key] = L10NLookup($"{Id.Entry}.board.{key}").GetRawText();
      var regular = Node!.GetNode<RichTextLabel>("%EventDescription").GetThemeFont("normal_font");
      var bold = Node.GetNode<Label>("%Title").GetThemeFont("font");
      board.Call("configure", field, labels, regular, bold);
      RandomForeseerEvents.WatchBoard(board, Id.Entry);
      board.Connect("harvested", Callable.From<int[]>(indices.AddRange));
      board.Connect("sound", Callable.From<string>(PlayCue));
      PlayCue("splash");
    });

    if (!field.Call("accept_harvest", opened.ToArray()).AsBool())
      throw new InvalidOperationException("Invalid pearl dive selection");

    _loot = field.Call("gold").AsInt32();
    _poison = field.Call("poison").AsInt32();
    DynamicVars["Loot"].BaseValue = _loot;
    DynamicVars["Poison"].BaseValue = _poison;
    DynamicVars["TotalPoison"].BaseValue = _poison + PearlPoison;
    if (field.Call("cleared").AsBool())
      return "PEARL";
    return field.Call("finished").AsBool() ? "FORCED" : "STOP";
  }

  private Task Sell() => Settle("SELL", Sale, _poison);

  private async Task Take()
  {
    PlayCue("bite");
    var prefs = new CardSelectorPrefs(CardSelectorPrefs.RemoveSelectionPrompt, 1);
    var cards = await CardSelectCmd.FromDeckForRemoval(Owner!, prefs);
    await CardPileCmd.RemoveFromDeck(cards.ToList());
    await Settle("TAKE", _loot, _poison + PearlPoison);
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
    if (page == "SHORE")
    {
      SetEventFinished(PageDescription(page));
      return;
    }

    DynamicVars["Loot"].BaseValue = gold;
    DynamicVars["Poison"].BaseValue = poison;
    SetEventState(PageDescription(page), [Option(Leave, page == "STOP" ? "STOP" : "RETURN")]);
  }

  private Task Leave()
  {
    SetEventFinished(PageDescription("LEFT"));
    return Task.CompletedTask;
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
