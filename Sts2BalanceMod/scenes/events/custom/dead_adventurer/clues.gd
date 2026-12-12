extends Node2D

const COIN := "res://images/packed/vfx/coin_flip_anim.png"
const POINTS := [Vector2(1100, 563), Vector2(1350, 496), Vector2(1550, 549)]
const COLD := Color("75e0ff")
const AMBER := Color("ffd282")
@export var halo: Texture2D
var coins: Texture2D
var icon: Texture2D
var reward := ""
var enemy := 0
var clock := 0.0
var age := 0.0
var echo := 0.0
var strength := 0.0
var pressure := 0.0
var hint := false
var flash := 0.0
var beam := Vector2.ZERO
var focus := 0.0

func reset(kind: int) -> void:
	enemy = kind
	reward = ""
	icon = null
	if not coins and ResourceLoader.exists(COIN):
		coins = load(COIN) as Texture2D

func advance(t: float, reward_age: float, cue_age: float, cue: float, tension: float,
		searching: bool, alarm: float, cursor: Vector2, power: float) -> void:
	clock = t
	age = reward_age
	echo = cue_age
	strength = cue
	pressure = tension
	hint = searching
	flash = alarm
	beam = cursor
	focus = power
	queue_redraw()

func _glow(p: Vector2, size: Vector2, color: Color, alpha: float) -> void:
	if alpha > 0.001:
		draw_texture_rect(halo, Rect2(p - size * 0.5, size), false, Color(color, alpha))

func _draw() -> void:
	for i in 79:
		var a := i * 2.39996
		var p := Vector2(120.0 + fmod(i * 457.3, 1602.0), 756.0 - fmod(i * 85.37 + clock * (7.1 + 4.0 * sin(a)), 618.0))
		p.x += 20.0 * sin(a + clock * 0.69)
		var life := smoothstep(142.0, 210.0, p.y) * (1.0 - smoothstep(663.0, 750.0, p.y))
		var sparkle := pow(maxf(0.0, sin(clock * (0.7 + 0.31 * cos(a)) + a)), 2)
		_glow(p, Vector2.ONE * (5.0 + 5.0 * sparkle), AMBER if i % 3 == 0 else COLD, life * sparkle * 0.78)
	if hint:
		_glow(beam, Vector2(143, 62), AMBER, focus * 0.16)
		match enemy:
			0: _sentries()
			1: _steps()
			2: _sleep()
	if flash > 0.0:
		var color: Color = [COLD, Color("f05425"), Color("90edbb")][enemy]
		for i in 28:
			var a := i * 2.39996
			var p := Vector2(1368, 589) + Vector2(cos(a) * 300.0, sin(a) * 151.0) * (1.0 - flash * 0.5)
			_glow(p, Vector2(18.0, 7.0), color, flash)
	if age < 1.35:
		_loot()

func _sentries() -> void:
	for i in 3:
		var p: Vector2 = POINTS[i] + Vector2(0.0, 8.0 * sin(clock * 1.22 + i))
		var tick := echo - i * 0.25
		var spark := exp(-3.8 * tick) if tick > 0 else 0.0
		var light := 0.12 + pressure * 0.27 + spark * 0.65
		light += (1.0 - smoothstep(6.0, 120.0, beam.distance_to(p))) * focus * 0.35
		_glow(p, Vector2(94, 39), COLD, light)
		_glow(p, Vector2(15, 15), Color.WHITE, light)
		var chip := Vector2(945.0 + i * 49.0, 736.0 - i * 13.0)
		draw_colored_polygon(PackedVector2Array([chip + Vector2(-9, 1),chip + Vector2(-4,-7),
			chip + Vector2(9,-4),chip + Vector2(6,3)]),Color("27363d"))
		draw_line(chip + Vector2(-4,-7), chip + Vector2(9,-4), Color(COLD, light), 1.6, true)
		_glow(chip,Vector2(59,26),COLD,light * 0.86)
		if i > 0 and tick > 0.0 and tick < 0.25:
			var arc := PackedVector2Array()
			for k in 12:
				var q := chip - Vector2(49,-13) * (k / 11.0)
				q.y -= 7.0 * sin(k * 0.283) + 2.8 * sin(floor(clock * 23.0) + k * 7.31)
				arc.append(q)
			draw_polyline(arc,Color(COLD,spark * 0.9),1.35,true)

func _steps() -> void:
	var p := Vector2(1453, 478) + Vector2(-38, 23) * pressure
	var blink := 0.5 + 0.5 * sin(clock * 1.38)
	for i in [-1, 1]:
		var eye := p + Vector2(18 * i, -4)
		var a := (0.13 + 0.33 * pressure + 0.65 * strength) * (0.3 + blink * 0.7)
		_glow(eye, Vector2(62,38), Color("fb461c"), a)
		draw_line(eye + Vector2(-6 * i, 3),eye + Vector2(8 * i, -3),Color(AMBER,a),2.3,true)
	for step in 2:
		var impact := echo - step * 1.02
		if impact < 0.0 or impact > 1.74:
			continue
		for i in 32:
			var a := i * 2.39996
			var t := impact - 0.24 * absf(sin(a * 2.1))
			if t < 0.0:
				continue
			var x := (1540.0 if step == 0 else 1300.0) + sin(a) * 114.0
			var y := 164.0 + cos(i * 1.57) * 127.0 + t * t * (370 + 113 * sin(a))
			if y < 685:
				draw_circle(Vector2(x,y), 1.1 + 1.0 * absf(sin(i)), Color(0.72,0.53,0.36,0.65))
		_glow(Vector2(1400.0-step*140,683.0-impact*16.0), Vector2(183.0+impact*106,68.0), Color("b68665"), 0.38 * exp(-impact * 1.85))

func _sleep() -> void:
	var p := Vector2(1366,620)
	_glow(p, Vector2(158,72), Color("7ed8c6"), strength * 0.45)
	for i in 12:
		var t := (echo - i * 0.064) / 2.35
		if t < 0.0 or t > 1.0:
			continue
		var q := p + Vector2(-164.0 * t, -56.0 * t + 14.0 * sin(6.2 * t + i * 0.4))
		_glow(q, Vector2(48.0,26.0) * (0.5 + t),Color("aef8f4"),sin(PI * t) * 0.29)

func _loot() -> void:
	var source := Vector2(804,693)
	var fade := 1.0 - smoothstep(0.78,1.32,age)
	if reward == "Gold" and coins:
		for i in 12:
			var t := age - i * 0.029
			if t < 0.0 or t > 0.91:
				continue
			var p := source + Vector2(sin(i * 2.4) * 113.0 * t, -t * (375.0 + 75 * sin(i)) + 436.0 * t * t)
			var frame := int(t * 23 + i * 5) % 12
			var alpha := 1.0 - smoothstep(0.60,0.91,t)
			_glow(p, Vector2(53,53), AMBER, alpha * 0.56)
			draw_texture_rect_region(coins,Rect2(p-Vector2(13,13),Vector2(26,26)),
				Rect2(Vector2(frame % 4, floori(frame / 4.0)) * 64.0, Vector2(64,64)), Color(Color.WHITE,alpha))
	elif reward == "Relic":
		var p := source + Vector2.UP * (59.0 + 106.0 * (1.0 - exp(-age * 3.8)))
		_glow(p, Vector2(201,201),AMBER,fade * 0.91)
		for i in 14:
			var angle := TAU * i / 14.0 + age * 0.55
			var axis := Vector2.from_angle(angle)
			draw_line(p + axis * 27.0, p + axis * (44.0 + 20.0 * absf(sin(i))), Color(AMBER,fade * 0.64), 1.5, true)
		if icon:
			draw_texture_rect(icon,Rect2(p-Vector2(39,39), Vector2(78,78)),false,Color(Color.WHITE,fade))
	else:
		for i in 21:
			var p := source + Vector2(110.0 * sin(i * 4.17) * age, -age * (47.0 + 64.0 * absf(cos(i))))
			_glow(p, Vector2(13,13), Color("a7a4a2"), fade * 0.62)
