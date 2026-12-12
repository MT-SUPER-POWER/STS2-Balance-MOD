@tool
extends Node2D

# The plates share one hinge. Drawing the pearl between them lets the shell
# obscure it during the puzzle and reveal it only at the final choice.
const VALVE := preload("valve.svg")
const BASIN := preload("basin.svg")
const HINGE := Vector2(24, 246)
const FOOT := Vector2(24, 76)
const INK := Color("050c24")
const WATER := Color("93e3ef")
var pearl: Texture2D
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
	pearl = load("res://images/atlases/relic_atlas.sprites/cursed_pearl.tres")
	gold = load("res://images/atlases/relic_atlas.sprites/golden_pearl.tres")
	queue_redraw()

func _process(delta: float) -> void:
	var target := 1.0 if treasure else 0.0
	var focus := 1.0 if playing else 0.0
	if not animated and reveal == target and inset == focus:
		return
	inset = move_toward(inset, focus, delta * 3.2 if animated else 1.0)
	var progress := smoothstep(0.0, 1.0, inset)
	scale = Vector2.ONE * (1.0 - 0.25 * progress)
	position = Vector2(-12, 143) * progress
	phase += delta if animated else 0.0
	reveal = move_toward(reveal, target, delta * 1.55 if animated else 1.0)
	queue_redraw()

func _draw() -> void:
	# Distant shells sit below the surface and take on the water's colour.
	_clam(Vector2(722, 316), -0.19, 0.14, false, Color("8294ba"))
	_clam(Vector2(189, 607), 0.96, -0.018, true, Color.WHITE)
	_clam(Vector2(245, 772), -0.33, -0.04, false, Color("ccd2ea"))
	_clam(Vector2(267, 818), 0.15, 0.21, false, Color("889abb"))
	for p in [Vector2(405, 789), Vector2(662, 781), Vector2(564, 861), Vector2(731, 662), Vector2(110, 590)]:
		_bead(p)

func _clam(at: Vector2, factor: float, tilt: float, main: bool, tint: Color) -> void:
	var stretch := Vector2(factor, absf(factor) * (1.0 if main else 0.82))
	var angle := 0.0
	if main:
		angle = deg_to_rad(-10.0 - 19.0 * smoothstep(0.0, 1.0, reveal) + 0.75 * sin(phase * 1.15))
	draw_set_transform(at, tilt, stretch)
	# The submerged silhouette is longer to the left, opposite the lit rim.
	_poly([-148,88, -37,47, 91,25, 374,48, 488,96, 427,155, 194,195, 48,165, -46,175], Color("07163099"))
	_poly([-37,79, 43,46, 352,81, 494,103, 437,142, 258,173, 74,149], Color("030b23ad"))
	_poly([-29,74, 14,36, 149,40, 102,50, 28,47, -7,73, 40,94], Color("77cfe8b8"))
	if main:
		# Inner mantle stays attached to the hinge as the valve opens.
		var end := Vector2(430, -24).rotated(angle)
		draw_colored_polygon(PackedVector2Array([Vector2(-4, 0), Vector2(193,-48).rotated(angle),
			end, Vector2(364,-18), Vector2(431,-36), Vector2(486,-18), Vector2(390,58), Vector2(125,62)]), INK)
		draw_colored_polygon(PackedVector2Array([Vector2(19,0), Vector2(170,-31).rotated(angle),
			Vector2(328,-28).rotated(angle), Vector2(279,-46), Vector2(352,-22), Vector2(241,19)]), Color("2a1f3f"))
		_poly([56,7, 221,-34, 333,-32, 454,-27, 489,-6, 366,47, 192,38], Color("4d3553"))
		_poly([140,7, 196,-15, 262,-13, 371,-8, 460,-16, 384,13, 335,24, 211,23], Color("845671"))
		_poly([356,2, 430,-8, 483,-18, 454,1, 392,19], Color("d09189"))
		_poly([205,1, 302,-14, 392,-3, 402,10, 309,23, 267,21], Color("21172f"))
		if not taken:
			_dark_pearl(Vector2(321,-34-12*reveal))
	draw_texture(base, -FOOT, tint)
	draw_set_transform(at, tilt + angle, stretch)
	draw_texture(lid, -HINGE, tint)
	draw_set_transform(at, tilt, stretch)
	# Thin wedges overlap the foot to seat the shell in the water.
	_poly([34,107, 89,108, 142,129, 227,135, 279,150, 352,129, 422,115, 489,74,
		500,70, 480,98, 427,126, 390,138, 351,139, 315,157, 240,153, 170,160, 91,127], Color("294f7b"))
	_poly([95,116, 148,128, 215,132, 269,147, 307,141, 355,127, 411,114, 460,93,
		421,122, 356,134, 303,151, 237,150, 195,139, 134,135], WATER * tint)
	_poly([480,86, 500,65, 531,59, 505,70, 509,76, 468,103], Color("c7ffff") * tint)
	var r := 2.0 * sin(phase * 1.3 + at.x)
	draw_set_transform(at + Vector2(0,r), tilt, stretch)
	_poly([247,178, 319,173, 408,142, 460,141, 535,113, 485,142, 451,148, 405,152, 322,178], Color("87dfecac"))
	_poly([46,147, 107,154, 143,167, 162,172, 105,160], Color("72bfdbaf"))
	draw_set_transform(Vector2.ZERO)

func _dark_pearl(p: Vector2) -> void:
	if pearl:
		draw_texture_rect(pearl, Rect2(p-Vector2(73,73),Vector2(146,146)), false, Color("595a87"))
	else:
		draw_circle(p, 68, Color("382952"))
	draw_colored_polygon(PackedVector2Array([p+Vector2(-53,28), p+Vector2(-30,44),
		p+Vector2(7,54),p+Vector2(38,42),p+Vector2(51,23),p+Vector2(42,47),p+Vector2(8,60),p+Vector2(-31,49)]),Color("9a78a6"))
	draw_circle(p + Vector2(19,-38), 7.0, Color("d7c1fc"))
	draw_circle(p + Vector2(31,-31), 3.0, Color("fff1e9"))
	if reveal > 0.1:
		var star := p + Vector2(23,-35)
		var radius := (17 + 6 * sin(phase * 3.4)) * reveal
		var tip := Vector2(0,radius*1.65)
		var side := Vector2(radius,0)
		var arm := Vector2(2,2) * reveal
		draw_colored_polygon(PackedVector2Array([star-tip,star+Vector2(arm.x,-arm.y),
			star+side,star+arm,star+tip,star+Vector2(-arm.x,arm.y),
			star-side,star-arm]), Color("f9efff"))

func _bead(at: Vector2) -> void:
	draw_set_transform(at + Vector2(0,sin(phase*1.23+at.x)), 0)
	_poly([-24,8, -8,2, 11,3, 24,1, 14,9, -8,12], Color("102341"))
	if gold:
		draw_texture_rect(gold, Rect2(-9,-9,18,18), false)
	else:
		draw_circle(Vector2.ZERO, 7, Color("ffcc54"))
	_poly([-15,4, 1,5, 14,1, 8,6, -5,8], Color("b6effb"))
	draw_set_transform(Vector2.ZERO)

func _poly(points: PackedFloat32Array, color: Color) -> void:
	var polygon := PackedVector2Array()
	for i in range(0, points.size(), 2):
		polygon.append(Vector2(points[i], points[i+1]))
	draw_colored_polygon(polygon, color)
