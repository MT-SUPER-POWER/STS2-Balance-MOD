extends Node2D

# Position relative to the painted book, glow period in seconds, phase in cycles.
const FIREFLIES := [
	Vector4(-94, -47, 3.8, 0.31), Vector4(-42, -17, 2.9, 0.83),
	Vector4(15, -52, 4.1, 0.08), Vector4(62, -25, 3.3, 0.62),
	Vector4(114, -71, 4.6, 0.19), Vector4(-53, -103, 3.1, 0.53),
	Vector4(49, -127, 3.7, 0.94), Vector4(131, -163, 4.3, 0.70),
	Vector4(-8, -196, 4.8, 0.40), Vector4(86, -239, 3.5, 0.12),
]

@export var firefly_texture: Texture2D
@onready var hall: Sprite2D = $Illustration/Hall
@onready var book: Node2D = $Illustration/OpenBook
@onready var page: AudioStreamPlayer = $PageTurn
@onready var page_gain := page.volume_linear
var sleeping := false
var warmth := 1.0
var elapsed := 0.0
var last_turn := -4.0

func _ready() -> void:
	hall.set_instance_shader_parameter("book", book.position)
	for i in FIREFLIES.size():
		var mote := Sprite2D.new()
		mote.texture = firefly_texture
		book.add_child(mote)
	_update_fireflies()

func read_book(volume: float = 1.0, fast: bool = false) -> float:
	sleeping = false
	# A page turn stirs the fireflies without synchronizing their glow.
	last_turn = elapsed
	page.volume_linear = page_gain * volume
	page.play()
	var reveal_delay := 0.48 if fast else 1.2
	$Illustration/ReadingLight.start(book.position, reveal_delay)
	return reveal_delay

func fall_asleep() -> void:
	sleeping = true
	page.stop()

func _process(delta: float) -> void:
	elapsed += delta
	warmth = move_toward(warmth, 0.08 if sleeping else 1.0, delta * 0.55)
	book.modulate.a = warmth
	hall.set_instance_shader_parameter("warmth", warmth)
	_update_fireflies()

func _update_fireflies() -> void:
	var age := elapsed - last_turn
	var lift := smoothstep(0.0, 0.9, age) * (1.0 - smoothstep(0.9, 3.1, age))
	for i in FIREFLIES.size():
		var f: Vector4 = FIREFLIES[i]
		var mote := book.get_child(i) as Sprite2D
		var phase := TAU * f.w
		var glow := 0.5 - 0.5 * cos(TAU * elapsed / f.z + phase)
		mote.modulate.a = 0.06 + 0.92 * glow * glow
		mote.scale = Vector2.ONE * (0.48 + 0.38 * glow)
		mote.position = Vector2(f.x + 24.0 * sin(elapsed * 0.63 + phase),
			f.y + 13.0 * sin(elapsed * 0.94 - phase) - lift * (30.0 + 45.0 * f.w))
