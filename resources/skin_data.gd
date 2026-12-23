class_name SkinData
extends Resource

enum Rarity { COMMON, RARE, EPIC, LEGENDARY }
enum Slot { CURSOR, POWER_STRIP, EFFECT }

@export var id: String
@export var display_name: String
@export var desc: String
@export var slot: Slot
@export var rarity: Rarity
@export var sprite_path: String
@export var accent_color: Color
