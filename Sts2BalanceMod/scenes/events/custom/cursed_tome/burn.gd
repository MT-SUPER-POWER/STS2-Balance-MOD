extends Node2D

@export var glow: Texture2D
var progress := 0.0

func _ready() -> void:
	hide()

func update_fire(value: float) -> void:
	progress = value
	visible = value > 0.08 and value < 1.24
	if visible:
		queue_redraw()

func _draw() -> void:
	var heat := smoothstep(0.10, 0.30, progress) * (1.0 - smoothstep(0.71, 0.96, progress))
	var y := 130.0 - 256.0 * smoothstep(0.15, 0.87, progress)
	draw_texture_rect(glow, Rect2(-236, y-120, 472, 240), false, Color(1.0, 0.24, 0.018, heat*0.40))
	for i in 116:
		var phase := float(i) * 2.39996
		var x := 97.0 * sin(phase)
		var birth := 0.17 + 0.56 * fmod(i * 0.437, 1.0)
		var age := (progress - birth) / (0.29 + 0.20 * absf(cos(phase)))
		if age <= 0.0 or age >= 1.0:
			continue
		var start := 118.0 - (birth - 0.17) * 437.0
		var pos := Vector2(x + age*44.0*sin(phase+age*6.0), start - age * (134.0 + 83.0 * sin(phase*5.0)))
		var alpha := sin(PI * age)
		var size := 2.0 + absf(cos(phase))*3.0
		var axis := Vector2.from_angle(phase + age * 7.0) * size
		var side := axis.orthogonal() * 0.51
		var cinder := Color("ffbd55").lerp(Color("811123"), age)
		draw_texture_rect(glow, Rect2(pos-Vector2.ONE*14, Vector2.ONE*28), false,
			Color(1, 0.26, 0.015, alpha * (1.0-age)))
		cinder.a = alpha
		draw_colored_polygon(PackedVector2Array([pos-axis, pos+side, pos+axis, pos-side]), cinder)
