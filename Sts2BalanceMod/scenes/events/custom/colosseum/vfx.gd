extends Node2D

@onready var arena: Sprite2D = $Illustration/Sunlight
@onready var gate: ColorRect = $Illustration/Portcullis
@onready var sand: Sprite2D = $Illustration/GroundDust
@onready var crowd := $Illustration/Crowd
@onready var paper := $Illustration/Celebration
@onready var dust: GPUParticles2D = $Illustration/Dust
@onready var shade: ColorRect = $Illustration/CaptionShadow
@onready var stands: AudioStreamPlayer = $Stands
@onready var ovation: AudioStreamPlayer = $Ovation
@onready var jeers: AudioStreamPlayer = $Jeers
@onready var triumph: AudioStreamPlayer = $Triumph

var victories := 0
var retreating := false
var charge := -1.0
var age := 0.0
var pace := 1.0
var distance := 0.0
var ambient_gain := 1.0
var cheer_gain := 1.0
var wind_rng := RandomNumberGenerator.new()
var gust_age := 0.55
var gust_length := 3.75
var gust_peak := 0.97

func _ready() -> void:
	(stands.stream as AudioStreamOggVorbis).loop = true
	var layout := get_parent().get_parent()
	if layout:
		paper.caption = layout.get_node_or_null("VBoxContainer/EventDescription")
	set_process(false)

func _wind(delta: float) -> void:
	# A lull separates fronts. The airborne grains take longer to settle than the sand.
	gust_age += delta
	if gust_age >= gust_length:
		gust_age = -wind_rng.randf_range(0.7, 2.9)
		gust_length = wind_rng.randf_range(2.8, 5.6)
		gust_peak = wind_rng.randf_range(0.58, 1.0)
	var phase := clampf(gust_age / gust_length, 0.0, 1.0)
	var emission := smoothstep(0.0, 0.25, phase) * (1.0 - smoothstep(0.38, 0.78, phase))
	dust.amount_ratio = 0.07 + 0.93 * gust_peak * emission
	dust.self_modulate.a = 0.36 + 0.64 * gust_peak * sin(PI * phase)
	sand.set_instance_shader_parameter("front_phase", phase)
	sand.set_instance_shader_parameter("front_strength", gust_peak)

func set_mix(ambient: float, cheer: float) -> void:
	ambient_gain = ambient
	cheer_gain = cheer

func enter_arena(wins: int, fast := false) -> void:
	victories = wins
	retreating = false
	charge = -1.0
	age = 0.0
	distance = 0.0
	pace = 1.6 if fast else 1.0
	paper.start(wins)
	ovation.stop()
	jeers.stop()
	triumph.stop()
	_process(0.0)
	if not stands.playing:
		stands.play()
	if victories == 2:
		triumph.play()
	else:
		ovation.play(0.0 if victories == 1 else 1.1)
	set_process(true)

func begin_fight() -> void:
	charge = 0.0

func flee() -> void:
	if retreating:
		return
	retreating = true
	jeers.volume_linear = 0.55 * cheer_gain
	jeers.play()

func _process(delta: float) -> void:
	_wind(delta)
	age += delta * pace
	distance = move_toward(distance, 1.0 if retreating else 0.0, delta * pace * 0.72)
	var open_time := 2.8 if victories == 1 else 2.0
	var lift := 1.0 if victories == 2 else smoothstep(0.22, open_time, age)
	var rush := 0.0
	if charge >= 0.0:
		charge = minf(1.0, charge + delta * pace / 0.86)
		lift = maxf(lift, smoothstep(0.0, 0.63, charge))
		rush = sin(PI * charge)
	var energy := smoothstep(0.0, 0.6, age) * (1.0 - smoothstep(1.5, 5.8, age))
	if victories == 2:
		energy = smoothstep(0.0, 0.38, age) * (1.0 - smoothstep(3.6, 8.7, age)) * (1.26 + 0.21 * sin(age * 4.2))
	var cheer := maxf(rush, energy * (0.43 if victories == 0 else 1.0)) * (1.0 - distance)
	gate.set_instance_shader_parameter("lift", lift)
	sand.set_instance_shader_parameter("gate_dust", sin(lift * PI))
	sand.set_instance_shader_parameter("rush", rush)
	sand.set_instance_shader_parameter("retreat", distance)
	arena.set_instance_shader_parameter("cheers", cheer)
	arena.set_instance_shader_parameter("retreat", distance)
	crowd.cheers = cheer
	paper.time += delta
	paper.burst += delta * pace
	paper.density = 1.0 - smoothstep(0.0, 0.23, distance)
	if victories > 0:
		paper.queue_redraw()
	var audible := (1.0 - distance) * (1.0 - distance)
	stands.volume_linear = ambient_gain * lerpf(0.035, 0.29 + rush * 0.18, audible) * smoothstep(0.0, 0.55, age)
	ovation.volume_linear = cheer_gain * (0.45 if victories == 1 else 0.19) * (1.0 - smoothstep(0.0, 0.15, distance))
	triumph.volume_linear = cheer_gain * 0.53
	jeers.volume_linear = cheer_gain * 0.55
	if distance >= 0.15 and ovation.playing:
		ovation.stop()
