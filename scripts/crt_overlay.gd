extends CanvasLayer
## Tüm ekranın üstündeki statik CRT katmanı. Hiçbir girdiyi yakalamaz.

const LINE_ALPHA := 0.045
const CORNER_ALPHA := 0.12


func _ready() -> void:
	layer = 115
	var lines := Image.create_empty(2, 4, false, Image.FORMAT_RGBA8)
	for y in [0, 2]:
		lines.fill_rect(Rect2i(0, y, 2, 1), Color(0, 0, 0, LINE_ALPHA))
	_cover(lines, TextureRect.STRETCH_TILE)

	var frame := Image.create_empty(160, 90, false, Image.FORMAT_RGBA8)
	for y in 90:
		for x in 160:
			var bend := pow(absf(x - 79.5) / 79.5, 4) + pow(absf(y - 44.5) / 44.5, 4)
			frame.set_pixel(x, y, Color(0, 0, 0, clampf((bend - 0.8) / 1.2, 0, 1) * CORNER_ALPHA))
	_cover(frame, TextureRect.STRETCH_SCALE)


func _cover(image: Image, mode: TextureRect.StretchMode) -> void:
	var rect := TextureRect.new()
	rect.texture = ImageTexture.create_from_image(image)
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = mode
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
