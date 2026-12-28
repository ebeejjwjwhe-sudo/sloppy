extends RefCounted
## Yayın masası. Eklemler ve harfler temas eğrisine oturur.
const R := preload("res://scripts/retro_ui_style.gd")
const A := preload("res://scripts/w3/kat/w3_hece_agiz.gd")
const INK := R.INK_BLACK
const W := R.BEVEL_LIGHT
const Y := R.ACCENT_AMBER
const G := R.ACCENT_GREEN
var hues := [Y, R.SHIELD_BLUE, R.ACCENT_RED.lerp(R.STICKER, 0.38), R.ACCENT_RED]
const START := ["K", "BUR", "D", "H"]
const VOWEL := ["O", "U", "İ", "A"]
const END := ["L", "N", "L", "P"]
const GUIDE := ["Değince bırak", "Bırak, köprü kur", "Yapıştır ve çek", "Bırak, ısır"]
var k: Node2D
var t := 0.0
var off := Vector2.ZERO
var pages: Dictionary = {}


func prepare() -> void:
	for key: String in ["spiker", "av", "studyo", "rozet", "uc", "cift"]:
		pages[key] = W3Art.texture("hece_" + key)


func _pic(key: String, n: int, at: Vector2, scale := 1.0, turn := 0.0, tint := Color.WHITE) -> void:
	var page: Texture2D = pages[key]
	if page == null:
		return
	var source := W3Art.cell("hece_" + key, n)
	k.draw_set_transform(at.round() + off, turn, Vector2.ONE * scale)
	k.draw_texture_rect_region(page, Rect2(-source.size * 0.5, source.size), source, tint)
	k.draw_set_transform(off)


func _rect(x: float, y: float, w: float, h: float, c: Color) -> void:
	k.draw_rect(Rect2(x, y, w, h), c)


func _say(at: Vector2, label: String, hue: Color, size := 10) -> void:
	k.text(at, label, size, hue)


func _ring(at: Vector2, radius: float, hue: Color) -> void:
	for j in 4:
		var angle := j * PI / 2.0 - 0.41
		k.draw_arc(at, radius, angle, angle + 0.82, 7, INK, 5.0)
		k.draw_arc(at, radius, angle, angle + 0.82, 7, hue, 2.0)


func _letters(n: int, count: int) -> String:
	return START[n] + str(VOWEL[n]).repeat(count) + END[n]


func _ticker() -> void:
	k.box(Rect2(12, 32, 107, 26), R.PEN_RED)
	k.draw_circle(Vector2(26, 45), 4, W if k.beat() else Y)
	_say(Vector2(72, 50), "CANLI", W, 13)
	k.box(Rect2(136, 31, 306, 29), R.HEADER_DARK)
	_rect(139, 45, 299, 1, R.CHIP)
	var bright: bool = k.beat()
	for i in range(-1, 4):
		var x: float = 239.0 + (i - k.phase() / k.PERIOD) * 83
		if x > 162 and x < 417:
			var n: int = k.act.b if k.holding else k.agiz.selected
			_say(Vector2(x, 50), A.WORDS[n], W if absf(x - 239) < 15 else hues[n], 11)
	var hue := G if bright else Y
	for j in range(-5, 6):
		var span := 5 - absi(j)
		_rect(239 - span, 32 + j, 1 + span * 2, 1, hue)
	_rect(226, 56, 26, 2, hue)
	if not k._event.is_empty():
		_say(Vector2(286, 77), "%s  %d" % [k._event.name, ceili(k.left)], Y, 10)
		if k.event("tekrar"):
			_say(Vector2(320, 90), k._event.text, W, 8)


func _band(end: Vector2, n: int, width: float, bend: float, tint := Color.WHITE) -> void:
	var color: Color = hues[n] * tint
	var length: float = k.ROOT.distance_to(end)
	if length < 5.0:
		return
	var pts := PackedVector2Array()
	var count := maxi(8, ceili(length / 8.0))
	for i in count + 1:
		var p: Vector2 = k.point(end, float(i) / count, bend)
		pts.append(p.round())
	var delta := Vector2(0, -width * 0.18)
	k.draw_polyline(pts, INK, width + 5.0)
	k.draw_polyline(pts, color.darkened(0.44), width)
	for i in pts.size():
		pts[i] += delta
	k.draw_polyline(pts, color, width * 0.68)
	for i in pts.size():
		pts[i] += delta
	k.draw_polyline(pts, color.lerp(W, 0.55), 2.0)
	if n == 1:
		for j in range(1, pts.size(), 3):
			k.draw_line(pts[j], pts[j] + Vector2(1, 4), INK, 1.0)


func _limb(end: Vector2, n: int, second: bool, ratio: float) -> void:
	var bow: float = k.bend(n) * ratio
	var distance: float = k.ROOT.distance_to(end)
	var thick: float = [25.0, 19.0, 29.0, 23.0][n]
	var pulse := sin(t * 25) * 1.4
	var scale := 1.0 + 0.065 * sin(t * 17.0)
	if second:
		scale *= 0.84
	if n == 3:
		scale += k.stretch * 0.38
	if k.snap > 0.0:
		scale *= (1.0 + sin(ratio * PI) * 0.2) * minf(1.0, ratio * 3.0)
	if k.agiz.evolved(k, n):
		scale *= 1.15
		_ring(end, 30 * scale, Y)
	_band(end, n, thick + pulse, bow)
	var turn: float = (end - k.ROOT).angle() * 0.65
	if k.act.pair >= 0 and not second:
		_pic("cift", k.act.pair + (6 if k.snap > 0 else 0), end, scale * 1.18, turn)
	else:
		_pic("uc", n + (4 if k.snap > 0 else 0), end, scale, turn)
	if second or distance < (122.0 if n == 1 else 94.0) + (16.0 if k.act.pair >= 0 else 0.0):
		return
	var count := clampi(int((distance - 47) / 20.0), 3, 18)
	var phrase := _letters(n, maxi(1, count - 1 - START[n].length()))
	for i in phrase.length():
		var f := lerpf(12.0 / distance, 1.0 - ((39.0 if k.act.pair >= 0 else 34.0) * scale + 4.0) / distance, float(i) / (phrase.length() - 1))
		var at: Vector2 = k.point(end, f, bow)
		_say(at + Vector2(0, 5), phrase[i], W, 13 if distance < 150 else 15)


func _live() -> void:
	var ratio: float = 1.0 if k.holding else minf(1.0, pow(k.snap / k.SNAP, 0.6) * 1.3)
	var end: Vector2 = k.ROOT.lerp(k.tip, ratio)
	var n: int = k.act.b
	var a: int = k.act.a
	if k.fork():
		_limb(k.ROOT.lerp(k.branch(k.tip), ratio), n, true, ratio)
	if a >= 0 and a != n:
		var twin := end + Vector2(0, 10) * ratio
		_band(twin, a, 20.0, k.bend(a) * ratio)
	_limb(end, n, false, ratio)
	if k.act.last >= 0:
		for j in 4:
			_pic("rozet", j, end + Vector2.from_angle(t * 5 + j * PI / 2) * 44, 0.65)
	if k.holding:
		_ring(end, k.radius(), G if k.beat() else W)
	else:
		for h: Dictionary in k.caught:
			var at: Vector2 = h.at
			if k.act.last == 0:
				at = at.lerp(Vector2(176 + h.order * 17, 230), minf(1.0, (1.0 - ratio) * 7))
			_pic("av", h.frame, k.ROOT.lerp(at, ratio), ratio * 0.82, ratio * 3.0)


func _flood() -> void:
	var amount: float = k.flood
	# Ağızdan çıkan tek dil açılıp stüdyoya yayılır.
	for j in 93:
		var u := float(j) / 92.0
		var x := 101 + 6 * j
		if u > amount:
			break
		var y := 188.0 + sin(t * 4.0 + u * 8.0) * 8.0 * amount
		var r := 17.0 + 99.0 * smoothstep(0.0, 0.36, u) * amount
		var color: Color = hues[2]
		_rect(x, y - r - 3, 6, r * 2 + 6, INK)
		_rect(x, y - r, 6, r * 2, color.darkened(0.47))
		_rect(x, y - r, 6, r * 1.83, color)
		_rect(x, y - r + 5, 6, 4, color.lerp(W, 0.7))
		_rect(x, y - 9, 6, 4, color.darkened(0.27))
		if j % 4 == 0:
			for sign_y in [-1, 1]:
				var v: float = 0.32 + 0.18 * sin(j * 2.0 + sign_y)
				k.draw_circle(Vector2(x, y + sign_y * v * r), 3, color.darkened(0.14))
	for s: Dictionary in k.subtitles:
		var p: Vector2 = s.at
		var count := 1 + int(k.stretch * 5) if k.holding else 1
		var words := _letters(s.n, count)
		var width := 10 + words.length() * 9
		p.x = minf(p.x, 633.0 - width * 0.5)
		for j in [-1, 1]:
			var foot := p + Vector2(j * 8, 16 + sin(t * 14) * j * 4)
			k.draw_line(p, foot, INK, 4.0)
			k.draw_circle(foot, 4.0, Y)
		k.box(Rect2(p.x - width * 0.5, p.y - 11, width, 22), R.HEADER_DARK)
		_say(p + Vector2(0, 5), words, hues[s.n], 13)


func _stage() -> void:
	if k.flood > 0.0:
		_flood()
	for r: Dictionary in k.rails:
		var color := W if r.time > 0.6 else R.TEXT_DIM
		_band(r.end, 1, 15.0, -9, color)
		_pic("uc", 1, r.end, 0.72, 0, color)
	for w: Dictionary in k.waves:
		if w.roll:
			_pic("rozet", 0, w.at, 1, t * 7)
		else:
			_ring(w.at, 20 + w.time * 20, R.SHIELD_BLUE)
	for h: Dictionary in k.herd:
		_rect(h.at.x - 13, 281, 26, 3, Color(INK, 0.53))
		var size := minf(1.8, float(h.size))
		if h.gold:
			_ring(h.at, 20 * size, Y)
		_pic("av", k.frame(h), h.at, size, 0.08 * sin(t * 8 + h.n))
		if h.glue or h.stuck:
			_rect(h.at.x - 11, h.at.y + 14, 22, 4, hues[2])
	var pose := 1 if k.beat() else 0
	if k.holding:
		pose = 2 if sin(t * 14) < 0.6 else 1
	elif k.snap > 0.0:
		pose = 3
	_pic("spiker", pose, Vector2(70, 183 + sin(t * 5.5) * 1.6))
	if k.agiz.half >= 0 and k.agiz.left > 0.0:
		var share := clampf(k.agiz.left / (2.8 + k.up("ara")), 0.0, 1.0)
		var mouth: Vector2 = k.ROOT + Vector2(6, -12)
		var glow := G.lerp(Y, 0.5 + 0.5 * sin(t * 14.0))
		k.draw_arc(mouth, 16.0, -PI * 0.5, -PI * 0.5 + TAU, 20, INK, 4.0)
		k.draw_arc(mouth, 16.0, -PI * 0.5, -PI * 0.5 + TAU * share, 20, glow, 2.5)
		k.draw_circle(mouth + Vector2.from_angle(-PI * 0.5 + TAU * share) * 16.0, 3.0, W)
		_say(mouth + Vector2(22, -20), A.WORDS[k.agiz.half] + (" + ?  BEKLİYOR" if k.event("tekrar") else " + ?"), glow, 9)
	if k.holding or k.snap > 0.0:
		_live()
	var ready := false
	for h: Dictionary in k.herd:
		if h.marked:
			ready = true
			if k.act.last >= 0:
				k.draw_circle(h.at - Vector2(0, 22), 3, Y)
			else:
				_ring(h.at, 21, G)
			if h.stuck:
				_pic("av", k.frame(h), h.at, 0.68, 0.14)
	if k.first and not k.herd.is_empty() and not k.wild():
		var target: Vector2 = k.herd[0].at
		if not k.holding:
			for j in range(7):
				_rect(142 + j * 16 + fmod(t * 36, 16), 185, 7, 3, Y)
			_ring(target, 26 + sin(t * 6) * 3, Y)
			_pic("rozet", 27, target + Vector2(9, 26 + sin(t * 6) * 4), 1.25)
		_say(target - Vector2(0, 43), "BIRAK!" if ready else "BASILI TUT", G if ready else Y, 16)
	elif k.holding and ready:
		_say(Vector2(clampf(k.tip.x, 154, 593), maxf(91, k.tip.y - 43)), "BIRAK!", G, 12)
	elif k.label_left > 0.0 and k.label != "":
		_say(Vector2(300, 111 - (0.84 - k.label_left) * 14), k.label, Y, 14)
	if not k.holding and not k.first and k.snap <= 0:
		_ring(k.pad.aim.clamp(Vector2(146, 92), Vector2(606, 263)), 12, W)


func _desk() -> void:
	_rect(0, 293, 640, 67, INK)
	_rect(0, 295, 640, 63, R.HEADER_DARK)
	var selected: int = k.agiz.selected
	var count: int = k.agiz.open_count()
	_say(Vector2(65, 316), "NEFES", W, 11)
	k.gauge(Rect2(12, 325, 107, 12), k.air, G if k.air > 0.32 else Y)
	for j in range(1, 6):
		_rect(12 + j * 18, 325, 2, 12, INK)
	for i in count:
		var x := 133 + 79 * i
		var on := i == selected
		var hue: Color = hues[i]
		k.box(Rect2(x, 302, 74, 35), hue if on else R.CHIP)
		if count > 1:
			_say(Vector2(x + 13, 317), str(i + 1), W, 10)
			var rank := "EVRİM" if k.agiz.evolved(k, i) else "Sv." + str(k.agiz.level(i))
			_say(Vector2(x + 37, 331), rank, W if on else R.TEXT_DIM, 8)
		_say(Vector2(x + 45, 317 if count > 1 else 324), A.WORDS[i], W if on else hue, 10)
		if count == 1:
			_pic("uc", 0, Vector2(x + 15, 319), 0.42)
		if k.agiz.half == i:
			_rect(x, 338, 74 * minf(1.0, k.agiz.left / (2.8 + k.up("ara"))), 3, G)
	var line: String = GUIDE[selected]
	if count == 1:
		_say(Vector2(345, 323), "Değince bırak" if k.holding else ("Sol tuş" if k.first else "Avı göster ve basılı tut"), W, 13)
	else:
		var plan: Dictionary = k.act if k.holding else k.agiz.plan(k.agiz.half, selected)
		if plan.a >= 0:
			line = k.agiz.title(plan.icon)
			_pic("rozet", plan.icon, Vector2(476, 319), 1.0)
		_say(Vector2(557, 318), line, Y, 10)
		var needed: int = k.agiz.next_pair()
		var guide: String = GUIDE[plan.b]
		if plan.last >= 0:
			guide = "SON SÖZ"
		elif needed >= 0 and count == 4:
			var pair: Array = A.PAIRS[needed]
			guide = "Sırada %s + %s" % [A.WORDS[pair[0]], A.WORDS[pair[1]]]
		elif plan.a < 0:
			guide = "Nefes kalsın, birleştir"
		_say(Vector2(543, 333), guide, W, 8)
	var tip := "Elmas yeşilken bırak, prim kap!"
	if count > 1:
		tip = "1-%d veya sağ tıkla değiştir     /     Yeşil çizgi bitmeden birleştir" % count
	if k.first:
		tip = ""
	if not tip.is_empty():
		_say(Vector2(320, 354), tip, R.TEXT_DIM, 9)


func draw(kat: Node2D) -> void:
	k = kat
	t = k.clock
	off = k.shift()
	k.draw_set_transform(off)
	_pic("studyo", 0, Vector2(320, 162))
	_stage()
	_ticker()
	_desk()
	k.draw_set_transform(Vector2.ZERO)
