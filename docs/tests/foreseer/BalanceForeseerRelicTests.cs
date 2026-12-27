using System.Reflection;
using System.Text.Json;
using HarmonyLib;
using MegaCrit.Sts2.Core.Combat;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Context;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Factories;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Cards;
using MegaCrit.Sts2.Core.Models.Enchantments;
using MegaCrit.Sts2.Core.Nodes.CommonUi;
using MegaCrit.Sts2.Core.Models.Powers;
using MegaCrit.Sts2.Core.Models.Relics;
using MegaCrit.Sts2.Core.Random;
using MegaCrit.Sts2.Core.Runs;
using MegaCrit.Sts2.Core.ValueProps;
using RandomForeseer.InCombat.Mirrors;
using RandomForeseer.InCombat.Mirrors.Cards;
using RandomForeseer.InCombat.Simulation;
using RandomForeseer.OutOfCombat;
using RandomForeseer.Tests.Infrastructure;
using RandomForeseer.Tests.OutOfCombat;
using Sts2BalanceMod.Sts2BalanceModCode.Patches.Relics;
using B = Sts2BalanceMod.Sts2BalanceModCode.Relics;

namespace RandomForeseer.Tests.Combat;

[Collection(GameTestCollection.Name)]
public sealed class BalanceForeseerRelicTests() : GameTestBase(allowInference: true, isolateGraphSourceServices: true)
{
  private static readonly Type Adapter = typeof(B.DeadBranch).Assembly.GetType(
      "Sts2BalanceMod.Sts2BalanceModCode.Runtime.RandomForeseerRelics", true)!;

  [Fact]
  public void InterfacesBind()
  {
    using var binding = new Binding();
  }

  [Fact]
  public void DisabledOptionsDoNotInstallAnyOptionalHooks()
  {
    var harmony = new Harmony($"DisabledRelicForecast.{Guid.NewGuid():N}");
    var empty = Activator.CreateInstance(Adapter, [harmony, typeof(B.DeadBranch).Assembly])!;
    Func<string, bool> disabled = _ => false;
    var warnings = (IReadOnlyList<string>)AccessTools.Method(Adapter, "Bind").Invoke(empty, [disabled])!;
    Assert.Empty(warnings);
    Assert.Empty(harmony.GetPatchedMethods());
    var player = BalanceForeseerEventTests.CardPlayer();
    Assert.Equal(888, Equip<SignetRing>(player).DynamicVars.Gold.IntValue);
    Assert.Equal(10, Equip<SturdyClamp>(player).DynamicVars.Block.IntValue);
    Assert.Equal(6, Equip<SandCastle>(player).DynamicVars.Cards.IntValue);
  }

  internal static T Equip<T>(Player player) where T : RelicModel
  {
    ModelDb.Inject(typeof(T));
    var relic = (T)ModelDb.Relic<T>().ToMutable();
    player.AddRelicInternal(relic, silent: true);
    return relic;
  }

  private static int Counter(Rng rng) => rng.ToSerializable().counter;

  private static void SetupPool(TestCombat game)
  {
    var source = BalanceForeseerEventTests.CardPlayer();
    TestCombat.SetBackingField(game.Player, nameof(Player.UnlockState), source.UnlockState);
    game.Player._runState = game.Source.RunState;
  }

  [Fact]
  public void SpoonUsesOneSimulatedRollAndKeepsWitherExhausted()
  {
    using var binding = new Binding();
    using var game = new TestCombat();
    var relic = Equip<B.StrangeSpoon>(game.Player);
    var card = game.ArrangeCard<Fuel>();
    var wither = game.ArrangeCard<Wither>();
    wither.ExhaustOnNextPlay = true;
    var live = game.Source.RunState.Rng.CombatCardSelection;
    var expected = new Rng(live.ToSerializable());
    int start = Counter(live);
    game.BeginPrediction();
    var sim = game.Simulator;
    var predicted = game.Predicted(card);
    for (int i = 0; i < 12; i++)
    {
      var location = CardResultLocationMirrors.GetResultLocation(sim, predicted);
      Assert.Equal(expected.NextBool() ? PileType.Discard : PileType.Exhaust, location.pileType);
    }
    Assert.Equal(PileType.Exhaust, CardResultLocationMirrors.GetResultLocation(sim, game.Predicted(wither)).pileType);
    Assert.Equal(Counter(expected), Counter(sim.Rng.CombatCardSelection));
    Assert.Equal(start, Counter(live));
    Assert.Equal(50, relic.DynamicVars["Chance"].IntValue);
  }

  [Theory]
  [InlineData(0, 1)]
  [InlineData(100, 0)]
  public void SpoonPrecedesBranch(int chance, int generated)
  {
    using var binding = new Binding();
    using var game = new TestCombat();
    SetupPool(game);
    Equip<B.StrangeSpoon>(game.Player).DynamicVars["Chance"].BaseValue = chance;
    Equip<B.DeadBranch>(game.Player);
    var fuel = game.ArrangeCard<Fuel>();
    game.BeginPrediction();
    var sim = game.Simulator;
    int before = Counter(sim.Rng.CombatCardGeneration);
    sim.ManualPlay(game.Predicted(fuel), null, out _);
    var state = sim.State.GetPlayerCombatState(game.Player);
    Assert.Equal(generated, state.Hand.Cards.Count);
    Assert.Equal(generated, state.ExhaustPile.Cards.Count);
    Assert.Equal(1 - generated, state.DiscardPile.Cards.Count);
    Assert.Equal(before + generated, Counter(sim.Rng.CombatCardGeneration));
    Assert.Equal(before, Counter(game.Source.RunState.Rng.CombatCardGeneration));
  }

  [Fact]
  public void EtherealBranchRetainsOnlyGeneratedCards()
  {
    using var binding = new Binding();
    using var game = new TestCombat();
    SetupPool(game);
    Equip<B.DeadBranch>(game.Player).DynamicVars.Cards.BaseValue = 2;
    var source = game.ArrangeCard<StrikeIronclad>();
    game.BeginPrediction();
    var sim = game.Simulator;
    sim.Exhaust(game.Predicted(source), causedByEthereal: true);
    var hand = sim.State.GetPlayerCombatState(game.Player).Hand.Cards;
    Assert.Equal(2, hand.Count);
    Assert.All(hand, card => Assert.True(card.Preview._hasSingleTurnRetain));
    Assert.False(source._hasSingleTurnRetain);
  }

  [Fact]
  public void CodexOffersUpgradesWithoutAssumingAChoice()
  {
    using var binding = new Binding();
    using var game = new TestCombat();
    SetupPool(game);
    Equip<B.NilrysCodex>(game.Player).DynamicVars.Cards.BaseValue = 2;
    game.BeginPrediction();
    var sim = game.Simulator;
    var live = game.Source.RunState.Rng.CombatCardGeneration;
    int before = Counter(live);
    HookMirrors.BeforeFlush(sim, game.Player);
    var options = Assert.Single(sim.History.OfType<CombatPredictionCardGenerationOptionsEntry>());
    Assert.Equal(2, options.PreviewCards.Count);
    Assert.All(options.PreviewCards, card => Assert.True(card.IsUpgraded));
    Assert.Empty(sim.State.GetPlayerCombatState(game.Player).DrawPile.Cards);
    Assert.True(Counter(sim.Rng.CombatCardGeneration) > before);
    Assert.Equal(before, Counter(live));
  }

  [Fact]
  public void RepeatedForecastLeavesRelicCountersUntouched()
  {
    using var binding = new Binding();
    using var game = new TestCombat();
    var dial = Equip<B.Sundial>(game.Player);
    dial.ShufflesSeen = 2;
    dial.DynamicVars.Energy.BaseValue = 4;
    var kite = Equip<B.HoveringKite>(game.Player);
    var first = game.ArrangeCard<StrikeIronclad>();
    var second = game.ArrangeCard<DefendIronclad>();
    game.BeginPrediction();
    var sim = game.Simulator;
    sim.State.CurrentSide = CombatSide.Player;
    HookMirrors.AfterShuffle(sim, game.Player);
    HookMirrors.AfterShuffle(sim, game.Player);
    Assert.Equal(4, sim.State.GetPlayerCombatState(game.Player).Energy);
    sim.Discard(game.Predicted(first));
    sim.Discard(game.Predicted(second));
    Assert.Equal(5, sim.State.GetPlayerCombatState(game.Player).Energy);
    Assert.Equal(2, dial.ShufflesSeen);
    Assert.False(kite.DiscardedThisTurn);
  }

  [Fact]
  public void NecronomiconOnlyRepeatsTheFirstQualifyingAttack()
  {
    using var binding = new Binding();
    using var game = new TestCombat();
    var book = Equip<B.Necronomicon>(game.Player);
    var low = game.ArrangeCard<StrikeIronclad>();
    var a = game.ArrangeCard<Bash>();
    var b = game.ArrangeCard<Bash>();
    game.BeginPrediction();
    var sim = game.Simulator;
    Assert.Equal(1, game.Predicted(low).GeneratePlayCount(sim, game.Enemy));
    Assert.Equal(2, game.Predicted(a).GeneratePlayCount(sim, game.Enemy));
    Assert.Equal(1, game.Predicted(b).GeneratePlayCount(sim, game.Enemy));
    Assert.Equal(2, book.ModifyCardPlayCount(b, game.Enemy, 1));
  }

  [Fact]
  public void CandleLosesDynamicHpOnCurse()
  {
    using var binding = new Binding();
    using var game = new TestCombat();
    Equip<B.BlueCandle>(game.Player).DynamicVars.HpLoss.BaseValue = 2;
    var curse = game.ArrangeCard<Injury>();
    game.BeginPrediction();
    var sim = game.Simulator;
    var card = game.Predicted(curse);
    Assert.True(sim.CanPlay(card));
    sim.ManualPlay(card, null, out _);
    Assert.Single(sim.State.GetPlayerCombatState(game.Player).ExhaustPile.Cards);
    Assert.Equal(98, sim.State.GetCreature(game.Player.Creature).CurrentHp);
    Assert.Equal(100, game.Player.Creature.CurrentHp);
  }

  [Fact]
  public void PillsOnlyRemovePredictedDebuffs()
  {
    using var binding = new Binding();
    using var game = new TestCombat();
    Equip<B.OrangePill>(game.Player);
    var weak = game.ArrangePower<WeakPower>(game.Player.Creature, 1);
    game.ArrangePower<StrengthPower>(game.Player.Creature, 2);
    var attack = game.ArrangeCard<Bash>();
    var skill = game.ArrangeCard<DefendIronclad>();
    var power = game.ArrangeCard<Defragment>();
    game.BeginPrediction();
    var sim = game.Simulator;
    void Play(CardModel card)
    {
      var predicted = game.Predicted(card);
      HookMirrors.AfterCardPlayed(sim, predicted, TestCombat.Play(predicted, game.Enemy));
    }
    Play(attack);
    Play(skill);
    Assert.True(sim.State.HasPower<WeakPower>(game.Player.Creature));
    Play(power);
    Assert.False(sim.State.HasPower<WeakPower>(game.Player.Creature));
    Assert.True(sim.State.HasPower<StrengthPower>(game.Player.Creature));
    Assert.Equal(1, weak.Amount);
    Assert.Contains(weak, game.Player.Creature.Powers);
  }

  [Theory]
  [InlineData(0, 5)]
  [InlineData(2, 5)]
  [InlineData(3, 10)]
  public void DiademCountsPlaysInSimulation(int plays, int damage)
  {
    using var binding = new Binding();
    using var game = new TestCombat();
    Equip<DiamondDiadem>(game.Player);
    var source = game.ArrangeCard<StrikeIronclad>();
    game.BeginPrediction();
    var sim = game.Simulator;
    sim.State.CurrentSide = CombatSide.Player;
    var card = game.Predicted(source);
    for (int i = 0; i < plays; i++)
      sim.History.CardPlayFinished(card, TestCombat.Play(card, game.Enemy), false);
    HookMirrors.BeforeSideTurnEnd(sim, CombatSide.Player, [game.Player.Creature]);
    sim.State.CurrentSide = CombatSide.Enemy;
    Assert.Equal(damage, HookMirrors.ModifyDamage(sim, game.Player.Creature, game.Enemy, 10m, ValueProp.Move, null, null));
    Assert.Equal(10, HookMirrors.ModifyDamage(sim, game.OtherPlayer.Creature, game.Enemy, 10m, ValueProp.Move, null, null));
  }

  [Theory]
  [InlineData(1, true, 4)]
  [InlineData(2, true, 5)]
  [InlineData(0, true, 3)]
  [InlineData(1, false, 3)]
  public void QuestionCardMatchesRealRewards(int extra, bool reward, int count)
  {
    using var binding = new Binding();
    var player = BalanceForeseerEventTests.CardPlayer();
    Equip<B.QuestionCard>(player).DynamicVars.Cards.BaseValue = extra;
    CardCreationOptions Options() => CardCreationOptions.ForNonCombatWithUniformOdds([player.Character.CardPool])
        .WithFlags(reward ? CardCreationFlags.IsCardReward : default);
    int before = Counter(player.PlayerRng.Rewards);
    var predicted = CardRewardPrediction.PredictCards(player, 3, Options());
    Assert.Equal(before, Counter(player.PlayerRng.Rewards));
    var actual = CardFactory.CreateForReward(player, 3, Options()).ToList();
    Assert.Equal(count, predicted.Count);
    Assert.Equal(actual.Select(c => c.Card.Id), predicted.Select(c => c.Id));
    Assert.Equal(count, predicted.Select(c => c.Id).Distinct().Count());
  }

  [Fact]
  public void QuestionCardUsesTheProvidedRewardStreamAndHonorsFixedCards()
  {
    using var binding = new Binding();
    var player = BalanceForeseerEventTests.CardPlayer();
    Equip<B.QuestionCard>(player);
    CardCreationOptions Options(Rng rng, bool fixedCards) =>
        CardCreationOptions.ForNonCombatWithUniformOdds([player.Character.CardPool])
            .WithFlags(CardCreationFlags.IsCardReward | (fixedCards ? CardCreationFlags.NoCardModelModifications : default))
            .WithRngOverride(rng);
    foreach (bool fixedCards in new[] { true, false })
    {
      var live = new Rng(95);
      var context = new RunPredictionContext(player);
      var options = CardRewardPrediction.CloneOptions(Options(live, fixedCards), context.GetOrCloneRng);
      var predicted = CardRewardPrediction.PredictCards(context, 3, options);
      Assert.Equal(0, Counter(live));
      var actual = CardFactory.CreateForReward(player, 3, Options(live, fixedCards)).ToList();
      Assert.Equal(fixedCards ? 3 : 4, predicted.Count);
      Assert.Equal(actual.Select(c => c.Card.Id), predicted.Select(c => c.Id));
      Assert.Equal(Counter(live), Counter(options.RngOverride!));
    }
  }

  internal static Player BasicDeck()
  {
    var player = BalanceForeseerEventTests.CardPlayer();
    ModelDb.Inject(typeof(StrikeIronclad));
    ModelDb.Inject(typeof(DefendIronclad));
    var pool = player.Character.CardPool;
    pool._allCards = [.. pool.AllCards, ModelDb.Card<StrikeIronclad>(), ModelDb.Card<DefendIronclad>()];
    pool._allCardIds = null;
    for (int i = 0; i < 4; i++)
    {
      foreach (var card in new CardModel[] { ModelDb.Card<StrikeIronclad>(), ModelDb.Card<DefendIronclad>() })
        player.Deck._cards.Add(player.RunState.CreateCard(card, player));
    }
    return player;
  }

  private static List<CardTransformation> _transforms = [];
  private static TaskCompletionSource _confirm = null!;

  private static bool Local(ref bool __result)
  {
    __result = true;
    return false;
  }

  private static bool WaitForConfirmation(ref Task __result)
  {
    __result = _confirm.Task;
    return false;
  }

  private static bool CaptureTransform(IEnumerable<CardTransformation> transformations,
      ref Task<IEnumerable<CardPileAddResult>> __result)
  {
    _transforms = transformations.ToList();
    __result = Task.FromResult<IEnumerable<CardPileAddResult>>([default]);
    return false;
  }

  [Fact]
  public async Task PandoraUsesOnlyThePlayersTransformationsStream()
  {
    using var binding = new Binding();
    var player = BasicDeck();
    var box = Equip<PandorasBox>(player);
    int before = Counter(player.RunState.Rng.Niche);
    int start = Counter(player.PlayerRng.Transformations);
    var predict = AccessTools.Method(typeof(RelicPickupPrediction), "PredictPandorasBox");
    var predicted = (IReadOnlyList<CardModel>)predict.Invoke(null, [player])!;
    Assert.Equal(start, Counter(player.PlayerRng.Transformations));
    binding.Intercept(AccessTools.Method(typeof(CardCmd), "Transform",
        [typeof(IEnumerable<CardTransformation>), typeof(Rng), typeof(CardPreviewStyle)]), nameof(CaptureTransform));
    binding.Intercept(AccessTools.Method(typeof(LocalContext), nameof(LocalContext.IsMe), [typeof(Player)]), nameof(Local));
    binding.Intercept(AccessTools.Method(typeof(PandorasBoxPatch), "ShowAndAwaitConfirmAsync"), nameof(WaitForConfirmation));
    _confirm = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
    var pickup = box.AfterObtained();
    Assert.False(pickup.IsCompleted);
    _confirm.SetResult();
    await pickup;
    Assert.Equal(8, _transforms.Count);
    Assert.Equal(predicted.Select(c => c.Id), _transforms.Select(t => t.Replacement!.Id));
    Assert.Equal(before, Counter(player.RunState.Rng.Niche));
    Assert.Equal(start + 8, Counter(player.PlayerRng.Transformations));
  }

  [Fact]
  public void PreviewingChestDoesNotSpendOmamoriOrAdvanceNiche()
  {
    using var binding = new Binding();
    var player = BalanceForeseerEventTests.CardPlayer();
    var key = Equip<B.CurseKey>(player);
    var charm = Equip<B.Omamori>(player);
    charm.CursesRemaining = 1;
    var roll = AccessTools.Method(typeof(CurseKeyPatch), "RollCurses")
        .CreateDelegate<Func<Player, int, Rng, IReadOnlyList<CardModel>>>();
    var live = player.RunState.Rng.Niche;
    var before = Counter(live);
    var predicted = roll(player, key.DynamicVars.Cards.IntValue, new Rng(live.ToSerializable()));
    Assert.Single(predicted);
    Assert.Equal(before, Counter(live));
    Assert.Equal(1, charm.DynamicVars["Curses"].IntValue);
    Assert.Equal(1, charm.CursesRemaining);
    Assert.Equal(predicted, roll(player, 1, live));
    Assert.Empty(player.Deck.Cards);
  }

  [Fact]
  public void RelicCountsResolveFromModelVariables()
  {
    using var binding = new Binding();
    var player = BalanceForeseerEventTests.CardPlayer();
    Assert.Equal(5, Equip<BrilliantScarf>(player).DynamicVars.Cards.IntValue);
    Assert.Equal(4, Equip<PreservedFog>(player).DynamicVars.Cards.IntValue);
    Assert.Equal(1, Equip<ToastyMittens>(player).DynamicVars.Cards.IntValue);
    Assert.Equal(1, Equip<B.PeacePipe>(player).DynamicVars.Cards.IntValue);
    Assert.Equal(3, Equip<B.DwarfAnvil>(player).DynamicVars.Cards.IntValue);
    Assert.Equal(1, Equip<B.SoulContract>(player).DynamicVars.Cards.IntValue);
    Assert.Equal(1, Equip<B.Enchiridion>(player).DynamicVars.Cards.IntValue);
    var inserter = Equip<B.Inserter>(player);
    Assert.Equal(2, inserter.DynamicVars["Turns"].IntValue);
    Assert.Equal(1, inserter.DynamicVars["Slots"].IntValue);
    var charm = Equip<B.NeowsTalisman>(player);
    Assert.Equal(3, charm.CombatsLeft);
    charm.CombatsLeft = 1;
    Assert.Equal(1, charm.DynamicVars["Combats"].IntValue);
    Assert.Equal(1, charm.DynamicVars["EnemyHp"].IntValue);
    Assert.Equal(25, Equip<B.DelicateDoll>(player).DynamicVars["MaxHpLossPercent"].IntValue);
  }

  [Fact]
  public void TranslatedRelicPlaceholdersExistOnEachModel()
  {
    using var binding = new Binding();
    var player = BalanceForeseerEventTests.CardPlayer();
    RelicModel[] models =
    [
      Equip<SignetRing>(player), Equip<BrilliantScarf>(player), Equip<BeautifulBracelet>(player),
      Equip<DiamondDiadem>(player), Equip<SandCastle>(player), Equip<ToastyMittens>(player),
      Equip<B.BlueCandle>(player), Equip<B.CurseKey>(player), Equip<B.DeadBranch>(player),
      Equip<B.DelicateDoll>(player), Equip<B.DwarfAnvil>(player), Equip<B.Enchiridion>(player),
      Equip<B.Inserter>(player), Equip<B.Necronomicon>(player), Equip<B.NeowsTalisman>(player),
      Equip<B.NilrysCodex>(player), Equip<B.Omamori>(player), Equip<B.PeacePipe>(player),
      Equip<B.SmilingMask>(player), Equip<B.SoulContract>(player), Equip<B.StrangeSpoon>(player)
    ];
    foreach (var lang in new[] { "eng", "zhs", "ita", "rus" })
    {
      using var json = JsonDocument.Parse(File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "balance", lang, "relics.json")));
      foreach (var model in models)
      {
        var key = model.Id.Entry;
        if (model.GetType().Assembly == typeof(B.DeadBranch).Assembly)
          key = "STS2_BALANCEMOD_" + key;
        var text = json.RootElement.GetProperty(key + ".description").GetString()!;
        foreach (System.Text.RegularExpressions.Match match in System.Text.RegularExpressions.Regex.Matches(text, @"\{(\w+)[:}]"))
          Assert.True(model.DynamicVars.ContainsKey(match.Groups[1].Value), $"{lang} {key} {match.Value}");
      }
    }
  }

  [Fact]
  public void ManualPickupsDoNotPredictRandomTargets()
  {
    using var binding = new Binding();
    var player = BasicDeck();
    var sand = Equip<SandCastle>(player);
    var bracelet = Equip<BeautifulBracelet>(player);
    var castle = AccessTools.Method(typeof(RelicPickupPrediction), "PredictSandCastle");
    var swift = AccessTools.Method(typeof(RelicPickupPrediction), "PredictBeautifulBracelet");
    var ctx = new RunPredictionContext(player);
    int start = Counter(ctx.Rng.NonCombatGeneration);
    Assert.Empty((IReadOnlyList<CardModel>)castle.Invoke(null, [player, sand.DynamicVars.Cards.IntValue])!);
    Assert.Empty((IReadOnlyList<CardModel>)swift.Invoke(null, [ctx, bracelet])!);
    Assert.Equal(start, Counter(ctx.Rng.NonCombatGeneration));
  }

  [Fact]
  public void SandCastlePreviewFollowsSelectionWithoutAdvancingLiveRng()
  {
    using var binding = new Binding();
    var player = BasicDeck();
    var relic = Equip<SandCastle>(player);
    Assert.Equal(3, relic.DynamicVars.Cards.IntValue);
    Assert.Equal(3, relic.DynamicVars["RandomCards"].IntValue);
    relic.DynamicVars["RandomCards"].BaseValue = 2;
    var draw = AccessTools.Method(typeof(SandCastlePatch), "Draw")
        .CreateDelegate<Func<SandCastle, Rng, IReadOnlySet<CardModel>?, List<CardModel>>>();
    var rng = player.RunState.Rng.Niche;
    int before = Counter(rng);
    var chosen = player.Deck.Cards.Take(3).ToHashSet();
    var predicted = draw(relic, new Rng(rng.ToSerializable()), chosen);
    Assert.Equal(2, predicted.Count);
    Assert.Empty(predicted.Intersect(chosen));
    Assert.Equal(before, Counter(rng));
    foreach (var card in chosen)
    {
      card.UpgradeInternal();
      card.FinalizeUpgradeInternal();
    }
    Assert.Equal(predicted, draw(relic, rng, null));
  }

  private static decimal _amount;
  private static bool CaptureAmount(decimal amount, ref Task __result)
  {
    _amount = amount;
    __result = Task.CompletedTask;
    return false;
  }

  [Fact]
  public async Task GoldAndBlockAreReadAtResolution()
  {
    using var binding = new Binding();
    using var game = new TestCombat();
    var ring = Equip<SignetRing>(game.Player);
    var clamp = Equip<SturdyClamp>(game.Player);
    Assert.Equal(999, ring.DynamicVars.Gold.IntValue);
    Assert.Equal(15, clamp.DynamicVars.Block.IntValue);
    ring.DynamicVars.Gold.BaseValue = 912;
    binding.Intercept(AccessTools.Method(typeof(PlayerCmd), nameof(PlayerCmd.GainGold)), nameof(CaptureAmount));
    await ring.AfterObtained();
    Assert.Equal(912, _amount);
    clamp.DynamicVars.Block.BaseValue = 12;
    game.Player.Creature.GainBlockInternal(20);
    binding.Intercept(AccessTools.Method(typeof(CreatureCmd), nameof(CreatureCmd.LoseBlock)), nameof(CaptureAmount));
    await clamp.AfterPreventingBlockClear(clamp, game.Player.Creature);
    Assert.Equal(8, _amount);
  }

  internal sealed class Binding : IDisposable
  {
    private readonly Harmony _harmony = new($"RelicForecast.{Guid.NewGuid():N}");
    private static bool _registered;

    public Binding()
    {
      try
      {
        foreach (var type in new[] { typeof(DiamondDiademRollbackPatch), typeof(SandCastlePatch),
            typeof(SignetRingRollbackPatch), typeof(SturdyClampEnhancedPatch), typeof(BeautifulBraceletPatch),
            typeof(PreservedFogMoreDELPatch), typeof(ToastyMittensPatch), typeof(BrilliantScarfRollbackPatch), typeof(CurseKeyPatch),
            typeof(PandorasBoxPatch), typeof(StrangeSpoonPatch) })
          _harmony.CreateClassProcessor(type).Patch();

        // Custom listeners belong to RF's process-wide registries. Harmony patches are per test.
        var adapter = Activator.CreateInstance(Adapter, [_harmony, typeof(HookMirrors).Assembly])!;
        Func<string, bool> enabled = id => !_registered || id is "R01" or "R06" or "R09" or "R21" or "R26";
        var warnings = (IReadOnlyList<string>)AccessTools.Method(Adapter, "Bind").Invoke(adapter, [enabled])!;
        Assert.True(warnings.Count == 0, string.Join(Environment.NewLine, warnings));
        _registered = true;
      }
      catch
      {
        Dispose();
        throw;
      }
    }

    public void Intercept(MethodInfo target, string method) =>
        _harmony.Patch(target, prefix: new HarmonyMethod(typeof(BalanceForeseerRelicTests), method));

    public void Dispose() => _harmony.UnpatchAll(_harmony.Id);
  }
}
