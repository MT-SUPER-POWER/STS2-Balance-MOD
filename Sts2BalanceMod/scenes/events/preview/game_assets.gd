@tool
extends RefCounted

# Mount the locally installed game only in the standalone preview process.
# Keep script substitutes alive while preview scenes are being instantiated.
var stand_ins: Array[Script] = []
var regular: Font
var bold: Font
var option_scene: PackedScene

static func find_game_pack() -> String:
	var path := OS.get_environment("STS2_GAME_PCK")
	if FileAccess.file_exists(path):
		return path
	# Use the active local MSBuild path, ignoring commented-out examples.
	var props := XMLParser.new()
	if FileAccess.file_exists("res://Directory.Build.props") and props.open("res://Directory.Build.props") == OK:
		while props.read() == OK:
			if props.get_node_type() == XMLParser.NODE_ELEMENT and props.get_node_name() == "Sts2Path":
				if props.read() == OK and props.get_node_type() == XMLParser.NODE_TEXT:
					path = props.get_node_data().strip_edges().path_join("SlayTheSpire2.pck")
					if FileAccess.file_exists(path):
						return path
	return ""

func mount(pack: String, extra_scripts: Array) -> bool:
	if Engine.is_editor_hint() or not ProjectSettings.load_resource_pack(pack, false):
		push_error("无法加载 SlayTheSpire2.pck")
		return false
	# Stock MegaDot behaviours require a live run. Bind inert Control scripts
	# in this preview process only, keeping the original PackedScene nodes.
	for path in [
		"res://src/Core/Nodes/Events/NEventOptionButton.cs",
		"res://src/Core/Nodes/CommonUi/NMultiplayerVoteContainer.cs",
		"res://addons/mega_text/MegaLabel.cs",
		"res://addons/mega_text/MegaRichTextLabel.cs",
	] + extra_scripts:
		var placeholder := GDScript.new()
		placeholder.source_code = "extends Control"
		placeholder.reload()
		placeholder.take_over_path(path)
		stand_ins.append(placeholder)

	regular = load("res://fonts/zhs/SourceHanSerifSC-Medium.otf")
	bold = load("res://fonts/zhs/SourceHanSerifSC-Bold.otf")
	option_scene = load("res://scenes/events/event_option_button.tscn")
	return regular != null and bold != null and option_scene != null

static func format_text(text: String) -> String:
	const COLORS := {"gold": "#efc851", "blue": "#87ceeb", "green": "#7fff00", "red": "#ff786f", "purple": "#d49aff"}
	for color in COLORS:
		var value: String = COLORS[color]
		text = text.replace("[" + color + "]", "[color=" + value + "]").replace("[/" + color + "]", "[/color]")
	text = text.replace("[jitter]", "[shake rate=12 level=4]").replace("[/jitter]", "[/shake]")
	return text.replace("[sine]", "[wave amp=14 freq=2]").replace("[/sine]", "[/wave]")

func make_option(text: String, action: Callable) -> Control:
	var option: Control = option_scene.instantiate()
	var label: RichTextLabel = option.get_node("%Text")
	label.add_theme_font_override("normal_font", regular)
	label.add_theme_font_override("bold_font", bold)
	label.text = text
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
	return option
