extends Node2D

signal gold_chime(size: int, gain: float)

# Colours follow the event's existing page and option keys.
const PALETTES := {
	"INITIAL": [Color("ff5a12"), Color("ffe27c"), 0.0, 1.0],
	"FIGHT": [Color("fb1821"), Color("ffbe52"), 0.82, 1.32],
	"POST_FIRST": [Color("ca2948"), Color("ff9556"), 0.72, 0.58],
	"CONTINUE_FIGHT": [Color("e9043c"), Color("ffe39c"), 0.94, 1.46],
	"LEAVE_AFTER_FIRST": [Color("b74179"), Color("ffb799"), 0.79, 0.29],
	"UPGRADE": [Color("ae4de8"), Color("ffe9ff"), 0.94, 1.06],
	"GOLD": [Color("ff9917"), Color("fff199"), 0.78, 1.09],
	"HEAL": [Color("1ba592"), Color("c0ffe0"), 0.95, 0.93],
}
const EYE_LIGHTS := [
	Vector2(109, 362), Vector2(211, 541), Vector2(342, 231), Vector2(437, 164),
	Vector2(670, 123), Vector2(691, 226), Vector2(765, 427), Vector2(820, 374), Vector2(923, 228),
]
@export var halo: Texture2D
@onready var vision: Sprite2D = $Illustration/Firelight
@onready var shadows: Node2D = $Illustration/Whispers
@onready var mark: Sprite2D = $Illustration/MarkOfTheBloom
@onready var sparks := $Illustration/Sparks
@onready var shards := $Illustration/Embers
@onready var gold := $Illustration/Gold
@onready var wind: AudioStreamPlayer = $Wind
@onready var chime: AudioStreamPlayer = $Resonance
@onready var rush: AudioStreamPlayer = $Rush
var state := "INITIAL"
var age := 0.0
var clock := 0.0
var pace := 1.0
var intensity := 1.0

func _ready() -> void:
	for point in EYE_LIGHTS:
		var light := Sprite2D.new()
		light.texture = halo
		light.position = point
		light.use_parent_material = true
		shadows.add_child(light)
	_update_light()

func show_vision(choice: String, volume := 1.0, fast := false) -> void:
	state = choice
	age = 0.0
	pace = 1.75 if fast else 1.0
	var palette: Array = PALETTES[state]
	var flame: Color = palette[0]
	var core: Color = palette[1]
	vision.set_instance_shader_parameter("flame", Vector3(flame.r, flame.g, flame.b))
	vision.set_instance_shader_parameter("core", Vector3(core.r, core.g, core.b))
	vision.set_instance_shader_parameter("shift", palette[2])
	for layer in [sparks, shards]:
		layer.hue = flame
		layer.core = core
		layer.choice = state
	chime.stop()
	rush.stop()
	gold.stop()
	if state == "INITIAL" or state == "POST_FIRST":
		intensity = palette[3]
		wind.volume_linear = 0.36 * volume
		wind.play()
	elif state == "FIGHT" or state == "CONTINUE_FIGHT":
		rush.volume_linear = 0.8 * volume
		rush.pitch_scale = 0.87 if state == "CONTINUE_FIGHT" else 1.0
		rush.play()
	elif state == "GOLD":
		gold.play()
	elif state == "UPGRADE" or state == "HEAL":
		chime.pitch_scale = 1.0 if state == "UPGRADE" else 1.125
		chime.volume_linear = 0.62 * volume
		chime.play()
	_update_light()

func _process(delta: float) -> void:
	clock += delta
	var previous := age
	age += delta * pace
	if state == "GOLD":
		gold.advance(age)
		# GainGold plays the opening chime. Taper off as the last coins fall.
		if previous < 1.08 and age >= 1.08 and pace == 1.0:
			gold_chime.emit(2, 0.48)
		if previous < 2.34 and age >= 2.34:
			gold_chime.emit(1, 0.32)
	intensity = move_toward(intensity, PALETTES[state][3], delta * pace * 1.35)
	_update_light()

func _update_light() -> void:
	var war := state == "FIGHT" or state == "CONTINUE_FIGHT"
	var quiet := state == "INITIAL" or state == "POST_FIRST" or state == "LEAVE_AFTER_FIRST"
	var spread := clampf(age / (0.36 if war else 1.12), 0.0, 1.0)
	if state == "POST_FIRST":
		spread = 1.0
	var surge := 0.0 if quiet else sin(PI * spread)
	vision.set_instance_shader_parameter("spread", spread)
	vision.set_instance_shader_parameter("surge", surge)
	vision.set_instance_shader_parameter("heat", intensity + surge * 0.21)
	for layer in [sparks, shards]:
		layer.heat = intensity
		layer.seconds = age
	for i in shadows.get_child_count():
		var light := shadows.get_child(i) as Sprite2D
		var glint := pow(0.5 + 0.5 * cos(clock * 2.1 + i * 2.4), 3.0)
		light.modulate = Color(shards.hue, minf(1.0, (0.12 + 0.69 * glint + surge) * intensity))
		light.scale = Vector2(1.25, 0.78) * (0.65 + glint * 0.35 + surge * 0.4)
	mark.visible = state == "UPGRADE"
	if mark.visible:
		mark.modulate.a = smoothstep(0.12, 0.8, age) * (0.83 + 0.15 * sin(clock * 2.0))
		mark.scale = Vector2.ONE * (0.15 + 0.04 * surge)
