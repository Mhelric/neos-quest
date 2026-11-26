extends SceneTree
## Blacksmith Yard (Phase 1, step 5): layout, collisions, door, footsteps,
## breakables, signpost, Peapods and Ari's arrival from the forest gate.

const OUT: String = "res://tests/shots/"
var passed: int = 0
var failed: int = 0
var p
var gs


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


func shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + name + ".png")


func put(pos: Vector2, face: Vector2 = Vector2.DOWN) -> void:
	p.global_position = pos
	p.velocity = Vector2.ZERO
	p.face(face)
	p._change_state(p.State.IDLE)
	p.get_node("Camera2D").reset_smoothing()
	await frames(12)


func walk(action: StringName, n: int) -> void:
	ev(action, true)
	await frames(n)
	ev(action, false)
	await frames(3)


func count(prefix: String) -> int:
	var n: int = 0
	for c in current_scene.get_children():
		if String(c.name).begins_with(prefix):
			n += 1
	return n


func load_yard() -> void:
	change_scene_to_file("res://scenes/levels/blacksmith_yard.tscn")
	await scene_changed
	await frames(5)
	p = current_scene.get_node("Player")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	gs = root.get_node("GameState")
	gs.new_game()
	await load_yard()

	# --- Layout ---
	var ground: TileMapLayer = current_scene.get_node("Ground")
	var features: TileMapLayer = current_scene.get_node("Features")
	check(ground.get_used_cells().size() == 40 * 24, "meadow covers 40x24 tiles")
	check(features.get_cell_atlas_coords(Vector2i(20, 7)) == Vector2i(4, 0) and features.get_cell_atlas_coords(Vector2i(20, 8)) == Vector2i(4, 2), "2-tile road runs east along rows 7-8")
	check(features.get_cell_atlas_coords(Vector2i(23, 14)) == Vector2i(10, 1), "pond painted")
	check(features.get_cell_atlas_coords(Vector2i(33, 16)) == Vector2i(7, 1), "cliff plateau painted")
	check(current_scene.area_id == &"blacksmith_yard", "area_id is blacksmith_yard")
	check(current_scene.get_node_or_null("Cottage") != null, "cottage built")
	var cottage_hit: bool = false
	for c in current_scene.get_node("Cottage").get_children():
		if c.has_method("get_hit_material"):
			cottage_hit = true
	check(not cottage_hit, "cottage is not hittable")
	var cottage_sprite: Sprite2D = null
	for c in current_scene.get_node("Cottage").get_children():
		if c is Sprite2D:
			cottage_sprite = c
	check(cottage_sprite != null and cottage_sprite.texture.resource_path.ends_with("arthurs_cottage_large.png")
		and cottage_sprite.scale == Vector2.ONE, "large cottage drawn at 1:1")
	var door_x: float = current_scene.get_node("CottageDoor").global_position.x
	check(absf(current_scene.door_position().x - door_x) < 2.0,
		"CottageDoor lines up with the drawn door (%.0f / %.0f)" % [current_scene.door_position().x, door_x])
	check(gs.has_sword and gs.has_shield, "run directly: starts equipped")
	check(p.global_position.distance_to(Vector2(232, 256)) < 1.0, "Neo starts by the cottage door")
	var cam: Camera2D = p.get_node("Camera2D")
	check(cam.limit_left == 0 and cam.limit_right == 1280 and cam.limit_top == 0 and cam.limit_bottom == 768, "camera scrolls within the yard")
	var grass_n: int = count("TallGrass")
	print("  tall grass ", grass_n, " pots ", count("Pot"), " crates ", count("Crate"), " bushes ", count("Bush"))
	check(grass_n >= 40, "lots of tall grass to cut (%d)" % grass_n)
	check(count("Pot") == 2 and count("Crate") == 2 and count("Bush") == 4, "pots, crates and bushes placed")
	check(count("Oak") >= 8 and count("Pine") >= 8, "forest edge trees placed")
	check(count("Peapod") == 3, "3 Peapods")
	check(current_scene.get_node("TrainingDummy") != null, "training dummies")
	await frames(20)
	await shot("yard_start")

	# Remove Peapods for the walking tests (re-tested at the end).
	var pods: Array = []
	for c in current_scene.get_children():
		if String(c.name).begins_with("Peapod"):
			c.process_mode = Node.PROCESS_MODE_DISABLED
			c.visible = false
			pods.append(c)

	# --- Footsteps per ground ---
	await put(Vector2(600, 256))
	check(p.ground_material() == &"dirt", "road is dirt (%s)" % p.ground_material())
	await put(Vector2(700, 380))
	check(p.ground_material() == &"grass", "meadow is grass (%s)" % p.ground_material())

	# --- Collisions ---
	# Cottage wall: walking up beside the door stops at the wall.
	await put(Vector2(330, 270), Vector2.UP)
	await walk(&"move_up", 50)
	print("  cottage stop y ", p.global_position.y)
	check(p.global_position.y > 210.0, "cottage wall stops Neo (y %.0f)" % p.global_position.y)
	# Pond.
	await put(Vector2(680, 480), Vector2.RIGHT)
	await walk(&"move_right", 60)
	print("  pond stop x ", p.global_position.x)
	check(p.global_position.x < 720.0, "pond water stops Neo (x %.0f)" % p.global_position.x)
	# Cliff plateau.
	await put(Vector2(1070, 620), Vector2.UP)
	await walk(&"move_up", 60)
	check(p.global_position.y > 560.0, "cliff face stops Neo (y %.0f)" % p.global_position.y)
	# East gate is closed for now.
	await put(Vector2(1200, 256), Vector2.RIGHT)
	await walk(&"move_right", 90)
	check(p.global_position.x < 1290.0 and p.global_position.x > 1220.0, "Neo reaches the gate but can't leave (x %.0f)" % p.global_position.x)
	await shot("yard_gate")
	# North forest edge and south fence.
	await put(Vector2(700, 160), Vector2.UP)
	await walk(&"move_up", 80)
	check(p.global_position.y >= 56.0, "forest edge stops Neo (y %.0f)" % p.global_position.y)
	await put(Vector2(760, 700), Vector2.DOWN)
	await walk(&"move_down", 80)
	check(p.global_position.y <= 760.0, "south fence stops Neo (y %.0f)" % p.global_position.y)
	# Garden fence: enter only through the gap at the top.
	await put(Vector2(150, 370), Vector2.DOWN)
	await walk(&"move_down", 40)
	check(p.global_position.y < 400.0, "garden fence blocks (y %.0f)" % p.global_position.y)
	await put(Vector2(250, 370), Vector2.DOWN)
	await walk(&"move_down", 40)
	check(p.global_position.y > 410.0, "garden opening lets Neo in (y %.0f)" % p.global_position.y)
	await shot("yard_garden")

	# --- Cutting grass in the garden drops things sometimes ---
	var cut: int = 0
	for c in current_scene.get_children():
		if String(c.name).begins_with("TallGrass") and c.global_position.y > 400.0 and cut < 12:
			c.break_apart(p.global_position)
			cut += 1
	await frames(5)
	var broken: int = 0
	for c in current_scene.get_children():
		if String(c.name).begins_with("TallGrass") and c.is_broken:
			broken += 1
	check(broken == 12, "garden grass cuts")
	var swing_target = null
	for c in current_scene.get_children():
		if String(c.name).begins_with("TallGrass") and not c.is_broken and c.global_position.y > 400.0:
			swing_target = c
			break
	await put(swing_target.global_position + Vector2(0, 16), Vector2.UP)
	ev(&"attack", true)
	await frames(3)
	ev(&"attack", false)
	await frames(30)
	check(swing_target.is_broken, "sword cuts garden grass")

	# --- Signpost ---
	var post = current_scene.get_node("GateSign")
	await put(post.global_position + Vector2(0, 18), Vector2.UP)
	await frames(4)
	check(post._prompt.visible, "signpost shows [!] when Neo is close")
	await tap(&"interact")
	await frames(4)
	var dlg = root.get_node("Dialogue")
	check(dlg.is_talking(), "reading the signpost opens a bubble")
	await shot("yard_sign")
	for i in 20:
		if not dlg.is_talking():
			break
		await tap(&"interact")
		await frames(6)
	check(not dlg.is_talking(), "sign text can be closed")
	await frames(20)

	# --- Door into the house and back ---
	await put(Vector2(232, 240), Vector2.UP)
	ev(&"move_up", true)
	var ok: bool = false
	for i in 240:
		await physics_frame
		if current_scene != null and current_scene.name == "ArthursHouse":
			ok = true
			break
	ev(&"move_up", false)
	check(ok, "cottage door leads into Arthur's House")
	await frames(30)
	await load_yard()

	# --- Ari arrives from the forest gate once all Peapods are beaten ---
	await put(Vector2(900, 210), Vector2.RIGHT)
	for c in current_scene.get_children():
		if String(c.name).begins_with("Peapod"):
			c.take_hit(99, p.global_position)
	var ari = null
	var ari_start: Vector2 = Vector2.ZERO
	for i in 240:
		await physics_frame
		ari = get_first_node_in_group(&"companion")
		if ari != null:
			ari_start = ari.global_position
			break
	check(ari != null, "Ari appears after the Peapods are beaten")
	check(ari_start.x > 1200.0, "Ari flies in from the east gate (x %.0f)" % ari_start.x)
	for i in 300:
		await physics_frame
		if dlg.is_talking():
			break
	check(dlg.is_talking(), "Ari's intro talk starts")
	await frames(30)
	await shot("yard_ari_intro")
	for i in 60:
		if not dlg.is_talking():
			break
		await tap(&"interact")
		await frames(8)
	await frames(20)
	check(gs.has_flag(&"ari_joined"), "Ari has joined")
	check(p.input_enabled, "Neo can move again")

	print("RESULT %d passed, %d failed" % [passed, failed])
	quit()

