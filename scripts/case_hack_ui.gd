extends CanvasLayer
## Kusturmatik penceresi: imleç kusan kasa, açılış gösterisi (case_hack_show.gd) ve bedava kozmetiklerin gardırobu.

const Art := preload("res://scripts/pixel_art.gd")
const Show := preload("res://scripts/case_hack_show.gd")
const GREEN := RetroUI.ACCENT_GREEN
const AMBER := RetroUI.ACCENT_AMBER
const PLAIN := Color.TRANSPARENT
## Envanter kartı ve aralığı; kartlar aşağı doğru uzar, tekerlekle ya da çubukla kayar.
const CARD := Vector2(143, 96)
const BACK_CARD := Vector2(143, 110)
## Arkaplan sekmesi SkinData.Slot'un ardından gelir; şeritte ilk sıradadır.
const BACKDROPS := 7
const GAP := Vector2(6, 6)
const NAGS := ["ac beni", "tozumu al", "anahtar?", "dokunma", "hapsuu", "icim disim imlec"]

var _shell := Panel.new()
var _case := Control.new()
var _inventory := Control.new()
var _kasa := Control.new()
var _show := Show.new()
var _verdict := Control.new()
var _close_button: Button
var _tab: Button
var _bag: Button
var _quick: Button
var _keys: Label
var _status: Label
var _counts: Label
var _odds: Label
var _pity: Label
var _description: Label
var _hack: Button
var _won: SkinData
var _title: Label
var _kind: Label
var _story: Label
var _equip: Button
var _again: Button
var _slot := BACKDROPS
var _bar: Control
var _note: Label
var _shuffle: Button
var _scroll := ScrollContainer.new()
var _shelf := Control.new()
var _filters: Array[Button] = []
## Ekrandaki açık kozmetiklerin simgeleri: [TextureRect, SkinData].
var _live: Array[Array] = []
var _beat := -1
var _clock := 0.0
var _poke := 0.0
var _nag := ""
## Az once takilan kart: parlayarak yerine oturur.
var _fresh := ""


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
	_place(veil, _shell, Rect2(3,3,632,352))
	_bar = RetroUI.dress_window(_shell, "KUSTURMATIK", true)
	_close_button = RetroUI.close_button(_bar)
	_close_button.pressed.connect(close)
	_tab = _button(_shell, Rect2(8,20,110,23), "KUSTURMATIK", _show_case)
	_bag = _button(_shell, Rect2(124,20,150,23), "", _show_inventory)
	_keys = _label(_shell, Rect2(282,20,180,23), "", 11, Color.WHITE)
	_keys.add_theme_color_override("font_color", AMBER)
	RetroUI.apply_panel(_keys, RetroUI.make_inset_style())
	_quick = _button(_shell, Rect2(470,20,154,23), "", _toggle_quick)
	_note = _label(_shell, Rect2(282,20,180,23), "Hepsi beleş. Tıkla, giy.", 10, RetroUI.TEXT_DARK)
	_shuffle = _button(_shell, Rect2(470,20,154,23), "", _toggle_shuffle)
	_shuffle.add_theme_font_size_override("font_size", 9)
	var screen := Panel.new()
	RetroUI.apply_panel(screen, RetroUI.make_inset_style())
	_place(_shell, screen, Rect2(8,47,616,298))
	_place(_shell, _case, Rect2(16,50,600,294))
	_place(_shell, _inventory, Rect2(0,42,632,308))
	_build_inventory()
	_status = _label(_case, Rect2(0,9,600,23), "> kustur tozlu_kasa.exe /zorla", 14, GREEN)
	_kasa.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_place(_case, _kasa, Rect2(222,40,156,144))
	_kasa.mouse_filter = Control.MOUSE_FILTER_STOP
	_kasa.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_kasa.draw.connect(_draw_kasa)
	_kasa.gui_input.connect(_poke_kasa)
	_counts = _label(_case, Rect2(24,42,190,138), "", 10)
	_odds = _label(_case, Rect2(386,42,190,138), "", 10)
	_pity = _label(_case, Rect2(0,192,600,18), "", 11, RetroUI.TEXT_DIM)
	_description = _label(_case, Rect2(0,210,600,19), "", 11)
	_hack = _button(_case, Rect2(165,238,270,40), "", _open)
	RetroUI.apply_button(_hack, GREEN)
	_place(veil, _show, Rect2(0,0,640,360))
	_show.finished.connect(_present)
	_place(veil, _verdict, Rect2(0,0,640,360))
	_title = _label(_verdict, Rect2(20,214,600,24), "", 18)
	_kind = _label(_verdict, Rect2(170,238,300,16), "", 10, RetroUI.TEXT_DIM)
	_story = _label(_verdict, Rect2(150,254,340,18), "", 11)
	_equip = _button(_verdict, Rect2(130,290,120,36), "KUSAN", _wear_winner)
	_again = _button(_verdict, Rect2(258,290,140,36), "BIR DAHA", _open)
	_button(_verdict, Rect2(406,290,104,36), "TAMAM", _show_case)
	_verdict.hide()
	GameManager.case_requested.connect(_toggle)
	GameManager.wardrobe_requested.connect(_open_wardrobe)
	visibility_changed.connect(func() -> void:
		GameManager.is_case_open = visible
		AudioManager.play_ui(&"open" if visible else &"close")
	)
	GameManager.progress_restored.connect(close)


func _build_inventory() -> void:
	for i in SkinCatalog.TABS.size() + 1:
		var filter := _button(_inventory, Rect2(14, 9, 74, 24), "ARKAPLAN" if i == BACKDROPS else SkinCatalog.TABS[i], _show_inventory.bind(i))
		filter.add_theme_font_size_override("font_size", 8)
		_filters.append(filter)
	_place(_inventory, _scroll, Rect2(13, 37, 606, 262))
	_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	RetroUI.apply_scroll(_scroll.get_v_scroll_bar())
	_shelf.mouse_filter = Control.MOUSE_FILTER_PASS
	_scroll.add_child(_shelf)


func _toggle() -> void:
	if visible:
		close()
	elif not GameManager.is_case_unlocked():
		# İlk Boss'tan önce yalnız bedava gardırop açıktır.
		_open_wardrobe()
	elif _may_open():
		show()
		_show_case()


func _may_open() -> bool:
	return GameManager.is_wardrobe_unlocked() and GameManager.is_skill_tree_open and not GameManager.reveal_open and not GameManager.victory_open and not GameManager.is_admin_open


func _open_wardrobe() -> void:
	if not visible and _may_open():
		show()
		_show_inventory()


func close() -> void:
	_show.stop()
	_verdict.hide()
	hide()


func _exit_tree() -> void:
	GameManager.cursor_hijacked = false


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
				_show.skip()
	elif visible and _show.playing and event is InputEventMouseButton:
		# İmleç hacklenmişken tıklama yalnızca gösteriyi atlar.
		get_viewport().set_input_as_handled()
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_show.skip()


func _process(delta: float) -> void:
	if visible and _inventory.visible:
		_animate_cards()
	if not visible or not _case.visible or _show.visible:
		return
	_clock += delta
	_poke = maxf(0.0, _poke - delta)
	_kasa.queue_redraw()


# Bekleyen kasa imleci gözüyle izler, dürtülünce söylenir.
func _draw_kasa() -> void:
	var mug := Show.Mug.BLINK if fmod(_clock, 3.4) > 3.25 else Show.Mug.CALM
	var squash := Vector2(1.0 - 0.012 * sin(_clock * 2.4), 1.0 + 0.018 * sin(_clock * 2.4))
	var tilt := 0.0
	if _poke > 1.2:
		mug = Show.Mug.HURT
		var jolt := (_poke - 1.2) / 0.3
		squash = Vector2(1.0 + 0.14 * jolt, 1.0 - 0.14 * jolt)
		tilt = 0.06 * sin(_poke * 60.0) * jolt
	Show.draw_kasa(_kasa, mug, Vector2(78, 76), 1.0, _kasa.get_local_mouse_position(), tilt, squash)
	RetroUI.draw_bubble(_kasa, Vector2(116, 18), _nag if _poke > 0.0 else "")


func _poke_kasa(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_poke = 1.5
		_nag = NAGS.pick_random()
		AudioManager.play_case_knock(randi_range(0, 8))


func _toggle_quick() -> void:
	SettingsManager.set_value(&"quick_case", not SettingsManager.get_value(&"quick_case"))
	SettingsManager.save()
	AudioManager.play_ui(&"on" if SettingsManager.get_value(&"quick_case") else &"off")
	_refresh()


func _refresh() -> void:
	var finished := GameManager.is_case_finished()
	_keys.text = "Root Anahtari: %d" % GameManager.boss_tokens
	_bag.text = "GARDIROP (BELES)"
	# Kusturmatik açılana kadar burada da izi yoktur: ne sekmesi, ne anahtarı, ne imleç rafı.
	var ready_case := GameManager.is_case_unlocked()
	RetroUI.set_title(_bar, "KUSTURMATIK" if _case.visible else "GARDIROP")
	_tab.disabled = not ready_case
	_tab.visible = ready_case
	_bag.position.x = 124.0 if ready_case else 8.0
	_keys.visible = _case.visible
	_quick.visible = _case.visible
	_note.visible = _inventory.visible
	_shuffle.visible = _inventory.visible and _slot == BACKDROPS
	var mixed: bool = SettingsManager.get_value(&"backdrop_shuffle")
	_shuffle.text = "HER TUR DEĞİŞSİN: %s" % ("AÇIK" if mixed else "KAPALI")
	RetroUI.apply_button(_shuffle, AMBER if mixed else PLAIN)
	var x := 14.0
	for i: int in [BACKDROPS, 0, 1, 2, 3, 4, 5, 6]:
		_filters[i].visible = i != SkinData.Slot.CURSOR or ready_case
		if _filters[i].visible:
			_filters[i].position.x = x
			x += 76.0
	_quick.text = "Hizli Ac: " + ("ON" if SettingsManager.get_value(&"quick_case") else "OFF")
	RetroUI.apply_button(_tab, AMBER if _case.visible else PLAIN)
	RetroUI.apply_button(_bag, AMBER if _inventory.visible else PLAIN)
	var prizes := SkinCatalog.prizes()
	var shelves := PackedStringArray(["IMLECLER  %d/%d" % [GameManager.owned_skins.size(), prizes.size()], ""])
	for tier in SkinCatalog.NAMES.size():
		var items := prizes.filter(func(skin: SkinData) -> bool: return skin.rarity == tier)
		shelves.append("%s  %d/%d" % [SkinCatalog.NAMES[tier], items.filter(GameManager.owns_skin).size(), items.size()])
	_counts.text = "\n".join(shelves)
	var odds := GameManager.get_live_case_odds()
	var parts := PackedStringArray(["ORANLAR", ""])
	for tier in 4:
		parts.append("%s  %%%s" % [SkinCatalog.NAMES[tier], String.num(odds[tier], 2)])
	_odds.text = "\n".join(parts)
	_pity.text = "Garanti: Beta %d/6   •   0-Day %d/12" % [GameManager.since_epic, GameManager.since_legendary]
	if odds[3] == 0:
		_pity.text = "Garanti: Beta %d/6   •   0-Day tamamlandi" % GameManager.since_epic
	if odds[2] + odds[3] == 0:
		_pity.text = "Beta ve 0-Day havuzu tamamlandi."
	_hack.text = "BUTUN IMLECLER SENDE!" if finished else "KUSTUR.EXE (1 ANAHTAR)"
	_hack.disabled = finished or GameManager.boss_tokens < 1 or _show.playing
	_again.text = "BIR DAHA (%d)" % GameManager.boss_tokens
	_again.disabled = _hack.disabled
	if _won != null:
		_equip.disabled = GameManager.equipped_skins[_won.key] == _won.id
		_equip.text = "TAKILI" if _equip.disabled else "KUSAN"


func _clear(parent: Control) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()


func _icon(parent: Control, skin: SkinData, center: Vector2, locked := false) -> void:
	var icon := TextureRect.new()
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.texture = SkinCatalog.portrait(skin)
	if not locked:
		_live.append([icon, skin])
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var extent := Vector2(76, 50)
	match skin.slot:
		SkinData.Slot.CURSOR:
			extent = Vector2(48, 48)
		SkinData.Slot.POWER_STRIP:
			extent = Vector2(96, 48)
	if locked:
		icon.modulate = RetroUI.BEVEL_COOL
	_place(parent, icon, Rect2(center - extent / 2, extent))


func _show_case() -> void:
	_show.stop()
	_verdict.hide()
	_shell.show()
	_inventory.hide()
	_case.show()
	_won = null
	_status.text = "> kustur tozlu_kasa.exe /zorla"
	_status.modulate = GREEN
	_description.text = "Ilk %d Boss %d'er anahtar verir. Imlec disindaki her sey gardiropta beles." % [GameManager.key_bosses(), GameManager.keys_per_boss()]
	_refresh()


func _open() -> void:
	if _show.playing:
		return
	var won := GameManager.open_tozlu_kasa()
	if won == null:
		_show_case()
		_status.text = "Kayit yapilamadi. Anahtar harcanmadi."
		return
	_won = won
	_verdict.hide()
	_shell.hide()
	_show.play(won, get_viewport().get_mouse_position())
	if SettingsManager.get_value(&"quick_case"):
		_show.skip(true)


func _present() -> void:
	_title.text = _won.display_name.to_upper()
	var wearer: String = SkinCatalog.TARGETS.get(_won.key, "")
	_kind.text = "%s%s   •   surum: %s" % [SkinCatalog.KINDS[_won.slot], "" if wearer.is_empty() else " (%s)" % wearer, SkinCatalog.NAMES[_won.rarity]]
	_story.text = _won.desc
	_verdict.show()
	_refresh()


func _wear_winner() -> void:
	if GameManager.equip_skin(_won.key, _won.id):
		AudioManager.play_ui(&"equip")
		UiFeel.sparkle(_equip, _equip.size * 0.5, _won.accent_color, 70.0)
	_refresh()


func _show_inventory(slot := -1) -> void:
	if slot >= 0:
		_slot = slot
		_scroll.scroll_vertical = 0
	elif _slot == SkinData.Slot.CURSOR and not GameManager.is_case_unlocked():
		_slot = BACKDROPS
	_case.hide()
	_inventory.show()
	_clear(_shelf)
	_live.clear()
	_refresh()
	for i in _filters.size():
		RetroUI.apply_button(_filters[i], AMBER if i == _slot else PLAIN)
	if _slot == BACKDROPS:
		var list := Backdrop.choices(1)
		for i in list.size():
			_backdrop_card(list[i], Rect2(Vector2(1, 1) + (BACK_CARD + GAP) * Vector2(i % 4, floori(i / 4.0)), BACK_CARD))
		_shelf.custom_minimum_size = Vector2(0, ceili(list.size() / 4.0) * (BACK_CARD.y + GAP.y))
		return
	var skins := SkinCatalog.by_slot(_slot)
	# Karakter skinlerinde varsayılan kart yok: takılı karta basınca çıkar.
	if _slot not in [SkinData.Slot.BOT, SkinData.Slot.ENEMY]:
		skins.push_front(null)
	for i in skins.size():
		_card(skins[i], Rect2(Vector2(1, 1) + (CARD + GAP) * Vector2(i % 4, floori(i / 4.0)), CARD))
	_shelf.custom_minimum_size = Vector2(0, ceili(skins.size() / 4.0) * (CARD.y + GAP.y))


# Takılı arkaplan ve imlecin altındaki oynar, öbürleri durgun resimdir.
func _backdrop_card(id: String, rect: Rect2) -> void:
	var worn := Backdrop.picked(1) == id
	var card := _button(_shelf, rect, "", _pick_backdrop.bind(id))
	RetroUI.apply_button(card, GREEN, true)
	card.add_theme_stylebox_override("normal", RetroUI.make_card_style(GREEN if worn else AMBER, 0.4 if worn else 0.14))
	var view := Backdrop.thumb(card, Rect2(4, 4, 135, 76), id)
	view.frozen = not worn
	card.mouse_entered.connect(func() -> void: view.frozen = false)
	card.mouse_exited.connect(func() -> void: view.frozen = not worn)
	_label(card, Rect2(0, 80, rect.size.x, 15), Backdrop.TITLES[id], 9)
	_label(card, Rect2(0, 93, rect.size.x, 14), "TAKILI" if worn else "KUSAN", 9, GREEN if worn else AMBER)
	if worn and _fresh == id:
		UiFeel.sparkle(card, Vector2(rect.size.x * 0.5, 42), GREEN)
		RetroUI.pop_label(card, 1.06)


func _pick_backdrop(id: String) -> void:
	SettingsManager.set_value(Backdrop.key(1), id)
	SettingsManager.save()
	AudioManager.play_ui(&"equip")
	_fresh = id
	_show_inventory()
	_fresh = ""


func _toggle_shuffle() -> void:
	var on: bool = not SettingsManager.get_value(&"backdrop_shuffle")
	SettingsManager.set_value(&"backdrop_shuffle", on)
	SettingsManager.save()
	AudioManager.play_ui(&"on" if on else &"off")
	_refresh()


func _animate_cards() -> void:
	if _beat == SkinCatalog.beat():
		return
	_beat = SkinCatalog.beat()
	for item in _live:
		(item[0] as TextureRect).texture = SkinCatalog.portrait(item[1], _beat)


func _card(skin: SkinData, rect: Rect2) -> void:
	var key: String = skin.key if skin else SkinCatalog.SLOT_KEYS[_slot]
	var id := skin.id if skin else ""
	var locked := skin != null and not GameManager.owns_skin(skin)
	var worn: bool = GameManager.equipped_skins[key] == id
	var removable := worn and skin != null
	var card := _button(_shelf, rect, "", _wear.bind(key, "" if removable else id))
	var edge := skin.accent_color if skin else GREEN
	RetroUI.apply_button(card, edge, true)
	card.add_theme_stylebox_override("normal", RetroUI.make_card_style(edge, 0.4 if worn else 0.14))
	card.add_theme_stylebox_override("disabled", RetroUI.make_card_style(RetroUI.BEVEL_COOL))
	card.disabled = locked
	if skin:
		card.tooltip_text = "" if locked else skin.desc
		_icon(card, skin, Vector2(CARD.x * 0.5, 31), locked)
	else:
		_label(card, Rect2(0,0,CARD.x,54), "[ - ]", 20, GREEN)
	if worn and _fresh == key:
		UiFeel.sparkle(card, Vector2(CARD.x * 0.5, 29), edge.lightened(0.3))
		RetroUI.pop_label(card, 1.09)
	var title := skin.display_name if skin else ({"cursor": "Epilepsi RGB", "power_strip": "Varsayilan"}.get(key, "Aksesuarsiz") as String)
	_label(card, Rect2(0,59,CARD.x,16), title, 9, RetroUI.TEXT_DIM if locked else RetroUI.TEXT_LIGHT)
	var state := "KILITLI" if locked else (("TAKILI: CIKAR" if removable else "TAKILI") if worn else "KUSAN")
	if skin and SkinCatalog.TARGETS.has(key):
		state = "%s • %s" % [SkinCatalog.TARGETS[key], "kilitli" if locked else ("CIKAR" if worn else "KUSAN")]
	_label(card, Rect2(0,75,CARD.x,16), state, 9, RetroUI.TEXT_DIM if locked else (GREEN if worn else edge.lightened(0.3)))


func _wear(key: String, id: String) -> void:
	if GameManager.equip_skin(key, id):
		AudioManager.play_ui(&"unequip" if id.is_empty() else &"equip")
		_fresh = key
		_show_inventory()
		_fresh = ""
