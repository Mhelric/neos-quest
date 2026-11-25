extends SceneTree

const OUT: String = "res://tests/shots/"
var passed: int = 0
var failed: int = 0
var gs
var p
var pod
var pea_script
var shots_on: bool = true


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
	await frames(2)
	ev(action, false)


func shot(name: String) -> void:
	if not shots_on:
		return
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	img.save_png(OUT + name + ".png")


func peas() -> Array:
	var out: Array = []
	for c in current_scene.get_children():
		if c.get_script() == pea_script and not c._done:
			out.append(c)
	return out


func clear_peas() -> void:
	for c in current_scene.get_children():
		if c.get_script() == pea_script:
			c.queue_free()


func place(neo_pos: Vector2, neo_face: Vector2, pod_pos: Vector2) -> void:
	clear_peas()
	p.global_position = neo_pos
	p.face(neo_face)
	p.velocity = Vector2.ZERO
	pod.global_position = pod_pos
	pod.velocity = Vector2.ZERO
	pod._home = pod_pos
	if pod.state != pod.State.IDLE and pod.state != pod.State.WANDER:
		pod._change_state(pod.State.SCUTTLE)
	pod._spit_timer = 1.0
	p.get_node("Camera2D").reset_smoothing()
	await frames(2)


func wait_for(cond: Callable, max_frames: int) -> bool:
	for i in max_frames:
		if cond.call():
			return true
		await physics_frame
	return cond.call()


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	pea_script = load("res://scripts/enemies/pea_projectile.gd")
	root.get_node("GameState").health_changed.connect(func(c, m): print("  [hp] ", c, "/", m, " t=", Time.get_ticks_msec()))
	gs = root.get_node("GameState")
	change_scene_to_file("res://scenes/levels/dev_sandbox.tscn")
	await scene_changed
	await frames(5)
	current_scene.get_node("DebugLayer").visible = false
	current_scene.get_node("Peapod2").queue_free()
	current_scene.get_node("TrainingDummy").queue_free()
	current_scene.get_node("TrainingDummy2").queue_free()
	p = current_scene.get_node("Player")
	pod = current_scene.get_node("Peapod")
	await frames(2)
	check(gs.has_sword and gs.has_shield, "sandbox gives sword+shield")
	check(pod.health == pod.max_health, "peapod full health")

	# 1. Calm when Neo is far away.
	await place(Vector2(620, 80), Vector2.DOWN, Vector2(130, 340))
	await frames(60)
	check(pod.state == pod.State.IDLE or pod.state == pod.State.WANDER, "idle/wander when Neo is far")
	check(peas().is_empty(), "no spitting when far")

	# 2. Aggro and keep distance.
	await place(Vector2(200, 300), Vector2.LEFT, Vector2(170, 300))
	var ok: bool = await wait_for(func(): return pod.state == pod.State.SCUTTLE, 30)
	check(ok, "aggro -> SCUTTLE")
	await frames(45)
	var d: float = pod.global_position.distance_to(p.global_position)
	print("distance after backing off: ", d)
	check(d > 60.0, "backs off to mid-range")

	# 3. Windup then spit hits an unshielded Neo.
	gs.heal_full()
	var hp: int = gs.health
	await place(Vector2(330, 300), Vector2.UP, Vector2(220, 300))
	ok = await wait_for(func(): return pod.state == pod.State.WINDUP, 240)
	check(ok, "enters WINDUP")
	await wait_for(func(): return pod.body_sprite.frame == 1 and not pod.body_sprite.is_playing(), 30)
	check(pod.body_sprite.animation.begins_with("spit") and pod.body_sprite.frame == 1, "holds puffed-cheek frame (parry cue)")
	await shot("pod_windup")
	ok = await wait_for(func(): return not peas().is_empty(), 60)
	check(ok, "pea spawned")
	if ok:
		var dirv: Vector2 = peas()[0].direction
		check(dirv == Vector2.RIGHT, "pea flies straight right (got %s)" % dirv)
	await frames(8)
	await shot("pod_pea_flying")
	ok = await wait_for(func(): return gs.health < hp, 120)
	check(ok, "pea damages Neo (half heart)")
	check(hp - gs.health == 1, "damage is 1 half-heart")
	await frames(70)  # i-frames end

	# 3b. Off-axis: it lines up with Neo before spitting, and shots stay straight.
	await place(Vector2(330, 250), Vector2.LEFT, Vector2(220, 320))
	pod._spit_timer = 0.0
	ok = await wait_for(func(): return pod.state == pod.State.WINDUP, 240)
	check(ok, "off-axis: eventually winds up")
	var off_y: float = absf(pod.global_position.y - p.global_position.y)
	var off_x: float = absf(pod.global_position.x - p.global_position.x)
	print("line-up offset x=%.1f y=%.1f" % [off_x, off_y])
	check(minf(off_x, off_y) <= 6.0, "lined up on Neo's row/column before spitting")
	ok = await wait_for(func(): return not peas().is_empty(), 60)
	if ok:
		var d2: Vector2 = peas()[0].direction
		check(absf(d2.x) == 1.0 or absf(d2.y) == 1.0, "off-axis pea still straight (got %s)" % d2)
	await frames(90)
	clear_peas()
	await frames(70)

	# 4. Holding the shield blocks.
	gs.heal_full()
	hp = gs.health
	await place(Vector2(330, 300), Vector2.LEFT, Vector2(220, 300))
	pod._spit_timer = 0.0
	ev(&"shield", true)
	await frames(30)
	print("  shield held t=", Time.get_ticks_msec())
	check(p.state == p.State.SHIELD_HOLD, "Neo holding shield")
	ok = await wait_for(func(): return not peas().is_empty(), 300)
	var pea = peas()[0] if ok else null
	ok = await wait_for(func(): return not is_instance_valid(pea) or pea._done, 150)
	print("block test: hp ", hp, " -> ", gs.health, " state ", p.state, " facing ", p.facing, " pod ", pod.global_position, " neo ", p.global_position)
	check(ok and gs.health == hp, "shield blocks the pea (no damage)")
	ev(&"shield", false)
	await frames(20)

	# 5. Timed parry reflects and stuns.
	await place(Vector2(330, 300), Vector2.LEFT, Vector2(220, 300))
	pod._spit_timer = 0.0
	ok = await wait_for(func(): return not peas().is_empty(), 300)
	check(ok, "second pea spawned")
	pea = peas()[0]
	await wait_for(func(): return not is_instance_valid(pea) or pea.global_position.distance_to(p.global_position) < 30.0, 120)
	ev(&"shield", true)
	await frames(2)
	ok = await wait_for(func(): return is_instance_valid(pea) and pea.is_reflected, 20)
	check(ok, "parry reflects the pea")
	if ok:
		check(pea.speed > 200.0, "reflected pea is faster (1.8x)")
		check(pea.direction == Vector2.LEFT, "reflected pea flies straight back (got %s)" % pea.direction)
		check(pod.state == pod.State.SPIT, "Peapod stays planted while its pea returns")
		await frames(4)
		await shot("pod_reflected")
	ev(&"shield", false)
	ok = await wait_for(func(): return pod.state == pod.State.STUNNED, 120)
	check(ok, "reflected pea stuns the Peapod")
	check(gs.health == hp, "no damage on parry")
	await frames(10)
	await shot("pod_stunned")

	# 6. Stunned Peapods take double sword damage; sword kills it.
	var before: int = pod.health
	p.global_position = pod.global_position + Vector2(24, 0)
	p.face(Vector2.LEFT)
	await frames(2)
	await tap(&"attack")
	ok = await wait_for(func(): return pod.health < before or not is_instance_valid(pod), 30)
	check(ok, "sword hits Peapod")
	if is_instance_valid(pod):
		print("health ", before, " -> ", pod.health)
		check(before - pod.health == 2, "double damage while stunned")
	var defeated := [false]
	if is_instance_valid(pod):
		pod.defeated.connect(func(): defeated[0] = true)
	for i in 6:
		if not is_instance_valid(pod) or pod.state == pod.State.DEAD:
			break
		await wait_for(func(): return p.state == p.State.IDLE, 60)
		if not is_instance_valid(pod):
			break
		p.global_position = pod.global_position + Vector2(24, 0)
		p.face(Vector2.LEFT)
		await frames(2)
		await tap(&"attack")
		await frames(12)
	check(defeated[0] or not is_instance_valid(pod), "Peapod defeated")
	await frames(12)
	if is_instance_valid(pod):
		check(pod.body_sprite.material is ShaderMaterial, "pixel dissolve shader on death")
		await shot("pod_dissolve_a")
		await frames(10)
		await shot("pod_dissolve_b")
	await frames(40)
	check(not is_instance_valid(pod), "Peapod removed after death")

	print("RESULT passed=%d failed=%d" % [passed, failed])
	quit()
