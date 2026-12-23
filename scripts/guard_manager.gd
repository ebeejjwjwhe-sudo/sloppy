extends Node2D
## Satın alınan güvenlik dayılarını prizin iki yanına oturtur.

const SEATS := [Vector2(238, 325), Vector2(402, 325)]
var _guards: Array[GuardBot] = []


func _ready() -> void:
	GameManager.upgrades_changed.connect(_sync)
	GameManager.run_ended.connect(_sweep.unbind(1))
	_sync()


func _sync() -> void:
	var count := mini(int(GameManager.stat("guard")), SEATS.size())
	while _guards.size() > count:
		_guards.pop_back().queue_free()
	while _guards.size() < count:
		var guard := GuardBot.new()
		guard.position = SEATS[_guards.size()]
		add_child(guard)
		_guards.append(guard)


func _sweep() -> void:
	for child in get_children():
		if child is GuardBot.Slipper:
			child.queue_free()
