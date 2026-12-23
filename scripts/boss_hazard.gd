class_name BossHazard
extends Node2D
## Boss'ların ve gardiyanların imza saldırıları. Önce uyarı çizer (warn), sonra yakar (live).
## FILE ve SEEKER tıklanıp silinir, CLONE'a vurmak ceza verir, gerisinden imleçle kaçılır.

enum Kind { LANE, BLAST, BEAM, SAFE, FILE, CLONE, ROLLER, SEEKER, WALL, CELL, RING, NET, ECHO }

const Art := preload("res://scripts/pixel_art.gd")
const GROUP := &"boss_hazards"
const PROPS := &"boss_props"
const RED := Color("ff3749")
const LIME := Color("7dffa0")
const BEAM_HALF := 13.0
const WALL_HALF := 9.0
const FLOOR := 316.0
const ARENA := Rect2(20, 66, 600, 250)
const NAMES := ["setup(1).exe", "odev_SON.exe", "bedava_ram.exe", "virus_degil.exe", "FATURA.pdf.exe", "crack.exe"]

var kind := Kind.BLAST
var boss: BossCockroach
var warn := 0.95
var live := 0.35
var hurt := 0.09
var radius := 52.0
var angle := 0.0
var spin := 0.0
var velocity := Vector2.ZERO
## Uyarının bu oranı kadar imleci izler, sonra yeri kilitlenir.
var track := 0.0
## İzlerken imlecin bu kadar saniye sonra varacağı yeri hedefler.
var lead := 0.0
## WALL: boşluğun duvar üstündeki yeri. RING: boşluğun açısı.
var gap := 0.0
## WALL: boşluğun yarı eni (piksel). RING: yarı açısı (radyan).
var gap_half := 40.0
## ECHO: imleci kaç saniye geriden izler.
var lag := 1.0
## Işın ömrünün ortasında ters döner.
var flip := false
var extent := Vector2(150, 82)
var points := PackedVector2Array()
## boss_prop sayfasındaki satır (0 çöp poşeti, 1 virüs, 2 köpük).
var prop := 0
var tint := RED
var caption := ""
var _age := 0.0
var _delay := 0.0
var _burn := 0.0
var _struck := false
var _home := Vector2.ZERO
var _side := 0.0
var _trail: Array[Vector2] = []


func setup(which: Kind, source: BossCockroach, point: Vector2, delay := 0.0) -> void:
	kind = which
	boss = source
	position = point
	_home = point
	_delay = delay
	z_index = 5
	add_to_group(GROUP)
	match kind:
		Kind.FILE:
			caption = NAMES.pick_random()
			velocity = Vector2(0, 46)
			z_index = 7
			add_to_group(PROPS)
		Kind.SEEKER:
			prop = 1
			radius = 15.0
			warn = 0.45
			live = 4.5
			z_index = 7
			add_to_group(PROPS)
		Kind.CLONE:
			live = 7.0
			warn = 0.0
			z_index = 6
			add_to_group(PROPS)
		Kind.ROLLER:
			radius = 21.0
			warn = 0.6
			live = 6.0
		Kind.WALL, Kind.RING:
			warn = 0.7
			live = 9.0
		Kind.ECHO:
			radius = 15.0
			live = 5.0
			z_index = 7


func is_live() -> bool:
	return _delay <= 0.0 and _age >= warn and _age < warn + live


## Nokta tehlikeli alanın içinde mi?
func threatens(point: Vector2) -> bool:
	if _delay > 0.0 or _age >= warn + live:
		return false
	var offset := point - position
	match kind:
		Kind.LANE:
			return absf(offset.cross(Vector2.from_angle(angle))) <= radius
		Kind.BLAST, Kind.ROLLER, Kind.SEEKER, Kind.ECHO:
			return offset.length() <= radius
		Kind.SAFE:
			return offset.length() > radius
		Kind.CELL:
			return absf(offset.x) <= extent.x * 0.5 and absf(offset.y) <= extent.y * 0.5
		Kind.WALL, Kind.RING:
			return absf(_edge(point)) <= WALL_HALF and not _in_gap(point)
		Kind.NET:
			for i in range(0, points.size(), 2):
				if Geometry2D.get_closest_point_to_segment(point, points[i], points[i + 1]).distance_to(point) <= 9.0:
					return true
		Kind.BEAM:
			var ray := Vector2.from_angle(angle)
			return offset.dot(ray) > 0.0 and absf(offset.cross(ray)) <= BEAM_HALF
	return false


## Birazdan yanacak mı? Hareketli saldırıların önünü de sayar. Yalnızca sanal oyuncu (sim) kullanır.
func will_hit(point: Vector2) -> bool:
	if _delay > 0.0 or _age >= warn + live:
		return false
	match kind:
		Kind.ROLLER:
			return Geometry2D.get_closest_point_to_segment(point, position, position + velocity * 0.7).distance_to(point) <= radius + 10.0
		Kind.WALL:
			var ahead := _edge(point)
			return ahead > -14.0 and ahead < velocity.length() * 0.6 and not _in_gap(point, 0.7)
		Kind.RING:
			var ahead := _edge(point)
			return ahead > -14.0 and ahead < spin * 0.6 and not _in_gap(point, 0.7)
		Kind.SEEKER:
			return point.distance_to(position) <= 55.0
		Kind.ECHO:
			return point.distance_to(position) <= 34.0
	return threatens(point)


# Duvarın ya da halkanın yanan çizgisine işaretli uzaklık.
func _edge(point: Vector2) -> float:
	if kind == Kind.RING:
		return point.distance_to(position) - _reach()
	return (point - position).dot(velocity.normalized())


func _in_gap(point: Vector2, share := 1.0) -> bool:
	if kind == Kind.RING:
		return absf(angle_difference(position.angle_to_point(point), gap)) <= gap_half * share
	return absf(point.dot(velocity.normalized().orthogonal().abs()) - gap) <= gap_half * share


func _reach() -> float:
	return 34.0 + spin * maxf(0.0, _age - warn)


func can_take_damage() -> bool:
	return kind in [Kind.FILE, Kind.CLONE, Kind.SEEKER] and not _struck and _delay <= 0.0 and not is_queued_for_deletion()


func try_strike(point: Vector2) -> bool:
	if not can_take_damage():
		return false
	var reach := Vector2(38, 38) if kind == Kind.CLONE else Vector2(30, 26)
	var offset := (point - global_position).abs()
	if offset.x > reach.x or offset.y > reach.y or not GameManager.consume_player_attack():
		return false
	_struck = true
	GameManager.player_slapped.emit(point, kind != Kind.CLONE)
	if kind == Kind.CLONE:
		Art.burst(get_parent(), global_position, Color("ff8bd8"), true)
		_note("SAHTE! HA HA", RED)
		AudioManager.play_sniper_evade()
		GameManager.hazard_hit(0.05)
	else:
		Art.burst(get_parent(), global_position, LIME, true)
		_note("SILINDI" if kind == Kind.FILE else "KARANTINA!", LIME)
		AudioManager.play_break()
	queue_free()
	return true


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	if not is_instance_valid(boss) or not GameManager.boss_active or GameManager.boss_dying:
		queue_free()
		return
	if _delay > 0.0:
		_delay -= delta
		return
	var cursor := (get_parent() as Node2D).get_local_mouse_position()
	if track > 0.0 and _age <= warn * track:
		_aim(cursor)
	var was_live := is_live()
	_age += delta
	_burn = maxf(0.0, _burn - delta)
	queue_redraw()
	_advance(delta, cursor)
	if is_queued_for_deletion():
		return
	if is_live():
		if not was_live and kind in [Kind.LANE, Kind.BLAST, Kind.BEAM, Kind.SAFE, Kind.CELL, Kind.NET]:
			GameManager.request_screen_shake.emit(5.0, 0.2)
			AudioManager.play_bsod_pop()
		var burning := threatens(cursor)
		if kind in [Kind.WALL, Kind.RING]:
			# İmleci hızla çekip duvarın içinden geçmek de sayılır.
			var side := signf(_edge(cursor))
			burning = burning or (was_live and _side != 0.0 and side != _side and not _in_gap(cursor))
			_side = side
		if burning and _burn <= 0.0:
			_scorch(cursor)
	elif _age >= warn + live:
		queue_free()


func _scorch(cursor: Vector2) -> void:
	_burn = 0.6 if kind == Kind.BEAM else (0.9 if kind == Kind.ECHO else live + 1.0)
	if kind == Kind.SEEKER:
		Art.burst(get_parent(), global_position, tint, true)
		queue_free()
	# Üst üste binen saldırılar tek karede can bitirmesin.
	if boss.hurt_lock > 0.0:
		return
	boss.hurt_lock = 0.45
	_note("IMLEC YANDI!", RED, cursor)
	GameManager.hazard_hit(hurt)


# İmlecin ya da varacağı yerin üstüne nişan alır.
func _aim(cursor: Vector2) -> void:
	var spot := (cursor + boss.cursor_velocity * lead).clamp(ARENA.position, ARENA.end)
	if kind != Kind.ROLLER:
		position = spot
		return
	# Yuvarlanan şey ekranın dışından başlar ve nişan noktasından geçer.
	var way := velocity.normalized()
	var back := INF
	if absf(way.x) > 0.01:
		back = minf(back, (spot.x + 30.0 if way.x > 0.0 else 670.0 - spot.x) / absf(way.x))
	if absf(way.y) > 0.01:
		back = minf(back, (spot.y - 30.0 if way.y > 0.0 else 390.0 - spot.y) / absf(way.y))
	position = spot - way * back


func _advance(delta: float, cursor: Vector2) -> void:
	match kind:
		Kind.FILE:
			position += velocity * (1.0 + 0.55 * _age) * delta
			if velocity.x == 0.0:
				position.x = _home.x + sin(_age * 2.6) * 14.0
			if position.y >= FLOOR or BaseZone.CONTACT.has_point(position):
				_note("KURULDU!", RED)
				Art.burst(get_parent(), global_position, RED, true)
				queue_free()
				GameManager.hazard_hit(hurt)
		Kind.CLONE:
			position = _home + Vector2(sin(_age * 1.7 + _home.x) * 46.0, cos(_age * 2.3 + _home.y) * 20.0)
		Kind.BEAM:
			position = boss.position
			if is_live():
				var turn := -1.0 if flip and _age - warn > live * 0.5 else 1.0
				angle += spin * turn * delta
		Kind.SAFE:
			position += velocity * delta
			if position.x < 90.0 or position.x > 550.0:
				velocity.x = absf(velocity.x) * signf(320.0 - position.x)
			if position.y < 110.0 or position.y > 250.0:
				velocity.y = absf(velocity.y) * signf(180.0 - position.y)
		Kind.ROLLER, Kind.WALL:
			if is_live():
				position += velocity * delta
				if (position.x < -40.0 and velocity.x < 0.0) or (position.x > 680.0 and velocity.x > 0.0) or (position.y < 20.0 and velocity.y < 0.0) or (position.y > 400.0 and velocity.y > 0.0):
					queue_free()
		Kind.RING:
			if _reach() > 620.0:
				queue_free()
		Kind.SEEKER:
			if is_live():
				velocity = velocity.lerp(position.direction_to(cursor) * spin, minf(1.0, delta * 3.0))
				position += velocity * delta
		Kind.ECHO:
			_trail.append(cursor)
			var steps := maxi(1, roundi(lag / maxf(delta, 0.001)))
			while _trail.size() > steps:
				position = _trail.pop_front()


func _note(message: String, color: Color, point := Vector2.INF) -> void:
	var label := Label.new()
	label.text = message
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_constant_override("outline_size", 4)
	label.modulate = color
	label.z_index = 9
	get_parent().add_child(label)
	var at := point if point.is_finite() else position
	label.position = Vector2(clampf(at.x - label.get_minimum_size().x * 0.5, 4, 540), clampf(at.y - 40, 62, 300))
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", label.position.y - 20, 0.7)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.3).set_delay(0.4)
	tween.tween_callback(label.queue_free)


func _draw() -> void:
	if _delay > 0.0:
		return
	var t := clampf(_age / maxf(warn, 0.01), 0.0, 1.0)
	var blink := 0.5 + 0.5 * sin(_age * 26.0)
	match kind:
		Kind.LANE:
			_draw_lane(t, blink)
		Kind.BLAST:
			_draw_blast(t, blink)
		Kind.BEAM:
			_draw_beam(t, blink)
		Kind.SAFE:
			_draw_safe(t, blink)
		Kind.FILE:
			_draw_file(blink)
		Kind.CLONE:
			_draw_clone()
		Kind.ROLLER:
			_draw_roller(blink)
		Kind.SEEKER:
			draw_circle(Vector2.ZERO, radius + 3.0 * blink, Color(tint, 0.25))
			draw_set_transform(Vector2.ZERO, 0.3 * sin(_age * 9.0), Vector2.ONE * (0.4 + 0.6 * t))
			CastArt.stamp(self, "boss_prop", 0, prop)
			draw_set_transform(Vector2.ZERO)
		Kind.WALL:
			_draw_wall(blink)
		Kind.CELL:
			_draw_cell(t, blink)
		Kind.RING:
			_draw_ring(blink)
		Kind.NET:
			_draw_net(t, blink)
		Kind.ECHO:
			_draw_echo(t, blink)


func _text(at: Vector2, message: String, size: int, color: Color, width := 160.0) -> void:
	var corner := at - Vector2(width * 0.5, 0)
	draw_string_outline(ThemeDB.fallback_font, corner, message, HORIZONTAL_ALIGNMENT_CENTER, width, size, 4, Color("0e0e14"))
	draw_string(ThemeDB.fallback_font, corner, message, HORIZONTAL_ALIGNMENT_CENTER, width, size, color)


# Ekranı boydan boya geçen şerit: dikey, yatay ya da çapraz.
func _draw_lane(t: float, blink: float) -> void:
	draw_set_transform(Vector2.ZERO, angle)
	var area := Rect2(-800, -radius, 1600, radius * 2)
	if is_live():
		draw_rect(area, Color(tint, 0.88))
		draw_rect(area.grow_individual(0, -radius * 0.25, 0, -radius * 0.25), Color("ffd0b0"))
	else:
		draw_rect(Rect2(-800, -radius * t, 1600, radius * 2 * t), Color(tint, 0.26))
		for side: float in [-radius, radius]:
			draw_line(Vector2(-800, side), Vector2(800, side), Color(tint, 0.35 + 0.6 * blink), 2)
	draw_set_transform(Vector2.ZERO)
	if not caption.is_empty():
		_text(Vector2(0, 6), caption, 15 if is_live() else 11, RED if is_live() else Color.WHITE)


func _draw_blast(t: float, blink: float) -> void:
	if is_live():
		draw_circle(Vector2.ZERO, radius, Color(1, 0.95, 0.8, 0.85))
		draw_circle(Vector2.ZERO, radius * 0.7, Color(tint, 0.9))
	else:
		draw_circle(Vector2.ZERO, radius * t, Color(tint, 0.22))
		draw_arc(Vector2.ZERO, radius, 0, TAU, 40, Color(tint, 0.6 + 0.4 * blink), 2)
		for i in 6:
			var mark := Vector2.from_angle(_age * 2.0 + i * TAU / 6)
			draw_line(mark * (radius - 9), mark * radius, Color.WHITE, 2)
	if not caption.is_empty():
		_text(Vector2(0, 4), caption, 11, Color.WHITE)


# Prompt Kralı: dönen lazer.
func _draw_beam(t: float, blink: float) -> void:
	var ray := Vector2.from_angle(angle)
	var end := ray * 760.0
	if is_live():
		draw_line(ray * 26, end, Color("b04dff66"), BEAM_HALF * 2.6)
		draw_line(ray * 26, end, Color("e06bff"), BEAM_HALF * 1.6)
		draw_line(ray * 26, end, Color.WHITE, 5.0 + 3.0 * blink)
		draw_circle(ray * 28, 15, Color("f4c8ff"))
	else:
		draw_dashed_line(ray * 30, end, Color("e06bff", 0.35 + 0.6 * blink), 2, 9)
		draw_circle(ray * 28, 4 + 9 * t, Color("e06bffaa"))
		var side := ray.rotated(signf(spin) * 0.22)
		draw_line(ray * 96, side * 96, Color.WHITE, 2)


# AGI: çember dışındaki her yer yanar.
func _draw_safe(t: float, blink: float) -> void:
	var color := Color(1, 0.86, 0.45, 0.78) if is_live() else Color(1, 0.35, 0.2, 0.10 + 0.22 * t)
	for i in 48:
		var a := Vector2.from_angle(i * TAU / 48)
		var b := Vector2.from_angle((i + 1) * TAU / 48)
		draw_colored_polygon(PackedVector2Array([a * radius, a * 760, b * 760, b * radius]), color)
	draw_arc(Vector2.ZERO, radius, 0, TAU, 48, LIME if blink > 0.4 else Color.WHITE, 3)
	if velocity != Vector2.ZERO:
		draw_line(Vector2.ZERO, velocity.normalized() * radius * 0.7, LIME, 2)
	_text(Vector2(0, 4), "HIZALANMA" if t < 1.0 else "", 11, LIME)


func _draw_file(blink: float) -> void:
	var ink := Color("0e0e14")
	draw_rect(Rect2(-13, -17, 26, 30), ink)
	draw_rect(Rect2(-11, -15, 22, 26), Color("efece2"))
	draw_rect(Rect2(-11, -15, 22, 7), RED if blink > 0.5 else Color("8a1f2c"))
	draw_circle(Vector2(0, 1), 6, ink)
	draw_rect(Rect2(-3, 0, 2, 2), Color.WHITE)
	draw_rect(Rect2(1, 0, 2, 2), Color.WHITE)
	_text(Vector2(0, 25), caption, 8, Color.WHITE, 90.0)


func _draw_clone() -> void:
	var slip := randf_range(-4, 4) if fmod(_age, 1.1) < 0.09 else 0.0
	# Klonun rengi hafif morumsu ve ara sıra kayar: dikkatli bakan ayırt eder.
	CastArt.stamp(self, boss.sheet(), BossCockroach.Face.GRIN, BossCockroach.version(), BossCockroach.BODY * (1.0 + 0.04 * sin(_age * 6.0)), Color(0.72, 0.85, 0.95, 0.88), Vector2(slip, 0))


func _draw_roller(blink: float) -> void:
	var way := velocity.normalized()
	if not is_live():
		draw_line(Vector2.ZERO, way * 900.0, Color(tint, 0.16 + 0.12 * blink), radius * 2.0)
		draw_dashed_line(Vector2.ZERO, way * 900.0, Color(tint, 0.5 + 0.5 * blink), 2, 10)
		return
	draw_circle(Vector2.ZERO, radius, Color(tint, 0.3))
	for i in 3:
		var tail := way.orthogonal() * (i - 1) * 9.0 - way * (24.0 + i * 9.0)
		draw_line(tail, tail - way * 14.0, Color(1, 1, 1, 0.5), 2)
	draw_set_transform(Vector2.ZERO, _age * (9.0 if velocity.x >= 0.0 else -9.0), Vector2.ONE * 1.15)
	CastArt.stamp(self, "boss_prop", 0, prop)
	draw_set_transform(Vector2.ZERO)


# CEO: tek boşluklu işten çıkarma duvarı.
func _draw_wall(blink: float) -> void:
	var way := velocity.normalized()
	var along := way.orthogonal().abs()
	var middle := along * (gap - position.dot(along))
	var color := Color(RED, 0.92 if is_live() else 0.3 + 0.4 * blink)
	for side: float in [-1.0, 1.0]:
		var from := middle + along * side * gap_half
		draw_line(from, from + along * side * 800.0, color, WALL_HALF * 2.0)
		draw_line(from, from + along * side * 800.0, Color(1, 0.85, 0.7, color.a), 3)
		draw_circle(from, WALL_HALF + 2.0, Color.WHITE if is_live() else color)
	draw_line(middle - along * gap_half, middle + along * gap_half, Color(LIME, 0.35 + 0.5 * blink), 2)
	draw_line(middle, middle + way * 26.0, LIME, 2)
	_text(middle + way * 40.0 + Vector2(0, 4), "CIKIS", 10, LIME)


# CEO: takvimdeki dolu kutular yanar, boş kutuya kaç.
func _draw_cell(t: float, blink: float) -> void:
	var area := Rect2(-extent * 0.5, extent).grow(-2)
	if is_live():
		draw_rect(area, Color(tint, 0.9))
		draw_rect(area.grow(-8), Color("ffd0b0"))
	else:
		draw_rect(area, Color(tint, 0.12 + 0.24 * t))
		draw_rect(area, Color(tint, 0.35 + 0.5 * blink), false, 2)
	_text(Vector2(0, 4), caption, 11, RED if is_live() else Color.WHITE)


func _draw_ring(blink: float) -> void:
	var reach := _reach()
	var from := gap + gap_half
	var sweep := TAU - gap_half * 2.0
	var color := Color(tint, 0.95 if is_live() else 0.3 + 0.5 * blink)
	draw_arc(Vector2.ZERO, reach, from, from + sweep, 72, color, WALL_HALF * 2.0)
	draw_arc(Vector2.ZERO, reach, from, from + sweep, 72, Color(1, 1, 1, color.a), 3)
	for side: float in [-1.0, 1.0]:
		var ray := Vector2.from_angle(gap + side * gap_half)
		draw_dashed_line(ray * 34.0, ray * 620.0, Color(LIME, 0.22 + 0.2 * blink), 1, 8)
		draw_circle(ray * reach, WALL_HALF + 1.0, Color.WHITE)


# AGI: düğümler arası bağlar yanar.
func _draw_net(t: float, blink: float) -> void:
	for i in range(0, points.size(), 2):
		var a := points[i]
		var b := points[i + 1]
		if is_live():
			draw_line(a, b, Color(tint, 0.55), 18)
			draw_line(a, b, Color.WHITE, 5.0 + 3.0 * blink)
		else:
			draw_line(a, a.lerp(b, minf(1.0, t * 1.6)), Color(tint, 0.35 + 0.5 * blink), 2)
		for node: Vector2 in [a, b]:
			draw_circle(node, 8.0, Color("0e0e14"))
			draw_circle(node, 5.0, Color.WHITE if is_live() else tint)


# AGI: imlecin birkaç saniye önceki hali peşinden gelir.
func _draw_echo(t: float, blink: float) -> void:
	for i in range(0, _trail.size(), 6):
		draw_circle(_trail[i] - position, 2.5, Color(tint, 0.35))
	if _trail.is_empty():
		return
	var strength := 0.95 if is_live() else 0.35 * t
	draw_circle(Vector2.ZERO, radius, Color(tint, 0.35 * strength))
	draw_arc(Vector2.ZERO, radius, 0, TAU, 28, Color(tint, strength), 2.0 + blink)
	for i in 4:
		var ray := Vector2.from_angle(i * PI / 2)
		draw_line(ray * 5.0, ray * (radius + 6.0), Color(1, 1, 1, strength), 2)
	_text(Vector2(0, -radius - 6), "%.1f sn ONCEKI SEN" % lag, 8, Color(1, 1, 1, strength))
