extends CanvasLayer

const Art := preload("res://scripts/pixel_art.gd")
const REST := Vector2(4, 6)
var _aura := Node2D.new()
var _pulse := 0.0
var _lock := 0.0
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
var _dialog_open := false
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
	add_child(_aura)
	_aura.draw.connect(_draw_aura)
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
	GameManager.skin_equipped.connect(_sync.unbind(2))
	GameManager.player_slapped.connect(_slap)
	GameManager.boss_landed.connect(func() -> void: _lock = 0.24)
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


func set_dialog_open(open: bool) -> void:
	_dialog_open = open
	_sync()


func _sync() -> void:
	var weapon := GameManager.get_equipped_glove()
	_body.texture = _skin if _skin != null else Art.texture(weapon.sprite_path)
	var skin := SkinCatalog.by_id(GameManager.equipped_skins.cursor)
	if skin != null:
		_body.texture = Art.texture(skin.sprite_path)
	_shadow.texture = _body.texture
	_body.self_modulate = _tint
	_shader.set_shader_parameter("glitch_amount", weapon.glitch_amount)
	_shader.set_shader_parameter("rainbow_speed", weapon.rainbow_speed)
	_tip = weapon.tip_offset
	if skin != null and skin.id != weapon.id:
		_tip = Vector2(11, 11)
		_shader.set_shader_parameter("glitch_amount", 0.48 if skin.id == "missingno_ok" else 0.0)
		_shader.set_shader_parameter("rainbow_speed", 2.0 if skin.id == "missingno_ok" else 0.0)
	_place_body()
	_fire.emitting = _focused and GameManager.is_rage_active
	visible = _focused and not _dialog_open and _body.texture != null
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if visible else Input.MOUSE_MODE_VISIBLE
	_pivot.position = get_viewport().get_mouse_position()


func _process(delta: float) -> void:
	var mouse := get_viewport().get_mouse_position()
	_pivot.position = mouse
	_aura.visible = not get_tree().paused and GameManager.is_gameplay_active() and not GameManager.is_admin_open
	_pulse = maxf(0, _pulse - delta * 6.0)
	if _aura.visible:
		_lock = maxf(0.0, _lock - delta) if GameManager.boss_active else 0.0
		_aura.position = mouse
		_aura.queue_redraw()
	var target_tilt := ((mouse - _last) / maxf(delta, 0.001) / 900.0).limit_length(1.0)
	_last = mouse
	_tilt = _tilt.lerp(target_tilt, 1.0 - exp(-18.0 * delta))
	_shader.set_shader_parameter("tilt", _tilt)
	_place_body()


func _draw_aura() -> void:
	var r := GameManager.cursor_radius()
	var tint := Color("ff8129") if GameManager.is_rage_active else Color("4dfff5")
	_aura.draw_circle(Vector2.ZERO, r, Color(tint, 0.05 + 0.1 * _pulse))
	_aura.draw_arc(Vector2.ZERO, r, 0, TAU, 64, Color(tint, 0.31 + 0.48 * _pulse), 1)
	for i in 4:
		var mid := (i + 0.5) * PI * 0.5
		_aura.draw_arc(Vector2.ZERO, r, mid - 0.17, mid + 0.17, 8, Color(tint, 0.75), 1.6)
	if _pulse > 0:
		_aura.draw_arc(Vector2.ZERO, r + 8 * (1 - _pulse), 0, TAU, 64, Color(tint, _pulse * 0.7), 1)
	if _lock > 0:
		for i in 4:
			var axis := Vector2.RIGHT.rotated(i * PI / 2)
			var corner := (axis + axis.orthogonal()) * (9 + 36 * _lock)
			var points := PackedVector2Array([corner - axis * 6, corner, corner - axis.orthogonal() * 6])
			_aura.draw_polyline(points, Color("ffcd58"), 2)
	if GameManager.attack_cooldown_left > 0.0:
		var fill := 1.0 - GameManager.attack_cooldown_left / GameManager.attack_duration
		_aura.draw_arc(Vector2.ZERO, r + 3, -PI / 2, TAU - PI / 2, 48, Color("10142dbb"), 2)
		_aura.draw_arc(Vector2.ZERO, r + 3, -PI / 2, TAU * fill - PI / 2, 48, Color("92ffed"), 1.5)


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
	_pulse = 1.0
	slam(critical)
	var point := get_viewport().get_canvas_transform() * world_pos
	var weapon := GameManager.get_equipped_glove()
	_skin_sparks(point)
	_impact_star(point, critical)
	if GameManager.hit_area_bonus > 0.0:
		var ring := Line2D.new()
		ring.position = point
		ring.closed = true
		ring.width = 1
		ring.default_color = weapon.accent_color
		for i in 48:
			ring.add_point(Vector2.from_angle(TAU * i / 48.0) * GameManager.cursor_radius())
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


# Cizgi roman tarzi darbe yildizi.
func _impact_star(point: Vector2, critical: bool) -> void:
	var reach := 34.0 if critical else 22.0
	var spin := randf() * TAU
	for layer in 2:
		var star := Polygon2D.new()
		star.position = point
		star.color = (Color("ffd23f") if critical else Color("5ff2ff")) if layer == 0 else Color.WHITE
		var points := PackedVector2Array()
		for i in 16:
			var length := reach * (1.0 if i % 2 == 0 else 0.42) * (1.0 if layer == 0 else 0.6)
			points.append(Vector2.from_angle(spin + i * TAU / 16) * length)
		star.polygon = points
		_fade(star, 0.13 if critical else 0.09)


func _skin_sparks(point: Vector2) -> void:
	match GameManager.equipped_skins.cursor:
		"donmus_kum_saati": Art.burst(self, point, Color.GOLD, false, 3)
		"raid_damlasi": Art.burst(self, point, Color.GREEN_YELLOW, false, 4)
		"bsod_kursor": Art.burst(self, point, Color.DODGER_BLUE, false, 4)
	match GameManager.equipped_skins.effect:
		"pixel_toz_bulutu":
			Art.burst(self, point, Color("dce0ea"), false, 5)
			Art.burst(self, point, Color("261037"), false, 2)
		"modem_handshake":
			var star := Polygon2D.new()
			star.position = point
			star.color = Color("ffed56")
			star.polygon = PackedVector2Array([Vector2(0,-14), Vector2(3,-3), Vector2(12,0), Vector2(3,3), Vector2(0,14), Vector2(-3,3), Vector2(-12,0), Vector2(-3,-3)])
			_fade(star, 0.15)


func _fade(item: Node2D, duration: float) -> void:
	add_child(item)
	move_child(item, 0)
	var tween := item.create_tween()
	tween.tween_property(item, "modulate:a", 0.0, duration)
	tween.tween_callback(item.queue_free)
