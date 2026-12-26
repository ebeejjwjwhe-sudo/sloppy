class_name W3Pad
extends RefCounted
## Bir katın gördüğü girdi. Oyunda W3Game, denemede robot (W3Kat.bot) doldurur; kat klavyeye kendisi bakmaz.

var move := Vector2.ZERO
## Farenin 640x360 ekrandaki yeri.
var aim := Vector2(320, 180)
## Sol tık: basılı mı, bu karede mi basıldı.
var fire := false
var tap := false
## Sağ tık (bu karede).
var alt := false
## Sağ tık basılı mı.
var grip := false
## Boş hücreye dolgu: F (bu karede).
var fill := false
## Boşluk: basılı mı, bu karede mi basıldı.
var jump := false
var hop := false
## Shift (bu karede).
var dash := false
## Bu karede basılan rakam (1-9), yoksa 0.
var digit := 0


func clear() -> void:
	move = Vector2.ZERO
	fire = false
	grip = false
	jump = false
	settle()


## Tek karelik olanlar adım sonunda söner.
func settle() -> void:
	tap = false
	alt = false
	fill = false
	hop = false
	dash = false
	digit = 0
