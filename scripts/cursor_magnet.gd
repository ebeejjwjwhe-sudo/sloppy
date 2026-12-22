extends Node2D

var _radius := 0.0
var _full := false


func _ready() -> void:
	GameManager.admin_panel_changed.connect(_sync.unbind(1))
	GameManager.run_started.connect(_sync)
	GameManager.run_ended.connect(_sync.unbind(1))
	GameManager.progress_restored.connect(_sync)
	GameManager.skill_tree_changed.connect(_sync.unbind(1))
	GameManager.slopdex_panel_changed.connect(_sync.unbind(1))
	GameManager.hardware_map_changed.connect(_sync.unbind(1))
	_sync()


func _sync() -> void:
	visible = GameManager.is_gameplay_active() and not GameManager.is_admin_open
	set_process(visible)
	if visible:
		_process(0.0)


func _process(_delta: float) -> void:
	global_position = get_global_mouse_position()
	_refresh()


func _refresh() -> void:
	var full: bool = not GameManager.can_collect_bytes()
	if _radius != GameManager.magnet_radius or _full != full:
		_radius = GameManager.magnet_radius
		_full = full
		queue_redraw()


func _draw() -> void:
	if _radius <= 0.0:
		return
	var color := Color("ff898969") if _full else Color("80fff580")
	draw_arc(Vector2.ZERO, _radius, 0.0, TAU, 128, color, 1.0)
