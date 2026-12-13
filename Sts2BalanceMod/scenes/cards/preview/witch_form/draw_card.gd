extends Node3D

# A single card turns in space. Both faces come from Match and Keep's real
# Flip node. The clear margin accommodates the title banner and energy icon.
const Flight := preload("res://Sts2BalanceMod/scenes/cards/witch_form/flight.gd")
const Hand := preload("combat_hand.gd")
const Theatre := preload("res://Sts2BalanceMod/scenes/cards/witch_form/theatre.gd")
const PRINT := preload("draw_card.gdshader")
var bonus := MeshInstance3D.new()
var material := ShaderMaterial.new()

func bind(hand: Hand) -> void:
	var paper := BoxMesh.new()
	paper.size = Vector3(Hand.CARD_SIZE.x,Hand.CARD_SIZE.y,3.2)
	material.shader = PRINT
	material.set_shader_parameter("front",hand.front.get_texture())
	material.set_shader_parameter("back",hand.back.get_texture())
	bonus.material_override = material
	bonus.mesh = paper
	add_child(bonus)

func pose(flight: Flight) -> void:
	var t := flight.draw
	visible = t>=Flight.TAKE and t<Flight.ARRIVE
	if not visible:
		return
	var lift := smoothstep(Flight.TAKE,1.18,t)
	var turn := smoothstep(1.04,1.60,t)
	var land := smoothstep(2.20,Flight.ARRIVE,t)
	var glimmer := Flight.pulse(t,1.60,0.13)
	bonus.position = flight.card_at(t)
	var bank := lerpf(-0.21,0.06,turn)+0.13*sin(lift*PI)
	# Godot's positive 2D angle is clockwise, opposite to the mesh's Z rotation.
	bank = lerpf(bank,-deg_to_rad(Hand.SIX[Hand.BASE].z),land)
	var pitch := 0.21*sin(lift*PI)-0.16*sin(PI*land)
	bonus.rotation = Vector3(pitch,PI*(1.0-turn)+0.34*sin(PI*land),bank)
	var scale_2d := lerpf(0.18,0.82,lift)
	scale_2d = lerpf(scale_2d+0.03*glimmer,0.8,land)
	# The printed front lies 1.6 units ahead of the mesh centre.
	var k := (Theatre.DISTANCE-bonus.position.z)/Theatre.DISTANCE
	var s := scale_2d*k/flight.zoom
	bonus.scale = Vector3.ONE * s/(1.0+1.6*s/(Theatre.DISTANCE-bonus.position.z))
	material.set_shader_parameter("charge",glimmer)
