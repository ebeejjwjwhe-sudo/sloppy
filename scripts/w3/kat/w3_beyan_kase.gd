extends RefCounted
## Bir önceki belgenin karbon izi yeni belgenin altına geçer.
## Yolcuya parça takmak bu izi değiştirir. İki kaynaşma dört farklı renk taşıyorsa
## son mühür basılır. Bir daha basmak için her ikisini yeniden doldur.
const PAIRS := [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]]
const NEED := ["bant", "mercek", "bozuk", "astar"]
const DEX: Array[Dictionary] = [
	{"id": "tep_4", "name": "KARBON", "text": "Masaya kol ve göz düşer.", "rare": 1, "sheet": "beyan_kase", "frame": 4},
	{"id": "tep_5", "name": "ALTIN EL", "text": "Sıradaki yolcu altın olur.", "rare": 1, "sheet": "beyan_kase", "frame": 5},
	{"id": "tep_6", "name": "EL BAGAJI", "text": "Sonraki yolcu kollu bavul taşır.", "rare": 1, "sheet": "beyan_kase", "frame": 6},
	{"id": "tep_7", "name": "SARRAF", "text": "Her göz ek harç öder.", "rare": 1, "sheet": "beyan_kase", "frame": 7},
	{"id": "tep_8", "name": "ÇİFT DİP", "text": "Bavuldaki gözleri çoğaltır.", "rare": 1, "sheet": "beyan_kase", "frame": 8},
	{"id": "tep_9", "name": "FAZLA KİLO", "text": "Bavul sahibinin harcını katlar.", "rare": 1, "sheet": "beyan_kase", "frame": 9},
	{"id": "cift_10", "name": "EL ELE", "text": "İki yedek kol düşer.", "rare": 2, "sheet": "beyan_kase", "frame": 10},
	{"id": "cift_11", "name": "GÖZ GÖZE", "text": "İki göz birden çıkar.", "rare": 2, "sheet": "beyan_kase", "frame": 11},
	{"id": "cift_12", "name": "ÇİFTE VERGİ", "text": "Harç iki katına çıkar.", "rare": 2, "sheet": "beyan_kase", "frame": 12},
	{"id": "cift_13", "name": "İÇ İÇE", "text": "Bavul ikinci taşıyıcıya da geçer.", "rare": 2, "sheet": "beyan_kase", "frame": 13},
	{"id": "evrim_14", "name": "EL KOY", "text": "Sonraki yolcunun kolunu düzeltir.", "rare": 3, "sheet": "beyan_kase", "frame": 14},
	{"id": "evrim_15", "name": "ÜÇÜNCÜ GÖZ", "text": "Sonraki yolcunun gözünü düzeltir.", "rare": 3, "sheet": "beyan_kase", "frame": 15},
	{"id": "evrim_16", "name": "DARPHANE", "text": "Her üç baskıda bir altın müşteri.", "rare": 3, "sheet": "beyan_kase", "frame": 16},
	{"id": "evrim_17", "name": "TEKERLEKLİ", "text": "Sonraki yolcunun ayağını düzeltir.", "rare": 3, "sheet": "beyan_kase", "frame": 17},
	{"id": "kay_18", "name": "FOTOKOPİ", "text": "Sonraki yolcu deliğe hazır gelir.", "rare": 4, "sheet": "beyan_kase", "frame": 18},
	{"id": "kay_19", "name": "ELDEN ÖDE", "text": "Tepsideki her parça harç öder.", "rare": 4, "sheet": "beyan_kase", "frame": 19},
	{"id": "kay_20", "name": "TUTACAK", "text": "Sonraki yolcunun kolunu düzeltir.", "rare": 4, "sheet": "beyan_kase", "frame": 20},
	{"id": "kay_21", "name": "NAZARLIK", "text": "İki yolcuya birden altın takar.", "rare": 4, "sheet": "beyan_kase", "frame": 21},
	{"id": "kay_22", "name": "RÖNTGEN", "text": "Bavuldan gören gözler dökülür.", "rare": 4, "sheet": "beyan_kase", "frame": 22},
	{"id": "kay_23", "name": "GÜMRÜKSÜZ", "text": "Sonraki iki yolcunun harcını katlar.", "rare": 4, "sheet": "beyan_kase", "frame": 23},
	{"id": "son_24", "name": "TOPLU GEÇİŞ", "text": "Bekleyen iki kişiyi tek paltoya sokar.", "rare": 5, "sheet": "beyan_kase", "frame": 24},
	{"id": "son_25", "name": "BÜYÜK İADE", "text": "Altı parçayı tepsiye geri yağdırır.", "rare": 5, "sheet": "beyan_kase", "frame": 25},
	{"id": "son_26", "name": "KAYIP VALİZ", "text": "Bir yolcuyu ve 30 kişiyi tek bavula koyar.", "rare": 5, "sheet": "beyan_kase", "frame": 26},
]
const RECIPES: Array[Dictionary] = [
	{"group": "MÜREKKEP", "id": "huy_0", "how": "Kapıyı 1 ile indir.", "name": "ONAY", "does": "Bir yedek kol bırakır.", "sheet": "beyan_kase", "frame": 0},
	{"group": "MÜREKKEP", "id": "huy_1", "how": "Kapıyı 2 ile indir.", "name": "KOPYA", "does": "Bir yedek göz bırakır.", "sheet": "beyan_kase", "frame": 1},
	{"group": "MÜREKKEP", "id": "huy_2", "how": "Kapıyı 3 ile indir.", "name": "HARÇ", "does": "Koparılan parçaları paraya çevirir.", "sheet": "beyan_kase", "frame": 2},
	{"group": "MÜREKKEP", "id": "huy_3", "how": "Kapıyı 4 ile indir.", "name": "BAVUL", "does": "Yolcuyu bavul yapar, sonraki taşır.", "sheet": "beyan_kase", "frame": 3},
	{"group": "TEPKİME", "id": "tep_4", "how": "ONAY + KOPYA"},
	{"group": "TEPKİME", "id": "tep_5", "how": "ONAY + HARÇ"},
	{"group": "TEPKİME", "id": "tep_6", "how": "ONAY + BAVUL"},
	{"group": "TEPKİME", "id": "tep_7", "how": "KOPYA + HARÇ"},
	{"group": "TEPKİME", "id": "tep_8", "how": "KOPYA + BAVUL"},
	{"group": "TEPKİME", "id": "tep_9", "how": "HARÇ + BAVUL"},
	{"group": "ÇİFT", "id": "cift_10", "how": "Arka arkaya iki ONAY."},
	{"group": "ÇİFT", "id": "cift_11", "how": "Arka arkaya iki KOPYA."},
	{"group": "ÇİFT", "id": "cift_12", "how": "Arka arkaya iki HARÇ."},
	{"group": "ÇİFT", "id": "cift_13", "how": "Arka arkaya iki BAVUL."},
	{"group": "EVRİM", "id": "evrim_14", "how": "ONAY Sv.3 + KOL BANDI"},
	{"group": "EVRİM", "id": "evrim_15", "how": "KOPYA Sv.3 + MERCEK"},
	{"group": "EVRİM", "id": "evrim_16", "how": "HARÇ Sv.3 + BOZUKLUK"},
	{"group": "EVRİM", "id": "evrim_17", "how": "BAVUL Sv.3 + ASTAR"},
	{"group": "KAYNAŞMA", "id": "kay_18", "how": "İkisi de Sv.2 iken iki kez KARBON yap."},
	{"group": "KAYNAŞMA", "id": "kay_19", "how": "İkisi de Sv.2 iken iki kez ALTIN EL yap."},
	{"group": "KAYNAŞMA", "id": "kay_20", "how": "İkisi de Sv.2 iken iki kez EL BAGAJI yap."},
	{"group": "KAYNAŞMA", "id": "kay_21", "how": "İkisi de Sv.2 iken iki kez SARRAF yap."},
	{"group": "KAYNAŞMA", "id": "kay_22", "how": "İkisi de Sv.2 iken iki kez ÇİFT DİP yap."},
	{"group": "KAYNAŞMA", "id": "kay_23", "how": "İkisi de Sv.2 iken iki kez FAZLA KİLO yap."},
	{"group": "SON", "id": "son_24", "how": "FOTOKOPİ + GÜMRÜKSÜZ"},
	{"group": "SON", "id": "son_25", "how": "ELDEN ÖDE + RÖNTGEN"},
	{"group": "SON", "id": "son_26", "how": "TUTACAK + NAZARLIK"},
]

var xp: Array[int] = [0, 0, 0, 0]
var glue: Array[int] = [0, 0, 0, 0, 0, 0]
var ready: Array[bool] = [false, false, false, false, false, false]
var evolved: Array[bool] = [false, false, false, false]
var selected := 0
var under := -1
var wall := -1
var order := 0


func rank(i: int) -> int:
	return 3 if xp[i] >= 16 else (2 if xp[i] >= 5 else 1)


func pair(a: int, b: int) -> int:
	if a < 0:
		return -1
	if a == b:
		return 6 + b
	return PAIRS.find([mini(a, b), maxi(a, b)])


func mature(k: W3Kat) -> void:
	for i in 4:
		if not evolved[i] and rank(i) == 3 and k.has_up(NEED[i]):
			evolved[i] = true
			k.note(RECIPES[14 + i].id)


func imprint(k: W3Kat, ink: int) -> Dictionary:
	var old := under
	var p := pair(old, ink)
	under = ink
	xp[ink] = mini(16, xp[ink] + 1)
	mature(k)
	var mix := -1
	var last := -1
	if p >= 0:
		k.note(RECIPES[4 + p].id)
		if p < 6 and rank(ink) >= 2 and rank(old) >= 2:
			glue[p] = mini(2, glue[p] + 1)
			if glue[p] == 2:
				mix = p
				k.note(RECIPES[18 + p].id)
				ready[p] = true
				if ready[5 - p]:
					last = mini(p, 5 - p)
					ready[p] = false
					ready[5 - p] = false
					k.note(RECIPES[24 + last].id)
	return {"pair": p, "mix": mix, "last": last}


func pack() -> Dictionary:
	return {"xp": xp.duplicate(), "glue": glue.duplicate(), "ready": ready.duplicate(),
		"selected": selected, "under": under, "wall": wall, "order": order}


func _in_range(value: Variant, low: int, high: int) -> bool:
	return (value is int or value is float) and value >= low and value <= high and value == int(value)


## Yalnız tam ve mümkün bir kayıt kabul edilir. Çağıran her seferinde yeni takım kurar.
func unpack(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	for key: String in ["xp", "glue", "ready"]:
		if not data.get(key) is Array or data[key].size() != (4 if key == "xp" else 6):
			return false
	for key: String in ["selected", "under", "wall", "order"]:
		if not _in_range(data.get(key), -1 if key in ["under", "wall"] else 0, 6 if key == "wall" else 3):
			return false
	for n: Variant in data.xp:
		if not _in_range(n, 0, 16):
			return false
	for i in 6:
		if not _in_range(data.glue[i], 0, 2) or not data.ready[i] is bool:
			return false
		if data.ready[i] and (data.glue[i] < 2 or data.ready[5 - i]):
			return false
		if data.glue[i] > 0 and (data.xp[PAIRS[i][0]] < 5 or data.xp[PAIRS[i][1]] < 5):
			return false
	xp.assign(data.xp)
	glue.assign(data.glue)
	ready.assign(data.ready)
	selected = int(data.selected)
	under = int(data.under)
	wall = int(data.wall)
	order = int(data.order)
	return true
