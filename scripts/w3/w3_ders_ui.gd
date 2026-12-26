class_name W3DersUI
extends CanvasLayer
## BULDOK'un dersi: Baki'nin penceresini kendi açar, anlattığı yeri kalemle çizer, form kartına oyuncuyu tıklatır.
## Satırlar W3Lines.LESSONS'tadır: "s@hedef|" salak hali, "l@hedef|" kilitli hali. Hedefi olmayan kilitli satır bütün ekranı kaplar.
## "kopya_ders" pencere açmaz: odadaki dosyayı ve yuvayı gösterir (_world_spot).
## Hedeflerin yeri w3_baki_ui.gd target()'ta, koşullu satırlar (!gift, !press, !worn) _useless()'tadır.

const Ink := preload("res://scripts/avci_ink.gd")
const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const LETTER := 0.02
const SCREEN := Rect2(0, 0, 640, 360)
const AMBER := Color("ffb52e")
const NUDGES: Array[String] = [
	"Orası değil! OKUN gösterdiği yer! Ok ne, onu da ben çizdim.", "Kart. Şu parlayan. Ben burnumla bastım, oldu.", "Yanlış yere bastın ama güzel bastın. Bir daha!",
]

var game: W3Game
var _view := Control.new()
var _queue: Array = []
var _line := ""
var _serious := false
var _aim := ""
var _act := ""
var _again := false
var _active := false
## Form giyildi, tanıtım kesmesinin bitmesi bekleniyor.
var _cutting := false
## Dünyayı gösteren ders: Baki penceresi açılmaz.
var _outside := false
var _age := 0.0
var _clock := 0.0
var _beep := 0
var _nudge := 0
var _punch := 0.0
var _enter := 0.0
var _spot := Rect2()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_view)
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_view)
	hide()


func _exit_tree() -> void:
	if _active:
		GameManager.guide_open = false


func busy() -> bool:
	return _active


## Dünyayı gösteren ders sürüyor: av ekranı da görünür kalır.
func shows_world() -> bool:
	return _active and _outside


func _ui() -> CanvasLayer:
	return game.get_node("Baki")


## Pencere açılınca anlatılacak ders; yoksa boş. Birden çok form açıldıysa yalnız sonuncusu anlatılır.
static func due(p: W3Progress) -> String:
	if "baki_ders" not in p.seen:
		return "baki_ders"
	var last := ""
	for id: String in W3Forms.LIST:
		if W3Lines.LESSONS.has("ders_" + id) and p.form_open(id):
			last = "ders_" + id
	return last if last not in p.seen else ""


## again: SİNEMA'dan yeniden izleme; kart giydirmez.
func play(id: String, again := false) -> void:
	if _active or not W3Lines.LESSONS.has(id):
		return
	var p := game.progress
	if not again:
		for old: String in W3Lines.LESSONS:
			if old not in p.seen and (old == id or id.begins_with("ders_") and p.form_open(old.trim_prefix("ders_"))):
				p.seen.append(old)
		p.save()
	_active = true
	_again = again
	_cutting = false
	_queue = (W3Lines.LESSONS[id] as Array).duplicate()
	_enter = 0.0
	_spot = Rect2()
	_outside = id == "kopya_ders"
	game.held = false
	if not _outside and not _ui().is_open():
		_ui().toggle()
	game.held = true
	GameManager.guide_open = true
	show()
	_next()


func _finish() -> void:
	_active = false
	_cutting = false
	_line = ""
	_queue.clear()
	GameManager.guide_open = false
	hide()
	if _again and not _outside and _ui().is_open():
		_ui().toggle()
	game.held = _ui().is_open() or not _ui()._cut.is_empty()


# Odadaki eşyanın ekrandaki yeri; odada değilse boş.
func _world_spot(aim: String) -> Rect2:
	if aim == "ram":
		return game.get_node("Hud").call("ram_area")
	if game.here == null or aim not in ["file", "slot"]:
		return Rect2()
	var data := game.here.data
	var at := Vector2(data.inward(W3Room.FILE_AT if aim == "file" else W3Room.SLOT_AT), data.floor_y() - W3Room.WALL_Y)
	return Rect2(at - game.view.position - Vector2(24, 28), Vector2(48, 56))


# ---------------------------------------------------------------- satırlar

# O anki duruma uymayan satır atlanır.
func _useless(act: String, aim: String) -> bool:
	var p := game.progress
	match act:
		"gift":
			return _again or p.form_open("istif")
		"press":
			return _again or p.form == aim.get_slice(":", 1) or game.boss != null
		"worn":
			return p.form.is_empty()
	return aim == "closed" and not _ui().target("closed").has_area()


func _next() -> void:
	_age = 0.0
	_beep = 0
	while not _queue.is_empty():
		var parts: PackedStringArray = (_queue.pop_front() as String).split("|", true, 1)
		var head := parts[0].split("@")
		var tags := head[0].split("!")
		_aim = head[1] if head.size() > 1 else ""
		_act = tags[1] if tags.size() > 1 else ""
		if _useless(_act, _aim):
			continue
		var serious := tags[0] == "l"
		if serious and not _serious or serious and _line.is_empty():
			_punch = 1.0
			game.audio.play("kilit")
		_serious = serious
		_line = W3Lines.fill(parts[1])
		if _act == "gift":
			game.progress.memories = maxf(game.progress.memories, W3Forms.LIST["istif"].need)
			game.progress.save()
		return
	_finish()


func _letters() -> int:
	return int(_age / LETTER)


func _talking() -> bool:
	return _letters() < _line.length()


func _process(delta: float) -> void:
	if not _active or get_tree().paused:
		return
	Ink.warm()
	_clock += delta
	var ui := _ui()
	if _cutting:
		visible = ui._cut.is_empty()
		if not visible:
			return
		_cutting = false
		game.held = true
		_enter = 0.0
		_next()
		return
	if _act == "press" and game.progress.form == _aim.get_slice(":", 1):
		_cutting = true
		hide()
		return
	_age += delta
	_enter = minf(1.0, _enter + delta * 3.5)
	_punch = maxf(0.0, _punch - delta * 2.2)
	if _talking() and _letters() / 4 != _beep:
		_beep = _letters() / 4
		if _serious:
			game.audio.play("buldok_0", randf_range(0.48, 0.56), 60, 2.0)
		else:
			game.audio.vary("buldok", randf_range(0.9, 1.2))
	var goal: Rect2 = _world_spot(_aim) if _outside else ui.target(_aim)
	if goal.has_area():
		if not _spot.has_area():
			_spot = Rect2(goal.get_center(), Vector2.ZERO)
		var pull := 1.0 - exp(-11.0 * delta)
		_spot = Rect2(_spot.position.lerp(goal.position, pull), _spot.size.lerp(goal.size, pull))
	else:
		_spot = Rect2()
	_view.queue_redraw()


func _input(event: InputEvent) -> void:
	if not _active or not visible or get_tree().paused or GameManager.is_admin_open:
		return
	var spot: Vector2 = (_view.make_input_local(event) as InputEventMouse).position if event is InputEventMouse else Vector2(-1, -1)
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if event is InputEventMouseButton and _act == "press" and _ui().target(_aim).has_point(spot):
		return
	if not event is InputEventMouseButton and not event is InputEventKey:
		return
	# Admin paneli F1 ile yine açılsın.
	if event is InputEventKey and event.keycode in [KEY_F1, KEY_F11]:
		return
	get_viewport().set_input_as_handled()
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		_finish()
	elif click and _skip_area().has_point(spot):
		_finish()
	elif click or event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"start"):
		if _talking():
			_age = _line.length() * LETTER + 0.01
		elif _act == "press":
			_line = NUDGES[_nudge % NUDGES.size()]
			_nudge += 1
			_age = 0.0
			_beep = 0
		else:
			_next()


# ---------------------------------------------------------------- çizim

func _skip_area() -> Rect2:
	return Rect2(574, 4, 60, 18)


# Hedefin üstüne basmasın: konuşma altta durur, hedef alttaysa yukarı çıkar; köpek hedefin karşı yanındadır.
func _low() -> bool:
	return not _spot.has_area() or _spot.get_center().y < 275.0


func _right() -> bool:
	return _spot.has_area() and _spot.size.x < 300.0 and _spot.get_center().x < 300.0


func _draw_view() -> void:
	if not _active or _line.is_empty():
		return
	if _serious and _aim.is_empty():
		_paint_full()
	else:
		_paint_shade()
		if _spot.has_area():
			_paint_marker(_spot.grow(4.0))
		_paint_talk()
	var area := _skip_area()
	_view.draw_rect(area, Color(0, 0, 0, 0.6))
	_view.draw_string(BOLD, area.position + Vector2(0, 13), "[ESC] GEÇ", HORIZONTAL_ALIGNMENT_CENTER, area.size.x, 9, RetroUI.TEXT_DIM)


# Hedefsiz ciddi satır: Buldok'un LOCK IN hali bütün ekranda.
func _paint_full() -> void:
	var k := _enter * _enter * (3.0 - 2.0 * _enter)
	_view.draw_rect(SCREEN, Color(0.03, 0.03, 0.07, 0.94))
	var at := Vector2(178.0 - 60.0 * (1.0 - k), 172)
	Ink.portrait(_view, at + _shake(), 1.0 + 0.25 * _punch * _punch, _mood(), _clock, Color(1, 1, 1, k))
	for y: float in [0.0, 334.0]:
		_view.draw_rect(Rect2(0, y, 640, 26), Color.BLACK)
	_view.draw_rect(Rect2(368, 118, 3, 118), AMBER)
	_view.draw_string(BOLD, Vector2(382, 130), "BULDOK", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, AMBER)
	_view.draw_multiline_string(BOLD, Vector2(382, 156), _line.left(_letters()), HORIZONTAL_ALIGNMENT_LEFT, 236, 16, -1, RetroUI.TEXT_LIGHT)
	if not _talking() and int(_clock * 2.5) % 2 == 0:
		_view.draw_string(BOLD, Vector2(560, 350), "devam  >", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.TEXT_DIM)


func _mood() -> String:
	return "konus" if _talking() else ("hirla" if _line.ends_with("!") else ("sus" if fmod(_clock, 5.3) < 0.7 else "kapali"))


func _shake() -> Vector2:
	return Vector2(randf_range(-4, 4), randf_range(-3, 3)) * _punch * _punch


# Hedef dışında her yer kararır.
func _paint_shade() -> void:
	var tint := Color(Color("050a18") if _serious else RetroUI.BG_CRT, (0.78 if _serious else 0.62) * _enter)
	if not _spot.has_area():
		_view.draw_rect(SCREEN, tint)
		return
	var hole := _spot.grow(4.0)
	_view.draw_rect(Rect2(0, 0, 640, hole.position.y), tint)
	_view.draw_rect(Rect2(0, hole.end.y, 640, 360 - hole.end.y), tint)
	_view.draw_rect(Rect2(0, hole.position.y, hole.position.x, hole.size.y), tint)
	_view.draw_rect(Rect2(hole.end.x, hole.position.y, 640 - hole.end.x, hole.size.y), tint)


# Kalemle çizilmiş halka; çizgi saniyede altı kez yeniden çekilir. Tıklanacak kartta ok da iner.
func _paint_marker(hole: Rect2) -> void:
	var beat := floorf(_clock * 6.0)
	var loop := PackedVector2Array()
	for i in 41:
		var a := -2.2 + i / 40.0 * TAU * 1.06
		var corner := Vector2(signf(cos(a)) * pow(absf(cos(a)), 0.4), signf(sin(a)) * pow(absf(sin(a)), 0.4))
		loop.append(hole.get_center() + corner * (hole.size * 0.5 + Vector2(4, 4) + Vector2.ONE * (1.2 * sin(i * 2.1 + beat * 1.7) + i * 0.05)))
	var ink := AMBER if _serious else RetroUI.PEN_RED
	_view.draw_polyline(loop, RetroUI.STICKER, 5.5)
	_view.draw_polyline(loop, ink, 3.0)
	if _act != "press":
		return
	var tip := Vector2(hole.get_center().x, hole.position.y - 6.0 - 4.0 * absf(sin(_clock * 6.0)))
	for pen: Array in [[RetroUI.STICKER, 8.0], [ink, 4.5]]:
		_view.draw_line(tip - Vector2(0, 32), tip, pen[0], pen[1])
		for side: float in [-1.0, 1.0]:
			_view.draw_line(tip, tip + Vector2(side * 10.0, -11), pen[0], pen[1])


func _paint_talk() -> void:
	var right := _right()
	var low := _low()
	var slide := 120.0 * pow(1.0 - _enter, 2.0)
	var at := Vector2(576 if right else 64, (306.0 + slide) if low else (62.0 - slide))
	var full := BOLD.get_multiline_string_size(_line, HORIZONTAL_ALIGNMENT_LEFT, 430, 13)
	var area := Rect2(Vector2(74 if right else 128, 0), Vector2(438, full.y + 30))
	area.position.y = (348.0 - area.size.y) if low else 14.0
	if _serious:
		_view.draw_circle(at + _shake(), 60, RetroUI.INK_BLACK)
		_view.draw_circle(at + _shake(), 57, Color("3a2a12"))
		_view.draw_circle(at + Vector2(4, -2), 46, Color("6b4a16"))
		Ink.portrait(_view, at + _shake(), 0.42 * (1.0 + 0.4 * _punch * _punch), _mood(), _clock)
	else:
		var mug := 0
		if _talking():
			mug = 3 if int(_clock * 9.0) % 2 == 0 else (4 if _line.contains("!") else 0)
		elif fmod(_clock, 3.1) < 0.12:
			mug = 2
		_view.draw_set_transform(at + Vector2(0, 1.5 * sin(_clock * 3.0)), 0.03 * sin(_clock * 2.3) + (0.03 * sin(_clock * 26.0) if _talking() else 0.0), Vector2(-1.0 if right else 1.0, 1.0))
		W3Art.stamp(_view, "buldok", mug, Vector2.ZERO)
		_view.draw_set_transform(Vector2.ZERO)
	_view.draw_rect(Rect2(area.position + Vector2(3, 3), area.size), Color(0, 0, 0, 0.4))
	_view.draw_rect(area.grow(2), AMBER if _serious else RetroUI.INK_BLACK)
	_view.draw_rect(area, RetroUI.BG_CRT if _serious else RetroUI.STICKER)
	_view.draw_string(BOLD, area.position + Vector2(8, 13), "BULDOK", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, AMBER if _serious else RetroUI.PEN_RED)
	_view.draw_multiline_string(BOLD, area.position + Vector2(8, 29), _line.left(_letters()), HORIZONTAL_ALIGNMENT_LEFT, 430, 13, -1, RetroUI.TEXT_LIGHT if _serious else RetroUI.TEXT_DARK)
	if not _talking() and int(_clock * 2.5) % 2 == 0:
		_view.draw_string(BOLD, area.position + Vector2(area.size.x - 128, 13), "KARTA TIKLA" if _act == "press" else "tıkla, devam  >", HORIZONTAL_ALIGNMENT_RIGHT, 120, 9, RetroUI.PEN_RED if _act == "press" else (RetroUI.TEXT_DIM if _serious else RetroUI.PENCIL))
