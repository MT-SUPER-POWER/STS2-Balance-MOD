using System.Text.RegularExpressions;
using Godot;
using HarmonyLib;
using MegaCrit.Sts2.addons.mega_text;
using MegaCrit.Sts2.Core.Entities.UI;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Localization.Formatters;
using MegaCrit.Sts2.Core.Models.CardPools;
using MegaCrit.Sts2.Core.Nodes.Cards;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

/// <summary>
/// CARD-MELODY-ICON-01 — Show the Fool's melodies as icons on the card face.
/// Target: MegaCrit.Sts2.Core.Nodes.Cards.NCard.UpdateVisuals(PileType, CardPreviewMode).
/// Reason: Format the visible labels only, leaving card names and descriptions searchable.
/// WARNING: D:\Game\Sts2Code\src\MegaCrit.Sts2.Core.Nodes.Cards\NCard.cs refreshes both
/// labels here, including upgrade previews. Recheck field names and pooling after game updates.
/// </summary>
[HarmonyPatch(typeof(NCard), nameof(NCard.UpdateVisuals))]
internal static class MelodyIconPatch
{
  private const string IconTitleName = "BalanceMelodyTitle";

  private static void Postfix(NCard __instance, MegaLabel ____titleLabel, MegaRichTextLabel ____descriptionLabel)
  {
    if (!__instance.IsNodeReady())
      return;

    bool visibleFool = __instance.Visibility == ModelVisibility.Visible && __instance.Model?.Pool is FoolCardPool;
    UpdateTitle(____titleLabel, visibleFool);
    if (visibleFool)
      ____descriptionLabel.SetTextAutoSize(MelodyText.Description(____descriptionLabel.Text));
  }

  internal static void UpdateTitle(MegaLabel title, bool visibleFool)
  {
    // NCard is pooled. A previous melody title must never reveal a hidden card or cover its successor.
    if (!visibleFool && title.GetChildCount() == 0)
      return;

    var iconTitle = title.GetNodeOrNull<MegaRichTextLabel>(IconTitleName);
    string original = title.Text;
    string formatted = visibleFool ? MelodyText.Title(original) : original;
    if (formatted == original)
    {
      if (iconTitle is { Visible: true })
      {
        iconTitle.Hide();
        title.SelfModulate = Colors.White;
      }
      return;
    }

    iconTitle ??= CreateIconTitle(title);
    iconTitle.AddThemeColorOverride("default_color", title.GetThemeColor("font_color"));
    iconTitle.AddThemeColorOverride("font_outline_color", title.GetThemeColor("font_outline_color"));
    iconTitle.SetTextAutoSize("[center]" + formatted + "[/center]");
    iconTitle.Show();
    title.SelfModulate = Colors.Transparent;
  }

  // The original title is a plain Label. Keep its text, layout and inherited visibility.
  private static MegaRichTextLabel CreateIconTitle(MegaLabel title)
  {
    var label = new MegaRichTextLabel
    {
      Name = IconTitleName,
      BbcodeEnabled = true,
      ScrollActive = false,
      MouseFilter = Control.MouseFilterEnum.Ignore,
      VerticalAlignment = VerticalAlignment.Center,
      AutowrapMode = TextServer.AutowrapMode.Off,
      IsHorizontallyBound = true,
      MinFontSize = title.MinFontSize,
      MaxFontSize = title.MaxFontSize
    };
    label.AddThemeFontOverride("normal_font", title.GetThemeFont("font"));
    label.AddThemeFontSizeOverride("normal_font_size", title.MaxFontSize);
    label.AddThemeConstantOverride("outline_size", title.GetThemeConstant("outline_size"));
    title.AddChild(label);
    label.SetAnchorsAndOffsetsPreset(Control.LayoutPreset.FullRect);
    return label;
  }
}

internal static class MelodyText
{
  private const string Notes = "Wah|Cho|Ki|哇|啾|叽|Ва|Чу|Ки";
  private static readonly Regex TitleNote = new($@"(?<!\w)({Notes})(?!\w)");
  private static readonly Regex QuotedNote = new($@"[“""«]({Notes})[”""»]");

  internal static string Title(string text) => TitleNote.Replace(text, match => $"[img]{PathFor(match)}[/img]");

  // Match the size of the inline energy icons, including on cards with both icon types.
  internal static string Description(string text) =>
    QuotedNote.Replace(text, match => $"[img=24x24]{PathFor(match)}[/img]");

  private static string PathFor(Match match) => MelodyIcons.GetIconPaths(match.Groups[1].Value switch
  {
    "Wah" or "哇" or "Ва" => StaticHoverTip.WahMelody,
    "Cho" or "啾" or "Чу" => StaticHoverTip.ChoMelody,
    "Ki" or "叽" or "Ки" => StaticHoverTip.KiMelody,
    _ => throw new ArgumentOutOfRangeException(nameof(match))
  })[0];
}
