extends CanvasLayer

const Art := preload("res://scripts/pixel_art.gd")
const GREEN := RetroUI.ACCENT_GREEN
const AMBER := RetroUI.ACCENT_AMBER
const PLAIN := Color.TRANSPARENT
const SLOTS := ["IMLEC", "UCLU PRIZ"]
const STEP := 62
const CENTER := 279

var _shell := Panel.new()
var _case := Control.new()
var _inventory := Control.new()
var _window := Panel.new()
var _strip := Control.new()
var _flash := ColorRect.new()
var _glitch := Control.new()
var _close_button: Button
var _tab: Button
var _bag: Button
var _quick: Button
var _keys: Label
var _status: Label
var _bar: Label
var _odds: Label
var _pity: Label
var _title: Label
var _description: Label
var _hack: Button
var _equip: Button
var _won: SkinData
var _spin: Tween
var _time := 0.0
var _last_card := 0
var _revealed := false
var _slot := 0


func _place(parent: Control, item: Control, bounds: Rect2) -> void:
	item.position = bounds.position
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(item)
	item.size = bounds.size


func _label(parent: Control, rect: Rect2, caption: String, font := 11, color := RetroUI.TEXT_LIGHT) -> Label:
	var item := Label.new()
	item.add_theme_font_size_override("font_size", font)
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.modulate = color
	_place(parent, item, rect)
	item.text = caption
	return item


func _button(parent: Control, rect: Rect2, caption: String, action: Callable) -> Button:
	var item := Button.new()
	item.add_theme_font_size_override("font_size", 11)
	item.focus_mode = Control.FOCUS_NONE
	item.pressed.connect(action)
	RetroUI.apply_button(item)
	_place(parent, item, rect)
	item.text = caption
	item.mouse_filter = Control.MOUSE_FILTER_STOP
	item.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return item


func _ready() -> void:
	hide()
	var veil := ColorRect.new()
	veil.size = Vector2(640,360)
	veil.color = Color(RetroUI.BG_CRT, 0.98)
	add_child(veil)
	_place(veil, _shell, Rect2(20,12,600,336))
	_close_button = RetroUI.close_button(RetroUI.dress_window(_shell, "TOZLU KASA", true))
	_close_button.pressed.connect(close)
	_tab = _button(_shell, Rect2(8,20,110,23), "TOZLU KASA", _show_case)
	_bag = _button(_shell, Rect2(124,20,150,23), "", _show_inventory)
	_keys = _label(_shell, Rect2(282,20,180,23), "", 11, Color.WHITE)
	_keys.add_theme_color_override("font_color", AMBER)
	RetroUI.apply_panel(_keys, RetroUI.make_inset_style())
	_quick = _button(_shell, Rect2(470,20,122,23), "", _toggle_quick)
	var screen := Panel.new()
	RetroUI.apply_panel(screen, RetroUI.make_inset_style())
	_place(_shell, screen, Rect2(8,47,584,284))
	_place(_shell, _case, Rect2(0,42,600,294))
	_place(_shell, _inventory, Rect2(0,42,600,294))
	_status = _label(_case, Rect2(0,7,600,23), "> hack tozlu_kasa.exe", 14, GREEN)
	_place(_case, _window, Rect2(21,30,558,94))
	_window.clip_contents = true
	RetroUI.apply_panel(_window, RetroUI.make_inset_style())
	_place(_window, _strip, Rect2(0,15,1860,64))
	for i in 3:
		var mark := ColorRect.new()
		mark.color = AMBER if i else Color(RetroUI.ACCENT_RED, 0.67)
		_place(_window, mark, [Rect2(278,0,2,94), Rect2(274,0,10,10), Rect2(274,84,10,10)][i])
	_bar = _label(_case, Rect2(0,124,600,21), "", 11, GREEN)
	_odds = _label(_case, Rect2(0,145,600,19), "", 12)
	_pity = _label(_case, Rect2(0,165,600,18), "", 11, RetroUI.TEXT_DIM)
	_title = _label(_case, Rect2(0,187,600,24), "", 15)
	_description = _label(_case, Rect2(0,211,600,19), "", 11)
	_hack = _button(_case, Rect2(103,241,270,37), "", _open)
	RetroUI.apply_button(_hack, GREEN)
	_equip = _button(_case, Rect2(381,241,116,37), "KUSAN", _wear_winner)
	_place(_shell, _flash, Rect2(0,0,600,336))
	_place(_flash, _glitch, Rect2(0,0,600,336))
	for i in 9:
		var band := ColorRect.new()
		band.color = Color.GOLD if i % 2 else Color.RED
		_place(_glitch, band, Rect2(20 + i*41, 25+i*34, 180, 2+i%4))
	_flash.hide()
	GameManager.case_requested.connect(_toggle)
	visibility_changed.connect(func() -> void: GameManager.is_case_open = visible)
	GameManager.progress_restored.connect(close)


func _toggle() -> void:
	if visible:
		close()
	elif GameManager.is_case_unlocked() and GameManager.is_skill_tree_open and not GameManager.reveal_open and not GameManager.victory_open and not GameManager.is_admin_open:
		show()
		_show_case()


func close() -> void:
	if _spin != null:
		_spin.kill()
	_spin = null
	_shell.position = Vector2(20,12)
	_flash.hide()
	hide()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"case"):
		_toggle()
		if visible or GameManager.run_state == GameManager.RunState.HUB:
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey:
		if visible and not event.is_action(&"ui_cancel") and not event.is_action(&"pause"):
			get_viewport().set_input_as_handled()
			if event.pressed and not event.echo and (event.keycode == KEY_SPACE or event.is_action(&"start")):
				_skip()
	elif visible and _spin != null and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not _close_button.get_global_rect().has_point(event.position) and not (_revealed and _equip.get_global_rect().has_point(event.position)):
			get_viewport().set_input_as_handled()
			_skip()


func _skip() -> void:
	if _spin != null and _time >= 0.3:
		_spin.custom_step(10.0)


func _toggle_quick() -> void:
	SettingsManager.set_value(&"quick_case", not SettingsManager.get_value(&"quick_case"))
	SettingsManager.save()
	_refresh()


func _refresh() -> void:
	var count := GameManager.owned_skins.size()
	_keys.text = "Root Anahtari: %d" % GameManager.boss_tokens
	_bag.text = "ENVANTER (%d/%d)" % [count, SkinCatalog.all.size()]
	_quick.text = "Hizli Ac: " + ("ON" if SettingsManager.get_value(&"quick_case") else "OFF")
	RetroUI.apply_button(_tab, AMBER if _case.visible else PLAIN)
	RetroUI.apply_button(_bag, AMBER if _inventory.visible else PLAIN)
	var odds := GameManager.get_live_case_odds()
	var parts := PackedStringArray()
	for tier in 4:
		parts.append("%s %%%s" % [SkinCatalog.NAMES[tier], String.num(odds[tier], 2)])
	_odds.text = "   |   ".join(parts)
	_pity.text = "Garanti: Beta %d/6   •   0-Day %d/12" % [GameManager.since_epic, GameManager.since_legendary]
	if odds[3] == 0:
		_pity.text = "Garanti: Beta %d/6   •   0-Day tamamlandi" % GameManager.since_epic
	if odds[2] + odds[3] == 0:
		_pity.text = "Beta ve 0-Day havuzu tamamlandi."
	_hack.text = "KOLEKSIYON TAMAMLANDI!" if count >= SkinCatalog.all.size() else "HACK CASE.EXE (1 ANAHTAR)"
	_hack.disabled = count >= SkinCatalog.all.size() or GameManager.boss_tokens < 1 or _spin != null
	_equip.visible = _won != null and _revealed
	_hack.position.x = 103 if _equip.visible else 165
	if _equip.visible:
		_equip.disabled = GameManager.equipped_skins[SkinCatalog.KEYS[_won.slot]] == _won.id
		_equip.text = "TAKILI" if _equip.disabled else "KUSAN"


func _clear(parent: Control) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()


func _icon(parent: Control, skin: SkinData, center: Vector2, locked := false) -> void:
	var icon := TextureRect.new()
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.texture = Art.texture(skin.sprite_path)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var extent := Vector2(48,24) if skin.slot == SkinData.Slot.POWER_STRIP else Vector2(36,36)
	if locked:
		icon.modulate = RetroUI.BEVEL_COOL
	_place(parent, icon, Rect2(center - extent / 2, extent))


func _cards(items: Array[SkinData]) -> void:
	_clear(_strip)
	for i in items.size():
		var skin := items[i]
		var card := Panel.new()
		RetroUI.apply_panel(card, RetroUI.make_card_style(skin.accent_color))
		_place(_strip, card, Rect2(i * STEP,0,56,64))
		card.pivot_offset = Vector2(28,32)
		_icon(card, skin, Vector2(28,26))
		_label(card, Rect2(0,46,56,14), ["STD","OEM","BETA","0-DAY"][skin.rarity], 9, skin.accent_color.lightened(0.3))


func _show_case() -> void:
	_inventory.hide()
	_case.show()
	_won = null
	_revealed = false
	_status.text = "> hack tozlu_kasa.exe"
	_status.modulate = GREEN
	_bar.text = "HACKING THE CASE   /   Her anahtar yeni bir gorunum acar."
	_title.text = ""
	_description.text = "Ilk Boss zaferi +3, sonraki her zafer +1 Root Anahtari."
	_cards(SkinCatalog.all)
	_strip.position.x = CENTER - 28 - STEP * 5
	_refresh()


func _open() -> void:
	if _spin != null:
		return
	var result := GameManager.open_tozlu_kasa()
	if result.is_empty():
		_status.text = "Kayit yapilamadi. Anahtar harcanmadi."
		return
	_won = result.won
	_cards(result.strip)
	_last_card = 4
	_revealed = false
	_title.text = ""
	_description.text = ""
	_status.modulate = GREEN
	_spin = create_tween().set_ignore_time_scale(true)
	_spin.tween_method(_animate, 0.0, 2.8, 2.8)
	_spin.tween_callback(_finish)
	_refresh()
	_animate(0.0)
	if SettingsManager.get_value(&"quick_case"):
		_spin.custom_step(10.0)


func _animate(t: float) -> void:
	_time = t
	var progress := clampf((t - 0.4) / 1.9, 0, 1)
	var index := lerpf(4, GameManager.WIN_INDEX, 1.0 - pow(1.0 - progress, 3))
	_strip.position.x = CENTER - 28 - roundf(STEP * index)
	_window.position.x = 21 + (roundf(sin(t * 88) * 2) if t < 0.4 else 0.0)
	if t < 2.3:
		_status.text = "> hack tozlu_kasa.exe".left(int(t * 55))
		for i in range(_last_card, roundi(index)):
			AudioManager.play_case_tick()
		var bars := int(progress * 10)
		_bar.text = "[%s%s] %%%d    SPACE / TIK : ATLA" % ["#".repeat(bars), "-".repeat(10-bars), int(progress*100)]
	else:
		if not _revealed:
			_reveal()
		var pulse := clampf((2.8 - t) * 2, 0, 1)
		var card := _strip.get_child(GameManager.WIN_INDEX) as Panel
		card.scale = Vector2.ONE * (1.1 + 0.18 * pulse)
		card.modulate = Color.WHITE * (1.0 + pulse)
		if _won.rarity >= 2:
			var legendary := _won.rarity == 3
			var force := (6 if legendary else 3) * pulse
			if SettingsManager.get_value(&"shake"):
				_shell.position = Vector2(20,12) + (Vector2(sin(t*99),cos(t*78))*force).round()
			_flash.color = Color.GOLD if legendary and int(t*25)%2 else _won.accent_color
			_glitch.visible = legendary
			_glitch.position.x = roundf(17 * sin(t * 157))
			_flash.color.a = pulse * 0.32
			_glitch.modulate.a = pulse * 0.5
			_flash.visible = SettingsManager.get_value(&"flash")
	_last_card = roundi(index)


func _reveal() -> void:
	_revealed = true
	_status.text = "ACCESS GRANTED"
	_bar.text = "[##########] %100"
	_title.text = _won.display_name + "   /   " + SkinCatalog.NAMES[_won.rarity]
	_title.modulate = _won.accent_color.lightened(0.3)
	RetroUI.apply_panel(_strip.get_child(GameManager.WIN_INDEX) as Panel, RetroUI.make_card_style(_won.accent_color, 0.4))
	_description.text = _won.desc
	AudioManager.play_case_reveal(_won.rarity)
	if _won.rarity == 3:
		AudioManager.play_case_legendary()
	_refresh()


func _finish() -> void:
	_spin = null
	_flash.hide()
	_shell.position = Vector2(20,12)
	_refresh()


func _wear_winner() -> void:
	GameManager.equip_skin(SkinCatalog.KEYS[_won.slot], _won.id)
	_refresh()


func _show_inventory(slot := -1) -> void:
	if slot >= 0:
		_slot = slot
	_case.hide()
	_inventory.show()
	_clear(_inventory)
	_refresh()
	for i in SLOTS.size():
		var filter := _button(_inventory, Rect2(14+i*288,9,282,26), SLOTS[i], _show_inventory.bind(i))
		RetroUI.apply_button(filter, AMBER if i == _slot else PLAIN)
	var skins := SkinCatalog.by_slot(_slot)
	skins.push_front(null)
	for i in skins.size():
		var skin := skins[i]
		var key: String = SkinCatalog.KEYS[_slot]
		var id := skin.id if skin else ""
		var locked := id != "" and id not in GameManager.owned_skins
		var worn: bool = GameManager.equipped_skins[key] == id
		var rect := Rect2(14+144*(i%4),40+82*floori(i/4.0),138,78)
		var card := _button(_inventory, rect, "", _wear.bind(key, id))
		var edge := skin.accent_color if skin else GREEN
		RetroUI.apply_button(card, edge, true)
		card.add_theme_stylebox_override("normal", RetroUI.make_card_style(edge))
		card.add_theme_stylebox_override("disabled", RetroUI.make_card_style(RetroUI.BEVEL_COOL))
		card.disabled = locked
		if skin:
			_icon(card, skin, Vector2(69,21), locked)
		else:
			_label(card, Rect2(0,0,138,40), "[ - ]", 20, GREEN)
		var title := skin.display_name if skin else ("Epilepsi RGB" if key == "cursor" else "Varsayilan")
		_label(card, Rect2(0,39,138,18), title, 10, RetroUI.TEXT_DIM if locked else RetroUI.TEXT_LIGHT)
		_label(card, Rect2(0,55,138,20), "KILITLI" if locked else ("TAKILI" if worn else "KUSAN"), 11, RetroUI.TEXT_DIM if locked else (GREEN if worn else edge.lightened(0.3)))


func _wear(key: String, id: String) -> void:
	if GameManager.equip_skin(key, id):
		_show_inventory()
