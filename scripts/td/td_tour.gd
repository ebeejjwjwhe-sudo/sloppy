extends "res://scripts/td/td_halis_talk.gd"
## Bariyerden sonraki ilk deftere dönüşte Halis'in turu: Hurda, kartlar, KATALOG'un yeri ve sayfaları, diyar seçimi.
## KATALOG'u oyuncu açar, sayfaları Halis çevirir. Metin td_lines.gd'deki "halis_lobi" konusudur.
## KATALOG oyunu durdurduğu için bu katman duraklamada da işler.

var _book: CanvasLayer


func _ready() -> void:
	super()
	process_mode = Node.PROCESS_MODE_ALWAYS


func play(id: String, again := false) -> void:
	_tree = game.get_node("Tree")
	_book = game.get_node("TdIndexUI")
	begin(Talk.TOPICS[id].lines)
	_book.guided = true
	topic = id
	cut_short = true
	watching = again
	_goal = Rect2()
	_spot = Rect2()
	_x = LEFT
	_feet = GROUND
	_enter = 0.0
	_nudge = 0
	AudioManager.play_case_knock(4)
	_step()


func _finale() -> void:
	cut_short = false
	skip()


func _clean() -> void:
	super()
	if is_instance_valid(_book):
		_book.close()
		_book.guided = false


func _on_line() -> void:
	if _act.begins_with("sayfa"):
		_book.open()
		_book.show_tab(int(_act))
	elif _act == "kapat":
		_book.close()
	super()


func _target(id: String) -> Rect2:
	var spot: Control = null
	match id:
		"hurda": spot = _tree._balance
		"kart": spot = _tree._cards[_tree._root.id]
		"katalog": spot = _tree._index
		"diyar": spot = _tree._board_name
		"sinema": spot = _tree._cinema
		"basla": spot = _tree._start_button
	if id.begins_with("sayfa"):
		spot = _book._tabs[int(id)]
	if spot == null or not spot.is_visible_in_tree():
		return Rect2()
	return spot.get_global_rect().intersection(SCREEN)


# KATALOG'da sağda durur, anlattığı liste soldadır.
func _place_hero() -> void:
	super()
	if _aim.begins_with("sayfa"):
		_x = RIGHT


# Sayfa anlatılırken kutu altta durur, listenin başı görünür kalsın.
func _layout() -> Vector2:
	return Vector2(156.0 if _x < 320.0 else 146.0, 234.0) if _aim.begins_with("sayfa") else super()


func _tick(delta: float) -> void:
	if _waiting == "press" and _book.visible:
		_step()
		return
	var now := _target(_aim)
	if now != _goal:
		_goal = now
		_panel.position = _layout()
	_view.hole = _goal if _waiting == "press" else Rect2()
	_follow(delta)


# Sayfa gösterilirken KATALOG okunur kalsın.
func _shade_tint() -> Color:
	var tint := super()
	return Color(tint, tint.a * 0.45) if _aim.begins_with("sayfa") else tint


# KATALOG açıkken oyun duruktur, o yüzden kendi tuşlarına duraklamada da bakar.
func _input(event: InputEvent) -> void:
	if not active or not event is InputEventKey or event.keycode in [KEY_F1, KEY_F2]:
		return
	get_viewport().set_input_as_handled()
	if not event.pressed or event.echo:
		return
	if event.is_action(&"ui_cancel") or event.is_action(&"pause"):
		skip()
	elif event.keycode in [KEY_SPACE, KEY_ENTER] or event.is_action(&"start"):
		advance()
