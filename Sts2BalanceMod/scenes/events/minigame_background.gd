extends Node2D

# Keep the event's portrait, flame phases and lighting alive across the overlay.
@onready var background: Sprite2D = $Illustration/Background
@onready var layout := get_parent().get_parent() as Control
@onready var options := layout.get_node_or_null("%OptionsContainer") if layout else null
@onready var copy := options.get_parent() as Control if options else null
@onready var right_brazier := get_node_or_null("Illustration/Flames/Brazier2") as ColorRect

func _ready() -> void:
	if right_brazier:
		# Keep the right brazier and the dealer's face clear of the event text.
		right_brazier.modulate.a = 0.12
		var inset := StyleBoxEmpty.new()
		inset.content_margin_left = 224.0
		var body := layout.get_node_or_null("%EventDescription") as RichTextLabel if layout else null
		if body:
			body.add_theme_stylebox_override("normal", inset)

func bind_game(game: Control) -> void:
	if "background" in game:
		game.background = background
	if copy:
		copy.hide()
	if right_brazier:
		right_brazier.modulate.a = 1.0
	background.set_instance_shader_parameter("playing", true)
	game.tree_exiting.connect(_restore, CONNECT_ONE_SHOT)

func _restore() -> void:
	if is_instance_valid(copy):
		copy.show()
	if right_brazier:
		right_brazier.modulate.a = 0.12
	background.set_instance_shader_parameter("playing", false)
	if background.get_instance_shader_parameter("speed") != null:
		for parameter in ["speed", "chase", "landing"]:
			background.set_instance_shader_parameter(parameter, 0.0)
