extends Node2D

# Use the Queen's actual Bound scene as a visual layer only, never apply Bound.
const LINKS := preload("bound_links.gdshader")
const SEAL := preload("normality_seal.gdshader")
var links := ShaderMaterial.new()
var clasp := ShaderMaterial.new()
var border: TextureRect
var glow: TextureRect
var stamp := Sprite2D.new()
var count := 0

func _ready() -> void:
	var queen: Control = load("res://scenes/cards/overlays/afflictions/bound.tscn").instantiate()
	queen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(queen)
	var effect := queen.get_child(0)
	border = effect.get_node("card_mask/border")
	glow = effect.get_node("card_mask/card_glow")
	effect.get_node("card_mask/card_vignette").self_modulate = Color("25083b83")
	var sparks: GPUParticles2D = effect.get_node("card_mask/vfx_common_specks")
	sparks.local_coords = true
	sparks.self_modulate = Color("ffbc64")
	var strands: TextureRect = effect.get_node("vfx_container/main")
	links.shader = LINKS
	strands.material = links
	strands.self_modulate = Color.WHITE
	strands.scale = Vector2.ONE * 1.20
	clasp.shader = SEAL
	stamp.material = clasp
	stamp.texture = load("res://images/packed/timeline/epoch_slot_locked.png")
	clasp.set_shader_parameter("seal_art", strands.texture)
	stamp.scale = Vector2(258, 152) / stamp.texture.get_size()
	stamp.position = Vector2(0, -67)
	add_child(stamp)

func pose(time: float, plays: int, age: float) -> void:
	count = clampi(plays, 0, 3)
	var close := smoothstep(0.0, 0.36, age)
	var free := 1.0 - smoothstep(0.0, 0.43, age)
	var progress := Vector3.ZERO
	for i in 3:
		if count == 0:
			progress[i] = 1.0 - smoothstep(0.07 * (2 - i), 0.31 + 0.07 * (2 - i), age)
		elif i < count - 1:
			progress[i] = 1.0
		elif i == count - 1:
			progress[i] = close
	var hit := sin(age * 26.0 - 2.0) * free
	var flash := 1.0 - smoothstep(0.0, 0.17, abs(age - 0.29))
	var pulse := 0.5 + 0.5 * sin(time * 3.1)
	var sealed := progress.z * (0.7 + 0.3 * pulse)
	border.self_modulate = Color("743dbece").lerp(Color("9c2449de"), sealed)
	glow.self_modulate = Color("af63ffe6").lerp(Color("ff6553ea"), sealed)
	glow.self_modulate.a = 0.52 + 0.23 * pulse + 0.24 * flash
	links.set_shader_parameter("phase", time)
	links.set_shader_parameter("catch_amount", progress)
	links.set_shader_parameter("hit", hit)
	links.set_shader_parameter("sealed", sealed)
	stamp.visible = progress.x > 0.0
	if stamp.visible:
		clasp.set_shader_parameter("phase", time)
		clasp.set_shader_parameter("catch_amount", progress)
		clasp.set_shader_parameter("flash", flash)
		stamp.rotation = hit * 0.032
