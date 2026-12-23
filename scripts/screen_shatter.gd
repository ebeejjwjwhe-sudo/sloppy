extends CanvasLayer
## Bittekin'in sabrı taşınca: ekranın görüntüsü 100 parçaya bölünür, karanlıkta adım adım yaklaşır,
## yüz yüze gelir, tehdit eder; sonra parçalar geri toplanır ve o yine salaktır.

signal finished

const SIDE := 10
const CELL := Vector2(64, 36)
const CRACK := 0.55
const FALL := 2.2
## Kırılmadan geri sarmaya kadar geçen süre.
const VOID := 10.9
const REWIND := 0.95
## Karanlıkta görünüşleri: [kırılmadan sonraki an, büyüklük, ayak yüksekliği]. Aralarda ışık söner.
const SIGHTS := [[1.1, 1.0 / 3.0, 216.0], [2.6, 2.0 / 3.0, 250.0], [3.8, 4.0 / 3.0, 330.0], [4.8, 8.0 / 3.0, 474.0]]
## Yüz yüze gelme, iki laf ve gözlerin sönmesi.
const CLOSE := 5.8
const WORDS := [6.4, 8.0]
const SHUT := 9.7
## Yakın plandaki gözlerin yeri ve göz bebeğinin gezebildiği yarıçap (640x360).
const EYES := [Vector2(168, 184), Vector2(468, 190)]
const Lines := preload("res://scripts/bittekin_lines.gd")

## Her parça: {shape, uv, home, speed, spin}.
var shards: Array[Dictionary] = []
var active := false
var _shot: Texture2D
var _t := 0.0
var _step := 0
var _cues: Array = []
var _gaze := Vector2.ZERO
var _view := Control.new()


func _ready() -> void:
	layer = 112
	hide()
	_view.size = Vector2(640, 360)
	_view.mouse_filter = Control.MOUSE_FILTER_STOP
	_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_view.draw.connect(_paint)
	add_child(_view)


func play() -> void:
	if active:
		return
	active = true
	if DisplayServer.get_name() != "headless":
		# İmleç parçaların üstünde donup kalmasın.
		GameManager.cursor_hijacked = true
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_shot = ImageTexture.create_from_image(get_viewport().get_texture().get_image())
		GameManager.cursor_hijacked = false
	_build()
	_t = 0.0
	_step = 0
	_cues = [[CRACK, "shatter"]]
	for sight: Array in SIGHTS:
		_cues.append([CRACK + float(sight[0]), "near"])
	_cues.append_array([[CRACK + CLOSE, "lock"], [CRACK + float(WORDS[0]), "threat"], [CRACK + float(WORDS[1]), "threat"], [CRACK + VOID, "rewind"]])
	show()
	_view.queue_redraw()
	AudioManager.play_guide("slash")


func _exit_tree() -> void:
	GameManager.cursor_hijacked = false


# Köşeleri kaydırılmış 10x10 ağ: yan yana parçalar aynı köşeyi paylaşır, arada boşluk kalmaz.
func _build() -> void:
	shards.clear()
	var points := []
	for y in SIDE + 1:
		for x in SIDE + 1:
			var jitter := Vector2(randf_range(-0.36, 0.36) if x > 0 and x < SIDE else 0.0, randf_range(-0.36, 0.36) if y > 0 and y < SIDE else 0.0)
			points.append((Vector2(x, y) + jitter) * CELL)
	for y in SIDE:
		for x in SIDE:
			var at := y * (SIDE + 1) + x
			var corners: Array = [points[at], points[at + 1], points[at + SIDE + 2], points[at + SIDE + 1]]
			var home: Vector2 = (corners[0] + corners[1] + corners[2] + corners[3]) * 0.25
			var shape := PackedVector2Array()
			var uv := PackedVector2Array()
			for corner: Vector2 in corners:
				shape.append(corner - home)
				uv.append(corner / Vector2(640, 360))
			var away := (home - Vector2(320, 190)) * randf_range(0.5, 1.5)
			shards.append({"shape": shape, "uv": uv, "home": home, "speed": away + Vector2(randf_range(-40, 40), randf_range(-190, -30)), "spin": randf_range(-4.0, 4.0)})


func _process(delta: float) -> void:
	if not active or not visible:
		return
	_t += delta
	while _step < _cues.size() and _t >= float(_cues[_step][0]):
		AudioManager.play_guide(_cues[_step][1])
		match _cues[_step][1]:
			"shatter":
				GameManager.request_screen_shake.emit(10.0, 0.4)
				AudioManager.play_mood("dread")
			"rewind":
				AudioManager.stop_mood()
		_step += 1
	var look := (_view.get_local_mouse_position() - Vector2(320, 190)) / Vector2(320, 180)
	_gaze = _gaze.lerp(look.limit_length(1.0), 1.0 - exp(-7.0 * delta))
	_view.queue_redraw()
	if _t >= CRACK + VOID + REWIND:
		active = false
		_shot = null
		hide()
		finished.emit()


func _input(event: InputEvent) -> void:
	# Azar yarıda kesilmez.
	if active and not event is InputEventMouseMotion:
		get_viewport().set_input_as_handled()


## Parçaların kırılalı geçen süresi; geri sarılırken aynı yoldan sıfıra döner.
func _flight() -> float:
	var back := _t - CRACK - VOID
	if back > 0.0:
		return FALL * pow(1.0 - minf(1.0, back / REWIND), 2.0)
	return clampf(_t - CRACK, 0.0, FALL)


func _paint() -> void:
	if not active:
		return
	var fly := _flight()
	_view.draw_rect(Rect2(0, 0, 640, 360), Color("050306"))
	if fly > 0.0:
		_paint_void(_t - CRACK)
	for i in shards.size():
		var shard := shards[i]
		var at: Vector2 = shard.home + shard.speed * fly + Vector2(0, 330.0 * fly * fly)
		if at.y > 420.0 or fly >= FALL:
			continue
		_view.draw_set_transform(at, shard.spin * fly)
		if _shot != null:
			_view.draw_colored_polygon(shard.shape, Color.WHITE, shard.uv, _shot)
		else:
			_view.draw_colored_polygon(shard.shape, RetroUI.PANEL_BEIGE)
		# Çatlaklar vuruş noktasından dışa doğru yayılır.
		var reach := _t * 1400.0 - (shard.home as Vector2).distance_to(Vector2(70, 260))
		if reach > 0.0 and (fly > 0.0 or _t < CRACK):
			var edge: PackedVector2Array = shard.shape.duplicate()
			edge.append(edge[0])
			_view.draw_polyline(edge, Color(1, 1, 1, 0.8), 1.0)
	_view.draw_set_transform(Vector2.ZERO)


func _paint_void(clock: float) -> void:
	if clock >= SHUT:
		_paint_shut(clock - SHUT)
	elif clock >= CLOSE:
		_paint_close(clock - CLOSE)
	else:
		_paint_dark(clock)


# Karanlıkta: ışık her söndüğünde biraz daha yakındadır.
func _paint_dark(clock: float) -> void:
	for i in range(SIGHTS.size() - 1, -1, -1):
		var since := clock - float(SIGHTS[i][0])
		if since < 0.0:
			continue
		var until: float = (SIGHTS[i + 1][0] if i + 1 < SIGHTS.size() else CLOSE) - clock
		var lit := minf(1.0, since / 0.16) * clampf((until - 0.22) / 0.16, 0.0, 1.0)
		var zoom: float = SIGHTS[i][1]
		var feet := Vector2(320, SIGHTS[i][2])
		_view.draw_circle(Vector2(320, 190), 60.0 + 90.0 * zoom, Color(0.4, 0.05, 0.06, 0.16 * lit))
		_view.draw_circle(Vector2(320, 190), 40.0 + 55.0 * zoom, Color(0.5, 0.07, 0.07, 0.18 * lit))
		BittekinArt.draw(_view, BittekinArt.Mug.DREAD, feet, zoom, 0.0, 0.0, Vector2.ONE, Color(0.62, 0.52, 0.52, lit))
		# Işık sönünce yalnızca gözleri kalır.
		for eye: Vector2 in [Vector2(-14, -119), Vector2(17, -117)]:
			_view.draw_circle(feet + eye * zoom, 2.2 * zoom, Color(1.0, 0.2, 0.15, minf(1.0, since / 0.16)))
		break
	_vignette(0.5)


# Yüz yüze: kamera ağır ağır üstüne gelir, göz bebekleri imleci izler.
func _paint_close(t: float) -> void:
	var push := 1.0 + 0.055 * t + 0.12 * pow(maxf(0.0, 1.0 - t * 5.0), 2.0)
	var words := -1
	for i in WORDS.size():
		if t + CLOSE >= float(WORDS[i]):
			words = i
	var since: float = t + CLOSE - float(WORDS[words]) if words >= 0 else 9.0
	var talking := since < 0.95
	var shake := (2.6 if talking else 0.7) if SettingsManager.get_value(&"shake") else 0.0
	var jolt := Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	_view.draw_set_transform(Vector2(320, 190) + jolt - Vector2(0, 10) * push, 0.012 * sin(t * 1.3), Vector2.ONE * push * 2.0)
	BittekinArt.stamp(_view, "bittekin_yakin", 1 if talking and fmod(since, 0.22) < 0.13 else 0, Vector2.ZERO, Color(0.95, 0.76, 0.72))
	for i in EYES.size():
		var at: Vector2 = (EYES[i] - Vector2(320, 180)) * 0.5 + _gaze * Vector2(20, 13) + Vector2(0, 8)
		_view.draw_circle(at, 13.0, Color("5e0f0d"))
		_view.draw_circle(at, 11.5, Color("c9241c"))
		_view.draw_circle(at, 4.0 + 0.8 * sin(t * 9.0), Color("0a0406"))
		_view.draw_rect(Rect2(at + Vector2(-6, -7), Vector2(3, 3)), Color(1, 1, 1, 0.85))
	_view.draw_set_transform(Vector2.ZERO)
	_view.draw_rect(Rect2(0, 0, 640, 360), Color(0.32, 0.0, 0.0, 0.16 + 0.07 * sin(t * 6.0)))
	_vignette(1.0)
	if words >= 0:
		var size := 34 if words == 0 else 52
		var hit := maxf(0.0, 1.0 - since * 4.0)
		var at := Vector2(0, 74) + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (1.2 + 9.0 * hit)
		_view.draw_string_outline(RetroUI.TITLE_FONT, at, Lines.VOID[words], HORIZONTAL_ALIGNMENT_CENTER, 640, size, 16, Color("0a0305"))
		_view.draw_string(RetroUI.TITLE_FONT, at, Lines.VOID[words], HORIZONTAL_ALIGNMENT_CENTER, 640, size, Color("ff4a3a"))


# Işık söner, gözler kalır; sonra aynı gözler şaşılaşır.
func _paint_shut(t: float) -> void:
	var dim := clampf(1.0 - t / 0.5, 0.0, 1.0)
	var goofy := t > 0.62
	for i in EYES.size():
		var at: Vector2 = EYES[i] + Vector2(0, 16)
		if goofy:
			_view.draw_circle(at, 30.0, Color("fff6e8"))
			_view.draw_circle(at + [Vector2(12, 8), Vector2(-10, -9)][i], 8.0, RetroUI.INK_BLACK)
		else:
			_view.draw_circle(at, 9.0, Color(1.0, 0.16, 0.1, 0.35 + 0.65 * dim))
	if goofy:
		_view.draw_string(RetroUI.TITLE_FONT, Vector2(0, 292), "hehe.", HORIZONTAL_ALIGNMENT_CENTER, 640, 18, Color("d9f59a"))


func _vignette(power: float) -> void:
	for i in 9:
		var inset := i * 9.0
		_view.draw_rect(Rect2(inset, inset, 640 - inset * 2.0, 360 - inset * 2.0), Color(0, 0, 0, 0.62 * power * (1.0 - i / 9.0)), false, 9.0)
