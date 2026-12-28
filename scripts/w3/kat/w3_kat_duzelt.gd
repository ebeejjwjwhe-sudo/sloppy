extends W3KatBoss
## 3. Boss, OTOMATİK DÜZELTME: konuşan sözlük, kelime fırlatır. Kelime neyse odur: TAŞ uçar, YILAN kovalar, SOPA döner.
## Ana mekanik HARF DEĞİŞTİR: kelimeye tıkla, cebindeki harflerden biri yerine otursun; çıkan yeni kelime senin olur (_fix). Düşen harf cebe girer (pocket).
## Kelime Boss'a gitmeden bir daha çevrilirse ZİNCİR olur (chain). İki kelime yan yana deyim olur (Sozluk.PAIRS). Editör senin kelimeni geri çevirir, sen de yine (rally).
## Üç form: 0 HOCA (kelime, cetvel, ödev), 1 KOCA EDİTÖR (kırmızı kalem, geri düzeltir), 2 SÖZLÜK ÇÖKTÜ (harf kusar, yarım kelime, Disket'i MİSKET yapar).
## Boss'un kelimesi eksilince yenisi hemen gelir (_feed), oyuncu onu fakirleştiremez. Son: SİSTEM DİSKETİ SİLER cümlesinin iki kelimesi yer değiştirir. Görünüş w3_duzelt_cizim.gd'dedir.

const Cizim := preload("res://scripts/w3/kat/w3_duzelt_cizim.gd")
const Soz := preload("res://scripts/w3/kat/w3_duzelt_soz.gd")
const Sozluk := preload("res://scripts/w3/kat/w3_duzelt_sozluk.gd")

const NAME := "OTOMATİK_DÜZELTME"
const HOW: Array[String] = ["Kelime fırlatan sözlük. Kelimeye tıkla, bir harfini değiştir, senin olsun."]
const FORMS: Array[String] = ["KİBAR HOCA", "KOCA EDİTÖR", "SÖZLÜK ÇÖKTÜ"]
const SHARES: Array[float] = [0.26, 0.33, 0.41]
const GIFT := "GELİR x1,5  -  CÜMLEN ODADA ASILI"
const LOST_WORDS := "SENİ SÖZLÜKTEN SİLDİ"
const SEEN := "boss_duzelt"
const PEEK := {"sheet": "duzelt_boss", "frame": 2, "frames": 1, "line": "Bunu mu demek istedin? Hayır, bunu demek istedin."}

enum Move { OPEN, LESSON, REST, CAST, DAZE, TURN, LAST, DYING }

const HEALTH := 1900.0
const FIELD := Rect2(8, 26, 624, 306)
const RADIUS := 46.0
const PACE := 148.0
const DASH := 430.0
const DASH_TIME := 0.18
const DASH_WAIT := 0.9
const DAZE_GAIN := 1.8

## Kelimenin üstüne gelince zaman yavaşlar; odak bitince durur.
const SLOW := 0.4
const FOCUS := 2.6
const POCKET := 4
## Senin kelimen bu kadar bekler: o arada bir harfi daha değişirse ZİNCİR.
const HOLD := 1.0
const CHAIN_GAIN := 0.5
const CHAIN_MOST := 4
const FRESH := 1.3
const STALE := 0.55
const PAIR_TIME := 6.0
## Editörle atışma bu kadar sürerse kalemi kırılır.
const RALLY := 3
## Kayıttaki kelime sayısı bu eşikleri geçince Boss'ta birer kalp.
const HEART_WORDS: Array[int] = [14, 28, 41]
const CROWD: Array[int] = [2, 3, 4]
const FEED: Array[float] = [1.9, 1.5, 1.2]

const POOLS: Array[Array] = [["dikte", "cetvel", "altcizgi", "odev"], ["kalem", "virgul", "yorum", "ikile", "unlem"], ["kus", "yarim", "sen", "cumle", "caps"]]
const EXTRAS: Array[Array] = [["altcizgi"], ["cetvel", "altcizgi", "dikte"], ["kalem", "virgul", "unlem", "kus"]]
const ATTACKS: Dictionary[String, Dictionary] = {
	"dikte": {"name": "DİKTE: YAZ BAKALIM", "tint": Color("ffd84a"), "time": 3.6},
	"cetvel": {"name": "CETVEL GELİYOR", "tint": Color("ffb13c"), "time": 3.0},
	"altcizgi": {"name": "ALTINI ÇİZDİ", "tint": Color("ff5a5a"), "time": 3.0},
	"odev": {"name": "ÖDEV YAĞIYOR", "tint": Color("6fb7ff"), "time": 3.4},
	"kalem": {"name": "ÜSTÜNÜ ÇİZİYOR", "tint": Color("ff5a5a"), "time": 3.0},
	"virgul": {"name": "VİRGÜL, GERİ DÖNER,", "tint": Color("ffd84a"), "time": 2.8},
	"yorum": {"name": "SANA YORUM BIRAKTI", "tint": Color("ffb13c"), "time": 2.8},
	"ikile": {"name": "İKİLEME: HER ŞEY ÇİFT ÇİFT", "tint": Color("c79aff"), "time": 3.0},
	"unlem": {"name": "BAĞIRIYOR!!!", "tint": Color("ff5a5a"), "time": 3.0},
	"kus": {"name": "HARF KUSUYOR", "tint": Color("8ff05a"), "time": 3.2},
	"yarim": {"name": "YARIM KELİME, YARIM CANAVAR", "tint": Color("ff6fae"), "time": 3.4},
	"sen": {"name": "SENİ DE DÜZELTTİ: MİSKET", "tint": Color("6fffe8"), "time": 3.4},
	"cumle": {"name": "BÜTÜN CÜMLE ÜSTÜNE YÜRÜYOR", "tint": Color("ff6fae"), "time": 4.0},
	"caps": {"name": "CAPS LOCK AÇIK KALDI", "tint": Color("ff5a5a"), "time": 3.2},
}

var move := Move.OPEN
var clock2 := 0.0
var at := Vector2(470, 135)
var goal := Vector2(470, 135)
var face := -1.0
var casting := ""
var me := Vector2(170, 230)
var look := Vector2.RIGHT
var walking := false
var focus := FOCUS
## Cepteki harfler ve seçili olan.
var pocket: Array[String] = ["K", "U", "B", "T"]
var chosen := 0
## Kelimeler: {id, word, at, vel, age, warn, left, kind, mine, chain, past, hole, big, wait, turn, z, late, goal, pen, rally, act, gain, opts}
var words: Array[Dictionary] = []
## Farenin altındaki seçim: {item, i, slot, to}
var hover := {}
## Mermiler: {kind (ates, virgul, harf), at, vel, age, size, letter, home}
var blobs: Array[Dictionary] = []
## Boss'a dönenler: {at, vel, age, power, letter, tint}
var backs: Array[Dictionary] = []
## Alanlar: {kind (cetvel, altcizgi, yorum, unlem), area, age, warn, stay, vel}
var zones: Array[Dictionary] = []
## Kırmızı kalem çizgileri: {a, b, age, warn}
var lines: Array[Dictionary] = []
## Yanında ateş edenler: {word, left, wait, age}
var pals: Array[Dictionary] = []
var shield := {}
## Disket'in adı düzeltilince: {left, vel}
var misket := {}
var cold := 0.0
## Form 3 CTRL+F arama çubuğu: {letter, pos, left, max_left}.
var search := {}
var _search_wait := 8.0
var _daze_time := 2.4
var yeast := false
## Son yapılan kelimeler: {word, left}
var made: Array[Dictionary] = []
var recent: Array[String] = []
## Form arasında yakasındaki harfler.
var plate := ""
## Son cümle ve seçilen kelimesi.
var cumle: Array[String] = ["SİSTEM", "DİSKETİ", "SİLER"]
var picked := -1
var solved := -1.0
var lesson := 0
var glint := 0.0
var shock := 0.0
var label := {}
var seen := {}
var drawn := {}
var _feed_wait := 1.0
var _heal_wait := 0.0
var _daze_wait := 6.0
var _gold_wait := 5.0
var _bag: Array[String] = []
var _levels := {}
var _turns := 0
var _dash_left := 0.0
var _dash_wait := 0.0
var _dash_way := Vector2.RIGHT
var _serial := 0
var _last: Array[String] = []
var _look: Cizim


func boss_id() -> String:
	return "duzelt"


func full_hp() -> float:
	return HEALTH


func power() -> float:
	return clampf(pow(strength(), 0.35), 0.8, 2.0)


func opened() -> void:
	for need in HEART_WORDS:
		most_hearts += int(game.progress.sozcuk.size() >= need)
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
		pocket = ["K", "U", "M", "P"]
		var item := _word("TAŞ", Vector2(330, 190), "dur")
		item.warn = 9999.0
	play("boss_ciglik", 1.5, 100, -8.0)
	say(Soz.pick("basla", page), page == 2)


func _enter(to: Move) -> void:
	move = to
	clock2 = 0.0


func speak(kind: String, sure := true) -> void:
	if sure or speech.is_empty() and randf() < 0.4:
		say(Soz.pick(kind, page), page == 2)


func banner() -> String:
	match lesson:
		1: return "TAŞ'IN PARLAYAN HARFİNE TIKLA"
		2: return "SENİN OLDU! GİTMEDEN BİR HARF DAHA: KUŞ YAP"
		3: return "DÜŞEN HARF CEBİNE GİRER. SAĞ TIK HARF SEÇER"
	if move == Move.TURN and clock2 > 0.5:
		return "YAKASINDAKİ 'H' HARFİNE TIKLA" if page == 0 else "YAKASINDAKİ HARFLERİ SÖK: %d" % plate.length()
	if move == Move.LAST and clock2 > 1.4 and solved < 0.0:
		return "CÜMLE YANLIŞ. İKİ KELİMENİN YERİNİ DEĞİŞTİR" if picked < 0 else "ŞİMDİ YERİNE GEÇECEK KELİMEYE TIKLA"
	return ""


func can_hurt() -> bool:
	return move in [Move.REST, Move.CAST, Move.DAZE] or (move == Move.LESSON and lesson == 3)


func calm() -> bool:
	return move in [Move.TURN, Move.LAST, Move.DYING]


## Çizim tabanı ister; bu kâğıt dönmez.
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
	_choose()
	_aim()
	var slowed := not hover.is_empty() and focus > 0.0 and lesson == 0 and not calm()
	focus = maxf(0.0, focus - delta) if slowed else minf(FOCUS, focus + 0.7 * delta)
	if pad.tap:
		_click()
	var slow := delta * (SLOW if slowed else 1.0)
	_walk(delta * (0.7 if slowed else 1.0))
	clock2 += slow
	for item in made:
		item.left -= slow
	made = made.filter(func(item: Dictionary) -> bool: return item.left > 0.0)
	_heal_wait -= slow
	_daze_wait -= slow
	_think(slow)
	_feed(slow)
	_move_words(slow)
	_move_blobs(slow)
	_move_backs(slow)
	_move_zones(slow)
	_move_lines(slow)
	_move_pals(slow)
	_move_search(slow)
	cold = maxf(0.0, cold - slow)


func _choose() -> void:
	if pad.digit >= 1 and pad.digit <= pocket.size():
		chosen = pad.digit - 1
		play("odak", 1.3)
	elif pad.alt:
		chosen = (chosen + 1) % pocket.size()
		play("odak", 1.3)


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
	var low := FIELD.position + Vector2(12, 14)
	var high := FIELD.end - Vector2(12, 12)
	if not misket.is_empty():
		# Misket: kayar, duvardan seker, Boss'a çarparsa vurur.
		misket.left -= delta
		misket.vel = ((misket.vel as Vector2) + way * 620.0 * delta).limit_length(300.0) * exp(-0.35 * delta)
		if _dash_left > 0.0:
			misket.vel = _dash_way * 330.0
		me += misket.vel * delta
		for axis in 2:
			if me[axis] < low[axis] and misket.vel[axis] < 0.0 or me[axis] > high[axis] and misket.vel[axis] > 0.0:
				misket.vel[axis] = -misket.vel[axis]
				play("top", 1.5, 80, -6.0)
		if me.distance_to(at) < RADIUS + 10.0 and (misket.vel as Vector2).dot(at - me) > 0.0:
			var impact := (misket.vel as Vector2).length()
			misket.vel = (me - at).normalized() * 260.0
			safe = maxf(safe, 0.4)
			_hit(impact * 0.04, "TOK!")
			play("tas", 1.4)
		if misket.left <= 0.0:
			_unmarble()
	elif _dash_left > 0.0:
		me += _dash_way * DASH * delta
	else:
		me += way * PACE * swift() * delta
	_dash_left -= delta
	me = me.clamp(low, high)
	if not shield.is_empty():
		shield.left -= delta
		if shield.left <= 0.0:
			shield = {}


func _unmarble() -> void:
	misket = {}
	fx.ring(me, RetroUI.ACCENT_GREEN, 40.0, 0.3)
	fx.word(me - Vector2(0, 30), "DİSKET!", RetroUI.ACCENT_GREEN, 12)
	play("al", 1.1)


# ---------------------------------------------------------------- harf değiştirmek

## Kelimenin i. harfinin ekrandaki karesi.
static func tile(item: Dictionary, i: int) -> Rect2:
	var wide: float = 15.0 * item.big
	var long := str(item.word).length()
	return Rect2(item.at + Vector2((i - long * 0.5) * wide, (24.0 * item.big) - item.z), Vector2(wide, 17.0 * item.big))


## Cepteki harflerle bu kelimeden ne çıkar: [{i, slot, to}]. Daha önce olduğu kelimeye dönemez.
func options(item: Dictionary) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	var text: String = item.word
	for i in text.length():
		if item.hole >= 0 and item.hole != i:
			continue
		for slot in pocket.size():
			var to := Sozluk.swap(text, i, pocket[slot])
			if (to != text or item.hole >= 0) and Sozluk.WORDS.has(to) and to not in item.past:
				list.append({"i": i, "slot": slot, "to": to})
	return list


## Fare bir kelimenin üstündeyse hangi harf değişecek: önce tıklanan harf, sonra seçili cep harfi.
func _aim() -> void:
	hover = {}
	var best := INF
	for item in words:
		item.opts = options(item) if item.late <= 0.0 and item.act == "" and (item.mine or item.age > 0.22 or item.kind == "dur") else [] as Array[Dictionary]
		if (item.opts as Array).is_empty():
			continue
		var body: Vector2 = item.at - Vector2(0, item.z)
		var near: float = pad.aim.distance_to(body) - 26.0 * item.big
		if not item.mine and item.kind == "dalga":
			for k in 3:
				near = minf(near, pad.aim.distance_to(body + Vector2(0, (k - 1) * 40.0)) - 24.0 * item.big)
		for i in str(item.word).length():
			near = minf(near, pad.aim.distance_to(tile(item, i).get_center()) - 13.0)
		if near > 12.0 or near >= best:
			continue
		best = near
		var pick := {}
		var least := INF
		for row: Dictionary in item.opts:
			var far := absf(tile(item, row.i).get_center().x - pad.aim.x) if pad.aim.y > body.y + 14.0 * item.big else 0.0
			var cost: float = floorf(far / 12.0) * 10.0 + (0.0 if row.slot == chosen else 1.0 + row.slot * 0.1)
			if cost < least:
				least = cost
				pick = row
		hover = {"item": item, "i": pick.i, "slot": pick.slot, "to": pick.to}


func _click() -> void:
	if move == Move.LAST:
		_click_sentence()
		return
	if move == Move.TURN:
		_click_plate()
		return
	if move == Move.DYING:
		return
	# Kendi adını düzelt.
	if not misket.is_empty() and pad.aim.distance_to(me - Vector2(0, 20)) < 34.0 and hover.is_empty():
		_unmarble()
		return
	for blob: Dictionary in blobs.duplicate():
		if blob.kind == "harf" and blob.age > 0.0 and (blob.at as Vector2).distance_to(pad.aim) < 17.0 and (hover.is_empty() or blob.at.distance_to(pad.aim) < 9.0):
			blobs.erase(blob)
			_take(blob.letter)
			fx.word(blob.at, "+" + str(blob.letter), RetroUI.ACCENT_GREEN, 12)
			play("al", 1.4, 40, -5.0)
			return
	if hover.is_empty():
		for item in words:
			if pad.aim.distance_to(item.at - Vector2(0, item.z - 10.0)) < 40.0 and item.act == "":
				label = {"text": "CEBİNDE UYAN HARF YOK", "tint": RetroUI.ACCENT_RED, "left": 0.8}
				play("ret", 1.2, 200)
				return
		return
	_fix(hover.item, hover.i, hover.slot)


## Cep doluysa en eski harf yerini verir ve Boss'a uçar.
func _take(letter: String) -> void:
	var slot := (chosen + 1) % pocket.size()
	_send(me, 3.0, pocket[slot], RetroUI.ACCENT_AMBER)
	pocket[slot] = letter


func gain_of(word: String) -> float:
	return STALE if word in recent.slice(0, 4) else (1.0 if drawn.has(word) else FRESH)


func _fix(item: Dictionary, i: int, slot: int) -> void:
	var was: String = item.word
	var to := Sozluk.swap(was, i, pocket[slot])
	pocket[slot] = was[i] if item.hole < 0 else _useful()
	if item.hole < 0:
		(item.past as Array).append(was)
	var again: bool = item.mine or item.rally > 0
	var mark: Vector2 = item.at - Vector2(0, item.z)
	item.chain = mini(CHAIN_MOST, item.chain + int(again))
	item.gain = gain_of(to) * (2.0 if yeast else 1.0) * item.big
	var doubled := yeast
	yeast = false
	item.merge({"word": to, "hole": -1, "mine": true, "age": 0.0, "pen": 0.0, "turn": 0.0, "at": mark, "z": 0.0, "vel": Vector2.ZERO}, true)
	drawn[to] = int(drawn.get(to, 0)) + 1
	feat()
	recent.push_front(to)
	recent.resize(mini(recent.size(), 6))
	var first: bool = to not in game.progress.sozcuk
	if first:
		game.progress.sozcuk.append(to)
	var help := Sozluk.HELP[Sozluk.WORDS[to].good]
	var extra := ""
	if item.chain > 0:
		extra = "  ZİNCİR x%d" % (item.chain + 1)
	elif item.gain < 1.0:
		extra = "  TEKRAR: ZAYIF"
	elif doubled:
		extra = "  MAYALI x2"
	elif first:
		extra = "  YENİ KELİME"
	label = {"text": "%s > %s%s" % [was if item.big < 1.5 else was + "!", to, extra], "tint": help.tint, "left": 1.4}
	fx.burst(mark, help.tint, 12, 170.0)
	fx.ring(mark, help.tint, 34.0 + 12.0 * item.chain, 0.25)
	play("cirt", 1.0 + 0.12 * item.chain, 40)
	if lesson == 0:
		speak("duzeldi", false)
		_feed_wait = minf(_feed_wait, 0.45)
		_pair(to, mark)
		_check_search(to, mark)
		_pen_at(item)
	elif lesson == 1:
		lesson = 2
		if pocket.all(func(letter: String) -> bool: return Sozluk.swap("KAŞ", 1, letter) != "KUŞ"):
			pocket[slot] = "U"
	elif lesson == 2:
		lesson = 3
		clock2 = 0.0


# Altı saniyede yapılan iki kelime deyim olur.
func _pair(word: String, mark: Vector2) -> void:
	for old in made:
		var row := Sozluk.pair(old.word, word)
		if row.is_empty():
			continue
		made.clear()
		seen["deyim:" + row.name] = true
		label = {"text": "DEYİM: %s!" % row.name, "tint": RetroUI.ACCENT_AMBER, "left": 2.0}
		fx.word(mark - Vector2(0, 34), row.name + "!", RetroUI.ACCENT_AMBER, 15)
		play("karisim", 1.2)
		for n in 8:
			_send(mark, 4.0, "", RetroUI.ACCENT_AMBER)
		var wiped_lines := lines.size()
		lines.clear()
		fx.ring(mark, RetroUI.ACCENT_AMBER, 220.0, 0.42)
		if wiped_lines > 0:
			fx.word(mark - Vector2(0, 52), "ÇİZGİLER SİLİNDİ!", RetroUI.ACCENT_GREEN, 12)
		_deed(row.act, word, mark, 1.0)
		speak("deyim", false)
		return
	made.append({"word": word, "left": PAIR_TIME})


# Editör senin kelimene kalemiyle uzanır.
func _pen_at(item: Dictionary) -> void:
	if page == 0 or move == Move.DAZE or item.rally > RALLY:
		return
	if randf() < ([0.0, 0.5, 0.3][page] as float) + 0.2 * float(item.rally > 0):
		item.pen = 0.95


# Kalem yetişti: kelime yine onun olur ve sana döner.
func _undo(item: Dictionary) -> void:
	item.rally += 1
	seen["duello %d" % item.rally] = true
	var turns := Sozluk.turns(item.word).filter(func(row: Dictionary) -> bool: return row.to not in item.past and row.to != "CAN")
	if item.rally > RALLY:
		item.pen = 0.0
		fx.word(at - Vector2(0, 60), "KALEMİ KIRILDI!", RetroUI.ACCENT_GREEN, 15)
		play("kirildi", 0.8)
		_daze()
		return
	if turns.is_empty():
		# Dönecek kelime yoksa eskilerinden birine döner.
		turns = Sozluk.turns(item.word)
		(item.past as Array).clear()
	var row: Dictionary = turns.pick_random()
	(item.past as Array).append(item.word)
	item.merge({"word": row.to, "mine": false, "age": 0.0, "pen": 0.0, "kind": "at", "warn": 0.55, "left": 4.0, "goal": item.at}, true)
	fx.burst(item.at, RetroUI.ACCENT_RED, 12, 160.0)
	fx.word(item.at - Vector2(0, 26), "DÜZELTTİM", RetroUI.ACCENT_RED, 11)
	play("cirt", 0.7)
	speak("geri", false)


# ---------------------------------------------------------------- kelimeler

func _word(text: String, from: Vector2, kind := "", more := {}) -> Dictionary:
	_serial += 1
	var item := {
		"id": _serial, "word": text, "at": from, "vel": Vector2.ZERO, "age": 0.0, "warn": 0.95, "left": 5.0, "kind": kind if kind != "" else str(Sozluk.WORDS[text].bad), "mine": false, "chain": 0, "past": [],
		"hole": -1, "big": 1.0, "wait": 0.0, "turn": 0.0, "z": 0.0, "late": 0.0, "goal": me, "pen": 0.0, "rally": 0, "act": "", "gain": 1.0, "opts": [] as Array[Dictionary], "way": 1.0, "down": false,
	}
	item.merge(more, true)
	match item.kind:
		"dus":
			item.warn = 1.35
			item.left = 1.4
		"dalga":
			item.way = 1.0 if me.x > 320.0 else -1.0
			item.at = Vector2(FIELD.position.x - 20.0 if item.way > 0.0 else FIELD.end.x + 20.0, me.y)
			item.goal = item.at
			item.left = 7.0
		"kur", "tuzak", "don":
			var spot := me + Vector2.from_angle(randf() * TAU) * randf_range(95.0, 150.0)
			item.goal = spot.clamp(FIELD.position + Vector2(50, 40), FIELD.end - Vector2(50, 54))
			item.left = 5.5
			item.wait = 0.4
		"kovala", "at":
			# Önce Boss'un önüne çıkar, okunsun; sonra gelir.
			item.left = 6.5
			if item.at.distance_to(at) < 60.0:
				var way := (me - at).normalized().rotated(randf_range(-0.9, 0.9))
				item.goal = (at + way * randf_range(105.0, 140.0)).clamp(FIELD.position + Vector2(40, 34), FIELD.end - Vector2(40, 56))
			else:
				item.goal = item.at
	words.append(item)
	return item


## Boss'un sıradaki kelimesi: cepteki harflerden biri hep uyar.
func _pick(kinds: Array = []) -> String:
	var fit: Array[String] = []
	var rest: Array[String] = []
	var all_fit: Array[String] = []
	var all_rest: Array[String] = []
	for text: String in Sozluk.WORDS:
		if text == "CAN" or not kinds.is_empty() and Sozluk.WORDS[text].bad not in kinds:
			continue
		var ok := Sozluk.turns(text).any(func(row: Dictionary) -> bool: return row.letter in pocket)
		all_rest.append(text)
		if ok:
			all_fit.append(text)
		if text in _last:
			continue
		rest.append(text)
		if ok:
			fit.append(text)
	if rest.is_empty():
		# Bu türün hepsi az önce geldi.
		_last.clear()
		fit = all_fit
		rest = all_rest
	if rest.is_empty():
		for text: String in Sozluk.WORDS:
			if text != "CAN":
				rest.append(text)
	# Deyimin ilk kelimesi kurulduysa ikinciye dönen kelimeyi önceliklendir.
	if not made.is_empty() and randf() < 0.72:
		var first_w: String = made[-1].word
		var want_w := ""
		for row in Sozluk.PAIRS:
			if first_w == row.a:
				want_w = row.b
				break
			elif first_w == row.b:
				want_w = row.a
				break
		if want_w != "":
			var pair_fit: Array[String] = []
			for text: String in rest:
				if Sozluk.turns(text).any(func(r: Dictionary) -> bool: return r.to == want_w and r.letter in pocket):
					pair_fit.append(text)
			if not pair_fit.is_empty():
				var picked_pair: String = pair_fit.pick_random()
				_last.push_front(picked_pair)
				_last.resize(mini(_last.size(), 5))
				return picked_pair
	var text: String = (fit if not fit.is_empty() else rest).pick_random()
	_last.push_front(text)
	_last.resize(mini(_last.size(), 5))
	return text


## Ekrandaki kelimelerden birine uyan bir harf (boşa düşen cep için).
func _useful() -> String:
	var list: Array[String] = []
	for item in words:
		if item.hole < 0 and item.act == "":
			for row in Sozluk.turns(item.word):
				if row.letter not in pocket:
					list.append(row.letter)
	return list.pick_random() if not list.is_empty() else Sozluk.LETTERS[randi() % Sozluk.LETTERS.length()]


# Kelime akışı hiç durmaz: bozulanın yerine yenisi gelir. Arada bir altın harf düşer.
func _feed(delta: float) -> void:
	if not move in [Move.REST, Move.CAST, Move.DAZE]:
		return
	_feed_wait -= delta * pace()
	_gold_wait -= delta
	if _gold_wait <= 0.0:
		_gold_wait = 7.0
		_blob("harf", Vector2(randf_range(60, 580), FIELD.position.y + 4.0), Vector2(0, 42), 0.0, _useful(), true)
	var foes := words.filter(func(item: Dictionary) -> bool: return not item.mine).size()
	if _feed_wait > 0.0 or foes >= CROWD[page] + int(heat() > 0.6) or move == Move.DAZE and foes >= 2:
		return
	_feed_wait = FEED[page]
	var kinds: Array = [["at", "kovala", "tuzak", "dus"], ["at", "kovala", "kur", "don", "dalga", "dus"], []][page]
	_word(_pick(kinds), _mouth())
	play("firlat", randf_range(0.9, 1.2), 60, -4.0)


func _mouth() -> Vector2:
	return at + Vector2(randf_range(-20, 20), 26)


func _move_words(delta: float) -> void:
	for item: Dictionary in words.duplicate():
		if item.late > 0.0:
			item.late -= delta
			if item.late > 0.0:
				continue
			play("firlat", randf_range(0.9, 1.2), 60, -4.0)
		if item.mine:
			_move_mine(item, delta)
			continue
		if cold > 0.0:
			continue
		var before: float = item.age
		item.age += delta
		var hot: bool = item.age > item.warn
		var started: bool = hot and before <= item.warn
		if hot:
			item.left -= delta
		match item.kind:
			"at":
				if not hot:
					item.at = (item.at as Vector2).lerp(item.goal, 1.0 - exp(-7.0 * delta))
				elif started:
					item.vel = (me - item.at).normalized() * (190.0 + 22.0 * fury() + 35.0 * item.rally)
				item.at += item.vel * delta
				if not FIELD.grow(36.0).has_point(item.at):
					item.left = 0.0
			"yuru":
				item.at += item.vel * delta
				if not FIELD.grow(70.0).has_point(item.at):
					item.left = 0.0
			"kovala":
				if not hot:
					item.at = (item.at as Vector2).lerp(item.goal, 1.0 - exp(-7.0 * delta))
				else:
					item.vel = (item.vel as Vector2).lerp((me - item.at).normalized() * (82.0 + 9.0 * fury()), 1.0 - exp(-2.2 * delta))
				item.at += item.vel * delta
			"dus":
				if not hot:
					if item.age < item.warn - 0.45:
						item.goal = (item.goal as Vector2).move_toward(me, 170.0 * delta)
					var part: float = item.age / item.warn
					item.at = (item.at as Vector2).lerp(item.goal, clampf(part * part, 0.0, 1.0))
					item.z = 210.0 * sin(PI * clampf(0.25 + 0.75 * part, 0.0, 1.0))
				elif started:
					item.at = item.goal
					item.z = 0.0
					item.down = true
					play("tas", 0.7)
					jolt(3.0 * item.big, 0.15)
					fx.ring(item.at, RetroUI.ACCENT_RED, 36.0 * item.big, 0.25)
			"dalga":
				item.at = Vector2(item.at.x + item.way * (128.0 + 12.0 * page) * delta, item.goal.y + 22.0 * sin(item.age * 2.6))
				if absf(item.at.x - 320.0) > 350.0:
					item.left = 0.0
			"kur", "tuzak", "don":
				if not hot:
					item.at = (item.at as Vector2).lerp(item.goal, 1.0 - exp(-5.0 * delta))
				item.wait -= delta
				if item.kind == "don" and hot:
					item.turn += 2.3 * delta
				if item.kind == "kur" and hot and item.wait <= 0.0:
					item.wait = 1.35
					_blob("ates", item.at, (me - item.at).normalized() * 130.0)
					play("pit", 0.8, 60, -4.0)
		if _bites(item, hot):
			_struck(item.word, item.at)
		if item.left <= 0.0 and item.kind != "dur":
			words.erase(item)
			if FIELD.has_point(item.at):
				fx.burst(item.at, RetroUI.TEXT_DIM, 7, 90.0)


## Dönen kelimenin kolu.
static func arm(item: Dictionary) -> PackedVector2Array:
	var way := Vector2.from_angle(item.turn) * 88.0 * float(item.big)
	return PackedVector2Array([item.at - way, item.at + way])


func _bites(item: Dictionary, hot: bool) -> bool:
	var gap := me.distance_to(item.at)
	match item.kind:
		"dus":
			return hot and item.age < item.warn + 0.12 and gap < 27.0 * item.big
		"dalga":
			return absf(me.x - item.at.x) < 19.0 and absf(me.y - item.at.y) < 58.0
		"don":
			var ends := arm(item)
			return hot and Geometry2D.get_closest_point_to_segment(me, ends[0], ends[1]).distance_to(me) < 10.0
		"kur":
			return hot and gap < 17.0
		"dur":
			return false
	return hot and gap < 19.0 * item.big


# Senin kelimen: önce bekler (zincir payı), sonra işini yapar.
func _move_mine(item: Dictionary, delta: float) -> void:
	item.age += delta
	if item.act == "uc":
		var to: Vector2 = at - item.at
		item.vel = (item.vel as Vector2).lerp(to.normalized() * minf(760.0, 200.0 + 900.0 * item.age), 1.0 - exp(-9.0 * delta))
		item.at += item.vel * delta
		if to.length() < RADIUS * 0.8 or item.age > 3.0:
			words.erase(item)
			_land(item)
		return
	if lesson == 2:
		return
	item.at += Vector2(0, -7.0) * delta
	if item.pen > 0.0:
		item.pen -= delta
		if item.pen <= 0.0:
			_undo(item)
		return
	if item.age > HOLD:
		_act(item)


func _act(item: Dictionary) -> void:
	var good: String = Sozluk.WORDS[item.word].good
	item.age = 0.0
	if good in ["vur", "buyut", "zar"] or good == "can" and _heal_wait > 0.0 or good == "sersem" and _daze_wait > 0.0:
		item.act = "uc"
		play("ileri", 1.2 + 0.1 * item.chain, 60, -4.0)
		return
	words.erase(item)
	_hit(_force(item), "")
	_deed(good, item.word, item.at, _force(item) / Sozluk.WORDS[item.word].power)


func _force(item: Dictionary) -> float:
	return Sozluk.WORDS[item.word].power * item.gain * (1.0 + CHAIN_GAIN * item.chain)


# Boss'a çarptı.
func _land(item: Dictionary) -> void:
	var good: String = Sozluk.WORDS[item.word].good
	var amount := _force(item)
	var text := ""
	if good == "zar":
		var roll := randi_range(1, 6)
		amount *= roll
		text = "ZAR: %d!" % roll
	elif good == "buyut":
		yeast = true
		fx.word(me - Vector2(0, 34), "SONRAKİ x2", Sozluk.HELP.buyut.tint, 11)
	fx.burst(at, Sozluk.HELP[good].tint, 14, 210.0)
	_hit(amount, text)


## Kelimenin işi. scale: gücü (zincir ve tazelik).
func _deed(good: String, word: String, from: Vector2, scale_by: float) -> void:
	seen["is:" + good] = true
	match good:
		"siper":
			shield = {"left": 9.0 + 2.0 * scale_by, "word": word}
			fx.ring(me, Sozluk.HELP.siper.tint, 46.0, 0.3)
			play("siper")
		"can":
			_heal_wait = 14.0
			heal(1)
			fx.word(me - Vector2(0, 30), "+1 KALP", RetroUI.ACCENT_GREEN, 13)
		"dondur":
			cold = 1.8 + 0.8 * minf(2.0, scale_by)
			play("don")
			fx.ring(from, Sozluk.HELP.dondur.tint, 260.0, 0.5)
		"sil", "cek":
			var count := 0
			for blob: Dictionary in blobs.duplicate():
				if blob.kind != "harf" or not blob.home:
					blobs.erase(blob)
					_send(blob.at, 3.0 * scale_by, blob.letter, Sozluk.HELP[good].tint)
					count += 1
			if good == "cek":
				# Kazan yakındaki düşman kelimeyi de yutar.
				for item: Dictionary in words.duplicate():
					if not item.mine and item.late <= 0.0 and (item.at as Vector2).distance_to(from) < 170.0:
						words.erase(item)
						_send(item.at, 9.0 * scale_by, item.word[0], Sozluk.HELP.cek.tint)
						count += 1
			fx.ring(from, Sozluk.HELP[good].tint, 200.0, 0.45)
			play("gol_dalis", 1.3)
			if count > 0:
				fx.word(from, "%d GERİ" % count, Sozluk.HELP[good].tint, 12)
		"yavru":
			pals.append({"word": word, "left": 7.0 + 2.0 * scale_by, "wait": 0.3, "age": randf() * TAU})
			if pals.size() > 3:
				pals.pop_front()
			play("pit", 0.7)
		"sersem":
			if can_hurt():
				_daze()


func _hit(amount: float, word: String, small := false) -> void:
	if not can_hurt():
		return
	amount *= power() * (DAZE_GAIN if move == Move.DAZE else 1.0)
	glint = 0.08
	fx.word(at + Vector2(randf_range(-22, 22), -50), word if not word.is_empty() else str(roundi(amount)), RetroUI.ACCENT_AMBER if amount > 14.0 else RetroUI.TEXT_LIGHT, 9 if small else 11 + int(clampf(amount / 8.0, 0.0, 6.0)))
	if not small:
		jolt(2.0, 0.1)
	play("basyapit_darbe", randf_range(1.05, 1.25), 90)
	hurt(amount)


func _send(from: Vector2, amount: float, letter: String, tint: Color) -> void:
	backs.append({"at": from, "vel": Vector2.from_angle(randf() * TAU) * 110.0, "age": 0.0, "power": amount, "letter": letter, "tint": tint})


func _move_backs(delta: float) -> void:
	for item: Dictionary in backs.duplicate():
		item.age += delta
		if item.age > 0.16:
			item.vel = (item.vel as Vector2).lerp((at - item.at).normalized() * minf(700.0, 220.0 + 640.0 * item.age), 1.0 - exp(-10.0 * delta))
		item.at += item.vel * delta
		if item.age > 0.16 and (item.at as Vector2).distance_to(at) < 28.0 or item.age > 3.0:
			backs.erase(item)
			_hit(item.power, "", item.power < 5.0)


func _move_pals(delta: float) -> void:
	for i in range(pals.size() - 1, -1, -1):
		var pal := pals[i]
		pal.left -= delta
		pal.age += delta
		pal.wait -= delta
		if pal.wait <= 0.0:
			pal.wait = 0.75
			_send(pal_at(i), 2.4, "", Sozluk.HELP.yavru.tint)
			play("pit", 1.5, 60, -7.0)
		if pal.left <= 0.0:
			pals.remove_at(i)


func pal_at(i: int) -> Vector2:
	return me + Vector2.from_angle(pals[i].age * 1.6 + i * TAU / 3.0) * Vector2(42, 30)


# ---------------------------------------------------------------- mermiler ve alanlar

## home: altın harf; vurmaz, cebe girer.
func _blob(kind: String, from: Vector2, vel: Vector2, late := 0.0, letter := "", home := false) -> void:
	blobs.append({"kind": kind, "at": from, "vel": vel, "age": -late, "size": 9.0 if kind == "harf" else 6.5, "letter": letter, "home": home, "turned": false})


func _move_blobs(delta: float) -> void:
	for blob: Dictionary in blobs.duplicate():
		if cold > 0.0 and not blob.home:
			continue
		blob.age += delta
		if blob.age < 0.0:
			continue
		if blob.kind == "virgul":
			# Virgül döner gelir.
			if blob.age > 0.85 and not blob.turned:
				blob.turned = true
				blob.vel = (me - blob.at).normalized() * 175.0
				play("cit", 1.3, 80, -6.0)
		blob.at += blob.vel * delta
		if not FIELD.grow(16.0).has_point(blob.at):
			blobs.erase(blob)
		elif (blob.at as Vector2).distance_to(me) < blob.size + 5.0:
			blobs.erase(blob)
			if blob.home:
				_take(blob.letter)
				fx.word(me - Vector2(0, 28), "+" + str(blob.letter), RetroUI.ACCENT_GREEN, 12)
				play("al", 1.4, 40, -5.0)
			else:
				_struck(blob.kind, blob.at)


func _zone(kind: String, area: Rect2, warn: float, stay: float, late := 0.0, vel := Vector2.ZERO) -> void:
	zones.append({"kind": kind, "area": area, "age": -late, "warn": warn, "stay": stay, "vel": vel})


func _move_zones(delta: float) -> void:
	if cold > 0.0:
		return
	for zone: Dictionary in zones.duplicate():
		var before: float = zone.age
		zone.age += delta
		if zone.age < 0.0:
			continue
		if zone.kind == "yorum" and zone.age < zone.warn - 0.5:
			var middle: Vector2 = (zone.area as Rect2).get_center().move_toward(me, 175.0 * delta)
			zone.area = Rect2(middle - zone.area.size * 0.5, zone.area.size)
		if zone.age < zone.warn:
			continue
		if before < zone.warn:
			play({"cetvel": "cetvel", "altcizgi": "basyapit_firca", "yorum": "tokat", "unlem": "tas"}[zone.kind], 0.9, 60)
			jolt(3.0, 0.15)
		zone.area = Rect2(zone.area.position + zone.vel * delta, zone.area.size)
		if zone.age > zone.warn + zone.stay:
			zones.erase(zone)
		elif (zone.area as Rect2).grow(-3.0).has_point(me):
			_struck(zone.kind, zone.area.get_center())


func _move_lines(delta: float) -> void:
	if cold > 0.0:
		return
	for row: Dictionary in lines.duplicate():
		var before: float = row.age
		row.age += delta
		if before < 0.0 and row.age >= 0.0:
			# Her çizgi o anki yerine nişan alır.
			var off: Vector2 = me - (row.a + row.b) * 0.5
			row.a += off
			row.b += off
		if row.age < row.warn:
			continue
		if before < row.warn:
			play("basyapit_firca", 1.2, 60)
		if row.age > row.warn + 0.3:
			lines.erase(row)
		elif Geometry2D.get_closest_point_to_segment(me, row.a, row.b).distance_to(me) < 11.0:
			_struck("kalem", (row.a + row.b) * 0.5)


func _struck(who: String, from: Vector2) -> void:
	if safe > 0.0 or calm() or lesson > 0:
		return
	if not shield.is_empty():
		var word: String = shield.word
		shield = {}
		safe = 0.9
		fx.ring(me, Sozluk.HELP.siper.tint, 60.0, 0.3)
		fx.word(me - Vector2(0, 28), word + " KORUDU", Sozluk.HELP.siper.tint, 11)
		for i in 3:
			_send(me, 4.0, "", Sozluk.HELP.siper.tint)
		play("siper", 0.8)
		return
	if bite(who):
		me = (me + (me - from).normalized() * 16.0).clamp(FIELD.position + Vector2(12, 14), FIELD.end - Vector2(12, 12))
		fx.burst(me, RetroUI.ACCENT_RED, 14, 180.0)
		shock = 0.5
		speak("vurdu", false)


# ---------------------------------------------------------------- Boss'un aklı

func pace() -> float:
	return 1.0 + 0.1 * fury()


func _think(delta: float) -> void:
	face = -1.0 if me.x < at.x else 1.0
	match move:
		Move.OPEN:
			_float(delta)
			if clock2 > 1.4:
				_enter(Move.REST)
		Move.LESSON:
			_float(delta)
			if lesson == 3 and clock2 > 3.4:
				lesson = 0
				if SEEN not in game.progress.seen:
					game.progress.seen.append(SEEN)
				_enter(Move.REST)
		Move.REST:
			_float(delta)
			if clock2 * pace() > (1.5 if page < 2 else 1.0):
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
			if clock2 > _daze_time:
				_enter(Move.REST)
		Move.TURN:
			at = at.lerp(Vector2(320, 150), 1.0 - exp(-4.0 * delta))
			if clock2 > 14.0:
				plate = "KOCA" if page == 0 else ""
				_next_form()
		Move.LAST:
			at = at.lerp(Vector2(320, 104), 1.0 - exp(-3.0 * delta))
			if solved >= 0.0:
				solved += delta
				if solved > 1.5:
					_enter(Move.DYING)
					play("silgi", 0.7)
			elif clock2 > 40.0:
				_swap_sentence()
		Move.DYING:
			if clock2 > 4.0:
				clock2 = -1000.0
				won()


func _float(delta: float) -> void:
	if at.distance_to(goal) < 8.0 or goal.distance_to(me) < 130.0:
		for i in 6:
			goal = Vector2(randf_range(90, 550), randf_range(118, 200))
			if goal.distance_to(me) > 170.0:
				break
	at = at.move_toward(goal, (46.0 + 18.0 * fury()) * delta)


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
	if randf() < (heat() - 0.35) * 0.9 + 0.25 * float(page == 2):
		_cast((EXTRAS[page] as Array).pick_random(), 1.1)
	speak("saldiri", false)


## late: ne kadar gecikmeli. Aynı saldırı her gelişinde bir basamak zorlaşır (0-2).
func _cast(what: String, late := 0.0) -> void:
	var level := mini(2, int(_levels.get(what, 0)))
	_levels[what] = level + 1
	seen[what] = true
	match what:
		"dikte":
			for i in 3 + level:
				_word(_pick(["at"]), Vector2(110.0 + 105.0 * i, 70.0), "at", {"late": late + 0.05 + i * 0.6})
		"cetvel":
			for i in 2 + level:
				var y := clampf(me.y - 27.0 if i == 0 else FIELD.position.y + randf() * (FIELD.size.y - 54.0), FIELD.position.y, FIELD.end.y - 54.0)
				_zone("cetvel", Rect2(FIELD.position.x, y, FIELD.size.x, 54.0), 1.15, 0.22, late + i * 0.7)
		"altcizgi":
			for i in 2 + level:
				var way := 1.0 if (i + _turns) % 2 == 0 else -1.0
				var y := clampf(me.y - 8.0 + [0, 60, -60, 30][i % 4], FIELD.position.y + 6.0, FIELD.end.y - 22.0)
				_zone("altcizgi", Rect2(FIELD.position.x - 150.0 if way > 0.0 else FIELD.end.x, y, 150.0, 16.0), 0.8, 3.4, late + i * 0.55, Vector2(way * 230.0, 0))
		"odev":
			for i in 3 + level:
				_word(_pick(["dus"]), _mouth(), "dus", {"late": late + 0.05 + i * 0.6})
		"kalem":
			for i in 3 + level:
				var way := Vector2.from_angle(randf_range(-0.5, 0.5) + (PI * 0.5 if i % 2 == 1 else 0.0)) * 760.0
				lines.append({"a": me - way, "b": me + way, "age": -late - i * 0.5, "warn": 0.95})
		"virgul":
			for i in 6 + 2 * level:
				_blob("virgul", at, Vector2.from_angle((me - at).angle() + (i - 2.5 - level) * 0.32) * 165.0, late + 0.35 + i * 0.05)
		"yorum":
			for i in 1 + level:
				_zone("yorum", Rect2(at - Vector2(50, 40), Vector2(100, 80)), 1.7, 0.3, late + i * 0.7)
		"ikile":
			var twins := words.filter(func(item: Dictionary) -> bool: return not item.mine and item.kind != "dur")
			while twins.size() < 1 + level:
				twins.append(_word(_pick(["at", "kovala"]), _mouth()))
			for i in mini(3, twins.size()):
				var item: Dictionary = twins[i]
				var spot: Vector2 = ((item.at as Vector2) + Vector2(34, -20)).clamp(FIELD.position + Vector2(36, 32), FIELD.end - Vector2(36, 48))
				_word(item.word, spot, item.kind if item.kind != "dalga" else "at", {"late": late + 0.35})
		"unlem":
			var wide := FIELD.size.x / 10.0
			for wave in 1 + int(level > 0):
				var dry := clampi(int((me.x - FIELD.position.x) / wide) + [-2, 2].pick_random(), 0, 8)
				for i in 10:
					if i != dry and i != dry + 1:
						_zone("unlem", Rect2(FIELD.position.x + wide * i, FIELD.position.y, wide, FIELD.size.y), 1.25 + 0.03 * i, 0.4, late + wave * 1.6)
		"kus":
			for wave in 3 + level:
				var lean := randf() * TAU
				for i in 9:
					_blob("harf", at + Vector2(0, 24), Vector2.from_angle(lean + TAU * i / 9.0) * (92.0 + 8.0 * wave), late + 0.4 + wave * 0.65, Sozluk.LETTERS[randi() % Sozluk.LETTERS.length()])
		"yarim":
			for i in 3 + level:
				var text := _pick()
				var fits := Sozluk.turns(text).filter(func(row: Dictionary) -> bool: return row.letter in pocket)
				_word(text, _mouth(), ["kovala", "at"][i % 2], {"late": late + 0.05 + i * 0.55, "hole": fits[0].i if not fits.is_empty() else randi() % text.length()})
		"sen":
			misket = {"left": 9.0 + level, "vel": look * 120.0}
			fx.burst(me, Color("6fffe8"), 22, 200.0)
			play("sihir", 0.8)
		"cumle":
			for i in 5:
				_word(_pick(), Vector2(72.0 + 124.0 * i, FIELD.position.y - 20.0), "yuru", {"late": late + 0.05 + 0.1 * i, "vel": Vector2(0, 62.0 + 8.0 * level), "warn": 0.1, "left": 12.0})
		"caps":
			for i in 1 + int(level == 2):
				_word(_pick(["dus", "kovala", "at"]), _mouth(), "", {"late": late + 0.05 + i * 1.2, "big": 2.0})


func _daze(duration := 2.4) -> void:
	casting = ""
	_daze_time = duration
	_daze_wait = 15.0
	_enter(Move.DAZE)
	jolt(4.0, 0.2)
	play("cit", 0.6)
	speak("sersem")


func _move_search(delta: float) -> void:
	if page < 2 or lesson > 0 or calm():
		return
	if not search.is_empty():
		search.left -= delta
		if search.left <= 0.0:
			search = {}
		return
	_search_wait -= delta
	if _search_wait <= 0.0:
		_open_search()


func _open_search() -> void:
	var picks: Array[Dictionary] = []
	for item in words:
		for row: Dictionary in options(item):
			var to: String = row.to
			if to.length() >= 3:
				picks.append({"letter": to[1], "pos": 1})
	var chosen_pat: Dictionary = picks.pick_random() if not picks.is_empty() else {"letter": "A", "pos": 1}
	search = {"letter": chosen_pat.letter, "pos": chosen_pat.pos, "left": 10.0, "max_left": 10.0}
	_search_wait = 16.0
	seen["arama"] = true
	play("odak", 1.5)


func _check_search(word: String, mark: Vector2) -> void:
	if search.is_empty():
		return
	var pos: int = int(search.pos)
	if word.length() > pos and word[pos] == str(search.letter):
		search = {}
		fx.ring(mark, RetroUI.ACCENT_GREEN, 130.0, 0.4)
		fx.word(at - Vector2(0, 68), "CTRL+F EŞLEŞTİ!", RetroUI.ACCENT_GREEN, 14)
		play("patla", 1.2)
		_hit(14.0, "")
		# Deyimle zaten sersemlediyse süresi kısalmasın.
		if can_hurt() and move != Move.DAZE:
			_daze(1.5)


func _clear() -> void:
	words.clear()
	blobs.clear()
	backs.clear()
	zones.clear()
	lines.clear()
	pals.clear()
	hover = {}
	misket = {}
	cold = 0.0
	search = {}
	casting = ""


# ---------------------------------------------------------------- form arası ve son

func form_done() -> void:
	if move == Move.TURN:
		return
	_clear()
	plate = ["HOCA", "KOCA"][page]
	heal(2)
	_enter(Move.TURN)
	speak("form")
	play("ofke", 1.1)
	jolt(6.0, 0.4)


## Yakadaki harflerin yeri: "i" bu harfin baştaki sırası.
func plate_tile(i: int) -> Rect2:
	return Rect2(at + Vector2((i - 2.0) * 34.0, 62.0), Vector2(32, 34))


# HOCA'nın H'si gider, K gelir: KOCA olur. KOCA'nın harfleri tek tek sökülür, altından boşluk çıkar.
func _click_plate() -> void:
	if clock2 < 0.4:
		return
	var first := 4 - plate.length()
	for i in plate.length():
		if page == 0 and i > 0 or not plate_tile(first + i).grow(6.0).has_point(pad.aim):
			continue
		var mark := plate_tile(first + i).get_center()
		fx.burst(mark, RetroUI.ACCENT_AMBER, 20, 230.0)
		play("kirildi", 1.0)
		jolt(5.0, 0.25)
		glint = 0.12
		if page == 0:
			plate = "KOCA"
			fx.word(mark - Vector2(0, 30), "HOCA > KOCA. ...BÜYÜDÜ!", RetroUI.ACCENT_AMBER, 14)
			_next_form()
			return
		fx.word(mark - Vector2(0, 20), plate[i], RetroUI.ACCENT_AMBER, 16)
		# Baştan sökülür ki kalanlar yerinde kalsın.
		plate = plate.substr(1)
		if plate.is_empty():
			_next_form()
		return


func _next_form() -> void:
	page += 1
	hp = max_hp * page_top()
	game.set_deep_page(id, page)
	_bag.clear()
	_levels.clear()
	_turns = 0
	_feed_wait = 1.0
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
	cumle = ["SİSTEM", "DİSKETİ", "SİLER"]
	picked = -1
	solved = -1.0
	_enter(Move.LAST)
	say(Soz.pick("son", page), false)
	play("cokus", 0.9)


## Son cümlenin kelime kartı.
func card(i: int) -> Rect2:
	return Rect2([64, 246, 440][i], 212, [166, 178, 136][i], 46)


func _click_sentence() -> void:
	if clock2 < 1.0 or solved >= 0.0:
		return
	for i in 3:
		if not card(i).grow(4.0).has_point(pad.aim):
			continue
		if i == 2:
			label = {"text": "FİİL SONDA KALIR", "tint": RetroUI.ACCENT_RED, "left": 1.2}
			play("ret", 1.0, 200)
		elif picked == i:
			picked = -1
		elif picked < 0:
			picked = i
			play("odak", 1.2)
		else:
			_swap_sentence()
		return


# Ek yerinde kalır, kelime değişir: siler olan silinir.
func _swap_sentence() -> void:
	cumle = ["DİSKET", "SİSTEMİ", "SİLER"]
	picked = -1
	solved = 0.0
	play("karisim", 1.0)
	jolt(7.0, 0.4)
	fx.ring(Vector2(320, 235), RetroUI.ACCENT_AMBER, 260.0, 0.7)


func finish_page() -> void:
	lesson = 0
	words.clear()
	if move in [Move.OPEN, Move.LESSON]:
		_enter(Move.REST)
	hurt(max_hp)


# ---------------------------------------------------------------- robot

var _rest := 0.6
var _blink := 0.0
var _mind := {}


## Orta karar oyuncu: yarım saniyede bir bir kelime seçer, üstüne gider, tıklar.
func bot(delta: float) -> void:
	_blink -= delta
	if _blink <= 0.0:
		_blink = randf_range(0.18, 0.42)
		pad.move = _flee()
		pad.dash = _risk(me) > 0.8 and _dash_wait <= 0.0 and randf() < 0.5
	_rest -= delta
	if move == Move.TURN:
		if _rest <= 0.0:
			_rest = 0.5
			pad.aim = plate_tile(4 - plate.length()).get_center()
			pad.tap = true
		return
	if move == Move.LAST:
		if _rest <= 0.0:
			_rest = 0.8
			pad.aim = card(0 if picked < 0 else 1).get_center()
			pad.tap = true
		return
	if not _mind.is_empty():
		# El kelimeye giderken hedef oynayabilir.
		var item: Dictionary = _mind.item
		if item not in words or item.act != "":
			_mind = {}
			return
		pad.aim = pad.aim.move_toward(tile(item, _mind.i).get_center() if item.late <= 0.0 else item.at, 900.0 * delta)
		if _rest <= 0.0:
			pad.tap = true
			_mind = {}
			_rest = randf_range(0.45, 0.95)
		return
	if _rest > 0.0:
		return
	var best := {}
	var least := INF
	for item in words:
		if item.late > 0.0 or item.act != "":
			continue
		var list := options(item)
		if list.is_empty() or item.mine and randf() > 0.45 and lesson == 0:
			continue
		var far := (item.at as Vector2).distance_to(me) + (90.0 if item.mine else 0.0)
		if far < least:
			least = far
			best = {"item": item, "i": list.pick_random().i}
	if best.is_empty():
		_rest = 0.15
		return
	_mind = best
	_rest = randf_range(0.18, 0.38)


func _risk(spot: Vector2) -> float:
	var sum := 0.0
	for item in words:
		if item.mine or item.late > 0.0 or item.kind == "dur":
			continue
		var from: Vector2 = item.at if item.kind != "dus" else item.goal
		if item.kind == "dus" and item.down:
			continue
		var near := Geometry2D.get_closest_point_to_segment(spot, from, from + item.vel * 0.45).distance_to(spot)
		if item.kind == "don":
			near = maxf(0.0, near - 88.0) + 12.0
		elif item.kind == "dalga":
			near = Vector2(absf(spot.x - from.x - item.way * 25.0), maxf(0.0, absf(spot.y - from.y) - 52.0)).length()
		sum += clampf(1.7 - near / (26.0 * item.big), 0.0, 1.6)
	for blob in blobs:
		if blob.age > -0.3 and not blob.home:
			sum += clampf(1.6 - Geometry2D.get_closest_point_to_segment(spot, blob.at, blob.at + blob.vel * 0.4).distance_to(spot) / 18.0, 0.0, 1.5)
	for zone in zones:
		if zone.age > 0.0:
			var area: Rect2 = zone.area
			if zone.vel != Vector2.ZERO:
				area = area.merge(Rect2(area.position + zone.vel * 0.8, area.size))
			if area.grow(6.0).has_point(spot):
				sum += 1.3
	for row in lines:
		if row.age > 0.0 and Geometry2D.get_closest_point_to_segment(spot, row.a, row.b).distance_to(spot) < 18.0:
			sum += 1.3
	return sum + clampf(1.0 - at.distance_to(spot) / 90.0, 0.0, 0.6)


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
		words.clear()
		_bag.append(what)
		_enter(Move.REST)
	elif what == "arama":
		page = 2
		hp = max_hp * page_top()
		words.clear()
		_enter(Move.REST)
		_word(_pick(["at", "kovala"]), Vector2(220, 170), "at")
		_word(_pick(["at", "kovala"]), Vector2(420, 170), "kovala")
		_open_search()
		game._music()
	elif what == "son":
		page = 2
		_enter(Move.REST)
		hurt(max_hp)
