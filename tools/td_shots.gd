extends Node
# World 2'yi gerçek tıklama olaylarıyla oynar ve ekran görüntüsü alır. Kaydı ezmemek için APPDATA'yı geçici klasöre yönlendirin:
#   Godot.exe --audio-driver Dummy --path . res://tools/td_shots.tscn -- <çıktı klasörü> [oyun,defter,diyarlar,film | gecis]
# Oyun bir SubViewport içinde çalışır: olaylar oraya itilir, bilgisayarın gerçek faresine dokunulmaz.

const SCALE := 2

var out := ""
var parts: PackedStringArray = []
var view := SubViewport.new()
var game: TdGame
var _failed := 0


func _ready() -> void:
	if "sloppy_sim" not in OS.get_user_data_dir().replace("\\", "/"):
		push_error("Guvenlik: APPDATA 'sloppy_sim' iceren gecici bir klasor olmali.")
		get_tree().quit(1)
		return
	var words := OS.get_cmdline_user_args()
	out = words[0]
	parts = words[1].split(",") if words.size() > 1 else PackedStringArray(["oyun", "defter", "diyarlar", "film"])
	view.size = Vector2i(640, 360) * SCALE
	view.size_2d_override = Vector2i(640, 360)
	view.size_2d_override_stretch = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.handle_input_locally = true
	add_child(view)
	_play.call_deferred()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _snap(id: String) -> void:
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(out.path_join(id + ".png"))


func _move(at: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = at * SCALE
	event.global_position = event.position
	view.push_input(event)


func _click(at: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	_move(at)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = button
		event.pressed = down
		event.position = at * SCALE
		event.global_position = event.position
		view.push_input(event)
		await get_tree().process_frame


func _press(action: StringName) -> void:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			for down in [true, false]:
				var press: InputEventKey = event.duplicate()
				press.pressed = down
				view.push_input(press)
				await get_tree().process_frame
			return


func _check(ok: bool, what: String) -> void:
	print("  ", "tamam " if ok else "HATA  ", what)
	if not ok:
		_failed += 1


func _middle(control: Control) -> Vector2:
	return control.get_global_transform_with_canvas() * (control.size * 0.5)


func _play() -> void:
	GameManager.reset_save()
	GameManager.chapter2_unlocked = true
	seed(5)
	if "gecis" in parts:
		await _travel()
		print("BİTTİ, hata: ", _failed)
		get_tree().quit(1 if _failed > 0 else 0)
		return
	_open_game()
	await _wait(0.6)
	var guide: CanvasLayer = game.get_node("Guide")
	if "defter" in parts:
		await _wait(2.4)
		_check(GameManager.guide_open, "ilk girişte Bittekin karşılar")
		await _snap("01_karsilama")
	for topic: String in guide.Talk.TOPICS:
		if topic not in GameManager.guide_seen:
			GameManager.guide_seen.append(topic)
	guide.cancel()
	guide.muted = true
	await _wait(0.4)
	if "defter" in parts:
		await _tree()
	if "oyun" in parts:
		await _first_run()
	if "diyarlar" in parts:
		await _boards()
	if "film" in parts:
		await _films(guide)
	print("BİTTİ, hata: ", _failed)
	get_tree().quit(1 if _failed > 0 else 0)


# World 1 -> World 2 -> World 1, kayıt ve kayıt silme. Gerçek sahne değişimiyle.
func _travel() -> void:
	get_tree().current_scene = null
	GameManager.guide_seen.append_array(["intro", "hurda_giris"])
	GameManager.open_chapter(GameManager.CHAPTER_2)
	await _wait(1.0)
	var here := get_tree().current_scene as TdGame
	_check(here != null and here.phase == TdGame.Phase.HUB, "World 2 sahnesi açılır")
	_check(GameManager.current_world.resource_path.ends_with("chapter_2.tres"), "tema World 2 olur")
	here.progress.scrap = 777.0
	here.progress.save()
	GameManager.open_chapter(GameManager.CHAPTER_1)
	await _wait(1.0)
	_check(get_tree().current_scene != null and not get_tree().current_scene is TdGame, "World 1'e dönülür")
	_check(GameManager.current_world.resource_path.ends_with("chapter_1.tres"), "tema World 1'e döner")
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("70_menu.png"))
	GameManager.open_chapter(GameManager.CHAPTER_2)
	await _wait(1.0)
	here = get_tree().current_scene as TdGame
	_check(here != null and here.progress.scrap == 777.0, "World 2 kaydı geri gelir")
	GameManager.reset_save()
	await _wait(1.2)
	_check(not get_tree().current_scene is TdGame, "kayıt silinince ana menüye dönülür")
	_check(not FileAccess.file_exists(TdProgress.PATH), "World 2 kaydı da silinir")


func _open_game() -> void:
	game = load("res://scenes/world2.tscn").instantiate()
	view.add_child(game)


func _tree() -> void:
	var tree: CanvasLayer = game.get_node("Tree")
	await _snap("02_defter_bos")
	game.progress.scrap = 400.0
	game.changed.emit()
	await _wait(0.2)
	await _click(_middle(tree._cards["tornavida"].button if tree._cards["tornavida"] is Dictionary else tree._cards["tornavida"]))
	await _wait(0.3)
	_check(game.progress.level_of("tornavida") == 1 and game.progress.scrap == 395.0, "karta tıklayınca Hurda ile alınır")
	await _snap("03_defter_ilk")
	for id in ["dayi_hasar", "fan_hasar", "k_stajyer", "hurda_1", "can_1", "imlec_1", "hiz_1"]:
		game.progress.buy(TdProgress.card(id))
	game.changed.emit()
	await _wait(0.4)
	await _snap("04_defter_acik")
	game.progress.cleared = 5
	for card: UpgradeData in TdProgress.pool("cards"):
		game.progress.levels[card.id] = card.max_level if card.min_prestige < 3 else 1
	game.progress.recount()
	game.changed.emit()
	for i in 6:
		tree._zoom_center(-1)
	await _wait(0.6)
	await _snap("05_defter_dolu")
	game.progress.cleared = 0
	game.progress.levels.clear()
	game.progress.recount()
	game.progress.scrap = 0.0
	game.changed.emit()


func _first_run() -> void:
	var hud: CanvasLayer = game.get_node("Hud")
	var tree: CanvasLayer = game.get_node("Tree")
	await _click(_middle(tree._start_button))
	_check(game.phase == TdGame.Phase.PLAY, "YENİ TUR düğmesi turu başlatır")
	await _wait(0.4)
	await _click(_middle(hud._slots[0]))
	_check(game.holding == 0, "kule kartı ele alınır")
	_move(game.board.data.sockets[2])
	await _wait(0.2)
	await _snap("10_kule_elde")
	await _click(game.board.data.sockets[2])
	_check(game.towers[2] != null and game.towers[2].data.id == "dayi", "sokete tıklayınca kule kurulur")
	await _click(game.board.data.sockets[5])
	_check(game.selected == 5, "boş soket seçilir")
	await _click(_middle(hud._slots[1]))
	_check(game.towers[5] != null and game.towers[5].data.id == "fan", "önce soket sonra kart da kurar")
	await _click(game.board.data.sockets[2])
	await _wait(0.3)
	await _snap("11_kule_notu")
	game.money = 500
	game.changed.emit()
	await _click(_middle(hud._raise))
	_check(game.towers[2].level == 2, "yükseltme düğmesi çalışır")
	await _click(Vector2(320, 60), MOUSE_BUTTON_RIGHT)
	await _click(game.board.data.sockets[5])
	var purse := game.money
	await _click(_middle(hud._sell))
	_check(game.towers[5] == null and game.money == purse + 60, "satış ilk dalgadan önce tam iade")
	await _click(Vector2(320, 60), MOUSE_BUTTON_RIGHT)
	await _press(&"start")
	_check(game.wait_left <= 0.0, "başlat tuşu dalgayı erken çağırır")
	await _wait(3.0)
	await _snap("12_ilk_dalga")
	if not game.enemies.is_empty():
		var before := game.enemies[0].hp
		var foe := game.enemies[0]
		await _click(foe.position)
		await _wait(0.1)
		_check(not is_instance_valid(foe) or foe.hp < before, "imleç slopa vurur")
	await _click(_middle(hud._speed))
	_check(game.speed == 2, "hız düğmesi x2 yapar")
	await _press(&"pause")
	await _wait(0.4)
	_check(get_tree().paused, "Esc oyunu durdurur")
	await _snap("13_ayarlar")
	await _press(&"pause")
	await _wait(0.3)
	_check(not get_tree().paused, "Esc oyunu sürdürür")
	game.sell(2)
	game.heat = 70.0
	await _wait(0.2)
	Engine.time_scale = 6.0
	var limit := Time.get_ticks_msec() + 25000
	while game.phase == TdGame.Phase.PLAY and Time.get_ticks_msec() < limit:
		await get_tree().process_frame
	Engine.time_scale = 1.0
	_check(game.phase == TdGame.Phase.LOST, "savunmasız diyar mavi ekran verir")
	await _wait(2.0)
	await _snap("14_mavi_ekran")
	var result: CanvasLayer = game.get_node("Result")
	await _click(_middle(result._go))
	await _wait(0.3)
	_check(game.phase == TdGame.Phase.HUB and game.progress.scrap > 0.0, "deftere dönülür, Hurda durur")
	await _snap("15_defter_donus")


# Her diyarın kalabalık hali ve Boss'u.
func _boards() -> void:
	game.speed = 1
	game.progress.cleared = 5
	for card: UpgradeData in TdProgress.pool("cards"):
		game.progress.levels[card.id] = 1 if card.effect_type != "tekrar" else 0
	game.progress.recount()
	for index in 5:
		game.select_board(index)
		game.start_run()
		game.money = 9000
		var shop := game.shop()
		for i in game.towers.size():
			game.build(shop[(i * 2 + index) % shop.size()], i)
			for k in i % 3:
				game.upgrade(i)
		game.wave = 7
		game.heat_max = 1.0e9
		game.call_early()
		await _wait(5.5)
		await _snap("2%d_diyar" % index)
		for foe in game.enemies:
			foe.alive = false
		game._queue.clear()
		game.wave = 9
		game.wait_left = 1.0
		game.call_early()
		game._queue = game._queue.filter(func(item: Dictionary) -> bool: return item.data.quirk == TdEnemyData.Trait.BOSS)
		await _wait(0.9)
		await _snap("3%d_boss_karti" % index)
		var limit := Time.get_ticks_msec() + 5000
		while game.boss == null and Time.get_ticks_msec() < limit:
			await get_tree().process_frame
		if game.boss != null:
			game.boss.gone = game.board.length(game.boss.path) * 0.4
			game.boss.max_hp *= 1000.0
			game.boss.hp = game.boss.max_hp * 0.74
			game.boss._timer = 0.2
			await _wait(2.1)
			await _snap("4%d_boss" % index)
			game.hit(game.boss, game.boss.hp * 50.0)
		game._queue.clear()
		for foe in game.enemies:
			foe.alive = false
		limit = Time.get_ticks_msec() + 4000
		while game.phase == TdGame.Phase.PLAY and Time.get_ticks_msec() < limit:
			await get_tree().process_frame
		_check(game.phase == TdGame.Phase.WON, "%d. diyar Boss'tan sonra kazanılır" % (index + 1))
		await _wait(1.6)
		if index in [0, 4]:
			await _snap("5%d_zafer" % index)
		game.get_node("Result").hide()
		game.return_to_hub()


func _films(guide: CanvasLayer) -> void:
	for id in ["dogus", "found_1", "found"]:
		guide.watch([id])
		var film: Control = guide._film
		var shot := 0
		var last := -1
		var limit := Time.get_ticks_msec() + 36000
		while film.playing and Time.get_ticks_msec() < limit:
			if film._shot != last and film._t > film._length * 0.72:
				last = film._shot
				await _snap("6_%s_%d" % [id, shot])
				shot += 1
			await get_tree().process_frame
		_check(shot >= 2, "film oynar: %s, %d plan" % [id, shot])
		guide.cancel()
		await _wait(0.2)
