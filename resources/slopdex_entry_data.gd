class_name SlopdexEntryData
extends Resource

@export var id: String
@export var entry_name: String
@export_multiline var flavor_text: String
@export_enum("Common", "Rare", "Epic", "Mythic") var rarity_tier: String
@export var rarity_color: Color
@export_range(1, 1000000) var drop_odds: int = 10
@export_enum("byte_mult", "damage_mult", "slop_luck") var bonus_type: String
@export var bonus_value: float = 0.10
@export var icon_color: Color
@export_file("*.png") var icon_path: String
