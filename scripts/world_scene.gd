extends Node2D

var _background := ColorRect.new()
var _transition: Tween


func _ready() -> void:
	_background.size = Vector2(640, 360)
	_background.z_index = -10
	_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_background.color = GameManager.current_world.background_color
	add_child(_background)
	GameManager.world_changed.connect(_change_background)


func _change_background(world: WorldData) -> void:
	if _transition != null:
		_transition.kill()
	_transition = create_tween()
	_transition.tween_property(_background, "color", world.background_color, 0.4).set_trans(Tween.TRANS_SINE)
