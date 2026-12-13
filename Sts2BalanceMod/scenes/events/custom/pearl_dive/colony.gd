@tool
extends Node2D

# The three small clams retain their original inked profiles. Only the
# hinged hero shell is drawn by the transparent 3D viewport.
const VALVE := preload("valve.svg")
const BASIN := preload("basin.svg")
const HINGE := Vector2(24, 246)
const FOOT := Vector2(24, 76)
const WATER := Color("78b5ab")
@onready var giant := $GiantClam
var gold: Texture2D
var lid: Texture2D
var base: Texture2D
var phase := 0.0
var reveal := 0.0
var animated := true
var treasure := false
var playing := false
var inset := 0.0
var taken := false
var bite_age := 1.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	lid = _filtered(VALVE)
	base = _filtered(BASIN)

# Godot imports these SVGs without mip levels. The distant shells are drawn
# at less than a fifth of their original size.
func _filtered(source: Texture2D) -> Texture2D:
	var image := source.get_image()
	if image.has_mipmaps():
		return source
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

func prepare() -> void:
	giant.prepare()
	gold = load("res://images/atlases/relic_atlas.sprites/golden_pearl.tres")
	queue_redraw()

func snap() -> void:
	if animated:
		bite_age = 0.0

func _process(delta: float) -> void:
	var target := 1.0 if treasure else 0.0
	var focus := 1.0 if playing else 0.0
	if not animated and reveal == target and inset == focus and bite_age >= 1.0:
		return
	bite_age = minf(bite_age + delta, 1.0) if animated else 1.0
	inset = move_toward(inset, focus, delta * 3.2 if animated else 1.0)
	var progress := smoothstep(0.0, 1.0, inset)
	# Ease toward the piling when the board covers the far end of the bank.
	scale = Vector2.ONE * (1.0 - 0.24 * progress)
	position = Vector2(-19, 189) * progress
	phase += delta if animated else 0.0
	reveal = move_toward(reveal, target, delta * 1.55 if animated else 1.0)
	var reach := smoothstep(0.0,1.0,reveal)
	var rest := lerpf(8.4, 31.5, reach) + 0.72 * sin(phase * 1.15)
	var close := smoothstep(0.10, 0.19, bite_age) * (1.0 - smoothstep(0.26, 0.64, bite_age))
	var pull := 5.0 * smoothstep(0.0, 0.10, bite_age) * (1.0 - smoothstep(0.10, 0.19, bite_age))
	giant.pose(lerpf(rest + pull, 0.35, close), reach, phase, taken)
	queue_redraw()

func _draw() -> void:
	_clam(Vector2(793, 514), -0.14, 0.13, Color("99c0bc"))
	draw_set_transform(Vector2(206, 660), -0.03, Vector2(0.98, 1.0))
	_contact()
	_foam(Color.WHITE)
	_clam(Vector2(232, 811), -0.32, 0.025, Color("c8d0d7"))
	_clam(Vector2(291, 849), 0.16, 0.15, Color("ae9fbc"))
	for p in [Vector2(433, 860), Vector2(638, 822), Vector2(569, 898), Vector2(739, 724), Vector2(82, 719)]:
		_bead(p)

func _clam(at: Vector2, factor: float, tilt: float, tint: Color) -> void:
	draw_set_transform(at, tilt, Vector2(factor, absf(factor) * 0.82))
	_contact()
	draw_texture(base, -FOOT, tint)
	draw_texture(lid, -HINGE, tint)
	_foam(tint)

func _contact() -> void:
	# The submerged silhouette is longer to the left, opposite the lit rim.
	_poly([-148,88, -37,47, 91,25, 374,48, 488,96, 427,155, 194,195, 48,165, -46,175], Color("100d1c99"))
	_poly([-37,79, 43,46, 352,81, 494,103, 437,142, 258,173, 74,149], Color("070717ce"))
	_poly([-29,74, 14,36, 149,40, 102,50, 28,47, -7,73, 40,94], Color("55877c91"))

func _foam(tint: Color) -> void:
	# Thin wedges overlap the foot to seat the shell in the water.
	_poly([34,107, 89,108, 142,129, 227,135, 279,150, 352,129, 422,115, 489,74,
		500,70, 480,98, 427,126, 390,138, 351,139, 315,157, 240,153, 170,160, 91,127], Color("263e44"))
	_poly([95,116, 148,128, 215,132, 269,147, 307,141, 355,127, 411,114, 460,93,
		421,122, 356,134, 303,151, 237,150, 195,139, 134,135], WATER * tint)
	_poly([480,86, 500,65, 531,59, 505,70, 509,76, 468,103], Color("a6e7cb") * tint)
	_poly([247,178, 319,173, 408,142, 460,141, 535,113, 485,142, 451,148, 405,152, 322,178], Color("56ab99ac"))
	_poly([46,147, 107,154, 143,167, 162,172, 105,160], Color("558778a0"))
	draw_set_transform(Vector2.ZERO)

func _bead(at: Vector2) -> void:
	draw_set_transform(at + Vector2(0,sin(phase*1.23+at.x)), 0)
	_poly([-24,8, -8,2, 11,3, 24,1, 14,9, -8,12], Color("181821"))
	if gold:
		draw_texture_rect(gold, Rect2(-9,-9,18,18), false)
	else:
		draw_circle(Vector2.ZERO, 7, Color("ffcc54"))
	_poly([-15,4, 1,5, 14,1, 8,6, -5,8], Color("93bd99"))
	draw_set_transform(Vector2.ZERO)

func _poly(points: PackedFloat32Array, color: Color) -> void:
	var polygon := PackedVector2Array()
	for i in range(0, points.size(), 2):
		polygon.append(Vector2(points[i], points[i+1]))
	draw_colored_polygon(polygon, color)
