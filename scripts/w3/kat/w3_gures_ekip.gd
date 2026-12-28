extends RefCounted
## ALTI PARMAK SERBEST'in altındaki sistem: HUYLAR ve ORTAKLAR. Katın kendisi w3_kat_gures.gd.
## Zincir: 4 güreşçi huyu -> zincirde EL ELE duran her ikili bir karışımdır (altı KARIŞIM, aynısından ikisi ÇİFT), fırlatınca uçtan başa sırayla patlar
## -> yakalanan ve ringden uçan güreşçi huyunu büyütür -> Sv.3 + geliştirme EVRİM -> ikisi Sv.2 iken aynı karışım 7 kez daha yapılınca ORTAK köşeye geçer, kendi başına dalar
## -> dört huyu tamamlayan iki ortağı üst üste bırak: SON. Tek tarif yeri burasıdır: KATALOG ve denetim buradan okur.

const HUY: Array[String] = ["SUMO", "LASTİK", "MASKELİ", "ALTI KOL"]
const TINT: Array[Color] = [Color("ffa860"), Color("ff7fb0"), Color("5fc8ff"), Color("b8e05a")]
const PAIRS := [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]]
## Evrim için gereken geliştirme (huyun sırasıyla).
const NEED: Array[String] = ["tokat", "ip", "guc", "kol"]
const XP: Array[int] = [0, 60, 260]
## Huylar ringden adam uçtukça sahaya çıkar.
const OPEN_AT: Array[int] = [0, 4, 14, 32]
const GLUE := 7
const MOST_SAVED := 3

const DEX: Array[Dictionary] = [
	{"id": "kar_0", "name": "GÖBEK TRAMPOLİNİ", "text": "Göbek önce gitti, sahibi arkasından yetişti.", "rare": 2, "sheet": "gr_simge", "frame": 4},
	{"id": "kar_1", "name": "METEOR GÖBEK", "text": "Yukarı çıktı. Hava durumu bunu yazmamıştı.", "rare": 2, "sheet": "gr_simge", "frame": 5},
	{"id": "kar_2", "name": "TOPLU KUCAK", "text": "Herkese sarıldı. Kimse sormadı.", "rare": 2, "sheet": "gr_simge", "frame": 6},
	{"id": "kar_3", "name": "İPTEN İPE", "text": "İp geri attı, öbür ip de geri attı. Hâlâ dönüyor.", "rare": 2, "sheet": "gr_simge", "frame": 7},
	{"id": "kar_4", "name": "TOKAT PERVANESİ", "text": "Dört yöne tokat. Beşinci yön yok, onu da buldu.", "rare": 2, "sheet": "gr_simge", "frame": 8},
	{"id": "kar_5", "name": "SANDALYE YAĞMURU", "text": "Seyirci ayakta. Çünkü oturacak bir şey kalmadı.", "rare": 2, "sheet": "gr_simge", "frame": 9},
	{"id": "cift_0", "name": "RİNG ÇÖKTÜ", "text": "İki sumo el ele zıpladı. Bina itiraz etti.", "rare": 3, "sheet": "gr_simge", "frame": 10},
	{"id": "cift_1", "name": "İP KOPTU", "text": "İp gerildi, gerildi, sonra herkes karşıya geçti.", "rare": 3, "sheet": "gr_simge", "frame": 11},
	{"id": "cift_2", "name": "ÇİFTE TAKLA", "text": "Aynı takla, iki köşeden. Biri kopya çekti.", "rare": 3, "sheet": "gr_simge", "frame": 12},
	{"id": "cift_3", "name": "ALKIŞ TUTTU", "text": "Dev iki el alkışladı. Araları doluydu.", "rare": 3, "sheet": "gr_simge", "frame": 13},
	{"id": "evrim_0", "name": "KAŞLI GÖBEK", "text": "Göbeği artık yüzünden sinirli.", "rare": 3, "sheet": "gr_simge", "frame": 14},
	{"id": "evrim_1", "name": "DÜĞÜM BOYUN", "text": "Boynunu bağlamış, unutmasın diye.", "rare": 3, "sheet": "gr_simge", "frame": 15},
	{"id": "evrim_2", "name": "KANATLI MASKE", "text": "Uçamıyor ama düşüşü uzadı.", "rare": 3, "sheet": "gr_simge", "frame": 16},
	{"id": "evrim_3", "name": "ON KOL", "text": "Eldiven masrafı kulübü batırdı.", "rare": 3, "sheet": "gr_simge", "frame": 17},
	{"id": "kay_0", "name": "SAKIZ SUMO", "text": "Yere düşünce ses gelmedi, şekil çıktı.", "rare": 4, "sheet": "gr_simge", "frame": 18},
	{"id": "kay_1", "name": "PELERİNLİ GÖBEK", "text": "Pelerin küçük geldi, kahramanlık büyük.", "rare": 4, "sheet": "gr_simge", "frame": 19},
	{"id": "kay_2", "name": "SEKİZ KOLLU SUMO", "text": "Kucaklaması üç gün sürüyor.", "rare": 4, "sheet": "gr_simge", "frame": 20},
	{"id": "kay_3", "name": "LASTİK KAHRAMAN", "text": "Kendini iplere bağlayıp işe gidiyor.", "rare": 4, "sheet": "gr_simge", "frame": 21},
	{"id": "kay_4", "name": "BOYUNLU PERVANE", "text": "Üç gözü var, hepsi dönüyor.", "rare": 4, "sheet": "gr_simge", "frame": 22},
	{"id": "kay_5", "name": "AHTAPOT MASKE", "text": "Altı sandalyeyle geldi, oturmadı.", "rare": 4, "sheet": "gr_simge", "frame": 23},
	{"id": "dev_kafa", "name": "YUVARLANAN KAFA", "text": "Gövde gitti, kafa toplantıya yetişti.", "rare": 3, "sheet": "gr_simge", "frame": 4},
	{"id": "dev_kol", "name": "SÜRÜNEN KOL", "text": "Tek kolla devam etti. Mola istemedi.", "rare": 3, "sheet": "gr_simge", "frame": 13},
	{"id": "dev_bacak", "name": "YAYLI BACAK", "text": "Tek bacak kaldı, o da duramadı.", "rare": 3, "sheet": "gr_simge", "frame": 12},
	{"id": "son_0", "name": "DEV ELDİVEN", "text": "Eldivenin sahibi geldi. Ringi tuzluk sandı.", "rare": 5, "sheet": "gr_simge", "frame": 24},
	{"id": "son_1", "name": "HALKA HALKA", "text": "Herkes el ele tutuştu. Sonra yokuş aşağı.", "rare": 5, "sheet": "gr_simge", "frame": 25},
	{"id": "son_2", "name": "KEMER TÖRENİ", "text": "Kemer herkese büyük geldi. Binaya da.", "rare": 5, "sheet": "gr_simge", "frame": 26},
]
const RECIPES: Array[Dictionary] = [
	{"group": "HUY", "id": "huy_0", "how": "Baştan açık.", "name": "SUMO", "does": "Ağırdır: savrulunca değdiğini uzağa atar.", "sheet": "gr_simge", "frame": 0},
	{"group": "HUY", "id": "huy_1", "how": "4 güreşçi fırlat.", "name": "LASTİK", "does": "Kolu uzar, zinciri uzatır, bırakınca sapan gibi hızlandırır.", "sheet": "gr_simge", "frame": 1},
	{"group": "HUY", "id": "huy_2", "how": "14 güreşçi fırlat.", "name": "MASKELİ", "does": "Hafiftir, daha uzağa uçar. Boştayken kendi kendine atlar.", "sheet": "gr_simge", "frame": 2},
	{"group": "HUY", "id": "huy_3", "how": "32 güreşçi fırlat.", "name": "ALTI KOL", "does": "Boş kolları yoldan iki yolcu daha tutar.", "sheet": "gr_simge", "frame": 3},
	{"group": "KARIŞIM", "id": "kar_0", "how": "SUMO ile LASTİK el ele olsun, zinciri fırlat."},
	{"group": "KARIŞIM", "id": "kar_1", "how": "SUMO ile MASKELİ el ele olsun, zinciri fırlat."},
	{"group": "KARIŞIM", "id": "kar_2", "how": "SUMO ile ALTI KOL el ele olsun, zinciri fırlat."},
	{"group": "KARIŞIM", "id": "kar_3", "how": "LASTİK ile MASKELİ el ele olsun, zinciri fırlat."},
	{"group": "KARIŞIM", "id": "kar_4", "how": "LASTİK ile ALTI KOL el ele olsun, zinciri fırlat."},
	{"group": "KARIŞIM", "id": "kar_5", "how": "MASKELİ ile ALTI KOL el ele olsun, zinciri fırlat."},
	{"group": "ÇİFT", "id": "cift_0", "how": "İki SUMO el ele olsun, zinciri fırlat."},
	{"group": "ÇİFT", "id": "cift_1", "how": "İki LASTİK el ele olsun, zinciri fırlat."},
	{"group": "ÇİFT", "id": "cift_2", "how": "İki MASKELİ el ele olsun, zinciri fırlat."},
	{"group": "ÇİFT", "id": "cift_3", "how": "İki ALTI KOL el ele olsun, zinciri fırlat."},
	{"group": "EVRİM", "id": "evrim_0", "how": "SUMO Sv.3 + NASIRLI AVUÇ"},
	{"group": "EVRİM", "id": "evrim_1", "how": "LASTİK Sv.3 + GERGİN İP"},
	{"group": "EVRİM", "id": "evrim_2", "how": "MASKELİ Sv.3 + BİLEK GÜCÜ"},
	{"group": "EVRİM", "id": "evrim_3", "how": "ALTI KOL Sv.3 + UZUN ZİNCİR"},
	{"group": "KAYNAŞMA", "id": "kay_0", "how": "SUMO ve LASTİK Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_1", "how": "SUMO ve MASKELİ Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_2", "how": "SUMO ve ALTI KOL Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_3", "how": "LASTİK ve MASKELİ Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_4", "how": "LASTİK ve ALTI KOL Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_5", "how": "MASKELİ ve ALTI KOL Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "DEV", "id": "dev_kafa", "how": "ADAMDAN DEV'in kafasını en sona bırak."},
	{"group": "DEV", "id": "dev_kol", "how": "ADAMDAN DEV'in bir kolunu en sona bırak."},
	{"group": "DEV", "id": "dev_bacak", "how": "ADAMDAN DEV'in bir bacağını en sona bırak."},
	{"group": "SON", "id": "son_0", "how": "Üstteki SAKIZ SUMO kartını tut, AHTAPOT MASKE kartının üstüne bırak."},
	{"group": "SON", "id": "son_1", "how": "Üstteki PELERİNLİ GÖBEK kartını tut, BOYUNLU PERVANE kartının üstüne bırak."},
	{"group": "SON", "id": "son_2", "how": "Üstteki SEKİZ KOLLU SUMO kartını tut, LASTİK KAHRAMAN kartının üstüne bırak."},
]

var xp: Array[int] = [0, 0, 0, 0]
## Karışım başına dikiş: ikisi Sv.2 olduktan sonra kaç kez yapıldı.
var glue: Array[int] = [0, 0, 0, 0, 0, 0]
var evolved: Array[bool] = [false, false, false, false]
## Köşedeki ortaklar (karışım numarası), en çok üç; yenisi en eskisini gönderir.
var saved: Array[int] = []
## Ring dışına giden güreşçi: huyları açar, ilk dersi bitirir.
var runs := 0
## Devrilen şampiyon: sıradaki şampiyonu ve salonu belirler.
var wins := 0


func rank(i: int) -> int:
	return 3 if xp[i] >= XP[2] else (2 if xp[i] >= XP[1] else 1)


## Sıradaki seviyeye ne kadar kaldı (0-1).
func share(i: int) -> float:
	var at := rank(i)
	return 1.0 if at >= 3 else float(xp[i] - XP[at - 1]) / float(XP[at] - XP[at - 1])


func opened() -> int:
	return OPEN_AT.filter(func(n: int) -> bool: return runs >= n).size()


## El ele iki huy ne olur: 0-5 karışım, 6-9 çift.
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


## Yakalanan ve ringden uçan güreşçi huyunu büyütür.
func gain(k: W3Kat, what: int, amount: int) -> void:
	var before := rank(what)
	xp[what] = mini(XP[2], xp[what] + amount)
	if rank(what) != before:
		k.shout("%s SV.%d" % [HUY[what], rank(what)], TINT[what])
		mature(k)


## Karışım yapıldı. Ortak çıkarsa true.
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
	return {"xp": xp.duplicate(), "glue": glue.duplicate(), "saved": saved.duplicate(), "runs": runs, "wins": wins, "evolved": evolved.duplicate()}


static func _count(value: Variant, high: float) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= 0 and value <= high


## Bozuk kayıt kabul edilmez; katın sahibi o zaman sıfırdan başlar.
func unpack(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	for key: String in ["xp", "glue", "saved"]:
		if not data.get(key) is Array:
			return false
	if data.xp.size() != 4 or data.glue.size() != 6 or data.saved.size() > MOST_SAVED or not _count(data.get("runs"), 1e9) or not _count(data.get("wins"), 1e9):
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
	wins = int(data.wins)
	return true
