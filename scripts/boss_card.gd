extends CanvasLayer
## Boss girişinde, öfkelenince ve gardiyanlar gelince ekranı kesen isim kartı. Kendini siler.

const BAND_Y := 246.0
const HOLD := 1.75

## World 2'de açılır: orada GameManager'ın turu yoktur.
var always := false
var _small := ""
var _lines: PackedStringArray = []
var _tint := Color.WHITE
var _age := 0.0
var _board := Control.new()


func setup(small: String, lines: PackedStringArray, tint: Color) -> void:
	_small = small
	_lines = lines
	_tint = tint


func _ready() -> void:
	layer = 5
	_board.size = Vector2(640, 360)
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.draw.connect(_paint)
	add_child(_board)


func _process(delta: float) -> void:
	# Vuruş donması sırasında kart da donmasın.
	_age += delta / maxf(0.01, Engine.time_scale)
	_board.visible = always or GameManager.is_gameplay_active()
	_board.queue_redraw()
	if _age > HOLD + 0.5:
		queue_free()


func _paint() -> void:
	var enter := ease(clampf(_age / 0.28, 0.0, 1.0), 0.25)
	var leave := ease(clampf((_age - HOLD) / 0.35, 0.0, 1.0), 3.0)
	var half := 15.0 + 17.0 * _lines.size()
	var slide := (1.0 - enter) * -700.0 + leave * 700.0
	_board.draw_set_transform(Vector2(slide, BAND_Y), -0.035)
	for band: Array in [[half + 5.0, _tint], [half, Color("14101c")]]:
		var h: float = band[0]
		_board.draw_colored_polygon(PackedVector2Array([Vector2(-40, -h + 14), Vector2(680, -h - 3), Vector2(680, h - 14), Vector2(-40, h + 3)]), band[1])
	# Şeridin içinde akan uyarı çizgileri.
	for i in 26:
		var x := fmod(i * 28.0 + _age * 90.0, 728.0) - 40.0
		_board.draw_line(Vector2(x, half - 9), Vector2(x + 10, half - 17), Color(_tint, 0.55), 5)
	# Yazılar şeridin tersine kayar.
	_board.draw_set_transform(Vector2(-slide * 0.55, BAND_Y), -0.035)
	var font := ThemeDB.fallback_font
	_board.draw_string(font, Vector2(0, -half + 17), _small, HORIZONTAL_ALIGNMENT_CENTER, 640, 11, _tint)
	for i in _lines.size():
		var size := 28 if _lines.size() == 1 else 20
		while size > 10 and font.get_string_size(_lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > 600.0:
			size -= 1
		var jolt := Vector2(randf_range(-2, 2), randf_range(-1, 1)) if _age < 0.6 else Vector2.ZERO
		var at := Vector2(0, -half + 42 + i * 27) + jolt
		_board.draw_string_outline(font, at, _lines[i], HORIZONTAL_ALIGNMENT_CENTER, 640, size, 7, Color("0a0710"))
		_board.draw_string(font, at, _lines[i], HORIZONTAL_ALIGNMENT_CENTER, 640, size, Color.WHITE)
	_board.draw_set_transform(Vector2.ZERO)
