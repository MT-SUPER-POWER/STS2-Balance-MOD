extends RefCounted

# Each bit represents one shell, left to right, top to bottom.
const SIDE := 6
const SIZE := SIDE * SIDE
const ALL := (1 << SIZE) - 1
const LIVE := 7
const SAFE := SIZE - LIVE
const MAX_BITES := 3
const PER_SHELL := 5
const SHORE_GOLD := 60
const SELL_GOLD := 200
const DOSE := 2

var around: Array[int] = []
var clues: Array[int] = []
var clams := 0
var opened := 0
var flags := 0
var start := 0
var game_seed: int

func _init(number: int) -> void:
	game_seed = number
	var rng := RandomNumberGenerator.new()
	rng.seed = game_seed
	for i in SIZE:
		var mask := 0
		for j in SIZE:
			@warning_ignore("integer_division")
			if abs(i % SIDE - j % SIDE) <= 1 and abs(i / SIDE - j / SIDE) <= 1 and j != i:
				mask |= 1 << j
		around.append(mask)
	# A starting zero exposes 4–11 shells. Even the largest opening
	# pays less than taking the guaranteed 60 gold on shore.
	for attempt in 160:
		var origin := rng.randi_range(0, SIZE - 1)
		var excluded := around[origin] | (1 << origin)
		clams = 0
		while count(clams) < LIVE:
			var bit := 1 << rng.randi_range(0, SIZE - 1)
			if not (bit & excluded):
				clams |= bit
		if _prepare(origin):
			return
	# A verified board bounds generation time even on unlucky seeds.
	clams = 0
	for i in [4, 10, 15, 18, 22, 24, 30]:
		clams |= 1 << i
	var valid := _prepare(0)
	assert(valid)

func _prepare(origin: int) -> bool:
	clues.clear()
	for mask in around:
		clues.append(count(mask & clams))
	start = _expand(1 << origin, 0)
	if count(start) < 4 or count(start) > 11 or not _solvable():
		return false
	opened = start
	return true

static func count(bits: int) -> int:
	var n := 0
	while bits:
		bits &= bits - 1
		n += 1
	return n

# Flood zeros, including their rim of numbered shells. Respect player flags.
func _expand(front: int, blocked: int) -> int:
	var found := 0
	while front:
		found |= front
		var wave := 0
		for i in SIZE:
			if front & (1 << i) and clues[i] == 0:
				wave |= around[i]
		front = wave & ~(found | blocked)
	return found

# Only visible clues and the known total may be used to solve a board.
func _solvable() -> bool:
	var clear := start
	var known := 0
	while count(clear) < SAFE:
		var unknown := ALL & ~(clear | known)
		var safe := 0
		var danger := 0
		if count(known) == LIVE:
			return true
		var groups := {unknown: LIVE - count(known)}
		for i in SIZE:
			if not (clear & (1 << i)):
				continue
			var hidden := around[i] & unknown
			var missing := clues[i] - count(around[i] & known)
			if missing == 0:
				safe |= hidden
			elif missing == count(hidden):
				danger |= hidden
			else:
				groups[hidden] = missing
		# Compare nested clues. If A and A+B both contain one clam, B is clear.
		if not (safe | danger):
			for a: int in groups:
				for b: int in groups:
					if a == b or (a & b) != a:
						continue
					var extra := b & ~a
					var delta: int = groups[b] - groups[a]
					if delta == 0:
						safe |= extra
					elif delta == count(extra):
						danger |= extra
		if not (safe | danger):
			return false
		clear |= safe
		known |= danger
	return true

func safe_count() -> int:
	return count(opened & ~clams)

func bites() -> int:
	return count(opened & clams)

func gold() -> int:
	return safe_count() * PER_SHELL

func poison() -> int:
	return bites() * DOSE

func cleared() -> bool:
	return safe_count() == SAFE

func finished() -> bool:
	return cleared() or bites() >= MAX_BITES

# All peers rebuild the same field from the event seed. Only shell indices
# travel over the network. Derive the payout and bites here on every peer.
func accept_harvest(indices: PackedInt32Array) -> bool:
	var mask := 0
	for i in indices:
		if i < 0 or i >= SIZE or mask & (1 << i):
			return false
		mask |= 1 << i
	var hits := count(mask & clams)
	if (mask & start) != start or hits > MAX_BITES or (hits == MAX_BITES and count(mask & ~clams) == SAFE):
		return false
	opened = mask
	return true

func mark(i: int) -> bool:
	if i < 0 or i >= SIZE or finished() or opened & (1 << i):
		return false
	flags ^= 1 << i
	return true

func can_sweep(i: int) -> bool:
	if i < 0 or i >= SIZE or not (opened & ~clams & (1 << i)):
		return false
	return count(around[i] & (flags | (opened & clams))) == clues[i]

func reveal(i: int) -> int:
	if i < 0 or i >= SIZE or finished() or flags & (1 << i):
		return 0
	var targets := 1 << i
	if opened & targets:
		if not can_sweep(i):
			return 0
		targets = around[i] & ~(opened | flags)
	# A mistaken chord can cost at most one bite. Never clear the remaining
	# neighbours for free on a mistake.
	var hit := targets & clams
	var changed := (hit & -hit) if hit else _expand(targets, opened | flags)
	opened |= changed
	return changed
