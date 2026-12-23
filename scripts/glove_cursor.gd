extends CanvasLayer

const Art := preload("res://scripts/pixel_art.gd")
const REST := Vector2(4, 6)
var _pivot := Node2D.new()
var _shadow := Sprite2D.new()
var _body := Sprite2D.new()
var _shader := ShaderMaterial.new()
var _last := Vector2.ZERO
var _tilt := Vector2.ZERO
var _skin: Texture2D
var _tint := Color.WHITE
var _tip := Vector2.ZERO
var _drop := REST
var _fire := CPUParticles2D.new()
var _motion: Tween
var _focused := true


func _ready() -> void:
	_fire.emitting = false
	_fire.local_coords = false
	_fire.amount = 14
	_fire.lifetime = 0.26
	_fire.direction = Vector2.UP
	_fire.spread = 40
	_fire.gravity = Vector2(0, -90)
	_fire.initial_velocity_min = 25
	_fire.initial_velocity_max = 74
	_fire.scale_amount_min = 1
	_fire.scale_amount_max = 3
	_fire.color_ramp = Gradient.new()
	_fire.color_ramp.colors = PackedColorArray([Color("fff25b"), Color("ff560000")])
	_pivot.name = "Pivot"
	add_child(_pivot)
	_pivot.add_child(_fire)
	_shadow.name = "Shadow"
	_body.name = "Body"
	for part: Sprite2D in [_shadow, _body]:
		part.centered = true
		part.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pivot.add_child(_shadow)
	_shadow.add_child(_body)
	_shader.shader = preload("res://assets/shaders/cursor_25d_tilt.gdshader")
	_body.material = _shader
	_shadow.material = _shader
	_shadow.self_modulate = Color(0, 0, 0, 0.35)
	_last = get_viewport().get_mouse_position()
	GameManager.rage_triggered.connect(_sync)
	GameManager.rage_ended.connect(_sync.unbind(1))
	_focused = get_window().has_focus()
	GameManager.glove_changed.connect(_sync.unbind(1))
	GameManager.player_slapped.connect(_slap)
	_sync()


func _notification(what: int) -> void:
	if not is_node_ready():
		return
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			_focused = false
			_sync()
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_WM_WINDOW_FOCUS_IN:
			_focused = true
			_sync()


func _exit_tree() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func set_cosmetic_override(tex: Texture2D, tint: Color = Color.WHITE) -> void:
	_skin = tex
	_tint = tint
	_sync()


func _sync() -> void:
	var weapon := GameManager.get_equipped_glove()
	_body.texture = _skin if _skin != null else Art.texture(weapon.sprite_path)
	_shadow.texture = _body.texture
	_body.self_modulate = _tint
	_shader.set_shader_parameter("glitch_amount", weapon.glitch_amount)
	_shader.set_shader_parameter("rainbow_speed", weapon.rainbow_speed)
	_tip = weapon.tip_offset
	_place_body()
	_fire.emitting = _focused and GameManager.is_rage_active
	visible = _focused and _body.texture != null
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if visible else Input.MOUSE_MODE_VISIBLE
	_pivot.position = get_viewport().get_mouse_position()


func _process(delta: float) -> void:
	var mouse := get_viewport().get_mouse_position()
	_pivot.position = mouse
	var target_tilt := ((mouse - _last) / maxf(delta, 0.001) / 900.0).limit_length(1.0)
	_last = mouse
	_tilt = _tilt.lerp(target_tilt, 1.0 - exp(-18.0 * delta))
	_shader.set_shader_parameter("tilt", _tilt)
	_place_body()


func _place_body() -> void:
	# Shader, sol üst ve sağ alt köşeleri aynı miktarda kaydırır.
	# Uç bu köşegen üzerinde olduğundan kaymayı gölgede geri al.
	var shift := _body.texture.get_size() * 0.25 * (_tilt.x + _tilt.y) * 0.28 if _body.texture else Vector2.ZERO
	_shadow.position = _tip + _drop - shift
	_body.position = -_drop


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if GameManager.is_admin_open or not GameManager.is_gameplay_active():
			slam(false, true)


func slam(is_crit: bool, light := false) -> void:
	if _motion != null:
		_motion.kill()
	var factor := 0.93 if light else (0.76 if is_crit else 0.84)
	_motion = create_tween().set_ignore_time_scale(true)
	_motion.tween_property(_pivot, "scale", Vector2.ONE * factor, 0.04)
	_motion.parallel().tween_property(self, "_drop", Vector2.ONE, 0.04)
	_motion.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_motion.tween_property(_pivot, "scale", Vector2.ONE, 0.12)
	_motion.parallel().tween_property(self, "_drop", REST, 0.12)


func _slap(world_pos: Vector2, critical: bool) -> void:
	slam(critical)
	var point := get_viewport().get_canvas_transform() * world_pos
	var weapon := GameManager.get_equipped_glove()
	if weapon.aoe_radius_mult > 1.05:
		var ring := Line2D.new()
		ring.position = point
		ring.closed = true
		ring.width = 1
		ring.default_color = weapon.accent_color
		for i in 48:
			ring.add_point(Vector2.from_angle(TAU * i / 48.0) * 26.0 * weapon.aoe_radius_mult)
		_fade(ring, 0.2)
	match weapon.hit_vfx_type:
		"end_task":
			AudioManager.play_end_task_slam()
			GameManager.request_screen_shake.emit(2.5, 0.13)
			for direction in [-1, 1]:
				var bar := Line2D.new()
				bar.position = point
				bar.width = 4
				bar.default_color = Color("ff2539")
				bar.add_point(Vector2(-9, -9 * direction))
				bar.add_point(Vector2(9, 9 * direction))
				_fade(bar, 0.16)
			return
		"cmos":
			AudioManager.play_cmos_beep()
	for i in 6:
		var spark := Node2D.new()
		spark.position = point
		var tint := weapon.accent_color
		var extent := Vector2(3, 3)
		match weapon.hit_vfx_type:
			"glyph":
				var glyph := Label.new()
				glyph.text = ">_01"[i % 4]
				glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
				glyph.add_theme_font_size_override("font_size", 10)
				spark.add_child(glyph)
			"glitch":
				extent = Vector2(15, 2)
				if i % 2:
					tint = Color.CYAN
			"rgb", "cmos":
				extent = Vector2(8, 2)
				spark.rotation = TAU * i / 6
				tint = Color.from_hsv(i / 6.0, 0.95, 1.0) if weapon.hit_vfx_type == "rgb" else (Color.YELLOW if i % 2 else Color.DEEP_SKY_BLUE)
			_:
				if i % 2:
					tint = Color("14141c")
		if spark.get_child_count() == 0:
			var pixel := ColorRect.new()
			pixel.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pixel.size = extent
			spark.add_child(pixel)
		spark.modulate = tint
		var travel := Vector2.from_angle(TAU * i / 6) * randf_range(15, 32)
		if weapon.hit_vfx_type == "missing":
			travel.y = absf(travel.y) + 9
		elif weapon.hit_vfx_type == "glyph":
			travel.y = -absf(travel.y) - 12
		_fade(spark, 0.24)
		spark.create_tween().tween_property(spark, "position", point + travel, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _fade(item: Node2D, duration: float) -> void:
	add_child(item)
	move_child(item, 0)
	var tween := item.create_tween()
	tween.tween_property(item, "modulate:a", 0.0, duration)
	tween.tween_callback(item.queue_free)
