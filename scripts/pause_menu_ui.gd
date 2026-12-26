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
var _cinema: Button
## Yalnız World 2'de: KATALOG (td_index_ui.gd).
var _index: Button
var _exit: Button
var _binds := preload("res://scripts/key_binds_ui.gd").new()
var _backs := preload("res://scripts/backdrop_ui.gd").new()
var _backs_button: Button
var _wipe: Button
var _ease: Button
var _ease_info: Label
var _keys: Button
var _confirm := Timer.new()
var _dialog := FileDialog.new()
var _choosing := false
var _from_main := false


func _ready() -> void:
	hide()
	main_menu.settings_requested.connect(open)
	GameManager.pause_requested.connect(open)
	var shade := ColorRect.new()
	shade.color = Color(RetroUI.BG_CRT, 0.93)
	_place(shade, Rect2(0,0,640,360))
	var window := _panel(Rect2(10,12,620,336), RetroUI.make_window_style())
	var bar := RetroUI.dress_window(window, "AYARLAR", true)
	RetroUI.close_button(bar).pressed.connect(close)
	_title = _label("DURAKLATILDI", Rect2(320,15,288,14), 9, RetroUI.PEN_GOLD)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for x in [20, 324]:
		_panel(Rect2(x,38,296,254), RetroUI.make_group_style())
	_panel(Rect2(332,72,280,142), RetroUI.make_inset_style())
	_label("GENEL", Rect2(36,46,264,22), 13, INK, false)
	_toggle(&"fullscreen", "Tam Ekran", 67)
	_slider(&"master", "Ana Ses (Master)", 92)
	_slider(&"sfx", "SFX Ses", 117)
	_slider(&"music", "Muzik", 142)
	_toggle(&"shake", "Ekran Sarsintisi", 167)
	_toggle(&"flash", "Ekran Flaslari", 192)
	_keys = _button("TUS ATAMALARI", Rect2(36,217,129,26), _binds.open, AMBER, 11)
	_backs_button = _button("ARKAPLANLAR", Rect2(171,217,129,26), _backs.open, GREEN, 11)
	_ease_info = _label("", Rect2(28,245,280,13), 9, INK)
	_ease = _button("", Rect2(28,259,280,28), _cycle_ease)
	add_child(_binds)
	add_child(_backs)
	_label("VURUS SESI", Rect2(340,46,264,22), 13, INK, false)
	_button("<", Rect2(340,82,36,32), _cycle.bind(-1))
	_preset = _label("", Rect2(378,82,188,32), 15, GREEN)
	_button(">", Rect2(568,82,36,32), _cycle.bind(1))
	_button("PC'DEN SES YUKLE (<=2sn)", Rect2(340,122,264,33), _choose, AMBER)
	_status = _label("", Rect2(340,160,264,48), 11, RetroUI.TEXT_DIM)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.clip_text = true
	_button("TEST ET", Rect2(332,221,136,29), AudioManager.play_hit_preview, GREEN)
	_button("VARSAYILANA DON", Rect2(476,221,136,29), _default)
	_wipe = _button("", Rect2(332,256,280,28), _request_wipe)
	add_child(_confirm)
	_confirm.one_shot = true
	_confirm.ignore_time_scale = true
	_confirm.timeout.connect(_cancel_wipe)
	_resume = _button("DEVAM ET [ESC]", Rect2(20,302,146,36), close, GREEN)
	_cinema = _button("SINEMA", Rect2(172,302,96,36), _open_cinema, AMBER)
	_cinema.tooltip_text = "Filmleri ve anlatilanlari bir daha izle"
	_home = _button("ANA MENUYE DON", Rect2(274,302,170,36), _return_home)
	_index = _button("KATALOG", Rect2(218,302,88,36), _open_index, AMBER)
	_exit = _button("OYUNDAN CIK", Rect2(450,302,170,36), _quit)
	_dialog.title = "Vurus sesi sec"
	_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_dialog.filters = PackedStringArray(["*.wav,*.ogg,*.mp3 ; WAV, OGG, MP3"])
	_dialog.exclusive = true
	_dialog.display_mode = FileDialog.DISPLAY_LIST
	_dialog.theme = RetroUI.make_dialog_theme()
	_dialog.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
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
	_label(caption, Rect2(36,y,178,23), 12, INK, false)
	_toggles[key] = _button("", Rect2(230,y,70,23), func() -> void:
		SettingsManager.set_value(key, not SettingsManager.get_value(key))
		_sync_toggle(key)
		AudioManager.play_ui(&"on" if SettingsManager.get_value(key) else &"off")
	)


func _sync_toggle(key: StringName) -> void:
	var enabled: bool = SettingsManager.get_value(key)
	_toggles[key].text = "ON" if enabled else "OFF"
	RetroUI.apply_button(_toggles[key], GREEN if enabled else PLAIN)


func _slider(key: StringName, caption: String, y: int) -> void:
	_label(caption, Rect2(36,y,112,23), 12, INK, false)
	var slider := HSlider.new()
	slider.max_value = 100
	slider.step = 1
	RetroUI.apply_slider(slider)
	_place(slider, Rect2(150,y,107,23))
	_sliders[key] = slider
	_percent[key] = _label("", Rect2(259,y,43,23), 11, INK)
	slider.value_changed.connect(func(value: float) -> void:
		SettingsManager.set_value(key, value / 100.0)
		_percent[key].text = "%%%d" % value
		if key != &"music":
			AudioManager.play_ui(&"slide")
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
	_status.modulate = RetroUI.TEXT_DIM
	_status.text = "WAV  /  OGG  /  MP3"
	if AudioManager.custom_duration() > 0.0:
		var file := SettingsManager.custom_file_name
		var short_name := file if file.length() <= 28 else file.left(19) + "..." + file.right(6)
		_status.text = "%s\n%.2f sn" % [short_name, AudioManager.custom_duration()]
	elif sound == "custom":
		_status.text = "Ozel ses yok. Varsayilan ses kullaniliyor."


# Boss'a yenildikce acilan, dalga gecen kolayliklar.
func _sync_ease() -> void:
	var g := GameManager
	var level := g.boss_ease
	# Hak edilene kadar varligi bile belli olmaz.
	var earned := g.boss_ease_unlocked > 0
	_ease.visible = earned
	_ease_info.visible = earned
	_keys.position.y = 217.0 if earned else 232.0
	_keys.size.y = 26.0 if earned else 34.0
	_backs_button.position.y = _keys.position.y
	_backs_button.size.y = _keys.size.y
	_backs_button.visible = _backs.is_open_to_player()
	_keys.size.x = 129.0 if _backs_button.visible else 264.0
	_ease.text = g.EASE_NAMES[level]
	_ease.add_theme_font_size_override("font_size", 12 if level < 2 else 9)
	_ease.disabled = g.run_state == g.RunState.ACTIVE
	RetroUI.apply_button(_ease, [PLAIN, AMBER, RED][level])
	if level == 0:
		_ease_info.text = "BOSS ZORLUGU  (basinca kolaylasir, gururun kirilir)"
	else:
		_ease_info.text = "BOSS ZORLUGU  (Boss cani -%%%d, yedigin hasar -%%%d)" % [roundi(100 * (1 - g.EASE_HP[level])), roundi(100 * (1 - g.EASE_DAMAGE[level]))]


func _cycle_ease() -> void:
	GameManager.set_boss_ease((GameManager.boss_ease + 1) % (GameManager.boss_ease_unlocked + 1))
	_sync_ease()


# Tur ortasinda kayit silinmez.
func _cancel_wipe() -> void:
	_confirm.stop()
	_wipe.text = "KAYDI SIFIRLA"
	_wipe.disabled = GameManager.run_state == GameManager.RunState.ACTIVE
	RetroUI.apply_button(_wipe)


func _request_wipe() -> void:
	if _confirm.is_stopped():
		_wipe.text = "EMIN MISIN? HER SEY SILINIR"
		RetroUI.apply_button(_wipe, RED)
		_confirm.start(3.0)
		return
	_cancel_wipe()
	GameManager.reset_save()
	_sync_ease()
	_wipe.text = "KAYIT SIFIRLANDI"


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
		_status.modulate = RED.lightened(0.25)
		_status.text = result.error


func _unhandled_input(event: InputEvent) -> void:
	if not (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")) or _choosing:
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
	elif GameManager.is_slopdex_open:
		GameManager.is_skill_tree_open = true
	else:
		open()


func open() -> void:
	if visible:
		return
	Engine.time_scale = 1.0
	AudioManager.play_ui(&"open")
	prev_paused = get_tree().paused
	get_tree().paused = true
	_from_main = main_menu.visible
	if _from_main:
		main_menu.hide()
	_title.text = "AYARLAR" if _from_main else "DURAKLATILDI   /   AYARLAR"
	_resume.text = "GERI [ESC]" if _from_main else "DEVAM ET [ESC]"
	_home.visible = not _from_main
	_cinema.visible = not _from_main
	_resume.size.x = 424 if _from_main else 146
	_index.visible = not _from_main and get_parent().has_node("TdIndexUI")
	if _index.visible:
		_resume.size.x = 116
		_cinema.position.x = 142
		_cinema.size.x = 70
		_home.position.x = 312
		_home.size.x = 150
		_exit.position.x = 468
		_exit.size.x = 152
	for key: StringName in _toggles:
		_sync_toggle(key)
	for key: StringName in _sliders:
		var volume := roundi(float(SettingsManager.get_value(key)) * 100)
		_sliders[key].set_value_no_signal(volume)
		_percent[key].text = "%%%d" % volume
	_sync_sound()
	_cancel_wipe()
	_sync_ease()
	show()


func close() -> void:
	if visible:
		AudioManager.play_ui(&"close")
	hide()
	_binds.close()
	_backs.close()
	if _from_main:
		main_menu.show()
	AudioManager.stop_hit_preview()
	SettingsManager.save()
	get_tree().paused = prev_paused


# Görülen filmler ve anlatılanlar (replay_ui.gd).
func _open_cinema() -> void:
	close()
	get_parent().get_node("ReplayUI").open()


func _open_index() -> void:
	close()
	get_parent().get_node("TdIndexUI").open()


func _return_home() -> void:
	close()
	if GameManager.is_gameplay_active():
		GameManager.end_run("menu")
	main_menu.open()


func _quit() -> void:
	SettingsManager.save()
	get_tree().quit()
