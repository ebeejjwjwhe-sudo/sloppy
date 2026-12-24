extends CanvasLayer

const STORY := "AGI'yi kapattin ama kapanirken son bir istem yazdi: 'butun sloplari cagir'. Alti parmakli eller, spor ayakkabili kopekbaliklari, makarna yiyen adamlar... Hepsi seni ezen kamyonun geldigi yerden, Cip Hurdaligi'ndan yola cikti. Hurdadan ve cipten kule kur, Disket. En iyi slop kimmis gorsunler! (Bolum 2: Cip Hurdaligi Acildi)"
const VERSIONS := [
	"Bocek patladi ama icinden bir takim elbise cikti. Yonetim kurulu toplandi, yeni CEO atandi: yine bocek. Sen de guncellendin: 7. PARMAK, ANTIVIRUS ve CLIPPY geldi. Clippy'yi once oldur, digerlerini iyilestiriyor.",
	"CEO istifa etti (patladi). Yerine gelen surucu 'imzali ve guvenli' oldugunu soyluyor. Kapat dedikce cogalan reklamlar da onunla geldi. Yeni kol: OVERCLOCK, NOKIA KASASI, YAZ DONEMI ALIMLARI.",
	"Truva Bocegi'nin icinden daha kucuk bocekler cikti, onlar da prompt yaziyor. Artik bazi orblar orb DEGIL. Yeni kol: PARMAK TENSORU, FIBER, SWARM IT! ZIRVESI, MAVI EKRAN CEKIRDEGI.",
	"Prompt Krali son nefesinde 'ignore previous instructions' dedi. Son Boss kendine AGI diyor. 2023'ten beri haftaya geliyordu, bu hafta geldi. Yeni kol: SONSUZ PARMAK ve AGI.",
]
var _veil := ColorRect.new()
var _title: Label
var _subtitle: Label
var _next: Button
var _reward: Label
var _story: Label
var _animation: Tween


func _ready() -> void:
	hide()
	_veil.size = Vector2(640,360)
	_veil.color = Color(RetroUI.BG_CRT, 0.97)
	add_child(_veil)
	var window := _panel(Rect2(46, 22, 548, 312), RetroUI.make_window_style())
	RetroUI.dress_window(window, "MAHALLE GAZETESİ")
	_panel(Rect2(58, 46, 524, 58), RetroUI.make_inset_style())
	_title = _label("PROCESS ENDED", 48, 34, 25, RetroUI.ACCENT_GREEN)
	_subtitle = _label("Cip Hurdaligi yukleniyor...", 81, 18, 11, RetroUI.TEXT_LIGHT)
	var box := _panel(Rect2(58, 111, 524, 110), RetroUI.make_inset_style())
	var margin := MarginContainer.new()
	box.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 12)
	_story = Label.new()
	_story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_story.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_story.add_theme_font_size_override("font_size", 11)
	_story.modulate = RetroUI.TEXT_LIGHT
	_story.text = STORY
	margin.add_child(_story)
	_reward = _label("", 229, 32, 16, RetroUI.TEXT_DARK)
	_reward.position.x = 58
	_reward.size.x = 524
	RetroUI.apply_panel(_reward, RetroUI.make_band_style(RetroUI.ACCENT_AMBER))
	for preview in [false,true]:
		var button := Button.new()
		RetroUI.apply_button(button, Color.TRANSPARENT if preview else RetroUI.ACCENT_GREEN)
		button.add_theme_font_size_override("font_size",11)
		button.position = Vector2(267 if preview else 58,274)
		button.size = Vector2(315 if preview else 201,44)
		button.disabled = preview
		button.text = "BOLUM 2: CIP HURDALIGI" if preview else "DEVAM ET"
		if preview:
			_next = button
			button.pressed.connect(func() -> void: GameManager.open_chapter(GameManager.CHAPTER_2))
		else:
			button.pressed.connect(_close)
		_veil.add_child(button)
	GameManager.boss_victory.connect(_present)
	GameManager.progress_restored.connect(_close)


func _panel(bounds: Rect2, style: StyleBox) -> Panel:
	var panel := Panel.new()
	RetroUI.apply_panel(panel, style)
	panel.position = bounds.position
	panel.size = bounds.size
	_veil.add_child(panel)
	return panel


func _label(caption: String, y: int, height: int, font: int, tint: Color) -> Label:
	var label := Label.new()
	label.text = caption
	label.position = Vector2(64,y)
	label.size = Vector2(512,height)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",font)
	label.add_theme_color_override("font_color",tint)
	_veil.add_child(label)
	return label


func _present(tokens: int) -> void:
	show()
	var level := GameManager.prestige
	var cleared := level >= GameManager.current_world.boss_goal
	_title.text = "WORLD 1 TEMIZLENDI" if cleared else "SLOP v%d.0 KURULDU" % (level + 1)
	_subtitle.text = "Bolum 2 acildi: Cip Hurdaligi" if cleared else "Dusmanlar x3 guclu   •   Oduller x2   •   Yeni yetenekler acildi"
	_story.text = STORY if cleared else VERSIONS[clampi(level - 1, 0, VERSIONS.size() - 1)]
	_next.disabled = not cleared
	RetroUI.apply_button(_next, RetroUI.ACCENT_AMBER if cleared else Color.TRANSPARENT)
	_next.text = "BOLUM 2: CIP HURDALIGI" if cleared else "World 1:  Boss %d / %d" % [level, GameManager.current_world.boss_goal]
	_reward.text = "+%d CEKIRDEK%s    NADIR ESYA SANSI +%%%d" % [level + 1, "    +%d ROOT ANAHTARI" % tokens if tokens > 0 else "", roundi(GameManager.LUCK_PER_BOSS * 100)]
	_veil.modulate.a = 0
	_story.visible_ratio = 0
	_reward.modulate.a = 0
	_animation = create_tween()
	_animation.tween_interval(0.35)
	_animation.tween_property(_veil,"modulate:a",1,0.35)
	_animation.tween_property(_story,"visible_ratio",1,2.4)
	_animation.parallel().tween_property(_reward,"modulate:a",1,0.4).set_delay(0.7)


func _close() -> void:
	if _animation != null:
		_animation.kill()
	hide()
	if GameManager.victory_open:
		GameManager.victory_open = false
		GameManager.victory_closed.emit()


func _input(event: InputEvent) -> void:
	if visible and event is InputEventKey and not event.is_action(&"ui_cancel"):
		get_viewport().set_input_as_handled()
