extends RefCounted

const SCRIPTS := [
	"res://src/Core/Nodes/Cards/NCard.cs",
	"res://src/Core/Nodes/Cards/NCardHighlight.cs",
]

# Fixed examples with plain descriptions, independent of the actual reward RNG.
const FRAMES := {"ironclad":"red", "silent":"green", "defect":"blue", "necrobinder":"pink", "regent":"orange", "colorless":"colorless"}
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


static func display_card(card: Control, data: Array, text: Dictionary, regular: Font, bold: Font, format_text: Callable, portrait: Texture2D = null) -> void:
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
	card.get_node("%Portrait").texture = portrait if portrait else load("res://images/atlases/card_atlas.sprites/%s/%s.tres" % [pool, id])
	card.get_node("%EnergyIcon").texture = load("res://images/packed/common_ui/card/energy_%s.png" % pool)
	card.get_node("%EnergyLabel").text = str(data[2])
	card.get_node("%EnergyLabel").add_theme_color_override("font_color", Color("fff6e2"))
	card.get_node("%TitleLabel").add_theme_font_override("font", bold)
	card.get_node("%TitleLabel").text = text[id.to_upper() + ".title"]
	card.get_node("%TypeLabel").add_theme_font_override("font", regular)
	card.get_node("%TypeLabel").text = "能力" if type == "power" else "技能"
	var description: RichTextLabel = card.get_node("%DescriptionLabel")
	description.add_theme_font_override("normal_font", regular)
	description.text = "[center]" + format_text.call(text[id.to_upper() + ".description"]) + "[/center]"
