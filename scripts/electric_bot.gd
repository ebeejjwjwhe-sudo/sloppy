class_name ElectricBot
extends Node2D
## "Reply-All Botu": kucağında laptop, tüm şirkete mail atar. Mail hedeften hedefe seker.

const Art := preload("res://scripts/pixel_art.gd")
const Targets := preload("res://scripts/chain_targets.gd")
const SPEED := 205.0
const STANDOFF := 56.0

var _sprite := Sprite2D.new()
var _cooldown := 0.0
var _phase := 0.0
var _sent := 0.0


func _ready() -> void:
	z_index = 3
	add_child(_sprite)
	_sprite.draw.connect(_draw_body)
	_phase = position.angle()
	GameManager.run_started.connect(_start)


func _start() -> void:
	_cooldown = get_index() * 0.17


func _process(delta: float) -> void:
	# Karanlıkta botlar kördür.
	if not GameManager.is_gameplay_active() or GameManager.lights_out:
		return
	_phase += delta * 6.0
	_sent = maxf(0.0, _sent - delta)
	_sprite.queue_redraw()
	_sprite.position.y = roundf(2.0 * sin(_phase))
	_cooldown = maxf(0.0, _cooldown - delta * GameManager.bot_speed)
	var candidates: Array[Node2D] = []
	var orb_group := SlopObject.GROUP
	for node in get_tree().get_nodes_in_group(orb_group):
		if node is SlopObject and node.can_take_damage():
			candidates.append(node)
	for node in get_tree().get_nodes_in_group(Cockroach.GROUP):
		if node is Cockroach and node.can_take_damage():
			candidates.append(node)
	for wall: FirewallWallPiece in get_tree().get_nodes_in_group(FirewallWallPiece.GROUP):
		if wall.can_take_damage():
			candidates.append(wall)
	for piece: CodeBlock in get_tree().get_nodes_in_group(CodeBlock.GROUP):
		if piece.can_take_damage():
			candidates.append(piece)
	for boss: Node2D in get_tree().get_nodes_in_group(&"boss_targets"):
		if boss.can_take_damage():
			candidates.append(boss)
	var target := Targets.nearest(global_position, candidates)
	if target == null:
		return
	var away := target.global_position.direction_to(global_position)
	if away.is_zero_approx():
		away = Vector2.UP
	var destination := target.global_position + away * STANDOFF
	global_position = global_position.move_toward(destination, SPEED * delta)
	var distance := global_position.distance_to(target.global_position)
	if _cooldown <= 0.0 and distance >= 48.0 and distance <= 65.0:
		_cooldown = GameManager.electric_attack_interval
		_fire(Targets.build(target, candidates, GameManager.chain_length, GameManager.chain_range), away)


func _fire(path: Array[Node2D], away: Vector2) -> void:
	var coil := _sprite.global_position + Vector2.DOWN * 7.0
	var points: Array[Vector2] = [coil]
	var power := 1.0
	var visited := {}
	for depth in mini(path.size(), Targets.MAX_DEPTH + 1):
		var target := path[depth]
		if target is CodeBlock:
			target = target.lightning_target()
		if visited.has(target) or not target.can_take_damage():
			continue
		var origin := points.back() as Vector2
		points.append(target.global_position)
		Targets.hit(target, GameManager.electric_damage * power, origin, depth, visited, true, true)
		power = maxf(0.5, power * 0.8)
	_sent = 0.6
	var bolt := MailChainVFX.new()
	add_child(bolt)
	bolt.setup(points)
	AudioManager.play_electric_zap(path.size() - 1)
	global_position += away * 4.0
	_sprite.scale = Vector2(1.35, 0.75)
	_sprite.modulate = Color(2.0, 2.5, 3.0)
	var flash := create_tween().set_parallel()
	flash.tween_property(_sprite, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK)
	flash.tween_property(_sprite, "modulate", Color.WHITE, 0.11)


func _draw_body() -> void:
	CastArt.shadow(_sprite, 24 - _sprite.position.y, 20)
	# Göndere basar, bir an sonra pişman olur.
	var pose := 2 if _sent > 0.16 else (3 if _sent > 0.0 else int(_phase * 3.0) % 2)
	_sprite.draw_set_transform(Vector2.ZERO, 0.08 * sin(_phase * 0.7))
	CastArt.stamp(_sprite, "reply_bot", pose)
	CastArt.accessorize(_sprite, "acc_bot", "reply_bot", pose)
	_sprite.draw_set_transform(Vector2.ZERO)
	RetroUI.draw_bubble(_sprite, Vector2(0, -22), "GONDER!" if _sent > 0.16 else ("eyvah" if _sent > 0.0 else ""))
