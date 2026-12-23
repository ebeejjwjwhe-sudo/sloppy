extends Control
## Tozlu Kasa'nın açılış gösterisi: oyuncunun imleci hacklenir, çoğalır, kasayı tıklar, ışınlar,
## kasa hepsini yutar ve kabuğundan ödül çıkan dev bir imleç kusar.
## Her kare yalnızca _t zamanından çizilir. Nadirlik bilerek hiçbir yerde renkle ele verilmez.

signal finished()

const Art := preload("res://scripts/pixel_art.gd")
const KASA := "res://assets/sprites/case/kasa.png"
const CRAWLER := "res://assets/sprites/case/surungen.png"
const GIANT := "res://assets/sprites/case/dev_imlec.png"
## Sahnelerin başladığı saniyeler.
const COPY := 1.3
const DIVE := 2.4
const BEAM := 4.1
const GULP := 5.4
const HOLD := 5.9
const SPIT := 6.6
const LAND := 7.05
const CRACK := 7.6
const BIRTH := 8.2
const END := 9.0
const SWARM := 24
const HOME := Vector2(320, 208)
const STAGE := Vector2(320, 142)
const VIOLET := Color("a45be0")
const CYAN := Color("7fe9ff")
const PINK := Color("ff7ac0")
## Kasanın yüz kareleri.
enum Mug { CALM, BLINK, SCARED, HURT, STUFFED, OPEN, OUT }
const LOGS := ["imlec.exe yanit vermiyor", "SAHIBI: sen", "SAHIBI: sen degilsin", "el_koy.bat calisiyor", "farenle vedalas"]
const PLEAS := ["sen kimsin?", "ben sadece kasayim", "gidiklaniyorum", "anahtar vardi, ANAHTAR!", "tamam, konusurum"]

var playing := false
var _t := 0.0
var _won: SkinData
var _old: Texture2D
var _from := Vector2.ZERO
var _cues: Array[Dictionary] = []
var _rain := false
var _plea := ""
var _shake := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hide()


## Kasanın kendisi; bekleme ekranı da bunu kullanır. look: gözlerin baktığı nokta (canvas konumu).
static func draw_kasa(canvas: CanvasItem, mug: int, at: Vector2, zoom: float, look: Vector2, tilt := 0.0, squash := Vector2.ONE, tint := Color.WHITE) -> void:
	canvas.draw_set_transform(at, tilt, squash * zoom)
	_cell(canvas, KASA, mug, 7, tint)
	if mug in [Mug.CALM, Mug.SCARED, Mug.STUFFED, Mug.OPEN]:
		var aim := (look - at) / zoom
		for ball: Vector3 in [Vector3(-15, -14, 14), Vector3(18, -13, 9)]:
			var eye := Vector2(ball.x, ball.y)
			var size := ball.z * (0.24 if mug == Mug.SCARED else 0.4)
			var pupil := eye + (aim - eye).limit_length(ball.z - size - 2.0)
			if mug == Mug.CALM:
				pupil.y = maxf(pupil.y, eye.y + 1.0)
			canvas.draw_circle(pupil, size, RetroUI.INK_BLACK)
			canvas.draw_rect(Rect2(pupil - Vector2(size, size) * 0.5, Vector2(2, 2)), Color.WHITE)
	canvas.draw_set_transform(Vector2.ZERO)


static func _cell(canvas: CanvasItem, path: String, frame: int, count: int, tint := Color.WHITE) -> void:
	var page := Art.texture(path)
	var extent := page.get_size() / Vector2(count, 1)
	canvas.draw_texture_rect_region(page, Rect2(-extent * 0.5, extent), Rect2(Vector2(extent.x * frame, 0), extent), tint)


func play(won: SkinData, from: Vector2) -> void:
	_won = won
	_t = 0.0
	_from = from
	_rain = randf() < 0.5
	_plea = PLEAS.pick_random()
	_shake = 0.0
	var skin := SkinCatalog.worn("cursor")
	_old = Art.texture(skin.sprite_path if skin != null else GameManager.get_equipped_glove().sprite_path)
	_cues.clear()
	_cue(0.12, AudioManager.play_case.bind("hack"))
	_cue(0.75, AudioManager.play_case.bind("hack", 1.3))
	for k in 5:
		_cue(COPY + 0.2 * k, AudioManager.play_case.bind("copy", 0.8 + 0.14 * k))
	for i in SWARM:
		_cue(_hit_time(i), _knock.bind(i))
	_cue(BEAM + 0.12, AudioManager.play_case.bind("beam"))
	_cue(GULP + 0.1, AudioManager.play_case.bind("gulp"))
	_cue(SPIT - 0.1, AudioManager.play_case.bind("burp"))
	_cue(LAND, _bump.bind(9.0))
	_cue(LAND, AudioManager.play_case_slam)
	_cue(CRACK, AudioManager.play_break.bind(true))
	_cue(CRACK + 0.3, AudioManager.play_break.bind(true))
	_cue(BIRTH - 0.2, AudioManager.play_case.bind("birth"))
	_cue(BIRTH, _bump.bind(6.0))
	_cues.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at < b.at)
	playing = true
	GameManager.cursor_hijacked = true
	show()
	queue_redraw()


func _cue(at: float, action: Callable) -> void:
	_cues.append({"at": at, "do": action})


func _knock(i: int) -> void:
	AudioManager.play_case_knock(i)
	_bump(2.5)


func _bump(force: float) -> void:
	_shake = maxf(_shake, force)


func skip(instantly := false) -> void:
	if not playing or (_t < 0.3 and not instantly):
		return
	_t = END
	_cues.clear()
	_shake = 0.0
	AudioManager.play_case("birth")
	_complete()


func stop() -> void:
	playing = false
	_cues.clear()
	position = Vector2.ZERO
	GameManager.cursor_hijacked = false
	hide()


func _complete() -> void:
	playing = false
	position = Vector2.ZERO
	GameManager.cursor_hijacked = false
	finished.emit()
	queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	while not _cues.is_empty() and _cues[0].at <= _t:
		_cues.pop_front().do.call()
	_shake = maxf(0.0, _shake - delta * 26.0)
	position = Vector2.ZERO
	if SettingsManager.get_value(&"shake") and _shake > 0.0:
		position = Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake)).round()
	if playing and _t >= END:
		_complete()
	queue_redraw()


# 0..1 arası ilerleme.
func _part(from: float, to: float) -> float:
	return clampf((_t - from) / (to - from), 0.0, 1.0)


func _rand(i: int, salt: float) -> float:
	return fposmod(sin(i * 12.9898 + salt * 78.233) * 43758.5453, 1.0)


func _draw() -> void:
	if _won == null:
		return
	_draw_back()
	if _t < SPIT:
		_draw_victim()
	if _t < COPY:
		_draw_hijack()
	elif _t < HOLD:
		_draw_swarm()
	if _t >= SPIT:
		_draw_wreck()
		if _t < BIRTH:
			_draw_giant()
		else:
			_draw_birth()
	if playing:
		_words("SPACE / TIK : ATLA", 348, 8, RetroUI.TEXT_DIM)


func _words(line: String, y: float, size: int, tint: Color, x := 320.0) -> void:
	draw_string(RetroUI.TITLE_FONT, Vector2(x - 300, y), line, HORIZONTAL_ALIGNMENT_CENTER, 600, size, tint)


# Masa kararır, arkadan kod yağar. Işın sırasında renk mora döner.
func _draw_back() -> void:
	var heat := _part(BEAM, GULP) * (1.0 - _part(GULP, HOLD))
	draw_rect(Rect2(-20, -20, 680, 400), Color(RetroUI.BG_CRT.lerp(Color("3a1458"), heat * 0.8), minf(1.0, _t * 4.0) if playing else 1.0))
	var fade := 0.22 * minf(1.0, _t * 2.0) * (1.0 - _part(HOLD, SPIT) if _t < SPIT else 0.45)
	for i in 34:
		var fall := fposmod(_rand(i, 1.0) * 420.0 + _t * (40.0 + 90.0 * _rand(i, 2.0)), 420.0) - 30.0
		var glyph := ["0", "1", ">_", "x", "??", "//"][int(_rand(i, 3.0) * 6.0 + _t * 3.0) % 6] as String
		draw_string(ThemeDB.fallback_font, Vector2(8 + i * 19, fall), glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(VIOLET, fade))


func _draw_victim() -> void:
	var mug := Mug.CALM
	var squash := Vector2.ONE
	var tilt := 0.0
	var tint := Color.WHITE
	var line := ""
	var enter := _part(0.0, 0.3)
	var zoom := 4.0 / 3.0
	if _t < COPY:
		mug = Mug.BLINK if fmod(_t, 0.9) > 0.8 else Mug.CALM
		line = "o imlec senin mi?" if _t > 0.55 else ""
	elif _t < DIVE:
		mug = Mug.SCARED
		tilt = 0.02 * sin(_t * 50.0)
		line = _plea
	elif _t < BEAM:
		# Son çarpmadan beri geçen süreye göre ezilir.
		var last := 9.0
		var side := 1.0
		for i in SWARM:
			var ago := _t - _hit_time(i)
			if ago >= 0.0 and ago < last:
				last = ago
				side = 1.0 if i % 2 == 0 else -1.0
		var jolt := maxf(0.0, 1.0 - last / 0.12)
		mug = Mug.HURT if jolt > 0.0 or fmod(_t, 0.4) < 0.2 else Mug.SCARED
		squash = Vector2(1.0 + 0.12 * jolt, 1.0 - 0.12 * jolt)
		tilt = 0.07 * jolt * side
		line = "TIKLAMA!" if fmod(_t, 0.7) < 0.45 else ""
	elif _t < GULP:
		var swell := _part(BEAM + 0.15, GULP)
		mug = Mug.HURT if swell < 0.75 else Mug.STUFFED
		squash = Vector2.ONE * (1.0 + 0.22 * swell + 0.02 * swell * sin(_t * 70.0))
		tilt = 0.05 * swell * sin(_t * 47.0)
		tint = Color.WHITE.lerp(Color(1.5, 1.0, 1.7), swell)
	elif _t < HOLD:
		mug = Mug.OPEN
		var pull := _part(GULP, HOLD)
		squash = Vector2(1.2 - 0.1 * pull, 1.16 + 0.12 * sin(pull * PI))
	else:
		# Ağzı dolu, bir an her şey susar; sonra midesi gelir.
		mug = Mug.STUFFED
		var sick := _part(HOLD + 0.25, SPIT)
		squash = Vector2(1.0 + 0.1 * sin(_t * 30.0) * sick, 1.0 - 0.1 * sin(_t * 30.0) * sick - 0.12 * sick)
		tint = Color.WHITE.lerp(Color(0.72, 1.15, 0.7), sick)
		line = "..." if sick < 0.3 else "mmhpf"
	draw_set_transform(HOME + Vector2(0, 80), 0.0, Vector2(1, 0.22))
	draw_circle(Vector2.ZERO, 74, Color(0.05, 0.03, 0.08, 0.6 * enter))
	draw_set_transform(Vector2.ZERO)
	draw_kasa(self, mug, HOME + Vector2(0, 40.0 * (1.0 - enter)), zoom, _leader(), tilt, squash, Color(tint, enter))
	if _t >= DIVE and _t < GULP:
		_draw_dents()
	RetroUI.draw_bubble(self, HOME + Vector2(66, -72), line)


# İlk imleç: kasanın baktığı yer.
func _leader() -> Vector2:
	if _t < COPY:
		return _hijack_at()
	return _swarm_at(0)


func _draw_dents() -> void:
	for i in SWARM:
		var ago := _t - _hit_time(i)
		if ago < 0.0:
			continue
		var spot := _hit_point(i)
		if ago < 0.45:
			draw_string(RetroUI.TITLE_FONT, spot + Vector2(-9, -8 - ago * 40.0), "TIK!", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(Color.WHITE, 1.0 - ago / 0.45))
		if ago < 0.1:
			for k in 8:
				var ray := Vector2.from_angle(k * TAU / 8)
				draw_line(spot + ray * (4 + ago * 120.0), spot + ray * (12 + ago * 160.0), RetroUI.STICKER, 2)
		if i % 3 == 0:
			draw_polyline(PackedVector2Array([spot + Vector2(-7, -3), spot + Vector2(-1, 1), spot + Vector2(2, -4), spot + Vector2(8, 3)]), RetroUI.INK_BLACK, 2)


# ---------------------------------------------------------------- 1: imleç ele geçirilir

func _hijack_at() -> Vector2:
	var goal := Vector2(320, 74)
	var pull := smoothstep(0.35, 1.1, _t)
	# Oyuncunun elinden kurtulmaya çalışır gibi zikzak çizer.
	return _from.lerp(goal, pull) + Vector2(sin(_t * 31.0), cos(_t * 27.0)) * 12.0 * sin(pull * PI) + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (2.0 if _t > 0.12 else 0.0)


func _draw_hijack() -> void:
	for i in LOGS.size():
		var born := 0.1 + i * 0.2
		if _t < born:
			continue
		var box := Rect2([Vector2(24, 40), Vector2(452, 60), Vector2(40, 150), Vector2(470, 176), Vector2(236, 22)][i], Vector2(152, 38))
		var pop := minf(1.0, (_t - born) / 0.08)
		draw_set_transform(box.get_center(), 0.0, Vector2.ONE * (0.6 + 0.4 * pop))
		box.position = -box.size * 0.5
		draw_style_box(RetroUI.make_window_style(), box)
		draw_rect(Rect2(box.position + Vector2(4, 4), Vector2(box.size.x - 8, 10)), RetroUI.ACCENT_RED)
		draw_string(RetroUI.TITLE_FONT, box.position + Vector2(8, 12), "HATA %d" % (404 + i), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
		draw_string(ThemeDB.fallback_font, box.position + Vector2(8, 28), LOGS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.INK_BLACK)
		draw_set_transform(Vector2.ZERO)
	var at := _hijack_at()
	# Fişli kablolar imleci yakalar.
	for side: int in [-1, 1]:
		var hand := HOME + Vector2(side * 76, 14)
		var reach := smoothstep(0.25, 0.6, _t)
		var tip := hand.lerp(at + Vector2(side * 9, 8), reach)
		var bend := hand.lerp(tip, 0.5) + Vector2(side * 46.0 * sin(reach * PI * 0.5), 10.0 * sin(_t * 20.0))
		var line := PackedVector2Array()
		for k in 13:
			var u := k / 12.0
			line.append(hand.lerp(bend, u).lerp(bend.lerp(tip, u), u))
		draw_polyline(line, RetroUI.STICKER, 7)
		draw_polyline(line, RetroUI.INK_BLACK, 5)
		draw_polyline(line, Color("4a4458"), 3)
	var turn := smoothstep(0.7, COPY, _t)
	var extent := _old.get_size()
	var big := 1.0 + 0.6 * turn
	if fmod(_t, 0.16) < 0.09 or turn < 0.05:
		for ghost: Array in [[Vector2(-3, 0), Color(1, 0.2, 0.4, 0.6)], [Vector2(3, 1), Color(0.2, 1, 1, 0.6)], [Vector2.ZERO, Color.WHITE]]:
			var slip: Vector2 = ghost[0] * (1.0 + 2.0 * turn) if _t > 0.12 else Vector2.ZERO
			draw_texture_rect(_old, Rect2(at - Vector2.ONE + slip, extent * big), false, ghost[1])
	else:
		_crawler(at + extent * 0.5, 0, 0.0, 0.6 + 0.6 * turn)
	if turn > 0.0:
		for k in 5:
			var y := _rand(int(_t * 24.0) + k, 5.0) * 30.0
			draw_rect(Rect2(at + Vector2(_rand(k + int(_t * 30.0), 6.0) * 16.0 - 8.0, y), Vector2(20, 2)), [CYAN, PINK, Color.WHITE][k % 3])


func _crawler(at: Vector2, pose: int, turn: float, zoom := 1.0, tint := Color.WHITE) -> void:
	draw_set_transform(at, turn, Vector2.ONE * zoom)
	_cell(self, CRAWLER, pose, 4, tint)
	draw_set_transform(Vector2.ZERO)


# ---------------------------------------------------------------- 2-4: sürü

func _alive() -> int:
	return mini(SWARM, 1 << int((_t - COPY) / 0.2 + 1.0)) if _t < DIVE else SWARM


func _hit_time(i: int) -> float:
	return DIVE + 0.22 + i * 0.058


func _hit_point(i: int) -> Vector2:
	return HOME + Vector2(lerpf(-46, 46, _rand(i, 7.0)), lerpf(-50, 42, _rand(i, 8.0)))


func _ring_at(i: int, reach := 1.0) -> Vector2:
	var a := i * TAU / SWARM + _t * 1.5
	return HOME + Vector2(0, -22) + Vector2(cos(a) * 222.0, sin(a) * 128.0) * reach


func _swarm_at(i: int) -> Vector2:
	if _t < DIVE:
		# Yeni kopya, kopyalandığı imlecin yerinden halkaya koşar.
		var born := COPY + 0.2 * ceilf(log(i + 1.0) / log(2.0))
		var parent := Vector2(320, 74) if i == 0 else _ring_at(i / 2)
		return parent.lerp(_ring_at(i), smoothstep(born, born + 0.4, _t))
	if _t < BEAM:
		var hit := _hit_time(i)
		var start := Vector2(lerpf(60, 580, _rand(i, 9.0)), -40.0) if _rain else _ring_at(i)
		var lead := smoothstep(DIVE, DIVE + 0.2, _t) if _rain else 0.0
		var base := _ring_at(i).lerp(start, lead)
		if _t < hit:
			return base.lerp(_hit_point(i), pow(clampf(1.0 - (hit - _t) / 0.2, 0.0, 1.0), 2.0))
		return _hit_point(i).lerp(_ring_at(i), smoothstep(hit, hit + 0.45, _t)) + Vector2(0, -34.0 * sin(PI * clampf((_t - hit) / 0.45, 0.0, 1.0)))
	if _t < GULP:
		return _ring_at(i, 1.0 - 0.18 * _part(BEAM, GULP))
	# Kasa hepsini höpürdeterek içine çeker.
	var pull := pow(clampf((_t - GULP - 0.01 * i) / 0.27, 0.0, 1.0), 2.0)
	var from := _ring_at(i, 0.82)
	return from.lerp(HOME + Vector2(0, 30), pull) + (from - HOME).orthogonal() * 0.35 * sin(pull * PI)


func _draw_swarm() -> void:
	var beaming := _t >= BEAM + 0.12 and _t < GULP
	var core := HOME + Vector2(0, -10)
	if beaming:
		_draw_beams(core)
	for i in _alive():
		var at := _swarm_at(i)
		var aim := (_hit_point(i) if _t >= DIVE and _t < BEAM else core) - at
		var pose := 2 if beaming else int(_t * 12.0 + i) % 2
		if _t >= DIVE and _t < BEAM and _t > _hit_time(i) and _t < _hit_time(i) + 0.45:
			pose = 3
		# Sprite'ın ucu sol üste bakar.
		var turn := aim.angle() - Vector2(-13, -17).angle() if _t >= DIVE else 0.25 * sin(_t * 9.0 + i)
		var zoom := 1.0 if _t < GULP else 1.0 - 0.7 * pow(clampf((_t - GULP - 0.01 * i) / 0.27, 0.0, 1.0), 2.0)
		if _t >= GULP and _t > GULP + 0.27 + 0.01 * i:
			continue
		_crawler(at, pose, turn, zoom)
	if _t < DIVE:
		for k in 5:
			var ago := _t - COPY - 0.2 * k
			if ago > 0.0 and ago < 0.5:
				var x: float = [320.0, 210.0, 430.0, 130.0, 510.0][k]
				_words("CTRL+V", 118 - 26 * ago + 14 * (k % 2), 12, Color(Color.WHITE, 1.0 - ago / 0.5), x)


func _draw_beams(core: Vector2) -> void:
	var power := _part(BEAM + 0.12, GULP)
	for i in SWARM:
		var grow := clampf((_t - BEAM - 0.12 - i * 0.02) / 0.12, 0.0, 1.0)
		if grow <= 0.0:
			continue
		var at := _swarm_at(i)
		var tip := at + at.direction_to(core) * 20.0
		var end := tip.lerp(core, grow)
		var wide := 2.0 + 3.0 * power + sin(_t * 60.0 + i)
		draw_line(tip, end, Color([VIOLET, CYAN, PINK][i % 3], 0.75), wide + 3.0)
		draw_line(tip, end, Color.WHITE, wide * 0.5)
	for k in 3:
		draw_arc(core, 20.0 + 44.0 * power + 14.0 * fposmod(_t * 3.0 + k / 3.0, 1.0), 0, TAU, 36, Color([CYAN, PINK, VIOLET][k], 0.6), 2)
	draw_circle(core, 6.0 + 24.0 * power + 2.0 * sin(_t * 50.0), Color(1, 1, 1, 0.75))


# ---------------------------------------------------------------- 5-6: kusma ve doğum

# Bayılan kasa sahneden kayar.
func _draw_wreck() -> void:
	var away := smoothstep(LAND, CRACK, _t)
	var at := HOME.lerp(Vector2(76, 236), away)
	var mug := Mug.OPEN if _t < LAND else Mug.OUT
	draw_kasa(self, mug, at, lerpf(4.0 / 3.0, 0.9, away), STAGE, -0.32 * away, Vector2(1.0, 1.0 + 0.2 * (1.0 - _part(SPIT, LAND))))
	if _t < LAND + 0.1:
		_bits(HOME + Vector2(0, 26), SPIT, 26, 11.0, [Color("8fce5a"), VIOLET, Color("c9e8a0")], 190.0)
		_words("BUARGH", 60, 30, RetroUI.STICKER)
	elif _t < CRACK:
		RetroUI.draw_bubble(self, at + Vector2(46, -52), "pardon")


func _draw_giant() -> void:
	var fly := _part(SPIT, LAND)
	var at := (HOME + Vector2(0, 26)).lerp(STAGE + Vector2(0, 18), fly) + Vector2(0, -90.0 * sin(fly * PI))
	var zoom := lerpf(0.15, 1.7, fly * fly)
	var turn := (1.0 - fly) * 12.0
	var squash := Vector2.ONE
	var pose := 0
	if _t >= LAND:
		var settle := exp(-(_t - LAND) * 9.0)
		squash = Vector2(1.0 + 0.35 * settle * cos((_t - LAND) * 34.0), 1.0 - 0.35 * settle * cos((_t - LAND) * 34.0))
		_bits(STAGE + Vector2(0, 116), LAND, 18, 23.0, [Color("8d8790"), Color("a9adb8")], 150.0)
	if _t >= CRACK:
		pose = 1
		var strain := _part(CRACK, BIRTH)
		turn = 0.10 * strain * sin(_t * 75.0)
		squash = Vector2.ONE * (1.0 + 0.12 * strain * absf(sin(_t * 22.0)))
		_bits(STAGE, CRACK, 10, 5.0, [VIOLET, Color("4b2768")], 130.0)
		_bits(STAGE, CRACK + 0.3, 12, 8.0, [VIOLET, Color("4b2768")], 150.0)
	draw_set_transform(at, turn, squash * zoom)
	_cell(self, GIANT, pose, 2)
	draw_set_transform(Vector2.ZERO)
	if _t >= CRACK and _t < CRACK + 0.35:
		RetroUI.draw_bubble(self, at + Vector2(58, -44), "karnim agriyor")


func _draw_birth() -> void:
	var ago := _t - BIRTH
	# Kabuğun iki yarısı savrulur.
	if ago < 0.9:
		var page := Art.texture(GIANT)
		var extent := page.get_size() / Vector2(2, 1)
		for half in 2:
			var side := -1.0 if half == 0 else 1.0
			var region := Rect2(extent.x, extent.y * 0.42 * half, extent.x, extent.y * (0.42 if half == 0 else 0.58))
			var at := STAGE + Vector2(side * 260.0 * ago, 18 + (-60.0 if half == 0 else 40.0) - 170.0 * ago + 420.0 * ago * ago)
			draw_set_transform(at, side * ago * 5.0, Vector2.ONE * 1.7)
			draw_texture_rect_region(page, Rect2(-region.size * 0.5, region.size), region)
			draw_set_transform(Vector2.ZERO)
		_bits(STAGE, BIRTH, 34, 31.0, [VIOLET, Color("c79af0"), Color("8fce5a"), Color.WHITE], 230.0)
	if ago < 0.16 and playing and SettingsManager.get_value(&"flash"):
		draw_rect(Rect2(-20, -20, 680, 400), Color(1, 1, 1, 0.55 * (1.0 - ago / 0.16)))
	_draw_party()
	_draw_prize(ago)


# Kalan ucubeler ödülün altında halay çeker.
func _draw_party() -> void:
	var join := smoothstep(BIRTH + 0.2, END, _t) if playing else 1.0
	for i in 5:
		var beat := _t * 7.0 + i * 0.6
		var at := Vector2(660 - 190.0 * join + i * 34.0, 262 - absf(sin(beat)) * 9.0)
		_crawler(at, int(beat / PI) % 2, 0.18 * sin(beat), 1.0)


func _draw_prize(ago: float) -> void:
	var pop := 1.0 - exp(-ago * 9.0) * cos(ago * 26.0) if playing else 1.0
	var icon := SkinCatalog.icon(_won, int(_t * 7.0) % 4)
	var room := Vector2(150, 118)
	var extent := icon.get_size()
	# Ekran 3 kat büyütülür: üçte birlik adımlarda pikseller keskin kalır.
	var zoom := maxf(1.0, floorf(minf(room.x / extent.x, room.y / extent.y) * 3.0) / 3.0)
	if _won.slot in [SkinData.Slot.BOT, SkinData.Slot.ENEMY]:
		zoom = minf(zoom, 2.0)
	var at := STAGE + Vector2(0, 3.0 * sin(_t * 2.6))
	# Yerden göğe değil, kabuktan sarkan salya.
	for k in 5:
		var x := -32.0 + k * 16.0
		var drip := (10.0 + 12.0 * _rand(k, 4.0)) * maxf(0.0, 1.0 - ago * 0.5) * minf(1.0, ago * 6.0)
		if drip > 0.5:
			draw_rect(Rect2(at + Vector2(x, extent.y * zoom * 0.5 - 4), Vector2(3, drip)), Color("8fce5a"))
	draw_set_transform(STAGE + Vector2(0, 66), 0.0, Vector2(1, 0.2))
	draw_circle(Vector2.ZERO, 58.0 * clampf(pop, 0.0, 1.2), Color(0.05, 0.03, 0.08, 0.6))
	draw_set_transform(at, 0.05 * sin(_t * 1.9), Vector2.ONE * zoom * pop)
	draw_texture(icon, -extent * 0.5)
	draw_set_transform(Vector2.ZERO)


# Deterministik parçacık: aynı an her zaman aynı görünür.
func _bits(from: Vector2, born: float, count: int, salt: float, tints: Array, speed: float) -> void:
	var ago := _t - born
	if ago < 0.0 or ago > 1.1:
		return
	for i in count:
		var way := Vector2.from_angle(-PI * _rand(i, salt)) * speed * (0.4 + 0.9 * _rand(i, salt + 1.0))
		var at := from + way * ago + Vector2(0, 330.0 * ago * ago)
		var size := 3.0 + 4.0 * _rand(i, salt + 2.0)
		draw_rect(Rect2(at.round(), Vector2(size, size)), Color(tints[i % tints.size()], clampf((1.1 - ago) * 3.0, 0.0, 1.0)))
