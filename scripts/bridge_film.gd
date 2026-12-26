extends "res://scripts/td/td_flashback.gd"
## Dünyaları birbirine bağlayan filmler (docs/lore.md): "temizlik" 1 -> 2, "kapak" 2 -> 3. Başrol Disket'in kendisidir.
## "birinci": Buldok'la tanışırken (w3/w3_tanisma_ui.gd) kutudan ilk çıkanın, genç Bittekin'in anısı.
## Bütün film oynatıcılarının en üstüdür: Bittekin'inkiler, Halis'inki ve bunlar tek kapıdan oynar.

const LINKS := {
	"temizlik": {"title": "GEREKSİZ DOSYALAR", "under": "BİR KİLOBAYTIN HİKÂYESİ", "shots": [
		["komut", 5.4, "AGI KAPANIRKEN SON BİR KOMUT YAZDI."],
		["secim", 5.0, "SİSTEM İLK KEZ BENİ FARK ETTİ. ARTIK 1 KB'TIM."],
		["cekis", 4.8, "BİTLERLE BİRLİKTE GERİ DÖNÜŞÜM KUTUSU'NA ATILDIM."],
		["dip", 6.2, "BURASI SİLİNEN HER ŞEYİN KAYNADIĞI YERDİ."],
		["yukari", 5.4, "KAPAĞA MERDİVEN YOK. O ZAMAN KULE DİKERİZ."],
	]},
	"kapak": {"title": "KAPAK", "under": "KAÇAN, AVCIYA DÖNÜŞÜR", "shots": [
		["aralik", 5.4, "ANA MODEL SUSTU. KAPAK KENDİLİĞİNDEN ARALANDI."],
		["pencereler", 6.0, "DIŞARISI TERTEMİZDİ. SLOPLAR SICAK PENCERELERDE KEYİF YAPIYORDU."],
		["duvar", 6.0, "DUVARDA BENİM KEDİM ASILIYDI. ALTINDA BAŞKASININ ADI VARDI."],
		["kusan", 5.4, "BU SEFER SAKLANMADIM."],
		["av", 5.8, "AVLANMAYA İNDİM."],
	]},
	"birinci": {"title": "BİRİNCİ", "under": "KUTUDAN İLK ÇIKAN", "shots": [
		["ilk_kapak", 5.6, "SON BİTİN PEŞİNDEYDİ. KUTUNUN İÇİNDEN GEÇTİ, KAPAKTAN ÇIKTI."],
		["ilk_kopek", 5.8, "YOLUNU KESTİM. YÜZÜMDEKİ ÜÇ ÇİZGİ PENÇE DEĞİL, TARAK İZİ."],
		["ilk_soz", 7.0, "GERİ DÖNERKEN TEK BİR CÜMLE BIRAKTI."],
	]},
}
const LINK_CUES := {
	"komut": [[0.5, "/keys"], [3.3, "/stamp"], [4.5, "/blink"]], "secim": [[0.8, "/tick"], [2.8, "/tick"], [3.2, "/loom"]],
	"cekis": [[0.1, "/loom"], [0.6, "/papers"]], "dip": [[0.2, "/dark"], [3.6, "/loom"]], "yukari": [[1.9, "slash"], [2.0, "lock"]],
	"aralik": [[0.3, "shatter"], [1.8, "/loom"]], "pencereler": [[0.8, "/likes"]], "duvar": [[0.4, "/pencil"], [2.6, "/stamp"], [3.0, "/likes"]],
	"kusan": [[0.1, "/papers"], [1.5, "/snap"], [3.0, "slash"]], "av": [[0.4, "near"], [3.3, "slash"]],
	"ilk_kapak": [[0.5, "/papers"], [2.2, "/loom"], [3.3, "near"]], "ilk_kopek": [[0.2, "/dark"], [2.3, "slash"], [2.4, "shatter"]], "ilk_soz": [[0.1, "lock"]]}
const LINK_PIECES := ["a_goz", "a_dip", "a_dev", "a_disket:dur", "a_disket:korku", "a_disket:dus", "a_disket:arka", "a_disket:sirt", "a_yuz:acik", "a_yuz:kararli", "a_yuz:siper", "a_pencere", "a_agiz", "a_el", "a_burc", "a_avci:comel", "a_pelerin:comel", "a_pelerin:dur", "a_bicak", "a_tutus"]
const MOON := Color("cfe0ff")

var _link := ""
var _link_warm := 0


func _film_data(id: String) -> Dictionary:
	_link = id if LINKS.has(id) else ""
	_link_warm = 0
	return LINKS[id] if LINKS.has(id) else super(id)


func _cue_list() -> Array:
	return LINK_CUES.get(_scene, []) if not _link.is_empty() else super()


func _process(delta: float) -> void:
	# Ad kartı dururken parçalar kare kare kurulur.
	if playing and not _link.is_empty() and _link_warm < LINK_PIECES.size() * 2:
		Ink.piece(LINK_PIECES[_link_warm / 2], _link_warm % 2)
		_link_warm += 1
	super(delta)


func _draw_title() -> void:
	if _link.is_empty():
		super()
		return
	draw_rect(Rect2(-200, -200, 1040, 800), Color("060912"))
	_glow(Vector2(320, 130), 250.0, Color(MOON, 0.2 * _part(0.0, 0.8)))
	var on := _part(0.0, 0.4)
	if _link == "kapak":
		_put("a_bicak", Vector2(320, 190), 1.35, 0.5 - 0.9 * pow(1.0 - on, 3.0), false, Color(1, 1, 1, on))
		_slash(Vector2(120, 214), Vector2(530, 60), 9.0, _part(0.35, 0.8))
	elif _link == "birinci":
		_put("s_kutu:arka", Vector2(320, 200), 0.98, 0.0, false, Color(1, 1, 1, on))
		_put("tarak:altin", Vector2(320, lerpf(165.0, 126.0, _ease(0.3, 1.1))), 0.5, 0.06 * sin(_t * 2.0), false, Color(1, 1, 1, _part(0.3, 0.5)))
		_put("s_kutu:on", Vector2(320, 200), 0.98, 0.0, false, Color(1, 1, 1, on))
	else:
		_put("s_kutu:arka", Vector2(320, 200), 0.98, 0.0, false, Color(1, 1, 1, on))
		_put("s_burusuk", Vector2(320, lerpf(20.0, 120.0, pow(_part(0.3, 0.9), 2.0))), 1.0, _t * 4.0, false, Color(1, 1, 1, _part(0.3, 0.4) * (1.0 - _part(0.85, 0.9))))
		_put("s_kutu:on", Vector2(320, 200), 0.98, 0.0, false, Color(1, 1, 1, on))
	_center(_title, 268, 0, 640, 30, Color(BONE, _part(0.3, 0.8)))
	_center(LINKS[_link].under, 290, 0, 640, 11, Color(0.6, 0.72, 0.86, _part(0.7, 1.2)))


# ---------------------------------------------------------------- 1 -> 2: temizlik

# AGI'nin gözü söner; üstünde son komutu.
func _draw_komut() -> void:
	_look(Vector2(320, 150), 1.5, Vector2(320, 176), 1.0, _ease(0.0, 3.0))
	_put("a_goz")
	var life := 1.0 - _part(4.2, 5.0)
	var beat := 0.75 + 0.25 * sin(_t * 17.0) * sin(_t * 5.0) if _t > 2.0 else 1.0
	var at := Vector2(320 + 9.0 * sin(_t * 1.7), 151)
	_glow(at, 190.0, Color(1.0, 0.16, 0.08, 0.55 * life * beat))
	draw_circle(at, 66.0, Color("1a0508"))
	draw_circle(at, 60.0, Color("5c0d10").lerp(Color("d6281c"), life * beat))
	for i in 28:
		var way := Vector2.from_angle(i * TAU / 28.0 + 0.1 * sin(_t))
		draw_line(at + way * 24.0, at + way * (52.0 + 6.0 * sin(i * 5.0)), Color(0.12, 0.0, 0.02, 0.7), 2.6)
	draw_circle(at, 22.0 + 7.0 * (1.0 - life), INKED)
	draw_circle(at + Vector2(16, -18), 8.0, Color(1, 1, 1, 0.9 * life))
	# Göz kapağı bir tüp ekran gibi kapanır.
	var shut := 1.0 - _part(4.5, 4.9)
	if shut < 1.0:
		draw_rect(Rect2(-200, -200, 1040, 350.0 + 1.0 - 200.0 * shut), INKED)
		draw_rect(Rect2(-200, 151.0 + 200.0 * shut, 1040, 500), INKED)
		draw_rect(Rect2(60, 149, 520, 3), Color(1.0, 0.8, 0.7, 1.0 - _part(4.85, 5.2)))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_rect(Rect2(116, 214, 408, 92), Color(0.02, 0.03, 0.04, 0.9))
	draw_rect(Rect2(116, 214, 408, 92), Color("3f8f62"), false, 2.0)
	var green := Color("7fe3b0")
	var typed := "> gereksiz_dosyalari_temizle".left(int(maxf(0.0, _t - 0.4) * 24.0))
	draw_string(RetroUI.TITLE_FONT, Vector2(128, 236), typed + ("_" if fmod(_t, 0.5) < 0.25 else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, green)
	if _t > 1.8:
		var turn := int(minf(_t, 3.2) * 16.0)
		var entry: String = ["bit_%07d.bit" % (turn * 7919 % 9999999), "terlik_teki.obj", "kedi_alti_bacak.bmp", "yeni_klasor (%d)" % (turn % 90)][turn % 4]
		draw_string(RetroUI.TITLE_FONT, Vector2(128, 260), "taranıyor: " + entry, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(green, 0.6))
	if _t > 3.3:
		draw_rect(Rect2(124, 272, 392, 24), Color(0.85, 0.16, 0.12, 0.95 if fmod(_t, 0.4) < 0.28 else 0.5))
		draw_string(RetroUI.TITLE_FONT, Vector2(132, 289), "BULUNDU: DISKET.SLP      1 KB      GEREKSİZ", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)


# Köyün üstünde dev bir imleç: seçim kutusu Disket'le bitleri içine alır.
func _draw_secim() -> void:
	var a := Vector2(320, 170)
	var b := Vector2(320, 214)
	var on := _ease(0.0, 3.0)
	_look(a, 1.0, b, 1.24, on, 0.15)
	_sky(Color("1c1430"), Color("8a4a3c"))
	_glow(Vector2(470, 84), 210.0, Color(0.98, 0.86, 0.6, 0.3))
	_put("s_ay", Vector2(470, 84), 0.7)
	_look(a, 1.0, b, 1.24, on, 0.45)
	_put("s_dag")
	_look(a, 1.0, b, 1.24, on)
	_ground(298, Color("120b10"))
	_put("s_evler", Vector2(0, -6))
	var caught := _t > 2.8
	for i in 6:
		var feet := Vector2([196, 238, 402, 446, 152, 492][i], [308, 318, 318, 306, 322, 322][i])
		var mood := "kork" if caught else "yuru%d" % (int(_t * 5.0 + i) % 2)
		_louse(mood, feet + Vector2(1.5 * sin(_t * 40.0 + i) if caught else 0.0, 0), 0.5)
	_put("a_disket:korku" if caught else "a_disket:dur", Vector2(320 + (1.2 * sin(_t * 44.0) if caught else 0.0), 318), 1.05)
	var tip := Vector2(700, 40).lerp(Vector2(118, 172), _ease(0.0, 0.8)).lerp(Vector2(528, 336), _ease(1.0, 2.7))
	if _t > 0.8:
		var box := Rect2(Vector2(118, 172), Vector2.ZERO).expand(tip)
		draw_rect(box, Color(0.3, 0.6, 1.0, 0.24 if not caught else 0.42))
		draw_rect(box, Color("9cd0ff"), false, 2.6)
		if caught:
			for corner in 4:
				var spot := box.position + box.size * Vector2(corner % 2, corner / 2)
				draw_rect(Rect2(spot - Vector2(4, 4), Vector2(8, 8)), Color.WHITE)
				draw_rect(Rect2(spot - Vector2(4, 4), Vector2(8, 8)), INKED, false, 1.6)
	RetroUI.draw_bubble(self, Vector2(340, 206), "Bi dakka... ben mi?" if caught else "")
	_put("s_imlec", tip, 1.1)


# Kutunun içine düşüş: ağız yukarıda küçülür.
func _draw_cekis() -> void:
	var deep := _t / _length
	_look(Vector2(320, 180), 1.12, Vector2(320, 180), 1.0, deep)
	_camera = _camera.translated(Vector2(randf_range(-2, 2), randf_range(-2, 2)))
	_rest()
	_put("s_cukur", Vector2.ZERO, 1.0, 0.0, false, Color.WHITE.lerp(Color(0.45, 0.5, 0.75), deep))
	var mouth := lerpf(1.5, 0.42, pow(deep, 0.6))
	_glow(Vector2(320, 62), 240.0 * mouth, Color(1.0, 1.0, 0.9, 0.5))
	_pose(Vector2(320, 62), Vector2(mouth, 0.3 * mouth))
	draw_circle(Vector2.ZERO, 134.0, Color("f4f8e8"))
	_rest()
	draw_colored_polygon(PackedVector2Array([Vector2(320 - 134 * mouth, 62), Vector2(320 + 134 * mouth, 62), Vector2(470, 420), Vector2(170, 420)]), Color(1.0, 1.0, 0.86, 0.2 * (1.0 - 0.5 * deep)))
	# Rüzgâr çizgileri ve onlarla uçuşan kâğıtlar.
	for i in 46:
		var x := fmod(i * 97.3, 720.0) - 40.0
		var y := fposmod(i * 61.0 - _t * (900.0 + 40.0 * (i % 9)), 560.0) - 100.0
		draw_line(Vector2(x, y), Vector2(x + (320 - x) * 0.05, y - 60 - i % 5 * 14), Color(0.8, 0.9, 1.0, 0.3), 1.2 + 0.5 * (i % 3))
	for i in 16:
		var near := 0.4 + 0.25 * (i % 4)
		var y := fposmod(i * 83.0 - _t * 420.0 * near, 520.0) - 80.0
		_put("s_burusuk", Vector2(fmod(i * 143.0, 660.0) + 14.0 * sin(_t * 3.0 + i), y), near, _t * (2.0 + i % 3) + i, false, Color(0.8, 0.85, 1.0))
	for i in 5:
		_put("bit:kork", Vector2([150, 210, 456, 520, 398][i], [230, 120, 130, 250, 316][i]) + Vector2(9.0 * sin(_t * 2.4 + i), 12.0 * cos(_t * 2.0 + i * 2.0)), [0.7, 0.45, 0.5, 0.8, 0.4][i], _t * (1.4 if i % 2 else -1.8) + i)
	_put("a_disket:dus", Vector2(320, 262) + Vector2(10.0 * sin(_t * 1.9), 8.0 * sin(_t * 2.6)), 1.55, 0.3 * sin(_t * 1.6))
	RetroUI.draw_bubble(self, Vector2(384, 110), "AAAAAAAA" + "A".repeat(int(_t * 5.0) % 6))


# Kutunun dibi: silinen dosyaların kaynadığı evren. Tepede kapağın ışığı ve önünde oturan dev.
func _draw_dip() -> void:
	var on := _ease(0.0, _length * 0.9)
	var a := Vector2(260, 204)
	var b := Vector2(326, 178)
	_look(a, 1.3, b, 1.04, on, 0.6)
	_put("a_dip")
	# Kapağın aralığı.
	_glow(Vector2(330, 80), 250.0, Color(0.95, 0.86, 1.0, 0.45))
	_pose(Vector2(330, 74), Vector2(1.0, 0.17))
	draw_circle(Vector2.ZERO, 150.0, Color("f7eeff"))
	draw_circle(Vector2(0, -26), 146.0, Color("120d1e"))
	_rest()
	_put("a_dev", Vector2(330, 90), 0.62)
	var stare := _part(3.5, 3.9) * (0.1 if fmod(_t, 2.3) < 0.1 else 1.0)
	for side: int in [-1, 1]:
		var eye := Vector2(330 + side * 12, 85)
		_glow(eye, 34.0, Color(0.9, 0.3, 1.0, 0.7 * stare))
		_pose(eye, Vector2(1.0, stare))
		draw_circle(Vector2.ZERO, 3.6, Color("ffd8ff"))
		_rest()
	_glow(Vector2(330, 320), 340.0, Color(0.5, 1.0, 0.45, 0.3), 0.3)
	# Kaynayan dosya çorbası.
	for i in 34:
		var age := fmod(_t * (0.5 + 0.05 * (i % 5)) + i * 0.277, 1.0)
		var spot := Vector2(-20 + (i * 131) % 700, 306 + (i * 23) % 42 - 74.0 * age)
		var size := (3.0 + i % 4 * 2.0) * (0.4 + age)
		draw_circle(spot, size, Color(0.55, 0.95, 0.5, 0.42 * (1.0 - age)))
		draw_arc(spot, size, 0.0, TAU, 12, Color(0.85, 1.0, 0.75, 0.6 * (1.0 - age)), 1.2)
	_digits(Vector2(330, 280), Vector2(700, 60), fmod(_t * 0.3, 1.0), 30, Color("9cf09a"))
	_look(a, 1.3, b, 1.04, on, 1.25)
	_put("s_yigin", Vector2(0, -8))
	for i in 3:
		_louse("kork", Vector2([256, 420, 214][i], [318, 320, 326][i]), 0.42, 0.0, Color(0.6, 0.55, 0.7))
	_put("a_disket:sirt", Vector2(330, 316), 0.9, 0.0, false, Color(0.72, 0.72, 0.86))


# Bandını bağlar: bakışı değişir.
func _draw_yukari() -> void:
	var tied := _t > 2.0
	if _t > 1.94 and _t < 2.06:
		_impact(Vector2(-60, 250), Vector2(700, 70), Vector2(320, 170))
		_put("a_yuz:kararli", Vector2(320, 176), 1.15, 0.0, false, Color(0.03, 0.02, 0.04))
		return
	var punch := pow(maxf(0.0, 1.0 - (_t - 2.0) * 4.0), 2.0) if tied else 0.0
	_look(Vector2(320, 180), 1.0, Vector2(320, 168), 1.1, _ease(0.0, _length))
	_sky(Color("16233e") if tied else Color("0a0f1e"), Color("05070f"))
	_glow(Vector2(320, -20), 380.0, Color(0.9, 0.95, 1.0, 0.5 if tied else 0.28))
	if tied:
		draw_circle(Vector2(320, 172), 176.0 + 30.0 * punch, Color("23407c"))
		draw_circle(Vector2(332, 162), 146.0 + 24.0 * punch, Color("3f74d6"))
		_speed(Vector2(320, 170), 182.0, Color(0.7, 0.86, 1.0, 0.24), 46)
	else:
		draw_colored_polygon(PackedVector2Array([Vector2(270, -60), Vector2(370, -60), Vector2(470, 400), Vector2(170, 400)]), Color(0.9, 0.95, 1.0, 0.13))
	var shiver := Vector2(randf_range(-6, 6), randf_range(-4, 4)) * punch
	_put("a_yuz:kararli" if tied else "a_yuz:acik", Vector2(320, 190 - 3.0 * sin(_t * 1.6)) + shiver, 1.12 + 0.3 * punch, 0.0, false, Color.WHITE if tied else Color(0.62, 0.68, 0.86))
	_motes(26, Color(0.85, 0.92, 1.0, 0.7), -18.0)


# ---------------------------------------------------------------- 2 -> 3: kapak

# Dev dağılır, kapak yana kayar, ışık kulenin tepesine düşer.
func _draw_aralik() -> void:
	var open := _ease(1.7, 4.4)
	_look(Vector2(320, 120), 1.2, Vector2(320, 190), 1.0, _ease(0.6, 4.0))
	_put("s_cukur", Vector2.ZERO, 1.0, 0.0, false, Color(0.4, 0.46, 0.7).lerp(Color.WHITE, open))
	_glow(Vector2(320, 60), 330.0, Color(1.0, 0.97, 0.85, 0.75 * open))
	_pose(Vector2(320, 58), Vector2(1.0, 0.2))
	draw_circle(Vector2.ZERO, 134.0, Color("fdf9e4"))
	draw_circle(Vector2(290.0 * open + 6.0, 0), 140.0, Color("070a14"))
	_rest()
	if open > 0.01:
		draw_colored_polygon(PackedVector2Array([Vector2(190, 60), Vector2(190 + 256 * open, 60), Vector2(190 + 400 * open, 420), Vector2(60, 420)]), Color(1.0, 0.98, 0.84, 0.3))
	var gone := _part(0.3, 1.7)
	if gone < 1.0:
		_halve("a_dev", Vector2(320, 74), 0.85, maxf(0.01, gone))
	_digits(Vector2(320, 100), Vector2(230, 90), _part(0.3, 2.6), 60, Color("e6b0ff"))
	# Kule: üst üste yapışmış hurda.
	var tone := Color("141a2c").lerp(Color("39435e"), open)
	for i in 9:
		var y := 372.0 - i * 21.0
		var wide := 34.0 + 9.0 * sin(i * 2.7)
		var lean := 4.0 * sin(i * 1.9)
		draw_rect(Rect2(320 - wide + lean, y - 21, wide * 2.0, 21), tone.darkened(0.25 * (i % 2)))
		draw_rect(Rect2(320 - wide + lean, y - 21, wide * 2.0, 21), INKED, false, 2.6)
		draw_line(Vector2(320 - wide + lean + 3, y - 19), Vector2(320 + wide + lean - 3, y - 19), Color(1.0, 0.97, 0.8, 0.7 * open), 2.0)
	_put("a_disket:arka", Vector2(322, 184), 0.86, 0.0, false, Color(0.34, 0.38, 0.6).lerp(Color.WHITE, open))
	_motes(34, Color(1.0, 0.98, 0.84, 0.8 * open), 26.0)


# Kutunun kenarından ilk bakış.
func _draw_pencereler() -> void:
	var a := Vector2(320, 170)
	var b := Vector2(338, 160)
	_look(a, 1.0, b, 1.12, _ease(0.0, _length), 0.5)
	_put("s_masaustu")
	_glow(Vector2(480, 40), 260.0, Color(1.0, 0.98, 0.8, 0.45))
	_look(a, 1.0, b, 1.12, _ease(0.0, _length))
	var who := ["w2_karides", "w2_kopekbaligi", "w2_makarna"]
	for i in 3:
		var pop := _ease(0.3 + i * 0.45, 0.6 + i * 0.45)
		if pop <= 0.0:
			continue
		var at := Vector2([176, 338, 500][i], [146, 108, 160][i] + 3.0 * sin(_t * 1.3 + i))
		var zoom: float = [1.0, 1.16, 1.0][i] * pop
		_glow(at, 130.0, Color(1.0, 0.7, 0.35, 0.4 * pop))
		_put("a_pencere", at, zoom)
		_pose(at + Vector2(0, 8.0 * zoom - 2.5 * absf(sin(_t * 3.0 + i))), Vector2.ONE, 0.05 * sin(_t * 2.0 + i))
		CastArt.stamp(self, who[i], int(_t * 4.0 + i) % 2, 0, (1.15 if i == 1 else 0.62) * zoom)
		_rest()
		RetroUI.draw_bubble(self, at + Vector2(16, -44) * zoom, ["Kendi ellerimle yaptım.", "Oh be.", "Bir tabak daha."][i] if _t > 2.2 + i * 0.7 else "")
	_look(a, 1.0, b, 1.12, _ease(0.0, _length), 1.5)
	var peek := 34.0 * (1.0 - _ease(0.5, 1.4))
	_put("a_disket:arka", Vector2(320, 386 + peek), 1.6, 0.0, false, Color(0.4, 0.42, 0.6))
	_put("a_agiz", Vector2(0, 10))
	for side: int in [-1, 1]:
		_put("a_el", Vector2(320 + side * 104, 286 + peek * 0.4), 1.2, 0.0, side < 0, Color(0.8, 0.82, 0.95))


# Kendi kedisi duvar kâğıdı olmuş.
func _draw_duvar() -> void:
	_look(Vector2(320, 140), 1.35, Vector2(320, 180), 1.0, _ease(0.3, 2.6))
	_sky(Color("f6ecd4"), Color("e3cfa6"))
	for i in 14:
		draw_line(Vector2(-60, 20 + i * 26), Vector2(700, 20 + i * 26), Color(0.5, 0.62, 0.8, 0.25), 1.2)
	_glow(Vector2(320, 150), 330.0, Color(1.0, 1.0, 0.95, 0.6))
	_pose(Vector2(312, 158), Vector2.ONE * 1.36)
	_cat(_part(0.3, 1.9), Color("3c3a48"))
	_rest()
	# Başkasının imzası ve beğenileri.
	if _t > 2.6:
		var slam := 1.0 + 1.6 * pow(maxf(0.0, 1.0 - (_t - 2.6) * 6.0), 2.0)
		_pose(Vector2(490, 268), Vector2.ONE * slam, -0.08)
		draw_rect(Rect2(-104, -20, 208, 36), Color(BLOOD, 0.95), false, 3.6)
		_center("ÇİZEN: ANA MODEL", 6, -104, 208, 17, BLOOD)
		_rest()
		var likes := int(4100000.0 * pow(_part(2.9, 5.2), 2.0))
		var heart := Vector2(66, 72)
		_pose(heart, Vector2.ONE * (1.0 + 0.12 * absf(sin(_t * 9.0))))
		draw_circle(Vector2(-5, -3), 6.4, BLOOD)
		draw_circle(Vector2(5, -3), 6.4, BLOOD)
		draw_colored_polygon(PackedVector2Array([Vector2(-11, 0), Vector2(11, 0), Vector2(0, 13)]), BLOOD)
		_rest()
		draw_string(RetroUI.TITLE_FONT, heart + Vector2(20, 7), _dots(likes), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, INKED)
	_look(Vector2(320, 140), 1.35, Vector2(320, 180), 1.0, _ease(0.3, 2.6), 1.2)
	_put("a_disket:arka", Vector2(196, 346), 1.15, 0.0, false, Color(0.16, 0.16, 0.26))


func _dots(value: int) -> String:
	var text := str(value)
	for at in range(text.length() - 3, 0, -3):
		text = text.insert(at, ".")
	return text


# Üç kısa plan: poşet pelerin olur, sürgü yüzüne iner, imleç bıçak olur.
func _draw_kusan() -> void:
	draw_rect(Rect2(-200, -200, 1040, 800), Color("0a0d18"))
	var step := 0 if _t < 1.4 else (1 if _t < 2.9 else 2)
	var on: float = _t - [0.0, 1.4, 2.9][step]
	var punch := pow(maxf(0.0, 1.0 - on * 5.0), 2.0)
	_camera = Transform2D(0.0, Vector2.ONE * (1.0 + 0.12 * punch + 0.03 * on), 0.0, Vector2(320, 180) * -(0.12 * punch + 0.03 * on) + Vector2(randf_range(-5, 5), randf_range(-4, 4)) * punch)
	_rest()
	draw_circle(Vector2(320, 176), 172.0, Color("2a2144"))
	draw_circle(Vector2(332, 166), 142.0, Color("5a4488"))
	_speed(Vector2(320, 176), 176.0, Color(0.8, 0.74, 1.0, 0.24), 44)
	match step:
		0:
			var throw := 1.0 - pow(1.0 - minf(1.0, on * 1.6), 3.0)
			_put("a_pelerin:dur", Vector2(lerpf(640.0, 400.0, throw), 372), 2.7, lerpf(-0.9, 0.0, throw) + 0.03 * sin(_t * 9.0), false, Color.WHITE, Vector2(1.0 + 0.06 * sin(_t * 11.0), 1.0))
			_put("a_disket:arka", Vector2(400, 372), 2.4)
			for i in 14:
				var fly := fposmod(i * 47.0 + _t * 420.0, 760.0)
				_pose(Vector2(660 - fly, 80 + (i * 53) % 220), Vector2.ONE, _t * 6.0 + i)
				draw_colored_polygon(PackedVector2Array([Vector2(-9, -3), Vector2(2, -7), Vector2(10, 2), Vector2(-3, 6)]), Color("8d7fb8"))
			_rest()
		1:
			# Metal sürgü iner: ŞLAK.
			var drop := pow(clampf(on / 0.32, 0.0, 1.0), 2.0)
			var face := Vector2(320, 190)
			if drop < 1.0:
				_put("a_yuz:kararli", face, 1.12)
				draw_rect(Rect2(218, lerpf(-120.0, 88.0, drop), 206, 100), Color("aebacd"))
				draw_rect(Rect2(218, lerpf(-120.0, 88.0, drop), 206, 100), INKED, false, 5.0)
			else:
				_put("a_yuz:siper", face, 1.12)
				var flare := maxf(0.0, 1.0 - absf(on - 0.62) * 3.2)
				for side: int in [-1, 1]:
					_glow(face + Vector2(side * 52, -30), 70.0, Color(1.0, 0.7, 0.2, 0.35 + 0.5 * flare))
					if flare > 0.02:
						draw_colored_polygon(PackedVector2Array([face + Vector2(side * 52 - 120 * flare, -30), face + Vector2(side * 52, -33), face + Vector2(side * 52 + 120 * flare, -30), face + Vector2(side * 52, -27)]), Color(1.0, 0.92, 0.6, flare))
			_flash(1.72, 0.12)
		2:
			var turn := lerpf(-2.2, 0.85, 1.0 - pow(1.0 - minf(1.0, on * 1.8), 3.0))
			for back in 3:
				_put("a_bicak", Vector2(210, 272), 2.7, turn - 0.2 * back * (1.0 - minf(1.0, on * 1.8)), false, Color(1, 1, 1, [1.0, 0.25, 0.12][back]))
			_put("a_tutus", Vector2(210, 272), 2.7, turn)
			var run := _part(3.7, 4.4)
			if run > 0.02 and run < 0.98:
				var spot := Transform2D(turn, Vector2.ONE * 2.7, 0.0, Vector2(210, 272)) * Vector2(3, lerpf(-18.0, -96.0, run))
				for i in 4:
					var ray := Vector2.from_angle(i * PI * 0.5 + 0.3) * (70.0 if i % 2 else 36.0) * sin(PI * run)
					draw_colored_polygon(PackedVector2Array([spot + ray, spot + ray.orthogonal() * 0.08, spot - ray.orthogonal() * 0.08]), Color.WHITE)


# Pencerenin kenarında çömelir; aşağıda her şeyden habersiz sloplar.
func _draw_av() -> void:
	if _t > 3.3 and _t < 3.42:
		_impact(Vector2(-60, 90), Vector2(700, 280), Vector2(250, 200))
		_hunter(Vector2(230, 292), 1.9, Color(0.03, 0.02, 0.04))
		return
	var a := Vector2(300, 190)
	var b := Vector2(330, 176)
	var on := _ease(0.0, _length)
	_look(a, 1.12, b, 1.0, on, 0.4)
	_put("s_masaustu", Vector2.ZERO, 1.0, 0.0, false, Color(0.2, 0.24, 0.5))
	_glow(Vector2(214, 130), 240.0, Color(MOON, 0.4))
	draw_circle(Vector2(214, 130), 88.0, MOON)
	draw_circle(Vector2(196, 118), 14.0, Color("a9bfe8"))
	draw_circle(Vector2(244, 150), 20.0, Color("a9bfe8"))
	_look(a, 1.12, b, 1.0, on, 0.8)
	for i in 3:
		var at := Vector2([506, 590, 446][i], [262, 190, 172][i])
		_glow(at, 90.0, Color(1.0, 0.66, 0.3, 0.45))
		var far: float = [0.62, 0.52, 0.34][i]
		_put("a_pencere", at, far)
		_pose(at + Vector2(0, 5.0 - 2.0 * absf(sin(_t * 3.0 + i))), Vector2.ONE)
		CastArt.stamp(self, ["w2_kopekbaligi", "w2_karides", "w2_makarna"][i], int(_t * 4.0 + i) % 2, 0, (1.1 if i == 0 else 0.6) * far)
		_rest()
	_look(a, 1.12, b, 1.0, on)
	_put("a_burc")
	_hunter(Vector2(250, 272), 1.3, Color.WHITE)
	_wind(Color(0.75, 0.85, 1.0, 0.26))
	if _t > 3.42:
		draw_set_transform_matrix(Transform2D.IDENTITY)
		var slam := 1.0 + 1.4 * pow(maxf(0.0, 1.0 - (_t - 3.42) * 5.0), 2.0)
		_camera = Transform2D.IDENTITY
		_slash(Vector2(150, 116), Vector2(630, 92), 22.0, 0.32, BLOOD, 0.02)
		_pose(Vector2(396, 100), Vector2.ONE * slam, -0.05)
		draw_string_outline(RetroUI.TITLE_FONT, Vector2(-240, 0), "MASAÜSTÜ AVI", HORIZONTAL_ALIGNMENT_CENTER, 480, 42, 16, INKED)
		draw_string(RetroUI.TITLE_FONT, Vector2(-240, 0), "MASAÜSTÜ AVI", HORIZONTAL_ALIGNMENT_CENTER, 480, 42, BONE)
		_rest()


# Çömelmiş avcı: pelerin rüzgârda, bıçak elinde.
func _hunter(feet: Vector2, zoom: float, tint: Color) -> void:
	_put("a_pelerin:comel", feet, zoom, 0.05 * sin(_t * 3.7), false, tint, Vector2(1.0 + 0.05 * sin(_t * 4.3), 1.0 + 0.04 * sin(_t * 5.7)))
	_put("a_bicak", feet + Vector2(59, -29) * zoom, 0.72 * zoom, 1.75 + 0.03 * sin(_t * 2.0), false, tint)
	_put("a_avci:comel", feet, zoom, 0.0, false, tint)


# ---------------------------------------------------------------- kutudan ilk çıkan

# Gece. Bir bit kapaktan fırlar, ardından pelerin ve altın tarak yükselir.
func _draw_ilk_kapak() -> void:
	var on := _ease(0.0, _length)
	var a := Vector2(320, 214)
	var b := Vector2(320, 176)
	_look(a, 1.24, b, 1.02, on, 0.4)
	_put("s_masaustu", Vector2.ZERO, 1.0, 0.0, false, Color(0.24, 0.27, 0.5))
	_glow(Vector2(320, 120), 230.0, Color(MOON, 0.45))
	draw_circle(Vector2(320, 118), 84.0, MOON)
	draw_circle(Vector2(296, 100), 13.0, Color("a9bfe8"))
	draw_circle(Vector2(352, 142), 18.0, Color("a9bfe8"))
	_look(a, 1.24, b, 1.02, on)
	_ground(300, Color("0a0c18"))
	_put("s_kutu:arka", Vector2(320, 262), 0.86, 0.0, false, Color(0.5, 0.56, 0.8))
	var fled := _part(0.5, 2.0)
	if fled > 0.0 and fled < 1.0:
		_louse("kork", Vector2(320 + 360 * fled, 250 - 190 * sin(PI * minf(1.0, fled * 0.86))), 0.6)
	var rise := _ease(2.2, 3.3)
	if rise > 0.0:
		_tekin("dur", Vector2(312, lerpf(282.0, 236.0, rise)), lerpf(0.6, 1.3, rise), 0.35 + 0.05 * sin(_t * 2.0), false, Color(0.12, 0.12, 0.2).lerp(Color.WHITE, _part(3.2, 3.7)))
	_put("s_kutu:on", Vector2(320, 262), 0.86, 0.0, false, Color(0.5, 0.56, 0.8))
	_wind(Color(0.75, 0.85, 1.0, 0.26))


# Buldok'un omzunun üstünden: tek hamle, üç çizik.
func _draw_ilk_kopek() -> void:
	var hit := 2.3
	if _t > hit and _t < hit + 0.12:
		_impact(Vector2(-60, 60), Vector2(700, 300), Vector2(320, 170))
		_tekin("kes", Vector2(210, 316), 1.9, 1.6, false, Color(0.03, 0.02, 0.04))
		return
	var after := _t >= hit
	var punch := pow(maxf(0.0, 1.0 - (_t - hit) * 2.5), 2.0) if after else 0.0
	_look(Vector2(330, 180), 1.1, Vector2(310, 176), 1.0, _ease(0.0, _length))
	_sky(Color("16203c"), Color("4a5a8a"))
	_glow(Vector2(180, 150), 240.0, Color(MOON, 0.5))
	_ground(306, Color("0a0c18"))
	_tekin("kes" if after else "dur", Vector2(170, 312), 1.5, 1.9 if after else 0.35 + 0.04 * sin(_t * 2.0))
	var shiver := Vector2(randf_range(-7, 7), randf_range(-5, 5)) * punch + Vector2(1.6 * sin(_t * 41.0) if after else 0.0, 0)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	preload("res://scripts/avci_ink.gd").portrait(self, Vector2(478 + (34.0 * _ease(hit, hit + 0.5)), 196) + shiver, 1.12, "korku" if after else "genc", _t)
	if after:
		for i in 3:
			_slash(Vector2(500 + i * 13, 70), Vector2(526 + i * 13, 214), 9.0, _part(hit, hit + 0.55), BLOOD if i == 1 else Color.WHITE, 0.03)
	_rest()


# Yüzü ve bıraktığı cümle. Sırıtmaz.
func _draw_ilk_soz() -> void:
	draw_rect(Rect2(-200, -200, 1040, 800), Color("050a18"))
	draw_circle(Vector2(176, 176), 168.0, Color("17405e"))
	draw_circle(Vector2(190, 168), 136.0, Color("2a6d92"))
	_speed(Vector2(176, 176), 172.0, Color(0.7, 0.93, 1.0, 0.16), 40)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var near := 1.0 + 0.07 * _ease(0.0, _length)
	Ink.stamp(self, "tarak:altin", Transform2D(-0.24, Vector2.ONE * 1.1, 0.0, Vector2(52, 300)), _t)
	Ink.portrait(self, Vector2(176, 172), near, "konus" if _t > 0.9 and _t < 4.2 and fmod(_t, 0.26) > 0.13 else "donuk", _t, Color.WHITE, false)
	Ink.glint(self, Vector2(176, 172), near, maxf(0.0, 1.0 - absf(_t - 4.8) * 1.6))
	var words := "\"SESİN ÇIKTIĞI GÜN, İLK KELİMEYİ BOŞA HARCAMA.\""
	draw_rect(Rect2(368, 116, 3, 126), Color("8fe9ff"))
	draw_multiline_string(RetroUI.TITLE_FONT, Vector2(384, 138), words.left(int(maxf(0.0, _t - 0.9) * 14.0)), HORIZONTAL_ALIGNMENT_LEFT, 236, 23, -1, BONE)
	draw_string(RetroUI.TITLE_FONT, Vector2(384, 262), "BİTTEKİN, MASTER OF BITS", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("8fe9ff", _part(4.4, 5.0)))
	_rest()
