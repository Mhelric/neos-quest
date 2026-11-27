extends SceneTree
## 16 px UI (320x180): dialogue box with portrait, sign bubble, Ari bark,
## HUD (hearts, Sols, item boxes, area banner), pause menu pages and the
## death Retry panel. Screenshots at 4x in tests/shots/ui16_*.png.

const OUT: String = "res://tests/shots/"
var passed: int = 0
var failed: int = 0
var gs
var dlg
var p
var level: Node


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
	await frames(3)
	ev(action, false)
	await frames(3)


func shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	img.resize(img.get_width() * 4, img.get_height() * 4, Image.INTERPOLATE_NEAREST)
	img.save_png(OUT + "ui16_" + name + ".png")


func finish_talk() -> void:
	for i in 30:
		if not dlg.call(&"is_talking"):
			return
		await tap(&"interact")
		await frames(4)


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	gs = root.get_node("GameState")
	dlg = root.get_node("Dialogue")
	change_scene_to_file("res://scenes/levels/dawnhearth_field.tscn")
	await scene_changed
	await frames(40)
	level = current_scene
	p = get_first_node_in_group(&"player")
	var hud: Node = level.get("pixel_hud")
	check(hud != null and level.get("pixel_pause") != null, "the field adds the pixel HUD and pause menu")
	check(hud.call(&"area_banner_text") == "Dawnhearth Field", "the area name drops in")
	gs.add_sols(37)
	gs.damage(3)
	await frames(60)
	await shot("hud")
	check(get_first_node_in_group(&"companion") != null, "Ari is with Neo from the start")

	# --- Ari talk: bottom box with portrait ---
	var ari: Node = get_first_node_in_group(&"companion")
	dlg.call(&"talk", ari, [
		{"text": "Tap your shield right as a pea hits. It flies back. Very satisfying, trust me on this one!", "mood": "happy"},
		{"speaker": "neo", "text": "Got it.", "mood": "neutral"},
	], "ari")
	await frames(90)
	var box: Control = dlg.get("_box")
	check(dlg.call(&"is_box_open"), "Ari talks in the bottom box")
	check(box.size.y <= 50.0 and box.size.x <= 312.0, "the box fits the 320x180 view (%s)" % [box.size])
	var frame: Control = dlg.get("_portrait_frame")
	check(frame.visible and frame.get_global_rect().end.y <= 180.0, "her portrait stands in the box's corner")
	await shot("talk_ari")
	await tap(&"interact")
	await frames(60)
	await shot("talk_neo")
	await finish_talk()
	check(not dlg.call(&"is_talking"), "the talk closes")

	# --- Sign bubble ---
	var sign_node: Node2D = level.get_node("CrossroadsSign")
	p.global_position = sign_node.global_position + Vector2(0, 14)
	p.call(&"face", Vector2.UP)
	await frames(10)
	sign_node.call(&"interact", p)
	await frames(80)
	var bubble: Control = dlg.get("_bubble")
	check(bubble.visible and bubble.size.x <= 160.0, "signs talk in a small bubble (%s)" % [bubble.size])
	await shot("sign")
	await finish_talk()

	# --- Bark ---
	dlg.call(&"bark", ari, "Hellooo? Neo?")
	await frames(30)
	await shot("bark")

	# --- Pause menu ---
	await frames(200)
	await tap(&"pause")
	var pause: Node = level.get("pixel_pause")
	check(pause.get("is_open") and paused, "Esc opens the pause menu")
	check(Array(pause.call(&"row_texts")).size() == 4, "Resume, Settings, Controls, Quit")
	await shot("pause")
	await tap(&"move_down")
	await tap(&"interact")
	check(int(pause.get("page")) == 1, "Settings page opens")
	var vol: int = root.get_node("Settings").get("volume")
	await tap(&"move_left")
	check(int(root.get_node("Settings").get("volume")) == vol - 1, "left lowers the volume")
	await tap(&"move_right")
	await shot("settings")
	await tap(&"pause")
	await tap(&"move_down")
	await tap(&"move_down")
	await tap(&"interact")
	check(int(pause.get("page")) == 2, "Controls page opens")
	await shot("controls")
	await tap(&"pause")
	await tap(&"pause")
	check(not pause.get("is_open") and not paused, "Esc closes it again")

	# --- Death + Retry ---
	gs.damage(99)
	await create_timer(1.6, true, false, true).timeout
	await frames(10)
	check(hud.call(&"is_death_panel_open") and paused, "falling shows the Retry panel")
	await shot("death")
	await tap(&"interact")
	await frames(90)
	check(not paused and gs.health == gs.max_health(), "Retry heals Neo and restarts the area (paused %s, %d/%d, talking %s, death %s)" % [paused, gs.health, gs.max_health(), dlg.call(&"is_talking"), current_scene.get("pixel_hud").call(&"is_death_panel_open")])
	check(current_scene != null and current_scene.name == "DawnhearthField", "back in the field")

	print("RESULT %d passed, %d failed" % [passed, failed])
	print("DONE")
	quit(0 if failed == 0 else 1)
