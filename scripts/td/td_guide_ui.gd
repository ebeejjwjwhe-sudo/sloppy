extends "res://scripts/bittekin_ui.gd"
## Bittekin'in World 2 hali: aynı pencere ve balon, konuları td_lines.gd'dedir.

const Talk := preload("res://scripts/td/td_lines.gd")

var game: TdGame


func _ready() -> void:
	super()
	game.finished.connect(_on_finished)


func _topic_data(id: String) -> Dictionary:
	return Talk.TOPICS[id]


func _known() -> bool:
	return "hurda_giris" in GameManager.guide_seen


func _free() -> bool:
	return game.phase == TdGame.Phase.HUB and not GameManager.is_admin_open and not get_tree().paused


# Atlanan konu kalmaz ama art arda da binmez: yalnızca son açılan anlatılır.
func _pending() -> String:
	if not _known():
		return "hurda_giris"
	var topic: String = Talk.BOARD_TOPICS[game.progress.cleared]
	return topic if topic not in GameManager.guide_seen else ""


func _on_finished(summary: Dictionary) -> void:
	_nag = randf_range(14.0, 22.0)
	_taunt = Talk.WIN.pick_random() if summary.won else Talk.pick_loss(summary.wave, summary.kills)


func _on_broke() -> void:
	if _broke_wait <= 0.0 and _grudge <= 0.0 and _known():
		_broke_wait = 14.0
		_say(Talk.BROKE.pick_random())
