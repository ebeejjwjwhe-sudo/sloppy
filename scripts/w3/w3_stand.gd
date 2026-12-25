class_name W3Stand
extends Node2D
## Basmalı tezgâhlar. Uzaktan ne sattığı (resim, ad, fiyat) okunur; yanına gelince üstünde büyük bilgi kartı açılır.
## Kart düz sözle ne işe yaradığını, "şimdi > sonra" sayısını ve parasını yazar. Buldok en kârlısını patisiyle işaretler.
## Satın alma kuralı W3Room.tick_pads'tedir: durunca düğme iner, dibe değince alır; üstüne zıplayan hemen alır.

const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const THIN := preload("res://assets/fonts/sloppy.ttf")
const CARD := Vector2(196, 88)
## "oda:tezgâh" -> kısa ad, resim, kare, resim boyu, sayının adı, sayı biçimi ("x" çarpan, "+" adet, "%" yüzde)
const GOODS: Dictionary[String, Array] = {
	"otlak:0": ["BIÇAK", "disket_bicak", 0, 0.4, "Hasar", "x"], "otlak:1": ["SÜRÜ", "koyun", 0, 0.42, "Koyun", "+"], "otlak:2": ["YÜN", "tik", 0, 1.1, "Av ödülü", "x"],
	"bahce:0": ["SAKSI", "saksi", 0, 0.5, "Saksı", "+"], "bahce:1": ["GÜBRE", "tebrik", 0, 0.3, "Av ödülü", "x"], "bahce:2": ["ÇARPI", "carpi", 0, 0.85, "Çarpı vuruşu", "x"],
	"selale:0": ["BANT", "mp3", 0, 0.32, "Düşen dosya", "x"], "selale:1": ["SABIR", "film", 0, 0.32, "Son an ödülü", "x"], "selale:2": ["YAVAŞ", "cubuk", 0, 0.45, "Yavaşlama", "%"],
	"zip:0": ["FENER", "dis", 0, 1.1, "Işık ve ödül", "x"], "zip:1": ["BOL ZIP", "cikti", 0, 0.8, "Dökülen dosya", "+"], "zip:2": ["FERMUAR", "disket_bicak", 0, 0.4, "Mağara hasarı", "x"],
	"galeri:0": ["ÇERÇEVE", "portre", 0, 0.5, "Tuzak", "+"], "galeri:1": ["PARMAK", "alti_parmak", 0, 0.45, "Fazla parmak", "+"], "galeri:2": ["FLAŞ", "yaldiz", 0, 1.1, "Av ödülü", "x"],
	"tuval:0": ["KOVA", "boya_damla", 1, 0.6, "Kova", "+"], "tuval:1": ["LASTİK", "taslak", 0, 0.42, "Sekme yarası", "%"], "tuval:2": ["PALET", "leke", 0, 1.1, "Av ödülü", "x"],
	"bant:0": ["ERTELE", "paket", 0, 0.55, "Geri sekme", "+"], "bant:1": ["BETA", "beta_paket", 0, 0.55, "Beta şansı", "+"], "bant:2": ["FİBER", "yama", 0, 1.1, "Av ödülü", "x"],
	"cakisma:0": ["KAFES", "antivirus", 0, 0.5, "Kafes boyu", "+"], "cakisma:1": ["DÜDÜK", "hizlandirici", 0, 0.5, "Düdük alanı", "+"], "cakisma:2": ["GÜNLÜK", "hata", 0, 1.1, "Av ödülü", "x"],
	"3": ["YAVRU", "yavru", 0, 0.52, "Sen yokken", "/sn"], "4": ["KOPYA", "disket", 0, 0.3, "Kopyalardan", "/sn"], "5": ["ÖDÜL", "", 0, 1.0, "Tur ödülü", ""],
}
## "+" biçiminde ilk sayı (yoksa 0).
const BASE := {"otlak:1": 4, "bahce:0": 3, "zip:1": 2}

var game: W3Game
var track: W3Track
var room: W3Room
var _card := Node2D.new()
var _clock := 0.0
var _slide := 0.0
var _shown := -1
var _tip: Array = [-1, false]
var _tip_left := 0.0


func setup(to_game: W3Game, to_track: W3Track) -> void:
	game = to_game
	track = to_track
	room = track.room
	material = W3Art.bright()
	z_index = 3
	_card.material = material
	_card.z_index = 95
	_card.z_as_relative = false
	_card.draw.connect(_draw_card)
	add_child(_card)


func refresh(delta: float) -> void:
	_clock += delta
	_tip_left -= delta
	if _tip_left <= 0.0:
		_tip_left = 0.4
		_tip = game.progress.advice(room.data)
	var near := room.near_pad
	if near >= 0 and near != _shown:
		_shown = near
		_slide = 0.35
	_slide = move_toward(_slide, 1.0 if near >= 0 else 0.0, delta * 7.0)
	queue_redraw()
	_card.queue_redraw()


static func goods(room_id: String, at: int) -> Array:
	return GOODS["%s:%d" % [room_id, at]] if at < 3 else GOODS[str(at)]


## Kartın düz sözü.
func info(at: int) -> String:
	match at:
		3:
			return "Bir yavru Buldok. Sen uzaktayken de avlanır."
		4:
			return "Bir kopyan daha olur. En iyi turunu senin yerine koşar."
		5:
			return "Bitirdiğin her tur ve kopyaların daha çok kazandırır."
	return room.data.board_row(at)[1]


func title(at: int) -> String:
	return room.data.board_row(at)[0] if at < 3 else ["YAVRU", "KOPYA ÇIKAR", "TUR ÖDÜLÜ"][at - 3]


## [şimdi, sonra]
func change(at: int) -> Array[String]:
	var p := game.progress
	var level := p.pad_level(room.data, at)
	match at:
		3, 4:
			var income := p.pup_income if at == 3 else p.copy_income
			var now: float = income.call(room.index)
			p._bump(room.index, at, 1)
			var then: float = income.call(room.index)
			p._bump(room.index, at, -1)
			return [_rate(now), _rate(then)]
		5:
			var medal := W3Tracks.medal(room.index, p.best[room.index])
			var worth := p.lap_worth(room.index, medal) * p.unit(room.index)
			var more := (1.0 + W3Tracks.PRIZE_GAIN * (level + 1)) / (1.0 + W3Tracks.PRIZE_GAIN * level)
			return [W3Progress.short(worth), W3Progress.short(worth * more)]
	var key := "%s:%d" % [room.data.id, at]
	var step := float(room.data.board_row(at)[5])
	match str(GOODS[key][5]):
		"+":
			var base := int(BASE.get(key, 0))
			return [str(base + level), str(base + level + 1)]
		"%":
			return ["%%%d" % roundi(step * level * 100.0), "%%%d" % roundi(step * (level + 1) * 100.0)]
	return ["x%.1f" % (1.0 + step * level), "x%.1f" % (1.0 + step * (level + 1))]


static func _rate(value: float) -> String:
	return ("%.1f/sn" % value) if value < 10.0 else W3Progress.short(value) + "/sn"


# ---------------------------------------------------------------- tezgâhlar

func _draw() -> void:
	var y := room.data.floor_y()
	# Tente: iki bölüm, iki iş
	_awning(room.pad_x(0), room.pad_x(3), "AV TEZGÂHI", RetroUI.ACCENT_RED)
	if game.progress.pad_shown(room.data, 4):
		_awning(room.pad_x(4), room.pad_x(5), "PARKUR", RetroUI.SHIELD_BLUE)
	else:
		var middle := (room.pad_x(4) + room.pad_x(5)) * 0.5
		_text(Vector2(middle, y - 58), "PARKURU BİTİR", 9, RetroUI.ACCENT_AMBER)
		_text(Vector2(middle, y - 46), "burası açılsın", 8, RetroUI.TEXT_DIM)
		var tip := Vector2(middle + track.side * (20.0 + 6.0 * absf(sin(_clock * 4.0))), y - 32)
		draw_colored_polygon(PackedVector2Array([tip + Vector2(track.side * 10, 0), tip + Vector2(0, -7), tip + Vector2(0, 7)]), RetroUI.ACCENT_AMBER)
	for i in W3Room.PADS:
		if game.progress.pad_shown(room.data, i):
			_draw_pad(i)
		elif i < 4:
			_draw_crate(i)


func _awning(from: float, to: float, words: String, tint: Color) -> void:
	var left := minf(from, to) - 28.0
	var wide := absf(to - from) + 56.0
	var top := room.data.floor_y() - 96.0
	for x: float in [left + 1.0, left + wide - 4.0]:
		draw_rect(Rect2(x, top, 3, 96), RetroUI.INK_BLACK)
		draw_rect(Rect2(x + 0.5, top, 2, 96), RetroUI.WOOD)
	draw_rect(Rect2(left - 3, top - 1, wide + 6, 13), RetroUI.INK_BLACK)
	var count := int(wide / 14.0)
	for i in count:
		var cell := wide / count
		var tone := tint if i % 2 == 0 else RetroUI.STICKER
		draw_rect(Rect2(left + i * cell, top, cell, 8), tone)
		draw_circle(Vector2(left + (i + 0.5) * cell, top + 8), cell * 0.5, tone)
	_text(Vector2(left + wide * 0.5, top - 5), words, 9, RetroUI.TEXT_LIGHT)


# Sırası gelmeyen tezgâh kapalı kolidir: ilk seçim tek seçenektir.
func _draw_crate(at: int) -> void:
	var foot := Vector2(room.pad_x(at), room.data.floor_y())
	var box := Rect2(foot - Vector2(17, 26), Vector2(34, 26))
	draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
	draw_rect(box, RetroUI.CARDBOARD.darkened(0.35))
	draw_rect(Rect2(box.position + Vector2(13, 0), Vector2(8, 26)), RetroUI.WOOD.darkened(0.2))
	_text(box.get_center() + Vector2(0, 4), "?", 11, RetroUI.TEXT_DIM)


func _draw_pad(at: int) -> void:
	var data := room.data
	var foot := Vector2(room.pad_x(at), data.floor_y())
	var price := game.progress.pad_cost(data, at)
	var full := price == INF
	var rich := not full and game.progress.wallet[room.index] >= price
	var on := room.pad == at and game.lane == track
	var good := goods(data.id, at)
	var tint := RetroUI.PENCIL if full else (RetroUI.ACCENT_GREEN if rich else RetroUI.CHIP.lightened(0.12))
	var down := 6.0 * room.pad_push if on else 0.0
	if room.last_pad == at and room.pad_flash > 0.0:
		down = 7.0
	# Tabela
	var lift := roundf(4.5 * sin(_clock * 3.0 + at)) / 3.0 if rich else 0.0
	var sign := Rect2(foot + Vector2(-25, -76 + lift), Vector2(50, 46))
	draw_rect(Rect2(foot + Vector2(-2, -34), Vector2(4, 28)), RetroUI.INK_BLACK)
	draw_rect(Rect2(foot + Vector2(-1, -34), Vector2(2, 28)), RetroUI.WOOD)
	draw_rect(sign.grow(2.0), RetroUI.INK_BLACK)
	draw_rect(sign, RetroUI.PANEL_BEIGE if rich else RetroUI.PANEL_BEIGE.darkened(0.42))
	draw_rect(Rect2(sign.position, Vector2(50, 11)), RetroUI.HEADER_DARK)
	_text(sign.position + Vector2(25, 9), good[0], 8, RetroUI.TEXT_LIGHT)
	_picture(sign.position + Vector2(25, 23), good, at, 1.0, Color.WHITE if rich or full else Color(0.62, 0.6, 0.68))
	# Fiyat etiketi: yeşil alınır, koyu para yetmez
	var tag := Rect2(sign.position + Vector2(2, 34), Vector2(46, 11))
	draw_rect(tag, tint if not full else RetroUI.PENCIL)
	if full:
		_plain(tag.get_center() + Vector2(0, 4), "TAMAM", 8, RetroUI.INK_BLACK)
	else:
		var words := W3Progress.short(price)
		var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		W3Art.stamp(self, data.coin_sheet, 0, tag.get_center() - Vector2(wide * 0.5 + 1.0, 0), W3Art.PX * 0.62)
		_plain(tag.get_center() + Vector2(6, 4), words, 8, RetroUI.INK_BLACK if rich else RetroUI.TEXT_LIGHT)
	# Yerdeki kocaman düğme
	draw_rect(Rect2(foot + Vector2(-19, -4), Vector2(38, 5)), RetroUI.INK_BLACK)
	draw_rect(Rect2(foot + Vector2(-18, -3), Vector2(36, 3)), RetroUI.PENCIL)
	var knob := Rect2(foot + Vector2(-14, -10 + down), Vector2(28, 7 - minf(down, 5.0)))
	draw_rect(knob.grow(1.0), RetroUI.INK_BLACK)
	draw_rect(knob, tint)
	draw_rect(Rect2(knob.position, Vector2(knob.size.x, 2)), tint.lightened(0.5))
	if _tip[0] == at and not full and not on:
		_draw_paw(sign.position + Vector2(25, -8), _tip[1])


func _picture(at: Vector2, good: Array, pad: int, grow: float, tone: Color) -> void:
	if pad == 5:
		var sheet := room.data.coin_sheet
		for i in 3:
			W3Art.stamp(self if grow < 1.5 else _card, sheet, 0, at + Vector2(-7 + i * 7, 3 - (i % 2) * 6) * grow, W3Art.PX * 0.9 * grow, tone)
		return
	W3Art.stamp(self if grow < 1.5 else _card, good[1], good[2], at, float(good[3]) * grow * 0.8, tone)


# Buldok'un önerisi: pati ve ok.
func _draw_paw(at: Vector2, ready: bool) -> void:
	var tint := RetroUI.ACCENT_AMBER if ready else RetroUI.TEXT_DIM
	at.y -= 3.0 * absf(sin(_clock * 4.0)) if ready else 0.0
	var words := "BUNU AL" if ready else "BİRİKTİR"
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 22.0
	var box := Rect2((at - Vector2(wide * 0.5, 13)).round(), Vector2(wide, 13))
	draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
	draw_rect(box, tint)
	draw_colored_polygon(PackedVector2Array([at + Vector2(-5, 0), at + Vector2(5, 0), at + Vector2(0, 6)]), tint)
	var paw := box.position + Vector2(8, 8)
	draw_circle(paw, 2.8, RetroUI.INK_BLACK)
	for i in 3:
		draw_circle(paw + Vector2(-3 + i * 3, -4.2 + absf(i - 1.0)), 1.2, RetroUI.INK_BLACK)
	draw_string(BOLD, box.position + Vector2(16, 10), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.INK_BLACK)


# ---------------------------------------------------------------- büyük kart

func _draw_card() -> void:
	if _slide <= 0.02 or _shown < 0:
		return
	var at := _shown
	var data := room.data
	var price := game.progress.pad_cost(data, at)
	var full := price == INF
	var rich := not full and game.progress.wallet[room.index] >= price
	var good := goods(data.id, at)
	var foot := Vector2(room.pad_x(at), data.floor_y())
	var t := 1.0 - pow(1.0 - _slide, 3.0)
	var left := clampf(foot.x - CARD.x * 0.5, game.view.position.x + 6.0, game.view.end.x - CARD.x - 6.0)
	var box := Rect2(Vector2(left, maxf(game.view.position.y + 30.0, foot.y - 90.0 - CARD.y)).round(), CARD)
	_card.draw_set_transform(Vector2(foot.x, foot.y - 86.0) * (1.0 - t), 0.0, Vector2(t, t))
	_card.draw_rect(Rect2(box.position + Vector2(3, 3), CARD), Color(0, 0, 0, 0.4))
	_card.draw_rect(box.grow(2.0), RetroUI.INK_BLACK)
	_card.draw_rect(box, RetroUI.PANEL_BEIGE)
	_card.draw_rect(Rect2(box.position, Vector2(CARD.x, 16)), RetroUI.HEADER_DARK)
	_card.draw_colored_polygon(PackedVector2Array([Vector2(foot.x - 7, box.end.y + 1), Vector2(foot.x + 7, box.end.y + 1), Vector2(foot.x, box.end.y + 9)]), RetroUI.INK_BLACK)
	_write(box.position + Vector2(7, 12), title(at), 11, RetroUI.TEXT_LIGHT)
	var level := "%d/%d" % [game.progress.pad_level(data, at), game.progress.pad_most(data, at)]
	_write(box.position + Vector2(CARD.x - 7 - BOLD.get_string_size(level, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x, 11), level, 9, data.coin_tint)
	_picture(box.position + Vector2(24, 41), good, at, 1.6, Color.WHITE)
	_card.draw_multiline_string(THIN, box.position + Vector2(50, 28), info(at), HORIZONTAL_ALIGNMENT_LEFT, CARD.x - 56.0, 9, 3, RetroUI.TEXT_DARK)
	# Şimdi > sonra
	var row := box.position + Vector2(50, 62)
	if full:
		_write(row, "TAMAM. Daha fazlası ayıp.", 9, RetroUI.PEN_RED)
	else:
		var pair := change(at)
		var name_wide := THIN.get_string_size(str(good[4]) + ": ", HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		_card.draw_string(THIN, row, str(good[4]) + ":", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.TEXT_DARK)
		_write(row + Vector2(name_wide, 0), pair[0], 9, RetroUI.PENCIL)
		var now_wide := BOLD.get_string_size(pair[0] + " ", HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		_write(row + Vector2(name_wide + now_wide, 0), "> " + pair[1], 11, RetroUI.PEN_GREEN)
	# Alt şerit: fiyat ve dolan düğme
	var bar := Rect2(box.position + Vector2(5, CARD.y - 19), Vector2(CARD.x - 10, 15))
	_card.draw_rect(bar, RetroUI.INK_BLACK)
	if not full:
		_card.draw_rect(bar.grow(-1.0), RetroUI.ACCENT_GREEN.darkened(0.35) if rich else RetroUI.PEN_RED.darkened(0.25))
		if rich and room.pad == at:
			_card.draw_rect(Rect2(bar.position + Vector2.ONE, Vector2((bar.size.x - 2.0) * room.pad_push, bar.size.y - 2.0)), RetroUI.ACCENT_GREEN)
		W3Art.stamp(_card, data.coin_sheet, 0, bar.position + Vector2(10, 7.5), W3Art.PX * 0.85)
		_write(bar.position + Vector2(19, 11), "%s %s" % [W3Progress.short(price), data.coin], 10, Color.WHITE)
		var hint := "DÜĞMEDE DUR" if rich else "%s eksik" % W3Progress.short(ceilf(price - game.progress.wallet[room.index]))
		_write(bar.position + Vector2(bar.size.x - 5 - BOLD.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x, 11), hint, 9, Color.WHITE)
	_card.draw_set_transform(Vector2.ZERO)


func _write(at: Vector2, words: String, size: int, tint: Color) -> void:
	_card.draw_string(BOLD, at.round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func _plain(at: Vector2, words: String, size: int, tint: Color) -> void:
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string(BOLD, (at - Vector2(wide * 0.5, 0)).round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func _text(at: Vector2, words: String, size: int, tint: Color) -> void:
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var spot := (at - Vector2(wide * 0.5, 0)).round()
	draw_string_outline(BOLD, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, RetroUI.INK_BLACK)
	draw_string(BOLD, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)
