extends CanvasLayer
## Bittekin'in açık pencerelerin üstüne binen konuşması: kutu, harf harf yazı, lock in, GEÇ.
## Run başındaki tanışma (bittekin_meet.gd) ve elle gösteren rehber (bittekin_tour.gd) bundan türer.
## Satır biçimi bittekin_lines.gd'dedir: ruh@hedef!iş|yazı

signal finished()

const Lines := preload("res://scripts/bittekin_lines.gd")
const Flashback := preload("res://scripts/bittekin_flashback.gd")
const Ink := preload("res://scripts/bittekin_ink.gd")
const Art := preload("res://scripts/pixel_art.gd")
const Mug := BittekinArt.Mug
const SPEED := 48.0
const SCREEN := Rect2(0, 0, 640, 360)
const TEXT_ROOM := Vector2(318, 62)


## Bütün tıklamaları tutar; yalnızca deliğe denk gelen altındaki pencereye geçer.
class Veil extends Control:
	var hole := Rect2()

	func _has_point(point: Vector2) -> bool:
		return not hole.has_point(point)


var active := false
var _view := Veil.new()
var _panel := Panel.new()
var _bar: Control
var _text := Label.new()
var _next := Button.new()
var _skip := Button.new()
var _film: Flashback = Flashback.new()
var _queue: Array = []
var _mood := "s"
var _aim := ""
var _act := ""
var _clock := 0.0
## Satırın yaşı.
var _age := 0.0
var _shown := 0.0
var _blip := 0
var _locking := 0.0
var _relapse := 0.0
var _shake := 0.0


func _ready() -> void:
	layer = 97
	hide()
	_view.size = SCREEN.size
	_view.mouse_filter = Control.MOUSE_FILTER_STOP
	_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_view.draw.connect(_draw_view)
	_view.gui_input.connect(_on_view_input)
	add_child(_view)
	_panel.size = Vector2(338, 108)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.add_child(_panel)
	RetroUI.apply_panel(_panel, RetroUI.make_window_style())
	_bar = RetroUI.dress_window(_panel, "BİTTEKİN  /  MASTER OF BITS")
	_text.position = Vector2(10, 18)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text.add_theme_font_size_override("font_size", 12)
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_text)
	_text.size = TEXT_ROOM
	for item: Array in [[_skip, Rect2(10, 83, 54, 19), "GEÇ", skip], [_next, Rect2(204, 83, 124, 19), "", advance]]:
		var button: Button = item[0]
		RetroUI.apply_button(button)
		button.add_theme_font_size_override("font_size", 10)
		button.text = item[2]
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(item[3])
		button.position = (item[1] as Rect2).position
		_panel.add_child(button)
		button.size = (item[1] as Rect2).size
	RetroUI.apply_button(_next, RetroUI.ACCENT_GREEN)
	_view.add_child(_film)
	_film.finished.connect(_step)
	GameManager.progress_restored.connect(stop)


func _exit_tree() -> void:
	stop()


func begin(lines: Array) -> void:
	stop()
	active = true
	_queue = lines.duplicate()
	_mood = "s"
	_aim = ""
	_act = ""
	_age = 0.0
	_text.text = ""
	_panel.hide()
	GameManager.guide_open = true
	show()


## Haber vermeden keser.
func stop() -> void:
	if not active:
		return
	active = false
	_film.stop()
	_queue.clear()
	_view.hole = Rect2()
	_view.position = Vector2.ZERO
	GameManager.guide_open = false
	_clean()
	hide()


func skip() -> void:
	if active:
		stop()
		finished.emit()


## Yazı sürüyorsa tamamlar, bittiyse sıradaki satıra geçer.
func advance() -> void:
	if not active or not _may_advance():
		return
	if _film.playing:
		_film.skip()
	elif _locking > 0.0:
		_locking = 0.0
	elif _text.visible_characters >= 0:
		_text.visible_characters = -1
	else:
		_step()


func _step() -> void:
	if not active:
		return
	if _queue.is_empty():
		_finale()
		return
	var line := Lines.cut(_queue.pop_front())
	_age = 0.0
	_view.hole = Rect2()
	if line.mood.begins_with("f:"):
		_panel.hide()
		_film.play(line.mood.substr(2))
		return
	if line.mood == "l" and _mood != "l":
		_locking = 0.7
		_voice("lock")
	elif line.mood == "s" and _mood == "l":
		_relapse = 0.5
		_voice("relapse")
	_mood = line.mood
	_aim = line.aim
	_act = line.act
	_text.text = _fill(line.text)
	_text.visible_characters = 0
	_shown = 0.0
	_blip = 0
	var serious := _mood == "l"
	RetroUI.apply_panel(_panel, RetroUI.make_window_style(serious))
	_text.add_theme_color_override("font_color", Color("cfefff") if serious else RetroUI.TEXT_DARK)
	_next.text = "TAMAM LAN" if _queue.is_empty() else ("DEVAM ET" if serious else "HE HE DEVAM")
	_next.show()
	_panel.show()
	_on_line()
	_panel.position = _layout()


# ---------------------------------------------------------------- türeyenlerin doldurduğu yerler

## Satır başlarken: hedefi bul, pencereyi aç.
func _on_line() -> void:
	pass


## Kutunun sol üst köşesi.
func _layout() -> Vector2:
	return Vector2(290, 232)


func _may_advance() -> bool:
	return true


## Son satırdan sonra.
func _finale() -> void:
	skip()


## stop() içinde: açık kalan her şey yerine konur.
func _clean() -> void:
	pass


func _fill(text: String) -> String:
	return Lines.fill(text)


func _tick(_delta: float) -> void:
	pass


func _paint() -> void:
	pass


# ---------------------------------------------------------------- ortak

func _voice(kind: String) -> void:
	if kind == "relapse":
		AudioManager.play_overcharge()
	else:
		AudioManager.play_guide(kind)


## Oyuncunun o anki imleci.
func _cursor_texture() -> Texture2D:
	var skin := SkinCatalog.worn("cursor")
	return SkinCatalog.icon(skin) if skin != null else Art.texture(GameManager.get_equipped_glove().sprite_path)


func _mug() -> int:
	if _text.visible_characters >= 0 and _panel.visible:
		return BittekinArt.chatter(_mood, _clock)
	return Mug.LOCK if _mood == "l" else BittekinArt.idle(_clock)


func _breath() -> Vector2:
	return Vector2(1.0 + 0.012 * sin(_clock * 3.0), 1.0 - 0.02 * sin(_clock * 3.0))


func _bump(force: float) -> void:
	_shake = maxf(_shake, force)


func _process(delta: float) -> void:
	if not active:
		return
	_clock += delta
	_age += delta
	_relapse = maxf(0.0, _relapse - delta)
	_shake = maxf(0.0, _shake - delta * 26.0)
	_view.position = Vector2.ZERO
	if _shake > 0.0 and SettingsManager.get_value(&"shake"):
		_view.position = Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake)).round()
	_tick(delta)
	if not active:
		return
	_view.queue_redraw()
	if _film.playing:
		return
	_locking = maxf(0.0, _locking - delta)
	if not _panel.visible or _locking > 0.35 or _text.visible_characters < 0:
		return
	_shown += delta * SPEED * (0.8 if _mood == "l" else 1.0)
	_text.visible_characters = int(_shown)
	if int(_shown / 4.0) != _blip:
		_blip = int(_shown / 4.0)
		_voice("serious" if _mood == "l" else "goof")
	if _text.visible_characters >= _text.text.length():
		_text.visible_characters = -1


# Admin tuşları kendi pencerelerine gider; ESC geçer, geri kalanı ilerletir.
func _input(event: InputEvent) -> void:
	if not active or not event is InputEventKey or event.keycode in [KEY_F1, KEY_F2] or get_tree().paused:
		return
	get_viewport().set_input_as_handled()
	if not event.pressed or event.echo:
		return
	if event.is_action(&"ui_cancel") or event.is_action(&"pause"):
		skip()
	elif event.keycode in [KEY_SPACE, KEY_ENTER] or event.is_action(&"start"):
		advance()


func _on_view_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		advance()


func _draw_view() -> void:
	if active and not _film.playing:
		_paint()


## Ciddi halin mürekkep madalyonu.
func _paint_medal(at: Vector2, radius: float) -> void:
	var punch := pow(clampf(_locking / 0.7, 0.0, 1.0), 2.0)
	var zoom := radius / 131.0
	var spot := at + Vector2(randf_range(-4, 4), randf_range(-3, 3)) * punch
	_view.draw_circle(spot, radius + 4.0, RetroUI.INK_BLACK)
	_view.draw_circle(spot, radius + 2.0 * sin(_clock * 3.0) * zoom, Color("17405e"))
	_view.draw_circle(spot + Vector2(10, -4) * zoom, radius * 0.8, Color("2a6d92"))
	Ink.rays(_view, spot, radius * 0.95, Color(0.7, 0.93, 1.0, 0.2), 30, _clock)
	var talking := _text.visible_characters >= 0
	Ink.portrait(_view, spot, zoom * (1.0 + 0.4 * punch), ("nefret" if "!" in _text.text else "konus") if talking and fmod(_clock, 0.24) > 0.12 else "kapali", _clock)
	Ink.glint(_view, spot, zoom, maxf(punch, maxf(0.0, 1.0 - absf(fmod(_clock, 3.4) - 0.3) * 5.0)))
