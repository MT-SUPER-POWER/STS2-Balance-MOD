extends SceneTree

const Shoal := preload("res://Sts2BalanceMod/scenes/events/custom/pearl_dive/shoal.gd")

func _initialize() -> void:
  for number in 128:
    var error := test_board(number)
    if not error.is_empty():
      printerr("Pearl dive seed ", number, ": ", error)
      quit(1)
      return
  print("PASS: 128 pearl dive boards, rewards and multiplayer selections")
  quit()

func indices(mask: int) -> PackedInt32Array:
  var result := PackedInt32Array()
  for i in Shoal.SIZE:
    if mask & (1 << i):
      result.append(i)
  return result

func test_board(number: int) -> String:
  var local := Shoal.new(number)
  var peer := Shoal.new(number)
  if local.clams != peer.clams or local.start != peer.start or not local._solvable():
    return "peers need the same solvable board"
  if local.bites() != 0 or local.gold() >= Shoal.SHORE_GOLD or local.gold() < 20:
    return "unsafe or overpaid opening"
  var start := indices(local.opened)
  for bad in [PackedInt32Array(), start + PackedInt32Array([start[0]]),
      start + PackedInt32Array([-1]), start + PackedInt32Array([Shoal.SIZE]), indices(Shoal.ALL)]:
    if peer.accept_harvest(bad) or peer.opened != peer.start:
      return "invalid selection accepted"
  var live := indices(local.clams)
  if not local.mark(live[0]) or local.reveal(live[0]) != 0 or not local.mark(live[0]):
    return "a flagged clam can be opened"
  for i in 3:
    local.reveal(live[i])
    if local.poison() != 2 * (i + 1) or local.finished() != (i == 2):
      return "bite or forced exit"
  if local.mark(live[3]) or local.reveal(live[3]) or not peer.accept_harvest(indices(local.opened)):
    return "forced exit did not lock the board"
  if peer.gold() != local.gold() or peer.poison() != 6 or peer.cleared():
    return "incorrect forced payout"
  local = Shoal.new(number)
  local.reveal(live[0])
  for i in indices(Shoal.ALL & ~local.clams):
    if not (local.opened & (1 << i)):
      local.reveal(i)
  if not peer.accept_harvest(indices(local.opened)) or not peer.cleared():
    return "peer lost the black pearl"
  if peer.gold() != 145 or peer.poison() != 2 or local.reveal(live[1]):
    return "incorrect full payout"
  return ""
