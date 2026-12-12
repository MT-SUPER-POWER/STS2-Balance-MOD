using Godot;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Saves;
using MegaCrit.Sts2.Core.Settings;
using Sts2BalanceMod.Sts2BalanceModCode.Extensions;

namespace Sts2BalanceMod.Sts2BalanceModCode.Runtime;

/// <summary>Local presentation shared by the Cleric and his Old Beggar disguise.</summary>
internal static class ClericRite
{
  private static Node2D? Scene(Control? layout) => layout?.GetNodeOrNull<Node2D>("%Portrait/ClericRite");

  internal static void Enter(Control? layout, bool canPay, bool canPurify)
  {
    if (Scene(layout) is not { } scene)
      return;

    scene.Call("set_available", canPay, canPurify);
    // Godot players are outside the game's FMOD mixer. Keep them in sync while options are open.
    void SyncVolume()
    {
      var settings = SaveManager.Instance.SettingsSave;
      float ambience = settings.VolumeMaster * settings.VolumeAmbience;
      float effects = settings.VolumeMaster * settings.VolumeSfx;
      scene.Call("set_mix", ambience * ambience, effects * effects);
    }

    SyncVolume();
    var timer = new Godot.Timer { WaitTime = 0.5, Autostart = true };
    timer.Timeout += SyncVolume;
    scene.AddChild(timer);
  }

  internal static void Heal(Control? layout) => Scene(layout)?.Call("heal");

  internal static void Leave(Control? layout) => Scene(layout)?.Call("leave");

  internal static async Task Reveal(Control? layout)
  {
    if (Scene(layout) is not { } scene)
    {
      if (layout?.GetNodeOrNull<TextureRect>("%Portrait") is { } portrait)
        portrait.Texture = GD.Load<Texture2D>(ModAssetPaths.EventImage("Cleric.png"));
      return;
    }

    await LeadIn(scene, "reveal");
    if (GodotObject.IsInstanceValid(scene))
      scene.Call("finish_reveal");
  }

  internal static Task BeginPurification(Control? layout) =>
    Scene(layout) is { } scene ? LeadIn(scene, "purify") : Task.CompletedTask;

  internal static void FinishPurification(Control? layout) => Scene(layout)?.Call("finish_purification");

  private static async Task LeadIn(Node2D scene, string action)
  {
    FastModeType mode = SaveManager.Instance.PrefsSave.FastMode;
    float delay = scene.Call(action, mode is FastModeType.Fast or FastModeType.Instant).AsSingle();
    if (mode != FastModeType.Instant && delay > 0f)
      await Cmd.Wait(delay);
  }
}
