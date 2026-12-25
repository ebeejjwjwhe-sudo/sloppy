class_name W3Otlak
extends W3Room
## Kısayol Otlağı: kovalamaca. Sürü kaçar, inek durur, altın kısayol arada bir geçer.

var _rare := 16.0


func ledges() -> Array[Rect2]:
	return [Rect2(data.inward(372.0) - 42.0, data.floor_y() - 52.0, 84.0, 6.0)]


func _spawn(delta: float) -> void:
	var herd := 4 + game.progress.board_level("otlak", 1)
	if _spawn_left <= 0.0 and count(["koyun", "pembe"]) < herd:
		_spawn_left = 1.5 / (1.0 + 0.22 * game.progress.board_level("otlak", 1))
		var item := add_prey("pembe" if randf() < 0.18 else "koyun", Vector2(rand_x(), data.floor_y()))
		item.vel.y = -190.0
		game.fx.dust(item.position, 0.0, 5)
	if count(["inek"]) < 1 + int(game.progress.board_level("otlak", 1) >= 4) and randf() < delta * 0.16:
		add_prey("inek", Vector2(rand_x(240.0), data.floor_y()))
	if not has_player():
		return
	_rare -= delta * (1.0 + game.progress.total("nadir"))
	if _rare <= 0.0:
		_rare = randf_range(26.0, 40.0)
		var gold := add_prey("altin", Vector2(data.inward(data.area.size.x - 30.0), data.floor_y()))
		game.fx.ring(gold.center(), RetroUI.ACCENT_AMBER, 60.0, 0.5)
		game.fx.word(gold.center() - Vector2(0, 24), "ALTIN KISAYOL!", RetroUI.ACCENT_AMBER, 12, 1.2)
		game.audio.play("karisim", 1.5, 500, -8.0)