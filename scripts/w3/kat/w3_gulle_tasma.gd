extends RefCounted
## BULDOK GÜLLESİ'nin altındaki sistem: UZUVLAR ve KULÜBELER. Katın kendisi w3_kat_gulle.gd.
## Zincir: köpek kokulu kutudan uzuv takar (iki yuva) -> iki ayrı uzuv KARIŞIM, aynı ikisi ÇİFT -> direkte atılan her tam tur onu ateşler
## ve o direğe KULÜBE kurar (köpek uzuvsuz gelse de o direk onu yapar) -> uzuv kullanıldıkça büyür, Sv.3 + geliştirme EVRİM
## -> ikisi de Sv.2 iken aynı karışım ikinci kez yapılınca KAYNAŞIR -> dört uzvu tamamlayan iki kaynaşma SON.
## Tek tarif yeri burasıdır: KATALOG ve denetim buradan okur.

const PAIRS := [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]]
const LIMB: Array[String] = ["TEKER", "YAY", "KANAT", "AĞIZ"]
const TINT: Array[Color] = [Color("a8b4d8"), Color("ff6fb0"), Color("6fe0ff"), Color("ffc52e")]
## Evrim için gereken geliştirme (uzvun sırasıyla).
const NEED: Array[String] = ["yag", "lastik", "uzun", "mama"]
const XP: Array[int] = [0, 36, 140]
## Uzuvlar oynadıkça açılır: bu kadar atıştan sonra.
const OPEN_AT: Array[int] = [0, 5, 14, 26]
const POLES := 5

const DEX: Array[Dictionary] = [
	{"id": "cift_4", "name": "YOL SİLİNDİRİ", "text": "Dört tekerlek, bir köpek. Trafiğe çıkması yasak, eve girmesi serbest.", "rare": 1, "sheet": "gulle_uzuv", "frame": 4},
	{"id": "cift_5", "name": "TRAMBOLİN DAİRE", "text": "Bütün eşya hopluyor. Alt komşu süpürgeyle tavana vuruyor.", "rare": 1, "sheet": "gulle_uzuv", "frame": 5},
	{"id": "cift_6", "name": "TÜY HORTUMU", "text": "Mevsimi geldi, tüy döküyor. Mevsim de döküldü.", "rare": 1, "sheet": "gulle_uzuv", "frame": 6},
	{"id": "cift_7", "name": "KARA MİDE", "text": "Yediği terlik hâlâ içeriden ses veriyor.", "rare": 1, "sheet": "gulle_uzuv", "frame": 7},
	{"id": "tep_8", "name": "ZIPZIP TEKER", "text": "Yedek lastikler kaçtı. Sekerek.", "rare": 1, "sheet": "gulle_uzuv", "frame": 8},
	{"id": "tep_9", "name": "TAVAN PERVANESİ", "text": "Yazın serinletir. Mobilyayı da serinletir.", "rare": 1, "sheet": "gulle_uzuv", "frame": 9},
	{"id": "tep_10", "name": "ÇÖP KAMYONU", "text": "Salondan geçti. Güzergâhı buymuş.", "rare": 1, "sheet": "gulle_uzuv", "frame": 10},
	{"id": "tep_11", "name": "GÖKTEN BULDOK", "text": "Hava durumu: yer yer köpek.", "rare": 2, "sheet": "gulle_uzuv", "frame": 11},
	{"id": "tep_12", "name": "KURBAĞA DİLİ", "text": "Buzdolabını yaladı. Yapıştı. Dolap da ona yapıştı.", "rare": 2, "sheet": "gulle_uzuv", "frame": 12},
	{"id": "tep_13", "name": "HAV DALGASI", "text": "Bir kere havladı, cam çerçeve başka semte taşındı.", "rare": 2, "sheet": "gulle_uzuv", "frame": 13},
	{"id": "evrim_14", "name": "TANK PALETİ", "text": "Artık koltuk onun önünden çekiliyor.", "rare": 3, "sheet": "gulle_uzuv", "frame": 14},
	{"id": "evrim_15", "name": "ROKET YAY", "text": "Duvardan sekince eşyayı kendi buluyor.", "rare": 3, "sheet": "gulle_uzuv", "frame": 15},
	{"id": "evrim_16", "name": "EJDER KANADI", "text": "Geçtiği yer yanıyor. Halı zaten çirkindi.", "rare": 3, "sheet": "gulle_uzuv", "frame": 16},
	{"id": "evrim_17", "name": "İKİNCİ KAFA", "text": "İkisi iki ayrı kokuya gitmek istiyor. Beden ortada.", "rare": 3, "sheet": "gulle_uzuv", "frame": 17},
	{"id": "kay_18", "name": "KAYKAY PARKI", "text": "Teker hiç durmuyor. Durursa korkuyor.", "rare": 4, "sheet": "gulle_uzuv", "frame": 18},
	{"id": "kay_19", "name": "HELİKOPTER PİSTİ", "text": "Oturma odasına iniş izni çıktı.", "rare": 4, "sheet": "gulle_uzuv", "frame": 19},
	{"id": "kay_20", "name": "BELEDİYE GARAJI", "text": "Üç kamyon birden. Çöp yoktu, artık var.", "rare": 4, "sheet": "gulle_uzuv", "frame": 20},
	{"id": "kay_21", "name": "PARAŞÜTSÜZ TABUR", "text": "Atladılar. Paraşütü öbürü taşıyordu.", "rare": 4, "sheet": "gulle_uzuv", "frame": 21},
	{"id": "kay_22", "name": "KIRK DİLLİ KULÜBE", "text": "Kırk dil biliyor, hepsi yaş.", "rare": 4, "sheet": "gulle_uzuv", "frame": 22},
	{"id": "kay_23", "name": "HOPARLÖR KULÜBE", "text": "Şikâyet için kapısını çaldılar. Kapı artık yok.", "rare": 4, "sheet": "gulle_uzuv", "frame": 23},
	{"id": "son_24", "name": "KUYRUĞUNUN KOKUSU", "text": "Kendi kuyruğunu kovaladı. Ev de peşine takıldı.", "rare": 5, "sheet": "gulle_uzuv", "frame": 24},
	{"id": "son_25", "name": "ÜÇ KAFALI BEKÇİ", "text": "Üç kafa, tek kararsızlık. Bastığı yer bodrum oldu.", "rare": 5, "sheet": "gulle_uzuv", "frame": 25},
	{"id": "son_26", "name": "BULDOK(3)(4)(5)...", "text": "Kopyala, yapıştır, yapıştır, yapıştır. Klavye takılmış.", "rare": 5, "sheet": "gulle_uzuv", "frame": 26},
]
const RECIPES: Array[Dictionary] = [
	{"group": "UZUV", "id": "huy_0", "how": "Gri kokulu kutuya köpekle gir.", "name": "TEKER", "does": "Köpek yavaşlamaz, uzağa gider.", "sheet": "gulle_uzuv", "frame": 0},
	{"group": "UZUV", "id": "huy_1", "how": "Pembe kokulu kutuya köpekle gir.", "name": "YAY", "does": "Duvardan hızlanarak seker, yanını sarsar.", "sheet": "gulle_uzuv", "frame": 1},
	{"group": "UZUV", "id": "huy_2", "how": "Mavi kokulu kutuya köpekle gir.", "name": "KANAT", "does": "Çarptığı eşya uçar, öbürlerini kırar.", "sheet": "gulle_uzuv", "frame": 2},
	{"group": "UZUV", "id": "huy_3", "how": "Sarı kokulu kutuya köpekle gir.", "name": "AĞIZ", "does": "Küçük eşyayı bütün yutar, fazla öder.", "sheet": "gulle_uzuv", "frame": 3},
	{"group": "ÇİFT", "id": "cift_4", "how": "İki TEKER takılıyken direkte tur at."},
	{"group": "ÇİFT", "id": "cift_5", "how": "İki YAY takılıyken direkte tur at."},
	{"group": "ÇİFT", "id": "cift_6", "how": "İki KANAT takılıyken direkte tur at."},
	{"group": "ÇİFT", "id": "cift_7", "how": "İki AĞIZ takılıyken direkte tur at."},
	{"group": "KARIŞIM", "id": "tep_8", "how": "TEKER + YAY"},
	{"group": "KARIŞIM", "id": "tep_9", "how": "TEKER + KANAT"},
	{"group": "KARIŞIM", "id": "tep_10", "how": "TEKER + AĞIZ"},
	{"group": "KARIŞIM", "id": "tep_11", "how": "YAY + KANAT"},
	{"group": "KARIŞIM", "id": "tep_12", "how": "YAY + AĞIZ"},
	{"group": "KARIŞIM", "id": "tep_13", "how": "KANAT + AĞIZ"},
	{"group": "EVRİM", "id": "evrim_14", "how": "TEKER Sv.3 + YAĞLI DİREK"},
	{"group": "EVRİM", "id": "evrim_15", "how": "YAY Sv.3 + LASTİK TASMA"},
	{"group": "EVRİM", "id": "evrim_16", "how": "KANAT Sv.3 + UZUN TASMA"},
	{"group": "EVRİM", "id": "evrim_17", "how": "AĞIZ Sv.3 + AĞIR MAMA"},
	{"group": "KAYNAŞMA", "id": "kay_18", "how": "İkisi de Sv.2 iken iki kez ZIPZIP TEKER yap."},
	{"group": "KAYNAŞMA", "id": "kay_19", "how": "İkisi de Sv.2 iken iki kez TAVAN PERVANESİ yap."},
	{"group": "KAYNAŞMA", "id": "kay_20", "how": "İkisi de Sv.2 iken iki kez ÇÖP KAMYONU yap."},
	{"group": "KAYNAŞMA", "id": "kay_21", "how": "İkisi de Sv.2 iken iki kez GÖKTEN BULDOK yap."},
	{"group": "KAYNAŞMA", "id": "kay_22", "how": "İkisi de Sv.2 iken iki kez KURBAĞA DİLİ yap."},
	{"group": "KAYNAŞMA", "id": "kay_23", "how": "İkisi de Sv.2 iken iki kez HAV DALGASI yap."},
	{"group": "SON", "id": "son_24", "how": "KAYKAY PARKI + HOPARLÖR KULÜBE"},
	{"group": "SON", "id": "son_25", "how": "HELİKOPTER PİSTİ + KIRK DİLLİ KULÜBE"},
	{"group": "SON", "id": "son_26", "how": "BELEDİYE GARAJI + PARAŞÜTSÜZ TABUR"},
]

var xp: Array[int] = [0, 0, 0, 0]
var glue: Array[int] = [0, 0, 0, 0, 0, 0]
var ready: Array[bool] = [false, false, false, false, false, false]
var evolved: Array[bool] = [false, false, false, false]
## Takılı uzuvlar, en çok iki; yenisi en eskisini düşürür.
var limbs: Array[int] = []
## Atış sayısı: uzuvları açar, ilk dersi bitirir.
var runs := 0
## Direk başına kulübe: kind -1 boş, 0-5 karışım, 6-9 çift; lv 1-3; fused.
var huts: Array[Dictionary] = []


func _init() -> void:
	for i in POLES:
		huts.append({"kind": -1, "lv": 0, "fused": false})


func rank(i: int) -> int:
	return 3 if xp[i] >= XP[2] else (2 if xp[i] >= XP[1] else 1)


## Sıradaki seviyeye ne kadar kaldı (0-1).
func share(i: int) -> float:
	var at := rank(i)
	return 1.0 if at >= 3 else float(xp[i] - XP[at - 1]) / float(XP[at] - XP[at - 1])


func opened() -> int:
	return OPEN_AT.filter(func(n: int) -> bool: return runs >= n).size()


static func pair(a: int, b: int) -> int:
	if a < 0 or b < 0:
		return -1
	if a == b:
		return 6 + a
	return PAIRS.find([mini(a, b), maxi(a, b)])


## Takılı ikilinin yaptığı şey; iki uzuv yoksa -1.
func kind() -> int:
	return pair(limbs[0], limbs[1]) if limbs.size() == 2 else -1


## Bu kutuya girersen ne olur?
func next_kind(limb: int) -> int:
	return -1 if limbs.is_empty() else pair(limbs[-1], limb)


static func frame_of(what: int, fused := false) -> int:
	return what - 2 if what >= 6 else (18 if fused else 8) + what


static func entry_of(what: int, fused := false) -> String:
	return ("cift_%d" if what >= 6 else "kay_%d" if fused else "tep_%d") % frame_of(what, fused)


static func name_of(entry: String) -> String:
	for item in DEX:
		if item.id == entry:
			return item.name
	return ""


func has(limb: int) -> bool:
	return limb in limbs


func wear(limb: int) -> void:
	limbs.append(limb)
	if limbs.size() > 2:
		limbs.pop_front()


func grow(k: W3Kat, limb: int, amount: int) -> void:
	xp[limb] = mini(XP[2], xp[limb] + amount)
	mature(k)


func mature(k: W3Kat) -> void:
	for i in 4:
		if not evolved[i] and rank(i) == 3 and k.has_up(NEED[i]):
			evolved[i] = true
			k.note(RECIPES[14 + i].id)
			k.shout(LIMB[i] + " > " + name_of(RECIPES[14 + i].id), TINT[i])


## Direkte bir tam tur daha atıldı. {kind, fused, last, lv} döner; iki uzuv yoksa kulübe konuşur, o da yoksa kind -1.
func turned(k: W3Kat, pole: int, first: bool) -> Dictionary:
	var hut := huts[pole]
	var what := kind()
	if what < 0:
		return {"kind": hut.kind, "fused": hut.fused, "last": -1, "lv": hut.lv}
	var speed := 1 + k.lv("egitmen") / 2
	for limb: int in ([limbs[0]] if limbs[0] == limbs[1] else limbs):
		xp[limb] = mini(XP[2], xp[limb] + speed)
	mature(k)
	var row := {"kind": what, "fused": false, "last": -1, "lv": 1}
	k.note(entry_of(what))
	if first and what < 6 and rank(limbs[0]) >= 2 and rank(limbs[1]) >= 2:
		glue[what] = mini(2, glue[what] + 1)
		if glue[what] == 2:
			k.note(entry_of(what, true))
			ready[what] = true
			if ready[5 - what]:
				row.last = mini(what, 5 - what)
				ready[what] = false
				ready[5 - what] = false
				k.note(RECIPES[24 + int(row.last)].id)
	row.fused = what < 6 and glue[what] == 2
	if first:
		hut.lv = mini(3, int(hut.lv) + 1) if hut.kind == what else 1
		hut.kind = what
		hut.fused = row.fused
	row.lv = hut.lv
	return row


func pack() -> Dictionary:
	return {"xp": xp.duplicate(), "glue": glue.duplicate(), "ready": ready.duplicate(), "limbs": limbs.duplicate(), "runs": runs, "huts": huts.duplicate(true), "evolved": evolved.duplicate()}


static func _count(value: Variant, high: float) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= 0 and value <= high


## Bozuk kayıt kabul edilmez; katın sahibi o zaman yeni tasmayla başlar.
func unpack(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	for key: String in ["xp", "glue", "ready", "limbs", "huts"]:
		if not data.get(key) is Array:
			return false
	if data.xp.size() != 4 or data.glue.size() != 6 or data.ready.size() != 6 or data.limbs.size() > 2 or data.huts.size() != POLES or not _count(data.get("runs"), 1e9):
		return false
	if not data.xp.all(func(n: Variant) -> bool: return _count(n, XP[2])) or not data.glue.all(func(n: Variant) -> bool: return _count(n, 2)):
		return false
	if not data.ready.all(func(n: Variant) -> bool: return n is bool) or not data.limbs.all(func(n: Variant) -> bool: return _count(n, 3)):
		return false
	for hut: Variant in data.huts:
		if not hut is Dictionary or not (hut.get("kind") is int or hut.get("kind") is float) or not _count(float(hut.kind) + 1.0, 10) or not _count(hut.get("lv"), 3) or not hut.get("fused") is bool:
			return false
	if data.has("evolved") and (not data.evolved is Array or data.evolved.size() != 4 or not data.evolved.all(func(n: Variant) -> bool: return n is bool)):
		return false
	for i in 4:
		xp[i] = int(data.xp[i])
		evolved[i] = data.evolved[i] if data.has("evolved") else false
	for i in 6:
		glue[i] = int(data.glue[i])
		ready[i] = data.ready[i]
	limbs.clear()
	for limb: Variant in data.limbs:
		limbs.append(int(limb))
	runs = int(data.runs)
	for i in POLES:
		var hut: Dictionary = data.huts[i]
		huts[i] = {"kind": int(hut.kind), "lv": int(hut.lv), "fused": hut.fused and int(hut.kind) < 6}
	return true
