extends Node2D

# Local to the painted book, behind the event text and the game's card grid.
@export var mote: Texture2D
@export var halo: Texture2D
const COUNT := 210
const STREAMS := 4
var progress := 0.0
var duration: float

func _ready() -> void:
	hide()
	set_process(false)

func start(origin: Vector2, seconds: float) -> void:
	position = origin
	duration = seconds
	progress = 0.0
	show()
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	progress += delta / duration
	if progress >= 2.5:
		hide()
		set_process(false)
	else:
		queue_redraw()

# Each current starts at the spine, curls upward and fans out between shelves.
func _current(t: float, lane: int) -> Vector2:
	var reach := smoothstep(0.0, 0.9, t)
	var height := 1.0 - exp(-4.0 * t)
	var bend := sin(t * 8.0 + lane * 1.8) * 145.0 * height
	return Vector2(2610.0 * reach, -(1130.0 - lane * 403.0) * height + bend)

func _draw() -> void:
	var fade := 1.0 - smoothstep(0.93, 2.5, progress)
	# Low-opacity pools of amber follow the current, never a full-screen flash.
	for lane in STREAMS:
		for i in 40:
			var t := (i + 0.5) / 44.0
			var weight := smoothstep(t, t + 0.22, progress) * smoothstep(0.0, 0.25, t)
			if weight > 0.0:
				var pos := _current(t, lane)
				pos.y += 49.0 * sin(16.0 * t - progress * 3.0 + lane) - 70.0 * (progress - t)
				draw_texture_rect(halo, Rect2(pos - Vector2(254, 220), Vector2(508, 440)),
					false, Color(1.0, 0.64, 0.16, 0.085 * weight * fade))

	# Fixed phases keep cosmetic movement independent of the run RNG.
	for i in COUNT:
		var seed_angle := i * 2.399963
		var start_time := 0.27 * fmod(i * 0.618, 1.0)
		var age := progress - start_time
		if age <= 0.0:
			continue
		var stop := 0.07 + 0.84 * fmod(i * 0.373, 1.0)
		var travel := age * 1.12
		var braking := clampf((travel - stop + 0.12) / 0.24, 0.0, 1.0)
		var t := minf(travel - 0.12 * braking * braking, stop)
		var pos := _current(t, i % STREAMS)
		var drift := smoothstep(0.0, 0.78, age)
		pos += Vector2(130.0 * sin(seed_angle + age * 1.7),
			155.0 * cos(seed_angle * 1.6 - age) - age * 73.0) * drift
		if i % 6 == 0:
			pos.x = -pos.x * 0.25
		var shimmer := 0.65 + 0.35 * sin(seed_angle + age * 5.6)
		var alpha := smoothstep(0.015, 0.25, age) * shimmer * fade
		var size := Vector2.ONE * (19.0 + 31.0 * fmod(i * 0.731, 1.0))
		draw_texture_rect(mote, Rect2(pos - size * 0.5, size), false, Color(1, 1, 1, alpha))
