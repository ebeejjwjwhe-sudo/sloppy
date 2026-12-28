extends RefCounted
## KUZULARIN İNTİKAMI'nın altındaki sistem: HUY (dört element), TEPKİME, ÇİFT, KAYNAŞMA ve SON KAYNAŞMA. Katın kendisi w3_kat_kuzu.gd, burada "k".
## Zincir: silah Sv.2 huyunu uyandırır -> vurduğu koyun o huyu taşır -> başka huy değerse tepkime -> Sv.3 iki ayrı huylu silah kaynaşır (bir yuva boşalır)
## -> iki kaynaşmış silah son kez kaynaşır. Aynı huydan iki silah ise ÇİFT olur. Evrimleşip kaynaşan silah daha yüksek seviyede doğar.
## Tek tarif yeri burasıdır: KATALOG'un TARİFLER sekmesi, kart ipuçları ve denetim RECIPES, MIXES ve LASTS'tan okur. Bulunanlar DEX'e (note) yazılır.

const ORDER: Array[String] = ["ates", "buz", "cereyan", "virus"]
const HUYS: Dictionary = {
	"ates": {"name": "ATEŞ", "tint": Color("ff8a3c"), "text": "Koyun için için yanar."},
	"buz": {"name": "BUZ", "tint": Color("9fe6ff"), "text": "Koyun yarı hızda yürür."},
	"cereyan": {"name": "CEREYAN", "tint": Color("ffe14a"), "text": "Vurdukça yanındaki koyuna atlar."},
	"virus": {"name": "VİRÜS", "tint": Color("c07bff"), "text": "Koyun her darbeden daha çok incinir."},
}
## Silahın Sv.2'de uyanan huyu.
const OF_ARM: Dictionary[String, String] = {
	"bicak": "ates", "mayin": "ates", "makas": "buz", "pencere": "buz", "kirkma": "cereyan", "yun": "cereyan", "menu": "virus", "kopek": "virus",
}
const WAKE := 2
const FUSE := 3
const MIXES: Dictionary = {
	"ates+buz": {"name": "YANGIN TÜPÜ", "text": "Kalabalığın altından buhar fışkırır. Koyunlar uçar, yere çakılır.", "sheet": "maden_esya", "frame": 8},
	"ates+cereyan": {"name": "KAÇAK ELEKTRİK", "text": "Şimşek koyundan koyuna atlar, sonuncusu patlar.", "sheet": "gol_dekor", "frame": 5},
	"ates+virus": {"name": "KIZGIN YUMAK", "text": "Alevli yumak ekranda seker. Koyun yuttukça büyür.", "sheet": "maden_esya", "frame": 24},
	"buz+cereyan": {"name": "BUZ AVİZESİ", "text": "Çevrende buz sivrilir. Dolunca dört yana fırlar.", "sheet": "maden_dis", "frame": 6},
	"buz+virus": {"name": "MAVİ EKRAN", "text": "Mavi ekran çayırı baştan başa süpürür. Değdiği donar.", "sheet": "gol_dekor", "frame": 1},
	"cereyan+virus": {"name": "UZAKTAN KUMANDA", "text": "Baktığın yerdeki koyunlar tarafına geçer, süresi dolunca patlar.", "sheet": "gol_sey", "frame": 2},
}
## Son kaynaşmayı iki silahın ORTAK huyu belirler; ortak yoksa dört huy bir aradadır.
const LASTS: Dictionary = {
	"son_dort": {"name": "KIYAMET YUMAĞI", "text": "İpin ucunda ev kadar yumak. Dört huyu birden taşır, önüne geleni ezer.", "sheet": "maden_esya", "frame": 15, "huys": ["ates", "buz", "cereyan", "virus"]},
	"son_isik": {"name": "GÜNEŞ KOYUNU", "text": "Tepende altın bir koyun parlar. Işınları çayırı tarar.", "sheet": "koyun_altin", "frame": 0, "huys": ["ates", "cereyan"]},
	"son_zaman": {"name": "ZAMAN AŞIMI", "text": "Beş saniyede bir herkes donar, sonra hepsi birden kırılır.", "sheet": "gol_dekor", "frame": 0, "huys": ["buz", "virus"]},
}
const REACTS: Dictionary = {
	"ates+buz": {"name": "SAUNA", "tint": Color("f4f7ff")},
	"ates+cereyan": {"name": "KISA DEVRE", "tint": Color("ffb03a")},
	"ates+virus": {"name": "YANGIN ALARMI", "tint": Color("ff6a4a")},
	"buz+cereyan": {"name": "ÇATLAK CAM", "tint": Color("a8f0ff")},
	"buz+virus": {"name": "DONMUŞ EKRAN", "tint": Color("6f9bff")},
	"cereyan+virus": {"name": "TARAF DEĞİŞTİRDİ", "tint": Color("8ed454")},
}
## KATALOG satırları. id: DEX adı ("huy_" olanlar hep açıktır); how: nasıl bulunur; does: ne yapar.
const RECIPES: Array[Dictionary] = [
	{"group": "HUY", "id": "huy_ates", "name": "ATEŞ", "how": "Fırlatma Bıçağı ya da Hata Mayını, Sv.2.", "does": "Koyun için için yanar. Ölünce huyu yanındaki iki koyuna geçer.", "sheet": "yaldiz", "frame": 0},
	{"group": "HUY", "id": "huy_buz", "name": "BUZ", "how": "Döner Makas ya da Tebrik Penceresi, Sv.2.", "does": "Koyun yarı hızda yürür. Ölünce huyu yanındaki iki koyuna geçer.", "sheet": "maden_esya", "frame": 3},
	{"group": "HUY", "id": "huy_cereyan", "name": "CEREYAN", "how": "Kırkma Makinesi ya da Yün Fırtınası, Sv.2.", "does": "Vurdukça yanındaki koyuna atlar. Ölünce huyu yanındaki iki koyuna geçer.", "sheet": "maden_esya", "frame": 2},
	{"group": "HUY", "id": "huy_virus", "name": "VİRÜS", "how": "Sağ Tık Menüsü ya da Çoban Köpeği, Sv.2.", "does": "Koyun her darbeden üçte bir daha çok incinir. Ölünce huyu yanındaki iki koyuna geçer.", "sheet": "gol_sey", "frame": 0},
	{"group": "TEPKİME", "id": "tepki_ates+buz", "how": "Bir koyunda ATEŞ ile BUZ buluşsun."},
	{"group": "TEPKİME", "id": "tepki_ates+cereyan", "how": "Bir koyunda ATEŞ ile CEREYAN buluşsun."},
	{"group": "TEPKİME", "id": "tepki_ates+virus", "how": "Bir koyunda ATEŞ ile VİRÜS buluşsun."},
	{"group": "TEPKİME", "id": "tepki_buz+cereyan", "how": "Bir koyunda BUZ ile CEREYAN buluşsun."},
	{"group": "TEPKİME", "id": "tepki_buz+virus", "how": "Bir koyunda BUZ ile VİRÜS buluşsun."},
	{"group": "TEPKİME", "id": "tepki_cereyan+virus", "how": "Bir koyunda CEREYAN ile VİRÜS buluşsun."},
	{"group": "ÇİFT", "id": "cift_ates", "how": "Aynı anda iki ATEŞ silahın olsun, ikisi de Sv.2."},
	{"group": "ÇİFT", "id": "cift_buz", "how": "Aynı anda iki BUZ silahın olsun, ikisi de Sv.2."},
	{"group": "ÇİFT", "id": "cift_cereyan", "how": "Aynı anda iki CEREYAN silahın olsun, ikisi de Sv.2."},
	{"group": "ÇİFT", "id": "cift_virus", "how": "Aynı anda iki VİRÜS silahın olsun, ikisi de Sv.2."},
	{"group": "EVRİM", "id": "evrim_bicak", "how": "Fırlatma Bıçağı Sv.4 + Çamurlu Çizme.", "does": "Bıçaklar her yöne gider."},
	{"group": "EVRİM", "id": "evrim_mayin", "how": "Hata Mayını Sv.4 + Koyun Ansiklopedisi.", "does": "Patlayan hata dört yeni hata saçar."},
	{"group": "EVRİM", "id": "evrim_makas", "how": "Döner Makas Sv.4 + Fazla Kahve.", "does": "Çift halka döner, iki kat hızlı."},
	{"group": "EVRİM", "id": "evrim_pencere", "how": "Tebrik Penceresi Sv.4 + Karton Zırh.", "does": "Pencereler art arda yağar."},
	{"group": "EVRİM", "id": "evrim_kirkma", "how": "Kırkma Makinesi Sv.4 + Kaba Kuvvet.", "does": "Dev makine ekranı baştan başa biçer."},
	{"group": "EVRİM", "id": "evrim_yun", "how": "Yün Fırtınası Sv.4 + Cep Mıknatısı.", "does": "Fırtına koyunları içine çeker."},
	{"group": "EVRİM", "id": "evrim_menu", "how": "Sağ Tık Menüsü Sv.4 + Şanslı Toynak.", "does": "Menü ekranın yarısını seçer, siler."},
	{"group": "EVRİM", "id": "evrim_kopek", "how": "Çoban Köpeği Sv.4 + Yamalı Kalp.", "does": "Üç başlı, iri, hepsi aç."},
	{"group": "KAYNAŞMA", "id": "kay_ates+buz", "how": "Sv.3 bir ATEŞ silahı + Sv.3 bir BUZ silahı."},
	{"group": "KAYNAŞMA", "id": "kay_ates+cereyan", "how": "Sv.3 bir ATEŞ silahı + Sv.3 bir CEREYAN silahı."},
	{"group": "KAYNAŞMA", "id": "kay_ates+virus", "how": "Sv.3 bir ATEŞ silahı + Sv.3 bir VİRÜS silahı."},
	{"group": "KAYNAŞMA", "id": "kay_buz+cereyan", "how": "Sv.3 bir BUZ silahı + Sv.3 bir CEREYAN silahı."},
	{"group": "KAYNAŞMA", "id": "kay_buz+virus", "how": "Sv.3 bir BUZ silahı + Sv.3 bir VİRÜS silahı."},
	{"group": "KAYNAŞMA", "id": "kay_cereyan+virus", "how": "Sv.3 bir CEREYAN silahı + Sv.3 bir VİRÜS silahı."},
	{"group": "SON KAYNAŞMA", "id": "son_dort", "how": "Kaynaşmış iki silah, dört huy bir arada. Örnek: ATEŞ+BUZ ile CEREYAN+VİRÜS."},
	{"group": "SON KAYNAŞMA", "id": "son_isik", "how": "Kaynaşmış iki silah, ortak huyları ATEŞ ya da CEREYAN."},
	{"group": "SON KAYNAŞMA", "id": "son_zaman", "how": "Kaynaşmış iki silah, ortak huyları BUZ ya da VİRÜS."},
]
const MARK_TIME := 3.4
const REACT_REST := 1.1
const SHOW := 1.5
const LOYAL_MOST := 22

var k: Node2D
## Bu gece çalışan ÇİFT huylar.
var twins: Array[String] = []
var reacts := 0
## Kaynaşma gösterisi: {a, b, key, first}; left > 0 iken oyun durur.
var show: Dictionary = {}
var show_left := 0.0

var _budget := 0
var _depth := 0
var _word_rest := 0.0
var _flip := 0
## Yerden fışkıranlar: {at, t, r, dmg}
var _vents: Array[Dictionary] = []
## Şimşekler: {points, left}
var _zaps: Array[Dictionary] = []
## Alevli yumaklar: {at, vel, r, life, spin, dmg}
var _fires: Array[Dictionary] = []
## Süpüren mavi ekran; x oyuncuya göre.
var _wall_x := 999.0
var _wall_way := 1.0
var _wall_dmg := 0.0
var _ice := 0.0
var _swing := 0.0
var _beam := 0.0
var _beam_wait := 0.0
var _stop := 0.0
var _flash := 0.0


func clear() -> void:
	for list: Array in [_vents, _zaps, _fires, twins]:
		list.clear()
	show.clear()
	show_left = 0.0
	reacts = 0
	_wall_x = 999.0
	_ice = 0.0
	_stop = 0.0
	_flash = 0.0


# ---------------------------------------------------------------- tarifler

static func pair(a: String, b: String) -> String:
	return a + "+" + b if ORDER.find(a) < ORDER.find(b) else b + "+" + a


static func huys_of(key: String) -> Array:
	if OF_ARM.has(key):
		return [OF_ARM[key]]
	return LASTS[key].huys if LASTS.has(key) else Array(key.split("+"))


static func is_mix(key: String) -> bool:
	return MIXES.has(key)


## İki kaynaşmış silahtan hangi son çıkar?
static func last_of(a: String, b: String) -> String:
	for huy: String in huys_of(a):
		if huy in huys_of(b):
			return "son_isik" if huy in ["ates", "cereyan"] else "son_zaman"
	return "son_dort"


func known(entry: String) -> bool:
	return k.game.progress.dex.has("kuzu:" + entry)


## Silahın uyanmış huyu; uyumuyorsa boş. Kaynaşmış silah huylarını sırayla kullanır.
func wake(key: String) -> String:
	# Hırsızdan geri alınan silah kudurur: iki huyu birden taşır.
	var mad: String = k.hirsiz.fever_huy(key)
	if mad != "":
		return mad
	if OF_ARM.has(key):
		# Paratoner olayında ve hırsız kovalarken Sv.1 silahlar da huyludur.
		return OF_ARM[key] if awake(key) or k._event_id() == "paratoner" or k.hirsiz.on() else ""
	var list := huys_of(key)
	_flip += 1
	return list[_flip % list.size()]


func awake(key: String) -> bool:
	return not OF_ARM.has(key) or k.arms.get(key, 0) >= WAKE


func count(huy: String) -> int:
	var many := 0
	for key: String in k.arms:
		if awake(key) and huy in huys_of(key):
			many += 1
	return many


## Silahlar değişince: hangi huydan iki tane var?
func refresh() -> void:
	twins.clear()
	for huy in ORDER:
		if count(huy) >= 2:
			twins.append(huy)
			k.note("cift_" + huy, k._on(k.me))


## Kaynaşmaya aday ikililer, en yakını başta: {a, b, key, near (0-1)}
func plans() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	var keys: Array = k.arms.keys()
	for i in keys.size():
		for j in range(i + 1, keys.size()):
			var a: String = keys[i]
			var b: String = keys[j]
			if OF_ARM.has(a) and OF_ARM.has(b):
				var key := pair(OF_ARM[a], OF_ARM[b])
				if OF_ARM[a] != OF_ARM[b] and not k.arms.has(key):
					list.append({"a": a, "b": b, "key": key, "near": (minf(FUSE, k.arms[a]) + minf(FUSE, k.arms[b])) / (FUSE * 2.0)})
			elif is_mix(a) and is_mix(b) and not k.arms.has(last_of(a, b)):
				list.append({"a": a, "b": b, "key": last_of(a, b), "near": 2.0})
	list.sort_custom(func(one: Dictionary, two: Dictionary) -> bool: return one.near > two.near)
	return list


## Hazır kaynaşmaların kartları.
func offers() -> Array[Dictionary]:
	var cards: Array[Dictionary] = []
	for plan in plans():
		if plan.near < 1.0:
			continue
		var last := LASTS.has(plan.key)
		var row: Dictionary = LASTS[plan.key] if last else MIXES[plan.key]
		var seen := known(plan.key if last else "kay_" + plan.key)
		cards.append({"what": "mix", "id": plan.key, "a": plan.a, "b": plan.b, "name": row.name if seen else "???", "text": row.text if seen else "Ne çıkacağını kaynaştırınca görürsün. Bir silah yuvası boşalır.", "tag": "SON KAYNAŞMA" if last else "KAYNAŞMA"})
	return cards


func fuse(a: String, b: String, key: String) -> void:
	var rank := 1
	for part in [a, b]:
		if part in k.evolved or (not OF_ARM.has(part) and k.arms.get(part, 0) >= 3):
			rank += 1
		k.arms.erase(part)
		k.evolved.erase(part)
		k.timers.erase(part)
	k.arms[key] = rank
	k.hirsiz.fused(a, b, key)
	var entry := key if LASTS.has(key) else "kay_" + key
	show = {"a": a, "b": b, "key": key, "first": not known(entry), "rank": rank}
	show_left = SHOW if not k.quiet else 0.0
	k.job("evrim")
	k.play("buyuk_surum", 1.1 if LASTS.has(key) else 1.35)
	k.jolt(9.0 if LASTS.has(key) else 5.0, 0.4)
	# Gösteri biterken yakındakiler savrulur: yeni silaha yer açılır.
	for sheep in k._near(k.me, 130.0):
		sheep.push += (sheep.at - k.me).normalized() * 320.0
	k.safe = maxf(k.safe, 1.2)
	k.note(entry, k._on(k.me))


# ---------------------------------------------------------------- huy ve tepkime

func touch(sheep: Object, huy: String) -> void:
	if huy.is_empty() or sheep.gone:
		return
	if sheep == k.hirsiz.thief:
		k.hirsiz.hit(huy, true)
		return
	if sheep.mark != "" and sheep.mark != huy:
		if sheep.react_rest <= 0.0 and _budget > 0:
			_react(sheep, pair(sheep.mark, huy))
		return
	sheep.mark = huy
	sheep.mark_left = MARK_TIME
	sheep.born = false


func _react(sheep: Object, key: String) -> void:
	_budget -= 1
	_depth += 1
	reacts += 1
	sheep.react_rest = REACT_REST
	sheep.mark = ""
	var at: Vector2 = sheep.at
	var spot: Vector2 = k._on(at)
	var force: float = k._force()
	var wide: float = k._wide()
	var tint: Color = REACTS[key].tint
	k.note("tepki_" + key, spot)
	if _word_rest <= 0.0:
		_word_rest = 0.35
		k.fx.word(spot + Vector2(0, -22), REACTS[key].name, tint, 11, 0.9)
	k.fx.burst(spot, tint, 9, 150.0)
	match key:
		"ates+buz":
			k.fx.ring(spot, tint, 50.0 * wide, 0.35)
			k.play("sis", 1.5, 120, -3.0)
			for other in k._near(at, 50.0 * wide):
				if other != k.boss and other.lift <= 0.0:
					other.climb = 78.0
					other.lift = 0.1
					other.push = (other.at - at).normalized() * 50.0
				k._hurt(other, 1.6 * force, true)
		"ates+cereyan":
			k._boom(at, 52.0 * wide, 4.0 * force, tint)
			k.jolt(1.6)
		"ates+virus":
			k.fx.ring(spot, tint, 84.0 * wide, 0.45)
			k.play("bulas", 0.8, 120, -3.0)
			for other in k._near(at, 84.0 * wide):
				if other.mark == "" or other.mark == "ates":
					other.mark = "ates"
					other.mark_left = MARK_TIME * 1.4
					other.born = false
				k._hurt(other, 1.0 * force, true)
		"buz+cereyan":
			k.play("kirildi", 1.4, 120, -3.0)
			for i in 8:
				k._dart(at, Vector2.from_angle(i * TAU / 8.0 + at.x), 2.2, 3, "buz", 330.0, 0.5)
			k._hurt(sheep, 5.0 * force, true)
		"buz+virus":
			k.fx.ring(spot, tint, 64.0 * wide, 0.4)
			k.play("don", 1.3, 160, -4.0)
			for other in k._near(at, 64.0 * wide):
				freeze(other, 1.8)
		"cereyan+virus":
			k.play("yapis", 1.3, 140, -4.0)
			turn(sheep, 8.0, 2.4)
	_depth -= 1


func freeze(sheep: Object, seconds: float) -> void:
	sheep.frozen = maxf(sheep.frozen, seconds * (0.25 if sheep == k.boss else 1.0))


## Koyun süreli olarak bizim tarafa geçer: parası ödenir, kuyruğa katılır, süresi dolunca patlar.
func turn(sheep: Object, seconds: float, hit: float) -> void:
	if sheep == k.boss or sheep == k.hirsiz.thief or k.loyal.size() >= LOYAL_MOST:
		k._hurt(sheep, 6.0 * k._force(), true)
		return
	k.loyal.append({"at": sheep.at, "wait": 0.0, "sheet": sheep.sheet, "left": seconds, "hit": hit})
	sheep.mark = ""
	k._kill(sheep)


## Cereyanlı koyuna vurulunca kıvılcım yanındakine atlar.
func arc(sheep: Object) -> void:
	sheep.zap = 0.45
	var many := 4 if "cereyan" in twins else 1
	for other in k._near(sheep.at, 64.0):
		if other == sheep or many <= 0:
			continue
		many -= 1
		_bolt([sheep.at, other.at], 0.14)
		if other.mark == "":
			other.mark = "cereyan"
			other.mark_left = MARK_TIME
		k._hurt(other, 0.9 * k._force(), true)


## Ölen koyunun huyu yanındakilere geçer; zincir tepkime buradan doğar.
func spread(sheep: Object) -> void:
	var huy: String = sheep.mark
	if huy == "" or sheep.ghost or _depth >= 2:
		return
	var many := 2
	if huy in twins:
		match huy:
			"ates":
				many = 6
			"buz":
				for other in k._near(sheep.at, 46.0):
					freeze(other, 1.1)
			"virus":
				k._drop_crumb(sheep.at + Vector2(6, 0), 1)
	_depth += 1
	for other in k._near(sheep.at, 44.0):
		if many <= 0:
			break
		if other != sheep and other.mark != huy:
			many -= 1
			touch(other, huy)
	_depth -= 1


func _bolt(points: Array, life := 0.2) -> void:
	if not k.quiet and _zaps.size() < 26:
		_zaps.append({"points": PackedVector2Array(points), "left": life, "full": life})


# ---------------------------------------------------------------- kaynaşmış silahlar

func step(delta: float) -> void:
	_budget = 5
	_word_rest -= delta
	_flash = maxf(0.0, _flash - delta * 2.2)
	for i in range(_zaps.size() - 1, -1, -1):
		_zaps[i].left -= delta
		if _zaps[i].left <= 0.0:
			_zaps.remove_at(i)
	if k.costume <= 0.0:
		for key: String in k.arms.keys():
			if not OF_ARM.has(key):
				_step_arm(key, k.arms[key], delta * k.hirsiz.pace(key))
	_step_vents(delta)
	_step_fires(delta)
	_step_wall(delta)


func _step_arm(key: String, rank: int, delta: float) -> void:
	var force: float = k._force()
	var wide: float = k._wide()
	match key:
		"ates+buz":
			if k._ready_arm(key, 1.9, delta):
				for i in 2 + rank:
					var mark: Object = k._nearest(k.me + Vector2(randf_range(-190, 190), randf_range(-110, 110)), 150.0)
					if mark != null:
						_vents.append({"at": mark.at, "t": 0.0, "r": (38.0 + 3.0 * rank) * wide, "dmg": (3.4 + 1.3 * rank) * force})
		"ates+cereyan":
			if k._ready_arm(key, 1.3, delta):
				_strike(4 + 2 * rank, (4.0 + 1.3 * rank) * force)
		"ates+virus":
			if k._ready_arm(key, 2.8, delta) and _fires.size() < 2 + rank / 2:
				_fires.append({"at": k.me, "vel": k._look() * 190.0, "r": 13.0 * wide, "life": 6.5, "spin": 0.0, "dmg": (2.6 + 0.9 * rank) * force})
				k.play("firlat", 0.7)
		"buz+cereyan":
			_ice += delta / (2.3 * k._haste())
			for at in shards():
				for sheep in k._near(at, 10.0):
					if sheep.cut <= 0.0:
						sheep.cut = 0.24
						k._hurt(sheep, (1.4 + 0.4 * rank) * force, false, wake(key))
			if _ice >= 1.0:
				_ice = 0.0
				var many := 10 + 3 * rank
				for i in many:
					k._dart(k.me, Vector2.from_angle(i * TAU / many + k.clock), 2.8 + 0.8 * rank, 4, "buz", 360.0, 0.85, "buz" if i % 2 == 0 else "cereyan")
				k.fx.ring(k._on(k.me), HUYS.buz.tint, 90.0, 0.3)
				k.play("kirildi", 0.9)
		"buz+virus":
			if _wall_x > 380.0 and k._ready_arm(key, 3.6, delta):
				_wall_way = -_wall_way
				_wall_x = -370.0
				_wall_dmg = (3.6 + 1.5 * rank) * force
				k.play("boss_mavi", 1.4, 200, -6.0)
		"cereyan+virus":
			if k._ready_arm(key, 3.0, delta):
				var goal: Vector2 = k.pad.aim + k.cam - k.MIDDLE
				var left := 2 + rank
				for sheep in k._near(goal, 95.0 * wide) + k._near(k.me, 120.0 * wide):
					if left <= 0:
						break
					if not sheep.gone and sheep.kind != "kel":
						left -= 1
						_bolt([k.me, sheep.at], 0.3)
						turn(sheep, 9.0, 3.0 + rank)
				k.play("yapis", 0.9)
		"son_dort":
			_swing += delta * (3.4 + 0.3 * rank)
			var at := yarn_at()
			for sheep in k._near(at, yarn_wide()):
				if sheep.cut <= 0.0:
					sheep.cut = 0.14
					sheep.push += Vector2.from_angle(_swing + PI * 0.5) * 260.0
					k._hurt(sheep, (8.0 + 3.0 * rank) * force, false, wake(key))
					k.play("patla", 0.8, 160, -6.0)
		"son_isik":
			_beam += delta * 1.15
			_beam_wait -= delta
			if _beam_wait <= 0.0:
				_beam_wait = 0.11
				var huy := wake(key)
				for i in beams():
					var way := Vector2.from_angle(_beam + i * TAU / beams())
					for sheep in k.herd:
						var off: Vector2 = sheep.at - k.me
						var along := off.dot(way)
						if not sheep.gone and along > 0.0 and along < 330.0 and absf(off.cross(way)) < 11.0 + 12.0 * sheep.size:
							k._hurt(sheep, (2.2 + 0.7 * rank) * force, false, huy)
		"son_zaman":
			if _stop > 0.0:
				_stop -= delta
				if _stop <= 0.0:
					_flash = 1.0
					k.play("kirildi", 0.7)
					k.jolt(5.0, 0.25)
					for sheep in k.herd.duplicate():
						if not sheep.gone and sheep.at.distance_to(k.me) < 350.0:
							k.fx.burst(k._on(sheep.at), HUYS.buz.tint, 3, 140.0)
							k._hurt(sheep, (11.0 + 4.0 * rank) * force, false, wake(key))
			elif k._ready_arm(key, 5.0, delta):
				_stop = 1.3
				_flash = 0.6
				k.play("don", 0.8)
				for sheep in k.herd:
					if sheep.at.distance_to(k.me) < 350.0:
						freeze(sheep, 1.5)


func _strike(many: int, hit: float) -> void:
	var points: Array = [k.me]
	var at: Vector2 = k.me
	var hits: Array = []
	for i in many:
		var best: Object = null
		var far := 125.0 if i > 0 else 190.0
		for sheep in k._near(at, far):
			var gap: float = sheep.at.distance_to(at)
			if sheep not in hits and gap < far:
				far = gap
				best = sheep
		if best == null:
			break
		hits.append(best)
		at = best.at
		points.append(at)
	if hits.is_empty():
		return
	_bolt(points, 0.28)
	k.play("sok", 1.3, 90, -4.0)
	for sheep in hits:
		k._hurt(sheep, hit, false, wake("ates+cereyan"))
	k._boom(at, 42.0 * k._wide(), hit * 0.8, HUYS.ates.tint)


func _step_vents(delta: float) -> void:
	for i in range(_vents.size() - 1, -1, -1):
		var vent := _vents[i]
		var before: float = vent.t
		vent.t += delta
		if before < 0.45 and vent.t >= 0.45:
			k.play("sis", 1.2, 80, -3.0)
			k.fx.burst(k._on(vent.at), Color("f4f7ff"), 10, 190.0, Vector2(0, -140))
			for sheep in k._near(vent.at, vent.r):
				if sheep != k.boss and sheep.lift <= 0.0:
					sheep.climb = 115.0
					sheep.lift = 0.1
					sheep.push = (sheep.at - vent.at) * 1.2
				k._hurt(sheep, vent.dmg, false, wake("ates+buz"))
		if vent.t > 0.95:
			_vents.remove_at(i)


func _step_fires(delta: float) -> void:
	for i in range(_fires.size() - 1, -1, -1):
		var ball := _fires[i]
		ball.life -= delta
		ball.at += ball.vel * delta
		ball.spin += delta * 9.0 * signf(ball.vel.x + 0.01)
		# Ekranın kenarından seker.
		var off: Vector2 = ball.at - k.cam
		if absf(off.x) > 300.0:
			ball.vel.x = -signf(off.x) * absf(ball.vel.x)
		if absf(off.y) > 150.0:
			ball.vel.y = -signf(off.y) * absf(ball.vel.y)
		for sheep in k._near(ball.at, ball.r):
			if sheep.cut <= 0.0:
				sheep.cut = 0.2
				ball.r = minf(46.0, ball.r + 0.7)
				sheep.push += (ball.vel as Vector2).normalized() * 120.0
				k._hurt(sheep, ball.dmg * (0.7 + ball.r / 30.0), false, wake("ates+virus"))
		if ball.life <= 0.0:
			_fires.remove_at(i)
			k._boom(ball.at, ball.r * 2.0, ball.dmg * 2.0, HUYS.ates.tint)


func _step_wall(delta: float) -> void:
	if _wall_x > 380.0:
		return
	var before := _wall_x
	_wall_x += delta * 560.0
	for sheep in k.herd:
		var x: float = (sheep.at.x - k.me.x) * _wall_way
		if not sheep.gone and x >= before - 30.0 and x < _wall_x and absf(sheep.at.y - k.me.y) < 220.0 and sheep.cut <= 0.0:
			sheep.cut = 0.35
			k._hurt(sheep, _wall_dmg, false, wake("buz+virus"))
			freeze(sheep, 1.4)


func shards() -> Array[Vector2]:
	var list: Array[Vector2] = []
	var many: int = 5 + k.arms.get("buz+cereyan", 1)
	for i in many:
		list.append(k.me + Vector2.from_angle(k.clock * 1.7 + i * TAU / many) * (44.0 + 16.0 * _ice) * k._wide())
	return list


func beams() -> int:
	return 2 + k.arms.get("son_isik", 1) / 2


func yarn_at() -> Vector2:
	return k.me + Vector2.from_angle(_swing) * (92.0 + 22.0 * sin(_swing * 0.37))


func yarn_wide() -> float:
	return (30.0 + 3.0 * k.arms.get("son_dort", 1)) * minf(1.5, k._wide())


# ---------------------------------------------------------------- çizim

## Huyun küçük işareti: kartta, yuvada, koyunun üstünde.
func sign_at(huy: String, at: Vector2, size := 1.0) -> void:
	var tint: Color = HUYS[huy].tint
	k.draw_circle(at, 6.2 * size, RetroUI.INK_BLACK)
	k.draw_circle(at, 5.0 * size, tint.darkened(0.55))
	match huy:
		"ates":
			k.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -4.2) * size, at + Vector2(3, 0.6) * size, at + Vector2(1.6, 3.6) * size, at + Vector2(-1.6, 3.6) * size, at + Vector2(-3, 0.6) * size]), tint)
			k.draw_rect(Rect2(at + Vector2(-1, 0.6) * size, Vector2(2, 2.6) * size), Color("ffe9a0"))
		"buz":
			for i in 3:
				var way := Vector2.from_angle(i * PI / 3.0 + PI * 0.5) * 4.0 * size
				k.draw_line(at - way, at + way, tint, 1.3 * size)
		"cereyan":
			k.draw_polyline(PackedVector2Array([at + Vector2(1.6, -4) * size, at + Vector2(-1.8, 0.4) * size, at + Vector2(1.8, 0.0) * size, at + Vector2(-1.4, 4.2) * size]), tint, 1.7 * size)
		"virus":
			k.draw_circle(at, 2.4 * size, tint)
			for i in 6:
				var way := Vector2.from_angle(i * TAU / 6.0)
				k.draw_line(at + way * 2.0 * size, at + way * 4.4 * size, tint, 1.0 * size)


## Koyunun üstündeki huy ve buz kalıbı.
func draw_mark(sheep: Object, at: Vector2, size: float) -> void:
	var beat: float = k.clock * 9.0 + sheep.age * 3.0
	match sheep.mark:
		"ates":
			for i in 3:
				var root := at + Vector2(-9 + i * 9, 8) * size
				var tall: float = (9.0 + 4.0 * sin(beat + i * 2.0)) * (0.7 + size * 0.5)
				k.draw_colored_polygon(PackedVector2Array([root + Vector2(-3.5, 0), root + Vector2(sin(beat + i) * 2.0, -tall), root + Vector2(3.5, 0)]), Color(1.0, 0.45, 0.15, 0.85))
				k.draw_colored_polygon(PackedVector2Array([root + Vector2(-1.8, 0), root + Vector2(sin(beat + i), -tall * 0.55), root + Vector2(1.8, 0)]), Color(1.0, 0.88, 0.4, 0.9))
		"buz":
			for i in 3:
				var spot := at + Vector2(-9 + i * 9, -13 + (i % 2) * 3) * size
				k.draw_colored_polygon(PackedVector2Array([spot + Vector2(-2.5, 0), spot + Vector2(0, -6), spot + Vector2(2.5, 0)]), HUYS.buz.tint)
		"cereyan":
			if int(beat) % 3 != 0:
				var from := at + Vector2(-12, sin(beat * 2.0) * 8.0) * size
				k.draw_polyline(PackedVector2Array([from, from + Vector2(7, -6) * size, from + Vector2(12, 4) * size, from + Vector2(22, -5) * size]), HUYS.cereyan.tint, 1.5)
		"virus":
			for i in 4:
				var spot := at + Vector2.from_angle(beat * 0.25 + i * TAU / 4.0) * Vector2(15, 10) * size
				k.draw_rect(Rect2(spot - Vector2(1.5, 1.5), Vector2(3, 3)), HUYS.virus.tint)
	if sheep.frozen > 0.0:
		var area := Rect2(at + Vector2(-19, -17) * size, Vector2(38, 34) * size)
		k.draw_rect(area, Color(0.55, 0.85, 1.0, 0.42))
		k.draw_rect(area, Color(0.9, 1.0, 1.0, 0.85), false, 1.5)
		k.draw_line(area.position + Vector2(4, 12) * size, area.position + Vector2(13, 3) * size, Color(1, 1, 1, 0.8), 2.0)


func tint_of(sheep: Object) -> Color:
	return Color.WHITE.lerp(HUYS[sheep.mark].tint, 0.42) if sheep.mark != "" else Color.WHITE


## Yerdekiler: canlılardan önce.
func draw_low() -> void:
	for vent in _vents:
		var at: Vector2 = k._on(vent.at)
		if vent.t < 0.45:
			k.draw_circle(at, vent.r, Color(1.0, 0.55, 0.25, 0.16 + 0.3 * vent.t))
			k.draw_arc(at, vent.r * (0.4 + vent.t * 1.33), 0, TAU, 22, HUYS.ates.tint, 1.5)
	if not k.rod.is_empty():
		var at: Vector2 = k._on(k.rod.at)
		var tint: Color = HUYS[k.rod.huy].tint
		var pulse := 0.5 + 0.5 * sin(k.clock * 8.0)
		k.draw_circle(at, k.ROD_FAR, Color(tint, 0.1 + 0.08 * pulse))
		k.draw_arc(at, k.ROD_FAR, 0, TAU, 32, Color(tint, 0.6), 2.0)
		k.draw_rect(Rect2(at + Vector2(-7, -4), Vector2(14, 10)), RetroUI.INK_BLACK)
		k.draw_rect(Rect2(at + Vector2(-5, -2), Vector2(10, 6)), Color("5c5268"))
		k.draw_line(at + Vector2(0, -2), at + Vector2(0, -24), RetroUI.INK_BLACK, 4.0)
		k.draw_line(at + Vector2(0, -2), at + Vector2(0, -24), tint, 2.0)
		sign_at(k.rod.huy, at + Vector2(0, -28), 1.0 + 0.15 * pulse)
	if k.arms.has("son_dort"):
		k._shade(k._on(yarn_at()) + Vector2(0, yarn_wide() * 0.8), yarn_wide())


func draw_high() -> void:
	for vent in _vents:
		if vent.t < 0.45:
			continue
		var at: Vector2 = k._on(vent.at)
		var fade: float = clampf((0.95 - vent.t) * 2.6, 0.0, 1.0)
		var tall: float = 110.0 * minf(1.0, (vent.t - 0.45) * 7.0)
		for i in 9:
			var up := i / 8.0
			var side := sin(k.clock * 14.0 + i * 1.7) * 5.0
			k.draw_circle(at + Vector2(side, -tall * up), vent.r * (0.28 + 0.3 * up), Color(HUYS.ates.tint.lerp(Color("f4f7ff"), minf(1.0, up * 1.8)), 0.55 * fade))
	for ball in _fires:
		_draw_fire(ball)
	if k.arms.has("buz+cereyan") and k.costume <= 0.0:
		for at in shards():
			var way: Vector2 = (at - k.me).normalized()
			var spot: Vector2 = k._on(at)
			var tall := 7.0 + 9.0 * _ice
			k.draw_colored_polygon(PackedVector2Array([spot + way * (tall + 2.0), spot + way.orthogonal() * 5.5, spot - way * 7.0, spot - way.orthogonal() * 5.5]), RetroUI.INK_BLACK)
			k.draw_colored_polygon(PackedVector2Array([spot + way * tall, spot + way.orthogonal() * 3.8, spot - way * 5.0, spot - way.orthogonal() * 3.8]), HUYS.buz.tint)
			k.draw_line(spot - way * 3.0, spot + way * tall * 0.7, Color.WHITE, 1.2)
	if k.arms.has("cereyan+virus") and k.costume <= 0.0:
		var at: Vector2 = k._on(k.me) + Vector2(-k.facing * 24.0, -34.0 + sin(k.clock * 4.0) * 3.0)
		k.stamp("gol_sey", 2 + int(k.clock * 8.0) % 2, at, 0.55)
	if k.arms.has("son_dort"):
		var at: Vector2 = k._on(yarn_at())
		var hand: Vector2 = k._on(k.me) + Vector2(0, -8)
		k.draw_line(hand, at, RetroUI.INK_BLACK, 4.0)
		k.draw_line(hand, at, k.C_YARN.lightened(0.3), 2.0)
		var huy: String = ORDER[int(k.clock * 5.0) % 4]
		k.draw_circle(at, yarn_wide() + 7.0 + sin(k.clock * 16.0) * 2.0, Color(HUYS[huy].tint, 0.4))
		k._draw_yarn(at, yarn_wide(), _swing * 2.0, HUYS[huy].tint.lerp(k.C_YARN, 0.45), "")
	if k.arms.has("son_isik") and k.costume <= 0.0:
		_draw_sun()
	for zap in _zaps:
		_draw_zap(zap)
	if _wall_x < 380.0:
		_draw_wall()
	if _stop > 0.0 or _flash > 0.0:
		k.draw_rect(Rect2(-12, 22, 664, 350), Color(0.5, 0.82, 1.0, 0.22 * minf(1.0, _stop * 3.0) + 0.55 * _flash))
		if _stop > 0.0:
			k.text(Vector2(320, 96), "ZAMAN AŞIMI", 16, HUYS.buz.tint)


func _draw_fire(ball: Dictionary) -> void:
	var at: Vector2 = k._on(ball.at)
	var back: Vector2 = -(ball.vel as Vector2).normalized()
	for i in 5:
		var puff: Vector2 = at + back * ball.r * (0.5 + i * 0.42) + back.orthogonal() * sin(k.clock * 18.0 + i * 2.0) * ball.r * 0.3
		k.draw_circle(puff, ball.r * (0.85 - i * 0.14), Color(1.0, 0.5 + i * 0.06, 0.15, 0.55 - i * 0.09))
	k._draw_yarn(at, ball.r, ball.spin, Color("e8542c"), "")
	k.draw_circle(at, ball.r * 0.45, Color(1.0, 0.85, 0.35, 0.5 + 0.2 * sin(k.clock * 20.0)))


func _draw_zap(zap: Dictionary) -> void:
	var fade: float = zap.left / zap.full
	var points: PackedVector2Array = zap.points
	for i in points.size() - 1:
		var from: Vector2 = k._on(points[i])
		var to: Vector2 = k._on(points[i + 1])
		var side := (to - from).orthogonal().normalized()
		var line := PackedVector2Array([from])
		for n in 3:
			line.append(from.lerp(to, (n + 1) * 0.25) + side * randf_range(-9, 9))
		line.append(to)
		k.draw_polyline(line, Color(HUYS.cereyan.tint, 0.45 * fade), 6.0)
		k.draw_polyline(line, Color(1, 1, 0.9, fade), 2.0)


func _draw_sun() -> void:
	var at: Vector2 = k._on(k.me)
	for i in beams():
		var way := Vector2.from_angle(_beam + i * TAU / beams())
		var side := way.orthogonal()
		for wide: float in [15.0, 8.0, 3.0]:
			k.draw_colored_polygon(PackedVector2Array([at + side * wide * 0.3, at + way * 330.0 + side * wide, at + way * 330.0 - side * wide, at - side * wide * 0.3]), Color(1.0, 0.82 if wide > 4.0 else 1.0, 0.35 if wide > 4.0 else 0.85, 0.26 if wide > 4.0 else 0.8))
	var top := at + Vector2(0, -46 + sin(k.clock * 3.0) * 3.0)
	for i in 10:
		var ray := Vector2.from_angle(i * TAU / 10.0 + k.clock)
		k.draw_line(top + ray * 15.0, top + ray * (22.0 + 3.0 * sin(k.clock * 8.0 + i)), RetroUI.ACCENT_AMBER, 2.5)
	k.draw_circle(top, 17.0, Color(1.0, 0.85, 0.3, 0.45))
	k.stamp("koyun_altin", int(k.clock * 7.0) % 6, top, 0.8)


func _draw_wall() -> void:
	var x: float = k._on(k.me).x + _wall_x * _wall_way
	var area := Rect2(x - 34.0, 28, 68, 330)
	k.draw_rect(Rect2(area.position - Vector2(_wall_way * 60.0, 0), area.size), Color(0.2, 0.4, 1.0, 0.18))
	k.box(area, Color(0.1, 0.28, 0.85, 0.82), 2.0)
	k.draw_rect(Rect2(area.position, Vector2(68, 10)), RetroUI.PANEL_BEIGE)
	k.text(area.position + Vector2(34, 60), ":(", 30, Color.WHITE, true, 0)
	for i in 12:
		k.draw_rect(Rect2(area.position + Vector2(8, 84 + i * 19), Vector2(18 + (i * 37) % 34, 4)), Color(1, 1, 1, 0.75))


## Silahın resmi: kart, yuva ve gösteri aynı yerden çizer.
func icon(key: String, at: Vector2, size: float) -> void:
	match key:
		"makas":
			k._draw_scissors(at, -0.7, size / 27.0)
			return
		"kirkma":
			k._draw_clipper(at, 0.0, size / 36.0, false)
			return
		"yun":
			k._draw_yarn(at, size * 0.4, 0.4, k.C_WOOL, "")
			return
		"menu":
			var page := Rect2(at - Vector2(0.4, 0.45) * size, Vector2(0.8, 0.9) * size)
			k.box(page, RetroUI.PANEL_BEIGE, 1.0)
			for i in 3:
				k.draw_rect(Rect2(page.position + Vector2(0.1, 0.12 + i * 0.28) * size, Vector2(0.6, 0.16) * size), RetroUI.ACCENT_RED if i == 2 else RetroUI.TEXT_DIM)
			return
	var row: Dictionary = MIXES[key] if MIXES.has(key) else (LASTS[key] if LASTS.has(key) else k.ARMS[key])
	var cell := W3Art.cell(row.sheet, row.frame).size
	k.stamp(row.sheet, row.frame, at, size / (maxf(cell.x, cell.y) * W3Art.PX))


## Kart ekranının altındaki tarif şeridi: hangi ikili kaynaşmaya yakın?
func draw_plans(area: Rect2) -> void:
	var list := plans().slice(0, 3)
	if list.is_empty():
		k.draw_string(k.THIN, area.position + Vector2(4, 22), "İki ayrı huylu silah Sv.3 olunca KAYNAŞIR.", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.TEXT_DIM)
		return
	for i in list.size():
		var plan: Dictionary = list[i]
		var ready: bool = plan.near >= 1.0
		var slot := Rect2(area.position + Vector2(i * 150.0, 0), Vector2(144, 34))
		k.box(slot, RetroUI.HEADER_DARK if not ready else Color("5a3a78"), 1.5)
		if ready:
			k.draw_rect(slot.grow(1.5), RetroUI.ACCENT_AMBER, false, 1.5)
		for n in 2:
			var key: String = plan.a if n == 0 else plan.b
			var mid := slot.position + Vector2(17 + n * 46, 13)
			icon(key, mid, 20.0)
			if OF_ARM.has(key):
				sign_at(OF_ARM[key], mid + Vector2(12, -5), 0.65)
				var rank: int = mini(FUSE, k.arms[key])
				k.draw_string(k.THIN, slot.position + Vector2(4 + n * 46, 31), "Sv.%d/%d" % [rank, FUSE], HORIZONTAL_ALIGNMENT_CENTER, 28, 8, RetroUI.ACCENT_GREEN if rank >= FUSE else RetroUI.TEXT_DIM)
		k.text(slot.position + Vector2(40, 18), "+", 11, RetroUI.TEXT_LIGHT, true, 0)
		k.text(slot.position + Vector2(90, 18), "=", 11, RetroUI.TEXT_LIGHT, true, 0)
		var last := LASTS.has(plan.key)
		if known(plan.key if last else "kay_" + plan.key):
			icon(plan.key, slot.position + Vector2(119, 16), 26.0)
		else:
			k.text(slot.position + Vector2(119, 22), "?", 18, RetroUI.ACCENT_AMBER, true, 0)


## Kaynaşma anı: iki silah çarpışır, yenisi doğar.
func draw_show() -> void:
	var t := 1.0 - show_left / SHOW
	var mid := Vector2(320, 176)
	k.draw_rect(Rect2(-12, 22, 664, 350), Color(0.04, 0.02, 0.1, 0.7))
	var last := LASTS.has(show.key)
	var row: Dictionary = LASTS[show.key] if last else MIXES[show.key]
	var hit := 0.34
	if t < hit:
		var pull := 1.0 - pow(t / hit, 3.0)
		for n in 2:
			var key: String = show.a if n == 0 else show.b
			var at := mid + Vector2((-1.0 if n == 0 else 1.0) * 190.0 * pull, sin(t * 40.0) * 3.0)
			for huy: String in huys_of(key):
				k.draw_circle(at, 34.0, Color(HUYS[huy].tint, 0.25))
			icon(key, at, 52.0)
		return
	var age := (t - hit) / (1.0 - hit)
	var tints: Array = huys_of(show.key).map(func(huy: String) -> Color: return HUYS[huy].tint)
	for i in 16:
		var a := i * TAU / 16.0 + age * 0.8
		var ray := Vector2.from_angle(a)
		k.draw_colored_polygon(PackedVector2Array([mid, mid + Vector2.from_angle(a - 0.09) * 260.0, mid + ray * 270.0, mid + Vector2.from_angle(a + 0.09) * 260.0]), Color(tints[i % tints.size()], 0.3))
	var pop := 1.0 + 0.6 * pow(maxf(0.0, 1.0 - age * 3.0), 2.0)
	k.draw_circle(mid, 52.0 * pop, Color(tints[0], 0.35))
	icon(show.key, mid, 74.0 * pop)
	k.text(mid + Vector2(0, -66), "SON KAYNAŞMA" if last else "KAYNAŞMA", 12, RetroUI.TEXT_LIGHT)
	k.text(mid + Vector2(0, 66), row.name, 22, RetroUI.ACCENT_AMBER)
	k.text(mid + Vector2(0, 84), row.text, 9, RetroUI.TEXT_LIGHT)
	if show.first:
		k.text(mid + Vector2(0, 102), "İLK KEZ! KATALOG'a yazıldı.", 10, RetroUI.ACCENT_GREEN)
	if age < 0.25:
		k.draw_rect(Rect2(-12, 22, 664, 350), Color(1, 1, 1, 0.9 * (1.0 - age * 4.0)))
