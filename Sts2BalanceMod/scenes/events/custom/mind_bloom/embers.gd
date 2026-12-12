extends Node2D

# Local, repeatable paths. Previewing choices never consumes the event's RNG.
@export var halo: Texture2D
@export var foreground := false
var phase := 0.0
var heat := 1.0
var hue := Color("ff6512")
var core := Color("ffdd67")
var choice := "INITIAL"
var seconds := 0.0

func _process(delta: float) -> void:
	phase += delta * (0.55 + 0.45 * heat)
	queue_redraw()

func _draw() -> void:
	if foreground:
		_draw_shards()
		if choice in ["FIGHT", "CONTINUE_FIGHT", "UPGRADE", "HEAL"] and seconds < 2.7:
			_draw_burst()
	else:
		_draw_sparks()

func _glow(pos: Vector2, radius: float, color: Color, opacity: float) -> void:
	var extent := Vector2.ONE * radius
	draw_texture_rect(halo, Rect2(pos - extent, extent * 2.0), false, Color(color, opacity))

func _draw_sparks() -> void:
	for i in 144:
		var seed_angle := 2.39996 * i
		var age := fmod(phase * (0.13 + 0.11 * absf(sin(seed_angle))) + i * 0.751, 1.0)
		var side := -1.0 if i % 2 else 1.0
		var reach := 108.0 + 325.0 * fmod(i * 0.417, 1.0)
		var root := Vector2(474.0 + side * reach, 851.0 - reach * 0.48)
		var sway := sin(seed_angle + age * 7.0)
		var p := root + Vector2(36.0 * sway + side * age * 63.0, -age * (700.0 + 263.0 * cos(seed_angle)))
		var glint := 0.5 + 0.5 * sin(seed_angle + age * 18.0)
		var alpha := minf(1.0, sin(PI * age) * (0.25 + 0.94 * glint) * heat)
		alpha *= 1.0 - smoothstep(703.0, 824.0, p.x)
		var size := 1.0 + 2.1 * glint
		_glow(p, size * 5.0, hue, alpha * 0.86)
		draw_line(p, p + Vector2(-sway, 1.9) * size, Color(core, alpha), size * 0.69, true)

func _shard(p: Vector2, axis: Vector2, alpha: float, thickness: float) -> void:
	var side := axis.orthogonal() * thickness
	_glow(p, axis.length() * 3.2, hue, alpha * 0.86)
	var points := PackedVector2Array([p - axis, p + side, p + axis, p - side - axis * 0.31])
	draw_colored_polygon(points, Color(hue, alpha))
	draw_polyline(PackedVector2Array([points[0], points[1], points[2]]), Color(core, alpha), 1.6, true)

func _draw_shards() -> void:
	# Sweep across the lower smoke and climb at the edges, clear of the options.
	for i in 28:
		var angle := i * 2.39996
		var age := fmod(phase * (0.09 + 0.064 * absf(sin(angle))) + i * 0.713, 1.0)
		var x := fmod(i * 0.382, 1.0) * 1750.0 + age * 119.0 - 113.0
		var distance_to_edge := minf(x, 1672.0 - x)
		var rise := 178.0 + 437.0 * (1.0 - smoothstep(0.0, 302.0, distance_to_edge))
		var p := Vector2(x + 29.0 * sin(age * 8.0 + angle), 945.0 - age * rise)
		var radius := 4.2 + 7.2 * absf(cos(angle * 2.0))
		var axis := Vector2.from_angle(angle + 3.5 * age) * radius
		_shard(p, axis, minf(1.0, heat * sin(PI * age)), 0.15 + 0.34 * absf(sin(angle + age * 5.0)))

func _draw_burst() -> void:
	var war := choice == "FIGHT" or choice == "CONTINUE_FIGHT"
	for i in 64:
		var theta := 2.39996 * i
		var t := (seconds - fmod(i * 0.317, 1.0) * (0.17 if war else 0.55)) / (0.78 if war else 1.8)
		if t <= 0.0 or t >= 1.0:
			continue
		var spread := 1.0 - pow(1.0 - t, 2.4)
		var alpha := smoothstep(0.0, 0.11, t) * (1.0 - smoothstep(0.58, 1.0, t))
		var direction := Vector2.from_angle(theta)
		var reach := 183.0 + 269.0 * fmod(i * 0.754, 1.0)
		var p := Vector2(474, 471) + direction * reach * spread
		if war:
			# Sparks fan out from the two streams beside the temples.
			var side := -1.0 if i % 2 else 1.0
			direction = Vector2(side * (0.42 + 0.35 * direction.x), -1.0 + 0.49 * direction.y)
			p = Vector2(474.0 + side * (107.0 + reach * 0.21), 644.0 + 82.0 * sin(theta))
			p += direction * (66.0 + reach * spread * 1.5)
		else:
			p.y -= t * t * 197.0
			p.x += 26.0 * sin(theta + 7.0 * t)
		alpha *= smoothstep(70.0, 129.0, p.distance_to(Vector2(474, 559)))
		alpha *= 1.0 - smoothstep(729.0, 839.0, p.x)
		if war:
			_glow(p, 13.0, hue, alpha)
			var axis := direction * (7.0 + (1.0 - t) * 27.0)
			draw_colored_polygon(PackedVector2Array([p, p - axis + Vector2(1.6, 0), p - axis * 2.4]), Color(core, alpha))
		else:
			var size := 5.5 + 4.0 * sin(theta + 9.0 * t)
			_shard(p, Vector2.from_angle(theta + 3.6 * t) * size, alpha, 0.46)
