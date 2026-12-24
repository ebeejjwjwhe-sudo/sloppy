extends CanvasLayer
## Halis'i çok dürtmenin cezası: özür yağmuru. Ekran "Haklısınız!" balonlarıyla dolar, sonra hepsi silinir ve Halis burnunun dibinde belirir.
## Bittekin'in ekran kırmasının (screen_shatter.gd) yerine geçer, aynı üç şeyi sunar: active, play(), finished.

signal finished

const Talk := preload("res://scripts/td/td_lines.gd")
const COUNT := 64
const LENGTH := 6.4
## Balonların silindiği ve yüzün belirdiği an.
const HUSH := 3.6
const FACE := 4.1
const EYES := [Vector2(-76, -8), Vector2(74, -4)]

var active := false
var _t := 0.0
var _said := 0
var _spoke := false
var _notes: Array[Dictionary] = []
var _view := Control.new()


func _ready() -> void:
	layer = 90
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_STOP
	_view.draw.connect(_paint)
	add_child(_view)
	hide()


func play() -> void:
	active = true
	_t = 0.0
	_said = 0
	_notes.clear()
	_spoke = false
	show()


func _process(delta: float) -> void:
	if not active:
		return
	_t += delta
	# Özürler gitgide sıklaşır.
	var due := int(COUNT * pow(clampf(_t / 3.1, 0.0, 1.0), 1.9))
	while _said < due:
		_said += 1
		_notes.append({"at": Vector2(randf_range(50, 560), randf_range(20, 340)), "text": Talk.APOLOGIES.pick_random(), "born": _t, "tilt": randf_range(-0.16, 0.16), "size": randi_range(10, 12 + _said / 6)})
		AudioManager.play_halis("goof")
	if _t > HUSH and not _notes.is_empty():
		_notes.clear()
		AudioManager.play_halis("lock")
	if _t > FACE + 0.5 and not _spoke:
		_spoke = true
		AudioManager.play_halis("serious")
	if _t > LENGTH:
		active = false
		hide()
		finished.emit()
	_view.queue_redraw()


func _paint() -> void:
	var font := RetroUI.TITLE_FONT
	for note in _notes:
		var pop := 1.0 + 0.5 * maxf(0.0, 1.0 - (_t - note.born) * 7.0)
		var extent := font.get_string_size(note.text, HORIZONTAL_ALIGNMENT_LEFT, -1, note.size) + Vector2(16, 8)
		_view.draw_set_transform(note.at, note.tilt, Vector2.ONE * pop)
		_view.draw_rect(Rect2(-extent * 0.5 - Vector2(2, 2), extent + Vector2(4, 4)), RetroUI.INK_BLACK)
		_view.draw_rect(Rect2(-extent * 0.5, extent), Color("d8f7e4"))
		_view.draw_string(font, Vector2(-extent.x * 0.5 + 8, note.size * 0.35), note.text, HORIZONTAL_ALIGNMENT_LEFT, -1, note.size, RetroUI.PEN_TEAL)
	_view.draw_set_transform(Vector2.ZERO)
	if _t > HUSH:
		var out := clampf((LENGTH - _t) / 0.3, 0.0, 1.0)
		_view.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.BG_CRT, out))
		if _t > FACE:
			_paint_face(_t - FACE, out)


# Yüz yüze: gözleri imleci izler, tek bir şey sorar.
func _paint_face(since: float, out: float) -> void:
	var push := 2.0 * (1.0 + 0.05 * since + 0.1 * pow(maxf(0.0, 1.0 - since * 5.0), 2.0))
	var talking := since > 0.5 and since < 1.2
	_view.draw_set_transform(Vector2(320, 180), 0.012 * sin(since * 1.3), Vector2.ONE * push)
	HalisArt.stamp(_view, "halis_yakin", 1 if talking and fmod(since, 0.22) < 0.13 else 0, Vector2.ZERO, Color(0.8, 0.9, 1.0, out))
	var gaze := ((_view.get_local_mouse_position() - Vector2(320, 180)) / Vector2(320, 180)).limit_length(1.0)
	for eye: Vector2 in EYES:
		var at := eye + gaze * Vector2(13, 9)
		_view.draw_circle(at, 9.0, Color(0.05, 0.08, 0.16, out))
		_view.draw_rect(Rect2(at + Vector2(-5, -6), Vector2(3, 3)), Color(1, 1, 1, out))
	_view.draw_set_transform(Vector2.ZERO)
	if since > 0.5:
		_view.draw_string_outline(RetroUI.TITLE_FONT, Vector2(0, 66), "Yardımcı olabildim mi?", HORIZONTAL_ALIGNMENT_CENTER, 640, 28, 14, Color(0.02, 0.05, 0.1, out))
		_view.draw_string(RetroUI.TITLE_FONT, Vector2(0, 66), "Yardımcı olabildim mi?", HORIZONTAL_ALIGNMENT_CENTER, 640, 28, Color(0.55, 0.92, 1.0, out))
