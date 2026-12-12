extends Node2D

# The original treasure room flipbook is available after the game PCK is mounted.
const COINS := "res://images/packed/vfx/coin_flip_anim.png"
const PAPER := [Color("e24027"), Color("ffc631"), Color("168dd5"), Color("ff702e"), Color("ffd16e")]
const CELL := Vector2(64, 64)
const DRIFT_COUNT := 18
var coins: Texture2D
var time := 0.0
var burst := 0.0
var density := 1.0
var wins := 0
var caption: Control

func _visibility_at(p: Vector2) -> float:
	if not caption or not caption.is_visible_in_tree():
		return density
	var x_mask := smoothstep(700.0, 836.0, p.x) * (1.0 - smoothstep(1480.0, 1590.0, p.x))
	var y_mask := smoothstep(130.0, 195.0, p.y) * (1.0 - smoothstep(465.0, 560.0, p.y))
	return density * (1.0 - 0.89 * x_mask * y_mask)

func start(victories: int) -> void:
	wins = victories
	if wins > 0 and not coins and ResourceLoader.exists(COINS):
		coins = load(COINS) as Texture2D
	burst = 0.0
	density = 1.0
	queue_redraw()

func paper_count() -> int:
	if wins == 0 or density <= 0.0:
		return 0
	if wins == 2 and burst < 7.55:
		return DRIFT_COUNT + 398
	if wins == 1 and burst < 5.0:
		return DRIFT_COUNT + 192
	return DRIFT_COUNT

func _draw() -> void:
	var count := paper_count()
	if count == 0:
		return
	# Both victories settle into the same sparse drift. The final has two extra volleys.
	for i in count:
		var phase := i * 2.39996
		var depth := fmod(i * 0.754877 + 0.4, 1.0)
		var near := depth * depth
		var release := fmod(phase, 1.42)
		if i >= DRIFT_COUNT + 242:
			release += 1.5 if i % 2 == 0 else 2.55
		var t := burst - release
		var life := 3.5 - 1.3 * depth
		if i < DRIFT_COUNT:
			life = 8.0 - 3.0 * depth
			t = fmod(time + 1.31 * i, life)
		elif t < 0.0 or t >= life:
			continue
		var x := fmod(180.0 + 1033.0 * i, 1712.0) - 20.0
		x += (25.0 + 42.0 * near) * sin(1.86 * t + phase) + t * (31.0 + 51.0 * cos(phase))
		var y := lerpf(-36.0, 982.0, t / life) + sin(4.45 * t + phase) * 14.0
		var twist := phase + t * (3.35 + sin(phase) * 2.08)
		var width := 4.0 + 13.0 * near
		var paper: Color = PAPER[i % PAPER.size()]
		if wins == 2 and i >= DRIFT_COUNT and i % 3 == 0:
			paper = Color("ffce56")
			width *= 1.24
		paper = paper.lerp(Color("ffdf99"), 0.34 * maxf(0, cos(twist)))
		paper.a = _visibility_at(Vector2(x, y)) * (0.62 + 0.32 * depth)
		if i < DRIFT_COUNT:
			paper.a *= smoothstep(0, 1.2, burst)
		draw_set_transform(Vector2(x, y), 0.58 * twist + sin(t * 2.6 + phase),
			Vector2(0.09 + 0.91 * absf(sin(twist)), 1.0))
		draw_rect(Rect2(-width * 0.5, -width * 0.8, width, width * 1.6), paper)
	if coins and burst < (5.8 if wins == 2 else 3.85):
		for i in (132 if wins == 2 else 54):
			var t := burst - 0.12 - fmod(i * 0.831, 1.93)
			if i >= 81:
				t -= 1.85
			if t < 0.0 or t > 1.8:
				continue
			var depth := fmod(i * 0.613, 1.0)
			var x := fmod(125.0 + i * 486.0, 1500.0) + t * sin(i * 3.7) * 127.0
			var y := -35.0 + (94.0 + depth * 132.0) * t + (338.0 + 112.0 * depth) * t * t
			var frame := int(t * (19.0 + 15.0 * depth) + i * 3.5) % 12
			var cell := Vector2(frame % 4, floori(frame / 4.0)) * CELL
			draw_set_transform(Vector2(x, y), 0.8 * cos(t * 2.0 + i), Vector2.ONE * (0.19 + 0.35 * depth))
			draw_texture_rect_region(coins, Rect2(-CELL * 0.5, CELL), Rect2(cell, CELL), Color(1, 1, 1, _visibility_at(Vector2(x, y))))
	draw_set_transform(Vector2.ZERO)
	if wins == 2 and burst < 5.8:
		_draw_streamers()

# Curled foil ribbons cross the open side of the arena in two staggered waves.
func _draw_streamers() -> void:
	for i in 26:
		var phase := i * 2.39996
		var t := burst - 0.14 - fmod(i * 0.347, 0.87) - (1.55 if i >= 14 else 0.0)
		if t < 0.0 or t > 3.15:
			continue
		var base_x := fmod(97.0 + i * 279.0, 1652.0)
		var spin := 5.1 * t + phase
		var pos := Vector2(base_x + sin(t * 2.1 + phase) * 63.0 + 56.0 * t,
			-100.0 + t * (252.0 + 57.0 * sin(phase)) + t * t * 47.0)
		var ribbon: Color = Color("ffcb53") if i % 3 != 0 else Color("de4822")
		var point := pos
		for j in 16:
			var curl := spin + j * 0.68
			var next := pos + Vector2(8.8 * sin(curl) - 1.2 * j, j * 6.3 + 2.4 * cos(curl))
			var tint := ribbon.lerp(Color("fff8ba"), 0.62 * maxf(0.0, sin(curl)))
			tint.a = _visibility_at(point) * 0.91
			draw_line(point, next, tint, 1.2 + 3.3 * absf(cos(curl)), true)
			point = next
