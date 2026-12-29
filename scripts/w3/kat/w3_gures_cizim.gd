extends RefCounted
## ALTI PARMAK SERBEST'in görünüşü: eğilen ring, ipler, lastik kollu güreşçiler, el ele zincir. Yönetilen elde her zaman kırmızı eldiven durur.
## Oyun kuralı içermez; katın adı k, ringdeki yerler ekran yerleridir (kamera yok).

const Ekip := preload("res://scripts/w3/kat/w3_gures_ekip.gd")
const SKIN: Array[Color] = [Color("ffcfa0"), Color("ff9cc4"), Color("d8986a"), Color("a8d86a")]
const CHAMP_SKIN: Array[Color] = [Color("ffb890"), Color("ffd8c0"), Color("a86a4a"), Color("8f9cc8"), Color("ffcfa0")]
const ROPES: Array[Color] = [Color("e8434f"), Color("fff6e4"), Color("5fa8ff")]
const MAT: Array[Color] = [Color("f0e4e8"), Color("c8dce0"), Color("ffe8b0"), Color("b8a8e8")]
const APRON: Array[Color] = [Color("3f5ad0"), Color("2f6a6a"), Color("e8605a"), Color("5a3a9a")]
const BODY := 0.86

var k: Node2D
var joy := 0.0
var _shake := Vector2.ZERO
var _twang := [0.0, 0.0]


func tick(delta: float) -> void:
	joy = maxf(0.0, joy - delta)
	for i in 2:
		_twang[i] = maxf(0.0, float(_twang[i]) - delta * 2.2)


func twang(x: float) -> void:
	_twang[0 if x < 320.0 else 1] = 1.0


func draw() -> void:
	_shake = k.shift()
	_salon()
	_ring()
	if k.corner_side >= 0:
		var cp := Vector2(k.LEFT if k.corner_side == 0 else k.RIGHT, k.FLOOR - 74.0) + _shake
		k.draw_circle(cp, 24.0 + 4.0 * sin(k.clock * 10.0), Color(RetroUI.ACCENT_AMBER, 0.25))
		k.draw_arc(cp, 26.0 + 4.0 * sin(k.clock * 10.0), 0, TAU, 26, RetroUI.ACCENT_GREEN if k.corner_ready else RetroUI.ACCENT_AMBER, 3.0)
		k.text(cp + Vector2(0, -32), "BIRAK!" if k.corner_ready else "UCU DEĞDİR", 9, RetroUI.ACCENT_GREEN if k.corner_ready else RetroUI.ACCENT_AMBER)
	if int(k.finale.get("kind", -1)) == 1:
		_giant_ring()
	for i: int in k.ekip.saved.size():
		var beat: float = maxf(0.0, 1.0 - k._auto[i])
		if i < 2:
			k.stamp("gr_guresci", 25 + int(k.ekip.saved[i]), k.HOMES[i] + _shake - Vector2(0, 5.0 * absf(sin(k.clock * 4.0 + i)) * (1.0 + beat)), 0.8 + 0.12 * beat, Color.WHITE, 0.0, i == 1)
	_champ()
	for man: Dictionary in k.men:
		_man(man)
	_dev()
	for flock: Dictionary in k.flocks:
		_chain(flock, 0.45 if flock.ghost else 1.0, false)
	_things()
	_next()
	_chain(k.rope, 1.0, true)
	_acts()
	_pin()
	_sol()
	_front()
	_finale()
	_glove()
	_panel()
	_teach()


# ---------------------------------------------------------------- salon ve ring

func _salon() -> void:
	k.draw_texture_rect_region(W3Art.texture("gr_salon"), Rect2(Vector2(0, 22) + _shake * 0.4, Vector2(640, 338)), W3Art.cell("gr_salon", k.theme()))
	# Işık huzmeleri.
	for i in 3:
		var x := 110.0 + i * 210.0 + 26.0 * sin(k.clock * 0.7 + i * 2.0)
		k.draw_colored_polygon(PackedVector2Array([Vector2(110.0 + i * 210.0 - 8, 22), Vector2(110.0 + i * 210.0 + 8, 22), Vector2(x + 58, 300), Vector2(x - 58, 300)]), Color(1, 1, 0.85, 0.07))
	if joy > 0.0:
		for i in 11:
			k.stamp("gr_sey", 13, Vector2(28.0 + i * 58.0, 236.0 - 16.0 * absf(sin(k.clock * 11.0 + i * 0.8)) * minf(1.0, joy)), 0.74)
		for i in 6:
			k.stamp("gr_sey", 15, Vector2(fposmod(i * 143.0, 640.0), fposmod(k.clock * 90.0 + i * 61.0, 260.0) + 50.0), 1.0, Color(1, 1, 1, minf(1.0, joy)), k.clock)


func _edge(x: float, down := 0.0) -> Vector2:
	return Vector2(x, k.land(x) + down) + _shake


func _ring() -> void:
	var theme: int = k.theme()
	# Tahtırevalli iken altından destek görünür.
	if absf(k.tilt) > 0.03:
		k.draw_colored_polygon(PackedVector2Array([Vector2(320, 306), Vector2(280, 362), Vector2(360, 362)]), RetroUI.INK_BLACK)
	k.draw_colored_polygon(PackedVector2Array([_edge(36, -12), _edge(604, -12), _edge(626, 12), _edge(14, 12)]), MAT[theme])
	k.draw_colored_polygon(PackedVector2Array([_edge(14, 12), _edge(626, 12), _edge(626, 40), _edge(14, 40)]), APRON[theme])
	for i in 24:
		var x := 28.0 + i * 25.4
		k.draw_line(_edge(x, 15), _edge(x, 40), APRON[theme].darkened(0.22), 3.0)
	k.draw_line(_edge(14, 12), _edge(626, 12), RetroUI.INK_BLACK, 3.0)
	k.draw_line(_edge(36, -12), _edge(604, -12), RetroUI.INK_BLACK, 2.0)
	# Minderin ortasındaki altı parmak.
	k.draw_set_transform(_edge(320, 0), atan(k.tilt), Vector2(1.5, 0.34))
	var page := W3Art.texture("gr_sey")
	k.draw_texture_rect_region(page, Rect2(-30, -32, 60, 60), W3Art.cell("gr_sey", 0), Color(1, 1, 1, 0.4))
	k.draw_set_transform(Vector2.ZERO)
	if k._is("yag"):
		for i in 9:
			var x := 80.0 + i * 60.0
			k.draw_set_transform(_edge(x, (i % 3) * 5.0 - 5.0), 0.0, Vector2(1.0, 0.25))
			k.draw_circle(Vector2.ZERO, 20.0, Color(1.0, 0.85, 0.3, 0.7))
			k.draw_set_transform(Vector2.ZERO)
	for i in 3:
		var up := -66.0 + i * 20.0
		var line := PackedVector2Array()
		for n in 25:
			var x := 44.0 + n * 23.0
			var near := 1.0 - n / 24.0
			var wave: float = 7.0 * sin(k.clock * 38.0 + n + i) * (float(_twang[0]) * near + float(_twang[1]) * (1.0 - near))
			line.append(_edge(x, up + wave))
		k.draw_polyline(line, RetroUI.INK_BLACK, 6.0)
		k.draw_polyline(line, ROPES[i], 3.0)
	_way_out()
	for x: float in [42.0, 598.0]:
		k.stamp("gr_sey", 12, _edge(x, -36), 1.72, Color.WHITE, atan(k.tilt))


## Ringin önü: üçüncü ortak burada bekler.
func _front() -> void:
	if k.ekip.saved.size() > 2:
		var beat: float = maxf(0.0, 1.0 - k._auto[2])
		k.stamp("gr_guresci", 25 + int(k.ekip.saved[2]), Vector2(130, 338.0 - 5.0 * absf(sin(k.clock * 4.0 + 2.0)) * (1.0 + beat)) + _shake, 0.8)


# ---------------------------------------------------------------- güreşçiler

func _skin(man: Dictionary) -> Color:
	if man.gold:
		return RetroUI.ACCENT_AMBER
	match str(man.kind):
		"hakem": return Color("e8a878")
		"sampiyon": return CHAMP_SKIN[int(man.get("face", 0))]
		"sandalye": return Color("c8d0e8")
		"seyirci": return SKIN[0] if int(man.t) == 0 else SKIN[2]
	return SKIN[man.t]


## Lastik kol: omuzdan ele kıvrılır.
func _arm(from: Vector2, to: Vector2, bend: Vector2, tint: Color, wide := 4.0) -> void:
	var line := PackedVector2Array()
	for i in 7:
		var s := i / 6.0
		line.append(from.lerp(to, s) + bend * 4.0 * s * (1.0 - s))
	k.draw_polyline(line, Color(RetroUI.INK_BLACK, tint.a), wide + 3.0)
	k.draw_polyline(line, tint, wide)


func _body(man: Dictionary, at: Vector2, turn: float, pose: int, see := 1.0, flip := false) -> void:
	var size: float = float(man.size) * BODY * float(man.get("show", 1.0))
	if k.rule("buyume") and float(man.held) > 0.0:
		size *= 1.0 + 0.25 * clampf(float(man.held) / 5.0, 0.0, 1.0)
	var tint := Color(1, 1, 1, see)
	match str(man.kind):
		"sandalye":
			k.stamp("gr_sey", 4, at, size, tint, turn, flip)
			return
		"hakem":
			k.stamp("gr_guresci", 17 if pose == 2 else 16, at, size, tint, turn, flip)
			return
		"seyirci":
			k.stamp("gr_guresci", 23 + int(man.t) % 2, at, size, tint, turn, flip)
			return
		"sampiyon":
			k.stamp("gr_guresci", 18 + int(man.get("face", 0)), at, size, tint, turn, flip)
			return
	var frame := int(man.t) * 4 + (3 if k.ekip.evolved[man.t] else pose)
	k.stamp("gr_guresci", 31 if man.gold else frame, at, size, tint, turn, flip)


func _man(man: Dictionary) -> void:
	var at: Vector2 = man.at + _shake
	var size: float = man.size
	var ground := _edge(clampf(man.at.x, 14, 626), 2.0)
	k.draw_set_transform(Vector2(at.x, ground.y), 0.0, Vector2(1.0, 0.3))
	k.draw_circle(Vector2.ZERO, 15.0 * size, Color(RetroUI.INK_BLACK, 0.3))
	k.draw_set_transform(Vector2.ZERO)
	var tint := _skin(man)
	if int(man.state) == 2 and man.kind != "sandalye":
		if man.kind == "sampiyon":
			at.y -= 24.0
			_arm(at + Vector2(-16, 4), at + Vector2(-34, 26), Vector2(-6, 0), tint, 7.0)
			_arm(at + Vector2(16, 4), at + Vector2(34, 26), Vector2(6, 0), tint, 7.0)
			_body(man, at, 0.14 * sin(k.clock * 5.0), 2)
			k.text(at - Vector2(0, 52), "TUT, FIRLAT! %d" % ceili(float(man.wait)), 11, RetroUI.ACCENT_AMBER)
		else:
			_arm(at + Vector2(2, 0), at + Vector2(-16, 7), Vector2(0, 6), tint)
			_body(man, at - Vector2(0, 2), -PI * 0.5, 2)
		for i in 3:
			var a: float = k.clock * 5.0 + i * TAU / 3.0
			k.stamp("gr_sey", 9, at + Vector2(cos(a) * 15.0 * size, -18.0 * size + sin(a) * 5.0), 0.17)
		return
	if man.kind == "sandalye":
		_body(man, at, man.turn, 0)
		return
	var moving: bool = absf(man.vel.x) > 8.0
	if int(man.state) == 1:
		var turn: float = man.turn
		for side: float in [-1.0, 1.0]:
			var root := at + Vector2(side * 9.0 * size, -4.0 * size).rotated(turn)
			_arm(root, root + Vector2(side * 14.0, -15.0 + 6.0 * sin(k.clock * 22.0 + side + man.uid)).rotated(turn) * size, Vector2(0, -4), tint)
		_body(man, at, turn, 2, 1.0, man.vel.x < 0.0)
		return
	var beat: float = k.clock * (10.0 if moving else 3.0) + man.uid
	at.y -= 2.0 * absf(sin(beat))
	for side: float in [-1.0, 1.0]:
		var root := at + Vector2(side * 9.0 * size, -3.0 * size)
		var hand := root + Vector2(side * (9.0 + 2.0 * sin(beat)), 10.0 + 5.0 * sin(beat + side)) * size
		_arm(root, hand, Vector2(side * 3.0, 0), tint)
		k.stamp("gr_sey", 2, hand, 0.17, tint.lightened(0.2), side * -1.9)
	_body(man, at, 0.05 * sin(beat), int(beat * 0.6) % 2 if moving else 0, 1.0, man.vel.x < 0.0)


## Zincir: herkes el ele. Bağın rengi karışımın rengidir, uçta kırmızı eldiven vardır.
func _chain(line: Dictionary, see: float, mine: bool) -> void:
	var list: Array = line.men
	if list.is_empty():
		return
	var pts: Array = line.pts
	for i in list.size():
		var man: Dictionary = list[i]
		if man.has("out"):
			continue
		var a: Vector2 = pts[i] + _shake
		var b: Vector2 = pts[i + 1] + _shake
		var mid := a.lerp(b, 0.5)
		var way := (b - a).normalized() if a.distance_to(b) > 1.0 else Vector2.DOWN
		var side := way.orthogonal()
		var tint := Color(_skin(man), see)
		var size: float = man.size
		var wide := 6.0 if man.kind == "sampiyon" else 4.0
		_arm(mid - way * 5.0 + side * 8.0 * size, a, side * 7.0 * size, tint, wide)
		_arm(mid - way * 3.0 - side * 8.0 * size, b, -side * 12.0 * size, tint, wide)
		for n in man.yan.size():
			var other: Dictionary = man.yan[n]
			var out := side * (1.0 if n % 2 == 0 else -1.0)
			var spot: Vector2 = mid + out * (34.0 + 3.0 * sin(k.clock * 12.0 + n)) + way * (n / 2) * 14.0
			_arm(mid, spot, way * 5.0, Color(SKIN[3], see), 3.0)
			_body(other, spot, way.angle() - PI * 0.5 + 0.4 * sin(k.clock * 9.0 + n), 2, see)
		_body(man, mid, way.angle() - PI * 0.5, 2, see)
	for i in range(1, list.size()):
		if list[i].has("out") or list[i - 1].has("out"):
			continue
		var spot: Vector2 = pts[i] + _shake
		if int(list[i].t) >= 0 and int(list[i - 1].t) >= 0:
			var kind := Ekip.pair(list[i - 1].t, list[i].t)
			var glow := Ekip.TINT[Ekip.PAIRS[kind][0] if kind < 6 else kind - 6]
			var glow2 := Ekip.TINT[Ekip.PAIRS[kind][1] if kind < 6 else kind - 6]
			k.draw_circle(spot, 9.0 + 1.5 * sin(k.clock * 9.0 + i), Color(RetroUI.INK_BLACK, see))
			k.draw_circle(spot, 7.0 + 1.5 * sin(k.clock * 9.0 + i), Color(glow, see))
			k.draw_circle(spot, 3.5, Color(glow2, see))
	if not mine:
		return
	k.stamp("gr_sey", 3, pts[0] + _shake, 0.34)
	var last: int = pts.size() - 1
	var tip: Vector2 = pts[last] + _shake
	if line.loop:
		k.draw_arc(tip, 17.0, 0, TAU, 26, RetroUI.ACCENT_GREEN, 3.0)
		return
	var full: bool = k.load_of(list) >= k.room_for()
	var reach: Vector2 = tip - (pts[last - 1] + _shake)
	if list.size() >= 4:
		var pulse := 0.55 + 0.35 * sin(k.clock * 10.0)
		k.draw_arc(k.pad.aim + _shake, 22.0 + 3.0 * sin(k.clock * 10.0), 0, TAU, 28, Color(RetroUI.ACCENT_GREEN, pulse), 2.5)
		k.text(k.pad.aim + _shake + Vector2(0, 31), "ÇEMBER", 8, Color(RetroUI.ACCENT_GREEN, pulse))
	k.stamp("gr_sey", 1 if full else 0, tip, 0.56 + 0.05 * sin(k.clock * 12.0), Color.WHITE, reach.angle() + PI * 0.5)
	k.text(tip + Vector2(0, 28 if tip.y < 270.0 else -24), "%d/%d" % [k.load_of(list), k.room_for()], 11, RetroUI.ACCENT_AMBER if full else RetroUI.TEXT_LIGHT)
	var links: Array = k.pairs_of(list)
	if not links.is_empty():
		var kind: int = links.back().kind
		var label_at: Vector2 = k.pad.aim + Vector2(0, -26)
		k.text(label_at, Ekip.name_of(Ekip.entry_of(kind)), 11, Ekip.TINT[Ekip.PAIRS[kind][0] if kind < 6 else kind - 6])
		if kind < 6 and not kind in k.ekip.saved:
			for g in Ekip.GLUE:
				var dot := label_at + Vector2((g - (Ekip.GLUE - 1) * 0.5) * 8.0, 7.0)
				k.draw_circle(dot, 2.3, RetroUI.INK_BLACK)
				k.draw_circle(dot, 1.5, RetroUI.ACCENT_AMBER if g < int(k.ekip.glue[kind]) else Color("5c5574"))


## Şimdi bırakılırsa zincir hangi yandan çıkıyorsa o yanın ipleri yeşil yanar.
func _way_out() -> void:
	var side: int = k.clear_side()
	if side == 0 or not k.finale.is_empty():
		return
	var post := 320.0 + side * 278.0
	for i in 3:
		k.draw_line(_edge(post, -66.0 + i * 20.0), _edge(post - side * 130.0, -66.0 + i * 20.0), Color(RetroUI.ACCENT_GREEN, 0.9), 4.0)
	for i in 3:
		var tip := _edge(post + side * (4.0 + i * 11.0), -84.0)
		k.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-side * 11.0, -9), tip + Vector2(-side * 11.0, 9)]), RetroUI.ACCENT_GREEN)
	if k.rope.men.size() > 1:
		k.text(_edge(post - side * 20.0, -100), "BIRAK!", 13, RetroUI.ACCENT_GREEN)


## Sıradaki güreşçi takılırsa hangi karışım olur: takmadan önce üstünde yazar.
func _next() -> void:
	var next: Dictionary = k.next_mix()
	if next.is_empty():
		return
	var kind: int = next.kind
	var at: Vector2 = next.man.at + _shake
	var a: Color = Ekip.TINT[Ekip.PAIRS[kind][0] if kind < 6 else kind - 6]
	var b: Color = Ekip.TINT[Ekip.PAIRS[kind][1] if kind < 6 else kind - 6]
	var r := 24.0 * float(next.man.size) + 2.0 * sin(k.clock * 9.0)
	k.draw_arc(at, r, PI * 0.5, PI * 1.5, 18, a, 3.0)
	k.draw_arc(at, r, -PI * 0.5, PI * 0.5, 18, b, 3.0)
	k.draw_dashed_line(k.tail() + _shake, at, Color(RetroUI.TEXT_LIGHT, 0.6), 2.0, 5.0)
	var known: bool = k.game.progress.dex.has("gures:" + Ekip.entry_of(kind))
	k.text(at + Vector2(0, 38 if at.y < 270.0 else 34), Ekip.name_of(Ekip.entry_of(kind)) if known else "YENİ KARIŞIM!", 9, a if known else RetroUI.ACCENT_GREEN)


# ---------------------------------------------------------------- ADAMDAN DEV

func _dev() -> void:
	var d: RefCounted = k.dev
	if not d.on:
		return
	var at: Vector2 = d.at + _shake
	var low := _edge(d.at.x, 2.0)
	k.draw_set_transform(low, 0.0, Vector2(1.0, 0.24))
	k.draw_circle(Vector2.ZERO, 62.0, Color(RetroUI.INK_BLACK, 0.35))
	k.draw_set_transform(Vector2.ZERO)
	var up: bool = d.t >= d.BUILD
	for part: int in [3, 4, 0, 1, 2]:
		if part == 1:
			_dev_core(d, at, up)
		var limb: Dictionary = d.limbs[part]
		if limb.on:
			_dev_limb(d, limb, up)
	if up and not d.has(0):
		k.text(at + Vector2(9.0 * sin(k.clock * 5.0), -62), "?", 24, RetroUI.ACCENT_AMBER)
	if up:
		var words: String = "ÇEK, KOPAR!" if d.grip >= 0 else "DEVİN ELİNDEN, AYAĞINDAN, KAFASINDAN TUT, ÇEK"
		if d.grip < 0 and d.remain() < 4:
			words = "%d PARÇA KALDI" % d.remain()
		k.text(Vector2(320, 352), words, 11, RetroUI.ACCENT_AMBER)


## Gövde: üst üste binmiş güreşçiler, bellerinde tek kemer.
func _dev_core(d: RefCounted, at: Vector2, up: bool) -> void:
	if up:
		k.draw_circle(at, 45.0, RetroUI.INK_BLACK)
		k.draw_circle(at, 42.0, SKIN[0].darkened(0.18))
	for i in d.core.size():
		var man: Dictionary = d.core[i]
		var a: float = float(d.turn) + i * TAU / 4.0 + PI * 0.25
		var spot := at if i == 4 else at + Vector2.from_angle(a) * 24.0
		_dev_man(d, man, spot, float(d.turn) + (0.0 if i == 4 else 0.35 * sin(k.clock * 7.0 + i * 2.0)), up, 1.25 if i < 4 else 1.4)
	if up:
		k.stamp("gr_sey", 5, at + Vector2(0, 26).rotated(d.turn), 1.0, Color.WHITE, d.turn)


func _dev_man(d: RefCounted, man: Dictionary, goal: Vector2, turn: float, up: bool, big: float) -> void:
	var share := 1.0 if up else clampf((float(d.t) - float(man.late)) / 0.55, 0.0, 1.0)
	var spot := goal if share >= 1.0 else ((man.from as Vector2).lerp(goal, share) - Vector2(0, 70.0 * sin(share * PI)))
	man.show = lerpf(1.0, big, share)
	_body(man, spot, turn + (1.0 - share) * 7.0, 2 if share < 1.0 else int(k.clock * 3.0 + spot.x) % 2)
	man.erase("show")


func _dev_limb(d: RefCounted, limb: Dictionary, up: bool) -> void:
	var part: int = limb.part
	var pts: Array = limb.pts
	var held: bool = d.grip == part
	var jump := Vector2(4.0 * sin(k.clock * 50.0 + part), 0) * clampf(float(d.loose) + (float(d.strain) if held else 0.0), 0.0, 1.4)
	if up:
		# Lastik gibi gerilen kol, gerildikçe incelir ve kızarır.
		var line := PackedVector2Array()
		for p: Vector2 in pts:
			line.append(p + _shake)
		var far := (line[-1] - line[0]).length()
		var wide := clampf(15.0 - 6.0 * maxf(0.0, far / d.long(limb) - 1.0) * 2.0, 6.0, 15.0)
		var tint: Color = SKIN[limb.men[0].t].lerp(RetroUI.ACCENT_RED, clampf(float(d.strain) * 0.7, 0.0, 0.7) if held else 0.0)
		k.draw_polyline(line, RetroUI.INK_BLACK, wide + 6.0)
		k.draw_polyline(line, tint, wide)
	for i in limb.men.size():
		var man: Dictionary = limb.men[i]
		var a: Vector2 = pts[i] + _shake
		var b: Vector2 = pts[i + 1] + _shake
		var way := (b - a).angle()
		_dev_man(d, man, a.lerp(b, 0.55) + jump, way + (PI * 0.5 if part == 0 else -PI * 0.5), up, 2.1 if part == 0 else 1.2)
	if not up:
		return
	var end: Vector2 = pts[-1] + _shake + jump
	if part in [1, 2]:
		k.stamp("gr_sey", 2, end, 0.62, SKIN[limb.men[-1].t].lightened(0.15), (pts[-1] - pts[-2]).angle() + PI * 0.5, part == 1)
	elif part >= 3:
		k.stamp("gr_sey", 3, end - Vector2(0, 5), 0.5, SKIN[limb.men[-1].t].lightened(0.1), PI, part == 3)
	if held:
		k.draw_arc(end, 24.0, -PI * 0.5, -PI * 0.5 + TAU * clampf(d.strain, 0.02, 1.0), 28, RetroUI.ACCENT_RED, 5.0)
	elif k.rope.men.is_empty() or k.load_of(k.rope.men) < k.room_for():
		var near: bool = d.nearest(k.tail(), 62.0) == part
		k.draw_arc(end, 21.0 + 2.0 * sin(k.clock * 8.0 + part), 0, TAU, 26, RetroUI.ACCENT_GREEN if near else Color(RetroUI.ACCENT_AMBER, 0.75), 3.0 if near else 2.0)


func _champ() -> void:
	if k.champ.is_empty():
		return
	var c: Dictionary = k.champ
	var at: Vector2 = c.at + _shake + Vector2(5.0 * sin(k.clock * 60.0) * float(c.beat), 0)
	var tint := CHAMP_SKIN[c.n]
	k.draw_set_transform(_edge(c.at.x, 2.0), 0.0, Vector2(1.0, 0.3))
	k.draw_circle(Vector2.ZERO, 34.0, Color(RetroUI.INK_BLACK, 0.35))
	k.draw_set_transform(Vector2.ZERO)
	for side: float in [-1.0, 1.0]:
		var root := at + Vector2(side * 24.0, 0)
		var hand := root + Vector2(side * 18.0, -20.0 + 9.0 * sin(k.clock * 5.0 + side))
		_arm(root, hand, Vector2(side * 9.0, 8), tint, 9.0)
		k.stamp("gr_sey", 3, hand, 0.46, tint.lightened(0.25))
	k.stamp("gr_guresci", 18 + int(c.n), at, 1.72 + 0.12 * float(c.beat), Color(1, 1.0 - 0.4 * float(c.beat), 1.0 - 0.4 * float(c.beat)), 0.05 * sin(k.clock * 4.0))
	k.text(at - Vector2(0, 58), k.CHAMPS[c.n], 11, RetroUI.ACCENT_RED.lightened(0.35))
	k.gauge(Rect2(at + Vector2(-34, -54), Vector2(68, 6)), clampf(float(c.hp) / float(c.most), 0.0, 1.0), RetroUI.ACCENT_RED)


func _things() -> void:
	if not k.belt.is_empty():
		var at: Vector2 = k.belt.at + _shake
		for i in 8:
			var a: float = k.clock * 2.0 + i * TAU / 8.0
			k.draw_line(at + Vector2.from_angle(a) * 24.0, at + Vector2.from_angle(a) * 38.0, Color(RetroUI.ACCENT_AMBER, 0.8), 3.0)
		k.stamp("gr_sey", 5, at, 1.1, Color.WHITE, k.belt.turn)
	if not k.can.is_empty():
		k.stamp("gr_sey", 7, k.can.at + _shake, 1.55, Color.WHITE if float(k.can.hurt) <= 0.0 else Color(1, 0.6, 0.6), k.can.turn)


func _pin() -> void:
	if k.pin.is_empty():
		return
	var at: Vector2 = k.pin.at + _shake
	var beat := absf(sin(float(k.pin.t) / 0.36 * PI))
	k.stamp("gr_guresci", 17, at + Vector2(34, -10.0 - 8.0 * beat), 0.8, Color.WHITE, -0.5 + 0.3 * beat, true)
	_arm(at + Vector2(28, -10), at + Vector2(16, 6.0 - 26.0 * beat), Vector2(-3, 0), Color("e8a878"))
	k.stamp("gr_sey", 2, at + Vector2(16, 6.0 - 26.0 * beat), 0.4)


func _sol() -> void:
	if not k.has_up("sol") or not k.finale.is_empty():
		return
	var at: Vector2 = k.sol.at + _shake
	_arm(Vector2(at.x + 20, 18), at, Vector2(-14, 0), Color("4a9be0"), 6.0)
	if not k.sol.man.is_empty():
		_body(k.sol.man, at + Vector2(0, 26), 0.3 * sin(k.clock * 12.0), 2)
	k.stamp("gr_sey", 3 if not k.sol.man.is_empty() else 2, at, 0.6, Color(0.42, 0.72, 1.0), PI)


# ---------------------------------------------------------------- karışımlar

func _acts() -> void:
	for act: Dictionary in k.acts:
		var t: float = act.t
		if t < 0.0:
			continue
		var share := clampf(t / float(act.life), 0.0, 1.0)
		var at: Vector2 = act.at + _shake
		match int(act.kind):
			0:
				var squash := clampf(absf(act.vel.y) / 400.0, 0.0, 1.0)
				k.draw_set_transform(at, 0.0, Vector2(1.35 - 0.35 * squash, 0.7 + 0.3 * squash) * 1.0)
				var page := W3Art.texture("gr_guresci")
				k.draw_texture_rect_region(page, Rect2(-34, -34, 68, 68), W3Art.cell("gr_guresci", 25))
				k.draw_set_transform(Vector2.ZERO)
			1:
				var top := Vector2(act.at.x, -60)
				var land_at := _edge(act.at.x, -16)
				k.draw_set_transform(_edge(act.at.x, 0), 0.0, Vector2(1.0, 0.3))
				k.draw_circle(Vector2.ZERO, 60.0 * minf(1.0, t / 0.95), Color(RetroUI.ACCENT_RED, 0.35 if t < 0.95 else 0.0))
				k.draw_set_transform(Vector2.ZERO)
				var spot: Vector2 = (act.from + _shake).lerp(top, minf(1.0, t / 0.5)) if t < 0.5 else top.lerp(land_at, clampf((t - 0.6) / 0.35, 0.0, 1.0))
				if t > 0.6 and t < 0.95:
					for i in 4:
						k.draw_line(spot + Vector2(-12 + i * 8, -20), spot + Vector2(-12 + i * 8, -76 - i % 2 * 20), Color(1.0, 0.7, 0.2, 0.8), 5.0)
				k.stamp("gr_guresci", 26, spot, 1.15, Color(1, 1, 1, 1.0 - maxf(0.0, (t - 1.0) / 0.3)), PI if t > 0.55 and t < 0.95 else t * 8.0 * float(t < 0.55))
			2:
				for i in 3:
					k.draw_arc(at, 185.0 * (1.0 - fposmod(t * 1.6 + i / 3.0, 1.0)), 0, TAU, 36, Color(Ekip.TINT[3], 0.4), 3.0)
				for i in 8:
					var a := t * 3.0 + i * TAU / 8.0
					_arm(at, at + Vector2.from_angle(a) * (70.0 if t < 0.85 else 110.0), Vector2.from_angle(a + 1.5) * 9.0, SKIN[3], 5.0)
				k.stamp("gr_guresci", 27, at, 1.3 + 0.3 * float(t > 0.85))
			3:
				for i in 5:
					k.draw_line(at - Vector2(signf(act.vel.x) * (24 + i * 16), -10 + i * 5), at - Vector2(signf(act.vel.x) * (46 + i * 18), -10 + i * 5), Color(Ekip.TINT[2], 0.8 - 0.14 * i), 4.0)
				k.stamp("gr_guresci", 28, at, 1.0, Color.WHITE, signf(act.vel.x) * PI * 0.5, act.vel.x < 0.0)
			4:
				for i in 6:
					var a := t * 15.0 + i * TAU / 6.0
					var end := at + Vector2(cos(a) * 66.0, sin(a) * 40.0)
					_arm(at, end, Vector2.from_angle(a + 1.6) * 8.0, SKIN[1] if i % 2 == 0 else SKIN[3], 5.0)
					k.stamp("gr_sey", 2, end, 0.4, Color.WHITE, a + PI * 0.5)
				k.stamp("gr_guresci", 29, at, 1.05, Color.WHITE, 0.2 * sin(t * 20.0))
			5:
				var fall := clampf(t / 0.4, 0.0, 1.0)
				var low := _edge(act.at.x, -16)
				k.stamp("gr_sey", 4, Vector2(low.x, lerpf(10.0, low.y, fall * fall)), 0.9, Color(1, 1, 1, 1.0 - maxf(0.0, (t - 0.42) / 0.13)), t * 9.0)
			6:
				for i in 7:
					var a := -PI + i * PI / 6.0
					k.draw_line(at + Vector2(cos(a) * 30.0, sin(a) * 8.0), at + Vector2(cos(a) * (60.0 + 260.0 * share), sin(a) * 30.0 * share), Color(RetroUI.INK_BLACK, 1.0 - share), 5.0)
				k.text(at - Vector2(0, 70), "GÜM!", int(26 + 18 * share), Color(Ekip.TINT[0], 1.0 - share))
			7:
				# İpler ortaya gerilir, sonra bırakır.
				var pull := sin(minf(1.0, t / 0.7) * PI * 0.5) if t < 0.7 else maxf(0.0, 1.0 - (t - 0.7) * 9.0)
				for side: float in [-1.0, 1.0]:
					for i in 3:
						var x := 320.0 + side * 278.0
						var root := _edge(x, -66.0 + i * 20.0)
						var line := PackedVector2Array([root + Vector2(0, -8), root + Vector2(-side * 120.0 * pull, 4), root + Vector2(0, 12)])
						k.draw_polyline(line, RetroUI.INK_BLACK, 7.0)
						k.draw_polyline(line, ROPES[i], 4.0)
			9:
				var gap := 150.0 * (1.0 - smoothstep(0.35, 0.75, t)) + 60.0 * maxf(0.0, t - 0.8)
				k.stamp("gr_sey", 11, at + Vector2(-gap - 26, 0), 3.1, Color(1, 1, 1, 1.0 - maxf(0.0, (t - 0.95) / 0.25)))
				k.stamp("gr_sey", 11, at + Vector2(gap + 26, 0), 3.1, Color(1, 1, 1, 1.0 - maxf(0.0, (t - 0.95) / 0.25)), 0.0, true)
				if t > 0.75:
					k.text(at - Vector2(0, 70), "ŞAK!", 34, Color(RetroUI.ACCENT_AMBER, 1.0 - share))
			50:
				_wheel(act)
			70:
				var jump := clampf(t / 0.55, 0.0, 1.0)
				var goal := _edge(act.at.x, -20)
				var spot: Vector2 = (act.from as Vector2).lerp(goal, jump) - Vector2(0, 150.0 * sin(jump * PI))
				k.stamp("gr_guresci", 25 + int(act.what), spot, 0.9, Color(1, 1, 1, 1.0 - maxf(0.0, (t - 0.7) / 0.2)), jump * TAU)
			80:
				# Seyirci elden ele taşır.
				var spot := at + Vector2(0, 5.0 * sin(t * 12.0))
				for i in 3:
					_arm(spot + Vector2(-12 + i * 12, 20), spot + Vector2(-12 + i * 12, 4), Vector2.ZERO, SKIN[i], 3.0)
				_body(act.man, spot, -PI * 0.5, 2, 1.0 - share * share)


func _wheel(act: Dictionary) -> void:
	var list: Array = act.men
	var at: Vector2 = act.at + _shake
	var r: float = act.r
	k.draw_arc(at, r, 0, TAU, 40, RetroUI.INK_BLACK, 9.0)
	k.draw_arc(at, r, 0, TAU, 40, SKIN[0], 5.0)
	for i in list.size():
		var a: float = float(act.turn) + i * TAU / list.size()
		_body(list[i], at + Vector2.from_angle(a) * r, a + PI * 0.5, 2)


## HALKA HALKA: ring boyu çember.
func _giant_ring() -> void:
	var x: float = k.ring_x(k.finale.t)
	var at := Vector2(x, k.land(320.0) - 98.0) + _shake
	var turn := x / 92.0
	k.draw_arc(at, 92.0, 0, TAU, 48, RetroUI.INK_BLACK, 13.0)
	k.draw_arc(at, 92.0, 0, TAU, 48, SKIN[0], 8.0)
	for i in 12:
		var a := turn + i * TAU / 12.0
		k.stamp("gr_guresci", (i % 4) * 4 + 2, at + Vector2.from_angle(a) * 92.0, 1.0, Color.WHITE, a + PI * 0.5)


func _finale() -> void:
	if k.finale.is_empty():
		return
	var t: float = k.finale.t
	match int(k.finale.kind):
		0:
			var way := sin(t * 7.8)
			for side: float in [-1.0, 1.0]:
				var hold := _edge(320.0 + side * 300.0, -10)
				_arm(Vector2(320.0 + side * 250.0, 0), hold, Vector2(side * 50.0, 0), RetroUI.ACCENT_RED, 26.0)
				k.stamp("gr_sey", 1, hold, 2.3, Color.WHITE, side * -0.5 + way * 0.2, side < 0.0)
			k.text(Vector2(320, 120), "SALLA!", int(24 + 6 * absf(way)), RetroUI.ACCENT_AMBER)
		2:
			var beat := fposmod(t, 0.8) / 0.8
			var x: float = k.finale.get("x", 320.0)
			var drop := 1.0 - minf(1.0, beat * 4.0) if beat < 0.6 else (beat - 0.6) * 2.5
			k.stamp("gr_sey", 5, _edge(x, -34.0 - 260.0 * drop), 4.6, Color.WHITE, 0.12 * sin(t * 30.0) * (1.0 - drop))
			if beat < 0.3:
				k.text(_edge(x, -110), "GÜM!", 30, Color(RetroUI.ACCENT_AMBER, 1.0 - beat * 3.0))


# ---------------------------------------------------------------- el, gösterge, ders

func _glove() -> void:
	if not k.finale.is_empty():
		return
	var aim: Vector2 = k.pad.aim
	if k.card >= 0:
		k.stamp("gr_guresci", 25 + k.card, aim, 0.8, Color.WHITE, 0.1 * sin(k.clock * 12.0))
		return
	if k.rope.men.is_empty():
		k.stamp("gr_sey", 1 if k.holding else 0, aim, 0.56, Color.WHITE, 0.08 * sin(k.clock * 5.0))
		if not k.holding:
			var best: Dictionary = {}
			for man: Dictionary in k.men:
				if man.at.distance_to(aim) < 84.0 and (best.is_empty() or man.at.distance_to(aim) < best.at.distance_to(aim)):
					best = man
			if not best.is_empty():
				k.draw_dashed_line(aim, best.at + _shake, Color(RetroUI.ACCENT_AMBER, 0.8), 2.0, 5.0)
				k.draw_arc(best.at + _shake, 25.0 * float(best.size), 0, TAU, 28, Color(RetroUI.ACCENT_AMBER, 0.8), 2.0)


func _panel() -> void:
	k.draw_rect(Rect2(0, 22, 640, 3), RetroUI.INK_BLACK)
	var board := Rect2(8, 28, 96, 46)
	k.box(board, RetroUI.HEADER_DARK, 2.0)
	k.stamp("gr_sey", 5, board.position + Vector2(22, 16), 0.56)
	k.text(board.position + Vector2(46, 23), "x%d" % k.ekip.wins, 15, RetroUI.ACCENT_AMBER, false, 2)
	var soon: String = "ŞAMPİYON RİNGDE" if not k.champ.is_empty() else ("ŞAMPİYONA %d" % maxi(0, k._to_champ))
	if k.dev.on:
		soon = "DEV RİNGDE"
	k.text(Vector2(56, 68), soon, 8, RetroUI.TEXT_LIGHT, true, 2)
	for i: int in k.ekip.opened():
		var at := Vector2(122.0 + 30.0 * i, 42.0)
		k.stamp("gr_simge", 14 + i if k.ekip.evolved[i] else i, at, 0.62)
		k.gauge(Rect2(at + Vector2(-11, 15), Vector2(22, 4)), k.ekip.share(i), Ekip.TINT[i])
		for n: int in k.ekip.rank(i):
			k.draw_circle(at + Vector2(-7 + n * 7, 25), 2.6, RetroUI.INK_BLACK)
			k.draw_circle(at + Vector2(-7 + n * 7, 25), 1.8, RetroUI.ACCENT_AMBER)
	for i: int in k.ekip.saved.size():
		var at: Vector2 = k.SEATS[i]
		var mate: bool = k.ekip.saved.has(5 - int(k.ekip.saved[i]))
		k.box(Rect2(at - Vector2(17, 17), Vector2(34, 34)), RetroUI.ACCENT_AMBER if mate and sin(k.clock * 7.0) > 0.0 else RetroUI.HEADER_DARK, 2.0)
		if k.card != int(k.ekip.saved[i]):
			k.stamp("gr_guresci", 25 + int(k.ekip.saved[i]), at, 0.66)
	if not k._event.is_empty():
		k.text(Vector2(320, 352), "%s  %d" % [k._event.name, ceili(k._event_left)], 11, Color(str(k._event.tint)))


## İlk ders: eldiven birini tutar, ucu ötekine değdirir, savurup bırakır.
func _teach() -> void:
	if k.guided() or k.ekip.runs > 6 or not k.finale.is_empty() or k.wild():
		return
	var words := ""
	var n: int = k.rope.men.size()
	if n == 0 and k.flocks.is_empty():
		words = "BİRİNİ TUT, BIRAKMA"
	elif n == 1:
		words = "KIRMIZI ELDİVENİ BAŞKASINA DEĞDİR"
		var tip: Vector2 = k.tail()
		var best: Dictionary = {}
		for man: Dictionary in k.men:
			if best.is_empty() or man.at.distance_to(tip) < best.at.distance_to(tip):
				best = man
		if not best.is_empty():
			var share := fposmod(k.clock, 0.9) / 0.9
			k.draw_dashed_line(tip, best.at, Color(RetroUI.TEXT_LIGHT, 0.85), 3.0, 8.0)
			k.draw_circle(tip.lerp(best.at, share), 5.0, RetroUI.ACCENT_AMBER)
	elif n >= 2 and n < 4:
		words = "DEVAM ET YA DA HIZLA SAVUR, BIRAK"
	elif n >= 4:
		words = "HIZLA SAVUR, KENARDA BIRAK"
	if words != "":
		k.text(Vector2(320, 130), words, 14)
