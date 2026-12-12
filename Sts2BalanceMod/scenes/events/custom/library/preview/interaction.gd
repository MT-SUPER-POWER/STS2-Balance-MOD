@tool
extends "res://Sts2BalanceMod/scenes/events/default_event_layout.gd"

const Choices := preload("res://Sts2BalanceMod/scenes/events/custom/library/preview/choices.gd")
const MAX_HP := 80

var choices: Choices
var story := 0

func extra_scripts() -> Array:
	return Choices.SCRIPTS

func setup_event() -> void:
	choices = Choices.new()
	add_child(choices)
	choices.prepare(assets.regular, assets.bold, format_text(entries[prefix + "pages.READ.selectionScreenPrompt"]))

func initial() -> void:
	effects.sleeping = false
	show_page("INITIAL.description")
	for option_id: String in ["READ", "SLEEP"]:
		var key := prefix + "pages.INITIAL.options." + option_id
		var detail: String = entries[key + ".description"]
		detail = detail.format({"CardChoiceCount": 20, "Heal": floori(MAX_HP * 0.33)})
		add_option(entries[key + ".title"], detail, read if option_id == "READ" else sleep)

func read() -> void:
	if busy:
		return
	busy = true
	animated = true
	refresh()
	clear_options()
	var delay: float = effects.read_book(0.0 if muted else 1.0)
	await get_tree().create_timer(delay).timeout
	choices.reveal()
	await choices.selected
	busy = false
	story = story % 3 + 1
	show_page("READ.description_%d" % story)
	add_option("继续", "", initial)

func sleep() -> void:
	if busy:
		return
	animated = true
	effects.fall_asleep()
	show_page("SLEEP.description")
	add_option("继续", "", initial)

func key_hint() -> String:
	return "R  阅读    S  睡觉    "

func event_key(keycode: Key) -> void:
	match keycode:
		KEY_R:
			read()
		KEY_S:
			sleep()

func refresh() -> void:
	super.refresh()
	if muted or not animated:
		effects.get_node("PageTurn").stop()
