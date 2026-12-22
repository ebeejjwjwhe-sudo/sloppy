extends Node2D

const FIRST_STAGE: SlopObjectData = preload("res://resources/bozuk_yumurta.tres")
const MIN_DISTANCE := 75.0
const RESPAWN_DELAY := 0.5

@export var max_active_objects: int = 4

var _active: Array[SlopObject] = []


func _ready() -> void:
	for i in max_active_objects:
		_spawn()


func _spawn() -> void:
	if _active.size() >= max_active_objects:
		return
	for attempt in 64:
		var point := Vector2(randi_range(70, 570), randi_range(95, 315))
		if not _is_free(point):
			continue
		var obj := SlopObject.new()
		obj.data = FIRST_STAGE
		obj.position = point
		obj.scale = Vector2.ONE * 0.15
		obj.object_destroyed.connect(_on_destroyed)
		_active.append(obj)
		add_child(obj)
		var tween := obj.create_tween()
		tween.tween_property(obj, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return
	_schedule_spawn()


func _is_free(point: Vector2) -> bool:
	# En büyük katman ve üstündeki can çubuğu için de boşluk bırak.
	if absf(point.x - 320.0) < 150.0 and point.y < 120.0:
		return false
	for obj in _active:
		var gap := (obj.position - point).abs()
		if gap.length() < MIN_DISTANCE or (gap.x < 60.0 and gap.y < 70.0):
			return false
	return true


func _on_destroyed(obj: SlopObject) -> void:
	_active.erase(obj)
	_schedule_spawn()


func _schedule_spawn() -> void:
	get_tree().create_timer(RESPAWN_DELAY).timeout.connect(_spawn)
