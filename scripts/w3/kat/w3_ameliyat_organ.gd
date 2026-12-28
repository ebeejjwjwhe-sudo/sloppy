extends RefCounted
## ÇİFT TIK AMELİYATI'nın altındaki sistem: ORGANLAR. Katın kendisi w3_kat_ameliyat.gd.
## Zincir: dört organ, hangisini tutarsan imlecin odur -> elindekini başka organa dikersin: altı KARIŞIM; aynı organdan ikincisi (önceki hastadan kaçırılan) ÇİFT olur
## -> çıkan her parça eldeki organları büyütür -> Sv.3 + geliştirme EVRİM -> ikisi Sv.2 iken aynı karışım 8 kez daha yapılınca kendi yürüyen HEMŞİRE doğar
## -> dört organı tamamlayan iki hemşireyi birbirine dik: SON. Tek tarif yeri burasıdır: KATALOG ve denetim buradan okur.

const ORGAN: Array[String] = ["AKCİĞER", "KALP", "MİDE", "GÖZ"]
const TINT: Array[Color] = [Color("ff9fc0"), Color("f0485a"), Color("a8d84a"), Color("7fd0ff")]
const PAIRS := [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]]
## Evrim için gereken geliştirme (organın sırasıyla).
const NEED: Array[String] = ["hiz", "guc", "dolu", "alan"]
const XP: Array[int] = [0, 120, 500]
## Organlar oynadıkça çıkar: bu kadar parça atınca.
const OPEN_AT: Array[int] = [0, 0, 25, 70]
const GLUE := 8
const MOST_SAVED := 3

const DEX: Array[Dictionary] = [
	{"id": "kar_0", "name": "KÖRÜK POMPASI", "text": "Topladığını top gibi atar. Hastaya sorulmadı.", "rare": 2, "sheet": "am_simge", "frame": 4},
	{"id": "kar_1", "name": "GAZ BALONU", "text": "İçindekini dışarı uçuruyor. Pencere açılsın.", "rare": 2, "sheet": "am_simge", "frame": 5},
	{"id": "kar_2", "name": "HAPŞIRIK", "text": "Çok yaşa diyen olmadı. Herkes kaçıyordu.", "rare": 2, "sheet": "am_simge", "frame": 6},
	{"id": "kar_3", "name": "DEV YUMAK", "text": "Ne buldu yuttu, yuvarlandı gitti. Veda etmedi.", "rare": 2, "sheet": "am_simge", "frame": 7},
	{"id": "kar_4", "name": "İLK BAKIŞTA AŞK", "text": "Pil ile muz el ele çıktı. Düğün salonu tutulmuş.", "rare": 2, "sheet": "am_simge", "frame": 8},
	{"id": "kar_5", "name": "ASİTLİ BAKIŞ", "text": "Öyle bir baktı ki koltuk eridi.", "rare": 2, "sheet": "am_simge", "frame": 9},
	{"id": "cift_0", "name": "HORTUM", "text": "Dört ciğer bir nefes. Çatı da gitti.", "rare": 3, "sheet": "am_simge", "frame": 10},
	{"id": "cift_1", "name": "ÇARPINTI", "text": "İki kalp aynı anda atıyor. Komşular vurdu.", "rare": 3, "sheet": "am_simge", "frame": 11},
	{"id": "cift_2", "name": "MİDE FESADI", "text": "İki mide de boşmuş. Artık değil.", "rare": 3, "sheet": "am_simge", "frame": 12},
	{"id": "cift_3", "name": "KIRPMAYAN GÖZLER", "text": "İki göz sonunda aynı yere baktı. Orası utandı.", "rare": 3, "sheet": "am_simge", "frame": 13},
	{"id": "evrim_0", "name": "KASIRGA CİĞERİ", "text": "Doğum günü pastasını üfledi. Pasta bulunamadı.", "rare": 3, "sheet": "am_simge", "frame": 14},
	{"id": "evrim_1", "name": "ROKET KALP", "text": "Âşık olunca kalkıyor. Pist boş olsun.", "rare": 3, "sheet": "am_simge", "frame": 15},
	{"id": "evrim_2", "name": "KARA MİDE", "text": "İkinci tabağı istemedi. Masayı istedi.", "rare": 3, "sheet": "am_simge", "frame": 16},
	{"id": "evrim_3", "name": "KIZGIN GÖZ", "text": "Uykusunu almamış. Kimseye de vermeyecek.", "rare": 3, "sheet": "am_simge", "frame": 17},
	{"id": "kay_0", "name": "POMPACI HEMŞİRE", "text": "Lastik de şişiriyor. Hastayı da.", "rare": 4, "sheet": "am_simge", "frame": 18},
	{"id": "kay_1", "name": "GAZCI HEMŞİRE", "text": "Kendisi bir şey demiyor. Balon anlatıyor.", "rare": 4, "sheet": "am_simge", "frame": 19},
	{"id": "kay_2", "name": "ALERJİK HEMŞİRE", "text": "Hastaneye alerjisi var. Hemşire oldu.", "rare": 4, "sheet": "am_simge", "frame": 20},
	{"id": "kay_3", "name": "OBUR HEMŞİRE", "text": "Hasta yemeğini hastadan önce bitiriyor.", "rare": 4, "sheet": "am_simge", "frame": 21},
	{"id": "kay_4", "name": "ÇÖPÇATAN HEMŞİRE", "text": "Bekleme odasında bekâr kalmadı.", "rare": 4, "sheet": "am_simge", "frame": 22},
	{"id": "kay_5", "name": "SERT HEMŞİRE", "text": "Bakışıyla iğne yapıyor.", "rare": 4, "sheet": "am_simge", "frame": 23},
	{"id": "son_0", "name": "YÜRÜYEN YOĞUN BAKIM", "text": "Hasta gelmiyorsa oda gider.", "rare": 5, "sheet": "am_simge", "frame": 24},
	{"id": "son_1", "name": "TOPLU NAKİL", "text": "Gökten organ yağdı. Herkes bir tane kaptı.", "rare": 5, "sheet": "am_simge", "frame": 25},
	{"id": "son_2", "name": "İÇİ DIŞINA ÇIKTI", "text": "Fermuarı ters taraftan açmışız.", "rare": 5, "sheet": "am_simge", "frame": 26},
]
const RECIPES: Array[Dictionary] = [
	{"group": "ORGAN", "id": "huy_0", "how": "Baştan açık.", "name": "AKCİĞER", "does": "Bırakınca dışa üfler. Evrimi: iki kere üfler.", "sheet": "am_simge", "frame": 0},
	{"group": "ORGAN", "id": "huy_1", "how": "Baştan açık.", "name": "KALP", "does": "Basınca çeker, bırakınca atar. Evrimi: attığı kenarda durmaz.", "sheet": "am_simge", "frame": 1},
	{"group": "ORGAN", "id": "huy_2", "how": "25 parça çıkar.", "name": "MİDE", "does": "Değdiğini yutar, dolunca geğirir. Evrimi: hiç dolmaz, daha çok öder.", "sheet": "am_simge", "frame": 2},
	{"group": "ORGAN", "id": "huy_3", "how": "70 parça çıkar.", "name": "GÖZ", "does": "Baktığını utandırıp kaçırır. Evrimi: utanan yanındakini de utandırır.", "sheet": "am_simge", "frame": 3},
	{"group": "KARIŞIM", "id": "kar_0", "how": "AKCİĞER elindeyken KALBE çift tıkla."},
	{"group": "KARIŞIM", "id": "kar_1", "how": "AKCİĞER elindeyken MİDEYE çift tıkla."},
	{"group": "KARIŞIM", "id": "kar_2", "how": "AKCİĞER elindeyken GÖZE çift tıkla."},
	{"group": "KARIŞIM", "id": "kar_3", "how": "KALP elindeyken MİDEYE çift tıkla."},
	{"group": "KARIŞIM", "id": "kar_4", "how": "KALP elindeyken GÖZE çift tıkla."},
	{"group": "KARIŞIM", "id": "kar_5", "how": "MİDE elindeyken GÖZE çift tıkla."},
	{"group": "ÇİFT", "id": "cift_0", "how": "AKCİĞER elindeyken yeni hastanın AKCİĞERİNE çift tıkla."},
	{"group": "ÇİFT", "id": "cift_1", "how": "KALP elindeyken yeni hastanın KALBİNE çift tıkla."},
	{"group": "ÇİFT", "id": "cift_2", "how": "MİDE elindeyken yeni hastanın MİDESİNE çift tıkla."},
	{"group": "ÇİFT", "id": "cift_3", "how": "GÖZ elindeyken yeni hastanın GÖZÜNE çift tıkla."},
	{"group": "EVRİM", "id": "evrim_0", "how": "AKCİĞER Sv.3 + DERİN NEFES"},
	{"group": "EVRİM", "id": "evrim_1", "how": "KALP Sv.3 + GÜÇLÜ BİLEK"},
	{"group": "EVRİM", "id": "evrim_2", "how": "MİDE Sv.3 + KALABALIK KARIN"},
	{"group": "EVRİM", "id": "evrim_3", "how": "GÖZ Sv.3 + GENİŞ MASA"},
	{"group": "KAYNAŞMA", "id": "kay_0", "how": "AKCİĞER ve KALP Sv.2 iken karışımlarını 8 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_1", "how": "AKCİĞER ve MİDE Sv.2 iken karışımlarını 8 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_2", "how": "AKCİĞER ve GÖZ Sv.2 iken karışımlarını 8 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_3", "how": "KALP ve MİDE Sv.2 iken karışımlarını 8 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_4", "how": "KALP ve GÖZ Sv.2 iken karışımlarını 8 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_5", "how": "MİDE ve GÖZ Sv.2 iken karışımlarını 8 kez daha yap."},
	{"group": "SON", "id": "son_0", "how": "POMPACI HEMŞİRE elindeyken SERT HEMŞİREYE çift tıkla."},
	{"group": "SON", "id": "son_1", "how": "GAZCI HEMŞİRE elindeyken ÇÖPÇATAN HEMŞİREYE çift tıkla."},
	{"group": "SON", "id": "son_2", "how": "ALERJİK HEMŞİRE elindeyken OBUR HEMŞİREYE çift tıkla."},
]

var xp: Array[int] = [0, 0, 0, 0]
## Karışım başına dikiş: ikisi Sv.2 olduktan sonra kaç kez yapıldı.
var glue: Array[int] = [0, 0, 0, 0, 0, 0]
var evolved: Array[bool] = [false, false, false, false]
## Masadaki hemşireler (karışım numarası), en çok üç; yenisi en eskisini eve yollar.
var saved: Array[int] = []
## Çıkan parça: organları açar, ilk dersi bitirir.
var runs := 0


func rank(i: int) -> int:
	return 3 if xp[i] >= XP[2] else (2 if xp[i] >= XP[1] else 1)


## Sıradaki seviyeye ne kadar kaldı (0-1).
func share(i: int) -> float:
	var at := rank(i)
	return 1.0 if at >= 3 else float(xp[i] - XP[at - 1]) / float(XP[at] - XP[at - 1])


func opened() -> int:
	return OPEN_AT.filter(func(n: int) -> bool: return runs >= n).size()


## İki organ ne olur: 0-5 karışım, 6-9 çift.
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
			k.shout(ORGAN[i] + " > " + name_of("evrim_%d" % i), TINT[i])


## Bir parça dışarı çıktı; eldeki organlar büyür.
func gain(k: W3Kat, hand: Array[int], amount: int) -> void:
	runs += 1
	# ÇİFT aynı organdır, bir kez büyür.
	for i in hand.size():
		var what := hand[i]
		if what < 4 and hand.find(what) == i:
			xp[what] = mini(XP[2], xp[what] + amount)
	mature(k)


## Karışım yapıldı. Hemşire doğarsa true.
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


## Bozuk kayıt kabul edilmez; katın sahibi o zaman yeni ameliyathaneyle başlar.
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
