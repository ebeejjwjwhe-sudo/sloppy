class_name UpgradeData
extends Resource

@export var id: String
@export var title: String
@export_multiline var description: String
@export var is_toggleable_feature: bool = false
@export var currency_type: String = "byte"
@export var jp_costs: Array[int] = []
@export var base_cost: float = 10.0
@export var cost_multiplier: float = 1.6
@export var max_level: int = 5
@export var required_upgrade_id: String = ""
@export var exclusive_with_id: String = ""
@export var secondary_required_id: String = ""
## GameManager._recalculate_stats icinde toplanan etki anahtari.
@export var effect_type: String
@export var effect_value: float = 1.0
## Kac Boss kesilince acilir (0 = bastan acik).
@export var min_prestige: int = 0
@export var tree_position: Vector2

var parent_id: String:
	get:
		return required_upgrade_id
