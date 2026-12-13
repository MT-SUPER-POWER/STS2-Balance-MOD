extends Node2D

# Local origin is the spot between the actor's feet. Only this effect, not
# the actor or the combat background, is drawn into the two 3D passes.
const Flight := preload("flight.gd")
const Spirit := preload("spirit.gd")
const Theatre := preload("theatre.gd")
const POOL := preload("pool.gdshader")
const ART := "res://Sts2BalanceMod/scenes/cards/witch_form/art/"
const PINK := Color("ef8cc1")
const LILAC := Color("bd84e6")
const PEARL := Color("ffe5dc")
const EMBER := Color("ff756e")

var flight := Flight.new()
var theatre := Theatre.new()
var spirits: Array[Spirit] = []
var cards: Node3D = null
var _front_host: Node2D = null
var pool := Sprite2D.new()
var haze_layer := Node2D.new()
var lights := Node2D.new()
var haze: Texture2D
var smoke: Texture2D
var glint: Texture2D
var ray: Texture2D
var flare: Texture2D
var presence := 0.0
var power := 0.0
var stack_pulse := 0.0

static func texture(name: String) -> Texture2D:
	var path := name if name.begins_with("res://") else ART + name
	if ResourceLoader.exists(path):
		var res := load(path)
		if res is Texture2D:
			return res
	return ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(path)))

func _ready() -> void:
	haze = texture("glow.png")
	smoke = texture("smoke_04.png")
	glint = texture("star_04.png")
	ray = texture("trace_01.png")
	flare = texture("flare_01.png")
	pool.texture = texture("twirl_02.png")
	pool.material = ShaderMaterial.new()
	pool.material.shader = POOL
	pool.position.y = -4
	add_child(pool)
	var additive := CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	haze_layer.material = additive
	lights.material = additive
	lights.z_index = 5
	add_child(haze_layer)
	add_child(theatre)
	add_child(lights)
	haze_layer.draw.connect(draw_haze)
	lights.draw.connect(draw_lights)

	var source := ART + "thread_wisp.glb"
	var model: Node3D
	if ResourceLoader.exists(source):
		var packed := load(source)
		if packed is PackedScene:
			model = packed.instantiate()
	if model == null:
		var doc := GLTFDocument.new()
		var state := GLTFState.new()
		if doc.append_from_file(source, state) != OK:
			push_error("Witch Form: cannot load " + source)
			return
		model = doc.generate_scene(state)
	for i in Flight.COUNT:
		var spirit := Spirit.new()
		theatre.stage.add_child(spirit)
		spirit.setup(model if i==Flight.COUNT-1 else model.duplicate(),i)
		spirits.append(spirit)
	if cards != null and cards.get_parent() == null:
		theatre.stage.add_child(cards)

func attach_draw_card(node: Node3D) -> void:
	cards = node
	if theatre.stage and node.get_parent() == null:
		theatre.stage.add_child(node)

func attach_front_host(host: Node) -> void:
	if not is_instance_valid(host) or is_instance_valid(_front_host):
		return
	_front_host = Node2D.new()
	_front_host.name = "WitchFormFront"
	_front_host.z_index = 0
	host.add_child(_front_host)
	if theatre.screens.size() > 1:
		theatre.screens[1].reparent(_front_host, false)
		theatre.screens[1].z_index = 0
	lights.reparent(_front_host, false)
	lights.z_index = 0
	sync_front_host()

func sync_front_host() -> void:
	if is_instance_valid(_front_host):
		_front_host.global_transform = global_transform
		_front_host.visible = is_visible_in_tree()

func _exit_tree() -> void:
	if is_instance_valid(_front_host):
		_front_host.queue_free()
		_front_host = null

func pose(time: float, since_cast: float, since_draw: float, since_release: float, since_attack: float, since_hurt: float) -> void:
	flight.update(time,since_cast,since_attack,since_hurt,since_draw,since_release)
	presence = smoothstep(-0.04,0.47,flight.cast)*(1.0-smoothstep(0.37,1.28,flight.release))
	power = maxf(maxf(Flight.pulse(flight.cast,0.42,0.28), Flight.pulse(flight.draw,1.61,0.27)), stack_pulse)
	var n := flight.plan.landed(flight.attack)
	if n>0:
		power = maxf(power,0.56*Flight.pulse(flight.attack,flight.plan.time(n-1),0.14))
	pool.modulate.a = presence
	var extent := (0.41+0.59*presence)*(1.0+0.10*power)
	pool.scale = Vector2(0.84,0.16)*extent
	pool.material.set_shader_parameter("clock",time)
	pool.material.set_shader_parameter("brightness",power)
	var active := visible and presence>0.0 and spirits.size()==Flight.COUNT
	if active:
		for spirit in spirits:
			spirit.pose(flight)
		if cards:
			cards.pose(flight)
	theatre.redraw(active)
	haze_layer.queue_redraw()
	lights.queue_redraw()

func shine(layer: Node2D, tex: Texture2D, at: Vector2, size: Vector2, color: Color, brightness: float, angle := 0.0) -> void:
	if brightness < 0.002:
		return
	layer.draw_set_transform(at,angle)
	layer.draw_texture_rect(tex,Rect2(-size*0.5,size),false,Color(color,brightness))
	layer.draw_set_transform(Vector2.ZERO)

func draw_haze() -> void:
	if presence<=0.0:
		return
	var intensity := presence*(0.66+0.31*power)
	shine(haze_layer,haze,Vector2(0,-4),Vector2(498,86),PINK,0.36*intensity)
	shine(haze_layer,haze,Vector2(0,-168),Vector2(360,357),Color("711e92"),0.24*intensity)
	for spirit in spirits:
		if not spirit.visible:
			continue
		var center := Theatre.project(spirit.position)
		var weight := flight.opacity(spirit.index)
		var size := flight.size_of(spirit.index)*5.0
		shine(haze_layer,haze,center,Vector2(size,size*1.2),Color("e165b8"),weight*0.37)
		# Short-lived pockets of ink trail the actual trajectory.
		for i in 5:
			var t := fposmod(flight.clock*0.50+i*0.2,1.0)
			var pt := flight.position_at(spirit.index,-t*0.73)
			pt.y = maxf(16,pt.y-33-61*t)
			shine(haze_layer,smoke,Theatre.project(pt),Vector2(117,139),LILAC,0.088*weight*sin(PI*t),t*4)
	if flight.draw>0 and flight.draw<Flight.DRAW_LENGTH:
		shine(haze_layer,haze,Theatre.project(flight.card_at(flight.draw)),Vector2(210,238),PINK,0.5*Flight.pulse(flight.draw,1.60,0.38))

func draw_lights() -> void:
	if presence<=0.0:
		return
	for i in 28:
		var t := fposmod(flight.clock*0.25+i*0.618,1.0)
		var a := TAU*i*0.41+flight.clock*PI*0.25
		var p := Vector3(164*cos(a), 20+t*(68+54*sin(i*4.0)),64*sin(a))
		var s := 9.0 if i%4 else 18.0
		shine(lights,glint,Theatre.project(p),Vector2(s,s*1.5),PINK,presence*sin(PI*t)*(0.53+0.27*power))
	for spirit in spirits:
		if spirit.visible:
			draw_cinders(spirit)
	# Keep the previous impact visible while the next one begins.
	for i in flight.plan.landed(flight.attack):
		var since := flight.attack-flight.plan.time(i)
		if since<0.58:
			draw_attack(i,since)
	if flight.hurt>=-0.46 and flight.hurt<0.82:
		draw_hit()
	if flight.draw>0 and flight.draw<Flight.DRAW_LENGTH:
		draw_bonus()
	for t: float in [flight.cast,flight.release]:
		if t>0 and t<0.92:
			var r := 40.0+183.0*(1.0-pow(1.0-t/0.92,3))
			for i in 18:
				var a := i*TAU/18+0.72*t
				var p := Vector2(cos(a)*r,0.185*r*sin(a)-19*t)
				shine(lights,ray,p,Vector2(11,44),PINK,sin(t*PI/0.92)*0.63,a+PI/2)

func draw_cinders(spirit: Node3D) -> void:
	var id: int = spirit.index
	for k in 9:
		var seed := k+14*id
		var age := fposmod(flight.clock*0.875+seed*0.3819,1.0)
		var point := flight.position_at(id,-age*0.60)
		point += Vector3(36.0*sin(37*seed),-16+32*sin(seed*54)-age*61,9.0)
		var weight := sin(PI*age)*flight.opacity(id)
		if point.z<0 and absf(point.x)<98:
			continue
		var pos := Theatre.project(point)
		shine(lights,glint,pos,Vector2(12,21),LILAC,weight*0.72)
		var dir := Vector2.from_angle(seed+age*3.0)
		lights.draw_line(pos-1.7*dir,pos+1.7*dir,Color(PEARL,weight*0.71),1.1,true)

func scatter(center: Vector2, age: float, hue: Color) -> void:
	if age<0 or age>0.58:
		return
	var t := age/0.58
	for i in 22:
		var angle := 2.4*i
		var direction := Vector2.from_angle(angle)
		var q := (1.0-pow(1-t,3.0)) * (80+58*sin(i*23.8))
		var p := center+direction*q+Vector2.DOWN*42*t*t
		shine(lights,ray,p,Vector2(12,47*(1-t)+4),hue,(1-t)*0.94,angle+PI/2)

func draw_attack(hit: int, t: float) -> void:
	var target := Theatre.project(flight.plan.target(hit))
	var strength := Flight.pulse(t,0.05,0.091)
	var final := flight.plan.count>1 and hit==flight.plan.count-1
	var size := 1.22 if final else 0.92
	var tint := PEARL if final else (PINK if hit%2==0 else LILAC)
	shine(lights,flare,target,Vector2(295,119)*size,tint,strength,0.51 if hit%2==0 else -0.51)
	scatter(target,t,tint)
	if t<0 or t>0.55:
		return
	for i in 19:
		var u := i/18.0
		var p := clampf(t*2.92-u*0.75,0,1)
		var angle := lerpf(2.59,-2.31,p)*(1 if hit%2==0 else -1)
		var pt := target+Vector2(cos(angle)*93,sin(angle)*55-22)*size
		shine(lights,glint,pt,Vector2(9,24),PINK,(1-u)*sin(p*PI),angle+0.2)

func draw_hit() -> void:
	var t := flight.hurt
	var impact := Vector2(24,-134)
	if t<0:
		var u := smoothstep(-0.38,0.0,t)
		var point := Theatre.project(flight.plan.target(0)).lerp(impact,u)+Vector2.UP*sin(PI*u)*108
		shine(lights,haze,point,Vector2(59,50),Color("c2ef81"),sin(PI*u))
		return
	shine(lights,haze,impact,Vector2(172,178),EMBER,0.39*Flight.pulse(t,0.067,0.14))
	scatter(impact,t,EMBER)
	for spirit in spirits:
		var p := Theatre.project(spirit.position)
		var a := Flight.pulse(t,0.15+0.03*spirit.index,0.10)
		shine(lights,glint,p,Vector2(43,38),EMBER,a*0.73)

func draw_bonus() -> void:
	var t := flight.draw
	var point := Theatre.project(flight.card_at(t))
	var k := 1.0/flight.zoom
	var flash := Flight.pulse(t,1.60,0.117)
	shine(lights,flare,point+Vector2(116,-153)*k,Vector2(208,84)*k,PEARL,flash*0.95,-0.2)
	shine(lights,glint,point+Vector2(116,-153)*k,Vector2(89,113)*k,PEARL,flash)
	for i in 17:
		var age := fposmod(t*1.7+i*0.382,1.0)
		var angle := i*2.4
		var extent := (0.21+0.79*smoothstep(Flight.TAKE,1.15,t))*(1+age*0.42)
		var radius := Vector2(131*cos(angle),175*sin(angle))*extent*k
		var pt := Theatre.project(flight.card_at(t-age*0.28))+radius
		var strength := smoothstep(Flight.TAKE,0.76,t)*(1-smoothstep(Flight.ARRIVE-0.13,Flight.ARRIVE+0.17,t))
		shine(lights,glint,pt,Vector2(20,33)*k,PEARL,strength*sin(PI*age)*0.87)
	scatter(Theatre.project(flight.deck),t-Flight.TAKE,PINK)
	scatter(Theatre.project(flight.destination)+Vector2.UP*138.0*k,t-Flight.ARRIVE,PEARL)
