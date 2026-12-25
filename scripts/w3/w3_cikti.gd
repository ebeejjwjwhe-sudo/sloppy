class_name W3Cikti
extends W3Prey
## Zip'ten dökülen dosya: altı bacak, sıfır plan. Işıktan kaçar, bir süre sonra duvara girer.

var _way := 1.0
var _life := 9.0
var _turn := 0.0


func _born() -> void:
	_way = [-1.0, 1.0].pick_random()


func _think(delta: float) -> void:
	_life -= delta
	_turn -= delta
	if _life <= 0.0:
		room.lose(self)
		return
	var gap := player_gap()
	if absf(gap.x) < 90.0 and _turn <= 0.0:
		_way = -signf(gap.x)
		_turn = 0.5
	if on_floor():
		vel.x = move_toward(vel.x, _way * 86.0, 700.0 * delta)
		if randf() < delta * 1.2:
			vel.y = -150.0
	_walk(delta)
	if grow > 0.6:
		_bump(0.7)
	face = 1 if _way > 0.0 else -1
	W3Art.show_frame(body, 4 if _flash > 0.0 else int(age * 13.0) % 4)


func _at_wall() -> void:
	_way = -_way
	vel.x = _way * 60.0