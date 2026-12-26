extends "res://scripts/menu_ui.gd"
## BAKİ.BAK penceresi [R]: form kartları. Açılmış formlar ve yalnız sıradaki kapalı dal görünür.
## Bir form ilk giyilişte kısa bir tanıtım kesmesi oynar (_cut); tık ya da tuş geçer.

const CARD := Vector2(94, 172)
const TOP := 58.0
const CUT_TIME := 2.3
const THIN := preload("res://assets/fonts/sloppy.ttf")

var game: W3Game
var _window: Panel
var _shade := ColorRect.new()
var _sheet := Control.new()
var _stage := Control.new()
var _hover := -1
var _clock := 0.0
var _cut := ""
var _cut_age := 0.0
var _news := ""
var _news_left := 0.0
var _shut_at := -1000


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_shade.color = Color(RetroUI.BG_CRT, 0.86)
	_place(_shade, Rect2(0, 0, 640, 360))
	_window = _panel(Rect2(14, 22, 612, 316), RetroUI.make_window_style())
	RetroUI.close_button(RetroUI.dress_window(_window, "BAKİ.BAK  /  BAŞKA BİR SEN SEÇ", true)).pressed.connect(toggle)
	_place(_sheet, Rect2(14, 42, 612, 296))
	_sheet.draw.connect(_draw_sheet)
	_sheet.gui_input.connect(_on_input)
	_sheet.mouse_exited.connect(func() -> void: _hover = -1)
	_place(_stage, Rect2(0, 0, 640, 360))
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.draw.connect(_draw_stage)
	_open(false)
	game.happened.connect(_on_event)


func is_open() -> bool:
	return _window.visible


func _open(on: bool) -> void:
	for part: Control in [_shade, _window, _sheet]:
		part.visible = on


func toggle() -> void:
	if not is_open() and game.held:
		return
	_open(not is_open())
	game.held = is_open()
	_shut_at = Time.get_ticks_msec()
	AudioManager.play_ui(&"page" if is_open() else &"close")
	var lesson := W3DersUI.due(game.progress)
	if is_open() and not lesson.is_empty():
		(game.get_node("Ders") as W3DersUI).play.call_deferred(lesson)


func _on_event(event: StringName, detail: Dictionary) -> void:
	match event:
		&"baki_open":
			# Pencereyi kapatan [R] basışı aynı anda oyuna da ulaşır: o basış yeniden açmasın.
			if Time.get_ticks_msec() - _shut_at > 100:
				toggle.call_deferred()
		&"form_ready":
			_news = "YENİ FORM HAZIR: %s   /   Baki'ye uğra" % W3Forms.LIST[detail.id].name
			_news_left = 4.0
			game.audio.play("karisim", 1.2)


func _input(event: InputEvent) -> void:
	if not _cut.is_empty():
		if _cut_age > 0.35 and (event is InputEventMouseButton and event.pressed or event is InputEventKey and event.pressed and not event.echo):
			get_viewport().set_input_as_handled()
			_end_cut()
		return
	if not is_open() or GameManager.is_admin_open or GameManager.guide_open:
		return
	if event.is_action_pressed(&"w3_form") or event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		toggle()


func _process(delta: float) -> void:
	_clock += delta
	if get_tree().paused:
		return
	_news_left -= delta
	if not _cut.is_empty():
		_cut_age += delta
		if _cut_age >= CUT_TIME:
			_end_cut()
	if is_open():
		_sheet.queue_redraw()
	_stage.queue_redraw()


# ---------------------------------------------------------------- seçim

## Görünen kartlar: açılmışlar ve sıradaki kapalı dal.
func shown() -> Array[String]:
	var result: Array[String] = []
	for id: String in W3Forms.LIST:
		result.append(id)
		if not game.progress.form_open(id):
			break
	return result


func _card(at: int) -> Rect2:
	var count := shown().size()
	var gap := 5.0
	var wide := count * CARD.x + (count - 1) * gap
	return Rect2(Vector2(roundf((612.0 - wide) * 0.5) + at * (CARD.x + gap), TOP), CARD)


## Buldok'un dersinde gösterilen yerler (ekran konumu): all, bar, rule, closed, card:<form>, plus:<form>, minus:<form>.
func target(what: String) -> Rect2:
	if not is_open() or what.is_empty():
		return Rect2()
	var ids := shown()
	var spot := Rect2()
	var id := what.get_slice(":", 1) if ":" in what else ""
	var card := _card(maxi(0, ids.find(id)))
	match what.get_slice(":", 0):
		"all":
			spot = _card(0).merge(_card(ids.size() - 1))
		"bar":
			spot = Rect2(12, 5, 420, 20)
		"rule":
			spot = Rect2(12, 29, 480, 15)
		"closed":
			if not game.progress.form_open(ids[-1]):
				spot = _card(ids.size() - 1)
		"card":
			spot = card
		"plus":
			spot = Rect2(card.position + Vector2(2, 102), Vector2(card.size.x - 4, 24))
		"minus":
			spot = Rect2(card.position + Vector2(2, 127), Vector2(card.size.x - 4, 24))
	return Rect2(_sheet.position + spot.position, spot.size) if spot.has_area() else Rect2()


func _on_input(event: InputEvent) -> void:
	if not event is InputEventMouse:
		return
	var over := -1
	for i in shown().size():
		if _card(i).has_point(event.position):
			over = i
	if over != _hover and over >= 0:
		AudioManager.play_ui(&"slide")
	_hover = over
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and over >= 0:
		pick(shown()[over])


func pick(id: String) -> void:
	if not game.progress.form_open(id):
		AudioManager.play_ui(&"locked")
		return
	if not game.baki.wear(id):
		return
	var mark := "dal_" + id
	_open(false)
	if id.is_empty() or mark in game.progress.seen:
		game.held = false
		return
	game.progress.seen.append(mark)
	_cut = id
	_cut_age = 0.0
	game.held = true
	game.audio.play("kilit")


func _end_cut() -> void:
	_shut_at = Time.get_ticks_msec()
	_cut = ""
	game.held = false


# ---------------------------------------------------------------- çizim

static func percent(value: float) -> String:
	return "%%%d" % roundi(absf(value) * 100.0)


func _plus(id: String) -> String:
	var data: Dictionary = W3Forms.LIST[id]
	return data.plus.replace("%d", percent(game.progress.power_of(id, data.good.keys()[0]))) if not data.good.is_empty() else data.plus


func _minus(id: String) -> String:
	var data: Dictionary = W3Forms.LIST[id]
	return data.minus.replace("%d", percent(game.progress.power_of(id, data.bad.keys()[0]))) if not data.bad.is_empty() else data.minus


func _draw_sheet() -> void:
	var p := game.progress
	var ids := shown()
	var bold := RetroUI.TITLE_FONT
	# Hatıra ölçeri
	var last := ids[-1]
	var locked := not p.form_open(last)
	_sheet.draw_string(bold, Vector2(16, 20), "HATIRA  %d" % int(p.memories), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, RetroUI.TEXT_DARK)
	var bar := Rect2(118, 9, 210, 13)
	_sheet.draw_rect(bar.grow(1), RetroUI.INK_BLACK)
	_sheet.draw_rect(bar, RetroUI.HEADER_DARK)
	var from: float = W3Forms.LIST[ids[-2]].need if locked else 0.0
	var share := clampf((p.memories - from) / (W3Forms.LIST[last].need - from), 0.0, 1.0) if locked else 1.0
	_sheet.draw_rect(Rect2(bar.position, Vector2(bar.size.x * share, bar.size.y)), W3Forms.tint(last).darkened(0.1))
	_sheet.draw_string(bold, Vector2(338, 20), "sıradaki dal: %d" % int(W3Forms.LIST[last].need) if locked else "bütün dallar açık", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, RetroUI.PENCIL)
	_sheet.draw_string(THIN, Vector2(16, 40), "Parkurda düşmek +1, tur bitirmek +2, Boss'a yenilmek +3. Baki hepsini hatırlıyor.", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, RetroUI.TEXT_DARK)
	for i in ids.size():
		_draw_card(ids[i], _card(i), i == _hover)
	var talk: String = W3Forms.LIST[p.form].line
	if _hover >= 0 and _hover < ids.size():
		talk = W3Forms.LIST[ids[_hover]].line if p.form_open(ids[_hover]) else "O dalı daha yaşamadın. Biraz daha düş."
	var box := Rect2(16, 242, 580, 40)
	_sheet.draw_rect(box, RetroUI.STICKER)
	_sheet.draw_rect(box, RetroUI.INK_BLACK, false, 1.5)
	_sheet.draw_string(bold, box.position + Vector2(10, 16), "BAKİ:", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, RetroUI.PEN_TEAL)
	_sheet.draw_string(bold, box.position + Vector2(10, 31), talk, HORIZONTAL_ALIGNMENT_LEFT, 562, 11, RetroUI.TEXT_DARK)


func _draw_card(id: String, area: Rect2, lit: bool) -> void:
	var p := game.progress
	var open := p.form_open(id)
	var worn := p.form == id
	var tint := W3Forms.tint(id) if open else RetroUI.CHIP
	var bold := RetroUI.TITLE_FONT
	if lit and open:
		area.position.y -= 4.0
	_sheet.draw_rect(Rect2(area.position + Vector2(3, 3), area.size), Color(0, 0, 0, 0.3))
	_sheet.draw_rect(area.grow(2.0 if worn or lit else 1.0), RetroUI.ACCENT_GREEN if worn else RetroUI.INK_BLACK)
	_sheet.draw_rect(area, RetroUI.STICKER)
	var frame := Rect2(area.position + Vector2(4, 18), Vector2(area.size.x - 8, 82))
	_sheet.draw_rect(Rect2(area.position, Vector2(area.size.x, 15)), tint.darkened(0.35))
	_sheet.draw_string(bold, area.position + Vector2(0, 12), W3Forms.LIST[id].name if open else "???", HORIZONTAL_ALIGNMENT_CENTER, area.size.x, 11, Color.WHITE)
	_sheet.draw_rect(frame, tint.darkened(0.72))
	if open:
		for i in 9:
			var way := Vector2.from_angle(i * TAU / 9.0 + _clock * (0.5 if lit else 0.12))
			_sheet.draw_line(frame.get_center() + way * 12.0, frame.get_center() + way * 40.0, Color(tint, 0.35), 3.0)
	# Portre çerçeveyle aynı boydadır; kapalı dalın yalnız karaltısı görünür.
	if open and p.skin in ["saatci", "subaru"]:
		var look := W3Skins.resolve(p.skin, id)
		_sheet.draw_set_transform(frame.get_center() - Vector2(0, 12), 0.0, Vector2.ONE * 0.84)
		W3Skins.draw_part(_sheet, look, "disket", 4 + int(_clock * 10) % 8 if lit else int(_clock * 4) % 4, _clock)
		_sheet.draw_set_transform(Vector2.ZERO)
		_sheet.draw_string(bold, frame.position + Vector2(0, 77), look.title, HORIZONTAL_ALIGNMENT_CENTER, frame.size.x, 9, RetroUI.TEXT_LIGHT)
	else:
		W3Art.stamp(_sheet, "baki_kart", W3Forms.index(id), frame.get_center() + Vector2(0, 1.5 * sin(_clock * 4.0) if lit else 0.0), W3Art.PX * 0.86, Color.WHITE if open else Color(0.02, 0.01, 0.04))
	_sheet.draw_rect(frame, RetroUI.INK_BLACK, false, 1.5)
	if not open:
		_sheet.draw_multiline_string(bold, area.position + Vector2(5, 118), "KAPALI DAL\n%d hatıra ister" % int(W3Forms.LIST[id].need), HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 10, 9, -1, RetroUI.PENCIL)
		return
	_sheet.draw_multiline_string(bold, area.position + Vector2(4, 112), _plus(id), HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 8, 9, 2, RetroUI.PEN_GREEN)
	_sheet.draw_multiline_string(bold, area.position + Vector2(4, 137), _minus(id), HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 8, 9, 2, RetroUI.PEN_RED)
	_sheet.draw_string(bold, area.position + Vector2(0, 167), "GİYİLDİ" if worn else ("GİY" if lit else ""), HORIZONTAL_ALIGNMENT_CENTER, area.size.x, 10, RetroUI.PEN_TEAL)


func _draw_stage() -> void:
	if not _cut.is_empty():
		_draw_cut()
	elif _news_left > 0.0 and not game.held:
		var alpha := minf(1.0, _news_left * 2.0)
		_stage.draw_string_outline(RetroUI.TITLE_FONT, Vector2(0, 292), _news, HORIZONTAL_ALIGNMENT_CENTER, 640, 11, 5, Color(RetroUI.INK_BLACK, alpha))
		_stage.draw_string(RetroUI.TITLE_FONT, Vector2(0, 292), _news, HORIZONTAL_ALIGNMENT_CENTER, 640, 11, Color(W3Forms.tint(""), alpha))


# İlk giyiliş: çapraz renk bandı, dev portre, dosya adı ve huyu.
func _draw_cut() -> void:
	var data: Dictionary = W3Forms.LIST[_cut]
	var tint: Color = data.tint
	var enter := 1.0 - pow(1.0 - clampf(_cut_age / 0.28, 0.0, 1.0), 3.0)
	var leave := clampf((CUT_TIME - _cut_age) / 0.2, 0.0, 1.0)
	var on := minf(enter, leave)
	_stage.draw_rect(Rect2(0, 0, 640, 360), Color(0.03, 0.02, 0.06, 0.88 * on))
	var tall := 118.0 * on
	if tall > 1.0:
		_stage.draw_colored_polygon(PackedVector2Array([Vector2(0, 200 - tall), Vector2(640, 160 - tall), Vector2(640, 160 + tall), Vector2(0, 200 + tall)]), tint.darkened(0.62))
		for i in 26:
			var x := fposmod(i * 97.0 - _cut_age * (900.0 + i % 5 * 160.0), 760.0) - 60.0
			var y := 180.0 + ((i * 53) % 200 - 100) * on
			_stage.draw_line(Vector2(x, y), Vector2(x + 60.0 + i % 4 * 26, y - 5.0), Color(tint, 0.28), 1.0 + i % 3)
		_stage.draw_line(Vector2(0, 200 - tall), Vector2(640, 160 - tall), tint, 3.0)
		_stage.draw_line(Vector2(0, 200 + tall), Vector2(640, 160 + tall), tint, 3.0)
	var at := Vector2(lerpf(-180.0, 172.0 + _cut_age * 7.0, enter), 180)
	if game.progress.skin in ["saatci", "subaru"]:
		_stage.draw_set_transform(at - Vector2(0, 22), 0.0, Vector2.ONE * 3.0)
		W3Skins.draw_part(_stage, W3Skins.resolve(game.progress.skin, _cut), "disket", 12 if _cut_age < 0.38 else int(_clock * 4) % 4, _clock, Color(1, 1, 1, on))
		_stage.draw_set_transform(Vector2.ZERO)
	else:
		W3Art.stamp(_stage, "baki_buyuk", W3Forms.index(_cut), at + Vector2(7, 7), W3Art.PX, Color(0, 0, 0, 0.45 * on))
		W3Art.stamp(_stage, "baki_buyuk", W3Forms.index(_cut), at, W3Art.PX, Color(1, 1, 1, on))
	var bold := RetroUI.TITLE_FONT
	var slam := clampf((_cut_age - 0.25) / 0.16, 0.0, 1.0)
	if slam <= 0.0 or leave < 1.0:
		return
	var size := int(44.0 + 40.0 * pow(1.0 - slam, 2.0))
	var title: String = W3Skins.resolve(game.progress.skin, _cut).title if game.progress.skin in ["saatci", "subaru"] else data.file
	_stage.draw_string(bold, Vector2(306, 122), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(tint, slam))
	_stage.draw_string_outline(bold, Vector2(302, 168), data.name, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 12, RetroUI.INK_BLACK)
	_stage.draw_string(bold, Vector2(302, 168), data.name, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color.WHITE.lerp(tint, 0.25))
	if _cut_age > 0.6:
		_stage.draw_multiline_string(bold, Vector2(306, 192), data.line, HORIZONTAL_ALIGNMENT_LEFT, 310, 11, -1, RetroUI.TEXT_LIGHT)
