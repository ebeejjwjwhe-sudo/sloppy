extends "res://scripts/skill_tree_ui.gd"
## World 3'ün yetenek defteri [TAB]. Çizimi ve gezinmesi World 1 ağacıdır; kartları ve oda başına bir parası W3Progress'ten gelir.

const W3_BRANCHES := {"BIÇAK": ["bileme"], "FARKLI KAYDET": ["ram"], "YAVRU": ["mama"], "MERDİVEN": ["yagli"], "GERİ YÜKLEME": ["geri_sar"]}
const W3_TINTS := {"BIÇAK": RetroUI.PEN_RED, "FARKLI KAYDET": RetroUI.PEN_BLUE, "YAVRU": RetroUI.PEN_GOLD, "MERDİVEN": RetroUI.PEN_GREEN, "GERİ YÜKLEME": RetroUI.PEN_TEAL}


var game: W3Game
var _purses: Array[Label] = []


# World 1'in _ready'si GameManager'a bağlanır, burada yalnızca görüntü kurucuları kullanılır.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	RetroUI.apply_panel(_panel, RetroUI.fill_style(RetroUI.BG_CRT))
	add_child(_panel)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.clip_contents = true
	_bar = RetroUI.dress_window(_build_strip(_top, false, 44), "", true)
	RetroUI.close_button(_bar).pressed.connect(toggle)
	var screen := Panel.new()
	RetroUI.apply_panel(screen, RetroUI.make_inset_style())
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_strip(_bottom, true, 56).add_child(screen)
	screen.get_parent().move_child(screen, 0)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 3)
	# Yalnız kartların istediği paralar: kat arttıkça kutular daralmasın.
	var shown := 0
	for data in W3Progress.cards():
		shown = maxi(shown, W3Progress.coin_index(data.currency_type) + 1)
	for i in shown:
		var purse := Label.new()
		var wide := 412.0 / shown
		RetroUI.apply_panel(purse, RetroUI.make_inset_style())
		purse.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_label(_top, purse, Vector2(i * wide, 0), Vector2(wide - 4.0, 22), 9)
		purse.tooltip_text = W3Progress.rooms()[i].coin
		purse.mouse_filter = Control.MOUSE_FILTER_PASS
		var coin := Sprite2D.new()
		W3Art.dress(coin, W3Progress.rooms()[i].coin_sheet)
		coin.position = Vector2(11, 11)
		purse.add_child(coin)
		purse.add_theme_color_override("font_color", W3Progress.rooms()[i].coin_tint)
		_purses.append(purse)
	RetroUI.apply_panel(_zoom_label, RetroUI.make_inset_style())
	_zoom_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nav(_top, Button.new(), "-", 420, 26, _zoom_center.bind(-1))
	_label(_top, _zoom_label, Vector2(449, 0), Vector2(74, 22), 9)
	_nav(_top, Button.new(), "+", 526, 26, _zoom_center.bind(1))
	_nav(_top, Button.new(), "KILIK", 556, 54, _open_wardrobe)
	_window.position = Vector2(10, 48)
	_window.size = Vector2(620, 254)
	_window.clip_contents = true
	_panel.add_child(_window)
	_canvas.size = _window.size
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_window.add_child(_canvas)
	_build_tag()
	_build_start()
	_start_button.pressed.disconnect(GameManager.request_run)
	_start_button.pressed.connect(toggle)
	_window.draw.connect(_draw_grid)
	_window.gui_input.connect(_navigate)
	_window.mouse_exited.connect(_set_hover.bind(""))
	_window.mouse_default_cursor_shape = Control.CURSOR_DRAG
	_center()
	_label(_bottom, _title, Vector2(4, 4), Vector2(330, 16), 10)
	_label(_bottom, _status, Vector2(338, 4), Vector2(282, 16), 10)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_label(_bottom, _description, Vector2(4, 20), Vector2(612, 16), 9)
	_description.modulate = RetroUI.TEXT_LIGHT
	_label(_bottom, _hint, Vector2(4, 35), Vector2(612, 16), 9)
	_hint.modulate = RetroUI.TEXT_DIM
	for data in W3Progress.cards():
		_by_id[data.id] = data
		if data.parent_id.is_empty():
			_root = data
	for data: UpgradeData in _by_id.values():
		_add_card(data)
	_place_regions(W3_BRANCHES, W3_TINTS)
	_zoom_at(0, _window.size / 2)
	game.changed.connect(_refresh)
	_set_open(false)


func _exit_tree() -> void:
	pass


func _label_keys() -> void:
	_start_button.text = "AVA DÖN [%s]" % SettingsManager.key_name(&"tree")
	_start_button.add_theme_font_size_override("font_size", 12)


func _input(event: InputEvent) -> void:
	if GameManager.is_admin_open or GameManager.guide_open:
		return
	if event.is_action_pressed(&"tree") or (visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"))):
		get_viewport().set_input_as_handled()
		toggle()


func toggle() -> void:
	if not visible and game.held:
		return
	_set_open(not visible)
	game.held = visible
	AudioManager.play_ui(&"open" if visible else &"close")
	if visible:
		game.tell(&"tree")


func _open_wardrobe() -> void:
	toggle()
	(game.get_node("Gardirop") as W3GardiropUI).open()


# ---------------------------------------------------------------- kancalar

func _level_of(id: String) -> int:
	return game.progress.level_of(id)


func _can_buy(data: UpgradeData) -> bool:
	return game.progress.can_buy(data)


func _is_open(data: UpgradeData) -> bool:
	return game.progress.is_open(data)


# Tanışılmayan Baki'nin kartları ağaçta hiç görünmez.
func _is_near(data: UpgradeData) -> bool:
	return not game.progress.is_hidden(data) and super(data)


func _reveal_all() -> bool:
	return false


func _stage_mark(_data: UpgradeData) -> String:
	return ""


func _coin(data: UpgradeData) -> W3RoomData:
	return W3Progress.rooms()[W3Progress.coin_index(data.currency_type)]


func _price_mark(data: UpgradeData) -> String:
	return "%s %s" % [W3Progress.short(game.progress.card_cost(data)), _coin(data).coin]


# Kalem rengi hangi parayla alındığını söyler.
func _tint(data: UpgradeData) -> Color:
	return {"tik": RetroUI.PEN_GOLD, "cerez": Color("a04a1e"), "tohum": RetroUI.PEN_GREEN, "dis": RetroUI.PEN_BLUE, "yaldiz": RetroUI.PEN_GOLD, "leke": RetroUI.PEN_RED, "yama": RetroUI.PEN_GOLD, "hata": RetroUI.PEN_RED}.get(data.currency_type, RetroUI.PEN_BLUE)


func _art_of(data: UpgradeData) -> Texture2D:
	var path := "res://assets/sprites/w3/icons/%s.png" % data.id
	if ResourceLoader.exists(path):
		return RetroUI.sticker_texture(load(path), 2)
	return _mystery


func _refresh() -> void:
	if not visible:
		return
	var p := game.progress
	RetroUI.set_title(_bar, "VERESİYE DEFTERİ   /   MASAÜSTÜ AVI   /   Karışım %d/%d" % [p.found.size(), W3Rules.all_mixes().size()])
	for i in W3Progress.COINS:
		if i >= _purses.size():
			break
		_purses[i].text = W3Progress.short(p.wallet[i]) if i < p.opened else "???"
	for label in _regions:
		if label.text == "GERİ YÜKLEME":
			label.visible = p.met_baki
	_refresh_cards()


func _inspect(data: UpgradeData) -> void:
	_selected = data
	if not _peek(data):
		var before: UpgradeData = _by_id.get(data.parent_id)
		_title.text = "???"
		_description.text = "Önce '%s' kartını al." % (before.title if before != null else "?")
		_hint.text = ""
		_status.text = ""
		return
	var p := game.progress
	var level := p.level_of(data.id)
	_title.text = "%s   %d/%d" % [data.title, level, data.max_level]
	_description.text = data.description
	_hint.text = _effect_text(data, level)
	if data == _root:
		_hint.text += "    /    Sürükle: Gez    •    Tekerlek: Yakınlaştır"
	var price := _price_mark(data)
	_status.modulate = GOLD
	if level >= data.max_level:
		_status.text = "Tamam"
	elif not p.is_open(data):
		_status.text = "Önce %s al   ·   %s" % [_by_id[data.parent_id].title, price]
	elif p.can_buy(data):
		_status.text = "Almak için tıkla   ·   %s" % price
		_status.modulate = READY
	else:
		_status.text = "Yetersiz   ·   %s" % price


func _effect_text(data: UpgradeData, level: int) -> String:
	var p := game.progress
	match data.effect_type:
		"hasar":
			return "Bıçak hasarı   %.1f" % p.damage()
		"ram":
			return "RAM   %d KB   /   %d kopya" % [p.capacity() * W3Progress.COPY_KB, p.capacity()]
		"gelir":
			return "Toplam gelir çarpanı   x%.2f" % p.global_gain()
		"menzil":
			return "Menzil   %d px" % roundi(game.player.reach())
		"yavru", "kardes":
			var sum := 0.0
			for i in W3Progress.COINS:
				sum += p.passive(i)
			return "Yavrular saniyede   %s ganimet" % W3Progress.short(sum)
		"geri_sar":
			return "Tur başına geri sarma   %d" % int(p.total("geri_sar"))
		"hatirla":
			return "%d hatıradan gelen gelir   +%%%d" % [int(p.memories), roundi(p.learned() * 100.0)]
	if data.max_level == 1:
		return ""
	return "Bu kartın toplamı   +%%%d   →   +%%%d" % [roundi(level * data.effect_value * 100), roundi(mini(level + 1, data.max_level) * data.effect_value * 100)] if data.effect_value < 1.0 else "Bu kartın toplamı   +%d   →   +%d" % [level * int(data.effect_value), mini(level + 1, data.max_level) * int(data.effect_value)]


func _buy(data: UpgradeData) -> void:
	_inspect(data)
	if game.progress.buy_card(data):
		_celebrate(data)
		AudioManager.play_upgrade()
		game.check_combos()
		game.changed.emit()
		return
	if _level_of(data.id) >= data.max_level:
		AudioManager.play_ui(&"sticker")
		return
	_refused[data.id] = 0.0
	if not _is_open(data):
		AudioManager.play_ui(&"locked")
		return
	AudioManager.play_ui(&"broke")
	var purse := _purses[W3Progress.coin_index(data.currency_type)]
	RetroUI.pop_label(purse, 1.15)
	purse.create_tween().tween_property(purse, "modulate", Color.WHITE, 0.5).from(Color(3.0, 0.6, 0.6))