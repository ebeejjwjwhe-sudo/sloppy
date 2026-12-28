extends RefCounted
## ETİKET SÖKME'nin altındaki sistem: YAPIŞKANLAR ve RULO RAFI. Katın kendisi w3_kat_etiket.gd, burada "k".
## Zincir: her etiketin kenar rengi YAPIŞKANIDIR -> yumağa arka arkaya giren iki ayrı renk TEPKİME verir, aynı renk yarım tutar
## -> bırakılan yumak rafa gider, en çok hangi renkse o RULO'yu büyütür -> rulo sağ tıkla eşyanın üstüne salınır, kendi usulüyle söker
## -> Sv.3 + geliştirme AĞDA (evrim) -> Sv.2 iki ayrı rulo KAYNAŞIR -> iki ayrı kaynaşmış rulo SON KAYNAŞMA.
## Tek tarif yeri burasıdır: KATALOG'un TARİFLER sekmesi, raf ve denetim buradan okur. Bulunanlar DEX'e (note) yazılır.

const ORDER: Array[String] = ["sakiz", "bal", "sumuk", "cirt"]
const GLUES: Dictionary = {
	"sakiz": {"name": "SAKIZ", "tint": Color("ff7fb6")},
	"bal": {"name": "BAL", "tint": Color("ffc23a")},
	"sumuk": {"name": "SÜMÜK", "tint": Color("7ddb4a")},
	"cirt": {"name": "CIRT CIRT", "tint": Color("5fb4ff")},
}
## Sıra etiket_rulo sayfasının sırasıdır (evrimler ayrıca +4). wait: dolma süresi (sn).
const ROLLS: Dictionary = {
	"sakiz": {"name": "SAKIZ TOPU", "text": "Eşyanın üstünde seker, değdiğini söker.", "up": "avuc", "evo": "BALON SAKIZ", "evo_text": "Sektikçe şişer, sonunda patlar. Çevresinde etiket kalmaz.", "wait": 9.0},
	"bal": {"name": "BAL KAVANOZU", "text": "Farenin olduğu yere dökülür, çevredekileri kendine çeker.", "up": "kagit", "evo": "KOVAN", "evo_text": "Arılar çıkar, her biri bir etiketi kapıp götürür.", "wait": 10.0},
	"sumuk": {"name": "SÜMÜK YAĞMURU", "text": "Yukarıdan damlar, aktığı yolu temizler.", "up": "tirnak", "evo": "DEV SALYANGOZ", "evo_text": "Eşyanın üstünden geçer. Alttaki katları da götürür.", "wait": 10.0},
	"cirt": {"name": "CIRT ŞERİDİ", "text": "Farenin hizasında bir sırayı boydan boya yırtar.", "up": "seri", "evo": "FERMUAR", "evo_text": "Eşyanın fermuarını açar. En üstteki kat komple soyulur.", "wait": 9.0},
}
## Yumağa arka arkaya giren iki ayrı renk. Sıra etiket_tepki sayfasının sırasıdır (4 yapışkandan sonra).
const REACTS: Dictionary = {
	"sakiz+bal": {"id": "seker", "name": "ŞEKERLEME", "text": "Yumağa fazladan para yapışır.", "tint": Color("ffa07a")},
	"sakiz+sumuk": {"id": "balon", "name": "BALON PATLADI", "text": "En yakın iki etiket de yumağa uçar.", "tint": Color("c8f0a0")},
	"sakiz+cirt": {"id": "lastik", "name": "LASTİK", "text": "Yumak yeniden yapışkan olur, daha çok toplar.", "tint": Color("c79bff")},
	"bal+sumuk": {"id": "surup", "name": "ŞURUP", "text": "Çevredeki etiketler gevşer, bedavaya kalkar.", "tint": Color("e0d050")},
	"bal+cirt": {"id": "ari", "name": "ARI SOKTU", "text": "Ortadaki en pahalı etiket acıyla sıçrar, yumağa girer.", "tint": Color("ffe07a")},
	"sumuk+cirt": {"id": "kivilcim", "name": "KIVILCIM", "text": "Aynı renkten üç etiket daha kopar gelir.", "tint": Color("7affd8")},
}
const MIXES: Dictionary = {
	"sakiz+bal": {"name": "ŞEKER AĞDASI", "text": "Kocaman bir ağda yayılır, bir çekişte hepsini söker. İki kat öder.", "tint": Color("ffa07a"), "wait": 11.0},
	"sakiz+sumuk": {"name": "SAKIZ CANAVARI", "text": "Zıplar, yer, yedikçe büyür.", "tint": Color("c8f0a0"), "wait": 13.0},
	"sakiz+cirt": {"name": "LASTİK SAPAN", "text": "Beş atış yapar, her biri bir öbeği uçurur.", "tint": Color("c79bff"), "wait": 10.0},
	"bal+sumuk": {"name": "YAPIŞ YAPIŞ EL", "text": "En büyük etiketlere şaplak atar, altındakilerle kaldırır.", "tint": Color("e0d050"), "wait": 10.0},
	"bal+cirt": {"name": "SİNEK KÂĞIDI", "text": "Tavandan sarkar. Etiketler kendileri gelip yapışır.", "tint": Color("ffe07a"), "wait": 13.0},
	"sumuk+cirt": {"name": "KEDİ DİLİ", "text": "Aşağıdan yukarı yalar. Pütürlü, kat kat söker.", "tint": Color("7affd8"), "wait": 10.0},
}
## İki kaynaşmış rulonun ORTAK yapışkanı belirler; ortak yoksa DERİ olur.
const LASTS: Dictionary = {
	"deri": {"glues": ["sakiz", "bal", "sumuk", "cirt"], "name": "DERİ DEĞİŞTİRME", "text": "Eşya yılan gibi soyunur. Bütün etiketler tek parça çıkar, iki kat öder.", "tint": Color("ffd9b0"), "wait": 16.0},
	"delik": {"glues": ["sakiz", "bal"], "name": "YAPIŞKAN DELİK", "text": "Eşyadakini de başka bilgisayarların etiketlerini de yutar.", "tint": Color("b48cff"), "wait": 17.0},
	"tirnak": {"glues": ["sumuk", "cirt"], "name": "DEV TIRNAK", "text": "Üç kere kazır. Sesi yan odadan duyulur.", "tint": Color("ff9a86"), "wait": 14.0},
}
const RECIPES: Array[Dictionary] = [
	{"group": "YAPIŞKAN", "id": "huy_sakiz", "name": "SAKIZ", "how": "Kenarı pembe etiket.", "does": "Aynı renk art arda gelirse yarım tutar, yumak uzar.", "sheet": "etiket_tepki", "frame": 0},
	{"group": "YAPIŞKAN", "id": "huy_bal", "name": "BAL", "how": "Kenarı sarı etiket.", "does": "Başka renkten sonra gelirse TEPKİME olur.", "sheet": "etiket_tepki", "frame": 1},
	{"group": "YAPIŞKAN", "id": "huy_sumuk", "name": "SÜMÜK", "how": "Kenarı yeşil etiket.", "does": "Yumakta en çok hangi renk varsa rafta o rulo büyür.", "sheet": "etiket_tepki", "frame": 2},
	{"group": "YAPIŞKAN", "id": "huy_cirt", "name": "CIRT CIRT", "how": "Kenarı mavi etiket.", "does": "Sağ tık: dolu ruloyu eşyanın üstüne salar.", "sheet": "etiket_tepki", "frame": 3},
	{"group": "TEPKİME", "id": "tep_seker", "how": "Yumağa SAKIZ ile BAL arka arkaya girsin."},
	{"group": "TEPKİME", "id": "tep_balon", "how": "Yumağa SAKIZ ile SÜMÜK arka arkaya girsin."},
	{"group": "TEPKİME", "id": "tep_lastik", "how": "Yumağa SAKIZ ile CIRT CIRT arka arkaya girsin."},
	{"group": "TEPKİME", "id": "tep_surup", "how": "Yumağa BAL ile SÜMÜK arka arkaya girsin."},
	{"group": "TEPKİME", "id": "tep_ari", "how": "Yumağa BAL ile CIRT CIRT arka arkaya girsin."},
	{"group": "TEPKİME", "id": "tep_kivilcim", "how": "Yumağa SÜMÜK ile CIRT CIRT arka arkaya girsin."},
	{"group": "RULO", "id": "rulo_sakiz", "how": "Yumağın çoğu SAKIZ olsun (en az üç), rafa bırak."},
	{"group": "RULO", "id": "rulo_bal", "how": "Yumağın çoğu BAL olsun (en az üç), rafa bırak."},
	{"group": "RULO", "id": "rulo_sumuk", "how": "Yumağın çoğu SÜMÜK olsun (en az üç), rafa bırak."},
	{"group": "RULO", "id": "rulo_cirt", "how": "Yumağın çoğu CIRT CIRT olsun (en az üç), rafa bırak."},
	{"group": "EVRİM", "id": "evrim_sakiz", "how": "Sakız Topu Sv.3 + GENİŞ AVUÇ."},
	{"group": "EVRİM", "id": "evrim_bal", "how": "Bal Kavanozu Sv.3 + KUŞE KÂĞIT."},
	{"group": "EVRİM", "id": "evrim_sumuk", "how": "Sümük Yağmuru Sv.3 + UZUN TIRNAK."},
	{"group": "EVRİM", "id": "evrim_cirt", "how": "Cırt Şeridi Sv.3 + YUMAK PRİMİ."},
	{"group": "KAYNAŞMA", "id": "kay_sakiz+bal", "how": "Rafta Sv.2 SAKIZ ile Sv.2 BAL rulosu. Sonra [F]."},
	{"group": "KAYNAŞMA", "id": "kay_sakiz+sumuk", "how": "Rafta Sv.2 SAKIZ ile Sv.2 SÜMÜK rulosu. Sonra [F]."},
	{"group": "KAYNAŞMA", "id": "kay_sakiz+cirt", "how": "Rafta Sv.2 SAKIZ ile Sv.2 CIRT rulosu. Sonra [F]."},
	{"group": "KAYNAŞMA", "id": "kay_bal+sumuk", "how": "Rafta Sv.2 BAL ile Sv.2 SÜMÜK rulosu. Sonra [F]."},
	{"group": "KAYNAŞMA", "id": "kay_bal+cirt", "how": "Rafta Sv.2 BAL ile Sv.2 CIRT rulosu. Sonra [F]."},
	{"group": "KAYNAŞMA", "id": "kay_sumuk+cirt", "how": "Rafta Sv.2 SÜMÜK ile Sv.2 CIRT rulosu. Sonra [F]."},
	{"group": "SON KAYNAŞMA", "id": "son_deri", "how": "Kaynaşmış iki rulo, dört yapışkan bir arada. Örnek: SAKIZ+BAL ile SÜMÜK+CIRT."},
	{"group": "SON KAYNAŞMA", "id": "son_delik", "how": "Kaynaşmış iki rulo, ortak yapışkanları SAKIZ ya da BAL."},
	{"group": "SON KAYNAŞMA", "id": "son_tirnak", "how": "Kaynaşmış iki rulo, ortak yapışkanları SÜMÜK ya da CIRT."},
]

const FUSE := 2
const EVOLVE := 3
const MOST := 5
## Sv.1 -> 2, 2 -> 3... için rulonun yuttuğu toplam etiket.
const XP_AT: Array[int] = [0, 30, 90, 200, 420]
## Yeni rulo için yumakta en az bu kadar aynı renk olmalı.
const BORN := 3
const SHELF := Rect2(490, 122, 142, 44)

var k: Node2D
## {kind, lv, xp, evo, load (0-1 doluluk), flash}
var shelf: Array[Dictionary] = []
## Eşyanın üstündeki rulolar: {kind, evo, lv, at, vel, left, age, tick, got, sum, mult, big, ...}
var acts: Array[Dictionary] = []


# ---------------------------------------------------------------- tarifler

static func pair(a: String, b: String) -> String:
	return a + "+" + b if ORDER.find(a) < ORDER.find(b) else b + "+" + a


static func glues_of(kind: String) -> Array:
	return LASTS[kind].glues if LASTS.has(kind) else Array(kind.split("+"))


static func last_of(a: String, b: String) -> String:
	for glue: String in a.split("+"):
		if glue in b.split("+"):
			return "delik" if glue in ["sakiz", "bal"] else "tirnak"
	return "deri"


static func is_kind(kind: String) -> bool:
	return ROLLS.has(kind) or MIXES.has(kind) or LASTS.has(kind)


static func info(kind: String) -> Dictionary:
	return MIXES[kind] if MIXES.has(kind) else LASTS[kind] if LASTS.has(kind) else ROLLS[kind]


static func make(kind: String, level := 1, evo := false) -> Dictionary:
	return {"kind": kind, "lv": level, "xp": XP_AT[level - 1], "evo": evo, "load": 1.0, "flash": 0.0}


static func tint_of(kind: String) -> Color:
	return GLUES[kind].tint if GLUES.has(kind) else info(kind).tint


static func frame_of(roll: Dictionary) -> int:
	var kind: String = roll.kind
	if ROLLS.has(kind):
		return ORDER.find(kind) + (4 if bool(roll.evo) else 0)
	return 8 + MIXES.keys().find(kind) if MIXES.has(kind) else 14 + LASTS.keys().find(kind)


static func title_of(roll: Dictionary) -> String:
	return ROLLS[roll.kind].evo if bool(roll.evo) else info(roll.kind).name


static func entry_of(roll: Dictionary) -> String:
	if ROLLS.has(roll.kind):
		return ("evrim_" if bool(roll.evo) else "rulo_") + str(roll.kind)
	return ("kay_" if MIXES.has(roll.kind) else "son_") + str(roll.kind)


func slots() -> int:
	return 2 + k.lv("raf")


func slot_area(i: int) -> Rect2:
	return Rect2(SHELF.position + Vector2(0, i * 48), SHELF.size)


## [F] ile kaynaşmaya hazır iki rulo: {a, b, key} ya da boş. Son kaynaşma önde gelir.
func plan() -> Dictionary:
	for i in shelf.size():
		for j in range(i + 1, shelf.size()):
			var a: String = shelf[i].kind
			var b: String = shelf[j].kind
			if MIXES.has(a) and MIXES.has(b) and a != b and not has(last_of(a, b)):
				return {"a": i, "b": j, "key": last_of(a, b)}
	for i in shelf.size():
		for j in range(i + 1, shelf.size()):
			var a: String = shelf[i].kind
			var b: String = shelf[j].kind
			if ROLLS.has(a) and ROLLS.has(b) and a != b and int(shelf[i].lv) >= FUSE and int(shelf[j].lv) >= FUSE and not has(pair(a, b)):
				return {"a": i, "b": j, "key": pair(a, b)}
	return {}


func has(kind: String) -> bool:
	return shelf.any(func(roll: Dictionary) -> bool: return roll.kind == kind)


# ---------------------------------------------------------------- kayıt

func pack() -> void:
	k.game.progress.rulo = shelf.map(func(roll: Dictionary) -> Array: return [roll.kind, roll.lv, roll.xp, roll.evo])


## Kayıttan kurar; yok ya da bozuksa raf boştur, ilk yumak ilk ruloyu yapar.
func unpack() -> void:
	shelf.clear()
	for row: Variant in k.game.progress.rulo:
		if row is Array and row.size() == 4 and row[0] is String and is_kind(row[0]) and not has(row[0]) and shelf.size() < slots():
			var roll := make(row[0], clampi(int(W3Progress._clean(row[1])), 1, MOST))
			roll.xp = clampi(int(W3Progress._clean(row[2])), 0, 9999)
			roll.evo = row[3] is bool and row[3] and ROLLS.has(row[0])
			shelf.append(roll)


# ---------------------------------------------------------------- büyüme

## Yumağın gideceği raf yeri; -1 öğütücü.
func home(counts: Dictionary) -> int:
	var glue := main_of(counts)
	if glue == "":
		return -1
	for i in shelf.size():
		if shelf[i].kind == glue:
			return i
	if shelf.size() < slots() and int(counts[glue]) >= BORN:
		return shelf.size()
	for i in shelf.size():
		if glue in glues_of(shelf[i].kind):
			return i
	return -1


static func main_of(counts: Dictionary) -> String:
	var best := ""
	for glue: String in counts:
		if best == "" or int(counts[glue]) > int(counts[best]):
			best = glue
	return best


## Yumak rafa vardı.
func feed(counts: Dictionary, amount: int) -> void:
	var at := home(counts)
	if at < 0:
		return
	var glue := main_of(counts)
	if at >= shelf.size():
		shelf.append(make(glue))
		k.note("rulo_" + glue, slot_area(at).get_center())
		k.shout("YENİ RULO: %s" % ROLLS[glue].name, tint_of(glue))
		k.play("dll_al", 1.1)
		pack()
		return
	_gain(at, amount)
	check_evo()
	pack()


## Karışık kampanya: rulolar yarım dolar, zaten dolu olan bir yumakluk büyür.
func campaign() -> void:
	for i in shelf.size():
		if float(shelf[i].load) < 1.0:
			shelf[i].load = minf(1.0, float(shelf[i].load) + 0.5)
			shelf[i].flash = 1.0
		else:
			_gain(i, 8)
	check_evo()
	pack()


func _gain(at: int, amount: int) -> void:
	var roll := shelf[at]
	roll.xp = int(roll.xp) + amount
	roll.flash = 1.0
	roll.load = minf(1.0, float(roll.load) + 0.02 * amount)
	while int(roll.lv) < MOST and int(roll.xp) >= XP_AT[int(roll.lv)]:
		roll.lv = int(roll.lv) + 1
		roll.load = 1.0
		k.grew(int(roll.lv))
		k.play("buyuk", 0.9 + 0.1 * int(roll.lv))
		if not k.quiet:
			k.fx.word(slot_area(at).get_center(), "%s Sv.%d" % [title_of(roll), roll.lv], tint_of(roll.kind), 11, 1.1)


func check_evo() -> void:
	for i in shelf.size():
		var roll := shelf[i]
		if ROLLS.has(roll.kind) and not bool(roll.evo) and int(roll.lv) >= EVOLVE and k.has_up(ROLLS[roll.kind].up):
			roll.evo = true
			roll.load = 1.0
			k.note("evrim_" + str(roll.kind), slot_area(i).get_center())
			k.shout("EVRİM: %s" % title_of(roll), tint_of(roll.kind))
			k.play("yapis", 1.2)
			k.jolt(3.0, 0.25)
			k.fx.burst(slot_area(i).get_center(), tint_of(roll.kind), 30, 200.0)
			pack()


func fuse() -> bool:
	var what := plan()
	if what.is_empty():
		return false
	var spot := slot_area(what.a).get_center()
	var level := clampi(maxi(int(shelf[what.a].lv), int(shelf[what.b].lv)), FUSE, MOST)
	shelf.remove_at(what.b)
	shelf[what.a] = make(what.key, level)
	shelf[what.a].flash = 1.0
	k.note(entry_of(shelf[what.a]), spot)
	k.shout("KAYNAŞTI: %s" % info(what.key).name, info(what.key).tint)
	k.play("karisim")
	k.jolt(5.0, 0.35)
	k.fx.burst(spot, info(what.key).tint, 40, 240.0)
	pack()
	return true


# ---------------------------------------------------------------- salma

## Rulonun dolma süresi (sn).
func wait_of(roll: Dictionary) -> float:
	return float(info(roll.kind).wait) / (1.0 + k.up("rulo")) / k.swift()


func ready(i: int) -> bool:
	return i >= 0 and i < shelf.size() and float(shelf[i].load) >= 1.0


## Dolu ilk ruloyu salar.
func use_any(at: Vector2) -> bool:
	for i in range(shelf.size() - 1, -1, -1):
		if ready(i):
			return use(i, at)
	return false


func use(i: int, at: Vector2) -> bool:
	if not ready(i):
		return false
	var roll := shelf[i]
	var spare: bool = k.spare_roll()
	roll.load = 1.0 if spare else 0.0
	if spare and not k.quiet:
		k.fx.word(slot_area(i).get_center(), "YEDEK RULO", RetroUI.ACCENT_GREEN, 10)
	send(roll.kind, bool(roll.evo), int(roll.lv), at)
	return true


func send(kind: String, evo: bool, level: int, at: Vector2) -> Dictionary:
	var body: Rect2 = k.body()
	var to := Vector2(clampf(at.x, body.position.x + 20, body.end.x - 20), clampf(at.y, body.position.y + 16, body.end.y - 16))
	var act := {"kind": kind, "evo": evo, "lv": level, "at": to, "vel": Vector2.ZERO, "left": 2.4, "age": 0.0, "tick": 0.0, "got": 0, "sum": 0.0, "mult": 1.0, "big": 18.0 + 3.0 * level, "bits": [], "shots": 0}
	match kind:
		"sakiz":
			act.vel = Vector2.from_angle(randf_range(-0.9, 0.9) + (PI if randf() < 0.5 else 0.0)) * 300.0
			act.left = 2.2 + 0.25 * level
		"bal":
			act.left = 2.2 + 0.2 * level
			act.big = 56.0 + 8.0 * level
			if evo:
				act.left = 3.4 + 0.3 * level
				for n in 4 + level:
					act.bits.append({"at": to, "to": {}, "wait": n * 0.08})
		"sumuk":
			act.left = 1.6
			for n in 5 + level * 2:
				act.bits.append({"at": Vector2(randf_range(body.position.x, body.end.x), body.position.y - 14.0 - randf() * 50.0)})
			if evo:
				act.left = 2.6
				act.at = Vector2(body.position.x - 40.0, body.get_center().y)
				act.vel = Vector2((body.size.x + 80.0) / 2.6, 0)
				act.big = 60.0 + 6.0 * level
				act.bits.clear()
		"cirt":
			act.at = Vector2(body.position.x - 20.0, to.y)
			act.left = 0.7
			act.vel = Vector2((body.size.x + 40.0) / 0.7, 0)
			act.big = 20.0 + 3.0 * level
			if evo:
				act.at = Vector2(body.get_center().x, body.position.y)
				act.vel = Vector2(0, body.size.y / 0.9)
				act.left = 0.9
		"sakiz+bal":
			act.left = 1.0
			act.big = 74.0 + 9.0 * level
			act.mult = 2.0
		"sakiz+sumuk":
			act.left = 4.2 + 0.4 * level
			act.big = 20.0
		"sakiz+cirt":
			act.left = 1.7
			act.big = 38.0 + 4.0 * level
		"bal+sumuk":
			act.left = 1.9
			act.big = 42.0 + 4.0 * level
		"bal+cirt":
			act.at = Vector2(to.x, body.position.y)
			act.left = 4.4 + 0.4 * level
			act.big = 90.0 + 12.0 * level
		"sumuk+cirt":
			act.at = Vector2(to.x, body.end.y + 30.0)
			act.left = 0.9
			act.vel = Vector2(0, -(body.size.y + 60.0) / 0.9)
			act.big = 44.0 + 6.0 * level
		"deri":
			act.left = 1.5
			act.mult = 2.0
		"delik":
			act.left = 3.4
			act.at = body.get_center()
			act.big = 24.0
			act.mult = 1.3
		"tirnak":
			act.left = 2.1
			act.big = 52.0 + 4.0 * level
			act.mult = 1.4
	acts.append(act)
	k.play({"sakiz": "top", "bal": "islak_boya", "sumuk": "islak_boya", "cirt": "cirt"}.get(kind, "roket"), 1.0, 60)
	return act


func clear() -> void:
	for act in acts:
		_close(act)
	acts.clear()


func _close(act: Dictionary) -> void:
	if int(act.got) == 0:
		return
	var at: Vector2 = act.at
	k.pay(at.clamp(Vector2(60, 60), Vector2(600, 320)), float(act.sum) * float(act.mult) * k.crowd(int(act.got)), int(act.got) >= 8)
	k.told_wad(int(act.got), at, true)


func step(delta: float) -> void:
	for roll in shelf:
		roll.flash = maxf(0.0, float(roll.flash) - delta * 2.0)
		var before: float = roll.load
		roll.load = minf(1.0, before + delta / wait_of(roll) * (3.0 if k.wild() else 1.0))
		if before < 1.0 and float(roll.load) >= 1.0:
			roll.flash = 1.0
			k.play("ret", 1.5, 100, -6.0)
	for i in range(acts.size() - 1, -1, -1):
		var act := acts[i]
		act.age = float(act.age) + delta
		act.left = float(act.left) - delta
		act.tick = float(act.tick) - delta
		_move(act, delta)
		if float(act.left) <= 0.0:
			_last_word(act)
			acts.remove_at(i)
			_close(act)


## Rulonun her karesi.
func _move(act: Dictionary, delta: float) -> void:
	var body: Rect2 = k.body()
	var beat: bool = float(act.tick) <= 0.0
	match str(act.kind):
		"sakiz":
			act.at += act.vel * delta
			if (act.at.x < body.position.x and act.vel.x < 0.0) or (act.at.x > body.end.x and act.vel.x > 0.0):
				act.vel.x *= -1.0
				k.play("zipla", 1.3, 60)
			if (act.at.y < body.position.y and act.vel.y < 0.0) or (act.at.y > body.end.y and act.vel.y > 0.0):
				act.vel.y *= -1.0
				k.play("zipla", 1.4, 60)
			if bool(act.evo):
				act.big = float(act.big) + delta * 13.0
			if beat:
				act.tick = 0.07
				k.rip_around(act, act.at, act.big, 1)
		"bal":
			if bool(act.evo):
				_bees(act, delta)
				return
			k.pull(act.at, act.big, 95.0 * delta)
			if beat:
				act.tick = 0.13
				k.rip_around(act, act.at, float(act.big) * 0.55, 1)
		"sumuk":
			if bool(act.evo):
				act.at += act.vel * delta
				if beat:
					act.tick = 0.06
					k.rip_around(act, act.at, act.big, 2, true)
				return
			for bit: Dictionary in act.bits:
				bit.at += Vector2(0, 210.0 * delta)
			if beat:
				act.tick = 0.05
				for bit: Dictionary in act.bits:
					k.rip_around(act, bit.at, 11.0 + int(act.lv), 1)
		"cirt":
			act.at += act.vel * delta
			if beat:
				act.tick = 0.03
				if not bool(act.evo):
					k.rip_around(act, act.at, act.big, 2)
		"sakiz+bal":
			pass
		"sakiz+sumuk":
			var prey: Dictionary = k.nearest(act.at)
			if not prey.is_empty():
				act.at += (prey.at - act.at).limit_length(230.0 * delta)
			if beat:
				act.tick = 0.09
				var ate: int = k.rip_around(act, act.at, act.big, 1)
				act.big = minf(74.0, float(act.big) + ate * 2.6)
		"sakiz+cirt", "bal+sumuk":
			if beat:
				act.tick = 0.32
				act.shots = int(act.shots) + 1
				var prey: Dictionary = k.biggest() if act.kind == "bal+sumuk" else k.any_label()
				if not prey.is_empty():
					act.at = prey.at
					k.rip_around(act, act.at, act.big, 6, act.kind == "bal+sumuk")
					k.jolt(2.0, 0.1)
					k.play("tokat", 0.9 + 0.08 * int(act.shots), 40)
					k.fx.ring(act.at, tint_of(act.kind), float(act.big), 0.25)
		"bal+cirt":
			var tip: Vector2 = act.at + Vector2(sin(float(act.age) * 2.2) * 26.0, minf(1.0, float(act.age) * 3.0) * body.size.y * 0.5)
			k.pull(tip, act.big, 120.0 * delta)
			if beat:
				act.tick = 0.1
				k.rip_around(act, tip, 36.0, 1)
		"sumuk+cirt":
			act.at += act.vel * delta
			if beat:
				act.tick = 0.04
				k.rip_around(act, act.at, act.big, 3, true)
		"delik":
			act.big = minf(70.0, float(act.big) + delta * 40.0)
			k.pull(act.at, 400.0, (90.0 + 130.0 * float(act.age)) * delta)
			if int(act.shots) < 16 and beat:
				act.shots = int(act.shots) + 1
				k.stray()
			if beat:
				act.tick = 0.06
				k.rip_around(act, act.at, float(act.big) * 0.8, 2, true)
		"tirnak":
			var leg := int(float(act.age) / 0.7)
			var share := fmod(float(act.age), 0.7) / 0.7
			var y := body.position.y + body.size.y * (0.2 + 0.3 * leg)
			act.at = Vector2(lerpf(body.position.x - 30.0, body.end.x + 30.0, share if leg % 2 == 0 else 1.0 - share), y)
			if beat:
				act.tick = 0.03
				k.rip_around(act, act.at, act.big, 3, true)
				k.play("tirnak", 1.0 + 0.1 * leg, 200)


## Kovan: her arı bir etikete uçar, kapınca sıradakine geçer.
func _bees(act: Dictionary, delta: float) -> void:
	for bee: Dictionary in act.bits:
		bee.wait = float(bee.wait) - delta
		if float(bee.wait) > 0.0:
			continue
		if bee.to.is_empty() or bool(bee.to.get("gone", false)):
			bee.to = k.any_label()
		if bee.to.is_empty():
			continue
		bee.at += (bee.to.at - bee.at).limit_length(330.0 * delta)
		if bee.at.distance_to(bee.to.at) < 8.0:
			k.rip(bee.to, act)
			bee.to = {}
			bee.wait = 0.12


## Süre dolunca olan: patlama, çekiş, soyunma.
func _last_word(act: Dictionary) -> void:
	match str(act.kind):
		"sakiz":
			if bool(act.evo):
				k.rip_around(act, act.at, 92.0 + 6.0 * int(act.lv), 40, true)
				k.fx.burst(act.at, tint_of("sakiz"), 40, 260.0)
				k.jolt(4.0, 0.2)
				k.play("patla", 1.2)
		"cirt":
			if bool(act.evo):
				k.rip_top(act)
				k.jolt(4.0, 0.25)
				k.play("cirt", 0.7)
		"sakiz+bal":
			k.rip_around(act, act.at, act.big, 40, true)
			k.jolt(4.0, 0.2)
			k.play("cirt", 0.8)
			k.fx.ring(act.at, tint_of(act.kind), act.big, 0.4)
		"deri":
			k.rip_around(act, k.body().get_center(), 600.0, 99, true)
			k.jolt(7.0, 0.4)
			k.play("cirt", 0.55)
			k.play("buyuk", 0.7)
