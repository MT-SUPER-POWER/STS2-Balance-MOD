extends Node2D

const CHOICES := ["TRIBUTE_ROMEO", "TRIBUTE_POINTY", "TRIBUTE_BEAR"]
const COLORS := [Color("ffbe29"), Color("65daff"), Color("ff6835")]
const COAL := Color("ff4910")
const HEARTH := Vector2(136, 210)

@onready var chamber: Sprite2D = $Illustration/Lava
@onready var smoke: ColorRect = $Illustration/HeatHaze
@onready var mask: Sprite2D = $Illustration/RedMask
@onready var bowls := $Illustration/Votives.get_children()
@onready var offering := $Illustration/Remembrance
@onready var gold := $Illustration/Gold
@onready var cavern: AudioStreamPlayer = $Cavern
@onready var echoes := {"TRIBUTE_POINTY": $Pointy, "TRIBUTE_BEAR": $Bear}
var warmth := [0.5, 0.5, 0.5]
var has_mask := true
var hover := -1
var chosen := -1
var leaving := false
var elapsed := 0.0
var pace := 1.0

func _ready() -> void:
	(cavern.stream as AudioStreamOggVorbis).loop = true
	var layout := get_parent().get_parent()
	var buttons := layout.get_node_or_null("%OptionsContainer") if layout else null
	if buttons:
		buttons.child_entered_tree.connect(_watch_option)
		for button in buttons.get_children():
			_watch_option(button)

func _watch_option(button: Node) -> void:
	if button is Control:
		button.mouse_entered.connect(_focus.bind(button))
		button.focus_entered.connect(_focus.bind(button))
		button.mouse_exited.connect(_blur.bind(button))
		button.focus_exited.connect(_blur.bind(button))

func _focus(button: Control) -> void:
	# Locked and result pages have fewer buttons. Only the three tributes have a flame.
	if has_mask and chosen < 0 and not leaving and button.get_parent().get_child_count() == 4:
		hover = button.get_index() if button.get_index() < 3 else -1

func _blur(button: Control) -> void:
	if button.get_index() == hover:
		hover = -1

func enter_tomb(wearing_mask: bool) -> void:
	# F6 mounts the local pack after _ready. Prefer the full-size released relic.
	if not mask.texture:
		for path in ["res://images/relics/red_mask.png", "res://images/atlases/relic_atlas.sprites/red_mask.tres"]:
			if ResourceLoader.exists(path):
				mask.texture = load(path)
				mask.scale = Vector2.ONE * (228.0 / mask.texture.get_height())
				break
	has_mask = wearing_mask
	hover = -1
	chosen = -1
	leaving = false
	elapsed = 0.0
	pace = 1.0
	gold.stop()
	offering.begin(-1, Vector2.ZERO, COAL)
	for voice in echoes.values():
		voice.stop()
	for i in bowls.size():
		warmth[i] = 0.48 if has_mask else 0.0
	_light(0.0)

func remember(choice: String, gained_gold := false, volume := 1.0, fast := false) -> void:
	hover = -1
	leaving = choice == "LEAVE"
	chosen = CHOICES.find(choice) if has_mask else -1
	elapsed = 0.0
	pace = 1.65 if fast else 1.0
	if chosen < 0:
		return
	var bowl := bowls[chosen] as ColorRect
	offering.begin(chosen, bowl.position + HEARTH, COLORS[chosen])
	# PlayerCmd.GainGold already plays the only sound for Romeo.
	if choice == "TRIBUTE_ROMEO":
		if gained_gold:
			gold.play()
	else:
		var echo := echoes[choice] as AudioStreamPlayer
		echo.volume_linear = volume * 0.60
		echo.play()

func _process(delta: float) -> void:
	elapsed += delta * pace
	if chosen >= 0:
		offering.advance(elapsed)
		if chosen == 0:
			gold.advance(elapsed * 1.28)
	_light(delta * pace)

func _light(delta: float) -> void:
	var wake := 1.0 if has_mask else 0.0
	if leaving:
		wake *= 1.0 - smoothstep(0.0, 1.28, elapsed)
	var active := chosen if chosen >= 0 else hover
	var accent: Color = COLORS[active] if active >= 0 else COAL
	var tint := Vector3(accent.r, accent.g, accent.b)
	var resonance := 0.0
	if chosen >= 0:
		resonance = smoothstep(0.22, 0.92, elapsed) * (1.0 - 0.48*smoothstep(1.7, 2.85, elapsed))
	var crest := sin(PI * clampf(elapsed / 1.46, 0.0, 1.0))
	for surface in [chamber, mask]:
		surface.set_instance_shader_parameter("wake", wake)
		surface.set_instance_shader_parameter("tribute", resonance)
		surface.set_instance_shader_parameter("wave", (elapsed - 0.66) * 0.84)
		surface.set_instance_shader_parameter("memory_color", tint)
	smoke.set_instance_shader_parameter("intensity", 0.21 + 0.30*wake + resonance)
	smoke.set_instance_shader_parameter("tint", tint)
	for i in bowls.size():
		var target := 0.48 if active == -1 else 0.21
		if i == active:
			target = 0.89 if chosen == -1 else 1.03 + 0.58*crest
		warmth[i] = move_toward(warmth[i], target * wake, delta * 2.63)
		var color := COAL.lerp(COLORS[i], smoothstep(0.48, 0.92, warmth[i]))
		bowls[i].set_instance_shader_parameter("strength", warmth[i])
		bowls[i].set_instance_shader_parameter("tint", Vector3(color.r, color.g, color.b))
