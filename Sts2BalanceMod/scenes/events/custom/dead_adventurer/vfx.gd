extends Node2D

# The original illustration and body are both kept at the combat room's native scale.
const DESIGN := Vector2(1920, 1080)
const TINT := [Color("55d9ff"), Color("ff662d"), Color("94edd8")]
const HINTS := [Vector2(1360, 538), Vector2(1446, 476), Vector2(1370, 639)]
const SEARCH_POINTS := [Vector2(757, 725), Vector2(863, 702), Vector2(795, 689)]
@export var light: ShaderMaterial
@export var signs: Array[AudioStream]
@export var alerts: Array[AudioStream]
@onready var room: TextureRect = $Backdrop/Bg
@onready var body: Sprite2D = $Body
@onready var haze: ColorRect = $Mist
@onready var clues := $Clues
@onready var ambience: AudioStreamPlayer = $Ambience
@onready var sign_player: AudioStreamPlayer = $Signs
@onready var alert: AudioStreamPlayer = $Alert

var enemies: CanvasItem
var choices: Control
var hovered: Control
var original_tint := Color.WHITE
var enemy := 0
var searches := 0
var active := false
var revealed := false
var enhanced := true
var effect_gain := 1.0
var focus := 0.0
var beam := Vector2(800, 710)
var result_time := 10.0
var alarm_time := 10.0
var sound_time := 10.0
var next_sound := 1.0
var tension := 0.0
var elapsed := 0.0

func _ready() -> void:
	room.material = light
	(ambience.stream as AudioStreamOggVorbis).loop = true
	get_parent().resized.connect(_fit)
	_fit()
	set_process(false)

func _fit() -> void:
	var extent: Vector2 = get_parent().size
	position = (extent - DESIGN) * 0.5
	$Backdrop.position = -position
	$Backdrop.size = extent
	room.set_instance_shader_parameter("origin", position)

func configure(foes: CanvasItem, options: Control) -> void:
	enemies = foes
	original_tint = enemies.modulate
	choices = options
	choices.child_entered_tree.connect(_track_choice)
	for button in choices.get_children():
		_track_choice(button)

func _track_choice(button: Node) -> void:
	if button is Control:
		button.mouse_entered.connect(func(): hovered = button)
		button.mouse_exited.connect(_clear_hover.bind(button))
		button.tree_exiting.connect(_clear_hover.bind(button), CONNECT_ONE_SHOT)

func _clear_hover(button: Control) -> void:
	if hovered == button:
		hovered = null

func set_mix(ambient: float, effects: float) -> void:
	effect_gain = effects
	ambience.volume_linear = 0.70 * ambient
	alert.volume_linear = 0.72 * effects

func start_search(kind: int) -> void:
	enemy = kind
	searches = 0
	active = true
	revealed = false
	tension = 0.0
	focus = 0.0
	result_time = 10.0
	alarm_time = 10.0
	sound_time = 10.0
	next_sound = 0.75
	sign_player.stop()
	alert.stop()
	enemies.hide()
	enemies.modulate = original_tint
	body.show()
	body.modulate.a = 1.0
	clues.reset(enemy)
	var tint: Color = TINT[enemy]
	var rgb := Vector3(tint.r, tint.g, tint.b)
	room.set_instance_shader_parameter("warning", rgb)
	haze.set_instance_shader_parameter("tint", rgb)
	haze.set_instance_shader_parameter("breath", 1.0 if enemy == 2 else 0.0)
	sign_player.stream = signs[enemy]
	alert.stream = alerts[enemy]
	set_enhanced(enhanced)
	if not ambience.playing:
		ambience.play()
	set_process(true)

func set_enhanced(enabled: bool) -> void:
	enhanced = enabled
	room.material = light if enhanced else null
	body.use_parent_material = not enhanced
	haze.visible = enhanced
	clues.visible = enhanced

func found(reward: String, count: int, icon: Texture2D = null) -> void:
	searches = count
	result_time = 0.0
	clues.reward = reward
	clues.icon = icon
	active = count < 3
	next_sound = 0.62
	if not active:
		sign_player.stop()

func awaken() -> void:
	active = false
	revealed = true
	alarm_time = 0.0
	result_time = 10.0
	sign_player.stop()
	enemies.modulate = original_tint * Color(0.13, 0.12, 0.17, 0.28)
	enemies.show()
	alert.play()

func leave() -> void:
	active = false
	sign_player.stop()
	result_time = 10.0

func begin_combat() -> void:
	# Combat reuses this room. Leave only the unmodified Exordium background.
	enemies.modulate = original_tint
	enemies.show()
	body.hide()
	clues.hide()
	haze.hide()
	room.material = null
	for player in [ambience, sign_player, alert]:
		player.stop()
	set_process(false)

func _probe(delta: float) -> void:
	var cursor := get_local_mouse_position()
	var option := choices.get_child(0) as Control if choices.get_child_count() else null
	var over_search := option != null and choices.is_visible_in_tree() and (hovered == option or option.has_focus())
	var target: Vector2 = SEARCH_POINTS[mini(searches, 2)]
	var strength := 0.0
	if active:
		if Rect2(499, 411, 1211, 375).has_point(cursor) and not hovered:
			target = cursor
			strength = 0.88
		elif over_search:
			target.x += 71.0 * sin(elapsed * 2.3)
			strength = 0.96
		if not hovered and cursor.distance_to(HINTS[enemy]) < 135.0 and sound_time > 3.3:
			next_sound = minf(next_sound, 0.09)
	beam = beam.lerp(target, 1.0 - exp(-delta * 7.0))
	focus = move_toward(focus, strength, delta * 2.6)
	room.set_instance_shader_parameter("beam", beam)
	body.set_instance_shader_parameter("beam", body.to_local(to_global(beam)))
	room.set_instance_shader_parameter("focus", focus)
	body.set_instance_shader_parameter("focus", focus)

func _cue(delta: float) -> float:
	sound_time += delta
	next_sound -= delta
	if not active:
		return 0.0
	if next_sound <= 0.0:
		sound_time = 0.0
		next_sound = 6.0 - 2.78 * tension + sin(1.49 * elapsed) * 0.36
		sign_player.play()
	sign_player.volume_linear = effect_gain * (0.28 + 0.40 * tension)
	if enemy == 0:
		return exp(-5.0 * maxf(0.0, sound_time - 0.54))
	if enemy == 1:
		return maxf(exp(-5.3 * sound_time), exp(-5.3 * absf(sound_time - 1.04)))
	return sin(PI * clampf(sound_time / 2.72, 0.0, 1.0))

func _process(delta: float) -> void:
	elapsed += delta
	result_time += delta
	alarm_time += delta
	tension = move_toward(tension, 0.5 * searches if active else 0.0, delta * 1.47)
	_probe(delta)
	var sound := _cue(delta)
	var reaction := sin(PI * minf(result_time / 0.83, 1.0))
	var warning := sin(PI * minf(alarm_time / 0.89, 1.0))
	var reveal := smoothstep(0.0, 0.48, alarm_time) if revealed else 0.0
	if revealed:
		body.modulate.a = 1.0 - reveal
		enemies.modulate = original_tint * Color(0.13, 0.12, 0.17, 0.28).lerp(Color.WHITE, reveal)
	room.set_instance_shader_parameter("tension", tension)
	room.set_instance_shader_parameter("sound", sound)
	room.set_instance_shader_parameter("reaction", reaction)
	room.set_instance_shader_parameter("discovered", warning)
	haze.set_instance_shader_parameter("sound", sound)
	haze.set_instance_shader_parameter("tension", tension)
	haze.set_instance_shader_parameter("revealed", reveal)
	body.set_instance_shader_parameter("sweep", minf(result_time / 0.61, 1.0))
	clues.advance(elapsed, result_time, sound_time, sound, tension, active, warning, beam, focus)
