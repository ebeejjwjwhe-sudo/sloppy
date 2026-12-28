extends W3KatBoss
## 2. Boss, BAŞYAPIT_SON(3).PSD: Disket'in eski çizimlerini imzalayıp satan ressam. Dövüş onun tuvalinde geçer.
## Ana mekanik ÇİZ: sol tıkla çizilen şey gerçek olur (W3Cizgi türünü okur, STROKES ne yaptığını yazar). Ressam her çizimi ALBÜM'üne alır ve bozuk kopyasını geri atar (_copy);
## yani saldırıları oyuncunun kendi elinden çıkar. Kopyanın üstü çizilirse geri alınır, ona döner (_claim). Üst üste aynı şekli çizeni EZBERLER (gain).
## Üç form: 0 KÜRATÖR (imza, çerçeve, palet), 1 KISKANÇ (boya akar, siler, üç kişi olur), 2 GERÇEK SON (seni taklit eder, geri alır, tuvali çevirir).
## Son: canı bitince oyuncu kendi imzasını atar; imza kayda yazılır ve odadaki tuvalde asılı kalır. Görünüş w3_basyapit_cizim.gd'dedir.

const Cizim := preload("res://scripts/w3/kat/w3_basyapit_cizim.gd")
const Soz := preload("res://scripts/w3/kat/w3_basyapit_soz.gd")

const NAME := "BAŞYAPIT_SON(3)"
const HOW: Array[String] = ["Çizimlerini çalan ressam. Fareyle çiz, çizdiğin gerçek olsun."]
const FORMS: Array[String] = ["KÜRATÖR", "KISKANÇ", "GERÇEK_SON(3)"]
const SHARES: Array[float] = [0.27, 0.31, 0.42]
const GIFT := "GELİR x1,5  -  İMZAN ODADA ASILI"
const SEEN := "boss_basyapit"
## Son katın coşkusu bitince kafasını uzatır (w3_cosku.gd).
const PEEK := {"sheet": "basyapit", "frame": 0, "frames": 1, "line": "O çizim mi? Benim. Bu da benim. Sen de benimsin."}

enum Move { OPEN, LESSON, REST, CAST, DAZE, TURN, LAST, DYING }

const HEALTH := 2600.0
## Oynanan kâğıt (ortak şerit ve alttaki tarif şeridi dışında).
const FIELD := Rect2(8, 26, 624, 306)
const EYE_AT := Vector2(584, 58)
const DAZE_TIME := 2.6
## Göz açılınca kısa sersemler.
const EYE_DAZE := 1.5
const RADIUS := 42.0
const PACE := 142.0
const DASH := 430.0
const DASH_TIME := 0.18
const DASH_WAIT := 0.9
const SLOW := 0.35

## Mürekkep: bir çizim en az LEAST, uzadıkça PER_PIXEL harcar.
const LEAST := 0.12
const PER_PIXEL := 0.0011
const REFILL := 0.42
const LONGEST := 640.0
## Tekrar eden şekil: aynısı üst üste gelirse EZBER, son üç çizimde yoksa TAZE.
const FRESH := 1.5
const STALE := 0.55
const CLAIM := 11.0
const DAZE_GAIN := 1.8

## Oyuncunun çizebildikleri (alttaki tarif şeridi de bunu okur).
const STROKES: Dictionary[String, Dictionary] = {
	"cizgi": {"name": "MIZRAK", "text": "çizdiğin yöne uçar", "tint": Color("3f7fe0"), "power": 12.0},
	"daire": {"name": "BALON", "text": "içindekini yutar, patlar; seni sararsa KALKAN", "tint": Color("22a884"), "power": 10.0},
	"ucgen": {"name": "KULE", "text": "durduğu yerden ateş eder", "tint": Color("d98a1f"), "power": 1.7},
	"zikzak": {"name": "YILDIRIM", "text": "değdiğini siler, ona atlar", "tint": Color("8a4fe0"), "power": 9.0},
	"sarmal": {"name": "GİRDAP", "text": "saldırıları toplar, geri tükürür", "tint": Color("d1487c"), "power": 5.0},
}
## İki çizim üst üste gelince: duran|yeni.
const MIXES: Dictionary[String, String] = {
	"daire|cizgi": "ŞİŞ KEBAP", "daire|zikzak": "FIRTINA TOPU", "ucgen|zikzak": "TESLA", "ucgen|daire": "SEYYAR KULE", "sarmal|cizgi": "MATKAP", "sarmal|daire": "KARA DELİK",
}

const POOLS: Array[Array] = [["imza", "cerceve", "palet", "kopya"], ["akinti", "silgi", "sahte", "suru", "damla"], ["sen", "gerial", "tuval", "hepsi", "imza2"]]
const EXTRAS: Array[Array] = [["damla"], ["imza", "palet", "cerceve"], ["akinti", "cerceve", "damla", "palet", "suru"]]
const ATTACKS: Dictionary[String, Dictionary] = {
	"imza": {"name": "İMZA ATIYOR", "tint": Color("ff4f8f"), "time": 2.7},
	"cerceve": {"name": "SENİ DE ÇERÇEVELEYELİM", "tint": Color("ffb13c"), "time": 2.6},
	"palet": {"name": "PALET FIRLATIYOR", "tint": Color("ff8b7a"), "time": 2.5},
	"kopya": {"name": "SENİN ÇİZİMİN, ONUN İMZASI", "tint": Color("e0465a"), "time": 2.6},
	"akinti": {"name": "BOYA AKIYOR: KURU YERE KAÇ", "tint": Color("ff4f8f"), "time": 2.9},
	"silgi": {"name": "SEÇ VE SİL", "tint": Color("6fb7ff"), "time": 2.8},
	"sahte": {"name": "GERÇEĞİ SON(3)", "tint": Color("3fc4b4"), "time": 5.6},
	"suru": {"name": "BÜTÜN ESERLERİN ONUN", "tint": Color("e0465a"), "time": 3.2},
	"damla": {"name": "ELEŞTİRİYE KAPALI", "tint": Color("ff4f8f"), "time": 2.2},
	"sen": {"name": "SENİ DE KOPYALADI", "tint": Color("ff5a5a"), "time": 2.4},
	"gerial": {"name": "CTRL+Z: ÇİZDİKLERİN GERİ GELİYOR", "tint": Color("ff5a5a"), "time": 3.6},
	"tuval": {"name": "TUVALİ ÇEVİRDİ", "tint": Color("ffd84a"), "time": 1.3},
	"hepsi": {"name": "HEPSİNİ AYNI ANDA YAYINLADI", "tint": Color("ff5a5a"), "time": 3.4},
	"imza2": {"name": "İMZA İMZA İMZA", "tint": Color("ff4f8f"), "time": 3.0},
}
const FAKES: Array[String] = ["SON(2)", "SON(4)"]
## Taklitçi oyuncunun bu kadar adım gerisinden gelir.
const LAG := 62

var move := Move.OPEN
var clock2 := 0.0
var at := Vector2(470, 150)
var goal := Vector2(470, 150)
var face := -1.0
var casting := ""
var me := Vector2(170, 210)
var look := Vector2.RIGHT
var walking := false
var ink := 1.0
## Şu an çizilen çizgi (boşsa kalem havada).
var line := PackedVector2Array()
## Oyuncunun duran çizimleri: {kind, pts (yerel), at, vel, age, rot, gain, size, caught, mix, wait, left}
var mine: Array[Dictionary] = []
## Kalkan: {left, pts}
var shield := {}
## Geri dönen kopyalar ve mermiler Boss'a uçar: {at, pts, vel, age, power, tint, rot}
var backs: Array[Dictionary] = []
## Ressamın çizgileri: {id, kind, pts (dünya), age, warn, mode, vel, left, wait, flow}
var foes: Array[Dictionary] = []
## Uçan boyalar: {kind (damla, palet), at, vel, age, size, turned}
var blobs: Array[Dictionary] = []
## Alanlar: {kind (akinti, silgi, cerceve), area, age, warn, stay, chase}
var zones: Array[Dictionary] = []
## Üç ressam: {at, word, real}
var fakes: Array[Dictionary] = []
## Taklitçi: {left}
var mimic := {}
## Katman gözü: {left, at}; kapalıyken kopyalar hayalet olur, üstü çizilince açılır.
var eye := {}
var _eye_wait := 11.0
## Akıntı sonrası yerde kalan boya lekeleri: {at, r, left, kind}
var puddles: Array[Dictionary] = []
## ALBÜM: öğrendiği son beş ayrı tür {kind, pts (ortası sıfırda)}; en yenisi başta.
var album: Array[Dictionary] = []
## Çizim geçmişi (dünya yerinde, geri al için) ve tür sırası (ezber için).
var history: Array[Dictionary] = []
var recent: Array[String] = []
## Tuvalin açısı ve gideceği açı.
var spin := 0.0
var spin_goal := 0.0
var spin_left := 0.0
## Form arasında çerçevesine atılan çizikler (Boss'a göre) ve kalan çizik.
var scars: Array[PackedVector2Array] = []
var cracks := 0
## Son: oyuncunun imzası (dünya yerinde çizgiler).
var autograph: Array[PackedVector2Array] = []
var lesson := 0
var glint := 0.0
var shock := 0.0
## Son çizimin adı: {text, tint, left}
var label := {}
var trail: Array[Vector2] = []
var seen := {}
var drawn := {}
var _wet := false
var _idle := 0.0
var _bag: Array[String] = []
var _levels := {}
var _turns := 0
var _dash_left := 0.0
var _dash_wait := 0.0
var _dash_way := Vector2.RIGHT
var _serial := 0
var _dice := RandomNumberGenerator.new()
var _look: Cizim


func boss_id() -> String:
	return "basyapit"


func music() -> String:
	return "boss_1_%d" % page


func full_hp() -> float:
	return HEALTH


## Kartlardan gelen vuruş gücü dövüşü kısaltır ama bitirmez.
func power() -> float:
	return clampf(pow(strength(), 0.35), 0.8, 2.0)


func opened() -> void:
	_dice.randomize()
	if game.quiet:
		_dice.seed = randi()
	# Album boş kalmasın: ilk kopyaları eski çizimlerinden.
	for kind: String in ["cizgi", "daire"]:
		album.append({"kind": kind, "pts": W3Cizgi.even(Transform2D(0.0, Vector2.ONE * 34.0, 0.0, Vector2.ZERO) * W3Cizgi.sample(kind))})
	if not quiet:
		_look = Cizim.new()
		_look.setup(self)
		add_child(_look)
		move_child(_look, 0)
	_enter(Move.LESSON if SEEN not in game.progress.seen and page == 0 else Move.OPEN)
	if move == Move.LESSON:
		lesson = 1
	play("basyapit_giris")
	say(Soz.pick("basla", page), page == 2)


func _enter(to: Move) -> void:
	move = to
	clock2 = 0.0


func speak(kind: String, sure := true) -> void:
	if sure or speech.is_empty() and randf() < 0.45:
		say(Soz.pick(kind, page), page == 2)


## Ekranın ortasındaki yönerge.
func banner() -> String:
	match lesson:
		1: return "SOL TIKI BASILI TUT, RESSAMA DOĞRU BİR ÇİZGİ ÇEK, BIRAK"
		2: return "ŞİMDİ KENDİ ETRAFINA BİR DAİRE ÇİZ: KALKAN OLUR"
		3: return "BU SENİN ÇİZGİN! ÇALDI. ÜSTÜNÜ ÇİZ, GERİ AL"
		4: return "KULE, YILDIRIM, GİRDAP DA VAR. HEP AYNISINI ÇİZERSEN EZBERLER"
	if move == Move.TURN and clock2 > 0.4:
		return "ÇERÇEVESİNİ ÇİZ, PARÇALA: %d" % maxi(0, cracks)
	if move == Move.LAST and clock2 > 1.2:
		return "BU TUVAL SENİN. İMZANI AT" if autograph.is_empty() else "GÜZEL. BİTTİYSE BEKLE"
	return ""


func can_hurt() -> bool:
	return move in [Move.REST, Move.CAST, Move.DAZE] or move == Move.LESSON


func calm() -> bool:
	return move in [Move.TURN, Move.LAST, Move.DYING]


# ---------------------------------------------------------------- adım

func fight(delta: float) -> void:
	# Tuval dönükse fare de kâğıda göre okunur.
	spin = lerp_angle(spin, spin_goal, 1.0 - exp(-4.0 * delta)) if absf(spin_goal) < 3.0 else move_toward(spin, spin_goal, 3.4 * delta)
	if spin_left > 0.0:
		spin_left -= delta
		if spin_left <= 0.0:
			spin_goal = 0.0
	glint = maxf(0.0, glint - delta)
	shock = maxf(0.0, shock - delta * 1.6)
	if not label.is_empty():
		label.left -= delta
		if label.left <= 0.0:
			label = {}
	_draw_line(delta)
	var slow := delta * (SLOW if not line.is_empty() and not calm() else 1.0)
	_walk(delta if line.is_empty() else delta * 0.6)
	clock2 += slow
	_think(slow)
	_move_mine(slow)
	_move_backs(slow)
	_move_foes(slow)
	_move_blobs(slow)
	_move_zones(slow)
	_move_fakes(slow)
	_move_eye(slow)
	_move_puddles(slow)
	_move_mimic(slow)


## Kâğıdın ekrandaki yeri: dönerken bütün kâğıt görünsün diye küçülür.
func view() -> Transform2D:
	var middle := FIELD.get_center()
	var small := 1.0 / (absf(cos(spin)) + FIELD.size.x / FIELD.size.y * absf(sin(spin)))
	return Transform2D(spin, Vector2.ONE * small, 0.0, middle) * Transform2D(0.0, -middle)


func _walk(delta: float) -> void:
	var way := pad.move.limit_length().rotated(-spin)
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
	var pull := Vector2.ZERO
	for foe in foes:
		if foe.mode == "cek" and foe.age > foe.warn:
			var gap: Vector2 = _middle(foe) - me
			if gap.length() < 210.0:
				pull += gap.normalized() * 74.0
	if _dash_left > 0.0:
		_dash_left -= delta
		me += _dash_way * DASH * delta
	else:
		me += (way * PACE * swift() + pull) * delta
	me = me.clamp(FIELD.position + Vector2(12, 14), FIELD.end - Vector2(12, 12))
	trail.append(me)
	if trail.size() > LAG + 4:
		trail.pop_front()
	if not shield.is_empty():
		shield.left -= delta
		if shield.left <= 0.0:
			shield = {}


# ---------------------------------------------------------------- çizmek

func _draw_line(delta: float) -> void:
	var free_ink := calm() or lesson > 0
	if line.is_empty():
		ink = minf(1.0, ink + REFILL * delta * (1.0 + 0.5 * float(move == Move.DAZE)))
	var spot := view().affine_inverse() * pad.aim
	spot = spot.clamp(FIELD.position, FIELD.end)
	if move == Move.DYING:
		line.clear()
		return
	if pad.tap and line.is_empty() and (ink >= LEAST or free_ink):
		line.append(spot)
		_wet = true
	elif pad.tap and line.is_empty():
		label = {"text": "MÜREKKEP DOLUYOR", "tint": RetroUI.ACCENT_RED, "left": 0.6}
		play("ret", 1.2, 200)
	if line.is_empty():
		return
	if pad.fire and _wet:
		if line[-1].distance_to(spot) > 3.0:
			line.append(spot)
			play("cetvel", randf_range(1.5, 1.9), 90, -10.0)
		# Mürekkep bitince kalem kalkar, o ana kadar çizilen sayılır.
		var long := W3Cizgi.length(line)
		if long > LONGEST or not free_ink and LEAST + long * PER_PIXEL > ink + 0.02:
			_wet = false
			_finish_line()
		return
	_finish_line()


func _finish_line() -> void:
	var raw := line.duplicate()
	line.clear()
	_wet = false
	if raw.is_empty():
		return
	if move == Move.LAST:
		if W3Cizgi.length(raw) > 12.0 and clock2 > 0.8:
			autograph.append(W3Cizgi.even(raw))
			_idle = 0.0
			play("basyapit_firca", 1.3)
		return
	var stroke := W3Cizgi.read(raw)
	if move == Move.TURN:
		_crack(stroke)
		return
	if lesson == 0:
		ink = maxf(0.0, ink - LEAST - stroke.long * PER_PIXEL)
	_use_stroke(stroke)


## Bu şekil şimdi çizilse kaç kat işler?
func gain_of(kind: String) -> float:
	if recent.size() >= 2 and recent[0] == kind and recent[1] == kind:
		return STALE
	return 1.0 if kind in recent.slice(0, 3) else FRESH


func _use_stroke(stroke: Dictionary) -> void:
	var kind: String = stroke.kind
	var crossed := _claim(stroke)
	if not eye.is_empty() and W3Cizgi.gap(stroke.pts, eye.at) < 28.0:
		_open_eye()
		return
	if kind == "nokta":
		# Tık: küçük bir leke. Öğrenilmez, şekil sayılmaz.
		_send(me, PackedVector2Array([Vector2(-3, 0), Vector2(3, 0)]), 2.2, RetroUI.INK_BLACK)
		return
	var gain := gain_of(kind)
	drawn[kind] = int(drawn.get(kind, 0)) + 1
	feat()
	recent.push_front(kind)
	recent.resize(mini(recent.size(), 4))
	var card := STROKES[kind]
	var extra := "  TAZE x1,5" if gain > 1.0 else ("  EZBERLEDİ" if gain < 1.0 else "")
	label = {"text": card.name + extra, "tint": card.tint if gain >= 1.0 else RetroUI.ACCENT_RED, "left": 1.2}
	if gain < 1.0:
		speak("ezber", false)
	var mixed := _mix(stroke, gain)
	if mixed.is_empty():
		_make(stroke, gain)
	else:
		label = {"text": mixed + "!", "tint": RetroUI.ACCENT_AMBER, "left": 1.6}
		fx.ring(stroke.at, RetroUI.ACCENT_AMBER, 60.0, 0.35)
		play("karisim", 1.2, 100, -4.0)
	_learn(stroke)
	_teach(kind, crossed)


# Çizdiğin her şey onun albümüne girer.
func _learn(stroke: Dictionary) -> void:
	var pts := W3Cizgi.moved(stroke.pts, -stroke.at)
	album = album.filter(func(item: Dictionary) -> bool: return item.kind != stroke.kind)
	album.push_front({"kind": stroke.kind, "pts": pts, "new": 0.6})
	album.resize(mini(album.size(), 5))
	history.push_front({"kind": stroke.kind, "pts": stroke.pts})
	history.resize(mini(history.size(), 6))
	if not mimic.is_empty():
		# Taklitçi aynı çizgiyi, aynı yere, az sonra çeker.
		_strike(stroke.pts, 1.15)


## Boss'un çizgisinin üstü çizildi: çizim sahibine döner.
func _claim(stroke: Dictionary) -> int:
	var count := 0
	for foe: Dictionary in foes.duplicate():
		if foe.age < 0.12 or foe.mode == "vur" and foe.age > foe.warn or not W3Cizgi.crosses(stroke.pts, foe.pts):
			continue
		count += 1
		foes.erase(foe)
		var middle := _middle(foe)
		_send(middle, W3Cizgi.moved(foe.pts, -middle), CLAIM * (1.0 + 0.25 * (count - 1)), STROKES[foe.kind].tint if STROKES.has(foe.kind) else Color("3f7fe0"))
		fx.burst(middle, RetroUI.INK_BLACK, 12, 170.0)
		fx.word(middle, "GERİ ALDIN" if count == 1 else "GERİ ALDIN x%d" % count, RetroUI.ACCENT_GREEN, 11 + mini(4, count))
	if count > 0:
		play("cirt", 1.0 + 0.08 * count)
		speak("caldin", false)
		drawn["geri"] = int(drawn.get("geri", 0)) + count
	return count


func _send(from: Vector2, pts: PackedVector2Array, amount: float, tint: Color) -> void:
	backs.append({"at": from, "pts": pts, "vel": Vector2.from_angle(randf() * TAU) * 90.0, "age": 0.0, "power": amount, "tint": tint, "rot": 0.0})


func _make(stroke: Dictionary, gain: float) -> void:
	var paint_kind := _puddle_at(stroke.pts[0]) if not stroke.pts.is_empty() else ""
	var longer := 2.0 if paint_kind == "turkuaz" else 0.0
	if paint_kind == "pembe":
		gain *= 1.35
		fx.word(stroke.at - Vector2(0, 14), "PEMBE BOYA!", Color("ff4f8f"), 10)
	elif paint_kind == "turkuaz":
		fx.word(stroke.at - Vector2(0, 14), "TURKUAZ BOYA!", Color("3fc4b4"), 10)
		for blob in blobs:
			if (blob.at as Vector2).distance_to(stroke.at) < 160.0:
				blob.vel = (blob.vel as Vector2) * 0.65
	var item := {"kind": stroke.kind, "pts": W3Cizgi.moved(stroke.pts, -stroke.at), "at": stroke.at, "vel": Vector2.ZERO, "age": 0.0, "rot": 0.0, "gain": gain, "size": stroke.size, "caught": 0, "mix": "", "wait": 0.3, "left": 6.0 + longer}
	if paint_kind == "pembe":
		for i in 3:
			_send(stroke.at, PackedVector2Array([Vector2(-6, 0), Vector2(6, 0)]), 3.2 * gain, Color("ff4f8f"))
		play("patla", 1.35, 80, -4.0)
	match stroke.kind:
		"cizgi":
			_throw(item, stroke.way)
		"daire":
			if (stroke.at as Vector2).distance_to(me) < stroke.size * 0.8:
				shield = {"left": 7.0 + longer, "pts": item.pts}
				fx.ring(me, STROKES.daire.tint, stroke.size, 0.3)
				play("siper")
				_swallow(item)
				for i: int in item.caught:
					_send(stroke.at, PackedVector2Array([Vector2(-4, 0), Vector2(4, 0)]), 3.0, STROKES.daire.tint)
				return
			_swallow(item)
			play("pit", 0.7)
		"ucgen":
			play("tas", 1.3)
			var towers := mine.filter(func(other: Dictionary) -> bool: return other.kind == "ucgen")
			if towers.size() >= 3:
				mine.erase(towers[0])
		"zikzak":
			_lightning(stroke, gain)
			return
		"sarmal":
			item.left = 3.2 + longer
			play("kaydir", 0.7)
	mine.append(item)


# Mızrak: aşağı yukarı ressama bakıyorsa ona döner.
func _throw(item: Dictionary, way: Vector2) -> void:
	var to: Vector2 = target_near(item.at) - item.at
	if way.length_squared() < 0.001:
		way = to.normalized() if to.length_squared() > 0.001 else Vector2.RIGHT
	var turn := way.angle_to(to)
	if absf(turn) < 0.75 and to.length_squared() > 0.001:
		item.rot = turn
		way = to.normalized()
	item.vel = way * 560.0
	item.left = 1.6
	play("ileri", 1.3)


## Ressam, ya da üçe bölündüyse en yakın ressam.
func target_near(from: Vector2) -> Vector2:
	var best := at
	for fake in fakes:
		if (fake.at as Vector2).distance_to(from) < best.distance_to(from):
			best = fake.at
	return best


func _lightning(stroke: Dictionary, gain: float) -> void:
	var pts: PackedVector2Array = stroke.pts
	var tint: Color = STROKES.zikzak.tint
	play("boss_mavi", 1.6, 60, -5.0)
	jolt(3.0, 0.15)
	var wiped := 0
	for blob: Dictionary in blobs.duplicate():
		if W3Cizgi.gap(pts, blob.at) < 30.0:
			blobs.erase(blob)
			wiped += 1
			fx.burst(blob.at, tint, 7, 130.0)
	var end := target_near(pts[-1])
	var touch := minf(W3Cizgi.gap(pts, end), pts[-1].distance_to(end))
	mine.append({"kind": "simsek", "pts": pts, "at": Vector2.ZERO, "vel": Vector2.ZERO, "age": 0.0, "rot": 0.0, "gain": 0.0, "size": 0.0, "caught": 0, "mix": "", "wait": 9.0, "left": 0.22, "to": end if touch < 150.0 else Vector2.INF})
	if touch < 150.0:
		_hit(end, (STROKES.zikzak.power + 1.5 * wiped) * gain, "")


func _swallow(item: Dictionary) -> void:
	for blob: Dictionary in blobs.duplicate():
		if (blob.at as Vector2).distance_to(item.at) < item.size * 0.9:
			blobs.erase(blob)
			item.caught += 3 if blob.kind == "palet" else 1
	if item.caught > 0:
		fx.word(item.at, "+%d YUTTU" % item.caught, STROKES.daire.tint, 10)


# İki çizim birbirine değince: yeni bir şey. Boşsa karışım yok.
func _mix(stroke: Dictionary, gain: float) -> String:
	for item: Dictionary in mine.duplicate():
		var key := "%s|%s" % [item.kind, stroke.kind]
		if item.mix != "" or not MIXES.has(key) or not W3Cizgi.crosses(stroke.pts, W3Cizgi.moved(item.pts, item.at), 10.0) and (item.at as Vector2).distance_to(stroke.at) > item.size:
			continue
		item.mix = MIXES[key]
		item.gain = maxf(item.gain, gain)
		seen["mix:" + key] = true
		match key:
			"daire|cizgi":
				mine.erase(item)
				for i in 7 + int(item.caught):
					_send(item.at, PackedVector2Array([Vector2(-9, 0), Vector2(9, 0)]), 3.4 * item.gain, STROKES.cizgi.tint)
				play("patla", 1.4)
			"daire|zikzak":
				item.size *= 1.25
				item.pts = Transform2D(0.0, Vector2.ONE * 1.25, 0.0, Vector2.ZERO) * (item.pts as PackedVector2Array)
			"ucgen|zikzak":
				item.left = 7.0
			"ucgen|daire":
				item.left = 11.0
			"sarmal|cizgi":
				item.left = 4.0
				item.wait = 0.0
			"sarmal|daire":
				item.left = 3.0
		return item.mix
	return ""


func _move_mine(delta: float) -> void:
	for item: Dictionary in mine.duplicate():
		item.age += delta
		item.left -= delta
		item.wait -= delta
		match item.kind:
			"cizgi":
				item.at += item.vel * delta
				var foe := target_near(item.at)
				if (item.at as Vector2).distance_to(foe) < RADIUS:
					mine.erase(item)
					_hit(foe, STROKES.cizgi.power * item.gain * clampf(item.size / 50.0, 0.7, 1.5), "")
					continue
			"daire":
				var to := target_near(item.at)
				item.vel = (item.vel as Vector2).lerp((to - item.at).normalized() * (190.0 - minf(80.0, item.size)), 1.0 - exp(-2.5 * delta))
				item.at += item.vel * delta
				item.left = 1.0
				if item.mix != "":
					for blob: Dictionary in blobs.duplicate():
						if (blob.at as Vector2).distance_to(item.at) < item.size + 24.0:
							blobs.erase(blob)
							item.caught += 1
				if (item.at as Vector2).distance_to(to) < RADIUS * 0.6 + item.size * 0.5:
					mine.erase(item)
					fx.ring(item.at, STROKES.daire.tint, item.size * 1.6, 0.35)
					play("patla", 1.2)
					_hit(to, (STROKES.daire.power + 3.5 * item.caught) * item.gain * (2.3 if item.mix != "" else 1.0), "")
					continue
			"ucgen":
				if item.mix == "SEYYAR KULE":
					item.at = me + Vector2.from_angle(item.age * 3.0) * 46.0
				if item.wait <= 0.0:
					item.wait = 0.36 if item.mix == "TESLA" else 0.62
					_send(item.at, PackedVector2Array([Vector2(-4, 3), Vector2(5, 0), Vector2(-4, -3)]), STROKES.ucgen.power * item.gain * (1.5 if item.mix != "" else 1.0), STROKES.ucgen.tint)
					play("pit", 1.5, 60, -5.0)
			"sarmal":
				_whirl(item, delta)
		if item.left <= 0.0:
			mine.erase(item)
			if item.kind == "sarmal":
				_spit(item)


func _whirl(item: Dictionary, delta: float) -> void:
	item.rot += delta * 7.0
	var reach := 640.0 if item.mix == "KARA DELİK" else 165.0
	for blob: Dictionary in blobs.duplicate():
		var gap: Vector2 = item.at - blob.at
		if gap.length() < reach:
			blob.at += gap.normalized() * minf(gap.length(), 330.0 * delta)
			if gap.length() < 18.0:
				blobs.erase(blob)
				item.caught += 3 if blob.kind == "palet" else 1
	if item.mix == "MATKAP":
		item.at = (item.at as Vector2).move_toward(at, 260.0 * delta)
		if (item.at as Vector2).distance_to(at) < RADIUS and item.wait <= 0.0:
			item.wait = 0.28
			_hit(at, 3.6 * item.gain, "")


func _spit(item: Dictionary) -> void:
	for i in 3 + mini(12, item.caught):
		_send(item.at, PackedVector2Array([Vector2(-4, 0), Vector2(0, 4), Vector2(4, 0), Vector2(0, -4), Vector2(-4, 0)]), (STROKES.sarmal.power if i < 3 else 2.6) * item.gain, STROKES.sarmal.tint)
	play("firlat", 0.9)


func _move_backs(delta: float) -> void:
	for item: Dictionary in backs.duplicate():
		item.age += delta
		item.rot += 9.0 * delta
		var to := target_near(item.at)
		if item.age > 0.16:
			item.vel = (item.vel as Vector2).lerp((to - item.at).normalized() * minf(700.0, 220.0 + 640.0 * item.age), 1.0 - exp(-10.0 * delta))
		item.at += item.vel * delta
		if item.age > 0.16 and (item.at as Vector2).distance_to(to) < 26.0 or item.age > 3.0:
			backs.erase(item)
			_hit(to, item.power, "", item.power < 3.0)


## Boss'un (ya da sahtesinin) durduğu yere vuruş.
func _hit(spot: Vector2, amount: float, word: String, small := false) -> void:
	for fake: Dictionary in fakes.duplicate():
		if fake.at != spot:
			continue
		if fake.real:
			if small:
				break
			# Gerçeği bulundu.
			fakes.clear()
			at = spot
			fx.word(spot - Vector2(0, 52), "BULDUN!", RetroUI.ACCENT_GREEN, 14)
			_daze()
			break
		if small:
			return
		fakes.erase(fake)
		fx.burst(spot, Color("ff4f8f"), 26, 220.0)
		fx.word(spot - Vector2(0, 50), "SAHTE: " + str(fake.word), RetroUI.ACCENT_RED, 12)
		play("taslak_ol")
		_drops(spot, 7, 110.0)
		return
	if not can_hurt():
		return
	amount *= power() * (DAZE_GAIN if move == Move.DAZE else 1.0)
	glint = 0.08
	if lesson == 0:
		hurt(amount)
	fx.word(spot + Vector2(randf_range(-18, 18), -44), word if not word.is_empty() else str(roundi(amount)), RetroUI.ACCENT_AMBER if amount > 14.0 else RetroUI.TEXT_LIGHT, 9 if small else 11 + int(clampf(amount / 8.0, 0.0, 6.0)))
	if not small:
		fx.burst(spot, RetroUI.INK_BLACK, 9, 160.0)
		jolt(2.0, 0.1)
	play("basyapit_darbe", randf_range(0.94, 1.1), 90)


# ---------------------------------------------------------------- ressamın çizgileri

func _middle(foe: Dictionary) -> Vector2:
	return W3Cizgi.box(foe.pts).get_center()


func _foe(kind: String, pts: PackedVector2Array, warn: float, mode: String, more := {}) -> Dictionary:
	_serial += 1
	var foe := {"id": _serial, "kind": kind, "pts": pts, "age": 0.0, "warn": warn, "full": maxf(0.01, warn), "mode": mode, "vel": Vector2.ZERO, "left": 4.0, "wait": 0.0, "late": 0.0}
	foe.merge(more, true)
	foes.append(foe)
	return foe


## Aynı yere düşen yıldırım: geri al ve taklitçi kullanır.
func _strike(pts: PackedVector2Array, warn: float, late := 0.0) -> void:
	_foe("zikzak", pts, warn, "vur", {"left": 0.24, "late": late})


## Oyuncunun çiziminin bozuk kopyası saldırıya geçer.
func _copy(item: Dictionary, late := 0.0, from := Vector2.INF) -> void:
	var pts := W3Cizgi.slop(item.pts, 0.35 + 0.3 * fury(), _dice)
	var start := from if from.is_finite() else at + Vector2(face * 40.0, 10.0)
	var level: int = _levels.get("kopya", 0)
	match item.kind:
		"cizgi":
			_foe("cizgi", W3Cizgi.moved(pts, start), 0.75, "uc", {"left": 2.4, "late": late, "way": (pts[-1] - pts[0]).normalized()})
		"daire":
			# Hep görülecek ama kaçılacak boyda yuvarlanır.
			var small := minf(1.0, 38.0 / maxf(1.0, W3Cizgi.box(pts).size.length() * 0.5))
			_foe("daire", W3Cizgi.moved(Transform2D(0.0, Vector2.ONE * small, 0.0, Vector2.ZERO) * pts, start), 0.7, "yuvarlan", {"left": 4.6, "late": late})
		"ucgen":
			var spot := (me + Vector2.from_angle(_dice.randf() * TAU) * 150.0).clamp(FIELD.position + Vector2(50, 50), FIELD.end - Vector2(50, 50))
			_foe("ucgen", W3Cizgi.moved(pts, spot), 0.8, "kule", {"left": 5.0 + level, "late": late})
		"zikzak":
			_foe("zikzak", W3Cizgi.moved(Transform2D(0.0, Vector2.ONE * 1.4, 0.0, Vector2.ZERO) * pts, me), 0.95, "vur", {"left": 0.24, "late": late})
		"sarmal":
			var spot := (me + Vector2.from_angle(_dice.randf() * TAU) * 120.0).clamp(FIELD.position + Vector2(50, 50), FIELD.end - Vector2(50, 50))
			_foe("sarmal", W3Cizgi.moved(pts, spot), 0.8, "cek", {"left": 3.6, "late": late})


func _move_foes(delta: float) -> void:
	for foe: Dictionary in foes.duplicate():
		if foe.late > 0.0:
			foe.late -= delta
			continue
		var before: float = foe.age
		foe.age += delta
		var hot: bool = foe.age > foe.warn
		var started: bool = hot and before <= foe.warn
		if hot:
			foe.left -= delta
		match foe.mode:
			"uc":
				if not hot:
					# Uyarı boyunca oyuncuya döner.
					var middle := _middle(foe)
					var turn := (foe.way as Vector2).angle_to(me - middle) * minf(1.0, 9.0 * delta)
					foe.pts = Transform2D(0.0, middle) * Transform2D(turn, Vector2.ZERO) * Transform2D(0.0, -middle) * (foe.pts as PackedVector2Array)
					foe.way = (foe.way as Vector2).rotated(turn)
				else:
					if started:
						play("ileri", 0.8)
					foe.pts = W3Cizgi.moved(foe.pts, foe.way * (300.0 + 40.0 * page) * delta)
					if not FIELD.grow(120.0).has_point(_middle(foe)):
						foe.left = 0.0
			"yuvarlan":
				if hot:
					if started:
						foe.vel = (me - _middle(foe)).normalized() * (125.0 + 25.0 * page)
					var middle := _middle(foe)
					var half := W3Cizgi.box(foe.pts).size * 0.5
					for axis in 2:
						if middle[axis] - half[axis] < FIELD.position[axis] and foe.vel[axis] < 0.0 or middle[axis] + half[axis] > FIELD.end[axis] and foe.vel[axis] > 0.0:
							foe.vel[axis] = -foe.vel[axis]
							play("top", 1.3, 80, -6.0)
					foe.pts = Transform2D(0.0, middle + foe.vel * delta) * Transform2D(4.0 * delta, Vector2.ZERO) * Transform2D(0.0, -middle) * (foe.pts as PackedVector2Array)
			"kule":
				foe.wait -= delta
				if hot and foe.wait <= 0.0:
					foe.wait = 1.15
					_blob("damla", _middle(foe), (me - _middle(foe)).normalized() * 135.0)
					play("pit", 0.8, 60)
			"cek":
				if hot:
					var middle := _middle(foe)
					foe.pts = Transform2D(0.0, middle) * Transform2D(-5.0 * delta, Vector2.ZERO) * Transform2D(0.0, -middle) * (foe.pts as PackedVector2Array)
			"vur":
				if started:
					play("boss_mavi", 1.3, 60, -5.0)
					jolt(3.0, 0.15)
			"imza":
				if started:
					play("basyapit_firca", randf_range(0.95, 1.08))
				if foe.age > foe.warn + 2.6:
					foe.left = 0.0
		if hot and _foe_bites(foe):
			_struck(foe.mode, _middle(foe))
		if foe.left <= 0.0:
			foes.erase(foe)


## İmzanın boyası yolun neresinde: [kuyruk, baş] (0-1).
func wet(foe: Dictionary) -> Vector2:
	return Vector2(clampf((foe.age - foe.warn - 1.5) / 0.9, 0.0, 1.0), clampf((foe.age - foe.warn) / 0.9, 0.0, 1.0))


func _foe_bites(foe: Dictionary) -> bool:
	match foe.mode:
		"kule":
			return false
		"cek":
			return _middle(foe).distance_to(me) < 15.0
		"imza":
			var part := wet(foe)
			return part.y > part.x and W3Cizgi.gap(foe.pts, me, part.x, part.y) < 12.0
	return W3Cizgi.gap(foe.pts, me) < 9.0


## Bir şey oyuncuya değdi: önce kalkan, sonra kalp.
func _struck(who: String, from: Vector2) -> void:
	if safe > 0.0 or calm() or lesson > 0:
		return
	if not shield.is_empty():
		var pts: PackedVector2Array = shield.pts
		shield = {}
		safe = 0.8
		fx.ring(me, STROKES.daire.tint, 60.0, 0.3)
		fx.word(me - Vector2(0, 26), "KALKAN GERİ VERDİ", STROKES.daire.tint, 11)
		_send(me, pts, 9.0, STROKES.daire.tint)
		play("siper", 0.8)
		return
	if bite(who):
		me = (me + (me - from).normalized() * 16.0).clamp(FIELD.position + Vector2(12, 14), FIELD.end - Vector2(12, 12))
		line.clear()
		_wet = false
		fx.burst(me, RetroUI.ACCENT_RED, 14, 180.0)
		shock = 0.5
		speak("vurdu", false)


func _blob(kind: String, from: Vector2, vel: Vector2, late := 0.0) -> void:
	blobs.append({"kind": kind, "at": from, "vel": vel, "age": -late, "size": 15.0 if kind == "palet" else 7.0, "turned": false})


func _drops(from: Vector2, count: int, speed: float, late := 0.0) -> void:
	var lean := randf() * TAU
	for i in count:
		_blob("damla", from, Vector2.from_angle(lean + TAU * i / count) * speed, late)


func _move_blobs(delta: float) -> void:
	for blob: Dictionary in blobs.duplicate():
		blob.age += delta
		if blob.age < 0.0:
			continue
		blob.at += blob.vel * delta
		if blob.kind == "palet" and not FIELD.grow(-12.0).has_point(blob.at) and not blob.turned:
			blob.turned = true
			blob.vel = (me - blob.at).normalized() * (blob.vel as Vector2).length()
			play("cit", 0.9)
		elif not FIELD.grow(14.0).has_point(blob.at):
			blobs.erase(blob)
			continue
		if (blob.at as Vector2).distance_to(me) < blob.size + 5.0:
			_struck(blob.kind, blob.at)
			blobs.erase(blob)


func _zone(kind: String, area: Rect2, warn: float, stay: float, late := 0.0) -> void:
	zones.append({"kind": kind, "area": area, "age": -late, "warn": warn, "stay": stay})


func _move_zones(delta: float) -> void:
	for zone: Dictionary in zones.duplicate():
		var before: float = zone.age
		zone.age += delta
		if zone.age < 0.0:
			continue
		if zone.kind == "cerceve" and zone.age < zone.warn - 0.5:
			var middle: Vector2 = (zone.area as Rect2).get_center().move_toward(me, 175.0 * delta)
			zone.area = Rect2(middle - zone.area.size * 0.5, zone.area.size)
		if zone.age < zone.warn:
			continue
		if before < zone.warn:
			play({"akinti": "islak_boya", "silgi": "silgi", "cerceve": "tokat"}[zone.kind], 0.9, 60)
			jolt(3.0, 0.15)
			if zone.kind != "akinti":
				_steal(zone)
		if zone.age > zone.warn + zone.stay:
			if zone.kind == "akinti" and puddles.size() < 4 and randf() < 0.28:
				var area: Rect2 = zone.area
				var spot := Vector2(area.get_center().x, clampf(me.y + randf_range(-40, 40), FIELD.position.y + 44.0, FIELD.end.y - 44.0))
				puddles.append({"at": spot, "r": 26.0, "left": 6.5, "kind": "pembe" if puddles.size() % 2 == 0 else "turkuaz"})
			zones.erase(zone)
		elif (zone.area as Rect2).grow(-3.0).has_point(me):
			_struck(zone.kind, zone.area.get_center())


# Silgi oyuncunun çizimlerini de siler, çerçeve kendine alır.
func _steal(zone: Dictionary) -> void:
	for item: Dictionary in mine.duplicate():
		if item.kind != "simsek" and item.kind != "cizgi" and (zone.area as Rect2).has_point(item.at):
			mine.erase(item)
			fx.word(item.at, "SİLİNDİ" if zone.kind == "silgi" else "ÇERÇEVELENDİ", RetroUI.ACCENT_RED, 10)
			fx.burst(item.at, RetroUI.TEXT_LIGHT, 8, 110.0)


# ---------------------------------------------------------------- sahteler ve taklitçi

func _move_fakes(delta: float) -> void:
	if fakes.is_empty():
		return
	for i in fakes.size():
		var fake := fakes[i]
		fake.age += delta
		fake.at = (fake.at as Vector2).move_toward(fake.home + Vector2(sin(fake.age * 1.3 + i * 2.0) * 26.0, cos(fake.age * 1.7 + i) * 12.0), 240.0 * delta)
		fake.wait -= delta
		if fake.wait <= 0.0:
			fake.wait = 2.1
			_blob("damla", fake.at, (me - fake.at).normalized().rotated(_dice.randf_range(-0.2, 0.2)) * 130.0)
		if fake.real:
			at = fake.at
	# Sahteler bitti ya da oyuncu dokuz saniyede bulamadı.
	if fakes.size() == 1 or fakes[0].age > 9.0:
		fakes.clear()


func _move_eye(delta: float) -> void:
	if page < 1 or lesson > 0 or calm():
		return
	if not eye.is_empty():
		eye.left -= delta
		if eye.left <= 0.0:
			eye = {}
		return
	_eye_wait -= delta
	if _eye_wait <= 0.0 and foes.any(func(foe: Dictionary) -> bool: return foe.late <= 0.0):
		_hide_layer()


func _hide_layer() -> void:
	eye = {"left": 7.5, "at": EYE_AT}
	_eye_wait = 16.0
	seen["katman"] = true
	play("kilit", 1.3)
	fx.ring(EYE_AT, RetroUI.ACCENT_AMBER, 54.0, 0.35)
	fx.word(EYE_AT + Vector2(-88, 0), "KATMAN GİZLENDİ!", RetroUI.ACCENT_AMBER, 10)


func _open_eye() -> void:
	eye = {}
	var count := 0
	for foe: Dictionary in foes.duplicate():
		# Daha çıkmamış kopyalar yerinde kalır: göz yalnız görüneni geri verir.
		if foe.late > 0.0 or foe.mode == "vur" and foe.age > foe.warn:
			continue
		count += 1
		foes.erase(foe)
		var middle := _middle(foe)
		_send(middle, W3Cizgi.moved(foe.pts, -middle), CLAIM * 1.15, STROKES[foe.kind].tint if STROKES.has(foe.kind) else Color("3f7fe0"))
	fx.ring(EYE_AT, RetroUI.ACCENT_GREEN, 96.0, 0.4)
	fx.word(EYE_AT + Vector2(-96, 0), "KATMAN AÇILDI!" if count == 0 else "KATMAN AÇILDI x%d" % count, RetroUI.ACCENT_GREEN, 12)
	play("sihir", 1.2)
	# Üç ressam varken sersemlemez, yoksa yeni saldırı onların üstüne biner.
	if can_hurt() and move != Move.DAZE and fakes.is_empty():
		_daze()
		clock2 = DAZE_TIME - EYE_DAZE


func _move_puddles(delta: float) -> void:
	for p in puddles:
		p.left -= delta
	puddles = puddles.filter(func(p: Dictionary) -> bool: return p.left > 0.0)


func _puddle_at(spot: Vector2) -> String:
	for p in puddles:
		if (p.at as Vector2).distance_to(spot) <= float(p.r) + 6.0:
			return str(p.kind)
	return ""


func _move_mimic(delta: float) -> void:
	if mimic.is_empty():
		return
	mimic.left -= delta
	mimic.age += delta
	if mimic.left <= 0.0:
		fx.burst(twin(), RetroUI.ACCENT_RED, 18, 170.0)
		mimic = {}
	elif mimic.age > 1.2 and twin().distance_to(me) < 14.0:
		_struck("taklit", twin())


func twin() -> Vector2:
	return trail[maxi(0, trail.size() - LAG)] if not trail.is_empty() else me


# ---------------------------------------------------------------- ressamın aklı

func pace() -> float:
	return 1.0 + 0.1 * fury()


func _think(delta: float) -> void:
	face = -1.0 if me.x < at.x else 1.0
	match move:
		Move.OPEN:
			_float(delta)
			if clock2 > 1.5:
				_enter(Move.REST)
		Move.LESSON:
			_float(delta)
			if lesson == 4 and clock2 > 3.6:
				lesson = 0
				if SEEN not in game.progress.seen:
					game.progress.seen.append(SEEN)
				_enter(Move.REST)
		Move.REST:
			_float(delta)
			if clock2 * pace() > (1.0 if page < 2 else 0.7):
				_begin()
		Move.CAST:
			_float(delta)
			if clock2 * pace() > float(ATTACKS[casting].time) and fakes.is_empty():
				casting = ""
				_turns += 1
				if _turns % 5 == 0:
					_daze()
				else:
					_enter(Move.REST)
		Move.DAZE:
			if clock2 > DAZE_TIME:
				_enter(Move.REST)
		Move.TURN:
			at = at.lerp(FIELD.get_center() + Vector2(60, -10), 1.0 - exp(-4.0 * delta))
			if clock2 > 9.0 or cracks <= 0 and clock2 > 1.0:
				_next_form()
		Move.LAST:
			at = at.lerp(FIELD.get_center() + Vector2(150, 40), 1.0 - exp(-3.0 * delta))
			if line.is_empty():
				_idle += delta
			if not autograph.is_empty() and _idle > 1.7 or autograph.size() >= 6:
				_signed()
			elif autograph.is_empty() and _idle > 25.0:
				autograph.append(history[0].pts if not history.is_empty() else W3Cizgi.even(W3Cizgi.moved(Transform2D(0.0, Vector2.ONE * 40.0, 0.0, Vector2.ZERO) * W3Cizgi.sample("sarmal"), Vector2(260, 180))))
		Move.DYING:
			if clock2 > 4.2:
				clock2 = -1000.0
				won()


# Kasıla kasıla süzülür, oyuncuya mesafe bırakır.
func _float(delta: float) -> void:
	if not fakes.is_empty():
		return
	if at.distance_to(goal) < 8.0 or goal.distance_to(me) < 120.0:
		for i in 6:
			goal = Vector2(_dice.randf_range(90, 560), _dice.randf_range(95, 235))
			if goal.distance_to(me) > 170.0:
				break
	at = at.move_toward(goal, (52.0 + 22.0 * fury()) * delta)


func _begin() -> void:
	if _bag.is_empty():
		_bag.assign(POOLS[page])
		_bag.shuffle()
		# Form kendi yeni numarasıyla açılır.
		if _turns == 0:
			_bag.erase(POOLS[page][0])
			_bag.push_back(POOLS[page][0])
	casting = _bag.pop_back()
	_cast(casting)
	_enter(Move.CAST)
	# Can azaldıkça eski numaralar araya karışır.
	if randf() < (heat() - 0.35) * 0.9 + 0.3 * float(page == 2):
		_cast((EXTRAS[page] as Array).pick_random(), 1.1)
	speak("saldiri", false)


## late: ne kadar gecikmeli. Aynı saldırı her gelişinde bir basamak zorlaşır (0-2).
func _cast(what: String, late := 0.0) -> void:
	var level := mini(2, int(_levels.get(what, 0)))
	_levels[what] = level + 1
	seen[what] = true
	match what:
		"imza", "imza2":
			var many := 1 + int(level == 2) if what == "imza" else 3
			for i in many:
				_sign_at(me if i == 0 else Vector2(_dice.randf_range(150, 490), _dice.randf_range(90, 280)), late + i * 0.55)
		"cerceve":
			for i in 1 + level:
				_zone("cerceve", Rect2(at - Vector2(48, 42), Vector2(96, 84)), 1.75, 0.3, late + i * 0.7)
		"palet":
			for i in 1 + level:
				_blob("palet", at, (me - at).normalized().rotated((i - level * 0.5) * 0.5) * 205.0, late + 0.6 + i * 0.35)
		"kopya":
			for i in mini(1 + level, album.size()):
				_copy(album[i], late + i * 0.7)
		"suru":
			for i in mini(3, album.size()):
				_copy(album[i], late + i * 0.55)
		"hepsi":
			for i in album.size():
				_copy(album[i], late + i * 0.32, Vector2(_dice.randf_range(80, 560), _dice.randf_range(70, 290)))
		"akinti":
			var wide := FIELD.size.x / 10.0
			for wave in 1 + int(level > 0):
				# Kuru iki sütun hep oyuncunun yakınındadır.
				var dry := clampi(int((me.x - FIELD.position.x) / wide) + [-2, 2].pick_random(), 0, 8)
				for i in 10:
					if i != dry and i != dry + 1:
						_zone("akinti", Rect2(FIELD.position.x + wide * i, FIELD.position.y, wide, FIELD.size.y), 1.25 + 0.03 * i, 0.55, late + wave * 1.7)
		"silgi":
			var half := FIELD.size * 0.5
			var kept := randi() % 4
			var spare := (kept + 2) % 4 if level == 0 else -1
			for i in 4:
				if i != kept and i != spare:
					_zone("silgi", Rect2(FIELD.position + Vector2(half.x * float(i in [1, 2]), half.y * float(i in [2, 3])), half), 1.75, 0.25, late + 0.12 * i)
		"sahte":
			if fakes.is_empty() and late <= 0.0:
				var spots: Array[Vector2] = [Vector2(130, 110), Vector2(330, 95), Vector2(520, 130)]
				spots.shuffle()
				for i in 3:
					fakes.append({"at": at, "home": spots[i], "word": "SON(3)" if i == 0 else FAKES[i - 1], "real": i == 0, "wait": 1.4 + 0.7 * i, "age": 0.0})
				play("taslak_vur")
		"damla":
			for i in 2 + level:
				_drops(at, 9 + 2 * level, 105.0 + 15.0 * page, late + 0.5 + i * 0.5)
		"sen":
			mimic = {"left": 9.0 + 2.0 * level, "age": 0.0}
			play("boss_ciglik", 1.2, 100, -5.0)
		"gerial":
			for i in history.size():
				_strike(history[i].pts, 0.9, late + i * (0.42 - 0.06 * level))
			play("don", 0.8)
			shock = 0.8
		"tuval":
			# Önce eğilir, sonra baş aşağı.
			spin_goal = (0.17 if randf() < 0.5 else -0.17) if level == 0 else PI
			spin_left = 8.0
			play("cokus", 1.2, 100, -4.0)
			jolt(6.0, 0.4)


# İmza oyuncunun üstünden geçer; önce kurşun kalem, sonra aynı yoldan boya.
func _sign_at(middle: Vector2, late: float) -> void:
	middle = middle.clamp(FIELD.position + Vector2(130, 46), FIELD.end - Vector2(130, 46))
	var pts := PackedVector2Array()
	var way := 1.0 if at.x < middle.x else -1.0
	for i in 48:
		var t := i / 47.0
		var loop := t * TAU * 3.0
		pts.append(middle + Vector2(way * (230.0 * (t - 0.5) + 27.0 * sin(loop)), 6.0 - 34.0 * (1.0 - 0.45 * t) * cos(loop)))
	_foe("imza", pts, 1.05, "imza", {"left": 99.0, "late": late})


func _daze() -> void:
	casting = ""
	_enter(Move.DAZE)
	jolt(4.0, 0.2)
	play("cit", 0.6)
	speak("sersem")


## Saldırılar biter, ekran boşalır.
func _clear() -> void:
	foes.clear()
	blobs.clear()
	zones.clear()
	fakes.clear()
	mimic = {}
	eye = {}
	puddles.clear()
	spin_goal = 0.0
	spin_left = 0.0
	casting = ""


# ---------------------------------------------------------------- form arası ve son

func form_done() -> void:
	if move == Move.TURN:
		return
	_clear()
	mine.clear()
	backs.clear()
	cracks = 4
	heal(2)
	_enter(Move.TURN)
	speak("form")
	play("basyapit_ofke")
	jolt(6.0, 0.4)


# Form arasında ressama değen her çizik çerçevesini kırar.
func _crack(stroke: Dictionary) -> void:
	if clock2 < 0.4 or cracks <= 0 or stroke.long < 24.0 or W3Cizgi.gap(stroke.pts, at) > 52.0:
		return
	cracks -= 1
	scars.append(W3Cizgi.moved(stroke.pts, -at))
	fx.burst(at, Color("ffb13c"), 22, 240.0)
	fx.word(at - Vector2(0, 58), "ÇATIR!", RetroUI.ACCENT_AMBER, 14)
	play("kirildi", 1.1 - 0.1 * cracks)
	jolt(4.0, 0.2)
	glint = 0.1


func _next_form() -> void:
	page += 1
	hp = max_hp * page_top()
	game.set_deep_page(id, page)
	_bag.clear()
	_levels.clear()
	_turns = 0
	scars.clear()
	line.clear()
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
	mine.clear()
	backs.clear()
	line.clear()
	_idle = 0.0
	_enter(Move.LAST)
	say(Soz.pick("son", page), false)
	play("basyapit_olum")


# İmza kayda, ortası sıfırda ve en çok 1 birim yazılır.
func _signed() -> void:
	var all := PackedVector2Array()
	for part in autograph:
		all.append_array(part)
	var area := W3Cizgi.box(all)
	var scale_by := 1.0 / maxf(8.0, maxf(area.size.x, area.size.y) * 0.5)
	var saved := []
	for part in autograph:
		var row: Array = []
		for point in part:
			var spot := (point - area.get_center()) * scale_by
			row.append_array([snappedf(spot.x, 0.01), snappedf(spot.y, 0.01)])
		saved.append(row)
	game.progress.imza = saved
	_enter(Move.DYING)
	play("sihir", 0.9)
	fx.ring(area.get_center(), RetroUI.ACCENT_AMBER, 220.0, 0.8)


## Hile paneli ve denetim: bu formun canını bitirir.
func finish_page() -> void:
	lesson = 0
	if move in [Move.OPEN, Move.LESSON]:
		_enter(Move.REST)
	hurt(max_hp)


# ---------------------------------------------------------------- ders

func _teach(kind: String, crossed: int) -> void:
	match lesson:
		1:
			if kind == "cizgi" or kind == "zikzak":
				lesson = 2
				clock2 = 0.0
		2:
			if not shield.is_empty():
				lesson = 3
				var middle := (me + at) * 0.5
				var lines := album.filter(func(item: Dictionary) -> bool: return item.kind == "cizgi")
				var base_pts: PackedVector2Array = lines[0].pts if not lines.is_empty() else W3Cizgi.even(PackedVector2Array([Vector2(-30, 0), Vector2(30, 0)]))
				var pts := W3Cizgi.slop(base_pts, 0.5, _dice)
				_foe("cizgi", W3Cizgi.moved(pts, middle), 9999.0, "dur", {})
				speak("saldiri")
		3:
			if crossed > 0:
				lesson = 4
				clock2 = 0.0
				play("al")


# ---------------------------------------------------------------- robot

var _plan := PackedVector2Array()
var _plan_at := 0.0
var _rest := 0.0
var _next_kind := 0
var _blink := 0.0


## Orta karar oyuncu: üstüne gelen kopyayı çizer, yoksa sırayla bütün şekilleri dener.
func bot(delta: float) -> void:
	# İnsan gibi geç fark eder: yönünü ancak arada bir değiştirir.
	_blink -= delta
	if _blink <= 0.0:
		_blink = randf_range(0.18, 0.42)
		pad.move = _flee()
		pad.dash = _risk(me) > 0.8 and _dash_wait <= 0.0 and randf() < 0.5
	if _plan.is_empty():
		pad.fire = false
		_rest -= delta
		if _rest <= 0.0 and (ink > 0.45 or calm()):
			_plan = _bot_shape()
			_plan_at = 0.0
			pad.aim = view() * _plan[0]
			pad.tap = true
			pad.fire = true
		return
	_plan_at += 760.0 * delta
	var left := _plan_at
	var spot := _plan[-1]
	for i in range(1, _plan.size()):
		var part := _plan[i].distance_to(_plan[i - 1])
		if left < part:
			spot = _plan[i - 1].lerp(_plan[i], left / part)
			break
		left -= part
	pad.aim = view() * (spot + Vector2(randf_range(-1.2, 1.2), randf_range(-1.2, 1.2)))
	pad.fire = _plan_at < W3Cizgi.length(_plan)
	if not pad.fire:
		_plan.clear()
		_rest = randf_range(0.35, 0.75)


func _bot_shape() -> PackedVector2Array:
	if move == Move.LAST:
		return W3Cizgi.moved(Transform2D(0.0, Vector2.ONE * 40.0, 0.0, Vector2.ZERO) * W3Cizgi.sample("sarmal"), Vector2(220, 180))
	if move == Move.TURN:
		return PackedVector2Array([at + Vector2(-60, randf_range(-30, 30)), at + Vector2(60, randf_range(-30, 30))])
	if lesson == 2:
		return W3Cizgi.moved(Transform2D(0.0, Vector2.ONE * 34.0, 0.0, Vector2.ZERO) * W3Cizgi.sample("daire"), me)
	for foe in foes:
		if foe.late <= 0.0 and foe.age > 0.15 and (foe.mode != "vur" or foe.age < foe.warn - 0.3) and randf() < 0.75:
			var middle := _middle(foe)
			var side: Vector2 = (foe.pts[-1] - foe.pts[0]).orthogonal().normalized() * 34.0
			return PackedVector2Array([middle - side, middle + side])
	var kinds := W3Cizgi.KINDS
	_next_kind += 1
	var kind: String = kinds[_next_kind % kinds.size()] if lesson != 1 else "cizgi"
	var middle := me.lerp(at, 0.45)
	if kind == "cizgi":
		return PackedVector2Array([me.lerp(at, 0.15), me.lerp(at, 0.6)])
	if kind == "zikzak":
		middle = at + (me - at).normalized() * 70.0
	elif kind == "daire" and randf() < 0.4 and shield.is_empty():
		middle = me
	return W3Cizgi.moved(Transform2D(0.0, Vector2.ONE * 34.0, 0.0, Vector2.ZERO) * W3Cizgi.sample(kind), middle.clamp(FIELD.position + Vector2(40, 40), FIELD.end - Vector2(40, 40)))


func _risk(spot: Vector2) -> float:
	var sum := 0.0
	for foe in foes:
		if foe.late > 0.0 or foe.mode in ["kule", "dur"]:
			continue
		var near := W3Cizgi.gap(foe.pts, spot + (-(foe.vel as Vector2) * 0.25 if foe.mode == "yuvarlan" else Vector2.ZERO))
		sum += clampf(1.6 - near / 26.0, 0.0, 1.5)
	for blob in blobs:
		if blob.age > -0.3:
			sum += clampf(1.6 - Geometry2D.get_closest_point_to_segment(spot, blob.at, blob.at + blob.vel * 0.4).distance_to(spot) / 18.0, 0.0, 1.5)
	for zone in zones:
		if zone.age > 0.0 and (zone.area as Rect2).grow(5.0).has_point(spot):
			sum += 1.3
	if not mimic.is_empty():
		sum += clampf(1.4 - twin().distance_to(spot) / 30.0, 0.0, 1.2)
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
	return best.rotated(spin)


# ---------------------------------------------------------------- hızlı deneme (F2)

## Panelin düğmeleri: saldırıyı hemen başlatır ya da bir çizimi hazırlar.
func demo(what: String) -> void:
	if ATTACKS.has(what):
		for kind: String in ["zikzak", "ucgen", "sarmal"]:
			if album.size() < 5 and album.all(func(item: Dictionary) -> bool: return item.kind != kind):
				album.append({"kind": kind, "pts": W3Cizgi.even(Transform2D(0.0, Vector2.ONE * 34.0, 0.0, Vector2.ZERO) * W3Cizgi.sample(kind))})
		if history.is_empty():
			for i in 5:
				history.append({"kind": "zikzak", "pts": W3Cizgi.even(W3Cizgi.moved(Transform2D(0.4 * i, Vector2.ONE * 60.0, 0.0, Vector2.ZERO) * W3Cizgi.sample("zikzak"), Vector2(110 + 100 * i, 150 + 40 * (i % 3))))})
		lesson = 0
		_bag.append(what)
		_enter(Move.REST)
	elif what == "katman":
		page = maxi(page, 1)
		hp = max_hp * page_top()
		lesson = 0
		_clear()
		_enter(Move.REST)
		for i in 2:
			var pts := W3Cizgi.even(Transform2D(0.0, Vector2.ONE * 34.0, 0.0, Vector2.ZERO) * W3Cizgi.sample(["daire", "ucgen"][i]))
			_foe(["daire", "ucgen"][i], W3Cizgi.moved(pts, Vector2(210 + i * 190, 170)), 0.8, "dur", {"left": 13.0})
		_hide_layer()
		eye.left = 11.0
		puddles.append({"at": Vector2(210, 250), "r": 26.0, "left": 12.0, "kind": "pembe"})
		puddles.append({"at": Vector2(410, 250), "r": 26.0, "left": 12.0, "kind": "turkuaz"})
		game._music()
	elif what == "son":
		page = 2
		lesson = 0
		_enter(Move.REST)
		hurt(max_hp)
