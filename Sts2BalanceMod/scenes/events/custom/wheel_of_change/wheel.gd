extends Control

signal finished

@onready var wheel: Sprite2D = $Center/Assembly/Wheel
@onready var spin: TextureButton = $Center/Spin
var sector := -1
var spinning := false
var preview := false

func configure(result: int, volume: float) -> void:
	sector = result
	$Sound.volume_linear = volume

func _ready() -> void:
	preview = get_parent() == get_tree().root and OS.has_feature("editor")
	if preview:
		get_window().title = "大转盘 · 预览    |    点击箭头或按回车    R  重开    Esc  关闭"
		sector = randi_range(0, 5)
	spin.pressed.connect(_spin)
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

func _process(_delta: float) -> void:
	if not spinning:
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.004)
		spin.scale = Vector2.ONE * (1.08 if spin.is_hovered() else 1.0 + pulse * 0.045)
		spin.modulate = Color.WHITE * (1.22 if spin.is_hovered() else 1.0 + pulse * 0.13)

func _spin() -> void:
	if spinning or spin.disabled or sector < 0:
		return
	spinning = true
	set_process(false)
	spin.disabled = true
	$Sound.play()
	create_tween().tween_property(spin, "position:y", 710.0, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	# The pointer is on the right. Increasing sector indices run clockwise on
	# the artwork, so rotate counterclockwise with a small visual-only jitter.
	var target := -(360.0 * 12.0 + sector * 60.0 + randf_range(-10.0, 10.0))
	var tween := create_tween()
	tween.tween_property(wheel, "rotation_degrees", target * 2.0 / 3.0, 2.0)
	tween.tween_property(wheel, "rotation_degrees", target, 3.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_interval(1.0)
	tween.tween_property(self, "modulate:a", 0.0, 0.6)
	tween.parallel().tween_property($Center/Assembly, "position:y", -980.0, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await tween.finished
	finished.emit()
	if preview:
		get_tree().reload_current_scene.call_deferred()

func _unhandled_key_input(event: InputEvent) -> void:
	if preview and event.is_pressed() and not event.is_echo():
		if event.keycode == KEY_R:
			get_tree().reload_current_scene()
		elif event.keycode == KEY_ESCAPE:
			get_tree().quit()
