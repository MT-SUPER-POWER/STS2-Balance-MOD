extends Node2D

# One perspective scene straddles the Spine actor. Cut it at world Z=0
# so the front and back portions of a single flowing veil can be on opposite
# sides of the actor at once. Both cameras share the very same World3D.
const COMPOSITE := preload("edge.gdshader")
const SCREEN := Vector2i(1920,1080)
const DISTANCE := 1060.0
const MID := 184.0

var space := World3D.new()
var views: Array[SubViewport] = []
var stage: Node3D
var cameras: Array[Camera3D] = []
var screens: Array[Sprite2D] = []
var last_rect := Rect2()

func _ready() -> void:
	var material_2d := ShaderMaterial.new()
	material_2d.shader = COMPOSITE
	for front in [false,true]:
		var viewport := SubViewport.new()
		viewport.size = SCREEN
		viewport.transparent_bg = true
		viewport.world_3d = space
		viewport.msaa_3d = Viewport.MSAA_2X
		viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		add_child(viewport)
		views.append(viewport)

		var camera := Camera3D.new()
		camera.position = Vector3(0,MID,DISTANCE)
		viewport.add_child(camera)
		cameras.append(camera)

		var sprite := Sprite2D.new()
		sprite.centered = false
		sprite.z_index = 4 if front else 0
		screens.append(sprite)
		sprite.material = material_2d
		sprite.texture = viewport.get_texture()
		add_child(sprite)

	stage = Node3D.new()
	views[0].add_child(stage)

# Fit to the live HUD, even while zooming on the actor. A card will project to
# the exact same screen pixel as its original pile and destination card holder.
func fit(top_left: Vector2) -> void:
	var rect := Rect2(to_local(top_left),Vector2(SCREEN)/global_scale)
	if rect.is_equal_approx(last_rect):
		return
	last_rect = rect
	var center := rect.get_center()
	for i in 2:
		var near_plane := 490.0 if i==1 else DISTANCE
		var far_plane := DISTANCE if i==1 else 1760.0
		var factor := near_plane/DISTANCE
		var offset := Vector2(center.x,-center.y-MID)
		cameras[i].set_frustum(rect.size.y*factor,offset*factor,near_plane,far_plane)
		screens[i].position = rect.position
		screens[i].scale = rect.size/Vector2(SCREEN)

func fit_viewport() -> void:
	var vp := get_viewport()
	if vp == null:
		return
	var vr := vp.get_visible_rect()
	var tl := to_local(vr.position)
	var br := to_local(vr.end)
	var rect := Rect2(tl, br - tl).abs()
	if rect.size.x <= 1.0 or rect.size.y <= 1.0:
		return
	var target_size := Vector2i(clampi(roundi(1080.0 * rect.size.x / rect.size.y), 640, 3840), 1080)
	var size_changed := views[0].size != target_size
	if rect.is_equal_approx(last_rect) and not size_changed:
		return
	last_rect = rect
	var center := rect.get_center()
	for i in 2:
		if size_changed:
			views[i].size = target_size
		var near_plane := 490.0 if i==1 else DISTANCE
		var far_plane := DISTANCE if i==1 else 1760.0
		var factor := near_plane/DISTANCE
		var offset := Vector2(center.x,-center.y-MID)
		cameras[i].set_frustum(rect.size.y*factor,offset*factor,near_plane,far_plane)
		screens[i].position = rect.position
		screens[i].scale = rect.size/Vector2(target_size)

func point_at(global_point: Vector2, depth: float) -> Vector3:
	return unproject(to_local(global_point),depth)

static func unproject(p: Vector2, depth: float) -> Vector3:
	var k := (DISTANCE-depth)/DISTANCE
	return Vector3(p.x*k,MID+(-p.y-MID)*k,depth)

func redraw(active: bool) -> void:
	visible = active
	for screen in screens:
		screen.visible = active
	if active:
		for viewport in views:
			viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

static func project(p: Vector3) -> Vector2:
	var k := DISTANCE/(DISTANCE-p.z)
	return Vector2(k*p.x,-MID-(p.y-MID)*k)
