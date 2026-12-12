extends RefCounted

const Assets := preload("res://Sts2BalanceMod/scenes/events/preview/game_assets.gd")
const Samples := preload("res://Sts2BalanceMod/scenes/events/preview/sample_cards.gd")
var assets := Assets.new()
var ids := PackedInt32Array([0, 1, 2, 3, 4, 5, 1, 3, 5, 2, 0, 4])
var template: PackedScene
var text: Dictionary

func prepare(board: Control) -> void:
	var pack := Assets.find_game_pack()
	if FileAccess.file_exists(pack) and assets.mount(pack, Samples.SCRIPTS):
		template = load("res://scenes/cards/card.tscn")
		text = JSON.parse_string(FileAccess.get_file_as_string("res://localization/zhs/cards.json"))
		board.get_node("Attempts").add_theme_font_override("font", assets.bold)
	board.get_window().title = "对对碰 · 预览    |    五次机会    R  重开    Esc  关闭"
	var labels := PackedStringArray()
	for count in 6:
		labels.append("剩余尝试次数：%d" % count)
	board.configure(ids, labels, make_face)
	board.finished.connect(board.get_tree().reload_current_scene.call_deferred)

func make_face(index: int) -> Control:
	var id := ids[index]
	if not template:
		var label := Label.new()
		label.text = str(id + 1)
		label.add_theme_font_size_override("font_size", 112)
		label.position = Vector2(-34, -78)
		return label
	var card: Control = template.instantiate()
	Samples.display_card(card, Samples.EXAMPLES[id], text, assets.regular, assets.bold, format_text)
	return card

func format_text(value: String) -> String:
	return value.replace("[gold]", "[color=#efc851]").replace("[/gold]", "[/color]")
