extends Node2D

# Wither is unbounded. Material density approaches a visual limit; each upgrade
# still sends a fresh wave up the card, regardless of the current portrait.
const SHADER := preload("wither_tide.gdshader")
const FX := "res://images/vfx/monsters/aeon_glass/"
const Grip := preload("wither_grip.gd")
const HOT := Color("ef247d")
const COLD := Color("baf6df")
var mist := ShaderMaterial.new()
var dust := Node2D.new()
var grip := Grip.new()
var hourglass: Texture2D
var ember: Texture2D
var clock := 0.0
var level := 0
var strength := 0.0
var age := 0.0

func _ready() -> void:
	var rim := ColorRect.new()
	rim.position = Vector2(-192, -256)
	rim.size = Vector2(384, 512)
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rim.show_behind_parent = true
	mist.shader = SHADER
	mist.set_shader_parameter("vapor", load(FX + "aeonglass_scrolling_smoke.png"))
	mist.set_shader_parameter("grain", load("res://images/vfx/noise_cloud_seamless.png"))
	rim.material = mist
	add_child(rim)
	hourglass = load(FX + "aeonglass_whither_particle.png")
	ember = load("res://images/vfx/common/common_glow_speck.png")
	var blend := CanvasItemMaterial.new()
	blend.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	dust.material = blend
	dust.draw.connect(_dust)
	add_child(dust)
	# Keep embers and the thin hourglass imprint behind the small joints.
	add_child(grip)

func pose(time: float, upgrades: int, since_upgrade: float) -> void:
	clock = time
	level = upgrades
	age = since_upgrade
	strength = level / (3.0 + level)
	mist.set_shader_parameter("phase", clock)
	mist.set_shader_parameter("strength", strength)
	mist.set_shader_parameter("surge_age", minf(2, age))
	grip.pose(time, level, age)
	dust.queue_redraw()

func _dust() -> void:
	for i in 62:
		var side := -1.0 if i % 2 else 1.0
		var life := fposmod(clock * (0.47 + 0.14 * sin(i * 5.0)) + i * 0.618, 1.0)
		var amount := sin(PI * life)
		var pos := Vector2(side * (145 + 10 * sin(9.0 * life + i * 1.5) + 14 * life), 185 - fposmod(i * 44.62 + life * 92, 372))
		var scale_px := 2.0 + (i % 5) * 2.0
		var col := COLD if i % 5 < 2 else HOT
		dust.draw_texture_rect(ember, Rect2(pos - Vector2.ONE * scale_px, Vector2.ONE * (scale_px * 2)), false, Color(col, amount * 0.78))
	# The fleeting Aeonglass imprint marks a new wave, never a level count.
	if age < 1.0:
		for side in [-1, 1]:
			var pos := Vector2(side * (153 + 18 * age), 162 - 301 * age)
			var size_px := Vector2(22, 39) * (0.78 + age * 0.54)
			dust.draw_texture_rect(hourglass, Rect2(pos - size_px * 0.5, size_px), false, Color(COLD, sin(age * PI) * 0.84))
