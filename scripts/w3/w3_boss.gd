class_name W3Boss
extends W3BossSaldiri
## ÜCRETSİZ_FULL_KURULUM.EXE: her yenilgide biraz daha kesilen ve biraz daha deliren Kurulum Sihirbazı.
## Ana hareket MAKAS: sağ tık basılıyken zaman yavaşlar; çizilen çizgi Boss'un attığı her şeyi ikiye böler, yarımlar ona geri uçar. Tek çizgiye çok şey sığdıran çok acıtır.
## Makas (cuts) Boss'a bıçakla vurunca dolar. Kesmek komboyu uzatır, kombo makasın dolmasını hızlandırır; darbe yemek ve oyalanmak bozar.
## Üç form: 0 bütün pencere, 1 oyuncunun kestiği biçimde bantlı pencere, 2 yalnız ekran kafa. Form canı bitince (Move.CUT) pencere gerçekten kesilir.
## Her formun kendi saldırıları vardır (POOLS); can azaldıkça (heat) hız ve üst üste binen saldırı artar.

enum Move { OPEN, REST, CAST, SLAM, DRAG, DASH, STUCK, ROBOT, CUT, TURN, LAST, DYING }

## BLADE gücündeki bıçağa göre can (kapağı açan oyuncunun bıçağı; w3_check denge). Zayıf bıçakla can da aynı oranda azalır, güçlü bıçakla karekökü kadar artar.
const HEALTH := 108000.0
const BLADE := 131.0
const HOVER := 112.0
## Canın formlara dağılımı: delirmiş hali en uzunu.
const SHARES: Array[float] = [0.22, 0.25, 0.53]
const SEEN := "boss_makas"
const FORMS: Array[String] = ["KURULUM SİHİRBAZI", "YAMALI SÜRÜM", "YANIT VERMİYOR"]
## Formun kendi saldırıları ve üst üste binen eski numaralar.
const POOLS: Array[Array] = [["ileri", "el", "cubuk", "dusus"], ["madde", "cerez", "suruk", "sozlesme", "dusus"], ["laf", "atil", "hata", "kablo", "isin"]]
const EXTRAS: Array[Array] = [["el", "cubuk", "ileri"], ["ileri", "el", "cubuk", "madde"], ["laf", "el", "ileri", "cerez", "madde", "cubuk"]]

const MOST_CUTS := 5
## Bir bıçak darbesinin doldurduğu makas; kombo bunu FASTEST katına kadar çıkarır.
const BY_HIT := 0.065
const BY_COMBO := 0.22
const FASTEST := 4.0
const COMBO_TIME := 6.0
## Kesilen şeyin hasarı (bıçak katı). Aynı çizgideki her fazladan şey hepsini GAIN kadar, en çok MOST_GAIN katına güçlendirir.
const RETURN := 4.5
const GAIN := 0.25
const MOST_GAIN := 2.0
## Bu kadar şey kesen bir can kazanır.
const PATCH_EVERY := 10
## Çizgi Boss'un üstünden de geçerse.
const BODY_CUT := 4.0
const COUNTER := 18.0
const SAFE := 1.8
## Nişan alırken zamanın hızı ve en uzun nişan (gerçek saniye).
const AIM_PACE := 0.06
const AIM_LIMIT := 4.0
const HOLD := 0.2
## Form arasında pencereye atılan kesik sayısı ve süre.
const FREE: Array[int] = [3, 4]
const CUT_TIME := 9.0
const TITLES := {Move.SLAM: "PENCERE DÜŞÜYOR", Move.DRAG: "DONA DONA GEÇİYOR", Move.DASH: "ÇİZGİDEN ÇEKİL", Move.STUCK: "TAKILDI: ŞİMDİ VUR!"}
const QUIZ: Array[String] = ["KOYUNU KES", "BALIĞI KES", "KÖPEĞİ KES", "ROBOTU KES"]

var hp := HEALTH
var max_hp := HEALTH
## Son form (müzik ve renk buna bakar).
var rage := false
var mark := 0.0
var move := Move.OPEN
## Hamlenin içinde geçen süre.
var clock := 0.0
var face := -1
var vel := Vector2.ZERO
var cuts := 1.0
var combo := 0
var combo_left := 0.0
## Form arasındaki bedava kesikler ve bu arada kesilen pay.
var free := 0
var carved := 0.0
var boxes: Array[Dictionary] = []
var asked := 0
var casting := ""
## Son formun atılması: {from, to, left, go}
var dash := {}
## Bir anda yer değiştirince kalan görüntüler: {at, left, full}
var ghosts: Array[Dictionary] = []
## Pencerede kalan makas izleri (yerel): {a, b}
var scars: Array[Dictionary] = []
## Konuşma: {text, left, age, loud}
var speech := {}
## Nişan
var aiming := false
var aim_from := Vector2.ZERO
var mouse := Vector2.ZERO
## Atılan son kesikler (görünüş için): {from, to, left}
var lines: Array[Dictionary] = []
var note := ""
var note_left := 0.0
## 0 yok; 1 çiz, 2 makas doldur, 3 hazır
var lesson := 0
## Denetim ve kayıt için sayaçlar.
var tally := {"slices": 0, "cut": 0, "best": 0, "combo": 0, "hits": 0, "counters": 0, "by": {}, "seen": {}}
var flash := 0.0
## Bıçak değdi: hafif parlar (her vuruşta beyazlaşan pencere gözü yorar).
var glint := 0.0
## Son bir anda görüntünün ne kadar koptuğu (0-1, yalnız görünüş).
var shock := 0.0
var _blame := ""
var _held := false
var _asks := false
var _aim_time := 0.0
var _hold := 0.0
var _cutting := {}
var _bag: Array[String] = []
var _levels := {}
var _turns := 0
var _down := false
var _slams := 0
var _drag_way := 1.0
var _drag_last := 0.0
var _dashes := 0
var _hop := 0.0
var _spot := Vector2.ZERO
var _quizzed := false
var _age := 0.0
var _rot := 0.0
var _echoes: Array[Dictionary] = []
var _again: Array[Dictionary] = []
var _end_angle := 0.0
var _spoken := 0.0
var _full: Sprite2D
var _look: W3BossCizim


func setup(to_game: W3Game, at: Vector2, from_page := 0) -> void:
	game = to_game
	var ratio := maxf(1.0, game.progress.damage()) / BLADE
	max_hp = HEALTH * (ratio if ratio < 1.0 else sqrt(ratio)) * (1.0 + 0.8 * minf(6.0, game.progress.boss_wins))
	page = from_page
	hp = max_hp * page_top()
	rage = page == 2
	z_index = 6
	position = Vector2(at.x, ground() - HOVER)
	new_window()
	# Yenilip geri gelen, sayfanın kesilmiş halini bulur.
	if page > 0:
		_carve(page - 1)
		chunks.clear()
	if SEEN not in game.progress.seen and page == 0:
		lesson = 1
	_full = W3Art.sprite("boss_kafa")
	_full.visible = false
	add_child(_full)
	if not game.quiet:
		_look = W3BossCizim.new()
		_look.setup(self)
		add_child(_look)


func center() -> Vector2:
	return position


## Bu formun ne kadarı eridi (0-1).
func heat() -> float:
	return clampf(1.0 - (hp - page_floor()) / (max_hp * SHARES[page]), 0.0, 1.0)


## Deliliğin tamamı (0-3): görünüş, hız ve üst üste binme buna bakar.
func fury() -> float:
	return page + heat()


func pace() -> float:
	return 1.0 + 0.09 * fury()


## Alınan hasarın çarpanı: takılıyken yumuşar.
func softness() -> float:
	return 2.0 if move == Move.STUCK else 1.0


func bare() -> bool:
	return move == Move.LAST or move == Move.DYING


func can_hurt() -> bool:
	return not move in [Move.OPEN, Move.TURN, Move.ROBOT, Move.CUT, Move.LAST, Move.DYING] and lesson != 1


## Üst yazı: {text, tint}
func title() -> Dictionary:
	if move == Move.CAST and casting != "":
		return {"text": ATTACKS[casting].name, "tint": ATTACKS[casting].tint}
	if move == Move.ROBOT:
		return {"text": "ROBOT MUSUN?  " + QUIZ[asked], "tint": Color("8db8ff")}
	return {"text": TITLES[move], "tint": Color("ff8b7a") if move != Move.STUCK else Color("f7c331")} if TITLES.has(move) else {}


## Ekranın ortasındaki yönerge (ders, form arası ve son kesik).
func banner() -> String:
	match lesson:
		1: return "SAĞ TIKI BASILI TUT, DÜĞMELERİN ÜSTÜNDEN ÇEK, BIRAK"
		2: return "BOSS'A SOL TIKLA VUR: MAKAS DOLAR"
		3: return "KESTİKÇE KOMBO UZAR, KOMBO MAKASI HIZLANDIRIR. BAŞLIYOR!"
	if move == Move.CUT and clock > 0.5:
		return "ŞİMDİ PENCEREYİ KES: %d KESİK" % free
	if move == Move.LAST and clock > 0.9:
		return "SON KESİK: SAĞ TIKLA ORTADAN İKİYE BÖL"
	return ""


func speak(kind: String, sure := true) -> void:
	if not sure and (not speech.is_empty() or randf() > 0.35 + 0.3 * page):
		return
	var words := W3BossSoz.pick(kind, page)
	speech = {"text": words, "left": 1.5 + 0.045 * words.length(), "age": 0.0, "loud": page == 2 or kind == "form"}
	_spoken = 0.0
	if page == 2:
		shock = maxf(shock, 0.5)
	elif page == 1:
		shock = maxf(shock, 0.3 * heat())


# ---------------------------------------------------------------- hasar

func hurt(amount: float, _way: Vector2, _word := "") -> void:
	if not can_hurt():
		return
	amount *= softness()
	glint = 0.07
	game.rules.fire(game.arena.rules, "boss_hurt", self, amount)
	_lose(amount)


func rot(amount: float) -> void:
	if not can_hurt():
		return
	_rot += amount
	if _rot > max_hp * 0.01:
		game.fx.word(position + Vector2(0, -50), W3Progress.short(_rot), W3Rules.tint("bulasma"), 9)
		_rot = 0.0
	_lose(amount)


## TEKRAR: vuruşun yankısı.
func echo(amount: float) -> void:
	if _echoes.size() < 30:
		_echoes.append({"left": 1.0, "amount": amount})


## TEKRAR: aynı çizgi bir saniye sonra bedavaya bir daha keser.
func again(from: Vector2, to: Vector2) -> void:
	if _again.size() < 3:
		_again.append({"left": 1.0, "from": from, "to": to})


## Bu formun başındaki can payı.
func page_top() -> float:
	return [1.0, 1.0 - SHARES[0], SHARES[2]][page]


func page_floor() -> float:
	return max_hp * (page_top() - SHARES[page]) if page < 2 else 0.0


# Hasar formun dibini aşmaz: her form ayrı biter.
func _lose(amount: float) -> void:
	if not can_hurt():
		return
	hp = maxf(page_floor(), hp - amount)
	if hp <= page_floor() + 0.01:
		if page < 2:
			_open_cut()
		else:
			hp = 0.0
			_calm()
			cuts = MOST_CUTS
			speak("form")
			game.audio.play("ofke", 0.6)
			_enter(Move.LAST)


## Hile paneli ve denetim: bütün canı bitirir, son kesiğe geçer.
func finish() -> void:
	lesson = 0
	page = 2
	rage = true
	parts.clear()
	tapes.clear()
	measure()
	move = Move.REST
	_lose(max_hp * 4.0)


func player_hit() -> void:
	tally.hits += 1
	var who := _blame if _blame != "" else "yavru"
	tally.by[who] = tally.by.get(who, 0) + 1
	# Aynı anda gelen saldırılar üst üste can yemesin.
	game.player.safe = maxf(game.player.safe, SAFE)
	combo /= 2
	aiming = false
	speak("vurdu")
	game.arena.hit_player()


# Saldırı oyuncuya değdi; kimin değdirdiği sayılır.
func _bite(who: String, from: Vector2, power: float) -> void:
	_blame = who
	game.shove(from, power)
	_blame = ""


func _chunk_bites(chunk: Dictionary) -> void:
	_bite("parca", chunk.at, 1.0)


func charge(amount: float) -> void:
	var before := int(cuts + 0.001)
	cuts = minf(MOST_CUTS, cuts + amount)
	if int(cuts + 0.001) > before:
		game.audio.play("makas", 0.9 + 0.08 * int(cuts), 60)
		game.fx.ring(game.player.center(), Color("eef2ff"), 26.0, 0.25)


## Kombonun makası doldurma hızı.
func speed() -> float:
	return minf(FASTEST, 1.0 + BY_COMBO * combo)


func _link(count: int) -> void:
	combo += count
	combo_left = COMBO_TIME
	tally.combo = maxi(tally.combo, combo)


## Bıçak savruldu: bacaklı parçalar, soru kutuları ve gövde. Uçan saldırılara bıçak işlemez.
func strike(from: Vector2, angle: float, far: float, spread: float, amount: float, struck: Array) -> int:
	var landed := 0
	var way := Vector2.from_angle(angle)
	for chunk: Dictionary in chunks.duplicate():
		if chunk.id in struck or not chunk.wild or chunk.state == "fall" or not W3Game._in_arc(chunk_box(chunk), from, angle, far, spread):
			continue
		struck.append(chunk.id)
		landed += 1
		chunk.hit = 0.35
		chunk.life -= 1
		game.fx.burst(chunk.at, Color("f3efff"), 6, 130.0, way * 60.0)
		game.audio.play("et_1", 1.2)
		if chunk.life <= 0:
			_send_chunk(chunk, 1.0)
	for item: Dictionary in boxes.duplicate():
		if item.id in struck or not W3Game._in_arc(Rect2(item.at - Vector2(26, 26), Vector2(52, 52)), from, angle, far, spread):
			continue
		struck.append(item.id)
		_answer(item.pick == asked, item.at)
		return landed + 1
	if "govde" in struck:
		return landed
	var spot := _reach_body(from, angle, far, spread)
	if not spot.is_finite():
		return landed
	if move == Move.LAST:
		if clock > 2.5:
			struck.append("govde")
			_split_wizard(angle)
			return landed + 1
		return landed
	struck.append("govde")
	if move == Move.ROBOT:
		game.audio.play("ret", 1.0, 200)
		game.fx.word(spot, "ÖNCE SORU", Color("8db8ff"), 9)
		return landed + 1
	if not can_hurt():
		return landed
	var crit := game._crits()
	var blow := amount * (2.5 if crit else 1.0)
	game._impact(spot, blow * softness(), crit, false)
	charge(BY_HIT * speed())
	if combo > 0:
		combo_left = minf(COMBO_TIME, combo_left + 0.3)
	hurt(blow, way)
	return landed + 1


# Bıçağın gövdede değdiği yer; değmezse INF.
func _reach_body(from: Vector2, angle: float, far: float, spread: float) -> Vector2:
	var best := Vector2.INF
	var where := pose()
	var shapes: Array[PackedVector2Array] = [where * (quad(HEAD) if page == 2 else Transform2D(0.0, Vector2(0, -2)) * quad(Vector2(46, 56)))]
	for part in parts:
		shapes.append((where * (part.xf as Transform2D)) * (part.poly as PackedVector2Array))
	for shape in shapes:
		var spot := _nearest(shape, from)
		var gap := spot - from
		if gap.length() > far or gap.length() > 9.0 and absf(angle_difference(gap.angle(), angle)) > spread:
			continue
		if not best.is_finite() or gap.length() < best.distance_to(from):
			best = spot
	return best if not best.is_finite() or best.distance_to(from) > 3.0 else from + Vector2.from_angle(angle) * 14.0


static func _nearest(poly: PackedVector2Array, from: Vector2) -> Vector2:
	if Geometry2D.is_point_in_polygon(from, poly):
		return from
	var best := Vector2.INF
	for i in poly.size():
		var spot := Geometry2D.get_closest_point_to_segment(from, poly[i], poly[(i + 1) % poly.size()])
		if not best.is_finite() or spot.distance_squared_to(from) < best.distance_squared_to(from):
			best = spot
	return best


# Yakalanan bacaklı parça Boss'a döner.
func _send_chunk(chunk: Dictionary, gain: float) -> void:
	chunks.erase(chunk)
	game.fx.burst(chunk.at, Color("c3bddb"), 14, 200.0)
	halves.append({"sheet": "boss_yama", "frame": 0, "poly": quad(Vector2(40, 28)), "mirror": Vector2.ONE, "at": chunk.at, "rot": chunk.rot, "vel": Vector2(0, -160), "spin": 7.0, "age": 0.0, "gain": gain, "size": chunk.size, "again": false})


func _returned(half: Dictionary) -> void:
	game.fx.burst(half.at, Color("fff3c0"), 9, 190.0)
	if not can_hurt():
		return
	var blow: float = game.progress.damage() * RETURN * half.gain * half.size * half.size
	game.audio.play("tokat", 1.0 + 0.04 * minf(12.0, combo), 40)
	game.jolt(2.6, 0.12)
	game.fx.word(half.at, W3Progress.short(blow * softness()), Color("8db8ff"), 11 + mini(5, int(half.gain * 3.0)))
	flash = 0.06
	# YUVARLA: yarım seker, bir daha vurur.
	if game.arena.has_rule("yuvarla") and not half.again:
		half.again = true
		half.age = 0.0
		half.vel = Vector2(randf_range(-260, 260), -240.0)
		halves.append(half)
	hurt(blow, Vector2.UP)


func _landed(chunk: Dictionary) -> void:
	game.jolt(2.0 + minf(5.0, chunk.share * 16.0), 0.16)
	game.audio.play("cokus" if chunk.share > 0.2 else "tas", 1.0 if chunk.share > 0.2 else 0.8, 60)
	game.fx.dust(Vector2(chunk.at.x, ground()), 0.0, 4 + int(chunk.share * 40.0))


# ---------------------------------------------------------------- makas

func can_aim() -> bool:
	if _hold > 0.0 or game.player.stun > 0.0:
		return false
	return move == Move.LAST and clock > 0.5 or move == Move.CUT and free > 0 and clock > 0.4 or (can_hurt() or lesson == 1 and move == Move.REST) and cuts >= 0.999


## Her karede fareyi okur (W3Game._read_input).
func read(at: Vector2, held: bool) -> void:
	mouse = at
	if held and not _held:
		_asks = true
		if can_hurt() and cuts < 0.999:
			_asks = false
			deny("MAKAS BOŞ: BOSS'A VUR")
	_asks = _asks and held
	# Sersemken basılan sağ tık boşa gitmez: kendine gelince nişan başlar.
	if _asks and can_aim():
		_asks = false
		aiming = true
		aim_from = at
		_aim_time = 0.0
		game.audio.play("yavas")
	elif aiming and not held:
		aiming = false
		if aim_from.distance_to(mouse) > 14.0:
			slice(aim_from, mouse)
	_held = held


func stop_aim() -> void:
	aiming = false
	_held = false
	_asks = false


func deny(why: String) -> void:
	note = why
	note_left = 1.4
	game.audio.play("ret", 1.0, 300)


## Zamanın hızı: nişanda yavaş, kesik inerken durur. real: gerçek süre.
func tempo(real: float) -> float:
	note_left -= real
	for i in range(lines.size() - 1, -1, -1):
		lines[i].left -= real
		if lines[i].left <= 0.0:
			lines.remove_at(i)
	if _hold > 0.0:
		_hold -= real
		if _hold > 0.0:
			return 0.0
		_finish_slice()
	if aiming:
		_aim_time += real
		if _aim_time > AIM_LIMIT and not _patient():
			aiming = false
			deny("ELİN YORULDU")
		return AIM_PACE
	return 1.0


# Derste, form arasında ve son kesikte nişan süresizdir.
func _patient() -> bool:
	return lesson > 0 or move == Move.CUT or move == Move.LAST


func aim_left() -> float:
	return 1.0 if _patient() else 1.0 - clampf(_aim_time / AIM_LIMIT, 0.0, 1.0)


## Çizginin şimdi keseceği şeyler: {shots, chunks, body}
func hits(from: Vector2, to: Vector2) -> Dictionary:
	var list: Array[Dictionary] = []
	for shot in shots:
		if soft(shot) and crosses(shot, from, to):
			list.append(shot)
	var wild: Array[Dictionary] = []
	for chunk in chunks:
		if chunk.wild and Geometry2D.get_closest_point_to_segment(chunk.at, from, to).distance_to(chunk.at) < 26.0:
			wild.append(chunk)
	return {"shots": list, "chunks": wild, "body": can_hurt() and _on_body(from, to)}


## Aynı çizgide bu kadar şey kesmenin çarpanı.
static func bonus(count: int) -> float:
	return minf(MOST_GAIN, 1.0 + GAIN * maxi(0, count - 1))


func _on_body(from: Vector2, to: Vector2) -> bool:
	var near := Geometry2D.get_closest_point_to_segment(position, from, to)
	return near.distance_to(position) < (30.0 if page == 2 else 34.0)


## Makası çeker. Form arasında pencereyi, dövüşte uçan her şeyi keser. Boşa çizildiyse false.
func slice(from: Vector2, to: Vector2) -> bool:
	if move == Move.LAST:
		var near := Geometry2D.get_closest_point_to_segment_uncapped(position, from, to)
		if near.distance_to(position) > 46.0:
			deny("ÜSTÜNDEN ÇİZ")
			return false
		_dash_through(from, to)
		_split_wizard((to - from).angle())
		return true
	if move == Move.CUT:
		return _slice_window(from, to)
	if not can_aim():
		return false
	var found := hits(from, to)
	if found.shots.is_empty() and found.chunks.is_empty() and not found.body:
		deny("BOŞA ÇİZDİN")
		return false
	cuts = maxf(0.0, cuts - 1.0)
	_dash_through(from, to)
	_cutting = {"from": from, "to": to, "pay": 1.0}
	game.audio.play("dilim", 1.0 + 0.03 * minf(10.0, combo))
	if game.quiet:
		_finish_slice()
	else:
		_hold = HOLD
	return true


func _slice_window(from: Vector2, to: Vector2) -> bool:
	var plan := split(from, to)
	if free <= 0 or plan.share < 0.006:
		deny("PENCEREDEN GEÇİR")
		return false
	free -= 1
	_dash_through(from, to)
	_cutting = {"plan": plan, "from": from, "to": to, "pay": 1.0}
	game.audio.play("dilim", 0.8)
	if game.quiet:
		_finish_slice()
	else:
		_hold = HOLD * 1.4
	return true


# Disket çizginin öbür ucundan çıkar.
func _dash_through(from: Vector2, to: Vector2) -> void:
	var way := (to - from).normalized()
	var pit := game.arena.data.area.grow_individual(-14, -44, -14, 0)
	var start := (from - way * 14.0).clamp(pit.position, pit.end)
	var end := (to + way * 18.0).clamp(pit.position, pit.end)
	var over := 330.0 if move == Move.CUT else 34.0
	lines.append({"from": from - way * over, "to": to + way * over, "left": 0.42})
	var me := game.player
	if not game.quiet:
		for i in 7:
			me._trail.append({"at": me.position.lerp(start, i / 6.0) if i < 3 else start.lerp(end, (i - 2) / 4.0), "frame": 20, "face": 1 if way.x >= 0.0 else -1, "life": 0.18 + 0.03 * i})
	me.position = Vector2(end.x, minf(end.y + W3Player.TALL * 0.5, ground()))
	me.vel = Vector2(way.x * 120.0, minf(-60.0, way.y * 120.0))
	me.face = 1 if way.x >= 0.0 else -1
	me.grounded = false
	me.climbing = false
	me.safe = maxf(me.safe, 0.75)


func _finish_slice() -> void:
	var cut := _cutting
	_cutting = {}
	if cut.is_empty():
		return
	if cut.has("plan"):
		_drop_window(cut.plan)
		return
	var from: Vector2 = cut.from
	var to: Vector2 = cut.to
	var found := hits(from, to)
	var count: int = found.shots.size() + found.chunks.size()
	var gain: float = bonus(count) * cut.pay
	for shot: Dictionary in found.shots:
		game.fx.burst(shot.at, Color.WHITE, 7, 170.0)
		halve(shot, from, to, gain)
	for chunk: Dictionary in found.chunks:
		_send_chunk(chunk, gain)
	for item: W3Prey in game.arena.prey.duplicate():
		if not item.gone and Geometry2D.get_closest_point_to_segment(item.center(), from, to).distance_to(item.center()) < 22.0:
			item.hurt(game.progress.damage() * 4.0, Vector2.UP)
			count += 1
	tally.slices += 1
	if (tally.cut + count) / PATCH_EVERY > tally.cut / PATCH_EVERY and lesson == 0:
		game.arena.heal()
	tally.cut += count
	tally.best = maxi(tally.best, count)
	_link(count + int(found.body))
	game.jolt(3.0 + 1.5 * minf(5.0, count), 0.25)
	if count > 0:
		game.audio.play("kesildi", 0.9 + 0.06 * minf(8.0, count))
		speak("kesildi", false)
	if count >= 2:
		game.fx.word((from + to) * 0.5 - Vector2(0, 26), "%d'Lİ KESİK!  x%.1f" % [count, gain] if count in [2, 5, 7, 8] else ("%d'LÜ KESİK!  x%.1f" % [count, gain] if count in [3, 4] else "%d TANE BİRDEN!  x%.1f" % [count, gain]), Color.WHITE, 13 + mini(7, count), 1.2)
	if found.body:
		_cut_body(from, to, cut.pay)
	if cut.pay >= 1.0:
		game.rules.fire(game.arena.rules, "sliced", self, cut)


# Çizgi Boss'un üstünden geçti: iz bırakır. Son formda atılırken yakalanırsa sersemler.
func _cut_body(from: Vector2, to: Vector2, pay: float) -> void:
	var blow := game.progress.damage() * BODY_CUT * pay
	var back := pose().affine_inverse()
	scars.append({"a": back * from, "b": back * to})
	if scars.size() > 7:
		scars.pop_front()
	flash = 0.1
	if move == Move.DASH:
		tally.counters += 1
		blow = game.progress.damage() * COUNTER * pay
		_link(3)
		game.fx.word(position - Vector2(0, 46), "KARŞI KESİK!", Color("ffd35a"), 20, 1.3)
		game.fx.ring(position, Color("ffd35a"), 90.0, 0.4)
		game.jolt(8.0, 0.4)
		game.freeze(0.12)
		dash = {}
		_enter(Move.STUCK)
	game.fx.word(position - Vector2(0, 20), W3Progress.short(blow * softness()), RetroUI.ACCENT_AMBER, 15, 1.0)
	hurt(blow, Vector2.UP)


# ---------------------------------------------------------------- form arası: pencere gerçekten kesilir

func _open_cut() -> void:
	_calm()
	for chunk: Dictionary in chunks.duplicate():
		_crumble(chunk)
	_enter(Move.CUT)
	free = FREE[page]
	carved = 0.0
	cuts = maxf(cuts, 1.0)
	speak("form")
	game.audio.play("yuzde", 0.8)
	game.jolt(6.0, 0.5)
	game.freeze(0.14)


func _drop_window(plan: Dictionary) -> void:
	var side: Vector2 = pose().basis_xform(-(plan.normal as Vector2))
	var chunk := tear(plan, side * 95.0 + Vector2(0, -110))
	carved += plan.share
	combo_left = COMBO_TIME
	_link(1)
	flash = 0.12
	var spot: Vector2 = chunk.at if not chunk.is_empty() else position
	game.audio.play("kesildi", 0.8)
	game.jolt(5.0 + 14.0 * plan.share, 0.4)
	game.fx.burst(spot, Color.WHITE, 20 + int(plan.share * 70.0), 280.0)
	game.fx.word(spot - Vector2(0, 16), "%%%d KOPTU" % roundi(plan.share * 100.0), RetroUI.ACCENT_AMBER, 17, 1.2)
	if plan.core:
		game.fx.word(position - Vector2(0, 62), "KALBİNDEN!", Color.WHITE, 16, 1.2)
	speak("kesildi")
	if free <= 0 or body_share() < 0.05:
		clock = maxf(clock, CUT_TIME - 0.7)


# Oyuncu az kestiyse pencere kendi kendine de dağılır; son forma geçerken hiçbir şey kalmaz.
func _carve(from_page: int) -> void:
	for i in 12:
		if from_page > 0 or body_share() <= 0.72:
			break
		var way := Vector2.from_angle(randf() * TAU)
		var at := pose() * (way * randf_range(40.0, 74.0))
		var plan := split(at, at + way.orthogonal() * 40.0)
		if plan.share > 0.03 and plan.share < 0.4:
			tear(plan, way * 90.0 + Vector2(0, -120))
	if from_page > 0:
		for part in parts:
			for poly in _shatter(part.poly):
				var list: Array[Dictionary] = [{"poly": poly, "xf": part.xf, "page": part.page}]
				var out := (part.xf as Transform2D) * middle(poly)
				drop_chunk(list, Vector2(out.x * 2.4 + randf_range(-50, 50), randf_range(-240, -110)))
		parts.clear()
		tapes.clear()
	repaint(from_page + 1)
	measure()


# Büyük parça rastgele çizgilerden kırılır.
func _shatter(poly: PackedVector2Array) -> Array[PackedVector2Array]:
	var pieces: Array[PackedVector2Array] = [poly]
	for i in 3:
		var at := Vector2(randf_range(-50, 50), randf_range(-26, 26))
		var side := Vector2.from_angle(randf_range(-0.5, 0.5) + (PI * 0.5 if i == 1 else 0.0))
		var next: Array[PackedVector2Array] = []
		for piece in pieces:
			var pair: Array[PackedVector2Array] = [clip(piece, at, side), clip(piece, at, -side)]
			if area(piece) < 3000.0 or pair.any(func(half: PackedVector2Array) -> bool: return half.size() < 3 or area(half) < 260.0):
				next.append(piece)
			else:
				next.append_array(pair)
		pieces = next
	return pieces


# Kesme süresi bitti: Boss çığlık atar, yeni biçimine girer.
func _close_cut() -> void:
	aiming = false
	page += 1
	rage = page == 2
	_carve(page - 1)
	scars.clear()
	_enter(Move.TURN)
	game.audio.play("boss_ciglik" if page == 2 else "ofke")
	game.jolt(9.0, 0.9)
	shock = 1.0
	game.audio.play("bant", 0.9)
	game.fx.ring(position, Color.WHITE, 180.0, 0.6)
	game.arena.reached = maxi(game.arena.reached, page)
	for i in page:
		game.arena.heal()
	if carved > 0.55:
		game.fx.word(position - Vector2(0, 80), "TEMİZ KESİM!", RetroUI.ACCENT_GREEN, 14, 1.4)
		game.arena.heal()
	# Yamalı formda kestiğin en büyük üç parça peşine düşer.
	if page == 1:
		var big := chunks.duplicate()
		big.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.share > b.share)
		for i in big.size():
			if i < 3 and big[i].share > 0.02:
				big[i].wild = true
				if big[i].state == "lie":
					big[i].state = "run"
					big[i].age = 0.0
	_bag.clear()
	_turns = 0
	_quizzed = false
	game._music()
	if rage:
		game.tell(&"rage")


# Havada ne varsa silinir.
func _calm() -> void:
	aiming = false
	_hold = 0.0
	_cutting = {}
	for shot in shots:
		if shot.wait <= 0.0:
			game.fx.burst(shot.at, Color("cfc6ff"), 5, 110.0)
	shots.clear()
	halves.clear()
	boxes.clear()
	casting = ""
	dash = {}
	_echoes.clear()
	_again.clear()


# ---------------------------------------------------------------- hamleler

func _enter(to: Move) -> void:
	move = to
	clock = 0.0
	dash = {}
	match to:
		Move.OPEN:
			game.audio.play("pencere", 0.8)
			speak("basla")
		Move.SLAM:
			_down = false
			_slams = 0
			game.audio.play("sihir", 0.8, 100)
		Move.DRAG:
			_drag_way = -1.0 if position.x > 0.0 else 1.0
			_drag_last = INF
			game.audio.play("cakis_uyari", 0.9, 100)
		Move.DASH:
			_dashes = 0
			_lock_dash()
		Move.STUCK:
			game.audio.play("yuzde")
			speak("takildi")
			game.tell(&"stuck")
		Move.ROBOT:
			game.audio.play("odak", 0.8)
			var picks := [0, 1, 2, 3]
			picks.shuffle()
			asked = picks[randi() % 3]
			boxes.clear()
			for i in 3:
				_serial += 1
				boxes.append({"id": "k%d" % _serial, "at": Vector2(-190.0 + 190.0 * i, ground() - 42.0), "pick": picks[i]})


func _rest_time() -> float:
	return lerpf([0.9, 0.6, 0.38][page], [0.5, 0.3, 0.12][page], heat())


# Sıradaki hamle torbadan çekilir: aynı saldırı, ötekiler gelmeden bir daha gelmez. Beş hamlede bir takılır.
func _next() -> void:
	_turns += 1
	if _turns % 6 == 0:
		_enter(Move.STUCK)
		return
	if page == 1 and not _quizzed and heat() > 0.45:
		_quizzed = true
		_enter(Move.ROBOT)
		return
	if _bag.is_empty():
		_bag.assign(POOLS[page])
		_bag.shuffle()
	var id: String = _bag.pop_back()
	var level: int = mini(2, _levels.get(id, 0))
	_levels[id] = _levels.get(id, 0) + 1
	tally.seen[id] = tally.seen.get(id, 0) + 1
	speak("saldiri", page == 2)
	match id:
		"dusus":
			_enter(Move.SLAM)
		"suruk":
			_enter(Move.DRAG)
		"atil":
			_enter(Move.DASH)
		_:
			casting = id
			_enter(Move.CAST)
			_cast(id, level)
			game.audio.play("ileri" if id == "ileri" else "sihir", 1.0 + 0.1 * page, 100)
	# Kaos: can azaldıkça eski numaralar araya karışır. Mavi ekran tek başına gelir: zaten yer dar.
	if id == "isin":
		return
	var chance: float = [0.3, 0.55, 0.85][page] * lerpf(0.3, 1.0, heat())
	var late := 1.0
	for i in (2 if fury() > 2.55 else 1):
		if randf() < chance:
			var extra: String = EXTRAS[page].pick_random()
			if extra != id:
				_cast(extra, 0, late)
		late += 1.0


func _level(id: String) -> int:
	return clampi(_levels.get(id, 0) - 1, 0, 2)


func tick(delta: float) -> void:
	_age += delta
	flash = maxf(0.0, flash - delta)
	glint = maxf(0.0, glint - delta)
	shock = move_toward(shock, 0.0, delta * 1.6)
	clock += delta * (pace() if move != Move.CUT else 1.0)
	_tick_speech(delta)
	for i in range(ghosts.size() - 1, -1, -1):
		ghosts[i].left -= delta
		if ghosts[i].left <= 0.0:
			ghosts.remove_at(i)
	if combo > 0 and move != Move.CUT and move != Move.TURN:
		combo_left -= delta
		if combo_left <= 0.0:
			combo = 0
	if lesson > 0:
		_tick_lesson()
	if not move in [Move.SLAM, Move.DYING]:
		face = 1 if game.player.position.x > position.x else -1
	match move:
		Move.OPEN:
			if clock > 1.1:
				_enter(Move.REST)
		Move.REST:
			if clock > _rest_time() and lesson == 0:
				_next()
		Move.CAST:
			if clock > ATTACKS[casting].time * (0.82 if page == 2 else 1.0):
				_enter(Move.REST)
		Move.SLAM:
			_tick_slam(delta)
		Move.DRAG:
			_tick_drag(delta)
		Move.DASH:
			_tick_dash(delta)
		Move.STUCK:
			if clock > (3.6 if page < 2 else 3.0):
				_enter(Move.REST)
		Move.ROBOT:
			if clock > 9.0:
				_answer(false, position)
		Move.CUT:
			if clock > CUT_TIME:
				_close_cut()
		Move.TURN:
			if clock > 1.5:
				_enter(Move.OPEN)
		Move.DYING:
			if fmod(clock, 0.12) < delta:
				game.fx.burst(position + Vector2(randf_range(-34, 34), randf_range(-30, 30)), Color("ff5a5a"), 12, 190.0)
			if clock > 1.0:
				_die()
				return
	if not move in [Move.SLAM, Move.DRAG, Move.DASH]:
		if page == 2 and not move in [Move.STUCK, Move.TURN, Move.LAST, Move.DYING]:
			_twitch(delta)
		else:
			_hover(delta)
	tick_chunks(delta)
	_move_shots(delta)
	_tick_halves(delta)
	for i in range(_echoes.size() - 1, -1, -1):
		_echoes[i].left -= delta
		if _echoes[i].left <= 0.0:
			var blow: float = _echoes[i].amount
			_echoes.remove_at(i)
			game.fx.slash(position, randf() * TAU, 46.0, 1.0, W3Rules.tint("tekrar"), 0.2)
			_lose(blow)
	for i in range(_again.size() - 1, -1, -1):
		_again[i].left -= delta
		if _again[i].left <= 0.0:
			var old := _again[i]
			_again.remove_at(i)
			_cut_again(old.from, old.to)


func _cut_again(from: Vector2, to: Vector2) -> void:
	if not can_hurt() or not _cutting.is_empty():
		return
	lines.append({"from": from, "to": to, "left": 0.35})
	game.audio.play("hayalet")
	_cutting = {"from": from, "to": to, "pay": 0.6}
	_finish_slice()


# Harfler çıktıkça hece sesi gelir; delirdikçe perdesi oynar.
func _tick_speech(delta: float) -> void:
	if speech.is_empty():
		return
	speech.age += delta
	speech.left -= delta
	_spoken -= delta
	if _spoken <= 0.0 and speech.age * 34.0 < (speech.text as String).length():
		_spoken = [0.09, 0.08, 0.075][page]
		var wild: float = [0.05, 0.16, 0.42][page]
		game.audio.play("boss_ses" if page < 2 else "boss_ses_deli", [0.95, 1.0, 0.9][page] + randf_range(-wild, wild), 40)
	if speech.left <= 0.0:
		speech = {}


func _hover(delta: float) -> void:
	var wide := maxf(60.0, bounds.size.x * 0.5)
	var goal := Vector2(clampf(game.player.position.x, wide - 322.0, 322.0 - wide), ground() - HOVER + 5.0 * sin(_age * 1.7))
	var rate := 48.0 * pace()
	match move:
		Move.CAST:
			rate = 20.0
		Move.STUCK:
			rate = 0.0
			if page == 2:
				goal.y = ground() - 34.0
		Move.TURN:
			rate = 0.0
		Move.OPEN, Move.ROBOT:
			goal.x = 0.0
			rate = 160.0
		Move.CUT:
			goal = Vector2(0.0, ground() - 104.0)
			rate = 220.0
		Move.LAST, Move.DYING:
			goal = Vector2(position.x, ground() - 40.0)
			rate = 0.0
	if lesson > 0:
		goal.x = 90.0
	vel.x = move_toward(vel.x, clampf((goal.x - position.x) * 2.0, -rate, rate), 260.0 * delta)
	position.x += vel.x * delta
	position.y = lerpf(position.y, goal.y, 1.0 - exp(-5.0 * delta))
	var shake: float = [0.015, 0.045, 0.02][page]
	tilt = lerpf(tilt, vel.x * 0.0012 + (0.05 * sin(_age * 2.3) if move == Move.STUCK else shake * sin(_age * (1.3 + 2.0 * page))), 1.0 - exp(-6.0 * delta))


# Son form yerinde duramaz: oyuncunun çevresinde görüntü atlayarak dolaşır.
func _twitch(delta: float) -> void:
	_hop -= delta * pace()
	if _hop <= 0.0 or _spot == Vector2.ZERO:
		_hop = randf_range(0.8, 1.7) * lerpf(1.0, 0.6, heat())
		var side := 1.0 if randf() < 0.5 else -1.0
		_blink(Vector2(clampf(game.player.position.x + side * randf_range(50.0, 130.0), -270.0, 270.0), ground() - randf_range(54.0, 92.0)))
	position = position.lerp(_spot + Vector2(sin(_age * 7.0) * 5.0, cos(_age * 5.3) * 4.0), 1.0 - exp(-9.0 * delta))
	tilt = 0.16 * sin(_age * 11.0) * (0.5 + 0.5 * heat())


func _blink(to: Vector2) -> void:
	for i in 3:
		ghosts.append({"at": position.lerp(to, i / 3.0), "left": 0.16 + 0.07 * i, "full": 0.3})
	_spot = to
	shock = maxf(shock, 0.35)
	position = position.lerp(to, 0.75)
	game.audio.play("boss_glitch", randf_range(0.85, 1.2), 90)


# Yükselir, oyuncunun üstüne gelir, düşer. Kesilmiş boşluğun altında duran kurtulur.
func _tick_slam(delta: float) -> void:
	# Yerini erken kilitler: ortasında yakalanan bile koşarak kenarından çıkabilir.
	const RISE := 0.65
	const FALL := 1.62
	tilt = lerpf(tilt, 0.0, 1.0 - exp(-9.0 * delta))
	var low := ground() - bounds.end.y
	if _down:
		position.y = low
		if clock > FALL + 1.05:
			_slams += 1
			if _slams <= _level("dusus"):
				_down = false
				clock = 0.0
			else:
				_enter(Move.REST)
		return
	if clock < FALL:
		if clock < RISE:
			var wide := maxf(50.0, bounds.size.x * 0.5)
			position.x = move_toward(position.x, clampf(game.player.position.x, wide - 326.0, 326.0 - wide), 150.0 * delta)
		position.y = lerpf(position.y, ground() - 152.0, 1.0 - exp(-7.0 * delta))
		return
	position.y += 1050.0 * delta
	if touches(game.player.box()):
		_bite("dusus", position, 1.4)
	if position.y >= low:
		position.y = low
		_down = true
		clock = FALL
		game.audio.play("cokus", 0.8)
		game.jolt(8.0, 0.4)
		game.fx.dust(Vector2(box().position.x, ground()), -1.0, 10)
		game.fx.dust(Vector2(box().end.x, ground()), 1.0, 10)
		for way: float in [-1.0, 1.0]:
			shoot("dalga", Vector2(box().position.x if way < 0.0 else box().end.x, ground()), 0.32, {"way": way, "run": 0.0})


# Donan pencere arenayı boydan boya geçer, arkasında kopyalar bırakır; kopyalar sırayla düşer. Hepsi tek çizgiyle kesilebilir.
func _tick_drag(delta: float) -> void:
	const READY := 0.95
	const GAP := 112.0
	var edge := 330.0 - clampf(bounds.size.x * 0.5, 40.0, 116.0)
	tilt = lerpf(tilt, 0.0, 1.0 - exp(-9.0 * delta))
	position.y = lerpf(position.y, ground() - 124.0, 1.0 - exp(-6.0 * delta))
	if clock < READY:
		position.x = move_toward(position.x, -_drag_way * edge, 520.0 * delta)
		return
	position.x += _drag_way * 400.0 * pace() * delta
	if _drag_last == INF or absf(position.x - _drag_last) > GAP:
		_drag_last = position.x
		shoot("kopya", position, 0.0, {"hang": 0.95 + 0.06 * absf(position.x + _drag_way * edge) / GAP})
		game.audio.play("me", 0.7, 30)
	if touches(game.player.box()):
		_bite("suruk", position, 1.2)
	if position.x * _drag_way >= edge:
		position.x = _drag_way * edge
		_slams += 1
		if _slams <= mini(1, _level("suruk")):
			_drag_way = -_drag_way
			_drag_last = INF
			clock = 0.0
		else:
			_slams = 0
			_enter(Move.REST)
			clock = -0.6


# ---------------------------------------------------------------- son form: atılma

func _lock_dash() -> void:
	var me := game.player.center()
	if position.distance_to(me) < 90.0 or _dashes == 0:
		_blink(Vector2(clampf(me.x + (170.0 if me.x < 0.0 else -170.0), -290.0, 290.0), ground() - randf_range(24.0, 110.0)))
		position = _spot
	dash = {"from": position, "to": _dash_end(me), "left": 0.62 if _dashes == 0 else 0.44, "go": false}
	game.audio.play("cakis_uyari", 1.2 + 0.1 * _dashes, 60)


func _dash_end(through: Vector2) -> Vector2:
	var pit := game.arena.data.area.grow_individual(-26, -26, -26, -22)
	var way := (through - position).normalized()
	var far := through.distance_to(position) + 110.0
	return (position + way * far).clamp(pit.position, pit.end)


func _tick_dash(delta: float) -> void:
	if dash.is_empty():
		_enter(Move.REST)
		return
	if not dash.go:
		dash.left -= delta * pace()
		# Çizgi vurmadan hemen önce kilitlenir.
		if dash.left > 0.24:
			dash.to = _dash_end(game.player.center())
		dash.from = position
		tilt = 0.25 * sin(_age * 40.0)
		if dash.left <= 0.0:
			dash.go = true
			game.audio.play("boss_atil", randf_range(0.9, 1.1), 50)
		return
	if ghosts.size() < 14:
		ghosts.append({"at": position, "left": 0.3, "full": 0.3})
	position = position.move_toward(dash.to, 980.0 * delta)
	if box().grow(-9.0).intersects(game.player.box()):
		_bite("atil", position, 1.2)
	if position.distance_to(dash.to) < 2.0:
		game.jolt(4.0, 0.15)
		game.fx.burst(position, Color("ff5a5a"), 12, 200.0)
		_spot = position
		_dashes += 1
		if _dashes >= 3 + _level("atil"):
			dash = {}
			_enter(Move.REST)
		else:
			_lock_dash()


## Gövdenin dolu yerleri bu kutuya değiyor mu?
func touches(area_box: Rect2) -> bool:
	if page == 2:
		return box().intersects(area_box)
	var other := PackedVector2Array([area_box.position, Vector2(area_box.end.x, area_box.position.y), area_box.end, Vector2(area_box.position.x, area_box.end.y)])
	var where := pose()
	if Rect2(position + Vector2(-22, -30), Vector2(44, 56)).intersects(area_box):
		return true
	for part in parts:
		if not Geometry2D.intersect_polygons((where * (part.xf as Transform2D)) * (part.poly as PackedVector2Array), other).is_empty():
			return true
	return false


func _answer(right: bool, at: Vector2) -> void:
	for item in boxes:
		game.fx.burst(item.at, Color("cfe0ff"), 10, 150.0)
	boxes.clear()
	_enter(Move.REST)
	if right:
		game.fx.word(at - Vector2(0, 40), "İNSANSIN. GALİBA.", RetroUI.ACCENT_GREEN, 15, 1.4)
		game.audio.play("karisim", 1.3)
		charge(2.0)
		_link(3)
		clock = -1.2
		return
	game.fx.word(at - Vector2(0, 40), "ROBOT!", RetroUI.ACCENT_RED, 18, 1.4)
	game.audio.play("robot")
	game.jolt(5.0, 0.3)
	_cast("cerez", 2)


# ---------------------------------------------------------------- ders

func _tick_lesson() -> void:
	match lesson:
		1:
			cuts = maxf(cuts, 1.0)
			if move == Move.REST and shots.is_empty() and tally.slices == 0:
				for i in 3:
					shoot("ileri", Vector2(-206.0 + 74.0 * i, ground() - 40.0 - 30.0 * i), 0.0, {"way": 1.0, "still": true})
				game.audio.play("ileri")
			if tally.slices > 0:
				if tally.cut < 3 and not shots.is_empty():
					tally.slices = 0
					tally.cut = 0
				else:
					lesson = 2
					cuts = 0.0
		2:
			if cuts >= 0.999:
				lesson = 3
				clock = 0.0
		3:
			if clock > 3.2:
				lesson = 0
				game.progress.seen.append(SEEN)
				_enter(Move.REST)


## Derste düğmelerin üstünden geçen kesik çizgi (dünya).
func guide_line() -> PackedVector2Array:
	return PackedVector2Array([Vector2(-254.0, ground() - 20.0), Vector2(-10.0, ground() - 119.0)])


# ---------------------------------------------------------------- son

func _split_wizard(angle: float) -> void:
	_end_angle = angle
	aiming = false
	speech = {}
	_enter(Move.DYING)
	game.audio.play("dilim", 0.7)
	game.freeze(0.35)
	game.jolt(9.0, 1.0)
	game.fx.ring(position, Color.WHITE, 150.0, 0.5)
	game.tell(&"boss_dying")


func _die() -> void:
	W3Art.show_frame(_full, 5)
	game.fx.split(_full, _end_angle, Color("ff5a5a"))
	game.fx.burst(position, RetroUI.ACCENT_AMBER, 80, 340.0)
	game.fx.ring(position, Color.WHITE, 220.0, 0.7)
	game.freeze(0.3)
	game.audio.play("kapi", 0.8)
	game.arena.win()
	queue_free()
