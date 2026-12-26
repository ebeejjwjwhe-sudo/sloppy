extends "res://scripts/menu_ui.gd"
## Tur sonu: kaybedince mavi ekran, diyar temizlenince zafer penceresi. İkisi de deftere döner.

const Lines := preload("res://scripts/td/td_lines.gd")
## Yanlışlıkla geçilmesin diye tıklama bu kadar bekler.
const GUARD := 0.5
## Ana Model silinince önce çöp kutusunun kapağı açılır, pencere sonra iner.
const LID_TIME := 3.4
const LID: Texture2D = preload("res://assets/sprites/td/ev_kapak.png")

var game: TdGame
var _summary := {}
var _age := 0.0
## Kapağın açılışında geçen süre; başka diyarlarda LID_TIME'dan başlar.
var _lid := LID_TIME
var _screen := Control.new()
var _go: Button
var _crash := ""
var _tip := ""


func _ready() -> void:
	hide()
	_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	_screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_screen.draw.connect(_paint)
	_place(_screen, Rect2(0, 0, 640, 360))
	_go = _button("", Rect2(230, 306, 180, 32), _leave, GREEN, 13)
	game.finished.connect(_open)


func _open(summary: Dictionary) -> void:
	_summary = summary
	_age = 0.0
	_lid = 0.0 if summary.won and summary.board == 4 else LID_TIME
	_crash = Lines.CRASH.pick_random()
	_tip = Lines.CRASH_TIPS.pick_random()
	_go.text = "DEFTERE DÖN [%s]" % SettingsManager.key_name(&"start")
	_go.position.y = 312 if not summary.won else 300
	show()


func _leave() -> void:
	if not visible or _age < GUARD:
		return
	hide()
	game.return_to_hub()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"start"):
		get_viewport().set_input_as_handled()
		_leave()
	elif visible and event is InputEventMouseButton and event.pressed and _lid > 0.6:
		_lid = maxf(_lid, LID_TIME)


func _process(delta: float) -> void:
	if not visible:
		return
	if _lid >= LID_TIME:
		_age += delta
	_lid += delta
	_go.visible = _age > GUARD
	_screen.queue_redraw()


func _paint() -> void:
	if _summary.is_empty():
		return
	if _summary.won:
		if _summary.board == 4:
			_paint_lid()
		if _lid >= LID_TIME:
			_paint_win()
	else:
		_paint_crash()


func _write(at: Vector2, text: String, size: int, tint := Color.WHITE, align := HORIZONTAL_ALIGNMENT_LEFT, width := 560.0) -> void:
	_screen.draw_string(ThemeDB.fallback_font, at, text, align, width, size, tint)


func _numbers() -> Array:
	var kept := TdProgress.short(_summary.scrap * minf(1.0, _age / 0.9))
	var chain := "  /  İADE x%d" % _summary.streak if _summary.streak > 1 else ""
	return [["DALGA", "%d" % _summary.wave if _summary.overtime else "%d / %d" % [_summary.wave, TdGame.WAVES]], ["SİLİNEN SLOP", str(_summary.kills) + chain],
		["EN YÜKSEK KULE", "%d kat" % _summary.height], ["EN BÜYÜK CEVAP", TdProgress.short(_summary.peak)],
		["SÜRE", "%d:%02d" % [int(_summary.time) / 60, int(_summary.time) % 60]], ["TOPLANAN HURDA", "+" + kept]]


func _paint_crash() -> void:
	# Ekran önce titrer, sonra mavi iner.
	var fall := ease(clampf(_age / 0.22, 0.0, 1.0), 0.4)
	_screen.draw_rect(Rect2(0, 0, 640, 360 * fall), Color("1f4fbf"))
	if fall < 1.0:
		return
	_write(Vector2(40, 84), ":(", 58)
	_write(Vector2(120, 58), "MAVİ EKRAN", 22)
	_write(Vector2(120, 78), "Disket'in bir slopla karşılaştı ve kapanması gerekti." if not _summary.overtime else "Mesai bitti. Kimse ödeme yapmadı.", 11, Color("cfe0ff"))
	var rows := _numbers()
	for i in rows.size():
		var y := 106.0 + i * 19.0
		if _age < 0.25 + i * 0.12:
			break
		_write(Vector2(120, y), rows[i][0], 12, Color("cfe0ff"))
		_write(Vector2(300, y), rows[i][1], 14, Color.WHITE if i < rows.size() - 1 else Color("bdf58a"))
	if _summary.chips > 0:
		_write(Vector2(420, 201), "+%d ÇİP" % _summary.chips, 14, Color("6ff0e8"))
	var done := minf(1.0, _age / 1.6)
	_write(Vector2(120, 232), "%%%d tamamlandı" % roundi(done * 100), 11, Color("cfe0ff"))
	_write(Vector2(120, 252), _crash, 10, Color("9fc0ff"))
	# QR kod yerine terlik izi.
	_screen.draw_rect(Rect2(40, 216, 60, 60), Color.WHITE)
	for i in 100:
		if hash(_crash + str(i)) % 5 < 2:
			_screen.draw_rect(Rect2(43 + (i % 10) * 5.4, 219 + (i / 10) * 5.4, 5.4, 5.4), Color("1f4fbf"))
	_write(Vector2(120, 278), "İPUCU: " + _tip, 10)
	_write(Vector2(40, 300), "Hurda sende kalır.", 9, Color("9fc0ff"))


# Kapak solundan kalkar; aralıktan masaüstü görünür, ışığı kutunun dibine vurur.
func _paint_lid() -> void:
	_screen.draw_rect(Rect2(0, 0, 640, 360), Color("0c0a1a", 0.62 * minf(1.0, _lid * 3.0)))
	var open := ease(clampf((_lid - 0.7) / 1.5, 0.0, 1.0), -2.2)
	var rattle := Vector2(randf_range(-2, 2), randf_range(-1.5, 1.5)) * float(_lid > 0.25 and _lid < 0.75)
	if open > 0.0:
		var sill := 62.0 * open
		# Masaüstü: gök, tepe, simgeler.
		_screen.draw_rect(Rect2(0, 0, 640, sill), Color("8fd6ff"))
		_screen.draw_rect(Rect2(0, sill * 0.62, 640, sill * 0.38), Color("8ed46a"))
		for i in 7:
			var spot := Vector2(214.0 + i * 58.0, sill - 40.0)
			_screen.draw_rect(Rect2(spot, Vector2(22, 16)), RetroUI.INK_BLACK)
			_screen.draw_rect(Rect2(spot + Vector2(1.5, 1.5), Vector2(19, 13)), Color("ffd45a") if i % 3 != 1 else Color("f4f4fa"))
			_screen.draw_rect(Rect2(spot + Vector2(1.5, -2), Vector2(9, 4)), Color("e8b030") if i % 3 != 1 else Color("5a8ae0"))
		_screen.draw_rect(Rect2(0, sill - 3.0, 640, 3), Color("fffbe0"))
		# Işık demetleri ve içinde uçuşan toz.
		for i in 5:
			var from := 90.0 + i * 125.0
			var sway := 14.0 * sin(_lid * 0.7 + i * 1.9)
			_screen.draw_colored_polygon(PackedVector2Array([Vector2(from - 26, sill), Vector2(from + 40, sill), Vector2(from + 130 * open + sway, 360), Vector2(from - 90 * open + sway, 360)]), Color("fff0b8", 0.15 * open))
		_screen.draw_rect(Rect2(0, sill, 640, 360 - sill), Color("fff0b8", 0.12 * open))
		for i in 44:
			var mote := Vector2(fposmod(i * 97.0 + 10.0 * sin(_lid + i), 640.0), fposmod(i * 53.0 - _lid * (9.0 + i % 5 * 4.0), 300.0) + 60.0)
			_screen.draw_rect(Rect2(mote.round(), Vector2.ONE * (1 + i % 3)), Color("fffbe0", 0.7 * open))
	var size := LID.get_size() * CastArt.PX * Vector2(3.05, 1.7)
	_screen.draw_set_transform(Vector2(-16, 26) + rattle, -1.15 * open)
	_screen.draw_texture_rect(LID, Rect2(Vector2(0, -size.y * 0.5), size), false)
	_screen.draw_set_transform(Vector2.ZERO)
	if _lid > 1.5 and _lid < LID_TIME:
		var show_ := minf(1.0, (_lid - 1.5) * 4.0)
		for part: Array in [["KAPAK AÇILDI", 30, 176.0, Color("fff3b0")], ["İçeri masaüstünün ışığı girdi.", 13, 202.0, Color.WHITE]]:
			_screen.draw_string_outline(RetroUI.TITLE_FONT, Vector2(0, part[2]), part[0], HORIZONTAL_ALIGNMENT_CENTER, 640, part[1], 7, Color(RetroUI.INK_BLACK, show_))
			_screen.draw_string(RetroUI.TITLE_FONT, Vector2(0, part[2]), part[0], HORIZONTAL_ALIGNMENT_CENTER, 640, part[1], Color(part[3], show_))


func _paint_win() -> void:
	# Kapak açıldıysa ışığı pencerenin arkasında kalır.
	_screen.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.BG_CRT, (0.78 if _summary.board != 4 else 0.25) * minf(1.0, _age * 4.0)))
	var drop := (1.0 - ease(clampf(_age / 0.3, 0.0, 1.0), 0.25)) * -320.0
	var window := Rect2(90, 34 + drop, 460, 304)
	_screen.draw_style_box(RetroUI.make_window_style(), window)
	var board := TdProgress.board_data(_summary.board)
	var talk: Dictionary = Lines.BOSSES[board.boss]
	_screen.draw_style_box(RetroUI.make_band_style(RetroUI.ACCENT_AMBER), Rect2(110, 46 + drop, 420, 32))
	_screen.draw_string(RetroUI.TITLE_FONT, Vector2(110, 69 + drop), "DİYAR TEMİZLENDİ!" if not (_summary.first and _summary.board == 4) else "WORLD 2 TEMİZLENDİ!", HORIZONTAL_ALIGNMENT_CENTER, 420, 19, RetroUI.TEXT_DARK)
	_write(Vector2(110, 94 + drop), board.title, 11, RetroUI.PEN_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 420)
	# Silinen Boss sersem halde ve son sözü.
	_screen.draw_style_box(RetroUI.make_inset_style(), Rect2(108, 104 + drop, 132, 118))
	_screen.draw_set_transform(Vector2(174, 166 + drop + 3.0 * sin(_age * 4.0)), 0.12 * sin(_age * 3.0))
	CastArt.stamp(_screen, "w2_" + board.boss, 3, 0, 0.82)
	_screen.draw_set_transform(Vector2.ZERO)
	RetroUI.draw_bubble(_screen, Vector2(172, 116 + drop), talk.bye)
	var rows := _numbers()
	for i in rows.size():
		var y := 116.0 + i * 20.0 + drop
		_write(Vector2(256, y), rows[i][0], 11, RetroUI.TEXT_DARK)
		_write(Vector2(256, y), rows[i][1], 13, RetroUI.PEN_GREEN if i == rows.size() - 1 else RetroUI.PEN_BLUE, HORIZONTAL_ALIGNMENT_RIGHT, 270)
	if _age > 0.7:
		var pop := 1.0 + maxf(0.0, 1.1 - _age) * 1.2
		_screen.draw_set_transform(Vector2(320, 246), -0.03, Vector2.ONE * pop)
		_screen.draw_style_box(RetroUI.make_note_style(), Rect2(-196, -15, 392, 30))
		_screen.draw_string(RetroUI.TITLE_FONT, Vector2(-196, 6), "+%d ÇİP%s" % [_summary.chips, "   (yeni kartlar açıldı)" if _summary.first else ""], HORIZONTAL_ALIGNMENT_CENTER, 392, 13, RetroUI.PEN_TEAL)
		_screen.draw_set_transform(Vector2.ZERO)
	if _summary.first and _age > 1.0:
		var next := "FAZLA MESAİ açıldı: sonsuz dalga." if _summary.board == 4 else "Sıradaki diyar: %s" % TdProgress.board_data(_summary.board + 1).title
		_write(Vector2(110, 284), next, 11, RetroUI.PEN_RED, HORIZONTAL_ALIGNMENT_CENTER, 420)
