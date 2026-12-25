class_name W3Selale
extends W3Room
## İndirme Şelalesi: dosyalar yukarıdan iner. Kayalara tırman, havada sektir, %90'da kes.

const ROCKS := [[182.0, 54.0, 54.0], [268.0, 104.0, 56.0], [354.0, 58.0, 54.0], [430.0, 112.0, 60.0], [346.0, 160.0, 50.0]]


func ledges() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for rock: Array in ROCKS:
		result.append(Rect2(data.inward(rock[0]) - rock[2] * 0.5, data.floor_y() - rock[1], rock[2], 6.0))
	return result


func _spawn(_delta: float) -> void:
	var wide := 1.0 + game.progress.board_gain("selale", 0)
	if _spawn_left > 0.0 or prey.size() >= 5 + int(wide * 4.0):
		return
	_spawn_left = randf_range(0.8, 1.3) / wide
	var roll := randf()
	var rare := 1.0 + game.progress.total("nadir") * 0.5
	var kind := "film" if roll < 0.13 * rare else ("korsan" if roll < 0.30 * rare else "mp3")
	add_prey(kind, Vector2(rand_x(180.0), data.area.position.y + 24.0))