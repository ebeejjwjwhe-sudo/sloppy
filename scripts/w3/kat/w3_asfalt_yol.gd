extends RefCounted
## AKORDİYON ASFALT'ın altındaki sistem: YOL RENKLERİ ve KASİSLER. Katın kendisi w3_kat_asfalt.gd.
## Zincir: her kat (fold) altındaki rengi içine alır -> yan yana iki ayrı renk KARIŞIM, aynı renk ÇİFT -> iki kattan büyük dalga
## koptuğu yerde KASİS bırakır, sonraki turda üstünden geçince kendi kendine fırlatır -> renk kullanıldıkça büyür, Sv.3 + geliştirme EVRİM
## -> iki Sv.2 renk aynı karışımı ikinci kez yapınca KAYNAŞIR (kemer olur) -> dört rengi tamamlayan iki kaynaşma SON.
## Tek tarif yeri burasıdır: KATALOG ve denetim buradan okur.

const PAIRS := [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]]
const MAT: Array[String] = ["TRAMPOLİN", "BUZ", "ZİFT", "TURBO"]
const TINT: Array[Color] = [Color("ff6fb0"), Color("6fe0ff"), Color("9a6cf0"), Color("ffc52e")]
## Evrim için gereken geliştirme (rengin sırasıyla).
const NEED: Array[String] = ["yay", "motor", "prim", "balata"]
const XP: Array[int] = [0, 16, 60]
const LAP := 900.0
const MERGE := 32.0
## Renkler oynadıkça açılır: bu kadar dalgadan sonra.
const OPEN_AT: Array[int] = [0, 3, 8, 14]

const DEX: Array[Dictionary] = [
	{"id": "cift_4", "name": "SÜPER ZIPZIP", "text": "Uçan iki kere daha seker. Sigorta karşılamıyor.", "rare": 1, "sheet": "asfalt_yol", "frame": 4},
	{"id": "cift_5", "name": "BUZ PİSTİ", "text": "Bütün trafik kayar, önüne geleni devirir.", "rare": 1, "sheet": "asfalt_yol", "frame": 5},
	{"id": "cift_6", "name": "KATRAN TOPU", "text": "Önden yuvarlanır, arabaları üstüne yapıştırır.", "rare": 1, "sheet": "asfalt_yol", "frame": 6},
	{"id": "cift_7", "name": "ROKET KÜVET", "text": "Musluktan alev çıktı. Değdiğin uçar.", "rare": 1, "sheet": "asfalt_yol", "frame": 7},
	{"id": "tep_8", "name": "JÖLE YOL", "text": "Yol titrer, arabalar kendi kendine hoplar.", "rare": 1, "sheet": "asfalt_yol", "frame": 8},
	{"id": "tep_9", "name": "SAPAN", "text": "Uçan her araba bir hedefe nişan alır.", "rare": 1, "sheet": "asfalt_yol", "frame": 9},
	{"id": "tep_10", "name": "HAVAİ FİŞEK", "text": "Tepede patlar. İçindekiler alkışlar.", "rare": 2, "sheet": "asfalt_yol", "frame": 10},
	{"id": "tep_11", "name": "DONMUŞ TRAFİK", "text": "Araba buz küpü olur. İçinden geç, kır.", "rare": 2, "sheet": "asfalt_yol", "frame": 11},
	{"id": "tep_12", "name": "KIZAK", "text": "Herkes senin şeridine kayar, sıraya girer.", "rare": 1, "sheet": "asfalt_yol", "frame": 12},
	{"id": "tep_13", "name": "YANARDAĞ", "text": "Yolda üç delik açılır, sırayla püskürür.", "rare": 2, "sheet": "asfalt_yol", "frame": 13},
	{"id": "evrim_14", "name": "DEV YAY", "text": "İkinci zıplayış birinciden yüksek. Fizik istifa etti.", "rare": 3, "sheet": "asfalt_yol", "frame": 14},
	{"id": "evrim_15", "name": "BUZUL", "text": "Kayan araba üç kişiyi devirmeden durmaz.", "rare": 3, "sheet": "asfalt_yol", "frame": 15},
	{"id": "evrim_16", "name": "KATRAN CANAVARI", "text": "Yapışanlar iki kat öder. O da yedikçe konuşur.", "rare": 3, "sheet": "asfalt_yol", "frame": 16},
	{"id": "evrim_17", "name": "ROKET YAKITI", "text": "Uçan araba yanındakini de peşine takar.", "rare": 3, "sheet": "asfalt_yol", "frame": 17},
	{"id": "kay_18", "name": "JELİBON OTOYOL", "text": "Tadı asfalt. Rengi pişmanlık.", "rare": 4, "sheet": "asfalt_yol", "frame": 18},
	{"id": "kay_19", "name": "DEV LANGIRT", "text": "Araba top, sen de biraz topsun.", "rare": 4, "sheet": "asfalt_yol", "frame": 19},
	{"id": "kay_20", "name": "YILBAŞI KAVŞAĞI", "text": "Her tur yeni yıl. Yaşlanıyorsun.", "rare": 4, "sheet": "asfalt_yol", "frame": 20},
	{"id": "kay_21", "name": "DİPFRİZ TÜNELİ", "text": "2009'dan kalma bir minibüs bulundu. İçindekiler iyi.", "rare": 4, "sheet": "asfalt_yol", "frame": 21},
	{"id": "kay_22", "name": "BOBSLED HATTI", "text": "Fren yok. Zaten sorun frendi.", "rare": 4, "sheet": "asfalt_yol", "frame": 22},
	{"id": "kay_23", "name": "SICAK ASFALT", "text": "Belediye dökmüş, hâlâ kaynıyor.", "rare": 4, "sheet": "asfalt_yol", "frame": 23},
	{"id": "son_24", "name": "YOL RULOSU", "text": "Yol halı gibi sarıldı. İçinde kalan oldu.", "rare": 5, "sheet": "asfalt_yol", "frame": 24},
	{"id": "son_25", "name": "TERS HALKA", "text": "Yol takla attı. Cebindekiler düştü.", "rare": 5, "sheet": "asfalt_yol", "frame": 25},
	{"id": "son_26", "name": "OTOBAN HAPŞIRDI", "text": "Çok yaşa. Hepiniz gökte görüşürsünüz.", "rare": 5, "sheet": "asfalt_yol", "frame": 26},
]
const RECIPES: Array[Dictionary] = [
	{"group": "YOL RENGİ", "id": "huy_0", "how": "Pembe yolu katla.", "name": "TRAMPOLİN", "does": "Düşen araba bir daha seker, bir daha öder.", "sheet": "asfalt_yol", "frame": 0},
	{"group": "YOL RENGİ", "id": "huy_1", "how": "Mavi yolu katla.", "name": "BUZ", "does": "Düşen araba kayar, önündekileri devirir.", "sheet": "asfalt_yol", "frame": 1},
	{"group": "YOL RENGİ", "id": "huy_2", "how": "Mor yolu katla.", "name": "ZİFT", "does": "Uçanlar havada birbirine yapışır, fazla öder.", "sheet": "asfalt_yol", "frame": 2},
	{"group": "YOL RENGİ", "id": "huy_3", "how": "Sarı yolu katla.", "name": "TURBO", "does": "Araba roket gibi uçar, hedefi kolay bulur.", "sheet": "asfalt_yol", "frame": 3},
	{"group": "ÇİFT", "id": "cift_4", "how": "Yan yana iki TRAMPOLİN katı."},
	{"group": "ÇİFT", "id": "cift_5", "how": "Yan yana iki BUZ katı."},
	{"group": "ÇİFT", "id": "cift_6", "how": "Yan yana iki ZİFT katı."},
	{"group": "ÇİFT", "id": "cift_7", "how": "Yan yana iki TURBO katı."},
	{"group": "KARIŞIM", "id": "tep_8", "how": "TRAMPOLİN + BUZ"},
	{"group": "KARIŞIM", "id": "tep_9", "how": "TRAMPOLİN + ZİFT"},
	{"group": "KARIŞIM", "id": "tep_10", "how": "TRAMPOLİN + TURBO"},
	{"group": "KARIŞIM", "id": "tep_11", "how": "BUZ + ZİFT"},
	{"group": "KARIŞIM", "id": "tep_12", "how": "BUZ + TURBO"},
	{"group": "KARIŞIM", "id": "tep_13", "how": "ZİFT + TURBO"},
	{"group": "EVRİM", "id": "evrim_14", "how": "TRAMPOLİN Sv.3 + SERT YAY"},
	{"group": "EVRİM", "id": "evrim_15", "how": "BUZ Sv.3 + BÜYÜK MOTOR"},
	{"group": "EVRİM", "id": "evrim_16", "how": "ZİFT Sv.3 + HAVA PRİMİ"},
	{"group": "EVRİM", "id": "evrim_17", "how": "TURBO Sv.3 + KALIN BALATA"},
	{"group": "KAYNAŞMA", "id": "kay_18", "how": "İkisi de Sv.2 iken iki kez JÖLE YOL yap."},
	{"group": "KAYNAŞMA", "id": "kay_19", "how": "İkisi de Sv.2 iken iki kez SAPAN yap."},
	{"group": "KAYNAŞMA", "id": "kay_20", "how": "İkisi de Sv.2 iken iki kez HAVAİ FİŞEK yap."},
	{"group": "KAYNAŞMA", "id": "kay_21", "how": "İkisi de Sv.2 iken iki kez DONMUŞ TRAFİK yap."},
	{"group": "KAYNAŞMA", "id": "kay_22", "how": "İkisi de Sv.2 iken iki kez KIZAK yap."},
	{"group": "KAYNAŞMA", "id": "kay_23", "how": "İkisi de Sv.2 iken iki kez YANARDAĞ yap."},
	{"group": "SON", "id": "son_24", "how": "JELİBON OTOYOL + SICAK ASFALT"},
	{"group": "SON", "id": "son_25", "how": "DEV LANGIRT + BOBSLED HATTI"},
	{"group": "SON", "id": "son_26", "how": "YILBAŞI KAVŞAĞI + DİPFRİZ TÜNELİ"},
]

var xp: Array[int] = [0, 0, 0, 0]
var glue: Array[int] = [0, 0, 0, 0, 0, 0]
var ready: Array[bool] = [false, false, false, false, false, false]
var evolved: Array[bool] = [false, false, false, false]
## Atılan dalga sayısı: renkleri açar, ilk dersi bitirir.
var runs := 0
## Yolda kalan kasisler: {at: turdaki yer, kind: 0-5 karışım, 6-9 çift, lv: 1-3, fused}
var bumps: Array[Dictionary] = []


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


## Karışımın asfalt_yol karesi.
static func frame_of(kind: int, fused := false) -> int:
	return kind - 2 if kind >= 6 else (18 if fused else 8) + kind


static func entry_of(kind: int, fused := false) -> String:
	return ("cift_%d" if kind >= 6 else "kay_%d" if fused else "tep_%d") % frame_of(kind, fused)


static func name_of(entry: String) -> String:
	for item in DEX:
		if item.id == entry:
			return item.name
	return ""


static func tints(kind: int) -> Array[Color]:
	var both: Array[Color] = []
	for m: int in ([kind - 6, kind - 6] if kind >= 6 else PAIRS[kind]):
		both.append(TINT[m])
	return both


func mature(k: W3Kat) -> void:
	for i in 4:
		if not evolved[i] and rank(i) == 3 and k.has_up(NEED[i]):
			evolved[i] = true
			k.note(RECIPES[14 + i].id)
			k.shout(RECIPES[14 + i].how.split(" ")[0] + " > " + name_of(RECIPES[14 + i].id), TINT[i])


## Dalga koptu: yan yana duran katlar karışır. [{kind, fused, last}] döner.
func mix(k: W3Kat, mats: Array[int]) -> Array[Dictionary]:
	runs += 1
	var speed := 1 + k.lv("usta") / 2
	for m in mats:
		if m >= 0:
			xp[m] = mini(XP[2], xp[m] + speed)
	mature(k)
	var out: Array[Dictionary] = []
	for i in mats.size() - 1:
		var kind := pair(mats[i], mats[i + 1])
		if kind < 0 or out.any(func(item: Dictionary) -> bool: return item.kind == kind):
			continue
		var row := {"kind": kind, "fused": false, "last": -1}
		k.note(entry_of(kind))
		if kind < 6 and rank(mats[i]) >= 2 and rank(mats[i + 1]) >= 2:
			glue[kind] = mini(2, glue[kind] + 1)
			if glue[kind] == 2:
				row.fused = true
				k.note(entry_of(kind, true))
				ready[kind] = true
				if ready[5 - kind]:
					row.last = mini(kind, 5 - kind)
					ready[kind] = false
					ready[5 - kind] = false
					k.note(RECIPES[24 + int(row.last)].id)
		out.append(row)
	return out


## Yolda iz bırakır. Yakında kasis varsa onu büyütür, yer yoksa en eskisi düzelir.
func leave(at: float, row: Dictionary, most: int) -> Dictionary:
	at = fposmod(at, LAP)
	for bump in bumps:
		var gap := absf(float(bump.at) - at)
		if minf(gap, LAP - gap) < MERGE:
			bump.lv = mini(3, int(bump.lv) + 1)
			bump.kind = row.kind
			bump.fused = bool(bump.fused) or bool(row.fused)
			return bump
	while bumps.size() >= most:
		bumps.pop_front()
	bumps.append({"at": at, "kind": row.kind, "lv": 1, "fused": row.fused})
	return bumps[-1]


func pack() -> Dictionary:
	return {"xp": xp.duplicate(), "glue": glue.duplicate(), "ready": ready.duplicate(), "runs": runs, "bumps": bumps.duplicate(true)}


static func _count(value: Variant, high: float) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= 0 and value <= high


## Bozuk kayıt kabul edilmez; katın sahibi o zaman yeni yolla başlar.
func unpack(data: Variant) -> bool:
	if not data is Dictionary or not data.get("xp") is Array or not data.get("glue") is Array or not data.get("ready") is Array or not data.get("bumps") is Array:
		return false
	if data.xp.size() != 4 or data.glue.size() != 6 or data.ready.size() != 6 or data.bumps.size() > 12 or not _count(data.get("runs"), 1e9):
		return false
	if not data.xp.all(func(n: Variant) -> bool: return _count(n, XP[2])) or not data.glue.all(func(n: Variant) -> bool: return _count(n, 2)) or not data.ready.all(func(n: Variant) -> bool: return n is bool):
		return false
	for bump: Variant in data.bumps:
		if not bump is Dictionary or not _count(bump.get("at"), LAP) or not _count(bump.get("kind"), 9) or not _count(bump.get("lv"), 3) or not bump.get("fused") is bool:
			return false
	for i in 4:
		xp[i] = int(data.xp[i])
	for i in 6:
		glue[i] = int(data.glue[i])
		ready[i] = data.ready[i]
	runs = int(data.runs)
	bumps.clear()
	for bump: Dictionary in data.bumps:
		bumps.append({"at": float(bump.at), "kind": int(bump.kind), "lv": maxi(1, int(bump.lv)), "fused": bump.fused and int(bump.kind) < 6})
	return true
