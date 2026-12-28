extends RefCounted
## HASTANIN İÇİNDEN HASTA ÇIKTI: karın boşalınca fermuar açılır, içinde daha küçük bir hasta yatar. Çift tıkla, ekran içine dalar; her katın içi başka bir yerdir,
## sen küçülmediğin için organların her dalışta büyür. En dipteki bebeğin burnunu gıdıklarsın, hapşırır ve her şey bütün katlardan dışarı uçar.
## Elindeki organlar sonucu belirler: hapşırık dikili karışımı bir kez daha yapar, sonraki hastaya da tuttuğun organın kaçak eşi düşer (ÇİFT dikmek için).

const Organ := preload("res://scripts/w3/kat/w3_ameliyat_organ.gd")
## Yakınlaşma: içerideki hasta dışarıdakinin bu kadarıdır.
const ZOOM := 0.24
const DEEP := 3
const KAPI_TIME := 3.2
const DIVE := 0.8
const ROOM_TIME := 11.0
const BABY_TIME := 9.0
const BLAST := 3.0
const GROW: Array[float] = [1.0, 1.3, 1.65, 2.1]
const SKIN: Array[Color] = [Color("f2b98f"), Color("f0a04a"), Color("d8a860"), Color("a8b4c8"), Color("ffc8b0"), Color("8fd86a")]
const INSIDES: Array[Dictionary] = [
	{"name": "İÇİ KÜVETMİŞ", "tint": "7fd8ff", "drag": 0.9},
	{"name": "İÇİ BEKLEME ODASIYMIŞ", "tint": "ffd98a", "drag": 1.1},
	{"name": "İÇİ BUZDOLABIYMIŞ", "tint": "c8f0ff", "drag": 0.2},
	{"name": "İÇİ SAATÇİYMİŞ", "tint": "ffc070", "drag": 2.1},
]
const MOAN: Array[String] = ["ÜFLEME, GIDIKLANIYORUM", "KALBİN BURNUMA DEĞDİ", "YALAMA!", "ÖYLE BAKMA"]

var k: Node2D
var on := false
## kapi: küçük hasta bekliyor, dal: içine giriyoruz, oyna: o katın içi, hapsu: her şey dışarı
var phase := ""
var t := 0.0
var level := 0
var view := 0.0
var rooms: Array[int] = []
var skins: Array[int] = []
var tease := 0.0
var flinch := 0.0
var moan := ""
## Dalışta çıkan parçaların türleri; hapşırıkta hepsi geri uçar.
var cargo: Array[int] = []
var tickets := 0
var _beat := 0.0
var _said := false
var _oval := PackedVector2Array()
var _last_rooms: Array = []


func start() -> void:
	on = true
	level = 0
	view = 0.0
	tease = 0.0
	flinch = 0.0
	tickets = 0
	cargo.clear()
	skins.assign([k.guest_skin])
	for i in DEEP:
		skins.append((int(k.guest_skin) + 1 + i) % 6)
	# Her seferinde önce geçen sefer görülmeyen iki yer gelir.
	var list := range(INSIDES.size()).filter(func(n: int) -> bool: return not n in _last_rooms)
	list.shuffle()
	rooms.assign(list.slice(0, 2))
	_last_rooms = rooms.duplicate()
	_open_door()
	k.shout("HASTANIN İÇİNDEN HASTA ÇIKTI", RetroUI.ACCENT_AMBER)


func stop() -> void:
	on = false
	phase = ""


func busy() -> bool:
	return on and phase in ["dal", "hapsu"]


func _to(what: String) -> void:
	phase = what
	t = 0.0


func _open_door() -> void:
	_to("kapi")
	k.play("gol_tipa", 0.8 + 0.25 * level)
	k.jolt(3.0, 0.2)
	for j: Dictionary in k.junk:
		if int(j.state) == 0:
			j.vel = (j.at - k.MID).normalized() * 420.0 + Vector2.UP
			k._out(j, true)


## Hangi katın içindeyiz (INSIDES sırası); -1 sıradan karın.
func place() -> int:
	return rooms[level - 1] if on and level in [1, 2] else -1


func grow() -> float:
	return GROW[level] if on else 1.0


## Küçük hastaya çift tık: içine dal.
func dive() -> void:
	if phase != "kapi":
		return
	_to("dal")
	k.junk.clear()
	k.acts.clear()
	k.play("gol_yut", 0.7)
	k.play("kaydir", 0.6 + 0.2 * level)


func _enter() -> void:
	level += 1
	view = level
	_to("oyna")
	_beat = 0.6
	k.slots.clear()
	k.junk.clear()
	k.belly = 0
	k.jolt(4.0, 0.2)
	if level == DEEP:
		_said = false
		k.shout("EN KÜÇÜĞÜ SADECE NEZLEYMİŞ", Color("ffc8b0"))
		return
	var inside := INSIDES[place()]
	k.shout(inside.name, Color(str(inside.tint)))
	# İçerideki hastanın da organı var: biri elindekinin eşi, biri başka.
	var own: int = k.hand[0] if not k.hand.is_empty() and k.hand[0] < 4 else 0
	var other := (own + 1 + randi() % maxi(1, k._open - 1)) % int(k._open)
	for one: Array in [[own, k.SPOTS[randi() % 2 * 2]], [other, k.SPOTS[1 + randi() % 2 * 2]]]:
		k.slots.append({"what": one[0], "at": one[1], "wait": 2.0, "beat": 1.0})
	match place():
		0:
			for i in 17:
				k._piece(5, k._spot(), {"z": 60.0 + i * 5.0})
			k._piece(k.CORK, k.MID, {"born": 1.0})
		1:
			for row in 4:
				for n in 6:
					k._piece(11, k.MID + Vector2(-125 + n * 50, -66 + row * 44), {"turn": 0.0, "mass": 1.0, "z": 40.0 + n * 14.0})
		2:
			for i in 16:
				k._piece([2, 10].pick_random(), k._spot(), {"z": 60.0 + i * 5.0})
			for i in 3:
				k._piece(k.ICE, k.rim(TAU * i / 3.0 + 0.5, 0.45), {"z": 90.0})
		3:
			for i in 18:
				k._piece(12, k._spot(), {"z": 60.0 + i * 5.0})


func step(delta: float) -> void:
	t += delta
	flinch = maxf(0.0, flinch - delta * 1.6)
	match phase:
		"kapi":
			if t >= KAPI_TIME:
				dive()
		"dal":
			var share := clampf(t / DIVE, 0.0, 1.0)
			view = level + share * share * (3.0 - 2.0 * share)
			if share >= 1.0:
				_enter()
		"oyna":
			if level == DEEP:
				if tease >= 1.0 or t > BABY_TIME:
					_sneeze()
				elif t > 1.0 and not _said:
					_said = true
					k._say(k.MID - Vector2(0, 80), "BURNUM KAŞINIYOR", RetroUI.TEXT_LIGHT, 13)
			else:
				_live(delta)
				if t > 1.0 and (k.left_inside() <= 2 or t > ROOM_TIME):
					_open_door()
		"hapsu":
			var share := clampf((t - 0.5) / (BLAST - 0.5), 0.0, 1.0)
			var was := ceili(view)
			view = DEEP * (1.0 - share)
			if ceili(view) != was:
				k.play("patla", 0.7 + 0.12 * (DEEP - was), 60)
				k.jolt(7.0, 0.25)
			if t >= BLAST:
				_done()


## O yerin kendi huyu: dalga, zil.
func _live(delta: float) -> void:
	_beat -= delta
	if _beat > 0.0:
		return
	match place():
		0:
			_beat = 2.4
			var way := 1.0 if randf() < 0.5 else -1.0
			for j: Dictionary in k.junk:
				if int(j.state) == 0:
					j.vel += Vector2(way * 130.0, randf_range(-30, 30)) / float(j.mass)
			k.play("gol_yuz", 1.2, 90)
		3:
			_beat = 1.7
			for j: Dictionary in k.junk:
				if int(j.state) == 0:
					j.vz = randf_range(130.0, 190.0)
					j.vel += Vector2.from_angle(randf() * TAU) * 110.0
			k.play("cit", 1.6)
		_:
			_beat = 9.0


## Bir parça çıktı (katın _out'undan).
func took(n: int) -> void:
	tickets += 1
	if cargo.size() < 60:
		cargo.append(n)


## Bebeğin yanında bırakılan organ burnunu gıdıklar; iki organ daha çok.
func tickle(where: Vector2, strong: float, parts: Array[int]) -> void:
	if phase != "oyna" or level != DEEP or where.distance_to(k.MID) > 130.0:
		return
	tease += (0.36 + 0.12 * maxi(0, parts.size() - 1)) * clampf(strong, 0.3, 1.2)
	flinch = 1.0
	k._say(k.MID - Vector2(0, 80), "HA" + "A".repeat(int(tease * 5.0)) + "...", RetroUI.TEXT_LIGHT, 14 + int(8.0 * minf(1.0, tease)))
	moan = MOAN[parts[0]] if not parts.is_empty() else "ELİN SOĞUK"
	k.play("boss_laf", 2.0 + 0.3 * tease)
	k.jolt(1.0 + 3.0 * tease, 0.15)


func _sneeze() -> void:
	_to("hapsu")
	k.slots.clear()
	k.junk.clear()
	k.acts.clear()
	while cargo.size() < 24:
		cargo.append(randi() % 14)
	k.nest_sneeze()
	k.play("hapsu", 0.6)
	k.play("buyuk_surum", 1.2)
	k.jolt(9.0, 0.5)
	if not k.quiet:
		k._say(k.MID - Vector2(0, 40), "HAPŞUUU!", Color("8fd8ff"), 30)


func _done() -> void:
	stop()
	view = 0.0
	k.nest_done()


# ---------------------------------------------------------------- görünüş

## Katın bir noktası, içteki s ölçekli hastada nereye düşer?
func _spot_at(where: Vector2, s: float, shake: Vector2) -> Vector2:
	return k.MID + (where - k.MID) * s + shake


func draw(shake: Vector2) -> void:
	if _oval.is_empty():
		for i in 48:
			_oval.append(k.rim(TAU * i / 48.0))
	k.draw_rect(Rect2(0, 0, 640, 360), RetroUI.INK_BLACK)
	var top := maxi(0, floori(view) - 1)
	var low := mini(DEEP, ceili(view))
	if phase == "kapi":
		low = mini(DEEP, level + 1)
	for n in range(top, low + 1):
		var s := pow(ZOOM, n - view)
		if s > 6.0:
			continue
		if phase == "kapi" and n == level + 1:
			s *= minf(1.0, t * 3.0) * (1.0 + 0.04 * sin(k.clock * 9.0))
			_door(shake)
		elif n > level and phase == "dal":
			_door(shake, pow(ZOOM, level - view))
		if s > 0.004:
			_patient(n, s, shake)
	if phase == "kapi":
		_invite(shake)
	if phase == "hapsu":
		_blast(shake)


## Yarığın içi karanlık, kenarı fermuar dişi.
func _door(shake: Vector2, s := 1.0) -> void:
	var open := minf(1.0, t * 4.0) if phase == "kapi" else 1.0
	k.draw_set_transform(k.MID * (1.0 - s) + shake, 0.0, Vector2(s, s))
	var hole := PackedVector2Array()
	for i in 32:
		var turn := TAU * i / 32.0
		hole.append(k.MID + Vector2(cos(turn) * 112.0, sin(turn) * 62.0 * maxf(0.05, open)))
	k.draw_colored_polygon(hole, Color("2a1448"))
	hole.append(hole[0])
	k.draw_polyline(hole, RetroUI.INK_BLACK, 9.0)
	k.draw_polyline(hole, Color("ff9fb0"), 4.0)
	for i in 32:
		k.draw_rect(Rect2(hole[i] - Vector2(2.5, 2.5), Vector2(5, 5)), RetroUI.ACCENT_AMBER)
	k.draw_set_transform(Vector2.ZERO)


## n. hasta: dışı ten, içi kendi yeri, solunda başı.
func _patient(n: int, s: float, shake: Vector2) -> void:
	var skin := skins[n]
	if n == 0:
		k.draw_texture_rect_region(W3Art.texture("am_ic"), Rect2(_spot_at(Vector2(0, 22), s, shake), Vector2(640, 338) * s), W3Art.cell("am_ic", skin))
	else:
		k.draw_set_transform(k.MID * (1.0 - s) + shake, 0.0, Vector2(s, s))
		for ring: Array in [[1.2, RetroUI.INK_BLACK], [1.17, SKIN[skin]], [1.09, SKIN[skin].darkened(0.18)], [1.05, RetroUI.INK_BLACK]]:
			k.draw_colored_polygon(_shape(ring[0]), ring[1])
		if n == DEEP:
			_stars()
		else:
			_room(rooms[n - 1])
		k.draw_set_transform(Vector2.ZERO)
	var mood := 0
	if phase == "hapsu":
		mood = 2 if view < n + 0.4 else 1
	elif phase == "kapi" and n == level:
		mood = 1
	elif phase == "oyna" and n == level:
		mood = 1 if fposmod(t, 3.0) < 0.6 else 0
	if s < 2.5:
		k.stamp("am_yuz", skin * 3 + mood, _spot_at(Vector2(45, 196), s, shake), s, Color.WHITE, sin(k.clock * 1.4 + n) * 0.06)
	if n == DEEP and s < 3.0:
		_baby(s, shake)


func _shape(size: float) -> PackedVector2Array:
	var line := PackedVector2Array()
	for dot in _oval:
		line.append(k.MID + (dot - k.MID) * size)
	return line


## O yükseklikte karnın yarı genişliği.
func _half(y: float) -> float:
	return pow(maxf(0.0, 1.0 - pow((y - k.MID.y) / k.HALF.y, 4.0)), 0.25) * float(k.HALF.x)


func _room(what: int) -> void:
	var c: float = k.clock
	match what:
		0:
			k.draw_colored_polygon(_shape(1.02), Color("eef6fb"))
			k.draw_colored_polygon(_shape(0.95), Color("3f9fe0"))
			for i in 9:
				var y: float = k.MID.y - 100.0 + i * 25.0
				var half := _half(y) * 0.9
				var wave := PackedVector2Array()
				for n in 23:
					var x: float = k.MID.x - half + 2.0 * half * n / 22.0
					wave.append(Vector2(x, y + 4.0 * sin(x * 0.06 + c * (2.0 if i % 2 == 0 else -1.6) + i)))
				k.draw_polyline(wave, Color("7fd0ff") if i % 2 == 0 else Color("2f86cc"), 3.0)
			# Musluk ve köpük.
			k.draw_rect(Rect2(k.MID + Vector2(-9, -122), Vector2(18, 26)), RetroUI.INK_BLACK)
			k.draw_rect(Rect2(k.MID + Vector2(-6, -119), Vector2(12, 20)), Color("d0d8e4"))
			for i in 12:
				var foam: Vector2 = k.rim(TAU * i / 12.0 + 0.1 * sin(c + i), 0.92)
				k.draw_circle(foam, 9.0 + 3.0 * sin(c * 2.0 + i * 1.7), Color(1, 1, 1, 0.75))
		1:
			k.draw_colored_polygon(_shape(1.02), Color("cfae7a"))
			for row in 8:
				for n in 14:
					if (row + n) % 2 == 0:
						var tile := Rect2(k.MID + Vector2(-217 + n * 31, -124 + row * 31), Vector2(31, 31))
						if k.edge(tile.position) < 0.99 and k.edge(tile.end) < 0.99 and k.edge(Vector2(tile.end.x, tile.position.y)) < 0.99 and k.edge(Vector2(tile.position.x, tile.end.y)) < 0.99:
							k.draw_rect(tile, Color("e6cc98"))
			var board := Rect2(k.MID + Vector2(-54, 90), Vector2(108, 26))
			k.draw_rect(board.grow(2), RetroUI.INK_BLACK)
			k.draw_rect(board, Color("3a1420"))
			k.text(k.MID + Vector2(0, 108), "SIRA NO %03d" % (tickets + 412), 13, Color("ff6a4a"), true, 0)
		2:
			k.draw_colored_polygon(_shape(1.02), Color("bfe6f5"))
			for i in 4:
				var y: float = k.MID.y - 75.0 + i * 50.0
				var half := _half(y) * 0.97
				k.draw_line(Vector2(k.MID.x - half, y), Vector2(k.MID.x + half, y), Color("7fb8d0"), 5.0)
				k.draw_line(Vector2(k.MID.x - half, y - 3), Vector2(k.MID.x + half, y - 3), Color("eefaff"), 2.0)
			for i in 16:
				var flake := Vector2(k.MID.x - 190.0 + fposmod(i * 73.0 + c * 9.0, 380.0), k.MID.y - 95.0 + fposmod(i * 41.0 + c * 16.0, 190.0))
				k.draw_rect(Rect2(flake, Vector2(3, 3)), Color(1, 1, 1, 0.9))
			k.draw_circle(k.MID + Vector2(0, -104), 13.0, Color("fff2b0"))
		_:
			k.draw_colored_polygon(_shape(1.02), Color("6a4028"))
			k.draw_circle(k.MID, 106.0, RetroUI.INK_BLACK)
			k.draw_circle(k.MID, 101.0, Color("f6e6c0"))
			for i in 12:
				var way := Vector2.from_angle(TAU * i / 12.0)
				k.draw_line(k.MID + way * 82.0, k.MID + way * 95.0, RetroUI.INK_BLACK, 6.0 if i % 3 == 0 else 3.0)
			# Akrep ile yelkovan ters yöne koşar.
			k.draw_line(k.MID, k.MID + Vector2.from_angle(c * 2.2) * 76.0, RetroUI.INK_BLACK, 5.0)
			k.draw_line(k.MID, k.MID + Vector2.from_angle(-c * 0.9) * 48.0, Color("c03a3a"), 8.0)
			for i in 4:
				var cog: Vector2 = k.MID + Vector2(-160.0 if i < 2 else 160.0, -62.0 if i % 2 == 0 else 62.0)
				for n in 4:
					var way := Vector2.from_angle(c * (1.0 if i % 2 == 0 else -1.0) + PI * n / 4.0) * 30.0
					k.draw_line(cog - way, cog + way, Color("a8703a"), 9.0)
				k.draw_circle(cog, 20.0, Color("a8703a"))
				k.draw_circle(cog, 8.0, Color("6a4028"))


func _stars() -> void:
	k.draw_colored_polygon(_shape(1.02), Color("1c1440"))
	for i in 34:
		var spot: Vector2 = k.rim(i * 2.4 + k.clock * 0.05, 0.25 + 0.7 * fposmod(i * 0.618, 1.0))
		var big := 2.0 + 2.0 * absf(sin(k.clock * 2.0 + i))
		k.draw_rect(Rect2(spot - Vector2.ONE * big * 0.5, Vector2.ONE * big), Color("ffe27a") if i % 3 == 0 else Color("a890ff"))


## En küçük hasta: gıdıklandıkça başı şişer, burnu kızarır.
func _baby(s: float, shake: Vector2) -> void:
	var full := minf(1.0, tease)
	var gasp := clampf(t / 0.5, 0.0, 1.0) if phase == "hapsu" else 0.0
	var size := 1.9 + 0.8 * full + 0.5 * gasp * float(t < 0.5) + 0.08 * sin(k.clock * (4.0 + 26.0 * full)) + 0.15 * flinch
	var at := _spot_at(k.MID + Vector2(sin(k.clock * 40.0) * 5.0 * full * flinch, 0), s, shake)
	k.draw_set_transform(at + Vector2(0, 74.0 * s), 0.0, Vector2(s, s * 0.4))
	k.draw_circle(Vector2.ZERO, 40.0, Color(0, 0, 0, 0.35))
	k.draw_set_transform(at + Vector2(0, 58.0 * s), 0.0, Vector2(s, s))
	k.draw_colored_polygon(PackedVector2Array([Vector2(-16, -14), Vector2(16, -14), Vector2(27, 18), Vector2(-27, 18)]), RetroUI.INK_BLACK)
	k.draw_colored_polygon(PackedVector2Array([Vector2(-13, -12), Vector2(13, -12), Vector2(23, 15), Vector2(-23, 15)]), Color("8fe0e8"))
	k.draw_set_transform(Vector2.ZERO)
	var mood := 1 if tease > 0.05 or phase == "hapsu" else 0
	k.stamp("am_yuz", 12 + mood, at - Vector2(0, 8.0 * s), size * s, Color.WHITE, -0.35 * full + 0.5 * float(phase == "hapsu" and t > 0.5))
	k.draw_circle(at - Vector2(0, 6.0 * s), (5.0 + 9.0 * full) * s, Color("ff5a5a", 0.35 + 0.6 * full))
	if phase == "oyna":
		k.gauge(Rect2(k.MID + Vector2(-45, 84) + shake, Vector2(90, 7)), tease, Color("ff7a8a"))
		k.text(k.MID + Vector2(0, 110) + shake, moan if flinch > 0.0 else "YANINDA BASILI TUT, BIRAK: GIDIKLANSIN", 11)


func _invite(shake: Vector2) -> void:
	var beat := 0.5 + 0.5 * sin(k.clock * 9.0)
	k.draw_arc(k.MID + shake, 84.0 + 5.0 * beat, 0, TAU, 40, Color(RetroUI.ACCENT_AMBER, 0.6 + 0.4 * beat), 3.0)
	k.text(k.MID + Vector2(0, 92) + shake, "ÇİFT TIKLA, İÇİNE GİR", 14, RetroUI.ACCENT_AMBER)


## Dışarı uçuş: parçalar dipten ekrana doğru büyür.
func _blast(shake: Vector2) -> void:
	if t < 0.5:
		for i in 16:
			var way := Vector2.from_angle(TAU * i / 16.0)
			var far := 210.0 * (1.0 - t * 2.0) + 60.0
			k.draw_line(k.MID + way * far + shake, k.MID + way * (far + 34.0) + shake, Color(1, 1, 1, 0.55), 3.0)
		return
	var go := t - 0.5
	var fade := clampf((BLAST - t) * 2.5, 0.0, 1.0)
	for i in 22:
		var share := fposmod(i * 0.618 + go * 1.3, 1.0)
		if go * 1.3 < share:
			continue
		var way := Vector2.from_angle(i * 2.4)
		k.draw_line(k.MID + way * 420.0 * share * share + shake, k.MID + way * (420.0 * share * share + 60.0 * share) + shake, Color("bfe8ff", 0.6 * fade), 1.0 + 4.0 * share)
	for i in 64:
		var far := fposmod(i * 0.7549 + go * 0.95, 1.0)
		if go * 0.95 < far:
			continue
		var spin := float(1 if i % 2 == 0 else -1)
		var at: Vector2 = k.MID + Vector2.from_angle(i * 2.39996 + go * 0.4) * (12.0 + 470.0 * pow(far, 2.2))
		k.stamp("am_esya", cargo[i % cargo.size()], at + shake, 0.12 + 2.3 * far * far, Color(1, 1, 1, fade), spin * go * 6.0 + i)
	# Tuttuğun organın eşi de uçup bir sonraki hastaya kaçar.
	if k._gift >= 0:
		k.stamp("am_organ", int(k._gift) * 3 + 1, k.MID + Vector2(sin(go * 5.0) * 70.0, -40.0 * sin(go * 3.0)) + shake, 0.5 + go * 0.5, Color(1, 1, 1, fade), go * 5.0)
