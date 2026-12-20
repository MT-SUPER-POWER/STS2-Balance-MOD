extends Control

signal face_ready

# Preview-only RunState substitute. The draw button, hand, holders, card faces
# and Match and Keep flip slot are the same PackedScenes used by the game/mod.
const Samples := preload("res://Sts2BalanceMod/scenes/events/preview/sample_cards.gd")
const FIVE := [Vector3(-340,10,-8),Vector3(-170,-30,-4),Vector3(0,-50,0),
	Vector3(170,-30,4),Vector3(340,10,8)]
const Slot := "res://Sts2BalanceMod/scenes/events/custom/match_and_keep/card_slot.tscn"
const Atlas := "res://Sts2BalanceMod/images/event_extras/cardui4.png"
const START_COUNT := 12
const BASE := 5
const CARD_SIZE := Vector2(360,492)
# HandPosHelper.GetPosition / GetAngle for the sixth card layout.
const SIX := [Vector3(-460,13,-9),Vector3(-273,-25,-6),Vector3(-90,-50,-3),
	Vector3(90,-50,3),Vector3(273,-25,6),Vector3(460,13,9)]
const EXAMPLES := {
	"silent":["infinite_blades","nightmare"],
	"ironclad":["infernal_blade","barricade"],
	"defect":["double_energy","echo_form"],
	"regent":["hammer_time","tyranny"],
	"necrobinder":["seance","reaper_form"],
}
const INERT_CONTROLS := [
	"Combat/NDrawPileButton","CommonUi/NHotkeyIcon","Combat/NPlayerHand",
	"Combat/NSelectedHandCardContainer","Cards/NUpgradePreview","CommonUi/NConfirmButton",
	"Combat/NPeekButton","GodotExtensions/NClickableControl",
	"Cards/Holders/NHandCardHolder","Cards/Holders/NCardHolderHitbox",
]
var stubs: Array[Script] = []
var atlas: Texture2D
var pile: Control
var palm: Control
var slots: Control
var holders: Array[Control] = []
var faces: Array[Control] = []
var front: SubViewport
var back: SubViewport
var flip_face: Control
var card_scene: PackedScene
var strings: Dictionary
var regular: Font
var bold: Font
var pool := ""
var pile_count := START_COUNT
var hand_count := BASE
var focused := -1
var updating_face := false

func setup(body_font: Font, title_font: Font) -> void:
	size = Vector2(1920,1080)
	regular = body_font
	bold = title_font
	mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	z_index = 3
	# Scripts that need an actual combat cannot run in the standalone viewer.
	for file in INERT_CONTROLS:
		stand_in("res://src/Core/Nodes/" + file + ".cs")
	for path in Samples.SCRIPTS:
		stand_in(path)
	stand_in("res://addons/mega_text/MegaLabel.cs")
	stand_in("res://addons/mega_text/MegaRichTextLabel.cs")
	strings = JSON.parse_string(FileAccess.get_file_as_string("res://localization/zhs/cards.json"))
	card_scene = load("res://scenes/cards/card.tscn")
	pile = load("res://scenes/combat/draw_pile.tscn").instantiate()
	add_child(pile)
	# Original CombatPilesContainer anchor, relative to the bottom left.
	pile.position = Vector2(15,size.y-95)
	pile.get_node("HotkeyIcon").hide()
	palm = load("res://scenes/combat/player_hand.tscn").instantiate()
	add_child(palm)
	slots = palm.get_node("CardHolderContainer")
	for child in palm.get_children():
		child.visible = child==slots
	var holder_scene: PackedScene = load("res://scenes/cards/holders/hand_card_holder.tscn")
	for i in BASE+1:
		var holder: Control = holder_scene.instantiate()
		slots.add_child(holder)
		holder.get_node("Flash").hide()
		holder.get_node("HandIndex").hide()
		holders.append(holder)
	# The isolated preview can also run before Godot imports the local atlas.
	if not FileAccess.file_exists(Atlas+".import"):
		atlas = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(Atlas)))
		atlas.take_over_path(Atlas)
	back = make_side(false)
	front = make_side(true)

func stand_in(path: String) -> void:
	var stub := GDScript.new()
	stub.source_code = "extends Control"
	stub.reload()
	stub.take_over_path(path)
	stubs.append(stub)

func make_side(up: bool) -> SubViewport:
	var viewport := SubViewport.new()
	viewport.disable_3d = true
	viewport.transparent_bg = true
	viewport.size = Vector2i(CARD_SIZE * 2.0)
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(viewport)
	var slot: Control = load(Slot).instantiate()
	viewport.add_child(slot)
	var face: Control = slot.get_node("Flip/Face")
	slot.position = CARD_SIZE-slot.pivot_offset
	slot.scale = Vector2.ONE*2.0/face.scale.x
	for part in ["Back","Frame","Shadow"]:
		slot.get_node("Flip/"+part).visible = not up
	face.visible = up
	if up:
		flip_face = face
	return viewport

func display(pool_id: String) -> void:
	if pool == pool_id:
		return
	pool = pool_id
	focused = -1
	for old in faces:
		old.free()
	faces.clear()
	var strike := "strike_"+pool
	var defend := "defend_"+pool
	var ids := [strike,defend,EXAMPLES[pool][0],strike,defend,EXAMPLES[pool][1]]
	for i in ids.size():
		var card: Control = card_scene.instantiate()
		var id: String = ids[i]
		var data: Array
		if id==strike or id==defend:
			data = [pool,id,1,"attack" if id==strike else "skill","common"]
		else:
			for example in Samples.EXAMPLES:
				if example[1]==id:
					data = example
					break
		# Match and Keep uses this same factory to turn a slot face up.
		Samples.display_card(card,data,strings,regular,bold,format_text)
		if id==strike:
			card.get_node("%TypeLabel").text = "攻击"
		card.get_node("%TypePlaque").material = card.get_node("%TitleBanner").material
		card.get_node("%DescriptionLabel").add_theme_font_override("bold_font",bold)
		card.get_node("%TitleLabel").add_theme_color_override("font_outline_color",Color("4d3630"))
		faces.append(card)
		if i==BASE:
			flip_face.add_child(card)
		else:
			holders[i].add_child(card)
	update_face()

# The 3D viewport can draw before the new 2D texture on the same frame.
# Refresh once after rendering, even when paused or rewinding into a flip.
func update_face() -> void:
	if updating_face:
		return
	updating_face = true
	front.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	updating_face = false
	face_ready.emit()

func format_text(text: String) -> String:
	return text.replace("{Damage:diff()}","6").replace("{Block:diff()}","5").replace("[gold]","[color=#efc851]").replace("[/gold]","[/color]")

func source_center() -> Vector2:
	return pile.global_position+pile.pivot_offset

func landing_center() -> Vector2:
	return slots.global_position+Vector2(SIX[BASE].x,SIX[BASE].y)

func pose(t: float, take: float, arrive: float) -> void:
	var opened := smoothstep(take-0.18,take,t)*(1.0-smoothstep(take,take+0.21,t))
	pile.scale = Vector2.ONE*(1.0+0.16*opened)
	pile.rotation = -0.063*opened
	pile.modulate = Color.WHITE.lerp(Color(1.74,1.34,1.58),opened)
	pile_count = START_COUNT-int(t>=take)
	pile.get_node("CountContainer/Count").text = str(pile_count)
	var received := t>=arrive
	hand_count = BASE+int(received)
	if not received and focused==BASE:
		focused = -1
	# Reparent the same NCard on landing. Rewinding must put it back into
	# Flip/Face, otherwise the next play would show the previous render.
	var parent: Control = holders[BASE] if received else flip_face
	if faces[BASE].get_parent()!=parent:
		faces[BASE].reparent(parent,false)
		if not received:
			faces[BASE].get_node("%Highlight").hide()
			update_face()
	holders[BASE].visible = received
	var spread := smoothstep(arrive-0.51,arrive-0.08,t)
	for i in holders.size():
		var there: Vector3 = SIX[i]
		var here: Vector3 = FIVE[i] if i<BASE else there
		var pos := here.lerp(there,spread)
		var holder := holders[i]
		var selected := focused==i
		var ratio := 0.8
		if selected:
			pos.y = -211
			pos.z = 0
			ratio = 1.0
		elif focused>=0:
			pos.x += signi(i-focused)*maxf(0,100.0-25.0*abs(i-focused))
		if i==BASE and received and not selected:
			var settle := clampf((t-arrive)/0.32,0,1)
			pos.y -= 21.0*sin(settle*PI)
			ratio += 0.044*sin(settle*PI)
			var halo: TextureRect = faces[i].get_node("%Highlight")
			halo.visible = t<arrive+0.72
			halo.modulate = Color(1.0,0.54,0.87,1.0-smoothstep(arrive,arrive+0.72,t))
		holder.z_index = 4 if selected else 0
		holder.position = Vector2(pos.x,pos.y)
		holder.rotation_degrees = pos.z
		holder.scale = Vector2.ONE*ratio

func hover(point: Vector2) -> bool:
	var next := -1
	for i in range(hand_count-1,-1,-1):
		var p := holders[i].get_global_transform().affine_inverse()*point
		if Rect2(-150,-211,300,422).has_point(p):
			next = i
			break
	if focused == next:
		return false
	focused = next
	return true
