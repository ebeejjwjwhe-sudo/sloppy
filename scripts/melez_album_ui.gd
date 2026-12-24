extends Control
## Ucube Albümü: sütunlar üst yarı, satırlar alt yarı. Yapıştırılan her melez kendi karesine girer ve kalıcı Byte verir.
## Slopdex penceresinin ikinci sayfasıdır; yalnızca oyuncunun gördüğü parçaların satırı ve sütunu çizilir.

signal inspected(text: String, tint: Color)

const CELL := 38.0
const HEAD := 40.0

var _scroll := ScrollContainer.new()
var _sheet := Control.new()
var _parts: Array[String] = []
var _hover := Vector2i(-1, -1)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll.size = size
	RetroUI.apply_scroll(_scroll.get_v_scroll_bar())
	RetroUI.apply_scroll(_scroll.get_h_scroll_bar())
	add_child(_scroll)
	_sheet.mouse_filter = Control.MOUSE_FILTER_PASS
	_sheet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sheet.draw.connect(_draw_sheet)
	_sheet.gui_input.connect(_on_input)
	_sheet.mouse_exited.connect(_point.bind(Vector2i(-1, -1)))
	_scroll.add_child(_sheet)
	refresh()


func refresh() -> void:
	_parts = known_parts()
	_sheet.custom_minimum_size = Vector2.ONE * (HEAD + CELL * _parts.size())
	_sheet.queue_redraw()


## Kırılabilen ya da bir melezde görülmüş kaynaklar.
static func known_parts() -> Array[String]:
	var seen := {}
	for pair: String in GameManager.melez_found:
		for id in pair.split("+"):
			seen[id] = true
	for id in MelezCatalog.pool(GameManager.get_orb_tier()):
		seen[id] = true
	for orb in GameManager.EXTRA_ORBS:
		if GameManager.get_upgrade_level(orb.upgrade_id) > 0:
			seen[orb.art] = true
	var found: Array[String] = []
	for id: String in MelezCatalog.PARTS:
		if seen.has(id):
			found.append(id)
	return found


func _on_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var at: Vector2 = ((event.position - Vector2.ONE * HEAD) / CELL).floor()
		_point(Vector2i(at) if at.x >= 0 and at.y >= 0 and at.x < _parts.size() and at.y < _parts.size() else Vector2i(-1, -1))
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and _hover.x >= 0:
		AudioManager.play_ui(&"sticker" if _count(_hover) > 0 else &"locked")


func _count(at: Vector2i) -> int:
	return GameManager.melez_found.get(MelezCatalog.key(_parts[at.x], _parts[at.y]), 0)


func _point(at: Vector2i) -> void:
	if at == _hover:
		return
	_hover = at
	_sheet.queue_redraw()
	if at.x < 0:
		inspected.emit("", RetroUI.TEXT_DIM)
		return
	var top := _parts[at.x]
	var low := _parts[at.y]
	var count := _count(at)
	if count > 0:
		inspected.emit("%s   /   %s   /   %d kez yapıştırıldı" % [MelezCatalog.title(top, low), MelezCatalog.habit(top, low), count], RetroUI.ACCENT_AMBER if top == low else RetroUI.TEXT_LIGHT)
	else:
		inspected.emit("Henüz yapıştırılmadı.   Üst yarı: %s   +   Alt yarı: %s" % [MelezCatalog.upper(MelezCatalog.PARTS[top][0]), MelezCatalog.upper(MelezCatalog.PARTS[low][0])], RetroUI.TEXT_DIM)


func _draw_sheet() -> void:
	var font := RetroUI.TITLE_FONT
	_sheet.draw_string(font, Vector2(2, 12), "ÜST >", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.PEN_BLUE)
	_sheet.draw_string(font, Vector2(2, 34), "ALT v", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.PEN_GOLD)
	for i in _parts.size():
		var x := HEAD + (i + 0.5) * CELL
		_sheet.draw_set_transform(Vector2(x, 30))
		MelezCatalog.stamp(_sheet, _parts[i], 0, true)
		_sheet.draw_set_transform(Vector2(20, x - 9.0))
		MelezCatalog.stamp(_sheet, _parts[i], 0, false)
	_sheet.draw_set_transform(Vector2.ZERO)
	for row in _parts.size():
		for column in _parts.size():
			var box := Rect2(HEAD + column * CELL, HEAD + row * CELL, CELL - 2.0, CELL - 2.0)
			var count := _count(Vector2i(column, row))
			var own := column == row
			var lit := _hover == Vector2i(column, row)
			_sheet.draw_rect(box, RetroUI.INK_BLACK if lit else Color(RetroUI.PENCIL, 0.35))
			_sheet.draw_rect(box.grow(-1), RetroUI.STICKER if count > 0 else Color(RetroUI.PANEL_BEIGE.darkened(0.12), 1.0))
			if own:
				_sheet.draw_rect(box.grow(-1), Color(RetroUI.ACCENT_AMBER, 0.45 if count > 0 else 0.25))
			if count <= 0:
				_sheet.draw_string(font, box.position + Vector2(0, 24), "?", HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 12, Color(RetroUI.PENCIL, 0.6))
				continue
			_sheet.draw_set_transform(box.get_center() + Vector2(0, 0), 0.06 * sin(column * 3.0 + row))
			var zoom := CastArt.PX * 0.9
			MelezCatalog.stamp(_sheet, _parts[row], 0, false, zoom)
			MelezCatalog.stamp(_sheet, _parts[column], 0, true, zoom)
			_sheet.draw_set_transform(Vector2.ZERO)
