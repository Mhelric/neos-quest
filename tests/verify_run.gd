extends SceneTree

const OUT: String = "res://tests/shots/"
var passed: int = 0
var failed: int = 0
var p
var gs
var st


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


## Press and release, waiting for a rendered frame each time so the input
## is flushed even when physics runs several ticks per frame (slow machine).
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


func put(pos: Vector2) -> void:
	p.global_position = pos
	p.velocity = Vector2.ZERO
	p.get_node("Camera2D").reset_smoothing()
	await frames(2)


## Average speed Neo's controller asks for over `n` physics frames. Uses
## velocity, not distance, so a slow rendered frame or a stray collision
## nudge on a busy machine can't make the reading flaky.
func speed_over(_action: StringName, n: int) -> float:
	var total: float = 0.0
	for i in n:
		await physics_frame
		total += p.velocity.length()
	return total / n


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	gs = root.get_node("GameState")
	st = root.get_node("Settings")
	st.run_mode = st.RunMode.TOGGLE
	change_scene_to_file("res://scenes/levels/dev_sandbox.tscn")
	await scene_changed
	await frames(5)
	for n in ["Peapod", "Peapod2", "AriIntroEvent", "TrainingDummy", "TrainingDummy2"]:
		current_scene.get_node(n).queue_free()
	current_scene.get_node("DebugLayer").visible = false
	p = current_scene.get_node("Player")
	check(InputMap.has_action(&"run"), "run action exists")

	# Walk speed.
	await put(Vector2(120, 220))
	ev(&"move_right", true)
	await frames(20)
	var walk: float = await speed_over(&"move_right", 30)
	print("walk speed ", walk)
	check(absf(walk - p.move_speed) < 8.0, "walks at move_speed (%.0f)" % walk)
	check(not p.is_running, "not running by default")

	# Toggle run on while moving.
	await tap(&"run")
	await frames(15)
	var runv: float = await speed_over(&"move_right", 30)
	print("run speed ", runv)
	check(p.is_running, "Shift toggles running on")
	check(absf(runv - p.run_speed) < 10.0, "runs at run_speed (%.0f)" % runv)
	check(String(p.body_sprite.animation).begins_with("run_"), "run animation plays (%s)" % p.body_sprite.animation)
	var dust: int = 0
	for c in current_scene.get_children():
		if c is CPUParticles2D:
			dust += 1
	check(dust > 0, "run kicks up dust (%d puffs alive)" % dust)
	await shot("run_right")
	ev(&"move_right", false)

	# Toggle stays on through stops: only Shift turns it off.
	await frames(10)
	check(p._run_toggled, "toggle survives a short stop")
	await frames(60)
	check(p._run_toggled, "toggle stays on after standing still")
	ev(&"move_right", true)
	await frames(10)
	check(p.is_running, "moving again runs straight away")
	# Attacking pauses the run but keeps the toggle.
	await tap(&"attack")
	await frames(3)
	check(not p.is_running and p._run_toggled, "attacking pauses the run, toggle kept")
	await frames(40)
	check(p.is_running, "runs again after the attack")
	ev(&"move_right", false)
	await frames(10)

	# The toggle carries through a door into the next area.
	change_scene_to_file("res://scenes/levels/dev_sandbox.tscn")
	await scene_changed
	await frames(5)
	for n in ["Peapod", "Peapod2", "AriIntroEvent", "TrainingDummy", "TrainingDummy2"]:
		current_scene.get_node(n).queue_free()
	current_scene.get_node("DebugLayer").visible = false
	p = current_scene.get_node("Player")
	await put(Vector2(120, 300))
	ev(&"move_right", true)
	await frames(10)
	check(p.is_running, "still running after changing area")
	ev(&"move_right", false)
	await frames(5)

	# Shift turns it off (even while standing still).
	await tap(&"run")
	await frames(3)
	check(not p._run_toggled, "Shift turns running off")
	ev(&"move_right", true)
	await frames(10)
	check(not p.is_running, "walks after Shift")
	ev(&"move_right", false)
	await frames(10)

	# Shift before moving still works.
	await put(Vector2(120, 300))
	await tap(&"run")
	await frames(40)
	ev(&"move_right", true)
	await frames(10)
	check(p.is_running, "Shift pressed before moving still runs")
	ev(&"move_right", false)
	await tap(&"run")
	await frames(30)

	# Toggle off with a second press.
	await put(Vector2(120, 220))
	ev(&"move_right", true)
	await tap(&"run")
	await frames(5)
	check(p.is_running, "running again")
	await tap(&"run")
	await frames(3)
	check(not p.is_running, "second Shift press walks again")
	ev(&"move_right", false)
	await frames(30)

	# Hold mode.
	st.run_mode = st.RunMode.HOLD
	await put(Vector2(120, 220))
	ev(&"move_right", true)
	ev(&"run", true)
	await frames(15)
	check(p.is_running, "hold mode: runs while Shift is held")
	ev(&"run", false)
	await frames(3)
	check(not p.is_running, "hold mode: release walks")
	ev(&"move_right", false)
	await frames(30)

	# Roll out of a run is a bit faster.
	ev(&"move_right", true)
	ev(&"run", true)
	await frames(15)
	await tap(&"roll")
	check(p.state == p.State.ROLL and p._roll_boost > 1.0, "roll out of a run gets the bonus")
	ev(&"run", false)
	ev(&"move_right", false)
	await frames(40)

	# Dash: burst + energy.
	gs.has_dash = true
	gs.energy = gs.max_energy
	await put(Vector2(120, 220))
	ev(&"move_right", true)
	ev(&"run", true)
	await frames(4)
	check(p._dash_left > 0.0, "dash burst at run start")
	check(gs.energy < gs.max_energy, "dash costs energy (%.0f)" % gs.energy)
	await frames(6)
	check(p.velocity.length() > p.run_speed + 20.0, "dash is faster than run (%.0f)" % p.velocity.length())
	await frames(20)
	check(p.velocity.length() <= p.run_speed + 1.0, "dash settles to run speed")
	ev(&"run", false)
	ev(&"move_right", false)
	await frames(30)
	gs.energy = 5.0
	ev(&"move_right", true)
	ev(&"run", true)
	await frames(4)
	check(p.is_running and p._dash_left == 0.0, "no energy: plain run, no dash")
	ev(&"run", false)
	ev(&"move_right", false)
	gs.has_dash = false

	# Pause-menu row.
	var pm = root.get_node("PauseMenu")
	check(pm.ROWS.has(&"run_mode"), "pause menu has a Run row")
	st.run_mode = st.RunMode.TOGGLE
	print("RESULT %d passed, %d failed" % [passed, failed])
	quit()
