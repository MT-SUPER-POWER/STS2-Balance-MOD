using Godot;
using MegaCrit.Sts2.Core.Context;
using MegaCrit.Sts2.Core.Entities.Multiplayer;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.GameActions;
using MegaCrit.Sts2.Core.Helpers;
using MegaCrit.Sts2.Core.Multiplayer.Game;
using MegaCrit.Sts2.Core.Nodes.Screens.Overlays;
using MegaCrit.Sts2.Core.Nodes.Screens.ScreenContext;
using MegaCrit.Sts2.Core.Runs;

namespace Sts2BalanceMod.Sts2BalanceModCode.Minigames;

/// <summary>Hosts an event board in the local player's native overlay stack.</summary>
public partial class NMinigameOverlay : Control, IOverlayScreen
{
  private readonly TaskCompletionSource _finished = new(TaskCreationOptions.RunContinuationsAsynchronously);

  NetScreenType IOverlayScreen.ScreenType => NetScreenType.None;
  bool IOverlayScreen.UseSharedBackstop => false;
  Control? IScreenContext.DefaultFocusedControl => GetChild<Control>(0).Call("default_focus").As<Control>();

  // Reserve the same choice on every peer, including replays. Only the owner sees the board.
  public static async Task<List<int>> PlayForPlayer(
    Player owner, string name, Control? layout, Action<Control, List<int>> configure)
  {
    var run = RunManager.Instance;
    var sync = run.PlayerChoiceSynchronizer;
    uint choiceId = sync.ReserveChoiceId(owner);
    if (!LocalContext.IsMe(owner) || run.NetService.Type == NetGameType.Replay)
      return (await sync.WaitForRemoteChoice(owner, choiceId)).AsIndexes();

    var indices = new List<int>();
    await Play(name, layout, board => configure(board, indices));
    sync.SyncLocalChoice(owner, choiceId, PlayerChoiceResult.FromIndexes(indices));
    return indices;
  }

  public static async Task Play(string name, Control? layout, Action<Control> configure)
  {
    var stack = NOverlayStack.Instance ?? throw new InvalidOperationException("Missing event overlay stack");
    var path = ModAssetPaths.Resource("scenes", "events", "custom", name, "minigame.tscn");
    var board = GD.Load<PackedScene>(path).Instantiate<Control>();
    var overlay = new NMinigameOverlay();
    overlay.TreeExiting += () => overlay._finished.TrySetCanceled();
    overlay.SetAnchorsAndOffsetsPreset(LayoutPreset.FullRect);
    overlay.AddChild(board);
    board.Connect("finished", Callable.From(() => { overlay._finished.TrySetResult(); }));

    bool pushed = false;
    try
    {
      configure(board);
      layout?.GetNodeOrNull<Node2D>("%Portrait/MinigameAtmosphere")?.Call("bind_game", board);
      stack.Push(overlay);
      pushed = true;
      await overlay._finished.Task;
    }
    finally
    {
      if (!pushed)
        overlay.QueueFree();
      else if (IsInstanceValid(overlay) && overlay.IsInsideTree() && !overlay.IsQueuedForDeletion())
      {
        // Remove queues the overlay for deletion. The board restores the event panel on
        // tree_exiting, before AnimateIn can capture the next buttons' layout positions.
        var exited = overlay.ToSignal(overlay, Node.SignalName.TreeExited);
        stack.Remove(overlay);
        await exited;
      }
    }
  }

  // These callbacks belong to the managed stack. Keep them out of Godot's script dispatch.
  void IOverlayScreen.AfterOverlayOpened() { }
  void IOverlayScreen.AfterOverlayShown() => Show();
  void IOverlayScreen.AfterOverlayHidden() => Hide();
  void IOverlayScreen.AfterOverlayClosed()
  {
    _finished.TrySetCanceled();
    this.QueueFreeSafely();
  }
}
