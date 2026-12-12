extends ColorRect

# F6 only. The game still delegates selection and removal to CardSelectCmd and CardPileCmd.
signal removed
const Samples := preload("res://Sts2BalanceMod/scenes/events/preview/sample_cards.gd")
const SCRIPTS := [
	"res://src/Core/Nodes/Screens/CardSelection/NDeckCardSelectScreen.cs",
	"res://src/Core/Nodes/Cards/NCardGrid.cs",
	"res://src/Core/Nodes/GodotExtensions/NScrollbar.cs",
	"res://src/Core/Nodes/CommonUi/NScrollbarTrain.cs",
	"res://src/Core/Nodes/CommonUi/NBackButton.cs",
	"res://src/Core/Nodes/CommonUi/NConfirmButton.cs",
	"res://src/Core/Nodes/CommonUi/NHotkeyIcon.cs",
	"res://src/Core/Nodes/Combat/NPeekButton.cs",
	"res://src/Core/Nodes/GodotExtensions/NClickableControl.cs",
]
var grid := GridContainer.new()
var sound := AudioStreamPlayer.new()
var chosen := false

func prepare(regular: Font, bold: Font) -> void:
	hide()
	color = Color(0.008,0.02,0.049,0.82)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var screen := load("res://scenes/screens/card_selection/deck_card_select_screen.tscn").instantiate() as Control
	add_child(screen)
	for path in ["CardGrid/Scrollbar", "Close", "Confirm", "PeekButton", "PreviewContainer"]:
		screen.get_node(path).hide()
	var label: RichTextLabel = screen.get_node("%BottomLabel")
	label.add_theme_font_override("normal_font", regular)
	var ui: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://localization/zhs/gameplay_ui.json"))
	label.text = ui["COMBAT_REWARD_CARD_REMOVAL"]
	var center := CenterContainer.new()
	screen.get_node("CardGrid/ScrollContainer").add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_bottom = -105
	center.add_child(grid)
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 42)
	grid.add_theme_constant_override("v_separation", 38)
	var template := load("res://scenes/cards/card.tscn") as PackedScene
	var strings: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://localization/zhs/cards.json"))
	for i in 10:
		var slot := Control.new()
		slot.custom_minimum_size = Vector2(230,326)
		slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		grid.add_child(slot)
		var card := template.instantiate() as Control
		slot.add_child(card)
		card.position = slot.custom_minimum_size * 0.5
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for part in card.find_children("*", "Control", true, false):
			part.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Samples.display_card(card, Samples.EXAMPLES[i], strings, regular, bold, get_parent().format_text)
		slot.mouse_entered.connect(func():
			if not chosen: card.scale = Vector2.ONE * 0.82)
		slot.mouse_exited.connect(func():
			if not chosen: card.scale = Vector2.ONE * 0.76)
		slot.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
				_pick(card))
	sound.stream = load("res://debug_audio/card_exhaust.mp3")
	sound.volume_db = -8.0
	add_child(sound)

func open() -> void:
	chosen = false
	for slot in grid.get_children():
		var card := slot.get_child(0) as Control
		card.modulate = Color.WHITE
		card.scale = Vector2.ONE * 0.76
	show()
	create_tween().tween_property(self,"modulate:a",1.0,0.20).from(0.0)

func _pick(card: Control) -> void:
	if chosen:
		return
	chosen = true
	if not get_parent().muted:
		sound.play()
	var tween := create_tween()
	tween.tween_property(card,"modulate",Color(0.30,0.94,1.65),0.14)
	tween.tween_property(card,"scale",Vector2.ONE * 0.16,0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(card,"modulate:a",0.0,0.24)
	tween.tween_property(self,"modulate:a",0.0,0.18)
	await tween.finished
	hide()
	removed.emit()
