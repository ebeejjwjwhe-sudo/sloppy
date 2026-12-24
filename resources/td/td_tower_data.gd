class_name TdTowerData
extends Resource
## World 2'deki bir kule. Dosyaları tools/build_world2.py üretir.

## SLIPPER terlik atar, GUST üfler, SMASH koşup ezer, CHAIN mail seker, PUDDLE yere macun döker,
## SNIPE uzaktan tek vurur, BEAM ısınan ışın, BLAST patlama, TEA yakındaki kuleleri hızlandırır.
enum Attack { SLIPPER, GUST, SMASH, CHAIN, PUDDLE, SNIPE, BEAM, BLAST, TEA }

## Diyarlar bir sınıfı güçlendirir (TdBoardData.favors).
enum Kind { SCRAP, CHIP }

@export var id := ""
@export var title := ""
## CastArt sayfası.
@export var sheet := ""
@export var kind := Kind.SCRAP
@export var tint := Color.WHITE
@export var role := ""
@export var attack := Attack.SLIPPER
@export var cost := 50
@export var damage := 10.0
@export var interval := 1.0
@export var reach := 100.0
## Saldırıya özel sayı: itme, sıçrama yarıçapı, zincir boyu, macun süresi, çay gücü.
@export var power := 0.0
## 3. seviyede kazandığı özellik.
@export var master_text := ""
## Boşsa baştan açıktır, değilse bu kartla açılır.
@export var unlock_card := ""
