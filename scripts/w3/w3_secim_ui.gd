class_name W3SecimUI
extends CanvasLayer
## KART SEÇ: masaya iki ile beş kart açılır, biri seçilir. İki işi vardır:
##   KURAL: makineye otururken bir kural kartı (geçilebilir), vardiya bitince üstüne bir daha eklenir ya da ikramiye alınır.
##   DEFTER: biten her iş için üç bedava karttan biri. Kattan odaya çıkınca kendiliğinden açılır, [TAB] defterinde de durur.
## Oyun o sırada durur (game.held).

const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const THIN := preload("res://assets/fonts/sloppy.ttf")
const GUARD := 0.25

var game: W3Game
var _view := Control.new()
var _cards: Array[Dictionary] = []
var _title := ""
var _line := ""
## Kartların altındaki düğmeler: {text, tint, act}
var _buttons: Array[Dictionary] = []
var _done := Callable()
var _at := 0
var _age := 0.0
var _clock := 0.0
var _taken := -1
var _taken_age := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	add_child(_view)
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_STOP
	_view.draw.connect(_draw_view)
	_view.gui_input.connect(_on_input)
	game.happened.connect(_on_event)


func _on_event(event: StringName, detail: Dictionary) -> void:
	match event:
		&"pick_rule":
			rules(false)
		&"shift_done":
			_shift(detail)
		&"kat_out":
			# Çıkışın kendi işi bitsin, oda görünsün.
			upgrades.call_deferred()
		&"wardrobe":
			(game.get_node("Gardirop") as W3GardiropUI).open()


func busy() -> bool:
	return visible


func _open(title: String, line: String, cards: Array[Dictionary], buttons: Array[Dictionary], done: Callable) -> void:
	_title = title
	_line = line
	_cards = cards
	_buttons = buttons
	_done = done
	_at = 0
	_age = 0.0
	_taken = -1
	game.held = true
	show()
	AudioManager.play_ui(&"open")


func close() -> void:
	hide()
	game.held = false


# ---------------------------------------------------------------- kural kartı

func _rule_card(room: String, rule: String) -> Dictionary:
	var info: Dictionary = W3Rules.LIST[rule]
	if room == "kurulum":
		return {"id": rule, "name": W3Rules.ARENA[rule], "text": info.text, "tag": info.name, "tint": info.tint, "sheet": "dosya", "frame": info.icon}
	var id := room + "+" + rule
	var mix := W3Rules.mix(id)
	var fresh := id not in game.progress.found
	return {"id": rule, "name": mix.name, "text": mix.text, "tag": "YENİ  gelir kalıcı +%5" if fresh else str(info.name), "fresh": fresh, "tint": info.tint, "sheet": "dosya", "frame": info.icon}


func rules(add: bool) -> void:
	var room := game.kat.room if game.kat != null else game.arena
	var list: Array[String] = []
	if room == game.arena:
		list.assign(W3Rules.LIST.keys())
		list.shuffle()
		list = list.slice(0, game.progress.rule_choices())
	else:
		list = game.progress.rule_cards(room.data.id, add)
	var cards: Array[Dictionary] = []
	for rule in list:
		cards.append(_rule_card(room.data.id, rule))
	var first := "kural_kart" not in game.progress.seen
	if first:
		game.progress.seen.append("kural_kart")
	var words: String = "Her oynayışta bir KURAL seçersin, oyunun içi değişir. Yeni olanı seç: bütün gelirin kalıcı artar." if first else ["Bu sefer kuralı sen koy.", "Ben hep parlayanı seçerim.", "Kural bozmak yasak. Seçmek serbest."].pick_random()
	_open("KURAL KARTI SEÇ", words, cards, [{"text": "KURALSIZ OYNA", "tint": RetroUI.CHIP, "act": _take_rule.bind(room, "", false)}], func(at: int) -> void: _take_rule(room, list[at], false))


func _take_rule(room: W3Room, rule: String, add: bool) -> void:
	close()
	game.set_rule(room, rule, add)
	if room != game.arena:
		game.vardiya.chosen()


func _shift(detail: Dictionary) -> void:
	var room := game.kat.room
	var list := game.progress.rule_cards(detail.id, true)
	var cards: Array[Dictionary] = []
	for rule in list:
		cards.append(_rule_card(detail.id, rule))
	var coin: String = room.data.coin
	var next := W3Vardiya.goal_of(detail.id, detail.turn + 1, game.vardiya.power(detail.id))
	var words := "Kasada %s %s birikti. DEVAM edersen bir kural daha biner, pay büyür. Doldurmazsan kasa gider." % [W3Progress.short(detail.pot), coin]
	if detail.card:
		words = "REKOR! Defterine bedava bir kart daha yazdım. " + words
	var buttons: Array[Dictionary] = [{"text": "KASAYI AL  +%s %s" % [W3Progress.short(detail.pot), coin], "tint": RetroUI.ACCENT_GREEN, "act": func() -> void:
		close()
		game.vardiya.cash()}]
	# Bütün kurallar bindiyse geriye yalnız devam kalır.
	if cards.is_empty():
		buttons.append({"text": "DEVAM", "tint": RetroUI.ACCENT_AMBER, "act": func() -> void:
			close()
			game.vardiya.chosen()})
	var under := "SIRADAKİ: " + str(next.text)
	if next.trouble != "":
		under += "   BELA: " + W3Vardiya.trouble_name(detail.id, next.trouble)
	_open("%d. %s TAMAM    %s" % [detail.turn, W3Vardiya.PLAN[detail.id].name, under], words, cards, buttons, func(at: int) -> void: _take_rule(room, list[at], true))


# ---------------------------------------------------------------- defter kartı

func upgrades() -> void:
	var p := game.progress
	if visible or game.held or GameManager.guide_open or game.kat != null or game.lane != null or game.boss != null or p.owed() <= 0:
		return
	var list := p.offer()
	var cards: Array[Dictionary] = []
	for card in list:
		var path := "res://assets/sprites/w3/icons/%s.png" % card.id
		cards.append({"id": card.id, "name": card.title, "text": card.description, "tag": "YENİ" if p.level_of(card.id) == 0 else "SEVİYE %d" % (p.level_of(card.id) + 1), "tint": RetroUI.ACCENT_AMBER, "tex": load(path) if ResourceLoader.exists(path) else null})
	var words: String = "Biten her iş için bir kart BEDAVA. Bu kartlar bütün katlarda işler." if "kart" not in p.seen else ["Üçü de iyi. Biri daha iyi.", "Ben ortadakini yaladım.", "Bedava. Bu sefer gerçekten."].pick_random()
	if "kart" not in p.seen:
		p.seen.append("kart")
	_open("KART SEÇ    %d hakkın var" % p.owed(), words, cards, [{"text": "SONRA  (defterde bekler)", "tint": RetroUI.CHIP, "act": close}], func(at: int) -> void:
		close()
		p.buy_card(list[at])
		AudioManager.play_upgrade()
		game.check_combos()
		p.save()
		game.changed.emit()
		upgrades.call_deferred())


# ---------------------------------------------------------------- girdi

func _take(at: int) -> void:
	if _taken >= 0 or _age < GUARD or at < 0 or at >= _cards.size():
		return
	_taken = at
	_at = at
	_taken_age = 0.0
	AudioManager.play_ui(&"sticker")


func _press(at: int) -> void:
	if _taken < 0 and _age >= GUARD:
		AudioManager.play_ui(&"close")
		(_buttons[at].act as Callable).call()


func _input(event: InputEvent) -> void:
	if not visible or GameManager.is_admin_open or GameManager.guide_open or get_tree().paused or not event is InputEventKey:
		return
	if event.keycode in [KEY_F1, KEY_F2, KEY_F11]:
		return
	get_viewport().set_input_as_handled()
	if not event.pressed or event.echo:
		return
	var digit: int = event.physical_keycode - KEY_1
	if digit >= 0 and digit < _cards.size():
		_take(digit)
	elif event.is_action(&"w3_left") and not _cards.is_empty():
		_at = posmod(_at - 1, _cards.size())
	elif event.is_action(&"w3_right") and not _cards.is_empty():
		_at = posmod(_at + 1, _cards.size())
	elif event.is_action(&"w3_act") or event.is_action(&"ui_accept"):
		_take(_at)
	elif event.is_action(&"w3_out") or event.is_action(&"pause") or event.is_action(&"ui_cancel"):
		_press(0)


func _on_input(event: InputEvent) -> void:
	if not event is InputEventMouse:
		return
	for i in _cards.size():
		if _card_area(i).has_point(event.position):
			_at = i
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				_take(i)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for i in _buttons.size():
			if _button_area(i).has_point(event.position):
				_press(i)


func _process(delta: float) -> void:
	if not visible or get_tree().paused:
		return
	_clock += delta
	_age += delta
	if _taken >= 0:
		_taken_age += delta
		if _taken_age > 0.28:
			_done.call(_taken)
			return
	_view.queue_redraw()


# ---------------------------------------------------------------- çizim

func _card_area(at: int) -> Rect2:
	var count := _cards.size()
	var wide := minf(150.0, (612.0 - 8.0 * (count - 1)) / count)
	var whole := count * wide + (count - 1) * 8.0
	return Rect2(roundf(320.0 - whole * 0.5 + at * (wide + 8.0)), 96, wide, 150)


func _button_area(at: int) -> Rect2:
	var wide := 210.0
	var whole := _buttons.size() * wide + (_buttons.size() - 1) * 10.0
	return Rect2(roundf(320.0 - whole * 0.5 + at * (wide + 10.0)), 262, wide, 24)


func _center(at: Vector2, words: String, size: int, tint: Color, most := 600.0) -> void:
	while size > 7 and BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > most:
		size -= 1
	at.x -= BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5
	_view.draw_string(BOLD, at.round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func _draw_view() -> void:
	var drop := 1.0 - pow(1.0 - clampf(_age * 5.0, 0.0, 1.0), 3.0)
	_view.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.BG_CRT, 0.82 * drop))
	_view.draw_rect(Rect2(0, 62, 640, 24), Color(RetroUI.HEADER_DARK, drop))
	_view.draw_rect(Rect2(0, 85, 640, 2), Color(RetroUI.ACCENT_AMBER, drop))
	_center(Vector2(320, 79), _title, 13, Color(RetroUI.TEXT_LIGHT, drop))
	for i in _cards.size():
		_draw_card(i)
	for i in _buttons.size():
		var area := _button_area(i)
		_view.draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
		_view.draw_rect(area, _buttons[i].tint)
		var words: String = ("[%s]  " % W3Lines.key_name("w3_out") if i == 0 else "") + str(_buttons[i].text)
		_center(area.get_center() + Vector2(0, 4), words, 11, RetroUI.TEXT_LIGHT if _buttons[i].tint == RetroUI.CHIP else RetroUI.INK_BLACK, area.size.x - 10.0)
	_view.draw_set_transform(Vector2(66, 320), 0.03 * sin(_clock * 3.0), Vector2(0.62, 0.62))
	W3Art.stamp(_view, "buldok", 3 if _age * 45.0 < _line.length() and int(_clock * 9.0) % 2 == 0 else 0, Vector2.ZERO)
	_view.draw_set_transform(Vector2.ZERO)
	var tall := BOLD.get_multiline_string_size(_line, HORIZONTAL_ALIGNMENT_LEFT, 460, 11).y
	var talk := Rect2(112, 322.0 - tall * 0.5 - 6.0, 480, tall + 12.0)
	_view.draw_rect(talk.grow(2.0), RetroUI.INK_BLACK)
	_view.draw_rect(talk, RetroUI.STICKER)
	_view.draw_multiline_string(BOLD, talk.position + Vector2(9, 16), _line.left(int(_age * 60.0)), HORIZONTAL_ALIGNMENT_LEFT, 460, 11, -1, RetroUI.TEXT_DARK)


func _draw_card(at: int) -> void:
	var card := _cards[at]
	var pop := clampf((_age - 0.05 * at) * 6.0, 0.0, 1.0)
	if pop <= 0.0:
		return
	var area := _card_area(at)
	area.position.y += 26.0 * pow(1.0 - pop, 2.0)
	var on := at == _at
	if on:
		area.position.y -= 5.0
	if _taken >= 0:
		area.position.y += -18.0 * _taken_age * 4.0 if at == _taken else 260.0 * pow(_taken_age * 3.4, 2.0)
	var tint: Color = card.tint
	_view.draw_rect(Rect2(area.position + Vector2(4, 4), area.size), Color(0, 0, 0, 0.4))
	_view.draw_rect(area.grow(3.0 if on else 1.5), tint if on else RetroUI.INK_BLACK)
	_view.draw_rect(area, RetroUI.STICKER)
	_view.draw_rect(Rect2(area.position, Vector2(area.size.x, 58)), tint.darkened(0.55))
	var mid := area.position + Vector2(area.size.x * 0.5, 30 + 1.5 * sin(_clock * 2.4 + at))
	if card.get("tex") != null:
		var tex: Texture2D = card.tex
		var size := tex.get_size() * (44.0 / maxf(tex.get_size().x, tex.get_size().y))
		_view.draw_texture_rect(tex, Rect2((mid - size * 0.5).round(), size), false)
	elif card.has("sheet"):
		W3Art.stamp(_view, card.sheet, card.frame, mid, W3Art.PX * 1.1)
	_view.draw_rect(Rect2(area.position + Vector2(0, 58), Vector2(area.size.x, 13)), tint if card.get("fresh", true) else RetroUI.CHIP)
	_center(area.position + Vector2(area.size.x * 0.5, 68), str(card.tag), 8, RetroUI.INK_BLACK if card.get("fresh", true) else RetroUI.TEXT_LIGHT, area.size.x - 6.0)
	_center(area.position + Vector2(area.size.x * 0.5, 86), str(card.name), 11, RetroUI.TEXT_DARK, area.size.x - 8.0)
	_view.draw_multiline_string(THIN, area.position + Vector2(7, 99), str(card.text), HORIZONTAL_ALIGNMENT_LEFT, area.size.x - 12.0, 9, 5, RetroUI.TEXT_DARK)
	_view.draw_circle(area.position + Vector2(10, 10), 8.0, RetroUI.INK_BLACK)
	_view.draw_string(BOLD, area.position + Vector2(7, 14), str(at + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, tint)
