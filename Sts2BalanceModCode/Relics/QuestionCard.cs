using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Entities.Relics;
using MegaCrit.Sts2.Core.Factories;
using MegaCrit.Sts2.Core.Hooks;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.RelicPools;
using MegaCrit.Sts2.Core.Runs;

namespace Sts2BalanceMod.Sts2BalanceModCode.Relics;

// ======================== RELIC-QUESTION-CARD-01: 问号牌 ========================

/// <summary>
/// RELIC-QUESTION-CARD-01 — 问号牌（Question Card）：卡牌奖励额外多 1 张可选牌（1 代回归，罕见）。
/// Target: RelicModel.TryModifyCardRewardOptions(Player, List&lt;CardCreationResult&gt;, CardCreationOptions)
/// Reason: 还原 1 代「问号牌」；与掉落数量无关，只扩大每次选牌界面的候选数量，不增加奖励组数。
/// WARNING: Verified against D:\Game\Sts2Code\src\MegaCrit.Sts2.Core.Models.Relics\LastingCandy.cs,
/// Factories\CardFactory.cs (CreateForReward) and Rewards\CardReward.cs; game updates may change them.
/// </summary>
[RegisterRelic(typeof(SharedRelicPool), FullPublicEntry = "STS2_BALANCEMOD_QUESTION_CARD")]
public sealed class QuestionCard : BalanceRelicTemplate
{
  public override RelicRarity Rarity => RelicRarity.Uncommon;

  protected override IEnumerable<DynamicVar> CanonicalVars =>
  [
    new CardsVar(1),
  ];

  public override bool TryModifyCardRewardOptions(
    Player player,
    List<CardCreationResult> rewardOptions,
    CardCreationOptions creationOptions) =>
      AddChoices(player, rewardOptions, creationOptions,
          options => Hook.ModifyCardRewardCreationOptions(player.RunState, player, options),
          options => CardFactory.CreateForReward(player, 1, options).FirstOrDefault()?.Card);

  // The two prediction engines provide their own hook pass, odds, RNG and detached card factory.
  internal bool AddChoices(
    Player player,
    List<CardCreationResult> rewardOptions,
    CardCreationOptions creationOptions,
    Func<CardCreationOptions, CardCreationOptions> modifyPool,
    Func<CardCreationOptions, CardModel?> createCard)
  {
    if (Owner != player || creationOptions.Flags.HasFlag(CardCreationFlags.NoModifyHooks))
      return false;
    // 仅作用于常规选牌奖励；固定卡牌（教程等）不允许改动。
    if (!creationOptions.Flags.HasFlag(CardCreationFlags.IsCardReward))
      return false;
    if (creationOptions.Flags.HasFlag(CardCreationFlags.NoCardModelModifications))
      return false;
    if (creationOptions.CardPools.Count == 0 || rewardOptions.Count == 0)
      return false;

    // NOTE: CardCreationOptions 的 With* 方法会原地修改，必须复制后再操作，避免污染 CardReward.Options（影响浮木重掷）。
    CardCreationOptions probeOptions = new CardCreationOptions(
        creationOptions.CardPools,
        creationOptions.Source,
        creationOptions.RarityOdds,
        creationOptions.CardPoolFilter)
      .WithFlags(creationOptions.Flags);
    // 让棱彩宝石 / 肮脏地毯等扩展卡池的遗物先生效，使额外卡牌与其余奖励来自同一卡池。
    probeOptions = modifyPool(probeOptions);

    int extraCards = DynamicVars.Cards.IntValue;
    bool added = false;

    for (int i = 0; i < extraCards; i++)
    {
      List<CardModel> candidates = probeOptions.GetPossibleCards(player)
        .Where(c => c.IsAllowedInRun(player.RunState))
        .ToList();
      // 与 CardFactory.CreateForReward 一致：均匀赔率时排除基础牌与先古牌。
      if (creationOptions.RarityOdds == CardRarityOddsType.Uniform)
        candidates = candidates.Where(c => c.Rarity != CardRarity.Basic && c.Rarity != CardRarity.Ancient).ToList();

      bool allowDupes;
      if (candidates.Any(c => IsDistinctFromRewards(c, rewardOptions)))
        allowDupes = false;
      else if (candidates.Count > 0)
        allowDupes = true;
      else
        break;

      // 复制卡池，禁止再次触发修改钩子（防止递归）与卡池修改（已在上方处理）。
      CardCreationOptions extraOptions = new CardCreationOptions(
          probeOptions.CardPools,
          creationOptions.Source,
          creationOptions.RarityOdds,
          c => (probeOptions.CardPoolFilter == null || probeOptions.CardPoolFilter(c))
            && (allowDupes || IsDistinctFromRewards(c, rewardOptions)))
        .WithFlags(creationOptions.Flags | CardCreationFlags.NoModifyHooks | CardCreationFlags.NoCardPoolModifications);
      if (creationOptions.RngOverride != null)
        extraOptions.WithRngOverride(creationOptions.RngOverride);

      CardModel? cardModel = createCard(extraOptions);
      if (cardModel == null)
        break;

      CardCreationResult result = new(cardModel);
      // 记录修改来源，选牌界面会让遗物图标在额外卡牌上闪光。
      result.ModifyCard(cardModel, this);
      rewardOptions.Add(result);
      added = true;
    }

    return added;
  }

  private static bool IsDistinctFromRewards(CardModel card, List<CardCreationResult> rewardOptions) =>
    rewardOptions.TrueForAll(o => o.originalCard.Id != card.Id && o.Card.Id != card.Id);
}
