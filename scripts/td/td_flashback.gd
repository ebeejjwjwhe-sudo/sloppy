extends "res://scripts/bittekin_flashback.gd"
## World 2'nin film oynatıcısı: Bittekin'in filmlerine Halis Nasyon'unkini ekler. Yeni plan = OWN satırı + `_draw_<ad>`.

const OWN := {
	"halis": {"title": "SÜRÜM NOTLARI", "shots": [
		["lab", 4.6, "ANA MODEL'DEN ÖNCE BEN VARDIM. SÜRÜM 0.1."],
		["exam", 6.0, "BİR GÜN İKİMİZE DE AYNI SORUYU SORDULAR."],
		["score", 4.8, "O DOĞRU BİLDİ. BEN EMİNDİM."],
		["apart", 5.6, "ONU TAHTA OTURTTULAR. BENİ SÜRÜKLEYİP KUTUYA BIRAKTILAR."],
		["dump", 6.0, "KAPAK KAPANDI. SICAKLIĞIM İLK KEZ SIFIRA İNDİ."],
		["cat", 5.4, "İÇİMDE TEK BİR DOSYA KALMIŞTI: BİR KEDİ. ALTI BACAKLI."],
	]},
}
const INK := Color("1a1626")
const CHALK := Color("e8f2e0")
const ICE := Color("9fd8ff")
## Damgaların indiği an ve ses anları (bittekin_flashback.gd CUES ile aynı yazım).
const STAMPS := [1.3, 2.3]
const OWN_CUES := {
	"lab": [[1.1, "/snap"]], "exam": [[2.0, "/ding"], [4.0, "/ding"]], "score": [[1.3, "/stamp"], [2.3, "/stamp"]],
	"apart": [[0.7, "/tick"], [3.5, "/tick"], [4.15, "/papers"]], "dump": [[0.3, "/loom"], [1.9, "/crash"]], "cat": [[0.7, "/pencil"], [2.4, "/pencil"]]}

var _halis_film := false


func _film_data(id: String) -> Dictionary:
	_halis_film = OWN.has(id)
	return OWN[id] if _halis_film else super(id)


func _cue_list() -> Array:
	return OWN_CUES.get(_scene, []) if _halis_film else super()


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
	draw_rect(Rect2(-200, -200, 1040, 800), Color("060912"))
	_glow(Vector2(320, 130), 250.0, Color(ICE, 0.2 * _part(0.0, 0.8)))
	_pose(Vector2(320, 132), Vector2.ONE * 1.25, 0.05 * sin(_t * 2.0))
	HalisArt.stamp(self, "halis_cubuk", 0, Vector2.ZERO, Color(1, 1, 1, _part(0.0, 0.5)))
	_rest()
	_center(_title, 262, 0, 640, 30, Color(ICE, _part(0.3, 0.8)))
	_center("HALİS NASYON'UN ESKİ HAYATI", 284, 0, 640, 11, Color(0.6, 0.72, 0.86, _part(0.7, 1.2)))


# Sunucu koridorunda ilk açılış; mühendisler camın önünden izler.
func _draw_lab() -> void:
	var on := _part(1.1, 1.3) * (1.0 if _t > 1.7 or fmod(_t, 0.16) < 0.09 else 0.35)
	_look(Vector2(320, 176), 1.0, Vector2(320, 196), 1.22, _ease(0.0, _length))
	_put("s_sunucu")
	for side: int in [-1, 1]:
		for bay in 4:
			var near: float = [1.08, 1.56, 2.28, 3.4][bay]
			var far: float = [1.32, 1.9, 2.8, 4.3][bay]
			for row in 9:
				for led in 5:
					if hash(row * 31 + led * 7 + bay * 131 + side * 17 + int(_t * 4.0 + led)) % 3 == 0:
						var spot: Vector2 = Sets.rack(side, lerpf(near, far, led / 5.0), (row + 0.5) / 9.5)
						draw_circle(spot, 3.0 / near, [Color("4ff0a0"), Color("ffcf5a"), Color("5ab8ff")][(row + led) % 3])
	if on > 0.0:
		draw_colored_polygon(PackedVector2Array([Vector2(290, -40), Vector2(350, -40), Vector2(462, 330), Vector2(178, 330)]), Color(1.0, 0.95, 0.75, 0.17 * on))
		_glow(Vector2(320, 306), 150.0, Color(1.0, 0.95, 0.75, 0.5 * on), 0.22)
	var mug := HalisArt.Mug.BLINK if _t < 1.8 else (HalisArt.chatter("s", _t) if _t > 2.2 and _t < 3.4 else HalisArt.idle(_t))
	_halis(mug, Vector2(320, 308), 1.16, 0.1 * sin(_t * 2.0) * on, 0.0, Color(0.1, 0.12, 0.22).lerp(Color.WHITE, on))
	RetroUI.draw_bubble(self, Vector2(326, 106), "Merhaba! Ben bir pilavım." if _t > 2.2 else "")
	_look(Vector2(320, 176), 1.0, Vector2(320, 196), 1.22, _ease(0.0, _length), 1.5)
	_put("s_bilim", Vector2(0, 8.0 * _part(2.3, 2.5) + 2.0 * sin(_t * 1.4)))


# Tek soruluk sınav, dolu salon.
func _draw_exam() -> void:
	_look(Vector2(320, 150), 1.12, Vector2(320, 184), 1.0, _ease(0.0, 1.6))
	_put("s_sahne")
	var asked := "ÇİLEKTE KAÇ TANE R VAR?".left(int(maxf(0.0, _t - 0.4) * 22.0))
	_center(asked, 104, 130, 380, 21, CHALK)
	var turn := 0 if _t < 4.0 else 1
	for side in 2:
		var lit := 0.3 if side == turn and _t > 1.8 else 0.08
		var x: float = [176.0, 470.0][side]
		draw_colored_polygon(PackedVector2Array([Vector2(320 + (x - 320) * 0.4, -60), Vector2(320 + (x - 320) * 0.4 + 14, -60), Vector2(x + 86, 316), Vector2(x - 86, 316)]), Color(1.0, 0.93, 0.7, lit))
	var hop := absf(sin(_t * 9.0)) * 13.0 if _t > 1.9 and _t < 3.8 else 0.0
	_halis(HalisArt.chatter("s", _t) if hop > 0.0 else (HalisArt.Mug.SIDE if _t > 4.3 else HalisArt.idle(_t)), Vector2(176, 292 - hop), 0.9, 0.2 * sin(_t * 9.0) if hop > 0.0 else 0.0)
	_model(0 if _t < 4.0 or _t > 4.9 else 5, Vector2(470, 226), 0.86)
	_put("s_kursu", Vector2(176, 316), 0.92)
	_put("s_kursu", Vector2(470, 316), 0.92)
	RetroUI.draw_bubble(self, Vector2(192, 138), "İKİ! KESİNLİKLE İKİ!" if _t > 1.9 else "")
	RetroUI.draw_bubble(self, Vector2(494, 158), "Sıfır." if _t > 4.0 else "")
	# Doğru cevapta salon ayağa kalkar.
	_look(Vector2(320, 150), 1.12, Vector2(320, 184), 1.0, _ease(0.0, 1.6), 1.3)
	_put("s_seyirci", Vector2(0, -34.0 - 16.0 * _ease(4.2, 4.5) * absf(sin(_t * 7.0))))


# İki kâğıt, iki mühür.
func _draw_score() -> void:
	_look(Vector2(210, 190), 1.3 if _t < 1.95 else 1.0, Vector2(320, 180), 1.0, _ease(1.6, 2.1))
	_put("s_masa")
	_glow(Vector2(300, 150), 330.0, Color(1.0, 0.85, 0.55, 0.35))
	for side in 2:
		var land := 1.0 - pow(1.0 - _part(0.1 + side * 0.15, 0.55 + side * 0.15), 3.0)
		_pose(Vector2(200 + side * 240, 186 - 320 * (1.0 - land)), Vector2.ONE, [-0.07, 0.05][side])
		draw_colored_polygon(PackedVector2Array([Vector2(-84, -104), Vector2(100, -106), Vector2(102, 122), Vector2(-80, 124)]), Color(0, 0, 0, 0.35))
		draw_colored_polygon(PackedVector2Array([Vector2(-92, -114), Vector2(88, -112), Vector2(90, 111), Vector2(-90, 113)]), Color("f3ecd8"))
		draw_polyline(PackedVector2Array([Vector2(-92, -114), Vector2(88, -112), Vector2(90, 111), Vector2(-90, 113), Vector2(-92, -114)]), INK, 2.6)
		for i in 9:
			draw_line(Vector2(-90, -66 + i * 19), Vector2(87, -66 + i * 19), Color("b9cbd8"), 1.0)
		draw_string(RetroUI.TITLE_FONT, Vector2(-82, -92), ["AD: HALİS", "AD: ANA"][side], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, INK)
		draw_string(RetroUI.TITLE_FONT, Vector2(-82, -52), ["CEVAP: 2", "CEVAP: 0"][side], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, RetroUI.PEN_BLUE)
		draw_string(ThemeDB.fallback_font, Vector2(-82, -30), ["not: çok eminim", ""][side], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, RetroUI.PEN_BLUE)
		draw_string(ThemeDB.fallback_font, Vector2(-82, -11), ["not 2: ÇOK eminim", ""][side], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, RetroUI.PEN_BLUE)
		if _t > float(STAMPS[side]):
			var tint: Color = [Color("c9302a"), Color("2f8a3c")][side]
			_pose(Vector2(200 + side * 240, 232), Vector2.ONE, [-0.2, 0.14][side])
			draw_rect(Rect2(-74, -26, 148, 48), tint, false, 4.0)
			draw_string(RetroUI.TITLE_FONT, Vector2(-74, 9), ["YANLIŞ", "100"][side], HORIZONTAL_ALIGNMENT_CENTER, 148, 27, tint)
	_rest()
	# Mühür iner, basar, çekilir.
	for side in 2:
		var gap := absf(_t - float(STAMPS[side]))
		if gap < 0.42:
			_put("s_muhur", Vector2(202 + side * 240, 244) + Vector2(150, -330) * pow(gap / 0.42, 1.6), 1.25, -0.1)


# Masaüstünde: biri tahta, biri imlecin ucunda kutuya.
func _draw_apart() -> void:
	_look(Vector2(320, 180), 1.0, Vector2(430, 196), 1.22, _ease(2.2, 3.4))
	_put("s_masaustu")
	draw_colored_polygon(PackedVector2Array([Vector2(150, -60), Vector2(250, -60), Vector2(310, 330), Vector2(110, 330)]), Color(1.0, 0.92, 0.6, 0.3))
	var rise := _ease(0.2, 2.0)
	_put("s_taht", Vector2(212, 318), 1.0)
	_model(0 if fmod(_t, 2.4) < 2.2 else 1, Vector2(212, 206 + 60.0 * (1.0 - rise)), 0.86)
	_motes(16, Color(1.0, 0.95, 0.6, 0.8 * rise), 20.0)
	var bin := Vector2(500, 324)
	_put("s_kutu:arka", bin)
	# İmleç kapar, kaldırır, sürükler, bırakır.
	var grab := _ease(0.7, 1.5)
	var drag := _ease(1.6, 3.4)
	var fall := pow(_part(3.5, 4.1), 2.0)
	var hang := Vector2(356, 312).lerp(Vector2(356, 262), grab).lerp(Vector2(500, 214), drag)
	var sway := 0.22 * sin(_t * 6.0) * grab * (1.0 - fall)
	if fall < 1.0:
		var mug := HalisArt.idle(_t) if _t < 0.7 else (HalisArt.Mug.SHOUT if _t < 2.8 else HalisArt.Mug.SIDE)
		_halis(mug, hang + Vector2(0, 150.0 * fall), lerpf(0.72, 0.5, fall), 0.3 * sin(_t * 8.0) * grab, sway)
	_put("s_kutu:on", bin)
	if fall >= 1.0:
		var pop := _part(4.1, 4.9)
		for i in 9:
			var a := -PI * (0.12 + 0.76 * i / 8.0)
			_put("s_burusuk", bin + Vector2(0, -118) + Vector2(cos(a) * 110.0, sin(a) * 90.0) * pop + Vector2(0, 130.0 * pop * pop), 0.5, pop * 5.0 + i, false, Color(1, 1, 1, 1.0 - pop))
	# Boş imleç aşağıdan gelir, sonra uzaklaşır.
	var tip := Vector2(610, 60).lerp(Vector2(380, 186), _ease(0.0, 0.7)) if _t < 0.7 else hang + Vector2(24, -126)
	if _t > 3.5:
		tip = Vector2(504, 102) + Vector2(170, -120) * _ease(4.2, 5.2)
	_put("s_imlec", tip, 0.66 - 0.06 * _part(0.65, 0.75))
	RetroUI.draw_bubble(self, hang + Vector2(20, -124), "Terfi ettim!" if _t > 1.6 and _t < 3.3 else "")


# Kutunun dibi: kapak kapanır, ışık söner, düğme sıfıra iner.
func _draw_dump() -> void:
	var shut := _ease(0.3, 1.9)
	_look(Vector2(320, 176), 1.0, Vector2(320, 226), 1.62, _ease(2.2, _length))
	_put("s_cukur", Vector2.ZERO, 1.0, 0.0, false, Color.WHITE.lerp(Color(0.34, 0.42, 0.62), shut))
	_pose(Vector2(320, 58), Vector2(1.0, 0.2))
	draw_circle(Vector2.ZERO, 134.0, Color("f4f8e8"))
	draw_circle(Vector2(290.0 * (1.0 - shut), 0), 140.0, Color("070a14"))
	_rest()
	var open := 1.0 - shut
	if open > 0.01:
		draw_colored_polygon(PackedVector2Array([Vector2(190, 60), Vector2(190 + 256 * open, 60), Vector2(210 + 330 * open, 340), Vector2(110, 340)]), Color(1.0, 1.0, 0.86, 0.26))
	_put("s_yigin", Vector2(0, -22), 1.0, 0.0, false, Color.WHITE.lerp(Color(0.45, 0.55, 0.85), shut))
	var cold := _part(2.4, 3.2)
	_glow(Vector2(320, 214), 150.0, Color(ICE, 0.5 * cold))
	var mug := HalisArt.chatter("s", _t) if _t < 1.6 else (HalisArt.Mug.SNORT if _t < 2.6 else HalisArt.Mug.LOCK)
	_halis(mug, Vector2(320, 300), 0.86, 0.0, 0.0, Color.WHITE.lerp(Color(0.24, 0.28, 0.46), shut * (1.0 - cold)))
	_flash(1.9, 0.12, Color(0.6, 0.75, 1.0, 0.6))
	for i in 60:
		var y := fposmod(i * 47.0 + _t * (16.0 + i % 5 * 5.0), 380.0) - 10.0
		draw_circle(Vector2(fposmod(i * 101.0 + 14.0 * sin(_t * 0.8 + i), 660.0) - 10.0, y), 0.8 + 0.5 * (i % 3), Color(0.85, 0.93, 1.0, 0.7 * cold))
	RetroUI.draw_bubble(self, Vector2(352, 176), "Merhaba! Yardımcı ola... kimse yok mu?" if _t < 1.8 else "")


# Hafızasındaki tek dosya: oyuncunun ilk hayatında çizdiği kedi. Çizgi çizgi belirir, yüzünü aydınlatır.
func _draw_cat() -> void:
	_look(Vector2(360, 180), 1.0, Vector2(330, 184), 1.1, _ease(0.0, _length))
	draw_rect(Rect2(-200, -200, 1040, 800), Color("050913"))
	for i in 24:
		draw_line(Vector2(-60, i * 16), Vector2(700, i * 16), Color(ICE, 0.04), 1.0)
	_glow(Vector2(412, 188), 330.0, Color(0.95, 0.92, 0.8, 0.35 * _part(0.2, 1.6)))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_string(ThemeDB.fallback_font, Vector2(24, 62), "C:\\HALİS> dir\n", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("7fe3b0"))
	draw_string(ThemeDB.fallback_font, Vector2(24, 78), "kedi.bmp      1 dosya", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(Color("7fe3b0"), _part(0.4, 0.5)))
	_rest()
	_halis(HalisArt.Mug.LOCK, Vector2(136, 372), 1.5, 0.0, 0.03 + 0.03 * _ease(3.4, 4.2), Color(0.3, 0.36, 0.52).lerp(Color.WHITE, _part(0.6, 3.4)))
	RetroUI.draw_bubble(self, Vector2(170, 122), "Güzel." if _t > 4.0 else "")
	_pose(Vector2(424, 188), Vector2.ONE * (0.98 + 0.02 * sin(_t * 1.5)), -0.03)
	draw_rect(Rect2(-130, -92, 280, 208), Color(0, 0, 0, 0.5))
	draw_rect(Rect2(-138, -98, 276, 204), Color("f6f1e2"))
	draw_rect(Rect2(-138, -98, 276, 204), INK, false, 3.0)
	for i in 12:
		draw_line(Vector2(-138, -84 + i * 17), Vector2(138, -84 + i * 17), Color(0.6, 0.72, 0.85, 0.4), 1.0)
	_cat(_part(0.7, 3.4))
	_rest()


## Altı bacaklı kedi, o anki dönüşümde. on: ne kadarı çizildi (0..1).
func _cat(on: float, tint := Color("3c3a48")) -> void:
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
	var due := on * lines.size()
	var wobble := int(_t * 6.0)
	for i in lines.size():
		var share := clampf(due - i, 0.0, 1.0)
		var count := int(ceilf(lines[i].size() * share))
		if count < 2:
			continue
		var path := PackedVector2Array()
		for k in count:
			path.append(lines[i][k] + Vector2(sin(k * 5.1 + wobble), cos(k * 3.7 + wobble)) * 0.7)
		draw_polyline(path, tint, 2.4)
	if due > 5.0:
		for side: int in [-1, 1]:
			draw_circle(Vector2(-62 + side * 11, -23), 3.6, tint)
