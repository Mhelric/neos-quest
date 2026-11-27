extends SceneTree
## Checks the code-drawn 16 px water pack, WaterLife and the interior door
## sheets, using scenes/levels/water_preview.tscn.

var fails: int = 0
var passes: int = 0


func check(cond: bool, label: String) -> void:
	if cond:
		passes += 1
		print("PASS ", label)
	else:
		fails += 1
		print("FAIL ", label)


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	# --- Sheet sizes (grids the code relies on) ---
	var sizes: Dictionary = {
		"res://assets/tilesets/water_16px/water_lively_16.png": Vector2i(256, 80),
		"res://assets/tilesets/water_16px/anim_leaf_drift_4f.png": Vector2i(64, 48),
		"res://assets/tilesets/water_16px/anim_lilypad_4f.png": Vector2i(64, 32),
		"res://assets/tilesets/water_16px/anim_ripple_6f.png": Vector2i(96, 16),
		"res://assets/tilesets/water_16px/anim_splash_6f.png": Vector2i(192, 32),
		"res://assets/tilesets/water_16px/anim_swim_wake_4f.png": Vector2i(128, 16),
		"res://assets/tilesets/water_16px/anim_fish_shadow_4f.png": Vector2i(64, 16),
		"res://assets/tilesets/water_16px/anim_reeds_4f.png": Vector2i(64, 24),
		"res://assets/tilesets/water_16px/anim_sparkle_4f.png": Vector2i(32, 8),
		"res://assets/tilesets/interior_16px/door_interior_front_5f.png": Vector2i(160, 96),
		"res://assets/tilesets/interior_16px/door_interior_side_5f.png": Vector2i(320, 128),
	}
	for path: String in sizes:
		var tex: Texture2D = load(path)
		check(tex != null and Vector2i(tex.get_size()) == sizes[path], "%s is %s" % [path.get_file(), sizes[path]])

	change_scene_to_file("res://scenes/levels/water_preview.tscn")
	await scene_changed
	await frames(5)
	var level: Node = current_scene
	var ground: TileMapLayer = level.get_node("Ground")
	var life: Node2D = level.get_node("WaterLife")
	var p: CharacterBody2D = level.get_node("Player")

	# --- Tiles ---
	var src: TileSetAtlasSource = ground.tile_set.get_source(0)
	check(src.get_tile_animation_frames_count(Vector2i(0, 4)) == 4, "open water tile animates over 4 frames")
	check(src.get_tile_animation_frames_count(Vector2i(4, 0)) == 4, "shore tiles animate too")
	var td: TileData = ground.get_cell_tile_data(Vector2i(7, 6))
	check(td != null and str(td.get_custom_data("ground")) == "water", "pond middle is water")
	td = ground.get_cell_tile_data(Vector2i(1, 12))
	check(td != null and str(td.get_custom_data("ground")) == "grass", "meadow is grass")

	# --- Life ---
	check(life.call("is_open_water", Vector2(120, 104)), "is_open_water in the pond")
	check(not life.call("is_open_water", Vector2(232, 200)), "not water on the grass")
	var sprites: int = 0
	for c: Node in life.get_children():
		if c is AnimatedSprite2D:
			sprites += 1
	check(sprites >= 10, "lily pads, leaves, fish and reeds spawned (%d)" % sprites)
	var leaf: Dictionary = (life.get("_leaves") as Array)[0]
	var leaf_node: Node2D = leaf["node"]
	var start: Vector2 = leaf_node.position
	await frames(90)
	check(leaf_node.position.distance_to(start) > 1.0, "leaves drift")
	check(life.call("is_open_water", leaf_node.position), "leaves stay on open water")

	# --- Splash and wake ---
	p.global_position = Vector2(232, 200)
	await frames(5)
	var before: int = level.get_child_count()
	p.global_position = Vector2(120, 104)
	await frames(2)
	var splash: bool = false
	for c: Node in level.get_children():
		if c is AnimatedSprite2D and (c as AnimatedSprite2D).sprite_frames.get_frame_texture(&"default", 0) is AtlasTexture:
			var at: AtlasTexture = (c as AnimatedSprite2D).sprite_frames.get_frame_texture(&"default", 0)
			if at.atlas.resource_path.ends_with("anim_splash_6f.png"):
				splash = true
	check(splash and level.get_child_count() > before, "stepping into water splashes")
	var wake: bool = false
	for c: Node in p.get_children():
		if c is AnimatedSprite2D and (c as AnimatedSprite2D).sprite_frames.get_frame_count(&"default") == 4:
			wake = true
	check(wake, "a wake follows Neo in the water")
	p.global_position = Vector2(232, 200)
	await frames(3)
	wake = false
	for c: Node in p.get_children():
		if c is AnimatedSprite2D and not c.is_queued_for_deletion() and (c as AnimatedSprite2D).sprite_frames.has_animation(&"default") \
				and (c as AnimatedSprite2D).sprite_frames.get_frame_count(&"default") == 4:
			wake = true
	check(not wake, "the wake goes when Neo leaves the water")

	# --- Doors ---
	var doors: int = 0
	for c: Node in level.get_children():
		if c is AnimatedSprite2D and (c as AnimatedSprite2D).sprite_frames.has_animation(&"row1"):
			var sf: SpriteFrames = (c as AnimatedSprite2D).sprite_frames
			if sf.get_frame_count(&"row0") == 5 and sf.get_frame_count(&"row1") == 5:
				doors += 1
	check(doors == 2, "front and side doors with 5 frames each way (%d)" % doors)

	print("RESULT %d passed, %d failed" % [passes, fails])
	quit(fails)
