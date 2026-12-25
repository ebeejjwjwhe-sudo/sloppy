extends "res://scripts/bittekin_talk.gd"
## Tanışma: ilk run başlar başlamaz Bittekin ekrana atlar, imleci yakalar, sorguya çeker, sonra kendini tanıtıp geri fırlatır.
## Kepenk açılırken run_transition_ui.gd başlatır. Oyun bit_show ile donar; oyuncu imlecini çekiştirebilir ama kurtaramaz.

const TOPIC := "tanis"
const LEAP := 0.4
const CATCH := 0.8
const CARRY := 1.3
const SEAT := 1.65
const FEET := Vector2(136, 376)
const SIZE := 1.35
## Sorgu ışığının altı, büyütülmüş imlecin yeri.
const DOCK := Vector2(466, 128)
const LEAVE := 0.9

var muted := false
## in: atlayış   talk: konuşma   out: imleci fırlatıp gider
var _phase := ""
var _since := 0.0
var _caught := Vector2.ZERO
var _tug := Vector2.ZERO
var _held := false


## Daha tanışılmadıysa run bununla başlar.
func due() -> bool:
	return not muted and not active and TOPIC not in GameManager.guide_seen


## watching: yeniden izleme; anlatılmış sayılmaz.
func play(watching := false) -> void:
	begin(Lines.TOPICS[TOPIC].lines)
	if not watching and TOPIC not in GameManager.guide_seen:
		GameManager.guide_seen.append(TOPIC)
		GameManager.save_game()
	GameManager.bit_show = true
	_phase = "in"
	_since = 0.0
	_tug = Vector2.ZERO


func _clean() -> void:
	GameManager.bit_show = false
	_hold(false)
	_phase = ""


func _hold(on: bool) -> void:
	if on != _held:
		_held = on
		GameManager.cursor_hijacked = on


func _may_advance() -> bool:
	return _phase == "talk"


func _finale() -> void:
	_phase = "out"
	_since = 0.0
	_panel.hide()
	_voice("slash")


func _fill(text: String) -> String:
	var skin := SkinCatalog.worn("cursor")
	if _act == "bald" and skin != null:
		return Lines.DRESSED.replace("{skin}", skin.display_name)
	return super(text)


func _layout() -> Vector2:
	return Vector2(292, 240)


func _tick(delta: float) -> void:
	var before := _since
	_since += delta
	var mouse := get_viewport().get_mouse_position()
	match _phase:
		"in":
			if before < CATCH and _since >= CATCH:
				_caught = mouse.clamp(Vector2(90, 120), Vector2(560, 300))
				_hold(true)
				_voice("splat")
				AudioManager.play_case_slam()
				_bump(8.0)
			elif before < LEAP and _since >= LEAP:
				_voice("near")
			if _since >= SEAT:
				_phase = "talk"
				_step()
		"talk":
			var at := DOCK if _on_dock() else BittekinArt.hand(FEET, SIZE)
			_tug = _tug.lerp((mouse - at).limit_length(15.0) + Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5)), 1.0 - exp(-14.0 * delta))
		"out":
			if before < 0.45 and _since >= 0.45:
				_hold(false)
				AudioManager.play_ui(&"sticker")
			if _since >= LEAVE:
				skip()


## İmleç elinde değil, ışığın altında ya da büyütülmüş halde sağdadır.
func _on_dock() -> bool:
	return _mood == "l" or _act in ["bald", "name"]


# ---------------------------------------------------------------- çizim

func _paint() -> void:
	match _phase:
		"in":
			_paint_leap()
		"talk":
			if _mood == "l":
				_paint_grill()
			else:
				_paint_chat()
		"out":
			_paint_exit()


func _shade(power: float, tint := RetroUI.BG_CRT) -> void:
	_view.draw_rect(SCREEN.grow(12), Color(tint, power))


func _words(line: String, at: Vector2, size: int, tint: Color, turn := 0.0, zoom := 1.0) -> void:
	_view.draw_set_transform(at, turn, Vector2.ONE * zoom)
	_view.draw_string_outline(RetroUI.TITLE_FONT, Vector2(-200, size * 0.35), line, HORIZONTAL_ALIGNMENT_CENTER, 400, size, maxi(4, size / 4), RetroUI.INK_BLACK)
	_view.draw_string(RetroUI.TITLE_FONT, Vector2(-200, size * 0.35), line, HORIZONTAL_ALIGNMENT_CENTER, 400, size, tint)
	_view.draw_set_transform(Vector2.ZERO)


func _stamp_cursor(at: Vector2, zoom: float, turn := 0.0, squash := Vector2.ONE) -> void:
	var icon := _cursor_texture()
	_view.draw_set_transform(at, turn, squash * zoom)
	_view.draw_texture(icon, -icon.get_size() * 0.5)
	_view.draw_set_transform(Vector2.ZERO)


# Aşağıdan fırlar, imlecin üstüne konar, sonra köşesine taşır.
func _paint_leap() -> void:
	if _since < LEAP:
		return
	var hand := BittekinArt.hand(Vector2.ZERO, SIZE)
	var mouse := get_viewport().get_mouse_position()
	if _since < CATCH:
		var fly := (_since - LEAP) / (CATCH - LEAP)
		var goal := mouse - hand
		var feet := Vector2(goal.x - 120.0 * (1.0 - fly), lerpf(560.0, goal.y, fly) - 130.0 * sin(PI * fly))
		_shade(0.25 * fly)
		BittekinArt.draw_holding(_view, Mug.SHOUT, feet, SIZE, null, 1.0, -1.2 + 1.2 * fly, 0.7 * (1.0 - fly), Vector2(0.9, 1.14))
		return
	var ago := _since - CATCH
	var carry := smoothstep(CARRY, SEAT, _since)
	var land := exp(-ago * 9.0) * cos(ago * 30.0)
	_shade(0.25 + 0.3 * carry)
	for i in 14:
		var way := Vector2.from_angle(i * TAU / 14.0)
		var burst := minf(1.0, ago / 0.25)
		if burst < 1.0:
			_view.draw_line(_caught + way * (20.0 + 70.0 * burst), _caught + way * (34.0 + 90.0 * burst), RetroUI.ACCENT_AMBER, 4.0 * (1.0 - burst) + 1.0)
	BittekinArt.draw_holding(_view, Mug.SHOUT, (_caught - hand).lerp(FEET, carry) + Vector2(0, -30.0 * sin(PI * carry)), SIZE, _cursor_texture(), 2.0, 0.0, 0.0,
		Vector2(1.0 + 0.2 * land, 1.0 - 0.2 * land), Vector2(randf_range(-3, 3), randf_range(-3, 3)))
	if ago < 0.5:
		_words("HOP!", _caught + Vector2(0, -74), 40, RetroUI.ACCENT_AMBER, -0.1, 1.0 + 1.4 * pow(maxf(0.0, 1.0 - ago * 7.0), 2.0))


func _paint_chat() -> void:
	_shade(0.55)
	var item := _cursor_texture()
	var squash := _breath()
	var tilt := 0.035 * sin(_clock * 1.9)
	var mug := _mug()
	if _relapse > 0.0:
		mug = Mug.SHOUT
		tilt = 0.18 * sin(_relapse * 30.0) * _relapse * 2.0
	match _act:
		"sniff":
			# Burnuna götürüp koklar.
			var sniff := absf(sin(_age * 3.2))
			if _age < 1.6 or _text.visible_characters < 0 and fmod(_age, 2.4) < 0.5:
				mug = Mug.SNORT
			BittekinArt.draw_holding(_view, mug as BittekinArt.Mug, FEET, SIZE, null, 1.0, -0.7, tilt, squash)
			_stamp_cursor(FEET + Vector2(34.0 - 16.0 * sniff, -128.0) + _tug * 0.5, 2.4, 0.5 * sin(_age * 3.2))
			for i in 3:
				var puff := fmod(_age * 1.4 + i * 0.33, 1.0)
				_view.draw_arc(FEET + Vector2(20, -124) + Vector2(10.0 + 30.0 * (1.0 - puff), -6.0 + 7.0 * i), 4.0, 0.0, 4.0, 8, Color(RetroUI.STICKER, 0.7 * puff), 1.5)
		"bald", "name":
			# Elindeki tarak büyütülmüş imleci gösterir.
			BittekinArt.draw(_view, mug as BittekinArt.Mug, FEET, SIZE, 0.75 + 0.12 * sin(_clock * 5.0), tilt, squash)
			_paint_autopsy()
		"boast":
			# İmleç tarağın ucuna takılmış.
			var swing := -0.25 + 0.3 * sin(_clock * 2.6)
			BittekinArt.draw(_view, mug as BittekinArt.Mug, FEET, SIZE, swing, tilt, squash)
			_stamp_cursor(BittekinArt.hand(FEET, SIZE, tilt, squash) + Vector2(0, -112).rotated(swing + BittekinArt.LEAN) + _tug * 0.4, 2.0, swing * 2.0)
		"throw":
			# Hız alır gibi başının üstünde çevirir.
			BittekinArt.draw_holding(_view, mug as BittekinArt.Mug, FEET, SIZE, item, 2.0, 0.9 * sin(_clock * 9.0), tilt, squash)
		_:
			BittekinArt.draw_holding(_view, mug as BittekinArt.Mug, FEET, SIZE, item, 2.0, 0.14 * sin(_clock * 3.0), tilt, squash, _tug)


# Büyütülmüş imleç ve kırmızı kalemle kusurları.
func _paint_autopsy() -> void:
	var page := Rect2(DOCK - Vector2(128, 104), Vector2(256, 196))
	_view.draw_rect(Rect2(page.position + Vector2(4, 5), page.size), Color(RetroUI.INK_BLACK, 0.5))
	_view.draw_rect(page.grow(1), RetroUI.INK_BLACK)
	_view.draw_rect(page, RetroUI.PANEL_BEIGE)
	for x in range(12, 256, 12):
		_view.draw_rect(Rect2(page.position + Vector2(x, 0), Vector2(1, page.size.y)), RetroUI.GRID_BLUE)
	for y in range(12, 196, 12):
		_view.draw_rect(Rect2(page.position + Vector2(0, y), Vector2(page.size.x, 1)), RetroUI.GRID_BLUE)
	var spot := DOCK + _tug * 0.6
	_stamp_cursor(spot, 4.0, 0.06 * sin(_clock * 2.0))
	if _act == "name":
		# Yaka kartı.
		var pop := minf(1.0, _age * 5.0)
		_view.draw_set_transform(spot + Vector2(6, 40), -0.08, Vector2.ONE * (2.2 - 1.2 * pop))
		_view.draw_rect(Rect2(-56, -17, 112, 36), RetroUI.INK_BLACK)
		_view.draw_rect(Rect2(-55, -16, 110, 34), RetroUI.PEN_BLUE)
		_view.draw_rect(Rect2(-52, -4, 104, 19), RetroUI.STICKER)
		_view.draw_string(RetroUI.TITLE_FONT, Vector2(-55, -6), "MERHABA, BENİM ADIM", HORIZONTAL_ALIGNMENT_CENTER, 110, 7, RetroUI.STICKER)
		_view.draw_string(RetroUI.TITLE_FONT, Vector2(-55, 12), "SÜMÜK", HORIZONTAL_ALIGNMENT_CENTER, 110, 17, RetroUI.INK_BLACK)
		_view.draw_set_transform(Vector2.ZERO)
		return
	var notes := [["SAÇ: 0 TEL", Vector2(-74, -82), Vector2(-14, -40)], ["KAFA: SİVRİ", Vector2(66, -66), Vector2(6, -44)], ["KAŞ: YOK", Vector2(76, 4), Vector2(26, -8)], ["ÇENE: O NE?", Vector2(-74, 62), Vector2(-10, 34)]]
	for i in notes.size():
		var born := 0.5 + i * 0.55
		if _age < born:
			continue
		var from: Vector2 = DOCK + notes[i][1]
		_view.draw_string(RetroUI.TITLE_FONT, from + Vector2(-60, 4), notes[i][0], HORIZONTAL_ALIGNMENT_CENTER, 120, 11, RetroUI.PEN_RED)
		var tip: Vector2 = from.lerp(spot + notes[i][2], minf(1.0, (_age - born) * 5.0))
		_view.draw_line(from + from.direction_to(tip) * 14.0, tip, RetroUI.PEN_RED, 1.6)
	if _age > 2.9:
		# Sümükle yan yana koyar.
		var drip := DOCK + Vector2(72, 62)
		_view.draw_string(RetroUI.TITLE_FONT, drip + Vector2(-46, 8), "=", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, RetroUI.PEN_RED)
		_view.draw_circle(drip + Vector2(0, 8), 13.0, RetroUI.INK_BLACK)
		_view.draw_colored_polygon(PackedVector2Array([drip + Vector2(-11, 2), drip + Vector2(0, -24), drip + Vector2(11, 2)]), RetroUI.INK_BLACK)
		_view.draw_circle(drip + Vector2(0, 8), 11.0, RetroUI.ACCENT_GREEN)
		_view.draw_colored_polygon(PackedVector2Array([drip + Vector2(-8, 1), drip + Vector2(0, -19), drip + Vector2(8, 1)]), RetroUI.ACCENT_GREEN)
		_view.draw_circle(drip + Vector2(-4, 5), 3.0, RetroUI.STICKER)


# Lock in: mürekkep portre, karşısında lambanın altında terleyen imleç.
func _paint_grill() -> void:
	_shade(0.9, Color("050a18"))
	_paint_medal(Vector2(140, 178), 126.0)
	var sway := 10.0 * sin(_clock * 1.3)
	var top := Vector2(DOCK.x + sway, -14)
	_view.draw_colored_polygon(PackedVector2Array([top + Vector2(-12, 0), top + Vector2(12, 0), DOCK + Vector2(94, 84), DOCK + Vector2(-94, 84)]), Color(RetroUI.ACCENT_AMBER, 0.2))
	_view.draw_set_transform(DOCK + Vector2(0, 84), 0.0, Vector2(1, 0.2))
	_view.draw_circle(Vector2.ZERO, 94.0, Color(RetroUI.ACCENT_AMBER, 0.32))
	_view.draw_set_transform(Vector2.ZERO)
	_view.draw_colored_polygon(PackedVector2Array([top + Vector2(-26, 24), top + Vector2(-9, 4), top + Vector2(9, 4), top + Vector2(26, 24)]), Color("8d93a1"))
	var fear := Vector2(sin(_clock * 47.0), cos(_clock * 39.0)) * 1.6
	_stamp_cursor(DOCK + Vector2(0, 8) + fear + _tug * 0.5, 3.6)
	for i in 5:
		var drop := fmod(_clock * 0.9 + i * 0.21, 1.0)
		var side := -1.0 if i % 2 == 0 else 1.0
		_view.draw_circle(DOCK + Vector2(side * (34.0 + 22.0 * drop), -30.0 - 26.0 * sin(PI * drop) + 60.0 * drop), 2.6, Color(RetroUI.SHIELD_BLUE, 1.0 - drop))
	if _act == "wait":
		var left := 3 - int(_age / 0.6)
		if left > 0:
			_words(str(left), Vector2(320, 90), 64, RetroUI.ACCENT_RED, 0.0, 1.0 + 0.6 * pow(1.0 - fmod(_age, 0.6) / 0.6, 3.0))
		else:
			RetroUI.draw_bubble(_view, DOCK + Vector2(26, -40), "...")


# İmleç dönerek sahibine uçar, o da geldiği gibi gider.
func _paint_exit() -> void:
	var fly := clampf(_since / 0.45, 0.0, 1.0)
	_shade(0.55 * (1.0 - fly))
	var sink := pow(clampf((_since - 0.3) / 0.55, 0.0, 1.0), 2.0)
	BittekinArt.draw_holding(_view, Mug.SHOUT, FEET + Vector2(0, 280.0 * sink - 34.0 * sin(PI * clampf((_since - 0.15) / 0.3, 0.0, 1.0))), SIZE, null, 1.0, 0.6 + 0.8 * fly, 0.12 * fly)
	if fly < 1.0:
		var goal := get_viewport().get_mouse_position() + Vector2(11, 11)
		var at := BittekinArt.hand(FEET, SIZE).lerp(goal, fly * fly) + Vector2(0, -90.0 * sin(PI * fly))
		_stamp_cursor(at, lerpf(2.6, 1.0, fly), TAU * 2.0 * fly)
