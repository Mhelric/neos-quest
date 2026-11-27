extends Node
## Player-facing options, saved to `user://settings.cfg`.
## Registered as the `Settings` autoload. Change values through the setters
## so `changed` fires and the file is saved.

signal changed(key: StringName)

enum HudStyle { DAWN_HORIZON, ARI_LANTERN }
enum RunMode { TOGGLE, HOLD }

const PATH: String = "user://settings.cfg"
const HUD_STYLE_NAMES: PackedStringArray = ["Dawn Horizon", "Ari's Lantern"]
## Saved by id so styles can be added or removed without breaking old files.
const HUD_STYLE_IDS: PackedStringArray = ["dawn_horizon", "ari_lantern"]

## Which HUD layout to show (see `scripts/ui/hud.gd`).
var hud_style: HudStyle = HudStyle.DAWN_HORIZON:
	set(value):
		if hud_style == value:
			return
		hud_style = value
		_save_and_emit(&"hud_style")

## Let the HUD fade back while nothing is happening.
var hud_autofade: bool = true:
	set(value):
		if hud_autofade == value:
			return
		hud_autofade = value
		_save_and_emit(&"hud_autofade")

## Ari's small comments during play (talking with E always works).
var ari_chatter: bool = true:
	set(value):
		if ari_chatter == value:
			return
		ari_chatter = value
		_save_and_emit(&"ari_chatter")

## Shift / L3: press once to run (TOGGLE) or keep it held (HOLD).
var run_mode: RunMode = RunMode.TOGGLE:
	set(value):
		if run_mode == value:
			return
		run_mode = value
		_save_and_emit(&"run_mode")

## Master volume, 0..10 (10 = full).
var volume: int = 8:
	set(value):
		value = clampi(value, 0, 10)
		if volume == value:
			return
		volume = value
		_apply_volume()
		_save_and_emit(&"volume")

## Camera shake on hits and breaks.
var screen_shake: bool = true:
	set(value):
		if screen_shake == value:
			return
		screen_shake = value
		_save_and_emit(&"screen_shake")

var fullscreen: bool = false:
	set(value):
		if fullscreen == value:
			return
		fullscreen = value
		_apply_window()
		_save_and_emit(&"fullscreen")

var _loading: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_settings()


func cycle_hud_style(step: int = 1) -> void:
	var count: int = HudStyle.size()
	hud_style = (((int(hud_style) + step) % count + count) % count) as HudStyle


func hud_style_name() -> String:
	return HUD_STYLE_NAMES[int(hud_style)]


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	_loading = true
	var id: String = String(cfg.get_value("hud", "style_id", ""))
	if id == "":
		# Older files saved an index into [dawn, anvil (removed), lantern].
		id = "ari_lantern" if int(cfg.get_value("hud", "style", 0)) == 2 else "dawn_horizon"
	hud_style = maxi(0, HUD_STYLE_IDS.find(id)) as HudStyle
	hud_autofade = bool(cfg.get_value("hud", "autofade", true))
	ari_chatter = bool(cfg.get_value("ari", "chatter", true))
	run_mode = (RunMode.HOLD if String(cfg.get_value("controls", "run_mode", "toggle")) == "hold" else RunMode.TOGGLE)
	volume = int(cfg.get_value("audio", "volume", 8))
	screen_shake = bool(cfg.get_value("video", "screen_shake", true))
	fullscreen = bool(cfg.get_value("video", "fullscreen", false))
	_loading = false
	_apply_volume()


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("hud", "style_id", HUD_STYLE_IDS[int(hud_style)])
	cfg.set_value("hud", "autofade", hud_autofade)
	cfg.set_value("ari", "chatter", ari_chatter)
	cfg.set_value("controls", "run_mode", "hold" if run_mode == RunMode.HOLD else "toggle")
	cfg.set_value("audio", "volume", volume)
	cfg.set_value("video", "screen_shake", screen_shake)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.save(PATH)


func _apply_volume() -> void:
	var bus: int = AudioServer.get_bus_index(&"Master")
	AudioServer.set_bus_mute(bus, volume == 0)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(volume, 1) / 10.0))


func _apply_window() -> void:
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)


func _save_and_emit(key: StringName) -> void:
	if not _loading:
		save_settings()
	changed.emit(key)
