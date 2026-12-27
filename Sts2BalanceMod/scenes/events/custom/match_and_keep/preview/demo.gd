@tool
extends "res://Sts2BalanceMod/scenes/events/preview/minigame_event.gd"

const Board := preload("res://Sts2BalanceMod/scenes/events/custom/match_and_keep/minigame.tscn")
const Samples := preload("res://Sts2BalanceMod/scenes/events/preview/sample_cards.gd")
const ATTEMPTS := 5
var ids := PackedInt32Array([0, 1, 2, 3, 4, 5, 1, 3, 5, 2, 0, 4])
var template: PackedScene
var text: Dictionary
var deal: AudioStreamPlayer

func extra_scripts() -> Array:
	return Samples.SCRIPTS

func setup_event() -> void:
	var rules_key := prefix + "pages.RULES.description"
	entries[rules_key] = entries[rules_key].format({"Attempts": ATTEMPTS})
	deal = AudioStreamPlayer.new()
	deal.stream = load("res://debug_audio/card_deal.mp3")
	deal.max_polyphony = 2
	add_child(deal)
	template = load("res://scenes/cards/card.tscn")
	text = JSON.parse_string(FileAccess.get_file_as_string("res://localization/zhs/cards.json"))

func initial() -> void:
	show_page("INITIAL.description")
	add_option(entries[prefix + "pages.INITIAL.options.CONTINUE.title"], "", rules)

func rules() -> void:
	show_page("RULES.description")
	add_option(entries[prefix + "pages.RULES.options.PLAY.title"], "", start_game)

func start_game() -> void:
	if busy:
		return
	var labels := PackedStringArray()
	for count in ATTEMPTS + 1:
		labels.append(entries[prefix + "minigame.attempts"].format({"Count": count}))
	var board := Board.instantiate()
	board.configure(ids, labels, make_face)
	board.flip_sound.connect(play_deal)
	board.get_node("Attempts").add_theme_font_override("font", assets.bold)
	await play(board)
	show_page("COMPLETE.description")
	add_option(entries[prefix + "pages.COMPLETE.options.LEAVE.title"], "", initial)

func make_face(index: int) -> Control:
	var card: Control = template.instantiate()
	Samples.display_card(card, Samples.EXAMPLES[ids[index]], text, assets.regular, assets.bold, format_text)
	return card

func play_deal(face_up: bool) -> void:
	if not muted:
		deal.volume_linear = 0.25 if face_up else 0.16
		deal.play()
