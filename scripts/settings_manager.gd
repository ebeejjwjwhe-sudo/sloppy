extends Node

signal changed(key: StringName, value: Variant)
signal binds_changed()

const PATH := "user://settings.cfg"
const DEFAULTS := {
	&"fullscreen": false, &"master": 1.0, &"sfx": 1.0, &"music": 0.8,
	&"shake": true, &"flash": true, &"quick_case": false,
	&"hit_sfx_preset": "default", &"custom_hit_sfx_path": "",
	&"backdrop_w1": "kod", &"backdrop_2": "diyar", &"backdrop_shuffle": false
}
const PRESETS := ["default", "modem", "mech", "crt", "laser", "custom"]
## Tus atamalari. Arti sayi klavye tusu, eksi sayi fare dugmesidir. InputMap'e bu adlarla yazilir.
const BINDS := {
	&"attack": -MOUSE_BUTTON_LEFT, &"rage": KEY_CAPSLOCK, &"finish": KEY_E, &"start": KEY_SPACE,
	&"tree": KEY_TAB, &"slopdex": KEY_I, &"case": KEY_C, &"spray": KEY_Q, &"pause": KEY_ESCAPE, &"backdrop": KEY_B, &"isik": KEY_F,
}
const MOUSE_NAMES := {
	MOUSE_BUTTON_LEFT: "SOL TIK", MOUSE_BUTTON_RIGHT: "SAG TIK", MOUSE_BUTTON_MIDDLE: "ORTA TIK",
	MOUSE_BUTTON_XBUTTON1: "FARE 4", MOUSE_BUTTON_XBUTTON2: "FARE 5",
}
var _binds := BINDS.duplicate()
var _values := DEFAULTS.duplicate()
var _config := ConfigFile.new()
var custom_file_name: String:
	get:
		return str(_config.get_value("audio", "file_name", str(_values[&"custom_hit_sfx_path"]).get_file()))
	set(value):
		_config.set_value("audio", "file_name", value)


func _ready() -> void:
	for bus: String in ["SFX", "Music"]:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			var index := AudioServer.bus_count - 1
			AudioServer.set_bus_name(index, bus)
			AudioServer.set_bus_send(index, "Master")
	_config.load(PATH)
	for key: StringName in DEFAULTS:
		_values[key] = _validated(key, _config.get_value("settings", key, DEFAULTS[key]))
		_apply(key)
	_load_binds()


func _validated(key: StringName, value: Variant) -> Variant:
	if key in [&"master", &"sfx", &"music"] and (value is float or value is int):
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
		&"master", &"sfx", &"music":
			var index := AudioServer.get_bus_index({&"master": "Master", &"sfx": "SFX", &"music": "Music"}[key])
			AudioServer.set_bus_volume_linear(index, _values[key])
			AudioServer.set_bus_mute(index, _values[key] == 0.0)


func _load_binds() -> void:
	var seen := {}
	for action: StringName in BINDS:
		var code: Variant = _config.get_value("binds", action, BINDS[action])
		# Sonradan eklenen tus, oyuncunun baska ise verdigi tusa denk gelirse onun atamalari bozulmaz.
		if not _config.has_section_key("binds", action) and seen.has(code):
			for spare: int in [KEY_F, KEY_R, KEY_X, KEY_Z]:
				if not seen.has(spare):
					code = spare
					break
		if not code is int or not _refusal(action, code).is_empty() or seen.has(code):
			_binds = BINDS.duplicate()
			break
		seen[code] = true
		_binds[action] = code
	_apply_binds()


func _apply_binds() -> void:
	for action: StringName in _binds:
		if InputMap.has_action(action):
			InputMap.action_erase_events(action)
		else:
			InputMap.add_action(action)
		var code: int = _binds[action]
		if code < 0:
			var click := InputEventMouseButton.new()
			click.button_index = -code as MouseButton
			InputMap.action_add_event(action, click)
		else:
			var key := InputEventKey.new()
			key.keycode = code as Key
			InputMap.action_add_event(action, key)
	binds_changed.emit()


# ESC her zaman menudur, sol tik arayuzu kullanir, tekerlek agaci yakinlastirir.
func _refusal(action: StringName, code: int) -> String:
	if code == 0 or code == KEY_F1 or (code < 0 and not MOUSE_NAMES.has(-code)):
		return "Bu tus kullanilamaz."
	if code == KEY_ESCAPE and action != &"pause":
		return "ESC menuye ayrildi."
	if code == -MOUSE_BUTTON_LEFT and action != &"attack":
		return "Sol tik yalnizca vurus icin kullanilabilir."
	return ""


## Tus baska bir isteyse ikisi yer degistirir. Hata yoksa bos metin doner.
func bind(action: StringName, code: int) -> String:
	var error := _refusal(action, code)
	if not error.is_empty():
		return error
	for other: StringName in _binds:
		if other != action and _binds[other] == code:
			if not _refusal(other, _binds[action]).is_empty():
				return "%s zaten baska bir iste kullaniliyor." % key_name(other)
			_binds[other] = _binds[action]
	_binds[action] = code
	_apply_binds()
	return ""


func reset_binds() -> void:
	_binds = BINDS.duplicate()
	_apply_binds()


func key_name(action: StringName) -> String:
	var code: int = _binds[action]
	if code < 0:
		return MOUSE_NAMES[-code]
	match code:
		KEY_CAPSLOCK: return "CAPS LOCK"
		KEY_ESCAPE: return "ESC"
	return OS.get_keycode_string(code).to_upper()


func save() -> void:
	for action: StringName in _binds:
		_config.set_value("binds", action, _binds[action])
	for key: StringName in DEFAULTS:
		_config.set_value("settings", key, _values[key])
	if _config.save(PATH) != OK:
		push_warning("Ayarlar kaydedilemedi.")


func _exit_tree() -> void:
	save()
