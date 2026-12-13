extends RefCounted

# Preview hit cues. One cue is one hit, independent of how many times the
# player plays their attack clip (AttackCommand.OnlyPlayAnimOnce).
const LABELS := ["单段攻击", "二连击", "三连击", "五连击", "八连击", "三段·单次出招", "四段·换目标"]
const COUNTS := [1,2,3,5,8,3,4]
const ONCE := 5
const ALTERNATE := 6
const RELAY := 3
const MAX_LIVE_HITS := 12
var preset := 2
var targets := [Vector3(724,39,0),Vector3(968,68,0)]
var delay := 0.23
var live_mode := false
var live_times: PackedFloat32Array = PackedFloat32Array()
var live_targets: Array[Vector3] = []
var live_gap := 0.24

var count: int:
	get: return live_times.size() if live_mode else COUNTS[preset]

var gap: float:
	get:
		if live_mode:
			return live_gap
		if preset==ONCE:
			return 0.21
		return 0.49 if count<=3 else (0.42 if count<=5 else 0.36)

var span: float:
	get:
		if count <= 1:
			return 0.0
		if live_mode:
			return live_times[count - 1] - live_times[0]
		return (count-1)*gap

func time(hit: int) -> float:
	if live_mode:
		return live_times[hit] if hit >= 0 and hit < live_times.size() else 0.0
	return delay + gap*hit

func target_index(hit: int) -> int:
	return hit%targets.size() if preset==ALTERNATE else 0

func target(hit: int) -> Vector3:
	if live_mode:
		return live_targets[hit] if hit >= 0 and hit < live_targets.size() else targets[0]
	return targets[target_index(hit)]

func landed(t: float) -> int:
	if live_mode:
		var n := 0
		for hit_time in live_times:
			if t + 0.00001 >= hit_time:
				n += 1
		return n
	return clampi(floori((t-delay+0.00001)/gap)+1,0,count)

func reset_live() -> void:
	live_mode = true
	live_times = PackedFloat32Array()
	live_targets = []
	live_gap = 0.24

func add_live_hit(t: float, target_pos: Vector3) -> void:
	live_mode = true
	if live_times.size() >= MAX_LIVE_HITS:
		return
	live_times.append(t)
	live_targets.append(target_pos)
	if live_times.size() >= 2:
		var avg := (live_times[live_times.size() - 1] - live_times[0]) / float(live_times.size() - 1)
		live_gap = clampf(avg, 0.16, 0.45)

func set_live_target(hit: int, target_pos: Vector3) -> void:
	if hit >= 0 and hit < live_targets.size():
		live_targets[hit] = target_pos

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
