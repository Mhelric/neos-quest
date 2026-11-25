extends SceneTree

const OUT: String = "res://tests/shots/"
var passed: int = 0
var failed: int = 0
var p
var gs
var recoil_pos: Vector2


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
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + name + ".png")


var _seen: Dictionary = {}


## Particle bursts that appeared since the last call (old ones freeing at
## the same time can't hide new ones).
func particles() -> int:
	for c in current_scene.get_children():
		if c is CPUParticles2D and not _seen.has(c.get_instance_id()):
			_seen[c.get_instance_id()] = true
	return _seen.size()


func put(pos: Vector2, face: Vector2) -> void:
	p.global_position = pos
	p.velocity = Vector2.ZERO
	p.face(face)
	p._change_state(p.State.IDLE)
	p.get_node("Camera2D").reset_smoothing()
	await frames(25)


## Swings once; returns {particles, recoil, states}.
func swing(shot_name: String = "") -> Dictionary:
	var before: int = particles()
	var peak: int = 0
	var recoiled: bool = false
	var hitstop: bool = false
	recoil_pos = Vector2.INF
	ev(&"attack", true)
	for i in 30:
		await physics_frame
		if i == 2:
			ev(&"attack", false)
		peak = maxi(peak, particles() - before)
		if p.state == p.State.RECOIL:
			if not recoiled:
				recoil_pos = p.global_position
			recoiled = true
		if Engine.time_scale < 0.5:
			hitstop = true
		if shot_name != "" and particles() > before and i < 20:
			await shot(shot_name)
			shot_name = ""
	await frames(20)
	return {"particles": peak, "recoil": recoiled, "hitstop": hitstop}


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	gs = root.get_node("GameState")
	change_scene_to_file("res://scenes/levels/arthurs_house.tscn")
	await scene_changed
	await frames(5)
	gs.has_sword = true
	gs.has_shield = true
	p = current_scene.get_node("Player")
	await frames(5)

	var HM = load("res://scripts/components/hit_materials.gd")
	check(HM.recoils(&"stone") and HM.recoils(&"metal") and not HM.recoils(&"wood") and not HM.recoils(&"fabric"), "only stone/metal recoil")

	var cases = [
		["Anvil", "metal", true],
		["Forge", "stone", true],
		["Bed", "fabric", false],
		["BlueprintTable", "wood", false],
		["Bookshelf", "wood", false],
		["QuenchBarrel", "wood", false],
	]
	for c in cases:
		var prop = current_scene.get_node(c[0])
		check(prop.hit_surface != null and prop.hit_surface.material_id == StringName(c[1]), "%s is %s" % [c[0], c[1]])
		var pos: Vector2 = prop.global_position + Vector2(0, 20)
		if c[0] == "Anvil" or c[0] == "QuenchBarrel":
			pos = prop.global_position + Vector2(0, 14)
		await put(pos, Vector2.UP)
		var r: Dictionary = await swing("hit_" + c[0].to_lower())
		print("  ", c[0], " -> ", r)
		check(r.particles > 0, "%s: hit particles" % c[0])
		check(r.recoil == c[2], "%s: recoil=%s" % [c[0], c[2]])
	# Recoil really pushes Neo back and ends.
	var anvil = current_scene.get_node("Anvil")
	await put(anvil.global_position + Vector2(0, 14), Vector2.UP)
	await swing()
	check(p.global_position.y > recoil_pos.y + 2.0, "recoil pushes Neo back (%.1f px)" % (p.global_position.y - recoil_pos.y))
	print("  state ", p.state, " ts ", Engine.time_scale)
	check(p.state == p.State.IDLE, "recoil returns to idle")
	check(Engine.time_scale == 1.0, "hit-stop releases time scale")

	# Walls belong to the building: no hit surfaces on the house itself
	# (furniture keeps its own, as children of each prop).
	var wall_surfaces: int = 0
	for c in current_scene.get_children():
		if c is Area2D and c.has_method("get_hit_material"):
			wall_surfaces += 1
	check(wall_surfaces == 0, "house walls: no hit surfaces (buildings are not hittable)")

	# Rug is walk-over: no hit surface.
	check(current_scene.get_node("Rug").hit_surface == null, "rug has no hit surface")

	# Hitting the chest.
	var chest = current_scene.get_node("EquipmentChest")
	await put(chest.global_position + Vector2(0, 18), Vector2.UP)
	var rc: Dictionary = await swing()
	check(rc.particles > 0, "chest: wood chips")

	# Sandbox: boulder, fence, dummy.
	change_scene_to_file("res://scenes/levels/dev_sandbox.tscn")
	await scene_changed
	await frames(5)
	for n in ["Peapod", "Peapod2", "AriIntroEvent"]:
		current_scene.get_node(n).queue_free()
	current_scene.get_node("DebugLayer").visible = false
	p = current_scene.get_node("Player")
	await put(Vector2(5.5 * 32, 9 * 32 + 16), Vector2.UP)
	var rb: Dictionary = await swing("hit_boulder")
	check(rb.particles >= 2 and rb.recoil, "boulder: chips + sparks + recoil")
	check(rb.hitstop, "boulder: hit-stop")
	await put(Vector2(300, 40), Vector2.UP)
	var fence_before: Array = []
	var rf: Dictionary = await swing("hit_fence")
	check(rf.particles > 0 and not rf.recoil, "fence: splinters, no recoil")
	var dummy = current_scene.get_node("TrainingDummy")
	await put(dummy.global_position + Vector2(0, 18), Vector2.UP)
	var hits0: int = dummy.total_hits
	var rd: Dictionary = await swing("hit_dummy")
	check(dummy.total_hits > hits0 and rd.particles > 0, "dummy: straw + still counts hits")

	# Combo still works on non-recoil targets.
	await put(Vector2(352, 230), Vector2.DOWN)
	ev(&"attack", true)
	await frames(2)
	ev(&"attack", false)
	await frames(6)
	await tap(&"attack")
	await frames(30)
	check(p._combo_step >= 2 or p.state == p.State.SLASH or p.state == p.State.IDLE, "combo unaffected in open air")
	print("RESULT %d passed, %d failed" % [passed, failed])
	quit()
