@tool
extends "res://Sts2BalanceMod/scenes/events/default_event_layout.gd"

const Removal := preload("res://Sts2BalanceMod/scenes/events/custom/cleric/preview/removal.gd")
const GoldSound := preload("res://Sts2BalanceMod/scenes/events/preview/gold_sound.gd")
const VALUES := {"HealCost":35, "PurifyCost":75, "Heal":20, "GoldCost":75}
var selection: Removal
var payment: GoldSound
var locked := false
var choices: Array[String] = []
var layers: PanelContainer

func extra_scripts() -> Array:
	return Removal.SCRIPTS + Removal.Samples.SCRIPTS

func setup_event() -> void:
	payment = GoldSound.new()
	add_child(payment)
	payment.setup(GameAssets.find_game_pack())
	selection = Removal.new()
	add_child(selection)
	selection.prepare(assets.regular, assets.bold)
	_layer_menu()

func _layer_menu() -> void:
	if layers:
		layers.queue_free()
	layers = PanelContainer.new()
	layers.position = Vector2(18,24)
	layers.hide()
	add_child(layers)
	var rows := VBoxContainer.new()
	layers.add_child(rows)
	var items := {"洞窟与金盔": effects.sanctuary, "掌心法术": effects.palms, "星火与祝福": effects.blessing}
	if effects.disguise:
		items["城巷与披风"] = effects.disguise
	for title in items:
		var layer: CanvasItem = items[title]
		var toggle := CheckButton.new()
		toggle.text = title
		toggle.button_pressed = true
		toggle.add_theme_font_override("font", assets.regular)
		toggle.add_theme_font_size_override("font_size", 22)
		toggle.focus_mode = Control.FOCUS_NONE
		toggle.custom_minimum_size = Vector2(206,44)
		toggle.toggled.connect(layer.set_visible)
		rows.add_child(toggle)

func initial() -> void:
	payment.stop()
	selection.sound.stop()
	effects.reset()
	effects.set_available(event_id == "CLERIC" or not locked, not locked)
	if event_id == "CLERIC":
		_display("INITIAL", ["HEAL","PURIFY_LOCKED" if locked else "PURIFY","LEAVE"])
	else:
		_display("INITIAL", ["GIVE_GOLD_LOCKED" if locked else "GIVE_GOLD","LEAVE"])

func _display(page: String, actions: Array) -> void:
	choices.assign(actions)
	show_page(page + ".description")
	if actions.is_empty():
		add_option("继续", "", _switch_event)
	for key in choices:
		var loc := prefix + "pages." + page + ".options." + key
		var desc: String = entries[loc + ".description"]
		add_option(entries[loc + ".title"], desc.format(VALUES), _choose.bind(key))
		if key.ends_with("_LOCKED"):
			var button := %OptionsContainer.get_child(-1) as Control
			button.modulate = Color(0.64,0.59,0.62,0.78)
			button.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.focus_mode = Control.FOCUS_NONE

func _choose(key: String) -> void:
	if busy or not choices.has(key) or key.ends_with("_LOCKED"):
		return
	busy = true
	animated = true
	choices.clear()
	clear_options()
	refresh()
	if key in ["HEAL","PURIFY","GIVE_GOLD"] and not muted:
		payment.play(1, 1.0)
	if key == "GIVE_GOLD":
		await get_tree().create_timer(effects.reveal()).timeout
		effects.finish_reveal()
		busy = false
		_display("GAVE_GOLD", ["REMOVE_CARD"])
		return
	if key in ["PURIFY","REMOVE_CARD"]:
		await get_tree().create_timer(effects.purify()).timeout
		selection.open()
		refresh()
		await selection.removed
		effects.finish_purification()
	elif key == "HEAL":
		effects.heal()
	elif key == "LEAVE":
		effects.leave()
	busy = false
	_display(key, [])

func _switch_event() -> void:
	if busy:
		return
	# Only the demo links the two chapters. In a run their independent eligibility is unchanged.
	event_id = "OLD_BEGGAR" if event_id == "CLERIC" else "CLERIC"
	prefix = "STS2_BALANCE_MOD_EVENT_" + event_id + "."
	%Title.text = entries[prefix + "title"]
	var scene := load("res://Sts2BalanceMod/scenes/events/custom/%s/vfx.tscn" % event_id.to_lower()) as PackedScene
	portrait.remove_child(effects)
	effects.queue_free()
	effects = scene.instantiate()
	effects.position = Vector2(268,49)
	portrait.add_child(effects)
	locked = false
	animated = true
	_layer_menu()
	initial()

func key_hint() -> String:
	if selection and selection.visible:
		return "选一张牌净化    "
	return "1–3 选择    E 切换事件    R 重来    K 锁定    L 图层    "

func event_key(key: Key) -> void:
	match key:
		KEY_E: _switch_event()
		KEY_R: initial()
		KEY_L: layers.visible = not layers.visible
		KEY_K:
			locked = not locked
			initial()
		KEY_1, KEY_2, KEY_3:
			var i := key - KEY_1
			if choices.is_empty() and i == 0:
				_switch_event()
			elif i < choices.size():
				_choose(choices[i])

func refresh() -> void:
	super.refresh()
	var gain := 0.0 if muted or not animated else 1.0
	effects.set_mix(gain,gain)
	if gain == 0:
		payment.stop()
		selection.sound.stop()
