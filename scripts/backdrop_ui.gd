extends "res://scripts/menu_ui.gd"
## Arkaplan seçme penceresi (Ayarlar > ARKAPLANLAR) ve oyunu durdurmadan sıradakine geçen tuş.
## Ayarlar menüsü ekler; bu yüzden iki dünyada da vardır. Hepsi bedavadır.

const THUMB := Vector2(93, 52)

var _world := 0
var _cards: Dictionary[String, Button] = {}
var _views: Array[Backdrop] = []
var _hint: Label
var _shuffle: Button
var _toast := CanvasLayer.new()
var _toast_view: Backdrop
var _toast_text: Label
var _fade: Tween


func _ready() -> void:
	layer = 96
	hide()
	var shade := ColorRect.new()
	shade.color = Color(RetroUI.BG_CRT, 0.85)
	_place(shade, Rect2(0, 0, 640, 360))
	var window := _panel(Rect2(8, 10, 624, 340), RetroUI.make_window_style())
	var bar := RetroUI.dress_window(window, "ARKAPLANLAR", true)
	RetroUI.close_button(bar).pressed.connect(close)
	_hint = _label("", Rect2(20, 316, 260, 24), 11, INK, false)
	_button("TAMAM", Rect2(460, 314, 156, 28), close, GREEN)
	_shuffle = _button("", Rect2(290, 314, 162, 28), _toggle_shuffle, PLAIN, 10)
	GameManager.run_started.connect(_new_run)
	_build_toast()


# Örnek yöntemi olmalı: statik bağlantı sahne değişince silinmez, her dönüşte çoğalırdı.
func _new_run() -> void:
	Backdrop.shuffle(1)


func _build_toast() -> void:
	_toast.layer = 94
	_toast.hide()
	add_child(_toast)
	var card := Panel.new()
	RetroUI.apply_panel(card, RetroUI.make_window_style())
	card.position = Vector2(264, 60)
	card.size = Vector2(125, 84)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.add_child(card)
	_toast_view = Backdrop.thumb(card, Rect2(Vector2(16, 8), THUMB))
	_toast_text = Label.new()
	_toast_text.position = Vector2(2, 62)
	_toast_text.size = Vector2(121, 16)
	_toast_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_text.add_theme_font_size_override("font_size", 11)
	_toast_text.modulate = INK
	card.add_child(_toast_text)



# Dünya sahnesi değişince pencere de yeniden kurulur; liste ilk açılışta dolar.
func _fill() -> void:
	var now: int = GameManager.current_world.world_index
	if now == _world:
		return
	_world = now
	for old: Button in _cards.values():
		old.queue_free()
	_cards.clear()
	_views.clear()
	var list := Backdrop.choices(_world)
	for i in list.size():
		# 6 x 4 = 24 kart sığar; daha fazlası için kaydırma gerekir.
		var at := Vector2(15 + i % 6 * 102, 32 + int(i / 6.0) * 70)
		var card := _button("", Rect2(at, Vector2(99, 68)), _pick.bind(list[i]))
		var view := Backdrop.thumb(card, Rect2(Vector2(3, 3), THUMB), list[i])
		card.mouse_entered.connect(func() -> void: view.frozen = false)
		card.mouse_exited.connect(func() -> void: view.frozen = true)
		var caption := Label.new()
		caption.text = Backdrop.TITLES[list[i]]
		caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		caption.position = Vector2(0, 53)
		caption.size = Vector2(99, 12)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.add_theme_font_size_override("font_size", 9)
		caption.modulate = INK
		card.add_child(caption)
		_cards[list[i]] = card
		_views.append(view)


func _pick(to: String) -> void:
	SettingsManager.set_value(Backdrop.key(_world), to)
	_sync()


func _toggle_shuffle() -> void:
	var on: bool = not SettingsManager.get_value(&"backdrop_shuffle")
	SettingsManager.set_value(&"backdrop_shuffle", on)
	AudioManager.play_ui(&"on" if on else &"off")
	_sync()


func _sync() -> void:
	var on: bool = SettingsManager.get_value(&"backdrop_shuffle")
	_shuffle.text = "HER TUR DEĞİŞSİN: %s" % ("AÇIK" if on else "KAPALI")
	RetroUI.apply_button(_shuffle, AMBER if on else PLAIN)
	var now := Backdrop.picked(_world)
	for id: String in _cards:
		RetroUI.apply_button(_cards[id], GREEN if id == now else PLAIN)


func open() -> void:
	_fill()
	_sync()
	_hint.text = "Hepsi bedava. Oyunda [%s]: sıradaki." % SettingsManager.key_name(&"backdrop")
	show()
	AudioManager.play_ui(&"open")


func close() -> void:
	if not visible:
		return
	AudioManager.play_ui(&"close")
	hide()
	SettingsManager.save()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _unhandled_input(event: InputEvent) -> void:
	if visible or event.is_echo() or not event.is_action_pressed(&"backdrop") or not is_open_to_player():
		return
	get_viewport().set_input_as_handled()
	_world_next()


## World 1'de arkaplanlar gardıropla birlikte, ilk turdan sonra açılır.
static func is_open_to_player() -> bool:
	return GameManager.current_world.world_index == 2 or GameManager.is_wardrobe_unlocked()


func _world_next() -> void:
	var world: int = GameManager.current_world.world_index
	var list := Backdrop.choices(world)
	var to := list[(list.find(Backdrop.picked(world)) + 1) % list.size()]
	SettingsManager.set_value(Backdrop.key(world), to)
	SettingsManager.save()
	AudioManager.play_ui(&"on")
	_toast_view.show_id(to)
	_toast_text.text = Backdrop.TITLES[to]
	_toast.show()
	if _fade != null:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_interval(1.1)
	_fade.tween_callback(_toast.hide)
