extends W3Kat
## PARKUR SALONU: on altı parkurun haritası, dört bölüm penceresi. Sıra W3Tracks.ORDER'dır; her parkur tek yeni şey öğretir ve bir ödül verir.
## Seçilen parkurun kendisi W3Track'tedir; buradan alınan ucubelerin koşudaki etkisi W3Cilgin'dedir.
## Alttaki CEP: kazanılan .dll'lerden hangisiyle tura başlanacağı (W3Progress.pocket).

const NAME := "PARKUR SALONU"
const ICON := ["disket", 4, 0.6, 6]
const HOW: Array[String] = [
	"Parkur seç, koş, bitir. Her parkur yeni bir şey öğretir.",
	"Bitirince en iyi turunu kopyaların koşar, sen yokken bile kazanır.",
	"Kopyanın kafasına basarsan zıplarsın: kopyalar senin merdivenin.",
	"Tezgâhtaki ucubeler koşunun içine olay sokar.",
]
const COUNT := "Bitirilen parkur"
const JOBS: Array[Dictionary] = [
	{"id": "yeni", "text": "Ayrı parkur bitir", "need": 4},
	{"id": "tur", "text": "Toplam tur bitir", "need": 7},
	{"id": "temiz", "text": "Hiç düşmeden tur bitir", "need": 1},
	{"id": "kafa", "text": "Kopyanın kafasına bas", "need": 5},
	{"id": "madalya", "text": "Gümüş ya da altın al", "need": 3},
	{"id": "rekor", "text": "Kendi rekorunu kır", "need": 1},
	{"id": "altin", "text": "Gizli altın kısayolu bul", "need": 1},
]
const WILD := {"name": "SALON ÇILDIRDI", "text": "Gökten ne düşerse senin. Koyunların üstüne zıpla.", "wait": "KOŞUYA ÇIK, SALON TİTRİYOR"}
const PEEK := {"sheet": "disket", "frame": 4, "frames": 8, "zoom": 1.7, "line": "YUKARIDAKİ! Ben senin kopyanım. Seni 26 saniyede geçtim."}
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
	{"id": "pist_8", "name": "Geri Dönüşüm Kutusu", "text": "Kutuyu boşalttın. İçinde sen de vardın.", "rare": 0, "sheet": "tik", "frame": 0},
	{"id": "pist_9", "name": "Mavi Ekran", "text": "Kaçtın. Bilgisayar hâlâ seni arıyor.", "rare": 1, "sheet": "hata", "frame": 0},
	{"id": "pist_10", "name": "İndirme Rayı", "text": "Yüzde 99'da inmedin. Büyük adamsın.", "rare": 1, "sheet": "mp3", "frame": 0},
	{"id": "pist_11", "name": "Dönmüş Ekran", "text": "Boynun da öyle kaldı.", "rare": 2, "sheet": "yarasa", "frame": 2},
	{"id": "pist_12", "name": "Gece Bekçisi", "text": "Emekliliğine iki gün kalmıştı.", "rare": 3, "sheet": "alti_parmak", "frame": 3},
	{"id": "pist_13", "name": "72 Punto", "text": "Ödev üç sayfadan doksan sayfaya çıktı.", "rare": 3, "sheet": "taslak", "frame": 0},
	{"id": "pist_14", "name": "Yanıt Vermeyen", "text": "Bekledin. O da bekledi. Sen kazandın.", "rare": 3, "sheet": "hata", "frame": 0},
	{"id": "pist_15", "name": "System32", "text": "Sildin. Oyun neden hâlâ çalışıyor?", "rare": 5, "sheet": "antivirus", "frame": 0},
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

## Durakların yeri, oynanış sırasıyla. Her bölüm bir pencere; yol yılan gibi iner.
const SPOTS: Array[Vector2] = [
	Vector2(58, 62), Vector2(150, 56), Vector2(242, 64), Vector2(334, 57), Vector2(334, 135), Vector2(242, 129), Vector2(150, 137), Vector2(58, 130),
	Vector2(58, 209), Vector2(150, 202), Vector2(242, 210), Vector2(334, 203), Vector2(334, 282), Vector2(242, 275), Vector2(150, 283), Vector2(58, 276),
]
const POCKET := Rect2(8, 322, 394, 32)
const KINDS: Array[String] = ["zipla", "roket", "dev", "dondur"]
const KAT4 := preload("res://scripts/w3/w3_tracks_kat4.gd")
const PATH_TINT := Color("f7e08a")

var at := 0
var walker := Vector2.ZERO
var _hold := 0.0
var _go := -1.0
var _bot_run := 0.0


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

## Coşku haritada değil koşuda yaşanır (W3Cilgin); robot koşmadığı için saati burada geçer.
func wild_ready() -> bool:
	return quiet


func begin() -> void:
	var p := game.progress
	at = 0
	for i in W3Tracks.ORDER:
		if _open(i):
			at = i
			if p.laps[i] == 0:
				break
	walker = _place(at)


func _open(i: int) -> bool:
	return game.progress.track_open(i)


func _place(i: int) -> Vector2:
	return SPOTS[W3Tracks.turn(i)]


func step(delta: float) -> void:
	walker = walker.lerp(_place(at), 1.0 - exp(-9.0 * delta))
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
	if pad.digit > 0:
		_pick(W3Tracks.ORDER[pad.digit - 1])
	if pad.fill:
		_next_card()
	if pad.tap:
		for i in KINDS.size():
			if _card_box(i).has_point(pad.aim):
				_put(KINDS[i])
				return
		for i in SPOTS.size():
			if pad.aim.distance_to(_place(i)) < 20.0:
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
		var gap := _place(i) - _place(at)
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
	play("odak", 1.0 + 0.03 * W3Tracks.turn(i))


# F: sıradaki kart cebe girer.
func _next_card() -> void:
	var p := game.progress
	var open := p.pocket_kinds()
	if open.is_empty():
		_put("")
		return
	var from := KINDS.find(p.pocket[-1]) if not p.pocket.is_empty() else -1
	for i in KINDS.size():
		var kind := KINDS[(from + 1 + i) % KINDS.size()]
		if kind in open and kind not in p.pocket:
			_put(kind)
			return


func _put(kind: String) -> void:
	var p := game.progress
	if kind not in p.pocket_kinds():
		play("ret")
		return
	p.put_pocket(kind)
	play("dll_al" if kind in p.pocket else "dll_takas")


func _card_box(i: int) -> Rect2:
	return Rect2(POCKET.position + Vector2(62 + i * 82, 4), Vector2(78, 24))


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
	for i in W3Tracks.ORDER:
		if _open(i):
			best = i
	# Dört parkurdan sonra yolu rekor açar: en kısa parkura bir daha girilir.
	var again := not game.progress.cleared(index) and game.progress.job_count(id, "yeni") >= 4.0
	if again:
		best = W3Tracks.ORDER[0]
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
	pay(_place(best), p.lap_worth(best, W3Tracks.medal(best, time)) * many + 15.0 * (1.0 + up("bit")))
	note("pist_%d" % best)
	# İnsan gibi: üç turda biri tertemiz, kopyası olunca her turda iki kafa.
	var runs: int = p.laps.reduce(func(sum: int, count: int) -> int: return sum + count, 0)
	job("tur")
	job("madalya")
	if again:
		job("rekor")
	if runs % 3 == 0:
		job("temiz")
	if runs > 1:
		job("kafa", 2.0)
	if first:
		feat()
		job("yeni")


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
		var lit := p.laps[W3Tracks.ORDER[i]] > 0
		var steps := int(from.distance_to(to) / 9.0)
		for k in range(2, steps - 1):
			var dot := from.lerp(to, float(k) / steps) + Vector2(0, sin(k * 0.9) * 3.0)
			draw_circle(dot + Vector2(0, 1.5), 3.2, RetroUI.INK_BLACK)
			draw_circle(dot, 2.2, PATH_TINT.lerp(Color.WHITE, 0.5 + 0.5 * sin(clock * 5.0 - k * 0.7)) if lit else RetroUI.CHIP)
	for i in SPOTS.size():
		_draw_stop(i)
	var bob := absf(sin(clock * 6.0)) * 2.0
	draw_circle(walker + Vector2(0, 0), 8.0, Color(0, 0, 0, 0.3))
	stamp("disket", 4 + int(clock * 10.0) % 6 if walker.distance_to(_place(at)) > 3.0 else int(clock * 5.0) % 4, walker + Vector2(0, -19.0 - bob), 0.62, Color.WHITE, 0.0, _place(at).x < walker.x - 2.0)
	_draw_pocket()
	_draw_card()
	if _go >= 0.0:
		draw_circle(walker, lerpf(700.0, 0.0, clampf(_go / 0.28, 0.0, 1.0)), RetroUI.INK_BLACK)


func _draw_back(move: Vector2) -> void:
	draw_rect(Rect2(0, 0, 640, 360), RetroUI.HEADER_DARK)
	for i in 14:
		draw_rect(Rect2(0, 22 + i * 26, 640, 13), Color(RetroUI.BEVEL_DARK, 0.22))
	for k in W3Tracks.SECTIONS.size():
		_draw_section(k, Rect2(8, 26 + k * 73, 394, 69), move)


# Bir bölüm bir pencere: içinde o bölümün duvar kâğıdı.
func _draw_section(k: int, area: Rect2, move: Vector2) -> void:
	var p := game.progress
	var section: Dictionary = W3Tracks.SECTIONS[k]
	var mine := W3Tracks.ORDER.slice(k * 4, k * 4 + 4)
	var done := mine.filter(func(i: int) -> bool: return p.laps[i] > 0).size()
	var open := _open(mine[0])
	var bar := Rect2(area.position, Vector2(area.size.x, 13))
	var page := Rect2(area.position + Vector2(0, 13), area.size - Vector2(0, 13))
	draw_rect(Rect2(area.position + Vector2(3, 3), area.size), Color(RetroUI.INK_BLACK, 0.5))
	draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
	match k:
		0:
			_paper_hill(page, move)
		1:
			_paper_fall(page)
		2:
			_paper_frames(page)
		_:
			_paper_code(page)
	draw_rect(bar, RetroUI.PEN_GREEN if done == 4 else (RetroUI.PEN_BLUE if open else RetroUI.BEVEL_DARK))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x, 2)), Color(RetroUI.STICKER, 0.35))
	text(bar.position + Vector2(6, 10), "%d. %s" % [k + 1, section.name], 9, RetroUI.TEXT_LIGHT, false, 0)
	if not open:
		text(bar.position + Vector2(130, 10), "Kilitli", 8, Color(RetroUI.TEXT_LIGHT, 0.75), false, 0)
	text(bar.position + Vector2(352, 10), "%d/4" % done, 9, RetroUI.TEXT_LIGHT, false, 0)
	draw_rect(Rect2(bar.end - Vector2(12, 11), Vector2(9, 9)), RetroUI.ACCENT_RED)
	if not open:
		draw_rect(page, Color(RetroUI.INK_BLACK, 0.62))


func _paper_hill(page: Rect2, move: Vector2) -> void:
	for i in 4:
		draw_rect(Rect2(page.position + Vector2(0, i * 14), Vector2(page.size.x, 14)), RetroUI.PEN_BLUE.lerp(RetroUI.SHIELD_BLUE, 0.3 + i * 0.2))
	for i in 5:
		var x := page.position.x + fposmod(i * 91.0 + clock * (3.0 + i % 3), page.size.x - 44.0)
		for puff in 3:
			draw_rect(Rect2(x + puff * 11, page.position.y + 8 + (i * 7) % 15 - (puff % 2) * 4, 20, 7), Color(RetroUI.STICKER, 0.75))
	var hill: PackedVector2Array = [page.position + Vector2(0, page.size.y)]
	for x in range(0, int(page.size.x) + 1, 14):
		hill.append(page.position + Vector2(minf(x, page.size.x), 34.0 - 13.0 * sin(x * 0.011) + 3.0 * sin(x * 0.043) + move.y * 0.3))
	hill.append(page.end)
	draw_colored_polygon(hill, RetroUI.PEN_GREEN)
	for i in 26:
		var x := page.position.x + 6.0 + i * 15.0
		draw_line(Vector2(x, page.end.y - 2), Vector2(x + 1.5 * sin(clock * 2.0 + i), page.end.y - 8), RetroUI.ACCENT_GREEN, 1.0)


func _paper_fall(page: Rect2) -> void:
	draw_rect(page, RetroUI.HEADER_DARK.lerp(RetroUI.PEN_TEAL, 0.45))
	for i in 22:
		var y := page.position.y + fposmod(i * 23.0 + clock * (16.0 + i % 4 * 9.0), page.size.y - 10.0) + 4.0
		var at := Vector2(page.position.x + 12.0 + fposmod(i * 71.0, page.size.x - 24.0), y)
		var tint := Color(RetroUI.ACCENT_GREEN, 0.4)
		draw_rect(Rect2(at - Vector2(1.5, 5), Vector2(3, 5)), tint)
		draw_colored_polygon([at + Vector2(-5, 0), at + Vector2(5, 0), at + Vector2(0, 5)], tint)
	var line := Rect2(page.position + Vector2(8, page.size.y - 7), Vector2(page.size.x - 16, 3))
	draw_rect(line, Color(RetroUI.INK_BLACK, 0.6))
	draw_rect(Rect2(line.position, Vector2(line.size.x * fposmod(clock * 0.07, 0.99), 3)), RetroUI.ACCENT_GREEN)


func _paper_frames(page: Rect2) -> void:
	draw_rect(page, RetroUI.PEN_RED.lerp(RetroUI.HEADER_DARK, 0.45))
	for i in 20:
		draw_rect(Rect2(page.position + Vector2(i * 20, 0), Vector2(10, page.size.y)), Color(RetroUI.CARDBOARD, 0.07))
	for i in 5:
		var frame := Rect2(page.position + Vector2(84 + i * 92 - 24, 5 + (i % 2) * 6), Vector2(26, 30))
		if frame.end.x < page.end.x:
			draw_rect(frame.grow(3), RetroUI.INK_BLACK)
			draw_rect(frame.grow(2), RetroUI.PEN_GOLD)
			draw_rect(frame, RetroUI.CARDBOARD)
			draw_circle(frame.get_center() - Vector2(0, 3), 6.0, RetroUI.STICKER)
			# Tablonun gözü seçilen durağı izler.
			var look := (walker - frame.get_center()).normalized() * 2.5
			draw_circle(frame.get_center() - Vector2(0, 3) + look, 2.5, RetroUI.INK_BLACK)
	draw_rect(Rect2(page.position + Vector2(0, page.size.y - 9), Vector2(page.size.x, 9)), RetroUI.WOOD.darkened(0.35))


func _paper_code(page: Rect2) -> void:
	draw_rect(page, RetroUI.INK_BLACK.lerp(RetroUI.PEN_RED, 0.22))
	for i in 30:
		var x := page.position.x + 6.0 + i * 13.0
		for n in 4:
			var y := page.position.y + 8.0 + fposmod(n * 14.0 + clock * (6.0 + i * 5 % 11), page.size.y - 10.0)
			draw_string(THIN, Vector2(x, y).round(), str((i * 7 + n * 3 + int(clock * 2.0)) % 2), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(RetroUI.ACCENT_RED, 0.16 + 0.08 * (n % 3)))
	var eye := page.get_center() + Vector2(0, -4)
	draw_circle(eye, 17.0 + sin(clock * 2.0), Color(RetroUI.ACCENT_RED, 0.12))
	draw_circle(eye, 9.0, Color(RetroUI.ACCENT_RED, 0.3))


func _draw_stop(i: int) -> void:
	var p := game.progress
	var place := _place(i)
	var open := _open(i)
	var tint: Color = W3Progress.pists()[i].coin_tint if open else RetroUI.CHIP
	var big := 0.78 + (0.12 + 0.05 * sin(clock * 6.0) if i == at else 0.0)
	draw_circle(place + Vector2(0, 4), 19.0 * big, Color(RetroUI.INK_BLACK, 0.4))
	draw_circle(place, 19.0 * big, RetroUI.INK_BLACK)
	draw_circle(place, 16.5 * big, tint.darkened(0.25))
	draw_circle(place - Vector2(0, 2), 14.0 * big, tint)
	if i == at:
		draw_arc(place, 23.0 * big, clock * 2.0, clock * 2.0 + TAU * 0.8, 24, RetroUI.STICKER, 2.0)
	if not open:
		draw_rect(Rect2(place - Vector2(5, 1), Vector2(10, 7)), RetroUI.INK_BLACK)
		draw_arc(place - Vector2(0, 2), 3.5, PI, TAU, 8, RetroUI.INK_BLACK, 2.0)
		return
	text(place + Vector2(0, 4), str(W3Tracks.turn(i) + 1), 12, RetroUI.TEXT_LIGHT)
	if p.laps[i] > 0:
		var medal := W3Tracks.medal(i, p.best[i])
		draw_circle(place + Vector2(12, -11), 5.5, RetroUI.INK_BLACK)
		draw_circle(place + Vector2(12, -11), 4.2, W3Tracks.MEDAL_TINTS[medal])
		# Kopyalar durağın çevresinde döner
		for k in p.copies(i):
			var turn := clock * 1.4 + k * TAU / p.copies(i)
			stamp("disket", 4 + int(clock * 12.0 + k) % 6, place + Vector2(cos(turn) * 24.0, sin(turn) * 7.0 + 5.0), 0.26, Color(0.7, 0.9, 1.0, 0.85), 0.0, sin(turn) > 0.0)
	elif fmod(clock, 0.8) < 0.5:
		text(place + Vector2(27, -8), "YENİ", 8, RetroUI.ACCENT_AMBER)
	if p.golds[i]:
		stamp("yaldiz", int(clock * 6.0) % 4, place + Vector2(-13, -11), 0.65)
	text(place + Vector2(0, 26), W3Tracks.TEACH[i], 8, RetroUI.ACCENT_AMBER if i == at else RetroUI.TEXT_LIGHT)


# Kazanılan .dll'ler: tıkla (ya da F), tura onunla başla.
func _draw_pocket() -> void:
	var p := game.progress
	var open := p.pocket_kinds()
	box(POCKET, RetroUI.PANEL_BIOS, 1.5)
	text(POCKET.position + Vector2(8, 14), "CEP %d/%d" % [p.pocket_ready().size(), p.pocket_size()], 10, RetroUI.TEXT_LIGHT, false, 0)
	if open.is_empty():
		text(POCKET.position + Vector2(8, 26), "Boş. İlk kartı 2. parkurdan kazanırsın.", 8, RetroUI.TEXT_DIM, false, 0)
		return
	text(POCKET.position + Vector2(8, 26), "[%s] değiştir" % W3Lines.key_name("w3_fill"), 8, RetroUI.TEXT_DIM, false, 0)
	for i in KINDS.size():
		var kind := KINDS[i]
		var area := _card_box(i)
		var mine := kind in p.pocket
		var meta: Dictionary = KAT4.DLLS[kind]
		if kind not in open:
			box(area, RetroUI.CHIP, 1.0)
			text(area.get_center() + Vector2(0, 4), "?", 11, RetroUI.TEXT_DIM, true, 0)
			continue
		if mine:
			area.position.y -= 2.0 + absf(sin(clock * 4.0 + i))
			draw_rect(area.grow(3), RetroUI.STICKER)
		box(area, meta.tint if mine else (meta.tint as Color).darkened(0.45), 1.0)
		draw_colored_polygon([area.position + Vector2(area.size.x - 7, 0), area.position + Vector2(area.size.x, 0), area.position + Vector2(area.size.x, 7)], RetroUI.INK_BLACK)
		text(area.get_center() + Vector2(0, 0), meta.label, 9, RetroUI.INK_BLACK, true, 0)
		text(area.get_center() + Vector2(0, 9), "CEPTE" if mine else "koy", 7, RetroUI.INK_BLACK, true, 0)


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
		draw_multiline_string(BOLD, Vector2(x, y + 4), "Kilitli. Önce %d. parkuru bitir:\n%s" % [W3Tracks.turn(at), W3Tracks.data(W3Tracks.before(at)).name], HORIZONTAL_ALIGNMENT_LEFT, 196, 10, 5, RetroUI.TEXT_DARK)
		return
	text(Vector2(x, y), str(data.file), 8, RetroUI.PENCIL, false, 0)
	y += 13.0
	text(Vector2(x, y), "ÖĞRETİR: " + W3Tracks.TEACH[at], 9, RetroUI.PEN_BLUE, false, 0)
	y -= 2.0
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
	var row := 0
	for item: Dictionary in BOARD:
		if item.get("kind", "") == "u" and has_up(item.id):
			text(Vector2(x + 100.0 * (row % 2), y + 11.0 * (row / 2)), str(item.name), 8, RetroUI.PEN_RED, false, 0)
			row += 1
	var hover := START.has_point(pad.aim)
	box(START, RetroUI.ACCENT_GREEN.lightened(0.25) if hover else RetroUI.ACCENT_GREEN, 2.0)
	text(START.get_center() + Vector2(0, 5), "[%s] KOŞMAYA BAŞLA" % W3Lines.key_name("w3_jump"), 12, RetroUI.INK_BLACK, true, 0)
