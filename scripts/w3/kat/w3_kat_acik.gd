extends W3KatBoss
## 4. Boss, HEP AÇIK: bilgisayar açıldığından beri kapanmamış arka plan işlemi. Her saldırısı bir PENCEREDİR.
## Ana mekanik GÖREV ÇUBUĞU: pencereye tıkla, küçülsün (_store); çubukta büyür (GROW_TIME); sağ tıkla farenin olduğu yerde açılır, bu kez senindir (_launch).
## Çubukta iki yer var. Üçüncüsü ya da çok bekleyen, saldırıyı küçüldüğü yerde büyümüş ve kızgın açar (_burst_out): küçültmek yok etmez, erteler.
## İki pencere art arda açılınca aileleri buluşur: BİRLEŞİK İŞLEM (Islem.PAIRS, bulunanlar kayıtta "islem").
## Üç form: 0 UYKU MODU, 1 GÖREV YÖNETİCİSİ (çubuğuna karışır), 2 BİLGİSAYAR KAPATILIYOR (gövdesi üçe bölünür, ışık/ses/zemin sırayla gider).
## Boss'un penceresi eksilince yenisi gelir (_feed). Son: masaüstü çubuğa sığar, Boss küçültülüp kapatma düğmesinin üstünde açılır. Görünüş w3_acik_cizim.gd'dedir.

const Cizim := preload("res://scripts/w3/kat/w3_acik_cizim.gd")
const Soz := preload("res://scripts/w3/kat/w3_acik_soz.gd")
const Islem := preload("res://scripts/w3/kat/w3_acik_islem.gd")

const NAME := "HEP_AÇIK"
const HOW: Array[String] = ["Pencere fırlatan ekran. Pencereyi küçült, büyüsün, kafasında aç."]
const FORMS: Array[String] = ["UYKU MODU", "GÖREV YÖNETİCİSİ", "KAPATILIYOR"]
const SHARES: Array[float] = [0.26, 0.33, 0.41]
const GIFT := "GELİR x1,5  -  O SONUNDA UYUYOR"
const LOST_WORDS := "İŞLEMİN SONLANDIRILDI"
const SEEN := "boss_acik"
const PEEK := {"sheet": "acik_boss", "frame": 2, "frames": 1, "line": "Kapatma. Bir şey yapmıyorum ama kapatma."}

enum Move { OPEN, LESSON, REST, CAST, DAZE, TURN, LAST, DYING }

const HEALTH := 3200.0
const FIELD := Rect2(8, 26, 624, 286)
const RADIUS := 40.0
const PIECE := 24.0
const PACE := 150.0
const DASH := 430.0
const DASH_TIME := 0.18
const DASH_WAIT := 0.9
const DAZE_GAIN := 1.7

const SLOTS := 2
const GROW_MOST := 3.0
## Tam boya bu kadar saniyede varır; sonra OVER kadar daha bekler, kendi patlar.
const GROW_TIME := 5.0
const OVER := 6.0
const LOCK_TIME := 6.0
const PAIR_TIME := 2.4
## Kayıttaki birleşik işlem sayısı bu eşikleri geçince Boss'ta birer kalp.
const HEART_PAIRS: Array[int] = [4, 10]
const CROWD: Array[int] = [2, 2, 3]
const FEED: Array[float] = [2.2, 1.9, 1.6]
const FILL: Array[Array] = [["yastik"], ["yumruk", "yastik"], ["yalvar", "yumruk"]]
## Son sahnedeki düğme.
const BUTTON := Vector2(320, 176)

const POOLS: Array[Array] = [["koruyucu", "horultu", "esneme", "kapak"], ["oncelik", "tarama", "sonlandir", "cpu", "kilit"], ["elektrik", "mini", "kapat", "hortum", "yeniden"]]
const EXTRAS: Array[Array] = [["koruyucu"], ["koruyucu", "kilit", "horultu"], ["oncelik", "tarama", "cpu", "koruyucu"]]
const ATTACKS: Dictionary[String, Dictionary] = {
	"koruyucu": {"name": "EKRAN KORUYUCU AÇILDI", "tint": Color("ff7eb0"), "time": 3.4},
	"horultu": {"name": "HORLUYOR", "tint": Color("6fffe8"), "time": 3.8},
	"esneme": {"name": "ESNEDİ, HER ŞEYİ ÇEKİYOR", "tint": Color("c79aff"), "time": 3.6},
	"kapak": {"name": "GÖZLERİ KAPANIYOR", "tint": Color("c79aff"), "time": 3.4},
	"oncelik": {"name": "ÖNCELİK: YÜKSEK. ARKASINA BAK", "tint": Color("ff5a5a"), "time": 3.2},
	"tarama": {"name": "SENİ TARIYOR", "tint": Color("8ff05a"), "time": 3.8},
	"sonlandir": {"name": "ÇUBUĞUNA EL UZATTI", "tint": Color("ff5a5a"), "time": 3.4},
	"cpu": {"name": "İŞLEMCİ %100", "tint": Color("8ff05a"), "time": 3.6},
	"kilit": {"name": "YERİNİ KİLİTLİYOR", "tint": Color("ffd84a"), "time": 3.0},
	"elektrik": {"name": "PRİZLER ATTI", "tint": Color("ffd84a"), "time": 3.8},
	"mini": {"name": "ÇUBUKTAN TIRMANIYORLAR", "tint": Color("ff7eb0"), "time": 3.4},
	"kapat": {"name": "MASAÜSTÜ BÖLÜM BÖLÜM KAPANIYOR", "tint": Color("ff5a5a"), "time": 3.4},
	"hortum": {"name": "SOĞUTUCU HORTUMU", "tint": Color("6fffe8"), "time": 3.6},
	"yeniden": {"name": "ESKİLER YENİDEN BAŞLADI", "tint": Color("8ff05a"), "time": 4.0},
}
const OUTAGES: Array[String] = ["isik", "ses", "zemin"]
const OUTAGE_WORDS: Dictionary[String, String] = {"isik": "IŞIK KAPANDI", "ses": "SES KAPANDI", "zemin": "ZEMİN KAPANDI: KAYIYORSUN"}

var move := Move.OPEN
var clock2 := 0.0
var at := Vector2(470, 130)
var goal := Vector2(470, 130)
var face := -1.0
var casting := ""
var me := Vector2(170, 220)
var look := Vector2.RIGHT
var walking := false
## Pencereler: {id, kind, at, from, goal, vel, big, grow, age, warn, left, late, mine, angry, wait, step, hits, power, count, dead, gold, again, fast}
var wins: Array[Dictionary] = []
## Çubuktaki yerler: {} ya da {kind, grow, age, home, count}
var slots: Array[Dictionary] = [{}, {}]
var locks: Array[float] = [0.0, 0.0]
var chosen := -1
## Çubuktan sürüklenen yer.
var drag := -1
## Farenin altındaki pencere.
var hover := {}
## Yayılanlar: {kind (duvar, halka, sutun), age, mine, power, done, ...}
var waves: Array[Dictionary] = []
## Boss'a dönen parçalar: {at, vel, age, power, tint}
var backs: Array[Dictionary] = []
## Boss'a düşecek yıldırımlar: {wait, power, from}
var bolts: Array[Dictionary] = []
## Yıldırım izi: {a, b, left}
var zaps: Array[Dictionary] = []
var frozen := 0.0
## Sağ alt bildirim balonu (Form 2-3): tıklanırsa yuvayı %300'e şişirir.
const TOAST_AREA := Rect2(476, 256, 152, 48)
var toast := {}
var _toast_wait := 9.0
var snap_fx := 0.0
var last_open := {}
var last_pair := ""
var opened_kinds: Array[String] = []
var gone := ""
var gone_left := 0.0
var spin := 0.0
var shake := 0.0
var cracks := 0
var stage := 0
var lesson := 0
var glint := 0.0
var shock := 0.0
var label := {}
var seen := {}
var drawn := {}
var _slide := Vector2.ZERO
var _feed_wait := 1.0
var _daze_wait := 6.0
var _gone_wait := 7.0
var _gone_at := 0
var _stare := 0.0
var _stare_warned := false
var _slip := 0.0
var _plead := 0
var _bag: Array[String] = []
var _levels := {}
var _turns := 0
var _dash_left := 0.0
var _dash_wait := 0.0
var _dash_way := Vector2.RIGHT
var _serial := 0
var _aim_was := Vector2.ZERO
var _look: Cizim


func boss_id() -> String:
	return "acik"


func full_hp() -> float:
	return HEALTH


func power() -> float:
	return clampf(pow(strength(), 0.35), 0.8, 2.0)


func opened() -> void:
	for need in HEART_PAIRS:
		most_hearts += int(game.progress.islem.size() >= need)
	hearts = most_hearts
	if not quiet:
		_look = Cizim.new()
		_look.setup(self)
		add_child(_look)
		move_child(_look, 0)
	_enter(Move.OPEN)
	if SEEN not in game.progress.seen and page == 0:
		_enter(Move.LESSON)
		lesson = 1
		_lesson_window()
	play("boss_ciglik", 0.8, 100, -8.0)
	say(Soz.pick("basla", page), page == 2)


func _lesson_window() -> void:
	_window("yumruk", Vector2(300, 200), {"wait": true, "warn": 0.5, "left": 9999.0})


func _enter(to: Move) -> void:
	move = to
	clock2 = 0.0


func speak(kind: String, sure := true) -> void:
	if sure or speech.is_empty() and randf() < 0.4:
		say(Soz.pick(kind, page), page == 2)


# SES KAPANDI: her şey yastığın altından gelir.
func play(cue: String, pitch := 1.0, gap := 45, db := 0.0) -> void:
	if gone == "ses":
		super.play(cue, pitch * 0.6, gap, db - 11.0)
	else:
		super.play(cue, pitch, gap, db)


func banner() -> String:
	match lesson:
		1: return "PENCEREYE TIKLA: ÇUBUĞA KÜÇÜLSÜN"
		2: return "BEKLE. ÇUBUKTA BÜYÜYOR"
		3: return "BOSS'UN ÜSTÜNE GEL, SAĞ TIKLA: ORADA AÇILSIN"
		4: return "İKİ YERİN VAR. ÜÇÜNCÜSÜ EN ESKİYİ KIZGIN AÇAR"
	if move == Move.TURN and clock2 > 0.5:
		return "EKRAN UYUDU. FAREYİ SALLA, UYANDIR: %%%d" % int(shake * 100.0) if page == 0 else "SONLANDIR'A BAS: %d" % (3 - cracks)
	if move == Move.LAST and clock2 > 1.0:
		match stage:
			0: return "KAPATMA DÜĞMESİNE BAS" if clock2 > 1.6 else ""
			1: return "ONU KÜÇÜLT: ÜSTÜNE TIKLA"
			2: return "BEKLE, AĞIRLAŞSIN" if slots[0].is_empty() or slots[0].grow < 2.0 else "DÜĞMENİN ÜSTÜNDE SAĞ TIKLA"
	return ""


func can_hurt() -> bool:
	return move in [Move.REST, Move.CAST, Move.DAZE]


func calm() -> bool:
	return move in [Move.TURN, Move.LAST, Move.DYING]


## Çizim tabanı ister; masaüstü dönmez.
func view() -> Transform2D:
	return Transform2D.IDENTITY


# ---------------------------------------------------------------- adım

func fight(delta: float) -> void:
	glint = maxf(0.0, glint - delta)
	shock = maxf(0.0, shock - delta * 1.6)
	if not label.is_empty():
		label.left -= delta
		if label.left <= 0.0:
			label = {}
	clock2 += delta
	_aim()
	_hands()
	_walk(delta)
	_daze_wait -= delta
	frozen = maxf(0.0, frozen - delta)
	if not last_open.is_empty():
		last_open.left -= delta
		if last_open.left <= 0.0:
			last_open = {}
	snap_fx = maxf(0.0, snap_fx - delta)
	_move_toast(delta)
	_think(delta)
	if calm():
		_calm_slots(delta)
		return
	_outage(delta)
	_feed(delta)
	_move_slots(delta)
	_move_wins(delta)
	_move_waves(delta)
	_move_backs(delta)
	_move_bolts(delta)


func _walk(delta: float) -> void:
	var way := pad.move.limit_length()
	walking = way.length() > 0.1
	if walking:
		look = way.normalized()
	_dash_wait -= delta
	if pad.dash and _dash_wait <= 0.0 and walking:
		_dash_wait = DASH_WAIT
		_dash_left = DASH_TIME
		_dash_way = look
		safe = maxf(safe, DASH_TIME + 0.12)
		play("atil")
		fx.dust(me, 0.0, 5)
	if _dash_left > 0.0:
		_slide = _dash_way * DASH
		_dash_left -= delta
		if _dash_left <= 0.0 and gone != "zemin":
			_slide = Vector2.ZERO
	elif gone == "zemin":
		_slide = _slide.lerp(way * PACE * 1.25 * swift(), 1.0 - exp(-2.6 * delta))
	else:
		_slide = way * PACE * swift()
	me = (me + _slide * delta).clamp(FIELD.position + Vector2(12, 14), FIELD.end - Vector2(12, 12))


# ---------------------------------------------------------------- küçült ve aç

func slot_area(i: int) -> Rect2:
	return Rect2(196 + i * 128, 319, 122, 38)


## Pencerenin ekrandaki yeri. Göz kapağı ile kapanan bölümün boyu kendine göredir.
func area(w: Dictionary) -> Rect2:
	if not w.mine and w.kind == "kapak":
		return Rect2(FIELD.position.x + w.step * FIELD.size.x * 0.5, FIELD.position.y, FIELD.size.x * 0.5, maxf(34.0, FIELD.size.y * lid(w)))
	if not w.mine and w.kind == "kapat":
		return Rect2(w.goal - Vector2(104, 71.5), Vector2(208, 143))
	var size: Vector2 = Islem.WINDOWS[w.kind].size * w.big
	return Rect2(w.at - size * 0.5, size)


## Göz kapağı ne kadar indi (0-1).
func lid(w: Dictionary) -> float:
	var t: float = w.age - w.warn
	if t < 0.0:
		return 0.12 + 0.2 * clampf(w.age / w.warn, 0.0, 1.0) + 0.02 * sin(w.age * 20.0)
	return clampf(0.32 + t / 0.13, 0.0, 1.0) if t < 0.6 else clampf(1.0 - (t - 0.6) / 0.4, 0.0, 1.0)


func _aim() -> void:
	hover = {}
	if calm():
		return
	var best := INF
	for w in wins:
		if w.mine or w.late > 0.0 or w.age < 0.12 or w.dead:
			continue
		var place := area(w)
		if not place.grow(7.0).has_point(pad.aim):
			continue
		# Büyük pencerenin üstündeki küçük önce seçilir.
		var rank := pad.aim.distance_to(place.get_center()) + place.size.x * 0.5
		if rank < best:
			best = rank
			hover = w


## Sağ tıkın açacağı yer: seçtiğin, yoksa en eskisi.
func next_slot() -> int:
	if chosen >= 0 and not slots[chosen].is_empty() and locks[chosen] <= 0.0:
		return chosen
	var best := -1
	for i in SLOTS:
		if not slots[i].is_empty() and locks[i] <= 0.0 and (best < 0 or slots[i].age > slots[best].age):
			best = i
	return best


func _hands() -> void:
	if pad.tap:
		var on_slot := -1
		for i in SLOTS:
			if slot_area(i).has_point(pad.aim):
				on_slot = i
		if move == Move.TURN:
			_click_turn()
		elif move == Move.LAST and on_slot < 0:
			_click_last()
		elif on_slot >= 0:
			if not slots[on_slot].is_empty():
				chosen = on_slot
				drag = on_slot
				play("odak", 1.3)
		elif not calm():
			_click()
	if drag >= 0 and not pad.fire and not pad.tap:
		if FIELD.has_point(pad.aim) and not slots[drag].is_empty():
			_open_at(drag)
		drag = -1
	if pad.alt:
		_open_at(next_slot())
	elif pad.digit >= 1 and pad.digit <= SLOTS:
		_open_at(pad.digit - 1)


func _open_at(i: int) -> void:
	if move == Move.LAST:
		_open_last()
	elif not calm() and lesson in [0, 3]:
		if i < 0 or slots[i].is_empty():
			_note("ÇUBUK BOŞ", RetroUI.TEXT_DIM)
			play("ret", 1.0, 200)
		else:
			_launch(i, pad.aim)


func _note(text: String, tint: Color) -> void:
	label = {"text": text, "tint": tint, "left": 1.1}


func _click() -> void:
	if not toast.is_empty() and TOAST_AREA.grow(4.0).has_point(pad.aim):
		_click_toast()
		return
	if hover.is_empty() or lesson > 1:
		return
	_store(hover)


func _move_toast(delta: float) -> void:
	if page < 1 or lesson > 0 or calm():
		return
	if not toast.is_empty():
		toast.left -= delta
		if toast.left <= 0.0:
			toast = {}
		return
	_toast_wait -= delta
	if _toast_wait <= 0.0:
		_open_toast()


func _open_toast() -> void:
	toast = {"left": 5.5, "max_left": 5.5}
	_toast_wait = 15.0
	seen["bildirim"] = true
	play("pencere", 1.6)


func _click_toast() -> void:
	toast = {}
	play("al", 1.4)
	fx.ring(TOAST_AREA.get_center(), RetroUI.ACCENT_GREEN, 54.0, 0.3)
	var pick := -1
	for i in SLOTS:
		if not slots[i].is_empty() and locks[i] <= 0.0 and (pick < 0 or float(slots[i].grow) < float(slots[pick].grow)):
			pick = i
	if pick >= 0:
		slots[pick].grow = GROW_MOST
		slots[pick].full = 0.0
		fx.ring(slot_area(pick).get_center(), RetroUI.ACCENT_GREEN, 52.0, 0.35)
		fx.word(slot_area(pick).get_center() - Vector2(0, 24), "GÜNCELLEME: %300!", RetroUI.ACCENT_GREEN, 12)
	else:
		fx.word(TOAST_AREA.get_center() - Vector2(0, 16), "GÜNCELLEME KAPANDI", RetroUI.TEXT_LIGHT, 10)


## Pencere çubuğa iner. Yer yoksa en eskisi yerinde, kızgın açılır.
func _store(w: Dictionary) -> bool:
	var into := -1
	for i in SLOTS:
		if w.kind == "mini" and not slots[i].is_empty() and slots[i].kind == "mini" and locks[i] <= 0.0:
			into = i
	if into >= 0:
		slots[into].count += 1
	else:
		for i in SLOTS:
			if slots[i].is_empty() and locks[i] <= 0.0:
				into = i
				break
		if into < 0:
			for i in SLOTS:
				if locks[i] <= 0.0 and (into < 0 or slots[i].age > slots[into].age):
					into = i
			if into < 0:
				_note("İKİSİ DE KİLİTLİ", RetroUI.ACCENT_RED)
				play("ret", 1.0, 200)
				return false
			_burst_out(into)
			speak("dolu", false)
		slots[into] = {"kind": w.kind, "grow": maxf(1.0, w.grow * 0.7) if w.angry else (2.0 if w.gold else 1.0), "age": 0.0, "home": w.at if w.kind != "kapat" else w.goal, "count": 1}
	w.dead = true
	# Küçültmek kısa bir nefes verir.
	safe = maxf(safe, 0.35)
	drawn[w.kind] = int(drawn.get(w.kind, 0)) + 1
	var goes := slot_area(into).get_center()
	zaps.append({"a": area(w).get_center(), "b": goes, "left": 0.2, "soft": true})
	fx.ring(area(w).get_center(), RetroUI.SHIELD_BLUE, 34.0, 0.22)
	play("pencere", 1.4 + 0.1 * into)
	match w.kind:
		"oncelik":
			if w.step == 0:
				_follower(w)
		"yeniden":
			if not w.again:
				_window("yeniden", w.at, {"late": 1.3, "again": true, "warn": 0.6})
				fx.word(w.at, "YENİDEN BAŞLADI", RetroUI.ACCENT_GREEN, 10)
		"koruyucu":
			if w.gold:
				heal(1)
				fx.word(w.at, "TAM KÖŞE!", RetroUI.ACCENT_AMBER, 13)
	if lesson == 1:
		lesson = 2
	speak("kucul", false)
	return true


## Çubuktaki saldırı küçüldüğü yerde büyümüş açılır; artık onundur.
func _burst_out(i: int) -> void:
	var item := slots[i]
	slots[i] = {}
	if chosen == i:
		chosen = -1
	if drag == i:
		drag = -1
	var home: Vector2 = item.home
	if home.distance_to(me) < 70.0:
		home = me + (home - me).normalized() * 70.0 if home != me else me + Vector2(70, 0)
	for n in mini(5, item.count):
		_window(item.kind, home + Vector2(n * 26.0 - 13.0 * (item.count - 1), 0), {"grow": item.grow, "angry": true, "warn": 0.75, "from": slot_area(i).get_center()})
	fx.ring(home, RetroUI.ACCENT_RED, 70.0, 0.4)
	fx.word(home - Vector2(0, 34), "GERİ AÇILDI!", RetroUI.ACCENT_RED, 12)
	play("ofke", 1.5, 100, -5.0)


## Saklı pencere farenin yerinde açılır.
func _launch(i: int, to: Vector2) -> void:
	if locks[i] > 0.0:
		_note("KİLİTLİ: %d SN" % ceili(locks[i]), RetroUI.ACCENT_RED)
		play("ret", 1.0, 200)
		return
	var item := slots[i]
	if lesson == 3 and to.distance_to(at) > 90.0:
		_note("BOSS'UN ÜSTÜNDE AÇ", RetroUI.ACCENT_AMBER)
		return
	slots[i] = {}
	if chosen == i:
		chosen = -1
	to = to.clamp(FIELD.position + Vector2(20, 20), FIELD.end - Vector2(20, 20))
	zaps.append({"a": slot_area(i).get_center(), "b": to, "left": 0.2, "soft": true})
	_mine(item.kind, to, item.grow, item.count)
	play("pencere", 0.9)
	play("ileri", 1.1 + 0.15 * item.grow)
	if item.kind != "yeniden":
		opened_kinds.push_front(item.kind)
		opened_kinds.resize(mini(2, opened_kinds.size()))
	var kin := Islem.family(item.kind)
	if not last_open.is_empty() and lesson == 0:
		var prev_x: float = (last_open.at as Vector2).x
		var snapped := (prev_x < FIELD.position.x + 150.0 and to.x > FIELD.end.x - 150.0) or (prev_x > FIELD.end.x - 150.0 and to.x < FIELD.position.x + 150.0)
		_merge(Islem.pair(last_open.kin, kin), to, (last_open.grow + item.grow) * 0.5)
		if snapped:
			seen["snap"] = true
			snap_fx = 0.9
			at.x = lerpf(at.x, 320.0, 0.5)
			_hit(18.0 * (last_open.grow + item.grow) * 0.5, "SNAP!")
			fx.ring(at, RetroUI.SHIELD_BLUE, 140.0, 0.4)
			play("tokat", 0.85)
			jolt(6.0, 0.25)
		last_open = {}
	else:
		last_open = {"kin": kin, "grow": item.grow, "left": PAIR_TIME, "at": to}


## Senin pencerenin gücü: beklettikçe artar.
static func force(grow: float) -> float:
	return 1.0 + (grow - 1.0) * 1.1


func _mine(kind: String, to: Vector2, grow: float, count := 1, share := 1.0) -> void:
	var w := _window(kind, to, {"grow": grow, "mine": true, "warn": 0.16, "left": 3.2, "count": count})
	w.big = 1.0 + 0.4 * (grow - 1.0)
	w.power = Islem.WINDOWS[kind].power * force(grow) * share


## İki aile buluştu.
func _merge(key: String, to: Vector2, grow: float) -> void:
	var row: Dictionary = Islem.PAIRS[key]
	var fresh := key not in game.progress.islem
	if fresh:
		game.progress.islem.append(key)
	var share := 0.5 if key == last_pair else 1.0
	last_pair = key
	seen["islem:" + key] = true
	drawn["islem"] = int(drawn.get("islem", 0)) + 1
	shout("BİRLEŞİK İŞLEM: %s%s" % [row.name, "  (YENİ!)" if fresh else ""], RetroUI.ACCENT_AMBER)
	fx.ring(to, RetroUI.ACCENT_AMBER, 120.0, 0.5)
	jolt(6.0, 0.3)
	play("karisim", 1.1)
	var hard := 14.0 * force(grow) * share
	match row.act:
		"sersem":
			if _daze_wait <= 0.0 and can_hurt():
				_daze()
			_scatter(to, 6, hard * 0.4)
			speech = {}
		"supur":
			for w in wins:
				if not w.mine and w.late <= 0.0 and w.kind not in ["kapak", "kapat"]:
					w.dead = true
					_scatter(w.at, 3, hard * 0.3)
			_scatter(to, 6, hard * 0.4)
		"yildirim":
			for i in 5:
				bolts.append({"wait": 0.25 + i * 0.22, "power": hard * 0.7})
		"halka":
			for i in 3:
				_ring(at if i == 1 else to, {"mine": true, "power": hard * 0.9, "age": -0.25 * i, "speed": 260.0, "most": 220.0})
		"girdap":
			_mine("hortum", to, grow, 1, 0.8 * share)
		"sacma":
			_scatter(to, 14, hard * 0.4)


func _scatter(from: Vector2, count: int, amount: float) -> void:
	for i in count:
		backs.append({"at": from, "vel": Vector2.from_angle(TAU * i / count + randf()) * randf_range(120.0, 260.0), "age": -0.02 * i, "power": amount, "tint": [RetroUI.SHIELD_BLUE, RetroUI.ACCENT_GREEN, RetroUI.ACCENT_AMBER][i % 3]})


func _move_slots(delta: float) -> void:
	for i in SLOTS:
		locks[i] = maxf(0.0, locks[i] - delta)
		var item := slots[i]
		if item.is_empty():
			continue
		item.age += delta
		var before: float = item.grow
		item.grow = minf(GROW_MOST, item.grow + delta * (GROW_MOST - 1.0) / GROW_TIME)
		if before < GROW_MOST and item.grow >= GROW_MOST:
			play("ol", 1.5)
			fx.ring(slot_area(i).get_center(), RetroUI.ACCENT_GREEN, 40.0, 0.3)
		if item.grow < GROW_MOST or lesson > 0:
			item.full = 0.0
		elif locks[i] <= 0.0:
			item.full = float(item.get("full", 0.0)) + delta
			if item.full > OVER:
				_burst_out(i)
	if lesson == 2 and slots.any(func(item: Dictionary) -> bool: return not item.is_empty() and item.grow >= 2.0):
		lesson = 3


# ---------------------------------------------------------------- pencereler

func _window(kind: String, to: Vector2, more := {}) -> Dictionary:
	_serial += 1
	var w := {"id": _serial, "kind": kind, "at": at, "from": at, "goal": to, "vel": Vector2.ZERO, "big": 1.0, "grow": 1.0, "age": 0.0, "warn": 0.7, "left": 7.0, "late": 0.0, "mine": false, "angry": false, "wait": false, "step": 0, "tick": 0.0, "hits": 0, "power": 0.0, "count": 1, "dead": false, "gold": false, "again": false, "fast": false}
	w.merge(more, true)
	if w.mine:
		w.from = to
	if w.angry:
		w.big = 1.0 + 0.28 * (w.grow - 1.0)
	w.at = w.from
	wins.append(w)
	return w


func _in(w: Dictionary) -> float:
	return w.age - w.warn


func _move_wins(delta: float) -> void:
	for w: Dictionary in wins.duplicate():
		if w.dead:
			continue
		if w.late > 0.0:
			w.late -= delta
			if w.late <= 0.0 and not w.mine and w.from != w.goal and not w.angry:
				w.from = at
				w.at = at
			continue
		w.age += delta
		if w.wait:
			w.at = (w.from as Vector2).lerp(w.goal, clampf(w.age / w.warn, 0.0, 1.0)) + Vector2(0, 3.0 * sin(w.age * 3.0))
			continue
		if w.mine:
			_act_mine(w, delta)
		else:
			_act(w, delta)
	wins = wins.filter(func(w: Dictionary) -> bool: return not w.dead)


func _chase(w: Dictionary, to: Vector2, pace_by: float, turn: float, delta: float) -> void:
	w.vel = (w.vel as Vector2).lerp((to - w.at).normalized() * pace_by, 1.0 - exp(-turn * delta))
	w.at += w.vel * delta


func _touch(w: Dictionary, stays := false) -> void:
	if not area(w).grow(-4.0).has_point(me):
		return
	if _struck(str(Islem.WINDOWS[w.kind].title), w.at) and not stays:
		w.dead = true


## Boss'un penceresi ne yapar.
func _act(w: Dictionary, delta: float) -> void:
	var t := _in(w)
	var haste: float = pace() * (1.12 if w.angry else 1.0)
	if t < 0.0:
		if w.kind not in ["kapak", "kapat"]:
			w.at = (w.from as Vector2).lerp(w.goal, ease(clampf(w.age / w.warn, 0.0, 1.0), 0.35))
		return
	if t - delta < 0.0:
		_begin_window(w)
	w.left -= delta
	match w.kind:
		"yastik":
			_chase(w, me, 66.0 * haste, 1.4, delta)
			_touch(w)
		"yalvar":
			_chase(w, me, 86.0 * haste, 2.2, delta)
			_touch(w)
		"mini":
			_chase(w, me + Vector2.from_angle(w.id * 1.7) * 26.0, 74.0 * haste, 2.6, delta)
			_touch(w)
		"yumruk", "oncelik":
			if w.kind == "oncelik":
				_chase(w, me, 80.0 * haste, 1.0, delta)
				if w.step == 0 and t > 1.5:
					_follower(w)
			else:
				w.at += w.vel * delta
			_touch(w)
			if not FIELD.grow(70.0).has_point(w.at):
				w.dead = true
		"koruyucu":
			_bounce(w, delta)
			_touch(w, true)
		"esneme":
			if safe <= 0.0 and _dash_left <= 0.0:
				var way: Vector2 = w.at - me
				me += way.normalized() * (72.0 + 16.0 * w.grow) * delta * clampf(1.25 - way.length() / 520.0, 0.3, 1.0)
			_touch(w)
		"kapak":
			if t < 0.6 and lid(w) > 0.9 and area(w).has_point(me):
				_struck("göz kapağı", me + Vector2(0, -30))
			if t > 1.0:
				w.dead = true
		"horultu":
			_every(w, delta, 1.05 / haste, func() -> void:
				var way := 1.0 if w.at.x < 320.0 else -1.0
				waves.append({"kind": "duvar", "x": w.at.x + way * 30.0, "way": way, "speed": (120.0 + 12.0 * w.grow) * haste, "gap": clampf(me.y + randf_range(-86.0, 86.0), FIELD.position.y + 48.0, FIELD.end.y - 48.0), "half": 54.0, "age": 0.0, "mine": false})
				play("me", 0.4, 200))
			_touch(w)
		"tarama":
			w.at.x += w.vel.x * delta
			if w.at.x < FIELD.position.x + 30.0 and w.vel.x < 0.0 or w.at.x > FIELD.end.x - 30.0 and w.vel.x > 0.0:
				w.step += 1
				w.vel.x *= -1.0
				w.hole = randf_range(FIELD.position.y + 100.0, FIELD.end.y - 40.0)
				if w.step > 1:
					w.dead = true
			if absf(me.x - w.at.x) < 11.0 + 3.0 * w.grow and me.y > w.at.y + 20.0 and absf(me.y - w.hole) > 38.0:
				_struck("tarama", Vector2(w.at.x, me.y))
		"kilit":
			var into: int = w.step
			_chase(w, slot_area(into).get_center(), 150.0 * haste, 5.0, delta)
			if w.at.distance_to(slot_area(into).get_center()) < 24.0:
				locks[into] = LOCK_TIME
				w.dead = true
				fx.word(slot_area(into).get_center() - Vector2(0, 26), "KİLİTLENDİ", RetroUI.ACCENT_RED, 12)
				play("kilit")
		"sonlandir":
			_grab(w, delta, haste)
		"cpu":
			w.at = w.at.lerp(w.goal, 1.0 - exp(-4.0 * delta))
			_every(w, delta, 0.85 / haste, func() -> void:
				var wide := 52.0
				var spots: Array[float] = [me.x]
				if w.step % 2 == 1:
					spots.append(me.x + [-1, 1].pick_random() * randf_range(70.0, 150.0))
				if w.angry:
					spots.append(FIELD.position.x + randf() * FIELD.size.x)
				for x in spots:
					_column(x, wide, FIELD.size.y * randf_range(0.62, 1.0), 0.95, 0.3))
		"elektrik":
			_every(w, delta, 1.25 / haste, func() -> void:
				_ring(w.at, {"speed": 122.0 * haste, "most": 420.0, "zap": true, "gaps": [randf() * TAU, randf() * TAU, (me - w.at).angle() + randf_range(-0.7, 0.7)], "half": 0.5})
				play("me", 1.8, 120))
			_touch(w)
		"hortum":
			_chase(w, me, 78.0 * haste, 1.6, delta)
			var way: Vector2 = me - w.at
			if way.length() < 175.0:
				me += (way.normalized().orthogonal() * 88.0 - way.normalized() * 34.0) * delta * (1.0 - way.length() / 190.0) * w.grow
			_touch(w)
		"kapat":
			if t < 1.7:
				if area(w).grow(-4.0).has_point(me):
					_struck("kapanan bölüm", area(w).get_center())
			else:
				w.dead = true
		"yeniden":
			_every(w, delta, 1.7, func() -> void:
				if w.step <= 2:
					var old: String = (POOLS[0] + POOLS[1]).filter(func(id_of: String) -> bool: return id_of not in ["kilit", "kapak"]).pick_random()
					_cast_one(old, 0.0, w.at)
					fx.ring(w.at, RetroUI.ACCENT_GREEN, 50.0, 0.3))
			if w.step > 2:
				w.dead = true
	if w.left <= 0.0 and not w.dead:
		w.dead = true
		fx.burst(w.at, RetroUI.TEXT_DIM, 6, 70.0)


# İlk hareket anı: yön ve hız.
func _begin_window(w: Dictionary) -> void:
	match w.kind:
		"yumruk":
			w.vel = (me - w.at).normalized() * (285.0 if w.fast else 180.0) * pace()
			play("boss_atil", 1.2, 80, -5.0)
		"koruyucu":
			w.vel = Vector2.from_angle(randf_range(0.5, 1.05) * [1.0, -1.0, PI - 1.0, 1.0 - PI].pick_random()) * (124.0 + 18.0 * w.grow) * pace()
			if absf(w.vel.x) < 60.0:
				w.vel.x = 90.0
		"kapak":
			play("cokus", 1.4, 80, -5.0)
			jolt(4.0, 0.15)
		"tarama":
			w.hole = clampf(me.y, FIELD.position.y + 100.0, FIELD.end.y - 40.0) if randf() < 0.5 else randf_range(FIELD.position.y + 100.0, FIELD.end.y - 40.0)
		"kapat":
			play("pencere", 0.5, 60)


func _every(w: Dictionary, delta: float, wait: float, deed: Callable) -> void:
	w.tick -= delta
	if w.tick <= 0.0:
		w.tick = wait
		w.step += 1
		deed.call()


func _follower(w: Dictionary) -> void:
	w.step = 1
	_window("yumruk", w.at, {"from": w.at, "warn": 0.55, "fast": true, "left": 3.0, "big": 0.8})
	fx.word(w.at, "ARKASINDAN!", RetroUI.ACCENT_RED, 11)


func _bounce(w: Dictionary, delta: float) -> void:
	w.at += w.vel * delta
	var half := area(w).size * 0.5
	var hits := 0
	for axis in 2:
		var low: float = FIELD.position[axis] + half[axis]
		var high: float = FIELD.end[axis] - half[axis]
		if w.at[axis] < low and w.vel[axis] < 0.0 or w.at[axis] > high and w.vel[axis] > 0.0:
			w.vel[axis] = -w.vel[axis]
			w.at[axis] = clampf(w.at[axis], low, high)
			hits += 1
		elif minf(w.at[axis] - low, high - w.at[axis]) < 7.0:
			hits += 1
	# Herkesin beklediği an: tam köşe.
	if hits == 2 and not w.gold and not w.mine:
		w.gold = true
		fx.burst(w.at, RetroUI.ACCENT_AMBER, 24, 220.0)
		fx.word(w.at, "KÖŞEYE DEĞDİ!", RetroUI.ACCENT_AMBER, 14)
		play("top", 1.8)
	elif hits > 0 and w.mine:
		play("top", 1.4, 90, -6.0)


# El önce en dolu yere uzanır, boşsa sana.
func _grab(w: Dictionary, delta: float, haste: float) -> void:
	var into := -1
	for i in SLOTS:
		if not slots[i].is_empty() and (into < 0 or slots[i].grow > slots[into].grow):
			into = i
	w.step = into
	if into < 0:
		_chase(w, me, 108.0 * haste, 2.4, delta)
		_touch(w)
		return
	var to := slot_area(into).get_center() - Vector2(0, 16)
	_chase(w, to, 138.0 * haste, 4.0, delta)
	_touch(w)
	if w.dead or w.at.distance_to(to) > 26.0:
		return
	var item := slots[into]
	slots[into] = {}
	if chosen == into:
		chosen = -1
	if drag == into:
		drag = -1
	for n in mini(4, item.count):
		_window(item.kind, at + Vector2((n - 1) * 30.0, 50), {"grow": item.grow, "angry": true, "warn": 0.8, "from": to})
	w.dead = true
	fx.word(to - Vector2(0, 24), "ÇALDI!", RetroUI.ACCENT_RED, 14)
	play("zincir_kop", 0.8)
	speak("dolu", false)


# ---------------------------------------------------------------- senin pencerelerin

## Boss'un gövdeleri: üçüncü formda ortadaki ve dönen iki parçası.
func parts() -> PackedVector2Array:
	var list := PackedVector2Array([at])
	if page == 2 and not calm():
		var out := Vector2.from_angle(spin) * spread() * Vector2(1.0, 0.62)
		list.append(at + out)
		list.append(at - out)
	return list


func spread() -> float:
	return 58.0 + 52.0 * sin(spin * 0.8)


## Alan kaç gövdeye değiyor: ortadaki 1, parçalar yarımşar.
func _cover(place: Rect2) -> float:
	var sum := 0.0
	var list := parts()
	for i in list.size():
		var reach_of := RADIUS if i == 0 else PIECE
		if place.grow(reach_of * 0.75).has_point(list[i]):
			sum += 1.0 if i == 0 else 0.5
	return sum


func _near(from: Vector2, far: float) -> float:
	var sum := 0.0
	var list := parts()
	for i in list.size():
		if from.distance_to(list[i]) < far + (RADIUS if i == 0 else PIECE):
			sum += 1.0 if i == 0 else 0.5
	return sum


func _score(w: Dictionary, cover: float, word: String, small := false) -> bool:
	if cover <= 0.0:
		return false
	w.hits += 1
	_hit(w.power * cover, word, small)
	return true


func _act_mine(w: Dictionary, delta: float) -> void:
	var t := _in(w)
	if t < 0.0:
		return
	var first := t - delta < 0.0
	w.left -= delta
	match w.kind:
		"yastik", "yumruk", "yalvar", "oncelik":
			if first:
				w.vel = (at - w.at).normalized() * 420.0 if w.at.distance_to(at) > 24.0 else Vector2(0, 60)
			w.at += w.vel * delta
			if _score(w, _cover(area(w).grow(-8.0)), "GÜM!"):
				w.dead = true
			elif not FIELD.grow(60.0).has_point(w.at):
				w.dead = true
		"koruyucu":
			if first:
				w.vel = (at - w.at).normalized() * 340.0 if w.at.distance_to(at) > 24.0 else Vector2(240, 240)
			_bounce(w, delta)
			w.tick -= delta
			if w.tick <= 0.0 and _score(w, _cover(area(w).grow(-6.0)), "TOK!", true):
				w.tick = 0.42
				if w.hits >= 5:
					w.dead = true
		"esneme":
			if _near(w.at, 120.0 * w.big) > 0.0:
				at = at.move_toward(w.at, 70.0 * delta)
			_ticks(w, delta, 0.36, _near(w.at, 74.0 * w.big), "NOM")
			if t > 2.4:
				w.dead = true
		"kapak":
			if t > 0.22 and w.step == 0:
				w.step = 1
				jolt(6.0, 0.25)
				play("cokus", 1.3)
				_score(w, _cover(Rect2(w.at.x - 56.0 * w.big, FIELD.position.y, 112.0 * w.big, FIELD.size.y)), "KAPANDI!")
			if t > 0.7:
				w.dead = true
		"horultu":
			_every(w, delta, 0.42, func() -> void:
				_ring(w.at, {"mine": true, "power": w.power, "speed": 250.0, "most": 90.0 + 70.0 * w.big})
				play("me", 0.5, 100))
			if w.step >= 3 and t > 1.7:
				w.dead = true
		"tarama":
			w.at.x = move_toward(w.at.x, at.x, 90.0 * delta)
			_ticks(w, delta, 0.3, _cover(Rect2(w.at.x - 12.0 * w.big, FIELD.position.y, 24.0 * w.big, FIELD.size.y)), "BİP")
			if t > 2.3:
				w.dead = true
		"kilit":
			if _score(w, _near(w.at, 60.0 * w.big), "KİLİTLENDİ!"):
				frozen = 1.3 + 0.5 * w.grow
				play("kilit")
			w.dead = true
		"sonlandir":
			_chase(w, at, 520.0, 12.0, delta)
			if _score(w, _cover(area(w).grow(-8.0)), "SONLANDIRILDI!"):
				w.dead = true
				at = (at + (w.vel as Vector2).normalized() * 90.0).clamp(Vector2(90, 100), Vector2(550, 215))
				jolt(6.0, 0.25)
		"cpu":
			for i in 3:
				_column(w.at.x + (i - 1) * 50.0 * w.big, 44.0 * w.big, FIELD.size.y, 0.15 + 0.1 * i, 0.3, w)
			w.dead = true
		"elektrik":
			var bodies := parts()
			for i in bodies.size():
				if w.at.distance_to(bodies[i]) < 90.0 + 60.0 * w.grow:
					zaps.append({"a": w.at, "b": bodies[i], "left": 0.3, "soft": false})
			_score(w, _near(w.at, 50.0 + 60.0 * w.grow), "ZZT!")
			fx.ring(w.at, RetroUI.ACCENT_AMBER, 90.0 + 60.0 * w.grow, 0.35)
			play("don", 1.6)
			w.dead = true
		"hortum":
			_chase(w, at, 190.0, 5.0, delta)
			_ticks(w, delta, 0.36, _near(w.at, 34.0 * w.big), "VUU")
			if t > 2.6:
				w.dead = true
		"kapat":
			if t > 0.3 and w.step == 0:
				w.step = 1
				jolt(5.0, 0.2)
				play("pencere", 0.5)
				_score(w, _cover(area(w)), "BU BÖLÜM KAPALI!")
			if t > 0.9:
				w.dead = true
		"yeniden":
			var again := opened_kinds if not opened_kinds.is_empty() else ["yumruk", "yastik"] as Array[String]
			for i in again.size():
				_mine(again[i], w.at + Vector2((i * 2 - 1) * 22.0, 0), w.grow, 2, 0.75)
			fx.word(w.at, "BİR DAHA!", RetroUI.ACCENT_GREEN, 13)
			w.hits = 1
			w.dead = true
		"mini":
			_scatter(w.at, 3 + 3 * w.count, w.power * 0.4)
			fx.word(w.at, "KENDİ KENDİNE DÜŞTÜLER", RetroUI.ACCENT_AMBER, 10)
			w.hits = 1
			w.dead = true
	if w.left <= 0.0:
		w.dead = true
	if w.dead and w.hits == 0 and w.kind not in ["cpu", "horultu"]:
		fx.word(w.at, "BOŞA AÇILDI", RetroUI.TEXT_DIM, 10)


func _ticks(w: Dictionary, delta: float, wait: float, cover: float, word: String) -> void:
	w.tick -= delta
	if w.tick <= 0.0 and cover > 0.0:
		w.tick = wait
		_score(w, cover, word, true)


func _hit(amount: float, word: String, small := false) -> void:
	if lesson == 3:
		lesson = 4
		clock2 = 0.0
	glint = 0.08
	fx.word(at + Vector2(randf_range(-34, 34), -44), word, RetroUI.ACCENT_AMBER, 11 if small else 15)
	if not small:
		fx.burst(at, RetroUI.ACCENT_AMBER, 14, 210.0)
		jolt(5.0, 0.18)
		speak("acildi", false)
	play("tokat" if small else "patla", randf_range(0.9, 1.1), 60, -4.0 if small else 0.0)
	if can_hurt():
		hurt(amount * power() * (DAZE_GAIN if move == Move.DAZE or frozen > 0.0 else 1.0))


# ---------------------------------------------------------------- yayılanlar

func _ring(from: Vector2, more := {}) -> void:
	var wave := {"kind": "halka", "at": from, "r": 14.0, "speed": 130.0, "most": 300.0, "gaps": [], "half": 0.0, "zap": false, "age": 0.0, "mine": false, "power": 0.0, "done": false}
	wave.merge(more, true)
	waves.append(wave)


func _column(x: float, wide: float, tall: float, warn: float, stay: float, owner_of := {}) -> void:
	waves.append({"kind": "sutun", "area": Rect2(x - wide * 0.5, FIELD.end.y - tall, wide, tall), "age": 0.0, "warn": warn, "stay": stay, "mine": not owner_of.is_empty(), "power": owner_of.get("power", 0.0), "done": false})


func _move_waves(delta: float) -> void:
	for wave in waves:
		wave.age += delta
		if wave.age < 0.0:
			continue
		match wave.kind:
			"duvar":
				wave.x += wave.way * wave.speed * delta
				if absf(me.x - wave.x) < 9.0 and absf(me.y - wave.gap) > wave.half:
					_struck("horultu", Vector2(wave.x, me.y))
				wave.dead = wave.x < FIELD.position.x or wave.x > FIELD.end.x
			"halka":
				wave.r += wave.speed * delta
				if wave.mine:
					if not wave.done and absf(at.distance_to(wave.at) - wave.r) < RADIUS:
						wave.done = true
						_hit(wave.power, "DIT!", true)
				elif absf(me.distance_to(wave.at) - wave.r) < 8.0:
					var angle: float = (me - wave.at).angle()
					if not (wave.gaps as Array).any(func(gap: float) -> bool: return absf(angle_difference(gap, angle)) < wave.half):
						_struck("elektrik", wave.at)
				wave.dead = wave.r > wave.most
			"sutun":
				var hot: bool = wave.age >= wave.warn
				if hot and wave.mine and not wave.done:
					wave.done = true
					var cover := _cover(wave.area)
					if cover > 0.0:
						_hit(wave.power * cover, "%100!", true)
				elif hot and not wave.mine and (wave.area as Rect2).has_point(me):
					_struck("işlemci", (wave.area as Rect2).get_center())
				if hot and not wave.get("rung", false):
					wave.rung = true
					play("pit", 0.7, 90)
				wave.dead = wave.age > wave.warn + wave.stay
	waves = waves.filter(func(wave: Dictionary) -> bool: return not wave.get("dead", false))


func _move_backs(delta: float) -> void:
	for item in backs:
		item.age += delta
		if item.age < 0.0:
			continue
		var turn := 1.0 - exp(-(2.0 + 9.0 * item.age) * delta)
		item.vel = (item.vel as Vector2).lerp((at - item.at).normalized() * 460.0, turn)
		item.at += item.vel * delta
		if at.distance_to(item.at) < RADIUS * 0.8 or item.age > 3.0:
			item.dead = true
			_hit(item.power, "TIK", true)
	backs = backs.filter(func(item: Dictionary) -> bool: return not item.get("dead", false))


func _move_bolts(delta: float) -> void:
	for bolt in bolts:
		bolt.wait -= delta
		if bolt.wait <= 0.0:
			zaps.append({"a": Vector2(at.x + randf_range(-80, 80), FIELD.position.y), "b": at, "left": 0.25, "soft": false})
			_hit(bolt.power, "ZZT!", true)
	bolts = bolts.filter(func(bolt: Dictionary) -> bool: return bolt.wait > 0.0)
	for zap in zaps:
		zap.left -= delta
	zaps = zaps.filter(func(zap: Dictionary) -> bool: return zap.left > 0.0)


func _struck(who: String, from: Vector2) -> bool:
	if lesson > 0 or not bite(who):
		return false
	fx.burst(me, RetroUI.ACCENT_RED, 14, 170.0)
	me = (me + (me - from).normalized() * 16.0).clamp(FIELD.position + Vector2(12, 14), FIELD.end - Vector2(12, 12))
	speak("vurdu", false)
	return true


# ---------------------------------------------------------------- Boss'un aklı

func pace() -> float:
	return 1.0 + 0.1 * fury()


func _think(delta: float) -> void:
	face = -1.0 if me.x < at.x else 1.0
	spin += delta * 1.15
	match move:
		Move.OPEN:
			_float(delta)
			if clock2 > 1.4:
				_enter(Move.REST)
		Move.LESSON:
			_float(delta)
			# Boşa gittiyse ders penceresi yeniden gelir.
			if lesson in [1, 3] and wins.is_empty() and slots.all(func(item: Dictionary) -> bool: return item.is_empty()):
				lesson = 1
				_lesson_window()
			if lesson == 4 and clock2 > 3.6:
				lesson = 0
				if SEEN not in game.progress.seen:
					game.progress.seen.append(SEEN)
				_enter(Move.REST)
		Move.REST:
			_float(delta)
			if clock2 * pace() > (1.4 if page < 2 else 0.9):
				_begin()
		Move.CAST:
			_float(delta)
			if clock2 * pace() > float(ATTACKS[casting].time):
				casting = ""
				_turns += 1
				if _turns % 5 == 0:
					_daze()
				else:
					_enter(Move.REST)
		Move.DAZE:
			if clock2 > 2.4:
				_enter(Move.REST)
		Move.TURN:
			at = at.lerp(Vector2(320, 140), 1.0 - exp(-4.0 * delta))
			if page == 0:
				# Uyuyan bilgisayarı fare uyandırır.
				shake = maxf(0.0, shake + minf(60.0, pad.aim.distance_to(_aim_was)) / 1900.0 - 0.06 * delta) if clock2 > 0.5 else 0.0
				if shake >= 1.0 or clock2 > 16.0:
					_next_form()
			elif cracks >= 3 or clock2 > 16.0:
				_next_form()
		Move.LAST:
			_last(delta)
		Move.DYING:
			if clock2 > 4.6:
				clock2 = -1000.0
				won()
	_aim_was = pad.aim


func _float(delta: float) -> void:
	if frozen > 0.0:
		return
	if at.distance_to(goal) < 8.0 or goal.distance_to(me) < 120.0:
		for i in 6:
			goal = Vector2(randf_range(84, 556), randf_range(104, 200))
			if goal.distance_to(me) > 170.0:
				break
	# Yönetici fareyi izler: üstünde uzun bekleyen dolu fareden kaçar.
	_slip = maxf(0.0, _slip - delta)
	_stare = _stare + delta if page == 1 and pad.aim.distance_to(at) < 62.0 and next_slot() >= 0 else 0.0
	if _stare <= 0.0:
		_stare_warned = false
	elif _stare > 0.55 and _slip <= 0.0 and not _stare_warned:
		_stare_warned = true
		play("odak", 1.6, 120, -4.0)
	if _stare > 0.9 and _slip <= 0.0:
		_slip = 5.0
		_stare_warned = false
		goal = Vector2(at.x + (190.0 if at.x < 320.0 else -190.0), randf_range(104, 200))
		speak("kacti")
		play("boss_atil", 1.4)
	at = at.move_toward(goal, (300.0 if _slip > 4.3 else 40.0 + 18.0 * fury()) * delta)


## Form 2 kaçış telgrafı (0..1): kaçmadan ~0.35 sn önce yükselir.
func stare_warn() -> float:
	return clampf((_stare - 0.55) / 0.35, 0.0, 1.0) if page == 1 and _slip <= 0.0 and _stare > 0.55 else 0.0


func _begin() -> void:
	if _bag.is_empty():
		_bag.assign(POOLS[page])
		_bag.shuffle()
		if _turns == 0:
			_bag.erase(POOLS[page][0])
			_bag.push_back(POOLS[page][0])
	casting = _bag.pop_back()
	_cast(casting)
	_enter(Move.CAST)
	if randf() < (heat() - 0.35) * 0.65 + 0.15 * float(page == 2):
		_cast((EXTRAS[page] as Array).pick_random(), 1.2)
	speak("saldiri", false)


## Aynı saldırı her gelişinde bir basamak zorlaşır (0-2).
func _cast(what: String, late := 0.0) -> void:
	var level := mini(2, int(_levels.get(what, 0)))
	_levels[what] = level + 1
	seen[what] = true
	match what:
		"kapak":
			var side := int(me.x > 320.0)
			for i in 2 + level:
				_window("kapak", Vector2(164 + 312 * ((side + i) % 2), 60), {"late": late + 0.05 + i * 1.15, "step": (side + i) % 2, "warn": 1.1})
		"kapat":
			var order: Array = range(6)
			order.shuffle()
			# Biri hep Disket'in bölümü, hepsi birden değil.
			var mine_at := clampi(int((me.x - FIELD.position.x) / 208.0), 0, 2) + 3 * int(me.y > FIELD.get_center().y)
			order.erase(mine_at)
			order.push_front(mine_at)
			for i in 2 + level:
				var spot: int = order[i]
				_window("kapat", FIELD.position + Vector2(104 + 208 * (spot % 3), 71.5 + 143 * (spot / 3)), {"late": late + 0.05 + 0.16 * i, "warn": 1.25})
		"mini":
			for i in 4 + 2 * level:
				var side := slot_area(i % 2).get_center() + Vector2(randf_range(-40, 40), -14)
				_window("mini", side - Vector2(0, 26), {"late": late + 0.05 + 0.28 * i, "from": side, "angry": true, "warn": 0.6, "left": 9.0})
		_:
			var times: Dictionary[String, int] = {"koruyucu": 1 + int(level > 0) + int(level > 1), "horultu": 1 + int(level > 0), "tarama": 1 + int(level > 1), "sonlandir": 1 + int(level > 1), "kilit": 1 + int(level > 0), "oncelik": 1 + int(level > 0), "elektrik": 1 + int(level > 0), "hortum": 1 + int(level > 1)}
			for i in int(times.get(what, 1)):
				_cast_one(what, late + 0.05 + i * 1.1, Vector2.INF, i)


# Tek pencere. from verilirse oradan çıkar (yeniden başlatılan).
func _cast_one(what: String, late: float, from := Vector2.INF, nth := 0) -> void:
	var to := Vector2(randf_range(90, 550), randf_range(80, 250))
	var more := {"late": late}
	match what:
		"koruyucu":
			more.left = 8.0
		"esneme":
			to = Vector2(120 if me.x > 320.0 else 520, clampf(me.y, 110.0, 230.0))
			more.merge({"left": 4.6, "warn": 0.9}, true)
		"horultu":
			to = Vector2(46 if (me.x > 320.0) != (nth % 2 == 1) else 594, randf_range(90, 240))
			more.left = 4.8
		"tarama":
			var side := -1.0 if (me.x < 320.0) != (nth % 2 == 1) else 1.0
			to = Vector2(320.0 - side * 270.0, FIELD.position.y + 34.0)
			more.merge({"vel": Vector2(side * 165.0 * pace(), 0), "left": 9.0, "hole": 180.0, "warn": 0.9}, true)
		"kilit":
			to = at + Vector2(randf_range(-60, 60), 70)
			# Dolu olanı, yoksa sıradakini hedefler.
			more.step = nth % SLOTS if slots[nth % SLOTS].is_empty() == slots[(nth + 1) % SLOTS].is_empty() else (0 if not slots[0].is_empty() else 1)
			more.left = 8.0
		"sonlandir":
			to = at + Vector2(face * 80.0, 40)
			more.merge({"left": 6.0, "warn": 0.9}, true)
		"oncelik":
			to = at + (me - at).normalized() * 74.0
			more.left = 6.0
		"cpu":
			to = Vector2(120 if me.x > 320.0 else 520, 66)
			more.left = 4.6
		"elektrik":
			to = Vector2([130, 510, 320][(nth + _turns) % 3], randf_range(110, 220))
			more.left = 4.8
		"hortum":
			more.left = 6.5
		"yeniden":
			more.merge({"left": 7.0, "warn": 0.8}, true)
	# Disket'in dibinde açılmaz.
	if to.distance_to(me) < 96.0 and what not in ["tarama", "kilit"]:
		to = me + (to - me).normalized() * 110.0 if to != me else me + Vector2(110, 0)
	to = to.clamp(FIELD.position + Vector2(34, 34), FIELD.end - Vector2(34, 34))
	if from != Vector2.INF:
		more.merge({"from": from, "late": 0.0}, true)
	_window(what, to, more)


## Oyuncu ne kadar küçültürse küçültsün masaüstü boş kalmaz.
func _feed(delta: float) -> void:
	_feed_wait -= delta * (1.0 if wins.any(func(w: Dictionary) -> bool: return not w.mine) else 4.0)
	if lesson > 0 or move not in [Move.REST, Move.CAST] or _feed_wait > 0.0:
		return
	var foes := 0
	for w in wins:
		foes += int(not w.mine)
	if foes >= CROWD[page]:
		return
	_feed_wait = FEED[page] / pace()
	_window((FILL[page] as Array).pick_random(), at + (me - at).normalized() * 60.0 + Vector2(randf_range(-40, 40), randf_range(-20, 40)), {"left": 10.0, "warn": 0.8})


# KAPATILIYOR: ışık, ses ve zemin sırayla gider.
func _outage(delta: float) -> void:
	if page != 2 or lesson > 0:
		gone = ""
		return
	if gone != "":
		gone_left -= delta
		if gone_left <= 0.0:
			gone = ""
			_gone_wait = 5.0 - 2.0 * heat()
			play("gorev", 1.4)
		return
	_gone_wait -= delta
	if _gone_wait <= 0.0:
		gone = OUTAGES[_gone_at % 3]
		_gone_at += 1
		gone_left = 6.0
		_note(OUTAGE_WORDS[gone], RetroUI.ACCENT_RED)
		label.left = 2.0
		jolt(4.0, 0.25)
		play("boss_mavi", 0.7)


func _daze() -> void:
	casting = ""
	_daze_wait = 13.0
	_enter(Move.DAZE)
	jolt(4.0, 0.2)
	play("cit", 0.6)
	speak("sersem")


func _clear() -> void:
	wins.clear()
	waves.clear()
	backs.clear()
	bolts.clear()
	zaps.clear()
	slots = [{}, {}]
	locks = [0.0, 0.0]
	last_open = {}
	hover = {}
	chosen = -1
	drag = -1
	frozen = 0.0
	toast = {}
	snap_fx = 0.0
	gone = ""
	casting = ""


# ---------------------------------------------------------------- form arası ve son

func form_done() -> void:
	if move == Move.TURN:
		return
	_clear()
	shake = 0.0
	cracks = 0
	heal(2)
	_enter(Move.TURN)
	speak("form")
	play("ofke", 1.1)
	jolt(6.0, 0.4)


## Yönetici formunun sonundaki SONLANDIR düğmesi: bastıkça kaçar.
func kill_area() -> Rect2:
	return Rect2([Vector2(330, 236), Vector2(110, 250), Vector2(470, 74)][mini(cracks, 2)], Vector2(112, 30))


func _click_turn() -> void:
	if page != 1 or clock2 < 0.4 or not kill_area().grow(5.0).has_point(pad.aim):
		return
	fx.burst(kill_area().get_center(), RetroUI.ACCENT_RED, 18, 220.0)
	cracks += 1
	glint = 0.12
	jolt(6.0, 0.3)
	play("kirildi", 1.0)
	fx.word(at - Vector2(0, 40), ["YANIT VERMİYOR", "ÇATLADI", "KAPATILIYOR"][cracks - 1], RetroUI.ACCENT_AMBER, 15)


func _next_form() -> void:
	page += 1
	hp = max_hp * page_top()
	game.set_deep_page(id, page)
	_bag.clear()
	_levels.clear()
	_turns = 0
	_feed_wait = 1.0
	_gone_wait = 7.0
	shock = 1.0
	_enter(Move.OPEN)
	say(Soz.pick("basla", page), page == 2)
	fx.ring(at, RetroUI.ACCENT_RED, 180.0, 0.6)
	play("boss_ciglik", 1.0, 100, -3.0)
	game._music()


func dead() -> void:
	if move == Move.LAST or move == Move.DYING:
		return
	_clear()
	stage = 0
	_plead = 0
	_enter(Move.LAST)
	say(Soz.pick("son", page), false)
	play("cokus", 0.8)
	jolt(6.0, 0.5)


## Son sahne: 0 düğme, 1 Boss düğmenin arkasından gelir, 2 çubukta yalvarır, 3 düğmenin üstüne düşer.
func _last(delta: float) -> void:
	match stage:
		0:
			at = BUTTON + Vector2(0, -6)
			if clock2 > 24.0:
				_wake()
		1:
			if clock2 > 0.9:
				at = at.move_toward(me, (74.0 + 16.0 * clock2) * delta)
				if safe <= 0.0 and at.distance_to(me) < RADIUS + 6.0:
					# Son sahne öldürmez, geri iter.
					if hearts > 1:
						_struck("HEP AÇIK", at)
					else:
						safe = SAFE_TIME
						me = (me + (me - at).normalized() * 34.0).clamp(FIELD.position + Vector2(14, 14), FIELD.end - Vector2(14, 14))
						jolt(5.0, 0.25)
						play("vur")
						fx.burst(me, RetroUI.ACCENT_RED, 14, 180.0)
					at = BUTTON
			else:
				at = BUTTON + Vector2(0, -60.0 * ease(clampf(clock2 / 0.9, 0.0, 1.0), 0.3))
			if clock2 > 24.0:
				_shrink()
		2:
			if clock2 > 26.0:
				_drop()
		3:
			if clock2 > 0.55 and at != BUTTON:
				at = BUTTON
				jolt(9.0, 0.5)
				play("buyuk")
				play("kilit", 0.7)
				fx.ring(BUTTON, RetroUI.ACCENT_GREEN, 260.0, 0.7)
				fx.burst(BUTTON, RetroUI.ACCENT_GREEN, 30, 260.0)
			if clock2 > 1.2:
				_enter(Move.DYING)
				say(Soz.LINES[2].gece[0], false)
				play("don_biter", 0.5)


func _calm_slots(delta: float) -> void:
	for zap in zaps:
		zap.left -= delta
	zaps = zaps.filter(func(zap: Dictionary) -> bool: return zap.left > 0.0)
	if move != Move.LAST or stage != 2 or slots[0].is_empty():
		return
	slots[0].grow = minf(GROW_MOST, slots[0].grow + delta * 0.36)
	# Çubukta büyürken üç kere yalvarır.
	if clock2 > 0.3 + _plead * 3.2 and _plead < 3:
		say(Soz.LINES[2].yalvar[_plead], false)
		_plead += 1


func _wake() -> void:
	stage = 1
	clock2 = 0.0
	speech = {}
	glint = 0.15
	play("boss_ciglik", 1.2)
	jolt(8.0, 0.4)
	fx.ring(BUTTON, RetroUI.ACCENT_RED, 200.0, 0.5)
	fx.word(BUTTON - Vector2(0, 90), "BASMAAA!", RetroUI.ACCENT_RED, 22)


func _shrink() -> void:
	stage = 2
	clock2 = 0.0
	slots[0] = {"kind": "boss", "grow": 1.0, "age": 0.0, "home": at, "count": 1}
	zaps.append({"a": at, "b": slot_area(0).get_center(), "left": 0.3, "soft": true})
	fx.ring(at, RetroUI.SHIELD_BLUE, 90.0, 0.4)
	play("pencere", 0.7)


func _drop() -> void:
	stage = 3
	clock2 = 0.0
	slots[0] = {}
	at = BUTTON - Vector2(0, 150)
	play("pencere", 0.6)


func _click_last() -> void:
	if stage == 0 and clock2 > 1.6 and pad.aim.distance_to(BUTTON) < 74.0:
		_wake()
	elif stage == 1 and clock2 > 0.35 and pad.aim.distance_to(at) < 62.0:
		_shrink()


func _open_last() -> void:
	if stage != 2 or slots[0].is_empty():
		return
	if slots[0].grow < 2.0:
		_note("DAHA AĞIRLAŞSIN", RetroUI.ACCENT_AMBER)
	elif pad.aim.distance_to(BUTTON) > 84.0:
		_note("DÜĞMENİN ÜSTÜNDE AÇ", RetroUI.ACCENT_AMBER)
	else:
		_drop()


func finish_page() -> void:
	lesson = 0
	wins.clear()
	if move in [Move.OPEN, Move.LESSON]:
		_enter(Move.REST)
	hurt(max_hp)


# ---------------------------------------------------------------- robot

var _rest := 0.6
var _blink := 0.0
var _mind := {}


## Orta karar oyuncu: tehlikeli pencereyi küçültür, büyüyünce ikisini art arda Boss'un üstünde açar.
func bot(delta: float) -> void:
	_blink -= delta
	if _blink <= 0.0:
		_blink = randf_range(0.18, 0.4)
		pad.move = _flee()
		pad.dash = _risk(me) > 0.8 and _dash_wait <= 0.0 and randf() < 0.5
	_rest -= delta
	if move == Move.TURN:
		if page == 0:
			pad.aim = Vector2(320.0 + 120.0 * sin(clock2 * 16.0), 180)
		elif _rest <= 0.0:
			_rest = 0.6
			pad.aim = kill_area().get_center()
			pad.tap = true
		return
	if move == Move.LAST:
		if _rest <= 0.0:
			_rest = 0.8
			pad.aim = BUTTON if stage != 1 else at
			pad.tap = stage < 2
			pad.alt = stage == 2
		return
	if not _mind.is_empty():
		if _mind.act == "kucult" and (_mind.w.dead or _mind.w not in wins):
			_mind = {}
			return
		var to: Vector2 = _hand_on(_mind.w) if _mind.act == "kucult" else at
		pad.aim = pad.aim.move_toward(to, 900.0 * delta)
		if _rest <= 0.0 and pad.aim.distance_to(to) < 14.0:
			pad.tap = _mind.act == "kucult"
			pad.alt = _mind.act == "ac"
			_rest = randf_range(0.35, 0.8) if _mind.act == "kucult" or next_slot() < 0 else 0.25
			_mind = {}
		return
	if _rest > 0.0:
		return
	var ripe := 0
	var free := 0
	for i in SLOTS:
		free += int(slots[i].is_empty() and locks[i] <= 0.0)
		ripe += int(not slots[i].is_empty() and locks[i] <= 0.0 and slots[i].grow >= (2.5 if last_open.is_empty() else 1.4))
	if ripe >= (2 if free == 0 and last_open.is_empty() else 1) and (lesson == 0 or lesson == 3):
		_mind = {"act": "ac"}
		_rest = randf_range(0.15, 0.3)
		return
	var best := {}
	var least := INF
	for w in wins:
		if w.mine or w.late > 0.0 or w.age < 0.25:
			continue
		var far := (_hand_on(w) as Vector2).distance_to(me)
		if far < least:
			least = far
			best = w
	if best.is_empty() or free == 0 and not (least < 80.0 and randf() < 0.25) and best.kind != "mini":
		_rest = 0.12
		return
	_mind = {"act": "kucult", "w": best}
	_rest = randf_range(0.16, 0.36)


func _hand_on(w: Dictionary) -> Vector2:
	return area(w).get_center() if w.kind != "kapak" else Vector2(area(w).get_center().x, FIELD.position.y + 20.0)


func _risk(spot: Vector2) -> float:
	var sum := 0.0
	for w in wins:
		if w.mine or w.late > 0.0 or w.wait:
			continue
		var t := _in(w)
		match w.kind:
			"kapak":
				if t > -0.75 and t < 0.6 and Rect2(area(w).position, Vector2(FIELD.size.x * 0.5, FIELD.size.y)).grow(10.0).has_point(spot):
					sum += 1.4
			"kapat":
				if area(w).grow(8.0).has_point(spot):
					sum += 1.4
			"tarama":
				if t > -0.3 and absf(spot.y - w.get("hole", 180.0)) > 34.0:
					sum += clampf(1.6 - Vector2(spot.x - w.at.x - w.vel.x * 0.3, 0).length() / 46.0, 0.0, 1.5)
			"esneme":
				sum += clampf(1.8 - spot.distance_to(w.at) / 130.0, 0.0, 1.6)
			_:
				var half := area(w).size.length() * 0.36
				sum += clampf(1.8 - Geometry2D.get_closest_point_to_segment(spot, w.at, w.at + w.vel * 0.45).distance_to(spot) / (half + 14.0), 0.0, 1.6)
	for wave in waves:
		if wave.mine or wave.age < 0.0:
			continue
		match wave.kind:
			"duvar":
				if absf(spot.y - wave.gap) > wave.half - 6.0:
					var ahead: float = (spot.x - wave.x) * wave.way
					sum += clampf(1.4 - ahead / 90.0, 0.0, 1.3) if ahead > -12.0 else 0.0
			"halka":
				var ahead: float = spot.distance_to(wave.at) - wave.r
				var angle: float = (spot - wave.at).angle()
				if ahead > -10.0 and not (wave.gaps as Array).any(func(gap: float) -> bool: return absf(angle_difference(gap, angle)) < wave.half - 0.08):
					sum += clampf(1.4 - ahead / 70.0, 0.0, 1.3)
			"sutun":
				if (wave.area as Rect2).grow(8.0).has_point(spot):
					sum += 1.3
	return sum + clampf(1.0 - at.distance_to(spot) / 100.0, 0.0, 0.6)


func _flee() -> Vector2:
	var best := Vector2.ZERO
	var least := _risk(me) - 0.05
	for far: float in [36.0, 90.0]:
		for i in 8:
			var way := Vector2.from_angle(TAU * i / 8.0)
			var spot := me + way * far
			if not FIELD.grow(-14.0).has_point(spot):
				continue
			var risk := _risk(spot) + far * 0.001
			if risk < least:
				least = risk
				best = way
	return best


# ---------------------------------------------------------------- hızlı deneme (F2)

func demo(what: String) -> void:
	lesson = 0
	if ATTACKS.has(what):
		wins.clear()
		_bag.append(what)
		_enter(Move.REST)
	elif what == "bildirim":
		page = maxi(page, 1)
		hp = max_hp * page_top()
		wins.clear()
		_enter(Move.REST)
		slots = [{"kind": "kapak", "grow": 1.2, "age": 0.4, "home": Vector2(120, 150), "count": 1}, {"kind": "elektrik", "grow": 1.5, "age": 0.2, "home": Vector2(520, 150), "count": 1}]
		_open_toast()
		toast.left = 10.0
		toast.max_left = 10.0
		game._music()
	elif what == "snap":
		wins.clear()
		_enter(Move.REST)
		# Bir kere gösterir, sonra çubuğu doldurur: sen de dene.
		for turn in 2:
			slots = [{"kind": "kapak", "grow": 3.0, "age": 1.0, "home": Vector2(120, 150), "count": 1}, {"kind": "elektrik", "grow": 3.0, "age": 0.0, "home": Vector2(520, 150), "count": 1}]
			if turn == 0:
				_launch(0, Vector2(70, 190))
				_launch(1, Vector2(570, 190))
	elif what == "cift":
		wins.clear()
		_enter(Move.REST)
		slots = [{"kind": "kapak", "grow": 3.0, "age": 1.0, "home": Vector2(200, 120), "count": 1}, {"kind": "elektrik", "grow": 3.0, "age": 0.0, "home": Vector2(420, 160), "count": 1}]
	elif what == "son":
		page = 2
		_enter(Move.REST)
		hurt(max_hp)
