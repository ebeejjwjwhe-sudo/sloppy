class_name W3Pup
extends Node2D
## YAVRU: oda sen yokken de kazanır (hesabı W3Progress.passive). Buradaki yalnız görüntüsü: koşar, havlar, avı ısırır, yorulunca oturur.

var game: W3Game
var room: W3Room
var _body: Sprite2D
var _age := 0.0
var _sit := 0.0
var _goal := 0.0
var _vel := Vector2.ZERO
var _face := 1
var _bite := 0.0


func setup(to_game: W3Game, to_room: W3Room, x: float) -> void:
	game = to_game
	room = to_room
	position = Vector2(x, room.data.floor_y())
	_goal = x
	_age = randf() * 4.0
	_body = W3Art.sprite("yavru")
	_body.position.y = -15.0
	z_index = 1
	add_child(_body)


func tick(delta: float) -> void:
	_age += delta
	_sit -= delta
	_bite -= delta
	var ground := room.data.floor_y()
	_vel.y += 900.0 * delta
	if _sit > 0.0:
		_vel.x = move_toward(_vel.x, 0.0, 700.0 * delta)
	else:
		var target := _nearest()
		if target != null:
			_goal = target.position.x
			if _bite <= 0.0 and absf(target.position.x - position.x) < 24.0 and target.center().y > position.y - 74.0:
				_bite = 1.1
				_vel.y = -210.0 if target.center().y < position.y - 24.0 else -90.0
				target.hurt(game.blade(room) * 0.25, Vector2(_face, -0.3), 0.3)
				if room.has_player():
					game.audio.play("hav", randf_range(1.1, 1.5), 700)
				if randf() < 0.25:
					_sit = randf_range(1.0, 2.4)
		elif absf(_goal - position.x) < 8.0:
			_goal = room.rand_x(130.0)
			if randf() < 0.5:
				_sit = randf_range(0.8, 2.0)
		var way := signf(_goal - position.x)
		_vel.x = move_toward(_vel.x, way * 118.0, 520.0 * delta)
	position += _vel * delta
	if position.y >= ground:
		position.y = ground
		_vel.y = 0.0
	var span := room.span()
	position.x = clampf(position.x, span.x + 14.0, span.y - 14.0)
	if absf(_vel.x) > 6.0:
		_face = 1 if _vel.x > 0.0 else -1
	_body.scale.x = W3Art.PX * _face
	W3Art.show_frame(_body, 8 if _bite > 0.85 else (6 + int(_age * 6.0) % 2 if _sit > 0.0 and absf(_vel.x) < 10.0 else int(_age * 13.0) % 6))


func _nearest() -> W3Prey:
	var best: W3Prey = null
	var reach := 260.0
	for item in room.prey:
		var gap := absf(item.position.x - position.x)
		if not item.gone and gap < reach and item.center().y > position.y - 110.0 and absf(room.data.door_x() - item.position.x) > 120.0:
			reach = gap
			best = item
	return best