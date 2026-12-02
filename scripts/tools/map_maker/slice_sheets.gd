extends SceneTree
## Cuts the static sprite sheets into their separate sprites for the map maker's catalog.
##
##   godot --headless --path . -s res://scripts/tools/map_maker/slice_sheets.gd
##
## It scans the folders in Catalog.all_dirs(), skips the sheets the catalog handles another way
## (animated strips, character grids, terrain tiles; see Catalog.SKIP), cuts every other sheet
## into the pieces that are not touching (parts GAP px apart, one empty pixel between, still count
## as one piece), and writes
## the pieces that no curated catalog entry already shows to data/map_maker/sprites.json.
## Run it again whenever a sheet is added or redrawn. The coverage test
## (tests/verify_catalog.gd) fails when a sheet has no entry, so you will be told.

const Catalog := preload("res://scripts/tools/map_maker/map_catalog.gd")
const OUT: String = "res://data/map_maker/sprites.json"
## Two opaque pixels this far apart (or closer) belong to the same sprite: one empty pixel between.
const GAP: int = 2
const MIN_PIXELS: int = 5
const MIN_SIDE: int = 3


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	Catalog.skip_sliced = true
	Catalog.entries()
	var sheets: Dictionary = {}
	var cut: int = 0
	var kept: int = 0
	for dir: String in Catalog.all_dirs():
		var files: PackedStringArray = DirAccess.get_files_at(dir)
		files.sort()
		for file: String in files:
			var stem: String = file.get_basename()
			if not file.ends_with(".png") or Catalog.sheet_is_handled(dir + file):
				continue
			var path: String = dir + file
			var tex: Texture2D = load(path) as Texture2D
			var img: Image = tex.get_image() if tex != null else null
			if img == null or img.is_empty():
				push_warning("slice_sheets: can't read " + path)
				continue
			var covered: Array = Catalog.covered_regions(path)
			var extra: Array = []
			var boxes: Array[Rect2i] = slice(img)
			cut += boxes.size()
			for b: Rect2i in boxes:
				var r := Rect2(b)
				var taken: bool = false
				for c: Rect2 in covered:
					taken = taken or _overlap(r, c) > 0.5
				if not taken:
					extra.append({"x": b.position.x, "y": b.position.y, "w": b.size.x, "h": b.size.y})
			print("%-44s %3d pieces, %3d not in the catalog yet" % [file, boxes.size(), extra.size()])
			if not extra.is_empty():
				kept += extra.size()
				var group: String = Catalog.LEGACY_GROUP if dir in Catalog.LEGACY_DIRS \
						else "Sheet: " + stem.replace("_", " ").capitalize()
				sheets[path] = {"group": group, "size": [img.get_width(), img.get_height()], "sprites": extra}
	var data: Dictionary = {"version": 1, "generated_by": "scripts/tools/map_maker/slice_sheets.gd",
			"note": "Sprites no curated entry shows. Regenerate with slice_sheets.gd.", "sheets": sheets}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://data/map_maker"))
	var file := FileAccess.open(OUT, FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "\t", false) + "\n")
	file.close()
	print("wrote %s: %d pieces found, %d added" % [OUT, cut, kept])
	quit()


## The separate sprites of an image: connected opaque pixels (GAP px apart still join), nested
## or overlapping boxes merged, specks dropped, in reading order.
static func slice(img: Image) -> Array[Rect2i]:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var solid := PackedByteArray()
	solid.resize(w * h)
	for y: int in h:
		for x: int in w:
			solid[y * w + x] = 1 if img.get_pixel(x, y).a > 0.0 else 0
	var label := PackedInt32Array()
	label.resize(w * h)
	label.fill(-1)
	var boxes: Array[Rect2i] = []
	var counts: Array[int] = []
	for y: int in h:
		for x: int in w:
			if solid[y * w + x] == 0 or label[y * w + x] != -1:
				continue
			var id: int = boxes.size()
			var stack: Array[int] = [y * w + x]
			label[y * w + x] = id
			var lo := Vector2i(x, y)
			var hi := Vector2i(x, y)
			var count: int = 0
			while not stack.is_empty():
				var p: int = stack.pop_back()
				var px: int = p % w
				var py: int = p / w
				count += 1
				lo = Vector2i(mini(lo.x, px), mini(lo.y, py))
				hi = Vector2i(maxi(hi.x, px), maxi(hi.y, py))
				for dy: int in range(-GAP, GAP + 1):
					var ny: int = py + dy
					if ny < 0 or ny >= h:
						continue
					for dx: int in range(-GAP, GAP + 1):
						var nx: int = px + dx
						if nx < 0 or nx >= w:
							continue
						var q: int = ny * w + nx
						if solid[q] == 1 and label[q] == -1:
							label[q] = id
							stack.append(q)
			boxes.append(Rect2i(lo, hi - lo + Vector2i.ONE))
			counts.append(count)
	var merged: bool = true
	while merged:
		merged = false
		for i: int in boxes.size():
			for j: int in range(i + 1, boxes.size()):
				if boxes[i].intersects(boxes[j]):
					boxes[i] = boxes[i].merge(boxes[j])
					counts[i] += counts[j]
					boxes.remove_at(j)
					counts.remove_at(j)
					merged = true
					break
			if merged:
				break
	var out: Array[Rect2i] = []
	for i: int in boxes.size():
		if counts[i] >= MIN_PIXELS and boxes[i].size.x >= MIN_SIDE and boxes[i].size.y >= MIN_SIDE:
			out.append(boxes[i])
	out.sort_custom(func(a: Rect2i, b: Rect2i) -> bool:
		return a.position.y < b.position.y if a.position.y != b.position.y else a.position.x < b.position.x)
	return out


static func _overlap(a: Rect2, b: Rect2) -> float:
	var i: Rect2 = a.intersection(b)
	if i.size.x <= 0.0 or i.size.y <= 0.0:
		return 0.0
	return i.get_area() / minf(a.get_area(), b.get_area())
