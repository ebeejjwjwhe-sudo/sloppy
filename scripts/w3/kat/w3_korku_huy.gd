extends RefCounted
## SEN BAK BEN KORKAYIM'ın altındaki sistem: HUYLAR. Katın kendisi w3_kat_korku.gd.
## Zincir: her yaratığın bir huyu vardır, görüntüsü o huyu yayar -> iki görüntü üst üste altı KARIŞIM, aynı huydan ikisi ÇİFT olur
## -> kaçırdığın her yaratık görüntünün huyunu büyütür -> Sv.3 + geliştirme EVRİM -> ikisi Sv.2 iken aynı karışım 7 kez daha yapılınca kendi çalışan KAMERA doğar
## -> dört huyu tamamlayan iki kamerayı üst üste koy: SON. Tek tarif yeri burasıdır: KATALOG ve denetim buradan okur.

const HUY: Array[String] = ["ÖDLEK", "ÂŞIK", "KAVGACI", "SAKLANGAÇ"]
const TINT: Array[Color] = [Color("b79bff"), Color("ff8fc0"), Color("ff7a4a"), Color("6fd8a0")]
const PAIRS := [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]]
## Evrim için gereken geliştirme (huyun sırasıyla).
const NEED: Array[String] = ["hiz", "omur", "guc", "alan"]
const XP: Array[int] = [0, 80, 360]
## Huylar oynadıkça çıkar: bu kadar yaratık kaçırınca.
const OPEN_AT: Array[int] = [0, 12, 40, 90]
const GLUE := 7
const MOST_SAVED := 3

const DEX: Array[Dictionary] = [
	{"id": "kar_0", "name": "KÖR RANDEVU", "text": "Karşısındakini görünce dördü dört yana kaçtı.", "rare": 2, "sheet": "sb_simge", "frame": 4},
	{"id": "kar_1", "name": "SÜRÜ", "text": "Biri koştu. Ötekiler sebebini sormadı.", "rare": 2, "sheet": "sb_simge", "frame": 5},
	{"id": "kar_2", "name": "CEE", "text": "Bebekler gülüyor. Canavarlar istifa etti.", "rare": 2, "sheet": "sb_simge", "frame": 6},
	{"id": "kar_3", "name": "KISKANÇLIK KRİZİ", "text": "Kapıya gitti, dönüp bir laf daha söyledi.", "rare": 2, "sheet": "sb_simge", "frame": 7},
	{"id": "kar_4", "name": "GİZLİ HAYRAN", "text": "Üç oda peşinden geldi. İmza istiyormuş.", "rare": 2, "sheet": "sb_simge", "frame": 8},
	{"id": "kar_5", "name": "SÜRPRİZ KUTU", "text": "Doğum günü değildi. Kimsenin değildi.", "rare": 2, "sheet": "sb_simge", "frame": 9},
	{"id": "cift_0", "name": "PANİK ODASI", "text": "Odaya kapanıp paniklemek içinmiş.", "rare": 3, "sheet": "sb_simge", "frame": 10},
	{"id": "cift_1", "name": "TOPLU NİŞAN", "text": "Bütün bina bir yüzüğe koştu.", "rare": 3, "sheet": "sb_simge", "frame": 11},
	{"id": "cift_2", "name": "MEYDAN KAVGASI", "text": "Tozun içinden altı kişi çıktı. Dördü girmişti.", "rare": 3, "sheet": "sb_simge", "frame": 12},
	{"id": "cift_3", "name": "SAKLAMBAÇ", "text": "Yüze kadar saydık. Dolap hâlâ sayıyor.", "rare": 3, "sheet": "sb_simge", "frame": 13},
	{"id": "evrim_0", "name": "OPERA ÇIĞLIĞI", "text": "Bardaklar kırıldı. Alkış da aldı.", "rare": 3, "sheet": "sb_simge", "frame": 14},
	{"id": "evrim_1", "name": "HAYRAN KULÜBÜ", "text": "Üyelik ücretsiz, kaçış ücretli.", "rare": 3, "sheet": "sb_simge", "frame": 15},
	{"id": "evrim_2", "name": "AĞIR SIKLET", "text": "Görüntü vurdu. Garanti kapsamı dışı.", "rare": 3, "sheet": "sb_simge", "frame": 16},
	{"id": "evrim_3", "name": "HACİZLİK DOLAP", "text": "İçinden bir dolap daha çıktı.", "rare": 3, "sheet": "sb_simge", "frame": 17},
	{"id": "kay_0", "name": "FLÖRTÖZ KAMERA", "text": "Göz kırpıyor. Mercek arızası sandılar.", "rare": 4, "sheet": "sb_simge", "frame": 18},
	{"id": "kay_1", "name": "ÇOBAN KAMERA", "text": "Koyun saymak için takılmıştı.", "rare": 4, "sheet": "sb_simge", "frame": 19},
	{"id": "kay_2", "name": "ŞAKACI KAMERA", "text": "Kırmızı ışığı hep yanlış anda yanıyor.", "rare": 4, "sheet": "sb_simge", "frame": 20},
	{"id": "kay_3", "name": "MERAKLI KAMERA", "text": "Kaydetmiyor. Sadece anlatıyor.", "rare": 4, "sheet": "sb_simge", "frame": 21},
	{"id": "kay_4", "name": "PAPARAZZİ KAMERA", "text": "Seni de çekti. Kötü tarafından.", "rare": 4, "sheet": "sb_simge", "frame": 22},
	{"id": "kay_5", "name": "KARGOCU KAMERA", "text": "Evde yoktunuz. Canavar vardı.", "rare": 4, "sheet": "sb_simge", "frame": 23},
	{"id": "son_0", "name": "KENDİNDEN KAÇAN BİNA", "text": "Aynaya baktı, temelinden kalktı.", "rare": 5, "sheet": "sb_simge", "frame": 24},
	{"id": "son_1", "name": "CANLI YAYIN", "text": "Herkes aynı anda ekrana çıktı. Kimse izlemedi.", "rare": 5, "sheet": "sb_simge", "frame": 25},
	{"id": "son_2", "name": "GÜNEŞİ GÖRDÜLER", "text": "Mesai bitti. Hepsi terliklerini unuttu.", "rare": 5, "sheet": "sb_simge", "frame": 26},
]
const RECIPES: Array[Dictionary] = [
	{"group": "HUY", "id": "huy_0", "how": "Baştan açık.", "name": "ÖDLEK", "does": "Gören, görüntüden uzağa kaçar. Evrimi: kaçanın çığlığı daha uzaktan duyulur.", "sheet": "sb_simge", "frame": 0},
	{"group": "HUY", "id": "huy_1", "how": "12 yaratık kaçır.", "name": "ÂŞIK", "does": "Gören yanına toplanır, görüntü sönünce dağılır. Evrimi: toplananlar çok öder.", "sheet": "sb_simge", "frame": 1},
	{"group": "HUY", "id": "huy_2", "how": "40 yaratık kaçır.", "name": "KAVGACI", "does": "Gören üstüne atlar, yumruğu yer, öbür yana uçar. Evrimi: iki oda fazla sayılır.", "sheet": "sb_simge", "frame": 2},
	{"group": "HUY", "id": "huy_3", "how": "90 yaratık kaçır.", "name": "SAKLANGAÇ", "does": "Gören kutuya girer, sonra patlayıp yanındakini kaçırır. Evrimi: iki kat uzağı kaçırır.", "sheet": "sb_simge", "frame": 3},
	{"group": "KARIŞIM", "id": "kar_0", "how": "ÖDLEK görüntüsünü ÂŞIK ekranının üstüne bırak."},
	{"group": "KARIŞIM", "id": "kar_1", "how": "ÖDLEK görüntüsünü KAVGACI ekranının üstüne bırak."},
	{"group": "KARIŞIM", "id": "kar_2", "how": "ÖDLEK görüntüsünü SAKLANGAÇ ekranının üstüne bırak."},
	{"group": "KARIŞIM", "id": "kar_3", "how": "ÂŞIK görüntüsünü KAVGACI ekranının üstüne bırak."},
	{"group": "KARIŞIM", "id": "kar_4", "how": "ÂŞIK görüntüsünü SAKLANGAÇ ekranının üstüne bırak."},
	{"group": "KARIŞIM", "id": "kar_5", "how": "KAVGACI görüntüsünü SAKLANGAÇ ekranının üstüne bırak."},
	{"group": "ÇİFT", "id": "cift_0", "how": "ÖDLEK görüntüsünü başka bir ÖDLEK ekranının üstüne bırak."},
	{"group": "ÇİFT", "id": "cift_1", "how": "ÂŞIK görüntüsünü başka bir ÂŞIK ekranının üstüne bırak."},
	{"group": "ÇİFT", "id": "cift_2", "how": "KAVGACI görüntüsünü başka bir KAVGACI ekranının üstüne bırak."},
	{"group": "ÇİFT", "id": "cift_3", "how": "SAKLANGAÇ görüntüsünü başka bir SAKLANGAÇ ekranının üstüne bırak."},
	{"group": "EVRİM", "id": "evrim_0", "how": "ÖDLEK Sv.3 + KAYGAN KORİDOR"},
	{"group": "EVRİM", "id": "evrim_1", "how": "ÂŞIK Sv.3 + UZUN KAYIT"},
	{"group": "EVRİM", "id": "evrim_2", "how": "KAVGACI Sv.3 + DEHŞET KALİTESİ"},
	{"group": "EVRİM", "id": "evrim_3", "how": "SAKLANGAÇ Sv.3 + GENİŞ AÇI"},
	{"group": "KAYNAŞMA", "id": "kay_0", "how": "ÖDLEK ve ÂŞIK Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_1", "how": "ÖDLEK ve KAVGACI Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_2", "how": "ÖDLEK ve SAKLANGAÇ Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_3", "how": "ÂŞIK ve KAVGACI Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_4", "how": "ÂŞIK ve SAKLANGAÇ Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_5", "how": "KAVGACI ve SAKLANGAÇ Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "SON", "id": "son_0", "how": "FLÖRTÖZ KAMERAYI tut, KARGOCU KAMERANIN üstüne bırak."},
	{"group": "SON", "id": "son_1", "how": "ÇOBAN KAMERAYI tut, PAPARAZZİ KAMERANIN üstüne bırak."},
	{"group": "SON", "id": "son_2", "how": "ŞAKACI KAMERAYI tut, MERAKLI KAMERANIN üstüne bırak."},
]

var xp: Array[int] = [0, 0, 0, 0]
## Karışım başına dikiş: ikisi Sv.2 olduktan sonra kaç kez yapıldı.
var glue: Array[int] = [0, 0, 0, 0, 0, 0]
var evolved: Array[bool] = [false, false, false, false]
## Binadaki kameralar (karışım numarası), en çok üç; yenisi en eskisini söker.
var saved: Array[int] = []
## Kaçan yaratık: huyları açar, ilk dersi bitirir.
var runs := 0


func rank(i: int) -> int:
	return 3 if xp[i] >= XP[2] else (2 if xp[i] >= XP[1] else 1)


## Sıradaki seviyeye ne kadar kaldı (0-1).
func share(i: int) -> float:
	var at := rank(i)
	return 1.0 if at >= 3 else float(xp[i] - XP[at - 1]) / float(XP[at] - XP[at - 1])


func opened() -> int:
	return OPEN_AT.filter(func(n: int) -> bool: return runs >= n).size()


## İki görüntü ne olur: 0-5 karışım, 6-9 çift.
static func pair(a: int, b: int) -> int:
	return 6 + a if a == b else PAIRS.find([mini(a, b), maxi(a, b)])


static func entry_of(kind: int) -> String:
	return "kar_%d" % kind if kind < 6 else "cift_%d" % (kind - 6)


static func name_of(entry: String) -> String:
	for item in DEX:
		if item.id == entry:
			return item.name
	return ""


func mature(k: W3Kat) -> void:
	for i in 4:
		if not evolved[i] and rank(i) == 3 and k.has_up(NEED[i]):
			evolved[i] = true
			k.note("evrim_%d" % i)
			k.shout(HUY[i] + " > " + name_of("evrim_%d" % i), TINT[i])


## Bir yaratık kaçtı; onu korkutan huylar büyür.
func gain(k: W3Kat, hand: Array[int], amount: int) -> void:
	runs += 1
	# ÇİFT aynı huydur, bir kez büyür.
	for i in hand.size():
		var what := hand[i]
		if what < 4 and hand.find(what) == i:
			xp[what] = mini(XP[2], xp[what] + amount)
	mature(k)


## Karışım yapıldı. Kamera doğarsa true.
func sewn(k: W3Kat, kind: int) -> bool:
	if kind > 5 or kind in saved or rank(PAIRS[kind][0]) < 2 or rank(PAIRS[kind][1]) < 2:
		return false
	glue[kind] += 1
	if glue[kind] < GLUE:
		return false
	glue[kind] = 0
	saved.append(kind)
	if saved.size() > MOST_SAVED:
		saved.pop_front()
	k.note("kay_%d" % kind)
	return true


func pack() -> Dictionary:
	return {"xp": xp.duplicate(), "glue": glue.duplicate(), "saved": saved.duplicate(), "runs": runs, "evolved": evolved.duplicate()}


static func _count(value: Variant, high: float) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= 0 and value <= high


## Bozuk kayıt kabul edilmez; katın sahibi o zaman yeni nöbetle başlar.
func unpack(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	for key: String in ["xp", "glue", "saved"]:
		if not data.get(key) is Array:
			return false
	if data.xp.size() != 4 or data.glue.size() != 6 or data.saved.size() > MOST_SAVED or not _count(data.get("runs"), 1e9):
		return false
	if not data.xp.all(func(n: Variant) -> bool: return _count(n, XP[2])) or not data.glue.all(func(n: Variant) -> bool: return _count(n, GLUE)) or not data.saved.all(func(n: Variant) -> bool: return _count(n, 5)):
		return false
	if data.has("evolved") and (not data.evolved is Array or data.evolved.size() != 4 or not data.evolved.all(func(n: Variant) -> bool: return n is bool)):
		return false
	saved.clear()
	for n: Variant in data.saved:
		if int(n) in saved:
			return false
		saved.append(int(n))
	for i in 4:
		xp[i] = int(data.xp[i])
		evolved[i] = data.evolved[i] if data.has("evolved") else false
	for i in 6:
		glue[i] = int(data.glue[i])
	runs = int(data.runs)
	return true
