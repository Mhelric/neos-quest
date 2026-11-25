extends CanvasLayer
## In-game HUD (registered as the `HUD` autoload). Three switchable layouts,
## picked in the pause menu (Settings.hud_style):
##
## - DAWN_HORIZON (default): bottom-left. The energy bar is the horizon, the
##   hearts rise above it in a sunrise arc (a second, wider arc past 6
##   hearts), Sols sit at the end of the horizon. Item slots hang bottom-right
##   like charms on a ribbon and sway when they change.
## - FORGE_ANVIL: one anvil-shaped strip at bottom-centre. Hearts rest on the
##   horn, item slots on the face, energy on the heel, Sols on the base.
##   Throws sparks when it wakes up.
## - ARI_LANTERN: top-right lantern frame holding everything, with a small
##   Ari perched beside it who glows whenever a value changes.
##
## All layouts fade back while things are calm (Settings.hud_autofade) and
## snap back on any change, nearby enemy or damage. Art is drawn at
## ART_SCALE (3) on the 1920x1080 base viewport, so 1 art px = 3 screen px.

const ART_SCALE: float = 3.0
const MARGIN: float = 10.0
const CALM_DELAY: float = 4.0
const FADED_ALPHA: float = 0.4
const ENEMY_ALERT_RANGE: float = 240.0

const HEARTS_SHEET: Texture2D = preload("res://assets/ui/hud_hearts_16x16.png")
const ENERGY_SHEET: Texture2D = preload("res://assets/ui/hud_energy_bar.png")
const SOL_SHEET: Texture2D = preload("res://assets/ui/hud_sol_coin_16x16.png")
const SLOT_SHEET: Texture2D = preload("res://assets/ui/hud_item_slot_32x32.png")
const SWORD_ICON: Texture2D = preload("res://assets/sprites/weapons/sword_starlight_tier1.png")
const SHIELD_SHEET: Texture2D = preload("res://assets/sprites/weapons/shield_winged_star.png")
const ARI_ANIMATIONS: String = "res://data/ari_whisp_animations.json"

const ENERGY_FILL_X: int = 13
const ENERGY_FILL_W: int = 78

var _art: Node2D
var _decor: HudDecor
var _hearts: Array[Sprite2D] = []
var _energy_frame: Sprite2D
var _energy_fill: Sprite2D
var _coin: AnimatedSprite2D
var _sol_label: Label
var _slot_charms: Array[Node2D] = []
var _slot_icons: Array[Sprite2D] = []
var _slot_keys: Array[Label] = []
var _mini_ari: AnimatedSprite2D

var _calm_time: float = 0.0
var _shown_sols: float = 0.0
var _last_health: int = -1
var _pulse_time: float = 0.0
var _swing_time: Array[float] = [0.0, 0.0]
var _art_size: Vector2 = Vector2(640, 360)


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	GameState.health_changed.connect(_on_health_changed)
	GameState.sols_changed.connect(func(_v: int) -> void: _wake())
	GameState.energy_changed.connect(func(_c: float, _m: float) -> void: _update_energy())
	GameState.equipment_changed.connect(_on_equipment_changed)
	Settings.changed.connect(_on_settings_changed)
	get_viewport().size_changed.connect(_relayout)
	_shown_sols = GameState.sols
	_relayout()


func _process(delta: float) -> void:
	var player: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D
	visible = player != null
	if not visible:
		return
	if get_tree().paused:
		_art.modulate.a = 1.0
		_sol_label.modulate.a = 1.0
		return

	# Calm / alert -> fade.
	_calm_time += delta
	if _enemy_near(player) or GameState.health <= 2:
		_calm_time = 0.0
	var target: float = 1.0
	if Settings.hud_autofade and _calm_time > CALM_DELAY:
		target = FADED_ALPHA
	var a: float = move_toward(_art.modulate.a, target, delta * (4.0 if target > _art.modulate.a else 1.2))
	_art.modulate.a = a
	_sol_label.modulate.a = a
	for k: Label in _slot_keys:
		k.modulate.a = a

	# Sols count up/down smoothly.
	if not is_equal_approx(_shown_sols, GameState.sols):
		_shown_sols = move_toward(_shown_sols, GameState.sols, maxf(20.0, absf(GameState.sols - _shown_sols) * 6.0) * delta)
		_sol_label.text = "%03d" % roundi(_shown_sols)

	# Low-health heartbeat on the last filled heart.
	_pulse_time += delta
	for i: int in _hearts.size():
		_hearts[i].scale = Vector2.ONE
	if GameState.health > 0 and GameState.health <= 2:
		var idx: int = (GameState.health + 1) / 2 - 1
		var beat: float = maxf(0.0, sin(_pulse_time * 7.0)) * 0.28
		_hearts[idx].scale = Vector2.ONE * (1.0 + beat)

	# Charm sway.
	for i: int in _slot_charms.size():
		_swing_time[i] = maxf(0.0, _swing_time[i] - delta)
		var amp: float = 0.0
		if Settings.hud_style == Settings.HudStyle.DAWN_HORIZON:
			amp = 0.03 + 0.25 * _swing_time[i]
		_slot_charms[i].rotation = sin(_pulse_time * 2.2 + i * 1.7) * amp

	_decor.tick(delta)


# ------------------------------------------------------------------ building

func _build() -> void:
	_art = Node2D.new()
	_art.name = "Art"
	_art.scale = Vector2.ONE * ART_SCALE
	_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_art)

	_decor = HudDecor.new()
	_art.add_child(_decor)

	_energy_frame = Sprite2D.new()
	_energy_frame.centered = false
	_energy_frame.texture = UiStyle.cell(ENERGY_SHEET, 0, Vector2i(96, 16), 0)
	_art.add_child(_energy_frame)
	_energy_fill = Sprite2D.new()
	_energy_fill.centered = false
	_energy_fill.texture = ENERGY_SHEET
	_energy_fill.region_enabled = true
	_energy_frame.add_child(_energy_fill)

	_coin = AnimatedSprite2D.new()
	_coin.centered = false
	var coin_frames := SpriteFrames.new()
	coin_frames.remove_animation(&"default")
	SpriteSheetLoader.add_grid_animation(coin_frames, &"spin", SOL_SHEET, Vector2i(16, 16), 4, 0, 8.0, true)
	_coin.sprite_frames = coin_frames
	_coin.play(&"spin")
	_art.add_child(_coin)

	_sol_label = UiStyle.label("000", 34, UiStyle.PARCHMENT, UiStyle.INK, 10)
	add_child(_sol_label)

	for i: int in 2:
		var charm := Node2D.new()
		_art.add_child(charm)
		var frame := Sprite2D.new()
		frame.texture = UiStyle.cell(SLOT_SHEET, 1 if i == 0 else 2, Vector2i(32, 32))
		frame.position = Vector2(0, 16)
		charm.add_child(frame)
		var icon := Sprite2D.new()
		icon.position = Vector2(0, 16)
		icon.scale = Vector2.ONE * 0.75
		icon.texture = SWORD_ICON if i == 0 else UiStyle.cell(SHIELD_SHEET, 0, Vector2i(32, 32))
		charm.add_child(icon)
		_slot_charms.append(charm)
		_slot_icons.append(icon)
		var key: Label = UiStyle.label("J" if i == 0 else "K", 22, UiStyle.PARCHMENT, UiStyle.INK, 8)
		add_child(key)
		_slot_keys.append(key)

	_mini_ari = AnimatedSprite2D.new()
	_mini_ari.sprite_frames = SpriteSheetLoader.build_directional(ARI_ANIMATIONS)
	_mini_ari.play(&"idle_down")
	_mini_ari.animation_finished.connect(func() -> void: _mini_ari.play(&"idle_down"))
	_art.add_child(_mini_ari)

	_rebuild_hearts()
	_update_energy()
	_update_slots()


func _rebuild_hearts() -> void:
	var want: int = GameState.hearts
	while _hearts.size() < want:
		var h := Sprite2D.new()
		_art.add_child(h)
		_hearts.append(h)
	while _hearts.size() > want:
		_hearts.pop_back().queue_free()
	_update_hearts()


func _update_hearts() -> void:
	for i: int in _hearts.size():
		var units: int = clampi(GameState.health - i * 2, 0, 2)
		var col: int = 0 if units == 2 else (1 if units == 1 else 2)
		_hearts[i].texture = UiStyle.cell(HEARTS_SHEET, col, Vector2i(16, 16))


func _update_energy() -> void:
	var ratio: float = GameState.energy / GameState.max_energy
	var row: int = 2 if ratio < 0.25 else 1
	var w: float = roundf(ENERGY_FILL_W * ratio)
	_energy_fill.visible = w >= 1.0
	_energy_fill.region_rect = Rect2(ENERGY_FILL_X, row * 16, maxf(w, 1.0), 16)
	_energy_fill.position = Vector2(ENERGY_FILL_X, 0)
	if ratio < 0.999:
		_wake()


func _update_slots() -> void:
	_slot_icons[0].visible = GameState.has_sword
	_slot_icons[1].visible = GameState.has_shield


# ------------------------------------------------------------------ layouts

func _relayout() -> void:
	_art_size = get_viewport().get_visible_rect().size / ART_SCALE
	_mini_ari.visible = Settings.hud_style == Settings.HudStyle.ARI_LANTERN
	match Settings.hud_style:
		Settings.HudStyle.FORGE_ANVIL:
			_layout_anvil()
		Settings.HudStyle.ARI_LANTERN:
			_layout_lantern()
		_:
			_layout_horizon()
	_decor.style = Settings.hud_style
	_decor.queue_redraw()
	_place_labels()


func _layout_horizon() -> void:
	var w: float = _art_size.x
	var h: float = _art_size.y
	var bar := Vector2(MARGIN, h - MARGIN - 16.0)
	_energy_frame.position = bar
	_coin.position = bar + Vector2(100, 0)
	# Sunrise arc(s): centre on the middle of the horizon bar.
	var c := Vector2(bar.x + 48.0, bar.y + 6.0)
	var n: int = _hearts.size()
	var inner: int = mini(n, 6)
	var outer: int = n - inner
	_place_arc(0, inner, c, 44.0, 152.0, 28.0)
	if outer > 0:
		_place_arc(inner, outer, c, 62.0, 140.0, 40.0)
	_decor.sun_center = c
	_decor.sun_radius = 62.0 if outer > 0 else 44.0
	_decor.heart_points = _hearts.map(func(s: Sprite2D) -> Vector2: return s.position)
	# Charms hanging from a slack ribbon, bottom-right.
	var y_ribbon: float = h - MARGIN - 32.0 - 9.0
	var right: float = w - MARGIN - 16.0
	var xs: Array[float] = [right - 40.0, right]
	for i: int in 2:
		_slot_charms[i].position = Vector2(xs[i], y_ribbon + 6.0)
		_slot_charms[i].get_child(0).position = Vector2(0, 16)
		_slot_charms[i].get_child(1).position = Vector2(0, 16)
	_decor.ribbon_from = Vector2(xs[0] - 26.0, y_ribbon - 2.0)
	_decor.ribbon_to = Vector2(xs[1] + 14.0, y_ribbon - 2.0)
	_decor.charm_points = [_slot_charms[0].position, _slot_charms[1].position]


func _place_arc(start: int, count: int, center: Vector2, radius: float, from_deg: float, to_deg: float) -> void:
	for k: int in count:
		var t: float = 0.5 if count == 1 else float(k) / float(count - 1)
		var ang: float = deg_to_rad(lerpf(from_deg, to_deg, t))
		_hearts[start + k].position = (center + Vector2(cos(ang), -sin(ang)) * radius).round()


func _layout_anvil() -> void:
	var cx: float = roundf(_art_size.x / 2.0)
	var h: float = _art_size.y
	var top: float = h - MARGIN - 54.0
	_decor.anvil_center_x = cx
	_decor.anvil_top = top
	_decor.anvil_bottom = h - MARGIN
	# Hearts rest on the horn (left), 5 per row, stacking upward.
	for i: int in _hearts.size():
		var row: int = i / 5
		var col: int = i % 5
		_hearts[i].position = Vector2(cx - 126.0 + col * 17.0, top - 9.0 - row * 16.0)
	# Item slots on the face (middle).
	for i: int in 2:
		_slot_charms[i].position = Vector2(cx - 18.0 + i * 38.0, top - 33.0)
	# Energy on the heel (right).
	_energy_frame.position = Vector2(cx + 46.0, top - 17.0)
	# Sols on the base.
	_coin.position = Vector2(cx - 22.0, top + 36.0)


func _layout_lantern() -> void:
	var w: float = _art_size.x
	var rows: int = ceili(_hearts.size() / 5.0)
	var inner_w: float = 104.0
	var x0: float = w - MARGIN - inner_w - 16.0
	var y0: float = MARGIN + 16.0
	for i: int in _hearts.size():
		_hearts[i].position = Vector2(x0 + 18.0 + (i % 5) * 17.0, y0 + 14.0 + (i / 5) * 16.0)
	var ey: float = y0 + 8.0 + rows * 16.0
	_energy_frame.position = Vector2(x0 + 10.0, ey)
	_coin.position = Vector2(x0 + 10.0, ey + 18.0)
	var box_h: float = (ey + 38.0) - y0
	_decor.lantern_rect = Rect2(x0, y0, inner_w + 16.0, box_h)
	for i: int in 2:
		_slot_charms[i].position = Vector2(x0 + 30.0 + i * 46.0, y0 + box_h + 4.0)
	_mini_ari.position = Vector2(x0 - 16.0, y0 + 10.0)


func _place_labels() -> void:
	var s: float = ART_SCALE
	_sol_label.position = (_coin.position + Vector2(18, -2)) * s
	for i: int in 2:
		var base: Vector2 = _slot_charms[i].position + Vector2(-16, 33)
		_slot_keys[i].position = base * s + Vector2(-4, -10)
	# Lantern/anvil styles: key labels sit right under the slots too.


# ------------------------------------------------------------------ events

func _wake() -> void:
	_calm_time = 0.0
	if Settings.hud_style == Settings.HudStyle.ARI_LANTERN and _mini_ari.animation != &"glow_down":
		_mini_ari.play(&"glow_down")
	if Settings.hud_style == Settings.HudStyle.FORGE_ANVIL and _art.modulate.a < 0.9:
		_decor.burst_sparks()


func _on_health_changed(current: int, _maximum: int) -> void:
	if _hearts.size() != GameState.hearts:
		_rebuild_hearts()
		_relayout()
	else:
		_update_hearts()
	if _last_health >= 0 and current != _last_health:
		var lo: int = mini(current, _last_health)
		var idx: int = clampi(lo / 2, 0, _hearts.size() - 1)
		_flash(_hearts[idx], current < _last_health)
	_last_health = current
	_wake()


func _flash(node: CanvasItem, hurt: bool) -> void:
	node.modulate = Color(3, 3, 3) if hurt else Color(1.6, 1.6, 1.2)
	var tw: Tween = node.create_tween()
	tw.tween_property(node, "modulate", Color.WHITE, 0.35)
	if hurt and node is Node2D:
		var n2: Node2D = node as Node2D
		var p: Vector2 = n2.position
		var shake: Tween = n2.create_tween()
		for k: int in 4:
			shake.tween_property(n2, "position", p + Vector2(2 if k % 2 == 0 else -2, 0), 0.03)
		shake.tween_property(n2, "position", p, 0.03)


func _on_equipment_changed(_item: StringName, _owned: bool) -> void:
	_update_slots()
	_swing_time = [1.2, 1.2]
	_wake()


func _on_settings_changed(key: StringName) -> void:
	if key == &"hud_style":
		_relayout()
		_art.modulate.a = 1.0
		_calm_time = 0.0
		_wake()


func _enemy_near(player: Node2D) -> bool:
	for e: Node in get_tree().get_nodes_in_group(&"enemy"):
		if e is Node2D and (e as Node2D).global_position.distance_to(player.global_position) < ENEMY_ALERT_RANGE:
			return true
	if player.has_method(&"is_invulnerable") and player.call(&"is_invulnerable"):
		return true
	return false


## Procedural frames for the three styles (sunrise glow + ribbon, anvil, lantern).
class HudDecor extends Node2D:
	var style: int = 0
	var sun_center: Vector2
	var sun_radius: float = 44.0
	var heart_points: Array = []
	var ribbon_from: Vector2
	var ribbon_to: Vector2
	var charm_points: Array = []
	var anvil_center_x: float
	var anvil_top: float
	var anvil_bottom: float
	var lantern_rect: Rect2
	var _sparks: Array[Dictionary] = []
	var _t: float = 0.0

	func tick(delta: float) -> void:
		_t += delta
		for s: Dictionary in _sparks:
			s.v.y += 90.0 * delta
			s.p += s.v * delta
			s.life -= delta
		_sparks = _sparks.filter(func(s: Dictionary) -> bool: return s.life > 0.0)
		queue_redraw()

	func burst_sparks() -> void:
		for i: int in 14:
			_sparks.append({
				"p": Vector2(anvil_center_x + randf_range(-30, 30), anvil_top),
				"v": Vector2(randf_range(-70, 70), randf_range(-110, -40)),
				"life": randf_range(0.3, 0.7),
			})

	func _draw() -> void:
		match style:
			1:
				_draw_anvil()
			2:
				_draw_lantern()
			_:
				_draw_horizon()

	func _draw_horizon() -> void:
		# Soft rising sun behind the heart arc: stacked half-discs.
		var pulse: float = 0.5 + 0.5 * sin(_t * 1.3)
		# Dusky backing so the sunrise reads on bright grass too.
		draw_colored_polygon(_half_disc(sun_center, sun_radius + 18.0), Color(UiStyle.INK, 0.42))
		for k: int in 3:
			var r: float = sun_radius + 14.0 - k * 12.0
			var col := Color(UiStyle.GOLD, 0.07 + 0.03 * k + 0.02 * pulse)
			draw_colored_polygon(_half_disc(sun_center, r), col)
		# Thin rays toward each heart.
		for p: Variant in heart_points:
			draw_line(sun_center, p as Vector2, Color(UiStyle.GOLD, 0.18), 1.0)
		# Horizon line extending past the bar.
		draw_line(Vector2(sun_center.x - 52, sun_center.y + 9), Vector2(sun_center.x + 92, sun_center.y + 9), Color(UiStyle.GOLD, 0.35), 1.0)
		# Ribbon with pegs, charms hang from it.
		var pts := PackedVector2Array()
		for i: int in 13:
			var t: float = i / 12.0
			var p: Vector2 = ribbon_from.lerp(ribbon_to, t)
			p.y += sin(t * PI) * 4.0
			pts.append(p.round())
		draw_polyline(pts, UiStyle.INK, 3.0)
		draw_polyline(pts, UiStyle.GOLD, 1.0)
		draw_rect(Rect2(ribbon_from - Vector2(2, 2), Vector2(4, 4)), UiStyle.GOLD_DARK)
		draw_rect(Rect2(ribbon_to - Vector2(2, 2), Vector2(4, 4)), UiStyle.GOLD_DARK)
		for c: Variant in charm_points:
			var cp: Vector2 = c as Vector2
			draw_line(Vector2(cp.x, cp.y - 6.0), cp, UiStyle.GOLD, 1.0)

	func _half_disc(c: Vector2, r: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i: int in 25:
			var a: float = PI * i / 24.0
			pts.append(c + Vector2(cos(a), -sin(a)) * r)
		return pts

	func _draw_anvil() -> void:
		var cx: float = anvil_center_x
		var t: float = anvil_top
		var b: float = anvil_bottom
		var body := PackedVector2Array([
			Vector2(cx - 150, t + 8), Vector2(cx - 128, t), Vector2(cx + 146, t), Vector2(cx + 152, t + 4),
			Vector2(cx + 152, t + 16), Vector2(cx + 44, t + 18), Vector2(cx + 30, t + 32),
			Vector2(cx + 52, b), Vector2(cx - 52, b), Vector2(cx - 30, t + 32), Vector2(cx - 44, t + 18),
			Vector2(cx - 132, t + 14),
		])
		var outline := body.duplicate()
		outline.append(body[0])
		draw_colored_polygon(body, Color(UiStyle.IRON, 0.92))
		draw_rect(Rect2(cx - 128, t + 1, 274, 3), UiStyle.IRON_HIGHLIGHT)
		draw_rect(Rect2(cx - 40, t + 34, 80, 2), UiStyle.IRON_LIGHT)
		draw_polyline(outline, UiStyle.INK, 2.0)
		draw_line(Vector2(cx - 128, t), Vector2(cx + 146, t), UiStyle.GOLD, 1.0)
		for s: Dictionary in _sparks:
			var a: float = clampf(s.life / 0.4, 0.0, 1.0)
			draw_rect(Rect2((s.p as Vector2).round(), Vector2(1, 1)), Color(1.0, 0.75, 0.3, a))

	func _draw_lantern() -> void:
		var r: Rect2 = lantern_rect
		# Hook and chain.
		var top_mid := Vector2(r.get_center().x, r.position.y)
		draw_line(top_mid + Vector2(0, -12), top_mid, UiStyle.GOLD_DARK, 2.0)
		draw_arc(top_mid + Vector2(0, -15), 4.0, 0.0, TAU, 12, UiStyle.GOLD, 1.5)
		# Body with warm inner glow.
		var glow: float = 0.18 + 0.05 * sin(_t * 2.0)
		draw_rect(r.grow(2.0), UiStyle.INK)
		draw_rect(r, Color(UiStyle.INK_SOFT, 0.88))
		draw_rect(r.grow(-3.0), Color(UiStyle.GOLD, glow * 0.4))
		draw_rect(r, UiStyle.GOLD, false, 1.0)
		# Cap and base plates.
		draw_rect(Rect2(r.position.x - 4, r.position.y - 4, r.size.x + 8, 4), UiStyle.GOLD_DARK)
		draw_rect(Rect2(r.position.x - 4, r.end.y, r.size.x + 8, 4), UiStyle.GOLD_DARK)
