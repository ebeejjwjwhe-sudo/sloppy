extends W3Kat
## PARKUR SALONU: sekiz parkurun haritası. Her parkur yeni bir hareket verir, sıradaki onu ister. Seçilen parkurun kendisi W3Track'tedir;
## buradan alınan ucubelerin koşudaki etkisi W3Cilgin'dedir.

const NAME := "PARKUR SALONU"
const ICON := ["disket", 4, 0.6, 6]
const HOW: Array[String] = [
	"Parkur seç, koş, bitir. Her parkur sana yeni bir hareket verir.",
	"Bitirince en iyi turunu kopyaların koşar, sen yokken bile kazanır.",
	"Kopyanın kafasına basarsan zıplarsın: kopyalar senin merdivenin.",
	"Tezgâhtaki ucubeler koşunun içine olay sokar.",
]
const GOAL := 3.0
const GOAL_TEXT := "Bitirilen parkur"
const BOARD: Array[Dictionary] = [
	{"id": "odul", "name": "KUPA CİLASI", "text": "Bitirdiğin her tur ve kopyaların turu daha çok öder.", "cost": 12.0, "grow": 1.6, "most": 15, "value": 0.2, "unit": "x", "sheet": "yaldiz", "frame": 0},
	{"id": "kopya", "name": "BİR KOPYA DAHA", "text": "Bitirdiğin her parkurda bir kopya daha koşar.", "cost": 40.0, "grow": 2.0, "most": 7, "value": 1.0, "unit": "+", "base": 1.0, "sheet": "disket", "frame": 5},
	{"id": "bit", "name": "ŞİŞMAN BİT", "text": "Yoldaki bitler (ve koyunlar) daha çok öder.", "cost": 8.0, "grow": 1.6, "most": 10, "value": 0.6, "unit": "x", "sheet": "tik", "frame": 0},
	{"id": "temiz", "name": "TEMİZ TUR", "text": "Hiç düşmeden biten tur fazladan öder.", "cost": 30.0, "grow": 1.7, "most": 8, "value": 0.15, "unit": "%", "sheet": "disket", "frame": 0},
	{"id": "hava", "name": "HAVA KREDİSİ", "text": "Turda havada geçen her 10 saniye ödülü artırır.", "cost": 26.0, "grow": 1.7, "most": 8, "value": 0.08, "unit": "%", "sheet": "yarasa", "frame": 2},
	{"id": "cekim", "name": "UZUN PARMAK", "text": "Bitleri daha uzaktan toplarsın (piksel).", "cost": 18.0, "grow": 1.6, "most": 6, "value": 5.0, "unit": "+", "base": 5.0, "sheet": "alti_parmak", "frame": 0},
	{"id": "stil", "name": "STİL HAKEMİ", "text": "Zıpla, atıl, kafaya bas: D'den SLOP'a stil notu alırsın. Turdaki en iyi notun her harfi ödüle +%30.", "bad": "Durursan not düşer. Düşersen iki harf birden.", "kind": "u", "need": 1, "cost": 60.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "portre", "frame": 0},
	{"id": "kafa", "name": "KAFA VERGİSİ", "text": "Kopyaların kafası para öder. Yere basmadan sıradaki kafa daha çok öder.", "bad": "Kopyalar bunu kişisel alıyor.", "kind": "u", "need": 2, "cost": 110.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "disket", "frame": 1},
	{"id": "koyun", "name": "PARAŞÜTLÜ KOYUN", "text": "Koşarken gökten koyun yağar. Üstüne bas: zıplatır, öder. Altın olanı beş kat.", "bad": "Atlayacağın yeri kapatırlar.", "kind": "u", "need": 2, "cost": 160.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "koyun", "frame": 0},
	{"id": "dogur", "name": "DOĞURAN BİT", "text": "Bitler iki kat öder ve bazen aldığın yerde yavrular.", "bad": "Yok. Şüphelenmen normal.", "kind": "u", "need": 3, "cost": 260.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "tohum", "frame": 0},
	{"id": "kovalayan", "name": "KOVALAYAN KOPYA", "text": "Kırmızı bir kopyan 2,6 saniye arkandan aynı yoldan gelir. Turlar iki kat öder.", "bad": "Durursan yakalar ve son kayda atar.", "kind": "u", "need": 3, "cost": 380.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "disket", "frame": 7},
	{"id": "bomba", "name": "SAATLİ PAKET", "text": "Sırtında bomba taşırsın. Her kayıt noktası fitili yeniler ve ödüle +%25 ekler.", "bad": "14 saniyede kayda varamazsan patlar.", "kind": "u", "need": 4, "cost": 520.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "paket", "frame": 0},
]
const DEX: Array[Dictionary] = [
	{"id": "pist_0", "name": "Kısayol Parkuru", "text": "Kısayol denince kısa sanmıştın.", "rare": 0, "sheet": "disket", "frame": 4},
	{"id": "pist_1", "name": "Pencere Tırmanışı", "text": "Kapatmak yerine üstüne çıktın.", "rare": 1, "sheet": "tebrik", "frame": 0},
	{"id": "pist_2", "name": "Yükleniyor...", "text": "Yüzde 100 oldu. Kimse inanmadı.", "rare": 1, "sheet": "mp3", "frame": 0},
	{"id": "pist_3", "name": "Sıkıştırılmış", "text": "İki santim kısaldın. Normal.", "rare": 2, "sheet": "yarasa", "frame": 0},
	{"id": "pist_4", "name": "Altı Parmak Galerisi", "text": "El sıkıştınız. Bir parmak fazla geldi.", "rare": 2, "sheet": "alti_parmak", "frame": 0},
	{"id": "pist_5", "name": "Boş Tuval", "text": "Ressam yarın çizecekti.", "rare": 3, "sheet": "taslak", "frame": 0},
	{"id": "pist_6", "name": "Güncelleme Bandı", "text": "Yeniden başlatmadan bitirdin. Tarihte ilk.", "rare": 3, "sheet": "paket", "frame": 0},
	{"id": "pist_7", "name": "Çakışma Arenası", "text": "İki taraf da kazandığını sanıyor.", "rare": 4, "sheet": "antivirus", "frame": 0},
	{"id": "altin", "name": "Altın Madalya", "text": "Altın kaplama. Kaplama da boya.", "rare": 2, "sheet": "yaldiz", "frame": 0},
	{"id": "temiz", "name": "Düşmeyen Tur", "text": "Hiç düşmedin. Klavyen şüpheli.", "rare": 1, "sheet": "disket", "frame": 0},
	{"id": "kafa_5", "name": "Beş Kafa Üst Üste", "text": "Yere hiç basmadın. Beş kişi şikâyetçi.", "rare": 3, "sheet": "disket", "frame": 1},
	{"id": "stil_s", "name": "S Notu", "text": "Hakem ağladı. Hakem bir tablo.", "rare": 3, "sheet": "portre", "frame": 2},
	{"id": "koyun", "name": "Paraşütlü Koyun", "text": "Atlama belgesi var. Sahte.", "rare": 1, "sheet": "koyun", "frame": 0},
	{"id": "altin_koyun", "name": "Altın Paraşütçü", "text": "Birinci sınıftan atladı.", "rare": 4, "sheet": "koyun_altin", "frame": 0},
	{"id": "yakalandi", "name": "Kendine Yakalandın", "text": "Seni senden iyi tanıyordu.", "rare": 2, "sheet": "disket", "frame": 7},
	{"id": "patladi", "name": "Teslim Edilemedi", "text": "Paket adresinde patladı. Adres sendin.", "rare": 2, "sheet": "paket", "frame": 6},
	{"id": "son_saniye", "name": "Son Saniye Kuryesi", "text": "Fitil bitti, sen de bittin. Aynı anda.", "rare": 5, "sheet": "hata", "frame": 0},
	{"id": "inat", "name": "On Düşüşlü Zafer", "text": "Kötü koştun ama çok koştun.", "rare": 1, "sheet": "disket", "frame": 9},
]
const RULES: Dictionary = {
	"yercekimsiz": {"name": "KOPUK YERÇEKİMİ", "text": "Düşerken zıplamayı basılı tut: süzülürsün."},
	"yuvarla": {"name": "TEKERLEK KOPYA", "text": "Kopyalar top olup yuvarlanır, turları %35 daha hızlı biter."},
	"buyume": {"name": "BEKLEYEN BİT", "text": "Turun ne kadar geç anında alırsan bit o kadar şişman öder (x5'e kadar)."},
	"tekrar": {"name": "HAYALET TUR", "text": "Bitirdiğin tur 2,5 saniye sonra bir daha biter: ödülün %40'ı daha."},
	"bulasma": {"name": "ZİNCİR BİT", "text": "Bir bit alınca yanındakiler de sırayla gelir."},
	"kavga": {"name": "KAFA GÖZ", "text": "Kopyalar kavgalı. Kafasına bastığın cebini boşaltır."},
	"miknatis": {"name": "BİT MIKNATISI", "text": "Yakındaki bitler sana uçar."},
}
const COMBOS: Array[Dictionary] = [
	{"id": "kurye", "a": "kovalayan", "b": "bomba", "name": "KAÇAK KURYE", "text": "Kovalayan seni ilk yakaladığında paket ona patlar."},
	{"id": "sirk", "a": "stil", "b": "hava", "name": "SİRK", "text": "Havadayken stil iki kat hızlı dolar."},
	{"id": "yun", "a": "koyun", "b": "bit", "name": "YÜN YAĞMURU", "text": "Üstüne bastığın koyun beş bit saçar."},
	{"id": "merdiven", "a": "kafa", "b": "kopya", "name": "İNSAN MERDİVENİ", "text": "Bastığın her kafa turun ödülüne +%8 ekler."},
	{"id": "gosteri", "a": "stil", "b": "temiz", "name": "KUSURSUZ GÖSTERİ", "text": "S notuyla, hiç düşmeden biten tur iki kat öder."},
]
const BAKI: Dictionary = {
	"istif": {"need": "bit", "name": "KAFADA İSTİF", "text": "Aldığın bitler kafanda birikir, bitişte bir daha öder. Düşersen dağılır."},
	"hinc": {"need": "kovalayan", "name": "KOVALAYANI KOVALA", "text": "Kovalayan kopyanın kafasına inersen onu ezersin, para düşer."},
	"uyku": {"need": "kopya", "name": "UYURGEZER KOPYALAR", "text": "Kopyalar uykuda koşar, gelirleri +%60."},
	"kibir": {"need": "stil", "name": "KENDİNİ ALKIŞLA", "text": "S notuyla biten tur iki kat öder. Alkış banttan."},
	"obur": {"need": "koyun", "name": "PARAŞÜTLÜ AÇIK BÜFE", "text": "Paraşütlü koyuna değince yersin: iki kat öder, karnın doyar."},
}

const SPOTS: Array[Vector2] = [Vector2(52, 300), Vector2(132, 250), Vector2(66, 190), Vector2(150, 140), Vector2(232, 176), Vector2(306, 122), Vector2(258, 262), Vector2(352, 292)]
const PATH_TINT := Color("f7e08a")

var at := 0
var walker := Vector2.ZERO
var _hold := 0.0
var _go := -1.0
var _bot_run := 0.0


func begin() -> void:
	var p := game.progress
	at = 0
	for i in W3Tracks.LIST.size():
		if _open(i):
			at = i
			if p.laps[i] == 0:
				break
	walker = SPOTS[at]


func _open(i: int) -> bool:
	return can_move(W3Tracks.data(i).need)


func step(delta: float) -> void:
	walker = walker.lerp(SPOTS[at], 1.0 - exp(-9.0 * delta))
	if _go >= 0.0:
		_go -= delta
		if _go < 0.0:
			game.enter_lane.call_deferred(at)
		return
	_hold -= delta
	if pad.move.length() < 0.4:
		_hold = 0.0
	elif _hold <= 0.0:
		_hold = 0.24
		_walk(pad.move)
	if pad.digit > 0 and pad.digit <= SPOTS.size():
		_pick(pad.digit - 1)
	if pad.tap:
		for i in SPOTS.size():
			if pad.aim.distance_to(SPOTS[i]) < 22.0:
				if i == at:
					_start()
				else:
					_pick(i)
				return
		if START.has_point(pad.aim):
			_start()
	if pad.hop:
		_start()


# Basılan yöne en yakın durak.
func _walk(way: Vector2) -> void:
	var best := -1
	var least := INF
	for i in SPOTS.size():
		var gap := SPOTS[i] - SPOTS[at]
		if i == at or gap.normalized().dot(way.normalized()) < 0.35:
			continue
		var cost := gap.length() * (1.6 - gap.normalized().dot(way.normalized()))
		if cost < least:
			least = cost
			best = i
	if best >= 0:
		_pick(best)


func _pick(i: int) -> void:
	if i == at:
		return
	at = i
	play("odak", 1.0 + 0.05 * i)


func _start() -> void:
	if not _open(at):
		play("ret")
		shout("ÖNCE ÖNCEKİ PARKUR", RetroUI.ACCENT_RED)
		return
	play("ileri", 1.2)
	_go = 0.28


## Robot parkuru koşmaz; süresini bekler, turu yazar (gelir ölçümü için).
func bot(delta: float) -> void:
	_bot_run += delta
	var best := 0
	for i in W3Tracks.LIST.size():
		if _open(i):
			best = i
	var need: float = W3Tracks.data(best).times[0] * (1.6 if game.progress.laps[best] == 0 else 1.05)
	if _bot_run < need:
		return
	_bot_run = 0.0
	var p := game.progress
	var time: float = W3Tracks.data(best).times[0]
	var first := p.laps[best] == 0
	p.laps[best] += 1
	p.best[best] = time
	var many := 1.0 + up("hava") * 1.2 + up("temiz") * 0.4 + 0.6 * lv("stil") + lv("kovalayan") + lv("bomba")
	pay(SPOTS[best], p.lap_worth(best, W3Tracks.medal(best, time)) * many + 15.0 * (1.0 + up("bit")))
	note("pist_%d" % best)
	if first:
		feat()


# ---------------------------------------------------------------- çizim

const START := Rect2(424, 304, 196, 30)
const CARD := Rect2(410, 34, 220, 310)


func _draw() -> void:
	var move := shift()
	_draw_back(move)
	var p := game.progress
	for i in SPOTS.size() - 1:
		var from := SPOTS[i]
		var to := SPOTS[i + 1]
		var lit := p.laps[i] > 0
		var steps := int(from.distance_to(to) / 9.0)
		for k in range(2, steps - 1):
			var dot := from.lerp(to, float(k) / steps) + Vector2(0, sin(k * 0.9) * 3.0)
			draw_circle(dot + Vector2(0, 1.5), 3.2, RetroUI.INK_BLACK)
			draw_circle(dot, 2.2, PATH_TINT.lerp(Color.WHITE, 0.5 + 0.5 * sin(clock * 5.0 - k * 0.7)) if lit else RetroUI.CHIP)
	for i in SPOTS.size():
		_draw_stop(i)
	var bob := absf(sin(clock * 6.0)) * 2.0
	draw_circle(walker + Vector2(0, 0), 8.0, Color(0, 0, 0, 0.3))
	stamp("disket", 4 + int(clock * 10.0) % 6 if walker.distance_to(SPOTS[at]) > 3.0 else int(clock * 5.0) % 4, walker + Vector2(0, -24.0 - bob), 0.8, Color.WHITE, 0.0, SPOTS[at].x < walker.x - 2.0)
	_draw_card()
	if _go >= 0.0:
		draw_circle(walker, lerpf(700.0, 0.0, clampf(_go / 0.28, 0.0, 1.0)), RetroUI.INK_BLACK)


func _draw_back(move: Vector2) -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color("16324a"))
	for i in 7:
		draw_rect(Rect2(0, 22 + i * 30, 640, 30), Color("16324a").lerp(Color("4d7f8f"), i / 7.0))
	# Uzakta pencere şehri
	for i in 16:
		var h := 40.0 + 46.0 * absf(sin(i * 2.3))
		var area := Rect2(i * 44 - 12 + move.x * 0.3, 232 - h, 36, h + 130)
		draw_rect(area, Color("1d3d52"))
		draw_rect(Rect2(area.position, Vector2(36, 5)), Color("2c5a70"))
		for k in 5:
			if (i * 7 + k * 3) % 4 != 0:
				draw_rect(Rect2(area.position + Vector2(5 + (k % 2) * 14, 10 + k * 13), Vector2(9, 7)), Color("6fa8a8", 0.25 + 0.2 * sin(clock * 1.5 + i + k)))
	# Tepeler
	for layer in 3:
		var tint: Color = [Color("2f6b57"), Color("3f8a55"), Color("57a852")][layer]
		var shape: PackedVector2Array = [Vector2(0, 360)]
		for x in range(0, 661, 20):
			shape.append(Vector2(x, 236 + layer * 34 + sin(x * 0.013 * (layer + 1) + layer * 2.0) * 18.0 + move.y * layer))
		shape.append(Vector2(660, 360))
		draw_colored_polygon(shape, tint)
	for i in 34:
		var x := fmod(i * 97.0, 400.0)
		var y := 262.0 + fmod(i * 41.0, 94.0)
		draw_line(Vector2(x, y), Vector2(x + sin(clock * 1.6 + i) * 1.6, y - 5), Color("8ed454"), 1.0)


func _draw_stop(i: int) -> void:
	var p := game.progress
	var place := SPOTS[i]
	var data := W3Tracks.data(i)
	var open := _open(i)
	var tint: Color = W3Progress.pists()[i].coin_tint if open else RetroUI.CHIP
	var big := 1.0 + (0.12 + 0.05 * sin(clock * 6.0) if i == at else 0.0)
	draw_circle(place + Vector2(0, 5), 19.0 * big, Color(0, 0, 0, 0.35))
	draw_circle(place, 19.0 * big, RetroUI.INK_BLACK)
	draw_circle(place, 16.5 * big, tint.darkened(0.25))
	draw_circle(place - Vector2(0, 2), 14.0 * big, tint)
	if i == at:
		draw_arc(place, 23.0 * big, clock * 2.0, clock * 2.0 + TAU * 0.8, 24, RetroUI.STICKER, 2.0)
	if not open:
		draw_rect(Rect2(place - Vector2(6, 2), Vector2(12, 9)), RetroUI.INK_BLACK)
		draw_arc(place - Vector2(0, 3), 4.0, PI, TAU, 8, RetroUI.INK_BLACK, 2.0)
	else:
		text(place + Vector2(0, 4), str(i + 1), 13, RetroUI.TEXT_LIGHT)
		if p.laps[i] > 0:
			var medal := W3Tracks.medal(i, p.best[i])
			draw_circle(place + Vector2(14, -14), 6.5, RetroUI.INK_BLACK)
			draw_circle(place + Vector2(14, -14), 5.0, W3Tracks.MEDAL_TINTS[medal])
			# Kopyalar durağın çevresinde döner
			for k in p.copies(i):
				var turn := clock * 1.4 + k * TAU / p.copies(i)
				stamp("disket", 4 + int(clock * 12.0 + k) % 6, place + Vector2(cos(turn) * 27.0, sin(turn) * 9.0 + 6.0), 0.3, Color(0.7, 0.9, 1.0, 0.85), 0.0, sin(turn) > 0.0)
		elif fmod(clock, 0.8) < 0.5:
			text(place + Vector2(0, -24), "YENİ", 9, RetroUI.ACCENT_AMBER)
	if p.golds[i]:
		stamp("yaldiz", int(clock * 6.0) % 4, place + Vector2(-15, -14), 0.8)
	if i == at and open:
		text(place + Vector2(0, 33), data.name, 8, RetroUI.TEXT_LIGHT)


func _draw_card() -> void:
	var p := game.progress
	var data := W3Tracks.data(at)
	var open := _open(at)
	draw_rect(Rect2(CARD.position + Vector2(4, 4), CARD.size), Color(0, 0, 0, 0.35))
	box(CARD, RetroUI.PANEL_BEIGE, 2.0)
	draw_rect(Rect2(CARD.position, Vector2(CARD.size.x, 20)), RetroUI.HEADER_DARK)
	text(CARD.position + Vector2(8, 15), data.name if open else "???", 12, RetroUI.TEXT_LIGHT, false, 0)
	var x := CARD.position.x + 12.0
	var y := CARD.position.y + 36.0
	if not open:
		draw_multiline_string(BOLD, Vector2(x, y + 4), "Kilitli. Önce %d. parkuru bitir: oradan alacağın hareket burada lazım." % at, HORIZONTAL_ALIGNMENT_LEFT, 196, 10, 5, RetroUI.TEXT_DARK)
		return
	text(Vector2(x, y), str(data.file), 8, RetroUI.PENCIL, false, 0)
	var gift: Dictionary = W3Tracks.MOVES.get(data.gift, {})
	if not gift.is_empty():
		var prize := Rect2(x - 2, y + 10, 200, 48)
		var got := p.laps[at] > 0
		draw_rect(prize, RetroUI.PEN_GREEN if got else RetroUI.PEN_GOLD)
		draw_rect(prize.grow(-1.5), RetroUI.STICKER)
		text(prize.position + Vector2(8, 14), "KAZANDIN:" if got else "BİTİRİNCE KAZANIRSIN:", 8, RetroUI.PENCIL, false, 0)
		text(prize.position + Vector2(8, 27), gift.name, 11, RetroUI.PEN_GREEN if got else RetroUI.PEN_GOLD, false, 0)
		draw_string(THIN, prize.position + Vector2(8, 40), gift.text, HORIZONTAL_ALIGNMENT_LEFT, 186, 8, RetroUI.TEXT_DARK)
	y += 76.0
	for i in 3:
		var goal: String = "bitir" if i == 0 else "%d sn altı" % int(data.times[i - 1])
		var got := p.laps[at] > 0 and W3Tracks.medal(at, p.best[at]) >= i
		draw_circle(Vector2(x + 8, y - 4), 7.0, RetroUI.INK_BLACK)
		draw_circle(Vector2(x + 8, y - 4), 5.5, W3Tracks.MEDAL_TINTS[i] if got else RetroUI.BEVEL_DARK)
		text(Vector2(x + 20, y), W3Tracks.MEDALS[i], 9, RetroUI.TEXT_DARK, false, 0)
		text(Vector2(x + 70, y), goal, 9, RetroUI.PENCIL, false, 0)
		text(Vector2(x + 134, y), "%s %s" % [W3Progress.short(p.lap_worth(at, i) * p.unit(index)), room.data.coin], 9, RetroUI.PEN_GOLD, false, 0)
		y += 17.0
	y += 4.0
	var facts: Array[String] = []
	if p.laps[at] > 0:
		facts.append("En iyi turun: %.1f sn" % p.best[at])
		facts.append("%d kopya koşuyor: +%s/sn" % [p.copies(at), "%.1f" % p.copy_income(at)])
	else:
		facts.append("Henüz bitirmedin.")
	if not p.golds[at]:
		facts.append("Bir yerinde gizli altın kısayol var.")
	for words in facts:
		text(Vector2(x, y), words, 9, RetroUI.TEXT_DARK, false, 0)
		y += 14.0
	y += 4.0
	for item: Dictionary in BOARD:
		if item.get("kind", "") == "u" and has_up(item.id):
			text(Vector2(x, y), "* " + str(item.name), 8, RetroUI.PEN_RED, false, 0)
			y += 11.0
	var hover := START.has_point(pad.aim)
	box(START, RetroUI.ACCENT_GREEN.lightened(0.25) if hover else RetroUI.ACCENT_GREEN, 2.0)
	text(START.get_center() + Vector2(0, 5), "[%s] KOŞMAYA BAŞLA" % W3Lines.key_name("w3_jump"), 12, RetroUI.INK_BLACK, true, 0)
