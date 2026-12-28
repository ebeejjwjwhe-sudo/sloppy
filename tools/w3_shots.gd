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
	if "saatci" in want or "subaru" in want:
		await _live_clock()
		get_tree().quit()
		return
	if "karisim" in want:
		await _live_mixes(want[-1])
		get_tree().quit()
		return
	if "vardiya" in want:
		await _live_shift()
		get_tree().quit()
		return
	if "kilik" in want:
		await _live_wardrobe()
		get_tree().quit()
		return
	if "koku" in want:
		await _live_meeting()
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
	for scene: String in ["masaustu", "kuyu", "kapi", "oda_0", "oda_1", "oda_2", "oda_3", "oda_4", "oda_5", "oda_6", "oda_7", "oda_8", "oda_9", "oda_10", "oda_11", "oda_12", "oda_13", "oda_14", "oda_15", "oda_16", "oda_17", "oda_18", "kapi_boya", "kilitli", "yapis", "huy", "civi", "hat", "kilif", "boss", "ofke", "konus", "kilit", "agac", "katalog", "tezgah", "parkur_0", "parkur_1", "parkur_2", "parkur_3", "parkur_4", "parkur_5", "parkur_6", "parkur_7", "parkur_8", "parkur_9", "parkur_10", "parkur_11", "parkur_12", "parkur_13", "parkur_14", "parkur_15", "harita", "kos_8", "kos_9", "kos_10", "kos_11", "kos_12", "kos_13", "kos_14", "kos_15", "delik", "dip", "baki", "baki_formlar", "baki_kesme", "baki_agac", "baki_film", "dersler", "cosku", "dene", "boss_ara"]:
		if (want.is_empty() and not scene.begins_with("kos_")) or scene in want:
			await _shoot(scene)
	get_tree().quit()


## F2 panelindeki düğmeye gerçekten tıklar; "AD:3" aynı adın üçüncüsü (sıfırdan).
func _press_button(caption: String) -> void:
	var nth := int(caption.get_slice(":", 1)) if ":" in caption else 0
	var found := _game.get_node("Dene").get_children().filter(func(node: Node) -> bool: return node is Button and node.visible and node.text == caption.get_slice(":", 0))
	var at: Vector2 = (found[nth] as Button).get_global_rect().get_center()
	for down: bool in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = down
		click.position = at * 3.0
		click.global_position = click.position
		_view.push_input(click)


func _new_game(rooms: int, steps := -1) -> W3Game:
	if _game != null:
		_game.free()
	_game = load("res://scenes/world3.tscn").instantiate()
	var p := W3Progress.new()
	p.on_disk = false
	p.opened = rooms
	p.seconds = 10.0
	for id: String in W3Lines.ids():
		p.seen.append(id)
	var count := 0
	if rooms > W3Progress.HATCH_ROOMS:
		p.hatch_open = true
		p.boss_wins = 1
	count = W3Progress.steps_above(rooms - 1)
	p.steps = count if steps < 0 else steps
	for i in rooms:
		p.wallet[i] = 184.0 / (i + 1)
		p.earned[i] = 400.0
		for item: Dictionary in W3Kats.fact(W3Progress.rooms()[i].id, "BOARD").slice(0, 3):
			p.boards[W3Progress.rooms()[i].id + ":" + str(item.id)] = 2
	_game.progress = p
	_view.add_child(_game)
	return _game


func _run(seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		_game.tick(1.0 / 60.0)
		left -= 1.0 / 60.0


# Oyunun kendi adımı dururken: zamanı Boss'un yavaşlatmasıyla ve kamerayla birlikte yürütür.
func _act(seconds: float) -> void:
	for i in int(seconds * 60.0):
		var pace := _game.boss.tempo(1.0 / 60.0) if _game.boss != null else 1.0
		if pace > 0.0:
			_game.tick(pace / 60.0)
		_game._move_camera(1.0 / 60.0)


func _place(room: int, distance: float) -> void:
	var data := W3Progress.rooms()[room]
	_game.player.position = Vector2(data.inward(distance), data.floor_y())
	_game.player.vel = Vector2.ZERO


func _save(title: String, frames := 45) -> void:
	for i in frames:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_view.get_texture().get_image().save_png(_folder + "/" + title + ".png")


## Dolap, kat dersi, kural kartı, vardiya, kasa, kaybetme ve defter kartı: hepsi oyunun kendi pencereleriyle.
func _live_shift() -> void:
	GameManager.guide_seen.append_array(["w3_film", "w3_baki"])
	seed(11)
	_new_game(W3Progress.COINS)
	var p := _game.progress
	p.seen.erase("kilik_ders")
	_game.player.position = Vector2(W3Surface.CLOSET_AT.x + 18.0, 0)
	await _save("1_dolap_ders", 90)
	(_game.get_node("Ders") as W3DersUI)._finish()
	await _save("2_dolap", 40)
	var at := W3Progress.room_index("asfalt")
	_place(at, 200.0)
	await _wait(0.4)
	_game.play_kat(_game.rooms[at])
	await _save("3_ders", 160)
	(_game.get_node("Kat Ders") as W3KatDersUI)._at = 3
	(_game.get_node("Kat Ders") as W3KatDersUI)._next()
	await _save("4_ders_fis", 100)
	var pick := _game.get_node("Secim") as W3SecimUI
	_say("ders bitince kural kartı açılır", pick.visible and _game.held)
	await _save("5_kural", 60)
	pick._take(1)
	await _wait(0.6)
	(_game.get_node("Kat Ders") as W3KatDersUI).stop()
	_say("kart seçilince vardiya başlar", not _game.held and _game.vardiya.phase == "tur")
	await _save("6_vardiya", 70)
	_game.earn(at, 900.0)
	_game.vardiya.count("", _game.vardiya.need)
	await _save("7_ara", 80)
	_say("vardiya dolunca seçim açılır", pick.visible)
	pick._take(0)
	await _wait(0.7)
	_game.vardiya.left = 5.0
	await _save("8_iki", 40)
	_game.vardiya.left = 0.01
	await _save("9_bitti", 30)
	p.picked = -2
	_game.leave_kat()
	await _save("10_defter", 80)
	_say("kattan çıkınca bedava kart", pick.visible)
	var had := p.levels.size()
	pick._take(0)
	await _wait(0.8)
	_say("kart alındı", p.levels.size() == had + 1)
	if pick.visible:
		pick._press(0)
	_game.get_node("Tree").toggle()
	await _save("11_agac", 60)
	_game.get_node("Tree").toggle()
	await _wait(0.3)
	_place(at, W3Room.SLOT_AT)
	await _save("12_oda", 60)
	for id: String in ["poligon", "ameliyat"]:
		_new_game(W3Progress.COINS)
		_game.progress.seen.append("oyna_" + id)
		_game.play_kat(_game.rooms[W3Progress.room_index(id)])
		(_game.get_node("Secim") as W3SecimUI)._press(0)
		await _wait(0.4)
		(_game.get_node("Secim") as W3SecimUI)._press(0)
		await _save("13_" + id, 60)


## Gerçek kostüm, form ve iz seçimi. Oyuncunun dosyasına yazmadan kayıt dönüşünü de dene.
func _live_clock() -> void:
	var hero := "subaru" if "subaru" in OS.get_cmdline_user_args() else "saatci"
	GameManager.guide_seen.append_array(["w3_film", "w3_baki"])
	seed(73)
	_new_game(7)
	var p := _game.progress
	p.met_baki = true
	p.memories = 51.0
	p.boards.clear()
	var wardrobe := _game.get_node("Gardirop") as W3GardiropUI
	var forms: Node = _game.get_node("Baki")
	await _wait(0.4)
	wardrobe.open()
	wardrobe._pick_skin(hero)
	_say(hero + " ve özel iz", _worn() == hero and p.trail == "nabiz")
	await _wait(1.8)
	await _save(hero + "_kabin", 4)
	wardrobe._pick_trail("")
	_say("iz kapatılır", p.trail.is_empty())
	wardrobe._pick_trail("nabiz")
	wardrobe.close()
	forms.toggle()
	await _save(hero + "_dallar", 12)
	forms.pick("istif")
	await _wait(0.6)
	await _save(hero + "_istif", 4)
	forms._end_cut()
	for id: String in W3Forms.LIST:
		_game.baki.wear(id)
		var expected := hero if id.is_empty() else hero + "_" + id
		_say("dal değişti " + expected, _worn() == expected and p.skin == hero)
		await get_tree().process_frame
	var loaded := W3Progress.new()
	loaded.on_disk = false
	loaded.restore(p.state())
	_say("kostüm, iz ve form kayıttan döndü", loaded.skin == hero and loaded.trail == "nabiz" and loaded.form == "obur")
	_game.enter_lane(0)
	var track := _game.lanes[0]
	var ahead := &"w3_right" if track.side > 0 else &"w3_left"
	Input.action_press(ahead)
	await _wait(0.8)
	await _save(hero + "_pist", 2)
	Input.action_release(ahead)
	var before := track.falls
	# 24 kare/sn'de tek adımda çukurun alt sınırını geç. Normal oyun girişini kullan.
	_game.player.position = track.spot(130.0, float(track.info.pit) - 4.0)
	_game.player.vel = Vector2(0, W3Player.FALL_LIMIT)
	_game.player.grounded = false
	_game.tick(1.0 / 24.0)
	_say("hızlı düşüş aynı pistte kayıt noktasına döndü", _game.lane == track and _game.player.position.is_equal_approx(track.home()))
	await _wait(0.16)
	await _save(hero + "_donus", 2)
	_say("düşüş bir kez sayıldı", track.falls == before + 1)
	_game.leave_lane()
	_game.leave_kat()
	for index in [3, 0, 2, 4, 5, 6]:
		_game.enter_kat(_game.rooms[index])
		await _wait(0.55)
		await _save(hero + "_" + _game.kat.id, 3)
		_game.leave_kat()
	for id: String in ["rem", "ram", "aldebaran", "reinhard", "gelgit", "kor", "tunc"]:
		wardrobe._pick_skin(id)
		_say("form başka kostümü değiştirmedi " + id, _worn() == id and p.form == "obur")
	_game.free()
	_game = null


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
	await _wait(0.6)
	var meeting := _game.get_node("Tanisma") as W3TanismaUI
	_say("film bitince Buldok üstümüze atlar", meeting.busy() and _game.held and GameManager.guide_open)
	await _tap(KEY_ESCAPE)
	await _wait(1.2)
	_say("[ESC] tanışmayı geçer, Buldok tuşları anlatır", not meeting.busy() and not get_tree().paused and not _game.held and guide.busy() and "w3_film" in GameManager.guide_seen)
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
	for layer: String in ["Tree", "Katalog"]:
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


# Koku sahnesi baştan sona gerçek tıklamayla; her satırın resmi çekilir. Araç bittiğinde kayda da bakar.
func _live_meeting() -> void:
	DirAccess.remove_absolute(W3Progress.PATH)
	GameManager.guide_seen.append_array(["w3_film", "w3_baki"])
	GameManager.guide_seen.erase("w3_birinci")
	_game = load("res://scenes/world3.tscn").instantiate()
	_view.add_child(_game)
	var meeting := _game.get_node("Tanisma") as W3TanismaUI
	await _wait(0.75)
	_say("yeni kayıtta kendiliğinden başlar, köpek koşar", meeting._phase == "kos" and _game.held)
	await _save("koku_00_kos", 1)
	var from := _game.player.position
	Input.action_press(&"w3_right")
	await _wait(0.7)
	Input.action_release(&"w3_right")
	_say("oyuncu yerinden kıpırdayamaz", _game.player.position == from and meeting._phase == "sahne")
	var shot := 0
	for i in 400:
		if meeting._phase != "sahne":
			break
		if meeting._who == "f":
			_say("birinci filmi oynar", meeting._film != null and meeting._film.playing)
			for k in 8:
				if meeting._who != "f":
					break
				await _wait(0.45)
				await _click(Vector2(320, 180))
			_say("film bitince konuşma sürer", meeting._who == "d")
			continue
		shot += 1
		var title := "koku_%02d_%s" % [shot, meeting._act if meeting._act != "" else W3TanismaUI.PAGES[meeting._page]]
		if W3TanismaUI.BEATS.has(meeting._act):
			var act := meeting._act
			await _wait(0.3)
			await _save(title, 1)
			while meeting._act == act:
				await get_tree().process_frame
			continue
		if meeting._act == "dene":
			await _save(title + "_0", 20)
			for k in W3TanismaUI.TRIES.size():
				await _click(Vector2(320, 180))
				await _save(title + "_%d" % (k + 1), 6)
				await _wait(0.35)
			_say("beş tıkta ilk kelime çıkar", meeting._try == 5)
			while meeting._act == "dene":
				await get_tree().process_frame
			continue
		var line := meeting._line
		await _wait(0.12)
		if meeting._talking():
			await _click(Vector2(320, 180))
			_say("ilk tık yazıyı tamamlar: " + line.left(24), meeting._line == line and not meeting._talking())
		if meeting._act == "derin":
			await _save(title, 1)
			while meeting._line == line:
				await get_tree().process_frame
			continue
		await _wait(0.5)
		await _save(title, 2)
		await _click(Vector2(320, 180))
	await _wait(1.0)
	var guide: Node = _game.get_node("Guide")
	_say("sahne biter, oyun açılır, Buldok tuşları anlatır (%d resim)" % shot, not meeting.busy() and not _game.held and not GameManager.guide_open and guide.busy())
	_say("köpek yerine döner", _game.stage.surface.dog.position.x == W3Surface.DOG_AT.x)
	await _save("koku_99_son", 10)
	_say("kayda yazılır", W3TanismaUI.ID in W3Progress.load_or_new().seen)
	_say("film ve sahne SİNEMA'da", "birinci" in _game.get_node("ReplayUI").seen_films() and guide.heard().any(func(item: Array) -> bool: return item[0] == W3TanismaUI.ID))
	guide._queue.clear()
	guide._line = ""
	guide.retell(W3TanismaUI.ID)
	await _wait(2.0)
	_say("SİNEMA'dan yeniden başlar", meeting.busy() and guide.busy())
	await _tap(KEY_ESCAPE)
	await _wait(1.0)
	_say("[ESC] geçer, ayarlar açılmaz", not meeting.busy() and not _game.held and not get_tree().paused)
	_game.free()
	_game = null
	DirAccess.remove_absolute(W3Progress.PATH)


# Her kural arenada gerçek karelerle oynanır. Katların karışımları tools/w3_kat_test.gd "hepsi" iledir.
func _live_mixes(slice := "0/1") -> void:
	var part := slice.split("/") if slice.contains("/") else PackedStringArray(["0", "1"])
	var turn := -1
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
		_game.progress.seen.append(W3Boss.SEEN)
		_game.arena.start()
		var full := _game.boss.max_hp
		await _brawl(900, true)
		_say("arena+%s: Boss %%%d" % [rule, int(100.0 * _game.boss.hp / full) if _game.boss != null else 0], _game.boss != null and _game.boss.hp < full)



func _brawl(steps: int, safe := false) -> void:
	_game.held = true
	_game.progress.boards["gol:" + str(W3Kats.fact("gol", "BOARD")[0].id)] = 18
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
	for action: String in ["_pay", "_times", "_next_door", "_all_rooms", "_rule", "_mixes", "_all_cards", "_pups", "_goals", "_shops", "_hatch", "_fight"]:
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
	_new_game(2)
	var p := _game.progress
	var guide: Node = _game.get_node("Guide")
	p.seen.clear()
	p.seen.append_array(["tanisma", "parkur", "kilik_ders"])
	p.boards.clear()
	p.wallet[1] = 60.0
	_place(1, W3Room.SHOP_AT)
	await _wait(0.4)
	_say("tezgâhın önünde yalnız kart çıkar, para gitmez", _game.prompt.get("id", "") == "shop" and p.wallet[1] >= 60.0)
	await _tap(KEY_E)
	await _wait(0.4)
	_say("[E] tezgâhı açar, oyun durur", _game.get_node("Tezgah").visible and _game.held)
	await _tap(KEY_E)
	await _wait(0.2)
	_say("ikinci [E] satın alır", p.wallet[1] < 60.0)
	await _tap(KEY_Q)
	await _wait(0.2)
	_say("[Q] kapatır", not _game.held and _game.kat == null)
	_place(1, W3Room.PLAY_AT)
	await _wait(0.3)
	await _tap(KEY_E)
	await _wait(0.3)
	_say("makinede [E] katı açar", _game.kat != null)
	await _wait(0.4)
	await _tap(KEY_SPACE)
	await _wait(0.8)
	var track := _game.lanes[0]
	_say("salondan parkura girilir", _game.kat == null and _game.lane == track)
	var ahead := &"w3_left" if track.side < 0 else &"w3_right"
	var home := &"w3_right" if track.side < 0 else &"w3_left"
	Input.action_press(ahead)
	for i in 900:
		await get_tree().process_frame
		if track.falls > 0:
			break
	Input.action_release(ahead)
	_say("kapıdan geçip çukura düşen geri döner, tur sürer", track.running and track.falls == 1 and _game.player.position.y < track.spot(0, -30).y)
	await _wait(0.6)
	_say("düştükten sonra tur iptal olmaz", track.running)
	track.stop = track.stops.size()
	_game.player.arrive(track.goal + Vector2(track.side * 40.0, 0))
	_game.player.move = 0.0
	Input.action_press(home)
	for i in 200:
		await get_tree().process_frame
		if p.laps[0] > 0:
			break
	Input.action_release(home)
	await _wait(0.4)
	await _save("pist_ilk_tur")
	for i in 1500:
		guide._age = 99.0
		await get_tree().process_frame
		if guide._tips.is_empty() and "hareket_duvar" in p.seen:
			break
	_say("ilk tur: kopya ve yeni hareket; Buldok araya girmez, oyun açık kalır", p.copies(0) >= 1 and p.can_move("duvar") and "ilk_tur" in p.seen and "hareket_duvar" in p.seen and not _game.held and guide._line == "")
	await _tap(KEY_Q)
	await _wait(0.4)
	_say("[Q] salona döndürür", _game.lane == null and _game.kat != null and _game.kat.id == "parkur")
	await _tap(KEY_Q)
	await _wait(0.4)
	_say("[Q] odaya döndürür", _game.kat == null and _game.here == _game.rooms[1])
	_new_game(W3Progress.COINS)
	p = _game.progress
	for item: Dictionary in W3Kats.fact("parkur", "BOARD"):
		p.boards["parkur:" + str(item.id)] = int(item.most)
	for i in W3Tracks.LIST.size():
		_fake_tape(i)
	for i in W3Tracks.LIST.size():
		track = _game.lanes[i]
		p.pastes = {"parkur": ["bulasma", "yuvarla", "buyume", "tekrar", "miknatis", "kavga"][i % 6]}
		p.form = ["istif", "hinc", "uyku", "kibir", "obur"][i % 5]
		_game.player.arrive(track.spot(-30.0, 0.0))
		ahead = &"w3_left" if track.side < 0 else &"w3_right"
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
		await _save("pist_%d" % i)
		Input.action_release(ahead)
		Input.action_release(&"w3_jump")
		_say("%s koşulur, %d kopya, ortalama %.1f ms, en yavaş %.1f ms" % [track.info.name, track.copies().size(), 5000.0 / frames, slowest], _game.lane == track and 5000.0 / frames < 20.0)



# Gardırop: defterden açılır, seçilen kılık giyilir, kayda geçer, oyun yeniden açılınca üstündedir.
func _live_wardrobe() -> void:
	DirAccess.remove_absolute(W3Progress.PATH)
	# Temiz profilde açılış filmi girmesin.
	GameManager.guide_seen.append_array(["w3_film", "w3_baki"])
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
	_say("sinema duraklatmadan açılır, film ve %d konuşma listelenir" % cinema._shelves[1].get_child_count(), cinema.visible and get_tree().paused and cinema._shelves[0].get_child_count() >= 1 and cinema._shelves[1].get_child_count() == W3Lines.ids().size())
	await _save("sinema")
	cinema._shelves[0].get_child(cinema._shelves[0].get_child_count() - 1).pressed.emit()
	await _wait(0.8)
	_say("kapak filmi oynar", cinema._film.playing)
	cinema._film.stop()
	# İlk satır koku sahnesidir: kendi ekranında oynar, [ESC] pencereyi geri getirir.
	cinema._shelves[1].get_child(0).pressed.emit()
	await _wait(1.6)
	var meeting := _game.get_node("Tanisma") as W3TanismaUI
	var met: bool = meeting.busy() and not cinema.visible
	await _tap(KEY_ESCAPE)
	await _wait(1.0)
	_say("koku sahnesi yeniden oynar, bitince pencere döner", met and not meeting.busy() and cinema.visible)
	for from_tree: bool in [false, true]:
		if from_tree:
			cinema.close()
			_game.get_node("Tree").toggle()
			_game.get_node("Tree")._cinema.pressed.emit()
			await _wait(0.2)
		cinema._shelves[1].get_child(1).pressed.emit()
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
	if a > 0.0:
		track.begin()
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


## Robotun bitirdiği tur gerçek oyunda yeniden koşulur, yol boyunca resim çekilir: kos_<parkur>. W3_KOS robotun kayıt dosyasıdır.
func _shoot_run(at: int) -> void:
	var saved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("W3_KOS")))
	_new_game(2)
	_game.progress.boards.clear()
	for i in W3Tracks.ORDER.slice(0, W3Tracks.turn(at)):
		_game.progress.laps[i] = 1
		_game.progress.best[i] = 30.0
	var track := _game.lanes[at] as W3TrackEk
	track.bare = true
	_game.player.position = track.spot(-20.0, 0.0)
	_game.player.face = track.side
	_game._find_room()
	_game.set_process(false)
	var me := _game.player as W3PlayerEk
	var count := 0
	for code: float in saved.codes:
		var action := int(code) % 6
		for step in 6:
			me.move = float(int(code) / 6 - 1) * float(track.side)
			me.climb = -1.0 if action == 2 else 0.0
			me.jump_pressed = action == 1 and step == 0
			me.jump_held = action == 3 or (action == 1 and step < 5)
			me.dash_pressed = action == 4 and step == 0
			me.delete_pressed = action == 5 and step == 0
			_game.tick(1.0 / 60.0)
			_game._move_camera(1.0 / 60.0)
			count += 1
			if count % 50 == 20:
				await _save("kos_%d_%02d" % [at, count / 50], 2)
	print("kos %d: düşüş %d, tur %d" % [at, track.falls, _game.progress.laps[at]])
	_game.set_process(true)


func _shoot(scene: String) -> void:
	if scene.begins_with("kos_"):
		await _shoot_run(int(scene.trim_prefix("kos_")))
		return
	if scene.begins_with("parkur_"):
		var at := int(scene.trim_prefix("parkur_"))
		_new_game(4)
		for i in W3Tracks.LIST.size():
			_game.progress.laps[i] = 1
			_game.progress.best[i] = 30.0
		var way: Array = W3Tracks.data(at).way
		for i in [0, 4, 8, 11, 14]:
			await _on_track(at, way[mini(i, way.size() - 1)][0], way[mini(i, way.size() - 1)][1], "%s_%d" % [scene, i])
		return
	match scene:
		"harita":
			for done: int in [0, 5, 11, 16]:
				_new_game(2)
				for i in W3Tracks.ORDER.slice(0, done):
					_game.progress.laps[i] = 1 + i % 4
					_game.progress.best[i] = float(W3Tracks.data(i).times[i % 2]) - 1.0
					_game.progress.golds[i] = i % 3 == 0
				if done > 4:
					_game.progress.put_pocket("zipla")
				_place(1, W3Room.PLAY_AT)
				_game.enter_kat(_game.rooms[1])
				await _wait(0.6)
				await _save("harita_%d" % done)
				_game.leave_kat()
		"cosku":
			# Parkurun coşkusu koşuda yaşanır; öbür katlarınki w3_kat_test'in "cosku" sözcüğünde.
			_new_game(2)
			for job: Dictionary in W3Progress.job_list("parkur").slice(0, 5):
				_game.work("parkur", job.id, 999.0)
			_game.enter_lane(0)
			var hud: Node = _game.find_children("*", "CanvasLayer", true, false).filter(func(node: Node) -> bool: return node.get_script() != null and (node.get_script() as Script).resource_path.ends_with("w3_hud_ui.gd"))[0]
			hud.set_process(false)
			for part in 5:
				for i in [150, 330, 420, 540, 120][part]:
					_game.tick(1.0 / 60.0)
					hud._process(1.0 / 60.0)
					if i % 20 == 0:
						await get_tree().process_frame
				await _save("cosku_%d" % part, 2)
		"huy":
			# Kuzu: huy, tepkime, kaynaşma kartı, kaynaşma anı, bütün kaynaşmış silahlar ve KATALOG'un TARİFLER sekmesi.
			_new_game(2)
			var dene: Node = _game.get_node("Dene")
			dene.open()
			dene._select("kuzu")
			await _save("huy_f2")
			dene.close()
			var only := OS.get_environment("W3_YALNIZ")
			for hand: String in ["kart", "tepki"] + W3Kats.fact("kuzu", "DEMOS").map(func(item: Dictionary) -> String: return item.id):
				if only != "" and hand not in only.split(","):
					continue
				dene.run("kuzu", "tarif:" + hand)
				await _wait(0.8)
				if hand == "kart":
					await _save("huy_kart", 2)
					_game.kat.pad.digit = 1
					await _wait(0.3)
					await _save("huy_an_1", 2)
					await _wait(0.75)
					await _save("huy_an_2", 2)
				else:
					for part in 3:
						await _wait(0.9 + 0.35 * part)
						if not _game.kat.hand.is_empty():
							_game.kat.wild_skip()
							await _wait(0.6)
						await _save("huy_%s_%d" % [hand.replace("+", "_"), part], 2)
			if only == "":
				_game.leave_kat()
				await _wait(0.2)
				var book: Node = _game.get_children().filter(func(node: Node) -> bool: return node is W3KatalogUI)[0]
				book.toggle()
				book.show_tab(1)
				await _wait(0.2)
				await _save("huy_katalog", 2)
				book._pick(24)
				book._goal = 600.0
				await _wait(0.5)
				await _save("huy_katalog_2", 2)
			dene.restore()
		"civi":
			# Piyango: kâğıt, el, bağ, kaynaşma anı, hazır tahtalar ve TARİFLER. W3_YALNIZ tahta seçer.
			_new_game(2)
			var dene: Node = _game.get_node("Dene")
			var only := OS.get_environment("W3_YALNIZ")
			for board: String in ["kart", "el", "evrim"] + W3Kats.fact("piyango", "DEMOS").map(func(item: Dictionary) -> String: return item.id):
				if only != "" and board not in only.split(","):
					continue
				dene.run("piyango", "tarif:" + board)
				await _wait(0.8)
				if board == "kart":
					await _save("civi_kart", 2)
					_game.kat.pad.digit = 1
					await _wait(0.4)
					_game.kat.pad.aim = Vector2(330, 176)
					await _wait(0.1)
					await _save("civi_yer", 2)
					_game.kat._nail(_game.kat._hold, Vector2(330, 176), true)
					_game.kat._hold = ""
					await _wait(0.3)
					await _save("civi_an_1", 2)
					await _wait(0.6)
					await _save("civi_an_2", 2)
				else:
					for part in 3:
						await _wait(0.8 + 0.5 * part)
						await _save("civi_%s_%d" % [board.replace("+", "_"), part], 2)
			if only == "":
				_game.kat.wild_skip()
				_game.kat._pins[0].kind = "karo+maca"
				_game.kat._pins[1].kind = "karo+kupa"
				_game.kat.demo("karo+maca")
				_game.kat._closest(Vector2(320, 205)).kind = "karo+kupa"
				_game.kat._deal_offer()
				await _wait(0.8)
				await _save("civi_son_kart", 2)
				_game.leave_kat()
				await _wait(0.2)
				var book: Node = _game.get_children().filter(func(node: Node) -> bool: return node is W3KatalogUI)[0]
				book.toggle()
				book.show_tab(1)
				book._goal = 9000.0
				await _wait(0.8)
				await _save("civi_katalog", 2)
			dene.restore()
		"hat":
			# Büfe: kargo, yer seçme, kaynaşma anı, hazır hatlar, TARİFLER. W3_YALNIZ hat seçer.
			_new_game(2)
			var dene: Node = _game.get_node("Dene")
			var only := OS.get_environment("W3_YALNIZ")
			for board: String in ["kart", "sira"] + W3Kats.fact("bufe", "DEMOS").map(func(item: Dictionary) -> String: return item.id):
				if only != "" and board not in only.split(","):
					continue
				dene.run("bufe", "tarif:" + board)
				await _wait(0.9)
				if board == "kart":
					await _save("hat_kart", 2)
					_game.kat.hat.hold = "buzluk"
					for i in 3:
						_game.kat.pad.aim = _game.kat.hat.slot_at(0)
						await _wait(0.05)
					await _save("hat_yer", 2)
					_game.kat.hat.place("buzluk", 0)
					_game.kat.hat.offer.clear()
					_game.kat.hat.hold = ""
					await _wait(0.8)
					await _save("hat_an", 2)
				else:
					for part in 4:
						for guest: Dictionary in _game.kat._line.duplicate():
							if _game.kat._waiting(guest) and part % 2 == 0:
								_game.kat.hat.send(guest, 1.0, true, _game.kat.hat._plain_items(guest), Vector2(262, 264))
								break
						await _wait(0.45)
						await _save("hat_%s_%d" % [board, part], 2)
			if only == "" or "katalog" in only:
				_game.leave_kat()
				await _wait(0.2)
				var book: Node = _game.get_children().filter(func(node: Node) -> bool: return node is W3KatalogUI)[0]
				book.toggle()
				book.show_tab(1)
				book._goal = 9000.0
				await _wait(0.8)
				await _save("hat_katalog", 2)
			dene.restore()
		"kilif":
			# Poligon: numara, silah balonları, bantlama anı, hazır kılıflar, on özel atış, TARİFLER. W3_YALNIZ kılıf seçer.
			_new_game(4)
			var dene: Node = _game.get_node("Dene")
			var only := OS.get_environment("W3_YALNIZ")
			for board: String in ["numara", "balon", "bant"] + W3Kats.fact("poligon", "DEMOS").map(func(item: Dictionary) -> String: return item.id):
				if only != "" and board not in only.split(","):
					continue
				dene.run("poligon", "tarif:" + board)
				await _wait(0.9)
				var kat: Node2D = _game.kat
				if board in ["balon", "bant"]:
					await _save("kilif_" + board, 2)
					if board == "bant":
						kat.dolap.take(kat.dolap.offer[0])
						await _wait(0.35)
						await _save("kilif_an_0", 2)
						await _wait(0.5)
						await _save("kilif_an_1", 2)
					continue
				if board == "ozel":
					for key: String in kat.dolap.SPECIALS:
						kat.dolap.tour.clear()
						kat.dolap.mag.clear()
						kat.dolap._acts.clear()
						for i in 5:
							var foe: Object = kat._spawn(["cikti", "parmak", "tebrik"][i % 3])
							foe.x = -380.0 + i * 190.0
							foe.y = 0.0
							foe.z = 3.2 + (i % 3) * 0.8
						kat.dolap.fire_special(key, Vector2(330, 185), true)
						for part in 2:
							await _wait(0.3)
							await _save("kilif_ozel_%s_%d" % [kat.dolap.last_special, part], 2)
					continue
				for i in 3:
					kat.dolap.draw_gun(i)
					for n in 45:
						kat.bot(1.0 / 60.0)
						kat.dolap.mag.clear()
						_game.tick_kat(1.0 / 60.0)
					kat.pad.fire = true
					for n in 4:
						_game.tick_kat(1.0 / 60.0)
					await _save("kilif_%s_%d" % [board, i], 2)
			if only == "" or "katalog" in only:
				_game.leave_kat()
				await _wait(0.2)
				var book: Node = _game.get_children().filter(func(node: Node) -> bool: return node is W3KatalogUI)[0]
				book.toggle()
				book.show_tab(1)
				for part in 2:
					book._at = book._items.find_custom(func(item: Dictionary) -> bool: return item.name == ["KESKİN", "KARPUZ"][part])
					book._goal = book.ROW * maxi(0, book._at - 1)
					await _wait(0.8)
					await _save("kilif_katalog_%d" % part, 2)
			dene.restore()
		"dene":
			# F2 paneli gerçek tuş ve tıklamayla: aç, ÇILDIRT'a bas, Boss'a git, KAYDIMA DÖN.
			_new_game(1)
			await _wait(0.3)
			var kept := JSON.stringify(_game.progress.state().wallet)
			for step: Array in [["", "dene_panel"], ["DEV MADENİ", "dene_maden"], ["ÇILDIRT:3", "dene_cildir"], ["FORM 3", "dene_boss"], ["KAYDIMA DÖN", "dene_son"]]:
				if step[0] != "":
					_press_button(step[0])
					await _wait(4.0 if step[0].begins_with("ÇILDIRT") else 1.2)
				if step[1] in ["dene_panel", "dene_cildir", "dene_boss", "dene_son"] and step[0] != "":
					await _save(step[1])
				if not _game.get_node("Dene").visible and step[1] != "dene_son":
					var key := InputEventKey.new()
					key.keycode = KEY_F2
					key.pressed = true
					_view.push_input(key)
					await _wait(0.1)
				if step[1] in ["dene_panel", "dene_maden"]:
					await _save(step[1])
			print("dene: kayıt ", "geri geldi" if JSON.stringify(_game.progress.state().wallet) == kept and not _game.get_node("Dene").trying() else "GELMEDİ")
		"tezgah":
			for i in W3Progress.COINS:
				_new_game(i + 1)
				_game.progress.met_baki = true
				_game.progress.memories = 60.0
				_game.progress.feats[W3Progress.rooms()[i].id] = 999.0
				_game.progress.wallet[i] = 400.0
				_game.open_shop(W3Progress.rooms()[i].id)
				_game.get_node("Tezgah")._at = 7
				await _save("tezgah_%d" % i)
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
		"dersler":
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
		"boss_ara":
			var kept: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("user://oyuncu.json"))
			_new_game(W3Progress.COINS)
			_game.progress.restore(kept)
			_game.rebuild()
			for at: int in [6, 10, 14, 18]:
				_place(at, W3Room.PLAY_AT)
				_run(1.0)
				await _save("ara_%d" % at)
				_place(at, W3Room.DEEP_AT - 20.0)
				_run(1.0)
				await _save("ara_%d_b" % at)
			for i in 90:
				_game.player.position = Vector2(0, W3Progress.rooms()[14].floor_y())
				_game.player.vel = Vector2.ZERO
				_game.player.climbing = true
				_game._look = _game._aim_camera()
				await get_tree().process_frame
			await _save("ara_kuyu", 2)
		"kuyu":
			_new_game(2, 5)
			_game.player.position = Vector2(12, _game.shaft.depth)
			_run(0.3)
			await _save(scene)
		"delik", "dip":
			_new_game(4 if scene == "delik" else W3Progress.COINS)
			_game.progress.steps = W3Progress.steps_above(4 if scene == "delik" else W3Progress.COINS)
			_game.progress.hatch_open = true
			_game.progress.boss_wins = 1
			_game.shaft.depth = _game.shaft.target()
			_game.rebuild()
			_game.player.position = Vector2(-60, _game.arena.data.floor_y()) if scene == "delik" else Vector2(20, _game.shaft.depth)
			_run(0.4)
			await _save(scene)
		"kapi":
			_new_game(1, 0)
			_game.player.position = Vector2(12, _game.shaft.depth)
			_run(0.3)
			await _save("is_karti")
			for i in 3:
				_game.work("gol", W3Progress.job_list("gol")[i * 2].id, 99.0)
			_game.work("gol", "gurk", 1.0)
			_game.player.position = Vector2(12, _game.shaft.depth)
			_run(0.3)
			await _save("basamak_karti")
			_game.enter_kat(_game.rooms[0])
			await _wait(0.4)
			for step: Array in [["kat", 4.0, "is_ilerledi"], ["kat", 9.0, "is_bitti"], ["temiz", 99.0, "yol_acildi"], ["aranan", 99.0, ""], ["tur", 99.0, "fis_bitti"]]:
				_game.work("gol", step[0], step[1])
				await _wait(0.9)
				if step[2] != "":
					await _save(step[2])
				await _wait(2.2)
			_game.leave_kat()
			_game.progress.steps = W3Progress.leg_steps(0)
			_game.shaft.depth = _game.shaft.target()
			_game.rebuild()
			_game.player.position = Vector2(12, _game.shaft.depth)
			_run(0.3)
			await _save("kapi_karti")
		"kapi_boya":
			# Sıradaki kapıyı derin Boss tutuyor: önce uyarı, sonra fiyat.
			_new_game(7)
			_game.progress.steps = W3Progress.steps_above(7)
			_game.progress.hatch_open = true
			_game.progress.boss_wins = 1
			_game.shaft.depth = _game.shaft.target()
			_game.rebuild()
			_game.player.position = Vector2(20, _game.shaft.depth)
			_run(0.4)
			await _save("kapi_boya")
			_game.progress.deep_wins["basyapit"] = 1
			_run(0.2)
			await _save("kapi_boya_acik")
		"oda_0", "oda_1", "oda_2", "oda_3", "oda_4", "oda_5", "oda_6", "oda_7", "oda_8", "oda_9", "oda_10", "oda_11", "oda_12", "oda_13", "oda_14", "oda_15", "oda_16", "oda_17", "oda_18":
			var at := int(scene.trim_prefix("oda_"))
			_new_game(at + 1)
			_place(at, W3Room.PLAY_AT)
			_run(1.0)
			await _save(scene)
			_place(at, 74.0)
			_run(0.4)
			await _save(scene + "_pano")
		"kilitli":
			_new_game(1, 9)
			_game.player.position = Vector2(20, _game.shaft.depth)
			_run(1.0)
			await _save(scene)
		"yapis":
			_new_game(2)
			_place(1, W3Room.SLOT_AT)
			_game.set_rule(_game.rooms[1], "tekrar")
			_run(0.4)
			await _save(scene)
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
			_game.progress.seen.append(W3Boss.SEEN)
			_game.arena.start()
			_game.arena.hearts = 999
			var foe := _game.boss
			# Gerçek fare araya girmesin: adımı bu araç atar.
			_game.set_process(false)
			if scene == "ofke":
				for i in 2:
					foe.page = i
					foe._close_cut()
				foe.hp = foe.max_hp * foe.page_top()
			_act(2.8)
			foe._enter(W3Boss.Move.REST)
			foe.clock = -99.0
			foe.shots.clear()
			foe.cuts = 5.0
			foe.position.x = 60.0
			for i in 4:
				foe.shoot(["ileri", "el", "cubuk", "ileri"][i] if scene == "boss" else "laf", Vector2(-250.0 + 62.0 * i, foe.ground() - 40.0 - 26.0 * i), 0.0, {"way": 1.0, "still": true, "frame": i * 2 if scene == "ofke" else 0})
			_act(0.1)
			await _save(scene)
			foe.read(Vector2(-290, foe.ground() - 24.0), true)
			foe.read(Vector2(-20, foe.ground() - 134.0), true)
			await _save(scene + "_nisan")
			foe.read(foe.mouse, false)
			_act(0.35)
			await _save(scene + "_kesik")
			_act(1.0)
			if scene == "boss":
				foe.speak("saldiri")
				_act(1.2)
				await _save("boss_soz")
				foe.hurt(1e9, Vector2.UP)
				_act(0.8)
				foe.read(foe.position + Vector2(30, -90), true)
				foe.read(foe.position + Vector2(84, 40), true)
				await _save("boss_pencere_nisan")
				foe.read(foe.mouse, false)
				_act(1.0)
				foe.slice(foe.position + Vector2(-100, 0), foe.position + Vector2(-20, -70))
				_act(1.0)
				foe.slice(foe.position + Vector2(-80, 62), foe.position + Vector2(60, 38))
				_act(3.6)
				await _save("boss_yamali")
				foe._enter(W3Boss.Move.ROBOT)
				_act(1.0)
				await _save("boss_robot")
				foe._answer(true, foe.boxes[0].at)
				foe._enter(W3Boss.Move.DRAG)
				_act(1.7)
				await _save("boss_kopyalar")
				foe._enter(W3Boss.Move.REST)
				foe.clock = -99.0
				foe._cast("sozlesme", 0)
				foe._cast("cerez", 0)
				_act(1.9)
				await _save("boss_sozlesme")
			if scene == "ofke":
				for id: String in ["laf", "hata", "kablo", "isin"]:
					foe.shots.clear()
					foe._cast(id, 1)
					_act(1.35)
					await _save("ofke_" + id)
				foe.shots.clear()
				foe._enter(W3Boss.Move.DASH)
				_act(0.35)
				await _save("ofke_atil")
				foe._enter(W3Boss.Move.STUCK)
				_act(1.0)
				await _save("ofke_99")
				foe.finish()
				_act(1.5)
				await _save("ofke_son")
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
		"katalog":
			_new_game(4)
			var p := _game.progress
			p.met_baki = true
			p.memories = 20.0
			for data in W3Progress.rooms().slice(0, 4):
				p.feats[data.id] = 60.0
				for job: Dictionary in W3Progress.job_list(data.id).slice(0, 5):
					p.jobs[data.id + ":" + str(job.id)] = ceilf(float(job.need) * (1.0 if job.id.length() % 2 == 0 else 0.4))
				for item: Dictionary in W3Kats.fact(data.id, "BOARD").slice(0, 9):
					p.boards[data.id + ":" + str(item.id)] = 1
				for item: Dictionary in W3Kats.fact(data.id, "DEX").slice(0, 7):
					p.dex[data.id + ":" + str(item.id)] = 2
			p.laps[0] = 1
			p.laps[1] = 1
			p.found.assign(W3Rules.all_mixes().slice(0, 9))
			var ui := _game.get_node("Katalog") as W3KatalogUI
			ui.toggle()
			for i in ui._tabs.size():
				ui.show_tab(i)
				await _save("katalog_%d" % i)
