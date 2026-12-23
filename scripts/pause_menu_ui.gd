extends "res://scripts/menu_ui.gd"

const TITLES := ["Varsayilan", "Modem 56k", "Mekanik", "CRT", "8-Bit Lazer", "Ozel Ses"]
@export var main_menu: CanvasLayer
@export var cursor: CanvasLayer
@export var admin: CanvasLayer
@export var case_menu: CanvasLayer

var prev_paused := false
var _toggles: Dictionary[StringName, Button] = {}
var _sliders: Dictionary[StringName, HSlider] = {}
var _percent: Dictionary[StringName, Label] = {}
var _title: Label
var _preset: Label
var _status: Label
var _resume: Button
var _home: Button
var _dialog := FileDialog.new()
var _choosing := false
var _from_main := false


func _ready() -> void:
	hide()
	main_menu.settings_requested.connect(open)
	GameManager.pause_requested.connect(open)
	var shade := ColorRect.new()
	shade.color = Color("050913ed")
	_place(shade, Rect2(0,0,640,360))
	_title = _label("DURAKLATILDI", Rect2(22,6,596,35), 19, MINT)
	for x in [20, 324]:
		var card := Panel.new()
		card.add_theme_stylebox_override("panel", UI.frame(Color("101c2f"), EDGE))
		_place(card, Rect2(x,46,296,246))
	_label("GENEL", Rect2(36,54,264,22), 13, BLUE, false)
	_toggle(&"fullscreen", "Tam Ekran", 82)
	_slider(&"master", "Ana Ses (Master)", 117)
	_slider(&"sfx", "SFX Ses", 150)
	_toggle(&"shake", "Ekran Sarsintisi", 184)
	_toggle(&"flash", "Ekran Flaslari", 218)
	_toggle(&"quick_case", "Kasa Hizli Ac", 252)
	_label("VURUS SESI", Rect2(340,54,264,22), 13, BLUE, false)
	_button("<", Rect2(340,82,36,32), _cycle.bind(-1))
	_preset = _label("", Rect2(378,82,188,32), 15, MINT)
	_button(">", Rect2(568,82,36,32), _cycle.bind(1))
	_button("PC'DEN SES YUKLE (<=2sn)", Rect2(340,125,264,33), _choose, BLUE)
	_status = _label("", Rect2(340,163,264,50), 11, DIM)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.clip_text = true
	_button("TEST ET", Rect2(340,218,264,29), AudioManager.play_hit_preview, MINT)
	_button("VARSAYILANA DON", Rect2(340,253,264,27), _default)
	_resume = _button("DEVAM ET [ESC]", Rect2(20,305,194,36), close, MINT)
	_home = _button("ANA MENUYE DON", Rect2(223,305,194,36), _return_home)
	_button("OYUNDAN CIK", Rect2(426,305,194,36), _quit, RED)
	_dialog.title = "Vurus sesi sec"
	_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_dialog.filters = PackedStringArray(["*.wav,*.ogg,*.mp3 ; WAV, OGG, MP3"])
	_dialog.exclusive = true
	_dialog.display_mode = FileDialog.DISPLAY_LIST
	_dialog.theme = Theme.new()
	_dialog.theme.default_font_size = 12
	var music := OS.get_system_dir(OS.SYSTEM_DIR_MUSIC)
	if DirAccess.dir_exists_absolute(music):
		_dialog.current_dir = music
	_dialog.file_selected.connect(_selected)
	_dialog.canceled.connect(_finish_dialog)
	_dialog.close_requested.connect(_finish_dialog)
	add_child(_dialog)
	_dialog.get_ok_button().text = "Sec"
	_dialog.get_cancel_button().text = "Iptal"


func _toggle(key: StringName, caption: String, y: int) -> void:
	_label(caption, Rect2(36,y,178,26), 12, Color.WHITE, false)
	_toggles[key] = _button("", Rect2(230,y,70,26), func() -> void:
		SettingsManager.set_value(key, not SettingsManager.get_value(key))
		_sync_toggle(key)
	)


func _sync_toggle(key: StringName) -> void:
	var enabled: bool = SettingsManager.get_value(key)
	_toggles[key].text = "ON" if enabled else "OFF"
	_toggles[key].add_theme_color_override("font_color", MINT if enabled else DIM)


func _slider(key: StringName, caption: String, y: int) -> void:
	_label(caption, Rect2(36,y,112,26), 12, Color.WHITE, false)
	var slider := HSlider.new()
	slider.max_value = 100
	slider.step = 1
	_place(slider, Rect2(150,y,107,26))
	_sliders[key] = slider
	_percent[key] = _label("", Rect2(259,y,43,26), 11, MINT)
	slider.value_changed.connect(func(value: float) -> void:
		SettingsManager.set_value(key, value / 100.0)
		_percent[key].text = "%%%d" % value
	)


func _cycle(step: int) -> void:
	var current := SettingsManager.PRESETS.find(SettingsManager.get_value(&"hit_sfx_preset"))
	SettingsManager.set_value(&"hit_sfx_preset", SettingsManager.PRESETS[wrapi(current + step, 0, TITLES.size())])
	_sync_sound()


func _default() -> void:
	SettingsManager.set_value(&"hit_sfx_preset", "default")
	_sync_sound()


func _sync_sound() -> void:
	var sound: String = SettingsManager.get_value(&"hit_sfx_preset")
	_preset.text = TITLES[SettingsManager.PRESETS.find(sound)]
	_status.modulate = DIM
	_status.text = "WAV  /  OGG  /  MP3"
	if AudioManager.custom_duration() > 0.0:
		var file := SettingsManager.custom_file_name
		var short_name := file if file.length() <= 28 else file.left(19) + "..." + file.right(6)
		_status.text = "%s\n%.2f sn" % [short_name, AudioManager.custom_duration()]
	elif sound == "custom":
		_status.text = "Ozel ses yok. Varsayilan ses kullaniliyor."


func _choose() -> void:
	_choosing = true
	cursor.set_dialog_open(true)
	_dialog.popup_centered_clamped(Vector2i(600,320))


func _finish_dialog() -> void:
	_choosing = false
	cursor.set_dialog_open(false)


func _selected(path: String) -> void:
	_finish_dialog()
	var result := AudioManager.load_custom_hit_sfx(path)
	if result.ok:
		_sync_sound()
	else:
		_status.modulate = RED
		_status.text = result.error


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"ui_cancel") or _choosing:
		return
	get_viewport().set_input_as_handled()
	if visible:
		close()
	elif main_menu.visible:
		return
	elif admin.visible:
		admin.close()
	elif case_menu.visible:
		case_menu.close()
	elif GameManager.is_skill_tree_open:
		GameManager.is_skill_tree_open = false
	elif GameManager.is_slopdex_open:
		GameManager.is_slopdex_open = false
	else:
		open()


func open() -> void:
	if visible:
		return
	Engine.time_scale = 1.0
	prev_paused = get_tree().paused
	get_tree().paused = true
	_from_main = main_menu.visible
	if _from_main:
		main_menu.hide()
	_title.text = "AYARLAR" if _from_main else "DURAKLATILDI   /   AYARLAR"
	_resume.text = "GERI [ESC]" if _from_main else "DEVAM ET [ESC]"
	_home.visible = not _from_main
	_resume.size.x = 397 if _from_main else 194
	for key: StringName in _toggles:
		_sync_toggle(key)
	for key: StringName in _sliders:
		var volume := roundi(float(SettingsManager.get_value(key)) * 100)
		_sliders[key].set_value_no_signal(volume)
		_percent[key].text = "%%%d" % volume
	_sync_sound()
	show()


func close() -> void:
	hide()
	if _from_main:
		main_menu.show()
	AudioManager.stop_hit_preview()
	SettingsManager.save()
	get_tree().paused = prev_paused


func _return_home() -> void:
	close()
	if GameManager.is_gameplay_active():
		GameManager.end_run("menu")
	main_menu.open()


func _quit() -> void:
	SettingsManager.save()
	get_tree().quit()
