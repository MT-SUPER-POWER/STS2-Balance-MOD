using HarmonyLib;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Modding;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Cards;
using MegaCrit.Sts2.Core.Models.Orbs;
using MegaCrit.Sts2.Core.Models.Powers;
using MegaCrit.Sts2.Core.Models.Relics;
using RandomForeseer.InCombat.Mirrors;
using RandomForeseer.InCombat.Mirrors.Cards.OnPlay;
using RandomForeseer.InCombat.Simulation;
using RandomForeseer.Tests.Infrastructure;
using Sts2BalanceMod.Sts2BalanceModCode.Cards;
using Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

namespace RandomForeseer.Tests.Combat;

[Collection(GameTestCollection.Name)]
public sealed class BalanceForeseerTests() : GameTestBase(allowInference: true)
{
  [Fact]
  public void StartupPatchPlanExcludesOptionalAdapters()
  {
    var assembly = typeof(GlowDrawCardPatch).Assembly;
    var registry = assembly.GetType("Sts2BalanceMod.Sts2BalanceModCode.Settings.BalanceRegistry", true)!;
    var plan = ((Type Type, string? Id)[])AccessTools.Method(registry, "Validate").Invoke(null, [assembly])!;

    // Use the startup plan, not the per-card test helper, which bypasses discovery.
    var startup = plan.Where(p => p.Type == typeof(GlowDrawCardPatch) ||
        p.Type.DeclaringType?.Name == "RandomForeseerCardPatch").ToArray();
    var harmony = new Harmony($"BalanceStartup.{Guid.NewGuid():N}");
    try
    {
      var installer = assembly.GetType("Sts2BalanceMod.Sts2BalanceModCode.Settings.BalancePatch", true)!;
      AccessTools.Method(installer, "Install").Invoke(null, [harmony, startup]);
      Assert.Contains(AccessTools.Method(typeof(Glow), "OnPlay"), harmony.GetPatchedMethods());
    }
    finally
    {
      harmony.UnpatchAll(harmony.Id);
    }

    Assert.Contains(plan, p => p.Type == typeof(GlowDrawCardPatch) && p.Id == "C30");
    Assert.Contains(plan, p => p.Type.DeclaringType == typeof(WraithFormReworkPatch) && p.Id == "C10");
    Assert.DoesNotContain(plan, p => p.Type.ContainsGenericParameters);
    Assert.All(plan, p => Assert.True(p.Type.IsDefined(typeof(HarmonyPatch), false), p.Type.FullName));
    foreach (var type in assembly.GetTypes().Where(t => t.IsDefined(typeof(HarmonyPatch), false)))
      Assert.Contains(plan, p => p.Type == type);
  }

  [Theory]
  [InlineData(false, false, 1)]
  [InlineData(false, true, 1)]
  [InlineData(true, false, 2)]
  [InlineData(true, true, 2)]
  public void GlowDraws(bool enabled, bool upgraded, int expected)
  {
    using var patches = new CardPatches(enabled ? "C30" : null);
    using var combat = new TestCombat();
    ModelDb.Inject(typeof(DrawCardsNextTurnPower));
    var card = combat.ArrangeCard<Glow>(pile: PileType.Play);
    if (upgraded)
      Upgrade(card);
    Assert.Equal(upgraded ? 2 : 1, card.DynamicVars.Stars.IntValue);
    AssertDraw(combat, card, expected);
    if (enabled)
      Assert.Equal(upgraded ? 2 : 1, combat.Simulator.State.GetPlayerCombatState(combat.Player).Stars);
    Assert.Equal(!enabled, combat.Simulator.State.HasPower<DrawCardsNextTurnPower>(combat.Player.Creature));
  }

  [Theory]
  [InlineData("0.22.0")]
  [InlineData("1.1.0-beta")]
  [InlineData(null)]
  public void CompatibleInterfaceWorksRegardlessOfVersion(string? version)
  {
    using var patches = new CardPatches("C30", version: version);
    using var combat = new TestCombat();
    ModelDb.Inject(typeof(DrawCardsNextTurnPower));
    var card = combat.ArrangeCard<Glow>(pile: PileType.Play);
    AssertDraw(combat, card, 2);
    Assert.False(combat.Simulator.State.HasPower<DrawCardsNextTurnPower>(combat.Player.Creature));
  }

  [Fact]
  public void MissingOrbMethodOnlySkipsFission()
  {
    using var patches = new CardPatches("C30", installPredictor: false);
    patches.Skip(AccessTools.Method(CardPatches.Adapter, "RequireMethod"), nameof(SimulateMissingOrbMethod));
    var warnings = patches.Bind(id => id is "C30" or "C37", "future");
    Assert.Contains("Fission", Assert.Single(warnings));
    using var combat = new TestCombat();
    ModelDb.Inject(typeof(DrawCardsNextTurnPower));
    var glow = combat.ArrangeCard<Glow>(pile: PileType.Play);
    AssertDraw(combat, glow, 2);
    Assert.False(combat.Simulator.State.HasPower<DrawCardsNextTurnPower>(combat.Player.Creature));
  }

  private static void SimulateMissingOrbMethod(string name)
  {
    if (name == "OrbEvokeNext")
      throw new MissingMethodException(name);
  }

  [Fact]
  public void GlowReadsLiveDrawCount()
  {
    using var patches = new CardPatches("C30");
    using var combat = new TestCombat();
    var card = combat.ArrangeCard<Glow>(pile: PileType.Play);
    card.DynamicVars.Cards.BaseValue = 3;
    AssertDraw(combat, card, 3);
  }

  [Theory]
  [InlineData(typeof(Glow), "C30")]
  [InlineData(typeof(Fuel), "C20")]
  public async Task ActualPlayUsesLiveCountWithoutPredictor(Type type, string id)
  {
    using var patches = new CardPatches(id, installPredictor: false);
    using var combat = new TestCombat();
    var card = combat.ArrangeCard(type, pile: PileType.Play);
    Upgrade(card);
    card.DynamicVars.Cards.BaseValue = 3;
    _draws.Clear();
    patches.Skip(AccessTools.Method(typeof(CreatureCmd), nameof(CreatureCmd.TriggerAnim)), nameof(SkipEffect));
    patches.Skip(AccessTools.Method(typeof(PlayerCmd), nameof(PlayerCmd.GainStars)), nameof(SkipEffect));
    patches.Skip(AccessTools.Method(typeof(PlayerCmd), nameof(PlayerCmd.GainEnergy)), nameof(SkipEffect));
    patches.Skip(AccessTools.Method(typeof(CardPileCmd), nameof(CardPileCmd.Draw),
        [typeof(PlayerChoiceContext), typeof(decimal), typeof(Player), typeof(bool)]), nameof(RecordDraw));
    await (Task)AccessTools.Method(type, "OnPlay").Invoke(card, [null, null])!;
    Assert.Equal([3m], _draws);
  }

  private static readonly List<decimal> _draws = [];

  private static bool SkipEffect(ref Task __result)
  {
    __result = Task.CompletedTask;
    return false;
  }

  private static bool RecordDraw(decimal count, ref Task<IEnumerable<CardModel>> __result)
  {
    _draws.Add(count);
    __result = Task.FromResult<IEnumerable<CardModel>>([]);
    return false;
  }

  [Theory]
  [InlineData(typeof(TheBall), "C32", "Increase", 15, 20)]
  [InlineData(typeof(Coolant), "C21", "CoolantPower", 1, 2)]
  [InlineData(typeof(DrainPower), "C25", "Damage", 6, 8)]
  [InlineData(typeof(PowerThought), null, "Cards", 2, 2)]
  public void ValuesSurviveUpgradeAndDowngrade(Type type, string? id, string name, int initial, int upgraded)
  {
    using var patches = new CardPatches(id, installPredictor: false);
    using var combat = new TestCombat();
    var card = combat.ArrangeCard(type, pile: PileType.Play);
    Assert.Equal(initial, card.DynamicVars[name].IntValue);
    Upgrade(card);
    Assert.Equal(upgraded, card.DynamicVars[name].IntValue);
    card.DowngradeInternal();
    Assert.Equal(initial, card.DynamicVars[name].IntValue);
  }

  [Fact]
  public void GlowPreservesOtherModsVariablesAndSharedTemplates()
  {
    var shared = new CardsVar(3);
    var extra = new DynamicVar("OtherMod", 7m);
    IEnumerable<DynamicVar> variables = [shared, extra];
    GlowDrawCardPatch.AddImmediateDraw(ref variables);
    var result = new DynamicVarSet(variables);
    Assert.Equal(4, result.Cards.IntValue);
    Assert.Equal(3, shared.IntValue);
    Assert.Same(extra, result["OtherMod"]);
  }

  [Theory]
  [InlineData(typeof(Glow), "C20")]
  [InlineData(typeof(Fuel), "C30")]
  public void DisabledResourceCardKeepsUpstreamBehavior(Type type, string otherEnabled)
  {
    // Some releases do not infer vanilla resource gains. Compare to the actual upstream baseline.
    ModelDb.Inject(typeof(DrawCardsNextTurnPower));
    var original = Simulate();
    using var patches = new CardPatches(otherEnabled);
    Assert.Equal(original, Simulate());

    (int Energy, int Stars, int Cards, bool NextTurn) Simulate()
    {
      using var combat = new TestCombat();
      var card = combat.ArrangeCard(type, pile: PileType.Play);
      Upgrade(card);
      combat.ArrangeCard<DefendIronclad>(pile: PileType.Draw);
      combat.ArrangeCard<DefendIronclad>(pile: PileType.Draw);
      Predict(combat, card);
      var state = combat.Simulator.State.GetPlayerCombatState(combat.Player);
      return (state.Energy, state.Stars, state.Hand.Cards.Count,
          combat.Simulator.State.HasPower<DrawCardsNextTurnPower>(combat.Player.Creature));
    }
  }

  [Theory]
  [InlineData(false, true, 3, true)]
  [InlineData(true, false, 2, true)]
  [InlineData(true, true, 5, false)]
  public void DrainPowerUsesSelectionRngOnlyForRandomUpgrades(bool enabled, bool upgraded, int expected, bool random)
  {
    using var patches = new CardPatches(enabled ? "C25" : null);
    using var combat = new TestCombat();
    var card = combat.ArrangeCard<DrainPower>(pile: PileType.Play);
    if (upgraded)
      Upgrade(card);
    for (int i = 0; i < 5; i++)
      combat.ArrangeCard<DefendIronclad>(pile: PileType.Discard);
    combat.BeginPrediction();
    var prediction = combat.Predicted(card);
    var rng = combat.Simulator.Rng.CombatCardSelection;
    int before = rng.ToSerializable().counter;
    CardOnPlayMirrors.Invoke(combat.Simulator, prediction, TestCombat.Play(prediction, combat.Enemy));
    var discard = combat.Simulator.State.GetPlayerCombatState(combat.Player).DiscardPile;
    Assert.Equal(expected, discard.Cards.Count(c => c.Preview.IsUpgraded));
    Assert.Equal(random, rng.ToSerializable().counter > before);
    Assert.All(combat.Player.PlayerCombatState!.DiscardPile.Cards, c => Assert.False(c.IsUpgraded));
  }

  [Fact]
  public void GrandFinaleUsesLiveSavingsForPlayabilityAndCost()
  {
    using var patches = new CardPatches("C11");
    using var combat = new TestCombat();
    var card = combat.ArrangeCard<GrandFinale>();
    combat.Player.PlayerCombatState!.Energy = 1;
    for (int i = 0; i < 4; i++)
      combat.ArrangeCard<DefendIronclad>(pile: PileType.Draw);
    Assert.Equal(4, card.EnergyCost.GetAmountToSpend());
    Upgrade(card);
    Assert.Equal(2, card.EnergyCost.GetAmountToSpend());
    var isPlayable = AccessTools.PropertyGetter(typeof(GrandFinale), "IsPlayable").CreateDelegate<Func<bool>>(card);
    Assert.False(isPlayable());
    card.DynamicVars["EnergySaved"].BaseValue = 3;
    Assert.Equal(1, card.EnergyCost.GetAmountToSpend());
    Assert.True(isPlayable());
    card.DynamicVars["EnergySaved"].BaseValue = 5;
    Assert.Equal(0, card.EnergyCost.GetAmountToSpend());
  }

  [Theory]
  [InlineData(false, 4, 4)]
  [InlineData(true, 4, 2)]
  [InlineData(true, 1, 0)]
  public void GrandFinaleSpendsOnlyRequiredEnergyAndHitsOnce(bool upgraded, int drawCount, int spend)
  {
    using var patches = new CardPatches("C11");
    using var combat = new TestCombat(enemyCount: 2);
    var card = combat.ArrangeCard<GrandFinale>();
    if (upgraded)
      Upgrade(card);
    combat.Player.PlayerCombatState!.Energy = 5;
    for (int i = 0; i < drawCount; i++)
      combat.ArrangeCard<DefendIronclad>(pile: PileType.Draw);
    combat.BeginPrediction();
    var predicted = combat.Predicted(card);
    var simulator = combat.Simulator;
    Assert.True(simulator.CanPlay(predicted));
    Assert.Equal(spend, predicted.GetEnergyAmountToSpend(simulator));
    Play(combat, card);
    Assert.Equal(5 - spend, simulator.State.GetPlayerCombatState(combat.Player).Energy);
    Assert.All(combat.Source.Enemies, enemy => Assert.Equal(40, simulator.State.GetCreature(enemy).CurrentHp));
    Assert.Equal(5, combat.Player.PlayerCombatState.Energy);
  }

  [Fact]
  public void GrandFinaleCombinesUpgradeWithModifiedChemicalX()
  {
    using var patches = new CardPatches("C11");
    using var combat = new TestCombat();
    ModelDb.Inject(typeof(ChemicalX));
    var relic = ModelDb.Relic<ChemicalX>().ToMutable();
    combat.Player.AddRelicInternal(relic, silent: true);
    relic.DynamicVars["Increase"].BaseValue = 3;
    var card = combat.ArrangeCard<GrandFinale>();
    Upgrade(card);
    combat.Player.PlayerCombatState!.Energy = 1;
    for (int i = 0; i < 6; i++)
      combat.ArrangeCard<DefendIronclad>(pile: PileType.Draw);
    combat.BeginPrediction();
    var predicted = combat.Predicted(card);
    Assert.True(combat.Simulator.CanPlay(predicted));
    Assert.Equal(1, predicted.GetEnergyAmountToSpend(combat.Simulator));
  }

  [Fact]
  public void GrandFinaleReadsSimulatedPileEnergyAndPreviewDiscount()
  {
    using var patches = new CardPatches("C11");
    using var combat = new TestCombat();
    var card = combat.ArrangeCard<GrandFinale>();
    combat.Player.PlayerCombatState!.Energy = 4;
    for (int i = 0; i < 5; i++)
      combat.ArrangeCard<DefendIronclad>(pile: PileType.Draw);
    combat.BeginPrediction();
    var simulator = combat.Simulator;
    var predicted = combat.Predicted(card);
    Assert.False(simulator.CanPlay(predicted));
    simulator.Draw(combat.Player, 1);
    Assert.True(simulator.CanPlay(predicted));
    simulator.LoseEnergy(combat.Player, 3);
    Assert.False(simulator.CanPlay(predicted));
    predicted.MutablePreview.DynamicVars["EnergySaved"].BaseValue = 3;
    Assert.True(simulator.CanPlay(predicted));
    Assert.Equal(1, predicted.GetEnergyAmountToSpend(simulator));
    Assert.Equal(5, card.EnergyCost.GetAmountToSpend());
  }

  [Theory]
  [InlineData(false, 0)]
  [InlineData(true, 0)]
  [InlineData(false, 2)]
  [InlineData(true, 2)]
  public void FissionUsesEachSimulatedOrbAndPreservesSlots(bool upgraded, int count)
  {
    using var patches = new CardPatches("C37");
    using var combat = new TestCombat();
    var card = combat.ArrangeCard<Fission>();
    if (upgraded)
      Upgrade(card);
    card.DynamicVars.Energy.BaseValue = 3;
    card.DynamicVars.Cards.BaseValue = 2;
    for (int i = 0; i < 6; i++)
      combat.ArrangeCard<DefendIronclad>(pile: PileType.Draw);
    ModelDb.Inject(typeof(PlasmaOrb));
    combat.BeginPrediction();
    var simulator = combat.Simulator;
    var state = simulator.State.GetPlayerCombatState(combat.Player);
    simulator.OrbAddSlots(combat.Player, 3);
    simulator.OrbChannel<PlasmaOrb>(combat.Player, count);
    var orbs = state.OrbQueue.Orbs.ToList();
    int evokeEnergy = upgraded ? orbs.Sum(o => (int)o.EvokeVal) : 0;
    Play(combat, card);
    Assert.Empty(state.OrbQueue.Orbs);
    Assert.Equal(3, state.OrbQueue.Capacity);
    Assert.Equal(count * 3 + evokeEnergy, state.Energy);
    Assert.Equal(count * 2, state.Hand.Cards.Count);
    Assert.All(orbs, orb => Assert.True(orb.HasBeenRemovedFromState));
    Assert.Empty(combat.Player.PlayerCombatState!.OrbQueue.Orbs);
  }

  [Theory]
  [InlineData(false)]
  [InlineData(true)]
  public void FissionLeavesLiveOrbsAndRandomStreamUntouched(bool upgraded)
  {
    using var patches = new CardPatches("C37");
    using var combat = new TestCombat(enemyCount: 2);
    var card = combat.ArrangeCard<Fission>();
    if (upgraded)
      Upgrade(card);
    combat.ArrangeCard<DefendIronclad>(pile: PileType.Draw);
    combat.ArrangeCard<DefendIronclad>(pile: PileType.Draw);
    ModelDb.Inject(typeof(LightningOrb));
    ModelDb.Inject(typeof(PlasmaOrb));
    var live = combat.Player.PlayerCombatState!.OrbQueue;
    live.AddCapacity(3);
    var lightning = ModelDb.Orb<LightningOrb>().ToMutable();
    var plasma = ModelDb.Orb<PlasmaOrb>().ToMutable();
    lightning.Owner = combat.Player;
    plasma.Owner = combat.Player;
    live.Insert(0, lightning);
    live.Insert(1, plasma);
    var liveTargets = combat.Source.RunState.Rng.CombatTargets;
    int before = liveTargets.ToSerializable().counter;
    combat.BeginPrediction();
    Play(combat, card);
    var sim = combat.Simulator;
    var state = sim.State.GetPlayerCombatState(combat.Player);
    Assert.Equal(2 + (upgraded ? (int)plasma.EvokeVal : 0), state.Energy);
    Assert.Equal(upgraded ? 1 : 0, combat.Source.Enemies.Count(e => sim.State.GetCreature(e).CurrentHp < e.CurrentHp));
    Assert.Equal(upgraded, sim.Rng.CombatTargets.ToSerializable().counter > before);
    Assert.Equal(before, liveTargets.ToSerializable().counter);
    Assert.Equal([lightning, plasma], live.Orbs);
    Assert.All(live.Orbs, orb => Assert.False(orb.HasBeenRemovedFromState));
    Assert.Empty(state.OrbQueue.Orbs);
  }

  [Theory]
  [InlineData(false, 1)]
  [InlineData(true, 2)]
  public void CoolantDrawsOnItsOwnPlay(bool upgraded, int expected)
  {
    using var patches = new CardPatches("C21");
    using var combat = new TestCombat();
    ModelDb.Inject(typeof(CoolantPower));
    combat.Player.PlayerCombatState!.Energy = 1;
    var card = combat.ArrangeCard<Coolant>();
    if (upgraded)
      Upgrade(card);
    for (int i = 0; i < 4; i++)
      combat.ArrangeCard<DefendIronclad>(pile: PileType.Draw);
    combat.BeginPrediction();
    Play(combat, card);
    var state = combat.Simulator.State;
    Assert.Equal(expected, state.GetPowerAmount<CoolantPower>(combat.Player.Creature));
    Assert.Equal(expected, state.GetPlayerCombatState(combat.Player).Hand.Cards.Count);
  }

  [Theory]
  [InlineData(false)]
  [InlineData(true)]
  public void CoolantStackingRespectsHandLimit(bool full)
  {
    using var patches = new CardPatches("C21");
    using var combat = new TestCombat();
    var existing = combat.ArrangePower<CoolantPower>(combat.Player.Creature, 2);
    combat.Player.PlayerCombatState!.Energy = 1;
    var card = combat.ArrangeCard<Coolant>();
    card.DynamicVars[nameof(CoolantPower)].BaseValue = 3;
    for (int i = 0; i < 6; i++)
      combat.ArrangeCard<DefendIronclad>(pile: PileType.Draw);
    if (full)
      for (int i = 1; i < CardPile.MaxCardsInHand; i++)
        combat.ArrangeCard<DefendIronclad>();
    combat.BeginPrediction();
    Play(combat, card);
    var state = combat.Simulator.State;
    Assert.Equal(5, state.GetPowerAmount<CoolantPower>(combat.Player.Creature));
    Assert.Equal(full ? CardPile.MaxCardsInHand : 5, state.GetPlayerCombatState(combat.Player).Hand.Cards.Count);
    Assert.Equal(full ? 5 : 1, state.GetPlayerCombatState(combat.Player).DrawPile.Cards.Count);
    Assert.Equal(2, existing.Amount);
  }

  [Theory]
  [InlineData(true, true, true, 3)]
  [InlineData(false, true, true, 0)]
  [InlineData(true, false, true, 0)]
  [InlineData(true, true, false, 0)]
  public void CoolantUsesPredictedStacksForOwnerPowersOnly(bool enabled, bool owner, bool powerCard, int expected)
  {
    using var patches = new CardPatches(enabled ? "C21" : null);
    using var combat = new TestCombat();
    var power = combat.ArrangePower<CoolantPower>(combat.Player.Creature, 1);
    var card = combat.ArrangeCard(powerCard ? typeof(Defragment) : typeof(DefendIronclad),
        owner ? combat.Player : combat.OtherPlayer, PileType.Play);
    for (int i = 0; i < 4; i++)
      combat.ArrangeCard<DefendIronclad>(pile: PileType.Draw);
    combat.BeginPrediction();
    var predicted = combat.Predicted(card);
    var simulator = combat.Simulator;
    simulator.State.SetPowerAmount(power, 3);
    HookMirrors.AfterCardPlayed(simulator, predicted, TestCombat.Play(predicted, combat.Enemy));
    Assert.Equal(expected, simulator.State.GetPlayerCombatState(combat.Player).Hand.Cards.Count);
    Assert.Empty(simulator.State.GetPlayerCombatState(combat.OtherPlayer).Hand.Cards);
    Assert.Equal(1, power.Amount);
  }

  private static void Play(TestCombat combat, CardModel card)
  {
    var previous = CardOnPlayMirrors.AllowInference;
    try
    {
      CardOnPlayMirrors.AllowInference = true;
      CardOnPlayMirrors.InvalidateLookupCache();
      combat.Simulator.ManualPlay(combat.Predicted(card), null, out _);
    }
    finally
    {
      CardOnPlayMirrors.AllowInference = previous;
      CardOnPlayMirrors.InvalidateLookupCache();
    }
  }

  [Theory]
  [InlineData(false, 1)]
  [InlineData(true, 2)]
  public void FuelDraws(bool upgraded, int expected)
  {
    using var patches = new CardPatches("C20");
    using var combat = new TestCombat();
    var card = combat.ArrangeCard<Fuel>(pile: PileType.Play);
    if (upgraded)
      Upgrade(card);
    AssertDraw(combat, card, expected);
    Assert.Equal(1, combat.Simulator.State.GetPlayerCombatState(combat.Player).Energy);
  }

  [Theory]
  [InlineData(typeof(SorceryStrike))]
  [InlineData(typeof(SorceryDefend))]
  public void SorceryDraws(Type type)
  {
    using var patches = new CardPatches("E14");
    using var combat = new TestCombat();
    var card = combat.ArrangeCard(type, pile: PileType.Play);
    Assert.Equal(1, card.DynamicVars.Cards.IntValue);
    card.DynamicVars.Cards.BaseValue = 2;
    AssertDraw(combat, card, 2);
  }

  [Theory]
  [InlineData(false, 21)]
  [InlineData(true, 27)]
  public void EviscerateHitsThreeTimes(bool upgraded, int damage)
  {
    using var combat = new TestCombat();
    var card = combat.ArrangeCard<Eviscerate>(pile: PileType.Play);
    if (upgraded)
      Upgrade(card);
    Predict(combat, card);
    Assert.Equal(100 - damage, combat.Simulator.State.GetCreature(combat.Enemy).CurrentHp);
    Assert.Equal(100, combat.Enemy.CurrentHp);
  }

  private static void AssertDraw(TestCombat combat, CardModel card, int expected)
  {
    for (int i = 0; i < 4; i++)
      combat.ArrangeCard<DefendIronclad>(pile: PileType.Draw);
    Predict(combat, card);
    var state = combat.Simulator.State.GetPlayerCombatState(combat.Player);
    Assert.Equal(expected, state.Hand.Cards.Count);
    Assert.Equal(4 - expected, state.DrawPile.Cards.Count);
    Assert.Equal(expected, card.DynamicVars.Cards.IntValue);
    Assert.Empty(combat.Player.PlayerCombatState!.Hand.Cards);
  }

  private static void Predict(TestCombat combat, CardModel source)
  {
    combat.BeginPrediction();
    var card = combat.Predicted(source);
    var previous = CardOnPlayMirrors.AllowInference;
    try
    {
      CardOnPlayMirrors.AllowInference = true;
      CardOnPlayMirrors.InvalidateLookupCache();
      CardOnPlayMirrors.Invoke(combat.Simulator, card, TestCombat.Play(card, combat.Enemy));
    }
    finally
    {
      CardOnPlayMirrors.AllowInference = previous;
      CardOnPlayMirrors.InvalidateLookupCache();
    }
  }

  private static void Upgrade(CardModel card)
  {
    card.UpgradeInternal();
    card.FinalizeUpgradeInternal();
  }

  private sealed class CardPatches : IDisposable
  {
    private readonly Harmony _harmony = new($"BalanceForeseerTests.{Guid.NewGuid():N}");
    public static Type Adapter => typeof(GlowDrawCardPatch).Assembly.GetType(
        typeof(GlowDrawCardPatch).Namespace + ".RandomForeseerCardPatch", throwOnError: true)!;

    public CardPatches(string? id, bool installPredictor = true, string? version = null)
    {
      try
      {
        var assembly = typeof(GlowDrawCardPatch).Assembly;
        if (id != null)
          foreach (var type in assembly.GetTypes())
            if (type.CustomAttributes.Any(a => a.AttributeType.Name == "BalancePatch" &&
                Equals(a.ConstructorArguments[0].Value, id)))
              _harmony.CreateClassProcessor(type).Patch();
        if (installPredictor)
          Assert.Empty(Bind(key => key == id, version));
      }
      catch
      {
        Dispose();
        throw;
      }
    }

    public IReadOnlyList<string> Bind(Func<string, bool> enabled, string? version)
    {
      var mod = new Mod
      {
        path = "",
        manifest = new ModManifest { id = "RandomForeseer", version = version },
        assemblies = [typeof(CardOnPlayMirrors).Assembly]
      };
      var warnings = AccessTools.Method(Adapter, "Bind").Invoke(null, [_harmony, mod, enabled]);
      return Assert.IsAssignableFrom<IReadOnlyList<string>>(warnings);
    }

    public void Skip(System.Reflection.MethodInfo target, string name) =>
        _harmony.Patch(target, prefix: new HarmonyMethod(typeof(BalanceForeseerTests), name));

    public void Dispose() => _harmony.UnpatchAll(_harmony.Id);
  }
}
