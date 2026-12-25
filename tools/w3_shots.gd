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
	if "pist" in want:
		await _live_lanes()
		get_tree().quit()
		return
	if "canli" in want:
		await _live()
		get_tree().quit()
		return
	for scene: String in ["masaustu", "kuyu", "otlak", "bahce", "selale", "zip", "kilitli", "yapis", "boss", "ofke", "konus", "kilit", "agac", "defter", "tezgah", "parkur_0", "parkur_1", "parkur_2", "parkur_3", "parkur_4", "parkur_5", "parkur_6", "parkur_7", "bant", "cakisma", "kopyalar", "ilk_tur", "galeri", "tuval", "delik", "dip", "basyapit", "basyapit_ofke", "basyapit_son"]:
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
	for id: String in W3Lines.TALKS:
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


## still: oyun donar, yalnız kamera yerine oturur (hamlenin tam o anı çekilir).
func _save(title: String, still := false) -> void:
	if still:
		_game._freeze = 1e6
		_game._look = _game._aim_camera()
	# Kamera 1,5 oyun saniyesinde oturur; yavaş makinede daha az kareyle.
	var left := 0.2 if still else 1.5
	while left > 0.0:
		await get_tree().process_frame
		left -= clampf(get_process_delta_time(), 1.0 / 120.0, 1.0 / 20.0)
	await RenderingServer.frame_post_draw
	_view.get_texture().get_image().save_png(_folder + "/" + title + ".png")
	if still:
		_game._freeze = 0.0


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
	_say("sinema duraklatmadan açılır, film ve %d konuşma listelenir" % cinema._shelves[1].get_child_count(), cinema.visible and get_tree().paused and cinema._shelves[0].get_child_count() >= 1 and cinema._shelves[1].get_child_count() == W3Lines.TALKS.size())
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


# BAŞYAPIT: kapı, tablo, her hamle, öfke, geri çekiliş.
func _shoot_master(scene: String) -> void:
	_new_game(6, W3Progress.steps_above(W3Progress.MASTER_LEG) + W3Progress.MASTER_STEP)
	var den := _game.atelier
	var floor_y := den.data.floor_y()
	_game.player.position = Vector2(-6, floor_y)
	_run(0.3)
	if scene == "basyapit":
		await _save("basyapit_kapi")
	_game.player.position = Vector2(den.data.inward(240.0), floor_y)
	_run(0.3)
	if scene == "basyapit":
		await _save("basyapit_tablo")
	den.start()
	den.hearts = 4
	var boss := _game.boss as W3Master
	if scene == "basyapit_son":
		boss._enter(W3Boss.Move.REST)
		boss.rage = true
		boss.hurt(1e9, Vector2.LEFT)
		_run(1.5)
		await _save(scene + "_emilir", true)
		_run(0.75)
		await _save(scene + "_odul", true)
		_run(3.0)
		await _save(scene + "_oda")
		return
	if scene == "basyapit_ofke":
		boss.hurt(boss.max_hp * 0.55, Vector2.RIGHT)
		_run(0.8)
		await _save(scene, true)
	for shot: Array in [[W3Boss.Move.SIGN, 0.7, "kalem"], [W3Boss.Move.SIGN, 1.55, "imza"], [W3Boss.Move.PALETTE, 0.95, "palet"], [W3Boss.Move.STUCK, 0.8, "sersem"], [W3Boss.Move.DRAFTS, 1.0, "kopyalar"], [W3Boss.Move.ERASE, 0.8, "sec"], [W3Boss.Move.ERASE, 1.4, "sil"], [W3Boss.Move.FRAME, 1.3, "cerceve"]]:
		boss._drop_all()
		boss.position.x = den.data.inward(400.0)
		_game.player.position = Vector2(den.data.inward(230.0), floor_y)
		_game.player.vel = Vector2.ZERO
		boss._enter(shot[0])
		var left: float = shot[1]
		while left > 0.0:
			_game.player.safe = 1.0
			_game.tick(1.0 / 60.0)
			left -= 1.0 / 60.0
		await _save("%s_%s" % [scene, shot[2]], true)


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
		"basyapit", "basyapit_ofke", "basyapit_son":
			await _shoot_master(scene)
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