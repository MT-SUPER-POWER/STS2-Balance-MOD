@tool
extends SubViewportContainer

@export var surface: ShaderMaterial
@export var parchment: ShaderMaterial
@export var leather: StandardMaterial3D
@onready var book: Node3D = $Stage/Rig/BookLayer/Book
@onready var binding: Node3D = book.find_child("Grimoire", true, false)
@onready var spine: MeshInstance3D = book.find_child("RoundedSpine", true, false)
@onready var cover: Node3D = book.find_child("FrontBinding", true, false)
@onready var leaf: MeshInstance3D = book.find_child("TurningLeaf", true, false)
var meshes: Array[Node] = []
var turning: Tween
const COVERS := ["Necronomicon", "Enchiridion", "NilrysCodex"]

func select_cover(relic: String) -> void:
	var index := COVERS.find(relic)
	if index < 0:
		# Leaving and stopping are cosmetic. Never advance the gameplay RNG.
		index = Time.get_ticks_usec() % COVERS.size()
	leather.uv1_offset.x = index / 3.0 + 0.002

func _ready() -> void:
	meshes = $Stage/Rig.find_children("*", "MeshInstance3D", true, false)
	for mesh in meshes:
		if mesh.name == "Leather":
			mesh.material_override = leather
		elif mesh == leaf or mesh.name.begins_with("Parchment"):
			mesh.material_override = parchment
		else:
			mesh.material_override = surface
	leaf.visible = false
	spine.visible = false
	if not Engine.is_editor_hint():
		reset_book()

func reset_book() -> void:
	if turning:
		turning.kill()
	leaf.hide()
	book.show()
	set_instance_shader_parameter("burn", 0.0)
	book.transform = Transform3D.IDENTITY
	_fold(0.0)

func turn_page() -> void:
	if turning:
		turning.kill()
	_bend(0.0)
	leaf.show()
	turning = create_tween()
	turning.tween_method(_bend, 0.0, 1.0, 0.68).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	turning.tween_callback(leaf.hide)

func _bend(value: float) -> void:
	leaf.set_instance_shader_parameter("progress", value)

func close_book(seconds: float) -> void:
	if turning:
		turning.kill()
	leaf.hide()
	turning = create_tween()
	turning.tween_method(_fold, 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func burn_cover(progress: float) -> void:
	set_instance_shader_parameter("burn", progress)
	if progress >= 1.0:
		book.hide()

func _fold(value: float) -> void:
	cover.rotation.z = -PI * value
	book.position.x = -0.90 * value
	binding.scale.y = 1.0 - 0.25 * value
	binding.position.y = 0.446 - 0.11 * value
	spine.visible = value > 0.54
	spine.scale.y = maxf(0.001, smoothstep(0.54, 1.0, value))
	for mesh in meshes:
		if mesh.name.begins_with("PageBlock") or mesh.name.begins_with("Parchment"):
			mesh.set_instance_shader_parameter("fold", smoothstep(0.55, 1.0, value))

func illuminate(danger: float, glow: float) -> void:
	for mesh in meshes:
		if mesh.material_override == leather:
			continue
		mesh.set_instance_shader_parameter("corruption", danger)
		mesh.set_instance_shader_parameter("energy", glow)
