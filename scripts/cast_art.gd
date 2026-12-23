class_name CastArt
extends RefCounted
## Karakter kare sayfalarının tek kapısı. Sayfaları tools/build_cast.py üretir.

const Art := preload("res://scripts/pixel_art.gd")
## Karakterler 2/3 ölçekle basılır: 1920 genişlikte her sprite pikseli tam 2 ekran pikselidir.
const PX := 2.0 / 3.0
## Sütun = kare, satır = kıyafet ya da sürüm.
const GRID: Dictionary[String, Vector2i] = {
	"roach_normal": Vector2i(6, 1), "roach_fast": Vector2i(6, 1), "roach_tank": Vector2i(6, 1),
	"roach_carrier": Vector2i(6, 1), "roach_baby": Vector2i(6, 1), "roach_sniper": Vector2i(6, 1),
	"captcha": Vector2i(5, 1), "clippy": Vector2i(5, 1), "popup": Vector2i(5, 1), "deepfake": Vector2i(5, 1),
	"capacitor": Vector2i(4, 1), "null_pointer": Vector2i(4, 1), "firewall": Vector2i(4, 1),
	"intern": Vector2i(7, 5), "reply_bot": Vector2i(4, 1), "guard": Vector2i(7, 1),
	"boss": Vector2i(6, 5), "boss_rage": Vector2i(6, 5), "guardian": Vector2i(4, 10), "boss_item": Vector2i(1, 5), "boss_prop": Vector2i(1, 3), "boss_icon": Vector2i(1, 5), "heart": Vector2i(2, 1),
}


static func sheet(id: String) -> Texture2D:
	return Art.texture("res://assets/sprites/cast/%s.png" % id)


static func grid(id: String) -> Vector2i:
	return GRID.get(id, Vector2i(4, 1) if id.begins_with("orb_") else Vector2i.ONE)


static func cell(id: String) -> Vector2:
	return sheet(id).get_size() / Vector2(grid(id))


## Sayfanın ilk karesi, simge olarak.
static func portrait(id: String) -> AtlasTexture:
	var face := AtlasTexture.new()
	face.atlas = sheet(id)
	face.region = Rect2(Vector2.ZERO, cell(id))
	return face


static func dress(sprite: Sprite2D, id: String) -> void:
	sprite.frame = 0
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.texture = sheet(id)
	sprite.hframes = grid(id).x
	sprite.vframes = grid(id).y
	sprite.scale = Vector2.ONE * PX


## Kareyi, çizim yapan düğümün o anki dönüşümüyle basar.
static func stamp(canvas: CanvasItem, id: String, frame := 0, row := 0, zoom := PX, tint := Color.WHITE, at := Vector2.ZERO) -> void:
	var extent := cell(id)
	canvas.draw_texture_rect_region(sheet(id), Rect2(at - extent * zoom * 0.5, extent * zoom), Rect2(Vector2(frame, row) * extent, extent), tint)


static func shadow(canvas: CanvasItem, y: float, width: float) -> void:
	canvas.draw_set_transform(Vector2(0, y), 0.0, Vector2(1, 0.28))
	canvas.draw_circle(Vector2.ZERO, width * 0.5, Color(0.08, 0.05, 0.11, 0.45))
	canvas.draw_set_transform(Vector2.ZERO)
