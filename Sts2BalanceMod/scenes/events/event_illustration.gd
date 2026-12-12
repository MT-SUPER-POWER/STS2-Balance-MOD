@tool
extends Control

# Only scenes that mount this layer opt into full-art framing. The stock
# event sets the VFX position after adding it to the portrait.
const VFX_OFFSET := Vector2(268, 49)

@onready var portrait := get_parent().get_parent() as TextureRect

func _ready() -> void:
	if not portrait:
		return
	if not Engine.is_editor_hint():
		var layout := portrait.get_parent() as Control
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.scale = Vector2.ONE
		portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if layout:
			portrait.position = -layout.position
	portrait.resized.connect(_fit)
	_fit()

func _fit() -> void:
	if not portrait.texture:
		return
	# Preserve the original pixel coordinate system for lights and emitters.
	size = portrait.texture.get_size()
	var ratio := portrait.size / size
	scale = Vector2.ONE * minf(ratio.x, ratio.y)
	position = (portrait.size - size * scale) * 0.5 - VFX_OFFSET
