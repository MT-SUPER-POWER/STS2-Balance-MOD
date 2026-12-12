extends RefCounted

# F6 only. Use the user's local Spine runtime and the same encounter markers as combat.
const SPINE := "libspine_godot.windows.template_release.x86_64.dll"
const ENEMIES := ["sentry", "gremlin_nob", "lagavulin"]
const MONSTERS := "res://Sts2BalanceMod/monsters/"
const MARKERS := "res://Sts2BalanceMod/scenes/encounters/dead_adventurer_"
var actor_stub := GDScript.new()
var ready := false

func mount(pack: String, stage: Node2D) -> void:
	if not ClassDB.class_exists("SpineSprite"):
		var path := pack.replace("\\", "/").get_base_dir().path_join(SPINE)
		if pack.is_empty() or OS.get_name() != "Windows" or not FileAccess.file_exists(path):
			return
		var config := ConfigFile.new()
		config.set_value("configuration", "entry_symbol", "spine_godot_library_init")
		config.set_value("configuration", "compatibility_minimum", "4.1")
		config.set_value("libraries", "windows.x86_64", path)
		var binding := "user://adventurer_spine.gdextension"
		if config.save(binding) != OK or GDExtensionManager.load_extension(binding) != GDExtensionManager.LOAD_STATUS_OK:
			return
	actor_stub.source_code = "extends Node2D"
	actor_stub.reload()
	actor_stub.take_over_path("res://src/Core/Nodes/Combat/NCreatureVisuals.cs")
	ready = true
	_spawn("res://scenes/creature_visuals/silent.tscn", stage, Vector2(426, 740), "idle_loop")

func enemies(index: int, host: Node2D) -> void:
	for old in host.get_children():
		old.queue_free()
	if not ready:
		return
	var scene: PackedScene = load(MARKERS + ("sentries" if index == 0 else "single") + ".tscn")
	var formation := scene.instantiate()
	var id: String = ENEMIES[index]
	for marker in formation.get_children():
		var path := MONSTERS + id + "/" + id + ".tscn"
		_spawn(path, host, marker.position, ["idle", "animation", "Idle_2"][index])
	formation.free()

func _spawn(path: String, host: Node2D, position: Vector2, animation: String) -> void:
	var packed := load(path) as PackedScene
	if not packed:
		return
	var actor := packed.instantiate() as Node2D
	actor.position = position
	host.add_child(actor)
	var body: Node2D = actor.get_node("Visuals")
	body.get_animation_state().set_animation(animation, true, 0)
