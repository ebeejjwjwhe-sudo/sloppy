extends "res://scripts/pause_menu_ui.gd"
## World 3'te arkaplan seçimi yoktur; ayarların geri kalanı aynıdır.


func _ready() -> void:
	super()
	_backs.set_process_unhandled_input(false)
	_backs.set_process_input(false)


func _sync_ease() -> void:
	super()
	_backs_button.hide()
	_keys.size.x = 264.0