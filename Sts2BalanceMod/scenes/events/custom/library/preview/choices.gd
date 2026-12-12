extends ColorRect

# Preview only. Load the game's grid and cards from the mounted PCK. Stand-ins
# below let the scenes render without requiring a player, combat or save file.
signal selected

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

# Fixed examples with plain descriptions, independent of the actual reward RNG.
const FRAMES := {"ironclad":"red", "silent":"green", "defect":"blue", "necrobinder":"pink", "regent":"orange"}
const EXAMPLES := [
	["ironclad", "barricade", 3, "power", "rare"],
	["silent", "calculated_gamble", 0, "skill", "uncommon"],
	["defect", "echo_form", 3, "power", "rare"],
	["regent", "tutor", 1, "skill", "rare"],
	["necrobinder", "underworld", 2, "skill", "uncommon"],
	["defect", "chill", 0, "skill", "uncommon"],
	["necrobinder", "reaper_form", 3, "power", "rare"],
	["ironclad", "infernal_blade", 1, "skill", "uncommon"],
	["silent", "infinite_blades", 1, "power", "uncommon"],
	["regent", "tyranny", 1, "power", "rare"],
	["silent", "nightmare", 3, "skill", "rare"],
	["ironclad", "havoc", 1, "skill", "common"],
	["defect", "double_energy", 1, "skill", "uncommon"],
	["necrobinder", "seance", 1, "skill", "rare"],
	["regent", "hammer_time", 2, "power", "rare"],
	["ironclad", "dark_embrace", 2, "power", "rare"],
	["defect", "creative_ai", 3, "power", "rare"],
	["silent", "bullet_time", 3, "skill", "rare"],
	["defect", "white_noise", 1, "skill", "uncommon"],
	["necrobinder", "eidolon", 2, "skill", "rare"],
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
	for example in EXAMPLES:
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
		display_card(card, example, text, regular, bold)
		slot.mouse_entered.connect(func(): card.scale = Vector2.ONE * 0.85)
		slot.mouse_exited.connect(func(): card.scale = Vector2.ONE * 0.8)
		slot.gui_input.connect(choose)

func reflow() -> void:
	grid.columns = maxi(1, int((scroll.size.x + 18.0) / 280.0))

func display_card(card: Control, data: Array, text: Dictionary, regular: Font, bold: Font) -> void:
	var pool: String = data[0]
	var id: String = data[1]
	var type: String = data[3]
	var banner := load("res://materials/cards/banners/card_banner_%s_mat.tres" % data[4])
	for node in ["AncientBanner", "Enchantment", "StarIcon", "Highlight"]:
		card.get_node("%" + node).hide()
	var frame: TextureRect = card.get_node("%Frame")
	frame.show()
	frame.texture = load("res://images/atlases/ui_atlas.sprites/card/card_frame_%s_s.tres" % type)
	frame.material = load("res://materials/cards/frames/card_frame_%s_mat.tres" % FRAMES[pool])
	var border: TextureRect = card.get_node("%PortraitBorder")
	border.show()
	border.texture = load("res://images/atlases/ui_atlas.sprites/card/card_portrait_border_%s_s.tres" % type)
	border.material = banner
	card.get_node("%TitleBanner").material = banner
	card.get_node("%Portrait").texture = load("res://images/atlases/card_atlas.sprites/%s/%s.tres" % [pool, id])
	card.get_node("%EnergyIcon").texture = load("res://images/packed/common_ui/card/energy_%s.png" % pool)
	card.get_node("%EnergyLabel").text = str(data[2])
	card.get_node("%EnergyLabel").add_theme_color_override("font_color", Color("fff6e2"))
	card.get_node("%TitleLabel").add_theme_font_override("font", bold)
	card.get_node("%TitleLabel").text = text[id.to_upper() + ".title"]
	card.get_node("%TypeLabel").add_theme_font_override("font", regular)
	card.get_node("%TypeLabel").text = "能力" if type == "power" else "技能"
	var description: RichTextLabel = card.get_node("%DescriptionLabel")
	description.add_theme_font_override("normal_font", regular)
	description.text = "[center]" + get_parent().format_text(text[id.to_upper() + ".description"]) + "[/center]"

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
