extends Control

# Mount the installed PCK without loading a run, the save file or combat scripts.
const Assets := preload("res://Sts2BalanceMod/scenes/events/preview/game_assets.gd")
const Samples := preload("res://Sts2BalanceMod/scenes/events/preview/sample_cards.gd")
# The 2–5 card layouts use HandPosHelper's offsets and degrees at 1920 x 1080.
const HAND := {
	5: [Vector3(-340, 10, -8), Vector3(-170, -30, -4), Vector3(0, -50, 0), Vector3(170, -30, 4), Vector3(340, 10, 8)],
	4: [Vector3(-240, -25, -8), Vector3(-80, -50, -4), Vector3(80, -50, 4), Vector3(240, -25, 8)],
	3: [Vector3(-180, -50, -3), Vector3(0, -59, 0), Vector3(180, -50, 3)],
	2: [Vector3(-100, -50, -2), Vector3(100, -50, 2)],
}
const LABEL := Color("ffedbc")
var assets := Assets.new()
var deck: PackedScene
var strings: Dictionary
var keywords: Dictionary

func mount_game() -> bool:
	if not assets.mount(Assets.find_game_pack(), Samples.SCRIPTS):
		push_error("请通过 Directory.Build.props 的 Sts2Path 或 STS2_GAME_PCK 指定本机游戏。")
		set_process(false)
		set_process_input(false)
		set_process_unhandled_key_input(false)
		return false
	deck = load("res://scenes/cards/card.tscn")
	strings = JSON.parse_string(FileAccess.get_file_as_string("res://localization/zhs/cards.json"))
	keywords = JSON.parse_string(FileAccess.get_file_as_string("res://localization/zhs/card_keywords.json"))
	return true

func make_label(font_size: int, tint: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_override("font", assets.bold)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	label.add_theme_color_override("font_outline_color", Color("130f19db"))
	label.add_theme_constant_override("outline_size", 6)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size = Vector2(1000, 54)
	add_child(label)
	return label

func make_card(parent: Control, id: String) -> Control:
	var card := deck.instantiate() as Control
	parent.add_child(card)
	var is_wither := id == "wither"
	var is_curse := id == "normality"
	var status := id in ["wither", "infection", "beckon"]
	var pool := "status" if status else ("curse" if is_curse else "ironclad")
	var rarity := pool if pool != "ironclad" else "common"
	var frame_color := "colorless" if status else ("curse" if is_curse else "red")
	var shape := "attack" if id == "strike_ironclad" else "skill"
	var banner := load("res://materials/cards/banners/card_banner_%s_mat.tres" % rarity)
	for part in ["AncientBanner", "AncientPortrait", "AncientBorder", "AncientTextBg", "Enchantment", "StarIcon", "Highlight", "Lock"]:
		card.get_node("%" + part).hide()
	for part in ["TypePlaque", "TitleBanner", "PortraitBorder"]:
		card.get_node("%" + part).material = banner
	var frame: TextureRect = card.get_node("%Frame")
	frame.texture = load("res://images/atlases/ui_atlas.sprites/card/card_frame_%s_s.tres" % shape)
	frame.material = load("res://materials/cards/frames/card_frame_%s_mat.tres" % frame_color)
	frame.show()
	var edge: TextureRect = card.get_node("%PortraitBorder")
	edge.texture = load("res://images/atlases/ui_atlas.sprites/card/card_portrait_border_%s_s.tres" % shape)
	edge.show()
	card.get_node("%TitleBanner").texture = load("res://images/atlases/ui_atlas.sprites/card/card_banner.tres")
	var title: Label = card.get_node("%TitleLabel")
	title.add_theme_font_override("font", assets.bold)
	title.add_theme_color_override("font_outline_color", Color("4f522f") if status else (Color("550b9e") if is_curse else Color("4d4b40")))
	title.text = strings[id.to_upper() + ".title"]
	var type: Label = card.get_node("%TypeLabel")
	type.add_theme_font_override("font", assets.regular)
	type.text = "状态" if status else ("诅咒" if is_curse else ("攻击" if shape == "attack" else "技能"))
	var cost: TextureRect = card.get_node("%EnergyIcon")
	cost.visible = not is_curse and id != "infection"
	cost.texture = load("res://images/atlases/ui_atlas.sprites/card/energy_%s.tres" % ("ironclad" if pool == "ironclad" else "colorless"))
	card.get_node("%EnergyLabel").add_theme_color_override("font_color", Color("fff6e2"))
	card.get_node("%EnergyLabel").add_theme_color_override("font_outline_color", Color("5c5440"))
	card.get_node("%EnergyLabel").text = "1"
	var description: RichTextLabel = card.get_node("%DescriptionLabel")
	description.add_theme_font_override("normal_font", assets.regular)
	description.add_theme_font_override("bold_font", assets.bold)
	if not is_wither:
		card.get_node("%Portrait").texture = load("res://images/atlases/card_atlas.sprites/%s/%s.tres" % [pool, id])
	if id == "infection":
		var text: String = strings["INFECTION.description"].replace("{Damage:diff()}", "3")
		set_text(card, "[gold]" + keywords["UNPLAYABLE.title"] + "[/gold]。\n" + text)
		# The optional comparison only loads the player's own scene on demand.
		# The in-game preference listener would need a running SaveManager.
		var listener := GDScript.new()
		listener.source_code = "extends Node"
		listener.reload()
		listener.take_over_path("res://src/Core/Nodes/Animation/NPhobiaAnimationToggler.cs")
		assets.stand_ins.append(listener)
		card.get_node("%OverlayContainer").add_child(load("res://scenes/cards/overlays/infection.tscn").instantiate())
	elif pool == "ironclad":
		set_text(card, strings[id.to_upper() + ".description"].replace("{Damage:diff()}", "6").replace("{Block:diff()}", "5"))
	return card

func set_text(card: Control, text: String) -> void:
	var label: RichTextLabel = card.get_node("%DescriptionLabel")
	label.text = "[center]" + text.replace("[gold]", "[color=#efc851]").replace("[/gold]", "[/color]") + "[/center]"
