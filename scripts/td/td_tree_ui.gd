extends "res://scripts/skill_tree_ui.gd"
## World 2'nin yetenek defteri. Çizimi ve gezinmesi World 1 ağacıdır; kartları, parası ve diyar seçimi TdProgress'ten gelir.

const TD_BRANCHES := {
	"KATLAR": ["dayi_hasar", "fan_hasar", "k_stajyer"],
	"PROMPT": ["hiz_1"],
	"VİNÇ": ["vinc_kalite"],
	"İNŞAAT": ["lehim_1"],
	"HURDA": ["hurda_1"],
	"EL": ["imlec_1"],
}
const TD_TINTS := {"KATLAR": RetroUI.PEN_RED, "PROMPT": RetroUI.PEN_GOLD, "VİNÇ": RetroUI.PEN_TEAL, "İNŞAAT": RetroUI.PEN_BLUE, "HURDA": RetroUI.PEN_GREEN, "EL": RetroUI.PEN_GOLD}

var game: TdGame
var _board_name := Label.new()
var _back := Button.new()
var _forth := Button.new()
var _exit := Button.new()
var _index := Button.new()


# World 1'in _ready'si GameManager'a bağlanır, burada yalnızca görüntü kurucuları kullanılır.
func _ready() -> void:
	RetroUI.apply_panel(_panel, RetroUI.fill_style(RetroUI.BG_CRT))
	add_child(_panel)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.clip_contents = true
	_bar = RetroUI.dress_window(_build_strip(_top, false, 44), "")
	var screen := Panel.new()
	RetroUI.apply_panel(screen, RetroUI.make_inset_style())
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_strip(_bottom, true, 56).add_child(screen)
	screen.get_parent().move_child(screen, 0)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 3)
	for label: Label in [_balance, _count, _zoom_label, _board_name]:
		RetroUI.apply_panel(label, RetroUI.make_inset_style())
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label(_top, _balance, Vector2(0, 0), Vector2(96, 22), 10)
	_balance.add_theme_color_override("font_color", READY)
	_label(_top, _count, Vector2(100, 0), Vector2(62, 22), 9)
	_count.add_theme_color_override("font_color", Color("6fe6e0"))
	_nav(_top, Button.new(), "-", 166, 22, _zoom_center.bind(-1))
	_label(_top, _zoom_label, Vector2(191, 0), Vector2(66, 22), 9)
	_nav(_top, Button.new(), "+", 260, 22, _zoom_center.bind(1))
	_nav(_top, _back, "<", 288, 24, func() -> void: game.select_board(game.progress.board - 1))
	_label(_top, _board_name, Vector2(315, 0), Vector2(281, 22), 9)
	_nav(_top, _forth, ">", 599, 24, func() -> void: game.select_board(game.progress.board + 1))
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
	_start_button.pressed.connect(game.start_run)
	# Kapak açıldıysa World 3'ün yolu buradadır.
	RetroUI.apply_button(_exit, RetroUI.ACCENT_AMBER)
	_exit.text = "MASAÜSTÜNE ÇIK"
	_exit.add_theme_font_size_override("font_size", 11)
	_exit.focus_mode = Control.FOCUS_NONE
	_exit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_exit.z_index = 3
	_exit.position = Vector2(474, 212)
	_exit.size = Vector2(150, 24)
	_exit.pressed.connect(GameManager.open_chapter.bind(GameManager.CHAPTER_3))
	_panel.add_child(_exit)
	# KATALOG üst şeridin altından sarkar, kartlar kayarken de yerinde durur.
	_nav(_panel, _index, "KATALOG", 528, 96, func() -> void: get_parent().get_node("TdIndexUI").open())
	RetroUI.apply_button(_index, RetroUI.ACCENT_AMBER)
	_index.position.y = 52
	_index.size.y = 26
	_index.z_index = 3
	_index.add_theme_font_size_override("font_size", 12)
	_cinema.size.x = 150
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
	for data: UpgradeData in TdProgress.pool("cards"):
		_by_id[data.id] = data
		if data.parent_id.is_empty():
			_root = data
	for data: UpgradeData in _by_id.values():
		_add_card(data)
	_place_regions(TD_BRANCHES, TD_TINTS)
	_zoom_at(0, _window.size / 2)
	game.phase_changed.connect(func(phase: TdGame.Phase) -> void: _set_open(phase == TdGame.Phase.HUB))
	game.changed.connect(_refresh)
	game.changed.connect(_show_exit)
	_show_exit()
	game.finished.connect(_note_run)
	_set_open(game.phase == TdGame.Phase.HUB)


func _show_exit() -> void:
	_exit.visible = game.progress.cleared >= TdProgress.pool("boards").size() and ResourceLoader.exists(GameManager.CHAPTER_3)


func _exit_tree() -> void:
	# Ortak defterde oluşturulup World 2'de kullanılmayan denetimler sahneyle silinmez.
	for item: Node in [_reset, _confirm, _dex, _case, _freaks, _wardrobe, _toggle]:
		if is_instance_valid(item) and item.get_parent() == null:
			item.free()


func _note_run(summary: Dictionary) -> void:
	_last_run = "   /   Son tur: dalga %d, +%s Hurda" % [summary.wave, TdProgress.short(summary.scrap)]


func _label_keys() -> void:
	var key := SettingsManager.key_name(&"start")
	_start_button.text = "YENİ TUR [%s]" % key
	_start_button.add_theme_font_size_override("font_size", 14 if key.length() <= 5 else 11)


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"start") and not GameManager.guide_open:
		get_viewport().set_input_as_handled()
		game.start_run()


# ---------------------------------------------------------------- kancalar

func _level_of(id: String) -> int:
	return game.progress.level_of(id)


func _can_buy(data: UpgradeData) -> bool:
	return game.progress.can_buy(data)


func _is_open(data: UpgradeData) -> bool:
	return game.progress.is_open(data)


func _reveal_all() -> bool:
	return false


func _stage_mark(data: UpgradeData) -> String:
	return "DİYAR %d" % (data.min_prestige + 1) if game.progress.cleared < data.min_prestige else ""


func _price_mark(data: UpgradeData) -> String:
	return "%d ÇİP" % int(game.progress.cost(data))


# Kat açan kartta katın kendisi durur.
func _art_of(data: UpgradeData) -> Texture2D:
	for item: TdFloorData in TdProgress.pool("floors"):
		if item.unlock_card == data.id:
			return CastArt.portrait(item.sheet)
	return RetroUI.sticker_texture(Icons.texture("w2_" + data.id), 2)


func _refresh() -> void:
	if not visible:
		return
	var p := game.progress
	var boards := TdProgress.pool("boards").size()
	RetroUI.set_title(_bar, "VERESİYE DEFTERİ   /   ÇÖP KUTUSU   /   Büyük slop %d/%d%s" % [p.cleared, boards, _last_run])
	_balance.text = TdProgress.short(p.scrap) + " HURDA"
	_count.text = "%d ÇİP" % p.chips
	_board_name.text = "FAZLA MESAİ   (en iyi: %d. dalga)" % p.best_overtime if p.is_overtime(p.board) else "%d. %s%s  (%s %%%d güçlü)" % [p.board + 1, TdProgress.board_data(p.board).title, " (temiz)" if p.board < p.cleared else "", ["hurda katlar", "çip katlar", "hurda + çip"][TdProgress.board_data(p.board).favors], roundi(100.0 * (TdGame.FAVOR_BOTH if TdProgress.board_data(p.board).favors == TdBoardData.Favor.BOTH else TdGame.FAVOR))]
	_back.disabled = p.board <= 0
	_forth.disabled = p.board >= p.last_board()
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
	_description.text = data.description.replace("Tuşa bas", "[%s]" % SettingsManager.key_name(&"rage" if data.id == "overclock" else &"spray"))
	_hint.text = _effect_text(data, level)
	if data == _root:
		_hint.text += "    /    Sürükle: Gez    •    Tekerlek: Yakınlaştır"
	var price := "%d ÇİP" % int(p.cost(data)) if data.currency_type == "core" else TdProgress.short(p.cost(data)) + " Hurda"
	_status.modulate = GOLD
	if level >= data.max_level:
		_status.text = "Tamam"
	elif p.cleared < data.min_prestige:
		_status.text = "%d. diyarı temizle" % data.min_prestige
	elif not p.is_open(data):
		_status.text = "Önce %s al   ·   %s" % [_by_id[data.parent_id].title, price]
	elif p.can_buy(data):
		_status.text = "Almak için tıkla   ·   %s" % price
		_status.modulate = READY
	else:
		_status.text = "Yetersiz   ·   %s" % price


func _effect_text(data: UpgradeData, level: int) -> String:
	if data.currency_type == "core":
		return "Çip yalnızca büyük slop silinince kazanılır."
	if data.effect_type == "kule":
		for item: TdFloorData in TdProgress.pool("floors"):
			if item.unlock_card == data.id:
				return "%s   /   Sv.3: %s" % [item.role, item.role_at(3) if not item.evo_texts.is_empty() else item.master_text]
	if data.max_level == 1:
		return ""
	var p := game.progress
	match data.effect_type:
		"can":
			return "Toplam dayanma   %d" % roundi(TdGame.BASE_HEAT + p.total("can"))
		"sogutma":
			return "Saniyede soğuma   %.2f" % p.total("sogutma")
		"kat":
			return "Kulenin en çok katı   %d   /   en yüksek kulen %d kat" % [game.roof(), p.tallest]
		"tirman":
			return "Prompt her katta   x%.2f büyür" % (1.0 + game.climb_share())
		"imlec", "imlec_hiz", "imlec_alan":
			return "Elle prompt   %%%d güç   /   %.2f sn arayla   /   %d px alan" % [roundi(100 * game.click_share()), game.click_wait(), roundi(game.splash())]
		"hasar", "hurda", "hiz", "boss", "taki", "dalga", "cevap", "kule_can", "slop_guc", "mesai", "cay":
			return "Şu an toplam   x%.2f" % p.mult(data.effect_type)
	var step := data.effect_value
	if step < 1.0:
		return "Bu kartın toplamı   +%%%d   →   +%%%d" % [roundi(level * step * 100), roundi(mini(level + 1, data.max_level) * step * 100)]
	return "Bu kartın toplamı   +%d   →   +%d" % [level * int(step), mini(level + 1, data.max_level) * int(step)]


func _buy(data: UpgradeData) -> void:
	_inspect(data)
	if game.progress.buy(data):
		_celebrate(data)
		AudioManager.play_upgrade()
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
	var purse := _count if data.currency_type == "core" else _balance
	RetroUI.pop_label(purse, 1.15)
	purse.create_tween().tween_property(purse, "modulate", Color.WHITE, 0.5).from(Color(3.0, 0.6, 0.6))
	GameManager.purchase_denied.emit()
