class_name W3Iz
extends RefCounted
## Geçmiş omuz konumları, en yenisi başta. Çizimler geçmişe dokunmaz.
## Oyunda tuval, başsız provada aynı dikdörtgenler için bir resim verilir.

const NAMES: Dictionary[String, String] = {
	"nabiz": "Ters Nabız",
	"sapma": "Sapma Ölçer",
	"tuy": "Kara Tüy",
	"mor": "Sonsuz Mor",
	"dondu": "Sürükle Bırakamadım",
	"karinca": "Seçim Kaçtı",
	"fis": "İptal Fişi",
	"pati": "Altı Pati",
	"zip": "Sökük Arşiv",
	"paket": "Paket Kaybı",
	"uyku": "Uyku Modu",
	"imlec": "İmleç Yavruları",
}
const LINES: Dictionary[String, String] = {
	"nabiz": "Kalbim bir adım geriden geliyor. Koşunca saati geri sarıyor.",
	"sapma": "1.048596... Koştukça dünya çizgisi kayıyor. Muz hâlâ yeşil.",
	"tuy": "Arkamdan kara shinigami tüyleri ve kırmızı elma kıvılcımları dökülüyor.",
	"mor": "Kırmızı ve mavi birleşti. Arkamda sonsuz boşluk kalıyor.",
	"dondu": "Pencere yanıt vermiyor. Çarpısı bile peşimden sürükleniyor.",
	"karinca": "Kesik çizgideki karıncalar firar etti. Ctrl+D işlemiyor.",
	"fis": "Yazdırı iptal ettikçe arkamdan yeni fiş dökülüyor.",
	"pati": "Altı bacaklı kedimin izi. Duvar kâğıdından indi, peşime takıldı.",
	"zip": "Fermuar arkamdan sökülüyor. İçinden hâlâ dosya düşüyor.",
	"paket": "Giderken yarım megabayt döktüm. Kimse fark etmez.",
	"uyku": "Koşarken uyuyorum. Sabaha kadar masaüstü güncellenecek.",
	"imlec": "Çift tıkladım, yavruladılar. Şimdi sürü hâlinde geliyorlar.",
}
const INK := Color("1b1420")

var canvas: CanvasItem
var paper: Image


func _init(target: CanvasItem = null, sheet: Image = null) -> void:
	canvas = target
	paper = sheet


func draw(id: String, time: float, path: PackedVector2Array, hue := Color("7fe8ff")) -> void:
	if path.size() < 2:
		return
	match id:
		"nabiz": _pulse(time, path, hue)
		"sapma": _sapma(time, path)
		"tuy": _tuy(time, path)
		"mor": _mor(time, path)
		"dondu": dondu(self, time, path)
		"karinca": karinca(self, time, path)
		"fis": fis(self, time, path)
		"pati": pati(self, time, path)
		"zip": zip(self, time, path)
		"paket": paket(self, time, path)
		"uyku": uyku(self, time, path)
		"imlec": imlec(self, time, path)


## İki ışık şeridi arasında geriye akan kalp atışı. Dönüşte de izi omuza bağla.
func _pulse(time: float, path: PackedVector2Array, hue: Color) -> void:
	var n := path.size()
	var prev := path[0]
	var beat := fposmod(time * 1.7, 1.0)
	for i in range(1, n):
		var u := float(i) / (n - 1)
		var pulse := fposmod(u + beat, 1.0)
		var wave := -8.0 * maxf(0.0, 1.0 - absf(pulse - 0.42) * 9.0) + 6.0 * maxf(0.0, 1.0 - absf(pulse - 0.55) * 10.0)
		var normal := _fwd(path, i).orthogonal()
		var at := path[i] + normal * (wave + sin(u * 7.0 + time * 6.0) * 1.8)
		var steps := maxi(1, ceili(at.distance_to(prev)))
		var core := _fade(i, n, hue.lerp(Color.WHITE, 0.4))
		var edge := _fade(i, n, Color("a75aff"))
		for j in steps:
			var spot := prev.lerp(at, float(j) / steps)
			_box(spot - Vector2(1, 1), 4, 4, Color(edge, edge.a * 0.23))
			_box(spot, 2, 2, core)
			_box(spot + normal * (4.0 + 2.0 * sin(time * 7.0 - i)), 1, 1, edge)
		if i % 4 == 0:
			_box(at - Vector2(0, 3), 1, 7, core)
			_box(at - Vector2(2, 0), 5, 1, core)
		prev = at


## Hououin Kyouma'ya özel Nixie tüplü Sapma Ölçer izi (1.048596%).
func _sapma(time: float, path: PackedVector2Array) -> void:
	var n := path.size()
	var prev := path[0]
	var digits := [1, 0, 4, 8, 5, 9, 6]
	for i in range(1, n):
		var u := float(i) / (n - 1)
		var normal := _fwd(path, i).orthogonal()
		var sway := sin(u * 9.0 - time * 9.5) * 3.2
		var at := path[i] + normal * sway
		var glow := _fade(i, n, Color("ff9326"))
		var core := _fade(i, n, Color("ffe28a"))
		var green := _fade(i, n, Color("56f59a"))
		var steps := maxi(1, ceili(at.distance_to(prev)))
		for j in steps:
			var spot := prev.lerp(at, float(j) / steps)
			_box(spot - Vector2(1, 1), 3, 3, Color(glow, glow.a * 0.28))
			_box(spot, 1, 1, core)
			if (i + j) % 5 == 0:
				_box(spot - normal * 4.5, 1, 1, Color(green, green.a * 0.7))
		if i % 3 == 1:
			# Cam Nixie tüp kapsülü + parlayan turuncu rakam!
			var tube := at + normal * (-5.0 if i % 2 == 0 else 5.0)
			_rect_out(tube - Vector2(3, 5), 6, 9, Color("1d151b", glow.a * 0.72), Color("705a4d", glow.a * 0.65))
			_box(tube - Vector2(2, 4), 4, 7, Color(glow, glow.a * 0.18))
			var d: int = digits[(i / 3 + int(time * 3.0)) % digits.size()]
			_nixie_digit(tube - Vector2(2, 3), d, core)
		prev = at


func _nixie_digit(o: Vector2, d: int, col: Color) -> void:
	# 3x5 piksel 7-segment Nixie rakamı.
	var mask: int = [0x77, 0x24, 0x5d, 0x6d, 0x2e, 0x6b, 0x7b, 0x25, 0x7f, 0x6f][d % 10]
	if mask & 0x01: _box(o + Vector2(0, 0), 3, 1, col)
	if mask & 0x02: _box(o + Vector2(0, 0), 1, 3, col)
	if mask & 0x04: _box(o + Vector2(2, 0), 1, 3, col)
	if mask & 0x08: _box(o + Vector2(0, 2), 3, 1, col)
	if mask & 0x10: _box(o + Vector2(0, 2), 1, 3, col)
	if mask & 0x20: _box(o + Vector2(2, 2), 1, 3, col)
	if mask & 0x40: _box(o + Vector2(0, 4), 3, 1, col)


## Death Note / Ryuk izi: süzülen kara tüyler ve kızıl elma kıvılcımları.
func _tuy(time: float, path: PackedVector2Array) -> void:
	var n := path.size()
	for i in range(1, n):
		var u := float(i) / (n - 1)
		var normal := _fwd(path, i).orthogonal()
		var drift := sin(time * 4.5 + i * 1.1) * (4.0 + u * 5.0)
		var at := path[i] + normal * drift + Vector2(0, u * 4.0)
		var dark := _fade(i, n, Color("1e1c2b"))
		var rim := _fade(i, n, Color("5a5c78"))
		var red := _fade(i, n, Color("e62e3d"))
		if i % 2 == 1:
			var tilt := 1 if (i + int(time * 2.0)) % 2 == 0 else -1
			_box(at + Vector2(-2, -1), 5, 2, dark)
			_box(at + Vector2(-1, -2 * tilt), 3, 1, rim)
			_box(at + Vector2(2, tilt), 2, 1, dark)
		else:
			_box(at - Vector2(1, 1), 2, 2, red)
			_box(at, 1, 1, _fade(i, n, Color("ffe066")))


## Gojo izi: kırmızı ve mavi küreler sarmal döner, ortada mor boşluk parlar.
func _mor(time: float, path: PackedVector2Array) -> void:
	var n := path.size()
	var prev := path[0]
	for i in range(1, n):
		var u := float(i) / (n - 1)
		var normal := _fwd(path, i).orthogonal()
		var at := path[i]
		var purple := _fade(i, n, Color("a652ff"))
		var white := _fade(i, n, Color("f3e8ff"))
		var red := _fade(i, n, Color("ff3b5c"))
		var blue := _fade(i, n, Color("3ecbff"))
		var steps := maxi(1, ceili(at.distance_to(prev)))
		for j in steps:
			var spot := prev.lerp(at, float(j) / steps)
			_box(spot - Vector2(1, 1), 3, 3, Color(purple, purple.a * 0.32))
			_box(spot, 1, 1, white)
		var amp := (1.0 - u * 0.45) * 6.5
		var spin := sin(time * 9.0 - i * 0.9) * amp
		_box(at + normal * spin - Vector2(1, 1), 3, 3, red)
		_box(at - normal * spin - Vector2(1, 1), 3, 3, blue)
		if i % 3 == 0:
			_box(at - Vector2(2, 2), 4, 4, Color(purple, purple.a * 0.65))
			_box(at - Vector2(1, 1), 2, 2, white)
		prev = at


func _box(at: Vector2, w: int, h: int, color: Color) -> void:
	if w <= 0 or h <= 0 or color.a <= 0.01:
		return
	var r := Rect2i(Vector2i(at.round()), Vector2i(w, h))
	if canvas != null:
		canvas.draw_rect(Rect2(r), color)
	elif paper != null:
		r = r.intersection(Rect2i(Vector2i.ZERO, paper.get_size()))
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				paper.set_pixel(x, y, paper.get_pixel(x, y).blend(color))


## Dış çizgisi içiyle çakışmayan dikdörtgen (solan kuyrukta bulanmaz).
func _rect_out(at: Vector2, w: int, h: int, fill: Color, edge: Color) -> void:
	if w <= 0 or h <= 0:
		return
	var o := at.round()
	_box(o + Vector2(-1, -1), w + 2, 1, edge)
	_box(o + Vector2(-1, h), w + 2, 1, edge)
	_box(o + Vector2(-1, 0), 1, h, edge)
	_box(o + Vector2(w, 0), 1, h, edge)
	if fill.a > 0.01:
		_box(o, w, h, fill)


static func _fade(i: int, total: int, hue: Color) -> Color:
	var u := clampf(float(maxi(0, i - 1)) / float(maxi(1, total - 2)), 0.0, 1.0)
	return Color(hue, hue.a * (1.0 - 0.72 * u * u))


static func _fwd(path: PackedVector2Array, i: int) -> Vector2:
	var prev := maxi(0, i - 1)
	var cur := mini(path.size() - 1, maxi(1, i))
	var v := path[prev] - path[cur]
	if v.length_squared() < 0.01:
		v = path[0] - path[path.size() - 1]
	return v.normalized() if v.length_squared() > 0.01 else Vector2.RIGHT


## Çerçevenin içi yarı saydam. Donan pencereler gecikmeyle titreyip çarpıdan kapanır.
static func dondu(p: W3Iz, t: float, path: PackedVector2Array) -> void:
	var n := mini(13, path.size())
	for k in range(3, -1, -1):
		var i := 2 + k * 3
		if i >= n:
			continue
		var fwd := _fwd(path, i)
		var phase := fposmod(t * 0.95 + float(k) * 0.22 - 0.26, 1.0)
		var bh := 6
		var flash_x := false
		var jitter_x := 0.0
		if phase >= 0.34 and phase < 0.55:
			jitter_x = 1.0 if posmod(int(floorf(t * 28.0 + float(k))), 2) == 0 else -1.0
		elif phase >= 0.55 and phase < 0.72:
			var shut := (phase - 0.55) / 0.17
			bh = roundi(6.0 * (1.0 - shut))
			flash_x = shut < 0.45
		elif phase >= 0.72 and phase < 0.88:
			bh = 0
			flash_x = posmod(int(floorf(t * 14.0 + float(k))), 2) == 0
		elif phase >= 0.88:
			bh = roundi(6.0 * ((phase - 0.88) / 0.12))
		var h := 5 + (1 + bh if bh > 0 else 0)
		var bob := sin(t * 3.5 + float(k) * 1.4) * 1.6 + float(k) * 0.8
		var o := (path[i] - fwd * 4.0 + Vector2(-8.0 + jitter_x, -6.0 + bob)).round()
		var ink := _fade(i, n, INK)
		var title_hi := _fade(i, n, Color("8ce2ff"))
		var title_bg := _fade(i, n, Color("3496ff"))
		var cream := _fade(i, n, Color("f4e7cb"))
		var bevel := _fade(i, n, Color("b3966a"))
		var x_btn := _fade(i, n, Color("fff39c") if flash_x else Color("ff384c"))
		var x_mark := _fade(i, n, INK if flash_x else Color("ffffff"))
		# Dış çerçeve
		p._box(o + Vector2(-1, -1), 18, 1, ink)
		p._box(o + Vector2(-1, h), 18, 1, ink)
		p._box(o + Vector2(-1, 0), 1, h, ink)
		p._box(o + Vector2(16, 0), 1, h, ink)
		# Başlık çubuğu ve [X] düğmesi
		p._box(o, 10, 1, title_hi)
		p._box(o + Vector2(0, 1), 10, 1, title_bg)
		p._box(o + Vector2(0, 2), 2, 1, title_bg)
		p._box(o + Vector2(2, 2), 6, 1, cream)
		p._box(o + Vector2(8, 2), 2, 1, title_bg)
		p._box(o + Vector2(0, 3), 10, 2, title_bg)
		p._box(o + Vector2(10, 0), 1, 5, ink)
		p._box(o + Vector2(11, 0), 5, 5, x_btn)
		p._box(o + Vector2(12, 1), 1, 1, x_mark)
		p._box(o + Vector2(14, 1), 1, 1, x_mark)
		p._box(o + Vector2(13, 2), 1, 1, x_mark)
		p._box(o + Vector2(12, 3), 1, 1, x_mark)
		p._box(o + Vector2(14, 3), 1, 1, x_mark)
		# Açık gövde (ortası yarı saydam)
		if bh > 0:
			p._box(o + Vector2(0, 5), 16, 1, ink)
			if bh >= 3:
				p._box(o + Vector2(0, 6), 2, bh, cream)
				p._box(o + Vector2(14, 6), 1, bh, cream)
				p._box(o + Vector2(15, 6), 1, bh, bevel)
				p._box(o + Vector2(2, 6), 12, bh - 2, _fade(i, n, Color(Color("d2f4ff"), 0.22)))
				p._box(o + Vector2(2, 4 + bh), 12, 1, cream)
				p._box(o + Vector2(2, 5 + bh), 12, 1, bevel)
			else:
				p._box(o + Vector2(0, 6), 16, bh, cream)


## Seçim çizgisindeki karıncalar sıradan çıkıp sağa sola firar eder.
static func karinca(p: W3Iz, t: float, path: PackedVector2Array) -> void:
	var n := mini(13, path.size())
	if n < 3:
		return
	var step := int(floorf(t * 10.0))
	for i in range(3, n):
		var fwd := _fwd(path, i)
		var normal := fwd.orthogonal()
		var horiz := absf(fwd.x) >= absf(fwd.y)
		var dw := 4 if horiz else 2
		var dh := 2 if horiz else 4
		var ink := _fade(i, n, INK)
		var white := _fade(i, n, Color("fffef2"))
		var rim := _fade(i, n, Color("8ce8ff"))
		var ant_body := _fade(i, n, Color("ff6542"))
		var ant_hi := _fade(i, n, Color("ffe866"))
		var esc := fposmod(t * 1.6 + float(i) * 0.29, 1.0)
		var escaped_side := (1 if i % 2 == 0 else -1) if esc < 0.32 else 0
		for side: int in [-1, 1]:
			var base := path[i] + normal * (float(side) * 5.5)
			if side == escaped_side:
				var out := sin(esc / 0.32 * PI)
				var wig := sin(t * 28.0 + float(i) * 3.0) * 1.2
				var at := (base + normal * (float(side) * (2.0 + out * 5.5)) + fwd * wig).round()
				p._rect_out(at + Vector2(-2, -1), 4, 2, ant_body, ink)
				p._box(at + Vector2(-1, -1), 1, 1, ant_hi)
				p._box(at + Vector2(1, 0), 1, 1, ant_hi)
				var leg := posmod(int(floorf(t * 20.0 + float(i))), 2)
				p._box(at + Vector2(-2 + leg, -3), 1, 1, ink)
				p._box(at + Vector2(1 - leg, -3), 1, 1, ink)
				p._box(at + Vector2(-1 - leg, 2), 1, 1, ink)
				p._box(at + Vector2(leg, 2), 1, 1, ink)
			else:
				var at := (base - Vector2(float(dw) * 0.5, float(dh) * 0.5)).round()
				var is_white := posmod(i + step + (0 if side > 0 else 1), 2) == 0
				if is_white:
					p._rect_out(at, dw, dh, white, ink)
				else:
					p._rect_out(at, dw, dh, ink, rim)
	# Ön kenar ve sarı köşe tutamaçları (seçim kutusu belli olsun)
	var fwd0 := _fwd(path, 2)
	var norm0 := fwd0.orthogonal()
	var horiz0 := absf(fwd0.x) >= absf(fwd0.y)
	var ink0 := _fade(2, n, INK)
	var handle := _fade(2, n, Color("ffe866"))
	var bar_w := 2 if horiz0 else 4
	var bar_h := 4 if horiz0 else 2
	var mid := (path[2] - fwd0 * 1.0 - Vector2(float(bar_w) * 0.5, float(bar_h) * 0.5)).round()
	p._rect_out(mid, bar_w, bar_h, _fade(2, n, Color("fffef2")), ink0)
	for side: int in [-1, 1]:
		var c := path[2] - fwd0 * 1.0 + norm0 * (float(side) * 5.5) - Vector2(1.5, 1.5)
		p._rect_out(c, 3, 3, handle, ink0)
	if n >= 6:
		var last := n - 1
		var norm_end := _fwd(path, last).orthogonal()
		var ink_end := _fade(last, n, INK)
		var h_end := _fade(last, n, Color("ffe866"))
		for side: int in [-1, 1]:
			var ce := path[last] + norm_end * (float(side) * 5.5) - Vector2(1.0, 1.0)
			p._rect_out(ce, 2, 2, h_end, ink_end)


## Termal iptal fişleri basılıp dalgalanarak dökülür, kırmızı iptal damgası vurulur.
static func fis(p: W3Iz, t: float, path: PackedVector2Array) -> void:
	var n := mini(13, path.size())
	for k in range(3, -1, -1):
		var i := 2 + k * 3
		if i >= n:
			continue
		var fwd := _fwd(path, i)
		var feed := -floorf(fposmod(t * 7.0, 3.0))
		var sway := sin(t * 5.2 + float(k) * 1.7) * (2.5 + float(k) * 1.1)
		var drop := float(k) * 2.2 + absf(cos(t * 2.6 + float(k) * 1.3)) * 2.2
		var s := 0 if k == 0 else roundi(cos(t * 5.2 + float(k) * 1.7))
		var o := (path[i] - fwd * 3.0 + Vector2(-5.0 + (0.0 if k == 0 else sway), -6.0 + (feed if k == 0 else drop))).round()
		var sp := fposmod(t * 1.5 - float(k) * 0.24, 1.0)
		var stamp_flash := sp >= 0.18 and sp < 0.28
		var stamped := sp >= 0.18
		var ink := _fade(i, n, INK)
		var paper_c := _fade(i, n, Color("fff4d4"))
		var paper_hi := _fade(i, n, Color("ffffff"))
		var paper_sh := _fade(i, n, Color("dcc698"))
		var text_c := _fade(i, n, Color("564c68"))
		var red_c := _fade(i, n, Color("ffb5c2") if stamp_flash else Color("ff3555"))
		# Üst yarı (s kadar kayarak salınır)
		p._box(o + Vector2(s - 1, -1), 12, 1, ink)
		p._box(o + Vector2(s - 1, 0), 1, 6, ink)
		p._box(o + Vector2(s + 10, 0), 1, 6, ink)
		p._box(o + Vector2(s, 0), 10, 1, paper_hi)
		p._box(o + Vector2(s, 1), 10, 5, paper_c)
		p._box(o + Vector2(s + 2, 2), 6, 1, text_c)
		p._box(o + Vector2(s + 2, 4), 4, 1, text_c)
		p._box(o + Vector2(s + 7, 4), 1, 1, text_c)
		# Alt yarı + tırtıklı yırtık kenar
		p._box(o + Vector2(-1, 6), 1, 5, ink)
		p._box(o + Vector2(10, 6), 1, 5, ink)
		if stamped:
			p._box(o + Vector2(0, 6), 10, 1, paper_hi if stamp_flash else paper_c)
			p._box(o + Vector2(0, 7), 1, 2, paper_c)
			p._box(o + Vector2(1, 7), 8, 2, red_c)
			p._box(o + Vector2(9, 7), 1, 2, paper_c)
			p._box(o + Vector2(0, 9), 10, 1, paper_c)
		else:
			p._box(o + Vector2(0, 6), 10, 4, paper_c)
			p._box(o + Vector2(2, 7), 5, 1, text_c)
		p._box(o + Vector2(0, 10), 2, 1, paper_sh)
		p._box(o + Vector2(2, 10), 1, 1, ink)
		p._box(o + Vector2(3, 10), 4, 1, paper_sh)
		p._box(o + Vector2(7, 10), 1, 1, ink)
		p._box(o + Vector2(8, 10), 2, 1, paper_sh)
		p._box(o + Vector2(0, 11), 2, 1, ink)
		p._box(o + Vector2(3, 11), 4, 1, ink)
		p._box(o + Vector2(8, 11), 2, 1, ink)


## Altı kedi patisi sırayla ezilip toz çıkararak basar.
static func pati(p: W3Iz, t: float, path: PackedVector2Array) -> void:
	var n := mini(13, path.size())
	for k in range(5, -1, -1):
		var i := 1 + k * 2
		if i >= n:
			continue
		var fwd := _fwd(path, i)
		var normal := fwd.orthogonal()
		var row := -1.0 if k % 2 == 0 else 1.0
		var beat := fposmod(t * 6.5 + 0.35 - float(k) * 0.55, 3.0)
		var stomp := sin(beat / 0.72 * PI) if beat < 0.72 else 0.0
		var lift := -1.5 * sin((beat - 0.72) / 0.55 * PI) if (beat >= 0.72 and beat < 1.27) else 0.0
		var o := (path[i] - fwd * 4.0 + normal * (row * 5.2) + Vector2(0.0, stomp * 1.8 + lift)).round()
		var s := 1 if stomp > 0.45 else 0
		var ink := _fade(i, n, INK)
		var fur := _fade(i, n, Color("ff9e3d"))
		var bean := _fade(i, n, Color("ff7597"))
		var hi := _fade(i, n, Color("ffe5b8"))
		# Üç pembe parmak yastığı
		p._rect_out(o + Vector2(-4 - s, -4), 2, 2, bean, ink)
		p._rect_out(o + Vector2(-1, -5 - s), 2, 2, bean, ink)
		p._rect_out(o + Vector2(2 + s, -4), 2, 2, bean, ink)
		# Ana pati yastığı (basarken yayılır)
		if s == 1:
			p._rect_out(o + Vector2(-4, -1), 8, 3, fur, ink)
			p._box(o + Vector2(-2, 0), 4, 2, bean)
			p._box(o + Vector2(-6, 1), 1, 1, hi)
			p._box(o + Vector2(5, 1), 1, 1, hi)
		else:
			p._rect_out(o + Vector2(-3, -1), 6, 4, fur, ink)
			p._box(o + Vector2(-2, 0), 4, 2, bean)
			p._box(o + Vector2(-2, -1), 2, 1, hi)


## Altın fermuar sökülür, sürgüsü sallanır, açılan yerden minik dosyalar dökülür.
static func zip(p: W3Iz, t: float, path: PackedVector2Array) -> void:
	var n := mini(13, path.size())
	if n < 3:
		return
	var split_f := 4.5 + sin(t * 4.5) * 0.7
	var slider_i := clampi(roundi(split_f), 2, n - 1)
	# Sökülen yerden düşen minik dosyalar
	if n > slider_i + 1:
		var file_hues: Array[Color] = [Color("5ce6ff"), Color("94ea56"), Color("ff758f")]
		for k in 3:
			var a := fposmod(t * 1.35 + float(k) * 0.33, 1.0)
			var fi := clampf(float(slider_i) + a * float(n - 1 - slider_i), float(slider_i), float(n - 1))
			var i0 := floori(fi)
			var i1 := mini(n - 1, i0 + 1)
			var spot := path[i0].lerp(path[i1], fi - float(i0))
			var fo := (spot + Vector2(sin(t * 5.0 + float(k) * 2.1) * 2.0 - 2.5, a * a * 11.0 - 2.0)).round()
			var fink := _fade(i0, n, INK)
			p._rect_out(fo, 5, 6, _fade(i0, n, file_hues[k]), fink)
			p._box(fo + Vector2(3, 0), 2, 2, _fade(i0, n, Color("ffffff")))
			p._box(fo + Vector2(1, 3), 3, 1, fink)
	# Fermuar dişleri (önde kapalı, sürgüden sonra Y gibi açılır)
	for i in range(2, n):
		var fwd := _fwd(path, i)
		var normal := fwd.orthogonal()
		var ink := _fade(i, n, INK)
		var gold := _fade(i, n, Color("ffd63a"))
		var hi := _fade(i, n, Color("fff7be"))
		if i <= slider_i:
			var sgn := 1.0 if i % 2 == 0 else -1.0
			var to := (path[i] + normal * (sgn * 1.6) - Vector2(1.5, 1.5)).round()
			p._rect_out(to, 3, 3, gold, ink)
			p._box(to, 2, 1, hi)
		else:
			var gap := minf(11.5, 2.4 + float(i - slider_i) * 1.45)
			for side: float in [-1.0, 1.0]:
				var to := (path[i] + normal * (side * gap) + fwd * (side * 0.8) - Vector2(1.5, 1.0)).round()
				p._rect_out(to, 3, 2, gold, ink)
				p._box(to, 2, 1, hi)
	# Metal fermuar sürgüsü ve sallanan tutamaç
	var sfwd := _fwd(path, slider_i)
	var so := (path[slider_i] - Vector2(2.5, 2.5)).round()
	var sink := _fade(slider_i, n, INK)
	p._rect_out(so, 5, 5, _fade(slider_i, n, Color("e8f0ff")), sink)
	p._box(so + Vector2(1, 1), 3, 1, _fade(slider_i, n, Color("ffffff")))
	var swing := roundf(sin(t * 11.0) * 2.0)
	var tab := (so + Vector2(1.0 + swing, 6.0) - sfwd * 1.0).round()
	p._rect_out(tab, 3, 5, _fade(slider_i, n, Color("ffcf33")), sink)
	p._box(tab + Vector2(1, 2), 1, 2, sink)


## Sağlam yeşil paketler takılıp sararır, kızarıp ikiye ayrılır ve düşer.
static func paket(p: W3Iz, t: float, path: PackedVector2Array) -> void:
	var n := mini(13, path.size())
	for k in range(5, -1, -1):
		var i := 2 + k * 2
		if i >= n:
			continue
		var fwd := _fwd(path, i)
		var base := path[i] - fwd * 3.0
		var wave := fposmod(t * 1.15 + float(k) * 0.16 - 0.42, 1.0)
		var ink := _fade(i, n, INK)
		if wave < 0.42:
			var o := (base + Vector2(-4.5, -3.0 + sin(t * 5.0 + float(k)) * 1.2)).round()
			p._rect_out(o, 9, 6, _fade(i, n, Color("38f5a6")), ink)
			p._box(o, 9, 1, _fade(i, n, Color("caffea")))
			p._box(o + Vector2(1, 2), 7, 2, _fade(i, n, Color("164d3e")))
			var blink := posmod(int(floorf(t * 10.0 + float(k) * 2.0)), 3)
			p._box(o + Vector2(2 + blink * 2, 2), 2, 2, _fade(i, n, Color("ffffff")))
			p._box(o + Vector2(2 + ((blink + 1) % 3) * 2, 2), 1, 2, _fade(i, n, Color("56f2ff")))
		elif wave < 0.60:
			var jx := 2.0 if posmod(int(floorf(t * 32.0 + float(k))), 2) == 0 else -2.0
			var o := (base + Vector2(-4.5 + jx, -3.0)).round()
			p._rect_out(o, 9, 6, _fade(i, n, Color("ffbe38")), ink)
			p._box(o, 9, 1, _fade(i, n, Color("fff3b0")))
			p._box(o + Vector2(4, 1), 1, 4, ink)
			p._box(o + Vector2(2, 2), 1, 2, _fade(i, n, Color("ff3555")))
			p._box(o + Vector2(6, 2), 1, 2, _fade(i, n, Color("ff3555")))
		elif wave < 0.90:
			var d := (wave - 0.60) / 0.30
			var sep := 1.0 + d * 3.5
			var drop := d * d * 11.0
			var red := _fade(i, n, Color("ff3d6e"))
			var pink := _fade(i, n, Color("ffbdd0"))
			var lo := (base + Vector2(-4.5 - sep, -2.5 + drop)).round()
			p._rect_out(lo, 4, 5, red, ink)
			p._box(lo + Vector2(1, 1), 2, 1, pink)
			var ro := (base + Vector2(0.5 + sep, -2.5 + drop + 2.0)).round()
			p._rect_out(ro, 4, 5, red, ink)
			p._box(ro + Vector2(1, 2), 2, 1, pink)
			p._rect_out(base + Vector2(-1.0, -2.0), 2, 2, pink, ink)
		else:
			var o := (base + Vector2(-4.5, -3.0)).round()
			var miss := _fade(i, n, Color("ff5c86"))
			p._box(o + Vector2(-1, -1), 3, 1, ink)
			p._box(o + Vector2(-1, 0), 1, 2, ink)
			p._box(o, 2, 1, miss)
			p._box(o + Vector2(0, 1), 1, 1, miss)
			p._box(o + Vector2(7, -1), 3, 1, ink)
			p._box(o + Vector2(9, 0), 1, 2, ink)
			p._box(o + Vector2(7, 0), 2, 1, miss)
			p._box(o + Vector2(8, 1), 1, 1, miss)
			p._box(o + Vector2(-1, 6), 3, 1, ink)
			p._box(o + Vector2(-1, 4), 1, 2, ink)
			p._box(o + Vector2(0, 5), 2, 1, miss)
			p._box(o + Vector2(0, 4), 1, 1, miss)
			p._box(o + Vector2(7, 6), 3, 1, ink)
			p._box(o + Vector2(9, 4), 1, 2, ink)
			p._box(o + Vector2(7, 5), 2, 1, miss)
			p._box(o + Vector2(8, 4), 1, 1, miss)


func _draw_z(at: Vector2, sz: int, dw: int, fill: Color, shine: Color, edge: Color) -> void:
	var o := at.round()
	_box(o + Vector2(-1, -1), sz + 2, 1, edge)
	_box(o + Vector2(-1, 0), 1, 2, edge)
	_box(o + Vector2(sz, 0), 1, 2, edge)
	_box(o, sz, 1, shine)
	_box(o + Vector2(0, 1), sz, 1, fill)
	for y in range(2, sz - 2):
		var dx := sz - dw + 1 - y
		if y == 2 or y == sz - 3:
			_box(o + Vector2(-1, y), dx + 1, 1, edge)
			_box(o + Vector2(dx + dw, y), sz - dx - dw + 1, 1, edge)
		else:
			_box(o + Vector2(dx - 1, y), 1, 1, edge)
			_box(o + Vector2(dx + dw, y), 1, 1, edge)
		_box(o + Vector2(dx, y), dw, 1, fill)
	_box(o + Vector2(-1, sz - 2), 1, 2, edge)
	_box(o + Vector2(sz, sz - 2), 1, 2, edge)
	_box(o + Vector2(0, sz - 2), sz, 2, fill)
	_box(o + Vector2(-1, sz), sz + 2, 1, edge)


## Horultuyla şişen kalın Z harfleri ve şişip sönen uyku balonları yukarı süzülür.
static func uyku(p: W3Iz, t: float, path: PackedVector2Array) -> void:
	var n := mini(13, path.size())
	# Uyku balonları
	for b in 2:
		var bi := 4 + b * 4
		if bi >= n:
			continue
		var bfwd := _fwd(path, bi)
		var bsz := 4 if sin(t * 4.2 + float(b) * 2.5) > 0.0 else 3
		var bo := (path[bi] - bfwd * 2.0 + Vector2(sin(t * 3.0 + float(b)) * 2.0 - float(bsz) * 0.5, 4.0 - float(b) * 3.0)).round()
		p._rect_out(bo, bsz, bsz, _fade(bi, n, Color("8eeeff")), _fade(bi, n, INK))
		p._box(bo, 1, 1, _fade(bi, n, Color("ffffff")))
	# Büyüyerek yükselen Z harfleri
	var sizes: Array[int] = [7, 9, 11]
	var widths: Array[int] = [2, 2, 3]
	for k in range(2, -1, -1):
		var i := 2 + k * 4
		if i >= n:
			continue
		var fwd := _fwd(path, i)
		var snore := sin(t * 4.0 - float(k) * 1.2)
		var puff := snore > 0.55
		var tier := mini(2, k + (1 if puff else 0))
		var sz := sizes[tier]
		var dw := widths[tier]
		var sway := cos(t * 2.8 + float(k) * 1.9) * 2.5
		var rise := -float(k) * 2.8 - 1.5 + sin(t * 3.4 - float(k) * 1.4) * 2.2
		var at := path[i] - fwd * 3.0 + Vector2(-float(sz) * 0.5 + sway, -float(sz) * 0.5 + rise)
		var fill := _fade(i, n, Color("d8aaff") if puff else Color("b87aff"))
		var shine := _fade(i, n, Color("ffffff") if puff else Color("f2e4ff"))
		p._draw_z(at, sz, dw, fill, shine, _fade(i, n, INK))


func _cspan(o: Vector2, flip_x: bool, x: int, y: int, w: int, color: Color) -> void:
	var rx := (8 - x - w) if flip_x else x
	_box(o + Vector2(rx, y), w, 1, color)


func _draw_cursor(at: Vector2, flip_x: bool, fill: Color, shade: Color, edge: Color) -> void:
	var o := at.round()
	_cspan(o, flip_x, 0, 0, 2, edge)
	_cspan(o, flip_x, 0, 1, 1, edge)
	_cspan(o, flip_x, 1, 1, 1, fill)
	_cspan(o, flip_x, 2, 1, 1, edge)
	_cspan(o, flip_x, 0, 2, 1, edge)
	_cspan(o, flip_x, 1, 2, 2, fill)
	_cspan(o, flip_x, 3, 2, 1, edge)
	_cspan(o, flip_x, 0, 3, 1, edge)
	_cspan(o, flip_x, 1, 3, 3, fill)
	_cspan(o, flip_x, 4, 3, 1, edge)
	_cspan(o, flip_x, 0, 4, 1, edge)
	_cspan(o, flip_x, 1, 4, 4, fill)
	_cspan(o, flip_x, 5, 4, 1, edge)
	_cspan(o, flip_x, 0, 5, 1, edge)
	_cspan(o, flip_x, 1, 5, 4, fill)
	_cspan(o, flip_x, 5, 5, 1, shade)
	_cspan(o, flip_x, 6, 5, 1, edge)
	_cspan(o, flip_x, 0, 6, 1, edge)
	_cspan(o, flip_x, 1, 6, 2, fill)
	_cspan(o, flip_x, 3, 6, 4, shade)
	_cspan(o, flip_x, 7, 6, 1, edge)
	_cspan(o, flip_x, 0, 7, 1, edge)
	_cspan(o, flip_x, 1, 7, 1, fill)
	_cspan(o, flip_x, 2, 7, 1, edge)
	_cspan(o, flip_x, 3, 7, 1, fill)
	_cspan(o, flip_x, 4, 7, 1, shade)
	_cspan(o, flip_x, 5, 7, 3, edge)
	_cspan(o, flip_x, 0, 8, 2, edge)
	_cspan(o, flip_x, 3, 8, 1, edge)
	_cspan(o, flip_x, 4, 8, 1, fill)
	_cspan(o, flip_x, 5, 8, 1, shade)
	_cspan(o, flip_x, 6, 8, 1, edge)
	_cspan(o, flip_x, 4, 9, 1, edge)
	_cspan(o, flip_x, 5, 9, 1, fill)
	_cspan(o, flip_x, 6, 9, 1, shade)
	_cspan(o, flip_x, 7, 9, 1, edge)
	_cspan(o, flip_x, 5, 10, 3, edge)


## İmleç yavruları geride tökezleyip düşer, zıplayarak yetişir ve çift tıklar.
static func imlec(p: W3Iz, t: float, path: PackedVector2Array) -> void:
	var n := mini(13, path.size())
	for k in range(3, -1, -1):
		var i := 2 + k * 3
		if i >= n:
			continue
		var fwd := _fwd(path, i)
		var flip_x := fwd.x >= 0.0
		var cyc := fposmod(t * 2.1 - float(k) * 0.27, 1.0)
		var lag := 0.0
		var dy := 0.0
		if cyc < 0.45:
			var u := cyc / 0.45
			lag = u * 5.5
			dy = u * u * 7.0
		elif cyc < 0.85:
			var u := (cyc - 0.45) / 0.40
			lag = (1.0 - u) * 5.5 - u * 1.2
			dy = (1.0 - u) * 7.0 - sin(u * PI) * 8.0
		else:
			var u := (cyc - 0.85) / 0.15
			lag = -1.2 * (1.0 - u)
			dy = -1.5 * sin(u * PI)
		var o := (path[i] - fwd * (3.0 + lag) + Vector2(-4.0, -5.5 + dy)).round()
		var ink := _fade(i, n, INK)
		p._draw_cursor(o, flip_x, _fade(i, n, Color("ffffff")), _fade(i, n, Color("bce6ff")), ink)
		if cyc >= 0.85:
			var tip := o + Vector2(7 if flip_x else 0, 0)
			var spark := _fade(i, n, Color("ffe44d"))
			p._box(tip + Vector2(0, -4), 1, 1, ink)
			p._box(tip + Vector2(0, -3), 1, 2, spark)
			p._box(tip + Vector2(4 if flip_x else -4, 0), 1, 1, ink)
			p._box(tip + Vector2(2 if flip_x else -3, 0), 2, 1, spark)
			p._box(tip + Vector2(3 if flip_x else -3, -3), 1, 1, ink)
			p._box(tip + Vector2(2 if flip_x else -2, -2), 1, 1, spark)
