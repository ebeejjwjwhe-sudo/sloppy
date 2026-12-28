extends CanvasLayer
## BULDOK penceresi. Salak hali ekranın köşesinden sarkar, oyun sürer. LOCK IN hali ekranı karartır, oyun durur.
## Ciddi portre scripts/avci_ink.gd'dedir (_paint_lock).

const Ink := preload("res://scripts/avci_ink.gd")
const Film := preload("res://scripts/baki_film.gd")
const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
## Bir harfin yazılma süresi ve okunma payı.
const LETTER := 0.022
const READ := 0.042
const TIP_TIME := 4.5

var game: W3Game
var _view := Control.new()
var _queue: Array[String] = []
var _line := ""
var _tips: Array[String] = []
var _tip_age := 0.0
var _lock := false
var _age := 0.0
var _slide := 0.0
var _dark := 0.0
var _clock := 0.0
var _beep := 0
var _mug := 0
var _idle_wait := 6.0
var _idle_at := 0
var _shut := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_view)
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_view)
	game.happened.connect(_on_event)
	_start_story.call_deferred()


func _exit_tree() -> void:
	if _lock:
		GameManager.guide_open = false


# World 3'e ilk giriş: "kapak" filmi, Buldok'un bizi koklaması (w3_tanisma_ui.gd), ardından tuşlar. Diske yazmayan deneme oyunları (w3_shots) filmi atlar.
func _start_story() -> void:
	if game.progress.on_disk and "w3_film" not in GameManager.guide_seen:
		GameManager.guide_seen.append("w3_film")
		GameManager.save_game()
		var film := Film.new()
		add_child(film)
		film.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		game.held = true
		film.play("kapak")
		await film.finished
		film.queue_free()
		game.held = false
	if game.progress.on_disk and W3TanismaUI.ID not in game.progress.seen:
		_meeting().play()
		await _meeting().finished
	talk("tanisma")


func _meeting() -> W3TanismaUI:
	return game.get_node("Tanisma") as W3TanismaUI


# Merdivende BAKİ.BAK ile ilk karşılaşma: tanıtım filmi, ardından Buldok'un yorumu.
func _meet_baki() -> void:
	if game.progress.on_disk and "w3_baki" not in GameManager.guide_seen:
		GameManager.guide_seen.append("w3_baki")
		GameManager.save_game()
		var film := Film.new()
		add_child(film)
		film.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		game.held = true
		film.play("baki")
		await film.finished
		film.queue_free()
		game.held = false
	# Ders pencereyi kendi açar.
	var lesson := W3DersUI.due(game.progress)
	if not lesson.is_empty():
		_ders().play(lesson)


# İkinci odaya ilk giriş: FARKLI KAYDET dersi. Odanın sözü bitsin, oyuncu yere bassın diye bekler.
func _teach_copy() -> void:
	while _line != "" or not _queue.is_empty() or game.held or not game.player.grounded:
		await get_tree().create_timer(0.2, false).timeout
		if game.here == null or game.here.data.id != "parkur":
			return
	_ders().play("kopya_ders")


func _ders() -> W3DersUI:
	return game.get_node("Ders") as W3DersUI


## Bir konuşmayı bir kez oynatır.
func talk(id: String) -> void:
	if id in game.progress.seen or not W3Lines.TALKS.has(id):
		return
	game.progress.seen.append(id)
	if in_play():
		# Oyun sürerken Buldok araya girmez: gerekli olan kısa ipucu olur, anlık şakalar atlanır, gerisi odaya dönünce söylenir.
		if id.begins_with("hareket_"):
			var move: Dictionary = W3Tracks.MOVES[id.trim_prefix("hareket_")]
			_tips.append(W3Lines.fill("%s: %s" % [move.name, move.text]))
			return
		if W3Lines.TIPS.has(id):
			if W3Lines.TIPS[id] != "":
				_tips.append(W3Lines.fill(W3Lines.TIPS[id]))
			return
		# Odaya dönünce üst üste konuşmasın.
		if _queue.size() >= 3:
			return
	for words: String in W3Lines.TALKS[id]:
		_queue.append(words)


## Bir katın, parkurun ya da Boss dövüşünün içinde miyiz?
func in_play() -> bool:
	return game.kat != null or game.lane != null or game.boss != null


## Sinema için: şimdiye kadar anlattıkları, [[id, başlık], ...].
func heard() -> Array:
	return W3Lines.ids().filter(func(id: String) -> bool: return id in game.progress.seen).map(func(id: String) -> Array: return [id, W3Lines.TITLES[id]])


## Bir konuşmayı baştan söyletir.
func retell(id: String) -> void:
	if id == W3TanismaUI.ID:
		_meeting().play()
		return
	if W3Lines.LESSONS.has(id):
		_ders().play(id, true)
		return
	_queue.assign(W3Lines.TALKS[id])
	_line = ""
	_next()


func say(words: String) -> void:
	_queue.append("s|" + words)


func busy() -> bool:
	return _line != "" or not _queue.is_empty() or game.has_node("Ders") and _ders().busy() or game.has_node("Tanisma") and _meeting().busy()


func _on_event(event: StringName, detail: Dictionary) -> void:
	match event:
		&"room":
			talk(detail.id)
			if detail.id == "parkur" and "kopya_ders" not in game.progress.seen:
				_teach_copy()
			for item in W3Progress.DEEP:
				if W3Progress.rooms()[item.room].id == detail.id and game.progress.boss_waiting(item.room) != "":
					talk("cikti_" + str(item.id))
		&"kat":
			talk("kat_" + str(detail.id))
		&"kat_out":
			for item in W3Progress.DEEP:
				if game.progress.deep_in(item.room) == item.id:
					talk("cikti_" + str(item.id))
		&"deep_won":
			# Kat kapandıktan sonra söylensin.
			talk.call_deferred("yendi_" + str(detail.id))
		&"lane":
			talk("kosu")
		&"fell":
			talk("ilk_dusus")
			if detail.stuck >= W3Track.CARRY_AFTER:
				talk("cok_dusus")
		&"carried":
			talk("tasindi")
		&"lap":
			if detail.first:
				talk("ilk_tur")
				talk("hareket_" + str(W3Tracks.data(detail.at).gift))
			if detail.medal == 2:
				talk("altin_madalya")
		&"stomp":
			talk("kopya_kafa")
		&"gold":
			talk("altin_yol")
		&"bought":
			if detail.up == "yavru":
				talk("yavru")
			if detail.ucube:
				talk("ucube")
		&"cleared":
			talk("hedef")
		&"combo":
			talk("baki_kombo" if detail.baki else "kombo")
		&"step":
			talk("basamak")
		&"door":
			talk("kapi_" + str(detail.id))
		&"copied":
			talk("kopya")
			talk("kural_" + str(detail.rule))
		&"pasted":
			talk("ilk_yapis")
			if game.progress.found.size() >= 6:
				talk("karisim_6")
			if game.progress.found.size() >= 20:
				talk("karisim_12")
		&"hatch":
			talk("kapak")
		&"boss":
			talk("boss")
		&"stuck":
			talk("takildi")
		&"rage":
			talk("ofke")
		&"lost":
			talk("kaybetti")
		&"won":
			talk("zafer")
		&"next_door":
			talk("devami")
		&"baki_met":
			_meet_baki()
		&"form":
			talk("baki_form")
		&"rewound":
			talk("baki_geri_sar")
		&"restored":
			talk("baki_son_yedek")
		&"shoved":
			talk("carpti")


# ---------------------------------------------------------------- akış

func _next() -> void:
	_age = 0.0
	_beep = 0
	if _queue.is_empty() or (game.held and not _lock):
		_line = ""
		_unlock()
		return
	var words: String = _queue.pop_front()
	_line = W3Lines.fill(words.substr(2))
	var serious := words.begins_with("l|")
	if serious and not _lock:
		_lock = true
		_shut = 0.0
		game.held = true
		GameManager.guide_open = true
		game.audio.play("kilit")
	elif not serious:
		_unlock()
	_mug = [0, 1, 7, 5].pick_random()


func _unlock() -> void:
	if not _lock:
		return
	_lock = false
	game.held = false
	GameManager.guide_open = false


func letters() -> int:
	return int(_age / LETTER)


func _process(delta: float) -> void:
	_clock += delta
	if get_tree().paused:
		return
	Ink.warm()
	if not _tips.is_empty() and not game.held:
		_tip_age += delta
		if _tip_age > TIP_TIME or not in_play():
			_tips.pop_front()
			_tip_age = 0.0
	if _line != "" and in_play():
		_line = ""
		_unlock()
	if _line == "":
		if not _queue.is_empty() and not game.held and not in_play():
			_next()
	else:
		_age += delta
		_speak()
		var wait := _line.length() * (LETTER + READ) + (1.1 if not _lock else 2.6)
		if _age > wait:
			_next()
	game.set_meta(&"dog_talks", _line != "" and letters() < _line.length())
	_slide = move_toward(_slide, 1.0 if _line != "" and not _lock else 0.0, delta * 5.0)
	_dark = move_toward(_dark, 1.0 if _lock else 0.0, delta * 4.5)
	_shut += delta
	_offer(delta)
	_view.queue_redraw()


# Kart alınabilecekken ve Buldok'un yanındayken kendiliğinden konuşur.
func _offer(delta: float) -> void:
	if busy() or game.held:
		return
	if game.shaft.aboard() and game.progress.dig_block() >= 0:
		talk("kazi_kapali")
	if game.here != null and "kart" not in game.progress.seen and W3Progress.cards().any(func(card: UpgradeData) -> bool: return game.progress.can_buy(card)):
		talk("kart")
	if game.here == null and game.player.position.y < 1.0 and absf(game.player.position.x - W3Surface.DOG_AT.x) < 46.0:
		_idle_wait -= delta
		if _idle_wait < 0.0:
			_idle_wait = 14.0
			say(W3Lines.IDLE[_idle_at % W3Lines.IDLE.size()])
			_idle_at += 1


func _speak() -> void:
	var now := letters()
	if now >= _line.length() or now / 4 == _beep:
		return
	_beep = now / 4
	if _lock:
		game.audio.play("buldok_0", randf_range(0.48, 0.56), 60, 2.0)
	else:
		game.audio.vary("buldok", randf_range(0.9, 1.2))


func _input(event: InputEvent) -> void:
	if _line == "" or get_tree().paused or not _lock:
		return
	if event is InputEventMouseButton and event.pressed or event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"start"):
		get_viewport().set_input_as_handled()
		if letters() < _line.length():
			_age = _line.length() * LETTER + 0.01
		elif _shut > 0.35:
			_next()


# ---------------------------------------------------------------- çizim

func _draw_view() -> void:
	if _dark > 0.0:
		_paint_lock()
	if _slide > 0.0:
		_paint_goof()
	if not _tips.is_empty() and not game.held:
		_paint_tip(_tips[0])


# Oyun içi ipucu: ince şerit. Katta üst şeridin altında, parkurda ve Boss'ta altta.
func _paint_tip(words: String) -> void:
	var size := 9
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var show := clampf(minf(_tip_age, TIP_TIME - _tip_age) * 5.0, 0.0, 1.0)
	var at := Vector2(320.0 - wide * 0.5, 25.0 if game.kat != null else 312.0)
	_view.draw_rect(Rect2(at, Vector2(wide, 13)).grow_individual(7, 0, 7, 0), Color(RetroUI.INK_BLACK, 0.85 * show))
	_view.draw_string(BOLD, at + Vector2(0, 10), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(RetroUI.ACCENT_AMBER, show))


func _paint_goof() -> void:
	var out := 1.0 - pow(1.0 - _slide, 3.0)
	var chatting := _line != "" and letters() < _line.length()
	var mug := _mug
	if chatting:
		mug = 3 if int(_clock * 9.0) % 2 == 0 else (4 if _line.contains("!") else 0)
	elif fmod(_clock, 3.1) < 0.12:
		mug = 2
	var at := Vector2(60, 360 - 52 * out + 60 * (1.0 - out) + 1.5 * sin(_clock * 3.0))
	var tilt := 0.03 * sin(_clock * 2.3) + (0.03 * sin(_clock * 26.0) if chatting else 0.0)
	_view.draw_set_transform(at, tilt)
	W3Art.stamp(_view, "buldok", mug, Vector2(0, 0))
	_view.draw_set_transform(Vector2.ZERO)
	if _line == "" or out < 0.7:
		return
	var words := _line.left(letters())
	var full := BOLD.get_multiline_string_size(_line, HORIZONTAL_ALIGNMENT_LEFT, 262, 11)
	var area := Rect2(122, 344 - full.y - 14, minf(262.0, full.x) + 18, full.y + 12)
	# RAM panosunun üstüne binmez.
	area.position.y = minf(area.position.y, 318.0 - area.size.y)
	_view.draw_rect(Rect2(area.position + Vector2(3, 3), area.size), Color(0, 0, 0, 0.35))
	_view.draw_rect(area.grow(2), RetroUI.INK_BLACK)
	_view.draw_rect(area, RetroUI.STICKER)
	var tail := Vector2(area.position.x, area.end.y - 14)
	_view.draw_colored_polygon(PackedVector2Array([tail + Vector2(1, -6), tail + Vector2(-15, 6), tail + Vector2(1, 5)]), RetroUI.INK_BLACK)
	_view.draw_colored_polygon(PackedVector2Array([tail + Vector2(2, -3), tail + Vector2(-9, 5), tail + Vector2(2, 3)]), RetroUI.STICKER)
	_view.draw_multiline_string(BOLD, area.position + Vector2(9, 15), words, HORIZONTAL_ALIGNMENT_LEFT, 262, 11, -1, RetroUI.TEXT_DARK)


# BULDOK LOCK IN: koyu zemin, sol yarıda mürekkep portre, sağda tek cümle.
func _paint_lock() -> void:
	var k := _dark * _dark * (3.0 - 2.0 * _dark)
	_view.draw_rect(Rect2(0, 0, 640, 360), Color(0.03, 0.03, 0.07, 0.9 * k))
	for i in 7:
		var y := fmod(i * 57.0 + _clock * (14.0 + i * 5.0), 400.0) - 20.0
		_view.draw_rect(Rect2(0, y, 640, 1.0 + i % 2), Color(0.55, 0.7, 1.0, 0.035 * k))
	var talking := _line != "" and _lock and letters() < _line.length()
	var mood := "konus" if talking else ("hirla" if _line.ends_with("!") else ("sus" if fmod(_clock, 5.3) < 0.7 else "kapali"))
	Ink.portrait(_view, Vector2(178.0 - 60.0 * (1.0 - k), 172), 1.0, mood, _clock, Color(1, 1, 1, k))
	_view.draw_rect(Rect2(0, 0, 640, 26 * k), Color.BLACK)
	_view.draw_rect(Rect2(0, 360 - 26 * k, 640, 26 * k), Color.BLACK)
	if not _lock or _line == "":
		return
	_view.draw_rect(Rect2(368, 128, 3, 96), Color("ffb52e"))
	_view.draw_string(BOLD, Vector2(382, 140), "BULDOK", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("ffb52e"))
	_view.draw_multiline_string(BOLD, Vector2(382, 166), _line.left(letters()), HORIZONTAL_ALIGNMENT_LEFT, 236, 18, -1, RetroUI.TEXT_LIGHT)
	if letters() >= _line.length() and int(_clock * 2.5) % 2 == 0:
		_view.draw_string(BOLD, Vector2(560, 346), "devam  >", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.TEXT_DIM)