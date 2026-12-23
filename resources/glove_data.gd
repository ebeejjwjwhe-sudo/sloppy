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

@export var damage_mult: float = 1.0
@export var interval_mult: float = 1.0
@export var aoe_radius_mult: float = 1.0
@export var is_starter: bool = false
@export var hit_vfx_type: String = "missing"
@export var tip_offset: Vector2 = Vector2(9, 9)
@export var glitch_amount: float = 0.0
@export var rainbow_speed: float = 0.0
