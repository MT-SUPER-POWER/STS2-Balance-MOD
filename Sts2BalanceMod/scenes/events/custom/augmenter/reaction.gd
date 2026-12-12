extends Node2D

const TIP := Vector2(391, 442)
const COIL := Vector2(721, 412)
const COLS := [Color("26e6ff"), Color("ce8bff"), Color("ff7621")]
@export var glow: Texture2D
var elapsed := 0.0
var reaction := -1

func update_effect(index: int, time: float) -> void:
	if index == -1 and reaction == -1:
		return
	reaction = index
	elapsed = time
	queue_redraw()

func _shine(p: Vector2, size: float, color: Color, alpha: float) -> void:
	var half := Vector2.ONE * size
	draw_texture_rect(glow, Rect2(p - half, 2.0 * half), false, Color(color, alpha))

func _path(strand: int, t: float) -> Vector2:
	match reaction:
		0:
			# J.A.X. traces a glint from the needle to the card preview.
			return TIP.bezier_interpolate(Vector2(484,565), Vector2(617,298), Vector2(704,424), t)
		1:
			# The two paths meet, split and then dissolve into the selection layer.
			var side := 1.0 if strand == 0 else -1.0
			var q := COIL.lerp(Vector2(854,93),t)
			return q + Vector2(side * 108.0 * sin(TAU*t) * sin(PI*t),16.0 * sin(t*TAU))
		_:
			var base := Vector2(176,509)
			var end := Vector2(12,691+strand*47)
			return base.bezier_interpolate(Vector2(130+5*strand,547+strand*11),
					Vector2(139-strand*30,666-strand*5),end,t)

func _draw() -> void:
	if reaction < 0 or elapsed >= 2.0:
		return
	var hue: Color = COLS[reaction]
	var duration: float = [0.67,0.69,0.84][reaction]
	for strand in reaction + 1:
		var age := (elapsed - 0.086*strand) / duration
		if age <= 0.0 or age > 1.84:
			continue
		for j in 32:
			var t := age - 0.0125*j
			if t <= 0.0 or t >= 1.0:
				continue
			var p := _path(strand, t)
			var alpha := (1.0-j/32.0) * sin(PI*t)
			var width := 3.0 * alpha + 0.75
			_shine(p, 18.0, hue, 0.17*alpha)
			draw_line(_path(strand,maxf(0.0,t-0.016)), p, Color(hue, alpha * 0.64), width, true)
		for i in 30:
			var t := age - fmod(0.618*i,1.0) * 0.79
			if t <= 0.0 or t >= 1.0:
				continue
			var spark := sin(t*PI)
			var angle := i*2.4 + strand + t*4.0
			var pos := _path(strand,t) + Vector2.from_angle(angle)*spark*(5.0+32.0*absf(cos(3.31*i)))
			_shine(pos, 6.0 + 6.0*spark, hue, 0.74*spark)
			draw_circle(pos, spark*1.55, Color(hue.lightened(0.36), spark),true,-1,true)
