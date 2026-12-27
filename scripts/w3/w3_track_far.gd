class_name W3TrackFar
extends RefCounted
## Parkurların arka plan süsleri: her parkurun kendi kılığı (info.look). W3TrackView çağırır; oyun kuralı içermez.
## hero: arkadaki tek dev şekil. thing: iki derinlikte serpilen küçük şeyler. Renkler parkurun kendi renginden türer.

const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const THIN := preload("res://assets/fonts/sloppy.ttf")
const DLLS: Array[String] = ["kernel32.dll", "user32.dll", "ses.dll", "zemin.dll", "hafiza.sys", "gunes.sys", "hatiran.dll", "sen.exe"]


## Arkadaki dev şekil. eye: bakışın alan içindeki yeri; ekranın ortasına asılı, çok az kayar.
static func hero(on: Node2D, look: String, eye: Vector2, tall: float, tint: Color, deep: Color, clock: float) -> void:
	var at := Vector2(eye.x - fposmod(eye.x * 0.12, 200.0) + 100.0, lerpf(tall * 0.5, eye.y, 0.8))
	var soft := deep.lerp(tint, 0.16)
	match look:
		"masa":
			_hill(on, eye, at.y + 90.0, soft, 1.0)
			on.draw_circle(at + Vector2(120, -80), 34.0, Color(RetroUI.ACCENT_AMBER, 0.3))
			on.draw_circle(at + Vector2(120, -80), 26.0, Color(RetroUI.STICKER, 0.3))
		"ters":
			_hill(on, eye, at.y - 90.0, soft, -1.0)
			on.draw_circle(at + Vector2(120, 90), 30.0, Color(RetroUI.ACCENT_AMBER, 0.3))
		"pencere":
			for i in 5:
				_page(on, Rect2(at + Vector2(-150 + i * 26, -100 + i * 24), Vector2(170, 110)), soft.lerp(deep, 0.1 * (4 - i)), tint, deep)
		"yukle", "ray":
			var line := Rect2(at + Vector2(-230, -14), Vector2(460, 34))
			on.draw_rect(line.grow(5), Color(soft, 0.9))
			on.draw_rect(line, Color(deep, 0.9))
			for i in int(20.0 * fposmod(clock * 0.09, 1.08)):
				on.draw_rect(Rect2(line.position + Vector2(5 + i * 22.6, 5), Vector2(17, 24)), Color(tint, 0.3))
			on.draw_string(BOLD, line.position + Vector2(0, -16), "%99" if look == "yukle" else "İNDİRİLİYOR: sen (1).zip", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(tint, 0.3))
		"zip":
			var sack := Rect2(at + Vector2(-90, -120), Vector2(180, 230))
			on.draw_rect(sack, Color(soft, 0.9))
			for i in 15:
				on.draw_rect(Rect2(at + Vector2(-9 + (i % 2) * 9, -118 + i * 15), Vector2(9, 9)), Color(tint, 0.34))
			on.draw_rect(Rect2(at + Vector2(-13, 4 + 26.0 * sin(clock * 0.8)), Vector2(26, 38)), Color(tint, 0.42))
		"cop":
			var bin: PackedVector2Array = [at + Vector2(-86, -70), at + Vector2(86, -70), at + Vector2(64, 130), at + Vector2(-64, 130)]
			on.draw_colored_polygon(bin, Color(soft, 0.95))
			on.draw_rect(Rect2(at + Vector2(-96, -86), Vector2(192, 18)), Color(tint, 0.26))
			for i in 3:
				var turn := clock * 0.4 + i * TAU / 3.0
				var tip := at + Vector2(0, 24) + Vector2.from_angle(turn) * 38.0
				on.draw_arc(at + Vector2(0, 24), 38.0, turn - 1.5, turn - 0.3, 10, Color(tint, 0.4), 9.0)
				on.draw_colored_polygon([tip + Vector2.from_angle(turn) * 14.0, tip - Vector2.from_angle(turn) * 14.0, tip + Vector2.from_angle(turn + PI * 0.5) * 19.0], Color(tint, 0.4))
		"mavi":
			on.draw_string(BOLD, at + Vector2(-90, 50), ":(", HORIZONTAL_ALIGNMENT_LEFT, -1, 150, Color(RetroUI.STICKER, 0.15))
			on.draw_string(BOLD, at + Vector2(-88, 86), "%%%d tamamlandı" % (int(clock * 3.0) % 100), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(RetroUI.STICKER, 0.2))
		"punto":
			var words := "AaBbÇç"
			on.draw_string(BOLD, at + Vector2(-190, 90), words[int(clock * 0.4) % 6], HORIZONTAL_ALIGNMENT_LEFT, -1, 240, Color(tint, 0.14))
			on.draw_string(BOLD, at + Vector2(40, 90), words[(int(clock * 0.4) + 1) % 6], HORIZONTAL_ALIGNMENT_LEFT, -1, 120, Color(tint, 0.2))
		"buz":
			on.draw_set_transform(at, floorf(clock * 0.5) * PI + PI * smoothstep(0.85, 1.0, fposmod(clock * 0.5, 1.0)))
			on.draw_colored_polygon([Vector2(-60, -100), Vector2(60, -100), Vector2(6, 0), Vector2(-6, 0)], Color(soft, 0.95))
			on.draw_colored_polygon([Vector2(-6, 0), Vector2(6, 0), Vector2(60, 100), Vector2(-60, 100)], Color(soft, 0.95))
			on.draw_colored_polygon([Vector2(-32, 98), Vector2(32, 98), Vector2(0, 50)], Color(tint, 0.34))
			for side: float in [-1.0, 1.0]:
				on.draw_rect(Rect2(-72, side * 106.0 - 7.0, 144, 14), Color(tint, 0.3))
			on.draw_set_transform(Vector2.ZERO)
		"bant":
			for i in 3:
				_gear(on, at + Vector2(-150 + i * 140, 30.0 * (i % 2)), 70.0 - i * 12.0, clock * (0.5 if i % 2 == 0 else -0.6), Color(tint, 0.15))
		"kavga":
			for side: float in [-1.0, 1.0]:
				var hit := 40.0 * absf(sin(clock * 0.9))
				on.draw_circle(at + Vector2(side * (130.0 - hit), 0), 58.0, Color(tint if side > 0.0 else RetroUI.SHIELD_BLUE, 0.16))
				for k in 4:
					on.draw_circle(at + Vector2(side * (82.0 - hit), -36.0 + k * 24.0), 15.0, Color(tint if side > 0.0 else RetroUI.SHIELD_BLUE, 0.2))
			on.draw_string(BOLD, at + Vector2(-22, 12), "VS", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(RetroUI.STICKER, 0.2))
		"sistem":
			# Bakan göz: Disket'i izler, bazen kırpar.
			var shut := 1.0 if fposmod(clock, 5.0) > 0.16 else 0.1
			on.draw_set_transform(at, 0.0, Vector2(1.7, shut))
			on.draw_circle(Vector2.ZERO, 82.0, Color(RetroUI.ACCENT_RED, 0.1))
			on.draw_circle(Vector2.ZERO, 58.0, Color(RetroUI.INK_BLACK, 0.7))
			on.draw_circle(Vector2(14.0 * sin(clock * 0.7), 8.0 * sin(clock * 1.1)), 30.0, Color(RetroUI.ACCENT_RED, 0.4))
			on.draw_circle(Vector2(14.0 * sin(clock * 0.7), 8.0 * sin(clock * 1.1)), 12.0, Color(RetroUI.INK_BLACK, 0.9))
			on.draw_set_transform(Vector2.ZERO)


## Serpilen küçük şey. roll: yerine göre değişmeyen rastgele sayı.
static func thing(on: Node2D, look: String, at: Vector2, size: Vector2, roll: int, tone: Color, tint: Color, deep: Color, clock: float) -> void:
	match look:
		"masa":
			var icon := Rect2(at, Vector2(34, 30))
			on.draw_rect(icon, Color(tone, 0.8))
			on.draw_rect(Rect2(at, Vector2(15, 5)), Color(tint, 0.5))
			on.draw_rect(Rect2(at + Vector2(0, 5), Vector2(34, 3)), Color(tint, 0.35))
			on.draw_string(THIN, at + Vector2(-4, 42), ["belgelerim", "asil", "yeni", "odev_son", "kisayol"][roll % 5], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(tint, 0.35))
		"cop":
			var ball := PackedVector2Array()
			for i in 9:
				ball.append(at + Vector2(24, 24) + Vector2.from_angle(i * TAU / 9.0 + roll % 6) * (15.0 + (roll >> i) % 9))
			on.draw_colored_polygon(ball, Color(tone, 0.8))
			for i in 3:
				on.draw_line(at + Vector2(12 + i * 7, 15 + (roll >> i) % 14), at + Vector2(24 + i * 5, 22 + (roll >> (i + 3)) % 14), Color(deep, 0.6), 1.5)
		"mavi":
			for row in 5:
				on.draw_string(THIN, at + Vector2(0, row * 11), "0x%08X  %s" % [hash(roll + row) & 0xFFFFFFFF, ["DUR", "KAÇ", "SEN", "HATA"][(roll + row) % 4]], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(RetroUI.STICKER, 0.17))
		"ray", "yukle":
			var fall := fposmod(clock * (12.0 + roll % 9) + roll % 90, 90.0)
			var tip := at + Vector2(20, fall)
			on.draw_rect(Rect2(tip - Vector2(6, 26), Vector2(12, 26)), Color(tint, 0.2))
			on.draw_colored_polygon([tip + Vector2(-17, 0), tip + Vector2(17, 0), tip + Vector2(0, 18)], Color(tint, 0.2))
			on.draw_rect(Rect2(at + Vector2(-8, 112), Vector2(56, 5)), Color(tone, 0.8))
		"ters":
			on.draw_set_transform(at + size, PI)
			_page(on, Rect2(Vector2.ZERO, size), Color(tone, 0.65), tint, deep)
			on.draw_set_transform(Vector2.ZERO)
		"punto":
			on.draw_string(BOLD, at + Vector2(0, 50), "abcçdefgğhıijklmnoöprsştuüvyz"[roll % 29], HORIZONTAL_ALIGNMENT_LEFT, -1, 28 + roll % 50, Color(tone.lerp(tint, 0.2), 0.55))
		"buz":
			var middle := at + size * 0.5
			for i in 3:
				var arm := Vector2.from_angle(i * PI / 3.0 + clock * 0.05) * (14.0 + roll % 12)
				on.draw_line(middle - arm, middle + arm, Color(tint, 0.24), 2.5)
				for side: float in [-1.0, 1.0]:
					on.draw_line(middle + arm * 0.6 * side, middle + (arm * 0.9 * side).rotated(0.4), Color(tint, 0.24), 1.5)
			on.draw_string(THIN, middle + Vector2(-34, 38), "(Yanıt Vermiyor)", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(tint, 0.22))
		"zip":
			on.draw_rect(Rect2(at, Vector2(44, 52)), Color(tone, 0.8))
			for i in 6:
				on.draw_rect(Rect2(at + Vector2(18 + (i % 2) * 5, 3 + i * 8), Vector2(5, 5)), Color(tint, 0.4))
		"bant":
			_gear(on, at + size * 0.5, 16.0 + roll % 18, clock * (0.6 if roll % 2 == 0 else -0.6), Color(tone.lerp(tint, 0.15), 0.7))
		"sistem":
			for row in 6:
				var gone := (int(clock * 1.4) + roll + row) % 9 == 0
				on.draw_string(THIN, at + Vector2(0, row * 12), DLLS[(roll + row * 3) % DLLS.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(RetroUI.ACCENT_RED, 0.55) if gone else Color(tint, 0.2))
				if gone:
					on.draw_line(at + Vector2(-2, row * 12 - 3), at + Vector2(60, row * 12 - 3), Color(RetroUI.ACCENT_RED, 0.6), 1.5)
		_:
			_page(on, Rect2(at, size), Color(tone, 0.6), tint, deep)


static func _page(on: Node2D, box: Rect2, tone: Color, tint: Color, deep: Color) -> void:
	on.draw_rect(box, tone)
	on.draw_rect(Rect2(box.position, Vector2(box.size.x, 9)), Color(tint.lerp(tone, 0.72), 0.7))
	on.draw_rect(Rect2(box.position + Vector2(box.size.x - 8, 2), Vector2(5, 5)), Color(deep, 0.8))
	for row in int(box.size.y / 14.0) - 1:
		on.draw_rect(Rect2(box.position + Vector2(8, 18 + row * 12), Vector2(box.size.x * (0.35 + 0.08 * ((row * 5) % 6)), 3)), Color(deep, 0.45))


static func _hill(on: Node2D, eye: Vector2, y: float, tone: Color, way: float) -> void:
	for layer in 2:
		var slip := eye.x * (0.5 - 0.2 * layer)
		var shape: PackedVector2Array = [Vector2(eye.x - 350.0, y + way * 900.0)]
		for i in 26:
			var x := eye.x - 350.0 + i * 28.0
			var far := x - slip
			shape.append(Vector2(x, y + way * (layer * 46.0 - 34.0 * sin(far * 0.007 + layer * 2.0) - 9.0 * sin(far * 0.021))))
		shape.append(Vector2(eye.x + 350.0, y + way * 900.0))
		on.draw_colored_polygon(shape, tone.lightened(0.05 * layer))


static func _gear(on: Node2D, at: Vector2, big: float, turn: float, tint: Color) -> void:
	var shape := PackedVector2Array()
	for i in 40:
		shape.append(at + Vector2.from_angle(turn + i * TAU / 40.0) * big * (1.0 if i % 5 < 3 else 0.8))
	on.draw_colored_polygon(shape, tint)
	on.draw_circle(at, big * 0.3, Color(RetroUI.INK_BLACK, 0.4))
