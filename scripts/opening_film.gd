extends CanvasLayer
## Açılış filmi. Önceki hayat kurşun kalemle çizilir (opening_art.gd), sloplar parlak çıkartma olarak üstüne yapışır,
## makine yeni bedeni iki yarımdan kesip yapıştırır; sonunda oyuncu gözünü üç tıkla kendisi açar.
## Yeni plan = SHOTS satırı + `_shot_<ad>` fonksiyonu. Her şey planın kendi saatinden (_t) çizilir.

signal finished

const Pencil := preload("res://scripts/opening_pencil.gd")
const Art := preload("res://scripts/opening_art.gd")
const FULL := Rect2(0, 0, 640, 360)
const MIDDLE := Vector2(320, 180)
const LEAD := Pencil.LEAD
const PAPER := Pencil.PAPER
const INKED := RetroUI.INK_BLACK
## Slopun ve makinenin renkleri.
const HOT := Color("ff3fa4")
const CYAN := Color("2fe0f0")
const LIME := Color("a6f23c")
const SUN := Color("ffd21e")
const VOID := Color("07050d")
const TERM := Color("7dff9a")
## Silginin sayfayı sildiği süre.
const WIPE := 0.42

## [plan, süre, sesler: [an, ses]]. Sesler tools/build_sfx.py film_*.
const SHOTS := [
	["desk", 5.8, [[0.0, "box"], [0.0, "rain"], [0.1, "pencil"], [3.0, "pencil"]]],
	["paper", 6.0, [[0.1, "pencil"], [2.6, "pencil"], [4.35, "ding"], [5.6, "erase"]]],
	["post", 5.4, [[0.0, "pencil"], [0.95, "tick"], [1.7, "tick"], [2.45, "tick"], [3.3, "ding"], [5.0, "erase"]]],
	["prompt", 5.2, [[0.55, "slap"], [1.0, "keys"], [2.35, "tick"], [2.45, "engine"], [3.45, "jackpot"], [3.5, "likes"]]],
	["flood", 4.2, [[0.0, "flood"], [0.1, "likes"], [2.0, "likes"]]],
	["doors", 6.1, [[0.0, "papers"], [1.05, "stamp"], [2.05, "papers"], [3.15, "stamp"], [4.15, "papers"], [5.25, "stamp"], [5.7, "erase"]]],
	["rain", 5.2, [[0.0, "rain"], [0.0, "steps"], [2.95, "motor"]]],
	["truck", 5.0, [[0.0, "motor"], [0.75, "truck"], [2.3, "freeze"], [3.5, "crash"], [3.55, "papers"]]],
	["sheets", 5.9, [[0.0, "papers"], [1.3, "lullaby"], [5.05, "pencil"]]],
	["maker", 10.2, [[0.0, "engine"], [0.15, "keys"], [1.4, "snap"], [1.8, "stamp"], [3.05, "snap"], [3.4, "stamp"], [4.5, "snap"], [4.8, "stamp"], [5.7, "snap"], [5.95, "stamp"], [7.45, "snap"], [8.8, "stamp"]]],
	["vow", 6.3, [[0.0, "keys"], [0.9, "pencil"], [2.8, "loom"], [2.9, "keys"], [4.3, "keys"], [5.6, "blink"]]],
]
## Göz kapakları: her tıkta nereye kadar açılır, sonra nereye düşer.
const LIDS := [[0.42, 0.13], [0.72, 0.34], [1.0, 1.0]]
const LID_WORDS := ["GÖZÜNÜ AÇ", "BİRAZ DAHA", "SON BİR GAYRET"]

const INK := """shader_type canvas_item;
uniform float now = 999.0;
uniform float boil = 0.0;
uniform float wobble = 0.5;
uniform float flip = 0.0;
uniform sampler2D tooth : repeat_enable, filter_linear;
void vertex() {
	float f = boil * 2.399;
	VERTEX += wobble * vec2(sin(VERTEX.y * 0.13 + VERTEX.x * 0.043 + f * 5.1), sin(VERTEX.x * 0.12 - VERTEX.y * 0.05 + f * 3.7));
}
void fragment() {
	float age = now - UV.x;
	if (age < 0.0) { discard; }
	float a = COLOR.a;
	float grain = texture(tooth, (FRAGCOORD.xy + vec2(boil * 37.0, boil * 61.0)) / 256.0).r;
	if (UV.y > 5.0) {
		a *= smoothstep(0.0, 0.16, age);
		COLOR.rgb += (texture(tooth, FRAGCOORD.xy / 256.0).r - 0.5) * 0.09;
	} else {
		float body = 1.0 - UV.y * UV.y;
		a *= smoothstep(grain - 0.22, grain + 0.16, body * 1.15 * (0.35 + 0.65 * a));
	}
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0) - COLOR.rgb, flip);
	COLOR.a = a;
}"""
const GRID := """shader_type canvas_item;
render_mode blend_mul;
uniform vec2 shift = vec2(0.0);
uniform float zoom = 1.0;
uniform sampler2D tooth : repeat_enable, filter_linear;
varying vec2 spot;
void vertex() { spot = VERTEX; }
void fragment() {
	vec2 page = (spot - shift) / zoom;
	vec2 cell = abs(fract(page / 12.0) - 0.5) * 12.0;
	float rule = max(smoothstep(5.55, 5.8, cell.x), smoothstep(5.55, 5.8, cell.y));
	vec3 tone = mix(vec3(1.0), vec3(0.80, 0.875, 0.91), rule * 0.8);
	float margin = 1.0 - smoothstep(0.35, 0.7, abs(page.x - 12.0));
	tone = mix(tone, vec3(0.95, 0.62, 0.58), margin * 0.7);
	float fibre = texture(tooth, spot * 3.0 / 700.0).r * 0.5 + texture(tooth, spot * 3.0 / 256.0).r * 0.5;
	tone *= 0.955 + 0.07 * fibre;
	vec2 far = (spot - vec2(320.0, 180.0)) / vec2(320.0, 180.0);
	tone *= 1.0 - 0.16 * smoothstep(0.75, 1.7, dot(far, far));
	COLOR = vec4(tone, 1.0);
}"""
## Lastik damga: mürekkep her yere değmez.
const RUBBER := """shader_type canvas_item;
uniform sampler2D tooth : repeat_enable, filter_linear;
void fragment() {
	float grain = texture(tooth, FRAGCOORD.xy / 512.0).r * 0.6 + texture(tooth, FRAGCOORD.xy / 200.0).r * 0.4;
	COLOR.a *= smoothstep(0.30, 0.40, grain) * 0.92;
}"""
## Göz kapakları; arkada oyunun kendisi bulanık görünür.
const EYES := """shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform float open = 0.0;
uniform float blur = 1.0;
uniform float beat = 0.0;
varying vec2 spot;
void vertex() { spot = VERTEX; }
void fragment() {
	vec2 far = (spot - vec2(320.0, 180.0)) / vec2(330.0, 180.0);
	float arch = 1.0 - far.x * far.x * (0.75 - 0.45 * open);
	float reach = open * 1.75 * arch;
	// Üst kapaktan sarkan seyrek kirpikler: içeriden bakınca kalın ve bulanık.
	float bend = spot.x + (spot.x - 320.0) * 0.12 * (far.y + reach) / max(reach, 0.2);
	float hair = 1.0 - abs(fract(bend / 19.0 + 0.3 * sin(bend * 0.05)) - 0.5) * 2.0;
	float lash = pow(hair, 9.0) * (0.13 + 0.07 * sin(bend * 0.31)) * smoothstep(0.02, 0.2, open) * (1.0 - smoothstep(0.8, 1.0, open));
	lash *= 1.0 - smoothstep(0.0, 0.05 + 0.5 * reach, far.y);
	float gap = min(reach * 1.05 + far.y - lash, reach * 0.85 - far.y) + 0.012 * sin(spot.x * 0.021 + beat) - 0.05 * (1.0 - step(0.01, open));
	vec3 seen = vec3(0.0);
	float sum = 0.0;
	float wide = blur * 0.03;
	for (int i = 0; i < 44; i++) {
		float a = float(i) * 2.399963 + spot.x * 0.7 + spot.y * 1.3;
		float r = sqrt((float(i) + 0.5) / 44.0) * wide;
		// Göz ışığa alışana kadar her şey çift görünür.
		float twin = i % 3 == 0 ? 0.03 * blur : 0.0;
		seen += texture(screen, SCREEN_UV + vec2(cos(a), sin(a) * 1.777) * r + vec2(twin, 0.0)).rgb;
		sum += 1.0;
	}
	seen = seen / sum * (1.0 + 0.06 * blur);
	float lit = smoothstep(0.0, 0.03 + 0.09 * blur, gap);
	if (open > 0.995) { lit = 1.0; }
	// Kapalı göz kapağından ışık kızıl sızar.
	float glow = 1.0 - smoothstep(0.0, 1.3, length(far * vec2(0.8, 1.0)));
	vec3 lid = vec3(0.028, 0.010, 0.026) + vec3(0.13, 0.022, 0.03) * glow * (0.55 + 0.25 * sin(beat * 1.6) + open) + vec3(0.13, 0.045, 0.04) * smoothstep(-0.07, 0.0, gap + lash) * step(0.01, open) * (1.0 - smoothstep(0.0, 0.02, lash));
	COLOR = vec4(mix(lid, seen, lit), 1.0);
}"""


# Bir katman: kalem ağları ya da bir çizim fonksiyonu.
class Sheet extends Node2D:
	var pieces: Array = []
	var brush := Callable()
	var ink: ShaderMaterial

	func _draw() -> void:
		if brush.is_valid():
			brush.call(self)
		for piece: Array in pieces:
			draw_mesh(piece[0], null, piece[1], piece[2])


var playing := false
var _sheets: Array[Sheet] = []
var _used := 0
var _tooth: Texture2D
var _ink_shader := Shader.new()
var _grid: ShaderMaterial
var _rubber: ShaderMaterial
var _eyes: ShaderMaterial
var _art: Dictionary = {}
var _words: Dictionary[String, Mesh] = {}
var _pages: Dictionary[String, Texture2D] = {}
var _wiper: Mesh
var _pile: Array = []
var _shot := 0
var _t := 0.0
var _length := 1.0
var _cue := 0
var _rest := 0.0
## Elle çizilen dünya saniyede 12 kare oynar, çizgileri saniyede 8 kez titrer.
var _beat := 0.0
var _boil := 0.0
var _flip := 0.0
## Son sahne: kaç tık atıldı (-1: film sürüyor), son tıktan beri geçen süre.
var _clicks := -1
var _since := 0.0
var _hijacked := false
var _awake := 0.0


func _ready() -> void:
	layer = 105
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.28
	noise.fractal_octaves = 2
	_tooth = ImageTexture.create_from_image(noise.get_seamless_image(256, 256))
	_ink_shader.code = INK
	_grid = _look_of(GRID)
	_rubber = _look_of(RUBBER)
	_eyes = _look_of(EYES)


func _look_of(code: String) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = code
	var look := ShaderMaterial.new()
	look.shader = shader
	look.set_shader_parameter("tooth", _tooth)
	return look


# ---------------------------------------------------------------- akış

func play() -> void:
	stop()
	playing = true
	_hijacked = GameManager.cursor_hijacked
	GameManager.cursor_hijacked = true
	_awake = 0.0
	_clicks = -1
	_shot = -1
	AudioManager.music.mood_playing = true
	show()
	_next()


## Hemen keser, haber vermez.
func stop() -> void:
	if not playing:
		return
	playing = false
	hide()
	GameManager.cursor_hijacked = _hijacked
	AudioManager.stop_film()
	AudioManager.music.mood_playing = false
	_art.clear()


func _finish() -> void:
	stop()
	finished.emit()


func _next() -> void:
	_shot += 1
	if _shot >= SHOTS.size():
		_wake()
		return
	# Slop gelince müzik kutusu susar.
	AudioManager.stop_film(SHOTS[_shot][0] in ["paper", "post"])
	_t = 0.0
	_rest = 0.9
	_cue = 0
	_length = SHOTS[_shot][1]
	_render()


## Filmi atlar: doğrudan göz açma sahnesi.
func _wake() -> void:
	_shot = SHOTS.size()
	_clicks = 0
	_since = 0.0
	_t = 0.0
	AudioManager.stop_film()
	AudioManager.play_film("dark")
	_render()


func _process(delta: float) -> void:
	if not playing:
		return
	delta = minf(delta, 0.1)
	_t += delta
	_awake -= delta
	GameManager.cursor_hijacked = _awake <= 0.0
	if _clicks >= 0:
		_since += delta
		if _clicks >= LIDS.size() and _since > 0.75:
			_finish()
			return
	else:
		var cues: Array = SHOTS[_shot][2]
		while _cue < cues.size() and _t >= float(cues[_cue][0]):
			AudioManager.play_film(cues[_cue][1])
			_cue += 1
		if _t >= _length:
			_next()
			return
		_prepare()
	_render()


# Sonraki planların çizimi ve sayfaları önceden, saniyede üç tane kurulur: kalem dünyası 12 kare oynadığı için takılma görünmez.
func _prepare() -> void:
	if _t < _rest:
		return
	_rest = _t + 0.33
	for i in range(_shot, SHOTS.size()):
		var id: String = SOURCES.get(SHOTS[i][0], "")
		if not id.is_empty() and not _art.has(id):
			_kit(id)
			return
	for id: String in GRIDS:
		if not _pages.has(id):
			_page_of(id)
			return


## Hangi plan hangi çizim takımını kullanır.
const SOURCES := {"desk": "desk", "paper": "paper", "post": "post", "prompt": "lonely", "flood": "lonely", "doors": "doors", "rain": "rain", "truck": "street", "sheets": "sheets", "vow": "label"}


func _kit(id: String) -> Dictionary:
	if not _art.has(id):
		_art[id] = Art.new().call(id)
	return _art[id]


func _input(event: InputEvent) -> void:
	if not playing:
		return
	if event is InputEventMouseMotion:
		if event.relative.length_squared() > 0.0:
			_awake = 1.6
	elif not (event is InputEventMouseButton or event is InputEventKey or event is InputEventJoypadButton):
		return
	# Arkadaki menü ve oyun hiçbir şey duymaz.
	get_viewport().set_input_as_handled()
	if event.is_echo():
		return
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		if _clicks >= 0:
			_finish()
		else:
			_wake()
	elif (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or event.is_action_pressed(&"attack"):
		_awake = 1.6
		_click(event is InputEventMouseButton and SKIP.grow(4).has_point(event.position))


func _pointer() -> Vector2:
	return get_viewport().get_mouse_position()


func _click(on_skip: bool) -> void:
	if _clicks >= 0:
		if _clicks < LIDS.size() and _since > 0.3:
			_clicks += 1
			_since = 0.0
			AudioManager.play_film("blink" if _clicks < LIDS.size() else "wake")
	elif on_skip:
		_wake()
	elif _t > 0.4:
		_next()


## Denetim aracı için: planı istenen ana getirir (ses çalmaz).
func debug_seek(id: String, moment: float) -> void:
	for i in SHOTS.size():
		if SHOTS[i][0] == id:
			_shot = i
			_length = SHOTS[i][1]
	_clicks = -1
	_t = moment
	if id == "eyes":
		# Tam kısım tık sayısı, kesir tıktan sonra geçen süre.
		_clicks = int(moment)
		_since = moment - _clicks
	_render()


# ---------------------------------------------------------------- katmanlar

func _render() -> void:
	_used = 0
	_beat = floorf(_t * 12.0) / 12.0
	_boil = floorf(_t * 8.0)
	_flip = 0.0
	if _clicks >= 0:
		_shot_eyes()
	else:
		call("_shot_" + SHOTS[_shot][0])
		_paint(_draw_skip)
	for i in range(_used, _sheets.size()):
		_sheets[i].hide()


func _sheet() -> Sheet:
	if _used == _sheets.size():
		var fresh := Sheet.new()
		fresh.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		fresh.ink = ShaderMaterial.new()
		fresh.ink.shader = _ink_shader
		fresh.ink.set_shader_parameter("tooth", _tooth)
		add_child(fresh)
		# Godot ağın kaydırılmış yerini hesaba katmaz, ekran dışında sanıp hiç çizmeyebilir.
		RenderingServer.canvas_item_set_custom_rect(fresh.get_canvas_item(), true, Rect2(-9999, -9999, 19999, 19999))
		_sheets.append(fresh)
	var sheet := _sheets[_used]
	_used += 1
	sheet.show()
	sheet.queue_redraw()
	return sheet


## Kalemle çizilmiş ağlar: [[ağ, yer, renk], ...]. now: kalem kaçıncı saniyede.
func _drawn(pieces: Array, view := Transform2D.IDENTITY, now := 999.0, wobble := 0.5) -> void:
	var sheet := _sheet()
	sheet.pieces = pieces
	sheet.brush = Callable()
	sheet.transform = view
	sheet.material = sheet.ink
	sheet.ink.set_shader_parameter("now", now)
	sheet.ink.set_shader_parameter("boil", _boil)
	sheet.ink.set_shader_parameter("wobble", wobble)
	sheet.ink.set_shader_parameter("flip", _flip)


func _plate(mesh: Mesh, view := Transform2D.IDENTITY, now := 999.0, tint := Color.WHITE) -> void:
	_drawn([[mesh, Transform2D.IDENTITY, tint]], view, now)


## Düz çizim: çıkartma, yazı, dolgu.
func _paint(brush: Callable, view := Transform2D.IDENTITY, look: Material = null) -> void:
	var sheet := _sheet()
	sheet.pieces = []
	sheet.brush = brush
	sheet.transform = view
	sheet.material = look


func _fill(tint: Color) -> void:
	_paint(func(c: Sheet) -> void: c.draw_rect(FULL, tint))


## Defterin kareleri her şeyin üstüne basılır; kâğıt kamerayla birlikte kayar.
func _page(view := Transform2D.IDENTITY) -> void:
	_grid.set_shader_parameter("shift", view.origin)
	_grid.set_shader_parameter("zoom", view.get_scale().x)
	_paint(func(c: Sheet) -> void: c.draw_rect(FULL, Color.WHITE), Transform2D.IDENTITY, _grid)


## Kamera: focus ekranın ortasında, zoom kadar yakın.
static func _look(focus: Vector2, zoom := 1.0, turn := 0.0) -> Transform2D:
	return Transform2D(turn, Vector2.ONE * zoom, 0.0, MIDDLE) * Transform2D(0.0, -focus)


static func _at(spot: Vector2, turn := 0.0, zoom := Vector2.ONE) -> Transform2D:
	return Transform2D(turn, zoom, 0.0, spot)


func _part(from: float, to: float) -> float:
	return clampf((_t - from) / (to - from), 0.0, 1.0)


func _ease(from: float, to: float) -> float:
	return smoothstep(from, to, _t)


func _rattle(power: float) -> Vector2:
	return Vector2(sin(_t * 91.0) + sin(_t * 57.0), cos(_t * 77.0) + sin(_t * 43.0)) * power * 0.5


# Sayılardan sabit rastgelelik.
static func _dice(n: int, salt := 0) -> float:
	return fposmod(sin(n * 127.1 + salt * 311.7) * 43758.5453, 1.0)


# Çarpıp yerine oturan şey: büyükten küçüğe, hafif sekerek.
static func _slam(age: float, from := 1.9) -> float:
	if age < 0.09:
		return lerpf(from, 0.94, age / 0.09)
	return 1.0 - 0.06 * exp(-(age - 0.09) * 16.0) * cos((age - 0.09) * 46.0)


# ---------------------------------------------------------------- çıkartma ve yazı

const GRIDS := {"kamyon": Vector2i(2, 1), "slop_ucube": Vector2i(3, 1), "yigin": Vector2i(2, 8), "parca": Vector2i(3, 1), "kahraman": Vector2i(6, 1), "makas": Vector2i(2, 1)}


func _page_of(id: String) -> Texture2D:
	if not _pages.has(id):
		_pages[id] = load("res://assets/sprites/%s/%s.png" % ["opening" if GRIDS.has(id) else "cast", id])
	return _pages[id]


## Sayfadan bir kare basar. band: karenin düşeyde hangi parçası (yarımlar için).
func _pic(c: CanvasItem, id: String, frame: int, spot: Vector2, zoom := 2.0 / 3.0, row := 0, tint := Color.WHITE, band := Vector2(0, 1)) -> void:
	var page := _page_of(id)
	var extent := page.get_size() / Vector2(GRIDS.get(id, CastArt.grid(id)))
	var top := Vector2(0, extent.y * band.x)
	var part := extent * Vector2(1, band.y - band.x)
	c.draw_texture_rect_region(page, Rect2(spot + (top - extent * 0.5) * zoom, part * zoom), Rect2(Vector2(frame, row) * extent + top, part), tint)


static func _words_at(c: CanvasItem, text: String, spot: Vector2, size: int, tint: Color, rim := 0, edge := INKED, align := 0.5) -> void:
	var wide := RetroUI.TITLE_FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var from := spot - Vector2(wide * align, 0)
	if rim > 0:
		c.draw_string_outline(RetroUI.TITLE_FONT, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, rim, edge)
	c.draw_string(RetroUI.TITLE_FONT, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


## Kırmızı damga. age < 0 ise yoktur.
func _seal(text: String, spot: Vector2, turn: float, size: int, age: float, view := Transform2D.IDENTITY, tint := Color("d3202a"), rim := Color("fff3e0")) -> void:
	if age < 0.0:
		return
	_paint(func(c: Sheet) -> void:
		var wide := RetroUI.TITLE_FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var box := Rect2(-wide * 0.5 - 10, -size * 0.5 - 8, wide + 18, size + 14)
		c.draw_rect(box, rim, false, 8.0)
		c.draw_rect(box, tint, false, 3.4)
		c.draw_rect(box.grow(-4.5), tint, false, 1.2)
		_words_at(c, text, Vector2(0, size * 0.38), size, tint, 8, rim)
	, view * _at(spot, turn, Vector2.ONE * _slam(age, 2.6)), _rubber)


## Alt yazı: yırtık kâğıt şeridine kurşun kalemle yazılır.
func _caption(text: String, born: float, until := INF, spot := Vector2(320, 338), tint := LEAD) -> void:
	if _t < born or _t > until:
		return
	var key := text + tint.to_html()
	if not _words.has(key):
		_words[key] = Art.caption(text, tint)
	var wide := Pencil.measure(text, 14.0) * 0.5 + 16.0
	var roll := clampf(0.3 + (_t - born) / 0.16, 0.0, 1.0)
	_paint(func(c: Sheet) -> void:
		var edge := PackedVector2Array()
		var reach := wide * roll
		for i in 9:
			edge.append(Vector2(-reach + i * reach * 0.25, -21.0 + 1.4 * _dice(i, 3)))
		for i in 5:
			edge.append(Vector2(reach - 5.0 * (i % 2), -18.0 + i * 6.0))
		for i in 9:
			edge.append(Vector2(reach - i * reach * 0.25, 7.5 + 1.4 * _dice(i, 5)))
		for i in 5:
			edge.append(Vector2(-reach + 5.0 * (i % 2), 6.0 - i * 6.0))
		c.draw_set_transform(Vector2(2, 3))
		c.draw_colored_polygon(edge, Color(INKED, 0.35))
		c.draw_set_transform(Vector2.ZERO)
		c.draw_colored_polygon(edge, Color("fffaf0"))
		c.draw_polyline(edge, Color(LEAD, 0.55), 0.8)
	, _at(spot))
	_plate(_words[key], _at(spot), _t - born - 0.1)


const SKIP := Rect2(566, 7, 66, 16)


func _draw_skip(c: Sheet) -> void:
	var hot := _awake > 0.0 and SKIP.has_point(_pointer())
	c.draw_rect(Rect2(SKIP.position + Vector2(1.5, 2), SKIP.size), Color(INKED, 0.4))
	c.draw_rect(SKIP, RetroUI.ACCENT_AMBER if hot else Color(RetroUI.STICKER, 0.88))
	c.draw_rect(SKIP, INKED, false, 1.0)
	c.draw_string(ThemeDB.fallback_font, SKIP.position + Vector2(0, 11.5), "GEÇ [ESC]", HORIZONTAL_ALIGNMENT_CENTER, SKIP.size.x + 1, 8, INKED)


## Planın sonunda silgi sayfayı siler.
func _wipe() -> void:
	var age := _t - (_length - WIPE)
	if age < 0.0:
		return
	if _wiper == null:
		_wiper = Art.eraser()
	_plate(_wiper, Transform2D.IDENTITY, age)
	_paint(func(c: Sheet) -> void:
		var step := minf(age / WIPE * 8.0, 7.999)
		var side := fposmod(step, 1.0)
		var row := floorf(step)
		var spot := Vector2(lerpf(-60, 700, side if int(row) % 2 == 0 else 1.0 - side), (row + side) * 46.0 - 14.0)
		c.draw_set_transform(spot, -0.5, Vector2.ONE * 1.6)
		c.draw_rect(Rect2(-28, -14, 56, 28), LEAD)
		c.draw_rect(Rect2(-27, -13, 54, 26), Color("f39ab0"))
		c.draw_rect(Rect2(-27, -13, 30, 26), Color("4b78cc"))
		c.draw_rect(Rect2(-27, -13, 54, 5), Color(1, 1, 1, 0.3))
	)


# Slopun arkasında dönen ışınlar.
func _rays(c: CanvasItem, spot: Vector2, reach: float, tints: Array, spin := 0.6, count := 18) -> void:
	for i in count:
		var a := i * TAU / count + _t * spin
		c.draw_colored_polygon(PackedVector2Array([spot, spot + Vector2.from_angle(a) * reach, spot + Vector2.from_angle(a + TAU / count) * reach]), tints[i % tints.size()])


# ---------------------------------------------------------------- planlar: önceki hayat

func _shot_desk() -> void:
	var art := _kit("desk")
	var push := _ease(1.2, 5.6)
	# Son anda kamera masadaki kâğıda dalar.
	var dive := pow(_part(5.05, 5.8), 2.4)
	var view := _look(MIDDLE.lerp(Vector2(398, 176), push).lerp(Vector2(414, 213), clampf(dive * 1.6, 0.0, 1.0)), 1.0 + 0.24 * push + 5.5 * dive)
	_fill(PAPER)
	_plate(art.wall, view, _t)
	_paint(_draw_pane_rain, view)
	_plate(art.cat, view, _t)
	_plate(art.tail, view * _at(Vector2(104, 160), 0.28 * sin(_beat * 2.2)), _t)
	_plate(art.lamp, view, _t)
	_plate(art.table, view, _t)
	if _t > 1.8:
		_paint(_draw_steam, view)
	_plate(art.hero, view * _at(Vector2(0, 0.8 * sin(_beat * 2.4))), _t)
	_plate(art.arm, view * _at(Vector2(306, 168 + 0.8 * sin(_beat * 2.4)), 0.022 * sin(_beat * 11.0) + 0.012 * sin(_beat * 5.0)), _t)
	_plate(art.front, view, _t)
	_page(view)
	_caption("ÖNCEKİ HAYATINDA HER ŞEYİ ELLE ÇİZERDİN.", 0.9, 5.2)


# Camdaki yağmur.
func _draw_pane_rain(c: Sheet) -> void:
	var lines := PackedVector2Array()
	for i in 26:
		var y := fposmod(i * 41.0 + _beat * 190.0, 106.0)
		var x := 60.0 + fposmod(i * 29.7 - y * 0.12, 112.0)
		if y < 92.0:
			lines.append_array([Vector2(x, 50.0 + y), Vector2(x - 1.6, 50.0 + y + 11.0)])
	c.draw_multiline(lines, Color("f4f8ff", 0.75 * _part(1.6, 2.4)), 0.9)


func _draw_steam(c: Sheet) -> void:
	for i in 2:
		var line := PackedVector2Array()
		for k in 9:
			line.append(Vector2(481 + i * 7 + 2.6 * sin(k * 0.9 - _beat * 4.0 + i * 2.0), 184 - k * 3.4))
		c.draw_polyline(line, Color(LEAD, 0.45), 1.0, true)


func _shot_paper() -> void:
	var art := _kit("paper")
	var pet: Pencil = art.pen
	# Çizim dört saniyede biter; kalemin kendi saati buna göre hızlanır.
	const done := 4.0
	var hand: float = _t * float(art.done) / done
	var view := _look(MIDDLE + Vector2(-6, -15), 1.1 - 0.09 * _ease(0.0, 4.0))
	_fill(PAPER)
	_plate(art.bed, view)
	var month := clampi(int(_t / done * 6.0), 0, 5)
	_plate(art.months[month], view, 999.0)
	var hop := maxf(0.0, sin((_t - done - 0.25) * 9.0)) * 5.0 * (1.0 - _part(done + 0.25, done + 1.0)) if _t > done + 0.25 else 0.0
	var alive := view * _at(Vector2(0, -hop))
	_plate(art.pet, alive, hand)
	var blink := _t > done + 0.05 and _t < done + 0.18
	if blink:
		_plate(art.shut, alive)
	# Bitince el sallar.
	if _t > done + 0.3:
		_plate(art.wave, alive * _at(Vector2(302, 160) + Vector2(32, 10) * 2.15, 0.35 * sin(_beat * 10.0)), _t - done - 0.3)
	var away := pow(_part(done, done + 0.5), 2.0)
	var tip := pet.tip(hand).lerp(Vector2(500, 330), away)
	_drawn([[art.hand, _at(tip, 0.05 * sin(_beat * 7.0), Vector2.ONE * 1.12), Color.WHITE]], view * _at(Vector2(170, 130) * away))
	_page(view)
	_caption("BİR TANESİ ALTI AY SÜRERDİ.", 0.5, done)
	_caption("AMA BİTİNCE SANA EL SALLARDI.", done + 0.3)
	_wipe()


func _shot_post() -> void:
	var art := _kit("post")
	var got := _t - 3.3
	var view := _look(MIDDLE, 1.0 + 0.04 * _ease(0.0, 5.0) + (0.03 * exp(-got * 7.0) if got > 0.0 else 0.0))
	_fill(PAPER)
	_plate(art.back, view, _t)
	var buzz := Vector2(sin(_beat * 60.0) * 1.2, 0) if got > 0.0 and got < 0.35 else Vector2.ZERO
	_plate(art.phone, view * _at(buzz), _t * 3.4)
	if got > 0.0:
		var pop := _slam(got, 2.4)
		_plate(art.lit, view * _at(Vector2(268, 189), 0.0, Vector2.ONE * pop) * _at(Vector2(-268, -189)))
	for i in 3:
		_plate(art.days[i], view, _t - 0.9 - i * 0.75)
	_plate(art.likes, view, _t * 1.4)
	if got < 0.0:
		_plate(art.none, view, _t - 0.5)
	else:
		_plate(art.one, view * _at(Vector2(509, 128), 0.06 * sin(_beat * 9.0), Vector2.ONE * _slam(got, 2.6)))
		_plate(art.mom, view, (got - 0.3) * 1.8)
	_plate(art.you, view * _at(Vector2(0, 1.5 * sin(_beat * 2.0) - (5.0 * exp(-got * 5.0) if got > 0.0 else 0.0))), _t * 2.2)
	_page(view)
	_caption("BÜTÜN DÜNYA GÖRSÜN DİYE PAYLAŞTIN.", 0.35, 3.3)
	_caption("BİR BEĞENİ GELDİ. ANNENDEN.", 3.5)
	_wipe()


# ---------------------------------------------------------------- planlar: sloplar

const PROMPT := "bana şirin bir şey yap"


func _shot_prompt() -> void:
	var art := _kit("lonely")
	var hit := _t - 0.55
	var boom := _t - 3.45
	var kick := _rattle(6.0 * exp(-hit * 9.0) if hit > 0.0 else 0.0) + _rattle(9.0 * exp(-boom * 5.0) if boom > 0.0 else 0.0)
	var view := _at(kick)
	_fill(PAPER)
	_plate(art.sheet, view, 2.0 + _t)
	_plate(art.calm if hit < 0.1 else (art.side if boom < 0.0 else art.scared), view * _at(Vector2(sin(_beat * 50.0) * 1.2, 0) if boom > 0.0 else Vector2.ZERO))
	_page(view)
	if hit > 0.0:
		_paint(_draw_app.bind(hit), view * _at(Vector2(438, 176), 0.03, Vector2.ONE * _slam(hit)))
	if boom > 0.0:
		_paint(_draw_star_turn.bind(boom), view)
	_caption("SONRA BİRİ TEK CÜMLE YAZDI.", 0.9, 3.45, Vector2(206, 338))
	_caption("ÜÇ SANİYE SÜRDÜ.", 3.75, INF, Vector2(150, 338))


# Uydurma uygulama: tek kutu, tek düğme.
func _draw_app(c: Sheet, _age: float) -> void:
	var box := Rect2(-160, -128, 320, 232)
	c.draw_rect(Rect2(box.position + Vector2(5, 7), box.size), Color(INKED, 0.45))
	c.draw_rect(box.grow(5), RetroUI.STICKER)
	c.draw_rect(box.grow(2), INKED)
	for i in 16:
		c.draw_rect(Rect2(box.position + Vector2(0, i * 14.5), Vector2(320, 14.6)), Color("b06bff").lerp(HOT, i / 15.0))
	c.draw_rect(Rect2(-160, -128, 320, 24), INKED)
	_words_at(c, "SLOPMATİK 3000", Vector2(-150, -111), 14, SUN, 0, INKED, 0.0)
	for i in 3:
		c.draw_rect(Rect2(112 + i * 15, -121, 11, 11), [LIME, SUN, HOT][i])
	# Yazılan cümle
	c.draw_rect(Rect2(-146, -92, 292, 34), INKED)
	c.draw_rect(Rect2(-144, -90, 288, 30), Color.WHITE)
	var typed := clampi(int((_t - 1.0) * 20.0), 0, PROMPT.length())
	var caret := "|" if fmod(_t, 0.4) < 0.2 and _t < 2.35 else ""
	_words_at(c, PROMPT.left(typed) + caret, Vector2(-136, -70), 15, INKED, 0, INKED, 0.0)
	var pressed := _t > 2.3 and _t < 2.5
	var button := Rect2(-70, -46 + (3 if pressed else 0), 140, 30)
	c.draw_rect(Rect2(-72, -48, 144, 37), INKED)
	c.draw_rect(button, LIME if not pressed else LIME.darkened(0.25))
	c.draw_rect(Rect2(button.position, Vector2(140, 5)), Color(1, 1, 1, 0.55))
	_words_at(c, "ÜRET", button.position + Vector2(70, 22), 18, INKED)
	# Üç saniye
	c.draw_rect(Rect2(-146, 2, 292, 26), INKED)
	var run := _part(2.45, 3.45)
	for i in int(run * 24.0):
		c.draw_rect(Rect2(-143 + i * 12, 5, 11, 20), Color.from_hsv(fposmod(i / 24.0 - _t * 0.6, 1.0), 0.75, 1.0))
	_words_at(c, "" if _t < 2.45 else ("%d SN" % clampi(1 + int(run * 3.0), 1, 3)), Vector2(0, 21), 16, Color.WHITE, 6)
	_words_at(c, "parmak ekleniyor..." if run > 0.5 else ("ruh çıkarılıyor..." if run > 0.0 else "çizim bilmek gerekmez"), Vector2(0, 52), 12, Color("fff3fb"))
	_words_at(c, "31.000.000 kişi kullanıyor", Vector2(0, 88), 10, Color("ffd0ec"))


static func _count(amount: float) -> String:
	var digits := str(int(amount))
	var out := ""
	for i in digits.length():
		if i > 0 and (digits.length() - i) % 3 == 0:
			out += "."
		out += digits[i]
	return out


# Slop Ucube'nin sahneye çıkışı ve çıldıran sayaç.
func _draw_star_turn(c: Sheet, age: float) -> void:
	var spot := Vector2(452, 158)
	var grow := _slam(age, 0.2)
	c.draw_set_transform(spot, 0.0, Vector2.ONE * grow)
	_rays(c, Vector2.ZERO, 178, [Color(SUN, 0.95), Color(CYAN, 0.95)], 1.2)
	c.draw_circle(Vector2.ZERO, 96, Color.WHITE)
	c.draw_circle(Vector2.ZERO, 91, HOT.lerp(SUN, 0.5 + 0.5 * sin(_t * 9.0)))
	c.draw_set_transform(spot + Vector2(0, -5 - 5.0 * absf(sin(_t * 7.0))), 0.07 * sin(_t * 7.0), Vector2.ONE * grow * Vector2(1.0 + 0.03 * sin(_t * 14.0), 1.0))
	_pic(c, "slop_ucube", 2 if fmod(_t, 0.9) > 0.5 else 0, Vector2.ZERO, 4.0 / 3.0)
	c.draw_set_transform(Vector2.ZERO)
	_hearts(c, Vector2(452, 260), 22, age)
	_counter(c, Vector2(452, 300), 31e6 * pow(clampf(age / 1.5, 0.0, 1.0), 3.0), 30)


func _hearts(c: CanvasItem, from: Vector2, count: int, age: float) -> void:
	for i in count:
		var up := fposmod(age * (0.55 + 0.3 * _dice(i)) + _dice(i, 2), 1.0)
		if age < _dice(i, 2) * 0.6:
			continue
		var spot := from + Vector2((_dice(i, 4) - 0.5) * 330.0 + 12.0 * sin(up * 9.0 + i), 40 - 330.0 * up)
		_heart(c, spot, 5.0 + 5.0 * _dice(i, 5), Color(1.0, 0.16, 0.35, 1.0 - up * up))


static func _heart(c: CanvasItem, spot: Vector2, r: float, tint: Color) -> void:
	var line := PackedVector2Array()
	for i in 15:
		var a := i * TAU / 15.0
		line.append(spot + Vector2(1.05 * pow(sin(a), 3.0), -(0.85 * cos(a) - 0.32 * cos(2.0 * a) - 0.12 * cos(3.0 * a))) * r)
	c.draw_colored_polygon(line, tint)


func _counter(c: CanvasItem, spot: Vector2, amount: float, size: int) -> void:
	c.draw_set_transform(spot, 0.03 * sin(_t * 31.0), Vector2.ONE * (1.0 + 0.04 * sin(_t * 40.0)))
	_words_at(c, _count(amount), Vector2(0, 0), size, SUN, 14, INKED)
	_words_at(c, "BEĞENİ", Vector2(0, 21), 13, Color.WHITE, 8, HOT.darkened(0.3))
	c.draw_set_transform(Vector2.ZERO)


# Yığının sırası: önce uzaklar, en son senin çizimin.
func _stack() -> Array:
	if _pile.is_empty():
		for row in 7:
			for column in 11:
				for coat in 2:
					var n := row * 100 + column * 2 + coat
					var spot := Vector2(column * 64.0 + (32.0 if row % 2 == 1 else 0.0) - 8.0 + 26.0 * (_dice(n) - 0.5) + coat * 30.0, row * 58.0 + 8.0 + 22.0 * (_dice(n, 1) - 0.5) + coat * 26.0)
					var guard := 1.0 - clampf(spot.distance_to(Vector2(150, 176)) / 175.0, 0.0, 1.0)
					_pile.append([_dice(n, 2) * 0.62 + guard * 1.1 + coat * 0.16, spot, (_dice(n, 3) - 0.5) * 0.9, int(_dice(n, 4) * 11.0), 0.95 + 0.4 * _dice(n, 5)])
		_pile.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		# Geliş anları: önce tek tük, sonra sağanak.
		for i in _pile.size():
			_pile[i][0] = 0.25 + 2.95 * pow(float(i) / _pile.size(), 0.62)
	return _pile


func _shot_flood() -> void:
	var art := _kit("lonely")
	var view := _at(_rattle(1.5 + 3.0 * _part(1.0, 3.0)))
	_fill(PAPER)
	_plate(art.sheet, view)
	_plate(art.scared, view * _at(Vector2(sin(_beat * 50.0) * 1.6, 0)))
	_page(view)
	_paint(_draw_app.bind(1.0), view * _at(Vector2(438, 176), 0.03))
	_paint(_draw_star_turn.bind(2.0 + _t), view)
	_paint(_draw_pile, view)
	if _t > 3.45:
		_paint(func(c: Sheet) -> void:
			c.draw_set_transform(MIDDLE + Vector2(0, 14), -0.05, Vector2.ONE * _slam(_t - 3.45, 3.0))
			_words_at(c, "31 MİLYON", Vector2.ZERO, 74, SUN, 30, INKED)
			_words_at(c, "31 MİLYON", Vector2(0, -3), 74, Color.WHITE.lerp(SUN, 0.35), 0)
		, view)
	_caption("SONRA HERKES YAZDI.", 0.2, 2.6)


func _draw_pile(c: Sheet) -> void:
	for i in _stack().size():
		var one: Array = _pile[i]
		var age: float = _t - one[0]
		if age < 0.0:
			break
		var zoom: float = one[4] * _slam(age, 2.2)
		var kind: int = one[3]
		if kind < 8:
			c.draw_set_transform(one[1] + Vector2(4, 6), one[2], Vector2.ONE * zoom)
			_pic(c, "yigin", int(_t * 6.0 + i) % 2, Vector2.ZERO, 1.0, kind, Color(0, 0, 0, 0.35))
		c.draw_set_transform(one[1], one[2], Vector2.ONE * zoom)
		if kind < 8:
			_pic(c, "yigin", int(_t * 6.0 + i) % 2, Vector2.ZERO, 1.0, kind)
		elif kind == 8:
			_pic(c, "slop_ucube", int(_t * 3.0 + i) % 3, Vector2.ZERO, 0.8)
		elif kind == 9:
			_pic(c, "boss", 5 if int(_t * 4.0 + i) % 2 == 0 else 0, Vector2.ZERO, 0.8, i % 5)
		else:
			_pic(c, "kamyon", int(_t * 5.0 + i) % 2, Vector2.ZERO, 0.52)
	c.draw_set_transform(Vector2.ZERO)


# ---------------------------------------------------------------- planlar: kapılar

func _shot_doors() -> void:
	var art := _kit("doors")
	var slide := 660.0 * (_ease(1.95, 2.2) + _ease(4.05, 4.3))
	var thud := 0.0
	for blow: float in [1.05, 3.15, 5.25]:
		if _t > blow:
			thud = 7.0 * exp(-(_t - blow) * 9.0)
	var view := _at(Vector2(-slide, 0) + _rattle(thud))
	var second := view * _at(Vector2(660, 0))
	var third := view * _at(Vector2(1320, 0))
	_fill(PAPER)
	_plate(art.hall, view, 0.8 + _t * 5.0)
	_plate(art.mail, second, (_t - 1.9) * 5.0)
	_plate(art.shop, third, (_t - 4.0) * 7.0)
	_paint(func(c: Sheet) -> void:
		c.draw_rect(Rect2(234, 60, 173, 130), HOT)
		for i in 9:
			var a := i * TAU / 9.0 + _t * 0.8
			for piece in Geometry2D.intersect_polygons(PackedVector2Array([Vector2(320, 125), Vector2(320, 125) + Vector2.from_angle(a) * 160.0, Vector2(320, 125) + Vector2.from_angle(a + 0.35) * 160.0]), PackedVector2Array([Vector2(234, 60), Vector2(407, 60), Vector2(407, 190), Vector2(234, 190)])):
				c.draw_colored_polygon(piece, SUN)
		_pic(c, "slop_ucube", 0 if fmod(_t, 1.0) < 0.7 else 1, Vector2(320, 127), 0.9)
		c.draw_rect(Rect2(262, 196, 116, 10), Color("fffdf6"))
		_words_at(c, "31 MİLYON BEĞENİ", Vector2(320, 204), 8, INKED)
	, view)
	# Rafta senin Ucube'nin kopyaları
	_paint(func(c: Sheet) -> void:
		for i in 12:
			var spot := Vector2(366 + (i % 4) * 66, 88 + floorf(i / 4.0) * 80.0)
			var age := _t - 4.35 - i * 0.045
			if age < 0.0:
				continue
			c.draw_set_transform(spot, 0.0, Vector2.ONE * _slam(age, 1.8))
			_pic(c, "slop_ucube", 1 if int(_t * 5.0 + i * 1.7) % 7 == 0 else 0, Vector2(0, -3), 0.48)
			c.draw_rect(Rect2(-17, 27, 34, 11), SUN)
			c.draw_rect(Rect2(-17, 27, 34, 11), INKED, false, 0.8)
			_words_at(c, "0,99", Vector2(0, 36), 8, INKED)
		c.draw_set_transform(Vector2.ZERO)
	, third)
	if _t > 2.6 and _t < 4.4:
		_paint(_draw_moth, second)
	_page(view)
	_seal("DUVAR DOLU", Vector2(330, 150), -0.16, 46, _t - 1.05, view)
	_seal("GEREK KALMADI", Vector2(336, 236), 0.1, 42, _t - 3.15, second)
	_seal("KOPYA SENSİN", Vector2(172, 166), -0.2, 36, _t - 5.25, third)
	_caption("GALERİYE GÖTÜRDÜN.", 0.15, 1.95)
	_caption("MÜŞTERİN YAZDI.", 2.25, 4.05)
	_caption("TARZINI DA ALDILAR.", 4.35)
	_wipe()


# Boş cüzdandan çıkan güve.
func _draw_moth(c: Sheet) -> void:
	var age := _t - 2.6
	var spot := Vector2(96 + 26.0 * sin(_beat * 5.0), 208 - 74.0 * age / 1.8)
	var flap := 0.5 + absf(sin(_beat * 26.0))
	for side: int in [-1, 1]:
		c.draw_colored_polygon(PackedVector2Array([spot, spot + Vector2(side * 13 * flap, -9), spot + Vector2(side * 10 * flap, 6)]), Color("d9c7a0"))
		c.draw_polyline(PackedVector2Array([spot, spot + Vector2(side * 13 * flap, -9), spot + Vector2(side * 10 * flap, 6), spot]), LEAD, 1.0)
	c.draw_line(spot + Vector2(0, -5), spot + Vector2(0, 6), LEAD, 2.4)


# ---------------------------------------------------------------- planlar: o gece

func _shot_rain() -> void:
	var art := _kit("rain")
	var halt := _ease(3.55, 3.95)
	var walk := minf(_t, 3.75)
	var glare := pow(_part(3.3, 5.1), 1.6)
	var view := _look(Vector2(320, 186) + _rattle(3.0 * glare), 1.04 + 0.12 * _ease(0.0, 5.0))
	var pace := floorf(walk * 12.0) / 12.0
	_fill(Color("6f78a0"))
	_paint(func(c: Sheet) -> void:
		for i in 9:
			c.draw_rect(Rect2(-60, -40 + i * 34, 760, 35), Color("39406a").lerp(Color("8e96bb"), i / 8.0))
	, view)
	_plate(art.far, view * _at(Vector2(-walk * 16.0, 0)), 9.0)
	_paint(func(c: Sheet) -> void:
		# Sloplar sokağı da kaplamış.
		for item: Array in [[262, 118, 0.78, "slop_ucube", 0], [520, 142, 0.72, "yigin", 6], [664, 116, 0.72, "yigin", 3], [40, 150, 0.7, "yigin", 1]]:
			var spot := Vector2(item[0], item[1])
			c.draw_rect(Rect2(spot - Vector2(36, 44), Vector2(72, 88)), INKED)
			c.draw_rect(Rect2(spot - Vector2(34, 42), Vector2(68, 84)), Color("b83f8c"))
			_pic(c, item[3], 0, spot + Vector2(0, -4), item[2] * 0.86, item[4], Color(0.78, 0.76, 0.9))
			c.draw_rect(Rect2(spot + Vector2(-34, 32), Vector2(68, 10)), Color("d8b53a"))
			_words_at(c, "31 MİLYON", spot + Vector2(0, 40), 8, INKED)
	, view * _at(Vector2(-walk * 16.0, 0)))
	_plate(art.road, view * _at(Vector2(-walk * 58.0, 0)), 9.0)
	_plate(art.post, view * _at(Vector2(520.0 - walk * 58.0, 234)), 9.0)
	# Kaldırımdaki yansıma ve gölge
	var hip := Vector2(262, 214 + 2.2 * absf(sin(pace * 5.4)) * (1.0 - halt))
	_paint(func(c: Sheet) -> void:
		c.draw_set_transform(Vector2(262 - 60.0 * glare, 274), 0.0, Vector2(1.0 + 2.2 * glare, 0.18))
		c.draw_circle(Vector2.ZERO, 46, Color("141530", 0.6))
	, view)
	var swing := 0.52 * sin(pace * 5.4) * (1.0 - halt)
	_drawn([[art.leg, _at(hip + Vector2(4, 0), swing), Color(0.72, 0.72, 0.82)], [art.leg, _at(hip + Vector2(-4, 0), -swing), Color.WHITE]], view)
	_plate(art.body, view * _at(hip, 0.03 * sin(pace * 5.4) - 0.1 * halt))
	_paint(_draw_rain.bind(1.0), view)
	if glare > 0.0:
		_paint(func(c: Sheet) -> void:
			for i in 5:
				var wide := (60.0 + i * 46.0) * (0.4 + glare)
				c.draw_colored_polygon(PackedVector2Array([Vector2(700, 214), Vector2(-60, 214 - wide), Vector2(-60, 214 + wide)]), Color(1.0, 0.95, 0.66, 0.17 * glare))
			for i in 4:
				c.draw_circle(Vector2(650, 214), (40.0 + i * 60.0) * glare, Color(1.0, 0.97, 0.8, 0.3 * glare))
		, view)
	_page(view)
	_caption("YAĞMUR YAĞIYORDU.", 0.2, 1.9)
	_caption("MONTUNU ÇİZİMLERİNE GİYDİRDİN.", 1.95)
	var burn := pow(_part(4.75, 5.2), 2.0)
	if burn > 0.0:
		_fill(Color(1, 1, 0.94, burn))


# Kalem çizgisi gibi yağmur; sıçramalar yerde halka olur.
func _draw_rain(c: Sheet, power: float) -> void:
	var near := PackedVector2Array()
	var far := PackedVector2Array()
	for i in 110:
		var y := fposmod(i * 53.0 + _beat * (560.0 + 90.0 * (i % 3)), 420.0) - 40.0
		var x := fposmod(i * 97.3 - y * 0.24, 720.0) - 40.0
		if i % 3 == 0:
			near.append_array([Vector2(x, y), Vector2(x - 5, y + 21)])
		else:
			far.append_array([Vector2(x, y), Vector2(x - 3, y + 12)])
	c.draw_multiline(far, Color("e6ecff", 0.45 * power), 0.9)
	c.draw_multiline(near, Color("ffffff", 0.7 * power), 1.3)
	for i in 14:
		var age := fposmod(_beat * 2.4 + _dice(i), 1.0)
		var spot := Vector2(_dice(i + int(_beat * 2.4 + _dice(i)) * 17, 2) * 640.0, 268 + _dice(i, 3) * 40.0)
		c.draw_set_transform(spot, 0.0, Vector2(1, 0.35))
		c.draw_arc(Vector2.ZERO, 3.0 + 9.0 * age, 0, TAU, 10, Color(1, 1, 1, 0.7 * (1.0 - age)), 1.0)
	c.draw_set_transform(Vector2.ZERO)


const STOP := 2.3
const BLOW := 3.5


func _shot_truck() -> void:
	var art := _kit("street")
	var frozen := _t >= STOP
	if _t >= BLOW:
		_burst(_t - BLOW)
		return
	var near := 0.05 + 0.62 * pow(_part(0.0, STOP), 2.6)
	var power := pow(_part(0.4, STOP), 2.0)
	var focus := Vector2(320, 186)
	var view := _look(focus + (_rattle(5.0 * power) if not frozen else Vector2.ZERO), 1.02 + 0.1 * power + (0.05 * (1.0 - exp(-(_t - STOP) * 2.0)) if frozen else 0.0))
	if frozen:
		_flip = 1.0
		_boil = 3.0
	_fill(Color("8f97b6") if not frozen else Color("0b0a14"))
	_plate(art.street, view)
	_paint(func(c: Sheet) -> void:
		var zoom := near * 2.1
		var base := 152.0 + 248.0 * near
		var spot := Vector2(320.0 + 48.0 * near, base - 108.0 * zoom)
		for side: int in [-1, 1]:
			var lamp := spot + Vector2(side * 72, 56) * zoom
			for i in 4:
				c.draw_circle(lamp, (22.0 + i * 20.0) * (0.5 + zoom), Color(1.0, 0.96, 0.7, 0.13))
			if not frozen:
				c.draw_colored_polygon(PackedVector2Array([lamp, Vector2(320 + side * 330, 420), Vector2(320 - side * 40, 420)]), Color(1.0, 0.95, 0.65, 0.16))
		var hop := absf(sin(_t * 21.0)) * 4.0 * zoom if not frozen else 0.0
		_pic(c, "kamyon", 1 if _t > 0.75 else 0, spot - Vector2(0, hop), zoom)
	, view)
	if frozen:
		_paint(_draw_speed, view)
	_plate(art.you, view * _at(Vector2(212, 332), 0.0, Vector2.ONE * (1.0 + 0.04 * power)))
	if not frozen:
		_paint(_draw_rain.bind(0.8), view)
	else:
		_paint(func(c: Sheet) -> void:
			var held := PackedVector2Array()
			for i in 60:
				var spot := Vector2(_dice(i) * 660.0, _dice(i, 1) * 380.0)
				held.append_array([spot, spot + Vector2(-3, 13)])
			c.draw_multiline(held, Color(1, 1, 1, 0.55), 1.0)
		, view)
	_page(view)
	if _t > 0.75:
		_paint(func(c: Sheet) -> void:
			var age := _t - 0.75
			var still := frozen
			for side: int in [-1, 1]:
				c.draw_set_transform(Vector2(324 + side * 232, 92 + side * 24) + (Vector2.ZERO if still else _rattle(4.0)), side * -0.2, Vector2.ONE * _slam(age, 2.4) * (1.0 + 0.25 * power))
				_words_at(c, "DAAAT!", Vector2.ZERO, 34, SUN if side < 0 else CYAN, 16, INKED)
		)
	_flip = 0.0
	_caption("SLOP KAMYONU FREN YAPMAZ.", STOP + 0.15)


# Donmuş anın hız çizgileri.
func _draw_speed(c: Sheet) -> void:
	for i in 46:
		var a := i * TAU / 46.0 + 0.09 * _dice(i)
		var from := 196.0 + 60.0 * _dice(i, 1)
		var ray := Vector2.from_angle(a)
		c.draw_colored_polygon(PackedVector2Array([MIDDLE + ray * from, MIDDLE + Vector2.from_angle(a + 0.03) * 460.0, MIDDLE + Vector2.from_angle(a - 0.03) * 460.0]), Color(1, 1, 1, 0.85))


# Çarpma anı görünmez; yalnızca kâğıtlar uçar.
func _burst(age: float) -> void:
	var art := _kit("sheets")
	_fill(PAPER)
	var pieces := []
	for i in 210:
		var a := _dice(i) * TAU
		var power := 90.0 + 560.0 * _dice(i, 1)
		var out := 1.0 - exp(-age * (1.6 + _dice(i, 2)))
		var spot := Vector2(320, 230) + Vector2(cos(a) * power * 1.15, sin(a) * power * 0.62 - 150.0) * out + Vector2(0, 60.0 * age * age)
		var tumble := cos(age * (5.0 + 6.0 * _dice(i, 3)) + i)
		pieces.append([art.small[i % 7], _at(spot, a + age * (3.0 * _dice(i, 4) - 1.5) * 2.0, Vector2(tumble if absf(tumble) > 0.12 else 0.12, 1.0) * (0.55 + 0.9 * _dice(i, 5)) * minf(1.0, 0.3 + age * 5.0)), Color.WHITE])
	_drawn(pieces)
	_page()
	_fill(Color(1, 1, 1, 1.0 - clampf(age / 0.45, 0.0, 1.0)))


# ---------------------------------------------------------------- planlar: sessizlik

func _shot_sheets() -> void:
	var art := _kit("sheets")
	var view := _look(MIDDLE, 1.0 + 0.06 * _ease(1.0, 5.0))
	_fill(PAPER)
	var back := []
	var front := []
	for i in 40:
		var born := _dice(i, 1) * 3.4 - 1.2
		var age := _t - born
		var rest := 60.0 + _dice(i, 2) * 270.0
		var fall := minf(rest, -60.0 + age * (70.0 + 40.0 * _dice(i, 3)))
		var landed := fall >= rest
		var x := _dice(i, 4) * 700.0 - 30.0
		if absf(x - 320.0) < 130.0:
			x += 230.0 * signf(x - 320.0 + 0.01)
		var sway := 0.0 if landed else sin(age * 2.6 + i) * 16.0
		var spin := (_dice(i, 5) - 0.5) * 2.0 + (0.0 if landed else 0.35 * cos(age * 2.6 + i))
		var lean := Vector2(1.0, 0.78) if landed else Vector2(1.0, 0.55 + 0.4 * absf(cos(age * 2.0 + i)))
		var piece := [art.small[i % 7], _at(Vector2(x + sway, fall), 0.0, lean) * _at(Vector2.ZERO, spin, Vector2.ONE * (0.8 + 0.5 * _dice(i, 6))), Color.WHITE]
		(back if i % 4 != 0 else front).append(piece)
	_drawn(back, view)
	# Ucube'nin sayfası ortaya iner.
	var down := _part(0.3, 1.75)
	var drop := 1.0 - pow(1.0 - down, 2.0)
	var spot := Vector2(320 + 44.0 * sin(down * 9.0) * (1.0 - down), lerpf(-150.0, 164.0, drop))
	var place := view * _at(spot, 0.2 * cos(down * 9.0) * (1.0 - down) - 0.03, Vector2(1.0, lerpf(0.72, 1.0, down)))
	_plate(art.big, place)
	_plate(art.pet, place)
	var open := _t > 2.15 and not (_t > 3.7 and _t < 3.83)
	_plate(art.eyes if open else art.shut, place)
	if _t > 2.45:
		_plate(art.wave, place * _at(Vector2(44, 16), 0.38 * sin(_beat * 7.5)), (_t - 2.45) * 3.0)
	var roll := 1.0 - pow(1.0 - _part(0.7, 2.3), 2.0)
	_plate(art.stub, view * _at(Vector2(lerpf(700, 468, roll), 282), -0.12))
	_drawn(front, view)
	_page(view)
	_caption("BİR TEK O EL SALLADI.", 2.5, 5.1)
	# Kalem bütün sayfayı karalar.
	var dark := _t - 5.05
	if dark > 0.0:
		if not _art.has("night"):
			_art["night"] = {"mesh": Art.blackout()}
		_plate(_art.night.mesh, Transform2D.IDENTITY, dark)
		_fill(Color(VOID, _part(5.6, 5.9)))


# ---------------------------------------------------------------- planlar: makine

## Denemeler: [birleşme anı, üst sayfa, kare, alt sayfa, kare, hüküm, damga anı, atılma anı]
const TRIES := [
	[1.4, "parca", 0, "orb_cay", 0, "ÇOK PARMAK", 1.8, 2.4],
	[3.05, "parca", 1, "orb_tost", 0, "GÖZ SAYISI: 5", 3.4, 3.95],
	[4.5, "parca", 2, "orb_fare", 0, "TELİF HAKKI", 4.8, 5.25],
	[5.7, "orb_bsod", 0, "orb_kavanoz", 0, "OLMADI", 5.95, 6.35],
	[7.45, "kahraman", 0, "kahraman", 0, "İDARE EDER", 8.8, 99.0],
]
## Rayda sırasını bekleyen parçalar.
const SPARES := ["orb_disket", "orb_modem", "orb_tup", "orb_ram", "orb_kaset", "orb_usb", "orb_mp3", "orb_cd", "orb_sunucu", "orb_kumanda"]
## Kesim çizgisinin yüksekliği ve makinedeki büyütme.
const CUT := 172.0
const BIG := 8.0 / 3.0
const LOGS := [[0.0, "en çok beğenilen parçalar aranıyor..."], [1.9, "parmak fazla. daha fazla parmak deneniyor..."], [3.45, "göz eklendi. göz eklendi. göz eklendi."], [4.85, "telif kontrolü atlanıyor..."], [6.0, "elde kalanlar birleştiriliyor..."], [7.5, "neyse ne."], [8.85, "beden hazır. iade edilmez."]]


func _shot_maker() -> void:
	var thud := 0.0
	for one: Array in TRIES:
		if _t > one[0]:
			thud = 8.0 * exp(-(_t - one[0]) * 11.0)
	var view := _at(_rattle(thud))
	_fill(VOID)
	_paint(_draw_machine, view)
	for i in TRIES.size():
		_paint(_draw_try.bind(i), view)
	for one: Array in TRIES:
		if _t < one[7]:
			var good: bool = one[7] > 90.0
			_seal(one[5], Vector2(320, CUT + 62), -0.12, 28, _t - one[6], view, Color("ff3b3b") if not good else Color("5ee06a"), VOID)
	_paint(_draw_console)


func _draw_machine(c: Sheet) -> void:
	# Boşluğun hafif ızgarası
	var net := PackedVector2Array()
	for i in 27:
		net.append_array([Vector2(i * 24 + 8, 0), Vector2(i * 24 + 8, 360)])
	for i in 15:
		net.append_array([Vector2(0, i * 24 + 4), Vector2(640, i * 24 + 4)])
	c.draw_multiline(net, Color("1a1430"), 1.0)
	c.draw_circle(Vector2(320, CUT), 150, Color("221642", 0.7))
	c.draw_circle(Vector2(320, CUT), 110, Color("33205e", 0.7))
	# İki ray: üst yarımlar sağdan, alt yarımlar soldan akar.
	for side: int in [-1, 1]:
		var y := CUT + side * 78.0
		c.draw_rect(Rect2(0, y - 1.5, 640, 3), Color("4a3a78"))
		for i in 18:
			var x := fposmod(i * 38.0 - side * _t * -60.0, 684.0) - 22.0
			c.draw_rect(Rect2(x, y - 4, 10, 8), Color("6a55a8"))
	# Sıradaki adaylar soluk durur.
	for i in 10:
		var x := fposmod(i * 92.0 - _t * 84.0, 920.0) - 140.0
		if absf(x - 320.0) > 104.0:
			_pic(c, SPARES[i], 0, Vector2(x, CUT - 14), 4.0 / 3.0, 0, Color(0.5, 0.46, 0.72, 0.8), Vector2(0, 0.5))
		x = fposmod(i * 92.0 + _t * 84.0, 920.0) - 140.0
		if absf(x - 320.0) > 104.0:
			_pic(c, SPARES[(i * 3 + 4) % 10], 0, Vector2(x, CUT + 14), 4.0 / 3.0, 0, Color(0.5, 0.46, 0.72, 0.8), Vector2(0.5, 1))
	# Kesim çizgisi ve makas
	for i in 40:
		c.draw_rect(Rect2(i * 17 + fposmod(_t * 20.0, 17.0) - 17, CUT - 1, 10, 2), Color(1, 1, 1, 0.55))
	c.draw_set_transform(Vector2(190, CUT))
	_pic(c, "makas", int(_t * 6.0) % 2, Vector2.ZERO, 1.0)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_rect(Rect2(418, CUT - 29, 82, 17), VOID)
	c.draw_rect(Rect2(418, CUT + 13, 82, 17), VOID)
	_words_at(c, "ÜST YARIM", Vector2(424, CUT - 16), 12, SUN, 6, VOID, 0.0)
	_words_at(c, "ALT YARIM", Vector2(424, CUT + 26), 12, CYAN, 6, VOID, 0.0)


func _draw_try(c: Sheet, i: int) -> void:
	var one: Array = TRIES[i]
	var meet: float = one[0]
	var gone: float = one[7]
	var last := i == TRIES.size() - 1
	# Yeni parçalar eskisi atılınca yola çıkar.
	var start: float = float(TRIES[i - 1][7]) if i > 0 else 0.45
	var into := 0.42 if not last else 0.75
	if _t < start or _t > gone + 0.7:
		return
	var zoom := BIG if not last else BIG * 0.5
	# Yarımlar iki yandan gelir, arada bir boşlukla durur, sonra ŞLAK diye kapanır.
	var ride := 1.0 - pow(1.0 - clampf((_t - start) / into, 0.0, 1.0), 3.0)
	var close := clampf((_t - meet + 0.07) / 0.07, 0.0, 1.0)
	var gap := lerpf(30.0, 0.0, close * close)
	var age := _t - meet
	var pinch := 1.0 + (0.16 * exp(-age * 12.0) * cos(age * 40.0) if age > 0.0 else 0.0)
	var throw_ := maxf(0.0, _t - gone)
	var top := Vector2(lerpf(760, 320, ride), CUT - gap) + Vector2(150, -330) * throw_ + Vector2(0, 520) * throw_ * throw_
	var low := Vector2(lerpf(-120, 320, ride), CUT + gap) + Vector2(-150, -180) * throw_ + Vector2(0, 760) * throw_ * throw_
	var frame: int = one[2]
	var body := 0.0
	if last:
		# Beden hazır: önce uyur, sonra şaşırır, sonra üzülür.
		frame = 0 if _t < 7.95 else (5 if _t < 8.6 else (2 if fmod(_t, 1.3) > 1.18 else 1))
		body = 3.0 * sin(_t * 3.0) * _part(7.95, 8.4)
	c.draw_set_transform(top + Vector2(0, body), 4.0 * throw_, Vector2(1.0 / pinch, pinch))
	_pic(c, one[1], frame, Vector2.ZERO, zoom, 0, Color.WHITE, Vector2(0, 0.5))
	c.draw_set_transform(low + Vector2(0, body), -3.0 * throw_, Vector2(1.0 / pinch, pinch))
	_pic(c, one[3], frame if last else int(one[4]), Vector2.ZERO, zoom, 0, Color.WHITE, Vector2(0.5, 1))
	c.draw_set_transform(Vector2.ZERO)
	if gap > 0.0 and ride > 0.9:
		# Birleşecek kenarlar parlar.
		c.draw_rect(Rect2(248, CUT - gap - 1.5, 144, 3), Color(SUN, 0.9))
		c.draw_rect(Rect2(248, CUT + gap - 1.5, 144, 3), Color(CYAN, 0.9))
		for k in 3:
			var hop := fposmod(_t * 3.0 + k / 3.0, 1.0)
			for side: int in [-1, 1]:
				var tip := Vector2(284 + k * 36, CUT + side * (gap - 5.0 - 9.0 * hop))
				c.draw_colored_polygon(PackedVector2Array([tip + Vector2(-5, side * 7), tip + Vector2(5, side * 7), tip]), Color(1, 1, 1, 0.9 * (1.0 - hop)))
	if age > 0.0 and age < 0.4:
		var flash := 1.0 - age / 0.4
		c.draw_rect(Rect2(320 - 200 * (1.2 - flash), CUT - 4 * flash, 400 * (1.2 - flash), 8 * flash), Color(1, 1, 1, flash))
		for k in 18:
			var ray := Vector2.from_angle(k * TAU / 18.0 + 0.1)
			c.draw_line(Vector2(320, CUT) + ray * (74.0 + 60.0 * age), Vector2(320, CUT) + ray * (84.0 + 260.0 * age), Color(SUN, flash), 3.0)
	if age > 0.0 and age < 0.75 and throw_ <= 0.0:
		c.draw_set_transform(Vector2(462, CUT - 66), 0.16, Vector2.ONE * _slam(age, 2.6))
		_words_at(c, "ŞLAK!", Vector2.ZERO, 40, SUN, 18, INKED)
		c.draw_set_transform(Vector2.ZERO)
	if last and _t > 9.1:
		c.draw_set_transform(Vector2(478, CUT - 62), 0.0, Vector2.ONE * _slam(_t - 9.1, 0.4))
		c.draw_colored_polygon(PackedVector2Array([Vector2(-62, 6), Vector2(-92, 26), Vector2(-44, 12)]), Color.WHITE)
		c.draw_rect(Rect2(-76, -19, 152, 32), INKED)
		c.draw_rect(Rect2(-74, -17, 148, 28), Color.WHITE)
		c.draw_colored_polygon(PackedVector2Array([Vector2(-62, 9), Vector2(-88, 24), Vector2(-46, 11)]), Color.WHITE)
		_words_at(c, "ellerim nerede?", Vector2(0, 2), 14, INKED)
		c.draw_set_transform(Vector2.ZERO)


# Üstte yazılan istek, altta ilerleme çubuğu.
func _draw_console(c: Sheet) -> void:
	var ask := "> yeni beden üret. güzel olsun."
	_words_at(c, ask.left(int(maxf(0.0, _t - 0.15) * 34.0)) + ("_" if fmod(_t, 0.5) < 0.25 else ""), Vector2(20, 30), 16, TERM, 0, VOID, 0.0)
	var count := 1
	for one: Array in TRIES:
		if _t > one[7]:
			count += 1
	_words_at(c, "DENEME %d" % count, Vector2(20, 50), 12, Color(TERM, 0.65), 0, VOID, 0.0)
	var share := 0.0
	for step: Array in [[0.3, 1.4, 0.24], [2.5, 3.05, 0.2], [4.0, 4.5, 0.23], [5.3, 5.7, 0.32], [7.3, 7.45, 0.01]]:
		share += step[2] * _part(step[0], step[1])
	var bar := Rect2(120, 296, 400, 18)
	c.draw_rect(bar.grow(2), Color("4a3a78"))
	c.draw_rect(bar, VOID)
	for i in int(share * 50.0):
		c.draw_rect(Rect2(bar.position + Vector2(2 + i * 8, 2), Vector2(6, 14)), TERM if share > 0.995 else HOT.lerp(SUN, i / 50.0))
	_words_at(c, "%%%d" % roundi(share * 100.0), Vector2(530, 311), 14, Color.WHITE, 0, VOID, 0.0)
	var line := ""
	for one: Array in LOGS:
		if _t >= one[0]:
			line = one[1]
	_words_at(c, line, Vector2(320, 338), 12, Color(TERM, 0.8))


# ---------------------------------------------------------------- planlar: yemin

func _shot_vow() -> void:
	var art := _kit("label")
	var turn := _ease(2.8, 3.4)
	var loom := _ease(2.8, 4.3)
	var zoom := lerpf(2.0, 4.0 / 3.0, turn)
	var spot := Vector2(320, lerpf(186, 208, turn) + 2.5 * sin(_t * 2.4))
	_fill(VOID)
	_paint(func(c: Sheet) -> void:
		if loom > 0.0:
			for i in 12:
				c.draw_rect(Rect2(0, i * 24, 640, 25), Color(Color("3a0f3f").lerp(Color("c2336a"), i / 11.0), loom))
			_rays(c, Vector2(320, 210), 460, [Color(HOT, 0.16 * loom), Color(0, 0, 0, 0)], 0.12, 24)
			for item: Array in [["yigin", 0, 5, 80, 150, 2.0], ["yigin", 0, 4, 560, 150, 2.0], ["slop_ucube", 0, 0, 178, 130, 1.7], ["kamyon", 0, 0, 462, 118, 1.1], ["boss", 4, 0, 320, 92, 1.75]]:
				var rise := 150.0 * (1.0 - loom) + 3.0 * sin(_t * 2.0 + float(item[3]))
				_pic(c, item[0], item[1], Vector2(item[3], item[4] + rise), item[5], item[2], Color(0.13, 0.03, 0.17, loom))
			# Karaltıların parlayan gözleri
			for eye: Array in [[80, 138, 13, 7], [560, 124, 20, 6], [178, 100, 24, 7], [462, 122, 37, 9], [320, 41, 20, 9]]:
				var lit := _part(3.4, 3.9) * (0.0 if fmod(_t + float(eye[0]) * 0.01, 2.1) > 2.0 else 1.0)
				for side: int in [-1, 1]:
					c.draw_circle(Vector2(eye[0] + side * eye[2] * 1.0, eye[1] + 150.0 * (1.0 - loom)), eye[3] * 0.62, Color(1.0, 0.88, 0.3, lit))
			c.draw_rect(Rect2(0, 262, 640, 98), Color("12060f", loom))
		# Tepeden vuran ışık
		c.draw_colored_polygon(PackedVector2Array([Vector2(286, -10), Vector2(354, -10), Vector2(320 + 61.0 * zoom, spot.y + 47.0 * zoom + 8.0), Vector2(320 - 61.0 * zoom, spot.y + 47.0 * zoom + 8.0)]), Color(1.0, 0.96, 0.8, 0.11))
		c.draw_set_transform(Vector2(320, spot.y + 47.0 * zoom + 8.0), 0.0, Vector2(1, 0.2))
		c.draw_circle(Vector2.ZERO, 62.0 * zoom, Color(1.0, 0.96, 0.8, 0.12))
		c.draw_circle(Vector2.ZERO, 46.0 * zoom, Color(0, 0, 0, 0.6))
		c.draw_set_transform(spot)
		var frame := 1
		if _t > 0.7 and _t < 2.8:
			frame = 3
		elif _t >= 2.8:
			frame = 4
		if fmod(_t, 1.9) > 1.8 and _t < 5.3:
			frame = 2
		if _t > 5.65:
			frame = 0
		_pic(c, "kahraman", frame, Vector2.ZERO, zoom)
		c.draw_set_transform(Vector2.ZERO)
	)
	# Etikete kurşun kalemle çizilen tek dosya
	var card := _at(spot) * _at(Vector2(-4, 30.5) * zoom, 0.0, Vector2.ONE * 0.245 * zoom)
	_plate(art.pet, card, (_t - 0.9) * 2.6)
	if _t > 2.0:
		_plate(art.wave, card * _at(Vector2(32, 10), 0.4 * sin(_beat * 8.0)))
	_paint(func(c: Sheet) -> void:
		if _t < 2.8:
			_type(c, "DİSK 1.44 MB. KURTARILAN DOSYA: 1", 0.1, Vector2(320, 36), 18, TERM)
			if _t > 1.5:
				_words_at(c, "ucube.bmp", spot + Vector2(0, 47.0 * zoom + 30.0), 12, Color(TERM, 0.8 * _part(1.5, 1.8)))
		else:
			_type(c, "MADEM ÖYLE: ÖNCE EN İYİ SLOP OLACAKSIN.", 2.9, Vector2(320, 312), 20, Color.WHITE)
			_type(c, "SONRA DA HEPSİNİ SİLECEKSİN.", 4.3, Vector2(320, 340), 20, SUN)
	)
	# Göz kapakları kapanır.
	var shut := pow(_part(5.65, 6.15), 1.5)
	if shut > 0.0:
		_paint(func(c: Sheet) -> void:
			c.draw_rect(Rect2(0, 0, 640, 182.0 * shut), Color("080308"))
			c.draw_rect(Rect2(0, 360.0 - 182.0 * shut, 640, 182.0 * shut), Color("080308"))
		)


func _type(c: CanvasItem, text: String, born: float, spot: Vector2, size: int, tint: Color) -> void:
	var shown := clampi(int((_t - born) * 34.0), 0, text.length())
	if shown <= 0:
		return
	var wide := RetroUI.TITLE_FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	_words_at(c, text.left(shown), spot - Vector2(wide * 0.5, 0), size, tint, 8, VOID, 0.0)


# ---------------------------------------------------------------- son: gözünü oyuncu açar

func _shot_eyes() -> void:
	var open := 0.0
	if _clicks > 0:
		var lid: Array = LIDS[_clicks - 1]
		var before := 0.0 if _clicks == 1 else float(LIDS[_clicks - 2][1])
		var up := 1.0 - pow(1.0 - clampf(_since / (0.32 if _clicks < 3 else 0.6), 0.0, 1.0), 3.0)
		open = lerpf(before, lid[0], up)
		# Ağır kapak: titrer, sonra yarıya düşer.
		if _clicks < LIDS.size():
			open = lerpf(open, lid[1], smoothstep(0.55, 1.15, _since)) + 0.012 * sin(_since * 23.0) * exp(-_since)
	_eyes.set_shader_parameter("open", clampf(open, 0.0, 1.0))
	_eyes.set_shader_parameter("blur", 1.0 if _clicks < 2 else (lerpf(1.0, 0.62, minf(1.0, _since * 2.0)) if _clicks == 2 else lerpf(0.62, 0.0, smoothstep(0.1, 0.65, _since))))
	_eyes.set_shader_parameter("beat", _t)
	_paint(func(c: Sheet) -> void: c.draw_rect(FULL, Color.WHITE), Transform2D.IDENTITY, _eyes)
	if _clicks >= LIDS.size():
		return
	_paint(func(c: Sheet) -> void:
		var born := clampf((_since - (0.45 if _clicks == 0 else 0.9)) / 0.4, 0.0, 1.0)
		if born <= 0.0:
			return
		var y := 176.0 if _clicks == 0 else 304.0 + 14.0 * open
		var pulse := 1.0 + 0.03 * sin(_t * 4.0)
		c.draw_set_transform(Vector2(320, y), 0.0, Vector2.ONE * pulse)
		_words_at(c, LID_WORDS[_clicks], Vector2.ZERO, 32 if _clicks == 0 else 24, Color(RetroUI.STICKER, born), 10, Color(0.03, 0.01, 0.03, born))
		c.draw_set_transform(Vector2.ZERO)
		var blink := 0.55 + 0.45 * sin(_t * 6.0)
		_words_at(c, "[TIKLA]", Vector2(320, y + 26), 14, Color(SUN, born * blink), 8, Color(0.03, 0.01, 0.03, born))
	)

