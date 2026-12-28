extends RefCounted
## EKRAN DELİNDİ: masada ölü piksel çıkar; üç ayrı pencere onu birden örtünce ekran delinir. Deliği sürükle: canlı, yazı, reklam, pencere, ne varsa yutar ve büyür.
## Doyunca deliğin arkasındaki masaüstü öne geçer; yutulanlar geri fışkırır. Ne çıkacağını yığdığın üç pencerenin bildiğin kesişimleri belirler (lit).
## Kaybetmek yok, kendi biter. Kat o sırada olayı, kesişimi ve coşkuyu bekletir.

const Masa := preload("res://scripts/w3/kat/w3_ust_masa.gd")

enum {OFF, READY, OPEN, TURN, SPIT}

## Ölü pikselin çıkması: oynanan saniye (ilki, sonrakiler). Üçüncü pencere açılmadan çıkmaz.
const WAIT: Array[float] = [34.0, 66.0]
const HUNGRY := 6.6
const MOST_R := 104.0
## Yutulan ve geri çıkan canlının payı.
const BITE := 0.2
const BACK := 0.55
const GRID := Vector2i(22, 12)
const PAGE := Rect2(0, 22, 640, 338)
const LINES: Array = [
	["DOSYA  DÜZEN  GÖRÜNÜM  YARDIM", Vector2(176, 72)], ["GERİ DÖNÜŞÜM KUTUSU", Vector2(48, 298)], ["TAMAM    İPTAL", Vector2(440, 236)],
	["YUTMA BENİ, BEN YAZIYIM", Vector2(212, 262)], ["YENİ KLASÖR (7)", Vector2(456, 118)], ["BAŞLAT", Vector2(30, 176)],
]

var k: Node2D
var mode := OFF
var t := 0.0
var played := 0.0
var holes := 0
var spot := Vector2(320, 180)
var at := Vector2(320, 180)
var r := 0.0
## Yığılan üç pencere ve onların bilinen kesişimleri.
var trio: Array[int] = []
var lit: Array[int] = []
var eaten := 0
var things := 0
var letters: Array[Dictionary] = []
## Deliğe dönerek giren pencerelerin görüntüsü: {id, at, t}
var ghosts: Array[Dictionary] = []
var _stash: Array[Dictionary] = []
var _beat := 0
var _left := 0
var _gulp := 0.0
var _bites := 0.0


## Gösteri sürüyor mu? (Ölü piksel beklerken oyun aynen işler.)
func on() -> bool:
	return mode >= OPEN


func step(delta: float) -> void:
	t += delta
	_gulp = maxf(0.0, _gulp - delta * 4.0)
	for ghost in ghosts:
		ghost.t = float(ghost.t) + delta
	ghosts = ghosts.filter(func(ghost: Dictionary) -> bool: return float(ghost.t) < 0.55)
	match mode:
		OFF:
			if k._idle < 4.0 and not k.wild() and k.finale.is_empty() and k.masa.opened() >= 3:
				played += delta
				if played >= WAIT[mini(holes, 1)]:
					appear(Vector2(randf_range(230.0, 410.0), randf_range(140.0, 220.0)))
		READY:
			if k.wild() or not k.finale.is_empty():
				return
			var where := spot if covering().size() >= 3 else triple()
			if where != Vector2.INF:
				spot = where
				open()
		OPEN:
			_eat(delta)
		TURN:
			r = lerpf(r, 780.0, minf(1.0, delta * 7.0))
			if t > 0.75:
				_other_side()
		SPIT:
			_spit()


func appear(where: Vector2) -> void:
	mode = READY
	t = 0.0
	spot = where
	k.play("cakis_uyari", 1.4)
	k.play("boss_glitch", 1.5)
	if holes == 0:
		k.shout("ÖLÜ PİKSEL ÇIKTI", Color("7fe3ff"))


## Ölü pikseli örten ayrı pencereler.
func covering() -> Array[int]:
	var ids: Array[int] = []
	for item: Dictionary in k.windows:
		if int(item.id) < 10 and float(item.off) <= 0.0 and int(item.id) not in ids and k.rect_of(item).has_point(spot):
			ids.append(int(item.id))
	return ids


## Üç ayrı pencere başka yerde üst üste geldiyse orası da delinir.
func triple() -> Vector2:
	var base: Array = k.windows.filter(func(item: Dictionary) -> bool: return int(item.id) < 10 and float(item.off) <= 0.0)
	for i in base.size():
		for j in range(i + 1, base.size()):
			for n in range(j + 1, base.size()):
				var a := int(base[i].id)
				var b := int(base[j].id)
				var c := int(base[n].id)
				if a == b or b == c or a == c:
					continue
				var cross: Rect2 = k.rect_of(base[i]).intersection(k.rect_of(base[j])).intersection(k.rect_of(base[n]))
				if cross.size.x > 14.0 and cross.size.y > 14.0:
					return cross.get_center()
	return Vector2.INF


func open() -> void:
	at = spot
	trio = covering()
	trio.sort()
	trio.resize(mini(3, trio.size()))
	lit.clear()
	for i in Masa.PAIRS.size():
		if Masa.PAIRS[i][0] in trio and Masa.PAIRS[i][1] in trio:
			for kind: int in [i * 2, i * 2 + 1]:
				if k.game.progress.dex.has("ust:kes_%d" % kind):
					lit.append(kind)
	mode = OPEN
	t = 0.0
	r = 8.0
	eaten = 0
	things = 0
	_beat = 0
	k.held = {}
	k.zones.clear()
	k._memory.clear()
	k.spots.clear()
	k.tilt = Vector2.ZERO
	_bites = 0.0
	_stash.clear()
	for item: Dictionary in k.windows.duplicate():
		if int(item.id) in trio:
			_swallow(item)
	things = 0
	letters.clear()
	if not k.quiet:
		for line: Array in LINES:
			var words: String = line[0]
			for i in words.length():
				if words[i] != " ":
					letters.append({"ch": words[i], "at": (line[1] as Vector2) + Vector2(i * 8.6, 0), "vel": Vector2.ZERO, "a": 0.0})
		k.fx.ring(at, Color("7fe3ff"), 220.0, 0.5)
	k.note("delik", at)
	k.shout("EKRAN DELİNDİ", RetroUI.ACCENT_RED)
	k.play("kesildi", 0.7)
	k.play("gol_yut", 0.6)
	k.jolt(7.0, 0.4)


func _swallow(item: Dictionary) -> void:
	var uid := int(item.uid)
	k.windows = k.windows.filter(func(one: Dictionary) -> bool: return int(one.uid) != uid)
	ghosts.append({"id": int(item.id), "at": item.at, "t": 0.0, "size": item.size})
	if not item.copy:
		_stash.append(item)
	things += 1


## Evrimleşmiş pencere deliği güçlendirir, ÜÇÜ BİR ARADA onu daha uzun açık tutar.
func _power() -> float:
	return 1.0 + 0.15 * trio.filter(func(i: int) -> bool: return k.masa.evolved[i]).size()


func _eat(delta: float) -> void:
	var goal := at
	var pace := 95.0
	if k.pad.fire:
		goal = k.pad.aim
		pace = 520.0
	else:
		var near := _nearest()
		if near != Vector2.INF:
			goal = near
	at = at.move_toward(goal, pace * delta).clamp(k.AREA.position, k.AREA.end)
	r = move_toward(r, minf(MOST_R, 24.0 + 1.5 * eaten + 0.3 * things), 90.0 * delta)
	var far := (120.0 + r * 1.3) * _power()
	var gone := []
	for c: Dictionary in k.critters:
		if _pull(c, far, 760.0, delta):
			gone.append(int(c.uid))
			_bites += BITE * float(c.worth)
	if not gone.is_empty():
		k.critters = k.critters.filter(func(c: Dictionary) -> bool: return int(c.uid) not in gone)
		eaten += gone.size()
		_gulp = 1.0
		k.play("gol_ham", 0.8 + 0.02 * mini(40, eaten), 50)
	var full := letters.size()
	letters = letters.filter(func(item: Dictionary) -> bool: return not _pull(item, far * 1.15, 560.0, delta))
	for item in letters:
		item.at += item.vel * delta
		item.vel *= exp(-1.6 * delta)
		item.a = float(item.a) + item.vel.x * delta * 0.02
	if letters.size() < full:
		things += full - letters.size()
		_gulp = maxf(_gulp, 0.5)
		k.play("cit", 1.1 + 0.4 * randf(), 45, -5.0)
	for item: Dictionary in k.windows.duplicate():
		var gap: Vector2 = at - item.at
		if gap.length() < far + 40.0:
			item.at += gap.normalized() * minf(gap.length(), 70.0 * delta)
		if gap.length() < r + 14.0:
			_swallow(item)
			k.play("gol_yut", 0.9)
	for ad: Dictionary in k.ads:
		if not ad.gone and at.distance_to(ad.at) < r + 12.0:
			ad.gone = true
			things += 1
			k._earn(ad.at, 4.0 * k._rate(), true)
			k.note("reklam", ad.at)
	if not k.cursor.is_empty() and at.distance_to(k.cursor.at) < r:
		k._earn(at, 12.0 * k._rate(), true)
		k.note("altin", at)
		k.cursor = {}
	if t > HUNGRY + (1.6 if k.has_up("ucuncu") else 0.0) or t > 2.2 and k.critters.is_empty():
		if eaten >= 30:
			k.note("dipsiz", at)
		mode = TURN
		t = 0.0
		k.play("gol_buyu", 0.6)
		k.jolt(6.0, 0.5)


## Bir şeyi deliğe çeker; içine düştüyse true.
func _pull(item: Dictionary, far: float, power: float, delta: float) -> bool:
	var gap: Vector2 = at - item.at
	var long := gap.length()
	if long < maxf(10.0, r * 0.85):
		return true
	if long < far:
		var way := gap / long
		item.vel += (way * power * (1.15 - long / far) + way.orthogonal() * power * 0.3) * delta
		item.vel = item.vel.limit_length(420.0)
	return false


func _nearest() -> Vector2:
	var best := Vector2.INF
	for c: Dictionary in k.critters:
		if best == Vector2.INF or at.distance_squared_to(c.at) < at.distance_squared_to(best):
			best = c.at
	return best


## Delik bütün ekranı aldı: artık arkadaki masaüstündeyiz.
func _other_side() -> void:
	mode = SPIT
	t = 0.0
	_beat = 0
	_left = mini(eaten, 38)
	k.critters.clear()
	k.ads.clear()
	k.acts.clear()
	letters.clear()
	at = Vector2(320, 182)
	k._earn(at, _bites * k._rate(), true)
	k._next_desk()
	k.art.skip_slide()
	if not lit.is_empty():
		var wishes := lit.duplicate()
		wishes.shuffle()
		k.menu.assign(wishes.slice(0, 4))
	# Üç pencere birbirine değerek döner; bildiklerin çoğunlukla GENİŞ ise iyice iner.
	var close := lit.filter(func(kind: int) -> bool: return kind % 2 == 1).size() * 2 >= lit.size() and not lit.is_empty()
	var places: Array[Vector2] = [Vector2(-55, -28), Vector2(55, -28), Vector2(0, 38)]
	if close:
		places = [Vector2(-39, -20), Vector2(39, -20), Vector2(0, 28)]
	var n := 0
	for item in _stash:
		item.vel = Vector2.ZERO
		item.still = 0.0
		item.age = -0.1 * n
		if int(item.id) in trio:
			item.at = at + places[n % 3]
			n += 1
		else:
			item.at = k._inside(at + Vector2(190.0 if item.at.x > 320.0 else -190.0, 70), item.size)
		k.windows.append(item)
	_stash.clear()
	for i in trio:
		k.masa.xp[i] = mini(Masa.XP[2], k.masa.xp[i] + 3 + eaten / 5)
	k.masa.mature(k)
	k.shout("%d CANLI GERİ ÇIKTI" % eaten if eaten > 0 else "ÖBÜR TARAF", RetroUI.ACCENT_AMBER)
	k.play("nakavt", 1.0)
	k.play("patla", 0.9)
	k.jolt(8.0, 0.4)


## Yutulanlar fışkırır, bilinen kesişimler sırayla patlar.
func _spit() -> void:
	r = maxf(0.0, 90.0 * (1.0 - t / 1.5))
	var due := int(eaten * minf(1.0, t / 1.0))
	while mini(eaten, 38) - _left < due and _left > 0:
		_left -= 1
		var wish: int = lit[_left % lit.size()] if not lit.is_empty() else k.menu.pick_random()
		var way := Vector2.from_angle(_left * 2.4)
		k._critter(wish, at + way * 14.0, {"guest": true, "vel": way * randf_range(150.0, 420.0), "z": 30.0, "vz": 150.0, "worth": BACK})
	if t > 0.5 + 0.26 * _beat and _beat < lit.size():
		var kind := lit[_beat]
		_beat += 1
		var space := Rect2(at - Vector2(44, 30), Vector2(88, 60))
		# Yapışık penceresi masada olan çift iki kez patlar.
		for i in 2 if kind / 2 in k.masa.saved else 1:
			k._effect(kind, space, Vector2.from_angle(_beat * 1.7), at + Vector2.from_angle(_beat * 1.7 + i * PI) * 70.0)
		k._say(at + Vector2.from_angle(_beat * TAU / 6.0) * Vector2(120, 70), Masa.name_of("kes_%d" % kind), Masa.TINT[Masa.PAIRS[kind / 2][kind % 2]], 14)
		k.jolt(3.0, 0.15)
	if t > maxf(1.6, 0.6 + 0.26 * lit.size()):
		mode = OFF
		played = 0.0
		holes += 1
		k._keep()


## Coşku ve F2 için: gösterisiz kapat, pencereleri geri koy.
func stop() -> void:
	if mode in [OPEN, TURN]:
		for item in _stash:
			k.windows.append(item)
		_stash.clear()
	letters.clear()
	ghosts.clear()
	mode = OFF
	played = 0.0


# ---------------------------------------------------------------- çizim

## Ekran kâğıt gibi deliğe doğru bükülür; geri çıkarken dışarı şişer.
func bend() -> float:
	match mode:
		OPEN:
			return minf(1.0, t * 1.6) * (1.0 + r / 130.0 + 0.15 * _gulp)
		TURN:
			return 1.8
		SPIT:
			return -1.1 * exp(-t * 4.0) * cos(t * 13.0)
	return 0.0


func warp(p: Vector2, power: float) -> Vector2:
	var gap := p - at
	var long := gap.length()
	if long < 0.5:
		return p
	var shift := power * 74.0 * exp(-long / 150.0)
	return at + gap.rotated(power * 0.55 * exp(-long / 120.0)) * (maxf(0.0, long - shift) / long)


func _uv(p: Vector2, desk: int, page: Vector2) -> Vector2:
	var cell := W3Art.cell("ust_masa", desk % 4)
	var share := ((p - PAGE.position) / PAGE.size).clamp(Vector2(0.002, 0.002), Vector2(0.998, 0.998))
	return (cell.position + share * cell.size) / page


## Bükülmüş duvar kâğıdı: tek üçgen listesi. false ise kat kendi düz resmini çizer.
func draw_wall(shake: Vector2) -> bool:
	var power := bend()
	if absf(power) < 0.02:
		return false
	var page := W3Art.texture("ust_masa")
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var shades := PackedColorArray()
	var order := PackedInt32Array()
	var desk: int = k.desks
	for y in GRID.y + 1:
		for x in GRID.x + 1:
			var p := PAGE.position + PAGE.size * Vector2(float(x) / GRID.x, float(y) / GRID.y)
			var q := warp(p, power)
			points.append(q + shake)
			uvs.append(_uv(p, desk, page.get_size()))
			var dark := clampf(1.0 - 0.55 * power * exp(-maxf(0.0, q.distance_to(at) - r) / 55.0), 0.25, 1.0)
			shades.append(Color(dark, dark, dark))
			if x < GRID.x and y < GRID.y:
				var i := y * (GRID.x + 1) + x
				order.append_array([i, i + 1, i + GRID.x + 1, i + 1, i + GRID.x + 2, i + GRID.x + 1])
	RenderingServer.canvas_item_add_triangle_array(k.get_canvas_item(), order, points, shades, uvs, PackedInt32Array(), PackedFloat32Array(), page.get_rid())
	# Oyunun çerçevesi de lastik gibi içeri çekilir.
	var frame := PackedVector2Array()
	for i in 97:
		var s := i / 24.0
		var corner: Array[Vector2] = [Vector2(4, 26), Vector2(636, 26), Vector2(636, 356), Vector2(4, 356), Vector2(4, 26), Vector2(636, 26)]
		frame.append(warp(corner[int(s)].lerp(corner[int(s) + 1], s - int(s)), power) + shake)
	k.draw_polyline(frame, RetroUI.INK_BLACK, 9.0)
	k.draw_polyline(frame, Color("fff6e4"), 5.0)
	k.draw_polyline(frame, RetroUI.ACCENT_RED, 2.0)
	return true


## Pencerelerin üstünde: ölü piksel, delik, uçuşan harfler, yutulan pencereler.
func draw(shake: Vector2) -> void:
	if mode == READY and not k.wild():
		_dead_pixel(spot + shake)
	if not on():
		return
	if mode != SPIT:
		_hole(shake)
	elif r > 4.0:
		for i in 5:
			k.draw_arc(at + shake, r * (0.3 + 0.2 * i), t * 9.0 + i, t * 9.0 + i + 4.0, 24, _rim(i), 5.0)
	for ghost in ghosts:
		var share := float(ghost.t) / 0.55
		var size: Vector2 = ghost.size * (1.0 - share * share)
		k.draw_set_transform((ghost.at as Vector2).lerp(at, share * share) + shake, share * 7.0)
		var what := int(ghost.id)
		k.draw_rect(Rect2(-size * 0.5 - Vector2(2, 2), size + Vector2(4, 4)), RetroUI.INK_BLACK)
		k.draw_texture_rect_region(W3Art.texture("ust_dunya"), Rect2(-size * 0.5, size), W3Art.cell("ust_dunya", what if what < 10 else Masa.PAIRS[what - 10][0]))
		k.draw_set_transform(Vector2.ZERO)
	for item in letters:
		var gap := at.distance_to(item.at)
		var size := clampf((gap - r) / 70.0, 0.3, 1.0)
		k.draw_set_transform(item.at + shake, item.a, Vector2(size, 1.0 + (1.0 - size) * 0.9) * minf(1.0, t * 4.0))
		k.draw_string_outline(W3Kat.BOLD, Vector2(-4, 5), item.ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, RetroUI.INK_BLACK)
		k.draw_string(W3Kat.BOLD, Vector2(-4, 5), item.ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("fff6e4"))
	k.draw_set_transform(Vector2.ZERO)


func _rim(i: int) -> Color:
	return Masa.TINT[trio[i % trio.size()]] if not trio.is_empty() else Color("7fe3ff")


## Delik: kenarı titrer, içinden sıradaki masaüstü görünür.
func _hole(shake: Vector2) -> void:
	var wide := r * (1.0 + 0.12 * _gulp)
	var circle := PackedVector2Array()
	for i in 44:
		var a := TAU * i / 44.0
		circle.append(at + Vector2.from_angle(a) * wide * (1.0 + 0.05 * sin(a * 7.0 + k.clock * 9.0) + 0.04 * sin(a * 3.0 - k.clock * 6.0)))
	var page := W3Art.texture("ust_masa")
	var screen := PackedVector2Array([PAGE.position, Vector2(640, 22), PAGE.end, Vector2(0, 360)])
	for piece: PackedVector2Array in Geometry2D.intersect_polygons(circle, screen):
		if piece.size() < 3:
			continue
		var uvs := PackedVector2Array()
		var moved := PackedVector2Array()
		for p in piece:
			uvs.append(_uv(p, k.desks + 1, page.get_size()))
			moved.append(p + shake)
		k.draw_polygon(moved, PackedColorArray([Color.WHITE]), uvs, page)
	for i in circle.size():
		circle[i] += shake
	circle.append(circle[0])
	if wide > 700.0:
		return
	for i in 3:
		var a: float = k.clock * (5.0 - i) + i * 2.0
		k.draw_arc(at + shake, wide * (0.9 - 0.13 * i), a, a + 2.6, 20, Color(_rim(i), 0.75), 4.0)
	k.draw_polyline(circle, RetroUI.INK_BLACK, 10.0)
	k.draw_polyline(circle, _rim(int(k.clock * 8.0)), 4.0)


func _dead_pixel(mid: Vector2) -> void:
	var ids := covering()
	var beat := 0.5 + 0.5 * sin(k.clock * 7.0)
	k.draw_circle(mid, 17.0 + 2.0 * beat, Color(RetroUI.INK_BLACK, 0.55))
	for i in 9:
		var on_now := int(k.clock * 11.0 + i * 5) % 4
		k.draw_rect(Rect2(mid + Vector2(i % 3 * 6 - 9, i / 3 * 6 - 9), Vector2(5, 5)), [Color("ff3f5a"), Color("5fff8a"), Color("4f8fff"), RetroUI.INK_BLACK][on_now])
	k.draw_arc(mid, 22.0 + 2.0 * beat, k.clock, k.clock + TAU * 0.92, 30, Color("7fe3ff"), 2.0)
	# Üç yuva: örten her ayrı pencere birini yakar.
	for i in 3:
		var pip := mid + Vector2((i - 1) * 15.0, 33)
		k.draw_rect(Rect2(pip - Vector2(6.5, 5), Vector2(13, 10)), RetroUI.INK_BLACK)
		k.draw_rect(Rect2(pip - Vector2(5, 3.5), Vector2(10, 7)), Masa.TINT[ids[i]] if i < ids.size() else Color("5c5574"))
	if holes < 2:
		k.text(Vector2(320, 342), "ÖLÜ PİKSELİN ÜSTÜNE 3 AYRI PENCERE YIĞ", 12, Color("7fe3ff"))


## Tur boyunca üstte: bu üç pencereden ne fışkıracak.
func draw_panel() -> void:
	if mode not in [OPEN, SPIT]:
		return
	var n := 0
	for i in Masa.PAIRS.size():
		if Masa.PAIRS[i][0] in trio and Masa.PAIRS[i][1] in trio:
			for kind: int in [i * 2, i * 2 + 1]:
				var mid := Vector2(172 + n * 24, 44)
				n += 1
				var got := kind in lit
				k.box(Rect2(mid - Vector2(10, 9), Vector2(20, 18)), Color(RetroUI.HEADER_DARK, 0.92))
				if got:
					var done := mode == SPIT and lit.find(kind) < _beat
					k.stamp("ust_simge", 4 + kind, mid, 0.42 * (1.25 if done else 1.0))
				else:
					k.text(mid + Vector2(0, 5), "?", 12, Color("8a84a8"))
	if mode == OPEN:
		k.text(Vector2(320, 342), "BASILI TUT, DELİĞİ GEZDİR: NE VARSA YUTSUN", 12, RetroUI.ACCENT_AMBER)
		k.text(at + Vector2(0, 6), str(eaten + things), 12 + int(6.0 * _gulp), RetroUI.TEXT_LIGHT)
