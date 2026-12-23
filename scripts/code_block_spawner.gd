extends Node2D

const Art := preload("res://scripts/pixel_art.gd")
const Targets := preload("res://scripts/chain_targets.gd")
const IDS := ["block_kayan_0101", "block_bozuk_ram", "block_zip_bomb"]
const INTERVALS := [18.0, 20.0, 25.0]
const COUNTS := [6, 4, 1]
const HP_FACTORS := [0.5, 1.0, 1.5]
var _feed := 0.0
var _elapsed: Array[float] = [0.0, 0.0, 0.0]


class Formation extends Node2D:
	var kind: CodeBlock.Kind
	var pieces: Array[CodeBlock] = []
	var base_hp: float
	var base_byte: float
	var direction := 1.0
	var age := 0.0
	var next_jump := 2.5
	var ordered := true
	var missed := false

	func _draw() -> void:
		if kind != CodeBlock.Kind.RAM:
			return
		for i in range(1, pieces.size()):
			if pieces[i].boss_held or pieces[i - 1].boss_held:
				continue
			var a := pieces[i - 1].position
			var b := pieces[i].position
			draw_line(a, b, CodeBlock.INK, 6)
			draw_line(a + Vector2.UP, b + Vector2.UP, CodeBlock.BLUE, 2)
			draw_line(a + Vector2.DOWN, b + Vector2.DOWN, CodeBlock.GOLD, 1)


func _ready() -> void:
	add_to_group(&"code_block_spawners")
	GameManager.run_ended.connect(_clear.unbind(1))
	GameManager.boss_ready.connect(func() -> void: _feed = 0.0)
	GameManager.progress_restored.connect(_clear)


func _clear() -> void:
	_elapsed.fill(0.0)
	for child in get_children():
		remove_child(child)
		child.queue_free()


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	for child in get_children():
		if child is Formation and not child.is_queued_for_deletion():
			if child.pieces.any(func(p: CodeBlock) -> bool: return p.boss_held):
				continue
			_move(child, delta)
	if GameManager.boss_active:
		_feed += delta
		if _feed >= 14.0:
			_feed -= 14.0
			var enabled: Array[int] = []
			for i in IDS.size():
				if GameManager.is_feature_enabled(IDS[i]):
					enabled.append(i)
			if not enabled.is_empty():
				_spawn(enabled.pick_random() as CodeBlock.Kind)
		return
	for i in IDS.size():
		if not GameManager.is_feature_enabled(IDS[i]):
			continue
		_elapsed[i] += delta
		if _elapsed[i] >= INTERVALS[i]:
			_elapsed[i] -= INTERVALS[i]
			_spawn(i as CodeBlock.Kind)


func debug_spawn(kind: CodeBlock.Kind) -> void:
	if OS.is_debug_build() and GameManager.is_gameplay_active() and not GameManager.boss_active:
		_spawn(kind)


func _spawn(kind: CodeBlock.Kind) -> void:
	var group := Formation.new()
	group.kind = kind
	var roll := randf()
	group.base_hp = GameManager.get_current_orb_base_hp(roll)
	group.base_byte = GameManager.get_current_orb_base_byte(roll)
	group.direction = -1.0 if randf() < 0.5 else 1.0
	group.position = Vector2(randi_range(80, 560), randi_range(92, 228))
	if kind == CodeBlock.Kind.BITS:
		group.position = Vector2(0 if group.direction > 0 else 640, randi_range(68, 255))
	add_child(group)
	for i in COUNTS[kind]:
		var piece := CodeBlock.new()
		piece.kind = kind
		piece.index = i
		piece.max_hp = group.base_hp * HP_FACTORS[kind]
		if kind == CodeBlock.Kind.BITS:
			piece.index = 5 - i if group.direction > 0 else i
			piece.position.x = -group.direction * i * 20
		elif kind == CodeBlock.Kind.RAM:
			piece.position.x = (i - 1.5) * 30
		piece.consumed.connect(_consumed.bind(group))
		piece.broken.connect(_broken.bind(group))
		group.pieces.append(piece)
		group.add_child(piece)
	if kind == CodeBlock.Kind.RAM:
		_mark_tail(group)


func _move(group: Formation, delta: float) -> void:
	group.age += delta
	match group.kind:
		CodeBlock.Kind.BITS:
			group.position.x += group.direction * 50 * delta
			for piece in group.pieces.duplicate():
				if (piece.global_position.x - 320) * group.direction > 329:
					group.missed = true
					group.pieces.erase(piece)
					piece.queue_free()
			if group.pieces.is_empty():
				group.queue_free()
		CodeBlock.Kind.RAM:
			group.position.x += group.direction * 30 * delta
			if group.position.x < 62 or group.position.x > 578:
				group.position.x = clampf(group.position.x, 62, 578)
				group.direction *= -1
			for piece in group.pieces:
				piece.position.y = roundf(13 * sin(group.age * 2 - piece.index * 0.6))
			group.queue_redraw()
			if group.age >= 14:
				group.queue_free()
		CodeBlock.Kind.ZIP:
			var away := group.position - get_local_mouse_position()
			if away.length() < 70:
				group.position += (away.normalized() if not away.is_zero_approx() else Vector2.RIGHT) * 140 * delta
				group.position = group.position.clamp(Vector2(18, 82), Vector2(622, 268))
			if group.age >= group.next_jump:
				group.next_jump += 2.5
				group.pieces[0].glitch_time = 0.16
				Art.burst(self, group.position, Color("c56aff"))
				var jump := Vector2.from_angle(randf() * TAU) * 60
				var dest := group.position + jump
				if dest.x < 18 or dest.x > 622:
					jump.x *= -1
				if dest.y < 82 or dest.y > 268:
					jump.y *= -1
				group.position += jump
				Art.burst(self, group.position, CodeBlock.GOLD)
			group.modulate.a = 0.35 if group.age > 6 and sin(group.age * 32) < 0 else 1.0
			if group.age >= 8:
				group.queue_free()


func _mark_tail(group: Formation) -> void:
	for piece in group.pieces:
		piece.tail = group.pieces[0] if group.ordered else null
		piece.queue_redraw()
	group.queue_redraw()


func _consumed(piece: CodeBlock, group: Formation) -> void:
	group.missed = true
	group.pieces.erase(piece)
	if group.pieces.is_empty():
		group.queue_free()
	elif group.kind == CodeBlock.Kind.RAM:
		_mark_tail(group)


func _broken(piece: CodeBlock, depth: int, visited: Dictionary, group: Formation) -> void:
	var point := piece.global_position
	var correct := piece == group.pieces[0]
	group.pieces.erase(piece)
	var reward := group.base_byte * GameManager.byte_multiplier
	match group.kind:
		CodeBlock.Kind.BITS:
			Art.burst(self, point, CodeBlock.GREEN)
			GameManager.add_xp(1)
			GameManager.add_bytes(0.5 * reward)
			AudioManager.play_break(false)
			if group.pieces.is_empty() and not group.missed:
				GameManager.add_bytes(3 * reward)
				_popup(Vector2(320, point.y), "STACK OVERFLOW!", CodeBlock.GREEN)
				AudioManager.play_stack_overflow()
				if depth < Targets.MAX_DEPTH:
					_laser(point, group.base_hp, depth + 1, visited)
		CodeBlock.Kind.RAM:
			if group.ordered and not correct:
				group.ordered = false
				_popup(point, "SIRA BOZULDU!", Color("ff7066"))
			var step := piece.index + 1 if group.ordered else 1
			_mark_tail(group)
			GameManager.add_bytes(step * reward)
			GameManager.add_xp(step)
			AudioManager.play_ram_chain(step)
			Art.burst(self, point, CodeBlock.GOLD)
		CodeBlock.Kind.ZIP:
			GameManager.add_bytes(8 * reward)
			GameManager.add_xp(5)
			GameManager.zip_byte_buff_time = 4.0
			AudioManager.play_zip_pop()
			for tint in [CodeBlock.GOLD, Color("cf62ff"), Color.WHITE]:
				Art.burst(self, point, tint, true)
			_popup(point, "ZIP +%25", CodeBlock.GOLD)
	if group.pieces.is_empty():
		group.queue_free()


func _laser(point: Vector2, power: float, depth: int, visited: Dictionary) -> void:
	for width in [28, 6, 2]:
		var beam := ColorRect.new()
		beam.mouse_filter = Control.MOUSE_FILTER_IGNORE
		beam.position = Vector2(0, point.y - width * 0.5)
		beam.size = Vector2(640, width)
		beam.color = Color("48ff9255") if width == 28 else (Color.WHITE if width == 2 else CodeBlock.GREEN)
		beam.z_index = 5
		add_child(beam)
		var tween := beam.create_tween()
		tween.tween_property(beam, "modulate:a", 0.0, 0.24)
		tween.tween_callback(beam.queue_free)
	for category in [SlopObject.GROUP, Cockroach.GROUP]:
		for obj: Node2D in get_tree().get_nodes_in_group(category):
			if absf(obj.global_position.y - point.y) <= 14:
				Targets.hit(obj, power, point, depth, visited)


func _popup(point: Vector2, caption: String, tint: Color) -> void:
	var label := Label.new()
	label.text = caption
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_constant_override("outline_size", 4)
	label.modulate = tint
	label.z_index = 7
	add_child(label)
	label.position = Vector2(clampf(point.x - label.size.x / 2, 4, 636 - label.size.x), point.y - 26)
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", label.position.y - 18, 0.65)
	tween.tween_property(label, "modulate:a", 0.0, 0.25)
	tween.tween_callback(label.queue_free)
