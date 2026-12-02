extends SceneTree
## 16 px Arthur's House (branch `reboot/16px`): the house in the vibe-test
## meadow with its swinging door, walking in, the interior tiles and props,
## the chest (sword + shield), Arthur hammering and talking, the stool and
## bed (sit, hold-E sleep), the smashable crate, walls, and walking back out.
## Screenshots are saved at 4x in tests/shots/house16_*.png.

const OUT: String = "res://tests/shots/"
var passed: int = 0
var failed: int = 0
var gs
var st
var p
var arrive_pos: Vector2 = Vector2.INF


func _on_scene_ready(_id) -> void:
	arrive_pos = player().global_position


func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
		print("PASS ", label)
	else:
		failed += 1
		print("FAIL ", label)


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func ev(action: StringName, pressed: bool) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = pressed
	Input.parse_input_event(e)


func tap(action: StringName) -> void:
	ev(action, true)
	await process_frame
	await frames(2)
	ev(action, false)
	await process_frame
	await frames(2)


func release_all() -> void:
	for a in [&"move_up", &"move_down", &"move_left", &"move_right", &"interact", &"attack"]:
		ev(a, false)


func shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	img.resize(img.get_width() * 4, img.get_height() * 4, Image.INTERPOLATE_NEAREST)
	img.save_png(OUT + "house16_" + name + ".png")


func player():
	return get_first_node_in_group(&"player")


func put(pos: Vector2, face: Vector2 = Vector2.DOWN) -> void:
	release_all()
	p.global_position = pos
	p.velocity = Vector2.ZERO
	p.face(face)
	p._change_state(p.State.IDLE)
	p.get_node("Camera2D").reset_smoothing()
	await frames(10)


func wait_scene(scene_name: String, max_frames: int) -> bool:
	for i in max_frames:
		await physics_frame
		if current_scene != null and current_scene.name == scene_name and not st.is_transitioning:
			return true
	return false


## Ari now travels with Neo (demo), so she comments the first time he sits;
## click through her lines.
func end_talk() -> void:
	var dlg: Node = root.get_node("Dialogue")
	for i in 12:
		if not dlg.call(&"is_talking"):
			return
		await tap(&"interact")
		await frames(8)


func walk(action: StringName, n: int) -> void:
	ev(action, true)
	await frames(n)
	ev(action, false)
	await frames(4)


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	gs = root.get_node("GameState")
	st = root.get_node("SceneTransition")
	st.scene_ready.connect(_on_scene_ready)
	gs.new_game()
	change_scene_to_file("res://scenes/levels/vibe_test.tscn")
	await scene_changed
	await frames(10)
	p = player()

	# --- The house in the meadow ---
	var house: Node2D = current_scene.get_node_or_null("ArthursHouse")
	check(house != null, "Arthur's house stands in the meadow")
	var door = house.get_node("Door") if house != null else null
	check(door != null and not door.is_open, "front door starts closed")
	check(current_scene.get_node_or_null("from_house") != null, "meadow has a from_house spawn")
	check(gs.has_sword and not gs.has_shield, "sandbox start: sword only")
	await frames(30)
	check(get_first_node_in_group(&"companion") != null, "16 px Ari follows in the sandbox")
	await put(Vector2(176, 128), Vector2.UP)
	await frames(10)
	check(door != null and door.is_open, "door swings open as Neo walks up")
	await frames(12)
	await shot("meadow_door")

	# --- Walk in ---
	arrive_pos = Vector2.INF
	ev(&"move_up", true)
	var ok: bool = await wait_scene("ArthursHouse16", 300)
	ev(&"move_up", false)
	check(ok, "walking into the doorway enters the house")
	await frames(6)
	p = player()
	check(arrive_pos.distance_to(Vector2(80, 178)) < 1.0, "arrives on from_yard (%s)" % arrive_pos)
	check(p.facing == Vector2.UP, "faces into the room")
	check(p.get_node("Camera2D").zoom == Vector2.ONE, "camera zoom 1 inside")
	check(not root.get_node("HUD").visible, "64 px HUD hidden inside")
	await frames(30)
	check(get_first_node_in_group(&"companion") != null, "Ari comes inside too")
	await shot("arrive")

	# --- Tiles and props ---
	var floor_layer: TileMapLayer = current_scene.get_node("Floor")
	var walls: TileMapLayer = current_scene.get_node("Walls")
	# Both wings below their 2-row wall bays, plus the floor under the door jambs.
	check(floor_layer.get_used_cells().size() >= 10 * 10 + 10 * 6, "floor covers both wings (%d cells)" % floor_layer.get_used_cells().size())
	check(walls.get_used_cells().size() > 60, "walls and beams painted (%d cells)" % walls.get_used_cells().size())
	check(p.ground_material() == &"wood", "footsteps read wood (%s)" % p.ground_material())
	for n in ["Bed", "Nightstand", "Bookshelf", "WeaponRack", "WorkTable", "ChairLeft", "ChairRight", "WorkStool", "Anvil",
			"HearthRug", "Doormat", "WallShelf", "Forge", "Cauldron", "QuenchTub", "WallClock", "WallSconce",
			"CrateSW", "BarrelSW", "EquipmentChest", "Arthur"]:
		check(current_scene.get_node_or_null(n) != null, "%s placed" % n)
	var forge = current_scene.get_node("Forge")
	check(forge.get("anim_sheet") != null, "forge is animated")

	# --- Walls ---
	await put(Vector2(184, 84), Vector2.UP)
	await walk(&"move_up", 70)
	check(p.global_position.y > 30.0 and p.global_position.y < 60.0, "north wall stops Neo (y %.0f)" % p.global_position.y)
	await put(Vector2(60, 172), Vector2.LEFT)
	await walk(&"move_left", 70)
	check(p.global_position.x > 2.0 and p.global_position.x < 60.0, "west wall or props stop Neo (x %.0f)" % p.global_position.x)
	await put(Vector2(110, 178), Vector2.DOWN)
	await walk(&"move_down", 50)
	check(p.global_position.y < 196.0, "south wall stops Neo beside the door (y %.0f)" % p.global_position.y)
	await put(Vector2(210, 114), Vector2.DOWN)
	await walk(&"move_down", 50)
	check(p.global_position.y < 132.0, "east wing's south wall stops Neo (y %.0f)" % p.global_position.y)
	await put(Vector2(280, 118), Vector2.RIGHT)
	await walk(&"move_right", 60)
	check(p.global_position.x < 318.0, "east outer wall stops Neo (x %.0f)" % p.global_position.x)
	await put(Vector2(140, 146), Vector2.RIGHT)
	await walk(&"move_right", 40)
	check(p.global_position.x < 158.0, "inner L wall stops Neo (x %.0f)" % p.global_position.x)
	await put(Vector2(140, 60), Vector2.RIGHT)
	await walk(&"move_right", 50)
	check(p.global_position.x < 158.0, "divider wall closes off the workshop (x %.0f)" % p.global_position.x)
	var side_door: Node = current_scene.get_node_or_null("DividerDoor")
	check(side_door != null and not side_door.get("is_open"), "divider doorway has a closed side door")
	await put(Vector2(140, 114), Vector2.RIGHT)
	check(side_door != null and side_door.get("is_open") and side_door.get("_row") == 0,
			"the side door swings east, away from Neo")
	await frames(20)
	await shot("side_door_open")
	await walk(&"move_right", 50)
	check(p.global_position.x > 185.0, "doorway in the divider leads into the workshop (x %.0f)" % p.global_position.x)
	check(current_scene.get_node_or_null("DividerBeams") != null, "divider wall is trimmed with beams")
	check(current_scene.name == "ArthursHouse16", "still inside")
	await put(Vector2(260, 60), Vector2.DOWN)
	await frames(20)
	check(side_door != null and not side_door.get("is_open") and is_zero_approx(float(side_door.get("_frame"))),
			"the side door closes behind Neo")
	await put(Vector2(120, 112), Vector2.RIGHT)
	await shot("side_door_closed")
	await put(Vector2(200, 114), Vector2.LEFT)
	check(side_door != null and side_door.get("is_open") and side_door.get("_row") == 1,
			"from the workshop it swings west")
	await put(Vector2(260, 60), Vector2.DOWN)

	# --- Chest: sword and shield ---
	var chest = current_scene.get_node("EquipmentChest")
	await put(chest.global_position + Vector2(0, 12), Vector2.UP)
	await tap(&"interact")
	check(chest.is_open, "chest opens")
	check(gs.has_sword and gs.has_shield, "chest grants sword and shield")
	await frames(14)
	await shot("chest_open")
	await frames(60)

	# --- Shield on Neo ---
	await put(Vector2(96, 160), Vector2.RIGHT)
	ev(&"shield", true)
	await frames(12)
	check(p.state == p.State.SHIELD_HOLD or p.state == p.State.SHIELD_PARRY, "shield raised (state %d)" % p.state)
	check(p.shield_sprite.visible, "shield sprite shows")
	await shot("shield")
	ev(&"move_down", true)
	await frames(12)
	check(String(p.body_sprite.animation).begins_with("shield_walk"), "shield walk plays while guarding (%s)" % p.body_sprite.animation)
	ev(&"move_down", false)
	ev(&"shield", false)
	await frames(10)

	# --- Arthur ---
	var arthur = current_scene.get_node("Arthur")
	check(arthur.current_action() == "hammer", "Arthur is hammering")
	var struck: Array[int] = [0]
	arthur.struck.connect(func() -> void: struck[0] += 1)
	var light: PointLight2D = current_scene.get_node("ForgeLight")
	var peak: float = 0.0
	for i in 120:
		await physics_frame
		peak = maxf(peak, light.energy)
	check(struck[0] > 0, "hammer strikes the anvil (%d)" % struck[0])
	check(peak > 0.95, "forge light flares on a strike (peak %.2f)" % peak)
	await put(arthur.global_position + Vector2(-16, 2), Vector2.RIGHT)
	await tap(&"interact")
	check(arthur.is_talking, "E talks to Arthur")
	check(arthur.current_action() == "idle", "Arthur stops to talk")
	await frames(6)
	await shot("arthur_talk")
	await frames(int(arthur.talk_time * 60.0) + 20)
	check(not arthur.is_talking and arthur.current_action() == "hammer", "Arthur goes back to work")

	# --- Table chairs: side-view chairs facing the table from both sides ---
	for side in [["ChairLeft", false, Vector2.RIGHT], ["ChairRight", true, Vector2.LEFT]]:
		var chair = current_scene.get_node(side[0])
		check(chair.region == Rect2(116, 44, 14, 22) and chair.flip_h == side[1], "%s is the side-view chair facing the table" % side[0])
		await put(chair.global_position + Vector2(0, 12), Vector2.UP)
		await tap(&"interact")
		check(p.state == p.State.SIT and p.facing == side[2], "E sits Neo on %s, facing the table" % side[0])
		await frames(10)
		await end_talk()
		await shot("sit_" + String(side[0]).to_lower())
		await walk(&"move_down", 10)
		await frames(20)  # the hop off the seat takes a few frames
		check(p.state != p.State.SIT, "moving stands Neo up from %s" % side[0])

	# --- Stool in Arthur's work area, facing him at the anvil ---
	var stool = current_scene.get_node("WorkStool")
	check(stool.region == Rect2(238, 2, 14, 16) and stool.global_position.x > 176.0, "stool stands inside Arthur's workshop")
	await put(stool.global_position + Vector2(0, 12), Vector2.UP)
	await tap(&"interact")
	check(p.state == p.State.SIT and p.facing == Vector2.RIGHT, "E sits Neo on the work stool, facing the forge corner")
	await frames(10)
	await end_talk()
	await shot("sit_stool")
	await walk(&"move_down", 10)
	await frames(20)
	check(p.state != p.State.SIT, "moving stands Neo up from the stool")

	# --- Bed: sit, hold E to sleep ---
	var bed = current_scene.get_node("Bed/BedSeat")
	gs.health = 1
	await put(Vector2(44, 64), Vector2.LEFT)
	bed.interact(p)
	await frames(10)
	check(p.state == p.State.SIT, "Neo sits on the bed")
	await end_talk()
	await shot("bed_sit")
	ev(&"interact", true)
	var slept: bool = false
	for i in 90:
		await physics_frame
		if p.state == p.State.SLEEP:
			slept = true
			break
	ev(&"interact", false)
	check(slept, "holding E on the bed sleeps")
	await shot("sleep")
	for i in 400:
		await physics_frame
		if p.state == p.State.IDLE and p.input_enabled:
			break
	check(gs.health == gs.max_health(), "sleep heals to full")
	check(p.state == p.State.IDLE, "Neo gets up after sleeping")
	await frames(10)

	# --- Crate smashes ---
	var crate = current_scene.get_node("CrateSW")
	await put(crate.global_position + Vector2(16, -2), Vector2.LEFT)
	await tap(&"attack")
	await frames(30)
	check(crate.is_broken, "sword smashes the crate")
	await shot("crate")

	# --- Walk back out ---
	await put(Vector2(80, 178), Vector2.DOWN)
	arrive_pos = Vector2.INF
	ev(&"move_down", true)
	ok = await wait_scene("DawnhearthField", 300)
	ev(&"move_down", false)
	check(ok, "front door leads out to the Dawnhearth field")
	await frames(6)
	p = player()
	var fh: Node2D = current_scene.get_node_or_null("from_house") as Node2D
	check(fh != null and arrive_pos.distance_to(fh.global_position) < 1.0, "arrives on from_house (%s)" % arrive_pos)
	check(p.facing == Vector2.DOWN, "faces away from the door")
	check(gs.has_sword and gs.has_shield, "equipment kept outside")
	await frames(20)
	await shot("meadow_back")

	print("RESULT %d passed, %d failed" % [passed, failed])
	print("DONE")
	quit(0 if failed == 0 else 1)
