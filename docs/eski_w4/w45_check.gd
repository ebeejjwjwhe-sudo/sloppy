extends Node
## World 4 ve World 5 prototiplerinin robotu ve denetimi. APPDATA "sloppy_sim" içermeli.
##   Godot --headless --path . res://tools/w45_check.tscn -- test            kurallar
##   Godot --headless --path . res://tools/w45_check.tscn -- w4 [koşu] [tohum]   robot köyü kura kura oynar: kaçıncı yürüyüşte öldü, kaç dakika sürdü
##   Godot --headless --path . res://tools/w45_check.tscn -- w5 [koşu] [tohum] [disk]
##   Godot --path . res://tools/w45_check.tscn -- resim <klasör> [w5]        gerçek pencereden görüntüler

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
	(get_tree().current_scene._cheats()[9][1] as Callable).call()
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
	var sum := 0.0
	var most := 0
	for run in runs:
		yol.bot()
		var left := 60 * 60 * 30
		var marks := PackedStringArray()
		var at := 0
		while yol.state not in ["son", "koy"] and left > 0:
			left -= 1
			yol.bot()
			yol.tick(1.0 / 30.0)
			most = maxi(most, yol.foes.size())
			if yol.place != at:
				at = yol.place
				marks.append("%.1f" % (yol.clock / 60.0))
		sum += yol.clock
		var row := PackedStringArray()
		for leg in yol.legs:
			row.append("%s%d%s" % [leg.id, leg.lv, "/" + str(leg.sole) if leg.sole != "" else ""] if leg.id != "" else "-")
		var top: Array = yol.tally.keys()
		top.sort_custom(func(a: String, b: String) -> bool: return yol.tally[a] > yol.tally[b])
		print("%2d. koşu: yer %d %%%d%s, %.1f dk (geçiş %s), Sv.%d, %d ezik, can %d, yenen %s, bağcık %d, evler %s\n      [%s]  en çok: %s" % [run + 1, yol.place + 1, int(yol.share() * 100), " KAZANDI" if yol.hp > 0.0 else " BOSS'TA" if yol.share() >= 1.0 else "", yol.clock / 60.0, " ".join(marks), yol.level + 1, yol.kills, int(yol.most_hp), yol.pain.map(func(one: float) -> int: return int(one)), yol.laces, yol.houses.values(), " ".join(row), " ".join(top.slice(0, 4))])
	print("TOPLAM %.1f dk, en kalabalık %d, defter %d" % [sum / 60.0, most, yol.seen.size()])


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
			if stage.yol != null and stage.yol.state in ["sec", "durak"]:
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
	var walk := W4Game.new()
	walk.yol.on_disk = false
	walk.yol.laces = 90
	frame.add_child(walk)
	await save.call("w4_koy", 1.2)
	press.call(Vector2(42 + 79.5, 230), true)
	check(walk._house == 1, "W4: dükkân seçilir")
	press.call(Vector2(387, 340), true)
	check(walk.yol.house("demirci") == 1, "W4: dükkân kurulur")
	walk.yol.houses = {"firin": 3, "demirci": 2, "taban": 1, "ip": 1}
	press.call(Vector2(560, 312), true)
	check(walk.yol.state == "yol", "W4: YOLA ÇIK düğmesi başlatır")
	await save.call("w4_yol", 3.5)
	press.call(walk._leg_area(0).get_center(), true)
	check(walk._held, "W4: ayakkabı tutulur")
	press.call(walk._leg_area(1).get_center(), false)
	press.call(walk._leg_area(1).get_center(), true, MOUSE_BUTTON_RIGHT)
	check(walk.yol.legs[1].up, "W4: sağ tık ayağı havada tutar")
	walk.yol.legs[1].up = false
	check(walk.yol.legs[0].id == "" and walk.yol.legs[1].id == "terlik", "W4: ayakkabı bacaktan bacağa taşınır")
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
	key.call(KEY_F2)
	await save.call("w4_f2", 0.3)
	press.call(walk._cheat_area(7).get_center(), true)
	check(walk.yol.laces > 500 and not walk._cheats_open, "W4: F2 bağcık verir")
	walk.yol.level = 3
	walk.yol._offer(1)
	walk.yol.offer.assign([{"type": "shoe", "id": "paten", "lv": 1}, {"type": "sole", "id": "kor", "lv": 1}, {"type": "shoe", "id": "terlik", "lv": 2}])
	await get_tree().process_frame
	await get_tree().process_frame
	press.call(walk._card_area(0).get_center(), true)
	check(walk._card == 0, "W4: kart seçilir")
	await save.call("w4_kart", 1.2)
	press.call(walk._leg_area(3).get_center(), true)
	check(walk.yol.state == "yol" and walk.yol.legs[3].id == "paten", "W4: kart ayağa giyilir")
	walk.yol._offer(1)
	walk.yol.offer.assign([{"type": "shoe", "id": "terlik", "lv": 2}])
	key.call(KEY_1)
	key.call(KEY_1)
	check(walk.yol.legs[1].lv == 3, "W4: iki kez 1'e basınca kendisi giyer, huy değişir")
	await save.call("w4_evrim", 0.7)
	(walk._cheats()[4][1] as Callable).call()
	check(walk.yol.offer[0].type == "fuse", "W4: kaynaşma kartı çıkar")
	await save.call("w4_kaynasma", 1.2)
	press.call(walk._card_area(0).get_center(), true)
	check(walk.yol.legs.any(func(leg: Dictionary) -> bool: return W4Yol.FUSED.has(leg.id)), "W4: kaynaşır")
	stage.yol = null
	walk.yol.state = "yol"
	walk.yol._meet()
	await save.call("w4_yolcu", 0.4)
	press.call(Vector2(190, 105), true)
	check(walk.yol.state != "durak", "W4: yol insanıyla anlaşılır")
	stage.yol = walk.yol
	(walk._cheats()[11][1] as Callable).call()
	walk.yol.hp = 900.0
	walk.yol.most_hp = 900.0
	for i in 3:
		walk.yol.hold(i * 2)
	await save.call("w4_tut", 3.6)
	walk.yol.rage = 0.0
	walk.yol.spawn("dolap", 1).x = walk.yol.front() + 40.0
	key.call(KEY_SPACE)
	check(walk.yol.held() == 0, "W4: Boşluk tutulan ayakları bastırır")
	await save.call("w4_bas", 0.15)
	await save.call("w4_yakin", 5.0)
	for i in 5:
		walk.yol.spawn("duba", 1).x = walk.yol.front() - 10.0 + i * 7.0
	Input.action_press(&"w3_left")
	await save.call("w4_iz", 0.95)
	Input.action_release(&"w3_left")
	stage.yol = null
	(walk._cheats()[12][1] as Callable).call()
	check(walk.yol.offer[0].type == "relic", "W4: hatıra kartları çıkar")
	await save.call("w4_hatira", 1.2)
	press.call(walk._card_area(1).get_center(), true)
	check(walk.yol.relics.size() == 1, "W4: hatıra tek tıkla alınır")
	stage.yol = walk.yol
	(walk._cheats()[13][1] as Callable).call()
	await save.call("w4_huylu", 2.4)
	(walk._cheats()[14][1] as Callable).call()
	await save.call("w4_cift", 4.0)
	(walk._cheats()[3][1] as Callable).call()
	walk.yol.legs[0].id = "natir"
	walk.yol.legs[2].id = "giyotin"
	await save.call("w4_izdiham", 5.0)
	walk.yol.state = "yol"
	walk.yol.rage = 1.0
	key.call(KEY_SPACE)
	check(walk.yol.air > 0.0, "W4: TEPİN zıplatır")
	await save.call("w4_tepin", 0.72)
	for i in 3:
		(walk._cheats()[i][1] as Callable).call()
		walk.yol.hp = 900.0
		walk.yol.most_hp = 900.0
		for part in 2: # ikinci kare numaralar sürerken
			await save.call(["w4_boss", "w4_sakiz", "w4_soltek"][i] + str(part), 6.5 if part == 0 else 2.2)
	stage.yol = null
	walk.yol.state = "yol"
	walk.yol.hp = 0.0
	await save.call("w4_son", 0.9)
	check(walk.yol.state == "son", "W4: can bitince özet açılır")
	walk._home()
	await save.call("w4_koy2", 0.5)
	walk._book = true
	for kind: String in ["react:kor+koku", "react:kor+camur", "react:camur+cereyan", "sole:kor", "sole:koku", "fuse:natir", "fuse:tost", "evo:bot", "shoe:palet", "relic:ayna"]:
		walk.yol.note(kind)
	await save.call("w4_defter", 0.5)
	walk.queue_free()
	await get_tree().process_frame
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


func _test() -> void:
	# World 4
	var yol := W4Yol.new()
	yol.on_disk = false
	yol.start()
	check(yol.state == "yol" and yol.legs.size() == 4 and yol.legs[0].id == "terlik", "yürüyüş başlar")
	for id in W4Yol.ORDER:
		check(W4Yol.SHOES.has(id) and W4Yol.EVOLVED.has(id), "ayakkabının evrimi var: " + id)
	for id in W4Yol.FUSE_ORDER:
		check(W4Yol.FUSED[id].from.all(func(one: String) -> bool: return W4Yol.SHOES.has(one)), "kaynaşmanın parçaları var: " + id)
	for a in 4:
		for b in range(a + 1, 4):
			check(W4Yol.REACTIONS.has(W4Yol.SOLE_ORDER[a] + "+" + W4Yol.SOLE_ORDER[b]), "her iki tabanlığın tepkimesi var")
	var hits: Array[float] = []
	yol.happened.connect(func(event: StringName, detail: Dictionary) -> void:
		if event == &"hit":
			hits.append(detail.amount))
	# Her ayakkabı, evrim ve kaynaşma gerçekten vuruyor mu?
	for id: String in W4Yol.ORDER + W4Yol.FUSE_ORDER:
		for lv: int in ([1, 3] if W4Yol.SHOES.has(id) else [1]):
			yol._enter()
			yol._spawn_in = 999.0
			var foe := yol.spawn("dolap", 1)
			foe.x = yol.front() + 30.0
			foe.hp = 9999.0
			yol.legs[0] = {"id": id, "lv": lv, "sole": "", "tied": 0.0}
			hits.clear()
			yol.fire(0, 1.0)
			for i in 40:
				yol._shots(0.03)
				yol._pools(0.03)
			check(not hits.is_empty(), "%s Sv.%d vurur" % [id, lv])
	yol._enter()
	yol.legs.assign([{"id": "bot", "lv": 1, "sole": "", "tied": 0.0}, {"id": "bot", "lv": 1, "sole": "", "tied": 0.0}, {"id": "", "lv": 0, "sole": "", "tied": 0.0}])
	check(yol.paired(0) and yol.paired(1) and not yol.paired(2), "yan yana aynı ayakkabı ÇİFT olur")
	for key: String in W4Yol.REACTIONS:
		var foe := yol.spawn("dolap", 1)
		foe.hp = 9999.0
		for i in 2:
			yol.hurt(foe, {"dmg": 5.0, "sole": key.get_slice("+", i), "src": "bot", "stun": 0.0, "knock": 0.0})
		check("react:" + key in yol.seen, "tepkime olur: " + key)
	yol.foes.clear()
	yol.offer.assign([{"type": "shoe", "id": "bot", "lv": 2}])
	yol.state = "sec"
	yol.take(yol.offer[0])
	check(yol.legs[0].lv == 3 and "evo:bot" in yol.seen and yol.state == "yol", "aynısı üst üste güçlenir, Sv.3 huy değiştirir")
	yol.legs[1] = {"id": "palet", "lv": 3, "sole": "kor", "tied": 0.0}
	check(yol.fuse_pair("buldozer").size() == 2, "iki evrim kaynaşabilir")
	yol.take({"type": "fuse", "id": "buldozer", "lv": 1})
	check(yol.legs[0].id == "buldozer" and yol.legs[0].sole == "kor" and yol.legs[1].id == "", "kaynaşınca bir bacak boşalır")
	var hp := yol.hp
	yol.air = 0.3
	yol.struck(5.0)
	check(yol.hp == hp, "havadayken vurulmaz")
	yol.air = 0.0
	yol.struck(5.0)
	check(yol.hp < hp, "yerdeyken vurulur")
	yol.zone(yol.leg_x(1) - 5.0, yol.leg_x(1) + 5.0, 0.0, 1.0, "tek")
	yol._zones(0.1)
	check(yol.legs[1].tied > 0.0 and yol.legs[0].tied <= 0.0, "alanın altındaki bacak uyuşur")
	yol.way = -1
	for i in 3:
		yol._foot()
	check(yol.legs[1].tied <= 0.0, "geri basmak çözer")
	yol.way = 1
	var gum := yol.spawn("sakiz", 1)
	gum.form = 1
	gum.hp = gum.max * 0.4
	yol.legs.assign([{"id": "bot", "lv": 2, "sole": "", "tied": 0.0}, {"id": "terlik", "lv": 1, "sole": "", "tied": 0.0}, {"id": "paten", "lv": 1, "sole": "", "tied": 0.0}])
	gum.turn = 1
	gum.trick = 0.0
	yol._tricks(gum, 0.1)
	check(not gum.stolen.is_empty() and yol.legs.any(func(leg: Dictionary) -> bool: return leg.id == ""), "SAKIZ ayakkabı çalar")
	yol._wound(gum, gum.max * 0.07, "bot")
	check(gum.stolen.is_empty() and yol.legs.all(func(leg: Dictionary) -> bool: return leg.id != ""), "vurunca geri tükürür")
	yol._wound(gum, 1e9, "bot")
	check(yol.state == "sec" and yol.best >= 1 and yol.foes.is_empty(), "Boss devrilince ödül kartı gelir")
	check(yol.offer.size() == 3 and yol.offer[0].type == "relic", "Boss önce HATIRA bırakır")
	yol.take(yol.offer[0])
	check(yol.relics.size() == 1 and yol.state == "sec" and yol.offer[0].type != "relic", "hatıradan sonra ödül kartı")
	yol.skip()
	check(yol.place == 1 and yol.x == 0.0, "sonraki yere geçilir")
	# Ayak tutmak
	yol.relics.clear()
	yol._spawn_in = 999.0
	yol.legs.assign([yol._bare(), yol._bare(), yol._bare(), yol._bare(), yol._bare()])
	yol.legs[0].id = "bot"
	yol.legs[0].lv = 1
	check(yol.hold(0) and yol.held() == 1, "ayak havada tutulur")
	for i in 4:
		yol._step(0)
	check(yol.legs[0].load == 3, "tutulan ayak en çok üç birikir")
	check(not yol.release() and yol.legs[0].up, "boşa basmaz")
	var mark := yol.spawn("dolap", 1)
	mark.x = yol.front() + 20.0
	mark.hp = 9999.0
	hits.clear()
	check(yol.release() and not yol.legs[0].up and is_equal_approx(hits[0], 7.0 * yol.power() * 4.9), "birikmiş basış katlanır")
	for i in 3:
		yol.hold(i)
	check(not yol.hold(3) and yol.held() == 3, "en çok üç ayak tutulur")
	yol.zone(yol.tail(), yol.front(), 0.0, 1.0, "tek")
	yol._zones(0.1)
	check(yol.legs[0].tied <= 0.0 and yol.legs[3].tied > 0.0, "havadaki ayak uyuşmaz")
	yol.legs[3].sole = "kor"
	yol._step(3)
	check(yol.legs[3].tied <= 0.0, "KOR tabanlık ipi yakar")
	for leg in yol.legs:
		leg.up = false
		leg.tied = 0.0
	# İz
	yol.x = 100.0
	yol.foes.clear()
	yol.legs[0].sole = "kor"
	yol._step(0)
	check(yol.prints.size() == 1, "tabanlıklı ayak iz bırakır")
	yol._prints(0.5)
	check(yol.prints.size() == 1, "ileri giderken iz patlamaz")
	mark = yol.spawn("kapak", 1)
	mark.x = yol.leg_x(0)
	yol.x = 40.0
	yol.way = -1
	for i in 3:
		yol._prints(0.3)
	check(yol.prints.is_empty() and mark.lid == 0 and mark.hp < mark.max, "geri kaçınca iz patlar, kapağı açar")
	yol.way = 1
	mark = yol.spawn("kapak", 1)
	yol.hurt(mark, {"dmg": 5.0, "sole": "", "src": "bot", "stun": 0.0, "knock": 0.0})
	check(is_equal_approx(mark.max - mark.hp, 1.0), "kapak hafif vuruşu sektirir")
	# Huylu düşmanlar
	yol.foes.clear()
	var fat := yol.spawn("bomba", 1)
	var near := yol.spawn("corap", 1)
	near.x = fat.x + 20.0
	yol._wound(fat, 1e6, "bot")
	check(yol.foes.is_empty(), "şişik patlar, komşusunu götürür")
	yol.laces = 50
	var thief := yol.spawn("hirsiz", 1)
	thief.x = yol.front() + 2.0
	yol._foe(thief, 0.02)
	check(yol.laces < 50 and thief.flee > 0.0, "hırsız bağcık kapar")
	yol._wound(thief, 1e6, "bot")
	check(yol.laces > 50, "yakalanınca fazlasını bırakır")
	# SOL TEK yanında
	check(yol.homes().size() == 8, "SOL TEK odası bitirmeden görünmez")
	yol.wins = 1
	check(yol.homes().size() == 9, "bitirince SOL TEK taşınır")
	yol.wins = 0
	yol.houses["tek"] = 1
	yol.legs[4].id = "bot"
	yol.legs[4].lv = 1
	yol.cursor = 4
	mark = yol.spawn("dolap", 1)
	mark.x = yol.front() + 20.0
	hits.clear()
	yol._foot()
	check(hits.size() == 2, "SOL TEK karşı uçtan basar")
	yol.houses.erase("tek")
	for id in W4Yol.RELIC_ORDER:
		yol.relics.append(id)
	yol.struck(1.0)
	yol._foe(mark, 5.0)
	yol.relics.clear()
	yol.foes.clear()
	for who in 4:
		for risky: bool in [false, true]:
			yol.state = "durak"
			yol.traveler = who
			yol.deal(risky)
			check(yol.traveler == -1 and yol.state in ["yol", "sec"], "yol insanı %d çalışır" % who)
	yol.laces = 1000
	check(yol.build(W4Yol.HOUSES[0]) and yol.house("firin") == 1 and yol.laces == 980, "dükkân kurulur")
	yol.state = "yol"
	yol.hp = 0.0
	yol.tick(0.01)
	check(yol.state == "son" and yol.laces > 0, "ölünce bağcık kalır")
	yol.on_disk = true
	yol.store()
	var back := W4Yol.new()
	back.restore()
	check(back.laces == yol.laces and back.house("firin") == 1, "W4 kaydı geri gelir")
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
	check(chief.hp == 22 and chief.aim.is_empty(), "Boss'a çarpan düşman onu yaralar, saldırısını bozar")
	for form in 3:
		chief.form = form
		chief.stun = 0
		oda.foes.assign([chief])
		for x in 11:
			for y in 7:
				oda.cells[Vector2i(x, y)] = true
		var area := oda._boss_aim(chief)
		check(oda.me in area and W5Oda.WAYS.any(func(way: Vector2i) -> bool: return oda.cells.has(oda.me + way) and oda.me + way not in area), "FORMAT hâl %d: tek adımla kaçılır" % form)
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
