using MegaCrit.Sts2.Core.CardSelection;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Events;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Acts;
using MegaCrit.Sts2.Core.Nodes.CommonUi;
using MegaCrit.Sts2.Core.Runs;
using MegaCrit.Sts2.Core.Saves;
using MegaCrit.Sts2.Core.Settings;
using Sts2BalanceMod.Sts2BalanceModCode.Abstract;
using Sts2BalanceMod.Sts2BalanceModCode.Cards;
using Sts2BalanceMod.Sts2BalanceModCode.Relics;
using STS2RitsuLib.Interop.AutoRegistration;

namespace Sts2BalanceMod.Sts2BalanceModCode.Events;

/// <summary>
/// STS1-EVENT-03 — 增益研究者：获得 J.A.X.、变化两张牌或获得突变之力。
/// 来源参考 ActsFromThePast.Acts.TheCity.Events.Augmenter。
/// </summary>
[RegisterActEvent(typeof(Hive))]
public sealed class Augmenter : BalanceEventTemplate
{
  public override bool IsShared => false;

  public override EventAssetProfile AssetProfile => base.AssetProfile with
  {
    VfxScenePath = ModAssetPaths.EventVfx("augmenter"),
  };

  private Godot.Node2D? Laboratory => Node?.GetNodeOrNull<Godot.Node2D>("%Portrait/Laboratory");

  public override void OnRoomEnter()
  {
    if (Laboratory is not { } lab)
      return;

    lab.Set("can_transform", Owner?.Deck.Cards.Count(c => c.IsRemovable) >= 2);
    void SyncVolume()
    {
      var settings = SaveManager.Instance.SettingsSave;
      float ambience = settings.VolumeMaster * settings.VolumeAmbience;
      float effects = settings.VolumeMaster * settings.VolumeSfx;
      lab.Call("set_volume", ambience * ambience, effects * effects);
    }

    SyncVolume();
    var timer = new Godot.Timer { WaitTime = 0.5, Autostart = true };
    timer.Timeout += SyncVolume;
    lab.AddChild(timer);
  }

  private async Task BeginExperiment(string choice)
  {
    if (Laboratory is not { } lab)
      return;

    bool fast = SaveManager.Instance.PrefsSave.FastMode != FastModeType.Normal;
    float delay = lab.Call("begin_experiment", choice, fast).AsSingle();
    if (delay > 0f)
      await Cmd.Wait(delay);
  }

  /// <summary>仅限 Act 2（Hive）出现，太早遇到 J.A.X. 过于强大。</summary>
  public override bool IsAllowed(IRunState runState)
  {
    if (runState.CurrentActIndex != 1)
      return false;
    return runState.Players.All(p => p.Deck.Cards.Count(c => c.IsRemovable) >= 2);
  }

  protected override IReadOnlyList<EventOption> GenerateInitialOptions()
  {
    Player? owner = Owner;
    if (owner == null)
      return [];

    var options = new List<EventOption>
    {
      Option(Jax, "INITIAL", HoverTipFactory.FromCardWithCardHoverTips<Jax>()),
    };

    if (owner.Deck.Cards.Count(c => c.IsRemovable) >= 2)
      options.Add(Option(Transform));
    else
      options.Add(new EventOption(this, null,
        $"{Id.Entry}.pages.INITIAL.options.TRANSFORM_LOCKED",
        []));

    options.Add(Option(Mutagens, "INITIAL",
      HoverTipFactory.FromRelic(ModelDb.Relic<MutagenicStrength>()).ToArray()));

    return options;
  }

  private async Task Jax()
  {
    Player? owner = Owner;
    if (owner == null)
      return;

    await BeginExperiment("JAX");
    CardModel jax = owner.RunState.CreateCard(ModelDb.Card<Jax>(), owner);
    CardPileAddResult result = await CardPileCmd.Add(jax, PileType.Deck);
    CardCmd.PreviewCardPileAdd(result, 2f);
    SetEventFinished(PageDescription("JAX"));
  }

  private async Task Transform()
  {
    Player? owner = Owner;
    if (owner == null)
      return;

    await BeginExperiment("TRANSFORM");
    var prefs = new CardSelectorPrefs(
      L10NLookup($"{Id.Entry}.pages.TRANSFORM.selectionScreenPrompt"), 2);
    IEnumerable<CardModel> selectedCards = await CardSelectCmd.FromDeckForTransformation(owner, prefs);
    Laboratory?.Call("finish_transform");
    foreach (CardModel? card in selectedCards.ToList())
      await CardCmd.TransformToRandom(card, owner.RunState.Rng.Niche, CardPreviewStyle.HorizontalLayout);

    SetEventFinished(PageDescription("TRANSFORM"));
  }

  private async Task Mutagens()
  {
    Player? owner = Owner;
    if (owner == null)
      return;

    await BeginExperiment("MUTAGENS");
    await RelicCmd.Obtain(ModelDb.Relic<MutagenicStrength>().ToMutable(), owner);
    SetEventFinished(PageDescription("MUTAGENS"));
  }
}
