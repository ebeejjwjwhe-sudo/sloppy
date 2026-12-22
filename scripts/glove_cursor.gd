extends CanvasLayer

const Art := preload("res://scripts/pixel_art.gd")
const REST := Vector2(1.25, 1.25)

var _sprite := Sprite2D.new()
var _motion: Tween
var _focused := true


func _ready() -> void:
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = REST
	add_child(_sprite)
	_focused = get_window().has_focus()
	GameManager.glove_changed.connect(_sync.unbind(1))
	GameManager.admin_panel_changed.connect(_sync.unbind(1))
	GameManager.run_started.connect(_sync)
	GameManager.run_ended.connect(_sync.unbind(1))
	GameManager.skill_tree_changed.connect(_sync.unbind(1))
	GameManager.slopdex_panel_changed.connect(_sync.unbind(1))
	GameManager.hardware_map_changed.connect(_sync.unbind(1))
	GameManager.player_slapped.connect(_slap)
	_sync()


func _notification(what: int) -> void:
	if not is_node_ready():
		return
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			_focused = false
			_sync()
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_WM_WINDOW_FOCUS_IN:
			_focused = true
			_sync()


func _exit_tree() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _sync() -> void:
	var glove := GameManager.get_equipped_glove()
	var active := _focused and GameManager.is_gameplay_active() and not GameManager.is_admin_open and glove != null
	if active:
		_sprite.texture = Art.texture(glove.sprite_path)
		active = _sprite.texture != null
	visible = active
	set_process(active)
	if active:
		_process(0.0)
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		if _motion != null:
			_motion.kill()
		_sprite.rotation = 0.0
		_sprite.scale = REST
		_sprite.modulate = Color.WHITE


func _process(_delta: float) -> void:
	_sprite.position = get_viewport().get_mouse_position()


func _slap(_world_pos: Vector2, critical: bool) -> void:
	if not visible:
		return
	if _motion != null:
		_motion.kill()
	_motion = create_tween()
	_motion.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_sprite.modulate = Color(2.1, 1.9, 1.5) if critical else Color.WHITE
	_motion.tween_property(_sprite, "rotation_degrees", -39.0 if critical else -24.0, 0.04)
	_motion.parallel().tween_property(_sprite, "scale", REST * (1.55 if critical else 1.3), 0.04)
	_motion.set_trans(Tween.TRANS_BACK)
	_motion.tween_property(_sprite, "rotation_degrees", 0.0, 0.13)
	_motion.parallel().tween_property(_sprite, "scale", REST, 0.13)
	_motion.parallel().tween_property(_sprite, "modulate", Color.WHITE, 0.09)
