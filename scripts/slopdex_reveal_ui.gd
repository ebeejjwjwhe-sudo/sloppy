extends CanvasLayer
## Turda bulunan YENI kayıtları tur bitince tek tek tanıtır: figür, espri ve ne işe yaradığı.
## Tur sırasında Epic ve üstü bir şey düşerse ortada kısa bir gösteri oynatır.

const Art := preload("res://scripts/pixel_art.gd")
const SHINY := ["Epic", "Mythic", "Secret"]

var _queue: Array[SlopdexEntryData] = []
var _entry: SlopdexEntryData
var _index := 0
var _total := 0
var _clock := 0.0
var _hold := 0.0
var _root := Control.new()
var _panel := Panel.new()
var _bar: Control
var _stage := Panel.new()
var _name := Label.new()
var _flavor := Label.new()
var _power := Label.new()
var _next := Button.new()
var _skip := Button.new()
var _show := Node2D.new()
var _show_entry: SlopdexEntryData
var _show_time := 0.0


func _ready() -> void:
	var veil := ColorRect.new()
	veil.color = Color(0, 0, 0, 0.72)
	veil.size = Vector2(640, 360)
	_root.size = veil.size
	_root.add_child(veil)
	add_child(_root)
	_panel.position = Vector2(150, 38)
	_panel.size = Vector2(340, 284)
	_bar = RetroUI.dress_window(_panel, "ALBÜME YENİ ÇIKARTMA")
	_root.add_child(_panel)
	RetroUI.apply_panel(_stage, RetroUI.make_inset_style())
	_stage.position = Vector2(12, 22)
	_stage.size = Vector2(316, 122)
	_stage.clip_contents = true
	_stage.draw.connect(_draw_stage)
	_stage.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_panel.add_child(_stage)
	_label(_name, 146, 22, 16, RetroUI.TEXT_DARK)
	_label(_flavor, 168, 28, 10, RetroUI.BEVEL_DARK.darkened(0.25))
	_label(_power, 198, 34, 13, RetroUI.TEXT_DARK)
	RetroUI.apply_button(_next, RetroUI.ACCENT_GREEN)
	_next.position = Vector2(80, 240)
	_next.size = Vector2(180, 32)
	_next.focus_mode = Control.FOCUS_NONE
	_next.add_theme_font_size_override("font_size", 13)
	_next.pressed.connect(_advance)
	_panel.add_child(_next)
	RetroUI.apply_button(_skip)
	_skip.position = Vector2(266, 246)
	_skip.size = Vector2(64, 22)
	_skip.text = "TUMUNU GEC"
	_skip.clip_text = true
	_skip.focus_mode = Control.FOCUS_NONE
	_skip.add_theme_font_size_override("font_size", 8)
	_skip.pressed.connect(_close)
	_panel.add_child(_skip)
	_show.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_show.position = Vector2(320, 150)
	_show.draw.connect(_draw_show)
	add_child(_show)
	_root.hide()
	_show.hide()
	GameManager.slopdex_discovered.connect(_on_found)
	GameManager.run_started.connect(_close)
	GameManager.progress_restored.connect(_close)
	GameManager.run_ended.connect(_show.hide.unbind(1))
	GameManager.hub_entered.connect(_open)


func _label(label: Label, y: float, height: float, font_size: int, tint: Color) -> void:
	label.position = Vector2(12, y)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(label)
	label.size = Vector2(316, height)


func _open() -> void:
	_queue.assign(GameManager.run_new_entries)
	GameManager.run_new_entries.clear()
	if _queue.is_empty():
		return
	# En nadir olan sona kalsın.
	_queue.sort_custom(func(a: SlopdexEntryData, b: SlopdexEntryData) -> bool: return a.drop_odds < b.drop_odds)
	_total = _queue.size()
	_index = 0
	_show.hide()
	GameManager.reveal_open = true
	_root.show()
	_advance()


func _close() -> void:
	_queue.clear()
	_root.hide()
	_show.hide()
	GameManager.reveal_open = false


func _advance() -> void:
	if _index > 0 and _hold > 0.0:
		return
	if _queue.is_empty():
		_close()
		return
	_entry = _queue.pop_front()
	_index += 1
	_clock = 0.0
	_hold = 0.35
	RetroUI.tint_title_bar(_bar, _entry.rarity_color.darkened(0.25))
	_name.text = _entry.entry_name
	_flavor.text = "\"%s\"" % _entry.flavor_text
	_power.text = _entry.power_text
	_next.text = ("TAMAM" if _queue.is_empty() else "SIRADAKI") + "   %d/%d" % [_index, _total]
	_skip.visible = _queue.size() >= 2
	AudioManager.play_slopdex(_entry.rarity_tier)
	RetroUI.pop_label(_name, 1.3)


func _input(event: InputEvent) -> void:
	if not _root.visible:
		return
	if event is InputEventKey:
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo and event.keycode in [KEY_SPACE, KEY_ENTER, KEY_ESCAPE] or event.is_action_pressed(&"start"):
			_advance()


func _on_found(entry: SlopdexEntryData, is_new: bool) -> void:
	if entry.rarity_tier not in SHINY or not GameManager.is_gameplay_active() or (not is_new and entry.rarity_tier != "Secret"):
		return
	_show_entry = entry
	_show_time = 0.0
	# Boss dovusunde ortayi kapatmasin.
	_show.position = Vector2(92, 130) if GameManager.boss_active else Vector2(320, 150)
	_show.scale = Vector2.ONE * (0.6 if GameManager.boss_active else 1.0)
	_show.show()
	AudioManager.play_case_legendary() if entry.rarity_tier == "Secret" else AudioManager.play_slopdex(entry.rarity_tier)
	GameManager.request_screen_shake.emit(7.0 if entry.rarity_tier == "Secret" else 3.5, 0.3)


func _process(delta: float) -> void:
	_hold = maxf(0.0, _hold - delta)
	if _root.visible:
		_clock += delta
		_stage.queue_redraw()
	if _show.visible:
		_show_time += delta
		_show.queue_redraw()
		if _show_time > 2.2:
			_show.hide()


func _rays(canvas: CanvasItem, center: Vector2, tint: Color, spin: float, reach: float, alpha: float) -> void:
	for i in 12:
		var a := spin + i * TAU / 12
		canvas.draw_colored_polygon(PackedVector2Array([center, center + Vector2.from_angle(a) * reach, center + Vector2.from_angle(a + 0.24) * reach]), Color(tint, alpha))


func _tint(entry: SlopdexEntryData, time: float) -> Color:
	return Color.from_hsv(fmod(time * 0.5, 1.0), 0.75, 1.0) if entry.rarity_tier == "Secret" else entry.rarity_color


func _draw_stage() -> void:
	if _entry == null:
		return
	var center := Vector2(158, 58)
	var tint := _tint(_entry, _clock)
	_rays(_stage, center, tint, _clock * 0.7, 210, 0.20)
	var pop := 1.0 + 1.4 * pow(maxf(0.0, 1.0 - _clock * 4.5), 2)
	var extent := Vector2.ONE * 72.0 * pop
	var at := center + Vector2(0, 3.0 * sin(_clock * 3.0))
	_stage.draw_circle(center + Vector2(0, 42), 26, Color(0, 0, 0, 0.35))
	_stage.draw_set_transform(at, 0.09 * sin(_clock * 2.2) + maxf(0.0, 0.5 - _clock * 2.0))
	_stage.draw_texture_rect(RetroUI.sticker_texture(Art.texture(_entry.icon_path)), Rect2(-extent * 0.5, extent), false)
	_stage.draw_set_transform(Vector2.ZERO)
	if _clock < 0.18:
		_stage.draw_rect(Rect2(Vector2.ZERO, _stage.size), Color(1, 1, 1, 1.0 - _clock / 0.18))
	_stage.draw_string_outline(ThemeDB.fallback_font, Vector2(0, 115), _entry.rarity_tier.to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 316, 12, 4, RetroUI.INK_BLACK)
	_stage.draw_string(ThemeDB.fallback_font, Vector2(0, 115), _entry.rarity_tier.to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 316, 12, tint)


# Tur durmaz: figür ortada belirir, döner ve kaybolur.
func _draw_show() -> void:
	if _show_entry == null:
		return
	var fade := clampf(minf(_show_time * 6.0, (2.2 - _show_time) * 3.0), 0.0, 1.0)
	var tint := _tint(_show_entry, _show_time)
	_rays(_show, Vector2.ZERO, tint, _show_time * 1.6, 90, 0.26 * fade)
	var turn := cos(minf(_show_time, 0.9) / 0.9 * TAU * 1.5 + PI) * -1.0 if _show_time < 0.9 else 1.0
	_show.draw_set_transform(Vector2(0, -4), 0, Vector2(turn, 1) * (0.6 + 0.4 * fade))
	_show.draw_texture_rect(Art.texture(_show_entry.icon_path), Rect2(-24, -24, 48, 48), false, Color(1, 1, 1, fade))
	_show.draw_set_transform(Vector2.ZERO)
	var line := "%s: %s" % [_show_entry.rarity_tier.to_upper(), _show_entry.entry_name]
	_show.draw_string_outline(ThemeDB.fallback_font, Vector2(-160, 44), line, HORIZONTAL_ALIGNMENT_CENTER, 320, 13, 5, Color(0, 0, 0, fade))
	_show.draw_string(ThemeDB.fallback_font, Vector2(-160, 44), line, HORIZONTAL_ALIGNMENT_CENTER, 320, 13, Color(tint, fade))
