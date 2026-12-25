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
const SHEETS_AI := ["captcha", "clippy", "popup", "deepfake"]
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
var _facing := 1.0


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
	_facing = signf(goal.x - origin.x + 0.01)
	if which == Species.DEEPFAKE:
		_orb = CastArt.portrait(GameManager.pick_orb(GameManager.get_orb_tier()).art)
	add_to_group(GROUP)


func body_radius() -> float:
	return (SIZE[species] as Vector2).length() * 0.42 * scale.x


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active() or not can_take_damage():
		return
	delta *= Slime.drag(self)
	_phase += delta
	_clock += delta
	_hit = maxf(0.0, _hit - delta)
	queue_redraw()
	var before := position
	if NightRaid.herd(self, delta):
		return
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
	HudCut.obstruct(self, before, delta)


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
	_hit = 0.14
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
	CastArt.toss_accessory(get_parent(), "acc_enemy", global_position)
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
	var sheet: String = SHEETS_AI[species]
	var extent := CastArt.cell(sheet) * CastArt.PX
	var hidden := species == Species.DEEPFAKE and not _revealed
	CastArt.shadow(self, extent.y * 0.5 - 2.0, extent.x * 0.7)
	var beat := _phase * (16.0 if _revealed else 8.0)
	var squash := Vector2(1.22, 0.78) if _hit > 0.0 else Vector2.ONE * minf(1.0, 0.3 + _phase * 5.0)
	draw_set_transform(Vector2(0, -absf(sin(beat * PI * 0.5)) * 1.5), 0.0 if hidden else 0.07 * sin(beat * PI * 0.5), squash)
	var tint := Color(1.9, 1.9, 1.9) if _hit > 0.07 else Color.WHITE
	var pose := 4 if _hit > 0.0 else int(beat) % 4
	if species == Species.DEEPFAKE:
		_draw_orb(tint)
		pose = 0 if hidden else (4 if _hit > 0.0 else 1 + int(beat) % 2)
	CastArt.stamp(self, sheet, pose, 0, CastArt.PX, tint)
	match species:
		Species.CAPTCHA:
			_draw_cells()
		Species.CLIPPY:
			# Göz bebekleri imleci izler.
			var look := get_local_mouse_position().limit_length(1.7)
			for x: float in [-3.3, 4.0]:
				draw_circle(Vector2(x, -4.6) + look, 1.7, RetroUI.INK_BLACK)
		Species.POPUP:
			var blink := Color("d8433b") if sin(_phase * 10) > 0 else Color("2f7d43")
			draw_string(ThemeDB.fallback_font, Vector2(-15, 5.4), _caption, HORIZONTAL_ALIGNMENT_CENTER, 30, 5, blink)
	CastArt.accessorize(self, "acc_enemy", sheet, pose)
	draw_set_transform(Vector2.ZERO)
	if not hidden:
		_draw_health(extent.y * 0.5 + 1.0, extent.x * 0.7)


# Her vuruşta kareler çözülür.
func _draw_cells() -> void:
	var left := ceili(9.0 * hp / max_hp)
	for i in 9:
		var box := Rect2(-9.3 + (i % 3) * 6.6, -4.0 + floori(i / 3.0) * 6.2, 5.4, 5.2)
		draw_rect(box, ([Color("7fa05c"), Color("a9adb8"), Color("e3a35c")][i % 3] as Color) if i < left else Color("5bb450"))
		if i >= left:
			draw_polyline(PackedVector2Array([box.position + Vector2(1.2, 2.6), box.position + Vector2(2.4, 4), box.position + Vector2(4.4, 1.2)]), Color.WHITE, 1.0)
		elif i % 4 == 0:
			draw_rect(Rect2(box.position + Vector2(1.6, 1), Vector2(2.2, 3.4)), Color("d8433b"))


func _draw_orb(tint: Color) -> void:
	if _orb == null:
		return
	var shift := randf_range(-3, 3) if fmod(_phase, 1.4) < 0.08 else 0.0
	draw_texture_rect(_orb, Rect2(-18 + shift, -18, 36, 36), false, Color(1, 0.72, 0.75) * tint if _revealed else tint)
