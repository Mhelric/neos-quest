class_name PixelHud
extends CanvasLayer
## The 16 px reboot's HUD for the 320x180 view (added by `Level` when
## `pixel_view` is on). Minish-style and small:
## - top-left: a row of hearts (half hearts), Sols under them;
## - top-right: two item boxes, the sword (J) and the tool slot (L);
## - the area name drops in for a moment when a level starts;
## - when Neo falls, the screen dims and a small panel offers Retry, which
##   heals him and restarts the area at the door he came in by (flags,
##   chests and Sols are kept).

signal retried

const HEART_STEP: float = 9.0
const SWORD_ICON: Texture2D = preload("res://assets/r0_placeholder/sword_starlight_r0.png")

var _root: Control
var _hearts: Array[TextureRect] = []
var _heart_row: Control
var _sol_label: Label
var _shown_sols: float = 0.0
var _sword_icon: TextureRect
var _area_banner: PanelContainer
var _area_label: Label
var _death_dim: ColorRect
var _death_panel: PanelContainer
var _death_open: bool = false
var _pulse: float = 0.0


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	GameState.health_changed.connect(_on_health)
	GameState.equipment_changed.connect(func(_i: StringName, _o: bool) -> void: _refresh_items())
	GameState.player_died.connect(_on_died)
	_shown_sols = GameState.sols
	_refresh_hearts()
	_refresh_items()


## Shows the area name banner (Level calls this on start).
func show_area_name(text: String) -> void:
	if text == "":
		return
	_area_label.text = text
	_area_banner.reset_size()
	_area_banner.position = Vector2(roundf((320.0 - _area_banner.size.x) / 2.0), 22.0)
	_area_banner.visible = true
	_area_banner.modulate.a = 0.0
	var t: Tween = create_tween()
	t.tween_interval(0.35)
	t.tween_property(_area_banner, "modulate:a", 1.0, 0.35)
	t.parallel().tween_property(_area_banner, "position:y", 26.0, 0.35).from(18.0)
	t.tween_interval(1.8)
	t.tween_property(_area_banner, "modulate:a", 0.0, 0.5)
	t.tween_callback(func() -> void: _area_banner.visible = false)


func is_death_panel_open() -> bool:
	return _death_open


func area_banner_text() -> String:
	return _area_label.text if _area_banner.visible else ""


func _process(delta: float) -> void:
	# Sols count up a few at a time, like a till.
	if not is_equal_approx(_shown_sols, GameState.sols):
		_shown_sols = move_toward(_shown_sols, GameState.sols, maxf(1.0, absf(GameState.sols - _shown_sols) * 6.0) * delta * 4.0)
	_sol_label.text = "%03d" % int(roundf(_shown_sols))
	# The last heart beats when Neo is low.
	_pulse += delta
	var low: bool = GameState.health <= 2 and GameState.health > 0
	for h: TextureRect in _hearts:
		h.scale = Vector2.ONE
	if low and not _hearts.is_empty():
		var idx: int = clampi((GameState.health - 1) / 2, 0, _hearts.size() - 1)
		var beat: float = 1.0 + (0.2 if fmod(_pulse, 0.9) < 0.12 else 0.0)
		_hearts[idx].pivot_offset = Vector2(5, 5)
		_hearts[idx].scale = Vector2(beat, beat)


func _unhandled_input(event: InputEvent) -> void:
	if not _death_open:
		return
	if event.is_action_pressed(&"interact") or event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"attack"):
		get_viewport().set_input_as_handled()
		retry()


## Heals Neo and restarts this area at the spawn he last came in by.
func retry() -> void:
	if not _death_open:
		return
	_death_open = false
	var tree: SceneTree = get_tree()
	var path: String = tree.current_scene.scene_file_path if tree.current_scene != null else ""
	GameState.heal_full()
	retried.emit()
	var spawn: StringName = SceneTransition.last_spawn_id
	if path == "":
		tree.paused = false
		return
	# Stay paused through the fade so nothing moves (or talks) meanwhile.
	await SceneTransition.fade_out()
	tree.paused = false
	tree.change_scene_to_file(path)
	await tree.scene_changed
	SceneTransition.call(&"_place_player", spawn)
	await SceneTransition.fade_in()


func _on_health(_current: int, _maximum: int) -> void:
	_refresh_hearts()


func _on_died() -> void:
	if _death_open:
		return
	_death_open = true
	var player: Player = get_tree().get_first_node_in_group(&"player") as Player
	if player != null:
		player.input_enabled = false
	await get_tree().create_timer(0.9, true, false, true).timeout
	if not is_instance_valid(self) or not _death_open:
		return
	get_tree().paused = true
	_death_dim.visible = true
	_death_panel.visible = true
	_death_dim.modulate.a = 0.0
	_death_panel.modulate.a = 0.0
	var t: Tween = create_tween()
	t.tween_property(_death_dim, "modulate:a", 1.0, 0.4)
	t.tween_property(_death_panel, "modulate:a", 1.0, 0.25)


func _refresh_hearts() -> void:
	var containers: int = GameState.hearts
	while _hearts.size() < containers:
		var h := TextureRect.new()
		h.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		h.position = Vector2(_hearts.size() % 10 * HEART_STEP, _hearts.size() / 10 * 9)
		_heart_row.add_child(h)
		_hearts.append(h)
	while _hearts.size() > containers:
		_hearts.pop_back().queue_free()
	for i: int in _hearts.size():
		var units: int = clampi(GameState.health - i * 2, 0, 2)
		_hearts[i].texture = PixelUi.icon([PixelUi.Icon.HEART_EMPTY, PixelUi.Icon.HEART_HALF, PixelUi.Icon.HEART_FULL][units])
	_sol_label.get_parent().position.y = 6.0 + ceilf(containers / 10.0) * 9.0 + 2.0


func _refresh_items() -> void:
	_sword_icon.visible = GameState.has_sword


# ------------------------------------------------------------------ build

func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_heart_row = Control.new()
	_heart_row.position = Vector2(5, 5)
	_root.add_child(_heart_row)
	var sols := Control.new()
	sols.position = Vector2(5, 17)
	_root.add_child(sols)
	var gem := TextureRect.new()
	gem.texture = PixelUi.icon(PixelUi.Icon.SOL)
	gem.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sols.add_child(gem)
	_sol_label = PixelUi.label("000", UiStyle.PARCHMENT, UiStyle.INK)
	_sol_label.position = Vector2(11, 0)
	sols.add_child(_sol_label)

	# Item boxes, top-right: sword (J) and the tool slot (L).
	var x: float = 320.0 - 5.0 - 20.0
	for key: String in ["L", "J"]:
		var box := Panel.new()
		var style: StyleBoxFlat = PixelUi.panel(Color(PixelUi.NIGHT, 0.75), UiStyle.INK)
		style.border_color = UiStyle.GOLD_DARK
		box.add_theme_stylebox_override(&"panel", style)
		box.size = Vector2(20, 20)
		box.position = Vector2(x, 5)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(box)
		var tag: Label = PixelUi.label(key, UiStyle.PARCHMENT, UiStyle.INK)
		tag.position = Vector2(14, 13)
		box.add_child(tag)
		if key == "J":
			_sword_icon = TextureRect.new()
			_sword_icon.texture = SWORD_ICON
			_sword_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_sword_icon.position = Vector2(10, 1)
			_sword_icon.rotation = deg_to_rad(45.0)
			box.add_child(_sword_icon)
		x -= 23.0

	# Area name banner.
	_area_banner = PanelContainer.new()
	var banner: StyleBoxFlat = PixelUi.panel(UiStyle.PARCHMENT, UiStyle.INK, 3)
	banner.content_margin_left = 8
	banner.content_margin_right = 8
	banner.border_color = UiStyle.GOLD_DARK
	banner.shadow_size = 1
	_area_banner.add_theme_stylebox_override(&"panel", banner)
	_area_label = PixelUi.label("", UiStyle.INK)
	_area_banner.add_child(_area_label)
	_area_banner.visible = false
	_root.add_child(_area_banner)

	# Death: dim + Retry panel.
	_death_dim = ColorRect.new()
	_death_dim.color = Color(PixelUi.NIGHT, 0.7)
	_death_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_death_dim.visible = false
	_root.add_child(_death_dim)
	_death_panel = PanelContainer.new()
	var dp: StyleBoxFlat = PixelUi.panel(UiStyle.PARCHMENT, UiStyle.INK, 6)
	dp.shadow_size = 1
	_death_panel.add_theme_stylebox_override(&"panel", dp)
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 4)
	_death_panel.add_child(col)
	var title: Label = PixelUi.label("You fell...", UiStyle.INK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	var sub: Label = PixelUi.label("Ari won't let you quit.", UiStyle.GOLD_DARK)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(sub)
	var button := PanelContainer.new()
	var bs: StyleBoxFlat = PixelUi.panel(UiStyle.GOLD, UiStyle.INK, 2)
	bs.content_margin_left = 6
	bs.content_margin_right = 6
	button.add_theme_stylebox_override(&"panel", bs)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var retry_label: Label = PixelUi.label("▶ Retry  [E]", UiStyle.INK)
	button.add_child(retry_label)
	col.add_child(button)
	_death_panel.visible = false
	_root.add_child(_death_panel)
	_death_panel.reset_size()
	_death_panel.position = ((Vector2(320, 180) - _death_panel.size) / 2.0).round()
