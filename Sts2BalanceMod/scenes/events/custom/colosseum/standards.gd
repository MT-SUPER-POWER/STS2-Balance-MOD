@tool
extends Node2D

const Banner := preload("res://Sts2BalanceMod/scenes/events/custom/colosseum/banner.svg")
const Cloth := preload("res://Sts2BalanceMod/scenes/events/custom/colosseum/cloth.gdshader")
# Each row follows one of the painted cornices. Entries are rail x/y and cloth width/length.
const SKYLINE := [
	Vector4(49, 92, 53, 148), Vector4(164, 152, 36, 124), Vector4(265, 182, 31, 108),
	Vector4(364, 204, 26, 101), Vector4(449, 221, 24, 97), Vector4(549, 231, 22, 94),
	Vector4(652, 235, 22, 94), Vector4(749, 231, 24, 99), Vector4(857, 223, 26, 100),
	Vector4(1007, 209, 28, 105), Vector4(1154, 181, 32, 118), Vector4(1326, 145, 38, 133),
	Vector4(1494, 85, 44, 152), Vector4(1621, 20, 55, 180)
]
const RAILS := [
	Vector4(397, 397, 27, 51), Vector4(563, 406, 26, 51), Vector4(733, 412, 27, 51),
	Vector4(912, 406, 29, 56), Vector4(1104, 394, 34, 69), Vector4(1352, 359, 40, 93),
	Vector4(1566, 314, 50, 109), Vector4(259, 562, 43, 96), Vector4(460, 573, 39, 86),
	Vector4(680, 582, 39, 82), Vector4(892, 591, 42, 90), Vector4(1122, 595, 47, 101),
	Vector4(1392, 597, 56, 116), Vector4(389, 679, 27, 41), Vector4(693, 687, 28, 43),
	Vector4(812, 703, 30, 46), Vector4(934, 723, 31, 48)
]

func _ready() -> void:
	var cloth := ShaderMaterial.new()
	cloth.shader = Cloth
	var mesh := QuadMesh.new()
	mesh.subdivide_width = 6
	mesh.subdivide_depth = 21
	for item in SKYLINE + RAILS:
		var flag := MeshInstance2D.new()
		flag.mesh = mesh
		flag.texture = Banner
		flag.material = cloth
		flag.position = Vector2(item.x, item.y)
		flag.scale = Vector2(item.z, item.w)
		flag.rotation = (855.0 - item.x) * (0.00018 if item.y < 260.0 else 0.000071)
		flag.set_instance_shader_parameter("seed_phase", fmod(item.x * 0.0587 + item.y * 0.023, TAU))
		var sun := 1.0 - smoothstep(0.0, 550.0, absf(item.x - 510.0))
		flag.set_instance_shader_parameter("sun", sun)
		add_child(flag, false, Node.INTERNAL_MODE_BACK)

func _draw() -> void:
	for item in SKYLINE + RAILS:
		var p := Vector2(item.x, item.y)
		var bar := Vector2(item.z * 0.59, 0)
		var wood := Color("713826")
		var gold := Color("e9a14e")
		if item.y < 260:
			draw_line(p + Vector2(0, -12), p + Vector2(0, item.w * 0.47), wood, 4, true)
			draw_line(p + Vector2(-1, -10), p, gold, 1.3, true)
			draw_colored_polygon(PackedVector2Array([p + Vector2(0,-19), p + Vector2(4,-11),
				p + Vector2(0,-6), p + Vector2(-4,-11)]), gold)
		draw_line(p - bar, p + bar, wood, 4.0, true)
		draw_line(p - bar + Vector2.UP, p + bar + Vector2.UP, gold, 1.6, true)
