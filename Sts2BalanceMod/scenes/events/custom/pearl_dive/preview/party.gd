extends Control

# Standalone playtest. F1–F4 add players before the first vote, then switch between their boards.
# One pack mount and audio mixer per window. Each diver owns its own board.
const Diver := preload("dive.tscn")
const GameAssets := preload("res://Sts2BalanceMod/scenes/events/preview/game_assets.gd")
const GoldSound := preload("res://Sts2BalanceMod/scenes/events/preview/gold_sound.gd")
const Samples := preload("res://Sts2BalanceMod/scenes/events/preview/sample_cards.gd")
const SOUNDS := {
	"splash": ["potion_slosh_1.mp3", -13.0, 1.18],
	"bite": ["hiss.mp3", -10.0, 0.93],
	"flag": ["ui_click.wav", -13.0, 1.04],
	"pearl": ["dark_orb_channel.mp3", -9.0, 1.1],
	"remove": ["card_exhaust.mp3", -11.0, 1.0],
}
var assets := GameAssets.new()
var purse := GoldSound.new()
var clips := {}
var seats := {}
var current := 1
var started := false
var votes := {}
var run_seed := randi()
var muted := false

func _ready() -> void:
	var pack := GameAssets.find_game_pack()
	if FileAccess.file_exists(pack):
		_mount(pack)
	else:
		var picker := FileDialog.new()
		picker.access = FileDialog.ACCESS_FILESYSTEM
		picker.use_native_dialog = true
		picker.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		picker.add_filter("SlayTheSpire2.pck", "选择游戏目录里的 SlayTheSpire2.pck")
		picker.file_selected.connect(_mount)
		add_child(picker)
		picker.popup_centered_ratio()

func _mount(pack: String) -> void:
	if not assets.mount(pack, Samples.SCRIPTS):
		return
	add_child(purse)
	purse.setup(GameAssets.find_game_pack())
	for cue in SOUNDS:
		var player := AudioStreamPlayer.new()
		var info: Array = SOUNDS[cue]
		player.stream = load("res://debug_audio/" + info[0])
		player.volume_db = info[1]
		player.pitch_scale = info[2]
		add_child(player)
		clips[cue] = player
	seats[1] = $Player1
	$Player1.prepare(assets, 1, run_seed)

func sound(cue: String) -> void:
	if not muted:
		clips[cue].play()

func coins(amount: int) -> void:
	if not muted:
		purse.play(3 if amount >= 100 else 2, 0.45)

func _quiet() -> void:
	purse.stop()
	for clip in clips.values():
		clip.stop()

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or seats.is_empty():
		return
	match event.keycode:
		KEY_F1, KEY_F2, KEY_F3, KEY_F4:
			view_player(1 + event.keycode - KEY_F1)
		KEY_M:
			muted = not muted
			_quiet()
			seats[current].refresh()
		KEY_R:
			# Test harness only. Never restart one player inside the same room.
			for diver in seats.values():
				remove_child(diver)
				diver.queue_free()
			seats.clear()
			started = false
			votes.clear()
			run_seed = randi()
			view_player(1)
		_:
			return
	get_viewport().set_input_as_handled()

func view_player(slot: int) -> void:
	if started and not seats.has(slot):
		return
	if seats.has(current):
		var previous: Control = seats[current]
		previous.hide()
		previous.process_mode = Node.PROCESS_MODE_DISABLED
	_quiet()
	current = slot
	if not seats.has(slot):
		var diver := Diver.instantiate()
		diver.name = "Player%d" % slot
		seats[slot] = diver
		add_child(diver)
		diver.prepare(assets, slot, run_seed)
	var active: Control = seats[current]
	active.process_mode = Node.PROCESS_MODE_INHERIT
	active.show()
	active.refresh()

func vote_hint() -> String:
	if not started:
		return "F2–F4 加入同伴"
	return "投票 %s" % str(votes) if not votes.is_empty() else ""

func vote(slot: int, choice: int) -> void:
	started = true
	votes[slot] = choice
	if votes.size() < seats.size() or not votes.values().all(func(v): return v == choice):
		seats[current].refresh()
		return
	votes.clear()
	if seats[current].settled:
		seats[current].choices[choice].call()
		return
	for diver in seats.values():
		diver.choices[choice].call()

func check_boards() -> void:
	var divers := seats.values()
	if divers.all(func(d): return d.returned):
		var all_clear := divers.all(func(d): return d.field.cleared())
		for diver in divers:
			diver.show_result(all_clear)
