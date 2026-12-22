extends Node2D


func _ready() -> void:
	GameManager.upgrades_changed.connect(_sync_bots)
	_sync_bots()


func _sync_bots() -> void:
	while get_child_count() > GameManager.swarm_count:
		var extra := get_child(-1)
		remove_child(extra)
		extra.queue_free()
	while get_child_count() < GameManager.swarm_count:
		var bot := SwarmBot.new()
		var index := get_child_count()
		bot.approach = Vector2.from_angle(2.4 * index)
		bot.position = Vector2(320, 180) + bot.approach * 24.0
		add_child(bot)
