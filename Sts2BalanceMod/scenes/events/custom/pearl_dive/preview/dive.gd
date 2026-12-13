@tool
extends "res://Sts2BalanceMod/scenes/events/preview/minigame_event.gd"

const Shoal := preload("../shoal.gd")
const Board := preload("../board.gd")
const Removal := preload("removal.gd")
const INTRO := "退潮了。栈桥下的淤泥里，散落着几十只下水道蚌。\n有几只露出了[gold]金灿灿的珍珠[/gold]。\n\n岸边的木牌上刻着两行小字。\n「死的随便拿。[green]活的会咬人。[/green]」"
var slot := 1
var board_seed := 0
var settled := false
var departed := false
var field: Shoal
var choices: Array[Callable] = []
var next_poison := 0
var banked := 0
var removed_card := ""
var pearl_choice := -1
@onready var wharf := $DefaultEventLayout/Portrait/LowTide/Illustration/Wharf
@onready var colony := $DefaultEventLayout/Portrait/LowTide/Illustration/Colony

func _ready() -> void:
	%Title.text = "请勿敲击"
	%EventDescription.text = format_text(INTRO)
	if Engine.is_editor_hint():
		return
	portrait.resized.connect(frame_art)

func prepare(ui: GameAssets, number: int, game_seed: int) -> void:
	assets = ui
	slot = number
	board_seed = game_seed
	effects.call("prepare")
	%Title.add_theme_font_override("font", assets.bold)
	%EventDescription.add_theme_font_override("normal_font", assets.regular)
	initial()

func play_cue(cue: String) -> void:
	if cue == "bite":
		colony.snap()
	if is_visible_in_tree():
		get_parent().sound(cue)

func _page(text: String) -> void:
	choices.clear()
	clear_options()
	%EventDescription.text = format_text(text)
	$DefaultEventLayout/VBoxContainer.show()
	refresh()

func _choice(title: String, detail: String, action: Callable) -> void:
	choices.append(action)
	add_option(title, detail, _choose.bind(action))

func _choose(action: Callable) -> void:
	if not is_visible_in_tree() or busy or not choices.has(action) or not $DefaultEventLayout/VBoxContainer.visible:
		return
	choices.clear()
	action.call()

func initial() -> void:
	if settled or field != null:
		return
	_page(INTRO)
	_choice("岸边拾荒", "获得 [gold]%d 金币[/gold]。" % Shoal.SHORE_GOLD, _settle.bind("你捡起几颗被浪冲上岸的珠子，鞋都没湿。", Shoal.SHORE_GOLD, 0))
	_choice("下水采珠", "每只空蚌值 [gold]5 金币[/gold]。每次被咬，下场战斗开始时获得 [green]2 层中毒[/green]。", start_game)

# An abandoned round (R / close) must not leave a suspended game or pay out.
func _overlay(game: Control, complete: Callable) -> void:
	busy = true
	active_game = game
	choices.clear()
	clear_options()
	effects.bind_game(game)
	game.finished.connect(func():
		game.tree_exited.connect(_resolve.bind(complete), CONNECT_ONE_SHOT)
		game.queue_free(), CONNECT_ONE_SHOT)
	add_child(game)
	refresh()

func _resolve(complete: Callable) -> void:
	if not busy or not is_inside_tree():
		return
	active_game = null
	busy = false
	complete.call()

func start_game() -> void:
	if busy or settled or field != null:
		return
	field = Shoal.new(board_seed)
	var table: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://Sts2BalanceMod/localization/zhs/events.json"))
	var labels := {}
	for key in table:
		if key.begins_with("STS2_BALANCE_MOD_EVENT_PEARL_DIVE.board."):
			labels[key.get_slice(".", 2)] = table[key]
	labels["sell_title"] = table.get("STS2_BALANCE_MOD_EVENT_PEARL_DIVE.pages.PEARL.options.SELL.title", "")
	labels["take_title"] = table.get("STS2_BALANCE_MOD_EVENT_PEARL_DIVE.pages.PEARL.options.TAKE.title", "")
	labels["locked_title"] = table.get("STS2_BALANCE_MOD_EVENT_PEARL_DIVE.pages.PEARL.options.TAKE_LOCKED.title", "")
	var board := Board.new()
	board.configure(field, labels, assets.regular, assets.bold, true)
	board.harvested.connect(func(opened: PackedInt32Array):
		pearl_choice = -1
		for value in opened:
			if value == Board.PEARL_SELL or value == Board.PEARL_TAKE:
				pearl_choice = value)
	board.sound.connect(play_cue)
	play_cue("splash")
	_overlay(board, _after_dive)

func _after_dive() -> void:
	if field.safe_count() == Shoal.SAFE:
		play_cue("pearl")
		colony.treasure = true
		if pearl_choice == Board.PEARL_TAKE:
			_remove_card()
		else:
			_settle("你朝巨蚌点点头。它也朝你点点头。", Shoal.SELL_GOLD, field.poison())
	elif field.bites() == Shoal.MAX_BITES:
		_settle("第三声脆响。\n你连滚带爬地上了岸，万幸，口袋还在。", field.gold(), field.poison())
	else:
		_settle("你把袋口扎紧，趁它们还没反应过来，退回栈桥。", field.gold(), field.poison())

func _remove_card() -> void:
	play_cue("bite")
	var selection := Removal.new(assets)
	selection.chosen.connect(func(title: String):
		removed_card = title
		colony.taken = true
		play_cue("remove"))
	_overlay(selection, _after_removal)

func _after_removal() -> void:
	_settle("蚌壳咬住了你的手。珍珠却带走了一段记忆。\n\n已移除 [blue]「%s」[/blue]。" % removed_card, field.gold(), field.poison()+Shoal.DOSE)

func _settle(story: String, amount: int, dose: int) -> void:
	if settled:
		return
	settled = true
	colony.treasure = false
	banked = amount
	next_poison = dose
	if amount > 0:
		story += "\n\n获得 [gold]%d 金币[/gold]。" % amount
		if is_visible_in_tree():
			get_parent().coins(amount)
	if dose > 0:
		story += "\n下场战斗开始时获得 [green]%d 层中毒[/green]。" % dose
	_page(story)
	_choice("离开", "", get_parent().leave.bind(slot))

func event_key(keycode: Key) -> void:
	if keycode >= KEY_1 and keycode <= KEY_2 and keycode - KEY_1 < choices.size():
		_choose(choices[keycode - KEY_1])

func key_hint() -> String:
	if active_game is Removal:
		return "选择要移除的牌"
	if active_game is Board:
		return "左键开蚌    右键插旗    方向键 / 回车 / F"
	return "1  离开" if settled else "1–2  选择"

func refresh() -> void:
	if not is_visible_in_tree() or not assets.option_scene:
		return
	wharf.set_effects(animated, busy)
	colony.animated = animated
	colony.playing = busy
	colony.modulate = Color("8799b9") if busy else Color.WHITE
	get_window().title = "请勿敲击 · 玩家 %d   |   %s    F1–F4  切换玩家    R  重置试玩    V  光效    M  %s    Esc  关闭" % [slot, key_hint(), "开启声音" if get_parent().muted else "静音"]
