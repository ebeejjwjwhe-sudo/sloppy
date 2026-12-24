extends CanvasLayer
## Ayarlar penceresinin beklediği "ana menü" yerine geçer: World 2'de ana menü World 1 sahnesindedir.

signal settings_requested


func _init() -> void:
	visible = false


func open() -> void:
	GameManager.open_chapter(GameManager.CHAPTER_1)


func close() -> void:
	pass
