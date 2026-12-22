extends Node2D

var _radius := 0.0
var _full := false


func _ready() -> void:
	GameManager.skill_tree_changed.connect(_on_tree_changed)
	GameManager.slopdex_panel_changed.connect(_on_tree_changed)
	GameManager.upgrades_changed.connect(_refresh)
	_on_tree_changed(GameManager.is_any_panel_open())


func _on_tree_changed(open: bool) -> void:
	visible = not open
	set_process(not open)
	_refresh()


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
	var color := Color("ff898969") if _full else Color("80fff580")
	draw_arc(Vector2.ZERO, _radius, 0.0, TAU, 128, color, 1.0)
