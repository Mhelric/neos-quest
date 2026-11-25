extends SceneTree

const OUT: String = "res://tests/shots/"
var passed: int = 0
var failed: int = 0
var gs
var dlg
var st
var hud
var pm
var p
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
		await process_frame


func ev(action: StringName, pressed: bool) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = pressed
	Input.parse_input_event(e)


func tap(action: StringName) -> void:
	ev(action, true)
	await frames(2)
	ev(action, false)
	await frames(2)


func shot(name: String) -> void:
	if not shots_on:
		return
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	img.save_png(OUT + name + ".png")


func wait_for(cond: Callable, max_frames: int) -> bool:
	for i in max_frames:
		if cond.call():
			return true
		await process_frame
	return cond.call()


func companions() -> Array:
	return get_nodes_in_group(&"companion")


func finish_talk() -> void:
	for i in 40:
		if not dlg.is_talking():
			return
		await tap(&"interact")


func put(pos: Vector2, face: Vector2) -> void:
	p.global_position = pos
	p.velocity = Vector2.ZERO
	p.face(face)
	p.get_node("Camera2D").reset_smoothing()
	await frames(3)


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	gs = root.get_node("GameState")
	dlg = root.get_node_or_null("Dialogue")
	st = root.get_node_or_null("Settings")
	hud = root.get_node_or_null("HUD")
	pm = root.get_node_or_null("PauseMenu")
	check(dlg != null and st != null and hud != null and pm != null, "autoloads registered")
	st.hud_style = 0
	st.ari_chatter = true
	st.hud_autofade = true

	change_scene_to_file("res://scenes/levels/dev_sandbox.tscn")
	await scene_changed
	await frames(5)
	current_scene.get_node("DebugLayer").visible = false
	p = current_scene.get_node("Player")
	check(hud.visible, "HUD visible with a player")
	check(hud._hearts.size() == gs.max_health() / 2, "HUD shows one sprite per heart")
	check(companions().is_empty(), "no Ari before the intro")
	check(not gs.has_flag(&"ari_joined"), "ari_joined unset")
	await put(Vector2(352, 230), Vector2.DOWN)
	await shot("hud_dawn_horizon")

	# Defeat both Peapods -> intro starts.
	for n in ["Peapod", "Peapod2"]:
		var pod = current_scene.get_node(n)
		pod.global_position = p.global_position + Vector2(0, 160)
		pod.take_hit(99, p.global_position)
	var ok: bool = await wait_for(func(): return not companions().is_empty(), 5000)
	check(ok, "Ari spawns after the Peapods are defeated")
	check(not p.input_enabled, "Neo is held during the intro")
	ok = await wait_for(func(): return dlg.is_talking(), 5000)
	check(ok, "intro conversation starts")
	check(paused, "world paused while talking")
	var ari = companions()[0] if not companions().is_empty() else null
	await frames(40)
	await shot("ari_intro_bubble")
	check(dlg._active_label().text.begins_with("W-what"), "intro first line (got '%s')" % dlg._active_label().text)
	check(dlg.is_box_open(), "Ari talks in the bottom box")
	var tallest: float = 0.0
	while dlg.is_talking():
		await tap(&"interact")
		await frames(4)
		tallest = maxf(tallest, dlg._box.size.y)
		if dlg._active_label().text.contains("singing"):
			await frames(5)
			await shot("ari_long_line")
	check(tallest <= 270.0, "box keeps its fixed height (got %d)" % tallest)
	await finish_talk()
	await frames(10)
	check(not dlg.is_talking(), "intro finished")
	check(gs.has_flag(&"ari_joined"), "ari_joined set")
	check(p.input_enabled and not paused, "control returned")
	check(current_scene.get_node_or_null("AriIntroEvent") == null, "intro event removed")

	# Follow.
	await put(Vector2(200, 300), Vector2.RIGHT)
	await frames(90)
	var d: float = ari.global_position.distance_to(p.global_position)
	check(d < 40.0, "Ari follows Neo (dist %.1f)" % d)
	check(ari.global_position.x < p.global_position.x, "Ari floats on the side away from Neo's facing")
	await shot("ari_follow")

	# Talk with E (nothing else in front).
	await put(Vector2(560, 380), Vector2.DOWN)
	await frames(60)
	await tap(&"interact")
	ok = await wait_for(func(): return dlg.is_talking(), 20)
	check(ok, "E near Ari starts a talk")
	check(dlg._box_name.text == "Ari", "box name tag says Ari")
	await frames(50)
	print("  yard talk: ", dlg._active_label().text)
	check(dlg._active_label().text.contains("Peapods"), "first yard talk is the Peapod one")
	await shot("ari_talk_yard")
	await finish_talk()
	await frames(30)
	check(not dlg.is_talking(), "closing press does not restart the talk")
	check(p.state != p.State.SLASH, "closing press does not swing the sword")

	# Context: next to the training dummy.
	await put(current_scene.get_node("TrainingDummy").global_position + Vector2(0, 40), Vector2.DOWN)
	await frames(60)
	var ctx: Dictionary = ari.context()
	check((ctx["near"] as Array).has("TrainingDummy"), "context sees the TrainingDummy nearby")
	check(ctx["area"] == "blacksmith_yard", "context area = blacksmith_yard")
	await tap(&"interact")
	await wait_for(func(): return dlg.is_talking(), 20)
	await frames(10)
	check(dlg._active_label().text.contains("dummy"), "dummy-specific line (got '%s')" % dlg._active_label().text)
	await finish_talk()
	await frames(20)

	# Barks.
	ari._bark_left = 0.0
	check(ari.bark(&"parry"), "parry bark plays")
	check(dlg._bark_bubble.visible, "bark bubble visible")
	for t in ["Watch it!", "I was counting how long you stand there. ...I lost count.", "Ooh. Sols."]:
		dlg._hide_bark()
		dlg.bark(ari, t)
		await frames(3)
		check(dlg._bark_bubble.size.y <= 100.0, "bark '%s' stays short (h=%d)" % [t.substr(0, 10), dlg._bark_bubble.size.y])
	await frames(20)
	await shot("ari_bark")
	await create_timer(3.2).timeout
	check(not dlg._bark_bubble.visible, "bark bubble times out")
	st.ari_chatter = false
	check(not ari.bark(&"parry"), "no barks with chatter off")
	st.ari_chatter = true

	# HUD styles + pause menu.
	await put(Vector2(352, 230), Vector2.DOWN)
	check(st.HUD_STYLE_NAMES.size() == 2, "two HUD styles (anvil removed)")
	for i in 2:
		st.hud_style = i
		await frames(10)
		await shot("hud_style_%d" % i)
	st.hud_style = 0
	await tap(&"pause")
	check(pm.is_open and paused, "Esc opens the pause menu and pauses")
	await shot("pause_menu")
	await tap(&"move_down")
	await tap(&"move_right")
	check(st.hud_style == 1, "pause menu changes HUD style")
	await tap(&"move_right")
	check(st.hud_style == 0, "HUD style wraps back to Dawn Horizon")
	await tap(&"pause")
	check(not pm.is_open and not paused, "Esc closes the menu")
	st.hud_style = 0

	# Into the house: Ari comes along.
	root.get_node("SceneTransition").change_scene("res://scenes/levels/arthurs_house.tscn", &"from_yard")
	await root.get_node("SceneTransition").transition_finished
	await frames(30)
	p = current_scene.get_node("Player")
	check(companions().size() == 1, "exactly one Ari in the house")
	ari = companions()[0]
	check(ari.global_position.distance_to(p.global_position) < 60.0, "Ari arrives next to Neo")
	await put(Vector2(176, 160), Vector2.DOWN)
	await frames(40)
	await tap(&"interact")
	await wait_for(func(): return dlg.is_talking(), 20)
	await frames(40)
	print("  house talk: ", dlg._active_label().text)
	check(dlg._active_label().text.contains("live"), "first house talk")
	await shot("ari_talk_house")
	await finish_talk()
	await frames(20)
	var bed = current_scene.get_node("Bed")
	await put(bed.global_position + Vector2(0, 30), Vector2.DOWN)
	await frames(40)
	print("  near: ", ari.context()["near"])
	await tap(&"interact")
	await wait_for(func(): return dlg.is_talking(), 20)
	await frames(10)
	print("  bed talk: ", dlg._active_label().text)
	check(dlg._active_label().text.to_lower().contains("bed"), "bed-specific line")
	await finish_talk()

	print("RESULT %d passed, %d failed" % [passed, failed])
	quit()
