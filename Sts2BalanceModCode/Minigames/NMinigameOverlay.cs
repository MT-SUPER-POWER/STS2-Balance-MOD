using Godot;
using MegaCrit.Sts2.Core.Entities.Multiplayer;
using MegaCrit.Sts2.Core.Helpers;
using MegaCrit.Sts2.Core.Nodes.Screens.Overlays;

namespace Sts2BalanceMod.Sts2BalanceModCode.Minigames;

/// <summary>Only the host participates in the game's overlay stack. Its child scene also runs in plain Godot.</summary>
public partial class NMinigameOverlay : Control, IOverlayScreen
{
  private readonly TaskCompletionSource _finished = new(TaskCreationOptions.RunContinuationsAsynchronously);
  private Control _board = null!;

  public NetScreenType ScreenType => NetScreenType.None;
  public bool UseSharedBackstop => false;
  public Control? DefaultFocusedControl => _board.Call("default_focus").As<Control>();

  public static async Task Play(string name, Control? layout, Action<Control> configure)
  {
    var stack = NOverlayStack.Instance ?? throw new InvalidOperationException("Missing event overlay stack");
    var path = ModAssetPaths.Resource("scenes", "events", "custom", name, "minigame.tscn");
    var board = GD.Load<PackedScene>(path).Instantiate<Control>();
    var overlay = new NMinigameOverlay { _board = board };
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
        stack.Remove(overlay);
    }
  }

  public void AfterOverlayOpened() { }
  public void AfterOverlayShown() => Show();
  public void AfterOverlayHidden() => Hide();
  public void AfterOverlayClosed()
  {
    _finished.TrySetCanceled();
    this.QueueFreeSafely();
  }

  public override void _ExitTree() => _finished.TrySetCanceled();
}
