class_name TdBoard
extends Node2D
## Diyarın haritası. Resmi tools/build_maps2.py çizer; yol geometrisi de buradadır.
## Resim yalnızca diyar değişince yenilenir; havadaki toz, kabarcık ve yol ışıkları _air katmanındadır.

## Yol köşeleri bu kadar geriden, bu kadar parçayla yuvarlanır. tools/world2_boards.py smooth() ile AYNI olmalı.
const CORNER := 18.0
const ARC := 5
## Sarsıntıda kenar görünmesin diye resim ekrandan bu kadar taşar.
const BLEED := 10.0
const KIND_TEXTS := ["", "ALTIN PİN: hasar", "SOĞUK: hız", "YÜKSEK: menzil"]

var data: TdBoardData
var _lines: Array[PackedVector2Array] = []
var _marks: Array[PackedFloat32Array] = []
## Dokuyu elde tutar: çizim komutu tutmaz, bırakılırsa harita bembeyaz kalır.
var _map: Texture2D
var _air := Node2D.new()
var _clock := 0.0


func _ready() -> void:
	_air.draw.connect(_draw_air)
	add_child(_air)


func setup(from: TdBoardData) -> void:
	data = from
	_map = load("res://assets/sprites/maps/%s.png" % data.id)
	_lines.clear()
	_marks.clear()
	for path in data.paths:
		var line := PackedVector2Array([path[0]])
		for i in range(1, path.size() - 1):
			var reach := minf(CORNER, minf(path[i].distance_to(path[i - 1]), path[i].distance_to(path[i + 1])) * 0.5)
			var enter := path[i].move_toward(path[i - 1], reach)
			var leave := path[i].move_toward(path[i + 1], reach)
			for step in ARC + 1:
				var t := float(step) / ARC
				line.append(enter.lerp(path[i], t).lerp(path[i].lerp(leave, t), t))
		line.append(path[-1])
		var marks := PackedFloat32Array([0.0])
		for i in range(1, line.size()):
			marks.append(marks[-1] + line[i].distance_to(line[i - 1]))
		_lines.append(line)
		_marks.append(marks)
	queue_redraw()


func path_count() -> int:
	return _lines.size()


func length(path: int) -> float:
	return _marks[path][-1]


## Yolun başından `gone` piksel sonrası.
func spot(path: int, gone: float) -> Vector2:
	var i := _leg(path, gone)
	return _lines[path][i].move_toward(_lines[path][i + 1], gone - _marks[path][i])


func heading(path: int, gone: float) -> Vector2:
	var i := _leg(path, gone)
	return _lines[path][i].direction_to(_lines[path][i + 1])


func _leg(path: int, gone: float) -> int:
	var marks := _marks[path]
	for i in range(1, marks.size()):
		if gone < marks[i]:
			return i - 1
	return marks.size() - 2


# ---------------------------------------------------------------- çizim

func _process(delta: float) -> void:
	_clock += delta
	if is_visible_in_tree():
		_air.queue_redraw()


func _draw() -> void:
	if data != null:
		draw_texture_rect(_map, Rect2(-BLEED, -BLEED, 640 + BLEED * 2.0, 360 + BLEED * 2.0), false)


func _draw_air() -> void:
	if data == null:
		return
	# Yolda akan ışıklar yönü gösterir.
	for path in _lines.size():
		var gone := fposmod(_clock * 46.0, 92.0)
		while gone < length(path) - 24.0:
			_air.draw_circle(spot(path, gone), 2.4, Color(data.trace.lightened(0.5), 0.75))
			_air.draw_circle(spot(path, maxf(0.0, gone - 5.0)), 1.6, Color(data.trace.lightened(0.3), 0.45))
			gone += 92.0
	for i in 26:
		var seat := Vector2(fposmod(i * 173.7, 660.0) - 10.0, 26.0 + fposmod(i * 89.3, 290.0))
		var beat := fposmod(_clock * (0.22 + 0.05 * (i % 4)) + i * 0.37, 1.0)
		var fade := sin(beat * PI)
		match data.id:
			"hurdalik":
				_dot(seat + Vector2(60.0 * beat, 6.0 * sin(_clock + i)), 2.0, Color("ffd9a0", 0.5 * fade))
				if i % 9 == 0 and beat < 0.12:
					for j in 5:
						_dot(seat + Vector2.from_angle(j * 1.3 + i) * beat * 120.0, 1.4, Color("fff2a0"))
			"bataklik":
				if i % 2 == 0:
					_air.draw_arc(seat + Vector2(0, -10.0 * beat), 1.0 + 4.0 * beat, 0, TAU, 12, Color("d8ff9a", 0.8 * fade), 1.4)
				else:
					_dot(seat + Vector2(18.0 * sin(_clock * 0.7 + i), 10.0 * cos(_clock * 0.9 + i)), 2.0, Color("e8ff7a", 0.5 + 0.5 * sin(_clock * 4.0 + i)))
			"sehir":
				var way := Vector2.RIGHT if i % 2 == 0 else Vector2.DOWN
				_dot(seat + way * 90.0 * beat, 2.0, Color([Color("7af0ff"), Color("ff8ad0"), Color("ffe08a")][i % 3], fade))
				_dot(seat + way * (90.0 * beat - 5.0), 1.4, Color(1, 1, 1, 0.4 * fade))
			"col":
				var gust := Vector2(fposmod(seat.x - _clock * (70.0 + 12.0 * (i % 5)), 680.0) - 20.0, seat.y + 4.0 * sin(_clock * 2.0 + i))
				_air.draw_line(gust, gust + Vector2(14 + i % 3 * 8, 0), Color("ffe8b8", 0.34), 1.4)
			_:
				_air.draw_string(ThemeDB.fallback_font, seat + Vector2(0, -34.0 * beat), ["0", "1", "?", "%", "0", "#"][i % 6], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color([Color("5fe0f0"), Color("ff7ac0")][i % 2], 0.6 * fade))


func _dot(at: Vector2, size: float, tint: Color) -> void:
	_air.draw_rect(Rect2(at.snapped(Vector2.ONE * 0.667), Vector2.ONE * size), tint)
