class_name W3Track
extends Node2D
## Bir odanın parkuru: kıpırdayan zeminler, tuzaklar, kayıt noktaları, tur saati, kopyalar. Verisi W3Tracks, görünüşü W3TrackView'dedir.
## En iyi turun kaydedilir (tape) ve kopyaların onu baştan sona koşar. Kopyanın kafasına basınca zıplanır.

const TAPE_GAP := 1.0 / 12.0
## Kayıt en çok bu kadar kare tutar; uzun turun kayıtsız kalan sonu atlanır.
const MOST_FRAMES := 1500
const HOLD := 0.45
const AWAY := 1.6
const CARRY_AFTER := 5
const CARRY_COST := 8.0
## Kopyalar bitişle başlangıç arasında bu kadar kaybolur.
const REST := 0.8

var game: W3Game
var index := 0
var room: W3Room
var info: Dictionary
var side := 1
## Parkurun ve tezgâhların kapladığı yer (dünya).
var area: Rect2
var clock := 0.0
## Tur
var running := false
var time := 0.0
var stop := 0
var falls := 0
## Aynı kayıt noktasında üst üste düşüş; çoğalınca Buldok taşımayı önerir.
var stuck := 0
## Geri Sar kartı: bu turda kalan hak ve son basılan sağlam yerler (yenisi sonda).
var rewinds := 0
var _safe_spots: Array[Vector2] = []
var tape: PackedInt32Array = []
## Çizim için kıpırdayan parçalar: {kind, box, ...}
var movers: Array[Dictionary] = []
var bits: Array[Dictionary] = []
var stops: Array[Vector2] = []
var goal := Vector2.ZERO
var gold := Vector2.INF
var flash := 0.0
var _walls: Array[Rect2] = []
var _shelves: Array[Rect2] = []
var _gate: Rect2
var _zero := 0.0
var _floor := 0.0
var _was := -1.0
var _tape_left := 0.0
var _heads: Array[float] = []


func setup(to_game: W3Game, to_room: W3Room) -> void:
	game = to_game
	room = to_room
	index = room.index
	info = W3Tracks.data(index)
	name = "Parkur_" + room.data.id
	side = room.data.side()
	_floor = room.data.floor_y()
	_zero = room.data.inward(room.data.area.size.x + 8.0 + W3Tracks.PLAZA)
	var wide: float = W3Tracks.PLAZA + 8.0 + info.far
	area = Rect2(room.data.inward(room.data.area.size.x) - (wide if side < 0 else 0.0), _floor - info.top, wide, info.top - info.pit)
	_heads.resize(W3Tracks.MOST_COPIES + 1)
	_heads.fill(0.0)
	_build()


# ---------------------------------------------------------------- koordinat

## Parkur ölçüsünden dünyaya.
func spot(a: float, v: float) -> Vector2:
	return Vector2(_zero + side * a, _floor - v)


func along(x: float) -> float:
	return (x - _zero) * side


func over(y: float) -> float:
	return _floor - y


## a..a+w aralığı, üstü v, aşağı doğru h.
func slab(a: float, v: float, w: float, h: float) -> Rect2:
	var from := a if side > 0 else a + w
	return Rect2(_zero + side * from, _floor - v, w, h)


# ---------------------------------------------------------------- kuruluş

func _build() -> void:
	for part: Array in info.parts:
		var a: float = part[1]
		var v: float = part[2]
		match part[0]:
			"blok":
				_walls.append(slab(a, v, part[3], part[4]))
			"raf":
				_shelves.append(slab(a, v, part[3], 5))
			"kay":
				movers.append({"kind": "kay", "box": slab(a, v, part[3], 5), "home": slab(a, v, part[3], 5).position, "way": Vector2(part[4] * side, -part[5]), "pace": part[6]})
			"yuk":
				var back: bool = part[3] < 0
				movers.append({"kind": "yuk", "full": slab(a + minf(0.0, part[3]), v, absf(part[3]), 5), "box": Rect2(), "back": back, "pace": part[4], "share": 0.0})
			"don":
				movers.append({"kind": "don", "box": slab(a, v, part[3], 5), "hold": -1.0, "gone": 0.0})
			"yay":
				movers.append({"kind": "yay", "box": slab(a - 13, v + 7, 26, 7), "lift": part[3], "kick": 0.0})
			"bant":
				movers.append({"kind": "bant", "box": slab(a, v, part[3], 12), "speed": float(part[4]) * side})
				_walls.append(slab(a, v, part[3], 12))
			"akinti":
				movers.append({"kind": "akinti", "box": slab(a, v + part[4], part[3], part[4])})
			"cember":
				movers.append({"kind": "cember", "home": spot(a, v), "at": spot(a, v), "r": float(part[3]), "way": Vector2(part[4] * side, -part[5]), "pace": part[6]})
			"x":
				movers.append({"kind": "x", "box": slab(a, v + 9, part[3], 9)})
			"pres":
				movers.append({"kind": "pres", "home": slab(a, v, part[3], 20), "box": slab(a, v, part[3], 20), "drop": float(part[4]) - 20.0, "pace": part[5], "phase": part[6], "low": 0.0})
			"ates":
				movers.append({"kind": "ates", "box": slab(a, v + part[4], part[3], part[4])})
			"balon":
				movers.append({"kind": "balon", "at": spot(a, v), "gone": 0.0})
			"kayit":
				stops.append(spot(a, v))
			"son":
				goal = spot(a, v)
			"altin":
				gold = spot(a, v)
			"bit":
				for i in int(part[3]):
					bits.append({"at": spot(a + i * float(part[4]), v + i * float(part[5])), "taken": false})
	# Odanın duvarı (kapı aralığıyla), tavan ve uzak duvar
	var edge := -W3Tracks.PLAZA - 8.0
	_walls.append(slab(edge, info.top + 12.0, 8.0, info.top + 12.0))
	_walls.append(slab(edge, info.top + 12.0, W3Tracks.PLAZA + info.far + 20.0, 12.0))
	_walls.append(slab(info.far, info.top + 12.0, 12.0, info.top - info.pit + 12.0))
	_gate = slab(0.0, info.top, 8.0, info.top)
	_move_all()


func is_unlocked() -> bool:
	return game.progress.track_open(index)


## Tezgâhların önü: tur burada başlamaz, alışveriş yapılır.
func in_plaza() -> bool:
	return along(game.player.position.x) < 0.0 and not running


func solids(near: Rect2) -> Array[Rect2]:
	var result: Array[Rect2] = []
	for item in _walls:
		if item.intersects(near):
			result.append(item)
	if not is_unlocked() and _gate.intersects(near):
		result.append(_gate)
	return result


func shelves(near: Rect2) -> Array[Rect2]:
	var result: Array[Rect2] = []
	for item in _shelves:
		if item.intersects(near):
			result.append(item)
	for item in movers:
		if item.kind in ["kay", "yuk", "don"] and item.get("gone", 0.0) <= 0.0 and item.box.size.x > 4.0 and item.box.intersects(near):
			result.append(item.box)
	return result


func blocks() -> Array[Rect2]:
	return _walls


func planks() -> Array[Rect2]:
	return _shelves


# ---------------------------------------------------------------- oyuncudan önce: zeminler kıpırdar, üstündeki taşınır

func move(delta: float) -> void:
	clock += delta
	flash = maxf(0.0, flash - delta)
	var me := game.player
	for item in movers:
		var stood: bool = item.has("box") and item.get("gone", 0.0) <= 0.0 and me.grounded and absf(me.position.y - item.box.position.y) < 2.0 and me.position.x + W3Player.HALF > item.box.position.x and me.position.x - W3Player.HALF < item.box.end.x
		match item.kind:
			"kay":
				var before: Vector2 = item.box.position
				_place(item)
				if stood:
					me.position += item.box.position - before
			"don":
				if item.gone > 0.0:
					item.gone -= delta
				elif item.hold >= 0.0:
					item.hold -= delta
					if item.hold < 0.0:
						item.gone = AWAY
						if stood:
							me.grounded = false
						game.audio.play("pencere", 0.7, 90)
						game.fx.burst(item.box.get_center(), RetroUI.PANEL_BEIGE, 8, 90.0)
				elif stood:
					item.hold = HOLD
					game.audio.play("ret", 1.5, 90, -4.0)
			"bant":
				if stood:
					me.position.x += item.speed * delta
			"yay":
				item.kick = maxf(0.0, item.kick - delta)
			"balon":
				item.gone = maxf(0.0, item.gone - delta)
			_:
				_place(item)


func _move_all() -> void:
	for item in movers:
		_place(item)


func _place(item: Dictionary) -> void:
	match item.kind:
		"kay":
			item.box.position = item.home + item.way * (0.5 - 0.5 * cos(clock * TAU / item.pace))
		"cember":
			item.at = item.home + item.way * (0.5 - 0.5 * cos(clock * TAU / item.pace))
		"yuk":
			var t: float = fmod(clock, item.pace) / item.pace
			item.share = clampf(t / 0.62, 0.0, 1.0)
			var full: Rect2 = item.full
			var wide: float = full.size.x * item.share
			var left: bool = item.back == (side > 0)
			item.box = Rect2(full.end.x - wide if left else full.position.x, full.position.y, wide, full.size.y)
		"pres":
			var t: float = fposmod(clock / item.pace + item.phase, 1.0)
			# Uzun bekler, titrer, küt diye iner, yavaş kalkar.
			item.low = 0.0 if t < 0.5 else (pow((t - 0.5) / 0.08, 2.0) if t < 0.58 else (1.0 if t < 0.72 else 1.0 - (t - 0.72) / 0.28))
			item.box.size.y = item.home.size.y + item.drop * item.low


# ---------------------------------------------------------------- oyuncudan sonra: neye değdi

func touch(delta: float) -> void:
	var me := game.player
	var body := me.box()
	var a := along(me.position.x)
	if _was < 0.0 and a >= 0.0 and is_unlocked() and over(me.position.y) < 90.0:
		begin()
	elif running and a < -14.0 and over(me.position.y) < 90.0:
		running = false
	_was = a
	if running:
		time += delta
		_record(delta)
		_note_safe()
	if me.position.y > _floor - info.pit + 6.0:
		fail()
		return
	for item in movers:
		match item.kind:
			"yay":
				if me.vel.y >= 0.0 and body.intersects(item.box.grow(1.0)):
					item.kick = 0.3
					me.bounce(item.lift)
					game.audio.play("pencere", 1.4)
					game.fx.dust(me.position, 0.0, 6)
			"balon":
				if item.gone <= 0.0 and me.vel.y > 0.0 and body.grow(2.0).intersects(Rect2(item.at - Vector2(13, 11), Vector2(26, 18))):
					pop(item)
			"akinti":
				if body.intersects(item.box):
					me.lift(delta)
			"cember":
				if item.get("gone", 0.0) <= 0.0 and (item.at.clamp(body.position, body.end) - item.at).length() < item.r - 2.0 and hurt(item):
					return
			"x":
				if item.get("gone", 0.0) <= 0.0 and body.grow(-2.0).intersects(item.box) and hurt(item):
					return
			"pres":
				if item.get("gone", 0.0) <= 0.0 and item.low > 0.04 and body.grow(-2.0).intersects(item.box) and hurt(item):
					return
			"ates":
				if item.get("gone", 0.0) <= 0.0 and body.grow(-1.0).intersects(item.box) and not me.is_dashing() and hurt(item):
					return
	if running:
		var reach := body.grow(game.cilgin.grab())
		for bit in bits:
			if not bit.taken and reach.has_point(bit.at):
				bit.taken = true
				game.cilgin.bit(bit.at)
		# Kestirmeden gelen aradaki noktayı atlayabilir; bitiş için sonuncusu şarttır.
		for i in range(stop, stops.size()):
			if body.intersects(Rect2(stops[i] - Vector2(16, 62), Vector2(32, 64))):
				stop = i + 1
				stuck = 0
				game.cilgin.reached()
				game.audio.play("kopya", 1.3)
				game.fx.ring(stops[i] - Vector2(0, 16), RetroUI.ACCENT_GREEN, 34.0, 0.35)
				game.fx.word(stops[i] - Vector2(0, 46), "KAYDEDİLDİ", RetroUI.ACCENT_GREEN, 10)
				break
		if stop == stops.size() and body.intersects(Rect2(goal - Vector2(6, 60), Vector2(12, 60))):
			finish()
	if gold != Vector2.INF and not game.progress.golds[index] and body.grow(6.0).has_point(gold):
		game.found_gold(self)
	_stomp()


## Tuzağa değdi. Doğru dönerse Disket düşmüştür (dev olan tuzağı ezer: W3TrackEk).
func hurt(_item: Dictionary) -> bool:
	fail()
	return true


## Balon patlar, zıplatır.
func pop(item: Dictionary) -> void:
	item.gone = 1.5
	game.player.bounce(74.0)
	game.audio.play("carpi", 1.5)
	game.fx.burst(item.at, RetroUI.ACCENT_RED, 14, 160.0)


## Bıçakla patlatma. Vurulan sayısını döndürür.
func strike(from: Vector2, angle: float, far: float, spread: float, struck: Array) -> int:
	var landed := 0
	for i in movers.size():
		var item := movers[i]
		if item.kind != "balon" or item.gone > 0.0 or i in struck or not W3Game._in_arc(Rect2(item.at - Vector2(12, 12), Vector2(24, 24)), from, angle, far, spread):
			continue
		struck.append(i)
		landed += 1
		if game.player.grounded:
			item.gone = 1.5
			game.fx.burst(item.at, RetroUI.ACCENT_RED, 14, 160.0)
		else:
			pop(item)
	return landed


# ---------------------------------------------------------------- tur

func begin() -> void:
	running = true
	time = 0.0
	stop = 0
	falls = 0
	stuck = 0
	tape = []
	rewinds = int(game.progress.total("geri_sar"))
	_safe_spots.clear()
	_tape_left = 0.0
	for bit in bits:
		bit.taken = false
	game.cilgin.start(self)
	game.audio.play("ileri", 1.2)
	game.tell(&"lap_start", {"id": room.data.id})


# Düşen ya da çarpan son kayıt noktasından sürer; saat durmaz.
func fail() -> void:
	var me := game.player
	var clock_skin := game.progress.skin in ["saatci", "subaru", "kyouma"]
	var hue := W3Forms.tint(game.progress.form) if clock_skin else Color("6fb0ff")
	game.fx.burst(me.center(), hue, 22, 190.0)
	if not clock_skin:
		game.fx.word(me.center() - Vector2(0, 14), ["YANIT VERMİYOR", "404", "GÖREV SONLANDI", "KAYDETMEDİN Mİ?", "MAVİ EKRANCIK"].pick_random(), RetroUI.ACCENT_RED, 11)
	game.audio.play("vur", 1.2)
	game.jolt(5.0, 0.2)
	game.freeze(0.09)
	if running:
		falls += 1
		stuck += 1
		game.cilgin.fell()
	var back := _rewind_spot()
	me.arrive(back if back != Vector2.INF else home())
	if back != Vector2.INF:
		game.baki.rewind_show(me.center(), "GERİ SARILDI")
		game.tell(&"rewound")
	for item in movers:
		if item.kind == "don":
			item.hold = -1.0
			item.gone = 0.0
	flash = 0.25
	game.fx.ring(me.center(), hue, 34.0, 0.3)
	game.tell(&"fell", {"count": falls, "stuck": stuck})


# Kıpırdamayan zemine basıldıkça yer yazılır; ikisi arası en az 24 piksel.
func _note_safe() -> void:
	var me := game.player
	if not me.grounded or not _firm(me.position):
		return
	if _safe_spots.is_empty() or _safe_spots[-1].distance_to(me.position) > 24.0:
		_safe_spots.append(me.position)
		if _safe_spots.size() > 12:
			_safe_spots.pop_front()


# Ayağın altı duvar ya da raf mı, çevresinde sabit tuzak var mı?
func _firm(at: Vector2) -> bool:
	var body := Rect2(at - Vector2(W3Player.HALF + 6.0, W3Player.TALL), Vector2(W3Player.HALF * 2.0 + 12.0, W3Player.TALL + 4.0))
	for item in movers:
		if item.kind == "cember":
			if (item.at.clamp(body.position, body.end) - item.at).length() < item.r + 12.0:
				return false
		elif item.kind in ["x", "pres", "ates", "bant"] and body.intersects(item.box.grow(8.0)):
			return false
	for list: Array[Rect2] in [_walls, _shelves]:
		for item in list:
			if absf(item.position.y - at.y) < 1.5 and at.x > item.position.x + 4.0 and at.x < item.end.x - 4.0:
				return true
	return false


# Hak varsa ve sağlam yer kayıt noktasından ilerideyse orası; yoksa INF (hak harcanmaz).
func _rewind_spot() -> Vector2:
	if not running or rewinds <= 0:
		return Vector2.INF
	while not _safe_spots.is_empty():
		var at: Vector2 = _safe_spots.pop_back()
		if along(at.x) > along(home().x) + 30.0 and _firm(at):
			rewinds -= 1
			return at
	return Vector2.INF


## Son kayıt noktası; yoksa kapının hemen içi (tur sürer, düşüş sayılır). Tur yoksa kapının önü.
func home() -> Vector2:
	if running:
		return stops[stop - 1] if stop > 0 else spot(8.0, 0.0)
	return spot(-22.0, 0.0)


func can_carry() -> bool:
	return running and stuck >= CARRY_AFTER


## Buldok ensesinden tutup sıradaki noktaya götürür. Bedeli süreye yazılır.
func carry() -> void:
	if not can_carry():
		return
	time += CARRY_COST
	stuck = 0
	game.player.arrive(stops[stop] if stop < stops.size() else goal + Vector2(side * 30.0, 0))
	game.audio.play("hav")
	game.fx.word(game.player.center() - Vector2(0, 30), "+%d SN" % int(CARRY_COST), RetroUI.ACCENT_AMBER, 12, 1.0)
	game.tell(&"carried")


func finish() -> void:
	running = false
	_was = 0.0
	_push_frame()
	var p := game.progress
	var medal := W3Tracks.medal(index, time)
	var first := p.laps[index] == 0
	var record := first or time < p.best[index]
	p.laps[index] += 1
	if record:
		p.best[index] = time
		p.tapes[index] = Array(tape)
	var paid := game.earn(W3Progress.PARKUR, p.lap_worth(index, medal) * game.cilgin.finish(self))
	game.finished_lap(self, {"id": room.data.id, "at": index, "time": time, "medal": medal, "first": first, "record": record, "paid": paid, "falls": falls})


# ---------------------------------------------------------------- kayıt ve kopyalar

func _record(delta: float) -> void:
	_tape_left -= delta
	if _tape_left <= 0.0:
		_tape_left += TAPE_GAP
		_push_frame()


func _push_frame() -> void:
	if tape.size() < MOST_FRAMES * 3:
		var me := game.player
		tape.append(int(along(me.position.x)))
		tape.append(int(over(me.position.y)))
		tape.append(me.pose_now() + (100 if me.face * side > 0 else 0))


## Şu an koşan kopyalar: [{at, pose, face, kind}]. Hepsi en iyi turu ayrı yerinden koşar.
func copies() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var p := game.progress
	var data: Array = p.tapes[index]
	var frames := data.size() / 3
	var count := p.copies(index)
	if frames < 2 or count == 0:
		return result
	var pace := p.copy_pace(index)
	var full := maxf(p.best[index], frames * TAPE_GAP) / pace + REST
	for i in count:
		var t := fmod(clock + full * i / count, full) * pace / TAPE_GAP
		if t >= frames - 1:
			continue
		var at := int(t)
		var from := spot(data[at * 3], data[at * 3 + 1])
		var to := spot(data[at * 3 + 3], data[at * 3 + 4])
		var code: int = data[at * 3 + 2]
		result.append({"at": from.lerp(to, t - at) if from.distance_to(to) < 90.0 else from, "pose": code % 100, "face": side if code >= 100 else -side, "kind": i, "squash": _heads[i]})
	return result


# Kopyanın kafasına inen zıplar: kopyalar senin merdivenindir.
func _stomp() -> void:
	var me := game.player
	for i in _heads.size():
		_heads[i] = maxf(0.0, _heads[i] - 1.0 / 30.0)
	if me.flipped or me.vel.y < 60.0 or me.grounded or not game.view.has_point(me.position) and not game.quiet:
		return
	for copy in copies():
		var head: float = copy.at.y - W3Player.TALL
		if absf(copy.at.x - me.position.x) < 15.0 and me.position.y > head - 3.0 and me.position.y < head + 12.0:
			_heads[copy.kind] = 1.0
			me.bounce(132.0 if game.progress.can_move("kafa") else 84.0)
			game.cilgin.stomped(copy.at)
			game.stomped(copy.at, copy.kind)
			return
