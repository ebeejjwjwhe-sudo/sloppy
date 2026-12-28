class_name W3KatalogUI
extends CanvasLayer
## KATALOG [I]: World 3'te ne neyle ne oluyor. Yalnız açılmış katların şeyleri yazar; bulunmamış olan karaltıdır, nasıl bulunacağı yazar.
## Yeni sekme: TABS satırı + "_list_<id>" işlevi. İşlev {sheet, frame, name, sub, got, tint, text: [[söz, renk], ...]} listesi döndürür.

const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const THIN := preload("res://assets/fonts/sloppy.ttf")
const TABS: Array[Array] = [
	["katlar", "KATLAR"], ["tarif", "TARİFLER"], ["ucube", "UCUBELER"], ["kombo", "KOMBOLAR"], ["baki", "BAKİ KOMBO"], ["kural", "KURALLAR"], ["karisim", "KARIŞIMLAR"], ["bulunan", "BULUNANLAR"], ["hareket", "HAREKETLER"],
]
const HOWTO: Dictionary[String, String] = {
	"katlar": "Her kat başka bir oyundur. Yedi işlik fişten beşi altındaki yolu açar.",
	"tarif": "Katlardaki silah, alet, organ, huy ve eserlerin karışım, evrim ve kaynaşma yolları.",
	"ucube": "Ucubeler sayı büyütmez, oyunu değiştirir. Her birinin bir de bedeli var.",
	"kombo": "İki geliştirme birlikte alınınca KOMBO kendiliğinden açılır. Bazıları iki ayrı kattan gelir.",
	"baki": "Baki'nin bir formunu giyerken [R] doğru geliştirme de alınmışsa o katta özel kombo çalışır.",
	"kural": "Her katın kendi kuralı vardır. Makineye oturunca bir KURAL KARTI daha seçersin, vardiya bitince üstüne bir tane daha biner.",
	"karisim": "Bir katın kuralı başka katta başka iş görür. Her yeni karışım para verir, bütün geliri kalıcı artırır.",
	"bulunan": "Katlarda bulduğun her şey. İlk buluş para öder.",
	"hareket": "Parkurlar bir hareket öğretir. Hareketler her katta ve Boss'ta senindir.",
}
const GROUPS: Dictionary[String, Color] = {
	"CİNS": Color("7fe3ff"), "NUMARA": Color("ffd23f"), "ÖZEL ATIŞ": Color("ff8a3c"),
	"TAT": Color("ff8fd0"), "LEZZET": Color("ff8a3c"), "TABAK": Color("9fe6ff"),
	"TAKIM": Color("ffb52e"), "EL": Color("ff8a3c"), "BAĞ": Color("8ed454"),
	"HUY": Color("9fe6ff"), "TEPKİME": Color("ff8a3c"), "ÇİFT": Color("8ed454"),
	"YAPIŞKAN": Color("9fe6ff"), "RULO": Color("8ed454"), "MÜREKKEP": Color("9fe6ff"),
	"YOL RENGİ": Color("9fe6ff"), "KARIŞIM": Color("ff8a3c"),
	"KELİME": Color("9fe6ff"), "BİRLEŞİK": Color("ff8a3c"), "KEKEME": Color("8ed454"), "SON SÖZ": Color("ff6a9a"),
	"UZUV": Color("9fe6ff"), "PENCERE": Color("9fe6ff"), "ŞERİT": Color("7fe3ff"), "GENİŞ": Color("ff8a3c"),
	"ORGAN": Color("9fe6ff"), "SON": Color("ff6a9a"),
	"EVRİM": Color("f7c331"), "KAYNAŞMA": Color("c07bff"), "SON KAYNAŞMA": Color("ff6a9a"),
}
const LIST := Rect2(14, 78, 366, 256)
const SIDE := Rect2(390, 78, 236, 256)
const ROW := 34.0
const DARK := Color(0.08, 0.06, 0.1, 0.92)

var game: W3Game
var _view := Control.new()
var _tab := 0
var _items: Array = []
var _at := 0
var _scroll := 0.0
var _goal := 0.0
var _clock := 0.0
var _age := 0.0
var _tabs: Array = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	add_child(_view)
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_STOP
	_view.draw.connect(_draw_view)
	_view.gui_input.connect(_on_input)


func toggle() -> void:
	if not visible and game.held:
		return
	visible = not visible
	game.held = visible
	AudioManager.play_ui(&"page" if visible else &"close")
	if visible:
		_age = 0.0
		_tabs = TABS.filter(func(tab: Array) -> bool: return (tab[0] != "baki" or game.progress.met_baki) and (tab[0] != "tarif" or not _recipe_rooms().is_empty()))
		show_tab(mini(_tab, _tabs.size() - 1))


func show_tab(at: int) -> void:
	_tab = posmod(at, _tabs.size())
	_items = call("_list_" + str(_tabs[_tab][0]))
	_at = 0
	_scroll = 0.0
	_goal = 0.0


func _input(event: InputEvent) -> void:
	if GameManager.is_admin_open or GameManager.guide_open:
		return
	if event.is_action_pressed(&"slopdex") or (visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"w3_out"))):
		get_viewport().set_input_as_handled()
		toggle()
		return
	if not visible or not event is InputEventKey:
		return
	get_viewport().set_input_as_handled()
	if not event.pressed:
		return
	if event.is_action(&"w3_left") or event.is_action(&"w3_right"):
		show_tab(_tab + (1 if event.is_action(&"w3_right") else -1))
		AudioManager.play_ui(&"page")
	elif event.is_action(&"w3_up") or event.is_action(&"w3_down"):
		_pick(_at + (1 if event.is_action(&"w3_down") else -1))
		_goal = clampf(_goal, _at * ROW - LIST.size.y + ROW, _at * ROW)


func _pick(to: int) -> void:
	to = clampi(to, 0, maxi(0, _items.size() - 1))
	if to != _at:
		_at = to
		AudioManager.play_ui(&"slide")


func _tab_area(at: int) -> Rect2:
	var wide := 612.0 / _tabs.size()
	return Rect2(14 + at * wide, 34, wide - 3.0, 18)


func _on_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_DOWN:
				_goal += ROW * 2.0
			MOUSE_BUTTON_WHEEL_UP:
				_goal -= ROW * 2.0
			MOUSE_BUTTON_LEFT:
				if Rect2(604, 10, 24, 20).has_point(event.position):
					toggle()
					return
				for i in _tabs.size():
					if _tab_area(i).has_point(event.position):
						show_tab(i)
						AudioManager.play_ui(&"page")
						return
	if event is InputEventMouse and LIST.has_point(event.position):
		var at := int((event.position.y - LIST.position.y + _scroll) / ROW)
		if at < _items.size():
			_pick(at)


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	_age += delta
	_goal = clampf(_goal, 0.0, maxf(0.0, _items.size() * ROW - LIST.size.y))
	_scroll = lerpf(_scroll, _goal, 1.0 - exp(-16.0 * delta))
	_view.queue_redraw()


# ---------------------------------------------------------------- içerik

func _open_rooms() -> Array[W3RoomData]:
	var result: Array[W3RoomData] = []
	result.assign(W3Progress.rooms().slice(0, game.progress.opened))
	return result


func _entry(sheet: String, frame: int, title: String, sub: String, got: bool, tint: Color, lines: Array) -> Dictionary:
	return {"sheet": sheet, "frame": frame, "name": title, "sub": sub, "got": got, "tint": tint, "text": lines}


func _name(data: W3RoomData) -> String:
	return str(W3Kats.fact(data.id, "NAME"))


func _list_katlar() -> Array:
	var p := game.progress
	var result := []
	for data in _open_rooms():
		var icon: Array = W3Kats.fact(data.id, "ICON")
		var lines := []
		for words: String in W3Kats.fact(data.id, "HOW"):
			lines.append([words, RetroUI.TEXT_LIGHT, 0.0])
		for item: Dictionary in W3Progress.job_list(data.id):
			var done := p.job_done(data.id, item)
			lines.append(["%s %s %d/%d" % ["+" if done else "-", item.text, int(p.job_count(data.id, item.id)), int(item.need)], RetroUI.ACCENT_GREEN if done else RetroUI.ACCENT_AMBER, 0.0])
		var levels := 0
		for item: Dictionary in W3Kats.board(data.id):
			levels += p.kat_level(data.id, item.id)
		lines.append(["Kazanç: %s %s   Geliştirme: %d" % [W3Progress.short(p.earned[W3Progress.room_index(data.id)]), data.coin, levels], RetroUI.TEXT_DIM])
		result.append(_entry(icon[0], icon[1], _name(data), "iş %d/%d" % [p.jobs_done(W3Progress.room_index(data.id)), W3Progress.job_list(data.id).size()], true, data.coin_tint, lines))
		# Yazısı çok: resim kısa durur.
		result[-1].high = 40.0
	return result


## Altında tarif sistemi olan (RECIPES yazan) açık katlar.
func _recipe_rooms() -> Array[W3RoomData]:
	return _open_rooms().filter(func(data: W3RoomData) -> bool: return W3Kats.fact(data.id, "RECIPES") != null)


## RECIPES satırı {group, id, how, does?}; ad, söz ve resim DEX'ten gelir. "huy_" satırları hep açıktır ve kendi adını taşır.
func _list_tarif() -> Array:
	var p := game.progress
	var result := []
	for data in _recipe_rooms():
		var book := {}
		for item: Dictionary in W3Kats.fact(data.id, "DEX"):
			book[item.id] = item
		for recipe: Dictionary in W3Kats.fact(data.id, "RECIPES"):
			var item: Dictionary = book.get(recipe.id, recipe)
			var got := recipe.has("name") or int(p.dex.get(data.id + ":" + str(recipe.id), 0)) > 0
			var tint: Color = GROUPS.get(recipe.group, RetroUI.ACCENT_AMBER)
			var lines := []
			if got:
				lines.append([str(recipe.get("does", item.get("text", ""))), RetroUI.TEXT_LIGHT])
			lines.append(["NASIL: " + str(recipe.how), RetroUI.ACCENT_GREEN if got else RetroUI.ACCENT_AMBER])
			if not got:
				lines.append(["Yapınca ne olduğu buraya yazılır.", RetroUI.TEXT_DIM])
			result.append(_entry(item.sheet, item.frame, item.name if got else "???", "%s, %s" % [recipe.group, _name(data)], got, tint, lines))
	return result


func _list_ucube() -> Array:
	var p := game.progress
	var result := []
	for data in _open_rooms():
		for item: Dictionary in W3Kats.fact(data.id, "BOARD"):
			if item.get("kind", "") != "u":
				continue
			var got := p.kat_level(data.id, item.id) > 0
			if not p.row_shown(data.id, item):
				result.append(_entry(item.sheet, item.frame, "???", _name(data), false, data.coin_tint, [["%s sayacı %d olunca bu katın tezgâhına gelir. (Şimdi %d)" % [W3Kats.fact(data.id, "COUNT"), int(item.get("need", 0)), int(p.feat(data.id))], RetroUI.TEXT_DIM]]))
				continue
			var lines := [[item.text, RetroUI.TEXT_LIGHT], ["BEDELİ: " + str(item.get("bad", "yok")), RetroUI.ACCENT_RED.lightened(0.25)]]
			if not got:
				lines.append(["Tezgâhta satılıyor: %s %s" % [W3Progress.short(p.row_cost(data.id, item)), data.coin], RetroUI.ACCENT_AMBER])
			result.append(_entry(item.sheet, item.frame, item.name, _name(data) + ("" if got else ", alınmadı"), true, Color("d79bff"), lines))
	return result


# Bir malzemenin adı; tezgâhta henüz görünmüyorsa söylenmez.
func _part(key: String) -> String:
	var place := key.get_slice(":", 0)
	if W3Progress.room_index(place) >= game.progress.opened:
		return "??? (henüz inmediğin bir kattan)"
	var item := W3Kats.row(place, key.get_slice(":", 1))
	var data := W3Progress.rooms()[W3Progress.room_index(place)]
	return "%s (%s)" % [str(item.get("name", "?")) if game.progress.row_shown(place, item) else "???", _name(data)]


func _list_kombo() -> Array:
	var p := game.progress
	var result := []
	for data in _open_rooms():
		for item: Dictionary in W3Kats.fact(data.id, "COMBOS"):
			var a: String = item.a if ":" in str(item.a) else data.id + ":" + str(item.a)
			var b: String = item.b if ":" in str(item.b) else data.id + ":" + str(item.b)
			var got := p.has_combo(data.id, item.id)
			var lines := []
			if got:
				lines.append([item.text, RetroUI.TEXT_LIGHT])
			for part: String in [a, b]:
				lines.append(["+ " + _part(part), RetroUI.ACCENT_GREEN if p.owns(data.id, part) else RetroUI.TEXT_DIM])
			if not got:
				lines.append(["İkisini de al, ne olduğunu gör.", RetroUI.ACCENT_AMBER])
			var row := W3Kats.row(a.get_slice(":", 0), a.get_slice(":", 1))
			result.append(_entry(str(row.get("sheet", "hata")), int(row.get("frame", 0)), item.name if got else "???", _name(data), got, RetroUI.ACCENT_AMBER, lines))
	return result


func _list_baki() -> Array:
	var p := game.progress
	var result := []
	for data in _open_rooms():
		var mates: Dictionary = W3Kats.fact(data.id, "BAKI")
		for form: String in W3Forms.LIST:
			if not mates.has(form):
				continue
			if not p.form_open(form):
				result.append(_entry("baki_kart", W3Forms.index(form), "???", _name(data), false, RetroUI.CHIP, [["Bu form henüz uyanmadı. Hatıra biriktir.", RetroUI.TEXT_DIM]]))
				continue
			var mate: Dictionary = mates[form]
			var had: bool = data.id + ":baki:" + form in p.combos
			var on := p.has_baki(data.id, form)
			var lines := []
			if had:
				lines.append([mate.text, RetroUI.TEXT_LIGHT])
			lines.append(["Form: " + str(W3Forms.LIST[form].name), RetroUI.ACCENT_GREEN if p.form == form else RetroUI.TEXT_DIM])
			var key: String = str(mate.need) if ":" in str(mate.need) else data.id + ":" + str(mate.need)
			lines.append(["+ " + _part(key), RetroUI.ACCENT_GREEN if p.owns(data.id, key) else RetroUI.TEXT_DIM])
			lines.append(["ŞU AN ÇALIŞIYOR" if on else "Formu giy, geliştirmeyi al.", RetroUI.ACCENT_GREEN if on else RetroUI.ACCENT_AMBER])
			result.append(_entry("baki_kart", W3Forms.index(form), mate.name if had else "???", "%s, %s" % [_name(data), W3Forms.LIST[form].name], had, W3Forms.tint(form), lines))
	return result


func _known_rules() -> Array[String]:
	var result: Array[String] = []
	for data in _open_rooms():
		if data.rule != "":
			result.append(data.rule)
	return result


func _list_kural() -> Array:
	var result := []
	for data in _open_rooms():
		# Etiket Sökme'nin kendi dosyası yok: duvarı boş, yuvası açık.
		if data.rule == "":
			continue
		var rule: Dictionary = W3Rules.LIST[data.rule]
		var lines := [[rule.text, RetroUI.TEXT_LIGHT], ["Dosyası %s katının duvarında." % _name(data), RetroUI.TEXT_DIM]]
		for other in _open_rooms():
			var id := other.id + "+" + data.rule
			if id in game.progress.found:
				lines.append(["%s: %s" % [_name(other), W3Rules.mix(id).text], other.coin_tint])
		result.append(_entry("dosya", rule.icon, rule.name, rule.file, true, rule.tint, lines))
	return result


func _list_karisim() -> Array:
	var p := game.progress
	var result := []
	for data in _open_rooms():
		for rule in _known_rules():
			var id := data.id + "+" + rule
			if rule == data.rule or not W3Rules.has_mix(id):
				continue
			var mix := W3Rules.mix(id)
			var got := id in p.found
			var info: Dictionary = W3Rules.LIST[rule]
			var lines := [[mix.text, RetroUI.TEXT_LIGHT]] if got else [["%s katında kural kartı seçerken %s gelince al." % [_name(data), info.name], RetroUI.ACCENT_AMBER]]
			if got:
				lines.append(["%s + %s" % [_name(data), info.name], info.tint])
				if p.pastes.get(data.id, "") == rule:
					lines.append(["ŞU AN SEÇİLİ", RetroUI.ACCENT_GREEN])
			result.append(_entry("dosya", info.icon, mix.name if got else "???", "%s + %s" % [_name(data), info.name], got, info.tint, lines))
	return result


func _list_bulunan() -> Array:
	var p := game.progress
	var result := []
	for data in _open_rooms():
		var told: Array = (W3Kats.fact(data.id, "RECIPES") if W3Kats.fact(data.id, "RECIPES") != null else []).map(func(recipe: Dictionary) -> String: return recipe.id)
		for item: Dictionary in W3Kats.fact(data.id, "DEX"):
			# Tarifler kendi sekmesinde.
			if item.id in told:
				continue
			var many := int(p.dex.get(data.id + ":" + str(item.id), 0))
			var tint: Color = game.get_node("Hud").RARE[mini(int(item.rare), 5)]
			var stars := RARE_NAMES[mini(int(item.rare), 5)]
			if many > 0:
				result.append(_entry(item.sheet, item.frame, item.name, _name(data), true, tint, [[item.text, RetroUI.TEXT_LIGHT], [stars, tint], ["Kaç kere: %d" % many, RetroUI.TEXT_DIM]]))
			else:
				result.append(_entry(item.sheet, item.frame, "???", _name(data), false, tint, [["Bu katta bir yerlerde.", RetroUI.TEXT_DIM], [stars, tint]]))
	return result


const RARE_NAMES: Array[String] = ["SIRADAN", "AZ BULUNUR", "NADİR", "ÇOK NADİR", "EFSANE", "OLMAMASI GEREKEN"]


func _list_hareket() -> Array:
	var p := game.progress
	var result := []
	if p.opened <= W3Progress.PARKUR:
		return [_entry("disket", 0, "???", "", false, RetroUI.CHIP, [["Hareketler aşağıda bir yerde öğretiliyor.", RetroUI.TEXT_DIM]])]
	for i in W3Tracks.ORDER:
		var track := W3Tracks.data(i)
		var move: Dictionary = W3Tracks.MOVES[track.gift]
		var got := p.laps[i] > 0
		if p.track_open(i):
			result.append(_entry("disket", 4 + i % 6, move.name if got else "???", track.name, got, W3Progress.pists()[i].coin_tint, [[move.text if got else "%s bitince öğrenirsin." % track.name, RetroUI.TEXT_LIGHT if got else RetroUI.ACCENT_AMBER]]))
	return result


# ---------------------------------------------------------------- çizim

func _write(at: Vector2, words: String, size: int, tint: Color, font: Font = BOLD) -> void:
	_view.draw_string(font, at.round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func _fitted(words: String, size: int, room: float) -> int:
	while size > 7 and BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > room:
		size -= 1
	return size


func _draw_view() -> void:
	var drop := 1.0 - pow(1.0 - clampf(_age * 5.0, 0.0, 1.0), 3.0)
	_view.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.BG_CRT, 0.9 * drop))
	_view.draw_set_transform(Vector2(0, -24.0 * (1.0 - drop)))
	_view.draw_rect(Rect2(6, 6, 628, 348), RetroUI.INK_BLACK)
	_view.draw_rect(Rect2(8, 8, 624, 344), RetroUI.PANEL_BEIGE)
	# Satırlar önce çizilir, taşan yerlerini çerçeve örter.
	_view.draw_rect(LIST, RetroUI.HEADER_DARK)
	for i in _items.size():
		var y := LIST.position.y + i * ROW - _scroll
		if y > LIST.position.y - ROW and y < LIST.end.y:
			_draw_row(i, Rect2(LIST.position.x, y, LIST.size.x, ROW - 2.0))
	_view.draw_rect(Rect2(8, 8, 624, 70), RetroUI.PANEL_BEIGE)
	_view.draw_rect(Rect2(8, LIST.end.y, 624, 352 - LIST.end.y), RetroUI.PANEL_BEIGE)
	_view.draw_rect(LIST.grow(1.0), RetroUI.INK_BLACK, false, 2.0)
	_view.draw_rect(Rect2(6, 6, 628, 348), RetroUI.INK_BLACK, false, 2.0)
	_view.draw_rect(Rect2(8, 8, 624, 22), RetroUI.HEADER_DARK)
	var got := _items.filter(func(item: Dictionary) -> bool: return item.got).size()
	_write(Vector2(16, 24), "KATALOG  /  NE NEYLE NE OLUYOR", 13, RetroUI.TEXT_LIGHT)
	_write(Vector2(470, 24), "%d / %d bulundu" % [got, _items.size()], 11, RetroUI.ACCENT_GREEN if got == _items.size() else RetroUI.ACCENT_AMBER)
	_view.draw_rect(Rect2(604, 10, 22, 17), RetroUI.ACCENT_RED)
	_write(Vector2(610, 23), "X", 11, Color.WHITE)
	for i in _tabs.size():
		var area := _tab_area(i)
		_view.draw_rect(area.grow(1.0), RetroUI.INK_BLACK)
		_view.draw_rect(area, RetroUI.ACCENT_AMBER if i == _tab else RetroUI.CARDBOARD)
		var size := _fitted(_tabs[i][1], 9, area.size.x - 4.0)
		var wide := BOLD.get_string_size(_tabs[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		_write(area.position + Vector2((area.size.x - wide) * 0.5, 13), _tabs[i][1], size, RetroUI.INK_BLACK)
	_view.draw_multiline_string(THIN, Vector2(16, 63), HOWTO[_tabs[_tab][0]], HORIZONTAL_ALIGNMENT_LEFT, 608, 9, 1, RetroUI.TEXT_DARK)
	var full := _items.size() * ROW
	if full > LIST.size.y:
		var tall := LIST.size.y * LIST.size.y / full
		_view.draw_rect(Rect2(LIST.end.x + 2, LIST.position.y, 5, LIST.size.y), RetroUI.BEVEL_DARK)
		_view.draw_rect(Rect2(LIST.end.x + 2, LIST.position.y + (LIST.size.y - tall) * _scroll / (full - LIST.size.y), 5, tall), RetroUI.INK_BLACK)
	_draw_side()
	_write(Vector2(16, 347), "[A] [D]: sayfa      [W] [S] ya da fare: gez      [Q]: kapat", 9, RetroUI.TEXT_DARK, THIN)
	_view.draw_set_transform(Vector2.ZERO)


func _draw_row(at: int, area: Rect2) -> void:
	var item: Dictionary = _items[at]
	var on := at == _at
	var tint: Color = item.tint
	_view.draw_rect(area, Color("4a3f5e") if on else (Color("352e46") if item.got else Color("251f31")))
	_view.draw_rect(Rect2(area.position, Vector2(3, area.size.y)), tint if item.got else RetroUI.CHIP)
	W3Art.stamp(_view, item.sheet, item.frame, area.position + Vector2(24, 16), W3TezgahUI._fit(item.sheet, 27.0), Color.WHITE if item.got else DARK)
	_write(area.position + Vector2(46, 14), item.name, _fitted(item.name, 11, 300.0), tint.lerp(Color.WHITE, 0.25) if item.got else RetroUI.TEXT_DIM)
	_write(area.position + Vector2(46, 26), item.sub, 8, RetroUI.TEXT_DIM, THIN)


func _draw_side() -> void:
	_view.draw_rect(SIDE.grow(2.0), RetroUI.INK_BLACK)
	_view.draw_rect(SIDE, RetroUI.HEADER_DARK)
	if _items.is_empty():
		return
	var item: Dictionary = _items[_at]
	var tint: Color = item.tint
	var stage := Rect2(SIDE.position, Vector2(SIDE.size.x, item.get("high", 92.0)))
	_view.draw_rect(stage, tint.darkened(0.72) if item.got else Color("17131f"))
	var mid := stage.get_center()
	for i in 12:
		var a := _clock * 0.25 + i * TAU / 12.0
		var ray := PackedVector2Array([mid, mid + Vector2.from_angle(a) * stage.size.y * 0.5, mid + Vector2.from_angle(a + 0.24) * stage.size.y * 0.5])
		_view.draw_colored_polygon(ray, Color(tint, 0.16 if item.got else 0.04))
	var frames: int = W3Art.FRAMES.get(item.sheet, 1)
	var frame: int = item.frame
	if item.got and item.sheet in ["koyun", "koyun_pembe", "koyun_altin", "inek", "mp3", "film", "korsan", "yavru", "paket", "beta_paket", "alti_parmak", "altin_kedi"]:
		frame = int(_clock * 8.0) % maxi(1, frames - 1)
	W3Art.stamp(_view, item.sheet, frame, mid + Vector2(0, 3.0 * sin(_clock * 2.2)), W3TezgahUI._fit(item.sheet, stage.size.y * 0.85), Color.WHITE if item.got else DARK)
	var x := SIDE.position.x + 10.0
	var y := stage.end.y + 17.0
	_write(Vector2(x, y), item.name, _fitted(item.name, 14, 214.0), tint.lerp(Color.WHITE, 0.2) if item.got else RetroUI.TEXT_DIM)
	y += 15.0
	for line: Array in item.text:
		if y > SIDE.end.y - 4.0:
			break
		_view.draw_multiline_string(THIN, Vector2(x, y), str(line[0]), HORIZONTAL_ALIGNMENT_LEFT, 218, 9, -1, line[1])
		y += THIN.get_multiline_string_size(str(line[0]), HORIZONTAL_ALIGNMENT_LEFT, 218, 9).y + (float(line[2]) if line.size() > 2 else 4.0)
