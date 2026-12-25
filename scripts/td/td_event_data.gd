class_name TdEventData
extends Resource
## Bir diyar olayının yazıları ve süresi. Ne yaptığı scripts/td/events/ altındadır. Dosyaları tools/build_world2.py üretir.

@export var id := ""
@export var title := ""
## Oyuncuya ne yapacağını söyleyen tek cümle.
@export var hint := ""
## Kendi diyarı; -1 ise her diyarda çıkar.
@export var board := -1
@export var seconds := 14.0
## Havanın ve afişin rengi.
@export var tint := Color.WHITE
## Afişteki simge: TdEvent.SHEETS sayfası ve karesi.
@export var icon := ""
@export var icon_frame := 0
