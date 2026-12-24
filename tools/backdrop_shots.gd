extends Node
# Arkaplanları iki dünyada da oyun içinde dener, tek resimde yan yana toplar. APPDATA `sloppy_sim` içermelidir:
#   Godot.exe --audio-driver Dummy --path . res://tools/backdrop_shots.tscn -- <çıktı klasörü> [1 | 2 | dugme]

const CELL := Vector2i(480, 270)

var _out := ""
var _shots: Array[Image] = []


func _ready() -> void:
	if "sloppy_sim" not in OS.get_user_data_dir().replace("\\", "/"):
		push_error("Guvenlik: APPDATA 'sloppy_sim' iceren gecici bir klasor olmali.")
		get_tree().quit(1)
		return
	_out = OS.get_cmdline_user_args()[0]
	_play.call_deferred()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _grab() -> Image:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	return image


func _sheet(id: String) -> void:
	var sheet := Image.create_empty(CELL.x * 3, CELL.y * ceili(_shots.size() / 3.0), false, Image.FORMAT_RGB8)
	for i in _shots.size():
		_shots[i].resize(CELL.x, CELL.y, Image.INTERPOLATE_BILINEAR)
		sheet.blit_rect(_shots[i], Rect2i(Vector2i.ZERO, CELL), Vector2i(i % 3, int(i / 3.0)) * CELL)
	sheet.save_png(_out.path_join(id + ".png"))
	_shots.clear()


func _tap_key() -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_B
		event.pressed = down
		Input.parse_input_event(event)
		await get_tree().process_frame


func _picker(scene: Node, id: String) -> void:
	var pause: CanvasLayer
	for node in scene.get_children():
		if node.get_script() != null and node.get_script().resource_path.ends_with("pause_menu_ui.gd"):
			pause = node
	pause.open()
	await _wait(0.3)
	_shots.append(await _grab())
	pause._keys.pressed.emit()
	await _wait(0.2)
	_shots.append(await _grab())
	pause._binds.close()
	pause._backs_button.pressed.emit()
	await _wait(0.4)
	_shots.append(await _grab())
	pause._backs._cards["kar"].pressed.emit()
	pause._backs.close()
	pause.close()
	print("KONTROL %s pencereden secim: " % id, Backdrop.picked(GameManager.current_world.world_index) == "kar")


func _tour(world: int, scene: Node) -> void:
	var list := Backdrop.choices(world)
	SettingsManager.set_value(Backdrop.key(world), list[0])
	for i in list.size():
		await _wait(0.25 if i == 1 else 0.75)
		_shots.append(await _grab())
		await _tap_key()
		var want := list[(i + 1) % list.size()]
		if Backdrop.picked(world) != want:
			print("HATA tus: ", want, " beklenirken ", Backdrop.picked(world))
	await _picker(scene, "dunya%d" % world)
	_sheet("arkaplan_dunya%d" % world)


func _play() -> void:
	# Dünyalar ayrı süreçlerde aynı anda denenebilir (ayrı APPDATA ile).
	var worlds := OS.get_cmdline_user_args()
	if worlds.size() < 2 or worlds[1] == "1":
		await _world_1()
	if worlds.size() < 2 or worlds[1] == "2":
		await _world_2()
	if worlds.size() < 2 or worlds[1] == "dugme":
		await _unlocks()
	print("KONTROL bitti")
	get_tree().quit()


func _world_1() -> void:
	var first: Node = load("res://scenes/world_scene.tscn").instantiate()
	get_tree().root.add_child(first)
	await _wait(0.5)
	first.get_node("MainMenuUI").hide()
	# Arkaplanlar gardıropla, ilk turdan sonra açılır.
	GameManager.total_runs = 1
	get_tree().paused = false
	GameManager.debug_freeze_timer = true
	SettingsManager.set_value(&"backdrop_shuffle", true)
	var before := Backdrop.picked(1)
	GameManager.start_run()
	print("KONTROL dunya1 her tur degisir: ", Backdrop.picked(1) != before)
	SettingsManager.set_value(&"backdrop_shuffle", false)
	await _wait(1.0)
	await _tour(1, first)
	GameManager.end_run("menu")
	first.queue_free()
	await _wait(0.5)
	get_tree().paused = false


func _find(script: String) -> Node:
	for node in get_tree().root.find_children("*", "", true, false):
		if node.get_script() != null and node.get_script().resource_path.ends_with(script):
			return node
	return null


# Ağaçtaki dört düğme açıldıkça görünür, Bittekin ilk anlatımdan sonra pencereyi kendisi açar.
func _unlocks() -> void:
	var gm := GameManager
	gm.reset_save()
	var scene: Node = load("res://scenes/world_scene.tscn").instantiate()
	get_tree().root.add_child(scene)
	await _wait(0.4)
	scene.get_node("MainMenuUI").hide()
	get_tree().paused = false
	var tree := _find("skill_tree_ui.gd")
	var guide := _find("bittekin_ui.gd")
	var window := _find("case_hack_ui.gd")
	var shown := func() -> String:
		var names := PackedStringArray()
		for button: Button in [tree._freaks, tree._case, tree._dex, tree._wardrobe, tree._reset]:
			if button.visible:
				names.append(button.text)
		return ", ".join(names)
	gm.guide_seen.append("acilis")
	gm.is_skill_tree_open = true
	await _wait(0.2)
	print("KONTROL varsayilan arkaplan kod: ", Backdrop.picked(1) == "kod", " yeni kayitta dugme yok: ", shown.call() == "")
	gm.guide_seen.append("intro")
	gm.total_runs = 1
	gm.upgrades_changed.emit()
	print("KONTROL ilk turdan sonra yalniz gardirop: ", shown.call() == "GARDIROP")
	gm.wardrobe_requested.emit()
	await _wait(0.3)
	print("KONTROL gardiropta kusturmatik izi yok: ", window.visible and not window._tab.visible and not window._filters[0].visible and not window._keys.visible)
	_shots.append(await _grab())
	window._pick_backdrop("balon")
	print("KONTROL gardiroptan arkaplan: ", Backdrop.picked(1) == "balon")
	window._show_inventory(SkinData.Slot.BOT)
	await _wait(0.3)
	_shots.append(await _grab())
	window.close()
	for step: Array in [["kes", "ucube"], ["slopdex", "slopdex"], ["case", "case"]]:
		match step[0]:
			"kes": gm.melez_found["orb_tost+roach_normal"] = 1
			"slopdex": gm.discovered_slopdex["piksel_muz"] = 1
			"case":
				gm.prestige = 1
				gm.boss_tokens = 5
		gm.upgrades_changed.emit()
		for i in 60:
			if gm.guide_open:
				break
			await _wait(0.1)
		print("KONTROL %s anlatildi: " % step[0], gm.guide_open and guide._topic == step[0])
		guide._finish()
		await _wait(0.4)
		var opened: bool = window.visible and window._case.visible if step[0] == "case" else gm.is_slopdex_open and gm.album_page == (1 if step[0] == "kes" else 0)
		print("KONTROL %s penceresi kendiliginden acildi: " % step[0], opened)
		_shots.append(await _grab())
		window.close()
		gm.is_skill_tree_open = true
		await _wait(0.2)
		print("  gorunen: ", shown.call())
	window._show_inventory(0)
	gm.wardrobe_requested.emit()
	await _wait(0.3)
	_shots.append(await _grab())
	window.close()
	for data: UpgradeData in gm.get_upgrades():
		if data.currency_type == "jp":
			gm.upgrade_levels[data.id] = 1
			break
	gm.upgrades_changed.emit()
	await _wait(0.3)
	print("KONTROL jp karti alininca sifirla gorunur: ", tree._reset.visible)
	_shots.append(await _grab())
	_sheet("dugmeler")


func _world_2() -> void:
	var second: Node = load("res://scenes/world2.tscn").instantiate()
	get_tree().root.add_child(second)
	await _wait(0.5)
	SettingsManager.set_value(&"backdrop_shuffle", true)
	var before := Backdrop.picked(2)
	second.start_run()
	print("KONTROL dunya2 her tur degisir: ", Backdrop.picked(2) != before)
	SettingsManager.set_value(&"backdrop_shuffle", false)
	await _wait(1.0)
	await _tour(2, second)
