extends Node2D

# Read installed combat visuals in this F6 process only. The original PackedScenes
# keep their Spine sprites, materials, bone slots and particle nodes.
const GameAssets := preload("res://Sts2BalanceMod/scenes/events/preview/game_assets.gd")
const LIBRARY := "libspine_godot.windows.template_release.x86_64.dll"
const HEROES := ["silent", "ironclad", "defect", "necrobinder", "regent"]
const NAMES := ["静默猎手", "铁甲战士", "故障机器人", "死灵缚者", "储君"]
const ACTS := ["glory", "overgrowth", "hive", "underdocks"]
const ROOMS := ["荣耀", "密林", "巢穴", "暗港"]
const LAYERS := [
	["00_a","01_a","02_b","03_c"],
	["00_a","01_a","02_b","03_a","04_c"],
	["00_a","01_a","02_a","03_a"],
	["00_a","01_a","02_a","03_a","04_b"],
]
const PLAYER := Vector2(-480,200)

var stubs: Array[Script] = []
var background: Control
var foreground: Control
var hero: Node2D
var sprite: Node2D
var monsters: Array[Node2D] = []
var hero_index := 0
var act_index := 0
var lengths := {}
# First contact relative to the start of each built-in attack animation.
const STRIKE_TIME := [0.23,0.28,0.34,0.32,0.39]

func mount() -> bool:
	var pack := GameAssets.find_game_pack()
	if pack.is_empty() or Engine.is_editor_hint():
		return false
	if not ClassDB.class_exists("SpineSprite"):
		if OS.get_name() != "Windows":
			return false
		var library := pack.replace("\\","/").get_base_dir().path_join(LIBRARY)
		if not FileAccess.file_exists(library):
			return false
		var config := ConfigFile.new()
		config.set_value("configuration","entry_symbol","spine_godot_library_init")
		config.set_value("configuration","compatibility_minimum","4.1")
		config.set_value("libraries","windows.x86_64",library)
		var path := "user://witch_form_spine.gdextension"
		if config.save(path) != OK or GDExtensionManager.load_extension(path) != GDExtensionManager.LOAD_STATUS_OK:
			return false
	if not ProjectSettings.load_resource_pack(pack,false):
		return false
	# Combat controllers require a live run. Only substitute those scripts, not the visuals.
	for suffix in ["Rooms/NCombatBackgroundLayer","Combat/NCreatureVisuals","Vfx/NIroncladVfx","Vfx/NDefectVfx","Vfx/NRegentVfx","Vfx/NNecrobinderVfx"]:
		var stub := GDScript.new()
		match suffix.get_slice("/",0):
			"Combat": stub.source_code = "extends Node2D"
			"Rooms": stub.source_code = "extends Control"
			_: stub.source_code = "extends Node"
		stub.reload()
		stub.take_over_path("res://src/Core/Nodes/" + suffix + ".cs")
		stubs.append(stub)
	background = Control.new()
	foreground = Control.new()
	background.position.x = 23.0
	background.z_index = -2
	foreground.position.x = 23.0
	foreground.z_index = 2
	add_child(background)
	add_child(foreground)
	show_act(0)
	show_hero(0)
	for id in ["twig_slime_s","leaf_slime_m"]:
		var monster := spawn(id)
		monster.position = Vector2(244 + 244 * monsters.size(),200)
		var body: Node2D = monster.get_node("Visuals")
		body.get_animation_state().set_animation("idle_loop",true,0)
		monsters.append(body)
	return true

func show_act(index: int) -> void:
	for host in [background,foreground]:
		for layer in host.get_children():
			layer.queue_free()
	act_index = index
	var prefix := "res://scenes/backgrounds/%s/layers/%s_" % [ACTS[index],ACTS[index]]
	for part in LAYERS[index]:
		var layer: PackedScene = load(prefix + "bg_" + part + ".tscn")
		background.add_child(layer.instantiate())
	var front: PackedScene = load(prefix + "fg_a.tscn")
	foreground.add_child(front.instantiate())

func spawn(id: String) -> Node2D:
	var scene: PackedScene = load("res://scenes/creature_visuals/%s.tscn" % id)
	var node: Node2D = scene.instantiate()
	add_child(node)
	var body: Node2D = node.get_node("Visuals")
	body.set_update_mode(ClassDB.class_get_integer_constant("SpineConstant","UpdateMode_Manual"))
	return node

func show_hero(index: int) -> void:
	if hero:
		hero.queue_free()
	hero_index = index
	hero = spawn(HEROES[index])
	hero.position = PLAYER
	sprite = hero.get_node("Visuals")
	if HEROES[index] == "ironclad":
		sprite.get_node("EyeSlot/EyeFire").hide()
	var state: Object = sprite.get_animation_state()
	for clip in ["cast","attack","hurt"]:
		state.clear_tracks()
		state.set_animation(clip,false,0)
		lengths[clip] = state.get_current(0).get_animation_end()
	sprite.set_meta("clip","")

func camera(center: Vector2, zoomed: bool, tracking := 0.0, compare := false, drawing := 0.0, wide := false) -> void:
	if not zoomed:
		scale = Vector2.ONE
		position = center
		return
	var magnification := 1.28 if compare else 1.45
	if wide:
		magnification = lerpf(magnification,0.95 if compare else 1.17,tracking)
	scale = Vector2.ONE * magnification
	var shift := Vector2(-257-365*tracking-56*drawing,216) if compare else Vector2(-410*tracking-220*drawing,224)
	position = center+shift-PLAYER*scale

func animate(body: Node2D, clip: String, time: float) -> void:
	var state: Object = body.get_animation_state()
	if body.get_meta("clip","") != clip:
		state.clear_tracks()
		body.get_skeleton().set_to_setup_pose()
		state.set_animation(clip,clip=="idle_loop",0)
		body.set_meta("clip",clip)
	state.get_current(0).set_track_time(maxf(0,time))
	body.update_skeleton(0.0)

func sample(time: float, cast: float, attack: float, hurt: float, effect: Node2D) -> String:
	var plan = effect.flight.plan
	plan.delay = STRIKE_TIME[hero_index]
	for index in monsters.size():
		var pos: Vector2 = effect.to_local(monsters[index].get_parent().global_position)
		plan.targets[index] = Vector3(pos.x,(39.0 if index==0 else 68.0)-pos.y,0.0)
	var local_attack: float = plan.hero_time(attack,lengths.attack)
	var clip := "idle_loop"
	var t := time
	if cast >= 0.0 and cast < lengths.cast:
		clip = "cast"
		t = cast
	elif local_attack>=0.0 and local_attack<lengths.attack:
		clip = "attack"
		t = local_attack
	elif hurt >= 0.0 and hurt < lengths.hurt:
		clip = "hurt"
		t = hurt
	animate(sprite,clip,t)
	for i in monsters.size():
		var impact: float = plan.last_impact(attack,i)
		if impact>=0.0 and impact<(0.57 if i==0 else 0.7):
			animate(monsters[i],"hurt",impact)
		elif i==0 and hurt>=-0.48 and hurt<0.25:
			animate(monsters[i],"attack",hurt+0.48)
		else:
			animate(monsters[i],"idle_loop",time+i*0.8)
	return clip
