class_name W3TrackView
extends Node2D
## Parkurun görünüşü: dev pencerelerden arka plan, zeminler, tuzaklar, kayıt noktaları, bozuk kopyalar. Oyun kuralı içermez.
## Durağan parçalar bir kez çizilir (_still); yalnız kıpırdayanlar her karede yenilenir (_live).

const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const THIN := preload("res://assets/fonts/sloppy.ttf")
const NAMES: Array[String] = ["yeni.txt", "asil.txt", "silme.txt", "odev_son", "fatura.pdf", "kedi.gif", "setup(3)", "gizli", "bu_ne.exe", "yedek", "yedek2", "final_v9"]
## Her kopya bir öncekinin kopyasıdır: sırası büyüdükçe bozulur.
const COPY_TINTS: Array[Color] = [Color(0.86, 0.92, 1.0), Color(0.7, 1.0, 0.75), Color(1.0, 0.72, 0.9), Color(0.65, 0.95, 1.0), Color(1.0, 0.85, 0.55), Color(0.8, 0.7, 1.0), Color(0.72, 0.72, 0.76), Color(1.0, 0.55, 0.5)]
const COPY_NAMES: Array[String] = ["SEN - Kopya", "SEN - Kopya (2)", "SEN - Kopya (3)", "SEN - Kopya (3) SON", "SEN - Kopya SON SON", "SEN - Kpoya", "S3N - K0py4", "sen.jpg.exe"]

var game: W3Game
var track: W3Track
var _still := Node2D.new()
var _live := Node2D.new()
var _far := Node2D.new()
var _hole := Control.new()
var _clock := 0.0
var _open := false
var _tint := Color.WHITE
var _deep := Color.BLACK
var _signs: Array[Dictionary] = []


func setup(to_game: W3Game, to_track: W3Track) -> void:
	game = to_game
	track = to_track
	_tint = track.room.data.coin_tint
	_deep = track.room.data.ambient.lerp(Color("141026"), 0.72)
	material = W3Art.bright()
	z_index = 6
	_hole.position = track.area.position
	_hole.size = track.area.size
	_hole.clip_contents = true
	_hole.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hole)
	_far.material = material
	_far.draw.connect(_draw_far)
	_hole.add_child(_far)
	_still.material = material
	_still.z_index = 1
	_still.draw.connect(_draw_still)
	add_child(_still)
	_live.material = material
	_live.z_index = 2
	_live.draw.connect(_draw_live)
	add_child(_live)
	for part: Array in W3Tracks.parts(track.index, "yazi"):
		_signs.append({"at": track.spot(part[1], part[2]), "text": part[3]})
	SettingsManager.binds_changed.connect(_still.queue_redraw)


func refresh(delta: float) -> void:
	visible = track.room.is_open() and track.area.grow(20.0).intersects(game.view)
	if not visible:
		return
	_clock += delta
	if track.is_unlocked() != _open:
		_open = track.is_unlocked()
		_still.queue_redraw()
	_far.queue_redraw()
	_live.queue_redraw()


# ---------------------------------------------------------------- uzak: dev pencereler ve kayan baytlar

func _draw_far() -> void:
	var area := track.area
	var eye := game.view.get_center() - area.position
	_far.draw_rect(Rect2(Vector2.ZERO, area.size), _deep)
	for i in 8:
		var y := area.size.y * i / 8.0
		_far.draw_rect(Rect2(0, y, area.size.x, area.size.y / 8.0 + 1.0), _deep.lerp(track.room.data.ambient, 0.05 + 0.035 * i))
	var left := eye.x - 330.0
	for depth in 2:
		var slip := [0.62, 0.36][depth] as float
		var step := [250.0, 176.0][depth] as float
		var shift := eye.x * slip
		var first := int(floorf((left - shift) / step)) - 1
		for n in range(first, first + int(700.0 / step) + 3):
			var roll := absi(hash(n * 31 + depth * 977 + track.index * 131))
			var size := Vector2(96 + roll % 90, 66 + (roll / 7) % 70) * (1.0 if depth == 1 else 1.35)
			var at := Vector2(n * step + shift + roll % 60, 20 + (roll / 13) % int(maxf(20.0, area.size.y - size.y - 30.0)) + eye.y * slip * 0.12)
			var tone := track.room.data.ambient.lerp(_deep, 0.62 - 0.16 * depth)
			_far.draw_rect(Rect2(at, size), Color(tone, 0.6))
			_far.draw_rect(Rect2(at, Vector2(size.x, 9)), Color(_tint.lerp(tone, 0.72), 0.7))
			_far.draw_rect(Rect2(at + Vector2(size.x - 8, 2), Vector2(5, 5)), Color(_deep, 0.8))
			for row in int(size.y / 14.0) - 1:
				_far.draw_rect(Rect2(at + Vector2(8, 18 + row * 12), Vector2(size.x * (0.3 + 0.08 * ((roll >> row) % 6)), 3)), Color(_deep, 0.45))
	for i in 34:
		var roll := absi(hash(i * 733 + track.index))
		var x := left + fposmod(float(roll % 900) - eye.x * 0.35, 680.0)
		var y := fposmod(float((roll / 900) % 800) - _clock * (14.0 + i % 5 * 7.0), area.size.y)
		_far.draw_string(THIN, Vector2(x, y).round(), str(roll % 2), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(_tint, 0.16))


# ---------------------------------------------------------------- durağan

func _draw_still() -> void:
	var area := track.area
	var count := 0
	for part: Array in track.info.parts:
		if part[0] == "blok":
			_window(track.slab(part[1], part[2], part[3], part[4]), "baslangic_cizgisi" if count == 0 else NAMES[(count * 5 + track.index * 3) % NAMES.size()])
			count += 1
		elif part[0] == "raf":
			var plank := track.slab(part[1], part[2], part[3], 5)
			_still.draw_rect(plank.grow(1.0), RetroUI.INK_BLACK)
			_still.draw_rect(plank, RetroUI.WOOD)
			_still.draw_rect(Rect2(plank.position, Vector2(plank.size.x, 2)), RetroUI.CARDBOARD)
	# Pistin çerçevesi bir penceredir
	var frame := Color("4a4468")
	for bar: Rect2 in [Rect2(area.position - Vector2(8, 12), Vector2(area.size.x + 16, 12)), Rect2(area.position.x - 8, area.end.y, area.size.x + 16, 8), Rect2(track.slab(track.info.far, track.info.top, 8, track.info.top - track.info.pit))]:
		_still.draw_rect(bar.grow(1.0), RetroUI.INK_BLACK)
		_still.draw_rect(bar, frame)
	_still.draw_rect(Rect2(area.position - Vector2(8, 12), Vector2(area.size.x + 16, 2)), _tint.lerp(frame, 0.4))
	_still.draw_string(THIN, Vector2(track.spot(-W3Tracks.PLAZA + 8.0 if track.side > 0 else -240.0, 0).x, area.position.y - 3), "C:\\Oyunlar\\" + str(track.info.file), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.TEXT_LIGHT)
	# Çukur: mavi ekran
	var pit := Rect2(area.position.x, area.end.y - 9, area.size.x, 9)
	_still.draw_rect(pit, Color("1f3fb8"))
	for i in int(area.size.x / 118.0):
		_still.draw_string(THIN, Vector2(area.position.x + 12 + i * 118, area.end.y - 1), ":(  BURAYA DÜŞME", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("a9c0ff"))
	for item in _signs:
		_sign(item.at, W3Lines.fill(item.text))
	_draw_gate()


## Zeminlerin hepsi penceredir: üst kenarı parlak, altı koyu.
func _window(box: Rect2, title: String) -> void:
	var body := _deep.lerp(track.room.data.ambient, 0.55)
	_still.draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
	_still.draw_rect(box, body)
	var bar := minf(12.0, box.size.y)
	_still.draw_rect(Rect2(box.position, Vector2(box.size.x, bar)), body.lerp(_tint, 0.42))
	_still.draw_rect(Rect2(box.position, Vector2(box.size.x, 2.5)), _tint.lightened(0.35))
	if box.size.x > 56.0:
		_still.draw_string(THIN, box.position + Vector2(5, 10), title, HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 20.0, 8, RetroUI.INK_BLACK)
		_still.draw_rect(Rect2(box.position + Vector2(box.size.x - 10, 4), Vector2(6, 6)), RetroUI.ACCENT_RED)
	if box.size.y < 24.0:
		return
	_still.draw_rect(Rect2(box.position + Vector2(0, bar), Vector2(box.size.x, 1.5)), RetroUI.INK_BLACK)
	_still.draw_rect(Rect2(box.position + Vector2(0, bar + 1.5), Vector2(2, box.size.y - bar)), body.lightened(0.18))
	_still.draw_rect(Rect2(box.position + Vector2(box.size.x - 3, bar + 1.5), Vector2(3, box.size.y - bar)), body.darkened(0.3))
	var row := 0
	var y := bar + 10.0
	while y < box.size.y - 5.0:
		var share := 0.35 + 0.1 * (absi(hash(row * 7 + int(box.position.x))) % 6)
		_still.draw_rect(Rect2(box.position + Vector2(8, y), Vector2((box.size.x - 16.0) * share, 3)), body.darkened(0.2))
		y += 11.0
		row += 1


func _sign(at: Vector2, words: String) -> void:
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 12.0
	var box := Rect2((at - Vector2(wide * 0.5, 8)).round(), Vector2(wide, 15))
	_still.draw_rect(box.grow(1.0), RetroUI.INK_BLACK)
	_still.draw_rect(box, RetroUI.HEADER_DARK)
	_still.draw_rect(Rect2(box.position, Vector2(wide, 1)), _tint)
	_still.draw_string(BOLD, box.position + Vector2(6, 11), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.TEXT_LIGHT)


func _draw_gate() -> void:
	var foot := track.spot(4.0, 0.0)
	if not track.is_unlocked():
		var shut := track.slab(0.0, 96.0, 8.0, 96.0)
		_still.draw_rect(shut.grow(1.0), RetroUI.INK_BLACK)
		for i in 8:
			_still.draw_rect(Rect2(shut.position + Vector2(0, i * 12), Vector2(8, 12)), RetroUI.ACCENT_AMBER if i % 2 == 0 else RetroUI.INK_BLACK)
		var giver: int = W3Tracks.giver(track.info.need)
		_sign(foot - Vector2(track.side * 74.0, 92), "KİLİTLİ: " + str(W3Tracks.MOVES[track.info.need].name))
		_sign(foot - Vector2(track.side * 74.0, 74), "önce " + str(W3Tracks.data(giver).name))
		return
	for x: float in [-26.0, 26.0]:
		_still.draw_rect(Rect2(foot + Vector2(x - 2, -66), Vector2(4, 66)), RetroUI.INK_BLACK)
		_still.draw_rect(Rect2(foot + Vector2(x - 1, -65), Vector2(2, 65)), RetroUI.TEXT_LIGHT)
	_banner(foot + Vector2(0, -66), "BAŞLA", RetroUI.ACCENT_GREEN)


func _banner(at: Vector2, words: String, tint: Color) -> void:
	var box := Rect2(at - Vector2(30, 9), Vector2(60, 17))
	_still.draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
	_still.draw_rect(box, tint)
	_still.draw_rect(Rect2(box.position, Vector2(60, 2)), tint.lightened(0.5))
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	_still.draw_string(BOLD, (at + Vector2(-wide * 0.5, 4)).round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, RetroUI.INK_BLACK)


# ---------------------------------------------------------------- canlı

func _draw_live() -> void:
	var near := game.view.grow(60.0)
	for item in track.movers:
		var box: Rect2 = item.get("full", item.get("box", Rect2()))
		if item.has("at"):
			box = Rect2(item.at, Vector2.ZERO).grow(20.0)
		if not box.intersects(near):
			continue
		match item.kind:
			"kay":
				_draw_slider(item)
			"yuk":
				_draw_loader(item)
			"don":
				_draw_frozen(item)
			"yay":
				_draw_spring(item)
			"bant":
				_draw_belt(item)
			"akinti":
				_draw_stream(item.box)
			"cember":
				_draw_spinner(item)
			"x":
				_draw_crosses(item.box)
			"pres":
				_draw_press(item)
			"ates":
				_draw_wall(item.box)
			"balon":
				_draw_balloon(item)
	for i in track.bits.size():
		var bit: Dictionary = track.bits[i]
		if not bit.taken and near.has_point(bit.at):
			W3Art.stamp(_live, track.room.data.coin_sheet, int(_clock * 8.0 + i) % 4, bit.at + Vector2(0, 1.5 * sin(_clock * 3.0 + i)), W3Art.PX)
	for i in track.stops.size():
		if near.has_point(track.stops[i]):
			_draw_stop(track.stops[i], track.running and i < track.stop)
	_draw_goal()
	_draw_gold()
	for copy in track.copies():
		if near.has_point(copy.at):
			_draw_copy(copy)


func _draw_slider(item: Dictionary) -> void:
	var box: Rect2 = item.box
	var middle := Vector2(box.size.x * 0.5, 4)
	for i in 9:
		_live.draw_rect(Rect2(item.home + middle + item.way * i / 8.0 - Vector2.ONE, Vector2(2, 2)), Color(_tint, 0.35))
	_live.draw_rect(Rect2(box.position, Vector2(box.size.x, 13)).grow(1.5), RetroUI.INK_BLACK)
	_live.draw_rect(Rect2(box.position, Vector2(box.size.x, 13)), RetroUI.PANEL_BEIGE)
	_live.draw_rect(Rect2(box.position, Vector2(box.size.x, 7)), RetroUI.SHIELD_BLUE)
	_live.draw_rect(Rect2(box.position, Vector2(box.size.x, 2)), Color.WHITE)
	_live.draw_rect(Rect2(box.position + Vector2(box.size.x - 8, 2), Vector2(5, 4)), RetroUI.ACCENT_RED)
	for way: float in [-1.0, 1.0]:
		var tip := box.position + middle + Vector2(way * 9.0, 6)
		_live.draw_colored_polygon(PackedVector2Array([tip + Vector2(way * 4, 0), tip + Vector2(0, -3), tip + Vector2(0, 3)]), RetroUI.CHIP)


func _draw_loader(item: Dictionary) -> void:
	var full: Rect2 = item.full
	var box := Rect2(full.position, Vector2(full.size.x, 11))
	_live.draw_rect(box.grow(1.5), Color(RetroUI.INK_BLACK, 0.85))
	_live.draw_rect(box, Color(_deep.lightened(0.12), 0.8))
	var fill: Rect2 = item.box
	var ready: bool = item.share >= 1.0
	var tint := RetroUI.ACCENT_GREEN if not ready or fmod(_clock, 0.24) < 0.12 else RetroUI.ACCENT_AMBER
	_live.draw_rect(Rect2(fill.position, Vector2(fill.size.x, 11)), tint)
	_live.draw_rect(Rect2(fill.position, Vector2(fill.size.x, 2.5)), Color.WHITE)
	for i in int(fill.size.x / 10.0):
		_live.draw_rect(Rect2(fill.position + Vector2(i * 10 + 8, 3), Vector2(1, 8)), tint.darkened(0.3))
	_word(box.get_center() + Vector2(0, 21), "%%%d" % int(item.share * 100.0), 9, RetroUI.TEXT_LIGHT)


func _draw_frozen(item: Dictionary) -> void:
	var box := Rect2(item.box.position, Vector2(item.box.size.x, 14))
	if item.gone > 0.0:
		for i in int(box.size.x / 8.0):
			_live.draw_rect(Rect2(box.position + Vector2(i * 8, 0), Vector2(4, 1)), Color(1, 1, 1, 0.3))
		return
	var shook: bool = item.hold >= 0.0
	if shook:
		box.position += Vector2(randf_range(-1.5, 1.5), 1.0)
	_live.draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
	_live.draw_rect(box, Color("d8d8e4") if not shook else Color.WHITE)
	_live.draw_rect(Rect2(box.position, Vector2(box.size.x, 6)), RetroUI.PENCIL if not shook else RetroUI.ACCENT_RED)
	_live.draw_rect(Rect2(box.position, Vector2(box.size.x, 2)), Color.WHITE)
	_live.draw_arc(box.get_center() + Vector2(0, 3), 2.6, _clock * 6.0, _clock * 6.0 + 4.2, 8, RetroUI.INK_BLACK, 1.2)


func _draw_spring(item: Dictionary) -> void:
	var box: Rect2 = item.box
	var up: float = 9.0 * sin(item.kick / 0.3 * PI) if item.kick > 0.0 else 0.0
	_live.draw_rect(Rect2(box.position + Vector2(9, 2 - up), Vector2(8, 5 + up)), RetroUI.INK_BLACK)
	var top := Rect2(box.position + Vector2(0, -2 - up), Vector2(box.size.x, 6))
	_live.draw_rect(top.grow(1.0), RetroUI.INK_BLACK)
	_live.draw_rect(top, RetroUI.ACCENT_AMBER)
	_live.draw_rect(Rect2(top.position, Vector2(top.size.x, 2)), Color.WHITE)
	for i in 3:
		var t := fposmod(_clock * 1.3 + i / 3.0, 1.0)
		var tip := box.get_center() - Vector2(0, 12.0 + 40.0 * t)
		_live.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(6, 6), tip + Vector2(-6, 6)]), Color(RetroUI.ACCENT_AMBER, 0.7 * (1.0 - t)))


func _draw_belt(item: Dictionary) -> void:
	var box: Rect2 = item.box
	_live.draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
	_live.draw_rect(box, RetroUI.CHIP)
	_live.draw_rect(Rect2(box.position, Vector2(box.size.x, 2.5)), RetroUI.TEXT_LIGHT)
	var way := signf(item.speed)
	for i in int(box.size.x / 14.0):
		var x := box.position.x + fposmod(i * 14.0 + _clock * item.speed, box.size.x - 8.0) + 4.0
		_live.draw_colored_polygon(PackedVector2Array([Vector2(x + way * 4, box.position.y + 7), Vector2(x - way * 2, box.position.y + 4), Vector2(x - way * 2, box.position.y + 10)]), RetroUI.ACCENT_AMBER)


func _draw_stream(box: Rect2) -> void:
	_live.draw_rect(box, Color(0.45, 0.8, 1.0, 0.13))
	for x: float in [box.position.x, box.end.x - 1.0]:
		_live.draw_rect(Rect2(x, box.position.y, 1, box.size.y), Color(0.6, 0.9, 1.0, 0.35))
	for i in int(box.size.y / 11.0):
		var roll := absi(hash(i * 91))
		var y := box.position.y + fposmod(i * 17.0 - _clock * (120.0 + roll % 60), box.size.y)
		var fade := clampf((y - box.position.y) / 40.0, 0.0, 1.0)
		_live.draw_string(BOLD, Vector2(box.position.x + 4 + roll % int(box.size.x - 12.0), y).round(), str(roll % 2), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.75, 0.95, 1.0, 0.75 * fade))
	for i in 3:
		var t := fposmod(_clock * 0.7 + i / 3.0, 1.0)
		var tip := Vector2(box.get_center().x, box.end.y - box.size.y * t)
		_live.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(9, 9), tip + Vector2(-9, 9)]), Color(0.7, 0.95, 1.0, 0.35 * sin(t * PI)))


# Yükleniyor çemberi: dönen, dişli, kırmızı.
func _draw_spinner(item: Dictionary) -> void:
	for i in 7:
		_live.draw_rect(Rect2(item.home + item.way * i / 6.0 - Vector2.ONE, Vector2(2, 2)), Color(1, 0.4, 0.35, 0.3))
	var r: float = item.r
	var teeth := PackedVector2Array()
	for i in 20:
		teeth.append(item.at + Vector2.from_angle(_clock * 5.0 + i * TAU / 20.0) * (r + 3.5 if i % 2 == 0 else r - 1.0))
	_live.draw_colored_polygon(teeth, RetroUI.INK_BLACK)
	_live.draw_circle(item.at, r - 1.5, RetroUI.ACCENT_RED)
	_live.draw_circle(item.at, r - 4.0, RetroUI.INK_BLACK)
	for i in 8:
		var glow := fposmod(i / 8.0 - _clock * 1.4, 1.0)
		_live.draw_circle(item.at + Vector2.from_angle(i * TAU / 8.0) * (r - 6.0), 1.6, Color(1, 1, 1, 0.2 + 0.8 * glow))


func _draw_crosses(box: Rect2) -> void:
	var count := maxi(1, int(box.size.x / 11.0))
	var wide := box.size.x / count
	for i in count:
		var cell := Rect2(box.position + Vector2(i * wide, 0), Vector2(wide - 1.0, box.size.y))
		_live.draw_rect(cell.grow(1.0), RetroUI.INK_BLACK)
		_live.draw_rect(cell, RetroUI.ACCENT_RED)
		_live.draw_rect(Rect2(cell.position, Vector2(cell.size.x, 1.5)), RetroUI.ACCENT_RED.lightened(0.5))
		var mid := cell.get_center()
		_live.draw_line(mid - Vector2(2.5, 2.5), mid + Vector2(2.5, 2.5), Color.WHITE, 1.6)
		_live.draw_line(mid - Vector2(2.5, -2.5), mid + Vector2(2.5, -2.5), Color.WHITE, 1.6)


func _draw_press(item: Dictionary) -> void:
	var box: Rect2 = item.box
	var t: float = fposmod(track.clock / item.pace + item.phase, 1.0)
	var warn: bool = t > 0.32 and t < 0.5
	if warn:
		box.position.x += randf_range(-1.2, 1.2)
	_live.draw_rect(Rect2(box.position + Vector2(box.size.x * 0.5 - 6, 0), Vector2(12, box.size.y)).grow(1.0), RetroUI.INK_BLACK)
	_live.draw_rect(Rect2(box.position + Vector2(box.size.x * 0.5 - 6, 0), Vector2(12, box.size.y)), RetroUI.PENCIL)
	var head := Rect2(box.position.x, box.end.y - 20.0, box.size.x, 20)
	_live.draw_rect(head.grow(1.5), RetroUI.INK_BLACK)
	_live.draw_rect(head, RetroUI.ACCENT_RED if warn and fmod(_clock, 0.16) < 0.08 else Color("8a86a8"))
	for i in int(head.size.x / 12.0) + 1:
		var x := head.position.x + i * 12.0
		_live.draw_colored_polygon(PackedVector2Array([Vector2(x, head.end.y), Vector2(minf(x + 6, head.end.x), head.end.y), Vector2(minf(x + 11, head.end.x), head.end.y - 7), Vector2(minf(x + 5, head.end.x), head.end.y - 7)]), RetroUI.ACCENT_AMBER)
	_word(head.position + Vector2(head.size.x * 0.5, 10), ".ZIP", 8, RetroUI.TEXT_LIGHT)
	# Gölge: nereye inecek
	var floor_y: float = item.home.position.y + item.drop + 20.0
	_live.draw_rect(Rect2(box.position.x, floor_y - 2.0, box.size.x, 2), Color(1, 0.3, 0.25, 0.7 if warn else 0.25))


func _draw_wall(box: Rect2) -> void:
	_live.draw_rect(box.grow_individual(4, 0, 4, 0), Color(1, 0.45, 0.15, 0.16))
	for i in 7:
		var x := box.position.x + box.size.x * (i + 0.5) / 7.0
		var tall := box.size.y * (0.82 + 0.18 * sin(_clock * 9.0 + i * 1.9))
		var wide := 4.5 + 1.5 * sin(_clock * 7.0 + i)
		_live.draw_colored_polygon(PackedVector2Array([Vector2(x - wide, box.end.y), Vector2(x + 2.0 * sin(_clock * 6.0 + i), box.end.y - tall), Vector2(x + wide, box.end.y)]), Color("ff7a2c") if i % 2 == 0 else RetroUI.ACCENT_AMBER)
	for i in 3:
		_live.draw_colored_polygon(PackedVector2Array([Vector2(box.position.x + 3 + i * 4, box.end.y), Vector2(box.position.x + 5 + i * 4, box.end.y - 16 - 6 * sin(_clock * 11.0 + i)), Vector2(box.position.x + 8 + i * 4, box.end.y)]), Color("fff0b0"))
	_word(Vector2(box.get_center().x, box.position.y + 6), "FIREWALL", 8, RetroUI.ACCENT_AMBER)


func _draw_balloon(item: Dictionary) -> void:
	if item.gone > 0.0:
		_live.draw_arc(item.at, 11.0 * (1.0 - item.gone / 1.5), 0, TAU, 16, Color(RetroUI.ACCENT_RED, 0.5), 1.0)
		return
	var at: Vector2 = item.at + Vector2(0, 1.5 * sin(_clock * 3.0 + item.at.x))
	_live.draw_circle(at, 13.0, RetroUI.INK_BLACK)
	_live.draw_circle(at, 11.5, RetroUI.ACCENT_RED)
	_live.draw_circle(at - Vector2(4, 5), 2.6, Color(1, 1, 1, 0.75))
	_word(at + Vector2(0, 4), "99+", 9, Color.WHITE)


func _draw_stop(at: Vector2, on: bool) -> void:
	var tint := RetroUI.ACCENT_GREEN if on else RetroUI.TEXT_DIM
	_live.draw_rect(Rect2(at + Vector2(-2, -34), Vector2(4, 34)), RetroUI.INK_BLACK)
	_live.draw_rect(Rect2(at + Vector2(-1, -33), Vector2(2, 33)), RetroUI.TEXT_LIGHT)
	var wave := 1.5 * sin(_clock * 5.0 + at.x) if on else 0.0
	var disk := Rect2(at + Vector2(2, -34 + wave), Vector2(16, 15))
	_live.draw_rect(disk.grow(1.0), RetroUI.INK_BLACK)
	_live.draw_rect(disk, tint)
	_live.draw_rect(Rect2(disk.position + Vector2(4, 0), Vector2(8, 5)), RetroUI.TEXT_LIGHT)
	_live.draw_rect(Rect2(disk.position + Vector2(3, 8), Vector2(10, 7)), RetroUI.STICKER)
	if on:
		_live.draw_rect(Rect2(disk.position + Vector2(5, 10), Vector2(6, 1)), RetroUI.PEN_GREEN)


func _draw_goal() -> void:
	var foot := track.goal
	for x: float in [-24.0, 24.0]:
		_live.draw_rect(Rect2(foot + Vector2(x - 2, -62), Vector2(4, 62)), RetroUI.INK_BLACK)
		_live.draw_rect(Rect2(foot + Vector2(x - 1, -61), Vector2(2, 61)), RetroUI.TEXT_LIGHT)
	for row in 2:
		for i in 9:
			_live.draw_rect(Rect2(foot + Vector2(-27 + i * 6, -62 + row * 6 + 1.5 * sin(_clock * 4.0 + i * 0.7)), Vector2(6, 6)), Color.WHITE if (row + i) % 2 == 0 else RetroUI.INK_BLACK)
	var ready := track.running and track.stop == track.stops.size()
	var early := track.running and not ready and game.player.position.distance_to(foot) < 90.0
	_word(foot + Vector2(0, -68), "KAYIT NOKTASI EKSİK" if early else "BİTİR", 10, RetroUI.ACCENT_GREEN if ready else RetroUI.TEXT_DIM)


func _draw_gold() -> void:
	var at := track.gold
	if at == Vector2.INF:
		return
	if game.progress.golds[track.index]:
		_live.draw_arc(at, 7.0, 0, TAU, 14, Color(RetroUI.ACCENT_AMBER, 0.25), 1.0)
		return
	at.y += 2.0 * sin(_clock * 2.6)
	for i in 8:
		var way := Vector2.from_angle(_clock * 0.8 + i * TAU / 8.0)
		_live.draw_line(at + way * 11.0, at + way * (16.0 + 3.0 * sin(_clock * 4.0 + i)), Color(RetroUI.ACCENT_AMBER, 0.7), 1.5)
	var box := Rect2(at - Vector2(8, 8), Vector2(16, 16))
	_live.draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
	_live.draw_rect(box, RetroUI.ACCENT_AMBER)
	_live.draw_rect(Rect2(box.position, Vector2(16, 2)), Color.WHITE)
	_live.draw_line(at + Vector2(-4, 4), at + Vector2(3, -3), RetroUI.INK_BLACK, 2.0)
	_live.draw_colored_polygon(PackedVector2Array([at + Vector2(5, -5), at + Vector2(-1, -5), at + Vector2(5, 1)]), RetroUI.INK_BLACK)


# ---------------------------------------------------------------- kopyalar

# Kafa, gövde ve bacak ayrı şeritlerdir; sıra büyüdükçe şeritler kayar, karışır, ters döner.
func _draw_copy(copy: Dictionary) -> void:
	var kind: int = copy.kind
	var page := W3Art.texture(W3Skins.resolve(game.progress.skin, game.progress.form).body)
	var rule: String = game.progress.pastes.get("parkur", "")
	var tint: Color = COPY_TINTS[kind % COPY_TINTS.size()]
	if rule == "bulasma":
		tint = tint.lerp(W3Rules.tint(rule), 0.45 + 0.2 * sin(_clock * 5.0 + kind))
	elif rule == "kavga":
		tint = tint.lerp(W3Rules.tint(rule), 0.4)
	var size := Vector2(copy.face, 1.0) * W3Art.PX * (1.4 if rule == "buyume" else 1.0)
	size.y *= 1.0 - 0.35 * copy.squash
	if kind == 5:
		size *= 0.72
	elif kind == 6:
		size *= Vector2(0.7, 1.35)
	var turn: float = copy.at.x * 0.055 if rule == "yuvarla" else 0.0
	if rule == "kavga":
		turn = 0.22 * sin(_clock * 17.0 + kind * 1.9)
	if rule == "tekrar":
		_strips(page, copy, copy.at - Vector2(copy.face * 20.0, 0), size, 0.0, Color(0.5, 0.9, 1.0, 0.35), 0)
	if kind == 7:
		_strips(page, copy, copy.at + Vector2(3, 0), size, turn, Color(1, 0.1, 0.1, 0.5), 1)
		_strips(page, copy, copy.at - Vector2(3, 0), size, turn, Color(0.1, 1, 1, 0.5), 1)
	_strips(page, copy, copy.at, size, turn, Color(tint, 0.88), kind)
	if copy.at.distance_to(game.player.position) < 74.0:
		_word(copy.at - Vector2(0, 46), COPY_NAMES[kind % COPY_NAMES.size()], 8, tint)


func _strips(page: Texture2D, copy: Dictionary, at: Vector2, size: Vector2, turn: float, tint: Color, broken: int) -> void:
	var look := W3Skins.resolve(game.progress.skin, game.progress.form)
	var from := W3Skins.frame_rect(look, copy.pose, int(_clock / W3Skins.PERIOD))
	var beat := int(_clock * 7.0)
	var middle := at - Vector2(0, 44.0 * absf(size.y))
	if turn != 0.0:
		middle = at - Vector2(0, W3Player.TALL * 0.5)
	# [üst, alt] satırlar: kafa, gövde, bacak
	for i in 3:
		var top: float = [0.0, 60.0, 80.0][i]
		var end: float = [60.0, 80.0, 104.0][i]
		var part := Rect2(from.position + Vector2(0, top), Vector2(from.size.x, end - top))
		var slide := 0.0
		if broken > 0 and absi(hash(beat * 13 + i * 7 + broken)) % 9 < broken + 1:
			slide = (absi(hash(beat + i * 31 + broken * 5)) % 7 - 3) * (0.8 + broken * 0.5)
		var flip := 1.0
		if i == 0 and broken in [3, 6]:
			flip = -1.0
		elif i == 2 and broken in [4, 7]:
			part.position.x = ((int(copy.pose) + 5) % 12) * W3Skins.CELL.x
		_live.draw_set_transform(middle, turn, size)
		var where := Rect2(Vector2(-from.size.x * 0.5 + slide, top - from.size.y * 0.5), part.size)
		if flip < 0.0:
			_live.draw_set_transform(middle + Vector2(0, (top + end - from.size.y) * absf(size.y)).rotated(turn), turn, Vector2(size.x, -size.y))
		_live.draw_texture_rect_region(page, where, part, tint)
	if broken == 2 or broken == 5:
		# Fazladan göz
		_live.draw_set_transform(middle, turn, size)
		_live.draw_circle(Vector2(6, -2), 5.0, RetroUI.INK_BLACK)
		_live.draw_circle(Vector2(6, -2), 3.6, Color.WHITE)
		_live.draw_circle(Vector2(6 + sin(_clock * 4.0), -2), 1.6, RetroUI.INK_BLACK)
	_live.draw_set_transform(Vector2.ZERO)


func _word(at: Vector2, words: String, size: int, tint: Color) -> void:
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var spot := (at - Vector2(wide * 0.5, 0)).round()
	_live.draw_string_outline(BOLD, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, RetroUI.INK_BLACK)
	_live.draw_string(BOLD, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)
