extends RefCounted
## BİZİM KALE KAÇTI'nın görünüşü: tribünlü saha, lastik fileli ayaklı kale, futbolcular, topaklar. Gösterge tribünün önünde durur, sahayı kapatmaz.
## Oyun kuralı içermez; katın adı k, sahadaki yerler ekran yerleridir (kamera yok).

const Kadro := preload("res://scripts/w3/kat/w3_kale_kadro.gd")
const TALL := 34.0
const NET := Color("f4f8ff")

var k: Node2D
var joy := 0.0
var _shake := Vector2.ZERO


func tick(delta: float) -> void:
	joy = maxf(0.0, joy - delta)


func draw() -> void:
	_shake = k.shift()
	_field()
	_gate(true)
	_ground_marks()
	if k.spot_at != Vector2.ZERO:
		var sp: Vector2 = k.spot_at + _shake
		k.draw_circle(sp, 18.0 + 3.0 * sin(k.clock * 8.0), Color(RetroUI.ACCENT_AMBER, 0.25))
		k.draw_arc(sp, 22.0 + 3.0 * sin(k.clock * 8.0), 0, TAU, 24, RetroUI.ACCENT_AMBER, 2.5)
		k.draw_circle(sp, 4.0, Color.WHITE)
		k.text(sp + Vector2(0, 36), "BURADAN BIRAK" if not k.net.is_empty() else "FİLEYİ DOLDUR, GEL", 9, RetroUI.ACCENT_GREEN if not k.net.is_empty() else RetroUI.ACCENT_AMBER)
	var line: Array[Dictionary] = []
	for man: Dictionary in k.men:
		line.append({"y": man.at.y, "man": man})
	for shot: Dictionary in k.shots:
		line.append({"y": shot.at.y, "shot": shot})
	line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.y < b.y)
	var own: float = k.mid().y
	var drawn := false
	for one in line:
		if not drawn and one.y > own:
			_goal(k.posts, k.net, k.bag, false)
			drawn = true
		if one.has("man"):
			_man(one.man)
		else:
			_shot(one.shot)
	if not drawn:
		_goal(k.posts, k.net, k.bag, false)
	if k.has_up("ikiz") and k.finale.is_empty():
		_goal(k.twin_posts(), k.twin_net, Vector2(k.bag.x, -k.bag.y), true)
	for i: int in k.kadro.saved.size():
		var beat: float = maxf(0.0, 1.0 - k._auto[i])
		k.stamp("kl_oyuncu", 22 + int(k.kadro.saved[i]), k.HOMES[i] + _shake - Vector2(0, 16.0 + 5.0 * absf(sin(k.clock * 4.0 + i)) * (1.0 + beat)), 0.86 + 0.14 * beat)
	k.rakip.draw(_shake)
	_gate(false)
	_bus()
	_acts()
	_finale()
	_aim()
	_panel()
	_teach()


# ---------------------------------------------------------------- saha

func _field() -> void:
	k.draw_texture_rect_region(W3Art.texture("kl_saha"), Rect2(Vector2(0, 22) + _shake, Vector2(640, 338)), W3Art.cell("kl_saha", k.theme()))
	if k._is("buz") and k.theme() != 2:
		k.draw_rect(Rect2(0, 78, 640, 282), Color(0.75, 0.93, 1.0, 0.5))
		for i in 12:
			var at := Vector2(40.0 + i * 51.0, 110.0 + fposmod(i * 97.0, 220.0))
			k.draw_line(at, at + Vector2(22, -10), Color(1, 1, 1, 0.8), 2.0)
	# Tribün sevinince zıplar.
	if joy > 0.0:
		for i in 11:
			k.stamp("kl_sey", 12, Vector2(28.0 + i * 58.0, 62.0 - 14.0 * absf(sin(k.clock * 11.0 + i * 0.8)) * minf(1.0, joy)), 0.62)
		for i in 5:
			k.stamp("kl_sey", 15, Vector2(fposmod(i * 143.0, 640.0), fposmod(k.clock * 90.0 + i * 61.0, 260.0) + 60.0), 1.0, Color(1, 1, 1, minf(1.0, joy)), k.clock)


## Kalenin eski yeri, düdüğün çağırdığı alan, langırt demirleri.
func _ground_marks() -> void:
	var old := Rect2(Vector2(22, 168) + _shake, Vector2(20, 88))
	for i in 6:
		k.draw_line(old.position + Vector2(20, i * 16.0), old.position + Vector2(20, i * 16.0 + 9.0), Color(RetroUI.TEXT_LIGHT, 0.8), 3.0)
	if k.kadro.runs < 12:
		k.text(Vector2(72, 216), "KALE BURADAYDI", 8, Color(RetroUI.TEXT_LIGHT, 0.75), true, 2)
	if k.pull > 0.0:
		for i in 3:
			k.draw_arc(k.mid() + _shake, 220.0 * fposmod(k.pull * 0.9 + i / 3.0, 1.0), 0, TAU, 36, Color(RetroUI.ACCENT_AMBER, 0.45), 3.0)
	for i: int in k.rods.size():
		var rod: Dictionary = k.rods[i]
		var x: float = rod.x + _shake.x + 3.0 * sin(rod.spin * 30.0)
		k.draw_line(Vector2(x, 78), Vector2(x, 360), RetroUI.INK_BLACK, 9.0)
		k.draw_line(Vector2(x, 78), Vector2(x, 360), Color("c8d0e8"), 5.0)
		k.draw_line(Vector2(x - 1.5, 78), Vector2(x - 1.5, 360), Color.WHITE, 1.5)
		k.draw_circle(Vector2(x, 84), 8.0, RetroUI.INK_BLACK)
		k.draw_circle(Vector2(x, 84), 6.0, RetroUI.ACCENT_RED)


## Rakip kale: arkası adamların altında, direği üstünde.
func _gate(back: bool) -> void:
	if k.rakip.phase != 0:
		if back:
			k.rakip.hole(_shake)
		return
	var at: Vector2 = k.gate + _shake
	var h: float = k.half()
	var top := at + Vector2(0, -h)
	var low := at + Vector2(0, h)
	var deep := Vector2(26, 0)
	var up := Vector2(0, -TALL)
	if back:
		k.draw_colored_polygon(PackedVector2Array([top + up, top + up + deep, low + up + deep, low + deep, low, top]), Color(0.1, 0.12, 0.25, 0.35))
		for i in 7:
			var y := lerpf(-h, h, i / 6.0)
			var sway: float = 7.0 * k.joy * sin(k.clock * 30.0 + i)
			k.draw_line(at + Vector2(0, y) + up, at + Vector2(26.0 + sway, y), Color(NET, 0.8), 1.5)
			k.draw_line(at + Vector2(26.0 + sway, y), at + Vector2(0, y), Color(NET, 0.5), 1.5)
		for i in 4:
			var s := i / 3.0
			k.draw_line(top + up.lerp(deep, s), low + up.lerp(deep, s), Color(NET, 0.6), 1.5)
		return
	if not k._is("cay"):
		var gone: float = k.keeper.out
		var spot := Vector2(at.x - 10.0, k.keeper.y + _shake.y)
		if gone > 0.0 and k._is("penalti"):
			k.stamp("kl_oyuncu", 17, spot - Vector2(0, 8), 0.82, Color.WHITE, -PI * 0.5)
		elif gone > 0.0:
			k.stamp("kl_oyuncu", 17, at + Vector2(14, -8.0), 0.7, Color.WHITE, k.clock * 6.0)
		else:
			k.stamp("kl_oyuncu", 16 if k.keeper.beat <= 0.0 else 17, spot - Vector2(0, 17), 0.82 + 0.2 * k.keeper.beat, Color.WHITE, 0.0, true)
			# Kalecinin gücü: tutamayacağı kalabalık.
			var tag := spot - Vector2(0, 46)
			k.draw_circle(tag, 9.0, RetroUI.INK_BLACK)
			k.draw_circle(tag, 7.0, RetroUI.ACCENT_GREEN if k.weight(k.net) >= int(k.keeper.power) else RetroUI.ACCENT_RED)
			k.text(tag + Vector2(0, 4), str(int(k.keeper.power)), 11, RetroUI.TEXT_LIGHT, true, 2)
	else:
		k.text(at + Vector2(-14, -6), "ÇAYDA", 10, RetroUI.ACCENT_AMBER)
	for pair: Array in [[top, top + up], [low, low + up], [top + up, low + up]]:
		k.draw_line(pair[0], pair[1], RetroUI.INK_BLACK, 8.0)
		k.draw_line(pair[0], pair[1], RetroUI.ACCENT_AMBER if k._is("cay") else Color("ff9a9a"), 4.0)
	if k._is("kacti"):
		for foot: Vector2 in [top, low]:
			k.stamp("kl_sey", 2, foot + Vector2(0, 4.0 - 4.0 * absf(sin(k.clock * 12.0 + foot.y))), 0.36, Color.WHITE, 0.0, sin(k.clock * 0.9) > 0.0)


# ---------------------------------------------------------------- bizim kale

## İki direk ayakkabılıdır, üst direk lastik, file hareketin gerisine sarkar; içindekiler filede sallanır.
func _goal(line: Array, inside: Array, bag: Vector2, small: bool) -> void:
	var a: Vector2 = line[0] + _shake
	var b: Vector2 = line[1] + _shake
	if not k.finale.is_empty() and int(k.finale.kind) == 2:
		var close: float = pingpong(fposmod(k.finale.t, 1.0) * 2.0 + 1.0, 1.0)
		a = Vector2(320.0 - 26.0 - 210.0 * close, 130) + _shake
		b = Vector2(320.0 - 26.0 - 210.0 * close, 312) + _shake
	var up := Vector2(0, -TALL * (0.62 if small else 1.0))
	var span := a.distance_to(b)
	var depth: Vector2 = bag.limit_length(40.0) * (1.0 + 0.16 * inside.size())
	if depth.length() < 10.0:
		depth = Vector2(-12, 4)
	var hungry: bool = not k.finale.is_empty() and int(k.finale.kind) == 0
	if hungry:
		depth = Vector2(-60, 0)
	var ground := func(s: float) -> Vector2: return a.lerp(b, s) + depth * 4.0 * s * (1.0 - s) * 1.15 + Vector2(0, 3)
	var tint := Color(0.7, 0.95, 1.0) if small else NET
	for foot: Vector2 in [a, b]:
		k.draw_set_transform(foot + Vector2(0, 3), 0.0, Vector2(1.0, 0.4))
		k.draw_circle(Vector2.ZERO, 12.0, Color(RetroUI.INK_BLACK, 0.35))
		k.draw_set_transform(Vector2.ZERO)
	# İçindekiler.
	for i in inside.size():
		var one: Dictionary = inside[i]
		var s := (i + 1.0) / (inside.size() + 1.0)
		var at: Vector2 = a.lerp(b, s) + depth * 4.0 * s * (1.0 - s) * 0.72 + Vector2(3.0 * sin(k.clock * 11.0 + i * 2.0), -9.0 - 3.0 * absf(sin(k.clock * 9.0 + i)))
		if one.has("kale"):
			var out := depth.normalized() * 16.0
			k.rakip.body(at + Vector2(-20, 4) + out, at + Vector2(20, 16) + out, depth * 0.3, 0.9, true)
			continue
		var size := 0.5 + (0.16 if k.rule("buyume") else 0.0) * minf(1.0, (k.clock - float(one.at)) / 6.0)
		_body(int(one.t), at, size, 0.4 * sin(k.clock * 8.0 + i * 1.7), one.gold, one.card, one.get("fan", false), 1)
	var count := clampi(int(span / 15.0), 5, 18)
	var sticky := Color("ff9ad8") if k.has_up("yapis") else tint
	for i in count + 1:
		var s := i / float(count)
		k.draw_line(a.lerp(b, s) + up, ground.call(s), Color(sticky, 0.85), 1.5)
	for n in 4:
		var row := PackedVector2Array()
		for i in count + 1:
			var s := i / float(count)
			row.append((a.lerp(b, s) + up).lerp(ground.call(s), (n + 1) / 4.0))
		k.draw_polyline(row, Color(sticky, 0.8), 1.5)
	var tense: float = clampf((span - 60.0) / 140.0, 0.0, 1.0)
	var bar := PackedVector2Array()
	for i in 11:
		var s := i / 10.0
		bar.append(a.lerp(b, s) + up + Vector2(0, 2.5 * sin(k.clock * 34.0 + i * 1.4) * tense))
	k.draw_polyline(bar, RetroUI.INK_BLACK, 9.0 - 3.0 * tense)
	k.draw_polyline(bar, Color.WHITE.lerp(RetroUI.ACCENT_RED, tense), 5.0 - 2.0 * tense)
	for i in 2:
		var foot: Vector2 = [a, b][i]
		k.draw_line(foot, foot + up, RetroUI.INK_BLACK, 9.0)
		k.draw_line(foot, foot + up, Color("fff6e4") if not small else Color("bfe8ff"), 5.0)
		if k.has_up("disli") or hungry:
			var side := ((b - a).normalized() if i == 0 else (a - b).normalized())
			k.stamp("kl_sey", 9, foot + up * 0.5 + side * 6.0, 0.36, Color.WHITE, side.angle() - PI * 0.5)
		var walk: float = 4.0 * absf(sin(k.clock * 13.0 + i * 1.6)) if k._idle > 1.4 and k.grab < 0 else 0.0
		k.stamp("kl_sey", 2, foot + Vector2(2, 1.0 - walk), 0.42 * (0.7 if small else 1.0), Color.WHITE, 0.0, k.aim_way().x < 0.0)
		if k.grab == i and not small:
			k.draw_arc(foot + up * 0.4, 19.0, 0, TAU, 26, RetroUI.ACCENT_AMBER, 3.0)
	# Gözler elindekine bakar.
	var mid := a.lerp(b, 0.5) + up
	var look: Vector2 = (k.pad.aim - mid).normalized()
	for side: float in [-1.0, 1.0]:
		var eye := mid + (b - a).normalized() * side * minf(11.0, span * 0.2) + Vector2(0, -3)
		k.stamp("kl_sey", 3, eye, (0.3 if not small else 0.2) * (1.6 if hungry else 1.0), Color.WHITE, look.angle())
	if hungry:
		var chew := 10.0 + 8.0 * absf(sin(k.clock * 16.0))
		for i in 6:
			var s := (i + 0.5) / 6.0
			k.stamp("kl_sey", 9, a.lerp(b, s) + Vector2(chew, -12), 0.8, Color.WHITE, -PI * 0.5)
			k.stamp("kl_sey", 9, a.lerp(b, s) + Vector2(38.0 - chew, -12), 0.8, Color.WHITE, PI * 0.5)


# ---------------------------------------------------------------- oyuncular

func _body(t: int, at: Vector2, size: float, turn: float, gold: bool, carded: bool, fan: bool, step_now: int, flip := false) -> void:
	if t < 0:
		k.stamp("kl_sey", 1 if gold else 0, at, size * 0.62, Color.WHITE, turn)
		return
	var frame := t * 4 + (3 if k.kadro.evolved[t] else step_now)
	if gold:
		frame = 18
	elif fan:
		frame = 19 + t % 2
	k.stamp("kl_oyuncu", frame, at, size, Color.WHITE, turn, flip)
	if carded:
		k.stamp("kl_sey", 4, at + Vector2(0, -26.0 * size - 4.0), 0.2, Color.WHITE, 0.2 * sin(k.clock * 6.0))


func _man(man: Dictionary) -> void:
	var at: Vector2 = man.at + _shake
	var z: float = man.z
	k.draw_set_transform(at + Vector2(0, 2), 0.0, Vector2(1.0, 0.4))
	k.draw_circle(Vector2.ZERO, maxf(4.0, 12.0 - z * 0.03) * (0.7 if man.kind == "top" else 1.0), Color(RetroUI.INK_BLACK, 0.33))
	k.draw_set_transform(Vector2.ZERO)
	at.y -= z
	if man.kind == "top":
		k.stamp("kl_sey", 1 if man.gold else 0, at - Vector2(0, 8), 0.46, Color.WHITE, man.turn)
		return
	if man.kind == "langirt":
		var spin := 0.0
		for rod: Dictionary in k.rods:
			if absf(float(rod.x) - man.at.x) < 2.0:
				spin = float(rod.spin) * TAU
		k.stamp("kl_oyuncu", 21, at - Vector2(0, 4), 0.86, Color.WHITE, 0.35 * sin(spin))
		k.stamp("kl_simge", man.t, at - Vector2(0, 30), 0.28)
		return
	var t: int = man.t
	if int(man.state) == 1:
		_body(t, at - Vector2(0, 16), 0.72, man.turn, man.gold, man.card, man.kind == "taraftar", 2)
		return
	if int(man.state) == 2:
		var down := 0.0 if t == 2 else -PI * 0.5
		_body(t, at - Vector2(0, 13 if t == 2 else 8), 0.72, down, man.gold, man.card, man.kind == "taraftar", 2)
		for i in 3:
			var a: float = k.clock * 5.0 + i * TAU / 3.0
			k.draw_circle(at + Vector2(cos(a) * 12.0, -28.0 + sin(a) * 4.0), 2.0, RetroUI.ACCENT_AMBER)
		return
	var moving: bool = man.vel.length() > 12.0
	var beat: float = k.clock * (11.0 if moving else 4.0) + man.uid
	var hop := 5.0 * absf(sin(beat)) if moving else 1.5 * absf(sin(beat))
	if t == 0 and man.kind == "oyuncu":
		hop *= 1.6
	_body(t, at - Vector2(0, 16.0 + hop), 0.72, 0.06 * sin(beat), man.gold, man.card, man.kind == "taraftar", int(beat) % 2 if moving else 0, man.vel.x < 0.0)
	if man.kind == "yildiz":
		for i in 4:
			var a: float = k.clock * 3.0 + i * TAU / 4.0
			k.draw_circle(at + Vector2(cos(a) * 20.0, -16.0 + sin(a) * 20.0), 2.5, RetroUI.ACCENT_AMBER)


## Topak: üst üste yapışmış adamlar, dışarı sarkan kollar.
func _shot(shot: Dictionary) -> void:
	var at: Vector2 = shot.at + _shake
	var see := 0.5 if shot.ghost else 1.0
	var r: float = shot.size
	k.draw_set_transform(at + Vector2(0, r * 0.7), 0.0, Vector2(1.0, 0.4))
	k.draw_circle(Vector2.ZERO, r, Color(RetroUI.INK_BLACK, 0.35 * see))
	k.draw_set_transform(Vector2.ZERO)
	var way: Vector2 = shot.vel.normalized()
	var tint: Color = NET
	if int(shot.kind) >= 0 and int(shot.kind) < 10:
		tint = Kadro.TINT[Kadro.PAIRS[shot.kind][0] if int(shot.kind) < 6 else int(shot.kind) - 6]
	for i in 4:
		k.draw_line(at - way * (r * 0.6 + i * 9.0) + way.orthogonal() * (i % 2 * 12.0 - 6.0), at - way * (r + 16.0 + i * 11.0) + way.orthogonal() * (i % 2 * 12.0 - 6.0), Color(tint, (0.7 - 0.14 * i) * see), 3.0)
	if int(shot.kind) == 6:
		k.stamp("kl_oyuncu", 3 if k.kadro.evolved[0] else 0, at - Vector2(0, r * 0.3), r / 18.0, Color(1, 1, 1, see), shot.turn)
		return
	if int(shot.kind) == 2:
		for i in 3:
			k.draw_arc(at, 160.0 * (1.0 - fposmod(k.clock * 1.4 + i / 3.0, 1.0)), 0, TAU, 32, Color(tint, 0.35), 2.0)
	var list: Array = shot.men
	k.draw_circle(at, r * 0.8, Color(RetroUI.INK_BLACK, see))
	for i in list.size():
		var a: float = shot.turn + i * TAU / maxf(1.0, list.size())
		var far := r * (0.55 if list.size() > 1 else 0.0)
		var one: Dictionary = list[i]
		var spot := at + Vector2.from_angle(a) * far
		if one.has("kale"):
			var tip := Vector2.from_angle(shot.turn * 0.5) * 30.0
			k.rakip.body(at - tip + Vector2(0, 12), at + tip + Vector2(0, 12), -way * 18.0, 1.0, true)
		elif int(one.t) < 0:
			k.stamp("kl_sey", 1 if one.gold else 0, spot, 0.42 * float(shot.big), Color(1, 1, 1, see), a)
		else:
			k.stamp("kl_oyuncu", 18 if one.gold else (int(one.t) * 4 + (3 if k.kadro.evolved[one.t] else 2)), spot, 0.62 * minf(2.0, float(shot.big)), Color(1, 1, 1, see), a + PI * 0.5)


func _bus() -> void:
	if k.bus.is_empty():
		return
	var at: Vector2 = k.bus.at + _shake + Vector2(5.0 * sin(k.clock * 40.0) * float(k.bus.beat), -10)
	k.stamp("kl_sey", 7, at, 2.1, Color(1.0, 1.0 - 0.4 * k.bus.beat, 1.0 - 0.5 * k.bus.beat))
	for i in 4:
		k.box(Rect2(at.x - 26 + i * 14, at.y - 48, 10, 5), RetroUI.ACCENT_RED if i < int(k.bus.hp) else RetroUI.HEADER_DARK)


# ---------------------------------------------------------------- karışımlar, sonlar

func _acts() -> void:
	for act: Dictionary in k.acts:
		var t: float = act.t
		var share := clampf(t / float(act.life), 0.0, 1.0)
		var at: Vector2 = act.at + _shake
		match int(act.kind):
			1:
				k.draw_arc(at, 125.0 * share, 0, TAU, 40, Color(Kadro.TINT[2], 1.0 - share), 7.0)
				k.text(at - Vector2(0, 16), "PAT!", int(18 + 10 * share), Color(RetroUI.ACCENT_AMBER, 1.0 - share))
			5:
				k.stamp("kl_sey", 6, at - Vector2(0, 14.0 + 3.0 * absf(sin(t * 20.0))), 1.15)
				for i in int(act.got):
					k.stamp("kl_oyuncu", (i % 4) * 4 + 2, at + Vector2(-16.0 + (i % 4) * 11.0, -30.0 - (i / 4) * 14.0), 0.46, Color.WHITE, PI * 0.5)
			8:
				k.draw_rect(Rect2(0, 78, 640, 282), Color(1.0, 0.75, 0.9, 0.4 * (1.0 - share)))
				k.text(Vector2(320, 220), "AY!", int(30 + 16 * share), Color(Kadro.TINT[2], 1.0 - share))
			200:
				k.stamp("kl_sey", 5, at, 0.34, Color.WHITE, t * 18.0)
			201:
				if t >= 0.0:
					k.draw_set_transform(at, 0.0, Vector2(1.0, 0.4))
					k.draw_circle(Vector2.ZERO, 14.0 * share, Color(RetroUI.INK_BLACK, 0.4))
					k.draw_set_transform(Vector2.ZERO)
					k.stamp("kl_sey", 5, at - Vector2(0, 16.0 + 260.0 * (1.0 - share)), 0.62, Color.WHITE, 0.3 * sin(t * 20.0))
			300:
				var size := 2.4 * minf(1.0, share * 6.0) * minf(1.0, (1.0 - share) * 6.0)
				k.stamp("kl_sey", 8, Vector2(320, 170) + _shake, size)
				if share > 0.12 and share < 0.86:
					var x := lerpf(286.0, 352.0, share)
					k.stamp("kl_oyuncu", 2, Vector2(x, 164.0) + _shake, 0.6, Color.WHITE, t * 9.0)


func _finale() -> void:
	if k.finale.is_empty():
		return
	var t: float = k.finale.t
	match int(k.finale.kind):
		1:
			var x := fposmod(t, 1.5) / 1.5 * 700.0 - 30.0
			for col in 3:
				for i in 6:
					k.stamp("kl_sey", 12, Vector2(x - col * 30.0, 108.0 + i * 46.0 - 26.0 * maxf(0.0, sin(t * 9.0 - col * 0.7 + i * 0.4))) + _shake, 1.05)
			k.draw_rect(Rect2(x - 84.0, 78, 100, 282), Color(1, 1, 1, 0.1))
		2:
			# Karşıdaki kale de aynı anda kapanır.
			var close: float = pingpong(fposmod(t, 1.0) * 2.0 + 1.0, 1.0)
			var x := 346.0 + 210.0 * close + _shake.x
			for i in 9:
				var y := lerpf(130.0, 312.0, i / 8.0)
				k.draw_line(Vector2(x, y - TALL), Vector2(x + 46, y), Color(NET, 0.8), 1.5)
			for pair: Array in [[Vector2(x, 130), Vector2(x, 130 - TALL)], [Vector2(x, 312), Vector2(x, 312 - TALL)], [Vector2(x, 130 - TALL), Vector2(x, 312 - TALL)]]:
				k.draw_line(pair[0], pair[1], RetroUI.INK_BLACK, 11.0)
				k.draw_line(pair[0], pair[1], Color("ff9a9a"), 6.0)
			if close < 0.2:
				k.text(Vector2(320, 214), "ŞAK!", 34, RetroUI.ACCENT_AMBER)


# ---------------------------------------------------------------- el, gösterge, ders

## Tutarken: kalenin gideceği yön ve şutun ne olacağı.
func _aim() -> void:
	if not k.finale.is_empty():
		return
	var aim: Vector2 = k.pad.aim
	if k.card >= 0:
		k.stamp("kl_oyuncu", 22 + k.card, aim, 0.8, Color.WHITE, 0.1 * sin(k.clock * 12.0))
		return
	if k.grab < 0:
		if k.fly.is_empty():
			var near: int = 0 if aim.distance_to(k.posts[0]) < aim.distance_to(k.posts[1]) else 1
			k.draw_arc(k.posts[near] + _shake - Vector2(0, 14), 17.0 + 2.0 * sin(k.clock * 6.0), 0, TAU, 26, Color(RetroUI.ACCENT_AMBER, 0.75), 2.0)
		return
	var held: Vector2 = k.posts[k.grab] + _shake
	var pin: Vector2 = k.posts[1 - k.grab] + _shake
	if held.distance_to(pin) < 34.0:
		return
	var way: Vector2 = k.aim_way()
	var kind: int = k.mix_of(k.net)
	var tint: Color = RetroUI.TEXT_LIGHT
	if kind >= 0:
		tint = Kadro.TINT[Kadro.PAIRS[kind][0] if kind < 6 else kind - 6]
	var strong := clampf(held.distance_to(pin) / float(k.stretch()), 0.2, 1.0)
	var stop: Vector2 = (k.mid() + _shake) + way * (50.0 + 150.0 * strong)
	stop = stop.clamp(k.OWN.position, k.OWN.end)
	k.draw_dashed_line(pin, stop, Color(tint, 0.95), 5.0, 9.0)
	var out: Vector2 = k.helped(stop, way) if not k.net.is_empty() else way
	if not k.net.is_empty():
		var hits: bool = absf((stop + out * ((k.gate.x - stop.x) / maxf(0.05, out.x))).y - k.gate.y) < k.half() and out.x > 0.05
		k.draw_dashed_line(stop, stop + out * (110.0 if not hits else minf(400.0, stop.distance_to(k.gate))), Color(RetroUI.ACCENT_GREEN if hits else tint, 0.9), 3.0, 6.0)
	# File dolduysa ve ok kaleyi tutmuyorsa: eli nereye götüreceği.
	if not k.net.is_empty() and k.weight(k.net) >= int(k.need()) and absf(way.angle_to((k.gate - stop).normalized())) > 0.6:
		var spot: Vector2 = k._inside(k.posts[1 - k.grab] - (k.gate - k.posts[1 - k.grab]).normalized() * k.stretch() * 0.8) + _shake
		k.draw_circle(spot, 13.0 + 2.0 * sin(k.clock * 8.0), Color(RetroUI.ACCENT_GREEN, 0.3))
		k.draw_arc(spot, 17.0 + 2.0 * sin(k.clock * 8.0), 0, TAU, 24, RetroUI.ACCENT_GREEN, 3.0)
		k.draw_dashed_line(aim, spot, Color(RetroUI.ACCENT_GREEN, 0.7), 2.0, 6.0)
		k.text(spot + Vector2(0, 34), "BURAYA ÇEK, BIRAK", 10, RetroUI.ACCENT_GREEN)
	for side: float in [-1.0, 1.0]:
		k.draw_line(stop, stop - way.rotated(side * 0.6) * 14.0, tint, 5.0)
	if kind >= 0:
		var label_at: Vector2 = (k.mid() + _shake) - Vector2(0, 52)
		k.text(label_at, Kadro.name_of(Kadro.entry_of(kind)), 13, tint)
		if kind < 6 and not kind in k.kadro.saved:
			for g in Kadro.GLUE:
				var dot := label_at + Vector2((g - (Kadro.GLUE - 1) * 0.5) * 8.0, 7.0)
				k.draw_circle(dot, 2.3, RetroUI.INK_BLACK)
				k.draw_circle(dot, 1.5, RetroUI.ACCENT_AMBER if g < int(k.kadro.glue[kind]) else Color("5c5574"))


func _panel() -> void:
	# Tribünün önünde koyu şerit: skor, kulübe, düdük.
	k.draw_rect(Rect2(0, 22, 640, 3), RetroUI.INK_BLACK)
	var board := Rect2(8, 28, 92, 34)
	k.box(board, RetroUI.HEADER_DARK, 2.0)
	k.text(board.position + Vector2(46, 11), "BİZ       KALESİZ", 7, RetroUI.TEXT_LIGHT, true, 0)
	k.text(board.position + Vector2(46, 29), "%d - 0" % k.score_now, 17, RetroUI.ACCENT_AMBER, true, 2)
	k.text(Vector2(54, 72), "MAÇ %d %s" % [k.kadro.wins + 1, k.THEMES[k.theme()]], 8, RetroUI.TEXT_LIGHT, true, 2)
	for i: int in k.kadro.opened():
		var at := Vector2(122.0 + 30.0 * i, 42.0)
		k.stamp("kl_simge", 14 + i if k.kadro.evolved[i] else i, at, 0.62)
		k.gauge(Rect2(at + Vector2(-11, 15), Vector2(22, 4)), k.kadro.share(i), Kadro.TINT[i])
		for n: int in k.kadro.rank(i):
			k.draw_circle(at + Vector2(-7 + n * 7, 25), 2.6, RetroUI.INK_BLACK)
			k.draw_circle(at + Vector2(-7 + n * 7, 25), 1.8, RetroUI.ACCENT_AMBER)
	for i: int in k.kadro.saved.size():
		var at: Vector2 = k.SEATS[i]
		var mate: bool = k.kadro.saved.has(5 - int(k.kadro.saved[i]))
		k.box(Rect2(at - Vector2(17, 17), Vector2(34, 34)), RetroUI.ACCENT_AMBER if mate and sin(k.clock * 7.0) > 0.0 else RetroUI.HEADER_DARK, 2.0)
		if k.card != int(k.kadro.saved[i]):
			k.stamp("kl_oyuncu", 22 + int(k.kadro.saved[i]), at, 0.66)
	# File doluluğu ve düdük.
	k.stamp("kl_sey", 10, Vector2(618, 340), 0.5 + (0.05 * sin(k.clock * 6.0) if k.whistle <= 0.0 else 0.0), Color(1, 1, 1, 1.0 if k.whistle <= 0.0 else 0.4))
	k.gauge(Rect2(600, 353, 36, 4), 1.0 - k.whistle / k.whistle_time(), RetroUI.ACCENT_AMBER)
	if not k.net.is_empty() and k.finale.is_empty():
		var w: int = k.weight(k.net)
		var col: Color = RetroUI.ACCENT_GREEN if w >= k.need() else (RetroUI.ACCENT_AMBER if k.net.size() >= k.room_for() else RetroUI.TEXT_LIGHT)
		k.text(k.mid() + Vector2(0, 26), "%d/%d" % [w, k.room_for()], 11, col)
	if not k._event.is_empty():
		k.text(Vector2(320, 352), "%s  %d" % [k._event.name, ceili(k._event_left)], 11, Color(str(k._event.tint)))


## İlk ders: el direği tutar, adamların üstünden geçirir, kaleye çevirip bırakır.
func _teach() -> void:
	if k.rakip.phase != 0:
		k.rakip.hint()
		return
	if k.guided() or k.kadro.runs > 3 or not k.finale.is_empty() or k.wild():
		return
	var words := ""
	var ask: int = k.need()
	if k.grab < 0 and k.fly.is_empty() and k.net.is_empty():
		words = "DİREĞİ TUT, ADAMLARIN ÜSTÜNDEN ÇEK"
		var from: Vector2 = k.posts[0]
		var share := smoothstep(0.35, 1.5, fposmod(k.clock, 2.3))
		var path := from + Vector2(190.0 * share, -34.0 * sin(share * PI))
		k.draw_dashed_line(from, from + Vector2(190, 0), Color(RetroUI.TEXT_LIGHT, 0.8), 3.0, 8.0)
		k.draw_line(path, k.posts[1], Color(NET, 0.7), 3.0)
		k.stamp("ust_sey", 3, path + Vector2(8, 12), 0.6 if share > 0.0 else 0.75)
	elif k.grab >= 0 and k.net.size() < ask:
		words = "FİLE ÜSTÜNDEN GEÇTİĞİNİ YUTAR"
	elif k.grab >= 0:
		words = "OKU KALEYE ÇEVİR, BIRAK"
	elif k.kadro.runs >= 2:
		words = "SAĞ TIK: DÜDÜK, HERKES SANA KOŞAR"
	if words != "":
		k.text(Vector2(320, 334), words, 14)
