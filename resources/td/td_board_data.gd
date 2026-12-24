class_name TdBoardData
extends Resource
## World 2'deki bir diyar (harita). Resmi assets/sprites/maps/<id>.png. Dosyaları tools/build_world2.py üretir.

## Soket türleri: düz, altın pin (hasar), soğuk (hız), yüksek (menzil).
enum Socket { PLAIN, GOLD, COOL, HIGH }
## Diyarın güçlendirdiği kule sınıfı.
enum Favor { SCRAP, CHIP, BOTH }

@export var id := ""
@export var title := ""
@export var subtitle := ""
@export var ground := Color("7a5a44")
@export var trace := Color("d08a4a")
@export var favors := Favor.SCRAP
@export var paths: Array[PackedVector2Array] = []
@export var cpu := Vector2(570, 200)
@export var sockets := PackedVector2Array()
@export var socket_kinds := PackedInt32Array()
## "parmak*6@1.1 token*8@.3": düşman, adet, saniye aralığı. Gruplar sırayla gelir.
@export var waves := PackedStringArray()
@export var hp_scale := 1.0
@export var scrap_scale := 1.0
@export var boss := ""
## Büyük slop ilk kez silinince verilen Çip.
@export var chips := 2
