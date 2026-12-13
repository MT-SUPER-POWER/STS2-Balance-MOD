extends Control

signal finished
signal sound(cue: String)
signal harvested(opened: PackedInt32Array)
const Shoal := preload("shoal.gd")
const FLAG := preload("marker.svg")
const PITCH := 134.0
const GRID := Rect2(588, 138, 804, 804)
const LEDGER := 1664.0
const INK := Color("051020")
const PAPER := Color("ffefd2")
const GOLD := Color("ffda68")
const AQUA := Color("9fe8e9")
const LIME := Color("bff278")
const PEARL_SELL := 100
const PEARL_TAKE := 101
const NUMBERS := ["", "87dcff", "a7f689", "ff8971", "d39eff", "ffcc65", "88ffde", "f9eaba"]

var field: Shoal
var labels: Dictionary
var regular_font: Font
var bold_font: Font
var allow_removal := true
var shell: Texture2D
var coin: Texture2D
var venom: Texture2D
var bank: Button
var sell_button: Button
var take_button: Button
var awaiting_pearl_choice := false
var pearl_choice := -1
var hover := -1
var pressed := -1
var locked := false
var time := 0.0
var splashes: Dictionary = {}
var message := ""
var message_until := 0.0
var message_color := GOLD

func configure(model: Shoal, text: Dictionary, regular: Font, bold: Font, can_remove: bool) -> void:
	field = model
	labels = text
	regular_font = regular
	bold_font = bold
	allow_removal = can_remove
	name = "TidePool"
	shell = load("res://images/atlases/power_atlas.sprites/hardened_shell_power.tres")
	custom_minimum_size = Vector2(1920, 1080)
	set_anchors_and_offsets_preset(PRESET_CENTER)
	coin = load("res://images/atlases/ui_atlas.sprites/top_bar/top_bar_gold.tres")
	venom = load("res://images/atlases/power_atlas.sprites/poison_power.tres")

func _create_button(btn_name: String, pos: Vector2, sz: Vector2, tint: Color, action: Callable) -> Button:
	var button := Button.new()
	button.name = btn_name
	button.size = sz
	button.position = pos
	button.pivot_offset = sz * 0.5
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var skin := StyleBoxTexture.new()
	skin.texture = load("res://images/packed/common_ui/event_button.png")
	skin.set_texture_margin_all(42)
	button.add_theme_stylebox_override("normal", skin)
	button.add_theme_stylebox_override("hover", skin)
	button.add_theme_stylebox_override("pressed", skin)
	button.add_theme_stylebox_override("disabled", skin)
	button.add_theme_font_override("font", bold_font)
	button.add_theme_color_override("font_color", tint)
	button.add_theme_color_override("font_hover_color", tint)
	button.add_theme_color_override("font_pressed_color", tint)
	button.add_theme_color_override("font_disabled_color", Color("7a8599"))
	button.mouse_entered.connect(func():
		if not button.disabled:
			button.scale = Vector2.ONE * 1.025)
	button.mouse_exited.connect(func(): button.scale = Vector2.ONE)
	button.pressed.connect(action)
	add_child(button)
	return button

func _ready() -> void:
	size = custom_minimum_size
	position = (get_parent().size - size) / 2.0
	bank = _create_button("CashOut", Vector2(LEDGER - 197, 817), Vector2(394, 100), GOLD, cash_out)
	sell_button = _create_button("SellPearl", Vector2(LEDGER - 197, 804), Vector2(394, 96), GOLD, _choose_pearl.bind(PEARL_SELL))
	sell_button.hide()
	take_button = _create_button("TakePearl", Vector2(LEDGER - 197, 916), Vector2(394, 96), Color("d8a7ff"), _choose_pearl.bind(PEARL_TAKE))
	take_button.hide()
	mouse_exited.connect(func(): _focus_cell(-1))
	_refresh_bank()
	_splash(field.start, 0)

func default_focus() -> Control:
	return self

func _refresh_bank() -> void:
	bank.text = labels.cash % field.gold()
	bank.add_theme_font_size_override("font_size", _fitted_size(bold_font, bank.text, 25, 305))

func _fitted_size(font: Font, text: String, px: int, width: float) -> int:
	var measured := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	return px if measured <= width else maxi(14, floori(px*width/measured))

func _fitted_multiline_size(font: Font, text: String, px: int, width: float) -> int:
	var best := px
	for line in text.split("\n"):
		best = mini(best, _fitted_size(font, line, px, width))
	return best

func _show_pearl_choices() -> void:
	var sell_title := str(labels.get("sell_title", ""))
	var sell_desc: String = labels.sell % Shoal.SELL_GOLD
	sell_button.text = ("%s\n%s" % [sell_title, sell_desc]) if not sell_title.is_empty() else sell_desc
	sell_button.add_theme_font_size_override("font_size", _fitted_multiline_size(bold_font, sell_button.text, 22, 316))
	sell_button.show()

	if allow_removal:
		var take_title := str(labels.get("take_title", ""))
		var take_desc: String = labels.take % [field.gold(), Shoal.DOSE]
		take_button.text = ("%s\n%s" % [take_title, take_desc]) if not take_title.is_empty() else take_desc
		take_button.disabled = false
		take_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	else:
		var locked_title := str(labels.get("locked_title", ""))
		var locked_desc := str(labels.locked)
		take_button.text = ("%s\n%s" % [locked_title, locked_desc]) if not locked_title.is_empty() else locked_desc
		take_button.disabled = true
		take_button.mouse_default_cursor_shape = Control.CURSOR_ARROW
	take_button.add_theme_font_size_override("font_size", _fitted_multiline_size(bold_font, take_button.text, 21, 316))
	take_button.show()

func _choose_pearl(choice: int) -> void:
	if not awaiting_pearl_choice:
		return
	if choice == PEARL_TAKE and not allow_removal:
		return
	awaiting_pearl_choice = false
	pearl_choice = choice
	sell_button.hide()
	take_button.hide()
	_finish()

func _process(dt: float) -> void:
	time += dt
	if not splashes.is_empty() or time < message_until + 0.1:
		queue_redraw()

func _focus_cell(i: int) -> void:
	if hover != i:
		hover = i
		mouse_default_cursor_shape = CURSOR_POINTING_HAND if i >= 0 else CURSOR_ARROW
		queue_redraw()

func _cell_at(point: Vector2) -> int:
	if not GRID.has_point(point):
		return -1
	var cell := Vector2i((point - GRID.position) / PITCH)
	return cell.y * Shoal.SIDE + cell.x

func _center(i: int) -> Vector2:
	return GRID.position + (Vector2(i % Shoal.SIDE, floori(float(i) / Shoal.SIDE)) + Vector2.ONE * 0.5) * PITCH

func _gui_input(event: InputEvent) -> void:
	if locked:
		return
	if event is InputEventMouseMotion:
		_focus_cell(_cell_at(event.position))
	if event is InputEventMouseButton:
		var i := _cell_at(event.position)
		_focus_cell(i)
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				pressed = i
			else:
				if pressed == i:
					open_shell(i)
				pressed = -1
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			mark(i)

func _unhandled_key_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event.is_pressed() or event.is_echo():
		return
	if awaiting_pearl_choice:
		match event.keycode:
			KEY_1: _choose_pearl(PEARL_SELL)
			KEY_2: _choose_pearl(PEARL_TAKE)
			_: return
		get_viewport().set_input_as_handled()
		return
	if locked:
		return
	var i := maxi(0, hover)
	match event.keycode:
		KEY_LEFT: _focus_cell(i - 1 if i % Shoal.SIDE > 0 else i)
		KEY_RIGHT: _focus_cell(i + 1 if i % Shoal.SIDE < Shoal.SIDE - 1 else i)
		KEY_UP: _focus_cell(i - Shoal.SIDE if i >= Shoal.SIDE else i)
		KEY_DOWN: _focus_cell(i + Shoal.SIDE if i < Shoal.SIZE - Shoal.SIDE else i)
		KEY_ENTER, KEY_SPACE: open_shell(hover)
		KEY_F: mark(hover)
		KEY_C: cash_out()
		_: return
	get_viewport().set_input_as_handled()

func mark(i: int) -> void:
	if not locked and field.mark(i):
		sound.emit("flag")
		queue_redraw()

func _splash(mask: int, origin: int) -> void:
	for i in Shoal.SIZE:
		if mask & (1 << i):
			splashes[i] = time + _center(i).distance_to(_center(origin)) / 1800.0

func open_shell(i: int) -> void:
	if locked or i < 0:
		return
	var changed := field.reveal(i)
	if not changed:
		return
	_splash(changed, i)
	var bitten := (changed & field.clams) != 0
	if bitten:
		message = labels.bitten % Shoal.DOSE
		message_color = LIME
		sound.emit("bite")
	else:
		message = labels.gained % (Shoal.count(changed) * Shoal.PER_SHELL)
		message_color = GOLD
		sound.emit("splash")
	message_until = time + (1.2 if bitten else 0.72)
	_refresh_bank()
	if field.finished():
		locked = true
		bank.hide()
		_focus_cell(-1)
		if bitten:
			message = labels.forced
			message_until = time + 1.3
			queue_redraw()
			await get_tree().create_timer(1.15).timeout
			_finish()
		else:
			message = labels.found
			message_color = Color("d8a7ff")
			message_until = INF
			sound.emit("pearl")
			awaiting_pearl_choice = true
			_show_pearl_choices()
			queue_redraw()

func cash_out() -> void:
	if locked or not is_visible_in_tree():
		return
	locked = true
	_finish()

func _finish() -> void:
	var revealed := PackedInt32Array()
	for i in Shoal.SIZE:
		if field.opened & (1 << i):
			revealed.append(i)
	if pearl_choice >= 0:
		revealed.append(pearl_choice)
	harvested.emit(revealed)
	finished.emit()

# The board is drawn in the same 1920 × 1080 coordinate space as the event.
func _label(text: String, center: Vector2, px: int, tint := PAPER, bold := false) -> void:
	var font: Font = bold_font if bold else regular_font
	if center.x > GRID.end.x:
		px = _fitted_size(font, text, px, 392.0 - absf(center.x-LEDGER)*2.0)
	elif center.y > GRID.end.y:
		px = _fitted_size(font, text, px, GRID.size.x + 92.0)
	var pos := (center + Vector2(-font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x * 0.5,
		(font.get_ascent(px) - font.get_descent(px)) * 0.5)).round()
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 5, Color("030915ec"))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, tint)

func _ornament(center: Vector2, length: float) -> void:
	var v := Vector2(8, 0)
	var h := Vector2(0, 6)
	draw_colored_polygon(PackedVector2Array([center-v,center-h,center+v,center+h]), Color("e8be76"))
	for side in [-1, 1]:
		draw_line(center + v * side * 1.7, center + Vector2(length * side,0), Color("bf975ba6"), 2.0, true)

func _slab(rect: Rect2, cut: float, fill: Color, line: Color, width: float) -> void:
	var a := rect.position
	var b := rect.end
	var poly := PackedVector2Array([Vector2(a.x + cut,a.y),Vector2(b.x - cut,a.y),Vector2(b.x,a.y + cut),
		Vector2(b.x,b.y - cut),Vector2(b.x - cut,b.y),Vector2(a.x + cut,b.y),Vector2(a.x,b.y - cut),Vector2(a.x,a.y + cut)])
	draw_colored_polygon(poly, fill)
	poly.append(poly[0])
	draw_polyline(poly, line, width, true)

func _sprite(icon: Texture2D, center: Vector2, width: float, tint := Color.WHITE) -> void:
	var extent := icon.get_size() * (width / icon.get_width())
	draw_texture_rect(icon, Rect2(center - extent * 0.5, extent), false, tint)

func _draw() -> void:
	_label(labels.title, Vector2(990, 57), 43, GOLD, true)
	_ornament(Vector2(990, 101), 207)
	_slab(GRID.grow(21), 28, Color("061627ed"), Color("091024"), 9)
	_slab(GRID.grow(19), 25, Color("2a4354"), Color("c99a53"), 4)
	_slab(GRID.grow(11), 20, Color("081d2c"), Color("739da0"), 2)
	for corner in [GRID.position, GRID.end, Vector2(GRID.position.x, GRID.end.y), Vector2(GRID.end.x, GRID.position.y)]:
		draw_circle(corner, 9, Color("100e20"))
		draw_circle(corner, 6, Color("bd854f"))
		draw_circle(corner - Vector2(1,2), 3, Color("ffde99"))
	for i in Shoal.SIZE:
		_draw_shell(i)
	_label(labels.controls, Vector2(990, 1012), 26, PAPER)
	_draw_status()

func _draw_shell(i: int) -> void:
	var bit := 1 << i
	var center := _center(i)
	var age := time - float(splashes.get(i, -10.0))
	if age > 0.65:
		splashes.erase(i)
	var revealed := (field.opened & bit) != 0 and age >= 0.0
	var marked := (field.flags & bit) != 0
	var hot := i == hover
	var danger := revealed and (field.clams & bit) != 0
	var rect := Rect2(center - Vector2(64,64), Vector2(128,128))
	var fill := Color("273f61") if not revealed else Color("101f37")
	if danger:
		fill = Color("33502f")
	elif marked:
		fill = Color("322d47")
	if hot:
		fill = fill.lightened(0.12)
	_slab(rect, 12, fill, Color("86ffff") if hot else Color("47688c") if not revealed else Color("1d3850"), 3 if hot else 2)
	if not revealed:
		var tint := Color("6c7590") if marked else Color("d9f3ff") if not hot else Color.WHITE
		draw_set_transform(center + Vector2(0, -3 if hot else 1), 0.065 * sin(i * 44.0))
		_sprite(shell, Vector2(0, 6), 91, Color("040915ce"))
		_sprite(shell, Vector2.ZERO, 99 if hot else 90, tint)
		draw_set_transform(Vector2.ZERO)
		if marked:
			_sprite(FLAG, center + Vector2(5,-8), 85)
	elif danger:
		_sprite(venom, center, 93 + 25 * maxf(0,1-age*3.0))
	elif field.clues[i]:
		_label(str(field.clues[i]), center + Vector2(0,-3), 64, Color(NUMBERS[field.clues[i]]), true)
	else:
		draw_circle(center, 4.0, Color("356378"))
	if age >= 0.0 and age <= 0.65:
		var p := age / 0.65
		var c := LIME if danger else AQUA
		c.a = (1.0-p) * 0.85
		draw_arc(center, 20.0 + 43.0 * p, 0.0, TAU, 40, c, 3.0 * (1.0-p)+0.5, true)
		for drop in 6:
			var offset := Vector2.from_angle(drop * TAU / 6 + i) * (20.0 + p * 41.0)
			offset.y -= 25.0 * sin(p * PI)
			draw_circle(center + offset, 5.5 - 3.8 * p, c)

func _draw_status() -> void:
	var x := LEDGER
	var poison := field.poison()
	_label(labels.loot, Vector2(x,185), 32, PAPER, true)
	_ornament(Vector2(x,222), 160)
	draw_texture_rect(coin, Rect2(x-95,252,60,60), false)
	_label(str(field.gold()), Vector2(x+34,278), 54, GOLD, true)
	_label(labels.safe % [field.safe_count(), Shoal.SAFE, Shoal.PER_SHELL], Vector2(x,351), 25)
	_sprite(FLAG, Vector2(x-126,423), 33)
	_label(labels.flags % [Shoal.LIVE,Shoal.count(field.flags),field.bites()], Vector2(x+23,420), 23, AQUA)
	_label(labels.rules, Vector2(x,478), 24, AQUA)
	_ornament(Vector2(x,528), 160)
	draw_texture_rect(venom, Rect2(x-150,559,56,56), false)
	_label(labels.poison % poison, Vector2(x+32,584), 28, LIME, true)
	_label(labels.bites, Vector2(x,647), 24)
	if poison:
		_label(labels.loss % (poison * (poison+1) >> 1), Vector2(x,705), 24, Color("ffb18e"))
	else:
		_label(labels.stop, Vector2(x,705), 24, AQUA)
	if time < message_until:
		_label(message, Vector2(x,767), 29, message_color, true)
	if not locked:
		_label(labels.sell % Shoal.SELL_GOLD, Vector2(x,960), 23, GOLD)
		_label(labels.take % [Shoal.SAFE * Shoal.PER_SHELL,Shoal.DOSE] if allow_removal else labels.locked, Vector2(x,1000), 22, PAPER)
