extends SceneTree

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


func shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + name + ".png")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	gs = root.get_node("GameState")
	var dlg = root.get_node("Dialogue")
	gs.new_game()
	gs.set_flag(&"ari_joined")
	change_scene_to_file("res://scenes/levels/arthurs_house.tscn")
	await scene_changed
	await frames(8)
	p = current_scene.get_node("Player")

	var stool_seat = current_scene.get_node_or_null("StoolLeft/StoolLeftSeat")
	var stool_r = current_scene.get_node_or_null("StoolRight/StoolRightSeat")
	var bed_seat = current_scene.get_node_or_null("Bed/BedSeat")
	check(stool_seat != null and stool_r != null and bed_seat != null, "house stools and bed have Seat interactables")

	# 1. Sit on StoolLeft (E), verify sitting state, facing, prompt hidden, and Ari reaction.
	var before_stool := Vector2(262, 220)
	p.global_position = before_stool
	p.face(Vector2.RIGHT)
	await frames(4)
	await frames(30)
	check(stool_seat.is_prompt_visible() and stool_seat.get_prompt_text() == "[E] Sit", "stool shows [E] Sit prompt nearby")
	ev(&"interact", true)
	await frames(3)
	ev(&"interact", false)
	await frames(6)
	check(p.state == p.State.SIT, "pressing E sits Neo on StoolLeft")
	check(p.facing == Vector2.RIGHT, "Neo faces BlueprintTable while seated on StoolLeft")
	check(dlg.is_talking(), "Ari reacts the first time Neo sits on a stool")
	# Dismiss Ari's reaction dialogue.
	for i in 12:
		if not dlg.is_talking():
			break
		ev(&"interact", true)
		await frames(2)
		ev(&"interact", false)
		await frames(4)
	await frames(20)
	await shot("seat_stool")

	# 2. Moving stands Neo back up cleanly.
	ev(&"move_left", true)
	await frames(6)
	ev(&"move_left", false)
	await frames(4)
	check(p.state != p.State.SIT, "movement input stands Neo up from stool")
	check(p.global_position.distance_to(before_stool) < 25.0, "Neo stands back up near pre-sit spot")

	# 3. Sit on Bed, verify Hold E: Sleep prompt, then hold E (~0.6s) to sleep and heal full!
	gs.health = 2
	var slept_count: Array = [0]
	p.slept.connect(func(_s) -> void: slept_count[0] += 1)
	p.global_position = Vector2(304, 120)
	p.face(Vector2.RIGHT)
	await frames(5)
	ev(&"interact", true)
	await frames(3)
	ev(&"interact", false)
	await frames(6)
	check(p.state == p.State.SIT, "pressing E sits Neo on Bed")
	# Dismiss Ari's first bed-sit reaction.
	var bed_react_seen: bool = dlg.is_talking()
	check(bed_react_seen, "Ari reacts the first time Neo sits on his bed")
	for i in 16:
		if not dlg.is_talking():
			break
		ev(&"interact", true)
		await frames(2)
		ev(&"interact", false)
		await frames(4)
	await frames(20)
	check(bed_seat.is_prompt_visible() and bed_seat.get_prompt_text() == "Hold E: Sleep", "bed shows 'Hold E: Sleep' while seated")
	await shot("seat_bed")

	# Hold E for ~0.75s to trigger sleep.
	ev(&"interact", true)
	for i in 50:
		await physics_frame
		if p.state == p.State.SLEEP:
			break
	ev(&"interact", false)
	check(p.state == p.State.SLEEP or slept_count[0] > 0, "holding E on bed triggers Sleep")
	# Wait for fade-out, heal, fade-in, and automatic stand-up.
	for i in 120:
		await physics_frame
		if slept_count[0] > 0 and p.state == p.State.IDLE and p.input_enabled:
			break
	check(slept_count[0] == 1, "slept hook signal emitted once")
	check(gs.health == gs.max_health(), "sleeping heals Neo to full (%d/%d)" % [gs.health, gs.max_health()])
	check(p.state == p.State.IDLE and p.input_enabled, "Neo stands up with input restored after waking")

	# 4. Getting hit while seated knocks Neo off cleanly (seat freed,
	#    feet collision back), and hits are ignored while asleep.
	gs.health = gs.max_health()
	p.global_position = before_stool
	p.face(Vector2.RIGHT)
	await frames(5)
	ev(&"interact", true)
	await frames(3)
	ev(&"interact", false)
	await frames(6)
	check(p.state == p.State.SIT, "re-seated on StoolLeft for hit test")
	var res = p.receive_hit(1, p.global_position + Vector2(40, 0))
	await frames(3)
	check(res == p.HitResult.HIT and p.state == p.State.HURT, "hit while seated hurts Neo")
	check(p.current_seat() == null and stool_seat._occupant == null, "hit frees the seat")
	check(not p.get_node("FeetCollision").disabled, "feet collision restored after hit while seated")
	await frames(70)
	check(p.state == p.State.IDLE, "Neo recovers to idle after the hit")
	p._invulnerable_left = 0.0
	p._seat = bed_seat
	p._change_state(p.State.SLEEP)
	check(p.receive_hit(1, p.global_position + Vector2(40, 0)) == p.HitResult.IGNORED, "hits are ignored while asleep")
	p._change_state(p.State.SIT)
	p.stand_up()
	await frames(3)

	print("RESULT %d passed, %d failed" % [passed, failed])
	quit()
