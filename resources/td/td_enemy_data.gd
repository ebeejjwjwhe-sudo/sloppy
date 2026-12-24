class_name TdEnemyData
extends Resource
## World 2'deki bir slop. Dosyaları tools/build_world2.py üretir.

enum Trait { NONE, HEAL, SPLIT, ARMOR, SHIELD, CARRIER, FLY, BOSS }

@export var id := ""
@export var title := ""
@export var sheet := ""
@export var hp := 20.0
@export var speed := 40.0
## Disket'e ulaşınca verdiği ısı.
@export var heat := 8.0
## Lehim ve Hurda.
@export var pay := 4.0
@export var scrap := 1.0
@export var radius := 12.0
@export var zoom := 1.0
## 0 tam savrulur, 1 hiç savrulmaz ve sersemlemez.
@export_range(0.0, 1.0) var weight := 0.0
@export var quirk := Trait.NONE
@export var power := 0.0
## İlk görüldüğünde akışa düşen ipucu.
@export var tip := ""
