extends Node2D
## Bittekin'in tur ortasında haritaya dalması. Tıklanınca bir hediye verir (hız, güç, sümük, yara bandı, hapşırık),
## çok nadiren kilitlenip ekrandaki her orbu ve düşmanı keser, sonra sümüğünü yalayıp terliğini arar.
## Lafları bittekin_lines.gd'dedir. world_scene.gd en sona ekler: tıklamayı herkesten önce görür.

const Lines := preload("res://scripts/bittekin_lines.gd")
const Slime := preload("res://scripts/bittekin_slime.gd")
const Mug := BittekinArt.Mug
enum Step { AWAY, ENTER, WAIT, GIVE, AFTER, LEAVE }
const GIFTS := ["hiz", "guc", "sumuk", "yara", "hapsirik"]
const TITLES := {"hiz": "HIZ x1.5", "guc": "GÜÇ x1.5", "sumuk": "SÜMÜK MAYINI", "yara": "+%20 CAN", "hapsirik": "HAPŞUUU!"}
## Hediyenin yerine katliam gelme olasılığı.
const RAMPAGE := 0.08
const FIRST := Vector2(8, 14)
const AGAIN := Vector2(24, 38)
const STAY := 7.0
const ZOOM := 2.0 / 3.0
const BODY := Rect2(-36, -108, 72, 108)
## Katliam sahnesinin anları.
const FACE := 0.8
const HUNT := 3.1
const SHEATHE := 4.9
const KILL := 6.2

## Ekran görüntüsü araçları için: kendiliğinden gelmez.
var muted := false
var step := Step.AWAY
var _due := 10.0
var _clock := 0.0
var _age := 0.0
var _side := -1.0
var _falling := false
var _gift := ""
var _forced := ""
var _given := false
var _line := ""
var _line_left := 0.0
var _poked := 0.0
var _hold := 0.0
var _said := 0
## Katliam: -1 kapalı.
var _cut := -1.0
var _marks: PackedVector2Array = []
var _hops := 0
var _layer := CanvasLayer.new()
var _front := Control.new()


func _ready() -> void:
	z_index = 7
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hide()
	_layer.layer = 4
	add_child(_layer)
	_front.size = Vector2(640, 360)
	_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_front.draw.connect(_paint)
	_layer.add_child(_front)
	GameManager.run_started.connect(_reset)
	GameManager.run_ended.connect(_reset.unbind(1))
	GameManager.progress_restored.connect(_reset)
	GameManager.boss_ready.connect(func() -> void:
		if step in [Step.ENTER, Step.WAIT]:
			_go(Step.LEAVE))


func _exit_tree() -> void:
	_stop_cut()


func _reset() -> void:
	_stop_cut()
	step = Step.AWAY
	_forced = ""
	_due = randf_range(FIRST.x, FIRST.y)
	hide()
	_front.queue_redraw()


## Admin: hemen gelir ve tıklanmayı beklemeden bu hediyeyi verir ("kiyim" = katliam).
func summon(gift: String) -> void:
	_stop_cut()
	_forced = gift
	_arrive()


func _arrive() -> void:
	_side = -1.0 if randf() < 0.5 else 1.0
	_falling = randf() < 0.45
	_said = 0
	_go(Step.ENTER)
	_say(Lines.pick("ARRIVE"))
	show()


func _go(next: Step) -> void:
	step = next
	_age = 0.0


func _say(words: String) -> void:
	_line = words
	_line_left = 1.7 + words.length() * 0.045
	AudioManager.play_guide("goof")


func _spot() -> Vector2:
	return Vector2(320.0 + 238.0 * _side, 294.0)


func _hit(point: Vector2) -> bool:
	return BODY.has_point(point - position)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"attack") or GameManager.is_admin_open or not GameManager.is_gameplay_active():
		return
	var point: Vector2 = position + make_input_local(event).position if event is InputEventMouse else get_global_mouse_position()
	if step in [Step.ENTER, Step.WAIT] and _hit(point):
		get_viewport().set_input_as_handled()
		accept()


# Sahne sürerken ağaç ya da başka pencere açılmasın; ESC ve admin tuşları çalışır.
func _input(event: InputEvent) -> void:
	if _cut < 0.0 or not (event is InputEventKey or event is InputEventMouseButton):
		return
	if event is InputEventKey and (event.is_action(&"ui_cancel") or event.is_action(&"pause") or event.keycode in [KEY_F1, KEY_F2]):
		return
	if GameManager.is_admin_open:
		return
	get_viewport().set_input_as_handled()


func accept() -> void:
	_poked = 0.3
	_given = false
	_gift = _forced
	if _gift.is_empty():
		_gift = "kiyim" if randf() < RAMPAGE else GIFTS.pick_random()
	_forced = ""
	_go(Step.GIVE)
	if _gift == "kiyim":
		_begin_cut()
	else:
		_say(Lines.pick("GIFT_" + _gift))


func _give() -> void:
	var g := GameManager
	var mouth := position + Vector2(4, -62)
	var spawner := get_tree().get_first_node_in_group(CockroachSpawner.GROUP) as CockroachSpawner
	AudioManager.play_guide("gift")
	match _gift:
		"hiz":
			g.bit_speed_left = g.BIT_TIME
		"guc":
			g.bit_power_left = g.BIT_TIME
		"yara":
			g.heal_player(g.max_hp * 0.2)
		"hapsirik":
			if spawner != null:
				ByteDrop.scatter(spawner, mouth, g.get_current_orb_base_byte() * g.byte_multiplier * 6.0)
			g.request_screen_shake.emit(4.0, 0.25)
		"sumuk":
			if spawner == null:
				return
			# Biri prizin önüne, ikisi düşmanların üstüne.
			var spots: Array[Vector2] = [Vector2(320, 278)]
			for bug: Node2D in get_tree().get_nodes_in_group(Cockroach.GROUP):
				if spots.size() < 3 and bug.position.y > 70.0 and spots.all(func(at: Vector2) -> bool: return at.distance_to(bug.position) > 80.0):
					spots.append(bug.position)
			while spots.size() < 3:
				spots.append(Vector2(randf_range(120, 520), randf_range(120, 240)))
			for at in spots:
				var pool := Slime.new()
				pool.launch(mouth, at)
				spawner.add_child(pool)


# ---------------------------------------------------------------- her kare

func _process(delta: float) -> void:
	if _cut >= 0.0:
		# ESC ile duraklatılırsa sahne bekler; yoksa kesme anı boşa gider.
		if GameManager.is_any_panel_open() or GameManager.is_admin_open:
			return
		_tick_cut(delta / maxf(0.01, Engine.time_scale))
		return
	if not GameManager.is_gameplay_active() or GameManager.run_intro:
		_front.queue_redraw()
		return
	_front.queue_redraw()
	_clock += delta
	if step == Step.AWAY:
		_due -= delta
		if _due <= 0.0 and not muted and not GameManager.boss_active and "intro" in GameManager.guide_seen:
			_arrive()
		return
	_age += delta
	_poked = maxf(0.0, _poked - delta)
	_line_left -= delta
	queue_redraw()
	match step:
		Step.ENTER:
			var t := minf(1.0, _age / (0.55 if _falling else 1.1))
			position = _spot() + (Vector2(0, -330.0 * (1.0 - t * t)) if _falling else Vector2(_side * 150.0 * (1.0 - t), 0))
			if t >= 1.0:
				_go(Step.WAIT)
				if _falling:
					_poked = 0.3
					AudioManager.play_guide("splat")
					GameManager.request_screen_shake.emit(3.0, 0.15)
		Step.WAIT:
			if not _forced.is_empty() and _age > 0.9:
				accept()
				return
			# Basılı tutarak oynayan da üstünde durunca hediyesini alır.
			var over := Input.is_action_pressed(&"attack") and not GameManager.is_admin_open and _hit(get_global_mouse_position())
			_hold = _hold + delta if over else 0.0
			if _hold > 0.25:
				_hold = 0.0
				accept()
			elif _age >= STAY:
				_say(Lines.pick("IGNORED"))
				_go(Step.LEAVE)
			elif _line_left <= 0.0:
				_say(Lines.pick("BEG"))
		Step.GIVE:
			if not _given and _age >= 0.55:
				_given = true
				_give()
			if _age >= 2.3 and _said == 0:
				_said = 1
				_say(Lines.pick("RAGEBAIT"))
			if _age >= 4.8:
				_go(Step.LEAVE)
		Step.AFTER:
			if _said == 0:
				_said = 1
				_say(Lines.pick("LICK"))
				AudioManager.play_guide("lick")
			elif _said == 1 and _age >= 1.9:
				_said = 2
				_say(Lines.SLIPPER[0])
			elif _said == 2 and _age >= 4.4:
				_say(Lines.SLIPPER[1])
				_go(Step.LEAVE)
		Step.LEAVE:
			position = _spot() + Vector2(_side * 170.0 * pow(_age / 1.9, 1.5), 0)
			if _age >= 1.9:
				step = Step.AWAY
				_due = randf_range(AGAIN.x, AGAIN.y)
				hide()


func _mug() -> BittekinArt.Mug:
	if _poked > 0.0:
		return Mug.POKED
	if step == Step.AFTER and _age < 1.7:
		return Mug.LICK if fmod(_age, 0.5) < 0.36 else Mug.SNORT
	if step == Step.GIVE:
		if _gift in ["sumuk", "hapsirik"] and _age < 0.8:
			return Mug.SNORT if _age < 0.5 else Mug.SHOUT
	if _line_left > 0.9:
		return BittekinArt.chatter("s", _clock)
	return Mug.SIDE if step == Step.WAIT and _age > STAY - 2.0 else BittekinArt.idle(_clock)


func _draw() -> void:
	if _cut >= 0.0:
		return
	var walking := step in [Step.ENTER, Step.LEAVE] and not (_falling and step == Step.ENTER)
	var tilt := 0.16 * sin(_clock * 11.0) if walking else 0.05 * sin(_clock * 2.0)
	var lift := -7.0 * absf(sin(_clock * 11.0)) if walking else 0.0
	var squash := Vector2(1.0 + 0.012 * sin(_clock * 3.0), 1.0 - 0.02 * sin(_clock * 3.0))
	if _falling and step == Step.ENTER:
		tilt = 0.5 * sin(_clock * 16.0)
		squash = Vector2(0.88, 1.14)
	if _poked > 0.0:
		squash += Vector2(0.26, -0.26) * sin(_poked / 0.3 * PI)
	# Terliğini ararken eğilip iki yana bakar.
	if step == Step.AFTER and _age > 1.9:
		tilt = 0.24 * signf(sin(_age * 3.2))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.3))
	draw_circle(Vector2.ZERO, 34.0, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO)
	BittekinArt.draw(self, _mug(), Vector2(0, lift), ZOOM, 0.3 * sin(_clock * 2.6), tilt, squash)
	if step == Step.WAIT:
		# Tıklanabilir olduğunu belli eden zıplayan ok.
		var y := -116.0 - 4.0 * absf(sin(_clock * 6.0))
		draw_colored_polygon(PackedVector2Array([Vector2(-9, y - 9), Vector2(9, y - 9), Vector2(0, y + 3)]), RetroUI.INK_BLACK)
		draw_colored_polygon(PackedVector2Array([Vector2(-6, y - 8), Vector2(6, y - 8), Vector2(0, y)]), RetroUI.ACCENT_AMBER)
	if step == Step.GIVE and _given and _age < 2.1:
		var up := (_age - 0.55) / 1.55
		var at := Vector2(-120, -118.0 - 14.0 * up)
		draw_string_outline(RetroUI.TITLE_FONT, at, TITLES[_gift], HORIZONTAL_ALIGNMENT_CENTER, 240, 15, 6, RetroUI.INK_BLACK)
		draw_string(RetroUI.TITLE_FONT, at, TITLES[_gift], HORIZONTAL_ALIGNMENT_CENTER, 240, 15, RetroUI.ACCENT_AMBER)
	if _line_left > 0.0:
		RetroUI.draw_bubble(self, Vector2(-_side * 16.0, -100.0 if step != Step.GIVE else -96.0), _line)


# ---------------------------------------------------------------- katliam

func _begin_cut() -> void:
	_cut = 0.0
	_hops = 0
	_marks.clear()
	GameManager.bit_show = true
	for group: StringName in [Cockroach.GROUP, CodeBlock.GROUP, SlopObject.GROUP]:
		for target: Node2D in get_tree().get_nodes_in_group(group):
			if _marks.size() < 40 and Rect2(0, 40, 640, 320).has_point(target.global_position):
				_marks.append(target.global_position)
	if _marks.is_empty():
		_marks.append(Vector2(320, 180))
	_say("Bi dakka.")
	queue_redraw()


func _stop_cut() -> void:
	if _cut < 0.0:
		return
	_cut = -1.0
	GameManager.bit_show = false
	AudioManager.stop_mood()


func _tick_cut(delta: float) -> void:
	var before := _cut
	_cut += delta
	_clock += delta
	if before < FACE and _cut >= FACE:
		AudioManager.play_guide("lock")
	if _cut >= HUNT and _cut < SHEATHE:
		var hop := int(_hunt() * _marks.size())
		if hop != _hops:
			_hops = hop
			if hop % 3 == 1:
				AudioManager.play_guide("slash")
	if before < SHEATHE + 0.45 and _cut >= SHEATHE + 0.45:
		AudioManager.play_guide("near")
	_front.queue_redraw()
	if _cut >= KILL:
		_stop_cut()
		_said = 0
		_go(Step.AFTER)
		_slaughter()


func _hunt() -> float:
	return clampf((_cut - HUNT) / (SHEATHE - HUNT), 0.0, 1.0)


# Ölenlerin içinden çıkanlar (yavrular, küçük pencereler) da kaçamaz.
func _slaughter() -> void:
	AudioManager.play_guide("slash")
	AudioManager.play_guide("shatter")
	GameManager.request_screen_shake.emit(12.0, 0.5)
	for wave in 5:
		for group: StringName in [Cockroach.GROUP, CodeBlock.GROUP, SlopObject.GROUP]:
			if group == SlopObject.GROUP and wave > 0:
				continue
			for target: Node2D in get_tree().get_nodes_in_group(group):
				# Captcha tek vuruşta ölmez.
				for blow in 8:
					if is_instance_valid(target) and target.can_take_damage():
						target.take_damage(1e12)
		await get_tree().process_frame
		if not is_inside_tree() or not GameManager.is_gameplay_active():
			return


func _paint() -> void:
	if _cut < 0.0:
		_paint_buffs()
		if step == Step.AFTER and _age < 0.25 and SettingsManager.get_value(&"flash"):
			_front.draw_rect(Rect2(0, 0, 640, 360), Color(0.85, 0.97, 1.0, 0.7 * (1.0 - _age / 0.25)))
		return
	var dark := smoothstep(0.0, FACE, _cut)
	_front.draw_rect(Rect2(0, 0, 640, 360), Color(0.01, 0.02, 0.06, 0.82 * dark))
	if _cut < FACE:
		BittekinArt.draw(_front, Mug.SNORT, position, ZOOM, 0.0, 0.0, Vector2(0.94, 1.0 + 0.08 * dark))
		RetroUI.draw_bubble(_front, position + Vector2(-_side * 16.0, -100), _line)
	elif _cut < HUNT:
		_paint_face(_cut - FACE)
	elif _cut < SHEATHE:
		_paint_hunt()
	else:
		_paint_silence()
	var bar := 38.0 * dark
	_front.draw_rect(Rect2(0, 0, 640, bar), Color.BLACK)
	_front.draw_rect(Rect2(0, 360 - bar, 640, bar), Color.BLACK)
	if _cut >= FACE:
		var words := ""
		if _cut < FACE + 1.3:
			words = "KAŞINTI ALDIM."
		elif _cut < HUNT:
			words = "HİÇBİRİNİZ EVE DÖNMEYECEK."
		elif _cut >= SHEATHE + 0.45:
			words = "TEMİZ."
		_front.draw_string(RetroUI.TITLE_FONT, Vector2(0, 346), words, HORIZONTAL_ALIGNMENT_CENTER, 640, 14, Color("cfefff"))


# Yakın plan: gerçek yüzü.
func _paint_face(t: float) -> void:
	var center := Vector2(210, 180)
	for i in 34:
		var a := i * TAU / 34.0 + 0.05 * sin(floorf(_clock * 14.0) * 3.7 + i * 5.0)
		var edge := Vector2.from_angle(a + PI * 0.5) * 4.0
		var far := center + Vector2.from_angle(a) * 640.0
		_front.draw_colored_polygon(PackedVector2Array([center + Vector2.from_angle(a) * (150.0 + 30.0 * absf(sin(i * 7.3))), far + edge * 3.0, far - edge * 3.0]), Color(0.6, 0.9, 1.0, 0.16))
	var slide := 260.0 * pow(1.0 - minf(1.0, t * 4.0), 2.0)
	var mug := BittekinArt.chatter("l", _clock) if t > 1.3 and t < 2.0 else Mug.LOCK
	BittekinArt.draw(_front, mug, Vector2(center.x - slide, 494.0 - 6.0 * t), 8.0 / 3.0)
	if t > 0.25:
		var zoom := 1.0 + 2.0 * pow(maxf(0.0, 1.0 - (t - 0.25) * 6.0), 2.0)
		_front.draw_set_transform(Vector2(470, 150), -0.09, Vector2.ONE * zoom)
		_front.draw_string_outline(RetroUI.TITLE_FONT, Vector2(-200, 18), "LOCK IN", HORIZONTAL_ALIGNMENT_CENTER, 400, 52, 14, Color("0a2036"))
		_front.draw_string(RetroUI.TITLE_FONT, Vector2(-200, 18), "LOCK IN", HORIZONTAL_ALIGNMENT_CENTER, 400, 52, Color("7fe3ff"))
		_front.draw_set_transform(Vector2.ZERO)


# Hedeften hedefe seker; bir anlığına eski hali görünür.
func _paint_hunt() -> void:
	var run := _hunt() * _marks.size()
	for i in _marks.size():
		if i < int(run):
			_paint_wound(i, 1.0)
		else:
			_front.draw_arc(_marks[i], 13.0 + 2.0 * sin(_clock * 9.0 + i), 0, TAU, 20, Color(1, 0.35, 0.3, 0.75), 1.0)
	var last := mini(int(run), _marks.size() - 1)
	for back in 5:
		var i := last - back
		if i < 1:
			break
		var side := _marks[i - 1].direction_to(_marks[i]).orthogonal() * (5.0 - back)
		_front.draw_colored_polygon(PackedVector2Array([_marks[i - 1], _marks[i] + side + Vector2(0.1, 0), _marks[i] - side]), Color(0.75, 0.96, 1.0, 0.9 - 0.17 * back))
	_front.draw_set_transform(_marks[last] + Vector2(0, -20), 0.0, Vector2(1.0 if last % 2 else -1.0, 1.0))
	BittekinArt.stamp(_front, "bittekin_kahraman", 1, Vector2.ZERO, Color(0.45, 0.9, 1.0, 0.85))
	_front.draw_set_transform(Vector2.ZERO)


func _paint_wound(i: int, alpha: float) -> void:
	var way := Vector2.from_angle(-0.7 + 0.9 * sin(i * 3.1)) * 24.0
	_front.draw_line(_marks[i] - way, _marks[i] + way, Color(1, 1, 1, alpha), 1.5)


func _paint_silence() -> void:
	for i in _marks.size():
		_paint_wound(i, 0.55 + 0.3 * sin(_clock * 30.0 + i))
	# Tarağı ağır ağır indirir.
	var low := smoothstep(SHEATHE, SHEATHE + 0.9, _cut)
	BittekinArt.draw(_front, Mug.LOCK, Vector2(320, 336), 4.0 / 3.0, lerpf(-1.1, 0.0, low))


# Süren hediyeler: CAPS LOCK tuşunun altında.
func _paint_buffs() -> void:
	if not GameManager.is_gameplay_active():
		return
	var y := 112.0
	for item: Array in [["HIZ x1.5", GameManager.bit_speed_left, Color("7fe3ff")], ["GÜÇ x1.5", GameManager.bit_power_left, Color("ff8f6b")]]:
		var left: float = item[1]
		if left <= 0.0:
			continue
		_front.draw_rect(Rect2(6, y, 76, 17), RetroUI.INK_BLACK)
		_front.draw_rect(Rect2(7, y + 1, 74, 15), RetroUI.PANEL_BIOS)
		_front.draw_rect(Rect2(7, y + 13, 74.0 * left / GameManager.BIT_TIME, 3), item[2])
		_front.draw_string(ThemeDB.fallback_font, Vector2(7, y + 10), "%s  %.0f sn" % [item[0], ceilf(left)], HORIZONTAL_ALIGNMENT_CENTER, 74, 8, item[2])
		y += 20.0
