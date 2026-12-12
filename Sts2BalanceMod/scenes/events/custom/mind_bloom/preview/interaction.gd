@tool
extends "res://Sts2BalanceMod/scenes/events/default_event_layout.gd"

# Only the event pages are simulated. Combat, votes and rewards stay in MindBloom.cs.
const GoldSound := preload("res://Sts2BalanceMod/scenes/events/custom/mind_bloom/preview/gold_sound.gd")
var gold_sound: GoldSound
var current := "INITIAL"
var late := false
var choices: Array[String] = []
var layers: PanelContainer

func setup_event() -> void:
	gold_sound = GoldSound.new()
	add_child(gold_sound)
	gold_sound.setup(GameAssets.find_game_pack())
	effects.gold_chime.connect(_gold_chime)
	layers = PanelContainer.new()
	layers.position = Vector2(18, 24)
	layers.hide()
	add_child(layers)
	var rows := VBoxContainer.new()
	layers.add_child(rows)
	var toggles := {"火焰与光照": "Firelight", "骷髅微光": "Whispers", "火星": "Sparks", "前景与绽放": "Embers", "金币雨": "Gold"}
	for title in toggles:
		var layer: Node2D = effects.get_node("Illustration/" + toggles[title])
		var toggle := CheckButton.new()
		toggle.text = title
		toggle.add_theme_font_override("font", assets.regular)
		toggle.add_theme_font_size_override("font_size", 22)
		toggle.focus_mode = Control.FOCUS_NONE
		toggle.button_pressed = true
		toggle.toggled.connect(func(enabled: bool): layer.visible = enabled)
		rows.add_child(toggle)

func key_hint() -> String:
	return "1 / 2 / 3  选择    H  富足/健康    L  图层    R  重来    "

func initial() -> void:
	visit("INITIAL")

func _gold_chime(size: int, gain: float) -> void:
	if not muted and animated:
		gold_sound.play(size, gain)

func visit(next: String) -> void:
	if busy:
		return
	animated = true
	gold_sound.stop()
	effects.show_vision(next)
	if next == "GOLD":
		_gold_chime(3, 1.0)
	refresh()
	if next == "FIGHT" or next == "CONTINUE_FIGHT":
		busy = true
		clear_options()
		await get_tree().create_timer(1.35).timeout
		busy = false
		visit("POST_FIRST" if next == "FIGHT" else "INITIAL")
		return
	current = next
	show_page(current + ".description")
	choices.clear()
	match current:
		"INITIAL":
			choices.assign(["FIGHT", "UPGRADE", "HEAL" if late else "GOLD"])
		"POST_FIRST":
			choices.assign(["CONTINUE_FIGHT", "LEAVE_AFTER_FIRST_FIGHT"])
		_:
			add_option("继续", "", initial)
			return
	for choice in choices:
		var key := prefix + "pages." + current + ".options." + choice
		var desc: String = entries[key + ".description"]
		add_option(entries[key + ".title"], desc.format({"Gold": 999}), choose.bind(choice))

func choose(key: String) -> void:
	visit("LEAVE_AFTER_FIRST" if key == "LEAVE_AFTER_FIRST_FIGHT" else key)

func event_key(keycode: Key) -> void:
	match keycode:
		KEY_L:
			layers.visible = not layers.visible
		KEY_R:
			initial()
		KEY_H:
			late = not late
			initial()
		KEY_1, KEY_2, KEY_3:
			var index := keycode - KEY_1
			if choices.is_empty() and index == 0:
				initial()
			elif index < choices.size():
				choose(choices[index])

func refresh() -> void:
	super.refresh()
	if muted or not animated:
		gold_sound.stop()
	for player in [effects.wind, effects.rush, effects.chime]:
		player.stream_paused = muted or not animated
