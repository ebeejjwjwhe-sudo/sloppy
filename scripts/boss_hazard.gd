class_name BossHazard
extends Node2D
## Boss'ların imza saldırıları. Önce uyarı çizer (warn), sonra kısa süre yakar (live).
## COLUMN/BLAST/BEAM/SAFE imleçle kaçılır, FILE tıklanıp silinir, CLONE'a vurmak ceza verir.

enum Kind { COLUMN, BLAST, BEAM, SAFE, FILE, CLONE }

const Art := preload("res://scripts/pixel_art.gd")
const GROUP := &"boss_hazards"
const PROPS := &"boss_props"
const RED := Color("ff3749")
const COLUMN_HALF := 34.0
const BEAM_HALF := 13.0
const FLOOR := 316.0
const NAMES := ["setup(1).exe", "odev_SON.exe", "bedava_ram.exe", "virus_degil.exe", "FATURA.pdf.exe", "crack.exe"]

var kind := Kind.BLAST
var boss: BossCockroach
var warn := 0.95
var live := 0.35
var hurt := 0.09
var radius := 52.0
var angle := 0.0
var spin := 0.0
var tint := RED
var caption := ""
var _age := 0.0
var _delay := 0.0
var _burn := 0.0
var _struck := false
var _home := Vector2.ZERO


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
			z_index = 7
			add_to_group(PROPS)
		Kind.CLONE:
			live = 7.0
			warn = 0.0
			z_index = 6
			add_to_group(PROPS)


func is_live() -> bool:
	return _delay <= 0.0 and _age >= warn and _age < warn + live


## Nokta şu an ya da birazdan yanacak mı? (sanal oyuncu da bunu kullanır)
func threatens(point: Vector2) -> bool:
	if _delay > 0.0 or _age >= warn + live:
		return false
	match kind:
		Kind.COLUMN:
			return absf(point.x - position.x) <= COLUMN_HALF
		Kind.BLAST:
			return point.distance_to(position) <= radius
		Kind.SAFE:
			return point.distance_to(position) > radius
		Kind.BEAM:
			var ray := Vector2.from_angle(angle)
			var offset := point - position
			return offset.dot(ray) > 0.0 and absf(offset.cross(ray)) <= BEAM_HALF
	return false


func can_take_damage() -> bool:
	return kind in [Kind.FILE, Kind.CLONE] and not _struck and _delay <= 0.0 and not is_queued_for_deletion()


func try_strike(point: Vector2) -> bool:
	if not can_take_damage():
		return false
	var reach := Vector2(30, 26) if kind == Kind.FILE else Vector2(38, 38)
	var offset := (point - global_position).abs()
	if offset.x > reach.x or offset.y > reach.y or not GameManager.consume_player_attack():
		return false
	_struck = true
	GameManager.player_slapped.emit(point, kind == Kind.FILE)
	if kind == Kind.FILE:
		Art.burst(get_parent(), global_position, Color("7dffa0"), true)
		_note("SILINDI", Color("7dffa0"))
		AudioManager.play_break()
	else:
		Art.burst(get_parent(), global_position, Color("ff8bd8"), true)
		_note("SAHTE! HA HA", RED)
		AudioManager.play_sniper_evade()
		GameManager.hazard_hit(0.05)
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
	var was_live := is_live()
	_age += delta
	_burn = maxf(0.0, _burn - delta)
	queue_redraw()
	match kind:
		Kind.FILE:
			position.y += (46.0 + 26.0 * _age) * delta
			position.x = _home.x + sin(_age * 2.6) * 14.0
			if position.y >= FLOOR:
				_note("KURULDU!", RED)
				Art.burst(get_parent(), global_position, RED, true)
				queue_free()
				GameManager.hazard_hit(hurt)
			return
		Kind.CLONE:
			position = _home + Vector2(sin(_age * 1.7 + _home.x) * 46.0, cos(_age * 2.3 + _home.y) * 20.0)
			if _age >= live:
				queue_free()
			return
		Kind.BEAM:
			position = boss.position
			if is_live():
				angle += spin * delta
	if is_live():
		if not was_live:
			GameManager.request_screen_shake.emit(5.0, 0.2)
			AudioManager.play_bsod_pop()
		var cursor := (get_parent() as Node2D).get_local_mouse_position()
		if _burn <= 0.0 and threatens(cursor):
			_burn = 0.6 if kind == Kind.BEAM else live + 1.0
			_note("IMLEC YANDI!", RED, cursor)
			GameManager.hazard_hit(hurt)
	elif _age >= warn + live:
		queue_free()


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
		Kind.COLUMN:
			_draw_column(t, blink)
		Kind.BLAST:
			if is_live():
				draw_circle(Vector2.ZERO, radius, Color(1, 0.95, 0.8, 0.85))
				draw_circle(Vector2.ZERO, radius * 0.7, Color(tint, 0.9))
			else:
				draw_circle(Vector2.ZERO, radius * t, Color(tint, 0.22))
				draw_arc(Vector2.ZERO, radius, 0, TAU, 40, Color(tint, 0.6 + 0.4 * blink), 2)
				for i in 6:
					var mark := Vector2.from_angle(_age * 2.0 + i * TAU / 6)
					draw_line(mark * (radius - 9), mark * radius, Color.WHITE, 2)
		Kind.BEAM:
			_draw_beam(t, blink)
		Kind.SAFE:
			_draw_safe(t, blink)
		Kind.FILE:
			_draw_file(blink)
		Kind.CLONE:
			_draw_clone()


# CEO: ekranı alttan kaplayan KPI sütunu.
func _draw_column(t: float, blink: float) -> void:
	var top := 60.0 - position.y
	var bottom := 345.0 - position.y
	var area := Rect2(-COLUMN_HALF, top, COLUMN_HALF * 2, bottom - top)
	if is_live():
		draw_rect(area, Color(RED, 0.88))
		draw_rect(area.grow_individual(-8, 0, -8, 0), Color("ffd0b0"))
		draw_string(ThemeDB.fallback_font, Vector2(-COLUMN_HALF, top + 40), "KPI", HORIZONTAL_ALIGNMENT_CENTER, COLUMN_HALF * 2, 22, RED)
		return
	var height := area.size.y * t
	draw_rect(Rect2(-COLUMN_HALF, bottom - height, COLUMN_HALF * 2, height), Color(RED, 0.24))
	draw_rect(area, Color(RED, 0.35 + 0.5 * blink), false, 2)
	draw_string(ThemeDB.fallback_font, Vector2(-COLUMN_HALF, bottom - height - 4), "%%%d" % roundi(t * 100), HORIZONTAL_ALIGNMENT_CENTER, COLUMN_HALF * 2, 11, Color.WHITE)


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
	draw_arc(Vector2.ZERO, radius, 0, TAU, 48, Color("7dffa0") if blink > 0.4 else Color.WHITE, 3)
	draw_string(ThemeDB.fallback_font, Vector2(-radius, 4), "HIZALANMA" if t < 1.0 else "", HORIZONTAL_ALIGNMENT_CENTER, radius * 2, 11, Color("7dffa0"))


func _draw_file(blink: float) -> void:
	var ink := Color("0e0e14")
	draw_rect(Rect2(-13, -17, 26, 30), ink)
	draw_rect(Rect2(-11, -15, 22, 26), Color("efece2"))
	draw_rect(Rect2(-11, -15, 22, 7), RED if blink > 0.5 else Color("8a1f2c"))
	draw_circle(Vector2(0, 1), 6, ink)
	draw_rect(Rect2(-3, 0, 2, 2), Color.WHITE)
	draw_rect(Rect2(1, 0, 2, 2), Color.WHITE)
	draw_string_outline(ThemeDB.fallback_font, Vector2(-45, 25), caption, HORIZONTAL_ALIGNMENT_CENTER, 90, 8, 3, ink)
	draw_string(ThemeDB.fallback_font, Vector2(-45, 25), caption, HORIZONTAL_ALIGNMENT_CENTER, 90, 8, Color.WHITE)


func _draw_clone() -> void:
	var texture := Art.texture("res://assets/sprites/roaches/boss_roach.png")
	if texture == null:
		return
	var extent := texture.get_size() * BossCockroach.BODY * (1.0 + 0.04 * sin(_age * 6.0))
	var slip := randf_range(-4, 4) if fmod(_age, 1.1) < 0.09 else 0.0
	# Klonun rengi hafif morumsu ve ara sıra kayar: dikkatli bakan ayırt eder.
	draw_texture_rect(texture, Rect2(-extent * 0.5 + Vector2(slip, 0), extent), false, Color(0.72, 0.85, 0.95, 0.88))
