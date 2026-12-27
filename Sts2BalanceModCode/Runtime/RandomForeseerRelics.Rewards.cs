using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Odds;
using MegaCrit.Sts2.Core.Random;
using MegaCrit.Sts2.Core.Runs;
using Sts2BalanceMod.Sts2BalanceModCode.Relics;

namespace Sts2BalanceMod.Sts2BalanceModCode.Runtime;

internal sealed partial class RandomForeseerRelics
{
  // Legacy rerolls still use RunPredictionContext even on builds with the newer run simulator.
  private void InstallQuestionCard() =>
      Register<QuestionCard>(Rewards + "Mirrors.Hooks.CardCreation.TryModifyCardRewardOptionsMirrors", context =>
      {
        var player = Read<Player>(context, "Player");
        var results = Read<List<CardCreationResult>>(context, "Results");
        var options = Read<CardCreationOptions>(context, "Options");
        var rng = Read<Rng>(context, "Rng.Rewards");
        var odds = Read<CardRarityOdds>(context, "RarityOdds");
        var modify = Method(Require(Rewards + "Mirrors.HookMirrors"), "ModifyCardRewardCreationOptions",
            typeof(IRunState), typeof(Player), typeof(CardCreationOptions))
            .CreateDelegate<Func<IRunState, Player, CardCreationOptions, CardCreationOptions>>();
        var create = Method(Require(Rewards + "CardRewardPrediction"), "CreateBaseRewards",
            typeof(Player), typeof(int), typeof(CardCreationOptions), typeof(Rng), typeof(CardRarityOdds))
            .CreateDelegate<Func<Player, int, CardCreationOptions, Rng, CardRarityOdds, IEnumerable<CardCreationResult>>>();

        return (QuestionCard relic, object ctx) =>
        {
          var owner = player(ctx);
          return relic.AddChoices(owner, results(ctx), options(ctx),
              probe => modify(owner.RunState, owner, probe),
              extra => create(owner, 1, extra, rng(ctx), odds(ctx)).FirstOrDefault()?.Card);
        };
      });

  private void InstallRunQuestionCard() =>
      typeof(RunReward<>).MakeGenericType(Require(Run + "RunContext"))
          .GetMethod(nameof(RunReward<object>.Install))!.Invoke(null, [this]);

  private sealed class RunReward<TContext>(RandomForeseerRelics api)
  {
    private const string Hook = Run + "Mirrors.Hooks.CardRewardHookMirrors";
    private readonly Func<TContext, Player, CardCreationOptions, CardCreationOptions> _modify =
        Method(api.Require(Hook), "ModifyCardRewardCreationOptions", typeof(TContext), typeof(Player), typeof(CardCreationOptions))
            .CreateDelegate<Func<TContext, Player, CardCreationOptions, CardCreationOptions>>();
    private readonly Func<TContext, Player, int, CardCreationOptions, List<CardCreationResult>> _create =
        Method(api.Require(Run + "Mirrors.CardFactoryMirrors"), "CreateForReward",
            typeof(TContext), typeof(Player), typeof(int), typeof(CardCreationOptions))
            .CreateDelegate<Func<TContext, Player, int, CardCreationOptions, List<CardCreationResult>>>();

    public static void Install(RandomForeseerRelics adapter)
    {
      var registry = Registry(adapter.Require(Hook), "Results");
      Func<QuestionCard, TContext, Player, List<CardCreationResult>, CardCreationOptions, bool> handle =
          new RunReward<TContext>(adapter).Handle;
      registry.GetType().GetMethod("Register")!.MakeGenericMethod(typeof(QuestionCard)).Invoke(registry, [handle]);
    }

    // MirrorSignatureBinder matches the original argument names as well as their types.
    private bool Handle(QuestionCard relic, TContext context, Player player,
        List<CardCreationResult> cardRewardOptions, CardCreationOptions creationOptions) =>
        relic.AddChoices(player, cardRewardOptions, creationOptions,
            probe => _modify(context, player, probe),
            extra => _create(context, player, 1, extra).FirstOrDefault()?.Card);
  }
}
