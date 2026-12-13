extends "res://Sts2BalanceMod/scenes/events/minigame_background.gd"

@onready var wharf := $Illustration/Wharf
@onready var colony := $Illustration/Colony

# The standalone preview mounts the game pack after the scene enters the tree.
func prepare() -> void:
	wharf.prepare()
	colony.prepare()

func bind_game(game: Control) -> void:
	super.bind_game(game)
	_focus_board(true)

func _restore() -> void:
	super._restore()
	_focus_board(false)

func _focus_board(playing: bool) -> void:
	wharf.set_effects(wharf.animated, playing)
	colony.playing = playing
	colony.modulate = Color("8799b9") if playing else Color.WHITE

func bite() -> void:
	colony.snap()

func reveal_pearl() -> void:
	colony.treasure = true

func finish(taken: bool) -> void:
	colony.taken = taken
	colony.treasure = false
