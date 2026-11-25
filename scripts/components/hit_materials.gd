class_name HitMaterials
extends RefCounted
## Per-material hit reactions (data/hit_materials.json): pixel particles,
## sprite wobble/flash, camera shake, hit-stop, and whether Neo's sword
## bounces back. Used by HitSurface, AtlasProp, chests, dummies...

const PATH: String = "res://data/hit_materials.json"

static var _data: Dictionary = {}
static var _hitstop_until: int = 0


static func config(material: StringName) -> Dictionary:
	if _data.is_empty():
		_data = SpriteSheetLoader.load_json(PATH)
	return _data.get(String(material), {})


static func recoils(material: StringName) -> bool:
	return bool(config(material).get("recoil", false))


## Plays the reaction at `point` (global). `visual` gets the wobble/flash.
## `amount_scale` > 1 makes a bigger burst (e.g. when a prop breaks).
static func play(material: StringName, parent: Node, point: Vector2, source: Vector2, visual: CanvasItem = null, amount_scale: float = 1.0) -> void:
	var cfg: Dictionary = config(material)
	if cfg.is_empty() or parent == null:
		return
	var away: Vector2 = (point - source).normalized()
	if away == Vector2.ZERO:
		away = Vector2.UP
	for b: Dictionary in cfg.get("bursts", []):
		var burst: Dictionary = b.duplicate()
		burst["colors"] = (b.get("colors", []) as Array).map(func(c: String) -> Color: return Color(c))
		for key: String in ["speed", "size", "extents"]:
			if burst.has(key):
				var v: Array = burst[key]
				burst[key] = Vector2(float(v[0]), float(v[1]))
		if not burst.has("direction"):
			burst["direction"] = (away + Vector2.UP * 0.5).normalized()
		burst["z"] = 2
		burst["amount"] = int(round(float(b.get("amount", 6)) * amount_scale))
		Fx.burst(parent, point, burst)
	var mark: Dictionary = cfg.get("impact", {})
	if not mark.is_empty():
		Fx.impact(parent, point, String(mark.get("kind", "star")), Color(String(mark.get("color", "#ffffff"))))
	if visual != null and is_instance_valid(visual):
		if cfg.get("flash", false):
			Fx.flash(visual)
		var wobble: float = float(cfg.get("wobble", 0.0))
		if wobble > 0.0 and visual is Node2D:
			_wobble(visual as Node2D, wobble, signf(away.x) if away.x != 0.0 else 1.0)
		if cfg.get("squash", false) and visual is Node2D:
			_squash(visual as Node2D)
	var shake: float = float(cfg.get("shake", 0.0))
	if shake > 0.0:
		Fx.shake(parent.get_tree(), shake)
	var stop: float = float(cfg.get("hitstop", 0.0))
	if stop > 0.0:
		hitstop(parent.get_tree(), stop)


## Freezes the game for a moment so heavy hits land.
static func hitstop(tree: SceneTree, seconds: float) -> void:
	if tree == null:
		return
	var until: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	if until <= _hitstop_until:
		return
	_hitstop_until = until
	Engine.time_scale = 0.05
	# Static functions can't keep a timer callback alive, so a tiny node
	# watches the real clock and restores the time scale.
	var watcher: Node = tree.root.get_node_or_null(^"HitStopWatcher")
	if watcher == null or watcher.is_queued_for_deletion():
		watcher = HitStopWatcher.new()
		watcher.name = "HitStopWatcher"
		tree.root.add_child(watcher)


class HitStopWatcher extends Node:
	func _init() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _process(_delta: float) -> void:
		if Time.get_ticks_msec() >= HitMaterials._hitstop_until:
			Engine.time_scale = 1.0
			queue_free()


static func _wobble(node: Node2D, px: float, dir: float) -> void:
	var base: Vector2 = node.get_meta(&"wobble_base", node.position)
	node.set_meta(&"wobble_base", base)
	var t: Tween = node.create_tween()
	t.tween_property(node, "position", base + Vector2(px * dir, 0), 0.04)
	t.tween_property(node, "position", base - Vector2(px * dir * 0.6, 0), 0.06)
	t.tween_property(node, "position", base, 0.06)


static func _squash(node: Node2D) -> void:
	var t: Tween = node.create_tween()
	t.tween_property(node, "scale", Vector2(1.04, 0.93), 0.06)
	t.tween_property(node, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
