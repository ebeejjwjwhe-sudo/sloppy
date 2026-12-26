class_name W3PistRoom
extends W3Room
## Bir parkurun yeri ve rengi. Odası yoktur, parkur salonundan (kat 2) girilir; para o katın cebine yazılır.


func is_open() -> bool:
	return game.progress.opened > W3Progress.PARKUR


func refresh_rules() -> void:
	pass
