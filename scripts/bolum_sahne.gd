class_name BolumSahne
extends Node2D
## World 4 ile World 5 prototiplerinin ortak iskeleti: 640x360 çizim alanı, duraklat menüsü, imleç, ses, yazı ve anlatıcı baloncuğu.
## Oyunun kuralı burada durmaz: w4_yol.gd ve w5_oda.gd'dedir (çizimsiz, tools/w45_check bunları oynatır).

const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const THIN := preload("res://assets/fonts/sloppy.ttf")
const LETTER := 0.02
const Lock := preload("res://scripts/admin_lock_ui.gd")

var view := Control.new()
var audio := W3Audio.new()
var clock := 0.0
var mouse := Vector2.ZERO
## Anlatıcının sıradaki sözleri.
var _talk: Array[String] = []
var _line := ""
var _age := 0.0
var _beep := 0
var _shake := 0.0
var _cheats_open := false
## Yüzen yazılar ve parçalar: {at, vel, text, tint, age, life, size}
var _bits: Array[Dictionary] = []


func _ready() -> void:
	W3Input.install()
	AudioManager.music.menu_open = false
	add_child(audio)
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	layer.add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	view.draw.connect(_paint)
	var home := preload("res://scripts/td/td_home.gd").new()
	var cursor := preload("res://scripts/glove_cursor.gd").new()
	cursor.layer = 120
	cursor.process_mode = Node.PROCESS_MODE_ALWAYS
	var pause := preload("res://scripts/w3/w3_pause_ui.gd").new()
	pause.layer = 95
	pause.process_mode = Node.PROCESS_MODE_ALWAYS
	pause.main_menu = home
	pause.cursor = cursor
	pause.admin = home
	pause.case_menu = home
	var crt := preload("res://scripts/crt_overlay.gd").new()
	crt.layer = 115
	for node: CanvasLayer in [home, cursor, pause, crt, Lock.new()]:
		add_child(node)


func _exit_tree() -> void:
	AudioManager.music.order = ""


func _process(delta: float) -> void:
	clock += delta
	mouse = view.get_local_mouse_position()
	_shake = maxf(0.0, _shake - delta * 22.0)
	for i in range(_bits.size() - 1, -1, -1):
		var bit := _bits[i]
		bit.age += delta
		bit.at += bit.vel * delta
		if bit.text == "":
			bit.vel.y += 420.0 * delta
		if bit.age > bit.life:
			_bits.remove_at(i)
	_speak(delta)
	_tick(delta)
	view.queue_redraw()


## Dünyaların doldurduğu iki yer.
func _tick(_delta: float) -> void:
	pass


func _draw_world() -> void:
	pass


func _paint() -> void:
	_draw_world()
	if _cheats_open:
		_draw_cheats()


# ---------------------------------------------------------------- F2 deneme listesi

## [[ad, eylem], ...]: her satır bir tuş. Panel açıkken oyun işler ama tıklama buraya gider.
func _cheats() -> Array[Array]:
	return []


func _cheat_area(i: int) -> Rect2:
	var step := _cheat_step()
	var rows := _cheat_rows()
	return Rect2(430 - ((_cheats().size() - 1) / rows - i / rows) * 204, 46 + i % rows * step, 196, step - 4.0)


## Liste uzadıkça satırlar sıklaşır, on sekizi geçince liste iki sütuna bölünür; panel ekrandan taşmaz.
func _cheat_rows() -> int:
	var count := maxi(1, _cheats().size())
	return count if count <= 18 else ceili(count / 2.0)


func _cheat_step() -> float:
	return minf(24.0, 304.0 / _cheat_rows())


func _input(event: InputEvent) -> void:
	if Lock.unlocked and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F2:
		_cheats_open = not _cheats_open
		get_viewport().set_input_as_handled()
	elif _cheats_open and event is InputEventMouseButton and event.pressed:
		var list := _cheats()
		for i in list.size():
			if _cheat_area(i).has_point(view.get_local_mouse_position()):
				get_viewport().set_input_as_handled()
				_cheats_open = false
				audio.play("al")
				(list[i][1] as Callable).call()
				return


func _draw_cheats() -> void:
	var list := _cheats()
	var wide := 212.0 + 204.0 * ((list.size() - 1) / _cheat_rows())
	var area := Rect2(634.0 - wide, 26, wide, 26 + _cheat_rows() * _cheat_step())
	view.draw_rect(area.grow(2.0), RetroUI.INK_BLACK)
	view.draw_rect(area, RetroUI.PANEL_BEIGE)
	text(Vector2(528, 40), "DENEME [F2]", RetroUI.TEXT_DARK, 10, true, 0)
	for i in list.size():
		plate(_cheat_area(i), list[i][0], RetroUI.ACCENT_AMBER, 9)


# ---------------------------------------------------------------- anlatıcı

func say(words: String) -> void:
	_talk.append(words)


func hush() -> void:
	_talk.clear()
	_line = ""


func talking() -> bool:
	return _line != "" and int(_age / LETTER) < _line.length()


func _speak(delta: float) -> void:
	if _line == "":
		if _talk.is_empty():
			return
		_line = _talk.pop_front()
		_age = 0.0
		_beep = 0
	_age += delta
	var letters := int(_age / LETTER)
	if letters < _line.length() and letters / 4 != _beep:
		_beep = letters / 4
		_voice()
	if _age > _line.length() * 0.062 + 1.8:
		_line = ""


func _voice() -> void:
	audio.vary("disket", randf_range(0.7, 0.85))


## Baloncuk: kuyruğu tip noktasına bakar.
func bubble(tip: Vector2, wide := 300.0) -> void:
	if _line == "":
		return
	# Satırlar baştan bölünür: yazı akarken kelime alt satıra zıplamaz, kutudan taşmaz.
	var rows := PackedStringArray([""])
	var full := Vector2.ZERO
	for word in _line.split(" "):
		var longer := (rows[-1] + " " + word).strip_edges()
		if rows[-1] != "" and BOLD.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x > wide:
			rows.append(word)
		else:
			rows[-1] = longer
		full.x = maxf(full.x, BOLD.get_string_size(rows[-1], HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x)
	full.y = rows.size() * BOLD.get_height(11)
	var area := Rect2(tip + Vector2(14, -full.y * 0.5 - 6.0), Vector2(full.x + 16.0, full.y + 10.0))
	view.draw_rect(Rect2(area.position + Vector2(3, 3), area.size), Color(0, 0, 0, 0.35))
	view.draw_rect(area.grow(2.0), RetroUI.INK_BLACK)
	view.draw_colored_polygon(PackedVector2Array([Vector2(area.position.x - 1.0, tip.y - 7.0), tip, Vector2(area.position.x - 1.0, tip.y + 5.0)]), RetroUI.INK_BLACK)
	view.draw_rect(area, RetroUI.STICKER)
	var left := int(_age / LETTER)
	for i in rows.size():
		view.draw_string(BOLD, area.position + Vector2(8, 13 + i * BOLD.get_height(11)), rows[i].left(maxi(0, left)), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, RetroUI.TEXT_DARK)
		left -= rows[i].length() + 1


# ---------------------------------------------------------------- çizim yardımcıları

func text(at: Vector2, words: String, tint: Color, size := 10, center := false, outline := 3) -> void:
	if center:
		at.x -= BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5
	at = at.round()
	if outline > 0:
		view.draw_string_outline(BOLD, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(RetroUI.INK_BLACK, tint.a))
	view.draw_string(BOLD, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func body(at: Vector2, words: String, wide: float, tint: Color, size := 9, lines := 5) -> void:
	view.draw_multiline_string(THIN, at, words, HORIZONTAL_ALIGNMENT_LEFT, wide, size, lines, tint)


## Kareyi ayağı verilen noktada çizer; flip sola baktırır.
func stamp(sheet: String, frame: int, foot: Vector2, zoom := 1.0, flip := false, tint := Color.WHITE, tilt := 0.0) -> void:
	var tall := W3Art.cell(sheet, frame).size.y * W3Art.PX * zoom
	view.draw_set_transform(foot, tilt, Vector2(-1.0 if flip else 1.0, 1.0))
	W3Art.stamp(view, sheet, frame, Vector2(0, -tall * 0.5), W3Art.PX * zoom, tint)
	view.draw_set_transform(Vector2.ZERO)


## Basılabilir düğme çizer; fare üstündeyse parlar. Tıklamayı dünya kendi area listesiyle bakar.
func plate(area: Rect2, words: String, tint: Color, size := 11) -> void:
	var on := area.has_point(mouse)
	view.draw_rect(Rect2(area.position + Vector2(2, 2), area.size), Color(0, 0, 0, 0.4))
	view.draw_rect(area.grow(2.0 if on else 1.5), RetroUI.STICKER if on else RetroUI.INK_BLACK)
	view.draw_rect(area, tint)
	text(area.get_center() + Vector2(0, size * 0.36), words, RetroUI.TEXT_LIGHT if tint.get_luminance() < 0.35 else RetroUI.INK_BLACK, size, true, 0)


func bar(area: Rect2, share: float, tint: Color) -> void:
	view.draw_rect(area.grow(1.0), RetroUI.INK_BLACK)
	view.draw_rect(area, RetroUI.HEADER_DARK)
	view.draw_rect(Rect2(area.position, Vector2(area.size.x * clampf(share, 0.0, 1.0), area.size.y)), tint)


func pop(at: Vector2, words: String, tint: Color, size := 11) -> void:
	_bits.append({"at": at, "vel": Vector2(randf_range(-8, 8), -34), "text": words, "tint": tint, "age": 0.0, "life": 0.9, "size": size})


func burst(at: Vector2, tint: Color, count := 10, force := 120.0) -> void:
	for i in mini(count, 260 - _bits.size()):
		_bits.append({"at": at, "vel": Vector2.from_angle(randf() * TAU) * randf_range(0.3, 1.0) * force + Vector2(0, -force * 0.4), "text": "", "tint": tint, "age": 0.0, "life": randf_range(0.3, 0.7), "size": randi_range(2, 4)})


func draw_bits(shift := Vector2.ZERO) -> void:
	for bit in _bits:
		var fade := clampf((bit.life - bit.age) * 4.0, 0.0, 1.0)
		if bit.text == "":
			view.draw_rect(Rect2((bit.at + shift).round(), Vector2(bit.size, bit.size)), Color(bit.tint, fade))
		else:
			text(bit.at + shift, bit.text, Color(bit.tint, fade), bit.size, true)


func jolt(power: float) -> void:
	_shake = maxf(_shake, power if SettingsManager.get("screen_shake") != false else 0.0)


func shaken() -> Vector2:
	return Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake
