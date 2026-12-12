extends Node2D

@onready var portrait: TextureRect = get_parent()
@onready var sanctuary: Sprite2D = $Illustration/Stage/Sanctuary
@onready var palms: ColorRect = $Illustration/Stage/Palms
@onready var blessing := $Illustration/Stage/Blessing
@onready var disguise = $Illustration/Stage.get_node_or_null("Disguise")
@onready var grace: AudioStreamPlayer = $Grace
@onready var blue_fire: AudioStreamPlayer = $BlueFire
var state := "initial"
var age := 0.0
var pace := 1.0
var dim := 0.0
var wanted := Vector2.ZERO
var response := Vector2.ZERO
var can_pay := true
var can_purify := true
var street := false
var hovered: Control

func _ready() -> void:
	var layout := portrait.get_parent()
	var options := layout.get_node_or_null("%OptionsContainer") if layout else null
	if options:
		options.child_entered_tree.connect(_watch)
		for button in options.get_children():
			_watch(button)
	reset()

func _watch(button: Node) -> void:
	if button is Control:
		button.mouse_entered.connect(_focus.bind(button))
		button.mouse_exited.connect(_blur.bind(button))
		button.focus_entered.connect(_focus.bind(button))
		button.focus_exited.connect(_blur.bind(button))
		button.tree_exiting.connect(_blur.bind(button), CONNECT_ONE_SHOT)

func _focus(button: Control) -> void:
	hovered = button
	var index := button.get_index()
	wanted = Vector2.ZERO
	if state == "revealed" and index == 0:
		wanted.y = 0.73
	elif state == "initial":
		if index == 0 and can_pay:
			wanted.x = 0.73
		if index == 1 and can_purify and not street:
			wanted.y = 0.73

func _blur(button: Control) -> void:
	if hovered == button:
		hovered = null
		wanted = Vector2.ZERO

func set_available(payment: bool, purification: bool) -> void:
	can_pay = payment
	can_purify = purification

func set_mix(_ambience: float, effects: float) -> void:
	grace.volume_linear = effects * 0.43
	blue_fire.volume_linear = effects * 0.32
	if disguise:
		disguise.swish.volume_linear = effects * 0.56

func _phase(next: String, fast := false) -> void:
	state = next
	age = 0.0
	pace = 1.9 if fast else 1.0
	wanted = Vector2.ZERO

func reset() -> void:
	_phase("initial")
	dim = 0.0
	response = Vector2.ZERO
	street = disguise != null
	if street:
		disguise.reset()
		portrait.texture = disguise.street.texture
	else:
		portrait.texture = sanctuary.texture
	grace.stop()
	blue_fire.stop()
	_process(0.0)

func reveal(fast := false) -> float:
	_phase("reveal", fast)
	disguise.give()
	return 1.62 / pace

func finish_reveal() -> void:
	disguise.hide()
	street = false
	portrait.texture = sanctuary.texture
	_phase("revealed")
	response = Vector2(0.22,0.65)

func heal() -> void:
	_phase("heal")
	grace.play()

func purify(fast := false) -> float:
	_phase("purify", fast)
	blue_fire.play()
	return 0.58 / pace

func finish_purification() -> void:
	_phase("clean")

func leave() -> void:
	_phase("depart")

func _process(delta: float) -> void:
	age += delta * pace
	var target := wanted
	match state:
		"heal": target.x = 1.0 - smoothstep(0.47, 2.2, age)
		"purify": target.y = 1.03 - 0.46 * smoothstep(0.48,1.36,age)
		"clean": target.y = 1.0 - smoothstep(0.22,1.86,age)
		"depart": dim = smoothstep(0.0,1.71,age)
		"reveal": target = Vector2(1.0 - smoothstep(0.51,1.15,age),smoothstep(0.39,0.94,age))
	response = response.lerp(target,1.0 - exp(-7.6 * delta * pace))
	if street:
		disguise.advance(delta * pace, response.x, dim)
		if state != "reveal" or age < 0.4:
			return
	for layer in [sanctuary, palms]:
		layer.set_instance_shader_parameter("gold", response.x)
		layer.set_instance_shader_parameter("blue", response.y)
		layer.set_instance_shader_parameter("dim", dim)
	blessing.t += delta
	blessing.power = response
	blessing.phase = state
	blessing.age = age
	blessing.dim = dim
	blessing.queue_redraw()
