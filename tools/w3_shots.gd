extends Node
## World 3'ün ekran görüntüleri. Kendi APPDATA kopyasında çalışır (yolu "sloppy_sim" içermeli).
## Kullanım: Godot --path . res://tools/w3_shots.tscn -- <klasör> [sahne adları...]
## karisim ve pist parçalara bölünür: "karisim 0/4" (ayrı APPDATA'larla aynı anda koşar)

var _view := SubViewport.new()
var _folder := ""
var _game: W3Game


func _ready() -> void:
	if not OS.get_environment("APPDATA").contains("sloppy_sim"):
		push_error("Bu araç yalnız deneme klasöründe çalışır.")
		get_tree().quit(1)
		return
	var args := OS.get_cmdline_user_args()
	_folder = args[0]
	DirAccess.make_dir_recursive_absolute(_folder)
	_view.size = Vector2i(1920, 1080)
	_view.size_2d_override = Vector2i(640, 360)
	_view.size_2d_override_stretch = true
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(_view)
	var want := args.slice(1)
	if "karisim" in want:
		await _live_mixes(want[-1])
		get_tree().quit()
		return
	if "kilik" in want:
		await _live_wardrobe()
		get_tree().quit()
		return
	if "sinema" in want:
		await _live_cinema()
		get_tree().quit()
		return
	if "baki_canli" in want:
		await _live_baki()
		get_tree().quit()
		return
	if "pist" in want:
		await _live_lanes()
		get_tree().quit()
		return
	if "canli" in want:
		await _live()
		get_tree().quit()
		return
	for scene: String in ["masaustu", "kuyu", "otlak", "bahce", "selale", "zip", "kilitli", "yapis", "boss", "ofke", "konus", "kilit", "agac", "defter", "tezgah", "parkur_0", "parkur_1", "parkur_2", "parkur_3", "parkur_4", "parkur_5", "parkur_6", "parkur_7", "bant", "cakisma", "kopyalar", "ilk_tur", "galeri", "tuval", "delik", "dip", "kavga", "baki", "baki_formlar", "baki_kesme", "baki_agac", "baki_film", "baki_ders"]:
		if want.is_empty() or scene in want:
			await _shoot(scene)
	get_tree().quit()


func _new_game(rooms: int, steps := -1) -> W3Game:
	if _game != null:
		_game.free()
	_game = load("res://scenes/world3.tscn").instantiate()
	var p := W3Progress.new()
	p.on_disk = false
	p.opened = rooms
	p.seconds = 10.0
	for id: String in W3Lines.TALKS.keys() + W3Lines.LESSONS.keys():
		p.seen.append(id)
	var count := 0
	if rooms > W3Progress.HATCH_ROOMS:
		p.hatch_open = true
		p.boss_wins = 1
	count = W3Progress.steps_above(rooms - 1)
	p.steps = count if steps < 0 else steps
	for i in rooms:
		p.wallet[i] = [184.0, 96.0, 61.0, 38.0, 27.0, 19.0, 14.0, 11.0][i]
		p.earned[i] = 400.0
	p.boards = {"otlak:0": 5, "otlak:1": 3, "otlak:2": 4, "bahce:0": 2, "bahce:1": 2, "bahce:2": 3, "selale:0": 3, "zip:0": 2, "galeri:0": 2, "galeri:1": 1, "tuval:0": 2, "tuval:1": 1, "bant:1": 2, "cakisma:0": 2}
	_game.progress = p
	_view.add_child(_game)
	return _game


func _run(seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		_game.tick(1.0 / 60.0)
		left -= 1.0 / 60.0


func _place(room: int, distance: float) -> void:
	var data := W3Progress.rooms()[room]
	_game.player.position = Vector2(data.inward(distance), data.floor_y())
	_game.player.vel = Vector2.ZERO


func _save(title: String) -> void:
	for i in 90:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_view.get_texture().get_image().save_png(_folder + "/" + title + ".png")


# Gerçek sahne, gerçek tuşlar: film, tanıtım, yürüme, menüler, kayıtla çıkış.
func _live() -> void:
	DirAccess.remove_absolute(W3Progress.PATH)
	GameManager.guide_seen.erase("w3_film")
	_game = load("res://scenes/world3.tscn").instantiate()
	_view.add_child(_game)
	await _wait(1.5)
	var guide: Node = _game.get_node("Guide")
	var film: Node = guide.get_children().filter(func(node: Node) -> bool: return node is Control and node.has_method("skip")).pop_front()
	_say("film oynuyor ve oyun duruyor", film != null and film.playing and _game.held)
	await _save("canli_film")
	# skip() bir sahne atlar; oyuncu gibi sonuna kadar tıklanır.
	for i in 12:
		if film == null or not is_instance_valid(film) or not film.playing:
			break
		film.skip()
		await _wait(0.4)
	await _wait(1.0)
	_say("film bitince oyun açılır, Buldok konuşur", not _game.held and guide.busy() and "w3_film" in GameManager.guide_seen)
	await _save("canli_tanitim")
	for i in 400:
		if not guide.busy():
			break
		guide._age = 99.0
		await get_tree().process_frame
	_say("tanıtım biter, oyun açık kalır", not guide.busy() and not _game.held and not GameManager.guide_open)
	var from := _game.player.position.x
	Input.action_press(&"w3_right")
	await _wait(0.5)
	Input.action_release(&"w3_right")
	_say("tuşla yürür (%.0f)" % (_game.player.position.x - from), _game.player.position.x > from + 25.0)
	for layer: String in ["Tree", "Notebook"]:
		_game.get_node(layer).toggle()
		await _wait(0.2)
		var shut := _game.held
		_game.get_node(layer).toggle()
		await _wait(0.2)
		_say(layer + " açılır, durdurur, kapanır", shut and not _game.held)
	await _live_admin()
	_game.progress.gain(0, 77.0)
	_game.free()
	_game = null
	_say("çıkışta kaydeder", W3Progress.load_or_new().wallet[0] >= 77.0)
	_say("World 1 verisi geri gelir", GameManager.current_world.id == "chapter_1")
	DirAccess.remove_absolute(W3Progress.PATH)


# Her karışım ve arena kuralı gerçek karelerle oynanır: ölen av ancak kare arasında silinir, ekransız denetim bunu göremez.
func _live_mixes(slice := "0/1") -> void:
	var part := slice.split("/") if slice.contains("/") else PackedStringArray(["0", "1"])
	var turn := -1
	for i in W3Progress.COINS:
		for rule: String in W3Rules.LIST:
			if rule == W3Progress.rooms()[i].rule:
				continue
			turn += 1
			if turn % int(part[1]) != int(part[0]):
				continue
			_new_game(maxi(4, i + 1))
			_place(i, 104.0)
			_game._find_room()
			_game.progress.carried = rule
			_game.paste()
			_place(i, 250.0)
			await _brawl(1500 if i in [3, 7] else 420)
			var room := _game.rooms[i]
			_say("%s+%s: %d av" % [room.data.id, rule, _game.progress.kills], _game.progress.kills > 0)
			if _game.progress.kills == 0:
				print("   iz: ben=%s oda=%s top=%s avlar=%s" % [_game.player.position.round(), _game.here.data.id if _game.here != null else "-", room.ball.position.round() if room.ball != null else "-", room.prey.map(func(item: W3Prey) -> String: return "%s %s can %.0f/%.0f" % [item.kind, item.position.round(), item.hp, item.max_hp])])
	for rule: String in W3Rules.LIST:
		turn += 1
		if turn % int(part[1]) != int(part[0]):
			continue
		_new_game(4)
		_game.progress.steps = W3Progress.steps_above(4)
		_game.progress.hatch_open = true
		_game.shaft.depth = _game.shaft.target()
		_game.rebuild()
		_game.player.position = Vector2(0, _game.arena.data.floor_y())
		_game._find_room()
		_game.arena.set_rule(rule)
		_game.arena.start()
		var full := _game.boss.max_hp
		await _brawl(900, true)
		_say("arena+%s: Boss %%%d" % [rule, int(100.0 * _game.boss.hp / full) if _game.boss != null else 0], _game.boss != null and _game.boss.hp < full)


func _brawl(steps: int, safe := false) -> void:
	_game.held = true
	_game.progress.boards["otlak:0"] = 18 if _game.here == null or _game.here.index < W3Progress.HATCH_ROOMS else 90
	for step in steps:
		var me := _game.player
		me.aim = Vector2.from_angle(step * 0.13)
		me.attacking = true
		me.move = signf(sin(step * 0.02))
		me.jump_pressed = step % 70 == 0
		me.climb = 0.0
		var near := 1e9
		for item in (_game.here.prey if _game.here != null else []):
			var gap: Vector2 = item.center() - me.center()
			if not item.gone and gap.length() < near:
				near = gap.length()
				me.aim = gap.normalized()
				me.move = signf(gap.x) if absf(gap.x) > 20.0 else 0.0
				me.jump_pressed = gap.y < -40.0 and absf(gap.x) < 60.0
				me.jump_held = true
				# Raftayken altındakine inmek için aşağı basar.
				me.climb = 1.0 if gap.y > 50.0 else 0.0
		if safe:
			me.safe = 1.0
			if _game.boss != null:
				me.move = signf(_game.boss.position.x - me.position.x)
				me.aim = Vector2(me.move, -0.4).normalized()
		_game.tick(1.0 / 60.0)
		if step % 4 == 0:
			await get_tree().process_frame
	_game.held = false


func _live_admin() -> void:
	var admin: CanvasLayer
	var pause: CanvasLayer
	for node in _game.get_children():
		if node.get_script() == load("res://scripts/w3/w3_admin_ui.gd"):
			admin = node
		elif node.get_script() == load("res://scripts/w3/w3_pause_ui.gd"):
			pause = node
	var f1 := InputEventKey.new()
	f1.keycode = KEY_F1
	f1.pressed = true
	admin.Lock.unlocked = false
	_view.push_input(f1)
	_say("F1 kilitliyken açılmaz", not admin.visible)
	admin.Lock.unlocked = true
	_view.push_input(f1)
	_say("F1 açılır", admin.visible)
	for action: String in ["_pay", "_times", "_next_door", "_all_rooms", "_rule", "_mixes", "_all_cards", "_pups", "_gold", "_hatch", "_fight"]:
		if action == "_pay":
			admin._pay(500.0)
		else:
			admin.call(action)
		_game.rebuild()
		_game.changed.emit()
		admin._sync()
	_say("F1 düğmeleri: odalar, kapak, Boss", _game.progress.opened == W3Progress.COINS and _game.progress.hatch_open and _game.boss != null)
	admin.close()
	await _wait(0.4)
	admin._win()
	# Buldok'un ciddi sözleri oyunu durdurur; tıklanmış gibi geçilir.
	for i in 500:
		_game.get_node("Guide")._age = 99.0
		await get_tree().process_frame
		if _game.boss == null and not _game.held:
			break
	_say("Boss yenilir (canlı)", _game.boss == null and _game.progress.boss_wins == 2)
	admin._wipe()
	admin.Lock.unlocked = false
	for i in 200:
		_game.get_node("Guide")._age = 99.0
		await get_tree().process_frame
	var esc := InputEventAction.new()
	esc.action = &"pause"
	esc.pressed = true
	_view.push_input(esc)
	await _wait(0.3)
	_say("ESC ayarları açar", pause.visible or get_tree().paused)
	await _save("canli_esc")
	_view.push_input(esc)
	await _wait(0.3)
	_say("ESC kapatır", not get_tree().paused)
	get_tree().paused = false


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _say(title: String, ok: bool) -> void:
	print("CANLI %s: %s" % ["geçti" if ok else "KALDI", title])


# Parkur gerçek tuşlarla ve gerçek karelerle: tezgâh, başlangıç, düşüş, ilk tur konuşması, sekiz kopyalı dört pistte gelişigüzel koşu.
func _live_lanes() -> void:
	_new_game(1)
	var p := _game.progress
	var guide: Node = _game.get_node("Guide")
	p.seen.clear()
	p.seen.append_array(["tanisma", "otlak"])
	p.boards.clear()
	p.wallet[0] = 5.0
	var track := _game.lanes[0]
	_game.player.position = Vector2(_game.rooms[0].pad_x(0) + 40.0, _game.rooms[0].data.floor_y())
	await _wait(0.3)
	Input.action_press(&"w3_left")
	for i in 200:
		await get_tree().process_frame
		if absf(_game.player.position.x - _game.rooms[0].pad_x(0)) < 4.0:
			break
	Input.action_release(&"w3_left")
	await _wait(1.0)
	_say("tuşla yürünüp tezgâhta durunca alınır (seviye %d)" % p.board_level("otlak", 0), p.board_level("otlak", 0) == 1)
	_say("Buldok tezgâhı anlatır", "parkur" in p.seen and guide.busy())
	Input.action_press(&"w3_left")
	for i in 600:
		await get_tree().process_frame
		if track.falls > 0:
			break
	Input.action_release(&"w3_left")
	_say("kapıdan geçip çukura düşen geri döner, tur sürer", track.running and track.falls == 1 and _game.player.position.y < track.spot(0, -30).y)
	await _wait(0.6)
	_say("düştükten sonra tur iptal olmaz", track.running)
	track.stop = track.stops.size()
	_game.player.arrive(track.goal + Vector2(track.side * 40.0, 0))
	_game.player.move = 0.0
	Input.action_press(&"w3_right")
	for i in 200:
		await get_tree().process_frame
		if p.laps[0] > 0:
			break
	Input.action_release(&"w3_right")
	await _wait(0.4)
	await _save("pist_ilk_tur")
	for i in 900:
		guide._age = 99.0
		await get_tree().process_frame
		if not guide.busy() and "hareket_duvar" in p.seen:
			break
	_say("ilk tur: kopya, yeni hareket ve konuşma, oyun açık kalır", p.copies(0) == 1 and p.can_move("duvar") and "ilk_tur" in p.seen and "hareket_duvar" in p.seen and not _game.held and not guide.busy())
	_new_game(W3Progress.COINS)
	p = _game.progress
	for i in W3Progress.COINS:
		_fake_tape(i)
		p.clones[i] = 7
	for i in W3Progress.COINS:
		track = _game.lanes[i]
		p.pastes = {W3Progress.rooms()[i].id: ["bulasma", "yuvarla", "buyume", "tekrar"][i % 4]}
		_game.player.arrive(track.spot(-30.0, 0.0))
		var ahead := &"w3_left" if track.side < 0 else &"w3_right"
		Input.action_press(ahead)
		var frames := 0
		var slowest := 0.0
		var from := Time.get_ticks_usec()
		var last := from
		while Time.get_ticks_usec() - from < 5000000:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			if frames > 20:
				slowest = maxf(slowest, (now - last) / 1000.0)
			last = now
			frames += 1
			if frames % 40 == 0:
				Input.action_press(&"w3_jump")
			elif frames % 40 == 22:
				Input.action_release(&"w3_jump")
			if frames % 90 == 60:
				Input.action_press(&"w3_dash")
			elif frames % 90 == 62:
				Input.action_release(&"w3_dash")
			if track.along(_game.player.position.x) > 700.0 or frames % 500 == 499:
				_game.player.arrive(track.spot(W3Tracks.data(i).way[8][0], W3Tracks.data(i).way[8][1]))
		Input.action_release(ahead)
		Input.action_release(&"w3_jump")
		_say("%s koşulur, %d kopya, ortalama %.1f ms, en yavaş %.1f ms" % [track.info.name, track.copies().size(), 5000.0 / frames, slowest], _game.lane == track and 5000.0 / frames < 20.0)


# Gardırop: defterden açılır, seçilen kılık giyilir, kayda geçer, oyun yeniden açılınca üstündedir.
func _live_wardrobe() -> void:
	DirAccess.remove_absolute(W3Progress.PATH)
	_new_game(3)
	_game.progress.on_disk = true
	await _wait(0.3)
	_game.get_node("Tree").toggle()
	await _wait(0.2)
	_game.get_node("Tree")._open_wardrobe()
	await _wait(0.4)
	var wardrobe := _game.get_node("Gardirop") as W3GardiropUI
	_say("KILIK düğmesi gardırobu açar, oyun durur", wardrobe.visible and _game.held and not _game.get_node("Tree").visible)
	await _save("kilik_pencere")
	wardrobe.changed.emit("kedi", W3Iz.NAMES.keys()[0])
	W3Skins.wear(_game.player, "kedi", W3Iz.NAMES.keys()[0])
	wardrobe.close()
	await _wait(0.4)
	_say("kapanınca oyun sürer", not wardrobe.visible and not _game.held)
	_place(0, 210.0)
	Input.action_press(&"w3_right")
	await _wait(0.4)
	await _save("kilik_oyun")
	Input.action_release(&"w3_right")
	_game.free()
	_game = load("res://scenes/world3.tscn").instantiate()
	_view.add_child(_game)
	await _wait(0.4)
	var worn := _game.player.get_children().filter(func(node: Node) -> bool: return node is W3Skins)
	_say("kılık ve iz kayıttan geri gelir", _game.progress.skin == "kedi" and worn.size() == 1 and (worn[0] as W3Skins).skin.id == "kedi" and (worn[0] as W3Skins).trail_id != "")
	_game.free()
	_game = null
	DirAccess.remove_absolute(W3Progress.PATH)


# Sinema penceresi World 3'te: duraklatmadan açılır, Buldok yeniden konuşur, bitince pencere döner, kilit kalmaz.
func _worn() -> String:
	for child: Node in _game.player.get_children():
		if child is W3Skins:
			return (child as W3Skins).skin.id
	return "?"


# Yerler oyunun 640x360 koordinatıdır; görüntü penceresi büyütülmüştür.
func _hover(spot: Vector2) -> void:
	# Alt pencere, içine fare girmedi sanırsa hareketi düğmelere iletmez.
	_view.notify_mouse_entered()
	var move := InputEventMouseMotion.new()
	move.relative = Vector2(3, 3)
	move.global_position = spot * Vector2(_view.size) / Vector2(640, 360)
	move.position = spot * Vector2(_view.size) / Vector2(640, 360)
	_view.push_input(move)
	await _wait(0.04)


func _click(spot: Vector2) -> void:
	await _hover(spot)
	for down: bool in [true, false]:
		var tap := InputEventMouseButton.new()
		tap.button_index = MOUSE_BUTTON_LEFT
		tap.position = spot * Vector2(_view.size) / Vector2(640, 360)
		tap.pressed = down
		_view.push_input(tap)
		await _wait(0.03)


func _tap(code: Key) -> void:
	for down: bool in [true, false]:
		var key := InputEventKey.new()
		key.physical_keycode = code
		key.keycode = code
		key.pressed = down
		Input.parse_input_event(key)
		_view.push_input(key)
		await _wait(0.08)


# Gerçek kareler ve tuşlar: karşılaşma, film, [R], ilk giyiliş kesmesi, sökme, SİNEMA.
func _live_baki() -> void:
	_new_game(2)
	var p := _game.progress
	p.on_disk = true
	p.memories = 9.0
	for id: String in W3Lines.LESSONS:
		p.seen.erase(id)
	p.seen.erase("baki_form")
	GameManager.guide_seen.append("w3_film")
	GameManager.guide_seen.erase("w3_baki")
	var guide: Node = _game.get_node("Guide")
	var ui: Node = _game.get_node("Baki")
	await _wait(0.4)
	_game.player.position = _game.baki.spot() * Vector2(0, 1)
	_game.player.climbing = true
	await _wait(0.4)
	var film: Node = guide.get_children().filter(func(node: Node) -> bool: return node.has_method("play")).front()
	_say("karşılaşınca film başlar, oyun durur", film != null and film.playing and _game.held)
	for i in 8:
		if is_instance_valid(film) and film.playing:
			film._t = 1.0
			film.skip()
			await _wait(0.1)
	await _wait(0.4)
	var lesson := _game.get_node("Ders") as W3DersUI
	_say("film biter, Buldok pencereyi açıp anlatır", "w3_baki" in GameManager.guide_seen and lesson.busy() and lesson._serious and ui.is_open())
	await _tap(KEY_R)
	_say("ders sürerken [R] pencereyi kapatmaz", ui.is_open() and lesson.busy())
	for i in 40:
		if lesson._act == "press":
			break
		await _click(Vector2(320, 355))
	_say("ders İSTİF'e tıklatır", lesson._act == "press" and p.form == "")
	await _click(Vector2(320, 355))
	await _click(Vector2(320, 355))
	_say("yanlış yere basan azarlanır", lesson._line in W3DersUI.NUDGES and p.form == "")
	# Fare her kartın üstünden geçer (kart sesi eskiden oyunu düşürüyordu).
	for id: String in ui.shown():
		await _hover(ui.target("card:" + id).get_center())
		_say("fare karta gelir: " + id, ui._hover == ui.shown().find(id))
	await _click(ui.target("card:istif").get_center())
	await _wait(0.4)
	_say("karta tıklanınca giyilir, kesme oynar", p.form == "istif" and ui._cut == "istif" and not lesson.visible)
	await _wait(2.6)
	_say("kesmeden sonra ders sürer", lesson.busy() and lesson.visible and lesson._serious and _game.held)
	for i in 20:
		if not lesson.busy():
			break
		await _click(Vector2(320, 355))
	_say("ders biter, oyun sürer", not _game.held and not GameManager.guide_open and not ui.is_open())
	_say("Disket formun kılığına girer", _worn() == "geri_istif")
	_game.baki.wear("")
	_say("ana dalda eski kılığı döner", _worn() == "")
	p.seen.erase("dal_istif")
	for i in 600:
		guide._age = 99.0
		await get_tree().process_frame
		if not guide.busy():
			break
	_game.player.position = _game.baki.spot() * Vector2(0, 1)
	_game.player.climbing = true
	await _wait(0.2)
	# Hınç zaten açıktı: pencere bir kez onun dersini anlatır.
	await _tap(KEY_R)
	await _wait(0.2)
	_say("yeni form dersi başlar", lesson.busy() and "HINÇ" in lesson._line)
	await _tap(KEY_ESCAPE)
	_say("[ESC] dersi geçer, pencere kalır", not lesson.busy() and ui.is_open() and _game.held)
	await _tap(KEY_R)
	await _wait(0.2)
	await _tap(KEY_R)
	_say("[R] pencereyi açar", ui.is_open() and _game.held)
	await _tap(KEY_R)
	_say("[R] kapatır", not ui.is_open() and not _game.held)
	await _tap(KEY_R)
	ui.pick("uyku")
	_say("kapalı form giyilmez", p.form == "" and ui.is_open())
	ui.pick("istif")
	await _wait(0.3)
	_say("ilk giyilişte kesme oynar", p.form == "istif" and ui._cut == "istif" and _game.held)
	await _wait(2.6)
	_say("kesme kendi biter", ui._cut == "" and not _game.held)
	await _wait(0.5)
	await _save("baki_canli")
	_say("form kayda yazılır", W3Progress.load_or_new().form == "istif")
	_game.player.position = Vector2(0, 0)
	_game.player.climbing = false
	await _wait(0.2)
	await _tap(KEY_R)
	_say("uzakta açılmaz", not ui.is_open())
	p.levels["tasinir"] = 1
	p.recount()
	await _tap(KEY_R)
	_say("Taşınabilir Yedek her yerde açar", ui.is_open())
	ui.pick("")
	await _wait(0.2)
	_say("ana dala dönülür", p.form == "" and not _game.held)
	p.memories = 99.0
	p.seen.erase("baki_form")
	await _tap(KEY_R)
	await _wait(0.2)
	_say("birden çok form açılınca yalnız sonuncusu anlatılır", lesson.busy() and "OBUR" in lesson._line)
	await _tap(KEY_ESCAPE)
	ui.pick("hinc")
	await _wait(0.6)
	var playing: bool = ui._cut == "hinc"
	await _tap(KEY_R)
	await _wait(0.2)
	_say("[R] kesmeyi geçer, pencere yeniden açılmaz", playing and ui._cut == "" and not ui.is_open() and not _game.held)
	_say("film SİNEMA'da", "baki" in _game.get_node("ReplayUI").seen_films())


func _live_cinema() -> void:
	_new_game(2)
	GameManager.guide_seen.append("w3_film")
	var cinema: Node = _game.get_node("ReplayUI")
	var guide: Node = _game.get_node("Guide")
	var pause: Node = _game.get_children().filter(func(node: Node) -> bool: return node.get_script() == load("res://scripts/w3/w3_pause_ui.gd")).front()
	await _wait(0.3)
	pause.open()
	await _wait(0.2)
	pause._cinema.pressed.emit()
	await _wait(0.2)
	_say("sinema duraklatmadan açılır, film ve %d konuşma listelenir" % cinema._shelves[1].get_child_count(), cinema.visible and get_tree().paused and cinema._shelves[0].get_child_count() >= 1 and cinema._shelves[1].get_child_count() == W3Lines.TALKS.size() + W3Lines.LESSONS.size())
	await _save("sinema")
	cinema._shelves[0].get_child(cinema._shelves[0].get_child_count() - 1).pressed.emit()
	await _wait(0.8)
	_say("kapak filmi oynar", cinema._film.playing)
	cinema._film.stop()
	for from_tree: bool in [false, true]:
		if from_tree:
			cinema.close()
			_game.get_node("Tree").toggle()
			_game.get_node("Tree")._cinema.pressed.emit()
			await _wait(0.2)
		cinema._shelves[1].get_child(0).pressed.emit()
		await _wait(0.4)
		var on: bool = not cinema.visible and guide.busy() and not get_tree().paused
		for i in 400:
			guide._age = 99.0
			await get_tree().process_frame
			if cinema.visible:
				break
		_say("Buldok yeniden anlatır, bitince pencere döner (%s)" % ("defterden" if from_tree else "duraklatmadan"), on and cinema.visible)
	cinema.close()
	_say("kapanınca kilit kalmaz", not get_tree().paused and not _game.held and not GameManager.guide_open)


# Pistte bir yere koyar, çevresini çeker.
func _on_track(at: int, a: float, v: float, title: String) -> void:
	var track := _game.lanes[at]
	_game.player.position = track.spot(a, v + 1.0)
	_game.player.vel = Vector2.ZERO
	_game.player.face = track.side
	_game._find_room()
	track.running = a > 0.0
	_run(0.5)
	_game.player.position = track.spot(a, v + 1.0)
	await _save(title)


# Düz bir kayıt: duraktan durağa zıplayan sahte tur.
func _fake_tape(at: int) -> void:
	var p := _game.progress
	var way: Array = W3Tracks.data(at).way
	var tape: Array = []
	for i in way.size() - 1:
		var from := Vector2(way[i][0], way[i][1])
		var to := Vector2(way[i + 1][0], way[i + 1][1])
		var count := maxi(3, int(from.distance_to(to) / 12.0))
		for n in count:
			var t := float(n) / count
			var spot := from.lerp(to, t) + Vector2(0, 46.0 * sin(t * PI))
			tape.append_array([int(spot.x), int(spot.y), (12 if t < 0.5 else 13) + (100 if to.x > from.x else 0)])
	p.tapes[at] = tape
	p.laps[at] = 3
	p.best[at] = tape.size() / 3.0 / 12.0


func _shoot(scene: String) -> void:
	if scene.begins_with("parkur_"):
		var at := int(scene.right(1))
		_new_game(maxi(4, at + 1))
		for i in W3Progress.COINS:
			_game.progress.laps[i] = 1
			_game.progress.best[i] = 30.0
		var way: Array = W3Tracks.data(at).way
		for i in [0, 4, 8, 11, 14]:
			await _on_track(at, way[mini(i, way.size() - 1)][0], way[mini(i, way.size() - 1)][1], "%s_%d" % [scene, i])
		return
	match scene:
		"tezgah":
			_new_game(1)
			_game.progress.boards.clear()
			_game.progress.wallet[0] = 9.0
			await _on_track(0, _game.lanes[0].along(_game.rooms[0].pad_x(0)), 0.0, "tezgah_ilk")
			_new_game(1)
			_fake_tape(0)
			_game.progress.clones[0] = 2
			_game.progress.wallet[0] = 184.0
			await _on_track(0, _game.lanes[0].along(_game.rooms[0].pad_x(4)), 0.0, "tezgah_kopya")
			await _on_track(0, _game.lanes[0].along(_game.rooms[0].pad_x(1)), 0.0, "tezgah_suru")
		"kopyalar":
			_new_game(1)
			_fake_tape(0)
			_game.progress.clones[0] = 7
			for i in 2:
				await _on_track(0, [250.0, 880.0][i], [0.0, -40.0][i], "kopyalar_%d" % i)
		"ilk_tur":
			_new_game(1)
			var track := _game.lanes[0]
			_game.player.position = track.spot(60.0, 0.0)
			_game._find_room()
			track.begin()
			_run(0.6)
			track.time = 33.0
			track.stop = track.stops.size()
			_game.player.position = track.goal
			_run(0.4)
			await _save("ilk_tur")
		"baki":
			for rooms: int in [2, 3, 5]:
				_new_game(rooms)
				_game.progress.met_baki = true
				_game.progress.memories = 50.0
				_game.progress.form = ["", "hinc", "istif"][[2, 3, 5].find(rooms)]
				W3Skins.refresh(_game)
				_game.player.position = Vector2(0, _game.baki.spot().y + 4.0)
				_game.player.climbing = true
				_run(1.2)
				await _save("baki_%d" % rooms)
		"baki_formlar":
			for memories: float in [3.0, 60.0]:
				_new_game(3)
				_game.progress.met_baki = true
				_game.progress.memories = memories
				_game.progress.form = "istif"
				_game.get_node("Baki").toggle()
				_game.get_node("Baki")._hover = 2
				await _save("baki_formlar_%d" % int(memories))
		"baki_kesme":
			for id: String in ["istif", "hinc", "uyku", "kibir", "obur"]:
				_new_game(3)
				_game.progress.met_baki = true
				_game.progress.memories = 60.0
				var ui: Node = _game.get_node("Baki")
				ui.toggle()
				ui.pick(id)
				ui.set_process(false)
				ui._cut_age = 1.2
				ui._stage.queue_redraw()
				await _save("baki_kesme_" + id)
		"baki_agac":
			for met: bool in [false, true]:
				_new_game(3)
				_game.progress.met_baki = met
				_game.progress.levels = {"klasor": 1, "bileme": 2, "mama": 1, "ram": 1, "yagli": 1}
				if met:
					_game.progress.levels.merge({"geri_sar": 1, "dal_guc": 1, "hatira": 1, "oldukce": 1})
				_game.progress.recount()
				_game.get_node("Tree").toggle()
				await _save("baki_agac_%d" % int(met))
		"baki_ders":
			for id: String in W3Lines.LESSONS:
				_new_game(3)
				_game.progress.met_baki = true
				_game.progress.memories = 3.0 if id == "baki_ders" else 60.0
				var lesson := _game.get_node("Ders") as W3DersUI
				lesson.play(id)
				var at := 0
				while lesson.busy() and lesson._act != "press" and at < 20:
					lesson._age = 99.0
					await _save("%s_%d" % [id, at])
					lesson._next()
					at += 1
				if lesson.busy():
					lesson._age = 99.0
					await _save("%s_%d" % [id, at])
		"baki_film":
			_new_game(1)
			var film: Control = load("res://scripts/baki_film.gd").new()
			var layer := CanvasLayer.new()
			layer.layer = 90
			_view.add_child(layer)
			layer.add_child(film)
			film.play("baki")
			for shot in film._film.size():
				for part: float in [0.3, 0.75]:
					film._t = film._length * part
					film.set_process(false)
					film.queue_redraw()
					await _save("film_%d_%d" % [shot, int(part * 100)])
				if shot < film._film.size() - 1:
					film._next()
			film.stop()
			layer.queue_free()
		"masaustu":
			_new_game(1)
			_game.player.position = Vector2(-60, 0)
			await _save(scene)
		"kuyu":
			_new_game(2, 5)
			_game.player.position = Vector2(12, _game.shaft.depth)
			_run(0.3)
			await _save(scene)
		"delik", "dip":
			_new_game(4 if scene == "delik" else 8)
			_game.progress.steps = W3Progress.steps_above(4 if scene == "delik" else 8)
			_game.progress.hatch_open = true
			_game.progress.boss_wins = 1
			_game.shaft.depth = _game.shaft.target()
			_game.rebuild()
			_game.player.position = Vector2(-60, _game.arena.data.floor_y()) if scene == "delik" else Vector2(20, _game.shaft.depth)
			_run(0.4)
			await _save(scene)
		"otlak", "bahce", "selale", "zip", "galeri", "tuval", "bant", "cakisma":
			var at := ["otlak", "bahce", "selale", "zip", "galeri", "tuval", "bant", "cakisma"].find(scene)
			_new_game(at + 1)
			_place(at, 210.0)
			_run(5.0)
			_place(at, 210.0)
			for i in 14:
				_game.player.aim = Vector2(W3Progress.rooms()[at].side(), -0.35).normalized()
				_game.player.attacking = i < 3
				_game.tick(1.0 / 60.0)
			await _save(scene)
			_place(at, 60.0)
			_run(0.4)
			await _save(scene + "_pano")
		"kavga":
			# Her odada kapışma ve kazanan yan yana.
			for at in W3Progress.COINS:
				_new_game(W3Progress.COINS)
				var room := _game.rooms[at]
				_game.progress.pastes[room.data.id] = "kavga"
				room.refresh_rules()
				_place(at, 250.0)
				_game.player.safe = 1e6
				for i in 40 * 60:
					_game.tick(1.0 / 60.0)
					if at == 3 and i == 60:
						for item in room.prey:
							(item as W3Yarasa)._enter(W3Yarasa.Mood.FLY, 9.0)
					var busy := room.prey.any(func(item: W3Prey) -> bool: return item.foe() != null and item._bout > 0.6 or item is W3Dovus and item.foe() != null)
					if busy and (room.prey.any(func(item: W3Prey) -> bool: return item.wins > 0) or i > 20 * 60):
						break
				await _save("kavga_" + room.data.id)
		"kilitli":
			_new_game(1, 9)
			_game.player.position = Vector2(20, _game.shaft.depth)
			_run(1.0)
			await _save(scene)
		"yapis":
			_new_game(2)
			_place(1, 104.0)
			_game.progress.carried = "yuvarla"
			_run(4.0)
			_place(1, 104.0)
			_game._find_room()
			_game.paste()
			_run(0.4)
			await _save(scene)
			for item: W3Prey in _game.rooms[1].prey.duplicate():
				item.hurt(500.0, Vector2(1, -0.4), 1.0)
			_run(1.2)
			_place(1, 170.0)
			await _save(scene + "_sonra")
		"boss", "ofke":
			_new_game(4)
			_game.progress.steps = W3Progress.steps_above(4)
			_game.progress.hatch_open = true
			_game.shaft.depth = _game.shaft.target()
			_game.rebuild()
			_game.player.position = Vector2(-60, _game.arena.data.floor_y())
			_run(0.2)
			if scene == "boss":
				await _save("arena")
			_game.arena.start()
			_game.arena.hearts = 999
			_game.boss._enter(W3Boss.Move.BARS)
			_run(1.0)
			await _save(scene)
			_game.boss.bars.clear()
			if scene == "ofke":
				_game.boss.hurt(_game.boss.max_hp * 0.55, Vector2.RIGHT)
				_run(0.4)
				await _save(scene + "_1")
			_game.boss._enter(W3Boss.Move.DEAL)
			_run(2.0)
			await _save(scene + "_sozlesme")
			_game.boss._enter(W3Boss.Move.STUCK)
			_run(1.5)
			await _save(scene + "_99")
		"konus", "kilit":
			_new_game(1)
			var guide: Node = _game.get_node("Guide")
			guide._queue.clear()
			guide._line = ""
			if scene == "konus":
				guide.say("Büyüteci ters tuttuğumu söylüyorlar. Ben dünyayı ters tutuyorum.")
			else:
				guide._queue.append("l|Dosyaların arasına saklanmışlar. İn. Bul. Kes.")
			guide._next()
			guide._age = 0.8
			guide._dark = 1.0 if scene == "kilit" else 0.0
			await _save(scene)
		"agac":
			_new_game(3)
			_game.progress.levels = {"klasor": 1, "bileme": 2, "mama": 1, "ram": 1}
			_game.progress.recount()
			_game.get_node("Tree").toggle()
			await _save(scene)
		"defter":
			_new_game(3)
			_game.progress.found.assign(["otlak+buyume", "bahce+yuvarla", "selale+yuvarla", "bahce+tekrar"])
			_game.get_node("Notebook").toggle()
			await _save(scene)
			# Hepsi bulunmuş: uzun adlar hücreye sığmalı.
			_new_game(W3Progress.COINS)
			_game.progress.found.assign(W3Rules.MIXES.keys())
			_game.get_node("Notebook").toggle()
			await _save("defter_dolu")