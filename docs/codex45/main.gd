extends Control

const P = preload("res://palette.gd")
const GAMES := [preload("res://w4/game.gd"), preload("res://w5/game.gd")]
const NAMES := ["04    YÜRÜ BAKALIM", "05    ZEMİN KAT"]
var games: Array[Control] = []
var active := -1
var bar: Control
var hover := -1

func _ready() -> void:
	for script in GAMES:
		var game: Control = script.new()
		games.append(game)
		add_child(game)
		game.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bar = Control.new()
	add_child(bar)
	bar.size = Vector2(1280, 60)
	bar.draw.connect(_draw_bar)
	bar.gui_input.connect(_bar_input)
	bar.mouse_exited.connect(_highlight.bind(-1))
	select(0)

func select(index: int) -> void:
	active = index
	for i in games.size():
		games[i].visible = i == active
		games[i].process_mode = Node.PROCESS_MODE_INHERIT if i == active else Node.PROCESS_MODE_DISABLED
	bar.queue_redraw()

func _highlight(i: int) -> void:
	hover = i
	bar.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if hover >= 0 else Control.CURSOR_ARROW
	bar.queue_redraw()

func _bar_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		var x: float = event.position.x
		var i := floori((x - 400) / 240)
		_highlight(i if i in [0, 1] else -1)
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and hover >= 0:
			select(hover)
			bar.accept_event()

func _draw_bar() -> void:
	var font := ThemeDB.fallback_font
	bar.draw_rect(Rect2(0, 0, 1280, 60), P.BG)
	bar.draw_rect(Rect2(0, 58, 1280, 2), P.PANEL.lightened(0.12))
	for j in 3:
		bar.draw_rect(Rect2(26 + j * 8, 31 - j * 6, 6, 10 + j * 6), P.GOLD)
	bar.draw_string(font, Vector2(64, 38), "SLOPPY", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, P.INK)
	bar.draw_string(font, Vector2(166, 37), "/   DENEME MASASI", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, P.MUTED)
	for i in 2:
		var x := 400 + i * 240
		var col: Color = [P.GOLD, P.MINT][i]
		if active == i or hover == i:
			bar.draw_rect(Rect2(x, 0, 240, 58), P.BG.lerp(col, 0.1 if active == i else 0.05))
		if active == i:
			bar.draw_rect(Rect2(x, 56, 240, 4), col)
		bar.draw_string(font, Vector2(x, 37), NAMES[i], HORIZONTAL_ALIGNMENT_CENTER, 240, 18, col if active == i else P.INK)
	bar.draw_string(font, Vector2(900, 36), "Sekme değişince oyun durur", HORIZONTAL_ALIGNMENT_RIGHT, 352, 15, P.MUTED)
