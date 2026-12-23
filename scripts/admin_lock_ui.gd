extends "res://scripts/menu_ui.gd"
## ESC'nin altındaki tuş: kod penceresi. Doğru kod F1 ve F2 panellerini oyun kapanana kadar açar.
## Kodun kendisi projede yazmaz, yalnızca özeti vardır. Değiştirmek için: python -X utf8 tools/set_admin_code.py

# Bu iki satırı tools/set_admin_code.py yazar.
const SALT := "a96b7e519632faef8e35837c6bebb3ad"
const CODE_HASH := "72f05ad5168f472bfb96e894051a4d2963d6349ab72101ffd43699cf06781921"
const ROUNDS := 20000
const MAX_LENGTH := 32

## Godot editöründen çalıştırınca kod gerekmez; dışa aktarılan her sürüm (debug dahil) kilitli başlar.
static var unlocked := OS.has_feature("editor")

var _typed := ""
var _field: Label
var _status: Label


func _ready() -> void:
	layer = 111
	# Ana menü ve ayarlar ağacı duraklatır; kod orada da girilebilsin.
	process_mode = PROCESS_MODE_ALWAYS
	hide()
	var shade := ColorRect.new()
	shade.color = Color(RetroUI.BG_CRT, 0.7)
	_place(shade, Rect2(0, 0, 640, 360))
	var bar := RetroUI.dress_window(_panel(Rect2(200, 126, 240, 104), RetroUI.make_window_style()), "KOD", true)
	RetroUI.close_button(bar).pressed.connect(close)
	_panel(Rect2(214, 152, 212, 30), RetroUI.make_inset_style())
	_field = _label("", Rect2(220, 152, 200, 30), 14, PAPER)
	_field.clip_text = true
	_status = _label("", Rect2(214, 190, 212, 28), 10, INK)


# Pencere açıkken bütün tuşları yutar ki yazarken yetenek ağacı, öfke gibi kısayollar çalışmasın.
func _input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	# physical_keycode: klavye dili ne olursa olsun ESC'nin altındaki tuş.
	var is_toggle: bool = event.physical_keycode == KEY_QUOTELEFT
	if not visible:
		if is_toggle and event.pressed and not event.echo and not GameManager.is_admin_open:
			get_viewport().set_input_as_handled()
			_open()
		return
	if unlocked and event.pressed and event.keycode in [KEY_F1, KEY_F2]:
		close()
		return
	get_viewport().set_input_as_handled()
	if not event.pressed:
		return
	if event.keycode == KEY_BACKSPACE:
		_typed = _typed.left(-1)
	elif event.echo:
		return
	elif is_toggle or event.keycode == KEY_ESCAPE:
		close()
		return
	elif event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
		_submit()
		return
	elif event.unicode > 32 and _typed.length() < MAX_LENGTH:
		_typed += char(event.unicode)
	_show_typed()


func _exit_tree() -> void:
	if visible:
		GameManager.is_admin_open = false


func _open() -> void:
	_typed = ""
	_show_typed()
	_say("Kodu yaz, ENTER'a bas.", INK)
	show()
	GameManager.is_admin_open = true
	AudioManager.play_ui(&"open")


func close() -> void:
	hide()
	GameManager.is_admin_open = false
	AudioManager.play_ui(&"close")


func _submit() -> void:
	var correct := not CODE_HASH.is_empty() and _digest(_typed) == CODE_HASH
	_typed = ""
	_show_typed()
	if correct:
		unlocked = true
		_say("ACILDI!  F1: hile   F2: Bittekin", RetroUI.PEN_GREEN)
	else:
		_say("Yanlis kod.", RetroUI.PEN_RED)
	AudioManager.play_ui(&"on" if correct else &"locked")


func _show_typed() -> void:
	_field.text = "*".repeat(_typed.length())


func _say(words: String, tint: Color) -> void:
	_status.text = words
	_status.modulate = tint


# CAPS LOCK oyunda öfke tuşu olduğu için büyük/küçük harf fark etmez. set_admin_code.py ile aynı olmalı.
static func _digest(code: String) -> String:
	var result := code.replace("İ", "i").replace("ı", "i").to_lower()
	for i in ROUNDS:
		result = (SALT + result).sha256_text()
	return result
