extends Node
## Global run state for Neo: equipment, health, Sols and world flags.
## Registered as the `GameState` autoload. Other nodes read the values and
## listen to the signals; only this script changes them.
##
## Health is stored in HALF-HEART units (1 = half a heart, 2 = one full
## heart), so a drown reset that costs "½ Heart" is `damage(1)`.

signal health_changed(current: int, maximum: int)
signal sols_changed(amount: int)
signal equipment_changed(item: StringName, owned: bool)
signal flag_changed(flag: StringName, value: bool)
signal player_died

const START_HEARTS: int = 4
const MAX_SOLS: int = 999

var has_sword: bool = false:
	set(value):
		if has_sword == value:
			return
		has_sword = value
		equipment_changed.emit(&"sword", value)

var has_shield: bool = false:
	set(value):
		if has_shield == value:
			return
		has_shield = value
		equipment_changed.emit(&"shield", value)

## Heart containers. Each container holds 2 half-heart units.
var hearts: int = START_HEARTS:
	set(value):
		hearts = maxi(value, 1)
		health = mini(health, max_health())
		health_changed.emit(health, max_health())

## Current health in half-heart units.
var health: int = START_HEARTS * 2:
	set(value):
		var clamped: int = clampi(value, 0, max_health())
		if health == clamped:
			return
		health = clamped
		health_changed.emit(health, max_health())
		if health == 0:
			player_died.emit()

var sols: int = 0:
	set(value):
		var clamped: int = clampi(value, 0, MAX_SOLS)
		if sols == clamped:
			return
		sols = clamped
		sols_changed.emit(sols)

## One-shot world state, e.g. &"arthurs_house_chest_opened".
var _flags: Dictionary[StringName, bool] = {}


func max_health() -> int:
	return hearts * 2


func is_dead() -> bool:
	return health <= 0


func damage(half_hearts: int) -> void:
	if half_hearts <= 0 or is_dead():
		return
	health -= half_hearts


func heal(half_hearts: int) -> void:
	if half_hearts <= 0 or is_dead():
		return
	health += half_hearts


func heal_full() -> void:
	health = max_health()


func add_heart_container() -> void:
	hearts += 1
	heal_full()


func add_sols(amount: int) -> void:
	if amount > 0:
		sols += amount


## Returns false (and spends nothing) if Neo cannot afford it.
func spend_sols(amount: int) -> bool:
	if amount < 0 or amount > sols:
		return false
	sols -= amount
	return true


func set_flag(flag: StringName, value: bool = true) -> void:
	if _flags.get(flag, false) == value:
		return
	_flags[flag] = value
	flag_changed.emit(flag, value)


func has_flag(flag: StringName) -> bool:
	return _flags.get(flag, false)


## Resets everything for a fresh save file.
func new_game() -> void:
	has_sword = false
	has_shield = false
	hearts = START_HEARTS
	health = max_health()
	sols = 0
	_flags.clear()


func to_dict() -> Dictionary:
	return {
		"has_sword": has_sword,
		"has_shield": has_shield,
		"hearts": hearts,
		"health": health,
		"sols": sols,
		"flags": _flags.keys().filter(func(f: StringName) -> bool: return _flags[f]).map(
			func(f: StringName) -> String: return String(f)),
	}


func from_dict(data: Dictionary) -> void:
	new_game()
	has_sword = data.get("has_sword", false)
	has_shield = data.get("has_shield", false)
	# int() because JSON numbers load as float.
	hearts = int(data.get("hearts", START_HEARTS))
	health = int(data.get("health", max_health()))
	sols = int(data.get("sols", 0))
	for f: String in data.get("flags", []):
		set_flag(StringName(f))
