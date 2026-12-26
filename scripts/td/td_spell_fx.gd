class_name TdSpellFx
extends RefCounted
## Vuruş anında konumlar kopyalanır. Hedef silinse de izi kendi süresinde söner.
## Çizim, oyun zarlarını ve savaş sırasında oluşan düğümleri kullanmaz.

const MAX_CASTS := 12
const INK := RetroUI.INK_BLACK
const WHITE := RetroUI.STICKER
const GOLD := RetroUI.ACCENT_AMBER

class Cast:
	var id: String
	var start: Vector2
	var end: Vector2
	var tint: Color
	var level: int
	var phase: float
	var age := 0.0
	var life := 0.42


var _shots: Array[Cast] = []
var _upgrades: Array[Cast] = []
var _phase := 0.0


func reset() -> void:
	_shots.clear()
	_upgrades.clear()
	_phase = 0.0


func fire(id: String, from: Vector2, to: Vector2, color: Color, level: int) -> void:
	# Aynı hedefteki art arda tekrarlar bir izin parlaklığını korur.
	for i in range(_shots.size() - 1, -1, -1):
		var old := _shots[i]
		if old.age > 0.055:
			break
		if old.id == id and old.end.distance_squared_to(to) < 144.0 and old.start.distance_squared_to(from) < 100.0:
			return
	if _shots.size() >= MAX_CASTS:
		_shots.pop_front()
	_phase = fposmod(_phase + 2.4, TAU)
	var shot := Cast.new()
	shot.id = id
	shot.start = from.round()
	shot.end = to.round()
	shot.tint = color
	shot.phase = _phase
	shot.level = clampi(level, 1, 3)
	_shots.append(shot)


func evolve(at: Vector2, color: Color) -> void:
	if _upgrades.size() >= 3:
		_upgrades.pop_front()
	var flash := Cast.new()
	flash.end = at.round()
	flash.tint = color
	flash.life = 0.68
	_upgrades.append(flash)


func tick(delta: float) -> void:
	_advance(_shots, delta)
	_advance(_upgrades, delta)


func _advance(list: Array[Cast], delta: float) -> void:
	for i in range(list.size() - 1, -1, -1):
		var shot := list[i]
		shot.age += delta
		if shot.age >= shot.life:
			list.remove_at(i)


func draw(canvas: Node2D) -> void:
	# Önce yollar, sonra vuruşlar. Üst üste yığılan ışıklar düşmanları örtmesin.
	var opacity := clampf(5.0 / maxi(1, _shots.size()), 0.48, 1.0)
	for shot in _shots:
		if shot.age < 0.17 and shot.start.distance_squared_to(shot.end) > 16.0:
			_trail(canvas, shot, opacity * (1.0 - shot.age / 0.17))
	for shot in _shots:
		_impact(canvas, shot, opacity)
	for flash in _upgrades:
		_fusion(canvas, flash)


func _trail(c: Node2D, s: Cast, alpha: float) -> void:
	var a := s.start
	var b := s.end
	var axis := a.direction_to(b)
	var normal := Vector2(-axis.y, axis.x)
	var tint := Color(s.tint, alpha)
	var bright := Color(s.tint.lerp(WHITE, 0.84), alpha)
	match s.id:
		"aku", "bobin", "ark":
			var line := PackedVector2Array([a])
			var steps := clampi(roundi(a.distance_to(b) / 15.0), 3, 18)
			var frame := floorf(s.age * 36.0)
			for i in range(1, steps):
				var u := float(i) / steps
				var jitter := sin(i * 4.57 + s.phase + frame * 2.84) * sin(u * PI)
				line.append((a.lerp(b, u) + normal * jitter * (11.0 if s.id == "ark" else 7.0)).round())
			line.append(b)
			c.draw_polyline(line, Color(tint, alpha * 0.36), 5.0 + s.level)
			c.draw_polyline(line, tint, 3.0)
			c.draw_polyline(line, bright, 1.0)
			if s.id == "bobin":
				for i in 3:
					var center := a.lerp(b, 0.22 + i * 0.27 + s.age * 0.66)
					c.draw_arc(center, 5.0 + i, 0.0, TAU, 10, bright, 1.5)
		"ray":
			for side: int in [-1, 1]:
				var off := normal * (3.0 + s.age * 16.0) * side
				c.draw_line(a + off, b + off, tint, 2.0)
			c.draw_line(a, b, bright, 3.0)
		"damacana", "asit", "kazan", "sis":
			# Basınçlı su ve asit çizgisi, kabarcıklar boyunca aşağı iner.
			var path := PackedVector2Array([a])
			var height := minf(25.0, a.distance_to(b) * 0.16)
			for i in range(1, 11):
				var u := i * 0.1
				var p := (a.lerp(b, u) - Vector2(0, sin(u * PI) * height)).round()
				if path[-1] != p:
					path.append(p)
				if i % 3 == 1:
					c.draw_circle(p + normal * sin(s.phase + i) * 3.0, 2.5, bright)
			c.draw_polyline(path, tint, 3.0)
		_:
			# Kısa, kesik izler. Kıvılcım, buz oku ve talaşın yönü okunur.
			c.draw_line(a, b, Color(tint, alpha * 0.38), 2.0)
			var n := clampi(roundi(a.distance_to(b) / 17.0), 3, 13)
			for i in n:
				var u := (i + 0.5 + s.age * 2.5) / n
				var d := sin(s.phase + i * 2.44) * (2.0 + s.level)
				var p := (a.lerp(b, u) + normal * d).round()
				var fire_line := s.id == "rezistans" or s.id == "termit"
				var tip := p + axis * (6.0 if fire_line else 10.0)
				c.draw_line(p, tip, tint, 3.0)
				c.draw_rect(Rect2(tip.round(), Vector2(2, 2)), Color(GOLD, alpha) if fire_line else bright)


func _impact(c: Node2D, s: Cast, opacity: float) -> void:
	var t := s.age / s.life
	var fade := opacity * (1.0 - t * t)
	var tint := Color(s.tint, fade)
	var bright := Color(s.tint.lerp(WHITE, 0.86), fade)
	var p := s.end
	var r := (13.0 + s.level * 2.0) * (0.45 + 0.95 * (1.0 - (1.0 - t) * (1.0 - t)))
	if t < 0.23:
		_spark(c, p, 8.0 - t * 20.0, bright)
	match s.id:
		"rezistans", "termit":
			var molten := s.id == "termit"
			for i in (8 if molten else 5):
				var angle := s.phase + i * 2.4
				var speed := 0.82 + 0.21 * sin(i * 9.31)
				var q := p + Vector2.from_angle(angle) * r * speed
				q.y += 33.0 * t * t - 19.0 * t if molten else -21.0 * t
				var tail := q + Vector2(sin(i + t * 7.0) * 3.0, -7.0 if not molten or t > 0.5 else 6.0)
				c.draw_line(q.round(), tail.round(), tint, 4.0)
				c.draw_rect(Rect2(q.round() - Vector2.ONE, Vector2(3, 3)), Color(GOLD, fade))
		"damacana", "asit":
			for i in 6:
				var q := p + Vector2((i - 2.5) * r * 0.5, 32.0 * t * t - (22.0 + 18.0 * absf(sin(i + s.phase))) * t - 3.0)
				if s.id == "asit":
					c.draw_arc(q.round(), 2.0 + (i % 3), 0, TAU, 8, tint, 1.8)
					c.draw_rect(Rect2(q.round() - Vector2.ONE, Vector2(2, 2)), bright)
				else:
					var tail := Vector2(i - 2.5, -3.0 + t * 6.0)
					c.draw_line(q.round(), (q + tail).round(), tint, 3.0)
					c.draw_rect(Rect2(q.round(), Vector2(2, 2)), bright)
		"aku", "bobin", "ark":
			for i in 4:
				var d := Vector2.from_angle(s.phase + i * PI * 0.5 + t * 0.6)
				var path := PackedVector2Array([p + d * r * 0.5, p + d * r, p + d * (r - 3.0) + d.orthogonal() * 5.0, p + d * (r + 6.0)])
				c.draw_polyline(path, tint, 3.0)
				c.draw_polyline(path, bright, 1.0)
		"dondurucu", "dolu", "azot":
			for i in 6:
				var d := Vector2.from_angle(i * TAU / 6.0 - PI * 0.5)
				var q := p + d * r
				if s.id == "dolu":
					q += Vector2(6.0, 33.0) * (t - 0.35)
					d = Vector2(0.21, 0.98)
				elif s.id == "azot":
					d = -d
				c.draw_line(q - d * 6.0, q + d * 3.0, tint, 3.0)
				c.draw_polyline(PackedVector2Array([q + d.orthogonal() * 3.0, q + d * 3.0, q - d.orthogonal() * 3.0]), bright, 1.5)
		"kazan", "sis":
			# Kazan buharı yükselir. Zehir iki yana yayılır, halkalar yeşil kalır.
			for i in 5:
				var offset := Vector2.from_angle(i * TAU / 5.0 + s.phase) * r
				offset *= Vector2(0.84, 0.72) if s.id == "kazan" else Vector2(1.28, 0.55)
				var q := p + offset - Vector2(0, (28.0 if s.id == "kazan" else 7.0) * t)
				var size := 3.0 + (i % 3) + t * 7
				c.draw_circle(q, size, Color(tint, fade * 0.26))
				c.draw_arc(q, size, PI, TAU, 8, bright if s.id == "kazan" else tint, 2.0)
		"miknatis", "pas", "ray":
			var count := 8 if s.id == "pas" else 4
			var radius := (26.0 - t * 19.0) if s.id == "miknatis" else r
			if s.id == "pas":
				c.draw_arc(p, radius - 3.0, 0.0, TAU, 16, tint, 2.0)
			for i in count:
				var angle := TAU * i / count + (t * 2.0 if s.id == "pas" else PI * 0.25)
				var d := Vector2.from_angle(angle)
				var q := p + d * radius
				if s.id == "miknatis":
					d = -d
				var tooth := PackedVector2Array([q - d.orthogonal() * 4.0, q + d * 4.0, q + d.orthogonal() * 4.0])
				c.draw_polyline(tooth, tint, 3.0)
				c.draw_polyline(tooth, bright, 1.0)


func _fusion(c: Node2D, s: Cast) -> void:
	var t := s.age / s.life
	var fade := minf(1.0, (1.0 - t) * 2.2)
	var color := Color(s.tint, fade)
	var flash := Color(WHITE, fade)
	var radius := 12.0 + 23.0 * sin(t * PI * 0.65)
	for i in 4:
		var start := TAU * i / 4.0 + t * 2.0
		c.draw_arc(s.end, radius, start, start + 1.1, 9, Color(INK, fade), 5.0)
		c.draw_arc(s.end, radius, start, start + 1.1, 9, color, 3.0)
		_spark(c, s.end + Vector2.from_angle(start) * radius, 4.0, flash)
	for i in 8:
		var d := Vector2.from_angle(TAU * i / 8.0)
		var p := s.end + d * (radius + 14.0 * t)
		c.draw_line(p, p + d * 6.0, Color(GOLD, fade), 2.0)


func _spark(c: Node2D, at: Vector2, r: float, color: Color) -> void:
	var center := at.round()
	for d: Vector2 in [Vector2.RIGHT, Vector2.UP]:
		c.draw_line(center - d * r, center + d * r, color, 2.0)
