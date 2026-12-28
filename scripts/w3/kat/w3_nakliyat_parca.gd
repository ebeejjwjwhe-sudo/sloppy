extends RefCounted
## KIRIK DÖKÜK NAKLİYAT'ın altındaki sistem: ORGANLAR. Katın kendisi w3_kat_nakliyat.gd.
## Zincir: organın işi baktığı YÖNE göredir (4 organ x 4 yön = 16 iş) -> yan yana duran iki organ korna çalınca altı KARIŞIM, aynısından ikisi ÇİFT olur
## -> çalışan ve teslim edilen organ türünü büyütür -> Sv.3 + geliştirme EVRİM -> ikisi Sv.2 iken aynı karışım 7 kez daha yapılınca sökülmeyen DEMİRBAŞ doğar
## -> dört organı tamamlayan iki demirbaşı birbirinin üstüne bırak: SON. Tek tarif yeri burasıdır: KATALOG ve denetim buradan okur.

const ORGAN: Array[String] = ["GÖZ", "AĞIZ", "BURUN", "EL"]
const TINT: Array[Color] = [Color("6fd0ff"), Color("ff6f8f"), Color("ffc06a"), Color("8fe07a")]
const PAIRS := [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]]
const YON: Array[String] = ["ALTTA", "ÖNDE", "ÜSTTE", "ARKADA"]
## Evrim için gereken geliştirme (organın sırasıyla).
const NEED: Array[String] = ["hiz", "paket", "korna", "istif"]
const XP: Array[int] = [0, 90, 420]
## Organlar teslimat yaptıkça yola çıkar.
const OPEN_AT: Array[int] = [0, 2, 6, 14]
const GLUE := 7
const MOST_SAVED := 3

## 16 iş: organ * 4 + yön (0 alt, 1 ön, 2 üst, 3 arka).
const JOBS16: Array[Dictionary] = [
	{"name": "TEKER", "text": "Yolu görerek dönüyor. Başı da dönüyor.", "does": "Yuvarlanır, kamyonu hızlandırır."},
	{"name": "FAR", "text": "Uzunları yaktı. Karşıdan göz kırpan oldu.", "does": "Işığı değen koli altına döner."},
	{"name": "PERİSKOP", "text": "Müşteriyi üç sokak önceden tanıdı.", "does": "Teslimat daha çok öder."},
	{"name": "DİKİZ", "text": "Göründüğünden daha yakın. Çok daha yakın.", "does": "Geride kalan koliyi geri çağırır."},
	{"name": "PALET", "text": "Asfaltın bu mahallede kıvamı güzelmiş.", "does": "Yolu ısırır, yokuşta yavaşlamaz."},
	{"name": "TAMPON DİŞ", "text": "Engel yok. Ara sıcak var.", "does": "Önüne çıkan engeli yer."},
	{"name": "KUŞ KAPANI", "text": "Güvercin yemedi. Güvercinin kolisini yedi.", "does": "Havadan geçeni kapar."},
	{"name": "DEDİKODU", "text": "Bir şey anlattı, bütün yol peşine takıldı.", "does": "Yoldaki organlar kendi biner."},
	{"name": "HAPŞU ZIPLAMA", "text": "Amortisör yerine alerji.", "does": "Aşağı hapşırır, kamyon zıplar."},
	{"name": "YOL SÜPÜRME", "text": "Kapalı yol açıldı. Peçete kalmadı.", "does": "Öndeki engeli üfler."},
	{"name": "VANTUZ", "text": "Derin nefes aldı. İçinde üç koli var.", "does": "Çevredeki kolileri çeker."},
	{"name": "SÜMÜK ROKETİ", "text": "Saatte seksen. Kilometre başına bir mendil.", "does": "Arkadan hapşırır, kamyonu iter."},
	{"name": "BACAK", "text": "Beş parmak, altı adım. Hesabı sorma.", "does": "Koşar, çukurdan atlar."},
	{"name": "TOKAT", "text": "Trafik levhası özür diledi.", "does": "Engeli tokatlar, uçan engel ötekine çarpar."},
	{"name": "KANCA", "text": "Direğe tutundu, bırakmayı unuttu.", "does": "Askıya tutunup kamyonu savurur."},
	{"name": "BAHŞİŞ ELİ", "text": "Geçerken uzandı. Kimse geri çeviremedi.", "does": "Önünden geçilen her ev bahşiş verir."},
]

const DEX: Array[Dictionary] = [
	{"id": "kar_0", "name": "KOŞAN ÇENE", "text": "Önden koşup yolu temizliyor. Yolu da yiyor.", "rare": 2, "sheet": "nk_simge", "frame": 4},
	{"id": "kar_1", "name": "SULU GÖZ", "text": "Duygusal bir filmdi. Mahalle su altında.", "rare": 2, "sheet": "nk_simge", "frame": 5},
	{"id": "kar_2", "name": "EL FENERİ", "text": "Gerçekten el. Gerçekten fener.", "rare": 2, "sheet": "nk_simge", "frame": 6},
	{"id": "kar_3", "name": "ACI BİBER", "text": "Hapşırdı, yandı, yakıttan tasarruf etti.", "rare": 2, "sheet": "nk_simge", "frame": 7},
	{"id": "kar_4", "name": "ELDEN BESLEME", "text": "Bir lokma daha. Bu da trafik konisi için.", "rare": 2, "sheet": "nk_simge", "frame": 8},
	{"id": "kar_5", "name": "MENDİL PARAŞÜT", "text": "Kullanılmış mendille uçuş. Birinci sınıf.", "rare": 2, "sheet": "nk_simge", "frame": 9},
	{"id": "cift_0", "name": "ŞAŞI BAKIŞ", "text": "İki kamyon gördü. İkisinin de parasını aldı.", "rare": 3, "sheet": "nk_simge", "frame": 10},
	{"id": "cift_1", "name": "ÇENE ÇALMA", "text": "İki ağız konuştu, bütün yol dinlemeye geldi.", "rare": 3, "sheet": "nk_simge", "frame": 11},
	{"id": "cift_2", "name": "ZİNCİRLEME HAPŞU", "text": "Dört kere. Çok yaşa demeye yetişemedik.", "rare": 3, "sheet": "nk_simge", "frame": 12},
	{"id": "cift_3", "name": "ALKIŞ", "text": "Ayakta alkışladı. Arada kalan arabaydı.", "rare": 3, "sheet": "nk_simge", "frame": 13},
	{"id": "evrim_0", "name": "SPOR JANT GÖZ", "text": "Lens taktı, kilometreyi sıfırladı.", "rare": 3, "sheet": "nk_simge", "frame": 14},
	{"id": "evrim_1", "name": "ÖĞÜTÜCÜ ÇENE", "text": "Otuz iki diş, hepsi vites.", "rare": 3, "sheet": "nk_simge", "frame": 15},
	{"id": "evrim_2", "name": "TURBO SİNÜZİT", "text": "Doktor görmesin, muayeneden kalır.", "rare": 3, "sheet": "nk_simge", "frame": 16},
	{"id": "evrim_3", "name": "ON PARMAK", "text": "Tek elde on parmak. Sayan pişman.", "rare": 3, "sheet": "nk_simge", "frame": 17},
	{"id": "kay_0", "name": "DİŞLİ TEKER", "text": "Sonunda gerçek bir dişli.", "rare": 4, "sheet": "nk_simge", "frame": 18},
	{"id": "kay_1", "name": "FISKİYE GÖZ", "text": "Cam suyu kendinden.", "rare": 4, "sheet": "nk_simge", "frame": 19},
	{"id": "kay_2", "name": "GÖZÜ AÇIK EL", "text": "Avucunun içi gibi biliyor. Avucunun içi görüyor.", "rare": 4, "sheet": "nk_simge", "frame": 20},
	{"id": "kay_3", "name": "EJDER BURNU", "text": "Horlarken mangal yakılıyor.", "rare": 4, "sheet": "nk_simge", "frame": 21},
	{"id": "kay_4", "name": "ISIRAN AVUÇ", "text": "Tokalaşma. Parmak sayısı yine değişti.", "rare": 4, "sheet": "nk_simge", "frame": 22},
	{"id": "kay_5", "name": "PLANÖR BURUN", "text": "Pilot nezleyken iniş yapılmaz.", "rare": 4, "sheet": "nk_simge", "frame": 23},
	{"id": "son_0", "name": "ASFALT YİYEN KAMYON", "text": "Yol bitti. Doymadı.", "rare": 5, "sheet": "nk_simge", "frame": 24},
	{"id": "son_1", "name": "UÇAN NAKLİYAT", "text": "Kargonuz tepenizde. Yukarı bakmayın.", "rare": 5, "sheet": "nk_simge", "frame": 25},
	{"id": "son_2", "name": "KAPIYA GELEN SOKAK", "text": "Teslimata gerek kalmadı, evler geldi.", "rare": 5, "sheet": "nk_simge", "frame": 26},
]
const RECIPES: Array[Dictionary] = [
	{"group": "ORGAN", "id": "organ_0", "how": "Baştan açık.", "name": "GÖZ", "does": "Altta teker, önde far, üstte periskop, arkada dikiz. Evrimi hepsini güçlendirir.", "sheet": "nk_simge", "frame": 0},
	{"group": "ORGAN", "id": "organ_1", "how": "2 organ teslim et.", "name": "AĞIZ", "does": "Altta yokuş tırmanır, önde engel yer, üstte kuş kapar, arkada yolcu toplar.", "sheet": "nk_simge", "frame": 1},
	{"group": "ORGAN", "id": "organ_2", "how": "6 organ teslim et.", "name": "BURUN", "does": "Altta zıplatır, önde yol açar, üstte koli çeker, arkada iter.", "sheet": "nk_simge", "frame": 2},
	{"group": "ORGAN", "id": "organ_3", "how": "14 organ teslim et.", "name": "EL", "does": "Altta koşar, önde tokatlar, üstte askıya tutunur, arkada bahşiş toplar.", "sheet": "nk_simge", "frame": 3},
	{"group": "KARIŞIM", "id": "kar_0", "how": "GÖZ ile AĞIZ yan yanayken korna çal."},
	{"group": "KARIŞIM", "id": "kar_1", "how": "GÖZ ile BURUN yan yanayken korna çal."},
	{"group": "KARIŞIM", "id": "kar_2", "how": "GÖZ ile EL yan yanayken korna çal."},
	{"group": "KARIŞIM", "id": "kar_3", "how": "AĞIZ ile BURUN yan yanayken korna çal."},
	{"group": "KARIŞIM", "id": "kar_4", "how": "AĞIZ ile EL yan yanayken korna çal."},
	{"group": "KARIŞIM", "id": "kar_5", "how": "BURUN ile EL yan yanayken korna çal."},
	{"group": "ÇİFT", "id": "cift_0", "how": "İki GÖZ yan yanayken korna çal."},
	{"group": "ÇİFT", "id": "cift_1", "how": "İki AĞIZ yan yanayken korna çal."},
	{"group": "ÇİFT", "id": "cift_2", "how": "İki BURUN yan yanayken korna çal."},
	{"group": "ÇİFT", "id": "cift_3", "how": "İki EL yan yanayken korna çal."},
	{"group": "EVRİM", "id": "evrim_0", "how": "GÖZ Sv.3 + YAĞLI DİNGİL"},
	{"group": "EVRİM", "id": "evrim_1", "how": "AĞIZ Sv.3 + KOLİ BOLLUĞU"},
	{"group": "EVRİM", "id": "evrim_2", "how": "BURUN Sv.3 + HAVALI KORNA"},
	{"group": "EVRİM", "id": "evrim_3", "how": "EL Sv.3 + AYAKTA YOLCU"},
	{"group": "KAYNAŞMA", "id": "kay_0", "how": "GÖZ ve AĞIZ Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_1", "how": "GÖZ ve BURUN Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_2", "how": "GÖZ ve EL Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_3", "how": "AĞIZ ve BURUN Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_4", "how": "AĞIZ ve EL Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_5", "how": "BURUN ve EL Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "SON", "id": "son_0", "how": "DİŞLİ TEKERİ tut, PLANÖR BURNUN üstüne bırak."},
	{"group": "SON", "id": "son_1", "how": "FISKİYE GÖZÜ tut, ISIRAN AVUCUN üstüne bırak."},
	{"group": "SON", "id": "son_2", "how": "GÖZÜ AÇIK ELİ tut, EJDER BURNUNUN üstüne bırak."},
]

var xp: Array[int] = [0, 0, 0, 0]
## Karışım başına dikiş: ikisi Sv.2 olduktan sonra kaç kez yapıldı.
var glue: Array[int] = [0, 0, 0, 0, 0, 0]
var evolved: Array[bool] = [false, false, false, false]
## Kamyondaki demirbaşlar (karışım numarası), en çok üç; yenisi en eskisini söker.
var saved: Array[int] = []
## Teslim edilen organ: türleri açar, ilk dersi bitirir.
var runs := 0
## 16 işten hangileri görüldü (organ * 4 + yön).
var done: Array[bool] = []


func _init() -> void:
	done.resize(16)
	done.fill(false)


func rank(i: int) -> int:
	return 3 if xp[i] >= XP[2] else (2 if xp[i] >= XP[1] else 1)


## Sıradaki seviyeye ne kadar kaldı (0-1).
func share(i: int) -> float:
	var at := rank(i)
	return 1.0 if at >= 3 else float(xp[i] - XP[at - 1]) / float(XP[at] - XP[at - 1])


func opened() -> int:
	return OPEN_AT.filter(func(n: int) -> bool: return runs >= n).size()


## Yan yana iki organ ne olur: 0-5 karışım, 6-9 çift.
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


## Organ çalıştı ya da teslim edildi; türü büyür.
func gain(k: W3Kat, what: int, amount: int) -> void:
	var before := rank(what)
	xp[what] = mini(XP[2], xp[what] + amount)
	if rank(what) != before:
		k.shout("%s SV.%d" % [ORGAN[what], rank(what)], TINT[what])
		mature(k)


## Karışım yapıldı. Demirbaş doğarsa true.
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
	return {"xp": xp.duplicate(), "glue": glue.duplicate(), "saved": saved.duplicate(), "runs": runs, "done": done.map(func(yes: bool) -> int: return int(yes)), "evolved": evolved.duplicate()}


static func _count(value: Variant, high: float) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= 0 and value <= high


## Bozuk kayıt kabul edilmez; katın sahibi o zaman boş kamyonla başlar.
func unpack(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	for key: String in ["xp", "glue", "saved", "done"]:
		if not data.get(key) is Array:
			return false
	if data.xp.size() != 4 or data.glue.size() != 6 or data.done.size() != 16 or data.saved.size() > MOST_SAVED or not _count(data.get("runs"), 1e9):
		return false
	if not data.done.all(func(n: Variant) -> bool: return _count(n, 1)):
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
	for i in 16:
		done[i] = int(data.done[i]) == 1
	runs = int(data.runs)
	return true
