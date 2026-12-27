class_name W3TrackEk
extends W3TrackKat4
## Bütün parkurların ortak ekleri: kovalayan, ekranın döndüğü yer, dev olma, kırılan tuğla ve cep kartı.
##   kovala baş son eksen alt üst hız eşik kılık kayıt   arkadan gelen. eksen "a" ya da "v"; Disket eşiği geçince baştan sona yürür, değdiğini düşürür.
##                                                kayıt: yalnız bu kadar kayıt noktası alınmışken uyanır. kılık: mavi (mavi ekran), el (müze bekçisi), sil (System32 siliniyor)
##   ters a v w h                                 içinde yerçekimi tavana çeker
##   tugla a v w h                                duvardır; dev Disket ya da ROKET.DLL kırar
##   dll a v tur [sn]                             sn yazılırsa kart harcandıktan o kadar sonra yeniden doğar (öğreten parkurlar)

const GIANT_TIME := 4.5
const RUSH_TIME := 3.0
## Kovalayan bu kadar geride kalınca hızlanır: hep ekranın kenarında durur.
const LEASH := 200.0
const DEEP := 70.0

var bricks: Array[Dictionary] = []
var flips: Array[Rect2] = []
var chases: Array[Dictionary] = []
var giant := 0.0
var rush := 0.0
## GÖRMEDİM SAY: turda bir kez çukur geri fırlatır.
var chance := false
## Robot ödülsüz koşar: parkur PANİK AYAK, GÖRMEDİM SAY ve cep olmadan da bitmelidir.
var bare := false
var _cp_pocket: Array[String] = []


func _build() -> void:
	super._build()
	for part: Array in info.parts:
		match part[0]:
			"kovala":
				chases.append({"axis": part[3], "from": float(part[1]), "to": float(part[2]), "lo": float(part[4]), "hi": float(part[5]), "speed": float(part[6]), "go": float(part[7]), "look": part[8], "stop": int(part[9]), "at": float(part[1]), "on": false, "done": false})
			"ters":
				flips.append(slab(part[1], part[2] + part[4], part[3], part[4]))
			"tugla":
				bricks.append({"box": slab(part[1], part[2], part[3], part[4]), "gone": false})


func flips_at(at: Vector2) -> bool:
	for box in flips:
		if box.has_point(at):
			return true
	return false


# ---------------------------------------------------------------- tur

func begin() -> void:
	super.begin()
	pocket = [] as Array[String] if bare else game.progress.pocket_ready()
	_cp_pocket = pocket.duplicate()
	chance = not bare and game.progress.can_move("sans")
	_reset()


func fail() -> void:
	super.fail()
	pocket = _cp_pocket.duplicate()
	_reset()


func carry() -> void:
	super.carry()
	_reset()


func finish() -> void:
	pocket.clear()
	super.finish()
	_reset()


# Kırılan, ezilen ve kovalayan yerine döner.
func _reset() -> void:
	giant = 0.0
	rush = 0.0
	for item in bricks:
		item.gone = false
	for item in chases:
		item.on = false
		item.done = false
		item.at = item.from
	for list: Array[Dictionary] in [movers, punches]:
		for item in list:
			if item.get("smashed", false):
				item.smashed = false
				item.gone = 0.0


func _delete_more(kind: String, me: W3PlayerKat4) -> void:
	if kind != "dev":
		return
	giant = GIANT_TIME
	me._dash_rest = 0.0
	me._spare = me.spares()
	me.vel.y = minf(me.vel.y, -190.0)
	me._boost = true
	game.audio.play("buyuk")
	game.jolt(4.0, 0.25)
	game.freeze(0.08)


## Dev olan tuzağı ezer.
func hurt(item: Dictionary) -> bool:
	if giant <= 0.0:
		return super.hurt(item)
	item.smashed = true
	item.gone = 999.0
	var at: Vector2 = item.at if item.has("at") else (item.box as Rect2).get_center()
	_crush(at)
	return false


func _crush(at: Vector2) -> void:
	game.audio.play("kirildi", randf_range(0.8, 1.1))
	game.jolt(3.0, 0.14)
	game.fx.burst(at, RetroUI.CARDBOARD, 12, 190.0)
	game.cilgin.flair(0.2)


func solids(near: Rect2) -> Array[Rect2]:
	var result := super.solids(near)
	if _breaks():
		return result
	for item in bricks:
		if not item.gone and item.box.intersects(near):
			result.append(item.box)
	return result


func _breaks() -> bool:
	return giant > 0.0 or (game.player as W3PlayerKat4).rocket > 0.0


func move(delta: float) -> void:
	super.move(delta)
	rush = maxf(0.0, rush - delta)
	if giant > 0.0:
		giant -= delta
		if giant <= 0.0:
			game.audio.play("don_biter", 0.8)
			game.fx.ring(game.player.center(), RetroUI.CARDBOARD, 40.0, 0.3)
	for item in dlls:
		if item.taken and item.again > 0.0 and not (item.kind in hand):
			item.left += delta
			if item.left >= item.again:
				item.left = 0.0
				item.taken = false
	for item in chases:
		_chase(item, delta)


func _chase(item: Dictionary, delta: float) -> void:
	if not running or item.done:
		return
	var me := game.player
	var a := along(me.position.x)
	var v := over(me.position.y)
	var mine: float = a if item.axis == "a" else v
	var other: float = v if item.axis == "a" else a
	var way := signf(item.to - item.from)
	if not item.on:
		if stop == item.stop and other > item.lo - 20.0 and other < item.hi and (mine - item.go) * way > 0.0 and (item.to - mine) * way > 0.0:
			item.on = true
			item.at = item.from
			game.audio.play("boss_mavi" if item.look != "el" else "boss_ciglik", 0.9)
			game.jolt(5.0, 0.4)
			game.fx.word(me.center() - Vector2(0, 40), {"mavi": "MAVİ EKRAN GELİYOR! KAÇ!", "el": "BEKÇİ SENİ GÖRDÜ!", "sil": "SYSTEM32 SİLİNİYOR!"}[item.look], RetroUI.ACCENT_RED, 13, 1.4)
		return
	if world_freeze > 0.0:
		return
	var gap: float = (mine - item.at) * way
	item.at = move_toward(item.at, item.to, item.speed * (1.0 + clampf((gap - LEASH) / 60.0, 0.0, 1.5)) * delta)
	if absf(item.at - item.to) < 0.5:
		item.done = true
		item.on = false
		game.fx.ring(me.center(), RetroUI.ACCENT_GREEN, 50.0, 0.4)
		game.fx.word(me.center() - Vector2(0, 40), {"mavi": "YENİDEN BAŞLATILDI", "el": "BEKÇİ YORULDU", "sil": "SİLİNECEK BİR ŞEY KALMADI"}[item.look], RetroUI.ACCENT_GREEN, 11, 1.2)
		return
	if not game.quiet and gap < 330.0:
		game.audio.play("el_yuru" if item.look == "el" else "ray_kay", 0.7, 190, 4.0 - gap * 0.03)
		if gap < 130.0:
			game.jolt(1.6, 0.08)


## Kovalayanın kapladığı yer: başladığı yerin gerisinden önüne kadar her yer. Boyalı olan her yer yakalar.
func chase_box(item: Dictionary) -> Rect2:
	var back: float = item.from - signf(item.to - item.from) * DEEP
	var low: float = minf(back, item.at)
	var deep := absf(item.at - back)
	if item.axis == "a":
		return slab(low, item.hi, deep, item.hi - item.lo)
	return slab(item.lo, low + deep, item.hi - item.lo, deep)


func touch(delta: float) -> void:
	var me := game.player
	var body := me.box()
	if running:
		if chance and over(me.position.y) <= float(info.pit) + 12.0 and not flips_at(me.center()):
			chance = false
			me.position.y = spot(0.0, float(info.pit) + 14.0).y
			me.bounce(74.0 - float(info.pit))
			game.audio.play("dll_zipla", 0.8)
			game.fx.ring(me.center(), RetroUI.SHIELD_BLUE, 46.0, 0.35)
			game.fx.word(me.center() - Vector2(0, 26), "GÖRMEDİM SAY", RetroUI.SHIELD_BLUE, 12, 1.0)
			return
		for item in chases:
			if item.on and body.grow(-3.0).intersects(chase_box(item)):
				fail()
				return
		if _breaks():
			for item in bricks:
				if not item.gone and body.grow(4.0).intersects(item.box):
					item.gone = true
					_crush(item.box.get_center())
			if me.landed > 150.0:
				game.jolt(4.0, 0.16)
				game.fx.dust(me.position, 0.0, 10)
	var before := stop
	super.touch(delta)
	if running and stop > before:
		_cp_pocket = pocket.duplicate()
		if not bare and game.progress.can_move("panik"):
			rush = RUSH_TIME


# ---------------------------------------------------------------- çizim

func _draw() -> void:
	super._draw()
	if game == null or game.quiet:
		return
	var near := game.view.grow(90.0)
	for box in flips:
		if box.intersects(near):
			_draw_flip(box.intersection(near))
	for item in bricks:
		if not item.gone and item.box.intersects(near):
			_draw_bricks(item.box)
	for item in chases:
		if item.on:
			_draw_chase(item, near)
	if giant > 0.0 and running:
		var me := game.player
		draw_arc(me.center() - Vector2(0, 16), 44.0, -PI * 0.5, -PI * 0.5 + TAU * giant / GIANT_TIME, 32, RetroUI.INK_BLACK, 5.0)
		draw_arc(me.center() - Vector2(0, 16), 44.0, -PI * 0.5, -PI * 0.5 + TAU * giant / GIANT_TIME, 32, RetroUI.ACCENT_AMBER if giant > 1.2 or fmod(clock, 0.2) < 0.1 else RetroUI.ACCENT_RED, 2.6)


# Ekranın döndüğü yer: yukarı kayan oklar, kesik kenar.
func _draw_flip(box: Rect2) -> void:
	draw_rect(box, Color(RetroUI.ACCENT_AMBER, 0.07))
	for i in int(box.size.x / 34.0) + 1:
		for k in int(box.size.y / 54.0) + 1:
			var x := snappedf(box.position.x, 34.0) + i * 34.0
			var y := box.end.y - fposmod(k * 54.0 + clock * 46.0 + (i % 2) * 27.0, box.size.y)
			if x > box.position.x + 4.0 and x < box.end.x - 4.0:
				draw_polyline(PackedVector2Array([Vector2(x - 5, y + 5), Vector2(x, y), Vector2(x + 5, y + 5)]), Color(RetroUI.ACCENT_AMBER, 0.38), 1.6)
	var y := box.position.y
	while y < box.end.y:
		for x: float in [box.position.x, box.end.x - 2.0]:
			draw_rect(Rect2(x, y, 2, 6), Color(RetroUI.ACCENT_AMBER, 0.6))
		y += 11.0


func _draw_bricks(box: Rect2) -> void:
	draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
	draw_rect(box, RetroUI.WOOD)
	var row := 0
	var y := box.position.y
	while y < box.end.y - 1.0:
		var tall := minf(12.0, box.end.y - y)
		var x := box.position.x - (row % 2) * 11.0
		while x < box.end.x:
			var left := maxf(x, box.position.x)
			var cell := Rect2(left, y, minf(x + 21.0, box.end.x) - left, tall - 1.0)
			if cell.size.x > 1.0:
				draw_rect(cell, RetroUI.CARDBOARD)
				draw_rect(Rect2(cell.position, Vector2(cell.size.x, 2.0)), RetroUI.BEVEL_LIGHT)
			x += 22.0
		y += 12.0
		row += 1
	_label(box.get_center() + Vector2(0, 5), "72", 15, RetroUI.STICKER)


func _draw_chase(item: Dictionary, near: Rect2) -> void:
	var way := signf(item.to - item.from)
	var front := chase_box(item)
	# Arkası ekran dışına kadar doludur.
	var full := front
	if item.axis == "a":
		var push := way * side
		full = Rect2(near.position.x, front.position.y, front.end.x - near.position.x, front.size.y) if push > 0.0 else Rect2(front.position.x, front.position.y, near.end.x - front.position.x, front.size.y)
	else:
		full = Rect2(front.position.x, front.position.y, front.size.x, maxf(front.size.y, near.end.y - front.position.y))
	if full.size.x <= 0.0 or full.size.y <= 0.0:
		return
	match item.look:
		"el":
			_draw_guard(item, full, way * side)
		"sil":
			_draw_wipe(item, full, near, way)
		_:
			_draw_blue(item, full, near, way)


func _edge(item: Dictionary, full: Rect2, way: float) -> Array[Vector2]:
	if item.axis == "v":
		return [full.position, Vector2(full.end.x, full.position.y)]
	if way * side > 0.0:
		return [Vector2(full.end.x, full.position.y), full.end]
	return [full.position, Vector2(full.position.x, full.end.y)]


func _draw_blue(item: Dictionary, full: Rect2, near: Rect2, way: float) -> void:
	draw_rect(full, RetroUI.PEN_BLUE)
	var edge := _edge(item, full, way)
	var steps := maxi(3, int(edge[0].distance_to(edge[1]) / 14.0))
	# Titreyen piksel kenarı
	for i in steps:
		var at := edge[0].lerp(edge[1], (i + 0.5) / steps)
		var out := (6.0 + 5.0 * sin(clock * 13.0 + i * 2.1)) * way
		var size := Vector2(absf(out) + 3.0, 14.0) if item.axis == "a" else Vector2(14.0, absf(out) + 3.0)
		var push := Vector2(out * side, 0.0) if item.axis == "a" else Vector2(0.0, -absf(out))
		if near.has_point(at):
			draw_rect(Rect2(at + push * 0.5 - size * 0.5, size), RetroUI.SHIELD_BLUE if i % 2 == 0 else RetroUI.STICKER)
	draw_line(edge[0], edge[1], RetroUI.STICKER, 3.0)
	var seen := full.intersection(game.view)
	if seen.size.x > 44.0 and seen.size.y > 40.0:
		var at := seen.get_center() if item.axis == "v" else Vector2(seen.get_center().x, clampf(game.player.position.y - 30.0, seen.position.y + 26.0, seen.end.y - 20.0))
		_label(at, ":(", 26, RetroUI.STICKER)
		if seen.size.x > 120.0:
			_label(at + Vector2(0, 17), "Bilgisayarında bir sen oluştu", 8, RetroUI.STICKER)
			_label(at + Vector2(0, 29), "%%%d siliniyor" % int(100.0 * clampf(inverse_lerp(item.from, item.to, item.at), 0.0, 1.0)), 8, RetroUI.GRID_BLUE)


# Müzenin gece bekçisi: beş parmağının üstünde koşan dev el.
func _draw_guard(item: Dictionary, full: Rect2, face: float) -> void:
	draw_rect(full, Color(RetroUI.INK_BLACK, 0.55))
	var front := full.end.x if face > 0.0 else full.position.x
	var foot := full.end.y
	var hop := absf(sin(clock * 11.0)) * 7.0
	for i in 7:
		draw_rect(Rect2(front - face * (i * 7.0 + 7.0) - 3.5, full.position.y, 7.0, full.size.y), Color(RetroUI.INK_BLACK, 0.5 * (1.0 - i / 7.0)))
	var page := W3Art.texture("alti_parmak")
	if page == null:
		return
	var wide := page.get_width() / 7.0
	var big := clampf(full.size.y / page.get_height(), 1.4, 2.6)
	var size := Vector2(wide, page.get_height()) * big
	var at := Vector2(front - face * size.x * 0.42, clampf(game.player.position.y + 10.0, full.position.y + size.y * 0.8, foot) - hop)
	draw_set_transform(at, 0.05 * face * sin(clock * 11.0), Vector2(face, 1.0))
	draw_texture_rect_region(page, Rect2(Vector2(-size.x * 0.5, -size.y), size), Rect2(int(clock * 14.0) % 6 * wide, 0, wide, page.get_height()))
	draw_set_transform(Vector2.ZERO)
	_label(at + Vector2(0, -size.y - 4.0), ["DUR!", "DOKUNMA YASAK!", "BİLETİN NEREDE?", "FLAŞ KAPALI!"][int(clock * 0.7) % 4], 12, RetroUI.ACCENT_RED)


# System32: kopan pencereler ve kırmızı silme çizgisi.
func _draw_wipe(item: Dictionary, full: Rect2, near: Rect2, way: float) -> void:
	draw_rect(full, RetroUI.INK_BLACK)
	var edge := _edge(item, full, way)
	for i in 26:
		var roll := absi(hash(i * 71))
		var t := fposmod(clock * (0.5 + roll % 5 * 0.12) + i * 0.137, 1.0)
		var root := edge[0].lerp(edge[1], (roll % 97) / 97.0)
		var push := Vector2(-way * side, 0.0) if item.axis == "a" else Vector2.DOWN
		var at := root + push * t * 170.0 + Vector2(0, t * t * 60.0)
		if near.has_point(at):
			var size := Vector2(16 + roll % 14, 11 + roll % 9) * (1.0 - 0.6 * t)
			draw_set_transform(at, t * 5.0 * (1 if roll % 2 == 0 else -1))
			draw_rect(Rect2(-size * 0.5, size), Color(RetroUI.PANEL_BEIGE, 1.0 - t))
			draw_rect(Rect2(-size * 0.5, Vector2(size.x, 4)), Color(RetroUI.ACCENT_RED, 1.0 - t))
			draw_set_transform(Vector2.ZERO)
	draw_line(edge[0], edge[1], RetroUI.ACCENT_RED, 7.0)
	draw_line(edge[0], edge[1], RetroUI.ACCENT_AMBER if fmod(clock, 0.12) < 0.06 else RetroUI.STICKER, 2.5)
	var seen := full.intersection(game.view)
	if seen.size.x > 60.0 and seen.size.y > 34.0:
		var at := Vector2(seen.get_center().x, clampf(game.player.position.y - 30.0, seen.position.y + 20.0, seen.end.y - 16.0)) if item.axis == "a" else seen.get_center()
		_label(at, "%s siliniyor" % ["kernel32.dll", "ses.dll", "zemin.dll", "hatiran.dll", "sen.exe"][int(clock * 2.0) % 5], 9, RetroUI.ACCENT_RED)
