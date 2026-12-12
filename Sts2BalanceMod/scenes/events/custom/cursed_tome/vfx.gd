extends Node2D

const PAGES := ["INITIAL", "PAGE_1", "PAGE_2", "PAGE_3", "LAST_PAGE"]
@export var ember: Texture2D
@onready var lectern = $Illustration/Dais/Lectern
@onready var eye: ColorRect = $Illustration/Dais/WatchingEye
@onready var smoke: ColorRect = $Illustration/Dais/InkSmoke
@onready var shadow: ColorRect = $Illustration/Dais/BookShadow
@onready var ash: Node2D = $Illustration/Dais/Ash
@onready var page: AudioStreamPlayer = $Page
@onready var seal: AudioStreamPlayer = $Seal
@onready var page_gain := page.volume_linear
@onready var seal_gain := seal.volume_linear
var current := "INITIAL"
var danger := 0.0
var target := 0.0
var impulse := 0.0
var gaze := 0.0
var ending := 0.0
var elapsed := 0.0
var pace := 1.0
const CLOSE_TIME := 0.53
const REVEAL_TIME := 0.85
const BURN_TIME := 1.48
@onready var fire := $Illustration/Dais/BurningPaper

func _ready() -> void:
	smoke.material.set_shader_parameter("pages", lectern.get_node("Stage").get_texture())
	for i in 24:
		var spark := Sprite2D.new()
		spark.texture = ember
		ash.add_child(spark)
	_update_ash()

func show_page(key: String, volume: float = 1.0, fast: bool = false, relic: String = "") -> float:
	pace = 2.4 if fast else 1.0
	current = key
	elapsed = 0.0
	if key == "INITIAL":
		page.stop()
		seal.stop()
		lectern.reset_book()
		fire.update_fire(0.0)
		target = 0.0
		danger = 0.0
		impulse = 0.0
		gaze = 0.0
		ending = 0.0
	elif key in ["STOP", "OBTAIN", "LEAVE"]:
		lectern.select_cover(relic)
		lectern.close_book(CLOSE_TIME / pace)
		page.stop()
		seal.volume_linear = seal_gain * volume
		seal.pitch_scale = 1.0 if key == "STOP" else 0.65
		seal.play()
	else:
		target = PAGES.find(key) / 4.0
		impulse = 1.0
		lectern.turn_page()
		page.volume_linear = page_gain * volume
		page.pitch_scale = 1.1 - target * 0.37
		page.play()
	return (CLOSE_TIME + REVEAL_TIME + BURN_TIME) / pace if key == "OBTAIN" else 0.0

func _process(delta: float) -> void:
	elapsed += delta
	danger = move_toward(danger, target, delta * 0.54)
	impulse = move_toward(impulse, 0.0, delta * 1.35)
	var awake := current == "LAST_PAGE" or (current == "LEAVE" and elapsed < 1.1)
	gaze = move_toward(gaze, 1.0 if awake else 0.0, delta * 1.6)
	if current in ["STOP", "OBTAIN", "LEAVE"]:
		ending = minf(1.0, elapsed * pace / CLOSE_TIME)
	if current == "OBTAIN":
		var burn := maxf(0.0, (elapsed * pace - CLOSE_TIME - REVEAL_TIME) / BURN_TIME)
		lectern.burn_cover(minf(1.0, burn))
		fire.update_fire(burn)
		shadow.modulate.a = 1.0 - smoothstep(0.21, 0.83, burn)
	else:
		shadow.modulate.a = 1.0
	var glow := (1.0 - ending) * (0.88 + 0.44 * impulse + 0.07 * sin(elapsed * 2.2))
	smoke.set_instance_shader_parameter("corruption", danger)
	smoke.set_instance_shader_parameter("energy", glow)
	shadow.set_instance_shader_parameter("fold", clampf(-lectern.cover.rotation.z / PI, 0.0, 1.0))
	lectern.illuminate(danger, glow)
	eye.set_instance_shader_parameter("gaze", gaze)
	_update_ash()

func _update_ash() -> void:
	# Each mote spirals out of the ink at its own pace. Never use gameplay RNG.
	var t := Time.get_ticks_msec() * 0.001
	ash.modulate.a = 1.0 - ending
	for i in ash.get_child_count():
		var spark := ash.get_child(i) as Sprite2D
		var phase := i * 2.39996
		var age := fmod(t * (0.14 + 0.07 * absf(sin(phase))) + i * 0.417, 1.0)
		var spread := 126.0 + 34.0 * age
		spark.position = Vector2(425.0 + spread * sin(phase + age * 0.43),
			385.0 + 73.0 * cos(phase * 1.71) - age * (89.0 + 67.0 * danger))
		var glow := 0.55 + 0.45 * sin(phase + 4.0*t)
		spark.modulate = Color("c48bff").lerp(Color("ff3b74"), danger)
		spark.modulate.a = sin(PI*age) * (0.36 + 0.60 * glow)
		spark.scale = Vector2.ONE * (0.13 + 0.37 * glow + impulse * 0.25)
