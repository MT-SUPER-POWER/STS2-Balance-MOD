extends Node2D

const CHOICES := ["JAX", "TRANSFORM", "MUTAGENS"]
const SOUND := ["res://debug_audio/potion_slosh_1.mp3", "res://debug_audio/dark_orb_channel.mp3", "res://debug_audio/potion_slosh_3.mp3"]
const DROP_INTERVAL := 5.8

@onready var light: Sprite2D = $Illustration/Firelight
@onready var serum: ColorRect = $Illustration/Serum
@onready var still: ColorRect = $Illustration/Distiller
@onready var steam: ColorRect = $Illustration/Vapour
@onready var trail := $Illustration/Reaction
@onready var motes: GPUParticles2D = $Illustration/Motes
@onready var simmer: AudioStreamPlayer = $Simmer
@onready var action: AudioStreamPlayer = $Experiment

var can_transform := true
var choice := -1
var hovered := -1
var response := Vector3.ZERO
var clock := 0.0
var liquid_time := 0.0
var elapsed := 0.0
var settling := -1.0
var pace := 1.0
var sounds: Array[AudioStream] = []
var effects_volume := 1.0

func _ready() -> void:
	var layout := get_parent().get_parent()
	var buttons := layout.get_node_or_null("%OptionsContainer") if layout else null
	if buttons:
		buttons.child_entered_tree.connect(_bind_option)
		for button in buttons.get_children():
			_bind_option(button)
	set_volume(1.0, 1.0)

func _bind_option(button: Node) -> void:
	if button is Control:
		button.mouse_entered.connect(_focus.bind(button))
		button.mouse_exited.connect(_blur.bind(button))
		button.focus_entered.connect(_focus.bind(button))
		button.focus_exited.connect(_blur.bind(button))

func _focus(button: Control) -> void:
	if choice == -1 and button.get_parent().get_child_count() == 3:
		var index := button.get_index()
		hovered = -1 if index == 1 and not can_transform else index

func _blur(button: Control) -> void:
	if button.get_index() == hovered:
		hovered = -1

func set_volume(ambience: float, effects: float) -> void:
	simmer.volume_linear = 0.135 * ambience
	effects_volume = effects
	_sync_action_volume()

func _sync_action_volume() -> void:
	action.volume_linear = (0.19 if choice == 1 else 0.42) * effects_volume

func reset() -> void:
	simmer.stop()
	action.stop()
	choice = -1
	hovered = -1
	elapsed = 0.0
	settling = -1.0
	pace = 1.0
	response = Vector3.ZERO
	_update(0.0)

func begin_experiment(key: String, fast := false) -> float:
	choice = CHOICES.find(key)
	pace = 1.85 if fast else 1.0
	hovered = -1
	elapsed = 0.0
	settling = -1.0
	simmer.stop()
	# The relic command handles the sound of obtaining Mutagenic Strength.
	if choice == 0 or choice == 1:
		_load_sounds()
		action.stream = sounds[choice]
		action.pitch_scale = 1.0 if choice == 0 else 0.95
		_sync_action_volume()
		if action.stream:
			action.play()
	return [0.58, 0.67, 0.0][choice] / pace

func finish_transform() -> void:
	settling = 0.0

func _load_sounds() -> void:
	if not sounds.is_empty():
		return
	# F6 mounts the game PCK after this scene has entered the tree.
	for path in SOUND:
		sounds.append(load(path) if ResourceLoader.exists(path) else null)
	simmer.stream = sounds[2]
	simmer.pitch_scale = 0.79

func _process(delta: float) -> void:
	var previous := clock
	clock += delta
	elapsed += delta * pace
	if settling >= 0.0:
		settling += delta * pace
	if choice < 0 and is_visible_in_tree() and floori(clock / DROP_INTERVAL) != floori(previous / DROP_INTERVAL):
		_load_sounds()
		if simmer.stream:
			simmer.play()
	_update(delta * pace)

func _update(delta: float) -> void:
	var target := Vector3.ZERO
	if choice >= 0:
		target[choice] = 1.0 - 0.71 * smoothstep(1.1, 2.75, elapsed)
		if choice == 1:
			target.y = (1.0 - 0.78 * smoothstep(0.0, 1.4, settling)) if settling >= 0.0 else 1.0
	elif hovered >= 0:
		target[hovered] = 0.48
	response = response.move_toward(target, delta * 2.9)
	liquid_time += delta * (1.0 + 3.8 * response.x + 2.2 * response.z)
	var beat := fmod(clock, 6.7)
	var blink := 1.0 - smoothstep(0.02, 0.15, absf(beat - 2.53))
	var drip := smoothstep(0.67, 1.0, fmod(clock, DROP_INTERVAL) / DROP_INTERVAL)
	var vanish := smoothstep(0.71, 2.02, elapsed) if choice == 0 else 0.0
	var dim := 0.0
	if choice == 1:
		dim = smoothstep(0.21, 0.87, elapsed) * (1.0 - smoothstep(0.0, 0.86, settling))
	var drain := smoothstep(0.12, 0.78, elapsed) if choice == 0 or choice == 2 else 0.0
	for surface in [light, serum, still, steam]:
		surface.set_instance_shader_parameter("response", response)
	light.set_instance_shader_parameter("blink", blink)
	light.set_instance_shader_parameter("drop", drip)
	light.set_instance_shader_parameter("vanish", vanish)
	light.set_instance_shader_parameter("dim", dim)
	serum.set_instance_shader_parameter("clock", liquid_time)
	serum.set_instance_shader_parameter("drip", drip)
	serum.set_instance_shader_parameter("activity", clampf(elapsed/0.65,0.0,1.0) if choice >= 0 else 0.0)
	serum.set_instance_shader_parameter("drain", drain)
	serum.set_instance_shader_parameter("fade", maxf(vanish,dim))
	steam.set_instance_shader_parameter("vanish", vanish)
	steam.set_instance_shader_parameter("dim", dim)
	motes.modulate.a = 1.0 - dim
	trail.update_effect(choice if elapsed < 2.0 else -1, elapsed)
