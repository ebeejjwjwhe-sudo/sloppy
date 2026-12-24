class_name TdBoardData
extends Resource
## World 2'deki bir diyar: kulenin tırmandığı bir gökyüzü katı. Resmi assets/sprites/kule/sky_<id>.png. Dosyaları tools/build_world2.py üretir.

## Diyarın güçlendirdiği kat sınıfı.
enum Favor { SCRAP, CHIP, BOTH }

@export var id := ""
@export var title := ""
@export var subtitle := ""
@export var ground := Color("7a5a44")
@export var trace := Color("d08a4a")
@export var favors := Favor.SCRAP
## "parmak*6@1.1 token*8@.3": düşman, adet, saniye aralığı. Gruplar sırayla, sloplar bir soldan bir sağdan gelir.
@export var waves := PackedStringArray()
@export var hp_scale := 1.0
## Slop canı her dalgada bu kadar katlanır.
@export var growth := 1.5
@export var scrap_scale := 1.0
@export var boss := ""
## Büyük slop ilk kez silinince verilen Çip.
@export var chips := 2
## Diyarın olayı: yagmur, camur, kesinti, kum ya da guncelleme (TdGame uygular).
@export var event := ""
@export var event_title := ""
@export var event_text := ""
