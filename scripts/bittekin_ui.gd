extends CanvasLayer
## BİTTEKİN, Master of Bits. Yetenek ağacının sol altında yaşar.
## Yeni bir şey açılınca büyük pencerede anlatır (lock in + flashback), her olumsuzlukta balonla dalga geçer,
## çok dürtülürse uyarır, sonra ekranı kırar (screen_shatter.gd). Lafları bittekin_lines.gd'dedir.

const Lines := preload("res://scripts/bittekin_lines.gd")
const Flashback := preload("res://scripts/bittekin_flashback.gd")
const Shatter := preload("res://scripts/screen_shatter.gd")
const Ink := preload("res://scripts/bittekin_ink.gd")
const Tour := preload("res://scripts/bittekin_tour.gd")
const Mug := BittekinArt.Mug
const SPEED := 46.0
## Ağaç çerçevesinin alt kenarı; kahramanımız bunun arkasından uzanır.
const FLOOR := 304.0
const HOME_X := 58.0
const SMALL := 2.0 / 3.0
const BIG := 4.0 / 3.0
## Üst üste dürtme sınırları: uyarı, son uyarı, ekran kırma.
const PATIENCE := [5, 9, 13]

## Ekran görüntüsü araçları için: kendiliğinden konuşmaz.
var muted := false
var _clock := 0.0
var _wait := 0.0
var _taunt := ""

# Ağaçtaki hali
var _nest := Control.new()
var _spot := Control.new()
var _note := Label.new()
var _rise := 0.0
var _hop := 0.0
var _note_left := 0.0
var _pokes := 0
var _poke_rest := 0.0
var _poked := 0.0
var _grudge := 0.0
var _doom := 0.0
var _broke_wait := 0.0
## Dürtmenin sonu: active, play() ve finished'ı olan bir katman.
var _shatter: CanvasLayer = Shatter.new()
## Ağaçta oyalananlara takılma sayacı.
var _nag := 18.0
## Sahneyi tur ortasında açtıysa turu dondurmuştur.
var _frozen := false

# Anlatım penceresi
var _stage := Control.new()
var _panel := Panel.new()
var _bar: Control
var _band := Label.new()
var _text := Label.new()
var _next := Button.new()
var _skip := Button.new()
## İlk kez anlatılan özelliğin penceresi, anlatım bitince (geçilse bile) kendiliğinden açılır.
var _tour := false
var _act := Button.new()
var _film: Flashback = Flashback.new()
var _topic := ""
var _queue: Array = []
var _mood := "s"
var _shown := 0.0
var _blip := 0
var _enter := 0.0
## Lock in geçişi: sümüğünü çeker, donar, kilitlenir.
var _locking := 0.0
var _relapse := 0.0
## Elle göstererek anlatan rehber; başka dünyanın anlatıcısında yoktur.
var _walk: Tour


func _ready() -> void:
	layer = 6
	_build_nest()
	_build_stage()
	add_child(_shatter)
	_shatter.finished.connect(_forgive)
	_walk = _make_walk()
	GameManager.run_ended.connect(_on_run_ended)
	GameManager.boss_victory.connect(_on_victory.unbind(1))
	GameManager.boss_ease_changed.connect(func(level: int) -> void: _taunt = Lines.EASE_ON[level])
	GameManager.purchase_denied.connect(_on_broke)
	GameManager.progress_restored.connect(_reset)


func _exit_tree() -> void:
	GameManager.guide_open = false
	_freeze(false)


# ---------------------------------------------------------------- kim konuşuyor (World 2'de Halis: td_guide_ui.gd)

func _make_walk() -> Tour:
	var walk := Tour.new()
	add_child(walk)
	walk.attach(get_parent())
	walk.finished.connect(_on_walked)
	return walk


func _title() -> String:
	return "BİTTEKİN  /  MASTER OF BITS"


## Ciddi anın damgası ve düğme yazıları: [son satır, ciddi, şapşal].
func _stamp_text() -> String:
	return "LOCK IN"


func _captions() -> PackedStringArray:
	return ["TAMAM LAN", "DEVAM ET", "HE HE DEVAM"]


func _paint_hero(canvas: CanvasItem, mug: int, feet: Vector2, size: float, swing: float, tilt: float, squash: Vector2) -> void:
	if canvas == _stage and mug in [Mug.LOCK, Mug.LOCK_TALK]:
		_paint_lock(mug == Mug.LOCK_TALK)
		return
	BittekinArt.draw(canvas, mug as BittekinArt.Mug, feet, size, swing, tilt, squash)


# Kilitlenince çıkartma gider, mürekkep portresi gelir.
func _paint_lock(open: bool) -> void:
	var age := 9.0 if _locking <= 0.0 else 0.9 - _locking
	var punch := pow(maxf(0.0, 1.0 - age * 4.0), 2.0)
	var at := Vector2(134, 168) + Vector2(randf_range(-4, 4), randf_range(-3, 3)) * punch
	var zoom := 0.98 + 0.5 * punch
	_stage.draw_circle(at, 128.0 + 4.0 * sin(_clock * 3.0), Color("17405e"))
	_stage.draw_circle(at + Vector2(10, -4), 104.0, Color("2a6d92"))
	Ink.rays(_stage, at, 122.0, Color(0.7, 0.93, 1.0, 0.2), 38, _clock)
	Ink.portrait(_stage, at, zoom, ("nefret" if "!" in _text.text else "konus") if open else "kapali", _clock)
	Ink.glint(_stage, at, zoom, maxf(punch, maxf(0.0, 1.0 - absf(fmod(_clock, 3.4) - 0.3) * 5.0)))
	for i in 14:
		var up := fmod(_clock * (0.25 + 0.05 * (i % 3)) + i * 0.137, 1.0)
		_stage.draw_circle(Vector2(fmod(i * 47.0, 250.0) + 6.0 * sin(_clock + i), 330.0 - 300.0 * up), 1.0 + 0.6 * (i % 3), Color(0.7, 0.95, 1.0, 0.6 * sin(PI * up)))


func _idle_mug() -> int:
	return BittekinArt.idle(_clock)


func _talk_mug(mood: String) -> int:
	return BittekinArt.chatter(mood, _clock)


## goof, serious, lock ya da relapse (ciddiyeti kaçtı).
func _voice(kind: String) -> void:
	if kind == "relapse":
		AudioManager.play_overcharge()
	else:
		AudioManager.play_guide(kind)


func _words(pool: String) -> String:
	match pool:
		"WARN_0", "WARN_1":
			return Lines.WARN[int(pool)]
		"DOOM":
			return Lines.DOOM
		"FORGET":
			return Lines.FORGET
	return Lines.pick(pool)


# ---------------------------------------------------------------- kurulum

func _build_nest() -> void:
	_nest.size = Vector2(640, FLOOR)
	_nest.clip_contents = true
	_nest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nest.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_nest.draw.connect(_draw_nest)
	add_child(_nest)
	_spot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_spot.gui_input.connect(_on_spot_input)
	_nest.add_child(_spot)
	RetroUI.apply_panel(_note, RetroUI.make_window_style())
	_note.add_theme_color_override("font_color", RetroUI.TEXT_DARK)
	_note.add_theme_font_size_override("font_size", 10)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.clip_text = true
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nest.add_child(_note)
	_note.hide()


func _build_stage() -> void:
	_stage.size = Vector2(640, 360)
	_stage.mouse_filter = Control.MOUSE_FILTER_STOP
	_stage.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_stage.draw.connect(_draw_stage)
	_stage.gui_input.connect(_on_stage_input)
	add_child(_stage)
	_stage.hide()
	_place(_band, Rect2(258, 64, 362, 26))
	_band.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_band.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_band.add_theme_font_override("font", RetroUI.TITLE_FONT)
	_band.add_theme_font_size_override("font_size", 13)
	_band.add_theme_color_override("font_color", RetroUI.TEXT_DARK)
	RetroUI.apply_panel(_band, RetroUI.make_band_style(RetroUI.ACCENT_AMBER))
	_place(_panel, Rect2(258, 96, 362, 122))
	_bar = RetroUI.dress_window(_panel, _title())
	_text.position = Vector2(14, 22)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text.add_theme_font_size_override("font_size", 13)
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_text)
	_text.size = Vector2(334, 92)
	for item: Array in [[_skip, Rect2(258, 228, 64, 28), "GEÇ", 10, _finish], [_act, Rect2(330, 228, 140, 28), "", 11, _run_action], [_next, Rect2(478, 228, 142, 28), "", 12, advance]]:
		var button: Button = item[0]
		RetroUI.apply_button(button)
		button.add_theme_font_size_override("font_size", item[3])
		button.text = item[2]
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(item[4])
		_place(button, item[1])
	RetroUI.apply_button(_next, RetroUI.ACCENT_GREEN)
	RetroUI.apply_button(_act, RetroUI.ACCENT_AMBER)
	_stage.add_child(_film)
	_film.finished.connect(_step)


func _place(item: Control, bounds: Rect2) -> void:
	_stage.add_child(item)
	item.position = bounds.position
	item.size = bounds.size


# ---------------------------------------------------------------- ne zaman konuşur

func _reset() -> void:
	_close()
	_taunt = ""
	_wait = 0.0
	_pokes = 0
	_grudge = 0.0
	_doom = 0.0
	_note.hide()


# Haritadan her çıkışta bir lafı vardır.
func _on_run_ended(summary: Dictionary) -> void:
	_nag = randf_range(14.0, 22.0)
	if summary.reason in ["menu", "boss"]:
		return
	var pool := "EXIT"
	if summary.reason == "hp_zero":
		pool = "DEATH" if not summary.boss_reached else ("BOSS_LOSS" if GameManager.boss_ease == 0 else "EASY_LOSS")
	_taunt = Lines.tally(Lines.pick(pool), summary)


func _on_victory() -> void:
	_taunt = Lines.pick("EASY_WIN" if GameManager.boss_ease > 0 else "WIN")


## Admin: çıkış lafı.
func heckle() -> void:
	_say(Lines.tally(Lines.pick(["EXIT", "DEATH", "HECKLE"].pick_random()), {"time": 9, "roaches": 3, "objects": 2}))


func _on_broke() -> void:
	if _broke_wait <= 0.0 and _grudge <= 0.0 and _known():
		_broke_wait = 14.0
		_say(Lines.pick("BROKE"))


func _known() -> bool:
	return "intro" in GameManager.guide_seen


func _topic_data(id: String) -> Dictionary:
	return Lines.TOPICS[id]


func _topic_ids() -> Array:
	return Lines.TOPICS.keys()


## Sinema için: şimdiye kadar anlattıkları, [[id, başlık], ...].
func heard() -> Array:
	return _topic_ids().filter(func(id: String) -> bool: return id in GameManager.guide_seen).map(func(id: String) -> Array: return [id, _topic_data(id).band])


## Sahne ona kaldı mı: ağaç açık, üstünde başka pencere yok.
func _free() -> bool:
	return GameManager.run_state == GameManager.RunState.HUB and GameManager.is_skill_tree_open and not (
		GameManager.reveal_open or GameManager.victory_open or GameManager.is_case_open or GameManager.is_admin_open)


## Anlatılacak sıradaki konu; yoksa boş.
func _pending() -> String:
	var g := GameManager
	var due: Array[String] = []
	if g.total_runs > 0 or g.is_slopdex_unlocked() or g.is_case_unlocked():
		due.append("intro")
	if not g.melez_found.is_empty():
		due.append("kes")
	if g.is_slopdex_unlocked():
		due.append("slopdex")
	if g.prestige > 0:
		due.append("case")
	# Eski kayıtta yalnızca son sürüm anlatılır.
	if g.prestige > 1:
		due.append("boss_%d" % mini(g.prestige, 5))
	for level in g.boss_ease_unlocked:
		due.append("ease_%d" % (level + 1))
	for topic in due:
		if topic not in g.guide_seen:
			return topic
	return ""


# ---------------------------------------------------------------- anlatım

## watching: admin panelinden izleniyor; anlatılmış sayılmaz, tur sürüyorsa dondurulur.
func present(topic: String, watching := false) -> void:
	cancel()
	_topic = topic
	if _walk != null and _topic_data(topic).get("tour", false) and _free():
		if not watching and topic not in GameManager.guide_seen:
			GameManager.guide_seen.append(topic)
			GameManager.save_game()
		_note.hide()
		_nest.hide()
		_walk.play(topic, watching)
		return
	_tour = not watching and topic not in GameManager.guide_seen and _command() in ["slopdex", "ucube", "case"]
	if watching:
		_freeze(true)
	elif topic not in GameManager.guide_seen:
		GameManager.guide_seen.append(topic)
		GameManager.save_game()
	_queue = (_topic_data(topic).lines as Array).duplicate()
	_band.text = _topic_data(topic).band
	_mood = "s"
	_enter = 0.0
	_locking = 0.0
	_relapse = 0.0
	_note.hide()
	GameManager.guide_open = true
	_stage.show()
	RetroUI.pop_label(_band, 1.3)
	AudioManager.play_case_knock(4)
	_step()


## Filmleri art arda oynatır (admin).
func watch(films: Array) -> void:
	cancel()
	_topic = ""
	_freeze(true)
	_queue = films.map(func(id: String) -> String: return "f:%s|" % id)
	_mood = "l"
	GameManager.guide_open = true
	_stage.show()
	_step()


## Ekranı kırar.
func smash() -> void:
	if _shatter.active:
		return
	cancel()
	_doom = 0.0
	_freeze(true)
	GameManager.guide_open = true
	_shatter.play()


## Süren anlatımı kapatır.
func cancel() -> void:
	if _walk != null:
		_walk.stop()
	if _stage.visible:
		_close()


# Rehberi yarıda geçen, anlatılan pencereyi yine de açık bulur.
func _on_walked() -> void:
	_wait = 0.0
	var command := _command()
	if not _walk.cut_short or _walk.watching or command.is_empty():
		return
	if command == "case":
		GameManager.is_skill_tree_open = true
		_go_case()
	else:
		_go(command)


func _go_case() -> void:
	if not GameManager.is_case_open:
		_go("case")


func _freeze(on: bool) -> void:
	if on != _frozen:
		_frozen = on
		GameManager.bit_show = on


func _step() -> void:
	if _queue.is_empty():
		_finish()
		return
	var line := Lines.cut(_queue.pop_front())
	var mood: String = line.mood
	# Yalnız rehberde yaşanan satırlar.
	if mood in ["gag", "rew"] or line.act in Lines.LIVE:
		_step()
		return
	var words := Lines.fill(line.text)
	if mood.begins_with("f:"):
		_film.play(mood.substr(2))
		return
	if mood == "l" and _mood != "l":
		_locking = 1.25
		_voice("lock")
	elif mood == "s" and _mood == "l":
		_relapse = 0.5
		_voice("relapse")
	_mood = mood
	_text.text = words
	_text.visible_characters = 0
	_shown = 0.0
	_blip = 0
	var serious := mood == "l"
	RetroUI.apply_panel(_panel, RetroUI.make_window_style(serious))
	_text.add_theme_color_override("font_color", Color("cfefff") if serious else RetroUI.TEXT_DARK)
	var last := _queue.is_empty()
	_next.text = _captions()[0 if last else (1 if serious else 2)]
	_skip.visible = not last
	_act.visible = last and _topic_data(_topic).has("action")
	_next.visible = not (last and _tour)
	if _act.visible:
		_act.text = _topic_data(_topic).action[0]


## Yazı sürüyorsa tamamlar, bittiyse sıradaki satıra geçer.
func advance() -> void:
	if not _stage.visible:
		return
	if _film.playing:
		_film.skip()
	elif _locking > 0.0:
		_locking = 0.0
	elif _text.visible_characters >= 0:
		_text.visible_characters = -1
	else:
		_step()


func _finish() -> void:
	_close()
	# Aynı anda açılan ikinci konu hemen üst üste binmesin.
	_wait = 0.0
	if _tour:
		_tour = false
		_go(_command())


func _close() -> void:
	_film.stop()
	_stage.hide()
	_queue.clear()
	GameManager.guide_open = false
	_freeze(false)


func _run_action() -> void:
	_tour = false
	_finish()
	_go(_command())


func _command() -> String:
	var data := _topic_data(_topic)
	return data.action[1] if data.has("action") else ""


func _go(command: String) -> void:
	match command:
		"slopdex":
			GameManager.album_page = 0
			GameManager.is_slopdex_open = true
		"ucube":
			GameManager.album_page = 1
			GameManager.is_slopdex_open = true
		"case":
			GameManager.case_requested.emit()
		"settings":
			GameManager.pause_requested.emit()


# ESC ve admin tuşu kendi pencerelerine gider, geri kalanı anlatımı ilerletir.
func _input(event: InputEvent) -> void:
	if not GameManager.guide_open or _shatter.active or not event is InputEventKey:
		return
	if event.is_action(&"ui_cancel") or event.is_action(&"pause") or event.keycode in [KEY_F1, KEY_F2]:
		return
	get_viewport().set_input_as_handled()
	if _stage.visible and event.pressed and not event.echo and (event.keycode in [KEY_SPACE, KEY_ENTER] or event.is_action(&"start")):
		advance()


func _on_stage_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if event.position.x < 250.0 and event.position.y > 90.0 and _mood == "s":
		_poked = 0.3
		_voice("goof")
	else:
		advance()


# ---------------------------------------------------------------- ağaçtaki hali

func _say(words: String) -> void:
	_note.text = words
	_note_left = 2.6 + words.length() * 0.05
	var font := _note.get_theme_font("font")
	var width := minf(190.0, font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 12.0)
	var tall := font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, width, 10).y
	_note.size = Vector2(width + 20.0, tall * 1.3 + 12.0)
	_note.position = Vector2(106, FLOOR - 74.0 - _note.size.y)
	_note.show()
	RetroUI.pop_label(_note, 1.12)
	_hop = 0.35
	_voice("goof")


func _on_spot_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		poke()


## Dürtme: önce gıdıklanır, sonra uyarır, sonra ekranı kırar.
func poke() -> void:
	if _doom > 0.0 or _shatter.active or not _free():
		return
	_poked = 0.3
	if _grudge > 0.0:
		_say(_words("GRUDGE"))
		return
	_pokes += 1
	_poke_rest = 5.0
	if _pokes >= PATIENCE[2]:
		_doom = 1.5
		_poked = 0.0
		GameManager.guide_open = true
		_say(_words("DOOM"))
		_voice("lock")
	elif _pokes == PATIENCE[1]:
		_say(_words("WARN_1"))
	elif _pokes == PATIENCE[0]:
		_say(_words("WARN_0"))
	elif _pokes < PATIENCE[0]:
		_say(_words("POKE"))
	else:
		_voice("goof")


func _forgive() -> void:
	GameManager.guide_open = false
	_freeze(false)
	_pokes = 0
	# Bir an daha dik dik bakar, sonra her şeyi unutur.
	_grudge = 3.0
	_note.hide()


# ---------------------------------------------------------------- her kare

func _process(delta: float) -> void:
	_clock += delta
	if not muted:
		Ink.warm()
	_poked = maxf(0.0, _poked - delta)
	_broke_wait = maxf(0.0, _broke_wait - delta)
	if _stage.visible:
		_tick_stage(delta)
		return
	if _walk != null and _walk.active:
		_nest.hide()
		_wait = 0.0
		return
	var free := _free()
	_nest.visible = free and _known()
	if not free:
		_wait = 0.0
		return
	_tick_nest(delta)
	if muted or _shatter.active or _doom > 0.0:
		return
	_wait += delta
	if _wait < 0.45:
		return
	var topic := _pending()
	if not topic.is_empty():
		present(topic)
	elif not _taunt.is_empty():
		_say(_taunt)
		_taunt = ""
	elif _known() and _grudge <= 0.0:
		_nag -= delta
		if _nag <= 0.0:
			_nag = randf_range(16.0, 28.0)
			if not _note.visible:
				_say(_words("HECKLE"))


func _tick_nest(delta: float) -> void:
	_hop = maxf(0.0, _hop - delta)
	_note_left -= delta
	if _note_left <= 0.0:
		_note.hide()
	_poke_rest -= delta
	if _poke_rest <= 0.0:
		_pokes = 0
	if _grudge > 0.0 and not _shatter.active:
		_grudge -= delta
		if _grudge <= 0.0:
			_say(_words("FORGET"))
			_poked = 0.3
			_voice("relapse")
	if _doom > 0.0:
		_doom -= delta
		if _doom <= 0.0:
			_note.hide()
			_shatter.play()
	var up := _note.visible or _doom > 0.0 or _spot.get_rect().has_point(_nest.get_local_mouse_position())
	_rise = lerpf(_rise, 1.0 if up else 0.0, 1.0 - exp(-9.0 * delta))
	var top := FLOOR - lerpf(50.0, 104.0, _rise)
	_spot.position = Vector2(HOME_X - 34, top)
	_spot.size = Vector2(68, FLOOR - top)
	_nest.queue_redraw()


func _nest_mug() -> int:
	if _doom > 0.0:
		return Mug.CALM
	if _poked > 0.0:
		return Mug.POKED if _grudge <= 0.0 else Mug.FURY
	if _grudge > 0.0:
		return Mug.FURY_TALK if _hop > 0.0 and fmod(_clock, 0.2) < 0.1 else Mug.FURY
	if _pokes >= PATIENCE[0]:
		return Mug.SIDE
	if _hop > 0.0 or (_note.visible and _note_left > 2.0):
		return _talk_mug("s")
	return _idle_mug()


func _draw_nest() -> void:
	var calm := _doom > 0.0 or _grudge > 0.0
	var feet := Vector2(HOME_X, FLOOR + 6.0 + 56.0 * (1.0 - _rise) - 10.0 * sin(PI * _hop / 0.35))
	var squash := Vector2.ONE if calm else Vector2(1.0 + 0.012 * sin(_clock * 3.0), 1.0 - 0.02 * sin(_clock * 3.0))
	if _poked > 0.0:
		squash += Vector2(0.16, -0.16) * sin(_poked / 0.3 * PI)
	var swing := 0.0 if calm else 0.22 * sin(_clock * 2.3)
	if _doom > 0.0:
		# Tarak yavaşça kalkar, sonra iner.
		swing = -0.9 * smoothstep(1.5, 0.35, _doom) + 2.4 * smoothstep(0.18, 0.0, _doom)
	_paint_hero(_nest, _nest_mug(), feet, SMALL, swing, 0.0 if calm else 0.03 * sin(_clock * 1.7), squash)
	if _note.visible:
		var tip := Vector2(HOME_X + 34, FLOOR - 66)
		var root := _note.position + Vector2(10, _note.size.y - 1)
		_nest.draw_colored_polygon(PackedVector2Array([root + Vector2(-3, 0), root + Vector2(15, 0), tip + Vector2(-2, 2)]), RetroUI.INK_BLACK)
		_nest.draw_colored_polygon(PackedVector2Array([root + Vector2(0, -2), root + Vector2(11, -2), tip]), RetroUI.PANEL_BEIGE)


func _tick_stage(delta: float) -> void:
	_nest.hide()
	_enter = minf(1.0, _enter + delta * 3.2)
	_locking = maxf(0.0, _locking - delta)
	_relapse = maxf(0.0, _relapse - delta)
	_stage.queue_redraw()
	var covered := _locking > 0.0
	_panel.visible = not covered
	_next.visible = not covered
	if covered or _film.playing or _text.visible_characters < 0:
		return
	_shown += delta * SPEED * (0.8 if _mood == "l" else 1.0)
	_text.visible_characters = int(_shown)
	if int(_shown / 4.0) != _blip:
		_blip = int(_shown / 4.0)
		_voice("serious" if _mood == "l" else "goof")
	if _text.visible_characters >= _text.text.length():
		_text.visible_characters = -1


func _draw_stage() -> void:
	var serious := _mood == "l"
	_stage.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.BG_CRT, 0.82 * _enter))
	var feet := Vector2(122, 346 + 260.0 * pow(1.0 - _enter, 2.0))
	var talking := _text.visible_characters >= 0 and _locking <= 0.0
	var mug: int = _talk_mug(_mood) if talking else (Mug.LOCK if serious else _idle_mug())
	var swing := 0.16 * sin(_clock * 2.3)
	var tilt := 0.035 * sin(_clock * 1.9)
	var squash := Vector2(1.0 + 0.012 * sin(_clock * 3.0), 1.0 - 0.018 * sin(_clock * 3.0))
	if serious:
		swing = 0.0
		tilt = 0.0
		squash = Vector2.ONE
		var snorting := _locking > 0.9
		if snorting:
			mug = Mug.SNORT
			squash = Vector2(0.94, 1.0 + 0.07 * inverse_lerp(1.25, 0.9, _locking))
		else:
			_draw_focus(feet + Vector2(0, -130))
	elif _poked > 0.0:
		mug = Mug.POKED
		squash += Vector2(0.14, -0.14) * sin(_poked / 0.3 * PI)
	elif _relapse > 0.0:
		mug = Mug.SHOUT
		tilt = 0.18 * sin(_relapse * 30.0) * _relapse * 2.0
	_paint_hero(_stage, mug, feet, BIG, swing, tilt, squash)
	if serious and _locking <= 0.9:
		for y: float in [0.0, 324.0]:
			_stage.draw_rect(Rect2(0, y, 640, 36), Color.BLACK)
		if _locking > 0.0:
			_draw_stamp()


# Odaklanma çizgileri ve mavi hale.
func _draw_focus(center: Vector2) -> void:
	_stage.draw_rect(Rect2(0, 0, 640, 360), Color(0.01, 0.03, 0.09, 0.72))
	for i in 3:
		_stage.draw_circle(center, 150.0 - 34.0 * i + 4.0 * sin(_clock * 5.0 + i), Color(0.22, 0.78, 1.0, 0.07))
	for i in 34:
		var a := i * TAU / 34.0 + 0.05 * sin(floorf(_clock * 14.0) * 3.7 + i * 5.0)
		var near := 150.0 + 40.0 * absf(sin(i * 7.3 + floorf(_clock * 14.0)))
		var side := Vector2.from_angle(a + PI * 0.5) * 3.0
		var far := center + Vector2.from_angle(a) * 620.0
		_stage.draw_colored_polygon(PackedVector2Array([center + Vector2.from_angle(a) * near, far + side * 3.0, far - side * 3.0]), Color(0.6, 0.9, 1.0, 0.13))


func _draw_stamp() -> void:
	var age := 0.9 - _locking
	var zoom := 1.0 + 2.2 * pow(maxf(0.0, 1.0 - age * 6.0), 2.0)
	_stage.draw_set_transform(Vector2(436, 180), -0.09, Vector2.ONE * zoom)
	_stage.draw_string_outline(RetroUI.TITLE_FONT, Vector2(-200, 18), _stamp_text(), HORIZONTAL_ALIGNMENT_CENTER, 400, 58, 14, Color("0a2036"))
	_stage.draw_string(RetroUI.TITLE_FONT, Vector2(-200, 18), _stamp_text(), HORIZONTAL_ALIGNMENT_CENTER, 400, 58, Color("7fe3ff"))
	_stage.draw_set_transform(Vector2.ZERO)
	if age < 0.12 and SettingsManager.get_value(&"flash"):
		_stage.draw_rect(Rect2(0, 0, 640, 360), Color(0.8, 0.95, 1.0, 0.8 * (1.0 - age / 0.12)))
