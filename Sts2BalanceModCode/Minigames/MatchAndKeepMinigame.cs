using Godot;
using MegaCrit.Sts2.Core.Audio.Debug;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Context;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Entities.UI;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Localization;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.CardPools;
using MegaCrit.Sts2.Core.Models.Cards;
using MegaCrit.Sts2.Core.Nodes.Cards;
using MegaCrit.Sts2.Core.Nodes.HoverTips;
using MegaCrit.Sts2.Core.Random;
using Sts2BalanceMod.Sts2BalanceModCode.Runtime;

namespace Sts2BalanceMod.Sts2BalanceModCode.Minigames;

/// <summary>
/// 对对碰小游戏核心控制器。
/// 负责根据玩家卡池与诅咒池生成 6 对配对卡牌、洗牌打乱，并协调全屏 UI 进行交互。
/// </summary>
public sealed class MatchAndKeepMinigame
{
  public Player Owner { get; }

  /// <summary>12 张打乱展示的卡牌实例。</summary>
  public CardModel[] Cards { get; }

  /// <summary>12 张卡牌对应的配对组索引 (0–5)。两张卡具有相同索引即视为匹配成功。</summary>
  public int[] PairIndices { get; }

  /// <summary>6 种基础卡牌模型。</summary>
  public CardModel[] Canonicals { get; }

  public int MaxAttempts { get; }
  public int ActIndex { get; }

  public MatchAndKeepMinigame(Player owner, Rng rng, int attempts, int actIndex)
  {
    Owner = owner;
    MaxAttempts = attempts;
    ActIndex = actIndex;

    Canonicals = DrawPairs(owner, rng, actIndex);
    Cards = new CardModel[Canonicals.Length * 2];
    PairIndices = new int[Cards.Length];
    for (int i = 0; i < Cards.Length; i++)
    {
      PairIndices[i] = i / 2;
      Cards[i] = Owner.RunState.CreateCard(Canonicals[PairIndices[i]], Owner);
    }
    ShuffleCards(rng);
  }

  // The event preview only needs the pool picks. Creating run cards is reserved for actual play.
  internal static CardModel[] DrawPairs(Player owner, Rng rng, int actIndex)
  {
    for (int i = 0; i < actIndex; i++)
    {
      rng.NextInt(1);
    }

    var characterPool = owner.Character.CardPool
      .GetUnlockedCards(owner.UnlockState, owner.RunState.CardMultiplayerConstraint)
      .ToList();

    var cursePool = ModelDb.CardPool<CurseCardPool>()
      .GetUnlockedCards(owner.UnlockState, owner.RunState.CardMultiplayerConstraint)
      .Where(c => c.CanBeGeneratedByModifiers)
      .ToList();

    var pairs = new CardModel[6];
    pairs[0] = rng.NextItem(characterPool.Where(c => c.Rarity == CardRarity.Rare))
      ?? rng.NextItem(characterPool)!;
    pairs[1] = rng.NextItem(characterPool.Where(c => c.Rarity == CardRarity.Uncommon))
      ?? rng.NextItem(characterPool)!;
    pairs[2] = rng.NextItem(characterPool.Where(c => c.Rarity == CardRarity.Common))
      ?? rng.NextItem(characterPool)!;

    pairs[3] = cursePool.Count > 0 ? rng.NextItem(cursePool)! : ModelDb.Card<Guilty>();
    pairs[4] = cursePool.Count > 0 ? rng.NextItem(cursePool)! : ModelDb.Card<Guilty>();

    var basics = characterPool.Where(c =>
      c.Rarity == CardRarity.Basic &&
      !c.Tags.Contains(CardTag.Strike) &&
      !c.Tags.Contains(CardTag.Defend)).ToList();

    if (basics.Count == 0)
    {
      basics = owner.Character.StartingDeck
        .Where(c => c.Rarity == CardRarity.Basic &&
                    !c.Tags.Contains(CardTag.Strike) &&
                    !c.Tags.Contains(CardTag.Defend))
        .ToList();
    }

    pairs[5] = basics.Count > 0
      ? rng.NextItem(basics)!
      : (rng.NextItem(characterPool.Where(c => c.Rarity == CardRarity.Common)) ?? rng.NextItem(characterPool)!);

    return pairs;
  }

  private void ShuffleCards(Rng rng)
  {
    for (int i = Cards.Length - 1; i > 0; i--)
    {
      int j = rng.NextInt(i + 1);
      (Cards[i], Cards[j]) = (Cards[j], Cards[i]);
      (PairIndices[i], PairIndices[j]) = (PairIndices[j], PairIndices[i]);
    }
  }

  public async Task PlayMinigame(Control? layout, string eventId)
  {
    var pairs = await NMinigameOverlay.PlayForPlayer(Owner, "match_and_keep", layout, (board, indices) =>
    {
      board.Connect("flip_sound", Callable.From<bool>(faceUp =>
      {
        NDebugAudioManager.Instance?.Play(TmpSfx.cardDeal, faceUp ? 0.25f : 0.16f, PitchVariance.Small);
      }));

      var labels = new string[MaxAttempts + 1];
      for (int i = 0; i <= MaxAttempts; i++)
      {
        var label = new LocString("events", "STS2_BALANCE_MOD_EVENT_MATCH_AND_KEEP.minigame.attempts");
        label.Add("Count", (decimal)i);
        labels[i] = label.GetFormattedText();
      }

      // Two different draws can produce the same curse. Match by card ID, as before.
      int[] identities = Cards.Select(card => Array.FindIndex(Cards, c => c.Id == card.Id)).ToArray();
      board.Connect("matched", Callable.From<int, int>((first, second) =>
      {
        indices.Add(first);
        indices.Add(second);
      }));
      board.Connect("hover_card", Callable.From<Control, int>((slot, index) =>
      {
        NHoverTipSet.Remove(slot);
        if (index < 0)
        {
          return;
        }

        NHoverTipSet? tip = NHoverTipSet.CreateAndShow(slot, Cards[index].HoverTips);
        if (tip is null)
        {
          return;
        }

        Rect2 rect = slot.GetGlobalRect().GrowIndividual(10f, 0f, 10f, 0f);
        tip.SetAlignment(rect, HoverTip.GetHoverTipAlignment(slot, 0.55f));
        tip.SetFollowOwner();
      }));
      board.Call("configure", identities, labels, Callable.From<int, Control>(CreateFace));
      RandomForeseerEvents.WatchBoard(board, eventId);
    });

    if (pairs.Count % 2 != 0 || pairs.Count > MaxAttempts * 2 ||
        pairs.Any(i => i < 0 || i >= Cards.Length) || pairs.Distinct().Count() != pairs.Count ||
        pairs.Chunk(2).Any(pair => Cards[pair[0]].Id != Cards[pair[1]].Id))
      throw new InvalidOperationException("Invalid Match and Keep selection");

    for (int i = 0; i < pairs.Count; i += 2)
      await AwardCard(pairs[i]);
  }

  private Control CreateFace(int index)
  {
    var card = NCard.Create(Cards[index])!;
    card.Connect(Node.SignalName.Ready,
      Callable.From(() => card.UpdateVisuals(PileType.None, CardPreviewMode.Normal)),
      (uint)GodotObject.ConnectFlags.OneShot);
    return card;
  }

  private async Task AwardCard(int index)
  {
    CardModel card = Owner.RunState.CreateCard(Canonicals[PairIndices[index]], Owner);
    var result = await CardPileCmd.Add(card, PileType.Deck);
    if (LocalContext.IsMe(Owner))
      CardCmd.PreviewCardPileAdd([result]);
  }
}
