extends Control

# F6 only. Compare the same overlays enlarged and in a five-card hand.
# Mount the installed PCK without loading a run, the save file or combat scripts.
const Assets := preload("res://Sts2BalanceMod/scenes/events/preview/game_assets.gd")
const Samples := preload("res://Sts2BalanceMod/scenes/events/preview/sample_cards.gd")
const WitherFrame := preload("wither_frame.gd")
const NormalityFrame := preload("normality_frame.gd")
const PLAY_INTERVAL := 2.65
const UPGRADE_INTERVAL := 4.1
# The 2–5 card layouts use HandPosHelper's offsets and degrees at 1920 x 1080.
const HAND := {
	5: [Vector3(-340, 10, -8), Vector3(-170, -30, -4), Vector3(0, -50, 0), Vector3(170, -30, 4), Vector3(340, 10, 8)],
	4: [Vector3(-240, -25, -8), Vector3(-80, -50, -4), Vector3(80, -50, 4), Vector3(240, -25, 8)],
	3: [Vector3(-180, -50, -3), Vector3(0, -59, 0), Vector3(180, -50, 3)],
	2: [Vector3(-100, -50, -2), Vector3(100, -50, 2)],
}
const ORDER := [[0, 1, 2, 3, 4], [0, 1, 3, 4], [1, 3, 4], [1, 3]]
const LABEL := Color("ffedbc")
var assets := Assets.new()
var deck: PackedScene
var strings: Dictionary
var keywords: Dictionary
var portraits: Array[Texture2D]
var large: Array[Control]
var palm: Array[Control]
var captions: Array[Label]
var frames: Array[Node2D]
var elapsed := 0.0
var automatic := true
var borders := true
var level := 0
var plays := 0
var upgrade_age := 10.0
var play_age := 10.0
var next_play := PLAY_INTERVAL
var next_upgrade := UPGRADE_INTERVAL
var hand_mode := false
var manual_zoom := false
var zoom := 0.0
var reference: Control
var compare := 0.0
var hint: Label
var hand := Control.new()

func _ready() -> void:
	if not assets.mount(Assets.find_game_pack(), Samples.SCRIPTS):
		push_error("请通过 Directory.Build.props 的 Sts2Path 或 STS2_GAME_PCK 指定本机游戏。")
		set_process(false)
		return
	deck = load("res://scenes/cards/card.tscn")
	strings = JSON.parse_string(FileAccess.get_file_as_string("res://localization/zhs/cards.json"))
	keywords = JSON.parse_string(FileAccess.get_file_as_string("res://localization/zhs/card_keywords.json"))
	for level in 3:
		portraits.append(load("res://images/atlases/card_atlas.sprites/status/wither%d.tres" % (level + 1)))
	build_room()
	large = [make_card(self, "wither"), make_card(self, "normality")]
	for i in 2:
		captions.append(make_label(30, LABEL))
	add_child(hand)
	for id in ["strike_ironclad", "wither", "defend_ironclad", "normality", "strike_ironclad"]:
		palm.append(make_card(hand, id))
	hint = make_label(21, Color("f2e5cee8"))
	hint.size.x = 1800
	hint.position = Vector2(60, 1008)
	# Hold a requested upgrade for inspecting the grip while the idle animation plays.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--wither=") and arg.get_slice("=", 1).is_valid_int():
			level = maxi(0, arg.get_slice("=", 1).to_int())
			automatic = false
	update_stats()
	render()

func build_room() -> void:
	for id in ["00_a", "01_a", "02_b", "03_c"]:
		var layer := load("res://scenes/backgrounds/glory/layers/glory_bg_%s.tscn" % id) as PackedScene
		add_child(layer.instantiate())
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	shade.color = Color("0b06147b")
	add_child(shade)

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
	var status := is_wither or id == "infection"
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
	if is_wither or is_curse:
		var overlay: Node2D = WitherFrame.new() if is_wither else NormalityFrame.new()
		card.get_node("%OverlayContainer").add_child(overlay)
		frames.append(overlay)
	elif id == "infection":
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
	else:
		set_text(card, strings[id.to_upper() + ".description"].replace("{Damage:diff()}", "6").replace("{Block:diff()}", "5"))
	return card

func set_text(card: Control, text: String) -> void:
	var label: RichTextLabel = card.get_node("%DescriptionLabel")
	label.text = "[center]" + text.replace("[gold]", "[color=#efc851]").replace("[/gold]", "[/color]") + "[/center]"

func update_stats() -> void:
	# M01 makes Wither playable. The third illustration persists at higher levels.
	for card in [large[0], palm[1]]:
		card.get_node("%Portrait").texture = portraits[mini(level, 2)]
		card.get_node("%TitleLabel").text = strings["WITHER.title"] + ("+%d" % level if level else "")
		var energy: Label = card.get_node("%EnergyLabel")
		energy.text = str(1 + floori(level * 0.5))
		energy.add_theme_font_size_override("font_size", mini(32, floori(68.0 / energy.text.length())))
		card.get_node("%UnplayableEnergyIcon").visible = plays >= 3
		var text: String = strings["WITHER.description"].replace("{Damage:diff()}", str(3 + 3 * level))
		set_text(card, text + "\n[gold]" + keywords["EXHAUST.title"] + "[/gold]。")
	for card in [large[1], palm[3]]:
		var text: String = strings["NORMALITY.description"].replace("{InCombat:", "").replace("{CalculatedCards}", str(3 - plays)).replace("|}", "")
		text = text.replace("不能打出", "不能\n打出")
		set_text(card, "[gold]" + keywords["UNPLAYABLE.title"] + "[/gold]。\n" + text)
	# NHandCardHolder uses the game's existing ripple behind the card at the limit.
	for card in palm:
		var highlight: TextureRect = card.get_node("%Highlight")
		var curse := card == palm[3]
		highlight.visible = curse == (plays == 3)
		highlight.modulate = Color(0.83, 0, 0.33, 0.98) if curse else Color(0, 0.957, 0.988, 0.98)
		highlight.material.set_shader_parameter("width", 0.075)
	captions[0].text = ("未强化" if level == 0 else "强化 %d 次" % level) + "   ·   %d 点伤害" % (3 + 3 * level)
	captions[1].text = "本回合已打出 %d 张" % plays if plays < 3 else "本回合无法再出牌"
	captions[1].add_theme_color_override("font_color", LABEL if plays < 3 else Color("ffae8e"))

# Changing the progression never stops the idle animation. Values are cumulative:
# only the portrait index saturates; there is no scene restart at Wither +2.
func _process(delta: float) -> void:
	elapsed += delta
	play_age += delta
	upgrade_age += delta
	if automatic:
		next_upgrade -= delta
		next_play -= delta
		if next_upgrade <= 0:
			upgrade(1)
		if next_play <= 0:
			play(1)
			if not manual_zoom and plays == 0:
				hand_mode = not hand_mode
	zoom = move_toward(zoom, float(hand_mode), delta * 1.45)
	compare = move_toward(compare, float(reference != null and reference.visible), delta * 3.6)
	render()

func upgrade(change: int) -> void:
	level = maxi(0, level + change)
	upgrade_age = 0.0 if change > 0 else 10.0
	next_upgrade = UPGRADE_INTERVAL
	update_stats()

func play(change: int) -> void:
	plays = posmod(plays + change, 4)
	play_age = 0.0 if change > 0 else 10.0
	next_play = PLAY_INTERVAL
	update_stats()

func render() -> void:
	var hand_mix := smoothstep(0.0, 1.0, zoom)
	var ref_mix := smoothstep(0.0, 1.0, compare)
	var center := 960.0 - ref_mix * lerpf(290.0, 228.0, hand_mix)
	var spread := lerpf(358, 277, hand_mix) - ref_mix * lerpf(68, 49, hand_mix)
	var size_factor := lerpf(1.78, 1.24, hand_mix) - ref_mix * lerpf(0.30, 0.03, hand_mix)
	for i in large.size():
		var pos := Vector2(center + (i * 2 - 1) * spread, lerpf(492, 339, hand_mix))
		large[i].position = pos
		large[i].scale = Vector2.ONE * size_factor
		captions[i].position = pos + Vector2(-500, 239 * size_factor)
		captions[i].modulate.a = 1.0 - hand_mix
	if reference:
		reference.modulate.a = ref_mix
		captions[2].modulate.a *= ref_mix
	hand.visible = hand_mix > 0.0
	if hand.visible:
		hand.position = Vector2(960, lerpf(1320, 902, hand_mix))
		show_hand(plays, play_age)
	for i in frames.size():
		frames[i].visible = borders
		if borders and (i < 2 or hand.visible):
			if i % 2 == 0:
				frames[i].pose(elapsed, level, upgrade_age)
			else:
				frames[i].pose(elapsed, plays, play_age)
	hint.position.y = 6.0 if hand_mix > 0.35 else 1008.0
	hint.text = "↑ ↓  强化凋萎     ← →  模拟出牌     空格  %s     H  手牌 / 放大     I  感染对照     V  %s     R  重置" % ["停在当前阶段" if automatic else "自动演示", "隐藏动效" if borders else "显示动效"]

func show_hand(plays: int, age: float) -> void:
	var active: Array = ORDER[plays]
	var previous: Array = ORDER[maxi(plays - 1, 0)]
	var move := smoothstep(0, 0.36, age)
	for index in palm.size():
		var card := palm[index]
		var slot := active.find(index)
		var old := previous.find(index)
		card.visible = slot >= 0 or (old >= 0 and move < 1.0)
		if not card.visible:
			continue
		var here: Vector3 = HAND[previous.size()][old]
		var there: Vector3 = HAND[active.size()][slot] if slot >= 0 else Vector3(here.x, here.y - 240, 0)
		var now := here.lerp(there, move)
		card.position = Vector2(now.x, now.y)
		card.rotation_degrees = now.z
		card.scale = Vector2.ONE * 0.8
		card.modulate.a = 1.0 if slot >= 0 else 1.0 - move

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		var step := 1 if event.button_index == MOUSE_BUTTON_LEFT else -1
		# Hit-test the event, not the later cursor position. A card in front can
		# hide part of the adjacent card in the fanned hand.
		var cards := large + palm
		for i in range(cards.size() - 1, -1, -1):
			var card: Control = cards[i]
			if not card.is_visible_in_tree():
				continue
			var point: Vector2 = card.make_canvas_position_local(event.position)
			if not Rect2(-150, -211, 300, 422).has_point(point):
				continue
			if card == large[0] or card == palm[1]:
				automatic = false
				upgrade(step)
			elif card == large[1] or card == palm[3]:
				automatic = false
				play(step)
			return

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	match event.keycode:
		KEY_ESCAPE:
			get_tree().quit()
		KEY_SPACE:
			automatic = not automatic
		KEY_V:
			borders = not borders
		KEY_I:
			if not reference:
				reference = make_card(self, "infection")
				large.append(reference)
				captions.append(make_label(30, LABEL))
				captions[2].text = "感染   ·   原版对照"
			else:
				reference.visible = not reference.visible
				captions[2].visible = reference.visible
		KEY_R:
			level = 0
			plays = 0
			upgrade_age = 10.0
			play_age = 10.0
			next_upgrade = UPGRADE_INTERVAL
			next_play = PLAY_INTERVAL
			manual_zoom = false
			hand_mode = false
			automatic = true
			borders = true
			update_stats()
		KEY_H:
			manual_zoom = true
			hand_mode = not hand_mode
		KEY_UP, KEY_DOWN:
			automatic = false
			upgrade(1 if event.keycode == KEY_UP else -1)
		KEY_LEFT, KEY_RIGHT:
			automatic = false
			play(1 if event.keycode == KEY_RIGHT else -1)
