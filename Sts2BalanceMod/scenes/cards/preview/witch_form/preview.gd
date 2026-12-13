extends Control

# F6 only. Mount the installation without loading a save or changing the card.
const Effect := preload("res://Sts2BalanceMod/scenes/cards/witch_form/witch_form_vfx.gd")
const Hand := preload("combat_hand.gd")
const Flight := preload("res://Sts2BalanceMod/scenes/cards/witch_form/flight.gd")
const Attacks := preload("res://Sts2BalanceMod/scenes/cards/witch_form/attack_plan.gd")
const DrawCard := preload("draw_card.gd")
const GameStage := preload("game_stage.gd")
const PHASES := ["完整循环", "打出", "常驻", "攻击", "受击", "额外抽牌", "消散"]
const LENGTHS := [15.0, 2.7, 8.0, 2.65, 2.6, 4.90, 2.32]
const INK := Color("171220e8")
const ROSE := Color("ffb6db")
const GOLD := Color("eed0a4")
const TEXT := Color("f9edf6")

@onready var stage: GameStage = $Stage
@onready var fx: Effect = $Stage/WitchFormVfx
@onready var hud: CanvasLayer = $HUD
var hand := Hand.new()
var font: Font
var title_font: Font
var mode := 0
var age := 0.0
var running := true
var close_up := false
var slow := false
var dragging := false
var now: Label
var timer: Label
var scrub: HSlider
var play: Button
var zoom: Button
var actor: Button
var enabled: Button
var speed: Button
var phases: Array[Button]
var toolbar: Control
var reference: PanelContainer
var art_button: Button
var rotating := false
var rotation_start := 0.0
var press_x := 0.0
var pattern: OptionButton
var heroes: OptionButton
var acts: OptionButton

func _ready() -> void:
	get_window().title = "女巫形态  ·  幽灵环绕预览"
	Engine.max_fps = 60
	if not stage.mount():
		set_process(false)
		var warning := Label.new()
		warning.text = "请检查 Directory.Build.props 中的 Sts2Path，或设置 STS2_GAME_PCK。需要游戏自带的 Spine 扩展。"
		warning.position = Vector2(100,320)
		warning.add_theme_font_size_override("font_size",24)
		add_child(warning)
		push_error("Failed to load SlayTheSpire2.pck or the installed Spine runtime.")
		return
	font = load("res://fonts/zhs/SourceHanSerifSC-Medium.otf")
	title_font = load("res://fonts/zhs/SourceHanSerifSC-Bold.otf")
	add_child(hand)
	hand.setup(font,title_font)
	hand.display(GameStage.HEROES[stage.hero_index])
	var draw_card := DrawCard.new()
	draw_card.bind(hand)
	fx.attach_draw_card(draw_card)
	hand.face_ready.connect(func(): fx.theatre.redraw(fx.visible and fx.presence>0.0))
	build_toolbar()
	for arg in OS.get_cmdline_user_args():
		if arg == "--attack":
			select_phase(3)
		if arg == "--draw":
			select_phase(5)
		if arg.begins_with("--time="):
			age = clampf(arg.get_slice("=", 1).to_float(), 0, duration())
			running = false
		if arg == "--clean":
			hud.hide()
		if arg == "--zoom":
			close_up = true
	resized.connect(layout)
	layout()

func layout() -> void:
	toolbar.position = (size - Vector2(1920,1080)) * 0.5
	hand.position = toolbar.position
	render()

func draw_bars() -> void:
	toolbar.draw_rect(Rect2(0,0,1920,168),Color("110e1bdc"))
	toolbar.draw_line(Vector2(60,14),Vector2(60,73),ROSE,4)

func caption(at: Vector2, extent: Vector2, pt: int, color: Color, value := "") -> Label:
	var label := Label.new()
	label.position = at
	label.size = extent
	label.text = value
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", pt)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color("14102190"))
	label.add_theme_constant_override("outline_size", 4)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toolbar.add_child(label)
	return label

func panel(fill: Color, edge: Color, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(2)
	box.set_corner_radius_all(radius)
	return box

func button(at: Vector2, width: int, value: String, action: Callable, hint := "") -> Button:
	var b := Button.new()
	b.text = value
	b.position = at
	b.size = Vector2(width,49)
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.tooltip_text = hint
	b.add_theme_font_override("font",font)
	b.add_theme_font_size_override("font_size",24)
	b.add_theme_color_override("font_color",TEXT)
	b.add_theme_color_override("font_hover_color",GOLD)
	b.add_theme_color_override("font_pressed_color",ROSE)
	b.add_theme_stylebox_override("normal",panel(INK,Color("665066"),12))
	b.add_theme_stylebox_override("hover",panel(Color("39253c"),GOLD,12))
	b.add_theme_stylebox_override("pressed",panel(Color("54304a"),ROSE,12))
	b.add_theme_stylebox_override("hover_pressed",panel(Color("633451"),GOLD,12))
	b.pressed.connect(action)
	toolbar.add_child(b)
	return b

func build_toolbar() -> void:
	toolbar = Control.new()
	toolbar.size = Vector2(1920,1080)
	toolbar.draw.connect(draw_bars)
	hud.add_child(toolbar)
	var title := caption(Vector2(84,2),Vector2(500,48),37,TEXT,"女巫形态")
	title.add_theme_font_override("font", title_font)
	now = caption(Vector2(86,46),Vector2(535,34),21,GOLD)
	pattern = selector(388,218,Attacks.LABELS,select_attack)
	pattern.select(fx.flight.plan.preset)
	pattern.tooltip_text = "M  切换攻击段数并重播攻击"
	art_button = button(Vector2(623,16),161,"对照卡图",toggle_reference,"T  开关原始卡图")
	reference = PanelContainer.new()
	reference.position = Vector2(1432,194)
	reference.size = Vector2(426,598)
	reference.add_theme_stylebox_override("panel",panel(INK,GOLD,8))
	var art := TextureRect.new()
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture = Effect.texture("res://Sts2BalanceMod/images/card_portraits/big/WitchForm.png")
	reference.add_child(art)
	toolbar.add_child(reference)
	reference.hide()
	heroes = selector(800,226,GameStage.NAMES,select_hero)
	acts = selector(1042,158,GameStage.ROOMS,select_act)
	zoom = button(Vector2(1216,16),250,"放大查看",toggle_zoom,"Z  切换战斗比例和放大视图")
	actor = button(Vector2(1482,16),196,"隐藏角色",toggle_actor,"H  隐藏或显示角色")
	enabled = button(Vector2(1694,16),164,"隐藏特效",toggle_fx,"V  对比有无特效")
	play = button(Vector2(62,84),146,"暂停",toggle_play,"空格  暂停或继续")
	var x := 267
	for i in PHASES.size():
		var width := 174 if i == 0 or i == 5 else 112
		var b := button(Vector2(x,84),width,PHASES[i],select_phase.bind(i))
		b.toggle_mode = true
		phases.append(b)
		x += width + 14
	speed = button(Vector2(1304,84),134,"1.0 ×",toggle_speed,"切换半速播放")
	button(Vector2(1454,84),130,"重播",replay,"R  从当前片段开头播放")
	timer = caption(Vector2(1600,84),Vector2(252,49),25,ROSE)
	timer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	scrub = HSlider.new()
	scrub.position = Vector2(62,132)
	scrub.size = Vector2(1796,36)
	scrub.focus_mode = Control.FOCUS_NONE
	scrub.step = 0.001
	scrub.max_value = duration()
	scrub.mouse_default_cursor_shape = Control.CURSOR_HSIZE
	scrub.drag_started.connect(func(): dragging = true)
	scrub.drag_ended.connect(func(_changed): dragging = false)
	scrub.value_changed.connect(seek)
	for key in ["slider","grabber_area","grabber_area_highlight"]:
		var tint := Color("6e516a") if key == "slider" else ROSE
		var style := panel(tint,tint,4)
		style.content_margin_top = 4
		style.content_margin_bottom = 4
		scrub.add_theme_stylebox_override(key, style)
	toolbar.add_child(scrub)
	phases[0].set_pressed_no_signal(true)

func selector(x: float, width: float, items: Array, action: Callable) -> OptionButton:
	var menu := OptionButton.new()
	menu.position = Vector2(x,16)
	menu.size = Vector2(width,49)
	menu.focus_mode = Control.FOCUS_NONE
	menu.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for name in items:
		menu.add_item(name)
	for control in [menu, menu.get_popup()]:
		control.add_theme_font_override("font",font)
		control.add_theme_font_size_override("font_size",24)
		control.add_theme_color_override("font_color",TEXT)
	var normal := panel(INK,Color("946c89"),12)
	normal.content_margin_left = 20
	normal.content_margin_right = 16
	for key in ["normal","hover","pressed","focus"]:
		menu.add_theme_stylebox_override(key,normal)
	menu.get_popup().add_theme_stylebox_override("panel",panel(INK,Color("946c89"),8))
	menu.item_selected.connect(action)
	toolbar.add_child(menu)
	return menu

func select_hero(index: int) -> void:
	heroes.select(index)
	stage.show_hero(index)
	hand.display(GameStage.HEROES[index])
	render()

func select_act(index: int) -> void:
	acts.select(index)
	stage.show_act(index)
	render()

func duration() -> float:
	return LENGTHS[mode]+(fx.flight.plan.span if mode in [0,3] else 0.0)

func select_attack(index: int) -> void:
	pattern.select(index)
	fx.flight.plan.preset = index
	select_phase(3)

func select_phase(index: int) -> void:
	mode = index
	fx.show()
	for i in phases.size():
		phases[i].set_pressed_no_signal(i == index)
	scrub.max_value = duration()
	replay()

func replay() -> void:
	running = true
	seek(0.0)

func toggle_play() -> void:
	running = not running
	render()

func toggle_reference() -> void:
	reference.visible = not reference.visible
	art_button.text = "收起卡图" if reference.visible else "对照卡图"
	render()

func toggle_actor() -> void:
	stage.hero.visible = not stage.hero.visible
	render()

func toggle_fx() -> void:
	fx.visible = not fx.visible
	render()

func toggle_zoom() -> void:
	close_up = not close_up
	render()

func toggle_speed() -> void:
	slow = not slow
	render()

func seek(value: float) -> void:
	age = value
	render()

func _process(delta: float) -> void:
	if running and not dragging:
		seek(fposmod(age + delta * (0.5 if slow else 1.0), duration()))

func render() -> void:
	var cast := age - 0.14 if mode in [0,1] else 5.0 + age
	var attack := age - 3.54 if mode == 0 else (age - 0.38 if mode == 3 else -5.0)
	var plan := fx.flight.plan
	var next := age-plan.span
	var hurt := next - 6.48 if mode == 0 else (age - 0.82 if mode == 4 else -5.0)
	var draw_age := next - 8.63 if mode == 0 else (age - 0.29 if mode == 5 else -1.0)
	var release := next - 13.51 if mode == 0 else (age - 0.58 if mode == 6 else -1.0)
	# Pull back along the charge and return as the spirit rejoins its orbit.
	var tracking := smoothstep(-0.29,0.18,attack)*(1.0-smoothstep(0.8,1.75,attack-plan.span))
	var dolly := smoothstep(-0.18,0.87,draw_age)*(1.0-smoothstep(3.0,3.82,draw_age))
	stage.camera(size*0.5,close_up,tracking,reference.visible,dolly,plan.preset==Attacks.ALTERNATE)
	hand.pose(draw_age,Flight.TAKE,Flight.ARRIVE)
	var world := fx.theatre
	world.fit(toolbar.position)
	fx.flight.zoom = stage.scale.x
	fx.flight.deck = world.point_at(hand.source_center(),118)
	fx.flight.destination = world.point_at(hand.landing_center(),26)
	var peak_x := 855.0
	if close_up:
		peak_x = 1087.0 if reference.visible else 1188.0
	fx.flight.reveal = world.point_at(toolbar.position+Vector2(peak_x,461),139)
	var clip := stage.sample(age,cast,attack,hurt,fx)
	var state: String = {"idle_loop":"常驻","cast":"打出","attack":"攻击","hurt":"受击"}[clip]
	if hurt >= -0.48 and hurt < 0.0:
		state = "敌方攻击"
	if draw_age >= 0 and draw_age <= Flight.DRAW_LENGTH:
		state = "额外抽牌"
	elif draw_age > Flight.DRAW_LENGTH and release < 0.0:
		state = "已入手"
	if release >= 0:
		state = "消散" if release < 1.06 else "已移除"
	now.text = state + "   ·   左右拖动旋转" if fx.visible else "特效已隐藏"
	if attack>=0.0 and attack<=plan.span+1.38:
		now.text = "攻击   ·   命中 %d / %d 段" % [plan.landed(attack),plan.count]
	if draw_age >= -0.27:
		now.text = "%s   ·   抽牌堆 %d   手牌 %d" % [state,hand.pile_count,hand.hand_count]
	timer.text = "%.2f  /  %.2f 秒" % [age, duration()]
	scrub.set_value_no_signal(age)
	play.text = "暂停" if running else "继续"
	actor.text = "隐藏角色" if stage.hero.visible else "显示角色"
	enabled.text = "隐藏特效" if fx.visible else "显示特效"
	zoom.text = "战斗比例" if close_up else "放大查看"
	speed.text = "0.5 ×" if slow else "1.0 ×"
	fx.pose(age,cast,draw_age,release,attack,hurt)

func _input(event: InputEvent) -> void:
	if not toolbar or not hud.visible or not event is InputEventMouse:
		return
	var pos: Vector2 = toolbar.get_global_transform_with_canvas().affine_inverse() * event.position
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		rotating = false
		if event.pressed and event.position.distance_to(hand.source_center())<61:
			select_phase(5)
			return
		if event.pressed and pos.y > 174 and pos.y < 835:
			if reference.visible and reference.get_rect().has_point(pos):
				return
			if event.double_click:
				fx.flight.phase_offset = 0.0
				render()
				return
			rotating = true
			press_x = pos.x
			rotation_start = fx.flight.phase_offset
	elif rotating and event is InputEventMouseMotion:
		fx.flight.phase_offset = wrapf(rotation_start+(pos.x-press_x)*TAU/940.0,-PI,PI)
		render()

	elif event is InputEventMouseMotion and hand.hover(event.position):
		render()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	match event.keycode:
		KEY_ESCAPE: get_tree().quit()
		KEY_SPACE: toggle_play()
		KEY_R: replay()
		KEY_Z: toggle_zoom()
		KEY_T: toggle_reference()
		KEY_H: toggle_actor()
		KEY_V: toggle_fx()
		KEY_S: toggle_speed()
		KEY_M: select_attack((fx.flight.plan.preset+1)%Attacks.LABELS.size())
		KEY_C: select_hero((stage.hero_index+1)%GameStage.HEROES.size())
		KEY_B: select_act((stage.act_index+1)%GameStage.ACTS.size())
		KEY_LEFT: select_phase(posmod(mode-1,PHASES.size()))
		KEY_RIGHT: select_phase(posmod(mode+1,PHASES.size()))
		KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7: select_phase(event.keycode - KEY_1)
