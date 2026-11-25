class_name DialogueBook
extends RefCounted
## Context-aware lines loaded from a JSON file (see data/dialogue/ari.json).
##
## "talk": conversations for pressing E. Each entry:
##   {"id": "...", "priority": 10, "once": true, "when": {...}, "lines": [{"text": "...", "mood": "scold"}]}
##   Unseen `once` entries win first (highest priority), then the repeatable
##   entries of the highest matching priority are picked at random (never the
##   same one twice in a row). Seen `once` entries are stored as GameState
##   flags `dlg_<book>_<id>`, so they survive saves.
## "barks": {"event_name": [{"text": "...", "mood": "...", "when": {...}}, ...]}
##
## "when" keys (all optional, all must match):
##   area: "arthurs_house" or ["a", "b"]   flags: [...] (all set)
##   not_flags: [...] (none set)          health_max / health_min (half hearts)
##   enemies_near: true/false              near: "Forge" (node name close to Neo)
##   has_sword / has_shield: true/false    sols_min: int    talks_min: int

var book_id: String
var talk_entries: Array = []
var barks: Dictionary = {}
## Times Neo has talked with this book's speaker this session.
var talks: int:
	get:
		return int(_talk_counts.get(book_id, 0))

static var _talk_counts: Dictionary = {}

var _last_id: String = ""
var _last_bark: Dictionary = {}


func _init(path: String, id: String) -> void:
	book_id = id
	var data: Dictionary = SpriteSheetLoader.load_json(path)
	talk_entries = data.get("talk", [])
	barks = data.get("barks", {})


## Lines for the best conversation right now (empty if nothing matches).
func pick_talk(ctx: Dictionary) -> Array:
	var best_once: Dictionary = {}
	var repeat_prio: int = -999999
	var repeatables: Array = []
	for e: Dictionary in talk_entries:
		if e.get("event_only", false) or not matches(e.get("when", {}), ctx):
			continue
		var prio: int = int(e.get("priority", 0))
		if e.get("once", false):
			if GameState.has_flag(_seen_flag(e)):
				continue
			if best_once.is_empty() or prio > int(best_once.get("priority", 0)):
				best_once = e
		elif prio > repeat_prio:
			repeat_prio = prio
			repeatables = [e]
		elif prio == repeat_prio:
			repeatables.append(e)
	var chosen: Dictionary = {}
	if not best_once.is_empty() and int(best_once.get("priority", 0)) >= repeat_prio:
		chosen = best_once
	elif not repeatables.is_empty():
		var pool: Array = repeatables.filter(func(e: Dictionary) -> bool: return String(e.get("id", "")) != _last_id)
		if pool.is_empty():
			pool = repeatables
		chosen = pool.pick_random()
	elif not best_once.is_empty():
		chosen = best_once
	if chosen.is_empty():
		return []
	mark_seen(chosen)
	_talk_counts[book_id] = talks + 1
	return chosen.get("lines", [])


## A specific conversation by id (e.g. scripted events like "intro").
func get_talk(id: String) -> Array:
	for e: Dictionary in talk_entries:
		if String(e.get("id", "")) == id:
			mark_seen(e)
			return e.get("lines", [])
	return []


func mark_seen(entry: Dictionary) -> void:
	_last_id = String(entry.get("id", ""))
	if entry.get("once", false):
		GameState.set_flag(_seen_flag(entry))


## A random matching line for an event, or {} if none.
func pick_bark(event: String, ctx: Dictionary) -> Dictionary:
	var pool: Array = (barks.get(event, []) as Array).filter(
		func(b: Dictionary) -> bool: return matches(b.get("when", {}), ctx))
	if pool.size() > 1:
		pool = pool.filter(func(b: Dictionary) -> bool: return b != _last_bark.get(event, {}))
	if pool.is_empty():
		return {}
	var b: Dictionary = pool.pick_random()
	_last_bark[event] = b
	return b


func matches(when: Dictionary, ctx: Dictionary) -> bool:
	if when.has("area"):
		var areas: Variant = when["area"]
		var area: String = String(ctx.get("area", ""))
		if areas is Array:
			if not (areas as Array).has(area):
				return false
		elif String(areas) != area:
			return false
	for f: Variant in when.get("flags", []):
		if not GameState.has_flag(StringName(String(f))):
			return false
	for f: Variant in when.get("not_flags", []):
		if GameState.has_flag(StringName(String(f))):
			return false
	if when.has("health_max") and int(ctx.get("health", 0)) > int(when["health_max"]):
		return false
	if when.has("health_min") and int(ctx.get("health", 0)) < int(when["health_min"]):
		return false
	if when.has("enemies_near") and bool(ctx.get("enemies_near", false)) != bool(when["enemies_near"]):
		return false
	if when.has("near") and not (ctx.get("near", []) as Array).has(String(when["near"])):
		return false
	if when.has("has_sword") and GameState.has_sword != bool(when["has_sword"]):
		return false
	if when.has("has_shield") and GameState.has_shield != bool(when["has_shield"]):
		return false
	if when.has("sols_min") and GameState.sols < int(when["sols_min"]):
		return false
	if when.has("talks_min") and talks < int(when["talks_min"]):
		return false
	return true


func _seen_flag(entry: Dictionary) -> StringName:
	return StringName("dlg_%s_%s" % [book_id, String(entry.get("id", ""))])
