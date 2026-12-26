extends "res://scripts/menu_ui.gd"
## KATALOG: World 2'nin evrimleri, kaynaşmaları, denkleri, hazır kuleleri ve işaretlerin ne demek olduğu.
## Defterden ve duraklatma menüsünden açılır. Görülmemiş evrim ve kaynaşma karaltıdır: nasıl yapılacağı yazar, ne olduğu yazmaz.

const Talk := preload("res://scripts/td/td_lines.gd")
const TABS := ["EVRİM", "KAYNAŞMA", "SON KAYNAŞMA", "DENKLER", "KULELER", "BU NE DEMEK?"]
const HOWTO := [
	"Aynı seviyede iki AYNI kat yan yana gelince EVRİM geçirir. Sv.2 elementini, Sv.3 yeni saldırısını kazandırır.",
	"İki FARKLI katı yan yana koy, aradaki + işaretine tıkla. Evrimli katlar kaynaşmak için Sv.2 olmalı.",
	"Kaynaşmış HERHANGİ iki kat bir kez daha kaynaşır. Ne çıkacağını damarları belirler: VURAN, SAÇAN, DAYANAN.",
	"Bu ikililer üst üste gelince aralarından geçen prompt %20 büyür. Altta yazan altta durmalı.",
	"Denenmiş kuleler, alttan üste doğru. Birebir yapman gerekmez, fikir versin.",
	"Oyunda gördüğün işaretler ve kelimeler. Birine tıkla, anlatayım.",
]
const ROW := 58.0
const WIDE := 330.0
const DARK := Color(0.13, 0.1, 0.16)
## Karanlık zeminde okunan element renkleri kat renginden gelir.
const VEIN_TINTS := [Color.WHITE, RetroUI.ACCENT_RED, RetroUI.SHIELD_BLUE, RetroUI.ACCENT_GREEN]

var game: TdGame
## Halis gezdiriyor: tuşlar onundur (td_tour.gd).
var guided := false

var _tabs: Array[Button] = []
var _tab := 0
var _items: Array = []
var _picked := 0
var _scroll := ScrollContainer.new()
var _shelf := Control.new()
var _rows: Array[Button] = []
var _stage := Control.new()
var _name: Label
var _text := RichTextLabel.new()
var _how: Label
var _count: Label
var _was_paused := false


func _ready() -> void:
	name = "TdIndexUI"
	layer = 96
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	var shade := ColorRect.new()
	shade.color = Color(RetroUI.BG_CRT, 0.95)
	_place(shade, Rect2(0, 0, 640, 360))
	var window := _panel(Rect2(8, 6, 624, 348), RetroUI.make_window_style())
	RetroUI.close_button(RetroUI.dress_window(window, "KATALOG  /  NE NEYLE NE OLUYOR", true)).pressed.connect(close)
	for i in TABS.size():
		var tab := _button(TABS[i], Rect2(16 + i * 101.5, 26, 98, 20), show_tab.bind(i), AMBER if i == 0 else PLAIN, 9)
		tab.focus_mode = Control.FOCUS_NONE
		_tabs.append(tab)
	_how = _label("", Rect2(18, 48, 604, 22), 9, INK)
	_panel(Rect2(16, 72, WIDE + 18, 256), RetroUI.make_inset_style())
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	RetroUI.apply_scroll(_scroll.get_v_scroll_bar())
	_place(_scroll, Rect2(21, 77, WIDE + 8, 246))
	_shelf.mouse_filter = Control.MOUSE_FILTER_PASS
	_scroll.add_child(_shelf)
	_panel(Rect2(370, 72, 254, 256), RetroUI.make_inset_style())
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(_stage, Rect2(374, 76, 246, 84))
	_stage.clip_contents = true
	_stage.draw.connect(_draw_stage)
	_name = _label("", Rect2(376, 160, 242, 18), 11, AMBER)
	_name.clip_text = true
	_text.bbcode_enabled = true
	_text.mouse_filter = Control.MOUSE_FILTER_PASS
	_text.add_theme_font_size_override("normal_font_size", 9)
	_text.add_theme_color_override("default_color", PAPER)
	RetroUI.apply_scroll(_text.get_v_scroll_bar())
	_place(_text, Rect2(378, 180, 240, 144))
	_count = _label("", Rect2(18, 330, 604, 18), 9, INK)


func open() -> void:
	if visible:
		return
	_was_paused = get_tree().paused
	get_tree().paused = true
	AudioManager.play_ui(&"open")
	show()
	show_tab(_tab)


func close() -> void:
	if not visible:
		return
	AudioManager.play_ui(&"close")
	hide()
	get_tree().paused = _was_paused


func _input(event: InputEvent) -> void:
	if not visible or guided or not event is InputEventKey:
		return
	get_viewport().set_input_as_handled()
	if not event.pressed:
		return
	if event.is_action(&"ui_cancel") or event.is_action(&"pause"):
		if not event.echo:
			close()
	elif event.keycode in [KEY_LEFT, KEY_RIGHT] and not event.echo:
		show_tab(posmod(_tab + (1 if event.keycode == KEY_RIGHT else -1), TABS.size()))
	elif event.keycode in [KEY_UP, KEY_DOWN]:
		_pick(clampi(_picked + (1 if event.keycode == KEY_DOWN else -1), 0, _items.size() - 1))
		_scroll.ensure_control_visible(_rows[_picked])


# ---------------------------------------------------------------- neyi biliyor

## Oyuncu bu katı vinçte görebiliyor mu.
func knows(item: TdFloorData) -> bool:
	var p := game.progress
	if item.is_fused():
		return item.id in p.recipes
	if item.is_slop():
		return item.from_board <= p.cleared
	return item.unlock_card.is_empty() or p.has(item.unlock_card)


func sees(item: TdFloorData, level: int) -> bool:
	return knows(item) and (level < 2 or item.evo_titles.is_empty() or "%s:%d" % [item.id, level] in game.progress.evos)


func _where(item: TdFloorData) -> String:
	if item.is_slop():
		return "%d. diyarda vince gelir." % (item.from_board + 1)
	var card := TdProgress.card(item.unlock_card)
	return "Defterden '%s' kartını al, vince gelsin." % (card.title if card != null else "?")


func _entries(tab: int) -> Array:
	var all := TdProgress.pool("floors")
	match tab:
		0:
			var list := all.filter(func(item: TdFloorData) -> bool: return not item.evo_titles.is_empty())
			# Elindekiler üstte, açılmamışlar altta.
			return list.filter(knows) + list.filter(func(item: TdFloorData) -> bool: return not knows(item))
		1:
			return all.filter(func(item: TdFloorData) -> bool: return item.is_fused() and not item.is_final() and item.act == TdFloorData.Act.MATTER) + all.filter(func(item: TdFloorData) -> bool: return item.is_fused() and item.act == TdFloorData.Act.SPELL)
		2:
			return all.filter(func(item: TdFloorData) -> bool: return item.is_final())
		3:
			return TdProgress.pool("combos")
		4:
			return Talk.BUILDS
	return Talk.SIGNS


func show_tab(tab: int) -> void:
	_tab = tab
	for i in _tabs.size():
		RetroUI.apply_button(_tabs[i], AMBER if i == tab else PLAIN)
	_how.text = HOWTO[tab]
	_items = _entries(tab)
	for row in _rows:
		_shelf.remove_child(row)
		row.queue_free()
	_rows.clear()
	var tall := ROW if tab < 5 else 27.0
	for i in _items.size():
		var row := Button.new()
		row.focus_mode = Control.FOCUS_NONE
		row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		RetroUI.apply_button(row, PLAIN, true)
		row.position = Vector2(1, 1 + i * tall)
		row.pressed.connect(_pick.bind(i))
		row.mouse_entered.connect(_pick.bind(i))
		row.draw.connect(_draw_row.bind(row, i))
		_shelf.add_child(row)
		row.size = Vector2(WIDE - 6, tall - 3)
		_rows.append(row)
	_shelf.custom_minimum_size = Vector2(0, _items.size() * tall + 2)
	_scroll.scroll_vertical = 0
	var p := game.progress
	_count.text = "EVRİM %d/%d      KAYNAŞMA %d/%d      DENK %d/%d      Karaltı olanı ilk kez yapınca Hurda kazanırsın." % [p.evos.size(), TdProgress.evo_ids().size(), p.recipes.size(), TdProgress.recipe_ids().size(), p.combos.size(), TdProgress.pool("combos").size()]
	_pick(0)


func _pick(i: int) -> void:
	_picked = i
	for row in _rows:
		row.queue_redraw()
	var words := _describe(_items[i])
	_name.text = words[0]
	_text.text = words[1]
	_text.scroll_to_line(0)
	_stage.queue_redraw()


# ---------------------------------------------------------------- yazı

func _paint(text: String, tint: Color) -> String:
	return "[color=#%s]%s[/color]" % [tint.to_html(false), text]


## "ALEV + ELEKTRİK", renkli.
func _elements(element: String) -> String:
	var words := PackedStringArray()
	for part in element.split("+", false):
		words.append(_paint(TdSpells.WORD[part], TdProgress.floor_of(part).tint.lightened(0.2)))
	return " + ".join(words)


func _describe(entry: Variant) -> Array:
	match _tab:
		0:
			return _describe_floor(entry)
		1, 2:
			return _describe_mix(entry)
		3:
			var low := TdProgress.floor_of(entry.below)
			var high := TdProgress.floor_of(entry.above)
			var known: bool = "%s+%s" % [entry.below, entry.above] in game.progress.combos
			return [entry.title if known else "???", "%s %s\n%s %s\n\nAralarından geçen prompt %s.%s" % [_paint("ALTTA:", AMBER), low.title, _paint("ÜSTTE:", AMBER), high.title, _paint("%20 büyür", GREEN), "\n\n" + entry.joke if known else "\n\nDaha denemedin. İlk buluşunda Hurda verir."]]
	return [entry.name, entry.text]


func _describe_floor(item: TdFloorData) -> Array:
	if not knows(item):
		return ["???", "Daha açılmadı.\n\n" + _where(item)]
	var text := "%s\n%s" % [_paint("SV.1   " + item.title, AMBER), item.role]
	for stage in [2, 3]:
		text += "\n\n"
		if sees(item, stage):
			text += "%s\n%s" % [_paint("SV.%d   %s" % [stage, item.title_at(stage)], AMBER), item.role_at(stage)]
		else:
			text += "%s\n%s" % [_paint("SV.%d   ???" % stage, RetroUI.TEXT_DIM), "İki tane Sv.%d %s yan yana gelsin." % [stage - 1, item.title]]
		if stage == 2:
			text += "\nElementi: " + _elements(item.element)
		elif not sees(item, stage):
			text += " Saldırısı değişecek."
	var mates := PackedStringArray()
	for made: TdFloorData in TdProgress.pool("floors"):
		if made.is_fused() and item.id in made.ingredients:
			var mate := TdProgress.floor_of(made.ingredients[1 if made.ingredients[0] == item.id else 0])
			mates.append("%s ile > %s" % [mate.title if knows(mate) else "???", made.title if knows(made) else "???"])
	if not mates.is_empty():
		text += "\n\n%s\n%s" % [_paint("KAYNAŞIR (ikisi de Sv.2)", GREEN), "\n".join(mates)]
	return [item.title, text]


func _describe_mix(item: TdFloorData) -> Array:
	var known := knows(item)
	var text := ""
	if item.is_final():
		text = "Tarif: kaynaşmış bir %s kat + kaynaşmış bir %s kat." % [_vein(item, 0), _vein(item, 1)]
	else:
		var a := TdProgress.floor_of(item.ingredients[0])
		var b := TdProgress.floor_of(item.ingredients[1])
		text = "Tarif: %s + %s%s" % [a.title if knows(a) else "???", b.title if knows(b) else "???", ", ikisi de Sv.2." if item.act == TdFloorData.Act.MATTER else ". Seviye fark etmez."]
		for part: TdFloorData in [a, b]:
			if not knows(part):
				text += "\n" + _paint("Eksik malzeme: ", RED.lightened(0.3)) + _where(part)
	if not item.element.is_empty():
		text += "\n\nVurduğu element: " + _elements(item.element)
	if not item.is_final():
		text += "\nDamarı: " + _paint(TdSpells.VEIN_WORDS[item.vein], VEIN_TINTS[item.vein].lightened(0.25))
	if known:
		if not item.matter.is_empty():
			text += "\nMadde: " + _paint(item.matter, item.tint.lightened(0.3))
		text += "\n\n%s\n\n%s %s" % [item.role, _paint("SV.3:", AMBER), item.master_text]
	else:
		text += "\n\nDaha yapmadın. Yapınca ne olduğu buraya yazılır."
	return [item.title if known else "???", text]


func _vein(item: TdFloorData, side: int) -> String:
	var vein := TdSpells.VEIN_IDS.find(item.ingredients[side])
	return _paint(TdSpells.VEIN_WORDS[vein], VEIN_TINTS[vein].lightened(0.25))


# ---------------------------------------------------------------- çizim

## Katı kutunun dibine, kutuya sığacak kadar büyük basar. Bilinmeyen karaltıdır.
func _face(canvas: CanvasItem, item: TdFloorData, level: int, box: Rect2, seen: bool) -> void:
	var size := TdFloor.part(item, level, 0).size * CastArt.PX * item.zoom
	var zoom := minf(minf(box.size.x / size.x, box.size.y / size.y), 2.0)
	canvas.draw_set_transform(Vector2(box.get_center().x, box.end.y))
	TdFloor.stamp(canvas, item, level, 0, zoom, Color.WHITE if seen else DARK)
	canvas.draw_set_transform(Vector2.ZERO)
	if not seen:
		_word(canvas, box, "?", 18, RetroUI.TEXT_DIM)


func _word(canvas: CanvasItem, box: Rect2, text: String, size: int, tint: Color) -> void:
	var at := Vector2(box.position.x, box.get_center().y + size * 0.36)
	canvas.draw_string_outline(RetroUI.TITLE_FONT, at, text, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, size, 4, RetroUI.INK_BLACK)
	canvas.draw_string(RetroUI.TITLE_FONT, at, text, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, size, tint)


func _dots(canvas: CanvasItem, element: String, at: Vector2) -> void:
	var parts := element.split("+", false)
	for i in parts.size():
		canvas.draw_circle(at + Vector2(i * 9, 0), 4.5, RetroUI.INK_BLACK)
		canvas.draw_circle(at + Vector2(i * 9, 0), 3.2, TdProgress.floor_of(parts[i]).tint)


func _draw_row(row: Button, i: int) -> void:
	if i >= _items.size():
		return
	var entry: Variant = _items[i]
	if i == _picked:
		row.draw_rect(Rect2(Vector2.ZERO, row.size).grow(-1.0), AMBER, false, 2.0)
	match _tab:
		0:
			for stage in 3:
				var seen := sees(entry, stage + 1)
				_face(row, entry, stage + 1, Rect2(12 + stage * 108, 4, 84, 36), seen)
				_word(row, Rect2(2 + stage * 108, 40, 104, 14), entry.title_at(stage + 1) if seen else "???", 7, PAPER if seen else RetroUI.TEXT_DIM)
				if stage > 0:
					_word(row, Rect2(-9 + stage * 108, 12, 20, 20), ">", 13, AMBER)
			_dots(row, entry.element, Vector2(122, 10))
		1:
			for side in 2:
				var part := TdProgress.floor_of(entry.ingredients[side])
				var level := 2 if entry.act == TdFloorData.Act.MATTER else 1
				_face(row, part, level, Rect2(12 + side * 100, 4, 78, 36), knows(part))
				_word(row, Rect2(2 + side * 100, 40, 98, 14), part.title if knows(part) else "???", 7, PAPER)
			_result(row, entry, Rect2(222, 4, 84, 36))
			_word(row, Rect2(92, 12, 20, 20), "+", 15, GREEN)
			_word(row, Rect2(194, 12, 20, 20), "=", 15, AMBER)
		2:
			for side in 2:
				var vein := TdSpells.VEIN_IDS.find(entry.ingredients[side])
				_word(row, Rect2(4 + side * 100, 14, 92, 14), TdSpells.VEIN_WORDS[vein], 12, VEIN_TINTS[vein].lightened(0.2))
				_word(row, Rect2(4 + side * 100, 32, 92, 14), "kaynaşmış kat", 7, PAPER)
			_result(row, entry, Rect2(222, 4, 84, 36))
			_word(row, Rect2(90, 14, 20, 20), "+", 15, GREEN)
			_word(row, Rect2(194, 14, 20, 20), "=", 15, AMBER)
		3:
			var low := TdProgress.floor_of(entry.below)
			var high := TdProgress.floor_of(entry.above)
			_face(row, high, 1, Rect2(8, 2, 64, 25), knows(high))
			_face(row, low, 1, Rect2(8, 28, 64, 25), knows(low))
			var known: bool = "%s+%s" % [entry.below, entry.above] in game.progress.combos
			_word(row, Rect2(78, 6, 236, 16), entry.title if known else "???", 10, AMBER if known else RetroUI.TEXT_DIM)
			_word(row, Rect2(78, 22, 236, 14), "üstte " + (high.title if knows(high) else "???"), 8, PAPER)
			_word(row, Rect2(78, 36, 236, 14), "altta " + (low.title if knows(low) else "???"), 8, PAPER)
		4:
			_word(row, Rect2(6, 6, 140, 16), entry.name, 10, AMBER)
			_word(row, Rect2(6, 24, 140, 14), entry.kind, 7, PAPER)
			for k in entry.floors.size():
				var item := TdProgress.floor_of(entry.floors[k][0])
				_face(row, item, entry.floors[k][1], Rect2(150 + k * 43, 10, 40, 36), knows(item))
		5:
			_word(row, Rect2(4, 2, row.size.x - 8, 20), entry.name, 10, entry.get("tint", PAPER))


func _result(row: Button, item: TdFloorData, box: Rect2) -> void:
	var known := knows(item)
	_face(row, item, 2, box, known)
	_word(row, Rect2(204, 40, 118, 14), item.title if known else "???", 7, item.tint.lightened(0.35) if known else RetroUI.TEXT_DIM)
	_dots(row, item.element, Vector2(306, 9))


# Sağdaki vitrin: seçilenin büyüğü.
func _draw_stage() -> void:
	if _items.is_empty():
		return
	var entry: Variant = _items[_picked]
	var tint := entry.tint as Color if entry is TdFloorData else RetroUI.CHIP
	_stage.draw_rect(Rect2(Vector2.ZERO, _stage.size), tint.darkened(0.72))
	for i in 9:
		_stage.draw_line(Vector2(i * 34 - 20, 84), Vector2(i * 34 + 30, 0), Color(tint, 0.08), 12.0)
	match _tab:
		0:
			for stage in 3:
				_face(_stage, entry, stage + 1, Rect2(6 + stage * 80, 14, 74, 60), sees(entry, stage + 1))
		1, 2:
			_face(_stage, entry, 2, Rect2(43, 6, 160, 72), knows(entry))
		3:
			_face(_stage, TdProgress.floor_of(entry.above), 1, Rect2(60, 4, 126, 37), knows(TdProgress.floor_of(entry.above)))
			_face(_stage, TdProgress.floor_of(entry.below), 1, Rect2(60, 42, 126, 38), knows(TdProgress.floor_of(entry.below)))
		4:
			for k in entry.floors.size():
				var item := TdProgress.floor_of(entry.floors[k][0])
				_face(_stage, item, entry.floors[k][1], Rect2(4 + k * 60, 12, 57, 56), knows(item))
		5:
			var shown: Array = entry.get("show", [])
			for k in shown.size():
				if shown[k] is String:
					_word(_stage, Rect2(246.0 / shown.size() * k, 24, 246.0 / shown.size(), 30), shown[k], 16, AMBER)
				else:
					_face(_stage, TdProgress.floor_of(shown[k][0]), shown[k][1], Rect2(246.0 / shown.size() * k + 2, 12, 246.0 / shown.size() - 4, 60), true)
