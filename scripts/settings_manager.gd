extends Node

signal changed(key: StringName, value: Variant)

const PATH := "user://settings.cfg"
const DEFAULTS := {
	&"fullscreen": false, &"master": 1.0, &"sfx": 1.0,
	&"shake": true, &"flash": true, &"quick_case": false,
	&"hit_sfx_preset": "default", &"custom_hit_sfx_path": ""
}
const PRESETS := ["default", "modem", "mech", "crt", "laser", "custom"]
var _values := DEFAULTS.duplicate()
var _config := ConfigFile.new()
var custom_file_name: String:
	get:
		return str(_config.get_value("audio", "file_name", str(_values[&"custom_hit_sfx_path"]).get_file()))
	set(value):
		_config.set_value("audio", "file_name", value)


func _ready() -> void:
	if AudioServer.get_bus_index("SFX") == -1:
		AudioServer.add_bus()
		var index := AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, "SFX")
		AudioServer.set_bus_send(index, "Master")
	_config.load(PATH)
	for key: StringName in DEFAULTS:
		_values[key] = _validated(key, _config.get_value("settings", key, DEFAULTS[key]))
		_apply(key)


func _validated(key: StringName, value: Variant) -> Variant:
	if key in [&"master", &"sfx"] and (value is float or value is int):
		return clampf(value, 0.0, 1.0) if is_finite(value) else 1.0
	if typeof(value) != typeof(DEFAULTS[key]):
		return DEFAULTS[key]
	if key == &"hit_sfx_preset" and value not in PRESETS:
		return "default"
	return value


func get_value(key: StringName) -> Variant:
	return _values.get(key)


func set_value(key: StringName, value: Variant) -> void:
	if not DEFAULTS.has(key):
		return
	value = _validated(key, value)
	if _values[key] == value:
		return
	_values[key] = value
	_apply(key)
	changed.emit(key, value)


func _apply(key: StringName) -> void:
	match key:
		&"fullscreen":
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if _values[key] else DisplayServer.WINDOW_MODE_WINDOWED)
		&"master", &"sfx":
			var index := AudioServer.get_bus_index("Master" if key == &"master" else "SFX")
			AudioServer.set_bus_volume_linear(index, _values[key])
			AudioServer.set_bus_mute(index, _values[key] == 0.0)


func save() -> void:
	for key: StringName in DEFAULTS:
		_config.set_value("settings", key, _values[key])
	if _config.save(PATH) != OK:
		push_warning("Ayarlar kaydedilemedi.")


func _exit_tree() -> void:
	save()
