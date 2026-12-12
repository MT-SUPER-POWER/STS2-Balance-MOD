@tool
extends "res://Sts2BalanceMod/scenes/events/event_illustration.gd"

# Both original game portraits are 3440 x 1616. Keep effects in design coordinates.
const DESIGN := Vector2(1828, 860)

func _fit() -> void:
	super._fit()
	if size.x > 0.0 and size.y > 0.0:
		$Stage.scale = size / DESIGN
