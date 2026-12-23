class_name FirewallWallPiece
extends Node2D

const GROUP := &"electric_conductors"
const HALF := Vector2(10, 5)
var hp: float
var wall_id: int
var _life := 8.0
var _cooldown := 0.0


static func build_wall(parent: Node2D, center: Vector2) -> void:
	var walls := {}
	for piece: FirewallWallPiece in parent.get_tree().get_nodes_in_group(GROUP):
		walls[piece.wall_id] = true
	if walls.size() >= 2:
		return
	var id := 0
	for i in range(-2, 3):
		var piece := FirewallWallPiece.new()
		if i == -2:
			id = piece.get_instance_id()
		piece.wall_id = id
		piece.hp = GameManager.get_current_orb_base_hp() * 0.75
		piece.position = center.round() + Vector2(i * 20, 0)
		piece.z_index = 4
		piece.add_to_group(GROUP)
		parent.add_child(piece)


func _draw() -> void:
	draw_rect(Rect2(-HALF, HALF * 2), Color("0e0e14"))
	draw_rect(Rect2(-9, -4, 18, 8), Color("b21b26"))
	draw_rect(Rect2(-9, -4, 18, 2), Color("ffb331"))
	for i in 3:
		draw_rect(Rect2(-8 + i * 6, -1, 4, 4), Color("ff6420"))


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	_life -= delta
	_cooldown -= delta
	if _life <= 0:
		destroy()
		return
	if _life < 1.0:
		modulate.a = 0.7 + 0.3 * sin(_life * 28)
	if _cooldown <= 0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_strike(get_local_mouse_position())


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _strike(make_canvas_position_local(event.position)):
			get_viewport().set_input_as_handled()


func _strike(point: Vector2) -> bool:
	if GameManager.is_admin_open or not GameManager.is_gameplay_active() or not can_take_damage():
		return false
	if not Rect2(-HALF, HALF * 2).has_point(point):
		return false
	_cooldown = GameManager.hold_attack_interval
	var hit := GameManager.roll_player_hit_damage(GameManager.click_damage)
	take_damage(hit.damage)
	GameManager.cursor_strike(self, global_position, hit)
	return true


func can_take_damage() -> bool:
	return is_inside_tree() and not is_queued_for_deletion() and hp > 0.0


func take_damage(amount: float, _bot := false, _electric := false) -> void:
	if not can_take_damage():
		return
	hp -= amount
	if hp <= 0:
		destroy()
	else:
		self_modulate = Color(3, 3, 3)
		create_tween().tween_property(self, "self_modulate", Color.WHITE, 0.12)


func destroy() -> void:
	remove_from_group(GROUP)
	queue_free()
