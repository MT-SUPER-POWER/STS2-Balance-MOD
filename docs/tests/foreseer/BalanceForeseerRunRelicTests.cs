using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Factories;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Enchantments;
using MegaCrit.Sts2.Core.Models.Relics;
using MegaCrit.Sts2.Core.Runs;
using RandomForeseer.Runtime.Run;
using RandomForeseer.Runtime.Run.Mirrors;
using RandomForeseer.Tests.Combat;
using RandomForeseer.Tests.Infrastructure;
using Sts2BalanceMod.Sts2BalanceModCode.Relics;
using static RandomForeseer.Tests.Combat.BalanceForeseerRelicTests;

namespace RandomForeseer.Tests.OutOfCombat;

// Included only when the checked-out predictor contains the run simulation API.
[Collection(GameTestCollection.Name)]
public sealed class BalanceForeseerRunRelicTests() : GameTestBase(isolateGraphSourceServices: true)
{
  [Fact]
  public void QuestionCardMatchesTheLiveRun()
  {
    using var binding = new Binding();
    var player = BalanceForeseerEventTests.CardPlayer();
    Equip<QuestionCard>(player);
    using var ctx = new RunContext(player.RunState);
    var copy = ctx.GetClone(player);
    CardCreationOptions Options() => CardCreationOptions.ForNonCombatWithUniformOdds([player.Character.CardPool])
        .WithFlags(CardCreationFlags.IsCardReward);
    var before = player.PlayerRng.Rewards.ToSerializable().counter;
    var predicted = CardFactoryMirrors.CreateForReward(ctx, copy, 3, Options());
    Assert.Equal(before, player.PlayerRng.Rewards.ToSerializable().counter);
    Assert.Null(ctx.FirstRisk);
    var real = CardFactory.CreateForReward(player, 3, Options()).ToList();
    Assert.Equal(4, predicted.Count);
    Assert.Equal(real.Select(c => c.Card.Id), predicted.Select(c => c.Card.Id));
    Assert.Equal(player.PlayerRng.Rewards.ToSerializable().counter, copy.PlayerRng.Rewards.ToSerializable().counter);
  }

  [Theory]
  [InlineData(true)]
  [InlineData(false)]
  public void ManualTargetsWaitForChoice(bool castle)
  {
    using var binding = new Binding();
    var player = BasicDeck();
    ModelDb.Inject(typeof(Swift));
    RelicModel relic = castle ? Equip<SandCastle>(player) : Equip<BeautifulBracelet>(player);
    using var ctx = new RunContext(player.RunState);
    var copy = ctx.GetClone(player);
    var old = copy.PlayerRng.NonCombatGeneration.ToSerializable().counter;
    var niche = ctx.RunState.Rng.Niche.ToSerializable().counter;
    AfterObtainedMirrors.AfterObtained(ctx.GetClone(relic), ctx);
    Assert.Equal(old, copy.PlayerRng.NonCombatGeneration.ToSerializable().counter);
    Assert.Equal(niche, ctx.RunState.Rng.Niche.ToSerializable().counter);
    Assert.Contains(ctx.History, e => e.Event is PlayerDecisionPoint);
    Assert.DoesNotContain(copy.Deck.Cards, c => c.IsUpgraded || c.Enchantment != null);
    Assert.DoesNotContain(player.Deck.Cards, c => c.IsUpgraded || c.Enchantment != null);
  }

  [Fact]
  public void PandoraUsesACopyOfTransformations()
  {
    using var binding = new Binding();
    var player = BasicDeck();
    var box = Equip<PandorasBox>(player);
    using var ctx = new RunContext(player.RunState);
    var copy = ctx.GetClone(player);
    int before = player.PlayerRng.Transformations.ToSerializable().counter;
    int niche = ctx.RunState.Rng.Niche.ToSerializable().counter;
    AfterObtainedMirrors.AfterObtained(ctx.GetClone(box), ctx);
    Assert.Equal(niche, ctx.RunState.Rng.Niche.ToSerializable().counter);
    Assert.Equal(before + player.Deck.Cards.Count, copy.PlayerRng.Transformations.ToSerializable().counter);
    Assert.Equal(before, player.PlayerRng.Transformations.ToSerializable().counter);
  }
}
