extends Control

signal start(mode: String)

const Art = preload("res://actors.gd")
const P = preload("res://palette.gd")
const MODES := ["story", "daily", "puzzle"]
const NAMES := ["MACERA", "GÜNLÜK", "DESEN"]
const DETAIL := [
	["5 odanın anahtarlarını topla,", "Sökücü’yü yen."],
	["Aynı tarih, aynı dağılım.", "Kendi rekorunu geç."],
	["10 bulmaca, her birinde", "1–5 hamlen var."]
]
# Her sayı, beş ilmek genişliğindeki bir sıranın bitleri.
const LETTERS := {
	"Z": [31, 1, 2, 4, 8, 16, 31],
	"E": [31, 16, 16, 30, 16, 16, 31],
	"M": [17, 27, 21, 21, 17, 17, 17],
	"İ": [4, 0, 31, 4, 4, 4, 31],
	"N": [17, 25, 25, 21, 19, 19, 17],
	"K": [17, 18, 20, 24, 20, 18, 17],
	"A": [14, 17, 17, 31, 17, 17, 17],
	"T": [31, 4, 4, 4, 4, 4, 4]
}
var completed := 0
var best := 0
var wins := 0
var _choice := 0
var _time := 0.0
var _dark := P.BG.darkened(0.52)
var _font := FontVariation.new()

func _ready() -> void:
	size = Vector2(1280, 720)
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_NEAREST
	_font.base_font = ThemeDB.fallback_font
	_font.variation_embolden = 0.7

func _process(delta: float) -> void:
	if is_visible_in_tree():
		_time += delta
		queue_redraw()

func offer(i: int) -> Rect2:
	return Rect2(130 + 350 * i, 410, 320, 216)

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		var point: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		for i in 3:
			if not offer(i).has_point(point):
				continue
			_choice = i
			get_viewport().set_input_as_handled()
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				start.emit(MODES[i])
			return
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		_choice = (_choice + (1 if event.is_action_pressed("ui_right") else 2)) % 3
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		start.emit(MODES[_choice])

func _title() -> void:
	var cells: Array[Rect2] = []
	var x := 240
	for ch in "ZEMİN KAT":
		if ch == " ":
			x += 48
			continue
		var y := 86 + roundi(4 * sin(_time * 2.2 + x * 0.009))
		for row in 7:
			for col in 5:
				if int(LETTERS[ch][row]) & (16 >> col):
					cells.append(Rect2(x + col * 16, y + row * 16, 16, 16))
		x += 96
	for r in cells:
		draw_rect(r.grow(6).expand(r.end + Vector2(6, 14)), _dark)
	for r in cells:
		var c := P.INK if r.position.x < 720 else P.GOLD
		draw_rect(r, c)
		draw_rect(Rect2(r.position + Vector2(0, 13), Vector2(16, 3)), c.darkened(0.23))
		for i in 3:
			draw_rect(Rect2(r.position + Vector2(3 + 4 * i, 3 + 3 * i), Vector2(3, 3)), c.darkened(0.13))

func _cloth() -> void:
	for i in 13:
		var x := 224 + i * 64
		var col := P.BLUE.lerp(P.MINT if i % 2 else P.RED, 0.46)
		draw_rect(Rect2(x, 324, 64, 35), _dark)
		draw_rect(Rect2(x + 2, 326, 60, 23), col.darkened(0.37))
		draw_rect(Rect2(x + 2, 326, 60, 6), col.lightened(0.28))
		for j in 4:
			draw_rect(Rect2(x + j * 15 + 5, 337, 10, 3), P.MUTED)
			draw_rect(Rect2(x + j * 15 + 5, 349, 5, 9 + 4 * ((i+j)%3)), col.darkened(0.43))
	Art.paint(self, "hero", Vector2(361 + 22 * sin(_time), 277), 110, _time)
	Art.paint(self, "key", Vector2(513, 280), 60, _time)
	Art.paint(self, "bug", Vector2(664 + 33 * cos(_time), 265 + 15 * sin(_time * 3)), 72, _time)
	Art.paint(self, "heavy", Vector2(788, 289), 82, _time)
	Art.paint(self, "boss", Vector2(933, 276), 116, _time)

func _label(center: Vector2, words: String, px: int, col: Color) -> void:
	draw_string(_font if px > 20 else ThemeDB.fallback_font, center - Vector2(150, 0),
		words, HORIZONTAL_ALIGNMENT_CENTER, 300, px, col)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(_dark, 0.29))
	_title()
	_cloth()
	var stats := ["Zafer  %d" % wins, "Rekor  %d" % best, "Çözülen  %d" % completed]
	for i in 3:
		var accent: Color = [P.GOLD, P.BLUE.lightened(0.34), P.MINT][i]
		var sel := i == _choice
		var box := offer(i)
		draw_rect(box.grow(5), _dark)
		draw_rect(box, P.PANEL)
		draw_rect(box, accent if sel else accent.darkened(0.47), false, 4)
		var strip := Rect2(box.position + Vector2(6,6), Vector2(308,62))
		draw_rect(strip, accent if sel else accent.darkened(0.70))
		var top := Vector2(box.get_center().x, box.position.y)
		var ink := _dark if sel else accent
		_label(top + Vector2(0, 48), NAMES[i], 30, ink)
		if sel:
			for side in [-1, 1]:
				for k in 5:
					draw_rect(Rect2(top + Vector2(side * (106 + absi(k-2)*5 + roundi(3*sin(_time*5))) - 3, 24+k*5), Vector2(6,6)), ink)
		for j in 2:
			_label(top + Vector2(0, 104 + j * 26), DETAIL[i][j], 19, P.INK)
		for k in 20:
			draw_rect(Rect2(box.position + Vector2(24 + k * 14, 155), Vector2(8, 3)), accent.darkened(0.41))
		_label(top + Vector2(0, 193), stats[i], 19, accent)
	_label(Vector2(640, 683), "←  →   Seç      Enter   Başla", 17, P.INK)
