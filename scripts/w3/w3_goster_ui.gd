class_name W3GosterUI
extends CanvasLayer
## Vardiyalı katların öğretmeni. Metinle anlatmaz, GÖSTERİR:
##   1. BAŞLIK: katın fiili kocaman yazar, oyun durur (tıkla: geç).
##   2. BULDOK GÖSTERİYOR: katı kendi robotu birkaç saniye gerçekten oynar. Pati onun imlecidir, bastığı tuş üstteki şeritte yanar.
##   3. SIRA SENDE: aynı şerit durur, oyuncunun bastığı adım yanar. Isınma dolunca kat öğrenilmiş sayılır.
## Sonra her yeni işin başında kısa bir İŞ KARTI açılır: tek hedef, tek satır nasıl. [H] Buldok'a yeniden göstertir.
## Sözler katın SHOW ve JOBS sabitlerindedir, akış W3Vardiya'nın zincirindedir.

const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const CARD_TIME := 1.7
const JOB_TIME := 1.5
## Bir şey yapmadan geçen bu kadar saniyeden sonra yardım önerilir.
const STUCK := 13.0
## Adım bu kadar saniye yanık kalır.
const GLOW := 0.45
const PEN := 1.5
## Şeritte ve kartta çizilen tuşlar. "bak": tuşu yok, yalnız söz.
const KEYS: Array[String] = ["tut", "birak", "tikla", "cift", "surukle", "sag", "fare", "ad", "wasd", "rakam", "f", "bosluk", "shift", "bak"]

var game: W3Game
var _view := Control.new()
## "" kapalı, "baslik", "goster", "kart"
var state := ""
var _id := ""
var _age := 0.0
var _clock := 0.0
var _goal := {}
## İşin adımlarından hangileri yapıldı.
var _steps: Array = []
var _did: Array[bool] = []
var _lit: Array[float] = []
var _slide := 0.0
var _idle := 0.0
var _last := 0.0
var _paw := Vector2(320, 200)
var _press := 0.0
## [H] ile açılan gösteri: bitince iş kartı yeniden çıkmaz.
var _again := false
var _good := 0.0


func _ready() -> void:
	add_child(_view)
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_view)
	game.happened.connect(_on_event)


func _on_event(event: StringName, detail: Dictionary) -> void:
	match event:
		&"show":
			_id = detail.id
			_steps = W3Kats.fact(_id, "SHOW").steps
			_open("baslik")
			game.held = true
			AudioManager.play_ui(&"open")
		&"goal":
			_id = detail.id
			_goal = detail
			_take_steps(detail.how)
			_open("kart")
			game.held = true
		&"goal_done", &"shift", &"wild":
			_steps = []
			_goal = {}
		&"kat_out":
			_close()
			_steps = []
			_goal = {}


func busy() -> bool:
	return state != ""


func _take_steps(list: Array) -> void:
	_steps = list
	_did.assign(list.map(func(_step: Array) -> bool: return false))
	_lit.assign(list.map(func(_step: Array) -> float: return 0.0))
	_idle = 0.0
	_last = 0.0
	_good = 0.0


func _open(next: String) -> void:
	state = next
	_age = 0.0


func _close() -> void:
	if state in ["baslik", "kart"]:
		game.held = false
	game.showing = false
	state = ""


# ---------------------------------------------------------------- akış

func _process(delta: float) -> void:
	_view.visible = game.kat != null and not game.kat is W3KatBoss and (state != "" or not game.held)
	if game.kat == null or get_tree().paused:
		return
	_clock += delta
	_age += delta
	_press = maxf(0.0, _press - delta)
	match state:
		"baslik":
			if _age > CARD_TIME or _skip(0.45):
				game.held = false
				_show()
		"goster":
			_follow(delta)
			if _age > float(W3Kats.fact(_id, "SHOW").time) or _skip(1.2):
				game.showing = false
				game.kat.pad.clear()
				game.touched.clear()
				state = ""
				if not _again:
					if "izle_" + _id not in game.progress.seen:
						game.progress.seen.append("izle_" + _id)
					game.vardiya.ready()
				_again = false
		"kart":
			if _age > JOB_TIME or _skip(0.35):
				state = ""
				game.held = false
				game.touched.clear()
	if state == "" and not game.held and not game.showing:
		_watch(delta)
	_view.queue_redraw()


func _skip(after: float) -> bool:
	return _age > after and not GameManager.is_admin_open and (Input.is_action_just_pressed(&"attack") or Input.is_action_just_pressed(&"w3_jump") or Input.is_action_just_pressed(&"w3_help"))


func _show() -> void:
	_take_steps(W3Kats.fact(_id, "SHOW").steps)
	_open("goster")
	game.showing = true
	_paw = game.kat.pad.aim
	game.audio.vary("buldok", 1.1)


# Robotun eli yerden yere sıçrar, pati ona yumuşak gider.
func _follow(delta: float) -> void:
	_paw = _paw.lerp(game.kat.pad.aim, 1.0 - exp(-22.0 * delta))
	if game.time - game.touched.get("tikla", -9.0) < 0.05 or game.time - game.touched.get("sag", -9.0) < 0.05:
		_press = 0.16
	_light(delta)


# Oyuncu oynuyor: yaptığı adım yanar ve işaretlenir, takılırsa yardım önerilir.
func _watch(delta: float) -> void:
	if Input.is_action_just_pressed(&"w3_help") and game.vardiya.phase in ["tur", ""] and game.cosku.left <= 0.0 and W3Kats.fact(game.kat.id, "SHOW") != null:
		_again = true
		_id = game.kat.id
		var keep := _did.duplicate()
		var steps := _steps
		_show()
		if steps.is_empty():
			return
		# Tekrar gösterirken o işin kendi adımları şeritte kalsın.
		_steps = steps
		_did = keep
		_lit.assign(steps.map(func(_step: Array) -> float: return 0.0))
		return
	if _goal.is_empty():
		_slide = maxf(0.0, _slide - delta * 4.0)
		return
	_light(delta)
	var have := game.vardiya.have
	if have > _last:
		_good = 0.6
		_idle = 0.0
	else:
		_idle += delta
	_last = have
	_good = maxf(0.0, _good - delta)
	# Oyuncu hepsini yaptı ve iş ilerliyor: şerit çekilir.
	var known := _did.all(func(done: bool) -> bool: return done) and have >= minf(3.0, game.vardiya.need * 0.34)
	_slide = move_toward(_slide, 0.0 if known and _idle < STUCK else 1.0, delta * 4.0)


func _light(delta: float) -> void:
	if game.showing:
		_slide = move_toward(_slide, 1.0, delta * 4.0)
	for i in _steps.size():
		var key: String = _steps[i][0]
		_lit[i] = maxf(0.0, _lit[i] - delta)
		if game.time - game.touched.get(key, -9.0) < 0.06:
			_lit[i] = GLOW
			if not game.showing:
				_did[i] = true
		elif key == "bak":
			_did[i] = true


# ---------------------------------------------------------------- çizim

func _wide(words: String, size: int) -> float:
	return BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


func _write(at: Vector2, words: String, size: int, tint: Color, line := 4) -> void:
	at = at.round()
	if line > 0:
		_view.draw_string_outline(BOLD, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, line, Color(RetroUI.INK_BLACK, tint.a))
	_view.draw_string(BOLD, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func _center(at: Vector2, words: String, size: int, tint: Color, line := 4, most := 610.0) -> void:
	while size > 8 and _wide(words, size) > most:
		size -= 1
	_write(at - Vector2(_wide(words, size) * 0.5, 0), words, size, tint, line)


func _draw_view() -> void:
	if game.kat == null:
		return
	match state:
		"baslik":
			_draw_title()
		"kart":
			_draw_job()
		_:
			if not _steps.is_empty() and _slide > 0.0:
				_draw_steps()
			if state == "goster":
				_draw_show()
			elif _idle > STUCK and not _goal.is_empty() and game.vardiya.phase == "tur":
				var beat := 0.5 + 0.5 * sin(_clock * 6.0)
				_center(Vector2(320, 346), "TAKILDIN MI?  [%s] BULDOK GÖSTERSİN" % W3Lines.key_name("w3_help"), 12, RetroUI.ACCENT_AMBER.lerp(Color.WHITE, beat))


# Oyun durur, fiil kocaman çıkar.
func _draw_title() -> void:
	var show: Dictionary = W3Kats.fact(_id, "SHOW")
	var pop := clampf(_age * 5.0, 0.0, 1.0)
	_view.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.BG_CRT, 0.72 * pop))
	_view.draw_rect(Rect2(0, 118, 640, 104), Color(RetroUI.INK_BLACK, pop))
	var tint: Color = game.kat.room.data.coin_tint
	_view.draw_rect(Rect2(0, 118, 640.0 * pop, 3), tint)
	_view.draw_rect(Rect2(640.0 * (1.0 - pop), 219, 640, 3), tint)
	_center(Vector2(320, 141), str(W3Kats.fact(_id, "NAME")), 12, RetroUI.TEXT_DIM, 0)
	var size := int(34.0 * (1.0 + 0.7 * pow(1.0 - pop, 2.0)))
	_center(Vector2(320, 184), str(show.verb), size, tint, 6, 700.0 if pop < 1.0 else 610.0)
	var words: String = show.pay
	var wide := _wide(words, 12)
	W3Art.stamp(_view, game.kat.room.data.coin_sheet, int(_clock * 7.0) % 4, Vector2(320.0 - wide * 0.5 - 14.0, 205), W3Art.PX * 1.2)
	_center(Vector2(320, 210), words, 12, RetroUI.TEXT_LIGHT, 0)


# Yeni iş: numara, tek hedef, adımları.
func _draw_job() -> void:
	var pop := 1.0 - pow(1.0 - clampf(_age * 5.0, 0.0, 1.0), 3.0)
	var out := clampf((_age - JOB_TIME + 0.16) * 7.0, 0.0, 1.0)
	_view.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.BG_CRT, 0.55 * pop * (1.0 - out)))
	var area := Rect2(0, 122 - 40.0 * (1.0 - pop) - 120.0 * out, 640, 92)
	_view.draw_rect(area, RetroUI.INK_BLACK)
	_view.draw_rect(Rect2(area.position, Vector2(640, 3)), RetroUI.ACCENT_AMBER)
	_view.draw_rect(Rect2(area.position + Vector2(0, 89), Vector2(640, 3)), RetroUI.ACCENT_AMBER)
	var top: String = "SIRA SENDE!" if _goal.warm else ("%d. İŞ" % _goal.turn + ("   KALDIĞIN YERDEN" if _goal.again else ""))
	if _goal.clock:
		top += "   %d SANİYEN VAR" % int(game.vardiya.time) if game.vardiya.uses_time() else "   ÜÇ CANIN VAR"
	_center(area.position + Vector2(320, 20), top, 11, RetroUI.ACCENT_AMBER, 0)
	_center(area.position + Vector2(320, 47), MelezCatalog.upper(str(_goal.text)), 24, RetroUI.TEXT_LIGHT, 0)
	_draw_chips(area.position.y + 58.0, 24.0, false)


# Üstteki adım şeridi: gösterirken de oynarken de aynıdır.
func _draw_steps() -> void:
	var out := 1.0 - pow(1.0 - _slide, 3.0)
	var y := 25.0 - 34.0 * (1.0 - out)
	_view.draw_rect(Rect2(0, 22, 640, maxf(0.0, y + 28.0 - 22.0)), Color(RetroUI.INK_BLACK, 0.62))
	_draw_chips(y, 24.0, true)


func _chip_wide(step: Array, size: int) -> float:
	return (0.0 if step[0] == "bak" else _key_wide(step[0]) + 7.0) + _wide(str(step[1]), size) + 18.0


func _draw_chips(y: float, tall: float, live: bool) -> void:
	var size := 11
	var sum := 0.0
	while true:
		sum = 0.0
		for step: Array in _steps:
			sum += _chip_wide(step, size)
		sum += (_steps.size() - 1) * 13.0
		if sum <= 624.0 or size <= 8:
			break
		size -= 1
	var x := 320.0 - sum * 0.5
	for i in _steps.size():
		var step: Array = _steps[i]
		var wide := _chip_wide(step, size)
		var lit: float = _lit[i] / GLOW if live and i < _lit.size() else 0.0
		var done: bool = live and not game.showing and i < _did.size() and _did[i]
		var area := Rect2(roundf(x), roundf(y), wide, tall)
		if lit > 0.0:
			area = area.grow(1.5 * lit)
		_view.draw_rect(area.grow(PEN), RetroUI.ACCENT_AMBER if lit > 0.0 else RetroUI.INK_BLACK)
		_view.draw_rect(area, RetroUI.STICKER.lerp(RetroUI.ACCENT_AMBER, 0.55 * lit) if not done or lit > 0.0 else RetroUI.ACCENT_GREEN.lerp(RetroUI.STICKER, 0.35))
		var from := area.position + Vector2(8, tall * 0.5)
		if step[0] != "bak":
			_draw_key(step[0], from, lit > 0.0)
			from.x += _key_wide(step[0]) + 7.0
		_view.draw_string(BOLD, (from + Vector2(0, size * 0.36)).round(), str(step[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, size, RetroUI.TEXT_DARK)
		x += wide
		if i < _steps.size() - 1:
			var mid := Vector2(x + 6.5, y + tall * 0.5)
			_view.draw_colored_polygon(PackedVector2Array([mid + Vector2(-4, -5), mid + Vector2(4, 0), mid + Vector2(-4, 5)]), RetroUI.ACCENT_AMBER)
			x += 13.0


func _draw_show() -> void:
	var y := 332.0
	_view.draw_rect(Rect2(0, y, 640, 28), Color(RetroUI.INK_BLACK, 0.8))
	_view.draw_rect(Rect2(0, y, 640.0 * clampf(_age / float(W3Kats.fact(_id, "SHOW").time), 0.0, 1.0), 2), RetroUI.ACCENT_AMBER)
	_view.draw_set_transform(Vector2(196, y + 6), 0.06 * sin(_clock * 5.0), Vector2(0.42, 0.42))
	W3Art.stamp(_view, "buldok", 3 if int(_clock * 8.0) % 2 == 0 else 0, Vector2.ZERO)
	_view.draw_set_transform(Vector2.ZERO)
	_write(Vector2(218, y + 19), "BULDOK GÖSTERİYOR", 13, RetroUI.ACCENT_AMBER)
	_write(Vector2(380, y + 18), "tıkla: sıra sende", 9, RetroUI.TEXT_DIM)
	_draw_paw(_paw)


## Buldok'un patisi: basınca küçülür, altında halka açılır.
func _draw_paw(at: Vector2) -> void:
	var down := game.kat.pad.fire or _press > 0.0
	if down:
		var wave := fposmod(_clock * 2.2, 1.0)
		_view.draw_arc(at, 8.0 + 14.0 * wave, 0, TAU, 28, Color(RetroUI.ACCENT_AMBER, 1.0 - wave), 2.0)
	var big := 0.86 if down else 1.0 + 0.04 * sin(_clock * 6.0)
	var mid := at + Vector2(6, 10) * (0.7 if down else 1.0)
	var pads: Array = [[Vector2(-9, -7), 4.2], [Vector2(-3, -11), 4.6], [Vector2(4, -11), 4.6], [Vector2(10, -6), 4.2]]
	# Önce kenar, sonra kürk, sonra pembe yastıklar.
	for pass_n in 3:
		var grow: float = [2.0, 0.0, -2.2][pass_n]
		var tint: Color = [RetroUI.INK_BLACK, RetroUI.STICKER, Color("ff9fb8")][pass_n]
		_view.draw_circle(mid + Vector2(0.5, 1.5) * big, (9.0 + grow) * big, tint)
		for toe: Array in pads:
			_view.draw_circle(mid + (toe[0] as Vector2) * big, (float(toe[1]) + grow * 0.9) * big, tint)


# ---------------------------------------------------------------- tuş resimleri

func _key_wide(key: String) -> float:
	match key:
		"ad":
			return 27.0
		"wasd":
			return 41.0
		"rakam":
			return 27.0
		"bosluk", "shift":
			return 34.0
		"surukle", "cift":
			return 25.0
		"f":
			return 13.0
	return 15.0


func _cap(area: Rect2, words: String, lit: bool) -> void:
	_view.draw_rect(area.grow(1.0), RetroUI.INK_BLACK)
	_view.draw_rect(area, RetroUI.ACCENT_GREEN if lit else RetroUI.TEXT_LIGHT)
	_view.draw_rect(Rect2(area.position + Vector2(0, area.size.y - 2), Vector2(area.size.x, 2)), Color(RetroUI.INK_BLACK, 0.28))
	_view.draw_string(BOLD, (area.get_center() + Vector2(-_wide(words, 8) * 0.5, 3)).round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.INK_BLACK)


## at: sol orta nokta.
func _draw_key(key: String, at: Vector2, lit: bool) -> void:
	match key:
		"ad":
			_cap(Rect2(at + Vector2(0, -6), Vector2(12, 12)), "A", lit)
			_cap(Rect2(at + Vector2(15, -6), Vector2(12, 12)), "D", lit)
			return
		"wasd":
			_cap(Rect2(at + Vector2(0, -6), Vector2(41, 12)), "W A S D", lit)
			return
		"rakam":
			_cap(Rect2(at + Vector2(0, -6), Vector2(27, 12)), "1 2 3", lit)
			return
		"f":
			_cap(Rect2(at + Vector2(0, -6), Vector2(12, 12)), W3Lines.key_name("w3_fill"), lit)
			return
		"bosluk":
			_cap(Rect2(at + Vector2(0, -6), Vector2(34, 12)), "BOŞLUK", lit)
			return
		"shift":
			_cap(Rect2(at + Vector2(0, -6), Vector2(34, 12)), "SHIFT", lit)
			return
	# Fare: gövde, iki düğme, basılan düğme yanar.
	var body := Rect2(at + Vector2(1, -9), Vector2(13, 18))
	var right := key == "sag"
	var pressed := key in ["tut", "tikla", "cift", "surukle", "sag"]
	var beat := lit or fposmod(_clock * 1.6, 1.0) < 0.55
	_view.draw_rect(body.grow(1.5), RetroUI.INK_BLACK)
	_view.draw_rect(body, RetroUI.TEXT_LIGHT)
	if pressed:
		_view.draw_rect(Rect2(body.position + Vector2(7 if right else 0, 0), Vector2(6, 8)), (RetroUI.ACCENT_GREEN if lit else RetroUI.ACCENT_RED) if beat else RetroUI.ACCENT_AMBER)
	_view.draw_rect(Rect2(body.position + Vector2(6, 0), Vector2(1, 8)), RetroUI.INK_BLACK)
	_view.draw_rect(Rect2(body.position + Vector2(0, 8), Vector2(13, 1)), RetroUI.INK_BLACK)
	match key:
		"tut":
			# Basılı kalır: altında dolan çubuk.
			var full := fposmod(_clock * 0.9, 1.0)
			_view.draw_rect(Rect2(body.position + Vector2(2, 12), Vector2(9, 3)), RetroUI.CHIP)
			_view.draw_rect(Rect2(body.position + Vector2(2, 12), Vector2(9.0 * full, 3)), RetroUI.ACCENT_RED)
		"birak":
			var up := body.position + Vector2(6.5, 11.0 + 1.5 * sin(_clock * 6.0))
			_view.draw_colored_polygon(PackedVector2Array([up + Vector2(-4, 4), up + Vector2(0, -1), up + Vector2(4, 4)]), RetroUI.PEN_GREEN)
		"cift":
			_view.draw_string(BOLD, (at + Vector2(16, 4)).round(), "x2", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.PEN_RED)
		"surukle":
			var go := at + Vector2(17.0 + 2.0 * sin(_clock * 5.0), 0)
			_view.draw_line(go, go + Vector2(5, 0), RetroUI.PEN_RED, 2.0)
			_view.draw_colored_polygon(PackedVector2Array([go + Vector2(4, -4), go + Vector2(9, 0), go + Vector2(4, 4)]), RetroUI.PEN_RED)
		"fare":
			var sway := 1.5 * sin(_clock * 5.0)
			for side: float in [-1.0, 1.0]:
				var tip := body.get_center() + Vector2(side * (4.0 + sway * side), 4)
				_view.draw_colored_polygon(PackedVector2Array([tip + Vector2(0, -3), tip + Vector2(side * 3.0, 0), tip + Vector2(0, 3)]), RetroUI.PEN_BLUE)
