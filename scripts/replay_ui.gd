extends "res://scripts/menu_ui.gd"
## SİNEMA: görülmüş filmler bir daha izlenir, anlatıcının söyledikleri bir daha dinlenir. Üç dünyada da aynı penceredir.
## Duraklatma menüsünden ve yetenek ağacından açılır. Yalnızca oyuncunun gördükleri listelenir.

const Film := preload("res://scripts/baki_film.gd")
const Lines := preload("res://scripts/bittekin_lines.gd")
const Talk := preload("res://scripts/td/td_lines.gd")
const ROW := 25.0
const ROOM := Vector2(276, 226)

## Bu dünyanın anlatıcısı: başlık, görülmüş konuşmalar [[id, başlık]], yeniden oynatma ve sürüyor mu sorusu.
var host := "BİTTEKİN"
var talks: Callable
var replay: Callable
var busy: Callable
## World 1'de açılış filmi de listelenir.
var opening: CanvasLayer

var _film := Film.new()
var _shelves: Array[Control] = []
var _empty: Array[Label] = []
var _was_paused := false
## Konuşma bitince pencere geri gelir.
var _waiting := false
var _titles := {}


func _ready() -> void:
	name = "ReplayUI"
	layer = 96
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	var shade := ColorRect.new()
	shade.color = Color(RetroUI.BG_CRT, 0.93)
	_place(shade, Rect2(0, 0, 640, 360))
	var window := _panel(Rect2(12, 14, 616, 332), RetroUI.make_window_style())
	RetroUI.close_button(RetroUI.dress_window(window, "SİNEMA  /  BİR DAHA İZLE", true)).pressed.connect(close)
	for side in 2:
		var x := 22.0 + side * 300.0
		_label("FİLMLER" if side == 0 else host + " NE DEDİ", Rect2(x, 38, 296, 20), 13, INK)
		_panel(Rect2(x, 60, 296, 242), RetroUI.make_inset_style())
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		RetroUI.apply_scroll(scroll.get_v_scroll_bar())
		_place(scroll, Rect2(Vector2(x + 10, 68), ROOM))
		var shelf := Control.new()
		shelf.mouse_filter = Control.MOUSE_FILTER_PASS
		scroll.add_child(shelf)
		_shelves.append(shelf)
		_empty.append(_label("Daha hiçbir şey görmedin.\nÖnce bir yaşa, sonra anarsın.", Rect2(x, 60, 296, 242), 11, RetroUI.TEXT_DIM))
	_label("Bastığını oynatır, bitince buraya dönersin. Filmde TIK sıradaki plana geçer, ESC keser.", Rect2(22, 306, 596, 30), 10, INK)
	_film.mouse_filter = Control.MOUSE_FILTER_STOP
	_place(_film, Rect2(0, 0, 640, 360))
	_film.finished.connect(_film_over)
	_film.hide()


func _exit_tree() -> void:
	_film.stop()


## Görülmüş filmler: konuların içinden geçenler ve World 3'ün girişi.
static func seen_films() -> Array[String]:
	var found: Array[String] = []
	for book: Dictionary in [Lines.TOPICS, Talk.TOPICS]:
		for topic: String in book:
			if topic not in GameManager.guide_seen:
				continue
			for line: String in book[topic].lines:
				var film := line.trim_prefix("b:").get_slice("|", 0)
				if film.begins_with("f:") and film.substr(2) not in found:
					found.append(film.substr(2))
	if "w3_film" in GameManager.guide_seen:
		found.append("kapak")
	if "w3_birinci" in GameManager.guide_seen:
		found.append("birinci")
	if "w3_baki" in GameManager.guide_seen:
		found.append("baki")
	return found


func has_any() -> bool:
	return not seen_films().is_empty() or not (talks.call() as Array).is_empty()


func open() -> void:
	if visible:
		return
	_waiting = false
	_was_paused = get_tree().paused
	get_tree().paused = true
	AudioManager.play_ui(&"open")
	_fill()
	show()


func close() -> void:
	if not visible:
		return
	_film.stop()
	AudioManager.play_ui(&"close")
	hide()
	get_tree().paused = _was_paused


func _fill() -> void:
	for shelf in _shelves:
		for child in shelf.get_children():
			shelf.remove_child(child)
			child.queue_free()
	var films: Array = []
	if opening != null and "acilis" in GameManager.guide_seen:
		films.append(["", "AÇILIŞ FİLMİ"])
	for id in seen_films():
		films.append([id, _title(id)])
	_stack(0, films, _play_film)
	_stack(1, talks.call(), _play_talk)


func _title(id: String) -> String:
	if not _titles.has(id):
		var probe := Film.new()
		_titles[id] = probe._film_data(id).title
		probe.free()
	return _titles[id]


func _stack(side: int, items: Array, action: Callable) -> void:
	for i in items.size():
		var button := Button.new()
		button.text = items[i][1]
		button.clip_text = true
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.add_theme_font_size_override("font_size", 10)
		RetroUI.apply_button(button, AMBER if side == 0 else GREEN)
		button.pressed.connect(action.bind(items[i][0]))
		button.position = Vector2(1, 1 + i * ROW)
		_shelves[side].add_child(button)
		button.size = Vector2(ROOM.x - 14, ROW - 3)
	_shelves[side].custom_minimum_size = Vector2(0, items.size() * ROW + 2)
	_empty[side].visible = items.is_empty()


func _play_film(id: String) -> void:
	if id.is_empty():
		hide()
		opening.finished.connect(show, CONNECT_ONE_SHOT)
		opening.play()
		return
	_film.play(id)


func _film_over() -> void:
	AudioManager.play_ui(&"page")


# Konuşma oyunun içinde oynar: pencere kapanır, bitince geri açılır.
func _play_talk(id: String) -> void:
	hide()
	get_tree().paused = false
	_waiting = true
	replay.call(id)


func _process(_delta: float) -> void:
	if _waiting and not visible and not get_tree().paused and not busy.call():
		open()
		_was_paused = false


func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey:
		return
	get_viewport().set_input_as_handled()
	if not event.pressed or event.echo:
		return
	if event.is_action(&"ui_cancel") or event.is_action(&"pause"):
		if _film.playing:
			_film.stop()
		else:
			close()
	elif _film.playing and event.keycode in [KEY_SPACE, KEY_ENTER]:
		_film.skip()
