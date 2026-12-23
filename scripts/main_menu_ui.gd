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
var _screen: Panel
var _splash: Label
var _elapsed := 0.0
var _was_paused := false


func _ready() -> void:
	_board.color = RetroUI.BG_CRT
	_place(_board, Rect2(0, 0, 640, 360))
	_board.draw.connect(_draw_board)
	var window := _panel(Rect2(140, 26, 360, 304), RetroUI.make_window_style())
	RetroUI.dress_window(window, "SLOPPY_OS_v0.27.EXE")
	_screen = _panel(Rect2(151, 50, 338, 114), RetroUI.make_inset_style())
	_screen.draw.connect(_draw_logo)
	_splash = _label("", Rect2(155, 131, 330, 26), 12, AMBER)
	_splash.pivot_offset = _splash.size / 2
	_button("OYNA / DEVAM ET", Rect2(200, 176, 240, 42), _play, GREEN, 16)
	_button("AYARLAR", Rect2(200, 227, 240, 32), settings_requested.emit, PLAIN, 13)
	_button("CIKIS", Rect2(200, 268, 240, 32), get_tree().quit, PLAIN, 13)
	_label("v0.27 - Bolum 1: Kacak Piksel Madenciligi", Rect2(151, 305, 338, 20), 9, INK)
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
			var trace := RetroUI.CHIP
			_board.draw_polyline(PackedVector2Array([start, turn, turn + Vector2(24,-24), end]), trace, 1)
			_board.draw_rect(Rect2(end - Vector2(3,3), Vector2(6,6)), trace, false)
			var pixel := Vector2(12 + i * 71 % 168, fposmod(370 + i * 79 - _elapsed * (7 + i), 370))
			_board.draw_rect(Rect2(pixel.floor(), Vector2(3,3)), Color(GREEN, 0.15 + i * 0.03))
	_board.draw_set_transform(Vector2.ZERO)


func _draw_logo() -> void:
	for letter in LOGO.size():
		for y in 7:
			for x in 5:
				if LOGO[letter][y] & (16 >> x):
					var pos := Vector2(29 + letter * 48 + x * 8, 14 + y * 8)
					_screen.draw_rect(Rect2(pos + Vector2(3,3), Vector2(8,8)), RetroUI.INK_BLACK)
	for letter in LOGO.size():
		for y in 7:
			for x in 5:
				if LOGO[letter][y] & (16 >> x):
					var pos := Vector2(29 + letter * 48 + x * 8, 14 + y * 8)
					_screen.draw_rect(Rect2(pos, Vector2(8,8)), GREEN)
					_screen.draw_rect(Rect2(pos + Vector2(0,7), Vector2(8,1)), GREEN.darkened(0.35))
