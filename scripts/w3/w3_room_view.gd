class_name W3RoomView
extends Node2D
## Bir odanın manzarası: arka (uzak), orta (zemin ve raflar), ön (yakın karaltı), lambalar, pencere çerçevesi, kilitliyken buğulu cam.

const GLASS := "shader_type canvas_item; render_mode unshaded; uniform sampler2D scr : hint_screen_texture, filter_linear; uniform vec2 extent; uniform float open = 0.0; uniform float clock = 0.0;
float h(vec2 p){ return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment(){ vec2 p = floor(UV * extent * 1.5); vec2 unit = SCREEN_PIXEL_SIZE * 3.0; vec3 sum = vec3(0.0);
for (int i = 0; i < 9; i++) { float a = 6.283 * h(p + float(i) * 7.1); float r = 5.0 + 9.0 * h(p.yx + float(i) * 3.7); sum += texture(scr, SCREEN_UV + vec2(cos(a), sin(a)) * r * unit).rgb; }
vec3 c = sum / 9.0; float l = dot(c, vec3(0.3, 0.5, 0.2)); c = mix(vec3(l), c, 0.45) * 0.75 + vec3(0.13, 0.17, 0.25);
float band = fract((UV.x * extent.x + UV.y * extent.y * 0.8) / 210.0); c += vec3(0.07, 0.09, 0.12) * (smoothstep(0.32, 0.36, band) - smoothstep(0.52, 0.56, band) + 0.7 * (smoothstep(0.60, 0.61, band) - smoothstep(0.64, 0.65, band)));
c += (h(p) - 0.5) * 0.03; float gone = step(h(floor(p / 9.0)) * 0.75 + 0.25 * UV.y, open); COLOR = vec4(c, 1.0 - gone); }"

## Lambalar: içeri uzaklık, tabandan yükseklik, yarıçap, güç
const LAMPS: Dictionary[String, Array] = {
	"otlak": [[70, 118, 130, 0.8], [250, 150, 190, 0.7], [410, 130, 160, 0.75]],
	"bahce": [[60, 140, 130, 0.7], [240, 172, 200, 0.75], [420, 150, 170, 0.75]],
	"selale": [[70, 150, 130, 0.7], [300, 215, 230, 0.8], [300, 40, 190, 0.7]],
	"agiz": [[60, 120, 100, 0.65], [452, 40, 86, 0.6]],
	"galeri": [[70, 130, 130, 0.7], [240, 180, 200, 0.75], [410, 170, 180, 0.75]],
	"tuval": [[70, 140, 130, 0.7], [250, 200, 220, 0.8], [430, 190, 190, 0.75]],
	"bant": [[70, 130, 130, 0.7], [250, 180, 210, 0.8], [420, 170, 190, 0.75]],
	"cakisma": [[70, 140, 130, 0.7], [240, 200, 210, 0.75], [420, 190, 200, 0.8]],
	"gumruk": [[70, 140, 130, 0.7], [240, 180, 200, 0.75], [420, 150, 190, 0.8]],
	"garaj": [[60, 90, 130, 0.65], [236, 130, 220, 0.8], [424, 80, 150, 0.8]],
	"reji": [[76, 90, 130, 0.65], [270, 110, 210, 0.8], [440, 90, 140, 0.7]],
	"sergi": [[70, 100, 150, 0.6], [250, 90, 280, 1.0], [430, 110, 150, 0.6]],
	"ring": [[70, 100, 150, 0.6], [250, 90, 280, 1.0], [430, 110, 150, 0.6]],
	"stad": [[70, 110, 150, 0.6], [250, 90, 280, 0.9], [430, 110, 150, 0.6]],
	"depo": [[80, 110, 150, 0.6], [248, 90, 280, 0.9], [430, 110, 150, 0.6]],
	"nobet": [[70, 110, 150, 0.6], [226, 90, 280, 0.9], [440, 110, 150, 0.6]],
	"klinik": [[70, 110, 150, 0.7], [226, 70, 260, 0.9], [440, 110, 150, 0.7]],
	"ekranlar": [[70, 120, 140, 0.7], [262, 100, 230, 0.8], [440, 120, 150, 0.75]],
	"ornek": [[70, 110, 130, 0.65], [262, 130, 220, 0.8], [436, 90, 150, 0.75]],
	"kurulum": [[110, 170, 190, 0.7], [330, 190, 230, 0.75], [560, 170, 190, 0.7]],
}

var game: W3Game
var room: W3Room
var _back := Sprite2D.new()
var _mid := Sprite2D.new()
var _near := Sprite2D.new()
var _glass: ColorRect
var _paint: ShaderMaterial
var _paper := W3Paper.new()
var _wash: PointLight2D
var _tone := Color.TRANSPARENT
var _wash_left := 0.0
var _lamps: Array[PointLight2D] = []
var _clock := randf() * 9.0
var _rain := W3Weather.new()


func setup(to_game: W3Game, to_room: W3Room) -> void:
	game = to_game
	room = to_room
	var area := room.data.area
	var id := room.data.art()
	var behind := _window(area, 0)
	_back.texture = W3Art.texture("oda_%s_arka" % id)
	_back.scale = Vector2.ONE * W3Art.PX
	behind.add_child(_back)
	_rain.setup(room)
	behind.add_child(_rain)
	_mid.texture = W3Art.lit("oda_%s_orta" % id)
	_mid.centered = false
	_mid.scale = Vector2.ONE * W3Art.PX
	behind.add_child(_mid)
	var frame := Sprite2D.new()
	frame.texture = W3Art.texture("oda_%s_cerceve" % id)
	frame.centered = false
	frame.scale = Vector2.ONE * W3Art.PX
	frame.position = area.position - Vector2(8, 4)
	frame.z_index = 7
	add_child(frame)
	var ahead := _window(area, 55)
	_near.texture = W3Art.texture("oda_%s_on" % id)
	_near.scale = Vector2.ONE * W3Art.PX
	ahead.add_child(_near)
	for lamp: Array in LAMPS.get(id, []):
		var light := W3Art.lamp(room.data.light, lamp[2], lamp[3])
		light.position = Vector2(room.data.inward(lamp[0]) if id != "kurulum" else area.position.x + lamp[0], room.data.floor_y() - lamp[1])
		light.set_meta(&"power", lamp[3])
		add_child(light)
		_lamps.append(light)
	_wash = W3Art.lamp(Color.WHITE, area.size.x * 0.62, 0.0)
	_wash.position = area.get_center()
	add_child(_wash)
	_paper.setup(game, room)
	add_child(_paper)
	if not room.is_open() and room != game.arena:
		_glass = ColorRect.new()
		_glass.position = area.position
		_glass.size = area.size
		_glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_glass.z_index = 80
		_paint = ShaderMaterial.new()
		_paint.shader = Shader.new()
		_paint.shader.code = GLASS
		_paint.set_shader_parameter("extent", area.size)
		_glass.material = _paint
		add_child(_glass)


func _window(area: Rect2, depth: int) -> Control:
	var hole := Control.new()
	hole.position = area.position
	hole.size = area.size
	hole.clip_contents = true
	hole.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hole.z_index = depth
	add_child(hole)
	return hole


func wash(tint: Color) -> void:
	_wash.color = tint
	_wash_left = 1.0


func refresh(delta: float, eye: Vector2) -> void:
	var area := room.data.area
	visible = area.grow(30.0).intersects(game.view)
	if not visible:
		return
	_clock += delta
	var shift := (eye - area.get_center()).clamp(Vector2(-240, -140), Vector2(240, 140))
	_back.position = (area.size * 0.5 + shift * Vector2(0.08, 0.05)).round()
	_near.position = (area.size * 0.5 - shift * Vector2(0.16, 0.05)).round()
	for i in _lamps.size():
		_lamps[i].energy = _lamps[i].get_meta(&"power") * (1.0 + 0.05 * sin(_clock * 2.1 + i * 2.0))
	_wash_left = maxf(0.0, _wash_left - delta * 0.9)
	var glued := game.pasted(room)
	_tone = _tone.lerp(W3Rules.tint(glued) if glued != "" else Color(1, 1, 1, 0), 1.0 - exp(-3.0 * delta))
	if glued != "" and _wash_left <= 0.0:
		_wash.color = _wash.color.lerp(W3Rules.tint(glued), 0.1)
	_wash.energy = (0.55 + 0.06 * sin(_clock * 2.0) if glued != "" else 0.0) + 2.2 * _wash_left * _wash_left
	_wash.visible = _wash.energy > 0.01
	_back.modulate = Color.WHITE.lerp(Color(_tone, 1.0), 0.28 * _tone.a)
	_rain.tick(delta, _tone)
	_paper.queue_redraw()
	if _glass != null:
		_paint.set_shader_parameter("clock", _clock)
		if room.is_open():
			var t: float = game.shaft.opening.get(room.index, 1.2) / 0.9
			_paint.set_shader_parameter("open", clampf(t, 0.0, 1.01))
			if t >= 1.0:
				_glass.queue_free()
				_glass = null