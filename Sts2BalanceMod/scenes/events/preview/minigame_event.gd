@tool
extends "res://Sts2BalanceMod/scenes/events/default_event_layout.gd"

var active_game: Control

func play(game: Control) -> void:
	busy = true
	active_game = game
	clear_options()
	effects.bind_game(game)
	add_child(game)
	await game.finished
	game.queue_free()
	await game.tree_exited
	active_game = null
	busy = false

func _unhandled_key_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or not event.is_pressed() or event.is_echo():
		return
	match event.keycode:
		KEY_V:
			animated = not animated
		KEY_B:
			var ui: Control = active_game if busy else $DefaultEventLayout/VBoxContainer
			ui.visible = not ui.visible
		KEY_R:
			if busy:
				active_game.queue_free()
				active_game = null
				busy = false
			$DefaultEventLayout/VBoxContainer.show()
			initial()
		_:
			super._unhandled_key_input(event)
	refresh()

func key_hint() -> String:
	return "V  光效    B  背景    R  重开    "
