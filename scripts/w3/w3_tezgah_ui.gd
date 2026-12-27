class_name W3TezgahUI
extends CanvasLayer
## TEZGÂH: bir katın bütün geliştirmeleri. Hiçbir şey kendiliğinden alınmaz: gez, oku, [E] ya da tıkla.
## Solda kartlar, sağda seçilenin düz sözü, "şimdi > sonra" sayısı, bedeli ve bilinen komboları.

const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const THIN := preload("res://assets/fonts/sloppy.ttf")
const GRID := Vector2(14, 42)
const CELL := Vector2(132, 50)
const COLUMNS := 3

var game: W3Game
var kat := ""
var _view := Control.new()
var _rows: Array = []
var _at := 0
var _age := 0.0
var _clock := 0.0
var _punch := 0.0
var _no := 0.0
var _opened_at := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	add_child(_view)
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_STOP
	_view.draw.connect(_draw_view)
	_view.gui_input.connect(_on_input)
	game.happened.connect(func(event: StringName, detail: Dictionary) -> void:
		if event == &"shop":
			open(detail.id))


func open(id: String) -> void:
	if visible or game.held:
		return
	kat = id
	_refresh()
	_at = clampi(_best(), 0, _rows.size() - 1)
	_age = 0.0
	_opened_at = Time.get_ticks_msec()
	game.held = true
	show()
	AudioManager.play_ui(&"open")


func close() -> void:
	if not visible:
		return
	hide()
	game.held = false
	AudioManager.play_ui(&"close")
	game.progress.save()


func _refresh() -> void:
	_rows = W3Kats.board(kat).filter(func(item: Dictionary) -> bool: return game.progress.row_shown(kat, item))


# Parası yeten ucube varsa o, yoksa alınabilenlerin en ucuzu; Buldok'un patisi onu gösterir.
func _best() -> int:
	var pick := -1
	var low := INF
	for i in _rows.size():
		var price := game.progress.row_cost(kat, _rows[i])
		var rank := price - (1e9 if _rows[i].get("kind", "") == "u" else 0.0)
		if price <= _purse() and rank < low:
			low = rank
			pick = i
	return pick


func _purse() -> float:
	return game.progress.wallet[W3Progress.room_index(kat)]


func buy() -> void:
	var item: Dictionary = _rows[_at]
	if game.progress.buy_row(kat, item):
		_punch = 1.0
		game.bought(kat, item)
		var id: String = item.id
		_refresh()
		for i in _rows.size():
			if _rows[i].id == id:
				_at = i
	else:
		_no = 1.0
		game.audio.play("ret", 1.0, 200)


func _input(event: InputEvent) -> void:
	if not visible or GameManager.is_admin_open or GameManager.guide_open:
		return
	if not event is InputEventKey:
		return
	get_viewport().set_input_as_handled()
	if not event.pressed:
		return
	var way := Vector2i.ZERO
	if event.is_action(&"w3_left"):
		way.x = -1
	elif event.is_action(&"w3_right"):
		way.x = 1
	elif event.is_action(&"w3_up"):
		way.y = -1
	elif event.is_action(&"w3_down"):
		way.y = 1
	elif event.is_action(&"w3_act") or event.is_action(&"ui_accept"):
		if Time.get_ticks_msec() - _opened_at > 160:
			buy()
		return
	elif not event.echo and (event.is_action(&"w3_out") or event.is_action(&"pause") or event.is_action(&"ui_cancel")):
		close()
		return
	if way != Vector2i.ZERO:
		var to := clampi(_at + way.x + way.y * COLUMNS, 0, _rows.size() - 1)
		if to != _at:
			_at = to
			AudioManager.play_ui(&"slide")


func _cell(at: int) -> Rect2:
	# Beş sıradan çoksa hücreler kısalır.
	var one := Vector2(CELL.x, CELL.y if _rows.size() <= COLUMNS * 5 else 45.0)
	return Rect2(GRID + Vector2(at % COLUMNS, at / COLUMNS) * (one + Vector2(4, 4)), one)


func _on_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		for i in _rows.size():
			if _cell(i).has_point(event.position) and _at != i:
				_at = i
				AudioManager.play_ui(&"slide")
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Rect2(604, 10, 24, 20).has_point(event.position):
			close()
		elif _cell(_at).has_point(event.position) or Rect2(430, 306, 196, 34).has_point(event.position):
			buy()


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	_age += delta
	_punch = maxf(0.0, _punch - delta * 4.0)
	_no = maxf(0.0, _no - delta * 3.0)
	_view.queue_redraw()


func _write(at: Vector2, words: String, size: int, tint: Color, font: Font = BOLD) -> void:
	_view.draw_string(font, at.round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func _wide(words: String, size: int) -> float:
	return BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


func _draw_view() -> void:
	var data := W3Progress.rooms()[W3Progress.room_index(kat)]
	var drop := 1.0 - pow(1.0 - clampf(_age * 5.0, 0.0, 1.0), 3.0)
	_view.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.BG_CRT, 0.88 * drop))
	_view.draw_set_transform(Vector2(0, -24.0 * (1.0 - drop)))
	_view.draw_rect(Rect2(6, 6, 628, 348), RetroUI.INK_BLACK)
	_view.draw_rect(Rect2(8, 8, 624, 344), RetroUI.PANEL_BEIGE)
	_view.draw_rect(Rect2(8, 8, 624, 24), RetroUI.HEADER_DARK)
	_view.draw_rect(Rect2(8, 32, 624, 3), data.coin_tint)
	_write(Vector2(16, 25), "%s TEZGÂHI" % W3Kats.fact(kat, "NAME"), 14, RetroUI.TEXT_LIGHT)
	W3Art.stamp(_view, data.coin_sheet, int(_clock * 6.0) % 4, Vector2(424, 20), W3Art.PX)
	_write(Vector2(436, 25), "%s %s" % [W3Progress.short(floorf(_purse())), data.coin], 13, data.coin_tint)
	_view.draw_rect(Rect2(604, 11, 22, 18), RetroUI.ACCENT_RED)
	_write(Vector2(610, 25), "X", 12, Color.WHITE)
	var pick := _best()
	for i in _rows.size():
		_draw_card(i, data, i == pick)
	_draw_detail(data)
	_write(Vector2(16, 347), "[WASD] ya da fare ile gez      [E] / tık: al      [Q]: kapat", 9, RetroUI.TEXT_DARK, THIN)
	_view.draw_set_transform(Vector2.ZERO)


func _draw_card(at: int, data: W3RoomData, tip: bool) -> void:
	var item: Dictionary = _rows[at]
	var area := _cell(at)
	var level := game.progress.kat_level(kat, item.id)
	var price := game.progress.row_cost(kat, item)
	var full := price == INF
	var rich := price <= _purse()
	var weird: bool = item.get("kind", "") == "u"
	var on := at == _at
	if on:
		area = area.grow(1.5 + 2.0 * _punch)
	_view.draw_rect(area.grow(2.0), RetroUI.PEN_RED if on else RetroUI.INK_BLACK)
	var body := RetroUI.STICKER if rich or full else RetroUI.PANEL_BEIGE.darkened(0.18)
	if weird:
		body = Color("3a2050") if rich or full else Color("2c2338")
	_view.draw_rect(area, body)
	if weird:
		for i in 5:
			var y := fposmod(_clock * 9.0 + i * 11.0, area.size.y)
			_view.draw_rect(Rect2(area.position + Vector2(0, y), Vector2(area.size.x, 1)), Color(0.85, 0.5, 1.0, 0.16))
	var ink := RetroUI.TEXT_LIGHT if weird else RetroUI.TEXT_DARK
	W3Art.stamp(_view, item.sheet, item.get("frame", 0), area.position + Vector2(20, 24), _fit(item.sheet, 32.0), Color.WHITE if rich or full or level > 0 else Color(0.6, 0.58, 0.66))
	var size := 10
	while size > 7 and _wide(item.name, size) > area.size.x - 44.0:
		size -= 1
	_write(area.position + Vector2(39, 14), item.name, size, ink)
	if weird:
		_write(area.position + Vector2(39, 26), "UCUBE", 8, Color("d79bff"))
	else:
		var most := int(item.most)
		for i in mini(most, 10):
			var share := float(level) / most * minf(most, 10)
			_view.draw_rect(Rect2(area.position + Vector2(39 + i * 8.6, 19), Vector2(7, 5)), RetroUI.INK_BLACK)
			_view.draw_rect(Rect2(area.position + Vector2(40 + i * 8.6, 20), Vector2(5, 3)), data.coin_tint if i < share else RetroUI.CHIP)
	var tag := Rect2(area.position + Vector2(39, 32), Vector2(area.size.x - 44, 13))
	_view.draw_rect(tag, RetroUI.PENCIL if full else (RetroUI.ACCENT_GREEN if rich else RetroUI.CHIP))
	if full:
		_write(tag.position + Vector2(5, 10), "ALINDI" if weird or int(item.most) == 1 else "TAMAM", 9, RetroUI.INK_BLACK)
	else:
		W3Art.stamp(_view, data.coin_sheet, 0, tag.position + Vector2(8, 6.5), W3Art.PX * 0.7)
		_write(tag.position + Vector2(16, 10), W3Progress.short(price), 9, RetroUI.INK_BLACK if rich else RetroUI.TEXT_LIGHT)
	if tip:
		var spot := area.position + Vector2(area.size.x - 12, 6.0 + absf(sin(_clock * 4.0)) * 2.0)
		_view.draw_circle(spot + Vector2(0, 2), 4.0, RetroUI.ACCENT_AMBER)
		for i in 3:
			_view.draw_circle(spot + Vector2(-5 + i * 5, -4 + absf(i - 1.0) * 1.5), 1.9, RetroUI.ACCENT_AMBER)


static func _fit(sheet: String, most: float) -> float:
	var page := W3Art.texture(sheet)
	if page == null:
		return 1.0
	var from := W3Art.cell(sheet, 0).size
	return minf(W3Art.PX * 1.4, most / maxf(from.x, from.y))


func _draw_detail(data: W3RoomData) -> void:
	var item: Dictionary = _rows[_at]
	var area := Rect2(426, 42, 200, 298)
	var weird: bool = item.get("kind", "") == "u"
	_view.draw_rect(area.grow(2.0), RetroUI.INK_BLACK)
	_view.draw_rect(area, Color("22182e") if weird else RetroUI.HEADER_DARK)
	_view.draw_rect(Rect2(area.position, Vector2(200, 62)), data.ambient.darkened(0.35))
	W3Art.stamp(_view, item.sheet, item.get("frame", 0), area.position + Vector2(100, 32 + 2.0 * sin(_clock * 2.5)), _fit(item.sheet, 54.0) * (1.0 + 0.25 * _punch))
	var x := area.position.x + 9.0
	var y := area.position.y + 78.0
	_write(Vector2(x, y), item.name, 13 if _wide(item.name, 13) < 184.0 else 10, Color("d79bff") if weird else data.coin_tint)
	y += 14.0
	y = _para(x, y, item.text, RetroUI.TEXT_LIGHT)
	if item.has("bad"):
		y = _para(x, y + 3.0, "BEDELİ: " + str(item.bad), RetroUI.ACCENT_RED.lightened(0.25))
	var p := game.progress
	var level := p.kat_level(kat, item.id)
	var price := p.row_cost(kat, item)
	if int(item.most) > 1:
		y += 6.0
		var now := W3Kats.show(item, level)
		_write(Vector2(x, y), now, 12, RetroUI.TEXT_DIM)
		if price < INF:
			_write(Vector2(x + _wide(now, 12) + 8, y), "> " + W3Kats.show(item, level + 1), 14, RetroUI.ACCENT_GREEN)
		_write(Vector2(area.end.x - 9 - _wide("%d/%d" % [level, item.most], 10), y), "%d/%d" % [level, item.most], 10, RetroUI.TEXT_DIM)
		y += 14.0
	for hint in _hints(item.id):
		if y > 286.0:
			break
		y = _para(x, y + 2.0, hint[0], hint[1])
	var bar := Rect2(430, 306, 192, 30)
	var rich := price <= _purse()
	bar.position.x += sin(_clock * 60.0) * 3.0 * _no
	_view.draw_rect(bar.grow(1.5), RetroUI.INK_BLACK)
	_view.draw_rect(bar, RetroUI.PENCIL if price == INF else (RetroUI.ACCENT_GREEN if rich else RetroUI.PEN_RED.darkened(0.2)))
	if price == INF:
		_write(bar.position + Vector2(10, 20), "TAMAM. Daha fazlası ayıp.", 11, RetroUI.INK_BLACK)
		return
	var ink := RetroUI.INK_BLACK if rich else Color.WHITE
	_write(bar.position + Vector2(8, 20), "[%s] AL" % W3Lines.key_name("w3_act") if rich else "%s EKSİK" % W3Progress.short(ceilf(price - _purse())), 13, ink)
	var words := W3Progress.short(price)
	W3Art.stamp(_view, data.coin_sheet, 0, bar.position + Vector2(178 - _wide(words, 13), 15), W3Art.PX)
	_write(bar.position + Vector2(186 - _wide(words, 13), 20), words, 13, ink)


func _para(x: float, y: float, words: String, tint: Color) -> float:
	_view.draw_multiline_string(THIN, Vector2(x, y), words, HORIZONTAL_ALIGNMENT_LEFT, 184, 9, -1, tint)
	return y + THIN.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, 184, 9).y + 2.0


# Açılmış kombolar açıkça, yarısı elde olanlar "şununla birleşir" diye yazar.
func _hints(id: String) -> Array:
	var p := game.progress
	var result := []
	for data in W3Progress.rooms().slice(0, p.opened):
		for item: Dictionary in W3Kats.fact(data.id, "COMBOS"):
			var a: String = item.a if ":" in item.a else data.id + ":" + item.a
			var b: String = item.b if ":" in item.b else data.id + ":" + item.b
			var mine := kat + ":" + id
			if mine != a and mine != b:
				continue
			if p.has_combo(data.id, item.id):
				result.append(["KOMBO %s: %s" % [item.name, item.text], RetroUI.ACCENT_AMBER])
			else:
				var other := b if mine == a else a
				var place := other.get_slice(":", 0)
				if W3Progress.room_index(place) < p.opened and p.row_shown(place, W3Kats.row(place, other.get_slice(":", 1))):
					result.append(["KOMBO: %s ile birleşir. Sonucu al da gör." % W3Kats.name_of(other), RetroUI.TEXT_DIM])
	if p.met_baki:
		var mates: Dictionary = W3Kats.fact(kat, "BAKI")
		for form: String in mates:
			if mates[form].need == id and p.form_open(form):
				result.append(["BAKİ, %s formunda: %s" % [W3Forms.LIST[form].name, mates[form].text], W3Forms.tint(form)])
	return result
