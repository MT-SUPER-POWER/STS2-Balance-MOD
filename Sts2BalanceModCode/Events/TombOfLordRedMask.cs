using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Events;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Relics;
using MegaCrit.Sts2.Core.Runs;
using MegaCrit.Sts2.Core.Saves;
using MegaCrit.Sts2.Core.Settings;
using Sts2BalanceMod.Sts2BalanceModCode.Abstract;
using Sts2BalanceMod.Sts2BalanceModCode.Relics;
using STS2RitsuLib.Interop.AutoRegistration;

namespace Sts2BalanceMod.Sts2BalanceModCode.Events;

/// <summary>
/// STS1-EVENT-08 — 红面具大人之墓：
/// 仅在第 3 幕且持有「红面具」时出现。在红面具强盗团的墓前缅怀昔日的三位强盗伙伴：
/// 1. 罗密欧（Romeo）：获得 222 金币。
/// 2. 点点（Pointy）：获得事件遗物「点点的双刺」。
/// 3. 熊（Bear）：获得事件遗物「熊的皮甲」。
/// 4. 离开。
/// </summary>
[RegisterSharedEvent]
public sealed class TombOfLordRedMask : BalanceEventTemplate
{
  public override bool IsShared => false;
  private const int GoldAmount = 222;

  public override EventAssetProfile AssetProfile => base.AssetProfile with
  {
    VfxScenePath = ModAssetPaths.EventVfx("tomb_of_lord_red_mask"),
  };

  private Godot.Node2D? Memorial => Node?.GetNodeOrNull<Godot.Node2D>("%Portrait/RedMaskMemorial");

  public override void OnRoomEnter()
  {
    if (Memorial is not { } scene)
      return;

    // 只有本地玩家持有红面具时，祭火才会回应选项。
    scene.Call("enter_tomb", Owner?.Relics.Any(relic => relic is RedMask) == true);
    var ambience = scene.GetNode<Godot.AudioStreamPlayer>("Cavern");
    float gain = ambience.VolumeLinear;
    void SyncVolume()
    {
      var settings = SaveManager.Instance.SettingsSave;
      float volume = settings.VolumeMaster * settings.VolumeAmbience;
      ambience.VolumeLinear = gain * volume * volume;
    }

    SyncVolume();
    ambience.Play();
    var timer = new Godot.Timer { WaitTime = 0.25, Autostart = true };
    timer.Timeout += SyncVolume;
    ambience.AddChild(timer);
  }

  private void Remember(string choice, bool gainedGold = false)
  {
    if (Memorial is not { } scene)
      return;

    var save = SaveManager.Instance;
    float volume = save.SettingsSave.VolumeMaster * save.SettingsSave.VolumeSfx;
    scene.Call("remember", choice, gainedGold, volume * volume, save.PrefsSave.FastMode != FastModeType.Normal);
  }

  protected override IEnumerable<DynamicVar> CanonicalVars =>
  [
    new GoldVar(GoldAmount),
  ];

  public override bool IsAllowed(IRunState runState)
  {
    if (runState.CurrentActIndex != 2)
      return false; // NOTE: 第 3 幕（索引 2）
    return runState.Players.Any(p => p.Relics.Any(r => r is RedMask));
  }

  protected override IReadOnlyList<EventOption> GenerateInitialOptions()
  {
    Player? owner = Owner;
    if (owner == null)
      return [];

    var options = new List<EventOption>();

    if (owner.Relics.Any(r => r is RedMask))
    {
      options.Add(Option(TributeRomeo));
      options.Add(Option(TributePointy, "INITIAL", ModelDb.Relic<PointysTwinBlades>().HoverTips));
      options.Add(Option(TributeBear, "INITIAL", ModelDb.Relic<BearsPelt>().HoverTips));
    }
    else
    {
      options.Add(new EventOption(this, null,
        $"{Id.Entry}.pages.INITIAL.options.TRIBUTE_ROMEO_LOCKED",
        HoverTipFactory.FromRelic<RedMask>()));
    }

    options.Add(Option(Leave));
    return options;
  }

  private async Task TributeRomeo()
  {
    Player? owner = Owner;
    if (owner == null)
      return;

    int previousGold = owner.Gold;
    await PlayerCmd.GainGold(GoldAmount, owner);
    Remember("TRIBUTE_ROMEO", owner.Gold > previousGold);
    SetEventFinished(PageDescription("TRIBUTE_ROMEO"));
  }

  private async Task TributePointy()
  {
    Player? owner = Owner;
    if (owner == null)
      return;

    await RelicCmd.Obtain(ModelDb.Relic<PointysTwinBlades>().ToMutable(), owner);
    Remember("TRIBUTE_POINTY");
    SetEventFinished(PageDescription("TRIBUTE_POINTY"));
  }

  private async Task TributeBear()
  {
    Player? owner = Owner;
    if (owner == null)
      return;

    await RelicCmd.Obtain(ModelDb.Relic<BearsPelt>().ToMutable(), owner);
    Remember("TRIBUTE_BEAR");
    SetEventFinished(PageDescription("TRIBUTE_BEAR"));
  }

  private Task Leave()
  {
    Remember("LEAVE");
    SetEventFinished(PageDescription("LEAVE"));
    return Task.CompletedTask;
  }
}
