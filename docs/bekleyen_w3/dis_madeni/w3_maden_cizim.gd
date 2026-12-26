extends "res://scripts/w3/kat/w3_maden_zemin.gd"
## Diş Madeni'nin görünüşü ve ekranda duran durumu. Kural yok: kurallar w3_kat_maden.gd, zemin w3_maden_zemin.gd.

const SKY: Texture2D = preload("res://assets/sprites/w3/maden_ufuk.png")
const TOWN: Texture2D = preload("res://assets/sprites/w3/maden_kule.png")
const STRATA: Texture2D = preload("res://assets/sprites/w3/maden_katman.png")
const TEETH: Texture2D = preload("res://assets/sprites/w3/maden_dis.png")
const ITEMS: Texture2D = preload("res://assets/sprites/w3/maden_esya.png")
const CAGE: Texture2D = preload("res://assets/sprites/w3/maden_asansor.png")
const TENT: Texture2D = preload("res://assets/sprites/w3/maden_tente.png")
const BALL: Texture2D = preload("res://assets/sprites/w3/maden_gulle.png")
const PICK: Texture2D = preload("res://assets/sprites/w3/maden_kazma.png")
const NIGHT := Color("12081a")
const STEEL_TINT := Color("7d88ad")
const STEEL_LIGHT := Color("e8edff")
const FLOSS := Color("e9fff4")
const TONGUE := Color("ff6f8c")
const TILE := 36
## maden_esya.png'deki sıra.
const ITEM_OF: Dictionary[int, int] = {ROCK: 0, COLA: 1, NERVE: 2, FILL: 3, STEEL: 4, SPIKE: 5, TRAP: 6, CHEST: 7}
const WARE_OF: Dictionary[int, int] = {CANS: 8, HEART: 9, NIGHT_TAPE: 10, BUCKET: 11, CROWN: 12, TOOL: 14, TOOL + 1: 15, TOOL + 2: 16, TOOL + 3: 17, TOOL + 4: 18}
const WARE_NAME: Dictionary[int, String] = {CANS: "3 KOLA", HEART: "1 CAN", NIGHT_TAPE: "25 SN UYKU", BUCKET: "8 DOLGU", JOKER: "PROTEZ (joker)"}
const TOOL_NAME: Array[String] = ["DİŞÇİ MATKABI", "SAKIZ BALONU", "FLORÜRLÜ KREM", "DELİCİ İĞNE", "DEV KERPETEN"]
const TOOL_WORDS: Array[String] = ["Kazmaya devam ettikçe hızlanırsın. Durunca soğur.", "Havada BOŞLUK basılı: balon şişer, yükselirsin.", "Asit ve sinir çarpması artık sana işlemez.", "Kancan iki blok etin içinden geçer, dişi kazmadan bulur.", "Köklü dişler tek asılışta gelir. Dipteki de korksun."]
const PATIENTS: Array[String] = ["MÜDÜR BEY", "NAZMİYE TEYZE", "KÖPEK BALIĞI", "ROBOT", "DEV BEBEK"]
const PLEAS: Array[String] = ["Toplantım var, ısıramıyorum.", "Leblebi yiyeceğim evladım.", "Üç bin tane vardı. Hepsi gitti.", "DİŞ.EXE BULUNAMADI", "Agu. (Tehdit ediyor.)"]

const EVENTS: Dictionary[String, Dictionary] = {
	"titreme": {"name": "ÇENE TİTREMESİ", "text": "Taşlar düşüyor, saklı dişler ortaya çıkıyor", "time": 11.0, "tint": Color("ff9a4a")},
	"damar": {"name": "ALTIN DAMAR", "text": "Yakındaki et altın diş döktü, kaçmadan kaz", "time": 14.0, "tint": Color("ffe36b")},
	"esneme": {"name": "ESNİYOR", "text": "Uçacak kadar hafifsin, ağız bu sırada uyanmaz", "time": 11.0, "tint": Color("8fdcff")},
	"kriz": {"name": "ŞEKER KRİZİ", "text": "Sen de mikroplar da iki kat hızlı", "time": 12.0, "tint": Color("ff8fd0")},
	"goc": {"name": "GAZ ÇIKARDI", "text": "Kola balonları yükseliyor: kancala, savur, patlat", "time": 12.0, "tint": Color("e0b050")},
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
## Ağzın uykusu (saniye). Biterse dil gelir.
var _sleep := 60.0
## İpteki dişler: {ore, worth, count, free}. Son eklenen oyuncuya en yakındır.
var _load: Array[Dictionary] = []
## Oyuncunun geçtiği yer (en yenisi başta): ip bunu izler.
var _trail: Array[Vector2] = []
## Kanca: {state, at, vel, cell, tense, ...}
var _rope := {}
var _sticks: Array[Dictionary] = []
var _shots: Array[Dictionary] = []
var _later: Array[Dictionary] = []
var _zaps: Array[Dictionary] = []
var _wobble: Array[Dictionary] = []
var _welds: Array[Dictionary] = []
var _crew: Array[Dictionary] = []
var _tongue := {}
var _belt: Array[Dictionary] = []
var _receipt := {}
var _order := {}
var _event := {}
var _banner := {}
var _offer := {}
var _taxi := 0.0
var _angry := false
var _cage := -HY
var _bombs := 1
var _fills := 4
var _gum := 0.0
var _spin := 0.0
var _lesson := 0
var _streak := 0
var _trips := 0
var _target := -1
var _deep := 0
var _record := 0
var _clean := true
var _lit: Array[int] = []
var _ride_left := 0.0
var _wisdom := 0.0
var _combo_pitch := 0
var _took := 0.0
var _jar := 0
var _dark: GradientTexture2D
var _halo: GradientTexture2D
var _drawn := Vector2.ZERO


# Kural dosyası bunları doldurur.
func _cap() -> int:
	return 8


func _sleep_max() -> float:
	return 60.0


func _hearts_max() -> int:
	return 3


func _light() -> float:
	return 100.0


func _weight() -> int:
	return 0


func _mult() -> float:
	return 1.0


func _price() -> float:
	return 0.0


func _taxi_cut() -> float:
	return 0.0


func _rope_len() -> float:
	return 110.0


## Sondaki dişler neyi bekliyor? (0: hiçbirini)
func _wants() -> int:
	return 0


func _is(event: String) -> bool:
	return _event.get("id", "") == event


## İpteki dişin yeri: 0 oyuncuya en yakını.
func _bead(rank: int) -> Vector2:
	if _trail.is_empty():
		return _pos
	return _trail[mini(4 + rank * 3, _trail.size() - 1)]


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


func _word(at: Vector2, words: String, tint: Color, size := 10) -> void:
	if not quiet:
		fx.word(_to(at) - Vector2(0, 16), words, tint, size, 1.0)


func _paint_lights() -> void:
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


func _icon(ore: int, at: Vector2, size: float, tint := Color.WHITE) -> void:
	if ore >= HEART:
		_item(WARE_OF[ore], at, size, tint)
	else:
		draw_texture_rect_region(TEETH, Rect2(at - Vector2(size, size) * 0.5, Vector2(size, size)), Rect2(ore * TILE, 0, TILE, TILE), tint)


func _item(n: int, at: Vector2, size := CELL, tint := Color.WHITE) -> void:
	draw_texture_rect_region(ITEMS, Rect2(at - Vector2(size, size) * 0.5, Vector2(size, size)), Rect2(n * 24, 0, 24, 24), tint)


func _shine(at: Vector2, wide: float, tint: Color) -> void:
	draw_texture_rect(_halo, Rect2(at - Vector2(wide, wide), Vector2(wide, wide) * 2.0), false, tint)


# ---------------------------------------------------------------- sahne

func _draw() -> void:
	if _halo == null:
		return
	_drawn = shift()
	_draw_sky()
	_draw_ground()
	_draw_shaft()
	_draw_things()
	_draw_foes()
	_draw_string()
	_draw_player()
	_draw_night()
	_draw_lights()
	_draw_tongue()
	_draw_rope()
	_draw_panels()
	_draw_words()


func _draw_sky() -> void:
	draw_rect(Rect2(LEFT, TOP, WIDE, 338), NIGHT)
	var edge := _to(Vector2.ZERO).y
	if edge < TOP - 4.0:
		return
	# Ağız uykusu azaldıkça üst çene iner.
	var bite := 26.0 * (1.0 - clampf(_sleep / _sleep_max(), 0.0, 1.0))
	draw_texture_rect_region(SKY, Rect2(LEFT + _drawn.x, edge - 128.0 + _drawn.y, WIDE, 128), Rect2(0, 96, WIDE, 128))
	draw_texture_rect_region(SKY, Rect2(LEFT + _drawn.x, edge - 224.0 + bite + _drawn.y, WIDE, 97), Rect2(0, 0, WIDE, 97))
	draw_rect(Rect2(LEFT, TOP, WIDE, maxf(0.0, edge - 224.0 + bite - TOP) + 1.0), Color("c04a72"))
	draw_texture(TOWN, Vector2(LEFT, edge - 224.0) + _drawn)
	draw_arc(Vector2(LEFT + SHAFT_X, edge - 105.0) + _drawn, 7.0, 0, TAU, 14, RetroUI.INK_BLACK, 6.0)
	draw_arc(Vector2(LEFT + SHAFT_X, edge - 105.0) + _drawn, 7.0, 0, TAU, 14, STEEL_LIGHT, 3.0)
	for n in 4:
		draw_circle(Vector2(LEFT + SHAFT_X, edge - 105.0) + _drawn + Vector2.from_angle(_pos.y * 0.06 + n * TAU / 4.0) * 4.0, 1.2, RetroUI.INK_BLACK)
	for n in 10:
		draw_rect(Rect2(LEFT + 310.0 + fmod(n * 10.0 + clock * 27.0, 100.0), edge - 20.0, 4, 2), STEEL_LIGHT)
	# Kavanoz dolar.
	for n in mini(_jar, 40):
		_icon([1, 2, 1, 3, 4, 1, 5, 2][n % 8], _to(Vector2(431 + (n % 5) * 9.0 + (n / 5 % 2) * 3.0, -13.0 - (n / 5) * 6.5)) + _drawn, 12.0)
	for n in mini(_belt.size(), 8):
		_icon(int(_belt[n].ore), _to(Vector2(404 - n * 12.0, -27.0)) + _drawn, 14.0)
	if not _order.is_empty():
		_draw_patient(edge)


## Koltuktaki hasta: istediği dişler ağzında karaltı olarak durur, getirdikçe dolar.
func _draw_patient(edge: float) -> void:
	var at := Vector2(LEFT + 90.0, edge - 62.0) + _drawn
	var happy: float = _order.get("happy", 0.0)
	stamp("maden_hasta", int(_order.who), at + Vector2(0, -absf(sin(clock * 12.0)) * 5.0 * happy), 1.1)
	var want: Array = _order.want
	var step_wide := minf(9.0, 24.0 / want.size())
	for n in want.size():
		var spot := at + Vector2((n - (want.size() - 1) * 0.5) * step_wide, 1.0)
		_icon(int(want[n]), spot, 10.0, Color.WHITE if _order.got[n] else Color(0.1, 0.0, 0.08, 0.75))
	if _pos.y > 30.0:
		return
	var wide := 26.0 + want.size() * 24.0
	var area := Rect2(at + Vector2(24, -56), Vector2(maxf(wide, 108.0), 43))
	box(area, RetroUI.PANEL_BEIGE)
	draw_colored_polygon(PackedVector2Array([area.position + Vector2(-9, 40), area.position + Vector2(0, 26), area.position + Vector2(0, 37)]), RetroUI.PANEL_BEIGE)
	text(area.position + Vector2(5, 9), PATIENTS[_order.who], 8, RetroUI.PEN_RED, false, 0)
	draw_string(THIN, area.position + Vector2(5, 18), PLEAS[_order.who], HORIZONTAL_ALIGNMENT_LEFT, area.size.x - 6.0, 8, RetroUI.TEXT_DARK)
	for n in want.size():
		var spot := area.position + Vector2(16 + n * 24.0, 31)
		_icon(int(want[n]), spot, 21.0, Color.WHITE if _order.got[n] else Color(1, 1, 1, 0.45))
		if _order.got[n]:
			draw_polyline(PackedVector2Array([spot + Vector2(2, 5), spot + Vector2(5, 9), spot + Vector2(11, 0)]), RetroUI.PEN_GREEN, 2.5)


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
		draw_line(bend + Vector2.DOWN, at + way * radius + Vector2.DOWN, Color(1, 0.9, 0.8, 0.5), 1.0)


func _draw_ground() -> void:
	var top := clampi(floori((_cam - 190.0) / CELL), 0, ROWS - 1)
	var low := clampi(floori((_cam + 190.0) / CELL) + 1, 0, ROWS)
	var ink := RetroUI.INK_BLACK
	var need := _wants()
	for row in range(top, low):
		var band := _band_of(row)
		var shade := Color.WHITE.darkened((row % BAND) * 0.012)
		for col in COLS:
			var i := row * COLS + col
			var at := _to(_center(i)) + _drawn
			var kind := _kind[i]
			var mark := absi(hash(i + 19 * _mouth))
			if kind in [DIRT, ROOT]:
				_earth(mark % 8, band, at, shade)
				continue
			_earth(8 + mark % 4, band, at, shade)
			if kind == ACID:
				var calm := row == 0 or _kind[i - COLS] == ACID
				var high := 0.0 if calm else 4.0 + sin(clock * 3.0 + col) * 1.5
				draw_rect(Rect2(at - Vector2(12, 12.0 - high), Vector2(24, 24.0 - high)), Color(0.55, 0.85, 0.2, 0.82))
				if not calm:
					draw_rect(Rect2(at - Vector2(12, 12.0 - high), Vector2(24, 2)), Color("e6ff8f"))
				draw_circle(at + Vector2(mark % 14 - 7, 9.0 - fmod(clock * 9.0 + mark % 20, 17.0)), 1.8, Color("e6ff8f"))
			elif kind == NERVE:
				var hot := _zaps.any(func(zap: Dictionary) -> bool: return i in zap.cells)
				_item(2, at, CELL, Color(3, 3, 3) if hot and int(clock * 24.0) % 2 else Color.WHITE.darkened(0.12 + 0.12 * sin(clock * 5.0 + col + row)))
			elif kind != EMPTY and kind != CORE:
				_item(ITEM_OF[kind], at + (Vector2(sin(clock * 50.0) * 1.5, 0) if _shaky.has(i) else Vector2.ZERO))
	for row in range(top, low):
		var band := _band_of(row)
		var hue := BAND_TINT[band].lightened(0.35)
		for col in COLS:
			var i := row * COLS + col
			var at := _to(_center(i)) + _drawn
			if not _kind[i] in [DIRT, ROOT]:
				if _is_solid(i) and _hp[i] < _hardness(i) - 0.001:
					_cracks(i, at)
				continue
			var corner := at - Vector2(12, 12)
			if _side_open(i, 0, -1):
				draw_rect(Rect2(corner, Vector2(CELL, 3.5)), ink)
				draw_rect(Rect2(corner + Vector2(0, 1.5), Vector2(CELL, 2.5)), hue)
				for j in 3:
					draw_rect(Rect2(corner + Vector2(1 + j * 8, 4), Vector2(5, 1 + absi(hash(i + j)) % 3)), hue.darkened(0.12))
			if _side_open(i, 0, 1):
				draw_rect(Rect2(at + Vector2(-12, 10), Vector2(CELL, 2)), ink)
				draw_rect(Rect2(at + Vector2(-12, 12), Vector2(CELL, 5)), Color(NIGHT, 0.45))
				# Etin altından salya damlar.
				if band == 0 and absi(hash(i)) % 4 == 0:
					draw_rect(Rect2(at + Vector2(absi(hash(i * 3)) % 16 - 8, 12), Vector2(2, 3.0 + 2.0 * sin(clock * 1.5 + i))), hue)
			if _side_open(i, -1, 0):
				draw_rect(Rect2(corner, Vector2(2, CELL)), ink)
			if _side_open(i, 1, 0):
				draw_rect(Rect2(at + Vector2(10, -12), Vector2(2, CELL)), ink)
			var ore := _ore[i]
			if ore > 0:
				_draw_ore(i, ore, at, need)
			if _hp[i] < _hardness(i) - 0.001:
				_cracks(i, at)
	if _target >= 0 and _mode in [WALK, LIFT] and _pos.y > -30.0:
		var at := _to(_center(_target)) + _drawn
		draw_rect(Rect2(at - Vector2(11.5, 11.5), Vector2(23, 23)), Color(1, 0.95, 0.75, 0.55), false, 1.0)
	_draw_wisdom()


func _draw_ore(i: int, ore: int, at: Vector2, need: int) -> void:
	var shaking: bool = _wobble.any(func(item: Dictionary) -> bool: return item.cell == i) or _rope.get("cell", -1) == i and _rope.state == "pull"
	var spot := at + (Vector2(randf_range(-1.5, 1.5), randf_range(-1.0, 1.0)) if shaking else Vector2.ZERO)
	var size := minf(20.0 + 3.5 * (_big[i] - 1.0), 28.0)
	if _kind[i] == ROOT:
		# Kökler komşu ete uzanır.
		for n in 4:
			var way := Vector2.from_angle(0.45 + n * 0.75)
			var end := spot + way * 19.0 + Vector2(sin(n * 3.0 + i) * 3.0, 0)
			draw_line(spot + way * 5.0, end, RetroUI.INK_BLACK, 5.0)
			draw_line(spot + way * 5.0, end, ORE_TINT[ore].darkened(0.18), 2.5)
		size = 25.0
	_shine(spot, size, Color(ORE_TINT[ore], 0.2 + 0.08 * sin(clock * 3.0 + i)))
	draw_circle(spot, size * 0.46, Color(NIGHT, 0.34))
	_icon(ore, spot, size)
	if need > 0 and (ore == need or ore == JOKER) and _center(i).distance_to(_pos) < _light():
		var beat := 0.5 + 0.5 * sin(clock * 7.0)
		draw_rect(Rect2(at - Vector2(11, 11), Vector2(22, 22)), Color(0.45, 1.0, 0.55, 0.35 + 0.6 * beat), false, 1.5)


func _side_open(i: int, x: int, y: int) -> bool:
	var col := i % COLS + x
	var row := i / COLS + y
	if row < 0:
		return true
	return col >= 0 and col < COLS and row < ROWS and _kind[row * COLS + col] in [EMPTY, ROCK, SPIKE, CHEST, ACID, FILL]


func _draw_wisdom() -> void:
	var at := _to(Vector2(SHAFT_X, (ROWS - 2.5) * CELL)) + _drawn
	if at.y > 460.0:
		return
	var pulled: bool = _rope.get("cell", -1) >= 0 and _rope.get("state", "") == "pull" and _kind[_rope.cell] == CORE
	var face := 2 if pulled else (1 if _wisdom > 0.02 else 0)
	at.y -= _wisdom * 16.0
	if pulled:
		at += Vector2(sin(clock * 60.0) * 2.0, 0)
	_shine(at, 110.0, Color(1.0, 0.85, 0.4, 0.28))
	stamp("maden_yirmilik", face, at, 1.32)
	if face == 0:
		text(at + Vector2(38 + sin(clock * 2.0) * 3.0, -34.0 - fmod(clock * 8.0, 14.0)), "Z", 12, RetroUI.TEXT_LIGHT)
	if _wisdom > 0.0:
		gauge(Rect2(at.x - 34, at.y - 58, 68, 6), _wisdom, RetroUI.ACCENT_AMBER)


## Asansör boşluğu: raylar, halat, kabin, istasyon lambaları.
func _draw_shaft() -> void:
	var end := _shaft_end() * CELL
	var top := _to(Vector2(SHAFT_X, 0)) + _drawn
	var low := _to(Vector2(SHAFT_X, end)) + _drawn
	for side: float in [-10.5, 8.5]:
		draw_rect(Rect2(top.x + side, maxf(TOP, top.y), 2.5, maxf(0.0, low.y - maxf(TOP, top.y))), Color("c98a4a"))
	for n in range(int(maxf(0.0, (_cam - 200.0) / 12.0)), int(minf(end, _cam + 200.0) / 12.0)):
		draw_rect(Rect2(top.x - 10, _to(Vector2(0, n * 12.0)).y + _drawn.y, 20, 1.5), Color(0.79, 0.54, 0.29, 0.4))
	var cabin := _to(Vector2(SHAFT_X, _cage)) + _drawn
	draw_line(Vector2(cabin.x, maxf(TOP, top.y - 105.0)), Vector2(cabin.x, cabin.y - 16.0), RetroUI.INK_BLACK, 3.0)
	draw_line(Vector2(cabin.x, maxf(TOP, top.y - 105.0)), Vector2(cabin.x, cabin.y - 16.0), STEEL_LIGHT, 1.0)
	draw_texture_rect(CAGE, Rect2(cabin - Vector2(13, 20), Vector2(26, 31)), false)
	for n in range(1, 5):
		var at := _to(Vector2(SHAFT_X, n * BAND * CELL + 6.0)) + _drawn
		if at.y > TOP - 20.0 and at.y < 380.0:
			_item(13, at + Vector2(-46, 4), 12.0, Color.WHITE if n <= _opened else Color(1.0, 0.3, 0.3))
			_item(13, at + Vector2(46, 4), 12.0, Color.WHITE if n <= _opened else Color(1.0, 0.3, 0.3))
			box(Rect2(at + Vector2(-34, -5), Vector2(24, 11)), RetroUI.HEADER_DARK)
			text(at + Vector2(-22, 4), "%d" % n, 9, RetroUI.ACCENT_GREEN if n <= _opened else RetroUI.ACCENT_RED, true, 0)


func _draw_things() -> void:
	for item in _loose:
		if not _seen(item.at):
			continue
		var at := _to(item.at) + _drawn
		if item.roll > 0:
			draw_circle(at, 10.0, RetroUI.INK_BLACK)
			draw_circle(at, 8.5, ORE_TINT[item.ore].darkened(0.2))
			draw_set_transform(at, clock * 14.0)
			_icon(item.ore, Vector2.ZERO, 14.0)
			draw_set_transform(Vector2.ZERO)
		elif item.ore >= TOOL:
			_shine(at, 34.0 + 4.0 * sin(clock * 3.0), Color(0.6, 1.0, 0.9, 0.7))
			_item(WARE_OF[item.ore], at - Vector2(0, 3.0 + 2.0 * sin(clock * 3.0)), 24.0)
		elif item.ore == CROWN:
			_shine(at, 26.0, Color(1, 0.8, 0.3, 0.5))
			_item(12, at - Vector2(0, 5.0 + sin(clock * 3.0)), 24.0)
		else:
			_icon(item.ore, at, 17.0, Color(0.55, 0.85, 1.0, 0.6) if item.free else Color.WHITE)
	for item in _sticks:
		var hot: bool = int(clock * 16.0) % 2 == 0 and item.left < 0.5
		_item(8, _to(item.at) + _drawn, 17.0, Color(2, 2, 2) if hot else Color.WHITE)
	for shot in _shots:
		var at := _to(shot.at) + _drawn
		draw_set_transform(at, clock * 14.0 if shot.has("bead") or shot.coin else shot.vel.angle())
		if shot.has("bead"):
			_icon(shot.bead.ore, Vector2.ZERO, 16.0)
		elif shot.coin:
			draw_circle(Vector2.ZERO, 5.0, RetroUI.INK_BLACK)
			draw_circle(Vector2.ZERO, 4.0, RetroUI.ACCENT_AMBER)
		else:
			draw_line(Vector2(-9, 0), Vector2(9, 0), RetroUI.INK_BLACK, 4.0)
			draw_line(Vector2(-8, 0), Vector2(8, 0), Color("9fffc0") if shot.mine else Color("f2d49a"), 2.0)
		draw_set_transform(Vector2.ZERO)
	for man in _crew:
		if not _seen(man.at) or _pos.y < 0.0:
			continue
		var at := _to(man.at) + _drawn
		stamp("virus", int(clock * 5.0) % 2, at, 0.32, Color(0.7, 1.0, 0.8), 0.0 if man.strike > 0.0 else sin(clock * 14.0) * 0.2)
		if man.strike > 0.0:
			box(Rect2(at + Vector2(-15, -25), Vector2(30, 12)), RetroUI.PANEL_BEIGE)
			text(at + Vector2(0, -16), "GREV", 9, RetroUI.ACCENT_RED, true, 0)


func _draw_foes() -> void:
	for foe in _foes:
		if _seen(foe.at):
			_draw_foe(foe, _to(foe.at) + _drawn)
	for foe in _foes:
		if foe.kind == "peri" and foe.state == 0 and _seen(foe.at):
			var left: float = foe.at.x - (36.0 if foe.face > 0.0 else 156.0)
			draw_texture(TENT, _to(Vector2(left, foe.at.y - 32.0)) + _drawn)


func _draw_foe(foe: Dictionary, at: Vector2) -> void:
	var tint := Color(3, 3, 3) if foe.sting > 0.0 else Color.WHITE
	match str(foe.kind):
		"mikrop":
			stamp("virus", 2 if foe.sting > 0.0 else int(clock * 5.0 + foe.age) % 2, at + Vector2(0, -2), 0.42, tint, 0.0, foe.face < 0.0)
		"kurt":
			var way: Vector2 = foe.vel.normalized() if foe.vel.length() > 2.0 else Vector2(foe.face, 0)
			var buried := _cell(foe.at) >= 0 and _is_solid(_cell(foe.at))
			var hue := Color("f6e6a0") if not buried else Color(0.95, 0.85, 0.6, 0.75)
			for n in range(4, -1, -1):
				var part := at - way * n * 5.0 + way.orthogonal() * sin(clock * 11.0 + n * 1.1) * 2.6
				var wide := 6.2 - n * 0.7
				draw_circle(part, wide + 1.3, RetroUI.INK_BLACK)
				draw_circle(part, wide, (hue if n % 2 == 0 else hue.darkened(0.16)) if foe.sting <= 0.0 else Color.WHITE)
			for side: float in [-1.0, 1.0]:
				draw_circle(at + way * 2.0 + way.orthogonal() * side * 3.0, 1.9, Color.WHITE)
				draw_circle(at + way * 2.7 + way.orthogonal() * side * 3.0, 0.9, RetroUI.INK_BLACK)
				draw_line(at + way * 5.0 + way.orthogonal() * side * 2.0, at + way * (9.0 + sin(clock * 20.0)) + way.orthogonal() * side, RetroUI.INK_BLACK, 2.0)
			if foe.state == 1 and foe.has("bead"):
				_icon(foe.bead.ore, at + way * 10.0, 15.0)
		"balon":
			var hot: bool = foe.state == 1 and int(clock * 20.0) % 2 == 0
			var size := 9.0 + sin(clock * 3.0 + foe.age) + (3.0 if foe.state == 1 else 0.0)
			draw_circle(at, size + 1.4, RetroUI.INK_BLACK)
			draw_circle(at, size, Color.WHITE if hot else Color("b8562f"))
			draw_circle(at - Vector2(3, 3), size * 0.35, Color("ffd8b0"))
			for n in 3:
				draw_circle(at + Vector2(n * 4 - 4, 3.0 - fmod(clock * 7.0 + n * 3.0, 8.0)), 1.0, Color("ffd8b0"))
		"peri":
			stamp("maden_peri", (4 + int(clock * 9.0) % 2) if foe.state == 1 else int(clock * 7.0) % 4, at + Vector2(0, -3.0 + sin(clock * 2.5) * 2.0), 1.02, tint, 0.0, foe.face < 0.0)
			if foe.state == 1:
				gauge(Rect2(at.x - 13, at.y - 27, 26, 3), foe.hp / foe.full, RetroUI.ACCENT_RED)
		"gulle":
			draw_set_transform(at, foe.at.x * 0.09 if foe.state == 1 else 0.0, Vector2.ONE * 0.52)
			draw_texture(BALL, Vector2(-24, -24))
			draw_set_transform(Vector2.ZERO)
		"kaya":
			_item(0, at)
		"mal":
			draw_rect(Rect2(at + Vector2(-8, 7), Vector2(16, 5)), RetroUI.INK_BLACK)
			draw_rect(Rect2(at + Vector2(-7, 8), Vector2(14, 4)), Color("e0559a"))
			_icon(foe.ware, at + Vector2(0, -2.0 + sin(clock * 3.0 + foe.age)), 18.0)
			if foe.at.distance_to(_pos) < 110.0:
				text(at + Vector2(0, -14), "%d" % int(_price()), 9, RetroUI.ACCENT_AMBER)


# ---------------------------------------------------------------- ip

func _draw_string() -> void:
	if _load.is_empty():
		return
	var count := _load.size()
	var from := _to(_pos) + _drawn + Vector2(-_face * 4.0, 1)
	for rank in count:
		var at := _to(_bead(rank)) + _drawn + Vector2(0, 2.0 + sin(clock * 6.0 + rank) * 0.8)
		draw_line(from, at, RetroUI.INK_BLACK, 2.6)
		draw_line(from, at, FLOSS, 1.2)
		from = at
	for rank in range(count - 1, -1, -1):
		var bead := _load[count - 1 - rank]
		var at := _to(_bead(rank)) + _drawn + Vector2(0, 2.0 + sin(clock * 6.0 + rank) * 0.8)
		_icon(bead.ore, at, 15.0 if bead.ore < GOLD else 18.0, Color(0.6, 0.9, 1.0, 0.75) if bead.free else Color.WHITE)
	for item in _welds:
		var share: float = item.age / 0.45
		var at := _to(_bead(0)) + _drawn
		draw_arc(at, 6.0 + 24.0 * share, 0, TAU, 20, Color(ORE_TINT[item.ore], 1.0 - share), 3.0)
		_icon(item.ore, at - Vector2(0, 20.0 * share), 18.0 + 16.0 * sin(share * PI), Color(1.5, 1.5, 1.5, 1.0 - share * share))


func _draw_rope() -> void:
	if _rope.is_empty():
		if _mode == WALK and _pos.y > -40.0 and not pad.fire and _lesson >= 3:
			# Kancanın yetişeceği yer.
			var way := (Vector2(pad.aim.x - LEFT, pad.aim.y - MID + _cam) - _pos).limit_length(_rope_len())
			var end := _to(_pos + way)
			draw_circle(end, 2.0, Color(FLOSS, 0.5))
			for n in range(1, 6):
				draw_circle(_to(_pos + way * n / 6.0), 0.8, Color(FLOSS, 0.3))
		return
	var from := _to(_pos) + _drawn
	var at := _to(_rope.at) + _drawn
	var tense: float = _rope.get("tense", 0.0)
	var bend := (from + at) * 0.5 + Vector2(0, 7.0 * (1.0 - minf(1.0, tense * 2.0)) if _rope.state != "wall" else 0.0)
	if tense > 0.0:
		bend += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * tense * 2.5
	var hue := FLOSS.lerp(RetroUI.ACCENT_RED, clampf(tense, 0.0, 1.0))
	draw_polyline(PackedVector2Array([from, bend, at]), RetroUI.INK_BLACK, 3.4)
	draw_polyline(PackedVector2Array([from, bend, at]), hue, 1.6)
	draw_circle(at, 4.0, RetroUI.INK_BLACK)
	draw_circle(at, 2.6, STEEL_LIGHT)
	if _rope.state == "pull" and _rope.cell >= 0 and _kind[_rope.cell] != CORE:
		var mid := _to(_center(_rope.cell)) + _drawn
		draw_arc(mid, 16.0, -PI * 0.5, -PI * 0.5 + TAU, 24, RetroUI.INK_BLACK, 5.0)
		draw_arc(mid, 16.0, -PI * 0.5, -PI * 0.5 + TAU * clampf(tense, 0.01, 1.0), 24, RetroUI.ACCENT_GREEN.lerp(RetroUI.ACCENT_AMBER, tense), 3.0)


# ---------------------------------------------------------------- dil

func _draw_tongue() -> void:
	if _tongue.is_empty():
		return
	var trail: Array = _tongue.trail
	var line := PackedVector2Array()
	for n in trail.size():
		var spot := _to(trail[n]) + _drawn
		if spot.y > -60.0 and spot.y < 420.0:
			line.append(spot + Vector2(sin(clock * 5.0 + n * 0.6), cos(clock * 4.0 + n * 0.5)) * 1.6)
	var tip := _to(_tongue.at) + _drawn
	line.append(tip)
	if line.size() >= 2:
		draw_polyline(line, RetroUI.INK_BLACK, 21.0)
		draw_polyline(line, TONGUE.darkened(0.15), 17.0)
		draw_polyline(line, TONGUE, 12.0)
		draw_polyline(line, TONGUE.lightened(0.3), 2.0)
	var hue := Color.WHITE if _tongue.sting > 0.0 else TONGUE
	var wide := 12.0 + sin(clock * 9.0)
	draw_circle(tip, wide + 2.0, RetroUI.INK_BLACK)
	draw_circle(tip, wide, hue)
	draw_circle(tip - Vector2(3, 4), 3.5, hue.lightened(0.5))
	for n in 5:
		draw_circle(tip + Vector2.from_angle(n * 1.3 + 0.5) * 7.0, 1.5, hue.darkened(0.2))
	if _tongue.wait > 0.0:
		text(tip + Vector2(0, -18), "AĞZI YANDI", 9, RetroUI.ACCENT_AMBER)


# ---------------------------------------------------------------- oyuncu

func _frame_now() -> int:
	if _mode == LIFT:
		return int(clock * 4.0) % 4 if _swing <= 0.0 else 18 + mini(3, int((0.16 - _swing) / 0.04))
	if _mode != WALK:
		return 22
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
	if _gum > 0.0 and not _grounded and pad.jump and tool("sakiz") and _vel.y < 0.0 and _mode == WALK and _spent_gum:
		var size := 9.0 + 5.0 * (1.0 - _gum / 1.5)
		var spot := at + Vector2(0, -26.0 - size)
		draw_line(at + Vector2(0, -12), spot, RetroUI.INK_BLACK, 2.0)
		draw_circle(spot, size + 1.5, RetroUI.INK_BLACK)
		draw_circle(spot, size, Color("ff7fc0"))
		draw_circle(spot - Vector2(size, size) * 0.35, size * 0.3, Color("ffd8ee"))
	stamp("disket", _frame_now(), at + Vector2(0, -9), 0.6, Color.WHITE, 0.0, _face < 0.0)
	if not _mode in [WALK, LIFT]:
		return
	var flip := -1.0 if _face < 0.0 else 1.0
	var turn := 0.5 + 0.08 * sin(clock * 3.0)
	var hand := at + Vector2(flip * 7.0, 2)
	if _swing > 0.0:
		var share := 1.0 - _swing / 0.16
		hand = at + _swing_way * (5.0 + 9.0 * sin(share * PI))
		turn = _swing_way.angle() * flip + (PI if flip < 0.0 else 0.0) + 0.75 + lerpf(-1.5, 0.7, ease(share, 0.4))
		draw_arc(at, 23.0, _swing_way.angle() - 0.9 * flip, _swing_way.angle() + (share * 1.6 - 0.8) * flip, 10, Color(1, 1, 0.85, 0.7 * (1.0 - share)), 5.0)
	if tool("matkap") and _spin > 0.15:
		draw_set_transform(at + _swing_way * 9.0, _swing_way.angle(), Vector2(1.0, -1.0 if _swing_way.x < 0.0 else 1.0))
		_item(14, Vector2(sin(clock * 70.0), 0), 20.0, Color.WHITE.lerp(Color(2.0, 1.2, 0.8), _spin))
	else:
		draw_set_transform(hand, turn * flip, Vector2(flip, 1) * 0.72)
		draw_texture(PICK, Vector2(-8, -20))
	draw_set_transform(Vector2.ZERO)
	if not game.progress.form.is_empty():
		var baki_at := at + Vector2(-_face * 18.0, -14.0 + sin(clock * 2.5) * 2.0)
		stamp("baki", W3Forms.index(game.progress.form) * 3 + int(clock * 3.0) % 3, baki_at, 0.3)


var _spent_gum := false


func _draw_night() -> void:
	var deep := clampf((_pos.y / CELL - 0.5) / 7.0, 0.0, 1.0) * 0.8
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


## Karanlığın üstünde parlayanlar.
func _draw_lights() -> void:
	if _pos.y > 0.0:
		_shine(_to(_pos), 70.0, Color(1, 0.8, 0.5, 0.12))
	var top := clampi(floori((_cam - 180.0) / CELL), 0, ROWS - 1)
	var low := clampi(floori((_cam + 180.0) / CELL) + 1, 0, ROWS)
	for i in range(top * COLS, low * COLS):
		var kind := _kind[i]
		var ore := _ore[i]
		if ore == 0 and not kind in [NERVE, ACID, CHEST]:
			continue
		var at := _to(_center(i)) + _drawn
		match kind:
			NERVE:
				_shine(at, 20.0 + 2.0 * sin(clock * 4.0 + i), Color(1.0, 0.85, 0.3, 0.3))
			ACID:
				_shine(at, 18.0, Color(0.6, 1.0, 0.2, 0.12))
			CHEST:
				_shine(at, 18.0, Color(0.4, 1.0, 1.0, 0.25))
		if ore == 0:
			continue
		var rich := _big[i] >= 2.95
		if rich or ore >= GOLD and ore != ROTTEN and ore != LULL or (i * 13 + int(clock * 1.5)) % 13 == 0:
			var beat := maxf(0.0, sin(clock * 3.0 + i * 1.7))
			var s := 1.0 + (6.0 if rich else 4.0) * beat
			var hue := Color(Color.WHITE if rich else ORE_TINT[ore], 0.35 + 0.6 * beat)
			draw_rect(Rect2(at - Vector2(s, 0.75), Vector2(s * 2.0, 1.5)), hue)
			draw_rect(Rect2(at - Vector2(0.75, s), Vector2(1.5, s * 2.0)), hue)
	for band in 5:
		if _clinic[band] >= 0:
			var at := _to(_center(_clinic[band])) + _drawn
			if at.y > -60.0 and at.y < 420.0:
				_shine(at, 60.0 + 6.0 * sin(clock * 2.0), Color(0.5, 1.0, 0.9, 0.35))
	for item in _sticks:
		_shine(_to(item.at), 22.0, Color(1.0, 0.8, 0.3, 0.6))
	for foe in _foes:
		if foe.kind == "peri" and _seen(foe.at):
			_shine(_to(foe.at), 60.0, Color(1.0, 0.6, 0.85, 0.3))


# ---------------------------------------------------------------- panel

func _draw_panels() -> void:
	for side in 2:
		var x := 0.0 if side == 0 else LEFT + WIDE
		draw_rect(Rect2(x, TOP, LEFT, 338), Color("3a1c3c"))
		for n in 9:
			draw_rect(Rect2(x, TOP + n * 40.0, LEFT, 1), Color("4b2750"))
		var inner := LEFT - 4.0 if side == 0 else LEFT + WIDE
		draw_rect(Rect2(inner, TOP, 4, 338), RetroUI.INK_BLACK)
		draw_rect(Rect2(inner + (0.0 if side == 0 else 2.5), TOP, 1.5, 338), BAND_TINT[0])
	for n in maxi(_hearts_max(), _hearts):
		_item(9, Vector2(12 + (n % 4) * 14.0, 33 + (n / 4) * 13.0), 14.0, Color.WHITE if n < _hearts else Color(0.25, 0.2, 0.35))
	# Uyku: göz kapağı pil gibi.
	var share := clampf(_sleep / _sleep_max(), 0.0, 1.0)
	var low := _sleep < 12.0 and _pos.y > 0.0
	var hue := RetroUI.ACCENT_RED if low else (RetroUI.ACCENT_AMBER if share < 0.45 else Color("b8a8ff"))
	var eye := Vector2(13, 63)
	draw_circle(eye, 7.5, RetroUI.INK_BLACK)
	draw_circle(eye, 6.0, Color.WHITE)
	draw_circle(eye + Vector2(sin(clock) * 1.5, 1), 2.4, RetroUI.ACCENT_RED if low else RetroUI.INK_BLACK)
	draw_rect(Rect2(eye - Vector2(6.5, 6.5), Vector2(13, 13.0 * share)), Color("e58aa0"))
	gauge(Rect2(25, 55, 36, 6), share, hue)
	text(Vector2(43, 71), "UYANDI!" if _sleep <= 0.0 else "UYKU %d" % ceili(_sleep), 8, hue)
	# İp
	var cap := _cap()
	var weight := _weight()
	text(Vector2(32, 87), "İP %d/%d" % [weight, cap], 9, RetroUI.ACCENT_AMBER if weight >= cap else RetroUI.TEXT_LIGHT)
	box(Rect2(7, 92, 50, 78), RetroUI.HEADER_DARK)
	var cols := 4 if cap <= 20 else 5
	var cell := 50.0 / cols
	var rows := int(78.0 / cell)
	for n in mini(cap, cols * rows):
		draw_rect(Rect2(7 + (n % cols) * cell + 1, 92 + (n / cols) * cell + 1, cell - 2, cell - 2), Color("4a2c50"))
	var from := maxi(0, _load.size() - cols * rows)
	for n in range(from, _load.size()):
		var k := n - from
		_icon(int(_load[n].ore), Vector2(7 + (k % cols + 0.5) * cell, 92 + (k / cols + 0.5) * cell), cell, Color(0.6, 0.9, 1.0, 0.75) if _load[n].free else Color.WHITE)
	var need := _wants()
	if need > 0 and from == 0 and _load.size() < cols * rows:
		var k := _load.size()
		_icon(need, Vector2(7 + (k % cols + 0.5) * cell, 92 + (k / cols + 0.5) * cell), cell, Color(0.5, 1.0, 0.6, 0.35 + 0.35 * sin(clock * 7.0)))
	text(Vector2(32, 183), "x%.2f" % _mult(), 11, RetroUI.ACCENT_AMBER)
	# Sipariş
	if not _order.is_empty():
		text(Vector2(32, 199), "SİPARİŞ", 8, RetroUI.TEXT_DIM)
		var want: Array = _order.want
		box(Rect2(5, 204, 54, 20 if want.size() <= 3 else 36), RetroUI.PANEL_BEIGE)
		for n in want.size():
			var spot := Vector2(14 + (n % 3) * 18.0, 214 + (n / 3) * 16.0)
			_icon(int(want[n]), spot, 16.0, Color.WHITE if _order.got[n] or _load.any(func(bead: Dictionary) -> bool: return bead.ore == want[n]) else Color(0.35, 0.3, 0.4, 0.8))
			if _order.got[n]:
				draw_rect(Rect2(spot + Vector2(-7, 7), Vector2(14, 1.5)), RetroUI.PEN_GREEN)
	_item(8, Vector2(14, 256), 16.0, Color.WHITE if _bombs > 0 else Color(0.3, 0.25, 0.4))
	text(Vector2(25, 260), "[1] %d" % _bombs, 9, RetroUI.TEXT_LIGHT if _bombs > 0 else RetroUI.TEXT_DIM, false)
	_item(3, Vector2(14, 274), 13.0, Color.WHITE if _fills > 0 else Color(0.3, 0.25, 0.4))
	text(Vector2(25, 278), "[%s] %d" % [W3Lines.key_name("w3_fill"), _fills], 9, RetroUI.TEXT_LIGHT if _fills > 0 else RetroUI.TEXT_DIM, false)
	if not _load.is_empty():
		_icon(int(_load[-1].ore), Vector2(14, 292), 15.0)
		text(Vector2(25, 296), "[2] AT", 9, RetroUI.TEXT_LIGHT, false)
	for n in 5:
		if tool(TOOL_IDS[n]):
			_item(14 + n, Vector2(10 + n * 11.5, 316), 13.0)
	if _streak > 0:
		text(Vector2(32, 344), "TEMİZ x%d" % _streak, 9, RetroUI.ACCENT_GREEN)
	# Derinlik cetveli
	text(Vector2(606, 38), "DERİNLİK", 8, RetroUI.TEXT_DIM)
	text(Vector2(606, 51), "%d mm" % (_row_now() * 10), 11, RetroUI.TEXT_LIGHT)
	var rail := Rect2(590, 60, 14, 250)
	box(rail, RetroUI.HEADER_DARK)
	for n in 5:
		var y := 60 + n * 50.0
		draw_rect(Rect2(590, y, 14, 50), BAND_TINT[n])
		draw_rect(Rect2(590, y, 14, 1.5), RetroUI.INK_BLACK)
		draw_rect(Rect2(590, y + 1.5, 3, 48.5), BAND_TINT[n].lightened(0.3))
		if n > 0:
			draw_circle(Vector2(597, y + 1), 4.5, RetroUI.INK_BLACK)
			draw_circle(Vector2(597, y + 1), 3.2, RetroUI.ACCENT_GREEN if n <= _opened else RetroUI.ACCENT_RED)
		# Alınmamış alet nerede?
		if _clinic[n] >= 0:
			var at := Vector2(615, 60 + 250.0 * (_clinic[n] / COLS) / float(BAND * 5))
			_item(14 + n, at, 14.0 + sin(clock * 4.0), Color.WHITE if n <= _opened else Color(0.0, 0.0, 0.0, 0.6))
	draw_rect(Rect2(595, 60, 4, 250.0 * _shaft_end() / float(BAND * 5)), Color("c98a4a"))
	draw_rect(Rect2(586, 60 + 250.0 * minf(1.0, _record / float(BAND * 5)), 22, 1.5), RetroUI.TEXT_LIGHT)
	var mark := 60 + 250.0 * clampf(_pos.y / CELL / (BAND * 5), 0.0, 1.0)
	if not _tongue.is_empty():
		var y := 60 + 250.0 * clampf(_tongue.at.y / CELL / (BAND * 5), 0.0, 1.0)
		draw_rect(Rect2(581, 60, 4, y - 60.0), TONGUE)
		draw_circle(Vector2(583, y), 4.0, TONGUE)
	stamp("disket", 0, Vector2(597, mark - 4), 0.26)
	stamp("maden_yirmilik", 1 if _wisdom > 0.0 else 0, Vector2(597, 325), 0.36)
	text(Vector2(606, 354), "%d. AĞIZ" % _mouth, 8, RetroUI.ACCENT_AMBER)


# ---------------------------------------------------------------- yazılar

func _tag(at: Vector2, words: String, tint: Color, size := 10) -> void:
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 12.0
	at.x = clampf(at.x, LEFT + wide * 0.5 + 4.0, LEFT + WIDE - wide * 0.5 - 4.0)
	box(Rect2(at.x - wide * 0.5, at.y - size, wide, size + 5.0), RetroUI.HEADER_DARK)
	text(at, words, size, tint, true, 0)


func _draw_words() -> void:
	var at := _to(_pos)
	var up_key := W3Lines.key_name("w3_up")
	var down_key := W3Lines.key_name("w3_down")
	if not _offer.is_empty():
		_tag(at + Vector2(0, -46), "[%s] AL: %s, %d DİŞ" % [up_key, WARE_NAME[_offer.ware], int(_price())], RetroUI.ACCENT_AMBER)
		_tag(at + Vector2(0, -31), "SAĞ TIK: İPLE ÇAL", RetroUI.ACCENT_RED, 8)
	elif _mode == LIFT:
		_tag(at + Vector2(0, -34), "[%s] ÇIK   [%s] İN   YANA YÜRÜ: ÇIK" % [up_key, down_key], RetroUI.ACCENT_GREEN, 8)
	elif _mode == WALK and _pos.y < 0.0 and absf(_pos.x - SHAFT_X) < 26.0 and _belt.is_empty():
		_tag(at + Vector2(0, -34), "[%s] ASANSÖRLE İN" % down_key, RetroUI.ACCENT_GREEN, 9)
	elif _taxi > 0.0:
		_tag(at + Vector2(0, -34), "PERİ GELİYOR", Color("ff9ad0"), 9)
	elif _mode == WALK and _pos.y > 30.0 and _lesson >= 5 and not _angry and (_sleep < 12.0 or _weight() >= _cap()):
		_tag(at + Vector2(0, -34), "[3] PERİ TAKSİ" + ("" if _taxi_cut() <= 0.0 else ", PAYI %%%d" % roundi(_taxi_cut() * 100.0)), RetroUI.ACCENT_RED if _sleep < 12.0 else RetroUI.ACCENT_AMBER, 9)
	if _lesson < 5 and _mode in [WALK, LIFT]:
		var words: String = ["TOPRAĞA NİŞAN AL, SOL TIK BASILI TUT: KAZ", "DİŞLERİ TOPLA: İPİNE DİZİLİR, PEŞİNDEN GELİR", "YAN YANA 3 AYNI DİŞ KAYNAR, BİR ÜSTÜ OLUR. SÜT DİŞİ TOPLA", "SAĞ TIK BASILI TUT: İPİ AT. DUVAR SENİ ÇEKER, DİŞİ SEN ÇEKERSİN", "ORTADAKİ BOŞLUĞA GİR: ASANSÖR SENİ TUTAR, [%s] ÇIKAR, DİŞLER SATILIR" % up_key][_lesson]
		_tag(Vector2(320, 348), words, RetroUI.ACCENT_AMBER if int(clock * 3.0) % 4 else Color.WHITE, 11)
	if _mode == RIDE:
		_tag(Vector2(320, 348), "DİLİ SEN SÜRÜYORSUN: %.0f" % ceilf(_ride_left), RetroUI.ACCENT_GREEN, 12)
	if not _banner.is_empty():
		_banner.left -= get_process_delta_time()
		var fade := clampf(minf(_banner.left, _banner.full - _banner.left) * 4.0, 0.0, 1.0)
		if _banner.has("item"):
			draw_rect(Rect2(LEFT, 226, WIDE, 92), Color(NIGHT, 0.75 * fade))
			_shine(Vector2(320, 248), 50.0, Color(0.6, 1.0, 0.9, 0.6 * fade))
			_item(_banner.item, Vector2(320, 248), 40.0 + 3.0 * sin(clock * 4.0), Color(1, 1, 1, fade))
		text(Vector2(320, 292), _banner.name, 20, Color(_banner.tint, fade), true, 5)
		text(Vector2(320, 308), _banner.text, 10, Color(RetroUI.TEXT_LIGHT, fade))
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
	var area := Rect2(LEFT + WIDE - 154.0 + 170.0 * slide, 32, 146, 74)
	if area.position.x > LEFT + WIDE - 90.0:
		return
	box(area, RetroUI.PANEL_BEIGE)
	draw_rect(Rect2(area.position, Vector2(146, 13)), RetroUI.HEADER_DARK)
	text(area.position + Vector2(6, 10), "FİŞ: %d diş" % _receipt.count, 9, RetroUI.TEXT_LIGHT, false, 0)
	var at := area.position + Vector2(6, 24)
	var rows: Array[String] = ["Derinlik %d mm,  x%.2f" % [int(_receipt.deep) * 10, float(_receipt.many)], "Hastaya: %s" % W3Progress.short(_receipt.order), "Temiz çıkış serisi %d" % _streak if _receipt.clean else "Hasarlı, seri bozuldu"]
	if _receipt.cut > 0.0:
		rows[2] = "Peri payı -%%%d" % roundi(_receipt.cut * 100.0)
	for n in 3:
		draw_string(THIN, at + Vector2(0, n * 10), rows[n], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, [RetroUI.TEXT_DARK, RetroUI.TEXT_DARK, RetroUI.PEN_GREEN if _receipt.clean and _receipt.cut <= 0.0 else RetroUI.PEN_RED][n])
	text(at + Vector2(0, 41), "+%s DİŞ" % W3Progress.short(_receipt.sum), 14, RetroUI.PEN_GOLD, false, 0)
