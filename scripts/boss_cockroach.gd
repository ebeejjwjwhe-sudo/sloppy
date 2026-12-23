class_name BossCockroach
extends Node2D

const Art := preload("res://scripts/pixel_art.gd")
const BOSS_HP := 4800.0
const PHASE_2 := 0.65
const FLIGHT_1 := 0.50
const PHASE_3 := 0.30
const TITLE := "THE COCKROACH NOBODY INVITED"
const NAMES := ["Yerde Gezen", "Kanat Testi", "Takeoff.exe"]
const QUOTES := ["Bu kasa benim. Siz kiracisiniz.", "RGB yaniyor. Ben de.", "Ucuyorum. Siz hala loading."]
const PRIMARY := [4.0, 4.5, 5.0]
const SECONDARY := [9.0, 6.0, 5.5]
const BASE := Vector2(320, 336)
enum Attack { NONE, SHOTS, EGGS, WHIP, DIVE }

var hp := BOSS_HP
var phase := 0
var flight := 0.0
var balance := 0
var stun := 0.0
var protection := 2.0
var _first_flight := false
var _fallen := false
var _parries := 0
var _player_cd := 0.0
var _chain_cd := 0.0
var _elapsed := 0.0
var _direction := 1
var _swap := 6.0
var _primary := 4.0
var _secondary := 9.0
var _gap := 0.0
var _attack := Attack.NONE
var _windup := 0.0
var _dive_from: Vector2
var _mark: Vector2
var _base_dive := false
var _vulnerable := 0.0
var _shots := 0
var _burst_cd := 0.0
var _sprite := Sprite2D.new()
const TAUNTS := ["Deflect.exe yok mu bro?", "Saglam kalkan lazim :)", "ModCheck parry??"]
var _barrage_left := 3.2
var _taunt_index := 0
var _taunt := Label.new()
var _flash := 0.0
var _taunt_left := 0.0


func _ready() -> void:
	scale = Vector2.ONE * 0.82
	add_to_group(&"cursor_boss")
	add_to_group(&"boss")
	position = Vector2(320,82)
	z_index = 6
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)
	_wings(false)
	_taunt.position = Vector2(-76,-42)
	_taunt.size = Vector2(152,16)
	_taunt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_taunt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_taunt.add_theme_font_size_override("font_size", 10)
	_taunt.add_theme_constant_override("outline_size", 3)
	_taunt.modulate = Color.GOLD
	add_child(_taunt)
	GameManager.boss_banner.emit(TITLE, "PARRY ALMADAN MI GELDIN?! CLUELESS!" if GameManager.no_parry_taunt_mode else "Kimse cagirmadi. O yine de tac takti.")
	_report()


func _report() -> void:
	var state := "STUNNED" if stun > 0 else ("DALIS +30%" if _vulnerable > 0 else "")
	GameManager.boss_vitals.emit(hp / BOSS_HP, "%s  %s" % [NAMES[phase], state], balance if flight > 0 else -1)


func _wings(open: bool) -> void:
	_sprite.texture = Art.texture("res://assets/sprites/roaches/boss_roach%s.png" % ("_wings" if open else ""))
	_sprite.position.y = 0
	_sprite.scale = Vector2.ONE


func can_take_damage() -> bool:
	return GameManager.boss_active and hp > 0 and protection <= 0 and not is_queued_for_deletion()


func take_damage(amount: float, bot := false, electric := false, parry := false, debug := false) -> void:
	if not can_take_damage():
		return
	var factor := 0.5 if flight > 0 else (1.5 if _fallen else (1.3 if _vulnerable > 0 else 1.0))
	var floor_hp := BOSS_HP * (PHASE_2 if phase == 0 else (PHASE_3 if phase == 1 else 0.0))
	if phase == 1 and not _first_flight and not debug:
		amount = minf(amount, hp - BOSS_HP * FLIGHT_1)
	hp = maxf(floor_hp, hp - amount * (1.0 if debug else factor))
	if SettingsManager.get_value(&"flash"):
		_flash = 0.075
	if not bot and not parry:
		AudioManager.play_hit()
	if hp <= 0:
		var world := get_parent().get_parent()
		for i in 9:
			Art.burst(world, global_position + Vector2.from_angle(i * TAU / 9) * randf_range(4,38), Color.GOLD if i % 2 else Color.ORANGE_RED, true)
		GameManager.request_screen_shake.emit(14, 0.65)
		GameManager.defeat_boss()
		return
	if hp <= floor_hp:
		_change_phase()
	elif phase == 1 and not _first_flight and hp <= BOSS_HP * FLIGHT_1:
		_first_flight = true
		_fly()
	elif flight > 0:
		if parry:
			balance += 35
		elif electric and _chain_cd <= 0:
			_chain_cd = 0.5
			balance += 20
		elif not bot and _player_cd <= 0:
			_player_cd = 0.25
			balance += 10
		if balance >= 100:
			_land()
			_fallen = true
			_sprite.scale = Vector2(1.3,0.66)
			create_tween().tween_property(_sprite, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK)
			_stagger(4.0 if electric else 3.0)
	_report()


func reflected() -> void:
	if not can_take_damage():
		return
	_taunt.text = ["ModCheck???", "CLUELESS", "Utandim bro"].pick_random()
	_taunt_left = 0.95
	_parries += 1
	if _parries % 5 == 0:
		_stagger(2.0)
	take_damage(BOSS_HP * 0.025, false, false, true)


func _stagger(seconds: float) -> void:
	stun = maxf(stun, seconds)
	_attack = Attack.NONE
	_shots = 0
	_gap = 1.2
	AudioManager.play_boss_stun()
	GameManager.request_screen_shake.emit(5,0.22)


func _fly() -> void:
	flight = 8
	balance = 0
	_player_cd = 0
	_chain_cd = 0
	_wings(true)


func _land() -> void:
	flight = 0
	_wings(false)
	Art.burst(get_parent(), position, Color.GOLD, true)


func _change_phase() -> void:
	phase += 1
	protection = 1.5
	_attack = Attack.NONE
	_shots = 0
	stun = 0
	_fallen = false
	_gap = 1.2
	_primary = PRIMARY[phase]
	_secondary = SECONDARY[phase]
	if flight > 0:
		_land()
	for bullet in get_tree().get_nodes_in_group(&"raid_bullets"):
		bullet.queue_free()
	GameManager.heal_player(GameManager.max_hp * 0.15)
	GameManager.boss_banner.emit(NAMES[phase], QUOTES[phase])
	AudioManager.play_boss_phase()
	queue_redraw()


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active() or not GameManager.boss_active:
		return
	_elapsed += delta
	_flash -= delta
	_taunt_left -= delta
	_taunt.visible = _taunt_left > 0
	if _taunt.visible:
		_taunt.position.x = clampf(position.x, 80, 560) - position.x - 76
	_sprite.modulate = Color(4,3,2) if _flash > 0 and SettingsManager.get_value(&"flash") else Color.WHITE
	_sprite.rotation = sin(_elapsed * 24) * 0.18 if stun > 0 else sin(_elapsed * 8) * 0.045
	queue_redraw()
	if protection > 0:
		protection -= delta
		if protection <= 0:
			if phase == 0:
				GameManager.boss_banner.emit(NAMES[0], QUOTES[0])
			elif phase == 2:
				_fly()
			_report()
		return
	if GameManager.no_parry_taunt_mode:
		_barrage_left -= delta
		if _barrage_left <= 0:
			_barrage_left += 3.2
			_taunt.text = TAUNTS[_taunt_index]
			_taunt_index = (_taunt_index + 1) % TAUNTS.size()
			_taunt_left = 1.6
			for i in range(-4, 5):
				_shoot(position.direction_to(BASE).rotated(i * 0.018) * (195 + i * 10), minf(0.035, 5.0 / GameManager.max_hp))
	_player_cd -= delta
	_chain_cd -= delta
	if flight > 0:
		flight -= delta
		_sprite.position.y = -9 + sin(_elapsed * 9) * 4
		_sprite.scale.x = 1 + 0.09 * sin(_elapsed * 40)
		if flight <= 0:
			_land()
			_report()
	if stun > 0:
		stun -= delta
		if stun <= 0:
			_fallen = false
			_report()
		return
	_primary -= delta
	_secondary -= delta
	_gap -= delta
	if _vulnerable > 0:
		_vulnerable -= delta
		if _vulnerable <= 0:
			_report()
		return
	if _attack != Attack.DIVE:
		_move(delta)
	if _shots > 0:
		_burst_cd -= delta
		if _burst_cd <= 0:
			_shoot(position.direction_to(BASE) * 115, 0.03)
			_shots -= 1
			_burst_cd = 0.25
			_gap = 1.2
		return
	if _attack != Attack.NONE:
		_windup -= delta
		if _attack == Attack.DIVE and _windup < 0.14:
			position = _dive_from.lerp(_mark.clamp(Vector2(26,76),Vector2(614,324)), clampf(1 - _windup / 0.14,0,1))
		if _windup <= 0:
			_execute()
	elif _gap <= 0:
		_schedule()


func _move(delta: float) -> void:
	match phase:
		0:
			position.x = clampf(position.x + _direction * 42 * delta,160,480)
			if position.x == 160 or position.x == 480:
				_direction *= -1
		1:
			_swap -= delta
			if _swap <= 0:
				_swap = 6
				_direction *= -1
			position = position.move_toward(Vector2(320 + 228 * _direction,132), 780 * delta)
		2:
			position = position.move_toward(get_global_mouse_position().clamp(Vector2(28,82),Vector2(612,300)),88 * delta)


func _schedule() -> void:
	var delay := maxf(0.7, pow(0.9, 1 + floorf((_elapsed - 75) / 10))) if _elapsed >= 75 else 1.0
	if _primary <= 0 and _primary <= _secondary:
		_primary = PRIMARY[phase] * delay
		_attack = Attack.SHOTS
		_windup = 0.6
	elif _secondary <= 0:
		_secondary = SECONDARY[phase] * delay
		_mark = get_global_mouse_position()
		match phase:
			0:
				_attack = Attack.EGGS
				_windup = 0.6
			1:
				_attack = Attack.WHIP
				_windup = 0.8
			2:
				_attack = Attack.DIVE
				_dive_from = position
				_windup = 0.7
				if _base_dive:
					_mark = BASE


func _shoot(motion: Vector2, ratio: float) -> void:
	var shot := RaidProjectile.new()
	get_parent().add_child(shot)
	shot.launch_boss(self, motion, ratio)


func _execute() -> void:
	var action := _attack
	_attack = Attack.NONE
	_gap = 1.2
	match action:
		Attack.SHOTS:
			match phase:
				0:
					_shots = 3
					_burst_cd = 0
				1:
					for i in range(-2,3):
						_shoot(position.direction_to(BASE).rotated(deg_to_rad(8 * i)) * 130,0.02)
				2:
					for i in 8:
						_shoot(Vector2.DOWN.rotated(i * TAU / 8) * 102,0.02)
		Attack.EGGS:
			var count := 0
			for bug: Cockroach in get_tree().get_nodes_in_group(Cockroach.GROUP):
				if bug.kind == Cockroach.Type.BABY and bug.can_take_damage():
					count += 1
			for i in mini(3,6-count):
				get_parent()._spawn(Cockroach.Type.BABY, position, Vector2.from_angle(i * TAU / 3) * 260)
		Attack.WHIP:
			Art.burst(get_parent(), _mark, Color.RED,true)
			if _mark.distance_to(get_global_mouse_position()) <= 40:
				GameManager.boss_slow = 2
				GameManager.take_player_damage(GameManager.max_hp * 0.06, 0.0)
		Attack.DIVE:
			position = _mark.clamp(Vector2(26,76),Vector2(614,324))
			var hit := _base_dive or _mark.distance_to(get_global_mouse_position()) <= 44
			_base_dive = not _base_dive
			_vulnerable = 1
			_report()
			Art.burst(get_parent(), position, Color.ORANGE_RED,true)
			GameManager.request_screen_shake.emit(4,0.18)
			if hit:
				GameManager.take_player_damage(GameManager.max_hp * 0.07, 0.0)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE / scale)
	if _attack in [Attack.WHIP,Attack.DIVE]:
		var dive := _attack == Attack.DIVE
		var radius := 44 if dive else 40
		var center := _mark - position
		draw_circle(center,radius,Color("ff283433"))
		draw_circle(center,radius * clampf(1 - _windup / (0.7 if dive else 0.8),0,1),Color("ff283475"))
		draw_arc(center,radius,0,TAU,48,Color("ff5454"),2)
	elif _attack == Attack.SHOTS:
		draw_arc(Vector2.ZERO,28 + _windup * 10,0,TAU,36,Color.ORANGE_RED,2)
		for i in [1,5,8][phase]:
			var ray := position.direction_to(BASE)
			if phase == 1:
				ray = ray.rotated(deg_to_rad((i-2)*8))
			elif phase == 2:
				ray = Vector2.DOWN.rotated(i * TAU / 8)
			draw_dashed_line(ray * 22,ray * 112,Color("ff855ebb"),1,5)
	elif protection > 0 or stun > 0:
		draw_arc(Vector2.ZERO,26,0,TAU,36,Color.GOLD,1)
