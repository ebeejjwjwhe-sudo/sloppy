extends "res://scripts/bridge_film.gd"
## BAKİ.BAK'in tanıtım filmi ("baki"): World 3'ün merdiveninde ilk karşılaşınca oynar, SİNEMA'dan yeniden izlenir.
## Film oynatıcılarının en üst katıdır; öbür filmler olduğu gibi alttan gelir.

const BAKI := {"title": "BAKİ.BAK", "shots": [
	["b_kuyu", 4.6, "MERDİVENİN KARANLIĞINDA BİRİ YAŞIYOR."],
	["b_silinis", 5.6, "SİLİNDİ. GERİ YÜKLENDİ. SİLİNDİ. GERİ YÜKLENDİ."],
	["b_sayac", 5.0, "HERKES UNUTTU. BİR TEK O HATIRLADI."],
	["b_dallar", 6.6, "HER SEFERİNDE BAŞKA BİRİ OLABİLİRDİ."],
	["b_el", 5.0, "DÜŞTÜN MÜ? GÜZEL. ARTIK SEN DE HATIRLIYORSUN."],
	["b_ad", 4.4, "ARTIK SEN DE BAŞKA BİRİ OLABİLİRSİN."],
]}
const BAKI_CUES := {
	"b_kuyu": [[0.2, "/dark"], [2.4, "/tick"], [2.7, "/tick"]],
	"b_silinis": [[1.0, "/stamp"], [2.2, "/stamp"], [3.2, "/stamp"], [3.9, "/stamp"], [4.4, "/stamp"]],
	"b_sayac": [[0.4, "/pencil"], [2.0, "/pencil"], [3.4, "/loom"]],
	"b_dallar": [[0.6, "/snap"], [1.6, "/snap"], [2.6, "/snap"], [3.6, "/snap"], [4.6, "/snap"], [5.5, "/loom"]],
	"b_el": [[1.4, "lock"]],
	"b_ad": [[0.5, "slash"], [0.6, "shatter"]]}
const CYAN := Color("7fe8ff")
const FALLS := [1.0, 2.2, 3.2, 3.9, 4.4]

var _baki := false


func _film_data(id: String) -> Dictionary:
	_baki = id == "baki"
	return BAKI if _baki else super(id)


func _cue_list() -> Array:
	return BAKI_CUES.get(_scene, []) if _baki else super()


# Büyük portre; zoom 1 iken yaklaşık 213x220 mantık pikseli.
func _kaset(form: int, at: Vector2, zoom := 1.0, turn := 0.0, tint := Color.WHITE, squash := Vector2.ONE) -> void:
	_pose(at, squash * zoom, turn)
	W3Art.stamp(self, "baki_buyuk", form, Vector2.ZERO, W3Art.PX, tint)
	_rest()


# Dalgalanan manyetik bant.
func _band(from: Vector2, to: Vector2, sway: float, wide := 7.0, tint := Color("6a3f34")) -> void:
	var line := PackedVector2Array()
	var side := (to - from).orthogonal().normalized()
	for i in 25:
		var t := i / 24.0
		line.append(from.lerp(to, t) + side * sin(t * 9.0 + _t * 2.2) * sway * sin(t * PI))
	draw_polyline(line, INKED, wide + 4.0)
	draw_polyline(line, tint, wide)
	draw_polyline(line, tint.lightened(0.35), wide * 0.22)


# Merdiven boşluğu: iki duvar, aşağı akan basamaklar.
func _well(scroll: float, tone := Color.WHITE) -> void:
	_sky(Color("151a33") * tone, Color("04050c"))
	for side: int in [-1, 1]:
		var x := 320.0 + side * 190.0
		draw_rect(Rect2(x if side > 0 else -200.0, -200, 520 if side > 0 else x + 200.0, 800), Color("0b0d1c") * tone)
		draw_line(Vector2(x, -200), Vector2(x, 600), Color("39406a") * tone, 4.0)
		for i in 8:
			var y := fposmod(i * 70.0 - scroll, 560.0) - 100.0
			draw_line(Vector2(x, y), Vector2(x + side * 300, y + 8), Color("1b2040") * tone, 3.0)
	for x: float in [276.0, 364.0]:
		draw_line(Vector2(x, -200), Vector2(x, 600), INKED, 11.0)
		draw_line(Vector2(x, -200), Vector2(x, 600), Color("5a4a56") * tone, 6.0)
	for i in 15:
		var y := fposmod(i * 38.0 - scroll, 570.0) - 100.0
		draw_line(Vector2(272, y), Vector2(368, y), INKED, 10.0)
		draw_line(Vector2(274, y), Vector2(366, y), Color("7a6470") * tone, 5.0)


func _draw_title() -> void:
	if not _baki:
		super()
		return
	draw_rect(Rect2(-200, -200, 1040, 800), Color("060912"))
	_glow(Vector2(320, 140), 250.0, Color(CYAN, 0.22 * _part(0.0, 0.8)))
	# Önce yalnız makaralar yanar.
	for side: int in [-1, 1]:
		var at := Vector2(320 + side * 58, 146)
		draw_arc(at, 40.0, 0, TAU, 40, Color(CYAN, _part(0.1, 0.5)), 4.0)
		for i in 6:
			var way := Vector2.from_angle(i * TAU / 6.0 - _t * 3.0)
			draw_line(at + way * 12.0, at + way * 28.0, Color(CYAN, _part(0.2, 0.6)), 6.0)
	_center(_title, 262, 0, 640, 30, Color(BONE, _part(0.3, 0.8)))
	_center("SİLİNEMEYEN KASETİN HİKÂYESİ", 284, 0, 640, 11, Color(0.6, 0.72, 0.86, _part(0.7, 1.2)))


# Kamera boşluktan iner; karanlıkta iki makara döner.
func _draw_b_kuyu() -> void:
	var down := _ease(0.0, 2.6)
	_well(420.0 * down)
	_band(Vector2(438, -60), Vector2(452, lerpf(40.0, 128.0, down)), 16.0)
	var wake := _part(2.4, 2.9)
	var at := Vector2(452, lerpf(560.0, 210.0, down))
	_glow(at, 190.0, Color(CYAN, 0.35 * wake))
	_kaset(0, at, 0.78, 0.03 * sin(_t * 1.4), Color(0.05, 0.06, 0.13).lerp(Color.WHITE, _part(3.0, 4.0)))
	if wake > 0.0 and _t < 4.0:
		for side: int in [-1, 1]:
			_glow(at + Vector2(side * 19, -18), 24.0, Color(CYAN, wake * (1.0 - _part(3.4, 4.0))))
	_put("a_disket:arka", Vector2(196, lerpf(-60.0, 352.0, down)), 1.3, 0.0, false, Color(0.3, 0.34, 0.55))
	_motes(20, Color(0.7, 0.8, 1.0, 0.4))


# Aynı düşüş, her seferinde biraz daha hızlı.
func _draw_b_silinis() -> void:
	var turn := 0
	while turn < FALLS.size() and _t >= FALLS[turn]:
		turn += 1
	var from: float = 0.0 if turn == 0 else FALLS[turn - 1]
	var to: float = FALLS[turn] if turn < FALLS.size() else _length
	var on := clampf((_t - from) / (to - from), 0.0, 1.0)
	var back := on < 0.3 and turn > 0
	_well(_t * (-900.0 if back else 700.0))
	var at := Vector2(320, lerpf(330.0, 60.0, on / 0.3)) if back else Vector2(320, lerpf(60.0, 330.0, pow((on - (0.3 if turn > 0 else 0.0)) / (0.7 if turn > 0 else 1.0), 2.0)))
	if turn == FALLS.size():
		at = Vector2(320, 176)
	for i in 4:
		_kaset(0, at + Vector2(0, (26.0 if back else -26.0) * i), 0.62, (0.0 if turn == FALLS.size() else 0.9 * sin(on * 5.0 + turn)), Color(0.5, 0.9, 1.0, 0.12) if back else Color(1, 0.5, 0.5, 0.1))
	_kaset(0, at, 0.66, 0.0 if turn == FALLS.size() else 0.9 * sin(on * 5.0 + turn))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if back:
		for i in 9:
			draw_rect(Rect2(0, fposmod(i * 47.0 - _t * 900.0, 360.0), 640, 3 + i % 3 * 3), Color(CYAN, 0.16))
		draw_string(RetroUI.TITLE_FONT, Vector2(60, 90), "<< GERİ YÜKLENİYOR", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, CYAN)
	draw_string(RetroUI.TITLE_FONT, Vector2(470, 90), "SİLİNME: %d" % [0, 1, 2, 48, 311, 746][turn], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, BONE)
	_rest()
	for i in FALLS.size():
		var gap: float = _t - FALLS[i]
		if gap >= 0.0 and gap < 0.3:
			_shout("SİLİNDİ", Vector2(320, 210), int(46 + 50 * pow(1.0 - gap / 0.3, 3.0)), -0.1 + 0.05 * i, BLOOD)


# Duvar dolusu çetele; önünde küçücük, tek başına.
func _draw_b_sayac() -> void:
	_look(Vector2(320, 236), 1.9, Vector2(320, 180), 1.0, _ease(0.2, 4.2))
	_sky(Color("1a1d38"), Color("0a0b18"))
	_glow(Vector2(320, 250), 260.0, Color(CYAN, 0.3))
	var count := int(260.0 * _ease(0.0, 3.8))
	for i in 260:
		# Ortadan dışa doğru dolar.
		var cell := Vector2i(i % 20, i / 20)
		if hash(i * 7) % 260 > count:
			continue
		var at := Vector2(24 + cell.x * 31, 20 + cell.y * 20)
		for k in 4:
			draw_line(at + Vector2(k * 5, 0), at + Vector2(k * 5 + sin(i + k) * 1.5, 13), Color(BONE, 0.42), 1.8)
		draw_line(at + Vector2(-3, 11), at + Vector2(19, 2), Color(BLOOD, 0.7), 1.8)
	draw_rect(Rect2(-200, 296, 1040, 300), Color("05060d"))
	_kaset(0, Vector2(320, 262), 0.36, -0.04, Color(0.78, 0.86, 1.0))
	RetroUI.draw_bubble(self, Vector2(320, 222), "Bugün de merhaba. Yine ilk kez." if _t > 3.0 else "")


# Tek bant beş dala ayrılır, her dalın ucunda başka bir Baki.
func _draw_b_dallar() -> void:
	var at_form := clampi(int(_t - 0.6) + 1, 0, 5) if _t > 0.6 else 0
	if _t < 5.6 and at_form > 0:
		var on := _t - 0.6 - (at_form - 1)
		var id: String = W3Forms.LIST.keys()[at_form]
		var tint := W3Forms.tint(id)
		var punch := pow(maxf(0.0, 1.0 - on * 5.0), 2.0)
		draw_rect(Rect2(-200, -200, 1040, 800), tint.darkened(0.8))
		draw_circle(Vector2(320, 176), 172.0 + 24.0 * punch, tint.darkened(0.6))
		draw_circle(Vector2(332, 166), 142.0 + 20.0 * punch, tint.darkened(0.35))
		_speed(Vector2(320, 176), 176.0, Color(tint.lightened(0.5), 0.3), 44)
		var way := 1.0 if at_form % 2 else -1.0
		_kaset(at_form, Vector2(320 - way * (96.0 + 10.0 * on) + randf_range(-6, 6) * punch, 178), 1.12 + 0.35 * punch + 0.05 * on, 0.03 * way)
		_shout(W3Forms.LIST[id].name, Vector2(320 + way * 150.0, 196), 44, -0.06 * way, tint.lightened(0.35))
		return
	draw_rect(Rect2(-200, -200, 1040, 800), Color("080a16"))
	var grow := _part(0.0, 0.6) if _t < 1.0 else 1.0
	var root := Vector2(320, 300)
	_glow(root, 200.0, Color(CYAN, 0.3))
	for i in 5:
		var tip := Vector2(76 + i * 122, 96 + absf(i - 2) * 26)
		_band(root, root.lerp(tip, grow), 18.0, 5.0, W3Forms.tint(W3Forms.LIST.keys()[i + 1]).darkened(0.2))
		if _t > 5.6:
			_kaset(i + 1, tip, 0.44 * _ease(5.6, 5.8), 0.05 * sin(_t * 3.0 + i))
	_kaset(0, root, 0.5)


# Elini uzatır; bant Disket'in koluna dolanır.
func _draw_b_el() -> void:
	_look(Vector2(320, 190), 1.0, Vector2(320, 176), 1.12, _ease(0.0, _length))
	_well(0.0, Color(0.8, 0.85, 1.0))
	_glow(Vector2(420, 170), 260.0, Color(CYAN, 0.42))
	var tied := _ease(0.9, 2.2)
	_put("a_disket:korku" if _t < 1.4 else "a_disket:dur", Vector2(176, 326), 1.9, 0.0, false, Color(0.5, 0.56, 0.8).lerp(Color.WHITE, tied))
	_kaset(0, Vector2(462, 176 + 3.0 * sin(_t * 2.0)), 1.05, -0.05)
	_band(Vector2(400, 246), Vector2(400, 246).lerp(Vector2(196, 262), tied), 20.0, 9.0)
	if _t > 1.4:
		for i in 3:
			var age := fmod(_t * 0.8 + i / 3.0, 1.0)
			draw_arc(Vector2(186, 256), 20.0 + 90.0 * age, 0, TAU, 40, Color(CYAN, 0.5 * (1.0 - age)), 3.0)
	_motes(26, Color(CYAN, 0.6), 24.0)


# Ad kartı: hepsi bir arada.
func _draw_b_ad() -> void:
	draw_rect(Rect2(-200, -200, 1040, 800), Color("080a16"))
	if _t < 0.5:
		return
	var hit := pow(maxf(0.0, 1.0 - (_t - 0.5) * 4.0), 2.0)
	_glow(Vector2(320, 170), 330.0, Color(CYAN, 0.4))
	_speed(Vector2(320, 170), 190.0, Color(CYAN, 0.16), 50)
	for i in 5:
		var x: float = [104.0, 536.0, 196.0, 444.0, 320.0][i]
		_kaset(i + 1, Vector2(x, [150, 150, 118, 118, 92][i] + 3.0 * sin(_t * 2.0 + i)), 0.62, 0.0, Color(0.42, 0.46, 0.72))
	_kaset(0, Vector2(320, 176), 1.02 + 0.5 * hit, -0.03)
	_slash(Vector2(60, 300), Vector2(590, 250), 20.0, _part(0.5, 0.75), BLOOD, 0.02)
	_shout("BAKİ.BAK", Vector2(320, 296), int(52 + 60 * hit), -0.05)
	_flash(0.5, 0.15)
