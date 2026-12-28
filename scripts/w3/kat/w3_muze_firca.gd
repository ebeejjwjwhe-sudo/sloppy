extends RefCounted
## TABLONUN İÇİNE'nin fırçası: aynı şekiller (hırsız, bekçi, dört eser, manzara) dört ayrı elden çizilir: kuru boya, mürekkep, kıvrım, küp.
## Her şey komut listesine yazılır (`_out`), sonra basılır; manzara üç kareliktir ve saklanır. Dönüşüm kullanılmaz ki bütün resim çerçevenin içine küçülebilsin.

const INK := Color("1d1a24")
const RED := Color("d83a34")
## Dünyaların kâğıdı.
const PAPER: Array[Color] = [Color("fbf6e6"), Color("efe4cc"), Color("22357c"), Color("d9b98c")]

var k: Node2D
var style := 0
var boil := 0
var _out: Array = []
var _land := {}


# ---------------------------------------------------------------- fırça

func _shake(i: int, amount: float) -> Vector2:
	return Vector2(sin(i * 12.9898 + boil * 7.7), sin(i * 78.233 + boil * 3.1)) * amount


func _poly(pts: PackedVector2Array, tint: Color) -> void:
	_out.append([0, pts, tint, 0.0])


func _line(pts: PackedVector2Array, tint: Color, wide: float) -> void:
	_out.append([1, pts, tint, wide])


func _many(pts: PackedVector2Array, tint: Color, wide: float) -> void:
	if pts.size() > 1:
		_out.append([2, pts, tint, wide])


func flush(list: Array) -> void:
	for item: Array in list:
		match int(item[0]):
			0: k.draw_colored_polygon(item[1], item[2])
			1: k.draw_polyline(item[1], item[2], item[3])
			2: k.draw_multiline(item[1], item[2], item[3])


## Yatay tarama: şeklin içini satır satır çizgiyle doldurur.
func _hatch(pts: PackedVector2Array, gap: float, slant: float) -> PackedVector2Array:
	var low := INF
	var high := -INF
	for p in pts:
		low = minf(low, p.y)
		high = maxf(high, p.y)
	var out := PackedVector2Array()
	var y := low + gap * 0.6
	var row := 0
	while y < high:
		var left := INF
		var right := -INF
		for i in pts.size():
			var a := pts[i]
			var b := pts[(i + 1) % pts.size()]
			if (a.y - y) * (b.y - y) < 0.0:
				var x := lerpf(a.x, b.x, (y - a.y) / (b.y - a.y))
				left = minf(left, x)
				right = maxf(right, x)
		if right - left > 1.0:
			out.append(Vector2(left, y + slant * 0.5) + _shake(row, 1.4))
			out.append(Vector2(right, y - slant * 0.5) + _shake(row + 40, 1.4))
		y += gap
		row += 1
	return out


func fill(pts: PackedVector2Array, tint: Color) -> void:
	match style:
		0:
			_many(_hatch(pts, 3.4, 2.6), Color(tint, 0.88), 2.8)
		1:
			var red := tint.r > 0.75 and tint.g < 0.4
			_poly(pts, Color(RED, 0.85) if red else Color(INK, lerpf(0.88, 0.16, tint.get_luminance())))
		2:
			_poly(pts, tint.darkened(0.3))
			_many(_hatch(pts, 4.4, 4.0), tint.lightened(0.18), 2.4)
		_:
			_poly(pts, tint)
			if pts.size() > 4:
				_poly(pts.slice(0, pts.size() / 2 + 1), tint.lightened(0.28))
			var loop := pts.duplicate()
			loop.append(pts[0])
			_line(loop, INK, 2.0)


func stroke(pts: PackedVector2Array, tint: Color, wide := 3.0) -> void:
	match style:
		0:
			for turn in 2:
				var line := PackedVector2Array()
				for i in pts.size():
					line.append(pts[i] + _shake(i + turn * 31 + int(pts[0].x), 1.3))
				_line(line, Color(tint, 0.9), wide * (0.85 - 0.3 * turn))
		1:
			# Fırça: ortada kalın, uçlarda ince.
			var red := tint.r > 0.75 and tint.g < 0.4
			var last := maxi(1, pts.size() - 1)
			for i in last:
				var a := pts[i]
				var b := pts[i + 1]
				for n in 3:
					var s := (i + (n + 0.5) / 3.0) / last
					_line(PackedVector2Array([a.lerp(b, n / 3.0), a.lerp(b, (n + 1) / 3.0 + 0.04)]), RED if red else INK, wide * (0.55 + 1.1 * sin(s * PI)))
		2:
			_line(pts, tint.darkened(0.35), wide * 1.7)
			var thin := PackedVector2Array()
			for p in pts:
				thin.append(p + Vector2(-0.8, -0.8))
			_line(thin, tint.lightened(0.2), wide * 0.7)
		_:
			_line(pts, INK, wide + 2.2)
			_line(pts, tint, wide)


func _ball(at: Vector2, r: float, squash := 1.0) -> PackedVector2Array:
	var n: int = [11, 12, 12, 5][style]
	var out := PackedVector2Array()
	for i in n:
		var a := i * TAU / n + (0.4 if style == 3 else 0.0)
		out.append(at + Vector2(cos(a) * r, sin(a) * r * squash))
	return out


func _ring(at: Vector2, r: float) -> PackedVector2Array:
	var out := _ball(at, r)
	out.append(out[0])
	return out


# ---------------------------------------------------------------- şekiller

## Şeklin kendi yerinden resimdeki yerine.
func _put(list: Array, at: Vector2, size: float, turn := 0.0, flip := false) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Vector2 in list:
		out.append(at + (Vector2(-p.x, p.y) if flip else p).rotated(turn) * size)
	return out


## Dört eserden biri; at alt ortasıdır.
func treasure(what: int, at: Vector2, size: float) -> void:
	match what:
		0:
			fill(_put([Vector2(-11, -26), Vector2(11, -26), Vector2(11, 0), Vector2(-11, 0)], at, size), Color("e8a030"))
			fill(_put([Vector2(-7, -22), Vector2(7, -22), Vector2(7, -4), Vector2(-7, -4)], at, size), Color("7fd0f0"))
			fill(_ball(at + Vector2(0, -13) * size, 5.0 * size), Color("f8c8a0"))
			stroke(_put([Vector2(-11, -26), Vector2(11, -26), Vector2(11, 0), Vector2(-11, 0), Vector2(-11, -26)], at, size), Color("8a4a20"), 2.0)
		1:
			fill(_put([Vector2(-10, 0), Vector2(-7, -9), Vector2(7, -9), Vector2(10, 0)], at, size), Color("c8d4ee"))
			fill(_ball(at + Vector2(0, -17) * size, 8.0 * size), Color("dfe6f6"))
			stroke(_put([Vector2(-4, -18), Vector2(-3, -18)], at, size), INK, 2.5)
			stroke(_put([Vector2(3, -18), Vector2(4, -18)], at, size), INK, 2.5)
			stroke(_put([Vector2(-10, 0), Vector2(-7, -9), Vector2(7, -9), Vector2(10, 0), Vector2(-10, 0)], at, size), Color("5a6890"), 2.0)
		2:
			fill(_put([Vector2(-5, -26), Vector2(5, -26), Vector2(4, -20), Vector2(10, -12), Vector2(6, 0), Vector2(-6, 0), Vector2(-10, -12), Vector2(-4, -20)], at, size), Color("3f9ae8"))
			stroke(_put([Vector2(-5, -26), Vector2(5, -26), Vector2(4, -20), Vector2(10, -12), Vector2(6, 0), Vector2(-6, 0), Vector2(-10, -12), Vector2(-4, -20), Vector2(-5, -26)], at, size), Color("1f4a98"), 2.0)
			stroke(_put([Vector2(-7, -10), Vector2(-2, -13), Vector2(3, -9), Vector2(8, -12)], at, size), Color("ffd84a"), 2.0)
		_:
			fill(_put([Vector2(-9, -26), Vector2(-2, -26), Vector2(-2, -8), Vector2(-9, -8)], at, size), Color("a8e8d0"))
			fill(_put([Vector2(-9, -12), Vector2(11, -12), Vector2(6, -3), Vector2(4, 0), Vector2(-7, 0)], at, size), Color("c8f4e4"))
			stroke(_put([Vector2(-9, -26), Vector2(-2, -26), Vector2(-2, -12), Vector2(11, -12), Vector2(6, -3), Vector2(4, 0), Vector2(-7, 0), Vector2(-9, -26)], at, size), Color("2f7a68"), 2.0)


## İnsan: hırsız ya da bekçi. pose 0 koşar, 1 yerde yatar.
func person(thief: bool, at: Vector2, size: float, beat: float, flip: bool, pose := 0) -> void:
	var turn := 0.0
	if pose == 1:
		turn = PI * 0.5
		at -= Vector2(-20, 6) * size
	var skin := Color("f8c8a0")
	var cloth := Color("f4f4f4") if thief else Color("3058c8")
	var swing := sin(beat) * 7.0
	var big := 1.25 if style == 0 else 1.0
	for side: float in [-1.0, 1.0]:
		stroke(_put([Vector2(side * 4, -16), Vector2(side * 5 + swing * side * 0.5, -8), Vector2(side * 5 + swing * side, 0)], at, size, turn, flip), INK, 4.0 * size)
	fill(_put([Vector2(-8, -35), Vector2(8, -35), Vector2(11, -14), Vector2(-11, -14)], at, size, turn, flip), cloth)
	if thief:
		for i in 3:
			stroke(_put([Vector2(-9, -31 + i * 6), Vector2(9, -31 + i * 6)], at, size, turn, flip), INK, 2.4 * size)
	else:
		stroke(_put([Vector2(0, -34), Vector2(1, -22)], at, size, turn, flip), RED, 3.0 * size)
	var head := Vector2(0, -34 - 9.0 * big)
	fill(_ball(at + (Vector2(-head.x, head.y) if flip else head).rotated(turn) * size, 10.0 * big * size), skin)
	stroke(_ring(at + head.rotated(turn) * size, 10.0 * big * size), Color("8a4a30"), 1.8)
	# Küpte iki göz de aynı yanaktadır.
	var eyes: Array = [Vector2(-1, -2), Vector2(5, -2)] if style != 3 else [Vector2(3, -5), Vector2(5, 2)]
	for i in 2:
		var eye: Vector2 = head + eyes[i]
		_poly(_ball(at + (Vector2(-eye.x, eye.y) if flip else eye).rotated(turn) * size, (2.9 + 0.9 * i) * size), Color.WHITE)
		_poly(_ball(at + (Vector2(-eye.x, eye.y) if flip else eye).rotated(turn) * size, 1.5 * size), INK)
	if thief:
		fill(_put([head + Vector2(-10, -5), head + Vector2(-6, -13), head + Vector2(7, -12), head + Vector2(10, -5)], at, size, turn, flip), RED)
		for side: float in [-1.0, 1.0]:
			stroke(_put([Vector2(side * 8, -32), Vector2(side * 16, -40), Vector2(side * 9, -56)], at, size, turn, flip), cloth.darkened(0.3), 3.2 * size)
	else:
		fill(_put([head + Vector2(-10, -4), head + Vector2(-9, -12), head + Vector2(8, -13), head + Vector2(15, -5)], at, size, turn, flip), Color("203a90"))
		stroke(_put([Vector2(6, -31), Vector2(15, -27 + swing * 0.4), Vector2(23, -30)], at, size, turn, flip), cloth, 3.4 * size)
		stroke(_put([Vector2(-7, -31), Vector2(-12, -22 - swing * 0.4)], at, size, turn, flip), cloth, 3.4 * size)


## Donan hırsız: ağaç olmuş. Kulesi dallarında durur.
func tree(at: Vector2, sway: float) -> void:
	stroke(PackedVector2Array([at, at + Vector2(sway * 2.0, -18), at + Vector2(sway * 4.0, -36)]), Color("7a4a28"), 9.0)
	for side: float in [-1.0, 1.0]:
		stroke(PackedVector2Array([at + Vector2(sway * 2.0, -22), at + Vector2(side * 14, -34), at + Vector2(side * 19, -46)]), Color("7a4a28"), 4.0)
		fill(_ball(at + Vector2(side * 20 + sway * 3.0, -50), 12.0), Color("4fb848"))
	fill(_ball(at + Vector2(sway * 5.0, -50), 15.0), Color("6ad05a"))
	# Gözleri hâlâ hırsızın.
	for side: float in [-1.0, 1.0]:
		_poly(_ball(at + Vector2(side * 4.0 + sway * 5.0, -50), 3.6), Color.WHITE)
		_poly(_ball(at + Vector2(side * 4.0 + sway * 5.0 + 1.0, -50), 1.7), INK)


func frame(area: Rect2) -> void:
	var a := area.position
	var b := area.end
	var ring: Array = [a, Vector2(b.x, a.y), b, Vector2(a.x, b.y), a]
	stroke(PackedVector2Array(ring), Color("e8a030"), 7.0)


# ---------------------------------------------------------------- manzaralar

func _flat(area: Rect2) -> PackedVector2Array:
	return PackedVector2Array([area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)])


func _scene() -> void:
	_poly(_flat(Rect2(0, 22, 640, 338)), PAPER[style])
	match style:
		0:
			# Çocuk resmi: güneş, ev, çim, çiçek.
			var sky := PackedVector2Array()
			for i in 34:
				var x := 6.0 + i * 19.0
				sky.append(Vector2(x, 28) + _shake(i, 3.0))
				sky.append(Vector2(x + 13, 62 + 14.0 * absf(sin(i * 2.3))) + _shake(i + 60, 3.0))
			_many(sky, Color("6fc4f4", 0.8), 3.4)
			fill(_ball(Vector2(560, 74), 27.0), Color("ffc820"))
			for i in 11:
				var way := Vector2.from_angle(i * TAU / 11.0)
				stroke(PackedVector2Array([Vector2(560, 74) + way * 33.0, Vector2(560, 74) + way * 46.0]), Color("ff9a20"), 3.0)
			for side: float in [-1.0, 1.0]:
				stroke(PackedVector2Array([Vector2(560 + side * 8, 68), Vector2(561 + side * 8, 71)]), INK, 3.4)
			stroke(PackedVector2Array([Vector2(548, 80), Vector2(560, 87), Vector2(572, 80)]), INK, 2.4)
			fill(PackedVector2Array([Vector2(196, 74), Vector2(262, 74), Vector2(262, 116), Vector2(196, 116)]), Color("ff9ab8"))
			fill(PackedVector2Array([Vector2(186, 76), Vector2(229, 38), Vector2(272, 76)]), Color("e84a3a"))
			fill(PackedVector2Array([Vector2(222, 92), Vector2(238, 92), Vector2(238, 116), Vector2(222, 116)]), Color("8a5a30"))
			stroke(PackedVector2Array([Vector2(196, 74), Vector2(196, 116), Vector2(262, 116), Vector2(262, 74)]), Color("a03a5a"), 2.6)
			stroke(PackedVector2Array([Vector2(186, 76), Vector2(229, 38), Vector2(272, 76), Vector2(186, 76)]), Color("a02a20"), 2.6)
			var grass := PackedVector2Array()
			for i in 80:
				grass.append(Vector2(i * 8.1, 120 if i % 2 == 0 else 110) + _shake(i, 1.6))
			_line(grass, Color("48b040"), 3.6)
			var field := PackedVector2Array()
			for i in 90:
				var p := Vector2(fposmod(i * 83.0, 630.0) + 4.0, 130.0 + fposmod(i * 47.0, 222.0))
				field.append(p + _shake(i, 1.0))
				field.append(p + Vector2(9, -7) + _shake(i + 9, 1.0))
			_many(field, Color("9ad87a", 0.75), 2.6)
			for i in 7:
				var p := Vector2(60.0 + i * 88.0, 346.0 - i % 2 * 12.0)
				stroke(PackedVector2Array([p, p + Vector2(1, -16)]), Color("48b040"), 2.4)
				fill(_ball(p + Vector2(1, -20), 6.0), [Color("ff6a9a"), Color("b070f0"), Color("ff9a20")][i % 3])
		1:
			# Mürekkep: sisli dağlar, kızıl güneş, kamışlar, mühür.
			for i in 3:
				var y := 126.0 - i * 6.0
				var hill := PackedVector2Array([Vector2(-10, y)])
				for n in 9:
					hill.append(Vector2(n * 82.0, y - 14.0 - (56.0 - i * 9.0) * absf(sin(n * 1.7 + i * 2.1))))
				hill.append(Vector2(650, y))
				_poly(hill, Color(INK, 0.1 + 0.07 * i))
			_poly(_ball(Vector2(452, 70), 23.0), Color(RED, 0.85))
			for i in 5:
				var x := 34.0 + i * 15.0
				var lean := 5.0 * sin(boil + i)
				stroke(PackedVector2Array([Vector2(x, 128), Vector2(x + 4, 84), Vector2(x + 7 + lean * 0.3, 34)]), INK, 3.6)
				for n in 3:
					stroke(PackedVector2Array([Vector2(x + 5, 52 + n * 17), Vector2(x + 17, 46 + n * 17), Vector2(x + 27 + lean * 0.3, 53 + n * 17)]), INK, 3.4)
			for i in 15:
				var p := Vector2(fposmod(i * 143.0, 560.0) + 20.0, 146.0 + i * 13.6)
				stroke(PackedVector2Array([p, p + Vector2(28, -3), p + Vector2(58, 1)]), Color("8a8a8a"), 1.3)
			for i in 16:
				_poly(_ball(Vector2(fposmod(i * 97.0, 620.0) + 8.0, 134.0 + fposmod(i * 61.0, 214.0)), 1.5 + i % 4), Color(INK, 0.35))
			_poly(_flat(Rect2(596, 320, 22, 24)), Color(RED, 0.9))
			for i in 3:
				_line(PackedVector2Array([Vector2(601, 326 + i * 6), Vector2(613, 326 + i * 6)]), PAPER[1], 2.0)
		2:
			# Kıvrım: gökyüzü girdaplı kısa fırça darbeleri, altında dalgalı tarla.
			var eyes: Array[Vector2] = [Vector2(170, 66), Vector2(330, 84), Vector2(520, 60)]
			var tones: Array[Color] = [Color("3f6ad8"), Color("6fa8f0"), Color("182a68"), Color("a8d0f8")]
			var sets: Array[PackedVector2Array] = [PackedVector2Array(), PackedVector2Array(), PackedVector2Array(), PackedVector2Array()]
			for i in 190:
				var p := Vector2(fposmod(i * 61.8, 640.0), 26.0 + fposmod(i * 37.3, 98.0))
				var way := Vector2(1, 0.15)
				for eye in eyes:
					var gap := p - eye
					way += gap.orthogonal() * 34.0 / maxf(120.0, gap.length_squared()) * 1.6
				way = way.normalized() * 11.0
				sets[i % 4].append(p - way * 0.5 + _shake(i, 1.5))
				sets[i % 4].append(p + way * 0.5 + _shake(i + 3, 1.5))
			for i in 4:
				_many(sets[i], tones[i], 3.8)
			for i in eyes.size():
				for r in 4:
					var arc := PackedVector2Array()
					for n in 10:
						arc.append(eyes[i] + Vector2.from_angle(n * 0.55 + r * 1.3 + boil * 0.5 + i) * (5.0 + r * 6.5))
					_line(arc, [Color("fff0a0"), Color("ffd040"), Color("f0a030"), Color("8ac0f0")][r], 3.6)
			_poly(_flat(Rect2(0, 122, 640, 238)), Color("3f7a4a"))
			var rows: Array[PackedVector2Array] = [PackedVector2Array(), PackedVector2Array(), PackedVector2Array()]
			for i in 230:
				var p := Vector2(fposmod(i * 71.3, 650.0) - 5.0, 126.0 + fposmod(i * 29.7, 232.0))
				var way := Vector2(13, 6.0 * sin(p.x * 0.02 + p.y * 0.05))
				rows[i % 3].append(p - way * 0.5 + _shake(i, 1.2))
				rows[i % 3].append(p + way * 0.5 + _shake(i + 5, 1.2))
			for i in 3:
				_many(rows[i], [Color("5aa850"), Color("86c45a"), Color("2f6248")][i], 3.8)
			# Kıvrım selvi.
			for i in 5:
				var tall := PackedVector2Array()
				for n in 9:
					tall.append(Vector2(52.0 + i * 5.0 - 10.0 * (n / 8.0) * (i - 2) * 0.4 + 4.0 * sin(n * 1.3 + i + boil), 134.0 - n * 12.5))
				_line(tall, [Color("1c4a38"), Color("2f6a40"), Color("143528")][i % 3], 5.0)
		_:
			# Küp: ekran kırık camdan, her parça ayrı renk.
			var warm: Array[Color] = [Color("d08a58"), Color("5a98a0"), Color("e0b878"), Color("c86a6a"), Color("7a6aa0"), Color("e8d0a0")]
			for i in 8:
				var x := i * 80.0
				var high := 122.0 - 26.0 * absf(sin(i * 1.9))
				_poly(PackedVector2Array([Vector2(x, 22), Vector2(x + 80, 22), Vector2(x + 80, high)]), warm[i % 6])
				_poly(PackedVector2Array([Vector2(x, 22), Vector2(x + 80, high), Vector2(x, 126)]), warm[(i + 2) % 6].lightened(0.1))
				_poly(PackedVector2Array([Vector2(x, 126), Vector2(x + 80, high), Vector2(x + 80, 126)]), warm[(i + 4) % 6].darkened(0.1))
				_line(PackedVector2Array([Vector2(x, 22), Vector2(x + 80, high), Vector2(x, 126)]), INK, 2.0)
			for i in 6:
				for n in 3:
					var a := Vector2(i * 108.0, 126.0 + n * 78.0)
					var mid := a + Vector2(54.0 + 20.0 * sin(i * 2.7 + n), 39.0 + 14.0 * cos(i + n * 2.2))
					var tone := Color("ecd9b0").lerp(warm[(i * 2 + n) % 6], 0.3)
					_poly(PackedVector2Array([a, a + Vector2(108, 0), mid]), tone)
					_poly(PackedVector2Array([a + Vector2(108, 0), a + Vector2(108, 78), mid]), tone.darkened(0.08))
					_poly(PackedVector2Array([a + Vector2(108, 78), a + Vector2(0, 78), mid]), tone.lightened(0.12))
					_poly(PackedVector2Array([a + Vector2(0, 78), a, mid]), tone.darkened(0.14))
					_many(PackedVector2Array([a, mid, a + Vector2(108, 0), mid]), Color(INK, 0.3), 1.5)
			# Duvardan bakan kırık yüz.
			_poly(PackedVector2Array([Vector2(270, 34), Vector2(330, 28), Vector2(320, 118), Vector2(282, 108)]), Color("f0c090"))
			_poly(PackedVector2Array([Vector2(330, 28), Vector2(372, 58), Vector2(352, 112), Vector2(320, 118)]), Color("c87a70"))
			_line(PackedVector2Array([Vector2(330, 28), Vector2(312, 78), Vector2(334, 84), Vector2(320, 118)]), INK, 3.0)
			for eye: Vector2 in [Vector2(298, 56), Vector2(350, 72)]:
				_poly(PackedVector2Array([eye + Vector2(-13, 0), eye + Vector2(0, -9), eye + Vector2(13, 0), eye + Vector2(0, 9)]), Color.WHITE)
				_poly(_ball(eye, 5.0), INK)
			_line(PackedVector2Array([Vector2(296, 100), Vector2(318, 96), Vector2(344, 104)]), RED, 4.0)


func scenery(which: int) -> Array:
	var key := which * 3 + boil
	if not _land.has(key):
		style = which
		_out = []
		_scene()
		_land[key] = _out
	return _land[key]


# ---------------------------------------------------------------- küçük resimler (müzede)

## Tablonun küçüğü: aynı manzara çerçevenin içinde. Bekçiler de içinde kalmış.
func picture(which: int, at: Vector2, wide: float, guards: int, live: bool) -> void:
	style = which
	boil = int(k.clock * 6.0) % 3 if live else 0
	var size := wide / 640.0
	var tall := 338.0 * size
	var turn := Vector2(at.x - wide * 0.5, at.y - tall * 0.5 - 22.0 * size)
	k.draw_rect(Rect2(at - Vector2(wide * 0.5 + 6, tall * 0.5 + 6), Vector2(wide + 12, tall + 12)), RetroUI.INK_BLACK)
	k.draw_rect(Rect2(at - Vector2(wide * 0.5 + 4, tall * 0.5 + 4), Vector2(wide + 8, tall + 8)), RetroUI.ACCENT_AMBER)
	k.draw_set_transform(turn, 0.0, Vector2(size, size))
	flush(scenery(which))
	_out = []
	for i in mini(3, guards):
		person(false, Vector2(150.0 + i * 170.0, 340.0), 3.6, 0.0, i == 1)
	flush(_out)
	k.draw_set_transform(Vector2.ZERO)


## Dışarı çıkmış çizim: kulede kendi boyasıyla durur.
func souvenir(art: Dictionary, at: Vector2, size: float) -> void:
	style = int(art.ink)
	boil = int(k.clock * 6.0) % 3
	_out = []
	k.draw_circle(at, 17.0 * size, RetroUI.INK_BLACK)
	k.draw_circle(at, 15.0 * size, PAPER[style] if style != 2 else Color("3f6ad8"))
	treasure(art.t, at + Vector2(0, 11) * size, 0.9 * size)
	flush(_out)


# ---------------------------------------------------------------- içerisi

func world(d: RefCounted) -> void:
	var which: int = d.style
	boil = int(k.clock * 6.0) % 3
	# Girerken tablo ekranı kaplar, çıkarken yerine küçülür.
	var share := 1.0
	if d.phase == 0:
		share = smoothstep(0.0, 1.0, d.t / d.IN)
	elif d.phase == 2:
		share = 1.0 - smoothstep(0.0, 1.0, d.t / d.IN)
	var size := lerpf(0.1, 1.0, share)
	var middle: Vector2 = (d.gate.home as Vector2).lerp(Vector2(320, 191), share) + k.shift() * share
	var turn := middle - Vector2(320, 191) * size
	if share < 1.0:
		k.draw_rect(Rect2(middle - Vector2(334, 183) * size, Vector2(668, 366) * size), RetroUI.INK_BLACK)
		k.draw_rect(Rect2(middle - Vector2(330, 179) * size, Vector2(660, 358) * size), RetroUI.ACCENT_AMBER)
	k.draw_set_transform(turn, 0.0, Vector2(size, size))
	flush(scenery(which))
	style = which
	_out = []
	_inside(d)
	flush(_out)
	k.draw_set_transform(Vector2.ZERO)
	if d.phase == 1:
		_words(d)


func _inside(d: RefCounted) -> void:
	# Kapılar: soldan girilir, sağdaki çerçeveden müzeye çıkılır.
	fill(_flat(Rect2(d.ENTRY.x - 42, d.ENTRY.y - 62, 46, 62)), Color("6a4030"))
	var way: Rect2 = Rect2(d.EXIT.x - 26, d.EXIT.y - 70, 52, 74)
	_poly(_flat(way), Color("8a2a48"))
	_poly(_flat(Rect2(way.position + Vector2(0, 46), Vector2(52, 28))), Color("c87840"))
	_poly(_flat(Rect2(way.position + Vector2(16, 12), Vector2(20, 24))), RetroUI.ACCENT_AMBER)
	frame(way)
	# Kuru boyada koştuğun yol kalır.
	if d.style == 0:
		var line := PackedVector2Array()
		for spot: Dictionary in d.trail:
			if float(spot.t) > 90.0 or not line.is_empty() and line[-1].distance_to(spot.at) > 40.0:
				if line.size() > 1:
					stroke(line, Color("b050e8"), 7.0)
				line = PackedVector2Array()
			if float(spot.t) < 90.0:
				line.append(spot.at)
		if line.size() > 1:
			stroke(line, Color("b050e8"), 7.0)
	if d.style == 1 and float(d.blot.t) < 2.6:
		var r: float = d.blot_r()
		var see := clampf((2.6 - float(d.blot.t)) * 1.4, 0.0, 1.0)
		if r > 4.0:
			var edge := PackedVector2Array()
			for i in 22:
				edge.append(d.blot.at + Vector2.from_angle(i * TAU / 22.0) * r * (1.0 + 0.13 * sin(i * 4.1 + 1.0)) * Vector2(1.0, 0.62))
			_poly(edge, Color(INK, 0.85 * see))
	if d.style == 2 and d.frozen and d.stone < 2.4:
		for i in 5:
			var arc := PackedVector2Array()
			for n in 12:
				arc.append(d.at - Vector2(0, 14) + Vector2.from_angle(k.clock * 7.0 + i * 1.3 + n * 0.3) * (34.0 + i * 32.0) * Vector2(1.0, 0.7))
			stroke(arc, [Color("fff0a0"), Color("ffd040"), Color("8ac0f0")][i % 3], 4.0)
	# Arkadan öne.
	var row: Array[Dictionary] = []
	for item: Dictionary in d.items:
		row.append({"y": item.at.y, "what": 0, "it": item})
	for man: Dictionary in d.guards:
		if int(man.state) != 0:
			row.append({"y": man.at.y, "what": 1, "it": man})
	row.append({"y": d.at.y + 0.5, "what": 2, "it": {}})
	row.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.y < b.y)
	for thing in row:
		match int(thing.what):
			0:
				var item: Dictionary = thing.it
				var hop := 4.0 * absf(sin(k.clock * 4.0 + item.home.x))
				_line(_ring(item.at - Vector2(0, 14), 23.0 + 2.0 * sin(k.clock * 7.0 + item.home.x)), RetroUI.INK_BLACK, 5.0)
				_line(_ring(item.at - Vector2(0, 14), 23.0 + 2.0 * sin(k.clock * 7.0 + item.home.x)), RetroUI.ACCENT_AMBER, 2.6)
				treasure(item.t, item.at - Vector2(0, hop), 1.1)
			1: _guard(d, thing.it)
			2: _hero(d)
	for bit: Dictionary in d.lines:
		var s: float = float(bit.t) / 0.7
		stroke(PackedVector2Array([bit.at + bit.way * (12.0 + 30.0 * s), bit.at + bit.way * (18.0 + 46.0 * s)]), [Color("ff6a9a"), INK, Color("ffd040"), RED][d.style], 4.0 * (1.0 - s) + 0.6)


func _guard(d: RefCounted, man: Dictionary) -> void:
	var at: Vector2 = man.at
	var size: float = man.size
	match int(man.state):
		3:
			person(false, at, size, 0.0, false, 1)
		4:
			# Mürekkebin içinde: yalnız kafası ve eli.
			_poly(_ball(at, 20.0 * size, 0.45), INK)
			fill(_ball(at - Vector2(0, 8), 9.0 * size), Color("f8c8a0"))
			stroke(PackedVector2Array([at + Vector2(13, -2), at + Vector2(17, -14 + 3.0 * sin(k.clock * 12.0)), at + Vector2(14, -22)]), INK, 4.0)
		_:
			person(false, at, size, k.clock * 14.0 + int(man.id), man.vel.x < 0.0)


func _hero(d: RefCounted) -> void:
	var top: Vector2 = d.at - Vector2(0, 56)
	if d.frozen:
		tree(d.at, 0.5 * sin(k.clock * 2.0))
		top.y -= 9.0
	else:
		var turn: bool = d.flip
		person(true, d.at, 1.0, d.gait * PI, turn)
	# Kule: müzeden gelenler de burada çizimdir.
	var pile: Array = k.worn + d.got
	var gap := minf(14.0, (top.y - 44.0) / maxf(1.0, pile.size()))
	for i in pile.size():
		if int(pile[i].big) < 0:
			treasure(pile[i].t, top - Vector2(-1.6 * sin(k.clock * 7.0 + i * 0.6) * i * 0.4, i * gap), 0.62)


func _words(d: RefCounted) -> void:
	for man: Dictionary in d.guards:
		if int(man.state) == 2 and d.frozen:
			k.text(man.at - Vector2(0, 62 * float(man.size)), "?", 18, RetroUI.ACCENT_AMBER)
		elif int(man.state) == 1:
			k.text(man.at - Vector2(0, 62 * float(man.size)), "!", 14, RetroUI.ACCENT_RED)
	var ready: bool = d.got.size() > 0
	if ready:
		var push := 5.0 * sin(k.clock * 8.0)
		var tip: Vector2 = d.EXIT + Vector2(-34 + push, -34)
		k.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-20, -14), tip + Vector2(-20, 14)]), RetroUI.INK_BLACK)
		k.draw_colored_polygon(PackedVector2Array([tip - Vector2(4, 0), tip + Vector2(-17, -9), tip + Vector2(-17, 9)]), RetroUI.ACCENT_GREEN)
		k.text(d.EXIT + Vector2(-14, -78), "ÇIK", 12, RetroUI.ACCENT_GREEN)
	var aim: Vector2 = k.pad.aim
	k.draw_arc(aim, 9.0, 0, TAU, 22, RetroUI.INK_BLACK, 5.0)
	k.draw_arc(aim, 9.0, 0, TAU, 22, RetroUI.TEXT_LIGHT, 2.5)
	if d.frozen:
		k.text(d.at + Vector2(0, 16), "AĞAÇSIN" if d.stone < 1.2 else "BIRAK, KOŞ", 10, RetroUI.ACCENT_GREEN)
	# İlk altı saniye kural, sonra kalan süre.
	var words: String = d.RULE[d.style] if d.left > d.STAY - 6.0 else ("BOYA KURUYOR  %d" % ceili(d.left) if d.left < 8.0 else "ÇİZİMLERİ TOPLA, ÇERÇEVEDEN ÇIK")
	var wide := 20.0 + words.length() * 7.4
	k.box(Rect2(320.0 - wide * 0.5, 339, wide, 18), RetroUI.HEADER_DARK, 1.5)
	k.text(Vector2(320, 352), words, 11, RetroUI.ACCENT_AMBER)
