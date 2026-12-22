class_name WorldData
extends Resource

@export var id: String
@export var world_index: int = 1
@export var world_name: String
@export var subtitle: String
@export var background_color: Color
@export var accent_color: Color
@export var unlock_cost_bytes: float = 0.0
@export var base_storage_bonus: float = 0.0
@export var storage_multiplier: float = 1.0
@export var max_active_objects: int = 4
@export var starter_object: SlopObjectData
@export var break_goal: int = 10
@export var slopdex_entries: Array[SlopdexEntryData] = []
