extends Control

signal matched(first_index: int, second_index: int)
signal flip_sound(face_up: bool)
signal hover_card(slot: Control, index: int)
signal finished

const FLIP_TIME := 0.12

var identities: PackedInt32Array
var labels: PackedStringArray
var create_face: Callable
var remaining := 0
var first := -1
var locked := true
var matches := 0
var prediction := false

func set_prediction(enabled: bool) -> void:
	if prediction == enabled:
		return
	prediction = enabled
	if is_node_ready():
		for i in identities.size():
			_sync_face(i)

# The back is the actual state. A translucent preview never counts as a flip.
func _sync_face(i: int) -> void:
	var slot := _slot(i)
	var face := slot.get_node("Flip/Face") as Control
	var down := slot.get_node("Flip/Back").visible as bool
	face.visible = not down or (prediction and not slot.disabled)
	face.modulate.a = 0.68 if down else 1.0
	if face.visible and face.get_child_count() == 0:
		var card: Control = create_face.call(i)
		card.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
		face.add_child(card)

func configure(ids: PackedInt32Array, attempts: PackedStringArray, factory: Callable) -> void:
	identities = ids
	labels = attempts
	remaining = labels.size() - 1
	create_face = factory

func _ready() -> void:
	if get_parent() == get_tree().root and OS.has_feature("editor"):
		get_tree().change_scene_to_file.call_deferred("res://Sts2BalanceMod/scenes/events/custom/match_and_keep/match_and_keep.tscn")
		return
	if identities.size() != $Grid.get_child_count() or remaining < 1:
		push_error("Match and Keep needs one identity per slot and an attempt limit.")
		finished.emit()
		return
	$Attempts.text = labels[remaining]
	$Grid.modulate.a = 0.0
	for i in identities.size():
		var slot := _slot(i)
		slot.pressed.connect(_choose.bind(i))
		slot.focus_entered.connect(_highlight.bind(i, true))
		slot.focus_exited.connect(_highlight.bind(i, false))
		slot.mouse_entered.connect(slot.grab_focus)
		slot.mouse_exited.connect(slot.release_focus)
		_sync_face(i)
	_update_neighbors()
	await get_tree().process_frame
	$Grid.modulate.a = 1.0
	var deal := create_tween().set_parallel()
	for slot in $Grid.get_children():
		var delay := slot.get_index() * 0.025
		deal.tween_property(slot, "modulate:a", 1.0, 0.24).from(0.0).set_delay(delay)
		deal.tween_property(slot, "position:y", slot.position.y, 0.35).from(slot.position.y + 390.0).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await deal.finished
	locked = false

func _slot(index: int) -> TextureButton:
	return $Grid.get_child(index)

func default_focus() -> Control:
	for slot in $Grid.get_children():
		if not slot.disabled:
			return slot
	return null

func _update_neighbors() -> void:
	var cols: int = $Grid.columns
	var rows: int = $Grid.get_child_count() / cols
	for slot in $Grid.get_children():
		if slot.disabled:
			continue
		var i: int = slot.get_index()
		var cell := Vector2i(i % cols, i / cols)
		for direction in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			var step: Vector2i = [Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN][direction]
			var dest := cell
			for k in maxi(rows, cols):
				dest += step
				var other := _slot(posmod(dest.y, rows) * cols + posmod(dest.x, cols))
				if not other.disabled:
					slot.set_focus_neighbor(direction, slot.get_path_to(other))
					break

func _highlight(i: int, active: bool) -> void:
	var slot := _slot(i)
	slot.scale = Vector2.ONE * (1.05 if active else 1.0)
	slot.z_index = int(active)
	slot.get_node("Flip/Back").modulate = Color(1.13, 1.1, 1.0) if active else Color.WHITE
	if active and not slot.get_node("Flip/Back").visible and not slot.disabled:
		hover_card.emit(slot, i)
	else:
		hover_card.emit(slot, -1)

func _flip(i: int, up: bool) -> void:
	var slot := _slot(i)
	var flip := slot.get_node("Flip") as Node2D
	if not up:
		hover_card.emit(slot, -1)
	var tween := create_tween()
	tween.tween_property(flip, "scale:x", 0.01, FLIP_TIME * 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		flip.get_node("Back").visible = not up
		flip.get_node("Frame").visible = not up
		_sync_face(i)
		if not up:
			hover_card.emit(slot, -1)
		if up and slot.has_focus():
			hover_card.emit(slot, i))
	tween.tween_property(flip, "scale:x", 1.0, FLIP_TIME * 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tween.finished

func _choose(i: int) -> void:
	if locked or _slot(i).disabled or first == i:
		return
	locked = true
	flip_sound.emit(true)
	await _flip(i, true)
	if first < 0:
		first = i
		locked = false
		return

	var a := first
	first = -1
	if identities[a] == identities[i]:
		await get_tree().create_timer(0.6).timeout
		var collect := create_tween().set_parallel()
		for index in [a, i]:
			var slot := _slot(index)
			hover_card.emit(slot, -1)
			slot.disabled = true
			slot.focus_mode = FOCUS_NONE
			slot.mouse_filter = MOUSE_FILTER_IGNORE
			var flip := slot.get_node("Flip") as Node2D
			collect.tween_property(flip, "position", $Grid.size * 0.5 - slot.position, 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
			collect.tween_property(flip, "modulate:a", 0.0, 0.18).set_delay(0.32)
		await collect.finished
		matches += 1
		matched.emit(a, i)
		_update_neighbors()
		var next := default_focus()
		if next:
			next.grab_focus()
	else:
		await get_tree().create_timer(1.25).timeout
		# Both cards turn back together, so play the deal sound only once.
		flip_sound.emit(false)
		_flip(a, false)
		await _flip(i, false)
	remaining -= 1
	$Attempts.text = labels[remaining]
	if remaining > 0 and matches * 2 < identities.size():
		locked = false
		return
	await get_tree().create_timer(0.75).timeout
	var end := create_tween().set_parallel()
	end.tween_property($Grid, "position:y", size.y + 30.0, 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	end.tween_property(self, "modulate:a", 0.0, 0.4)
	await end.finished
	finished.emit()

func _exit_tree() -> void:
	for slot in $Grid.get_children():
		hover_card.emit(slot, -1)
