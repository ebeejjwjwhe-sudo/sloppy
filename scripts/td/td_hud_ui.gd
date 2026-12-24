extends "res://scripts/menu_ui.gd"
## World 2 turunun arayüzü: üstte para, dalga ve ısı; altta kule kartları ve yetenekler; seçilen kulenin notu; Slopgram akışı.

const Lines := preload("res://scripts/td/td_lines.gd")
const SLOT := Vector2(54, 38)
const SHOP_Y := 320.0
const CHAT_TIME := 4.5

var game: TdGame

var _money: Label
var _scrap: Label
var _wave: Button
var _speed: Button
var _auto: Button
var _quit: Button
var _oc: Button
var _air: Button
var _slots: Array[Button] = []
var _paint := Control.new()
var _tip: Label
var _note: Panel
var _note_title: Label
var _note_text: Label
var _raise: Button
var _sell: Button
var _hover := -1
var _clock := 0.0
var _chat: Array[Dictionary] = []


func _ready() -> void:
	_paint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paint.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_paint.draw.connect(_draw_live)
	var top := _panel(Rect2(0, 0, 640, 21), RetroUI.make_inset_style())
	top.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel(Rect2(0, 316, 640, 44), RetroUI.make_inset_style()).mouse_filter = Control.MOUSE_FILTER_STOP
	_money = _label("", Rect2(8, 2, 84, 17), 10, AMBER, false)
	_scrap = _label("", Rect2(94, 2, 92, 17), 10, GREEN, false)
	_wave = _slim("", Rect2(188, 2, 194, 17), game.call_early, 9)
	_speed = _slim("", Rect2(524, 2, 32, 17), game.cycle_speed, 9)
	_auto = _slim("", Rect2(558, 2, 38, 17), game.toggle_auto, 8)
	_quit = _slim("", Rect2(598, 2, 38, 17), game.give_up, 8)
	for i in 9:
		var slot := _slim("", Rect2(Vector2(5 + i * (SLOT.x + 2), SHOP_Y), SLOT), game.hold.bind(i), 8)
		slot.draw.connect(_draw_slot.bind(slot, i))
		slot.mouse_entered.connect(func() -> void: _hover = i)
		slot.mouse_exited.connect(func() -> void: _hover = -1 if _hover == i else _hover)
		_slots.append(slot)
	_oc = _slim("", Rect2(512, SHOP_Y, 61, SLOT.y), game.overclock, 8)
	_air = _slim("", Rect2(575, SHOP_Y, 61, SLOT.y), game.blow_air, 8)
	_oc.draw.connect(_draw_power.bind(_oc, "w2_overclock", &"rage"))
	_air.draw.connect(_draw_power.bind(_air, "w2_hava", &"spray"))
	_place(_paint, Rect2(0, 0, 640, 360))
	_tip = _label("", Rect2(5, 298, 400, 17), 9, INK, false)
	RetroUI.apply_panel(_tip, RetroUI.make_note_style())
	_tip.hide()
	_build_note()
	game.changed.connect(_refresh)
	game.phase_changed.connect(_on_phase)
	game.said.connect(_on_said)
	_on_phase(game.phase)


# Dar düğme: kalın dudak yazıyı ezmesin.
func _slim(caption: String, bounds: Rect2, action: Callable, font: int) -> Button:
	var button := _button(caption, bounds, action, PLAIN, font)
	button.focus_mode = Control.FOCUS_NONE
	button.clip_text = true
	button.size = bounds.size
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return button


func _build_note() -> void:
	_note = _panel(Rect2(0, 0, 176, 116), RetroUI.make_window_style())
	_note.mouse_filter = Control.MOUSE_FILTER_STOP
	# Sağ tık notun üstünde de seçimi bırakır.
	_note.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			game.selected = -1
			game.changed.emit())
	_note_title = _label("", Rect2(0, 0, 10, 10), 10, INK, false)
	_note_text = _label("", Rect2(0, 0, 10, 10), 8, INK, false)
	_note_title.add_theme_font_override("font", RetroUI.TITLE_FONT)
	_note_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_raise = _slim("", Rect2(0, 0, 10, 10), func() -> void: game.upgrade(game.selected), 9)
	_sell = _slim("", Rect2(0, 0, 10, 10), func() -> void: game.sell(game.selected), 9)
	var spots := {_note_title: Rect2(8, 5, 152, 14), _note_text: Rect2(8, 21, 162, 66), _raise: Rect2(6, 89, 102, 21), _sell: Rect2(110, 89, 60, 21)}
	for item: Control in spots:
		remove_child(item)
		_note.add_child(item)
		item.position = spots[item].position
		item.size = spots[item].size
	_note.hide()


func _on_phase(phase: TdGame.Phase) -> void:
	visible = phase != TdGame.Phase.HUB
	_chat.clear()
	_hover = -1
	_refresh()


func _on_said(sender: String, text: String) -> void:
	# Tek mesaj görünür, ötekiler sıra bekler. İpucu öne geçer, geveze hesap beklemez.
	var line := {"sender": sender, "text": text, "age": 0.0}
	if sender == "":
		_chat.insert(mini(1, _chat.size()), line)
	elif _chat.size() < 3:
		_chat.append(line)
	else:
		return
	game.cue("message")


# ---------------------------------------------------------------- yazılar

func _refresh() -> void:
	if not visible or game.run.is_empty():
		return
	_money.text = "LEHİM %d" % game.money
	_scrap.text = "HURDA +%s" % TdProgress.short(game.run.scrap)
	_speed.text = "x%d" % game.speed
	RetroUI.apply_button(_speed, [PLAIN, AMBER, GREEN][game.speed - 1])
	_auto.visible = game.progress.has("tekrar")
	_auto.text = "OTO"
	RetroUI.apply_button(_auto, GREEN if game.auto_build else PLAIN)
	_quit.text = "ÇIK"
	var shop := game.shop()
	for i in _slots.size():
		_slots[i].visible = i < shop.size()
		if _slots[i].visible:
			var open: bool = game.money >= game.price(shop[i])
			RetroUI.apply_button(_slots[i], AMBER if game.holding == i else (RetroUI.PANEL_BEIGE if open else Color("8f8577")))
			_slots[i].queue_redraw()
	_oc.visible = game.progress.has("overclock")
	_air.visible = game.progress.has("hava")
	_refresh_note()


func _refresh_note() -> void:
	var at := game.selected
	_note.visible = game.phase == TdGame.Phase.PLAY and at >= 0
	if not _note.visible:
		return
	var tower := game.towers[at]
	var kind := game.board.data.socket_kinds[at]
	var kind_text: String = TdBoard.KIND_TEXTS[kind]
	_raise.visible = tower != null
	_sell.visible = tower != null
	if tower == null:
		_note.size.y = 60
		_note_title.text = "BOŞ SOKET"
		_note_text.text = (kind_text if kind > 0 else "Düz soket.") + "\nAşağıdan kule seç."
	else:
		_note.size.y = 116
		_note_title.text = "%s  %s" % [tower.data.title, "USTA" if tower.is_master() else "Sv.%d" % tower.level]
		var lines := PackedStringArray()
		if tower.data.attack == TdTowerData.Attack.TEA:
			lines.append("Hız +%%%d   Dalga başı +%d Lehim" % [roundi(100 * tower.data.power * TdTower.LEVEL_TEA[tower.level - 1] * game.progress.mult("cay")), 5 * tower.level])
		else:
			lines.append("Hasar %s   %.1f/sn%s" % [TdProgress.short(tower.damage), 1.0 / tower.interval * (1.0 + tower.tea), "   çaylı" if tower.tea > 0.0 else ""])
		if kind > 0:
			lines.append(kind_text)
		lines.append(_class_text(tower.data))
		lines.append(("Sv.3: " if not tower.is_master() else "") + tower.data.master_text)
		_note_text.text = "\n".join(lines)
		if tower.is_master():
			_raise.text = "TAMAM"
			_raise.disabled = true
		else:
			var cost := game.upgrade_price(tower)
			_raise.text = "YÜKSELT  %d" % cost
			_raise.disabled = game.money < cost
		RetroUI.apply_button(_raise, PLAIN if _raise.disabled else GREEN)
		_sell.text = "SAT  %d" % game.refund(tower)
	# Not kulenin yanında durur, ekrandan ve çubuklardan taşmaz.
	var spot := game.board.data.sockets[at]
	var side := 26.0 if spot.x < 440.0 else -26.0 - _note.size.x
	_note.position = Vector2(spot.x + side, clampf(spot.y - _note.size.y * 0.5, 24.0, 312.0 - _note.size.y)).round()


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	if not _chat.is_empty():
		_chat[0].age += delta
		if _chat[0].age >= CHAT_TIME:
			_chat.pop_front()
	_paint.queue_redraw()
	if game.phase != TdGame.Phase.PLAY:
		_tip.hide()
		return
	var total := "" if game.run.overtime else "/%d" % TdGame.WAVES
	if game.wait_left > 0.0:
		_wave.text = "DALGA %d%s  %d sn  [%s]%s" % [game.wave + 1, total, ceili(game.wait_left), SettingsManager.key_name(&"start"), " +%d" % game.early_bonus() if game.wave > 0 else ""]
		_wave.disabled = false
	else:
		_wave.text = "DALGA %d%s  /  %d SLOP" % [game.wave + 1, total, game.enemies.size() + game._queue.size()]
		_wave.disabled = true
	if _wave.get_meta(&"lit", -1) != int(not _wave.disabled):
		_wave.set_meta(&"lit", int(not _wave.disabled))
		RetroUI.apply_button(_wave, GREEN)
	_oc.queue_redraw()
	_air.queue_redraw()
	var shop := game.shop()
	_tip.visible = _hover >= 0 and _hover < shop.size()
	if _tip.visible:
		var data: TdTowerData = shop[_hover]
		_tip.text = " %s:  %s  (%s)" % [data.title, data.role, _class_text(data)]
		_tip.size.x = 0
		_tip.size = Vector2(_tip.get_minimum_size().x + 8, 17)
		_tip.position.x = clampf(_slots[_hover].position.x, 5, 632 - _tip.size.x)


# Kulenin sınıfı ve bu diyarın ona payı.
func _class_text(data: TdTowerData) -> String:
	var share := game.favor_share(data)
	return ["Hurda sınıfı", "Çip sınıfı"][data.kind] + (": burada +%%%d hasar" % roundi(share * 100) if share > 0.0 else "")


# ---------------------------------------------------------------- çizim

func _draw_slot(slot: Button, i: int) -> void:
	var shop := game.shop()
	if i >= shop.size():
		return
	var data: TdTowerData = shop[i]
	var face := CastArt.portrait(data.sheet)
	var extent := face.get_size()
	extent *= minf(30.0 / extent.y, 34.0 / extent.x)
	var open := game.money >= game.price(data)
	slot.draw_texture_rect(face, Rect2(Vector2(34, 16) - extent * 0.5, extent), false, Color.WHITE if open else Color(0.6, 0.56, 0.56, 0.8))
	# Diyarın sevdiği sınıf: yeşil ok.
	if game.favor_share(data) > 0.0:
		slot.draw_colored_polygon(PackedVector2Array([Vector2(3, 24), Vector2(15, 24), Vector2(9, 14)]), RetroUI.INK_BLACK)
		slot.draw_colored_polygon(PackedVector2Array([Vector2(5.5, 22.5), Vector2(12.5, 22.5), Vector2(9, 16.5)]), RetroUI.ACCENT_GREEN)
	slot.draw_string(RetroUI.TITLE_FONT, Vector2(4, 12), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.PENCIL)
	slot.draw_string_outline(RetroUI.TITLE_FONT, Vector2(0, 33), str(game.price(data)), HORIZONTAL_ALIGNMENT_CENTER, SLOT.x, 10, 4, RetroUI.STICKER)
	slot.draw_string(RetroUI.TITLE_FONT, Vector2(0, 33), str(game.price(data)), HORIZONTAL_ALIGNMENT_CENTER, SLOT.x, 10, RetroUI.PEN_GREEN if open else RetroUI.PEN_RED)


func _draw_power(button: Button, icon: String, action: StringName) -> void:
	var rest := game.oc_rest if button == _oc else game.air_rest
	var share := rest / (TdGame.OC_REST if button == _oc else TdGame.AIR_REST)
	var art := preload("res://scripts/upgrade_icons.gd").texture(icon)
	button.draw_texture_rect(art, Rect2(20, 2, 22, 22), false, Color.WHITE if rest <= 0.0 else Color(0.5, 0.5, 0.5, 0.8))
	if rest > 0.0:
		button.draw_rect(Rect2(3, 2, (button.size.x - 6) * share, SLOT.y - 6), Color(RetroUI.INK_BLACK, 0.45))
		button.draw_string(RetroUI.TITLE_FONT, Vector2(0, 19), str(ceili(rest)), HORIZONTAL_ALIGNMENT_CENTER, button.size.x, 13, Color.WHITE)
	button.draw_string(ThemeDB.fallback_font, Vector2(0, 33), "[%s]" % SettingsManager.key_name(action), HORIZONTAL_ALIGNMENT_CENTER, button.size.x, 7, RetroUI.TEXT_DARK)


func _draw_live() -> void:
	if game.phase == TdGame.Phase.HUB:
		return
	_draw_heat()
	if game.phase != TdGame.Phase.PLAY:
		return
	_draw_boss()
	if game.wait_left > 0.0:
		_draw_next_wave()
	_draw_chat()


# Disket'in ateşi.
func _draw_heat() -> void:
	var share := clampf(game.heat / game.heat_max, 0.0, 1.0)
	var bar := Rect2(400, 6, 84, 9)
	var tint := RetroUI.ACCENT_GREEN.lerp(RetroUI.ACCENT_AMBER, minf(1.0, share * 2.0)).lerp(RetroUI.ACCENT_RED, maxf(0.0, share * 2.0 - 1.0))
	_paint.draw_circle(Vector2(394, 11), 7, RetroUI.INK_BLACK)
	_paint.draw_rect(bar.grow(1), RetroUI.INK_BLACK)
	_paint.draw_rect(Rect2(bar.position, Vector2(bar.size.x * share, bar.size.y)), tint)
	_paint.draw_circle(Vector2(394, 11), 5.5, tint)
	var text := "%d°C" % game.degrees()
	_paint.draw_string(RetroUI.TITLE_FONT, Vector2(487, 15), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE if share < 0.6 or fmod(_clock, 0.4) < 0.2 else RetroUI.ACCENT_RED)


func _draw_boss() -> void:
	var boss := game.boss
	if boss == null:
		return
	var talk: Dictionary = Lines.BOSSES[boss.data.id]
	var bar := Rect2(190, 36, 260, 9)
	_paint.draw_rect(bar.grow(3), RetroUI.INK_BLACK)
	_paint.draw_rect(bar.grow(2), RetroUI.STICKER)
	_paint.draw_rect(bar, RetroUI.BG_CRT)
	_paint.draw_rect(Rect2(bar.position, Vector2(bar.size.x * boss.hp / boss.max_hp, bar.size.y)), talk.tint if not boss.rage else RetroUI.ACCENT_RED)
	_paint.draw_line(bar.position + Vector2(130, 0), bar.position + Vector2(130, 9), RetroUI.INK_BLACK, 1.0)
	var title: String = talk.name + ("  -  GÖNDERİLER KORUYOR" if not game.cards.is_empty() else "")
	_paint.draw_string_outline(RetroUI.TITLE_FONT, Vector2(160, 33), title, HORIZONTAL_ALIGNMENT_CENTER, 320, 10, 5, RetroUI.INK_BLACK)
	_paint.draw_string(RetroUI.TITLE_FONT, Vector2(160, 33), title, HORIZONTAL_ALIGNMENT_CENTER, 320, 10, Color.WHITE)


# Sıradaki dalgada kimler var ve nereden girecekler.
func _draw_next_wave() -> void:
	var parts := game.wave_parts(game.wave)
	var width := 12.0 + parts.size() * 46.0
	var x := 320.0 - width * 0.5
	_paint.draw_style_box(RetroUI.make_window_style(), Rect2(x, 23, width, 27))
	x += 8.0
	for part: Array in parts:
		var face := CastArt.portrait(part[0].sheet)
		var extent := face.get_size()
		extent *= minf(20.0 / extent.y, 24.0 / extent.x)
		_paint.draw_texture_rect(face, Rect2(Vector2(x + 11, 36) - extent * 0.5, extent), false)
		_paint.draw_string(RetroUI.TITLE_FONT, Vector2(x + 22, 40), "x%d" % part[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.PEN_RED if part[0].quirk == TdEnemyData.Trait.BOSS else INK)
		x += 46.0
	for path in game.board.path_count():
		var way := game.board.heading(path, 1.0)
		var at := game.board.spot(path, 0.0).clamp(Vector2(16, 34), Vector2(624, 306)) + way * (10.0 + 4.0 * sin(_clock * 6.0))
		var side := way.orthogonal() * 9.0
		var shape := PackedVector2Array([at + way * 13.0, at + side - way * 5.0, at - side - way * 5.0])
		_paint.draw_colored_polygon(shape, RetroUI.ACCENT_RED)
		shape.append(shape[0])
		_paint.draw_polyline(shape, RetroUI.INK_BLACK, 2.0)


# Telefon bildirimi gibi: Slopgram. Sağ alt köşede durur, orada hiçbir diyarda soket yoktur.
func _draw_chat() -> void:
	var font := ThemeDB.fallback_font
	for line: Dictionary in _chat.slice(0, 1):
		var enter := ease(clampf(line.age / 0.2, 0.0, 1.0), 0.3) * ease(clampf((CHAT_TIME - line.age) / 0.3, 0.0, 1.0), 0.3)
		var system: bool = line.sender == ""
		var text_size := font.get_multiline_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, 158, 8)
		var box := Rect2(640 - 176 * enter, 311 - text_size.y - 17, 170, text_size.y + 17)
		_paint.draw_rect(box.grow(1), RetroUI.INK_BLACK)
		_paint.draw_rect(box, Color("ffe978") if system else Color("e7f7d8"))
		_paint.draw_string(RetroUI.TITLE_FONT, box.position + Vector2(6, 10), "İPUCU" if system else line.sender, HORIZONTAL_ALIGNMENT_LEFT, 90, 8, RetroUI.PEN_RED if system else Lines.SENDERS.get(line.sender, INK))
		if not system:
			_paint.draw_string(font, box.position + Vector2(96, 9), "Slopgram", HORIZONTAL_ALIGNMENT_RIGHT, 70, 7, RetroUI.PENCIL)
		_paint.draw_multiline_string(font, box.position + Vector2(6, 20), line.text, HORIZONTAL_ALIGNMENT_LEFT, 158, 8, -1, INK)
