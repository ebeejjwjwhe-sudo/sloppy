class_name W3BossSaldiri
extends W3BossGovde
## Boss'un attığı her şey (shots) ve makasla ikiye bölünen yarımlar (halves). Hangi saldırının ne zaman geleceğine W3Boss karar verir.
## Yeni saldırı: ATTACKS'e satır + _cast'e dal. Yeni uçan şey: CARDS'a satır + _move_shot'a dal. Aynı saldırı her gelişinde bir basamak zorlaşır (level 0-2).
## Kesilebilen şeyi yalnız makas keser; yarımlar Boss'a döner. Bıçak saldırılara işlemez.

## Uçan şeyin resmi, boyu, vuran kutusu ve (sürü halinde gelenlerde) kesilince verdiği hasarın payı.
const CARDS: Dictionary[String, Dictionary] = {
	"ileri": {"sheet": "boss_ok", "size": Vector2(64, 24), "box": Vector2(56, 19)},
	"el": {"sheet": "sihirbaz_el", "size": Vector2(37.3, 28), "box": Vector2(28, 16)},
	"cubuk": {"sheet": "cubuk", "size": Vector2(44, 26.7), "box": Vector2(36, 17)},
	"cerez": {"sheet": "boss_cerez", "size": Vector2(52, 40), "box": Vector2(46, 34)},
	"madde": {"sheet": "boss_madde", "size": Vector2(164, 16), "box": Vector2(148, 12)},
	"kopya": {"sheet": "boss_kopya", "size": Vector2(78, 46), "box": Vector2(70, 40)},
	"laf": {"sheet": "boss_laf", "size": Vector2(116, 22), "box": Vector2(56, 14), "worth": 0.45},
	"hata": {"sheet": "boss_yama", "size": Vector2(72, 50), "box": Vector2(64, 42)},
}
## Çığlıkların eni (tools/build_boss3.py SCREAMS sırası).
const LAF_WIDE: Array[float] = [54, 72, 58, 58, 66, 92, 28, 58, 68, 46, 48, 62]
const ATTACKS: Dictionary[String, Dictionary] = {
	"ileri": {"name": "İLERİ > İLERİ > İLERİ", "tint": Color("8ee56a"), "time": 2.7},
	"el": {"name": "EL DESTEĞİ", "tint": Color("8db8ff"), "time": 2.4},
	"cubuk": {"name": "ARAÇ ÇUBUĞU YAĞIYOR", "tint": Color("f7c331"), "time": 2.3},
	"madde": {"name": "MADDE MADDE GELİYOR", "tint": Color("ffb0a0"), "time": 3.5},
	"cerez": {"name": "ÇEREZLER PATLAYACAK", "tint": Color("e5a566"), "time": 2.6},
	"sozlesme": {"name": "SÖZLEŞME: YÜKSEĞE ÇIK", "tint": Color("ff7d7d"), "time": 3.2},
	"laf": {"name": "YENEMZ YENEMZ", "tint": Color("ff5a5a"), "time": 2.5},
	"hata": {"name": "HATA HATA HATA", "tint": Color("ff8b7a"), "time": 2.4},
	"isin": {"name": "MAVİ EKRAN: BOŞ SÜTUNA KAÇ", "tint": Color("6f9bff"), "time": 2.9},
	"kablo": {"name": "KABLOLARI SALDI", "tint": Color("ff9a5c"), "time": 2.8},
}
const LANES := [13.0, 70.0]
const CLAUSE_LANES := [12.0, 44.0, 78.0]
## Mavi ekran sütunu.
const COLUMN := 94.0
const HALF_DRIFT := 0.24

## {id, kind, frame, at, vel, wait, full, age, rot, size, flip, still, ...}
var shots: Array[Dictionary] = []
## Kesilen şeyin yarısı: {sheet, frame, cell, poly, at, rot, vel, spin, age, gain, size, again}
var halves: Array[Dictionary] = []


## Oyunun hızı (form ve öfke artırır).
func pace() -> float:
	return 1.0


func _bite(_who: String, _from: Vector2, _power: float) -> void:
	pass


## Yarım Boss'a çarptı.
func _returned(_half: Dictionary) -> void:
	pass


func shoot(kind: String, at: Vector2, wait: float, more := {}) -> Dictionary:
	_serial += 1
	var shot := {"id": "s%d" % _serial, "kind": kind, "frame": 0, "at": at, "vel": Vector2.ZERO, "wait": wait, "full": maxf(0.01, wait), "age": 0.0, "rot": 0.0, "size": 1.0, "flip": false, "still": false}
	shot.merge(more, true)
	shots.append(shot)
	return shot


# ---------------------------------------------------------------- saldırı başlat

## level: bu saldırının kaçıncı gelişi (0-2). late: ne kadar gecikmeli.
func _cast(id: String, level: int, late := 0.0) -> void:
	var me := game.player
	var pit := game.arena.data.area
	var top := pit.position.y
	match id:
		"ileri":
			var way := 1.0 if me.position.x > 0.0 else -1.0
			for i in 3 + level:
				var side := way if level == 0 or i % 2 == 0 else -way
				shoot("ileri", Vector2(-side * 364.0, ground() - LANES[0 if i == 0 else randi() % 2]), late + 0.7 + i * (0.62 - 0.06 * level), {"way": side, "frame": 0 if side > 0.0 else 1, "flip": level == 2 and i == 1})
		"el":
			for i in 3 + level:
				var side := -1.0 if i % 2 == 0 else 1.0
				if level > 0 and i % 3 == 2:
					shoot("el", Vector2(me.position.x, top - 10.0), late + 0.8 + i * 0.42, {"flip": true, "way": 1.0, "frame": 1, "stuck": 0.0, "rot": PI * 0.5})
				else:
					shoot("el", Vector2(-side * 336.0, ground() - (16.0 if i % 2 == 0 else 58.0)), late + 0.75 + i * 0.42, {"way": side, "frame": 1})
		"cubuk":
			var from := 1.0 if randf() < 0.5 else -1.0
			var hole := randi_range(2, 6)
			for i in (6 if level == 0 else 10):
				if level > 0 and (i == hole or i == hole + 1):
					continue
				var x := clampf(me.position.x if i == 0 else randf_range(-290.0, 290.0), -290.0, 290.0) if level == 0 else from * (-297.0 + 66.0 * i)
				shoot("cubuk", Vector2(x, top + 20.0), late + 0.75 + i * (0.2 if level == 0 else 0.13))
			if level == 2:
				for i in 3:
					shoot("cubuk", Vector2(randf_range(-280.0, 280.0), ground() + 14.0), late + 2.1 + i * 0.25, {"flip": true})
		"madde":
			var first := -1.0 if me.position.x > 0.0 else 1.0
			for i in 4 + level:
				# İlk üçü aynı yandan, eşit hızla gelir: aralarına zıplanabilir. Sonrakiler öbür yandan.
				var side := first if i < 3 else -first
				var lane: float = CLAUSE_LANES[[0, 2, 0, 1, 2, 0][i]]
				shoot("madde", Vector2(-side * 416.0, ground() - lane), late + 0.6 + i * (0.8 - 0.06 * level) + (0.35 if i >= 3 else 0.0), {"way": side, "frame": randi() % 6})
		"cerez":
			for i in 5 + level:
				var spot := Vector2(clampf(me.position.x + randf_range(-170, 170), -290, 290), ground() - randf_range(26.0, 116.0))
				if level == 2:
					spot = me.center() + Vector2.from_angle(TAU * i / 7.0) * 104.0
					spot = spot.clamp(Vector2(-300, top + 30.0), Vector2(300, ground() - 22.0))
				shoot("cerez", spot, late + 0.15 + i * 0.14, {"flip": level > 0, "fuse": 2.3 + 0.2 * i})
		"sozlesme":
			shoot("metin", Vector2.ZERO, late, {"level": 0.0})
			if level > 0:
				shoot("metin", Vector2.ZERO, late + 3.2, {"level": 0.0, "flip": true})
		"laf":
			var ring := level > 0
			for i in (9 if not ring else 8 + 4 * level):
				shoot("laf", Vector2.ZERO, late + 0.45 + (0.55 * (i / 3) if not ring else 0.5 + 0.075 * i), {"frame": randi() % 12, "way": (i % 3 - 1) * 0.42 if not ring else TAU * i / (8.0 + 4.0 * level) + 0.4, "ring": ring})
		"hata":
			for i in 2 + level:
				var way := 1.0 if (i + randi() % 2) % 2 == 0 else -1.0
				# Zincir köşeden iner, oyuncunun durduğu yerden geçer.
				# Kenarda durana da iner: hedef hep sahnenin içindedir.
				var aim := Vector2(clampf(me.position.x + randf_range(-40, 40), -290.0, 290.0), ground() - 25.0)
				for k in 6:
					var spot := aim - Vector2(way * 40.0, 27.0) * (5 - k)
					if absf(spot.x) < 300.0:
						shoot("hata", spot, late + 0.7 + i * 0.62 + k * 0.07, {"frame": [0, 0, 2, 4, 5, 1][randi() % 6]})
		"isin":
			# Boş sütun hep bir yandakidir: koşan yetişir.
			var open := clampi(roundi(me.position.x / COLUMN) + 3, 0, 6)
			for wave in 2 + level:
				open += (1 if randf() < 0.5 else -1) if open > 0 and open < 6 else (1 if open == 0 else -1)
				for k in 7:
					if k != open and (level > 0 or absi(k - open) != 4):
						shoot("isin", Vector2((k - 3) * COLUMN, ground()), late + 0.95 + wave * (1.15 - 0.1 * level))
		"kablo":
			for i in 5 + level * 2:
				var x := clampf(me.position.x + (0.0 if i % 3 == 0 else randf_range(-150.0, 150.0)), -310.0, 310.0)
				shoot("kablo", Vector2(x, ground()), late + 0.7 + i * (0.36 - 0.04 * level), {"track": i % 3 == 0, "frame": i, "from": Vector2.ZERO})


# ---------------------------------------------------------------- adım

## Uçan şeyin vuran kutusu.
func shot_box(shot: Dictionary) -> Rect2:
	var size := Vector2(16, 15) if shot.kind == "dalga" else Vector2.ZERO
	if CARDS.has(shot.kind):
		size = CARDS[shot.kind].box * shot.size
		if shot.kind == "laf":
			size.x = LAF_WIDE[shot.frame] * shot.size
		elif shot.kind == "el" and shot.flip:
			size = Vector2(size.y, size.x)
	return Rect2((shot.at as Vector2) - size * (Vector2(0.5, 1.0) if shot.kind == "dalga" else Vector2(0.5, 0.5)), size)


## Makas buna şimdi işler mi?
func soft(shot: Dictionary) -> bool:
	if shot.kind == "kablo":
		return shot.wait <= 0.0
	return CARDS.has(shot.kind) and (shot.wait <= 0.0 or shot.still or shot.kind == "hata" and shot.wait < 0.55)


## Çizgi bu şeyi kesiyor mu?
func crosses(shot: Dictionary, from: Vector2, to: Vector2) -> bool:
	if shot.kind == "kablo":
		return Geometry2D.segment_intersects_segment(from, to, shot.from, shot.at) != null
	var area_box := shot_box(shot).grow(5.0)
	if area_box.has_point(from) or area_box.has_point(to):
		return true
	var corners := PackedVector2Array([area_box.position, Vector2(area_box.end.x, area_box.position.y), area_box.end, Vector2(area_box.position.x, area_box.end.y)])
	for i in 4:
		if Geometry2D.segment_intersects_segment(from, to, corners[i], corners[(i + 1) % 4]) != null:
			return true
	return false


## Şeyi çizgiden ikiye böler; yarımlar bir an ayrılır, sonra Boss'a uçar.
func halve(shot: Dictionary, from: Vector2, to: Vector2, gain: float) -> void:
	shots.erase(shot)
	var way := (to - from).normalized()
	if shot.kind == "kablo":
		for i in 2:
			halves.append({"sheet": "", "frame": shot.frame, "poly": PackedVector2Array(), "at": (shot.from as Vector2).lerp(shot.at, 0.35 + 0.4 * i), "rot": randf() * TAU, "vel": way.orthogonal() * (90.0 if i == 0 else -90.0), "spin": 9.0, "age": 0.0, "gain": gain * 0.8, "size": 1.0, "again": false})
		return
	var card: Dictionary = CARDS[shot.kind]
	var mirror := Vector2(-1, 1) if shot.kind == "el" and not shot.flip and shot.way < 0.0 else Vector2.ONE
	var back := Transform2D(shot.rot, Vector2.ONE * shot.size, 0.0, shot.at).affine_inverse()
	var spot := back * from
	var normal := back.basis_xform(way.orthogonal()).normalized()
	for side: float in [1.0, -1.0]:
		var poly := quad(card.size)
		var cut := clip(poly, spot, normal * side)
		# Çizgi köşeden sıyırdıysa ortadan bölünür.
		if cut.size() < 3 or area(cut) < area(poly) * 0.12 or area(cut) > area(poly) * 0.88:
			cut = clip(poly, Vector2.ZERO, normal * side)
		if cut.size() < 3:
			continue
		halves.append({"sheet": card.sheet, "frame": shot.frame, "poly": cut, "mirror": mirror, "at": shot.at, "rot": shot.rot, "vel": way.orthogonal() * side * 80.0 + way * 40.0, "spin": side * randf_range(2.0, 5.0), "age": 0.0, "gain": gain * 0.5 * card.get("worth", 1.0), "size": shot.size, "again": false})


## MIKNATIS: uçanlar en yakınındakine sokulur.
func gather(step: float) -> void:
	for shot in shots:
		if shot.still or shot.kind == "kablo" or not soft(shot):
			continue
		var best := Vector2.INF
		for other in shots:
			if other.id != shot.id and other.kind != "kablo" and soft(other) and not best.is_finite() or best.is_finite() and other.id != shot.id and other.kind != "kablo" and soft(other) and (other.at as Vector2).distance_squared_to(shot.at) < best.distance_squared_to(shot.at):
				best = other.at
		if best.is_finite() and best.distance_to(shot.at) > 24.0:
			shot.at = (shot.at as Vector2).move_toward(best, step)


## KAVGA: iki ayrı türden saldırı çarpışınca ikisi de bölünür.
func revolt() -> void:
	for one: Dictionary in shots.duplicate():
		for two: Dictionary in shots.duplicate():
			if one.kind == two.kind or one not in shots or two not in shots or one.kind == "kablo" or two.kind == "kablo" or not soft(one) or not soft(two) or not shot_box(one).intersects(shot_box(two)):
				continue
			var mid: Vector2 = ((one.at as Vector2) + (two.at as Vector2)) * 0.5
			game.fx.word(mid, "İSYAN!", W3Rules.tint("kavga"), 13)
			game.audio.play("tokat", 0.8, 60)
			for shot: Dictionary in [one, two]:
				halve(shot, shot.at - Vector2(0, 40), shot.at + Vector2(0, 40), 0.35)


func _tick_halves(delta: float) -> void:
	for half: Dictionary in halves.duplicate():
		half.age += delta
		half.rot += half.spin * delta
		if half.age > HALF_DRIFT:
			var home := (position - (half.at as Vector2)).normalized() * minf(720.0, 260.0 + 620.0 * (half.age - HALF_DRIFT))
			half.vel = (half.vel as Vector2).lerp(home, 1.0 - exp(-11.0 * delta))
		half.at += half.vel * delta
		if half.age > HALF_DRIFT and (half.at as Vector2).distance_to(position) < 30.0 or half.age > 2.5:
			halves.erase(half)
			_returned(half)


func _move_shots(delta: float) -> void:
	for shot: Dictionary in shots.duplicate():
		if shot not in shots:
			continue
		if shot.still:
			shot.age += delta
			continue
		if shot.wait > 0.0:
			shot.wait -= delta * pace()
			_wait_shot(shot)
			continue
		shot.age += delta
		if not _move_shot(shot, delta):
			shots.erase(shot)
		elif _bites(shot):
			_bite(shot.kind, shot.at, 1.0)


# Uyarı sürerken hedef izlenir.
func _wait_shot(shot: Dictionary) -> void:
	var me := game.player
	match shot.kind:
		"el":
			if shot.flip and shot.wait > 0.5:
				shot.at.x = me.position.x
		"laf":
			shot.at = position
			if shot.wait <= 0.0:
				var angle: float = shot.way if shot.ring else (me.center() - position).angle() + shot.way
				shot.vel = Vector2.from_angle(angle) * (118.0 if shot.ring else 150.0)
				game.audio.play("boss_laf", randf_range(0.8, 1.35), 70)
		"kablo":
			shot.from = position
			if shot.track and shot.wait > 0.45:
				shot.at.x = me.position.x
			if shot.wait <= 0.0:
				game.audio.play("cirt", 1.4, 40)
				game.jolt(1.4, 0.08)
		"hata":
			if shot.wait <= 0.0:
				game.audio.play("me", randf_range(0.8, 1.2), 40)
		"isin":
			if shot.wait <= 0.0:
				game.audio.play("boss_mavi", 1.0, 200)
				game.jolt(3.0, 0.2)


# Bu karede oyuncuya değiyor mu?
func _bites(shot: Dictionary) -> bool:
	var me := game.player.box()
	match shot.kind:
		"metin", "cerez", "kopya":
			return shot.kind == "kopya" and shot.vel.y > 60.0 and shot_box(shot).grow(-3.0).intersects(me)
		"el":
			return not (shot.flip and shot.stuck > 0.0) and shot_box(shot).intersects(me)
		"hata":
			return shot.age < 0.45 and shot_box(shot).grow(-4.0).intersects(me)
		"isin":
			return shot.age < 0.4 and absf(game.player.position.x - shot.at.x) < COLUMN * 0.5 - 2.0
		"kablo":
			var near := Geometry2D.get_closest_point_to_segment(me.get_center(), shot.from, shot.at)
			return shot.age < 0.16 and near.distance_to(me.get_center()) < 15.0
	return shot_box(shot).intersects(me)


# Bir şeyi yürütür; işi bitince false.
func _move_shot(shot: Dictionary, delta: float) -> bool:
	var fast := delta * pace()
	var me := game.player
	var floaty := 0.45 if game.arena.has_rule("yercekimsiz") else 1.0
	match shot.kind:
		"ileri":
			shot.at.x += shot.way * 248.0 * fast
			if absf(shot.at.x) > 366.0 and shot.at.x * shot.way > 0.0:
				if not shot.flip:
					return false
				shot.flip = false
				shot.way = -shot.way
				shot.frame = 1 - int(shot.frame)
				shot.wait = 0.25
		"madde":
			# Uzundur: üstünden atlanabilsin diye hızlı geçer.
			shot.at.x += shot.way * 285.0 * fast
			return absf(shot.at.x) < 420.0 or shot.at.x * shot.way < 0.0
		"cubuk":
			if shot.flip:
				shot.at.y -= 400.0 * fast
				return shot.at.y > game.arena.data.area.position.y + 6.0
			shot.vel.y += 1000.0 * floaty * delta
			shot.at.y += shot.vel.y * delta
			if shot.at.y >= ground() - 9.0:
				game.fx.dust(Vector2(shot.at.x, ground()), 0.0, 5)
				game.jolt(1.4, 0.1)
				game.audio.play("kon", 0.7, 60)
				if game.arena.count(["cubuk"]) < 1 and randf() < 0.3:
					game.arena.add_prey("cubuk", Vector2(shot.at.x, ground()))
				return false
		"el":
			if not shot.flip:
				shot.at.x += shot.way * 310.0 * fast
				return absf(shot.at.x) < 345.0 or shot.at.x * shot.way < 0.0
			if shot.at.y < ground() - 14.0:
				shot.at.y = minf(ground() - 14.0, shot.at.y + 620.0 * floaty * fast)
				if shot.at.y >= ground() - 14.0:
					game.audio.play("kon", 0.6, 60)
					game.jolt(1.6, 0.1)
			else:
				shot.stuck += delta
				return shot.stuck < 0.5
		"cerez":
			if shot.flip:
				shot.at = (shot.at as Vector2).move_toward(me.center(), 40.0 * fast)
			if shot.age * pace() > shot.fuse:
				game.fx.ring(shot.at, Color("ff9f86"), 48.0 * shot.size, 0.3)
				game.fx.burst(shot.at, Color("e5a566"), 14, 200.0)
				game.audio.play("patla", 1.5, 60)
				if me.center().distance_to(shot.at) < 46.0 * shot.size:
					_bite("cerez", shot.at, 1.0)
				return false
		"kopya":
			shot.hang -= fast
			if shot.hang > 0.0:
				return true
			shot.vel.y += 900.0 * floaty * delta
			shot.at.y += shot.vel.y * delta
			if shot.at.y >= ground() - 22.0:
				game.fx.burst(shot.at, Color("dcd8ea"), 14, 170.0)
				game.fx.dust(Vector2(shot.at.x, ground()), 0.0, 6)
				game.jolt(2.2, 0.12)
				game.audio.play("tas", 0.7, 50)
				return false
		"laf":
			shot.at += shot.vel * fast
			shot.rot = 0.14 * sin(shot.age * 9.0 + shot.frame)
			if shot.at.y > ground() - 9.0 and shot.vel.y > 0.0:
				shot.vel.y *= -1.0
			return game.arena.data.area.grow(70.0).has_point(shot.at) and shot.age < 5.0
		"hata":
			return shot.age < 0.95
		"isin":
			return shot.age < 0.55
		"kablo":
			shot.from = position
			return shot.age < 1.3
		"dalga":
			shot.at.x += shot.way * 190.0 * fast
			shot.run += 190.0 * fast
			return absf(shot.at.x) < 335.0 and shot.run < 210.0
		"metin":
			return _tick_deal(shot, delta)
	return true


# Metin tabandan yükselir (flip: tavandan iner). Bitince false.
func _tick_deal(shot: Dictionary, delta: float) -> bool:
	const WARN := 1.7
	const STAY := 1.3
	var age: float = shot.age * pace()
	if age < WARN:
		return true
	shot.level = move_toward(shot.level, 1.0 if age < WARN + STAY else 0.0, delta * 6.0)
	var me := game.player
	if shot.level > 0.4 and (me.position.y > ground() - 26.0 if not shot.flip else me.position.y - W3Player.TALL < ground() - 60.0):
		_bite("metin", me.position + Vector2(-me.face * 10.0, 10.0), 1.2)
	return age < WARN + STAY or shot.level > 0.0
