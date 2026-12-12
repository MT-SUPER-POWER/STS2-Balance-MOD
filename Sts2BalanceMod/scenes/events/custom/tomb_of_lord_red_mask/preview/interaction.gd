@tool
extends "res://Sts2BalanceMod/scenes/events/default_event_layout.gd"

const GoldSound := preload("res://Sts2BalanceMod/scenes/events/preview/gold_sound.gd")
const TRIBUTES := ["TRIBUTE_ROMEO", "TRIBUTE_POINTY", "TRIBUTE_BEAR", "LEAVE"]
const LOCKED := ["TRIBUTE_ROMEO_LOCKED", "LEAVE"]

var has_mask := true
var choosing := false
var layers: PanelContainer
var gold_sound: GoldSound
var relic: AudioStreamPlayer

func _ready() -> void:
	super._ready()
	# Don't mount a game pack into the editor's resource cache. In F6 the
	# running memorial loads the full-size relic after the pack is mounted.
	if Engine.is_editor_hint():
		var icon := Image.new()
		if icon.load_png_from_buffer(FileAccess.get_file_as_bytes("res://Assets/relics/red_mask.png")) == OK:
			var mask := effects.get_node("Illustration/RedMask") as Sprite2D
			mask.texture = ImageTexture.create_from_image(icon)

func setup_event() -> void:
	gold_sound = GoldSound.new()
	add_child(gold_sound)
	gold_sound.setup(GameAssets.find_game_pack())
	relic = AudioStreamPlayer.new()
	if ResourceLoader.exists("res://debug_audio/relic_get.mp3"):
		relic.stream = load("res://debug_audio/relic_get.mp3")
	relic.volume_db = -7.0
	add_child(relic)
	effects.cavern.play()
	layers = PanelContainer.new()
	layers.position = Vector2(18, 24)
	layers.hide()
	add_child(layers)
	var rows := VBoxContainer.new()
	layers.add_child(rows)
	var toggles := {"熔岩": "Lava", "热雾": "HeatHaze", "面具": "RedMask", "余烬": "Ash",
		"祭火": "Votives", "缅怀": "Remembrance", "金币雨": "Gold"}
	for title in toggles:
		var layer: CanvasItem = effects.get_node("Illustration/" + toggles[title])
		var button := CheckButton.new()
		button.text = title
		button.add_theme_font_override("font", assets.regular)
		button.add_theme_font_size_override("font_size", 22)
		button.custom_minimum_size = Vector2(174, 44)
		button.focus_mode = Control.FOCUS_NONE
		button.button_pressed = true
		button.toggled.connect(func(on: bool): layer.visible = on)
		rows.add_child(button)

func initial() -> void:
	choosing = true
	gold_sound.stop()
	relic.stop()
	effects.enter_tomb(has_mask)
	show_page("INITIAL.description")
	for option in (TRIBUTES if has_mask else LOCKED):
		var key: String = prefix + "pages.INITIAL.options." + option
		var details: String = entries[key + ".description"]
		add_option(entries[key + ".title"], details.format({"Gold": 222}), choose.bind(option))
		if option == "TRIBUTE_ROMEO_LOCKED":
			var lock := %OptionsContainer.get_child(-1) as Control
			lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lock.focus_mode = Control.FOCUS_NONE
			lock.modulate = Color(0.72, 0.64, 0.64, 0.75)

func choose(option: String) -> void:
	if not choosing or not has_mask and option != "LEAVE":
		return
	choosing = false
	animated = true
	effects.remember(option, option == "TRIBUTE_ROMEO")
	if not muted:
		if option == "TRIBUTE_ROMEO":
			gold_sound.play(3, 1.0)
		elif option != "LEAVE" and relic.stream:
			relic.play()
	show_page(option + ".description")
	add_option("继续", "", initial)

func key_hint() -> String:
	return "1–4  选择    K  %s面具    L  图层    R  重来    " % ("摘下" if has_mask else "戴上")

func event_key(keycode: Key) -> void:
	match keycode:
		KEY_L:
			layers.visible = not layers.visible
		KEY_R:
			initial()
		KEY_K:
			has_mask = not has_mask
			initial()
		KEY_1, KEY_2, KEY_3, KEY_4:
			var index := keycode - KEY_1
			var options := TRIBUTES if has_mask else LOCKED
			if not choosing:
				if index == 0:
					initial()
			elif index < options.size():
				choose(options[index])

func refresh() -> void:
	super.refresh()
	var silent := muted or not animated
	effects.cavern.stream_paused = silent
	if silent:
		gold_sound.stop()
		relic.stop()
		for voice in effects.echoes.values():
			voice.stop()
