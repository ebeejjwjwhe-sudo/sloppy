extends W3Kat
## İNDİRME GÖLÜ'nün görünüşü ve ekranda duran durumu. Kurallar w3_kat_gol.gd'dedir, resimler tools/build_fish3.py üretimidir.
## Göl kendi ölçüsündedir: x SIDE.x..SIDE.y, y su yüzünden aşağı. _to() gölden ekrana, _from() ekrandan göle çevirir; kamera büyüdükçe uzaklaşır.

enum { IDLE, CAST, DIVE, GULP, STUCK, REEL, SKY, BELLY, DRAIN }

const SIDE := Vector2(-280, 920)
## Katların dibi.
const ZONES: Array[float] = [330.0, 720.0, 1160.0, 1640.0]
const ZONE_NAMES: Array[String] = ["SIĞ SULAR", "KABLO ORMANI", "SUNUCU MEZARLIĞI", "ÇUKUR"]
const ZONE_WORDS: Array[String] = ["Güneş var, reklam var.", "Kablolar yosun tutmuş.", "Burada biri hâlâ yedek alıyor.", "En altta bir tıpa var. Çekme."]
## Boylara göre balığın yarı uzunluğu ve kameranın uzaklığı.
const HALF: Array[float] = [6.0, 10.0, 14.0, 19.0, 25.0, 32.0, 41.0, 53.0, 92.0, 30.0]
const ZOOMS: Array[float] = [1.85, 1.8, 1.62, 1.42, 1.24, 1.08, 0.93, 0.8, 0.6]
const GIANT := 23
const PLUG := Vector2(320, 1604)
const STREAMS: Array[Dictionary] = [
	{"area": Rect2(430, 190, 90, 480), "way": 1.0}, {"area": Rect2(-120, 420, 90, 520), "way": -1.0}, {"area": Rect2(690, 640, 100, 460), "way": 1.0},
	{"area": Rect2(150, 830, 100, 560), "way": -1.0}, {"area": Rect2(520, 1180, 110, 360), "way": 1.0},
]
const LINE_TIME := 10.0
const MOST_LAYERS := 14
const BOOM_WAIT := 12.0
const SIZE_NAME: Array[String] = ["KB", "MB", "GB", "TB"]
const SIZE_TINT: Array[Color] = [Color("dfe8ee"), Color("8ed454"), Color("f7c331"), Color("ff8fd0")]
const FOAM := Color("bfeaf5")
const FEET := Vector2(108, -16)
const TIP := Vector2(152, -60)
const GO := Color("8dff6a")
const DEEPS: Array[Color] = [Color("4aa6d2"), Color("2f7fae"), Color("1f6a72"), Color("2c2a66"), Color("150a26")]
## Her yeni gölün suyu başka renktir.
const LAKES: Array[Color] = [Color.WHITE, Color(0.8, 1.15, 0.75), Color(1.25, 0.8, 1.05), Color(1.35, 0.95, 0.6), Color(0.75, 0.85, 1.35)]

var _mode := IDLE
var _data: Array[Dictionary] = []
var _cam := Vector2(320, 46)
var _zoom := 1.0
## Sen: {at, vel, face, phase, roll}. Kaç kat yutulduğun _stack'tedir, sonuncusu en dıştaki balıktır.
var _me := {"at": Vector2(320, 20), "vel": Vector2.ZERO, "face": 1.0, "phase": 0.0, "roll": 0.0, "hidden": false}
var _stack: Array[Dictionary] = []
var _fish: Array[Dictionary] = []
var _crumbs: Array[Dictionary] = []
var _foes: Array[Dictionary] = []
var _ads: Array[Dictionary] = []
var _hooks: Array[Dictionary] = []
var _shells: Array[Dictionary] = []
var _loot: Array[Dictionary] = []
var _prey := {}
var _giant := {}
var _air := {}
var _gull := {}
var _event := {}
var _event_left := 0.0
## Coşkuda ikinci olay da aynı anda sürer.
var _also := ""
var _whirl := Vector2.ZERO
var _line := 13.0
var _bag := 0.0
var _bites := 0
var _belly := 0
var _lured := 0.0
var _surf := 0.0
var _plug := false
var _lake := 1
var _land := 320.0
var _cast_age := 0.0
var _gulp_age := 0.0
var _gulp_from := Vector2.ZERO
var _bite_wait := 0.0
var _stuck := 0
var _belly_left := 0.0
var _in_at := Vector2(320, 180)
var _top := -1
var _haul := 0
var _best_haul := 0
var _drain := 0.0
var _turned := false
var _boom := {}
var _boom_wait := 0.0
var _wanted := 0
var _wanted_left := 0.0
var _card := {}
var _sum := {}
var _lesson := 9
var _lesson_age := 0.0
var _words := ""
var _flash := 0.0
var _chew := 0.0
var _cheer := 0.0

var _base := Transform2D.IDENTITY
var _upright := 1.0
var _zone_seen := -1
var _zone_age := 9.0


# ---------------------------------------------------------------- sorular

## Şimdiki boyun: 0 çıplak kanca.
func _k() -> int:
	return 0 if _stack.is_empty() else int(_stack[-1].tier)


func _half_me() -> float:
	return HALF[_k()]


func _half(fish: Dictionary) -> float:
	return HALF[int(fish.tier)] * (0.72 + 0.28 * float(fish.grow))


func _mouth(fish: Dictionary) -> Vector2:
	return (fish.at as Vector2) + Vector2(float(fish.face) * 0.72, 0.12) * _half(fish)


## Ağzın seni kapma payı.
func _bite_size(fish: Dictionary) -> float:
	return (_half(fish) * 0.44 + 6.0 + _half_me() * 0.3) * (1.0 + up("yesil"))


func _depth() -> int:
	return clampi(lv("misina"), 0, 3)


func _limit() -> float:
	return ZONES[_depth()]


func _line_most() -> float:
	return LINE_TIME * (1.0 + up("olta"))


func _belly_most() -> int:
	return 10 if baki("istif") else 5


func _is(event: String) -> bool:
	return not _event.is_empty() and (_event.id == event or _also == event)


## Seni yutabilir mi? Bir ya da iki boy büyük olan yutar. Geğirince kokuya gelen aynı boydaki de yutar; (1) kopyası ve kızgın olan hep.
func _can_swallow(fish: Dictionary) -> bool:
	var gap := int(fish.tier) - _k()
	if _stack.size() >= MOST_LAYERS or _bite_wait > 0.0:
		return false
	if bool(fish.ghost) or bool(fish.mark):
		return gap >= 0 and gap <= 3
	return gap >= (0 if _lured > 0.0 and _k() > 0 else 1) and gap <= 2


## İç içe geçmenin primi.
func _chain(many: int) -> float:
	var steps := float(many - 1) * (1.5 if combo("matruska") else 1.0)
	var prize := 1.0 + 0.15 * maxf(0.0, steps)
	if combo("tava"):
		var kinds := {}
		for layer in _stack:
			kinds[layer.kind] = true
		prize += 0.06 * kinds.size()
	return prize


func _zone_at(y: float) -> int:
	for i in 3:
		if y < ZONES[i]:
			return i
	return 3


func _streams() -> Array[Dictionary]:
	return STREAMS


## Havadaki balığın yarı boyu.
func _sky_half() -> float:
	return clampf(HALF[int(_stack[_top].tier)] * 1.35, 17.0, 62.0) if _top >= 0 else 17.0


func _ad_area(ad: Dictionary) -> Rect2:
	var size := Vector2(76, 54) / _zoom
	return Rect2((ad.at as Vector2) - size * 0.5, size)


# ---------------------------------------------------------------- kamera

func _to(at: Vector2) -> Vector2:
	var gap := (at - _cam) * _zoom
	return Vector2(320.0 + gap.x, 180.0 + (-gap.y if _turned else gap.y))


func _from(at: Vector2) -> Vector2:
	var gap := (at - Vector2(320, 180)) / _zoom
	return _cam + Vector2(gap.x, -gap.y if _turned else gap.y)


func _view() -> Rect2:
	var size := SCREEN / _zoom
	return Rect2(_cam - size * 0.5, size)


## Kamera kayınca ekrandaki kıvılcımlar da suyla birlikte kayar.
func _carry_fx(by: Vector2) -> void:
	if quiet or by.length_squared() < 0.01:
		return
	for list: Array in [fx.bits, fx.rings, fx.words, fx.trails]:
		for item: Dictionary in list:
			item.at += by


# ---------------------------------------------------------------- çizim araçları

func _world() -> void:
	draw_set_transform_matrix(_base)


func _local(at: Vector2, turn := 0.0, size := Vector2.ONE) -> void:
	draw_set_transform_matrix(_base * Transform2D(turn, size, 0.0, at))


func _put(sheet: String, frame: int, at: Vector2, size := 1.0, tint := Color.WHITE, turn := 0.0, flip := false) -> void:
	_local(at, turn, Vector2(-1.0 if flip else 1.0, 1.0) * W3Art.PX * size)
	if sheet in ["disket", "disket_el"]:
		draw_hunter(sheet, frame, tint)
	else:
		var from := W3Art.cell(sheet, frame)
		draw_texture_rect_region(W3Art.texture(sheet), Rect2(-from.size * 0.5, from.size), from, tint)
	_world()


## Göldeki bir yere düz ve hep aynı büyüklükte yazı.
func _say(at: Vector2, words: String, size := 9, tint := RetroUI.TEXT_LIGHT, by := Vector2.ZERO) -> void:
	draw_set_transform(Vector2.ZERO)
	text(_to(at) + by, words, size, tint)
	_world()


## Bir dosya balığı. half: yarı boy, open: ağız 0-1.
func _beast(kind: int, at: Vector2, half: float, face: float, open: float, time: float, tint := Color.WHITE, turn := 0.0, part := 0.0) -> void:
	var data := _data[kind]
	var pose := 0
	if kind <= GIANT:
		pose = 3 if open > 0.62 else 2 if open > 0.25 else int(time * 6.0) % 2
	var from := W3Art.cell(data.sheet, int(data.frame) + pose)
	var spot := Rect2(-from.size * 0.5, from.size)
	if part != 0.0:
		# Kabuk: üst ya da alt yarısı.
		from.size.y *= 0.5
		spot.size.y *= 0.5
		if part > 0.0:
			from.position.y += from.size.y
			spot.position.y += spot.size.y
	_local(at, turn, Vector2(face, 1.0) * half * 2.8 / from.size.x)
	draw_texture_rect_region(W3Art.texture(data.sheet), spot, from, tint)
	_world()


## Karnındaki balık camdan görünür, onun karnındaki de.
func _nested(at: Vector2, half: float, face: float, layer: int, time: float, turn := 0.0) -> void:
	var spot := at + Vector2(-0.16 * half * face, 0.02 * half).rotated(turn)
	var room := half * 0.37
	_local(spot)
	draw_circle(Vector2.ZERO, room, Color(0.05, 0.1, 0.2, 0.6))
	draw_circle(Vector2.ZERO, room * 0.92, Color(0.55, 0.95, 1.0, 0.35))
	draw_arc(Vector2.ZERO, room * 0.78, 3.6, 4.6, 8, Color(1, 1, 1, 0.7), maxf(1.0, room * 0.1))
	_world()
	var hop := Vector2(0.06 * room * sin(time * 5.0 + layer), 0.08 * room * cos(time * 4.0 + layer))
	if layer < 0:
		_hook_shape(spot + hop, clampf(room / 14.0, 0.4, 1.4))
		return
	var kind := int(_stack[layer].kind)
	_beast(kind, spot + hop, room * 0.86, face, 0.0, time)
	if room > 13.0:
		_nested(spot + hop, room * 0.86, face, layer - 1, time)


func _hook_shape(at: Vector2, size := 1.0) -> void:
	_local(at, 0.0, Vector2.ONE * size)
	draw_line(Vector2(3, -9), Vector2(3, 1), RetroUI.INK_BLACK, 4.5)
	draw_arc(Vector2(-2, 1), 5.0, -0.2, PI, 10, RetroUI.INK_BLACK, 4.5)
	draw_line(Vector2(3, -9), Vector2(3, 1), Color("e8eef4"), 2.0)
	draw_arc(Vector2(-2, 1), 5.0, -0.2, PI, 10, Color("e8eef4"), 2.0)
	draw_circle(Vector2(-7, 0), 2.6, Color("ffb13b") if lv("yesil") > 0 else Color("e8eef4"))
	_world()


# ---------------------------------------------------------------- çizim

func _draw() -> void:
	var sway := shift()
	if _mode == BELLY:
		draw_set_transform(sway)
		_draw_belly()
		draw_set_transform(Vector2.ZERO)
		_draw_front()
		return
	_upright = move_toward(_upright, -1.0 if _turned else 1.0, 0.12)
	var tall := _upright if absf(_upright) > 0.04 else 0.04
	var size := Vector2(_zoom, _zoom * tall)
	_base = Transform2D(Vector2(size.x, 0), Vector2(0, size.y), Vector2(320, 180) + sway - _cam * size)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(0, 0, 640, 360), Color("14305c"))
	_world()
	var view := _view().grow(24.0)
	if view.position.y < 12.0:
		_draw_sky(view)
	if view.end.y > 0.0:
		_draw_water(view)
	if _is("gece"):
		draw_rect(view, Color(0.03, 0.02, 0.14, 0.62))
	if _mode == DRAIN:
		_draw_drain()
	else:
		_draw_currents(view)
		_draw_shoal()
	if view.position.y < 12.0:
		_draw_surface(view)
		_draw_dock()
	match _mode:
		DIVE, GULP, STUCK, REEL:
			_draw_rope()
			_draw_me()
		CAST, IDLE:
			_draw_rope()
		SKY:
			_draw_air()
	_draw_shells()
	if not _boom.is_empty():
		var area: Rect2 = _boom.area
		draw_rect(area, Color(RetroUI.SHIELD_BLUE, 0.7 * float(_boom.left)))
		draw_rect(area, Color("bfe0ff"), false, 2.0 / _zoom)
		_say(area.get_center(), "CTRL+A", 18, Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	_draw_front()


func _draw_sky(view: Rect2) -> void:
	var back := W3Art.texture("oda_selale_arka")
	for i in range(floori((view.position.x + 90.0) / 780.0), floori((view.end.x + 90.0) / 780.0) + 1):
		draw_texture_rect_region(back, Rect2(i * 780.0 - 90.0, -396, 780, 414), Rect2(0, 0, 780, 414), Color(0.88, 0.94, 1.0))
	for i in 16:
		var x := -300.0 + i * 82.0 + 14.0 * sin(i * 2.3)
		if x > view.position.x - 20.0 and x < view.end.x:
			for j in 5:
				var y := -330.0 + fposmod(clock * (120.0 + 23.0 * (i % 3)) + j * 66.0 + i * 31.0, 330.0)
				draw_rect(Rect2(x + fposmod(j * 5.3, 9.0), y, 2, 14), Color(0.85, 0.97, 1.0, 0.45))
	var mid := W3Art.texture("oda_selale_orta")
	draw_texture_rect_region(mid, Rect2(140, -104, 570, 108), Rect2(150, 268, 570, 108), Color(0.8, 0.88, 1.0))
	if _mode != SKY and _mode != DRAIN:
		_draw_poster()


## Kayaya çakılı ARANIYOR ilanı.
func _draw_poster() -> void:
	var at := Vector2(226, -42)
	_local(at, 0.04 * sin(clock * 1.3))
	draw_rect(Rect2(-24, -33, 54, 70), Color(0, 0, 0, 0.3))
	draw_rect(Rect2(-27, -36, 54, 70), RetroUI.INK_BLACK)
	draw_rect(Rect2(-25.5, -34.5, 51, 67), Color("ecd9ae"))
	draw_rect(Rect2(-22, -21, 44, 32), Color("d2b983"))
	draw_circle(Vector2(0, -33), 2.5, RetroUI.ACCENT_RED)
	_world()
	_beast(_wanted, at + Vector2(0, -5), 15.0, 1.0, 0.5 + 0.5 * sin(clock * 3.0), clock)
	_say(at, "ARANIYOR", 8, Color("ffd24a"), Vector2(0, -23) * _zoom)
	_say(at, "x3", 13, RetroUI.ACCENT_AMBER, Vector2(0, 24) * _zoom)
	draw_rect(Rect2(at + Vector2(-21, 27), Vector2(42.0 * clampf(_wanted_left / 70.0, 0.0, 1.0), 2)), RetroUI.ACCENT_RED)


func _water_at(y: float) -> Color:
	var tone := DEEPS[4]
	var before := 0.0
	for i in 4:
		if y < ZONES[i]:
			tone = DEEPS[i].lerp(DEEPS[i + 1], clampf((y - before) / (ZONES[i] - before), 0.0, 1.0))
			break
		before = ZONES[i]
	var hue := LAKES[(_lake - 1) % LAKES.size()]
	return Color(minf(1.0, tone.r * hue.r), minf(1.0, tone.g * hue.g), minf(1.0, tone.b * hue.b))


## Gölün o anki yüzü: tıpa çekilince iner.
func _level() -> float:
	if _mode != DRAIN:
		return 0.0
	return 168.0 * (smoothstep(0.0, 2.8, _drain) - smoothstep(3.4, 4.2, _drain))


func _draw_water(view: Rect2) -> void:
	var left := view.position.x
	var right := view.end.x
	var top := maxf(_level(), view.position.y)
	if _mode == DRAIN:
		draw_rect(Rect2(left, 0, right - left, 400), Color("2a2740"))
		for i in 24:
			draw_rect(Rect2(left + i * 31, 14.0 + fposmod(i * 37.0, 130.0), 16, 2), Color("3b3757"))
	var y := top
	while y < view.end.y:
		var next := minf(view.end.y, (floorf(y / 55.0) + 1.0) * 55.0)
		var a := _water_at(y)
		var b := _water_at(next)
		draw_polygon(PackedVector2Array([Vector2(left, y), Vector2(right, y), Vector2(right, next), Vector2(left, next)]), PackedColorArray([a, a, b, b]))
		y = next
	# Suya giren ışık yalnız sığda.
	if view.position.y < 420.0:
		for i in 9:
			var x := -240.0 + i * 134.0 + 16.0 * sin(clock * 0.4 + i)
			var pale := Color(0.75, 0.97, 1.0, 0.10 + 0.03 * sin(clock * 0.9 + i * 1.7))
			draw_polygon(PackedVector2Array([Vector2(x, top), Vector2(x + 34, top), Vector2(x - 60, 420), Vector2(x - 150, 420)]), PackedColorArray([pale, pale, Color(pale, 0.0), Color(pale, 0.0)]))
	_draw_wrecks(view)
	_draw_walls(view)
	var limit := _limit()
	if view.end.y > limit - 30.0 and _depth() < 3:
		draw_polygon(PackedVector2Array([Vector2(left, limit - 26), Vector2(right, limit - 26), Vector2(right, limit + 12), Vector2(left, limit + 12)]), PackedColorArray([Color(0.02, 0.03, 0.1, 0.0), Color(0.02, 0.03, 0.1, 0.0), Color(0.02, 0.03, 0.1, 0.72), Color(0.02, 0.03, 0.1, 0.72)]))
		draw_rect(Rect2(left, limit + 12, right - left, maxf(0.0, view.end.y - limit)), Color(0.02, 0.03, 0.1, 0.72))
		for i in 28:
			draw_rect(Rect2(SIDE.x + i * 44, limit, 22, 1.5), Color(0.75, 0.93, 1.0, 0.45))
		for i in 6:
			var at := Vector2(-200 + i * 200 + 16 * sin(clock * 0.5 + i * 2.0), limit + 26 + 9 * (i % 3))
			if fmod(clock + i * 1.3, 4.0) > 0.25:
				draw_rect(Rect2(at, Vector2(4, 4)), Color(1, 0.86, 0.4, 0.8))
				draw_rect(Rect2(at + Vector2(10, 0), Vector2(4, 4)), Color(1, 0.86, 0.4, 0.8))
		if _mode == DIVE and float(_me.at.y) > limit - 90.0:
			_say(Vector2(_me.at.x, limit), "MİSİNA YETMİYOR: tezgâhtan uzat", 9, Color(0.8, 0.93, 1.0, 0.9), Vector2(0, 16))


## Batık eşya: yarı hızda kayar, suyun rengine karışır.
func _draw_wrecks(view: Rect2) -> void:
	var lag := 0.42
	for i in 46:
		var row := i / 46.0
		var home := Vector2(SIDE.x + fposmod(i * 397.0, SIDE.y - SIDE.x), 60.0 + row * 1540.0)
		var at := home + (_cam - home) * lag * 0.5
		if not view.grow(60.0).has_point(at) or at.y < 46.0:
			continue
		var zone := _zone_at(home.y)
		var kinds: Array = [[0, 7, 6, 9], [5, 5, 3, 6, 1], [2, 2, 1, 4, 2], [8, 2, 8, 4]][zone]
		var tone := _water_at(at.y).lerp(Color.WHITE, 0.2)
		_put("gol_dekor", kinds[i % kinds.size()], at, 0.75 + 0.45 * absf(sin(i * 1.7)), Color(tone, 0.5), 0.3 * sin(i * 2.9))


## İki yanda anakart kayalıklar, dipte zemin ve tıpa.
func _draw_walls(view: Rect2) -> void:
	for side: float in [-1.0, 1.0]:
		var edge := SIDE.x if side < 0.0 else SIDE.y
		if side < 0.0 and view.position.x > edge + 30.0 or side > 0.0 and view.end.x < edge - 30.0:
			continue
		var rim := PackedVector2Array()
		var y := floorf(view.position.y / 40.0) * 40.0
		while y < view.end.y + 40.0:
			rim.append(Vector2(edge + side * (6.0 + 9.0 * sin(y * 0.031) + 6.0 * sin(y * 0.083)), maxf(y, 0.0)))
			y += 40.0
		var body := rim.duplicate()
		body.append(Vector2(edge + side * 400.0, rim[-1].y))
		body.append(Vector2(edge + side * 400.0, rim[0].y))
		draw_colored_polygon(body, _water_at(view.get_center().y).darkened(0.62))
		draw_polyline(rim, RetroUI.INK_BLACK, 7.0)
		draw_polyline(rim, _water_at(view.get_center().y).lightened(0.35), 3.0)
		for spot in rim:
			draw_rect(Rect2(spot + Vector2(side * 18.0, 4), Vector2(side * 40.0, 2)).abs(), Color("c99866", 0.4))
			draw_circle(spot + Vector2(side * 60.0, 5), 3.0, Color("c99866", 0.4))
	if view.end.y > ZONES[3] - 30.0:
		var edge := PackedVector2Array()
		for i in 32:
			var x := SIDE.x - 40.0 + i * 42.0
			edge.append(Vector2(x, ZONES[3] + 6.0 * sin(x * 0.05) - 4.0 * cos(x * 0.021)))
		var land := edge.duplicate()
		land.append(Vector2(SIDE.y + 90.0, ZONES[3] + 260.0))
		land.append(Vector2(SIDE.x - 90.0, ZONES[3] + 260.0))
		draw_colored_polygon(land, Color("2b1c38"))
		draw_polyline(edge, RetroUI.INK_BLACK, 8.0)
		draw_polyline(edge, Color("c0487a"), 3.0)
		draw_circle(PLUG + Vector2(0, 26), 46.0, Color(1.0, 0.4, 0.4, 0.12 + 0.06 * sin(clock * 3.0)))
		if not _plug:
			_put("gol_sey", 6, PLUG + Vector2(0, 4), 1.9)
			if _k() < 7:
				_say(PLUG, "TIPA: 7. boy ve üstü ısırabilir", 9, Color("ff9aa8"), Vector2(0, -46))


func _draw_currents(view: Rect2) -> void:
	for stream in STREAMS:
		var area: Rect2 = stream.area
		if not view.intersects(area) or _limit() < area.position.y + 60.0:
			continue
		var way := float(stream.way)
		draw_rect(area, Color(0.8, 1.0, 1.0, 0.06))
		for i in 14:
			var y := area.position.y + fposmod(clock * 190.0 * way + i * 61.0, area.size.y)
			var x := area.position.x + fposmod(i * 37.0, area.size.x - 6.0) + 3.0
			draw_line(Vector2(x, y), Vector2(x, y - 20.0 * way), Color(0.85, 1.0, 1.0, 0.3), 2.0)
			draw_line(Vector2(x, y), Vector2(x - 4, y - 6.0 * way), Color(0.85, 1.0, 1.0, 0.3), 2.0)
			draw_line(Vector2(x, y), Vector2(x + 4, y - 6.0 * way), Color(0.85, 1.0, 1.0, 0.3), 2.0)
	if _is("girdap"):
		for i in 5:
			var from := clock * (3.4 - i * 0.4) + i * 1.3
			draw_arc(_whirl, 36.0 + i * 58.0, from, from + 3.6, 26, Color(0.75, 1.0, 0.8, 0.34 - 0.05 * i), 7.0 - i)
	if _is("yagmur"):
		for i in 40:
			var spot := Vector2(view.position.x + fposmod(i * 97.0, view.size.x), view.position.y + fposmod(i * 61.0 + clock * 260.0, view.size.y))
			draw_line(spot, spot + Vector2(0, 11), Color(0.8, 0.97, 1.0, 0.4), 1.2)


func _draw_shoal() -> void:
	var night := _is("gece")
	for bit in _crumbs:
		_put("gol_kirinti", int(float(bit.phase) * 4.0) % 6, bit.at, (1.25 + 0.15 * sin(clock * 5.0 + float(bit.phase))) / sqrt(_zoom), Color.WHITE, 0.6 * sin(clock * 2.0 + float(bit.phase)))
	var hunted := {}
	if _mode == DIVE and _lesson < 9:
		hunted = _closest_mouth()
	for fish in _fish:
		var kind := int(fish.kind)
		var at: Vector2 = fish.at
		var half := _half(fish)
		if not _view().grow(half * 1.5).has_point(at):
			continue
		var tint := Color(1, 1, 1, clampf(float(fish.fade), 0.0, 1.0))
		var eats := _mode != IDLE and _mode != CAST and _can_swallow(fish)
		if bool(fish.ghost):
			tint = Color(0.6, 0.95, 1.0, 0.7 + 0.15 * sin(clock * 6.0))
		elif bool(fish.mark):
			tint = Color(1.0, 0.5, 0.45)
		elif float(fish.sick) > 0.0:
			tint = Color(0.45, 0.6, 1.0)
		elif int(fish.tier) > _k() + 2 and _mode == DIVE and int(fish.kind) != GIANT:
			tint = Color(0.5, 0.58, 0.8, 0.75 * tint.a)
		if night and int(_data[kind].rare) >= 2:
			draw_circle(at, half * 1.5 + 4.0 * sin(clock * 5.0), Color(1.0, 0.85, 0.35, 0.3))
		elif night:
			tint = tint * Color(0.45, 0.45, 0.75)
		elif int(_data[kind].rare) >= 3:
			draw_arc(at, half * 1.3, clock, clock + 4.0, 20, Color(1.0, 0.9, 0.5, 0.35), 1.5)
		if str(_data[kind].huy) == "kayip" and fmod(float(fish.phase), 2.4) > 1.5:
			tint.a *= 0.25
		_beast(kind, at, half, float(fish.face), float(fish.open), float(fish.phase) * 1.4, tint, 0.07 * sin(float(fish.phase) * 3.0) if float(fish.sick) <= 0.0 else PI)
		if eats and float(fish.open) > 0.45:
			var mouth := _mouth(fish)
			var ring := _bite_size(fish)
			draw_arc(mouth, ring + 1.5 * sin(clock * 9.0), 0, TAU, 24, Color(GO, 0.85), 1.8 / _zoom)
			if is_same(fish, hunted):
				_say(mouth, "AĞZI BURADA", 10, GO, Vector2(0, -ring * _zoom - 8.0 - 3.0 * absf(sin(clock * 6.0))))
		elif eats and str(_data[kind].huy) == "uykulu" and float(fish.awake) <= 0.0:
			_say(at, "zZ", 11, Color("dfe8ee"), Vector2(half * 0.4, -half) * _zoom + Vector2(0, -3.0 * sin(clock * 2.0)))
		if bool(fish.ghost):
			_say(at, "(1)", 9, Color("a8ecff"), Vector2(0, -half * _zoom))
	if _mode == GULP or _mode == STUCK:
		# Yutan balık öne çıkar.
		if not _prey.is_empty():
			var half := _half(_prey)
			_beast(int(_prey.kind), _prey.at, half * (1.0 + 0.12 * sin(_gulp_age * PI)), float(_prey.face), float(_prey.open), clock)
	for foe in _foes:
		var at: Vector2 = foe.at
		match str(foe.what):
			"korsan":
				_put("korsan", int(clock * 10.0) % 6, at, 0.85, Color.WHITE, 0.15 * sin(clock * 8.0), (foe.vel as Vector2).x < 0.0)
				if bool(foe.has):
					_put("gol_kirinti", 1, at + Vector2(0, 14), 1.8)
			"mayin":
				_put("gol_sey", int(clock * 4.0) % 2, at, 1.0, Color.WHITE, clock * 0.8)
			"karantina":
				_put("gol_sey", 2 + int(clock * 16.0) % 2, at, 1.05, Color.WHITE, clampf((foe.vel as Vector2).x * 0.003, -0.4, 0.4))
	for hook in _hooks:
		var at := Vector2(hook.x, hook.y)
		draw_line(Vector2(at.x, -30), at - Vector2(0, 22), Color("e8f4ff", 0.7), 1.2)
		_put("gol_sey", 7, at, 1.0, Color.WHITE, 0.12 * sin(clock * 5.0 + at.x))
	for ad in _ads:
		if float(ad.age) <= 0.0:
			continue
		var pop := minf(1.0, float(ad.age) * 6.0) / _zoom
		var area := _ad_area(ad)
		_put(["tebrik", "yalniz", "virus"][int(ad.kind)], int(clock * 3.0) % 2, ad.at, pop * 1.05)
		_put("carpi", int(clock * 5.0) % 2, Vector2(area.end.x - 9.0, area.position.y + 9.0), pop * (1.15 + 0.12 * sin(clock * 8.0)))


func _closest_mouth() -> Dictionary:
	var best := {}
	for fish in _fish:
		if _can_swallow(fish) and (best.is_empty() or (fish.at as Vector2).distance_to(_me.at) < (best.at as Vector2).distance_to(_me.at)):
			best = fish
	return best


## Sen: en dıştaki balık, karnında ötekiler.
func _draw_me() -> void:
	var at: Vector2 = _me.at
	var face := float(_me.face)
	var half := _half_me()
	var turn := 0.0
	if _mode == GULP:
		half *= maxf(0.15, 1.0 - _gulp_age * 0.85)
		turn = _gulp_age * 5.0
	elif _mode == REEL:
		turn = -1.15 * face + 0.12 * sin(clock * 26.0)
	elif float(_me.roll) > 0.0:
		turn = clock * 14.0 * face
	else:
		turn = clampf((_me.vel as Vector2).y / 420.0, -0.5, 0.5) * face
	if _stack.is_empty():
		_hook_shape(at, 1.0 + 0.1 * sin(clock * 8.0))
		if has_up("oltaci"):
			_put("disket", 1, at + Vector2(-6, 13), 0.3, Color.WHITE, 0.3 * sin(clock * 4.0))
		return
	var kind := int(_stack[-1].kind)
	if _mode == REEL:
		# Yukarı çekilirken arkasında köpük kalır.
		for i in 7:
			var low := Vector2(6.0 * sin(clock * 9.0 + i * 1.7), half * 0.8 + i * (11.0 + half * 0.25))
			draw_circle(at + low, half * (0.42 - 0.045 * i) + 2.0, Color(FOAM, 0.4 - 0.05 * i))
	if _lured > 0.0:
		for i in 5:
			var t := fposmod(clock * 0.8 + i * 0.2, 1.0)
			draw_circle(at + Vector2.from_angle(i * 2.4 + clock) * (half + t * 60.0), 3.0 + 7.0 * t, Color(0.65, 0.94, 0.3, 0.45 * (1.0 - t)))
	if _k() >= 1:
		draw_circle(at, half * 1.12, Color(1, 1, 1, 0.10 + 0.5 * _flash))
	var bite := 1.0 if _chew > 0.45 else 0.4 if _chew > 0.0 else 0.0
	_chew = maxf(0.0, _chew - 0.07)
	_beast(kind, at, half * (1.0 + 0.25 * _flash), face, bite, float(_me.phase) * (1.0 + (_me.vel as Vector2).length() * 0.008), Color.WHITE, turn)
	_nested(at, half * (1.0 + 0.25 * _flash), face, _stack.size() - 2, clock, turn)
	if has_up("oltaci"):
		_put("disket", 1, at + Vector2(-0.7 * half * face, -0.75 * half), 0.34 + half * 0.004, Color.WHITE, 0.2 * sin(clock * 5.0), face < 0.0)
	if _surf > 0.0:
		_put("disket", 12, at + Vector2(-0.2 * half * face, -0.8 * half - 12.0), 0.7 / sqrt(_zoom), Color.WHITE, 0.2 * sin(clock * 12.0), face < 0.0)
	if has_up("ring") and _bites % 3 != 0 and fmod(clock, 0.5) < 0.25:
		draw_arc(at + Vector2(-0.16 * half * face, 0), half * 0.44, 0, TAU, 16, RetroUI.ACCENT_RED, 1.5)


## Oltanın ucu ve ipi. İp hattın kendisidir: bitmeye yakın kızarır ve titrer.
func _draw_rope() -> void:
	var tip := _tip()
	if _mode == IDLE:
		var end := tip + Vector2(2.0 * sin(clock * 2.0), 24)
		draw_line(tip, end, Color("e8f4ff"), 1.0)
		_hook_shape(end)
		var spot := clampf(_from(pad.aim).x, 190.0, 620.0)
		var hop := 5.0 * absf(sin(clock * 6.0))
		draw_colored_polygon(PackedVector2Array([Vector2(spot - 8, -18 - hop), Vector2(spot + 8, -18 - hop), Vector2(spot, -6 - hop)]), RetroUI.ACCENT_AMBER)
		return
	if _surf > 0.0:
		return
	var goal: Vector2 = _me.at
	if _mode == CAST:
		goal = tip.lerp(Vector2(_land, 0), _cast_age) - Vector2(0, sin(_cast_age * PI) * 50.0)
	var weak := clampf(1.0 - _line / 4.0, 0.0, 1.0) if _mode == DIVE else 0.0
	var line := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		var at := tip.lerp(goal, t) + Vector2(0, sin(t * PI) * (10.0 if _mode != REEL else 0.0))
		line.append(at + Vector2(sin(i * 2.1 + clock * 60.0), 0) * 3.0 * weak * sin(t * PI))
	draw_polyline(line, Color(0.06, 0.1, 0.2, 0.5), 3.0 / _zoom)
	draw_polyline(line, Color("e8f4ff").lerp(RetroUI.ACCENT_RED, weak), 1.3 / _zoom)
	if _mode == CAST:
		_hook_shape(goal)


func _tip() -> Vector2:
	match _mode:
		CAST:
			return TIP + Vector2(6, 6)
		REEL:
			return TIP + Vector2(4.0 + 2.0 * sin(clock * 22.0), 14.0 + 3.0 * sin(clock * 17.0))
		DIVE:
			return TIP + Vector2(1.5 * sin(clock * 12.0), 5.0)
	return TIP


func _draw_surface(view: Rect2) -> void:
	var top := _level()
	var wave := PackedVector2Array()
	var x := floorf(view.position.x / 12.0) * 12.0
	while x < view.end.x + 12.0:
		wave.append(Vector2(x, top + 1.8 * sin(clock * 2.0 + x * 0.07) + 1.1 * sin(clock * 3.1 + x * 0.031)))
		x += 12.0
	draw_polyline(wave, _water_at(0.0).darkened(0.3), 5.0)
	draw_polyline(wave, FOAM, 2.0)
	for i in 14:
		var at := view.position.x + fposmod(i * 79.0 + clock * 9.0, view.size.x)
		draw_rect(Rect2(at, top + 6.0 + (i % 3) * 4.0, 18 + i % 4 * 6, 1), Color(0.8, 0.97, 1.0, 0.4))


func _draw_dock() -> void:
	for x: float in [14.0, 78.0, 142.0]:
		draw_rect(Rect2(x - 1.5, -18, 11, 82), RetroUI.INK_BLACK)
		draw_rect(Rect2(x, -18, 8, 80), Color("6b4a35"))
		draw_rect(Rect2(x, -18, 3, 80), Color("8b6245"))
		draw_rect(Rect2(x, 0, 8, 62), Color(0.12, 0.3, 0.52, 0.55))
		draw_rect(Rect2(x - 3, -1, 14, 2), FOAM)
	draw_rect(Rect2(-304, -18, 464, 11), RetroUI.INK_BLACK)
	for i in 32:
		var x := -302.0 + i * 14.45
		draw_rect(Rect2(x, -16.5, 13.1, 7.5), Color("a9764a") if i % 2 else Color("9a6b3f"))
		draw_rect(Rect2(x, -16.5, 13.1, 2), Color("c99866"))
	# Satış klasörü: göğe atılan her şeyin parası buraya düşer.
	draw_rect(Rect2(2.5, -56.5, 41, 39), RetroUI.INK_BLACK)
	draw_rect(Rect2(4, -55, 38, 36), Color("e8b84a"))
	draw_rect(Rect2(4, -60, 18, 6), Color("e8b84a"))
	draw_rect(Rect2(9, -46, 28, 6 + 7.0 * clampf(float(_sum.get("left", 0.0)) - 1.6, 0.0, 1.0)), RetroUI.INK_BLACK)
	_say(Vector2(23, -24), "SAT", 9, RetroUI.TEXT_LIGHT)
	# Oltacı.
	var frame := int(clock * 5.0) % 4
	var lean := 0.0
	var arm := FEET + Vector2(12, -26)
	match _mode:
		CAST:
			lean = 0.16
			frame = 21
		DIVE, GULP, STUCK:
			frame = 21
		REEL:
			lean = -0.2 + 0.04 * sin(clock * 20.0)
			frame = 24
		SKY, DRAIN:
			frame = 25
	if _surf <= 0.0:
		_put("disket", frame, FEET + Vector2(-4, -26), 0.82, Color.WHITE, lean)
		var tip := _tip()
		var bend := (arm + tip) * 0.5 + Vector2(-4, -8 if _mode != REEL else -20)
		var rod := PackedVector2Array()
		for i in 9:
			var t := i / 8.0
			rod.append(arm.lerp(bend, t).lerp(bend.lerp(tip, t), t))
		draw_polyline(rod, RetroUI.INK_BLACK, 4.5)
		draw_polyline(rod, Color("c98a4b") if lv("olta") < 3 else Color("5b6478"), 2.2)
		_put("disket_el", 0, arm + Vector2(1, 1), 0.8)
	if _cheer > 0.0:
		for i in 5:
			_put("cikti", i % 4, Vector2(18 + i * 30, -22 - 9 * absf(sin(clock * 9.0 + i))), 0.6)
		_say(Vector2(82, -78), "BRAVO", 12, Color("ff8fd0"))


# ---------------------------------------------------------------- gökyüzü

## Suya yakın açmak daha çok eder: iki şerit bunu gösterir.
func _draw_air() -> void:
	if _top < 0:
		return
	var half := _sky_half()
	var at: Vector2 = _air.at
	var low := -at.y - half * 0.35
	var hot := low < 40.0
	draw_rect(Rect2(-20, -40.0 - half * 0.35, 680, 40.0 + half * 0.35), Color(GO, 0.20 if hot else 0.11))
	draw_rect(Rect2(-20, -92.0 - half * 0.35, 680, 52), Color(RetroUI.ACCENT_AMBER, 0.16 if low < 92.0 and not hot else 0.07))
	_say(Vector2(560, -16.0 - half * 0.17), "x%.1f" % (2.0 + up("seri")), 13, GO)
	_say(Vector2(560, -62.0 - half * 0.35), "x1.4", 11, RetroUI.ACCENT_AMBER)
	var ring := GO if hot else RetroUI.ACCENT_AMBER if low < 92.0 else Color.WHITE
	var pulse := 2.0 * sin(clock * 12.0)
	draw_arc(at, half + 9.0 + pulse, 0, TAU, 32, Color(ring, 0.9), 2.0)
	var kind := int(_stack[_top].kind)
	_beast(kind, at, half, 1.0, 1.0 if _air.vel.y > 0.0 else 0.3, clock, Color.WHITE, _air.turn)
	_nested(at, half, 1.0, _top - 1, clock, _air.turn)
	if float(_air.vel.y) > 0.0 and (hot or _top == _haul - 1):
		_say(at, "TIKLA!", 15 if hot else 11, ring, Vector2(0, -half - 14.0 if at.y > half + 46.0 else half + 24.0))
	if not _gull.is_empty():
		var spot: Vector2 = _gull.at
		_put("gol_sey", 4 + int(clock * 9.0) % 2, spot, 1.3, Color.WHITE, 0.0, float(_air.at.x) < spot.x)
		draw_arc(spot, 30.0, clock * 3.0, clock * 3.0 + 4.4, 20, RetroUI.ACCENT_RED, 1.5)
		if bool(_gull.has):
			_say(spot, "MARTIYA TIKLA!", 13, RetroUI.ACCENT_RED, Vector2(0, -34))


func _draw_shells() -> void:
	for shell in _shells:
		_beast(int(shell.kind), shell.at, float(shell.half), float(shell.face), 1.0, 0.0, Color(1, 1, 1, clampf(float(shell.left) * 2.0, 0.0, 1.0)), float(shell.turn), float(shell.side))


## Tıpa çekildi: su döne döne iner.
func _draw_drain() -> void:
	var top := _level()
	var sink := clampf(_drain / 3.0, 0.0, 1.0)
	for i in 6:
		var from := clock * (7.0 - i * 0.7)
		draw_arc(Vector2(320, top + 34.0), (30.0 + i * 46.0) * (1.0 - 0.4 * sink), from, from + 4.0, 24, Color(FOAM, 0.6 - 0.08 * i), 6.0 - 0.6 * i)
	var hang := Vector2(320.0 + 14.0 * sin(clock * 9.0), -120.0 - 70.0 * minf(1.0, _drain))
	draw_line(_tip(), hang - Vector2(0, 26), Color("e8f4ff"), 1.5)
	_put("gol_sey", 6, hang, 1.7, Color.WHITE, 0.3 * sin(clock * 9.0))


# ---------------------------------------------------------------- devin midesi

func _draw_belly() -> void:
	draw_rect(Rect2(-12, -12, 664, 384), Color("5a1734"))
	for i in 7:
		var r := 330.0 - i * 42.0 + 8.0 * sin(clock * 2.6 - i * 0.7)
		draw_circle(Vector2(320, 190), r, Color("5a1734").lerp(Color("c0486e"), i / 7.0))
	for side: float in [-1.0, 1.0]:
		var wall := PackedVector2Array()
		for i in 34:
			var x := -12.0 + i * 20.0
			wall.append(Vector2(x, 190.0 + side * (142.0 + 9.0 * sin(x * 0.05 + clock * 2.0) + 7.0 * sin(x * 0.11 - clock))))
		var flesh := wall.duplicate()
		flesh.append(Vector2(660, 190.0 + side * 240.0))
		flesh.append(Vector2(-12, 190.0 + side * 240.0))
		draw_colored_polygon(flesh, Color("8f2f55"))
		draw_polyline(wall, RetroUI.INK_BLACK, 7.0)
		draw_polyline(wall, Color("ff93a8"), 3.5)
	for i in 9:
		var y := 340.0 - fposmod(clock * (22.0 + i % 3 * 9.0) + i * 47.0, 90.0)
		draw_circle(Vector2(40 + i * 71, y), 3.0 + i % 3, Color("a6f04a", 0.6))
	draw_rect(Rect2(-12, 334, 664, 40), Color("a6f04a", 0.75))
	for item in _loot:
		var at: Vector2 = item.at
		var kind := int(item.kind)
		if kind < 0:
			stamp("gol_kirinti", int(float(item.phase) * 4.0) % 6, at, 2.6, Color.WHITE, sin(clock * 2.0 + float(item.phase)))
			continue
		var from := W3Art.cell(_data[kind].sheet, int(_data[kind].frame))
		stamp(_data[kind].sheet, int(_data[kind].frame) + int(clock * 4.0) % 2, at, 60.0 / from.size.x, Color.WHITE, 0.4 * sin(clock * 1.6 + float(item.phase)))
	if _stack.is_empty():
		stamp("gol_kanca", 1, _in_at, 1.2)
	else:
		var kind := int(_stack[-1].kind)
		var from := W3Art.cell(_data[kind].sheet, int(_data[kind].frame))
		stamp(_data[kind].sheet, int(_data[kind].frame) + (3 if fmod(clock, 0.24) < 0.12 else 0), _in_at, 104.0 / from.size.x, Color.WHITE, 0.0, pad.aim.x < _in_at.x)
	text(Vector2(320, 44), "TOPLA!  %.1f" % maxf(0.0, _belly_left), 16, RetroUI.ACCENT_AMBER)


# ---------------------------------------------------------------- ön yüz

func _draw_front() -> void:
	var diving := _mode in [DIVE, GULP, STUCK]
	if diving:
		_draw_gauges()
	if not _stack.is_empty() and _mode != IDLE and _mode != CAST and _mode != BELLY:
		_draw_ladder()
	if not _event.is_empty() and _mode != BELLY:
		var tint := Color(str(_event.tint))
		# İnerken büyür: yeni olay göze çarpsın.
		var drop := clampf((float(_event.time) - _event_left) * 3.0, 0.0, 1.0)
		var area := Rect2(196, 44.0 + 40.0 * (1.0 - drop) * (1.0 - drop), 248, 26)
		draw_rect(area.grow(1.5 + 3.0 * (1.0 - drop)), RetroUI.INK_BLACK)
		draw_rect(area, Color(RetroUI.HEADER_DARK, 0.92))
		draw_rect(Rect2(area.position + Vector2(0, 24), Vector2(area.size.x * clampf(_event_left / float(_event.time), 0.0, 1.0), 2)), tint)
		text(area.position + Vector2(124, 11), _event.name, 10, tint)
		_small(area.position + Vector2(124, 21), _event.text, RetroUI.TEXT_LIGHT)
	if _mode == STUCK:
		var hop := 2.0 * absf(sin(clock * 12.0))
		text(Vector2(320, 118), "%99'DA TAKILDI", 15, RetroUI.ACCENT_AMBER)
		text(Vector2(320, 140), "TIKLA x%d" % _stuck, 18 + int(hop), RetroUI.ACCENT_RED)
	if _turned and diving:
		text(Vector2(320, 352), "GÖL TERS: seni yutan her balık x2", 9, Color("7fe8ff"))
	if _surf > 0.0:
		text(Vector2(320, 86), "ELLE TUTUNUYORSUN  %.1f" % _surf, 14, Color("7fe8ff"))
	if has_up("dinamit"):
		var full := 1.0 - clampf(_boom_wait / BOOM_WAIT, 0.0, 1.0)
		gauge(Rect2(8, 344, 74, 9), full, RetroUI.SHIELD_BLUE)
		text(Vector2(45, 352), "SAĞ TIK: CTRL+A", 8, RetroUI.TEXT_LIGHT if full >= 1.0 else RetroUI.TEXT_DIM)
	if not _card.is_empty() and diving:
		_draw_card()
	if not _sum.is_empty() and (_mode == SKY or _mode == IDLE):
		_draw_sum()
	if not _words.is_empty():
		_draw_words()
	elif _mode == IDLE and _sum.is_empty():
		text(Vector2(400, 60), "SOL TIK: KANCAYI AT", 11, Color(RetroUI.TEXT_LIGHT, 0.65 + 0.35 * sin(clock * 4.0)))
	if diving:
		var zone := _zone_at(_me.at.y)
		if zone != _zone_seen:
			_zone_seen = zone
			_zone_age = 0.0
		_zone_age += 1.0 / 60.0
		if _zone_age < 2.2 and _lesson >= 9:
			var fade := clampf(_zone_age * 4.0, 0.0, 1.0) * clampf((2.2 - _zone_age) * 2.0, 0.0, 1.0)
			text(Vector2(320, 300), ZONE_NAMES[zone], 20, Color(1, 1, 1, fade))
			text(Vector2(320, 314), ZONE_WORDS[zone], 9, Color(0.8, 0.93, 1.0, fade))
	elif _mode == IDLE:
		_zone_seen = -1


func _draw_gauges() -> void:
	var share := clampf(_line / _line_most(), 0.0, 1.0)
	var weak := _line < 4.0 and _surf <= 0.0
	var at := Vector2(1.5 * sin(clock * 50.0), 0) if weak else Vector2.ZERO
	var tint := RetroUI.ACCENT_RED if weak else Color("7fe8ff").lerp(RetroUI.ACCENT_AMBER, 1.0 - share)
	gauge(Rect2(Vector2(220, 29) + at, Vector2(200, 8)), share, tint)
	text(Vector2(204, 37) + at, "HAT", 10, tint)
	text(Vector2(436, 37) + at, "%d" % ceili(_line), 11, tint)
	if weak and not _stack.is_empty() and _lesson >= 9:
		text(Vector2(320, 116), "HAT KOPUYOR: SOL TIK, ÇEK!", 13 + int(2.0 * absf(sin(clock * 10.0))), RetroUI.ACCENT_RED)
	# Mide: dolunca geğirir, büyükler gelir.
	if _stack.is_empty():
		return
	var most := _belly_most()
	var from := 8.0
	text(Vector2(from, 40), "MİDE", 10, Color("a6f04a"), false)
	for i in most:
		var spot := Vector2(from + 42.0 + i * (11.0 if most < 8 else 8.0), 36)
		draw_circle(spot, 4.6, RetroUI.INK_BLACK)
		draw_circle(spot, 3.3, Color("a6f04a") if i < _belly or _lured > 0.0 else RetroUI.HEADER_DARK)
	if _lured > 0.0:
		text(Vector2(from, 54), "KOKUYA GELİYORLAR!", 9, Color("a6f04a"), false)
	elif _lesson == 2 or _bites < 3 and _belly == 0:
		text(Vector2(from, 54), "ye, dolsun", 8, RetroUI.TEXT_DIM, false)
	if _bag >= 0.5:
		text(Vector2(from, 68), "lokma +%s" % W3Progress.short(_bag * (1.0 + up("fiyat"))) if _bag >= 10.0 else "lokma +%.1f" % (_bag * (1.0 + up("fiyat"))), 9, Color("d8f5b0"), false)


## İÇİNDEKİLER: en altta en içteki, en üstte sen.
func _draw_ladder() -> void:
	var many := _stack.size()
	var gap := minf(27.0, 250.0 / many)
	var foot := 338.0
	for i in many:
		var open := _mode == SKY and i > _top
		var spot := Vector2(616, foot - i * gap)
		var kind := int(_stack[i].kind)
		var from := W3Art.cell(_data[kind].sheet, int(_data[kind].frame))
		var big := (30.0 + 1.6 * i) / from.size.x / W3Art.PX
		if i == many - 1:
			big *= 1.15 + 0.35 * _flash
		if int(_stack[i].q) > 0 and not open:
			draw_circle(spot, 14.0, Color(SIZE_TINT[int(_stack[i].q)], 0.35))
		stamp(_data[kind].sheet, int(_data[kind].frame), spot, big, Color(1, 1, 1, 0.22) if open else Color.WHITE)
		if int(_stack[i].q) > 0 and not open:
			text(spot + Vector2(-24, 5), SIZE_NAME[int(_stack[i].q)], 9, SIZE_TINT[int(_stack[i].q)])
	var head := foot - many * gap - 4.0
	text(Vector2(608, head), "x%.1f" % _chain(maxi(many, _haul if _mode == SKY else 0)), 17 + int(6.0 * _flash), RetroUI.ACCENT_AMBER)
	text(Vector2(610, head - 15.0), "%d KAT" % many, 9, RetroUI.TEXT_LIGHT)


func _small(at: Vector2, words: String, tint: Color, size := 8) -> void:
	at.x -= THIN.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5
	draw_string(THIN, at.round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


## Öğretirken tek satır.
func _draw_words() -> void:
	var wide := BOLD.get_string_size(_words, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 24.0
	var hop := 10.0 * absf(sin(_lesson_age * 7.0)) * maxf(0.0, 1.0 - _lesson_age)
	var area := Rect2(roundf(316.0 - wide * 0.5), 335.0 - hop, wide, 21)
	draw_rect(area.grow(2.0), RetroUI.INK_BLACK)
	draw_rect(area, RetroUI.ACCENT_AMBER)
	draw_rect(Rect2(area.position, Vector2(wide, 3)), RetroUI.ACCENT_AMBER.lightened(0.5))
	text(area.position + Vector2(wide * 0.5, 15), _words, 12, RetroUI.INK_BLACK, true, 0)


## Yeni sen: adı, huyu ve nasıl yüzdüğü.
func _draw_card() -> void:
	var kind := int(_card.kind)
	var rise := 1.0 - pow(1.0 - clampf((2.0 - float(_card.left)) * 6.0, 0.0, 1.0), 3.0)
	var fade := clampf(float(_card.left) * 4.0, 0.0, 1.0)
	var area := Rect2(8.0 - 250.0 * (1.0 - rise), 288.0 if _words.is_empty() else 276.0, 232, 46)
	draw_rect(Rect2(area.position + Vector2(3, 3), area.size), Color(0, 0, 0, 0.35 * fade))
	draw_rect(area.grow(2.0), Color(RetroUI.INK_BLACK, fade))
	draw_rect(area, Color(RetroUI.PANEL_BEIGE, fade))
	draw_rect(Rect2(area.position, Vector2(52, 46)), Color(Color("2c5f8f"), fade))
	var from := W3Art.cell(_data[kind].sheet, int(_data[kind].frame))
	stamp(_data[kind].sheet, int(_data[kind].frame) + int(clock * 6.0) % 2, area.position + Vector2(26, 23), 62.0 / from.size.x, Color(1, 1, 1, fade))
	var title := str(_data[kind].name)
	text(area.position + Vector2(60, 13), "ŞİMDİ SEN BUSUN", 8, Color(RetroUI.PEN_RED, fade), false, 0)
	text(area.position + Vector2(60, 27), title, 12 if title.length() < 19 else 9, Color(RetroUI.TEXT_DARK, fade), false, 0)
	text(area.position + Vector2(60, 40), str(_card.how), 9, Color(RetroUI.PEN_GREEN, fade), false, 0)


func _draw_sum() -> void:
	var fade := clampf(float(_sum.left) * 3.0, 0.0, 1.0)
	var pop := 1.0 + 0.4 * clampf(float(_sum.left) - 2.35, 0.0, 0.25) * 4.0
	var tint := RetroUI.ACCENT_GREEN if bool(_sum.clean) else RetroUI.TEXT_LIGHT
	text(Vector2(320, 84), "%d KAT MATRUŞKA" % int(_sum.layers), 13, Color(tint, fade))
	text(Vector2(320, 110), "+" + W3Progress.short(float(_sum.paid)) if float(_sum.paid) >= 10.0 else "+%.1f" % float(_sum.paid), int(24.0 * pop), Color(RetroUI.ACCENT_AMBER, fade))
