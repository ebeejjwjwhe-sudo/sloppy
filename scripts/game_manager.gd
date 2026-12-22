extends Node

signal storage_changed(current: float, max_cap: float)
signal storage_full()

var current_bytes: float = 0.0
var max_storage: float = 64.0
var click_damage: float = 1.0
var hold_attack_interval: float = 0.15
var magnet_radius: float = 65.0
var magnet_speed: float = 320.0


func can_collect_bytes() -> bool:
	return current_bytes < max_storage


func add_bytes(amount: float) -> void:
	if amount <= 0.0 or not can_collect_bytes():
		return

	current_bytes = minf(current_bytes + amount, max_storage)
	storage_changed.emit(current_bytes, max_storage)
	if current_bytes >= max_storage:
		storage_full.emit()
