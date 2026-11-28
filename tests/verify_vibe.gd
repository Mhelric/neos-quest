extends SceneTree
## R0 vibe test (16 px reboot): the 320x180 view, the 16 px meadow, the 32x32
## placeholder Neo (walk, roll, swing), cutting, sword recoil on rocks, water
## and cliff collision, plus a camera smoothness readout while walking.
## Screenshots are saved at 4x in tests/shots/vibe_*.png.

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
	var img: Image = root.get_texture().get_image()
	img.resize(img.get_width() * 4, img.get_height() * 4, Image.INTERPOLATE_NEAREST)
	img.save_png(OUT + "vibe_" + name + ".png")


func put(pos: Vector2, face: Vector2 = Vector2.DOWN) -> void:
	p.global_position = pos
	p.velocity = Vector2.ZERO
	p.face(face)
	p._change_state(p.State.IDLE)
	p.get_node("Camera2D").reset_smoothing()
	await frames(12)


func find(prefix: String, near: Vector2) -> Node2D:
	var best: Node2D = null
	for c in current_scene.get_children():
		if String(c.name).begins_with(prefix) and (best == null or c.global_position.distance_to(near) < best.global_position.distance_to(near)):
			best = c
	return best


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	gs = root.get_node("GameState")
	gs.new_game()
	change_scene_to_file("res://scenes/levels/vibe_test.tscn")
	await scene_changed
	await frames(8)
	p = current_scene.get_node("Player")

	# --- Display ---
	check(root.get_visible_rect().size.y == 180.0, "game view is 180 px tall (%s)" % root.get_visible_rect().size)
	check(p.get_node("Camera2D").zoom == Vector2.ONE, "camera zoom 1")
	check(not root.get_node("HUD").visible, "64 px HUD hidden in the vibe test")

	# --- Layout ---
	var ground: TileMapLayer = current_scene.get_node("Ground")
	check(ground.get_used_cells().size() == 32 * 22, "meadow covers 32x22 tiles")
	check(ground.get_cell_atlas_coords(Vector2i(12, 11)) == Vector2i(7, 2), "clearing is full dirt")
	var pond_td: TileData = ground.get_cell_tile_data(Vector2i(21, 16))
	check(ground.get_cell_atlas_coords(Vector2i(21, 16)).y == 4 and pond_td != null and str(pond_td.get_custom_data("ground")) == "water",
			"pond centre is lively animated water")
	var life: Node = current_scene.get_node_or_null("WaterLife")
	var life_sprites: int = 0
	if life != null:
		for c: Node in life.get_children():
			if c is AnimatedSprite2D:
				life_sprites += 1
	check(life != null and life_sprites >= 6, "the pond has lily pads, leaves, fish and reeds (%d)" % life_sprites)
	check(ground.get_cell_atlas_coords(Vector2i(24, 3)) == Vector2i(1, 7), "cliff plateau painted")
	check(ground.get_cell_atlas_coords(Vector2i(24, 7)) == Vector2i(1, 10), "cliff face painted")
	check(p.body_sprite.sprite_frames.has_animation(&"walk_right"), "placeholder Neo frames loaded")
	await shot("spawn")
	await put(Vector2(250, 248), Vector2.RIGHT)
	await frames(30)
	await shot("pond")

	# --- Walk, footsteps ---
	await put(Vector2(150, 184), Vector2.RIGHT)
	check(p.ground_material() == &"dirt", "footsteps read dirt on the clearing")
	var x0: float = p.global_position.x
	var screen_x: Array[int] = []
	var scroll_x: Array[int] = []
	ev(&"move_right", true)
	for i in 50:
		await process_frame
		screen_x.append(int(round(p.get_global_transform_with_canvas().origin.x)))
		scroll_x.append(int(round(current_scene.get_viewport().canvas_transform.origin.x)))
	await shot("walk")
	ev(&"move_right", false)
	await frames(10)
	var walked: float = p.global_position.x - x0
	check(walked > 40.0 and walked < 90.0, "walks at ~72 px/s (%.0f px in ~50 frames)" % walked)
	var reversals: int = 0
	for i in range(2, screen_x.size()):
		var a: int = screen_x[i - 1] - screen_x[i - 2]
		var b: int = screen_x[i] - screen_x[i - 1]
		if a * b < 0:
			reversals += 1
	print("INFO neo screen x per frame: ", screen_x)
	print("INFO world scroll x per frame: ", scroll_x)
	check(reversals <= 2, "Neo doesn't wobble on screen while walking (%d back-and-forth steps)" % reversals)

	# --- Roll ---
	await put(Vector2(190, 184), Vector2.LEFT)
	x0 = p.global_position.x
	await tap(&"roll")
	await frames(24)
	check(x0 - p.global_position.x > 20.0, "roll covers about 2 tiles (%.0f px)" % (x0 - p.global_position.x))

	# --- Roll flows straight into walking / running (no slow-down dip) ---
	for run_too: bool in [false, true]:
		await put(Vector2(150, 184), Vector2.RIGHT)
		ev(&"move_right", true)
		if run_too:
			ev(&"run", true)
		await frames(14)
		var cruise: float = p.velocity.length()
		await tap(&"roll")
		var slowest: float = INF
		var moved_at: int = -1
		for i in 36:
			await physics_frame
			slowest = minf(slowest, p.velocity.length())
			if moved_at < 0 and p.state == p.State.MOVE:
				moved_at = i
		var label: String = "run" if run_too else "walk"
		print("INFO roll->%s cruise %.0f slowest %.0f, MOVE after %d frames" % [label, cruise, slowest, moved_at])
		check(slowest >= cruise * 0.95, "roll never drops below %s speed (%.0f vs %.0f)" % [label, slowest, cruise])
		check(moved_at >= 0 and moved_at <= 20, "roll hands over to %s early (frame %d)" % [label, moved_at])
		ev(&"move_right", false)
		ev(&"run", false)
		await frames(10)

	# --- Neo v2 idle: hold 2.5-4 s, blink 80 + 50 ms, fidget every 3rd (C3) ---
	var sf: SpriteFrames = p.body_sprite.sprite_frames
	var idle_tex: AtlasTexture = sf.get_frame_texture(&"idle_down", 0)
	var walk_tex: AtlasTexture = sf.get_frame_texture(&"walk_down", 0)
	check(idle_tex.atlas.resource_path.ends_with("neo_idle_v2_32x32.png") and walk_tex.atlas.resource_path.ends_with("neo_walk_v2_32x32.png")
			and sf.has_animation(&"idle_fidget_right"), "Neo uses the v2 idle, idle_fidget and walk sheets")
	await put(Vector2(150, 184), Vector2.DOWN)
	var held: float = 0.0
	while p.body_sprite.frame == 0 and p.state == p.State.IDLE and held < 5.0:
		await physics_frame
		held += 1.0 / Engine.physics_ticks_per_second
	held += 12.0 / Engine.physics_ticks_per_second  # put() waited 12 frames already
	var blink_ms: Array[int] = []
	var t_start: int = Time.get_ticks_msec()
	var seen: int = p.body_sprite.frame
	for i in 30:
		await physics_frame
		if p.body_sprite.frame != seen:
			blink_ms.append(Time.get_ticks_msec() - t_start)
			t_start = Time.get_ticks_msec()
			seen = p.body_sprite.frame
		if seen == 0:
			break
	print("INFO idle hold %.2f s, blink frame times %s ms" % [held, blink_ms])
	check(held >= 2.4 and held <= 4.3, "idle holds the pose 2.5-4 s (%.2f s)" % held)
	check(blink_ms.size() == 2 and absi(blink_ms[0] - 80) <= 25 and absi(blink_ms[1] - 50) <= 25,
			"then blinks for about 80 + 50 ms (%s)" % [blink_ms])
	p.idle_hold_min = 0.2
	p.idle_hold_max = 0.25
	await put(Vector2(150, 184), Vector2.DOWN)
	var fidget_at: int = -1
	var holds_before: int = 0
	var back_to_idle: bool = false
	for i in 240:
		await physics_frame
		var a: String = String(p.body_sprite.animation)
		if fidget_at < 0 and a.begins_with("idle_fidget"):
			fidget_at = i
			holds_before = p._idle_holds
		if fidget_at >= 0 and a == "idle_down" and p.body_sprite.frame == 0:
			back_to_idle = true
			break
	check(fidget_at >= 0 and holds_before == 3, "the 3rd idle cycle plays idle_fidget (hold #%d)" % holds_before)
	check(back_to_idle, "after the fidget Neo returns to the held idle pose")
	p.idle_hold_min = 2.5
	p.idle_hold_max = 4.0

	# --- Roll is driven by its animation events (RT-MOV-03) ---
	await put(Vector2(190, 184), Vector2.LEFT)
	x0 = p.global_position.x
	ev(&"roll", true)
	await physics_frame
	for i in 5:
		if p.state == p.State.ROLL:
			break
		await physics_frame
	ev(&"roll", false)
	var roll_speeds: Dictionary = {}
	var iframe_frames: Dictionary = {}
	while p.state == p.State.ROLL:
		var f: int = p.body_sprite.frame
		roll_speeds[f] = maxf(float(roll_speeds.get(f, 0.0)), p.velocity.length())
		if p.is_invulnerable():
			iframe_frames[f] = true
		await physics_frame
	await frames(20)
	var roll_dist: float = x0 - p.global_position.x
	print("INFO roll peak speed per frame: ", roll_speeds, " i-frames on: ", iframe_frames.keys(), " distance %.0f" % roll_dist)
	check(absf(float(roll_speeds.get(0, 0.0)) - 110.0) < 3.0 and absf(float(roll_speeds.get(2, 0.0)) - 180.0) < 3.0,
			"roll speed follows the frames: 110 then a 180 burst")
	check(iframe_frames.has(1) and iframe_frames.has(3) and not iframe_frames.has(0) and not iframe_frames.has(5),
			"roll i-frames come from the events (frames 1-3 only)")
	check(roll_dist > 40.0 and roll_dist < 70.0, "roll covers about 3 tiles (%.0f px)" % roll_dist)

	# --- Roll into a wall bounces Neo back about a tile (RT-MOV-04) ---
	var bounce_at: Array = []
	var on_bounce := func(c: Vector2) -> void: bounce_at.append(c)
	p.bounced.connect(on_bounce)
	await put(Vector2(380, 150), Vector2.UP)
	ev(&"roll", true)
	await physics_frame
	ev(&"roll", false)
	var saw_bounce: bool = false
	for i in 50:
		await physics_frame
		if p.state == p.State.BOUNCE:
			saw_bounce = true
	await frames(5)
	var back: float = p.global_position.y - (bounce_at[0].y if not bounce_at.is_empty() else p.global_position.y)
	print("INFO bounce contact ", bounce_at, " ended %.1f px back" % back)
	check(saw_bounce and bounce_at.size() == 1, "rolling into the cliff face bounces Neo")
	check(back >= 12.0 and back <= 24.0, "the bounce pushes him back about a tile (%.0f px)" % back)
	check(p.state == p.State.IDLE, "he's free to act after the bounce")
	bounce_at.clear()
	await put(Vector2(150, 184), Vector2.RIGHT)
	await tap(&"roll")
	await frames(30)
	check(bounce_at.is_empty(), "an open-ground roll doesn't bounce")
	p.bounced.disconnect(on_bounce)

	# --- Shield walk at 60 % of walk speed (RT-MOV-02) ---
	gs.has_shield = true
	await put(Vector2(150, 184), Vector2.RIGHT)
	ev(&"shield", true)
	await frames(10)
	ev(&"move_right", true)
	await frames(20)
	var shield_speed: float = p.velocity.length()
	var shield_anim: String = String(p.body_sprite.animation)
	ev(&"move_right", false)
	ev(&"shield", false)
	await frames(10)
	gs.has_shield = false
	check(absf(shield_speed - 43.0) < 1.5 and shield_anim.begins_with("shield_walk"),
			"shield walk moves at 43 px/s with the shield-walk sheet (%.1f, %s)" % [shield_speed, shield_anim])

	# --- Swing cuts a bush ---
	var bush: Node2D = find("Bush", Vector2(252, 128))
	await put(bush.global_position + Vector2(-12, 0), Vector2.RIGHT)
	ev(&"attack", true)
	await process_frame
	await frames(3)
	ev(&"attack", false)
	await frames(2)
	await shot("swing")
	await frames(20)
	check(bush.is_broken, "sword cuts a bush")

	# --- Swing frames close up (anchor check): one row per direction ---
	var strip := Image.create_empty(48 * 6, 48 * 4, false, Image.FORMAT_RGBA8)
	var row: int = 0
	for dir in [Vector2.DOWN, Vector2.UP, Vector2.RIGHT, Vector2.LEFT]:
		await put(Vector2(200, 170), dir)
		ev(&"attack", true)
		await process_frame
		ev(&"attack", false)
		for col in 6:
			await RenderingServer.frame_post_draw
			var view: Image = root.get_texture().get_image()
			view.convert(Image.FORMAT_RGBA8)
			var c: Vector2 = p.get_global_transform_with_canvas().origin
			strip.blit_rect(view, Rect2i(int(c.x) - 24, int(c.y) - 34, 48, 48), Vector2i(col * 48, row * 48))
			await frames(2)
		await frames(12)
		row += 1
	strip.resize(strip.get_width() * 4, strip.get_height() * 4, Image.INTERPOLATE_NEAREST)
	strip.save_png(OUT + "vibe_swing_frames.png")

	# --- Tall grass patch ---
	var tuft: Node2D = find("TallGrass", Vector2(50, 250))
	await put(tuft.global_position + Vector2(0, -12), Vector2.DOWN)
	await tap(&"attack")
	await frames(20)
	check(tuft.is_broken, "sword cuts tall grass")
	await shot("grass")
	await put(Vector2(18, 254), Vector2.RIGHT)
	ev(&"move_right", true)
	await frames(80)
	ev(&"move_right", false)
	await frames(4)
	check(p.global_position.x > 100.0, "Neo walks through the tall grass patch (x %.0f)" % p.global_position.x)

	# --- Rock recoil ---
	var rock: Node2D = find("Rock", Vector2(326, 134))
	await put(rock.global_position + Vector2(-16, 0), Vector2.RIGHT)
	var recoiled: bool = false
	ev(&"attack", true)
	await process_frame
	ev(&"attack", false)
	for i in 30:
		await physics_frame
		if p.state == p.State.RECOIL:
			recoiled = true
	check(recoiled, "rock bounces the sword back")

	# --- Water and cliff block Neo ---
	await put(Vector2(250, 250), Vector2.RIGHT)
	ev(&"move_right", true)
	await frames(90)
	ev(&"move_right", false)
	await frames(5)
	check(p.global_position.x < 300.0, "pond blocks Neo (stopped at x %.0f)" % p.global_position.x)
	await shot("pond")
	await put(Vector2(380, 170), Vector2.UP)
	ev(&"move_up", true)
	await frames(90)
	ev(&"move_up", false)
	await frames(5)
	check(p.global_position.y > 120.0, "cliff face blocks Neo (stopped at y %.0f)" % p.global_position.y)
	await shot("cliff")

	# --- Esc opens the 16 px pause menu (not the old 64 px one) ---
	await tap(&"pause")
	var pp: Node = current_scene.get(&"pixel_pause")
	check(paused and pp != null and pp.get(&"is_open"), "Esc opens the 16 px pause menu")
	if pp != null:
		pp.call(&"close")
	await frames(4)
	check(not paused, "closing it resumes the game")

	print("RESULT %d passed, %d failed" % [passed, failed])
	print("DONE")
	quit(0 if failed == 0 else 1)
