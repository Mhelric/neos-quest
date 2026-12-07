extends SceneTree
## Dawnhearth field (scenes/levels/dawnhearth_field.tscn, 16 px): ground,
## lake, plateaus and carved steps, props on the right ground, walls, the
## garden gate, chests, Peapods, the east gate + Ari's arrival, and the house
## door. Screenshots at 4x in tests/shots/field_*.png, and the whole field
## stitched 1:1 into docs/images/dawnhearth_field_map.png.

const OUT: String = "res://tests/shots/"
## Off while the side slopes (hillside stairs) are redone with the terrain.
const TEST_SIDE_SLOPES: bool = false
var passed: int = 0
var failed: int = 0
var gs
var p
var level: Node
var ground: TileMapLayer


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


func release_all() -> void:
	for a: StringName in [&"move_up", &"move_down", &"move_left", &"move_right"]:
		ev(a, false)


func tap(action: StringName) -> void:
	ev(action, true)
	await process_frame
	await frames(2)
	ev(action, false)
	await process_frame
	await frames(2)


func walk(action: StringName, n: int) -> void:
	ev(action, true)
	await frames(n)
	ev(action, false)
	await frames(4)


func shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	if img.get_width() < 1280:
		img.resize(1280, 720, Image.INTERPOLATE_NEAREST)
	img.save_png(OUT + "field_" + name + ".png")


func put(pos: Vector2, face: Vector2 = Vector2.DOWN) -> void:
	release_all()
	p.global_position = pos
	p.velocity = Vector2.ZERO
	p.face(face)
	p._change_state(p.State.IDLE)
	p.get_node("Camera2D").reset_smoothing()
	await frames(10)


func ground_at(pos: Vector2) -> String:
	var td: TileData = ground.get_cell_tile_data(ground.local_to_map(pos))
	return str(td.get_custom_data("ground")) if td != null else ""


func _initialize() -> void:
	run.call_deferred()


## Hillside stairs (StairSlope): parked while the terrain is being redone.
## Flip TEST_SIDE_SLOPES back on once the new slopes land.
func check_side_slopes() -> void:
	await put(Vector2(824, 194), Vector2.LEFT)
	await walk(&"move_left", 100)
	check(p.global_position.x < 790.0 and p.global_position.y > 212.0, "the west hillside steps lead down off the overlook along the slope (%s)" % p.global_position)
	# From the plateau's corner, walking left steps onto the hillside slope.
	await put(Vector2(816, 202), Vector2.LEFT)
	await walk(&"move_left", 70)
	check(p.global_position.x < 795.0, "from the plateau's corner he walks left onto the slope (%s)" % p.global_position)
	# --- Hillside stairs: follow the diagonal, walk behind, hop off ---
	await put(Vector2(432, 658), Vector2.LEFT)
	await walk(&"move_left", 110)
	check(p.global_position.y < 632.0 and p.global_position.x < 392.0, "walking left up the lookout's hillside steps climbs the diagonal (%s)" % p.global_position)
	await shot("slope_lookout")
	await put(Vector2(432, 658), Vector2.LEFT)
	await walk(&"move_left", 30)
	check(p.get("stairs") != null, "Neo is on the steps (%s)" % p.global_position)
	await walk(&"move_down", 30)
	check(p.global_position.y > 672.0 and p.get("stairs") == null, "pushing down on the steps hops Neo off the front (%s)" % p.global_position)
	await put(Vector2(394, 618), Vector2.DOWN)
	await walk(&"move_down", 40)
	# A straight wall just above the plateau's front edge: he stops there
	# without sliding sideways.
	check(p.global_position.y > 630.0 and p.global_position.y < 636.0 and absf(p.global_position.x - 394.0) < 0.5 and p.get("stairs") == null,
		"Neo walks up behind the steps and stops at a straight line, no sliding (%s)" % p.global_position)
	var slope: Node = level.get_node("LookoutSlopeE")
	var shown: int = 0
	for c: Node in slope.get_children():
		if c is Sprite2D and String(c.name).begins_with("Steps") and (c as Sprite2D).visible:
			shown += 1
	check(shown > 0, "the steps' planks draw over him back there")
	await shot("behind_steps")
	await put(Vector2(392, 690), Vector2.UP)
	await walk(&"move_up", 40)
	check(p.global_position.y > 668.0, "the cliff under the steps is solid (y %.0f)" % p.global_position.y)
	# Left / right climbs a slope from anywhere across the steps' height,
	# and walking back brings Neo to exactly where he started (no drift);
	# stepping on low, he's lifted onto the planks and comes back at their
	# bottom edge. On the planks his feet never go below their lip.
	for sname: String in ["LookoutSlopeE", "OverlookSlopeW", "PineRidgeSlopeW"]:
		var sl: Node = level.get_node(sname)
		var inward: float = signf(sl.top.x - sl.bottom.x)
		var climb: StringName = &"move_right" if inward > 0.0 else &"move_left"
		var descend: StringName = &"move_left" if inward > 0.0 else &"move_right"
		var good: int = 0
		var deepest: float = -INF
		for d: float in [-10.0, 0.0, 12.0]:
			var start := Vector2(sl.bottom.x - inward * 14.0, sl.bottom.y + d)
			await put(start, Vector2.RIGHT if inward > 0.0 else Vector2.LEFT)
			ev(climb, true)
			for i in 70:
				await frames(1)
				var px: float = p.global_position.x
				if (px - sl.bottom.x) * inward >= 3.0 and (sl.top.x - px) * inward >= 0.0:
					deepest = maxf(deepest, sl.lane_offset(p.global_position) - sl.lane_bottom(px))
			ev(climb, false)
			await frames(4)
			var up_ok: bool = (p.global_position.x - sl.top.x) * inward > 2.0 and p.get("ground_height") == 1
			var at_top: Vector2 = p.global_position
			await walk(descend, 70)
			var back_y: float = sl.bottom.y + minf(d, StairSlope.FLIGHT_BOTTOM)
			if up_ok and absf(p.global_position.y - back_y) < 0.6 and p.get("ground_height") == 0:
				good += 1
			else:
				print("  lane miss %s d%.0f: top %s back %s h %s" % [sname, d, at_top, p.global_position, p.get("ground_height")])
		check(good == 3, "left/right climbs %s from any height and walks back to the same spot (%d/3)" % [sname, good])
		check(deepest <= 0.3, "on %s his feet stay on the planks (at most %.1f px past their edge)" % [sname, deepest])
		# From the plateau's lowest spot, down the steps and back up: he's
		# back on the plateau exactly as low as he left it.
		var top_start := Vector2(sl.top.x + inward * 14.0, sl.top.y + 12.0)
		await put(top_start, Vector2.LEFT if inward > 0.0 else Vector2.RIGHT)
		await walk(descend, 40)
		var mid_d: float = sl.lane_offset(p.global_position)
		await walk(climb, 55)
		check(mid_d <= StairSlope.FLIGHT_BOTTOM + 0.3 and absf(p.global_position.y - top_start.y) < 0.6 and p.get("ground_height") == 1,
			"%s from the plateau's edge and back ends where he started (%s, mid %.1f)" % [sname, p.global_position, mid_d])
		check(is_equal_approx(sl.lane_bottom(sl.top.x + inward * 3.0), StairSlope.LANE_BOTTOM) and is_equal_approx(sl.lane_bottom((sl.top.x + sl.bottom.x) * 0.5), StairSlope.FLIGHT_BOTTOM),
			"%s keeps the full lane on the plateau, the planks' edge mid-flight" % sname)
		# Up at the foot never pulls him sideways onto the steps.
		await put(Vector2(sl.bottom.x, sl.under_to_y + 8.0), Vector2.UP)
		await walk(&"move_up", 40)
		check(absf(p.global_position.x - sl.bottom.x) < 0.5, "up at the foot of %s doesn't move him sideways (%s)" % [sname, p.global_position])
		# Walking along the ground past the foot doesn't pull him on.
		var west: bool = sl.axis.x < 0.0
		await put(Vector2(sl.bottom.x + (-24.0 if west else 24.0), sl.under_to_y + 6.0), Vector2.RIGHT if west else Vector2.LEFT)
		var act: StringName = &"move_right" if west else &"move_left"
		ev(act, true)
		var caught: bool = false
		for i in 40:
			await frames(1)
			caught = caught or p.get("stairs") != null
		ev(act, false)
		check(not caught, "walking along the ground past the foot of %s stays on the ground" % sname)
	# Hop up mid-flight: lands behind the steps, on the ground.
	await put(Vector2(432, 658), Vector2.LEFT)
	await walk(&"move_left", 30)
	await walk(&"move_up", 20)
	await frames(20)
	check(p.get("stairs") == null and p.global_position.y < 636.0 and p.get("ground_height") == 0,
		"pushing up mid-flight hops Neo off behind the steps (%s)" % p.global_position)
	# At the top end, holding down stops at the steps' edge: no cliff jump,
	# and only left / right walks along the flight.
	await put(Vector2(370, 612), Vector2.DOWN)
	await walk(&"move_down", 40)
	await frames(20)
	check(p.global_position.y < 640.0 and absf(p.global_position.x - 370.0) < 0.5,
		"holding down at the top of the steps doesn't jump or slide him (%s)" % p.global_position)


func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	gs = root.get_node("GameState")
	change_scene_to_file("res://scenes/levels/dawnhearth_field.tscn")
	await scene_changed
	await frames(8)
	level = current_scene
	ground = level.get("ground") as TileMapLayer
	p = get_first_node_in_group(&"player")

	# --- Ground ---
	check(ground.get_used_cells().size() == 68 * 44, "field covers 68x44 tiles")
	check(ground_at(Vector2(28 * 16 + 8, 24 * 16 + 8)) == "water", "Mirror-Dawn Lake is water")
	check(ground_at(Vector2(32 * 16 + 8, 22 * 16 + 8)) == "grass", "the islet is dry land")
	check(ground_at(Vector2(14 * 16 + 8, 13 * 16 + 8)) == "dirt", "Dawnhearth lane is dirt")
	check(level.call(&"terrain_height", Vector2(57 * 16 + 8, 14 * 16 + 8)) == -1, "overlook carved stairs count as stairs height")
	check(level.call(&"terrain_height", Vector2(53 * 16 + 8, 13 * 16 + 8)) == -1, "overlook cliff face blocks height")
	check(level.call(&"terrain_height", Vector2(57 * 16 + 8, 10 * 16 + 8)) == 1, "overlook top is height 1")
	check(ground_at(Vector2(57 * 16 + 8, 10 * 16 + 8)) == "grass", "overlook top is grass")
	var life: Node = level.get_node_or_null("WaterLife")
	var life_n: int = 0
	if life != null:
		for c: Node in life.get_children():
			if c is AnimatedSprite2D:
				life_n += 1
	check(life_n >= 10, "the lake is alive (%d sprites)" % life_n)

	# --- Props ---
	var trees: int = 0
	var crates: int = 0
	var barrels: int = 0
	var vases: int = 0
	var lanterns: int = 0
	var banners: int = 0
	var bad: Array[String] = []
	for c: Node in level.get_children():
		var n: String = String(c.name)
		if n.begins_with("Tree") or n.begins_with("ForestTree"):
			trees += 1
		elif n.begins_with("Crate"):
			crates += 1
		elif n.begins_with("Barrel"):
			barrels += 1
		elif n.begins_with("Vase"):
			vases += 1
		elif n.begins_with("Lantern"):
			lanterns += 1
		elif n.begins_with("BannerPost"):
			banners += 1
		if c is AtlasProp and (n.begins_with("Tree") or n.begins_with("Rock") or n.begins_with("Bush") or n.begins_with("TallGrass")):
			var g: String = ground_at((c as Node2D).global_position + Vector2(0, -2))
			if g == "water" or g == "shore" or level.call(&"terrain_height", (c as Node2D).global_position + Vector2(0, -2)) < 0:
				bad.append("%s@%s on %s" % [n, (c as Node2D).global_position, g])
	check(trees >= 90, "woodland forest and grove trees (%d)" % trees)
	check(bad.is_empty(), "no tree, rock or bush stands in water or on a cliff face %s" % [bad])
	var lamps: int = 0
	for i in 7:
		var lamp: Node = level.get_node_or_null("Lamppost%d" % i)
		if lamp != null and lamp.get_node_or_null("Glow") is PointLight2D:
			lamps += 1
	check(lamps == 7, "7 glowing lampposts (%d)" % lamps)
	check(lanterns == 4 and banners == 2, "village lanterns and banners (%d, %d)" % [lanterns, banners])
	check(level.get_node_or_null("GeneralStore/ChimneySmoke") != null and level.get_node_or_null("RisingDawnInn/ChimneySmoke") != null \
			and level.get_node_or_null("ArthursHouse/ChimneySmoke") != null, "store, inn and Arthur's house have chimney smoke")
	check(level.terrain.bridges.size() == 2, "stream and islet bridges placed (%d)" % level.terrain.bridges.size())
	var seats: int = 0
	for i in 3:
		var bench: Node = level.get_node_or_null("Bench%d" % i)
		if bench != null and bench.get_node_or_null("Seat") != null:
			seats += 1
	check(seats == 3, "3 benches you can sit on (%d)" % seats)
	check(level.get_node_or_null("CrossroadsSign") != null and level.get_node_or_null("GateSign") != null, "signposts placed")
	check(crates >= 3 and barrels >= 3 and vases >= 6, "crates, barrels and vases (%d, %d, %d)" % [crates, barrels, vases])
	var variants: Dictionary = {}
	for pod: Node in get_nodes_in_group(&"enemy"):
		variants[String(pod.get("animations_path")).get_file()] = true
	check(variants.size() == 4, "all 4 Peapod variants in the field (%s)" % [variants.keys()])
	check(level.get_node_or_null("HerbalistCottage") != null and level.get_node_or_null("WoodcutterCottage") != null \
			and level.get_node_or_null("GeneralStore") != null and level.get_node_or_null("RisingDawnInn") != null, "village buildings stand")

	await put(Vector2(162, 210), Vector2.DOWN)
	await frames(20)
	await shot("doorstep")

	# --- Plateau: walls and carved steps ---
	await put(Vector2(856, 260), Vector2.UP)
	await walk(&"move_up", 50)
	check(p.global_position.y > 234.0, "the overlook cliff face blocks Neo (y %.0f)" % p.global_position.y)
	await put(Vector2(920, 268), Vector2.UP)
	await walk(&"move_up", 65)
	check(p.global_position.y < 210.0 and p.get("ground_height") == 1, "he climbs the overlook's carved front steps (y %.0f)" % p.global_position.y)
	await frames(10)
	await shot("overlook")
	await put(Vector2(852, 170), Vector2.LEFT)
	await walk(&"move_left", 40)
	check(p.global_position.x > 828.0, "the overlook's west rim holds above the steps (x %.0f)" % p.global_position.x)
	# (Peapods frozen through the cliff and stairs checks, so no pea knocks
	# Neo off his line.)
	for e: Node in get_nodes_in_group(&"enemy"):
		e.process_mode = Node.PROCESS_MODE_DISABLED
	# A short gap at the cliff edge: Neo stops before the drop, not on it.
	await put(Vector2(856, 196), Vector2.DOWN)
	await walk(&"move_down", 30)
	check(p.global_position.y <= 204.5 and p.global_position.y > 198.0, "Neo stops a few px short of the overlook's front edge (y %.1f)" % p.global_position.y)
	# No invisible post beside the top of the front steps.
	await put(Vector2(860, 196), Vector2.RIGHT)
	await walk(&"move_right", 60)
	check(p.global_position.x > 910.0, "he walks along the edge past the top of the front steps (x %.0f)" % p.global_position.x)
	# On the front steps, the face beside them stops his whole body at the
	# planks: none of his sprite goes over the cliff face.
	await put(Vector2(920, 224), Vector2.LEFT)
	await walk(&"move_left", 30)
	check(p.global_position.x >= 900.0, "on the front steps his body stops at the planks' left edge (x %.1f)" % p.global_position.x)
	await put(Vector2(920, 224), Vector2.RIGHT)
	await walk(&"move_right", 30)
	check(p.global_position.x <= 940.0, "and at their right edge (x %.1f)" % p.global_position.x)
	# Ledge hop: at the edge facing down, [E] hops him down to the ground.
	await put(Vector2(856, 200), Vector2.DOWN)
	await walk(&"move_down", 10)
	var ledge: Node = null
	for c: Node in level.terrain.get_children():
		if String(c.name).begins_with("LedgeEdge") and c.get_node_or_null("Prompt") != null and c.get_node("Prompt").visible:
			ledge = c
			break
	check(ledge != null, "the [E] jump-down prompt shows at the edge")
	ev(&"interact", true)
	await frames(2)
	ev(&"interact", false)
	await frames(40)
	check(p.global_position.y > 236.0 and p.get("ground_height") == 0, "[E] at the cliff edge hops Neo down to the ground (%s)" % p.global_position)
	await put(Vector2(856, 200), Vector2.LEFT)
	await frames(4)
	check(ledge == null or not ledge.get_node("Prompt").visible, "no prompt unless he faces the drop")

	if TEST_SIDE_SLOPES:
		await check_side_slopes()

	for e: Node in get_nodes_in_group(&"enemy"):
		e.process_mode = Node.PROCESS_MODE_INHERIT
	await frames(4)

	# --- Land levels: Peapods only fight Neo on their own level ---
	var lookout_pod: Node2D = null
	for e: Node in get_nodes_in_group(&"enemy"):
		if Rect2(64, 512, 288, 112).has_point((e as Node2D).global_position):
			lookout_pod = e as Node2D
	check(lookout_pod != null and lookout_pod.get("home_height") == 1, "the lookout's Peapod lives up on the plateau")
	if lookout_pod != null:
		lookout_pod.set_physics_process(false)
		await put(Vector2(clampf(lookout_pod.global_position.x, 112.0, 260.0), 648), Vector2.UP)
		await frames(4)
		check(p.get("ground_height") == 0 and not lookout_pod.call(&"_can_see", p),
			"a Peapod up on the plateau ignores Neo on the ground below")
		# A tree or rock can stand between them where the pod wandered to:
		# any clear spot nearby on the plateau will do.
		var seen: bool = false
		for off: Vector2 in [Vector2(-40, -16), Vector2(40, -16), Vector2(-40, 16), Vector2(40, 16), Vector2(0, -30)]:
			var near: Vector2 = lookout_pod.global_position + off
			if level.call(&"terrain_height", near) != 1:
				continue
			await put(near, Vector2.UP)
			await frames(4)
			if p.get("ground_height") == 1 and lookout_pod.call(&"_can_see", p):
				seen = true
				break
		check(seen,
			"...but sees him once he's up on its plateau (pod %s, Neo %s, h %s)" % [lookout_pod.global_position, p.global_position, p.get("ground_height")])
		lookout_pod.set_physics_process(true)

	# --- Neo walks under the clothesline; only the posts are solid ---
	await put(Vector2(500, 574), Vector2.DOWN)
	await walk(&"move_down", 30)
	check(p.global_position.y > 602.0, "Neo walks under the clothesline (y %.0f)" % p.global_position.y)
	await put(Vector2(520, 574), Vector2.DOWN)
	await walk(&"move_down", 24)
	check(p.global_position.y < 596.0, "its posts are solid (y %.0f)" % p.global_position.y)

	# --- Garden gate and Moonstone fence ---
	var gate: Node = level.get_node("GardenGate")
	await put(Vector2(160, 290), Vector2.DOWN)
	await walk(&"move_down", 40)
	check(gate.get("is_open") and p.global_position.y > 328.0, "the garden gate swings open for Neo (y %.0f)" % p.global_position.y)
	await shot("garden")
	await put(Vector2(104, 290), Vector2.DOWN)
	await walk(&"move_down", 40)
	check(p.global_position.y < 322.0, "the Moonstone fence keeps him out elsewhere (y %.0f)" % p.global_position.y)

	# --- Islet footbridge ---
	await put(Vector2(504, 280), Vector2.DOWN)
	await walk(&"move_down", 70)
	check(p.global_position.y > 350.0, "the footbridge leads out to the islet (y %.0f)" % p.global_position.y)
	await shot("islet_bridge")

	# --- Lake blocks ---
	await put(Vector2(440, 290), Vector2.DOWN)
	await walk(&"move_down", 50)
	check(p.global_position.y < 320.0, "Neo can't walk into the lake (y %.0f)" % p.global_position.y)
	await frames(10)
	await shot("lake")

	# --- Chest ---
	# Keep the other Peapods still so they don't interrupt the chest check.
	for pod: Node in get_nodes_in_group(&"enemy"):
		if not pod.is_in_group(&"gate_peapod"):
			pod.process_mode = Node.PROCESS_MODE_DISABLED
	var chest: Node = level.get_node("Chest_field_chest_lookout")
	var sols0: int = gs.sols
	await put(chest.global_position + Vector2(0, 12), Vector2.UP)
	await tap(&"interact")
	await frames(70)
	check(chest.get("is_open") and gs.has_flag(&"field_chest_lookout"), "the lookout chest opens")
	check(gs.sols > sols0, "and pays out Sols (%d -> %d)" % [sols0, gs.sols])
	await shot("lookout")

	# --- Enterable village cottage door ---
	var herb: Node2D = level.get_node("HerbalistCottage/Door")
	var herb_trigger: Node = level.get_node_or_null("HerbalistCottage/FrontDoor")
	check(herb_trigger != null and String(herb_trigger.get("target_scene")).ends_with("herbalist_cottage_16.tscn"),
		"the herbalist cottage has an enterable front door")
	await put(herb.global_position + Vector2(14, 34), Vector2.UP)
	await frames(10)
	await shot("herbalist_door")

	# --- East gate + Ari ---
	await put(Vector2(980, 352), Vector2.RIGHT)
	await walk(&"move_right", 50)
	check(p.global_position.x < 1012.0, "the east gate is shut at first (x %.0f)" % p.global_position.x)
	await shot("gate_closed")
	check(gs.has_flag(&"ari_joined") and get_first_node_in_group(&"companion") != null, "Ari travels with Neo from the start (demo)")
	for pod: Node in get_nodes_in_group(&"gate_peapod"):
		pod.call(&"take_hit", 99, pod.global_position + Vector2(-20, 0))
	await frames(90)
	check(level.call(&"is_gate_open") and gs.has_flag(&"field_gate_open"), "beating the gate Peapods opens the gate")
	check(get_first_node_in_group(&"companion") != null, "and Ari is still along")
	await frames(60)
	await shot("ari_arrives")
	await put(Vector2(980, 352), Vector2.RIGHT)
	await walk(&"move_right", 40)
	check(p.global_position.x > 1020.0, "Neo can walk through the open gate (x %.0f)" % p.global_position.x)

	# --- Whole-field map (stitched 1:1) ---
	await frames(200)  # let Ari's bark bubble fade (UI would show in the render)
	p.visible = false
	var ari: Node = get_first_node_in_group(&"companion")
	if ari != null:
		ari.set(&"visible", false)
	# Hide every UI layer (HUD, dialogue, pause) for the render.
	var hidden: Array[CanvasLayer] = []
	for n: Node in root.find_children("*", "CanvasLayer", true, false):
		var layer: CanvasLayer = n as CanvasLayer
		if layer.visible and layer.layer > 0:
			layer.visible = false
			hidden.append(layer)
	var map := Image.create(1088, 704, false, Image.FORMAT_RGBA8)
	for cy: int in [90, 254, 418, 578, 614]:
		for cx: int in [160, 416, 680, 928]:
			p.global_position = Vector2(cx, cy)
			p.get_node("Camera2D").reset_smoothing()
			await frames(3)
			await RenderingServer.frame_post_draw
			var img: Image = root.get_texture().get_image()
			img.convert(Image.FORMAT_RGBA8)
			var ct: Transform2D = level.get_viewport().canvas_transform
			var sc: Vector2 = ct.get_scale()
			if img.get_width() != 320 or img.get_height() != 180:
				img.resize(320, 180, Image.INTERPOLATE_NEAREST)
			var origin := Vector2(-ct.origin.x / sc.x, -ct.origin.y / sc.y)
			map.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(origin.round()))
	DirAccess.make_dir_recursive_absolute("res://docs/images")
	map.save_png("res://docs/images/dawnhearth_field_map.png")
	var big: Image = map.duplicate()
	big.resize(2176, 1408, Image.INTERPOLATE_NEAREST)
	big.save_png(OUT + "field_map_2x.png")
	p.visible = true
	for layer: CanvasLayer in hidden:
		layer.visible = true

	# --- House door ---
	await put(Vector2(162, 206), Vector2.UP)
	ev(&"move_up", true)
	var entered: bool = false
	for i in 300:
		await physics_frame
		if current_scene != null and current_scene.name == "ArthursHouse16":
			entered = true
			break
	ev(&"move_up", false)
	check(entered, "Arthur's door leads into his house")

	print("RESULT %d passed, %d failed" % [passed, failed])
	print("DONE")
	quit(0 if failed == 0 else 1)
