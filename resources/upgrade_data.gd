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
@export_enum("click_damage", "max_storage", "magnet_radius", "attack_speed", "double_drop", "swarm_count", "slop_luck", "run_duration", "crit_chance", "crit_damage", "ai_font_crit", "magnet_power", "max_hp_pct", "hp_regen", "damage_reduction", "unlock_glove", "companion_ps2", "companion_twitch_mod", "orb_count", "orb_respawn", "electric_bot_count", "chain_length", "chain_range_pct", "electric_damage_pct", "max_shield", "shield_regen", "orb_lifesteal", "roach_lifesteal", "overtime_resist", "anne_terligi", "double_tap", "pecete_ganimet", "jp_crit_xp", "jp_byte_mult", "jp_golden_orb", "jp_trafo_boost", "jp_parry_unlock", "jp_parry_window", "jp_parry_lightning", "jp_parry_explode", "jp_parry_golden", "jp_rage_unlock", "jp_rage_duration", "jp_rage_power", "jp_rage_nova", "jp_chain_overload", "jp_twin_bot", "jp_rage_bots", "orb_split_chance", "roach_explode_chance", "roach_spawn_orb_chance", "swarm_armor_per_enemy", "jp_pulse_bolts", "unlock_code_block") var effect_type: String
@export var effect_value: float = 1.0
@export var tree_position: Vector2

# Bazı önkoşullar kaynak adını kullanır. Kayıt anahtarları değişmez.
var parent_id: String:
	get:
		match required_upgrade_id:
			"slop_farm":
				return "orb_count"
			"storage_capacity":
				return "winrar"
			"kacak_hat_cekimi":
				return "chain_length"
			"kacak_wifi":
				return "run_duration"
			"kirilmaz_cam":
				return "max_hp_pct"
		return required_upgrade_id
