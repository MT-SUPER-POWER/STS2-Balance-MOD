extends RefCounted

# World units are combat pixels on the actor's plane. X is right, Y is up,
# Z is towards the camera. Sampling offsets makes every trail seekable.
const Theatre := preload("theatre.gd")
const AttackPlan := preload("attack_plan.gd")
const COUNT := AttackPlan.RELAY
const PERIOD := 8.0
const TAKE := 0.42
const ARRIVE := 3.0
const DRAW_LENGTH := 3.84
const SIZES := [34.0, 29.0, 24.0]
# These anchors are projected from the actual UI nodes on each sample.
var deck := Vector3.ZERO
var reveal := Vector3.ZERO
var destination := Vector3.ZERO
var zoom := 1.0

var clock := 0.0
var cast := 0.0
var attack := -5.0
var hurt := -5.0
var draw := -5.0
var release := -5.0
var plan := AttackPlan.new()
var lead := 0
var collector := 0
var phase_offset := 0.0
var escort := 1

func update(t: float, birth: float, slash: float, damage: float, bonus: float, end: float) -> void:
	clock = t
	cast = birth
	attack = slash
	hurt = damage
	draw = bonus
	release = end
	# Pick the spirit on the correct side at the start of the gesture. Keep
	# that assignment through the return, even when skipping ahead or back.
	if plan.count > 0 and attack > -1.0 and attack < plan.span+3.0:
		lead = closest(clock - attack - 0.14, Vector3(208,190,32))
	if draw > -1.0 and draw < DRAW_LENGTH+1.5:
		collector = closest(clock - draw, deck)
		escort = closest(clock - draw + 0.1, Vector3(201,190,0), collector)

func closest(t: float, target: Vector3, exclude := -1) -> int:
	var best := INF
	var index := 0
	for i in COUNT:
		if i == exclude:
			continue
		var d := orbit(i,t).distance_squared_to(target)
		if d < best:
			best = d
			index = i
	return index

func angle(i: int, t: float) -> float:
	var beat := TAU*t/PERIOD
	return 0.21 + i*TAU/COUNT + beat + 0.16*sin(beat*2.0+1.51*i) + phase_offset

func path_angle(i: int, offset: float) -> float:
	var rise := smoothstep(-0.10,1.24,cast+offset)
	var fall := smoothstep(0.0,1.27,release+offset)
	return angle(i,clock+offset) - 3.9*(1.0-rise) + 3.25*fall

func orbit(i: int, t: float) -> Vector3:
	return circle(i,angle(i,t))

func circle(i: int, a: float) -> Vector3:
	var r := 181.0 + 13.0*sin(2.0*a + i*3.4) - i*4.0
	var front := sin(a)
	var x := r*cos(a)
	# A tilted, breathing orbit. The near pass is below the face and the
	# far pass slips behind a shoulder, rather than eclipsing the head.
	var y := 208.0 - 93.0*front + 39.0*cos(a)*cos(i*2.3) + 15.0*sin(2.0*a+0.97*i)
	y -= 62.0*pow(maxf(0.0,-front),6.0)
	y = 106.0 + 0.5*(y-106.0+sqrt(pow(y-106.0,2)+84.0))
	var z := (142.0-i*8.0)*front + 17.0*sin(2.0*a+i)
	return Vector3(x,y,z)

static func pulse(t: float, peak: float, spread: float) -> float:
	return exp(-pow((t-peak)/spread,2.0))

static func arc(a: Vector3, b: Vector3, c: Vector3, d: Vector3, t: float) -> Vector3:
	return a.bezier_interpolate(b,c,d,clampf(t,0.0,1.0))

func size_of(i: int) -> float:
	var grow := smoothstep(0.0,0.59,cast-0.106*i)
	var fall := smoothstep(0.12,1.19,release-0.073*i)
	var surge := 0.10*plan.charge(i,lead,attack) + 0.08*pulse(draw,1.62,0.26)
	return SIZES[i]*(0.04+0.96*grow)*(1.0-0.94*fall)*(1.0+surge)

func opacity(i: int) -> float:
	return smoothstep(0.0,0.34,cast-i*0.106)*(1.0-smoothstep(0.43,1.11,release-i*0.073))

func position_at(i: int, offset := 0.0) -> Vector3:
	var a := path_angle(i,offset)
	var p := circle(i,a)
	var birth := cast+offset-0.106*i
	var end := release+offset-0.073*i
	var slash := attack+offset
	var damage := hurt+offset
	var bonus := draw+offset
	if birth < 1.12:
		var k := smoothstep(0.0,0.79,birth)
		var radius := 0.45+0.55*k+0.16*sin(PI*k)
		p = Vector3(p.x*radius,5.0+(p.y-5.0)*k+16*sin(k*PI),p.z*radius)
	if plan.count > 0 and slash >= -0.41 and slash < plan.span+1.68:
		p = sweep(i,p,slash)
	if damage >= -0.19 and damage < 1.38:
		p = flinch(i,p,damage)
	if bonus > -0.17 and bonus < DRAW_LENGTH:
		p = carry(i,p,bonus)
	if end > 0.0:
		var k := smoothstep(0.0,1.12,end)
		var radius := 1.0-0.84*k
		p = Vector3(p.x*radius,lerpf(p.y,5.0,k),p.z*radius)
	# A high inward pass banks behind the torso. The low pass remains in front.
	var mask := (1.0-smoothstep(73.0,150.0,absf(p.x)))*smoothstep(105.0,142.0,p.y)
	p.z -= mask*maxf(0,p.z+87.0)
	return p

func impact_position(hit: int) -> Vector3:
	# Aim at the same projected point on the target even though the passing
	# spirit is just in front of its Spine sprite at contact.
	var lane := hit%COUNT
	var offset := Vector2(0,-17.0-6*lane)
	return Theatre.unproject(Theatre.project(plan.target(hit))+offset,28.0)

func sweep(i: int, p: Vector3, t: float) -> Vector3:
	if plan.count <= 0:
		return p
	var first := posmod(lead-i,COUNT)
	if first>=plan.count:
		var bend := plan.charge(lead,lead,t)
		return p+Vector3(48,19,-16)*bend
	var hit := first
	while hit+COUNT<plan.count and t>=plan.time(hit+COUNT):
		hit += COUNT
	var age := t-plan.time(hit)
	var lane := hit%COUNT
	var destination := impact_position(hit)
	if age<0.0:
		# Lead, high arc and low pass. Each spirit waits in its own orbit
		# until its cue, so there is no simultaneous three-body launch.
		var duration := 0.39+0.047*lane
		var u := clampf((age+duration)/duration,0.0,1.0)
		var high := [278.0,377.0,108.0]
		var wind := Vector3(125+31*lane,high[lane],-65+lane*47)
		var coming := Vector3(-190,[92,205,-19][lane],39+lane*32)
		return arc(p,wind,destination+coming,destination,u*u)
	if hit+COUNT < plan.count:
		# On a long combo, loop around the monster and approach again
		# instead of snapping back to the player to restart the same clip.
		var next := impact_position(hit+COUNT)
		var cycle := age/(plan.gap*COUNT)
		var crest := destination.lerp(next,0.5)+Vector3(-181-47*lane,196+48*lane,-133)
		if cycle<0.50:
			return arc(destination,destination+Vector3(195,11,-52),crest+Vector3(162,74,-19),crest,cycle*2.0)
		return arc(crest,crest+Vector3(-166,-61,98),next+Vector3(-199,51+29*lane,62),next,cycle*2.0-1.0)
	var high := destination+Vector3(-71-lane*76,158+lane*57,-161)
	if age<0.42:
		return arc(destination,destination+Vector3(142,-41,-91),high+Vector3(142,-38,31),high,age/0.42)
	var u := smoothstep(0.42,1.22,age)
	return arc(high,high+Vector3(-212,90-lane*33,-53),p+Vector3(96,53,-24),p,u)

func attack_pose(i: int, angles: Vector3) -> Vector3:
	if plan.count <= 0:
		return angles
	var first := posmod(lead-i,COUNT)
	if first>=plan.count:
		return angles
	var last := first+COUNT*floori(float(plan.count-1-first)/COUNT)
	var launch := plan.time(first)
	var finish := plan.time(last)
	var amount := smoothstep(launch-0.41,launch-0.15,attack)*(1.0-smoothstep(finish+0.75,finish+1.18,attack))
	if amount<=0.0:
		return angles
	var turn := smoothstep(finish-0.04,finish+0.46,attack)
	var pitch := -0.12
	var yaw := lerpf(1.00,-1.17,turn)
	var bank := lerpf(-1.12,0.98,turn)
	if attack>=launch and attack<finish:
		var lap := fposmod((attack-launch)/(plan.gap*COUNT),1.0)
		var swoop := 0.5-0.5*cos(lap*TAU)
		yaw -= 2.28*swoop
		bank += 2.25*swoop
		pitch += 0.45*sin(lap*TAU)
	var ref := clock-attack+(launch-0.23 if attack<launch else finish+0.98)
	return steer(i,angles,Vector3(pitch,yaw,bank),amount,ref)

func flinch(i: int, p: Vector3, t: float) -> Vector3:
	# Fold inward for one beat, then a staggered outward recoil.
	var tuck := pulse(t,0.008,0.098)
	var hit := pulse(t,0.207+i*0.041,0.14)
	var recovery := pulse(t,0.57+i*0.034,0.215)
	var center := Vector3(0,152,0)
	var n := (p-center).normalized()
	var displaced := p+(center-p)*0.29*tuck+(n*48+Vector3(-43,8,-20))*hit-n*19*recovery
	displaced.y = maxf(82.0,displaced.y)
	return displaced

func card_at(t: float) -> Vector3:
	# Lift an actual face-down card from the pile. While it crosses the actor,
	# the card turns edge-on, then opens in the clear space next to them.
	var shoulder := Vector3(-162,197,116)
	if t < 1.02:
		var u := smoothstep(TAKE,1.02,t)
		return arc(deck,deck+Vector3(68,116,26),shoulder+Vector3(-106,-75,16),shoulder,u)
	if t < 1.64:
		var u := smoothstep(1.02,1.64,t)
		return arc(shoulder,shoulder+Vector3(125,84,8),reveal+Vector3(-114,17,24),reveal,u)
	var u := smoothstep(2.20,ARRIVE,t)
	return arc(reveal,reveal+Vector3(128,1,62),destination+Vector3(-61,222,58),destination,u)

func draw_role(i: int) -> int:
	return 0 if i==collector else (1 if i==escort else 2)

func carry(i: int, p: Vector3, t: float) -> Vector3:
	var role := draw_role(i)
	if role == 0:
		# First skim the pile, rise beside the card back, then pass behind
		# the actor before the turn. Offsets are relative to the printed edge.
		var rise := smoothstep(0.66,1.09,t)
		var cross := smoothstep(0.88,1.33,t)
		var base := card_at(minf(1.64,t))
		var dx := 80-276*rise
		var dy := -108-56*sin(PI*rise)+95*cross
		var point := Theatre.project(base)+Vector2(dx,dy)/zoom
		var scoop := Theatre.unproject(point,lerpf(74,-137,cross))
		return p.lerp(scoop,smoothstep(-0.16,0.37,t)*(1.0-smoothstep(1.80,2.72,t)))
	if role == 1:
		# Bring the revealed card to the free slot from the right. Keep the
		# head above the new card so the title remains readable on landing.
		var approach := smoothstep(0.89,1.69,t)
		var dive := smoothstep(2.26,ARRIVE,t)
		var point := Theatre.project(card_at(maxf(1.64,t)))
		point += Vector2(199-83*dive,-10-227*dive)/zoom
		var edge := Theatre.unproject(point,lerpf(-36,86,dive))
		var wait := Vector3(213,226,-68).lerp(edge,approach)
		return p.lerp(wait,smoothstep(0.21,0.88,t)*(1.0-smoothstep(3.02,DRAW_LENGTH,t)))
	# The third spirit takes the low arc opposite the card. This keeps the
	# couriers distinct even with a different starting angle or camera zoom.
	var guard := smoothstep(0.68,1.51,t)*(1.0-smoothstep(2.26,3.13,t))
	var a := lerpf(1.92,3.48,smoothstep(0.68,3.13,t))
	return p.lerp(circle(i,a),guard)

func heading(a: float) -> float:
	return -a+0.83*sin(a+0.24)-0.34

# Use the heading at a fixed moment on each side of a turn. Choosing which
# way to rotate anew on each frame can reverse an in-progress half turn.
func steer(i: int, rest: Vector3, aim: Vector3, weight: float, reference: float) -> Vector3:
	if weight <= 0.0:
		return rest
	var anchor := heading(angle(i,reference))
	aim.y += TAU*roundf((anchor-aim.y)/TAU)
	return rest.lerp(aim,weight)

func attitude(i: int) -> Basis:
	var a := path_angle(i,0)
	var phase := i*1.36 + clock*TAU/PERIOD*3.0
	var pitch := -0.14+0.16*cos(phase)
	var bank := 0.77*sin(a)+0.18*cos(a)+0.10*sin(phase)
	var angles := Vector3(pitch,heading(a),bank)
	angles = attack_pose(i,angles)
	var role := draw_role(i)
	if draw>-0.14 and draw<DRAW_LENGTH:
		var depth := 0.38-0.57*pulse(draw,1.60,0.47)
		var anchor := clock-draw
		match role:
			0:
				var w := smoothstep(-0.14,0.29,draw)*(1.0-smoothstep(1.85,2.67,draw))
				var turn := smoothstep(0.42,1.15,draw)
				var aim := Vector3(depth,lerpf(-0.44,0.79,turn),lerpf(1.72,-0.64,turn))
				angles = steer(i,angles,aim,w,anchor+(0.10 if draw<1.09 else 2.31))
			1:
				var w := smoothstep(0.64,1.46,draw)*(1.0-smoothstep(2.99,DRAW_LENGTH,draw))
				var turn := smoothstep(2.24,2.92,draw)
				var aim := Vector3(0.19,lerpf(-0.61,0.47,turn),lerpf(0.46,-1.81,turn))
				angles = steer(i,angles,aim,w,anchor+(0.61 if draw<2.05 else 3.31))
	angles.z += 0.43*pulse(hurt,0.181+0.028*i,0.128)
	return Basis.from_euler(angles,EULER_ORDER_ZXY)
