@tool
extends "res://Sts2BalanceMod/scenes/events/preview/minigame_event.gd"

const Wheel := preload("res://Sts2BalanceMod/scenes/events/custom/wheel_of_change/minigame.tscn")
const RESULTS := ["GOLD", "RELIC", "HEAL", "CURSE", "REMOVE", "DAMAGE"]

func initial() -> void:
	show_page("INITIAL.description")
	add_option(entries[prefix + "pages.INITIAL.options.PLAY.title"], "", spin)

func spin() -> void:
	if busy:
		return
	var wheel := Wheel.instantiate()
	var sector := randi_range(0, RESULTS.size() - 1)
	wheel.configure(sector, 0.0 if muted else 0.4)
	await play(wheel)
	var result: String = RESULTS[sector]
	show_page(result + ".description")
	var key := prefix + "pages.RESULT.options.PRIZE_" + result
	var detail: String = entries[key + ".description"]
	add_option(entries[key + ".title"], detail.format({"GoldAmount": 100, "HpLoss": 12}), finish.bind(result))

func finish(result: String) -> void:
	show_page("DAMAGE_RESULT.description" if result == "DAMAGE" else "LEAVE.description")
	add_option("继续", "", initial)

func refresh() -> void:
	super.refresh()
	if active_game:
		active_game.get_node("Sound").volume_linear = 0.0 if muted else 0.4
