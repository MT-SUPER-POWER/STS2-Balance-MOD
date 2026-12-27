using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Entities.Relics;
using MegaCrit.Sts2.Core.Events;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Localization;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Random;
using MegaCrit.Sts2.Core.Runs;
using Sts2BalanceMod.Sts2BalanceModCode.Events;
using Sts2BalanceMod.Sts2BalanceModCode.Minigames;

namespace Sts2BalanceMod.Sts2BalanceModCode.Runtime;

internal sealed partial class RandomForeseerEvents
{
  private const string Utils = OutOfCombat + "OutOfCombatPredictionUtils";
  private const string Forecast = "STS2_BALANCE_MOD_FORECAST";
  private readonly Dictionary<(string Owner, string Name, Type Signature), Delegate> _methods = [];

  private static bool Is(EventModel source, EventOption option, string key) =>
      !option.IsLocked && option.TextKey == $"{source.Id.Entry}.pages.{key}";

  private static IHoverTip Text(LocString description) =>
      new HoverTip(new LocString("events", Forecast + ".title"), description);

  private static IHoverTip Encounter(EncounterModel boss) => Text(boss.Title);

  private T Method<T>(string type, string name) where T : Delegate
  {
    var key = (type, name, typeof(T));
    if (_methods.TryGetValue(key, out var cached))
      return (T)cached;

    var signature = typeof(T).GetMethod("Invoke")!.GetParameters().Select(p => p.ParameterType).ToArray();
    var method = (Require(type).GetMethod(name, signature) ?? throw new MissingMethodException(type, name)).CreateDelegate<T>();
    _methods.Add(key, method);
    return method;
  }

  // RF previews use detached card models and a copy of the player's relic bag and reward RNG.
  private IReadOnlyList<IHoverTip> CardTips(IEnumerable<CardModel> cards) =>
      [.. Method<Func<IEnumerable<CardModel>, IEnumerable<IHoverTip>>>(Tips + "PredictionHoverTipExtensions", "ToPredictionHoverTips")(cards)];

  private IReadOnlyList<IHoverTip> RelicTips(IReadOnlyList<RelicModel> relics) =>
      [.. Method<Func<IEnumerable<RelicModel>, IEnumerable<IHoverTip>>>(Tips + "PredictionHoverTipExtensions", "ToPredictionHoverTips")(relics)];

  private IReadOnlyList<IHoverTip> RandomRelic(Player player) =>
      RelicTips(Method<Func<Player, int, IReadOnlyList<RelicModel>>>(Utils, "PredictRelicRewards")(player, 1));

  private IReadOnlyList<IHoverTip> CombatRelics(Player player, params RelicRarity[] rarities)
  {
    if (_fairMode())
      return [];
    var predict = Method<Func<Player, IEnumerable<RelicRarity>, Func<RelicModel, bool>?, IReadOnlyList<RelicModel>>>(
        Utils, "PredictRelicRewards");
    return RelicTips(predict(player, rarities, null));
  }

  private IReadOnlyList<IHoverTip> Wheel(WheelOfChange wheel, EventOption option)
  {
    if (!Is(wheel, option, "INITIAL.options.PLAY"))
      return [];
    var owner = wheel.Owner!;
    int result = WheelOfChange.Roll(Copy(wheel.Rng), owner.RunState.CurrentActIndex);
    var description = new LocString("events", wheel.PrizeKey(result) + ".description");
    wheel.DynamicVars.AddTo(description);
    return result == 1 ? [Text(description), .. RandomRelic(owner)] : [Text(description)];
  }

  private IReadOnlyList<IHoverTip> Match(MatchAndKeep game, EventOption option)
  {
    if (!Is(game, option, "RULES.options.PLAY"))
      return [];
    var player = game.Owner!;
    var pairs = MatchAndKeepMinigame.DrawPairs(player, Copy(game.Rng), player.RunState.CurrentActIndex);
    var preview = Method<Func<CardModel, Player, CardModel>>("RandomForeseer.Common.CardPreviewUtils", "CreateCard");
    return CardTips(pairs.Select(card => preview(card, player)));
  }

  private static IReadOnlyList<IHoverTip> Pearl(PearlDive game, EventOption option) =>
      Is(game, option, "INITIAL.options.DIVE") ? [Text(new LocString("events", Forecast + ".pearl"))] : [];

  private IReadOnlyList<IHoverTip> Book(CursedTome tome, EventOption option)
  {
    if (!Is(tome, option, "INITIAL.options.READ") && !Is(tome, option, "PAGE_1.options.CONTINUE") &&
        !Is(tome, option, "PAGE_2.options.CONTINUE") && !Is(tome, option, "PAGE_3.options.CONTINUE"))
      return [];
    return RelicTips([tome.GetRandomBook(Copy(tome.Rng))]);
  }

  private IReadOnlyList<IHoverTip> Search(DeadAdventurer adventurer, EventOption option)
  {
    if (!Is(adventurer, option, "INITIAL.options.SEARCH"))
      return [];

    var outcome = adventurer.RollSearch(Copy(adventurer.Rng));
    if (outcome == DeadAdventurer.RewardType.Combat)
      return [Encounter(adventurer.CanonicalEncounter)];
    if (outcome == DeadAdventurer.RewardType.Relic)
      return RandomRelic(adventurer.Owner!);
    var description = new LocString("events", Forecast + "." + outcome);
    adventurer.DynamicVars.AddTo(description);
    return [Text(description)];
  }

  private IReadOnlyList<IHoverTip> Bloom(MindBloom bloom, EventOption option)
  {
    var player = bloom.Owner!;
    if (Is(bloom, option, "INITIAL.options.FIGHT"))
    {
      var boss = Copy(bloom.Rng).NextItem(MindBloom.GetFightBosses(player));
      return boss == null ? [] : [Encounter(boss), .. CombatRelics(player, RelicRarity.Rare)];
    }
    if (!Is(bloom, option, "POST_FIRST.options.CONTINUE_FIGHT"))
      return [];

    var (encounter, plan) = MindBloomSecondFight.Roll(Copy(bloom.Rng));
    var description = new LocString("events", Forecast + ".boss");
    description.Add("Boss", encounter.Title);
    description.Add("Durability", new LocString("events", Forecast + "." + plan.Durability));
    description.Add("Threat", new LocString("events", Forecast + "." + plan.Threat));
    return [Text(description), .. CombatRelics(player, RelicRarity.Rare, RelicRarity.Uncommon)];
  }

  private IReadOnlyList<IHoverTip> Arena(Colosseum arena, EventOption option) =>
      Is(arena, option, "POST_FIRST.options.FIGHT_AGAIN")
          ? CombatRelics(arena.Owner!, RelicRarity.Rare, RelicRarity.Uncommon) : [];

  private IReadOnlyList<IHoverTip> Library(TheLibrary library, EventOption option)
  {
    if (!Is(library, option, "INITIAL.options.READ"))
      return [];
    var predict = Method<Func<Player, int, CardCreationOptions, Action?, IEnumerable<AbstractModel>?, IReadOnlyList<CardModel>>>(
        OutOfCombat + "CardRewardPrediction", "PredictCards");
    return CardTips(predict(library.Owner!, library.DynamicVars["CardChoiceCount"].IntValue, TheLibrary.ReadingOptions(), null, null));
  }

  private IReadOnlyList<IHoverTip> TransformOptions(Augmenter lab, EventOption option)
  {
    if (!Is(lab, option, "INITIAL.options.TRANSFORM") || !_transformEnabled())
      return [];

    var predict = Method<Func<Player, Rng, int, IEnumerable<CardModel>?, IReadOnlyList<IReadOnlyList<CardModel>>>>(
        Utils, "PredictDistinctDeckTransformResultBundles");
    var player = lab.Owner!;
    var bundles = predict(player, Copy(player.RunState.Rng.Niche), lab.DynamicVars.Cards.IntValue, null);
    var method = Require(Tips + "PredictionHoverTipExtensions").GetMethod("ToPredictionCardBundleHoverTips")!;
    var parameters = method.GetParameters();
    var args = parameters.Select(p => p.DefaultValue).ToArray();
    args[0] = bundles;
    args[1] = Enum.Parse(parameters[1].ParameterType, "Transform");
    return [.. (IEnumerable<IHoverTip>)method.Invoke(null, args)!];
  }
}
