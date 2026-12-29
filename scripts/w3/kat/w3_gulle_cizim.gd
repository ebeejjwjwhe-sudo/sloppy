extends RefCounted
## BULDOK GÜLLESİ'nin görünüşü: oda üstten eğik görünür, ayakta duran her şey ayağının y'sine göre sırayla çizilir.
## Kırık parçaları uçar, yere düşünce orada kalır; yeni oda inince eski zemin ikiye ayrılıp kayar.

const Tasma := preload("res://scripts/w3/kat/w3_gulle_tasma.gd")
const LEASH := Color("e8434f")
const MOST_SCRAPS := 150
const MOST_CHUNKS := 110

var k: Node2D
var chunks: Array[Dictionary] = []
var scraps: Array[Dictionary] = []
var marks: Array[Dictionary] = []
var trail: Array[Vector2] = []
var gulp := 0.0
var pop := 0.0
var bump := 0.0
var _swap := 0.0
var _seen_hits := 0
var _list: Array = []


func tick(delta: float) -> void:
	gulp = maxf(0.0, gulp - delta)
	pop = maxf(0.0, pop - delta * 2.5)
	bump = maxf(0.0, bump - delta * 4.0)
	_swap = maxf(0.0, _swap - delta * 1.5)
	if int(k.shot.hits) != _seen_hits:
		_seen_hits = int(k.shot.hits)
		bump = 1.0
	if k.mode >= k.FLY or k.tur.on() or not k.finale.is_empty():
		trail.append(k.at)
		if trail.size() > 9:
			trail.pop_front()
	elif not trail.is_empty():
		trail.pop_front()
	for i in range(chunks.size() - 1, -1, -1):
		var bit := chunks[i]
		bit.vz = float(bit.vz) - 560.0 * delta
		bit.z = float(bit.z) + float(bit.vz) * delta
		bit.at += bit.vel * delta
		if float(bit.z) <= 0.0:
			chunks.remove_at(i)
			if scraps.size() >= MOST_SCRAPS:
				scraps.pop_front()
			bit.at = (bit.at as Vector2).clamp(k.area.position, k.area.end + Vector2(0, 8))
			scraps.append(bit)


func shatter(thing: Dictionary) -> void:
	var r: float = thing.r
	var tint := Color(str(k.THINGS[int(thing.n)].tint))
	for i in mini(int(r * 0.55) + 3, MOST_CHUNKS - chunks.size()):
		var way: Vector2 = Vector2.from_angle(randf() * TAU) * randf_range(20.0, 150.0) + thing.vel * 0.35
		var shade := tint if i % 3 != 0 else tint.darkened(0.35) if i % 2 == 0 else Color("fff6e4")
		chunks.append({"at": thing.at + Vector2.from_angle(randf() * TAU) * r * 0.5, "vel": way, "z": randf_range(4.0, r * 1.4), "vz": randf_range(60.0, 210.0), "tint": shade, "size": Vector2(randf_range(2.0, 6.0), randf_range(2.0, 5.0))})
	k.fx.dust(thing.at, 0.0, 4)


func crack(at: Vector2, side: Vector2) -> void:
	if marks.size() > 18:
		marks.pop_front()
	marks.append({"at": at - side * 10.0, "top": side.y > 0.0, "turn": randf() * TAU, "n": 3 + randi() % 3})


func new_room() -> void:
	_swap = 1.0
	scraps.clear()
	marks.clear()


# ---------------------------------------------------------------- çizim

func draw() -> void:
	var shake: Vector2 = k.shift() - Vector2(k.cam, 0)
	_floor(shake)
	for bit in scraps:
		k.draw_rect(Rect2(bit.at + shake - bit.size * 0.5 + Vector2(0, 1), bit.size), Color(RetroUI.INK_BLACK, 0.35))
		k.draw_rect(Rect2(bit.at + shake - bit.size * 0.5, bit.size), bit.tint)
	k.tur.draw_walls(shake)
	_ground(shake)
	k.tur.draw_giant(shake)
	_standing(shake)
	for bit in chunks:
		k.draw_rect(Rect2(bit.at + shake - bit.size * 0.5 - Vector2(0, bit.z) - Vector2.ONE, bit.size + Vector2.ONE * 2.0), RetroUI.INK_BLACK)
		k.draw_rect(Rect2(bit.at + shake - bit.size * 0.5 - Vector2(0, bit.z), bit.size), bit.tint)
	_above(shake)
	k.tur.draw_talk(shake)
	if not k.tur.on() and not k.avize.is_empty():
		var av: Vector2 = k.avize.at + shake
		var flash := float(k.avize.hurt) > 0.0
		k.draw_line(Vector2(320, 22) + shake, av - Vector2(0, 16), RetroUI.ACCENT_AMBER, 2.5)
		k.draw_circle(av, 22.0, Color("a8f0ff", 0.22 + 0.08 * sin(k.clock * 8.0)))
		k.draw_arc(av, 22.0, 0, TAU, 24, Color.WHITE if flash else Color("a8f0ff"), 2.5)
		for side: float in [-18.0, 0.0, 18.0]:
			k.draw_line(av + Vector2(0, -10), av + Vector2(side, 6), RetroUI.ACCENT_AMBER, 2.0)
			k.draw_circle(av + Vector2(side, 8), 4.5, Color.WHITE if flash else Color("dff8ff"))
		for i in 3:
			k.draw_circle(av + Vector2(-10 + i * 10, -24), 3.0, RetroUI.ACCENT_AMBER if i < int(k.avize.hp) else Color("4a4460"))
		k.text(av + Vector2(0, 36), "ÇARP: %d KALDI" % int(k.avize.hp), 9, RetroUI.TEXT_LIGHT)
	_aim(shake)
	_panel()


func _page(room: int, at: Vector2, half := 0) -> void:
	var from := W3Art.cell("gulle_yer", room % k.ROOMS.size())
	if half != 0:
		from.size.x *= 0.5
		if half > 0:
			from.position.x += from.size.x
			at.x += from.size.x
	k.draw_texture_rect_region(W3Art.texture("gulle_yer"), Rect2(at, from.size), from)


func _floor(shake: Vector2) -> void:
	k.draw_rect(Rect2(0, 0, 640, 360), RetroUI.INK_BLACK)
	_page(k.rooms, Vector2(0, 22) + shake)
	k.tur.draw_floors(shake)
	if _swap > 0.0 and k.rooms > 0:
		var gone := (1.0 - _swap) * (1.0 - _swap) * 340.0
		_page(k.rooms - 1, Vector2(-gone, 22) + shake, -1)
		_page(k.rooms - 1, Vector2(gone, 22) + shake, 1)
	if k.swirl > 0.02:
		var mid: Vector2 = k.SPOTS[0] + shake
		for i in 7:
			var r := fposmod(i * 52.0 - k.clock * 70.0, 364.0)
			var a: float = k.clock * 2.4 + i
			k.draw_set_transform(mid, 0.0, Vector2(1.0, 0.52))
			k.draw_arc(Vector2.ZERO, r, a, a + 3.6, 28, Color(1, 1, 1, 0.24 * k.swirl * (1.0 - r / 380.0)), 9.0)
		k.draw_set_transform(Vector2.ZERO)
	for mark in marks:
		if mark.top:
			k.stamp("gulle_sey", 6, Vector2(mark.at.x, 48) + shake, 0.72)
		else:
			k.stamp("gulle_sey", mark.n, mark.at + shake, 0.9, Color(1, 1, 1, 0.75), mark.turn)


## Yerde duranlar: gölgeler, ateş, kemik, kutu, tasmanın yetiştiği yer.
func _ground(shake: Vector2) -> void:
	if k.mode == k.ORBIT:
		var mid: Vector2 = k.spots[k.orbit.pole] + shake
		k.draw_arc(mid, k.orbit.r, 0, TAU, 40, Color(1, 1, 1, 0.16), 2.0)
	for fire: Dictionary in k.fires:
		var high := minf(1.0, float(fire.left)) * (12.0 + 4.0 * sin(k.clock * 17.0 + fire.at.x))
		var foot: Vector2 = fire.at + shake
		k.draw_colored_polygon(PackedVector2Array([foot + Vector2(-7, 3), foot + Vector2(0, -high - 5.0), foot + Vector2(7, 3)]), Color("ff7a2c"))
		k.draw_colored_polygon(PackedVector2Array([foot + Vector2(-3, 3), foot + Vector2(0, -high * 0.5 - 2.0), foot + Vector2(3, 3)]), Color("ffe27a"))
	for spot: Vector2 in k.bones:
		k.stamp("gulle_sey", 2, spot + shake + Vector2(0, sin(k.clock * 5.0 + spot.x) * 2.0), 0.5)
	if not k.bone.is_empty():
		k.draw_arc(k.bone.at + shake, 16.0 + 4.0 * sin(k.clock * 9.0), 0, TAU, 24, Color("fff1c8"), 2.0)
		k.stamp("gulle_sey", 2, k.bone.at + shake, 0.9, Color.WHITE, k.clock * 3.0)
	for box: Dictionary in k.boxes:
		var tint: Color = Tasma.TINT[box.limb]
		var at: Vector2 = box.at + shake
		var grow := minf(1.0, float(box.age) * 4.0)
		k.draw_circle(at, 19.0 + 2.0 * sin(k.clock * 5.0), Color(tint, 0.28))
		for i in 3:
			var a: float = k.clock * 2.0 + i * TAU / 3.0
			k.draw_circle(at + Vector2(cos(a) * 15.0, -10.0 - fposmod(k.clock * 16.0 + i * 9.0, 22.0)), 1.6, Color(tint, 0.8))
		k.box(Rect2(at - Vector2(11, 9) * grow, Vector2(22, 20) * grow), tint.darkened(0.35))
		k.stamp("gulle_uzuv", 14 + box.limb if k.tasma.evolved[box.limb] else box.limb, at + Vector2(0, sin(k.clock * 4.0) * 1.5), 0.62 * grow)
		# Bu kutu takılırsa ne çıkacağı küçük resimle üstünde durur.
		var next: int = k.tasma.next_kind(box.limb)
		if next >= 0 and grow >= 1.0:
			var up := at + Vector2(0, -25)
			k.box(Rect2(up - Vector2(9, 8), Vector2(18, 16)), Color(RetroUI.HEADER_DARK, 0.9))
			k.stamp("gulle_uzuv", Tasma.frame_of(next, next < 6 and k.tasma.glue[next] == 2), up, 0.42)


func _shadow(at: Vector2, r: float, z := 0.0) -> void:
	k.draw_set_transform(at, 0.0, Vector2(1.0, 0.42))
	k.draw_circle(Vector2.ZERO, r * clampf(1.0 - z * 0.004, 0.3, 1.0), Color(RetroUI.INK_BLACK, 0.3))
	k.draw_set_transform(Vector2.ZERO)


func _standing(shake: Vector2) -> void:
	_list.clear()
	for thing: Dictionary in k.things:
		if float(thing.born) >= 0.0:
			_list.append([thing.at.y, 0, thing])
	for i: int in k.poles():
		if absf(k.spots[i].x - k.cam - 320.0) > 380.0 or k.tur.on() and i >= k.home_poles() and i < k.SPOTS.size():
			continue
		_list.append([k.spots[i].y + 4.0, 1, i])
	_list.append([k.at.y, 2, 0])
	_list.append([k.me.y, 3, 0])
	for item: Dictionary in k.shots:
		_list.append([item.at.y, 4, item])
	_list.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for row: Array in _list:
		match int(row[1]):
			0:
				_thing(row[2], shake)
			1:
				_pole(row[2], shake)
			2:
				_leash(shake)
				_dog(shake)
			3:
				_me(shake)
			4:
				_shot(row[2], shake)


func _thing(thing: Dictionary, shake: Vector2) -> void:
	var r: float = float(thing.r) * (1.0 + 0.25 * float(thing.grow))
	var at: Vector2 = thing.at + shake
	var z: float = thing.z
	_shadow(at + Vector2(0, 1), r, z)
	var size := r / 26.0
	var tremble := Vector2(sin(k.clock * 70.0 + thing.at.x), 0) * float(thing.shake) * 12.0
	var land := clampf(1.0 - (float(thing.born) - 0.1) * 4.0, 0.0, 1.0) * 0.2 if z <= 0.0 else 0.0
	var spot := at + tremble - Vector2(0, 29.0 * size - r * 0.3 + z)
	var tint := Color(1.6, 1.6, 1.6) if float(thing.shake) > 0.19 else Color.WHITE
	var sway := 0.0
	if thing.n >= k.CAT and thing.n <= k.GUEST and thing.n != k.PIANO:
		sway = sin(k.clock * 14.0 + thing.at.x * 0.1) * 0.1
	k.stamp("gulle_esya", thing.n, spot + Vector2(0, land * 20.0), size * (1.0 + land), tint, float(thing.turn) + sway, thing.n == k.CAT and float(thing.face) < 0.0)
	var left := float(thing.hp) / float(thing.full)
	if left < 0.95:
		k.stamp("gulle_sey", 3 if left > 0.66 else 4 if left > 0.33 else 5, spot, size * 0.85, Color(1, 1, 1, 0.85), float(thing.turn))
	if thing.n == k.PIANO:
		k.gauge(Rect2(at + Vector2(-24, 12), Vector2(48, 4)), left, RetroUI.ACCENT_RED)


func _pole(i: int, shake: Vector2) -> void:
	var at: Vector2 = k.spots[i] + shake
	var hut: Dictionary = k.tasma.huts[k.hut_of(i)]
	var near: bool = k.mode == k.FLY and k.near_pole() == i or k.mode == k.ORBIT and int(k.orbit.pole) == i
	_shadow(at + Vector2(0, 2), 14.0)
	if int(hut.kind) >= 0:
		k.stamp("gulle_sey", 7, at + Vector2(0, -8), 0.62)
	k.stamp("gulle_sey", 1 if near else 0, at + Vector2(0, -21), 0.88)
	if int(hut.kind) >= 0:
		var top := at + Vector2(0, -52 + sin(k.clock * 2.0 + i) * 1.5)
		if hut.fused:
			k.draw_circle(top, 14.0 + sin(k.clock * 6.0), Color(RetroUI.ACCENT_AMBER, 0.35))
		k.stamp("gulle_uzuv", Tasma.frame_of(hut.kind, hut.fused), top, 0.6)
		for n in int(hut.lv):
			k.draw_rect(Rect2(top + Vector2(-8 + n * 6, 13), Vector2(4, 3)), RetroUI.INK_BLACK)
			k.draw_rect(Rect2(top + Vector2(-7 + n * 6, 13), Vector2(3, 2)), RetroUI.ACCENT_AMBER)
		if int(hut.kind) < 6 and not hut.fused and int(k.tasma.glue[int(hut.kind)]) > 0:
			for g in 2:
				var dot := top + Vector2(-4 + g * 8, 20)
				k.draw_circle(dot, 3.0, RetroUI.INK_BLACK)
				k.draw_circle(dot, 2.0, RetroUI.ACCENT_AMBER if g < int(k.tasma.glue[int(hut.kind)]) else Color("5c5574"))
	if k.mode == k.ORBIT and int(k.orbit.pole) == i:
		# Kaç tur atıldı, tasma kaçta kopar.
		var most: int = k.most_turns()
		for n in most:
			var spot := at + Vector2((n - (most - 1) * 0.5) * 11.0, 17)
			k.draw_circle(spot, 4.5, RetroUI.INK_BLACK)
			k.draw_circle(spot, 3.2, RetroUI.ACCENT_AMBER if n < int(k.orbit.turns) else Color("6a6488"))
	elif k.mode == k.FLY and near and k.hooks < 3:
		k.text(at + Vector2(0, 26), "BASILI TUT", 12, RetroUI.ACCENT_AMBER)


func _leash(shake: Vector2) -> void:
	if k.tur.on():
		k.tur.draw_leash(shake)
		return
	if not k.finale.is_empty() or k.chase > 0.0:
		return
	var from: Vector2 = k.at + shake + Vector2(0, -8)
	var to: Vector2 = k.me + shake + Vector2(0, -12)
	var gap := from.distance_to(to)
	var tight: float = 1.0 if k.mode == k.ORBIT else k.power() if k.mode == k.STRETCH else clampf((gap - 30.0) / 26.0, 0.0, 1.0)
	var dots := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		dots.append(from.lerp(to, t) + Vector2(0, sin(t * PI) * (1.0 - tight) * 16.0) + Vector2(0, sin(k.clock * 60.0 + i) * 1.4 * (tight if k.mode == k.STRETCH else 0.0)))
	k.draw_polyline(dots, RetroUI.INK_BLACK, 6.0 - 2.0 * tight)
	k.draw_polyline(dots, LEASH.lightened(0.35 * tight), 3.4 - 1.4 * tight)


func _dog(shake: Vector2) -> void:
	var at: Vector2 = k.at + shake
	var big: float = k.size()
	var left: bool = k.face < 0.0
	if not k.finale.is_empty():
		if int(k.finale.kind) == 0:
			_tornado(at)
		return
	_shadow(at + Vector2(0, 2), 14.0 * big)
	if k.mode >= k.FLY or k.tur.on():
		var mid := at - Vector2(0, 11.0 * big)
		var way: Vector2 = k.vel.normalized()
		for i in trail.size():
			var a := float(i) / trail.size()
			k.draw_circle(trail[i] + shake - Vector2(0, 10.0 * big), 11.0 * big * a, Color("d69af0", 0.25 * a))
		if way == Vector2.ZERO:
			way = Vector2(k.tur.side, 0)
		k.tur.draw_ball(mid, false)
		_limbs(mid, way, big, false)
		k.stamp("gulle_kopek", 7 if int(k.shot.hits) >= 6 or k.chase > 0.0 else 6, mid, (0.78 + 0.22 * k.tur.fat) * big, Color.WHITE, k.spin, left)
		_limbs(mid, way, big, true)
		k.tur.draw_ball(mid, true)
		if gulp > 0.0:
			k.stamp("gulle_uzuv", 3, mid + way * 12.0 * big, 1.0 + gulp * 2.0)
		var br: float = k.breath()
		if br < 0.95:
			var warn := RetroUI.ACCENT_RED if br <= 0.05 else RetroUI.ACCENT_AMBER
			k.gauge(Rect2(at + Vector2(-16, 10), Vector2(32, 4)), br, warn)
			if br <= 0.05:
				k.draw_arc(mid, 17.0 * big, 0, TAU, 22, Color(RetroUI.ACCENT_RED, 0.55 + 0.3 * sin(k.clock * 14.0)), 2.0)
		return
	var frame := 4
	var hop := 0.0
	var wide := Vector2.ONE
	if k.dazed > 0.0:
		frame = 9
		for i in 3:
			var a: float = k.clock * 5.0 + i * TAU / 3.0
			k.draw_circle(at + Vector2(cos(a) * 16.0, -34.0 + sin(a) * 5.0), 2.4, RetroUI.ACCENT_AMBER)
	elif k.mode == k.STRETCH:
		frame = 5
		wide = Vector2(1.0 + 0.35 * k.power(), 1.0 - 0.12 * k.power())
		at.x += sin(k.clock * 55.0) * 1.6 * k.power()
	elif k._rest > 0.7:
		frame = int(k.clock * 9.0) % 4 if fposmod(k.clock, 3.2) > 0.7 else 4
		hop = absf(sin(k.clock * 9.0)) * 2.0
	else:
		frame = 10
	var body := at - Vector2(0, 24.0 * 0.86 * big + hop)
	_worn(body, big, left, false)
	k.stamp("gulle_kopek", frame, body, 0.86 * big * (wide.x if frame == 5 else 1.0), Color.WHITE, 0.0, left)
	_worn(body, big, left, true)
	if k.mode == k.REST and k.dazed <= 0.0 and not k.boxes.is_empty() and fposmod(k.clock, 4.0) < 1.2:
		k.text(at + Vector2(0, -50), "KOKU!", 10, Tasma.TINT[k.boxes[0].limb])


func _limb_frame(limb: int) -> int:
	return 14 + limb if k.tasma.evolved[limb] else limb


## Top olmuş köpeğin uzuvları.
func _limbs(mid: Vector2, way: Vector2, big: float, front: bool) -> void:
	for i: int in k.tasma.limbs.size():
		var limb: int = k.tasma.limbs[i]
		var off := (i - 0.5) * 9.0 if k.tasma.kind() >= 6 else 0.0
		var pops := 1.0 + 0.6 * pop if i == k.tasma.limbs.size() - 1 else 1.0
		match limb:
			0:
				if front:
					for side: float in [-1.0, 1.0]:
						k.stamp("gulle_uzuv", _limb_frame(0), mid + Vector2(side * 13.0 + off, 13.0) * big, 0.46 * big * pops, Color.WHITE, k.spin * 2.0 if not k.tasma.evolved[0] else 0.0)
			1:
				if not front:
					k.stamp("gulle_uzuv", _limb_frame(1), mid - way * 21.0 * big + way.orthogonal() * off, 0.72 * big * pops, Color.WHITE, way.angle() - PI * 0.5)
			2:
				if not front:
					k.stamp("gulle_uzuv", _limb_frame(2), mid + Vector2(off, -15.0 * big), (1.15 + 0.25 * sin(k.clock * 30.0)) * big * pops)
			3:
				if front:
					k.stamp("gulle_uzuv", _limb_frame(3), mid + way * 16.0 * big + way.orthogonal() * off, 0.66 * big * pops, Color.WHITE, 0.0, way.x < 0.0)


## Yürüyen köpeğin uzuvları.
func _worn(mid: Vector2, big: float, left: bool, front: bool) -> void:
	var side := -1.0 if left else 1.0
	for i: int in k.tasma.limbs.size():
		var limb: int = k.tasma.limbs[i]
		var off := (i - 0.5) * 10.0 if k.tasma.kind() >= 6 else 0.0
		if front and limb == 0:
			for x: float in [-14.0, 10.0]:
				k.stamp("gulle_uzuv", _limb_frame(0), mid + Vector2(x * side + off, 21.0) * big, 0.42 * big)
		elif not front and limb == 1:
			k.stamp("gulle_uzuv", _limb_frame(1), mid + Vector2(-24.0 * side, 6.0 + off) * big, 0.66 * big, Color.WHITE, -PI * 0.5 * side)
		elif not front and limb == 2:
			k.stamp("gulle_uzuv", _limb_frame(2), mid + Vector2(-6.0 * side + off, -12.0) * big, (1.05 + 0.08 * sin(k.clock * 6.0)) * big)
		elif front and limb == 3:
			k.stamp("gulle_uzuv", _limb_frame(3), mid + Vector2(-20.0 * side, -4.0 + off) * big, 0.55 * big, Color.WHITE, 0.0, not left)


func _me(shake: Vector2) -> void:
	if k.tur.on() and absf(k.me.x - k.cam - 320.0) > 380.0:
		return
	var at: Vector2 = k.me + shake
	_shadow(at + Vector2(0, 2), 9.0)
	var gap: Vector2 = k.at - k.me
	var left := gap.x < 0.0
	var frame := int(k.clock * 3.0) % 4
	var turn := 0.0
	if k.mode == k.STRETCH:
		frame = 4 + int(k.clock * 16.0) % 8
		turn = -0.4 * signf(gap.x) * k.power()
	elif k.mode == k.FLY:
		frame = 12
		turn = gap.angle() + (PI if left else 0.0) + sin(k.clock * 22.0) * 0.4
		at.y -= 5.0 + 4.0 * absf(sin(k.clock * 13.0))
	elif k.mode == k.ORBIT:
		frame = 12
		turn = sin(k.clock * 30.0) * 0.25
		at.x += 10.0
	k.stamp("disket", frame, at - Vector2(0, 15), 0.62, Color.WHITE, turn, left)
	if k.mode == k.FLY and k.vel.length() > 420.0 and fposmod(k.clock, 1.4) < 0.5:
		k.text(at + Vector2(0, -36), ["YAVAAAŞ!", "FREN!", "DUR OĞLUM!"][int(k.clock / 1.4) % 3], 9)


func _shot(item: Dictionary, shake: Vector2) -> void:
	var at: Vector2 = item.at + shake
	var left: bool = item.vel.x < 0.0
	_shadow(at + Vector2(0, 2), float(item.r) * 0.9)
	match str(item.kind):
		"teker":
			k.stamp("gulle_uzuv", 0, at - Vector2(0, 11 + absf(sin(float(item.turn))) * 7.0), 0.72, Color.WHITE, item.turn)
		"kamyon":
			k.stamp("gulle_uzuv", 10, at - Vector2(0, 26 + absf(sin(float(item.turn))) * 2.0), 2.1 if item.big else 1.8, Color.WHITE, 0.0, left)
		"araba":
			k.stamp("asfalt_araba", int(item.frame) * 2, at - Vector2(0, 24), 1.0, Color.WHITE, sin(float(item.turn)) * 0.08)
		"kopya":
			k.stamp("gulle_kopek", 6, at - Vector2(0, 11), 0.62, [Color("8ff0d0"), Color(0.3, 0.2, 0.5, 0.7), Color("ffb0d0")][int(item.frame)], item.turn, left)
		_:
			k.stamp("gulle_kopek", (int(item.frame) + int(k.clock * 14.0)) % 4, at - Vector2(0, 19), 0.8, [Color.WHITE, Color("8ff0d0"), Color("ffb0d0"), Color("fff0a0")][int(item.frame)], 0.0, left)


## Eşyaların üstünde duranlar.
func _above(shake: Vector2) -> void:
	for act: Dictionary in k.acts:
		if float(act.t) < 0.0:
			continue
		var at: Vector2 = act.at + shake
		var t: float = float(act.t) / float(act.life)
		match str(act.kind):
			"pervane":
				var r: float = float(act.r) * minf(1.0, float(act.t) * 6.0) * minf(1.0, (1.0 - t) * 5.0)
				if r > 6.0:
					for i in 4:
						var a: float = k.clock * 13.0 + i * TAU / 4.0
						var way := Vector2.from_angle(a)
						var side := way.orthogonal() * r * 0.13
						var mid := at - Vector2(0, 20)
						var blade := PackedVector2Array([mid + way * 5.0, mid + way * r * 0.5 + side, mid + way * r, mid + way * r * 0.55 - side])
						k.draw_colored_polygon(blade, Color("6fe0ff", 0.85) if i % 2 == 0 else Color("fff6e4", 0.85))
						blade.append(blade[0])
						k.draw_polyline(blade, RetroUI.INK_BLACK, 1.5)
					k.draw_arc(at - Vector2(0, 20), r, 0, TAU, 36, Color("6fe0ff", 0.4), 2.0)
			"hortum":
				_whirl(at, 96.0, float(act.r) * 0.62, 1.0 - absf(t * 2.0 - 1.0) * 0.4, Color("6fe0ff"))
			"dalga":
				for i in 3:
					var r := float(act.r) * t - i * 14.0
					if r > 4.0:
						k.draw_arc(at, r, 0, TAU, 44, Color([Color("6fe0ff"), Color("fff6e4"), Color("ffc52e")][i], 1.0 - t), 6.0 - i)
				k.text(at + Vector2(0, -60 - t * 20.0), "HAV" if not act.big else "HAAAAV", 18 + int(16.0 * t), Color(RetroUI.TEXT_LIGHT, 1.0 - t * 0.6))
			"dil":
				var tip := at.lerp(act.to + shake, sin(minf(1.0, t) * PI))
				k.draw_line(at - Vector2(0, 14), tip, RetroUI.INK_BLACK, 9.0)
				k.draw_line(at - Vector2(0, 14), tip, Color("ff7fa0"), 6.0)
				k.draw_circle(tip, 7.0, RetroUI.INK_BLACK)
				k.draw_circle(tip, 5.4, Color("ff7fa0"))
			"dus":
				k.stamp("gulle_sey", 9, at, 0.7 * (1.4 - 0.4 * t), Color(1, 1, 1, 0.7))
				var high := (1.0 - t * t) * 300.0
				if int(act.n) < 0:
					k.stamp("gulle_kopek", 7, at - Vector2(0, high + 12.0), 0.8, Color("ffe0ff"), t * 9.0)
				else:
					k.stamp("gulle_esya", act.n, at - Vector2(0, high + 18.0), 0.75, Color.WHITE, t * 2.0)
	if not k.finale.is_empty() and int(k.finale.kind) == 1:
		var t: float = k.finale.t
		var spots: Array[Vector2] = [Vector2(130, -160), Vector2(130, 200), Vector2(320, 180), Vector2(510, 200), Vector2(320, 200)]
		var n := mini(3, int(maxf(0.0, t + 0.05) / 0.6))
		var way := fposmod(t + 0.05, 0.6) / 0.6 if t < 2.35 else 1.0
		# Bastığı yerde bir an durur, sonra sıradakine zıplar.
		var hop := clampf((way - 0.35) / 0.65, 0.0, 1.0) if n > 0 else way * way
		var spot := spots[n].lerp(spots[n + 1], hop)
		var high := sin(hop * PI) * 110.0 if n > 0 else 0.0
		_shadow(Vector2(spot.x, maxf(180.0, spot.y)) + shake, 80.0, high)
		k.stamp("gulle_kopek", 11, spot + shake - Vector2(0, 74.0 + high), 3.4 if n < 3 or hop < 1.0 else 4.4, Color.WHITE)


func _whirl(at: Vector2, high: float, wide: float, alpha: float, tint: Color) -> void:
	for i in 8:
		var up := i / 7.0
		var sway := sin(k.clock * 5.0 + i * 0.7) * 6.0
		k.draw_set_transform(at + Vector2(sway, -up * high), 0.0, Vector2(1.0, 0.36))
		var a: float = k.clock * (13.0 - i) + i
		k.draw_arc(Vector2.ZERO, wide * (0.2 + 0.8 * up), a, a + 4.6, 26, Color(tint if i % 2 == 0 else Color("fff6e4"), alpha * 0.85), 9.0)
	k.draw_set_transform(Vector2.ZERO)


func _tornado(at: Vector2) -> void:
	_whirl(at, 190.0, 92.0, 1.0, Color("b06ad8"))
	for i in 5:
		var a: float = k.clock * 11.0 + i * TAU / 5.0
		k.stamp("gulle_kopek", i % 4, at + Vector2(cos(a) * (28.0 + 13.0 * i), -26.0 - 34.0 * i + sin(a) * 12.0), 0.7, Color.WHITE, a * 0.5, cos(a) < 0.0)


# ---------------------------------------------------------------- nişan ve panel

func _aim(shake: Vector2) -> void:
	if k.mode == k.STRETCH and k.pull.length() > 9.0:
		var at: Vector2 = k.at
		var way: Vector2 = -k.pull.normalized()
		var steps := int(6 + 22 * k.power())
		var marked: Array = []
		var tint := RetroUI.TEXT_LIGHT.lerp(RetroUI.ACCENT_AMBER, k.power())
		var area: Rect2 = k.area.grow(-8.0)
		for i in steps:
			at += way * 15.0
			if at.x < area.position.x or at.x > area.end.x:
				way.x = -way.x
				at.x = clampf(at.x, area.position.x, area.end.x)
			if at.y < area.position.y or at.y > area.end.y:
				way.y = -way.y
				at.y = clampf(at.y, area.position.y, area.end.y)
			var r := 3.6 - 2.0 * i / steps
			k.draw_circle(at + shake, r + 1.4, Color(RetroUI.INK_BLACK, 0.8))
			k.draw_circle(at + shake, r, tint)
			for thing: Dictionary in k.things:
				if marked.size() < 7 and not thing.gone and thing not in marked and thing.at.distance_to(at) < float(thing.r) + 10.0:
					marked.append(thing)
		# Yolun üstündekiler: neyi kıracağın bırakmadan görünür.
		for thing: Dictionary in marked:
			var spot: Vector2 = thing.at + shake - Vector2(0, float(thing.r) * 0.6)
			var far := float(thing.r) + 5.0 + sin(k.clock * 12.0) * 1.5
			for n in 4:
				var a := PI * 0.25 + n * PI * 0.5
				k.draw_arc(spot, far, a - 0.32, a + 0.32, 5, RetroUI.INK_BLACK, 5.0)
				k.draw_arc(spot, far, a - 0.26, a + 0.26, 5, tint, 2.5)
		k.draw_line(k._from + shake, k.pad.aim + shake, Color(1, 1, 1, 0.35), 2.0)
	elif k.mode == k.ORBIT:
		# Şimdi bırakırsan bu yöne gider.
		var way: Vector2 = k.vel.normalized()
		for i in range(2, 9):
			var spot: Vector2 = k.at + shake + way * i * 13.0 - Vector2(0, 8)
			k.draw_circle(spot, 4.2 - i * 0.3, Color(RetroUI.INK_BLACK, 0.7))
			k.draw_circle(spot, 3.0 - i * 0.25, RetroUI.ACCENT_AMBER)
	if k.guided():
		return
	if k.tasma.runs == 0 and k.mode != k.FLY:
		# İlk ders: el çekiyor, köpek öbür yana bakıyor.
		var t := fposmod(k.clock, 1.8) / 1.8
		var from: Vector2 = k.at + Vector2(6, -10)
		var to := from + Vector2(-78, 34) * minf(1.0, t * 1.6)
		if k.mode != k.STRETCH:
			k.draw_line(from, to, Color(RetroUI.TEXT_LIGHT, 0.8), 3.0)
			k.stamp("disket_el", 1 if t < 0.62 else 0, to, 1.3)
		k.text(Vector2(320, 334), "BIRAK, GÜLLE GİBİ GİTSİN" if k.mode == k.STRETCH else "SOL TUŞA BAS, GERİ ÇEK", 14, RetroUI.ACCENT_AMBER)
	elif k.teaching():
		k.text(Vector2(320, 334), "BASILI TUT: TASMA DİREĞE DOLANSIN", 14, RetroUI.ACCENT_AMBER)


func _slot(at: Vector2) -> void:
	k.box(Rect2(at - Vector2(14, 14), Vector2(28, 28)), Color(RetroUI.HEADER_DARK, 0.9))


func _panel() -> void:
	var tasma: Tasma = k.tasma
	# Sol alt: takılı iki uzuv ve ikisinin birlikte yaptığı şey.
	for i in 2:
		var at := Vector2(22 + i * 34, 338)
		_slot(at)
		if i < tasma.limbs.size():
			k.stamp("gulle_uzuv", _limb_frame(tasma.limbs[i]), at, 0.6 + 0.25 * (pop if i == tasma.limbs.size() - 1 else 0.0))
	var kind := tasma.kind()
	if kind >= 0:
		var fused := kind < 6 and tasma.glue[kind] == 2
		var tint: Color = Tasma.TINT[Tasma.PAIRS[kind][1] if kind < 6 else kind - 6]
		k.box(Rect2(76, 324, 28, 28), tint.darkened(0.5))
		k.stamp("gulle_uzuv", Tasma.frame_of(kind, fused), Vector2(90, 338), 0.62)
		k.text(Vector2(110, 336), Tasma.name_of(Tasma.entry_of(kind, fused)), 10, tint.lightened(0.3), false)
		k.text(Vector2(110, 349), "HER TAM TURDA", 8, RetroUI.TEXT_LIGHT, false)
	elif tasma.runs > 0 and tasma.limbs.size() < 2:
		k.text(Vector2(80, 342), "KOKULU KUTUYA GİR", 9, RetroUI.TEXT_LIGHT, false)
	# Sağ alt: uzuvların seviyesi.
	for m in tasma.opened():
		var at := Vector2(622 - (tasma.opened() - 1 - m) * 34, 338)
		_slot(at)
		k.stamp("gulle_uzuv", _limb_frame(m), at - Vector2(0, 3), 0.52)
		k.gauge(Rect2(at + Vector2(-12, 9), Vector2(24, 3)), tasma.share(m), Tasma.TINT[m])
		k.text(at + Vector2(9, -5), str(tasma.rank(m)), 9)
	var shown := 0
	for i in 6:
		if tasma.ready[i]:
			k.stamp("gulle_uzuv", 18 + i, Vector2(622 - shown * 24, 310), 0.62)
			shown += 1
	if k.bone_wait > 0.0:
		k.gauge(Rect2(464, 348, 24, 3), 1.0 - k.bone_wait / 5.0, RetroUI.TEXT_LIGHT)
	k.stamp("gulle_sey", 2, Vector2(476, 338), 0.62, Color.WHITE if k.bone_wait <= 0.0 else Color(0.5, 0.5, 0.6))
	if k.tur.on():
		k.tur.draw_panel()
		if k.tur.taken > 0:
			k.text(Vector2(590, 62), "x%d" % k.tur.taken, 20 + int(12.0 * bump), RetroUI.ACCENT_AMBER)
		return
	# Sol üst: hangi oda, ne kadarı yıkıldı.
	var left: int = k.things.filter(func(thing: Dictionary) -> bool: return not thing.guest).size()
	k.box(Rect2(10, 28, 118, 22), Color(RetroUI.HEADER_DARK, 0.88))
	k.text(Vector2(16, 38), k.ROOMS[k.rooms % k.ROOMS.size()], 9, RetroUI.TEXT_LIGHT, false)
	k.gauge(Rect2(16, 42, 106, 4), 1.0 - float(left) / maxf(1.0, k._started), RetroUI.ACCENT_RED)
	# Bu atışta kaç eşya kırıldı.
	if int(k.shot.hits) >= 3 and (k.mode >= k.FLY or bump > 0.0):
		k.text(Vector2(590, 50), "x%d" % int(k.shot.hits), 18 + int(12.0 * bump), RetroUI.ACCENT_AMBER)
