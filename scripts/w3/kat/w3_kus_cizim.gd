extends "res://scripts/w3/kat/w3_basyapit_cizim.gd"
## BENSİZ OYNAYIN'ın görünüşü. Kurallar w3_kat_kus.gd ve w3_kus_olay.gd'dedir ("k", "k.guests"). Resimler tools/build_kus.py: ks_kus, ks_yan (sırası Y), ks_ofke, ks_alan.

const Kus := preload("res://scripts/w3/kat/w3_kat_kus.gd")
const Olay := preload("res://scripts/w3/kat/w3_kus_olay.gd")
const Soz := preload("res://scripts/w3/kat/w3_kus_soz.gd")
const MOOD: Array[Color] = [Color("ff4a4a"), Color("4fa4ff"), Color("a87aff")]
const JACKPOT := Color("5affa0")
const Y := {"tilki": 0, "kedi": 2, "eubar": 4, "tukenmez": 6, "araba": 8, "ucak": 9, "tank": 10, "fuze": 11, "general": 12, "kutu": 13, "kol": 15, "ruya": 16, "yumurta": 17, "civciv": 18, "tuy": 20, "yildiz": 29, "pence": 31, "kilic": 32}
const REEL: Array[int] = [30, 29, 18, 33]


func _init() -> void:
	talk_top = 96.0


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), RetroUI.INK_BLACK)


func _yan(frame: int, at: Vector2, size: float, tint := Color.WHITE, turn := 0.0, flip := false) -> void:
	_stamp("ks_yan", frame, at, size, tint, turn, flip)


func _shade(at: Vector2, wide: float, deep := 0.3) -> void:
	_paper.draw_set_transform(at, 0.0, Vector2(1.0, 0.3))
	_paper.draw_circle(Vector2.ZERO, wide, Color(RetroUI.INK_BLACK, deep))
	_paper.draw_set_transform(Vector2.ZERO)


func _draw_paper() -> void:
	_draw_roof()
	for zone in k.zones:
		_draw_area(zone)
	for foe in k.foes:
		_draw_runner(foe)
	for guest in k.guests.here:
		if guest.kind == "kutu":
			_draw_box(guest)
	_draw_rushes()
	_draw_bird()
	for guest in k.guests.here:
		if guest.kind != "kutu":
			_draw_guest(guest)
	_draw_me()
	for shot in k.shots:
		_draw_shot(shot)
	_draw_beams()
	if k.dark > 0.0:
		_draw_dark()
	for song in k.guests.songs:
		# Belli bir yükseklikte buharlaşır.
		var fade := clampf(2.6 - song.age, 0.0, 1.0)
		_words(_paper, song.at + Vector2(6.0 * sin(song.age * 4.0), 0), song.text, 9, Color(Color("ff9cf0").lerp(Color.WHITE, 1.0 - fade), fade))
	if k.move == Kus.Move.RAGE:
		_draw_rage()


func _draw_roof() -> void:
	var page := W3Art.texture("ks_alan")
	if page != null:
		_paper.draw_texture_rect_region(page, Rect2(-4, 20, 648, 342), W3Art.cell("ks_alan", k.page))
	if k.page == 1:
		for i in 34:
			var fall := fmod(_clock * 1.9 + i * 0.37, 1.0)
			var spot := Vector2(fmod(i * 97.0 + 40.0 * fall, 660.0) - 10.0, 24.0 + 330.0 * fall)
			_paper.draw_line(spot, spot + Vector2(3, 11), Color("a8dcff", 0.32), 1.0)
	elif k.page == 2:
		for i in 14:
			var rise := fmod(_clock * 0.12 + i * 0.071, 1.0)
			_paper.draw_circle(Vector2(fmod(i * 131.0, 640.0) + 10.0 * sin(_clock + i), 336.0 - 240.0 * rise), 1.5, Color("ff7a5a", 0.7 * (1.0 - rise)))
	if k.jack > 0.0:
		# Dans pisti: çatı taşları renk değiştirir.
		var step := int(_clock * 5.0)
		for x in 10:
			for y in 5:
				if (x + y + step) % 3 == 0:
					_paper.draw_rect(Rect2(x * 64, 106 + y * 46, 62, 44), Color([JACKPOT, Color("ff5ad8"), Color("ffd84a")][(x * 2 + y + step) % 3], 0.2))
	if k.wind != Vector2.ZERO and k.casting == "girdap":
		for i in 12:
			var run := fmod(_clock * 1.6 + i * 0.13, 1.0)
			var x := (run if k.wind.x > 0.0 else 1.0 - run) * 700.0 - 30.0
			_paper.draw_line(Vector2(x, 116 + i * 18), Vector2(x + 34, 116 + i * 18), Color(1, 1, 1, 0.3), 2.0)


func _draw_area(zone: Dictionary) -> void:
	var ready := clampf(zone.age / zone.warn, 0.0, 1.0)
	var hot: bool = zone.age >= zone.warn
	var spot: Vector2 = zone.at
	match zone.shape:
		"yildiz":
			var pts: PackedVector2Array = zone.pts
			var tint := JACKPOT if k.jack > 0.0 else Color("ffd84a")
			if hot:
				_paper.draw_colored_polygon(pts, Color.WHITE)
				_paper.draw_polyline(pts + PackedVector2Array([pts[0]]), tint, 6.0)
			else:
				_paper.draw_colored_polygon(pts, Color(tint, 0.14 + 0.26 * ready))
				_paper.draw_colored_polygon(Transform2D(0.0, Vector2.ONE * maxf(0.05, ready), 0.0, spot) * (Transform2D(0.0, -spot) * pts), Color(tint, 0.35))
				_paper.draw_polyline(pts + PackedVector2Array([pts[0]]), RetroUI.INK_BLACK, 4.0)
				_paper.draw_polyline(pts + PackedVector2Array([pts[0]]), tint, 2.0)
				_yan(Y.yildiz, spot, 0.3 + 0.3 * ready, Color.WHITE, 0.3 * sin(_clock * 9.0))
		"serit":
			_draw_lane(zone, ready, hot)
		_:
			var tint := RetroUI.ACCENT_RED if zone.look != "yumurta" else Color("ffd84a")
			_paper.draw_circle(spot, zone.r, Color(tint, 0.12 + 0.22 * ready))
			_paper.draw_arc(spot, zone.r, 0.0, TAU, 32, RetroUI.INK_BLACK, 3.5)
			_paper.draw_arc(spot, zone.r, -PI * 0.5, -PI * 0.5 + TAU * ready, 32, tint, 2.0)
			match zone.look:
				"yumurta":
					var from: Vector2 = zone.from
					if not hot:
						_yan(Y.yumurta, from.lerp(spot, ready) - Vector2(0, 90.0 * sin(PI * ready)), 0.42, Color.WHITE, _clock * 8.0)
				"fuze":
					if not hot:
						_yan(Y.fuze, spot - Vector2(0, 260.0 * (1.0 - ready)), 0.5, Color.WHITE, PI)
					else:
						_paper.draw_circle(spot, zone.r * 1.15, Color("ffb13c"))
						_paper.draw_circle(spot, zone.r * 0.7, Color.WHITE)
				"pence":
					_shade(spot, zone.r * (0.5 + 0.5 * ready), 0.45)
					var down := clampf((zone.age - zone.warn + 0.16) / 0.16, 0.0, 1.0)
					if down > 0.0:
						_yan(Y.pence, spot - Vector2(0, 26.0 + 250.0 * (1.0 - down)), 1.7)


func _draw_lane(zone: Dictionary, ready: float, hot: bool) -> void:
	var from: Vector2 = zone.at
	var to: Vector2 = zone.to
	var line := PackedVector2Array([from, to])
	if hot:
		_paper.draw_polyline(line, RetroUI.INK_BLACK, zone.r * 2.4)
		_paper.draw_polyline(line, Color("c8d8ff") if zone.look == "kesik" else Color("ff3a4a"), zone.r * 1.7)
		_paper.draw_polyline(line, Color.WHITE, zone.r * 0.7)
		return
	var tint := Color("8fb0ff") if zone.look == "kesik" else Color("ff3a4a")
	_paper.draw_polyline(line, Color(tint, 0.12 + 0.2 * ready), zone.r * 2.0)
	_dash(W3Cizgi.even(line, 40), Color(tint, 0.5 + 0.5 * ready), 1.6)


# ---------------------------------------------------------------- kuş

func _bird_frame() -> int:
	var base: int = k.page * 6
	if k.move == Kus.Move.LAST and k.stage > 0 or k.move == Kus.Move.DYING:
		return 20 if k.stage == 2 else 18 + int(_clock * 3.0) % 2
	if k.mode == "minik":
		return 18 + int(_clock * 6.0) % 2
	if k.move == Kus.Move.DAZE or k.guests.asleep():
		return base + 5
	if k.dancing():
		var beat := int(_clock * 5.0) % 2
		return [1, 21, 23][k.page] + beat
	if not k.rushes.is_empty():
		return base + (4 if k.rushes[0].get("gone", false) else 3)
	if k.flap > 0.0:
		return base + (2 if k.flap < 0.2 else 1)
	if not k.speech.is_empty() and int(_clock * 9.0) % 2 == 0 and k.speech.age * 34.0 < str(k.speech.text).length():
		return base + 3
	return base + [0, 1, 0, 2][int(_clock * 6.0) % 4]


func _draw_rushes() -> void:
	if k.rushes.is_empty() or not k.rushes[0].set:
		return
	var rush: Dictionary = k.rushes[0]
	var tint := JACKPOT if k.jack > 0.0 else MOOD[k.page]
	var ready := clampf(rush.age / rush.warn, 0.0, 1.0)
	if ready < 1.0:
		_paper.draw_line(rush.from, rush.to, Color(tint, 0.16 + 0.24 * ready), 34.0)
		_dash(W3Cizgi.even(PackedVector2Array([rush.from, rush.to]), 30), Color.WHITE, 2.0)
	else:
		_paper.draw_line(rush.from, k.at, Color(tint, 0.6), 26.0)
		_paper.draw_line(rush.from, k.at, Color.WHITE, 8.0)
		for i in 4:
			_stamp("ks_kus", k.page * 6 + 4, (rush.from as Vector2).lerp(k.at, i / 4.0), 0.72, Color(tint, 0.2 + 0.12 * i), 0.0, rush.to.x < rush.from.x)


func _draw_bird() -> void:
	if k.move == Kus.Move.RAGE and k.clock2 > 0.15:
		return
	var tiny: bool = k.mode == "minik" or k.move == Kus.Move.LAST and k.stage > 0 or k.move == Kus.Move.DYING
	var spot: Vector2 = k.at + Vector2(0, (4.0 if not tiny else 1.5) * sin(_clock * 4.0))
	var size := [0.86, 0.9, 1.0][k.page] as float
	if tiny:
		size = 0.62
	var tint := Color(2.4, 2.4, 2.4) if k.glint > 0.0 else Color.WHITE
	_shade(k.at + Vector2(0, 58.0 * size if not tiny else 15.0), 34.0 * size)
	if k.move == Kus.Move.TURN:
		_draw_cocoon()
		return
	if k.jack > 0.0:
		for i in 3:
			var wide := 44.0 + i * 13.0 + 5.0 * sin(_clock * 11.0 + i)
			_paper.draw_circle(spot, wide, Color(JACKPOT, 0.15))
		for i in 10:
			var angle := _clock * 3.0 + i * TAU / 10.0
			var out := 50.0 + 14.0 * sin(_clock * 9.0 + i * 2.0)
			_paper.draw_line(spot + Vector2.from_angle(angle) * out, spot + Vector2.from_angle(angle + 0.1) * (out + 16.0), JACKPOT, 3.0)
	elif k.anger > 0 and not tiny and k.move != Kus.Move.DAZE:
		for i in mini(6, k.anger) * 2:
			var rise := fmod(_clock * 1.4 + i * 0.29, 1.0)
			_paper.draw_circle(spot + Vector2(sin(i * 5.1) * 34.0, 30.0 - 74.0 * rise), 3.0 * (1.0 - rise) + 1.0, Color("ff3a2a", 0.8 * (1.0 - rise)))
	var turn := 0.06 * sin(_clock * 2.3)
	if k.guests.asleep():
		turn = 0.25 + 0.05 * sin(_clock * 2.0)
	elif k.dancing():
		turn = 0.2 * sin(_clock * 16.0)
		spot.y -= 8.0 * absf(sin(_clock * 8.0))
	_stamp("ks_kus", _bird_frame(), spot, size, tint, turn, k.me.x < k.at.x and not k.dancing())
	if k.guests.asleep():
		for i in 3:
			var rise := fmod(_clock * 0.5 + i * 0.33, 1.0)
			_words(_paper, spot + Vector2(30 + 16.0 * rise, -40.0 - 34.0 * rise), "Z", 10 + int(8.0 * rise), Color("cfe0ff", 1.0 - rise))
	elif k.move == Kus.Move.DAZE:
		_words(_paper, spot + Vector2(0, -66), "SERSEM: x1,6", 11, RetroUI.ACCENT_AMBER)
		for i in 5:
			var angle := _clock * 5.0 + i * TAU / 5.0
			_yan(Y.yildiz, spot + Vector2(cos(angle) * 26.0, -48.0 + sin(angle) * 7.0), 0.2)
	elif k.jack > 0.0 and not k.dancing():
		_words(_paper, spot + Vector2(0, -66), "ZIRH KIRIK!" if k.armor_break > 0.0 else "ZIRH: %35", 10, RetroUI.ACCENT_GREEN if k.armor_break > 0.0 else JACKPOT)
	elif k.veiled() and k.can_hurt() and k.casting != "busenin" and k.mode == "":
		_words(_paper, spot + Vector2(0, -66 if k.speech.is_empty() else 62), "DAHA GÖSTERECEKLERİ VAR", 9, RetroUI.ACCENT_AMBER)
	if k.mode == "ruya":
		_draw_dream()
	if k.casting == "busenin" and k.gift_count > 0:
		_words(_paper, spot + Vector2(0, 62), "%d / 20" % k.gift_count, 13, RetroUI.ACCENT_AMBER)
	if not k.guests.phone.is_empty():
		_paper.draw_rect(Rect2(spot + Vector2(18, -34), Vector2(12, 20)), RetroUI.INK_BLACK)
		_paper.draw_rect(Rect2(spot + Vector2(20, -32), Vector2(8, 14)), JACKPOT)


func _draw_dream() -> void:
	var spot: Vector2 = k.bubble() + Vector2(0, 2.0 * sin(_clock * 3.0))
	for i in 2:
		_paper.draw_circle(k.at + Vector2(16 + i * 7, -34 - i * 7), 3.5 + i * 1.5, RetroUI.INK_BLACK)
		_paper.draw_circle(k.at + Vector2(16 + i * 7, -34 - i * 7), 2.0 + i * 1.5, Color.WHITE)
	for pass_no in 2:
		for i in 9:
			_paper.draw_circle(spot + Vector2.from_angle(TAU * i / 9.0 + 0.15 * sin(_clock)) * 19.0, 11.0 - pass_no * 1.8, RetroUI.INK_BLACK if pass_no == 0 else Color("f4f6ff"))
	_paper.draw_circle(spot, 21.0, Color("f4f6ff"))
	_yan(Y.ruya, spot, 0.58, Color.WHITE, 0.05 * sin(_clock * 4.0))
	_paper.draw_arc(spot, 32.0 + 1.5 * sin(_clock * 7.0), 0.0, TAU, 30, Color(RetroUI.ACCENT_RED, 0.55), 1.5)


func _draw_cocoon() -> void:
	var spot: Vector2 = k.at + Vector2(randf_range(-1.5, 1.5), 0)
	var share := clampf(k.clock2 / 0.6, 0.0, 1.0)
	_paper.draw_circle(spot, 46.0 * share + 2.0, RetroUI.INK_BLACK)
	_paper.draw_circle(spot, 44.0 * share, MOOD[k.page].darkened(0.45))
	for i in 18:
		var angle := i * TAU / 18.0 + 0.1 * sin(_clock * 7.0 + i)
		_yan(Y.tuy + (k.page if i % 2 == 0 else k.page + 1), spot + Vector2.from_angle(angle) * 38.0 * share, 0.62, Color.WHITE, angle + PI * 0.5)
	for i in 2:
		var open := 5.0 + 2.0 * sin(_clock * 9.0)
		_paper.draw_circle(spot + Vector2(-11 + i * 22, -4), open + 2.0, RetroUI.INK_BLACK)
		_paper.draw_circle(spot + Vector2(-11 + i * 22, -4), open, MOOD[k.page + 1].lightened(0.4))


func _draw_beams() -> void:
	for beam in k.beams:
		var from: Vector2 = k.at + Vector2(0, -20)
		var to := from + Vector2.from_angle(beam.angle) * 720.0
		if beam.age < beam.warn:
			_dash(W3Cizgi.even(PackedVector2Array([from, to]), 50), Color("ff3a3a", 0.4 + 0.6 * beam.age / beam.warn), 2.0)
		else:
			_paper.draw_line(from, to, Color("ff3a3a", 0.45), 20.0 + 3.0 * sin(_clock * 40.0))
			_paper.draw_line(from, to, Color("ff8a6a"), 9.0)
			_paper.draw_line(from, to, Color.WHITE, 3.5)


# TUTULMA: yalnız gözler, tüyler ve sen görünürsün.
func _draw_dark() -> void:
	var dark := Color(0.03, 0.01, 0.06, 0.82 * k.dark)
	var y := 100.0
	while y < 336.0:
		var half := sqrt(maxf(0.0, 78.0 * 78.0 - (y + 3.0 - k.me.y) ** 2))
		_paper.draw_rect(Rect2(0, y, maxf(0.0, k.me.x - half), 6), dark)
		_paper.draw_rect(Rect2(k.me.x + half, y, maxf(0.0, 640.0 - k.me.x - half), 6), dark)
		y += 6.0
	for zone in k.zones:
		if zone.look != "goz" or zone.age >= zone.warn:
			continue
		var open := clampf(zone.age / 0.25, 0.05, 1.0)
		var way: Vector2 = ((zone.to as Vector2) - (zone.at as Vector2)).normalized()
		for side: float in [-1.0, 1.0]:
			var eye: Vector2 = zone.at + way * 12.0 + Vector2(side * 10.0, 0)
			_paper.draw_set_transform(eye, 0.0, Vector2(1.0, open))
			_paper.draw_circle(Vector2.ZERO, 9.0, RetroUI.INK_BLACK)
			_paper.draw_circle(Vector2.ZERO, 7.0, Color("ff2a3a"))
			_paper.draw_circle(way * 2.0, 2.5, Color("ffe0a0"))
			_paper.draw_set_transform(Vector2.ZERO)
		_dash(W3Cizgi.even(PackedVector2Array([zone.at, zone.to]), 40), Color("ff3a4a", 0.8), 1.6)


## Kaçılmaz darbe: kuş ekran boyunda büyür, gözleri kırmızı yanar.
func _draw_rage() -> void:
	var t: float = k.clock2
	var grow := ease(clampf(t / 1.55, 0.0, 1.0), 2.6)
	_paper.draw_rect(Rect2(-10, 0, 660, 370), Color(0.05, 0.0, 0.02, 0.86 * clampf(t * 3.0, 0.0, 1.0)))
	for i in 22:
		var angle := i * TAU / 22.0 + _clock * 0.3
		var far := 420.0
		_paper.draw_colored_polygon(PackedVector2Array([Vector2(320, 190) + Vector2.from_angle(angle) * 90.0, Vector2(320, 190) + Vector2.from_angle(angle - 0.05) * far, Vector2(320, 190) + Vector2.from_angle(angle + 0.05) * far]), Color(0.55, 0.0, 0.06, 0.5 * grow))
	var spot := (k.at as Vector2).lerp(Vector2(320, 190), clampf(t * 1.6, 0.0, 1.0)) + Vector2(randf_range(-5, 5), randf_range(-4, 4)) * grow
	var size := lerpf(0.3, 2.35, grow)
	if k.rage.kind == "ruya":
		_stamp("ks_ofke", k.page, spot, size)
	else:
		_stamp("ks_kus", k.page * 6 + 4, spot + Vector2(0, 30.0 * grow), size * 1.75, Color(1.0, 0.55, 0.55), 0.0, k.me.x < 320.0)
	# Gözlerinden kalan iz: önce onlar yanar.
	for side: float in [-1.0, 1.0]:
		var eye := spot + Vector2(side * 30.7 * size, -18.7 * size)
		if k.rage.kind == "ruya":
			_paper.draw_line(eye, eye + Vector2(side * 260.0 * grow, -14), Color("ff2030", 0.55), 7.0 * size)
			_paper.draw_line(eye, eye + Vector2(side * 200.0 * grow, -10), Color("ffb0a0", 0.8), 2.0 * size)
	var words: String = str(k.speech.get("text", "NE YAPTIĞINI SANIYORSUN SEN?!"))
	_paper.draw_rect(Rect2(-10, 294, 660, 36), Color(RetroUI.INK_BLACK, 0.8 * grow))
	_words(_paper, Vector2(320, 318) + Vector2(randf_range(-3, 3), randf_range(-2, 2)) * grow, words, 16 + int(6.0 * grow), Color("ff4a4a").lerp(Color.WHITE, 0.4 * absf(sin(_clock * 10.0))), true, 8)
	if k.rage.hit:
		_paper.draw_rect(Rect2(-10, 0, 660, 370), Color(1, 0.9, 0.9, clampf(1.0 - (t - 1.7) * 2.2, 0.0, 1.0)))


# ---------------------------------------------------------------- diğerleri

func _draw_shot(shot: Dictionary) -> void:
	var row: Dictionary = Kus.SHOTS[shot.kind]
	var at: Vector2 = shot.at
	var size: float = row.size * shot.big
	if shot.late > 0.0 and shot.kind == "tuy":
		_paper.draw_circle(at, 4.0, Color(1, 1, 1, 0.5))
		return
	if shot.mine:
		_paper.draw_line(at, at - (shot.vel as Vector2) * 0.07, Color(RetroUI.SHIELD_BLUE, 0.7), 6.0)
	elif shot.late > 0.0:
		at += Vector2(randf_range(-2, 2), randf_range(-2, 2))
		_paper.draw_arc(at, shot.r + 6.0, 0.0, TAU, 20, RetroUI.ACCENT_RED, 1.5)
	else:
		if shot.get("gold", false):
			_paper.draw_circle(at, shot.r + 5.0, Color("ffe85a", 0.55))
		if shot.get("gold", false) or shot.get("duel", false):
			_paper.draw_arc(at, shot.r + 5.0 + 1.5 * sin(_clock * 18.0), 0.0, TAU, 20, Color("ffe85a"), 2.6)
		else:
			match int(row.cut):
				2:
					_paper.draw_arc(at, shot.r + 3.0, 0.0, TAU, 18, Color(RetroUI.SHIELD_BLUE, 0.75), 1.8)
				1:
					_paper.draw_arc(at, shot.r + 2.0, 0.0, TAU, 14, Color(RetroUI.TEXT_LIGHT, 0.35), 1.0)
				0:
					_paper.draw_arc(at, shot.r + 3.5 + sin(_clock * 16.0), 0.0, TAU, 18, Color(RetroUI.ACCENT_RED, 0.85), 2.0)
	match int(row.frame):
		-1:
			var fly: Vector2 = shot.vel if shot.vel != Vector2.ZERO else Vector2.UP
			_yan(Y.tuy + k.page, at, size, Color.WHITE, fly.angle() + PI * 0.5 + (0.4 * sin(shot.age * 3.0 + shot.id) if shot.sway > 0.0 else 0.0))
		-2:
			_paper.draw_circle(at, 8.0 + sin(_clock * 20.0 + shot.id), RetroUI.INK_BLACK)
			_paper.draw_circle(at, 6.5, Color("ff6a2a"))
			_paper.draw_circle(at - (shot.vel as Vector2) * 0.02, 3.8, Color("ffe27a"))
		-3:
			_paper.draw_circle(at, 9.0, RetroUI.INK_BLACK)
			_paper.draw_circle(at, 7.0, Color("6a7a4a"))
			_paper.draw_circle(at - Vector2(2, 2), 2.2, Color("d8e8a8"))
		_:
			var turn := 0.0
			if shot.kind in ["video", "saksi", "klima", "tabela", "anten"]:
				turn = shot.age * (5.0 if shot.id % 2 == 0 else -5.0)
			_yan(row.frame, at, size, Color.WHITE, turn)


func _draw_runner(foe: Dictionary) -> void:
	var spot: Vector2 = foe.at
	_shade(spot + Vector2(0, 11), 11.0)
	var flip: bool = k.me.x < spot.x
	match foe.kind:
		"yumurta":
			_yan(Y.yumurta, spot, 0.42, Color.WHITE, 0.25 * sin(_clock * 26.0) * clampf(foe.age / 1.7, 0.0, 1.0))
		"civciv":
			_yan(Y.civciv, spot - Vector2(0, 3.0 * absf(sin(_clock * 14.0 + foe.id))), 0.4, Color.WHITE, 0.0, flip)
		"tilki":
			var fade := clampf((foe.life - foe.age) * 3.0, 0.0, 1.0)
			_yan(Y.tilki + int(_clock * 9.0 + foe.id) % 2, spot - Vector2(0, 2), 0.56, Color(1, 1, 1, fade), 0.0, flip)


func _draw_box(guest: Dictionary) -> void:
	var spot: Vector2 = guest.at
	_shade(spot + Vector2(0, 17), 20.0)
	var near: bool = spot.distance_to(k.me) < Olay.NEAR
	_paper.draw_arc(spot, Olay.NEAR, 0.0, TAU, 36, Color(Color("ff9cf0"), 0.9 if near else 0.4), 1.5)
	_yan(Y.kutu + int(_clock * 6.0) % 2 if guest.wound > 0.0 else Y.kutu, spot, 0.72)
	var arm := spot + Vector2(15, 4)
	_paper.draw_line(arm, arm + Vector2.from_angle(guest.angle) * 13.0, RetroUI.INK_BLACK, 5.0)
	_paper.draw_line(arm, arm + Vector2.from_angle(guest.angle) * 13.0, Color("c8c4d8"), 2.5)
	_paper.draw_circle(arm + Vector2.from_angle(guest.angle) * 13.0, 4.0, RetroUI.ACCENT_RED)
	_paper.draw_rect(Rect2(spot + Vector2(-20, 21), Vector2(40, 5)), RetroUI.INK_BLACK)
	_paper.draw_rect(Rect2(spot + Vector2(-19, 22), Vector2(38.0 * guest.wound / Olay.WIND_MOST, 3)), Color("ff9cf0"))
	if near and guest.wound < 1.0:
		var tip := spot + Vector2.from_angle(_clock * 6.0) * 34.0
		_paper.draw_circle(tip, 5.0, RetroUI.INK_BLACK)
		_paper.draw_circle(tip, 3.0, Color.WHITE)


func _draw_guest(guest: Dictionary) -> void:
	var spot: Vector2 = guest.at
	match guest.kind:
		"eubar":
			var into := clampf(minf(guest.age * 5.0, (Olay.BAIT_TIME + 0.9 - guest.age) * 5.0), 0.0, 1.0) if not guest.hit else clampf(1.0 - guest.age * 1.6, 0.0, 1.0)
			spot.x += (-70.0 if guest.left else 70.0) * (1.0 - into)
			_yan(Y.eubar + int(_clock * 7.0) % 2, spot, 1.15, Color.WHITE, 1.2 * (1.0 - into) if guest.hit else 0.08 * sin(_clock * 12.0), not guest.left)
			if guest.hit:
				return
			var words: String = str(guest.text).substr(0, int(guest.age * 26.0))
			var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
			var left := spot.x + 34.0 if guest.left else spot.x - 34.0 - wide - 12.0
			_paper.draw_rect(Rect2(left - 1.5, spot.y - 33.5, wide + 15.0, 21), RetroUI.INK_BLACK)
			_paper.draw_rect(Rect2(left, spot.y - 32, wide + 12.0, 18), RetroUI.STICKER)
			_words(_paper, Vector2(left + 6.0, spot.y - 19), words, 10, RetroUI.INK_BLACK, false, 0)
			_paper.draw_rect(Rect2(left, spot.y - 13, (wide + 12.0) * clampf(guest.age / Olay.BAIT_TIME, 0.0, 1.0), 3), RetroUI.ACCENT_RED)
			_words(_paper, spot + Vector2(0, 42), "EUBAR", 9, RetroUI.ACCENT_AMBER)
		"tukenmez":
			var going: bool = guest.age >= guest.warn
			if not going:
				var way: Vector2 = ((guest.to as Vector2) - (guest.from as Vector2)).normalized()
				var ready := clampf(guest.age / guest.warn, 0.0, 1.0)
				_paper.draw_line(guest.from, guest.from + way * 760.0, Color("3a6aff", 0.12 + 0.3 * ready), 26.0 * ready + 2.0)
				_dash(W3Cizgi.even(PackedVector2Array([guest.from, guest.from + way * 760.0]), 50), Color("9ab8ff"), 1.6)
				_yan(Y.tukenmez, spot + way * 10.0 + Vector2(randf_range(-1, 1), 0), 0.7 + 0.35 * sin(PI * ready), Color.WHITE, 0.15 * sin(_clock * 22.0))
				_words(_paper, spot + Vector2(clampf(320.0 - spot.x, -34, 34), -34), "TÜKENMEZ", 10, Color("9ab8ff"))
			else:
				_paper.draw_line(guest.from if not guest.back else k.me, spot, Color("2f5ad8", 0.6), 12.0)
				_yan(Y.tukenmez + 1, spot, 0.9, Color.WHITE, _clock * 18.0 if guest.back else 0.0)
			if guest.get("took", false):
				_yan(Y.kilic, spot + Vector2(16, -14), 0.6, Color.WHITE, 0.8)
		"araba":
			_yan(Y.araba, spot + Vector2(0, 1.5 * sin(_clock * 18.0)), 1.05)
			var bubble := spot + Vector2(24, -44)
			_paper.draw_circle(spot + Vector2(10, -24), 2.5, Color.WHITE)
			_words(_paper, bubble + Vector2(20, 0), "GTA 6 PC'YE NE ZAMAN ÇIKACAK YAA", 9, RetroUI.TEXT_LIGHT)
		"kedi":
			_shade(spot + Vector2(0, 13), 11.0)
			_yan(Y.kedi + int(guest.hit), spot - Vector2(0, 2.0 * absf(sin(_clock * 9.0))), 0.56, Color.WHITE, 0.0, guest.at.x > k.at.x)
			if guest.bite >= 0.0:
				_words(_paper, spot + Vector2(0, -20 - 14.0 * guest.bite), "HART", 12, Color("ff9cc4"))
		"ucak":
			_shade(Vector2(spot.x, 300), 60.0, 0.25)
			_yan(Y.ucak, spot + Vector2(0, 3.0 * sin(_clock * 5.0)), 1.9)
		"tank":
			_shade(spot + Vector2(0, 20), 26.0)
			_yan(Y.tank, spot + Vector2(0, 1.0 * sin(_clock * 24.0)), 0.92, Color.WHITE, 0.0, not guest.left)
			if guest.shots < 2 and guest.age > 0.8:
				_dash(W3Cizgi.even(PackedVector2Array([spot + Vector2(0, -4), Vector2(640.0 if guest.left else 0.0, spot.y - 4)]), 30), Color(RetroUI.ACCENT_RED, 0.6), 1.4)


# ---------------------------------------------------------------- sen

func _draw_me() -> void:
	if k.lost != -1.0:
		return
	var me: Vector2 = k.me
	_shade(me + Vector2(0, 13), 12.0, 0.35)
	var flip := -1.0 if k.look.x < 0.0 else 1.0
	var tint := Color(1, 1, 1, 0.45) if k.safe > 0.0 and fmod(_clock, 0.16) < 0.08 else Color.WHITE
	if not k.debuff.is_empty():
		tint = tint * Color(0.75, 1.0, 0.7)
	var frame := 4 + int(_clock * 13.0) % 6 if k.walking else int(_clock * 2.5) % 2
	var behind: bool = k.armed() and k.slash.is_empty()
	if behind:
		_yan(Y.kilic, me + Vector2(-9.0 * flip, -6), 0.5, Color.WHITE, -2.3 * flip)
	_paper.draw_set_transform(me + Vector2(0, -6), 0.0, Vector2(flip, 1.0) * W3Art.PX * 0.74)
	k.draw_disket_on(_paper, frame, tint)
	_paper.draw_set_transform(Vector2.ZERO)
	if k.pull > 0.0:
		# Kılıç ağzından çıkar.
		var out := ease(clampf(1.0 - k.pull / 1.1, 0.0, 1.0), 2.0)
		_yan(Y.kilic, me + Vector2(0, -8 - 26.0 * out), 0.55, Color.WHITE, 0.12 * sin(_clock * 40.0))
		_paper.draw_rect(Rect2(me + Vector2(-5, -5), Vector2(10, 5)), RetroUI.INK_BLACK)
	if not k.slash.is_empty():
		_draw_slash()
	if k.guard > 0.0 or k.guard_flash > 0.0:
		var hot: bool = k.guard_flash > 0.0
		_paper.draw_circle(me + Vector2(0, -4), Kus.GUARD_REACH * 0.62, Color(RetroUI.ACCENT_AMBER if hot else RetroUI.SHIELD_BLUE, 0.3))
		_paper.draw_arc(me + Vector2(0, -4), Kus.GUARD_REACH * 0.62, 0.0, TAU, 30, Color.WHITE if hot else RetroUI.SHIELD_BLUE, 3.0)
	if not k.debuff.is_empty():
		_words(_paper, me + Vector2(0, -28), Olay.DEBUFFS[k.debuff.kind], 8, Color("b8ff7a"))


func _draw_slash() -> void:
	var me: Vector2 = k.me + Vector2(0, -4)
	var far: float = k.reach_now()
	var side := -1.0 if k.slash.n == 1 else 1.0
	var half := 1.7 if k.slash.n == 2 else 1.1
	var share := clampf(k.slash.age / 0.11, 0.0, 1.0)
	var fade := clampf((0.2 - k.slash.age) / 0.09, 0.0, 1.0)
	var start: float = k.slash.angle - half * side
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in 13:
		var part := i / 12.0
		var angle := start + half * 2.0 * side * part * maxf(0.12, share)
		outer.append(me + Vector2.from_angle(angle) * far)
		inner.append(me + Vector2.from_angle(angle) * (far - 4.0 - 19.0 * sin(PI * part)))
	for i in 12:
		_paper.draw_line(outer[i], inner[i], Color(1, 1, 1, 0.55 * fade), 6.0)
	_paper.draw_polyline(outer, Color(RetroUI.INK_BLACK, fade), 5.0)
	_paper.draw_polyline(outer, Color(Color.WHITE if k.slash.n < 2 else RetroUI.ACCENT_AMBER, fade), 3.0)
	var tip: float = start + half * 2.0 * side * share
	_yan(Y.kilic, me + Vector2.from_angle(tip) * 27.0, 0.62, Color.WHITE, tip + PI * 0.5)


# ---------------------------------------------------------------- şeritler

func _draw_hud() -> void:
	_draw_top()
	_draw_tools()
	_draw_hearts()
	if k.move == Kus.Move.CAST and k.casting != "" and k.clock2 < 1.6:
		var row: Dictionary = Kus.ATTACKS[k.casting]
		_words(_hud, Vector2(320, 44), row.name, 15, Color(row.tint, clampf((1.6 - k.clock2) * 3.0, 0.0, 1.0)))
	_draw_slot()
	_draw_phone()
	var order: String = k.banner()
	if order != "" and k.move != Kus.Move.RAGE:
		var wide := BOLD.get_string_size(order, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 26.0
		_hud.draw_rect(Rect2(320 - wide * 0.5, 52, wide, 22), Color(RetroUI.INK_BLACK, 0.92))
		_hud.draw_rect(Rect2(320 - wide * 0.5, 52, 3, 22), RetroUI.ACCENT_AMBER)
		_words(_hud, Vector2(320, 67), order, 12, RetroUI.ACCENT_AMBER.lerp(Color.WHITE, 0.3 + 0.3 * sin(_clock * 6.0)), true, 0)
	elif not k.label.is_empty():
		_words(_hud, Vector2(320, 68), k.label.text, 13, Color((k.label.tint as Color).lightened(0.3), clampf(k.label.left * 4.0, 0.0, 1.0)))
	if k.move != Kus.Move.RAGE:
		_draw_speech()
	if k.pull > 0.0:
		_draw_reload()
	if _hurt > 0.0:
		for i in 4:
			_hud.draw_rect(Rect2(0, 22, 640, 338).grow(-i * 5.0), Color(RetroUI.ACCENT_RED, _hurt * (1.6 - i * 0.35)), false, 5.0)
	if k.lost != -1.0:
		_hud.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.INK_BLACK, 0.82 * clampf(k.lost * 2.0 if k.lost >= 0.0 else 1.0, 0.0, 1.0)))
		_words(_hud, Vector2(320, 172), Kus.LOST_WORDS, 24, RetroUI.ACCENT_RED)
		_words(_hud, Vector2(320, 198), "Bu formdan devam edeceksin: %s" % Kus.FORMS[k.page], 11, RetroUI.TEXT_LIGHT)


func _draw_top() -> void:
	_hud.draw_rect(Rect2(0, 0, 640, 22), RetroUI.INK_BLACK)
	_words(_hud, Vector2(8, 15), Kus.NAME, 11, RetroUI.TEXT_LIGHT, false, 0)
	var bar := Rect2(146, 4, 320, 10)
	_hud.draw_rect(bar.grow(1.5), RetroUI.CHIP)
	_hud.draw_rect(bar, RetroUI.HEADER_DARK)
	_hud.draw_rect(Rect2(bar.position, Vector2(bar.size.x * _hp_seen, 10)), RetroUI.TEXT_LIGHT)
	_hud.draw_rect(Rect2(bar.position, Vector2(bar.size.x * k.hp / k.max_hp, 10)), JACKPOT if k.jack > 0.0 else MOOD[k.page])
	var edge := 1.0
	for i in 2:
		edge -= Kus.SHARES[i]
		_hud.draw_rect(Rect2(bar.position.x + bar.size.x * edge - 1.0, 2, 2, 14), RetroUI.INK_BLACK)
	if k.veiled():
		var lock_x := bar.position.x + bar.size.x * clampf(k.hp / k.max_hp, 0.02, 0.98)
		_hud.draw_arc(Vector2(lock_x, 6.0), 3.0, PI, TAU, 10, RetroUI.ACCENT_AMBER, 1.6)
		_hud.draw_rect(Rect2(lock_x - 4.0, 6.0, 8.0, 7.0), RetroUI.INK_BLACK)
		_hud.draw_rect(Rect2(lock_x - 3.0, 7.0, 6.0, 5.0), RetroUI.ACCENT_AMBER)
	# Denge: karşıladıkça dolar, dolunca sersemler.
	_hud.draw_rect(Rect2(146, 17, 320, 3), RetroUI.HEADER_DARK)
	_hud.draw_rect(Rect2(146, 17, 320.0 * clampf(k.stagger, 0.0, 1.0), 3), RetroUI.ACCENT_AMBER)
	_words(_hud, Vector2(474, 15), "%s %d/3" % [Kus.FORMS[k.page], k.page + 1], 9, RetroUI.ACCENT_AMBER, false, 0)
	_words(_hud, Vector2(596, 15), "[%s] ÇIK" % W3Lines.key_name("w3_out"), 8, RetroUI.TEXT_DIM, false, 0)


func _draw_tools() -> void:
	_hud.draw_rect(Rect2(0, 336, 640, 24), RetroUI.INK_BLACK)
	var ready: Array[float] = [1.0 if k.armed() else 0.0, 1.0 - clampf(k._guard_wait / Kus.GUARD_WAIT, 0.0, 1.0) if k.armed() else 0.0, 1.0 - clampf(k._dash_wait / Kus.DASH_WAIT, 0.0, 1.0)]
	var names: Array[String] = ["SOL TIK  KES", "SAĞ TIK  KARŞILA", "BOŞLUK  ATIL"]
	for i in 3:
		var area := Rect2(218 + i * 100, 340, 94, 16)
		_hud.draw_rect(area, RetroUI.HEADER_DARK)
		_hud.draw_rect(Rect2(area.position, Vector2(area.size.x * ready[i], 16)), Color([RetroUI.ACCENT_RED, RetroUI.SHIELD_BLUE, RetroUI.ACCENT_GREEN][i], 0.4 if ready[i] >= 1.0 else 0.18))
		_words(_hud, area.get_center() + Vector2(0, 3), names[i] if ready[i] > 0.0 or i == 2 else "KILIÇ YOK", 8, RetroUI.TEXT_LIGHT if ready[i] >= 1.0 else RetroUI.TEXT_DIM, true, 0)
	if k.anger > 0:
		_words(_hud, Vector2(530, 352), "ÖFKE %d" % k.anger, 9, RetroUI.ACCENT_RED, false, 0)
	if k.respect > 0:
		_words(_hud, Vector2(582, 352), "SAYGI %d" % k.respect, 9, RetroUI.ACCENT_GREEN, false, 0)


func _draw_slot() -> void:
	if k.guests.slot.is_empty():
		return
	var slot: Dictionary = k.guests.slot
	var big: bool = slot.last
	var middle := Vector2(320, 150) if big else Vector2(560, 60)
	var size := 1.7 if big else 1.0
	_hud.draw_rect(Rect2(middle - Vector2(62, 27) * size, Vector2(124, 54) * size), RetroUI.INK_BLACK)
	_hud.draw_rect(Rect2(middle - Vector2(60, 25) * size, Vector2(120, 50) * size), Color("b8283c"))
	_words(_hud, middle + Vector2(0, -15.0 * size), "BIG YAHU ŞANSI", int(8 * size), RetroUI.ACCENT_AMBER, true, 0)
	var page := W3Art.texture("ks_yan")
	for i in 3:
		var place := Rect2(middle + Vector2(-54 + i * 37, -11) * size, Vector2(34, 32) * size)
		_hud.draw_rect(place, RetroUI.STICKER)
		var face: int = slot.reels[i] if k.guests.stopped(i) else (int(_clock * 18.0) + i * 2) % 4
		if page != null:
			_hud.draw_texture_rect_region(page, Rect2(place.get_center() - Vector2(14, 14) * size, Vector2(28, 28) * size), W3Art.cell("ks_yan", REEL[face]))
		if slot.told == 3 and slot.win:
			_hud.draw_rect(place, Color(JACKPOT, 0.4 + 0.4 * sin(_clock * 20.0)), false, 3.0)


func _draw_phone() -> void:
	if k.guests.phone.is_empty():
		return
	var into := clampf(minf(k.guests.phone.age * 5.0, (2.4 - k.guests.phone.age) * 5.0), 0.0, 1.0)
	var left := -190.0 + 198.0 * into
	_hud.draw_rect(Rect2(left, 28, 184, 58), RetroUI.INK_BLACK)
	_hud.draw_rect(Rect2(left + 2, 30, 180, 54), Color("3a4a2a"))
	var page := W3Art.texture("ks_yan")
	if page != null:
		_hud.draw_texture_rect_region(page, Rect2(left + 4, 31 + 1.5 * sin(_clock * 22.0), 52, 52), W3Art.cell("ks_yan", Y.general))
	_words(_hud, Vector2(left + 62, 46), "BIG YAHU", 11, RetroUI.ACCENT_AMBER, false, 0)
	_words(_hud, Vector2(left + 62, 60), "Kim almıyor oyuna?", 9, RetroUI.TEXT_LIGHT, false, 0)
	_words(_hud, Vector2(left + 62, 73), "Uçağı kaldırıyorum.", 9, RetroUI.TEXT_LIGHT, false, 0)


# Biz bir kayıt dosyasıyız: ekran geri sarar.
func _draw_reload() -> void:
	var on: float = clampf(k.pull * 3.0, 0.0, 1.0)
	for i in 20:
		var y := fmod(i * 47.0 - _clock * 900.0, 320.0)
		_hud.draw_rect(Rect2(0, 24.0 + (y if y > 0.0 else y + 320.0), 640, 2), Color("9ab8ff", 0.35 * on))
	_hud.draw_rect(Rect2(0, 22, 640, 314), Color("3a5ad8", 0.14 * on))
	_words(_hud, Vector2(320, 100), "<<  ESKİ KAYDA DÖNÜLDÜ  <<", 16, Color(RetroUI.TEXT_LIGHT, on))


## Odadaki yeri: çatı kapağına çıkan merdiven, tepesinde minik kuş.
static func draw_desk(on: CanvasItem, foot: Vector2, won: bool, clock: float) -> void:
	for side: float in [-1.0, 1.0]:
		on.draw_line(foot + Vector2(side * 12.0, 0), foot + Vector2(side * 12.0, -84), RetroUI.INK_BLACK, 7.0)
		on.draw_line(foot + Vector2(side * 12.0, 0), foot + Vector2(side * 12.0, -84), RetroUI.WOOD, 4.0)
	for i in 6:
		on.draw_line(foot + Vector2(-12, -8 - i * 14), foot + Vector2(12, -8 - i * 14), RetroUI.INK_BLACK, 5.0)
		on.draw_line(foot + Vector2(-12, -8 - i * 14), foot + Vector2(12, -8 - i * 14), RetroUI.WOOD, 2.5)
	on.draw_rect(Rect2(foot + Vector2(-34, -90), Vector2(68, 9)), RetroUI.INK_BLACK)
	on.draw_rect(Rect2(foot + Vector2(-32, -88), Vector2(64, 5)), Color("8a5a4a"))
	W3Art.stamp(on, "ks_kus", 20 if won else 18 + int(clock * 2.0) % 2, foot + Vector2(0, -114.0 - (4.0 * absf(sin(clock * 5.0)) if won else 0.0)), W3Art.PX * 0.78)
	if won:
		W3Art.stamp(on, "ks_yan", 13 + int(clock * 4.0) % 2, foot + Vector2(30, -16), W3Art.PX * 0.6)
