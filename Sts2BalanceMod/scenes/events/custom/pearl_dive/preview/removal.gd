extends ColorRect

# A small, disposable hand for trying the black pearl without a live run.
signal chosen(title: String)
signal finished
const Samples := preload("res://Sts2BalanceMod/scenes/events/preview/sample_cards.gd")
const CARDS := [
	["ironclad", "strike_ironclad", 1, "attack", "common"],
	["ironclad", "defend_ironclad", 1, "skill", "common"],
	["ironclad", "bash", 2, "attack", "common"],
	["ironclad", "shrug_it_off", 1, "skill", "common"],
	["ironclad", "barricade", 3, "power", "rare"],
]
var assets: RefCounted
var selected := -1
var cards: Array[Control] = []
var confirm: Control
var done := false

func _init(ui: RefCounted) -> void:
	assets = ui
	name = "RemoveOne"
	color = Color("040820dd")
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)

func _ready() -> void:
	var center := Control.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_CENTER)
	var prompt := Label.new()
	center.add_child(prompt)
	prompt.text = "选择一张牌移除"
	prompt.position = Vector2(-480,-388)
	prompt.size = Vector2(960,82)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 44)
	prompt.add_theme_font_override("font", assets.bold)
	prompt.add_theme_color_override("font_color", Color("ffda73"))
	var template := load("res://scenes/cards/card.tscn") as PackedScene
	var strings: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://localization/zhs/cards.json"))
	for i in CARDS.size():
		var data: Array = CARDS[i]
		var key: String = data[1].to_upper() + ".description"
		strings[key] = strings[key].replace("{Damage:diff()}", "6" if i == 0 else "8").replace("{Block:diff()}", "5" if i == 1 else "8").replace("{VulnerablePower:diff()}", "2").replace("{Cards:diff()}", "1")
		var slot := Control.new()
		center.add_child(slot)
		slot.name = "Choice%d" % i
		slot.position = Vector2((i-2)*326 - 147, -220)
		slot.size = Vector2(294,416)
		slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var card := template.instantiate() as Control
		slot.add_child(card)
		cards.append(card)
		card.position = slot.size / 2
		card.scale = Vector2.ONE * 0.94
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for child in card.find_children("*", "Control", true, false):
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Samples.display_card(card, data, strings, assets.regular, assets.bold, assets.format_text)
		if data[3] == "attack":
			card.get_node("%TypeLabel").text = "攻击"
		slot.mouse_entered.connect(func():
			if not done: card.scale = Vector2.ONE * 1.01)
		slot.mouse_exited.connect(func():
			if not done: card.scale = Vector2.ONE * 0.94)
		slot.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
				pick(i))
	confirm = assets.make_option("", _commit)
	center.add_child(confirm)
	confirm.position = Vector2(-400, 295)
	confirm.get_node("%Text").horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	confirm.hide()

func pick(i: int) -> void:
	if done:
		return
	selected = -1 if selected == i else i
	for j in cards.size():
		cards[j].position.y = 178 if selected == j else 208
		cards[j].modulate = Color.WHITE if selected in [-1, j] else Color("9ca8be")
	confirm.visible = selected >= 0
	if selected >= 0:
		confirm.get_node("%Text").text = "[b][color=#ffdc69]移除「%s」[/color][/b]" % cards[selected].get_node("%TitleLabel").text

func _commit() -> void:
	if done or selected < 0 or not is_visible_in_tree():
		return
	done = true
	confirm.hide()
	var card := cards[selected]
	chosen.emit(card.get_node("%TitleLabel").text)
	var effect := create_tween().set_parallel()
	effect.tween_property(card, "position:y", 14.0, 0.45)
	effect.tween_property(card, "modulate:a", 0.0, 0.41)
	await effect.finished
	finished.emit()
