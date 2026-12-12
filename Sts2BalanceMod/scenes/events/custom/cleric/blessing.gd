extends Node2D

const SUN := Vector2(214, 430)
const FIRE := Vector2(588, 434)
const WARM := Color("ffb52e")
const COOL := Color("36baff")
@export var halo: Texture2D
var t := 0.0
var power := Vector2.ZERO
var phase := ""
var age := 0.0
var dim := 0.0

func _glow(p: Vector2, radius: float, tint: Color, strength: float) -> void:
	if strength > 0.002:
		draw_texture_rect(halo,Rect2(p - Vector2.ONE * radius,Vector2.ONE * radius * 2.0),false,Color(tint,strength))

func _draw() -> void:
	# Embers rise at different rates from the two painted palms.
	for i in 56:
		var warm := i % 2 == 0
		var hue := WARM if warm else COOL
		var anchor := SUN if warm else FIRE
		var charge := power.x if warm else power.y
		var seed_angle := i * 2.399963
		var life := fmod(t * (0.24 + 0.08 * cos(i)) + i * 0.618033, 1.0)
		var spread := sin(seed_angle) * (35 + 61 * life) + cos(t * 1.4 + seed_angle) * 17
		var height := life * (155 + 69 * charge + 77 * absf(cos(seed_angle)))
		var pos := anchor + Vector2(spread, -height - 10)
		var a := sin(PI * life) * (0.48 + 0.32 * cos(2.8 * t + i)) * (1.0 - dim)
		_glow(pos, (5.0 + 7.0 * absf(cos(i))) * (1.0 + 0.48 * charge), hue, a)
		if i % 7 == 0:
			_star(pos, 3.6, hue, a)
	for i in 43:
		var q := Vector2(fmod(37.0 + i * 348.8 + 13.0 * t, 1090.0), 788.0 - fmod(i * 86.1 + t * (6.0 + 3.2 * sin(i)), 348.0))
		_glow(q,8.0,COOL,0.32 * pow(maxf(0.0,sin(t * 0.97 + i)), 3.0) * (1.0-dim))
	if age < 2.8 and (phase == "heal" or phase == "clean"):
		_burst(phase == "heal")

func _star(p: Vector2, radius: float, hue: Color, a: float) -> void:
	draw_line(p - Vector2.RIGHT * radius,p + Vector2.RIGHT * radius,Color(hue,a),1.6,true)
	draw_line(p - Vector2.UP * radius * 1.38,p + Vector2.UP * radius * 1.38,Color(hue,a),1.5,true)

func _burst(warm: bool) -> void:
	var source := SUN if warm else FIRE
	var color := WARM if warm else COOL
	# The healing arc expands towards the viewer. Cleansing draws the sparks
	# back into the cold flame, leaving a small, slowing spiral.
	for i in 119:
		var angle := i * 2.399963
		var life := (age - fmod(i * 0.291,0.67)) / (1.7 + 0.35 * cos(i))
		if life <= 0.0 or life >= 1.0:
			continue
		var reach := 1.0 - pow(1.0 - life,2.0)
		var center := source.lerp(Vector2(635,425),reach)
		var u := angle + reach * (1.3 if warm else -2.8)
		var arm := Vector2(cos(u), sin(u)*0.73)
		var pos := center + arm * (234.0 + 255.0 * absf(sin(i))) * reach
		if not warm:
			pos = FIRE + arm * pow(1.0-life,2.0) * (247.0 + 319.0 * absf(sin(i))) - Vector2(0,life * 87)
		var brightness := sin(PI * life) * smoothstep(103.0, 192.0, pos.distance_to(Vector2(400,300)))
		var size := 8.0 + 13.0 * absf(sin(angle))
		_glow(pos,size,color,brightness)
		if warm and i % 4 == 0:
			_star(pos,size * 0.36,Color("ffe89c"),brightness)
		elif not warm:
			draw_line(pos, pos + arm * (6.0 + life * 12.0),Color(color,brightness * 0.69),1.45,true)
