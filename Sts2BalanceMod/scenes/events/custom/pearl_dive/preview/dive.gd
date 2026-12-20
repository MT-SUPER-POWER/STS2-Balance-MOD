@tool
extends "res://Sts2BalanceMod/scenes/events/preview/minigame_event.gd"

const Shoal := preload("../shoal.gd")
const Board := preload("../board.gd")
const Removal := preload("removal.gd")
const PEARL_POISON := 4
const INTRO := "退潮了。栈桥下的淤泥里，散落着几十只下水道蚌。\n有几只露出了[gold]金灿灿的珍珠[/gold]。\n\n岸边的木牌上刻着两行小字。\n「死的随便拿。[green]活的会咬人。[/green]」"
var slot := 1
var board_seed := 0
var settled := false
var returned := false
var field: Shoal
var choices: Array[Callable] = []
var next_poison := 0
var banked := 0
var removed_card := ""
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
	prefix = "STS2_BALANCE_MOD_EVENT_PEARL_DIVE."
	entries = JSON.parse_string(FileAccess.get_file_as_string("res://Sts2BalanceMod/localization/zhs/events.json"))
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
	refresh()

func _choose(action: Callable) -> void:
	if not is_visible_in_tree() or busy or not choices.has(action) or not $DefaultEventLayout/VBoxContainer.visible:
		return
	get_parent().vote(slot, choices.find(action))

func initial() -> void:
	if settled or field != null:
		return
	_page(INTRO)
	var options := prefix + "pages.INITIAL.options."
	_choice(entries[options + "SCAVENGE.title"], entries[options + "SCAVENGE.description"].format({"ShoreGold": Shoal.SHORE_GOLD}),
		_settle.bind("SHORE", Shoal.SHORE_GOLD, 0))
	_choice(entries[options + "DIVE.title"], entries[options + "DIVE.description"].format({"Bite": Shoal.DOSE}), start_game)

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
	var labels := {}
	for key in entries:
		if key.begins_with(prefix + "board."):
			labels[key.get_slice(".", 2)] = entries[key]
	var board := Board.new()
	board.configure(field, labels, assets.regular, assets.bold)
	board.sound.connect(play_cue)
	play_cue("splash")
	_overlay(board, _after_dive)

func _after_dive() -> void:
	returned = true
	_page(entries[prefix + "pages.WAIT.description"])
	get_parent().check_boards()

func show_result(all_clear: bool) -> void:
	if not all_clear:
		var page := "PARTIAL" if field.cleared() else ("FORCED" if field.finished() else "STOP")
		_settle(page, field.gold(), field.poison())
		return
	colony.treasure = true
	var values := {"Loot": field.gold(), "Poison": field.poison(), "Sale": Shoal.SELL_GOLD,
		"PearlPoison": PEARL_POISON, "TotalPoison": field.poison() + PEARL_POISON}
	var page_key := prefix + "pages.PEARL."
	_page(entries[page_key + "description"].format(values))
	_choice(entries[page_key + "options.SELL.title"], entries[page_key + "options.SELL.description"].format(values),
		_settle.bind("SELL", Shoal.SELL_GOLD, field.poison()))
	_choice(entries[page_key + "options.TAKE.title"], entries[page_key + "options.TAKE.description"].format(values), _remove_card)

func _remove_card() -> void:
	play_cue("bite")
	var selection := Removal.new(assets)
	selection.chosen.connect(func(title: String):
		removed_card = title
		colony.taken = true
		play_cue("remove"))
	_overlay(selection, _after_removal)

func _after_removal() -> void:
	_settle("TAKE", field.gold(), field.poison() + PEARL_POISON)

func _settle(page: String, amount: int, dose: int) -> void:
	if settled:
		return
	settled = true
	colony.treasure = false
	banked = amount
	next_poison = dose
	var story: String = entries[prefix + "pages." + page + ".description"].format({"Loot": amount, "Poison": dose})
	if page == "TAKE":
		story += "\n已移除 [blue]「%s」[/blue]。" % removed_card
	if is_visible_in_tree():
		get_parent().coins(amount)
	_page(story)
	var leave_key := prefix + ("pages.STOP." if page == "STOP" else "pages.RETURN.") + "options.LEAVE."
	_choice(entries[leave_key + "title"], entries[leave_key + "description"], get_tree().quit)

func event_key(keycode: Key) -> void:
	if keycode >= KEY_1 and keycode <= KEY_2 and keycode - KEY_1 < choices.size():
		_choose(choices[keycode - KEY_1])

func key_hint() -> String:
	if active_game is Removal:
		return "选择要移除的牌"
	if active_game is Board:
		return "左键开蚌    右键插旗    方向键 / 回车 / F"
	if returned and choices.is_empty():
		return "等待同伴上岸"
	return "1  离开" if settled else "1–2  选择"

func refresh() -> void:
	if not is_visible_in_tree() or not assets.option_scene:
		return
	wharf.set_effects(animated, busy)
	colony.animated = animated
	colony.playing = busy
	colony.modulate = Color("8799b9") if busy else Color.WHITE
	get_window().title = "请勿敲击 · 玩家 %d   |   %s    %s    F1–F4  切换玩家    R  重置试玩    V  光效    M  %s    Esc  关闭" % [slot, key_hint(), get_parent().vote_hint(), "开启声音" if get_parent().muted else "静音"]
