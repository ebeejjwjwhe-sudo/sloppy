extends Node

signal storage_changed(current: float, max_cap: float)
signal storage_full()
signal world_changed(world: WorldData)
signal hardware_map_changed(open: bool)
signal world_progress_changed()

signal upgrades_changed()
signal skill_tree_changed(open: bool)
signal slopdex_panel_changed(open: bool)
signal slopdex_discovered(entry: SlopdexEntryData, is_new: bool)
signal slopdex_changed()

const COLLECTION_PATH := "user://slopdex.cfg"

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
var worlds: Array[WorldData] = [
	preload("res://resources/worlds/world_1_floppy.tres"),
	preload("res://resources/worlds/world_2_cdr.tres"),
]
var current_world_index: int = 0
var current_world: WorldData:
	get:
		return worlds[current_world_index]
var unlocked_worlds: Dictionary = {"world_1_floppy": true}
var world_breaks: Dictionary = {}
var slopdex_entries: Array[SlopdexEntryData] = []
var discovered_slopdex: Dictionary[String, int] = {}
var byte_multiplier := 1.0
var damage_multiplier := 1.0
var slop_luck := 1.0
var is_slopdex_open := false:
	set(value):
		if is_slopdex_open != value:
			if value:
				is_hardware_map_open = false
				is_skill_tree_open = false
			is_slopdex_open = value
			slopdex_panel_changed.emit(value)
var is_skill_tree_open := false:
	set(value):
		if is_skill_tree_open != value:
			if value:
				is_hardware_map_open = false
				is_slopdex_open = false
			is_skill_tree_open = value
			skill_tree_changed.emit(value)

var is_hardware_map_open := false:
	set(value):
		if is_hardware_map_open != value:
			if value:
				is_skill_tree_open = false
				is_slopdex_open = false
			is_hardware_map_open = value
			hardware_map_changed.emit(value)

var magnet_speed: float = 420.0


func format_bytes(value: float) -> String:
	const UNITS := ["B", "KB", "MB", "GB", "TB", "PB"]
	var unit := 0
	while absf(value) >= 1024.0 and unit < UNITS.size() - 1:
		value /= 1024.0
		unit += 1
	if unit == 0:
		return "%d B" % int(value)
	return "%.2f %s" % [value, UNITS[unit]]


func _ready() -> void:
	for world in worlds:
		# Nadir kayıtları önce dene.
		world.slopdex_entries.sort_custom(func(a: SlopdexEntryData, b: SlopdexEntryData) -> bool:
			return a.drop_odds > b.drop_odds
		)
		slopdex_entries.append_array(world.slopdex_entries)
	var save := ConfigFile.new()
	var error := save.load(COLLECTION_PATH)
	if error == OK:
		for world in worlds:
			if save.get_value("unlocked", world.id, false) == true:
				unlocked_worlds[world.id] = true
			var breaks: Variant = save.get_value("breaks", world.id, 0)
			if breaks is int and breaks > 0:
				world_breaks[world.id] = breaks
			if unlocked_worlds.has(world.id) and save.get_value("hardware", "active", "") == world.id:
				current_world_index = worlds.find(world)
		for entry in slopdex_entries:
			var count: Variant = save.get_value("counts", entry.id, 0)
			if count is int and count > 0:
				discovered_slopdex[entry.id] = count
	elif error != ERR_FILE_NOT_FOUND:
		push_warning("Slopdex okunamadı: " + error_string(error))
	_recalculate_stats()


func _save_progress() -> void:
	var save := ConfigFile.new()
	for id in discovered_slopdex:
		save.set_value("counts", id, discovered_slopdex[id])
	for world in worlds:
		save.set_value("unlocked", world.id, unlocked_worlds.has(world.id))
		save.set_value("breaks", world.id, world_breaks.get(world.id, 0))
	save.set_value("hardware", "active", current_world.id)
	var error := save.save(COLLECTION_PATH)
	if error != OK:
		push_warning("İlerleme kaydedilemedi: " + error_string(error))


func unlock_world(world: WorldData) -> bool:
	if not worlds.has(world) or unlocked_worlds.has(world.id) or current_bytes < world.unlock_cost_bytes:
		return false
	current_bytes -= world.unlock_cost_bytes
	unlocked_worlds[world.id] = true
	_recalculate_stats()
	switch_world(world)
	storage_changed.emit(current_bytes, max_storage)
	return true


func switch_world(world: WorldData) -> void:
	var index := worlds.find(world)
	if index < 0 or index == current_world_index or not unlocked_worlds.has(world.id):
		return
	current_world_index = index
	_save_progress()
	world_changed.emit(world)


func record_world_break() -> void:
	var id := current_world.id
	world_breaks[id] = world_breaks.get(id, 0) + 1
	if world_breaks[id] == current_world.break_goal:
		_recalculate_stats()
	_save_progress()
	world_progress_changed.emit()


func get_world_discoveries(world: WorldData) -> int:
	var found := 0
	for entry in world.slopdex_entries:
		if discovered_slopdex.has(entry.id):
			found += 1
	return found


func get_world_completion_ratio(world: WorldData) -> float:
	var broken := minf(1.0, float(world_breaks.get(world.id, 0)) / maxi(1, world.break_goal))
	var collected := float(get_world_discoveries(world)) / maxi(1, world.slopdex_entries.size())
	return (broken + collected) * 0.5


func is_any_panel_open() -> bool:
	return is_skill_tree_open or is_slopdex_open or is_hardware_map_open


func try_roll_slopdex(stage_luck_mult: float = 1.0) -> SlopdexEntryData:
	for entry in current_world.slopdex_entries:
		if randf() < (slop_luck * stage_luck_mult) / float(entry.drop_odds):
			var count: int = discovered_slopdex.get(entry.id, 0)
			discovered_slopdex[entry.id] = count + 1
			if count == 0:
				_recalculate_stats()
			_save_progress()
			slopdex_discovered.emit(entry, count == 0)
			slopdex_changed.emit()
			return entry
	return null


func can_collect_bytes() -> bool:
	return current_bytes < max_storage


func add_bytes(amount: float) -> void:
	if amount <= 0.0 or not can_collect_bytes():
		return

	current_bytes = minf(snappedf(current_bytes + amount, 0.000001), max_storage)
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
	byte_multiplier = 1.0
	damage_multiplier = 1.0
	slop_luck = 1.0
	for entry in slopdex_entries:
		if discovered_slopdex.has(entry.id):
			match entry.bonus_type:
				"byte_mult":
					byte_multiplier += entry.bonus_value
				"damage_mult":
					damage_multiplier += entry.bonus_value
				"slop_luck":
					slop_luck += entry.bonus_value
	click_damage = BASE_CLICK_DAMAGE
	max_storage = BASE_MAX_STORAGE
	magnet_radius = BASE_MAGNET_RADIUS
	double_drop_chance = 0.0
	swarm_count = 0
	var speed_bonus := 0.0
	for data: UpgradeData in _purchased.values():
		var bonus := data.effect_value * get_upgrade_level(data.id)
		match data.effect_type:
			"slop_luck":
				slop_luck += bonus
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
	var hardware := worlds[0]
	for world in worlds:
		if unlocked_worlds.has(world.id) and world.world_index > hardware.world_index:
			hardware = world
		if get_world_completion_ratio(world) >= 1.0:
			byte_multiplier += 0.25
	max_storage = (max_storage + hardware.base_storage_bonus) * hardware.storage_multiplier
	click_damage *= damage_multiplier
	swarm_damage = damage_multiplier
	double_drop_chance = clampf(double_drop_chance, 0.0, 1.0)
	hold_attack_interval = maxf(0.04, BASE_HOLD_ATTACK_INTERVAL / (1.0 + speed_bonus))
