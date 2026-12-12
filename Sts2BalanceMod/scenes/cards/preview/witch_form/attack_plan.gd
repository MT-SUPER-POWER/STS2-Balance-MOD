extends RefCounted

# Preview hit cues. One cue is one hit, independent of how many times the
# player plays their attack clip (AttackCommand.OnlyPlayAnimOnce).
const LABELS := ["单段攻击", "二连击", "三连击", "五连击", "八连击", "三段·单次出招", "四段·换目标"]
const COUNTS := [1,2,3,5,8,3,4]
const ONCE := 5
const ALTERNATE := 6
const RELAY := 3
var preset := 2
var targets := [Vector3(724,39,0),Vector3(968,68,0)]
var delay := 0.23

var count: int:
	get: return COUNTS[preset]

var gap: float:
	get:
		if preset==ONCE:
			return 0.21
		return 0.49 if count<=3 else (0.42 if count<=5 else 0.36)

var span: float:
	get: return (count-1)*gap

func time(hit: int) -> float:
	return delay + gap*hit

func target_index(hit: int) -> int:
	return hit%targets.size() if preset==ALTERNATE else 0

func target(hit: int) -> Vector3:
	return targets[target_index(hit)]

func landed(t: float) -> int:
	return clampi(floori((t-delay+0.00001)/gap)+1,0,count)

func last_impact(t: float, index: int) -> float:
	for n in range(landed(t)-1,-1,-1):
		if target_index(n)==index:
			return t-time(n)
	return -1.0

func hero_time(t: float, duration: float) -> float:
	if count==1 or preset==ONCE or t<0.0:
		return t
	# End one swing and start the next without playing several full-length
	# recovery poses on top of one another. The last swing recovers normally.
	var lead_in := minf(delay,gap*0.53)
	var start := delay-lead_in
	if t<start:
		return t*0.25
	var n := mini(count-1,floori((t-start)/gap))
	var progress := t-time(n)
	if progress<0.0:
		return lerpf(start*0.25 if n==0 else 0.0,delay,1+progress/lead_in)
	if n==count-1:
		return delay+progress
	return lerpf(delay,duration,smoothstep(0.0,gap-lead_in,progress))

func hit_for(spirit: int, first: int, t: float) -> int:
	var beat := posmod(first-spirit,RELAY)
	if beat>=count:
		return -1
	# Reuse the same spirit only after the other two have made their pass.
	# Change the active cue at the top of its turnaround, between two hits.
	while beat+RELAY<count and t>=time(beat)+gap*RELAY*0.5:
		beat += RELAY
	return beat

func charge(spirit: int, first: int, t: float) -> float:
	var hit := hit_for(spirit,first,t)
	return exp(-pow((t-time(hit))/0.19,2.0)) if hit>=0 else 0.0
