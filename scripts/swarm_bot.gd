class_name SwarmBot
extends Node2D

const Art := preload("res://scripts/pixel_art.gd")
const SPEED := 220.0
const HIT_INTERVAL := 0.75
const BOUNCE_TIME := 0.1

var _sprite := Sprite2D.new()
var _phase := 0.0
var approach := Vector2.RIGHT
var _cooldown := 0.0
var _bounce_left := 0.0


func _ready() -> void:
	z_index = 3
	_sprite.texture = Art.texture("res://assets/sprites/swarm_bot.png")
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)
	_phase = approach.angle()


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	_phase += delta * 9.0
	_sprite.position.y = roundf(1.5 * sin(_phase))
	_cooldown = maxf(0.0, _cooldown - delta * GameManager.bot_speed)
	if _bounce_left > 0.0:
		global_position += approach * 180.0 * minf(delta, _bounce_left)
		_bounce_left -= delta
		return

	var target := _nearest_target()
	if target == null:
		return
	var half_size := target.data.size * 0.5
	var direction := approach.abs() / half_size
	var edge := 1.0 / maxf(direction.x, direction.y)
	var contact := target.global_position + approach * (edge - 4.0)
	var destination := contact + approach * 10.0 if _cooldown > 0.05 else contact
	if absf(destination.x - global_position.x) > 0.5:
		_sprite.flip_h = destination.x < global_position.x
	global_position = global_position.move_toward(destination, SPEED * delta)
	if _cooldown <= 0.0 and global_position.is_equal_approx(contact):
		Art.burst(get_parent(), contact, Color("ffad43"))
		target.take_damage(GameManager.swarm_damage, true)
		_cooldown = HIT_INTERVAL
		_bounce_left = BOUNCE_TIME


func _nearest_target() -> SlopObject:
	var nearest: SlopObject
	var best := INF
	for node in get_tree().get_nodes_in_group(SlopObject.GROUP):
		var obj := node as SlopObject
		if obj == null or not obj.can_take_damage():
			continue
		var distance := global_position.distance_squared_to(obj.global_position)
		if distance < best:
			best = distance
			nearest = obj
	return nearest
