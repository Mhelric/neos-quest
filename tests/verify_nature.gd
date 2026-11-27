extends SceneTree

const OUT: String = "res://tests/shots/"
var passed: int = 0
var failed: int = 0
var p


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


func count_particles(parent: Node) -> int:
	var n: int = 0
	for c in parent.get_children():
		if c is CPUParticles2D:
			n += 1
	return n


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	change_scene_to_file("res://scenes/levels/dev_sandbox.tscn")
	await scene_changed
	await frames(5)
	for n in ["Peapod", "Peapod2", "AriIntroEvent"]:
		var node = current_scene.get_node_or_null(n)
		if node != null:
			node.queue_free()
	current_scene.get_node("DebugLayer").visible = false
	p = current_scene.get_node("Player")

	# 1. Trees and wildflowers present with wind sway shader + random phases.
	var oak = current_scene.get_node_or_null("OakTree")
	var pine1 = current_scene.get_node_or_null("PineSapling")
	var pine2 = current_scene.get_node_or_null("PineSapling2")
	var wf1 = current_scene.get_node_or_null("Wildflowers1")
	check(oak != null and pine1 != null and pine2 != null and wf1 != null, "oak, pines and wildflowers added to sandbox")
	var s_oak: CanvasItem = oak.get_sprite()
	var s_pine: CanvasItem = pine1.get_sprite()
	var uses_anim: bool = s_oak is AnimatedSprite2D and s_pine is AnimatedSprite2D
	var uses_shader: bool = s_oak.material is ShaderMaterial and s_pine.material is ShaderMaterial
	check(uses_anim or uses_shader, "trees use frame-animated sway or wind_sway shader")
	if uses_anim:
		var a_oak := s_oak as AnimatedSprite2D
		var a_pine := s_pine as AnimatedSprite2D
		check(a_oak.is_playing() and a_pine.is_playing() and a_oak.sprite_frames.get_frame_count(&"sway") >= 4,
			"trees play multi-frame pixel-art wind sway animations")
	else:
		var m_oak := s_oak.material as ShaderMaterial
		var m_pine := s_pine.material as ShaderMaterial
		check(m_oak.get_shader_parameter(&"phase") != m_pine.get_shader_parameter(&"phase"), "trees have distinct random sway phases")
	check(not oak._shape.disabled and wf1._shape.disabled, "oak blocks movement while wildflowers are walk-through")

	# 2. Walking through tall grass bends it away from Neo and spawns rustle particles.
	var grass = null
	for c in current_scene.get_children():
		if String(c.name).begins_with("TallGrass"):
			grass = c
			break
	check(grass != null and grass.bend_on_touch, "tall grass has bend_on_touch enabled")
	p.global_position = grass.global_position + Vector2(-28, -4)
	p.velocity = Vector2.ZERO
	p.get_node("Camera2D").reset_smoothing()
	await frames(10)
	check(absf(grass.get_bend()) < 0.2, "grass starts unbent when Neo is away")
	var p0: int = count_particles(current_scene)
	ev(&"move_right", true)
	var max_bend: float = 0.0
	var saw_rustle: bool = false
	for i in 22:
		await physics_frame
		max_bend = maxf(max_bend, absf(grass.get_bend()))
		if count_particles(current_scene) > p0:
			saw_rustle = true
		if i == 10:
			await shot("nature_grass_bend")
	ev(&"move_right", false)
	check(max_bend > 1.5, "walking through tall grass bends it (%.2f px)" % max_bend)
	check(saw_rustle, "walking through tall grass spawns rustle particles")
	# Move away and verify grass eases back toward 0.
	p.global_position = Vector2(352, 224)
	await frames(35)
	check(absf(grass.get_bend()) < 0.5, "grass eases back upright after Neo leaves")
	await frames(40)
	var awake: int = 0
	for c in current_scene.get_children():
		if c.has_method("get_bend") and c.bend_on_touch and c.is_processing():
			awake += 1
	check(awake == 0, "untouched grass sleeps (no per-frame work), %d awake" % awake)

	# 2b. Walking straight down through a tuft's centre still bends it.
	var g2 = null
	for c in current_scene.get_children():
		if String(c.name).begins_with("TallGrass") and c != grass:
			g2 = c
			break
	p.global_position = g2.global_position + Vector2(0, -30)
	p.get_node("Camera2D").reset_smoothing()
	await frames(6)
	ev(&"move_down", true)
	var max2: float = 0.0
	for i in 24:
		await physics_frame
		max2 = maxf(max2, absf(g2.get_bend()))
	ev(&"move_down", false)
	check(max2 > 1.0, "walking straight down through grass bends it (%.2f px)" % max2)
	p.global_position = Vector2(352, 224)
	await frames(20)

	# 3. Cut grass stops bending.
	grass.break_apart(p.global_position)
	await frames(4)
	check(grass.get_sprite().material == null and not grass.bend_on_touch, "cut grass clears sway/bend shader")

	# 4. Per-ground footsteps: grass vs dirt in sandbox, walking emits subtle footsteps too.
	p.global_position = Vector2(220, 260)
	await frames(3)
	check(p.ground_material() == &"grass", "sandbox meadow reports ground 'grass'")
	var c_grass: Array = p.footstep_colors()
	p.global_position = Vector2(352, 96)
	await frames(3)
	check(p.ground_material() == &"dirt", "sandbox path reports ground 'dirt'")
	var c_dirt: Array = p.footstep_colors()
	check(c_grass != c_dirt, "grass and dirt have distinct footstep colors")

	# Walking emits subtle footsteps without running.
	p.is_running = false
	p._dust_left = 0.0
	var wp0: int = count_particles(current_scene)
	ev(&"move_down", true)
	var saw_walk_dust: bool = false
	for i in 24:
		await physics_frame
		if count_particles(current_scene) > wp0:
			saw_walk_dust = true
	ev(&"move_down", false)
	check(saw_walk_dust, "normal walking spawns subtle footstep particles")
	await shot("nature_yard")

	# 5. Arthur's House interior ground materials: wood floorboards vs stone hearth.
	change_scene_to_file("res://scenes/levels/arthurs_house.tscn")
	await scene_changed
	await frames(6)
	p = current_scene.get_node("Player")
	p.global_position = Vector2(200, 176)
	await frames(3)
	check(p.ground_material() == &"wood", "house floorboards report ground 'wood'")
	var c_wood: Array = p.footstep_colors()
	p.global_position = Vector2(48, 124)
	await frames(3)
	check(p.ground_material() == &"stone", "forge hearth reports ground 'stone'")
	var c_stone: Array = p.footstep_colors()
	check(c_wood != c_stone and c_wood != c_grass, "wood and stone have distinct footstep colors")

	print("RESULT %d passed, %d failed" % [passed, failed])
	quit()
