@tool
extends SubViewportContainer

@export_group("Blender materials")
@export var exterior: ShaderMaterial
@export var lining: ShaderMaterial
@export var edge: ShaderMaterial
@export var teeth: ShaderMaterial
@export var nacre: ShaderMaterial
@export_group("Pose")
@export_range(-45.0, 45.0, 0.5) var facing := 16.0:
	set(value):
		facing = value
		if is_node_ready():
			$Stage/Body.rotation_degrees.y = value

@onready var upper: MeshInstance3D = $Stage/Body/Upper
@onready var lower: MeshInstance3D = $Stage/Body/Lower
@onready var pearl: MeshInstance3D = $Stage/Body/Pearl
@onready var hinge: MeshInstance3D = $Stage/Body/Hinge

func _ready() -> void:
	$Stage/Body.rotation_degrees.y = facing
	_bind_shell($Stage/Body)
	pearl.material_override = nacre
	pose(8.4, 0.0, 0.0, false)

func _bind_shell(body: Node3D) -> void:
	# Bind by material name so Blender can reorder its slots on export.
	var paint := {"Blue shell": exterior, "Lining": lining, "Rolled rim": edge, "Ivory": teeth}
	for part in ["Upper", "Lower", "Hinge"]:
		var mesh := body.get_node(part) as MeshInstance3D
		for index in mesh.mesh.get_surface_count():
			var key: String = mesh.mesh.surface_get_material(index).resource_name
			if paint.has(key):
				mesh.set_surface_override_material(index, paint[key])
			else:
				push_error("Missing clam surface: " + key)
		mesh.set_instance_shader_parameter("upper_valve", part == "Upper")
		mesh.set_instance_shader_parameter("hinge_fold", part == "Hinge")

func prepare() -> void:
	var gem := load("res://images/atlases/relic_atlas.sprites/cursed_pearl.tres") as AtlasTexture
	nacre.set_shader_parameter("gem", gem.atlas)
	nacre.set_shader_parameter("region", Vector4(gem.region.position.x, gem.region.position.y, gem.region.size.x, gem.region.size.y))
	nacre.set_shader_parameter("use_gem", true)

func pose(angle: float, reveal: float, phase: float, taken: bool) -> void:
	for plate in [upper, lower, hinge]:
		plate.set_instance_shader_parameter("tide_time", phase)
		plate.set_instance_shader_parameter("opening", reveal)
		plate.set_instance_shader_parameter("pearl_light", 0.0 if taken else 1.0)
	upper.rotation_degrees.x = -angle
	hinge.scale.y = 0.48 + sin(deg_to_rad(angle))
	pearl.visible = not taken
	pearl.position.y = -0.07 + reveal * 0.30
	pearl.set_instance_shader_parameter("glint", reveal * (0.72 + 0.28 * sin(phase * 3.4)))
