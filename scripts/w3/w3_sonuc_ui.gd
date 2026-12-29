class_name W3SonucUI
extends CanvasLayer
## SONUÇ: iş zincirinde her turdan sonra açılır (w3_vardiya.gd _report). Bu tur ne kazandırdı, geçen turdan kaç kat iyi, ne bulundu,
## parana ne yetiyor: üç geliştirme buradan tıklanıp alınır, DEVAM sıradaki işi başlatır. Oyun o sırada durur (game.held).
## Zincir sürerken bulunan şeyler ve kombolar ekrana bildirim olarak düşmez, burada resimleriyle toplanır.

const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const THIN := preload("res://assets/fonts/sloppy.ttf")
const Hud := preload("res://scripts/w3/w3_hud_ui.gd")
const GUARD := 0.35
const OFFERS := 3
const GOOD: Array[String] = ["Bunu ben de yapardım. Yapmadım ama yapardım.", "Fişe pati bastım. Sayılır.", "Güzel iş. Mamayı ben alırım.", "Müdür görse ağlardı. İyi manada.", "Saydım, tamam. Dörde kadar sayabiliyorum."]
const BAD: Array[String] = ["Olsun. Geliştirme al, yine gel.", "Az kalmıştı. Ben hep az kalıyorum.", "Saat bozuk bence. Bir şey al, tekrar.", "Kaldığın yerden sürer. Ben bekledim."]

var game: W3Game
var _view := Control.new()
var _data := {}
var _offers: Array[Dictionary] = []
var _finds: Array[Dictionary] = []
var _line := ""
var _age := 0.0
var _clock := 0.0
var _hot := -1
var _pop: Array[float] = [0.0, 0.0, 0.0]
var _no := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	add_child(_view)
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_STOP
	_view.draw.connect(_draw_view)
	_view.gui_input.connect(_on_input)
	game.happened.connect(_on_event)


func _on_event(event: StringName, detail: Dictionary) -> void:
	match event:
		&"goal_done":
			_open(detail)
		&"found":
			if game.vardiya.chain:
				for item: Dictionary in W3Kats.fact(detail.id, "DEX"):
					if item.name == detail.name:
						_finds.append({"name": item.name, "sheet": item.sheet, "frame": item.frame, "rare": item.rare})
		&"combo":
			if game.vardiya.chain:
				_finds.append({"name": "KOMBO: " + str(detail.name), "rare": 3})
		&"kat":
			_finds.clear()
		&"kat_out":
			_close()


func busy() -> bool:
	return visible


func _open(detail: Dictionary) -> void:
	_data = detail
	_age = 0.0
	_hot = -1
	_line = (GOOD if detail.won else BAD).pick_random()
	_offers.clear()
	_choose()
	game.held = true
	show()
	AudioManager.play_ui(&"open")


func _close() -> void:
	if visible:
		hide()
		game.held = false


## Oyunu değiştiren ve parası yeten en öne, sonra ucuzdan pahalıya. Alınanın yeri dolana dek değişmez: yanlış karta basılmasın.
func _choose() -> void:
	var p := game.progress
	var at := W3Progress.room_index(_data.id)
	for i in range(_offers.size() - 1, -1, -1):
		if p.row_cost(_data.id, _offers[i]) == INF:
			_offers.remove_at(i)
	var pool: Array = W3Kats.board(_data.id).filter(func(item: Dictionary) -> bool: return item.id != "yavru" and item not in _offers and p.row_shown(_data.id, item) and p.row_cost(_data.id, item) < INF)
	var rank := func(item: Dictionary) -> float:
		var price := p.row_cost(_data.id, item)
		if price > p.wallet[at]:
			return 1e12 + price
		return price - (1e9 if item.get("kind", "") == "u" else 0.0)
	pool.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return rank.call(a) < rank.call(b))
	while _offers.size() < OFFERS and not pool.is_empty():
		_offers.append(pool.pop_front())


func _buy(i: int) -> void:
	if i >= _offers.size() or _age < GUARD:
		return
	var item := _offers[i]
	if game.progress.buy_row(_data.id, item):
		_pop[i] = 1.0
		game.bought(_data.id, item)
		_choose()
	else:
		_no = 0.4
		game.audio.play("ret", 1.0, 200)


func _go() -> void:
	if _age < GUARD:
		return
	AudioManager.play_ui(&"sticker")
	_finds.clear()
	_close()
	game.vardiya.next_job()


func _leave() -> void:
	if _age < GUARD:
		return
	_close()
	game.leave_kat()


# ---------------------------------------------------------------- girdi

func _input(event: InputEvent) -> void:
	if not visible or GameManager.is_admin_open or GameManager.guide_open or get_tree().paused or not event is InputEventKey:
		return
	if event.keycode in [KEY_F1, KEY_F2, KEY_F11]:
		return
	get_viewport().set_input_as_handled()
	if not event.pressed or event.echo:
		return
	var digit: int = event.physical_keycode - KEY_1
	if digit >= 0 and digit < OFFERS:
		_buy(digit)
	elif event.is_action(&"w3_jump") or event.is_action(&"w3_act") or event.is_action(&"ui_accept"):
		_go()
	elif event.is_action(&"w3_out") or event.is_action(&"pause") or event.is_action(&"ui_cancel"):
		_leave()


func _on_input(event: InputEvent) -> void:
	if not event is InputEventMouse:
		return
	_hot = -1
	for i in _offers.size():
		if _offer_area(i).has_point(event.position):
			_hot = i
	if _go_area().has_point(event.position):
		_hot = 10
	elif _out_area().has_point(event.position):
		_hot = 11
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _hot >= 0 and _hot < 10:
			_buy(_hot)
		elif _hot == 10:
			_go()
		elif _hot == 11:
			_leave()


func _process(delta: float) -> void:
	if not visible or get_tree().paused:
		return
	_clock += delta
	_age += delta
	_no = maxf(0.0, _no - delta)
	for i in _pop.size():
		_pop[i] = maxf(0.0, _pop[i] - delta * 4.0)
	_view.queue_redraw()


# ---------------------------------------------------------------- çizim

const LEFT := Rect2(22, 92, 270, 150)
const RIGHT := Rect2(306, 92, 312, 150)


func _offer_area(i: int) -> Rect2:
	return Rect2(312 + i * 102, 112, 96, 124)


func _go_area() -> Rect2:
	return Rect2(306, 306, 312, 34)


func _out_area() -> Rect2:
	return Rect2(166, 312, 126, 24)


func _wide(words: String, size: int) -> float:
	return BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


func _write(at: Vector2, words: String, size: int, tint: Color, font: Font = BOLD) -> void:
	_view.draw_string(font, at.round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func _center(at: Vector2, words: String, size: int, tint: Color, most := 600.0) -> void:
	while size > 7 and _wide(words, size) > most:
		size -= 1
	_write(at - Vector2(_wide(words, size) * 0.5, 0), words, size, tint)


func _panel(area: Rect2, tint: Color, title: String) -> void:
	_view.draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
	_view.draw_rect(area, tint)
	_view.draw_rect(Rect2(area.position, Vector2(area.size.x, 15)), RetroUI.HEADER_DARK)
	_write(area.position + Vector2(7, 11), title, 9, RetroUI.TEXT_LIGHT)


func _draw_view() -> void:
	if _data.is_empty():
		return
	var drop := 1.0 - pow(1.0 - clampf(_age * 5.0, 0.0, 1.0), 3.0)
	var coin: W3RoomData = W3Progress.rooms()[W3Progress.room_index(_data.id)]
	_view.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.BG_CRT, 0.9 * drop))
	var tint := RetroUI.ACCENT_GREEN if _data.won else RetroUI.ACCENT_RED
	var words := "KATI ÖĞRENDİN!" if _data.warm else ("%d. İŞ TAMAM!" % _data.turn if _data.won else ("SÜRE BİTTİ" if game.vardiya.uses_time() else "CANIN BİTTİ"))
	_view.draw_rect(Rect2(0, 12, 640, 34), RetroUI.INK_BLACK)
	_view.draw_rect(Rect2(0, 12, 640.0 * drop, 2), tint)
	_view.draw_rect(Rect2(0, 44, 640.0 * drop, 2), tint)
	_center(Vector2(320, 37), words, int(20.0 * (1.0 + 0.5 * pow(1.0 - drop, 2.0))), tint)
	_draw_sheet()
	_draw_run(coin)
	_draw_offers(coin)
	_draw_finds()
	_view.draw_set_transform(Vector2(38, 326), 0.04 * sin(_clock * 3.0), Vector2(0.5, 0.5))
	W3Art.stamp(_view, "buldok", 3 if _age < 1.6 and int(_clock * 9.0) % 2 == 0 else 0, Vector2.ZERO)
	_view.draw_set_transform(Vector2.ZERO)
	_view.draw_multiline_string(THIN, Vector2(62, 319), _line, HORIZONTAL_ALIGNMENT_LEFT, 100, 9, 3, RetroUI.TEXT_DIM)
	_button(_out_area(), "[%s] KATTAN ÇIK" % W3Lines.key_name("w3_out"), RetroUI.CHIP, _hot == 11, 9)
	var row := game.vardiya.next_row() if game.kat != null else {}
	var next := "SONSUZ VARDİYA" if row.is_empty() else ("TEKRAR DENE" if not _data.won else ("%d. İŞ" % (W3Progress.job_list(_data.id).find(row) + 1)))
	_button(_go_area(), "[%s]  DEVAM   %s" % [W3Lines.key_name("w3_jump").to_upper().replace("SPACE", "BOŞLUK"), next], RetroUI.ACCENT_GREEN, _hot == 10, 13)


func _button(area: Rect2, words: String, tint: Color, on: bool, size: int) -> void:
	if on:
		area = area.grow(1.5)
	_view.draw_rect(Rect2(area.position + Vector2(2, 3), area.size), Color(0, 0, 0, 0.4))
	_view.draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
	_view.draw_rect(area, tint.lightened(0.15) if on else tint)
	_center(area.get_center() + Vector2(0, size * 0.36), words, size, RetroUI.TEXT_LIGHT if tint == RetroUI.CHIP else RetroUI.INK_BLACK, area.size.x - 12.0)


# Yedi kutu: beşi yolu açar, son ikisi yavru içindir. Yeni dolan damga gibi iner.
func _draw_sheet() -> void:
	var count: int = _data.open
	var x := 320.0 - (7 * 26 + 12) * 0.5
	for i in 7:
		var area := Rect2(x + i * 26 + (12 if i >= W3Progress.NEED else 0), 55, 20, 20)
		var fresh: bool = i == count - 1 and _data.won and not _data.warm
		_view.draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
		_view.draw_rect(area, RetroUI.CHIP.darkened(0.25))
		if i < count:
			var fall := clampf((_age - 0.35) * 5.0, 0.0, 1.0) if fresh else 1.0
			var size := lerpf(2.6, 1.0, fall)
			if fall > 0.0:
				var fill := Rect2(area.get_center() - area.size * 0.5 * size, area.size * size)
				_view.draw_rect(fill, Color(RetroUI.ACCENT_GREEN if i < W3Progress.NEED else RetroUI.ACCENT_AMBER, fall))
				_view.draw_polyline(PackedVector2Array([fill.position + fill.size * Vector2(0.22, 0.52), fill.position + fill.size * Vector2(0.44, 0.74), fill.position + fill.size * Vector2(0.8, 0.26)]), Color(RetroUI.INK_BLACK, fall), 2.5)
		else:
			_center(area.get_center() + Vector2(0, 4), str(i + 1), 9, RetroUI.TEXT_DIM)
	var left := W3Progress.NEED - count
	var words := "Aşağının yolu: %d iş daha" % left if left > 0 else ("YOL AÇIK! İstersen in, istersen kal: %d iş sonra bir yavru" % (7 - count) if count < 7 else "FİŞ BİTTİ! Bu kata bir yavru geldi.")
	_center(Vector2(320, 87), words, 9, RetroUI.TEXT_DIM if left > 0 else RetroUI.ACCENT_GREEN)


func _draw_run(coin: W3RoomData) -> void:
	_panel(LEFT, RetroUI.PANEL_BIOS, "BU TUR")
	var run := clampf((_age - 0.2) * 1.6, 0.0, 1.0)
	run = 1.0 - pow(1.0 - run, 3.0)
	var sum := "+" + W3Progress.short(floorf(float(_data.money) * run))
	W3Art.stamp(_view, coin.coin_sheet, int(_clock * 7.0) % 4, LEFT.position + Vector2(20, 34), W3Art.PX * 1.7)
	_write(LEFT.position + Vector2(36, 42), sum, 24, coin.coin_tint)
	if float(_data.last) >= 1.0 and run >= 1.0:
		var times := float(_data.money) / float(_data.last)
		if times >= 1.15:
			var badge := Rect2(LEFT.end.x - 84, LEFT.position.y + 22, 76, 24)
			_view.draw_rect(badge.grow(1.5), RetroUI.INK_BLACK)
			_view.draw_rect(badge, RetroUI.ACCENT_AMBER)
			_center(badge.get_center() + Vector2(0, -1), "GEÇEN TURUN", 7, RetroUI.INK_BLACK)
			_center(badge.get_center() + Vector2(0, 9), "%s KATI" % ("%.1f" % times if times < 10.0 else str(int(times))), 10, RetroUI.INK_BLACK)
	var y := LEFT.position.y + 62.0
	if not _data.won:
		_write(Vector2(LEFT.position.x + 10, y), "%s: %s / %s" % [_data.text, W3Progress.short(floorf(_data.have)), W3Progress.short(_data.need)], 9, RetroUI.ACCENT_AMBER)
		y += 16.0
	for i in _data.stats.size():
		if _age < 0.5 + i * 0.14 or y > LEFT.end.y - 6.0:
			break
		var row: Dictionary = _data.stats[i]
		var tally := W3Progress.short(row.value)
		_write(Vector2(LEFT.position.x + 10, y), row.label, 10, RetroUI.TEXT_LIGHT)
		_view.draw_dashed_line(Vector2(LEFT.position.x + 16 + _wide(row.label, 10), y - 3), Vector2(LEFT.end.x - 16 - _wide(tally, 12), y - 3), RetroUI.BEVEL_COOL, 1.0, 3.0)
		_write(Vector2(LEFT.end.x - 10 - _wide(tally, 12), y), tally, 12, RetroUI.ACCENT_GREEN)
		y += 17.0
	if float(_data.best) >= 1.0 and _age > 1.1 and y < LEFT.end.y - 4.0:
		_write(Vector2(LEFT.position.x + 10, y), "En iyi hamle", 10, RetroUI.TEXT_LIGHT)
		var top := "+" + W3Progress.short(_data.best)
		_write(Vector2(LEFT.end.x - 10 - _wide(top, 12), y), top, 12, coin.coin_tint)


func _draw_offers(coin: W3RoomData) -> void:
	var purse := game.progress.wallet[W3Progress.room_index(_data.id)]
	_panel(RIGHT, RetroUI.PANEL_BIOS, "GELİŞTİR: tıkla, al")
	var cash := W3Progress.short(purse)
	_write(Vector2(RIGHT.end.x - 8 - _wide(cash, 11), RIGHT.position.y + 11), cash, 11, coin.coin_tint if _no <= 0.0 else RetroUI.ACCENT_RED)
	W3Art.stamp(_view, coin.coin_sheet, int(_clock * 7.0) % 4, Vector2(RIGHT.end.x - 18 - _wide(cash, 11), RIGHT.position.y + 7), W3Art.PX)
	for i in _offers.size():
		_draw_offer(i, coin, purse)


func _draw_offer(i: int, coin: W3RoomData, purse: float) -> void:
	var item := _offers[i]
	var pop := clampf((_age - 0.15 - 0.07 * i) * 6.0, 0.0, 1.0)
	if pop <= 0.0:
		return
	var area := _offer_area(i)
	area.position.y += 20.0 * pow(1.0 - pop, 2.0)
	var price := game.progress.row_cost(_data.id, item)
	var can := price <= purse
	var odd: bool = item.get("kind", "") == "u"
	if _hot == i and can:
		area.position.y -= 2.0
	area = area.grow(3.0 * _pop[i])
	var frame := Color("d79bff") if odd else RetroUI.ACCENT_GREEN
	_view.draw_rect(area.grow(2.5 if can else 1.5), frame.lerp(Color.WHITE, 0.25 + 0.25 * sin(_clock * 5.0)) if can else RetroUI.INK_BLACK)
	_view.draw_rect(area, RetroUI.STICKER if can else RetroUI.STICKER.darkened(0.42))
	_view.draw_rect(Rect2(area.position, Vector2(area.size.x, 44)), (frame if can else RetroUI.CHIP).darkened(0.5))
	W3Art.stamp(_view, item.sheet, item.frame, area.position + Vector2(area.size.x * 0.5, 23 + (1.5 * sin(_clock * 3.0 + i) if can else 0.0)), W3TezgahUI._fit(item.sheet, 34.0), Color.WHITE if can else Color(0.62, 0.62, 0.66))
	_view.draw_circle(area.position + Vector2(9, 9), 7.0, RetroUI.INK_BLACK)
	_center(area.position + Vector2(9, 13), str(i + 1), 10, frame if can else RetroUI.TEXT_DIM)
	_center(area.position + Vector2(area.size.x * 0.5, 55), item.name, 9, RetroUI.TEXT_DARK, area.size.x - 6.0)
	_view.draw_multiline_string(THIN, area.position + Vector2(5, 65), item.text, HORIZONTAL_ALIGNMENT_LEFT, area.size.x - 9.0, 8, 4, RetroUI.TEXT_DARK)
	var foot := Rect2(area.position + Vector2(0, area.size.y - 16), Vector2(area.size.x, 16))
	_view.draw_rect(foot, RetroUI.ACCENT_GREEN if can else RetroUI.HEADER_DARK)
	if not can:
		_view.draw_rect(Rect2(foot.position, Vector2(foot.size.x * clampf(purse / price, 0.0, 1.0), foot.size.y)), RetroUI.CHIP)
	_center(foot.get_center() + Vector2(0, 4), ("AL   " if can else "") + W3Progress.short(price), 10, RetroUI.INK_BLACK if can else RetroUI.TEXT_LIGHT)


func _draw_finds() -> void:
	var area := Rect2(22, 252, 596, 42)
	_view.draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
	_view.draw_rect(area, RetroUI.HEADER_DARK)
	if _finds.is_empty():
		_center(area.get_center() + Vector2(0, 3), "Bu tur yeni bir şey bulmadın. Karıştır, dene: her yenisi para verir.", 9, RetroUI.TEXT_DIM)
		return
	_write(area.position + Vector2(8, 17), "KEŞFETTİN", 9, RetroUI.ACCENT_AMBER)
	_write(area.position + Vector2(8, 32), "%d yeni" % _finds.size(), 10, RetroUI.TEXT_LIGHT)
	var x := area.position.x + 74.0
	for i in _finds.size():
		if _age < 0.6 + i * 0.08:
			break
		var item := _finds[i]
		var wide := maxf(34.0, _wide(item.name, 7) + 8.0)
		if x + wide > area.end.x - 26.0:
			_write(Vector2(x + 2.0, area.position.y + 26), "+%d" % (_finds.size() - i), 11, RetroUI.TEXT_LIGHT)
			break
		if item.has("sheet"):
			W3Art.stamp(_view, item.sheet, item.frame, Vector2(x + wide * 0.5, area.position.y + 16), W3TezgahUI._fit(item.sheet, 26.0))
		else:
			_center(Vector2(x + wide * 0.5, area.position.y + 22), "+", 18, Color("d79bff"))
		_center(Vector2(x + wide * 0.5, area.end.y - 4), item.name, 7, Hud.RARE[mini(int(item.rare), 5)], wide)
		x += wide + 4.0
