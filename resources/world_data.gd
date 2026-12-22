class_name WorldData
extends Resource

@export var id: String
@export var world_index: int = 1
@export var world_name: String
@export var subtitle: String
@export var background_color: Color
@export var accent_color: Color
@export var advanced_object: SlopObjectData
@export var starter_object: SlopObjectData
@export var break_goal: int = 10
@export var slopdex_entries: Array[SlopdexEntryData] = []
