class_name GloveData
extends Resource

@export var id: String
@export var glove_name: String
@export_multiline var description: String
@export_file("*.png") var sprite_path: String
@export var damage_bonus: float
@export var attack_speed_bonus: float
@export var crit_chance_bonus: float
@export var crit_damage_bonus: float
@export var byte_mult_bonus: float
@export var accent_color: Color = Color.WHITE
