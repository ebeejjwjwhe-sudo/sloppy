extends RefCounted
## Gişenin tümü tek yerel uzayda çizilir. Cebe girince imleç aynı ölçeğin tersini kullanır.
const R := preload("res://scripts/retro_ui_style.gd")
const INK := R.INK_BLACK
const PAPER := R.PANEL_BEIGE
const LIGHT := R.BEVEL_LIGHT
const GOLD := R.ACCENT_AMBER
const GREEN := R.ACCENT_GREEN
const RED := R.ACCENT_RED
const TEAL := R.PEN_TEAL
const HUES := [GREEN, R.SHIELD_BLUE, GOLD, RED]
const ACTION := ["Yedek kol", "Göz kopyala", "Harç al", "Yolcuyu katla"]
const INKS := ["ONAY", "KOPYA", "HARÇ", "BAVUL"]
const NEEDED := ["Kol Bandı", "Mercek", "Bozukluk", "Astar"]
const FAULTS := ["Az kol", "Çok kol", "Az göz", "Çok göz", "Az ayak", "Çok ayak", "Palto"]
const PARTS := ["KOL", "GÖZ", "AYAK"]
const Kase := preload("res://scripts/w3/kat/w3_beyan_kase.gd")
var k: Node2D
var pages: Dictionary = {}
var aim := Vector2.ZERO
var t := 0.0


func prepare() -> void:
	for page: String in ["beyan_yolcu", "beyan_parca", "beyan_kase", "beyan_gise"]:
		pages[page] = W3Art.texture(page)


func _pic(sheet: String, n: int, at: Vector2, scale := 1.0, flip := false, tint := Color.WHITE) -> void:
	var page: Texture2D = pages[sheet]
	if not page:
		return
	var src := W3Art.cell(sheet, n)
	var size := src.size * scale
	var dst := Rect2((at - size * 0.5).round(), size.round())
	if flip:
		dst.size.x *= -1
	k.draw_texture_rect_region(page, dst, src, tint)


func _piece(kind: int, at: Vector2, scale: float, flip := false) -> void:
	_pic("beyan_parca", kind, at, scale, flip)


func _r(x: float, y: float, w: float, h: float, color: Color) -> void:
	k.draw_rect(Rect2(x, y, w, h), color)


func _txt(x: float, y: float, words: String, size := 10, color := LIGHT, outline := 0) -> void:
	k.text(Vector2(x, y), words, size, color, true, outline)


func _stitch(area: Rect2, color: Color) -> void:
	for x in range(int(area.position.x), int(area.end.x) - 4, 7):
		_r(x, area.position.y, 4, 1, color)
		_r(x, area.end.y, 4, 1, color)
	for y in range(int(area.position.y), int(area.end.y) - 4, 7):
		_r(area.position.x, y, 1, 4, color)
		_r(area.end.x, y, 1, 4, color)


func _pocket() -> void:
	_r(0, 22, 640, 338, R.PEN_BLUE.darkened(0.45))
	for i in 64:
		_r(i * 10, 22, 3, 338, Color(R.SHIELD_BLUE, 0.12))
	for side in [-1, 1]:
		_piece(1, Vector2(320 + side * 39, 54), 2.2)
		_piece(0, Vector2(46 if side < 0 else 594, 122 + sin(6*t) * 7), 2.6, side > 0)
	k.box(Rect2(63, 55, 514, 277), R.SHIELD_BLUE.darkened(0.45), 3)
	_stitch(Rect2(68, 60, 504, 267), R.CARDBOARD)
	for x in [70, 570]:
		k.draw_circle(Vector2(x, 61), 5, GOLD)
		k.draw_circle(Vector2(x, 61), 2, R.PEN_GOLD)
	_txt(320, 350, "CEP ŞUBESİ", 11, GOLD, 3)


func _hall() -> void:
	k.draw_texture(pages.beyan_gise, Vector2(0, 22))
	for i in 33:
		var x := fposmod(float(i) * 20 - 32*t, 660) - 10
		k.draw_circle(Vector2(x, 214), 6, INK)
		k.draw_circle(Vector2(x, 214), 4, R.CHIP)
		k.draw_circle(Vector2(x + 2*cos(4*t), 214 + 2*sin(4*t)), 1, R.GRID_BLUE)
	# Kabloyla asılı sıra tabelası.
	for x in [110, 270]:
		_r(x, 22, 2, 22, INK)
	k.box(Rect2(88, 35, 202, 26), R.HEADER_DARK, 2)
	_r(89, 36, 200, 2, R.CHIP)
	_r(89, 58, 200, 2, TEAL)
	for x in [95, 282]:
		k.draw_circle(Vector2(x, 48), 2, GREEN if k.delay <= 0 else GOLD)
	if k._event.is_empty():
		_txt(189, 52, "GÜMRÜK   /   %03d" % k.guest.tag, 13, GOLD)
	else:
		_txt(189, 51, "%s   %d" % [k._event.name, ceili(k.left)], 11, GOLD)
		_r(89, 58, 200 * k.left / k._event.time, 2, GREEN)
	# Çıkış lambaları ve çizgili bariyer.
	k.box(Rect2(13, 107, 21, 94), R.HEADER_DARK)
	for i in 3:
		k.draw_circle(Vector2(23, 119 + i*17), 6, INK)
		k.draw_circle(Vector2(23, 119 + i*17), 4, [RED, GOLD, GREEN][i] if i == (2 if k.delay > 0 else 0) else R.CHIP)
	for i in 4:
		_r(15, 166 + i*8, 17, 4, GOLD)
	var lift := clampf(k.delay / k.duration * 2, 0, 1)
	for i in 10:
		_r(34 + 6*i, 155 - lift*i*5, 7, 9, RED if i % 2 else LIGHT)
	for i in 3:
		_r(458 + i*10, 184, 4, 4, GOLD)
		_r(461 + i*10, 181, 4, 4, GOLD)
		_r(461 + i*10, 187, 4, 4, GOLD)


func _coat(g: Dictionary, at: Vector2, s: float) -> void:
	# Boynun iki yanından bakan küçük yüzler ve düğmeli tek büyük palto.
	var coat := Rect2(at + Vector2(-29, -14)*s, Vector2(58, 43)*s)
	k.box(coat, R.WOOD, s)
	_r(coat.position.x, coat.position.y, 58*s, 6*s, R.CARDBOARD)
	_r(coat.position.x, at.y + 20*s, 58*s, 4*s, R.WOOD.darkened(0.45))
	for side in [-1, 1]:
		var mid := at + Vector2(side*20, 10)*s
		k.box(Rect2(mid + Vector2(-6, 0)*s, Vector2(12, 6)*s), R.BEVEL_DARK, s)
	for j in 4:
		k.draw_circle(at + Vector2(0, 1 + j*6)*s, 1.6*s, GOLD)
	for j in 5:
		var p := at + Vector2((j - 2)*13, -16 - absf(sin(t*4+j))*3)*s
		_pic("beyan_yolcu", (g.face + j + 1)%8, p, s*0.32)
		_piece(1, p - Vector2(0, 1)*s, s*0.21)
	_txt(at.x + 25*s, at.y - 29*s, "x30", 11, GOLD, 3)


func _person(g: Dictionary, center: Vector2, size: float, front: bool) -> void:
	var phase: float = t*4 + g.tag
	var jump := 1.5 * sin(phase)
	if g.mood == 2 or g.boost or k._is("yay"):
		jump -= absf(sin(phase*1.7)) * 9
	var at := center + Vector2(0, jump)
	var done: float = 1.0 - float(k.delay) / k.duration
	var s := size
	if front:
		if k.delay > 0:
			s *= 1.0 - 0.24*sin(done*PI*2.0) * (1.0 - done)
			at.x -= pow(maxf(0.0, (done - 0.65) / 0.35), 2) * 254
		else:
			at.x += 70 * pow(k._slide / 0.24, 2)
			if k.rule("buyume"):
				s *= 1.0 + 0.15 * minf(1.0, k.age/4)
	k.draw_rect(Rect2(at.x - 20*s, 196, 40*s, 4), INK)
	if g.case:
		# Küçülüp kuyruğun başına uçan bavul.
		var fly := smoothstep(0.2, 0.95, done)
		at = center.lerp(Vector2(530, 188), fly) - Vector2(0, 62*sin(PI*fly))
		s = lerpf(size, 0.6, fly)
		_piece(3, at, s*1.8)
		_piece(1, at + Vector2(0, 3*s), s*0.42)
		return
	var legs: int = g.body[2]
	for i in legs:
		var a := Vector2((i - (legs - 1)*0.5) * minf(19, 42.0/legs), 26 + 1.6*sin(phase + i*3))
		_piece(2, at + a*s, s*0.63, i%2 == 0)
	var hands: int = g.body[0]
	for i in hands:
		var side := -1 if i%2 == 0 else 1
		var h := floorf(i/2.0) - (ceilf(hands/2.0)-1)*0.5
		var a := Vector2(side*(29 + 1.4*sin(phase+i)), h*11 + 5 + 1.4*cos(phase+i))
		_piece(0, at + a*s, s*0.83, side < 0)
	if g.crowd:
		_coat(g, at, s)
		s *= 0.59
	_pic("beyan_yolcu", g.face, at, s)
	var eyes: int = g.body[1]
	var cols := clampi(eyes, 1, 3)
	for i in eyes:
		var col := i % cols - (cols-1)*0.5
		var eye_at := at + Vector2(col * (11 if cols == 3 else 14), -3 + (floorf(i/3.0)*8.5 - 4 if eyes > 3 else 0)) * s
		if fposmod(phase, 14.0) > 13.6:
			_r(eye_at.x - 4*s, eye_at.y, 8*s, s, INK)
		else:
			_piece(1, eye_at, s * (0.38 if eyes > 3 else 0.52))
	if g.gold:
		_piece(5, at + Vector2(20, -16)*s, s*0.78)
	if not g.bag.is_empty() and not (not front and k.guest.case and g.tag == k.line[1].tag):
		var bag := at + Vector2(32, 21)*size
		_piece(3, bag, s*1.06)
		_piece(1, bag + Vector2(1, 3)*s, s*0.37)


func _paper() -> void:
	var a: Rect2 = k.PAPER
	var g: Dictionary = k.guest
	k.box(a.grow(5), R.WOOD.darkened(0.3), 2)
	k.box(a, PAPER, 1)
	_r(299, 57, 142, 22, TEAL)
	_txt(369, 72, "BEYAN", 13, LIGHT)
	for x in [302, 432]:
		_r(x, 65, 4, 4, GOLD)
	for i in 13:
		_r(299 + i*11, 255, 6, 4, PAPER)
	if k.building:
		_piece(4, Vector2(369, 138 + 3*sin(t*4)), 3.3)
		_txt(370, 197, "KİŞİSEL EŞYA", 11, INK)
		var pulse := 0.5 + 0.5 * sin(t * 10.0)
		k.draw_rect(a.grow(4.0 + 2.0 * pulse), GOLD.lerp(LIGHT, pulse), false, 3.0)
		var banner := Rect2(266, 26, 208, 22)
		k.box(banner, R.HEADER_DARK, 2)
		k.draw_rect(banner.grow(1.5), GOLD.lerp(RED, pulse), false, 2.0)
		_txt(370, 41, "GİŞEYE KAŞE BAS!", 12, GOLD.lerp(LIGHT, pulse))
	else:
		for j in 3:
			var y := 102 + j*35
			var many: int = g.want[j]
			_r(302, y - 15, 136, 30, LIGHT if j%2 == 0 else R.CARDBOARD.lightened(0.32))
			for n in many:
				_piece(j, Vector2(355 + (n - (many-1)*0.5)*minf(25, 103.0/many), y), minf(1.02, 4.2/many))
			_txt(422, y+5, str(many), 14, R.PEN_RED if g.body[j] != many else R.PEN_GREEN)
		for j in 22:
			_r(303 + j*6, 193, 4, 1, R.BEVEL_DARK)
		if not g.bag.is_empty() or g.flip or g.crowd:
			_txt(369, 206, "ORTAK" if not g.bag.is_empty() else ("TERS" if g.flip else "1 KİŞİ"), 10, R.PEN_RED)
		else:
			for i in 32:
				_r(321 + 3*i, 197, 1 + (i*g.tag)%2, 8, R.PENCIL)
	var pressed: bool = k.delay > 0 and not k.building
	var color: Color = HUES[k.ink if pressed else k.kit.selected]
	k.box(Rect2(304, 212, 132, 37), color.lightened(0.2) if a.has_point(aim) else color)
	_r(304, 245, 132, 4, color.darkened(0.27))
	_pic("beyan_kase", k.ink if pressed else k.kit.selected, Vector2(322, 227 + (3 if pressed else 0)), 0.89)
	_txt(387, 235, "GEÇTİ" if pressed else "KAŞE BAS", 13, INK)
	if pressed:
		var progress: float = 1.0 - k.delay / float(k.duration)
		var pos := Vector2(370, 144 - 49 * maxf(0.0, 1.0 - progress*8))
		k.draw_circle(pos, 33, Color(PAPER, 0.93))
		k.draw_circle(pos, 32, R.PEN_RED, false, 3)
		k.draw_circle(pos, 27, R.PEN_RED, false, 1)
		_txt(370, pos.y+4, INKS[k.ink], 12, R.PEN_RED)
		if progress < 0.29:
			_pic("beyan_kase", k.ink, pos - Vector2(0, 22), 2)
	elif k._first():
		var x := 288.0 + 5*sin(t*8)
		_piece(0, Vector2(x, 230), 1.45)


func _wall() -> void:
	var a: Rect2 = k.WALL
	k.box(a, R.PANEL_BIOS if not a.has_point(aim) else R.BEVEL_COOL)
	_stitch(a.grow(-3), R.BEVEL_COOL.lightened(0.2))
	if k._is("mufettis") and not k.approved and k.ask >= 0:
		k.draw_rect(a.grow(-1), GOLD.lerp(LIGHT, 0.5 + 0.5 * sin(t * 9.0)), false, 2.0)
		_piece(k.ask, Vector2(476, 254), 1.2)
		_txt(552, 249, "MÜFETTİŞ: %s TAK" % PARTS[k.ask], 10, GOLD)
		_txt(552, 265, "Tepsiden yolcuya sürükle", 8)
	elif k.emsal_pace() > 1.0 and (k.kit.wall < 0 or k.kit.wall != k.fault(k.guest)):
		_pic("beyan_kase", k.kit.selected, Vector2(481, 254))
		_txt(552, 249, "MÜFETTİŞ > " + INKS[k.kit.selected], 10, GOLD)
		_txt(552, 265, "HERKESE 2x", 9, GOLD)
		if k.delay <= 0 and not k.guest.flip:
			k.gauge(Rect2(466, 271, 150, 3), k.age * (1.0 + k.up("raptiye")) * 2.0 / 1.06, GOLD)
	elif k.kit.wall < 0:
		_txt(541, 250, "EMSAL AS", 11, GOLD)
		_txt(541, 266, "Sağ tıkla kararı as", 9)
	else:
		_pic("beyan_kase", k.kit.order, Vector2(481, 254))
		_txt(552, 249, FAULTS[k.kit.wall] + " > " + INKS[k.kit.order], 10, GOLD)
		_txt(552, 265, "İndir" if a.has_point(aim) else ("MÜFETTİŞ 2x" if k.emsal_pace() > 1.0 else "EMSAL ASILI"), 9, GOLD if k.emsal_pace() > 1.0 else GREEN)
		if k.kit.wall == k.fault(k.guest) and k.delay <= 0 and not k.guest.flip:
			var pace: float = k.emsal_pace()
			k.gauge(Rect2(466, 271, 150, 3), k.age * (1.0 + k.up("raptiye")) * pace / 1.06, GOLD if pace > 1.0 else GREEN)


func _tray() -> void:
	k.box(Rect2(14, 231, 263, 48), R.WOOD.darkened(0.55))
	_r(17, 235, 257, 39, R.PANEL_BIOS)
	_stitch(Rect2(20, 237, 250, 34), R.BEVEL_COOL)
	if k.tray.is_empty() and k.held.is_empty():
		_txt(145, 259, "PARÇA TEPSİSİ", 11, R.TEXT_DIM)
	for i in k.tray.size():
		var at: Vector2 = k.part_at(i)
		var p: Dictionary = k.tray[i]
		if k._is("mufettis") and not k.approved and p.kind == k.ask:
			k.draw_circle(at, 14 + 2 * sin(t * 9.0), GOLD)
		if at.distance_to(aim) < 17:
			k.draw_circle(at, 15, GOLD)
		if p.t > 0.6:
			for j in [-1,1]:
				_r(at.x + 4*j, at.y+8, 3, 4+sin(t*10+p.seed)*2*j, LIGHT)
		_piece(p.kind, at, 1.1)


func _plan() -> void:
	# İki renkli mürekkep yuvaları. Karşı rengini bulmuş çift son kaşeyi yakar.
	var kit: RefCounted = k.kit
	var p: int = kit.pair(kit.under, kit.selected)
	if p < 0:
		return
	k.box(Rect2(13, 65, 110, 36), R.HEADER_DARK)
	_pic("beyan_kase", kit.under, Vector2(31, 77), 0.65)
	_txt(48, 82, "+", 10)
	_pic("beyan_kase", kit.selected, Vector2(65, 77), 0.65)
	_txt(82, 82, ">", 10)
	var idx := p
	var words := "ÇİFT" if p >= 6 else "TEPKİME"
	if p < 6 and kit.rank(kit.under) >= 2 and kit.rank(kit.selected) >= 2:
		if kit.glue[p] == 0:
			words = "KAYNAŞMA 1/2"
		elif kit.ready[5-p]:
			words = "SON KAŞE!"
			idx = 20 + mini(p, 5-p)
		else:
			words = "KAYNAŞMA"
			idx = 14 + p
	if k.game.progress.dex.has("beyan:" + Kase.DEX[idx].id):
		_pic("beyan_kase", idx+4, Vector2(103, 77), 0.69)
	else:
		_txt(103, 82, "?", 13, GOLD)
	_txt(68, 97, words, 9, GOLD if idx >= 14 else R.TEXT_DIM)


func _rack() -> void:
	var kit: RefCounted = k.kit
	var hint := "Belgeye tıkla. Sekiz koldan ikisi kalsın!"
	var first: bool = k._first()
	if not first:
		hint = "Parçayı yolcuya sürükle. Mürekkebi değiştir, kaşeleri karıştır."
		if k.served > 6:
			hint = "1-4  Kaşe seç      •      Sağ tık  Kararı as      •      Parçayı yolcuya sürükle"
		if not k._event.is_empty():
			hint = k._event.text
		if k.delay <= 0 and kit.under >= 0:
			for p in 6:
				if kit.ready[5-p]:
					var a: int = Kase.PAIRS[p][0]
					var b: int = Kase.PAIRS[p][1]
					hint = "Son kaşe için " + INKS[a] + " + " + INKS[b] + (" kaynaştır." if kit.glue[p] < 1 else " bas!")
					if kit.under in [a, b]:
						break
		if k.guest.mood >= 0:
			hint = ["TUTKAL   •   Fazladan bir kol tepsiye döner.", "MERAKLI   •   Sıradaki yolcuya göz çıkar.", "ZIPZIP   •   Sıradakinin ayağı dörde çıkar."][k.guest.mood]
	for i in (1 if first else 4):
		var a: Rect2 = k.slot(i)
		var x := a.get_center().x
		var y := a.position.y
		var hover := a.has_point(aim)
		var active: bool = kit.selected == i
		var color: Color = HUES[i]
		var mix: int = kit.pair(kit.under, i)
		if active:
			k.box(a.grow(3), GOLD, 1)
		k.box(a, R.CHIP if hover else R.HEADER_DARK, 1)
		_r(a.position.x, y, a.size.x, 3, color)
		if not first:
			_txt(x-65, y+17, str(i+1), 10, GOLD)
			if mix >= 0 and mix < 6 and kit.ready[5-mix]:
				_txt(x-65, y+33, "!", 12, GOLD, 2)
		_pic("beyan_kase", 14 + i if kit.evolved[i] else i, Vector2(x-43, y+22), 0.97)
		_txt(x+9, y+18, INKS[i], 11, color)
		_txt(x+10, y+33, ACTION[i], 9, LIGHT)
		if not first:
			_txt(x+57, y+17, "S%d" % kit.rank(i), 9, GOLD if kit.evolved[i] else R.TEXT_DIM)
			var share := float(kit.xp[i])/5.0 if kit.xp[i] < 5 else float(kit.xp[i]-5)/11.0
			k.gauge(Rect2(x-68, y+40, 136, 3), share, color)
		if hover and not first:
			var p: int = kit.pair(kit.under, i)
			hint = Kase.RECIPES[i].does
			if p >= 0:
				var idx := p
				if p < 6 and kit.glue[p] >= 1:
					idx = 20 + mini(p, 5-p) if kit.ready[5-p] else 14 + p
				var row: Dictionary = Kase.DEX[idx]
				var known: bool = k.game.progress.dex.has("beyan:" + row.id)
				hint = (row.name + "   •   " + row.text) if known else ("Yeni tarif   •   " + Kase.RECIPES[idx+4].how)
			if kit.rank(i) == 3 and not kit.evolved[i]:
				hint += "    Evrim için " + NEEDED[i]
	if k.building:
		hint = "Gişeyi beyan etti! Kaşe bas, cebine gir."
	elif not k.held.is_empty():
		hint = "Yolcunun üstüne bırak!"
	_r(0, 342, 640, 18, INK)
	_txt(320, 355, hint, 10, GOLD if k.building else LIGHT)


func draw(host: Node2D) -> void:
	k = host
	t = k.clock
	aim = k.cursor()
	var scale: float = 1.0 - 0.24*k.pocket
	var shake: Vector2 = k.shift()
	if k.pocket > 0.0:
		k.draw_set_transform(shake)
		_pocket()
	k.draw_set_transform(k.screen_at(Vector2.ZERO) + shake, 0, Vector2.ONE * scale)
	_hall()
	if not k._first():
		for i in [2, 1]:
			var place: Vector2 = k.queue_at(i)
			_person(k.line[i], place, 0.96, false)
			if k.line[i].pending >= 0:
				_pic("beyan_kase", k.line[i].pending, place + Vector2(-25, -24), 0.6)
	if not k.guest.case:
		_person(k.guest, k.TARGET, 1.74, true)
	if k.building:
		_piece(4, Vector2(244, 117), 2.4)
	if not k.held.is_empty():
		k.draw_rect(k.PERSON, GREEN, false, 2)
		k.draw_rect(k.WAITING, GREEN, false, 2)
	if k.label_time > 0 and (k.delay > 0 or not k.guest.crowd):
		_txt(149, 80, k.label, 12, GOLD, 4)
	elif not k.building:
		_plan()
	_paper()
	if k.guest.case:
		_person(k.guest, k.TARGET, 1.74, true)
	_wall()
	_rack()
	_tray()
	if not k.held.is_empty():
		_piece(k.held.kind, aim, 1.48)
	k.draw_set_transform(Vector2.ZERO)

