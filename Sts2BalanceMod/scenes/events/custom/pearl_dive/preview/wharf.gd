@tool
extends Node2D

const HARBOR := "res://images/rooms/underdocks/underdocks_"
@onready var warning: Sprite2D = $"../Warning"
@onready var water: Sprite2D = $"../Background"
var elapsed := 0.0
var animated := true

# The native pack is only available in the preview process. In the editor
# the shader supplies the arch silhouette and the SVG layers stay editable.
func prepare() -> void:
	if ResourceLoader.exists(HARBOR + "01_a.png"):
		water.material.set_shader_parameter("drains", load(HARBOR + "01_a.png"))
		water.material.set_shader_parameter("has_drains", true)
	if ResourceLoader.exists(HARBOR + "05_a.png"):
		$"../Net".texture = load(HARBOR + "05_a.png")

func set_effects(enabled: bool, playing: bool) -> void:
	animated = enabled
	for layer in [$"../SeaMist", $"../ShoreMist"]:
		layer.visible = enabled
		layer.set_instance_shader_parameter("playing", playing)
	for layer in [water, $"../Jetty", $"../Mudflat"]:
		layer.set_instance_shader_parameter("animated", enabled)
		layer.set_instance_shader_parameter("playing", playing)
	queue_redraw()

func _process(delta: float) -> void:
	if not animated:
		return
	elapsed += delta
	warning.rotation = -0.082 + 0.020 * sin(elapsed * 1.55) + 0.005 * sin(elapsed * 2.84)
	queue_redraw()

func _draw() -> void:
	if not animated:
		return
	# The tips of the two hanging strands in jetty.svg sit over open water.
	_drip(Vector2(709,248), 441.0, fmod(elapsed, 4.2))
	_drip(Vector2(444,307), 397.0, fmod(elapsed + 2.15, 5.6))
	for i in 12:
		var x := 399.0 + fmod(117.4*i, 347.0) + 12.0*sin(elapsed*0.43+i)
		var y := 140.0 + fposmod(83.5*i - elapsed * 7.0, 188.0)
		var pulse := pow(maxf(0.0,sin(elapsed*0.86 + 7.45*i)), 3.0)
		draw_circle(Vector2(x,y), 5.0 + pulse, Color(0.3,0.98,0.86,0.09*pulse), true,-1.0,true)
		draw_circle(Vector2(x,y), 1.3 + pulse, Color(0.79,1.0,0.76,0.74*pulse), true,-1.0,true)

func _drip(tip: Vector2, surface: float, t: float) -> void:
	var flight := sqrt((surface - tip.y) / 565.0)
	if t < 0.6:
		draw_circle(tip, 3.8 * t, Color("90c8b8"), true, -1.0, true)
		return
	t -= 0.6
	if t < flight:
		var p := tip + Vector2(0, 565.0*t*t)
		draw_line(p, p - Vector2(0,3 + t*15), Color("7ebaaa"), 2.0,true)
		draw_circle(p, 2.4, Color("c9f4d5"), true, -1.0, true)
		return
	draw_set_transform(Vector2(tip.x,surface), 0, Vector2(1,0.18))
	for delay in [0.0, 0.29]:
		var age: float = t - flight - delay
		if age >= 0.0 and age < 1.25:
			var c := Color(0.53,0.87,0.74,0.66 * (1.0 - age/1.25))
			draw_arc(Vector2.ZERO, 4.0 + 65.0 * age, 0.15, TAU-0.4, 48, c, 2.0, true)
	draw_set_transform(Vector2.ZERO)
