class_name W3BossGovde
extends Node2D
## Boss'un kesilebilen gövdesi. Gövde dışbükey kâğıt parçalarıdır (parts); çizgi onu ikiye böler (split), sihirbazın olmadığı yan düşer (tear).
## Pencere yalnız form aralarında kesilir; kalan biçim sıradaki formun gövdesidir. Son formda pencere biter, yalnız ekran kafa kalır.
## Düşen parçalar (chunks) yerde yatar; "wild" olanlar bacaklanıp oyuncuya saldırır. Hasar ve saldırılar W3Boss / W3BossSaldiri'da, görünüş W3BossCizim'dedir.

const SIZE := Vector2(232, 132)
const FULL := 232.0 * 132.0
## Son formdaki ekran kafanın vurulabilen kutusu.
const HEAD := Vector2(60, 50)
## Sihirbazın durduğu yer: çizgi buradan geçerse kalbine gelmiştir.
const CORE := 20.0
const GRAVITY := 760.0
const LEGS := 9.0
const RUNNER_SPEED := 78.0
const LIE := 5.0
const MOST_CHUNKS := 10

var game: W3Game
var page := 0
## {poly, xf: Transform2D, page}
var parts: Array[Dictionary] = []
## {id, parts, at, rot, vel, spin, share, life, state (fall, lie, run, leap), age, size, hit, turn, wild}
var chunks: Array[Dictionary] = []
## {at, rot, wide}: yamalı formun bantları.
var tapes: Array[Dictionary] = []
var tilt := 0.0
var bounds := Rect2(-SIZE * 0.5, SIZE)
var _serial := 0


func ground() -> float:
	return game.arena.data.floor_y()


func pose() -> Transform2D:
	return Transform2D(tilt, position)


# ---------------------------------------------------------------- geometri

static func quad(size: Vector2) -> PackedVector2Array:
	var half := size * 0.5
	return PackedVector2Array([-half, Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)])


## Çokgenin, normalin baktığı yanda kalan parçası.
static func clip(poly: PackedVector2Array, at: Vector2, normal: Vector2) -> PackedVector2Array:
	var result := PackedVector2Array()
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var near := (a - at).dot(normal)
		var far := (b - at).dot(normal)
		if near >= 0.0:
			result.append(a)
		if (near >= 0.0) != (far >= 0.0):
			result.append(a.lerp(b, near / (near - far)))
	return result


static func area(poly: PackedVector2Array) -> float:
	var sum := 0.0
	for i in poly.size():
		sum += poly[i].cross(poly[(i + 1) % poly.size()])
	return absf(sum) * 0.5


static func middle(poly: PackedVector2Array) -> Vector2:
	var sum := Vector2.ZERO
	for point in poly:
		sum += point
	return sum / maxf(1.0, poly.size())


## Parçaların toplam alanı, tam pencerenin payı olarak.
static func share_of(list: Array[Dictionary]) -> float:
	var sum := 0.0
	for part in list:
		sum += area(part.poly)
	return sum / FULL


# ---------------------------------------------------------------- gövde

func new_window() -> void:
	parts = [{"poly": quad(SIZE), "xf": Transform2D.IDENTITY, "page": page}]
	tapes.clear()
	measure()


## Kesilmiş pencere aynı biçimde sıradaki sayfaya döner.
func repaint(to: int) -> void:
	for part in parts:
		part.page = to


func measure() -> void:
	if page == 2:
		bounds = Rect2(-HEAD * 0.5, HEAD)
		return
	bounds = Rect2(-26, -34, 52, 60)
	for part in parts:
		for point: Vector2 in part.poly:
			bounds = bounds.expand(part.xf * point)


func box() -> Rect2:
	return Rect2(position + bounds.position, bounds.size)


func body_share() -> float:
	return share_of(parts)


## Çizgi gövdeyi nasıl böler? {keep, drop, share, core, at, normal}. Çizgi uçlarından sonsuza uzar.
func split(from: Vector2, to: Vector2) -> Dictionary:
	var back := pose().affine_inverse()
	var at := back * from
	var way := (back * to - at).normalized()
	var normal := way.orthogonal()
	var gap := -at.dot(normal)
	if gap < 0.0:
		normal = -normal
		gap = -gap
	var keep: Array[Dictionary] = []
	var drop: Array[Dictionary] = []
	for part in parts:
		var home: Transform2D = part.xf.affine_inverse()
		var spot := home * at
		var side := home.basis_xform(normal)
		for turn in 2:
			var poly := clip(part.poly, spot, side if turn == 0 else -side)
			if poly.size() >= 3 and area(poly) >= 5.0:
				(keep if turn == 0 else drop).append({"poly": poly, "xf": part.xf, "page": part.page})
	# Kalpten geçen çizgide küçük yan düşer.
	var core := gap < CORE
	if core and share_of(drop) > share_of(keep):
		var swap := keep
		keep = drop
		drop = swap
		normal = -normal
	return {"keep": keep, "drop": drop, "share": share_of(drop), "core": core, "at": at, "normal": normal}


## Bölünmüş gövdeyi uygular: kesik yer bantlanır, düşen yan parçaya döner.
func tear(plan: Dictionary, push: Vector2) -> Dictionary:
	parts.assign(plan.keep)
	var way: Vector2 = (plan.normal as Vector2).orthogonal()
	var spot: Vector2 = (plan.at as Vector2) - way * (plan.at as Vector2).dot(way)
	tapes = tapes.filter(func(tape: Dictionary) -> bool: return (tape.at - plan.at).dot(plan.normal) >= -4.0)
	for i in 2:
		tapes.append({"at": spot + way * (-20.0 + 40.0 * i), "rot": (plan.normal as Vector2).angle() + randf_range(-0.4, 0.4), "wide": 30.0})
	measure()
	return drop_chunk(plan.drop, push)


func drop_chunk(list: Array[Dictionary], push: Vector2) -> Dictionary:
	if list.is_empty():
		return {}
	var mid := Vector2.ZERO
	var whole := 0.0
	for part in list:
		var weight := area(part.poly)
		mid += part.xf * middle(part.poly) * weight
		whole += weight
	mid /= maxf(1.0, whole)
	var own: Array[Dictionary] = []
	for part in list:
		own.append({"poly": part.poly, "xf": Transform2D(0.0, -mid) * part.xf, "page": part.page})
	_serial += 1
	var chunk := {
		"id": "p%d" % _serial, "parts": own, "at": pose() * mid, "rot": tilt, "vel": push, "spin": randf_range(-2.2, 2.2), "share": whole / FULL,
		"life": 2, "state": "fall", "age": 0.0, "size": 1.0, "hit": 0.0, "turn": 0.0, "wild": false,
	}
	chunks.append(chunk)
	while chunks.size() > MOST_CHUNKS:
		_crumble(chunks[0])
	return chunk


func chunk_pose(chunk: Dictionary) -> Transform2D:
	return Transform2D(chunk.rot, Vector2.ONE * chunk.size, 0.0, chunk.at)


## Parçanın dünya üstündeki kutusu.
func chunk_box(chunk: Dictionary) -> Rect2:
	var where := chunk_pose(chunk)
	var result := Rect2(chunk.at, Vector2.ZERO)
	for part: Dictionary in chunk.parts:
		var all: Transform2D = where * part.xf
		for point: Vector2 in part.poly:
			result = result.expand(all * point)
	return result


func _crumble(chunk: Dictionary) -> void:
	chunks.erase(chunk)
	game.fx.burst(chunk.at, Color("c3bddb"), 8 + int(chunk.share * 60.0), 130.0)


# ---------------------------------------------------------------- düşen parçalar

## Parça yere vurdu: alt sınıf doldurur.
func _landed(_chunk: Dictionary) -> void:
	pass


## Bacaklı parça oyuncuya sıçrarken değdi.
func _chunk_bites(_chunk: Dictionary) -> void:
	pass


func tick_chunks(delta: float) -> void:
	var pull := GRAVITY * (0.3 if game.arena.has_rule("yercekimsiz") else 1.0)
	var pit := game.arena.data.area
	for chunk: Dictionary in chunks.duplicate():
		if chunk not in chunks:
			continue
		chunk.age += delta
		chunk.hit = maxf(0.0, chunk.hit - delta)
		match chunk.state:
			"fall", "leap":
				chunk.vel.y += pull * delta
				chunk.at += chunk.vel * delta
				chunk.rot += chunk.spin * delta
				var now := chunk_box(chunk)
				if now.position.x < pit.position.x and chunk.vel.x < 0.0 or now.end.x > pit.end.x and chunk.vel.x > 0.0:
					chunk.vel.x *= -0.6
				if chunk.state == "leap" and now.grow(-5.0).intersects(game.player.box()):
					_chunk_bites(chunk)
				if chunk.vel.y > 0.0 and now.end.y >= ground():
					_land(chunk, now)
			"lie":
				chunk.rot = lerp_angle(chunk.rot, chunk.turn, 1.0 - exp(-11.0 * delta))
				chunk.at.y += ground() - chunk_box(chunk).end.y
				if chunk.age > (LIE if page < 2 else 2.0):
					_crumble(chunk)
			"run":
				_run(chunk, delta)


func _land(chunk: Dictionary, now: Rect2) -> void:
	chunk.at.y -= now.end.y - ground()
	if chunk.state == "fall" and chunk.vel.y > 170.0:
		chunk.vel = Vector2(chunk.vel.x * 0.5, -chunk.vel.y * 0.3)
		chunk.spin *= 0.4
		_landed(chunk)
		return
	chunk.vel = Vector2.ZERO
	chunk.spin = 0.0
	chunk.age = 0.0
	chunk.state = "run" if chunk.wild else "lie"
	chunk.turn = _flat(chunk)


# Parça sivri ucunda durmaz: en yakın kenarının üstüne yatar.
func _flat(chunk: Dictionary) -> float:
	var points := PackedVector2Array()
	for part: Dictionary in chunk.parts:
		points.append_array((part.xf as Transform2D) * (part.poly as PackedVector2Array))
	var hull := Geometry2D.convex_hull(points)
	var best: float = chunk.rot
	var least := INF
	for i in hull.size() - 1:
		var edge := hull[i + 1] - hull[i]
		if edge.length() < 14.0:
			continue
		var out := edge.orthogonal()
		if out.dot((hull[i] + hull[i + 1]) * 0.5) < 0.0:
			out = -out
		var turn := PI * 0.5 - out.angle()
		var gap := absf(angle_difference(chunk.rot, turn))
		if gap < least:
			least = gap
			best = turn
	return best


# Bacakları çıkar, doğrulur, oyuncuya koşar; yaklaşınca sıçrar.
func _run(chunk: Dictionary, delta: float) -> void:
	chunk.rot = lerp_angle(chunk.rot, 0.0, 1.0 - exp(-5.0 * delta))
	# Koca parça büzülür: hem kovalar hem görüşü kapatmaz.
	chunk.size = move_toward(chunk.size, minf(1.0, sqrt(0.09 / maxf(0.01, chunk.share))), delta * 0.9)
	var stand := chunk_box(chunk)
	chunk.at.y += ground() - LEGS * clampf(chunk.age * 3.0, 0.0, 1.0) - stand.end.y
	if chunk.age < 0.9:
		return
	var gap := game.player.position.x - (chunk.at.x as float)
	chunk.vel.x = move_toward(chunk.vel.x, signf(gap) * RUNNER_SPEED, 380.0 * delta)
	chunk.at.x = clampf(chunk.at.x + chunk.vel.x * delta, -310.0, 310.0)
	if absf(gap) < 74.0 and chunk.age > 1.8 and chunk.hit <= 0.0:
		chunk.state = "leap"
		chunk.age = 0.0
		chunk.vel = Vector2(clampf(gap * 1.7, -130.0, 130.0), -230.0)
