extends ColorRect

# Standalone only. The live event uses the actual deck and CardSelectCmd.
signal transformed
const Samples := preload("res://Sts2BalanceMod/scenes/events/preview/sample_cards.gd")
const SCRIPTS := [
	"res://src/Core/Nodes/Screens/CardSelection/NDeckTransformSelectScreen.cs",
	"res://src/Core/Nodes/Cards/NCardGrid.cs",
	"res://src/Core/Nodes/Cards/NTransformPreview.cs",
	"res://src/Core/Nodes/Screens/InspectScreens/NUpgradePreviewTickbox.cs",
	"res://src/Core/Nodes/GodotExtensions/NScrollbar.cs",
	"res://src/Core/Nodes/CommonUi/NScrollbarTrain.cs",
	"res://src/Core/Nodes/CommonUi/NBackButton.cs",
	"res://src/Core/Nodes/CommonUi/NConfirmButton.cs",
	"res://src/Core/Nodes/CommonUi/NHotkeyIcon.cs",
	"res://src/Core/Nodes/Combat/NPeekButton.cs",
	"res://src/Core/Nodes/GodotExtensions/NClickableControl.cs",
]
var template: PackedScene
var strings: Dictionary
var prompt: String
var label: RichTextLabel
var grid := GridContainer.new()
var selected: Array[Control] = []
var changing := false
var regular: Font
var bold: Font

func prepare(normal_font: Font, bold_font: Font, message: String) -> void:
	hide()
	regular = normal_font
	bold = bold_font
	prompt = message
	template = load("res://scenes/cards/card.tscn")
	strings = JSON.parse_string(FileAccess.get_file_as_string("res://localization/zhs/cards.json"))
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = Color(0.01,0.005,0.03,0.88)
	var screen := load("res://scenes/screens/card_selection/deck_transform_select_screen.tscn").instantiate() as Control
	add_child(screen)
	for node in ["CardGrid/Scrollbar","Close","Confirm","PeekButton","ViewUpgrades","PreviewContainer"]:
		screen.get_node(node).hide()
	label = screen.get_node("%BottomLabel")
	label.add_theme_font_override("normal_font",regular)
	var center := CenterContainer.new()
	screen.get_node("CardGrid/ScrollContainer").add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_bottom = -108
	center.add_child(grid)
	grid.columns = 5
	grid.add_theme_constant_override("h_separation",44)
	grid.add_theme_constant_override("v_separation",44)
	for i in 10:
		var slot := Control.new()
		slot.custom_minimum_size = Vector2(230,326)
		slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		grid.add_child(slot)
		var card := template.instantiate() as Control
		slot.add_child(card)
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.position = slot.custom_minimum_size * 0.5
		card.scale = Vector2.ONE * 0.76
		for part in card.find_children("*", "Control", true, false):
			part.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.mouse_entered.connect(func(): card.scale = Vector2.ONE * 0.82)
		slot.mouse_exited.connect(func(): card.scale = Vector2.ONE * 0.76)
		slot.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
				pick(card))

func _display(card: Control, i: int) -> void:
	Samples.display_card(card,Samples.EXAMPLES[i],strings,regular,bold,get_parent().format_text)

func reveal() -> void:
	changing = false
	selected.clear()
	for slot in grid.get_children():
		var card := slot.get_child(0) as Control
		_display(card,slot.get_index())
		card.modulate = Color.WHITE
		card.scale = Vector2.ONE * 0.76
	label.text = prompt + "   0 / 2"
	show()
	create_tween().tween_property(self,"modulate:a",1.0,0.23).from(0.0)

func pick(card: Control) -> void:
	if changing or not visible:
		return
	if selected.has(card):
		selected.erase(card)
		card.modulate = Color.WHITE
	else:
		selected.append(card)
		card.modulate = Color("75ebff")
	label.text = prompt + "   %d / 2" % selected.size()
	if selected.size() != 2:
		return
	changing = true
	var turn := create_tween().set_parallel()
	for chosen in selected:
		turn.tween_property(chosen,"scale:x",0.0,0.21).set_delay(0.16)
	await turn.finished
	for i in selected.size():
		_display(selected[i],10 + i)
		selected[i].modulate = Color.WHITE
		create_tween().tween_property(selected[i],"scale:x",0.76,0.24)
	await get_tree().create_timer(0.87).timeout
	hide()
	transformed.emit()

func jax() -> Control:
	var card := template.instantiate() as Control
	var text: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://Sts2BalanceMod/localization/zhs/cards.json"))
	var key := "STS2_BALANCEMOD_JAX.description"
	text[key] = text[key].replace("{HpLoss:diff()}","3").replace("{StrengthPower:diff()}","2")
	Samples.display_card(card, ["colorless","sts2_balancemod_jax",0,"skill","event"], text,
		regular, bold, get_parent().format_text, load("res://Sts2BalanceMod/images/card_portraits/Jax.png"))
	return card
