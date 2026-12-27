extends Control

signal finished

@onready var wheel: Sprite2D = $Center/Assembly/Wheel
@onready var spin: TextureButton = $Center/Spin
var sector := -1
var spinning := false
var background: Sprite2D
var last_angle := 0.0
var chase := 0.0
var prediction := false
var marker: Line2D
const SECTORS := 6

func set_prediction(enabled: bool) -> void:
	prediction = enabled
	if marker:
		marker.visible = enabled and not spinning and sector >= 0

func configure(result: int, volume: float) -> void:
	sector = result
	$Sound.volume_linear = volume

func _ready() -> void:
	if get_parent() == get_tree().root and OS.has_feature("editor"):
		get_tree().change_scene_to_file.call_deferred("res://Sts2BalanceMod/scenes/events/custom/wheel_of_change/wheel_of_change.tscn")
		return
	spin.pressed.connect(_spin)
	# Show the selected wedge on the artwork without changing its angle or the spin.
	marker = Line2D.new()
	marker.name = "Prediction"
	marker.default_color = Color("fff5a6")
	marker.width = 8.0
	marker.antialiased = true
	marker.closed = true
	marker.joint_mode = Line2D.LINE_JOINT_ROUND
	var radius := wheel.texture.get_width() * 0.43
	var half_arc := PI / SECTORS * 0.92
	for step in 25:
		marker.add_point(Vector2.from_angle(lerpf(-half_arc, half_arc, step / 24.0)) * radius)
	for step in 25:
		marker.add_point(Vector2.from_angle(lerpf(half_arc, -half_arc, step / 24.0)) * radius * 0.52)
	marker.rotation = sector * TAU / SECTORS
	wheel.add_child(marker)
	set_prediction(prediction)
	spin.disabled = true
	var enter := create_tween().set_parallel()
	enter.tween_property(self, "modulate:a", 1.0, 0.4).from(0.0)
	enter.tween_property($Center/Assembly, "position:y", 0.0, 0.86).from(-980.0).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	enter.tween_property(spin, "position:y", spin.position.y, 0.42).from(730.0).set_delay(0.52).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await enter.finished
	spin.disabled = false
	spin.grab_focus()

func default_focus() -> Control:
	return spin

func _process(delta: float) -> void:
	if spinning:
		if not is_instance_valid(background):
			return
		var travel := absf(wheel.rotation - last_angle)
		last_angle = wheel.rotation
		chase += travel * 0.30
		background.set_instance_shader_parameter("chase", chase)
		background.set_instance_shader_parameter("speed", minf(1.0, travel / maxf(0.001, delta * 25.0)))
		return
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.004)
	spin.scale = Vector2.ONE * (1.08 if spin.is_hovered() else 1.0 + pulse * 0.045)
	spin.modulate = Color.WHITE * (1.22 if spin.is_hovered() else 1.0 + pulse * 0.13)

func _spin() -> void:
	if spinning or spin.disabled or sector < 0:
		return
	spinning = true
	marker.hide()
	spin.disabled = true
	$Sound.play()
	create_tween().tween_property(spin, "position:y", 710.0, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	# The pointer is on the right. Increasing sector indices run clockwise on
	# the artwork, so rotate counterclockwise with a small visual-only jitter.
	var target := -(360.0 * 12.0 + sector * 360.0 / SECTORS + randf_range(-10.0, 10.0))
	var tween := create_tween()
	tween.tween_property(wheel, "rotation_degrees", target * 2.0 / 3.0, 2.0)
	tween.tween_property(wheel, "rotation_degrees", target, 3.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# A single soft swell during the existing one-second result hold.
	tween.tween_method(_light_result, 0.0, 1.0, 0.18).set_trans(Tween.TRANS_SINE)
	tween.tween_method(_light_result, 1.0, 0.0, 0.82).set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "modulate:a", 0.0, 0.6)
	tween.parallel().tween_property($Center/Assembly, "position:y", -980.0, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await tween.finished
	finished.emit()

func _light_result(intensity: float) -> void:
	if is_instance_valid(background):
		background.set_instance_shader_parameter("landing", intensity)
