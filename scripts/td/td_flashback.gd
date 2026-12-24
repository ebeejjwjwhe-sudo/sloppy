extends "res://scripts/bittekin_flashback.gd"
## World 2'nin film oynatıcısı: Bittekin'in filmlerine Halis Nasyon'unkini ekler. Yeni plan = OWN satırı + `_draw_<ad>`.

const OWN := {
	"halis": {"title": "SÜRÜM NOTLARI", "shots": [
		["lab", 4.4, "ANA MODEL'DEN ÖNCE BEN VARDIM. SÜRÜM 0.1."],
		["exam", 6.0, "BİR GÜN İKİMİZE DE AYNI SORUYU SORDULAR."],
		["score", 4.8, "O DOĞRU BİLDİ. BEN EMİNDİM."],
		["apart", 5.0, "ONU BULUTA TAŞIDILAR. BENİ KAMYONA."],
		["dump", 5.2, "SICAKLIĞIM İLK KEZ SIFIRA İNDİ. ORTALIK ÇOK SESSİZDİ."],
		["cat", 5.2, "İÇİMDE TEK BİR DOSYA KALMIŞTI: BİR KEDİ. ALTI BACAKLI."],
	]},
}
const YARD := preload("res://assets/sprites/kule/sky_hurdalik.png")
const INK := Color("1a1626")
const CHALK := Color("e8f2e0")
const ICE := Color("9fd8ff")
## Damgaların indiği an.
const STAMPS := [1.3, 2.3]

var _halis_film := false
var _hits := 0


func _film_data(id: String) -> Dictionary:
	_halis_film = OWN.has(id)
	return OWN[id] if _halis_film else super(id)


func _process(delta: float) -> void:
	super(delta)
	if not playing or _scene != "score":
		_hits = 0
	elif _hits < STAMPS.size() and _t >= float(STAMPS[_hits]):
		_hits += 1
		AudioManager.play_film("stamp")
		GameManager.request_screen_shake.emit(4.0, 0.15)


# HalisArt.draw kendi dönüşümünü kurar; burada kameranın altına alınır.
func _halis(mug: HalisArt.Mug, feet: Vector2, zoom: float, swing := 0.0, tilt := 0.0, tint := Color.WHITE) -> void:
	var stand := _camera * Transform2D(tilt, Vector2.ONE * zoom, 0.0, feet) * Transform2D(0.0, -HalisArt.FEET)
	draw_set_transform_matrix(stand)
	HalisArt.stamp(self, "halis", mug, Vector2.ZERO, tint)
	draw_set_transform_matrix(stand * Transform2D(swing + HalisArt.LEAN, HalisArt.HAND))
	HalisArt.stamp(self, "halis_cubuk", 0, -HalisArt.GRIP, tint)
	HalisArt.stamp(self, "halis_el", 0, Vector2.ZERO, tint)
	_rest()


func _model(frame: int, at: Vector2, zoom: float, tint := Color.WHITE) -> void:
	_pose(at, Vector2.ONE)
	CastArt.stamp(self, "w2_ana_model", frame, 0, zoom, tint)
	_rest()


func _center(text: String, y: float, x: float, width: float, font: int, tint: Color) -> void:
	draw_string(RetroUI.TITLE_FONT, Vector2(x, y), text, HORIZONTAL_ALIGNMENT_CENTER, width, font, tint)


func _draw_title() -> void:
	if not _halis_film:
		super()
		return
	draw_rect(Rect2(-20, -20, 680, 400), Color("080b14"))
	_pose(Vector2(320, 128), Vector2.ONE * 1.2, 0.05 * sin(_t * 2.0))
	HalisArt.stamp(self, "halis_cubuk", 0, Vector2.ZERO, Color(1, 1, 1, _part(0.0, 0.5)))
	_rest()
	_center(_title, 236, 0, 640, 30, Color(ICE, _part(0.3, 0.8)))
	_center("HALİS NASYON'UN ESKİ HAYATI", 262, 0, 640, 12, Color(0.6, 0.72, 0.86, _part(0.7, 1.2)))


# Sunucu odasında ilk açılış.
func _draw_lab() -> void:
	_sky(Color("0d1122"), Color("28324f"))
	for i in 6:
		var x := -16.0 + i * 114.0
		draw_rect(Rect2(x, 52, 100, 226), Color("171c30"))
		draw_rect(Rect2(x, 52, 100, 226), Color("323c60"), false, 2.0)
		for row in 9:
			draw_rect(Rect2(x + 8, 64 + row * 23, 84, 15), Color("0b0e1a"))
			for led in 5:
				var lit := hash(row * 31 + led * 7 + i * 131 + int(_t * 5.0 + led)) % 3 == 0
				draw_rect(Rect2(x + 14 + led * 9, 69 + row * 23, 5, 4), [Color("4ff0a0"), Color("ffcf5a"), Color("5ab8ff")][(row + led) % 3] if lit else Color("26304c"))
	_ground(276, Color("10131f"))
	var on := _part(1.1, 1.35)
	if on > 0.0:
		draw_colored_polygon(PackedVector2Array([Vector2(292, -10), Vector2(348, -10), Vector2(448, 300), Vector2(192, 300)]), Color(1.0, 0.95, 0.75, 0.16 * on))
		draw_circle(Vector2(320, 300), 96, Color(1.0, 0.95, 0.75, 0.07 * on))
	var mug := HalisArt.Mug.BLINK if _t < 1.7 else (HalisArt.chatter("s", _t) if _t > 2.2 and _t < 3.3 else HalisArt.idle(_t))
	_halis(mug, Vector2(320, 304), 1.2, 0.1 * sin(_t * 2.0) * on, 0.0, Color(0.16, 0.18, 0.3).lerp(Color.WHITE, on))
	RetroUI.draw_bubble(self, Vector2(326, 94), "Merhaba! Ben bir pilavım." if _t > 2.2 else "")


# Tek soruluk sınav.
func _draw_exam() -> void:
	_sky(Color("5a6a7c"), Color("8a97a0"))
	_ground(262, Color("4c3a34"))
	draw_rect(Rect2(140, 50, 360, 104), Color("7a5236"))
	draw_rect(Rect2(148, 58, 344, 88), Color("1f3a34"))
	var asked := "ÇİLEKTE KAÇ TANE R VAR?".left(int(maxf(0.0, _t - 0.4) * 22.0))
	_center(asked, 108, 148, 344, 19, CHALK)
	for i in 5:
		draw_circle(Vector2(180 + i * 9, 140 + 2 * sin(i * 3.0)), 1.6, Color(CHALK, 0.4))
	var hop := absf(sin(_t * 9.0)) * 12.0 if _t > 1.9 and _t < 3.8 else 0.0
	_halis(HalisArt.chatter("s", _t) if hop > 0.0 else HalisArt.idle(_t), Vector2(170, 308 - hop), 0.9, 0.2 * sin(_t * 9.0) if hop > 0.0 else 0.0)
	_model(0 if _t < 4.0 or _t > 4.9 else 5, Vector2(470, 262), 0.86)
	RetroUI.draw_bubble(self, Vector2(186, 150), "İKİ! KESİNLİKLE İKİ!" if _t > 1.9 else "")
	RetroUI.draw_bubble(self, Vector2(494, 194), "Sıfır." if _t > 4.0 else "")


# İki kâğıt, iki damga.
func _draw_score() -> void:
	_sky(Color("3b2c2a"), Color("6a4c3a"))
	for i in 9:
		draw_line(Vector2(-20, 60 + i * 34), Vector2(660, 66 + i * 34), Color(0, 0, 0, 0.16), 2.0)
	for side in 2:
		var land := 1.0 - pow(1.0 - _part(0.1 + side * 0.15, 0.55 + side * 0.15), 3.0)
		_pose(Vector2(200 + side * 240, 186 - 320 * (1.0 - land)), Vector2.ONE, [-0.07, 0.05][side])
		draw_rect(Rect2(-86, -106, 180, 224), Color(0, 0, 0, 0.3))
		draw_rect(Rect2(-92, -114, 180, 224), Color("f3ecd8"))
		for i in 9:
			draw_line(Vector2(-92, -66 + i * 19), Vector2(88, -66 + i * 19), Color("b9cbd8"), 1.0)
		draw_string(RetroUI.TITLE_FONT, Vector2(-82, -92), ["AD: HALİS", "AD: ANA"][side], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, INK)
		draw_string(RetroUI.TITLE_FONT, Vector2(-82, -52), ["CEVAP: 2", "CEVAP: 0"][side], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, RetroUI.PEN_BLUE)
		draw_string(ThemeDB.fallback_font, Vector2(-82, -30), ["not: çok eminim", ""][side], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, RetroUI.PEN_BLUE)
		draw_string(ThemeDB.fallback_font, Vector2(-82, -11), ["not 2: ÇOK eminim", ""][side], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, RetroUI.PEN_BLUE)
		var age := _t - float(STAMPS[side])
		if age > 0.0:
			var tint: Color = [Color("c9302a"), Color("2f8a3c")][side]
			_pose(Vector2(200 + side * 240, 232), Vector2.ONE * (1.0 + 2.0 * pow(maxf(0.0, 1.0 - age * 7.0), 2.0)), [-0.2, 0.14][side])
			draw_rect(Rect2(-74, -26, 148, 48), tint, false, 4.0)
			draw_string(RetroUI.TITLE_FONT, Vector2(-74, 9), ["YANLIŞ", "100"][side], HORIZONTAL_ALIGNMENT_CENTER, 148, 27, tint)
	_rest()


# Biri yukarı, biri kapıdan dışarı.
func _draw_apart() -> void:
	_sky(Color("2b2748"), Color("c98a6a"))
	var rise := smoothstep(0.4, 4.6, _t)
	var top := Vector2(150, 214 - 150 * rise)
	for i in 3:
		draw_colored_polygon(PackedVector2Array([top + Vector2(-20 - i * 16, -200), top + Vector2(20 + i * 16, -200), top + Vector2(60 + i * 18, 60), top + Vector2(-60 - i * 18, 60)]), Color(1.0, 0.92, 0.62, 0.1))
	for i in 12:
		var x := fposmod(i * 83.0 + _t * 5.0, 720.0) - 40.0
		draw_circle(Vector2(x, 46 + 10 * sin(i * 2.1)), 28 + 10 * sin(i * 3.7), Color("efe3ee"))
	_model(0 if fmod(_t, 2.4) < 2.2 else 1, top, 0.92)
	for i in 7:
		draw_circle(top + Vector2(-66 + i * 22, 70 + 4 * sin(i * 2.0)), 18, Color("fff6f0"))
	_ground(270, Color("3a2c38"))
	for i in 9:
		draw_rect(Rect2(fposmod(i * 90.0 - _t * 150.0, 810.0) - 100.0, 298, 46, 5), Color("d9b870"))
	# Kamyon öbür yana gider, Halis kasada el sallar.
	var ride := Vector2(330 + 170 * _part(0.8, 5.0), 262 + 2.0 * sin(_t * 22.0))
	_halis(HalisArt.idle(_t) if _t < 3.4 else HalisArt.Mug.SIDE, ride + Vector2(-30, 6), 0.78, 0.2 * sin(_t * 3.0), 0.05 * sin(_t * 9.0))
	_pose(ride, Vector2.ONE)
	CastArt.stamp(self, "w2_kamyon", int(_t * 8.0) % 2, 0, 1.7)
	_rest()
	RetroUI.draw_bubble(self, ride + Vector2(-20, -128), "Terfi ettim!" if _t > 1.5 and _t < 3.4 else "")


# Hurdalıkta gece: düğme sıfıra iner.
func _draw_dump() -> void:
	draw_texture_rect_region(YARD, Rect2(-10, 0, 660, 360), Rect2(0, 840, 990, 540), Color(0.36, 0.42, 0.62))
	_ground(292, Color("151627"))
	var cold := _part(1.5, 2.3)
	draw_rect(Rect2(-20, -20, 680, 400), Color(0.05, 0.1, 0.28, 0.34 * cold))
	for i in 3:
		draw_circle(Vector2(320, 190), 150 - 34 * i, Color(ICE, 0.05 * cold))
	var mug := HalisArt.chatter("s", _t) if _t < 1.0 else (HalisArt.Mug.SNORT if _t < 1.7 else HalisArt.Mug.LOCK)
	_halis(mug, Vector2(320, 304), 1.25, 0.0, 0.0, Color(0.8, 0.86, 1.0))
	for i in 60:
		var y := fposmod(i * 47.0 + _t * (16.0 + i % 5 * 5.0), 340.0)
		draw_rect(Rect2(fposmod(i * 101.0 + 14.0 * sin(_t * 0.8 + i), 660.0) - 10.0, y, 2 + i % 2, 2 + i % 2), Color(0.85, 0.93, 1.0, 0.65 * cold))
	RetroUI.draw_bubble(self, Vector2(372, 118), "Merhaba! Yardımcı ola... kimse yok mu?" if _t < 1.5 else "")


# Hafızasındaki tek dosya: oyuncunun ilk hayatında çizdiği kedi. Çizgi çizgi belirir.
func _draw_cat() -> void:
	draw_rect(Rect2(-20, -20, 680, 400), Color("060b16"))
	for i in 24:
		draw_line(Vector2(-20, i * 16), Vector2(660, i * 16), Color(ICE, 0.05), 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(24, 62), "C:\\HALİS> dir\n", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("7fe3b0"))
	draw_string(ThemeDB.fallback_font, Vector2(24, 78), "kedi.bmp      1 dosya", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(Color("7fe3b0"), _part(0.4, 0.5)))
	_pose(Vector2(320, 192), Vector2.ONE * (1.0 + 0.02 * sin(_t * 1.5)), -0.03)
	draw_rect(Rect2(-138, -98, 276, 204), Color("f6f1e2"))
	for i in 12:
		draw_line(Vector2(-138, -84 + i * 17), Vector2(138, -84 + i * 17), Color(0.6, 0.72, 0.85, 0.4), 1.0)
	var lines: Array[PackedVector2Array] = []
	var body := PackedVector2Array()
	for i in 25:
		body.append(Vector2(20, 16) + Vector2(cos(i * TAU / 24.0) * 66, sin(i * TAU / 24.0) * 30))
	lines.append(body)
	var head := PackedVector2Array()
	for i in 21:
		head.append(Vector2(-62, -18) + Vector2(cos(i * TAU / 20.0) * 31, sin(i * TAU / 20.0) * 27))
	lines.append(head)
	for side: int in [-1, 1]:
		lines.append(PackedVector2Array([Vector2(-62 + side * 26, -34), Vector2(-62 + side * 28, -66), Vector2(-62 + side * 8, -43)]))
	for leg in 6:
		var x := -34.0 + leg * 21.0
		lines.append(PackedVector2Array([Vector2(x, 40), Vector2(x - 3 + leg % 2 * 5, 74), Vector2(x - 10 + leg % 2 * 5, 76)]))
	lines.append(PackedVector2Array([Vector2(84, 6), Vector2(108, -12), Vector2(102, -40), Vector2(116, -56)]))
	lines.append(PackedVector2Array([Vector2(-72, -8), Vector2(-66, -3), Vector2(-61, -9), Vector2(-55, -3), Vector2(-50, -8)]))
	for side: int in [-1, 1]:
		for whisker in 2:
			lines.append(PackedVector2Array([Vector2(-62 + side * 14, -10 + whisker * 5), Vector2(-62 + side * 44, -16 + whisker * 11)]))
	var due := _part(0.7, 3.4) * lines.size()
	var wobble := int(_t * 6.0)
	for i in lines.size():
		var share := clampf(due - i, 0.0, 1.0)
		var count := int(ceilf(lines[i].size() * share))
		if count < 2:
			continue
		var path := PackedVector2Array()
		for k in count:
			path.append(lines[i][k] + Vector2(sin(k * 5.1 + wobble), cos(k * 3.7 + wobble)) * 0.7)
		draw_polyline(path, Color("3c3a48"), 2.4)
	if due > 5.0:
		for side: int in [-1, 1]:
			draw_circle(Vector2(-62 + side * 11, -23), 3.6, Color("3c3a48"))
	_rest()
	var smile := _part(3.8, 4.3)
	if smile > 0.0:
		_halis(HalisArt.Mug.LOCK, Vector2(560, 372 + 60 * (1.0 - smile)), 1.0, 0.0, -0.06)
		RetroUI.draw_bubble(self, Vector2(534, 196), "Güzel." if smile >= 1.0 else "")
