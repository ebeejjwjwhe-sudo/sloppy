class_name SlopMinion
extends Cockroach
## AI temalı düşmanlar. Görselleri kodla çizilir, her biri farklı bir karar ister:
## CAPTCHA çok vuruş ister, CLIPPY önce öldürülmeli, POPUP çoğalır, DEEPFAKE orb kılığındadır.

enum Species { CAPTCHA, CLIPPY, POPUP, DEEPFAKE }
const HP := [70.0, 34.0, 30.0, 44.0]
const PACE := [21.0, 46.0, 44.0, 26.0]
const HURT := [14.0, 0.0, 7.0, 16.0]
const PAY := [14.0, 12.0, 6.0, 16.0]
const EXP := [14.0, 12.0, 6.0, 14.0]
const SIZE := [Vector2(34, 38), Vector2(22, 38), Vector2(44, 30), Vector2(32, 32)]
const ADS := ["KAZANDIN!", "1 YENI VIRUS", "BEDAVA RAM", "SENI ARIYOR"]
const HELP := ["Bocek mi ezmeye\ncalisiyorsun?", "Yardim ister misin?", "Bunu Word'e\nkaydedeyim mi?"]
## Captcha tek vuruşta en fazla bir sıra kare kaybeder.
const CAPTCHA_HITS := 5.0

var species: Species
var small := false
var _speed := 0.0
var _clock := 0.0
var _hit := 0.0
var _revealed := false
var _wander := Vector2.ZERO
var _caption := ""
var _orb: Texture2D


func configure(which: Species, origin: Vector2, goal: Vector2, is_small := false) -> void:
	species = which
	small = is_small
	position = origin
	destination = goal
	name = Species.keys()[which]
	hp = HP[which] * GameManager.enemy_scale * (1.0 + GameManager.run_elapsed * 0.01) * (0.4 if small else 1.0)
	max_hp = hp
	bite_damage = HURT[which] * (0.5 if small else 1.0)
	reward = PAY[which] * (0.4 if small else 1.0)
	xp = EXP[which] * (0.4 if small else 1.0)
	_speed = PACE[which] * randf_range(0.9, 1.15)
	_caption = ADS.pick_random()
	scale = Vector2.ONE * (0.7 if small else 1.0)
	z_index = 5
	_wander = Vector2(randf_range(120, 520), randf_range(90, 200))
	if which == Species.DEEPFAKE:
		_orb = Art.texture(GameManager.ORBS[GameManager.get_orb_tier() - 1].sprite_path)
	add_child(_sprite)
	add_to_group(GROUP)


func body_radius() -> float:
	return (SIZE[species] as Vector2).length() * 0.42 * scale.x


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active() or not can_take_damage():
		return
	_phase += delta
	_clock += delta
	_hit = maxf(0.0, _hit - delta)
	queue_redraw()
	if not _scatter.is_zero_approx():
		position = (position + _scatter * delta).clamp(Vector2(20, 70), Vector2(620, 300))
		_scatter = _scatter.move_toward(Vector2.ZERO, 900.0 * delta)
		return
	match species:
		Species.CLIPPY:
			position = position.move_toward(_wander, _speed * delta)
			if position.distance_to(_wander) < 4.0:
				_wander = Vector2(randf_range(80, 560), randf_range(84, 210))
			if _clock >= 2.6:
				_clock = 0.0
				_assist()
			return
		Species.DEEPFAKE:
			if not _revealed:
				position = position.move_toward(_wander, _speed * delta)
				if _phase > 6.0:
					_reveal()
				return
	if position.distance_to(destination) <= 2.0:
		_bite_timer -= delta
		if _bite_timer <= 0.0:
			_bite_timer = 1.1
			_bite()
		return
	var pace := _speed * (4.4 if _revealed else 1.0)
	position = position.move_toward(destination, pace * delta)
	if species == Species.POPUP:
		position.x += sin(_phase * 5.0) * 22.0 * delta


func _reveal() -> void:
	_revealed = true
	_popup("BEN ORB DEGILIM!", Color("ff4f6d"))
	AudioManager.play_sniper_evade()


func _assist() -> void:
	var healed := false
	for bug: Cockroach in get_tree().get_nodes_in_group(GROUP):
		if bug != self and bug.can_take_damage() and bug.hp < bug.max_hp and bug.position.distance_to(position) < 140.0:
			bug.hp = minf(bug.max_hp, bug.hp + bug.max_hp * 0.25)
			bug.queue_redraw()
			Art.burst(get_parent(), bug.global_position, Color("6dff8b"), false, 4)
			healed = true
	if healed or randf() < 0.4:
		_popup(HELP.pick_random(), Color("ffe98a"), 1.3)


func take_damage(amount: float, _bot := false, electric := false, parried := false, chain_depth := 0, visited: Dictionary = {}) -> void:
	if not can_take_damage() or not GameManager.is_gameplay_active() or amount <= 0.0:
		return
	if species == Species.CAPTCHA:
		amount = minf(amount, max_hp / CAPTCHA_HITS + 0.01)
	hp = maxf(0.0, hp - amount)
	_hit = 0.09
	if species == Species.DEEPFAKE and not _revealed and hp > 0.0:
		_reveal()
	if hp <= 0.0:
		remove_from_group(GROUP)
		_squish(electric, parried)
		died.emit(position, chain_depth, visited)
		return
	if not electric:
		AudioManager.play_hit(false)
	_popup("-%d" % ceili(amount), Color("91efff") if electric else Color.WHITE, 0.45)


func _squish(electric: bool, parried: bool) -> void:
	AudioManager.play_roach_squish()
	Art.burst(get_parent(), global_position, [Color("8ab4ff"), Color("e8e8f0"), Color("4d8dff"), Color("ff4f6d")][species], true)
	GameManager.add_xp(xp * GameManager.xp_scale)
	GameManager.on_roach_killed(electric, false, parried, 0.0, self, reward)
	match species:
		Species.CAPTCHA:
			_popup("INSAN ONAYLANDI", Color("7dffa0"))
		Species.CLIPPY:
			_popup("TAMAM GIDIYORUM", Color("ffe98a"))
		Species.POPUP:
			if not small and GameManager.is_gameplay_active():
				var spawner := get_parent() as CockroachSpawner
				if spawner != null:
					spawner.spawn_minion.call_deferred(Species.POPUP, position, true, Vector2(-210, -40))
					spawner.spawn_minion.call_deferred(Species.POPUP, position, true, Vector2(210, -40))
	queue_free()


func _draw() -> void:
	var extent: Vector2 = SIZE[species]
	draw_set_transform(Vector2(0, extent.y * 0.5 + 3), 0.0, Vector2(1, 0.25))
	draw_circle(Vector2.ZERO, extent.x * 0.5, Color("06081188"))
	var squash := Vector2(1.18, 0.82) if _hit > 0.0 else Vector2(1.0 + 0.04 * sin(_phase * 7), 1.0 - 0.04 * sin(_phase * 7))
	draw_set_transform(Vector2.ZERO, 0.05 * sin(_phase * 4), squash)
	match species:
		Species.CAPTCHA:
			_draw_captcha()
		Species.CLIPPY:
			_draw_clippy()
		Species.POPUP:
			_draw_popup()
		Species.DEEPFAKE:
			_draw_deepfake()
	if _hit > 0.0:
		draw_rect(Rect2(-extent * 0.5, extent), Color(1, 1, 1, 0.55))
	draw_set_transform(Vector2.ZERO)
	_draw_health(extent.y * 0.5 + 7, extent.x)


func _draw_captcha() -> void:
	for side: int in [-1, 1]:
		draw_rect(Rect2(side * 8 - 3, 17 + maxf(0, sin(_phase * 9) * side * 3), 6, 5), Color("20222e"))
	draw_rect(Rect2(-17, -19, 34, 38), Color("0e0e14"))
	draw_rect(Rect2(-15, -17, 30, 34), Color("f3f5fb"))
	draw_rect(Rect2(-15, -17, 30, 8), Color("3f7cf0"))
	draw_string(ThemeDB.fallback_font, Vector2(-13, -11), "ROBOT?", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
	var left := ceili(9.0 * hp / max_hp)
	for i in 9:
		var cell := Rect2(-12 + (i % 3) * 8, -7 + floori(i / 3.0) * 8, 7, 7)
		draw_rect(cell, ([Color("6d8a5a"), Color("8b8f9c"), Color("c8a24a")][i % 3] as Color) if i < left else Color("7dffa0"))
		if i < left and i % 4 == 0:
			draw_rect(Rect2(cell.position + Vector2(2, 1), Vector2(3, 5)), Color("d13b3b"))


func _draw_clippy() -> void:
	var wire := PackedVector2Array([Vector2(6, -8), Vector2(6, 11), Vector2(2, 16), Vector2(-3, 16), Vector2(-7, 11),
		Vector2(-7, -11), Vector2(-3, -17), Vector2(5, -17), Vector2(10, -11), Vector2(10, 13)])
	draw_polyline(wire, Color("0e0e14"), 7)
	draw_polyline(wire, Color("c3c9d8"), 4)
	draw_polyline(wire, Color.WHITE, 1)
	var look := get_local_mouse_position().limit_length(2.0)
	for x: int in [-5, 5]:
		draw_circle(Vector2(x, -7), 5, Color("0e0e14"))
		draw_circle(Vector2(x, -7), 4, Color.WHITE)
		draw_circle(Vector2(x, -7) + look, 2, Color("0e0e14"))
		draw_line(Vector2(x - 4, -15 + sin(_phase * 3) * 1.5), Vector2(x + 4, -15), Color("0e0e14"), 2)


func _draw_popup() -> void:
	draw_rect(Rect2(-22, -15, 44, 30), Color("0e0e14"))
	draw_rect(Rect2(-20, -13, 40, 26), Color("c4bead"))
	draw_rect(Rect2(-20, -13, 40, 8), Color("2456c8"))
	draw_rect(Rect2(12, -12, 7, 6), Color("e63946"))
	draw_line(Vector2(13, -11), Vector2(18, -7), Color.WHITE)
	draw_line(Vector2(18, -11), Vector2(13, -7), Color.WHITE)
	var blink := Color("e63946") if sin(_phase * 10) > 0 else Color("1c7a2c")
	draw_string(ThemeDB.fallback_font, Vector2(-19, 3), _caption, HORIZONTAL_ALIGNMENT_CENTER, 38, 7, blink)
	draw_rect(Rect2(-9, 6, 18, 5), Color("5ce65c"))


func _draw_deepfake() -> void:
	if _orb != null:
		var shift := randf_range(-3, 3) if _revealed or fmod(_phase, 1.4) < 0.08 else 0.0
		draw_texture(_orb, Vector2(-16 + shift, -16), Color(1, 0.55, 0.6) if _revealed else Color.WHITE)
	if _revealed:
		for x: int in [-6, 6]:
			draw_circle(Vector2(x, -3), 4, Color.WHITE)
			draw_circle(Vector2(x, -3), 2, Color("e63946"))
		for i in 6:
			draw_rect(Rect2(-9 + i * 3, 5 + (i % 2) * 2, 3, 4), Color.WHITE)
