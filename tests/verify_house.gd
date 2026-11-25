extends SceneTree

const OUT: String = "res://tests/shots/"
var passed: int = 0
var failed: int = 0
var gs
var st
var arrive_pos: Vector2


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


func release_all() -> void:
	for a in [&"move_up", &"move_down", &"move_left", &"move_right", &"interact"]:
		ev(a, false)


func shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + name + ".png")


func player():
	return get_first_node_in_group(&"player")


func wait_scene(scene_name: String, max_frames: int) -> bool:
	for i in max_frames:
		await physics_frame
		if current_scene != null and current_scene.name == scene_name and not st.is_transitioning:
			return true
	return false


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	gs = root.get_node("GameState")
	st = root.get_node("SceneTransition")
	st.scene_ready.connect(_on_scene_ready)
	change_scene_to_file("res://scenes/levels/arthurs_house.tscn")
	await scene_changed
	await frames(5)
	var house = current_scene
	var p = player()
	check(p != null, "player in house")
	check(p.global_position.distance_to(Vector2(176, 176)) < 1.0, "player on start marker")
	check(p.facing == Vector2.DOWN, "facing default down")
	check(not gs.has_sword and not gs.has_shield, "starts with no sword/shield")
	check(house.get_node("Floor").get_used_cells().size() >= 96, "floor painted")
	check(house.get_node("Walls").get_used_cells().size() > 100, "walls painted")
	check(house.get_node_or_null("WallCollision") != null, "wall collisions built")
	check(house.get_node("ForgeLight").texture != null, "forge light texture")
	var cam: Camera2D = p.get_node("Camera2D")
	print("camera limits ", cam.limit_left, " ", cam.limit_right, " ", cam.limit_top, " ", cam.limit_bottom)
	check(cam.limit_left + cam.limit_right == 384 and cam.limit_top + cam.limit_bottom == 256, "camera centred on room")
	await frames(30)
	await shot("house_start")

	# Attack without a sword does nothing.
	ev(&"attack", true)
	await frames(2)
	ev(&"attack", false)
	check(p.state != p.State.SLASH, "no slash without sword")

	# Walk into the chest from below and open it.
	var chest = house.get_node("EquipmentChest")
	p.global_position = Vector2(262, 186)
	p.face(Vector2.UP)
	cam.reset_smoothing()
	ev(&"move_up", true)
	await frames(40)
	ev(&"move_up", false)
	await frames(4)
	print("player y after walking into chest: ", p.global_position.y)
	check(p.global_position.y > 150.0 and p.global_position.y < 170.0, "chest base blocks Neo")
	check(chest.get_node("Prompt").visible, "[E] prompt shows near chest")
	await shot("house_chest_prompt")
	ev(&"interact", true)
	await frames(2)
	ev(&"interact", false)
	await frames(2)
	check(chest.is_open, "chest opened")
	check(gs.has_sword and gs.has_shield, "sword and shield granted")
	check(gs.has_flag(&"arthurs_house_chest_opened"), "chest flag set")
	check(not chest.get_node("Prompt").visible, "prompt hidden after opening")
	await frames(25)
	await shot("house_chest_open")
	await frames(60)

	# Walls: walk up into the north wall and left into the west wall.
	release_all()
	p.global_position = Vector2(120, 140)
	ev(&"move_up", true)
	await frames(60)
	ev(&"move_up", false)
	print("north stop y = ", p.global_position.y)
	check(p.global_position.y >= 66.0 and p.global_position.y < 120.0, "north wall stops Neo (rack/wall)")
	p.global_position = Vector2(40, 236)
	ev(&"move_left", true)
	await frames(40)
	ev(&"move_left", false)
	print("west stop x = ", p.global_position.x)
	check(p.global_position.x >= 2.0 and p.global_position.x < 30.0, "west wall stops Neo")
	p.global_position = Vector2(100, 236)
	ev(&"move_down", true)
	await frames(40)
	ev(&"move_down", false)
	print("south stop y = ", p.global_position.y)
	check(p.global_position.y <= 256.0, "south wall stops Neo beside the door")
	check(current_scene == house, "still in house")

	# Leave through the door.
	p.global_position = Vector2(192, 236)
	ev(&"move_down", true)
	var ok: bool = await wait_scene("DevSandbox", 240)
	ev(&"move_down", false)
	check(ok, "door leads to the yard (sandbox)")
	await frames(5)
	p = player()
	print("arrive ", arrive_pos, " now ", p.global_position)
	check(arrive_pos.distance_to(Vector2(352, 84)) < 1.0, "placed on from_house")
	check(p.facing == Vector2.DOWN, "faces down after leaving")
	check(gs.has_sword and gs.has_shield, "equipment kept in yard")
	current_scene.get_node("DebugLayer").visible = false
	await frames(20)
	await shot("yard_arrive")

	# Back into the house.
	ev(&"move_up", true)
	ok = await wait_scene("ArthursHouse", 240)
	ev(&"move_up", false)
	check(ok, "yard doormat leads back into the house")
	await frames(5)
	p = player()
	print("arrive ", arrive_pos, " now ", p.global_position)
	check(arrive_pos.distance_to(Vector2(192, 236)) < 1.0, "placed on from_yard")
	check(p.facing == Vector2.UP, "faces up after entering")
	check(current_scene.get_node("EquipmentChest").is_open, "chest stays open on return")
	await frames(20)
	await shot("house_return")
	print("RESULT passed=%d failed=%d" % [passed, failed])
	quit()
