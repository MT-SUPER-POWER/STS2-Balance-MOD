@tool
extends "res://Sts2BalanceMod/scenes/events/default_event_layout.gd"

var choosing := false

func setup_event() -> void:
	effects.water.play()

func initial() -> void:
	choosing = true
	effects.reset()
	show_page("INITIAL.description")
	for option in ["DRINK", "LEAVE"]:
		var key: String = prefix + "pages.INITIAL.options." + option
		add_option(entries[key + ".title"], entries[key + ".description"], choose.bind(option))

func choose(option: String) -> void:
	if not choosing:
		return
	choosing = false
	if option == "DRINK":
		animated = true
		effects.purify()
	show_page(option + ".description")
	add_option("继续", "", initial)

func key_hint() -> String:
	return "1  喝水    2  离开    R  重来    "

func event_key(keycode: Key) -> void:
	match keycode:
		KEY_1: choose("DRINK")
		KEY_2: choose("LEAVE")
		KEY_R: initial()

func refresh() -> void:
	super.refresh()
	effects.water.stream_paused = muted or not animated
