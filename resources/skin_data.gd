class_name SkinData
extends Resource

enum Rarity { COMMON, RARE, EPIC, LEGENDARY }
## Envanter sekmeleri. BOT ve ENEMY skinleri tek bir karaktere, ACC_* bütün gruba takılır.
enum Slot { CURSOR, POWER_STRIP, BOT, ENEMY, ACC_BOT, ACC_ENEMY, ACC_CURSOR }

@export var id: String
@export var display_name: String
@export var desc: String
@export var slot: Slot
@export var rarity: Rarity
@export var sprite_path: String
@export var accent_color: Color
## GameManager.equipped_skins anahtarı. BOT ve ENEMY'de CastArt sayfasının adıdır.
@export var key: String
## Aksesuarın duruşu. Karakterde: head, face, nose, float. İmleçte: hang, balloon, orbit, perch.
@export var fit: String
