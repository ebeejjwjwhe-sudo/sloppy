class_name SlopObjectData
extends Resource

@export var object_name: String
@export var max_hp: float = 5.0
@export var byte_reward: float = 4.0
@export var xp_reward: float = 2.0
@export var color: Color = Color.YELLOW
@export var size: Vector2 = Vector2(48, 48)
@export var next_stage: SlopObjectData
@export_file("*.png") var sprite_path: String
## CastArt kare sayfası (orb_*).
@export var art: String
## Ait olduğu kademe. Aynı kademedeki orbların canı ve parası birbirine yakındır.
@export var tier := 1
## Boş değilse orb, ağaçta bu kart alınınca çıkmaya başlar.
@export var upgrade_id: String
