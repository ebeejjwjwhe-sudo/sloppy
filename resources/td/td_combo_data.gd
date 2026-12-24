class_name TdComboData
extends Resource
## World 2: üst üste gelince denk düşen iki kat. tools/build_world2.py üretir.

## Alttaki ve hemen üstündeki katın kimliği.
@export var below := ""
@export var above := ""
@export var title := ""
@export var joke := ""
## Prompt bu ikiliden geçerken bu kadar daha büyür.
@export var power := 0.2