class_name W3Cubuk
extends W3Prey
## Araç Çubuğu: kurulumla bedava gelir. Oyuncunun üstüne yürür. Ölünce sahibinin canını da yakar (W3Arena.caught).

func _think(delta: float) -> void:
	var gap := player_gap()
	if on_floor() and gap.x != INF:
		vel.x = move_toward(vel.x, signf(gap.x) * (44.0 + 26.0 * grow), 300.0 * delta)
	_walk(delta)
	if on_floor():
		_bump(0.8)
	if absf(vel.x) > 4.0:
		face = 1 if vel.x < 0.0 else -1
	W3Art.show_frame(body, 4 if _flash > 0.0 or _squash > 0.5 else int(age * 9.0) % 4)