using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Events;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Acts;
using MegaCrit.Sts2.Core.Random;
using MegaCrit.Sts2.Core.Rewards;
using MegaCrit.Sts2.Core.Runs;
using MegaCrit.Sts2.Core.Saves;
using MegaCrit.Sts2.Core.Settings;
using MegaCrit.Sts2.Core.ValueProps;
using Sts2BalanceMod.Sts2BalanceModCode.Abstract;
using Sts2BalanceMod.Sts2BalanceModCode.Relics;
using STS2RitsuLib.Interop.AutoRegistration;

namespace Sts2BalanceMod.Sts2BalanceModCode.Events;

/// <summary>
/// STS1-EVENT-01 — 诅咒书本：连续阅读并承受伤害后，获得一本事件书。
/// 来源参考 ActsFromThePast.Acts.TheCity.Events.CursedTome。
/// </summary>
[RegisterActEvent(typeof(Hive))]
public sealed class CursedTome : BalanceEventTemplate
{
  public override bool IsShared => false;

  private const int _dmgPage1 = 1;
  private const int _dmgPage2 = 2;
  private const int _dmgPage3 = 3;
  private const int _dmgStop = 3;
  private const int _dmgObtain = 15;

  public override EventAssetProfile AssetProfile => base.AssetProfile with
  {
    VfxScenePath = ModAssetPaths.EventVfx("cursed_tome"),
  };

  private float ShowPage(string page, RelicModel? reward = null)
  {
    if (Node?.GetNodeOrNull<Godot.Node2D>("%Portrait/TomeAtmosphere") is not { } scene)
      return 0f;

    var settings = SaveManager.Instance.SettingsSave;
    float volume = settings.VolumeMaster * settings.VolumeSfx;
    bool fast = SaveManager.Instance.PrefsSave.FastMode != FastModeType.Normal;
    return scene.Call("show_page", page, volume * volume, fast, reward?.GetType().Name ?? "").AsSingle();
  }

  /// <summary>仅限 Act 2（Hive）出现，太早遇到死灵书过于强大。</summary>
  public override bool IsAllowed(IRunState runState) => runState.CurrentActIndex == 1;

  protected override IEnumerable<DynamicVar> CanonicalVars =>
  [
    new IntVar("DmgPage1", _dmgPage1),
    new IntVar("DmgPage2", _dmgPage2),
    new IntVar("DmgPage3", _dmgPage3),
    new IntVar("DmgStop", _dmgStop),
    new IntVar("DmgObtain", _dmgObtain),
  ];

  protected override IReadOnlyList<EventOption> GenerateInitialOptions()
  {
    return
    [
      Option(Read),
      Option(Leave),
    ];
  }

  private Task Read()
  {
    ShowPage("PAGE_1");
    SetEventState(PageDescription("PAGE_1"),
    [
      new EventOption(this, Page1Continue, $"{Id.Entry}.pages.PAGE_1.options.CONTINUE", []).ThatDoesDamage(_dmgPage1),
    ]);
    return Task.CompletedTask;
  }

  private async Task Page1Continue()
  {
    await DamageOwner(_dmgPage1);
    ShowPage("PAGE_2");
    SetEventState(PageDescription("PAGE_2"),
    [
      new EventOption(this, Page2Continue, $"{Id.Entry}.pages.PAGE_2.options.CONTINUE", []).ThatDoesDamage(_dmgPage2),
    ]);
  }

  private async Task Page2Continue()
  {
    await DamageOwner(_dmgPage2);
    ShowPage("PAGE_3");
    SetEventState(PageDescription("PAGE_3"),
    [
      new EventOption(this, Page3Continue, $"{Id.Entry}.pages.PAGE_3.options.CONTINUE", []).ThatDoesDamage(_dmgPage3),
    ]);
  }

  private async Task Page3Continue()
  {
    await DamageOwner(_dmgPage3);
    ShowPage("LAST_PAGE");
    // Use a single draw for the hover preview, animated cover and reward.
    var book = GetRandomBook(Rng);
    SetEventState(PageDescription("LAST_PAGE"),
    [
      new EventOption(this, () => Obtain(book), $"{Id.Entry}.pages.LAST_PAGE.options.OBTAIN",
        HoverTipFactory.FromRelic(book)).ThatDoesDamage(_dmgObtain),
      new EventOption(this, Stop, $"{Id.Entry}.pages.LAST_PAGE.options.STOP", []).ThatDoesDamage(_dmgStop),
    ]);
  }

  private async Task Obtain(RelicModel book)
  {
    Player? owner = Owner;
    if (owner == null)
      return;

    await DamageOwner(_dmgObtain);
    await Cmd.Wait(ShowPage("OBTAIN", book));
    await RewardsCmd.OfferCustom(owner,
    [
      new RelicReward(book.ToMutable(), owner),
    ]);
    SetEventFinished(PageDescription("OBTAIN"));
  }

  private async Task Stop()
  {
    await DamageOwner(_dmgStop);
    ShowPage("STOP");
    SetEventFinished(PageDescription("STOP"));
  }

  private Task Leave()
  {
    ShowPage("LEAVE");
    SetEventFinished(PageDescription("LEAVE"));
    return Task.CompletedTask;
  }

  private async Task DamageOwner(int amount)
  {
    Player? owner = Owner;
    if (owner?.Creature == null)
      return;

    await CreatureCmd.Damage(
      new ThrowingPlayerChoiceContext(),
      owner.Creature,
      amount,
      ValueProp.Unblockable | ValueProp.Unpowered,
      null,
      null);
  }

  internal RelicModel GetRandomBook(Rng rng)
  {
    Player? owner = Owner;
    if (owner == null)
      return ModelDb.Relic<Necronomicon>();

    var possibleBooks = new List<RelicModel>();
    if (!owner.Relics.Any(r => r is Necronomicon))
      possibleBooks.Add(ModelDb.Relic<Necronomicon>());
    if (!owner.Relics.Any(r => r is Enchiridion))
      possibleBooks.Add(ModelDb.Relic<Enchiridion>());
    if (!owner.Relics.Any(r => r is NilrysCodex))
      possibleBooks.Add(ModelDb.Relic<NilrysCodex>());

    return possibleBooks.Count == 0
      ? ModelDb.Relic<Necronomicon>()
      : rng.NextItem(possibleBooks)!;
  }
}
