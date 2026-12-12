extends Node2D

# The moving spectators are separate silhouettes seated between the painted stairs.
const BLOCKS := [
	Rect2(333, 345, 174, 36), Rect2(520, 350, 277, 44), Rect2(863, 349, 164, 38),
	Rect2(292, 448, 156, 14), Rect2(476, 459, 281, 17),
	Rect2(233, 501, 158, 45), Rect2(465, 510, 294, 46), Rect2(837, 523, 132, 43),
	Rect2(214, 629, 286, 38), Rect2(636, 642, 252, 29), Rect2(1010, 695, 106, 18)
]
const ROBES := [Color("953629"), Color("391d2c"), Color("d97b24"), Color("6a3645"),
	Color("bf4c36"), Color("453655"), Color("472c30"), Color("ebb75f")]
var cheers := 0.0
var clock := 0.0
var seats: Array[Vector2] = []

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7213
	for block in BLOCKS:
		for i in int(block.size.x * block.size.y / 330.0):
			seats.append(block.position + Vector2(rng.randf(), rng.randf()) * block.size)

func _process(delta: float) -> void:
	clock += delta
	queue_redraw()

func _draw() -> void:
	for i in seats.size():
		var p := seats[i]
		var size := 0.62 + 0.44 * smoothstep(342, 684, p.y)
		var phase := i * 2.39996
		var tide := 0.5 + 0.5 * sin(p.x * 0.012 - clock * 2.78 + p.y * 0.017)
		var reach := 0.5 + 0.5 * sin(clock * (2.3 + 1.3 * sin(phase)) + phase)
		var wave := clampf(tide * 0.38 + reach * 0.7 + cheers * (0.4 + tide * 0.36), 0, 1)
		var shoulder := p + Vector2(sin(clock * 2.1 + phase), -5.5 - wave * 3.0) * size
		var sun := 1.0 - smoothstep(0.0, 395.0, absf(p.x - 546.0))
		var coat: Color = ROBES[i % ROBES.size()].lerp(Color("ffa04c"), sun * 0.57)
		draw_line(p, shoulder, coat, size * 6.0, true)
		var head := shoulder + Vector2.UP * 2.4 * size
		draw_circle(head, size * 3.15, coat.darkened(0.12), true, -1, true)
		draw_circle(head - Vector2(0.65, 1.7) * size, size * 1.5, Color(1, 0.82, 0.44, 0.2 + 0.77 * sun))
		if wave > 0.22:
			var sign_x := 1.0 if i % 2 == 0 else -1.0
			var elbow := shoulder + Vector2(sign_x * 4.7, 3.0 - 6.2 * wave) * size
			var hand := elbow + Vector2(sign_x * (0.9 + 1.4 * sin(phase + clock * 4.0)), 5.0 - 12.0 * wave) * size
			draw_polyline(PackedVector2Array([shoulder, elbow, hand]), coat, size * 2.3, true)
			draw_circle(hand, size * 1.5, coat.lerp(Color("ffdd96"), 0.3 + 0.7 * sun))
