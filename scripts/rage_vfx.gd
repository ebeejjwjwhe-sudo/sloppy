extends CanvasLayer
## CAPS LOCK ofkesinin gosterisi: hazir tusu, ekrana inen dev tus, alevli kenarlar ve bagiran yazilar.
## Yalnizca gorseldir, hasar ve sure GameManager'dadir.

const HOT := Color("ff5a1f")
const GOLD := Color("ffd23f")
const IMPACT := 0.13
const SLAM_TIME := 1.15
const SHOUTS := ["AAAAA!", "YETER!", "BAGIRIYORUM!", "SUS!", "!!!!!", "HARFLER BUYUK!", "KIM YAZDI BUNU?!", "TAMAM MI?!"]
const FIRE := """
shader_type canvas_item;
render_mode blend_add;
uniform float power = 0.0;
uniform float clock = 0.0;
float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 4375.5); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	vec2 p = floor(UV * vec2(320.0, 180.0)) / vec2(320.0, 180.0);
	float edge = min(min(p.x, 1.0 - p.x) * 1.78, min(p.y * 1.6, 1.0 - p.y));
	vec2 q = vec2(p.x * 22.0, p.y * 12.0 + clock * 7.0);
	float n = 0.65 * noise(q) + 0.35 * noise(q * 2.3 + vec2(0.0, clock * 4.0));
	float reach = power * (0.005 + 0.03 * p.y + 0.2 * n * n);
	float heat = ceil(clamp(1.0 - edge / max(reach, 0.0001), 0.0, 1.0) * 5.0) / 5.0;
	vec3 tint = mix(vec3(0.75, 0.07, 0.05), vec3(1.0, 0.42, 0.08), smoothstep(0.1, 0.55, heat));
	tint = mix(tint, vec3(1.0, 0.87, 0.35), smoothstep(0.6, 1.0, heat));
	COLOR = vec4(tint, heat > 0.0 ? 0.3 + 0.5 * heat : 0.0);
}"""

var _fire := ColorRect.new()
var _mat := ShaderMaterial.new()
var _art := Node2D.new()
var _font: Font = ThemeDB.fallback_font
var _clock := 0.0
var _power := 0.0
var _slam := INF
var _landed := true
var _closing := INF
var _ready_pop := 0.0
var _was_ready := false
var _next_shout := 0.0
var _shouts: Array[Dictionary] = []


func _ready() -> void:
	var shader := Shader.new()
	shader.code = FIRE
	_mat.shader = shader
	_fire.material = _mat
	_fire.size = Vector2(640, 360)
	_fire.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fire)
	add_child(_art)
	_art.draw.connect(_draw_art)
	GameManager.rage_triggered.connect(_start)
	GameManager.rage_ended.connect(_stop.unbind(1))
	GameManager.player_slapped.connect(_shout)
	GameManager.run_started.connect(_clear)
	GameManager.run_ended.connect(_clear.unbind(1))
	GameManager.progress_restored.connect(_clear)
	_clear()


func _clear() -> void:
	_power = 0.0
	_slam = INF
	_landed = true
	_closing = INF
	_was_ready = false
	_shouts.clear()
	hide()


func _start() -> void:
	_slam = 0.0
	_landed = false
	_closing = INF
	_next_shout = 0.0
	get_tree().call_group(CockroachSpawner.GROUP, "hitstop", 0.11)


func _stop() -> void:
	if GameManager.is_gameplay_active():
		_slam = INF
		_closing = 0.0


func _land() -> void:
	_landed = true
	AudioManager.play_rage_slam()
	GameManager.request_screen_shake.emit(9.0, 0.38)
	for ring: Array in [[150.0, HOT, 0.3], [260.0, GOLD, 0.42], [380.0, HOT, 0.55]]:
		get_tree().call_group(CockroachSpawner.GROUP, "shockwave", Vector2(320, 128), ring[0], ring[1], ring[2])


func _shout(point: Vector2, critical: bool) -> void:
	if not GameManager.is_rage_active or _clock < _next_shout:
		return
	_next_shout = _clock + 0.22
	if _shouts.size() >= 7:
		_shouts.pop_front()
	_shouts.append({
		"text": SHOUTS.pick_random(), "at": point + Vector2(randf_range(-26, 26), -20), "age": 0.0,
		"turn": randf_range(-0.22, 0.22), "size": 19 if critical else 13,
	})


func _process(delta: float) -> void:
	visible = GameManager.is_gameplay_active()
	if not visible:
		return
	# Vurus donmasi gosteriyi yavaslatmasin.
	var step := minf(0.05, delta / maxf(Engine.time_scale, 0.01))
	_clock += step
	_slam += step
	_closing += step
	if not _landed and _slam >= IMPACT:
		_land()
	var target := 0.0
	if GameManager.is_rage_active and _landed:
		target = 1.0 if GameManager.rage_time_left > 1.5 else 0.45 + 0.35 * absf(sin(_clock * 11.0))
	_power = move_toward(_power, target, step * (7.0 if target > _power else 2.5))
	_fire.visible = _power > 0.0
	_mat.set_shader_parameter("power", _power * (1.0 + 0.9 * maxf(0.0, 1.0 - _slam * 1.6)))
	_mat.set_shader_parameter("clock", _clock)
	var charged := GameManager.rage_unlocked and not GameManager.is_rage_active and GameManager.rage_current >= GameManager.rage_max
	if charged and not _was_ready:
		_ready_pop = 1.0
	_was_ready = charged
	_ready_pop = maxf(0.0, _ready_pop - step * 2.5)
	for i in range(_shouts.size() - 1, -1, -1):
		_shouts[i].age += step
		if _shouts[i].age > 0.6:
			_shouts.remove_at(i)
	_art.queue_redraw()


func _text(center: Vector2, caption: String, pixels: int, tint: Color, outline := 5) -> void:
	var spot := center + Vector2(-320, pixels * 0.36)
	_art.draw_string_outline(_font, spot, caption, HORIZONTAL_ALIGNMENT_CENTER, 640, pixels, outline, Color(RetroUI.INK_BLACK, tint.a))
	_art.draw_string(_font, spot, caption, HORIZONTAL_ALIGNMENT_CENTER, 640, pixels, tint)


# press 0 = tus yukarida, 1 = sonuna kadar basili.
func _keycap(center: Vector2, zoom: float, press: float, lit: bool, alpha := 1.0) -> void:
	var extent := Vector2(44, 30) * zoom
	var depth := 7.0 * zoom
	var top := Rect2((center - extent * 0.5 + Vector2(0, depth * press)).round(), extent.round())
	var base := Rect2((center - extent * 0.5 + Vector2(0, depth)).round(), extent.round())
	var edge := maxf(1.0, roundf(1.5 * zoom))
	_art.draw_rect(base.grow(edge), Color(RetroUI.INK_BLACK, alpha))
	_art.draw_rect(top.grow(edge), Color(RetroUI.INK_BLACK, alpha))
	_art.draw_rect(base, Color(RetroUI.BEVEL_DARK.lerp(HOT, 0.6 if lit else 0.0), alpha))
	_art.draw_rect(top, Color(RetroUI.BEVEL_LIGHT, alpha))
	var face := RetroUI.PANEL_BEIGE.lerp(GOLD, 0.65) if lit else RetroUI.PANEL_BEIGE
	_art.draw_rect(Rect2(top.position + Vector2(edge, edge), top.size - Vector2(edge, edge) * 2.0), Color(face, alpha))
	var led := Rect2((top.position + Vector2(extent.x - 8 * zoom, 4 * zoom)).round(), Vector2(4, 4) * roundf(maxf(1.0, zoom)))
	if lit:
		_art.draw_rect(led.grow(2.0 * zoom), Color(RetroUI.ACCENT_GREEN, 0.35 * alpha))
	_art.draw_rect(led, Color(RetroUI.ACCENT_GREEN if lit else RetroUI.BEVEL_DARK, alpha))
	var ink := Color(RetroUI.INK_BLACK, alpha)
	var pixels := maxi(6, roundi(9.5 * zoom))
	for i in 2:
		_art.draw_string(_font, top.position + Vector2(4.0 * zoom, (12.0 + 11.0 * i) * zoom), ["CAPS", "LOCK"][i], HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, ink)


func _draw_art() -> void:
	for shout in _shouts:
		var life: float = shout.age / 0.6
		var grow := 1.0 + 0.5 * maxf(0.0, 1.0 - life * 5.0)
		_art.draw_set_transform(shout.at + Vector2(sin(_clock * 60.0) * 1.5, -26.0 * life), shout.turn)
		_text(Vector2.ZERO, shout.text, roundi(shout.size * grow), Color(GOLD.lerp(HOT, life), minf(1.0, (1.0 - life) * 2.5)))
	_art.draw_set_transform(Vector2.ZERO)
	_draw_corner()
	if _slam < SLAM_TIME:
		_draw_slam()
	elif _closing < 0.9:
		_text(Vector2(320, 128 + 14.0 * _closing), "caps lock kapandi, pardon.", 13, Color(RetroUI.TEXT_LIGHT, minf(1.0, (0.9 - _closing) * 3.0)))


# Sol ustte: dolunca yanip sonen davet, ofke surerken geri sayim.
func _draw_corner() -> void:
	var spot := Vector2(32, 64)
	if GameManager.is_rage_active and _slam > IMPACT:
		var left := GameManager.rage_time_left
		_keycap(spot + Vector2(sin(_clock * 71.0), cos(_clock * 57.0)), 1.0, 1.0, left > 1.5 or int(_clock * 10.0) % 2 == 0)
		_art.draw_string_outline(_font, spot + Vector2(30, 10), "%.1f" % left, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, RetroUI.INK_BLACK)
		_art.draw_string(_font, spot + Vector2(30, 10), "%.1f" % left, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GOLD if left > 1.5 else RetroUI.ACCENT_RED.lightened(0.2))
	elif _was_ready:
		var beat := 0.5 + 0.5 * sin(_clock * 7.0)
		_art.draw_circle(spot + Vector2(0, 4), 30 + 24 * _ready_pop + 3 * beat, Color(HOT, 0.12 + 0.14 * beat))
		_keycap(spot, 1.0 + 0.6 * _ready_pop, 0.55 * beat, beat > 0.5)
		var caption := "BAS! [%s]" % SettingsManager.key_name(&"rage")
		_art.draw_string_outline(_font, spot + Vector2(30, 8), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, RetroUI.INK_BLACK)
		_art.draw_string(_font, spot + Vector2(30, 8), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, HOT.lerp(GOLD, beat))


func _draw_slam() -> void:
	var center := Vector2(320, 128)
	var fall := clampf(_slam / IMPACT, 0.0, 1.0)
	var after := maxf(0.0, _slam - IMPACT)
	var fade := clampf((SLAM_TIME - _slam) * 4.0, 0.0, 1.0)
	if _landed:
		if after < 0.1 and SettingsManager.get_value(&"flash"):
			_art.draw_rect(Rect2(0, 0, 640, 360), Color(1, 0.85, 0.6, 0.5 * (1.0 - after / 0.1)))
		# Darbeden disari savrulan hiz cizgileri.
		if after < 0.45:
			for i in 28:
				var way := Vector2.from_angle(i * TAU / 28 + 0.11 * sin(i * 9.7))
				var from := 90.0 + 620.0 * after + 22.0 * sin(i * 5.3)
				_art.draw_line(center + way * from, center + way * (from + 80.0), Color(GOLD if i % 2 else HOT, 1.0 - after / 0.45), 2.0)
	var jitter := Vector2.ZERO
	if _landed and SettingsManager.get_value(&"shake"):
		jitter = Vector2(sin(_clock * 97.0), cos(_clock * 83.0)) * 5.0 * maxf(0.0, 1.0 - after * 2.0)
	_keycap(center + jitter + Vector2(0, -90.0 * (1.0 - fall)), 2.0 + 2.6 * (1.0 - fall), 1.0 if _landed else 0.0, _landed, fade * (0.35 + 0.65 * fall))
	if not _landed:
		return
	# Her harf ayri ziplar.
	var word := "CAPS LOCK ACIK!"
	var pixels := 30
	var width := _font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels).x
	var x := 320.0 - width * 0.5
	for i in word.length():
		var age := after - i * 0.014
		if age > 0.0:
			var spot := Vector2(x, 216.0 - 16.0 * maxf(0.0, 1.0 - age * 6.0) + 2.0 * sin(_clock * 32.0 + i * 1.7))
			_art.draw_string_outline(_font, spot, word[i], HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, 8, Color(RetroUI.INK_BLACK, fade))
			_art.draw_string(_font, spot, word[i], HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, Color(Color.WHITE if age < 0.06 else HOT.lerp(GOLD, 0.5 + 0.5 * sin(_clock * 18.0 + i)), fade))
		x += _font.get_string_size(word[i], HORIZONTAL_ALIGNMENT_LEFT, -1, pixels).x
