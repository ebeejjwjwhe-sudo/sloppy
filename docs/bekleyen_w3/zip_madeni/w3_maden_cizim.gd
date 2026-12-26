extends "res://scripts/w3/kat/w3_maden_zemin.gd"
## Zip Madeni'nin görünüşü ve ekranda duran durumu. Kural yok: kurallar w3_kat_maden.gd, zemin w3_maden_zemin.gd.

const SKY: Texture2D = preload("res://assets/sprites/w3/maden_ufuk.png")
const STATION: Texture2D = preload("res://assets/sprites/w3/maden_vinc.png")
const STRATA: Texture2D = preload("res://assets/sprites/w3/maden_katman.png")
const ITEMS: Texture2D = preload("res://assets/sprites/w3/maden_esya.png")
const CAGE: Texture2D = preload("res://assets/sprites/w3/maden_asansor.png")
const TENT: Texture2D = preload("res://assets/sprites/w3/maden_tente.png")
const TRIAL: Texture2D = preload("res://assets/sprites/w3/maden_deneme.png")
const BALL: Texture2D = preload("res://assets/sprites/w3/maden_gulle.png")
const PICK: Texture2D = preload("res://assets/sprites/w3/maden_kazma.png")
const NIGHT := Color("0d0a18")
const STEEL_TINT := Color("5b6484")
const STEEL_DARK := Color("363c58")
const STEEL_LIGHT := Color("93a0c4")
const BLUE_SCREEN := Color("3f7bff")
const TILE := 36
## maden_esya.png'deki sıra.
const ITEM_OF: Dictionary[int, int] = {ROCK: 0, GAS: 1, HOT: 2, CORE: 3, STEEL: 4, SPIKE: 5, TRAP: 6, CHEST: 7}
const WARE_OF: Dictionary[int, int] = {KEY: 8, TNT: 9, IDOL: 11, ROCKET: 12, HEART: 13, RAM: 14, PAPER: 15}
const WARE_NAME: Dictionary[int, String] = {TNT: "3 DİNAMİT", ROCKET: "CRACK'Lİ ROKET", HEART: "1 CAN", RAM: "25 SN PİL", PAPER: "SAHTE LİSANS"}
const CUBE := 10

const EVENTS: Dictionary[String, Dictionary] = {
	"deprem": {"name": "DEPREM", "text": "Kayalar düşüyor, gizli damarlar açılıyor", "time": 11.0, "tint": Color("ff9a4a")},
	"damar": {"name": "ALTIN DAMAR", "text": "Yakındaki toprak altına döndü, kaçmadan kaz", "time": 14.0, "tint": Color("ffe36b")},
	"kesinti": {"name": "ELEKTRİK KESİNTİSİ", "text": "Işık yok. Pil bitmez, cevher iki kat eder", "time": 13.0, "tint": Color("8fb0ff")},
	"sikisma": {"name": "YENİDEN SIKIŞTIRILIYOR", "text": "Tüneller kapanıyor, içi cevher dolu", "time": 12.0, "tint": Color("d79bff")},
	"goc": {"name": "YARASA GÖÇÜ", "text": "Cepleri dolu: vur ya da pakete doldur", "time": 12.0, "tint": Color("e0b050")},
}

# ---------------------------------------------------------------- ekranda duran durum
var _cam := -24.0
var _face := 1.0
var _grounded := true
var _wall := 0
var _land := 0.0
var _stride := 0.0
var _swing := 0.0
var _swing_way := Vector2.RIGHT
var _safe := 0.0
var _mood := 0.0
var _hearts := 3
var _fuel := 60.0
var _load: Array[Dictionary] = []
var _pockets: Array[Dictionary] = []
var _press := {}
var _zip_cell := 0
var _zip_wait := 0.0
var _zipped := 0
var _unzipped := 0
var _anims: Array[Dictionary] = []
var _sticks: Array[Dictionary] = []
var _shots: Array[Dictionary] = []
var _later: Array[Dictionary] = []
var _blue: Array[Dictionary] = []
var _crew: Array[Dictionary] = []
var _ghost := {}
var _worm := {}
var _pet := {}
var _belt: Array[Dictionary] = []
var _receipt := {}
var _event := {}
var _banner := {}
var _offer := {}
var _rope_wait := 0.0
var _at_stop := false
var _bombs := 1
var _lesson := 0
var _streak := 0
var _trips := 0
var _noise := 0.0
var _jet := 0.0
var _paper := false
var _key := false
var _target := -1
var _deep := 0
var _record := 0
var _opened := 0
var _clean := true
var _lit: Array[int] = []
var _ride_left := 0.0
var _sleepy := Vector2.ZERO
var _combo_pitch := 0
var _took := 0.0
var _sheet: ImageTexture
var _dark: GradientTexture2D
var _halo: GradientTexture2D
var _drawn := Vector2.ZERO


# Kural dosyası bunları doldurur.
func _cap() -> int:
	return 8


func _fuel_max() -> float:
	return 60.0


func _hearts_max() -> int:
	return 3


func _pocket_max() -> int:
	return 1


func _frame_size() -> Vector2i:
	return Vector2i(3, 3)


func _light() -> float:
	return 100.0


func _weight() -> int:
	return 0


func _mult() -> float:
	return 1.0


func _price() -> float:
	return 0.0


func _rope_cut() -> float:
	return 0.0


func _part(_n: int) -> Vector2:
	return Vector2.ZERO


func _is(event: String) -> bool:
	return _event.get("id", "") == event


# ---------------------------------------------------------------- küçük gösteriler

func _to(at: Vector2) -> Vector2:
	return Vector2(LEFT + at.x, MID + at.y - _cam)


func _seen(at: Vector2) -> bool:
	return absf(at.y - _cam) < 200.0


func _spark(at: Vector2, tint: Color, count: int) -> void:
	if not quiet and _seen(at):
		fx.burst(_to(at), tint, count, 110.0)


func _puff(at: Vector2) -> void:
	if not quiet:
		fx.dust(_to(at))


func _word(at: Vector2, words: String, tint: Color) -> void:
	if not quiet:
		fx.word(_to(at) - Vector2(0, 16), words, tint, 10, 1.0)


# ---------------------------------------------------------------- cevher resimleri

func _paint_sheet() -> void:
	var page := Image.create(TILE * 9, TILE, false, Image.FORMAT_RGBA8)
	for ore in range(1, 9):
		_paint_ore(page, ore * TILE, 0, ore)
	_sheet = ImageTexture.create_from_image(page)
	_dark = GradientTexture2D.new()
	_dark.width = 256
	_dark.height = 256
	_dark.fill = GradientTexture2D.FILL_RADIAL
	_dark.fill_from = Vector2(0.5, 0.5)
	_dark.fill_to = Vector2(1.0, 0.5)
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.5, 0.78, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.08), Color(1, 1, 1, 0.6), Color(1, 1, 1, 1)])
	_dark.gradient = fade
	_halo = _dark.duplicate() as GradientTexture2D
	var beam := Gradient.new()
	beam.offsets = PackedFloat32Array([0.0, 0.28, 0.66, 1.0])
	beam.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.61), Color(1, 1, 1, 0.14), Color(1, 1, 1, 0)])
	_halo.gradient = beam


func _disc(page: Image, x: int, y: int, r: float, hue: Color) -> void:
	for dy in range(-ceili(r), ceili(r) + 1):
		var half := sqrt(maxf(0.0, r * r - dy * dy))
		if half >= 0.5:
			page.fill_rect(Rect2i(x - roundi(half), y + dy, roundi(half) * 2 + 1, 1), hue)


func _block(page: Image, x: int, y: int, w: int, h: int, hue: Color) -> void:
	page.fill_rect(Rect2i(x - 1, y - 1, w + 2, h + 2), RetroUI.INK_BLACK)
	page.fill_rect(Rect2i(x, y, w, h), hue)
	page.fill_rect(Rect2i(x, y, w, 2), hue.lightened(0.35))
	page.fill_rect(Rect2i(x, y + h - 2, w, 2), hue.darkened(0.25))


func _paint_ore(page: Image, x0: int, y0: int, ore: int) -> void:
	var ink := RetroUI.INK_BLACK
	match ore:
		1:
			_block(page, x0 + 6, y0 + 7, 11, 6, Color("e0a52e"))
			_block(page, x0 + 5, y0 + 11, 26, 18, Color("ffd04a"))
			for k in 5:
				page.fill_rect(Rect2i(x0 + (16 if k % 2 == 0 else 19), y0 + 12 + k * 3, 3, 2), ink)
			page.fill_rect(Rect2i(x0 + 16, y0 + 26, 6, 5), Color("c9d2e8"))
		2:
			for k in 3:
				_block(page, x0 + 6 + k % 2, y0 + 7 + k * 8, 23, 6, [Color("b05cff"), Color("4fc46a"), Color("4a8be0")][k])
				page.fill_rect(Rect2i(x0 + 25 + k % 2, y0 + 8 + k * 8, 3, 4), Color("fff2dc"))
			page.fill_rect(Rect2i(x0 + 14, y0 + 6, 5, 25), Color("7a4526"))
			page.fill_rect(Rect2i(x0 + 13, y0 + 15, 7, 7), Color("ffd45a"))
			page.fill_rect(Rect2i(x0 + 15, y0 + 17, 3, 3), ink)
		3:
			_block(page, x0 + 6, y0 + 8, 24, 20, Color("f2f2ff"))
			page.fill_rect(Rect2i(x0 + 9, y0 + 13, 7, 2), ink)
			page.fill_rect(Rect2i(x0 + 14, y0 + 15, 2, 4), ink)
			page.fill_rect(Rect2i(x0 + 12, y0 + 19, 2, 5), ink)
			page.fill_rect(Rect2i(x0 + 19, y0 + 16, 7, 2), ink)
			page.fill_rect(Rect2i(x0 + 22, y0 + 18, 2, 2), ink)
			page.fill_rect(Rect2i(x0 + 20, y0 + 20, 2, 2), ink)
			page.fill_rect(Rect2i(x0 + 19, y0 + 22, 7, 2), ink)
		4:
			_block(page, x0 + 3, y0 + 3, 30, 30, Color("8194b0"))
			_block(page, x0 + 7, y0 + 7, 22, 22, Color("5b6a88"))
			_disc(page, x0 + 18, y0 + 15, 6.0, ink)
			_disc(page, x0 + 18, y0 + 15, 3.4, Color("5b6a88"))
			_block(page, x0 + 11, y0 + 16, 15, 10, Color("ffc93a"))
			page.fill_rect(Rect2i(x0 + 17, y0 + 19, 3, 5), ink)
		5:
			_disc(page, x0 + 18, y0 + 18, 14.0, ink)
			_disc(page, x0 + 18, y0 + 18, 12.6, Color("ff8fa0"))
			_disc(page, x0 + 16, y0 + 16, 9.0, Color("ffc0c8"))
			_disc(page, x0 + 18, y0 + 18, 4.0, ink)
			_disc(page, x0 + 18, y0 + 18, 2.4, Color("fff2dc"))
			for k in 7:
				page.fill_rect(Rect2i(x0 + 20 + k + k % 2, y0 + 20 + k, 2, 2), ink)
				page.fill_rect(Rect2i(x0 + 13 - k, y0 + 12 - k + k % 2, 2, 2), ink)
		6:
			_disc(page, x0 + 18, y0 + 18, 14.0, ink)
			_disc(page, x0 + 18, y0 + 18, 12.6, Color("d98e1f"))
			_disc(page, x0 + 17, y0 + 17, 11.0, Color("ffd23f"))
			_disc(page, x0 + 16, y0 + 15, 7.0, Color("fff0a0"))
			_disc(page, x0 + 18, y0 + 18, 4.0, ink)
			_disc(page, x0 + 18, y0 + 18, 2.4, Color("fffbe0"))
		7:
			_block(page, x0 + 4, y0 + 11, 28, 14, Color("3fbf6a"))
			for k in 3:
				_block(page, x0 + 7 + k * 8, y0 + 14, 6, 6, Color("2b2638"))
			for k in 8:
				page.fill_rect(Rect2i(x0 + 5 + k * 3 + (2 if k > 3 else 0), y0 + 25, 2, 3), Color("ffd45a"))
		8:
			for spot: Vector2i in [Vector2i(9, 9), Vector2i(8, 14), Vector2i(26, 21), Vector2i(25, 27)]:
				_disc(page, x0 + spot.x, y0 + spot.y, 5.0, ink)
			for k in 14:
				page.fill_rect(Rect2i(x0 + 8 + k, y0 + 9 + k, 8, 6), ink)
			for spot: Vector2i in [Vector2i(9, 9), Vector2i(8, 14), Vector2i(26, 21), Vector2i(25, 27)]:
				_disc(page, x0 + spot.x, y0 + spot.y, 3.6, Color("ffe9c4"))
			for k in 14:
				page.fill_rect(Rect2i(x0 + 10 + k, y0 + 11 + k, 5, 3), Color("ffe9c4") if k % 5 != 0 else Color("e0bf90"))


func _icon(ore: int, at: Vector2, size: float, tint := Color.WHITE) -> void:
	if ore >= KEY:
		_item(WARE_OF[ore], at, size, tint)
	else:
		draw_texture_rect_region(_sheet, Rect2(at - Vector2(size, size) * 0.5, Vector2(size, size)), Rect2(ore * TILE, 0, TILE, TILE), tint)


func _item(n: int, at: Vector2, size := CELL, tint := Color.WHITE) -> void:
	draw_texture_rect_region(ITEMS, Rect2(at - Vector2(size, size) * 0.5, Vector2(size, size)), Rect2(n * 24, 0, 24, 24), tint)


func _shine(at: Vector2, wide: float, tint: Color) -> void:
	draw_texture_rect(_halo, Rect2(at - Vector2(wide, wide), Vector2(wide, wide) * 2.0), false, tint)


# ---------------------------------------------------------------- sahne

func _draw() -> void:
	if _sheet == null:
		return
	_drawn = shift()
	_draw_sky()
	_draw_ground()
	_draw_stops()
	_draw_things()
	_draw_foes()
	_draw_worm()
	_draw_player()
	_draw_night()
	_draw_lights()
	_draw_frame()
	_draw_anims()
	_draw_panels()
	_draw_words()


func _draw_sky() -> void:
	draw_rect(Rect2(LEFT, TOP, WIDE, 338), NIGHT)
	var edge := _to(Vector2.ZERO).y
	if edge < TOP - 4.0:
		return
	draw_set_transform(Vector2(LEFT, edge) + _drawn)
	draw_texture(SKY, Vector2(0, -224.0 + clampf((_cam + 24.0) * 0.42, 0.0, 85.0)))
	draw_texture(STATION, Vector2(0, -224))
	for light: Vector2 in [Vector2(13, -121), Vector2(166, -100), Vector2(433, -108), Vector2(493, -131)]:
		_shine(light, 10.0, Color(1.0, 0.31, 0.12, 0.4 + 0.4 * sin(clock * 3.2 + light.x)))
	var hub := Vector2(252, -118)
	for ring: Array in [[15, RetroUI.INK_BLACK], [13, STEEL_LIGHT], [11, STEEL_DARK], [9, NIGHT]]:
		draw_circle(hub, ring[0], ring[1])
	for n in 6:
		var spoke := Vector2.from_angle(_pos.y * 0.055 * float(_mode != WALK) + n * TAU / 6)
		draw_line(hub, hub + spoke * 11.0, STEEL_TINT, 3.0)
	draw_circle(hub, 5.0, RetroUI.INK_BLACK)
	draw_circle(hub, 3.0, RetroUI.ACCENT_AMBER)
	for n in 11:
		draw_rect(Rect2(305 + fmod(n * 10.0 + clock * 27.0, 108.0), -20, 4, 2), STEEL_LIGHT)
	draw_set_transform(Vector2.ZERO)
	stamp("cikti", int(clock * 3.0) % 4, _to(Vector2(74, -31)) + _drawn, 0.92)
	text(_to(Vector2(91, -77)) + _drawn, "CEVHER ALINIR, SORULMAZ", 8, RetroUI.ACCENT_AMBER)
	for n in mini(_belt.size(), 8):
		var at := _to(Vector2(404 - n * 13.0, -27.0)) + _drawn
		if _belt[n].ore == 0:
			_item(CUBE, at, 18.0)
		else:
			_icon(int(_belt[n].ore), at, 14.0)


func _earth(variant: int, band: int, at: Vector2, tint: Color, size := CELL) -> void:
	draw_texture_rect_region(STRATA, Rect2(at - Vector2(size, size) * 0.5, Vector2(size, size + 0.3)), Rect2(variant * CELL, band * CELL, CELL, CELL), tint)


func _cracks(i: int, at: Vector2) -> void:
	var damage := clampf(1.0 - _hp[i] / _hardness(i), 0.0, 1.0)
	var radius := 4.0 + 8.0 * damage
	for n in int(1.0 + damage * 5.0):
		var way := Vector2.from_angle(n * 2.1 + i)
		var bend := at + way * radius * 0.54 + way.orthogonal() * 2.0
		draw_line(at, bend, RetroUI.INK_BLACK, 1.5)
		draw_line(bend, at + way * radius, RetroUI.INK_BLACK, 1.5)
		draw_line(bend + Vector2.DOWN, at + way * radius + Vector2.DOWN, Color(1, 0.8, 0.48, 0.54), 1.0)


## ŞİFRELİ BÖLGE'de uzaktaki cevherin ne olduğu görünmez.
func _hidden(i: int) -> bool:
	return i / COLS / BAND == 3 and _center(i).distance_to(_pos) > 58.0


func _draw_ground() -> void:
	var top := clampi(floori((_cam - 190.0) / CELL), 0, ROWS - 1)
	var low := clampi(floori((_cam + 190.0) / CELL) + 1, 0, ROWS)
	var ink := RetroUI.INK_BLACK
	for row in range(top, low):
		var band := _band_of(row)
		var shade := Color.WHITE.darkened((row % BAND) * 0.012)
		for col in COLS:
			var i := row * COLS + col
			var at := _to(_center(i)) + _drawn
			var kind := _kind[i]
			var mark := absi(hash(i + 19 * _archive))
			if kind == DIRT:
				_earth(mark % 8, band, at, shade)
				continue
			_earth(8 + mark % 4, band, at, shade)
			if kind == EMPTY:
				# Yedekten dönecek toprak titrek bir hayalet olarak belirir.
				if _regrow.has(i) and _regrow[i] < 4.0:
					_earth(mark % 8, band, at, Color(0.6, 1.0, 1.0, 0.15 + 0.35 * (1.0 - _regrow[i] / 4.0) * absf(sin(clock * 9.0))))
				continue
			var wob := Vector2(sin(clock * 50.0) * 1.5, 0) if _shaky.has(i) else Vector2.ZERO
			if kind == TRAP and _tamed.has(i):
				_item(6, at, CELL, Color(0.7, 1.0, 0.8))
			else:
				_item(ITEM_OF[kind], at + wob)
	for row in range(top, low):
		var hue := BAND_TINT[_band_of(row)].lightened(0.3)
		for col in COLS:
			var i := row * COLS + col
			if _kind[i] != DIRT:
				if _is_solid(i) and _hp[i] < _hardness(i) - 0.001:
					_cracks(i, _to(_center(i)) + _drawn)
				continue
			var at := _to(_center(i)) + _drawn
			var corner := at - Vector2(12, 12)
			if _side_open(i, 0, -1):
				draw_rect(Rect2(corner, Vector2(CELL, 3.5)), ink)
				draw_rect(Rect2(corner + Vector2(0, 1.5), Vector2(CELL, 2.5)), hue)
				for j in 3:
					draw_rect(Rect2(corner + Vector2(1 + j * 8, 4), Vector2(4, 1 + absi(hash(i + j)) % 3)), hue.darkened(0.18))
			if _side_open(i, 0, 1):
				draw_rect(Rect2(at + Vector2(-12, 10), Vector2(CELL, 2)), ink)
				draw_rect(Rect2(at + Vector2(-12, 12), Vector2(CELL, 5)), Color(NIGHT, 0.45))
			if _side_open(i, -1, 0):
				draw_rect(Rect2(corner, Vector2(2, CELL)), ink)
			if _side_open(i, 1, 0):
				draw_rect(Rect2(at + Vector2(10, -12), Vector2(2, CELL)), ink)
			var ore := _ore[i]
			if ore > 0:
				if _hidden(i):
					draw_rect(Rect2(at - Vector2(8, 8), Vector2(16, 16)), Color(NIGHT, 0.6))
					text(at + Vector2(0, 5), "*" if int(clock * 3.0 + i) % 3 else "?", 13, Color("ff9ab0"), true, 0)
				else:
					_shine(at, 18.0, Color(ORE_TINT[ore], 0.24 + 0.1 * sin(clock * 3.0 + i)))
					draw_rect(Rect2(at - Vector2(9, 8), Vector2(18, 17)), Color(NIGHT, 0.38))
					_icon(ore, at, minf(19.0 + 3.5 * (_big[i] - 1.0), 28.0))
			if _hp[i] < _hardness(i) - 0.001:
				_cracks(i, at)
	if _target >= 0 and _mode == WALK and _pos.y > -30.0:
		var at := _to(_center(_target)) + _drawn
		draw_rect(Rect2(at - Vector2(11.5, 11.5), Vector2(23, 23)), Color(1, 0.95, 0.75, 0.55), false, 1.0)
	for item in _blue:
		var at := _to(_center(item.cell)) + _drawn
		draw_rect(Rect2(at - Vector2(12, 12), Vector2(24, 24)), Color(BLUE_SCREEN, 0.75))
		for dot: Vector2 in [Vector2(-6, -4), Vector2(-6, 2), Vector2(0, -3), Vector2(0, 1), Vector2(2, -6), Vector2(2, 4)]:
			draw_rect(Rect2(at + dot, Vector2(2.5, 3.0)), Color.WHITE)


func _side_open(i: int, x: int, y: int) -> bool:
	var col := i % COLS + x
	var row := i / COLS + y
	if row < 0:
		return true
	return col >= 0 and col < COLS and row < ROWS and _kind[row * COLS + col] in [EMPTY, ROCK, SPIKE, CHEST]


func _draw_stops() -> void:
	for n in range(1, 5):
		var at := _to(Vector2(WIDE * 0.5, n * BAND * CELL + CELL)) + _drawn
		if at.y < -30.0 or at.y > 400.0:
			continue
		draw_texture_rect_region(CAGE, Rect2(at - Vector2(36, 24), Vector2(72, 48)), Rect2(0, 0, 72, 48), Color.WHITE if n <= _opened else Color(0.55, 0.5, 0.7))
	# Vinç halatı
	if _mode in [LIFT, DROP] or _rope_wait > 0.0:
		var at := _to(_pos) + _drawn
		var low := at.y - 10.0
		if _rope_wait > 0.0:
			low = lerpf(at.y - 14.0, TOP, clampf(_rope_wait / 1.6, 0.0, 1.0))
		draw_line(Vector2(at.x, TOP), Vector2(at.x, low), RetroUI.INK_BLACK, 4.0)
		draw_line(Vector2(at.x, TOP), Vector2(at.x, low), STEEL_LIGHT, 2.0)
		draw_arc(Vector2(at.x, low + 4.0), 4.0, -PI * 0.5, PI * 0.8, 10, RetroUI.INK_BLACK, 4.0)
		draw_arc(Vector2(at.x, low + 4.0), 4.0, -PI * 0.5, PI * 0.8, 10, RetroUI.ACCENT_AMBER, 2.0)


func _draw_things() -> void:
	for item in _loose:
		if not _seen(item.at):
			continue
		var at := _to(item.at) + _drawn
		if item.roll > 0:
			draw_circle(at, 10.0, RetroUI.INK_BLACK)
			draw_circle(at, 8.5, ORE_TINT[item.ore].darkened(0.2))
			draw_set_transform(at, clock * 14.0)
			_icon(item.ore, Vector2.ZERO, 12.0)
			draw_set_transform(Vector2.ZERO)
		elif item.ore == IDOL:
			_shine(at, 26.0, Color(1, 0.8, 0.3, 0.5))
			_item(11, at - Vector2(0, 5 + sin(clock * 3.0)), 24.0)
		else:
			_icon(item.ore, at, 17.0 if item.ore >= KEY else 13.0, Color(0.55, 0.85, 1.0, 0.6) if item.free else Color.WHITE)
	for item in _sticks:
		var hot: bool = int(clock * 16.0) % 2 == 0 and item.left < 0.5
		_item(9, _to(item.at) + _drawn, 16.0, Color(2, 2, 2) if hot else Color.WHITE)
	for shot in _shots:
		var at := _to(shot.at) + _drawn
		if shot.disc:
			draw_circle(at, 6.0, RetroUI.INK_BLACK)
			draw_circle(at, 5.0, Color("8fdcff") if int(clock * 14.0) % 2 else Color("c98bff"))
			draw_circle(at, 1.5, RetroUI.INK_BLACK)
		else:
			draw_set_transform(at, clock * 12.0)
			draw_rect(Rect2(-6, -4, 12, 8), RetroUI.INK_BLACK)
			draw_rect(Rect2(-5, -3, 10, 6), Color("9fffc0") if shot.mine else RetroUI.PANEL_BEIGE)
			draw_rect(Rect2(-3, -1, 6, 1), RetroUI.ACCENT_RED)
			draw_set_transform(Vector2.ZERO)
	for man in _crew:
		if not _seen(man.at) or _pos.y < 0.0:
			continue
		var at := _to(man.at) + _drawn
		stamp("cikti", 0 if man.strike > 0.0 else int(clock * 9.0) % 4, at, 0.7, Color.WHITE, 0.0 if man.strike > 0.0 else sin(clock * 14.0) * 0.2)
		if man.strike > 0.0:
			box(Rect2(at + Vector2(-15, -29), Vector2(30, 12)), RetroUI.PANEL_BEIGE)
			text(at + Vector2(0, -20), "GREV", 9, RetroUI.ACCENT_RED, true, 0)
	if has_up("yarasa"):
		var rest := _pos + Vector2(-_face * 17.0, -17.0 + 3.0 * sin(clock * 5.0))
		var trip := clampf((clock - float(_pet.get("since", 0.0))) / 0.5, 0.0, 1.0) if _pet.has("since") else 1.0
		if _pet.has("age"):
			_pet = {"at": _pet.at, "since": clock}
			trip = 0.0
		stamp("yarasa", 1 + int(clock * 12.0) % 5, _to((_pet.at as Vector2).lerp(rest, trip) if _pet.has("at") else rest) + _drawn, 0.42)


func _draw_foes() -> void:
	for foe in _foes:
		if _seen(foe.at):
			_draw_foe(foe, _to(foe.at) + _drawn, 1.0)
	# Tente, korsanın tezgâhını örter.
	for foe in _foes:
		if foe.kind == "korsan" and foe.state == 0 and _seen(foe.at):
			var left: float = foe.at.x - (36.0 if foe.face > 0.0 else 156.0)
			draw_texture(TENT, _to(Vector2(left, foe.at.y - 36.0)) + _drawn)


func _draw_foe(foe: Dictionary, at: Vector2, size: float) -> void:
	var tint := Color(3, 3, 3) if foe.sting > 0.0 else Color.WHITE
	match str(foe.kind):
		"yarasa":
			if foe.state == 0:
				stamp("yarasa", 0, at + Vector2(0, sin(clock * 2.0 + foe.age)), 0.58 * size, tint)
			else:
				stamp("yarasa", 1 + int(clock * 12.0 + foe.age) % 5, at, 0.56 * size, tint, 0.0, foe.vel.x < 0.0)
		"virus":
			stamp("virus", 2 if foe.sting > 0.0 else int(clock * 5.0 + foe.age) % 2, at + Vector2(0, -2), 0.42 * size, tint, 0.0, foe.face < 0.0)
		"korsan":
			stamp("korsan", int(clock * (9.0 if foe.state == 1 else 3.0)) % 4, at + Vector2(0, -5 + sin(clock * 2.5) * 2.0), 0.72 * size, tint, 0.0, foe.face < 0.0)
			if foe.state == 1:
				text(at + Vector2(0, -22), "!", 14, RetroUI.ACCENT_RED)
		"gulle":
			draw_set_transform(at, foe.at.x * 0.09 if foe.state == 1 else 0.0, Vector2.ONE * 0.52 * size)
			draw_texture(BALL, Vector2(-24, -24))
			draw_set_transform(Vector2.ZERO)
		"kaya":
			_item(0, at, CELL * size)
		"mal":
			draw_rect(Rect2(at + Vector2(-8, 7) * size, Vector2(16, 5) * size), RetroUI.INK_BLACK)
			draw_rect(Rect2(at + Vector2(-7, 8) * size, Vector2(14, 4) * size), Color("a8693c"))
			_item(WARE_OF[foe.ware], at + Vector2(0, -2 + sin(clock * 3.0 + foe.age)) * size, 18.0 * size)


func _draw_worm() -> void:
	if _worm.is_empty():
		return
	for n in range(9, -1, -1):
		var at := _to(_part(n)) + _drawn
		var wide := 12.0 - n * 0.7
		var hue := Color("ff7a9a") if n % 2 == 0 else Color("d9557c")
		if _worm.sting > 0.0:
			hue = Color.WHITE
		draw_circle(at, wide + 1.5, RetroUI.INK_BLACK)
		draw_circle(at, wide, hue)
		draw_circle(at - Vector2(3, 4), wide * 0.35, hue.lightened(0.4))
	var head := _to(_part(0)) + _drawn
	var way := Vector2.from_angle(_worm.way)
	var gape := 0.4 + 0.35 * sin(clock * 12.0)
	for side: float in [-1.0, 1.0]:
		for k in 3:
			var tooth := head + way.rotated(side * (gape + k * 0.35)) * 12.0
			draw_colored_polygon(PackedVector2Array([tooth, tooth - way.rotated(side * 0.8) * 6.0 + way.orthogonal() * 2.5, tooth - way.rotated(side * 0.8) * 6.0 - way.orthogonal() * 2.5]), Color.WHITE)
		draw_circle(head + way.rotated(side * 1.3) * 7.0, 3.0, Color.WHITE)
		draw_circle(head + way.rotated(side * 1.2) * 7.5, 1.5, RetroUI.INK_BLACK)


func _frame_now() -> int:
	if _mode != WALK:
		return 14 + int(clock * 6.0) % 4 if _mode == LIFT else 12
	if _mood > 0.0:
		return 22
	if _swing > 0.0:
		return 18 + mini(3, int((0.16 - _swing) / 0.04))
	if _wall != 0:
		return 13
	if not _grounded:
		return 12 if _vel.y < 30.0 else 13
	if _land > 0.0 and absf(_vel.x) < 30.0:
		return 23
	return 4 + int(_stride * 0.13) % 8 if absf(_vel.x) > 12.0 else int(clock * 4.0) % 4


func _draw_player() -> void:
	if _safe > 0.0 and _mood <= 0.0 and int(clock * 18.0) % 2 == 0:
		return
	var at := _to(_pos) + _drawn
	var size := 0.6
	# Cebindeki paketler sırtında sallanır.
	for n in _pockets.size():
		var spot := at + Vector2(-_face * (7.0 + n * 7.0), -11.0 - n * 5.0 + sin(clock * 9.0 + n) * minf(1.5, absf(_vel.x) * 0.02))
		_item(CUBE, spot, 14.0)
	if _jet > 0.0:
		_item(12, at + Vector2(-_face * 7.0, -1), 15.0)
	stamp("disket", _frame_now(), at + Vector2(0, -9), size, Color.WHITE, 0.0, _face < 0.0)
	if _mode != WALK or not _press.is_empty():
		return
	var flip := -1.0 if _face < 0.0 else 1.0
	var turn := 0.5 + 0.08 * sin(clock * 3.0)
	var hand := at + Vector2(flip * 7.0, 2)
	if _swing > 0.0:
		var share := 1.0 - _swing / 0.16
		hand = at + _swing_way * (5.0 + 9.0 * sin(share * PI))
		turn = _swing_way.angle() * flip + (PI if flip < 0.0 else 0.0) + 0.75 + lerpf(-1.5, 0.7, ease(share, 0.4))
		draw_arc(at, 23.0, _swing_way.angle() - 0.9 * flip, _swing_way.angle() + (share * 1.6 - 0.8) * flip, 10, Color(1, 1, 0.85, 0.7 * (1.0 - share)), 5.0)
	draw_set_transform(hand, turn * flip if _swing <= 0.0 else turn * flip, Vector2(flip, 1) * 0.72)
	draw_texture(PICK, Vector2(-8, -20))
	draw_set_transform(Vector2.ZERO)
	if not game.progress.form.is_empty():
		var baki_at := at + Vector2(-_face * 18.0, -14.0 + sin(clock * 2.5) * 2.0)
		stamp("baki", W3Forms.index(game.progress.form) * 3 + int(clock * 3.0) % 3, baki_at, 0.3)


func _draw_night() -> void:
	var deep := clampf((_pos.y / CELL - 0.5) / 7.0, 0.0, 1.0) * 0.84
	if _is("kesinti"):
		deep = maxf(deep, 0.92)
	if deep <= 0.01:
		return
	var light := _light() * 1.35 * (1.0 + 0.012 * sin(clock * 9.0))
	var at := _to(_pos)
	var hue := Color(NIGHT, deep)
	var hole := Rect2(at - Vector2(light, light), Vector2(light, light) * 2.0)
	draw_texture_rect(_dark, hole, false, hue)
	draw_rect(Rect2(LEFT, TOP, WIDE, maxf(0.0, hole.position.y - TOP)), hue)
	draw_rect(Rect2(LEFT, hole.end.y, WIDE, maxf(0.0, 362.0 - hole.end.y)), hue)
	var y0 := maxf(TOP, hole.position.y)
	var tall := maxf(0.0, minf(362.0, hole.end.y) - y0)
	draw_rect(Rect2(LEFT, y0, maxf(0.0, hole.position.x - LEFT), tall), hue)
	draw_rect(Rect2(hole.end.x, y0, maxf(0.0, LEFT + WIDE - hole.end.x), tall), hue)


## Karanlığın üstünde parlayanlar: fener, sıcak işlemci, altın, durak, hayalet.
func _draw_lights() -> void:
	if _pos.y > 0.0:
		_shine(_to(_pos), 70.0, Color(1, 0.72, 0.35, 0.13))
	var top := clampi(floori((_cam - 180.0) / CELL), 0, ROWS - 1)
	var low := clampi(floori((_cam + 180.0) / CELL) + 1, 0, ROWS)
	for i in range(top * COLS, low * COLS):
		var kind := _kind[i]
		var ore := _ore[i]
		var at := _to(_center(i)) + _drawn
		match kind:
			HOT:
				_shine(at, 26.0 + 3.0 * sin(clock * 3.0 + i), Color(1.0, 0.45, 0.1, 0.35))
			CORE:
				_shine(at, 24.0, Color(1.0, 0.8, 0.3, 0.3))
			TRAP:
				draw_rect(Rect2(at + Vector2(-6, -2), Vector2(3, 3)), RetroUI.ACCENT_GREEN if _tamed.has(i) else RetroUI.ACCENT_RED)
			CHEST:
				_shine(at, 18.0, Color(1.0, 0.75, 0.3, 0.2))
		if ore == 0 or kind != DIRT:
			continue
		var rich := _big[i] >= 2.95
		if _is("kesinti"):
			_icon(ore, at, 18.0, Color(1.4, 1.4, 1.4))
		elif rich or ore == GOLD or ore == RELIC or (i * 13 + int(clock * 1.5)) % 13 == 0:
			var beat := maxf(0.0, sin(clock * 3.0 + i * 1.7))
			var s := 1.0 + (6.0 if rich else 4.0) * beat
			var hue := Color(RetroUI.ACCENT_AMBER if rich else ORE_TINT[ore], 0.35 + 0.6 * beat)
			draw_rect(Rect2(at - Vector2(s, 0.75), Vector2(s * 2.0, 1.5)), hue)
			draw_rect(Rect2(at - Vector2(0.75, s), Vector2(1.5, s * 2.0)), hue)
	for n in range(1, 5):
		var at := _to(Vector2(WIDE * 0.5, n * BAND * CELL + 12.0)) + _drawn
		if at.y > 0.0 and at.y < 380.0:
			_shine(at, 48.0, Color(0.45, 1.0, 0.6, 0.35) if n <= _opened else Color(1.0, 0.5, 0.3, 0.3))
	for item in _sticks:
		_shine(_to(item.at), 22.0, Color(1.0, 0.8, 0.3, 0.6))
	for foe in _foes:
		if foe.kind == "korsan" and _seen(foe.at):
			_shine(_to(foe.at), 60.0, Color(1.0, 0.7, 0.35, 0.3))
	if not _ghost.is_empty():
		var at := _to(_ghost.at) + _drawn + Vector2(sin(clock * 2.0) * 4.0, cos(clock * 3.0) * 4.0)
		_shine(at, 70.0, Color(0.35, 0.55, 1.0, 0.45))
		draw_texture_rect_region(TRIAL, Rect2(at - Vector2(30, 26), Vector2(60, 52)), Rect2(60 * (int(clock * 6.0) % 4), 0, 60, 52))
		text(at + Vector2(-2, -32), "SÜRE DOLDU", 9, RetroUI.ACCENT_RED)


# ---------------------------------------------------------------- paket

## Paketin içi: dünyadaki, cepteki ve uçan küçük kopyası hep buradan çizilir.
func _draw_pack(pack: Dictionary, mid: Vector2, size: float, tint := Color.WHITE) -> void:
	var span: Vector2i = pack.size
	var band := _band_of(_row_now())
	for n in pack.kind.size():
		var at := mid + (Vector2(n % span.x, n / span.x) - Vector2(span - Vector2i.ONE) * 0.5) * CELL * size
		match int(pack.kind[n]):
			EMPTY:
				continue
			DIRT:
				_earth(n % 8, band, at, tint, CELL * size)
				if pack.ore[n] > 0:
					_icon(pack.ore[n], at, 19.0 * size, tint)
			_:
				_item(ITEM_OF[int(pack.kind[n])], at, CELL * size, tint)
	for foe: Dictionary in pack.foes:
		_draw_foe(foe, mid + foe.at * size, size)
	for item: Dictionary in pack.loose:
		_icon(item.ore, mid + item.at * size, 13.0 * size, tint)


func _corners(area: Rect2, tint: Color, wide := 2.0) -> void:
	for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var at := area.position + area.size * corner
		var way := Vector2(1, 1) - corner * 2.0
		for layer: Array in [[wide + 2.0, Color(RetroUI.INK_BLACK, tint.a)], [wide, tint]]:
			draw_line(at, at + Vector2(way.x * 11.0, 0), layer[1], layer[0])
			draw_line(at, at + Vector2(0, way.y * 11.0), layer[1], layer[0])


func _draw_frame() -> void:
	if _mode != WALK or _pos.y < -30.0:
		return
	var size := _frame_size()
	var full := _pockets.size() >= _pocket_max()
	var cell: int = _press.get("cell", _zip_cell)
	if cell < 0:
		return
	if full:
		size = _pockets[-1].size
	var area := _frame_area(cell, size)
	area.position = _to(area.position) + _drawn
	if not _press.is_empty():
		var share: float = 1.0 - _press.left / _press.full
		draw_rect(area, Color(1, 0.83, 0.3, 0.12 + 0.25 * share))
		var squeezed := area.grow(-10.0 * share)
		_corners(squeezed, RetroUI.ACCENT_AMBER, 3.0)
		# Pencere çubuğu ve ilerleyen fermuar
		box(Rect2(area.position - Vector2(0, 14), Vector2(area.size.x, 11)), RetroUI.SHIELD_BLUE.darkened(0.3))
		text(area.position + Vector2(area.size.x * 0.5, -5), "SIKIŞTIRILIYOR %%%d" % int(share * 100.0), 7, RetroUI.TEXT_LIGHT, true, 0)
		var x := area.position.x + area.size.x * share
		for n in int(area.size.y / 6.0):
			draw_rect(Rect2(x - 3 + (n % 2) * 3, area.position.y + n * 6.0, 4, 3), RetroUI.INK_BLACK)
			draw_rect(Rect2(x - 2 + (n % 2) * 3, area.position.y + n * 6.0, 3, 2), STEEL_LIGHT)
		return
	# Kazarken çerçeve çekilir, yalnız köşeleri belli belirsiz kalır.
	if pad.fire:
		_corners(area, Color(RetroUI.TEXT_LIGHT, 0.16), 1.0)
		return
	if full:
		_draw_pack(_pockets[-1], area.get_center(), 1.0, Color(0.7, 1.0, 0.85, 0.4))
		_corners(area, RetroUI.ACCENT_GREEN)
		return
	var ores := 0
	for i in _frame(cell, size):
		ores += int(i >= 0 and _ore[i] > 0 and _kind[i] == DIRT)
	_corners(area, Color(RetroUI.ACCENT_AMBER if ores >= 3 else RetroUI.TEXT_LIGHT, 0.85 if ores >= 3 else 0.4))
	if ores >= 3:
		text(area.position + Vector2(area.size.x * 0.5, -3), "%d CEVHER" % ores, 8, RetroUI.ACCENT_AMBER)


func _draw_anims() -> void:
	for item in _anims:
		var share := clampf(item.age / 0.28, 0.0, 1.0)
		var from := _to(item.at) + _drawn
		if item.out:
			var size := 1.0 + 0.35 * sin(share * PI)
			_draw_pack(item.pack, from, lerpf(0.2, 1.0, ease(share, 0.3)) * size, Color(1.3, 1.3, 1.2, 1.0 - share * 0.8))
			_shine(from, 60.0 * (1.0 - share) + 10.0, Color(1, 0.95, 0.7, 0.7 * (1.0 - share)))
		else:
			_draw_pack(item.pack, from.lerp(_to(_pos + Vector2(-_face * 7, -11)), ease(share, 2.2)), lerpf(1.0, 0.16, ease(share, 0.45)), Color(1.2, 1.15, 1.0))


# ---------------------------------------------------------------- panel

func _draw_panels() -> void:
	for side in 2:
		var x := 0.0 if side == 0 else LEFT + WIDE
		draw_rect(Rect2(x, TOP, LEFT, 338), Color("2a2440"))
		for n in 9:
			draw_rect(Rect2(x, TOP + n * 40.0, LEFT, 1), Color("352d50"))
		var inner := LEFT - 4.0 if side == 0 else LEFT + WIDE
		draw_rect(Rect2(inner, TOP, 4, 338), RetroUI.INK_BLACK)
		draw_rect(Rect2(inner + (0.0 if side == 0 else 2.5), TOP, 1.5, 338), STEEL_TINT)
	# Can
	for n in maxi(_hearts_max(), _hearts):
		_item(13, Vector2(12 + (n % 4) * 14.0, 33 + (n / 4) * 13.0), 14.0, Color.WHITE if n < _hearts else Color(0.25, 0.2, 0.35))
	# Pil
	var share := clampf(_fuel / _fuel_max(), 0.0, 1.0)
	var low := _fuel < 12.0 and _pos.y > 0.0
	var hue := RetroUI.ACCENT_RED if low else (RetroUI.ACCENT_AMBER if share < 0.45 else RetroUI.ACCENT_GREEN)
	_item(14, Vector2(12, 62), 15.0, Color(2, 2, 2) if low and int(clock * 7.0) % 2 else Color.WHITE)
	gauge(Rect2(23, 55, 36, 6), share, hue)
	text(Vector2(41, 71), "LİSANSLI" if _paper else "%d sn" % ceili(_fuel), 8, RetroUI.ACCENT_AMBER if _paper else hue)
	# Çanta
	var cap := _cap()
	var weight := _weight()
	text(Vector2(32, 87), "ÇANTA %d/%d" % [weight, cap], 8, RetroUI.ACCENT_AMBER if weight >= cap else RetroUI.TEXT_LIGHT)
	box(Rect2(7, 92, 50, 82), RetroUI.HEADER_DARK)
	var cols := 5 if maxi(cap, _load.size()) > 24 else 4
	var cell := 50.0 / cols
	var rows := int(82.0 / cell)
	for n in mini(cap, cols * rows):
		draw_rect(Rect2(7 + (n % cols) * cell + 1, 174 - (n / cols + 1) * cell + 1, cell - 2, cell - 2), Color("3b3452"))
	var from := maxi(0, _load.size() - cols * rows)
	for n in range(from, _load.size()):
		var k := n - from
		_icon(int(_load[n].ore), Vector2(7 + (k % cols + 0.5) * cell, 174 - (k / cols + 0.5) * cell), cell, Color(0.6, 0.9, 1.0, 0.75) if _load[n].free else Color.WHITE)
	text(Vector2(32, 187), "x%.2f" % _mult(), 11, RetroUI.ACCENT_AMBER)
	# Cepler
	text(Vector2(32, 203), "ZIP CEBİ", 8, RetroUI.TEXT_DIM)
	for n in _pocket_max():
		var wide := 50.0 if _pocket_max() == 1 else 25.0
		var area := Rect2(7 + n * 26.0, 208, wide - (0.0 if _pocket_max() == 1 else 1.0), 44)
		box(area, RetroUI.HEADER_DARK)
		if n < _pockets.size():
			var pack := _pockets[n]
			_draw_pack(pack, area.get_center(), (0.56 if _pocket_max() == 1 else 0.3) * (0.62 if pack.size.x > 3 else 1.0))
		else:
			text(area.get_center() + Vector2(0, 3), "BOŞ", 7, RetroUI.TEXT_DIM, true, 0)
	if not _pockets.is_empty():
		var info := _pack_info(_pockets[-1])
		text(Vector2(32, 264), "ORAN %%%d" % roundi(float(info.ratio) * 100.0), 8, RetroUI.ACCENT_GREEN if info.same >= 3 else RetroUI.TEXT_LIGHT)
	# Dinamit, anahtar
	for n in mini(_bombs, 5):
		_item(9, Vector2(12 + n * 10.0, 281), 15.0)
	text(Vector2(32, 301), "[1] x%d" % _bombs if _bombs > 0 else "DİNAMİT YOK", 8, RetroUI.TEXT_DIM)
	if _key:
		_item(8, Vector2(18, 316), 20.0)
	if _jet > 0.0:
		_item(12, Vector2(44, 316), 18.0)
	if _streak > 0:
		text(Vector2(32, 342), "SERİ %d" % _streak, 9, RetroUI.ACCENT_GREEN)
	# Derinlik cetveli
	text(Vector2(606, 38), "DERİNLİK", 8, RetroUI.TEXT_DIM)
	text(Vector2(606, 51), "%d m" % (_row_now() * 10), 11, RetroUI.TEXT_LIGHT)
	var rail := Rect2(590, 60, 14, 245)
	box(rail, RetroUI.HEADER_DARK)
	var top_text := _pos.y < 0.0
	for n in 5:
		var y := 60 + n * 49.0
		draw_rect(Rect2(590, y, 14, 49), BAND_TINT[n])
		draw_rect(Rect2(590, y, 14, 1.5), RetroUI.INK_BLACK)
		draw_rect(Rect2(590, y + 1.5, 3, 47.5), BAND_TINT[n].lightened(0.3))
		if n > 0:
			var open := n <= _opened
			draw_circle(Vector2(597, y + 1), 4.5, RetroUI.INK_BLACK)
			draw_circle(Vector2(597, y + 1), 3.2, RetroUI.ACCENT_GREEN if open else RetroUI.ACCENT_RED)
			if open and top_text:
				text(Vector2(620, y + 5), "[%d]" % (n + 1), 9, RetroUI.ACCENT_GREEN)
	draw_rect(Rect2(586, 60 + 245.0 * _record / float(BAND * 5), 22, 1.5), RetroUI.TEXT_LIGHT)
	var mark := 60 + 245.0 * clampf(_pos.y / CELL / (BAND * 5), 0.0, 1.0)
	if not _ghost.is_empty():
		draw_circle(Vector2(583, 60 + 245.0 * clampf(_ghost.at.y / CELL / (BAND * 5), 0.0, 1.0)), 4.0, BLUE_SCREEN)
	draw_colored_polygon(PackedVector2Array([Vector2(605, mark), Vector2(612, mark - 4), Vector2(612, mark + 4)]), RetroUI.ACCENT_AMBER)
	stamp("disket", 0, Vector2(622, mark - 5), 0.26)
	text(Vector2(606, 320), "GÜRÜLTÜ", 8, RetroUI.TEXT_DIM)
	gauge(Rect2(582, 325, 48, 5), _noise / 45.0, Color("ff7a9a"))
	text(Vector2(606, 348), "%d. MADEN" % _archive, 8, RetroUI.ACCENT_AMBER)


# ---------------------------------------------------------------- yazılar

func _tag(at: Vector2, words: String, tint: Color, size := 10) -> void:
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 12.0
	at.x = clampf(at.x, LEFT + wide * 0.5 + 4.0, LEFT + WIDE - wide * 0.5 - 4.0)
	box(Rect2(at.x - wide * 0.5, at.y - size, wide, size + 5.0), RetroUI.HEADER_DARK)
	text(at, words, size, tint, true, 0)


func _draw_words() -> void:
	var at := _to(_pos)
	if _pos.y < 0.0 and _mode == WALK and _lesson >= 5 and _belt.is_empty():
		_tag(Vector2(320, 352), "KAZ YA DA ASANSÖRE BİN: " + " ".join(range(1, _opened + 1).map(func(n: int) -> String: return "[%d]" % (n + 1))) if _opened > 0 else "KAZMAYA BAŞLA: ÇELİĞİN YANINDAN İN", RetroUI.ACCENT_GREEN, 9)
	elif not _offer.is_empty():
		_tag(at + Vector2(0, -46), "[%s] %s: %d DİŞ" % [W3Lines.key_name("w3_up"), WARE_NAME[_offer.ware], int(_price())], RetroUI.ACCENT_AMBER)
	elif _at_stop and _mode == WALK:
		_tag(at + Vector2(0, -46), "[%s] ASANSÖRLE ÇIK, PAY YOK" % W3Lines.key_name("w3_up"), RetroUI.ACCENT_GREEN, 9)
	elif _rope_wait > 0.0:
		_tag(at + Vector2(0, -40), "VİNÇ GELİYOR", RetroUI.ACCENT_AMBER, 9)
	elif _mode == WALK and _pos.y > 30.0 and _lesson >= 5 and (_fuel < 12.0 or _weight() >= _cap()):
		_tag(at + Vector2(0, -40), "[2] VİNÇ" + ("" if _rope_cut() <= 0.0 else ", PAYI %%%d" % roundi(_rope_cut() * 100.0)), RetroUI.ACCENT_RED if _fuel < 12.0 else RetroUI.ACCENT_AMBER, 9)
	if _lesson < 5 and _mode == WALK:
		var words: String = ["FAREYLE TOPRAĞI GÖSTER, SOL TIK BASILI: KAZ", "CEVHERİ TOPLA. DUVARA YASLAN + [%s]: TIRMAN" % W3Lines.key_name("w3_jump"), "SAĞ TIK: ÇERÇEVEDEKİ HER ŞEYİ CEBİNE SIKIŞTIR", "SAĞ TIK: BOŞLUĞA AÇ, BASAMAK YAP. YA DA CEPTE SAKLA, SAT", "ÇIK VE SAT: [2] VİNCİ ÇAĞIRIR"][_lesson]
		_tag(Vector2(320, 348), words, RetroUI.ACCENT_AMBER if int(clock * 3.0) % 4 else Color.WHITE, 11)
	if _mode == RIDE:
		_tag(Vector2(320, 348), "SOLUCAN SÜRÜYORSUN: %.0f" % ceilf(_ride_left), RetroUI.ACCENT_GREEN, 12)
	if not _banner.is_empty():
		_banner.left -= get_process_delta_time()
		var fade := clampf(minf(_banner.left, 3.0 - _banner.left) * 4.0, 0.0, 1.0)
		text(Vector2(320, 292), _banner.name, 20, Color(_banner.tint, fade), true, 5)
		text(Vector2(320, 307), _banner.text, 9, Color(RetroUI.TEXT_LIGHT, fade))
		if _banner.left <= 0.0:
			_banner = {}
	if not _event.is_empty():
		var info := EVENTS[_event.id]
		var wide := maxf(BOLD.get_string_size(info.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x, THIN.get_string_size(info.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x) + 20.0
		var area := Rect2(320.0 - wide * 0.5, 30, wide, 27)
		box(area, RetroUI.HEADER_DARK)
		draw_rect(Rect2(area.position, Vector2(wide * _event.left / _event.full, 2.5)), info.tint)
		text(Vector2(320, 43), info.name, 11, info.tint, true, 0)
		draw_string(THIN, Vector2(320.0 - THIN.get_string_size(info.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x * 0.5, 53), info.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.TEXT_LIGHT)
	if not _receipt.is_empty():
		_draw_receipt()


func _draw_receipt() -> void:
	var slide := 1.0 - clampf(minf(4.0 - _receipt.left, _receipt.left) * 5.0, 0.0, 1.0)
	var area := Rect2(LEFT + 8.0 - 170.0 * slide, 32, 146, 74)
	if area.position.x < LEFT - 60.0:
		return
	box(area, RetroUI.PANEL_BEIGE)
	draw_rect(Rect2(area.position, Vector2(146, 13)), RetroUI.HEADER_DARK)
	text(area.position + Vector2(6, 10), "FİŞ: %d cevher" % _receipt.count, 9, RetroUI.TEXT_LIGHT, false, 0)
	var at := area.position + Vector2(6, 24)
	var rows: Array[String] = ["Derinlik %d m,  x%.2f" % [int(_receipt.deep) * 10, float(_receipt.many)], "Paketler: %s" % W3Progress.short(_receipt.zip), "Temiz çıkış serisi %d" % _streak if _receipt.clean else "Hasarlı, seri bozuldu"]
	if _receipt.cut > 0.0:
		rows[2] = "Vinç payı -%%%d" % roundi(_receipt.cut * 100.0)
	for n in 3:
		draw_string(THIN, at + Vector2(0, n * 10), rows[n], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, [RetroUI.TEXT_DARK, RetroUI.TEXT_DARK, RetroUI.PEN_GREEN if _receipt.clean and _receipt.cut <= 0.0 else RetroUI.PEN_RED][n])
	text(at + Vector2(0, 41), "+%s DİŞ" % W3Progress.short(_receipt.sum), 14, RetroUI.PEN_GOLD, false, 0)
