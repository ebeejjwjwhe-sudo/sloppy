extends CanvasLayer
## Av ekranı: paralar, adres çubuğu, derinlik ölçer, pano ve RAM, Boss canı, bildirimler, yeni karışım damgası.

const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const THIN := preload("res://assets/fonts/sloppy.ttf")
const STAMP := 3.4
const PEEK_TIME := 6.0
const PEEK_HIGH := 124.0
## Nadirlik renkleri (0 sıradan, 5 efsane ötesi).
const RARE: Array[Color] = [Color("d5dfe8"), Color("8ed454"), Color("4a9be0"), Color("c77dff"), Color("f7c331"), Color("ff7fb0")]

var game: W3Game
var _view := Control.new()
var _shown: Array[float] = []
var _pop: Array[float] = []
var _note := ""
var _note_left := 0.0
var _stamp := {}
var _stamp_age := 99.0
## Yol açıldı ama damgası coşku bitene kadar bekler (kat adı).
var _owed := ""
## Alt kattan uzanan yaratık (W3Kat PEEK).
var _peek := {}
var _peek_age := 99.0
var _clock := 0.0
var _boss_seen := 1.0
var _later: Array[Dictionary] = []
var _finds: Array[Dictionary] = []
var _shout := {}
var _shout_age := 99.0
var _wipe := 0.0
var _card := 0.0
var _return_age := 1.0
const RETURN_TIME := 0.84
## Fişin şeritte öne çıkan işi: sayacı oynayınca JOB_TIME kadar durur, yoksa bekleyen işler JOB_TURN'de bir döner.
const JOB_TIME := 3.5
const JOB_TURN := 6.0
const JOB_REST := 16.0
var _job := ""
var _job_age := 99.0
var _job_shown := {}
var _goal_have := 0.0
var _goal_pop := 0.0


func _ready() -> void:
	add_child(_view)
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_view)
	for i in W3Progress.COINS:
		_shown.append(game.progress.wallet[i])
		_pop.append(0.0)
	game.happened.connect(_on_event)


func _on_event(event: StringName, detail: Dictionary) -> void:
	match event:
		&"fell", &"lost", &"restored", &"knocked_out":
			if game.progress.skin in ["saatci", "subaru", "kyouma"]:
				_return_age = 0.0
				game.audio.play("hayalet", 0.75)
		&"denied":
			_note = detail.why
			_note_left = 2.2
		&"pasted":
			if detail.fresh:
				_stamp = {"name": W3Rules.mix(detail.id + "+" + detail.rule).get("name", "?"), "joke": W3Rules.mix(detail.id + "+" + detail.rule).get("text", ""), "tint": W3Rules.tint(detail.rule), "top": "YENİ KARIŞIM  %d/%d" % [game.progress.found.size(), W3Rules.all_mixes().size()]}
				_stamp_age = 0.0
			elif detail.id == "kurulum":
				_stamp = {"name": W3Rules.ARENA[detail.rule], "joke": "Kural arenada da geçerli.", "tint": W3Rules.tint(detail.rule), "top": "ARENAYA YAPIŞTI"}
				_stamp_age = 1.2
		&"shift":
			_shout = {"text": "%d. %s%s" % [detail.turn, W3Vardiya.PLAN[detail.id].name, "   BELALI TUR!" if detail.trouble != "" else ""], "tint": RetroUI.ACCENT_AMBER}
			_shout_age = 0.0
			if detail.turn == 1:
				_note = detail.how
				_note_left = 5.0
		&"shift_fail":
			_shout = {"text": "OLMADI" + ("   KASA GİTTİ: %s" % W3Progress.short(detail.pot) if detail.pot > 0.0 else "   baştan"), "tint": RetroUI.ACCENT_RED}
			_shout_age = 0.0
		&"shift_cash":
			_shout = {"text": "KASA SENİN  +%s" % W3Progress.short(detail.pot), "tint": RetroUI.ACCENT_GREEN}
			_shout_age = 0.0
		&"lap":
			var medal: String = "%.1f sn  %s" % [detail.time, W3Tracks.MEDALS[detail.medal]]
			if detail.first:
				var move: Dictionary = W3Tracks.MOVES[W3Tracks.data(detail.at).gift]
				_stamp = {"name": move.name, "joke": move.text, "tint": RetroUI.ACCENT_GREEN, "top": "TUR BİTTİ  %s  /  YENİ HAREKET" % medal}
				_stamp_age = 0.0
			elif detail.record:
				_stamp = {"name": medal, "joke": "Kopyaların da artık bu hızla koşuyor.", "tint": W3Tracks.MEDAL_TINTS[detail.medal], "top": "YENİ REKOR"}
				_stamp_age = 0.0
			else:
				_note = "%s   en iyi %.1f" % [medal, game.progress.best[detail.at]]
				_note_left = 2.6
		&"gold":
			_stamp = {"name": "GELİR +%%%d" % roundi(W3Tracks.GOLD_GAIN * 100.0), "joke": "Kalıcı. Hem de gizli. Kimseye söyleme.", "tint": RetroUI.ACCENT_AMBER, "top": "GİZLİ ALTIN KISAYOL  %d/%d" % [detail.count, W3Tracks.LIST.size()]}
			_stamp_age = 0.0
		&"combo" when not game.vardiya.chain:
			_queue_stamp({"name": detail.name, "joke": detail.text, "tint": W3Forms.tint(game.progress.form) if detail.baki else Color("d79bff"), "top": "BAKİ KOMBOSU" if detail.baki else "YENİ KOMBO", "pile": "KOMBO", "more": "Hepsi KATALOG'da yazıyor."})
		&"job" when not game.vardiya.chain:
			var row: Dictionary = W3Progress.job_list(detail.id).filter(func(item: Dictionary) -> bool: return item.id == detail.job)[0]
			# Seri gibi hiç durmayan sayaçlar şeridi kapmasın: az önce gösterilen iş bir süre öne gelmez.
			if detail.done or _clock - float(_job_shown.get(detail.job, -99.0)) > (JOB_REST if float(row.need) > 12.0 else 0.0):
				_job = detail.job
				_job_age = 0.0
				_job_shown[detail.job] = _clock
			if detail.done:
				var data := W3Progress.rooms()[W3Progress.room_index(detail.id)]
				_push_find({"head": "İŞ TAMAM  %d/%d" % [detail.count, W3Progress.job_list(detail.id).size()], "tint": RetroUI.ACCENT_GREEN, "text": "%s\n%s+%s %s" % [row.text, "+1 basamak   " if detail.count <= W3Progress.NEED else "", W3Progress.short(detail.prize), data.coin]})
		&"full_sheet":
			_queue_stamp({"name": "FİŞ BİTTİ", "joke": "Bu kata bir yavru geldi. Sen yokken de burada çalışır." if detail.pup else "Yavrulara yer kalmadı, parasını verdiler: +%s" % W3Progress.short(detail.prize), "tint": RetroUI.ACCENT_AMBER, "top": "%s  /  YEDİ İŞ TAMAM" % W3Kats.fact(detail.id, "NAME"), "pile": "FİŞ", "more": "Yedişer işin hepsi tamam."})
		&"cleared":
			_owed = detail.id
		&"wild":
			# Açılışı W3Kaos çizer: üstünde eski damga kalmasın.
			_stamp_age = 99.0
			_shout_age = 99.0
		&"wild_end":
			_owed = detail.id
			_pay_owed("+%s %s TOPLADIN" % [W3Progress.short(detail.sum), W3Progress.rooms()[W3Progress.room_index(detail.id)].coin])
			if not detail.peek.is_empty():
				_peek = detail.peek
				_peek_age = 0.0
		&"found" when not game.vardiya.chain:
			_push_find({"head": "YENİ: " + str(detail.name), "text": detail.text, "tint": RARE[mini(int(detail.rare), 5)]})
		&"shout":
			_shout = detail
			_shout_age = 0.0
		&"kat", &"kat_out":
			_pay_owed()
			_note_left = 0.0
			_peek_age = 99.0
			_wipe = 1.0
			_return_age = 1.0


func _push_find(card: Dictionary) -> void:
	card.left = 3.2
	_finds.append(card)
	if _finds.size() > 3:
		_finds.pop_front()


func _pay_owed(top := "") -> void:
	if _owed.is_empty():
		return
	_queue_stamp({"name": "YOL AÇILDI", "joke": "Beş basamağın hazır. Yedi işi de bitirirsen bir yavru bedava.", "tint": RetroUI.ACCENT_GREEN, "top": top if not top.is_empty() else str(W3Kats.fact(_owed, "NAME"))})
	_owed = ""


## Aynı anda gelen damgalar sıraya girer; coşku sürerken hepsi bekler.
## Aynı türden (pile) ikincisi sırada bekleyene eklenir: "12 KOMBO DAHA". Yüzlercesi art arda çıkmasın.
func _queue_stamp(what: Dictionary) -> void:
	if _stamp_age < STAMP or game.cosku.left > 0.0:
		for waiting in _later:
			if what.has("pile") and waiting.get("pile", "") == what.pile:
				waiting.count = int(waiting.get("count", 1)) + 1
				waiting.name = "%d %s DAHA" % [waiting.count, what.pile]
				waiting.joke = what.more
				waiting.top = "BİR ANDA"
				return
		_later.append(what)
	else:
		_stamp = what
		_stamp_age = 0.0


## Bekleyen ve ekrandaki yazıları siler (F2 denemesi başlarken ve biterken).
func hush() -> void:
	_later.clear()
	_finds.clear()
	_owed = ""
	_stamp_age = 99.0


func _process(delta: float) -> void:
	_clock += delta
	_return_age += delta
	_note_left -= delta
	_job_age += delta
	_goal_pop = maxf(0.0, _goal_pop - delta * 4.0)
	if not _returning():
		_stamp_age += delta
		_shout_age += delta
	_peek_age += delta
	_wipe = maxf(0.0, _wipe - delta * 2.6)
	_card = move_toward(_card, 0.0 if game.prompt.is_empty() else 1.0, delta * 8.0)
	if _stamp_age >= STAMP and not _later.is_empty() and game.cosku.left <= 0.0:
		_stamp = _later.pop_front()
		_stamp_age = 0.0
	for i in range(-1 if _kat_paused() else _finds.size() - 1, -1, -1):
		_finds[i].left -= delta
		if _finds[i].left <= 0.0:
			_finds.remove_at(i)
	for i in W3Progress.COINS:
		var goal := game.progress.wallet[i]
		if goal > _shown[i] + 0.5:
			_pop[i] = 1.0
		_pop[i] = maxf(0.0, _pop[i] - delta * 5.0)
		_shown[i] = goal if absf(goal - _shown[i]) < 1.0 else lerpf(_shown[i], goal, 1.0 - exp(-11.0 * delta))
	if game.boss != null:
		_boss_seen = lerpf(_boss_seen, game.boss.hp / game.boss.max_hp, 1.0 - exp(-4.0 * delta))
	else:
		_boss_seen = 1.0
	_view.visible = not game.held or _stamp_age < STAMP or game.has_node("Ders") and (game.get_node("Ders") as W3DersUI).shows_world()
	_view.queue_redraw()


func _draw_view() -> void:
	if game.kat != null:
		_draw_kat()
		_draw_news()
		return
	var far := _boss_far()
	# Odanın dibindeki Boss para listesinin altında kalmasın.
	if absf(far) > 150.0:
		_draw_purses()
	_draw_path()
	if absf(far) > 60.0 and far != INF:
		_draw_boss_way(far)
	_draw_depth()
	_draw_keys()
	if game.lane != null:
		_draw_lap()
		_say(Vector2(320, 346), "[%s] TEZGÂH    [%s] SALONA DÖN" % [W3Lines.key_name("w3_act"), W3Lines.key_name("w3_out")], RetroUI.TEXT_DIM, 9)
	if game.boss != null:
		_draw_boss()
	elif not game.prompt.is_empty() and not game.held:
		_draw_prompt()
	_draw_news()


func _returning() -> bool:
	return _return_age < RETURN_TIME and game.progress.skin in ["saatci", "subaru", "kyouma"]


## ÖLÜMDEN DÖNÜŞ / READING STEINER yalnız görsel. Tur saati, hatıra ve güvenli nokta normal akışta kalır.
func _draw_return() -> void:
	var u := _return_age / RETURN_TIME
	var fade := minf(1.0, (1.0 - u) * 3.0)
	var ink := RetroUI.INK_BLACK
	var at := Vector2(320, 76)
	if game.progress.skin == "kyouma":
		for i in 8:
			var shadow := Color(ink, 0.56 * fade * (1.0 - i / 8.0))
			_view.draw_rect(Rect2(0, 22 + i * 12, 640, 12), shadow)
			_view.draw_rect(Rect2(0, 348 - i * 9, 640, 9), shadow)
		var amber := Color("ff9326", fade)
		var green := Color("56f59a", fade * 0.75)
		for side: float in [-1.0, 1.0]:
			var line := PackedVector2Array([at])
			for j in 64:
				var x := j * 5.0
				var y := sin(x * 0.18 - u * 26.0) * maxf(0.0, 14.0 - absf(x - 240.0 * u) * 0.4)
				line.append(at + Vector2(side * x, y))
			_view.draw_polyline(line, Color(ink, fade), 3.5)
			_view.draw_polyline(line, green, 1.5)
		var box := Rect2(at - Vector2(68, 16), Vector2(136, 32))
		_view.draw_rect(box, Color("1a1318", fade * 0.92))
		_view.draw_rect(box, amber, false, 1.5)
		var meter := "1.048596" if u > 0.45 else "0.%06d" % (absi(hash(int(u * 40.0))) % 999999)
		_say(at + Vector2(0, 5), meter, Color("ffbe5c"), 15, fade)
		_say(at + Vector2(0, 34 - 4 * u), "DÜNYA ÇİZGİSİ KAYDI", Color("ffe09e"), 11, fade)
		return
	var tint := W3Forms.tint(game.progress.form)
	for i in 8:
		var shadow := Color(ink, 0.56 * fade * (1.0 - i / 8.0))
		_view.draw_rect(Rect2(0, 22 + i * 12, 640, 12), shadow)
		_view.draw_rect(Rect2(0, 348 - i * 9, 640, 9), shadow)
	# Dalganın iki ucu kalbe geri çekilir.
	for side: float in [-1.0, 1.0]:
		var line := PackedVector2Array([at])
		for j in 64:
			var x := j * 5.0
			var y := sin(x * 0.24 + u * 22.0) * maxf(0.0, 18.0 - absf(x - 276.0 * (1.0 - u)) * 0.48)
			line.append(at + Vector2(side * x, y))
		_view.draw_polyline(line, Color(ink, fade), 4.0)
		_view.draw_polyline(line, Color(tint, fade * 0.85), 1.5)
	_view.draw_circle(at, 19.0, Color(ink, fade))
	for i in 12:
		var unit := Vector2.from_angle(i * TAU / 12 - u * PI)
		_view.draw_line(at + unit * 15, at + unit * 18, Color(tint, fade), 2)
	var hand := Vector2.from_angle(-u * TAU * 2.0 - PI / 2)
	_view.draw_line(at, at + hand * 15, Color(RetroUI.TEXT_LIGHT, fade), 1.5)
	var gap := 8.0 * maxf(0.0, 1.0 - u * 3.5)
	for side: float in [-1.0, 1.0]:
		var root := at + Vector2(gap * side, 0)
		for row in 7:
			var width := 4 if row == 0 else mini(5, 7 - row)
			_view.draw_rect(Rect2(root + Vector2((1 if row == 0 else 0) * side, row * 2 - 6), Vector2(width * side * 2, 2)).abs(), Color(RetroUI.ACCENT_RED, fade))
	_say(at + Vector2(0, 34 - 4 * u), "AZ ÖNCE OLMADI" if game.progress.skin == "subaru" else "ÖLÜMDEN DÖNÜŞ", RetroUI.TEXT_LIGHT, 12, fade)


func _draw_news() -> void:
	if game.cosku.left > 0.0:
		_draw_wild()
	if _peek_age < PEEK_TIME:
		_draw_peek()
	if _returning():
		_draw_return()
	elif _shout_age < 1.5:
		var pop := 1.0 + 0.6 * pow(1.0 - clampf(_shout_age / 0.18, 0.0, 1.0), 2.0)
		_say(Vector2(320, 92), _shout.text, _shout.tint, int(17.0 * pop), clampf((1.5 - _shout_age) * 3.0, 0.0, 1.0))
	for i in (0 if _kat_paused() else _finds.size()):
		var item := _finds[i]
		var slide := 1.0 - clampf(minf(3.2 - item.left, item.left) * 5.0, 0.0, 1.0)
		var area := Rect2(454 + 190.0 * slide, 30 + i * 36, 178, 32)
		var tint: Color = item.tint
		_plate(area, 0.92)
		_view.draw_rect(Rect2(area.position, Vector2(3, 32)), tint)
		_text(area.position + Vector2(9, 12), str(item.head), tint, 9)
		_view.draw_multiline_string(THIN, area.position + Vector2(9, 21), str(item.text), HORIZONTAL_ALIGNMENT_LEFT, 166, 7, 2, RetroUI.TEXT_LIGHT)
	if _note_left > 0.0:
		_say(Vector2(320, 262), _note, RetroUI.ACCENT_AMBER, 11, minf(1.0, _note_left * 3.0))
	if _stamp_age < STAMP and not _returning():
		_draw_stamp()
	if _wipe > 0.0:
		for i in 9:
			var tall := 41.0 * clampf(_wipe * 2.2 - i * 0.13, 0.0, 1.0)
			_view.draw_rect(Rect2(0, i * 40.0, 640, tall), RetroUI.INK_BLACK)


func _kat_paused() -> bool:
	return game.kat is W3Kat and game.kat.paused()


## Kat oynanırken üstteki ortak şerit: para, hedef, tuşlar.
func _draw_kat() -> void:
	# Boss kendi şeridini kendi çizer.
	if game.kat is W3KatBoss:
		return
	var at := game.kat.index
	var data := W3Progress.rooms()[at]
	var p := game.progress
	_view.draw_rect(Rect2(0, 0, 640, 22), RetroUI.INK_BLACK)
	_view.draw_rect(Rect2(0, 0, 640, 20), RetroUI.HEADER_DARK)
	_view.draw_rect(Rect2(0, 20, 640, 1), data.coin_tint)
	W3Art.stamp(_view, data.coin_sheet, int(_clock * 7.0) % 4, Vector2(14, 10), W3Art.PX * (1.0 + 0.3 * _pop[at]))
	var purse := W3Progress.short(floorf(_shown[at]))
	_text(Vector2(26, 15), purse, data.coin_tint.lerp(Color.WHITE, _pop[at]), 13)
	_text(Vector2(34 + BOLD.get_string_size(purse, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x, 14), "+%s/sn" % (W3Progress.short(game.rate[at]) if game.rate[at] >= 10.0 else "%.1f" % game.rate[at]), RetroUI.TEXT_DIM, 8, THIN)
	if game.cosku.on(at) or p.wild_due(at):
		_draw_countdown(data.id, Rect2(158, 3, 318, 14))
	elif game.vardiya.chain:
		_draw_goal(data.id, p.jobs_done(at))
	else:
		_draw_jobs(data.id, p.jobs_done(at))
	var ready := 0
	for item: Dictionary in W3Kats.board(data.id):
		if p.row_shown(data.id, item) and p.row_cost(data.id, item) <= p.wallet[at]:
			ready += 1
	var shop := "[%s] TEZGÂH" % W3Lines.key_name("w3_act") + (" (%d)" % ready if ready > 0 else "")
	_text(Vector2(484, 14), shop, RetroUI.ACCENT_GREEN.lerp(Color.WHITE, 0.3 + 0.3 * sin(_clock * 5.0)) if ready > 0 else RetroUI.TEXT_DIM, 9)
	_text(Vector2(592, 14), "[%s] ÇIK" % W3Lines.key_name("w3_out"), RetroUI.TEXT_DIM, 9)


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

func _draw_countdown(kat: String, bar: Rect2) -> void:
	var fact: Dictionary = W3Kats.fact(kat, "WILD")
	var hot := RetroUI.ACCENT_RED.lerp(RetroUI.ACCENT_AMBER, 0.5 + 0.5 * sin(_clock * 9.0))
	_view.draw_rect(bar.grow(1.0), RetroUI.INK_BLACK)
	if game.cosku.left <= 0.0:
		_say(bar.get_center() + Vector2(0, 4), fact.get("wait", "BİR ŞEY GELİYOR..."), hot, 9)
		return
	_view.draw_rect(Rect2(bar.position, Vector2(bar.size.x * game.cosku.left / game.cosku.TIME, bar.size.y)), hot.darkened(0.35))
	_say(bar.get_center() + Vector2(0, 4), "%s   x%d PARA   %d" % [fact.name, int(game.cosku.PAY), ceili(game.cosku.left)], RetroUI.TEXT_LIGHT, 9)


## Kenarlar yanıp söner: ortası boş kalır, oyun görünür.
func _draw_wild() -> void:
	var hot := RetroUI.ACCENT_RED.lerp(RetroUI.ACCENT_AMBER, 0.5 + 0.5 * sin(_clock * 6.0))
	var top := 22.0 if game.kat != null else 0.0
	for i in 5:
		var glow := Color(hot, (0.34 - 0.06 * i) * (0.75 + 0.25 * sin(_clock * 11.0)))
		_view.draw_rect(Rect2(i * 3.0, top, 3, 360.0 - top), glow)
		_view.draw_rect(Rect2(637.0 - i * 3.0, top, 3, 360.0 - top), glow)
		_view.draw_rect(Rect2(15, 357.0 - i * 3.0, 610, 3), glow)
	if game.kat == null:
		_draw_countdown(W3Progress.rooms()[game.cosku.at].id, Rect2(161, 26, 318, 14))


## Zemin çatlar, alt katın yaratığı kafasını uzatıp laf atar, geri iner.
func _draw_peek() -> void:
	var t := _peek_age
	var rise := clampf((t - 0.25) * 4.0, 0.0, 1.0) * clampf((PEEK_TIME - t) * 4.0, 0.0, 1.0)
	var open := clampf(t * 6.0, 0.0, 1.0) * clampf((PEEK_TIME - t) * 5.0, 0.0, 1.0)
	var mid := Vector2(500, 360)
	var hole := PackedVector2Array()
	for i in 13:
		var turn := PI + PI * i / 12.0
		hole.append(mid + Vector2(cos(turn) * 104.0, sin(turn) * (40.0 + 18.0 * (i % 2))) * open)
	if open > 0.1:
		var rim := PackedVector2Array()
		for spot in hole:
			rim.append(mid + (spot - mid) * 1.1)
		_view.draw_colored_polygon(rim, RetroUI.TEXT_LIGHT)
		_view.draw_colored_polygon(hole, RetroUI.INK_BLACK)
	var cell := W3Art.cell(_peek.sheet, _peek.frame).size
	var size := PEEK_HIGH / maxf(cell.x, cell.y) * float(_peek.get("zoom", 1.0))
	var at := mid + Vector2(sin(_clock * 21.0) * 1.2, PEEK_HIGH * (0.5 - 0.92 * rise))
	if rise > 0.0:
		W3Art.stamp(_view, _peek.sheet, int(_peek.frame) + int(_clock * 8.0) % int(_peek.frames), at, size)
	if t < 0.55 or t > PEEK_TIME - 0.3:
		return
	var room := THIN.get_multiline_string_size(_peek.line, HORIZONTAL_ALIGNMENT_LEFT, 190, 12)
	var paper := Rect2(Vector2(mid.x - 116.0 - room.x, 292.0 - room.y * 0.5), room + Vector2(14, 10))
	_view.draw_rect(paper.grow(1.5), RetroUI.INK_BLACK)
	_view.draw_rect(paper, RetroUI.TEXT_LIGHT)
	_view.draw_colored_polygon(PackedVector2Array([Vector2(paper.end.x, 288), Vector2(paper.end.x + 16, 296), Vector2(paper.end.x, 300)]), RetroUI.TEXT_LIGHT)
	_view.draw_multiline_string(THIN, paper.position + Vector2(7, 14), _peek.line, HORIZONTAL_ALIGNMENT_LEFT, 190, 12, -1, RetroUI.INK_BLACK)


## İş zinciri: yedi kutu ve TEK hedef. İlerledikçe parlar; saat ya da can yalnız işliyorsa görünür.
func _draw_goal(kat: String, count: int) -> void:
	var v := game.vardiya
	for i in W3Progress.job_list(kat).size():
		var spot := Rect2(150 + i * 9 + (4 if i >= W3Progress.NEED else 0), 7, 7, 7)
		_view.draw_rect(spot.grow(1.0), RetroUI.INK_BLACK)
		_view.draw_rect(spot, (RetroUI.ACCENT_GREEN if i < W3Progress.NEED else RetroUI.ACCENT_AMBER) if i < count else (Color.WHITE.lerp(RetroUI.CHIP, 0.5 + 0.5 * sin(_clock * 5.0)) if i == count and not v.warm else RetroUI.CHIP))
	var bar := Rect2(222, 2, 254, 16)
	if v.phase != "tur":
		_view.draw_rect(bar, RetroUI.INK_BLACK)
		_say(bar.get_center() + Vector2(0, 4), "İZLE, SIRA SENDE" if game.showing else "", RetroUI.TEXT_LIGHT, 9)
		return
	if v.have > _goal_have:
		_goal_pop = 1.0
	_goal_have = v.have
	var share := clampf(v.have / v.need, 0.0, 1.0)
	var worry: bool = v.uses_time() and v.left < 8.0 or not v.untimed() and not v.uses_time() and v.hearts == 1
	var tint := RetroUI.ACCENT_RED.lerp(RetroUI.ACCENT_AMBER, 0.5 + 0.5 * sin(_clock * 12.0)) if worry else RetroUI.PEN_GREEN
	_view.draw_rect(bar.grow(1.0 + _goal_pop), RetroUI.ACCENT_AMBER if _goal_pop > 0.0 else RetroUI.INK_BLACK)
	_view.draw_rect(bar, RetroUI.INK_BLACK)
	_view.draw_rect(Rect2(bar.position, Vector2(bar.size.x * share, bar.size.y)), tint.lerp(Color.WHITE, 0.5 * _goal_pop))
	var tally := "%d/%d" % [int(v.have), int(v.need)]
	if v.uses_time():
		tally += "   %d sn" % ceili(maxf(0.0, v.left))
	var wide := BOLD.get_string_size(tally, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	if not v.untimed() and not v.uses_time():
		for i in W3Vardiya.HEARTS:
			var spot := bar.end - Vector2(8.0 + i * 10.0, 8.0)
			_view.draw_rect(Rect2(spot - Vector2(4, 4), Vector2(8, 8)), RetroUI.INK_BLACK)
			_view.draw_rect(Rect2(spot - Vector2(3, 3), Vector2(6, 6)), RetroUI.ACCENT_RED if i < v.hearts else RetroUI.CHIP)
		wide += 34.0
	var words: String = v.goal.text
	var size := 11
	while size > 7 and BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > bar.size.x - wide - 16.0:
		size -= 1
	_text(Vector2(bar.position.x + 5, 14), words, RetroUI.TEXT_LIGHT, size)
	_text(Vector2(bar.end.x - 5 - wide, 14), tally, RetroUI.ACCENT_AMBER.lerp(Color.WHITE, _goal_pop), 11)
	if v.uses_time():
		_view.draw_rect(Rect2(0, 20, 640.0 * clampf(v.left / v.time, 0.0, 1.0), 2), RetroUI.ACCENT_RED if worry else RetroUI.ACCENT_GREEN)


# Geçiş fişinin şeridi: beş yeşil kutu yolu açar, son ikisi yavru içindir. Yanında tek bir iş yazar.
func _draw_jobs(kat: String, count: int) -> void:
	var p := game.progress
	var list := W3Progress.job_list(kat)
	for i in list.size():
		var spot := Vector2(158 + i * 10 + (5 if i >= W3Progress.NEED else 0), 6)
		var pop := 2.0 * clampf(1.0 - _job_age * 2.0, 0.0, 1.0) if i == count - 1 else 0.0
		_view.draw_rect(Rect2(spot, Vector2(8, 8)).grow(1.0 + pop), RetroUI.INK_BLACK)
		_view.draw_rect(Rect2(spot, Vector2(8, 8)).grow(pop), (RetroUI.ACCENT_GREEN if i < W3Progress.NEED else RetroUI.ACCENT_AMBER) if i < count else RetroUI.CHIP)
	var open := list.filter(func(item: Dictionary) -> bool: return not p.job_done(kat, item))
	var row := {}
	if _job_age < JOB_TIME:
		for item: Dictionary in list:
			if item.id == _job:
				row = item
	# Vardiya sürerken yer onundur; ilerleyen iş kısa süre öne çıkar.
	if row.is_empty() and game.vardiya.phase == "tur":
		_draw_shift(Rect2(240, 3, 236, 14))
		return
	if row.is_empty():
		if open.is_empty():
			_text(Vector2(244, 14), "FİŞ BİTTİ", RetroUI.ACCENT_GREEN, 9)
			return
		row = open[int(_clock / JOB_TURN) % open.size()]
	var bar := Rect2(240, 3, 236, 14)
	var done := p.job_done(kat, row)
	_view.draw_rect(bar, RetroUI.INK_BLACK)
	_view.draw_rect(Rect2(bar.position, Vector2(bar.size.x * p.job_count(kat, row.id) / float(row.need), 14)), RetroUI.ACCENT_GREEN.darkened(0.35))
	var flash := clampf(1.0 - _job_age * 1.5, 0.0, 1.0) if row.id == _job else 0.0
	_text(bar.position + Vector2(6, 11), str(row.text), RetroUI.TEXT_LIGHT.lerp(RetroUI.ACCENT_AMBER, flash), 9)
	var tally := "TAMAM" if done else "%d/%d" % [int(p.job_count(kat, row.id)), int(row.need)]
	_text(Vector2(bar.end.x - 5 - BOLD.get_string_size(tally, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x, 14), tally, RetroUI.ACCENT_GREEN if done else RetroUI.TEXT_LIGHT, 9)


## Vardiya: solda hedef ve kaç tane kaldığı, altta saat ("sure", "ekle"), sağda can ("can"). Son saniyelerde kızarır.
func _draw_shift(bar: Rect2) -> void:
	var v := game.vardiya
	var share := clampf(v.have / v.need, 0.0, 1.0)
	var worry: bool = v.uses_time() and v.left < 8.0 or v.plan.mode == "ip" and v.goal.job == "" and share < 0.2 or v.plan.mode == "can" and v.hearts == 1
	var tint := RetroUI.ACCENT_RED.lerp(RetroUI.ACCENT_AMBER, 0.5 + 0.5 * sin(_clock * 12.0)) if worry else RetroUI.SHIELD_BLUE.darkened(0.35)
	_view.draw_rect(bar, RetroUI.INK_BLACK)
	_view.draw_rect(Rect2(bar.position, Vector2(bar.size.x * share, bar.size.y)), tint)
	_text(bar.position + Vector2(5, 11), "%d. %s: %s" % [v.turn, v.plan.name, v.goal.text], RetroUI.TEXT_LIGHT, 9)
	var tally := "%d/%d" % [int(v.have), int(v.need)]
	if v.plan.mode == "ip" and v.goal.job == "":
		tally = "%%%d" % int(share * 100.0)
	elif v.uses_time():
		tally += "  %d sn" % ceili(maxf(0.0, v.left))
	var wide := BOLD.get_string_size(tally, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
	if v.plan.mode == "can":
		for i in W3Vardiya.HEARTS:
			var spot := bar.end - Vector2(8.0 + i * 9.0, 7.0)
			_view.draw_rect(Rect2(spot - Vector2(3.5, 3.5), Vector2(7, 7)), RetroUI.INK_BLACK)
			_view.draw_rect(Rect2(spot - Vector2(2.5, 2.5), Vector2(5, 5)), RetroUI.ACCENT_RED if i < v.hearts else RetroUI.CHIP)
		wide += 30.0
	_text(Vector2(bar.end.x - 5 - wide, 14), tally, RetroUI.TEXT_LIGHT, 9)
	if v.uses_time():
		_view.draw_rect(Rect2(0, 20, 640.0 * clampf(v.left / v.time, 0.0, 1.0), 2), RetroUI.ACCENT_RED if worry else RetroUI.ACCENT_GREEN)
	if v.pot > 0.0:
		_say(Vector2(558, 34), "KASA  %s" % W3Progress.short(v.pot), RetroUI.ACCENT_AMBER, 10)


# Kâğıt fiş: makinenin önünde ve iskelede, kartın sağında asılı durur.
func _draw_sheet(kat: String) -> void:
	var p := game.progress
	var list := W3Progress.job_list(kat)
	var lift := 1.0 - pow(1.0 - _card, 3.0)
	var area := Rect2(roundf(640.0 - 180.0 * lift), 104, 172, 42 + list.size() * 13)
	_view.draw_rect(Rect2(area.position + Vector2(3, 3), area.size), Color(0, 0, 0, 0.35))
	_view.draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
	_view.draw_rect(area, RetroUI.STICKER)
	# Yırtık alt kenar
	for i in 14:
		var x := area.position.x + i * area.size.x / 14.0
		_view.draw_colored_polygon(PackedVector2Array([Vector2(x, area.end.y), Vector2(x + area.size.x / 28.0, area.end.y + 4), Vector2(x + area.size.x / 14.0, area.end.y)]), RetroUI.STICKER)
	_text(area.position + Vector2(8, 13), "GEÇİŞ FİŞİ", RetroUI.TEXT_DARK, 11)
	var count := p.jobs_done(W3Progress.room_index(kat))
	# Vardiyalı katta işler sırayla oynanır: sıradaki işaretlidir.
	var open := list.filter(func(item: Dictionary) -> bool: return not p.job_done(kat, item))
	var next: String = open[0].id if W3Vardiya.has(kat) and not open.is_empty() else ""
	var tally := "%d/%d" % [count, list.size()]
	_text(Vector2(area.end.x - 8 - BOLD.get_string_size(tally, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x, area.position.y + 13), tally, RetroUI.PEN_RED, 11)
	_view.draw_dashed_line(area.position + Vector2(8, 18), Vector2(area.end.x - 8, area.position.y + 18), RetroUI.PENCIL, 1.0, 3.0)
	for i in list.size():
		var item: Dictionary = list[i]
		var done := p.job_done(kat, item)
		var at := area.position + Vector2(8, 30 + i * 13)
		if item.id == next:
			_view.draw_rect(Rect2(area.position.x + 3, at.y - 10, area.size.x - 6, 13), Color(RetroUI.ACCENT_AMBER, 0.45 + 0.15 * sin(_clock * 4.0)))
		_view.draw_rect(Rect2(at + Vector2(0, -7), Vector2(7, 7)), RetroUI.PENCIL, false, 1.0)
		if done:
			_view.draw_polyline(PackedVector2Array([at + Vector2(0, -5), at + Vector2(3, -1), at + Vector2(9, -10)]), RetroUI.PEN_RED, 2.0)
		_text(at + Vector2(12, 0), str(item.text), RetroUI.PENCIL if done else RetroUI.TEXT_DARK, 8, THIN)
		if not done:
			var left := "%d/%d" % [int(p.job_count(kat, item.id)), int(item.need)]
			_text(Vector2(area.end.x - 8 - BOLD.get_string_size(left, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x, at.y), left, RetroUI.TEXT_DARK, 8)
	_text(Vector2(area.position.x + 8, area.end.y - 4), "yol açık, 7 iş = yavru" if count >= W3Progress.NEED else "5 iş yolu açar, 7 iş = yavru", RetroUI.PEN_BLUE, 8)


## [E] kartı: ne satıldığı, kaça olduğu ve alıp alamayacağın. Almak için basmak gerekir.
func _draw_prompt() -> void:
	var item := game.prompt
	if item.has("kat"):
		_draw_sheet(item.kat)
	var text := str(item.text)
	var wide := clampf(maxf(THIN.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x, BOLD.get_string_size(item.title, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x) + 24.0, 200.0, 420.0)
	var lift := 1.0 - pow(1.0 - _card, 3.0)
	var area := Rect2(roundf(320.0 - wide * 0.5), 44.0 - 24.0 * (1.0 - lift), wide, 52)
	_view.draw_rect(Rect2(area.position + Vector2(3, 3), area.size), Color(0, 0, 0, 0.35))
	_view.draw_rect(area.grow(2.0), RetroUI.INK_BLACK)
	_view.draw_rect(area, RetroUI.PANEL_BEIGE)
	_view.draw_rect(Rect2(area.position, Vector2(wide, 17)), RetroUI.HEADER_DARK)
	_text(area.position + Vector2(8, 13), item.title, RetroUI.TEXT_LIGHT, 12)
	_text(area.position + Vector2(8, 28), text, RetroUI.TEXT_DARK, 9, THIN)
	var key := "[%s] " % W3Lines.key_name("w3_act")
	if item.has("cost"):
		var data := W3Progress.rooms()[item.coin]
		var rich: bool = game.progress.wallet[item.coin] >= item.cost
		W3Art.stamp(_view, data.coin_sheet, 0, area.position + Vector2(14, 41), W3Art.PX * 0.9)
		_text(area.position + Vector2(24, 45), "%s %s" % [W3Progress.short(item.cost), data.coin], RetroUI.TEXT_DARK, 10)
		var words: String = key + "ÖDE" if rich else "%s eksik" % W3Progress.short(ceilf(item.cost - game.progress.wallet[item.coin]))
		_key_chip(Vector2(area.end.x - 6, area.position.y + 34), words, RetroUI.ACCENT_GREEN if rich else RetroUI.PEN_RED)
	elif item.has("act"):
		_key_chip(Vector2(area.end.x - 6, area.position.y + 34), key + str({"kat": "OYNA", "step": "DİZ", "rule": "SEÇ"}.get(item.id, "AÇ")), RetroUI.ACCENT_GREEN)


func _key_chip(right: Vector2, words: String, tint: Color) -> void:
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 12.0
	var area := Rect2(right - Vector2(wide, 0), Vector2(wide, 14))
	_view.draw_rect(area.grow(1.0), RetroUI.INK_BLACK)
	_view.draw_rect(area, tint)
	_text(area.position + Vector2(6, 11), words, RetroUI.INK_BLACK if tint == RetroUI.ACCENT_GREEN else Color.WHITE, 10)


func _plate(area: Rect2, alpha := 0.82) -> void:
	_view.draw_rect(area.grow(1.0), Color(RetroUI.INK_BLACK, alpha))
	_view.draw_rect(area, Color(RetroUI.HEADER_DARK, alpha))
	_view.draw_rect(Rect2(area.position, Vector2(area.size.x, 1)), Color(RetroUI.CHIP, alpha))


func _text(at: Vector2, words: String, tint: Color, size := 10, font: Font = BOLD) -> void:
	_view.draw_string(font, at.round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func _say(at: Vector2, words: String, tint: Color, size: int, alpha := 1.0) -> void:
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var spot := (at - Vector2(wide * 0.5, 0)).round()
	_view.draw_string_outline(BOLD, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, Color(RetroUI.INK_BLACK, alpha))
	_view.draw_string(BOLD, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(tint, alpha))


func _draw_purses() -> void:
	var count := game.progress.opened
	var wide := 72
	for i in count:
		if game.progress.passive(i) > 0.0:
			wide = 122
	# Kat arttıkça satırlar sıklaşır, sütun 210 pikseli geçmez.
	var tall := minf(17.0, 200.0 / count)
	_plate(Rect2(8, 8, wide, 6 + count * tall))
	for i in count:
		var data := W3Progress.rooms()[i]
		var y := 11.5 + (i + 0.5) * tall
		W3Art.stamp(_view, data.coin_sheet, int(_clock * 7.0) % 4 if game.here != null and game.here.index == i else 0, Vector2(19, y), W3Art.PX * (1.0 + 0.25 * _pop[i]))
		_text(Vector2(30, y + 4), W3Progress.short(floorf(_shown[i])), data.coin_tint.lerp(Color.WHITE, _pop[i]), 12)
		var income := game.progress.passive(i)
		if income > 0.0:
			var words := "+%s/sn" % (W3Progress.short(income) if income >= 10.0 else "%.1f" % income)
			_text(Vector2(126 - THIN.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x, y + 3), words, RetroUI.TEXT_DIM, 8, THIN)


## Bu odadaki yenilmemiş derin Boss'a yatay uzaklık (sağdaysa artı); yoksa INF.
func _boss_far() -> float:
	if game.here == null or game.here == game.arena or game.progress.boss_waiting(game.here.index) == "":
		return INF
	return game.here.data.inward(W3Room.DEEP_AT) - game.player.position.x


func _draw_boss_way(far: float) -> void:
	var words := "BOSS: %s" % W3Kats.fact(game.progress.boss_waiting(game.here.index), "NAME")
	words = "<<  " + words if far < 0.0 else words + "  >>"
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 16.0
	var area := Rect2(roundf(320.0 - wide * 0.5 + signf(far) * 4.0 * absf(sin(_clock * 4.0))), 26, wide, 14)
	_view.draw_rect(area.grow(1.0), RetroUI.INK_BLACK)
	_view.draw_rect(area, RetroUI.ACCENT_RED)
	_text(area.position + Vector2(8, 11), words, Color.WHITE, 10)


# Gezginin adres çubuğu.
func _draw_path() -> void:
	var path := "C:\\Masaüstü"
	if game.here != null:
		path = game.here.data.path
	elif game.lane != null:
		path = "C:\\Oyunlar\\" + str(game.lane.info.file)
	elif game.player.position.y > 40.0:
		path = "C:\\Merdiven Boşluğu\\%d KB derinde" % int(game.player.position.y)
	var wide := maxf(190.0, THIN.get_string_size(path, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 30.0)
	var area := Rect2(roundf(320.0 - wide * 0.5), 8, wide, 15)
	_view.draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
	_view.draw_rect(area, RetroUI.PANEL_BEIGE)
	_view.draw_rect(Rect2(area.position + Vector2(5, 3), Vector2(10, 9)), Color("e0a92e"))
	_view.draw_rect(Rect2(area.position + Vector2(5, 5), Vector2(10, 7)), RetroUI.ACCENT_AMBER)
	_text(area.position + Vector2(20, 11), path, RetroUI.TEXT_DARK, 9, THIN)


func _draw_depth() -> void:
	const X := 626.0
	const TOP := 34.0
	const TALL := 236.0
	# İkinci kuyu açılana dek dipte Boss görünür.
	var below := game.progress.below_open()
	var pit := W3Arena.info().floor_y()
	var full := game.rooms[-1].data.floor_y() if below else pit
	_view.draw_rect(Rect2(X - 2, TOP - 2, 6, TALL + 4), Color(RetroUI.INK_BLACK, 0.7))
	_view.draw_rect(Rect2(X, TOP, 2, TALL), RetroUI.CHIP)
	_view.draw_rect(Rect2(X, TOP, 2, TALL * minf(1.0, game.ladder_bottom() / full)), RetroUI.ACCENT_GREEN)
	for room in game.rooms:
		if room.index >= W3Progress.HATCH_ROOMS and not below:
			continue
		var y := TOP + TALL * room.data.floor_y() / full
		var known := room.index <= game.progress.opened
		_view.draw_rect(Rect2(X - 3, y - 3, 8, 6), RetroUI.INK_BLACK)
		_view.draw_rect(Rect2(X - 2, y - 2, 6, 4), room.data.coin_tint if room.is_open() else (RetroUI.TEXT_DIM if known else RetroUI.CHIP))
		if game.progress.boss_waiting(room.index) != "":
			_view.draw_rect(Rect2(X - 4, y - 4, 10, 8), RetroUI.ACCENT_RED if fmod(_clock, 0.8) < 0.5 else Color.WHITE)
		var glued := game.pasted(room)
		if glued != "":
			_view.draw_circle(Vector2(X + 9, y), 2.5, W3Rules.tint(glued))
	_view.draw_rect(Rect2(X - 3, TOP + TALL * pit / full - 4, 8, 8), RetroUI.ACCENT_RED if game.progress.boss_wins == 0 else RetroUI.ACCENT_GREEN)
	var me := TOP + TALL * clampf(game.player.position.y / full, 0.0, 1.0)
	_view.draw_colored_polygon(PackedVector2Array([Vector2(X - 5, me), Vector2(X - 12, me - 4), Vector2(X - 12, me + 4)]), RetroUI.ACCENT_AMBER)


# Tur saati, madalya süreleri, kayıt noktaları. Tezgâhların önündeyken en iyi tur ve kopyalar.
func _draw_lap() -> void:
	var track := game.lane
	var p := game.progress
	var times: Array = track.info.times
	var area := Rect2(230, 27, 180, 30)
	_plate(area)
	if not track.running:
		if not track.is_unlocked():
			_say(area.get_center() + Vector2(0, 4), "PARKUR KİLİTLİ", RetroUI.ACCENT_RED, 11)
		elif p.laps[track.index] == 0:
			_say(area.get_center() + Vector2(0, -2), str(track.info.name), RetroUI.TEXT_LIGHT, 10)
			_say(area.get_center() + Vector2(0, 11), "BAŞLA kapısından geç", RetroUI.ACCENT_GREEN, 8)
		else:
			var medal := W3Tracks.medal(track.index, p.best[track.index])
			_text(area.position + Vector2(8, 12), "EN İYİ %.1f" % p.best[track.index], W3Tracks.MEDAL_TINTS[medal], 10)
			_text(area.position + Vector2(96, 12), W3Tracks.MEDALS[medal], W3Tracks.MEDAL_TINTS[medal], 10)
			_text(area.position + Vector2(8, 24), "%d kopya koşuyor  +%s/sn" % [p.copies(track.index), "%.1f" % p.copy_income(track.index) if p.copy_income(track.index) < 10.0 else W3Progress.short(p.copy_income(track.index))], RetroUI.TEXT_DIM, 8)
		return
	var now := W3Tracks.medal(track.index, track.time)
	_text(area.position + Vector2(8, 21), "%.1f" % track.time, W3Tracks.MEDAL_TINTS[now], 18)
	for i in 2:
		var goal: float = times[1 - i]
		var alive := track.time <= goal
		_text(area.position + Vector2(72, 11 + i * 12), "%s %d" % [W3Tracks.MEDALS[2 - i], int(goal)], W3Tracks.MEDAL_TINTS[2 - i] if alive else RetroUI.CHIP, 8)
	for i in track.stops.size():
		var box := Rect2(area.position + Vector2(138 + i * 12, 5), Vector2(9, 9))
		_view.draw_rect(box, RetroUI.INK_BLACK)
		_view.draw_rect(box.grow(-1), RetroUI.ACCENT_GREEN if i < track.stop else RetroUI.CHIP)
	if track.falls > 0:
		_text(area.position + Vector2(138, 25), "%d düşüş" % track.falls, RetroUI.ACCENT_RED, 8)
	if track.can_carry():
		_say(Vector2(320, 76), "[X] BULDOK TAŞISIN  +%d sn" % int(W3Track.CARRY_COST), RetroUI.ACCENT_AMBER, 11)


## Defterin yeri (Buldok'un dersi gösterir).
func book_area() -> Rect2:
	return Rect2(494, 318, 138, 34)


func _draw_keys() -> void:
	var ready := game.progress.owed()
	var words := "[%s] DEFTER" % SettingsManager.key_name(&"tree")
	var tint := RetroUI.TEXT_DIM
	if ready > 0:
		words += "  %d KART SEÇ" % ready
		tint = RetroUI.ACCENT_GREEN.lerp(Color.WHITE, 0.3 + 0.3 * sin(_clock * 5.0))
	_plate(book_area(), 0.7)
	_text(Vector2(500, 331), words, tint, 8)
	_text(Vector2(500, 345), "[%s] KATALOG" % SettingsManager.key_name(&"slopdex"), RetroUI.TEXT_DIM, 8)


func _draw_boss() -> void:
	var boss := game.boss
	var area := Rect2(150, 34, 340, 10)
	_view.draw_rect(area.grow(2.0), RetroUI.INK_BLACK)
	_view.draw_rect(area, Color("3a2030"))
	_view.draw_rect(Rect2(area.position, Vector2(area.size.x * _boss_seen, area.size.y)), Color.WHITE)
	_view.draw_rect(Rect2(area.position, Vector2(area.size.x * boss.hp / boss.max_hp, area.size.y)), [Color("9a8cff"), Color("ff9a5c"), RetroUI.ACCENT_RED][boss.page])
	for edge: float in [1.0 - W3Boss.SHARES[0], W3Boss.SHARES[2]]:
		_view.draw_rect(Rect2(area.position.x + area.size.x * edge - 1.0, area.position.y - 2.0, 2, area.size.y + 4.0), RetroUI.INK_BLACK)
	_say(Vector2(320, 57), "ÜCRETSİZ_FULL_KURULUM.EXE   %s %d/3" % [W3Boss.FORMS[boss.page], boss.page + 1], RetroUI.TEXT_LIGHT, 10)
	var head := boss.title()
	if not head.is_empty() and (boss.clock < 1.9 or boss.move == W3Boss.Move.ROBOT):
		_say(Vector2(320, 76), head.text, head.tint, 14, minf(1.0, (1.9 - boss.clock) * 3.0) if boss.move != W3Boss.Move.ROBOT else 1.0)
	_draw_cuts(boss)
	var order := boss.banner()
	if order != "":
		var wide := BOLD.get_string_size(order, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 26.0
		_view.draw_rect(Rect2(320 - wide * 0.5, 86, wide, 22), Color(RetroUI.INK_BLACK, 0.88))
		_view.draw_rect(Rect2(320 - wide * 0.5, 86, 3, 22), RetroUI.ACCENT_AMBER)
		_say(Vector2(320, 101), order, RetroUI.ACCENT_AMBER.lerp(Color.WHITE, 0.3 + 0.3 * sin(_clock * 6.0)), 12)
	elif boss.note_left > 0.0:
		_say(Vector2(320, 100), boss.note, RetroUI.ACCENT_RED, 12, minf(1.0, boss.note_left * 3.0))
	for i in game.arena.most_hearts:
		var spot := Vector2(320 + (i - (game.arena.most_hearts - 1) * 0.5) * 18.0, 312)
		var full := i < game.arena.hearts
		_view.draw_rect(Rect2(spot - Vector2(7, 7), Vector2(14, 14)), RetroUI.INK_BLACK)
		_view.draw_rect(Rect2(spot - Vector2(6, 6), Vector2(12, 12)), Color("3f74d8") if full else Color("2b2638"))
		if full:
			_view.draw_rect(Rect2(spot - Vector2(3, 6), Vector2(6, 4)), Color("cfd6ea"))
			_view.draw_rect(Rect2(spot - Vector2(4, 0), Vector2(8, 5)), RetroUI.STICKER)


## Beş makas: dolan her biri bir kesik hakkıdır. Üstünde kombo, kalan süresi ve makası kaç kat hızlandırdığı yazar.
func _draw_cuts(boss: W3Boss) -> void:
	# Kalplerin solunda durur: ortada olsa yerdeki oyuncunun üstüne binerdi.
	var right := 320.0 - game.arena.most_hearts * 9.0 - 20.0
	for i in W3Boss.MOST_CUTS:
		var spot := Vector2(right + (i - W3Boss.MOST_CUTS + 1) * 20.0, 311)
		var full := clampf(boss.cuts - i, 0.0, 1.0)
		W3Art.stamp(_view, "boss_makas", int(full >= 0.999), spot, W3Art.PX * (1.0 if full < 0.999 else 1.12 + 0.04 * sin(_clock * 5.0 + i)))
		if full > 0.0 and full < 0.999:
			_view.draw_rect(Rect2(spot + Vector2(-8, 9), Vector2(16, 3)), RetroUI.INK_BLACK)
			_view.draw_rect(Rect2(spot + Vector2(-7, 10), Vector2(14 * full, 1)), Color("eef2ff"))
	if boss.combo < 1:
		return
	var heat := clampf((boss.speed() - 1.0) / (W3Boss.FASTEST - 1.0), 0.0, 1.0)
	var tint := Color("eef2ff").lerp(Color("ff9a3c"), heat)
	var at := Vector2(52, 300)
	var beat := 1.0 + 0.05 * sin(_clock * (6.0 + 10.0 * heat))
	_view.draw_rect(Rect2(at - Vector2(40, 27), Vector2(80, 45)), Color(RetroUI.INK_BLACK, 0.82))
	_view.draw_rect(Rect2(at - Vector2(40, 27), Vector2(3, 45)), tint)
	_say(at + Vector2(0, -1), "%d KOMBO" % boss.combo, tint, int(15.0 * beat))
	_say(at + Vector2(0, 11), "MAKAS x%.1f" % boss.speed(), tint, 9)
	_view.draw_rect(Rect2(at + Vector2(-34, 14), Vector2(68.0 * clampf(boss.combo_left / W3Boss.COMBO_TIME, 0.0, 1.0), 2)), tint)


func _draw_stamp() -> void:
	var t := _stamp_age
	var slide := clampf(t / 0.16, 0.0, 1.0) * clampf((STAMP - t) / 0.25, 0.0, 1.0)
	var tint: Color = _stamp.tint
	var mid := 128.0
	_view.draw_rect(Rect2(0, mid - 34 * slide, 640, 68 * slide), Color(RetroUI.INK_BLACK, 0.86))
	_view.draw_rect(Rect2(0, mid - 34 * slide, 640, 2), tint)
	_view.draw_rect(Rect2(0, mid + 34 * slide - 2, 640, 2), tint)
	if slide < 0.9:
		return
	var hit := 1.0 + 1.6 * pow(1.0 - clampf((t - 0.1) / 0.22, 0.0, 1.0), 2.0)
	_say(Vector2(320, mid - 18), _stamp.top, RetroUI.TEXT_LIGHT, 9)
	var size := int(24.0 * hit)
	var wide := BOLD.get_string_size(_stamp.name, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if wide > 610.0 and hit < 1.05:
		size = int(size * 610.0 / wide)
	_say(Vector2(320, mid + 8), _stamp.name, tint, size)
	_say(Vector2(320, mid + 26), _stamp.joke, RetroUI.TEXT_DIM, 10)
