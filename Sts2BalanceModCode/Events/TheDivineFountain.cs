using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Events;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Runs;
using MegaCrit.Sts2.Core.Saves;
using Sts2BalanceMod.Sts2BalanceModCode.Abstract;
using STS2RitsuLib.Interop.AutoRegistration;

namespace Sts2BalanceMod.Sts2BalanceModCode.Events;

/// <summary>
/// STS1-EVENT-04 — 神圣泉水：移除牌组中的所有可移除诅咒。
/// 来源参考 ActsFromThePast.SharedEvents.TheDivineFountain。
/// </summary>
[RegisterSharedEvent]
public sealed class TheDivineFountain : BalanceEventTemplate
{
  public override bool IsShared => false;

  public override EventAssetProfile AssetProfile => base.AssetProfile with
  {
    VfxScenePath = ModAssetPaths.EventVfx("divine_fountain"),
  };

  private Godot.Node2D? Fountain => Node?.GetNodeOrNull<Godot.Node2D>("%Portrait/DivineFountain");

  public override void OnRoomEnter()
  {
    if (Fountain?.GetNodeOrNull<Godot.AudioStreamPlayer>("FountainAmbience") is not { } water)
      return;

    // FMOD 的环境音设置不会自动应用到 Godot 播放器，计时器跟随泉水场景释放。
    float gain = water.VolumeLinear;
    void SyncVolume()
    {
      var settings = SaveManager.Instance.SettingsSave;
      float volume = settings.VolumeMaster * settings.VolumeAmbience;
      water.VolumeLinear = gain * volume * volume;
    }

    SyncVolume();
    water.Play();
    var timer = new Godot.Timer { WaitTime = 0.25, Autostart = true };
    timer.Timeout += SyncVolume;
    water.AddChild(timer);
  }

  protected override IEnumerable<DynamicVar> CanonicalVars =>
  [
    new IntVar("MaxHpGain", 0),
  ];

  public override bool IsAllowed(IRunState runState)
  {
    return runState.Players.All(p =>
      PileType.Deck.GetPile(p).Cards.Any(c => c.Type == CardType.Curse && c.IsRemovable));
  }

  protected override IReadOnlyList<EventOption> GenerateInitialOptions()
  {
    return
    [
      Option(Drink),
      Option(Leave),
    ];
  }

  private async Task Drink()
  {
    Player? owner = Owner;
    if (owner == null)
    {
      SetEventFinished(PageDescription("LEAVE"));
      return;
    }

    var curses = owner.Deck.Cards
      .Where(c => c.Type == CardType.Curse && c.IsRemovable)
      .ToList();

    await CardPileCmd.RemoveFromDeck(curses);
    Fountain?.Call("purify");
    SetEventFinished(PageDescription("DRINK"));
  }

  private Task Leave()
  {
    SetEventFinished(PageDescription("LEAVE"));
    return Task.CompletedTask;
  }
}
