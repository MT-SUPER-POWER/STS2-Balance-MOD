extends Node2D

@onready var water: AudioStreamPlayer = $FountainAmbience
@onready var cleanse: ColorRect = $Illustration/Cleanse
@onready var sparks: GPUParticles2D = $Illustration/Purification
var blessing: Tween

func _ready() -> void:
	(water.stream as AudioStreamOggVorbis).loop = true

func reset() -> void:
	if blessing:
		blessing.kill()
	cleanse.hide()
	sparks.emitting = false
	sparks.hide()

func purify() -> void:
	reset()
	cleanse.show()
	cleanse.set_instance_shader_parameter("progress", 0.0)
	blessing = create_tween()
	blessing.tween_method(func(t: float): cleanse.set_instance_shader_parameter("progress", t), 0.0, 1.0, 2.85)
	blessing.parallel().tween_callback(_release_light).set_delay(0.52)
	blessing.tween_callback(cleanse.hide)

func _release_light() -> void:
	sparks.show()
	sparks.restart()
