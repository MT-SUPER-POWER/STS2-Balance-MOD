@tool
extends "res://Sts2BalanceMod/scenes/events/default_event_layout.gd"

const Selection := preload("res://Sts2BalanceMod/scenes/events/custom/augmenter/preview/selection.gd")
var selector: Selection
var layers: PanelContainer
var choosing := false
var reward: Control
var relic_sound: AudioStreamPlayer

func extra_scripts() -> Array:
	return Selection.SCRIPTS + Selection.Samples.SCRIPTS

func setup_event() -> void:
	selector = Selection.new()
	add_child(selector)
	selector.prepare(assets.regular, assets.bold, entries[prefix + "pages.TRANSFORM.selectionScreenPrompt"])
	relic_sound = AudioStreamPlayer.new()
	relic_sound.stream = load("res://debug_audio/relic_get.mp3")
	relic_sound.volume_db = -7.0
	add_child(relic_sound)
	layers = PanelContainer.new()
	layers.position = Vector2(18,24)
	layers.hide()
	add_child(layers)
	var rows := VBoxContainer.new()
	layers.add_child(rows)
	var toggles := {"光影与眼睛":"Firelight", "针筒药液":"Serum", "炼药炉":"Distiller",
		"烟雾":"Vapour", "余烬":"Motes", "实验反应":"Reaction"}
	for title in toggles:
		var part: CanvasItem = effects.get_node("Illustration/" + toggles[title])
		var toggle := CheckButton.new()
		toggle.text = title
		toggle.add_theme_font_override("font", assets.regular)
		toggle.add_theme_font_size_override("font_size", 22)
		toggle.custom_minimum_size = Vector2(205,44)
		toggle.focus_mode = Control.FOCUS_NONE
		toggle.button_pressed = true
		toggle.toggled.connect(func(on: bool): part.visible = on)
		rows.add_child(toggle)

func initial() -> void:
	choosing = true
	effects.reset()
	relic_sound.stop()
	if is_instance_valid(reward):
		reward.queue_free()
	show_page("INITIAL.description")
	for i in effects.CHOICES.size():
		var locked: bool = i == 1 and not effects.can_transform
		var key: String = prefix + "pages.INITIAL.options." + effects.CHOICES[i] + ("_LOCKED" if locked else "")
		add_option(entries[key + ".title"], entries[key + ".description"].format({"Cards": 2}), choose.bind(i))
		if locked:
			var option := %OptionsContainer.get_child(-1) as Control
			option.mouse_filter = Control.MOUSE_FILTER_IGNORE
			option.focus_mode = Control.FOCUS_NONE
			option.modulate = Color(0.67,0.6,0.63,0.78)

func choose(index: int) -> void:
	if busy or not choosing or (index == 1 and not effects.can_transform):
		return
	choosing = false
	animated = true
	busy = true
	clear_options()
	var key: String = effects.CHOICES[index]
	var wait: float = effects.begin_experiment(key)
	refresh()
	if wait > 0:
		await get_tree().create_timer(wait).timeout
	if key == "TRANSFORM":
		selector.reveal()
		await selector.transformed
		effects.finish_transform()
	elif key == "JAX":
		reward = selector.jax()
		_display_reward(0.92, 1.6)
	elif key == "MUTAGENS" and not muted:
		relic_sound.play()
	busy = false
	show_page(key + ".description")
	add_option("继续", "", initial)

func _display_reward(factor: float, duration: float) -> void:
	add_child(reward)
	var illustration: Control = effects.get_node("Illustration")
	reward.global_position = illustration.get_global_transform() * Vector2(704, 424) - reward.pivot_offset
	reward.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reward.scale = Vector2.ONE * factor
	var tween := reward.create_tween()
	tween.tween_property(reward,"scale",reward.scale,0.26).from(Vector2.ONE*0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(duration)
	tween.tween_property(reward,"modulate:a",0.0,0.22)
	tween.tween_callback(reward.queue_free)

func key_hint() -> String:
	if busy and effects.choice == 1:
		return "点选两张牌    再点一次取消选择    "
	return "1–3  选择    K  切换锁定    L  图层    R  重来    "

func event_key(keycode: Key) -> void:
	match keycode:
		KEY_1, KEY_2, KEY_3: choose(keycode - KEY_1)
		KEY_R: initial()
		KEY_K:
			effects.can_transform = not effects.can_transform
			initial()
		KEY_L: layers.visible = not layers.visible

func refresh() -> void:
	super.refresh()
	var silent := muted or not animated
	effects.set_volume(0.0 if silent else 1.0, 0.0 if silent else 1.0)
	if silent:
		relic_sound.stop()
