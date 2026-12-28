extends Node
## World 4 ve World 5 prototiplerinin robotu ve denetimi. APPDATA "sloppy_sim" içermeli.
##   Godot --headless --path . res://tools/w45_check.tscn -- test            kurallar
##   Godot --headless --path . res://tools/w45_check.tscn -- w4 [koşu] [tohum]   robot köyü kura kura oynar (en çok 1 dakika)
##   Godot --headless --path . res://tools/w45_check.tscn -- w5 [koşu] [tohum] [disk]
##   Godot --path . res://tools/w45_check.tscn -- resim <klasör> [w4a|w4b|w4c|w5]    gerçek pencereden görüntüler

var _passed := 0
var _failed := 0


func _ready() -> void:
	if not OS.get_environment("APPDATA").contains("sloppy_sim"):
		push_error("Bu araç yalnız deneme klasöründe çalışır.")
		get_tree().quit(1)
		return
	var args := OS.get_cmdline_user_args()
	var runs := int(args[1]) if args.size() > 1 else 12
	seed(int(args[2]) if args.size() > 2 else 1)
	match args[0]:
		"w4":
			_walks(runs)
		"w5":
			call("_rooms", runs)
		"gecis":
			await _doors()
		"resim":
			await call("_shots", args[1])
		_:
			call("_test")
			print("SONUÇ: %d geçti, %d kaldı" % [_passed, _failed])
	get_tree().quit(int(_failed > 0))


func check(ok: bool, title: String) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("  KALDI: ", title)


## Kapılar: World 3'ün F2'si > World 4 > World 5 > World 3, gerçek sahne değişimiyle.
func _doors() -> void:
	await get_tree().process_frame
	var stand_in := Node.new()
	get_tree().root.add_child(stand_in)
	get_tree().current_scene = stand_in
	GameManager.open_chapter(GameManager.CHAPTER_3)
	await get_tree().create_timer(2.0).timeout
	for node in get_tree().current_scene.find_children("*", "", true, false):
		if node.get_script() != null and node.get_script().resource_path.ends_with("w3_dene_ui.gd"):
			node.call("run", "gol", "dunya4")
			break
	await get_tree().create_timer(1.0).timeout
	check(get_tree().current_scene is W4Game, "F2'den World 4 açılır")
	for row: Array in get_tree().current_scene._cheats():
		if row[0] == "WORLD 5'E GEÇ":
			(row[1] as Callable).call()
			break
	await get_tree().create_timer(1.0).timeout
	check(get_tree().current_scene is W5Game, "World 4'ten World 5 açılır")
	(get_tree().current_scene._cheats()[7][1] as Callable).call()
	await get_tree().create_timer(1.0).timeout
	check(get_tree().current_scene.scene_file_path == GameManager.CHAPTER_3, "World 5'ten World 3'e dönülür")
	check(FileAccess.file_exists(W4Yol.SAVE) and FileAccess.file_exists(W5Oda.SAVE), "kayıtlar oluşur, menüde görünürler")
	print("GEÇİŞ: %d geçti, %d kaldı" % [_passed, _failed])


func _walks(runs: int) -> void:
	var yol := W4Yol.new()
	yol.on_disk = false
	var most := 0
	var got := {"returned": 0, "cast_done": 0, "drop": 0, "ate": 0, "rise": 0}
	var road := PackedStringArray()
	yol.happened.connect(func(event: StringName, _detail: Dictionary) -> void:
		if got.has(String(event)):
			got[String(event)] += 1
		if event in [&"boss", &"fallen"]:
			road.append("%s %d (can %d)" % [event, int(yol.clock), int(yol.hp)]))
	var began := Time.get_ticks_msec()
	for run in runs:
		# Bir dakikayı geçmesin: kalan koşular başka tohumla ayrı çalıştırılır.
		if Time.get_ticks_msec() - began > 60000:
			print("süre doldu")
			break
		road.clear()
		for id: String in got:
			got[id] = 0
		yol.bot()
		var left := 30 * 60 * 25
		while yol.state not in ["son", "koy"] and left > 0:
			left -= 1
			yol.bot()
			yol.tick(1.0 / 30.0)
			most = maxi(most, yol.foes.size())
		var body := yol.organs.map(func(organ: Dictionary) -> String: return "%s%d" % [organ.id, organ.lv])
		var gear := yol.worn.values().map(func(item: Dictionary) -> String: return "%s n%d y%d +%d" % [item.id, item.rar, item.tier, item.plus])
		var top: Array = yol.tally.keys()
		top.sort_custom(func(a: String, b: String) -> bool: return yol.tally[a] > yol.tally[b])
		print("%2d. yer %d %%%d%s, %.1f dk, Sv.%d, %d ezik, can %d, yenen %s, bağcık %d, köy %s\n    [%s] {%s}\n    çok: %s | %s | %s" % [run + 1, yol.place + 1, int(yol.share() * 100), " KAZANDI" if yol.hp > 0.0 else " BOSS'TA" if yol.share() >= 1.0 else "", yol.clock / 60.0, yol.level + 1, yol.kills, int(yol.most_hp), yol.pain.map(func(one: float) -> int: return int(one)), yol.laces, yol.lots.filter(func(one: Dictionary) -> bool: return not one.is_empty()).map(func(one: Dictionary) -> String: return "%s%d" % [one.id, one.lv]), " ".join(body), ", ".join(gear), " ".join(top.slice(0, 6)), got, ", ".join(road)])
	print("en kalabalık %d, defter %d" % [most, yol.seen.size()])


func _rooms(runs: int) -> void:
	var oda := W5Oda.new()
	oda.on_disk = false
	var args := OS.get_cmdline_user_args()
	var daily := args.size() > 3 and args[3] == "gunluk"
	if args.size() > 3 and not daily:
		oda.disks.append(args[3])
		oda.disk = args[3]
	var won := 0
	var ends := {}
	var tally := {}
	oda.happened.connect(func(event: StringName, detail: Dictionary) -> void:
		var name: String = str(event) + (str(mini(3, detail.count)) if event == &"cut" else "")
		tally[name] = int(tally.get(name, 0)) + 1)
	for run in runs:
		oda.wins = 0
		if daily:
			oda.calendar = "2027-%02d-%02d" % [1 + run / 28, 1 + run % 28]
			oda.start(true)
		else:
			oda.bot()
		var row := PackedStringArray()
		var last := -1
		for i in 3000:
			if oda.state == "son":
				break
			if oda.room != last:
				last = oda.room
				row.append(str(oda.floor_left()))
			oda.bot()
		won += int(oda.won)
		print("%2d. koşu: oda %d%s, %d tur, %d düşman (%d düştü), zemin %s  %s" % [run + 1, oda.room + 1, " KAZANDI" if oda.won else "", oda.turn, oda.kills, oda.falls, " ".join(row), " ".join(oda.fused)])
		if not oda.won:
			ends[oda.room + 1] = int(ends.get(oda.room + 1, 0)) + 1
	ends.sort()
	if daily:
		var list := oda.days.values()
		list.sort()
		print("PUAN en az %d, orta %d, en çok %d" % [list[0], list[list.size() / 2], list[-1]])
	print("KAZANAN %d/%d  ölünen odalar %s" % [won, runs, ends])
	print("OLAY ", tally)


func _shots(folder: String) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	var frame := SubViewport.new()
	frame.size = Vector2i(1920, 1080)
	frame.size_2d_override = Vector2i(640, 360)
	frame.size_2d_override_stretch = true
	frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(frame)
	process_mode = Node.PROCESS_MODE_ALWAYS
	frame.process_mode = Node.PROCESS_MODE_PAUSABLE
	var stage := {"yol": null}
	var save := func(title: String, wait: float) -> void:
		# Dövüş görüntüsünde kart seçimi araya girmesin: robot seçer.
		var until := Time.get_ticks_msec() + int(wait * 1000.0)
		while Time.get_ticks_msec() < until:
			await get_tree().process_frame
			if stage.yol != null and stage.yol.state in ["sec", "olay"]:
				stage.yol.bot()
		await RenderingServer.frame_post_draw
		frame.get_texture().get_image().save_png(folder + "/" + title + ".png")
	var only: String = OS.get_cmdline_user_args()[2] if OS.get_cmdline_user_args().size() > 2 else ""
	# Gerçek fare ve klavye olaylarıyla oynar: düğmeler, sürükleme, F2 ve ESC.
	var aim := func(at: Vector2) -> void:
		var move := InputEventMouseMotion.new()
		move.position = at * 3.0
		move.global_position = at * 3.0
		frame.push_input(move)
	var press := func(at: Vector2, down: bool, button := MOUSE_BUTTON_LEFT) -> void:
		aim.call(at)
		var hit := InputEventMouseButton.new()
		hit.button_index = button
		hit.pressed = down
		hit.position = at * 3.0
		hit.global_position = at * 3.0
		frame.push_input(hit)
	var key := func(code: Key) -> void:
		for down: bool in [true, false]:
			var hit := InputEventKey.new()
			hit.keycode = code
			hit.physical_keycode = code
			hit.pressed = down
			frame.push_input(hit)
	if only == "w5":
		await _pit_shots(frame, save, aim, press, key)
		print("RESİM: %d geçti, %d kaldı" % [_passed, _failed])
		return
	await _walk_shots(frame, save, press, aim, key, stage, only)
	if only.begins_with("w4"):
		print("RESİM: %d geçti, %d kaldı" % [_passed, _failed])
		return
	await _pit_shots(frame, save, aim, press, key)
	print("RESİM: %d geçti, %d kaldı" % [_passed, _failed])


func _daily_test() -> void:
	var pair: Array[W5Oda] = [W5Oda.new(), W5Oda.new()]
	for oda in pair:
		oda.on_disk = false
		oda.calendar = "2026-12-28"
	pair[1].wins = 5
	pair[1].disks.append("sanal")
	pair[1].disk = "sanal"
	pair[1].found.append("yay")
	pair[1].starter = "yay"
	pair[1].teach = true
	var look := func(oda: W5Oda) -> String:
		return str([oda.cells.keys(), oda.kinds, oda.me, oda.foes.map(func(foe: Dictionary) -> Array: return [foe.kind, foe.at, foe.hp, foe.aim]), oda.cube, oda.altar, oda.patches, oda.offer, oda.charge, oda.hunger(), oda.points()])
	for oda in pair:
		oda.start(true)
	var same := true
	var first: String = look.call(pair[0])
	for i in W5Oda.ROOMS - 1:
		same = same and look.call(pair[0]) == look.call(pair[1])
		for oda in pair:
			for way in W5Oda.WAYS:
				oda.act(way)
			if oda.state == "oda":
				oda.foes.clear()
				oda._check()
		same = same and look.call(pair[0]) == look.call(pair[1])
		for oda in pair:
			if oda.state == "yama":
				oda.pick(oda.offer[0])
	check(same and pair[0].turn > 10, "günlük: kayıt, disk ve bitiriş ne olursa olsun aynı günde aynı odalar")
	var oda := pair[0]
	oda.start(true)
	check(look.call(oda) == first, "günlük: tekrar girince aynı oda")
	oda.calendar = "2026-12-29"
	oda.start(true)
	check(look.call(oda) != first, "günlük: ertesi gün başka oda")
	check(oda.best == 0 and oda.wins == 0, "günlük: macera ilerlemesine karışmaz")
	oda.act(Vector2i.ZERO)
	var after: String = look.call(oda)
	oda.undo()
	check(oda.rewinds == 1 and oda.points() == 0, "günlük: geri alma sayılır, puan eksiye düşmez")
	oda.act(Vector2i.ZERO)
	check(look.call(oda) == after, "geri alıp aynı hamleyi yapınca aynı sonuç")
	oda.room = 3
	oda.falls = 4
	oda.kills = 6
	oda.cuts = 1
	oda.turn = 10
	oda.rewinds = 1
	check(oda.points() == 1500 + 140 + 30 + 50 - 50 - 50, "günlük: puan toplamı")
	oda.state = "oda"
	oda._over(false)
	check(oda.days == ({"2026-12-29": 1620} as Dictionary[String, int]) and oda.record and oda.top == 1620, "günlük: rekor yazılır")
	oda.start(true)
	oda._over(false)
	check(oda.days["2026-12-29"] == 1620 and not oda.record, "günlük: düşük puan rekoru bozmaz")
	oda.start(true)
	oda.falls = 900
	oda.clean = false
	oda._over(true)
	check(oda.top == 1620, "günlük: hileli koşu rekor yazmaz")
	oda.days["2026-12-28"] = 5
	oda.days["2026-12-26"] = 5
	check(oda.streak() == 2, "günlük: üst üste gün")
	oda.calendar = "2026-12-30"
	check(oda.streak() == 2, "günlük: bugün oynanmadıysa dünkü seri durur")
	oda.calendar = "2027-01-02"
	check(oda.streak() == 0, "günlük: gün atlanınca seri biter")
	oda.on_disk = true
	oda.store()
	var other := W5Oda.new()
	other.restore()
	check(other.days == oda.days and other.top == 1620, "günlük: rekorlar kayıttan döner")
	var file := FileAccess.open(W5Oda.SAVE, FileAccess.WRITE)
	file.store_string('{"days": {"bozuk": 5, "2026-12-01": "x", "2026-12-02": 70}, "top": -4}')
	file.close()
	other.restore()
	check(other.days.get("2026-12-02") == 70 and not other.days.has("bozuk") and other.top == 70, "günlük: bozuk kayıt oyunu düşürmez")
	oda.on_disk = false
	DirAccess.remove_absolute(W5Oda.SAVE)
	oda.start()
	check(oda.day == "" and oda.drive() == oda.disk, "maceraya dönünce günlük kapanır")


func _loom_test() -> void:
	var oda := W5Oda.new()
	oda.on_disk = false
	oda.start()
	for item: Dictionary in W5Oda.LOOMS:
		oda.room = item.room
		for count: int in [4, 9, 20, 28, 45, 70]:
			oda._open(count)
			check(oda.cells.size() == count and oda._distances(oda.me).size() == count and oda.cells.keys().all(oda.inside), "%s %d kareyle tek parça" % [item.name, count])
	var set_up := func(room: int, holes: Array) -> void:
		oda.room = room
		oda._open(28)
		oda.loom = Rect2i(2, 1, 5, 4)
		oda.cells.clear()
		oda.kinds.clear()
		oda.foes.clear()
		oda.cube = {}
		oda.altar = {}
		for x in 5:
			for y in 4:
				if Vector2i(x, y) not in holes:
					oda.cells[Vector2i(2 + x, 1 + y)] = true
		oda.me = Vector2i(2, 1)
	set_up.call(2, [Vector2i(2, 1)])
	oda._put("tik", Vector2i(5, 2))
	oda._put("tik", Vector2i(3, 1))
	oda.kinds[Vector2i(6, 2)] = "pil"
	var ahead := oda.preview(Vector2i.ZERO, Vector2i(-1, -1), Vector3i(0, 1, 1))
	check(ahead.foes[oda.foes[0].id].gone and not ahead.foes[oda.foes[1].id].gone and oda.foes.size() == 2, "çekme önizlemesi düşeni bilir, oyunu değiştirmez")
	check(not oda.can_pull(Vector3i(0, 0, 1)) and oda.can_pull(Vector3i(0, 0, -1)), "düşmanın içine çekilmez")
	check(oda.pull(Vector3i(0, 1, 1)) and oda.foes.size() == 1 and oda.falls == 1 and oda.cells.size() == 19 and oda.kinds.get(Vector2i(2, 2)) == "pil", "zemin kayar, düşman düşer, kenardan çıkan karşıdan gelir")
	check(oda.undo() and oda.foes.size() == 2 and oda.cells.has(Vector2i(5, 2)), "çekme geri alınır")
	set_up.call(2, [])
	oda._put("tik", Vector2i(6, 4))
	oda.cube = {"at": Vector2i(3, 1), "left": 3}
	oda.charge = 0
	check(oda.own_pull(Vector2i.RIGHT) == Vector3i(0, 0, 1) and oda.pull(Vector3i(0, 0, 1)) and oda.me == Vector2i(3, 1) and oda.charge == 1, "sırayla taşınınca küp alınır")
	set_up.call(6, [])
	check(oda.slip(Vector2i(2, 1), Vector3i(0, 0, 1)) == Vector2i(1, 0) and oda.slip(Vector2i(2, 4), Vector3i(0, 0, 1)) == Vector2i(-1, 0) and oda.slip(Vector2i(2, 2), Vector3i(0, 0, 1)) == Vector2i.ZERO, "makas: karşı sıra ters kayar")
	set_up.call(10, [])
	check(oda.slip(Vector2i(2, 1), Vector3i(0, 0, 1)) == Vector2i(2, 0) and oda.slip(Vector2i(2, 1), Vector3i(1, 0, 1)) == Vector2i(0, 1), "kaçık: yatay iki kare")
	oda.room = 0
	oda._open(28)
	check(oda.pulls().is_empty() and not oda.loom.has_area(), "başka odada çekilmez")


func _pit_shots(frame: SubViewport, save: Callable, aim: Callable, press: Callable, key: Callable) -> void:
	var pit := W5Game.new()
	pit.oda.on_disk = false
	pit.oda.found.assign(["yay", "kol", "atla", "bant", "domino", "genis", "bilardo", "fay"])
	pit.oda.disks.assign(W5Oda.DISK_ORDER)
	pit.oda.best = 4
	pit.oda.days.assign({pit.oda.today(): 2400, "2020-01-01": 5100})
	pit.oda.top = 5100
	frame.add_child(pit)
	aim.call(Vector2(150, 234))
	await save.call("w5_giris", 1.0)
	press.call(Vector2(188, 160), true)
	check(pit.oda.disk == "duz", "W5: disk seçilir")
	press.call(Vector2(525, 316), true)
	check(pit.oda.state == "oda", "W5: İÇERİ GİR başlatır")
	pit.hush()
	await save.call("w5_oda", 2.5)
	var from := pit.oda.me
	for code: Key in [KEY_W, KEY_A, KEY_S, KEY_D]:
		if pit.oda.me == from:
			key.call(code)
	check(pit.oda.me != from and pit.oda.turn == 1, "W5: tuşla yürünür")
	key.call(KEY_Q)
	check(pit.oda.me == from and pit.oda.turn == 0, "W5: Q turu geri alır")
	key.call(KEY_ESCAPE)
	await get_tree().process_frame
	check(get_tree().paused, "W5: ESC duraklatır")
	key.call(KEY_ESCAPE)
	await get_tree().process_frame
	check(not get_tree().paused, "W5: ESC devam ettirir")
	get_tree().paused = false
	var cheat := func(i: int) -> void:
		pit.hush()
		pit._news.clear()
		(pit._cheats()[i][1] as Callable).call()
	cheat.call(8)
	aim.call(pit._mid(Vector2i(5, 3)))
	await save.call("w5_ders", 3.0)
	press.call(pit._mid(Vector2i(5, 3)), true, MOUSE_BUTTON_RIGHT)
	check(pit.oda.state == "yama" and pit.oda.cuts == 1, "W5: köprüye sağ tık adayı koparır")
	pit.oda.state = "oda"
	await save.call("w5_kopma", 0.38)
	pit.oda.state = "yama"
	cheat.call(9)
	await save.call("w5_sofra", 1.2)
	cheat.call(12)
	aim.call(pit._mid(pit.oda.cube.at))
	await save.call("w5_ozel", 3.0)
	cheat.call(10)
	aim.call(pit._card_area(0).get_center())
	await save.call("w5_yama", 0.8)
	press.call(pit._card_area(0).get_center(), true)
	check(pit.oda.state == "oda" and "bilardo" in pit.oda.fused and pit.oda.room == 4, "W5: yama seçilir, kaynaşır, sonraki oda açılır")
	await save.call("w5_kaynasma", 0.7)
	cheat.call(0)
	for i in 3:
		pit.oda.act(Vector2i.ZERO)
	await save.call("w5_boss", 0.6)
	cheat.call(1)
	for i in 2:
		pit.oda.act(Vector2i.ZERO)
	await save.call("w5_format", 1.5)
	cheat.call(13)
	for i in 3:
		if pit.oda.foes.all(func(foe: Dictionary) -> bool: return foe.aim.is_empty() or not foe.boss):
			pit.oda.act(Vector2i.ZERO)
	await save.call("w5_sifir", 2.6)
	cheat.call(11)
	await save.call("w5_son", 2.6)
	cheat.call(15)
	await save.call("w5_tezgah", 3.4)
	var move: Vector3i = pit._advice if pit._advice.z != 0 else pit.oda.pulls()[0]
	aim.call(pit._pull_area(move).get_center())
	await save.call("w5_cek", 0.3)
	press.call(pit._pull_area(move).get_center(), true)
	check(pit.oda.turn == 1, "W5: tezgâh okuna tıklayınca zemin kayar")
	await save.call("w5_cekildi", 0.1)
	pit._news.clear()
	cheat.call(17)
	await save.call("w5_kacik", 1.0)
	key.call(KEY_F2)
	pit._cheats_open = true
	await save.call("w5_f2", 0.2)
	pit._cheats_open = false
	cheat.call(2)
	pit.oda._eat(99)
	await save.call("w5_dustu", 1.0)
	check(pit.oda.state == "son", "W5: zemin bitince özet")
	pit.oda.state = "giris"
	pit.hush()
	pit._news.clear()
	await save.call("w5_bos", 0.1)
	press.call(Vector2(548, 118), true)
	check(pit.oda.state == "oda" and pit.oda.day == pit.oda.today() and pit.oda.clean, "W5: BUGÜNÜ OYNA günlük koşuyu açar")
	await save.call("w5_gunluk", 0.8)
	pit._news.clear()
	pit.oda.room = 7
	pit.oda.kills = 31
	pit.oda.falls = 26
	pit.oda.cuts = 9
	pit.oda.turn = 64
	pit.oda.rewinds = 2
	await save.call("w5_puan", 0.1)
	pit.oda._over(false)
	await save.call("w5_hesap", 1.5)
	press.call(Vector2(450, 202), true)
	check(pit.oda.state == "oda" and pit.oda.day == pit.oda.today() and pit.oda.points() == 0, "W5: TEKRAR DENE aynı günü açar")
	cheat.call(19)
	check(pit.oda.day != pit.oda.today() and not pit.oda.clean, "W5: başka gün denemesi rekor yazmaz")
	pit.oda._over(true)
	await save.call("w5_deneme", 1.0)
	press.call(Vector2(450, 238), true)
	check(pit.oda.state == "giris", "W5: günlükten girişe dönülür")
	pit.queue_free()


func _walk_shots(frame: SubViewport, save: Callable, press: Callable, aim: Callable, key: Callable, stage: Dictionary, only: String) -> void:
	var walk := W4Game.new()
	walk.yol.on_disk = false
	walk.yol.laces = 90
	frame.add_child(walk)
	var cheat := func(title: String) -> void:
		for row: Array in walk._cheats():
			if row[0] == title:
				(row[1] as Callable).call()
				return
		check(false, "W4: F2 satırı yok: " + title)
	var tough := func() -> void:
		walk.yol.most_hp = 90000.0
		walk.yol.hp = 90000.0
	await save.call("w4_koy", 1.2)
	if only == "w4b":
		await _walk_fights(save, key, stage, walk, cheat, tough)
		return
	if only == "w4c":
		await _walk_deep(save, press, aim, key, stage, walk, cheat, tough)
		return
	if only == "w4d":
		await _walk_bosses(save, aim, key, stage, walk, cheat, tough)
		return
	press.call(W4Mahalle.cell(1).get_center(), true)
	press.call(W4Mahalle.cell(1).get_center(), false)
	check(walk.town.held.get("id", "") == "demirci", "W4: tezgâhtan dükkân ele gelir")
	aim.call(W4Mahalle.lot(7) - Vector2(0, 16))
	await save.call("w4_koy_el", 0.3)
	press.call(W4Mahalle.lot(7) - Vector2(0, 16), true)
	press.call(W4Mahalle.lot(7) - Vector2(0, 16), false)
	check(walk.yol.house("demirci") > 0.0 and walk.yol.lots[7].lv == 1, "W4: dükkân arsaya kurulur")
	press.call(W4Mahalle.cell(1).get_center(), true)
	press.call(W4Mahalle.lot(7) - Vector2(0, 16), false)
	check(walk.yol.lots[7].lv == 2, "W4: aynısı sürüklenince büyür")
	press.call(W4Mahalle.lot(7) - Vector2(0, 16), true)
	press.call(W4Mahalle.lot(6) - Vector2(0, 16), false)
	check(walk.yol.lots[7].is_empty() and walk.yol.lots[6].lv == 2, "W4: dükkân taşınır")
	await save.call("w4_koy_kuruldu", 0.4)
	press.call(Vector2(560, 306), true)
	check(walk.yol.state == "yol", "W4: YOLA ÇIK düğmesi başlatır")
	await save.call("w4_yol", 4.0)
	key.call(KEY_ESCAPE)
	await get_tree().process_frame
	check(get_tree().paused, "W4: ESC duraklatır")
	key.call(KEY_ESCAPE)
	await get_tree().process_frame
	check(not get_tree().paused, "W4: ESC devam ettirir")
	get_tree().paused = false
	key.call(KEY_E)
	check(walk.yol.speed == 2, "W4: hız tuşu")
	walk.yol.speed = 1
	walk.yol.yell = 0.0
	press.call(walk._shout_area().get_center(), true)
	check(walk.yol.yell > 0.0, "W4: BAĞIR düğmesi")
	walk.yol.yell = 0.0
	key.call(KEY_SPACE)
	check(walk.yol.yell > 0.0, "W4: BAĞIR tuşu")
	await save.call("w4_bagir", 0.12)
	key.call(KEY_F2)
	await save.call("w4_f2", 0.3)
	press.call(walk._cheat_area(walk._cheats().map(func(row: Array) -> String: return row[0]).find("+500 BAĞCIK")).get_center(), true)
	check(walk.yol.laces >= 500 and not walk._cheats_open, "W4: F2 bağcık verir")
	stage.yol = null
	walk.yol.state = "yol"
	cheat.call("KART SEÇ")
	walk.yol.offer.assign([{"type": "organ", "id": "burun", "lv": 1}, {"type": "organ", "id": "kuyruk", "lv": 1}, {"type": "organ", "id": "mide", "lv": 1}])
	await save.call("w4_kart0", 0.6)
	aim.call(walk._card_area(1).get_center())
	await save.call("w4_kart", 0.4)
	press.call(walk._card_area(1).get_center(), true)
	check(walk.yol.lv("kuyruk") == 1, "W4: kart tek tıkla organ çıkarır")
	walk.yol._offer()
	await save.call("w4_cikti", 0.35)
	key.call(KEY_1)
	check(walk.yol.state == "yol", "W4: kart 1 tuşuyla seçilir")
	cheat.call("KAYNAŞMA KARTI")
	check(walk.yol.offer[0].type == "fuse", "W4: kaynaşma kartı çıkar")
	aim.call(walk._card_area(0).get_center())
	await save.call("w4_kaynasma", 0.8)
	press.call(walk._card_area(0).get_center(), true)
	check(walk.yol.organs.any(func(organ: Dictionary) -> bool: return W4Yol.FUSED.has(organ.id)), "W4: kaynaşır")
	await save.call("w4_kaynasti", 0.6)
	walk.yol.state = "yol"
	cheat.call("RAFA 3 EŞYA")
	aim.call(walk._shelf_area(1).get_center())
	await save.call("w4_raf", 1.0)
	var plus: int = walk.yol.worn.el.plus
	press.call(walk._shelf_area(0).get_center(), true)
	check(walk.yol.worn.el.plus == plus + 1, "W4: raftaki eş silah yapışır")
	var left := walk.yol.shelf.size()
	press.call(walk._shelf_area(0).get_center(), true, MOUSE_BUTTON_RIGHT)
	check(walk.yol.shelf.size() == left - 1, "W4: sağ tık eşyayı yer")
	walk.dress(1, [["goz", 3], ["deri", 2], ["kuyruk", 3], ["agiz", 2]])
	for id: String in ["kamyon", "berber", "halis", "besik", "turist", "mezar", "tefeci", "lokanta"]:
		walk.yol.state = "yol"
		walk.yol.grave = {"place": 1, "item": walk.yol.worn.el}
		walk.yol.meet(id)
		await save.call("w4_olay_" + id, 1.7 if id in ["kamyon", "halis"] else 0.8)
	walk.yol.state = "yol"
	walk.yol.meet("halis")
	walk._card_age = 1.0
	await get_tree().process_frame
	await get_tree().process_frame
	press.call(walk._pick_area(2).get_center(), true)
	check(walk.yol.state == "yol" and walk.yol.shelf.size() > 0, "W4: olayın gizli seçeneği çalışır")
	await save.call("w4_sonuc", 0.8)
	if only != "w4a":
		await _walk_fights(save, key, stage, walk, cheat, tough)
		await _walk_deep(save, press, aim, key, stage, walk, cheat, tough)
	walk.queue_free()
	await get_tree().process_frame


## Yol ayrımı, hamiler, huylar, havalar, kabuk, kahramanlar ve dolu mahalle.
func _walk_deep(save: Callable, press: Callable, aim: Callable, key: Callable, stage: Dictionary, walk: W4Game, cheat: Callable, tough: Callable) -> void:
	var yol := walk.yol
	stage.yol = null
	seed(5)
	cheat.call("YOL AYRIMI")
	check(yol.state == "catal" and yol.roads.size() == 3, "W4: yol ayrımı açılır")
	aim.call(walk._road_area(1).get_center())
	await save.call("w4_catal", 1.4)
	press.call(walk._road_area(1).get_center(), true)
	check(yol.state == "yol" and not (yol.road.huys as Array).is_empty(), "W4: tabelaya tıklayınca yola girilir")
	tough.call()
	await save.call("w4_yola_girdi", 0.9)
	cheat.call("YOL AYRIMI")
	await get_tree().create_timer(0.4, true, false, true).timeout
	key.call(KEY_3)
	check(yol.state == "yol", "W4: yol 3 tuşuyla seçilir")
	for i in 4:
		cheat.call("SIRADAKİ HAMİ")
		aim.call(walk._card_area(1).get_center())
		await save.call("w4_hami%d" % i, 1.5)
		check(yol.guest != "" and yol.state == "sec", "W4: hami gelir")
		if i < 3:
			press.call(walk._card_area(0).get_center(), true)
			check(yol.guest == "" and not yol.gifts.is_empty(), "W4: hediye tıklayınca alınır")
		else:
			key.call(KEY_2)
			check(yol.guest == "", "W4: hediye 2 tuşuyla alınır")
	cheat.call("ORTAK İŞ KARTI")
	check(yol.offer[0].type == "duo", "W4: ortak iş kartı çıkar")
	await save.call("w4_ortak", 1.5)
	press.call(walk._card_area(0).get_center(), true)
	check(yol.duos.size() == 1, "W4: ortak iş alınır")
	await save.call("w4_ortak_oldu", 0.5)
	cheat.call("10 HEDİYE BİRDEN")
	walk.dress(1, [["goz", 3], ["deri", 2], ["kuyruk", 2], ["agiz", 2]])
	cheat.call("10 HEDİYE BİRDEN")
	stage.yol = yol
	for i in 8:
		yol.foes.clear()
		cheat.call("HUYLU SÜRÜ (SIRADAKİ)")
		tough.call()
		if i % 2 == 1:
			cheat.call("HAVA DEĞİŞTİR")
		await save.call("w4_huy%d" % i, 1.3)
	cheat.call("KABUK SON PARÇADA")
	tough.call()
	await save.call("w4_kabuk1", 1.2)
	var boss := yol.the_boss()
	yol.crack(boss, 9)
	boss.hp = boss.max * 0.8
	await save.call("w4_kabuk0", 0.25)
	await save.call("w4_kabuk_acik", 1.4)
	stage.yol = null
	cheat.call("KÖYE DÖN")
	check(yol.state == "koy", "W4: F2 köye döndürür")
	cheat.call("MAHALLE DOLSUN")
	cheat.call("KAHRAMAN VE YOKUŞ AÇ")
	yol.laces = 640
	for i in W4Bilgi.HERO_ORDER.size():
		yol.hero = W4Bilgi.HERO_ORDER[i]
		if i in [1, 2, 3, 4]:
			aim.call(W4Mahalle.lot(i * 3) - Vector2(0, 16))
			await save.call("w4_kahraman%d" % i, 0.4)
	# Aynı işi yapan ikinci dükkân: verimi ve sebebi panelde yazar.
	yol.lots[0] = {"id": "demirci", "lv": 1}
	yol.lots[14] = {"id": "demirci", "lv": 3}
	yol.lots[4] = {"id": "trafo", "lv": 3}
	yol.count_town()
	aim.call(W4Mahalle.lot(0) - Vector2(0, 16))
	await save.call("w4_ikinci", 0.4)
	aim.call(W4Mahalle.lot(4) - Vector2(0, 16))
	await save.call("w4_hamidukkan", 0.4)
	var many := yol.lots.size()
	press.call(W4Mahalle.lot(0) - Vector2(0, 16), true)
	press.call(W4Mahalle.lot(0) - Vector2(0, 16), false)
	check(walk.town.pick == 0, "W4: dükkâna tıklayınca seçilir")
	press.call(W4Mahalle.lot(3) - Vector2(0, 16), true)
	aim.call(W4Mahalle.sell_area().get_center())
	await save.call("w4_sat", 0.4)
	press.call(W4Mahalle.sell_area().get_center(), false)
	check(yol.lots[3].is_empty() and many == yol.lots.size(), "W4: dükkân SAT alanına bırakılınca satılır")
	yol.climb = 6
	yol.hero = "paten"
	press.call(Vector2(560, 306), true)
	check(yol.state == "catal", "W4: ilk kazançtan sonra koşu yol ayrımıyla başlar")
	yol.pick_road(0)
	tough.call()
	yol.bot()
	stage.yol = yol
	await save.call("w4_cizme", 3.0)
	stage.yol = null
	yol._over(false)
	await save.call("w4_bitti", 1.0)
	for i in 30:
		yol.note("hed:" + W4Bilgi.GIFT_ORDER[i])
	for id in W4Bilgi.HUY_ORDER:
		yol.note("huy:" + id)
	for id in W4Bilgi.DUO_ORDER.slice(0, 6):
		yol.note("duo:" + id)
	walk._home()
	walk._book = true
	walk._leaf = 1
	aim.call(Vector2(60, 60))
	await save.call("w4_defter2", 0.4)
	walk._book = false


## Karışıklıklar, UCUBE ANI, Boss'lar, ölüm ve defter.
func _walk_fights(save: Callable, key: Callable, stage: Dictionary, walk: W4Game, cheat: Callable, tough: Callable) -> void:
	stage.yol = walk.yol
	for row: Array in [["DÜĞÜN KONVOYU", "w4_dugun"], ["ELEKTRİK KESİK", "w4_karanlik"], ["YERÇEKİMİ İZİNDE", "w4_izin"], ["KARGO YAĞMURU", "w4_kargo"], ["ORGANLAR GREVDE", "w4_grev"]]:
		walk.dress(1, [["yumurta", 3], ["mide", 2], ["kulak", 3], ["kafa", 3], ["kirpi", 3]], "tava")
		tough.call()
		cheat.call(row[0])
		await save.call(row[1], 4.0)
	walk.dress(0, [["burun", 3], ["kalp", 3], ["dis", 3], ["koltuk", 3], ["kol", 3], ["deri", 3]], "semsiye", 3)
	tough.call()
	cheat.call("AZMAN GELSİN")
	await save.call("w4_azman", 5.5)
	cheat.call("TAM UCUBE OL")
	tough.call()
	walk.yol.rush = 9.0
	await save.call("w4_tam", 5.0)
	walk.yol.rage = 1.0
	key.call(KEY_SPACE)
	check(walk.yol.mad > 0.0, "W4: dolunca UCUBE ANI başlar")
	await save.call("w4_ani", 1.0)
	cheat.call("İZDİHAM")
	tough.call()
	await save.call("w4_izdiham", 5.0)
	for i in 3:
		cheat.call(["BOSS: DÜĞÜM", "BOSS: SAKIZ", "BOSS: SOL TEK"][i])
		tough.call()
		for one in 900:
			await get_tree().process_frame
			tough.call()
			if walk.yol.state != "yol":
				walk.yol.bot()
			var big := walk.yol.the_boss()
			if not big.is_empty():
				big.hp = big.max * (0.9 if i < 2 else 0.2)
				big.shell = maxi(3, big.shell)
				if not big.cast.is_empty() and big.cast.wait < 0.45:
					break
		walk.yol.speed = 1
		var boss := walk.yol.the_boss()
		if boss.cast.is_empty():
			walk.yol._cast(boss, W4Yol.FOES[boss.kind].tricks[2 if i == 2 else 0][0], 1)
		boss.cast.wait = 0.5
		await get_tree().process_frame
		await save.call("w4_boss%d" % i, 0.0)
		boss.cast.wait = 0.4
		walk.yol.yell = 0.0
		walk.yol.rage = 0.0
		var gone := [0]
		var count := func(event: StringName, _detail: Dictionary) -> void: gone[0] += int(event == &"returned")
		walk.yol.happened.connect(count)
		key.call(KEY_SPACE)
		walk.yol.happened.disconnect(count)
		check(gone[0] == 1, "W4: son anda BAĞIR vuruşu iade eder %d" % i)
		await save.call("w4_iade%d" % i, 0.25)
	walk.yol.state = "yol"
	cheat.call("BOSS: SAKIZ")
	tough.call()
	for one in 700:
		await get_tree().process_frame
		if walk.yol.the_boss().get("x", 9999.0) - walk.yol.x < 120.0:
			break
	walk.yol._land(walk.yol.the_boss(), "yut")
	await save.call("w4_yut", 0.7)
	stage.yol = null
	walk.yol.state = "yol"
	walk.yol.hp = 0.5
	walk.yol.most_hp = 100.0
	walk.yol.mad = 0.0
	walk.yol.organs.assign(walk.yol.organs.filter(func(organ: Dictionary) -> bool: return organ.id not in ["deri", "kalp"]))
	walk.yol.struck(99.0)
	await save.call("w4_son", 0.9)
	check(walk.yol.state == "son" and not walk.yol.grave.is_empty(), "W4: can bitince özet açılır, mezar kalır")
	walk._home()
	await save.call("w4_koy2", 0.5)
	walk._book = true
	for kind: String in ["react:kor+koku", "react:camur+cereyan", "relic:ayna", "wevo:tava", "fuse:ejder", "evo:goz", "org:dis"]:
		walk.yol.note(kind)
	await save.call("w4_defter", 0.5)


## Yol ayrımının öbür ucundaki üç Boss: her hamlesi ekranda görünür, son anda BAĞIR iade eder.
func _walk_bosses(save: Callable, aim: Callable, key: Callable, stage: Dictionary, walk: W4Game, cheat: Callable, tough: Callable) -> void:
	var yol := walk.yol
	yol.place = 0
	for place in 3:
		seed(11 + place)
		cheat.call("YOL AYRIMI")
		aim.call(walk._road_area(place).get_center())
		await save.call("w4_yolboss%d" % place, 0.9)
		yol.pick_road(place)
		walk.dress(mini(2, place + 1), [["goz", 2]])
	stage.yol = yol
	for row: Array in [["ÇEKECEK", [["uzat", 1], ["siyir", 0], ["cifte", 2]]], ["ÇAMAŞIR ANA", [["sikma", 0], ["kopuk", 1], ["coraplar", 1], ["zipla", 2]]], ["SÜPÜRGE", [["hortum", 0], ["vakum", 0], ["torba", 1], ["turbo", 2]]]]:
		cheat.call("BOSS: " + row[0])
		cheat.call("10 HEDİYE BİRDEN")
		tough.call()
		yol.speed = 3
		var until := Time.get_ticks_msec() + 9000
		while Time.get_ticks_msec() < until:
			await get_tree().process_frame
			tough.call()
			if yol.state != "yol":
				yol.bot()
			var near := yol.the_boss()
			if not near.is_empty() and near.x - yol.x < 110.0:
				break
		yol.speed = 1
		var boss := yol.the_boss()
		check(not boss.is_empty() and W4Yol.FOES[boss.kind].boss == row[0], "W4: F2 o Boss'u getirir: " + row[0])
		if boss.is_empty():
			continue
		for act: Array in row[1]:
			boss.hp = boss.max * [0.9, 0.5, 0.2][act[1]]
			boss.form = act[1]
			boss.shell = 4
			boss.open = 0.0
			boss.stun = 0.0
			boss.mad = 0.0
			yol._cast(boss, act[0], 1)
			boss.cast.fake = false
			boss.cast.wait = 0.62
			await save.call("w4_%s_a" % act[0], 0.3)
			await save.call("w4_%s_b" % act[0], 0.62)
			tough.call()
			for i in 6:
				yol.spawn(W4Yol.CROWD[yol.place][i % 5], 1).x = yol.x + 60.0 + i * 26.0
		boss.mad = 0.0
		boss.stun = 0.0
		boss.shell = 4
		boss.open = 0.0
		yol._cast(boss, row[1][0][0], 1)
		boss.cast.fake = false
		boss.cast.wait = 0.4
		yol.yell = 0.0
		yol.rage = 0.0
		var gone := [0]
		var count := func(event: StringName, _detail: Dictionary) -> void: gone[0] += int(event == &"returned")
		yol.happened.connect(count)
		key.call(KEY_SPACE)
		yol.happened.disconnect(count)
		check(gone[0] == 1, "W4: son anda BAĞIR iade eder: " + row[0])
	stage.yol = null
	yol.state = "yol"
	yol._fallen(yol.the_boss())
	await save.call("w4_supurge_bitti", 1.2)
	check(yol.state == "son", "W4: SÜPÜRGE de son Boss'tur")
	walk._home()
	walk._book = true
	walk._leaf = 1
	aim.call(Vector2(60, 60))
	for id in W4Yol.BOSS_ORDER:
		yol.note("boss:" + id)
	await save.call("w4_defter_boss", 0.4)


## World 4: her organ, silah, olay seçeneği ve Boss vuruşu en az bir kez gerçekten çalışır.
func _walk_test() -> void:
	var yol := W4Yol.new()
	yol.on_disk = false
	yol.start()
	check(yol.state == "yol" and yol.worn.el.id == "terlik" and yol.organs.is_empty(), "yürüyüş başlar")
	for id in W4Yol.ORDER:
		check(W4Yol.ORGANS.has(id) and W4Yol.EVOLVED.has(id), "organın olgun hali var: " + id)
	for id in W4Yol.FUSE_ORDER:
		check(W4Yol.FUSED[id].from.all(func(one: String) -> bool: return W4Yol.ORGANS.has(one)), "kaynaşmanın parçaları var: " + id)
	check(W4Yol.ITEM_ORDER.size() == W4Yol.ITEMS.size() and W4Yol.EVENT_ORDER.size() == W4Yol.EVENTS.size(), "eşya ve olay sıraları tam")
	for id in W4Yol.EVENT_ORDER:
		check(W4Game.FACES.has(id), "olayın yüzü var: " + id)
		for row: Array in W4Yol.EVENTS[id].pick:
			check(row.size() < 3 or W4Yol.ORGANS.has(row[2]), "gizli seçeneğin organı var: " + id)
	var fresh := func() -> Dictionary:
		# İlk yürüyüş gibi: yol ayrımı ve huy yok.
		yol.best = 0
		yol.start()
		yol.foes.clear()
		yol.shots.clear()
		yol._spawn_in = 9999.0
		var foe := yol.spawn("dolap", 1)
		foe.hp = 1e6
		foe.max = 1e6
		foe.x = yol.x + 40.0
		foe.stun = 50.0
		return foe
	# Organlar vurur.
	for id: String in W4Yol.ORDER + W4Yol.FUSE_ORDER:
		for lv: int in [1, 3]:
			var foe: Dictionary = fresh.call()
			yol.worn.erase("el")
			yol.organs.assign([{"id": id, "lv": lv, "wait": 0.0, "tied": 0.0, "pulse": 0.0}])
			yol._sum()
			yol.hp = yol.most_hp * 0.5
			var hp := yol.hp
			for i in 90:
				yol.tick(0.04)
			match id:
				"kol", "kafa", "dis":
					check(foe.hp == foe.max, "tek başına vurmaz: " + id)
				"deri":
					check(yol.stat.zirh >= lv and yol.most_hp > W4Yol.HP, "deri can ve zırh verir")
				"kalp":
					check(yol.hp > hp, "kalp can doldurur")
				_:
					check(foe.hp < foe.max, "organ vurur: %s Sv.%d" % [id, lv])
	# Fazla kol ve ikinci kafa başkasını çoğaltır.
	fresh.call()
	yol.organs.assign([{"id": "kol", "lv": 3, "wait": 0.0, "tied": 0.0, "pulse": 0.0}])
	for i in 60:
		yol.tick(0.04)
	check(yol.tally.get("kol", 0.0) > 0.0, "fazla kol silahı sallar")
	fresh.call()
	yol.organs.assign([{"id": "kafa", "lv": 3, "wait": 0.0, "tied": 0.0, "pulse": 0.0}, {"id": "kuyruk", "lv": 1, "wait": 0.0, "tied": 0.0, "pulse": 0.0}])
	var twice := [0]
	var hear := func(event: StringName, _detail: Dictionary) -> void: twice[0] += int(event == &"twice")
	yol.happened.connect(hear)
	for i in 200:
		yol.tick(0.04)
	yol.happened.disconnect(hear)
	check(twice[0] >= 1, "ikinci kafa organı iki kez çalıştırır")
	# Silahlar.
	for id in W4Yol.WEAPONS:
		for plus: int in [0, 3]:
			var foe: Dictionary = fresh.call()
			yol.worn.el = {"id": id, "rar": 0, "tier": 0, "plus": plus, "stats": {}, "curse": false}
			for i in 60:
				yol.tick(0.04)
			check(foe.hp < foe.max and yol.tally.get("el", 0.0) > 0.0, "silah vurur: %s +%d" % [id, plus])
	# Tepkimeler.
	for a in 4:
		for b in range(a + 1, 4):
			var foe: Dictionary = fresh.call()
			yol._soak(foe, W4Yol.SOLE_ORDER[a], 10.0, "el")
			yol._soak(foe, W4Yol.SOLE_ORDER[b], 10.0, "el")
			check("react:%s+%s" % [W4Yol.SOLE_ORDER[a], W4Yol.SOLE_ORDER[b]] in yol.seen, "tepkime olur %d%d" % [a, b])
	# Kart: büyür, olgunlaşır, kaynaşır, yer açılır.
	fresh.call()
	for i in 3:
		for id: String in ["goz", "anten"]:
			yol.state = "sec"
			yol.take({"type": "organ", "id": id, "lv": 1})
	check(yol.lv("goz") == 3 and yol.lv("anten") == 3 and yol.fusable("uydu"), "üç kart organı olgunlaştırır")
	yol._offer()
	check(yol.offer[0].type == "fuse", "kaynaşma kartı en başta gelir")
	yol.take(yol.offer[0])
	check(yol.organs.size() == 1 and yol.has_part("goz") and yol.freak() >= 1, "kaynaşınca bedende yer açılır, parça sayılır")
	for i in 60:
		yol._offer()
		check(yol.offer.size() == 3 and yol.offer.all(func(card: Dictionary) -> bool: return card.id not in ["goz", "anten"]), "kaynaşan parça bir daha çıkmaz")
		if yol.lv(yol.offer[0].id) == 0 and yol.organs.size() >= yol.room():
			check(yol.offer[0].type != "organ", "beden dolunca yeni organ gelmez")
		yol.take(yol.offer[0])
	check(yol.organs.size() <= yol.room(), "beden taşmaz")
	# Eşya: yapışır, üçüncüde huy değiştirir, lanetli çıkmaz, kötüsü rafa çıkmaz.
	fresh.call()
	for i in 3:
		yol.shelf.assign([yol.roll(0, "terlik")])
		check(yol.wear(0), "eş silah yapışır")
	check(yol.worn.el.plus == 3 and "wevo:terlik" in yol.seen, "üçüncü yapışma silahın huyunu değiştirir")
	yol.shelf.assign([yol.roll(1, "tava")])
	yol.worn.el.curse = true
	check(not yol.wear(0) and yol.worn.el.id == "terlik", "lanetli silah çıkmaz")
	yol.worn.el.curse = false
	check(yol.wear(0) and yol.worn.el.id == "tava", "silah değişir")
	yol.worn.kafa = yol.roll(3, "tencere")
	yol.shelf.clear()
	yol.drop(0, 0.0, {"id": "huni", "rar": 0, "tier": 0, "plus": 0, "stats": {"sans": 0.1}, "curse": false})
	check(yol.shelf.is_empty(), "işe yaramayan eşya rafa çıkmadan yenir")
	for i in 9:
		yol.drop(3)
	check(yol.shelf.size() <= W4Yol.SHELF, "raf taşmaz")
	# Yol olayları: her seçenek çalışır ve bir şey söyler.
	for id in W4Yol.EVENT_ORDER:
		for at in 3:
			for full: bool in [false, true]:
				fresh.call()
				yol.laces = 200
				yol.grave = {"place": 0, "item": yol.roll(1, "tava")}
				if full:
					for one: String in W4Yol.ORDER.slice(0, 5):
						yol._raise(one)
				yol.event = id
				yol.state = "olay"
				yol.picks = []
				if at >= W4Yol.EVENTS[id].pick.size():
					continue
				yol.picks.append(W4Yol.EVENTS[id].pick[at] + (["", at] if (W4Yol.EVENTS[id].pick[at] as Array).size() < 3 else [at]))
				check(yol.choose(0) != "" and yol.state in ["yol", "son"] and yol.organs.size() <= yol.room(), "olay konuşur: %s %d" % [id, at])
	fresh.call()
	yol.meet("kamyon")
	check(yol.picks.size() == 2, "gizli seçenek organsız görünmez")
	yol._raise("deri")
	yol.state = "yol"
	yol.meet("kamyon")
	check(yol.picks.size() == 3, "gizli seçenek organla açılır")
	yol.state = "yol"
	yol._met.assign(["besik", "halis", "kunduraci"])
	check(yol._who() == "anne", "beşiğin annesi iki olay sonra gelir")
	yol._met.assign(["tefeci", "halis", "kunduraci"])
	yol.debt = true
	check(yol._who() == "tahsilat", "borç unutulmaz")
	# Karışıklıklar.
	for id: String in W4Yol.CHAOS:
		var foe: Dictionary = fresh.call()
		yol.worn.erase("el")
		yol.party(id)
		for i in 330:
			yol.tick(0.04)
			if yol.state != "yol":
				yol.bot()
		check(yol.chaos == "", "karışıklık biter: " + id)
		if id == "izin":
			check(foe.hp < foe.max * 0.5, "yerçekimi dönünce çakılırlar")
	# Boss vuruşları: yenir, son anda BAĞIR iade eder, erken BAĞIR etmez.
	for place in 3:
		for kind: String in W4Yol.CASTS:
			var who: String = ""
			for one: String in W4Yol.BOSSES[place]:
				if W4Yol.FOES[one].tricks.any(func(list: Array) -> bool: return kind in list):
					who = one
			if who == "":
				continue
			for when in 3:
				fresh.call()
				yol.foes.clear()
				yol._raise("goz")
				yol.organs[0].wait = 999.0
				yol.place = place
				yol._weapon = 999.0
				var boss := yol.spawn(who, 1)
				boss.x = yol.x + 60.0
				boss.wait = 999.0
				yol.most_hp = 5000.0
				yol.hp = 5000.0
				yol._cast(boss, kind, 1)
				if when == 0:
					for i in 300:
						yol.tick(0.02)
						if boss.cast.is_empty():
							break
					check(yol.hp < 5000.0 or kind in ["suru", "delir", "turbo", "coraplar"], "Boss vuruşu yakar: " + kind)
				else:
					boss.cast.wait = 0.4 if when == 1 else 0.9
					yol.yell = 0.0
					yol.shout()
					check(boss.cast.is_empty() == (when == 1), "%s: %s" % [kind, "iade edilir" if when == 1 else "erken bağırınca sürer"])
	fresh.call()
	yol.foes.clear()
	yol._weapon = 999.0
	var gum := yol.spawn("sakiz", 1)
	gum.x = yol.x + 60.0
	yol.hp = 400.0
	yol.most_hp = 400.0
	yol._land(gum, "cal")
	check(not yol.worn.has("el"), "SAKIZ silahı çalar")
	gum.stolen_hp = 0.0
	yol._tricks(gum, 0.01)
	check(yol.worn.has("el"), "dövülünce silahı tükürür")
	yol._land(gum, "yut")
	check(yol.gulp > 0.0 and yol.shout() and yol.gulp <= 0.0, "midede BAĞIR tükürtür")
	yol.rage = 1.0
	check(yol.shout() and yol.mad > 0.0 and not yol.struck(50.0), "UCUBE ANI'nda yara alınmaz")
	# Boss devrilir: hatıra, sonraki yer.
	yol.mad = 0.0
	yol._wound(gum, 1e9, "el")
	check(yol.state == "sec" and yol.offer.size() == 3 and yol.offer[0].type == "relic", "Boss devrilince hatıra seçilir")
	yol.take(yol.offer[0])
	check(yol.place == 1 and yol.state == "catal" and yol.roads.size() == 3, "Boss'tan sonra yol üçe ayrılır")
	yol.pick_road(1)
	check(yol.state == "yol" and yol.x == 0.0 and not (yol.road.huys as Array).is_empty(), "seçilen yola girilir")
	# İki canlar.
	fresh.call()
	yol.backup = 1
	yol.struck(9999.0)
	check(yol.state == "yol" and yol.hp > 0.0 and yol.backup == 0, "BAKİ yedeği bir kez kaldırır")
	yol.struck(9999.0)
	check(yol.state == "son" and yol.hp <= 0.0 and int(yol.grave.place) == 0, "ölünce mezar kalır")
	_town_test(yol)
	_deep_test(yol, fresh)
	_boss_test(yol, fresh)
	yol.best = 0
	yol.lots[6] = {"id": "taban", "lv": 1}
	yol.lots[7] = {"id": "firin", "lv": 1}
	yol.start()
	check(yol.state == "sec" and yol.offer.size() == 3, "DOĞUMEVİ ilk organı seçtirir")
	yol.laces = 777
	yol.on_disk = true
	yol.grave = {"place": 1, "item": yol.roll(2, "tava")}
	yol.store()
	var back := W4Yol.new()
	back.restore()
	check(back.laces == yol.laces and back.lots[7].id == "firin" and back.house("firin") == yol.house("firin") and back.grave.item.id == "tava", "W4 kaydı geri gelir")
	var old := FileAccess.open(W4Yol.SAVE, FileAccess.WRITE)
	old.store_string('{"version":2,"laces":321,"houses":{"firin":2},"best":2,"wins":1,"seen":["shoe:bot"],"speed":2}')
	old.close()
	back.restore()
	check(back.laces > 321 and back.house("firin") > 0.0 and back.wins == 1 and back.climb_best == 1 and back.seen.is_empty(), "KIRKAYAK kaydından bağcık ve köy taşınır")
	old = FileAccess.open(W4Yol.SAVE, FileAccess.WRITE)
	old.store_string('{"version":3,"laces":13,"houses":{"can":1,"demirci":6,"kokucu":1,"nefes":1,"taban":3,"tek":1,"vitrin":1},"best":3,"wins":1,"seen":["org:goz"],"speed":1}')
	old.close()
	back.restore()
	var kept := back.lots.filter(func(one: Dictionary) -> bool: return not one.is_empty())
	check(kept.size() == 7 and back.land == 9 and back.laces > 60 and kept.any(func(one: Dictionary) -> bool: return one.id == "demirci" and one.lv == 3) and kept.any(func(one: Dictionary) -> bool: return one.id == "parfum"), "eski köy yeni mahalleye dükkânlarıyla taşınır, fazlası bağcık olur (%d)" % back.laces)


## MAHALLE: kurulur, birleşir, komşusunu sever, satılır, arsa açılır.
func _town_test(yol: W4Yol) -> void:
	yol.best = 3
	yol.wins = 1
	yol.laces = 1000
	for i in yol.lots.size():
		yol.lots[i] = {}
	yol.land = 4
	yol.count_town()
	for id in W4Bilgi.SHOP_ORDER:
		for other: String in W4Bilgi.SHOPS[id].likes + W4Bilgi.SHOPS[id].hates:
			check(W4Bilgi.SHOPS.has(other) and other != id, "komşu gerçek: %s, %s" % [id, other])
		check(not W4Bilgi.SHOPS[id].has("patron") or W4Bilgi.PATRONS[W4Bilgi.SHOPS[id].patron].shop == id, "haminin dükkânı: " + id)
	check(yol.build("firin", 6) and yol.laces == 980 and is_equal_approx(yol.house("firin"), 1.0), "dükkân kurulur")
	check(not yol.build("firin", 0) and not yol.build("demirci", 6), "kapalı ve dolu arsaya kurulmaz")
	check(yol.build("firin", 6) and yol.lots[6].lv == 2 and is_equal_approx(yol.house("firin"), 2.2), "aynısı üstüne konunca büyür")
	check(yol.build("kombi", 7) and is_equal_approx(yol.house("firin"), 3.3), "seven komşu bir buçuk kat çalıştırır")
	check(yol.build("rogar", 11) and is_equal_approx(yol.house("firin"), 2.2), "sevmeyen komşu düşürür")
	check(yol.move_shop(11, 12) == "tasindi" and is_equal_approx(yol.house("firin"), 3.3), "taşınınca kavga biter")
	check(yol.move_shop(12, 7) == "yer" and yol.lots[7].id == "rogar", "dolu arsayla yer değişir")
	var cost := yol.land_cost()
	var had := yol.laces
	check(yol.buy_land() and yol.open_lot(W4Bilgi.LAND[4]) and yol.laces == had - cost, "arsa açılır")
	var back := yol.sell_price(6)
	had = yol.laces
	check(yol.sell(6) and yol.laces == had + back and yol.house("firin") == 0.0, "dükkân satılır")
	# Aynı işi yığmak kazandırmaz: ikinci dükkân yarım, üçüncüsü çeyrek çalışır; büyüğü tam kalır.
	for i in yol.lots.size():
		yol.lots[i] = {}
	yol.laces = 9000
	yol.build("demirci", 6)
	yol.build("demirci", 12)
	check(is_equal_approx(yol.house("demirci"), 1.5) and is_equal_approx(yol.mood(12, "demirci", -1, 1), 0.5), "ikinci demirci yarım çalışır")
	yol.lots[12].lv = 3
	yol.count_town()
	check(is_equal_approx(yol.house("demirci"), 4.5) and yol.bigger(6, "demirci") == 1, "büyüğü tam, küçüğü yarım çalışır")
	check(yol.move_shop(6, 7) == "tasindi" and is_equal_approx(yol.house("demirci"), 4.5), "yeri değişince kural bozulmaz")
	for i in yol.lots.size():
		yol.lots[i] = {}
	yol.count_town()
	var few := W4Yol.new()
	check(few.open_shops().size() == 5 and few.heroes() == (["tek"] as Array[String]) and few.climb_top() == 0, "yeni oyuncu yalnız beş dükkân ve bir kahraman görür")


## Her yerin iki Boss'u var; yol ayrımı ikisini de gösterir ve seçilen gerçekten gelir.
func _boss_test(yol: W4Yol, fresh: Callable) -> void:
	check(W4Yol.BOSS_ORDER.size() == 6, "altı Boss var")
	for i in 6:
		var kind := W4Yol.BOSS_ORDER[i]
		var row := W4Yol.FOES[kind]
		check(kind in W4Yol.BOSSES[i / 2], "Boss kendi yerindedir: " + kind)
		check(row.has("boss") and row.weak in W4Yol.SOLES and row.hard in W4Yol.SOLES and row.weak != row.hard and row.tricks.size() == 3, "Boss satırı tam: " + kind)
		check(W4Game.LINES.has(kind) and W4Game.FORMS[kind].size() == 2, "Boss'un sözleri var: " + kind)
		var all := []
		for list: Array in row.tricks:
			all.append_array(list)
			check(list.all(func(one: String) -> bool: return W4Yol.CASTS.has(one)), "hamleleri tanımlı: " + kind)
		check(row.tricks[2] != row.tricks[0] and row.tricks[1] != row.tricks[0], "her hâli başka dövüşür: " + kind)
	# Yol ayrımı: iki Boss da tabelada, seçilen yolun sonunda o bekler.
	for place in 3:
		for turn in 3:
			fresh.call()
			yol.place = place
			yol._fork()
			var shown := yol.roads.map(func(one: Dictionary) -> String: return one.boss)
			check(W4Yol.BOSSES[place].all(func(one: String) -> bool: return one in shown), "yol ayrımında iki Boss da var")
			var want: String = yol.roads[turn].boss
			yol.pick_road(turn)
			if yol.state == "sec":
				yol.take(yol.offer[0])
			yol.most_hp = 90000.0
			yol.hp = 90000.0
			yol.to_the_boss()
			for i in 400:
				yol.tick(0.03)
				if yol.state != "yol":
					yol.bot()
				if not yol.the_boss().is_empty():
					break
			check(yol.the_boss().get("kind", "") == want, "yolun sonunda tabeladaki Boss gelir: " + want)
	var heard: Array[String] = []
	var ear := func(event: StringName, _detail: Dictionary) -> void: heard.append(str(event))
	yol.happened.connect(ear)
	var ready := func(kind: String, form: int) -> Dictionary:
		fresh.call()
		yol.foes.clear()
		yol.place = W4Yol.BOSS_ORDER.find(kind) / 2
		yol.road.boss = kind
		yol._weapon = 999.0
		var boss := yol.spawn(kind, 1)
		boss.x = yol.x + 60.0
		boss.wait = 999.0
		boss.form = form
		boss.hp = boss.max * [0.9, 0.5, 0.2][form]
		yol.most_hp = 9000.0
		yol.hp = 9000.0
		heard.clear()
		return boss
	# ÇEKECEK: eşyayı rafa sıyırır (silahı değil), sürüyü üstüne çeker, ikinci hâlinde bir kez numara yapar.
	var boss: Dictionary = ready.call("cekecek", 0)
	var hat := W4Yol.ITEM_ORDER.filter(func(id: String) -> bool: return W4Yol.ITEMS[id].slot == W4Yol.SLOTS[1])[0] as String
	yol.worn[W4Yol.SLOTS[1]] = yol.roll(1, hat)
	var gun: Dictionary = yol.worn.get("el", {})
	yol.shelf.clear()
	yol._land(boss, "siyir")
	check(not yol.worn.has(W4Yol.SLOTS[1]) and yol.shelf.size() == 1 and yol.worn.get("el", {}) == gun and "peeled" in heard, "ÇEKECEK eşyayı rafa atar, silaha dokunmaz")
	check(yol.wear(0) and yol.worn.has(W4Yol.SLOTS[1]), "sıyrılan eşya raftan geri giyilir")
	yol.worn[W4Yol.SLOTS[1]] = yol.roll(1, hat)
	yol.shelf.clear()
	for i in W4Yol.SHELF:
		yol.shelf.append(yol.roll(1))
	yol._land(boss, "siyir")
	check(yol.shelf.size() == W4Yol.SHELF and not yol.worn.has(W4Yol.SLOTS[1]), "raf doluyken de taşmaz")
	var far := yol.spawn("corap", 1)
	far.x = yol.x + 250.0
	yol._land(boss, "kasik")
	check(absf(far.x - yol.x) <= 47.0, "ÇEKECEK sürüyü üstüne kaşıklar")
	boss = ready.call("cekecek", 1)
	yol._cast(boss, "uzat", 1)
	for i in 200:
		yol.tick(0.02)
		if boss.cast.is_empty():
			break
	check(heard.count("feint") == 1 and heard.count("cast_done") >= 1, "ÇEKECEK bir kez numara yapar, sonra vurur")
	# ÇAMAŞIR ANA: köpürtür, sürüyü yutup iyileşir; aç kalırsa kabuğunu yer.
	boss = ready.call("makine", 1)
	var dirty := yol.spawn("corap", 1)
	dirty.x = boss.x + 30.0
	dirty.huy = ""
	dirty.burn = 4.0
	boss.smell = 3
	yol._land(boss, "kopuk")
	check(dirty.burn == 0.0 and boss.smell == 0 and dirty.huy == "sabunlu", "ÇAMAŞIR ANA dertleri yıkar, sürüyü sabunlar")
	var was: float = boss.hp
	yol._land(boss, "coraplar")
	check(boss.hp > was and yol.foes.size() == 1 and "socks" in heard, "ÇAMAŞIR ANA sürüyü yutup iyileşir")
	was = boss.hp
	var plates: int = boss.shell
	yol._land(boss, "coraplar")
	check(boss.hp == was and boss.shell == plates - 2 and boss.stun > 0.0 and "starved" in heard, "sürü bitince aç kalır, kendi kabuğunu yer")
	boss.shell = 5
	heard.clear()
	for kind: String in ["corap", "bomba", "hirsiz"]:
		yol.spawn(kind, 1).x = boss.x
	yol._land(boss, "coraplar")
	check("choked" in heard and boss.shell == 2 and yol.foes.size() == 2 and yol.foes.any(func(foe: Dictionary) -> bool: return foe.kind == "hirsiz"), "bombayı yutunca ağzında patlar, hırsızı yutmaz")
	yol.foes.assign([boss])
	boss.hp = boss.max * 0.639
	yol.spawn("corap", 1).x = boss.x
	yol._land(boss, "coraplar")
	check(boss.hp >= boss.max * 0.639 and boss.hp <= boss.max * 0.6401, "iyileşme önceki hâline döndürmez")
	boss.x = yol.x + 90.0
	yol._land(boss, "zipla")
	check(boss.x == yol.x + 30.0, "ÇAMAŞIR ANA tepene atlar")
	# SÜPÜRGE: en güvendiğin haminin hediyelerini çeker; kabuk kırılınca, iade edilince ya da süre dolunca geri gelir.
	for way in 3:
		boss = ready.call("supurge", 0)
		for id: String in W4Bilgi.GIFT_ORDER.slice(0, 3):
			yol._accept(id)
		var mine: String = W4Bilgi.GIFT_ORDER[0]
		yol._land(boss, "vakum")
		check(yol.sucked == W4Bilgi.GIFTS[mine].of and yol.gift(mine) == 0 and yol.by(mine) == 0.0 and yol.rank(mine) == 1, "SÜPÜRGE hediyeleri çeker, silmez")
		match way:
			0: yol.crack(boss, 99)
			1:
				yol._cast(boss, "hortum", 1)
				yol._give_back(boss)
			2:
				boss.trick = 99.0
				for i in 240:
					yol.tick(0.04)
					if yol.state != "yol":
						yol.bot()
					boss.trick = 99.0
		check(yol.sucked == "" and yol.gift(mine) == 1 and "unsucked" in heard, "hediyeler geri gelir (%d)" % way)
	boss = ready.call("supurge", 1)
	yol._land(boss, "torba")
	var target := yol.spawn("corap", 1)
	target.max = 9000.0
	target.hp = 9000.0
	check(yol.dust > 0.0 and yol.foes.size() >= 8, "torba patlayınca toz ve sürü gelir")
	yol._cast(boss, "turbo", 1)
	boss.cast.wait = 0.01
	yol.tick(0.02)
	check(boss.mad > 0.0 and boss.wild == "turbo", "SÜPÜRGE turboya takar")
	yol.rage = 1.0
	yol.shout()
	check(boss.mad <= 0.0, "UCUBE ANI turboyu durdurur")
	yol.mad = 0.0
	yol.place = 0
	yol._fallen(boss)
	check(yol.seen.has("boss:supurge"), "yenilen Boss deftere yazılır")
	yol.happened.disconnect(ear)


## Hediye, ortak iş, huy, hava, kabuk, eşya huyu ve kahramanların her biri gerçekten işler.
func _deep_test(yol: W4Yol, fresh: Callable) -> void:
	check(W4Bilgi.GIFT_ORDER.size() == W4Bilgi.GIFTS.size() and W4Bilgi.GIFT_ORDER.size() == 40 and W4Bilgi.HUY_ORDER.size() == W4Bilgi.HUYS.size(), "hediye ve huy sıraları tam")
	for id in W4Bilgi.GIFT_ORDER:
		check("{v}" in W4Bilgi.GIFTS[id].text or W4Bilgi.most(id) == 1, "hediyenin sayısı yazar: " + id)
	for id in W4Bilgi.PATRON_ORDER:
		check(W4Bilgi.GIFT_ORDER.filter(func(one: String) -> bool: return W4Bilgi.GIFTS[one].of == id).size() == 5, "haminin beş hediyesi var: " + id)
	# Her koşuda dört hami gezer, dükkânı olan hep aradadır, aynısı arka arkaya gelmez.
	yol.lots[0] = {"id": "salon", "lv": 1}
	for i in 12:
		fresh.call()
		check(yol.patrons().size() == 4 and "tombala" in yol.patrons(), "koşuda dört hami gezer")
		var before := ""
		for k in 6:
			yol._visit()
			check(yol.guest != before, "aynı hami arka arkaya gelmez")
			before = yol.guest
			yol.take(yol.offer[0])
	# En katlı dükkânın hamisi ilk gelir; dördü tanıyınca başkası gelmez, hediyeler dağılmaz.
	yol.lots[0] = {"id": "salon", "lv": 1}
	yol.lots[14] = {"id": "kombi", "lv": 3}
	for i in 4:
		yol.lots[2 + i * 2] = {"id": ["trafo", "kan", "parfum", "bileyci"][i], "lv": 1}
	yol.count_town()
	fresh.call()
	check(yol._visit() and yol.guest == "sevket", "en katlı dükkânın hamisi ilk gelir")
	yol.take(yol.offer[0])
	check(yol._visit() and yol.house(W4Bilgi.PATRONS[yol.guest].shop) > 0.0, "ikinci gelen de dükkânı olandır")
	yol.take(yol.offer[0])
	for i in 16:
		if yol._visit():
			yol.take(yol.offer[-1])
	check(W4Bilgi.PATRON_ORDER.filter(func(id: String) -> bool: return yol.trust(id) > 0).size() <= 4, "hediyeler dörtten çok hamiye dağılmaz")
	for i in yol.lots.size():
		yol.lots[i] = {}
	yol.count_town()
	# Her hami gelir, hediyesi alınır, kademe büyür; bitince uğramaz.
	for id in W4Bilgi.PATRON_ORDER:
		fresh.call()
		var turns := 0
		while yol._visit(id) and turns < 40:
			turns += 1
			yol.take(yol.offer[0])
		check(turns >= 11 and yol.trust(id) == 5 and yol._left_of(id).is_empty(), "%s hediyelerini bitirir (%d)" % [id, turns])
	for id in W4Bilgi.DUO_ORDER:
		fresh.call()
		for one: String in W4Bilgi.GIFT_ORDER:
			if W4Bilgi.GIFTS[one].of in W4Bilgi.DUOS[id].of and yol.trust(W4Bilgi.GIFTS[one].of) < 2:
				yol._accept(one)
		yol.duos.assign(W4Bilgi.DUO_ORDER.filter(func(one: String) -> bool: return one != id))
		yol._visit(W4Bilgi.DUOS[id].of[0])
		check(yol.offer[0].type == "duo" and yol.offer[0].id == id, "ortak iş kartı gelir: " + id)
		yol.take(yol.offer[0])
		check(id in yol.duos and yol.state == "yol", "ortak iş alınır: " + id)
	# Bütün hediyeler ve ortak işler takılıyken her huy ve havada oyun bozulmaz.
	for hava in W4Bilgi.HAVA_ORDER:
		fresh.call()
		yol.road.hava = hava
		yol.road.huys = W4Bilgi.HUY_ORDER.duplicate()
		for id in W4Bilgi.GIFT_ORDER:
			yol.gifts[id] = W4Bilgi.most(id)
		yol.duos.assign(W4Bilgi.DUO_ORDER)
		for item: String in ["tencere", "kapak", "takunya", "pil"]:
			yol.worn[W4Yol.ITEMS[item].slot] = {"id": item, "rar": 3, "tier": 1, "plus": 0, "stats": {}, "curse": false}
		for one: String in W4Yol.ORDER.slice(0, 6):
			yol._raise(one)
		yol._sum()
		yol.most_hp = 1e6
		yol.hp = 1e6
		yol._spawn_in = 0.0
		for i in 700:
			yol.tick(0.04)
			if yol.state != "yol":
				yol.bot()
		check(yol.kills > 20, "her şey takılıyken yol yürür: %s, %d ezik" % [hava, yol.kills])
	# Huylar.
	var hit := func(huy: String, src: String, sole: String, dmg := 1.0) -> float:
		var foe: Dictionary = fresh.call()
		yol.stat.sans = -999.0
		yol._give_huy(foe, huy)
		foe.hp = 1e6
		yol.hurt(foe, {"dmg": dmg * 10.0, "sole": sole, "src": src, "stun": 0.0, "knock": 0.0})
		return 1e6 - foe.hp
	check(is_equal_approx(hit.call("zirhli", "el", ""), 2.2) or hit.call("zirhli", "el", "") < 3.0, "ZIRHLI hafif vuruşu yutar")
	check(hit.call("zirhli", "el", "", 10.0) > 80.0, "ZIRHLI sert vuruşu tutamaz")
	check(hit.call("kalkanli", "el", "") < 2.0 and hit.call("kalkanli", "goz", "") > 9.0, "KALKANLI yalnız silahı sektirir")
	check(hit.call("hayalet", "el", "") < 2.0 and hit.call("hayalet", "el", "kor") > 9.0, "HAYALET dertle tutulur")
	var soap: Dictionary = fresh.call()
	yol._give_huy(soap, "sabunlu")
	yol.hurt(soap, {"dmg": 1.0, "sole": "kor", "src": "goz", "stun": 0.0, "knock": 0.0})
	check(not yol.sick(soap), "SABUNLU dert tutmaz")
	var twin: Dictionary = fresh.call()
	yol._give_huy(twin, "bolunen")
	yol._wound(twin, 1e9, "el")
	check(yol.foes.size() == 2 and yol.foes.all(func(foe: Dictionary) -> bool: return foe.kin), "BÖLÜNEN ikiye ayrılır")
	var sick: Dictionary = fresh.call()
	var nurse := yol.spawn("dolap", 1)
	yol._give_huy(nurse, "hemsire")
	nurse.x = sick.x + 20.0
	sick.hp = 5e5
	yol.worn.erase("el")
	for i in 40:
		yol.tick(0.04)
	check(sick.hp > 5e5, "HEMŞİRE iyileştirir")
	# Boss kabuğu: düz vuruş az işler, tepkime ve iade koparır, bitince açılır, sonra kapanır.
	fresh.call()
	yol.foes.clear()
	yol._weapon = 999.0
	var boss := yol.spawn("dugum", 1)
	boss.x = yol.x + 300.0
	boss.stun = 99.0
	yol.stat.sans = -999.0
	yol.hurt(boss, {"dmg": 10.0, "sole": "", "src": "el", "stun": 0.0, "knock": 0.0})
	check(boss.max - boss.hp < 2.0, "kapalı KABUK düz vuruşu yutar")
	var shell: int = boss.shell
	yol.hurt(boss, {"dmg": 1.0, "sole": boss.weak_to, "src": "goz", "stun": 0.0, "knock": 0.0})
	check(boss.shell == shell - 1, "korktuğu dert KABUK koparır")
	yol._cast(boss, "kirbac", 1)
	yol._give_back(boss)
	check(boss.shell == shell - 3, "ağzına tıkanan vuruş KABUK koparır")
	yol.crack(boss, 99)
	check(boss.shell == 0 and boss.open > 0.0, "KABUK kırılınca açık kalır")
	var full: float = boss.hp
	yol.hurt(boss, {"dmg": 10.0, "sole": "", "src": "el", "stun": 0.0, "knock": 0.0})
	check(full - boss.hp > 10.0, "açıkken vuruş fazlasıyla işler")
	yol.hp = 1e6
	yol.most_hp = 1e6
	for i in 220:
		yol.tick(0.04)
	check(boss.shell == boss.shell_max or yol.state != "yol", "KABUK yeniden kapanır")
	# Kahramanlar ve yokuş.
	yol.all_open = true
	for id in W4Bilgi.HERO_ORDER:
		yol.hero = id
		yol.climb = 8
		fresh.call()
		check(yol.worn.el.id == W4Bilgi.HEROES[id].el and yol.climb == 8, "kahraman kendi silahıyla çıkar: " + id)
		yol._raise("goz")
		check(yol.shout() and yol.yell > 0.0, "bağırışı çalışır: " + id)
		for i in 40:
			yol.tick(0.04)
	yol.all_open = false
	yol.hero = "tek"
	yol.climb = 0


func _test() -> void:
	_walk_test()
	for junk: String in ["", "[1]", '{"laces":"x","houses":[1],"best":1e999,"seen":{}}']:
		for path: String in [W4Yol.SAVE, W5Oda.SAVE]:
			var file := FileAccess.open(path, FileAccess.WRITE)
			file.store_string(junk)
			file.close()
		var safe := W4Yol.new()
		safe.restore()
		var pit := W5Oda.new()
		pit.restore()
		check(safe.laces == 0 and safe.house("firin") == 0 and pit.best == 0, "bozuk kayıt: " + junk.left(12))
	# World 5
	var oda := W5Oda.new()
	oda.on_disk = false
	oda.start()
	check(oda.cells.size() == 28 and oda._distances(oda.me).size() == 28, "oda tek parça, zemin tam")
	var place := func(shape: Array, me: Vector2i) -> void:
		oda.cells.clear()
		oda.back.clear()
		oda.kinds.clear()
		oda.foes.clear()
		oda.cube = {}
		oda.altar = {}
		oda._wiped = false
		oda._fell = 0
		oda.state = "oda"
		oda.here = 0
		for at: Vector2i in shape:
			oda.cells[at] = true
		oda.me = me
	var line: Array = range(8).map(func(i: int) -> Vector2i: return Vector2i(i, 0))
	var foe := func(kind: String, at: Vector2i) -> Dictionary:
		return oda._put(kind, at)
	place.call(line, Vector2i(6, 0))
	foe.call("sisko", Vector2i(7, 0))
	foe.call("tik", Vector2i(0, 0))
	oda.act(Vector2i.RIGHT)
	check(oda.foes.size() == 1 and oda.falls >= 1, "kenardaki itilince düşer")
	place.call(line, Vector2i(2, 0))
	foe.call("tik", Vector2i(3, 0))
	oda._plan()
	check(oda.foes[0].aim == ([Vector2i(2, 0)] as Array[Vector2i]) and oda.danger(Vector2i(2, 0)) == 1, "niyet önceden görünür")
	oda.act(Vector2i.ZERO)
	check(oda.cells.size() == 7 and not oda.cells.has(Vector2i(7, 0)), "darbe en uzak kareyi siler")
	place.call(line, Vector2i(2, 0))
	foe.call("tik", Vector2i(3, 0))
	foe.call("tik", Vector2i(6, 0))
	oda._plan()
	oda.act(Vector2i.LEFT)
	check(oda.cells.size() == 8, "çekilen darbe yemez")
	place.call(line, Vector2i(4, 0))
	foe.call("sisko", Vector2i(7, 0))
	foe.call("tik", Vector2i(0, 0))
	oda.charge = 1
	oda._wiped = false
	check(oda.wipe(Vector2i(7, 0)) and oda.foes.size() == 1 and oda.cells.size() == 7 and oda.charge == 0, "SİL kareyi ve üstündekini götürür")
	check(not oda.wipe(Vector2i(3, 0)), "hak bitince silinmez")
	place.call([Vector2i(0, 0), Vector2i(1, 0)], Vector2i(0, 0))
	foe.call("tik", Vector2i(5, 5))
	oda.patches.clear()
	oda.lose(1)
	check(oda.state == "son", "kare bitince düşersin")
	place.call(line, Vector2i(2, 0))
	oda.room = 0
	oda._check()
	check(oda.state == "yama" and oda.offer.size() == 3, "oda bitince üç yama")
	oda.pick(oda.offer[0])
	check(oda.state == "oda" and oda.room == 1 and oda.floor_left() in [6, 13], "kalan zemin sonraki odaya geçer")
	_loom_test()
	_daily_test()
	# Koparma: köprü (3,0) silinince sağdaki parça gider.
	var log := {}
	oda.happened.connect(func(event: StringName, detail: Dictionary) -> void: log[event] = detail)
	oda.patches.clear()
	oda.fused.clear()
	oda.room = 1
	place.call(line, Vector2i(1, 0))
	foe.call("sisko", Vector2i(5, 0))
	foe.call("tik", Vector2i(7, 0))
	oda.charge = 1
	var seen_ahead := oda.preview(Vector2i.ZERO, Vector2i(3, 0))
	check(seen_ahead.foes.values().all(func(row: Dictionary) -> bool: return row.gone) and seen_ahead.lost.size() == 5 and oda.foes.size() == 2 and oda.cells.size() == 8, "önizleme koparmayı gösterir, oyunu değiştirmez")
	check(oda.wipe(Vector2i(3, 0)) and log.cut.count == 2 and log.cut.gift == 3 and oda.cells.size() == 6, "köprü silinince ada üstündekilerle kopar, iki düşman 3 kare iade")
	check(oda.state == "yama", "koparma odayı bitirir")
	place.call(line, Vector2i(1, 0))
	foe.call("tik", Vector2i(7, 0))
	oda.kinds[Vector2i(6, 0)] = "civi"
	oda.charge = 1
	oda.wipe(Vector2i(3, 0))
	check(oda.foes.size() == 1 and oda.cells.size() == 7, "çivili ada kopmaz")
	place.call(line, Vector2i(0, 0))
	var chief: Dictionary = foe.call("defrag", Vector2i(5, 0))
	chief.aim = [Vector2i(0, 0)] as Array[Vector2i]
	oda.charge = 1
	oda.wipe(Vector2i(2, 0))
	check(chief.hp == 6 and chief.at.x < 2 or chief.at.x > 2 and chief.hp == 6, "Boss'un adası kopunca 4 can kaybeder")
	check(chief.aim.is_empty() and chief.stun == 1 and log.has(&"broke"), "kurduğu saldırı bozulur")
	chief.stun = 0
	oda._harm(chief, 1)
	check(chief.hp == 5 and chief.form == 1 and log.form.form == 1, "Boss yarı canda hâl değiştirir")
	# Boss'a düşman çarptırmak
	place.call(line, Vector2i(2, 0))
	chief = foe.call("format", Vector2i(4, 0))
	foe.call("sisko", Vector2i(3, 0))
	chief.aim = [Vector2i(2, 0)] as Array[Vector2i]
	oda._hit(oda.foe_at(Vector2i(3, 0)), Vector2i.RIGHT)
	check(chief.hp == chief.max - 2 and chief.aim.is_empty(), "Boss'a çarpan düşman onu yaralar, saldırısını bozar")
	for form in 3:
		chief.form = form
		chief.stun = 0
		oda.foes.assign([chief])
		for x in 11:
			for y in 7:
				oda.cells[Vector2i(x, y)] = true
		var area := oda._boss_aim(chief)
		check(oda.me in area and W5Oda.WAYS.any(func(way: Vector2i) -> bool: return oda.cells.has(oda.me + way) and oda.me + way not in area), "FORMAT hâl %d: tek adımla kaçılır" % form)
	for x in 11:
		for y in 7:
			oda.cells[Vector2i(x, y)] = true
	oda.me = Vector2i(5, 3)
	chief.aim.assign(oda.cells.keys().filter(func(at: Vector2i) -> bool: return at != oda.me))
	oda._strike(chief)
	check(oda.cells.size() == 6 and W5Oda.WAYS.all(func(way: Vector2i) -> bool: return oda.cells.has(oda.me + way)), "FORMAT oyuncunun dört yanını silmez, bekle demek zorunda kalmaz (%d)" % oda.cells.size())
	# Özel kareler
	place.call(line, Vector2i(0, 0))
	foe.call("tik", Vector2i(7, 0))
	oda.kinds[Vector2i(1, 0)] = "buz"
	oda._walk(Vector2i.RIGHT)
	check(oda.me == Vector2i(6, 0), "buz düşmana dayanana kadar kaydırır")
	place.call(line, Vector2i(3, 0))
	oda.kinds[Vector2i(3, 0)] = "catlak"
	foe.call("tik", Vector2i(0, 0))
	oda._walk(Vector2i.RIGHT)
	check(oda.foes.is_empty() and oda.cells.size() < 8 and not oda.cells.has(Vector2i(0, 0)), "çatlak köprüden geçince arkası kopar")
	place.call(line, Vector2i(3, 0))
	var lump: Dictionary = foe.call("sisko", Vector2i(4, 0))
	oda.kinds[Vector2i(5, 0)] = "civi"
	oda._push(lump, Vector2i.RIGHT, 1)
	check(lump.hp == 3 and lump.at == Vector2i(5, 0), "çivi itilen düşmana batar")
	oda.lose(6)
	check(oda.cells.has(Vector2i(5, 0)), "çivili kare en son yenir")
	place.call(line, Vector2i(3, 0))
	foe.call("tik", Vector2i(7, 0))
	oda.kinds[Vector2i(4, 0)] = "pil"
	oda.charge = 0
	oda._walk(Vector2i.RIGHT)
	check(oda.charge == 1 and oda.kind(Vector2i(4, 0)) == "", "pil SİL verir")
	# Küp, sunak, geri alma
	place.call(line, Vector2i(2, 0))
	foe.call("tik", Vector2i(7, 0))
	oda.cube = {"at": Vector2i(3, 0), "left": 5}
	oda._walk(Vector2i.RIGHT)
	check(oda.cube.is_empty() and oda.cells.size() == 11 and oda.foes.size() == 2, "küp 3 kare verir, bir düşman uyandırır")
	place.call(line, Vector2i(2, 0))
	foe.call("tik", Vector2i(3, 0))
	oda.altar = {"at": Vector2i(2, 0)}
	oda.act(Vector2i.ZERO)
	check(oda.patches.size() == 1 and oda.altar.is_empty(), "sunak 3 kareye yama verir")
	oda.patches.clear()
	place.call(line, Vector2i(2, 0))
	foe.call("tik", Vector2i(7, 0))
	oda.undos = 1
	oda.charge = 1
	oda.wipe(Vector2i(3, 0))
	place.call(line, Vector2i(2, 0))
	foe.call("tik", Vector2i(3, 0))
	oda.act(Vector2i.RIGHT)
	check(oda.undo() and oda.me == Vector2i(2, 0) and oda.foes.size() == 1 and oda.foes[0].at == Vector2i(3, 0) and oda.foes[0].hp == 2 and not oda.undo(), "geri alma turun başına döner, oda başına bir kez")
	# Kırmızı kare düşmanı da vurur, piston iter, mıknatıs çeker
	place.call(line, Vector2i(3, 0))
	foe.call("sisko", Vector2i(5, 0)).aim = [Vector2i(4, 0), Vector2i(6, 0)] as Array[Vector2i]
	foe.call("tik", Vector2i(6, 0))
	oda._strike(oda.foes[0])
	check(oda.foes.size() == 1, "kırmızı karedeki düşman da yer")
	place.call(line, Vector2i(3, 0))
	foe.call("itici", Vector2i(4, 0)).aim = [Vector2i(3, 0)] as Array[Vector2i]
	oda._strike(oda.foes[0])
	check(oda.me == Vector2i(1, 0) and oda.cells.size() == 8, "piston iki kare iter")
	place.call(line, Vector2i(3, 0))
	foe.call("miknatis", Vector2i(7, 0))
	oda._plan()
	oda._strike(oda.foes[0])
	check(oda.me == Vector2i(4, 0) and oda.cells.size() == 8, "mıknatıs çeker")
	# Kaynaşmalar
	for table: Dictionary in [W5Oda.FUSED, W5Oda.FINALS]:
		for id: String in table:
			check(table[id].of.all(func(part: String) -> bool: return W5Oda.PATCHES.has(part) or W5Oda.FUSED.has(part)), id + " tarifi tanımlı")
	for patch in W5Oda.PATCHES:
		check(W5Oda.FUSED.values().any(func(row: Dictionary) -> bool: return patch in row.of), patch + " bir kaynaşmada")
	oda.patches.assign(["kol", "genis", "sadaka"])
	oda.fused.clear()
	oda.gain("genis")
	oda.gain("sarj")
	check("fay" in oda.fused and "devir" in oda.fused and "kita" in oda.fused and "vakum" in oda.fused, "iki yama kaynaşır, iki kaynaşma da kaynaşır")
	var block: Array = []
	for x in 9:
		for y in 3:
			block.append(Vector2i(x, y))
	place.call(block, Vector2i(2, 1))
	foe.call("tik", Vector2i(7, 1))
	foe.call("tik", Vector2i(0, 0))
	oda.charge = 1
	oda.patches.clear()
	oda.fused.assign(["fay", "kita"])
	oda.wipe(Vector2i(4, 1))
	check(oda.foes.size() == 1 and oda.back.size() == 12 and oda.cells.size() == 12, "fay üç kare yarar, kıta geri döner")
	oda.fused.assign(["kara"])
	place.call(block, Vector2i(2, 1))
	foe.call("tik", Vector2i(5, 1))
	var drawn: Dictionary = foe.call("sisko", Vector2i(8, 1))
	oda.charge = 1
	oda.wipe(Vector2i(4, 1))
	check(oda.foes.size() == 1 and drawn.at == Vector2i(7, 1), "kara delik odayı çeker")
	oda.fused.assign(["hali"])
	place.call(line, Vector2i(2, 0))
	foe.call("tik", Vector2i(6, 0))
	check(oda.act(Vector2i.DOWN) and oda.me == Vector2i(2, 1) and oda.cells.size() == 8 and not oda.cells.has(Vector2i(7, 0)), "yürüyen zemin en uzak kareyi getirir")
	oda.fused.clear()
	for id: String in W5Oda.PATCHES.keys() + W5Oda.FUSED.keys() + W5Oda.FINALS.keys():
		oda.gain(id)
	check(oda._pool().is_empty(), "hepsi alınınca havuz boş")
	oda.room = 0
	place.call(line, Vector2i(2, 0))
	oda._check()
	check(oda.offer == (["dolgu"] as Array[String]) or oda.room not in W5Oda.PATCH_ROOMS, "boş havuzda macun kalır")
	oda.fused.clear()
	oda.patches.clear()
	oda.teach = true
	oda.room = 1
	oda._open(28)
	check(oda.cells.size() == 28 and oda.foes.size() == 3 and oda.can_wipe(Vector2i(5, 3)), "öğretici odada köprü hemen kesilir")
	oda.wipe(Vector2i(5, 3))
	check(oda.state == "yama" and oda.cells.size() >= 27, "öğretici koparma bedava")
	oda.teach = false
	for i in 60:
		oda.room = i % 12
		oda._open(8 + i)
		check(oda._distances(oda.me).size() == oda.cells.size() and oda.cells.size() == mini(77, 8 + i + (4 if oda.is_feast() else 0)), "oda %d tek parça" % i)
	for scene: String in ["res://scenes/world4.tscn", "res://scenes/world5.tscn"]:
		check(ResourceLoader.exists(scene), scene + " var")
