extends Node2D

# Paths are in illustration pixels, starting at the selected bowl.
const CROWN := Vector2(429, 317)
@export var glow: Texture2D
var tribute := -1
var origin := Vector2.ZERO
var age := 0.0
var tint := Color.WHITE

func begin(index: int, start: Vector2, color: Color) -> void:
	tribute = index
	origin = start
	tint = color
	age = 0.0
	queue_redraw()

func advance(seconds: float) -> void:
	if tribute < 0:
		return
	age = seconds
	if age >= 2.55:
		tribute = -1
	queue_redraw()

func _path(t: float, side: float) -> Vector2:
	var spread := 206.0 if tribute == 1 else 344.0
	var lower := Vector2(430 + spread * side, 556)
	var upper := Vector2(435 + spread * side, 281)
	if tribute == 1:
		# The two memories cross at the mask and meet again in the crown.
		upper.x = 435.0 - spread * side
	return origin.bezier_interpolate(lower, upper, CROWN, t)

func _light(pos: Vector2, radius: float, color: Color, intensity: float) -> void:
	var size := Vector2.ONE * radius
	draw_texture_rect(glow, Rect2(pos - size, 2.0 * size), false, Color(color, intensity))

func _draw() -> void:
	if tribute < 0:
		return
	var speed: float = [1.08, 1.70, 0.81][tribute]
	var ivory := tint.lerp(Color("fff5cc"), 0.78)
	for side in [-1.0, 1.0]:
		var travel: float = (age - (0.085 if side > 0.0 else 0.0)) * speed
		for j in 42:
			var fraction := j / 42.0
			var t: float = travel - fraction * (0.38 if tribute == 1 else 0.28)
			if t <= 0.0 or t >= 1.0:
				continue
			var p := _path(t, side)
			var alpha := (1.0 - fraction) * sin(PI * t)
			var radius := 45.0 if tribute == 2 else 19.0
			_light(p, radius, tint, 0.135 * alpha)
			var q := _path(maxf(0.0,t - 0.012), side)
			draw_line(q, p, Color(ivory, 0.70 * alpha), 0.8 + 3.3*alpha, true)
		for i in 36:
			var angle := i * 2.39996
			var t: float = travel - fmod(i * 0.373, 1.0) * 0.57
			if t <= 0.0 or t >= 1.0:
				continue
			var radius := (8.0 + 34.0*absf(sin(angle))) * sin(PI*t)
			var p := _path(t, side) + Vector2.from_angle(angle + t*4.0) * radius
			var alpha := sin(PI*t)
			_light(p, 13.0, tint, 0.78*alpha)
			draw_circle(p, 1.1 + alpha, Color(ivory, alpha), true, -1, true)
	var release := (age - 1.0 / speed) / 0.98
	if release > 0.0 and release < 1.0:
		var strength := sin(PI*release)
		_light(CROWN, 122.0, tint, 0.74 * strength)
		for i in 33:
			var angle := i * 2.39996
			var p := CROWN + Vector2(104.0 * sin(angle), -138.0 + 71.0*cos(angle)) * release
			_light(p, 7.0 + 7.0 * sin(angle), ivory, strength)
