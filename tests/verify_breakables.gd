extends SceneTree

const OUT: String = "res://tests/shots/"
var passed: int = 0
var failed: int = 0
var p
var gs
var breakable_cls
var pickup_cls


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


func put(pos: Vector2, face: Vector2) -> void:
	p.global_position = pos
	p.velocity = Vector2.ZERO
	p.face(face)
	p._change_state(p.State.IDLE)
	p.get_node("Camera2D").reset_smoothing()
	await frames(20)


func swing(shot_name: String = "") -> void:
	ev(&"attack", true)
	for i in 34:
		await physics_frame
		if i == 2:
			ev(&"attack", false)
		if shot_name != "" and i == 8:
			await shot(shot_name)
	await frames(6)


func breakables(kind: String) -> Array:
	var out: Array = []
	for c in current_scene.get_children():
		if c.get_script() == breakable_cls and String(c.name).begins_with(kind):
			out.append(c)
	return out


func pickups() -> Array:
	var out: Array = []
	for c in current_scene.get_children():
		if c.get_script() == pickup_cls and not c.is_queued_for_deletion():
			out.append(c)
	return out


func clear_pickups() -> void:
	for c in pickups():
		c.queue_free()
	await frames(2)


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	gs = root.get_node("GameState")
	breakable_cls = load("res://scripts/components/breakable.gd")
	pickup_cls = load("res://scripts/components/pickup.gd")
	change_scene_to_file("res://scenes/levels/dev_sandbox.tscn")
	await scene_changed
	await frames(5)
	for n in ["Peapod", "Peapod2", "AriIntroEvent"]:
		current_scene.get_node(n).queue_free()
	current_scene.get_node("DebugLayer").visible = false
	p = current_scene.get_node("Player")
	gs.has_sword = true

	check(breakables("TallGrass").size() == 12, "12 tall grass tufts")
	check(breakables("Pot").size() == 2 and breakables("Crate").size() == 2 and breakables("Bush").size() == 2, "2 pots, 2 crates, 2 bushes")

	# Tall grass is walk-through; pots/crates/bushes block.
	var g = breakables("TallGrass")[0]
	check(g._shape.disabled, "tall grass is walk-through")
	check(not breakables("Pot")[0]._shape.disabled, "pot blocks")

	# Cut a tuft of grass (always breaks in 1 hit).
	await put(g.global_position + Vector2(0, 16), Vector2.UP)
	await shot("brk_grass_before")
	var region0: Rect2 = g.region
	await swing("brk_grass_cut")
	check(g.is_broken, "grass cut in 1 hit")
	check(g.region != region0 and g.region.size.y < region0.size.y, "grass shows stubble")
	check(g.flat_on_floor and g.z_index < 0, "cut stubble lies flat under Neo")
	check(g.hit_surface == null, "cut grass no longer hittable")
	await shot("brk_grass_after")

	# Pot: one hit, stops blocking, shards remain.
	var pot = breakables("Pot")[0]
	await put(pot.global_position + Vector2(0, 16), Vector2.UP)
	await swing("brk_pot")
	check(pot.is_broken and pot._shape.disabled, "pot breaks in 1 hit and stops blocking")
	check(pot.visible and pot.region.size == pot.broken_region.size, "pot shards stay on the floor")

	# Crate: needs 2 hits.
	var crate = breakables("Crate")[0]
	await put(crate.global_position + Vector2(0, 16), Vector2.UP)
	await swing()
	check(not crate.is_broken, "crate survives the first hit")
	await frames(10)
	await swing("brk_crate")
	check(crate.is_broken, "crate breaks on the second hit")

	# Bush (foliage).
	var bush = breakables("Bush")[0]
	await put(bush.global_position + Vector2(0, 16), Vector2.UP)
	await swing("brk_bush")
	check(bush.is_broken, "bush is cut")
	await frames(30)
	await shot("brk_overview")

	# Broken pieces don't re-break or drop twice.
	var n0: int = pickups().size()
	pot.break_apart(Vector2.ZERO)
	await frames(3)
	check(pickups().size() == n0, "breaking twice drops nothing more")
	await clear_pickups()

	# Drop tables: many rolls give a sane mix.
	pickup_cls = load("res://scripts/components/pickup.gd")
	var counts := {"none": 0, "sol": 0, "heart": 0}
	for i in 300:
		var d = pickup_cls.drop_from_table(current_scene, Vector2(-500, -500), &"crate")
		if d == null:
			counts.none += 1
		else:
			counts[String(d.kind)] += 1
			d.queue_free()
	print("  crate rolls ", counts)
	check(counts.none > 40 and counts.sol > 100 and counts.heart > 25, "crate table roll mix")
	check(pickup_cls.drop_from_table(current_scene, Vector2(-500, -500), &"no_such_table") == null, "unknown table drops nothing")
	await frames(2)

	# Sol pickup: pops out, collected by walking over it.
	var spot := Vector2(400, 330)
	await put(spot + Vector2(60, 0), Vector2.DOWN)
	var sol = pickup_cls.spawn(current_scene, spot, &"sol", 5)
	await frames(3)
	var y0: float = sol._sprite.position.y
	await frames(8)
	check(sol._sprite.position.y < y0, "sol pops up in an arc")
	await frames(30)
	await shot("brk_sol")
	var sols0: int = gs.sols
	p.global_position = sol.global_position
	await frames(6)
	check(gs.sols == sols0 + 5, "walking over a sol adds 5 Sols (%d -> %d)" % [sols0, gs.sols])
	check(not is_instance_valid(sol) or sol.is_queued_for_deletion(), "sol disappears once collected")

	# Heart pickup heals.
	gs.health = gs.max_health() - 3
	var hp0: int = gs.health
	var heart = pickup_cls.spawn(current_scene, p.global_position, &"heart", 2)
	await frames(4)
	check(gs.health == hp0, "pickup can't be grabbed mid-pop")
	await frames(26)
	if is_instance_valid(heart):
		p.global_position = heart.global_position
		await frames(6)
	check(gs.health == hp0 + 2, "heart heals 1 heart (%d -> %d)" % [hp0, gs.health])

	# Pickups expire and blink first.
	var lone = pickup_cls.spawn(current_scene, Vector2(120, 380), &"sol", 1)
	await frames(2)
	lone._age = pickup_cls.LIFETIME - 1.2
	var saw_hidden: bool = false
	for i in 180:
		await process_frame
		if not is_instance_valid(lone):
			break
		if not lone.visible:
			saw_hidden = true
	check(saw_hidden, "pickup blinks before vanishing")
	check(not is_instance_valid(lone), "pickup expires")

	# Re-entering the area rebuilds everything unbroken.
	change_scene_to_file("res://scenes/levels/dev_sandbox.tscn")
	await scene_changed
	await frames(5)
	var all_fresh: bool = true
	for c in current_scene.get_children():
		if c.get_script() == breakable_cls and c.is_broken:
			all_fresh = false
	check(all_fresh, "breakables come back on re-entry")
	print("RESULT %d passed, %d failed" % [passed, failed])
	quit()
