extends CanvasLayer

const INK := RetroUI.TEXT_DARK
const MUTED := RetroUI.TEXT_DIM
const GOLD := RetroUI.ACCENT_AMBER
const HINT := "Ne ise yaradigini gormek icin bir kaydin uzerine gel. Her Boss nadir esya sansini artirir."
const COLUMNS := 8
const CELL := Vector2(76, 50)
const Art := preload("res://scripts/pixel_art.gd")
const AlbumPage := preload("res://scripts/melez_album_ui.gd")
const ALBUM_HINT := "Her ayrı ucube kalıcı Byte verir. Aynı şeyin iki yarısı ORİJİNAL eserdir ve büyük ikramiye öder."

var _panel := Panel.new()
var _summary: Label
var _flavor: Label
var _cards: Array[Panel] = []
var _flip := Button.new()
var _album := AlbumPage.new()
var _bar: Control


func _ready() -> void:
	var back := TextureRect.new()
	back.texture = RetroUI.cloth_texture(GameManager.current_world)
	back.stretch_mode = TextureRect.STRETCH_TILE
	back.size = Vector2(640, 360)
	add_child(back)
	_bar = RetroUI.dress_window(_panel, "ÇIKARTMA ALBÜMÜ", true)
	RetroUI.close_button(_bar).pressed.connect(_close)
	_panel.size = Vector2(640, 360) - Vector2(6, 6)
	_panel.position = Vector2(2, 2)
	add_child(_panel)
	_inset(Rect2(148, 21, 338, 24))
	_summary = _label(_panel, Rect2(150, 21, 334, 24), 10, RetroUI.ACCENT_GREEN)
	_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_inset(Rect2(13, 304, 608, 42))
	_flavor = _label(_panel, Rect2(19, 304, 596, 42), 11, MUTED)
	_flavor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	RetroUI.apply_button(_flip, GOLD)
	_flip.add_theme_font_size_override("font_size", 9)
	_flip.position = Vector2(13, 21)
	_flip.size = Vector2(131, 24)
	_flip.pressed.connect(_turn_page)
	_panel.add_child(_flip)
	_album.position = Vector2(13, 50)
	_album.size = Vector2(608, 250)
	_album.inspected.connect(_on_inspected)
	_panel.add_child(_album)
	GameManager.slopdex_panel_changed.connect(_set_open)
	GameManager.slopdex_changed.connect(_refresh)
	GameManager.upgrades_changed.connect(_refresh)
	_set_open(GameManager.is_slopdex_open)


# Kapaninca yetenek agacina donulur.
func _close() -> void:
	GameManager.is_skill_tree_open = true


func _exit_tree() -> void:
	GameManager.is_slopdex_open = false


func _set_open(open: bool) -> void:
	if visible != open:
		AudioManager.play_ui(&"page" if open else &"close")
	visible = open
	if open:
		_refresh()


func _turn_page() -> void:
	GameManager.album_page = 1 - GameManager.album_page
	AudioManager.play_ui(&"page")
	_refresh()


func _on_inspected(text: String, tint: Color) -> void:
	_flavor.text = _album_hint() if text.is_empty() else text
	_flavor.modulate = tint


func _album_hint() -> String:
	var gift := MelezCatalog.next_gift(GameManager.melez_found.size())
	return ALBUM_HINT if gift.is_empty() else "SIRADAKİ ÖDÜL: %d ucubede   >   %s" % [gift[0], gift[3]]


func _refresh() -> void:
	if not visible:
		return
	# Açılmamış sayfanın adı bile geçmez.
	var both := GameManager.is_slopdex_unlocked() and not GameManager.melez_found.is_empty()
	if not both:
		GameManager.album_page = 0 if GameManager.is_slopdex_unlocked() else 1
	_flip.visible = both
	var freaks := GameManager.album_page == 1
	_album.visible = freaks
	_flip.text = "< ÇIKARTMALAR" if freaks else "UCUBELER %d >" % GameManager.melez_found.size()
	RetroUI.set_title(_bar, "UCUBE ALBÜMÜ" if freaks else "ÇIKARTMA ALBÜMÜ")
	if freaks:
		for card in _cards:
			card.queue_free()
		_cards.clear()
		_summary.text = "UCUBE %d/%d     |     Albümün Byte payı +%%%.1f" % [GameManager.melez_found.size(), MelezCatalog.total(), 100.0 * GameManager.melez_bonus()]
		_album.refresh()
		_on_inspected("", MUTED)
		return
	var total := GameManager.slopdex_entries.size()
	_summary.text = "SLOPDEX %d/%d   |   Byte x%.2f   |   Hasar x%.2f   |   Şans x%.2f" % [
		GameManager.discovered_slopdex.size(), total, GameManager.byte_multiplier, GameManager.damage_multiplier, GameManager.slop_luck]
	for card in _cards:
		card.queue_free()
	_cards.clear()
	_clear_hover()
	for i in total:
		_add_card(GameManager.slopdex_entries[total - 1 - i], i)


func _add_card(entry: SlopdexEntryData, i: int) -> void:
	var count: int = GameManager.discovered_slopdex.get(entry.id, 0)
	var hidden := count == 0
	var card := Panel.new()
	card.position = Vector2(13, 50) + Vector2(i % COLUMNS, i / COLUMNS) * CELL
	card.size = CELL - Vector2(3, 3)
	RetroUI.apply_panel(card, RetroUI.make_group_style() if hidden else RetroUI.make_sticker_style(entry.rarity_color))
	card.mouse_entered.connect(_inspect.bind(entry, hidden))
	card.mouse_exited.connect(_clear_hover)
	_panel.add_child(card)
	_cards.append(card)
	var icon := TextureRect.new()
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var plain := Art.texture(entry.icon_path)
	icon.texture = plain if hidden else RetroUI.sticker_texture(plain)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	# Eski ikonlar 24, yeniler 16 piksel: ikisi de tam kat buyur.
	icon.size = icon.texture.get_size() * (1.0 if plain.get_width() == 24 else 2.0)
	icon.position = Vector2(36.5, 18) - icon.size * 0.5
	card.add_child(icon)
	var caption := entry.entry_name
	if hidden:
		icon.modulate = Color(0.1, 0.06, 0.03, 0.42)
		caption = "???"
		var mark := _label(card, Rect2(0, 4, 73, 28), 15, RetroUI.STICKER)
		mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mark.text = "?"
	else:
		var badge := _label(card, Rect2(37, 3, 32, 10), 8, RetroUI.PEN_RED)
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		badge.text = "x%d" % count
	var title := _label(card, Rect2(3, 33, 67, 11), 7, RetroUI.PENCIL if hidden else INK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title.text = caption
	title.size = Vector2(67, 11)
	if not hidden:
		card.mouse_entered.connect(_peel.bind(card, icon, true))
		card.mouse_exited.connect(_peel.bind(card, icon, false))
	card.gui_input.connect(_tap.bind(card, icon, entry, hidden))


# İmleç gelince çıkartma sayfadan hafifçe kalkar.
func _peel(card: Panel, icon: TextureRect, up: bool) -> void:
	icon.pivot_offset = icon.size * 0.5
	card.z_index = 1 if up else 0
	var tween := card.create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(icon, "scale", Vector2.ONE * (1.25 if up else 1.0), 0.16)
	tween.tween_property(icon, "rotation", 0.14 if up else 0.0, 0.16)


# Kayda basinca cikartma ziplar, bulunmamis kayit basini sallar.
func _tap(event: InputEvent, card: Panel, icon: TextureRect, entry: SlopdexEntryData, hidden: bool) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	AudioManager.play_ui(&"locked" if hidden else &"sticker")
	icon.pivot_offset = icon.size * 0.5
	var tween := card.create_tween()
	if hidden:
		for angle: float in [0.2, -0.2, 0.1, 0.0]:
			tween.tween_property(icon, "rotation", angle, 0.05)
		return
	UiFeel.sparkle(card, Vector2(36.5, 18), entry.rarity_color)
	tween.tween_property(icon, "scale", Vector2.ONE * 1.25, 0.35).from(Vector2.ONE * 1.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _inspect(entry: SlopdexEntryData, hidden: bool) -> void:
	_flavor.modulate = entry.rarity_color.lightened(0.35)
	if hidden:
		_flavor.text = "SECRET  -  Boyle bir kayit yok. Bakma." if entry.rarity_tier == "Secret" else "%s  -  Henuz bulunmadi. Orb kirdikca 1/%d sansla duser." % [entry.rarity_tier.to_upper(), maxi(1, roundi(entry.drop_odds / GameManager.slop_luck))]
		return
	_flavor.text = "%s  -  %s\n%s" % [entry.entry_name, entry.power_text, entry.flavor_text]


func _clear_hover() -> void:
	_flavor.text = HINT
	_flavor.modulate = MUTED


func _label(parent: Control, bounds: Rect2, font_size: int, tint: Color) -> Label:
	var label := Label.new()
	label.position = bounds.position
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.modulate = tint
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	label.size = bounds.size
	return label


func _inset(bounds: Rect2) -> void:
	var rect := Panel.new()
	rect.position = bounds.position
	rect.size = bounds.size
	RetroUI.apply_panel(rect, RetroUI.make_inset_style())
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(rect)
