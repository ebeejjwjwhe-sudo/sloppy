extends Node
## World 3'ün ekran görüntüleri. Kendi APPDATA kopyasında çalışır (yolu "sloppy_sim" içermeli).
## Kullanım: Godot --path . res://tools/w3_shots.tscn -- <klasör> [sahne adları...]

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
		await _live_mixes()
		get_tree().quit()
		return
	if "canli" in want:
		await _live()
		get_tree().quit()
		return
	for scene: String in ["masaustu", "kuyu", "otlak", "bahce", "selale", "zip", "kilitli", "yapis", "boss", "ofke", "konus", "kilit", "agac", "defter"]:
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
	for i in rooms - 1:
		count += W3Progress.rooms()[i].steps
	p.steps = count if steps < 0 else steps
	for i in rooms:
		p.wallet[i] = [184.0, 96.0, 61.0, 38.0][i]
		p.earned[i] = 400.0
	p.boards = {"otlak:0": 5, "otlak:1": 3, "otlak:2": 4, "bahce:0": 2, "bahce:1": 2, "bahce:2": 3, "selale:0": 3, "zip:0": 2}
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
func _live_mixes() -> void:
	for i in 4:
		for rule: String in W3Rules.LIST:
			if rule == W3Progress.rooms()[i].rule:
				continue
			_new_game(4)
			_place(i, 104.0)
			_game._find_room()
			_game.progress.carried = rule
			_game.paste()
			_place(i, 250.0)
			await _brawl(1500 if i == 3 else 420)
			var room := _game.rooms[i]
			_say("%s+%s: %d av" % [room.data.id, rule, _game.progress.kills], _game.progress.kills > 0)
			if _game.progress.kills == 0:
				print("   iz: ben=%s oda=%s top=%s avlar=%s" % [_game.player.position.round(), _game.here.data.id if _game.here != null else "-", room.ball.position.round() if room.ball != null else "-", room.prey.map(func(item: W3Prey) -> String: return "%s %s can %.0f/%.0f" % [item.kind, item.position.round(), item.hp, item.max_hp])])
	for rule: String in W3Rules.LIST:
		_new_game(4)
		_game.progress.steps = W3Progress.all_steps()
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
	_game.progress.boards["otlak:0"] = 18
	for step in steps:
		var me := _game.player
		me.aim = Vector2.from_angle(step * 0.13)
		me.attacking = true
		me.move = signf(sin(step * 0.02))
		me.jump_pressed = step % 70 == 0
		var near := 1e9
		for item in (_game.here.prey if _game.here != null else []):
			var gap: Vector2 = item.center() - me.center()
			if not item.gone and gap.length() < near:
				near = gap.length()
				me.aim = gap.normalized()
				me.move = signf(gap.x) if absf(gap.x) > 20.0 else 0.0
				me.jump_pressed = gap.y < -40.0 and absf(gap.x) < 60.0
				me.jump_held = true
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
	_say("F1 düğmeleri: odalar, kapak, Boss", _game.progress.opened == 4 and _game.progress.hatch_open and _game.boss != null)
	admin.close()
	await _wait(0.4)
	admin._win()
	# Buldok'un ciddi sözleri oyunu durdurur; tıklanmış gibi geçilir.
	for i in 500:
		_game.get_node("Guide")._age = 99.0
		await get_tree().process_frame
		if _game.boss == null and not _game.held:
			break
	_say("Boss yenilir (canlı)", _game.boss == null and _game.progress.boss_wins == 1)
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


func _shoot(scene: String) -> void:
	match scene:
		"masaustu":
			_new_game(1)
			_game.player.position = Vector2(-60, 0)
			await _save(scene)
		"kuyu":
			_new_game(2, 5)
			_game.player.position = Vector2(12, _game.shaft.depth)
			_run(0.3)
			await _save(scene)
		"otlak", "bahce", "selale", "zip":
			var at := ["otlak", "bahce", "selale", "zip"].find(scene)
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
			_game.progress.steps = W3Progress.all_steps()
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