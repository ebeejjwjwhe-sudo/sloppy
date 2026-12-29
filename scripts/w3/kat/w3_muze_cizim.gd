extends RefCounted
## MÜZE HIRSIZI'nın görünüşü: üstten-önden salon, duvarda ve kaidede eserler, fener ışıkları, başında ganimet kulesiyle koşan hırsız; donunca mermer olur, altına kaide ve künye gelir.
## Oyun kuralı içermez; katın adı k. Yerdekiler ayak yerine (y) göre arkadan öne çizilir.

const Depo := preload("res://scripts/w3/kat/w3_muze_depo.gd")
const KIDS := {"ziyaretci": [7, 9, 11], "cocuk": [12, 12, 12], "rakip": [13, 13, 13]}
const MOODS: Array[String] = ["BAKIŞ", "DÜŞÜNCE", "BOŞLUK", "İHTİYAÇ"]
const STEP := 13.0

const Firca := preload("res://scripts/w3/kat/w3_muze_firca.gd")

var brush := Firca.new()
var k: Node2D
var joy := 0.0
var _shake := Vector2.ZERO


func tick(delta: float) -> void:
	joy = maxf(0.0, joy - delta)


func draw() -> void:
	_shake = k.shift()
	if k.tablo.on and k.tablo.phase == 1:
		brush.world(k.tablo)
		_panel()
		return
	k.draw_texture_rect_region(W3Art.texture("mz_salon"), Rect2(Vector2(0, 22) + _shake * 0.4, Vector2(640, 338)), W3Art.cell("mz_salon", k.theme()))
	for slot: Dictionary in k.slots:
		if slot.wall:
			_slot(slot)
	_doors()
	_floor()
	for man: Dictionary in k.men:
		if man.kind == "bekci" and int(man.state) < 2:
			_torch(man)
	# Arkadan öne.
	var row: Array[Dictionary] = []
	for slot: Dictionary in k.slots:
		if not slot.wall:
			row.append({"y": slot.home.y, "what": 0, "it": slot})
	for man: Dictionary in k.men:
		row.append({"y": man.at.y, "what": 1, "it": man})
	for item: Dictionary in k.loose:
		row.append({"y": item.at.y, "what": 2, "it": item})
	for copy: Dictionary in k.copies:
		row.append({"y": copy.at.y, "what": 3, "it": copy})
	for i: int in k.depo.saved.size():
		row.append({"y": k.HOMES[i].y, "what": 4, "it": {"i": i}})
	if not k.big.is_empty():
		row.append({"y": k.BIG_AT.y, "what": 5, "it": {}})
	if not k.robot.is_empty():
		row.append({"y": k.robot.at.y, "what": 6, "it": {}})
	row.append({"y": k.me.at.y + 0.5, "what": 7, "it": {}})
	row.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.y < b.y)
	for thing in row:
		match int(thing.what):
			0: _slot(thing.it)
			1: _man(thing.it)
			2: _loose(thing.it)
			3: _copy(thing.it)
			4: _saved(thing.it.i)
			5: _big()
			6: _robot()
			7: _thief()
	_acts()
	_beams()
	_dark()
	_finale()
	_joy()
	_next()
	if k.tablo.on:
		brush.world(k.tablo)
		_panel()
		return
	_cursor()
	_panel()
	_teach()


# ---------------------------------------------------------------- salon

func _shadow(at: Vector2, wide: float, deep := 0.3) -> void:
	k.draw_set_transform(at, 0.0, Vector2(1.0, 0.32))
	k.draw_circle(Vector2.ZERO, wide, Color(RetroUI.INK_BLACK, deep))
	k.draw_set_transform(Vector2.ZERO)


## Bir eser: cinsi, çeşidi, evrimi, altını; baş eser ve takılmış bekçi de buradan çizilir.
func piece(art: Dictionary, at: Vector2, size: float, turn := 0.0, see := 1.0) -> void:
	var tint := Color(1, 1, 1, see)
	if int(art.big) >= 0:
		k.stamp("mz_eser", 16 + int(art.big), at, size * 1.9, tint, turn)
	elif art.man:
		k.stamp("mz_bekci", 6, at, size * 1.1, tint, turn)
	elif art.has("guards"):
		brush.picture(art.ink, at, 62.0 * size, art.guards, false)
	elif art.has("ink"):
		brush.souvenir(art, at, size * 1.25)
	else:
		if art.gold:
			tint = Color(1.0, 0.82, 0.25, see)
			k.draw_circle(at, 26.0 * size, Color(RetroUI.ACCENT_AMBER, 0.28 * see))
		k.stamp("mz_eser", int(art.t) * 4 + (3 if k.depo.evolved[art.t] else int(art.v)), at, size, tint, turn)


func _slot(slot: Dictionary) -> void:
	var home: Vector2 = slot.home + _shake
	if slot.wall:
		if is_same(slot, k.tablo.gate):
			_gate(home)
			return
		if slot.art.is_empty():
			# Yerinde yok: çivi, soluk iz ve küçük bir not.
			k.draw_rect(Rect2(home - Vector2(17, 20), Vector2(34, 40)), Color(RetroUI.INK_BLACK, 0.22))
			k.draw_circle(home - Vector2(0, 17), 2.0, RetroUI.ACCENT_AMBER)
			k.text(home + Vector2(0, 4), "GELECEK", 8, Color(RetroUI.TEXT_LIGHT, 0.6), true, 0)
		else:
			var grow := minf(1.0, float(slot.wait) * 4.0)
			piece(slot.art, home - Vector2(0, 30.0 * (1.0 - grow)), 0.98, 0.03 * sin(k.clock * 1.7 + home.x))
		return
	_shadow(home, 20.0)
	k.stamp("mz_sey", 0, home - Vector2(0, 15), 0.78)
	if not slot.art.is_empty():
		var fall := maxf(0.0, 1.0 - float(slot.wait) * 3.0)
		if fall > 0.0:
			k.draw_line(Vector2(home.x, 22), home - Vector2(0, 70 + 140.0 * fall), RetroUI.INK_BLACK, 2.0)
		piece(slot.art, home - Vector2(0, 52 + 140.0 * fall), 0.86)


## Canlanan tablo: içindeki dünya, kulenin en üstündeki eserle değişir.
func _gate(home: Vector2) -> void:
	var beat := 0.5 + 0.5 * sin(k.clock * 5.0)
	var can: bool = k.worn.size() >= k.Tablo.NEED
	var glow := RetroUI.ACCENT_GREEN if can else RetroUI.ACCENT_AMBER
	k.draw_colored_polygon(PackedVector2Array([home + Vector2(-46, 30), home + Vector2(46, 30), home + Vector2(66, 104), home + Vector2(-66, 104)]), Color(glow, 0.16 + 0.14 * beat))
	k.draw_rect(Rect2(home - Vector2(58 + beat * 3.0, 36 + beat * 3.0), Vector2(116, 72) + Vector2(6, 6) * beat), Color(glow, 0.9), false, 4.0)
	brush.picture(k.tablo.style_now(), home, 98.0, 0, true)
	k.text(home + Vector2(0, 52), "ATLA: " + k.Tablo.STYLES[k.tablo.style_now()] if can else "%d ESERLE İÇİNE ATLA" % k.Tablo.NEED, 10, glow)
	if can:
		k.draw_dashed_line(k.me.at + _shake, home + Vector2(0, 76), Color(glow, 0.7), 2.0, 6.0)


## Yakındaki eser alınırsa hangi karışım olur: almadan önce yazar.
func _next() -> void:
	var next: Dictionary = k.next_mix()
	if next.is_empty() or k.tablo.on or not k.finale.is_empty():
		return
	var kind: int = next.kind
	var at: Vector2 = next.at + _shake
	var a: Color = Depo.TINT[Depo.PAIRS[kind][0] if kind < 6 else kind - 6]
	var b: Color = Depo.TINT[Depo.PAIRS[kind][1] if kind < 6 else kind - 6]
	var r := 25.0 + 2.0 * sin(k.clock * 9.0)
	k.draw_arc(at, r, PI * 0.5, PI * 1.5, 18, a, 3.0)
	k.draw_arc(at, r, -PI * 0.5, PI * 0.5, 18, b, 3.0)
	var known: bool = k.game.progress.dex.has("muze:" + Depo.entry_of(kind))
	k.text(at + Vector2(0, 38), Depo.name_of(Depo.entry_of(kind)) if known else "YENİ KARIŞIM!", 9, a if known else RetroUI.ACCENT_GREEN)


func _doors() -> void:
	for side in 2:
		var on: bool = k.door == side
		var at := Vector2(16.0 if side == 0 else 624.0, 226.0) + _shake
		var way := 1.0 if side == 0 else -1.0
		if on:
			var beat := 0.5 + 0.5 * sin(k.clock * 7.0)
			k.draw_colored_polygon(PackedVector2Array([at + Vector2(-way * 20, -34), at + Vector2(way * 22, -26), at + Vector2(way * 92, 74), at + Vector2(-way * 20, 80)]), Color(RetroUI.ACCENT_GREEN, 0.14 + 0.14 * beat))
			k.stamp("mz_sey", 1, at, 1.45, Color.WHITE, 0.03 * sin(k.clock * 20.0))
			if not k.worn.is_empty():
				for i in 3:
					var x := at.x + way * (92.0 - fposmod(k.clock * 60.0 + i * 24.0, 72.0))
					k.draw_polyline(PackedVector2Array([Vector2(x + way * 8, at.y + 14), Vector2(x, at.y + 24), Vector2(x + way * 8, at.y + 34)]), RetroUI.INK_BLACK, 7.0)
					k.draw_polyline(PackedVector2Array([Vector2(x + way * 8, at.y + 14), Vector2(x, at.y + 24), Vector2(x + way * 8, at.y + 34)]), RetroUI.ACCENT_GREEN, 4.0)
		else:
			k.draw_rect(Rect2(at + Vector2(-26, -34), Vector2(52, 66)), RetroUI.INK_BLACK)
			for i in 5:
				k.draw_rect(Rect2(at + Vector2(-24, -32 + i * 13), Vector2(48, 11)), RetroUI.HEADER_DARK.lightened(0.12))
		var red: bool = k.alarm > 0.0 and fposmod(k.clock, 0.4) < 0.2
		k.stamp("mz_sey", 2, at + Vector2(0, -52), 0.5 + (0.1 if red else 0.0), Color.WHITE if k.alarm > 0.0 else Color(0.55, 0.5, 0.6))
	if k.alarm > 0.0:
		k.draw_rect(Rect2(0, 22, 640, 338), Color(RetroUI.ACCENT_RED, 0.06 + 0.06 * sin(k.clock * 16.0)))


func _floor() -> void:
	if k._is("boya"):
		for i in 12:
			var at := Vector2(40.0 + fposmod(i * 173.0, 570.0), 186.0 + fposmod(i * 67.0, 144.0)) + _shake
			k.draw_line(at, at + Vector2(26, -12), Color(1, 1, 1, 0.5), 4.0)
			k.draw_line(at + Vector2(14, 4), at + Vector2(28, -3), Color(1, 1, 1, 0.35), 2.0)
	for spot: Dictionary in k.trail:
		var see := clampf(5.0 - float(spot.t), 0.0, 1.0)
		k.draw_set_transform(spot.at + _shake, 0.0, Vector2(1.0, 0.45))
		k.draw_circle(Vector2.ZERO, 14.0, Color(RetroUI.INK_BLACK, 0.5 * see))
		k.draw_circle(Vector2.ZERO, 12.0, Color(Depo.TINT[2], 0.9 * see))
		k.draw_circle(Vector2(-4, -4), 4.0, Color(1, 1, 1, 0.7 * see))
		k.draw_set_transform(Vector2.ZERO)


func _torch(man: Dictionary) -> void:
	var from: Vector2 = man.at + _shake - Vector2(0, 14)
	var far: float = k.sight()
	var face: float = man.face
	var hot: bool = int(man.state) == 1
	var dots := PackedVector2Array([from])
	for i in 7:
		dots.append(from + Vector2.from_angle(face - 0.62 + i * 1.24 / 6.0) * far * Vector2(1.0, 0.85))
	k.draw_colored_polygon(dots, Color(RetroUI.ACCENT_RED if hot else RetroUI.ACCENT_AMBER, 0.24 if hot else 0.17))


# ---------------------------------------------------------------- insanlar

func _man(man: Dictionary) -> void:
	var at: Vector2 = man.at + _shake
	_shadow(at, 15.0)
	at.y -= float(man.z)
	var flip: bool = cos(float(man.face)) < 0.0
	var speed: float = man.vel.length()
	var beat := int(k.clock * (4.0 + speed * 0.05) + man.uid) % 2
	var hop := 2.0 * absf(sin(k.clock * (5.0 + speed * 0.06) + man.uid)) if speed > 10.0 else 0.0
	if man.kind == "bekci":
		match int(man.state):
			3:
				if float(man.z) > 0.0 or absf(float(man.turn)) > 0.01:
					k.stamp("mz_bekci", 3, at - Vector2(0, 22), 0.9, Color.WHITE, man.turn, flip)
				else:
					k.stamp("mz_bekci", 5, at - Vector2(0, 16), 0.9, Color.WHITE, 0.0, flip)
					for i in 3:
						var a: float = k.clock * 5.0 + i * TAU / 3.0
						k.draw_circle(at + Vector2((14.0 if not flip else -14.0) + cos(a) * 12.0, -30.0 + sin(a) * 4.0), 2.5, RetroUI.ACCENT_AMBER)
			4:
				k.stamp("mz_bekci", 6, at - Vector2(0, 22), 0.9)
				k.draw_arc(at - Vector2(0, 20), 26.0 + 2.0 * sin(k.clock * 8.0), 0, TAU, 28, Color(RetroUI.TEXT_LIGHT, 0.8), 2.0)
			2: k.stamp("mz_bekci", 4, at - Vector2(0, 22 + hop), 0.9, Color.WHITE, 0.06 * sin(k.clock * 6.0 + man.uid), flip)
			1, 5:
				var lean := clampf(man.vel.x * 0.0015, -0.3, 0.3) * (-1.0 if int(man.state) == 5 else 1.0)
				k.stamp("mz_bekci", 2 + beat, at - Vector2(0, 22 + hop * 1.5), 0.9, Color.WHITE, lean, flip)
				if int(man.state) == 5:
					for i in 3:
						k.draw_circle(at - man.vel.normalized() * (8.0 + i * 7.0) + Vector2(0, 2), 4.0 - i, Color(1, 1, 1, 0.5))
				else:
					k.stamp("mz_sey", 7, at - Vector2(0, 58 + 3.0 * sin(k.clock * 14.0)), 0.36)
			_:
				k.stamp("mz_bekci", beat if speed > 10.0 else 0, at - Vector2(0, 22 + hop), 0.9, Color.WHITE, 0.0, flip)
				if float(man.seen) > 0.0:
					k.stamp("mz_sey", 7, at - Vector2(0, 58), 0.3, Color(1, 1, 1, 0.8))
		return
	var frame: int = KIDS[man.kind][man.look]
	if man.kind == "ziyaretci" and int(man.look) < 2:
		frame += beat if speed > 10.0 else 0
	if int(man.state) == 3 and float(man.z) <= 0.0 and man.kind != "rakip":
		k.stamp("mz_bekci", frame, at - Vector2(0, 10), 0.84, Color.WHITE, -PI * 0.5)
		return
	k.stamp("mz_bekci", frame, at - Vector2(0, 21 + hop), 0.84 if man.kind != "cocuk" else 0.72, Color.WHITE, man.turn if int(man.state) == 3 else 0.0, flip)
	if man.kind == "rakip":
		for i: int in int(man.get("pile", 4)):
			k.stamp("mz_eser", (i * 5 + 1) % 15, at - Vector2(2.0 * sin(k.clock * 9.0 + i), 52 + hop + i * STEP), 0.5)


## Başındaki kule: her parça bir öncekinin salınımını geriden izler.
func _pile(list: Array, at: Vector2, sway: float, see := 1.0) -> float:
	var top := at
	# Uzun kule sıkışır, göstergenin altına girmez.
	var gap := clampf((at.y - 84.0) / maxf(1.0, list.size()), 5.0, STEP)
	for i in list.size():
		var item: Dictionary = list[i]
		var large := 0.55
		if k.rule("buyume"):
			large += 0.16 * clampf(float(item.held) / 6.0, 0.0, 1.0)
		if int(item.big) >= 0:
			top.y -= 26.0
		var lean := sway * (i + 1)
		var spot := top + Vector2(lean * 4.0 + lean * absf(lean) * 0.6, 0)
		piece(item, spot - Vector2(0, 8), large, lean * 0.1, see)
		top.y -= 22.0 if int(item.big) >= 0 else gap
	return top.y


func _thief() -> void:
	var me: Dictionary = k.me
	var at: Vector2 = me.at + _shake
	_shadow(at, 16.0, 0.36)
	if k.frozen:
		var fans: int = k.boo_count()
		if fans > 0:
			# Bırakınca kimlerin ödü kopacak?
			var tired: bool = k._bored() or float(me.stone) > 2.4
			var tint := RetroUI.ACCENT_GREEN if fans > 2 or tired else RetroUI.TEXT_LIGHT
			k.draw_set_transform(at, 0.0, Vector2(1.0, 0.45))
			k.draw_arc(Vector2.ZERO, 116.0 + 4.0 * sin(k.clock * 8.0), 0, TAU, 44, Color(tint, 0.75), 3.0)
			k.draw_set_transform(Vector2.ZERO)
			k.text(at + Vector2(0, 34), ("BIRAK! BÖÖ x%d" if fans > 2 or tired else "BÖÖ x%d") % fans, 10, tint)
		_statue(at, me.pose, me.flip, k.worn, float(me.stone), 1.0)
		if float(me.slid) > 0.0:
			for i in 4:
				k.draw_circle(at - me.slide.normalized() * (18.0 + i * 12.0), 7.0 - i, Color(1, 1, 1, 0.5))
		return
	k.draw_set_transform(at, 0.0, Vector2(1.0, 0.36))
	k.draw_arc(Vector2.ZERO, 21.0 + 1.5 * sin(k.clock * 7.0), 0, TAU, 30, RetroUI.ACCENT_GREEN, 3.0)
	k.draw_set_transform(Vector2.ZERO)
	var speed: float = me.vel.length()
	var beat := int(float(me.gait)) % 2
	var hop := 3.0 * absf(sin(float(me.gait) * PI)) if speed > 12.0 else 0.0
	var tint := Color.WHITE if float(me.safe) <= 0.0 or fposmod(k.clock, 0.16) < 0.1 else Color(1, 1, 1, 0.55)
	if float(me.dizzy) > 0.0:
		k.stamp("mz_hirsiz", 3, at - Vector2(0, 22), 0.94, Color.WHITE, sin(k.clock * 26.0) * 0.4)
	else:
		k.stamp("mz_hirsiz", 1 + beat if speed > 12.0 else 0, at - Vector2(0, 22 + hop), 0.94, tint, clampf(me.vel.x * 0.0009, -0.18, 0.18), me.flip)
	var sway: float = -me.vel.x * 0.0018 + 0.05 * sin(k.clock * 5.0) + 0.25 * float(me.sway) * sin(k.clock * 24.0)
	_pile(k.worn, at - Vector2(0, 44 + hop), sway)
	# Hazır karışım: en üstteki iki eser ışıldar.
	var kind: int = k.ready_pair()
	if kind >= 0:
		var top := at - Vector2(0, 52 + hop + clampf((at.y - 128.0) / maxf(1.0, k.worn.size()), 5.0, STEP) * (k.worn.size() - 1.5))
		var glow: Color = Depo.TINT[Depo.PAIRS[kind][0] if kind < 6 else kind - 6]
		k.draw_arc(top, 24.0 + 2.0 * sin(k.clock * 9.0), 0, TAU, 28, glow, 2.5)
		k.text(Vector2(clampf(at.x, 90, 550), maxf(98.0, top.y - 28.0)), "DON: " + Depo.name_of(Depo.entry_of(kind)), 11, glow)
		if kind < 6 and not kind in k.depo.saved:
			for g in Depo.GLUE:
				var dot := Vector2(clampf(at.x, 90, 550) + (g - (Depo.GLUE - 1) * 0.5) * 8.0, maxf(98.0, top.y - 28.0) + 7.0)
				k.draw_circle(dot, 2.3, RetroUI.INK_BLACK)
				k.draw_circle(dot, 1.5, RetroUI.ACCENT_AMBER if g < int(k.depo.glue[kind]) else Color("5c5574"))
	if not k.worn.is_empty():
		k.text(at + Vector2(0, 15), "%d/%d" % [ceili(k.load_now()), int(k.room_for())], 11, RetroUI.ACCENT_AMBER if k.full() else RetroUI.TEXT_LIGHT)


func _statue(at: Vector2, pose: int, flip: bool, pile: Array, t: float, see: float) -> void:
	var rise := 14.0 * minf(1.0, t * 12.0)
	k.stamp("mz_sey", 0, at - Vector2(0, 3), 0.62, Color(1, 1, 1, see))
	var shiver := 0.8 * sin(k.clock * 60.0) if t > 3.2 else 0.0
	k.stamp("mz_hirsiz", pose, at - Vector2(shiver, 22 + rise), 0.94, Color(1, 1, 1, see), 0.0, flip)
	_pile(pile, at - Vector2(0, 42 + rise), 0.0, see)
	if t < 0.16:
		k.draw_circle(at - Vector2(0, 30), 46.0 * (1.0 - t * 4.0), Color(1, 1, 1, 0.7))
	if see >= 1.0 and not pile.is_empty():
		var title: String = MOODS[pile[0].t]
		if pile.size() > 1:
			title = title + " VE " + MOODS[pile.back().t]
		var wide := 14.0 + title.length() * 5.6
		k.box(Rect2(at + Vector2(-wide * 0.5, 9), Vector2(wide, 12)), RetroUI.ACCENT_AMBER, 1.5)
		k.text(at + Vector2(0, 18), title, 8, RetroUI.INK_BLACK, true, 0)


func _copy(copy: Dictionary) -> void:
	var see := clampf((3.0 - float(copy.t)) * 2.0, 0.0, 1.0)
	_shadow(copy.at + _shake, 15.0)
	_statue(copy.at + _shake, copy.pose, copy.flip, copy.pile, 1.0, 0.72 * see)


func _loose(item: Dictionary) -> void:
	var at: Vector2 = item.at + _shake
	_shadow(at, 11.0)
	var fade := 1.0 if int(item.art.big) >= 0 or item.walk or float(item.age) < 9.0 or fposmod(k.clock, 0.2) < 0.12 else 0.35
	if item.walk:
		var beat := sin(k.clock * 14.0 + item.at.x)
		for side: float in [-1.0, 1.0]:
			k.draw_line(at + Vector2(side * 6, -8), at + Vector2(side * 6 + beat * side * 5.0, 1), RetroUI.INK_BLACK, 5.0)
			k.draw_line(at + Vector2(side * 6, -8), at + Vector2(side * 6 + beat * side * 5.0, 1), RetroUI.ACCENT_AMBER, 2.0)
	var turn: float = float(item.age) * 13.0 if item.shot else 0.08 * sin(k.clock * 6.0 + item.at.y)
	piece(item.art, at - Vector2(0, 16.0 + float(item.z)), 0.7, turn, fade)
	if int(item.art.big) >= 0:
		k.draw_arc(at - Vector2(0, 26), 50.0 + 4.0 * sin(k.clock * 8.0), 0, TAU, 40, RetroUI.ACCENT_AMBER, 3.0)
		k.text(at - Vector2(0, 84), "KAP!", 15, RetroUI.ACCENT_AMBER)


func _saved(i: int) -> void:
	var at: Vector2 = k.HOMES[i] + _shake
	var beat: float = maxf(0.0, 1.0 - float(k._auto[i]))
	_shadow(at, 18.0)
	k.stamp("mz_bekci", 15 + int(k.depo.saved[i]), at - Vector2(0, 20 + 5.0 * beat), 0.84 + 0.2 * beat, Color.WHITE, 0.08 * sin(k.clock * 20.0) * beat)


func _big() -> void:
	var at: Vector2 = k.BIG_AT + _shake + Vector2(3.0 * sin(k.clock * 70.0) * signf(float(k.big.hurt)), 0)
	_shadow(at, 38.0, 0.4)
	k.box(Rect2(at + Vector2(-54, -14), Vector2(108, 20)), RetroUI.HEADER_DARK, 2.0)
	k.text(at + Vector2(0, 0), k.BIGS[k.big.n], 8, RetroUI.ACCENT_AMBER, true, 0)
	k.stamp("mz_eser", 16 + int(k.big.n), at - Vector2(0, 50), 1.35)
	var glass := Rect2(at + Vector2(-37, -88), Vector2(74, 75))
	k.draw_rect(glass, Color(RetroUI.SHIELD_BLUE, 0.2))
	k.draw_rect(glass, RetroUI.INK_BLACK, false, 5.0)
	k.draw_rect(glass, RetroUI.SHIELD_BLUE.lightened(0.4), false, 2.0)
	k.draw_line(glass.position + Vector2(8, 26), glass.position + Vector2(26, 8), Color(1, 1, 1, 0.8), 3.0)
	k.draw_line(glass.position + Vector2(8, 38), glass.position + Vector2(38, 8), Color(1, 1, 1, 0.5), 2.0)
	var share := clampf(float(k.big.hp) / float(k.big.most), 0.0, 1.0)
	for i in int((1.0 - share) * 7.0):
		var from := glass.position + Vector2(fposmod(i * 31.0 + 12.0, 70.0), fposmod(i * 23.0 + 14.0, 68.0))
		for n in 4:
			k.draw_line(from, from + Vector2.from_angle(i + n * 1.6) * 14.0, Color.WHITE, 1.5)
	k.gauge(Rect2(at + Vector2(-34, -98), Vector2(68, 6)), share, RetroUI.SHIELD_BLUE)


func _robot() -> void:
	var at: Vector2 = k.robot.at + _shake
	_shadow(at, 30.0)
	k.stamp("mz_bekci", 14, at - Vector2(0, 14.0 + 2.0 * sin(k.clock * 30.0)), 1.35, Color.WHITE if float(k.robot.hurt) <= 0.0 else Color(1, 0.6, 0.6), 0.0, k.robot.vel.x < 0.0)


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
				var eye := at - Vector2(0, 36)
				for side: float in [0.0, PI]:
					var a: float = t * 4.2 + side
					var tip := Vector2.from_angle(a)
					k.draw_colored_polygon(PackedVector2Array([eye, eye + tip.rotated(-0.16) * 236.0, eye + tip.rotated(0.16) * 236.0]), Color(RetroUI.TEXT_LIGHT, 0.5 * (1.0 - share * 0.6)))
					k.draw_line(eye, eye + tip * 230.0, Color(Depo.TINT[0], 1.0 - share * 0.6), 3.0)
				k.draw_circle(eye, 13.0, RetroUI.INK_BLACK)
				k.draw_circle(eye, 11.0, RetroUI.TEXT_LIGHT)
				k.draw_circle(eye + Vector2.from_angle(t * 4.2) * 4.0, 5.0, RetroUI.INK_BLACK)
			1:
				k.stamp("mz_sey", 3, at - Vector2(0, 24.0 + 5.0 * sin(t * 9.0)), 0.8, Color(1, 1, 1, minf(1.0, (1.0 - share) * 4.0)), 0.15 * sin(t * 8.0), act.vel.x < 0.0)
			2:
				for i in 6:
					var r := 170.0 * (1.0 - i / 6.0) * (1.0 - maxf(0.0, (t - 1.05) / 0.45))
					if r < 2.0:
						continue
					k.draw_set_transform(at, 0.0, Vector2(1.0, 0.6))
					k.draw_arc(Vector2.ZERO, r, t * 9.0 + i, t * 9.0 + i + 4.4, 30, RetroUI.INK_BLACK, 11.0)
					k.draw_arc(Vector2.ZERO, r, t * 9.0 + i, t * 9.0 + i + 4.4, 30, Depo.TINT[2] if i % 2 == 0 else RetroUI.TEXT_LIGHT, 7.0)
					k.draw_set_transform(Vector2.ZERO)
				k.draw_set_transform(at, 0.0, Vector2(1.0, 0.6))
				k.draw_circle(Vector2.ZERO, 20.0 * (1.0 - maxf(0.0, (t - 1.05) / 0.45)), RetroUI.INK_BLACK)
				k.draw_set_transform(Vector2.ZERO)
			3:
				_shadow(at, 40.0)
				k.stamp("mz_eser", 4, at - Vector2(0, 36), 1.9, Color.WHITE, act.at.x / 40.0)
			5:
				var way: float = act.way
				for i in 9:
					var y := 172.0 + i * 20.0
					var x: float = at.x + 9.0 * sin(t * 12.0 + i * 1.4)
					k.draw_rect(Rect2(Vector2(x - (150.0 if way > 0.0 else 0.0), y), Vector2(150, 21)), Color(Depo.TINT[2], 0.6 * (1.0 - share * 0.5)))
					k.draw_circle(Vector2(x, y + 10), 13.0, RetroUI.TEXT_LIGHT)
					k.draw_circle(Vector2(x - way * 5.0, y + 12), 10.0, Depo.TINT[2])
			6:
				for i in 11:
					var spot := at + Vector2(-float(act.way) * (i % 4) * 26.0 + (i * 7 % 11), (i % 3 - 1) * 26.0 + i)
					_shadow(spot, 12.0)
					k.stamp("mz_bekci", [7, 9, 11, 12][i % 4] + (int(t * 9.0 + i) % 2 if i % 4 < 2 else 0), spot - Vector2(0, 20 + 5.0 * absf(sin(t * 14.0 + i))), 0.84, Color.WHITE, 0.0, float(act.way) < 0.0)
			7:
				var fall := clampf(t / 0.4, 0.0, 1.0)
				k.draw_set_transform(at, 0.0, Vector2(1.0, 0.4))
				k.draw_circle(Vector2.ZERO, 34.0 * fall, Color(RetroUI.ACCENT_RED, 0.4))
				k.draw_set_transform(Vector2.ZERO)
				k.stamp("mz_eser", 4 + int(act.look), Vector2(at.x, lerpf(-40.0, at.y - 26.0, fall * fall)), 1.3, Color(1, 1, 1, 1.0 - maxf(0.0, (t - 0.45) / 0.17)))
			8:
				for i in 14:
					var a := i * TAU / 14.0 + 0.2
					k.stamp("mz_sey", 5, at - Vector2(0, 14) + Vector2.from_angle(a) * float(act.wide) * share, 0.5, Color(1, 1, 1, 1.0 - share * share), a + t * 9.0)
			9:
				var tall := sin(share * PI)
				k.stamp("mz_sey", 9, at - Vector2(0, 40.0 * tall), 1.7 * maxf(0.2, tall), Color(1, 1, 1, minf(1.0, (1.0 - share) * 3.0)))
			60:
				var hand: Vector2 = (k.me.at - Vector2(0, 34) + _shake).lerp(at, sin(share * PI))
				var root: Vector2 = k.me.at - Vector2(0, 24) + _shake
				var bend: Vector2 = (hand - root).orthogonal() * 0.12
				var line := PackedVector2Array([root, root.lerp(hand, 0.5) + bend, hand])
				k.draw_polyline(line, RetroUI.INK_BLACK, 8.0)
				k.draw_polyline(line, RetroUI.TEXT_LIGHT, 5.0)
				k.stamp("gr_sey", 0, hand, 0.4, Color.WHITE, (hand - root).angle() + PI * 0.5)
				if share > 0.5:
					for item: Dictionary in act.arts:
						piece(item, hand - Vector2(0, 14), 0.6)
			80, 81:
				var to: Vector2 = act.to + _shake
				var spot := at.lerp(to, share) - Vector2(0, 60.0 * sin(share * PI))
				piece(act.art, spot, 0.6, t * 14.0 if int(act.kind) == 80 else 0.0)
			95:
				k.stamp("mz_sey", 6, at - Vector2(4.0 * sin(t * 9.0), 26.0 * share), 0.26, Color(1, 1, 1, 1.0 - share))


func _beams() -> void:
	if not k._is("lazer"):
		return
	for x: float in k.beams:
		var wide := 4.0 + 2.0 * sin(k.clock * 30.0)
		k.draw_rect(Rect2(x - 9, 160, 18, 184), Color(RetroUI.ACCENT_RED, 0.22))
		k.draw_rect(Rect2(x - wide * 0.5, 160, wide, 184), RetroUI.ACCENT_RED.lightened(0.4))
		for y: float in [158.0, 344.0]:
			k.draw_circle(Vector2(x, y), 7.0, RetroUI.INK_BLACK)
			k.draw_circle(Vector2(x, y), 5.0, RetroUI.ACCENT_RED)


## Işık kesilince yalnız fenerler, gözler ve hırsızın çevresi görünür.
func _dark() -> void:
	if not k._is("isik"):
		return
	k.draw_rect(Rect2(0, 22, 640, 338), Color(0.03, 0.02, 0.12, 0.62))
	for man: Dictionary in k.men:
		if man.kind == "bekci" and int(man.state) < 2:
			_torch(man)
			_torch(man)
		if int(man.state) == 3:
			continue
		for side: float in [-4.0, 4.0]:
			k.draw_circle(man.at + _shake + Vector2(side, -32), 2.5, Color.WHITE)
	k.draw_circle(k.me.at + _shake - Vector2(0, 30), 52.0, Color(1.0, 0.95, 0.7, 0.14))
	_thief()


func _finale() -> void:
	if k.finale.is_empty():
		return
	var t: float = k.finale.t
	match int(k.finale.kind):
		0:
			var at: Vector2 = k.finale.at + _shake
			k.draw_set_transform(at, 0.0, Vector2(1.0, 0.5))
			for i in 9:
				var r := 320.0 * (1.0 - fposmod(i / 9.0 + t * 0.35, 1.0))
				if r < 3.0:
					continue
				k.draw_arc(Vector2.ZERO, r, t * 7.0 + i * 0.9, t * 7.0 + i * 0.9 + 3.8, 34, Color(RetroUI.INK_BLACK, 0.8), 14.0)
				k.draw_arc(Vector2.ZERO, r, t * 7.0 + i * 0.9, t * 7.0 + i * 0.9 + 3.8, 34, Depo.TINT[2] if i % 2 == 0 else RetroUI.TEXT_LIGHT, 9.0)
			k.draw_circle(Vector2.ZERO, 34.0, RetroUI.INK_BLACK)
			k.draw_set_transform(Vector2.ZERO)
			for man: Dictionary in k.men:
				_man(man)
			k.stamp("mz_eser", 15, Vector2(320, 94) + _shake + Vector2(0, 4.0 * sin(t * 30.0)), 2.6)
			k.text(Vector2(320, 176), "ŞLUUURP!", int(22 + 5 * sin(t * 12.0)), RetroUI.TEXT_LIGHT)
		1:
			# Bütün eserler bacaklanmış, kapıya koşuyor.
			var way := 1.0 if k.door == 1 else -1.0
			for i in 22:
				var x := fposmod(i * 97.0 + t * way * (240.0 + i % 5 * 34.0), 740.0) - 50.0
				var spot := Vector2(x, 190.0 + i * 23 % 140) + _shake
				var beat := sin(t * 22.0 + i)
				_shadow(spot, 12.0)
				for side: float in [-1.0, 1.0]:
					k.draw_line(spot + Vector2(side * 6, -9), spot + Vector2(side * 6 + beat * side * 7.0, 1), RetroUI.INK_BLACK, 6.0)
					k.draw_line(spot + Vector2(side * 6, -9), spot + Vector2(side * 6 + beat * side * 7.0, 1), RetroUI.ACCENT_AMBER, 3.0)
				k.stamp("mz_eser", i * 3 % 16, spot - Vector2(0, 26.0 + 5.0 * absf(beat)), 0.9, Color.WHITE, 0.12 * beat, way < 0.0)
			k.text(Vector2(320, 120), "KAÇIIIN!", int(24 + 5 * absf(sin(t * 9.0))), RetroUI.ACCENT_AMBER)
		_:
			var beat := fposmod(t, 0.8)
			var drop := 1.0 - clampf(beat / 0.3, 0.0, 1.0) if beat < 0.55 else clampf((beat - 0.55) / 0.25, 0.0, 1.0)
			var spot: Vector2 = k.finale.at + _shake - Vector2(0, 86.0 + 280.0 * drop)
			_shadow(k.finale.at + _shake, 80.0 * (1.0 - drop * 0.6), 0.45)
			k.draw_rect(Rect2(spot.x - 22, 22, 44, maxf(0.0, spot.y - 110.0)), RetroUI.INK_BLACK)
			k.stamp("mz_sey", 4, spot, 4.4, Color.WHITE, 0.05 * sin(t * 40.0) * (1.0 - drop))
			if beat > 0.3 and beat < 0.55:
				k.text(k.finale.at + Vector2(0, 30), "BENİM!", 28, RetroUI.ACCENT_AMBER)


func _joy() -> void:
	if joy <= 0.0:
		return
	for i in 26:
		var x := fposmod(i * 71.0 + 30.0 * sin(k.clock * 2.0 + i), 640.0)
		var y := 24.0 + fposmod(k.clock * (90.0 + i % 5 * 20.0) + i * 47.0, 330.0)
		k.draw_rect(Rect2(x, y, 6, 4), Color(Depo.TINT[i % 4], minf(1.0, joy)))


# ---------------------------------------------------------------- imleç, gösterge, ders

func _cursor() -> void:
	var aim: Vector2 = k.pad.aim
	if k.card >= 0:
		k.stamp("mz_bekci", 15 + k.card, aim, 0.8, Color.WHITE, 0.1 * sin(k.clock * 12.0))
		return
	if not k.finale.is_empty():
		return
	var tint := RetroUI.TEXT_LIGHT if not k.frozen else RetroUI.SHIELD_BLUE
	if not k.frozen and k.me.at.distance_to(aim) > 40.0:
		k.draw_dashed_line(k.me.at + _shake, aim, Color(tint, 0.35), 2.0, 6.0)
	k.draw_arc(aim, 9.0 + 1.5 * sin(k.clock * 6.0), 0, TAU, 22, RetroUI.INK_BLACK, 5.0)
	k.draw_arc(aim, 9.0 + 1.5 * sin(k.clock * 6.0), 0, TAU, 22, tint, 2.5)


func _panel() -> void:
	k.draw_rect(Rect2(0, 22, 640, 3), RetroUI.INK_BLACK)
	var board := Rect2(8, 28, 96, 46)
	k.box(board, RetroUI.HEADER_DARK, 2.0)
	k.stamp("mz_eser", 16 + k.depo.wins % 4, board.position + Vector2(22, 17), 0.62)
	k.text(board.position + Vector2(46, 23), "x%d" % k.depo.wins, 15, RetroUI.ACCENT_AMBER, false, 2)
	k.text(Vector2(56, 68), "CAMI KIR" if not k.big.is_empty() else ("SENDE, KOŞ" if k.has_big() else "BAŞ ESERE %d" % maxi(0, k._to_big)), 8, RetroUI.TEXT_LIGHT, true, 2)
	for i: int in k.depo.opened():
		var at := Vector2(122.0 + 30.0 * i, 42.0)
		k.stamp("mz_simge", 14 + i if k.depo.evolved[i] else i, at, 0.62)
		k.gauge(Rect2(at + Vector2(-11, 15), Vector2(22, 4)), k.depo.share(i), Depo.TINT[i])
		for n: int in k.depo.rank(i):
			k.draw_circle(at + Vector2(-7 + n * 7, 25), 2.6, RetroUI.INK_BLACK)
			k.draw_circle(at + Vector2(-7 + n * 7, 25), 1.8, RetroUI.ACCENT_AMBER)
	for i: int in k.depo.saved.size():
		var at: Vector2 = k.SEATS[i]
		var mate: bool = k.depo.saved.has(5 - int(k.depo.saved[i]))
		k.box(Rect2(at - Vector2(17, 17), Vector2(34, 34)), RetroUI.ACCENT_AMBER if mate and sin(k.clock * 7.0) > 0.0 else RetroUI.HEADER_DARK, 2.0)
		if k.card != int(k.depo.saved[i]):
			k.stamp("mz_bekci", 15 + int(k.depo.saved[i]), at, 0.66)
	if not k.big.is_empty() and k.big_hint > 0.0:
		var a := minf(1.0, k.big_hint * 1.5)
		k.text(k.BIG_AT + Vector2(0, -68), "BEKÇİYİ CAMA ÇARPTIR!", 11, Color(RetroUI.ACCENT_AMBER, a))
	if not k._event.is_empty():
		k.text(Vector2(320, 356), "%s  %d" % [k._event.name, ceili(k._event_left)], 11, Color(str(k._event.tint)))
	if k._is("turist"):
		_flash()


## TURİST KAFİLESİ: halka daralınca flaş çakar. Parlayan yalnız turistlerin makineleridir, ekran beyaza boyanmaz.
func _flash() -> void:
	var fade: float = k.flash_t / 0.45
	for man: Dictionary in k.men:
		if man.has("tour") and fade > 0.0:
			k.draw_circle(man.at + _shake - Vector2(0, 26), 12.0 + 16.0 * (1.0 - fade), Color(1.0, 0.98, 0.82, 0.5 * fade))
	var left: float = clampf(k._turist_t / 2.4, 0.0, 1.0)
	var near: bool = k._turist_t < 0.9
	var tint: Color = RetroUI.ACCENT_GREEN if k.frozen else (RetroUI.ACCENT_AMBER if near else RetroUI.TEXT_LIGHT)
	k.draw_arc(k.me.at + _shake - Vector2(0, 24), 26.0 + 34.0 * left, 0, TAU, 36, Color(tint, 0.9 if near else 0.45), 2.5)
	k.text(Vector2(k.me.at.x, minf(k.me.at.y + 15.0, 342.0)), "FLAŞ: DON!" if near and not k.frozen else "FLAŞ %d" % ceili(k._turist_t), 9, tint)


## İlk ders: esere koş, bekçi gelince don, kapıya kaçır.
func _teach() -> void:
	if k.guided() or k.depo.runs > 5 or not k.finale.is_empty() or k.wild():
		return
	var words := ""
	var chased: bool = k.men.any(func(man: Dictionary) -> bool: return int(man.state) == 1)
	if k.frozen:
		words = "HEYKELSİN! BAKSINLAR, SONRA BIRAK KOŞ"
	elif chased:
		words = "SOL TIKI TUT, DON!"
	elif k.worn.size() < 3:
		words = "FAREYLE ESERLERE KOŞ"
		var best: Dictionary = {}
		for slot: Dictionary in k.slots:
			if not slot.art.is_empty() and (best.is_empty() or slot.home.distance_to(k.me.at) < best.home.distance_to(k.me.at)):
				best = slot
		if not best.is_empty():
			var share := fposmod(k.clock, 0.9) / 0.9
			var goal: Vector2 = best.home - (Vector2.ZERO if best.wall else Vector2(0, 40))
			k.draw_dashed_line(k.me.at, goal, Color(RetroUI.TEXT_LIGHT, 0.85), 3.0, 8.0)
			k.draw_circle(k.me.at.lerp(goal, share), 5.0, RetroUI.ACCENT_AMBER)
	else:
		words = "IŞIĞI YANAN KAPIYA KOŞ"
		k.draw_dashed_line(k.me.at, k.door_at(), Color(RetroUI.ACCENT_GREEN, 0.9), 3.0, 8.0)
	k.text(Vector2(320, 152), words, 14)
