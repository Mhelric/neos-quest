extends SceneTree

const OUT: String = "res://tests/shots/"
var passed: int = 0
var failed: int = 0
var dlg
var p
var hud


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
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + name + ".png")


## Finish typing and move to the next line.
func advance() -> void:
	if dlg._typing:
		await tap(&"interact")
	await tap(&"interact")
	await frames(3)


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	dlg = root.get_node("Dialogue")
	hud = root.get_node("HUD")
	change_scene_to_file("res://scenes/levels/dev_sandbox.tscn")
	await scene_changed
	await frames(5)
	current_scene.get_node("DebugLayer").visible = false
	for n in ["Peapod", "Peapod2", "AriIntroEvent"]:
		current_scene.get_node(n).queue_free()
	p = current_scene.get_node("Player")
	p.global_position = Vector2(352, 240)
	p.get_node("Camera2D").reset_smoothing()
	var ari = current_scene.spawn_ari(p)
	ari.mode = ari.Mode.SCRIPTED
	ari.global_position = p.global_position + Vector2(36, -6)
	await frames(10)

	var P = load("res://scripts/components/portraits.gd")
	check(P.is_important("ari") and P.is_important("neo"), "ari + neo are important speakers")
	check(not P.is_important("villager"), "unknown speaker is not important")
	var t1 = P.get_texture("ari", "neutral")
	var t2 = P.get_texture("ari", "angry")
	check(t1 != null and t2 != null and (t1.atlas != t2.atlas or t1.region != t2.region), "Ari portrait changes texture/region per mood")
	check(P.normalize_mood("scold") == "angry" and P.normalize_mood("glow") == "surprised" and P.normalize_mood("idle") == "neutral", "old moods map to the 6 portrait moods")

	var lines = [
		{"text": "W-what are you staring at?!", "mood": "angry"},
		{"speaker": "neo", "text": "...You're glowing.", "mood": "surprised"},
		{"text": "There's something singing under the forest. A Regalia. A woman in my dreams said I have to find all five, and you have a sword so you're coming.", "mood": "embarrassed"},
	]
	var started: Array = []
	dlg.line_started.connect(func(spk, line): started.append(spk))
	dlg.talk(ari, lines, "ari")
	await frames(40)
	check(dlg.is_box_open(), "important speaker -> bottom box")
	check(not dlg._bubble.visible, "no head bubble in box mode")
	check(not hud.visible, "HUD hides while the box is up")
	var view: Vector2 = root.get_visible_rect().size
	check(dlg._box.position.y + dlg._box.size.y <= view.y and dlg._box.position.y > view.y * 0.6, "box sits at the bottom of the screen")
	check(dlg._box_name.text == "Ari", "name tag Ari")
	check(dlg._portrait_frame.get_index() == 1, "Ari (right of Neo) portrait on the right")
	check(dlg._portrait.texture == P.get_texture("ari", "angry"), "angry portrait for angry line")
	await shot("dbox_ari_angry")
	await advance()
	await frames(30)
	check(dlg._box_name.text == "Neo", "Neo's reply shows his name")
	check(dlg._portrait_frame.get_index() == 0, "Neo's portrait on the opposite side")
	check(started.size() >= 2 and started[1] == p, "line_started passes Neo's node for his line")
	await shot("dbox_neo_surprised")
	await advance()
	await frames(80)
	check(dlg._box.size.y <= 270.0, "long line fits in the box (h=%d)" % dlg._box.size.y)
	check((dlg._badge.mood == "embarrassed") if P.is_placeholder("ari") else (dlg._badge.mood == ""), "mood badge matches placeholder vs real portrait mode")
	await shot("dbox_ari_long")
	await advance()
	await frames(5)
	check(not dlg.is_talking() and not dlg._box.visible, "box closes at the end")
	await frames(5)
	check(hud.visible, "HUD comes back")

	# Unimportant speaker: bubble over head.
	var npc := Node2D.new()
	npc.name = "Villager"
	current_scene.add_child(npc)
	npc.global_position = p.global_position + Vector2(-60, 0)
	await frames(20)
	dlg.talk(npc, [{"text": "Nice weather for smithing!"}, {"speaker": "neo", "text": "It is."}], "villager")
	await frames(30)
	check(dlg.is_talking() and not dlg.is_box_open() and dlg._bubble.visible, "random NPC -> head bubble")
	check(dlg._name.text == "Villager", "bubble name for NPC")
	await shot("dbox_npc_bubble")
	await advance()
	await frames(10)
	check(dlg._line_node == p, "Neo's line in bubble mode floats over Neo")
	await advance()
	await frames(5)
	check(not dlg.is_talking(), "NPC talk ends")

	# Barks still bubble.
	await frames(30)
	dlg.bark(ari, "Ooh! Nice parry!")
	await frames(5)
	check(dlg._bark_bubble.visible and not dlg._box.visible, "barks stay as head bubbles")

	# Portrait side flips when Ari is on Neo's left.
	ari.global_position = p.global_position + Vector2(-40, -6)
	ari.mode = ari.Mode.SCRIPTED
	await frames(30)
	dlg.talk(ari, [{"text": "Left side now.", "mood": "happy"}], "ari")
	await frames(10)
	check(dlg._portrait_frame.get_index() == 0, "Ari on the left -> portrait on the left")
	await shot("dbox_ari_left")
	await advance()
	print("RESULT %d passed, %d failed" % [passed, failed])
	quit()
