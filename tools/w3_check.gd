extends Node
## World 3 denetimi (ekransız). Kendi APPDATA kopyasında çalışır (yolu "sloppy_sim" içermeli).
##   ... --headless res://tools/w3_check.tscn -- test            kurallar, odalar, kayıt, Boss
##   ... --headless res://tools/w3_check.tscn -- test 0/4        denetimlerin dörtte biri (parçalar aynı anda, ayrı APPDATA ile koşar)
##   ... --headless res://tools/w3_check.tscn -- test boss      yalnız adı böyle başlayan denetim
##   ... --headless res://tools/w3_check.tscn -- denge [tohum]   bütün katları sırayla oynayan robot: kapıların, Boss'un dakikası. Tek katın dengesi: w3_kat_test

const STEP := 1.0 / 60.0

var game: W3Game
var _failed := 0
var _passed := 0


func _ready() -> void:
	if not OS.get_environment("APPDATA").contains("sloppy_sim"):
		push_error("Bu araç yalnız deneme klasöründe çalışır.")
		get_tree().quit(1)
		return
	seed(7)
	var args := OS.get_cmdline_user_args()
	if args.has("denge"):
		seed(int(args[1]) if args.size() > 1 else 7)
		add_child(load("res://tools/w3_check_bot.gd").new())
		return
	var only := args[1] if args.size() > 1 and not args[1].contains("/") else ""
	var part := args[1].split("/") if args.size() > 1 and only == "" else PackedStringArray(["0", "1"])
	var names := get_method_list().map(func(method: Dictionary) -> String: return method.name).filter(func(id: String) -> bool: return id.begins_with("_test_" + only))
	for i in names.size():
		if i % int(part[1]) == int(part[0]):
			var from := Time.get_ticks_msec()
			call(names[i])
			print("%s %.1f sn" % [names[i], (Time.get_ticks_msec() - from) / 1000.0])
	print("SONUÇ: %d geçti, %d kaldı" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func check(ok: bool, title: String) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("  KALDI: ", title)


func fresh(rooms := 1) -> W3Game:
	if game != null:
		game.free()
	var p := W3Progress.new()
	p.on_disk = false
	p.opened = rooms
	# İkinci kuyunun odaları ancak Boss yenilince vardır.
	if rooms > W3Progress.HATCH_ROOMS:
		p.hatch_open = true
		p.boss_wins = 1
	p.steps = W3Progress.steps_above(rooms - 1)
	game = W3Game.new()
	game.quiet = true
	game.progress = p
	add_child(game)
	return game


func run(seconds: float) -> void:
	for i in int(seconds / STEP):
		game.tick(STEP)


func put(room: int, distance: float) -> void:
	var data := W3Progress.rooms()[room]
	game.player.position = Vector2(data.inward(distance), data.floor_y())
	game.player.vel = Vector2.ZERO
	game._find_room()


func _test_move() -> void:
	fresh()
	var p := game.player
	p.position = Vector2(-120, 0)
	p.move = 1.0
	run(0.4)
	check(p.position.x > -80.0 and p.grounded, "yürür ve yerde kalır")
	p.move = 0.0
	run(0.2)
	p.jump_pressed = true
	p.jump_held = true
	run(0.2)
	check(p.position.y < -30.0, "zıplar")
	run(0.8)
	check(p.grounded and absf(p.position.y) < 0.1, "yere döner")
	p.position = Vector2(390, 0)
	p.climb = 0.0
	p.position = Vector2(0, 0)
	p.climb = 1.0
	run(0.3)
	check(p.climbing, "merdivene tutunur")
	run(3.0)
	check(p.position.y > 249.0 and not p.climbing, "iskelede durur: %s" % p.position)
	p.climb = 0.0
	p.move = -1.0
	run(1.0)
	check(game.here == game.rooms[0], "ilk kata girer")
	run(3.4)
	check(game.lane == null and game.here == game.rooms[0] and p.position.x > -540.0, "odanın öbür ucu duvardır: %s" % p.position)
	p.move = 1.0
	run(7.0)
	check(p.position.x < 45.0 and p.position.x > 30.0, "kapalı kapıdan geçmez: %.1f" % p.position.x)
	p.move = 0.0
	p.position = Vector2(0, 249)
	p.climb = -1.0
	run(4.0)
	check(p.position.y <= 0.0 and p.grounded, "merdivenden masaüstüne çıkar: %s" % p.position)
	p.climb = 0.0


func _test_landing() -> void:
	fresh(2)
	var p := game.player
	var deck := game.rooms[0].data.floor_y()
	p.position = Vector2(0, 0)
	p.climb = 1.0
	for i in 600:
		p.move = -1.0 if absf(p.position.y - deck) < 10.0 else 0.0
		game.tick(STEP)
		if p.grounded and p.position.y > 100.0:
			break
	check(p.grounded and absf(p.position.y - deck) < 1.0, "kayarken sahanlığa tutunur: %s" % p.position)
	p.climb = 0.0
	p.move = -1.0
	run(0.6)
	check(game.here == game.rooms[0], "sahanlıktan odaya yürür")
	p.move = 0.0


func _test_moves() -> void:
	fresh(4)
	var p := game.player
	var track := game.lanes[1]
	check(not track.is_unlocked() and game.lanes[0].is_unlocked(), "ikinci parkur duvar zıplaması ister")
	p.position = track.spot(-30.0, 0.0)
	p.move = 1.0
	run(1.5)
	check(not track.running and track.along(p.position.x) < 0.0, "kapalı kapıdan geçilmez")
	game.progress.laps[0] = 1
	run(0.8)
	check(track.running, "hareket gelince kapı açılır")
	# Duvar: blok a=170, üstü v=110
	p.position = track.spot(160.0, 40.0)
	p.vel = Vector2.ZERO
	p.grounded = false
	run(0.25)
	check(p.wall == 1 and p.vel.y <= W3Player.WALL_SLIP + 0.1, "duvara yaslanan yavaş kayar")
	p.jump_pressed = true
	p.jump_held = true
	run(0.1)
	check(p.vel.x < -100.0 and p.vel.y < -100.0, "duvardan zıplar: %s" % p.vel)
	# Çift zıplama ve atılma
	game.progress.laps[1] = 1
	game.progress.laps[2] = 1
	p.move = 0.0
	p.arrive(track.spot(-100.0, 0.0))
	run(0.2)
	check(p.spares() == 1, "çift zıplama kazanılır")
	p.dash_pressed = true
	run(0.05)
	check(p.is_dashing(), "atılma kazanılır")


func _test_lap() -> void:
	fresh(2)
	var p := game.player
	var track := game.lanes[0]
	p.position = track.spot(-20.0, 0.0)
	game._find_room()
	p.move = -1.0
	run(0.5)
	check(track.running, "kapıdan geçince tur başlar")
	# Çukura düşen başa döner
	p.move = 0.0
	p.position = track.spot(130.0, -60.0)
	p.grounded = false
	run(0.6)
	check(track.falls == 1 and track.running and p.position.distance_to(track.spot(8.0, 0.0)) < 40.0, "düşen kapıya döner, tur sürer: %s" % p.position)
	for i in 4:
		p.position = track.spot(130.0, -100.0)
		p.grounded = false
		run(0.3)
	check(track.can_carry() and track.time > 1.0, "ilk noktaya varamayana da Buldok teklif eder")
	track.begin()
	p.position = track.stops[0]
	run(0.1)
	check(track.stop == 1, "kayıt noktası")
	for i in 5:
		p.position = track.spot(425.0, -100.0)
		p.grounded = false
		run(0.3)
	check(track.can_carry(), "beş düşüşten sonra Buldok taşır")
	var before := track.time
	game.strip()
	check(track.time > before + 7.9 and p.position.distance_to(track.stops[1]) < 1.0, "taşınan sonraki noktaya gider, süresi uzar")
	run(0.2)
	check(track.stop == 2, "son kayıt noktası")
	var purse := game.progress.wallet[1]
	p.position = track.goal + Vector2(track.side * 20.0, 0)
	p.move = -track.side
	run(0.4)
	p.move = 0.0
	check(game.progress.laps[0] == 1 and not track.running, "tur biter")
	check(game.progress.wallet[1] > purse, "tur para verir")
	check(game.progress.can_move("duvar") and game.progress.copies(0) == 1, "ilk tur hareket ve kopya kazandırır")
	check(game.progress.tapes[0].size() >= 6, "tur kaydedilir")
	# Kopya koşar, para kazandırır, kafasına basılır
	purse = game.progress.wallet[1]
	run(3.0)
	check(game.progress.wallet[1] > purse, "kopya kendi kendine kazanır: %.2f" % (game.progress.wallet[1] - purse))
	game.progress.boards["parkur:kopya"] = 9
	var tape: Array = []
	for i in 240:
		tape.append_array([i * 4, 0, 104])
	game.progress.tapes[0] = tape
	game.progress.best[0] = 20.0
	var group := track.copies()
	check(group.size() >= 5, "kopyalar pistte koşar: %d" % group.size())
	var hit := false
	for i in 40:
		group = track.copies()
		if group.is_empty():
			break
		p.position = group[0].at - Vector2(0, W3Player.TALL - 3.0)
		p.vel = Vector2(0, 120.0)
		p.grounded = false
		track.touch(STEP)
		if p.vel.y < -100.0:
			hit = true
			break
	check(hit, "kopyanın kafasından zıplanır")


# Kodda adı geçen her ses, tuş ve tablo gerçekten vardır; katlarda bütün satırlar kullanılır.
func _test_names() -> void:
	var cue := RegEx.create_from_string("(?:audio\\.|[^_.a-z]|kat\\.)play\\(\"([a-z_0-9]+)\"")
	var ui := RegEx.create_from_string("play_ui\\(&\"([a-z_]+)\"")
	for folder: String in ["res://scripts/", "res://scripts/w3/", "res://scripts/w3/kat/", "res://scripts/td/"]:
		for file in DirAccess.get_files_at(folder):
			if not file.ends_with(".gd"):
				continue
			var code := FileAccess.get_file_as_string(folder + file)
			for hit in ui.search_all(code):
				check(AudioManager._sounds.has(StringName("ui_" + hit.get_string(1))), "arayüz sesi var: %s (%s)" % [hit.get_string(1), file])
			if "w3" in folder:
				for hit in cue.search_all(code):
					check(ResourceLoader.exists(W3Audio.ROOT % hit.get_string(1)) or hit.get_string(1) in ["kapak", "baki"], "ses var: %s (%s)" % [hit.get_string(1), file])
	for data in W3Progress.rooms():
		var code := FileAccess.get_file_as_string("res://scripts/w3/kat/w3_kat_%s.gd" % data.id)
		if data.id == "parkur":
			code += FileAccess.get_file_as_string("res://scripts/w3/w3_cilgin.gd") + FileAccess.get_file_as_string("res://scripts/w3/w3_track.gd") + FileAccess.get_file_as_string("res://scripts/w3/w3_progress.gd") + FileAccess.get_file_as_string("res://scripts/w3/w3_game.gd")
		for key: String in ["BOARD", "COMBOS"]:
			for item: Dictionary in W3Kats.fact(data.id, key):
				check(code.count("\"%s\"" % item.id) >= 2, "%s: %s kodda işleniyor" % [data.id, item.id])
		for form: String in W3Forms.LIST:
			check(form.is_empty() or code.contains("baki(\"%s\"" % form) or code.contains("\"parkur\", \"%s\"" % form), "%s: Baki %s kombosu işleniyor" % [data.id, form])
		for rule: String in W3Rules.LIST:
			check(code.contains("rule(\"%s\"" % rule) or code.contains("\"%s\"" % rule), "%s: %s kuralı işleniyor" % [data.id, rule])
		for word: String in ["akraba", "Aile Grubu", "kasa içi", "bulut"]:
			check(not RegEx.create_from_string("\"[^\"\\n]*%s" % word).search(code), "%s: yasak söz %s" % [data.id, word])


func _test_goals() -> void:
	check(W3Tracks.LIST.size() == 8, "sekiz parkur")
	for i in W3Tracks.LIST.size():
		var data := W3Tracks.data(i)
		check(data.times[0] > data.times[1] and W3Tracks.medal(i, data.times[1]) == 2 and W3Tracks.medal(i, 999.0) == 0, "madalya süreleri: " + data.name)
		check(W3Tracks.parts(i, "kayit").size() >= 2 and W3Tracks.parts(i, "son").size() == 1 and W3Tracks.parts(i, "altin").size() == 1, "kayıt noktası, bitiş, altın: " + data.name)
		check(data.need == "" or W3Tracks.giver(data.need) < i, "gereken hareket önceki parkurdan gelir: " + data.name)


func _test_save() -> void:
	fresh(3)
	var p := game.progress
	p.on_disk = true
	p.wallet[1] = 321.0
	p.earned[1] = 900.0
	p.boards["gol:" + str(W3Kats.board("gol")[0].id)] = 2
	for data in W3Progress.rooms():
		p.feats[data.id] = 0.0
	p.feats["gol"] = 41.0
	p.dex["gol:" + str((W3Kats.fact("gol", "DEX") as Array)[0].id)] = 3
	p.levels["klasor"] = 1
	p.pups[0] = 3
	p.pastes["gol"] = "kavga"
	p.carried = "buyume"
	p.found.assign(["gol+kavga"])
	p.boss_wins = 1
	p.laps[0] = 2
	p.best[0] = 31.5
	p.tapes[0] = [10, 0, 104, 30, 20, 112]
	p.golds[0] = true
	p.skin = W3Skins.all[1].id
	p.trail = W3Iz.NAMES.keys()[0]
	p.met_baki = true
	p.memories = 12.0
	p.form = "hinc"
	p.recount()
	p.save()
	var back := W3Progress.load_or_new()
	for key: String in p.state():
		check(JSON.stringify(back.state()[key]) == JSON.stringify(p.state()[key]), "kayıt aynen geri gelir: %s %s" % [key, JSON.stringify(back.state()[key]).left(90)])
	for broken: String in ["", "{", "[1,2]", "null", '{"v":2,"wallet":"x","opened":99,"steps":-5,"pastes":{"gol":"tekrar","maden":7},"levels":{"klasor":99},"boards":[1],"dex":7,"feats":{"gol":1e999},"found":[3,"gol+kavga"],"carried":12}',
			'{"v":2,"laps":[3,-1,"x"],"best":[0,1e999],"tapes":[[1,2],[1,2,199],"q"],"clones":[99],"golds":[1,true],"prizes":7}', '{"v":2,"boards":{"gol:yok":4,"parkur":"a"},"combos":[4,"yok"],"wallet":[1e999,null,"a"],"earned":{},"pups":[99,-4],"seconds":"x","seen":{}}']:
		var file := FileAccess.open(W3Progress.PATH, FileAccess.WRITE)
		file.store_string(broken)
		file.close()
		var safe := W3Progress.load_or_new()
		check(safe.opened >= 1 and safe.opened <= W3Progress.HATCH_ROOMS and safe.steps >= 0 and safe.wallet.size() == W3Progress.COINS and is_finite(safe.wallet[0]) and not safe.pastes.has("gol") and safe.level_of("klasor") <= 1
				and safe.copies(0) <= W3Tracks.MOST_COPIES and safe.tapes.size() == W3Tracks.LIST.size() and is_finite(safe.passive(0)), "bozuk kayıt: " + broken.left(24))
	# Eski düzenin kaydı: yeni kuyu baştan başlar, süsler ve Baki kalır, eski dosya yedeklenir.
	DirAccess.remove_absolute(W3Progress.OLD_COPY)
	var words := '{"wallet":[10,20,30,40],"opened":4,"steps":24,"boss_wins":2,"skin":"%s","trail":"%s","met_baki":true,"form":"hinc","memories":31}' % [W3Skins.all[1].id, W3Iz.NAMES.keys()[0]]
	var old := FileAccess.open(W3Progress.PATH, FileAccess.WRITE)
	old.store_string(words)
	old.close()
	var veteran := W3Progress.load_or_new()
	check(veteran.wallet[0] == 0.0 and veteran.opened == 1 and veteran.boss_wins == 0, "eski düzenin parası yeni kuyuya taşınmaz")
	check(veteran.skin == W3Skins.all[1].id and veteran.met_baki and veteran.memories == 31.0, "kılık ve Baki korunur")
	check(FileAccess.file_exists(W3Progress.OLD_COPY) and FileAccess.get_file_as_string(W3Progress.OLD_COPY) == words, "eski kayıt yedeklenir")
	DirAccess.remove_absolute(W3Progress.OLD_COPY)
	DirAccess.remove_absolute(W3Progress.PATH)
	p.on_disk = false


func _test_baki() -> void:
	fresh(1)
	var p := game.progress
	var card: UpgradeData = W3Progress.cards().filter(func(item: UpgradeData) -> bool: return item.id == "geri_sar").front()
	p.levels["klasor"] = 1
	check(not game.baki.is_here() and p.is_hidden(card) and not p.is_open(card), "Baki tanışmadan yoktur")
	fresh(2)
	p = game.progress
	p.levels["klasor"] = 1
	game.player.position = Vector2(0, game.baki.spot().y)
	game.player.climbing = true
	run(0.1)
	check(p.met_baki and p.is_open(card), "merdivende tanışılır, kartları açılır")
	check(not p.form_open("istif") and not game.baki.wear("istif"), "hatırasız form giyilmez")
	for i in range(2, 9):
		fresh(i)
		var at := game.baki.spot()
		check(absf(at.x) < W3Shaft.HALF and at.y < game.ladder_bottom() and (i != 5 or at.y > game.arena.data.floor_y()), "%d. odada merdivenden ulaşılır: %s" % [i, at])
	fresh(4)
	p = game.progress
	p.met_baki = true
	p.memories = 50.0
	var money := p.global_gain()
	var hit := p.damage()
	var row: Dictionary = W3Kats.board("gol")[0]
	var price := p.row_cost("gol", row)
	p.pups[0] = 2
	var idle := p.passive(0)
	check(game.baki.wear("istif") and is_equal_approx(p.global_gain(), money + 0.3) and p.row_cost("gol", row) > price, "İSTİF: gelir artar, fiyat artar")
	check(game.baki.wear("hinc") and is_equal_approx(p.damage(), hit * 1.55) and is_equal_approx(p.passive(0), idle * 0.8), "HINÇ: hasar artar, yavru azalır")
	check(game.baki.wear("uyku") and is_equal_approx(p.damage(), hit * 0.6) and is_equal_approx(p.passive(0), idle * 1.35), "UYKU: tersi")
	check(game.baki.wear("kibir") and p.form_power("kritik") > 0.2 and p.form_power("hiz") < 0.0, "KİBİR: kritik ve yavaş kesiş")
	check(game.baki.wear("obur") and game.player.reach() < W3Player.REACH, "OBUR: kısa menzil")
	for i in 20:
		game.tell(&"kill", {"kind": "koyun"})
	check(is_equal_approx(p.global_gain(), money + 0.6), "OBUR doyar")
	run(13.0)
	check(p.gorge == 0.0, "OBUR acıkır")
	p.levels = {"dal_guc": 4, "dal_bedel": 3, "oldukce": 3}
	p.recount()
	check(is_equal_approx(p.power_of("hinc", "hasar"), 0.55 * 1.6) and is_equal_approx(p.power_of("hinc", "pasif"), -0.08), "dal kartları iyi yanı büyütür, bedeli kısar")
	check(is_equal_approx(p.learned(), 0.15), "öldükçe öğren: %.2f" % p.learned())
	p.memories = 9999.0
	check(is_equal_approx(p.learned(), 0.30), "öldükçe öğren tavanı")
	check(game.baki.wear("") and p.form_power("menzil") == 0.0, "ana dala dönülür")
	# Buldok'un dersleri: her satırın hedefi ve adı var, sırası doğru.
	for id: String in W3Lines.LESSONS:
		check(W3Lines.TITLES.has(id), "dersin adı var: " + id)
		for line: String in W3Lines.LESSONS[id]:
			check(line.count("|") == 1 and line[0] in "sl", "ders satırı düzgün: " + line.left(24))
	for id: String in W3Forms.LIST:
		check(id.is_empty() or W3Skins.by_id("geri_" + id).id == "geri_" + id and ResourceLoader.exists("res://assets/sprites/w3/avci/geri_%s.png" % id), "formun kılığı var: " + id)
	p.seen.clear()
	p.memories = 9.0
	check(W3DersUI.due(p) == "baki_ders", "önce Baki dersi")
	p.seen.append("baki_ders")
	check(W3DersUI.due(p) == "ders_hinc", "sonra açılan formun dersi")
	p.seen.append("ders_hinc")
	check(W3DersUI.due(p) == "", "anlatılan bir daha anlatılmaz")
	# Kodda adı geçen her arayüz sesi gerçekten var (olmayan ses oyunu düşürür).
	var cue := RegEx.create_from_string("(?<!func )play_ui\\(([^\\n]*)")
	var name_ := RegEx.create_from_string("&\"([a-z_]+)\"")
	for folder: String in ["res://scripts/", "res://scripts/w3/", "res://scripts/td/"]:
		for file in DirAccess.get_files_at(folder):
			if file.ends_with(".gd"):
				for call in cue.search_all(FileAccess.get_file_as_string(folder + file)):
					for sound in name_.search_all(call.get_string(1).replace("&\"quick_case\"", "")):
						check(AudioManager._sounds.has(StringName("ui_" + sound.get_string(1))), "arayüz sesi var: %s (%s)" % [sound.get_string(1), file])
	# Geri Sar: düşen son sağlam yere döner, hak bitince diskete.
	for at in W3Progress.COINS:
		fresh(W3Progress.COINS)
		p = game.progress
		for i in W3Progress.COINS:
			p.laps[i] = 1
			p.best[i] = 30.0
		p.levels = {"geri_sar": 1}
		p.recount()
		var track := game.lanes[at]
		game.player.position = track.spot(20.0, 0.0)
		game._find_room()
		track.begin()
		var firm := Vector2.INF
		for item: Rect2 in track._walls + track._shelves:
			var top := Vector2(item.get_center().x, item.position.y)
			if track.along(top.x) > 80.0 and track.area.has_point(top) and item.size.x > 40.0 and track._firm(top):
				firm = top
				break
		check(firm != Vector2.INF, "%d. parkurda sağlam zemin var" % at)
		track._safe_spots.assign([firm])
		var old := p.memories
		track.fail()
		check(game.player.position.distance_to(firm) < 1.0 and track.rewinds == 0 and p.memories == old + 1.0, "%d. parkurda geri sarar, hatıra yazar" % at)
		track._safe_spots.assign([firm])
		track.fail()
		check(game.player.position.distance_to(track.home()) < 1.0, "%d. parkurda hak bitince diskete döner" % at)
	# Son Yedek
	_open_boss()
	game.progress.levels["son_yedek"] = 1
	game.progress.recount()
	game.arena.start()
	game.arena.hearts = 1
	game.arena.hit_player()
	check(game.arena.hearts == 1 and game.boss != null, "son yedek bir can verir")
	check(not game.baki.wear("istif"), "dövüşte form değişmez")
	game.arena.hit_player()
	check(game.arena.hearts == 0, "son yedek bir kez çalışır")


# Çalınan sesleri sırayla yazan kulak.
class Ear extends W3Audio:
	var heard: Array[String] = []

	func play(cue: String, _pitch := 1.0, _gap := 45, _db := 0.0) -> void:
		heard.append(cue)


func _test_cards() -> void:
	check(W3Audio.DB.keys().all(func(cue: String) -> bool: return ResourceLoader.exists(W3Audio.ROOT % cue)), "her sesin w3_ dosyası var")
	check(W3Progress.cards().all(func(card: UpgradeData) -> bool: return ResourceLoader.exists("res://assets/sprites/w3/icons/%s.png" % card.id)), "her kartın simgesi var")
	fresh(4)
	var p := game.progress
	check(W3Progress.cards().size() >= 20, "en az 20 kart: %d" % W3Progress.cards().size())
	p.met_baki = true
	for i in W3Progress.COINS:
		p.wallet[i] = 1e12
	for turn in 12:
		for card in W3Progress.cards():
			while p.buy_card(card):
				pass
	for card in W3Progress.cards():
		check(p.level_of(card.id) == card.max_level, "kart alınır: " + card.id)
	put(3, 220.0)
	game.player.attacking = true
	game.player.dash_pressed = true
	run(4.0)
	check(p.capacity() == 4, "RAM kartları: %d" % p.capacity())
	# Alt katların kartları gerçekten iş yapar.
	fresh(5)
	p = game.progress
	var base := p.damage()
	p.levels = {"katmaniz": 1, "gorevyon": 1, "karsivurus": 1, "imza_bicagi": 1, "altin_kopru": 1}
	p.found.assign(W3Rules.all_mixes().slice(0, 10))
	p.recount()
	check(is_equal_approx(p.damage(), base * 1.1), "imza: karışım başına hasar")
	# Kat içinde: kazanç yankılanır, darbeden sonraki kazanç iki kat öder.
	for effect: String in ["katmaniz", "karsivurus"]:
		p.levels = {effect: 1}
		p.recount()
		check(p.has(effect), "kartın etkisi: " + effect)


func _open_boss() -> void:
	fresh(4)
	game.progress.steps = W3Progress.steps_above(W3Progress.HATCH_ROOMS)
	game.progress.hatch_open = true
	if W3Boss.SEEN not in game.progress.seen:
		game.progress.seen.append(W3Boss.SEEN)
	game.shaft.depth = game.shaft.target()
	game.rebuild()
	game.player.position = Vector2(-60, game.arena.data.floor_y())
	run(0.1)


func _test_boss() -> void:
	_open_boss()
	check(game.here == game.arena, "arenaya girilir")
	# Gerçek bıçakla: simgenin yanında durup keser.
	game.player.position = Vector2(W3Arena.ICON.x + 34.0, game.arena.data.floor_y())
	game.player.aim = Vector2.LEFT
	game.player.attacking = true
	run(1.2)
	game.player.attacking = false
	check(game.boss != null, "simge kesilince Boss açılır")
	if game.boss == null:
		return
	var god := game.player
	var foe := game.boss
	run(1.5)
	for part in 3:
		for i in int(30.0 / STEP):
			god.safe = 1.0
			game.tick(STEP)
		var missing: Array = W3Boss.POOLS[part].filter(func(id: String) -> bool: return not foe.tally.seen.has(id))
		check(missing.is_empty(), "%d. formun saldırıları gelir (eksik: %s)" % [part + 1, missing])
		if part < 2:
			foe._enter(W3Boss.Move.REST)
			foe.hurt(1e9, Vector2.LEFT)
			check(foe.move == W3Boss.Move.CUT and foe.page == part and is_equal_approx(foe.hp, foe.page_floor()) and foe.free == W3Boss.FREE[part], "%d. form biter, pencere kesilmeyi bekler" % (part + 1))
			run(W3Boss.CUT_TIME + 2.0)
			check(foe.page == part + 1 and game.arena.reached == part + 1 and is_equal_approx(foe.hp, foe.max_hp * foe.page_top()), "sıradaki form açılır")
			check(foe.body_share() < (0.75 if part == 0 else 0.01), "kesilmese de pencere küçülür: %.2f" % foe.body_share())
	check(foe.rage and foe.parts.is_empty(), "son formda yalnız kafa kalır")
	for rule: String in W3Rules.LIST:
		game.arena.set_rule(rule)
		for i in int(9.0 / STEP):
			god.safe = 1.0
			game.tick(STEP)
			for item: W3Prey in game.arena.prey.duplicate():
				if is_instance_valid(item) and not item.gone and randf() < 0.004:
					item.hurt(9999.0, Vector2.UP)
		check(game.boss != null, "arenada " + rule)
	var gain := game.progress.global_gain()
	foe._enter(W3Boss.Move.REST)
	foe.hurt(1e9, Vector2.UP)
	check(foe.move == W3Boss.Move.LAST and foe.hp <= 0.0, "can bitince son kesik beklenir")
	run(4.0)
	check(game.boss != null, "son kesik atılmadan ölmez")
	check(not foe.slice(foe.position + Vector2(200, -50), foe.position + Vector2(200, 50)), "son kesik sihirbazdan geçmeli")
	check(foe.slice(foe.position + Vector2(-60, -40), foe.position + Vector2(60, 40)), "son kesik atılır")
	run(3.0)
	check(game.boss == null and game.progress.boss_wins == 1 and game.arena.reached == 0, "Boss ölür")
	check(game.progress.global_gain() > gain * 1.9, "kalıcı ödül")
	check(game.progress.capacity() == 2, "ödül: bir kopya daha")
	game.player.position = Vector2(W3Arena.DOOR_X, game.arena.data.floor_y())
	run(0.5)
	# Yenilgi
	_open_boss()
	game.arena.start()
	for i in 40:
		if game.boss == null:
			break
		game.player.safe = 0.0
		game.shove(game.player.position + Vector2(5, 0), 1.0)
		await_frame()
	check(game.boss == null or game.arena.hearts <= 0, "can bitince dövüş biter")
	game.arena._lose()
	game.arena.reached = 2
	game.arena.start()
	check(game.boss.page == 1 and is_equal_approx(game.boss.hp, game.boss.max_hp * game.boss.page_top()), "yenilen, vardığı formun bir gerisinden başlar")


func await_frame() -> void:
	if game.arena.hearts <= 0 and game.boss != null:
		game.arena._lose()


## Madenin kendi kuralları: halka çiz, kes, ödeme, iz, dev eşya, kalp, uyku, yaratıklar, geliştirmeler.
func _mine(ups := {}, form := "", at := Vector2(600, 300)) -> W3Kat:
	fresh(4)
	seed(3)
	for up: String in ups:
		game.progress.boards["maden:" + up if not ":" in up else up] = ups[up]
	game.progress.form = form
	game.progress.recount()
	game.enter_kat(game.rooms[3])
	var kat := game.kat
	kat._lesson = 9
	kat._things.clear()
	kat._foes.clear()
	var solid := PackedByteArray()
	solid.resize(kat.COLS * kat.ROWS)
	solid.fill(255)
	kat._base = solid
	kat._mass = solid.duplicate()
	kat._dive()
	kat._mode = kat.DIVE
	kat._vel = Vector2.ZERO
	kat._head = 0.0
	kat._pos = at
	kat._next_event = 1e9
	return kat


func _spend(kat: W3Kat, seconds: float, way := Vector2.ZERO) -> void:
	for i in int(seconds * 60.0):
		kat.pad.move = way
		kat.tick(1.0 / 60.0)
	kat.pad.clear()


## Merkezin çevresinde, izini kapatana dek döner. Kaç kesim olduğunu verir.
func _ring(kat: W3Kat, mid: Vector2, r: float, seconds := 9.0) -> int:
	var before: int = kat._tally.cuts
	kat._drop_trail()
	kat._pos = mid + Vector2(r, 0)
	kat._head = PI * 0.5
	kat._vel = Vector2(0, 170)
	for i in int(seconds * 60.0):
		var gap: Vector2 = kat._pos - mid
		kat.pad.move = Vector2.from_angle(gap.angle() + PI * 0.5 + 1.35 * clampf((gap.length() - r) / 40.0, -1.0, 1.0))
		kat._safe = 1.0
		kat._sleep = maxf(kat._sleep, 20.0)
		kat.tick(1.0 / 60.0)
		if kat._tally.cuts > before:
			break
	kat.pad.clear()
	return int(kat._tally.cuts) - before


func _teeth(kat: W3Kat, mid: Vector2, count: int, kind := 1) -> void:
	for n in count:
		kat._thing(kind, mid + Vector2.from_angle(n * TAU / count) * 14.0)
	kat._near_left = 0.0


## Aynı beş dişi keser, 1,5 saniye bekler, kazancı verir.
func _cut_pay(ups := {}, form := "", count := 5) -> float:
	var mid := Vector2(600, 300)
	var kat := _mine(ups, form)
	_teeth(kat, mid, count)
	var before := game.progress.earned[3]
	_ring(kat, mid, 58.0)
	_spend(kat, 0.9, Vector2.UP)
	return game.progress.earned[3] - before


func _test_mine() -> void:
	var mid := Vector2(600, 300)
	# İzini kapatınca içerideki dişler çıkar, dışarıdaki kalır, yeri boşalır.
	var kat := _mine()
	var p := game.progress
	_teeth(kat, mid, 5)
	var far_tooth: Dictionary = kat._thing(1, mid + Vector2(150, 0))
	var before := p.earned[3]
	check(_ring(kat, mid, 60.0) == 1, "maden: iz kapanınca kesilir")
	_spend(kat, 1.2, Vector2.UP)
	check(p.feat("maden") == 5.0 and not far_tooth.gone and kat._things.size() == 1, "maden: halkanın içi çıkar, dışı kalır (%.0f)" % p.feat("maden"))
	check(p.earned[3] > before + 1.5, "maden: kesim hemen öder (%.1f)" % (p.earned[3] - before))
	check(not kat._soil(mid) and kat._soil(mid + Vector2(150, 0)), "maden: kesilen yer boşalır")
	check(kat._pieces.is_empty() and kat._combo == 1, "maden: parça dağılır, seri başlar")
	# Boş halka seri saymaz.
	kat = _mine()
	_ring(kat, mid, 60.0)
	check(kat._tally.cuts == 1 and kat._combo == 0, "maden: boş halka seri saymaz")
	# Bir arada kesmek ayrı ayrı kesmekten değerlidir.
	var crowd := _cut_pay({}, "", 8)
	var pair := _cut_pay({}, "", 4)
	check(crowd > pair * 2.2, "maden: kalabalık halka daha değerli (%.1f %.1f)" % [crowd, pair])
	# İzin ardı kapanır: geçtiğin yer yeniden et olur.
	kat = _mine({}, "", Vector2(200, 500))
	_spend(kat, 0.6, Vector2.RIGHT)
	var old: Vector2 = kat._line[2]
	check(kat._mass[kat._spot(old)] < 100, "maden: matkap iz açar")
	_spend(kat, 4.0, Vector2.RIGHT)
	check(kat._mass[kat._spot(old)] > 200 and kat._length <= kat._trail_most() + 10.0, "maden: iz sınırlı, ardı kapanır")
	check(kat._pos.x > 600.0 and absf(kat._pos.y - 500.0) < 30.0, "maden: matkap düz gider (%.0f)" % kat._pos.x)
	# Zayıf matkap derinde ağırlaşır, güç gelince hızlanır.
	var slow: float = kat._bite_rate(4)
	kat = _mine({"matkap": 10})
	check(slow < 0.4 and kat._bite_rate(4) > 0.95, "maden: derin katman güç ister (%.2f %.2f)" % [slow, kat._bite_rate(4)])
	# Fare de klavye de yönetir; hangisi oynarsa o.
	kat = _mine()
	kat.pad.aim = kat._to(kat._pos + Vector2(-200, 0))
	for i in 120:
		kat.pad.aim = kat._to(kat._pos + Vector2(-200, 0))
		kat.tick(1.0 / 60.0)
	check(kat._pos.x < 480.0, "maden: fare matkabı çeker")
	# Boşlukta düşülür; HAFİF ÇENE kuralında düşülmez.
	for rule: String in ["", "yercekimsiz"]:
		kat = _mine()
		if not rule.is_empty():
			game.progress.pastes["maden"] = rule
			game.rooms[3].refresh_rules()
		kat._hollow(mid, 150.0)
		kat._pos = mid
		kat._head = 0.0
		kat._vel = Vector2.ZERO
		_spend(kat, 0.5, Vector2.RIGHT)
		check((kat._pos.y > mid.y + 20.0) == rule.is_empty(), "maden: boşluk (%s) %.0f" % [rule, kat._pos.y - mid.y])
	# Dev eşya: yarım halka işaretler, tamamı çıkarır; tek parça iki kat eder.
	kat = _mine({"bagaj": 6})
	p = game.progress
	var sofa: Dictionary = kat._thing(kat.SWALLOWED, mid, {"frame": 6, "rx": 56.0, "ry": 32.0, "r": 32.0, "worth": 100.0, "size": 1.8})
	before = p.earned[3]
	kat._cut_out(kat._circle(mid - Vector2(40, 0), 50.0), "el")
	check(not sofa.gone and sofa.marks > 0, "maden: yarım halka dev eşyayı işaretler (%.2f)" % kat._marked(sofa))
	kat._cut_out(kat._circle(mid + Vector2(40, 0), 60.0), "el")
	_spend(kat, 0.8, Vector2.UP)
	var twice := p.earned[3] - before
	check(sofa.gone and twice > 90.0, "maden: iki parçada da çıkar (%.0f)" % twice)
	kat = _mine({"bagaj": 6})
	p = game.progress
	kat._thing(kat.SWALLOWED, mid, {"frame": 6, "rx": 56.0, "ry": 32.0, "r": 32.0, "worth": 100.0, "size": 1.8})
	before = p.earned[3]
	check(_ring(kat, mid, 92.0) == 1, "maden: matkapla dev eşyanın çevresi dönülür")
	_spend(kat, 0.8, Vector2.UP)
	check(p.earned[3] - before > twice * 1.5, "maden: tek parça iki kat (%.0f / %.0f)" % [p.earned[3] - before, twice])
	# Matkap eşyanın içinden geçemez.
	kat = _mine({}, "", mid - Vector2(150, 0))
	kat._thing(kat.SWALLOWED, mid, {"frame": 6, "rx": 56.0, "ry": 32.0, "r": 32.0, "worth": 100.0})
	kat._near_left = 0.0
	var inside := false
	for i in 200:
		kat.pad.move = Vector2.RIGHT
		kat.tick(1.0 / 60.0)
		var gap: Vector2 = kat._pos - mid
		inside = inside or Vector2(gap.x / 56.0, gap.y / 32.0).length() < 0.95
	check(not inside and kat._pos.x > mid.x + 60.0, "maden: eşyanın çevresinden kayar")
	# Kola: zincirleme patlar, sağ tık atar.
	kat = _mine()
	for n in 4:
		kat._thing(kat.COLA, mid + Vector2(40.0 * n, 0), {"r": 13.0, "size": 1.0})
	kat._boom(mid, false)
	_spend(kat, 2.0, Vector2.UP)
	check(kat._booms == 5 and "zincir" in kat._finds_later, "maden: kola zinciri (%d)" % kat._booms)
	kat = _mine()
	_teeth(kat, mid + Vector2(120, 0), 4)
	kat.pad.aim = kat._to(mid + Vector2(120, 0))
	kat.pad.alt = true
	kat.tick(1.0 / 60.0)
	kat.pad.alt = false
	_spend(kat, 1.0, Vector2.LEFT)
	check(kat._cans == 0 and game.progress.feat("maden") >= 3.0, "maden: atılan kola yuvarlak keser")
	# Mikrop izi kemirir, antikor kemirmez; çarpan uykudan yer, turbo ezer.
	for kind: String in ["mikrop", "antikor"]:
		kat = _mine({}, "", Vector2(200, 500))
		_spend(kat, 1.6, Vector2.RIGHT)
		var long: int = kat._line.size()
		kat._foe(kind, kat._line[8])
		_spend(kat, 0.1, Vector2.RIGHT)
		check((kat._line.size() < long - 4) == (kind == "mikrop"), "maden: %s izi kemirir mi" % kind)
	var nap: Array[float] = []
	for armor in 2:
		kat = _mine({"kask": 4 * armor})
		kat._foe("antikor", kat._pos + Vector2(4, 0))
		var full: float = kat._sleep
		_spend(kat, 0.1, Vector2.LEFT)
		nap.append(full - kat._sleep)
	check(nap[0] > 3.5 and nap[1] < nap[0] * 0.5, "maden: çarpan uykudan yer, kask azaltır (%.1f %.1f)" % [nap[0], nap[1]])
	kat = _mine()
	kat._foe("mikrop", kat._pos + Vector2(60, 0))
	for i in 40:
		kat.pad.move = Vector2.RIGHT
		kat.pad.fire = true
		kat.tick(1.0 / 60.0)
	check(kat._foes.is_empty() and "mikrop" in kat._finds_later, "maden: turbo mikrobu ezer")
	check(kat._turbo < 0.7, "maden: turbo biter (%.2f)" % kat._turbo)
	# Uyku bitince hapşırır, yüzeye çıkarır, para durur, içi yenilenir.
	kat = _mine()
	p = game.progress
	_teeth(kat, mid, 5)
	_ring(kat, mid, 60.0)
	kat._sleep = 0.05
	_spend(kat, 4.0)
	check(kat._mode == kat.REST and kat._pos.y < 0.0 and p.earned[3] > 1.0 and kat._pieces.is_empty(), "maden: hapşırınca yüzeye çıkarsın, para durur")
	check(kat._things.size() > 500 and kat._soil(mid) and p.dex.get("maden:hapsu", 0) == 1, "maden: devin içi yenilenir (%d)" % kat._things.size())
	kat._top_age = 1.0
	kat.pad.tap = true
	kat.tick(1.0 / 60.0)
	kat.pad.tap = false
	_spend(kat, 0.6)
	check(kat._mode == kat.DIVE and kat._sleep > 30.0, "maden: yeniden dalınır")
	# Varılan katman açılır, sonraki dalış oradan başlar.
	kat = _mine({"matkap": 10}, "", Vector2(600, 900))
	kat.tick(1.0 / 60.0)
	check("maden_kat_1_2" in game.progress.seen and kat._open_layers == 3, "maden: varılan katman açılır")
	kat._from_layer = 2
	kat._dive()
	_spend(kat, 1.0)
	check(kat._mode == kat.DIVE and kat._layer_at(kat._pos.y) == 2, "maden: derinden başlanır")
	# Taş kalp üç halkada sökülür, yeni dev gelir.
	kat = _mine({"bagaj": 12, "matkap": 10}, "", Vector2(600, 2100))
	p = game.progress
	kat._thing(kat.HEART, kat.HEART_AT, {"rx": 62.0, "ry": 56.0, "r": 60.0, "worth": 30.0})
	kat._near_left = 0.0
	for n in 3:
		check(kat._shell == n and _ring(kat, kat.HEART_AT, 82.0) == 1, "maden: kalbin %d. halkası" % (n + 1))
	check(p.dex.get("maden:dip", 0) == 1 and kat._shell == 3, "maden: kalp çalındı")
	_spend(kat, 6.0)
	check(kat._mode == kat.REST and kat._giant == 2 and kat._open_layers == 1, "maden: yeni dev gelir (%d)" % kat._giant)
	# Ucube geliştirmeler ve kurallar gerçekten bir şey yapar.
	var plain := _cut_pay()
	var rich := _cut_pay({"deger": 10})
	check(rich > plain * 2.0, "maden: tartı hilesi (%.1f %.1f)" % [rich, plain])
	check(_cut_pay({"dinamit": 1, "damar": 1}) >= plain * 0.95, "maden: gübreli kola kesimi bozmaz")
	check(_cut_pay({"oran": 1}, "kibir") < plain * 0.8 or _cut_pay({"oran": 1}, "kibir", 9) > _cut_pay({"oran": 1}, "", 9) * 1.4, "maden: kusursuz kesim")
	var wins: Dictionary = {"makas": 0, "kara": 0, "yapistir": 0, "ikiz": 0, "suru": 0, "tekrar": 0, "yuvarla": 0, "miknatis": 0, "": 0}
	for which: String in wins:
		kat = _mine({which: 1} if which in ["makas", "kara", "yapistir", "ikiz", "suru"] else {})
		game.progress.pastes["maden"] = which if which in ["tekrar", "yuvarla", "miknatis"] else "buyume"
		game.rooms[3].refresh_rules()
		_teeth(kat, mid, 5)
		# Halkanın dışında, altında ve yukarısında da diş var.
		for n in 60:
			kat._thing(1, mid + Vector2.from_angle(n * TAU / 20.0) * (79.0 + 26.0 * (n / 20)))
		kat._near_left = 0.0
		if which == "ikiz":
			kat._twin = {"at": kat._pos, "head": 0.0, "line": PackedVector2Array(), "bites": [] as Array[PackedInt32Array], "length": 0.0, "side": -1.0}
		_ring(kat, mid, 58.0)
		var first: int = kat._tally.best
		_spend(kat, 3.2, Vector2.UP if which == "tekrar" else Vector2.LEFT)
		var left := 0
		for item: Dictionary in kat._things:
			left += int(not item.gone)
		# Kimi kesim sayısını, kimi halkanın bereketini, kimi toplanan dişi artırır.
		wins[which] = {"cuts": int(kat._tally.cuts), "best": first, "teeth": 65 - left, "copy": int(kat._things.any(func(item: Dictionary) -> bool: return item.copy))}
	# KOPAN KENAR bu odanın kendi kuralıdır, hep açıktır: halkaya değen dişler de gelir.
	check(wins[""].best > 15, "maden: kopan kenar (%d)" % wins[""].best)
	var proof := {"makas": "cuts", "ikiz": "cuts", "suru": "cuts", "tekrar": "cuts", "kara": "teeth", "yuvarla": "teeth", "miknatis": "teeth", "yapistir": "copy"}
	for which: String in proof:
		var key: String = proof[which]
		check(wins[which][key] > wins[""][key], "maden: %s işe yarar (%d / %d)" % [which, wins[which][key], wins[""][key]])
	kat = _mine()
	game.progress.pastes["maden"] = "buyume"
	game.rooms[3].refresh_rules()
	var swollen: Dictionary = kat._thing(1, mid + Vector2(0, 90))
	_spend(kat, 0.9, Vector2.UP)
	check(swollen.grown > 1.05, "maden: hormonlu diş şişer (%.2f)" % swollen.grown)
	kat = _mine()
	game.progress.pastes["maden"] = "kavga"
	game.rooms[3].refresh_rules()
	kat._foe("mikrop", mid + Vector2(200, 0)).vel = Vector2.ZERO
	kat._foe("antikor", mid + Vector2(260, 0)).vel = Vector2.ZERO
	_spend(kat, 2.0, Vector2.LEFT)
	check(kat._foes.size() == 1 and kat._foes[0].fat > 2.0, "maden: güreşi kazanan şişer")
	# Bütün olaylar başlar, biter, yarıda bırakılabilir.
	for which: String in kat.EVENTS:
		kat = _mine({"bagaj": 4}, "", Vector2(600, 800))
		kat._new_giant()
		kat._near_left = 0.0
		kat.tick(1.0 / 60.0)
		kat._start_event(which)
		for i in 480:
			kat.bot(1.0 / 60.0)
			kat._sleep = 30.0
			kat.tick(1.0 / 60.0)
		check(kat._mode == kat.DIVE and kat._event.is_empty(), "maden olayı biter: " + which)
	# Ders oynatarak biter ve bir daha gelmez.
	fresh(4)
	seed(5)
	game.enter_kat(game.rooms[3])
	kat = game.kat
	check(kat._lesson == 0, "maden: ilk girişte ders var")
	for i in 60 * 60:
		kat.bot(1.0 / 60.0)
		kat.tick(1.0 / 60.0)
		if kat._lesson >= 9:
			break
	check(kat._lesson == 9 and "maden_ders3" in game.progress.seen and kat._sleep > 30.0, "maden: ders biter, süre ancak o zaman başlar")
	game.leave_kat()
	# Her buluntuya ulaşılır; altı devde de içerik bol ve çevresi dönülebilir yerdedir.
	var code := FileAccess.get_file_as_string("res://scripts/w3/kat/w3_kat_maden.gd")
	kat = _mine()
	var ids: Array = kat.SWALLOW.map(func(item: Dictionary) -> String: return item.id)
	for item: Dictionary in W3Kats.fact("maden", "DEX"):
		check(code.contains("note(\"%s\"" % item.id) or item.id in kat.ORE_IDS or item.id in ids or item.id in ["mikrop", "antikor", "sinir", "tenya", "kralantikor"], "maden buluntusu bulunabilir: " + item.id)
	for n in 6:
		seed(n)
		kat._giant = n + 1
		kat._new_giant()
		var good := true
		var teeth := 0
		for item: Dictionary in kat._things:
			teeth += int(item.kind <= kat.KING)
			good = good and (item.kind > kat.KING and item.kind < kat.SWALLOWED or item.at.x > item.rx + 28.0 and item.at.x < kat.WIDE - item.rx - 28.0 and item.at.y < kat.DEEP - item.ry - 28.0)
		check(good and teeth > 450, "maden %d: diş bol, hepsi dönülecek yerde (%d)" % [n + 1, teeth])


func _test_facts() -> void:
	for data in W3Progress.rooms():
		var id := data.id
		for key: String in ["NAME", "HOW", "GOAL", "GOAL_TEXT", "BOARD", "DEX", "RULES", "COMBOS", "BAKI", "ICON"]:
			check(W3Kats.fact(id, key) != null, "%s: %s yazılı" % [id, key])
		check((W3Kats.fact(id, "HOW") as Array).size() <= 4, id + ": en çok 4 satır anlatım")
		check(W3Art.texture(W3Kats.fact(id, "ICON")[0]) != null, id + ": makine resmi")
		check(W3Lines.TALKS.has(id) and (data.index_ok() if data.has_method("index_ok") else true), id + ": Buldok'un sözü")
		var weird := 0
		var names: Array = []
		for item: Dictionary in W3Kats.fact(id, "BOARD"):
			names.append(item.id)
			weird += int(item.get("kind", "") == "u")
			check(item.has_all(["id", "name", "text", "cost", "grow", "most", "value", "unit", "sheet", "frame"]), "%s:%s eksiksiz" % [id, item.id])
			check(W3Art.texture(item.sheet) != null and int(item.frame) < int(W3Art.FRAMES.get(item.sheet, 1)), "%s:%s resmi var" % [id, item.id])
			check(item.get("kind", "") != "u" or item.has("bad"), "%s:%s bedeli yazılı" % [id, item.id])
		check(weird >= 4 and names.size() - weird >= 5, "%s: en az 5 düz, 4 ucube (%d, %d)" % [id, names.size() - weird, weird])
		check(names.size() <= 17, id + ": tezgâha sığar")
		for item: Dictionary in W3Kats.fact(id, "DEX"):
			check(W3Art.texture(item.sheet) != null and int(item.frame) < int(W3Art.FRAMES.get(item.sheet, 1)) and int(item.rare) <= 5, "%s dex %s" % [id, item.id])
		var rules: Dictionary = W3Kats.fact(id, "RULES")
		check(W3Rules.LIST.keys().all(func(rule: String) -> bool: return rules.has(rule)), id + ": yedi kural")
		var combos: Array = W3Kats.fact(id, "COMBOS")
		check(combos.size() >= 5, id + ": en az 5 kombo")
		for item: Dictionary in combos:
			for part: String in [item.a, item.b]:
				var key: String = part if ":" in part else id + ":" + part
				check(not W3Kats.row(key.get_slice(":", 0), key.get_slice(":", 1)).is_empty(), "%s kombo %s: %s vardır" % [id, item.id, part])
		var mates: Dictionary = W3Kats.fact(id, "BAKI")
		for form: String in W3Forms.LIST:
			if form != "":
				check(mates.has(form) and mates[form].need in names, "%s: Baki %s kombosu" % [id, form])


func _test_prompt() -> void:
	fresh(1)
	var p := game.progress
	p.wallet[0] = 1000.0
	put(0, W3Room.SHOP_AT)
	run(2.0)
	check(p.wallet[0] == 1000.0 and p.boards.is_empty() and game.prompt.get("id", "") == "shop", "tezgâhın önünde durmak bir şey almaz")
	put(0, W3Room.PLAY_AT)
	run(0.3)
	check(game.prompt.get("id", "") == "kat", "makinede oyun kartı çıkar")
	game.use()
	check(game.kat != null and game.kat.id == "gol", "[E] katı açar")
	game.leave_kat()
	check(game.kat == null, "kattan çıkılır")
	game.player.position = Vector2(4, game.shaft.depth)
	run(0.4)
	check(game.prompt.get("id", "") == "block" and p.steps == 0, "hedef bitmeden basamak satılmaz: %s" % game.prompt.get("id", ""))
	p.feats["gol"] = 999.0
	run(1.0)
	check(game.prompt.get("id", "") == "step" and p.steps == 0 and p.wallet[0] == 1000.0, "hedef bitince basamak kartı çıkar, kendiliğinden alınmaz")
	game.use()
	check(p.steps == 1 and p.wallet[0] < 1000.0, "[E] bir basamak alır")


func _test_shop() -> void:
	fresh(2)
	var p := game.progress
	for data in W3Progress.rooms().slice(0, 2):
		var row: Dictionary = W3Kats.fact(data.id, "BOARD")[0]
		var at := W3Progress.room_index(data.id)
		p.wallet[at] = 0.0
		check(not p.buy_row(data.id, row), data.id + ": parasız alınmaz")
		p.wallet[at] = p.row_cost(data.id, row)
		check(p.buy_row(data.id, row) and p.wallet[at] == 0.0 and p.kat_level(data.id, row.id) == 1, data.id + ": alınır, para düşer")
		p.boards[data.id + ":" + str(row.id)] = int(row.most)
		p.wallet[at] = 1e12
		check(not p.buy_row(data.id, row), data.id + ": en üst seviyeden sonra alınmaz")
	for data in W3Progress.rooms():
		for item: Dictionary in W3Kats.fact(data.id, "BOARD"):
			if int(item.get("need", 0)) > 0:
				p.feats.erase(data.id)
				check(not p.row_shown(data.id, item), "%s:%s sayaç dolmadan görünmez" % [data.id, item.id])


func _test_combos() -> void:
	fresh(W3Progress.COINS)
	var p := game.progress
	check(p.fresh_combos().is_empty(), "başta kombo yok")
	for data in W3Progress.rooms():
		for item: Dictionary in W3Kats.fact(data.id, "BOARD"):
			p.boards[data.id + ":" + str(item.id)] = 1
	var count := 0
	for data in W3Progress.rooms():
		count += (W3Kats.fact(data.id, "COMBOS") as Array).size()
	var opened := p.fresh_combos()
	check(opened.size() == count, "bütün kombolar bir kez açılır (%d/%d)" % [opened.size(), count])
	check(p.fresh_combos().is_empty(), "ikinci kez haber verilmez")
	p.memories = 60.0
	for form: String in W3Forms.LIST:
		if form == "":
			continue
		p.form = form
		check(p.fresh_combos().size() == W3Progress.COINS, form + ": her katta bir Baki kombosu")


func _test_pastes() -> void:
	fresh(W3Progress.COINS)
	check(W3Rules.all_mixes().size() == W3Progress.COINS * 6, "42 karışım")
	put(1, W3Room.FILE_AT)
	game.copy()
	check(game.progress.carried == W3Progress.rooms()[1].rule, "dosya kopyalanır")
	put(0, W3Room.SLOT_AT)
	var before := game.progress.global_gain()
	game.paste()
	check(game.rooms[0].has_rule(W3Progress.rooms()[1].rule) and game.progress.found.size() == 1 and game.progress.global_gain() > before, "yapıştırılan kural işler, gelir artar")
	put(2, W3Room.SLOT_AT)
	for i in 5:
		game.paste()
	check(game.progress.pastes.size() <= game.progress.capacity(), "RAM sınırı")
	put(0, W3Room.SLOT_AT)
	game.strip()
	check(not game.progress.pastes.has("gol"), "sökülür")


## Makas: atılan şey kesilir ve döner, kombo makası hızlandırır, pencere form arasında kesilir, soru, kurallar, ders.
func _test_makas() -> void:
	var foe := _fight()
	var me := game.player
	# Bıçak saldırıya işlemez, makas işler.
	for i in 3:
		foe.shoot("ileri", Vector2(-200.0 + 70.0 * i, foe.ground() - 100.0), 0.0, {"way": 1.0, "still": true})
	foe.strike(Vector2(-200, foe.ground() - 100.0), 0.0, 47.0, PI, 100.0, ["govde"])
	check(foe.shots.size() == 3, "bıçak uçan saldırıya işlemez")
	foe.cuts = 0.5
	var row := [Vector2(-250, foe.ground() - 100.0), Vector2(-20, foe.ground() - 100.0)]
	check(not foe.slice(row[0], row[1]) and foe.shots.size() == 3, "makas dolmadan kesilmez")
	foe.cuts = 1.0
	check(not foe.slice(Vector2(-300, foe.ground() - 20.0), Vector2(-100, foe.ground() - 20.0)) and foe.cuts >= 1.0 and foe.note != "", "boşa çizilen çizgi makas yemez")
	var hp := foe.hp
	foe.position = Vector2(200, foe.ground() - 110.0)
	check(foe.slice(row[0], row[1]) and foe.shots.is_empty() and foe.halves.size() == 6 and foe.cuts < 0.01, "tek çizgi üç düğmeyi de ikiye böler")
	check(foe.combo == 3 and is_equal_approx(foe.speed(), 1.0 + 3.0 * W3Boss.BY_COMBO), "kesilen kadar kombo")
	run(1.6)
	var back := hp - foe.hp
	check(foe.halves.is_empty() and back > game.progress.damage() * W3Boss.RETURN * 3.0, "yarımlar Boss'a döner, üçü üç taneden çok acıtır")
	check(W3Boss.bonus(1) == 1.0 and W3Boss.bonus(3) > W3Boss.bonus(2) and W3Boss.bonus(50) == W3Boss.MOST_GAIN, "çarpan artar, tavanı vardır")
	# Kombo makası hızlandırır; darbe ve oyalanmak bozar.
	foe.cuts = 0.0
	foe.combo = 0
	foe.strike(foe.position, 0.0, 60.0, PI, 1.0, [])
	var slow := foe.cuts
	foe.cuts = 0.0
	foe._link(8)
	foe.strike(foe.position, 0.0, 60.0, PI, 1.0, [])
	check(slow > 0.0 and foe.cuts > slow * 2.0, "kombo makası hızlı doldurur: %.3f -> %.3f" % [slow, foe.cuts])
	foe._link(100)
	check(foe.speed() == W3Boss.FASTEST, "hızın tavanı vardır")
	foe.combo = 9
	foe.player_hit()
	check(foe.combo == 4 and me.safe > 1.0, "darbe komboyu yarıya indirir, kısa süre korur")
	foe.combo_left = 0.1
	run(0.3)
	check(foe.combo == 0, "oyalanan komboyu yitirir")
	# Boss'un üstünden geçen çizgi iz bırakır; atılırken yakalanan sersemler.
	foe = _fight(2)
	foe.cuts = 2.0
	foe.position = Vector2(0, foe.ground() - 60.0)
	check(foe.slice(foe.position + Vector2(-60, 0), foe.position + Vector2(60, 0)) and foe.scars.size() == 1, "çizgi Boss'un kendisini de keser")
	foe._enter(W3Boss.Move.DASH)
	foe.slice(foe.position + Vector2(-60, 0), foe.position + Vector2(60, 0))
	check(foe.move == W3Boss.Move.STUCK and foe.softness() == 2.0 and foe.tally.counters == 1, "atılırken kesilen Boss sersemler, yumuşar")
	# Her saldırı: başlar, biter, kesilebilen kesilir.
	for page in 3:
		foe = _fight(page)
		for id: String in W3BossSaldiri.ATTACKS:
			for level in 3:
				foe.shots.clear()
				foe._cast(id, level)
				check(not foe.shots.is_empty(), "%s %d. basamak bir şey atar" % [id, level])
				if page > 0 and level < 2:
					continue
				var cut := 0
				for i in int(9.0 / STEP):
					game.player.safe = 1.0
					foe.clock = -5.0
					game.tick(STEP)
					if i % 40 == 0:
						foe.cuts = 5.0
						for shot: Dictionary in foe.shots.duplicate():
							if foe.soft(shot) and shot in foe.shots:
								var spot: Vector2 = shot.at if shot.kind != "kablo" else (shot.from as Vector2).lerp(shot.at, 0.5)
								var side: Vector2 = Vector2(0, 30) if shot.kind != "kablo" else ((shot.at as Vector2) - shot.from).orthogonal().normalized() * 30.0
								foe.slice(spot - side, spot + side)
								cut += 1
								break
					if foe.shots.is_empty():
						break
				check(foe.shots.is_empty(), "%s %d. basamak biter" % [id, level])
				check(cut > 0 or id in ["sozlesme", "isin"], "%s makasla kesilir" % id)
	# Mavi ekranda boş sütun hep bir yandakidir.
	var fair := true
	for i in 60:
		foe.shots.clear()
		game.player.position.x = randf_range(-300, 300)
		foe._cast("isin", 2)
		var near := roundi(game.player.position.x / W3BossSaldiri.COLUMN) + 3
		for wave in 4:
			var full := foe.shots.slice(wave * 6, wave * 6 + 6).map(func(shot: Dictionary) -> int: return roundi(shot.at.x / W3BossSaldiri.COLUMN) + 3)
			var hole: int = range(7).filter(func(k: int) -> bool: return not k in full)[0]
			fair = fair and full.size() == 6 and absi(hole - near) == 1
			near = hole
	foe.shots.clear()
	check(fair, "mavi ekranda boş yer hep bir adım ötededir")
	# Zaman: nişanda yavaşlar, bırakınca keser.
	foe = _fight()
	foe.cuts = 3.0
	foe.shoot("ileri", Vector2(0, foe.ground() - 20.0), 0.0, {"way": 1.0, "still": true})
	foe.read(Vector2(-60, foe.ground() - 20.0), true)
	check(foe.aiming and is_equal_approx(foe.tempo(STEP), W3Boss.AIM_PACE), "sağ tık zamanı yavaşlatır")
	foe.read(Vector2(60, foe.ground() - 20.0), true)
	foe.read(Vector2(60, foe.ground() - 20.0), false)
	check(not foe.aiming and foe.tally.slices == 1 and is_equal_approx(foe.tempo(STEP), 1.0), "bırakınca keser, zaman düzelir")
	foe.cuts = 0.2
	foe.read(foe.position, true)
	check(not foe.aiming and foe.note_left > 0.0, "makas boşken nişan alınmaz, söyler")
	foe.read(foe.position, false)
	foe.cuts = 2.0
	foe.note_left = 0.0
	game.player.stun = 0.3
	foe.read(foe.position, true)
	check(not foe.aiming and foe.note_left <= 0.0, "sersemken nişan bekler, yanlış uyarı çıkmaz")
	game.player.stun = 0.0
	foe.read(foe.position, true)
	check(foe.aiming, "kendine gelince nişan başlar")
	foe.stop_aim()
	# Form arası: pencere tam çizgiden bölünür, düşenler ikinci formda peşine takılır.
	foe = _fight()
	foe.hurt(1e9, Vector2.UP)
	foe.clock = 1.0
	foe.tilt = 0.0
	var at := foe.position
	check(absf(foe.split(at + Vector2(60, -40), at + Vector2(60, 40)).share - 56.0 / 232.0) < 0.02, "pay, çizginin ayırdığı kadardır")
	var hearts := game.arena.hearts
	check(foe.slice(at + Vector2(60, -40), at + Vector2(60, 40)) and foe.slice(at + Vector2(-70, -40), at + Vector2(-60, 40)) and foe.slice(at + Vector2(-40, 45), at + Vector2(40, 40)), "üç kesik de pencereye iner")
	var shape := foe.body_share()
	check(foe.free == 0 and not foe.slice(at + Vector2(0, -40), at + Vector2(0, 40)) and foe.chunks.size() == 3, "üçten fazlası olmaz")
	for i in int(2.0 / STEP):
		game.tick(STEP)
		if foe.page == 1:
			break
	check(foe.page == 1 and is_equal_approx(foe.body_share(), shape) and foe.parts.all(func(part: Dictionary) -> bool: return part.page == 1) and not foe.tapes.is_empty(), "ikinci form, oyuncunun kestiği biçimdedir")
	check(foe.chunks.any(func(chunk: Dictionary) -> bool: return chunk.wild), "kesilen parçalar bacaklanır")
	var wild: Dictionary = foe.chunks.filter(func(chunk: Dictionary) -> bool: return chunk.wild)[0]
	wild.state = "run"
	for i in 2:
		foe.strike(wild.at, 0.0, 60.0, PI, 0.0, ["govde"])
	check(wild not in foe.chunks and foe.halves.size() == 1, "iki vuruş bacaklı parçayı geri yollar")
	check(hearts <= game.arena.hearts, "form arasında can gelir")
	# Rastgele kesikte alan korunur.
	foe = _fight()
	seed(11)
	var good := true
	for i in 60:
		var before := foe.body_share()
		var spot := foe.position + Vector2(randf_range(-110, 110), randf_range(-60, 60))
		var cut := foe.split(spot, spot + Vector2.from_angle(randf() * TAU) * 50.0)
		good = good and absf(cut.share + _share(foe, cut.keep) - before) < 0.02
		if i % 6 == 0:
			foe.new_window()
		else:
			foe.tear(cut, Vector2.UP)
	check(good, "altmış rastgele kesikte alan korunur")
	# Pencere düşerken kesilmiş boşluğun altı güvenlidir.
	for hole: bool in [true, false]:
		foe = _fight()
		me = game.player
		foe.position.x = 0.0
		if hole:
			foe.tilt = 0.0
			foe.tear(foe.split(foe.position + Vector2(36, -40), foe.position + Vector2(36, 40)), Vector2.UP)
			foe.chunks.clear()
		foe._enter(W3Boss.Move.SLAM)
		foe.clock = 1.0
		foe.position.x = 0.0
		me.position = Vector2(80, foe.ground())
		me.vel = Vector2.ZERO
		me.move = 0.0
		me.safe = 0.0
		var hits: int = foe.tally.hits
		for i in 90:
			foe.shots.clear()
			game.arena.prey.clear()
			game.tick(STEP)
			if foe._down:
				break
		check((foe.tally.hits == hits) == hole, "düşen pencere: %s" % ("boşluğun altı güvenli" if hole else "altında kalan ezilir"))
	# Robot sorusu
	foe = _fight(1)
	foe._enter(W3Boss.Move.ROBOT)
	foe.cuts = 0.0
	var right: Dictionary = foe.boxes.filter(func(item: Dictionary) -> bool: return item.pick == foe.asked)[0]
	foe.strike(right.at + Vector2(-30, 0), 0.0, 47.0, 0.9, 10.0, [])
	check(foe.move == W3Boss.Move.REST and foe.cuts >= 2.0 and foe.boxes.is_empty(), "doğru resim iki makas verir")
	# Kurallar
	foe = _fight()
	game.arena.set_rule("tekrar")
	foe.cuts = 5.0
	foe.shoot("ileri", Vector2(-150, foe.ground() - 20.0), 0.0, {"way": 1.0, "still": true})
	foe.slice(Vector2(-150, foe.ground() - 60.0), Vector2(-150, foe.ground()))
	check(foe._again.size() == 1, "TEKRAR kesiği bir daha indirir")
	game.arena.set_rule("kavga")
	foe.halves.clear()
	foe.shoot("ileri", Vector2(-150, foe.ground() - 70.0), 0.0, {"way": 1.0, "still": true})
	foe.shoot("cubuk", Vector2(-140, foe.ground() - 70.0), 0.0, {"still": true})
	foe.revolt()
	check(foe.shots.is_empty() and foe.halves.size() == 4, "KAVGA: çarpışan iki saldırı birbirini böler")
	game.arena.set_rule("buyume")
	var fat := foe.shoot("cerez", Vector2(-250, foe.ground() - 90.0), 0.0, {"fuse": 9.0})
	run(1.0)
	check(fat.size > 1.1, "BÜYÜME: uçan şey şişer")
	# Zayıf bıçakla dövüş uzamaz: can bıçakla aynı oranda düşer.
	var per: float = foe.max_hp / game.progress.damage()
	check(per <= W3Boss.HEALTH / W3Boss.BLADE + 0.5, "zayıf bıçakla da aynı uzunlukta: %.0f vuruş" % per)
	# Sözler: her formda, her durumda, boş satır yok.
	var words := true
	for page: Dictionary in W3BossSoz.LINES:
		for kind: String in ["basla", "saldiri", "kesildi", "vurdu", "takildi", "form"]:
			words = words and page.has(kind) and not (page[kind] as Array).is_empty()
	check(words and W3BossSoz.LINES.size() == 3, "üç formun da sözleri tam")
	var dice := RandomNumberGenerator.new()
	check(W3BossSoz.mangle("YENEMEZ", 0.0, dice) == "YENEMEZ" and W3BossSoz.mangle("YENEMEZ YENEMEZ", 1.0, dice).length() == 15, "harf karıştırma uzunluğu bozmaz")
	# Ders: çiz, doldur, başla.
	_open_boss()
	game.progress.seen.erase(W3Boss.SEEN)
	game.arena.start()
	foe = game.boss
	me = game.player
	run(1.5)
	var guide := foe.guide_line()
	check(foe.lesson == 1 and foe.can_aim() and foe.shots.size() == 3 and foe.slice(guide[0], guide[1]), "ders: üç düğme tek çizgide")
	check(foe.tally.cut == 3, "ders: çizgi üçünden de geçer")
	run(0.5)
	check(foe.lesson == 2 and foe.cuts < 0.01 and foe.banner() != "", "ders: makas doldur")
	foe.charge(1.0)
	run(4.0)
	check(foe.lesson == 0 and W3Boss.SEEN in game.progress.seen, "ders biter, bir daha açılmaz")
	run(12.0)


func _fight(page := 0) -> W3Boss:
	_open_boss()
	game.arena.reached = page + 1 if page > 0 else 0
	game.arena.start()
	game.arena.hearts = 99
	var foe := game.boss
	foe._enter(W3Boss.Move.REST)
	foe.clock = -5.0
	return foe


func _share(foe: W3Boss, list: Array) -> float:
	var typed: Array[Dictionary] = []
	typed.assign(list)
	return foe.share_of(typed)


