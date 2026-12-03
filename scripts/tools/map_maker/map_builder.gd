extends RefCounted
## Turns a map into nodes: the terrain (OverworldTerrain), the stamped tiles
## and the objects. The editor shows objects as still pictures (or looping ones);
## play mode builds the real game nodes, with collision.
##
## Which node an object becomes follows its catalog entry's `kind` (map_catalog.gd):
## prop (AtlasProp), decor and crop (a picture that animates when it has frames, solid when
## the entry has a collision `base`), grass and bush (breakable plants), breakable, chest,
## sign, bench, fence (the auto-connecting v3 fence), garden_gate, woods_gate, building,
## peapod. Anything unknown falls back to a plain walk-through picture.

const MapData := preload("res://scripts/tools/map_maker/map_data.gd")
const Catalog := preload("res://scripts/tools/map_maker/map_catalog.gd")
const PreviewTerrain := preload("res://scripts/tools/map_maker/preview_terrain.gd")
const TILE: int = 16
const CAVE_SHEET: String = "res://assets/tilesets/overworld_16px/cliff_caves_v2_16px.png"
const PEAPOD_SCENE: String = "res://scenes/enemies/peapod_r0.tscn"
const PEA_ROWS: Dictionary = {"classic": 0, "acorn": 1, "blossom": 2, "sunband": 3}
## Draw order of the stamp layers: under Neo, solid (under Neo), over Neo.
const STAMP_Z: Array[int] = [-7, -7, 6]
## The v2 fence sheet's column by which neighbours join: N 1, S 2, W 4, E 8. Only the old
## fence_column() uses it.
const FENCE_COLS: Array[int] = [2, 1, 1, 1, 0, 6, 4, 8, 0, 5, 3, 1, 0, 8, 7, 7]
## The shared door of the buildings: its closed frame is drawn over the doorway.
const DOOR_REGION := Rect2(0, 0, 28, 36)

## id -> SpriteFrames for looping pictures.
static var _frames: Dictionary = {}


## Terrain plus cave mouths. `info` is data.engine_features(). `preview` skips
## collision (the editor's view).
static func terrain(parent: Node, data: RefCounted, info: Dictionary, preview: bool = false) -> OverworldTerrain:
	var t: OverworldTerrain = PreviewTerrain.new() if preview else OverworldTerrain.new()
	t.name = "Terrain"
	parent.add_child(t)
	t.build(data.heights, data.surfaces, info["features"], data.decals)
	for lip: Vector2i in info["caves"]:
		var mouth := Sprite2D.new()
		mouth.name = "CaveMouth"
		mouth.texture = load(CAVE_SHEET) as Texture2D
		mouth.region_enabled = true
		mouth.region_rect = Rect2(0, 0, 48, 32)
		mouth.centered = false
		mouth.position = Vector2((lip + Vector2i(-1, 1)) * TILE)
		mouth.z_index = -8
		t.add_child(mouth, true)
	return t


static func stamps(parent: Node, data: RefCounted, solid: bool) -> void:
	var body: StaticBody2D = null
	if solid:
		body = StaticBody2D.new()
		body.name = "StampBody"
		body.collision_layer = 1
		body.collision_mask = 0
		parent.add_child(body)
	for key: Vector3i in data.stamps:
		var st: Dictionary = data.stamps[key]
		if not ResourceLoader.exists(st["sheet"]):
			continue
		var s := Sprite2D.new()
		s.name = "Stamp"
		s.texture = load(st["sheet"]) as Texture2D
		s.region_enabled = true
		s.region_rect = Rect2((st["atlas"] as Vector2i) * TILE, Vector2(TILE, TILE))
		s.centered = false
		s.position = Vector2(key.x, key.y) * TILE
		s.z_index = STAMP_Z[key.z]
		parent.add_child(s, true)
		if body != null and key.z == 1:
			_shape(body, Rect2(s.position, Vector2(TILE, TILE)))


# --------------------------------------------------------------------- fences

## The tiles holding a piece of the fence `id` (old fence ids count as the same fence).
static func fence_cells(data: RefCounted, id: String) -> Dictionary:
	var want: String = Catalog.migrate_id(id)
	var cells: Dictionary = {}
	for o: Dictionary in data.objects:
		if Catalog.migrate_id(String(o["id"])) == want:
			cells[Vector2i(((o["pos"] as Vector2) / TILE).floor())] = true
	return cells


## Which of the 16 v3 fence pieces tile `c` shows: N 1, S 2, W 4, E 8 for each neighbour.
static func fence_index(cells: Dictionary, c: Vector2i) -> int:
	var idx: int = 0
	if cells.has(c + Vector2i.UP):
		idx |= 1
	if cells.has(c + Vector2i.DOWN):
		idx |= 2
	if cells.has(c + Vector2i.LEFT):
		idx |= 4
	if cells.has(c + Vector2i.RIGHT):
		idx |= 8
	return idx


## Where piece `idx` sits in fence_v3_16px.png.
static func fence_region(idx: int) -> Rect2:
	return Rect2((idx % 4) * TILE, (idx / 4) * TILE, TILE, TILE)


## The old v2 sheet's column (kept for the older tests; the v3 fence uses fence_index).
static func fence_column(cells: Dictionary, c: Vector2i) -> int:
	var mask: int = 0
	var dirs: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
	for i: int in 4:
		if cells.has(c + dirs[i]):
			mask |= 1 << i
	return FENCE_COLS[mask]


# ------------------------------------------------------------------- pictures

## A still picture of one object (its first frame).
static func picture(e: Dictionary, pos: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(e["sheet"]) as Texture2D
	s.region_enabled = true
	s.region_rect = e["region"]
	s.centered = false
	s.offset = -(e["pivot"] as Vector2)
	s.position = pos
	return s


## The looping frames of an entry.
static func sprite_frames(e: Dictionary) -> SpriteFrames:
	var id: String = String(e["id"])
	if not _frames.has(id):
		var sf := SpriteFrames.new()
		sf.remove_animation(&"default")
		sf.add_animation(&"play")
		sf.set_animation_speed(&"play", float(e["fps"]))
		sf.set_animation_loop(&"play", true)
		for tex: Texture2D in Catalog.frame_textures(e):
			sf.add_frame(&"play", tex)
		_frames[id] = sf
	return _frames[id]


## A looping picture; every copy starts on a different frame so a crowd doesn't move in step.
static func animated_picture(e: Dictionary, pos: Vector2) -> AnimatedSprite2D:
	var a := AnimatedSprite2D.new()
	a.sprite_frames = sprite_frames(e)
	a.centered = false
	a.offset = -(e["pivot"] as Vector2)
	a.position = pos
	a.animation = &"play"
	a.frame = absi(hash(pos)) % maxi(int(e["frames"]), 1)
	a.play(&"play")
	return a


## The closed door drawn over a building's doorway.
static func _door_picture(e: Dictionary) -> Sprite2D:
	var spec: Dictionary = e["spec"]
	var s := Sprite2D.new()
	s.name = "Door"
	s.texture = load(Catalog.DOOR_SHEET) as Texture2D
	s.region_enabled = true
	s.region_rect = DOOR_REGION
	s.centered = false
	s.position = Vector2(float(spec["door_sprite_offset"][0]), float(spec["door_sprite_offset"][1])) - (e["pivot"] as Vector2)
	return s


## Editor view: one sprite per object, y-sorted. `animated` makes frame strips loop.
static func pictures(parent: Node, data: RefCounted, animated: bool = false) -> void:
	var fences: Dictionary = {}
	for o: Dictionary in data.objects:
		var e: Dictionary = Catalog.entry(o["id"])
		if e.is_empty():
			continue
		var pos: Vector2 = o["pos"]
		match String(e["kind"]):
			"woods_gate":
				var gate := WoodsGate.new()
				gate.sheet = load(e["sheet"]) as Texture2D
				gate.position = pos
				parent.add_child(gate, true)
			"fence":
				var key: String = String(e["id"])
				if not fences.has(key):
					fences[key] = fence_cells(data, key)
				var s: Sprite2D = picture(e, pos)
				s.region_rect = fence_region(fence_index(fences[key], Vector2i((pos / TILE).floor())))
				parent.add_child(s, true)
			"building":
				var s: Sprite2D = picture(e, pos)
				s.add_child(_door_picture(e))
				parent.add_child(s, true)
			_:
				if animated and int(e["frames"]) > 1:
					parent.add_child(animated_picture(e, pos), true)
				else:
					parent.add_child(picture(e, pos), true)


# ----------------------------------------------------------------------- play

## Play view: the real nodes. `level` must be the running Level.
static func play_objects(level: Node, data: RefCounted) -> void:
	var fences: Dictionary = {}
	for o: Dictionary in data.objects:
		play_object(level, data, o, fences)


## Builds one placed object into `level` and returns its node (or null for `spawn`).
static func play_object(level: Node, data: RefCounted, o: Dictionary, fences: Dictionary = {}) -> Node:
	var e: Dictionary = Catalog.entry(o["id"])
	if e.is_empty():
		return null
	var pos: Vector2 = o["pos"]
	var extra: Dictionary = o.get("extra", {})
	match String(e["kind"]):
		"spawn":
			return null
		"prop":
			var prop: AtlasProp = _prop(level, e, pos)
			if e.has("glow"):
				_glow(prop, e["glow"])
			return prop
		"building":
			return _building(level, e, pos, extra)
		"grass":
			var b: Breakable = Breakable.make(level, "TallGrass", load(e["atlas"]), Rect2(0, 0, 16, 16),
					e["broken"], &"grass", pos, Vector2.ZERO, 1, &"grass")
			b.bend_on_touch = true
			b.anim_fps = float(e["fps"])
			b.anim_sheet = load(e["sheet"])
			return b
		"bush":
			return Breakable.make(level, "Bush", load(e["sheet"]), e["region"], e["broken"], &"foliage",
					pos, Vector2(10, 5), 1, &"bush")
		"breakable":
			var cell: float = (e["region"] as Rect2).size.x
			var brk: Breakable = Breakable.make(level, String(e["label"]), load(e["sheet"]), e["region"],
					Rect2(3 * cell, 0, cell, cell), e["material"], pos, e["base"], 1, e["table"])
			brk.base_offset_y = e["base_y"]
			var middle: Array[Rect2] = [Rect2(cell, 0, cell, cell), Rect2(2 * cell, 0, cell, cell)]
			brk.break_sequence = middle
			return brk
		"chest":
			var chest := OverworldChest.new()
			chest.name = "Chest"
			chest.flag = StringName(String(extra.get("flag", "")) if String(extra.get("flag", "")) != ""
					else "map_chest_%d_%d" % [int(pos.x), int(pos.y)])
			chest.sols = int(extra.get("sols", 20))
			chest.position = pos
			level.add_child(chest, true)
			return chest
		"sign":
			return Signpost.make_sign(level, "Sign", load(e["sheet"]), e["region"], pos,
					_lines(extra.get("lines", "A blank sign.")))
		"bench":
			return _bench(level, e, pos)
		"fence":
			var key: String = String(e["id"])
			if not fences.has(key):
				fences[key] = fence_cells(data, key)
			return _fence(level, e, pos, fences[key])
		"garden_gate":
			var gate := FenceGate.new()
			gate.sheet = load(e["sheet"]) as Texture2D
			gate.position = pos
			level.add_child(gate, true)
			return gate
		"woods_gate":
			var woods := WoodsGate.new()
			woods.sheet = load(e["sheet"]) as Texture2D
			woods.position = pos
			level.add_child(woods, true)
			return woods
		"peapod":
			var pod: Node2D = (load(PEAPOD_SCENE) as PackedScene).instantiate()
			var variant: String = e["variant"]
			pod.set(&"animations_path", "res://data/peapod_r0_%s_animations.json" % variant)
			pod.set(&"pea_row", int(PEA_ROWS[variant]))
			pod.position = pos
			level.add_child(pod, true)
			return pod
		_:
			return _decor(level, e, pos)


## Lines of speech: a list, or one text with a line per bubble.
static func _lines(value: Variant) -> PackedStringArray:
	var out := PackedStringArray()
	if value is String or value is StringName:
		for line: String in String(value).split("\n", false):
			if line.strip_edges() != "":
				out.append(line.strip_edges())
	elif value is Array or value is PackedStringArray:
		for line: Variant in value:
			if String(line).strip_edges() != "":
				out.append(String(line))
	if out.is_empty():
		out.append("...")
	return out


static func _prop(level: Node, e: Dictionary, pos: Vector2) -> AtlasProp:
	var prop := AtlasProp.new()
	prop.name = String(e["id"]).to_pascal_case()
	prop.atlas = load(e["sheet"])
	prop.region = e["region"]
	prop.base_size = e["base"]
	prop.base_offset_y = e["base_y"]
	prop.hit_material = e["material"]
	prop.flat_on_floor = bool(e.get("flat", false))
	prop.fade_when_behind = String(e["id"]).begins_with("tree_")
	prop.position = pos
	level.add_child(prop, true)
	if int(e["frames"]) > 1:
		prop.anim_cols = e["frames"]
		prop.anim_fps = e["fps"]
		prop.anim_sheet = load(e["sheet"])
	if String(e["id"]) == "clothesline":
		for px: float in [-20.0, 20.0]:
			var post := StaticBody2D.new()
			post.name = "Post"
			post.collision_layer = 1
			post.collision_mask = 0
			_shape(post, Rect2(px - 2.0, -3.0, 4, 3))
			prop.add_child(post, true)
			HitSurface.make(post, Rect2(px - 2.0, -24.0, 4, 24), &"wood", prop)
	return prop


## A picture that loops when it has frames, solid when the entry has a collision base.
## Crops, characters, items, effects and every sprite found by name are built this way.
static func _decor(level: Node, e: Dictionary, pos: Vector2) -> Node2D:
	var base: Vector2 = e["base"]
	var solid: bool = base.x > 0.0 and base.y > 0.0
	var node: Node2D = StaticBody2D.new() if solid else Node2D.new()
	node.name = String(e["id"]).to_pascal_case()
	node.position = pos
	if solid:
		(node as StaticBody2D).collision_layer = 1
		(node as StaticBody2D).collision_mask = 0
		_shape(node, Rect2(-base.x / 2.0, -base.y - float(e["base_y"]), base.x, base.y))
	level.add_child(node, true)
	var visual: Node2D = animated_picture(e, Vector2.ZERO) if int(e["frames"]) > 1 else picture(e, Vector2.ZERO)
	node.add_child(visual)
	if solid and e["material"] != &"":
		var r := Rect2(-(e["pivot"] as Vector2).x + 2.0, -(e["pivot"] as Vector2).y + 2.0,
				(e["region"] as Rect2).size.x - 4.0, (e["region"] as Rect2).size.y - 4.0)
		HitSurface.make(node, r, e["material"], visual)
	return node


static func _glow(prop: Node, at: Vector2) -> void:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 256
	tex.height = 256
	var light := PointLight2D.new()
	light.name = "Glow"
	light.texture = tex
	light.color = Color("ffd25a")
	light.energy = 0.16
	light.texture_scale = 0.16
	light.position = at
	prop.add_child(light)


## Buildings are solid along their front wall. Their doors stay shut: the door is a sign that
## shows the entry's "locked_note" text when Neo reads it.
static func _building(level: Node, e: Dictionary, pos: Vector2, extra: Dictionary) -> StaticBody2D:
	var spec: Dictionary = e["spec"]
	var body := StaticBody2D.new()
	body.name = "Building"
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = pos
	level.add_child(body, true)
	var sprite: Sprite2D = picture(e, Vector2.ZERO)
	body.add_child(sprite)
	var wall: Array = spec["wall_rects"][0]
	var pivot: Vector2 = e["pivot"]
	_shape(body, Rect2(float(wall[0]) - pivot.x, -30.0, float(wall[2]), 28.0))
	var door_off := Vector2(float(spec["door_sprite_offset"][0]), float(spec["door_sprite_offset"][1]))
	var note: Variant = extra.get("locked_note", "The door is locked.")
	var door_sign := Signpost.new()
	door_sign.name = "Door"
	door_sign.atlas = load(Catalog.DOOR_SHEET)
	door_sign.region = DOOR_REGION
	door_sign.base_size = Vector2.ZERO
	door_sign.lines = _lines(note)
	door_sign.position = door_off + Vector2(14, 36) - pivot
	body.add_child(door_sign)
	# A building has no hit surface (the sword passes it), so the door gets its own
	# interact zone on layer 8.
	var zone := Area2D.new()
	zone.name = "InteractZone"
	zone.collision_layer = 128
	zone.collision_mask = 0
	zone.monitoring = false
	_shape(zone, Rect2(-10, -30, 20, 30))
	door_sign.add_child(zone)
	return body


static func _bench(level: Node, e: Dictionary, pos: Vector2) -> AtlasProp:
	var bench: AtlasProp = _prop(level, e, pos)
	var view: int = e["view"]
	var facings: Array[Vector2] = [Vector2.DOWN, Vector2.UP, Vector2.RIGHT]
	var offsets: Array[Vector2] = [Vector2(0, -1), Vector2(0, -5), Vector2(4, -4)]
	var seat: Seat = Seat.make(bench, "Seat", Vector2.ZERO, Seat.Kind.CHAIR, offsets[view], facings[view],
			Vector2(30, 20), Vector2(0, -6), "", Vector2(20, 5))
	seat.prompt_rise = 34.0
	if view == 1:
		seat.occupant_z = 0
	elif view == 2:
		var front := Sprite2D.new()
		front.name = "SeatFront"
		front.texture = load(e["sheet"])
		front.region_enabled = true
		front.region_rect = Rect2(64, 22, 32, 10)
		front.centered = false
		front.position = Vector2(-16, -10)
		front.z_index = 2
		front.visible = false
		bench.add_child(front)
		seat.front_overlay = front
	return bench


## One fence piece: its picture and, for collision, the post's footprint plus an arm of
## rail towards every neighbour, so a run is one unbroken wall.
static func _fence(level: Node, e: Dictionary, pos: Vector2, cells: Dictionary) -> Sprite2D:
	var cell := Vector2i((pos / TILE).floor())
	var idx: int = fence_index(cells, cell)
	var s: Sprite2D = picture(e, pos)
	s.name = "Fence"
	s.region_rect = fence_region(idx)
	level.add_child(s, true)
	var body := StaticBody2D.new()
	body.name = "FenceBody"
	body.collision_layer = 1
	body.collision_mask = 0
	body.add_to_group(&"fence")
	level.add_child(body, true)
	var px := Vector2(cell * TILE)
	_shape(body, Rect2(px + Vector2(5, 8), Vector2(6, 7)))                    # the post
	if idx & 4:
		_shape(body, Rect2(px + Vector2(0, 9), Vector2(5, 6)))               # west rails
	if idx & 8:
		_shape(body, Rect2(px + Vector2(11, 9), Vector2(5, 6)))              # east rails
	if idx & 1:
		_shape(body, Rect2(px + Vector2(5, 0), Vector2(6, 8)))               # north link
	if idx & 2:
		_shape(body, Rect2(px + Vector2(5, 15), Vector2(6, 1)))              # south link
	HitSurface.make(body, Rect2(px + Vector2(2, 2), Vector2(12, 13)), &"wood", s)
	return s


static func _shape(body: Node, r: Rect2) -> void:
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = r.size
	shape.shape = box
	shape.position = r.get_center()
	body.add_child(shape)
