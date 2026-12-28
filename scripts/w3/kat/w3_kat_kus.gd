extends W3KatBoss
## 5. Boss, BENSİZ OYNAYIN: kimsenin oyuna çağırmadığı kuş. Müzenin çatısında, serbest alanda kılıçla dövülür.
## Oyuncunun üç hamlesi: sol tık KES (_swing), sağ tık KARŞILA (_guard: her şeyi geri çevirir), Boşluk ATIL. Eşya kesilince sahibine döner.
## Üç form: 0 KIRMIZI KUŞ (alıngan çocuk), 1 MAVİ KURYE (işini ciddiye alan abi), 2 GECE EFENDİSİ (kibirli, sonunda yalnız). Sonraki form öncekilerin saldırılarını da kullanır (_deal).
## Saldırılar zaman çizgisidir: _cast işleri _plan'a dizer, _beat ilerledikçe çalışır; hız pace()'ten gelir (öfke artırır, saygı azaltır, JACKPOT uçurur).
## Üç saldırı tercih sorar: minik (yanına git), ruya (aklındakine dokunma), tilki (vurma, kaç). Yanlış cevap kaçılmaz darbedir ya da onu dövüş boyu hızlandırır.
## Misafirler (EUBAR, TÜKENMEZ, kedi, müzik kutusu, araba, slot) w3_kus_olay.gd'dedir. Görünüş w3_kus_cizim.gd'dedir.

const Cizim := preload("res://scripts/w3/kat/w3_kus_cizim.gd")
const Soz := preload("res://scripts/w3/kat/w3_kus_soz.gd")
const Olay := preload("res://scripts/w3/kat/w3_kus_olay.gd")

const NAME := "BENSİZ_OYNAYIN"
const HOW: Array[String] = ["Kes, karşıla, atıl. Ama her istediğine kılıçla cevap verme."]
const FORMS: Array[String] = ["KIRMIZI KUŞ", "MAVİ KURYE", "GECE EFENDİSİ"]
const SHARES: Array[float] = [0.27, 0.33, 0.40]
const GIFT := "GELİR x1,5  -  ARTIK O DA OYNUYOR"
const LOST_WORDS := "OYUN DIŞI KALDIN"
const SEEN := "boss_kus"
const PEEK := {"sheet": "ks_kus", "frame": 18, "frames": 1, "line": "Aşağıda oyun mu var? Beni çağırmadınız."}

## F2'de saldırıların altında durur; demo() karşılar.
const GUEST_LIST: Dictionary[String, String] = {"jackpot": "JACKPOT", "tukenmez": "TÜKENMEZ", "eubar": "EUBAR", "kedi": "KEDİ", "kutu": "MÜZİK KUTUSU", "araba": "GTA'YI BEKLEYEN", "sonpara": "SON JETON"}

enum Move { OPEN, LESSON, REST, CAST, DAZE, RAGE, SPIN, TURN, LAST, DYING }

const HEALTH := 5200.0
const FIELD := Rect2(10, 104, 620, 226)
const AIR := Rect2(60, 156, 520, 124)
const RADIUS := 32.0
const PACE := 156.0
const DASH := 440.0
const DASH_TIME := 0.17
const DASH_WAIT := 0.8
const SLASH := 11.0
const SLASH_WAIT := 0.27
const REACH := 56.0
const GUARD_TIME := 0.24
const GUARD_WAIT := 0.75
const GUARD_REACH := 44.0
const DAZE_TIME := 3.4
const DAZE_GAIN := 1.6
const ARMOR := 0.35
const JACK_TIME := 17.0
## Kılıç çalınınca bu kadar sonra eski kayda dönülür.
const ROB_TIME := 7.0
const WAIT: Array[float] = [1.15, 0.95, 0.75]

## Uçanlar: kare w3_kus_cizim Y sırasıdır (-1: formun tüyü). cut: 0 kesilmez (karşılanır), 1 kesilince dağılır, 2 kesilince sahibine döner.
const SHOTS: Dictionary[String, Dictionary] = {
	"tuy": {"frame": -1, "r": 6.0, "size": 0.44, "cut": 1}, "video": {"frame": 23, "r": 13.0, "size": 0.62, "cut": 2}, "anten": {"frame": 24, "r": 11.0, "size": 0.6, "cut": 2},
	"saksi": {"frame": 25, "r": 12.0, "size": 0.58, "cut": 2}, "klima": {"frame": 26, "r": 12.0, "size": 0.6, "cut": 2}, "tabela": {"frame": 27, "r": 12.0, "size": 0.6, "cut": 2},
	"mektup": {"frame": 19, "r": 9.0, "size": 0.46, "cut": 2}, "nota": {"frame": 28, "r": 8.0, "size": 0.42, "cut": 1}, "yildiz": {"frame": 29, "r": 8.0, "size": 0.4, "cut": 1},
	"alev": {"frame": -2, "r": 6.0, "size": 1.0, "cut": 0}, "gulle": {"frame": -3, "r": 8.0, "size": 1.0, "cut": 2},
}
const THINGS: Array[String] = ["video", "saksi", "klima", "tabela", "anten"]

const POOLS: Array[Array] = [["kanat", "hidoi", "busenin", "minik", "yagmur", "yumurta"], ["ruya", "tilki", "posta", "girdap", "kafes", "yahu"], ["arama", "pence", "bakis", "tutulma", "mumlar", "koridor"]]
## Dans ederken kullandıkları.
const JACK: Array[String] = ["dans", "simsek", "dans", "yagis"]
const ATTACKS: Dictionary[String, Dictionary] = {
	"kanat": {"name": "KANAT ÇIRPTI", "tint": Color("ff6a5a"), "time": 3.6},
	"hidoi": {"name": "HİDOİ NAAA!", "tint": Color("ff3a4a"), "time": 1.0},
	"busenin": {"name": "BU SENİN", "tint": Color("ffd84a"), "time": 6.2},
	"minik": {"name": "YAKLAŞMAK İSTİYOR", "tint": Color("ff9cc4"), "time": 99.0},
	"yagmur": {"name": "TÜY DÖKTÜ", "tint": Color("ff8a6a"), "time": 4.4},
	"yumurta": {"name": "SÜRPRİZ YUMURTA", "tint": Color("ffe8d0"), "time": 3.6},
	"ruya": {"name": "AKLINDA BİRİ VAR", "tint": Color("c8d8ff"), "time": 99.0},
	"tilki": {"name": "TİLKİLERİ SALDI", "tint": Color("ff8a3a"), "time": 99.0},
	"posta": {"name": "İADELİ TAAHHÜTLÜ", "tint": Color("fff6e4"), "time": 4.2},
	"girdap": {"name": "SERT RÜZGÂR", "tint": Color("a8dcff"), "time": 5.0},
	"kafes": {"name": "TÜYDEN KAFES", "tint": Color("6ab4ff"), "time": 5.0},
	"yahu": {"name": "BIG YAHU", "tint": Color("ffd84a"), "time": 4.6},
	"arama": {"name": "BIG YAHU'YU ARIYOR", "tint": Color("ff8f8a"), "time": 8.4},
	"pence": {"name": "GÖKTEN PENÇE", "tint": Color("c79aff"), "time": 5.0},
	"bakis": {"name": "GÖZÜNÜ DİKTİ", "tint": Color("ff3a3a"), "time": 5.6},
	"tutulma": {"name": "TUTULMA", "tint": Color("ff4a5a"), "time": 6.0},
	"mumlar": {"name": "TACIN MUMLARI", "tint": Color("ff9a2a"), "time": 4.4},
	"koridor": {"name": "TÜYDEN DUVARLAR", "tint": Color("9a7aff"), "time": 5.6},
	"dans": {"name": "DANS EDİYOR: ZIRHI AÇIK", "tint": Color("5affa0"), "time": 3.4},
	"simsek": {"name": "YEŞİL ŞİMŞEK", "tint": Color("5affa0"), "time": 0.6},
	"yagis": {"name": "NOTA YAĞDIRIYOR", "tint": Color("5affa0"), "time": 2.6},
}

var move := Move.OPEN
var clock2 := 0.0
var at := Vector2(470, 170)
var goal := Vector2(470, 170)
var casting := ""
## Tercih soran saldırı sürüyorsa adı: minik, ruya, tilki.
var mode := ""
var me := Vector2(170, 230)
var look := Vector2.RIGHT
var walking := false
## Uçanlar: {kind, at, vel, age, life, late, mine, power, turn, stop, spin, sway, big}
var shots: Array[Dictionary] = []
## Haber veren alanlar: {shape (daire, yildiz, serit), at, to, r, warn, stay, age, who, look, pts, done}
var zones: Array[Dictionary] = []
## Yürüyenler: {kind (yumurta, civciv, tilki), at, age, life, pace, gone}
var foes: Array[Dictionary] = []
## Boss'un hamleleri: {from, to, warn, age, time, aim}
var rushes: Array[Dictionary] = []
var beams: Array[Dictionary] = []
## Kılıç izi: {age, angle, n, hit}
var slash := {}
var combo_n := 0
var guard := 0.0
var guard_flash := 0.0
var stagger := 0.0
var anger := 0
var respect := 0
var wind := Vector2.ZERO
var wind_left := 0.0
var dark := 0.0
var jack := 0.0
var jacks := 0
var dances := 0
## Altın nota karşılayınca JACKPOT zırhı 2 sn kırılır, kılıç hızlanır.
var armor_break := 0.0
var haste_sword := 0.0
## Form 3 Saygı Düellosu (respect >= 2, anger == 0): 3 hızlı karşılama.
var duel := {}
var _duel_pending := false
## Öfke yüzü: {kind (ruya, bensiz), hit}
var rage := {}
var robbed := -1.0
var rob_hearts := 0
var pull := 0.0
## Kötü söz: {kind (ters, agir, kisa), left}
var debuff := {}
var guests: Olay
var lesson := 0
var cocoon := 0
var stage := 0
var gift_count := 0
var glint := 0.0
var flap := 0.0
var label := {}
var seen := {}
var drawn := {}
var patience := 0.0
var _plan: Array[Dictionary] = []
var _beat := 0.0
var _bag: Array[String] = []
var _levels := {}
var _fox_hit := false
var _swing_wait := 0.0
var _guard_wait := 0.0
var _combo_left := 0.0
var _dash_left := 0.0
var _dash_wait := 0.0
var _dash_way := Vector2.RIGHT
var _slide := Vector2.ZERO
var _jack_at := 0
var _saved := false
var _done := false
var _look: Cizim


func boss_id() -> String:
	return "kus"


func full_hp() -> float:
	return HEALTH


func power() -> float:
	return clampf(pow(strength(), 0.35), 0.8, 2.0)


func opened() -> void:
	guests = Olay.new(self)
	if not quiet:
		_look = Cizim.new()
		_look.setup(self)
		add_child(_look)
		move_child(_look, 0)
	_enter(Move.OPEN)
	if SEEN not in game.progress.seen and page == 0:
		_enter(Move.LESSON)
		lesson = 1
	play("boss_ciglik", 1.5, 100, -8.0)
	speak("basla")


func _enter(to: Move) -> void:
	move = to
	clock2 = 0.0


func speak(kind: String, sure := true) -> void:
	if sure or speech.is_empty() and randf() < 0.45:
		say(Soz.pick(kind, page, anger, respect), kind == "kiz")


func banner() -> String:
	match lesson:
		1: return "SOL TIK: ATTIĞINI KES, SAHİBİNE DÖNSÜN"
		2: return "SAĞ TIK: TAM DEĞECEKKEN KARŞILA"
		3: return "[W A S D] + BOŞLUK: İÇİNDEN GEÇ"
	if robbed >= 0.0:
		return "KILICIN YOK! KAÇ: ESKİ KAYIT %d SN" % ceili(ROB_TIME - robbed)
	match move:
		Move.TURN: return "TÜY YUMAĞINI KES: %d" % maxi(0, cocoon) if clock2 > 0.6 else ""
		Move.LAST: return "YANINA GİT" if stage == 1 and clock2 > 1.4 else ""
	match mode:
		"minik": return "YANINA GİT, BEKLETME"
		"ruya": return "KABARCIĞA DOKUNMA"
		"tilki": return "TİLKİLERE VURMA, KAÇ"
	if not duel.is_empty():
		return "SAĞ TIK: ÜÇÜNÜ DE KARŞILA  %d/3" % int(duel.wins)
	return guests.banner()


func can_hurt() -> bool:
	return move in [Move.REST, Move.CAST, Move.DAZE] and mode != "minik"


func calm() -> bool:
	return move in [Move.TURN, Move.LAST, Move.DYING, Move.SPIN]


func dancing() -> bool:
	return jack > 0.0 and casting == "dans"


func armed() -> bool:
	return robbed < 0.0 and pull <= 0.0


func view() -> Transform2D:
	return Transform2D.IDENTITY


## Dövüşün hızı. Vurulan her tilki kalıcı artırır, kazanılan saygı azaltır.
func pace() -> float:
	return 1.0 + 0.08 * page + 0.07 * anger - 0.04 * respect + (0.3 + 0.07 * dances if jack > 0.0 else 0.0)


# ---------------------------------------------------------------- adım

func fight(delta: float) -> void:
	glint = maxf(0.0, glint - delta)
	flap = maxf(0.0, flap - delta)
	# Dansta zırh zaten açık: kırık zırhın süresi dans bitince akar.
	if not dancing():
		armor_break = maxf(0.0, armor_break - delta)
	haste_sword = maxf(0.0, haste_sword - delta)
	if not label.is_empty():
		label.left -= delta
		if label.left <= 0.0:
			label = {}
	clock2 += delta
	_walk(delta)
	_hands(delta)
	_sword(delta)
	_think(delta)
	if calm():
		return
	wind_left -= delta
	if wind_left <= 0.0:
		wind = Vector2.ZERO
	dark = move_toward(dark, 0.0, delta) if casting != "tutulma" else minf(1.0, dark + delta * 2.0)
	if move != Move.RAGE:
		guests.step(delta)
	_move_shots(delta)
	_move_zones(delta)
	_move_foes(delta)
	_move_beams(delta)


func _walk(delta: float) -> void:
	var way := pad.move.limit_length()
	var kind: String = debuff.get("kind", "")
	if not debuff.is_empty():
		debuff.left -= delta
		if debuff.left <= 0.0:
			debuff = {}
	if kind == "ters":
		way = -way
	walking = way.length() > 0.1
	if walking:
		look = way.normalized()
	_dash_wait -= delta
	if (pad.dash or pad.hop) and _dash_wait <= 0.0:
		_dash_wait = DASH_WAIT
		_dash_left = DASH_TIME
		_dash_way = look
		safe = maxf(safe, DASH_TIME + 0.13)
		play("atil")
		fx.dust(me, 0.0, 5)
	if _dash_left > 0.0:
		_slide = _dash_way * DASH
		_dash_left -= delta
	else:
		_slide = way * PACE * swift() * (0.62 if kind == "agir" else 1.0) + wind
	me = (me + _slide * delta).clamp(FIELD.position + Vector2(8, 8), FIELD.end - Vector2(8, 8))


# ---------------------------------------------------------------- kılıç

func _hands(delta: float) -> void:
	_swing_wait -= delta
	_guard_wait -= delta
	guard = maxf(0.0, guard - delta)
	guard_flash = maxf(0.0, guard_flash - delta)
	_combo_left -= delta
	if _combo_left <= 0.0:
		combo_n = 0
	if pull > 0.0:
		pull -= delta
		if pull <= 0.0:
			_drawn_sword()
	elif robbed >= 0.0 and move != Move.RAGE:
		robbed += delta
		if robbed >= ROB_TIME:
			_reload()
	if pad.alt and _guard_wait <= 0.0 and armed():
		guard = GUARD_TIME
		_guard_wait = GUARD_WAIT
		play("kilit", 1.7, 60, -8.0)
	if (pad.tap or pad.fire) and _swing_wait <= 0.0:
		if armed():
			_swing(pad.tap)
		elif pad.tap:
			_note("KILICIN ONDA", RetroUI.ACCENT_RED)
			play("ret", 1.0, 200)


func reach_now() -> float:
	return (REACH + (12.0 if slash.get("n", 0) == 2 else 0.0)) * (0.68 if debuff.get("kind", "") == "kisa" else 1.0)


func _swing(tapped := false) -> void:
	_swing_wait = SLASH_WAIT * (0.68 if haste_sword > 0.0 else 1.0)
	var angle := (pad.aim - me).angle()
	slash = {"age": 0.0, "angle": angle, "n": combo_n, "hit": [], "tap": tapped}
	if combo_n == 2:
		_swing_wait += 0.16
	combo_n = (combo_n + 1) % 3
	_combo_left = 0.7
	look = Vector2.from_angle(angle)
	play("kes_%d" % slash.n, 1.0 + 0.08 * int(slash.n))


## Kılıç yayının içinde mi.
func in_slash(spot: Vector2, r: float) -> bool:
	if slash.is_empty() or slash.age > 0.11:
		return false
	var off := spot - me
	if off.length() > reach_now() + r:
		return false
	return off.length() < r + 10.0 or absf(angle_difference(off.angle(), slash.angle)) < (1.7 if slash.n == 2 else 1.1) + r / maxf(20.0, off.length()) * 0.6


func _once(key: Variant) -> bool:
	if key in slash.hit:
		return false
	(slash.hit as Array).append(key)
	return true


func _sword(delta: float) -> void:
	if slash.is_empty():
		return
	if slash.age < 0.11:
		_slash_hits()
	slash.age += delta
	if slash.age > 0.2:
		slash = {}


func _slash_hits() -> void:
	if move == Move.TURN:
		if clock2 > 0.6 and cocoon > 0 and in_slash(at, 40.0) and _once("boss"):
			cocoon -= 1
			_puff(at, 10)
			jolt(3.0, 0.12)
			play("kesildi", 0.9 + 0.1 * cocoon)
		return
	if move == Move.LAST:
		if stage == 1 and in_slash(at, 14.0) and _once("boss"):
			speak("vurma")
		return
	for shot in shots:
		if shot.mine or shot.late > 0.0 or not in_slash(shot.at, shot.r) or not _once(shot.id):
			continue
		match int(SHOTS[shot.kind].cut):
			1:
				shot.age = 99.0
				_puff(shot.at, 4)
				play("kesildi", 1.5, 60, -8.0)
			2:
				_send_back(shot, 1.0)
				if lesson == 1:
					_learned()
					return
	for foe in foes:
		if foe.kind == "tilki" and foe.age < 0.45 and not slash.get("tap", false):
			continue
		if in_slash(foe.at, 12.0) and _once(foe.id):
			_hit_foe(foe)
	guests.cut()
	if mode == "minik":
		if (clock2 > 0.45 or slash.get("tap", false)) and in_slash(at, 14.0):
			_bensiz()
		return
	if mode == "ruya" and in_slash(bubble(), 20.0) and _once("bubble"):
		_dream_broken()
		return
	if can_hurt() and in_slash(at, RADIUS) and _once("boss"):
		var amount := SLASH * (1.7 if slash.n == 2 else 1.0)
		_hit(amount, at + Vector2(randf_range(-14, 14), randf_range(-26, 0)))
		guests.counted()


## Kesilen ya da karşılanan şey sahibine döner.
func _send_back(shot: Dictionary, gain: float) -> void:
	shot.mine = true
	shot.age = 0.0
	shot.life = 3.0
	shot.stop = -1.0
	shot.turn = 0.0
	shot.sway = 0.0
	shot.power = (13.0 if SHOTS[shot.kind].cut == 2 else 6.0) * gain
	shot.vel = (at - (shot.at as Vector2)).normalized() * 380.0
	play("tokat", 1.2, 40)
	fx.ring(shot.at, RetroUI.SHIELD_BLUE, 22.0, 0.18)


func _note(words: String, tint: Color) -> void:
	label = {"text": words, "tint": tint, "left": 1.2}


## Karşılama penceresi açık mı; açıksa darbe geri çevrilir.
func _parried(from: Vector2) -> bool:
	if guard <= 0.0:
		return false
	guard = maxf(guard, 0.12)
	guard_flash = 0.3
	_guard_wait = minf(_guard_wait, 0.12)
	safe = maxf(safe, 0.3)
	jolt(3.0, 0.1)
	play("cit", 1.5, 40)
	fx.ring(me.lerp(from, 0.3) if from.distance_to(me) < 80.0 else me, Color.WHITE, 34.0, 0.2)
	fx.word(me - Vector2(0, 26), "KARŞILADIN", RetroUI.ACCENT_AMBER, 11)
	drawn["karsila"] = int(drawn.get("karsila", 0)) + 1
	_tilt(0.09)
	return true


## Dengesi bozulur; dolunca sersemler.
func _tilt(amount: float) -> void:
	if move == Move.DAZE or calm() or lesson > 0 or mode != "":
		return
	stagger += amount * (0.6 if jack > 0.0 else 1.0)
	# Düelloyu yarıda kesmesin: denge üçüncü karşılamada bozulur.
	if not duel.is_empty():
		stagger = minf(stagger, 0.95)
	if stagger >= 1.0:
		_daze(DAZE_TIME)


func gain() -> float:
	var much := 1.0
	if move == Move.DAZE or guests.asleep():
		much = DAZE_GAIN
	if jack > 0.0 and not dancing() and armor_break <= 0.0:
		much *= ARMOR
	return much * (0.4 if veiled() else 1.0)


## Formun henüz göstermediği saldırıları.
func fresh_left() -> int:
	var count := 0
	for what: String in POOLS[page]:
		count += int(not seen.has(what))
	return count


## Görmediğin saldırıları varken canı yavaş erir; dördünü görmeden form bitmez (_hit).
func veiled() -> bool:
	return lesson == 0 and heat() > 1.0 - 0.11 * fresh_left()


func _hit(amount: float, spot: Vector2) -> void:
	if not can_hurt():
		return
	amount *= gain() * power()
	glint = 0.08
	var weak := gain() < 0.9
	fx.word(spot, "%d" % maxi(1, roundi(amount)), RetroUI.TEXT_DIM if weak else (RetroUI.ACCENT_AMBER if gain() > 1.1 else Color.WHITE), 10 if weak else 13)
	_puff(spot, 3)
	play("et_%d" % (randi() % 3), 1.2, 50)
	if fresh_left() > 2:
		amount = minf(amount, maxf(0.0, hp - page_floor() - max_hp * SHARES[page] * 0.06))
	hurt(amount)


func _puff(spot: Vector2, count: int) -> void:
	fx.burst(spot, Cizim.MOOD[page], count, 130.0)


# ---------------------------------------------------------------- çalınan kılıç

func rob() -> void:
	robbed = 0.0
	rob_hearts = hearts
	slash = {}
	guard = 0.0


## Biz bir kayıt dosyasıyız: çalındığı andaki kalplerle geri yükleniriz.
func _reload() -> void:
	robbed = -1.0
	pull = 1.1
	safe = maxf(safe, 1.7)
	if hearts < rob_hearts:
		hearts = mini(most_hearts, rob_hearts)
	shots.clear()
	zones.clear()
	play("kopya", 0.8)
	jolt(5.0, 0.3)
	seen["kayit"] = true


func _drawn_sword() -> void:
	fx.ring(me, RetroUI.SHIELD_BLUE, 90.0, 0.35)
	fx.word(me - Vector2(0, 30), "ŞLAK!", RetroUI.TEXT_LIGHT, 14)
	play("firlat", 0.8)
	if can_hurt() and at.distance_to(me) < 100.0:
		_hit(SLASH * 2.0, at)


# ---------------------------------------------------------------- uçanlar

var _serial := 0


func _shoot(kind: String, from: Vector2, vel: Vector2, more := {}) -> Dictionary:
	_serial += 1
	var shot := {"id": _serial, "kind": kind, "at": from, "vel": vel * lerpf(1.0, pace(), 0.45), "age": 0.0, "life": 7.0, "late": 0.0, "mine": false, "power": 0.0, "turn": 0.0, "stop": -1.0, "sway": 0.0, "big": 1.0, "r": float(SHOTS[kind].r)}
	shot.merge(more, true)
	shot.r *= float(shot.big)
	shots.append(shot)
	return shot


func _fan(kind: String, from: Vector2, angle: float, count: int, spread: float, fast: float, more := {}) -> void:
	for i in count:
		_shoot(kind, from, Vector2.from_angle(angle + spread * ((i + 0.5) / count - 0.5)) * fast, more)


func _ring(kind: String, from: Vector2, count: int, fast: float, offset := 0.0, more := {}) -> void:
	for i in count:
		_shoot(kind, from, Vector2.from_angle(offset + TAU * i / count) * fast, more)


func _move_shots(delta: float) -> void:
	for shot in shots:
		if shot.late > 0.0:
			shot.late -= delta
			if shot.has("follow") and shot.late <= 0.0:
				shot.vel = (me - (shot.at as Vector2)).normalized() * (shot.vel as Vector2).length()
				play("firlat", 1.1, 60, -4.0)
			continue
		shot.age += delta
		if shot.mine:
			shot.vel = (at - (shot.at as Vector2)).normalized() * 380.0
		if shot.turn != 0.0:
			shot.vel = (shot.vel as Vector2).rotated(shot.turn * delta)
		if shot.stop > 0.0:
			# Yarı yolda durur, sana döner.
			shot.stop -= delta
			if shot.stop <= 0.0:
				shot.vel = (me - (shot.at as Vector2)).normalized() * 215.0
				play("me", 1.6, 80)
			else:
				shot.vel = (shot.vel as Vector2) * exp(-2.0 * delta)
		shot.at += (shot.vel as Vector2) * delta + (Vector2(cos(shot.age * 3.0 + shot.id) * shot.sway * delta, 0) if shot.sway > 0.0 else Vector2.ZERO)
		if shot.mine:
			if (shot.at as Vector2).distance_to(at) < RADIUS:
				shot.age = 99.0
				if can_hurt() and mode == "ruya" and not shot.get("pre_dream", false) and randf() < 0.3:
					_dream_broken()
					return
				_hit(shot.power, shot.at)
				_tilt(0.07)
			continue
		var far := (shot.at as Vector2).distance_to(me)
		if guard > 0.0 and far < GUARD_REACH + shot.r:
			if lesson != 1:
				_parried(shot.at)
				if shot.get("gold", false):
					armor_break = 2.0
					haste_sword = 3.0
					fx.ring(shot.at, Color("ffe85a"), 64.0, 0.3)
					fx.word(me - Vector2(0, 42), "ALTIN NOTA! ZIRH KIRILDI", RetroUI.ACCENT_AMBER, 12)
					play("kirildi", 1.1)
				if shot.get("duel", false) and not duel.is_empty():
					duel.wins = int(duel.wins) + 1
					fx.word(me - Vector2(0, 42), "SAYGI DÜELLOSU %d/3" % int(duel.wins), RetroUI.ACCENT_GREEN, 12)
					if int(duel.wins) >= 3:
						duel = {}
						_tilt(0.75)
						_hit(26.0, at)
						say("Helal olsun abi, kılıcın sağlammış!", false)
						fx.ring(me, RetroUI.ACCENT_AMBER, 130.0, 0.45)
						play("karisim", 1.2)
				_send_back(shot, 1.7)
				if lesson == 2:
					_learned()
		elif lesson == 3 and _dash_left > 0.0 and far < 62.0:
			_learned()
			return
		elif far < shot.r + 5.0:
			if _struck(ATTACKS[casting].name if casting != "" else "KUŞ", shot.at):
				shot.age = 99.0
	shots = shots.filter(func(shot: Dictionary) -> bool: return shot.age < shot.life and (shot.late > 0.0 or shot.mine or Rect2(-40, 40, 720, 330).has_point(shot.at)))


# ---------------------------------------------------------------- alanlar

func _zone(shape: String, spot: Vector2, r: float, warn: float, stay: float, more := {}) -> Dictionary:
	var zone := {"shape": shape, "at": spot, "to": spot, "r": r, "warn": warn, "stay": stay, "age": 0.0, "who": ATTACKS[casting].name if casting != "" else "KUŞ", "look": "", "pts": PackedVector2Array(), "done": false, "after": Callable()}
	zone.merge(more, true)
	if shape == "yildiz":
		zone.pts = star(spot, r, randf() * TAU)
	zones.append(zone)
	return zone


static func star(spot: Vector2, r: float, turn: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		pts.append(spot + Vector2.from_angle(turn + TAU * i / 10.0) * (r if i % 2 == 0 else r * 0.45))
	return pts


func zone_has(zone: Dictionary, spot: Vector2, more := 0.0) -> bool:
	match zone.shape:
		"yildiz":
			return Geometry2D.is_point_in_polygon(spot, zone.pts) or more > 0.0 and spot.distance_to(zone.at) < zone.r * 0.6 + more
		"serit":
			return Geometry2D.get_closest_point_to_segment(spot, zone.at, zone.to).distance_to(spot) < zone.r + more
	return spot.distance_to(zone.at) < zone.r + more


func _move_zones(delta: float) -> void:
	# after yeni alan açabilir: kopya üstünde yürünür.
	for zone: Dictionary in zones.duplicate():
		zone.age += delta
		if zone.has("chase") and zone.age < zone.warn - 0.3:
			zone.at = (zone.at as Vector2).move_toward(me, 190.0 * delta)
		if zone.age < zone.warn:
			continue
		if not zone.done:
			zone.done = true
			if (zone.after as Callable).is_valid():
				(zone.after as Callable).call(zone)
		if zone.age < zone.warn + zone.stay and zone_has(zone, me, 3.0):
			if not (zone.shape == "serit" and _parried(zone.at)):
				_struck(zone.who, zone.at)
	zones = zones.filter(func(zone: Dictionary) -> bool: return zone.age < zone.warn + zone.stay + 0.15)


func _move_beams(delta: float) -> void:
	for beam in beams:
		beam.age += delta
		if beam.age < beam.warn:
			continue
		beam.angle += beam.turn * delta * pace()
		if Geometry2D.get_closest_point_to_segment(me, at + Vector2(0, -20), at + Vector2(0, -20) + Vector2.from_angle(beam.angle) * 720.0).distance_to(me) < 9.0:
			_struck(ATTACKS.bakis.name, at)
	beams = beams.filter(func(beam: Dictionary) -> bool: return beam.age < beam.life)


# ---------------------------------------------------------------- yürüyenler

func _foe(kind: String, spot: Vector2, life: float, fast: float) -> void:
	_serial += 1
	foes.append({"id": _serial, "kind": kind, "at": spot.clamp(FIELD.position, FIELD.end), "age": 0.0, "life": life, "pace": fast, "gone": false, "way": Vector2.ZERO})


func _hit_foe(foe: Dictionary) -> void:
	if foe.gone:
		return
	foe.gone = true
	fx.burst(foe.at, RetroUI.TEXT_LIGHT, 8, 120.0)
	play("nakavt", 1.6, 60, -4.0)
	if foe.kind == "tilki":
		_fox_hit = true
		anger += 1
		drawn["tilki"] = int(drawn.get("tilki", 0)) + 1
		fx.word(foe.at, "ÖFKESİ ARTTI", RetroUI.ACCENT_RED, 11)
		speak("tilkivur")
		play("ofke", 1.5, 200, -6.0)


func _move_foes(delta: float) -> void:
	for foe: Dictionary in foes.duplicate():
		foe.age += delta
		if foe.kind == "yumurta":
			if foe.age > 1.7:
				foe.gone = true
				_foe("civciv", foe.at, 6.5, 74.0 + 8.0 * page)
				play("uyandi", 1.8, 60, -8.0)
			continue
		if foe.age < 0.35:
			continue
		# Sürü iç içe girmesin.
		var way := (me - (foe.at as Vector2)).normalized()
		for other in foes:
			var off: Vector2 = foe.at - other.at
			if other.id != foe.id and off.length() < 24.0:
				way += off.normalized() * 0.7
		foe.way = (foe.way as Vector2).lerp(way.limit_length(), 1.0 - exp(-5.0 * delta))
		foe.at = (foe.at + (foe.way as Vector2) * foe.pace * delta).clamp(FIELD.position, FIELD.end)
		if (foe.at as Vector2).distance_to(me) < 13.0:
			if _parried(foe.at):
				foe.at += (foe.at - me).normalized() * 60.0
			else:
				_struck("TİLKİ" if foe.kind == "tilki" else "CİVCİV", foe.at)
	foes = foes.filter(func(foe: Dictionary) -> bool: return not foe.gone and foe.age < foe.life)


func _struck(who: String, from: Vector2) -> bool:
	if lesson > 0 or pull > 0.0 or not bite(who):
		return false
	fx.burst(me, RetroUI.ACCENT_RED, 14, 170.0)
	me = (me + (me - from).normalized() * 14.0).clamp(FIELD.position + Vector2(8, 8), FIELD.end - Vector2(8, 8))
	speak("vurdu", false)
	return true


# ---------------------------------------------------------------- Boss

func _think(delta: float) -> void:
	match move:
		Move.OPEN:
			if clock2 > 1.7:
				_enter(Move.REST)
		Move.LESSON:
			_teach()
		Move.REST:
			_float(delta)
			if jack > 0.0:
				jack -= delta
			if clock2 > WAIT[page] / pace() and not guests.asleep():
				if _duel_pending and respect >= 2 and anger == 0 and armed() and guests.here.is_empty():
					_start_duel()
				else:
					_begin()
		Move.CAST:
			_run_plan(delta)
		Move.DAZE:
			if clock2 > patience:
				stagger = 0.0
				_enter(Move.REST)
		Move.RAGE:
			_raging()
		Move.SPIN:
			_shoot_nothing()
			guests.spin(delta)
		Move.TURN:
			if clock2 > 0.6 and cocoon > 0 and int(clock2 / 1.3) != int((clock2 - delta) / 1.3):
				_puff(at, 6)
			if clock2 > 11.0:
				cocoon = 0
			if cocoon <= 0:
				_next_form()
		Move.LAST:
			_last(delta)
		Move.DYING:
			at = at.lerp(me + Vector2(18, -8), 1.0 - exp(-4.0 * delta))
			if clock2 > 3.2 and not _done:
				_done = true
				won()


func _shoot_nothing() -> void:
	shots.clear()
	zones.clear()


func _teach() -> void:
	if clock2 < 1.2 or not shots.is_empty():
		return
	at = at.lerp(Vector2(470, 190), 0.02)
	flap = 0.3
	if lesson == 1:
		_shoot("video", at, (me - at).normalized() * 105.0, {"big": 1.3})
	elif lesson == 2:
		_shoot("alev", at, (me - at).normalized() * 130.0)
	else:
		_fan("tuy", at, (me - at).angle(), 5, 0.5, 150.0)


func _learned() -> void:
	lesson += 1
	clock2 = 0.4
	shots = shots.filter(func(shot: Dictionary) -> bool: return shot.mine)
	play("al", 1.3)
	if lesson > 3:
		lesson = 0
		if SEEN not in game.progress.seen:
			game.progress.seen.append(SEEN)
		_note("HAZIRSIN", RetroUI.ACCENT_GREEN)
		_enter(Move.REST)


func _float(delta: float) -> void:
	if guests.asleep():
		return
	if at.distance_to(goal) < 14.0 or me.distance_to(goal) < 60.0:
		goal = (me + Vector2.from_angle(randf() * TAU) * randf_range(90.0, 170.0)).clamp(AIR.position, AIR.end)
	at = at.move_toward(goal, (96.0 + 14.0 * page) * pace() * delta)


## Sıradaki saldırı: formun kendi torbası + önceki formlardan ikisi; bir saldırı bütün torba dönmeden tekrarlanmaz.
func _deal() -> void:
	_bag.assign(POOLS[page])
	var old: Array[String] = []
	for i in page:
		old.append_array(POOLS[i])
	old.shuffle()
	old.sort_custom(func(a: String, b: String) -> bool: return int(_levels.get(a, 0)) < int(_levels.get(b, 0)))
	_bag.append_array(old.slice(0, 1 + page))
	_bag.shuffle()
	# Görülmemişler önce gelir (sondan çekilir).
	_bag.sort_custom(func(a: String, b: String) -> bool: return int(seen.has(a)) > int(seen.has(b)))


func _begin() -> void:
	if guests.jack_ready:
		guests.jack_ready = false
		_start_jack()
	var what := ""
	if jack > 0.0:
		what = JACK[_jack_at % JACK.size()]
		_jack_at += 1
	else:
		if jacks > 0 and _jack_at > 0:
			_jack_at = 0
			_note("ŞANSI BİTTİ", RetroUI.ACCENT_GREEN)
			_daze(3.0)
			return
		if _bag.is_empty():
			_deal()
		what = _bag.pop_back()
	_cast(what)


func _start_jack() -> void:
	jack = JACK_TIME
	jacks += 1
	dances = 0
	_jack_at = 0
	seen["jackpot"] = true
	speak("jackpot")
	play("sandik", 0.8)
	jolt(6.0, 0.4)
	fx.ring(at, Color("5affa0"), 200.0, 0.6)


func _at(when: float, deed: Callable) -> void:
	_plan.append({"t": when, "deed": deed})


func _run_plan(delta: float) -> void:
	_beat += delta * pace()
	if jack > 0.0:
		jack = maxf(0.01, jack - delta)
	for item: Dictionary in _plan.duplicate():
		if item.t <= _beat:
			_plan.erase(item)
			(item.deed as Callable).call()
			if move != Move.CAST:
				return
	if mode != "":
		_special(delta)
		return
	if _rush(delta):
		return
	if casting not in ["dans", "tutulma", "bakis", "mumlar"]:
		_float(delta * 0.7)
	elif casting != "mumlar":
		at = at.lerp(Vector2(320, 176), 1.0 - exp(-4.0 * delta))
	if _plan.is_empty() and (_beat > ATTACKS[casting].time if casting != "" else not _duel_flying()):
		duel = {}
		if jack > 0.0 and jack <= 0.02:
			jack = 0.0
		casting = ""
		_enter(Move.REST)


func _cast(what: String) -> void:
	casting = what
	_plan.clear()
	rushes.clear()
	_beat = 0.0
	mode = ""
	seen[what] = true
	_enter(Move.CAST)
	var lv := mini(2, int(_levels.get(what, 0)))
	_levels[what] = int(_levels.get(what, 0)) + 1
	if what in ["hidoi", "busenin", "minik", "ruya", "tilki", "arama", "yahu", "bakis", "tutulma"]:
		say(Soz.pick(what, page, anger, respect))
	elif jack <= 0.0:
		speak("saldiri", false)
	play("boss_atil", 1.3 - 0.2 * page, 100)
	match what:
		"kanat":
			for i in 3 + lv:
				_at(0.35 + i * 0.72, func() -> void:
					flap = 0.4
					wind = (me - at).normalized() * 70.0
					wind_left = 0.3
					play("ileri", 1.4, 60, -6.0)
					_fan("tuy", at, (me - at).angle() + (0.12 if i % 2 == 0 else -0.12), 7 + lv * 2 + page, 1.7, 138.0 + 12.0 * page))
		"hidoi":
			for i in 4 + lv * 2:
				rushes.append({"warn": maxf(0.34, 0.62 - i * 0.05), "time": 0.17, "age": -0.75 if i == 0 else 0.0, "drop": lv > 0, "from": Vector2.ZERO, "to": Vector2.ZERO, "set": false})
		"busenin":
			gift_count = 0
			for i in 20:
				_at(0.5 + i * 0.27, _gift.bind(i))
		"minik", "ruya", "tilki":
			_start_special(what, lv)
		"yagmur":
			for i in 20 + lv * 9:
				_at(0.2 + i * 3.6 / (20 + lv * 9), func() -> void: _shoot("tuy", Vector2(randf_range(20, 620), 92), Vector2(0, randf_range(88, 122)), {"sway": 60.0}))
			for i in 2 + lv:
				_at(1.2 + i * 1.1, func() -> void:
					flap = 0.4
					_ring("tuy", at, 10 + lv * 2, 105.0, randf()))
		"yumurta":
			for i in 3 + lv:
				_at(0.3 + i * 0.55, func() -> void:
					var spot := (me + Vector2(randf_range(-80, 80), randf_range(-50, 50))).clamp(FIELD.position + Vector2(16, 16), FIELD.end - Vector2(16, 16))
					_zone("daire", spot, 22.0, 0.95, 0.12, {"look": "yumurta", "from": at, "after": func(zone: Dictionary) -> void: _foe("yumurta", zone.at, 3.0, 0.0)}))
		"posta":
			for i in 3 + lv:
				_at(0.3 + i * 0.95, func() -> void:
					flap = 0.3
					_fan("mektup", at, (me - at).angle(), 5 + lv, 2.4, 190.0, {"stop": 0.75}))
		"girdap":
			var way := 1.0 if me.x < 320.0 else -1.0
			_at(0.2, func() -> void:
				wind = Vector2(way * (62.0 + 10.0 * lv), 0)
				wind_left = 4.6)
			for i in 26 + lv * 9:
				_at(0.4 + i * 4.0 / (26 + lv * 9), func() -> void: _shoot("tuy", Vector2(320.0 - way * 330.0, randf_range(108, 326)), Vector2(way * randf_range(130, 200), randf_range(-14, 14))))
		"kafes":
			for i in 3 + lv:
				_at(0.3 + i * 1.35, _cage.bind(lv))
		"yahu":
			for i in 5 + lv * 2:
				_at(0.3 + i * 0.5, func() -> void:
					var spot := me if i % 2 == 0 else (me + Vector2.from_angle(randf() * TAU) * randf_range(70, 150)).clamp(FIELD.position, FIELD.end)
					_zone("yildiz", spot, 74.0 + 8.0 * lv, 0.95, 0.22, {"after": func(zone: Dictionary) -> void:
						play("patla", 1.3, 60, -5.0)
						jolt(2.5, 0.12)
						if i % 2 == 1:
							_ring("yildiz", zone.at, 5, 100.0, randf())}))
		"arama":
			guests.call_big(lv)
		"pence":
			for i in 4 + lv:
				_at(0.3 + i * 0.95, func() -> void:
					_zone("daire", me, 40.0, 0.95, 0.2, {"look": "pence", "chase": true, "after": func(zone: Dictionary) -> void:
						play("buyuk", 1.4, 60, -6.0)
						jolt(4.0, 0.15)
						_ring("tuy", zone.at, 7 + lv, 118.0, randf())}))
		"bakis":
			var start := (me - at).angle()
			var turn := 0.62 + 0.1 * lv
			for i in 1 + mini(1, lv):
				_beam(start + 1.1 + PI * i, -turn)
			_at(2.9, func() -> void:
				beams.clear()
				var again := (me - at).angle()
				for i in 1 + lv:
					_beam(again - 1.1 + TAU * i / (1 + lv), turn))
		"tutulma":
			for i in 7 + lv * 3:
				_at(0.7 + i * 4.8 / (7 + lv * 3), func() -> void:
					var from := Vector2([12.0, 628.0][i % 2], randf_range(120, 320)) if i % 3 < 2 else Vector2(randf_range(40, 600), 100)
					_zone("serit", from, 13.0, 0.85, 0.14, {"look": "goz", "to": from + (me - from).normalized() * 720.0, "after": func(_zone_now: Dictionary) -> void: play("boss_atil", 1.6, 60, -4.0)}))
		"mumlar":
			for i in 34 + lv * 6:
				_at(0.4 + i * 3.6 / (34 + lv * 6), func() -> void:
					for arm in 2 + int(lv > 0):
						_shoot("alev", at + Vector2(4, -36), Vector2.from_angle(i * 0.37 + TAU * arm / (2 + int(lv > 0))) * 98.0))
		"koridor":
			for i in 4 + lv:
				_at(0.3 + i * 1.15, _wall.bind(i % 2 == 0, 78.0 - 6.0 * lv))
		"dans":
			dances += 1
			for i in 8:
				_at(0.25 + i * 0.4, func() -> void:
					flap = 0.2
					dances += int(i == 4)
					play("dovus_ol", 1.0 + 0.1 * (i % 4), 60, -8.0)
					_ring("nota", at, 9, 104.0, i * 0.24, {"turn": 0.25 if i % 2 == 0 else -0.25})
					if i == 2 or i == 5:
						_shoot("nota", at, (me - at).normalized() * 130.0, {"gold": true, "big": 1.25}))
		"simsek":
			for i in 6:
				rushes.append({"warn": 0.3, "time": 0.12, "age": 0.0, "drop": false, "from": Vector2.ZERO, "to": Vector2.ZERO, "set": false})
		"yagis":
			for i in 22:
				_at(0.1 + i * 0.11, func() -> void: _shoot("nota", Vector2(randf_range(20, 620), 92), Vector2(randf_range(-20, 20), randf_range(120, 165))))
			for i in 3:
				_at(0.3 + i * 0.7, func() -> void: _zone("yildiz", me, 70.0, 0.8, 0.2))


func _gift(i: int) -> void:
	gift_count = i + 1
	var last := i == 19
	var from := Vector2(randf_range(30, 610), 98) if i % 3 > 0 else Vector2([16.0, 624.0][i % 2], randf_range(120, 300))
	_shoot("klima" if last else THINGS[randi() % THINGS.size()], from, Vector2(178.0 + 6.0 * page + (40.0 if last else 0.0), 0), {"late": 0.55 if not last else 0.9, "follow": true, "big": 2.0 if last else 1.0})
	fx.word(from + Vector2(0, -8 if from.y > 110.0 else 26), "BU DA SENİN!" if last else ("BU SENİN" if i % 4 < 3 else "BU DA SENİN"), RetroUI.ACCENT_AMBER, 15 if last else 10)
	play("top", 1.0 + 0.03 * i, 40, -4.0)


func _beam(angle: float, turn: float) -> void:
	beams.append({"angle": angle, "turn": turn, "age": 0.0, "warn": 0.8, "life": 2.6})
	play("cakis_uyari", 0.8)


func _cage(lv: int) -> void:
	var count := 22
	var gap := randf() * TAU
	var middle := me
	for i in count:
		var angle := TAU * i / count
		if absf(angle_difference(angle, gap)) < 0.44:
			continue
		_shoot("tuy", middle + Vector2.from_angle(angle) * 138.0, -Vector2.from_angle(angle) * (62.0 + 6.0 * lv), {"life": 2.25, "late": 0.25, "turn": 0.0})
	play("kilit", 1.2)


func _wall(left: bool, gap: float) -> void:
	var middle := clampf(me.y + randf_range(-70, 70), FIELD.position.y + gap * 0.5 + 6.0, FIELD.end.y - gap * 0.5 - 6.0)
	var y := FIELD.position.y + 2.0
	while y < FIELD.end.y:
		if absf(y - middle) > gap * 0.5:
			_shoot("tuy", Vector2(-6.0 if left else 646.0, y), Vector2(132.0 if left else -132.0, 0), {"late": 0.3})
		y += 15.0
	play("ileri", 0.9, 60, -4.0)


## Boss'un sıradaki atılışı. Sürüyorsa true.
func _rush(delta: float) -> bool:
	if rushes.is_empty():
		return false
	var rush: Dictionary = rushes[0]
	rush.age += delta * pace()
	if rush.age < 0.0:
		return true
	if not rush.set:
		rush.set = true
		rush.from = at
		var far := maxf(150.0, at.distance_to(me) + 90.0)
		rush.to = (at + (me - at).normalized() * far).clamp(Vector2(24, 110), Vector2(616, 318))
	if rush.age < rush.warn:
		return true
	if not rush.has("gone"):
		rush.gone = true
		play("boss_atil", 1.5, 40)
	var share := clampf((rush.age - rush.warn) / rush.time, 0.0, 1.0)
	at = (rush.from as Vector2).lerp(rush.to, share)
	if Geometry2D.get_closest_point_to_segment(me, rush.from, at).distance_to(me) < 21.0 and not rush.has("met"):
		rush.met = true
		if _parried(at):
			_tilt(0.22)
			_hit(16.0, at)
			if move != Move.CAST:
				return true
		else:
			_struck(ATTACKS[casting].name if casting != "" else "KUŞ", rush.from)
	if share >= 1.0:
		if rush.drop:
			var side := ((rush.to as Vector2) - (rush.from as Vector2)).orthogonal().normalized()
			for i in 4:
				for way: float in [-1.0, 1.0]:
					_shoot("tuy", (rush.from as Vector2).lerp(rush.to, (i + 0.5) / 4.0), side * way * 82.0, {"late": 0.12})
		rushes.pop_front()
	return true


# ---------------------------------------------------------------- tercih soranlar

func _start_special(what: String, lv: int) -> void:
	mode = what
	patience = 0.0
	if not slash.is_empty():
		slash.tap = false
	match what:
		"minik":
			shots.clear()
			foes.clear()
			_puff(at, 16)
		"ruya":
			for shot in shots:
				shot.pre_dream = true
		"tilki":
			_fox_hit = false
			for i in 3 + lv + int(page == 2):
				_foe("tilki", at + Vector2.from_angle(TAU * i / 5.0) * 40.0, 7.5, 108.0 + 7.0 * lv)


## Aklındakinin yüzdüğü kabarcık.
func bubble() -> Vector2:
	return at + Vector2(34, -62)


func _special(delta: float) -> void:
	match mode:
		"minik":
			var far := at.distance_to(me)
			if far > 24.0 and clock2 > 0.7:
				at = at.move_toward(me, 58.0 * delta)
			at = at.clamp(FIELD.position, FIELD.end)
			if far < 34.0:
				patience += delta
				if patience > 0.9:
					mode = ""
					casting = ""
					heal(1)
					respect += 1
					seen["oynadi"] = true
					drawn["oynadi"] = int(drawn.get("oynadi", 0)) + 1
					fx.word(at - Vector2(0, 24), "OYNADINIZ", Color("ff9cc4"), 13)
					speak("sevindi")
					play("kalp", 1.3)
					_daze(2.4)
			elif clock2 > 7.0:
				_bensiz()
		"ruya":
			at = at.lerp(Vector2(clampf(at.x, 90, 520), 200), 1.0 - exp(-2.0 * delta))
			# Kabarcıktaki kılıççı arada dışarı savurur.
			var every := maxf(0.62, 1.05 - 0.12 * int(_levels.get("ruya", 0)))
			if clock2 > 0.9 and int(clock2 / every) != int((clock2 - delta) / every):
				var way := Vector2.from_angle(randf() * PI)
				_zone("serit", me - way * 420.0, 10.0, 0.75, 0.12, {"to": me + way * 420.0, "look": "kesik"})
			if clock2 > 6.6:
				mode = ""
				casting = ""
				speak("ruyabitti")
				seen["ruyasi"] = true
				_daze(2.8)
		"tilki":
			_float(delta)
			if int(clock2 / 1.6) != int((clock2 - delta) / 1.6):
				_fan("tuy", at, (me - at).angle(), 3 + page, 0.8, 120.0)
			if clock2 > 7.4 or foes.is_empty() and clock2 > 1.0:
				mode = ""
				casting = ""
				foes.clear()
				if not _fox_hit:
					respect += 1
					seen["saygi"] = true
					speak("saygi")
					_note("SAYGISINI KAZANDIN: YAVAŞLADI", RetroUI.ACCENT_GREEN)
					play("me", 0.9)
				_enter(Move.REST)


func _bensiz() -> void:
	_rage("bensiz")
	say(Soz.pick("bensiz", page, anger, respect), false)


func _dream_broken() -> void:
	anger += 1
	_rage("ruya")
	speak("kiz")


## Kaçılmaz darbe: ekranı kaplar, atılmak da karşılamak da işlemez.
func _rage(kind: String) -> void:
	mode = ""
	duel = {}
	casting = ""
	_plan.clear()
	_shoot_nothing()
	foes.clear()
	rage = {"kind": kind, "hit": false}
	seen["kacilmaz:" + kind] = true
	drawn[kind + "_ceza"] = int(drawn.get(kind + "_ceza", 0)) + 1
	_enter(Move.RAGE)
	play("ofke", 0.7)
	jolt(5.0, 1.0)


func _raging() -> void:
	if clock2 > 1.7 and not rage.hit:
		rage.hit = true
		safe = 0.0
		if pull > 0.0:
			pull = 0.0
			_drawn_sword()
		jolt(12.0, 0.5)
		play("patla", 0.7)
		_struck("KAÇILMAZ", at)
	if clock2 > 2.4:
		rage = {}
		at = at.clamp(AIR.position, AIR.end)
		_enter(Move.REST)


func _daze(seconds: float) -> void:
	casting = ""
	duel = {}
	mode = ""
	_plan.clear()
	rushes.clear()
	beams.clear()
	wind_left = 0.0
	stagger = 0.0
	patience = seconds
	_enter(Move.DAZE)
	jolt(4.0, 0.2)
	play("cit", 0.6)
	speak("sersem", false)


func _clear() -> void:
	_shoot_nothing()
	foes.clear()
	beams.clear()
	rushes.clear()
	_plan.clear()
	rage = {}
	debuff = {}
	mode = ""
	casting = ""
	wind = Vector2.ZERO
	dark = 0.0
	jack = 0.0
	_jack_at = 0
	armor_break = 0.0
	haste_sword = 0.0
	duel = {}
	stagger = 0.0
	guests.clear()


# ---------------------------------------------------------------- form ve son

func form_done() -> void:
	if move == Move.TURN:
		return
	_clear()
	cocoon = 5 + page * 2
	at = at.clamp(Vector2(140, 170), Vector2(500, 250))
	heal(2)
	_enter(Move.TURN)
	speak("form")
	play("ofke", 1.1)
	jolt(6.0, 0.4)


func _next_form() -> void:
	page += 1
	hp = max_hp * page_top()
	game.set_deep_page(id, page)
	_bag.clear()
	if page == 2 and respect >= 2 and anger == 0:
		_duel_pending = true
	_enter(Move.OPEN)
	speak("basla")
	fx.ring(at, Cizim.MOOD[page], 220.0, 0.7)
	_puff(at, 40)
	play("boss_ciglik", 1.2 - 0.3 * page, 100, -3.0)
	jolt(8.0, 0.5)
	game._music()


func dead() -> void:
	if move in [Move.LAST, Move.DYING, Move.SPIN]:
		return
	_clear()
	# Hiç tutturamadıysa son paraları atar.
	if jacks == 0 and not _saved:
		_saved = true
		hp = max_hp * 0.09
		_enter(Move.SPIN)
		guests.last_spin()
		speak("sonpara")
		return
	stage = 0
	robbed = -1.0
	_enter(Move.LAST)
	speak("son")
	play("cokus", 0.8)
	jolt(6.0, 0.5)


## Kader döndü: JACKPOT hemen başlar.
func spun() -> void:
	_enter(Move.REST)
	guests.jack_ready = true


## Son sahne: 0 tüylerini döker, 1 minik kalır ve bekler, 2 birlikte oynarsınız.
func _last(delta: float) -> void:
	match stage:
		0:
			at = at.lerp(Vector2(320, 215), 1.0 - exp(-3.0 * delta))
			if int(clock2 * 8.0) != int((clock2 - delta) * 8.0):
				_puff(at + Vector2(randf_range(-20, 20), randf_range(-20, 20)), 5)
			if clock2 > 2.0:
				stage = 1
				clock2 = 0.0
				speak("kal")
		1:
			if clock2 > 16.0:
				at = at.move_toward(me, 60.0 * delta)
			if clock2 > 1.4 and at.distance_to(me) < 34.0:
				stage = 2
				clock2 = 0.0
				speak("oyna")
				play("kalp", 1.2)
		2:
			var turn := clock2 * 5.0
			at = me + Vector2(cos(turn) * 34.0, sin(turn) * 16.0 - 6.0)
			if int(clock2 / 0.35) != int((clock2 - delta) / 0.35):
				play("zipla", 1.0 + 0.1 * (int(clock2 / 0.35) % 5))
				fx.word(at - Vector2(0, 16), ["DO", "RE", "Mİ", "FA"][int(clock2 / 0.35) % 4], Color("ff9cc4"), 10)
			if clock2 > 4.2:
				_enter(Move.DYING)
				speak("gece")
				play("don_biter", 0.8)


func finish_page() -> void:
	lesson = 0
	_shoot_nothing()
	mode = ""
	casting = ""
	_plan.clear()
	if not can_hurt():
		_enter(Move.REST)
	hurt(max_hp)


func _start_duel() -> void:
	_duel_pending = false
	seen["duello"] = true
	casting = ""
	_plan.clear()
	rushes.clear()
	_shoot_nothing()
	foes.clear()
	_beat = 0.0
	duel = {"wins": 0}
	_enter(Move.CAST)
	say("Saygımı kazandın. Üç hamle. Karşıla!", false)
	play("cakis_uyari", 1.2)
	for i in 3:
		_at(1.3 + i * 0.85, func() -> void:
			flap = 0.25
			play("boss_atil", 1.3 + 0.12 * i, 60)
			_shoot("alev", at, (me - at).normalized() * 210.0, {"duel": true, "late": 0.35, "follow": true, "big": 1.35}))


## Düellonun karşılanmamış, hâlâ gelen atışı var mı.
func _duel_flying() -> bool:
	return shots.any(func(shot: Dictionary) -> bool: return shot.get("duel", false) and not shot.mine)


## F2: bir saldırıyı, misafiri ya da sahneyi hemen getirir.
func demo(what: String) -> void:
	lesson = 0
	_clear()
	_enter(Move.REST)
	if page == 0 and (what == "jackpot" or what in JACK):
		page = 1
		hp = max_hp * page_top()
	if ATTACKS.has(what):
		if what in JACK:
			_start_jack()
			_jack_at = JACK.find(what)
			_begin()
		else:
			_cast(what)
	elif what == "duello":
		page = 2
		hp = max_hp * page_top()
		respect = maxi(respect, 2)
		anger = 0
		_start_duel()
		game._music()
	elif what == "jackpot":
		guests.jack_ready = true
	elif what == "son":
		page = 2
		jacks = maxi(jacks, 1)
		hurt(max_hp)
	elif what == "sonpara":
		page = 2
		jacks = 0
		_saved = false
		hurt(max_hp)
	elif what == "ceza":
		_dream_broken()
	elif what == "bensiz":
		_bensiz()
	elif what == "cal":
		guests.invite("tukenmez")
		rob()
	else:
		guests.invite(what)


# ---------------------------------------------------------------- robot

var _blink := 0.0
var _rest := 0.3
var _wound := 0.0


func bot(delta: float) -> void:
	_blink -= delta
	_rest -= delta
	_wound += delta
	var want := _want()
	if _blink <= 0.0:
		_blink = randf_range(0.12, 0.26)
		pad.move = _steer(want)
		if debuff.get("kind", "") == "ters" and randf() < 0.7:
			pad.move = -pad.move
		pad.dash = _risk(me) > 1.0 and _dash_wait <= 0.0 and randf() < 0.45
	if lesson == 3 and shots.any(func(shot: Dictionary) -> bool: return (shot.at as Vector2).distance_to(me) < 40.0):
		pad.dash = true
	pad.aim = at
	if guests.winding() != Vector2.INF:
		pad.aim = guests.winding() + Vector2.from_angle(_wound * 9.0) * 40.0
		return
	if move == Move.TURN or move == Move.LESSON or can_hurt():
		var close := INF
		for shot in shots:
			if not shot.mine and shot.late <= 0.0:
				var gap := (shot.at as Vector2).distance_to(me)
				if gap < close:
					close = gap
					if gap < 58.0 and mode == "":
						pad.aim = shot.at
		if close < GUARD_REACH + 4.0 and _guard_wait <= 0.0 and lesson != 1 and randf() < 0.1:
			pad.alt = true
		elif not rushes.is_empty() and rushes[0].set and rushes[0].age > rushes[0].warn - 0.06 and randf() < 0.16:
			pad.alt = true
	if _rest > 0.0 or not armed():
		return
	var mark: Vector2 = guests.mark()
	if mark != Vector2.INF and mark.distance_to(me) < REACH:
		pad.aim = mark
		pad.tap = true
		_rest = 0.3
	elif mode == "minik" or mode == "ruya" and randf() > 0.004 or mode == "tilki" and randf() > 0.006:
		return
	elif pad.aim.distance_to(me) < reach_now() + (RADIUS if pad.aim == at else 6.0):
		pad.tap = true
		_rest = randf_range(0.26, 0.44)


## Robotun gitmek istediği yer.
func _want() -> Vector2:
	if move == Move.LAST or mode == "minik":
		return at
	if not armed() or mode == "tilki":
		return Vector2.INF
	var call_to: Vector2 = guests.errand()
	if call_to != Vector2.INF:
		return call_to
	if can_hurt() or move == Move.TURN:
		return at + (me - at).normalized() * 58.0
	return Vector2.INF


func _steer(want: Vector2) -> Vector2:
	var best := Vector2.ZERO
	var least := _risk(me) + _pull_to(me, want)
	for far: float in [30.0, 70.0]:
		for i in 8:
			var way := Vector2.from_angle(TAU * i / 8.0)
			var spot := me + way * far
			if not FIELD.grow(-10.0).has_point(spot):
				continue
			var risk := _risk(spot) + _pull_to(spot, want)
			if risk < least - 0.02:
				least = risk
				best = way
	return best


func _pull_to(spot: Vector2, want: Vector2) -> float:
	if want == Vector2.INF:
		return absf(spot.x - 320.0) * 0.0006 + absf(spot.y - 220.0) * 0.001
	return spot.distance_to(want) / 210.0


func _risk(spot: Vector2) -> float:
	var sum := 0.0
	for shot in shots:
		if shot.mine:
			continue
		var vel: Vector2 = shot.vel if not (shot.late > 0.0 and shot.has("follow")) else (me - (shot.at as Vector2)).normalized() * 150.0
		var near := Geometry2D.get_closest_point_to_segment(spot, shot.at, shot.at + vel * 0.5)
		sum += clampf(1.7 - near.distance_to(spot) / (shot.r + 9.0), 0.0, 1.3)
	for zone in zones:
		if zone.warn - zone.age < 0.8 and zone_has(zone, spot, 10.0):
			sum += 1.5
	for foe in foes:
		if foe.kind != "yumurta":
			sum += clampf(1.7 - spot.distance_to(foe.at) / 46.0, 0.0, 1.5)
	for beam in beams:
		var angle: float = beam.angle + beam.turn * 0.25
		var from := at + Vector2(0, -20)
		sum += clampf(1.6 - Geometry2D.get_closest_point_to_segment(spot, from, from + Vector2.from_angle(angle) * 720.0).distance_to(spot) / 26.0, 0.0, 1.4)
	if not rushes.is_empty() and rushes[0].set:
		sum += clampf(1.7 - Geometry2D.get_closest_point_to_segment(spot, rushes[0].from, rushes[0].to).distance_to(spot) / 30.0, 0.0, 1.4)
	return sum + guests.risk(spot)
