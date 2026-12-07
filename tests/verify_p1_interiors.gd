extends SceneTree
## Verifies P1 Dawnhearth Field gaps:
## - Native G cave mouth in OverworldTerrain + DawnhearthCave16 transition & chest
## - All 4 village building interiors + field return spawns

var passed: int = 0
var failed: int = 0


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
	await process_frame
	await frames(2)
	ev(action, false)
	await process_frame
	await frames(2)


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var gs: Node = root.get_node("GameState")
	gs.new_game()

	# 1. Dawnhearth Field: native G cave, cave door, and 5 enterable buildings
	change_scene_to_file("res://scenes/levels/dawnhearth_field.tscn")
	await scene_changed
	await frames(8)
	var field: Node = current_scene
	var terrain: Node = field.get("terrain")
	check(terrain != null and (terrain.get("errors") as PackedStringArray).is_empty(),
		"dawnhearth_field builds terrain with 0 errors")
	var caves: Array = terrain.get("caves")
	check(caves.size() == 1, "terrain detects 1 native G cave mouth (%d)" % caves.size())
	check(terrain.get_node_or_null("CaveMouth") != null, "OverworldTerrain stamps CaveMouth sprite")
	check(field.get_node_or_null("CaveDoor") != null, "field adds CaveDoor DoorTrigger")
	for sp_name: String in ["from_house", "from_cave", "from_herbalist", "from_store", "from_inn", "from_woodcutter"]:
		var sp: Node = field.get_node_or_null(sp_name)
		check(sp != null and sp.is_in_group(&"spawn_point"), "spawn point %s exists" % sp_name)

	for bname: String in ["ArthursHouse", "HerbalistCottage", "GeneralStore", "RisingDawnInn", "WoodcutterCottage"]:
		var door: Node = field.get_node_or_null("%s/FrontDoor" % bname)
		check(door != null and not String(door.get("target_scene")).is_empty(), "%s has enterable FrontDoor" % bname)

	# 2. Walk Neo into CaveDoor -> transitions to DawnhearthCave16
	var p: Node2D = get_first_node_in_group(&"player") as Node2D
	var cave_door: Node2D = field.get_node("CaveDoor") as Node2D
	p.global_position = cave_door.global_position + Vector2(0, 14)
	p.call(&"face", Vector2.UP)
	await frames(4)
	ev(&"move_up", true)
	var entered_cave: bool = false
	for i in 240:
		await physics_frame
		if current_scene != null and current_scene.name == "DawnhearthCave16":
			entered_cave = true
			break
	ev(&"move_up", false)
	await frames(8)
	check(entered_cave, "walking into CaveDoor enters DawnhearthCave16")

	var cave: Node = current_scene
	check(cave.get_node_or_null("from_field") != null, "DawnhearthCave16 has from_field spawn")
	check(cave.get_node_or_null("WallCollision") != null, "DawnhearthCave16 builds WallCollision")
	var chest: Node2D = cave.get_node_or_null("GrottoChest") as Node2D
	check(chest != null, "DawnhearthCave16 has GrottoChest")
	if chest != null:
		p = get_first_node_in_group(&"player") as Node2D
		var sols0: int = gs.sols
		p.global_position = chest.global_position + Vector2(0, 12)
		p.call(&"face", Vector2.UP)
		await frames(6)
		await tap(&"interact")
		await frames(60)
		check(chest.get("is_open") and gs.has_flag(&"dawnhearth_cave_chest") and gs.sols > sols0,
			"GrottoChest opens and pays out Sols (%d -> %d)" % [sols0, gs.sols])

	# Walk back out of ExitDoor -> returns to DawnhearthField
	var exit_door: Node2D = cave.get_node("ExitDoor") as Node2D
	p = get_first_node_in_group(&"player") as Node2D
	p.global_position = exit_door.global_position + Vector2(0, -14)
	p.call(&"face", Vector2.DOWN)
	await frames(4)
	ev(&"move_down", true)
	var back_field: bool = false
	for i in 240:
		await physics_frame
		if current_scene != null and current_scene.name == "DawnhearthField":
			back_field = true
			break
	ev(&"move_down", false)
	await frames(8)
	check(back_field, "walking through cave ExitDoor returns to DawnhearthField")

	# 3. Verify all 4 village interior scenes load cleanly with spawns, collisions, and return doors
	var interiors: Array = [
		["res://scenes/levels/herbalist_cottage_16.tscn", "HerbalistCottage16", &"from_herbalist", "HerbCounter"],
		["res://scenes/levels/general_store_16.tscn", "GeneralStore16", &"from_store", "ShopCounter"],
		["res://scenes/levels/rising_dawn_inn_16.tscn", "RisingDawnInn16", &"from_inn", "InnBar"],
		["res://scenes/levels/woodcutter_cottage_16.tscn", "WoodcutterCottage16", &"from_woodcutter", "WoodStove"],
	]
	for spec: Array in interiors:
		change_scene_to_file(String(spec[0]))
		await scene_changed
		await frames(6)
		var sc: Node = current_scene
		var front_door: Node = sc.get_node_or_null("FrontDoor")
		check(sc != null and sc.name == String(spec[1]), "%s loads" % String(spec[1]))
		check(sc.get_node_or_null("from_field") != null and sc.get_node_or_null("WallCollision") != null,
			"%s has from_field spawn and WallCollision" % String(spec[1]))
		check(sc.get_node_or_null(NodePath(String(spec[3]))) != null,
			"%s places %s prop" % [String(spec[1]), String(spec[3])])
		check(front_door != null and front_door.get("target_spawn") == spec[2],
			"%s FrontDoor returns to %s" % [String(spec[1]), String(spec[2])])

	print("RESULT %d passed, %d failed" % [passed, failed])
	print("DONE")
	quit(0 if failed == 0 else 1)
