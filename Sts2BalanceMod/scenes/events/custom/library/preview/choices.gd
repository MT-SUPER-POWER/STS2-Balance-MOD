extends ColorRect

# Preview only. Load the game's grid and cards from the mounted PCK. Stand-ins
# below let the scenes render without requiring a player, combat or save file.
signal selected

const SampleCards := preload("res://Sts2BalanceMod/scenes/events/preview/sample_cards.gd")
const SCRIPTS := [
	"res://src/Core/Nodes/Screens/CardSelection/NSimpleCardSelectScreen.cs",
	"res://src/Core/Nodes/Cards/NCardGrid.cs",
	"res://src/Core/Nodes/Cards/NCard.cs",
	"res://src/Core/Nodes/Cards/NCardHighlight.cs",
	"res://src/Core/Nodes/GodotExtensions/NScrollbar.cs",
	"res://src/Core/Nodes/CommonUi/NScrollbarTrain.cs",
	"res://src/Core/Nodes/CommonUi/NConfirmButton.cs",
	"res://src/Core/Nodes/CommonUi/NHotkeyIcon.cs",
	"res://src/Core/Nodes/Combat/NPeekButton.cs",
	"res://src/Core/Nodes/GodotExtensions/NClickableControl.cs",
	"res://src/Core/Nodes/Combat/NCombatPilesContainer.cs",
	"res://src/Core/Nodes/Combat/NDrawPileButton.cs",
	"res://src/Core/Nodes/Combat/NDiscardPileButton.cs",
	"res://src/Core/Nodes/Combat/NExhaustPileButton.cs",
]

var scroll := ScrollContainer.new()
var grid := GridContainer.new()
var animation: Tween

func prepare(regular: Font, bold: Font, prompt: String) -> void:
	hide()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = Color(0, 0, 0, 0.85)
	var screen := load("res://scenes/screens/card_selection/simple_card_select_screen.tscn").instantiate() as Control
	add_child(screen)
	for node in ["Confirm", "PeekButton", "CombatPiles", "CardGrid/Scrollbar"]:
		screen.get_node(node).hide()
	var label: RichTextLabel = screen.get_node("%BottomLabel")
	label.add_theme_font_override("normal_font", regular)
	label.text = prompt
	screen.get_node("CardGrid/ScrollContainer").add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var padding := MarginContainer.new()
	padding.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	padding.add_theme_constant_override("margin_top", 80)
	padding.add_theme_constant_override("margin_bottom", 100)
	scroll.add_child(padding)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	padding.add_child(grid)
	grid.add_theme_constant_override("h_separation", 40)
	grid.add_theme_constant_override("v_separation", 40)
	scroll.resized.connect(reflow)
	reflow()
	var template := load("res://scenes/cards/card.tscn") as PackedScene
	var text: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://localization/zhs/cards.json"))
	for example in SampleCards.EXAMPLES:
		var slot := Control.new()
		slot.custom_minimum_size = Vector2(240, 338)
		slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		grid.add_child(slot)
		var card := template.instantiate() as Control
		slot.add_child(card)
		card.position = slot.custom_minimum_size * 0.5
		card.scale = Vector2.ONE * 0.8
		for child in card.find_children("*", "Control", true, false):
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
		SampleCards.display_card(card, example, text, regular, bold, get_parent().format_text)
		slot.mouse_entered.connect(func(): card.scale = Vector2.ONE * 0.85)
		slot.mouse_exited.connect(func(): card.scale = Vector2.ONE * 0.8)
		slot.gui_input.connect(choose)

func reflow() -> void:
	grid.columns = maxi(1, int((scroll.size.x + 18.0) / 280.0))

func reveal() -> void:
	show()
	scroll.scroll_vertical = 0
	animation = create_tween().set_parallel()
	animation.tween_property(self, "color:a", 0.85, 0.5).from(0.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for slot in grid.get_children():
		var card := slot.get_child(0)
		var delay := 0.2 * slot.get_index() / grid.get_child_count()
		animation.tween_property(card, "position:y", 169.0, 0.4).from(209.0).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		animation.tween_property(card, "modulate:a", 1.0, 0.4).from(0.0).set_delay(delay).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

func choose(event: InputEvent) -> void:
	if visible and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		animation.kill()
		hide()
		selected.emit()
