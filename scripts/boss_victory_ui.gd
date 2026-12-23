extends CanvasLayer

const PixelUI := preload("res://scripts/pixel_ui.gd")
const STORY := "Kral'i haritadan sildin ama olmeden once son nefesiyle prizdeki tum akrabalarini mahalle grubundan yardima cagirdi. Monitoru kemirmekten vazgecen bocek surusu simdi dogrudan kasanin icine daliyor; hurda fanlari ve elektrik botlarini anakart yollarina kule diye dizme vakti! (Bolum 2: Anakart Savunmasi Acildi)"
var _veil := ColorRect.new()
var _reward: Label
var _story: Label
var _animation: Tween


func _ready() -> void:
	hide()
	_veil.size = Vector2(640,360)
	_veil.color = Color("070916f7")
	add_child(_veil)
	_label("PROCESS ENDED", 29, 40, 27, Color("ffce69"))
	_label("Anakart Savunmasi yukleniyor...", 70, 22, 13, Color("70ebdd"))
	var box := Panel.new()
	box.position = Vector2(58, 108)
	box.size = Vector2(524, 108)
	box.add_theme_stylebox_override("panel", PixelUI.frame(Color("14192c"), Color("7b5060")))
	_veil.add_child(box)
	var margin := MarginContainer.new()
	box.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 12)
	_story = Label.new()
	_story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_story.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_story.add_theme_font_size_override("font_size", 10)
	_story.modulate = Color("e1e9ff")
	_story.text = STORY
	margin.add_child(_story)
	_reward = _label("", 225, 32, 16, Color.GOLD)
	for preview in [false,true]:
		var button := Button.new()
		PixelUI.button(button, Color("56d4ba"))
		button.add_theme_font_size_override("font_size",11)
		button.position = Vector2(273 if preview else 64,277)
		button.size = Vector2(303 if preview else 197,37)
		button.disabled = preview
		button.text = "BOLUM 2: ANAKART SAVUNMASI (Yakinda)" if preview else "1. BOLUMDE DEVAM ET"
		if not preview:
			button.pressed.connect(_close)
		_veil.add_child(button)
	GameManager.boss_victory.connect(_present)
	GameManager.progress_restored.connect(_close)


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
	_reward.text = "+%d ROOT ANAHTARI (Toplam: %d)" % [tokens, GameManager.boss_tokens]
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
