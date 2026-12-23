class_name ElectricBot
extends Node2D

const Art := preload("res://scripts/pixel_art.gd")
const Targets := preload("res://scripts/chain_targets.gd")
const SPEED := 205.0
const STANDOFF := 56.0

var _sprite := Sprite2D.new()
var _cooldown := 0.0
var _phase := 0.0


func _ready() -> void:
	scale = Vector2.ONE * 0.72
	z_index = 3
	_sprite.texture = Art.texture("res://assets/sprites/electric_bot.png")
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)
	_phase = position.angle()
	GameManager.run_started.connect(_start)


func _start() -> void:
	_cooldown = get_index() * 0.17


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	_phase += delta * 6.0
	_sprite.position.y = roundf(2.0 * sin(_phase))
	_cooldown = maxf(0.0, _cooldown - delta * GameManager.bot_speed)
	var candidates: Array[Node2D] = []
	var orb_group := &"bridge_orbs" if GameManager.boss_active else SlopObject.GROUP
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
	for boss: BossCockroach in get_tree().get_nodes_in_group(&"boss"):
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
	var coil := _sprite.global_position + Vector2.UP * 7.0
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
	var bolt := ChainLightningVFX.new()
	add_child(bolt)
	bolt.setup(points)
	AudioManager.play_electric_zap(path.size() - 1)
	global_position += away * 4.0
	_sprite.scale = Vector2(1.35, 0.75)
	_sprite.modulate = Color(2.0, 2.5, 3.0)
	var flash := create_tween().set_parallel()
	flash.tween_property(_sprite, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK)
	flash.tween_property(_sprite, "modulate", Color.WHITE, 0.11)
