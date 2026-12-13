extends "res://Sts2BalanceMod/scenes/cards/witch_form/witch_form_vfx.gd"

var _clock := 0.0
var _cast_age := 0.0
var _attack_age := -5.0
var _hurt_age := -5.0
var _draw_age := -5.0
var _release_age := -5.0
var _dismissing := false
var _pending_hit_index := -1

func _ready() -> void:
	super._ready()
	flight.plan.reset_live()

func _process(delta: float) -> void:
	_clock += delta
	_cast_age += delta
	stack_pulse = maxf(0.0, stack_pulse - delta * 2.2)

	if _attack_age >= -1.0:
		_attack_age += delta
		if _attack_age > flight.plan.span + 2.2:
			_attack_age = -5.0
			_pending_hit_index = -1
			flight.plan.reset_live()

	if _hurt_age >= -1.0:
		_hurt_age += delta
		if _hurt_age > 1.6:
			_hurt_age = -5.0

	if _draw_age >= -1.0:
		_draw_age += delta
		if _draw_age > Flight.DRAW_LENGTH + 0.5:
			_draw_age = -5.0

	if _dismissing:
		_release_age += delta
		if _release_age >= 1.35:
			queue_free()
			return

	theatre.fit_viewport()
	sync_front_host()
	flight.zoom = maxf(0.1, absf(global_scale.x))
	pose(_clock, _cast_age, _draw_age, _release_age, _attack_age, _hurt_age)

func attach_combat(front_host: Node) -> void:
	attach_front_host(front_host)

func pulse_stack() -> void:
	stack_pulse = 1.0

func queue_pre_attack(target_global: Vector2) -> void:
	var pt := _to_target_3d(target_global)
	if _attack_age < 0.0 or flight.plan.count == 0 or _attack_age > flight.plan.time(flight.plan.count - 1) + 0.65:
		_attack_age = 0.0
		flight.plan.reset_live()
		flight.plan.add_live_hit(0.22, pt)
		_pending_hit_index = 0
	else:
		var next_t := maxf(_attack_age + 0.22, flight.plan.time(flight.plan.count - 1) + 0.22)
		_pending_hit_index = flight.plan.count
		flight.plan.add_live_hit(next_t, pt)

func trigger_attack_hit(target_global: Vector2) -> void:
	var pt := _to_target_3d(target_global)
	if _pending_hit_index >= 0:
		flight.plan.set_live_target(_pending_hit_index, pt)
		_pending_hit_index = -1
		return
	if _attack_age < 0.0 or flight.plan.count == 0 or _attack_age > flight.plan.time(flight.plan.count - 1) + 0.65:
		_attack_age = 0.0
		flight.plan.reset_live()
		flight.plan.add_live_hit(0.16, pt)
	else:
		var next_t := maxf(_attack_age + 0.14, flight.plan.time(flight.plan.count - 1) + 0.14)
		flight.plan.add_live_hit(next_t, pt)

func trigger_hurt() -> void:
	_hurt_age = 0.0

func trigger_draw(deck_global: Vector2, hand_global: Vector2, has_ui_anchors: bool) -> void:
	if has_ui_anchors and get_viewport() != null:
		flight.deck = theatre.point_at(deck_global, 118.0)
		flight.destination = theatre.point_at(hand_global, 26.0)
		var vr := get_viewport().get_visible_rect()
		flight.reveal = theatre.point_at(vr.position + Vector2(vr.size.x * 0.445, vr.size.y * 0.427), 139.0)
	else:
		flight.deck = Vector3(-260.0, -40.0, 118.0)
		flight.reveal = Vector3(110.0, 180.0, 139.0)
		flight.destination = Vector3(240.0, -60.0, 26.0)
	_draw_age = 0.0

func dismiss() -> void:
	if not _dismissing:
		_dismissing = true
		_release_age = 0.0

func _to_target_3d(target_global: Vector2) -> Vector3:
	var local := to_local(target_global)
	return Vector3(local.x, -local.y, 0.0)
