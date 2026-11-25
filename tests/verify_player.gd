extends SceneTree

var fails: int = 0
var p
var gs: Node

func check(cond: bool, label: String) -> void:
	print(("PASS " if cond else "FAIL ") + label)
	if not cond:
		fails += 1

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func press(action: StringName) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)

func release(action: StringName) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = false
	Input.parse_input_event(ev)

func tap(action: StringName) -> void:
	# physics_frame fires BEFORE _physics_process, so wait 2 to see the result.
	press(action)
	await frames(2)
	release(action)

func release_all() -> void:
	for a in [&"move_up", &"move_down", &"move_left", &"move_right", &"attack", &"shield", &"roll", &"interact"]:
		release(a)

func wait_state(s: int, max_frames: int = 120) -> bool:
	for i in max_frames:
		if p.state == s:
			return true
		await physics_frame
	return p.state == s

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://scenes/levels/dev_sandbox.tscn")
	await scene_changed
	await frames(2)
	gs = root.get_node("GameState")
	p = current_scene.get_node("Player")
	var dummy = current_scene.get_node("TrainingDummy")
	for n in ["Peapod", "Peapod2"]:
		current_scene.get_node(n).free()

	check(p.state == p.State.IDLE and p.facing == Vector2.DOWN, "starts IDLE facing down")
	check(p.body_sprite.animation == &"idle_down" and p.body_sprite.is_playing(), "idle_down playing")
	check(not p.sheathed_sprite.visible, "back sword hidden facing down")
	p.face(Vector2.UP)
	await frames(1)
	check(p.sheathed_sprite.visible, "back sword shown facing up")
	p.face(Vector2.RIGHT)
	await frames(1)
	check(not p.sheathed_sprite.visible, "back sword hidden facing right")
	p.face(Vector2.DOWN)
	await frames(1)
	check(p.body_sprite.sprite_frames.get_frame_count(&"roll_right") == 10, "roll has 10 frames")

	# Movement
	var x0: float = p.global_position.x
	press(&"move_right")
	await frames(15)
	check(p.state == p.State.MOVE and p.facing == Vector2.RIGHT, "MOVE facing right")
	check(p.body_sprite.animation == &"walk_right", "walk_right anim")
	check(p.global_position.x > x0 + 10.0, "moved right (%.1f px)" % (p.global_position.x - x0))
	press(&"move_up")
	await frames(5)
	check(p.facing == Vector2.RIGHT, "diagonal keeps facing right")
	release(&"move_right")
	await frames(3)
	check(p.facing == Vector2.UP, "pure up turns facing up")
	press(&"move_left")
	release(&"move_up")
	await frames(4)
	check(p.facing == Vector2.LEFT and p.body_sprite.flip_h, "left uses flip_h")
	release_all()
	await frames(20)
	check(p.state == p.State.IDLE, "back to IDLE")

	# Slash + combo against the dummy (dummy at 352,150; stand below it facing up)
	p.global_position = Vector2(250, 202)
	p.face(Vector2.UP)
	await frames(2)
	await tap(&"attack")
	check(p.state == p.State.SLASH, "SLASH on attack")
	check(p.body_sprite.animation == &"swing_up", "swing_up anim")
	await frames(4)
	check(p.weapon_sprite.visible and not p.sheathed_sprite.visible, "sword in hand, not on back")
	# Sockets layer by draw order, never z_index (z_index lifted the sword
	# above Y-sorted props like the forge chimney).
	check(p.hand_socket.z_index == 0 and p.back_socket.z_index == 0, "sockets keep z_index 0")
	check(p.hand_socket.get_index() < p.body_sprite.get_index(), "swing up: sword drawn behind Neo")
	await tap(&"attack")  # queue combo 2
	await wait_state(p.State.IDLE, 120)
	check(dummy.total_hits == 2, "dummy hit once per swing over 2-hit combo (hits=%d)" % dummy.total_hits)

	# Mirroring: right vs left hand socket (open ground: the boulder at
	# 176,288 would make the left swing recoil)
	p.global_position = Vector2(400, 330)
	p.face(Vector2.RIGHT)
	await tap(&"attack")
	await frames(6)
	var right_x: float = p.hand_socket.position.x
	var right_rot: float = p.weapon_sprite.rotation_degrees
	check(p.hand_socket.z_index == 0 and p.hand_socket.get_index() > p.body_sprite.get_index(),
		"swing right: sword drawn in front of Neo, z_index 0")
	await wait_state(p.State.IDLE, 120)
	p.face(Vector2.LEFT)
	await tap(&"attack")
	await frames(6)
	check(is_equal_approx(p.hand_socket.position.x, -right_x) and is_equal_approx(p.weapon_sprite.rotation_degrees, -right_rot),
		"left swing mirrors right (x %.0f / %.0f, rot %.0f / %.0f)" % [right_x, p.hand_socket.position.x, right_rot, p.weapon_sprite.rotation_degrees])
	await wait_state(p.State.IDLE, 120)

	# Shield: parry, block, hit from behind
	p.face(Vector2.RIGHT)
	print("before shield: state=", p.State.keys()[p.state], " has_shield=", gs.has_shield)
	p.state_changed.connect(func(a, b): print("  state ", p.State.keys()[a], " -> ", p.State.keys()[b], " @", Engine.get_physics_frames(), " t=", p._state_time))
	press(&"shield")
	await frames(2)
	print("after shield: state=", p.State.keys()[p.state], " t=", p._state_time, " vis=", p.shield_sprite.visible)
	check(p.state == p.State.SHIELD_PARRY and p.shield_sprite.visible, "SHIELD_PARRY on press, shield visible")
	var front: Vector2 = p.global_position + Vector2(40, 0)
	check(p.receive_hit(1, front) == p.HitResult.PARRIED, "front hit in window = PARRIED")
	await frames(25)
	check(p.state == p.State.SHIELD_HOLD, "holding shield -> SHIELD_HOLD")
	check(p.receive_hit(1, front) == p.HitResult.BLOCKED, "front hit while holding = BLOCKED")
	check(gs.health == 8, "no damage from block/parry")
	await frames(5)  # let the small block pushback settle
	var planted: Vector2 = p.global_position
	press(&"move_down")
	await frames(10)
	check(p.global_position.distance_to(planted) < 0.5 and p.facing == Vector2.DOWN and p.state == p.State.SHIELD_HOLD,
		"shield: feet planted, d-pad turns him (moved %.2f px)" % p.global_position.distance_to(planted))
	release(&"move_down")
	press(&"move_right")
	await frames(3)
	release(&"move_right")
	await frames(2)
	check(p.facing == Vector2.RIGHT, "shield: turned back right")
	check(p.receive_hit(1, p.global_position + Vector2(-40, 0)) == p.HitResult.HIT, "hit from behind = HIT")
	check(p.state == p.State.HURT and gs.health == 7, "HURT and lost half heart")
	check(p.receive_hit(1, front) == p.HitResult.IGNORED, "invulnerable right after hit")
	release(&"shield")
	await wait_state(p.State.IDLE, 60)
	check(p.state == p.State.IDLE, "recovers to IDLE")

	# Roll
	await frames(60)
	press(&"move_down")
	await frames(2)
	await tap(&"roll")
	check(p.state == p.State.ROLL and p.is_invulnerable(), "ROLL with i-frames")
	check(p.receive_hit(1, p.global_position + Vector2(0, 40)) == p.HitResult.IGNORED, "hits ignored mid-roll")
	await wait_state(p.State.MOVE, 60)
	check(p.state == p.State.MOVE, "roll ends into MOVE while holding direction")
	release_all()

	# No sword = no slash
	gs.has_sword = false
	await frames(25)
	await tap(&"attack")
	check(p.state != p.State.SLASH and not p.sheathed_sprite.visible, "no sword: cannot slash, back empty")

	print("DONE, failures: ", fails)
	quit(fails)
