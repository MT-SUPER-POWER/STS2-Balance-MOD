extends Control

const GameAssets := preload("res://Sts2BalanceMod/scenes/events/preview/game_assets.gd")
const GoldSound := preload("res://Sts2BalanceMod/scenes/events/preview/gold_sound.gd")
const Actors := preload("res://Sts2BalanceMod/scenes/events/custom/dead_adventurer/preview/actors.gd")
const PREFIX := "STS2_BALANCE_MOD_EVENT_DEAD_ADVENTURER.pages."
const TYPES := ["SENTRIES", "NOB", "LAGAVULIN"]
const TITLES := ["哨兵", "地精大块头", "乐嘉维林"]
const PLANS := ["第三次惊醒", "搜完三次", "立即惊醒", "随机"]
const RELIC := "res://Sts2BalanceMod/images/relics/Sundial.png"
var assets := GameAssets.new()
var gold_sound := GoldSound.new()
var actors := Actors.new()
var entries: Dictionary
var layout: Control
var options: Control
var text: RichTextLabel
var enemy := 0
var plan := 0
var start_chance := 25
var page := ""
var remaining: Array[String] = []
var muted := false
var busy := false
@onready var effects := $Stage/SearchAtmosphere

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("08070d"))
	entries = JSON.parse_string(FileAccess.get_file_as_string("res://Sts2BalanceMod/localization/zhs/events.json"))
	var pack := GameAssets.find_game_pack()
	if FileAccess.file_exists(pack):
		_mount(pack)
	else:
		var picker := FileDialog.new()
		picker.access = FileDialog.ACCESS_FILESYSTEM
		picker.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		picker.use_native_dialog = true
		picker.add_filter("SlayTheSpire2.pck", "选择游戏目录里的 SlayTheSpire2.pck")
		picker.file_selected.connect(_mount)
		add_child(picker)
		picker.popup_centered_ratio()

func _mount(pack: String) -> void:
	if not assets.mount(pack, ["res://src/Core/Nodes/Events/NCombatEventLayout.cs"]):
		return
	layout = load("res://scenes/events/combat_event_layout.tscn").instantiate()
	add_child(layout)
	options = layout.get_node("%OptionsContainer")
	text = layout.get_node("%EventDescription")
	text.add_theme_font_override("normal_font", assets.regular)
	text.add_theme_font_override("bold_font", assets.bold)
	text.modulate.a = 1.0
	layout.get_node("%SharedEventLabel").hide()
	# Only use the configured installation for native extensions, not a picked PCK's neighbours.
	actors.mount(GameAssets.find_game_pack(), $Stage/Actors)
	add_child(gold_sound)
	gold_sound.setup(GameAssets.find_game_pack())
	$Stage.resized.connect(_place)
	_place()
	effects.configure($Stage/Enemies, options)
	_restart()

func _place() -> void:
	$Stage/Actors.position = ($Stage.size - Vector2(1920,1080)) * 0.5
	$Stage/Enemies.position = $Stage/Actors.position

func _restart() -> void:
	gold_sound.stop()
	remaining.assign(["Gold", "Relic", "Nothing"])
	if plan == 3:
		remaining.shuffle()
	actors.enemies(enemy, $Stage/Enemies)
	effects.start_search(enemy)
	_page("INITIAL")

func _refresh() -> void:
	if muted or not effects.enhanced:
		gold_sound.stop()
	for player in [effects.ambience, effects.sign_player, effects.alert]:
		player.stream_paused = muted or not effects.enhanced
	get_window().title = "冒险者尸体 · %s · %s  |  1 / 2 选择   E 敌人   P 路线   A 进阶   R 重来   空格 对比   Tab 界面   M 静音   Esc 退出" % [TITLES[enemy], PLANS[plan]]

func _page(next: String) -> void:
	page = next
	var key := PREFIX + page + ".description"
	if page == "INITIAL":
		key += "." + TYPES[enemy]
	text.text = GameAssets.format_text(entries[key].format({"SearchGold": 30}))
	for old in options.get_children():
		old.queue_free()
	if page == "FIGHT":
		_button("FIGHT.options.ENTER_COMBAT", 0)
	elif page == "SUCCESS" or page == "LEAVE":
		options.add_child(assets.make_option("[gold][b]继续[/b][/gold]", _restart))
	else:
		_button("INITIAL.options.SEARCH", 0)
		_button("INITIAL.options.LEAVE", 1)
	_refresh()

func _button(key: String, index: int) -> void:
	var title: String = entries[PREFIX + key + ".title"]
	var desc: String = entries[PREFIX + key + ".description"]
	desc = desc.format({"EncounterChance": start_chance + 25 * effects.searches})
	var content := "[gold][b]" + title + "[/b][/gold]"
	if not desc.is_empty():
		content += "\n" + desc
	options.add_child(assets.make_option(GameAssets.format_text(content), _choose.bind(index)))

func _choose(index: int) -> void:
	if busy:
		return
	if page in ["FIGHT", "LEAVE", "SUCCESS"]:
		if index != 0:
			return
		if page == "FIGHT":
			busy = true
			effects.begin_combat()
			layout.hide()
			await get_tree().create_timer(1.65).timeout
			layout.show()
			busy = false
		_restart()
		return
	if index == 1:
		effects.leave()
		_page("LEAVE")
		return
	var fight := plan == 2 or (plan == 0 and remaining.size() == 1)
	if plan == 3:
		fight = randi_range(0, 99) < start_chance + 25 * effects.searches
	if fight:
		effects.awaken()
		_page("FIGHT")
	else:
		var reward: String = remaining.pop_front()
		effects.found(reward, 3 - remaining.size(), load(RELIC) if reward == "Relic" else null)
		# At exactly 30 gold PlayerCmd uses gold_1. Only the preview simulates the payout.
		if reward == "Gold" and not muted and effects.enhanced:
			gold_sound.play(1, 1.0)
		_page("SUCCESS" if remaining.is_empty() else reward.to_upper())

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		get_tree().quit()
		return
	if busy or not layout:
		return
	match event.keycode:
		KEY_1, KEY_2:
			_choose(event.keycode - KEY_1)
		KEY_R:
			_restart()
		KEY_E:
			enemy = (enemy + 1) % TYPES.size()
			_restart()
		KEY_P:
			plan = (plan + 1) % PLANS.size()
			_restart()
		KEY_A:
			start_chance = 35 if start_chance == 25 else 25
			_restart()
		KEY_TAB:
			layout.visible = not layout.visible
		KEY_SPACE:
			effects.set_enhanced(not effects.enhanced)
		KEY_M:
			muted = not muted
	_refresh()
