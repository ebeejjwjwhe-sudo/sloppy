extends RefCounted
## Nefes kalırsa yarım söz bırakırız. İki ayrı Sv.2 kelime kaynaşır.
## Kaynaşmayı sakla. Kalan iki kelimeyi kaynaştırınca dördü birden söylenir.
const WORDS := ["KOL", "BURUN", "DİL", "HAP"]
const PAIRS := [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]]
const NEED := ["avuc", "kemer", "sakiz", "dis"]
const GATES := [0, 30, 48, 66]
## Kelimenin Sv.2 ve Sv.3 eşiği.
const XP := [10, 30]
const DEX: Array[Dictionary] = [
	{"id": "bir0", "name": "MANDAL", "sheet": "hece_rozet", "frame": 4, "text": "El burna konanları köprünün başında kapar.", "rare": 1},
	{"id": "bir1", "name": "AVUÇ İÇİ", "sheet": "hece_rozet", "frame": 5, "text": "Dilin ucundaki el uzaktakini de tutar.", "rare": 1},
	{"id": "bir2", "name": "ISIRAN EL", "sheet": "hece_rozet", "frame": 6, "text": "Avucunda diş çıkar. Koca bir lokma koparır.", "rare": 1},
	{"id": "bir3", "name": "KAYDIRAK", "sheet": "hece_rozet", "frame": 7, "text": "Köprüye yapışanları dil sıyırır.", "rare": 1},
	{"id": "bir4", "name": "BURUN DİŞİ", "sheet": "hece_rozet", "frame": 8, "text": "Köprüde kayana çene kapanır.", "rare": 1},
	{"id": "bir5", "name": "DİL AVCISI", "sheet": "hece_rozet", "frame": 9, "text": "Dili çeken ağız yol üstündekileri de yutar.", "rare": 1},
	{"id": "kek0", "name": "KOL KOLA", "sheet": "hece_rozet", "frame": 10, "text": "İkinci el yukarıyı da tarar.", "rare": 2},
	{"id": "kek1", "name": "ÇİFTE DELİK", "sheet": "hece_rozet", "frame": 11, "text": "Ayrı yükseklikte iki köprü kurar.", "rare": 2},
	{"id": "kek2", "name": "ÇATAL DİL", "sheet": "hece_rozet", "frame": 12, "text": "İkinci dil yerden yüksek avları toplar.", "rare": 2},
	{"id": "kek3", "name": "HAP HAP", "sheet": "hece_rozet", "frame": 13, "text": "Çift çene iki katı birden ısırır.", "rare": 2},
	{"id": "evrim0", "name": "VANTUZ", "sheet": "hece_rozet", "frame": 14, "text": "Avuç uzarken yakınındakini çeker.", "rare": 3},
	{"id": "evrim1", "name": "KAYAK PİSTİ", "sheet": "hece_rozet", "frame": 15, "text": "Burun daha uzun kalır ve uzağı da çeker.", "rare": 3},
	{"id": "evrim2", "name": "MACUN", "sheet": "hece_rozet", "frame": 16, "text": "Yapışanların komşusu da yapışır.", "rare": 3},
	{"id": "evrim3", "name": "AZI DİŞİ", "sheet": "hece_rozet", "frame": 17, "text": "Çene kapanırken ikinci bir halka ısırır.", "rare": 3},
	{"id": "kay0", "name": "ASANSÖR", "sheet": "hece_rozet", "frame": 18, "text": "Köprüden kayanlar havadakileri de indirir.", "rare": 4},
	{"id": "kay1", "name": "ELDİVEN", "sheet": "hece_rozet", "frame": 19, "text": "Yapışan her av el kadar yer daha tutar.", "rare": 4},
	{"id": "kay2", "name": "KURT KAPANI", "sheet": "hece_rozet", "frame": 20, "text": "Avuç kapanınca en yakın kaçak da yakalanır.", "rare": 4},
	{"id": "kay3", "name": "SÜMÜK", "sheet": "hece_rozet", "frame": 21, "text": "Köprüden kayanlar yere yapışır. Sıradaki söz toplar.", "rare": 4},
	{"id": "kay4", "name": "KOKU BANDI", "sheet": "hece_rozet", "frame": 22, "text": "Çene köprünün çevresini de süpürür.", "rare": 4},
	{"id": "kay5", "name": "DİLİM DİLİM", "sheet": "hece_rozet", "frame": 23, "text": "Dile değenler bir sonraki söze nefes verir.", "rare": 4},
	{"id": "son0", "name": "YAYIN KOPTU", "sheet": "hece_rozet", "frame": 24, "text": "Bütün avları tek bir alt yazıya dizer ve yutar.", "rare": 5},
	{"id": "son1", "name": "ŞEKERLEME", "sheet": "hece_rozet", "frame": 25, "text": "Bütün avlar altına dönüşür. Nefes dolar.", "rare": 5},
	{"id": "son2", "name": "SON LOKMA", "sheet": "hece_rozet", "frame": 26, "text": "Sahneyi ısırır, ardından yeni bir sürü çağırır.", "rare": 5},
]

const RECIPES: Array[Dictionary] = [
	{"group": "KELİME", "id": "huy_0", "how": "1 ile seç. Basılı tut, bırak.", "name": "KOL", "sheet": "hece_rozet", "frame": 0, "does": "Uza, değince bırak. Avuç kapanır."},
	{"group": "KELİME", "id": "huy_1", "how": "2 ile seç. Basılı tut, bırak.", "name": "BURUN", "sheet": "hece_rozet", "frame": 1, "does": "Köprü kur. Üstüne düşenler ağza kayar."},
	{"group": "KELİME", "id": "huy_2", "how": "3 ile seç. Basılı tut, bırak.", "name": "DİL", "sheet": "hece_rozet", "frame": 2, "does": "Yere ser. Yapışanları bırakınca topla."},
	{"group": "KELİME", "id": "huy_3", "how": "4 ile seç. Basılı tut, bırak.", "name": "HAP", "sheet": "hece_rozet", "frame": 3, "does": "Çeneyi aç. Bırakınca çevresini ısırır."},
	{"group": "BİRLEŞİK", "id": "bir0", "how": "KOL + BURUN. Nefes bitmeden bırak."},
	{"group": "BİRLEŞİK", "id": "bir1", "how": "KOL + DİL. Nefes bitmeden bırak."},
	{"group": "BİRLEŞİK", "id": "bir2", "how": "KOL + HAP. Nefes bitmeden bırak."},
	{"group": "BİRLEŞİK", "id": "bir3", "how": "BURUN + DİL. Nefes bitmeden bırak."},
	{"group": "BİRLEŞİK", "id": "bir4", "how": "BURUN + HAP. Nefes bitmeden bırak."},
	{"group": "BİRLEŞİK", "id": "bir5", "how": "DİL + HAP. Nefes bitmeden bırak."},
	{"group": "KEKEME", "id": "kek0", "how": "İki kez KOL. Nefes bitmeden bırak."},
	{"group": "KEKEME", "id": "kek1", "how": "İki kez BURUN. Nefes bitmeden bırak."},
	{"group": "KEKEME", "id": "kek2", "how": "İki kez DİL. Nefes bitmeden bırak."},
	{"group": "KEKEME", "id": "kek3", "how": "İki kez HAP. Nefes bitmeden bırak."},
	{"group": "EVRİM", "id": "evrim0", "how": "KOL Sv.3 + GENİŞ AVUÇ"},
	{"group": "EVRİM", "id": "evrim1", "how": "BURUN Sv.3 + KEMER"},
	{"group": "EVRİM", "id": "evrim2", "how": "DİL Sv.3 + SAKIZ"},
	{"group": "EVRİM", "id": "evrim3", "how": "HAP Sv.3 + KÖPEK DİŞİ"},
	{"group": "KAYNAŞMA", "id": "kay0", "how": "KOL Sv.2 + BURUN Sv.2"},
	{"group": "KAYNAŞMA", "id": "kay1", "how": "KOL Sv.2 + DİL Sv.2"},
	{"group": "KAYNAŞMA", "id": "kay2", "how": "KOL Sv.2 + HAP Sv.2"},
	{"group": "KAYNAŞMA", "id": "kay3", "how": "BURUN Sv.2 + DİL Sv.2"},
	{"group": "KAYNAŞMA", "id": "kay4", "how": "BURUN Sv.2 + HAP Sv.2"},
	{"group": "KAYNAŞMA", "id": "kay5", "how": "DİL Sv.2 + HAP Sv.2"},
	{"group": "SON SÖZ", "id": "son0", "how": "ASANSÖR + DİLİM DİLİM"},
	{"group": "SON SÖZ", "id": "son1", "how": "ELDİVEN + KOKU BANDI"},
	{"group": "SON SÖZ", "id": "son2", "how": "KURT KAPANI + SÜMÜK"},
]

# F2'nin ilk sekiz boş yerinde her türden örnek ve üç son söz var.
const DEMOS: Array[Dictionary] = [
	{"id": "manset", "name": "MANŞET / SON DAKİKA"},
	{"id": "son0", "name": "YAYIN KOPTU"},
	{"id": "son1", "name": "ŞEKERLEME"},
	{"id": "son2", "name": "SON LOKMA"},
	{"id": "bir2", "name": "BİRLEŞİK / ISIRAN EL"},
	{"id": "kek2", "name": "KEKEME / ÇATAL DİL"},
	{"id": "evrim0", "name": "EVRİM / VANTUZ"},
	{"id": "kay3", "name": "KAYNAŞMA / SÜMÜK"},
	{"id": "huy_1", "name": "KELİME / BURUN"},
	{"id": "huy_0", "name": "KELİME / KOL"},
	{"id": "huy_2", "name": "KELİME / DİL"},
	{"id": "huy_3", "name": "KELİME / HAP"},
	{"id": "bir0", "name": "BİRLEŞİK / MANDAL"},
	{"id": "bir1", "name": "BİRLEŞİK / AVUÇ İÇİ"},
	{"id": "bir3", "name": "BİRLEŞİK / KAYDIRAK"},
	{"id": "bir4", "name": "BİRLEŞİK / BURUN DİŞİ"},
	{"id": "bir5", "name": "BİRLEŞİK / DİL AVCISI"},
	{"id": "kek0", "name": "KEKEME / KOL KOLA"},
	{"id": "kek1", "name": "KEKEME / ÇİFTE DELİK"},
	{"id": "kek3", "name": "KEKEME / HAP HAP"},
	{"id": "evrim1", "name": "EVRİM / KAYAK PİSTİ"},
	{"id": "evrim2", "name": "EVRİM / MACUN"},
	{"id": "evrim3", "name": "EVRİM / AZI DİŞİ"},
	{"id": "kay0", "name": "KAYNAŞMA / ASANSÖR"},
	{"id": "kay1", "name": "KAYNAŞMA / ELDİVEN"},
	{"id": "kay2", "name": "KAYNAŞMA / KURT KAPANI"},
	{"id": "kay4", "name": "KAYNAŞMA / KOKU BANDI"},
	{"id": "kay5", "name": "KAYNAŞMA / DİLİM DİLİM"},
]

var age := 0.0
var selected := 0
var xp: Array[int] = [0, 0, 0, 0]
var ready: Array[bool] = [false, false, false, false, false, false]
var half := -1
var left := 0.0


func open_count() -> int:
	return 4 if age >= GATES[3] else 3 if age >= GATES[2] else 2 if age >= GATES[1] else 1


func level(n: int) -> int:
	return 3 if xp[n] >= XP[1] else 2 if xp[n] >= XP[0] else 1


func evolved(k: W3Kat, n: int) -> bool:
	return level(n) == 3 and k.lv(NEED[n]) > 0


func pair(a: int, b: int) -> int:
	return PAIRS.find([mini(a, b), maxi(a, b)]) if a >= 0 and b >= 0 and a != b else -1


func next_pair() -> int:
	for i in 6:
		if ready[i]:
			return 5 - i
	return -1


func tick(k: W3Kat, delta: float) -> void:
	# İş zincirinde kelimeyi saat değil iş açar (W3KatHece.asked).
	if not k.game.vardiya.chain:
		var before := open_count()
		age = minf(66.0, age + delta)
		if before != open_count():
			_opened(k)
	if not k.event("tekrar"):
		left = maxf(0.0, left - delta)
	if left <= 0.0:
		half = -1
	if k.pad.digit in range(1, open_count() + 1):
		selected = k.pad.digit - 1
	elif k.pad.alt:
		selected = (selected + 1) % open_count()


func _opened(k: W3Kat) -> void:
	selected = open_count() - 1
	half = -1
	k.shout("YENİ KELİME: " + str(WORDS[selected]))


func unlock(k: W3Kat, count: int) -> void:
	if open_count() < count:
		age = GATES[count - 1]
		_opened(k)


## Sabit tutulan ilk yarı, oyuncu basılıyken süresi dolsa da kaybolmaz.
func plan(a: int, b: int) -> Dictionary:
	var p := pair(a, b)
	var fuse := p >= 0 and level(a) >= 2 and level(b) >= 2
	var last := mini(p, 5 - p) if fuse and ready[5 - p] else -1
	var icon := b
	if a == b:
		icon = 10 + b
	elif p >= 0:
		icon = (18 if fuse else 4) + p
	if last >= 0:
		icon = 24 + last
	return {"a": a, "b": b, "pair": p, "mix": p if fuse else -1, "last": last, "icon": icon}


func title(icon: int) -> String:
	return WORDS[icon] if icon < 4 else DEX[icon - 4].name


func finish(k: W3Kat, act: Dictionary, hit: bool, air: bool, at: Vector2) -> void:
	var b: int = act.b
	var p: int = act.pair
	var m: int = act.mix
	var last: int = act.last
	if hit:
		xp[b] = mini(XP[1], xp[b] + 1)
		if evolved(k, b) and int(k.game.progress.dex.get(k.id + ":evrim" + str(b), 0)) == 0:
			k.note("evrim" + str(b), at)
		if p >= 0:
			k.note("bir" + str(p), at)
		elif act.a == b:
			k.note("kek" + str(b), at)
		if m >= 0:
			k.note("kay" + str(m), at)
			ready[m] = last < 0
			if last >= 0:
				ready[5 - m] = false
				k.note("son" + str(last), at)
	half = b if air and open_count() > 1 else -1
	left = 2.8 + k.up("ara")


## Manşet bitti: haberi getiren söz büyür ve yarım söz olarak ağızda bekler.
func reward(n: int) -> void:
	if n >= open_count():
		return
	xp[n] = mini(XP[1], xp[n] + 2)
	if open_count() > 1:
		half = n
		left = 5.0


func pack() -> Dictionary:
	return {"age": age, "selected": selected, "xp": xp.duplicate(), "ready": ready.duplicate()}


static func _valid(n: Variant, limit: int, integer := true) -> bool:
	return (n is int or n is float) and is_finite(float(n)) and n >= 0 and n <= limit and (not integer or n == int(n))


func unpack(data: Variant) -> bool:
	if not data is Dictionary or not _valid(data.get("age"), 66, false) or not _valid(data.get("selected"), 3):
		return false
	if not data.get("xp") is Array or data.xp.size() != 4 or not data.get("ready") is Array or data.ready.size() != 6:
		return false
	age = float(data.age)
	selected = int(data.selected)
	if selected >= open_count():
		return false
	for i in 4:
		if not _valid(data.xp[i], XP[1]) or (i >= open_count() and data.xp[i] != 0):
			return false
		xp[i] = int(data.xp[i])
	for i in 6:
		if not data.ready[i] is bool:
			return false
		if data.ready[i] and (level(PAIRS[i][0]) < 2 or level(PAIRS[i][1]) < 2 or data.ready[5 - i]):
			return false
		ready[i] = data.ready[i]
	return true


func demo(k: W3Kat, key: String) -> void:
	age = 66.0
	left = 3600.0
	for i in RECIPES.size():
		if RECIPES[i].id != key:
			continue
		if i < 4:
			selected = i
		elif i < 10 or i >= 18:
			var p := i - 4 if i < 10 else (i - 18) % 6
			half = PAIRS[p][0]
			selected = PAIRS[p][1]
			if i >= 18:
				xp.fill(XP[0])
			if i >= 24:
				ready[5 - p] = true
		elif i < 14:
			selected = i - 10
			half = selected
		else:
			selected = i - 14
			xp[selected] = XP[1]
			k.game.progress.boards[k.id + ":" + NEED[selected]] = maxi(1, k.lv(NEED[selected]))
		return
