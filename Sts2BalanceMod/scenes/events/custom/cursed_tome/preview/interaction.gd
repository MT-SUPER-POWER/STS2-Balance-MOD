@tool
extends "res://Sts2BalanceMod/scenes/events/default_event_layout.gd"

# Preview only. The actual damage, relic selection and rewards stay in CursedTome.cs.
const DAMAGE := {"DmgPage1": 1, "DmgPage2": 2, "DmgPage3": 3, "DmgObtain": 15, "DmgStop": 3}
const OPTIONS := {
	"INITIAL": {"READ": "PAGE_1", "LEAVE": "LEAVE"},
	"PAGE_1": {"CONTINUE": "PAGE_2"},
	"PAGE_2": {"CONTINUE": "PAGE_3"},
	"PAGE_3": {"CONTINUE": "LAST_PAGE"},
	"LAST_PAGE": {"OBTAIN": "OBTAIN", "STOP": "STOP"},
}
var current := "INITIAL"
var layers: PanelContainer
var cover_index := 0

func setup_event() -> void:
	layers = PanelContainer.new()
	layers.hide()
	add_child(layers)
	layers.position = Vector2(18, 24)
	var rows := VBoxContainer.new()
	layers.add_child(rows)
	var illustration := effects.get_node("Illustration")
	var toggles := {
		"神庙与石台": portrait,
		"书本投影": illustration.get_node("Dais/BookShadow"),
		"书本": illustration.get_node("Dais/Lectern/Stage/Rig/BookLayer"),
		"符文紫气": illustration.get_node("Dais/InkSmoke"),
		"柱间蓝雾": illustration.get_node("FloorMist"),
		"前景薄雾": illustration.get_node("FrontMist"),
		"地面流雾": illustration.get_node("BlueVeil"),
		"余烬": illustration.get_node("Dais/Ash"),
		"燃烧": illustration.get_node("Dais/BurningPaper"),
		"凝视": illustration.get_node("Dais/WatchingEye"),
		"事件界面": layout.get_node("VBoxContainer"),
	}
	for title in toggles:
		var layer = toggles[title]
		var toggle := CheckButton.new()
		toggle.text = title
		toggle.add_theme_font_override("font", assets.regular)
		toggle.add_theme_font_size_override("font_size", 22)
		toggle.custom_minimum_size = Vector2(202, 44)
		toggle.focus_mode = Control.FOCUS_NONE
		toggle.button_pressed = true
		toggle.toggled.connect(func(enabled: bool):
			if layer == portrait:
				portrait.self_modulate.a = 1.0 if enabled else 0.0
			else:
				layer.visible = enabled)
		rows.add_child(toggle)

func initial() -> void:
	visit("INITIAL")

func visit(next: String) -> void:
	if busy:
		return
	current = next
	animated = true
	var delay: float = effects.show_page(current, 0.0 if muted else 1.0, false, effects.lectern.COVERS[cover_index])
	if delay > 0:
		busy = true
		clear_options()
		await get_tree().create_timer(delay).timeout
		busy = false
	show_page(current + ".description")
	if not OPTIONS.has(current):
		add_option("继续", "", initial)
		return
	for option in OPTIONS[current]:
		var key: String = prefix + "pages." + current + ".options." + option
		var details: String = entries[key + ".description"]
		add_option(entries[key + ".title"], details.format(DAMAGE), visit.bind(OPTIONS[current][option]))

func key_hint() -> String:
	return "L  图层    C  换封面    1 / 2  选择    R  重来    "

func event_key(keycode: Key) -> void:
	if keycode == KEY_C:
		cover_index = (cover_index + 1) % effects.lectern.COVERS.size()
		effects.lectern.select_cover(effects.lectern.COVERS[cover_index])
	elif keycode == KEY_L:
		layers.visible = not layers.visible
	elif keycode == KEY_R:
		initial()
	elif keycode == KEY_1 or keycode == KEY_2:
		var options: Dictionary = OPTIONS.get(current, {"PROCEED": "INITIAL"})
		var index := 0 if keycode == KEY_1 else 1
		if index < options.size():
			visit(options.values()[index])

func refresh() -> void:
	super.refresh()
	if muted or not animated:
		effects.get_node("Page").stop()
		effects.get_node("Seal").stop()
