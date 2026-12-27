class_name W3TrackKat4
extends W3Track
## 4. Kat "Program Dosyaları".
## Yükleme çubuğu rayları (RAY), birbirine giren iki program (KAVGA) ve KIRIK .DLL DESTESİ (en çok 2 ayrı kart).
## Alışveriş, tur, kayıt, kopya ve standart parçalar W3Track'te kalır.

const TRACKS := preload("res://scripts/w3/w3_tracks_kat4.gd")
const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const THIN := preload("res://assets/fonts/sloppy.ttf")

const MAX_HAND := 2
const ROCKET_TIME := 0.28
const ROCKET_SPEED := 520.0
const JUMP_DLL_HEIGHT := 156.0
const FREEZE_HOP := 42.0
const FREEZE_WORLD := 1.5
const FREEZE_PAD_LIFE := 3.8
const FREEZE_PAD_SIZE := Vector2(64.0, 10.0)
const MAX_FREEZE_PADS := 2
## Odak penceresi ve darbe uyarısının duyulduğu uzaklık; uyarının darbeden kaç sn önce geldiği.
const FOCUS_EAR := 260.0
const PUNCH_EAR := 220.0
const PUNCH_WARN := 0.26

var dlls: Array[Dictionary] = []
var rails: Array[Dictionary] = []
var clashes: Array[Dictionary] = []
var focuses: Array[Dictionary] = []
var punches: Array[Dictionary] = []
var frozen_pads: Array[Dictionary] = []
var hand: Array[String] = []
## Tura cepte başlayan kartlar; eldekiler bitince silinir.
var pocket: Array[String] = []
var fight_clock: float = 0.0
var world_freeze: float = 0.0
var rail: int = -1
var rail_cool: float = 0.0
var last_dll: String = ""
var swap_flash: float = 0.0
var _cp_hand: Array[String] = []
var _cp_taken: int = 0


func setup(to_game: W3Game, to_room: W3Room) -> void:
	if to_room.index < W3Tracks.LIST.size():
		super.setup(to_game, to_room)
		return
	game = to_game
	room = to_room
	index = room.index
	info = TRACKS.data(index)
	name = "Parkur_" + room.data.id
	side = room.data.side()
	_floor = room.data.floor_y()
	_zero = room.data.inward(room.data.area.size.x + 8.0 + W3Tracks.PLAZA)
	var wide: float = W3Tracks.PLAZA + 8.0 + float(info.far)
	area = Rect2(
		room.data.inward(room.data.area.size.x) - (wide if side < 0 else 0.0),
		_floor - float(info.top),
		wide,
		float(info.top) - float(info.pit)
	)
	_heads.resize(W3Tracks.MOST_COPIES + 1)
	_heads.fill(0.0)
	_build()


func _build() -> void:
	super._build()
	for part: Array in info.parts:
		var kind: String = str(part[0])
		match kind:
			"dll":
				dlls.append({"at": spot(float(part[1]), float(part[2])), "kind": str(part[3]), "taken": false, "again": float(part[4]) if part.size() > 4 else 0.0, "left": 0.0})
			"ray":
				rails.append({
					"a": float(part[1]),
					"v": float(part[2]),
					"w": float(part[3]),
					"dv": float(part[4]),
					"speed": float(part[5]),
					"launch": float(part[6]) if part.size() > 6 else 0.0,
					"fill": 0.0,
				})
			"kavga":
				var box: Rect2 = slab(float(part[1]), float(part[2]), float(part[3]), float(part[4]))
				clashes.append({
					"box": box,
					"home": box.position,
					"way": Vector2(float(part[5]) * side, -float(part[6])),
					"pace": float(part[7]),
					"phase": float(part[8]),
					"team": int(part[9]),
					"impact": 0.0,
				})
			"odak":
				focuses.append({
					"box": slab(float(part[1]), float(part[2]), float(part[3]), 14.0),
					"pace": float(part[4]),
					"phase": float(part[5]),
					"team": int(part[6]),
					"active": true,
					"warn": false,
					"ratio": 1.0,
				})
			"darbe":
				var pbox: Rect2 = slab(float(part[1]), float(part[2]) + float(part[4]), float(part[3]), float(part[4]))
				punches.append({
					"box": pbox,
					"home": pbox.position,
					"way": Vector2(float(part[5]) * side, -float(part[6])),
					"pace": float(part[7]),
					"phase": float(part[8]),
				})
	sync_pieces()
	if not game.quiet:
		z_index = 9
		material = W3Art.bright()


func _clear() -> void:
	hand.clear()
	_cp_hand.clear()
	_cp_taken = 0
	frozen_pads.clear()
	fight_clock = 0.0
	world_freeze = 0.0
	rail = -1
	rail_cool = 0.0
	last_dll = ""
	swap_flash = 0.0
	for item: Dictionary in dlls:
		item.taken = false
	for item: Dictionary in rails:
		item.fill = 0.0
	sync_pieces()


func dll_mask() -> int:
	var mask: int = 0
	for i in dlls.size():
		if bool(dlls[i].taken):
			mask |= 1 << i
	return mask


func set_dll_mask(mask: int) -> void:
	for i in dlls.size():
		dlls[i].taken = (mask & (1 << i)) != 0


func begin() -> void:
	_clear()
	super.begin()


func fail() -> void:
	hand = _cp_hand.duplicate()
	set_dll_mask(_cp_taken)
	frozen_pads.clear()
	world_freeze = 0.0
	rail = -1
	rail_cool = 0.0
	swap_flash = 0.0
	super.fail()


func carry() -> void:
	var me := game.player as W3PlayerKat4
	if not can_carry() and me != null and running:
		if me.grounded:
			if swap_dll():
				return
		elif not cards().is_empty():
			delete_dll(me)
			return
	if can_carry():
		_clear()
	super.carry()


func finish() -> void:
	_clear()
	if index < W3Tracks.LIST.size():
		super.finish()
		return
	running = false
	_was = 0.0
	_push_frame()
	var p: W3Progress = game.progress
	var medal: int = TRACKS.medal(index, time)
	var first: bool = p.laps[index] == 0
	var record: bool = first or time < p.best[index]
	p.laps[index] += 1
	if record:
		p.best[index] = time
		p.tapes[index] = Array(tape)
	var lap_val: float = p.lap_worth(index, medal)
	var paid: float = game.earn(W3Progress.PARKUR, lap_val)
	game.finished_lap(self, {
		"id": room.data.id,
		"at": index,
		"time": time,
		"medal": medal,
		"first": first,
		"record": record,
		"paid": paid,
		"falls": falls,
	})


func shelves(near: Rect2) -> Array[Rect2]:
	var result: Array[Rect2] = super.shelves(near)
	for item: Dictionary in clashes:
		var box: Rect2 = item.box
		if box.intersects(near):
			result.append(box)
	for item: Dictionary in focuses:
		if bool(item.active):
			var box: Rect2 = item.box
			if box.intersects(near):
				result.append(box)
	for item: Dictionary in frozen_pads:
		var box: Rect2 = item.box
		if box.intersects(near):
			result.append(box)
	return result


# ---------------------------------------------------------------- hareket ve çarpışma

func _stood_on(me: W3Player, box: Rect2) -> bool:
	return me.grounded and absf(me.position.y - box.position.y) < 2.0 and me.position.x + W3Player.HALF > box.position.x and me.position.x - W3Player.HALF < box.end.x


func _clash_wave(t_clock: float, pace: float, phase: float) -> float:
	var t: float = fposmod(t_clock / pace + phase, 1.0)
	if t < 0.30:
		return 0.0
	if t < 0.44:
		var k: float = (t - 0.30) / 0.14
		return k * k
	if t < 0.66:
		return 1.0
	return 1.0 - (t - 0.66) / 0.34


## Kavga pencerelerini, odak pencerelerini ve darbeleri fight_clock'a göre yerleştirir.
func sync_pieces() -> void:
	for item: Dictionary in clashes:
		var wave: float = _clash_wave(fight_clock, float(item.pace), float(item.phase))
		var box: Rect2 = item.box
		box.position = (item.home as Vector2) + (item.way as Vector2) * wave
		item.box = box
		item.impact = 1.0 if wave > 0.92 else 0.0
	for item: Dictionary in focuses:
		var t: float = fposmod(fight_clock / float(item.pace) + float(item.phase), 1.0)
		item.active = t < 0.58
		item.warn = t >= 0.42 and t < 0.58
		item.ratio = clampf(1.0 - t / 0.58, 0.0, 1.0) if t < 0.58 else clampf((t - 0.58) / 0.42, 0.0, 1.0)
	for item: Dictionary in punches:
		var s: float = 0.5 - 0.5 * cos(fight_clock * TAU / float(item.pace) + float(item.phase) * TAU)
		var box: Rect2 = item.box
		box.position = (item.home as Vector2) + (item.way as Vector2) * s
		item.box = box


func move(delta: float) -> void:
	var frozen: bool = world_freeze > 0.0
	if frozen:
		var saved_clock: float = clock
		super.move(delta)
		clock = saved_clock
		_move_all()
		world_freeze = maxf(0.0, world_freeze - delta)
		if world_freeze <= 0.0:
			game.audio.play("don_biter")
	else:
		super.move(delta)
	rail_cool = maxf(0.0, rail_cool - delta)
	swap_flash = maxf(0.0, swap_flash - delta)
	var me: W3Player = game.player
	for i in range(frozen_pads.size() - 1, -1, -1):
		var pad: Dictionary = frozen_pads[i]
		var on_pad: bool = _stood_on(me, pad.box as Rect2)
		pad.left = float(pad.left) - delta
		if float(pad.left) <= 0.0:
			if on_pad:
				me.grounded = false
			frozen_pads.remove_at(i)
	var clash_idx: int = -1
	var clash_before := Vector2.ZERO
	for i in clashes.size():
		var cbox: Rect2 = clashes[i].box
		if _stood_on(me, cbox):
			clash_idx = i
			clash_before = cbox.position
			break
	var focus_idx: int = -1
	for i in focuses.size():
		if bool(focuses[i].active) and _stood_on(me, focuses[i].box as Rect2):
			focus_idx = i
			break
	var were: Array = focuses.map(func(item: Dictionary) -> bool: return item.active)
	if not frozen:
		fight_clock += delta
	sync_pieces()
	if not frozen:
		_announce(me, were, delta)
	if clash_idx >= 0:
		var after: Vector2 = (clashes[clash_idx].box as Rect2).position
		me.position += after - clash_before
	if focus_idx >= 0 and not bool(focuses[focus_idx].active):
		me.grounded = false
	if not game.quiet:
		queue_redraw()


# Yakında öne gelen pencereyi ve çıkmak üzere olan darbeyi duyurur.
func _announce(me: W3Player, were: Array, delta: float) -> void:
	for i in focuses.size():
		if bool(focuses[i].active) and not were[i] and (focuses[i].box as Rect2).get_center().distance_to(me.center()) < FOCUS_EAR:
			game.audio.play("odak")
	for item: Dictionary in punches:
		var pace: float = float(item.pace)
		var left: float = (1.0 - fposmod(fight_clock / pace + float(item.phase), 1.0)) * pace
		if left <= PUNCH_WARN and left + delta > PUNCH_WARN and (item.box as Rect2).get_center().distance_to(me.center()) < PUNCH_EAR:
			game.audio.play("cakis_uyari", 1.0, 260)


## Yükleme çubuğu rayında kayma. true döndürürse bu adımın hareketini üstlenmiştir.
func ride(me: W3PlayerKat4, delta: float) -> bool:
	if not running or me.stun > 0.0:
		return false
	if rail >= 0:
		if me._buffer > 0.0:
			leave_rail(me, true, delta)
			return true
		var r: Dictionary = rails[rail]
		var w: float = float(r.w)
		var dv: float = float(r.dv)
		var dir_a: float = 1.0 if w > 0.0 else -1.0
		var dir_x: float = dir_a * float(side)
		var spd: float = float(r.speed)
		if me.move * dir_x > 0.1:
			spd *= 1.18
		elif me.move * dir_x < -0.1:
			spd *= 0.65
		me.face = int(dir_x)
		var next_a: float = along(me.position.x) + dir_a * spd * delta
		var t: float = (next_a - float(r.a)) / w
		if t >= 1.0:
			var tip: Vector2 = spot(float(r.a) + w, float(r.v) + dv)
			me.vel = (tip - me.position) / delta
			me.move_on_rail(delta)
			r.fill = 1.0
			rail = -1
			rail_cool = 0.16
			var launch_h: float = float(r.launch)
			if launch_h > 0.0:
				me.bounce(launch_h)
				me.vel.x = dir_x * spd * 0.65
				game.audio.play("ray_yuz")
				game.fx.ring(me.center(), RetroUI.ACCENT_GREEN, 30.0, 0.28)
				game.fx.word(me.center() - Vector2(0, 16), "%100!", RetroUI.ACCENT_GREEN, 13)
			else:
				me.vel.x = dir_x * spd * 0.92
				me.vel.y = -115.0 if dv > 8.0 else (-65.0 if dv >= -4.0 else 0.0)
				me.scroll_boost = 0.22
				me.scroll_way = dir_x
				me._coyote = W3Player.COYOTE
				me._spare = me.spares()
			return true
		var target_v: float = float(r.v) + dv * maxf(0.0, t)
		var target: Vector2 = spot(next_a, target_v)
		var before_x: float = me.position.x
		me.vel = (target - me.position) / delta
		me.move_on_rail(delta)
		if absf(me.position.x - before_x) < 0.2:
			rail = -1
			rail_cool = 0.18
		else:
			me.grounded = false
			me._coyote = W3Player.COYOTE
			me._spare = me.spares()
			r.fill = maxf(float(r.fill), clampf(t, 0.0, 0.99))
			if not game.quiet and fmod(clock, 0.06) < delta:
				game.fx.burst(me.position, RetroUI.ACCENT_AMBER, 1, 55.0, Vector2(-dir_x * 45.0, -50.0))
			# Kayıt 0,40 sn'dir; perde yükselince kısalır, aralık da onunla kısalır ki arada sessizlik kalmasın.
			var tone: float = spd / 150.0
			game.audio.play("ray_kay", tone, int(380.0 / tone))
		return true
	if rail_cool > 0.0 or me.flipped or me.grounded or me.vel.y < -40.0 or me.climb > 0.5:
		return false
	var a: float = along(me.position.x)
	var v: float = over(me.position.y)
	for i in rails.size():
		var r: Dictionary = rails[i]
		var t: float = (a - float(r.a)) / float(r.w)
		if t < -0.02 or t > 0.95:
			continue
		var rv: float = float(r.v) + float(r.dv) * clampf(t, 0.0, 1.0)
		if v >= rv - 12.0 and v <= rv + 14.0:
			rail = i
			me.position.y = spot(0.0, rv).y
			me.ruler = 0.0
			me._spare = me.spares()
			game.audio.play("ray_bin")
			game.fx.burst(me.position, RetroUI.ACCENT_GREEN, 5, 80.0, Vector2(0, -45.0))
			return ride(me, delta)
	return false


func leave_rail(me: W3PlayerKat4, jumped: bool, delta: float) -> void:
	if rail < 0:
		return
	var r: Dictionary = rails[rail]
	var dir_x: float = (1.0 if float(r.w) > 0.0 else -1.0) * float(side)
	var spd: float = float(r.speed)
	rail = -1
	rail_cool = 0.2
	if jumped:
		me.vel = Vector2(dir_x * spd * 0.96, -W3Player.JUMP * 1.04)
		me.scroll_boost = 0.24
		me.scroll_way = dir_x
		me._buffer = 0.0
		me._coyote = 0.0
		me.grounded = false
		me._boost = false
		me._stretch = Vector2(0.76, 1.26)
		game.audio.play("zipla", 1.15)
		game.fx.dust(me.position, -dir_x, 5)
		me.move_on_rail(delta)
	else:
		me.vel.y = maxf(me.vel.y, 40.0)
		me.grounded = false


## Yerde elde iki kart varken sıradaki kartla arkadakinin yerini değiştirir.
func swap_dll() -> bool:
	if not running or hand.size() < 2:
		return false
	var first: String = hand[0]
	hand[0] = hand[1]
	hand[1] = first
	swap_flash = 0.22
	if not game.quiet:
		var meta: Dictionary = TRACKS.DLLS[hand[0]]
		game.audio.play("dll_takas", 1.0, 80)
		game.fx.word(game.player.center() - Vector2(0, 34), "SIRADA: " + str(meta.tag), meta.tint as Color, 8, 0.55)
	return true


## Havada eldeki sıradaki .dll dosyasını (0. kart) siler ve hareketini verir.
func delete_dll(me: W3PlayerKat4) -> bool:
	if not running or cards().is_empty() or me.grounded:
		return false
	var kind: String = pocket.pop_front() if hand.is_empty() else hand.pop_front()
	last_dll = kind
	if rail >= 0:
		rail = -1
		rail_cool = 0.22
	var meta: Dictionary = TRACKS.DLLS[kind]
	var tint: Color = meta.tint
	game.fx.ring(me.center(), tint, 34.0, 0.3)
	game.fx.burst(me.center(), tint, 14, 150.0)
	game.fx.word(me.center() - Vector2(0, 22), str(meta.say), tint, 10, 0.85)
	match kind:
		"roket":
			me.start_rocket()
			game.audio.play("roket")
		"zipla":
			me._dash = 0.0
			me.rocket = 0.0
			me.ruler = 0.0
			me.bounce(JUMP_DLL_HEIGHT)
			game.audio.play("dll_zipla")
		"dondur":
			me._dash = 0.0
			me.rocket = 0.0
			me.ruler = 0.0
			var pad_box := Rect2(me.position.x - FREEZE_PAD_SIZE.x * 0.5, me.position.y + 2.0, FREEZE_PAD_SIZE.x, FREEZE_PAD_SIZE.y)
			if frozen_pads.size() >= MAX_FREEZE_PADS:
				frozen_pads.pop_front()
			frozen_pads.append({"box": pad_box, "left": FREEZE_PAD_LIFE})
			world_freeze = FREEZE_WORLD
			me.bounce(FREEZE_HOP)
			game.audio.play("don")
		_:
			_delete_more(kind, me)
	return true


## Eldekiler, sonra cepteki: havada silinme sırası.
func cards() -> Array[String]:
	var all: Array[String] = hand.duplicate()
	all.append_array(pocket)
	return all


func _delete_more(_kind: String, _me: W3PlayerKat4) -> void:
	pass


func touch(delta: float) -> void:
	var me: W3Player = game.player
	var body: Rect2 = me.box()
	if running:
		for item: Dictionary in punches:
			var pbox: Rect2 = item.box
			if item.get("gone", 0.0) <= 0.0 and body.grow(-2.0).intersects(pbox) and not me.is_dashing() and hurt(item):
				return
		if over(me.position.y) <= float(info.pit) + 6.0:
			fail()
			return
		for item: Dictionary in dlls:
			var kind: String = str(item.kind)
			if not bool(item.taken) and hand.size() < MAX_HAND and not (kind in hand) and body.grow(8.0).has_point(item.at as Vector2):
				item.taken = true
				hand.append(kind)
				var meta: Dictionary = TRACKS.DLLS[kind]
				game.audio.play("dll_al")
				game.fx.ring(item.at as Vector2, meta.tint as Color, 24.0, 0.25)
				game.fx.word((item.at as Vector2) - Vector2(0, 14), str(meta.label), meta.tint as Color, 9)
	var prev_stop: int = stop
	super.touch(delta)
	if running and stop > prev_stop:
		_cp_hand = hand.duplicate()
		_cp_taken = dll_mask()


# ---------------------------------------------------------------- çizim (yalnız RetroUI renkleri)
# Görsel kural:
#   - Basılan / binilen yerler: düz beyaz çıkartma üst kenarlı, sıcak/soğuk kutular; ASLA kırmızı ya da dikenli değil.
#   - Öldüren yerler (darbe): dört yanı dişli, çapraz kırmızı-siyah şeritli, düz üst kenarsız tehlike blokları.
#   - .dll kartları: renk + uzaktan seçilen ayrı biçim (roket ok, zıpla dikey ok, don altıgen kristal).

func _draw() -> void:
	if game == null or game.quiet:
		return
	var near: Rect2 = game.view.grow(90.0)
	for i in rails.size():
		_draw_rail(i, rails[i], near)
	for item: Dictionary in clashes:
		if (item.box as Rect2).grow(36.0).intersects(near):
			_draw_clash(item)
	for item: Dictionary in focuses:
		if (item.box as Rect2).grow(20.0).intersects(near):
			_draw_focus(item)
	for item: Dictionary in punches:
		if item.get("gone", 0.0) <= 0.0 and (item.box as Rect2).grow(32.0).intersects(near):
			_draw_punch(item)
	for item: Dictionary in frozen_pads:
		_draw_frozen_pad(item)
	for i in dlls.size():
		var item: Dictionary = dlls[i]
		if not bool(item.taken) and near.has_point(item.at as Vector2):
			_draw_dll(item, i)
	if world_freeze > 0.0 and running:
		var me: W3Player = game.player
		draw_arc(me.center(), 28.0, 0.0, TAU * (world_freeze / FREEZE_WORLD), 24, RetroUI.SHIELD_BLUE, 2.2)


func _draw_rail(idx: int, r: Dictionary, near: Rect2) -> void:
	var a0: float = float(r.a)
	var v0: float = float(r.v)
	var w: float = float(r.w)
	var dv: float = float(r.dv)
	var p0: Vector2 = spot(a0, v0)
	var p1: Vector2 = spot(a0 + w, v0 + dv)
	var span: Rect2 = Rect2(p0, Vector2.ZERO).expand(p1).grow(28.0)
	if not span.intersects(near):
		return
	var thick := Vector2(0.0, 11.0)
	var outer := PackedVector2Array([
		p0 - Vector2(0.0, 2.0),
		p1 - Vector2(0.0, 2.0),
		p1 + thick + Vector2(0.0, 1.5),
		p0 + thick + Vector2(0.0, 1.5),
	])
	var inner := PackedVector2Array([p0, p1, p1 + thick, p0 + thick])
	draw_colored_polygon(outer, RetroUI.INK_BLACK)
	draw_colored_polygon(inner, RetroUI.PANEL_BIOS)
	var fill: float = float(r.fill)
	var segs: int = maxi(5, int(absf(w) / 14.0))
	for s in segs:
		var t0: float = float(s) / float(segs)
		var t1: float = (float(s) + 0.78) / float(segs)
		var q0: Vector2 = p0.lerp(p1, t0)
		var q1: Vector2 = p0.lerp(p1, t1)
		var lit: bool = t0 <= fill or (idx == rail and t0 <= clampf((along(game.player.position.x) - a0) / w, 0.0, 1.0))
		var tone: Color = RetroUI.ACCENT_GREEN if lit else RetroUI.BEVEL_COOL
		draw_colored_polygon(PackedVector2Array([
			q0 + Vector2(0.0, 3.0),
			q1 + Vector2(0.0, 3.0),
			q1 + Vector2(0.0, 9.0),
			q0 + Vector2(0.0, 9.0),
		]), tone)
	# Parlak basılabilir / binilebilir üst ray kenarı.
	draw_line(p0, p1, RetroUI.ACCENT_GREEN, 2.5)
	draw_line(p0 - Vector2(0.0, 1.0), p1 - Vector2(0.0, 1.0), RetroUI.STICKER, 1.2)
	# Akış yönü okları.
	var dir_vec: Vector2 = (p1 - p0).normalized()
	var perp := Vector2(-dir_vec.y, dir_vec.x)
	var arrow_count: int = maxi(2, int(p0.distance_to(p1) / 86.0))
	for k in arrow_count:
		var kt: float = fposmod((float(k) + 0.5) / float(arrow_count) + clock * 0.45, 0.88) + 0.06
		var tip: Vector2 = p0.lerp(p1, kt) + Vector2(0.0, 6.0)
		draw_colored_polygon(PackedVector2Array([
			tip + dir_vec * 4.5,
			tip - dir_vec * 2.5 + perp * 3.2,
			tip - dir_vec * 2.5 - perp * 3.2,
		]), RetroUI.STICKER)
	if float(r.launch) > 0.0:
		var cap := Rect2(p1 - Vector2(12.0, 8.0), Vector2(24.0, 15.0))
		draw_rect(cap.grow(1.5), RetroUI.INK_BLACK)
		draw_rect(cap, RetroUI.ACCENT_AMBER if fmod(clock, 0.3) < 0.15 else RetroUI.ACCENT_GREEN)
		draw_rect(Rect2(cap.position, Vector2(cap.size.x, 2.5)), RetroUI.STICKER)
		for u in 2:
			var ut: float = fposmod(clock * 1.4 + float(u) * 0.5, 1.0)
			var up_tip: Vector2 = p1 - Vector2(0.0, 12.0 + ut * 24.0)
			draw_colored_polygon(PackedVector2Array([
				up_tip,
				up_tip + Vector2(5.0, 5.0),
				up_tip + Vector2(-5.0, 5.0),
			]), Color(RetroUI.ACCENT_AMBER, 0.85 * (1.0 - ut)))
		_label(p1 + Vector2(0.0, -14.0), "%100!", 9, RetroUI.ACCENT_AMBER)
	var mid: Vector2 = p0.lerp(p1, 0.5)
	if idx == rail:
		var pct: int = int(minf(99.0, maxf(fill, 0.0) * 100.0))
		_label(mid + Vector2(0.0, 22.0), "%%%d" % pct, 8, RetroUI.ACCENT_GREEN)


func _draw_clash(item: Dictionary) -> void:
	var box: Rect2 = item.box
	var blue: bool = int(item.team) == 0
	var bar_tint: Color = RetroUI.SHIELD_BLUE if blue else RetroUI.ACCENT_AMBER
	var title: String = "ANTİVİRÜS" if blue else "HIZ_99.EXE"
	var way: Vector2 = item.way
	var home_mid: Vector2 = (item.home as Vector2) + Vector2(box.size.x * 0.5, box.size.y * 0.5)
	# Hareket izi (noktalı ray) ve bitiş durağı.
	for i in 8:
		var dot: Vector2 = home_mid + way * (float(i) / 7.0)
		draw_rect(Rect2(dot - Vector2(1.5, 1.5), Vector2(3.0, 3.0)), Color(bar_tint, 0.42))
	# Gövde: sıcak kâğıt pencere, kalın beyaz basma kenarı, ASLA kırmızı yok.
	draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
	draw_rect(box, RetroUI.PANEL_BEIGE)
	draw_rect(Rect2(box.position + Vector2(0.0, box.size.y - 3.0), Vector2(box.size.x, 3.0)), RetroUI.BEVEL_DARK)
	draw_rect(Rect2(box.position, Vector2(box.size.x, 11.0)), bar_tint)
	# Düz, belirgin basılabilir üst platform şeridi ve tırtıkları.
	draw_rect(Rect2(box.position, Vector2(box.size.x, 3.0)), RetroUI.STICKER)
	var notch_x: float = box.position.x + 6.0
	while notch_x < box.end.x - 6.0:
		draw_rect(Rect2(notch_x, box.position.y + 1.0, 2.0, 1.0), RetroUI.BEVEL_DARK)
		notch_x += 12.0
	# Başlık çubuğu düğmesi (kırmızı değil, koyu nötr pencere kutusu).
	draw_rect(Rect2(box.position + Vector2(box.size.x - 8.0, 4.5), Vector2(5.0, 4.5)), RetroUI.PANEL_BIOS)
	draw_string(THIN, box.position + Vector2(4.0, 10.0), title, HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 14.0, 7, RetroUI.INK_BLACK)
	# Alt gövdede itişme / asansör yön okları.
	var mid := Vector2(box.get_center().x, box.position.y + 16.5)
	if absf(way.y) > absf(way.x):
		for dx: float in [-10.0, 10.0]:
			var up_p: Vector2 = mid + Vector2(dx, -2.5)
			draw_colored_polygon(PackedVector2Array([up_p, up_p + Vector2(3.5, 4.0), up_p + Vector2(-3.5, 4.0)]), RetroUI.PEN_BLUE if blue else RetroUI.PEN_GOLD)
	else:
		var sx: float = 1.0 if way.x >= 0.0 else -1.0
		for k in 2:
			var p: Vector2 = mid + Vector2(sx * (float(k) * 8.0 - 4.0), 0.0)
			draw_colored_polygon(PackedVector2Array([p + Vector2(sx * 4.0, 0.0), p + Vector2(-sx * 2.0, -3.0), p + Vector2(-sx * 2.0, 3.0)]), RetroUI.PEN_BLUE if blue else RetroUI.PEN_GOLD)
	if float(item.impact) > 0.5:
		var edge_x: float = box.end.x if way.x > 0.0 else (box.position.x if way.x < 0.0 else box.get_center().x)
		var spark := Vector2(edge_x, box.position.y + 5.0)
		draw_circle(spark, 7.0, RetroUI.ACCENT_AMBER)
		draw_circle(spark, 3.5, RetroUI.STICKER)


func _draw_focus(item: Dictionary) -> void:
	var box: Rect2 = item.box
	var blue: bool = int(item.team) == 0
	var tint: Color = RetroUI.SHIELD_BLUE if blue else RetroUI.ACCENT_AMBER
	var ratio: float = float(item.get("ratio", 1.0))
	if not bool(item.active):
		# Arka planda: basılmaz, kesik hayalet çerçeve ve altta geri geliş çubuğu.
		draw_rect(box, Color(RetroUI.GRID_BLUE, 0.10))
		var step: float = 8.0
		var x: float = box.position.x
		while x < box.end.x:
			var seg_w: float = minf(4.0, box.end.x - x)
			draw_rect(Rect2(x, box.position.y, seg_w, 1.2), Color(tint, 0.55))
			draw_rect(Rect2(x, box.end.y - 1.2, seg_w, 1.2), Color(tint, 0.45))
			x += step
		draw_rect(Rect2(box.position.x, box.position.y, 1.2, box.size.y), Color(tint, 0.45))
		draw_rect(Rect2(box.end.x - 1.2, box.position.y, 1.2, box.size.y), Color(tint, 0.45))
		draw_rect(Rect2(box.position.x + 2.0, box.end.y - 3.0, (box.size.x - 4.0) * ratio, 1.5), Color(tint, 0.55))
		_label(box.get_center() + Vector2(0.0, 3.0), "arka plan", 7, Color(RetroUI.TEXT_DIM, 0.7))
		return
	# Ön planda: basılabilir pencere, kalın beyaz üst şerit, altta kalan süre çubuğu (uyarıda KIRMIZI DEĞİL, soluk griye yanıp söner).
	var blink: bool = bool(item.warn) and fmod(clock, 0.16) < 0.08
	var head_tint: Color = RetroUI.PENCIL if blink else tint
	draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
	draw_rect(box, RetroUI.BEVEL_DARK if blink else RetroUI.PANEL_BEIGE)
	draw_rect(Rect2(box.position, Vector2(box.size.x, 7.0)), head_tint)
	draw_rect(Rect2(box.position, Vector2(box.size.x, 3.0)), RetroUI.STICKER)
	draw_rect(Rect2(box.position + Vector2(2.0, box.size.y - 4.0), Vector2(box.size.x - 4.0, 2.5)), RetroUI.HEADER_DARK)
	draw_rect(Rect2(box.position + Vector2(2.0, box.size.y - 4.0), Vector2((box.size.x - 4.0) * ratio, 2.5)), RetroUI.ACCENT_AMBER if bool(item.warn) else tint)
	if bool(item.warn):
		_label(box.get_center() - Vector2(0.0, 9.0), "ALT+TAB", 8, RetroUI.ACCENT_AMBER if not blink else RetroUI.TEXT_DIM)


func _draw_punch(item: Dictionary) -> void:
	var box: Rect2 = item.box
	var way: Vector2 = item.way
	var home_mid: Vector2 = (item.home as Vector2) + box.size * 0.5
	for i in 7:
		draw_rect(Rect2(home_mid + way * (float(i) / 6.0) - Vector2.ONE, Vector2(2.0, 2.0)), Color(RetroUI.ACCENT_RED, 0.4))
	# Tehlike halesi.
	var pulse: float = 0.22 + 0.10 * sin(clock * 8.0)
	draw_rect(box.grow(4.0), Color(RetroUI.SHIELD_BLUE if world_freeze > 0.0 else RetroUI.ACCENT_RED, pulse))
	# Dört kenarda keskin tehlike dişleri (basılan pencereden anında ayrılır!).
	var spike_tint: Color = RetroUI.SHIELD_BLUE.lerp(RetroUI.ACCENT_RED, 0.55) if world_freeze > 0.0 else RetroUI.ACCENT_RED
	var step: float = 10.0
	var tx: float = box.position.x + 5.0
	while tx <= box.end.x - 4.0:
		_draw_tooth(Vector2(tx, box.position.y), Vector2(0.0, -4.5), 4.0, spike_tint)
		_draw_tooth(Vector2(tx, box.end.y), Vector2(0.0, 4.5), 4.0, spike_tint)
		tx += step
	var ty: float = box.position.y + 5.0
	while ty <= box.end.y - 4.0:
		_draw_tooth(Vector2(box.position.x, ty), Vector2(-4.5, 0.0), 4.0, spike_tint)
		_draw_tooth(Vector2(box.end.x, ty), Vector2(4.5, 0.0), 4.0, spike_tint)
		ty += step
	# Gövde: koyu kırmızı + çapraz tehlike şeritleri (düz beyaz üst kenar YOK!).
	draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
	draw_rect(box, RetroUI.PEN_RED)
	var stripe_gap: float = 12.0
	var span_sum: float = box.size.x + box.size.y
	var d: float = -box.size.y
	while d < span_sum:
		var y0: float = box.position.y + maxf(0.0, -d)
		var x0: float = box.position.x + maxf(0.0, d)
		var len_diag: float = minf(box.end.x - x0, box.end.y - y0)
		if len_diag > 2.0:
			draw_line(Vector2(x0, y0), Vector2(x0 + len_diag, y0 + len_diag), spike_tint, 3.0)
		d += stripe_gap
	if world_freeze > 0.0:
		draw_rect(box, RetroUI.SHIELD_BLUE, false, 2.0)
	var wide_wall: bool = box.size.x >= 72.0
	var caption: String = "DONDU" if world_freeze > 0.0 else ("ROKET!" if wide_wall else "HATA!")
	_label(box.get_center() + Vector2(0.0, 3.5), caption, 8, RetroUI.STICKER)


func _draw_tooth(base: Vector2, tip_off: Vector2, half_w: float, tint: Color) -> void:
	var perp := Vector2(-tip_off.y, tip_off.x).normalized() * half_w
	var out_tip: Vector2 = base + tip_off * 1.25
	draw_colored_polygon(PackedVector2Array([base - perp * 1.15, out_tip, base + perp * 1.15]), RetroUI.INK_BLACK)
	draw_colored_polygon(PackedVector2Array([base - perp * 0.78, base + tip_off, base + perp * 0.78]), tint)


func _draw_frozen_pad(item: Dictionary) -> void:
	var box: Rect2 = item.box
	var ratio: float = clampf(float(item.left) / FREEZE_PAD_LIFE, 0.0, 1.0)
	draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
	draw_rect(box, RetroUI.GRID_BLUE)
	draw_rect(Rect2(box.position, Vector2(box.size.x, 4.0)), RetroUI.SHIELD_BLUE)
	draw_rect(Rect2(box.position, Vector2(box.size.x, 2.5)), RetroUI.STICKER)
	draw_rect(Rect2(box.position + Vector2(1.0, box.size.y - 2.5), Vector2((box.size.x - 2.0) * ratio, 2.5)), RetroUI.PEN_BLUE)
	_label(box.get_center() - Vector2(0.0, 7.0), "YANIT VERMİYOR", 7, RetroUI.SHIELD_BLUE)


func _draw_dll(item: Dictionary, idx: int) -> void:
	var kind: String = str(item.kind)
	var meta: Dictionary = TRACKS.DLLS[kind]
	var tint: Color = meta.tint
	var at: Vector2 = (item.at as Vector2) + Vector2(0.0, 2.4 * sin(clock * 3.6 + float(idx)))
	var halo_r: float = 15.0 + 1.8 * sin(clock * 5.2 + float(idx))
	draw_arc(at, halo_r, 0.0, TAU, 20, Color(tint, 0.55), 1.6)
	match kind:
		"roket":
			# Yatay roket / torpido silueti (sarı-amber) + alev kıvılcımı (tüm çokgenler dışbükey).
			var dir: float = float(side)
			var body := PackedVector2Array([
				at + Vector2(dir * 12.0, 0.0),
				at + Vector2(dir * 3.0, -7.5),
				at + Vector2(-dir * 9.5, -7.5),
				at + Vector2(-dir * 9.5, 7.5),
				at + Vector2(dir * 3.0, 7.5),
			])
			_draw_sticker_poly(body, at, tint, RetroUI.PEN_GOLD)
			# Kuyruk itiş alevi + >> ok simgesi.
			var tail: Vector2 = at + Vector2(-dir * (11.5 + 2.0 * sin(clock * 14.0 + float(idx))), 0.0)
			draw_colored_polygon(PackedVector2Array([
				tail + Vector2(-dir * 4.5, 0.0),
				tail + Vector2(dir * 1.0, -3.5),
				tail + Vector2(dir * 1.0, 3.5),
			]), RetroUI.STICKER)
			for s in 2:
				var ox: float = dir * (float(s) * 4.5 - 2.0)
				draw_line(at + Vector2(ox - dir * 2.0, -3.5), at + Vector2(ox + dir * 2.0, 0.0), RetroUI.INK_BLACK, 1.8)
				draw_line(at + Vector2(ox + dir * 2.0, 0.0), at + Vector2(ox - dir * 2.0, 3.5), RetroUI.INK_BLACK, 1.8)
		"zipla":
			# Uzun yukarı fırlayan ok silueti (parlak yeşil, iki dışbükey parça: uç + gövde).
			var head_out := PackedVector2Array([
				at + Vector2(0.0, -15.5),
				at + Vector2(12.5, 0.5),
				at + Vector2(-12.5, 0.5),
			])
			var head_st := PackedVector2Array([
				at + Vector2(0.0, -14.2),
				at + Vector2(11.2, -0.3),
				at + Vector2(-11.2, -0.3),
			])
			var head := PackedVector2Array([
				at + Vector2(0.0, -12.6),
				at + Vector2(9.6, -1.2),
				at + Vector2(-9.6, -1.2),
			])
			var stem := Rect2(at + Vector2(-4.5, -2.0), Vector2(9.0, 12.0))
			draw_colored_polygon(head_out, RetroUI.INK_BLACK)
			draw_rect(stem.grow(2.6), RetroUI.INK_BLACK)
			draw_colored_polygon(head_st, RetroUI.STICKER)
			draw_rect(stem.grow(1.3), RetroUI.STICKER)
			draw_colored_polygon(head, tint)
			draw_rect(stem, tint)
			draw_line(at + Vector2(-4.0, -2.5), at + Vector2(0.0, -7.0), RetroUI.INK_BLACK, 1.8)
			draw_line(at + Vector2(0.0, -7.0), at + Vector2(4.0, -2.5), RetroUI.INK_BLACK, 1.8)
			draw_line(at + Vector2(-3.0, 4.0), at + Vector2(3.0, 4.0), RetroUI.INK_BLACK, 1.5)
			draw_line(at + Vector2(-3.0, 7.0), at + Vector2(3.0, 7.0), RetroUI.INK_BLACK, 1.5)
		"dev":
			# İri A: yazı boyutu.
			var sheet := PackedVector2Array([at + Vector2(-11.0, -12.0), at + Vector2(11.0, -12.0), at + Vector2(11.0, 12.0), at + Vector2(-11.0, 12.0)])
			_draw_sticker_poly(sheet, at, tint, RetroUI.PEN_RED)
			var big := BOLD.get_string_size("A", HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
			draw_string(BOLD, (at + Vector2(-big * 0.5, 8.0)).round(), "A", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, RetroUI.INK_BLACK)
		_:
			# Altıgen buz kristali / durdurma kalkanı (buz mavisi) + || duraklatma simgesi.
			var hex := PackedVector2Array()
			for k in 6:
				var ang: float = float(k) * TAU / 6.0 - PI * 0.5
				hex.append(at + Vector2(cos(ang) * 11.0, sin(ang) * 11.0))
			_draw_sticker_poly(hex, at, tint, RetroUI.PEN_BLUE)
			# Kristal eksenleri ve ortada net duraklatma (||) çubukları.
			for k in 3:
				var ang: float = float(k) * PI / 3.0
				var spoke := Vector2(cos(ang), sin(ang)) * 8.0
				draw_line(at - spoke, at + spoke, Color(RetroUI.STICKER, 0.55), 1.2)
			draw_rect(Rect2(at + Vector2(-4.0, -4.5), Vector2(3.0, 9.0)), RetroUI.INK_BLACK)
			draw_rect(Rect2(at + Vector2(1.0, -4.5), Vector2(3.0, 9.0)), RetroUI.INK_BLACK)
			draw_rect(Rect2(at + Vector2(-3.3, -3.5), Vector2(1.6, 7.0)), RetroUI.STICKER)
			draw_rect(Rect2(at + Vector2(1.7, -3.5), Vector2(1.6, 7.0)), RetroUI.STICKER)
	_label(at + Vector2(0.0, 21.0), str(meta.label), 8, tint)


func _draw_sticker_poly(pts: PackedVector2Array, center: Vector2, fill: Color, shade: Color) -> void:
	var outer := PackedVector2Array()
	var sticker := PackedVector2Array()
	for p: Vector2 in pts:
		var d: Vector2 = p - center
		var len_d: float = maxf(1.0, d.length())
		outer.append(p + d / len_d * 2.8)
		sticker.append(p + d / len_d * 1.4)
	draw_colored_polygon(outer, RetroUI.INK_BLACK)
	draw_colored_polygon(sticker, RetroUI.STICKER)
	draw_colored_polygon(pts, fill)
	# Alt kenar gölgesi için hafif kontur.
	var closed := PackedVector2Array(pts)
	closed.append(pts[0])
	draw_polyline(closed, shade, 1.2)


func _label(at: Vector2, words: String, size: int, tint: Color) -> void:
	var wide: float = BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var where: Vector2 = (at - Vector2(wide * 0.5, 0.0)).round()
	draw_string_outline(BOLD, where, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, RetroUI.INK_BLACK)
	draw_string(BOLD, where, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)
