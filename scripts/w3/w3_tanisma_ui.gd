class_name W3TanismaUI
extends CanvasLayer
## Buldok'la ilk karşılaşma: köpek kutudan çıkanı yere mıhlar, koklar, BİTTEKİN'in kokusunu alıp geri sıçrar.
## Disket hayatında ilk kez konuşur (oyuncu tıklayarak sesini zorlar), araya "birinci" filmi girer (bridge_film.gd), sonra Buldok işi anlatır.
## Satırlar W3Lines.MEET'tedir: "kim!an|söz". Kim: b Buldok (kilitli), s Buldok (salak), t Buldok içinden, d Disket, i Disket içinden, x sözsüz an, f:film.
## "s@yer" ve "b@yer" defterdeki resmi ilerletir (_paint_page). Sözsüz anların süresi BEATS'tedir.

signal finished

const ID := "koku"
const Ink := preload("res://scripts/avci_ink.gd")
const Bit := preload("res://scripts/bittekin_ink.gd")
const Film := preload("res://scripts/baki_film.gd")
const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const SCREEN := Rect2(0, 0, 640, 360)
const AMBER := Color("ffb52e")
const BLUE := Color("8fc0ff")
const ICE := Color("8fe9ff")
const LETTER := 0.026
const DASH := 1.15
const LEAVE := 0.7
const BEATS: Dictionary[String, float] = {"cakis": 1.0, "kac": 1.15}
## Konuşma denemesi: her tıklamada bir parça daha çıkar.
const TRIES: Array[String] = ["...", "tık.", "vızzzt. tık tık.", "B... Bi...", "BİT... TEKİN."]
const LAST_TRY := 1.7
## Köpeğin duruşu: başın yeri ve boyu.
const STANCE: Dictionary[String, Array] = {
	"tut": [Vector2(206, 140), 0.98], "kokla": [Vector2(238, 146), 1.1], "derin": [Vector2(262, 152), 1.3],
	"kac": [Vector2(112, 150), 0.7], "uzak": [Vector2(122, 146), 0.76], "yakin": [Vector2(168, 142), 0.9],
}
## Defterdeki resmin sırası.
const PAGES: Array[String] = ["masa", "dosya", "kat", "para", "dip"]
const PAGE := Rect2(208, 24, 416, 238)
const PIECES: Array[String] = ["a_pati", "a_kulak_kork", "a_buldok:korku", "a_disket:korku", "a_disket:dur", "a_yuz:sus", "a_yuz:konus", "a_yuz:sok", "a_yuz:siper",
	"kilit_sac", "kilit_govde", "kilit:donuk", "tarak:altin", "tekin:dur", "pelerin:dur", "tekin:kes", "pelerin:kes", "s_kutu:arka", "s_kutu:on", "s_masaustu", "a_buldok:genc", "a_buldok:hirla", "bit:kork"]

var game: W3Game
var _view := Control.new()
var _film: Control
var _queue: Array = []
## kos: köpek masaüstünde koşar, sahne: konuşma, cik: dünyaya dönüş.
var _phase := ""
var _since := 0.0
var _who := ""
var _act := ""
var _line := ""
var _age := 0.0
var _clock := 0.0
var _beep := 0
var _punch := 0.0
var _try := 0
var _tried := 0.0
var _page := -1
var _page_age := 0.0
var _warm := 0
var _dog_at := Vector2(206, 140)
var _dog_zoom := 1.0
## 1 iken Disket yakın plandadır.
var _close := 0.0
var _paw := 1.0
var _home := Vector2.ZERO
var _sniffed := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_view)
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_view.draw.connect(_draw_view)
	hide()


func _exit_tree() -> void:
	if busy():
		AudioManager.stop_mood()
		GameManager.guide_open = false


func busy() -> bool:
	return _phase != ""


func play() -> void:
	if busy():
		return
	if ID not in game.progress.seen:
		game.progress.seen.append(ID)
		game.progress.save()
	_queue = W3Lines.MEET.duplicate()
	_since = 0.0
	_who = ""
	_act = "tut"
	_line = ""
	_page = -1
	_close = 0.0
	_paw = 1.0
	_dog_at = STANCE.tut[0]
	_dog_zoom = STANCE.tut[1]
	game.held = true
	GameManager.guide_open = true
	AudioManager.play_mood("dread")
	show()
	var dog := _dog()
	_home = dog.position if dog != null else Vector2.ZERO
	# SİNEMA'dan izlenirken oyuncu aşağıda olabilir: koşu atlanır.
	if dog != null and game.here == null and game.lane == null and game.kat == null and game.player.position.y < 1.0:
		_phase = "kos"
	else:
		_pounce()


func _dog() -> Sprite2D:
	return game.stage.surface.dog if game.stage != null else null


func _pounce() -> void:
	_phase = "sahne"
	_since = 0.0
	_punch = 1.0
	game.audio.play("hav", 0.72, 45, 3.0)
	game.audio.play("vur")
	game.audio.play("kilit")
	_next()


func _finish() -> void:
	if _phase == "cik" or not busy():
		return
	if is_instance_valid(_film):
		_film.stop()
		_film.queue_free()
		_film = null
	AudioManager.stop_mood()
	_line = ""
	_queue.clear()
	_phase = "cik"
	_since = 0.0


func _close_up() -> void:
	var dog := _dog()
	if dog != null and _home != Vector2.ZERO:
		dog.position = _home
	_phase = ""
	hide()
	game.held = false
	GameManager.guide_open = false
	finished.emit()


# ---------------------------------------------------------------- satırlar

func _next() -> void:
	if _queue.is_empty():
		_finish()
		return
	var parts: PackedStringArray = (_queue.pop_front() as String).split("|", true, 1)
	var before := _who
	_age = 0.0
	_beep = 0
	_sniffed = 0
	if parts[0].begins_with("f:"):
		_who = "f"
		_line = ""
		_show_film(parts[0].substr(2))
		return
	var place := parts[0].split("@")
	var tags := place[0].split("!")
	_who = tags[0]
	_act = tags[1] if tags.size() > 1 else ""
	_line = W3Lines.fill(parts[1])
	if place.size() > 1:
		if _page < 0:
			AudioManager.play_ui(&"page")
		var at := PAGES.find(place[1])
		if at != _page:
			_page = at
			_page_age = 0.0
	if _who == "s" and before != "s":
		_punch = 1.0
		AudioManager.stop_mood()
		game.audio.play("hav")
	elif _who == "b" and before == "s":
		_punch = 1.0
		game.audio.play("kilit")
	elif _who in ["d", "i"] and _act in ["sok", "coskun"]:
		_punch = 1.0
	match _act:
		"cakis":
			_punch = 1.0
			AudioManager.stop_mood()
			AudioManager.play_guide("lock")
			AudioManager.play_guide("shatter")
		"kac":
			_punch = 1.0
			game.audio.play("hav", 1.5, 45, 3.0)
			game.audio.play("tirnak", 1.0, 45, 5.0)
			AudioManager.play_mood("dread")
		"dene":
			_try = 0
			_tried = 0.0
			AudioManager.stop_mood()
		"bicak":
			_punch = 1.0
			AudioManager.play_guide("slash")


func _show_film(id: String) -> void:
	# SİNEMA'nın film rafına da düşer (replay_ui.gd).
	if "w3_" + id not in GameManager.guide_seen:
		GameManager.guide_seen.append("w3_" + id)
		GameManager.save_game()
	_film = Film.new()
	add_child(_film)
	_film.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_film.finished.connect(func() -> void:
		_film.queue_free()
		_film = null
		_next())
	_film.play(id)


func _letters() -> int:
	return int(_age / LETTER)


func _talking() -> bool:
	return _letters() < _line.length()


func _press() -> void:
	if _phase != "sahne" or _who == "f":
		return
	if _act == "dene":
		if _try < TRIES.size() and (_try == 0 or _tried > 0.3):
			_try += 1
			_tried = 0.0
			_punch = 0.35 + 0.65 * _try / TRIES.size()
			game.audio.play("dene_%d" % mini(_try - 1, 2) if _try < 4 else "disket_%d" % (_try % 3), 1.0 if _try < 5 else 1.15, 45, 3.0)
			if _try == TRIES.size():
				game.audio.play("karisim")
	elif BEATS.has(_act):
		return
	elif _talking():
		_age = _line.length() * LETTER + 0.01
	else:
		_next()


func _speak() -> void:
	var now := _letters() / 4
	if now == _beep or not _talking():
		return
	_beep = now
	match _who:
		"b":
			game.audio.play("buldok_0", randf_range(0.48, 0.56), 60, 2.0)
		"s":
			game.audio.vary("buldok", randf_range(0.9, 1.2))
		"d":
			game.audio.vary("disket", 1.12 if _act == "coskun" else 1.0)


func _process(delta: float) -> void:
	if not busy() or get_tree().paused:
		return
	delta = minf(delta, 0.05)
	_clock += delta
	_since += delta
	_punch = maxf(0.0, _punch - delta * 2.4)
	# İlk görünüşte takılmasın: parçalar kare kare kurulur.
	if not Ink.warm() and _warm < PIECES.size() * 2:
		Bit.piece(PIECES[_warm / 2], _warm % 2)
		_warm += 1
	match _phase:
		"kos":
			_run_dog()
		"cik":
			if _since >= LEAVE:
				_close_up()
				return
		"sahne":
			_step(delta)
	_view.queue_redraw()


# Köpek masaüstünün öbür ucundan koşup üstümüze atlar.
func _run_dog() -> void:
	var dog := _dog()
	var on := clampf((_since - 0.35) / (DASH - 0.35), 0.0, 1.0)
	var goal := game.player.position.x + 22.0
	dog.position = Vector2(lerpf(_home.x, goal, on * on), _home.y - 9.0 * absf(sin(on * 19.0)) - 26.0 * sin(PI * clampf((on - 0.78) / 0.22, 0.0, 1.0)))
	if on > 0.0 and int(_since * 9.0) != _beep:
		_beep = int(_since * 9.0)
		game.audio.play("tirnak", randf_range(1.0, 1.3))
	if _since >= DASH:
		game.jolt(7.0, 0.3)
		_pounce()


func _step(delta: float) -> void:
	_age += delta
	_page_age += delta
	if _who == "f":
		return
	_speak()
	_tried += delta
	if BEATS.has(_act) and _age >= BEATS[_act]:
		_next()
		return
	if _act == "dene" and _try == TRIES.size() and _tried > LAST_TRY:
		_next()
		return
	# Koku satırı yarıda kesilir: yüz kendiliğinden çakar.
	if _act == "derin" and _age > _line.length() * LETTER + 0.45:
		_next()
		return
	if _act in ["kokla", "derin"] and int(_age / 0.85) >= _sniffed and _sniffed < 4:
		_sniffed += 1
		game.audio.play("kokla", 0.9 if _act == "derin" else randf_range(0.98, 1.1))
	var stance: Array = STANCE.get(_act, STANCE.uzak if _paw < 0.5 and _dog_at.x < 150.0 else STANCE.yakin)
	if _who in ["d", "i"]:
		stance = [_dog_at, _dog_zoom]
	var pull := 1.0 - exp(-(16.0 if _act == "kac" else 5.0) * delta)
	_dog_at = _dog_at.lerp(stance[0], pull)
	_dog_zoom = lerpf(_dog_zoom, stance[1], pull)
	_paw = move_toward(_paw, 1.0 if _act in ["tut", "kokla", "derin"] else 0.0, delta * 6.0)
	_close = move_toward(_close, 1.0 if _who in ["d", "i"] else 0.0, delta * 5.0)


func _input(event: InputEvent) -> void:
	if not busy() or get_tree().paused or GameManager.is_admin_open:
		return
	if not event is InputEventMouseButton and not event is InputEventKey:
		return
	# Admin paneli F1 ile yine açılsın.
	if event is InputEventKey and event.keycode in [KEY_F1, KEY_F11]:
		return
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	var spot: Vector2 = (_view.make_input_local(event) as InputEventMouse).position if event is InputEventMouse else Vector2(-1, -1)
	get_viewport().set_input_as_handled()
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel") or click and _who != "f" and _skip_area().has_point(spot):
		_finish()
	elif click or event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"start"):
		if is_instance_valid(_film):
			_film.skip()
		else:
			_press()


# ---------------------------------------------------------------- çizim

func _skip_area() -> Rect2:
	return Rect2(574, 4, 60, 16)


func _shake(force: float) -> Vector2:
	if not SettingsManager.get_value(&"shake"):
		return Vector2.ZERO
	return Vector2(randf_range(-force, force), randf_range(-force, force) * 0.7)


func _glow(at: Vector2, reach: float, tint: Color) -> void:
	_view.draw_circle(at, reach, Color(tint, tint.a * 0.35))
	_view.draw_circle(at, reach * 0.72, Color(tint, tint.a * 0.5))


func _put(id: String, at: Vector2, zoom := 1.0, turn := 0.0, tint := Color.WHITE) -> void:
	Bit.stamp(_view, id, Transform2D(turn, Vector2.ONE * zoom, 0.0, at), _clock, tint)


func _words(text: String, at: Vector2, size: int, tint: Color, turn := 0.0, zoom := 1.0) -> void:
	_view.draw_set_transform(at, turn, Vector2.ONE * zoom)
	_view.draw_string_outline(BOLD, Vector2(-300, size * 0.35), text, HORIZONTAL_ALIGNMENT_CENTER, 600, size, maxi(6, size / 4), RetroUI.INK_BLACK)
	_view.draw_string(BOLD, Vector2(-300, size * 0.35), text, HORIZONTAL_ALIGNMENT_CENTER, 600, size, tint)
	_view.draw_set_transform(Vector2.ZERO)


func _draw_view() -> void:
	match _phase:
		"kos":
			_paint_bars(24.0 * minf(1.0, _since * 3.0))
			var late := clampf((_since - DASH + 0.12) / 0.12, 0.0, 1.0)
			_view.draw_rect(SCREEN, Color(0.03, 0.03, 0.07, late))
		"cik":
			_view.draw_rect(SCREEN, Color(0.03, 0.03, 0.07, 1.0 - _since / LEAVE))
		"sahne":
			if _who != "f":
				_paint_scene()


func _paint_scene() -> void:
	_view.draw_rect(SCREEN, Color("07080f"))
	if _act == "cakis":
		_paint_flash()
		return
	if _act == "dene":
		_paint_try()
	elif _act == "bicak":
		_paint_vow()
	elif _page >= 0:
		_paint_desk()
	else:
		_paint_meeting()
	_paint_bars(20.0)
	if _line != "":
		if _who in ["t", "i"]:
			_paint_cloud()
		else:
			_paint_line()
	var area := _skip_area()
	_view.draw_string(BOLD, area.position + Vector2(0, 11), "[ESC] GEÇ", HORIZONTAL_ALIGNMENT_CENTER, area.size.x, 9, RetroUI.TEXT_DIM)


func _paint_bars(tall: float) -> void:
	_view.draw_rect(Rect2(0, 0, 640, tall), Color.BLACK)
	_view.draw_rect(Rect2(0, 360 - tall, 640, tall), Color.BLACK)


# Köpek solda, Disket sağda; konuşan öne gelir.
func _paint_meeting() -> void:
	var k := _close * _close * (3.0 - 2.0 * _close)
	var scared := _act == "kac" or _who == "t" and _act == "uzak"
	_glow(_dog_at + Vector2(0, 10), 190.0 * _dog_zoom, Color(Color("6b4a16"), 0.9 * (1.0 - 0.7 * k)))
	_glow(Vector2(478, 190), 120.0 + 60.0 * k, Color(Color("23407c"), 0.9))
	if _paw > 0.5 or scared:
		Bit.rays(_view, _dog_at, 200.0 * _dog_zoom, Color(1.0, 0.75, 0.35, 0.1), 30, _clock)
	var breath := Vector2.ZERO
	if _act in ["kokla", "derin"]:
		breath = Vector2(7.0, 3.0) * absf(sin(_age * 3.7)) + _shake(0.7)
	elif scared:
		breath = _shake(2.6 if _act == "kac" else 1.1)
	var dim := lerpf(1.0, 0.34, k)
	Ink.portrait(_view, _dog_at + breath + _shake(6.0 * _punch * _punch), _dog_zoom * (1.0 + (0.16 * _punch * _punch if _act == "tut" else 0.0)), _dog_mood(scared), _clock, Color(dim, dim, dim + 0.05 * k))
	if _act == "kac":
		# Geri kayarken bıraktığı izler.
		for i in 7:
			var y := 250.0 + i * 5.0
			_view.draw_line(Vector2(_dog_at.x + 60.0, y), Vector2(lerpf(330.0, 150.0, minf(1.0, _age * 1.4)) + i * 9.0, y), Color(RetroUI.STICKER, 0.5 * (1.0 - _age / BEATS.kac)), 2.0)
		_words("HAV?!", Vector2(330, 70), 40, AMBER, -0.08, 1.0 + 0.8 * _punch * _punch)
	if k < 0.98:
		_paint_pinned(1.0 - k)
	if k > 0.02:
		_paint_face(k)
	if _act in ["kokla", "derin"]:
		_paint_scent()


func _dog_mood(scared: bool) -> String:
	if scared:
		return "korku"
	if _who == "b" and _talking():
		return "konus"
	if _act in ["kokla", "derin"]:
		return "sus"
	return "hirla" if _line.ends_with("!") else "kapali"


# Pati altında ezilen, sonra ayakta duran Disket.
func _paint_pinned(show: float) -> void:
	var squash := 0.12 * _paw * (1.0 + 0.25 * sin(_clock * 5.0)) + 0.3 * _punch * _paw
	var feet := Vector2(486, 272)
	var scare := _shake(0.9 * _paw)
	_view.draw_set_transform(feet, 0.0, Vector2(1, 0.16))
	_view.draw_circle(Vector2.ZERO, 58.0, Color(0, 0, 0, 0.55 * show))
	_view.draw_set_transform(Vector2.ZERO)
	var id := "a_disket:korku" if _paw > 0.1 or _act == "kac" else "a_disket:dur"
	Bit.stamp(_view, id, Transform2D(0.0, Vector2(1.45 * (1.0 + squash), 1.45 * (1.0 - squash)), 0.0, feet + scare), _clock, Color(1, 1, 1, show))
	if _paw > 0.02:
		_put("a_pati", feet + Vector2(-4, -150 + 150 * squash) + Vector2(-150, -170) * (1.0 - _paw) + scare, 1.0, 0.02 * sin(_clock * 2.1), Color(1, 1, 1, show))


func _paint_face(k: float) -> void:
	var joy := _act == "coskun"
	var at := Vector2(lerpf(560.0, 440.0, k), 146.0 + (6.0 * absf(sin(_clock * 9.0)) if joy else 0.0)) + _shake((1.6 if _act == "sok" else 0.0) + 5.0 * _punch * _punch)
	Bit.rays(_view, at, 150.0, Color(0.55, 0.75, 1.0, 0.14 if _act in ["sok", "coskun"] else 0.05), 34, _clock)
	_put(_mouth(), at, 0.92 * (0.8 + 0.2 * k) * (1.0 + 0.18 * _punch * _punch), 0.05 * sin(_clock * 11.0) if joy else 0.02 * sin(_clock * 1.7), Color(1, 1, 1, k))


# Disket'in ağzı yalnız sesi çıkarken açılır.
func _mouth() -> String:
	var open := _who == "d" and _talking() and fmod(_clock, 0.22) < 0.12
	if _act == "sok":
		return "a_yuz:sok"
	return "a_yuz:konus" if open or _act == "coskun" and not _talking() else "a_yuz:sus"


# Burna çekilen koku şeritleri; köpek derine indikçe renkleri değişir.
func _paint_scent() -> void:
	var nose := _dog_at + Vector2(8, 14) * _dog_zoom
	for i in 6:
		var age := fmod(_age * 0.9 + i / 6.0, 1.0)
		var from := Vector2(478 + 22 * sin(i * 2.3), 214 + 9.0 * i)
		var way := PackedVector2Array()
		for n in 9:
			var on := clampf(age - 0.18 + n * 0.022, 0.0, 1.0)
			way.append(from.lerp(nose, on) + Vector2(0, 11.0 * sin(on * 13.0 + i * 1.7) * (1.0 - on)))
		if way[0].distance_to(way[-1]) > 4.0:
			_view.draw_polyline(way, Color(ICE if _act == "derin" else Color("a9d66a"), 0.75 * sin(PI * age)), 3.4)


# Kokunun içinden çakan yüz. Sırıtmaz.
func _paint_flash() -> void:
	var on := _age / BEATS.cakis
	_view.draw_rect(SCREEN, Color("020409"))
	_view.draw_circle(Vector2(320, 182), 190.0, Color("12324a"))
	Bit.rays(_view, Vector2(320, 170), 170.0, Color(ICE, 0.3), 54, _clock)
	var zoom := 1.22 + 0.16 * on + 0.5 * pow(maxf(0.0, 1.0 - on * 7.0), 2.0)
	var at := Vector2(320, 168) + _shake(5.0 * (1.0 - on))
	_put("tarak:altin", at + Vector2(-190, 110), 1.3, -0.3)
	Bit.portrait(_view, at, zoom, "donuk", _clock, Color.WHITE, false)
	Bit.glint(_view, at, zoom, 0.35 + 0.65 * sin(PI * minf(1.0, on * 1.3)))
	for i in 7:
		_view.draw_rect(Rect2(0, fposmod(i * 57.0 + _clock * 700.0, 380.0) - 10.0, 640, 2 + i % 3), Color(ICE, 0.12))
	if on < 0.1 and SettingsManager.get_value(&"flash"):
		_view.draw_rect(SCREEN, Color(1, 1, 1, 1.0 - on * 10.0))
	if on > 0.88:
		_view.draw_rect(SCREEN, Color(0, 0, 0, (on - 0.88) / 0.12))


# İlk kelime: oyuncu tıkladıkça ses biraz daha çıkar.
func _paint_try() -> void:
	var force := float(_try) / TRIES.size()
	var done := _try == TRIES.size()
	var at := Vector2(320, 134) + _shake(1.0 + 7.0 * _punch * _punch)
	_glow(at, 170.0 + 40.0 * force, Color(Color("23407c"), 0.95))
	Bit.rays(_view, at, 160.0, Color(0.6, 0.8, 1.0, 0.05 + 0.2 * force), 26 + 8 * _try, _clock)
	var open := _try > 0 and _tried < (1.2 if done else 0.32)
	var gulp := Vector2(1.0 - 0.07 * _punch, 1.0 + 0.1 * _punch)
	Bit.stamp(_view, "a_yuz:sok" if done and not open else ("a_yuz:konus" if open else "a_yuz:sus"), Transform2D(0.0, gulp * (0.8 + 0.05 * force), 0.0, at), _clock)
	if _try > 0:
		var pop := pow(maxf(0.0, 1.0 - _tried * 5.0), 2.0)
		_words(TRIES[_try - 1], Vector2(320, 268), [16, 18, 22, 30, 44][_try - 1], ICE if done else RetroUI.STICKER, -0.03 if _try % 2 else 0.03, 1.0 + 0.7 * pop)
	if done:
		return
	for i in TRIES.size():
		var box := Rect2(270 + i * 21, 298, 16, 8)
		_view.draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
		_view.draw_rect(box, BLUE if i < _try else RetroUI.CHIP)
	var beat := 0.65 + 0.35 * sin(_clock * 6.0)
	_view.draw_string(BOLD, Vector2(0, 328), "[SOL TIK]  KONUŞMAYI DENE" if _try == 0 else "[SOL TIK]  BİRAZ DAHA ZORLA", HORIZONTAL_ALIGNMENT_CENTER, 640, 13, Color(AMBER, beat))


# Son söz: sürgü yüzüne iner.
func _paint_vow() -> void:
	var at := Vector2(320, 142) + _shake(6.0 * _punch * _punch)
	_glow(at, 200.0, Color(Color("5a4488"), 0.9))
	Bit.rays(_view, at, 170.0, Color(0.8, 0.74, 1.0, 0.22), 44, _clock)
	_put("a_yuz:siper", at, 0.95 * (1.0 + 0.25 * _punch * _punch))
	Bit.slash(_view, Vector2(60, 250), Vector2(600, 40), 16.0, clampf(_age / 0.45, 0.0, 1.0))


# ---------------------------------------------------------------- defter

func _paint_desk() -> void:
	_view.draw_rect(SCREEN, RetroUI.BG_CRT)
	var talking := _talking()
	match _who:
		"b", "t":
			var at := Vector2(102, 146) + _shake(4.0 * _punch * _punch)
			_view.draw_circle(at, 84.0, RetroUI.INK_BLACK)
			_view.draw_circle(at, 81.0, Color("3a2a12"))
			_view.draw_circle(at + Vector2(5, -3), 66.0, Color("6b4a16"))
			Ink.portrait(_view, at, 0.6 * (1.0 + 0.4 * _punch * _punch), "konus" if talking else "kapali", _clock)
		"d", "i":
			_view.draw_circle(Vector2(102, 146), 84.0, RetroUI.INK_BLACK)
			_view.draw_circle(Vector2(102, 146), 81.0, Color("23407c"))
			_put(_mouth(), Vector2(102, 146), 0.52, 0.02 * sin(_clock * 1.7))
		_:
			var mug := 0
			if talking:
				mug = 3 if int(_clock * 9.0) % 2 == 0 else (4 if _line.contains("!") else 0)
			elif fmod(_clock, 3.1) < 0.12:
				mug = 2
			_view.draw_set_transform(Vector2(104, 172 + 1.5 * sin(_clock * 3.0)), 0.03 * sin(_clock * 2.3) + (0.03 * sin(_clock * 26.0) if talking else 0.0) + 0.2 * _punch * sin(_punch * 30.0))
			W3Art.stamp(_view, "buldok", mug, Vector2.ZERO, W3Art.PX * 1.35)
			_view.draw_set_transform(Vector2.ZERO)
	_paint_page()


func _pencil(points: Array, tint := RetroUI.TEXT_DARK, width := 2.0) -> void:
	var beat := floorf(_clock * 5.0)
	var way := PackedVector2Array()
	for i in points.size():
		way.append((points[i] as Vector2) + Vector2(sin(i * 3.1 + beat * 1.9 + points[0].y), cos(i * 2.3 + beat * 2.7 + points[0].x)) * 0.7)
	_view.draw_polyline(way, tint, width)


func _box(area: Rect2, tint := RetroUI.TEXT_DARK, width := 2.0) -> void:
	var a := area.position
	var b := area.end
	_pencil([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y), a], tint, width)


## Bir katın kutusu: katlar bir solda bir sağda.
func _floor_box(at: int) -> Rect2:
	return Rect2(PAGE.position + Vector2(24.0 if at % 2 == 0 else 236.0, 84.0 + at * 44.0), Vector2(156, 36))


# Buldok'un çizdiği kesit: üstte masaüstü, altta kat kat dosyalar. Resim konuşmayla birlikte ilerler.
func _paint_page() -> void:
	var on := minf(1.0, _page_age * 3.0)
	_view.draw_rect(Rect2(PAGE.position + Vector2(4, 5), PAGE.size), Color(0, 0, 0, 0.45))
	_view.draw_rect(PAGE.grow(1.5), RetroUI.INK_BLACK)
	_view.draw_rect(PAGE, RetroUI.PANEL_BEIGE)
	for x in range(13, int(PAGE.size.x), 13):
		_view.draw_rect(Rect2(PAGE.position + Vector2(x, 0), Vector2(1, PAGE.size.y)), RetroUI.GRID_BLUE)
	for y in range(13, int(PAGE.size.y), 13):
		_view.draw_rect(Rect2(PAGE.position + Vector2(0, y), Vector2(PAGE.size.x, 1)), RetroUI.GRID_BLUE)
	var o := PAGE.position
	var top := o.y + 70.0
	var middle := o.x + 208.0
	# Masaüstü çizgisi, ortasında delik.
	_pencil([Vector2(o.x + 8, top), Vector2(middle - 24, top)], RetroUI.TEXT_DARK, 3.0)
	_pencil([Vector2(middle + 24, top), Vector2(o.x + 408, top)], RetroUI.TEXT_DARK, 3.0)
	_view.draw_string(BOLD, o + Vector2(12, 20), "MASAÜSTÜ", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, RetroUI.PEN_BLUE)
	W3Art.stamp(_view, "cop", 0, Vector2(o.x + 44, top - 20), W3Art.PX * 0.6)
	W3Art.stamp(_view, "buldok_k", 2 if _page == 0 and int(_clock * 6.0) % 2 == 0 else int(_clock * 1.6) % 2, Vector2(middle + 46, top - 20), W3Art.PX * 0.8)
	if _page == 0:
		_paint_bounce(middle, top)
		return
	# Merdiven ve katlar.
	var seen := 3 if _page > 1 else clampi(int(_page_age * 3.0) + 1, 1, 3)
	for side: int in [-1, 1]:
		_pencil([Vector2(middle + side * 11, top - 8), Vector2(middle + side * 11, o.y + 232)], RetroUI.PENCIL, 2.0)
	for i in 14:
		_pencil([Vector2(middle - 11, top + 4 + i * 11), Vector2(middle + 11, top + 4 + i * 11)], RetroUI.PENCIL, 1.6)
	for i in seen:
		var box := _floor_box(i)
		_view.draw_rect(box, Color(RetroUI.STICKER, 0.75))
		_box(box, RetroUI.TEXT_DARK, 2.4)
		_view.draw_string(BOLD, box.position + Vector2(6, 12), "%d. KAT" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.PEN_RED)
		var folk: Array = [["koyun", "virus"], ["tebrik", "yalniz"], ["virus", "koyun"]][i]
		for n in folk.size():
			W3Art.stamp(_view, folk[n], int(_clock * 5.0 + n) % 2, box.position + Vector2((62 if i % 2 == 0 else 96) + n * 36, 21 - 2.5 * absf(sin(_clock * 5.0 + i + n * 2.0))), W3Art.PX * 0.62)
	match _page:
		2:
			_paint_descent(middle, top, false)
		3:
			_paint_descent(middle, top, true)
		4:
			# Dibi kimse görmemiş.
			for i in 9:
				_view.draw_rect(Rect2(o.x, o.y + 120 + i * 13, PAGE.size.x, 119 - i * 13), Color(RetroUI.INK_BLACK, 0.2 * on))
			var stare := 0.1 if fmod(_clock, 2.7) < 0.12 else 1.0
			for side: int in [-1, 1]:
				_view.draw_set_transform(Vector2(middle + side * 17, o.y + 206), 0.0, Vector2(1.0, 0.7 * stare))
				_view.draw_circle(Vector2.ZERO, 7.0 * on, RetroUI.PEN_RED)
				_view.draw_circle(Vector2.ZERO, 3.0 * on, RetroUI.STICKER)
				_view.draw_set_transform(Vector2.ZERO)
			_words("?", Vector2(middle, o.y + 168), 30, RetroUI.STICKER)


# Delikten çıkmaya kalkan slop, Buldok'a çarpıp geri düşer.
func _paint_bounce(middle: float, top: float) -> void:
	var on := fmod(_page_age, 1.5) / 1.5
	var at := Vector2(middle, top + 40 - 62 * sin(PI * minf(1.0, on * 1.9) * 0.5)) if on < 0.52 else Vector2(middle - 40.0 * (on - 0.52), top - 22 + 260.0 * pow(on - 0.52, 1.6))
	_view.draw_set_transform(at, 0.0 if on < 0.52 else -(on - 0.52) * 9.0)
	W3Art.stamp(_view, ["koyun", "virus", "tebrik"][int(_page_age / 1.5) % 3], 0, Vector2.ZERO, W3Art.PX * 0.8)
	_view.draw_set_transform(Vector2.ZERO)
	if on > 0.5 and on < 0.78:
		_words("HAV!", Vector2(middle - 58, top - 36), 20, RetroUI.PEN_RED, -0.15)
	_view.draw_string(BOLD, PAGE.position + Vector2(12, 120), "SLOP ÇIKAMAZ", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, RetroUI.PEN_RED)
	_pencil([PAGE.position + Vector2(12, 126), PAGE.position + Vector2(150, 125)], RetroUI.PEN_RED, 2.4)
	_view.draw_string(BOLD, PAGE.position + Vector2(262, 120), "kapıcı: BEN", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, RetroUI.PEN_BLUE)
	_view.draw_string(BOLD, PAGE.position + Vector2(12, 196), "AŞAĞISI: birazdan", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, RetroUI.PENCIL)
	_view.draw_string(BOLD, PAGE.position + Vector2(12, 212), "(kalemi yedim, geliyor)", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, RetroUI.PENCIL)
	_pencil([PAGE.position + Vector2(296, 106), PAGE.position + Vector2(274, 78)], RetroUI.PEN_BLUE, 2.0)


# Disket merdivenden iner, kata girer; işini yapınca alttaki basamak gelir.
func _paint_descent(middle: float, top: float, paid: bool) -> void:
	var pace := 1.5
	var at := int(_page_age / pace) % 3
	var on := fmod(_page_age, pace) / pace
	var box := _floor_box(at)
	var side := -1.0 if at % 2 == 0 else 1.0
	var from := Vector2(middle, top - 16 if at == 0 else _floor_box(at - 1).get_center().y)
	var landing := Vector2(middle, box.get_center().y)
	var inside := Vector2(box.end.x - 14 if side < 0.0 else box.position.x + 58, box.get_center().y + 2)
	var spot := from.lerp(landing, minf(1.0, on * 2.8)) if on < 0.36 else landing.lerp(inside, minf(1.0, (on - 0.36) * 6.0))
	W3Art.stamp(_view, "disket", int(_clock * 8.0) % 2, spot, W3Art.PX * 0.62)
	if on <= 0.5:
		return
	if not paid:
		_words("?!", inside + Vector2(0, -20), 16, RetroUI.PEN_RED, 0.1 * sin(_clock * 9.0))
		return
	# Katın parası merdivene akar.
	for i in 5:
		var fly := clampf((on - 0.5) * 3.4 - i * 0.14, 0.0, 1.0)
		if fly > 0.0 and fly < 1.0:
			W3Art.stamp(_view, "tohum", int(_clock * 9.0 + i) % 4, inside.lerp(landing + Vector2(0, 26), fly) + Vector2(0, -26.0 * sin(PI * fly)), W3Art.PX * 0.8)
	if on > 0.8:
		_words("+1 BASAMAK", landing + Vector2(0, 24), 12, RetroUI.ACCENT_GREEN)


# ---------------------------------------------------------------- yazı

# Alttaki şerit: konuşanın adı ve sözü.
func _paint_line() -> void:
	var disk := _who == "d"
	var tint := BLUE if disk else (RetroUI.PEN_RED if _who == "s" else AMBER)
	var area := Rect2(24, 276, 592, 64)
	if _who == "s":
		_view.draw_rect(area.grow(2), RetroUI.INK_BLACK)
		_view.draw_rect(area, RetroUI.STICKER)
	else:
		_view.draw_rect(area, Color("08080f"))
		_view.draw_rect(Rect2(area.position, Vector2(3, area.size.y)), tint)
	_view.draw_string(BOLD, area.position + Vector2(13, 14), "DİSKET" if disk else "BULDOK", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, tint)
	var size := 15 if _line.length() < 110 else 13
	_view.draw_multiline_string(BOLD, area.position + Vector2(13, 32), _line.left(_letters()), HORIZONTAL_ALIGNMENT_LEFT, 566, size, -1, RetroUI.TEXT_DARK if _who == "s" else RetroUI.TEXT_LIGHT)
	if not _talking() and _act != "derin" and int(_clock * 2.5) % 2 == 0:
		_view.draw_string(BOLD, area.position + Vector2(area.size.x - 128, 14), "tıkla, devam  >", HORIZONTAL_ALIGNMENT_RIGHT, 120, 9, RetroUI.PENCIL if _who == "s" else RetroUI.TEXT_DIM)


# İçinden geçen söz: karşıdaki duymaz.
func _paint_cloud() -> void:
	var dog := _who == "t"
	var full := BOLD.get_multiline_string_size(_line, HORIZONTAL_ALIGNMENT_LEFT, 250, 14)
	var area := Rect2(Vector2(292 if dog else 34, 44), Vector2(274, full.y + 22))
	if dog and _paw < 0.5:
		area.position.x = 300
	var head := _dog_at + Vector2(70, -60) * _dog_zoom if dog else Vector2(358, 96)
	var near := Vector2(area.position.x + (6.0 if dog else area.size.x - 6.0), area.end.y - 6.0)
	var bob := 1.5 * sin(_clock * 2.0)
	for pass_at in 2:
		var grow := 2.5 if pass_at == 0 else 0.0
		var tint := RetroUI.INK_BLACK if pass_at == 0 else RetroUI.STICKER
		for i in 3:
			_view.draw_circle(head.lerp(near, 0.2 + i * 0.27) + Vector2(0, bob), 3.0 + i * 2.5 + grow, tint)
		for i in 9:
			for y: float in [area.position.y, area.end.y]:
				_view.draw_circle(Vector2(area.position.x + area.size.x * i / 8.0, y + bob), 15.0 + 3.0 * sin(i * 2.4 + y) + grow, tint)
		for i in 3:
			for x: float in [area.position.x, area.end.x]:
				_view.draw_circle(Vector2(x, area.position.y + area.size.y * (i + 0.5) / 3.0 + bob), 16.0 + grow, tint)
		_view.draw_rect(Rect2(area.position + Vector2(0, bob), area.size), tint)
	_view.draw_multiline_string(BOLD, area.position + Vector2(12, 20 + bob), _line.left(_letters()), HORIZONTAL_ALIGNMENT_LEFT, 250, 14, -1, RetroUI.TEXT_DARK)
	_view.draw_rect(Rect2(0, 314, 640, 26), Color("08080f"))
	_view.draw_string(BOLD, Vector2(24, 330), "%s, İÇİNDEN" % ("BULDOK" if dog else "DİSKET"), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, AMBER if dog else BLUE)
	if not _talking() and int(_clock * 2.5) % 2 == 0:
		_view.draw_string(BOLD, Vector2(488, 330), "tıkla, devam  >", HORIZONTAL_ALIGNMENT_RIGHT, 128, 9, RetroUI.TEXT_DIM)
