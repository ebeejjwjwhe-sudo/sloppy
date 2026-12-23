class_name CodeBlock
extends Node2D

signal broken(piece: CodeBlock, depth: int, visited: Dictionary)

enum Kind { BITS, RAM, ZIP }
const GROUP := &"code_blocks"
const INK := Color("0e0e14")
const GREEN := Color("48ff92")
const GOLD := Color("ffdf48")
const BLUE := Color("50dcff")
const DIGITS := ["111101101101111", "010110010010111", "111001111100111", "111001111001111", "101101111001001"]

var kind: Kind
var index: int
var hp: float
var max_hp: float
var tail: CodeBlock
var _cooldown := 0.0
var _flash := 0.0
var glitch_time := 0.0


func _ready() -> void:
	add_to_group(GROUP)
	texture_filter = TEXTURE_FILTER_NEAREST
	z_index = 2
	hp = max_hp


func can_take_damage() -> bool:
	if hp <= 0 or not is_inside_tree() or is_queued_for_deletion() or get_parent().is_queued_for_deletion():
		return false
	return (
		GameManager.is_gameplay_active() and not GameManager.boss_active
		and global_position.x >= 0 and global_position.x <= 640
	)


func lightning_target() -> CodeBlock:
	return tail if is_instance_valid(tail) and tail.can_take_damage() else self


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _strike(get_canvas_transform().affine_inverse() * event.position):
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT and _cooldown <= 0:
		_strike(get_canvas_transform().affine_inverse() * event.position)


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	_cooldown -= delta
	if glitch_time > 0:
		glitch_time -= delta
		queue_redraw()
	if _flash > 0:
		_flash -= delta
		queue_redraw()
	if _cooldown <= 0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_strike(get_global_mouse_position())


func _strike(point: Vector2) -> bool:
	if GameManager.is_admin_open or not can_take_damage():
		return false
	var gap := (point - global_position).abs()
	if maxf(gap.x, gap.y) > 9 * GameManager.hit_scale:
		return false
	_cooldown = GameManager.hold_attack_interval
	var hit := GameManager.roll_player_hit_damage(GameManager.click_damage)
	take_damage(hit.damage)
	GameManager.cursor_strike(self, point, hit)
	return true


func take_damage(amount: float, bot := false, electric := false, depth := 0, visited: Dictionary = {}) -> void:
	if not can_take_damage() or amount <= 0:
		return
	if electric and lightning_target() != self:
		lightning_target().take_damage(amount, bot, true, depth, visited)
		return
	hp -= amount
	if hp > 0:
		_flash = 0.08
		queue_redraw()
		if not electric:
			AudioManager.play_hit(bot)
		return
	remove_from_group(GROUP)
	hide()
	queue_free()
	broken.emit(self, depth, visited)


func _draw() -> void:
	var tint := GREEN if kind == Kind.BITS else BLUE
	if kind == Kind.ZIP:
		draw_rect(Rect2(-9, -8, 18, 16), INK)
		draw_rect(Rect2(-7, -6, 14, 12), Color("974bff"))
		draw_rect(Rect2(-7, -5, 14, 3), GOLD)
		draw_rect(Rect2(-7, 2, 14, 3), GOLD)
		draw_rect(Rect2(-3, -6, 6, 12), INK)
		for i in 5:
			draw_rect(Rect2(-2 + 2 * (i % 2), -6 + i * 2, 2, 2), Color.WHITE)
		draw_rect(Rect2(-2, 3, 4, 3), GOLD)
		if glitch_time > 0:
			var shift := roundf(6 * sin(glitch_time * 95))
			draw_rect(Rect2(-11 + shift, -4, 22, 2), BLUE)
			draw_rect(Rect2(-10 - shift, 2, 20, 2), Color("ff45ca"))
	else:
		if kind == Kind.RAM:
			if tail == self:
				draw_arc(Vector2.ZERO, 12, 0, TAU, 16, GOLD, 2)
				tint = GOLD
			for x in range(-6, 7, 4):
				draw_rect(Rect2(x, -10, 2, 20), GOLD)
		draw_rect(Rect2(-9, -9, 18, 18), INK)
		draw_rect(Rect2(-7, -7, 14, 14), tint, false, 1)
		var glyph: String = DIGITS[index % 2 if kind == Kind.BITS else index + 1]
		for i in 15:
			if glyph[i] == "1":
				draw_rect(Rect2(-3 + (i % 3) * 2, -5 + floori(i / 3.0) * 2, 2, 2), tint)
	if _flash > 0:
		draw_rect(Rect2(-8, -8, 16, 16), Color("ffffffaa"))
	if hp < max_hp:
		draw_rect(Rect2(-8, -16, 16, 3), INK)
		draw_rect(Rect2(-7, -15, roundf(14 * hp / max_hp), 1), Color.WHITE)
