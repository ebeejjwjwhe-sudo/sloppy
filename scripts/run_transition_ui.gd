extends CanvasLayer
## Turlar arasi gecis. Tur bitince son kare fotograf olup duser, dukkan kepengi iner, yetenek agaci acilir.
## Yeni tur, kepenk inip "cay demleniyor" cubugu dolunca baslar.

const INK := RetroUI.INK_BLACK
const GREEN := RetroUI.ACCENT_GREEN
const RED := RetroUI.ACCENT_RED
const AMBER := RetroUI.ACCENT_AMBER
const STRIPS := 18
const STEEL := Color("8d93a1")
const BLOCKS := 14
## Olurken tiklamaya devam eden oyuncu animasyonu yanlislikla atlamasin.
const SKIP_AFTER := 0.9

var _view := Control.new()
var _heading := Label.new()
var _stats := Label.new()
var _tip := Label.new()
var _shot: Texture2D
var _tween: Tween
var _tint := GREEN
var _clock := 0.0
var _starting := false
var _glitch := 0.0
var _squash := 0.0
var _shrink := 0.0
var _shutter := 0.0
var _load := 0.0


func _ready() -> void:
	hide()
	add_child(_view)
	_view.size = Vector2(640, 360)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_view.draw.connect(_draw_view)
	_label(_heading, 142, 26)
	_label(_stats, 182, 12)
	_label(_tip, 206, 11)
	_stats.modulate = AMBER
	_tip.modulate = RetroUI.TEXT_LIGHT
	GameManager.run_requested.connect(_play_start)
	GameManager.run_started.connect(_on_run_started)
	GameManager.run_ended.connect(_on_run_ended)
	GameManager.victory_closed.connect(_enter_hub)
	GameManager.progress_restored.connect(_enter_hub)
	_enter_hub()


func _label(label: Label, y: float, font_size: int) -> void:
	label.position = Vector2(0, y)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", RetroUI.TITLE_FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_outline_color", INK)
	label.add_theme_constant_override("outline_size", 6)
	_view.add_child(label)
	label.size = Vector2(640, font_size + 12)


func _begin(tint: Color) -> void:
	_cancel()
	_tint = tint
	_clock = 0.0
	_glitch = 0.0
	_squash = 0.0
	_shrink = 0.0
	_shutter = 0.0
	_load = 0.0
	for label: Label in [_heading, _stats, _tip]:
		label.text = ""
		label.visible_ratio = 1.0
	_heading.modulate = tint
	show()
	_tween = create_tween().set_ignore_time_scale(true)


func _cancel() -> void:
	if _tween != null:
		_tween.kill()
	_tween = null
	_shot = null
	_starting = false
	GameManager.run_intro = false
	hide()


# Hub = yetenek agaci. Turlar arasinda baska bir ekran yoktur.
func _enter_hub() -> void:
	_cancel()
	if GameManager.run_state != GameManager.RunState.HUB:
		return
	GameManager.is_skill_tree_open = true
	GameManager.hub_entered.emit()


func _on_run_started() -> void:
	if not _starting:
		_cancel()


func _on_run_ended(summary: Dictionary) -> void:
	# Boss zaferinin kendi ekrani var, ana menuye donus ise hemen olur.
	if GameManager.victory_open:
		return
	if summary.reason == "menu":
		_enter_hub()
		return
	_play_end(summary)


func _play_end(summary: Dictionary) -> void:
	var died: bool = summary.reason == "hp_zero"
	_begin(RED.lightened(0.2) if died else AMBER)
	_shot = _capture()
	_shutter = 1.0
	if died:
		_heading.text = "BOSS SENI YEDI" if summary.boss_reached else "BAGLANTI KOPTU"
	else:
		_heading.text = "DEPO DOLDU" if summary.reason == "storage_full" else "CIKIS YAPILDI"
	_stats.text = "%d sn   |   Boss %%%d   |   +%s   |   +%d XP" % [
		summary.time, floori(100.0 * summary.boss_progress), GameManager.format_bytes(summary.bytes), summary.xp]
	if summary.parry_tip:
		_tip.text = "Ipucu: Deflect.exe (Parry) acmadan Kral'in mermileri acimaz!"
	for label: Label in [_heading, _stats, _tip]:
		label.visible_ratio = 0.0
	_tween.tween_property(self, "_glitch", 1.0, 0.26 if died else 0.08)
	_tween.tween_property(self, "_squash", 1.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_property(self, "_shrink", 1.0, 0.24)
	_tween.tween_property(_heading, "visible_ratio", 1.0, 0.22)
	_tween.tween_property(_stats, "visible_ratio", 1.0, 0.2)
	_tween.tween_property(_tip, "visible_ratio", 1.0, 0.2)
	_tween.tween_interval(1.7 if summary.parry_tip else 0.65)
	_tween.tween_callback(_open_tree)
	_tween.tween_property(self, "_shutter", 0.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_callback(_enter_hub)


func _open_tree() -> void:
	_shot = null
	_clear_text()
	GameManager.is_skill_tree_open = true


func _play_start() -> void:
	if visible:
		return
	_begin(GREEN)
	_starting = true
	_tween.tween_property(self, "_shutter", 1.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_callback(func() -> void: _heading.text = "ÇAY DEMLENİYOR...")
	_tween.tween_property(self, "_load", 1.0, 0.42)
	_tween.tween_callback(_launch)
	_tween.tween_property(self, "_shutter", 0.0, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_callback(_cancel)


func _launch() -> void:
	_clear_text()
	_load = 0.0
	GameManager.start_run()
	# Kepenk acilirken can akmasin.
	GameManager.run_intro = true
	# İlk run: Bittekin imleci yakalayip kendini tanitir.
	var meet := get_parent().get_node_or_null("BittekinMeet")
	if meet != null and meet.due():
		meet.play()


func _clear_text() -> void:
	for label: Label in [_heading, _stats, _tip]:
		label.text = ""


# Son cizilen kare: dusmanlar temizlenmis olsa da kapanan goruntude kalirlar.
func _capture() -> Texture2D:
	if DisplayServer.get_name() == "headless":
		return null
	var image := get_viewport().get_texture().get_image()
	return ImageTexture.create_from_image(image) if image != null and not image.is_empty() else null


func _process(delta: float) -> void:
	if visible:
		_clock += delta
		_view.queue_redraw()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	var key: bool = event is InputEventKey
	var click: bool = event is InputEventMouseButton and event.pressed
	if not key and not click:
		return
	get_viewport().set_input_as_handled()
	if not _starting and _clock >= SKIP_AFTER and event.pressed and not event.is_echo():
		_tween.custom_step(10.0)


func _draw_view() -> void:
	var half := ceilf(180.0 * _shutter)
	if _shutter > 0.0:
		_draw_shutter(half * 2.0)
	if _shot != null and _shrink < 1.0:
		_draw_shot()
	if _load > 0.0:
		for i in BLOCKS:
			_view.draw_rect(Rect2(222 + i * 14, 186, 11, 10), _tint if i < ceili(_load * BLOCKS) else RetroUI.CHIP)


# Yukaridan inen sac kepenk. drop = inen boy.
func _draw_shutter(drop: float) -> void:
	_view.draw_rect(Rect2(0, 0, 640, drop), STEEL)
	var y := fposmod(drop, 15.0) - 15.0
	while y < drop:
		_view.draw_rect(Rect2(0, y, 640, 2), Color(STEEL.lightened(0.3)))
		_view.draw_rect(Rect2(0, y + 9, 640, 4), STEEL.darkened(0.16))
		_view.draw_rect(Rect2(0, y + 13, 640, 2), STEEL.darkened(0.42))
		y += 15.0
	# Sprey boya ve karne.
	var slide := drop - 360.0
	_view.draw_set_transform(Vector2(94, 292 + slide), -0.1)
	_view.draw_string(RetroUI.TITLE_FONT, Vector2.ZERO, "BÖCEK = <3", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(RetroUI.ACCENT_RED, 0.75))
	_view.draw_set_transform(Vector2(520, 66 + slide), 0.08)
	_view.draw_rect(Rect2(-52, -16, 104, 34), Color(INK, 0.4))
	_view.draw_rect(Rect2(-54, -18, 104, 34), RetroUI.PANEL_BEIGE)
	_view.draw_string(RetroUI.TITLE_FONT, Vector2(-54, -4), "ÇAYDAYIM", HORIZONTAL_ALIGNMENT_CENTER, 104, 11, RetroUI.PEN_BLUE)
	_view.draw_string(ThemeDB.fallback_font, Vector2(-54, 9), "5 dk'ya dönerim", HORIZONTAL_ALIGNMENT_CENTER, 104, 9, INK)
	_view.draw_set_transform(Vector2.ZERO)
	_view.draw_rect(Rect2(0, drop - 9, 640, 9), INK)
	_view.draw_rect(Rect2(0, drop - 8, 640, 6), _tint)
	_view.draw_rect(Rect2(296, drop - 14, 48, 6), INK)


# Son kare once titrer, sonra beyaz kenarli fotograf olup donerek duser.
func _draw_shot() -> void:
	if _squash <= 0.0:
		var size := _shot.get_size()
		var part := size.y / STRIPS
		var force := 14.0 * _glitch if SettingsManager.get_value(&"shake") else 0.0
		var tint := Color.WHITE.lerp(_tint, 0.55 * _glitch)
		var beat := int(_clock * 30.0)
		for i in STRIPS:
			var shift := roundf(sin(i * 12.9 + beat * 7.3) * force)
			_view.draw_texture_rect_region(_shot, Rect2(shift, i * 20, 640, 20), Rect2(0, i * part, size.x, part), tint)
		return
	var zoom := lerpf(1.0, 0.42, _squash)
	_view.draw_set_transform(Vector2(320, 180 + 420.0 * _shrink * _shrink), -0.16 * _squash - 0.7 * _shrink, Vector2.ONE * zoom)
	_view.draw_rect(Rect2(-344, -204, 700, 452), Color(INK, 0.5))
	_view.draw_rect(Rect2(-350, -210, 700, 452), RetroUI.STICKER)
	_view.draw_texture_rect(_shot, Rect2(-320, -180, 640, 360), false, _tint.lerp(Color.WHITE, 0.7))
	_view.draw_set_transform(Vector2.ZERO)
