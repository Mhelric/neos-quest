class_name Portraits
extends RefCounted
## Speaker registry + portrait lookup (data/dialogue/speakers.json).
## Real portrait sheets (64x64, one column per mood) are used when they
## exist; otherwise a crop of the character's sprite stands in.

const SPEAKERS_PATH: String = "res://data/dialogue/speakers.json"
const MOODS_FALLBACK: Array = ["neutral", "happy", "angry", "surprised", "sad", "embarrassed"]

static var _data: Dictionary = {}
static var _cache: Dictionary = {}


static func info(id: String) -> Dictionary:
	return (_load().get("speakers", {}) as Dictionary).get(id, {})


static func display_name(id: String) -> String:
	return String(info(id).get("name", id.capitalize()))


static func is_important(id: String) -> bool:
	return bool(info(id).get("important", false))


static func moods() -> Array:
	return _load().get("moods", MOODS_FALLBACK)


## Maps old/loose mood names onto the six portrait moods.
static func normalize_mood(mood: String) -> String:
	match mood:
		"", "idle", "calm":
			return "neutral"
		"scold", "mad":
			return "angry"
		"glow", "awe", "shock":
			return "surprised"
		"blush", "flustered":
			return "embarrassed"
	return mood if moods().has(mood) else "neutral"


## True when the real portrait sheet isn't drawn yet.
static func is_placeholder(id: String) -> bool:
	var path: String = String(info(id).get("portrait", ""))
	return path == "" or not ResourceLoader.exists(path)


## Portrait texture for a speaker's mood (64x64 or 48x48 strip; null if unknown).
static func get_texture(id: String, mood: String) -> Texture2D:
	mood = normalize_mood(mood)
	var key: String = "%s/%s" % [id, mood]
	if _cache.has(key):
		return _cache[key]
	var spk: Dictionary = info(id)
	if spk.is_empty():
		return null
	var tex: AtlasTexture
	if not is_placeholder(id):
		var sheet: Texture2D = load(String(spk["portrait"]))
		var default_h: int = sheet.get_height() if sheet != null else 64
		var pcell: Array = spk.get("portrait_cell", [default_h, default_h])
		var cw: int = int(pcell[0])
		var ch: int = int(pcell[1])
		tex = AtlasTexture.new()
		tex.atlas = sheet
		var col: int = maxi(0, moods().find(mood))
		tex.region = Rect2(col * cw, 0, cw, ch)
	else:
		var ph: Dictionary = (spk.get("placeholder", {}) as Dictionary).duplicate()
		ph.merge((spk.get("placeholder_moods", {}) as Dictionary).get(mood, {}), true)
		var sheet: Texture2D = load(String(ph.get("sheet", "")))
		if sheet == null:
			return null
		var cell: Array = ph.get("cell", [64, 64])
		var crop: Array = ph.get("crop", [0, 0, cell[0], cell[1]])
		var col2: int = int(ph.get("col", 0))
		tex = AtlasTexture.new()
		tex.atlas = sheet
		tex.region = Rect2(col2 * int(cell[0]) + int(crop[0]), int(crop[1]), int(crop[2]), int(crop[3]))
	_cache[key] = tex
	return tex


static func _load() -> Dictionary:
	if _data.is_empty():
		_data = SpriteSheetLoader.load_json(SPEAKERS_PATH)
	return _data
