class_name W3KatDersUI
extends CanvasLayer
## BULDOK kat dersini OYUN SÜRERKEN verir: üstte küçük bir şerit durur, oyuncu söyleneni yapınca sıradaki adıma geçer (sözler W3KatDers'te).
## Vardiyalı katları anlatmaz: onları W3GosterUI oynayarak gösterir. Burası Göl, Dev Madeni, Parkur ve Kuzular içindir.
## Takılan oyuncu bekletilmez: adım GIVE_UP saniyede kendiliğinden geçer. [H] dersi yeniden açar, açıkken adımı atlar.

const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const LETTER := 0.018
const GIVE_UP := 24.0
const HOLD := 0.35
const WIDE := 372.0

var game: W3Game
var _view := Control.new()
var _steps: Array[Dictionary] = []
var _at := 0
var _age := 0.0
var _held := 0.0
var _clock := 0.0
var _done := 0.0
var _beep := 0
var _id := ""
## İlk ders: bitince vardiya başlar. [H] ile açılan yalnız anlatır.
var _first := false
var _mark: Dictionary[String, float] = {}
var _slide := 0.0


func _ready() -> void:
	add_child(_view)
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_view)
	hide()
	game.happened.connect(_on_event)


func _on_event(event: StringName, detail: Dictionary) -> void:
	match event:
		&"lesson":
			start(detail.id, true)
		&"shop":
			if busy() and _now().when == "shop":
				_next()
		&"kat_out":
			stop()


func busy() -> bool:
	return not _steps.is_empty()


func start(id: String, first := false) -> void:
	if not W3KatDers.has(id):
		return
	_id = id
	_first = first
	_steps = W3KatDers.steps(id, not first)
	if not first:
		# Tekrar izlerken tezgâh için para beklenmez.
		_steps[-1].when = "oku"
	_at = -1
	show()
	_next()


func stop() -> void:
	_steps.clear()
	_slide = 0.0
	hide()


func _now() -> Dictionary:
	return _steps[_at]


func _next() -> void:
	_at += 1
	_age = 0.0
	_held = 0.0
	_done = 0.0
	_beep = 0
	if _at >= _steps.size():
		if "oyna_" + _id not in game.progress.seen:
			game.progress.seen.append("oyna_" + _id)
		stop()
		return
	_mark = game.vardiya.counts.duplicate()
	# Hareket dersi bitti, sıra ortak bilgilerde: vardiya artık başlayabilir, ders beklemez.
	if _first and _now().has("aim"):
		_first = false
		game.progress.seen.append("oyna_" + _id)
		game.vardiya.ready()


func _ripe() -> bool:
	var what: String = _now().when
	if what.begins_with("is:"):
		var job := what.trim_prefix("is:")
		return game.vardiya.counts.get(job, 0.0) > _mark.get(job, 0.0)
	match what:
		"feat":
			return game.vardiya.counts.get("", 0.0) > _mark.get("", 0.0)
		"tap":
			return Input.is_action_just_pressed(&"attack")
		"hold":
			return _held > HOLD
		"alt":
			return Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
		"move":
			return absf(Input.get_axis(&"w3_left", &"w3_right")) + absf(Input.get_axis(&"w3_up", &"w3_down")) > 0.5
		"jump":
			return Input.is_action_just_pressed(&"w3_jump")
		"dash":
			return Input.is_action_just_pressed(&"w3_dash")
		"fill":
			return Input.is_action_just_pressed(&"w3_fill")
		"digit":
			return range(KEY_1, KEY_9 + 1).any(func(key: int) -> bool: return Input.is_physical_key_pressed(key))
	return _age > _words().length() * 0.055 + 1.6


func _words() -> String:
	return W3Lines.fill(_now().text)


# Tezgâh adımı para yetene dek görünmez, oyunun üstünde durmaz.
func _waits() -> bool:
	if _now().when != "shop":
		return false
	var at := W3Progress.room_index(_id)
	return not W3Kats.board(_id).any(func(item: Dictionary) -> bool: return game.progress.row_shown(_id, item) and game.progress.row_cost(_id, item) <= game.progress.wallet[at])


func _process(delta: float) -> void:
	if game.kat != null and not game.held and Input.is_action_just_pressed(&"w3_help") and not game.kat is W3KatBoss:
		if busy():
			_next()
		else:
			start(game.kat.id)
	if not busy() or game.held or get_tree().paused or game.kat == null:
		_view.visible = false
		return
	var wait := _waits()
	_view.visible = not wait
	_clock += delta
	if wait:
		_slide = 0.0
		return
	_slide = minf(1.0, _slide + delta * 5.0)
	_age += delta
	if Input.is_action_pressed(&"attack"):
		_held += delta
	else:
		_held = 0.0
	var letters := int(_age / LETTER)
	if letters < _words().length() and letters / 5 != _beep:
		_beep = letters / 5
		game.audio.vary("buldok", randf_range(0.9, 1.2))
	if _done > 0.0:
		_done -= delta
		if _done <= 0.0:
			_next()
	elif _age > 0.8 and _ripe():
		_done = 0.45
		if _now().when != "oku":
			game.audio.play("al", 1.3, 60)
	elif _age > GIVE_UP and _now().when != "shop":
		_next()
	_view.queue_redraw()


func _draw_view() -> void:
	if not busy():
		return
	var out := 1.0 - pow(1.0 - _slide, 3.0)
	var words := _words()
	var tall := BOLD.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, WIDE - 16.0, 10).y
	var area := Rect2(320.0 - WIDE * 0.5 + 18.0, 27.0 - 60.0 * (1.0 - out), WIDE, tall + 9.0)
	var tint := RetroUI.ACCENT_GREEN if _done > 0.0 else RetroUI.STICKER
	_view.draw_rect(Rect2(area.position + Vector2(3, 3), area.size), Color(0, 0, 0, 0.35))
	_view.draw_rect(area.grow(2.0), RetroUI.INK_BLACK)
	_view.draw_rect(area, tint)
	_view.draw_multiline_string(BOLD, area.position + Vector2(8, 13), words.left(int(_age / LETTER)), HORIZONTAL_ALIGNMENT_LEFT, WIDE - 16.0, 10, -1, RetroUI.TEXT_DARK)
	var mug := 3 if int(_age / LETTER) < words.length() and int(_clock * 9.0) % 2 == 0 else (2 if fmod(_clock, 3.1) < 0.12 else 0)
	_view.draw_set_transform(area.position + Vector2(-22, 16), 0.04 * sin(_clock * 3.0), Vector2(0.5, 0.5))
	W3Art.stamp(_view, "buldok", mug, Vector2.ZERO)
	_view.draw_set_transform(Vector2.ZERO)
	for i in _steps.size():
		var dot := Vector2(area.position.x + 6.0 + i * 9.0, area.end.y + 6.0)
		_view.draw_circle(dot, 3.4, RetroUI.INK_BLACK)
		_view.draw_circle(dot, 2.2, RetroUI.ACCENT_GREEN if i < _at else (RetroUI.ACCENT_AMBER if i == _at else RetroUI.CHIP))
	var hint := "[%s] sonraki" % W3Lines.key_name("w3_help")
	var at := Vector2(area.end.x - BOLD.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x, area.end.y + 10.0)
	_view.draw_string_outline(BOLD, at, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 3, RetroUI.INK_BLACK)
	_view.draw_string(BOLD, at, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.TEXT_DIM)
	# Ortak şeritteki yeri kalem halkasıyla gösterir.
	var aim: String = _now().get("aim", "")
	if aim != "":
		var spot := Rect2(154, 1, 82, 18) if aim == "fis" else Rect2(480, 1, 106, 18)
		var pulse := 2.0 + 2.0 * absf(sin(_clock * 5.0))
		_view.draw_rect(spot.grow(pulse), RetroUI.PEN_RED, false, 2.0)
