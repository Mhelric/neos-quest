extends Level
## Dawnhearth Field (16 px, v2 layout + v3 overworld art): built directly from
## data/maps/dawnhearth_field_v2.gd through OverworldTerrain and MapBuilder,
## with Arthur's enterable front door, chimney smoke, locked-door cottage
## notes, WaterLife, Ambient life, and the east Whispering Woods gate unlocked
## by defeating its two road-guard Peapods.

const MapData := preload("res://scripts/tools/map_maker/map_data.gd")
const Catalog := preload("res://scripts/tools/map_maker/map_catalog.gd")
const Builder := preload("res://scripts/tools/map_maker/map_builder.gd")

const TILE: int = 16
const MAP_PATH: String = "res://data/maps/dawnhearth_field_v2.gd"
const HOUSE_SCENE: String = "res://scenes/levels/arthurs_house_16.tscn"
const CAVE_SCENE: String = "res://scenes/levels/dawnhearth_cave_16.tscn"
const VILLAGE: String = "res://assets/tilesets/village_16px/"
const ARI_ARRIVAL: Vector2 = Vector2(1040, 360)

const BUILDING_META: Dictionary = {
	"building_arthurs_house": {
		"name": "ArthursHouse",
		"key": "arthurs_house",
		"scene": HOUSE_SCENE,
		"return_spawn": &"from_house",
	},
	"building_cottage_steep_gable": {
		"name": "HerbalistCottage",
		"key": "cottage_steep_gable",
		"scene": "res://scenes/levels/herbalist_cottage_16.tscn",
		"return_spawn": &"from_herbalist",
	},
	"building_village_general_store": {
		"name": "GeneralStore",
		"key": "village_general_store",
		"scene": "res://scenes/levels/general_store_16.tscn",
		"return_spawn": &"from_store",
	},
	"building_village_inn": {
		"name": "RisingDawnInn",
		"key": "village_inn",
		"scene": "res://scenes/levels/rising_dawn_inn_16.tscn",
		"return_spawn": &"from_inn",
	},
	"building_cottage_tall_peak": {
		"name": "WoodcutterCottage",
		"key": "cottage_tall_peak",
		"scene": "res://scenes/levels/woodcutter_cottage_16.tscn",
		"return_spawn": &"from_woodcutter",
	},
}
const CHIMNEYS: Dictionary = {
	"arthurs_house": Vector2(114, 9),
	"cottage_steep_gable": Vector2(84, 21),
	"cottage_tall_peak": Vector2(89, 14),
	"village_general_store": Vector2(115, 12),
	"village_inn": Vector2(27, 8),
}
const SIGN_NAMES: Dictionary = {
	"Arthur's Smithy.": "SmithySign",
	"Arthur's garden.": "GardenSign",
	"West: Dawnhearth square.": "CrossroadsSign",
	"East: the Whispering Woods.": "GateSign",
	"Old Timber Trail.": "TimberSign",
	"Islet footbridge.": "IsletSign",
}

var terrain: OverworldTerrain
var ground: TileMapLayer
var _map_data: RefCounted
var _woods_gate: WoodsGate
var _gate_pods_left: int = 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 2611
	_map_data = MapData.load_file(MAP_PATH)
	terrain = Builder.terrain(self, _map_data, _map_data.engine_features())
	ground = terrain.ground
	Builder.stamps(self, _map_data, true)
	_build_bounds()
	_add_water_life()
	if SceneTransition.last_spawn_id == &"":
		# Started straight here (F6): Neo already has his sword and shield.
		GameState.has_sword = true
		GameState.has_shield = true
	# Demo: Ari travels with Neo from the start.
	GameState.set_flag(&"ari_joined")
	super._ready()
	var player: Player = get_tree().get_first_node_in_group(&"player") as Player
	if player != null:
		player.ground_height = maxi(terrain.height_at(player.global_position), 0)
	_build_objects()
	_build_cave_doors()
	_add_ambient()


func terrain_height(pos: Vector2) -> int:
	return terrain.height_at(pos)


func is_gate_open() -> bool:
	return is_instance_valid(_woods_gate) and _woods_gate.is_open


func _set_gate_open(with_fx: bool) -> void:
	if is_instance_valid(_woods_gate):
		_woods_gate.open(with_fx)


func _build_bounds() -> void:
	var r: Rect2 = room_rect
	var body := StaticBody2D.new()
	body.name = "Bounds"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	for wall: Rect2 in [
			Rect2(-16, -16, r.size.x + 32, 36),
			Rect2(-16, r.size.y - 3, r.size.x + 32, 19),
			Rect2(-16, -16, 20, r.size.y + 32),
			Rect2(r.size.x - 4, -16, 20, r.size.y + 32)]:
		Builder._shape(body, wall)


func _add_water_life() -> void:
	var open: int = 0
	for cell: Vector2i in ground.get_used_cells():
		var td: TileData = ground.get_cell_tile_data(cell)
		if td != null and String(td.get_custom_data("ground")) == "water":
			open += 1
	if open < 4:
		return
	var life := WaterLife.new()
	life.name = "WaterLife"
	life.lily_pads = clampi(open / 14, 0, 12)
	life.leaves = clampi(open / 22, 0, 8)
	life.fish = clampi(open / 28, 0, 6)
	life.reed_chance = 0.28
	life.sparkle_every = Vector2(0.3, 1.0)
	life.reed_min_water = 1
	for fall: Dictionary in terrain.falls:
		life.keep_clear.append(fall["clear"])
	life.keep_clear.append_array(terrain.bridges)
	add_child(life)
	life.layer_path = life.get_path_to(ground)


func _build_cave_doors() -> void:
	for i: int in terrain.caves.size():
		var cave: Dictionary = terrain.caves[i]
		var trigger := DoorTrigger.new()
		trigger.name = "CaveDoor" if i == 0 else "CaveDoor%d" % i
		trigger.target_scene = CAVE_SCENE
		trigger.target_spawn = &"from_field"
		trigger.arrive_facing = Vector2.UP
		trigger.position = cave["door_pos"]
		Builder._shape(trigger, Rect2(-7, -6, 14, 12))
		add_child(trigger)
		var spawn := Marker2D.new()
		spawn.name = "from_cave" if i == 0 else "from_cave_%d" % i
		spawn.add_to_group(&"spawn_point")
		spawn.position = cave["spawn_pos"]
		add_child(spawn)


func _build_objects() -> void:
	var fences: Dictionary = {}
	var lamp_idx: int = 0
	var bench_idx: int = 0
	for o: Dictionary in _map_data.objects:
		var id: String = String(o["id"])
		var e: Dictionary = Catalog.entry(id)
		if e.is_empty() or String(e["kind"]) == "spawn":
			continue
		if String(e["kind"]) == "building":
			_build_building(o, e)
			continue
		var node: Node = Builder.play_object(self, _map_data, o, fences)
		if node == null:
			continue
		var extra: Dictionary = o.get("extra", {})
		match String(e["kind"]):
			"chest":
				node.name = "Chest_" + String((node as OverworldChest).flag)
			"garden_gate":
				node.name = "GardenGate"
			"woods_gate":
				_woods_gate = node as WoodsGate
				_woods_gate.name = "EastGate"
				if GameState.has_flag(&"field_gate_open"):
					_set_gate_open(false)
			"peapod":
				var variant: String = String(e["variant"])
				node.name = "Peapod_" + variant.capitalize()
				if bool(extra.get("guard", false)):
					node.add_to_group(&"gate_peapod")
					_gate_pods_left += 1
					(node as Peapod).defeated.connect(_on_gate_pod_defeated)
			"bench":
				node.name = "Bench%d" % bench_idx
				bench_idx += 1
			"sign":
				var lines: PackedStringArray = (node as Signpost).lines
				if not lines.is_empty() and SIGN_NAMES.has(lines[0]):
					node.name = String(SIGN_NAMES[lines[0]])
			"prop":
				if id == "lamppost":
					node.name = "Lamppost%d" % lamp_idx
					lamp_idx += 1


func _build_building(o: Dictionary, e: Dictionary) -> void:
	var id: String = String(o["id"])
	var meta: Dictionary = BUILDING_META.get(id, {})
	var bname: String = String(meta.get("name", String(e["label"]).to_pascal_case()))
	var key: String = String(meta.get("key", id.trim_prefix("building_")))
	var pos: Vector2 = o["pos"]
	var pivot: Vector2 = e["pivot"]
	var body: StaticBody2D
	var scene_path: String = String(meta.get("scene", ""))
	if not scene_path.is_empty():
		var return_spawn: StringName = meta.get("return_spawn", &"from_house")
		body = _build_enterable_house(bname, e, pos, scene_path, return_spawn)
	else:
		body = Builder.play_object(self, _map_data, o) as StaticBody2D
		body.name = bname
	if CHIMNEYS.has(key):
		_chimney_smoke(body, (CHIMNEYS[key] as Vector2) - pivot)


func _build_enterable_house(bname: String, e: Dictionary, pos: Vector2,
		target_scene: String, return_spawn: StringName) -> StaticBody2D:
	var spec: Dictionary = e["spec"]
	var pivot: Vector2 = e["pivot"]
	var foot_y: float = float(spec["foot_y"])
	var body := StaticBody2D.new()
	body.name = bname
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = pos
	add_child(body)
	body.add_child(Builder.picture(e, Vector2.ZERO))
	var wall: Array = spec["wall_rects"][0]
	var wall_rect := Rect2(float(wall[0]), foot_y - 30.0, float(wall[2]), 28.0)
	var door: Array = spec["door_inner_rect"]
	var door_rect := Rect2(float(door[0]), float(door[1]), float(door[2]), float(door[3]))
	var door_off := Vector2(float(spec["door_sprite_offset"][0]), float(spec["door_sprite_offset"][1]))
	for r: Rect2 in [
			Rect2(wall_rect.position.x, wall_rect.position.y, door_rect.position.x - wall_rect.position.x, wall_rect.size.y),
			Rect2(door_rect.end.x, wall_rect.position.y, wall_rect.end.x - door_rect.end.x, wall_rect.size.y),
			Rect2(door_rect.position.x, wall_rect.position.y, door_rect.size.x, 12)]:
		Builder._shape(body, Rect2(r.position - pivot, r.size))
	if spec.has("door_sprite_offset"):
		var swing := BuildingDoor.new()
		swing.name = "Door"
		swing.position = door_off - pivot
		body.add_child(swing)
	var trigger := DoorTrigger.new()
	trigger.name = "FrontDoor"
	trigger.target_scene = target_scene
	trigger.target_spawn = &"from_field" if target_scene != HOUSE_SCENE else &"from_yard"
	trigger.arrive_facing = Vector2.UP
	trigger.position = Vector2(door_rect.get_center().x, foot_y - 7.0) - pivot
	Builder._shape(trigger, Rect2(-8, -5, 16, 10))
	body.add_child(trigger)
	if get_node_or_null(NodePath(String(return_spawn))) == null:
		var spawn := Marker2D.new()
		spawn.name = String(return_spawn)
		spawn.add_to_group(&"spawn_point")
		spawn.position = pos + Vector2(door_rect.get_center().x, foot_y + 18.0) - pivot
		add_child(spawn)
	return body


func _chimney_smoke(building: Node2D, at: Vector2) -> void:
	var sheet: Texture2D = load(VILLAGE + "anim_chimney_smoke_4f.png") as Texture2D
	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	SpriteSheetLoader.add_grid_animation(sf, &"puff", sheet, Vector2i(16, 24), 4, 0, 4.0, true)
	var smoke := AnimatedSprite2D.new()
	smoke.name = "ChimneySmoke"
	smoke.sprite_frames = sf
	smoke.centered = false
	smoke.offset = Vector2(-8, -24)
	smoke.position = at
	smoke.modulate = Color(1, 1, 1, 0.85)
	building.add_child(smoke)
	smoke.play(&"puff")
	smoke.frame = _rng.randi_range(0, 3)


func _add_ambient() -> void:
	var ambient := Ambient.new()
	ambient.name = "Ambient"
	ambient.leaf_every = Vector2(0.9, 2.4)
	ambient.sparkle_every = Vector2(0.35, 1.1)
	var flower_cells: Array[Vector2i] = []
	for cell: Vector2i in _map_data.decals:
		var kind: String = String(_map_data.decals[cell])
		if kind in ["blossom", "daisy", "clover"]:
			flower_cells.append(cell)
	var bf_stride: int = maxi(1, flower_cells.size() / 10)
	for i: int in range(0, flower_cells.size(), bf_stride):
		ambient.butterfly_homes.append(Vector2(flower_cells[i] * TILE) + Vector2(8, 8))
		if ambient.butterfly_homes.size() >= 10:
			break
	for spot: Vector2 in [
			Vector2(140, 212), Vector2(300, 216), Vector2(440, 290),
			Vector2(760, 286), Vector2(910, 148), Vector2(540, 646)]:
		if terrain.height_at(spot) >= 0:
			ambient.bird_spots.append(spot)
	var tree_i: int = 0
	var grass_i: int = 0
	for o: Dictionary in _map_data.objects:
		var id: String = String(o["id"])
		if id.begins_with("tree_"):
			if tree_i % 3 == 0:
				ambient.leaf_sources.append((o["pos"] as Vector2) - Vector2(0, 12))
			tree_i += 1
		elif id == "tall_grass":
			if grass_i % 2 == 0 and ambient.grass_points.size() < 30:
				ambient.grass_points.append(o["pos"])
			grass_i += 1
	for y: int in range(19, 28, 3):
		for x: int in range(23, 38, 3):
			var c := Vector2i(x, y)
			if _map_data.char_at("surfaces", c) == "~" and _map_data.char_at("features", c) == "." \
					and _map_data.char_at("surfaces", c + Vector2i.LEFT) == "~" \
					and _map_data.char_at("surfaces", c + Vector2i.RIGHT) == "~":
				ambient.water_points.append(Vector2(c * TILE) + Vector2(8, 8))
	add_child(ambient)
	_add_sunlit_motes()


## Subtle sunlit floating meadow pollen/motes across the valley (disabled in screenshots unless waited).
func _add_sunlit_motes() -> void:
	var motes := CPUParticles2D.new()
	motes.name = "SunlitMotes"
	motes.z_index = 7
	motes.position = room_rect.get_center()
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = room_rect.size * 0.48
	motes.amount = 28
	motes.lifetime = 5.5
	motes.preprocess = 2.0
	motes.direction = Vector2(0.8, 0.25)
	motes.spread = 35.0
	motes.gravity = Vector2(0.0, -2.0)
	motes.initial_velocity_min = 4.0
	motes.initial_velocity_max = 10.0
	motes.scale_amount_min = 1.0
	motes.scale_amount_max = 1.0
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.94, 0.66, 0.0))
	grad.add_point(0.25, Color(1.0, 0.94, 0.66, 0.55))
	grad.add_point(0.75, Color(1.0, 1.0, 1.0, 0.45))
	grad.set_color(grad.get_point_count() - 1, Color(1.0, 1.0, 1.0, 0.0))
	motes.color_ramp = grad
	add_child(motes)


func _on_gate_pod_defeated() -> void:
	_gate_pods_left -= 1
	if _gate_pods_left > 0 or is_gate_open():
		return
	GameState.set_flag(&"field_gate_open")
	_set_gate_open(true)
	Fx.shake(get_tree(), 1.5, 0.2)
	if not GameState.has_flag(&"ari_joined"):
		_ari_arrives()
		return
	var ari: Node2D = get_tree().get_first_node_in_group(&"companion") as Node2D
	if ari != null:
		Dialogue.bark(ari, "The gate's open! Whispering Woods, here we come.")


## Ari zips in through the opened gate, says hi and starts following Neo.
func _ari_arrives() -> void:
	GameState.set_flag(&"ari_joined")
	var player: Player = get_tree().get_first_node_in_group(&"player") as Player
	if player == null:
		return
	var ari: AriCompanion = spawn_ari(player)
	ari.global_position = ARI_ARRIVAL
	ari.fly_to(player.global_position + Vector2(18, -26), 150.0)
	await ari.arrived
	if is_instance_valid(ari):
		Dialogue.bark(ari, "Whoa! You beat those Peapods? Nice swordwork, kid!")
		ari.start_following()
