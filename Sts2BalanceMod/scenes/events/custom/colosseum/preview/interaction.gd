@tool
extends "res://Sts2BalanceMod/scenes/events/default_event_layout.gd"

# F6 skips combat. Only the real event model changes run state, votes and rewards.
var choices: Array[String] = []
var layers: PanelContainer

func setup_event() -> void:
	layers = PanelContainer.new()
	layers.position = Vector2(18, 24)
	layers.hide()
	add_child(layers)
	var rows := VBoxContainer.new()
	layers.add_child(rows)
	var toggles := {"阳光": "Sunlight", "地面扬沙": "GroundDust", "旗帜": "Standards",
		"闸门": "Portcullis", "看台观众": "Crowd", "浮尘": "Dust", "彩纸和金币": "Celebration"}
	for title in toggles:
		var layer: CanvasItem = effects.get_node("Illustration/" + toggles[title])
		var toggle := CheckButton.new()
		toggle.focus_mode = Control.FOCUS_NONE
		toggle.text = title
		toggle.button_pressed = true
		toggle.add_theme_font_override("font", assets.regular)
		toggle.add_theme_font_size_override("font_size", 22)
		toggle.custom_minimum_size = Vector2(205, 44)
		toggle.toggled.connect(layer.set_visible)
		rows.add_child(toggle)

func initial() -> void:
	visit("INITIAL")

func visit(page: String) -> void:
	animated = true
	choices.clear()
	match page:
		"INITIAL":
			effects.enter_arena(0)
			choices.assign(["FIGHT"])
		"POST_FIRST":
			effects.enter_arena(1)
			choices.assign(["FIGHT_AGAIN", "FLEE"])
		"POST_SECOND":
			effects.enter_arena(2)
		"FLEE":
			effects.flee()
	show_page(page + ".description")
	if choices.is_empty():
		add_option("继续", "", initial)
	for choice in choices:
		var key := prefix + "pages." + page + ".options." + choice
		add_option(entries[key + ".title"], entries[key + ".description"], choose.bind(choice))
		# The standalone preview substitutes a plain RichTextLabel for MegaRichTextLabel.
		var label: RichTextLabel = %OptionsContainer.get_child(-1).get_node("%Text")
		var size_px := label.get_theme_font_size("normal_font_size")
		while label.get_content_height() > label.size.y and size_px > 16:
			size_px -= 1
			label.add_theme_font_size_override("normal_font_size", size_px)
			label.add_theme_font_size_override("bold_font_size", size_px)

func choose(option: String) -> void:
	if busy or not choices.has(option):
		return
	if option == "FLEE":
		visit("FLEE")
		return
	busy = true
	animated = true
	effects.begin_fight()
	clear_options()
	refresh()
	await get_tree().create_timer(0.88).timeout
	busy = false
	visit("POST_FIRST" if option == "FIGHT" else "POST_SECOND")

func key_hint() -> String:
	return "1 / 2  选择    L  图层    R  重来    "

func event_key(keycode: Key) -> void:
	if keycode == KEY_L:
		layers.visible = not layers.visible
	elif keycode == KEY_R:
		initial()
	elif keycode == KEY_1 or keycode == KEY_2:
		var index := keycode - KEY_1
		if choices.is_empty() and index == 0:
			initial()
		elif index < choices.size():
			choose(choices[index])

func refresh() -> void:
	super.refresh()
	effects.shade.visible = layout.get_node("VBoxContainer").visible
	for player in [effects.stands, effects.ovation, effects.jeers, effects.triumph]:
		player.stream_paused = muted or not animated
