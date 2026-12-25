class_name SwarmBot
extends Node2D
## "Stajyer": monitör kafalı, kravatlı maaşsız bot. Orb'lara koşar, zıplar ve klavyeyi kafasına indirir.

const Art := preload("res://scripts/pixel_art.gd")
const SPEED := 165.0
const WINDUP := 0.16
const RECOVER := 0.14
const SHOUTS := ["maas yatti mi?", "Ctrl+Orb!", "CV'me yazarim", "staj defteri!", "hallederiz abi", "bu benim isim mi?", "mesai kac?", "deploy ettim"]
enum State { RUN, WINDUP, RECOVER }

var approach := Vector2.RIGHT
var _state := State.RUN
var _timer := 0.0
var _cooldown := 0.0
var _phase := randf() * TAU
var _facing := 1.0
var _target: Node2D
var _shout := ""
var _shout_left := 0.0
var _idle := false


func _ready() -> void:
	z_index = 3


func _process(delta: float) -> void:
	# Karanlıkta botlar kördür.
	if not GameManager.is_gameplay_active() or GameManager.lights_out:
		return
	queue_redraw()
	_phase += delta * 14.0
	_shout_left = maxf(0.0, _shout_left - delta)
	_cooldown = maxf(0.0, _cooldown - delta * GameManager.bot_speed)
	if _state != State.RUN:
		_timer -= delta * GameManager.bot_speed
		if _timer <= 0.0:
			if _state == State.WINDUP:
				_slam()
				_state = State.RECOVER
				_timer = RECOVER
			else:
				_state = State.RUN
		return
	if not is_instance_valid(_target) or not _target.can_take_damage():
		_target = _nearest_target()
	_idle = _target == null
	if _idle:
		return
	# Her stajyer hedefe kendi tarafından yanaşır, üst üste binmezler.
	var spot := _target.global_position + Vector2(signf(approach.x + 0.01) * 23.0, approach.y * 9.0)
	_facing = signf(_target.global_position.x - global_position.x + 0.01)
	global_position = global_position.move_toward(spot, SPEED * GameManager.bot_speed * delta)
	if _cooldown <= 0.0 and global_position.distance_to(spot) < 3.0:
		_state = State.WINDUP
		_timer = WINDUP


func _slam() -> void:
	_cooldown = GameManager.swarm_interval
	if not is_instance_valid(_target) or not _target.can_take_damage():
		return
	Art.burst(get_parent(), global_position + Vector2(_facing * 18, -4), Color("ffe45c"), false, 6)
	if _target is SlopObject:
		_target.take_damage(GameManager.swarm_damage, true, false, false, "", 1.0, global_position)
	else:
		_target.take_damage(GameManager.swarm_damage, true)
	if _shout_left <= 0.0 and randf() < 0.10:
		_shout = SHOUTS.pick_random()
		_shout_left = 1.4


func _nearest_target() -> Node2D:
	var nearest: Node2D
	var best := INF
	for group: StringName in [SlopObject.GROUP, CodeBlock.GROUP, &"boss_targets"]:
		for obj: Node2D in get_tree().get_nodes_in_group(group):
			if not obj.can_take_damage():
				continue
			# Boss sahnedeyken stajyer cesaretlenir.
			var distance := global_position.distance_squared_to(obj.global_position) * (0.1 if group == &"boss_targets" else 1.0)
			if distance < best:
				best = distance
				nearest = obj
	return nearest


func _draw() -> void:
	var run := _state == State.RUN and not _idle
	var hop := absf(sin(_phase)) * 3.0 if run else 0.0
	var squash := Vector2.ONE
	var pose := int(_phase * 0.7) % 4 if run else 6
	if _state == State.WINDUP:
		var t := 1.0 - clampf(_timer / WINDUP, 0, 1)
		hop = 13.0 * sin(t * PI * 0.5)
		pose = 4
		squash = Vector2(0.88, 1.15)
	elif _state == State.RECOVER:
		pose = 5
		squash = Vector2(1.25, 0.75)
	elif _idle:
		# Ayakta uyur, başı öne düşer.
		squash = Vector2(1.0, 1.0 + 0.04 * sin(Time.get_ticks_msec() * 0.004))
	CastArt.shadow(self, 13, 20)
	draw_set_transform(Vector2(0, 1 - hop), 0.10 * sin(_phase) if run else 0.0, Vector2(_facing, 1) * squash)
	CastArt.stamp(self, "intern", pose, get_index() % CastArt.GRID["intern"].y)
	CastArt.accessorize(self, "acc_bot", "intern", pose)
	draw_set_transform(Vector2.ZERO)
	RetroUI.draw_bubble(self, Vector2(0, -20 - hop), "zzz" if _idle else (_shout if _shout_left > 0.0 else ""))
