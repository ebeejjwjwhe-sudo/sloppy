extends W3Kat
## 17. kat BİZİM KALE KAÇTI: futbol, ama kale topa gider. Bir direği tut çek, öbürü yere çakılı kalır; aradaki lastik file üstünden geçtiği herkesi yutar.
## Bırakınca kale çakılı direğe doğru fırlar, yolda da yutar; durunca içindekiler tek topak olup rakip kaleye gider. Boş file de iş görür, şut beklenmez.
## Tarifler ve deneyim w3_kale_kadro.gd, görünüş w3_kale_cizim.gd, resimler tools/build_kale.py.

const Kadro := preload("res://scripts/w3/kat/w3_kale_kadro.gd")
const Cizim := preload("res://scripts/w3/kat/w3_kale_cizim.gd")
const Rakip := preload("res://scripts/w3/kat/w3_kale_rakip.gd")
const RECIPES := Kadro.RECIPES

const DEMOS: Array[Dictionary] = [
	{"id": "rakip", "name": "RAKİP KALE DE KAÇTI: ISIR, YUT, ŞUTLA"},
	{"id": "dolu", "name": "DÖRT HUY SAHADA, FİLE YARI DOLU"},
	{"id": "karisim", "name": "KARIŞIM HAZIR: BIRAK, KAFA GÖZ YARILSIN"},
	{"id": "evrim", "name": "EVRİMLEŞMİŞ FUTBOLCULAR"},
	{"id": "kay", "name": "ÜÇ TRANSFER SAHADA"},
	{"id": "son0", "name": "SON: AÇ KALAN KALE"},
	{"id": "son1", "name": "SON: MEKSİKA DALGASI"},
	{"id": "son2", "name": "SON: TEK KALE MAÇ"},
]

const NAME := "BİZİM KALE KAÇTI"
const ICON := ["kl_simge", 26, 0.8, 1]
const HOW: Array[String] = [
	"Bir direği TUT, ÇEK. File gerilir, üstünden geçtiği herkesi yutar.",
	"BIRAK: kale öbür direğe doğru uçar, içindekiler şut olur.",
	"Fileye son giren iki oyuncu şutun ne yapacağını belirler.",
	"Sağ tık DÜDÜK: herkes kaleye koşar. Kaleci güçlüyse kalabalık yolla.",
]
const COUNT := "Atılan gol"
const SHOW := {
	"verb": "KALEYİ ÇEK, GOL AT", "pay": "Her gol para verir. Çok oyunculu gol çok verir.",
	"steps": [["tut", "Kalenin direğini tut"], ["surukle", "Çek, oyuncuları file yutsun"], ["birak", "Karşı kaleye doğru bırak"]],
	"time": 10.0, "warm": 2, "goal": "2 gol at",
}
const JOBS: Array[Dictionary] = [
	{"id": "yut", "text": "25 oyuncu yut", "need": 25, "did": "Yutulan oyuncu", "how": [["tut", "Bir direği tut"], ["surukle", "Fileyi oyuncuların üstünden geçir"]]},
	{"id": "dolu", "text": "5 oyunculu gol at", "need": 5, "most": true, "did": "Tek goldeki oyuncu", "how": [["surukle", "Önce beş oyuncu yut"], ["birak", "Sonra kaleye fırlat"]]},
	{"id": "gol", "text": "8 gol at", "need": 8, "did": "Gol", "how": [["bak", "Kaleci her golde güçlenir"], ["sag", "Düdük çal, herkes gelsin"], ["birak", "Kalabalık yolla"]]},
	{"id": "karisim", "text": "3 ayrı şut karışımı yap", "need": 3, "most": true, "did": "Ayrı karışım", "how": [["surukle", "İki AYRI renk oyuncu yut"], ["birak", "Fırlat, huyları karışsın"]]},
	{"id": "mac", "text": "2 maçı 5-0 kazan", "need": 2, "sec": 75, "did": "Kazanılan maç", "how": [["birak", "Beş gol at"], ["bak", "Kazanınca stat değişir"]]},
	{"id": "duvar", "text": "Duvardan sekip gol at", "need": 1, "sec": 90, "did": "Seken gol", "how": [["surukle", "Duvara doğru nişan al"], ["birak", "Sekip girsin"]]},
	{"id": "mesai", "text": "60 saniyede parayı topla", "need": 1, "sec": 60, "did": "Mesai", "how": [["bak", "Önce geliştirme al"], ["bak", "Sonra bildiğin her şeyi kullan"]]},
]

const WILD := {"name": "SAHA LANGIRTA DÖNDÜ", "text": "Demirler sahaya girdi, herkes şişte! Fileyi üstlerinden geçir, adamları demirden kopar. Topağa onlar da vurur.", "wait": "GÖSTERİ BİTSİN, SAHA LANGIRT OLACAK"}
const PEEK := {"sheet": "kl_oyuncu", "frame": 19, "frames": 2, "line": "Kalemizi gördünüz mü? Beyaz, direkli, aç."}

const BOARD: Array[Dictionary] = [
	{"id": "ucret", "name": "GALİBİYET PRİMİ", "text": "Her yutma ve gol daha çok öder.", "cost": 7.0, "grow": 1.62, "most": 8, "value": 0.2, "unit": "x", "sheet": "kl_sey", "frame": 1},
	{"id": "esne", "name": "UZUN LASTİK", "text": "File daha uzağa gerilir.", "cost": 8.0, "grow": 1.6, "most": 6, "value": 0.1, "unit": "x", "sheet": "kl_simge", "frame": 26},
	{"id": "cep", "name": "DERİN FİLE", "text": "Fileye bir oyuncu daha sığar.", "cost": 10.0, "grow": 1.75, "most": 7, "value": 1.0, "unit": "+", "base": 5.0, "sheet": "kl_simge", "frame": 24},
	{"id": "hiz", "name": "YAĞLI KRAMPON", "text": "Direkler daha hızlı koşar.", "cost": 9.0, "grow": 1.6, "most": 6, "value": 0.12, "unit": "x", "sheet": "kl_sey", "frame": 2},
	{"id": "islik", "name": "CİĞERLİ DÜDÜK", "text": "Düdük daha çabuk dolar.", "cost": 11.0, "grow": 1.62, "most": 6, "value": 0.35, "unit": "-sn", "base": 6.0, "sheet": "kl_sey", "frame": 10},
	{"id": "kalaba", "name": "ŞİŞKİN KADRO", "text": "Rakip sahaya bir kişi daha sokar.", "cost": 9.0, "grow": 1.6, "most": 6, "value": 1.0, "unit": "+", "base": 8.0, "sheet": "kl_oyuncu", "frame": 0},
	{"id": "sut", "name": "YAYLI FİLE", "text": "Topak daha hızlı gider, daha çok seker.", "cost": 12.0, "grow": 1.62, "most": 6, "value": 0.09, "unit": "x", "sheet": "kl_sey", "frame": 0},
	{"id": "staj", "name": "ALTYAPI", "text": "Huylar daha çabuk büyür, transferler daha sık vurur.", "cost": 20.0, "grow": 1.8, "most": 4, "value": 0.5, "unit": "+", "sheet": "kl_sey", "frame": 14},
	{"id": "disli", "kind": "u", "name": "DİŞLİ DİREK", "text": "Kale inerken ısırır: yanındakileri de yutar.", "bad": "Isırdığı top patlar.", "cost": 65.0, "grow": 1.0, "most": 1, "need": 10.0, "value": 1.0, "unit": "+", "sheet": "kl_sey", "frame": 9},
	{"id": "yapis", "kind": "u", "name": "SAKIZLI FİLE", "text": "File yanından geçene de yapışır.", "bad": "Sakız ağır, lastik onda bir kısalır.", "cost": 140.0, "grow": 1.0, "most": 1, "need": 20.0, "value": 1.0, "unit": "+", "sheet": "kl_sey", "frame": 13},
	{"id": "geri", "kind": "u", "name": "İADELİ ŞUT", "text": "Gol olmayan topak dağılmaz, fileye geri döner.", "bad": "Şutlar onda bir yavaş çıkar.", "cost": 260.0, "grow": 1.0, "most": 1, "need": 30.0, "value": 1.0, "unit": "+", "sheet": "kl_simge", "frame": 11},
	{"id": "ikiz", "kind": "u", "name": "YAVRU KALE", "text": "Kalen doğurdu: yavrusu aynadaki gibi oynar.", "bad": "Yavrunun golü yarım öder.", "cost": 430.0, "grow": 1.0, "most": 1, "need": 42.0, "value": 1.0, "unit": "+", "sheet": "kl_sey", "frame": 3},
	{"id": "dev", "kind": "u", "name": "MAÇIN TOPAĞI", "text": "Her beşinci şut dev çıkar, iki kat öder.", "bad": "Ondan sonraki şut cılız çıkar.", "cost": 720.0, "grow": 1.0, "most": 1, "need": 56.0, "value": 1.0, "unit": "+", "sheet": "kl_simge", "frame": 10},
	{"id": "kacak", "kind": "u", "name": "KALE BAŞINA BUYRUK", "text": "Tutmadığında kale kendi avlanır, kendi vurur.", "bad": "Bazen ters tarafa vurur.", "cost": 1050.0, "grow": 1.0, "most": 1, "need": 72.0, "value": 1.0, "unit": "+", "sheet": "kl_sey", "frame": 2},
]

const THINGS: Array[Dictionary] = [
	{"id": "top", "name": "UNUTULAN TOP", "text": "Maçta top da varmış. Kimse bakmıyordu.", "rare": 0, "sheet": "kl_sey", "frame": 0},
	{"id": "kimse", "name": "KİMSE DOKUNMADI", "text": "Rüzgâr da dokunmadı. Yine de düştü.", "rare": 0, "sheet": "kl_oyuncu", "frame": 10},
	{"id": "kart", "name": "KARTLI OYUNCU", "text": "Kart görünce fiyatı ikiye katlandı.", "rare": 1, "sheet": "kl_sey", "frame": 4},
	{"id": "adam", "name": "ADAM GOL OLDU", "text": "Top yoktu. Adam girdi, saydılar.", "rare": 1, "sheet": "kl_oyuncu", "frame": 2},
	{"id": "kaleci", "name": "KALECİ DE GOL", "text": "Tuttu. Tuttuğuyla birlikte içeri girdi.", "rare": 1, "sheet": "kl_oyuncu", "frame": 17},
	{"id": "kalegol", "name": "KALEYE KALE ATTIN", "text": "Hakem kitaba baktı. Kitapta kale de yoktu.", "rare": 4, "sheet": "kl_simge", "frame": 26},
	{"id": "verkac", "name": "KENDİNLE VER KAÇ", "text": "Duvara attın, kendin tuttun. Takım oyunu.", "rare": 2, "sheet": "kl_simge", "frame": 11},
	{"id": "altintop", "name": "ALTIN TOP", "text": "Ödül törenini beklemeden aldın.", "rare": 2, "sheet": "kl_sey", "frame": 1},
	{"id": "taraftar", "name": "ÜSTSÜZ TARAFTAR", "text": "Boyası terleyince forma aktı.", "rare": 1, "sheet": "kl_oyuncu", "frame": 19},
	{"id": "yildiz", "name": "YÜZ MİLYONLUK", "text": "Fileye bedava girdi. Menajeri ağlıyor.", "rare": 3, "sheet": "kl_oyuncu", "frame": 18},
	{"id": "otobus", "name": "ÇEKİLEN OTOBÜS", "text": "Kalenin önüne çektiler. Muayenesi yokmuş.", "rare": 3, "sheet": "kl_sey", "frame": 7},
	{"id": "langirt", "name": "ŞİŞTEN KOPAN", "text": "Yirmi yıldır aynı demirde. İlk kez yürüdü.", "rare": 2, "sheet": "kl_oyuncu", "frame": 21},
]
const DEX: Array[Dictionary] = THINGS + Kadro.DEX

const RULES: Dictionary = {
	"yuvarla": {"name": "TOPAK YUVARLANIR", "text": "Topak yavaşlamadan gider, saha boyunca seker."},
	"buyume": {"name": "FİLEDE ŞİŞER", "text": "Filede bekleyen oyuncu büyür, golü yarı fazla öder."},
	"tekrar": {"name": "ŞUT YANKISI", "text": "Her şutun arkasından saydam bir topak daha çıkar."},
	"bulasma": {"name": "SAKATLIK BULAŞIR", "text": "Devrilen oyuncu yanındakini de devirir."},
	"kavga": {"name": "İKİ OYUNCU BİRLEŞTİ", "text": "Üst üste düşen iki oyuncu tek kartlı oyuncu olur, iki kat öder."},
	"miknatis": {"name": "KALE ÇEKİYOR", "text": "Yakındaki oyuncular fileye doğru kayar."},
	"yercekimsiz": {"name": "AY MAÇI", "text": "Devrilen oyuncu uzun uçar, kaleye daha çok adam girer."},
}

const COMBOS: Array[Dictionary] = [
	{"id": "makas", "a": "disli", "b": "hiz", "name": "ÇİFT ISIRIK", "text": "Dişli direk iki kat uzağı ısırır."},
	{"id": "zamk", "a": "yapis", "b": "cep", "name": "SAKIZDA YER VAR", "text": "Dolu fileye iki kişi daha yapışır."},
	{"id": "bumerang", "a": "geri", "b": "sut", "name": "BUMERANG ŞUT", "text": "Geri dönen topak yolda çarptığını da getirir."},
	{"id": "aile", "a": "ikiz", "b": "kalaba", "name": "YAVRU BÜYÜDÜ", "text": "Yavru kalenin golü tam öder."},
	{"id": "kutlama", "a": "dev", "b": "ucret", "name": "TRİBÜN AYAKTA", "text": "Dev topak gol olunca tribün para atar."},
	{"id": "gece", "a": "kacak", "b": "islik", "name": "KALE DÜDÜK ÇALDI", "text": "Başına buyruk kale düdüğü kendi çalar."},
	{"id": "servis", "a": "kalaba", "b": "nakliyat:istif", "name": "KARGOYLA GELEN KADRO", "text": "Her maç başında altı oyuncu birden sahaya iner."},
]

const BAKI: Dictionary = {
	"istif": {"need": "cep", "name": "TAKIM HALİNDE", "text": "Altı ve üstü oyuncuyla gelen gol dörtte bir fazla öder."},
	"hinc": {"need": "ucret", "name": "RÖVANŞ", "text": "Kaleci kurtarınca sıradaki gol iki kat öder."},
	"uyku": {"need": "kalaba", "name": "UYURGEZER KALE", "text": "Üç saniye dokunmazsan kale kendisi oynar."},
	"kibir": {"need": "sut", "name": "DOKUNMADAN GİRDİ", "text": "Duvara değmeden giren gol üçte bir fazla öder."},
	"obur": {"need": "islik", "name": "MAÇ SONU SOFRASI", "text": "Yutulan her yirminci oyuncu on kat öder."},
}

const EVENTS: Array[Dictionary] = [
	{"id": "yagmur", "name": "TOP YAĞIYOR", "text": "Gökten top yağıyor, fileyi aç", "time": 11.0, "tint": "e8f4ff"},
	{"id": "taraftar", "name": "TARAFTAR SAHAYA İNDİ", "text": "Kalabalık karşıya koşuyor, önünü kes", "time": 12.0, "tint": "ff9a8a"},
	{"id": "cay", "name": "KALECİ ÇAYA GİTTİ", "text": "Kale boş, goller iki kat", "time": 12.0, "tint": "ffe07a"},
	{"id": "kacti", "name": "ONLARIN KALESİ DE KAÇTI", "text": "Rakip kale sahada geziyor, nişan al", "time": 14.0, "tint": "ffb0f0"},
	{"id": "var", "name": "VAR İNCELEMESİ", "text": "Her gol bir daha oynanır, bir daha öder", "time": 14.0, "tint": "8fe8b0"},
	{"id": "buz", "name": "SAHA BUZ TUTTU", "text": "Herkes kayıyor, topak durmuyor", "time": 12.0, "tint": "a8e8ff"},
	{"id": "otobus", "name": "OTOBÜSÜ ÇEKTİLER", "text": "Kalenin önünde otobüs var. Dört kez vur, patlasın", "time": 18.0, "tint": "ffc93a"},
	{"id": "altin", "name": "YÜZ MİLYONLUK TRANSFER", "text": "Altın yıldız sahada. Yut, golü üç kat öder", "time": 14.0, "tint": "ffd95a"},
	{"id": "penalti", "name": "PENALTI NOKTASI", "text": "Parlayan noktadan dolu fileyle vur: kaleci ters köşeye yatar", "time": 13.0, "tint": "ffd95a"},
]

const PAY := 0.048
const FIELD := Rect2(24, 92, 592, 250)
## Bizim kale rakip kalenin içine giremez.
const OWN := Rect2(24, 92, 516, 250)
const MID := Vector2(320, 212)
const REACH := 170.0
const REST := 58.0
const GOALS := 5
const THEMES: Array[String] = ["ÇAMUR SAHA", "KUMSAL", "BUZ PİSTİ", "OTOPARK"]
## Kulübe: transfer kartlarının tribündeki yeri.
const SEATS: Array[Vector2] = [Vector2(276, 46), Vector2(320, 46), Vector2(364, 46)]
## Transferlerin sahadaki yeri.
const HOMES: Array[Vector2] = [Vector2(74, 130), Vector2(60, 212), Vector2(74, 296)]
const RODS: Array[float] = [330.0, 200.0, 440.0, 262.0, 520.0]

var kadro := Kadro.new()
var art := Cizim.new()
## Büyük olay: RAKİP KALE DE KAÇTI.
var rakip := Rakip.new()
var posts: Array[Vector2] = [Vector2(150, 184), Vector2(150, 242)]
## Tutulan direk (-1 yok).
var grab := -1
## Uçuş: {dir, v, left}
var fly: Dictionary = {}
## Filenin sarktığı yer; hareketin gerisinde kalır.
var bag := Vector2(-14, 0)
## Filedekiler: {t (-1 top), gold, card, at}
var net: Array[Dictionary] = []
var passes := 0
## Sahadakiler: {uid, kind: oyuncu, taraftar, yildiz, top; t, at, vel, z, vz, state: 0 koşar, 1 uçar, 2 yerde; wait, ...}
var men: Array[Dictionary] = []
## Topaklar: {uid, at, vel, men, size, kind, age, hits, bounce, passes, weak, ...}
var shots: Array[Dictionary] = []
var acts: Array[Dictionary] = []
var gate := Vector2(604, 212)
var keeper := {"y": 212.0, "power": 1, "out": 0.0, "beat": 0.0}
var bus: Dictionary = {}
var rods: Array[Dictionary] = []
## Yavru kale: aynadaki direkler ve filesi.
var twin_net: Array[Dictionary] = []
var score_now := 0
var pull := 0.0
var whistle := 0.0
var finale: Dictionary = {}
## Kulübeden tutulan kart (transfer numarası, -1 yok).
var card := -1
var joy := 0.0

var _uid := 0
var _open := 0
var _idle := 0.0
var _held_for := 0.0
var _old_mid := Vector2.ZERO
var _spawn := 0.0
var _shot_no := 0
var _eaten := 0
var _revenge := false
var _echoes_due: Array[Dictionary] = []
var _auto: Array[float] = [3.0, 5.0, 7.0]
var _event := {}
var _event_left := 0.0
var _event_next := 20.0
var _event_tick := 0.0
var _event_last := ""
var _also := ""


# ---------------------------------------------------------------- kuruluş ve kayıt

func begin() -> void:
	art.k = self
	rakip.k = self
	rakip.next *= rush()
	if not kadro.unpack(game.progress.fikstur):
		kadro = Kadro.new()
	kadro.mature(self)
	_event_next *= rush()
	_open = kadro.opened()
	keeper.power = need()
	_old_mid = mid()
	for i in 6:
		_man(Vector2(240 + (i % 3) * 66, 172 + (i / 3) * 74), {"calm": 4.0 if kadro.runs == 0 else 0.0})
	_ball(Vector2(380, 212))


func finish() -> void:
	_bank_wait = 0.0
	_pay_out(0.0)
	_keep()


func _keep() -> void:
	game.progress.fikstur = kadro.pack()


func _learn(t: int, amount: int) -> void:
	kadro.gain(self, t, amount)


# ---------------------------------------------------------------- sayılar

func mid() -> Vector2:
	return (posts[0] + posts[1]) * 0.5


func stretch() -> float:
	return REACH * (1.0 + up("esne")) * minf(1.3, reach()) * (0.9 if has_up("yapis") else 1.0)


func room_for() -> int:
	return 5 + int(up("cep")) + (2 if combo("zamk") else 0) + (2 if wild() else 0)


## Kalecinin gücü: topakta bu kadar kişi yoksa tutar. Filenin aldığından fazla olmaz.
func need() -> int:
	return clampi(1 + kadro.wins, 1, mini(9, 4 + int(up("cep"))))


func theme() -> int:
	return kadro.wins % 4


func whistle_time() -> float:
	return 6.0 - up("islik")


func icy() -> bool:
	return _is("buz") or theme() == 2


func _want() -> int:
	return 8 + int(up("kalaba")) + (3 if wild() else 0)


func half() -> float:
	return 44.0


## Filedekilerin son ikisi ne karışımı olur (-1: yok)?
func mix_of(list: Array) -> int:
	var last: Array[int] = []
	for i in range(list.size() - 1, -1, -1):
		if int(list[i].t) >= 0:
			last.append(int(list[i].t))
		if last.size() == 2:
			return Kadro.pair(last[0], last[1])
	return -1


## Topağın ağırlığı: evrimleşmiş oyuncu iki kişi sayılır.
func weight(list: Array) -> int:
	var sum := 0
	for one: Dictionary in list:
		sum += 2 if int(one.t) >= 0 and kadro.evolved[one.t] else 1
	return sum


## Bırakılırsa kalenin gideceği yön: tutulan direkten çakılı direğe.
func aim_way() -> Vector2:
	if grab < 0:
		return Vector2.RIGHT
	var way := posts[1 - grab] - posts[grab]
	return way.normalized() if way.length() > 1.0 else Vector2.RIGHT


## Topak biraz yardım alır: kaleye yakın atılan şut kaleye döner.
func helped(from: Vector2, way: Vector2) -> Vector2:
	var goal := (gate - from).normalized()
	var off := way.angle_to(goal)
	return way.rotated(off * 0.75) if absf(off) < 0.6 else way


# ---------------------------------------------------------------- oyuncular

func _man(at: Vector2, extra := {}) -> Dictionary:
	_uid += 1
	var man := {"uid": _uid, "kind": "oyuncu", "t": randi() % _open, "at": at, "vel": Vector2.ZERO, "z": 0.0, "vz": 0.0, "state": 0, "wait": 0.0, "goal": at, "think": randf(), "turn": 0.0, "gold": false, "card": false, "hurt": 0.0, "calm": 0.0, "age": 0.0, "rod": -1}
	man.merge(extra, true)
	men.append(man)
	return man


func _ball(at: Vector2, extra := {}) -> Dictionary:
	return _man(at, {"kind": "top", "t": -1}.merged(extra, true))


## Direklerin arasındaki çizgiye uzaklık.
static func line_gap(at: Vector2, a: Vector2, b: Vector2) -> float:
	return at.distance_to(Geometry2D.get_closest_point_to_segment(at, a, b))


func twin_posts() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for post in posts:
		out.append(Vector2(post.x, 2.0 * MID.y - post.y))
	return out


func _swallow(man: Dictionary, into: Array[Dictionary], where: Vector2) -> void:
	man.gone = true
	var gold: bool = man.gold
	into.append({"t": int(man.t), "gold": gold, "card": bool(man.card), "at": clock, "fan": man.kind == "taraftar"})
	if man.kind == "top":
		note("altintop" if gold else "top", man.at)
		_earn(man.at, 1.6 if gold else 0.4)
	else:
		var worth := 0.35 * (2.0 if man.card else 1.0) * (2.5 if gold else 1.0)
		_eaten += 1
		if baki("obur") and _eaten % 20 == 0:
			worth *= 10.0
		_earn(man.at, worth)
		job("yut")
		score()
		_learn(man.t, 1 + int(up("staj") * 0.5 + randf() * 0.5))
		if man.kind == "taraftar":
			note("taraftar", man.at)
		if man.kind == "yildiz":
			note("yildiz", man.at)
			shout("YÜZ MİLYON FİLEDE!", RetroUI.ACCENT_AMBER)
		if man.card:
			note("kart", man.at)
		if int(man.rod) >= 0:
			note("langirt", man.at)
	play("al", 0.9 + 0.07 * minf(8.0, into.size()), 50, -2.0)
	if not quiet:
		fx.burst(where, Kadro.TINT[man.t] if int(man.t) >= 0 else RetroUI.TEXT_LIGHT, 5, 90.0)
		if into.size() == room_for():
			_say(mid(), "FİLE DOLDU, BIRAK!", RetroUI.ACCENT_AMBER)


## Oyuncu devrilir, uçar; değen her şey buradan geçer.
func knock(man: Dictionary, push: Vector2, worth := 0.3) -> void:
	if man.has("gone") or float(man.hurt) > 0.0:
		return
	man.hurt = 0.45
	man.state = 1
	man.vel = push
	man.vz = randf_range(120.0, 190.0) * (1.5 if rule("yercekimsiz") else 1.0)
	man.wait = 1.6
	if man.kind != "top":
		_earn(man.at, worth * (2.0 if man.card else 1.0))
	play("tokat", randf_range(0.9, 1.3), 70, -4.0)
	if not quiet:
		fx.dust(man.at, 0.0, 4)
	if rule("bulasma"):
		for other in men:
			if other != man and int(other.state) == 0 and other.at.distance_to(man.at) < 38.0:
				knock(other, push * 0.6, worth * 0.6)
	if rule("kavga") and man.kind == "oyuncu":
		for other in men:
			if other != man and other.kind == "oyuncu" and not other.has("gone") and not man.card and other.at.distance_to(man.at) < 30.0:
				other.gone = true
				man.card = true
				break


func _step_men(delta: float) -> void:
	var center := mid()
	var balls := 0
	for man in men:
		man.age = float(man.age) + delta
		man.hurt = maxf(0.0, float(man.hurt) - delta)
		if man.has("gone"):
			continue
		if man.kind == "top":
			balls += 1
		if int(man.rod) >= 0 and int(man.state) == 0:
			continue
		if int(man.state) == 1 or float(man.z) > 0.0:
			man.at += man.vel * delta
			man.vz = float(man.vz) - 560.0 * (0.55 if rule("yercekimsiz") else 1.0) * delta
			man.z = maxf(0.0, float(man.z) + float(man.vz) * delta)
			man.turn = float(man.turn) + delta * 11.0
			_in_field(man, 0.6)
			if absf(man.at.x - gate.x) < 12.0 and absf(man.at.y - gate.y) < half() and int(man.state) == 1 and man.kind != "top":
				# Uçan adam rakip kaleye girerse o da gol sayılır.
				man.gone = true
				note("adam", man.at)
				_earn(man.at, 1.2, true)
				_say(man.at, "ADAM GOL!", RetroUI.ACCENT_GREEN)
				play("dll_al", 1.2, 90)
				continue
			if float(man.z) <= 0.0 and float(man.vz) < 0.0:
				man.state = 2 if man.kind != "top" else 0
				man.turn = 0.0
				man.vz = 0.0
				man.vel *= 0.3
				if rule("yercekimsiz"):
					_earn(man.at, 0.12)
			continue
		if int(man.state) == 2:
			man.wait = float(man.wait) - delta
			man.at += man.vel * delta
			man.vel *= exp(-(0.8 if icy() else 4.0) * delta)
			_in_field(man, 0.5)
			if float(man.wait) <= 0.0:
				man.state = 0
			continue
		if man.kind == "top":
			_step_ball(man, delta)
			continue
		_run(man, center, delta)
	men = men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))
	_spawn -= delta
	if _spawn <= 0.0:
		_spawn = 0.35
		var count := men.filter(func(man: Dictionary) -> bool: return man.kind == "oyuncu").size()
		if count < _want():
			# Yedekler iki yandan, sahanın her yerinden koşarak girer; yoksa oyun hep rakip kalenin önünde kalırdı.
			var top := randf() < 0.5
			_man(Vector2(randf_range(50.0, 590.0), 96.0 if top else 338.0))
		if balls < 2:
			_ball(Vector2(randf_range(260.0, 460.0), 100.0), {"z": 90.0, "vz": 0.0, "state": 1, "vel": Vector2(randf_range(-40, 40), 60)})


func _in_field(man: Dictionary, bounce: float) -> void:
	if man.kind in ["taraftar"] and int(man.state) == 0:
		return
	var box_now := FIELD
	if man.at.x < box_now.position.x or man.at.x > box_now.end.x:
		man.vel.x *= -bounce
	if man.at.y < box_now.position.y or man.at.y > box_now.end.y:
		man.vel.y *= -bounce
	man.at = man.at.clamp(box_now.position, box_now.end)


func _step_ball(man: Dictionary, delta: float) -> void:
	man.at += man.vel * delta
	man.turn = float(man.turn) + man.vel.x * delta * 0.09
	man.vel *= exp(-(0.2 if icy() else 0.9) * delta)
	_in_field(man, 0.8)
	man.wait = float(man.wait) - delta
	if float(man.wait) > 0.0:
		return
	for other in men:
		if other.kind == "oyuncu" and int(other.state) == 0 and int(other.rod) < 0 and other.at.distance_to(man.at) < 20.0:
			# Rakip kaleye değil, kalenin KENDİSİNE vurur: top nereye gitse kale ordadır.
			man.vel = (mid() + Vector2(0, randf_range(-60, 60)) - man.at).normalized() * randf_range(190.0, 280.0)
			man.wait = 1.6
			play("vur", 1.3, 120, -8.0)
			return


func _run(man: Dictionary, center: Vector2, delta: float) -> void:
	man.calm = maxf(0.0, float(man.calm) - delta)
	man.think = float(man.think) - delta
	var gap := line_gap(man.at, posts[0], posts[1])
	var speed: float = [44.0, 74.0, 52.0, 40.0][man.t]
	if man.kind == "taraftar":
		man.at += man.vel * delta
		man.at.y += sin(float(man.age) * 5.0 + man.uid) * 26.0 * delta
		if man.at.x > 660.0 or man.at.x < -30.0:
			man.gone = true
		return
	if float(man.calm) > 0.0 and pull <= 0.0:
		return
	if pull > 0.0:
		man.goal = center
		speed *= 2.3
	elif man.kind == "yildiz":
		speed = 112.0
		if gap < 105.0 or float(man.think) <= 0.0:
			var away: Vector2 = (man.at - center).normalized().rotated(randf_range(-0.9, 0.9)) * 160.0
			man.goal = _inside(man.at + away)
			if float(man.think) <= 0.0:
				man.think = 0.6
	elif float(man.think) <= 0.0:
		man.think = randf_range(1.0, 2.6)
		var around := center if randf() < 0.45 else MID
		for other in men:
			if other.kind == "top" and randf() < 0.5:
				around = other.at
		man.goal = _inside(around + Vector2.from_angle(randf() * TAU) * randf_range(30.0, 150.0))
	if pull <= 0.0 and man.kind == "oyuncu":
		match int(man.t):
			1:
				# Çalımcı direği görünce yana kaçar.
				if gap < 60.0 and grab >= 0:
					var side: Vector2 = (man.at - Geometry2D.get_closest_point_to_segment(man.at, posts[0], posts[1])).normalized()
					man.at += side.rotated(sin(clock * 7.0 + man.uid) * 1.1) * 60.0 * delta
			2:
				if gap < 58.0 and (grab >= 0 or not fly.is_empty()):
					# Kimse dokunmadı.
					man.state = 2
					man.wait = 2.2
					man.vel = Vector2.ZERO
					note("kimse", man.at)
					return
			3:
				if float(man.age) > 5.0:
					for other in men:
						if other.kind == "oyuncu" and other != man and not other.card and other.at.distance_to(man.at) < 60.0:
							man.age = 0.0
							other.card = true
							_say(other.at, "KART!", RetroUI.ACCENT_AMBER)
							break
	if rule("miknatis") and gap < 110.0:
		man.at = man.at.move_toward(Geometry2D.get_closest_point_to_segment(man.at, posts[0], posts[1]), 58.0 * delta)
	var way: Vector2 = man.goal - man.at
	var wish := way.normalized() * speed if way.length() > 6.0 else Vector2.ZERO
	if int(man.t) == 1:
		wish = wish.rotated(sin(clock * 6.0 + man.uid) * 0.8)
	man.vel = man.vel.lerp(wish, 1.0 - exp(-(1.4 if icy() else 9.0) * delta))
	man.at += man.vel * delta
	man.at = _inside(man.at)


func _inside(at: Vector2) -> Vector2:
	return at.clamp(FIELD.position, FIELD.end)


# ---------------------------------------------------------------- kale

func _hand(delta: float) -> void:
	if pad.alt or pad.hop:
		_idle = 0.0
		if whistle <= 0.0:
			blow(true)
		else:
			play("tirnak", 0.7)
	if card >= 0:
		_idle = 0.0
		if not pad.fire:
			var seat := seat_at(pad.aim)
			if seat >= 0 and kadro.saved[seat] == 5 - card:
				_last(mini(card, 5 - card))
			card = -1
		return
	if pad.tap and grab < 0 and finale.is_empty():
		_idle = 0.0
		var seat := seat_at(pad.aim)
		if seat >= 0:
			card = kadro.saved[seat]
			return
		if not fly.is_empty():
			_land()
		_recoil = Vector2.ZERO
		grab = 0 if pad.aim.distance_to(posts[0]) < pad.aim.distance_to(posts[1]) else 1
		_held_for = 0.0
		play("cirt", 1.2, 80, -4.0)
	if grab >= 0:
		_idle = 0.0
		_held_for += delta
		if pad.fire:
			_drag(pad.aim, delta)
		else:
			_release()


func seat_at(where: Vector2) -> int:
	for i in kadro.saved.size():
		if where.distance_to(SEATS[i]) < 20.0:
			return i
	return -1


## Tutulan direk fareye koşar; çakılı direk lastik bitince sürüklenir.
func _drag(to: Vector2, delta: float) -> void:
	var goal := to.clamp(OWN.position, OWN.end)
	posts[grab] = posts[grab].move_toward(goal, 640.0 * (1.0 + up("hiz")) * minf(1.3, swift()) * delta)
	var other := 1 - grab
	var span := posts[other] - posts[grab]
	var most := stretch()
	if span.length() > most:
		posts[other] = posts[grab] + span.normalized() * most
		if not quiet and randf() < 0.3:
			fx.dust(posts[other], 0.0, 1)


## Topak çıkınca kale geri teper; golden sonra kaleci degaj yapar, sahanın ortasına döner.
var _recoil := Vector2.ZERO
## PENALTI noktası (sıfır: yok).
var spot_at := Vector2.ZERO


## Direkler bilerek birleştirildi: el çırpar gibi yakındakileri ileri sektirir. Yerde yatan sayılmaz, yoksa durduğu yerde para basardı.
func _clap() -> void:
	var c := mid()
	var near := men.filter(func(man: Dictionary) -> bool: return int(man.state) == 0 and int(man.rod) < 0 and man.at.distance_to(c) < 110.0)
	for man: Dictionary in near:
		knock(man, Vector2(320.0, (man.at.y - c.y) * 1.4), 0.15)
	_say(c, "ALKIŞ!", RetroUI.SHIELD_BLUE, 13)
	play("tokat", 1.2)
	if not quiet:
		fx.ring(c, RetroUI.SHIELD_BLUE, 110.0, 0.25)


func _release() -> void:
	var held := grab
	grab = -1
	var span := posts[1 - held] - posts[held]
	var far := span.length()
	if far < 34.0:
		if _held_for > 0.3:
			_clap()
		# Kısa tık: kale fareye doğru zıplar.
		span = pad.aim - mid()
		far = 60.0
	var strong := clampf(far / stretch(), 0.2, 1.0)
	if spot_at != Vector2.ZERO and not net.is_empty() and mid().distance_to(spot_at) < 46.0:
		strong = minf(1.6, strong * 1.6)
		# Kaleci öbür köşeye yatar, şut bitene dek kalkamaz.
		keeper.out = 2.4
		keeper.y = gate.y + (half() - 12.0) * (-1.0 if mid().y > gate.y else 1.0)
		_say(spot_at, "PENALTI!", RetroUI.ACCENT_AMBER, 15)
		play("duduk", 1.3)
		spot_at = Vector2(randf_range(220.0, 440.0), randf_range(140.0, 280.0))
	launch(span.normalized() if span.length() > 1.0 else Vector2.RIGHT, strong)


## Kale fırlar: ağzı açık uçar, yolda da yutar.
func launch(way: Vector2, strong: float) -> void:
	fly = {"dir": way, "v": 430.0 + 300.0 * strong, "left": 50.0 + 150.0 * strong, "strong": strong}
	play("gulle", 1.2, 90, -2.0)
	jolt(1.0 + 2.0 * strong, 0.12)


func _step_goal(delta: float) -> void:
	var center := mid()
	if not fly.is_empty():
		var go: float = float(fly.v) * delta
		fly.left = float(fly.left) - go
		var next: Vector2 = center + fly.dir * go
		var stop := false
		if not OWN.grow(-10.0).has_point(next):
			next = next.clamp(OWN.position + Vector2(10, 10), OWN.end - Vector2(10, 10))
			stop = true
		var wide := (REST + 5.0 * minf(8.0, net.size())) * 0.5
		var side := (posts[0] - posts[1]).normalized()
		var want: Vector2 = fly.dir.orthogonal()
		if side.dot(want) < 0.0:
			want = -want
		var ease_in := 1.0 - exp(-16.0 * delta)
		posts[0] = posts[0].lerp(next + want * wide, ease_in)
		posts[1] = posts[1].lerp(next - want * wide, ease_in)
		var fix: Vector2 = next - mid()
		posts[0] += fix
		posts[1] += fix
		if stop or float(fly.left) <= 0.0:
			_land()
	elif grab < 0:
		# Lastik toplanır.
		var span := posts[1] - posts[0]
		var gap := span.length() - REST
		var way := span.normalized() if span.length() > 1.0 else Vector2.DOWN
		posts[0] += way * gap * minf(0.5, 5.0 * delta)
		posts[1] -= way * gap * minf(0.5, 5.0 * delta)
		for i in 2:
			posts[i] += _recoil * delta
		_recoil *= exp(-4.0 * delta)
		_wander(delta)
	for i in 2:
		posts[i] = posts[i].clamp(OWN.position, OWN.end)
	var now := mid()
	var pace := (now - _old_mid) / maxf(delta, 0.001)
	_old_mid = now
	var drop := Vector2.LEFT * 14.0
	if grab >= 0:
		drop = -pace.limit_length(520.0) * 0.07 if pace.length() > 40.0 else bag
	elif not fly.is_empty():
		drop = -Vector2(fly.dir) * 34.0
	bag = bag.lerp(drop, 1.0 - exp(-9.0 * delta))
	_catch(posts, net, room_for())
	if has_up("ikiz"):
		_catch(twin_posts(), twin_net, maxi(3, room_for() / 2))


func _catch(line: Array[Vector2], into: Array[Dictionary], most: int) -> void:
	var near := 13.0 + (9.0 if has_up("yapis") else 0.0)
	for man in men:
		if man.has("gone") or float(man.z) > 26.0 or float(man.hurt) > 0.0:
			continue
		if line_gap(man.at, line[0], line[1]) > near:
			continue
		if into.size() < most:
			_swallow(man, into, man.at)
		elif man.kind != "top" and (grab >= 0 or not fly.is_empty()):
			var push: Vector2 = (man.at - mid()).normalized() * 210.0
			knock(man, push, 0.15)
	men = men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))
	# Seken topak fileye dönerse ver kaç.
	for shot in shots:
		if float(shot.age) > 0.45 and not shot.ghost and into == net and fly.is_empty() and line_gap(shot.at, line[0], line[1]) < near + float(shot.size) * 0.5 and not shot.has("gone") and passes < 5 and int(shot.rep) == 0:
			shot.gone = true
			for one: Dictionary in shot.men:
				if net.size() < room_for():
					net.append(one)
			passes = int(shot.passes) + 1
			note("verkac", shot.at)
			_say(shot.at, "BİZE ATTI, SAĞ OLSUN" if shot.has("theirs") else "VER KAÇ x%d" % (passes + 1), RetroUI.ACCENT_GREEN, 13)
			play("dll_al", 1.0 + 0.1 * passes, 60)
	shots = shots.filter(func(shot: Dictionary) -> bool: return not shot.has("gone"))


## Kale durdu, içindekiler devam etti.
func _land() -> void:
	var way: Vector2 = fly.dir
	var strong: float = fly.strong
	fly = {}
	if has_up("disli"):
		var far := 88.0 if combo("makas") else 52.0
		for man in men:
			if man.has("gone") or man.at.distance_to(mid()) > far or net.size() >= room_for():
				continue
			if man.kind == "top":
				man.gone = true
				play("patla", 1.5, 90, -8.0)
			else:
				_swallow(man, net, man.at)
		men = men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))
		play("kes_0", 0.9, 90)
	if not quiet:
		fx.dust(posts[0], 0.0, 4)
		fx.dust(posts[1], 0.0, 4)
	if not net.is_empty():
		_kick_off(mid(), way, net, strong, 1.0)
		_recoil = -way * (130.0 + 130.0 * strong)
		net = []
		passes = 0
	if not twin_net.is_empty():
		var other := twin_posts()
		_kick_off((other[0] + other[1]) * 0.5, Vector2(way.x, -way.y), twin_net, strong, 1.0 if combo("aile") else 0.5)
		twin_net = []


## Kimse tutmuyorsa kale kendi gezer; "kaçtı" dedikleri bu.
func _wander(delta: float) -> void:
	_idle += delta
	var alone: bool = has_up("kacak") or (baki("uyku") and _idle > 3.0)
	if _idle < 1.4 and not alone or kadro.runs == 0 and net.is_empty() and not alone:
		return
	var best: Dictionary = {}
	for man in men:
		if man.kind != "top" and (best.is_empty() or man.at.distance_to(mid()) < best.at.distance_to(mid())):
			best = man
	if alone and (net.size() >= mini(room_for(), need() + 1)) and _idle > 0.6:
		_idle = 0.0
		var way := (gate - mid()).normalized()
		if has_up("kacak") and randf() < 0.12:
			way = -way
		launch(way, 0.7)
		return
	if best.is_empty() or net.size() >= room_for():
		return
	if alone and combo("gece") and whistle <= 0.0:
		blow(true)
	var step_now: Vector2 = (best.at - mid()).normalized() * (105.0 if alone else 34.0) * delta
	posts[0] += step_now
	posts[1] += step_now


func blow(by_hand: bool) -> void:
	if by_hand:
		whistle = whistle_time()
	pull = 1.5
	play("duduk", 1.25, 100)
	jolt(1.5, 0.1)
	for man in men:
		man.calm = 0.0
	if not quiet:
		fx.ring(mid(), RetroUI.ACCENT_AMBER, 150.0, 0.4)


# ---------------------------------------------------------------- şut

func _kick_off(at: Vector2, way: Vector2, list: Array[Dictionary], strong: float, share: float) -> void:
	_shot_no += 1
	var kind := mix_of(list)
	var speed := (330.0 + 190.0 * strong) * (1.0 + up("sut")) * minf(1.2, swift()) * (0.9 if has_up("geri") else 1.0)
	var big := 1.0
	if has_up("dev"):
		if _shot_no % 5 == 0:
			big = 2.2
			shout("MAÇIN TOPAĞI!", RetroUI.ACCENT_AMBER)
		elif _shot_no % 5 == 1 and _shot_no > 1:
			speed *= 0.7
	var shot := _shot(at + way * 16.0, helped(at, way) * speed, list, kind, share)
	shot.big = big
	shot.passes = passes
	shot.size = _size_of(list) * big + (13.0 if list.any(func(one: Dictionary) -> bool: return one.has("kale")) else 0.0)
	play("firlat", 1.0, 60)
	if kind >= 0:
		var strong_mix := 1.0
		if kind < 6:
			strong_mix = (kadro.rank(Kadro.PAIRS[kind][0]) + kadro.rank(Kadro.PAIRS[kind][1])) * 0.25 + 0.5
		_effect(kind, shot, strong_mix)
		note(Kadro.entry_of(kind), at)
		job_kind("karisim", kind)
		shout(Kadro.name_of(Kadro.entry_of(kind)), Kadro.TINT[Kadro.PAIRS[kind][0] if kind < 6 else kind - 6])
		if kadro.sewn(self, kind):
			_signed(kind)
	if rule("tekrar"):
		_echoes_due.append({"t": 0.35, "at": at, "vel": shot.vel, "men": list.duplicate(true)})


func _size_of(list: Array) -> float:
	return 11.0 + 2.2 * minf(10.0, list.size())


func _shot(at: Vector2, vel: Vector2, list: Array, kind := -1, weak := 1.0, ghost := false) -> Dictionary:
	_uid += 1
	var shot := {"uid": _uid, "at": _inside(at), "vel": vel, "men": list, "size": _size_of(list), "kind": kind, "age": 0.0, "hits": 0, "bounce": 0, "passes": 0, "weak": weak, "ghost": ghost, "big": 1.0, "turn": 0.0, "home": false, "hop": 0, "boom": false, "cards": 0.0, "rep": 0, "auto": false}
	shots.append(shot)
	return shot


func _step_shots(delta: float) -> void:
	for echo in _echoes_due:
		echo.t = float(echo.t) - delta
		if float(echo.t) <= 0.0:
			_shot(echo.at, echo.vel, echo.men, -1, 0.35, true)
	_echoes_due = _echoes_due.filter(func(echo: Dictionary) -> bool: return float(echo.t) > 0.0)
	for shot: Dictionary in shots.duplicate():
		if shot.has("gone"):
			continue
		shot.age = float(shot.age) + delta
		shot.turn = float(shot.turn) + shot.vel.x * delta * 0.05
		var before: Vector2 = shot.at
		shot.at += shot.vel * delta
		var slip := 0.12 if rule("yuvarla") or icy() else 0.42
		shot.vel *= exp(-slip * delta)
		if _at_gate(shot, before):
			continue
		_walls(shot)
		_shot_kind(shot, delta)
		_shot_men(shot)
		if not bus.is_empty() and float(shot.hurt if shot.has("hurt") else 0.0) <= 0.0 and Rect2(bus.at - Vector2(26, 46), Vector2(52, 92)).grow(float(shot.size) * 0.5).has_point(shot.at):
			shot.hurt = 0.4
			shot.vel = Vector2(-absf(shot.vel.x), shot.vel.y + randf_range(-80, 80))
			_hit_bus()
		shot.hurt = maxf(0.0, float(shot.get("hurt", 0.0)) - delta)
		var tired: bool = shot.vel.length() < 70.0 or float(shot.age) > (7.0 if rule("yuvarla") else 4.5)
		if shot.home:
			shot.vel = (mid() - shot.at).normalized() * 330.0
			if shot.at.distance_to(mid()) < 24.0:
				shot.gone = true
				for one: Dictionary in shot.men:
					if net.size() < room_for():
						net.append(one)
				play("dll_al", 0.9, 80)
		elif tired:
			if has_up("geri") and not shot.ghost and not shot.auto and shot.weak >= 1.0:
				shot.home = true
				shot.passes = 0
			else:
				_scatter(shot)
	shots = shots.filter(func(shot: Dictionary) -> bool: return not shot.has("gone"))


func _walls(shot: Dictionary) -> void:
	var hit := false
	if shot.at.x < FIELD.position.x and shot.vel.x < 0.0 or shot.at.x > FIELD.end.x and shot.vel.x > 0.0:
		shot.vel.x *= -0.9
		hit = true
	if shot.at.y < FIELD.position.y and shot.vel.y < 0.0 or shot.at.y > FIELD.end.y and shot.vel.y > 0.0:
		shot.vel.y *= -0.95
		hit = true
	shot.at = _inside(shot.at)
	if hit and not shot.home:
		shot.bounce = int(shot.bounce) + 1
		if int(shot.bounce) <= 3 + lv("sut") / 2 and not shot.has("theirs"):
			# Seken topak kaleye biraz daha döner.
			var way := helped(shot.at, shot.vel.normalized())
			if asks("duvar"):
				way = way.lerp((gate - shot.at).normalized(), 0.7).normalized()
			shot.vel = way * maxf(shot.vel.length(), 240.0)
		play("top", 0.9, 60)
		jolt(1.5, 0.08)
		if not quiet:
			fx.dust(shot.at, 0.0, 5)
		if int(shot.kind) == 1:
			_shock(shot)


func _shot_men(shot: Dictionary) -> void:
	for man in men:
		if man.has("gone") or man.kind == "top" and int(man.state) == 1 or float(man.hurt) > 0.0 or man.at.distance_to(shot.at) > float(shot.size) + 9.0:
			continue
		if shot.home and combo("bumerang") and man.kind != "top" and shot.men.size() < room_for():
			man.gone = true
			shot.men.append({"t": int(man.t), "gold": bool(man.gold), "card": bool(man.card), "at": clock, "fan": false})
			_learn(man.t, 1)
			continue
		if int(shot.kind) == 2 and man.kind != "top" and shot.men.size() < room_for() + 5 and not shot.ghost:
			# İtiraz korusu: yanına gelen topağa katılır.
			man.gone = true
			shot.men.append({"t": int(man.t), "gold": bool(man.gold), "card": bool(man.card), "at": clock, "fan": false})
			shot.size = _size_of(shot.men) * float(shot.big)
			_earn(man.at, 0.3 * float(shot.weak))
			job("yut")
			continue
		var side: Vector2 = (man.at - shot.at).normalized() * 120.0
		shot.hits = int(shot.hits) + 1
		knock(man, shot.vel * 0.62 + side, 0.3 * float(shot.weak))
		if int(shot.kind) == 1:
			_shock(shot)
		if int(shot.kind) == 0 and int(shot.hop) < 6:
			_next_head(shot, man)
	men = men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))


## Seken kafa: sıradaki adama döner, adam kalmayınca kaleye.
func _next_head(shot: Dictionary, from: Dictionary) -> void:
	shot.hop = int(shot.hop) + 1
	var best: Dictionary = {}
	for man in men:
		if man == from or man.kind == "top" or man.has("gone") or int(man.state) != 0 or float(man.hurt) > 0.0:
			continue
		var gap: float = man.at.distance_to(shot.at)
		if gap < 210.0 and (best.is_empty() or gap < best.at.distance_to(shot.at)):
			best = man
	var goal: Vector2 = best.at if not best.is_empty() and int(shot.hop) < 6 else gate
	shot.vel = (goal - shot.at).normalized() * maxf(360.0, shot.vel.length())
	play("top", 1.0 + 0.1 * int(shot.hop), 40)


## Dalga: çevredeki herkes rakip kaleye doğru uçar.
func _shock(shot: Dictionary) -> void:
	if shot.boom:
		return
	shot.boom = true
	acts.append({"kind": 1, "at": shot.at, "t": 0.0, "life": 0.5})
	for man in men:
		if man.at.distance_to(shot.at) < 125.0 and man.kind != "top":
			knock(man, (gate + Vector2(0, randf_range(-30, 30)) - man.at).normalized() * randf_range(330.0, 520.0), 0.4 * float(shot.weak))
	play("patla", 1.0, 90)
	jolt(5.0, 0.2)
	if not quiet:
		fx.ring(shot.at, Kadro.TINT[0], 125.0, 0.35)


func _shot_kind(shot: Dictionary, delta: float) -> void:
	match int(shot.kind):
		2:
			for man in men:
				if man.kind != "top" and int(man.rod) < 0 and man.at.distance_to(shot.at) < 160.0:
					man.at = man.at.move_toward(shot.at, 230.0 * delta)
		4:
			shot.cards = float(shot.cards) - delta
			if float(shot.cards) <= 0.0 and int(shot.hop) < 12:
				shot.cards = 0.09
				shot.hop = int(shot.hop) + 1
				acts.append({"kind": 200, "at": shot.at, "vel": Vector2.from_angle(int(shot.hop) * 2.4) * 330.0, "t": 0.0, "life": 0.7, "weak": shot.weak})


## Topak rakip kaleye vardı mı?
func _at_gate(shot: Dictionary, before: Vector2) -> bool:
	# Kaçan kaleye giren şutu w3_kale_rakip.gd sayar; onun topağı bize gol olmaz.
	if rakip.phase in [1, 2] or shot.has("theirs"):
		return false
	if shot.home or _is("otobus") and not bus.is_empty() and int(bus.hp) > 0 and absf(shot.at.y - bus.at.y) < 40.0:
		return false
	var crossed: bool = before.x <= gate.x and shot.at.x >= gate.x - 6.0 or absf(shot.at.x - gate.x) < 9.0
	if not crossed or absf(shot.at.y - gate.y) > half() + float(shot.size) * 0.3 or shot.vel.x < 0.0 and not _is("kacti"):
		return false
	var heavy := weight(shot.men)
	var guarded: bool = float(keeper.out) <= 0.0 and not _is("cay")
	if guarded and absf(float(keeper.y) - shot.at.y) < 24.0 + float(shot.size) * 0.5:
		if heavy < int(keeper.power) and float(shot.big) < 2.0 and int(shot.kind) != 6 and not wild():
			keeper.power = maxi(1, int(keeper.power) - 1)
			keeper.beat = 1.0
			_revenge = true
			_say(shot.at - Vector2(30, 0), "KALECİ TUTTU! %d KİŞİ LAZIM" % (int(keeper.power)), RetroUI.ACCENT_RED, 12)
			play("ret", 1.0)
			shot.vel = Vector2(-210, randf_range(-120, 120))
			shot.at.x = gate.x - 34.0
			_scatter(shot)
			return true
		keeper.out = 2.4
		note("kaleci", gate)
	_goal(shot)
	return true


func _goal(shot: Dictionary) -> void:
	shot.gone = true
	var n: int = shot.men.size()
	var worth := 1.7 * pow(maxf(1.0, n), 1.12) + 0.15 * minf(10.0, shot.hits)
	var gold := false
	for one: Dictionary in shot.men:
		var t: int = one.t
		if one.gold:
			gold = true
		if one.card:
			worth += 1.4
		if t < 0:
			worth += 0.8
			continue
		if kadro.evolved[t]:
			worth += 1.0
		if rule("buyume"):
			worth += 0.9 * clampf((clock - float(one.at)) / 6.0, 0.0, 1.0)
		if not shot.ghost and not shot.auto:
			_learn(t, 1)
	worth *= 1.0 + 0.2 * mini(4, shot.bounce) + 0.3 * int(shot.passes)
	if gold:
		worth *= 3.0
	if float(shot.big) > 1.5:
		worth *= 2.0
		if combo("kutlama"):
			worth += 8.0
			art.joy = 2.0
	if _is("cay"):
		worth *= 2.0
	if baki("istif") and n >= 6:
		worth *= 1.25
	if baki("kibir") and int(shot.bounce) == 0:
		worth *= 1.33
	if baki("hinc") and _revenge:
		worth *= 2.0
	_revenge = false
	worth *= float(shot.weak)
	if not shot.ghost and rakip.phase >= 3 and shot.men.any(func(one: Dictionary) -> bool: return one.has("kale")):
		rakip.scored()
	if grab < 0 and fly.is_empty() and not shot.ghost and not shot.auto and mid().x > 330.0:
		_recoil = Vector2(-560, 0)
	_earn(gate - Vector2(40, 0), worth, true)
	if _is("var"):
		acts.append({"kind": 300, "at": gate, "t": 0.0, "life": 1.1, "worth": worth, "n": n})
	joy = 1.0
	keeper.power = need()
	if shot.ghost:
		play("dll_al", 1.3, 90, -4.0)
		return
	job("gol")
	feat()
	if int(shot.bounce) > 0:
		job("duvar")
	if not shot.auto:
		job("dolu", float(n))
	kadro.runs += 1
	score_now += 1
	_opened_new()
	play("dll_al", 0.9 + 0.06 * score_now)
	jolt(3.0 + minf(4.0, n * 0.5), 0.2)
	if not quiet:
		var rakip_in: bool = shot.men.any(func(one: Dictionary) -> bool: return one.has("kale"))
		# Art arda goller üst üste yazılmaz.
		_say(gate - Vector2(70, 34.0 - 24.0 * (score_now % 3)), "KALE KALEYE GİRDİ!" if rakip_in else ("GOL!" if n < 2 else "%d KİŞİLİK GOL!" % n), RetroUI.ACCENT_AMBER, 18)
		fx.burst(gate, RetroUI.ACCENT_AMBER, 10 + n * 2, 220.0, Vector2(-1, 0))
	# Gol olanlar bir daha oynamak için yandan geri gelir (yedekler zaten koşuyor).
	if score_now >= GOALS:
		_won()


func _won() -> void:
	score_now = 0
	kadro.wins += 1
	keeper.power = need()
	job("mac")
	_earn(MID, 7.0, true)
	art.joy = 2.5
	shout("MAÇ BİTTİ 5-0! SIRADAKİ: " + THEMES[theme()], RetroUI.ACCENT_AMBER)
	play("duduk", 0.7)
	play("dll_al", 0.7)
	if combo("servis"):
		for i in 6:
			_man(Vector2(300 + i * 44, 100), {"z": 60.0 + i * 14.0, "state": 1, "vel": Vector2(0, 50)})
	_keep()


## Topak dağılır: içindekiler yere serilir, tekrar toplanabilir.
func _scatter(shot: Dictionary) -> void:
	shot.gone = true
	if shot.ghost:
		return
	_earn(shot.at, 0.2 * shot.men.size() * float(shot.weak))
	play("kirildi", 1.2, 90, -5.0)
	if shot.auto:
		return
	for one: Dictionary in shot.men:
		if one.has("kale"):
			rakip.drop(shot.at)
			continue
		var push := Vector2.from_angle(randf() * TAU) * randf_range(40.0, 130.0)
		var extra := {"state": 1, "vel": push + shot.vel * 0.25, "vz": randf_range(80.0, 160.0), "hurt": 0.5, "wait": 1.8, "gold": one.gold, "card": one.card}
		if int(one.t) < 0:
			_ball(shot.at, extra)
		else:
			extra.t = one.t
			_man(shot.at, extra)


func _opened_new() -> void:
	var now := kadro.opened()
	if now <= _open:
		return
	_open = now
	shout("YENİ HUY: " + Kadro.HUY[now - 1], Kadro.TINT[now - 1])
	play("paket_dogdu")
	for i in 3:
		_man(Vector2(420 + i * 40, 110 + i * 90), {"t": now - 1})


# ---------------------------------------------------------------- karışımlar

func _effect(kind: int, shot: Dictionary, strong: float) -> void:
	var weak: float = float(shot.weak) * strong
	match kind:
		3:
			for side: float in [-0.36, 0.36]:
				var one := _shot(shot.at, shot.vel.rotated(side), shot.men.slice(0, 2).duplicate(true), 30, 0.4 * weak, true)
				one.size = 13.0
		5:
			var y := 212.0
			var best := 0
			for man in men:
				var count := men.filter(func(other: Dictionary) -> bool: return absf(other.at.y - man.at.y) < 34.0 and other.kind != "top").size()
				if count > best:
					best = count
					y = man.at.y
			acts.append({"kind": 5, "at": Vector2(-30, y), "t": 0.0, "life": 2.6, "got": 0, "weak": weak})
			play("kaydir", 1.3, 90)
		6:
			shot.big = maxf(float(shot.big), 1.9)
			shot.size = _size_of(shot.men) * 1.9
		7:
			var twin := _shot(Vector2(shot.at.x, 2.0 * MID.y - shot.at.y), Vector2(shot.vel.x, -shot.vel.y), shot.men.duplicate(true), 31, 0.5 * weak, true)
			twin.vel = helped(twin.at, twin.vel.normalized()) * twin.vel.length()
			twin.size = shot.size
		8:
			for man in men:
				if man.kind != "top" and int(man.state) == 0:
					man.state = 2
					man.wait = 3.6
					man.vel = Vector2.ZERO
					_earn(man.at, 0.14 * weak)
			acts.append({"kind": 8, "at": MID, "t": 0.0, "life": 0.7})
		9:
			for i in 10:
				var goal := Vector2(randf_range(90, 590), randf_range(100, 335))
				var live := men.filter(func(man: Dictionary) -> bool: return man.kind != "top")
				if not live.is_empty() and randf() < 0.8:
					goal = live.pick_random().at
				acts.append({"kind": 201, "at": goal, "t": -0.09 * i, "life": 0.45, "weak": weak})


func _step_acts(delta: float) -> void:
	for act in acts:
		var was: float = act.t
		act.t = was + delta
		if float(act.t) < 0.0:
			continue
		match int(act.kind):
			5:
				act.at.x += 290.0 * delta
				for man in men:
					if man.kind != "top" and not man.has("gone") and int(act.got) < 8 and man.at.distance_to(act.at) < 38.0:
						man.gone = true
						act.got = int(act.got) + 1
						_earn(man.at, 0.5 * float(act.weak))
						job("yut")
						play("al", 0.8 + 0.08 * int(act.got), 40)
				if act.at.x > gate.x and was < float(act.life):
					act.t = act.life
					if int(act.got) > 0:
						_earn(gate - Vector2(40, 0), 0.9 * int(act.got) * float(act.weak), true)
						_say(gate - Vector2(50, 20), "SEDYEYLE %d GOL" % int(act.got), Kadro.TINT[3], 13)
			200:
				act.at += act.vel * delta
				for man in men:
					if man.kind != "top" and not man.has("gone") and man.at.distance_to(act.at) < 18.0:
						_sent_off(man, 0.7 * float(act.weak))
						act.t = act.life
						break
			201:
				if float(act.t) >= float(act.life) and was < float(act.life):
					play("vur", 1.5, 40, -6.0)
					for man in men:
						if man.kind != "top" and not man.has("gone") and man.at.distance_to(act.at) < 26.0:
							_sent_off(man, 0.8 * float(act.weak))
							break
			300:
				if float(act.t) >= 0.8 and was < 0.8:
					_earn(gate - Vector2(40, 0), float(act.worth) * 0.6, true)
					_say(Vector2(320, 130), "VAR: YİNE GOL!", RetroUI.ACCENT_GREEN, 16)
					play("dll_al", 1.4)
	acts = acts.filter(func(act: Dictionary) -> bool: return float(act.t) < float(act.life))
	men = men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))


## Kırmızı kart: sahadan çıkar, para bırakır.
func _sent_off(man: Dictionary, worth: float) -> void:
	man.gone = true
	_earn(man.at, worth * (2.0 if man.card else 1.0))
	if not quiet:
		fx.burst(man.at, RetroUI.ACCENT_RED, 8, 130.0)


# ---------------------------------------------------------------- transferler ve son

func _signed(kind: int) -> void:
	shout("TRANSFER: " + Kadro.name_of("kay_%d" % kind), RetroUI.ACCENT_AMBER)
	play("paket_dogdu", 0.8)
	jolt(4.0, 0.25)
	if not quiet:
		fx.burst(SEATS[kadro.saved.size() - 1], RetroUI.ACCENT_AMBER, 24, 240.0)
	_keep()


## Transferler yerinden, kendi karışımıyla küçük şut çeker.
func _step_kadro(delta: float) -> void:
	for i in kadro.saved.size():
		_auto[i] -= delta
		if _auto[i] > 0.0 or men.size() < 3:
			continue
		_auto[i] = 7.0 / (1.0 + 0.2 * lv("staj"))
		var kind: int = kadro.saved[i]
		var list: Array = Kadro.PAIRS[kind].map(func(t: int) -> Dictionary: return {"t": t, "gold": false, "card": false, "at": clock, "fan": false})
		var shot := _shot(HOMES[i], helped(HOMES[i], (gate - HOMES[i]).normalized().rotated(randf_range(-0.3, 0.3))) * 400.0, list, kind, 0.45)
		shot.auto = true
		_effect(kind, shot, 1.0)
		play("firlat", 1.4, 80, -5.0)


## İki transfer kulübeden kalkar, maç biter gibi olur ama bitmez.
func _last(kind: int) -> void:
	grab = -1
	fly = {}
	finale = {"kind": kind, "t": 0.0, "beat": 0, "wild": wild()}
	if not wild():
		kadro.saved.erase(kind)
		kadro.saved.erase(5 - kind)
	note("son_%d" % kind)
	shout(Kadro.name_of("son_%d" % kind), RetroUI.ACCENT_AMBER)
	play("kaydir", 0.5)
	jolt(8.0, 0.5)
	_keep()


func _step_finale(delta: float) -> void:
	if finale.is_empty():
		return
	var was: float = finale.t
	finale.t = was + delta
	var t: float = finale.t
	match int(finale.kind):
		0:
			# Aç kalan kale: ağzını saha boyu açar, iki kez geçer.
			var x := final_x(t)
			for man in men:
				if absf(man.at.x - x) < 34.0:
					_eat_last(man, 0.9)
			posts[0] = Vector2(x, 104)
			posts[1] = Vector2(x, 330)
		1:
			# Dalga: üç kez soldan sağa, önüne geleni kaleye iter.
			var x := fposmod(t, 1.5) / 1.5 * 700.0 - 30.0
			for man in men:
				if man.at.x < x and man.at.x > x - 60.0 and man.kind != "top":
					man.at.x = minf(gate.x, x + 4.0)
					man.at.y = move_toward(man.at.y, gate.y, 260.0 * delta)
					man.state = 0
					if man.at.x > gate.x - 16.0:
						_eat_last(man, 1.0)
			_spawn -= delta * 5.0
		_:
			# İki kale el çırpar gibi kapanır.
			var beat := floori(t / 1.0)
			if beat != int(finale.beat) and t < 4.6:
				finale.beat = beat
				var got := 0
				for man in men:
					if absf(man.at.x - 320.0) < 230.0:
						_eat_last(man, 0.8)
						got += 1
				_say(MID, "TEK KALE: %d GOL" % got, RetroUI.ACCENT_AMBER, 18)
				jolt(8.0, 0.25)
				play("cokus", 1.2)
			_spawn -= delta * 6.0
			for man in men:
				man.at.x = move_toward(man.at.x, 320.0, 90.0 * delta)
	men = men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))
	if int(finale.kind) == 0:
		_spawn -= delta * 5.0
	if t >= 4.8:
		_earn(gate - Vector2(60, 0), 16.0, true)
		if not wild():
			feat(3.0)
			kadro.runs += 3
			job("gol", 3.0)
			_opened_new()
		var kind: int = finale.kind
		finale = {}
		if kind == 0:
			posts[0] = Vector2(170, 184)
			posts[1] = Vector2(170, 242)
		_old_mid = mid()
		art.joy = 2.5
		jolt(6.0, 0.4)


static func final_x(t: float) -> float:
	return 40.0 + 550.0 * pingpong(t / 1.6, 1.0)


func _eat_last(man: Dictionary, worth: float) -> void:
	if man.has("gone"):
		return
	man.gone = true
	_earn(man.at, worth * (2.0 if man.card or man.gold else 1.0))
	if man.kind != "top":
		job("yut")
	play("gol_ham", randf_range(0.9, 1.3), 60, -3.0)


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	_hand(delta)
	whistle = maxf(0.0, whistle - delta * minf(1.3, swift()))
	pull = maxf(0.0, pull - delta)
	joy = maxf(0.0, joy - delta)
	if not bus.is_empty():
		bus.beat = maxf(0.0, float(bus.beat) - delta * 3.0)
	if finale.is_empty():
		_step_goal(delta)
		_step_kadro(delta)
		rakip.step(delta)
	_step_finale(delta)
	_step_men(delta)
	_step_rods(delta)
	_step_shots(delta)
	_step_acts(delta)
	_step_gate(delta)
	_step_event(delta)
	_pay_out(delta)
	if not quiet:
		art.tick(delta)


func _step_gate(delta: float) -> void:
	keeper.out = maxf(0.0, float(keeper.out) - delta)
	keeper.beat = maxf(0.0, float(keeper.beat) - delta * 2.0)
	if rakip.phase in [1, 2]:
		gate = rakip.mid()
		return
	var home := Vector2(604, 212)
	if _is("kacti"):
		home = Vector2(520.0 + 84.0 * cos(clock * 0.9), 212.0 + 78.0 * sin(clock * 1.3))
	gate = gate.move_toward(home, 150.0 * delta)
	var goal := gate.y + 26.0 * sin(clock * 1.7)
	for shot in shots:
		if shot.vel.x > 0.0 and shot.at.x > 380.0 and not shot.ghost:
			goal = shot.at.y
	# Penaltıda yatan kaleci köşesinde kalır.
	if _is("penalti") and float(keeper.out) > 0.0:
		return
	keeper.y = move_toward(float(keeper.y), clampf(goal, gate.y - half() + 12.0, gate.y + half() - 12.0), (70.0 + 6.0 * mini(10, kadro.wins)) * delta)


## Langırt demirleri: adamlar aşağı yukarı gider, topağa vurur, koparılınca yerine yenisi çıkar.
func _step_rods(delta: float) -> void:
	for i in rods.size():
		var rod := rods[i]
		rod.t = float(rod.t) + delta
		rod.spin = maxf(0.0, float(rod.spin) - delta * 3.0)
		for n in 3:
			var y := 142.0 + n * 72.0 + 30.0 * sin(float(rod.t) * 1.5 + i * 1.7)
			var man: Dictionary = {}
			for other in men:
				if int(other.rod) == i * 3 + n and int(other.state) == 0:
					man = other
			if man.is_empty():
				rod.wait[n] = float(rod.wait[n]) - delta
				if float(rod.wait[n]) <= 0.0:
					rod.wait[n] = 1.8
					_man(Vector2(rod.x, y), {"kind": "langirt", "rod": i * 3 + n, "t": randi() % _open})
				continue
			man.at = Vector2(rod.x, y)
		for shot in shots:
			if absf(shot.at.x - float(rod.x)) < 14.0 and float(rod.spin) <= 0.0:
				rod.spin = 1.0
				if not shot.home:
					shot.vel = (gate - shot.at).normalized().rotated(randf_range(-0.4, 0.4)) * 520.0
				play("top", 1.3, 60)
	for man in men:
		if int(man.rod) >= 0 and int(man.state) != 0:
			man.rod = -1
			man.kind = "oyuncu"


# ---------------------------------------------------------------- kazanç

func _rate() -> float:
	return PAY * (0.6 if wild() else 1.0) * (1.0 + up("ucret")) * sqrt(strength())


var _bank := 0.0
var _bank_best := 0.0
var _bank_big := false
var _bank_at := Vector2(320, 180)
var _bank_wait := 0.0


## Küçük kazançlar birikir, çeyrek saniyede bir tek yazıyla ödenir.
func _earn(where: Vector2, value: float, big := false) -> void:
	_bank += value * _rate()
	_bank_big = _bank_big or big
	if value >= _bank_best:
		_bank_best = value
		_bank_at = where


func _pay_out(delta: float) -> void:
	_bank_wait -= delta
	# Onda birin altı "+0.0" diye görünürdü; birikmesi beklenir, çıkarken kalan ödenir.
	if _bank > (0.1 if delta > 0.0 else 0.0) and _bank_wait <= 0.0:
		_bank_wait = 0.24
		pay(_bank_at.clamp(Vector2(50, 90), Vector2(590, 330)), _bank, _bank_big)
		_bank = 0.0
		_bank_best = 0.0
		_bank_big = false


func _say(where: Vector2, words: String, tint: Color, size_now := 11) -> void:
	if not quiet:
		fx.word(where.clamp(Vector2(110, 100), Vector2(530, 330)) - Vector2(0, 26), words, tint, size_now, 1.1)


# ---------------------------------------------------------------- olaylar

func _is(event: String) -> bool:
	return not _event.is_empty() and (_event.id == event or _also == event)


func _step_event(delta: float) -> void:
	if _event.is_empty():
		if rakip.phase != 0 or rakip.next <= 0.0:
			return
		_event_next -= delta * event_pace()
		if _event_next <= 0.0 and not wild() and finale.is_empty() and kadro.runs >= 5:
			var pick := fresh(EVENTS.map(func(item: Dictionary) -> String: return item.id).filter(func(what: String) -> bool: return what != _event_last))
			_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == pick)[0])
		return
	_event_left -= delta
	_event_tick -= delta
	if _event_tick <= 0.0:
		_event_tick = 0.45
		if _is("yagmur") and men.size() < 34:
			_ball(Vector2(randf_range(70, 570), randf_range(110, 320)), {"z": 190.0, "state": 1, "gold": randf() < 0.18})
		if _is("taraftar") and men.size() < 38:
			for i in 2:
				_man(Vector2(-16, randf_range(104, 332)), {"kind": "taraftar", "vel": Vector2(randf_range(95, 150), 0)})
	if _event_left <= 0.0:
		_end_event()


func _end_event() -> void:
	if not bus.is_empty():
		bus = {}
	spot_at = Vector2.ZERO
	_event = {}
	_also = ""
	_event_next = randf_range(13.0, 19.0) * rush()


func _start_event(what: Dictionary) -> void:
	_event = what
	_event_last = what.id
	_event_left = what.time
	_event_tick = 0.0
	spot_at = Vector2.ZERO
	shout(what.name, Color(str(what.tint)))
	play("cakis_uyari")
	match str(what.id):
		"otobus":
			bus = {"at": Vector2(548, 212), "hp": 4, "beat": 0.0}
		"altin":
			_man(Vector2(480, 130), {"kind": "yildiz", "t": 1, "gold": true})
		"penalti":
			spot_at = Vector2(randf_range(240.0, 440.0), randf_range(145.0, 275.0))


func _hit_bus() -> void:
	bus.hp = int(bus.hp) - 1
	bus.beat = 1.0
	_earn(bus.at, 1.5, true)
	play("cokus", 1.4, 80, -3.0)
	jolt(4.0, 0.2)
	if int(bus.hp) > 0:
		_say(bus.at, "%d VURUŞ KALDI" % int(bus.hp), RetroUI.ACCENT_AMBER)
		return
	note("otobus", bus.at)
	_earn(bus.at, 9.0, true)
	play("patla", 0.7)
	jolt(9.0, 0.4)
	if not quiet:
		fx.burst(bus.at, RetroUI.ACCENT_AMBER, 40, 320.0)
	# İçinden bütün takım dökülür.
	for i in 8:
		_man(bus.at, {"state": 1, "vel": Vector2.from_angle(PI + randf_range(-1.1, 1.1)) * randf_range(120, 260), "vz": 170.0, "wait": 2.0, "hurt": 0.4})
	bus = {}
	_event_left = minf(_event_left, 1.0)


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

const WILD_PAIRS := [["taraftar", "cay"], ["yagmur", "var"], ["taraftar", "kacti"], ["buz", "yagmur"], ["taraftar", "var"], ["yagmur", "taraftar"]]


var _wild_last := false


func wild_ready() -> bool:
	return (finale.is_empty() or bool(finale.get("wild", false))) and rakip.phase == 0


## Kale de istilacıları patlatır: direkler ve filenin ortası.
func hands() -> PackedVector2Array:
	return PackedVector2Array([pad.aim, posts[0], posts[1], mid()])


func wild_start() -> void:
	_wild_last = false
	_end_event()
	rakip.stop()
	rods.clear()
	card = -1
	play("kaydir", 0.6)
	_rod()


func _rod() -> void:
	if rods.size() < RODS.size():
		rods.append({"x": RODS[rods.size()], "t": randf() * 3.0, "spin": 0.0, "wait": [0.0, 0.0, 0.0]})


func wild_beat(n: int) -> void:
	_end_event()
	var both: Array = WILD_PAIRS[n % WILD_PAIRS.size()]
	for which: String in both:
		_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == which)[0])
	_also = both[0]
	_rod()
	for rod in rods:
		rod.spin = 1.0
	if n >= 5 and not _wild_last:
		_wild_last = true
		_last([2, 0, 1][_shot_no % 3])
	else:
		blow(false)
	jolt(2.0 + n, 0.3)


func wild_end() -> void:
	_wild_last = false
	_end_event()
	rods.clear()
	for man in men:
		if int(man.rod) >= 0:
			man.rod = -1
			man.kind = "oyuncu"
			knock(man, Vector2.from_angle(randf() * TAU) * 160.0, 0.0)
	while net.size() > room_for():
		net.pop_front()
	_event_next = 16.0


func wild_skip() -> void:
	_wild_last = false
	finale = {}
	rakip.stop()
	kadro.runs = maxi(kadro.runs, Kadro.OPEN_AT[3])
	_opened_new()


# ---------------------------------------------------------------- robot

var _bot_wait := 0.5
var _bot_mode := 0
var _bot_goal := Vector2.ZERO
var _bot_time := 0.0


## Orta karar oyuncu: yakın direği tutar, adamların üstünden geçirir, dolunca kaleye çevirip bırakır.
func bot(delta: float) -> void:
	_bot_wait -= delta
	_bot_time += delta
	pad.fire = _bot_mode > 0
	if not finale.is_empty():
		pad.fire = false
		_bot_mode = 0
		return
	if whistle <= 0.0 and randf() < delta * 0.5:
		pad.alt = true
	match _bot_mode:
		0:
			if _bot_wait > 0.0:
				return
			for i in kadro.saved.size():
				var pal := kadro.saved.find(5 - kadro.saved[i])
				if pal > i:
					pad.aim = SEATS[i]
					pad.tap = true
					pad.fire = true
					_bot_goal = SEATS[pal]
					_bot_mode = 4
					_bot_time = 0.0
					return
			# Kaleden uzaktaki direk tutulur ki öbürü hedef tarafta kalsın.
			var pick := 0 if posts[0].distance_to(gate) > posts[1].distance_to(gate) else 1
			pad.aim = pad.aim.move_toward(posts[pick], 900.0 * delta)
			if pad.aim.distance_to(posts[pick]) < 9.0:
				pad.tap = true
				pad.fire = true
				_bot_mode = 1
				_bot_time = 0.0
		1:
			var enough := mini(room_for(), maxi(need() + 1, 3))
			if net.size() >= enough or _bot_time > 3.2:
				_bot_mode = 2
				_bot_time = 0.0
				return
			if rakip.phase == 3:
				_bot_mode = 2
				_bot_time = 0.0
				return
			if rakip.phase == 2 or rakip.phase == 1 and rakip.hurt <= 0.0 and net.size() >= 2:
				pad.aim = pad.aim.move_toward(rakip.mid(), 430.0 * delta)
				return
			var best: Dictionary = {}
			for man in men:
				if int(man.state) != 1 and man.kind != "top" and (best.is_empty() or man.at.distance_to(pad.aim) < best.at.distance_to(pad.aim)):
					best = man
			if not best.is_empty():
				pad.aim = pad.aim.move_toward(best.at, 430.0 * delta)
		2:
			var hold := posts[1 - grab] if grab >= 0 else mid()
			var target := gate
			# Duvar işinde kaleye değil, kalenin en yakın duvardaki aksine nişan alır.
			if asks("duvar"):
				target.y = 2.0 * (FIELD.position.y if hold.y < FIELD.get_center().y else FIELD.end.y) - gate.y
			var goal := _inside(hold - (target - hold).normalized() * stretch() * 0.85)
			pad.aim = pad.aim.move_toward(goal, 560.0 * delta)
			if pad.aim.distance_to(goal) < 8.0 or _bot_time > 1.6:
				pad.fire = false
				_bot_mode = 0
				_bot_wait = randf_range(0.7, 1.2)
		4:
			pad.aim = pad.aim.move_toward(_bot_goal, 300.0 * delta)
			if pad.aim.distance_to(_bot_goal) < 3.0:
				pad.fire = false
				_bot_mode = 0
				_bot_wait = 0.5


# ---------------------------------------------------------------- F2

func demo(what: String) -> void:
	wild_skip()
	kadro.xp.fill(Kadro.XP[1])
	kadro.saved.clear()
	acts.clear()
	shots.clear()
	men.clear()
	net.clear()
	twin_net.clear()
	fly = {}
	grab = -1
	card = -1
	whistle = 0.0
	posts[0] = Vector2(170, 184)
	posts[1] = Vector2(170, 242)
	_old_mid = mid()
	for i in 10:
		_man(Vector2(260 + (i % 5) * 58, 150 + (i / 5) * 120), {"t": i % 4})
	var list: Array = [3, 2, 1, 0]
	match what:
		"karisim":
			list = [3, 1, 0, 2]
		"evrim":
			kadro.xp.fill(Kadro.XP[2])
			for i in 4:
				game.progress.boards["kale:" + Kadro.NEED[i]] = maxi(1, lv(Kadro.NEED[i]))
			kadro.mature(self)
	for t: int in list:
		net.append({"t": t, "gold": false, "card": false, "at": clock, "fan": false})
	if what == "rakip":
		net.resize(2)
		rakip.start()
	if what == "kay":
		for i in 3:
			kadro.saved.append(i)
			note("kay_%d" % i)
	elif what.begins_with("son"):
		var kind := int(what.right(1))
		for which: int in [kind, 5 - kind]:
			kadro.saved.append(which)
			note("kay_%d" % which)
	_keep()


## W3_IZ=1 denemesinde: ne oluyor?
func trace() -> String:
	return "gol %d maç %d filede %d adam %d topak %d deneyim %s dikiş %s transfer %s kaleci %d yutulan %d olay %s" % [kadro.runs, kadro.wins, net.size(), men.size(), shots.size(), kadro.xp, kadro.glue, kadro.saved, keeper.power, _eaten, _event.get("id", "-")]


func _draw() -> void:
	art.draw()
