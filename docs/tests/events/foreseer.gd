extends SceneTree

const MATCH := preload("res://Sts2BalanceMod/scenes/events/custom/match_and_keep/minigame.tscn")
const WHEEL := preload("res://Sts2BalanceMod/scenes/events/custom/wheel_of_change/minigame.tscn")
const POOL := preload("res://Sts2BalanceMod/scenes/events/custom/pearl_dive/board.gd")
const SHOAL := preload("res://Sts2BalanceMod/scenes/events/custom/pearl_dive/shoal.gd")
var failed := false
var face_count := 0
var hovers: Array[int] = []

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, message: String) -> void:
	if not ok:
		printerr(message)
		failed = true

func face(_index: int) -> Control:
	face_count += 1
	return Control.new()

func run() -> void:
	Engine.time_scale = 4.0
	var overlay := Control.new()
	root.add_child(overlay)
	var game := MATCH.instantiate()
	var ids := PackedInt32Array([0,1,2,3,4,5,1,3,5,2,0,4])
	game.configure(ids, PackedStringArray(["0","1","2","3","4","5"]), face)
	game.hover_card.connect(func(_slot: Control, index: int): hovers.append(index))
	overlay.add_child(game)
	await create_timer(1.0).timeout
	check(face_count == 0, "Hidden cards created before opt-in")
	game.set_prediction(true)
	check(face_count == ids.size(), "Missing preview faces")
	game._highlight(0, true)
	check(hovers.back() == -1, "A preview emitted a real hover")
	check(game.remaining == 5 and game.first == -1 and game.matches == 0, "A preview counted as a flip")
	await game._choose(0)
	game.set_prediction(false)
	check(game._slot(0).get_node("Flip/Face").visible, "Toggling hid a real flip")
	check(not game._slot(1).get_node("Flip/Face").visible, "Hidden preview survived toggle off")
	game.set_prediction(true)
	await game._choose(1)
	check(game.remaining == 4 and game.matches == 0, "Mismatch changed")
	check(game._slot(0).get_node("Flip/Back").visible and game._slot(0).get_node("Flip/Face").visible, "No ghost after mismatch")
	await game._choose(0)
	await game._choose(10)
	check(game.matches == 1 and game.remaining == 3 and face_count == ids.size(), "Matching or face reuse changed")
	game.set_prediction(false)
	game.set_prediction(true)
	check(game._slot(0).disabled and game._slot(10).disabled, "Removed cards became playable")
	game.free()

	var board := POOL.new()
	for seed_value in 32:
		var model := SHOAL.new(seed_value)
		board.field = model
		board.set_prediction(false)
		for i in SHOAL.SIZE:
			check(not board._predict_bite(i), "Bite leaked while disabled")
		board.set_prediction(true)
		var hints := 0
		for i in SHOAL.SIZE:
			if board._predict_bite(i):
				hints |= 1 << i
		check(hints == model.clams, "Bite prediction differs from actual board")
		check(model.opened == model.start and model.flags == 0, "Preview altered the harvest")
		var live := hints & -hints
		var index := 0
		while (1 << index) != live:
			index += 1
		model.mark(index)
		check(board._predict_bite(index), "Flag changed the actual danger")
		model.mark(index)
		model.reveal(index)
		check(not board._predict_bite(index), "Opened shell retained its preview")
	board.free()

	for sector in 6:
		var wheel := WHEEL.instantiate()
		wheel.configure(sector, 0.0)
		overlay.add_child(wheel)
		check(not wheel.marker.visible, "Wheel prediction leaked before opt-in")
		wheel.set_prediction(true)
		check(wheel.marker.visible and is_equal_approx(wheel.marker.rotation, sector * TAU / 6.0), "Wrong wheel wedge")
		check(wheel.sector == sector and not wheel.spinning, "Prediction spun the wheel")
		wheel.set_prediction(false)
		check(not wheel.marker.visible, "Wheel preview still visible")
	# Finish each board's entry tween before disposing its signal wait.
	await create_timer(1.1).timeout
	overlay.free()
	await process_frame
	if not failed:
		print("PASS: Match and Keep flips, 32 Pearl Dive layouts, 6 Wheel of Change sectors")
	quit(1 if failed else 0)
