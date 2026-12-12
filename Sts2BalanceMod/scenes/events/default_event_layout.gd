@tool
extends Control

# Editor and F6 counterpart of the game's default_event_layout.tscn.
# In a run, NEventLayout owns the controls and only mounts the custom VFX.
const GameAssets := preload("res://Sts2BalanceMod/scenes/events/preview/game_assets.gd")
@export var event_id := ""
var assets := GameAssets.new()
var entries: Dictionary
var prefix: String
@onready var layout: Control = $DefaultEventLayout
@onready var portrait: TextureRect = %Portrait
@onready var effects := portrait.get_child(0) as Node2D if portrait.get_child_count() else null
var zoom_to_fill := false
var animated := true
var muted := false
var busy := false

func _ready() -> void:
	if event_id.is_empty():
		return
	prefix = "STS2_BALANCE_MOD_EVENT_" + event_id + "."
	entries = JSON.parse_string(FileAccess.get_file_as_string("res://Sts2BalanceMod/localization/zhs/events.json"))
	%Title.text = entries[prefix + "title"]
	%EventDescription.text = format_text(entries[prefix + "pages.INITIAL.description"])
	if Engine.is_editor_hint():
		return
	RenderingServer.set_default_clear_color(Color("08070d"))
	portrait.resized.connect(frame_art)
	var pack := GameAssets.find_game_pack()
	if FileAccess.file_exists(pack):
		open_preview(pack)
	else:
		var picker := FileDialog.new()
		picker.access = FileDialog.ACCESS_FILESYSTEM
		picker.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		picker.use_native_dialog = true
		picker.add_filter("SlayTheSpire2.pck", "选择游戏目录里的 SlayTheSpire2.pck")
		picker.file_selected.connect(open_preview)
		add_child(picker)
		picker.popup_centered_ratio()

func frame_art() -> void:
	# Optional zoom affects the picture and its child effects together.
	if not zoom_to_fill or portrait.size.x <= 0.0 or portrait.size.y <= 0.0:
		portrait.scale = Vector2.ONE
		return
	var ratio := portrait.size / portrait.texture.get_size()
	portrait.pivot_offset = portrait.size * 0.5
	portrait.scale = Vector2.ONE * maxf(ratio.x, ratio.y) / minf(ratio.x, ratio.y)

func open_preview(pack: String) -> void:
	if not assets.mount(pack, extra_scripts()):
		return
	%Title.add_theme_font_override("font", assets.bold)
	%EventDescription.add_theme_font_override("normal_font", assets.regular)
	setup_event()
	initial()

# Event-specific hooks for derived preview scenes.
func extra_scripts() -> Array:
	return []

func setup_event() -> void:
	pass

func initial() -> void:
	show_page("INITIAL.description")

func event_key(_keycode: Key) -> void:
	pass

func key_hint() -> String:
	return ""

func format_text(text: String) -> String:
	const COLORS := {"gold": "#efc851", "blue": "#87ceeb", "green": "#7fff00", "red": "#ff786f", "purple": "#d49aff"}
	for color in COLORS:
		var value: String = COLORS[color]
		text = text.replace("[" + color + "]", "[color=" + value + "]").replace("[/" + color + "]", "[/color]")
	text = text.replace("[jitter]", "[shake rate=12 level=4]").replace("[/jitter]", "[/shake]")
	return text.replace("[sine]", "[wave amp=14 freq=2]").replace("[/sine]", "[/wave]")

func show_page(key: String) -> void:
	layout.get_node("%EventDescription").text = format_text(entries[prefix + "pages." + key])
	clear_options()
	refresh()

func clear_options() -> void:
	for option in %OptionsContainer.get_children():
		option.queue_free()

func add_option(title: String, description: String, action: Callable) -> void:
	var option: Control = assets.option_scene.instantiate()
	var label: RichTextLabel = option.get_node("%Text")
	label.add_theme_font_override("normal_font", assets.regular)
	label.add_theme_font_override("bold_font", assets.bold)
	label.text = format_text("[gold][b]" + title + "[/b][/gold]\n" + description)
	for child in option.get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	option.mouse_filter = Control.MOUSE_FILTER_STOP
	option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var outline: Control = option.get_node("Outline")
	var material: ShaderMaterial = option.get_node("Image").material
	option.mouse_entered.connect(func():
		outline.modulate = Color("78fffec0")
		option.scale = Vector2.ONE * 1.01
		material.set_shader_parameter("v", 1.2))
	option.mouse_exited.connect(func():
		outline.modulate.a = 0.0
		option.scale = Vector2.ONE
		material.set_shader_parameter("v", 0.9))
	option.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			action.call_deferred())
	%OptionsContainer.add_child(option)

func _unhandled_key_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or not event.is_pressed() or event.is_echo():
		return
	if event.keycode == KEY_ESCAPE:
		get_tree().quit()
		return
	if not assets.option_scene or (busy and event.keycode != KEY_M):
		return
	match event.keycode:
		KEY_SPACE:
			animated = not animated
		KEY_F:
			zoom_to_fill = not zoom_to_fill
			frame_art()
		KEY_M:
			muted = not muted
		KEY_TAB:
			$DefaultEventLayout/VBoxContainer.visible = not $DefaultEventLayout/VBoxContainer.visible
		_:
			event_key(event.keycode)
	refresh()

func refresh() -> void:
	if effects:
		effects.visible = animated
	get_window().title = "%s · %s   |   F  切换取景    空格  对比    %sTab  界面    M  %s    Esc  关闭" % [
		%Title.text, "铺满" if zoom_to_fill else "全图", key_hint(), "开启声音" if muted else "静音"
	]
