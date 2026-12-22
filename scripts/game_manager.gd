extends Node

signal storage_changed(current: float, max_cap: float)
signal storage_full()

signal upgrades_changed()
signal skill_tree_changed(open: bool)

const BASE_CLICK_DAMAGE := 1.0
const BASE_MAX_STORAGE := 64.0
const BASE_MAGNET_RADIUS := 65.0
const BASE_HOLD_ATTACK_INTERVAL := 0.15

var current_bytes: float = 0.0
var max_storage := BASE_MAX_STORAGE
var click_damage := BASE_CLICK_DAMAGE
var hold_attack_interval := BASE_HOLD_ATTACK_INTERVAL
var magnet_radius := BASE_MAGNET_RADIUS
var double_drop_chance := 0.0
var swarm_count: int = 0
var swarm_damage: float = 1.0
var upgrade_levels: Dictionary[String, int] = {}
var _purchased: Dictionary[String, UpgradeData] = {}
var is_skill_tree_open := false:
	set(value):
		if is_skill_tree_open != value:
			is_skill_tree_open = value
			skill_tree_changed.emit(value)

var magnet_speed: float = 420.0


func can_collect_bytes() -> bool:
	return current_bytes < max_storage


func add_bytes(amount: float) -> void:
	if amount <= 0.0 or not can_collect_bytes():
		return

	current_bytes = minf(current_bytes + amount, max_storage)
	storage_changed.emit(current_bytes, max_storage)
	if current_bytes >= max_storage:
		storage_full.emit()


func get_upgrade_level(id: String) -> int:
	return upgrade_levels.get(id, 0)


func get_upgrade_cost(data: UpgradeData) -> int:
	return ceili(data.base_cost * pow(data.cost_multiplier, get_upgrade_level(data.id)))


func is_upgrade_unlocked(data: UpgradeData) -> bool:
	return data.required_upgrade_id.is_empty() or get_upgrade_level(data.required_upgrade_id) > 0


func can_buy_upgrade(data: UpgradeData) -> bool:
	return (
		data != null and is_upgrade_unlocked(data)
		and get_upgrade_level(data.id) < data.max_level
		and current_bytes >= get_upgrade_cost(data)
	)


func buy_upgrade(data: UpgradeData) -> bool:
	if not can_buy_upgrade(data):
		return false
	current_bytes -= get_upgrade_cost(data)
	upgrade_levels[data.id] = get_upgrade_level(data.id) + 1
	_purchased[data.id] = data
	_recalculate_stats()
	storage_changed.emit(current_bytes, max_storage)
	upgrades_changed.emit()
	return true


func _recalculate_stats() -> void:
	click_damage = BASE_CLICK_DAMAGE
	max_storage = BASE_MAX_STORAGE
	magnet_radius = BASE_MAGNET_RADIUS
	double_drop_chance = 0.0
	swarm_count = 0
	var speed_bonus := 0.0
	for data: UpgradeData in _purchased.values():
		var bonus := data.effect_value * get_upgrade_level(data.id)
		match data.effect_type:
			"click_damage":
				click_damage += bonus
			"max_storage":
				max_storage += bonus
			"magnet_radius":
				magnet_radius += bonus
			"attack_speed":
				speed_bonus += bonus
			"swarm_count":
				swarm_count += int(bonus)
			"double_drop":
				double_drop_chance += bonus
	double_drop_chance = clampf(double_drop_chance, 0.0, 1.0)
	hold_attack_interval = maxf(0.04, BASE_HOLD_ATTACK_INTERVAL / (1.0 + speed_bonus))
