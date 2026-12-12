extends Node2D

# Only the fabric moves. The city, face and hands are not part of this cutout.
const COAT := [
	Vector2(57,604), Vector2(112,568), Vector2(113,523), Vector2(126,469),
	Vector2(145,435), Vector2(166,410), Vector2(151,374), Vector2(178,350),
	Vector2(222,305), Vector2(258,309), Vector2(278,320), Vector2(241,337),
	Vector2(233,355), Vector2(248,385), Vector2(272,420), Vector2(283,438),
	Vector2(259,429), Vector2(255,455), Vector2(267,481), Vector2(298,504),
	Vector2(328,509), Vector2(368,530), Vector2(398,566), Vector2(413,601),
	Vector2(459,622), Vector2(497,622), Vector2(527,647), Vector2(459,650),
	Vector2(505,672), Vector2(405,662), Vector2(422,685), Vector2(350,678),
	Vector2(295,701), Vector2(252,688), Vector2(197,698), Vector2(149,674),
	Vector2(114,661), Vector2(90,650), Vector2(43,641), Vector2(64,622)
]
const HAND := Vector2(376,425)
const COINS := "res://images/packed/vfx/coin_flip_anim.png"
@onready var street: Sprite2D = $Street
@onready var coat: Polygon2D = $Coat
@onready var sparks: Node2D = $Sparks
@onready var swish: AudioStreamPlayer = $Cloth
var atlas: Texture2D
var t := 0.0
var elapsed := -1.0
var offering := 0.0
var lift := 0.0

func _ready() -> void:
	coat.polygon = PackedVector2Array(COAT)
	var mapping := PackedVector2Array()
	for v in COAT:
		mapping.append(v * street.texture.get_size() / Vector2(1828,860))
	coat.uv = mapping
	sparks.draw.connect(_draw_sparks)

func reset() -> void:
	show()
	coat.hide()
	swish.stop()
	elapsed = -1.0
	lift = 0.0
	street.set_instance_shader_parameter("reveal", 0.0)
	street.set_instance_shader_parameter("offering", 0.0)
	street.set_instance_shader_parameter("dim", 0.0)
	sparks.queue_redraw()

func give() -> void:
	if not atlas and ResourceLoader.exists(COINS):
		atlas = load(COINS) as Texture2D
	elapsed = 0.0

func advance(delta: float, power: float, dim: float) -> void:
	t += delta
	offering = power
	if elapsed >= 0.0:
		var previous := elapsed
		elapsed += delta
		if previous < 0.43 and elapsed >= 0.43:
			swish.play()
		var reveal := clampf((elapsed - 0.39) / 1.18, 0.0, 1.0)
		street.set_instance_shader_parameter("reveal",reveal)
		lift = clampf((elapsed - 0.55) / 0.95,0.0,1.0)
		coat.visible = lift > 0.0 and lift < 1.0
		if coat.visible:
			# Lift the hood first, then pull the trailing hem off the ground.
			var cloth := PackedVector2Array()
			for v in COAT:
				var weight := smoothstep(310.0,695.0,v.y)
				var u := clampf((lift - 0.24 * weight) / (1.0 - 0.24 * weight),0.0,1.0)
				var wind := sin(u * 6.6 + v.y * 0.013) * 17.0 * u
				cloth.append(v + Vector2(-653.0 * u * u + wind, u * (525.0 * u - 281.0) + 0.25 * u * (v.x - 190.0)))
			coat.polygon = cloth
			coat.modulate = Color(1.0-0.49*lift,1.0-0.22*lift,1.0+0.38*lift,1.0-smoothstep(0.42,0.89,lift))
	street.set_instance_shader_parameter("offering",offering)
	street.set_instance_shader_parameter("dim",dim)
	sparks.queue_redraw()

func _draw_sparks() -> void:
	var glow: Texture2D = get_node("../Blessing").halo
	if atlas and elapsed >= 0.0:
		for i in 6:
			var u := (elapsed - i * 0.055) / 0.39
			if u < 0.0 or u > 1.0:
				continue
			var p := Vector2(793.0,634.0).lerp(HAND,u)
			p.y -= sin(u * PI) * (206.0 + 28.0 * sin(i * 2.39))
			var frame := int(27.0 * u + i * 3.1) % 12
			var size := lerpf(42.0,19.0,u)
			sparks.draw_texture_rect_region(atlas,Rect2(p - Vector2.ONE * size * 0.5,Vector2.ONE * size),
				Rect2(Vector2(frame%4,floori(frame/4.0))*64,Vector2(64,64)))
	var vanish := 1.0 - smoothstep(0.51,0.89,elapsed)
	for i in 47:
		var phase := i * 2.39996
		var life := fmod(t * (0.09 + 0.033 * sin(i)) + i * 0.723, 1.0)
		var pos := Vector2(522 + sin(phase) * (141.0 - 43.0 * life), 490 - life * 456)
		pos.x += 18.0 * sin(t * 0.97 + i)
		var radius := 3.5 + 4.9 * absf(sin(phase))
		sparks.draw_texture_rect(glow,Rect2(pos - Vector2.ONE * radius,Vector2.ONE * radius * 2.0),false,
			Color(1.0,0.54,0.10,sin(life * PI) * (0.43 + 0.27 * cos(t * 2.0 + phase)) * vanish))
	for i in 62:
		var age := (elapsed - 0.29 - 0.38 * fmod(i * 0.618,1.0)) / 0.91
		if age <= 0.0 or age >= 1.0:
			continue
		var angle := i * 2.39996 + 1.62 * age
		var p := HAND + Vector2(cos(angle),sin(angle)) * age * (146.0 + 251.0 * absf(cos(i)))
		p.y -= 131.0 * age
		var tint := Color("57eaff") if i%3 else Color("ffd356")
		sparks.draw_texture_rect(glow,Rect2(p - Vector2(13,13), Vector2(26,26)),false,Color(tint,sin(PI*age)))
	if offering > 0.0 and elapsed < 0.31:
		var phase := 0.69 + 0.28 * sin(3.32*t)
		sparks.draw_texture_rect(glow, Rect2(HAND - Vector2(25,25),Vector2(50,50)),false,
			Color(1,0.77,0.28,phase * offering))
