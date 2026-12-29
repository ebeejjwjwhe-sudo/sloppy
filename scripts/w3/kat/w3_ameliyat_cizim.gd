extends RefCounted
## ÇİFT TIK AMELİYATI'nın görünüşü: açık karın, içindeki organlar ve parçalar, kenarda yürüyen hemşireler, imleç yerine tuttuğun organ.

const Organ := preload("res://scripts/w3/kat/w3_ameliyat_organ.gd")
const SEW := Color("fff6e4")

var k: Node2D
## Kenara vuran parçanın bıraktığı titreme: {at, left}
var dents: Array[Dictionary] = []
var _halo := 0.0
var _hop := 0.0
var _hits := 0
var _kick := 0.0
var _was := 0.0
var _swing := 0.0


func tick(delta: float) -> void:
	_halo = maxf(0.0, _halo - delta)
	_hop = maxf(0.0, _hop - delta * 4.0)
	_kick = maxf(0.0, _kick - delta * 5.0)
	if int(k.shot.hits) != _hits:
		_hits = int(k.shot.hits)
		_hop = 1.0
		_halo = 1.6
	if k.power <= 0.0 and _was > 0.0:
		_kick = 1.0
	_was = k.power
	_swing = lerpf(_swing, clampf(k.drift.x / 900.0, -0.5, 0.5), minf(1.0, delta * 9.0))
	for dent in dents:
		dent.left = float(dent.left) - delta * 3.0
	dents = dents.filter(func(dent: Dictionary) -> bool: return float(dent.left) > 0.0)


func dent(where: Vector2) -> void:
	if dents.size() < 12:
		dents.append({"at": where, "left": 1.0})


func draw() -> void:
	var shake: Vector2 = k.shift()
	if k.laugh > 0.0:
		shake += Vector2(sin(k.clock * 50.0), cos(k.clock * 43.0)) * 5.0 * k.laugh
	if k.nest.on:
		k.nest.draw(shake)
	else:
		_table(shake)
	if not k.nest.busy():
		_acts(shake, false)
		_slots(shake)
		_junk(shake)
		_acts(shake, true)
		_crew(shake)
	_extras(shake)
	if k.xray >= 0.0:
		var band := Rect2(k.xray - 38.0 + shake.x, 56.0 + shake.y, 76.0, 276.0)
		k.draw_rect(band, Color("7fe3ff", 0.3 if k.in_scan() else 0.16))
		k.draw_line(Vector2(band.position.x, band.position.y), Vector2(band.position.x, band.end.y), Color("7fe3ff", 0.7), 2.0)
		k.draw_line(Vector2(band.end.x, band.position.y), Vector2(band.end.x, band.end.y), Color("7fe3ff", 0.7), 2.0)
		k.text(Vector2(k.xray + shake.x, 70.0 + shake.y), "GENİŞ ETKİ" if k.in_scan() else "BURADA KULLAN", 8, RetroUI.ACCENT_GREEN if k.in_scan() else RetroUI.TEXT_LIGHT)
	if not k.finale.is_empty():
		_finale(shake)
	_teach()
	_panel()
	_hand()


# ---------------------------------------------------------------- hasta

func _table(shake: Vector2) -> void:
	k.draw_rect(Rect2(0, 0, 640, 360), RetroUI.INK_BLACK)
	var skin: int = 6 if k.wild() else k.guest_skin
	# Yeni hasta sağdan kayarak gelir.
	var slide: float = 640.0 * k.swap * k.swap
	var place := Rect2(Vector2(slide, 22) + shake, Vector2(640, 338))
	if k.swap > 0.0:
		# Eskisi soldan çıkar, masa hiç boş kalmaz.
		var old: int = k.guest_skin if k.wild() else k.last_skin
		k.draw_texture_rect_region(W3Art.texture("am_ic"), Rect2(place.position - Vector2(640, 0), place.size), W3Art.cell("am_ic", old))
		k.stamp("am_yuz", old * 3 + 2, Vector2(slide - 595.0, 196.0) + shake)
	k.draw_texture_rect_region(W3Art.texture("am_ic"), place, W3Art.cell("am_ic", skin))
	for dent_now in dents:
		var way: Vector2 = (dent_now.at - k.MID).normalized()
		k.draw_circle(dent_now.at + shake + way * 5.0, 13.0 * float(dent_now.left), Color(1, 1, 1, 0.3 * float(dent_now.left)))
	if k.has_up("fermuar"):
		_zip(k.gate, shake)
		if k.combo("kapi"):
			_zip(k.gate + PI, shake)
	# Hastanın yüzü masanın sol başındadır.
	var mood := 0
	if k.cheer > 0.0 or k.laugh > 0.0:
		mood = 2
	elif _halo > 1.1 or not k.thief.is_empty() or not k.pads.is_empty():
		mood = 1
	var breath := 1.0 + 0.03 * sin(k.clock * 2.2)
	var hop := absf(sin(k.clock * 14.0)) * 7.0 if mood == 2 else 0.0
	k.stamp("am_yuz", skin * 3 + mood, Vector2(45.0 + slide, 196.0 - hop) + shake, 1.0 * breath, Color.WHITE, sin(k.clock * 1.4) * 0.05)


func _zip(turn: float, shake: Vector2) -> void:
	var line := PackedVector2Array()
	for i in 9:
		line.append(k.rim(turn - 0.32 + 0.08 * i, 1.03) + shake)
	k.draw_polyline(line, RetroUI.INK_BLACK, 13.0)
	k.draw_polyline(line, Color("2a1430"), 8.0)
	for dot in line:
		k.draw_rect(Rect2(dot - Vector2(2, 2), Vector2(4, 4)), RetroUI.ACCENT_AMBER)


func _slots(shake: Vector2) -> void:
	for one: Dictionary in k.slots:
		var at: Vector2 = one.at + shake + Vector2(640.0 * k.swap * k.swap, 0)
		k.draw_circle(at + Vector2(0, 3), 25.0, Color(RetroUI.INK_BLACK, 0.22))
		if int(one.what) < 0:
			# Boş yer: buraya geri konabilir.
			k.draw_arc(at, 20.0, k.clock, k.clock + TAU * 0.92, 18, Color(1, 1, 1, 0.45), 2.0)
			continue
		var beat: float = one.beat
		var near: bool = k.pad.aim.distance_to(one.at) < 28.0
		var pulse := 0.72 + 0.03 * sin(k.clock * 4.0 + at.x) + 0.16 * beat + (0.08 if near else 0.0)
		if near:
			k.draw_arc(at, 27.0, 0, TAU, 28, Color(Organ.TINT[one.what], 0.9), 3.0)
		if one.get("gift", false):
			k.draw_arc(at, 31.0 + 2.0 * sin(k.clock * 6.0), 0, TAU, 28, RetroUI.ACCENT_AMBER, 3.0)
			k.text(at + Vector2(0, 44), "KAÇAK EŞ", 9, RetroUI.ACCENT_AMBER)
		k.stamp("am_organ", int(one.what) * 3 + (2 if k.organ.evolved[one.what] else int(beat > 0.3)), at - Vector2(0, 2), pulse * (0.6 + 0.4 * k.nest.grow()), Color.WHITE, sin(k.clock * 2.0 + at.y) * 0.08)
		# Elindekine dikersen ne olur: yapmadığın karanlık görünür.
		if k.hand.size() == 1 and int(k.hand[0]) < 4 and k.swap <= 0.0:
			var kind := Organ.pair(k.hand[0], one.what)
			var known: bool = k.game.progress.dex.has("ameliyat:" + Organ.entry_of(kind))
			var tag := at + Vector2(0, -38.0 + 2.0 * sin(k.clock * 4.0 + at.x))
			k.stamp("am_simge", 4 + kind, tag, 0.42 if not near else 0.62, Color.WHITE if known else Color(0.22, 0.18, 0.34))
			if not known:
				k.text(tag + Vector2(0, 5), "?", 14, RetroUI.ACCENT_AMBER)
			elif near:
				k.text(tag + Vector2(0, -16), Organ.name_of(Organ.entry_of(kind)), 9)


func _junk(shake: Vector2) -> void:
	var list: Array = k.junk.duplicate()
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.y < b.at.y)
	for j: Dictionary in list:
		if int(j.state) == 1 and float(j.left) < 0.05:
			continue
		var size: float = 0.47 * float(j.size)
		var spot: Vector2 = j.at + shake + Vector2(640.0 * k.swap * k.swap, 0)
		k.draw_set_transform(spot + Vector2(0, 8.0 * float(j.size)), 0.0, Vector2(1.0, 0.4))
		k.draw_circle(Vector2.ZERO, clampf(11.0 - float(j.z) * 0.05, 3.0, 11.0) * float(j.size), Color(RetroUI.INK_BLACK, 0.3))
		k.draw_set_transform(Vector2.ZERO)
		var turn: float = j.turn
		var tint := Color.WHITE
		if int(j.state) == 1:
			size *= 1.0 + float(j.z) * 0.006
			tint.a = minf(1.0, float(j.left) * 4.0)
		elif int(j.state) == 2:
			# Bacaklandı: altında iki ayak, yüzü kızarmış.
			for side: float in [-5.0, 5.0]:
				k.stamp("am_sey", 7, spot + Vector2(side, 9.0), 0.32, Color.WHITE, sin(k.clock * 24.0 + side) * 0.5)
			turn = sin(k.clock * 24.0) * 0.14
			spot.y -= 5.0
			tint = Color("ffb0b8")
		else:
			tint = tint.lerp(Color("ff8f98"), minf(0.75, float(j.shy)))
			if float(j.shy) > 0.3:
				turn += sin(k.clock * 40.0) * 0.12
		if not j.seen:
			tint.a = 0.18 + 0.1 * sin(k.clock * 5.0 + j.at.x)
		if int(j.n) == 20:
			k.draw_circle(spot - Vector2(0, float(j.z)), 18.0 + 3.0 * sin(k.clock * 12.0), Color(1, 0.85, 0.3, 0.4))
		k.stamp("am_esya", int(j.n), spot - Vector2(0, float(j.z)), size, tint, turn)
		if int(j.love) == 1:
			k.stamp("am_sey", 5, spot - Vector2(0, 17.0 + 3.0 * sin(k.clock * 8.0 + j.at.x)), 0.22)
		if float(j.shy) > 0.2 and int(j.state) == 0:
			k.gauge(Rect2(spot - Vector2(8, 16), Vector2(16, 3)), minf(1.0, float(j.shy)), Organ.TINT[3])


func _crew(shake: Vector2) -> void:
	for one: Dictionary in k.crew:
		var at: Vector2 = one.at + shake
		at.y = clampf(at.y, 44.0, 336.0)
		var near: bool = k.pad.aim.distance_to(one.at) < 25.0
		k.draw_set_transform(at + Vector2(0, 17), 0.0, Vector2(1.0, 0.4))
		k.draw_circle(Vector2.ZERO, 14.0, Color(RetroUI.INK_BLACK, 0.35))
		k.draw_set_transform(Vector2.ZERO)
		if near:
			k.draw_arc(at, 25.0, 0, TAU, 28, RetroUI.ACCENT_AMBER, 3.0)
		elif k.organ.saved.has(5 - int(one.kind)):
			k.draw_arc(at, 24.0 + 2.0 * sin(k.clock * 7.0), 0, TAU, 26, Color(RetroUI.ACCENT_AMBER, 0.55 + 0.35 * sin(k.clock * 7.0)), 2.5)
		k.stamp("am_organ", 12 + int(one.kind), at - Vector2(0, absf(sin(k.clock * 7.0 + at.x * 0.02)) * 3.0 + 10.0 * float(one.beat)), 0.68 + 0.12 * float(one.beat), Color.WHITE, sin(k.clock * 7.0) * 0.1)


# ---------------------------------------------------------------- uçuşan işler

func _acts(shake: Vector2, front: bool) -> void:
	for act: Dictionary in k.acts:
		var t: float = act.t
		var share := clampf(t / float(act.life), 0.0, 1.0)
		var spot: Vector2 = act.at + shake
		match str(act.kind):
			"nefes":
				if front:
					for i in 10:
						var way := Vector2.from_angle(TAU * i / 10.0 + 0.3)
						var far := float(act.r) * (0.25 + 0.75 * sqrt(share))
						k.draw_line(spot + way * far * 0.72, spot + way * far, Color(1, 1, 1, 0.85 * (1.0 - share)), 4.0)
					k.draw_arc(spot, float(act.r) * sqrt(share), 0, TAU, 32, Color(0.85, 0.95, 1.0, 0.7 * (1.0 - share)), 3.0)
			"atis":
				if front:
					var way: Vector2 = act.way
					for i in 3:
						var from := spot + way * (24.0 + 40.0 * share + i * 13.0)
						k.draw_polyline(PackedVector2Array([from - way.rotated(0.7) * 12.0, from, from - way.rotated(-0.7) * 12.0]), Color(1, 0.95, 0.9, 1.0 - share), 4.0)
			"cek":
				if not front:
					k.draw_arc(spot, maxf(2.0, float(act.r) * (1.0 - share)), 0, TAU, 30, Color(Organ.TINT[1], 0.7), 3.0)
			"top":
				if front:
					for i in 3:
						k.draw_arc(spot - act.vel.normalized() * i * 14.0, float(act.r) * (0.95 - i * 0.2), t * 14.0 + i, t * 14.0 + i + 4.2, 22, Color(0.85, 0.95, 1.0, 0.8 - i * 0.2), 5.0 - i)
			"gaz":
				if front:
					k.stamp("am_sey", 1, spot - Vector2(0, 6.0 + 3.0 * sin(t * 6.0)), 0.75, Color(1, 1, 1, 0.8), sin(t * 4.0) * 0.12)
			"damla":
				if front:
					k.stamp("am_sey", 2, spot, 0.42, Color.WHITE, act.vel.angle() + PI * 0.5)
			"yumak":
				if front:
					k.stamp("am_sey", 4, spot, 0.65 + 0.45 * float(act.size), Color.WHITE, spot.x * 0.05)
			"hayalet":
				if front:
					k.stamp("am_organ", int(act.what) * 3 + 1, spot, 0.65, Color(0.8, 0.9, 1.0, 0.75 * minf(1.0, (1.0 - share) * 3.0)), t * 9.0)
			"hortum":
				if front:
					var grow := minf(1.0, t * 4.0) * minf(1.0, (1.0 - share) * 6.0)
					k.stamp("am_sey", 3, spot - Vector2(0, 34.0 * grow), 1.9 * grow + 0.05, Color(1, 1, 1, 0.92), sin(t * 16.0) * 0.12, int(t * 14.0) % 2 == 0)
			"carpinti":
				if front:
					var thump := 1.0 - fposmod(t, 0.42) / 0.42
					k.stamp("am_sey", 5, spot, 1.0 + 0.9 * thump * thump)
			"fesat":
				if front:
					_acid(k.MID.y + k.HALF.y - 2.0 * k.HALF.y * share, shake)
			"bakis":
				if front:
					for side: float in [-1.0, 1.0]:
						var at := Vector2(k.MID.x + side * 78.0, k.MID.y) + shake
						var open := minf(1.0, t * 6.0) * minf(1.0, (1.0 - share) * 8.0)
						k.stamp("am_organ", 10, at, 0.1 + 2.0 * open, Color(1, 1, 1, 0.85))
					k.text(k.MID + Vector2(0, -88), "BAKIYORUM", 15, RetroUI.TEXT_LIGHT)
			"isin":
				if front:
					var to: Vector2 = act.to + shake
					k.draw_line(spot, to, Color("7fbf2a"), 9.0 * (1.0 - share) + 1.0)
					k.draw_line(spot, to, Color("e8ffb0"), 3.0)
					k.stamp("am_sey", 6, to, 0.55 * (1.0 - share) + 0.1)
			"dusen":
				if front:
					k.stamp("am_organ", int(act.what) * 3 + 1, spot - Vector2(0, 250.0 * (1.0 - share) * (1.0 - share)), 0.95, Color.WHITE, t * 8.0)
			"topla":
				if not front:
					for i in 3:
						k.draw_arc(spot, maxf(3.0, 120.0 * fposmod(1.0 - share * 1.5 - i / 3.0, 1.0)), 0, TAU, 30, Color(1, 1, 1, 0.45 * (1.0 - share)), 3.0)
			"bosal":
				if not front:
					k.draw_circle(spot, 21.0 * (1.0 - share) + 3.0, RetroUI.INK_BLACK)
					for i in 3:
						k.draw_arc(spot, maxf(3.0, 90.0 * fposmod(1.0 - t * 1.6 - i / 3.0, 1.0)), t * 7.0 + i * 2.0, t * 7.0 + i * 2.0 + 3.0, 22, Color(1, 1, 1, 0.5), 3.0)


## MİDE FESADI: yeşil dalga alttan üste.
func _acid(y: float, shake: Vector2) -> void:
	var half := pow(maxf(0.0, 1.0 - pow((y - k.MID.y) / k.HALF.y, 4.0)), 0.25) * float(k.HALF.x)
	if half < 12.0:
		return
	var top := PackedVector2Array()
	for i in 25:
		var x: float = k.MID.x - half + 2.0 * half * i / 24.0
		top.append(Vector2(x, y + 5.0 * sin(x * 0.08 + k.clock * 11.0)) + shake)
	k.draw_polyline(top, Color("6fa81a"), 17.0)
	k.draw_polyline(top, Color("b8f04a"), 10.0)
	for i in 5:
		k.stamp("am_sey", 6, top[2 + i * 5] - Vector2(0, 6.0 + 5.0 * sin(k.clock * 9.0 + i)), 0.36)


# ---------------------------------------------------------------- olay ve SON

func _extras(shake: Vector2) -> void:
	if not k.pads.is_empty():
		var at: Vector2 = k.pads.at + shake
		var beat := 0.5 + 0.5 * sin(k.clock * 7.0)
		k.draw_circle(at, 34.0, Color(1, 0.35, 0.4, 0.25 + 0.2 * beat))
		k.draw_arc(at, 34.0, 0, TAU, 32, RetroUI.TEXT_LIGHT, 3.0)
		k.stamp("am_esya", 23, at, 0.8 + 0.1 * beat)
		k.text(at + Vector2(0, 48), "TIKLA  %d/3" % int(k.pads.hits), 11)
	if not k.thief.is_empty():
		var at: Vector2 = k.thief.at + shake
		var home: Vector2 = k.thief.home
		var flip: bool = home.x > k.MID.x
		k.draw_line(home, at, RetroUI.INK_BLACK, 20.0)
		k.draw_line(home, at, Color("3a3450"), 15.0)
		if int(k.thief.what) >= 0:
			k.stamp("am_organ", int(k.thief.what) * 3, at + Vector2(-10 if flip else 10, 0), 0.6)
		k.stamp("am_esya", 22, at, 0.95, Color.WHITE, sin(k.clock * 10.0) * 0.1, flip)


func _finale(shake: Vector2) -> void:
	var t: float = k.finale.t
	match int(k.finale.kind):
		0:
			var at: Vector2 = k.walker_at(t) + shake
			var step := absf(sin(t / 0.42 * PI))
			k.draw_set_transform(at + Vector2(0, 92), 0.0, Vector2(1.0, 0.3))
			k.draw_circle(Vector2.ZERO, 84.0, Color(RetroUI.INK_BLACK, 0.35))
			k.draw_set_transform(Vector2.ZERO)
			k.stamp("am_sey", 9, at - Vector2(0, 12.0 * step), 3.0, Color.WHITE, sin(t / 0.42 * PI) * 0.09)
		1:
			k.stamp("am_sey", 10, Vector2(320, 66.0 + 5.0 * sin(t * 9.0)) + shake, 1.5, Color.WHITE, sin(t * 14.0) * 0.1)
		_:
			_unzip(t, shake)


## İÇİ DIŞINA ÇIKTI: canlı fermuar karnı boydan boya açar, arkasından yıldızlı boşluk çıkar.
func _unzip(t: float, shake: Vector2) -> void:
	var share := clampf(t / 2.6, 0.0, 1.0)
	var shut := clampf((t - 3.1) / 0.5, 0.0, 1.0)
	var pull: float = lerpf(k.MID.x - k.HALF.x * 0.95, k.MID.x + k.HALF.x * 0.95, share)
	var from: float = k.MID.x - k.HALF.x * 0.95
	var top := PackedVector2Array()
	var low := PackedVector2Array()
	for i in 25:
		var part := i / 24.0
		var gap := 62.0 * sin(part * PI) * (1.0 - shut) * minf(1.0, share * 2.5) + 2.0
		var x := lerpf(from, pull, part)
		top.append(Vector2(x, k.MID.y - gap + 3.0 * sin(k.clock * 20.0 + i)) + shake)
		low.append(Vector2(x, k.MID.y + gap + 3.0 * sin(k.clock * 20.0 + i)) + shake)
	if pull - from > 12.0 and shut < 0.95:
		var hole := top.duplicate()
		for i in range(24, -1, -1):
			hole.append(low[i])
		k.draw_colored_polygon(hole, Color("2a1448"))
		for i in 14:
			var part := fposmod(i * 0.37 + t * 0.3, 1.0)
			var spot := Vector2(lerpf(from, pull, part), k.MID.y + sin(i * 2.4) * 44.0 * sin(part * PI)) + shake
			var big := 2.0 + 2.0 * absf(sin(t * 9.0 + i))
			k.draw_rect(Rect2(spot - Vector2.ONE * big * 0.5, Vector2.ONE * big), Color("ffe27a") if i % 2 == 0 else Color("ff9fc0"))
	for line: PackedVector2Array in [top, low]:
		k.draw_polyline(line, RetroUI.INK_BLACK, 9.0)
		k.draw_polyline(line, Color("ff9fb0"), 5.0)
		for i in range(0, 25, 2):
			k.draw_rect(Rect2(line[i] - Vector2(3, 3), Vector2(6, 6)), RetroUI.INK_BLACK)
			k.draw_rect(Rect2(line[i] - Vector2(2, 2), Vector2(4, 4)), RetroUI.ACCENT_AMBER)
	k.stamp("am_sey", 11, Vector2(pull, k.MID.y) + shake, 1.25, Color.WHITE, -PI * 0.5 + sin(t * 30.0) * 0.1)


# ---------------------------------------------------------------- el, öğretme, gösterge

## İmleç elindeki organdır; güçlendikçe şişer, titrer.
func _hand() -> void:
	var at: Vector2 = k.pad.aim
	var power: float = k.power
	var far: float = k.reach_of()
	if k.has_up("gidik") and k.laugh > 0.0:
		at += Vector2(randf_range(-3, 3), randf_range(-3, 3))
	for what: int in k._parts():
		if power <= 0.0:
			break
		match what:
			0:
				k.draw_arc(at, (70.0 + 52.0 * minf(1.0, power)) * far, 0, TAU, 40, Color(1, 1, 1, 0.25 + 0.3 * power), 2.0)
			1:
				for i in 3:
					k.draw_arc(at, maxf(4.0, 118.0 * far * fposmod(1.0 - k.clock * 1.5 - i / 3.0, 1.0)), 0, TAU, 32, Color(Organ.TINT[1], 0.55), 3.0)
			2:
				k.draw_arc(at, 27.0 * far, k.clock * 6.0, k.clock * 6.0 + 5.0, 24, Organ.TINT[2], 4.0)
			3:
				k.draw_circle(at, 88.0 * far, Color(0.5, 0.85, 1.0, 0.13 + 0.05 * sin(k.clock * 20.0)))
				k.draw_arc(at, 88.0 * far, 0, TAU, 40, Color(Organ.TINT[3], 0.8), 2.0)
	var big: float = (0.78 + 0.32 * power + 0.35 * _kick) * k.nest.grow()
	var jitter := sin(k.clock * 60.0) * 0.07 * power
	if k.hand.is_empty():
		k.stamp("am_sey", 0, at + Vector2(0, 6), 0.62 - 0.1 * minf(1.0, power))
	elif k.hand[0] >= 10:
		k.stamp("am_organ", 2 + k.hand[0], at, big, Color.WHITE, _swing + jitter)
	else:
		var two: bool = k.hand.size() == 2
		for i: int in k.hand.size():
			var what: int = k.hand[i]
			var off := Vector2(-15.0 + 30.0 * i, 0).rotated(_swing) * big if two else Vector2.ZERO
			k.stamp("am_organ", what * 3 + (1 if power > 0.0 or _kick > 0.3 else (2 if k.organ.evolved[what] else 0)), at + off, big * (0.86 if two else 1.0), Color.WHITE, _swing + jitter)
		if two:
			# Dikiş.
			for i in 5:
				var y := -13.0 + i * 6.5
				k.draw_line(at + Vector2(-5, y), at + Vector2(5, y + 3), RetroUI.INK_BLACK, 4.0)
				k.draw_line(at + Vector2(-5, y), at + Vector2(5, y + 3), SEW, 2.0)
	if power > 0.0:
		var tint := RetroUI.ACCENT_AMBER if power < 0.98 else Color("ff6a4a")
		k.draw_arc(at, 31.0, -PI * 0.5, -PI * 0.5 + TAU * minf(1.0, power), 28, RetroUI.INK_BLACK, 6.0)
		k.draw_arc(at, 31.0, -PI * 0.5, -PI * 0.5 + TAU * minf(1.0, power), 28, tint, 3.5)


## İlk dakikada bir el önce organa çift tıklar, sonra parçaların yanında basılı tutmayı gösterir.
func _teach() -> void:
	if k.guided() or k.organ.runs > 14 or not k.finale.is_empty() or k.swap > 0.0 or k.slots.is_empty():
		return
	var t := fposmod(k.clock, 2.4)
	if k.hand.is_empty():
		var goal: Vector2 = k.slots[0].at
		var share := clampf(t / 0.9, 0.0, 1.0)
		var press := (t > 1.0 and t < 1.12) or (t > 1.26 and t < 1.38)
		var spot := goal + Vector2(70, 60) * (1.0 - share) + Vector2(16, 20)
		if t > 1.0 and t < 1.7:
			k.draw_arc(goal, 30.0 + 26.0 * (t - 1.0), 0, TAU, 28, Color(1, 1, 1, 0.9 * (1.7 - t)), 3.0)
		k.stamp("ust_sey", 3, spot, 0.6 if press else 0.75)
		k.text(Vector2(334, 344), "AKCİĞERE ÇİFT TIKLA", 13)
	elif k.organ.runs < 8:
		k.text(Vector2(334, 344), "PARÇALARIN YANINDA BASILI TUT, HALKA DOLUNCA BIRAK", 12)
	else:
		k.text(Vector2(334, 344), "ŞİMDİ KALBE ÇİFT TIKLA: İKİSİ DİKİLİR", 12)
		for one: Dictionary in k.slots:
			if int(one.what) == 1:
				k.draw_arc(one.at, 30.0 + 4.0 * sin(k.clock * 8.0), 0, TAU, 28, RetroUI.ACCENT_AMBER, 3.0)


func _panel() -> void:
	var room := Rect2(8, 26, 104, 9)
	var left: int = k.left_inside()
	k.gauge(room, 1.0 - clampf(float(left - 2) / maxf(1.0, k._want()), 0.0, 1.0), Color("5fd86a"))
	if k.nest.on:
		k.text(room.position + Vector2(52, 8), "%d. HASTANIN İÇİ" % (k.nest.level + 1), 8, RetroUI.TEXT_LIGHT, true, 2)
	else:
		k.text(room.position + Vector2(52, 8), "HASTA %d   KALAN %d" % [k.patients + 1, maxi(0, left - 2)], 8, RetroUI.TEXT_LIGHT, true, 2)
	for i: int in k.layers:
		k.box(Rect2(room.end.x + 5 + i * 9, 27, 7, 7), Color("ff9fb0"), 1.0)
	# Dört organın seviyesi sol altta.
	for i: int in k.organ.opened():
		var at := Vector2(18.0 + 25.0 * i, 341.0)
		k.stamp("am_organ", i * 3 + (2 if k.organ.evolved[i] else 0), at - Vector2(0, 3), 0.36)
		k.gauge(Rect2(at + Vector2(-10, 8), Vector2(20, 4)), k.organ.share(i), Organ.TINT[i])
		for n: int in k.organ.rank(i):
			k.draw_circle(at + Vector2(-6 + n * 6, -16), 2.4, RetroUI.INK_BLACK)
			k.draw_circle(at + Vector2(-6 + n * 6, -16), 1.6, RetroUI.ACCENT_AMBER)
	# Elindeki karışımın hemşireye kaç dikişi kaldı.
	if k.hand.size() == 2:
		var kind := Organ.pair(k.hand[0], k.hand[1])
		var words := Organ.name_of(Organ.entry_of(kind))
		k.text(Vector2(560, 34), words, 9)
		if kind < 6 and not kind in k.organ.saved:
			k.gauge(Rect2(520, 37, 80, 5), float(k.organ.glue[kind]) / Organ.GLUE, RetroUI.ACCENT_AMBER)
			for g in Organ.GLUE:
				var dot := Vector2(560.0 + (g - (Organ.GLUE - 1) * 0.5) * 9.0, 47.0)
				k.draw_circle(dot, 2.5, RetroUI.INK_BLACK)
				k.draw_circle(dot, 1.6, RetroUI.ACCENT_AMBER if g < int(k.organ.glue[kind]) else Color("5c5574"))
	if 2 in k._parts() and k.belly > 0:
		k.text(k.pad.aim + Vector2(30, -22), "%d" % k.belly, 13, Organ.TINT[2])
	if int(k.shot.hits) > 2 and _halo > 0.0:
		k.text(Vector2(334, 58), "%d PARÇA" % int(k.shot.hits), 14 + int(5.0 * _hop), Color(RetroUI.ACCENT_AMBER, minf(1.0, _halo * 2.0)))
