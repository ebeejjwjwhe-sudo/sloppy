extends Node2D

const Art := preload("res://scripts/pixel_art.gd")

class Helper extends Sprite2D:
	var cooldown := 0.0
	var motion: Tween


var _ps2 := Helper.new()
var _mod := Helper.new()


func _ready() -> void:
	z_index = 3
	_setup(_ps2, "ps2_mouse_kiri")
	_setup(_mod, "twitch_mod")
	GameManager.upgrades_changed.connect(_sync)
	GameManager.run_started.connect(_sync)
	GameManager.run_ended.connect(_sync.unbind(1))
	_sync()


func _setup(hand: Helper, id: String) -> void:
	hand.texture = Art.texture("res://assets/sprites/gloves/%s.png" % id)
	hand.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(hand)


func _sync() -> void:
	_ps2.visible = GameManager.ps2_companion_level > 0
	_mod.visible = GameManager.twitch_mod_level > 0
	var active := GameManager.is_gameplay_active()
	set_process(active and (_ps2.visible or _mod.visible))
	modulate.a = 1.0 if active else 0.45
	if not active:
		for hand: Helper in [_ps2, _mod]:
			if hand.motion != null:
				hand.motion.kill()
			hand.cooldown = 0.0
			hand.rotation = 0.0
			hand.offset = Vector2.ZERO
			hand.position = Vector2(72 if hand == _ps2 else 568, 184)
		for child in get_children():
			if child is Label:
				child.queue_free()


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	if _ps2.visible:
		_step(_ps2, GameManager.ps2_companion_level, delta)
	if _mod.visible:
		_step(_mod, GameManager.twitch_mod_level, delta)


func _target(hand: Helper) -> SlopObject:
	var best: SlopObject
	var score := -INF
	for node in get_tree().get_nodes_in_group(SlopObject.GROUP):
		var obj := node as SlopObject
		if obj == null or not obj.can_take_damage():
			continue
		var value := obj.current_hp if hand == _mod else -hand.global_position.distance_squared_to(obj.global_position)
		if value > score:
			score = value
			best = obj
	return best


func _step(hand: Helper, level: int, delta: float) -> void:
	hand.cooldown = maxf(0.0, hand.cooldown - delta)
	var obj := _target(hand)
	if obj == null:
		return
	var heavy := hand == _mod
	var side := 1.0 if heavy else -1.0
	var contact := obj.global_position + Vector2(side * obj.data.size.x * 0.5, 6)
	hand.global_position = hand.global_position.move_toward(contact, delta * (235.0 if heavy else 365.0))
	if hand.cooldown > 0.0 or not hand.global_position.is_equal_approx(contact):
		return
	hand.cooldown = (1.35 - 0.15 * (level - 1)) if heavy else (0.85 - 0.12 * (level - 1))
	hand.motion = hand.create_tween()
	hand.offset = Vector2(-side * 10, -5)
	hand.rotation_degrees = -side * (46 if heavy else 28)
	hand.motion.tween_property(hand, "offset", Vector2(0, -15 if heavy else -9), 0.09)
	hand.motion.parallel().tween_property(hand, "rotation_degrees", side * 12.0, 0.09)
	hand.motion.tween_property(hand, "offset", Vector2.ZERO, 0.13)
	hand.motion.parallel().tween_property(hand, "rotation", 0.0, 0.13)
	if heavy:
		if randf() < 0.3:
			_timeout(contact)
	else:
		Art.burst(self, contact, Color("b6b1a8"))
	obj.take_damage((3.0 if heavy else 1.2) * level * GameManager.damage_multiplier, true)


func _timeout(contact: Vector2) -> void:
	GameManager.request_screen_shake.emit(2.0, 0.12)
	var label := Label.new()
	label.text = "TIMEOUT!" if randf() < 0.5 else "BAN!"
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color", Color("60ff84"))
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_constant_override("outline_size", 4)
	add_child(label)
	label.global_position = contact - Vector2(24, 38)
	label.global_position.x = clampf(label.global_position.x, 4, 636 - label.get_minimum_size().x)
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", label.position.y - 22, 0.55)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.25).set_delay(0.3)
	tween.tween_callback(label.queue_free)
