extends Node2D


func _ready() -> void:
	GameManager.upgrades_changed.connect(_sync_bots)
	_sync_bots()


func _sync_bots() -> void:
	while get_child_count() > GameManager.electric_bot_count:
		var extra := get_child(-1)
		remove_child(extra)
		extra.queue_free()
	while get_child_count() < GameManager.electric_bot_count:
		var bot := ElectricBot.new()
		var direction := Vector2.UP.rotated(TAU * get_child_count() / 3.0)
		bot.position = Vector2(320, 180) + direction * 56.0
		add_child(bot)
