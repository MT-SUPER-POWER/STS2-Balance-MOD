using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Ascension;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Events;
using MegaCrit.Sts2.Core.Factories;
using MegaCrit.Sts2.Core.Helpers;
using MegaCrit.Sts2.Core.Localization;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Acts;
using MegaCrit.Sts2.Core.Nodes.Events;
using MegaCrit.Sts2.Core.Random;
using MegaCrit.Sts2.Core.Rewards;
using MegaCrit.Sts2.Core.Rooms;
using MegaCrit.Sts2.Core.Runs;
using MegaCrit.Sts2.Core.Saves;
using Sts2BalanceMod.Sts2BalanceModCode.Encounters;
using Sts2BalanceMod.Sts2BalanceModCode.Extensions;

namespace Sts2BalanceMod.Sts2BalanceModCode.Events;

/// <summary>
/// 冒险者尸体 (Dead Adventurer)。
/// 经典一代第一幕专属事件，仅在第 1 幕（Overgrowth / Underdocks）第 7 层以上出现。
/// 初始遇敌概率受进阶影响（未开启「致命敌人」为 25%，开启后为 35%），每次搜查 +25%。
/// 搜查可获得 30G、随机遗物或空。触发战斗后击败一代精英，全额补发未搜出的全部剩余战利品。
/// </summary>
[RegisterActEvent(typeof(Overgrowth))]
[RegisterActEvent(typeof(Underdocks))]
public sealed class DeadAdventurer : BalanceEventTemplate
{
  public override bool IsShared => true;

  public override EventLayoutType LayoutType => EventLayoutType.Combat;

  public override EncounterModel CanonicalEncounter => _enemyType switch
  {
    0 => ModelDb.Encounter<DeadAdventurerSentriesEncounter>(),
    1 => ModelDb.Encounter<DeadAdventurerNobEncounter>(),
    _ => ModelDb.Encounter<DeadAdventurerLagavulinEncounter>()
  };

  public override EventAssetProfile AssetProfile => new();

  private Godot.Node2D? SearchScene =>
    (Node as NCombatEventLayout)?.EmbeddedCombatRoom?.GetNodeOrNull<Godot.Node2D>("%CombatSceneContainer/SearchAtmosphere");

  public override void OnRoomEnter()
  {
    // NCombatEventLayout.SetEvent creates the embedded room and background before OnRoomEnter.
    // It skips the portrait VFX path. Attach only to this local room, in the same space as the actors.
    if (Node is not NCombatEventLayout { EmbeddedCombatRoom: { } room } layout
        || room.GetNodeOrNull<Godot.Control>("%CombatSceneContainer") is not { } stage
        || room.GetNodeOrNull<Godot.Control>("%EnemyContainer") is not { } enemies
        || SearchScene != null)
      return;

    // Combat layouts don't preload the default portrait's VfxPath.
    Godot.Node2D scene = Godot.GD.Load<Godot.PackedScene>(ModAssetPaths.EventVfx("dead_adventurer"))
      .Instantiate<Godot.Node2D>();
    stage.AddChild(scene);
    if (room.Background != null)
      room.Background.Visible = false;
    scene.Call("configure", enemies, layout.GetNode<Godot.Control>("%OptionsContainer"));
    void SyncVolume()
    {
      var settings = SaveManager.Instance.SettingsSave;
      float ambient = settings.VolumeMaster * settings.VolumeAmbience;
      float sound = settings.VolumeMaster * settings.VolumeSfx;
      scene.Call("set_mix", ambient * ambient, sound * sound);
    }

    SyncVolume();
    var timer = new Godot.Timer { Name = "MixTimer", WaitTime = 0.25, Autostart = true };
    timer.Timeout += SyncVolume;
    scene.AddChild(timer);
    scene.Call("start_search", _enemyType);
  }

  private const int GoldRewardAmount = 30;
  private const int EncounterChanceRamp = 25;

  private static int EncounterChanceStart => AscensionHelper.GetValueIfAscension(AscensionLevel.DeadlyEnemies, 35, 25);

  public override bool IsAllowed(IRunState runState) =>
    runState.CurrentActIndex == 0 && runState.TotalFloor >= 7;

  private int _numSearches;
  private int _enemyType;
  private List<RewardType> _rewards = [];

  internal enum RewardType { Gold, Relic, Nothing, Combat }

  protected override IEnumerable<DynamicVar> CanonicalVars =>
  [
    new IntVar("EncounterChance", EncounterChanceStart),
    new IntVar("SearchGold", GoldRewardAmount)
  ];

  public override void CalculateVars()
  {
    _numSearches = 0;
    _enemyType = Rng?.NextInt(3) ?? 0;

    _rewards = [RewardType.Gold, RewardType.Relic, RewardType.Nothing];
    if (Rng != null)
    {
      for (int i = _rewards.Count - 1; i > 0; i--)
      {
        int j = Rng.NextInt(i + 1);
        (_rewards[i], _rewards[j]) = (_rewards[j], _rewards[i]);
      }
    }

    DynamicVars["EncounterChance"].BaseValue = EncounterChanceStart;
  }

  public override LocString InitialDescription
  {
    get
    {
      string key = _enemyType switch
      {
        0 => "STS2_BALANCE_MOD_EVENT_DEAD_ADVENTURER.pages.INITIAL.description.SENTRIES",
        1 => "STS2_BALANCE_MOD_EVENT_DEAD_ADVENTURER.pages.INITIAL.description.NOB",
        _ => "STS2_BALANCE_MOD_EVENT_DEAD_ADVENTURER.pages.INITIAL.description.LAGAVULIN"
      };
      return L10NLookup(key);
    }
  }

  protected override IReadOnlyList<EventOption> GenerateInitialOptions() =>
  [
    Option(Search),
    Option(Leave)
  ];

  internal RewardType RollSearch(Rng? rng) =>
      rng != null && rng.NextInt(100) < DynamicVars["EncounterChance"].IntValue
          ? RewardType.Combat : _rewards[0];

  private async Task Search()
  {
    if (RollSearch(Rng) == RewardType.Combat)
    {
      await TriggerCombat();
    }
    else
    {
      await GrantReward();
    }
  }

  private Task TriggerCombat()
  {
    SearchScene?.Call("awaken");
    SetEventState(
      PageDescription("FIGHT"),
      [Option(EnterCombat, "FIGHT")]);
    return Task.CompletedTask;
  }

  private Task EnterCombat()
  {
    Player? owner = Owner;
    if (owner == null)
      return Task.CompletedTask;

    EncounterModel encounter = CanonicalEncounter;

    List<Reward> rewards =
    [
      new CardReward(CardCreationOptions.ForRoom(owner, RoomType.Elite), 3, owner),
      new GoldReward(25, 35, owner)
    ];

    foreach (RewardType rewardType in _rewards)
    {
      switch (rewardType)
      {
        case RewardType.Gold:
          rewards.Add(new GoldReward(DynamicVars["SearchGold"].IntValue, owner));
          break;
        case RewardType.Relic:
          RelicModel? relic = RelicFactory.PullNextRelicForRewardFromFront(owner)?.ToMutable();
          if (relic != null)
            rewards.Add(new RelicReward(relic, owner));
          break;
      }
    }

    if (SearchScene is { } scene)
    {
      scene.GetNode<Godot.Timer>("MixTimer").Stop();
      scene.Call("begin_combat");
    }
    EnterCombatWithoutExitingEvent(encounter, rewards, false);
    return Task.CompletedTask;
  }

  private async Task GrantReward()
  {
    _numSearches++;
    DynamicVars["EncounterChance"].BaseValue += EncounterChanceRamp;

    RewardType reward = _rewards[0];
    _rewards.RemoveAt(0);
    bool wasLastReward = _numSearches >= 3;
    SearchScene?.Call("found", reward.ToString(), _numSearches);

    Player? owner = Owner;
    if (owner != null)
    {
      switch (reward)
      {
        case RewardType.Gold:
          await PlayerCmd.GainGold(DynamicVars["SearchGold"].IntValue, owner);
          break;
        case RewardType.Nothing:
          break;
        case RewardType.Relic:
          RelicModel? relic = RelicFactory.PullNextRelicForRewardFromFront(owner)?.ToMutable();
          if (relic != null)
          {
            SearchScene?.GetNode<Godot.Node2D>("Clues").Set("icon", relic.Icon);
            await RelicCmd.Obtain(relic, owner);
          }
          break;
      }
    }

    if (wasLastReward)
    {
      SetEventFinished(PageDescription("SUCCESS"));
    }
    else
    {
      string pageKey = reward switch
      {
        RewardType.Gold => "GOLD",
        RewardType.Relic => "RELIC",
        _ => "NOTHING"
      };
      SetEventState(PageDescription(pageKey), GetPostRewardOptions());
    }
  }

  private IReadOnlyList<EventOption> GetPostRewardOptions()
  {
    if (_numSearches >= 3)
    {
      return [Option(Leave, "SUCCESS")];
    }

    return
    [
      Option(Search),
      Option(Leave)
    ];
  }

  private Task Leave()
  {
    SearchScene?.Call("leave");
    SetEventFinished(PageDescription("LEAVE"));
    return Task.CompletedTask;
  }
}
