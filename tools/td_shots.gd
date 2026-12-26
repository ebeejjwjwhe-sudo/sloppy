extends Node
# World 2'yi gerçek tıklama olaylarıyla oynar ve ekran görüntüsü alır. Kaydı ezmemek için APPDATA'yı geçici klasöre yönlendirin:
#   Godot.exe --audio-driver Dummy --path . res://tools/td_shots.tscn -- <çıktı klasörü> [ders,ders2,lobi,iade,oyun,defter,diyarlar,olaylar,halis,film,katalog,evrim | gecis | deneme] [olay adları: yagmur,goz]
# Oyun bir SubViewport içinde çalışır: olaylar oraya itilir, bilgisayarın gerçek faresine dokunulmaz.

const SCALE := 2
const CENTER_X := TdGame.CENTER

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
	parts = words[1].split(",") if words.size() > 1 else PackedStringArray(["oyun", "defter", "diyarlar", "olaylar", "halis", "film"])
	if "deneme" in parts:
		view.free()
		_preview.call_deferred()
		return
	view.size = Vector2i(640, 360) * SCALE
	view.size_2d_override = Vector2i(640, 360)
	view.size_2d_override_stretch = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.handle_input_locally = true
	add_child(view)
	_play.call_deferred()


# Kayıtsız, etkileşimli ilk tur. Deneme penceresi birinci vinçte oyuncuyu bekler.
func _preview() -> void:
	const AdminLock := preload("res://scripts/admin_lock_ui.gd")
	if not AdminLock.unlocked:
		get_tree().quit(1)
		return
	get_window().title = "Sloppy / World 2 - Hurdalık (ayrı deneme)"
	game = preload("res://scenes/world2.tscn").instantiate()
	game.progress = TdProgress.new()
	game.progress.on_disk = false
	add_child(game)
	var guide := game.get_node_or_null("Guide")
	if guide != null:
		guide.muted = true
		game.get_node("Lesson").muted = true
	game.start_run()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


# Açılışta kareler yavaş akar, sabit süre yetmeyebilir.
func _until(done: Callable, seconds := 10.0) -> void:
	var limit := Time.get_ticks_msec() + int(seconds * 1000.0)
	while not done.call() and Time.get_ticks_msec() < limit:
		await get_tree().process_frame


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
	# Dersin iki yarısı ve defter turu ayrı süreçlerde aynı anda koşabilir.
	if "ders" in parts:
		await _lesson(guide, 0, 5)
	if "ders2" in parts:
		await _lesson(guide, 5, 10)
	if "lobi" in parts:
		await _lobby(guide)
		guide = game.get_node("Guide")
	if "defter" in parts:
		await _until(func() -> bool: return guide._film.playing)
		await _wait(0.8)
		_check(GameManager.guide_open and guide._film.playing, "ilk girişte yalnız film oynar")
		await _snap("01_karsilama")
	for topic: String in guide.Talk.TOPICS:
		if topic not in GameManager.guide_seen:
			GameManager.guide_seen.append(topic)
	guide.cancel()
	guide.muted = true
	await _wait(0.4)
	if "iade" in parts:
		await _raid()
	if "element" in parts:
		await _elements()
	if "defter" in parts:
		await _tree()
	if "oyun" in parts:
		await _first_run()
	if "diyarlar" in parts:
		await _boards()
	if "olaylar" in parts:
		await _events()
	if "kablo" in parts:
		await _cellar_and_cable()
	if "halis" in parts:
		await _halis(guide)
	if "film" in parts:
		await _films(guide)
	if "katalog" in parts:
		await _index_ui()
	if "evrim" in parts:
		await _evolved()
	if "sinema" in parts:
		await _cinema(guide)
	print("BİTTİ, hata: ", _failed)
	get_tree().quit(1 if _failed > 0 else 0)


# Sinema penceresi World 2'de: film kendi içinde, Halis'in konusu oyunun içinde oynar.
func _cinema(guide: CanvasLayer) -> void:
	var cinema: CanvasLayer = game.get_node("ReplayUI")
	game.get_node("Tree")._cinema.pressed.emit()
	await _wait(0.2)
	_check(cinema.visible and get_tree().paused and cinema._shelves[0].get_child_count() >= 4 and cinema._shelves[1].get_child_count() == guide.Talk.TOPICS.size() - 1, "sinema ağaçtan açılır, görülenler listelenir")
	await _snap("sinema")
	cinema._shelves[0].get_child(0).pressed.emit()
	await _wait(0.8)
	_check(cinema._film.playing, "film oynar")
	cinema._film.stop()
	cinema._shelves[1].get_child(guide.heard().find_custom(func(item: Array) -> bool: return item[0] == "halis_bataklik")).pressed.emit()
	await _wait(0.5)
	_check(not cinema.visible and guide._stage.visible and not get_tree().paused, "Halis yeniden anlatır")
	await _snap("sinema_halis")
	guide._finish()
	await _wait(0.3)
	_check(cinema.visible, "bitince pencere döner")
	cinema.close()
	_check(not get_tree().paused and not GameManager.guide_open and not GameManager.bit_show, "kapanınca kilit kalmaz")


# World 1 -> World 2 -> World 1, kayıt ve kayıt silme. Gerçek sahne değişimiyle.
func _travel() -> void:
	get_tree().current_scene = null
	GameManager.guide_seen.append_array(["intro", "halis_giris"])
	GameManager.open_chapter(GameManager.CHAPTER_2)
	await _wait(1.0)
	var here := get_tree().current_scene as TdGame
	_check(here != null and here.phase == TdGame.Phase.HUB, "World 2 sahnesi açılır")
	# Kapak açıldıysa defterdeki düğme World 3'e geçirir; oradan yine buraya dönülür.
	here.progress.cleared = TdProgress.pool("boards").size()
	here.progress.save()
	here.changed.emit()
	here.get_node("Tree")._exit.pressed.emit()
	await _wait(1.5)
	_check(get_tree().current_scene is W3Game, "MASAÜSTÜNE ÇIK World 3'ü açar")
	GameManager.guide_open = false
	GameManager.open_chapter(GameManager.CHAPTER_2)
	await _wait(1.0)
	here = get_tree().current_scene as TdGame
	_check(here != null and here.progress.cleared == 5, "World 3'ten World 2'ye dönülür, kayıt durur")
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
	var price := game.progress.cost(TdProgress.card("tornavida"))
	await _click(_middle(tree._cards["tornavida"].button if tree._cards["tornavida"] is Dictionary else tree._cards["tornavida"]))
	await _wait(0.3)
	_check(game.progress.level_of("tornavida") == 1 and game.progress.scrap == 400.0 - price, "karta tıklayınca Hurda ile alınır")
	await _snap("03_defter_ilk")
	for id in ["dayi_hasar", "fan_hasar", "k_stajyer", "hurda_1", "lehim_1", "imlec_1", "hiz_1", "vinc_kalite"]:
		game.progress.buy(TdProgress.card(id))
	game.changed.emit()
	await _wait(0.4)
	await _snap("04_defter_acik")
	_check(not tree._exit.is_visible_in_tree(), "diyarlar bitmeden MASAÜSTÜNE ÇIK gizlidir")
	game.progress.cleared = 5
	for card: UpgradeData in TdProgress.pool("cards"):
		game.progress.levels[card.id] = card.max_level if card.min_prestige < 3 else 1
	game.progress.recount()
	game.changed.emit()
	for i in 6:
		tree._zoom_center(-1)
	await _wait(0.6)
	await _snap("05_defter_dolu")
	_check(tree._exit.is_visible_in_tree(), "son diyar temizlenince MASAÜSTÜNE ÇIK görünür")
	game.progress.cleared = 0
	game.progress.levels.clear()
	game.progress.recount()
	game.progress.scrap = 0.0
	game.changed.emit()


func _tower(ids: Array) -> void:
	for floor_ in game.floors:
		floor_.queue_free()
	game.floors.clear()
	for id: String in ids:
		game.insert(game.floors.size(), TdProgress.floor_of(id), 2)


# Element katları gerçek tıklamalarla: vinç ipucu, ısıtma, kaynaştırma, düşman atışı, hedef önceliği.
func _elements() -> void:
	var hud: CanvasLayer = game.get_node("Hud")
	var tree: CanvasLayer = game.get_node("Tree")
	await _click(_middle(tree._start_button))
	await _wait(1.0)
	game._auto_wait = INF
	game.spells.deck = ["rezistans", "damacana", "aku"]
	_tower(["damacana", "dayi", "rezistans"])
	game.offers.clear()
	for id: String in ["aku", "damacana", "rezistans"]:
		game.offers.append({"data": TdProgress.floor_of(id), "level": 1})
	await _wait(0.6)
	_move(game.hook_point(0) + Vector2(0, 25))
	await _wait(0.2)
	await _snap("element_vinc")
	await _click(game.hook_point(0) + Vector2(0, 25))
	await _wait(0.1)
	_check(game.hand.get("data") == TdProgress.floor_of("aku"), "element vinçten alınır")
	await _click(Vector2(320, TdGame.GROUND - game.height() - 6.0))
	await _wait(0.7)
	_check(game.floors.size() == 4 and game.spells.seam(2) != null, "Akü tepeye takılır, dikişte + yanar")
	_move(game.spells.seam_point(2))
	await _wait(0.2)
	await _snap("element_dikis")
	await _click(game.spells.seam_point(2))
	_check(game.floors.size() == 3 and game.floors[2].data.id == "ark" and game.floors[2].level == 2, "+ tıklanınca Ark Ocağı olur")
	await _wait(0.12)
	await _snap("element_kaynasti")
	game.wave = 7
	game._planned_wave = -1
	game.wait_left = 0.0
	game._queue.clear()
	_tower(["damacana", "dayi", "rezistans", "fan", "bobin", "dolu", "asit", "bot"])
	for i in 9:
		game.add_enemy(TdProgress.enemy(["parmak", "varil", "termos", "kaynakci", "ayna", "havan", "buyucu", "parmak", "termos"][i]), -1 if i % 2 == 0 else 1, Vector2(320 + (-1 if i % 2 == 0 else 1) * (120 + i * 16), 268))
	var limit := Time.get_ticks_msec() + 9000
	while game.threats.shots.is_empty() and Time.get_ticks_msec() < limit:
		game.wait_left = 0.0
		if not game.enemies.any(func(foe: TdEnemy) -> bool: return foe.is_ranged() and foe.alive):
			game.add_enemy(TdProgress.enemy("havan"), -1, Vector2(90, 268))
		await get_tree().process_frame
	await _snap("element_savas")
	await _wait(0.35)
	await _snap("element_atis")
	if not game.threats.shots.is_empty():
		var before: int = game.run.shot_down
		await _click(game.threats.shots[0].point)
		_check(game.run.shot_down == before + 1, "uçan mermi gerçek tıklamayla düşer")
	else:
		_check(false, "düşman atışı görüldü")
	await _click(_middle(hud._aim))
	_check(game.spells.aim == TdSpells.Aim.CASTER, "HEDEF düğmesi önceliği değiştirir")
	await _wait(1.2)
	await _snap("element_hedef")
	print("      element: %d tepkime, tarif %s" % [game.run.reacts, game.progress.recipes])
	game.give_up()
	await _wait(1.7)
	await _click(_middle(game.get_node("Result")._go))
	await _wait(0.4)


func _raid() -> void:
	var hud: CanvasLayer = game.get_node("Hud")
	var tree: CanvasLayer = game.get_node("Tree")
	await _click(_middle(tree._start_button))
	await _wait(1.0)
	await _press(&"start")
	_check(not is_finite(game.wait_left) and hud._wave.disabled, "başlat tuşu ilk seçimi atlamaz")
	_move(game.hook_point(0) + Vector2(0, 25))
	await _wait(0.15)
	await _snap("iade_vinc")
	await _click(game.hook_point(0) + Vector2(0, 25))
	await _click(Vector2(320, 245))
	_move(Vector2(148, 261))
	await _press(&"start")
	var limit := Time.get_ticks_msec() + 6000
	while game.rebound.crowd(-1) < 3 and Time.get_ticks_msec() < limit:
		await get_tree().process_frame
	_check(game.rebound.crowd(-1) >= 3, "soldaki grup ilk dalgada yakalanabilir")
	await _snap("iade_baskin")
	await _press(&"start")
	_check(game.run.returns == 1 and game.rebound.loaded == 0, "nişan alınan tarafta İADE")
	await _wait(0.08)
	await _snap("iade_vurus")
	await _wait(0.45)
	_check(game.run.streak >= 2, "öndeki arkadakilere çarptı")
	await _snap("iade_zincir")
	limit = Time.get_ticks_msec() + 15000
	while not game.rebound.ready() and Time.get_ticks_msec() < limit:
		if is_finite(game.wait_left) and game.wait_left > 0:
			game.call_early()
		await get_tree().process_frame
	var side := 1 if game.rebound.crowd(1) > 0 else -1
	limit = Time.get_ticks_msec() + 6000
	while game.rebound.crowd(side) < 1 and Time.get_ticks_msec() < limit:
		if game.wait_left > 0:
			game.call_early()
		if game.rebound.crowd(-side) > 0:
			side = -side
		await get_tree().process_frame
	await get_tree().process_frame
	await _click(_middle(hud._lanes[side]))
	_check(game.run.returns == 2, "yerdeki düğme fareyle İADE yapar")
	await _wait(0.3)
	game.give_up()
	await _wait(1.7)
	await _snap("iade_son")
	await _click(_middle(game.get_node("Result")._go))
	await _wait(0.3)
	_check(game.phase == TdGame.Phase.HUB, "İADE sonrası turdan dönülür")
	await _click(_middle(tree._start_button))
	await _wait(0.9)
	await _click(game.hook_point(0) + Vector2(0, 25))
	await _click(Vector2(320, 245))
	game.picks = 1
	game._call_crane()
	await _wait(0.8)
	await _click(game.hook_point(1) + Vector2(0, 25))
	_move(Vector2(445, 277))
	await _wait(0.2)
	await _snap("barikat_kur")
	await _click(Vector2(445, 277))
	_check(game.barricade.walls.has(1) and game.hand.is_empty(), "eldeki kat sağa barikat olur")
	_move(Vector2(511, 174))
	await _wait(4.3)
	await _snap("barikat")
	game._queue.clear()
	for foe in game.enemies:
		foe.alive = false
	var big := game.add_enemy(TdProgress.enemy("makarna"), -1, Vector2(154, 257))
	game.boss = big
	big._casting = TdEnemy.CAST
	_move(Vector2(151, 180))
	await _wait(0.16)
	await _snap("iade_boss")
	await _press(&"start")
	_check(game.run.blocks == 1 and big._casting == 0.0, "Boss hamlesi zamanında tuşla kesilir")
	await _wait(0.15)
	await _snap("iade_kes")
	game.give_up()
	await _wait(0.65)
	await _press(&"start")
	await _wait(0.3)


func _first_run() -> void:
	var hud: CanvasLayer = game.get_node("Hud")
	var tree: CanvasLayer = game.get_node("Tree")
	await _click(_middle(tree._start_button))
	_check(game.phase == TdGame.Phase.PLAY, "YENİ TUR düğmesi turu başlatır")
	await _wait(1.2)
	_check(game.offers.size() == 3 and not is_finite(game.wait_left), "vinç üç kat getirir, dalga bekler")
	await _snap("10_vinc")
	await _click(game.hook_point(0) + Vector2(0, 30))
	_check(not game.hand.is_empty() and game.offers.is_empty(), "kancaya tıklayınca kat ele alınır")
	_move(Vector2(420, 220))
	await _wait(0.2)
	await _snap("11_kat_elde")
	_move(Vector2(322, 262))
	await _wait(0.2)
	await _snap("12_onizleme")
	await _click(Vector2(322, 262))
	_check(game.hand.is_empty() and (game.floors.size() == 2 or game.floors[0].level == 2), "kuleye tıklayınca yapışır")
	while game.floors.size() < 4:
		game.insert(game.floors.size(), TdProgress.floor_of(["fan", "token", "parmak"][game.floors.size() - 1]), 1)
	await _wait(0.8)
	var first := game.floors[0].data.id
	await _click(Vector2(320, TdGame.GROUND - game.floors[1].lift - 10.0))
	_check(not game.hand.is_empty() and game.floors.size() == 3, "kata tıklayınca sökülür")
	await _click(Vector2(320, TdGame.GROUND - 4.0))
	_check(game.floors.size() == 4 and game.floors[1].data.id == first, "en alta yapışır, sıra değişir")
	await _press(&"start")
	_check(game.wait_left <= 0.0, "başlat tuşu dalgayı erken çağırır")
	await _wait(3.6)
	await _snap("13_ilk_dalga")
	var sent := game.pulses.size()
	_move(Vector2(200, 250))
	await _click(Vector2(200, 250))
	_check(game.pulses.size() > sent or game._click_left > 0.0, "boş yere tıklayınca elle prompt gider")
	await _wait(0.25)
	await _snap("14_elle_prompt")
	await _wait(4.0)
	await _snap("15_yigin")
	await _click(_middle(hud._speed))
	_check(game.speed == 2, "hız düğmesi x2 yapar")
	await _press(&"pause")
	await _wait(0.4)
	_check(get_tree().paused, "Esc oyunu durdurur")
	await _press(&"pause")
	await _wait(0.3)
	_check(not get_tree().paused, "Esc oyunu sürdürür")
	game.wave = 6
	game.heat = 60.0
	Engine.time_scale = 6.0
	var limit := Time.get_ticks_msec() + 30000
	while game.phase == TdGame.Phase.PLAY and Time.get_ticks_msec() < limit:
		await get_tree().process_frame
	Engine.time_scale = 1.0
	_check(game.phase == TdGame.Phase.LOST, "zayıf kule mavi ekran verir")
	await _wait(2.0)
	await _snap("16_mavi_ekran")
	var result: CanvasLayer = game.get_node("Result")
	await _click(_middle(result._go))
	await _wait(0.3)
	_check(game.phase == TdGame.Phase.HUB and game.progress.scrap > 0.0, "deftere dönülür, Hurda durur")
	await _snap("17_defter_donus")


# Bir konuşmayı DEVAM düğmesiyle geçer. until: bu olunca durur.
func _talk_through(talk: CanvasLayer, id: String, until: Callable) -> void:
	var seen := ""
	var limit := Time.get_ticks_msec() + 40000
	while not until.call() and talk._waiting.is_empty():
		if Time.get_ticks_msec() > limit:
			_check(false, "konuşma ilerler: %s" % talk._text.text)
			return
		if talk._panel.visible and talk._next.visible:
			talk._locking = 0.0
			talk._text.visible_characters = -1
			await _wait(0.1)
			if until.call():
				return
			if talk._text.get_line_count() * talk._text.get_line_height() > talk._text.size.y:
				_check(false, "yazı kutuya sığar: %s" % talk._text.text)
			if not talk._aim.is_empty():
				if not talk._goal.has_area():
					_check(false, "ok hedefini bulur: %s" % talk._aim)
				if talk._aim != seen:
					seen = talk._aim
					await _wait(0.45)
					await _snap("%s_%s" % [id, seen.replace(":", "_")])
			if talk._waiting.is_empty():
				await _click(_middle(talk._next))
		await get_tree().process_frame


# HALİS'İN KODLADIĞI OYUN, from..to arası basamaklar: robot yalnız okun gösterdiği yere basar. Son basamaktan sonra asıl tur.
func _lesson(guide: CanvasLayer, from: int, to: int) -> void:
	var lesson: CanvasLayer = game.get_node("Lesson")
	var hud: CanvasLayer = game.get_node("Hud")
	var tree: CanvasLayer = game.get_node("Tree")
	guide.cancel()
	guide.muted = true
	GameManager.guide_seen.append("halis_giris")
	await _wait(0.3)
	_check(not guide._nest.visible, "tanışmadan önce Halis defterde yoktur")
	var real := game.progress
	real.scrap = 12.0
	await _click(_middle(tree._start_button))
	_check(lesson.active and game.sandbox and game.progress != real, "ilk turda Halis devralır, kayıt ayrılır")
	for shot: Array in [[1.3, "ders_00_baskin"], [0.75, "ders_01_dur"], [0.35, "ders_02_acilis"]]:
		await _wait(shot[0])
		await _snap(shot[1])
	await _wait(1.2)
	await _snap("ders_03_tanisma")
	await _talk_through(lesson, "ders_t0", func() -> bool: return lesson._at >= 0)
	if from > 0:
		lesson._at = from - 1
		lesson._next_step()
	for at in range(from, to):
		var id: String = lesson.Talk.LESSON[at].id
		await _talk_through(lesson, "ders_%d" % at, func() -> bool: return lesson._stage != lesson.Stage.TALK)
		_check(lesson._stage == lesson.Stage.DO and lesson._id() == id, "görev başlar: %s" % id)
		await _wait(0.5)
		if id == "sira":
			await _wait(0.6)
			await _click(game.hook_point(0) + Vector2(0, 30))
			await _click(Vector2(320, TdGame.GROUND - game.height() - 6.0))
			await _wait(0.4)
			_check(lesson._note == lesson.Talk.LESSON[0].wrong, "yanlış takınca düzeltmeyi söyler")
		elif id == "evrim":
			await _click(game.hook_point(0) + Vector2(0, 30))
			await _click(Vector2(480, 200), MOUSE_BUTTON_RIGHT)
			await _wait(1.0)
			_check(not game.offers.is_empty(), "atılan kat yeniden gelir")
		await _snap("ders_%d_%s" % [at, id])
		var limit := Time.get_ticks_msec() + (45000 if id == "son" else 14000)
		var halfway := false
		while lesson._stage == lesson.Stage.DO and Time.get_ticks_msec() < limit:
			if lesson._goal.has_area():
				await _click(lesson._goal.get_center())
				await _wait(0.35)
				if lesson._stage == lesson.Stage.DO and not halfway:
					halfway = true
					await _snap("ders_%d_%s_yari" % [at, id])
			elif id in ["el", "son"]:
				var foe: TdEnemy = game.enemies.front() if not game.enemies.is_empty() else null
				await _click(foe.position + Vector2(0, -50) if foe != null else Vector2(200, 200))
			await _wait(0.1)
			if lesson._task_text.get_line_count() * lesson._task_text.get_line_height() > 46:
				_check(false, "görev kutuya sığar: %s" % lesson._note)
		_check(lesson._stage == lesson.Stage.CHEER, "oka uyunca biter: %s" % id)
		if id == "iade":
			_check(game.run.streak >= 4, "İADE sürüyü zincirler: x%d" % game.run.streak)
		await _wait(0.4)
		await _snap("ders_%d_%s_tamam" % [at, id])
		limit = Time.get_ticks_msec() + 5000
		while lesson._stage == lesson.Stage.CHEER and Time.get_ticks_msec() < limit:
			await get_tree().process_frame
	if to < lesson.Talk.LESSON.size():
		lesson.skip()
		_check(game.phase == TdGame.Phase.PLAY and game.progress == real, "GEÇ asıl turu başlatır")
		game.return_to_hub()
		return
	await _wait(0.4)
	await _snap("ders_son")
	await _talk_through(lesson, "ders_son", func() -> bool: return lesson._stage != lesson.Stage.TALK)
	await _wait(0.25)
	await _snap("ders_dagilis")
	await _wait(1.6)
	_check(not lesson.active and game.phase == TdGame.Phase.PLAY and game.progress == real and not game.sandbox, "bariyer dağılır, asıl tur gerçek kayıtla başlar")
	_check(game.floors.size() == 1 and game.offers.size() == 3 and not is_finite(game.wait_left) and real.scrap == 12.0 and real.evos.is_empty(), "derste kazanılan kayda geçmez")
	await _wait(1.0)
	await _snap("ders_asil_tur")
	_check(hud._quit.visible and hud._aim.visible, "asıl turda düğmeler geri gelir")
	game.give_up()
	await _wait(1.7)
	await _click(_middle(game.get_node("Result")._go))


# Dersten sonraki ilk dönüş: KATALOG'a götüren tur. Sonra dersin SİNEMA'dan yeniden oynanışı.
func _lobby(guide: CanvasLayer) -> void:
	var lesson: CanvasLayer = game.get_node("Lesson")
	var real := game.progress
	guide.cancel()
	GameManager.guide_seen.append_array(["halis_giris", "halis_ders"])
	real.runs = 1
	game.get_node("Tree")._set_open(true)
	guide.muted = false
	await _until(func() -> bool: return guide._walk.active)
	await _wait(0.6)
	var walk: CanvasLayer = guide._walk
	var book: CanvasLayer = game.get_node("TdIndexUI")
	_check(walk.active and walk.topic == "halis_lobi", "deftere dönünce tur başlar")
	await _snap("lobi_00")
	await _talk_through(walk, "lobi", func() -> bool: return not walk.active)
	_check(walk._waiting == "press" and not book.visible, "KATALOG'u oyuncu açar")
	walk._text.visible_characters = -1
	await _wait(0.5)
	await _snap("lobi_katalog")
	await _click(Vector2(300, 160))
	await _wait(0.2)
	_check(walk._text.text in walk.Talk.MISSES and not book.visible, "yanlış yere basana ok hatırlatılır")
	await _click(walk._goal.get_center())
	await _wait(0.3)
	_check(book.visible and walk.active and get_tree().paused, "okun gösterdiği düğme KATALOG'u açar")
	await _talk_through(walk, "lobi", func() -> bool: return not walk.active)
	_check(not book.visible and not get_tree().paused and not GameManager.guide_open and not book.guided, "tur bitince her şey kapanır")
	guide.muted = true
	await _wait(0.4)
	await _snap("lobi_son")
	# SİNEMA'dan yeniden oynanır, GEÇ deftere döndürür, ESC durdurur.
	guide.present("halis_ders", true)
	await _wait(4.0)
	_check(lesson.active and game.sandbox, "bariyer SİNEMA'dan yeniden açılır")
	await _press(&"pause")
	await _wait(0.3)
	_check(get_tree().paused and lesson.active, "ESC dersi kesmez, durdurur")
	await _press(&"pause")
	await _wait(0.3)
	await _click(_middle(lesson._skip))
	await _wait(0.3)
	_check(not lesson.active and game.phase == TdGame.Phase.HUB and game.progress == real, "GEÇ deftere döndürür")
	# Ders ortasında sahneden çıkılırsa diske gerçek kayıt yazılır.
	real.scrap = 33.0
	guide.present("halis_ders", true)
	await _wait(3.6)
	game.progress.scrap = 999.0
	game.free()
	await _wait(0.2)
	_check(TdProgress.load_or_new().scrap == 33.0 and not GameManager.guide_open, "ders ortasında çıkınca gerçek kayıt durur")
	_open_game()
	await _wait(0.5)


# KAÇAK BODRUM ve SONSUZ DÖNGÜ, gerçek tıklamayla.
func _cellar_and_cable() -> void:
	game.speed = 1
	game.start_run()
	await _wait(0.3)
	_check(not game.has_cable() and not game.has_cellar(), "kartsız kablo ve bodrum yok")
	await _snap("kablo_0_kartsiz")
	game.progress.levels["bodrum"] = 1
	game.progress.levels["kablo"] = 1
	game.progress.recount()
	game.drop_hand()
	game.offers.clear()
	game.picks = 0
	for floor_ in game.floors:
		floor_.queue_free()
	game.floors.clear()
	for id: String in ["cayci", "fan", "yalaka", "dayi", "token", "bot", "stajyer", "yazici"]:
		game.insert(game.floors.size(), TdProgress.floor_of(id), 1 + game.floors.size() % 2)
	game.heat_max = 400.0
	game.wave = 4
	game.call_early()
	await _wait(1.2)
	for i in 3:
		game.floors[0].waves = 3
		game._break_floor(0)
		await _wait(0.5)
	_check(game.cellar.roots.size() == 3, "üç kök")
	await _snap("kablo_1_bodrum")
	await _click(TdLoop.REEL)
	_check(game.loop.held, "makara tıklanınca fiş ele gelir")
	await _wait(0.1)
	var spot := func(i: int) -> Vector2: return Vector2(TdGame.CENTER, TdGame.GROUND - game.floors[i].lift - game.floors[i].tall * game.squeeze() * 0.5)
	await _click(spot.call(0))
	_move(Vector2(420, 180))
	await _wait(0.1)
	await _snap("kablo_2_uc")
	await _click(spot.call(game.floors.size() - 1))
	_check(game.loop.on, "iki kata tıklayınca kablo takılır")
	var waited := 0.0
	while game.loop.laps() < 4 and waited < 12.0:
		await _wait(0.05)
		waited += 0.05
	await _snap("kablo_3_donuyor")
	_check(game.loop.laps() >= 4, "prompt döner")
	await _click(game.loop.middle())
	_check(not game.loop.on, "kabloya tıklayınca fiş çekilir")
	await _wait(0.1)
	await _snap("kablo_4_cekildi")
	game.loop.rest = 0.0
	await _click(game.loop.middle())
	_check(game.loop.on, "dinlenen kablo tek tıkla yeniden takılır")
	waited = 0.0
	while game.loop.on and waited < 16.0:
		await _wait(0.05)
		waited += 0.05
	await _wait(0.1)
	await _snap("kablo_5_sigorta")
	while game.floors.size() > 3:
		game._remove(game.floors[-1])
	game._break_floor(0)
	await _wait(0.4)
	await _snap("kablo_6_ters_kule")
	_check(game.cellar.risen, "ters kule")
	game.give_up()
	game.return_to_hub()


const TOWERS := [
	["token", "cayci", "dayi", "parmak", "stajyer", "yalaka", "fan"], ["kutuk", "token", "cayci", "bot", "parmak", "yalaka", "yazici", "dayi"],
	["kutuk", "cayci", "psu", "filtre", "parmak", "gpu", "yalaka", "timsah", "bot"], ["token", "kamyon", "halu", "kopekbaligi", "macun", "yalaka", "parmak", "gpu", "dayi", "fan"],
	["kutuk", "token", "cayci", "filtre", "kopekbaligi", "yazici", "yalaka", "parmak", "psu", "stajyer", "gpu"],
]


# Her diyarın kalabalık hali, devrilmesi ve Boss'u.
func _boards() -> void:
	game.speed = 1
	game.progress.cleared = 5
	for card: UpgradeData in TdProgress.pool("cards"):
		game.progress.levels[card.id] = mini(2, card.max_level) if card.effect_type not in ["oto", "baslangic"] else 0
	game.progress.recount()
	for index in 5:
		game.select_board(index)
		game.start_run()
		game.auto_pick = false
		for floor_ in game.floors:
			floor_.queue_free()
		game.floors.clear()
		for id: String in TOWERS[index]:
			game.insert(game.floors.size(), TdProgress.floor_of(id), 1 + game.floors.size() % 3)
		game.wave = 7
		game.heat_max = 1.0e9
		game.wait_left = 1.0
		game.offers.clear()
		game.call_early()
		game._work(99.0)
		_move(Vector2(450, 250))
		if index == 0:
			# Denk ikili: şeritteki halka ve elde önizleme.
			game.insert(0, TdProgress.floor_of("dayi"), 5)
			game.insert(1, TdProgress.floor_of("fan"), 5)
			game._after_place()
			game.offers.clear()
			game.hand = {"data": TdProgress.floor_of("stajyer"), "level": 1}
			_move(Vector2(TdGame.CENTER, TdGame.GROUND - game.floors[1].lift - game.floors[1].tall * game.squeeze()))
			await _wait(0.25)
			await _snap("2x_denk")
			_check("dayi+fan" in game.progress.combos and game.combo_at(1) != null, "denk ikili oyunda kurulur")
			game.hand = {}
		game.start_event(game.data.event)
		await _wait(4.6)
		await _snap("3%d_olay" % index)
		game.close_event()
		var chief := game.add_enemy(TdProgress.enemy(game.data.boss), 1, Vector2(450, 250))
		chief.max_hp = 1.0e14
		chief.hp = 1.0e14
		game.boss = chief
		game.boss_cast(chief, TdEnemy.TRICKS.get(game.data.boss, "yut"))
		await _wait(0.5)
		await _snap("4%d_numara" % index)
		game.hit(chief, 1.0e15)
		game.close_event()
		# Kalabalıkta hız; ekran beklemesi kapalı ölçülür. Başka pencereli test aynı anda koşuyorsa düşük çıkar.
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		var times: Array[float] = []
		var last := Time.get_ticks_usec()
		var until := Time.get_ticks_msec() + 5000
		while Time.get_ticks_msec() < until:
			await get_tree().process_frame
			times.append((Time.get_ticks_usec() - last) / 1000.0)
			last = Time.get_ticks_usec()
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		times.sort()
		_check(times[times.size() / 2] < 8.0, "%d. diyar kalabalıkta akıcı: ortanca %.1f ms, %%99 %.1f ms, en uzun %.1f ms, çizim %d" % [index + 1, times[times.size() / 2],
			times[times.size() * 99 / 100], times[-1], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		await _snap("2%d_diyar" % index)
		game.topple_tower(1)
		await _wait(0.36)
		await _snap("6%d_devriliyor" % index)
		await _wait(0.12)
		await _snap("7%d_devrildi" % index)
		await _wait(1.4)
		for foe in game.enemies:
			foe.alive = false
		game._queue.clear()
		game.wave = 9
		game.wait_left = 1.0
		game.call_early()
		game._queue = game._queue.filter(func(item: Dictionary) -> bool: return item.data.quirk == TdEnemyData.Trait.BOSS)
		await _wait(0.9)
		if index == 0:
			await _snap("3%d_boss_karti" % index)
		var limit := Time.get_ticks_msec() + 5000
		while game.boss == null and Time.get_ticks_msec() < limit:
			await get_tree().process_frame
		if game.boss != null:
			game.boss.position.x = 460.0
			game.boss.max_hp *= 1.0e6
			game.boss.hp = game.boss.max_hp * 0.74
			game.boss._timer = 0.2
			await _wait(2.1)
			await _snap("4%d_boss" % index)
			game.cards.clear()
			game.hit(game.boss, game.boss.hp * 50.0)
		game._queue.clear()
		for foe in game.enemies:
			foe.alive = false
		limit = Time.get_ticks_msec() + 4000
		while game.phase == TdGame.Phase.PLAY and Time.get_ticks_msec() < limit:
			await get_tree().process_frame
		_check(game.phase == TdGame.Phase.WON, "%d. diyar Boss'tan sonra kazanılır" % (index + 1))
		if index == 4:
			await _wait(1.1)
			await _snap("54_kapak_a")
			await _wait(0.4)
			await _snap("54_kapak_b")
			await _wait(1.0)
			await _snap("54_kapak_c")
			await _wait(1.6)
		await _wait(1.6)
		if index in [0, 4]:
			await _snap("5%d_zafer" % index)
		game.get_node("Result").hide()
		game.return_to_hub()


# Her olayın duyurusu, iki oyun anı ve fişi. Denetimin robotu oynar, fare gerçekten gezer.
func _events() -> void:
	var words := OS.get_cmdline_user_args()
	var only := words[2].split(",") if words.size() > 2 else PackedStringArray()
	if only.is_empty() or "f1" in only:
		var panel: Node = game.find_children("*", "", true, false).filter(func(node: Node) -> bool: return node.has_method("_show_events"))[0]
		panel.show()
		panel._show_events(true)
		await _wait(0.3)
		await _snap("95_f1_olay_sec")
		panel._show_events(false)
		panel.hide()
	var luck := RandomNumberGenerator.new()
	luck.seed = 4
	game.speed = 1
	game.progress.cleared = 5
	for card: UpgradeData in TdProgress.pool("cards"):
		game.progress.levels[card.id] = mini(2, card.max_level) if card.effect_type not in ["oto", "baslangic"] else 0
	game.progress.recount()
	for item: TdEventData in TdProgress.pool("events"):
		if not only.is_empty() and item.id not in only:
			continue
		var index := maxi(0, item.board) if item.board >= 0 else ["bosalt", "hirsiz", "reklam", "indirim", "captcha", "mahkeme"].find(item.id) % 5
		game.select_board(index)
		game.start_run()
		game.auto_pick = false
		game.drop_hand()
		for floor_ in game.floors:
			floor_.queue_free()
		game.floors.clear()
		for id: String in TOWERS[index]:
			if game.floors.size() < 7:
				game.insert(game.floors.size(), TdProgress.floor_of(id), 1 + game.floors.size() % 3)
		game.picks = 0
		game.offers.clear()
		game.wave = 4
		game.heat_max = 1.0e9
		game.wait_left = INF
		for i in 12:
			var foe := game.add_enemy(TdProgress.enemy(["parmak", "kopekbaligi", "token", "kutuk"][i % 4]), -1 if i % 2 == 0 else 1, Vector2(40 + i * 18 if i % 2 == 0 else 640 - i * 18, 270))
			foe.max_hp *= 60.0
			foe.hp = foe.max_hp
		await _wait(1.2)
		game.start_event(item.id)
		var event := game.event
		_move(Vector2(450, 250))
		await _wait(1.1)
		await _snap("90_%s_a" % item.id)
		var step := 0
		var think := 0.0
		var limit := Time.get_ticks_msec() + 30000
		while game.event == event and Time.get_ticks_msec() < limit:
			await get_tree().process_frame
			if not event.is_live():
				continue
			if step < 2 and event.age > [2.1, 6.4][step]:
				await _snap("90_%s_%s" % [item.id, ["b", "c"][step]])
				step += 1
			elif step == 2:
				event.left = minf(event.left, 0.05)
			think -= get_process_delta_time()
			if think <= 0.0:
				think = 0.5
				event.robot(luck)
				_move(Vector2(CENTER_X + 190.0 * sin(event.age * 1.3), 215.0 + 45.0 * cos(event.age * 2.1)))
		await _wait(0.9)
		await _snap("90_%s_d" % item.id)
		_check(game.event == null and not game.receipt.is_empty(), "olay başlar, biter, fişini yazar: %s" % item.id)
		game.give_up()
		await _wait(0.1)
		game.get_node("Result").hide()
		game.return_to_hub()


# Halis'in bütün konuları (satır satır yazı sığıyor mu), ağaçtaki hali ve özür yağmuru.
func _halis(guide: CanvasLayer) -> void:
	var shown := {}
	for topic: String in guide.Talk.TOPICS:
		# Bariyer ve defter turu kendi sahnesinde oynar (ders).
		if topic in ["halis_ders", "halis_lobi"]:
			continue
		guide.present(topic, true)
		while guide._stage.visible:
			if guide._film.playing:
				guide._film.skip()
				await get_tree().process_frame
				continue
			var key := "%s%s" % [guide._guest, guide._mood]
			guide._locking = 0.0
			await _wait(0.12)
			guide._text.visible_characters = -1
			await get_tree().process_frame
			if guide._text.get_line_count() * guide._text.get_line_height() > guide._text.size.y:
				_check(false, "yazı pencereye sığar: %s" % guide._text.text)
			if key not in shown:
				shown[key] = true
				await _wait(0.35)
				await _snap("80_%s_%s" % [topic, key])
			guide.advance()
			await get_tree().process_frame
	_check(shown.size() >= 3, "Halis ve misafir konuşur: %s" % [shown.keys()])
	guide._say(guide._words("POKE"))
	await _wait(0.6)
	await _snap("81_dal")
	guide._grudge = 2.0
	guide._say(guide._words("GRUDGE"))
	await _wait(0.3)
	await _snap("82_kizgin")
	guide._grudge = 0.0
	guide.smash()
	await _wait(3.2)
	await _snap("83_ozur")
	await _wait(1.8)
	await _snap("84_yuz")
	await _wait(1.9)
	_check(not guide._shatter.active, "özür yağmuru biter")


func _films(guide: CanvasLayer) -> void:
	for id in ["temizlik", "halis", "found_1", "found"]:
		guide.watch([id])
		var film: Control = guide._film
		var shot := 0
		var last := -1
		var limit := Time.get_ticks_msec() + 45000
		while film.playing and Time.get_ticks_msec() < limit:
			if film._shot != last and film._t > film._length * 0.78:
				last = film._shot
				await _snap("6_%s_%d" % [id, shot])
				shot += 1
			await get_tree().process_frame
		_check(shot >= 2 and not film.playing, "film oynar ve biter: %s, %d plan" % [id, shot])
		guide.cancel()
		await _wait(0.2)


# KATALOG: her sayfa, boş ve dolu; yazılar vitrine sığar.
func _index_ui() -> void:
	var book: CanvasLayer = game.get_node("TdIndexUI")
	game.get_node("Tree")._index.pressed.emit()
	await _wait(0.2)
	_check(book.visible and get_tree().paused, "KATALOG defterden açılır")
	await _snap("katalog_bos")
	game.progress.cleared = 5
	for card: UpgradeData in TdProgress.pool("cards"):
		game.progress.levels[card.id] = 1
	game.progress.evos.assign(TdProgress.evo_ids())
	game.progress.recipes.assign(TdProgress.recipe_ids())
	for i in 6:
		await _click(_middle(book._tabs[i]))
		await _wait(0.2)
		for k in book._items.size():
			book._pick(k)
			await get_tree().process_frame
			if book._text.get_content_height() > 144 and i != 0:
				print("      uzun: ", book._name.text, " ", book._text.get_content_height())
		book._pick(0)
		await _wait(0.1)
		await _snap("katalog_%d" % i)
	book.close()
	var pause: CanvasLayer = game.get_children().filter(func(node: Node) -> bool: return node.get_script() == preload("res://scripts/pause_menu_ui.gd"))[0]
	pause.open()
	await _wait(0.4)
	await _snap("katalog_dur")
	pause._index.pressed.emit()
	await _wait(0.2)
	_check(book.visible, "KATALOG duraklatma menüsünden açılır")
	book.close()
	_check(not get_tree().paused, "KATALOG kapanınca oyun sürer")
	game.progress.cleared = 0
	game.progress.levels.clear()
	game.progress.evos.clear()
	game.progress.recipes.clear()
	game.progress.recount()


# Evrimli ve kaynaşmış kuleler iş başında.
func _evolved() -> void:
	game.progress.levels["sogutma_1"] = 1
	for case: Array in [["bumerang", ["dayi:3", "fan:3", "stajyer:3", "macun:3"]], ["madde", ["karanlik:2", "kopeknado:2", "gunes:3", "recel:2"]], ["madde2", ["haciz:3", "nukleer:2", "ruya:2", "toplanti:2", "kirkayak:2"]],
			["son_vuran", ["kiyamet:2", "kusan:2"]], ["son_sacan", ["yumruk:2", "bulamac:2", "yosun:2"]], ["tank", ["muteahhit:2", "kutukguzeli:2", "kale:3", "surat:2", "demlik:2"]], ["destek", ["filtre:3", "kutuk:3", "kopekbaligi:3", "timsah:3", "psu:3"]]]:
		game.start_run()
		game._auto_wait = INF
		game.drop_hand()
		game.offers.clear()
		game.picks = 0
		for floor_ in game.floors:
			floor_.queue_free()
		game.floors.clear()
		for item: String in case[1]:
			game.insert(game.floors.size(), TdProgress.floor_of(item.get_slice(":", 0)), int(item.get_slice(":", 1)))
		game.wave = 6
		game.wait_left = INF
		for i in 12:
			var foe := game.add_enemy(TdProgress.enemy("kutuk" if i % 4 == 0 else "parmak"), -1 if i % 2 == 0 else 1)
			foe.position.x = game.CENTER + (-1 if i % 2 == 0 else 1) * (60.0 + i * 17.0)
			foe.max_hp *= 40.0
			foe.hp = foe.max_hp
		if case[0] in ["tank", "destek"]:
			for i in game.floors.size():
				game.matter.shield(game.floors[i], i % 4)
		for i in 3:
			await _wait(1.1)
			await _snap("evrim_%s_%d" % [case[0], i])
		game.give_up()
		await _wait(0.1)
		game.get_node("Result").hide()
		game.return_to_hub()
