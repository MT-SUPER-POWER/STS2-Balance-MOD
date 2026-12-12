extends Node2D

# Use the same 4 x 3 flipbook that the game's treasure room loads from the PCK.
const COINS := "res://images/packed/vfx/coin_flip_anim.png"
const EMISSION_TIME := 3.0
const DURATION := EMISSION_TIME + 1.45
const FRAME := Vector2(64, 64)

@export var halo: Texture2D
@export_range(1, 300) var coin_count := 203
@export var focal_point := Vector2(474, 551)
var atlas: Texture2D
var elapsed := DURATION

func play() -> void:
	# F6 mounts the game pack after the scene has entered the tree.
	if not atlas and ResourceLoader.exists(COINS):
		atlas = load(COINS) as Texture2D
	elapsed = 0.0
	queue_redraw()

func stop() -> void:
	elapsed = DURATION
	queue_redraw()

func advance(seconds: float) -> void:
	if elapsed >= DURATION:
		return
	elapsed = seconds
	queue_redraw()

func _draw() -> void:
	if not atlas or elapsed >= DURATION:
		return
	# Back to front. Stagger the release without consuming any gameplay RNG.
	for i in coin_count:
		var depth := float(i) / coin_count
		var seed_angle := i * 2.399963
		var born := EMISSION_TIME * fmod(i * 0.754878 + 0.051 * sin(1.91 * i), 1.0)
		var t := elapsed - born
		if t < 0.0 or t > 1.45:
			continue
		var x := 1672.0 * fmod(0.5 + i * 0.618034, 1.0)
		x += 86.0 * t * sin(1.28 * i) + 42.0 * sin(t * 2.0 + i * 1.57)
		var speed := 183.0 + 155.0 * depth + 52.0 * cos(seed_angle * 2.0)
		var y := -39.0 + speed * t + (415.0 + 153.0 * depth) * t * t
		if y < -29.0 or y > 970.0:
			continue
		var p := Vector2(x, y)
		# The rain passes behind the face and the native description and buttons.
		var text_mask := smoothstep(739.0, 881.0, x) * (1.0 - smoothstep(1448.0, 1592.0, x))
		text_mask *= smoothstep(108.0, 207.0, y) * (1.0 - smoothstep(614.0, 769.0, y))
		var alpha := (0.52 + 0.48 * depth) * (1.0 - 0.92 * text_mask)
		alpha *= smoothstep(72.0, 139.0, p.distance_to(focal_point))
		if alpha < 0.055:
			continue
		var spin := seed_angle + t * (1.84 + 0.76 * sin(i * 4.13))
		var frame := int(spin * 12.0) % 12
		var cell := Vector2(frame % 4, floori(frame / 4.0))
		var diameter := 17.0 + 39.0 * depth * depth
		var scale_factor := diameter / FRAME.x
		draw_set_transform(p, sin(seed_angle) * 0.7 + t * cos(i) * 2.3, Vector2.ONE * scale_factor)
		if depth > 0.48:
			draw_texture_rect(halo, Rect2(-57, -57, 114, 114), false, Color(1.0, 0.49, 0.04, alpha * 0.48))
			draw_texture_rect_region(atlas, Rect2(-FRAME * 0.5 + Vector2(1, 3), FRAME),
				Rect2(cell * FRAME, FRAME), Color(0.32, 0.064, 0.01, alpha * 0.65))
		draw_texture_rect_region(atlas, Rect2(-FRAME * 0.5, FRAME),
			Rect2(cell * FRAME, FRAME), Color(1.0, 0.95 + depth * 0.05, 0.82 + depth * 0.18, alpha))
		if frame % 3 == 0:
			draw_texture_rect(halo, Rect2(-44, -48, 60, 60), false, Color(1.0, 0.98, 0.75, alpha))
	draw_set_transform(Vector2.ZERO)
