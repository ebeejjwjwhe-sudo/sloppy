extends "res://scripts/menu_ui.gd"
## Ayarlar menusunun tus atama penceresi. Atamalar SettingsManager'da durur.

const TITLES := {
	&"attack": "Vur / Parry (basili tut)", &"rage": "CAPS LOCK ofkesi", &"finish": "Turu bitir",
	&"start": "Yeni tur baslat", &"tree": "Yetenek agaci", &"slopdex": "Slopdex",
	&"case": "Kusturmatik", &"spray": "Basincli hava (Bolum 2)", &"pause": "Duraklat / Ayarlar (+ESC)", &"backdrop": "Siradaki arkaplan",
	&"isik": "Lamba (gece baskini)",
}
const HINT := "Degistirmek istedigin tusa tikla."

var _buttons: Dictionary[StringName, Button] = {}
var _status: Label
var _waiting := &""


func _ready() -> void:
	layer = 96
	hide()
	var shade := ColorRect.new()
	shade.color = Color(RetroUI.BG_CRT, 0.85)
	_place(shade, Rect2(0, 0, 640, 360))
	var window := _panel(Rect2(110, 24, 420, 312), RetroUI.make_window_style())
	var bar := RetroUI.dress_window(window, "TUŞ ATAMALARI", true)
	RetroUI.close_button(bar).pressed.connect(close)
	_panel(Rect2(120, 46, 400, 222), RetroUI.make_group_style())
	var y := 51
	for action: StringName in TITLES:
		_label(TITLES[action], Rect2(132, y, 220, 18), 12, INK, false)
		_buttons[action] = _button("", Rect2(358, y, 150, 18), _listen.bind(action))
		_buttons[action].focus_mode = Control.FOCUS_NONE
		y += 19
	_status = _label("", Rect2(120, 270, 400, 20), 11, INK)
	_button("VARSAYILANA DON", Rect2(120, 294, 194, 32), _defaults)
	_button("TAMAM", Rect2(326, 294, 194, 32), close, GREEN)


func open() -> void:
	_waiting = &""
	_status.text = HINT
	_refresh()
	show()
	AudioManager.play_ui(&"open")


func close() -> void:
	_waiting = &""
	if visible:
		AudioManager.play_ui(&"close")
	hide()
	SettingsManager.save()


func _defaults() -> void:
	SettingsManager.reset_binds()
	_waiting = &""
	_status.text = "Tuslar varsayilana dondu."
	_refresh()


func _refresh() -> void:
	for action in _buttons:
		_buttons[action].text = "BIR TUSA BAS..." if action == _waiting else SettingsManager.key_name(action)
		RetroUI.apply_button(_buttons[action], AMBER if action == _waiting else PLAIN)


func _listen(action: StringName) -> void:
	_waiting = action
	_status.text = "Yeni tusa ya da fare dugmesine bas. ESC: vazgec"
	_refresh()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if _waiting.is_empty():
		if event.is_action_pressed(&"ui_cancel"):
			get_viewport().set_input_as_handled()
			close()
		return
	var code := 0
	if event is InputEventKey:
		get_viewport().set_input_as_handled()
		if not event.pressed or event.echo:
			return
		code = event.keycode
	elif event is InputEventMouseButton and event.pressed:
		get_viewport().set_input_as_handled()
		code = -event.button_index
	else:
		return
	var action := _waiting
	_waiting = &""
	if code == KEY_ESCAPE and action != &"pause":
		_status.text = HINT
	else:
		var error := SettingsManager.bind(action, code)
		AudioManager.play_ui(&"on" if error.is_empty() else &"locked")
		_status.text = error if not error.is_empty() else "%s: %s" % [TITLES[action], SettingsManager.key_name(action)]
	_refresh()
