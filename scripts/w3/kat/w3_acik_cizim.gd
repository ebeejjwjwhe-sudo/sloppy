extends "res://scripts/w3/kat/w3_basyapit_cizim.gd"
## HEP AÇIK'ın görünüşü. Kurallar w3_kat_acik.gd'dedir ("k"). Kalp, konuşma ve yardımcılar ortaktır; masaüstü, pencereler ve görev çubuğu buradadır.

const Foe := preload("res://scripts/w3/kat/w3_kat_acik.gd")
const Islem := preload("res://scripts/w3/kat/w3_acik_islem.gd")
const MOOD: Array[Color] = [Color("7f95ff"), Color("5fd06a"), Color("ff5a7a")]
const WALL: Array[Color] = [Color("26346e"), Color("173a30"), Color("38183a")]
const WALL_LOW: Array[Color] = [Color("3a4f96"), Color("1f4f40"), Color("562446")]
const HIS: Array[Color] = [Color("5468c8"), Color("2f7a4c"), Color("a83350")]
const ANGRY := Color("e8283c")
const MINE := Color("2fae6c")
const FACE := Color("e9e2cf")
## İnen kepengin kenarı.
const SHUT := Color("0b0814")


func _init() -> void:
	talk_top = 66.0


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), RetroUI.INK_BLACK)


func _draw_paper() -> void:
	if k.move == Foe.Move.LAST or k.move == Foe.Move.DYING:
		_draw_end()
		return
	_draw_desktop()
	for w in k.wins:
		if w.late <= 0.0 and not w.mine and w.kind in ["kapat", "kapak"]:
			_draw_cover(w)
	for wave in k.waves:
		if wave.age >= 0.0:
			_draw_wave(wave)
	for w in k.wins:
		if w.late <= 0.0 and w.kind in ["tarama", "esneme", "hortum"]:
			_draw_reach(w)
	_draw_boss()
	for w in k.wins:
		if w.late <= 0.0 and not (not w.mine and w.kind in ["kapat", "kapak"]):
			_draw_win(w)
	for item in k.backs:
		if item.age >= 0.0:
			_paper.draw_rect(Rect2(item.at - Vector2(6, 5), Vector2(12, 10)), RetroUI.INK_BLACK)
			_paper.draw_rect(Rect2(item.at - Vector2(5, 4), Vector2(10, 8)), item.tint)
			_paper.draw_rect(Rect2(item.at - Vector2(5, 4), Vector2(10, 2)), Color.WHITE)
	_draw_me()
	if k.gone == "isik":
		_draw_dark()
	for zap in k.zaps:
		_draw_zap(zap)
	if not k.hover.is_empty():
		var place: Rect2 = k.area(k.hover)
		_paper.draw_rect(place.grow(3.0 + sin(_clock * 12.0)), Color.WHITE, false, 2.0)
	if k.move == Foe.Move.TURN:
		_draw_turn()
	_draw_pointer()


# ---------------------------------------------------------------- masaüstü

func _draw_desktop() -> void:
	var place: Rect2 = Foe.FIELD
	_paper.draw_rect(place, WALL[k.page])
	match k.page:
		0:
			# Gece: ay, yıldızlar, uyuyan tepeler.
			for i in 26:
				var spot := place.position + Vector2(fmod(i * 97.0, 616.0), fmod(i * 41.0, 170.0))
				_paper.draw_rect(Rect2(spot, Vector2.ONE * (1 + i % 2)), Color("cfd8ff", 0.35 + 0.35 * sin(_clock * 1.5 + i)))
			_paper.draw_circle(Vector2(560, 78), 24.0, Color("ffe9a8"))
			_paper.draw_circle(Vector2(550, 72), 21.0, WALL[0])
			for i in 5:
				_paper.draw_circle(Vector2(40 + i * 150, 366), 112.0 - 14.0 * (i % 2), Color(WALL_LOW[0], 0.8))
		1:
			# Görev yöneticisinin ızgarası ve kayan kullanım çizgisi.
			var slide := fmod(_clock * 26.0, 40.0)
			for i in 17:
				_paper.draw_line(Vector2(minf(632.0, 48.0 + i * 40.0 - slide), 26), Vector2(minf(632.0, 48.0 + i * 40.0 - slide), 312), WALL_LOW[1], 1.0)
			for i in 7:
				_paper.draw_line(Vector2(8, 60 + i * 40), Vector2(632, 60 + i * 40), WALL_LOW[1], 1.0)
			var pts := PackedVector2Array()
			for i in 63:
				var x := 8.0 + i * 10.0
				var n := x + _clock * 26.0
				pts.append(Vector2(x, 236.0 - 40.0 * absf(sin(n * 0.021)) - 52.0 * maxf(0.0, sin(n * 0.083)) * maxf(0.0, sin(n * 0.017))))
			_line(pts, Color("3fbf62", 0.4), 3.0)
		2:
			for i in 14:
				var y := place.position.y + fmod(i * 47.0 + _clock * (12.0 + i % 4 * 9.0), place.size.y - 6.0)
				_paper.draw_rect(Rect2(8.0 + fmod(i * 131.0, 420.0), y, 90.0 + 30.0 * (i % 4), 3.0 + i % 3), Color([Color("ff4f8f"), Color("6fffe8"), Color("8a2f5a")][i % 3], 0.16))
			for i in 4:
				var from := Vector2(320, 150) + Vector2.from_angle(0.5 + i * 1.6) * 60.0
				var run := PackedVector2Array([from])
				for n in 4:
					run.append(from + Vector2.from_angle(0.5 + i * 1.6 + 0.35 * sin(n * 3.0 + i)) * 62.0 * (n + 1))
				var inside := PackedVector2Array()
				for p in run:
					inside.append(p.clamp(place.position, place.end))
				_line(inside, Color(RetroUI.INK_BLACK, 0.45), 4.0)
	_draw_icons()
	if k.gone == "zemin":
		_paper.draw_rect(place, Color("a8ecff", 0.14))
		for i in 9:
			var from := place.position + Vector2(20 + i * 70, 40 + fmod(i * 83.0, 200.0))
			_paper.draw_line(from, from + Vector2(34, -12), Color.WHITE, 1.5)
	_paper.draw_rect(place, HIS[k.page], false, 2.0)


# Soldaki masaüstü simgeleri: formdan forma eksilir.
func _draw_icons() -> void:
	for i in 4 - k.page:
		var spot := Vector2(34, 62 + i * 58)
		_paper.draw_rect(Rect2(spot - Vector2(13, 12), Vector2(26, 22)), Color(RetroUI.INK_BLACK, 0.5))
		_paper.draw_rect(Rect2(spot - Vector2(11, 10), Vector2(22, 18)), Color([Color("ffc93a"), Color("e8e0ff"), Color("6fb7ff"), Color("ff7eb0")][i], 0.5))
		_words(_paper, spot + Vector2(0, 21), ["klasör", "çöp", "ben", "ben (1)"][i], 8, Color("ffffff", 0.45), true, 0)


# Göz kapağı ve kapanan bölüm: pencere değil, masaüstünün kendisi örtülür.
func _draw_cover(w: Dictionary) -> void:
	var place: Rect2 = k.area(w)
	var t: float = w.age - w.warn
	if w.kind == "kapat":
		var ready := clampf(w.age / w.warn, 0.0, 1.0)
		if t < 0.0:
			_paper.draw_rect(place, Color(ANGRY, 0.10 + 0.2 * ready))
			for i in 6:
				_paper.draw_rect(Rect2(place.position + Vector2(0, i * place.size.y / 6.0), Vector2(place.size.x, place.size.y / 6.0 * ready)), Color(SHUT, 0.55))
			_paper.draw_rect(place.grow(-2), ANGRY, false, 2.0)
			_bar(place.grow(-2), "KAPATILIYOR", ANGRY)
			_words(_paper, place.get_center() + Vector2(0, 12), str(ceili(w.warn - w.age)), 30, ANGRY.lightened(0.3))
		else:
			_paper.draw_rect(place, SHUT)
			for i in 6:
				_paper.draw_line(place.position + Vector2(0, (i + 1) * place.size.y / 6.0 - 1), place.position + Vector2(place.size.x, (i + 1) * place.size.y / 6.0 - 1), Color("2b2140"), 2.0)
			_paper.draw_rect(place.grow(-1), ANGRY, false, 3.0)
			_words(_paper, place.get_center() + Vector2(0, 5), "KAPALI", 16, Color("6a5a80"), true, 0)
		return
	var soon := t > -0.7 and t < 0.0
	if t < 0.0:
		var whole := Rect2(place.position, Vector2(place.size.x, Foe.FIELD.size.y))
		_paper.draw_rect(whole, Color(RetroUI.INK_BLACK, 0.10 + (0.22 if soon else 0.0)))
		_dash(W3Cizgi.even(PackedVector2Array([whole.position + Vector2(4, whole.size.y - 3), whole.end - Vector2(4, 3)]), 40), ANGRY, 3.0)
	_paper.draw_rect(place, RetroUI.INK_BLACK)
	_paper.draw_rect(place.grow_individual(-2, 0, -2, -5), Color("6a48b0"))
	for i in 5:
		var y := place.end.y - 22.0 - i * 26.0
		if y > place.position.y + 4.0:
			_paper.draw_line(Vector2(place.position.x + 14, y), Vector2(place.end.x - 14, y), Color("553796"), 3.0)
	_paper.draw_rect(Rect2(place.position.x + 2, place.end.y - 12, place.size.x - 4, 7), Color("8f6fd8"))
	for i in 12:
		var x := place.position.x + 14.0 + i * 25.8
		_paper.draw_line(Vector2(x, place.end.y - 4), Vector2(x + (i - 5.5) * 1.4, place.end.y + 15.0), RetroUI.INK_BLACK, 5.0)
	_bar(Rect2(place.position + Vector2(2, 2), Vector2(place.size.x - 4, 20)), "goz_kapagi (%s)" % ["sol", "sağ"][w.step], Color("8a5fe0"))


## Pencere başlığı: ad ve küçült düğmesi.
func _bar(place: Rect2, title: String, tint: Color, mine := false) -> void:
	var top := Rect2(place.position, Vector2(place.size.x, 13))
	_paper.draw_rect(top, tint)
	_paper.draw_rect(Rect2(top.position, Vector2(top.size.x, 2)), tint.lightened(0.35))
	var room := top.size.x - (6.0 if mine else 20.0)
	var size := 9
	while size > 6 and BOLD.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > room:
		size -= 1
	if BOLD.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= room:
		_words(_paper, top.position + Vector2(4, 10), title, size, Color.WHITE, false, 0)
	if not mine:
		var key := Rect2(top.end.x - 13, top.position.y + 2, 11, 9)
		_paper.draw_rect(key, FACE)
		_paper.draw_rect(Rect2(key.position + Vector2(2, 6), Vector2(7, 2)), RetroUI.INK_BLACK)


func _draw_win(w: Dictionary) -> void:
	var place: Rect2 = k.area(w)
	var t: float = w.age - w.warn
	# Açılırken noktadan büyür.
	if w.mine or w.angry:
		var come := clampf(w.age / 0.16, 0.15, 1.0)
		place = Rect2(place.get_center() - place.size * 0.5 * come, place.size * come)
	var tint: Color = MINE if w.mine else (ANGRY if w.angry else HIS[k.page])
	if w.gold:
		tint = Color("d89a1c")
	if w.mine and w.kind == "kapak":
		# Senin kapağın sütun olup iner.
		var half: float = 56.0 * w.big
		var down := clampf((t - 0.12) / 0.1, 0.0, 1.0)
		var post := Rect2(w.at.x - half, Foe.FIELD.position.y, half * 2.0, Foe.FIELD.size.y * down).intersection(Foe.FIELD)
		if down > 0.0 and post.size.x > 6.0:
			_paper.draw_rect(post, RetroUI.INK_BLACK)
			_paper.draw_rect(post.grow_individual(-3, 0, -3, -4), Color("6a48b0", 0.92))
			_paper.draw_rect(Rect2(post.position.x + 3, post.end.y - 14, post.size.x - 6, 9), MINE)
	var wobble := Vector2(randf_range(-2, 2), randf_range(-1, 1)) if w.angry and t < 0.0 else Vector2.ZERO
	if t < 0.0 and not w.mine and not w.wait:
		_paper.draw_rect(Rect2(w.goal - place.size * 0.5, place.size), Color(tint.lightened(0.3), 0.8), false, 1.5)
	place.position += wobble
	_paper.draw_rect(Rect2(place.position + Vector2(5, 6), place.size), Color(RetroUI.INK_BLACK, 0.35))
	_paper.draw_rect(place.grow(2.5), RetroUI.INK_BLACK)
	_paper.draw_rect(place, tint)
	var body := Rect2(place.position + Vector2(2, 14), place.size - Vector2(4, 16))
	if body.size.y > 2.0:
		_paper.draw_rect(body, Color("141024") if w.kind == "koruyucu" else FACE.lerp(tint, 0.18))
		var scale_by := minf(body.size.x, body.size.y) / 64.0
		var lean := 0.0
		if w.kind == "hortum":
			lean = _clock * 9.0
		elif w.kind in ["yastik", "mini", "yalvar"]:
			lean = 0.12 * sin(_clock * 8.0 + w.id)
		elif w.fast and t > 0.0:
			lean = 0.2 * sin(_clock * 40.0)
		_stamp("acik_esya", Islem.frame(w.kind), body.get_center(), scale_by, Color.WHITE, lean, not w.mine and w.kind in ["yumruk", "sonlandir"] and w.vel.x < 0.0)
	_bar(Rect2(place.position + Vector2(1, 1), Vector2(place.size.x - 2, 13)), Islem.WINDOWS[w.kind].title, tint, w.mine)
	if w.angry and w.grow > 1.05:
		_words(_paper, Vector2(place.get_center().x, place.end.y + 11), "%%%d" % int(w.grow * 100.0), 10, ANGRY.lightened(0.35))
	if w.kind == "sonlandir" and not w.mine and t > -0.6 and w.step >= 0:
		_dash(W3Cizgi.even(PackedVector2Array([w.at, k.slot_area(clampi(w.step, 0, 1)).get_center()]), 26), ANGRY, 2.0)
	if w.kind == "kilit" and not w.mine:
		_dash(W3Cizgi.even(PackedVector2Array([w.at, k.slot_area(w.step).get_center()]), 26), RetroUI.ACCENT_AMBER, 2.0)
	if w.kind == "yumruk" and not w.mine and t < 0.0 and t > -0.5 and not w.wait:
		_dash(W3Cizgi.even(PackedVector2Array([w.at, w.at + (k.me - w.at).normalized() * 150.0]), 20), ANGRY, 2.0)


# Pencerenin eli uzadığı yer: tarayıcının ışını, esnemenin çekişi, hortum.
func _draw_reach(w: Dictionary) -> void:
	var t: float = w.age - w.warn
	var place: Rect2 = Foe.FIELD
	match w.kind:
		"tarama":
			var wide: float = 12.0 * w.big if w.mine else 11.0 + 3.0 * w.grow
			var top: float = place.position.y if w.mine else w.at.y + 20.0
			var tint := MINE.lightened(0.3) if w.mine else Color("9dff6a")
			if t < 0.0:
				_dash(W3Cizgi.even(PackedVector2Array([Vector2(w.at.x, top), Vector2(w.at.x, place.end.y)]), 26), tint, 2.0)
				return
			var rows: Array[Rect2] = [Rect2(w.at.x - wide, top, wide * 2.0, place.end.y - top)]
			if not w.mine:
				rows = [Rect2(w.at.x - wide, top, wide * 2.0, maxf(0.0, w.hole - 42.0 - top)), Rect2(w.at.x - wide, w.hole + 42.0, wide * 2.0, maxf(0.0, place.end.y - w.hole - 42.0))]
			for row in rows:
				if row.size.y <= 0.0:
					continue
				_paper.draw_rect(row.grow_individual(4, 0, 4, 0), Color(tint, 0.25))
				_paper.draw_rect(row, Color(tint, 0.7 + 0.2 * sin(_clock * 30.0)))
				_paper.draw_rect(Rect2(row.position.x + wide - 2, row.position.y, 4, row.size.y), Color.WHITE)
		"esneme":
			if t < 0.0:
				return
			var far: float = 96.0 * w.big if w.mine else 230.0
			for i in 4:
				var part := fposmod(1.0 - fmod(_clock * 1.1 + i * 0.25, 1.0), 1.0)
				_paper.draw_arc(w.at, 30.0 + far * part, 0, TAU, 40, Color(MINE.lightened(0.4) if w.mine else Color("c79aff"), 0.5 * (1.0 - part)), 3.0)
		"hortum":
			for i in 6:
				var r: float = (24.0 + 13.0 * i) * w.big
				var from := _clock * (7.0 - i) + i
				_paper.draw_arc(w.at, r, from, from + 2.6, 18, Color(MINE.lightened(0.4) if w.mine else Color("6fffe8"), 0.75 - 0.1 * i), 3.0)


func _draw_wave(wave: Dictionary) -> void:
	var place: Rect2 = Foe.FIELD
	match wave.kind:
		"duvar":
			for i in 3:
				var x: float = wave.x - wave.way * i * 7.0
				if x < place.position.x or x > place.end.x:
					continue
				for side: Array in [[place.position.y, wave.gap - wave.half], [wave.gap + wave.half, place.end.y]]:
					var pts := PackedVector2Array()
					var steps := maxi(2, int((side[1] - side[0]) / 9.0))
					for n in steps + 1:
						var y := lerpf(side[0], side[1], float(n) / steps)
						pts.append(Vector2(clampf(x + 4.0 * sin(y * 0.16 + _clock * 12.0), place.position.x, place.end.x), y))
					if i == 0:
						_line(pts, RetroUI.INK_BLACK, 9.0)
					_line(pts, Color("6fffe8", 1.0 - 0.36 * i), 5.0 - i)
			_words(_paper, Vector2(wave.x, wave.gap + 4.0), ">" if wave.way > 0.0 else "<", 12, Color("6fffe8", 0.5), true, 0)
		"halka":
			var tint: Color = Color("ffe85a") if wave.zap else (MINE.lightened(0.4) if wave.mine else Color("6fffe8"))
			var pts := PackedVector2Array()
			for i in 97:
				var angle := TAU * i / 96.0
				var open: bool = (wave.gaps as Array).any(func(gap: float) -> bool: return absf(angle_difference(gap, angle)) < wave.half)
				var spot: Vector2 = wave.at + Vector2.from_angle(angle) * (wave.r + ((5.0 if i % 2 == 0 else -5.0) if wave.zap else 0.0))
				if open or not place.has_point(spot):
					_line(pts, RetroUI.INK_BLACK, 8.0)
					_line(pts, tint, 4.0)
					pts = PackedVector2Array()
				else:
					pts.append(spot)
			_line(pts, RetroUI.INK_BLACK, 8.0)
			_line(pts, tint, 4.0)
		"sutun":
			var post: Rect2 = wave.area
			var tint: Color = MINE if wave.mine else ANGRY
			if wave.age < wave.warn:
				var ready := clampf(wave.age / wave.warn, 0.0, 1.0)
				_paper.draw_rect(post, Color(tint, 0.10 + 0.2 * ready))
				_paper.draw_rect(post, Color(tint.lightened(0.2), 0.9), false, 1.5)
				_paper.draw_rect(Rect2(post.position.x, post.end.y - 12.0 * ready - 3.0, post.size.x, 12.0 * ready + 3.0), tint)
				return
			var up := clampf((wave.age - wave.warn) / 0.07, 0.0, 1.0)
			var bar := Rect2(post.position.x, post.end.y - post.size.y * up, post.size.x, post.size.y * up)
			_paper.draw_rect(bar.grow_individual(2, 2, 2, 0), RetroUI.INK_BLACK)
			_paper.draw_rect(bar, tint)
			for i in int(bar.size.y / 14.0):
				_paper.draw_rect(Rect2(bar.position.x + 3, bar.end.y - 12 - i * 14, bar.size.x - 6, 9), tint.lightened(0.25 + 0.03 * i))


func _draw_zap(zap: Dictionary) -> void:
	if zap.soft:
		_paper.draw_line(zap.a, zap.b, Color("cfe6ff", zap.left * 4.0), 6.0)
		for i in 5:
			var spot: Vector2 = (zap.a as Vector2).lerp(zap.b, i / 5.0)
			_paper.draw_rect(Rect2(spot - Vector2(14 - i * 2, 10 - i * 1.5), Vector2(28 - i * 4, 20 - i * 3)), Color("ffffff", zap.left * 4.0), false, 2.0)
		return
	var pts := PackedVector2Array()
	for i in 10:
		pts.append((zap.a as Vector2).lerp(zap.b, i / 9.0) + (Vector2(randf_range(-9, 9), randf_range(-9, 9)) if i > 0 and i < 9 else Vector2.ZERO))
	_line(pts, RetroUI.INK_BLACK, 9.0)
	_line(pts, Color("ffe85a"), 5.0)
	_line(pts, Color.WHITE, 2.0)


# ---------------------------------------------------------------- Boss ve Disket

func _boss_frame() -> int:
	var form: int = k.page * 5
	if k.move in [Foe.Move.DAZE, Foe.Move.TURN] or k.frozen > 0.0:
		return form + 4
	if k.move == Foe.Move.CAST and k.clock2 < 0.9:
		return form + 3
	if not k.speech.is_empty() and k.speech.age * 34.0 < str(k.speech.text).length():
		return form + 2 if int(_clock * 9.0) % 2 == 0 else form
	return form + int(_clock * (1.2 if k.page == 0 else 3.0)) % 2


func _draw_boss() -> void:
	var spot: Vector2 = k.at + Vector2(0, 4.0 * sin(_clock * (1.6 if k.page == 0 else 3.4)))
	var size := [1.0, 1.04, 1.02][k.page] as float
	var tint := Color(2.2, 2.2, 2.2) if k.glint > 0.0 else Color.WHITE
	if k.move == Foe.Move.TURN or k.page == 2:
		spot += Vector2(randf_range(-1.5, 1.5), randf_range(-1, 1))
	_paper.draw_set_transform(k.at + Vector2(0, 66.0), 0.0, Vector2(1.0, 0.22))
	_paper.draw_circle(Vector2.ZERO, 44.0, Color(RetroUI.INK_BLACK, 0.3))
	_paper.draw_set_transform(Vector2.ZERO)
	if k.page == 2 and k.move != Foe.Move.TURN:
		_draw_pieces()
		for i in 2:
			_stamp("acik_boss", _boss_frame(), spot + Vector2(randf_range(3.0, 7.0) * (1.0 if i == 0 else -1.0), 0), size, Color([Color("6fffe8"), Color("ff4f6a")][i], 0.35))
	var warn: float = k.stare_warn()
	if warn > 0.0:
		spot.x += randf_range(-2.5, 2.5) * warn
	_stamp("acik_boss", _boss_frame(), spot, size, tint, 0.03 * sin(_clock * 1.9))
	if warn > 0.0:
		var dir := 1.0 if k.at.x < 320.0 else -1.0
		_paper.draw_arc(spot, 52.0 + 6.0 * (1.0 - warn), 0.0, TAU, 28, Color(RetroUI.ACCENT_AMBER, 0.55 + 0.4 * warn), 2.5)
		_words(_paper, spot + Vector2(dir * 56.0, -8), ">>" if dir > 0.0 else "<<", 14, RetroUI.ACCENT_AMBER)
	if k.page == 0 and k.move != Foe.Move.TURN:
		for i in 3:
			var rise := fmod(_clock * 0.5 + i * 0.33, 1.0)
			_words(_paper, spot + Vector2(46 + 16.0 * rise, -40.0 - 34.0 * rise), "Z", 10 + int(8.0 * rise), Color("cfe0ff", 1.0 - rise))
	if k.frozen > 0.0:
		for i in 2:
			_paper.draw_line(spot + Vector2(-56, -30 + i * 44), spot + Vector2(56, -10 + i * 44), RetroUI.INK_BLACK, 9.0)
			_paper.draw_line(spot + Vector2(-56, -30 + i * 44), spot + Vector2(56, -10 + i * 44), Color("ffc93a"), 5.0)
	if k.move == Foe.Move.DAZE or k.frozen > 0.0:
		_words(_paper, spot + Vector2(0, -76), "YANIT VERMİYOR: x1,7", 11, RetroUI.ACCENT_AMBER)
		for i in 8:
			var angle := _clock * 6.0 + i * TAU / 8.0
			_paper.draw_circle(spot + Vector2(cos(angle) * 14.0, -96.0 + sin(angle) * 9.0), 1.0 + 0.35 * i, Color("cfe0ff"))


# KAPATILIYOR: gövdesinden kopan iki parça, ayrı pencerelerde döner.
func _draw_pieces() -> void:
	var page := W3Art.texture("acik_boss")
	if page == null:
		return
	var from := W3Art.cell("acik_boss", _boss_frame())
	var list: PackedVector2Array = k.parts()
	for i in range(1, list.size()):
		var spot := list[i]
		_paper.draw_line(k.at, spot, RetroUI.INK_BLACK, 5.0)
		_paper.draw_line(k.at, spot, [Color("e8434f"), Color("58a8ff")][i - 1], 2.0)
		var place := Rect2(spot - Vector2(27, 24), Vector2(54, 48))
		_paper.draw_rect(place.grow(2.5), RetroUI.INK_BLACK)
		_paper.draw_rect(place, HIS[2])
		var cut := Rect2(from.position + ([Vector2(42, 62), Vector2(102, 62)][i - 1] as Vector2), Vector2(56, 52))
		_paper.draw_texture_rect_region(page, Rect2(place.position + Vector2(2, 13), Vector2(50, 33)), cut)
		_bar(Rect2(place.position + Vector2(1, 1), Vector2(52, 12)), "ben (%d)" % (i + 1), HIS[2], true)
	if k.spread() < 45.0:
		_words(_paper, k.at + Vector2(0, 84), "PARÇALARI BİR ARADA!", 10, RetroUI.ACCENT_AMBER)


func _draw_me() -> void:
	if k.lost != -1.0:
		return
	var me: Vector2 = k.me
	_paper.draw_set_transform(me + Vector2(0, 13), 0.0, Vector2(1.0, 0.3))
	_paper.draw_circle(Vector2.ZERO, 12.0, Color(RetroUI.INK_BLACK, 0.35))
	_paper.draw_set_transform(Vector2.ZERO)
	var tint := Color(1, 1, 1, 0.45) if k.safe > 0.0 and fmod(_clock, 0.16) < 0.08 else Color.WHITE
	var frame := 4 + int(_clock * 13.0) % 6 if k.walking else int(_clock * 2.5) % 2
	_paper.draw_set_transform(me + Vector2(0, -6), 0.0, Vector2(-1.0 if k.look.x < 0.0 else 1.0, 1.0) * W3Art.PX * 0.74)
	k.draw_disket_on(_paper, frame, tint)
	_paper.draw_set_transform(Vector2.ZERO)


# IŞIK KAPANDI: Disket'in çevresi ve pencere çerçeveleri görünür.
func _draw_dark() -> void:
	var on: float = clampf(minf(k.gone_left, 6.0 - k.gone_left) * 3.0, 0.0, 1.0)
	var place: Rect2 = Foe.FIELD
	var dark := Color(SHUT, 0.86 * on)
	var hole := 82.0
	# Delikli karanlık: satır satır, dairenin dışı.
	var step := 6.0
	var y := place.position.y
	while y < place.end.y:
		var tall := minf(step, place.end.y - y)
		var off := absf(y + tall * 0.5 - k.me.y)
		var half := sqrt(maxf(0.0, hole * hole - off * off))
		var left := clampf(k.me.x - half, place.position.x, place.end.x)
		var right := clampf(k.me.x + half, place.position.x, place.end.x)
		if left > place.position.x:
			_paper.draw_rect(Rect2(place.position.x, y, left - place.position.x, tall), dark)
		if right < place.end.x:
			_paper.draw_rect(Rect2(right, y, place.end.x - right, tall), dark)
		y += step
	for w in k.wins:
		if w.late <= 0.0:
			var box: Rect2 = k.area(w)
			var kin: Dictionary = Islem.AILE[Islem.family(w.kind)]
			var tint: Color = MINE if w.mine else (kin.tint as Color)
			_paper.draw_rect(box, Color(tint.lightened(0.25), 0.85 * on), false, 2.0)
			_paper.draw_rect(Rect2(box.position, Vector2(box.size.x, minf(11.0, box.size.y))), Color(tint, 0.32 * on))
			_stamp("acik_esya", Islem.frame(w.kind), w.at + Vector2(0, 4), 0.55 * float(w.big), Color(tint.lightened(0.4), 0.55 * on))
	for wave in k.waves:
		if wave.age >= 0.0:
			_draw_wave(wave)
	for side: float in [-1.0, 1.0]:
		_paper.draw_circle(k.at + Vector2(side * 20.0, -4), 7.0, Color(Color.WHITE, on))
		_paper.draw_circle(k.at + Vector2(side * 20.0, -2), 3.0, Color(RetroUI.INK_BLACK, on))


func _draw_pointer() -> void:
	var tip: Vector2 = k.pad.aim
	var ready: int = k.next_slot() if not k.calm() else -1
	if ready >= 0 and Foe.FIELD.has_point(tip) and k.lesson != 2:
		# Nerede, hangi boyda açılacağı.
		var item: Dictionary = k.slots[ready]
		var size: Vector2 = Islem.WINDOWS[item.kind].size * (1.0 + 0.4 * (item.grow - 1.0))
		_paper.draw_rect(Rect2(tip - size * 0.5, size), Color(MINE.lightened(0.4), 0.55 if k.hover.is_empty() else 0.25), false, 1.5)
		_stamp("acik_esya", Islem.frame(item.kind), tip + Vector2(20, 18), 0.4, Color(1, 1, 1, 0.9))
	if k.drag >= 0 and not k.slots[k.drag].is_empty():
		_stamp("acik_esya", Islem.frame(k.slots[k.drag].kind), tip, 0.9, Color(1, 1, 1, 0.75))
	_paper.draw_arc(tip, 11.0, 0, TAU, 22, RetroUI.INK_BLACK, 4.0)
	_paper.draw_arc(tip, 11.0, 0, TAU, 22, Color.WHITE if k.hover.is_empty() else Color("ffe85a"), 2.0)


# ---------------------------------------------------------------- form arası ve son

func _draw_turn() -> void:
	var place: Rect2 = Foe.FIELD
	if k.page == 0:
		# Uyuyan ekran: karanlık, sallandıkça aydınlanır.
		_paper.draw_rect(place, Color(SHUT, 0.8 * (1.0 - k.shake)))
		_stamp("acik_boss", 17 if k.shake < 0.7 else 4, k.at + Vector2(randf_range(-6, 6), randf_range(-3, 3)) * k.shake, 1.0)
		for i in 3:
			var rise := fmod(_clock * 0.4 + i * 0.33, 1.0)
			_words(_paper, k.at + Vector2(52 + 26.0 * rise, -44.0 - 50.0 * rise), "Z", 14 + int(14.0 * rise), Color("cfe0ff", (1.0 - rise) * (1.0 - k.shake)))
		var bar := Rect2(220, 236, 200, 12)
		_paper.draw_rect(bar.grow(2), RetroUI.INK_BLACK)
		_paper.draw_rect(bar, RetroUI.HEADER_DARK)
		_paper.draw_rect(Rect2(bar.position, Vector2(bar.size.x * minf(1.0, k.shake), 12)), RetroUI.ACCENT_GREEN)
		return
	for i in k.cracks:
		var from: Vector2 = k.at + Vector2(-30 + i * 32, -20 + i * 14)
		for n in 5:
			_paper.draw_line(from, from + Vector2.from_angle(n * 1.3 + i) * (16.0 + 7.0 * n), RetroUI.INK_BLACK, 3.0)
			_paper.draw_line(from, from + Vector2.from_angle(n * 1.3 + i) * (14.0 + 7.0 * n), Color("6fffe8"), 1.5)
	var key: Rect2 = k.kill_area()
	var hot: bool = key.has_point(k.pad.aim)
	_paper.draw_rect(Rect2(key.position + Vector2(-10, -28), key.size + Vector2(20, 38)).grow(2.5), RetroUI.INK_BLACK)
	_paper.draw_rect(Rect2(key.position + Vector2(-10, -28), key.size + Vector2(20, 38)), FACE)
	_bar(Rect2(key.position + Vector2(-10, -28), Vector2(key.size.x + 20, 13)), "HEP AÇIK yanıt vermiyor", HIS[1], true)
	_paper.draw_rect(key.grow(1.5), RetroUI.INK_BLACK)
	_paper.draw_rect(key, ANGRY.lightened(0.25 if hot else 0.08 * sin(_clock * 9.0) + 0.08))
	_words(_paper, key.get_center() + Vector2(0, 5), "SONLANDIR", 13, Color.WHITE)


# Masaüstü çubuğa sığar; ortada yalnız düğme kalır.
func _draw_end() -> void:
	var place: Rect2 = Foe.FIELD
	_paper.draw_rect(place, SHUT)
	var spot: Vector2 = Foe.BUTTON
	if k.move == Foe.Move.LAST and k.stage == 0 and k.clock2 < 1.5:
		# Masaüstü, içindekilerle birlikte küçülür.
		var part := ease(clampf(k.clock2 / 1.4, 0.0, 1.0), 2.4)
		var goes: Vector2 = Vector2(516, 338)
		var size := place.size * (1.0 - part)
		var shot := Rect2(place.get_center().lerp(goes, part) - size * 0.5, size)
		_paper.draw_rect(shot.grow(2), RetroUI.INK_BLACK)
		_paper.draw_rect(shot, WALL[2])
		_paper.draw_rect(Rect2(shot.position, Vector2(shot.size.x, minf(14.0, shot.size.y))), HIS[2])
		if part < 0.96:
			_stamp("acik_boss", 11, shot.get_center(), 1.0 - part)
	for i in 5:
		_paper.draw_arc(spot + Vector2(0, 8), 96.0 + i * 34.0 + 6.0 * sin(_clock * 1.4), 0, TAU, 56, Color(ANGRY if k.stage < 3 else MINE, 0.20 - 0.035 * i), 6.0)
	var pressed: bool = k.move == Foe.Move.DYING or k.stage == 3 and k.at == spot
	var come := clampf((k.clock2 - 0.9) * 2.0, 0.0, 1.0) if k.move == Foe.Move.LAST and k.stage == 0 else 1.0
	var behind: bool = k.stage == 1 and k.clock2 < 0.9
	if behind:
		_stamp("acik_boss", 13, k.at, 1.0)
	if come > 0.0:
		_stamp("acik_boss", 16 if pressed else 15, spot + Vector2(0, 6), 1.25 * come + (0.03 * sin(_clock * 5.0) if not pressed else 0.0))
	if k.move == Foe.Move.LAST:
		if k.stage == 1 and not behind:
			_stamp("acik_boss", 13 if int(_clock * 8.0) % 2 == 0 else 12, k.at + Vector2(randf_range(-2, 2), 0), 1.12)
		elif k.stage == 3:
			var fall := clampf(k.clock2 / 0.55, 0.0, 1.0)
			_stamp("acik_boss", 14, spot + Vector2(0, -190.0 * (1.0 - fall * fall) - 30.0), 1.35)
	_draw_me()
	for zap in k.zaps:
		_draw_zap(zap)
	if k.move == Foe.Move.DYING:
		_draw_off()
		return
	_draw_pointer()


# Tüplü ekranın kapanışı: görüntü çizgiye, çizgi noktaya iner; sonra uyuyan yüzü.
func _draw_off() -> void:
	var place: Rect2 = Foe.FIELD
	var t: float = k.clock2
	var shut := clampf((t - 0.7) / 0.35, 0.0, 1.0)
	var half := place.size.y * 0.5 * shut
	_paper.draw_rect(Rect2(place.position, Vector2(place.size.x, half)), RetroUI.INK_BLACK)
	_paper.draw_rect(Rect2(place.position.x, place.end.y - half, place.size.x, half), RetroUI.INK_BLACK)
	if shut >= 1.0 and t < 1.7:
		var wide := place.size.x * (1.0 - clampf((t - 1.05) / 0.45, 0.0, 1.0))
		_paper.draw_rect(Rect2(place.get_center() - Vector2(wide * 0.5 + 2, 2), Vector2(wide + 4, 4)), Color.WHITE)
	elif t >= 1.7:
		var come := clampf((t - 1.7) * 1.2, 0.0, 1.0)
		_stamp("acik_boss", 17, Vector2(320, 160), 1.3, Color(1, 1, 1, come))
		_words(_paper, Vector2(320, 272), "KAPATILDI. İLK KEZ.", 16, Color(RetroUI.ACCENT_AMBER, come))


## Odadaki masa: açık kalmış ekran; yenilince uyuyan hali.
static func draw_desk(on: CanvasItem, foot: Vector2, won: bool, clock: float) -> void:
	on.draw_rect(Rect2(foot + Vector2(-46, -32), Vector2(92, 9)), RetroUI.INK_BLACK)
	on.draw_rect(Rect2(foot + Vector2(-44, -30), Vector2(88, 5)), RetroUI.WOOD)
	for side: float in [-1.0, 1.0]:
		on.draw_rect(Rect2(foot + Vector2(side * 36.0 - 4.0, -24), Vector2(8, 24)), RetroUI.INK_BLACK)
		on.draw_rect(Rect2(foot + Vector2(side * 36.0 - 2.0, -24), Vector2(4, 24)), RetroUI.WOOD)
	if not won:
		on.draw_circle(foot + Vector2(0, -66), 48.0 + 2.0 * sin(clock * 3.0), Color("7f95ff", 0.16))
	W3Art.stamp(on, "acik_boss", 17 if won else [0, 1, 0, 2][int(clock * 1.6) % 4], foot + Vector2(0, -72.0), W3Art.PX * 0.68)
	for i in 3 if won else 0:
		var rise := fmod(clock * 0.4 + i * 0.33, 1.0)
		on.draw_string(BOLD, (foot + Vector2(36 + 14.0 * rise, -92.0 - 24.0 * rise)).round(), "Z", HORIZONTAL_ALIGNMENT_LEFT, -1, 9 + int(6.0 * rise), Color("cfe0ff", 1.0 - rise))


# ---------------------------------------------------------------- şeritler

func _draw_hud() -> void:
	_draw_top()
	_draw_taskbar()
	_draw_hearts()
	if k.snap_fx > 0.0:
		var sf := clampf(k.snap_fx / 0.45, 0.0, 1.0)
		_hud.draw_rect(Rect2(0, 24, 320.0 * (1.0 - sf * 0.6), 290), Color(RetroUI.SHIELD_BLUE, 0.7 * sf), false, 4.0)
		_hud.draw_rect(Rect2(640.0 - 320.0 * (1.0 - sf * 0.6), 24, 320.0 * (1.0 - sf * 0.6), 290), Color(RetroUI.SHIELD_BLUE, 0.7 * sf), false, 4.0)
		_words(_hud, Vector2(320, 266), "BÖLÜNMÜŞ EKRAN: SNAP!", 16, Color(RetroUI.SHIELD_BLUE, sf))
	if not k.toast.is_empty():
		var tbox: Rect2 = Foe.TOAST_AREA
		var tpart := clampf(float(k.toast.left) / float(k.toast.max_left), 0.0, 1.0)
		var hover_t: bool = tbox.grow(4.0).has_point(k.pad.aim)
		# Disket altındayken saydamlaşır, üstüne geleni saklamaz.
		var tfade := 0.35 if tbox.grow(16.0).has_point(k.me) else 1.0
		_hud.draw_rect(tbox.grow(2.0), Color(RetroUI.INK_BLACK, tfade))
		_hud.draw_rect(tbox, Color(FACE.lightened(0.08 if hover_t else 0.0), tfade))
		_hud.draw_rect(Rect2(tbox.position, Vector2(tbox.size.x, 14)), Color(HIS[k.page], tfade))
		_words(_hud, tbox.position + Vector2(6, 11), "GÜNCELLEME VAR", 8, Color.WHITE, false, 0)
		_words(_hud, tbox.position + Vector2(6, 28), "SOL TIK: YUVA %300", 8, RetroUI.INK_BLACK, false, 0)
		_hud.draw_rect(Rect2(tbox.position.x + 4, tbox.end.y - 6, (tbox.size.x - 8) * tpart, 3), RetroUI.ACCENT_GREEN if hover_t else RetroUI.ACCENT_AMBER)
	if k.move == Foe.Move.CAST and k.casting != "" and k.clock2 < 1.7:
		var row: Dictionary = Foe.ATTACKS[k.casting]
		_words(_hud, Vector2(320, 46), row.name, 14, Color(row.tint, clampf((1.7 - k.clock2) * 3.0, 0.0, 1.0)))
	var order: String = k.banner()
	if order != "":
		var wide := BOLD.get_string_size(order, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 26.0
		_hud.draw_rect(Rect2(320 - wide * 0.5, 284, wide, 22), Color(RetroUI.INK_BLACK, 0.92))
		_hud.draw_rect(Rect2(320 - wide * 0.5, 284, 3, 22), RetroUI.ACCENT_AMBER)
		_words(_hud, Vector2(320, 299), order, 12, RetroUI.ACCENT_AMBER.lerp(Color.WHITE, 0.3 + 0.3 * sin(_clock * 6.0)), true, 0)
	elif not k.label.is_empty():
		_words(_hud, Vector2(320, 300), k.label.text, 13, Color((k.label.tint as Color).lightened(0.3), clampf(k.label.left * 4.0, 0.0, 1.0)))
	if not (k.move == Foe.Move.LAST and k.stage == 2):
		_draw_speech()
	elif not k.speech.is_empty():
		_draw_plea()
	if _hurt > 0.0:
		for i in 4:
			_hud.draw_rect(Rect2(0, 22, 640, 338).grow(-i * 5.0), Color(RetroUI.ACCENT_RED, _hurt * (1.6 - i * 0.35)), false, 5.0)
	if k.lost != -1.0:
		_hud.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.INK_BLACK, 0.82 * clampf(k.lost * 2.0 if k.lost >= 0.0 else 1.0, 0.0, 1.0)))
		_words(_hud, Vector2(320, 172), Foe.LOST_WORDS, 24, RetroUI.ACCENT_RED)
		_words(_hud, Vector2(320, 198), "Bu formdan devam edeceksin: %s" % Foe.FORMS[k.page], 11, RetroUI.TEXT_LIGHT)


# Çubuğun içinden yalvarır: balon yerinin üstünde.
func _draw_plea() -> void:
	var words: String = str(k.speech.text).substr(0, int(k.speech.age * 34.0) + 1)
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	var place := Rect2(maxf(12.0, k.slot_area(0).get_center().x - wide * 0.5 - 8.0), 258, wide + 16.0, 20)
	_hud.draw_rect(place.grow(1.5), RetroUI.INK_BLACK)
	_hud.draw_rect(place, RetroUI.STICKER)
	_words(_hud, place.position + Vector2(8, 14), words, 11, RetroUI.INK_BLACK, false, 0)


func _draw_top() -> void:
	_hud.draw_rect(Rect2(0, 0, 640, 24), RetroUI.INK_BLACK)
	_words(_hud, Vector2(8, 15), Foe.NAME.replace("_", " "), 11, RetroUI.TEXT_LIGHT, false, 0)
	var bar := Rect2(110, 5, 346, 11)
	_hud.draw_rect(bar.grow(1.5), RetroUI.CHIP)
	_hud.draw_rect(bar, RetroUI.HEADER_DARK)
	_hud.draw_rect(Rect2(bar.position, Vector2(bar.size.x * _hp_seen, 11)), RetroUI.TEXT_LIGHT)
	_hud.draw_rect(Rect2(bar.position, Vector2(bar.size.x * k.hp / k.max_hp, 11)), MOOD[k.page])
	var edge := 1.0
	for i in 2:
		edge -= Foe.SHARES[i]
		_hud.draw_rect(Rect2(bar.position.x + bar.size.x * edge - 1.0, 3, 2, 15), RetroUI.INK_BLACK)
	_words(_hud, Vector2(464, 15), "%s %d/3" % [Foe.FORMS[k.page], k.page + 1], 9, RetroUI.ACCENT_AMBER, false, 0)
	_words(_hud, Vector2(596, 15), "[%s] ÇIK" % W3Lines.key_name("w3_out"), 8, RetroUI.TEXT_DIM, false, 0)


func _draw_taskbar() -> void:
	_hud.draw_rect(Rect2(0, 314, 640, 46), RetroUI.INK_BLACK)
	_hud.draw_rect(Rect2(0, 316, 640, 44), Color("2c3158") if k.page == 0 else (Color("22382f") if k.page == 1 else Color("3a1c30")))
	_hud.draw_rect(Rect2(0, 316, 640, 2), Color.WHITE if k.gone == "" else ANGRY)
	_words(_hud, Vector2(8, 333), "KALP", 8, RetroUI.TEXT_DIM, false, 0)
	for i in Foe.SLOTS:
		_draw_slot(i)
	if k.move == Foe.Move.LAST:
		_hud.draw_rect(Rect2(466, 321, 100, 34), RetroUI.INK_BLACK)
		_hud.draw_rect(Rect2(468, 323, 96, 30), WALL[2])
		_words(_hud, Vector2(516, 342), "masaüstü", 10, RetroUI.TEXT_LIGHT, true, 0)
	else:
		var note := "SOL TIK: KÜÇÜLT"
		var under := "SAĞ TIK: ORADA AÇ"
		if not k.last_open.is_empty():
			note = "%s AÇILDI" % Islem.AILE[k.last_open.kin].name
			under = "İKİNCİYİ AÇ: BİRLEŞSİN"
		_words(_hud, Vector2(458, 333), note, 9, RetroUI.TEXT_LIGHT if k.last_open.is_empty() else RetroUI.ACCENT_AMBER, false, 0)
		_words(_hud, Vector2(458, 348), under, 9, RetroUI.TEXT_LIGHT if k.last_open.is_empty() else RetroUI.ACCENT_AMBER, false, 0)
		if not k.last_open.is_empty():
			var pair_share := clampf(float(k.last_open.left) / Foe.PAIR_TIME, 0.0, 1.0)
			var bar := Rect2(458, 353, 120, 4)
			_hud.draw_rect(bar, RetroUI.INK_BLACK)
			_hud.draw_rect(Rect2(bar.position, Vector2(bar.size.x * pair_share, bar.size.y)), (Islem.AILE[k.last_open.kin].tint as Color).lerp(RetroUI.ACCENT_AMBER, 0.45))
	_words(_hud, Vector2(588, 333), "İŞLEM", 8, RetroUI.TEXT_DIM, false, 0)
	_words(_hud, Vector2(588, 348), "%d/%d" % [k.game.progress.islem.size(), Islem.PAIRS.size()], 11, RetroUI.ACCENT_GREEN, false, 0)


# Çubuktaki yer: saldırı büyüdükçe kutusundan taşar.
func _draw_slot(i: int) -> void:
	var place: Rect2 = k.slot_area(i)
	var item: Dictionary = k.slots[i]
	var locked: bool = k.locks[i] > 0.0
	_hud.draw_rect(place, RetroUI.INK_BLACK)
	_hud.draw_rect(place.grow(-2), Color("151a30"))
	if item.is_empty():
		_words(_hud, place.get_center() + Vector2(0, 5), "BOŞ" if not locked else "", 11, Color("5a6088"), true, 0)
	else:
		var full: float = item.get("full", 0.0)
		var part: float = (item.grow - 1.0) / 2.0
		var hot := full > Foe.OVER * 0.5
		var tint: Color = RetroUI.SHIELD_BLUE.lerp(RetroUI.ACCENT_GREEN, part) if not hot else (ANGRY if fmod(_clock, 0.24) < 0.12 else RetroUI.ACCENT_AMBER)
		_hud.draw_rect(Rect2(place.position + Vector2(2, 2), Vector2((place.size.x - 4) * part, place.size.y - 4)), Color(tint, 0.42))
		_hud.draw_rect(Rect2(place.position + Vector2(2, place.size.y - 7), Vector2((place.size.x - 4) * part, 5)), tint)
		if not k.calm() and k.next_slot() == i:
			_hud.draw_rect(place.grow(1.0), Color.WHITE, false, 2.0)
		var wobble := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (part * 1.2 + (2.0 if hot else 0.0))
		var sheet := "acik_esya" if item.kind != "boss" else "acik_boss"
		var frame := Islem.frame(item.kind) if item.kind != "boss" else 10 + int(_clock * 5.0) % 3
		var page := W3Art.texture(sheet)
		if page != null:
			var from := W3Art.cell(sheet, frame)
			var tall: float = 26.0 + 26.0 * part + (16.0 if item.kind == "boss" else 0.0)
			_hud.draw_texture_rect_region(page, Rect2(place.position + Vector2(24.0 - tall * 0.5, place.size.y - 5.0 - tall) + wobble, Vector2(tall, tall)), from)
		var words := "%%%d" % int(item.grow * 100.0)
		_words(_hud, place.position + Vector2(56, 17), words, 13, tint.lightened(0.35), false, 3)
		if item.kind != "boss":
			var kin: Dictionary = Islem.AILE[Islem.family(item.kind)]
			_words(_hud, place.position + Vector2(56, 29), "TAŞIYOR!" if hot else str(kin.name), 8, ANGRY.lightened(0.4) if hot else kin.tint, false, 0)
		if item.count > 1:
			_words(_hud, place.position + Vector2(98, 16), "x%d" % item.count, 11, RetroUI.ACCENT_AMBER, false, 3)
	if locked:
		_hud.draw_rect(place, Color(RetroUI.INK_BLACK, 0.6))
		_hud.draw_rect(place.grow(-1), Color("ffc93a"), false, 3.0)
		_words(_hud, place.get_center() + Vector2(0, 5), "KİLİTLİ %d" % ceili(k.locks[i]), 12, Color("ffc93a"))
	_words(_hud, place.position + Vector2(place.size.x - 11, 11), str(i + 1), 8, RetroUI.TEXT_DIM, false, 0)
