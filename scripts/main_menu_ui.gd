extends "res://scripts/menu_ui.gd"

signal settings_requested

const SPLASHES := [
	"Artik WinRAR degil, hamambocegi sikistiriyor!",
	"Please wait... sonsuza kadar.",
	"Bu build'te fazla parmak var."
]
# Her satır, beş piksel genişliğinde bir bit maskesi.
const LOGO := [
	[31,16,16,31,1,1,31], [16,16,16,16,16,16,31], [14,17,17,17,17,17,14],
	[30,17,17,30,16,16,16], [30,17,17,30,16,16,16], [17,17,10,4,4,4,4]
]
var _board := ColorRect.new()
var _splash: Label
var _elapsed := 0.0
var _was_paused := false


func _ready() -> void:
	_board.color = Color("080f1c")
	_place(_board, Rect2(0, 0, 640, 360))
	_board.draw.connect(_draw_board)
	_splash = _label("", Rect2(40, 121, 560, 26), 14, Color("ffda61"))
	_splash.pivot_offset = _splash.size / 2
	_button("OYNA / DEVAM ET", Rect2(210, 173, 220, 40), _play, MINT, 16)
	_button("AYARLAR", Rect2(210, 221, 220, 34), settings_requested.emit, BLUE, 14)
	_button("CIKIS", Rect2(210, 263, 220, 34), get_tree().quit, RED, 14)
	_label("v0.24 - Bolum 1: Kacak Piksel Madenciligi", Rect2(14, 329, 340, 22), 10, DIM, false)
	open()


func open() -> void:
	AudioManager.stop_game_sounds()
	_was_paused = get_tree().paused
	get_tree().paused = true
	_splash.text = SPLASHES.pick_random()
	show()


func _play() -> void:
	hide()
	get_tree().paused = _was_paused


func _process(delta: float) -> void:
	if visible:
		_elapsed += delta
		_splash.scale = Vector2.ONE * (1.0 + 0.024 * sin(_elapsed * 3.0))
		_board.queue_redraw()


func _draw_board() -> void:
	for side in [1, -1]:
		_board.draw_set_transform(Vector2(0 if side == 1 else 640, 0), 0, Vector2(side, 1))
		for i in 12:
			var start := Vector2(0, 18 + i * 27)
			var turn := start + Vector2(32 + i * 37 % 79, 0)
			var end := turn + Vector2(56 + i * 13 % 35, -24)
			var trace := Color("163348")
			_board.draw_polyline(PackedVector2Array([start, turn, turn + Vector2(24,-24), end]), trace, 1)
			_board.draw_rect(Rect2(end - Vector2(3,3), Vector2(6,6)), trace, false)
			var pixel := Vector2(12 + i * 71 % 168, fposmod(370 + i * 79 - _elapsed * (7 + i), 370))
			_board.draw_rect(Rect2(pixel.floor(), Vector2(3,3)), Color(MINT, 0.2 + i * 0.035))
	_board.draw_set_transform(Vector2.ZERO)
	for letter in LOGO.size():
		for y in 7:
			for x in 5:
				if LOGO[letter][y] & (16 >> x):
					var pos := Vector2(180 + letter * 48 + x * 8, 50 + y * 8)
					_board.draw_rect(Rect2(pos + Vector2(0,5), Vector2(8,8)), Color("17656b"))
					_board.draw_rect(Rect2(pos, Vector2(8,8)), Color("c9fff4").lerp(MINT, y / 6.0))
