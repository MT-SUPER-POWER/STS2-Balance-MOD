extends Control

signal finished
signal sound(cue: String)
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
const NUMBERS := ["", "87dcff", "a7f689", "ff8971", "d39eff", "ffcc65", "88ffde", "f9eaba"]

var field: Shoal
var assets: RefCounted
var shell: Texture2D
var coin: Texture2D
var venom: Texture2D
var bank: Control
var hover := -1
var pressed := -1
var locked := false
var time := 0.0
var splashes: Dictionary = {}
var message := ""
var message_until := 0.0
var message_color := GOLD

func _init(model: Shoal, ui: RefCounted) -> void:
	field = model
	assets = ui
	name = "TidePool"
	shell = load("res://images/atlases/power_atlas.sprites/hardened_shell_power.tres")
	custom_minimum_size = Vector2(1920, 1080)
	set_anchors_and_offsets_preset(PRESET_CENTER)
	coin = load("res://images/atlases/ui_atlas.sprites/top_bar/top_bar_gold.tres")
	venom = load("res://images/atlases/power_atlas.sprites/poison_power.tres")

func _ready() -> void:
	size = custom_minimum_size
	position = (get_parent().size - size) / 2.0
	bank = assets.make_option("", cash_out)
	bank.name = "CashOut"
	add_child(bank)
	bank.custom_minimum_size = Vector2(394, 100)
	bank.update_minimum_size()
	bank.reset_size()
	bank.position = Vector2(LEDGER - 197, 817)
	bank.pivot_offset = bank.size / 2.0
	var text := bank.get_node("%Text") as RichTextLabel
	text.size.x = 318
	text.position.x = 38
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.add_theme_font_size_override("bold_font_size", 29)
	bank.focus_mode = Control.FOCUS_NONE
	mouse_exited.connect(func(): _focus_cell(-1))
	_refresh_bank()
	_splash(field.start, 0)

func _refresh_bank() -> void:
	bank.get_node("%Text").text = "[b][color=#ffda68]收手[/color][/b]　带走 %d 金币" % field.gold()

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
	if locked or not is_visible_in_tree() or not event.is_pressed() or event.is_echo():
		return
	var i := maxi(0, hover)
	match event.keycode:
		KEY_LEFT: _focus_cell(i - 1 if i % Shoal.SIDE > 0 else i)
		KEY_RIGHT: _focus_cell(i + 1 if i % Shoal.SIDE < Shoal.SIDE - 1 else i)
		KEY_UP: _focus_cell(i - Shoal.SIDE if i >= Shoal.SIDE else i)
		KEY_DOWN: _focus_cell(i + Shoal.SIDE if i < Shoal.SIZE - Shoal.SIDE else i)
		KEY_ENTER, KEY_SPACE: open_shell(hover)
		KEY_F: mark(hover)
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
		message = "被咬了！  中毒 +%d" % Shoal.DOSE
		message_color = LIME
		sound.emit("bite")
	else:
		message = "+%d 金币" % (Shoal.count(changed) * Shoal.PER_SHELL)
		message_color = GOLD
		sound.emit("splash")
	message_until = time + (1.2 if bitten else 0.72)
	_refresh_bank()
	if field.finished():
		locked = true
		bank.hide()
		_focus_cell(-1)
		message = "快上岸！" if bitten else "发现了黑珍珠！"
		message_until = time + 1.3
		queue_redraw()
		await get_tree().create_timer(1.15).timeout
		finished.emit()

func cash_out() -> void:
	if locked or not is_visible_in_tree():
		return
	locked = true
	finished.emit()

# The board is drawn in the same 1920 × 1080 coordinate space as the event.
func _label(text: String, center: Vector2, px: int, tint := PAPER, bold := false) -> void:
	var font: Font = assets.bold if bold else assets.regular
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
	_label("下水采珠", Vector2(990, 57), 43, GOLD, true)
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
	_label("左键开蚌　·　右键插旗　·　标齐后点数字连开", Vector2(990, 1012), 26, PAPER)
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
	_label("本次收获", Vector2(x,185), 32, PAPER, true)
	_ornament(Vector2(x,222), 160)
	draw_texture_rect(coin, Rect2(x-95,252,60,60), false)
	_label(str(field.gold()), Vector2(x+34,278), 54, GOLD, true)
	_label("空蚌  %d / %d    ·    每只 %d 金币" % [field.safe_count(), Shoal.SAFE, Shoal.PER_SHELL], Vector2(x,351), 25)
	_sprite(FLAG, Vector2(x-126,423), 33)
	_label("活蚌 %d　插旗 %d　咬伤 %d" % [Shoal.LIVE,Shoal.count(field.flags),field.bites()], Vector2(x+23,420), 23, AQUA)
	_label("数字表示周围八格的活蚌数", Vector2(x,478), 24, AQUA)
	_ornament(Vector2(x,528), 160)
	draw_texture_rect(venom, Rect2(x-150,559,56,56), false)
	_label("下场战斗   %d 层中毒" % poison, Vector2(x+32,584), 28, LIME, true)
	_label("每次被咬 +2 层，第三次上岸", Vector2(x,647), 24)
	if poison:
		_label("自然消退共失去 %d 点生命" % (poison * (poison+1) >> 1), Vector2(x,705), 24, Color("ffb18e"))
	else:
		_label("随时收手，保留当前金币", Vector2(x,705), 24, AQUA)
	if time < message_until:
		_label(message, Vector2(x,767), 29, message_color, true)
	if not locked:
		_label("找齐空蚌可选 %d 金币" % Shoal.SELL_GOLD, Vector2(x,960), 23, GOLD)
		_label("或 %d 金币、删牌、中毒 +%d 层" % [Shoal.SAFE * Shoal.PER_SHELL,Shoal.DOSE], Vector2(x,1000), 22, PAPER)
