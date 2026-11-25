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
signal energy_changed(current: float, maximum: float)

const START_HEARTS: int = 4
const MAX_SOLS: int = 999
const START_ENERGY: float = 100.0
## Energy starts refilling this long after it was last spent.
const ENERGY_REGEN_DELAY: float = 1.0
const ENERGY_REGEN_PER_SEC: float = 30.0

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

## Dash (Dungeon 1 reward): makes the start of every run a fast burst.
var has_dash: bool = false:
	set(value):
		if has_dash == value:
			return
		has_dash = value
		equipment_changed.emit(&"dash", value)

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

## Auto-recharging energy bar (bow, staff, charged attacks, tools, swimming).
var max_energy: float = START_ENERGY:
	set(value):
		max_energy = maxf(value, 1.0)
		energy = minf(energy, max_energy)
		energy_changed.emit(energy, max_energy)

var energy: float = START_ENERGY:
	set(value):
		var clamped: float = clampf(value, 0.0, max_energy)
		if is_equal_approx(energy, clamped):
			return
		energy = clamped
		energy_changed.emit(energy, max_energy)

var _energy_regen_wait: float = 0.0

## One-shot world state, e.g. &"arthurs_house_chest_opened".
var _flags: Dictionary[StringName, bool] = {}


func _process(delta: float) -> void:
	if _energy_regen_wait > 0.0:
		_energy_regen_wait -= delta
	elif energy < max_energy:
		energy += ENERGY_REGEN_PER_SEC * delta


## Returns false (and spends nothing) if there isn't enough energy.
func spend_energy(amount: float) -> bool:
	if amount < 0.0 or amount > energy:
		return false
	energy -= amount
	_energy_regen_wait = ENERGY_REGEN_DELAY
	return true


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
	has_dash = false
	hearts = START_HEARTS
	health = max_health()
	sols = 0
	max_energy = START_ENERGY
	energy = max_energy
	_flags.clear()


func to_dict() -> Dictionary:
	return {
		"has_sword": has_sword,
		"has_shield": has_shield,
		"has_dash": has_dash,
		"hearts": hearts,
		"health": health,
		"sols": sols,
		"max_energy": max_energy,
		"flags": _flags.keys().filter(func(f: StringName) -> bool: return _flags[f]).map(
			func(f: StringName) -> String: return String(f)),
	}


func from_dict(data: Dictionary) -> void:
	new_game()
	has_sword = data.get("has_sword", false)
	has_shield = data.get("has_shield", false)
	has_dash = data.get("has_dash", false)
	# int() because JSON numbers load as float.
	hearts = int(data.get("hearts", START_HEARTS))
	health = int(data.get("health", max_health()))
	sols = int(data.get("sols", 0))
	max_energy = float(data.get("max_energy", START_ENERGY))
	energy = max_energy
	for f: String in data.get("flags", []):
		set_flag(StringName(f))
