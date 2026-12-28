class_name W3Weather
extends Node2D
## Odanın havası: otlakta polen, bahçede kırıntı, şelalede akan baytlar, ağızda tükürük, arenada kıvılcım. Yalnız görüntü.

const KINDS: Dictionary[String, Dictionary] = {
	"otlak": {"count": 26, "tint": Color("fff2b0"), "vel": Vector2(9, -4), "size": 1.2},
	"bahce": {"count": 22, "tint": Color("ffc0dc"), "vel": Vector2(-7, 12), "size": 1.6},
	"selale": {"count": 90, "tint": Color("bfe8ff"), "vel": Vector2(0, 150), "size": 1.4},
	"agiz": {"count": 24, "tint": Color("ffc4d0"), "vel": Vector2(3, 5), "size": 1.1},
	"galeri": {"count": 24, "tint": Color("ffd890"), "vel": Vector2(4, 7), "size": 1.3},
	"tuval": {"count": 30, "tint": Color("ffd0e4"), "vel": Vector2(-5, -9), "size": 1.8},
	"bant": {"count": 26, "tint": Color("ffcf8a"), "vel": Vector2(14, -10), "size": 1.4},
	"gumruk": {"count": 26, "tint": Color("fff0c8"), "vel": Vector2(-10, 5), "size": 1.3},
	"garaj": {"count": 26, "tint": Color("ffb8a0"), "vel": Vector2(16, -4), "size": 1.4},
	"sergi": {"count": 22, "tint": Color("ffe8b0"), "vel": Vector2(3, 5), "size": 1.4},
	"ring": {"count": 18, "tint": Color("ffd8e8"), "vel": Vector2(4, -5), "size": 1.8},
	"stad": {"count": 16, "tint": Color("e8ffd8"), "vel": Vector2(-5, 6), "size": 1.8},
	"depo": {"count": 18, "tint": Color("ffd8a0"), "vel": Vector2(6, 7), "size": 1.8},
	"nobet": {"count": 16, "tint": Color("c8b0ff"), "vel": Vector2(-4, 5), "size": 1.6},
	"klinik": {"count": 18, "tint": Color("e8fff8"), "vel": Vector2(3, -7), "size": 1.6},
	"ekranlar": {"count": 26, "tint": Color("a8e0ff"), "vel": Vector2(-5, -8), "size": 1.8},
	"ornek": {"count": 28, "tint": Color("ffd8b8"), "vel": Vector2(4, 9), "size": 1.6},
	"reji": {"count": 24, "tint": Color("ffb0c8"), "vel": Vector2(-7, -8), "size": 1.4},
	"cakisma": {"count": 30, "tint": Color("ff9a8a"), "vel": Vector2(-6, -14), "size": 1.4},
	"kurulum": {"count": 34, "tint": Color("a9b4ff"), "vel": Vector2(0, -22), "size": 1.4},
}

var _spots: Array[Vector2] = []
var _look: Dictionary
var _area := Vector2.ZERO
var _tone := Color.TRANSPARENT
var _clock := 0.0
var _fall := false


func setup(room: W3Room) -> void:
	material = W3Art.bright()
	_look = KINDS.get(room.data.art(), KINDS["agiz"])
	_area = room.data.area.size
	_fall = room.data.art() == "selale"
	for i in _look.count:
		_spots.append(Vector2(randf(), randf()) * _area)


func tick(delta: float, tone: Color) -> void:
	_clock += delta
	_tone = tone
	for i in _spots.size():
		var speed := 0.5 + 0.5 * fmod(i * 0.377, 1.0)
		_spots[i] += (_look.vel as Vector2) * speed * delta + (Vector2.ZERO if _fall else Vector2(sin(_clock + i), cos(_clock * 0.8 + i * 1.7)) * 4.0 * delta)
		_spots[i] = _spots[i].posmodv(_area)
	queue_redraw()


func _draw() -> void:
	var tint: Color = (_look.tint as Color).lerp(Color(_tone, 1.0), _tone.a * 0.7)
	for i in _spots.size():
		var size: float = _look.size * (0.6 + 0.8 * fmod(i * 0.61, 1.0))
		if _fall:
			draw_rect(Rect2(_spots[i], Vector2(1, 5.0 + 9.0 * fmod(i * 0.37, 1.0))), Color(tint, 0.28))
		else:
			draw_rect(Rect2(_spots[i], Vector2.ONE * size), Color(tint, 0.35 + 0.3 * sin(_clock * 2.0 + i)))