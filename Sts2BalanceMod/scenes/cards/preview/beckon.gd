extends "res://Sts2BalanceMod/scenes/cards/preview/card_preview.gd"

# F6 only. The two outcomes are visual samples of Beckon (no run, no damage).
const BeckonFrame := preload("beckon_frame.gd")
const LOSS := 6
const HAND_IDS := ["strike_ironclad", "defend_ironclad", "beckon", "strike_ironclad", "defend_ironclad"]
const REPLAY_AFTER := 2.4
const IDLE_DURATION := 4.2
enum Action {HOLD, PLAY, END_TURN}

var hero: Control
var reference: Control
var palm: Array[Control]
var effects: Array[BeckonFrame]
var caption: Label
var ref_label: Label
var hint: Label
var clock := 0.0
var since_action := 0.0
var action := Action.HOLD
var next := Action.END_TURN
var automatic := true
var borders := true
var hand_mode := false
var zoom := 0.0
var comparison := 0.0
var focus := Vector2.ZERO
var pointer := Vector2.ZERO
var pointer_age := 10.0
var hover := 0.0

func _ready() -> void:
	if not mount_game():
		return
	for id in ["00_a", "01_b", "02_a", "03_a", "04_b"]:
		var layer := load("res://scenes/backgrounds/soul_fysh_boss/layers/soul_fysh_boss_bg_%s.tscn" % id) as PackedScene
		add_child(layer.instantiate())
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	shade.color = Color("03101d91")
	add_child(shade)
	hero = make_beckon()
	caption = make_label(29, LABEL)
	for id in HAND_IDS:
		palm.append(make_beckon() if id == "beckon" else make_card(self, id))
		var highlight: TextureRect = palm.back().get_node("%Highlight")
		highlight.show()
		highlight.material.set_shader_parameter("width", 0.075)
	hint = make_label(21, Color("e5f7efed"))
	hint.size.x = 1800
	hint.position = Vector2(60, 1008)
	start(Action.HOLD)
	render()

func make_beckon() -> Control:
	var card := make_card(self, "beckon")
	set_text(card, strings["BECKON.description"].replace("{HpLoss}", str(LOSS)))
	var frame := BeckonFrame.new()
	card.get_node("%OverlayContainer").add_child(frame)
	frame.bind(card.get_node("%Portrait"))
	effects.append(frame)
	return card

func start(event: Action) -> void:
	action = event
	since_action = 0
	match action:
		Action.HOLD:
			caption.text = "灵魂异鱼   ·   手牌中"
			caption.add_theme_color_override("font_color", LABEL)
		Action.PLAY:
			caption.text = "打出呼唤   ·   花费 1 点能量"
			caption.add_theme_color_override("font_color", Color("8dffde"))
		Action.END_TURN:
			caption.text = "回合结束   ·   失去 %d 点生命" % LOSS
			caption.add_theme_color_override("font_color", Color("ffad86"))

func _process(delta: float) -> void:
	clock += delta
	since_action += delta
	pointer_age += delta
	if action != Action.HOLD and since_action >= REPLAY_AFTER:
		start(Action.HOLD)
	elif action == Action.HOLD and automatic and since_action >= IDLE_DURATION:
		start(next)
		next = Action.PLAY if next == Action.END_TURN else Action.END_TURN
	zoom = move_toward(zoom, float(hand_mode), delta * 1.55)
	comparison = move_toward(comparison, float(reference != null and reference.visible), delta * 3.6)
	# Look at the pointer, then resume short, uneven glances after it goes still.
	var local_pointer := palm[2].get_transform().affine_inverse() * pointer
	var in_hand := zoom > 0.95 and palm[2].visible and Rect2(-150,-211,300,422).has_point(local_pointer)
	hover = move_toward(hover, float(in_hand), delta * 7.0)
	var origin := palm[2] if in_hand else hero
	var aim := (pointer - origin.position - BeckonFrame.EYE * origin.scale) / (123.0 * origin.scale.x)
	var idle := Vector2(sin(1.57 * clock) * 0.53 + 0.15 * sin(3.17 * clock), cos(1.12 * clock) * 0.44)
	aim = aim.limit_length().lerp(idle, smoothstep(1.8, 3.0, pointer_age))
	focus = focus.lerp(aim, 1.0 - exp(-delta * 10.5))
	render()

func render() -> void:
	var small := smoothstep(0, 1, zoom)
	var paired := smoothstep(0, 1, comparison)
	var offset := paired * lerpf(346, 268, small)
	var scale_factor := lerpf(1.84, 1.24, small)
	hero.position = Vector2(960 - offset, lerpf(478, 335, small))
	hero.scale = Vector2.ONE * scale_factor
	caption.position = hero.position + Vector2(-500, 241 * scale_factor)
	caption.modulate.a = 1.0 - small
	if reference:
		reference.position = hero.position + Vector2(2 * offset, 0)
		reference.scale = hero.scale
		reference.modulate.a = paired
		ref_label.position = caption.position + Vector2(2 * offset, 0)
		ref_label.modulate.a = paired * (1.0 - small)
	if small > 0.0:
		layout_hand(small)
	else:
		for card in palm:
			card.hide()
	for i in effects.size():
		if i == 0 or small > 0:
			effects[i].pose(clock, focus, action == Action.PLAY, action == Action.END_TURN, since_action, borders)
	hint.position.y = 5 if small > 0.3 else 1008
	hint.text = "左键  打出     右键  结束回合     空格  %s     H  手牌 / 放大     I  感染对照     V  %s     R  重置" % ["手动演示" if automatic else "自动演示", "原版" if borders else "动效"]

func layout_hand(small: float) -> void:
	var leave := smoothstep(0.18, 0.65, since_action) * (1.0 - smoothstep(1.80, 2.38, since_action)) if action == Action.PLAY else 0.0
	for i in palm.size():
		var card := palm[i]
		var rest: Vector3 = HAND[5][i]
		var dest: Vector3 = Vector3(0, -275, 0) if i == 2 else HAND[4][i if i < 2 else i - 1]
		var pos := rest.lerp(dest, leave)
		card.position = Vector2(960 + pos.x, lerpf(1320, 897, small) + pos.y)
		card.rotation_degrees = pos.z
		var lift := smoothstep(0, 1, hover) * (1.0 - leave) if i == 2 else 0.0
		card.scale = Vector2.ONE * (0.8 + 0.2 * lift)
		card.position.y -= lift * 24
		card.visible = i != 2 or leave < 1.0
		card.modulate.a = 1.0 - leave if i == 2 else 1.0
		card.z_index = 1 if i == 2 and (leave > 0.0 or lift > 0.0) else 0

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		pointer = make_canvas_position_local(event.position)
		pointer_age = 0.0
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		automatic = false
		start(Action.PLAY if event.button_index == MOUSE_BUTTON_LEFT else Action.END_TURN)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	match event.keycode:
		KEY_ESCAPE:
			get_tree().quit()
		KEY_SPACE:
			automatic = not automatic
			start(Action.HOLD)
		KEY_V:
			borders = not borders
		KEY_H:
			hand_mode = not hand_mode
		KEY_I:
			if not reference:
				reference = make_card(self, "infection")
				ref_label = make_label(29, LABEL)
				ref_label.text = "感染   ·   原版对照"
			else:
				reference.visible = not reference.visible
				ref_label.visible = reference.visible
		KEY_R:
			automatic = true
			borders = true
			next = Action.END_TURN
			clock = 0
			hand_mode = false
			start(Action.HOLD)
