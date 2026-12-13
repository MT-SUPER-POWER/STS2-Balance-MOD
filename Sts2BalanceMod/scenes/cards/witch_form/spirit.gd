extends Node3D

const Surface := preload("silk.gdshader")
const Flight := preload("flight.gd")
const NAPE := Vector3(0.0,-0.64,0.0)

var index: int
var surface := ShaderMaterial.new()

func setup(mesh: Node3D, id: int) -> void:
	index = id
	surface.shader = Surface
	add_child(mesh)
	# The animated hem leaves the static rest-pose AABB, especially on a dive.
	for piece in mesh.find_children("*","MeshInstance3D",true,false):
		piece.material_override = surface
		piece.extra_cull_margin = 20.0

func pose(flight: Flight) -> void:
	var alpha := flight.opacity(index)
	visible = alpha > 0.01
	if not visible:
		return
	var size := flight.size_of(index)
	var frame := flight.attitude(index)
	var at := flight.position_at(index)
	transform = Transform3D(frame.scaled(Vector3.ONE*size),at)
	var surge := flight.plan.charge(index,flight.lead,flight.attack)
	var hit := Flight.pulse(flight.hurt,0.16+0.03*index,0.13)
	var draw := Flight.pulse(flight.draw,0.92+0.74*flight.draw_role(index),0.32)
	var flare := maxf(maxf(surge,draw),Flight.pulse(flight.cast,0.51+index*0.09,0.22))
	var nape := transform*NAPE
	# Follow the actual past flight curve, not a time-based offset of a flat sprite.
	# During the dive, shorten the time window to avoid stretching across the room.
	var lag := lerpf(1.36,0.48,surge)
	var middle := flight.position_at(index,-lag*0.53)
	var end := flight.position_at(index,-lag)
	var a := flight.path_angle(index,0)
	var wind := Vector3(sin(a),0,-cos(a))*size
	# Let the hem stream past the feet on the near arc instead of folding
	# against the ground. The actual launch path takes over on a fast sweep.
	middle.y = maxf(42.0,at.y-3.59*size+(middle.y-at.y)*0.39)
	end.y = maxf(34.0,at.y-5.07*size+(end.y-at.y)*0.39)
	middle = nape+(middle-nape+wind*0.74).limit_length(size*4.25)
	end = nape+(end-nape+wind*1.52).limit_length(size*7.6)
	var sweep := (flight.position_at(index,-0.10)-at).limit_length(size*1.45)
	var start := nape - frame.y*size*1.52 + sweep*0.42
	start.y = maxf(26.0,start.y)
	# Only the two couriers leave the combat floor to dive into the HUD.
	# Let the train follow the bank rather than clamping it back to the feet.
	var role := flight.draw_role(index)
	if role < 2:
		var t := flight.draw
		var dive := smoothstep(-0.08,0.31,t)*(1.0-smoothstep(0.48,0.92,t))
		if role==1:
			dive = smoothstep(2.40,2.87,t)*(1.0-smoothstep(3.08,3.63,t))
		var direction := 1.0 if role==0 else -1.0
		start = start.lerp(nape-frame.y*size*1.68,dive)
		middle = middle.lerp(nape+Vector3(3.2*direction,2.08,-0.38)*size,dive)
		end = end.lerp(nape+Vector3(5.32*direction,1.28,-0.71)*size,dive)
		if role==0:
			var crossing := smoothstep(0.97,1.32,t)*(1.0-smoothstep(1.97,2.47,t))
			middle.z = lerpf(middle.z,-159.0,crossing)
			end.z = lerpf(end.z,-89.0,crossing)
	var local := transform.affine_inverse()
	surface.set_shader_parameter("knot_one",local*start)
	surface.set_shader_parameter("knot_two",local*middle)
	surface.set_shader_parameter("knot_tip",local*end)
	surface.set_shader_parameter("phase",flight.clock*TAU/Flight.PERIOD*3.0 + index*2.4)
	surface.set_shader_parameter("flare",flare)
	surface.set_shader_parameter("hit",hit)
	surface.set_shader_parameter("presence",alpha)
	surface.set_shader_parameter("distance_fade",smoothstep(-160.0,136.0,at.z))
