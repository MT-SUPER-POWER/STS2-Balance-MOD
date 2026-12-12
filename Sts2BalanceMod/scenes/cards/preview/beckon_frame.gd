extends Node2D

const EyeShader := preload("beckon_eye.gdshader")
const TideShader := preload("beckon_tide.gdshader")
const EYE := Vector2(-5.5, -87.25)
const SEA := Color("031c27")
const JADE := Color("24866e")
const MINT := Color("67e3d9")
const AMBER := Color("ffbc39")
const SOULS := 8

# Trace the curled turquoise spirit on the right of the source illustration.
# Its head follows the tangent of the current, its tail follows earlier points.
const HOOK := [
	Vector2(856,141), Vector2(884,144), Vector2(886,197), Vector2(917,222),
	Vector2(945,197), Vector2(970,153), Vector2(979,189), Vector2(977,231),
	Vector2(960,266), Vector2(942,288), Vector2(912,305), Vector2(862,297),
	Vector2(829,263), Vector2(820,221), Vector2(835,177)
]
var body := PackedVector2Array()
var tex_coords := PackedVector2Array()
var rim := Curve2D.new()
var size_along := 0.0
var gates := Vector2.ZERO
var eye := ShaderMaterial.new()
var tide := ShaderMaterial.new()
var surface: TextureRect
var original: Texture2D
var artwork: Texture2D
var bubble: Texture2D
var light: Texture2D
var star: Texture2D
var halo := Node2D.new()
var clock := 0.0
var focus := Vector2.ZERO
var heartbeat := 0.0
var flare := 0.0
var draw_in := 0.0
var release := 0.0
var inhale_age := -1.0
var presence := 1.0
var aperture := 1.0
var pupil := EYE

func bind(portrait: TextureRect) -> void:
	surface = portrait
	original = portrait.texture
	artwork = load("res://images/packed/card_portraits/status/beckon.png")
	bubble = load("res://images/vfx/bubble_particle.png")
	light = load("res://images/vfx/light.png")
	star = load("res://images/vfx/common/common_clean_flare_1.png")
	eye.shader = EyeShader
	portrait.texture = artwork
	portrait.material = eye
	tide.shader = TideShader
	tide.set_shader_parameter("waves", load("res://images/vfx/monsters/soul_fysh/beckonwave.png"))
	tide.set_shader_parameter("tide", load("res://images/vfx/water_texture.png"))
	tide.set_shader_parameter("mist", load("res://images/vfx/noise_cloud_seamless.png"))
	var water := ColorRect.new()
	water.position = Vector2(-201, -262)
	water.size = Vector2(402, 524)
	water.mouse_filter = Control.MOUSE_FILTER_IGNORE
	water.material = tide
	water.show_behind_parent = true
	add_child(water)
	var additive := CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	halo.material = additive
	halo.draw.connect(_shine)
	add_child(halo)
	for p: Vector2 in HOOK:
		body.append(Vector2(p.y - 230, p.x - 900) * 0.18)
		tex_coords.append(p / Vector2(1000,760))
	_build_path()

func _build_path() -> void:
	# Explicit tangents make the turns continuous at the four corners.
	rim.bake_interval = 2.0
	rim.add_point(Vector2(0,202), Vector2(-42,0), Vector2(42,0))
	rim.add_point(Vector2(108,202), Vector2(-28,0), Vector2(25,0))
	rim.add_point(Vector2(144,157), Vector2(0,27), Vector2(0,-70))
	rim.add_point(Vector2(144,-160), Vector2(0,70), Vector2(0,-27))
	rim.add_point(Vector2(108,-202), Vector2(25,0), Vector2(-63,0))
	rim.add_point(Vector2(-108,-202), Vector2(63,0), Vector2(-25,0))
	rim.add_point(Vector2(-144,-160), Vector2(0,-27), Vector2(0,70))
	rim.add_point(Vector2(-144,157), Vector2(0,-70), Vector2(0,27))
	rim.add_point(Vector2(-108,202), Vector2(-25,0), Vector2(28,0))
	rim.add_point(Vector2(0,202), Vector2(-42,0), Vector2(42,0))
	size_along = rim.get_baked_length()
	gates = Vector2(rim.get_closest_offset(Vector2(-144,-79)), rim.get_closest_offset(Vector2(144,-79)))

func pose(time: float, aim: Vector2, played: bool, held: bool, age: float, enabled: bool) -> void:
	if visible != enabled or (surface.material == eye) != enabled:
		visible = enabled
		surface.material = eye if enabled else null
		surface.texture = artwork if enabled else original
	if not enabled:
		return
	clock = time
	# Match the 0.25 s swell and 0.5 s fall of NSoulFyshVfx.StartBeckon/EndBeckon.
	var beat := fposmod(clock + 0.4, 2.36)
	var rise := 1.0 - pow(1.0 - clampf(beat / 0.25, 0, 1), 2)
	var fall := 1.0 - pow(clampf((beat - 0.25) / 0.50, 0, 1), 2)
	heartbeat = 0.3 + 0.7 * rise * fall
	var blink_age := fposmod(clock, 5.68)
	var lid := smoothstep(2.84, 2.98, blink_age) * (1.0 - smoothstep(3.02,3.26,blink_age))
	var return_amount := smoothstep(1.58,2.36,age) if held or played else 0.0
	release = smoothstep(0.02,0.78,age) * (1.0 - return_amount) if played else 0.0
	inhale_age = age if held and age < 1.58 else -1.0
	draw_in = smoothstep(0.01,0.96,age) * (1.0 - return_amount) if held else 0.0
	presence = 1.0 - smoothstep(0.85, 1.12, age) + return_amount if held else 1.0 - release
	flare = smoothstep(0.83,1.02,age) * (1.0 - smoothstep(1.02,1.49,age)) if held else 0.0
	if played:
		lid = smoothstep(0.02, 0.34, age) * (1.0 - return_amount)
	elif held:
		lid = 0.49 * smoothstep(0.04,0.53,age) * (1.0 - smoothstep(0.53,0.82,age))
	aperture = 1.0 - smoothstep(0.28,0.9,lid)
	focus = aim * (1.0 - draw_in) * (1.0 - flare)
	pupil = EYE + focus * Vector2(13.75, 6.5)
	eye.set_shader_parameter("phase", time)
	eye.set_shader_parameter("gaze", focus)
	eye.set_shader_parameter("heartbeat", heartbeat)
	eye.set_shader_parameter("blink", lid)
	eye.set_shader_parameter("flare", flare)
	eye.set_shader_parameter("released", release)
	tide.set_shader_parameter("phase", time)
	tide.set_shader_parameter("heartbeat", heartbeat)
	tide.set_shader_parameter("pull", draw_in * (1.0 - smoothstep(0.97, 1.59, age)))
	tide.set_shader_parameter("flare", flare)
	tide.set_shader_parameter("released", release)
	tide.set_shader_parameter("undertow", (age - 0.94) / 0.69 if held else -1.0)
	queue_redraw()
	halo.queue_redraw()

func _current(distance: float, drift: float) -> Vector2:
	var point := rim.sample_baked_with_rotation(fposmod(distance, size_along), true)
	return point.origin + point.y * drift

func _distance(index: int, time: float) -> float:
	return size_along * index / SOULS + 39 * sin(2.4 * index) + 96 * time - 10 * cos(time * 2.66)

func _soul_pos(index: int, depth: float) -> Vector2:
	var seed := 2.4 * index
	var s := _distance(index, clock)
	var d := s - depth * (83.0 + 19.0 * sin(seed))
	var drift := 2.8 + (6.7 + depth * 4.0) * sin(clock * 4.1 - depth * 6.5 + seed)
	var p := _current(d, drift)
	if inhale_age >= 0:
		# Pick a route once, at turn end. Slide around the edge first, then spiral
		# into the eye at staggered intervals without crossing the rules text.
		var origin := _distance(index, clock - inhale_age)
		var side := signf(_current(origin, 0).x)
		var gate := gates.x if side < 0 else gates.y
		var delta := fposmod(gate - origin + size_along * 0.5, size_along) - size_along * 0.5
		var wait := 0.03 + 0.043 * (index * 3 % SOULS)
		var travel := inhale_age - depth * 0.20 - wait
		var bend := smoothstep(0.0,0.43,travel)
		var dive := smoothstep(0.34,0.70,travel)
		p = _current(lerpf(d, origin + delta, bend), drift * (1 - bend))
		var curve := Vector2(-side * 9, 46.0 * sin(seed + 1.0))
		p = p.lerp(pupil, dive) + curve * sin(PI * dive)
	elif release > 0:
		p += p.normalized() * release * 71.0
	# Leave room for the wider head of each spirit beside multi-line text.
	var text_band := smoothstep(9.0, 36.0, p.y) * (1.0 - smoothstep(169.0, 196.0, p.y))
	p.x += 4.6 * signf(p.x) * text_band
	return p

func _draw() -> void:
	if presence <= 0.012:
		return
	for j in 31:
		var life := fposmod(clock * (0.34 + 0.09 * sin(j)) + j * 0.618, 1.0)
		var x := 148 + sin(j * 1.1 + life * 7) * 13
		var pos := Vector2(x if j % 2 else -x, 193 - life * 377)
		var radius := (1.5 + 2.8 * (1 + cos(j * 4.83))) * (0.3 + life)
		draw_texture_rect(bubble, Rect2(pos - Vector2.ONE * radius, Vector2.ONE * radius * 2), false, Color(0.63,1,0.94,sin(life*PI) * presence))
	for i in SOULS:
		_swim(i, presence)

func _swim(i: int, alpha: float) -> void:
	var head := _soul_pos(i, 0.0)
	var distance_to_eye := head.distance_to(pupil)
	alpha *= smoothstep(3.0,22.0,distance_to_eye)
	if alpha < 0.01:
		return
	var course := (head - _soul_pos(i,0.09)).angle()
	var size := (0.90 + 0.19 * sin(i * 1.74) + 0.07 * heartbeat) * (1.0 - 0.28 * draw_in)
	var spine := PackedVector2Array()
	for j in 14:
		spine.append(_soul_pos(i, (j + 0.9) / 14.0))
	var verts := PackedVector2Array()
	var shades := PackedColorArray()
	var faces := PackedInt32Array()
	for j in spine.size():
		var t := j / float(spine.size() - 1)
		var direction := (spine[maxi(j-1,0)] - spine[mini(j+1,spine.size()-1)]).normalized()
		var cross := Vector2(-direction.y, direction.x)
		var p := spine[j] - cross * (1.0 - t) * size * 9
		var r := cross * (1.0 - t) * (5.5 + 1.1 * sin(clock * 5.0 - t * 11 + i)) * size
		verts.append(p - r)
		verts.append(p + r)
		shades.append(Color(SEA.lerp(JADE, 0.63), alpha * (1 - t)))
		shades.append(Color(JADE.lerp(MINT, 0.26 + heartbeat * 0.45), alpha * (1 - t)))
		if j:
			var k := (j-1)*2
			faces.append_array([k,k+1,k+2,k+1,k+3,k+2])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), faces, verts, shades)
	draw_set_transform(head, course, Vector2.ONE * size)
	draw_polyline(body, Color(SEA, alpha), 3.8, true)
	draw_polygon(body, [Color(1.0 + heartbeat * 0.25,1.02 + heartbeat * 0.36,1.07 + heartbeat * 0.33,alpha)], tex_coords, artwork)
	draw_set_transform(Vector2.ZERO)

func _shine() -> void:
	var core := 0.08 + 0.16 * heartbeat + 0.28 * flare
	var brightness := core * aperture * (1.0 - release)
	var size := Vector2(170,135) * (0.8 + 0.74 * flare)
	halo.draw_texture_rect(light, Rect2(pupil - size * 0.5, size), false, Color(AMBER,brightness))
	if flare > 0.0:
		var rays := Vector2(265,92) * flare
		halo.draw_texture_rect(star, Rect2(pupil - rays * 0.5,rays),false,Color(1.0,0.83,0.49,0.40*flare))
	if presence > 0.01:
		for j in SOULS:
			var p := _soul_pos(j,0)
			var strength := 0.26 + 0.23 * sin(j * 2.1 + clock * 3.2)
			strength *= smoothstep(0, 45, p.distance_to(pupil))
			halo.draw_texture_rect(light, Rect2(p - Vector2(36,36),Vector2(72,72)),false,Color(MINT,strength * presence))
