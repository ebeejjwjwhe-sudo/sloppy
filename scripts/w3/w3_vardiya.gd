class_name W3Vardiya
extends RefCounted
## VARDİYA: katların tekrar tekrar oynanan turu. Hedefi doldur, bir kural kartı daha al, hedef büyüsün; istediğin yerde ikramiyeyi al ve çık.
## Hedef dolmazsa birikmiş ikramiye gider. İkramiye, turda kazandığın paranın payıdır; pay her turda büyür.
## Dört ayrı oyun biçimi vardır, her katın hedefi, adı ve üç turda bir gelen belası (katın kendi olayı) kendine göredir:
##   "sure"  süre bitmeden sayıyı doldur
##   "ekle"  süre kısadır, her iş süre ekler
##   "ip"    çubuk kendi kendine boşalır, iş yaptıkça dolar; dibe inerse biter
##   "can"   süre yok, üç can var; yediğin her darbe birini götürür
## Göl, Parkur, Dev Madeni ve gecesi olan Kuzular'ın kendi döngüsü var, burada yoktur. Robotlar enter_kat ile girer, vardiya görmez.
## Yeni kat: PLAN'a satır. Sayılar tools/w3_kat_test.tscn -- <id> vardiya ile ölçülür.

## need: ilk turun hedefi (feat sayacı), grow: her turda çarpanı, time: saniye, add: "ekle"de iş başına saniye, drain: "ip"te saniyede boşalan iş sayısı.
## extra: ikinci turdan sonra sıraya giren özel hedefler {job, need, text, most?}; need her görünüşte biraz büyür. events: üçüncü turların belası.
const PLAN: Dictionary[String, Dictionary] = {
	"poligon": {"name": "BASKIN", "mode": "can", "goal": "%d slop indir", "need": 30, "grow": 1.25, "how": "Süre yok, üç canın var. Vurulursan biri gider.",
		"extra": [{"job": "sekti", "need": 5, "text": "%d mermiyi havada vur"}, {"job": "kafa", "need": 10, "text": "%d kafa vuruşu"}, {"job": "rehin", "need": 1, "text": "%d rehine kurtar"}], "events": ["kagit", "suru", "duello", "ikizler", "varil"]},
	"piyango": {"name": "ÇEKİLİŞ", "mode": "sure", "goal": "%d topu cebe sok", "need": 14, "grow": 1.3, "time": 60.0, "how": "Zil çalmadan topları cebe sok.",
		"extra": [{"job": "kenar", "need": 1, "text": "Kenar cebe %d top"}, {"job": "elli", "need": 40, "text": "Bir topu %d çiviye çarptır", "most": true}], "events": ["grev", "suru"]},
	"bufe": {"name": "SERVİS", "mode": "can", "goal": "%d müşteri doyur", "need": 8, "grow": 1.25, "how": "Üç can: aç giden her müşteri birini götürür.",
		"extra": [{"job": "seri", "need": 6, "text": "Üst üste %d kusursuz servis", "most": true}], "events": ["otobus", "fare", "karisik", "mutlu"]},
	"etiket": {"name": "TEMİZLİK", "mode": "sure", "goal": "%d etiket sök", "need": 60, "grow": 1.28, "time": 60.0, "how": "Yeni reklam gelmeden sök.",
		"extra": [{"job": "yumak", "need": 14, "text": "Tek yumakta %d etiket", "most": true}, {"job": "temiz", "need": 3, "text": "%d eşyayı tertemiz yap"}], "events": ["yagmur", "basici", "ruzgar", "kedi", "kesinti"]},
	"beyan": {"name": "KUYRUK", "mode": "ip", "goal": "Kuyruğu erit", "need": 10, "grow": 1.15, "drain": 0.06, "how": "Kuyruk hep uzar, onayladıkça kısalır. Kapıya dayanırsa mesai biter.",
		"extra": [{"job": "sok", "need": 14, "text": "%d parça sök"}, {"job": "bavul", "need": 3, "text": "%d bavul taşıt"}], "events": ["palto", "goz", "kol", "yay", "bag"]},
	"asfalt": {"name": "ETAP", "mode": "ekle", "goal": "%d araba uçur", "need": 60, "grow": 1.3, "time": 24.0, "add": 0.1, "how": "Yakıtın az. Uçan her araba depoya yakıt koyar.",
		"extra": [{"job": "dalga", "need": 14, "text": "Tek dalgada %d araba", "most": true}, {"job": "hedef", "need": 5, "text": "Kamyona, zepline %d araba"}], "events": ["konvoy", "tir", "yagmur", "koni", "ters"]},
	"hece": {"name": "YAYIN", "mode": "ekle", "goal": "%d av yakala", "need": 20, "grow": 1.28, "time": 24.0, "add": 0.25, "how": "Yayın kısa. Her av yayını uzatır.",
		"extra": [{"job": "bir", "need": 5, "text": "%d söz birleştir"}, {"job": "vur", "need": 2, "text": "%d tam vuruş"}], "events": ["agir", "koro", "balon", "yanki", "dev"]},
	"gulle": {"name": "YIKIM", "mode": "ekle", "goal": "%d eşya kır", "need": 32, "grow": 1.28, "time": 28.0, "add": 0.16, "how": "Komşu polisi aradı. Kırılan her eşya onu biraz oyalar.",
		"extra": [{"job": "zincir", "need": 10, "text": "Tek savuruşta %d eşya", "most": true}, {"job": "tur", "need": 12, "text": "Direkte %d tam tur"}], "events": ["piyano", "misafir", "cam", "robot", "kargo", "deprem"]},
	"ust": {"name": "MASA", "mode": "ip", "goal": "Masayı ayakta tut", "need": 50, "grow": 1.2, "drain": 0.8, "how": "Masa kendi kendine çöker, canlıları sevindirdikçe toparlanır.",
		"extra": [{"job": "zincir", "need": 8, "text": "Tek çekişte %d canlı", "most": true}, {"job": "dilek", "need": 25, "text": "%d canlıya istediğini ver"}], "events": ["goc", "logo", "egik", "klon", "tek", "simge"]},
	"ameliyat": {"name": "NÖBET", "mode": "ip", "goal": "Nabzı yükselt", "need": 120, "grow": 1.22, "drain": 1.5, "how": "Nabız düşer, parça çıkardıkça yükselir. Düz çizgi olursa nöbet biter.",
		"extra": [{"job": "zincir", "need": 12, "text": "Tek basışta %d parça", "most": true}, {"job": "hasta", "need": 2, "text": "%d hasta taburcu et"}], "events": ["hapsirik", "mikrop", "uyan", "gidik", "kola"]},
	"korku": {"name": "GECE", "mode": "ip", "goal": "Sabahı getir", "need": 36, "grow": 1.2, "drain": 0.5, "how": "Karanlık bastırır, kaçırdığın her yaratık ışığı büyütür.",
		"extra": [{"job": "tur", "need": 4, "text": "Birini %d oda koştur", "most": true}, {"job": "panik", "need": 5, "text": "Tek ekranla %d yaratık", "most": true}], "events": ["sigorta", "tatbikat", "burun", "tur", "ayna"]},
	"nakliyat": {"name": "SEFER", "mode": "sure", "goal": "%d organ teslim et", "need": 3, "grow": 1.3, "time": 75.0, "how": "Mesai bitmeden teslim et.",
		"extra": [{"job": "takla", "need": 8, "text": "Kamyonu %d kez devir"}, {"job": "is", "need": 4, "text": "%d ayrı iş gördür", "most": true}], "events": ["yokus", "trafik", "kasirga", "altin", "bavul"]},
	"kale": {"name": "DEVRE", "mode": "ekle", "goal": "%d gol at", "need": 4, "grow": 1.3, "time": 40.0, "add": 2.0, "how": "Hakem saate bakıyor. Her gol uzatma getirir.",
		"extra": [{"job": "yut", "need": 30, "text": "%d oyuncu yut"}, {"job": "dolu", "need": 4, "text": "Tek golde %d oyuncu", "most": true}], "events": ["yagmur", "taraftar", "cay", "buz", "altin"]},
	"gures": {"name": "RAUNT", "mode": "sure", "goal": "%d güreşçi fırlat", "need": 30, "grow": 1.25, "time": 50.0, "how": "Gong çalmadan ringi boşalt.",
		"extra": [{"job": "zincir", "need": 4, "text": "%d kişilik zincir kur", "most": true}, {"job": "tokat", "need": 60, "text": "%d tokat at"}], "events": ["sandalye", "yag", "ay", "hormon", "tahta"]},
	"muze": {"name": "SOYGUN", "mode": "can", "goal": "%d eser kaçır", "need": 10, "grow": 1.25, "how": "Süre yok, üç canın var. Bekçi yakalarsa biri gider.",
		"extra": [{"job": "kule", "need": 6, "text": "%d eserlik kule yap", "most": true}, {"job": "carp", "need": 20, "text": "%d bekçi devir"}], "events": ["okul", "isik", "boya", "supurge", "canli"]},
}
const HEARTS := 3
## Ele alınan ikramiye: n. tur o turda kazanılanın bu kadarını ekler.
const SHARE := 0.25
const SHARE_STEP := 0.15
const SHARE_MOST := 1.0
## Turu yarıda bırakıp çıkan ikramiyenin bu kadarını alır.
const LEAVE := 0.5
## Çubuk bu paydan başlar ("ip").
const PULL_START := 0.45

var game: W3Game
## Ders ya da kart seçimi beklenirken "bekle", tur sürerken "tur", arada "ara"; vardiya yoksa "".
var phase := ""
var kat: W3Kat
var plan := {}
var turn := 0
var goal := {}
var have := 0.0
var need := 1.0
var left := 0.0
var time := 1.0
var hearts := 0
var pot := 0.0
## Bu turun süresi ve kata oturulduğundan beri her işin sayısı (ders ve tools/w3_kat_test -- vardiya okur).
var spent := 0.0
var counts: Dictionary[String, float] = {}
var _from := 0.0
var _hurt_wait := 0.0
var _gap := 0.0
## Katın hazır olmasını bekleyen bela.
var _due := ""


static func has(id: String) -> bool:
	return PLAN.has(id)


## Makineye oturuldu. Ders varsa önce o (W3KatDersUI bitince ready() çağırır).
func arrive(to: W3Kat) -> void:
	kat = to
	plan = PLAN.get(to.id, {})
	phase = "bekle"
	turn = 0
	pot = 0.0
	counts.clear()
	var seen := game.progress.seen
	if W3KatDers.has(to.id) and "oyna_" + to.id not in seen:
		game.tell(&"lesson", {"id": to.id})
	else:
		ready()


## Ders bitti ya da hiç yoktu: kural kartı seçtir. İlk katta kural yoktur, tek kural da odanın kendisidir.
func ready() -> void:
	if kat == null:
		return
	if game.progress.opened >= 2:
		game.tell(&"pick_rule", {"add": false})
	else:
		chosen()


## Kart seçildi (ya da geçildi).
func chosen() -> void:
	if kat == null:
		return
	if plan.is_empty():
		phase = ""
		return
	turn += 1
	goal = goal_of(kat.id, turn, power(kat.id))
	need = goal.need
	have = 0.0
	_gap = 0.0
	spent = 0.0
	hearts = HEARTS
	time = float(plan.get("time", 1.0))
	left = time
	if plan.mode == "ip" and goal.job == "":
		have = need * PULL_START
	elif plan.mode == "ip":
		# Özel hedefin çubuğu yoktur, süresi vardır.
		time = 60.0
		left = time
	_from = game.progress.earned[kat.index]
	phase = "tur"
	game.tell(&"shift", {"id": kat.id, "turn": turn, "text": goal.text, "trouble": goal.trouble, "how": plan.how})
	_due = goal.trouble


## Tezgâhından ne kadarı alındıysa hedef o kadar büyür (hepsi alınmışsa iki kat): kat güçlenince vardiya boşa düşmesin.
func power(id: String) -> float:
	var most := 0
	var got := 0
	for item: Dictionary in W3Kats.board(id):
		most += int(item.most)
		got += int(game.progress.boards.get(item.id if ":" in str(item.id) else id + ":" + str(item.id), 0))
	return 1.0 + float(got) / maxf(1.0, most)


## n. turun hedefi: düz sayı ile katın özel hedefleri dönüşümlü gelir, her üçüncü tur belalıdır.
static func goal_of(id: String, n: int, strong := 1.0) -> Dictionary:
	var row: Dictionary = PLAN[id]
	var events: Array = row.events
	var bad: String = events[(n / 3 - 1) % events.size()] if n % 3 == 0 and not events.is_empty() else ""
	if n % 2 == 0 and not row.extra.is_empty():
		var at := n / 2 - 1
		var item: Dictionary = row.extra[at % row.extra.size()]
		# "most" işler tek seferde yapılır; büyüdükçe kaç kez istendiği artar, boyu az büyür.
		if item.get("most", false):
			var size := ceilf(float(item.need) * (1.0 + 0.12 * at))
			return {"job": item.job, "need": 2.0 + at, "most": size, "text": "%d KEZ: %s" % [2 + at, item.text % int(size)], "trouble": bad}
		var count := ceilf(float(item.need) * (1.0 + 0.3 * at) * strong)
		return {"job": item.job, "need": count, "most": 0.0, "text": item.text % int(count), "trouble": bad}
	var sum := ceilf(float(row.need) * pow(row.grow, n - 1) * strong)
	return {"job": "", "need": sum, "most": 0.0, "text": row.goal % int(sum) if "%d" in row.goal else row.goal, "trouble": bad}


## Katın sayacı (job "" ise feat). W3Kat.feat ve W3Kat.job çağırır.
func count(job: String, amount: float) -> void:
	counts[job] = counts.get(job, 0.0) + amount
	if phase != "tur":
		return
	if job == "" and plan.mode == "ekle":
		left = minf(time, left + amount * float(plan.add))
	if job != goal.job:
		return
	if goal.most > 0.0:
		# Aynı zincir art arda bildirilir: iki sayım arasında soluk vardır.
		if amount >= goal.most and _gap <= 0.0:
			have += 1.0
			_gap = 2.0
	else:
		have += amount


func rush() -> float:
	return maxf(0.55, 1.0 - 0.06 * (turn - 1)) if phase == "tur" and turn > 1 else 1.0


## Oyuncu darbe yedi: yalnız "can" biçiminde can götürür.
func hurt() -> void:
	if phase != "tur" or plan.mode != "can" or _hurt_wait > 0.0 or game.cosku.left > 0.0:
		return
	_hurt_wait = 1.2
	hearts -= 1
	game.audio.play("vur", 0.7)
	game.jolt(5.0, 0.3)


func uses_time() -> bool:
	return plan.mode in ["sure", "ekle"] or plan.mode == "ip" and goal.job != ""


func tick(delta: float) -> void:
	if phase != "tur" or kat == null or kat.paused():
		return
	_hurt_wait = maxf(0.0, _hurt_wait - delta)
	_gap = maxf(0.0, _gap - delta)
	if _due != "" and kat.wild_ready() and game.cosku.left <= 0.0:
		_trouble(_due)
		_due = ""
	if have >= need:
		_done()
		return
	# Coşku sürerken saat durur: çılgınlık vardiyayı yakmasın.
	if game.cosku.left > 0.0:
		return
	spent += delta
	var before := ceili(left)
	if uses_time():
		left -= delta
		if left < 6.0 and ceili(left) != before:
			game.audio.play("odak", 1.6, 200)
	elif plan.mode == "ip":
		# İlk dört saniye nefes payı.
		if spent > 4.0:
			have -= float(plan.drain) * pow(1.12, turn - 1) * delta
	if uses_time() and left <= 0.0 or plan.mode == "can" and hearts <= 0 or plan.mode == "ip" and goal.job == "" and have <= 0.0:
		_fail()


func share() -> float:
	return minf(SHARE_MOST, SHARE + SHARE_STEP * (turn - 1))


func _done() -> void:
	phase = "ara"
	var won := maxf(0.0, game.progress.earned[kat.index] - _from) * share()
	pot += won
	var record := game.progress.note_shift(kat.id, turn)
	game.audio.play("karisim", 1.1)
	game.audio.play("basamak", 1.3)
	game.tell(&"shift_done", {"id": kat.id, "turn": turn, "won": won, "pot": pot, "record": record, "card": record and turn in W3Progress.SHIFT_CARDS})
	game.progress.save()


## İkramiyeyi al, baştan başla. Üst üste binen kurallar iner.
func cash() -> void:
	if kat == null:
		return
	game.progress.gain(kat.index, pot)
	game.audio.play("al", 1.2)
	game.tell(&"shift_cash", {"id": kat.id, "turn": turn, "pot": pot})
	_reset()


func _fail() -> void:
	game.audio.play("ofke", 1.4)
	game.jolt(6.0, 0.4)
	game.tell(&"shift_fail", {"id": kat.id, "turn": turn, "pot": pot})
	_reset()


func _reset() -> void:
	pot = 0.0
	turn = 0
	if game.progress.stack.erase(kat.id):
		kat.room.refresh_rules()
	chosen()
	game.progress.save()


## Kattan çıkılıyor.
func leave() -> void:
	if phase == "tur" and pot > 0.0:
		game.progress.gain(kat.index, pot * LEAVE)
	elif phase == "ara":
		game.progress.gain(kat.index, pot)
	kat = null
	phase = ""
	pot = 0.0
	turn = 0


## Belalı tur katın kendi olayıyla başlar. Katların _start_event'i kendi türünü ister (w3_dene_ui.gd _fire ile aynı).
func _trouble(which: String) -> void:
	var all: Variant = W3Kats.fact(kat.id, "EVENTS")
	if all is Dictionary:
		kat.call("_start_event", which)
		return
	for i in (all as Array).size():
		if all[i].id == which:
			if kat.id == "poligon":
				kat.set("event_last", -1)
				kat.call("_start_event", i)
			else:
				kat.call("_start_event", all[i])


static func trouble_name(id: String, which: String) -> String:
	var all: Variant = W3Kats.fact(id, "EVENTS")
	if all is Dictionary:
		return str(all[which].name)
	for item: Dictionary in all:
		if item.id == which:
			return str(item.name)
	return ""
