extends RefCounted
## BENSİZ OYNAYIN dövüşünün misafirleri. Dövüş ("k", w3_kat_kus.gd) her adımda step() çağırır; form ilerledikçe daha sık gelirler (WAITS).
## eubar: köşeden laf atar, sözü bitince kötü etki bırakır; bitmeden vurulursa susar. Yalnız kuş çok darbe yiyince çıkar (counted).
## tukenmez: nereden geleceğini sırıtarak gösterir, parlayıp geçer; değerse kılıcı çalar (k.rob).   araba: alttan geçer, dalgındır; vurulursa kalp düşürür.
## kedi: kuşa yürür; varırsa kulağını ısırır, kuş can kazanır.   kutu: yanında fareyi çevirdikçe kurulur, çaldıkça kuş uyur.
## Slot makinesi 2. formdan sonra kendi döner; üç aynı gelirse JACKPOT. Üçüncü dönüş hep tutar.   call_big: BIG YAHU'nun uçağı ve tankları.

const Soz := preload("res://scripts/w3/kat/w3_kus_soz.gd")
const Kus := preload("res://scripts/w3/kat/w3_kat_kus.gd")

const WAITS: Array[float] = [11.0, 8.5, 6.5]
const GUESTS: Array[Array] = [["kutu", "tukenmez", "kedi", "araba"], ["tukenmez", "kedi", "kutu", "tukenmez", "araba"], ["tukenmez", "kedi", "tukenmez", "kutu", "araba", "tukenmez"]]
## Kuş bu kadar darbe yiyince EUBAR çıkar.
const BAIT_AT: Array[int] = [34, 28, 22]
const BAIT_TIME := 2.6
const DEBUFFS: Dictionary[String, String] = {"ters": "YÖNLERİN TERS", "agir": "MORALİN AĞIR", "kisa": "KILICIN KISALDI"}
const SPIN_WAIT := 19.0
const SPIN_TIME := 2.7
const SPIN_LUCK := 0.3
const NEAR := 46.0
const WIND_MOST := 7.0
const SLEEP_AT := 1.6
## Kutunun yayı toplam bu kadar çalınca kopar: kuş sonsuza kadar uyutulmaz.
const SPRING := 9.0

var k: Kus
## {kind, at, age, ...}
var here: Array[Dictionary] = []
## Yükselen şarkı sözleri: {at, age, text}
var songs: Array[Dictionary] = []
var jack_ready := false
## Dönen makine: {age, reels, win, last}
var slot := {}
var spins := 0
var drowsy := 0.0
var strikes := 0
## Telefon görüşmesi: {age}
var phone := {}
var _wait := 7.0
var _spin_wait := 12.0
var _bag: Array[String] = []
var _song := 0.0


func _init(kat: Kus) -> void:
	k = kat


func clear() -> void:
	here.clear()
	songs.clear()
	slot = {}
	phone = {}
	jack_ready = false
	drowsy = 0.0
	_wait = 5.0


func banner() -> String:
	for guest in here:
		match guest.kind:
			"kutu":
				if guest.wound <= 0.0 or guest.at.distance_to(k.me) < NEAR:
					return "KUTUNUN YANINDA FAREYİ ÇEVİR" if not asleep() else "UYUDU! KOŞ, VUR"
				return "UYUDU! KOŞ, VUR" if asleep() else ""
			"kedi": return "KEDİYİ KUŞA VARDIRMA"
			"tukenmez": return "TÜKENMEZ GELİYOR: KARŞILA YA DA KAÇ" if guest.age < guest.warn else ""
			"eubar": return "EUBAR'I SUSTUR" if not guest.done else ""
	return ""


func asleep() -> bool:
	return drowsy >= SLEEP_AT


func find(kind: String) -> Dictionary:
	for guest in here:
		if guest.kind == kind:
			return guest
	return {}


## Kuşa inen her kılıç darbesi.
func counted() -> void:
	strikes += 1
	if strikes >= BAIT_AT[k.page] and find("eubar").is_empty() and k.mode == "" and k.duel.is_empty():
		strikes = 0
		invite("eubar")


func invite(kind: String) -> void:
	k.seen["misafir:" + kind] = true
	match kind:
		"eubar":
			var left := k.me.x > 320.0
			here.append({"kind": kind, "at": Vector2(26.0 if left else 614.0, clampf(k.me.y, 140.0, 300.0)), "left": left, "age": 0.0, "done": false, "hit": false, "text": Soz.bait()})
			k.play("mo", 1.5)
		"tukenmez":
			var from := Vector2([14.0, 626.0][randi() % 2], randf_range(130, 310)) if randf() < 0.7 else Vector2(randf_range(60, 580), 322)
			here.append({"kind": kind, "at": from, "from": from, "to": from, "age": 0.0, "warn": maxf(0.95, 1.35 - 0.15 * k.page), "met": false, "back": false})
			k.play("sis", 1.8)
			k.play("cakis_uyari", 1.4)
		"araba":
			here.append({"kind": kind, "at": Vector2(-50, 311), "age": 0.0, "hit": false})
			k.play("matkap", 0.6)
		"kedi":
			var spot := Vector2(40.0 if k.at.x > 320.0 else 600.0, randf_range(150, 300))
			here.append({"kind": kind, "at": spot, "age": 0.0, "hit": false, "bite": -1.0})
			k.play("kedi_miyav")
		"kutu":
			var place := (k.me + Vector2.from_angle(randf() * TAU) * 110.0).clamp(Vector2(80, 150), Vector2(560, 290))
			here.append({"kind": kind, "at": place, "age": 0.0, "wound": 0.0, "angle": 0.0, "last": INF, "life": 13.0, "played": 0.0})
			k.play("me", 1.2)


func step(delta: float) -> void:
	if k.lesson > 0 or k.move == k.Move.OPEN:
		return
	_wait -= delta
	if _wait <= 0.0 and k.mode == "" and k.jack <= 0.0 and k.casting != "arama" and k.duel.is_empty() and here.is_empty():
		_wait = WAITS[k.page]
		if _bag.is_empty():
			_bag.assign(GUESTS[k.page])
			_bag.shuffle()
		var next: String = _bag.pop_back()
		if next == "tukenmez" and not k.armed():
			next = "araba"
		invite(next)
	if k.page > 0 and k.jack <= 0.0 and not jack_ready:
		if slot.is_empty():
			_spin_wait -= delta
			if _spin_wait <= 0.0 and k.mode == "":
				_pull_lever(false)
		else:
			spin(delta)
	if not phone.is_empty():
		phone.age += delta
		if phone.age > 2.4:
			phone = {}
	var music := false
	for guest: Dictionary in here:
		guest.age += delta
		match guest.kind:
			"eubar": _bait(guest)
			"tukenmez": _pen(guest, delta)
			"araba": _car(guest, delta)
			"kedi": _cat(guest, delta)
			"kutu": music = _box(guest, delta)
			"ucak": _plane(guest, delta)
			"tank": _tank(guest, delta)
	here = here.filter(func(guest: Dictionary) -> bool: return not guest.get("out", false))
	# Müzik çaldıkça mayışır, susunca çabuk ayılır.
	if music and k.mode == "" and k.move != k.Move.RAGE:
		var was := asleep()
		drowsy = minf(SLEEP_AT + 0.35, drowsy + delta)
		if asleep() and not was:
			k.seen["uyudu"] = true
			k._plan.clear()
			k.rushes.clear()
			k.beams.clear()
			k.casting = ""
			k._enter(k.Move.REST)
			k.speak("uyku")
	else:
		drowsy = maxf(0.0, drowsy - delta)
	for song in songs:
		song.age += delta
		song.at.y -= 26.0 * delta
	songs = songs.filter(func(song: Dictionary) -> bool: return song.age < 2.6)


# ---------------------------------------------------------------- tek tek

func _bait(guest: Dictionary) -> void:
	if guest.hit:
		guest.out = guest.age > 0.7
		return
	if guest.age > BAIT_TIME and not guest.done:
		guest.done = true
		var kind: String = DEBUFFS.keys()[randi() % DEBUFFS.size()]
		k.debuff = {"kind": kind, "left": 5.0 + k.page}
		k.fx.word(k.me - Vector2(0, 28), DEBUFFS[kind], RetroUI.ACCENT_RED, 12)
		k.play("ret", 0.7)
	if guest.age > BAIT_TIME + 0.9:
		guest.out = true


func _pen(guest: Dictionary, delta: float) -> void:
	if guest.back:
		guest.at = (guest.at as Vector2).move_toward(k.at, 620.0 * delta)
		if (guest.at as Vector2).distance_to(k.at) < 24.0:
			guest.out = true
			k._hit(34.0, k.at)
			k._tilt(0.35)
			k.speak("tukenmezyedi", false)
		return
	if guest.age < guest.warn - 0.28:
		guest.to = k.me
		return
	if guest.age < guest.warn:
		return
	var way: Vector2 = ((guest.to as Vector2) - (guest.from as Vector2)).normalized()
	var was: Vector2 = guest.at
	guest.at = was + way * 1900.0 * delta
	if not guest.met and Geometry2D.get_closest_point_to_segment(k.me, was, guest.at).distance_to(k.me) < 20.0:
		guest.met = true
		if k._parried(was):
			guest.back = true
			guest.at = k.me
			k.seen["tukenmez:karsila"] = true
			return
		if k._struck("TÜKENMEZ", was) and k.armed():
			guest.took = true
			k.rob()
			k.seen["calindi"] = true
			k.fx.word(k.me - Vector2(0, 30), "KILICINI ALDI!", RetroUI.ACCENT_RED, 13)
			k.play("zincir_kop")
	guest.out = not Rect2(-60, 60, 760, 320).has_point(guest.at)


func _car(guest: Dictionary, delta: float) -> void:
	guest.at.x += 86.0 * delta
	guest.out = guest.at.x > 700.0


func _cat(guest: Dictionary, delta: float) -> void:
	if guest.hit:
		guest.at.x += (260.0 if guest.at.x > 320.0 else -260.0) * delta
		guest.out = guest.at.x < -40.0 or guest.at.x > 680.0
		return
	if guest.bite >= 0.0:
		guest.bite += delta
		guest.at = k.at + Vector2(-20, -28)
		if guest.bite > 1.4:
			guest.hit = true
			k.hp = minf(k.max_hp * k.page_top(), k.hp + k.max_hp * 0.035)
			k.fx.word(k.at - Vector2(0, 50), "KULAĞI ISIRILDI: CAN KAZANDI", Color("ff9cc4"), 12)
			k.play("kalp", 0.8)
			k.speak("kedi")
		return
	if guest.age > 0.6:
		guest.at = (guest.at as Vector2).move_toward(k.at, (78.0 + 8.0 * k.page) * delta)
	if (guest.at as Vector2).distance_to(k.at) < 24.0:
		guest.bite = 0.0


func _box(guest: Dictionary, delta: float) -> bool:
	var spot: Vector2 = guest.at
	if spot.distance_to(k.me) < NEAR:
		var angle := (k.pad.aim - spot).angle()
		if guest.last != INF:
			var turned := absf(angle_difference(guest.last, angle))
			if turned < 1.2:
				guest.angle += turned
				guest.wound = minf(WIND_MOST, guest.wound + turned / TAU * 1.5)
		guest.last = angle
	else:
		guest.last = INF
	if guest.wound > 0.0:
		guest.wound -= delta
		guest.played += delta
		if guest.played > SPRING:
			guest.out = true
			drowsy = 0.0
			k.fx.word(spot, "YAYI KOPTU", Color("ff9cf0"), 12)
			k.fx.burst(spot, Color("c86ae0"), 14, 160.0)
			k.play("zincir_kop")
			return false
		_song -= delta
		if _song <= 0.0:
			_song = 0.43
			var words := Soz.SONG
			songs.append({"at": spot + Vector2(randf_range(-10, 10), -26), "age": 0.0, "text": words})
			k.play("dovus_ol", 1.0 + 0.12 * (songs.size() % 5), 60, -10.0)
		guest.life = maxf(guest.life, guest.age + 0.5)
	elif guest.age > guest.life:
		guest.out = true
	return guest.wound > 0.0


# ---------------------------------------------------------------- BIG YAHU

func call_big(lv: int) -> void:
	phone = {"age": 0.0}
	k.play("robot", 1.6)
	k.play("duduk", 1.6)
	k._at(1.7, func() -> void: here.append({"kind": "ucak", "at": Vector2(-60, 120), "age": 0.0, "next": 0.0, "lv": lv}))
	for i in 2 + lv:
		k._at(4.0 + i * 0.7, func() -> void:
			var left := i % 2 == 0
			here.append({"kind": "tank", "at": Vector2(-40.0 if left else 680.0, clampf(k.me.y + randf_range(-24, 24), 130.0, 310.0)), "left": left, "age": 0.0, "shots": 0}))


func _plane(guest: Dictionary, delta: float) -> void:
	guest.at.x += 250.0 * delta
	if guest.at.x > guest.next and guest.next < 640.0:
		guest.next += 92.0 - 12.0 * guest.lv
		var target := Vector2(guest.at.x, randf_range(130, 310)) if randf() < 0.55 else k.me + Vector2(randf_range(-30, 30), randf_range(-20, 20))
		k._zone("daire", target.clamp(k.FIELD.position, k.FIELD.end), 34.0, 1.05, 0.2, {"look": "fuze", "after": func(zone: Dictionary) -> void:
			k.fx.burst(zone.at, Color("ff9a2a"), 16, 200.0)
			k.play("patla", 1.0, 50, -4.0)
			k.jolt(4.0, 0.15)})
	guest.out = guest.at.x > 720.0


func _tank(guest: Dictionary, delta: float) -> void:
	var inside := 44.0 if guest.left else 596.0
	if guest.age < 3.4:
		guest.at.x = move_toward(guest.at.x, inside, 150.0 * delta)
	else:
		guest.at.x += (-150.0 if guest.left else 150.0) * delta
		guest.out = guest.at.x < -50.0 or guest.at.x > 690.0
	if guest.shots < 2 and guest.age > 1.4 + guest.shots * 1.0:
		guest.shots += 1
		var way := 1.0 if guest.left else -1.0
		k._shoot("gulle", guest.at + Vector2(way * 26.0, -4), Vector2(way * 235.0, clampf((k.me.y - guest.at.y) * 0.5, -60.0, 60.0)))
		k.play("gulle", 1.4)


# ---------------------------------------------------------------- slot

func _pull_lever(last: bool) -> void:
	spins += 1
	_spin_wait = SPIN_WAIT
	var win := last or spins % 3 == 0 or randf() < SPIN_LUCK
	var face := randi() % 4
	var reels: Array[int] = [face, face, face]
	if not win:
		reels[2] = (face + 1 + randi() % 3) % 4
	slot = {"age": 0.0, "reels": reels, "win": win, "last": last, "told": 0}
	k.play("zincir", 1.2)


func last_spin() -> void:
	_pull_lever(true)


## Makara i durdu mu.
func stopped(i: int) -> bool:
	return slot.age > SPIN_TIME * (0.45 + 0.25 * i)


func spin(delta: float) -> void:
	slot.age += delta
	if slot.told < 3 and stopped(slot.told):
		slot.told += 1
		k.play("kon", 1.0 + 0.15 * slot.told)
		if slot.told == 3:
			if slot.win:
				k.play("sandik", 1.2)
				k.fx.word(k.at - Vector2(0, 60), "JACKPOT!", Color("5affa0"), 18)
			else:
				k.speak("tutmadi", false)
	if slot.age > SPIN_TIME + 0.7:
		var won: bool = slot.win
		var last: bool = slot.last
		slot = {}
		if last:
			k.spun()
		elif won:
			jack_ready = true


# ---------------------------------------------------------------- kılıç değdi

func cut() -> void:
	for guest in here:
		if not k.in_slash(guest.at, 20.0) or not k._once(guest):
			continue
		match guest.kind:
			"eubar":
				if not guest.done and not guest.hit:
					guest.hit = true
					guest.age = 0.0
					k.seen["eubar:sus"] = true
					k.fx.word(guest.at, "ŞLAP", Color.WHITE, 14)
					k.play("tokat", 0.8)
			"kedi":
				if not guest.hit and guest.bite < 0.0:
					guest.hit = true
					k.fx.word(guest.at, "PFFFT!", Color.WHITE, 12)
					k.play("kedi_miyav", 1.5)
			"araba":
				if not guest.hit:
					guest.hit = true
					k.heal(1)
					k.fx.word(guest.at - Vector2(0, 26), "FARK ETMEDİ BİLE", RetroUI.ACCENT_AMBER, 10)


# ---------------------------------------------------------------- robot için

func mark() -> Vector2:
	for guest in here:
		if guest.kind == "eubar" and not guest.done and not guest.hit or guest.kind == "kedi" and not guest.hit and guest.bite < 0.0:
			return guest.at
	return Vector2.INF


func errand() -> Vector2:
	var box := find("kutu")
	if not box.is_empty() and box.wound < 4.0 and not (asleep() and box.wound > 0.6):
		return box.at + Vector2(0, 26)
	var spot := mark()
	return spot if spot != Vector2.INF and spot.distance_to(k.me) < 260.0 else Vector2.INF


func winding() -> Vector2:
	var box := find("kutu")
	return box.at if not box.is_empty() and box.wound < 5.0 and (box.at as Vector2).distance_to(k.me) < NEAR else Vector2.INF


func risk(spot: Vector2) -> float:
	var sum := 0.0
	for guest in here:
		if guest.kind == "tukenmez" and not guest.back and guest.age > guest.warn - 0.6:
			var way: Vector2 = ((guest.to as Vector2) - (guest.from as Vector2)).normalized()
			sum += clampf(1.8 - Geometry2D.get_closest_point_to_segment(spot, guest.from, guest.from + way * 760.0).distance_to(spot) / 30.0, 0.0, 1.5)
		elif guest.kind == "tank" and absf(spot.y - guest.at.y) < 16.0:
			sum += 0.5
	return sum
