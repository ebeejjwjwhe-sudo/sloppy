extends RefCounted
## ÜST ÜSTE'nin görünüşü: altta duvar kâğıdı, üstünde pencereler, onların kesişiminde yaşayan yer, en üstte canlılar ve balonları.

const Masa := preload("res://scripts/w3/kat/w3_ust_masa.gd")
const PX := 2.0 / 3.0

var k: Node2D
var _seen_desk := 0
var _slide := 0.0
var _hop := 0.0
var _seen_hits := 0
var _halo := 0.0


func tick(delta: float) -> void:
	_slide = maxf(0.0, _slide - delta * 1.6)
	_hop = maxf(0.0, _hop - delta * 4.0)
	_halo = maxf(0.0, _halo - delta)
	if k.desks != _seen_desk:
		_seen_desk = k.desks
		_slide = 1.0
	if int(k.shot.hits) != _seen_hits:
		_seen_hits = int(k.shot.hits)
		_hop = 1.0
		_halo = 1.6


## Delikten geçince yeni masaüstü zaten öndedir; kayma gösterisi olmaz.
func skip_slide() -> void:
	_seen_desk = k.desks
	_slide = 0.0


func draw() -> void:
	var shake: Vector2 = k.shift()
	_wall(shake)
	for spot: Dictionary in k.spots:
		_spot(spot, shake)
	for item: Dictionary in k.windows:
		_window(item, shake)
	for zone: Dictionary in k.zones:
		_zone(zone, shake)
	_partner(shake)
	_acts(shake, false)
	if k.delik.mode != k.Delik.TURN:
		_critters(shake)
	_acts(shake, true)
	_extras(shake)
	_names(shake)
	k.delik.draw(shake)
	if not k.tray_win.is_empty() and not k.delik.on():
		var at: Vector2 = k.tray_win.at + shake
		var box := Rect2(at - Vector2(38, 11), Vector2(76, 22))
		k.box(box, Masa.TINT[int(k.tray_win.id) % 4], 2.0)
		k.draw_rect(box.grow(2.5), Color("7fe3ff", 0.55 + 0.35 * sin(k.clock * 9.0)), false, 2.0)
		k.text(at + Vector2(0, 4), "SİMGE: KAYDIR", 8, RetroUI.TEXT_LIGHT)
	if not k.finale.is_empty():
		_finale(shake)
	_teach()
	if not k.delik.on():
		_panel()
	k.delik.draw_panel()


# ---------------------------------------------------------------- duvar ve pencere

func _wall(shake: Vector2) -> void:
	k.draw_rect(Rect2(0, 0, 640, 360), RetroUI.INK_BLACK)
	if k.delik.draw_wall(shake):
		return
	var page := W3Art.texture("ust_masa")
	k.draw_texture_rect_region(page, Rect2(Vector2(0, 22) + shake, Vector2(640, 338)), W3Art.cell("ust_masa", k.desks % 4))
	if _slide > 0.0 and k.desks > 0:
		var gone := (1.0 - _slide) * (1.0 - _slide) * 360.0
		k.draw_texture_rect_region(page, Rect2(Vector2(0, 22 + gone) + shake, Vector2(640, 338)), W3Art.cell("ust_masa", (k.desks - 1) % 4))
	if k.squeeze > 0.02:
		_shell(shake)


## Coşku: oyunun kendisi de bir pencere olur; dışında başka bir masaüstü vardır.
func _shell(shake: Vector2) -> void:
	var land: Rect2 = k.area().grow_individual(10, 6, 10, 10)
	land.position += shake
	var dark := Color("241c3a")
	for side: Rect2 in [Rect2(0, 22, 640, land.position.y - 22), Rect2(0, land.end.y, 640, 360 - land.end.y), Rect2(0, land.position.y, land.position.x, land.size.y), Rect2(land.end.x, land.position.y, 640 - land.end.x, land.size.y)]:
		if side.size.x > 0.0 and side.size.y > 0.0:
			k.draw_rect(side, dark)
	for i in 14:
		var spot := Vector2(24.0 + 91.0 * (i % 7), 44.0 if i < 7 else 338.0)
		if not land.grow(14.0).has_point(spot):
			k.stamp("ust_simge", i % 4, spot, 0.45, Color(1, 1, 1, 0.55))
	k.draw_rect(land.grow(2.0), RetroUI.INK_BLACK, false, 2.0)
	k.draw_rect(land, Color("fff6e4"), false, 3.0)
	var bar := Rect2(land.position - Vector2(1, 13), Vector2(land.size.x + 2, 12))
	k.box(bar, RetroUI.ACCENT_RED)
	k.text(bar.position + Vector2(6, 10), "SLOPPY.EXE", 9, RetroUI.TEXT_LIGHT, false, 2)


func _window(item: Dictionary, shake: Vector2) -> void:
	var space: Rect2 = k.rect_of(item)
	space.position += shake
	var up_now: bool = is_same(item, k.held)
	var what := int(item.id)
	# Tutulan pencere kalkar, yeni açılan büyüyerek gelir.
	var born := clampf(float(item.age) * 5.0, 0.05, 1.0)
	if born < 1.0:
		space = Rect2(space.get_center() - space.size * 0.5 * born, space.size * born)
	var alpha := 0.35 if float(item.off) > 0.0 else 1.0
	if item.copy:
		alpha = 0.72 if float(item.left) > 2.0 or fmod(float(item.left), 0.3) > 0.15 else 0.35
	var all := space.grow_individual(0, k.BAR, 0, 0)
	k.draw_rect(Rect2(all.position + (Vector2(6, 8) if up_now else Vector2(3, 4)), all.size), Color(RetroUI.INK_BLACK, 0.3 * alpha))
	k.draw_rect(all.grow(2.0), Color(RetroUI.INK_BLACK, alpha))
	if what < 10:
		k.draw_texture_rect_region(W3Art.texture("ust_dunya"), space, W3Art.cell("ust_dunya", what + (4 if k.masa.evolved[what] else 0)), Color(1, 1, 1, alpha))
		var tint: Color = Masa.TINT[what]
		k.draw_rect(Rect2(all.position, Vector2(all.size.x, k.BAR)), Color(tint, alpha))
		k.draw_rect(Rect2(all.position, Vector2(all.size.x, 2)), Color(tint.lightened(0.45), alpha))
		var rank: int = k.masa.rank(what)
		if rank < 3:
			k.draw_rect(Rect2(all.position + Vector2(0, k.BAR - 2.0), Vector2(all.size.x * k.masa.share(what), 2)), Color("fff6e4"))
		if born >= 1.0:
			var words: String = (Masa.name_of("evrim_%d" % what) if k.masa.evolved[what] else Masa.WINDOW[what]) + (" (2)" if item.copy else "")
			k.text(all.position + Vector2(5, 9), words, 9, RetroUI.TEXT_LIGHT, false, 2)
			for i in rank:
				k.draw_circle(all.position + Vector2(all.size.x - 24.0 - i * 7.0, 5.5), 2.6, RetroUI.INK_BLACK)
				k.draw_circle(all.position + Vector2(all.size.x - 24.0 - i * 7.0, 5.5), 1.7, RetroUI.ACCENT_AMBER)
	else:
		var both: Array = Masa.PAIRS[what - 10]
		k.draw_rect(Rect2(all.position, Vector2(all.size.x * 0.5, k.BAR)), Masa.TINT[both[0]])
		k.draw_rect(Rect2(all.position + Vector2(all.size.x * 0.5, 0), Vector2(all.size.x * 0.5, k.BAR)), Masa.TINT[both[1]])
		if born >= 1.0:
			k.text(all.position + Vector2(4, 9), Masa.name_of("kay_%d" % (what - 10)), 8, RetroUI.TEXT_LIGHT, false, 2)
		k.stamp("ust_sey", 7, all.position + Vector2(all.size.x * 0.5, -1), 0.4)
		if k.masa.saved.has(5 - (what - 10)):
			k.draw_rect(all.grow(3.5), Color(RetroUI.ACCENT_AMBER, 0.5 + 0.4 * sin(k.clock * 7.0)), false, 2.5)
	var x := Rect2(all.end.x - 14.0, all.position.y + 2.0, 10, 7)
	k.draw_rect(x, Color(RetroUI.ACCENT_RED, alpha))
	k.draw_line(x.position + Vector2(3, 1.5), x.position + Vector2(7, 5.5), Color("fff6e4"), 1.0)
	k.draw_line(x.position + Vector2(7, 1.5), x.position + Vector2(3, 5.5), Color("fff6e4"), 1.0)
	if k.has_up("yuru") and not up_now and float(item.still) > 0.8 and k.finale.is_empty():
		for side: float in [-0.25, 0.25]:
			var kick := sin(k.clock * 11.0 + side * 12.0) * 0.35
			k.stamp("ust_sey", 11, Vector2(space.get_center().x + space.size.x * side, space.end.y + 9.0), 0.5, Color.WHITE, kick, false)
	if float(item.off) > 0.0:
		k.stamp("ust_sey", 6, space.get_center(), 1.1, Color(1, 1, 1, 0.8), k.clock)


## Kesişim resmi: geniş olan bütün resmi alır, şerit boyunca akar.
func _fill(space: Rect2, kind: int, shade: Color, run := 0.0) -> void:
	var page := W3Art.texture("ust_kesisim")
	var from := W3Art.cell("ust_kesisim", kind)
	if kind % 2 == 1:
		k.draw_texture_rect_region(page, space, from, shade)
		return
	var tall := space.size.y > space.size.x
	var size := Vector2(space.size.y, space.size.x) if tall else space.size
	if tall:
		k.draw_set_transform(space.position + Vector2(space.size.x, 0), PI * 0.5)
	else:
		k.draw_set_transform(space.position)
	var high := minf(from.size.y, size.y / PX)
	var at := 0.0
	var skip := fposmod(run, from.size.x)
	while at < size.x - 0.5:
		var wide := minf(from.size.x - skip, (size.x - at) / PX)
		if wide < 0.5:
			skip = 0.0
			continue
		k.draw_texture_rect_region(page, Rect2(at, 0, wide * PX, size.y), Rect2(from.position + Vector2(skip, (from.size.y - high) * 0.5), Vector2(wide, high)), shade)
		at += wide * PX
		skip = 0.0
	k.draw_set_transform(Vector2.ZERO)


func _zone(zone: Dictionary, shake: Vector2) -> void:
	var space: Rect2 = zone.area
	space.position += shake
	var kind := int(zone.kind)
	var mid := space.get_center()
	if zone.soup:
		# Üç pencere birden: renkler birbirine girer.
		for i in 4:
			var strip := Rect2(space.position + Vector2(0, space.size.y * i / 4.0), Vector2(space.size.x, space.size.y / 4.0))
			k.draw_rect(strip, Masa.TINT[(i + int(k.clock * 6.0)) % 4])
		k.draw_rect(space, Color("fff6e4"), false, 3.0)
		return
	var flow: float = k.clock * 90.0 * (-signf(zone.along.x + zone.along.y))
	if zone.frozen:
		_fill(space, kind, Color(0.72, 0.78, 0.9))
		k.draw_rect(space, Color(1, 1, 1, 0.45))
		k.draw_rect(space, Color("a8e0ff"), false, 2.0)
		k.stamp("ust_sey", 5, mid - Vector2(0, 5), 0.5, Color.WHITE, sin(k.clock * 2.0) * 0.4)
		k.text(Vector2(clampf(mid.x, 70, 570), mid.y + 18), "YANIT VERMİYOR", 9, Color("d8f0ff"))
		return
	_fill(space, kind, Color.WHITE, flow)
	_alive(space, kind)
	var dragging: bool = not k.held.is_empty() and (is_same(zone.a, k.held) or is_same(zone.b, k.held))
	var wide_now: bool = minf(space.size.x, space.size.y) >= k.WIDE
	var edge := 2.0 + sin(k.clock * 8.0) * 0.8
	k.draw_rect(space.grow(1.5), RetroUI.INK_BLACK, false, 1.5)
	k.draw_rect(space, (Color("ff8a3c") if wide_now else Color("7fe3ff")) if dragging else Color("fff6e4"), false, edge + (1.0 if dragging else 0.0))
	if dragging and int(zone.a.id) < 10 and int(zone.b.id) < 10:
		k.text(Vector2(clampf(mid.x, 40, 600), clampf(mid.y + 3.0, 34, 348)), "GENİŞ" if wide_now else "ŞERİT", 9, Color("ff8a3c") if wide_now else Color("7fe3ff"))
	if int(zone.a.id) < 10 and int(zone.b.id) < 10 and k.masa.glue[kind / 2] > 0 and not kind / 2 in k.masa.saved:
		# Yapışma: bant dolunca iki pencere tek olur.
		var tape := Rect2(mid.x - 22, space.end.y - 7, 44, 4)
		k.gauge(tape, float(k.masa.glue[kind / 2]) / Masa.GLUE, RetroUI.ACCENT_AMBER)
		for g in Masa.GLUE:
			var dot := Vector2(mid.x + (g - (Masa.GLUE - 1) * 0.5) * 7.0, space.end.y - 11.0)
			k.draw_circle(dot, 2.2, RetroUI.INK_BLACK)
			k.draw_circle(dot, 1.4, RetroUI.ACCENT_AMBER if g < int(k.masa.glue[kind / 2]) else Color("5c5574"))
	# Donmaya yakın uyarı: kenar soğur.
	if float(zone.left) < 0.4 and k.masa.runs > 6 and int(zone.a.id) < 10:
		k.draw_rect(space, Color(0.66, 0.88, 1.0, 0.45 * (1.0 - float(zone.left) / 0.4)))


## Yeni doğan kesişimlerin adı, en üstte; yan yana gelenler alt alta dizilir, üst üste binmez.
func _names(shake: Vector2) -> void:
	var used: Array[Vector2] = []
	for zone: Dictionary in k.zones:
		if zone.soup or zone.frozen or float(zone.age) >= 1.5 or int(zone.a.id) >= 10 or zone.a.copy or zone.b.copy:
			continue
		var at: Vector2 = Vector2(clampf(zone.area.get_center().x, 70, 570), maxf(70.0, zone.area.position.y - 6.0 * minf(1.0, float(zone.age) * 6.0)))
		for turn in used.size():
			for old in used:
				if absf(old.x - at.x) < 130.0 and absf(old.y - at.y) < 15.0:
					at.y = old.y - 15.0 if old.y > 100.0 else old.y + 15.0
		used.append(at)
		k.text(at + shake, Masa.name_of("kes_%d" % int(zone.kind)), 13, Color(RetroUI.TEXT_LIGHT, minf(1.0, (1.5 - float(zone.age)) * 3.0)))


## Tutulan pencereyi hangi pencere bekliyor? En çok istenen eş, çerçevesiyle yanıp söner.
func _partner(shake: Vector2) -> void:
	if k.held.is_empty() or int(k.held.id) >= 10:
		return
	var votes: Array[int] = [0, 0, 0, 0]
	for c: Dictionary in k.critters:
		if int(c.state) == 0 and _wants(c, int(k.held.id)):
			var both: Array = Masa.PAIRS[int(c.wish) / 2]
			votes[both[1] if int(both[0]) == int(k.held.id) else both[0]] += 1
	var best := votes.find(votes.max())
	if votes[best] == 0:
		return
	for item: Dictionary in k.windows:
		if int(item.id) == best and not item.copy:
			var space: Rect2 = k.rect_of(item).grow_individual(0, k.BAR, 0, 0).grow(4.0 + 2.0 * sin(k.clock * 9.0))
			space.position += shake
			k.draw_rect(space, RetroUI.INK_BLACK, false, 5.0)
			k.draw_rect(space, RetroUI.ACCENT_AMBER, false, 2.5)


func _wants(c: Dictionary, what: int) -> bool:
	return what in Masa.PAIRS[int(c.wish) / 2]


## Kesişimin içinde kıpırdayan şeyler.
func _alive(space: Rect2, kind: int) -> void:
	var mid := space.get_center()
	var t: float = k.clock
	match kind:
		7:
			var r := minf(space.size.x, space.size.y) * 0.5
			for i in 3:
				var far := r * fposmod(1.0 - t * 0.8 - i / 3.0, 1.0)
				k.draw_arc(mid, maxf(2.0, far), t * 5.0 + i * 2.0, t * 5.0 + i * 2.0 + 3.4, 16, Color(1, 0.95, 0.8, 0.5), 2.0)
		3, 5, 1, 2:
			for i in 5:
				var spot := space.position + Vector2(space.size.x * fposmod(i * 0.37, 1.0), space.size.y * fposmod(1.0 - t * 0.5 - i * 0.23, 1.0))
				k.draw_circle(spot, 1.5 + i % 3, Color(1, 1, 1, 0.55))
		4, 8, 10:
			k.draw_rect(space, Color(1, 1, 1, 0.12 + 0.12 * sin(t * 22.0)))
		6, 9, 11:
			for i in 5:
				var spot := space.position + space.size * Vector2(fposmod(i * 0.61 + 0.1, 1.0), fposmod(i * 0.43 + t * (0.7 if kind == 6 else 0.15), 1.0))
				var big := 1.5 + 1.5 * absf(sin(t * 5.0 + i))
				k.draw_rect(Rect2(spot - Vector2.ONE * big * 0.5, Vector2.ONE * big), Color("ffe27a") if kind == 6 else Color(1, 1, 1, 0.8))


func _spot(spot: Dictionary, shake: Vector2) -> void:
	var fade := minf(1.0, float(spot.left) * 2.0)
	var space: Rect2 = spot.area
	space.position += shake
	_fill(space, spot.kind, Color(1, 1, 1, 0.9 * fade))
	k.draw_rect(space, Color("fff6e4", fade), false, 2.0)


# ---------------------------------------------------------------- canlılar

func _critters(shake: Vector2) -> void:
	var list: Array = k.critters.duplicate()
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.y < b.at.y)
	for c: Dictionary in list:
		var foot: Vector2 = c.at + shake
		k.draw_set_transform(foot, 0.0, Vector2(1.0, 0.4))
		k.draw_circle(Vector2.ZERO, clampf(11.0 - float(c.z) * 0.04, 4.0, 11.0) * float(c.size) * 0.85, Color(RetroUI.INK_BLACK, 0.32))
		k.draw_set_transform(Vector2.ZERO)
	for c: Dictionary in list:
		_critter(c, shake)
	for c: Dictionary in list:
		if int(c.state) == 0 and float(c.z) < 60.0 and k.delik.mode != k.Delik.OPEN:
			_bubble(c, shake)


func _critter(c: Dictionary, shake: Vector2) -> void:
	var happy := int(c.state) == 1
	var size: float = float(c.size) * 0.62
	if happy and float(c.left) < 0.2:
		size *= maxf(0.1, float(c.left) / 0.2)
	if k.delik.mode == k.Delik.OPEN:
		size *= clampf(c.at.distance_to(k.delik.at) / (k.delik.r + 46.0), 0.35, 1.0)
	var hop := 0.0
	var turn := 0.0
	if not happy:
		var moving: bool = c.walk.length() > 4.0 or c.vel.length() > 20.0
		hop = absf(sin(k.clock * 9.0 + int(c.uid))) * 2.5 if moving else 0.0
		turn = sin(k.clock * 9.0 + int(c.uid)) * (0.1 if moving else 0.0)
		if c.get("likes", false):
			turn = sin(k.clock * 34.0) * 0.14
			size *= 1.0 + 0.16 * minf(1.0, float(c.joy))
	elif c.vel.length() > 120.0:
		turn = k.clock * 9.0
	var spot: Vector2 = c.at + shake - Vector2(0, 18.0 * float(c.size) + float(c.z) + hop)
	var tint := Color("ffe9a0") if c.gold else Color.WHITE
	var frame := int(c.wish) * 2 + int(happy and c.match)
	k.stamp("ust_canli", frame, spot, size, tint, turn, float(c.face) < 0.0)
	if happy and not c.match:
		k.stamp("ust_sey", 8, spot - Vector2(0, 17.0 * float(c.size)), 0.32, Color.WHITE, turn)


## İstek: iki pencerenin rengi ve biçimi. Yanlış yerdeyse soluk, doğru yerdeyse dolar.
func _bubble(c: Dictionary, shake: Vector2) -> void:
	var big: float = 1.0 + 0.45 * (float(c.size) - 1.0)
	var spot: Vector2 = c.at + shake - Vector2(0, 41.0 * float(c.size) + float(c.z) * 0.6)
	spot.y = maxf(spot.y, 36.0)
	var likes: bool = c.get("likes", false)
	# Pencere tutarken onu isteyenlerin balonu büyür, ilgisizler küçülür.
	if not likes and not k.held.is_empty() and int(k.held.id) < 10:
		big *= 1.22 if _wants(c, int(k.held.id)) else 0.62
	var r := 11.0 * big
	k.draw_circle(spot, r + 1.5, RetroUI.INK_BLACK)
	k.draw_circle(spot, r, Color("fff6e4") if not likes else Color("c8f5a8"))
	k.draw_colored_polygon(PackedVector2Array([spot + Vector2(-3, r - 1), spot + Vector2(3, r - 1), spot + Vector2(0, r + 4)]), Color("fff6e4"))
	k.stamp("ust_simge", 4 + int(c.wish), spot, 0.37 * big)
	if float(c.joy) > 0.04:
		k.draw_arc(spot, r + 1.0, -PI * 0.5, -PI * 0.5 + TAU * minf(1.0, float(c.joy)), 20, Color("5fd86a") if likes else RetroUI.ACCENT_AMBER, 3.0)
	if not c.big.is_empty():
		k.text(spot + Vector2(r + 9, 4), "x%d" % c.big.size(), 10, RetroUI.ACCENT_AMBER)


# ---------------------------------------------------------------- kesişimin işi

func _acts(shake: Vector2, front: bool) -> void:
	for act: Dictionary in k.acts:
		var t: float = act.t
		if t < 0.0:
			continue
		var share := clampf(t / float(act.life), 0.0, 1.0)
		var spot: Vector2 = act.at + shake
		match str(act.kind):
			"cek", "delik":
				if not front:
					for i in 4:
						var far := float(act.r) * fposmod(1.0 - share * 1.6 - i * 0.25, 1.0)
						k.draw_arc(spot, maxf(3.0, far), t * 6.0 + i, t * 6.0 + i + 3.6, 26, Color(Color("c8a8ff") if act.kind == "delik" else Color("8fd8ff"), 0.7), 3.0)
					if act.kind == "delik":
						k.draw_circle(spot, 14.0 + 10.0 * share, RetroUI.INK_BLACK)
			"dus":
				if not front:
					k.draw_arc(spot, 46.0 * (1.2 - share * 0.4), 0, TAU, 24, Color(1, 0.4, 0.2, 0.5 + 0.5 * share), 2.0)
				else:
					k.stamp("ust_sey", 10, spot + Vector2(130, -220) * (1.0 - share), 0.9)
			"lazer":
				if front:
					var way: Vector2 = act.way * 700.0
					var wide := 22.0 * (1.0 - share)
					k.draw_line(spot - way, spot + way, Color("ff3f8a"), wide)
					k.draw_line(spot - way, spot + way, Color("ffd0e8"), wide * 0.45)
			"simsek":
				if front:
					var to: Vector2 = act.to + shake
					var line := PackedVector2Array([spot])
					for i in range(1, 6):
						line.append(spot.lerp(to, i / 6.0) + Vector2(randf_range(-9, 9), randf_range(-9, 9)))
					line.append(to)
					k.draw_polyline(line, Color("ffd23a"), 5.0 * (1.0 - share) + 1.0)
					k.draw_polyline(line, Color.WHITE, 2.0)
			"tufan":
				if front:
					_wave(spot.x, float(act.way))
			"yildiz":
				if front and act.dots.size() > 1:
					const RAIN: Array[Color] = [Color("ff5a5a"), Color("ffb03a"), Color("ffe04a"), Color("5fd86a"), Color("4fa8ff")]
					var dots: Array = act.dots
					for i in 5:
						var line := PackedVector2Array()
						for dot: Vector2 in dots:
							line.append(dot + shake + Vector2(0, (i - 2) * 3.0 - 10.0))
						k.draw_polyline(line, RAIN[i], 3.0)
					k.draw_circle(dots[-1] + shake - Vector2(0, 10), 6.0 + sin(k.clock * 20.0), Color.WHITE)
	if not front:
		return
	for bit: Dictionary in k.shards:
		if bit.dog:
			k.stamp("gulle_kopek", int(k.clock * 10.0) % 2, bit.at + shake - Vector2(0, 14), 0.8, Color.WHITE, sin(k.clock * 14.0) * 0.12)
		else:
			k.stamp("ust_sey", 6, bit.at + shake, 0.42, Color.WHITE, k.clock * 14.0 + bit.vel.x)


func _wave(x: float, way: float) -> void:
	for n in 3:
		var line := PackedVector2Array()
		for i in 18:
			var y := 22.0 + i * 20.0
			line.append(Vector2(x - way * n * 13.0 + 9.0 * sin(y * 0.06 + k.clock * 12.0 + n), y))
		k.draw_polyline(line, [Color("fff6e4"), Color("8fd8ff"), Color("3f9ff0")][n], 14.0)


# ---------------------------------------------------------------- olay ve SON

func _extras(shake: Vector2) -> void:
	for ad: Dictionary in k.ads:
		var born := minf(1.0, float(ad.age) * 6.0)
		k.stamp("ust_sey", int(ad.n), ad.at + shake, 1.25 * born, Color.WHITE, sin(k.clock * 3.0 + ad.at.x) * 0.05)
	if not k.logo.is_empty():
		var tint := Color.from_hsv(fposmod(int(k.logo.tone) * 0.17, 1.0), 0.35, 1.0)
		k.stamp("ust_sey", 4, k.logo.at + shake, 1.0 + 0.3 * float(k.logo.hit), tint)
	if not k.cursor.is_empty():
		var spot: Vector2 = k.cursor.at + shake
		k.draw_circle(spot, 20.0 + 3.0 * sin(k.clock * 8.0), Color(1, 0.85, 0.35, 0.35))
		k.stamp("ust_sey", 3, spot, 0.8, Color.WHITE, sin(k.clock * 12.0) * 0.15)


func _finale(shake: Vector2) -> void:
	var t: float = k.finale.t
	match int(k.finale.kind):
		0:
			for i in 3:
				for n in range(6, -1, -1):
					var spot: Vector2 = k.saver_at(i, maxf(0.0, t - n * 0.04)) + shake
					k.stamp("ust_sey", 4, spot, 1.7 - n * 0.12, Color(Color.from_hsv(fposmod(i * 0.33 + t * 0.4, 1.0), 0.4, 1.0), 1.0 if n == 0 else 0.4 - n * 0.05))
		1:
			var blue := Color("2f5fe8", 0.82)
			var down := t > 1.5
			var share := clampf((t - 1.5) / 1.1 if down else t / 1.3, 0.0, 1.0)
			var gone := 1.0 - clampf((t - 3.0) / 0.6, 0.0, 1.0)
			blue.a *= gone
			var space := Rect2(0, 22, 640, 338 * share) if down else Rect2(0, 22, 640 * share, 338)
			if t < 1.3 or down:
				k.draw_rect(space, blue)
				if down:
					k.draw_rect(Rect2(0, space.end.y - 5, 640, 5), Color(1, 1, 1, gone))
				else:
					k.draw_rect(Rect2(space.end.x - 5, 22, 5, 338), Color(1, 1, 1, gone))
			k.text(Vector2(320, 150), ": )", 64, Color(1, 1, 1, gone))
			k.text(Vector2(320, 190), "BİR SORUN OLUŞTU. ÇOK EĞLENCELİYDİ.", 14, Color(1, 1, 1, gone))
		_:
			var trail: Array = k.finale.trail
			for i in range(maxi(0, trail.size() - 46), trail.size()):
				var space := Rect2(trail[i] + shake - Vector2(46, 32), Vector2(92, 64))
				k.draw_rect(space.grow(1.5), RetroUI.INK_BLACK)
				k.draw_texture_rect_region(W3Art.texture("ust_dunya"), space, W3Art.cell("ust_dunya", i % 8))
				k.draw_rect(Rect2(space.position, Vector2(92, 8)), Masa.TINT[i % 4])


# ---------------------------------------------------------------- öğretme ve gösterge

## İlk canlı sevinene kadar bir imleç ÇÖL'ü YAĞMUR'un üstüne taşıyıp gösterir.
func _teach() -> void:
	if k.guided() or k.masa.runs > 7 or not k.finale.is_empty() or k.windows.size() < 2:
		return
	if k.masa.runs > 0:
		k.text(Vector2(320, 342), "ŞERİT: KENARDAN AZICIK BİNDİR.   GENİŞ: İYİCE ÜSTÜNE GETİR.", 11)
		return
	if not k.held.is_empty():
		k.text(Vector2(320, 342), "YAĞMURUN KENARINA GETİR", 12)
		return
	var from: Vector2 = k.windows[1].at
	var goal: Vector2 = k.windows[0].at + Vector2(12, k.windows[0].size.y - 24.0)
	var share := clampf(fposmod(k.clock, 2.6) / 1.6, 0.0, 1.0)
	share = share * share * (3.0 - 2.0 * share)
	var spot := from.lerp(goal, share)
	var ghost := Rect2(spot - k.windows[1].size * 0.5, k.windows[1].size)
	k.draw_rect(ghost, Color(Masa.TINT[1], 0.25))
	k.draw_rect(ghost, Color(1, 1, 1, 0.8), false, 2.0)
	k.stamp("ust_sey", 3, spot + Vector2(8, 10), 0.7)
	k.text(Vector2(320, 342), "ÇÖLÜ TUT, YAĞMURUN ÜSTÜNE SÜRÜKLE", 12)


func _panel() -> void:
	var room := Rect2(8, 26, 118, 9)
	k.gauge(room, float(k.done) / k.DESK, Color("5fd86a"))
	k.text(room.position + Vector2(59, 8), "MASAÜSTÜ %d   %d/%d" % [k.desks + 1, k.done, k.DESK], 8, RetroUI.TEXT_LIGHT, true, 2)
	# Kopya hazır mı?
	var spot := Vector2(140, 31)
	k.stamp("ust_simge", 16, spot, 0.36, Color.WHITE if k.copy_wait <= 0.0 else Color(0.5, 0.5, 0.6))
	if k.copy_wait > 0.0:
		k.draw_arc(spot, 8.0, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - clampf(k.copy_wait / 7.0, 0.0, 1.0)), 16, Color("fff6e4"), 2.0)
	if int(k.shot.hits) > 2 and _halo > 0.0:
		k.text(Vector2(320, 56), "%d SEVİNDİ" % int(k.shot.hits), 14 + int(4.0 * _hop), Color(RetroUI.ACCENT_AMBER, minf(1.0, _halo * 2.0)))
	if k.bright > 0.0:
		k.text(Vector2(160, 34), "1.5X", 9, Color("a8e0ff"), false)
	if k.stock >= 1.0 and k.baki("istif"):
		k.text(Vector2(190, 34), "BEKLEYEN %d" % int(k.stock), 9, RetroUI.ACCENT_AMBER, false)
