using HarmonyLib;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Entities.Relics;
using MegaCrit.Sts2.Core.Events;
using MegaCrit.Sts2.Core.Factories;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Localization;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Acts;
using MegaCrit.Sts2.Core.Models.CardPools;
using MegaCrit.Sts2.Core.Models.Cards;
using MegaCrit.Sts2.Core.Models.Characters;
using MegaCrit.Sts2.Core.Models.Relics;
using MegaCrit.Sts2.Core.Random;
using MegaCrit.Sts2.Core.Runs;
using MegaCrit.Sts2.Core.Timeline;
using MegaCrit.Sts2.Core.Unlocks;
using RandomForeseer.Data;
using RandomForeseer.HoverTips;
using RandomForeseer.OutOfCombat;
using RandomForeseer.Tests.Infrastructure;
using Sts2BalanceMod.Sts2BalanceModCode.Events;
using Sts2BalanceMod.Sts2BalanceModCode.Encounters;
using Sts2BalanceMod.Sts2BalanceModCode.Minigames;
using Sts2BalanceMod.Sts2BalanceModCode.Relics;

namespace RandomForeseer.Tests.OutOfCombat;

[Collection(GameTestCollection.Name)]
public sealed class BalanceForeseerEventTests() : GameTestBase(isolateGraphSourceServices: true)
{
  private static Type Adapter => typeof(PearlDive).Assembly.GetType(
      "Sts2BalanceMod.Sts2BalanceModCode.Runtime.RandomForeseerEvents", true)!;

  private static object CreateAdapter() => Activator.CreateInstance(Adapter, [typeof(EventOptionPrediction).Assembly])!;

  private static readonly ModSettings Settings = new();

  private static bool ReadSettings(ref ModSettings __result)
  {
    __result = Settings;
    return false;
  }

  // Supply single-player context without starting a network session or the native localizer.
  private static bool IsPlaying(ModSettings __0, ref bool __result)
  {
    __result = __0.SingleplayerPredictionEnabled;
    return false;
  }

  private static bool Format(LocString __instance, ref string __result)
  {
    __result = __instance.LocEntryKey;
    return false;
  }

  [Fact]
  public void OptionAndBoardFollowGlobalAndPerEventTogglesWithoutRerolling()
  {
    var harmony = new Harmony($"EventForecast.{Guid.NewGuid():N}");
    var registry = AccessTools.Field(typeof(EventOptionPrediction), "Registry").GetValue(null)!;
    var entries = (System.Collections.IDictionary)AccessTools.Field(registry.GetType(), "_predictors").GetValue(registry)!;
    try
    {
      var type = typeof(BalanceForeseerEventTests);
      harmony.Patch(AccessTools.PropertyGetter(typeof(ModData), "Settings"), prefix: new HarmonyMethod(type, nameof(ReadSettings)));
      harmony.Patch(AccessTools.Method(typeof(ModSettingsExtensions), "get_IsPredictionEnabled"),
          prefix: new HarmonyMethod(type, nameof(IsPlaying)));
      harmony.Patch(AccessTools.Method(typeof(LocString), "GetFormattedText", Type.EmptyTypes),
          prefix: new HarmonyMethod(type, nameof(Format)));
      var adapter = CreateAdapter();
      Func<string, bool> enabled = id => id == "E10";
      Assert.Empty((IReadOnlyList<string>)AccessTools.Method(Adapter, "Bind").Invoke(adapter, [enabled])!);
      var allows = (Func<string, bool>)AccessTools.Field(Adapter, "_allows").GetValue(adapter)!;
      var player = CreatePlayer();
      ModelDb.Inject(typeof(WheelOfChange));
      var wheel = (WheelOfChange)ModelDb.Event<WheelOfChange>().ToMutable();
      var key = wheel.Id.Entry;
      var option = new EventOption(wheel, () => Task.CompletedTask, new LocString("events", "title"),
          new LocString("events", "body"), $"{key}.pages.INITIAL.options.PLAY", []);
      wheel.Owner = player;
      wheel.Rng = new Rng(37);
      wheel.CalculateVars();
      EventOptionEventModelMap.Register(option, wheel);
      var roll = AccessTools.Method(typeof(WheelOfChange), "Roll").CreateDelegate<Func<Rng, int, int>>();
      int expected;
      do
      {
        wheel.Rng.NextInt(23);
        expected = roll(new Rng(wheel.Rng.ToSerializable()), player.RunState.CurrentActIndex);
      } while (expected == 1);
      var before = wheel.Rng.ToSerializable().counter;
      Settings.SingleplayerPredictionEnabled = false;
      Assert.False(allows(key));
      Assert.Empty(EventOptionPrediction.GetHoverTips(option));
      Settings.SingleplayerPredictionEnabled = true;
      Settings.EventOptionPredictionEnabled = false;
      Assert.False(allows(key));
      Assert.Empty(EventOptionPrediction.GetHoverTips(option));
      Settings.EventOptionPredictionEnabled = true;
      Settings.DisabledEventOptionPredictions.Add(key);
      Assert.False(allows(key));
      Assert.Empty(EventOptionPrediction.GetHoverTips(option));
      Settings.DisabledEventOptionPredictions.Clear();
      Assert.True(allows(key));
      for (int i = 0; i < 3; i++)
      {
        var tip = Assert.IsType<HoverTip>(Assert.Single(EventOptionPrediction.GetHoverTips(option)));
        string prize = (string)AccessTools.Method(typeof(WheelOfChange), "PrizeKey").Invoke(wheel, [expected])!;
        Assert.Equal(prize + ".description", tip.Description);
      }
      Assert.Equal(before, wheel.Rng.ToSerializable().counter);
      Assert.Equal(expected, roll(wheel.Rng, player.RunState.CurrentActIndex));
    }
    finally
    {
      harmony.UnpatchAll(harmony.Id);
      entries.Remove(typeof(WheelOfChange));
      Settings.SingleplayerPredictionEnabled = true;
      Settings.EventOptionPredictionEnabled = true;
      Settings.DisabledEventOptionPredictions.Clear();
    }
  }

  [Fact]
  public void RegistersEnabledEventsExactlyOnceInUpstreamRegistry()
  {
    var registry = (EventPredictionRegistry)AccessTools.Field(typeof(EventOptionPrediction), "Registry").GetValue(null)!;
    var entries = (System.Collections.IDictionary)AccessTools.Field(registry.GetType(), "_predictors").GetValue(registry)!;
    var existing = registry.RegisteredTypes.ToHashSet();
    try
    {
      var adapter = CreateAdapter();
      var bind = AccessTools.Method(Adapter, "Bind");
      Func<string, bool> enabled = id => id != "E09";
      Assert.Empty((IReadOnlyList<string>)bind.Invoke(adapter, [enabled])!);
      Assert.DoesNotContain(typeof(MindBloom), registry.RegisteredTypes);
      enabled = _ => true;
      Assert.Empty((IReadOnlyList<string>)bind.Invoke(adapter, [enabled])!);
      Type[] added = [typeof(WheelOfChange), typeof(MatchAndKeep), typeof(PearlDive),
          typeof(DeadAdventurer), typeof(CursedTome), typeof(TheLibrary), typeof(MindBloom),
          typeof(Colosseum), typeof(Augmenter)];
      Assert.True(added.ToHashSet().SetEquals(registry.RegisteredTypes.Except(existing)));
      var transform = (Delegate)AccessTools.Field(Adapter, "_transform").GetValue(adapter)!;
      Assert.NotNull(transform.DynamicInvoke(new Rng(17), 2));
    }
    finally
    {
      foreach (var type in registry.RegisteredTypes.Except(existing).ToList())
        entries.Remove(type);
    }
  }

  [Fact]
  public void WheelMatchesEveryActAndDoesNotConsumeTheLiveStream()
  {
    var roll = AccessTools.Method(typeof(WheelOfChange), "Roll").CreateDelegate<Func<Rng, int, int>>();
    var copy = AccessTools.Method(Adapter, "Copy").CreateDelegate<Func<Rng, Rng>>();
    var results = new HashSet<int>();
    for (int act = 0; act < 3; act++)
    {
      var live = new Rng(417);
      var reference = new Rng(417);
      for (int i = 0; i < 64; i++)
      {
        int preview = roll(copy(live), act);
        Assert.Equal(preview, roll(copy(live), act));
        for (int skip = 0; skip < act; skip++)
          reference.NextInt(1);
        Assert.Equal(reference.NextInt(6), preview);
        Assert.Equal(preview, roll(live, act));
        Assert.Equal(reference.ToSerializable().counter, live.ToSerializable().counter);
        results.Add(preview);
      }
    }
    Assert.Equal(6, results.Count);
  }

  [Fact]
  public void MatchPreviewShowsTheSameCardsWithoutDealingOrDiscoveringThem()
  {
    var player = CardPlayer();
    ModelDb.Inject(typeof(MatchAndKeep));
    var game = (MatchAndKeep)ModelDb.Event<MatchAndKeep>().ToMutable();
    var option = Option(game, "RULES.options.PLAY");
    game.Owner = player;
    game.Rng = new Rng(47);
    var before = game.Rng.ToSerializable().counter;
    var tips = Preview("Match", game, option);
    Assert.Equal(6, tips.Count);
    Assert.All(tips, tip => Assert.Null(tip.CanonicalModel));
    Assert.Equal(before, game.Rng.ToSerializable().counter);
    var deal = new MatchAndKeepMinigame(player, game.Rng, game.DynamicVars["Attempts"].IntValue, player.RunState.CurrentActIndex);
    Assert.Equal(deal.Canonicals.Select(c => c.Id), tips.Cast<CardHoverTip>().Select(tip => tip.Card.Id));
    Assert.All(deal.PairIndices.Index(), pair => Assert.Equal(deal.Canonicals[pair.Item].Id, deal.Cards[pair.Index].Id));
  }

  [Fact]
  public void LibraryReadsTheCurrentChoiceCountAndCopiesRewardRng()
  {
    var player = CardPlayer();
    ModelDb.Inject(typeof(TheLibrary));
    var library = (TheLibrary)ModelDb.Event<TheLibrary>().ToMutable();
    var option = Option(library, "INITIAL.options.READ");
    library.Owner = player;
    library.DynamicVars["CardChoiceCount"].BaseValue = 3;
    var before = player.PlayerRng.Rewards.ToSerializable().counter;
    var first = Preview("Library", library, option).Cast<CardHoverTip>().Select(t => t.Card.Id).ToList();
    var second = Preview("Library", library, option).Cast<CardHoverTip>().Select(t => t.Card.Id).ToList();
    Assert.Equal(3, first.Count);
    Assert.Equal(first, second);
    Assert.Equal(before, player.PlayerRng.Rewards.ToSerializable().counter);
    Assert.Empty(player.Deck.Cards);
  }

  [Fact]
  public void AugmenterUsesNicheRngAndMakesOneBundlePerSelection()
  {
    var player = CardPlayer();
    ModelDb.Inject(typeof(Augmenter));
    var lab = (Augmenter)ModelDb.Event<Augmenter>().ToMutable();
    var option = Option(lab, "INITIAL.options.TRANSFORM");
    lab.Owner = player;
    foreach (var card in new[] { ModelDb.Card<Anger>().ToMutable(), ModelDb.Card<PommelStrike>().ToMutable() })
    {
      card.Owner = player;
      player.Deck._cards.Add(card);
    }
    var adapter = CreateAdapter();
    var toggle = AccessTools.Field(Adapter, "_transformEnabled");
    var predict = AccessTools.Method(Adapter, "TransformOptions");
    var rng = player.RunState.Rng.Niche;
    var before = rng.ToSerializable().counter;
    Assert.Empty((IReadOnlyList<IHoverTip>)predict.Invoke(adapter, [lab, option])!);
    toggle.SetValue(adapter, (Func<bool>)(() => true));
    var tips = (IReadOnlyList<IHoverTip>)predict.Invoke(adapter, [lab, option])!;
    Assert.Equal(lab.DynamicVars.Cards.IntValue, tips.Count);
    foreach (var tip in tips)
      Assert.Equal(PredictionCardBundleKind.Transform, Assert.IsType<PredictionCardBundleHoverTip>(tip).Kind);
    Assert.Equal(before, rng.ToSerializable().counter);
    Assert.Equal(2, player.Deck.Cards.Count);
  }

  private static readonly List<ModelId> PredictedRelics = [];

  // A real relic tip loads a Godot texture. Record the model chosen by the upstream simulator instead.
  private static bool RecordRelic(RelicModel relic, ref IHoverTip __result)
  {
    PredictedRelics.Add(relic.Id);
    __result = default(HoverTip);
    return false;
  }

  [Fact]
  public void ArenaRespectsFairModeAndNeverRemovesRewardsFromTheRealBag()
  {
    var player = CreatePlayer();
    ModelDb.Inject(typeof(Colosseum));
    ModelDb.Inject(typeof(OldCoin));
    ModelDb.Inject(typeof(Pantograph));
    var source = (Colosseum)ModelDb.Event<Colosseum>().ToMutable();
    var option = Option(source, "POST_FIRST.options.FIGHT_AGAIN");
    source.Owner = player;
    RelicModel[] rewards = [ModelDb.Relic<OldCoin>(), ModelDb.Relic<Pantograph>()];
    player.RelicGrabBag.Populate(rewards, new Rng(17));
    player.RunState.SharedRelicGrabBag.Populate(rewards, new Rng(11));
    var adapter = CreateAdapter();
    var predict = AccessTools.Method(Adapter, "Arena");
    Assert.Empty((IReadOnlyList<IHoverTip>)predict.Invoke(adapter, [source, option])!);
    AccessTools.Field(Adapter, "_fairMode").SetValue(adapter, (Func<bool>)(() => false));
    var harmony = new Harmony($"ArenaPreview.{Guid.NewGuid():N}");
    try
    {
      harmony.Patch(AccessTools.Method(typeof(PredictionHoverTipFactory), "Relic"),
          prefix: new HarmonyMethod(typeof(BalanceForeseerEventTests), nameof(RecordRelic)));
      PredictedRelics.Clear();
      predict.Invoke(adapter, [source, option]);
      Assert.All(rewards, r => Assert.True(player.RelicGrabBag.Contains(r)));
      Assert.All(rewards, r => Assert.True(player.RunState.SharedRelicGrabBag.Contains(r)));
      Assert.Equal([
          RelicFactory.PullNextRelicFromFront(player, RelicRarity.Rare).Id,
          RelicFactory.PullNextRelicFromFront(player, RelicRarity.Uncommon).Id], PredictedRelics);
    }
    finally
    {
      harmony.UnpatchAll(harmony.Id);
    }
  }

  [Fact]
  public void MindBloomPreviewRollsTheSameBossAndBothEnhancements()
  {
    ModelDb.Inject(typeof(MindBloomGuardian));
    ModelDb.Inject(typeof(MindBloomHexaghost));
    ModelDb.Inject(typeof(MindBloomSlimeBoss));
    var picker = typeof(MindBloom).Assembly.GetType(typeof(MindBloom).Namespace + ".MindBloomSecondFight")!;
    var roll = AccessTools.Method(picker, "Roll");
    var live = new Rng(27);
    for (int i = 0; i < 24; i++)
    {
      var before = live.ToSerializable().counter;
      var preview = roll.Invoke(null, [new Rng(live.ToSerializable())]);
      Assert.Equal(before, live.ToSerializable().counter);
      Assert.Equal(preview, roll.Invoke(null, [live]));
    }
  }

  private static EventOption Option(EventModel source, string name) =>
      new(source, () => Task.CompletedTask, new LocString("events", "title"), new LocString("events", "body"),
          $"{source.Id.Entry}.pages.{name}", []);

  private static IReadOnlyList<IHoverTip> Preview(string method, EventModel source, EventOption option) =>
      (IReadOnlyList<IHoverTip>)AccessTools.Method(Adapter, method).Invoke(CreateAdapter(), [source, option])!;

  internal static Player CardPlayer()
  {
    var player = CreatePlayer();
    ModelDb.Inject(typeof(IroncladCardPool));
    ModelDb.Inject(typeof(CurseCardPool));
    Type[] cards = [typeof(Bash), typeof(Anger), typeof(PommelStrike), typeof(ShrugItOff),
        typeof(Shockwave), typeof(Offering), typeof(Clumsy), typeof(Injury)];
    foreach (var type in cards)
      ModelDb.Inject(type);
    player.UnlockState._unlockedEpochIds.UnionWith(EpochModel.AllEpochIds);
    player.Character.CardPool._allCards = [ModelDb.Card<Bash>(), ModelDb.Card<Anger>(), ModelDb.Card<PommelStrike>(),
        ModelDb.Card<ShrugItOff>(), ModelDb.Card<Shockwave>(), ModelDb.Card<Offering>()];
    var curses = ModelDb.CardPool<CurseCardPool>();
    curses._allCards = [ModelDb.Card<Clumsy>(), ModelDb.Card<Injury>()];
    ModelDb._allCardPools = [player.Character.CardPool, curses];
    return player;
  }

  [Fact]
  public void BookPreviewUsesOwnedRelicsAndSkipsAllRealRandomDraws()
  {
    var player = CreatePlayer();
    ModelDb.Inject(typeof(CursedTome));
    ModelDb.Inject(typeof(Necronomicon));
    ModelDb.Inject(typeof(Enchiridion));
    ModelDb.Inject(typeof(NilrysCodex));
    var tome = (CursedTome)ModelDb.Event<CursedTome>().ToMutable();
    tome.Owner = player;
    tome.Rng = new Rng(3);
    player.AddRelicInternal(ModelDb.Relic<Necronomicon>().ToMutable(), silent: true);
    player.AddRelicInternal(ModelDb.Relic<Enchiridion>().ToMutable(), silent: true);
    var draw = AccessTools.Method(typeof(CursedTome), "GetRandomBook").CreateDelegate<Func<Rng, RelicModel>>(tome);
    var copy = AccessTools.Method(Adapter, "Copy").CreateDelegate<Func<Rng, Rng>>();
    var before = tome.Rng.ToSerializable().counter;
    Assert.IsType<NilrysCodex>(draw(copy(tome.Rng)));
    Assert.IsType<NilrysCodex>(draw(copy(tome.Rng)));
    Assert.Equal(before, tome.Rng.ToSerializable().counter);
    Assert.IsType<NilrysCodex>(draw(tome.Rng));
    Assert.Equal(2, player.Relics.Count);
  }

  [Fact]
  public void SearchReadsCurrentChanceAndLeavesTheRewardQueueInPlace()
  {
    ModelDb.Inject(typeof(DeadAdventurer));
    var source = (DeadAdventurer)ModelDb.Event<DeadAdventurer>().ToMutable();
    source.Rng = new Rng(31);
    source.CalculateVars();
    var roll = AccessTools.Method(typeof(DeadAdventurer), "RollSearch");
    var copy = AccessTools.Method(Adapter, "Copy").CreateDelegate<Func<Rng, Rng>>();
    string? Peek() => roll.Invoke(source, [copy(source.Rng)])!.ToString();
    int before = source.Rng.ToSerializable().counter;
    source.DynamicVars["EncounterChance"].BaseValue = 0;
    string? reward = Peek();
    Assert.NotEqual("Combat", reward);
    source.DynamicVars["EncounterChance"].BaseValue = 100;
    Assert.Equal("Combat", Peek());
    source.DynamicVars["EncounterChance"].BaseValue = 0;
    Assert.Equal(reward, Peek());
    Assert.Equal(before, source.Rng.ToSerializable().counter);
    Assert.Equal(reward, roll.Invoke(source, [source.Rng])!.ToString());
  }

  private static Player CreatePlayer()
  {
    ModelDb.Inject(typeof(Ironclad));
    ModelDb.Inject(typeof(Overgrowth));
    ModelDb.Inject(typeof(MultiplayerScalingModel));
    var player = new Player(ModelDb.Character<Ironclad>(), 1, 80, 80, 3, 99, 3, 0,
        new RelicGrabBag(), new UnlockState([], [], 2));
    RunState.CreateForTest([player], [ModelDb.Act<Overgrowth>()], seed: "balance-events");
    return player;
  }
}
