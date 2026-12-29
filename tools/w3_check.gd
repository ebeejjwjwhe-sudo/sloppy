extends Node
## World 3 denetimi (ekransız). Kendi APPDATA kopyasında çalışır (yolu "sloppy_sim" içermeli).
##   ... --headless res://tools/w3_check.tscn -- test            kurallar, odalar, kayıt, Boss
##   ... --headless res://tools/w3_check.tscn -- test 0/4        denetimlerin dörtte biri (parçalar aynı anda, ayrı APPDATA ile koşar)
##   ... --headless res://tools/w3_check.tscn -- test boss      yalnız adı böyle başlayan denetim (sonuna tohum yazılabilir)
##   ... --headless res://tools/w3_check.tscn -- denge [tohum]   bütün katları sırayla oynayan robot: kapıların, Boss'un dakikası. Tek katın dengesi: w3_kat_test

const STEP := 1.0 / 60.0
const Hat := preload("res://scripts/w3/kat/w3_bufe_hat.gd")
const Dolap := preload("res://scripts/w3/kat/w3_poligon_dolap.gd")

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
			# Her denetim aynı zarla başlar: tek başına da ötekilerin yanında da aynı sonucu verir.
			seed(int(args[2]) if args.size() > 2 else 7)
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
	run(0.4)
	check(not track.running, "sırada aradaki parkur varken de kapalı")
	game.progress.laps[8] = 1
	run(0.8)
	check(track.running, "sıradaki önceki bitince kapı açılır")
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


func _enter(at: int, a: float, v: float) -> W3TrackEk:
	var track := game.lanes[at] as W3TrackEk
	game.player.position = track.spot(-20.0, 0.0)
	game._find_room()
	track.begin()
	track._was = 50.0
	game.player.arrive(track.spot(a, v))
	game.player.move = 0.0
	return track


# Kovalayan, dönen ekran, dev olma, tuğla, cep kartı ve pasif ödüller.
func _test_ek() -> void:
	fresh(3)
	var p := game.player as W3PlayerEk
	var g := game.progress
	var track := _enter(9, 90.0, 0.0)
	var chase: Dictionary = track.chases[0]
	run(0.2)
	check(chase.on, "eşiği geçince kovalayan uyanır")
	var from: float = chase.at
	run(0.5)
	check(chase.at > from + 40.0, "kovalayan yürür")
	track.world_freeze = 1.0
	from = chase.at
	run(0.3)
	check(absf(chase.at - from) < 1.0, "zaman donunca kovalayan da durur")
	run(3.0)
	check(track.falls == 1 and track.along(p.position.x) < 60.0, "duranı yakalar, son noktaya atar")
	check(not chase.on and chase.at == chase.from, "yakalayınca yerine döner")
	track.begin()
	p.arrive(track.spot(600.0, 90.0))
	chase.on = true
	run(0.1)
	from = chase.at
	run(0.1)
	check(chase.at - from > 14.0, "çok geride kalan hızlanır")
	chase.at = chase.to - 1.0
	run(0.1)
	check(chase.done and not chase.on, "yolun sonunda biter")
	# Bekçinin ikinci kovalaması dönüş yolundadır: kayıt alınmadan eşiği geçmek onu uyandırmaz.
	track = _enter(12, 900.0, 250.0)
	chase = track.chases[1]
	run(0.05)
	check(not chase.on, "ikinci kovalayan kayıttan önce uyanmaz")
	track.stop = int(chase.stop)
	p.arrive(track.spot(900.0, 250.0))
	run(0.05)
	check(chase.on, "kaydı alınca uyanır")
	chase.at = 700.0
	p.arrive(track.spot(900.0, 250.0))
	from = track.falls
	run(0.05)
	check(track.falls == int(from) + 1, "arkasında kalan da yakalanır")

	track = _enter(11, 300.0, 40.0)
	run(0.8)
	check(p.flipped and p.grounded and absf(track.over(p.position.y) - 138.0) < 4.0, "dönen yerde tavana düşer: %.0f" % track.over(p.position.y))
	p.jump_pressed = true
	p.jump_held = true
	run(0.15)
	check(track.over(p.position.y) < 128.0, "tavanda zıplayan aşağı iner")
	p.arrive(track.spot(590.0, 40.0))
	run(0.5)
	check(not p.flipped and p.grounded and absf(track.over(p.position.y)) < 2.0, "dışarıda yer yine yerdir")

	track = _enter(13, 200.0, 0.0)
	check(track.solids(Rect2(track.spot(322.0, 60.0) - Vector2(4, 4), Vector2(8, 8))).size() == 1, "tuğla duvardır")
	track.hand.assign(["dev"])
	p.arrive(track.spot(250.0, 40.0))
	p.grounded = false
	p.stun = 0.0
	p.delete_pressed = true
	run(0.05)
	check(track.giant > 4.0 and track.hand.is_empty(), "BOYUT.DLL silinince dev olur")
	p.move = track.side
	run(1.0)
	p.move = 0.0
	check(track.bricks[0].gone and track.along(p.position.x) > 350.0, "dev tuğlayı deler")
	var spikes: Dictionary = track.movers.filter(func(item: Dictionary) -> bool: return item.kind == "x")[0]
	p.arrive(track.spot(620.0, 4.0))
	run(0.2)
	check(track.falls == 0 and spikes.get("gone", 0.0) > 0.0, "dev çarpıyı ezer")
	run(5.0)
	check(track.giant <= 0.0, "devlik biter")
	track.fail()
	check(not track.bricks[0].gone and spikes.get("gone", 0.0) == 0.0, "düşünce kırılanlar geri gelir")
	p.arrive(track.spot(620.0, 4.0))
	run(0.2)
	check(track.falls == 2, "küçükken çarpı düşürür")

	# Cep: ilk .dll 2. parkurdan gelir, tura cepte başlar, düşünce geri gelir, kayda yazılır.
	check(g.pocket_size() == 0 and g.pocket_ready().is_empty(), "cep başta yok")
	g.put_pocket("zipla")
	check(g.pocket.is_empty(), "kazanılmayan kart cebe girmez")
	g.laps[8] = 1
	g.put_pocket("zipla")
	track = _enter(0, 20.0, 0.0)
	check(track.pocket == (["zipla"] as Array[String]) and track.hand.is_empty(), "tur cepteki kartla başlar")
	p.arrive(track.spot(20.0, 30.0))
	p.grounded = false
	p.stun = 0.0
	p.delete_pressed = true
	run(0.05)
	check(track.pocket.is_empty() and p.vel.y < -200.0, "cepteki kart eski parkurda da silinir")
	track.fail()
	check(track.pocket.size() == 1, "düşünce cep geri dolar")
	g.laps[10] = 1
	g.put_pocket("roket")
	check(g.pocket == (["roket"] as Array[String]), "tek cepte yeni kart eskisini çıkarır")
	g.laps[15] = 1
	g.put_pocket("zipla")
	check(g.pocket.size() == 2 and g.pocket_size() == 2, "ÇİFT CEP iki kart taşır")
	var back := W3Progress.new()
	back.on_disk = false
	back.restore(g.state())
	check(back.pocket == g.pocket, "cep kayda yazılır")

	# Pasif ödüller
	g.laps[11] = 1
	track = _enter(0, 130.0, -60.0)
	p.grounded = false
	run(0.4)
	check(track.falls == 0 and not track.chance, "GÖRMEDİM SAY bir kez geri fırlatır")
	p.arrive(track.spot(130.0, -60.0))
	p.grounded = false
	run(0.6)
	check(track.falls == 1, "ikincisinde çukur çukurdur")
	g.laps[9] = 1
	track = _enter(0, 20.0, 0.0)
	var slow := p.swift()
	p.position = track.stops[0]
	run(0.1)
	check(track.rush > 0.0 and p.swift() > slow + 0.2, "PANİK AYAK kayıttan sonra hızlandırır")

	# Eski kayıt: bitirilmiş parkur, araya yenileri girse de açık kalır.
	fresh(3)
	for i in 6:
		game.progress.laps[i] = 1
	check(range(6).all(func(i: int) -> bool: return game.progress.track_open(i)), "eski kayıtta bitenler açık kalır")
	check(game.progress.track_open(8) and game.progress.track_open(13) and not game.progress.track_open(14), "araya giren yeni parkurlar açılır")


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
	check(game.progress.job_count("parkur", "yeni") == 1.0 and game.progress.job_count("parkur", "tur") == 1.0 and game.progress.job_count("parkur", "temiz") == 0.0, "tur fişe yazılır, düşülen tur temiz sayılmaz")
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
		# Gölün durumu ve soruları ikinci dosyadadır.
		if data.id == "gol":
			code += FileAccess.get_file_as_string("res://scripts/w3/kat/w3_gol_cizim.gd")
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
	check(W3Tracks.LIST.size() == 16 and W3Tracks.TEACH.size() == 16 and W3Progress.pists().size() == 16, "on altı parkur")
	var turns := W3Tracks.ORDER.duplicate()
	turns.sort()
	check(range(16).all(func(i: int) -> bool: return turns[i] == i), "sırada her parkur bir kez")
	for i in W3Tracks.LIST.size():
		var data := W3Tracks.data(i)
		check(data.times[0] > data.times[1] and W3Tracks.medal(i, data.times[1]) == 2 and W3Tracks.medal(i, 999.0) == 0, "madalya süreleri: " + data.name)
		check(W3Tracks.parts(i, "kayit").size() >= 2 and W3Tracks.parts(i, "son").size() == 1 and W3Tracks.parts(i, "altin").size() == 1, "kayıt noktası, bitiş, altın: " + data.name)
		check(data.need == "" if W3Tracks.before(i) < 0 else data.need == W3Tracks.data(W3Tracks.before(i)).gift, "gereken ödül sıradaki önceki parkurdan gelir: " + data.name)
		check(W3Tracks.MOVES.has(data.gift) and W3Lines.TALKS.has("hareket_" + data.gift) and data.look != "", "ödül, söz ve kılık: " + data.name)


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
	p.jobs["gol:gurk"] = 3.0
	p.jobs["gol:kat"] = 5.0
	p.dex["gol:" + str((W3Kats.fact("gol", "DEX") as Array)[0].id)] = 3
	p.levels["klasor"] = 1
	p.pups[0] = 3
	p.pastes["gol"] = "kavga"
	p.rekor["bufe"] = 4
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
	for broken: String in ["", "{", "[1,2]", "null", '{"v":2,"wallet":"x","opened":99,"steps":-5,"pastes":{"gol":"tekrar","maden":7},"levels":{"klasor":99},"boards":[1],"dex":7,"feats":{"gol":1e999},"jobs":{"gol:gurk":"x","gol:yok":4,"gol:kat":1e999},"found":[3,"gol+kavga"],"carried":12}',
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
	for at in W3Tracks.LIST.size():
		fresh(W3Progress.COINS)
		p = game.progress
		for i in p.laps.size():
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
	check(p.owed() == 0 and not p.buy_card(p.offer()[0]), "iş bitmeden kart alınmaz")
	p.opened = W3Progress.COINS
	p.picked = -1000
	var hand := p.offer().map(func(card: UpgradeData) -> String: return card.id)
	check(hand.size() == W3Progress.OFFER and p.offer().map(func(card: UpgradeData) -> String: return card.id) == hand, "masada üç kart, bakınca değişmez")
	var other: UpgradeData = W3Progress.cards().filter(func(card: UpgradeData) -> bool: return card.id not in hand)[0]
	check(not p.buy_card(other), "masada olmayan kart alınmaz")
	for turn in 400:
		if p.offer().is_empty():
			break
		p.buy_card(p.offer().pick_random())
	check(p.owed() == 0, "kart bitince hak sorulmaz")
	for card in W3Progress.cards():
		check(p.level_of(card.id) == card.max_level, "kart alınır: " + card.id)
	put(3, 220.0)
	game.player.attacking = true
	game.player.dash_pressed = true
	run(4.0)
	check(p.rule_choices() == 5, "RAM kartları: %d" % p.rule_choices())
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
	check(game.progress.rule_choices() == 3, "ödül: bir kural kartı daha")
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


## Gölün kendi kuralları: yutulma, yemek, geğirme, hat, çekiş, havada açma, huylar, olaylar, geliştirmeler.
func _lake(ups := {}, form := "", at := Vector2(320, 200), rule := "") -> W3Kat:
	fresh(4)
	seed(5)
	for up: String in ups:
		game.progress.boards["gol:" + up if not ":" in up else up] = ups[up]
	game.progress.form = form
	if not rule.is_empty():
		game.progress.pastes["gol"] = rule
	game.progress.recount()
	game.rooms[0].refresh_rules()
	game.enter_kat(game.rooms[0])
	var kat := game.kat
	kat._lesson = 9
	kat._cast()
	kat._enter_water()
	kat._fish.clear()
	kat._crumbs.clear()
	kat._me.at = at
	kat._me.vel = Vector2.ZERO
	kat._cam = at
	kat._wanted = 24
	kat._wanted_left = 1e9
	kat._line = 99.0
	for still: String in ["_event_next", "_fill_wait", "_crumb_wait", "_drone_wait", "_flip_wait"]:
		kat.set(still, 1e9)
	return kat


## Fareyi goal'a tutarak oynatır; goal boşsa olduğu yerde durur.
func _swim(kat: W3Kat, seconds: float, goal := Vector2.INF) -> void:
	for i in int(seconds * 60.0):
		kat.pad.aim = kat._to(goal if goal != Vector2.INF else kat._me.at)
		kat.tick(1.0 / 60.0)


## Katları doğrudan dizer: kinds içten dışa.
func _nest(kat: W3Kat, kinds: Array) -> void:
	kat._stack.clear()
	for kind: int in kinds:
		kat._stack.append({"kind": kind, "tier": int(kat.DEX[kind].tier), "q": 0, "size": 1.0, "worth": 10.0, "ghost": false, "gold": false})


## Havada bütün katları verilen yükseklikte açar, kazancı döndürür.
func _open_all(kat: W3Kat, high: float) -> float:
	var before := game.progress.earned[0]
	kat._me.at = Vector2(320, 0)
	kat._burst()
	kat._gull_wait = INF
	for n in 20:
		if kat._top < 0:
			break
		kat._air.at = Vector2(320, -high - kat._sky_half() * 0.35)
		kat._open_layer()
	return game.progress.earned[0] - before


func _test_lake() -> void:
	var here := Vector2(320, 200)
	# Ağızdan giren yutulur ve o balık olur; kuyruktan giren çarpar.
	var kat := _lake()
	var fish: Dictionary = kat._spawn(0, here + Vector2(60, 0))
	fish.face = -1.0
	_swim(kat, 2.0, here + Vector2(40, 0))
	check(kat._stack.size() == 1 and kat._stack[0].kind == 0 and kat._k() == 1 and not kat._fish.has(fish), "göl: ağza giren yutulur, o balık olur")
	check(game.progress.feat("gol") == 1.0 and game.progress.dex.has("gol:mp3"), "göl: yutuluş hedefe ve kataloğa sayılır")
	kat = _lake()
	fish = kat._spawn(13, here + Vector2(60, 0))
	fish.face = 1.0
	kat._stack.clear()
	check(not kat._can_swallow(fish), "göl: çok büyük olan çıplak kancayı fark etmez")
	# Boy kuralı: bir ya da iki boy büyük; aynı boy yalnız geğirince ya da kopyaysa.
	_nest(kat, [0, 4])
	var fits: Array[bool] = []
	for tier in [1, 2, 3, 4, 5]:
		fits.append(kat._can_swallow({"tier": tier, "ghost": false, "mark": false}))
	check(fits == [false, false, true, true, false], "göl: bir ya da iki boy büyük yutar %s" % [fits])
	kat._lured = 2.0
	check(kat._can_swallow({"tier": 2, "ghost": false, "mark": false}) and not kat._can_swallow({"tier": 1, "ghost": false, "mark": false}), "göl: kokuya gelen aynı boy da yutar")
	kat._lured = 0.0
	check(kat._can_swallow({"tier": 2, "ghost": true, "mark": false}), "göl: (1) kopyası aynı boydayken de yutar")
	while kat._stack.size() < kat.MOST_LAYERS:
		kat._stack.append(kat._stack[0].duplicate())
	check(not kat._can_swallow({"tier": 3, "ghost": false, "mark": false}), "göl: en çok %d kat" % kat.MOST_LAYERS)
	# Küçükler yenir, beş lokmada geğirilir, koku büyükleri çağırır.
	kat = _lake()
	_nest(kat, [0, 4, 8])
	for n in 5:
		kat._spawn(n % 4, here + Vector2(24 + n * 3, 0))
	kat._line = 5.0
	# Küçükler kaçar: en yakını kovalanır.
	for n in 60 * 6:
		if kat._fish.is_empty() or kat._lured > 0.0:
			break
		var near: Dictionary = kat._fish[0]
		for item: Dictionary in kat._fish:
			if item.at.distance_to(kat._me.at) < near.at.distance_to(kat._me.at):
				near = item
		_swim(kat, 0.017, near.at)
	check(kat._bites == 5 and kat._bag > 0.0 and kat._lured > 0.0 and kat._belly == 0 and kat._line > 5.0, "göl: beş lokma, GURK (%d %.1f)" % [kat._bites, kat._bag])
	check(kat._fish.size() >= 1 and int(kat._fish[0].tier) >= 3, "göl: kokuya büyük gelir")
	_swim(kat, 4.0)
	check(kat._stack.size() >= 4, "göl: kokuya gelen yutar (%d)" % kat._stack.size())
	# Derinlik misinaya bağlıdır.
	for level in 4:
		kat = _lake({"misina": level} if level > 0 else {}, "", Vector2(320, kat.ZONES[level] - 150.0))
		_nest(kat, [0])
		_swim(kat, 2.5, Vector2(320, 3000))
		check(kat._me.at.y <= kat.ZONES[level] and kat._me.at.y > kat.ZONES[level] - 30.0, "göl: misina %d derinlik %.0f" % [level, kat._me.at.y])
	# Her balığın sürüşü ayrıdır ama hepsi fareye varır.
	var tracks := {}
	for kind in 24:
		var way := str(kat.DEX[kind].way)
		if tracks.has(way):
			continue
		kat = _lake({"misina": 3}, "", here)
		_nest(kat, [kind])
		_swim(kat, 0.7, here + Vector2(300, 0))
		tracks[way] = kat._me.at
		_swim(kat, 2.6, here + Vector2(300, 0))
		check(kat._me.at.distance_to(here + Vector2(300, 0)) < 75.0, "göl: %s fareye varır (%.0f)" % [way, kat._me.at.distance_to(here + Vector2(300, 0))])
	var spread := {}
	for way: String in tracks:
		spread[(tracks[way] as Vector2).round()] = true
	check(tracks.size() == 8 and spread.size() == 8, "göl: sekiz ayrı sürüş (%d)" % spread.size())
	# Yutma huyları.
	kat = _lake()
	_nest(kat, [0])
	fish = kat._spawn(6, here + Vector2(120, 0))
	_swim(kat, 2.5)
	check(kat._stack.size() == 2, "göl: aç balık kendi gelir")
	kat = _lake()
	_nest(kat, [0])
	fish = kat._spawn(5, here + Vector2(90, 0))
	_swim(kat, 0.4, here + Vector2(400, 0))
	check(kat._stack.size() == 1 and fish.at.x > here.x + 92.0, "göl: ürkek balık hızlı gelenden kaçar")
	kat = _lake()
	fish = kat._spawn(3, here + Vector2(60, 0))
	_swim(kat, 1.0)
	check(fish.open < 0.1 and kat._stack.is_empty(), "göl: uyuyan yutmaz")
	_swim(kat, 1.6, here + Vector2(60, 0))
	check(fish.awake > 0.0 or not kat._stack.is_empty(), "göl: uyuyan dürtülünce uyanır")
	kat = _lake()
	_nest(kat, [0])
	fish = kat._spawn(7, here + Vector2(110, 0))
	var seen_open := false
	var seen_shut := false
	for n in 180:
		_swim(kat, 0.017)
		seen_open = seen_open or fish.open > 0.9
		seen_shut = seen_shut or fish.open < 0.1
	check(seen_open and seen_shut, "göl: kapan ağzını açıp kapar")
	kat = _lake()
	_nest(kat, [0])
	fish = kat._spawn(4, here + Vector2(80, 0))
	fish.cool = 0.0
	var jumped := false
	for n in 60:
		var was: Vector2 = fish.at
		_swim(kat, 0.017)
		jumped = jumped or was.distance_to(fish.at) > 30.0
	check(jumped, "göl: ışınlanan yanına ışınlanır")
	_lake_sky()
	_lake_board()
	_lake_rules()
	_lake_events()
	game.leave_kat()


func _lake_sky() -> void:
	# Kat sayısı ve suya yakınlık fiyatı büyütür.
	var kat := _lake()
	_nest(kat, [0])
	var one := _open_all(kat, 160.0)
	kat = _lake()
	_nest(kat, [0, 4, 8, 12])
	var four := _open_all(kat, 160.0)
	check(four > one * 6.0, "göl: dört kat tek balığın dört katından çok eder (%.1f %.1f)" % [four, one])
	kat = _lake()
	_nest(kat, [0, 4, 8, 12])
	var late := _open_all(kat, 10.0)
	check(late > four * 1.8, "göl: son anda x2 (%.1f %.1f)" % [late, four])
	check(kat._mode == kat.SKY and kat._top == -1, "göl: hepsi açıldı")
	kat.tick(1.0)
	kat.tick(0.02)
	check(kat._mode == kat.IDLE, "göl: sonra iskeleye dönülür")
	# Suya düşen yarı fiyat; HAVADA GÖL bir kez geri zıplatır.
	var splashed := {}
	for rule: String in ["", "yercekimsiz"]:
		kat = _lake({}, "", Vector2(320, 200), rule)
		_nest(kat, [0, 4, 8, 12])
		var before := game.progress.earned[0]
		kat._me.at = Vector2(320, 0)
		kat._burst()
		kat._gull_wait = INF
		var hops := 0
		var spent := 0.0
		var up_before := true
		while kat._mode == kat.SKY and spent < 12.0:
			kat.tick(1.0 / 60.0)
			spent += 1.0 / 60.0
			if kat._mode == kat.SKY and kat._top >= 0:
				var rising: bool = kat._air.vel.y < 0.0
				hops += int(rising and not up_before)
				up_before = rising
		splashed[rule] = [game.progress.earned[0] - before, hops]
	check(splashed[""][0] > 0.0 and splashed[""][0] < four * 0.7 and splashed[""][1] == 0, "göl: suya düşen ucuza gider %s" % [splashed[""]])
	check(splashed["yercekimsiz"][1] == 1, "göl: HAVADA GÖL bir kez zıplatır")
	# Hat koparsa dış yarısı kaçar; BALIK SENİ ÇEKSİN varsa önce elle tutunulur.
	kat = _lake()
	_nest(kat, [0, 4, 8, 12])
	kat._line = 0.01
	_swim(kat, 0.05)
	check(kat._mode == kat.REEL and kat._stack.size() == 2, "göl: hat kopunca dış yarısı kaçar (%d)" % kat._stack.size())
	kat = _lake({"binici": 1})
	_nest(kat, [0, 4, 8, 12])
	kat._line = 0.01
	_swim(kat, 0.05)
	check(kat._surf > 4.0 and kat._stack.size() == 4, "göl: elle tutunur")
	_swim(kat, 5.2)
	check(kat._mode == kat.REEL and kat._wet, "göl: tutunma biter, çekilir")
	# Çekerken yoldaki küçük yenir, büyük yutar.
	kat = _lake()
	_nest(kat, [0, 4])
	kat._spawn(1, Vector2(320, 120))
	var big: Dictionary = kat._spawn(8, Vector2(320, 70))
	kat._pull()
	for n in 90:
		if kat._mode != kat.REEL:
			break
		big.at = Vector2(320, 70)
		_swim(kat, 0.017, Vector2(320, 0))
	check(kat._mode == kat.SKY and kat._haul == 3 and kat._bites == 1, "göl: çekerken de yer ve yutulur (%d %d)" % [kat._haul, kat._bites])
	# Tıpa: göl boşalır, yenisi daha pahalıdır.
	kat = _lake({"misina": 3}, "", Vector2(320, 1500))
	_nest(kat, [0, 4, 8, 12, 15, 18, 21])
	_swim(kat, 1.5, kat.PLUG)
	check(kat._plug, "göl: büyük balık tıpayı ısırır")
	var lake: int = kat._lake
	kat._pull()
	for n in 60 * 14:
		kat.pad.aim = kat._to(Vector2(320, 0))
		kat.tick(1.0 / 60.0)
		if kat._mode == kat.SKY:
			break
	check(kat._mode == kat.SKY and kat._lake == lake + 1 and game.progress.dex.has("gol:tipa") and not kat._plug, "göl: tıpa çekilince yeni göl gelir")
	# Martı kapar, tıklayınca bırakır.
	kat = _lake()
	_nest(kat, [0, 4, 8, 12])
	kat._me.at = Vector2(320, 0)
	kat._burst()
	kat._gull = {"at": kat._air.at, "has": false}
	kat.tick(1.0 / 60.0)
	check(bool(kat._gull.get("has", false)), "göl: martı kapar")
	kat.pad.aim = kat._to(kat._gull.at)
	kat.pad.tap = true
	kat.tick(1.0 / 60.0)
	check(kat._gull.is_empty() and kat._top == 3, "göl: martıya tıklayınca bırakır")
	# Fare ile göl aynı yeri gösterir, ters gölde de.
	for turned: bool in [false, true]:
		kat._turned = turned
		kat._zoom = 0.7
		check(kat._from(kat._to(Vector2(123, 456))).distance_to(Vector2(123, 456)) < 0.01, "göl: fare doğru yeri gösterir %s" % turned)


func _lake_board() -> void:
	var here := Vector2(320, 200)
	var kat := _lake({"canliyem": 1})
	check(kat._stack.size() == 1, "göl: YEM OLARAK BALIK balık olarak başlatır")
	check(_lake({"olta": 5})._line_most() > _lake()._line_most() * 1.4, "göl: KARBON MİSİNA hattı uzatır")
	kat = _lake({"oltaci": 1})
	kat._gulp(kat._spawn(0, here))
	_swim(kat, 0.5)
	check(kat._bag > 0.0 and game.progress.feat("gol") == 2.0, "göl: minik oltacı da tutar")
	kat = _lake({"ters": 1})
	kat._flip_wait = 0.01
	_swim(kat, 0.05)
	check(kat._turned, "göl: ters döner")
	var plain: Dictionary = {"kind": 0, "tier": 1, "ghost": false, "mark": false, "grow": 1.0}
	seed(9)
	var twice: float = kat._layer(plain).worth
	kat._turned = false
	seed(9)
	check(is_equal_approx(twice, 2.0 * kat._layer(plain).worth), "göl: tersken iki kat")
	for both: bool in [false, true]:
		kat = _lake({"dinamit": 1, "misina": 1} if both else {"dinamit": 1})
		_nest(kat, [0, 4, 8])
		for n in 4:
			kat._spawn(n, here + Vector2(-40 + n * 25, 30))
		kat.pad.alt = true
		_swim(kat, 1.0)
		check(kat._bites == 4 and kat._boom_wait > 5.0, "göl: CTRL+A çevredekileri yutturur (%d)" % kat._bites)
		kat = _lake({"dinamit": 1})
		_nest(kat, [0, 4, 8])
		kat.pad.alt = true
		_swim(kat, 0.02)
		check(kat._boom_wait < 1.0, "göl: seçecek küçük yoksa CTRL+A hakkı yanmaz")
	var bags: Array[float] = []
	for ring in 2:
		kat = _lake({"ring": ring} if ring > 0 else {})
		_nest(kat, [0, 4, 8])
		for n in 3:
			kat._eat(kat._spawn(0, here))
		bags.append(kat._bag)
	check(is_equal_approx(bags[1], bags[0] * 5.0 / 3.0), "göl: ringde her üçüncü lokma üç kat (%.2f %.2f)" % [bags[0], bags[1]])
	# Kombolar ve Baki biçimleri.
	kat = _lake({"oltaci": 1, "canliyem": 1})
	var plain_kat := _lake()
	check(plain_kat._chain(5) > 1.5, "göl: beş kat primi")
	kat = _lake({"oltaci": 1, "canliyem": 1})
	check(kat.combo("matruska") and kat._chain(5) > 1.0 + 0.15 * 4.0 * 1.4, "göl: MATRUŞKA OLTA primi büyütür")
	var mouths: Array[float] = []
	for level in 2:
		kat = _lake({"yesil": 6} if level > 0 else {})
		mouths.append(kat._bite_size(kat._spawn(4, here)))
	check(mouths[1] > mouths[0] * 1.3, "göl: BALLI KANCA ağzın kapma payını büyütür (%.1f %.1f)" % [mouths[0], mouths[1]])
	kat = _lake({"fiyat": 1, "bufe:ocak": 1})
	_nest(kat, [0, 0, 0, 0])
	var same: float = kat._chain(4)
	_nest(kat, [0, 4, 8, 12])
	check(kat.combo("tava") and kat._chain(4) > same * 1.05, "göl: BALIK TAVA ayrı türlerin primini büyütür (%.2f %.2f)" % [same, kat._chain(4)])
	kat = _lake({"kova": 1}, "istif")
	check(kat._belly_most() == 10, "göl: istif midesi on lokma")
	kat = _lake({"yem": 1}, "uyku")
	_nest(kat, [0])
	kat._spawn(7, here + Vector2(150, 40))
	var from: Vector2 = kat._me.at
	kat.pad.aim = Vector2(320, 180)
	for n in 120:
		kat.tick(1.0 / 60.0)
	check(kat._me.at.distance_to(from) > 40.0 or kat._stack.size() > 1, "göl: uykuda kendi yüzer")
	kat = _lake({"olta": 1}, "hinc")
	_nest(kat, [0, 4, 8, 12])
	kat._line = 0.01
	_swim(kat, 0.05)
	check(kat._fish.filter(func(item: Dictionary) -> bool: return item.mark).size() == 2, "göl: kaçan kızgın döner")
	var opens: Array[float] = []
	for form: String in ["", "kibir"]:
		kat = _lake({"seri": 1}, form)
		_nest(kat, [0, 4])
		opens.append(_open_all(kat, 10.0) / (game.progress.unit(0) * game.progress.global_gain()))
	check(opens[1] > opens[0] * 1.8, "göl: kibir son anda iki kat (%.1f %.1f)" % [opens[0], opens[1]])


func _lake_rules() -> void:
	var here := Vector2(320, 200)
	for rule: String in ["tekrar", "yuvarla", "bulasma", "buyume", "kavga", "miknatis"]:
		var good := false
		for n in 12:
			var kat := _lake({}, "", here, rule)
			seed(n)
			match rule:
				"tekrar":
					kat._gulp(kat._spawn(0, here))
					_swim(kat, 0.4)
					good = not kat._fish.is_empty() and kat._fish[0].ghost
				"yuvarla":
					kat._gulp(kat._spawn(0, here))
					_swim(kat, 0.4)
					good = kat._me.roll > 0.5
				"bulasma":
					_nest(kat, [0, 4])
					for k in 3:
						kat._spawn(0, here + Vector2(140 + k * 10, 60))
					kat._gulp(kat._spawn(8, here))
					_swim(kat, 1.4)
					good = kat._bites == 3
				"buyume":
					var fish: Dictionary = kat._spawn(8, here + Vector2(260, 60))
					_swim(kat, 2.0)
					good = fish.grow > 1.04
				"kavga":
					kat._spawn(8, here + Vector2(200, 0))
					kat._spawn(9, here + Vector2(215, 0))
					_swim(kat, 1.6)
					good = kat._fish.size() == 1 and kat._fish[0].mark
				"miknatis":
					_nest(kat, [0, 4, 8])
					kat._spawn(1, here + Vector2(150, 0))
					_swim(kat, 2.5)
					good = kat._bites == 1
			if good:
				break
		check(good, "göl kuralı işler: " + rule)


func _lake_events() -> void:
	# Bütün olaylar robotla sonuna kadar oynanır; hepsi biter, kimse suda takılı kalmaz.
	for event: Dictionary in W3Kats.fact("gol", "EVENTS"):
		var kat := _lake({"misina": 2, "olta": 4})
		_nest(kat, [0, 4, 8])
		kat._fill_wait = 0.0
		kat._crumb_wait = 0.0
		kat._start_event(event)
		var busy := 0
		var was: int = kat._bites
		for n in 60 * 16:
			kat._line = 30.0
			kat._bot_line = 0.0
			kat.bot(1.0 / 60.0)
			kat.pad.tap = kat.pad.tap and kat._mode != kat.DIVE
			kat.tick(1.0 / 60.0)
			busy += int(kat._is(event.id))
		check(busy > 30 and not kat._is(event.id), "göl olayı başlar ve biter: %s (%.1f sn)" % [event.id, busy / 60.0])
		check(kat._bites > was or kat._stack.size() > 3, "göl olayı sürerken oynanır: " + str(event.id))
	# Olayların kendi sonuçları.
	var here := Vector2(320, 200)
	var kat := _lake()
	_nest(kat, [0])
	kat._event = W3Kats.fact("gol", "EVENTS")[4]
	kat._event_left = 12.0
	kat._gulp(kat._spawn(4, here))
	_swim(kat, 0.6)
	check(kat._mode == kat.STUCK, "göl: boğazda kalınır")
	for n in 6:
		kat.pad.tap = true
		kat.tick(1.0 / 60.0)
	check(kat._mode == kat.DIVE and kat._stack.size() == 2, "göl: ittirince geçer")
	kat = _lake()
	_nest(kat, [0, 4])
	kat._enter_belly(kat._spawn(23, here))
	for n in 60 * 9:
		kat.bot(1.0 / 60.0)
		kat.tick(1.0 / 60.0)
		if kat._mode == kat.DIVE:
			break
	check(kat._mode == kat.DIVE and kat._bag > 1.0, "göl: devin midesinden toplanıp çıkılır (%.1f)" % kat._bag)
	kat = _lake()
	_nest(kat, [0, 4, 8, 12])
	kat._foes.append({"what": "karantina", "at": here, "vel": Vector2.ZERO, "phase": 0.0, "has": false, "left": 5.0})
	_swim(kat, 0.05)
	check(kat._stack.size() == 3, "göl: karantina bir kat alır")
	_nest(kat, [0, 4, 8, 12, 15, 18, 21])
	kat._foes.append({"what": "karantina", "at": kat._me.at, "vel": Vector2.ZERO, "phase": 0.0, "has": false, "left": 5.0})
	_swim(kat, 0.05)
	check(kat._stack.size() == 7 and kat._foes.is_empty(), "göl: büyüksen karantinayı da yersin")
	# Ders: yeni oyuncu robotla dersi bitirir, sonra göl dolar.
	fresh(4)
	seed(5)
	game.enter_kat(game.rooms[0])
	kat = game.kat
	check(kat._lesson == 0, "göl: ilk girişte ders var")
	for i in 60 * 90:
		kat.bot(1.0 / 60.0)
		kat.tick(1.0 / 60.0)
		if kat._lesson >= 9:
			break
	check(kat._lesson == 9 and "gol_ders" in game.progress.seen, "göl: ders oynayarak biter")
	for item: Dictionary in W3Kats.fact("gol", "DEX"):
		var cell := W3Art.cell(item.sheet, int(item.frame))
		check(W3Art.texture(item.sheet) != null and cell.end.x <= W3Art.texture(item.sheet).get_width(), "göl balığının resmi var: " + str(item.id))
	var code := FileAccess.get_file_as_string("res://scripts/w3/kat/w3_kat_gol.gd")
	var finder := RegEx.create_from_string("play\\(\"([a-z_0-9]+)\"")
	for found in finder.search_all(code):
		check(ResourceLoader.exists("res://assets/audio/sfx/w3_%s.wav" % found.get_string(1)), "göl sesi var: " + found.get_string(1))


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
		for key: String in ["NAME", "HOW", "COUNT", "JOBS", "BOARD", "DEX", "RULES", "COMBOS", "BAKI", "ICON"]:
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
	check(game.prompt.get("id", "") == "block" and p.steps == 0, "iş bitmeden basamak yok: %s" % game.prompt.get("id", ""))
	var list := W3Progress.job_list("gol")
	game.work("gol", list[0].id, 99.0)
	run(1.0)
	check(game.prompt.get("id", "") == "step" and p.steps == 0, "iş bitince basamak kartı çıkar, kendiliğinden dizilmez")
	var purse := p.wallet[0]
	game.use()
	check(p.steps == 1 and p.wallet[0] == purse, "[E] basamağı bedava dizer")
	run(1.0)
	check(game.prompt.get("id", "") == "block" and p.dig_block() == 0, "basamak bitince kart sıradaki işi ister")


# Geçiş fişi: her katta yedi iş, beşi yolu açar, yedisi yavru verir.
func _test_sheet() -> void:
	var font: Font = preload("res://assets/fonts/sloppy_kalin.ttf")
	var thin: Font = preload("res://assets/fonts/sloppy.ttf")
	fresh(1)
	var p := game.progress
	var heard := []
	game.happened.connect(func(event: StringName, detail: Dictionary) -> void:
		if event in [&"job", &"cleared", &"full_sheet"]:
			heard.append(event))
	for at in W3Progress.rooms().size():
		var id := W3Progress.rooms()[at].id
		var list := W3Progress.job_list(id)
		# İş, katın kendi dosyasında ya da yardımcılarından birinde sayılır.
		var code := FileAccess.get_file_as_string("res://scripts/w3/w3_game.gd")
		for file: String in DirAccess.get_files_at("res://scripts/w3/kat"):
			if file.ends_with(".gd") and (file == "w3_kat_%s.gd" % id or file.begins_with("w3_%s_" % id)):
				code += FileAccess.get_file_as_string("res://scripts/w3/kat/" + file)
		# Katalogdaki yazı: resim 40, başlık 32 piksel, kalan yer nasıl oynanır + yedi iş + kazanç satırı.
		var tall := 0.0
		for words: String in W3Kats.fact(id, "HOW"):
			tall += thin.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, 218, 9).y
		for item: Dictionary in list:
			tall += thin.get_multiline_string_size("+ %s %d/%d" % [item.text, item.need, item.need], HORIZONTAL_ALIGNMENT_LEFT, 218, 9).y
		check(tall <= W3KatalogUI.SIDE.size.y - 76.0, "%s: katalogda yedi iş de görünür (%d)" % [id, tall])
		check(list.size() == 7 and W3Progress.leg_steps(at) == (0 if at == W3Progress.COINS - 1 else W3Progress.NEED), id + ": yedi iş, beş basamak")
		for i in list.size():
			var item: Dictionary = list[i]
			check(item.id == "mesai" or ["job(\"%s\"" % item.id, "job_kind(\"%s\"" % item.id, "work(\"%s\", \"%s\"" % [id, item.id]].any(func(call_text: String) -> bool: return code.contains(call_text)), "%s: %s işi sayılıyor" % [id, item.id])
			check(font.get_string_size("%s %d/%d" % [item.text, item.need, item.need], HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x < 214.0 and thin.get_string_size(item.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x < 118.0, "%s: %s şeride ve fişe sığar" % [id, item.id])
			check(p.jobs_done(at) == i and p.cleared(at) == (i >= W3Progress.NEED), "%s: %d iş" % [id, i])
			var purse := p.wallet[at]
			var pups := p.pups[at]
			game.work(id, item.id, float(item.need) * 0.5)
			check(not p.job_done(id, item) or float(item.need) <= 1.0, "%s:%s yarım iş bitmez" % [id, item.id])
			game.work(id, item.id, float(item.need))
			check(p.job_done(id, item) and p.wallet[at] == purse + W3Progress.job_prize(at), "%s:%s biter, bir kez para verir" % [id, item.id])
			game.work(id, item.id, 50.0)
			check(p.wallet[at] == purse + W3Progress.job_prize(at) and p.job_count(id, item.id) == float(item.need), "%s:%s biten iş yine ödemez" % [id, item.id])
			check(p.pups[at] == pups + int(i == 6), "%s:%s yavru yalnız yedinci işte" % [id, item.id])
	check(heard.count(&"cleared") == W3Progress.COINS and heard.count(&"full_sheet") == W3Progress.COINS, "her fiş bir kez açılır, bir kez biter")
	# "En iyi" sayaçlar toplanmaz.
	p.jobs.clear()
	game.work("gol", "kat", 3.0)
	game.work("gol", "kat", 2.0)
	check(p.job_count("gol", "kat") == 3.0, "en iyi sayı yazılır, toplanmaz")
	# İş kadar basamak, sonra kapı.
	p.jobs.clear()
	p.steps = 0
	p.wallet[0] = 0.0
	for i in W3Progress.NEED:
		game.work("gol", W3Progress.job_list("gol")[i].id, 99.0)
		check(p.spare_steps() == 1 and p.lay_step() and not p.lay_step(), "%d. iş tek basamak verir" % (i + 1))
	check(p.steps == W3Progress.steps_above(1) and p.dig_block() < 0, "beş iş sahanlığa indirir")
	check(p.wallet[0] < p.door_cost(), "işlerin parası kapıya tek başına yetmez")
	var full := p.door_cost()
	p.levels["kacak"] = 5
	p.recount()
	check(p.door_cost() < full, "Kaçak İşçilik kapıyı ucuzlatır")
	# Fişten önceki kayıt: geçilen kat geçilmiştir, dizilen basamak durur.
	for old: Dictionary in [{"opened": 3, "steps": 12, "feats": {"gol": 125, "parkur": 4, "poligon": 90}, "done": [5, 5, 2]}, {"opened": 1, "steps": 0, "feats": {"gol": 130}, "done": [5, 0, 0]}, {"opened": 1, "steps": 0, "feats": {"gol": 40}, "done": [0, 0, 0]}]:
		var back := W3Progress.new()
		back.on_disk = false
		back.restore({"v": 2, "opened": old.opened, "steps": old.steps, "feats": old.feats})
		check(range(3).all(func(i: int) -> bool: return back.jobs_done(i) == old.done[i]) and back.steps == old.steps, "eski kayıt fişe çevrilir: %s" % [old.done])
	var deep := W3Progress.new()
	deep.on_disk = false
	deep.restore({"v": 2, "opened": 6, "steps": 28, "hatch_open": true, "boss_wins": 1, "feats": {"kuzu": 1400}})
	check(deep.jobs_done(4) == 5 and deep.steps == 28 and deep.jobs_done(5) == 3 and deep.dig_block() == 5, "ikinci kuyudaki eski kayıt da sürer")


func _test_cosku() -> void:
	var thin: Font = preload("res://assets/fonts/sloppy.ttf")
	var bold: Font = preload("res://assets/fonts/sloppy_kalin.ttf")
	for at in W3Progress.COINS:
		var id := W3Progress.rooms()[at].id
		var fact: Dictionary = W3Kats.fact(id, "WILD")
		check(bold.get_string_size("%s   x2 PARA   24" % fact.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x < 310.0 and bold.get_string_size(str(fact.get("wait", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x < 310.0, id + ": coşku yazısı şeride sığar")
		if at < W3Progress.COINS - 1:
			fresh(W3Progress.COINS)
			var peek: Dictionary = game.cosku.peek(at)
			check(W3Art.FRAMES.has(peek.sheet) and int(peek.frame) + int(peek.frames) <= int(W3Art.FRAMES[peek.sheet]), id + ": alttan uzanan resim var")
			check(thin.get_multiline_string_size(peek.line, HORIZONTAL_ALIGNMENT_LEFT, 190, 12).y < 70.0, id + ": laf balona sığar")
		if id == "parkur":
			continue
		fresh(W3Progress.COINS)
		var p := game.progress
		p.hatch_open = true
		p.boss_wins = 1
		var told := {"wild": 0, "wild_end": 0, "knocked_out": 0}
		game.happened.connect(func(event: StringName, _detail: Dictionary) -> void:
			if told.has(str(event)):
				told[str(event)] += 1)
		game.enter_kat(game.rooms[at])
		for i in 600:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
		check(told.wild == 0 and not p.wild_due(at), id + ": fiş dolmadan coşmaz")
		for item: Dictionary in W3Progress.job_list(id).slice(0, W3Progress.NEED):
			game.work(id, item.id, 9999.0)
		check(p.wild_due(at) and p.cleared(at), id + ": beşinci iş coşkuyu hazırlar, yol da açıktır")
		var left := 60 * 150
		while told.wild == 0 and left > 0:
			left -= 1
			game.kat.bot(STEP)
			game.tick_kat(STEP)
		check(told.wild == 1, id + ": kat coşar")
		told.knocked_out = 0
		var purse := p.wallet[at]
		var one := game.earn(at, 1.0)
		check(is_equal_approx(one, 2.0 * p.unit(at)), id + ": coşkuda para iki kat")
		var worst := 0
		while told.wild_end == 0 and left > 0:
			left -= 1
			game.kat.bot(STEP)
			var before := Time.get_ticks_usec()
			game.tick_kat(STEP)
			worst = maxi(worst, Time.get_ticks_usec() - before)
		check(told.wild_end == 1 and told.knocked_out == 0, id + ": coşku biter, oyuncu yere serilmez")
		check(id in p.wild and not p.wild_due(at) and p.wallet[at] > purse, id + ": bir kez görülür, para bırakır")
		check(is_equal_approx(game.earn(at, 1.0), p.unit(at)), id + ": sonra para eski haline döner")
		for i in 300:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
		check(told.wild == 1, id + ": ikinci kez coşmaz")
		game.leave_kat()
	# Yarıda çıkan: az gördüyse baştan, çoğunu gördüyse bitmiş.
	for beats: int in [2, 5]:
		fresh(W3Progress.COINS)
		for item: Dictionary in W3Progress.job_list("bufe").slice(0, W3Progress.NEED):
			game.work("bufe", item.id, 9999.0)
		game.enter_kat(game.rooms[6])
		while game.cosku._count < beats:
			game.tick_kat(STEP)
		game.leave_kat()
		check(game.progress.wild_due(6) == (beats < 4) and game.cosku.left <= 0.0, "yarıda çıkınca: %d dalga" % beats)
	# Parkur: coşku koşuda yaşanır.
	fresh(W3Progress.COINS)
	for item: Dictionary in W3Progress.job_list("parkur").slice(0, W3Progress.NEED):
		game.work("parkur", item.id, 9999.0)
	game.enter_lane(0)
	var coins := game.progress.wallet[W3Progress.PARKUR]
	var most := 0
	for i in 60 * int(game.cosku.TIME + 3.0):
		game.tick(STEP)
		most = maxi(most, game.cilgin.rain.size())
	check("parkur" in game.progress.wild and most > 20 and game.progress.wallet[W3Progress.PARKUR] > coins, "parkurda gökten para yağar, durana da değer (%d)" % most)
	check(game.cilgin.rain.is_empty(), "yağmur coşkuyla biter")
	# Kayıt.
	var back := W3Progress.new()
	back.on_disk = false
	back.restore(JSON.parse_string(JSON.stringify(game.progress.state())))
	check("parkur" in back.wild and not back.wild_due(W3Progress.PARKUR), "coşku kaydedilir")
	back.restore({"v": 2, "opened": 2, "feats": {"gol": 130}, "wild": ["yok", 3, "gol", "gol"]})
	check(back.wild == (["gol"] as Array[String]), "bozuk coşku kaydı temizlenir")
	back.restore({"v": 2, "opened": 2, "feats": {"gol": 130}})
	check(back.wild_due(0), "eski kayıtta geçilen kat da bir kez coşar")


## Coşkunun ortak yüzü: yaratıklar, KAOS basamakları, tertemiz bitiş.
func _test_kaos() -> void:
	for kin: String in W3Kaos.KIN:
		var look: Dictionary = W3Kaos.KIN[kin]
		check(int(look.first) + int(look.frames) <= int(W3Art.FRAMES[look.sheet]) and int(look.dead) < int(W3Art.FRAMES[look.sheet]), kin + ": resmi var")
		check(W3Audio.DB.has(look.cry), kin + ": sesi var")
	for data in W3Progress.rooms():
		var fact: Dictionary = W3Kaos.KATS[data.id]
		check(W3Kaos.KIN.has(fact.dev) and fact.waves.all(func(wave: String) -> bool: return W3Kaos.WAVES.has(wave)), data.id + ": dalgaları var")
	# Fare gezdiren hızlı, duran yavaş tırmanır; ikisi de sona varır.
	for sweeps: bool in [true, false]:
		fresh(W3Progress.COINS)
		for item: Dictionary in W3Progress.job_list("bufe").slice(0, W3Progress.NEED):
			game.work("bufe", item.id, 9999.0)
		game.enter_kat(game.rooms[6])
		var most := 0
		var early := 0
		var top := 0
		for i in 60 * 36:
			game.kat.pad.aim = Vector2(320.0 + sin(i * 0.09) * 280.0, 180.0 + sin(i * 0.053) * 140.0) if sweeps else Vector2(-900, -900)
			game.tick_kat(STEP)
			most = maxi(most, game.kaos.mob.size())
			top = maxi(top, game.kaos.rank)
			if game.cosku.left > 24.0 and game.cosku.left < 24.1:
				early = game.kaos.rank
		check(top == 4 and most > 15 and most <= W3Kaos.MOST, "kaos sona varır (%d yaratık)" % most)
		check(early >= 2 if sweeps else early == 1, "patlatan daha çabuk çıldırtır: %d" % early)
		check(game.kaos.caught > 40 if sweeps else game.kaos.caught == 0, "fare değince patlar: %d" % game.kaos.caught)
		check(game.kaos.mob.is_empty() and game.kaos.pace() == 1.0 and "bufe" in game.progress.wild, "coşku bitince ekran temizlenir")


## F2 paneli: her kata, olaya ve Boss formuna gider; kayıt aynen geri gelir.
func _test_dene() -> void:
	fresh(2)
	var p := game.progress
	p.wallet[0] = 77.0
	p.boards["gol:olta"] = 3
	# Bir kez kayıttan okunmuş hali: eksik alanlar dolmuş olsun.
	p.restore(JSON.parse_string(JSON.stringify(p.state())))
	var before := JSON.stringify(p.state())
	var panel: Node = load("res://scripts/w3/w3_dene_ui.gd").new()
	panel.game = game
	game.add_child(panel)
	for i in panel.NEWS.size():
		var item: Dictionary = panel.NEWS[i]
		check(item.kat == "boss" or panel.is_deep(item.kat) or W3Progress.room_index(item.kat) >= 0, item.title + ": yeri var")
		panel._new = i
		panel._sync()
		check(panel._news_text.get_line_count() <= 2, item.title + ": yazısı panele sığar")
		if not W3Vardiya.has(item.kat) or not (item.run in ["oyna", "vardiya"] or str(item.run).begins_with("is:")):
			continue
		panel.run(item.kat, item.run)
		var v := game.vardiya
		if str(item.run).begins_with("is:"):
			check(v.chain and v.phase == "tur" and v.goal.job == str(item.run).trim_prefix("is:"), item.title + ": F2 doğru işten başlar")
		else:
			check(v.phase == "bekle" and v.chain == (item.run == "oyna"), item.title + ": F2 doğru yerden başlar")
	for data in W3Progress.rooms():
		panel.run(data.id, "oyna")
		check(game.kat != null and game.kat.id == data.id and (game.kat.wild_ready() or data.id in ["gol", "maden", "kuzu"]), data.id + ": doğrudan açılır")
		panel.run(data.id, "cildir")
		for i in 60 * 6:
			if game.kat != null:
				game.tick_kat(STEP)
			else:
				game.tick(STEP)
		check(game.cosku.left > 0.0 and game.kaos.caught + game.kaos.mob.size() > 0, data.id + ": hemen çıldırır")
		panel.run(data.id, "son")
		for i in 60 * 14:
			if game.kat != null:
				game.tick_kat(STEP)
			else:
				game.tick(STEP)
			# Kuzuda kart seçimi saati durdurur: robot seçer.
			if data.id == "kuzu":
				game.kat.wild_skip()
			panel._process(STEP)
		check(data.id in game.progress.wild, data.id + ": sonuna atlar")
		var events: Array = panel.events_of(data.id)
		check(events.size() > 0 and events.size() <= panel.EVENT_SLOTS, data.id + ": olayları panele sığar")
		for item: Dictionary in events:
			panel.run(data.id, "olay:" + str(item.id))
			if data.id == "parkur":
				check(game.lane != null and game.lane.index == int(item.id), "parkur açılır: " + item.name)
				continue
			for i in 60 * 4:
				if panel._due.is_empty():
					break
				game.tick_kat(STEP)
				panel._process(STEP)
			var now: Variant = game.kat.get("_event") if data.id not in ["poligon", "kuzu"] else {"id": game.kat.call("_event_id")}
			check(now.get("id", "") == item.id, "%s: olay başlar: %s" % [data.id, item.name])
	check(panel._rows.slice(0, 5).all(func(row: Array) -> bool: return "BOSS" in row[0].text and row[0].visible), "beş Boss ilk sayfanın başında")
	for i in W3Progress.DEEP.size():
		var spot: Dictionary = W3Progress.DEEP[i]
		var trial := W3Progress.new()
		trial.on_disk = false
		trial.opened = W3Progress.COINS
		check(trial.boss_waiting(spot.room) == "", spot.id + ": fiş bitmeden tabela yok")
		for item: Dictionary in W3Progress.job_list(W3Progress.rooms()[spot.room].id):
			trial.jobs[W3Progress.rooms()[spot.room].id + ":" + str(item.id)] = float(item.need)
		check(trial.boss_waiting(spot.room) == spot.id, spot.id + ": fiş bitince tabela asılır")
		trial.deep_wins[spot.id] = 1
		check(trial.boss_waiting(spot.room) == "" and trial.deep_in(spot.room) == spot.id, spot.id + ": yenilince tabela iner, Boss kalır")
	for form in 3:
		panel.run("boss", "form:%d" % form)
		check(game.boss != null and game.boss.page == form, "Boss form %d doğrudan açılır" % (form + 1))
		for i in 120:
			game.tick(STEP)
	for row in W3Progress.DEEP:
		for form in 3:
			panel.run(row.id, "form:%d" % form)
			check(game.kat is W3KatBoss and game.kat.page == form, "%s form %d doğrudan açılır" % [row.id, form + 1])
		var list: Array = panel.events_of(row.id)
		check(list.size() <= panel.EVENT_SLOTS * 2, row.id + ": saldırıları panelin iki sayfasına sığar")
		for item: Dictionary in list:
			panel.run(row.id, item.run)
			for i in 40:
				game.tick_kat(STEP)
			check(game.kat is W3KatBoss, "%s F2: %s" % [row.id, item.name])
		var extra: Dictionary = panel.DEEP_EXTRA[row.id]
		for key: String in extra:
			panel.run(row.id, "saldiri:" + key)
			check(game.kat.seen.has(key) or key == "snap", "%s F2: %s gerçekten başlar" % [row.id, extra[key]])
		panel.run(row.id, "ders")
		check(game.kat.lesson == 1, row.id + ": F2 dersi baştan açar")
	panel.restore()
	check(JSON.stringify(p.state()) == before and game.boss == null and game.kat == null and game.lane == null and not panel.trying(), "kayıt aynen geri gelir")
	run(1.0)
	check(game.player.grounded, "oyuncu masaüstüne döner")


## Kuzu pazarlığı: yalnız seviye atlayınca, şansla; bonus kartta gelmez, yenileme zarı yeniden atmaz, gecede aynısı iki kez olmaz.
func _kuzu_deals(kat: W3Kat) -> void:
	game.progress.boards["kuzu:pazarlik"] = 1
	var has := func() -> bool: return kat.hand.any(func(card: Dictionary) -> bool: return card.what == "deal")
	seed(11)
	kat.hand.clear()
	kat.deals.clear()
	kat.chances = 0
	for i in 200:
		kat.hand.clear()
		kat.picks = 1
		kat._deal()
		if has.call():
			check(false, "bonus kartta pazarlık gelmez")
			break
	var many := 0
	for i in 600:
		kat.hand.clear()
		kat.picks = 1
		kat.chances = 1
		kat._deal()
		many += int(has.call())
	check(many > 80 and many < 190, "pazarlık şansa bağlı: 600 seviyede %d" % many)
	while not has.call():
		kat.hand.clear()
		kat.picks = 1
		kat.chances = 1
		kat._deal()
	var held: String = kat.hand[-1].id
	kat.rolls = 1
	kat.hand_age = 1.0
	kat.pad.fill = true
	kat._step_hand(STEP)
	kat.pad.settle()
	check(has.call() and kat.hand[-1].id == held, "yenileme aynı pazarlığı tutar")
	kat.picks = 0
	kat.chances = 5
	kat._take({"what": "deal", "id": "kartlar", "name": "", "text": "", "bad": "x", "tag": ""})
	check(kat.picks == 1 and kat.deals == ["kartlar"] and kat.chances == 0 and not has.call(), "ÇİFTE DESTE iki kart verir, yanında pazarlık gelmez")
	kat._take(kat.hand[0])
	check(not has.call() and kat.picks == 0, "ikinci bonus kartta da pazarlık yok")
	for i in 300:
		kat.hand.clear()
		kat.picks = 1
		kat.chances = 1
		kat._deal()
		if kat.hand[-1].get("id", "") == "kartlar" and has.call():
			check(false, "ÇİFTE DESTE gecede bir kez")
			break
	kat.hand.clear()
	kat.picks = 0
	kat.deals.clear()
	game.progress.boards.erase("kuzu:pazarlik")


## Kuzunun altındaki sistem: her tarif yapılabilir, yazılır, KATALOG'da görünür, F2'den açılır.
func _test_huy() -> void:
	const Huy := preload("res://scripts/w3/kat/w3_kuzu_huy.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	p.hatch_open = true
	p.boss_wins = 1
	var dex: Array = W3Kats.fact("kuzu", "DEX").map(func(item: Dictionary) -> String: return item.id)
	var arms: Dictionary = W3Kats.fact("kuzu", "ARMS")
	var perks: Dictionary = W3Kats.fact("kuzu", "PERKS")
	check(arms.keys().all(func(key: String) -> bool: return Huy.OF_ARM.has(key)), "her silahın huyu var")
	check(Huy.ORDER.all(func(one: String) -> bool: return Huy.OF_ARM.values().count(one) == 2), "her huydan iki silah var")
	for recipe: Dictionary in Huy.RECIPES:
		check(str(recipe.id).begins_with("huy_") or recipe.id in dex, recipe.id + ": DEX satırı var")
	for key: String in arms:
		var line: Dictionary = Huy.RECIPES.filter(func(recipe: Dictionary) -> bool: return recipe.id == "evrim_" + key)[0]
		check(_plain(line.how).contains(_plain(perks[arms[key].mate].name)), key + ": evrim tarifi doğru güçle yazılı: " + line.how)
	game.enter_kat(game.rooms[W3Progress.room_index("kuzu")])
	var kat: Node2D = game.kat
	kat.wild_skip()
	# Uyanma: Sv.1 huysuz, Sv.2 huylu; ikinci aynı huy ÇİFT.
	kat.arms.assign({"bicak": 1, "mayin": 2})
	kat.huy.refresh()
	check(kat.huy.wake("bicak") == "" and kat.huy.wake("mayin") == "ates" and kat.huy.twins.is_empty(), "huy Sv.2'de uyanır")
	kat._take({"what": "arm", "id": "bicak", "name": "FIRLATMA BIÇAĞI"})
	check(kat.huy.twins == (["ates"] as Array[String]) and p.dex.has("kuzu:cift_ates"), "iki ateş silahı ÇİFT olur")
	# HUY PARATONERİ: direk koyunu işaretler, eldeki silah her zaman tepkime çıkarır, iz kalmaz.
	var rod_at: int = kat.EVENTS.find_custom(func(item: Dictionary) -> bool: return item.id == "paratoner")
	var calm_at: int = kat.EVENTS.find_custom(func(item: Dictionary) -> bool: return item.id == "sis")
	for key: String in arms:
		kat.arms.assign({key: 1})
		for i in 12:
			kat.event_last = -1
			kat._start_event(rod_at)
			check(kat.rod.huy != kat.huy.wake(key) and kat.huy.wake(key) != "", key + ": direk başka huy verir, Sv.1 silah tepkir")
	kat.herd.clear()
	var near: Object = kat._spawn("inek", kat.rod.at + Vector2(40, 0))
	var away: Object = kat._spawn("inek", kat.rod.at + Vector2(kat.ROD_FAR + 80.0, 0))
	near.mark = ""
	away.mark = ""
	kat._make_grid()
	kat.event_tick = 0.0
	kat._step_event(STEP)
	check(near.mark == kat.rod.huy and away.mark == "", "direk yalnız yakınındaki koyuna huy verir")
	kat.huy._budget = 5
	kat.huy.reacts = 0
	near.react_rest = 0.0
	kat.huy.touch(near, kat.huy.wake(kat.arms.keys()[0]))
	check(kat.huy.reacts >= 1, "başka huylu silah değince tepkime patlar")
	kat._start_event(calm_at)
	check(kat.rod.is_empty(), "başka olay gelince direk kalkar")
	kat.event_last = -1
	kat._start_event(rod_at)
	for i in 60 * 13:
		kat._step_event(STEP)
		if kat.event < 0:
			break
	check(kat.event < 0 and kat.rod.is_empty() and kat.huy.wake(kat.arms.keys()[0]) == "", "süre bitince direk kalkar, Sv.1 silah yine huysuz")
	kat.herd.clear()
	# Altı tepkime.
	for key: String in Huy.REACTS:
		kat.herd.clear()
		var sheep: Object = kat._spawn("inek", kat.me + Vector2(60, 0))
		kat._spawn("inek", kat.me + Vector2(75, 0))
		kat._make_grid()
		kat.huy._budget = 5
		kat.huy.reacts = 0
		var two: PackedStringArray = key.split("+")
		sheep.mark = ""
		kat.huy.touch(sheep, two[1])
		check(sheep.mark == two[1] and kat.huy.reacts == 0, key + ": tek huy işaretler")
		kat.huy.touch(sheep, two[0])
		check(kat.huy.reacts >= 1 and p.dex.has("kuzu:tepki_" + key), key + ": tepkime olur ve yazılır")
	# Altı kaynaşma: hangi silah çiftiyle olursa olsun, kart hazır gelir, yuva boşalır.
	for a: String in arms:
		for b: String in arms:
			if a >= b:
				continue
			kat.hand.clear()
			kat.evolved.clear()
			kat.arms.assign({a: 3, b: 3})
			var mix := Huy.pair(Huy.OF_ARM[a], Huy.OF_ARM[b])
			kat.picks = 1
			kat._deal()
			var cards: Array = kat.hand.filter(func(card: Dictionary) -> bool: return card.what == "mix")
			if Huy.OF_ARM[a] == Huy.OF_ARM[b]:
				check(cards.is_empty(), "%s + %s: aynı huy kaynaşmaz" % [a, b])
				continue
			check(cards.size() == 1 and cards[0].id == mix and kat.hand.size() >= 3, "%s + %s: kaynaşma kartı gelir" % [a, b])
			check(cards[0].name == ("???" if not p.dex.has("kuzu:kay_" + mix) else Huy.MIXES[mix].name), mix + ": bulunmadan adı söylenmez")
			kat._take(cards[0])
			check(kat.arms.size() == 1 and kat.arms.get(mix, 0) == 1 and p.dex.has("kuzu:kay_" + mix), mix + ": iki silah tek yuvaya iner")
	kat.arms.assign({"bicak": 4, "makas": 3})
	kat.evolved.assign(["bicak"])
	kat.huy.fuse("bicak", "makas", "ates+buz")
	check(kat.arms["ates+buz"] == 2 and kat.evolved.is_empty(), "evrimli silah kaynaşınca bir seviye yukarıda doğar")
	# Son kaynaşma: her ikili bir sona çıkar, üçü de bulunur.
	var mixes: Array = Huy.MIXES.keys()
	for i in mixes.size():
		for j in range(i + 1, mixes.size()):
			var last := Huy.last_of(mixes[i], mixes[j])
			kat.hand.clear()
			kat.arms.assign({mixes[i]: 1, mixes[j]: 1})
			kat.picks = 1
			kat._deal()
			check(kat.hand[0].what == "mix" and kat.hand[0].id == last, "%s ile %s: %s" % [mixes[i], mixes[j], last])
			kat._take(kat.hand[0])
			check(kat.arms.size() == 1 and kat.arms.has(last) and p.dex.has("kuzu:" + last), last + ": son kaynaşma olur")
	# Kart yenileme iki kez.
	kat.hand.clear()
	kat.arms.assign({"bicak": 1})
	kat.rolls = 2
	kat.picks = 1
	kat._deal()
	for i in 3:
		kat.hand_age = 1.0
		kat.pad.fill = true
		kat._step_hand(STEP)
		kat.pad.settle()
	check(kat.rolls == 0 and kat.picks == 0 and kat.hand.size() >= 3, "kartlar gecede iki kez yenilenir")
	_kuzu_deals(kat)
	kat.wild_skip()
	# KATALOG: bulunmayan karaltıdır ve nasıl yapılacağı yazar; kat açılmadan sekme yok.
	var book := W3KatalogUI.new()
	book.game = game
	var rows: Array = book._list_tarif().filter(func(row: Dictionary) -> bool: return str(row.sub).contains(W3Kats.fact("kuzu", "NAME")))
	check(rows.size() == Huy.RECIPES.size() and rows.filter(func(row: Dictionary) -> bool: return row.got).size() >= 20, "TARİFLER sekmesi dolu")
	p.dex.clear()
	rows = book._list_tarif().filter(func(row: Dictionary) -> bool: return str(row.sub).contains(W3Kats.fact("kuzu", "NAME")))
	check(rows.filter(func(row: Dictionary) -> bool: return row.got).size() == 4 and rows[-1].name == "???" and str(rows[-1].text[0][0]).begins_with("NASIL"), "bulunmayan tarif adını söylemez, yolunu söyler")
	p.opened = 2
	check(book._recipe_rooms().is_empty(), "poligon açılmadan TARİFLER görünmez")
	p.opened = W3Progress.COINS
	book.free()
	# F2: her hazır el çalışır, robot onunla bir süre oynar.
	var panel: Node = load("res://scripts/w3/w3_dene_ui.gd").new()
	panel.game = game
	game.add_child(panel)
	check(panel.events_of("kuzu").size() + panel.demos_of("kuzu").size() <= panel.EVENT_SLOTS * 2, "kuzu: hazır eller panelin iki sayfasına sığar")
	for item: Dictionary in panel.demos_of("kuzu") + [{"id": "kart", "run": "tarif:kart"}, {"id": "tepki", "run": "tarif:tepki"}]:
		panel.run("kuzu", item.run)
		for i in 60 * 4:
			if panel._due.is_empty():
				break
			game.tick_kat(STEP)
			panel._process(STEP)
		check(game.kat.arms.has(item.id) or item.id in ["kart", "tepki"] and game.kat.arms.size() == 4 or item.id == "hirsiz" and game.kat.hirsiz.busy(), "F2 hazır el: " + str(item.id))
		check(item.id != "kart" or game.kat.hand.any(func(card: Dictionary) -> bool: return card.what == "mix"), "F2: kaynaşma kartı masada")
		for i in 60 * 6:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
	panel.restore()


## HIRSIZ KOYUN: silah her yoldan geri döner, yalnız başka huyun tepkimesi ilmek söker, yakalanınca silah kudurur.
func _test_huy_hirsiz() -> void:
	const Huy := preload("res://scripts/w3/kat/w3_kuzu_huy.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	p.hatch_open = true
	p.boss_wins = 1
	game.enter_kat(game.rooms[W3Progress.room_index("kuzu")])
	var kat: Node2D = game.kat
	kat.wild_skip()
	var robber: Object = kat.hirsiz
	# Kim çalınabilir: elde onu tepkitecek başka huy kalmalı.
	kat.arms.assign({"bicak": 1})
	check(robber.targets().is_empty(), "tek silah çalınmaz")
	kat.arms.assign({"bicak": 2, "mayin": 2})
	check(robber.targets().is_empty(), "geri alınamayacak silah çalınmaz")
	kat.arms.assign({"ates+buz": 1})
	check(robber.targets().size() == 1 and robber.targets()[0].copy, "tek kaynaşmış silahın kopyası çekilir")
	for hold: Dictionary in [{"bicak": 1, "makas": 3}, {"kopek": 2, "yun": 1, "menu": 1}, {"ates+buz": 2}, {"son_dort": 1}, {"cereyan+virus": 1, "bicak": 4}]:
		for how: String in ["yakala", "yorul", "gece", "cumbus", "f2", "kaybol"]:
			kat.herd.clear()
			kat.hand.clear()
			kat.picks = 0
			kat.rest = 0.0
			kat.arms.assign(hold)
			kat.evolved.assign(["bicak"] if hold.has("bicak") else [])
			var evolved: Array = kat.evolved.duplicate()
			robber.fever.clear()
			robber.come()
			robber.thief.at = kat.me
			robber.step(STEP)
			check(robber.on(), "hırsız kapar: " + str(hold))
			check(kat.arms.size() == hold.size() - (0 if robber.loot.copy else 1), "çalınan silah elden gider: " + str(hold))
			# Kovalarken kart açılmaz, birikir.
			kat.picks = 1
			kat._deal()
			check(kat.hand.is_empty(), "kovalarken kart açılmaz")
			var key: String = robber.loot.key
			match how:
				"yakala":
					var other: String = robber.helpers()[0]
					robber._rest = 0.0
					kat._hurt(robber.thief, 9999.0, false, robber.huy)
					check(robber.on() and robber.knots == robber.KNOTS, "kendi huyu ilmek sökmez, hasar işlemez")
					for i in robber.KNOTS:
						check(robber.on(), "ilmek bitmeden silah dönmez")
						robber._rest = 0.0
						kat.huy._budget = 5
						var body: Object = robber.thief
						kat._hurt(body, 1.0, false, other)
						kat._hurt(body, 1.0, false, other)
						check(not robber.on() or robber.knots == robber.KNOTS - 1 - i, "art arda vuruş tek ilmek söker")
					check(not robber.on() and robber.fever.key == key, "yakalanınca silah kudurur")
					var seen := {}
					for i in 12:
						seen[kat.huy.wake(key)] = true
					check(seen.size() == 2 and seen.has(other), key + ": kudurmuş silah iki huy taşır")
					for i in 60 * 3:
						if kat.hand.is_empty():
							robber.step(STEP)
					check(not kat.hand.is_empty(), "biriken kart silah dönünce açılır")
					kat.hand.clear()
					for i in int(robber.FEVER * 60.0) + 5:
						robber.step(STEP)
						kat.hand.clear()
						kat.picks = 0
						robber.wait = 9.0
					check(robber.fever.is_empty(), "kuduruk süresi biter")
				"yorul":
					for i in int(robber.PATIENCE * 60.0) + 5:
						robber.step(STEP)
						if not robber.on():
							break
					check(robber.fever.is_empty(), "yorulan hırsız ödül vermez")
				"gece":
					kat._end_night(false)
				"cumbus":
					kat.wild_start()
				"f2":
					robber.leave()
				"kaybol":
					kat.herd.erase(robber.thief)
					robber.step(STEP)
			check(kat.arms == hold and kat.evolved == evolved, "%s: silah olduğu gibi döner: %s" % [how, str(kat.arms)])
			check(robber.thief == null and robber.loot.is_empty(), how + ": hırsız gider")
	# Yeni gecede iz kalmaz.
	kat.arms.assign({"bicak": 2, "makas": 2})
	robber.come()
	kat._start_night()
	check(robber.thief == null and robber.fever.is_empty() and kat.arms == {"bicak": 1}, "yeni gece temiz başlar")
	# KARIŞIK SÜRÜ: huysuz Sv.1 bıçakla biri ölünce komşusunda tepkime çıkar.
	var many := 0
	for i in 12:
		kat.herd.clear()
		kat._gang()
		kat._make_grid()
		kat.huy.reacts = 0
		kat.huy._budget = 5
		kat._kill(kat.herd[0])
		many += int(kat.huy.reacts > 0)
	check(many >= 11, "karışık sürü zincir tepkime çıkarır: %d/12" % many)


## Kat 8: rulo zinciri (doğma, seviye, evrim, kaynaşma, son), kayıt, F2 elleri; kendi dosyası olmayan oda; kapısını tutan Boss.
func _test_etiket() -> void:
	const Rulo := preload("res://scripts/w3/kat/w3_etiket_rulo.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	var at := W3Progress.room_index("etiket")
	var dex: Array = W3Kats.fact("etiket", "DEX").map(func(item: Dictionary) -> String: return item.id)
	for recipe: Dictionary in Rulo.RECIPES:
		check(str(recipe.id).begins_with("huy_") or recipe.id in dex, recipe.id + ": DEX satırı var")
	for key: String in Rulo.ROLLS:
		var line: Dictionary = Rulo.RECIPES.filter(func(recipe: Dictionary) -> bool: return recipe.id == "evrim_" + key)[0]
		check(_plain(line.how).contains(_plain(W3Kats.row("etiket", Rulo.ROLLS[key].up).name)), key + ": evrim tarifi doğru geliştirmeyi yazar")
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	kat.wild_skip()
	var shelf: Array = kat.rulo.shelf
	shelf.clear()
	kat.rulo.feed({"sakiz": 5}, 5)
	kat.rulo.feed({"cirt": 5}, 5)
	check(shelf.size() == 2 and shelf[0].kind == "sakiz" and p.rulo.size() == 2, "yumak rafta rulo olur, kayda yazılır")
	kat.rulo.feed({"sakiz": 100}, 100)
	check(int(shelf[0].lv) == 3 and not shelf[0].evo and p.dex.has("etiket:rulo_sakiz"), "rulo büyür: Sv.%d" % shelf[0].lv)
	p.boards["etiket:avuc"] = 1
	kat.rulo.check_evo()
	check(shelf[0].evo, "Sv.3 + geliştirme: evrim")
	kat.rulo.feed({"cirt": 100}, 100)
	check(kat.rulo.fuse() and shelf.size() == 1 and shelf[0].kind == "sakiz+cirt", "[F] iki ruloyu kaynaştırır, yer açılır")
	kat.rulo.feed({"bal": 5}, 5)
	shelf[1].kind = "bal+sumuk"
	check(kat.rulo.plan().key == "deri" and kat.rulo.fuse() and shelf[0].kind == "deri", "iki kaynaşmış rulo SON olur")
	# KARIŞIK KAMPANYA: dama dizilir, sonradan gelen etiket de uyar; tek yumakta üç ayrı tepkime rafı doldurur.
	shelf.assign([Rulo.make("sakiz"), Rulo.make("bal")])
	kat._start_event(kat.EVENTS.filter(func(item: Dictionary) -> bool: return item.id == "kampanya")[0])
	check(kat.labels.all(func(label: Dictionary) -> bool: return label.g == kat._check_glue(label.at)), "kampanya eşyadaki etiketleri dama dizer")
	check(kat.labels.all(func(label: Dictionary) -> bool: return float(label.loose) <= 0.0 or label.tag != ""), "kampanya etiketleri bedava yapmaz")
	var square := {}
	for i in 4:
		square[kat._check_glue(Vector2(120 + 48 * i, 100))] = true
		check(kat._check_glue(Vector2(120 + 48 * i, 100)) != kat._check_glue(Vector2(120 + 48 * i, 140)), "damada alttaki kare başka renk")
	check(square.size() == 4, "damada dört renk var")
	kat._bring()
	check(kat.labels.all(func(label: Dictionary) -> bool: return label.g == kat._check_glue(label.at)), "olay sürerken gelen eşya da dama")
	shelf[0].load = 0.2
	shelf[1].load = 1.0
	var stamp_at: Dictionary = kat.labels[0]
	var join := func(from: String, to: String) -> void:
		stamp_at.g = to
		kat._react(from, stamp_at)
	kat._start_wad(1)
	join.call("sakiz", "bal")
	join.call("bal", "sakiz")
	join.call("sakiz", "cirt")
	check(is_equal_approx(shelf[0].load, 0.2), "aynı tepkime iki kez sayılmaz")
	join.call("sakiz", "sumuk")
	check(is_equal_approx(shelf[0].load, 0.7) and int(shelf[1].xp) == 8, "üç ayrı tepkime: rulo yarım dolar, dolu olan büyür")
	join.call("bal", "cirt")
	check(is_equal_approx(shelf[0].load, 0.7), "bir yumak ödülü bir kez alır")
	kat.wad = {}
	for i in 60 * 15:
		kat._step_event(STEP)
		if kat._event.is_empty():
			break
	kat._start_wad(1)
	for pair: Array in [["sakiz", "bal"], ["sakiz", "cirt"], ["sakiz", "sumuk"]]:
		join.call(pair[0], pair[1])
	check(kat._event.is_empty() and is_equal_approx(shelf[0].load, 0.7), "olay bitince ödül yok")
	kat.wad = {}
	_etiket_wall(kat)
	shelf.assign([Rulo.make("deri")])
	kat.rulo.pack()
	var kept: Variant = JSON.parse_string(JSON.stringify(p.state()))
	game.leave_kat()
	var back := W3Progress.new()
	back.on_disk = false
	back.restore(kept)
	check(back.rulo.size() == 1 and back.rulo[0][0] == "deri", "rulo rafı kayıttan döner")
	back.restore({"v": 2, "rulo": [["yok", 1, 2, true], 5, ["bal", "x", -4, 1], ["bal", 1, 0, false]], "wallet": [1, 2, 3, 4, 5, 6, 7], "opened": 7, "hatch_open": true, "boss_wins": 1})
	game.progress = back
	back.opened = W3Progress.COINS
	game.enter_kat(game.rooms[at])
	check(game.kat.rulo.shelf.size() == 1 and int(game.kat.rulo.shelf[0].xp) == 0, "bozuk rulo kaydı ayıklanır")
	check(back.wallet[6] == 7.0 and back.wallet[7] == 0.0, "yedi paralı eski kayıt açılır")
	fresh(W3Progress.COINS)
	# Kendi dosyası yok: kopyalanacak şey yok, yuvası yedi kuralı da alır.
	put(at, W3Room.FILE_AT)
	check(W3Progress.rooms()[at].rule == "" and W3Rules.all_mixes().filter(func(mix: String) -> bool: return mix.begins_with("etiket+")).size() == 7, "etiket odasının dosyası yok, yedi karışımı var")
	var book: Node = load("res://scripts/w3/w3_katalog_ui.gd").new()
	book.game = game
	check(book._list_kural().size() == 7 and "" not in book._known_rules(), "KURALLAR sayfasında boş kural yok")
	check(book._list_karisim().size() == W3Rules.all_mixes().size(), "KARIŞIMLAR sayfası bütün odaları sayar")
	book.free()
	# Kapı: ressam yenilmeden satılmaz.
	fresh(at)
	p = game.progress
	p.steps = W3Progress.steps_above(at)
	game.shaft.depth = game.shaft.target()
	game.rebuild()
	p.wallet[at - 1] = 1e6
	game.player.position = Vector2(20, game.shaft.depth)
	game.player.grounded = true
	check(p.door_guard() == "basyapit" and game.shaft.offer().get("id", "") == "guard", "kapıyı ressam tutar: %s" % [game.shaft.offer()])
	check(not p.pay_door(1e6) and p.opened == at and p.wallet[at - 1] == 1e6, "tutulan kapı para almaz")
	p.deep_wins["basyapit"] = 1
	check(p.door_guard() == "" and game.shaft.offer().get("id", "") == "door" and p.pay_door(1e6) and p.opened == at + 1, "ressam yenilince kapı satılır")
	check(p.door_cost() < INF and p.door_guard() == "", "sıradaki kapıyı kimse tutmaz")
	# F2: hazır eller çalışır.
	fresh(1)
	var panel: Node = load("res://scripts/w3/w3_dene_ui.gd").new()
	panel.game = game
	game.add_child(panel)
	check(panel.events_of("etiket").size() + panel.demos_of("etiket").size() <= panel.EVENT_SLOTS, "etiket: hazır eller panele sığar")
	for item: Dictionary in panel.demos_of("etiket"):
		panel.run("etiket", item.run)
		for i in 60 * 4:
			if panel._due.is_empty():
				break
			game.tick_kat(STEP)
			panel._process(STEP)
		check(game.kat.rulo.shelf.size() >= 3, "F2 hazır el: " + str(item.id))
		for i in 60 * 6:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
	panel.restore()


## Duvar da etikettir: köşe tutulur, tek çekişte sökülür, odadakiler raftaki renkleri fırlatır; tutulmazsa para vermez. Son iki etiketi eşya kendi silker.
func _etiket_wall(kat: Node2D) -> void:
	const Rulo := preload("res://scripts/w3/kat/w3_etiket_rulo.gd")
	var wall: RefCounted = kat.duvar
	var pad: RefCounted = kat.pad
	var shelf: Array = kat.rulo.shelf
	var walk := func(seconds: float) -> void:
		for i in int(seconds / STEP):
			kat.clock += STEP
			kat.step(STEP)
			pad.settle()
	pad.fire = false
	shelf.clear()
	kat.wild_skip()
	kat._event = {}
	kat._event_next = 999.0
	check(not wall.busy() and kat.thing.state == "durur", "duvar kendiliğinden açık değil")
	wall.due = kat.clock + 50.0
	kat.labels.clear()
	walk.call(1.0)
	check(not wall.busy() and kat.thing.state != "duvar", "vakti gelmeden köşe kalkmaz")
	kat.wild_skip()
	wall.due = 0.0
	kat.labels.clear()
	walk.call(1.0)
	check(wall.state == "kose" and kat.labels.size() == 12, "temizlenen eşyadan sonra duvarın köşesi kalkar, odada 12 etiket: %d" % kat.labels.size())
	check(not kat.wild_ready(), "duvar açıkken coşku bekler")
	# Dokunulmazsa kendi düşer: yumak yok, para yok.
	kat.note("d_tepe")
	var before: float = kat.gained
	var old: int = wall.wall
	walk.call(28.0)
	check(not wall.busy() and wall.wall != old and kat.wad.is_empty(), "tutulmayan duvar kendi düşer, oyun sürer")
	check(kat.gained == before and kat.thing.state == "durur", "boş duran duvardan kazanmaz: %.1f" % (kat.gained - before))
	# Raf doluyken: her rulo kendi renginden çağırır.
	shelf.assign([Rulo.make("cirt", 3, true), Rulo.make("sakiz+bal", 2)])
	wall.start()
	kat.thing.state = "duvar"
	var blue: int = kat.labels.filter(func(label: Dictionary) -> bool: return label.g == "cirt").size()
	check(kat.labels.size() == 12 + 7 + 6 and blue == 3 + 7, "rulolar odaya etiket çağırır: %d, cırt %d" % [kat.labels.size(), blue])
	pad.aim = Vector2(400, 120)
	pad.tap = true
	pad.fire = true
	kat.step(STEP)
	pad.settle()
	check(wall.hold.is_empty(), "duvarın ortası tutulmaz")
	pad.aim = wall.CORNER + wall.FLAP * 0.6
	pad.tap = true
	kat.step(STEP)
	pad.settle()
	check(not wall.hold.is_empty(), "köşe tutulur")
	pad.aim += Vector2(120, -60)
	walk.call(0.6)
	var half: float = wall.share
	pad.fire = false
	walk.call(0.5)
	check(half > 0.03 and wall.state == "kose" and wall.open_share() >= half - 0.05, "bırakılan duvar geri yapışmaz: %.2f" % half)
	pad.fire = true
	pad.tap = true
	walk.call(0.1)
	pad.aim = Vector2(560, 40)
	walk.call(1.6)
	check(wall.state == "oda" and kat.wad.has("wall") and int(kat.wad.n) >= 3, "duvar tek çekişte söküldü, elde yumak: " + wall.state)
	var n: int = kat.wad.n
	pad.aim = Vector2(250, 180)
	walk.call(4.0)
	check(int(kat.wad.get("n", 0)) > n + 5, "odadakiler etiketlerini yumağa atar: %d" % int(kat.wad.get("n", 0)))
	check(wall._rolls.filter(func(roll: Dictionary) -> bool: return roll.has("sent")).size() == 2, "evrimli ve kaynaşmış rulo odaya dalar")
	var big: float = game.progress.job_count("etiket", "yumak")
	pad.fire = false
	for roll: Dictionary in shelf:
		roll.load = 0.0
	walk.call(8.0)
	check(not wall.busy() and shelf.all(func(roll: Dictionary) -> bool: return float(roll.load) >= 0.5), "duvar kendi biter, rulolar yarım dolar")
	check(game.progress.job_count("etiket", "yumak") == big, "duvarın topu büyük yumak işine sayılmaz")
	# Son iki etiketi kimse aramaz.
	kat.wild_skip()
	wall.due = kat.clock + 50.0
	while kat.labels.size() > 2:
		kat.labels.remove_at(0)
	for label: Dictionary in kat.labels:
		label.tag = ""
		label.size = 0
	walk.call(0.7)
	check(kat.labels.is_empty() and kat.thing.state == "gider", "son iki etiketi eşya kendi silker")
	kat.wild_skip()
	kat.wad = {}


## Kat 9: beyan gerçek olur, parça takılır, kaşe zinciri, emsal, kayıt, F2 elleri, cep.
func _test_beyan() -> void:
	const Kase := preload("res://scripts/w3/kat/w3_beyan_kase.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	var at := W3Progress.room_index("beyan")
	var dex: Array = W3Kats.fact("beyan", "DEX").map(func(item: Dictionary) -> String: return item.id)
	for recipe: Dictionary in Kase.RECIPES:
		check(str(recipe.id).begins_with("huy_") or recipe.id in dex, recipe.id + ": DEX satırı var")
	for i in 4:
		check(_plain(Kase.RECIPES[14 + i].how).contains(_plain(W3Kats.row("beyan", Kase.NEED[i]).name)), Kase.NEED[i] + ": evrim tarifi doğru geliştirmeyi yazar")
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	# Duvar ilk yolcuda bekler; fazlası süpürülünce delik tutar.
	check(kat.guest.body[0] == 8 and kat._first(), "ilk yolcu sekiz kollu")
	for i in 60 * 3:
		game.tick_kat(STEP)
	check(kat.age == 0.0 and kat.served == 0, "ilk yolcuda duvar oyuncuyu bekler")
	for i in 5:
		kat._tear_at = Vector2(-99, -99)
		kat._sweep(kat.TARGET + kat.spot(0, 0, kat.guest.body[0]) * kat.FRONT)
	check(kat.guest.body[0] == 3 and kat.fault(kat.guest) == 1 and kat.tray.size() == 5, "süpürülen kol kopar, tepsiye düşer")
	kat._tear(0, kat.TARGET)
	check(kat.guest.body[0] == 2 and kat.fault(kat.guest) == -1 and kat.tray.size() == 6, "fazlalar bitince yolcu deliğe uyar")
	var money: float = p.earned[at]
	kat._imprint(0)
	check(kat.fits and kat.seri == 1 and p.earned[at] > money and p.kase.xp[0] == 1, "tam geçiş para verir, seri başlar, kayda yazılır")
	for i in 60 * 2:
		game.tick_kat(STEP)
		if kat.delay <= 0.0:
			break
	# Eksik parça tepsiden takılır.
	kat.guest.crowd = false
	kat.guest.body = [1, 2, 2]
	kat.guest.want = [2, 2, 2]
	kat.tray.assign([{"kind": 0, "t": 1.0, "seed": 0.0, "start": kat.TARGET}])
	check(kat._pick(kat.part_at(0)) and kat.held.kind == 0, "tepsideki parça tutulur")
	kat._put(kat.TARGET)
	check(kat.guest.body[0] == 2 and kat.held.is_empty() and kat.fault(kat.guest) == -1, "eksik kol takılınca yolcu tamamlanır")
	# Sığmayan geri çevrilmez, ezilir: seri biter, para neredeyse yok.
	kat.guest.body = [4, 2, 2]
	kat.seri = 6
	money = p.earned[at]
	kat._imprint(0)
	check(not kat.fits and kat.seri == 0 and kat.guest.body[0] == 2 and p.earned[at] - money < 1.0, "sığmayan ezilir, seri biter")
	kat.delay = 0.0
	kat._enter()
	# Duvar kendi gelir: hiç dokunmayan da takılmaz.
	kat.kit.wall = -1
	var gone: int = kat.served
	for i in 60 * 40:
		game.tick_kat(STEP)
		if kat.served > gone:
			break
	check(kat.served > gone, "dokunulmasa da duvar kapanır")
	kat.delay = 0.0
	kat._enter()
	# Palto: otuz kişi tek tek çekilir.
	kat._pack(kat.guest)
	check(kat.fault(kat.guest) == 6 and kat.guest.people == kat.PEOPLE, "paltoda otuz kişi vardır")
	for i in kat.PEOPLE:
		kat._pull(kat.TARGET)
	check(not kat.guest.crowd and p.dex.has("beyan:kalabalik"), "palto boşalınca tek kişi kalır")
	# MÜFETTİŞ EMSALİ: tepside olan parçayı ister, takılınca emsal iki kat hızlı basar, oyuncunun kararına dokunmaz.
	var visit: Dictionary = kat.EVENTS.filter(func(item: Dictionary) -> bool: return item.id == "mufettis")[0]
	for wall: int in [-1, 3]:
		kat.kit.wall = wall
		kat.kit.order = 2
		kat.kit.selected = 1
		kat.tray.clear()
		kat._start_event(visit)
		kat.guest.crowd = false
		kat.guest.flip = false
		kat.guest.body = kat.guest.want.duplicate()
		kat._inspect()
		check(kat.tray.size() == 1 and kat.tray[0].kind == kat.ask, "tepsi boşsa istenen parça düşer")
		var wrong: int = (kat.ask + 1) % 3
		kat._attach(wrong, true)
		check(not kat.approved and kat.emsal_pace() == 1.0, "yanlış parça onay getirmez")
		kat.guest.body = kat.guest.want.duplicate()
		kat.delay = 0.0
		kat.held = kat.tray.pop_back()
		kat._put(kat.TARGET)
		check(kat.approved and kat.kit.under == kat.ask and kat.emsal_pace() == 2.0 and kat.fault(kat.guest) == -1, "istenen parça izini bırakır, müfettiş onaylar")
		var stamped: int = kat.served
		var due: float = kat.RULING / 2.0
		kat.age = due + 0.2
		kat._assist()
		check(kat.served == stamped, "emsal erken basmaz")
		kat.age = due + 0.32
		kat._assist()
		check(kat.served == stamped + 1 and kat.fits, "emsal iki kat hızlı basar")
		check(kat.kit.wall == wall and kat.kit.order == 2 and int(p.kase.wall) == wall, "asılı karar ve kayıt aynen durur: %d" % wall)
		kat.delay = 0.0
		kat._events(20.0)
		kat._enter()
		kat.guest.flip = false
		kat._pack(kat.guest)
		stamped = kat.served
		kat.age = 0.9
		kat._assist()
		check(kat._event.is_empty() and kat.emsal_pace() == 1.0 and kat.served == stamped and kat.kit.wall == wall, "müfettiş gidince hız ve emsal eski haline döner")
	# Asılı karar aynı kusuru kendi düzeltir, sonra kendi basar.
	kat.kit.wall = 1
	kat.guest.crowd = false
	kat.guest.want = [2, 2, 2]
	kat.guest.body = [5, 2, 2]
	kat._ruled = false
	kat.age = kat.RULING + 0.05
	kat._assist()
	check(kat._ruled and kat.fault(kat.guest) == -1, "emsal asılı kusuru düzeltir")
	var before: int = kat.served
	kat.age = kat.RULING + 0.35
	kat._assist()
	check(kat.served == before + 1 and kat.fits, "emsal düzelttiğini kendi basar")
	kat.delay = 0.0
	kat._enter()
	kat._start_event(visit)
	kat.wild_start()
	check(kat._event.is_empty(), "coşku başlayınca müfettiş gider")
	kat.wild_end()
	kat.kit.wall = -1
	kat.kit.selected = 0
	kat.kit.xp.fill(8)
	kat.kit.under = 0
	var got := {}
	for ink: int in [1, 0, 2, 3, 2]:
		kat.delay = 0.0
		got = kat.kit.imprint(kat, ink)
	check(got.last == 0 and p.dex.has("beyan:son_24"), "iki kaynaşma SON KAŞE'yi basar: %s" % [got])
	kat.kit.wall = 1
	kat._keep()
	var kept: Variant = JSON.parse_string(JSON.stringify(p.state()))
	game.leave_kat()
	var back := W3Progress.new()
	back.on_disk = false
	back.restore(kept)
	game.progress = back
	game.enter_kat(game.rooms[at])
	check(game.kat.kit.wall == 1 and game.kat.kit.xp[2] == 10 and not game.kat._first(), "kaşe takımı ve emsal kayıttan döner: %s" % [game.kat.kit.xp])
	game.leave_kat()
	for bad: Variant in [{}, {"xp": [1]}, {"xp": ["a", 1, 2, 3], "glue": [], "ready": 4}, 7]:
		back.restore({"v": 2, "kase": bad})
		back.opened = W3Progress.COINS
		game.enter_kat(game.rooms[at])
		check(game.kat.kit.xp == [0, 0, 0, 0] and game.kat.kit.wall == -1, "bozuk kaşe kaydı baştan kurulur: %s" % [bad])
		game.leave_kat()
	fresh(1)
	var panel: Node = load("res://scripts/w3/w3_dene_ui.gd").new()
	panel.game = game
	game.add_child(panel)
	check(panel.events_of("beyan").size() + panel.demos_of("beyan").size() <= panel.EVENT_SLOTS, "beyan: hazır eller panele sığar")
	for item: Dictionary in panel.demos_of("beyan"):
		panel.run("beyan", item.run)
		for i in 60 * 4:
			if panel._due.is_empty():
				break
			game.tick_kat(STEP)
			panel._process(STEP)
		check(panel._due.is_empty() and game.kat.kit.under >= 0, "F2 hazır el: " + str(item.id))
		if str(item.id).begins_with("son"):
			game.kat.delay = 0.0
			game.kat._imprint(game.kat.kit.selected)
		for i in 60 * 5:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
		check(not str(item.id).begins_with("son") or game.progress.dex.has("beyan:son_%d" % (24 + int(str(item.id).right(1)))), "F2 son kaşe tek tıkla basılır: " + str(item.id))
	panel.restore()
	check(game.progress.kase.is_empty(), "KAYDIMA DÖN kaşe takımını da geri koyar")


## Kat 10: yol katlanır, dalga uçurur, renkler karışır, kasis turda kalır, kayıt, F2 elleri, kıvrılan yol.
func _test_asfalt() -> void:
	const Yol := preload("res://scripts/w3/kat/w3_asfalt_yol.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	var at := W3Progress.room_index("asfalt")
	var dex: Array = W3Kats.fact("asfalt", "DEX").map(func(item: Dictionary) -> String: return item.id)
	for recipe: Dictionary in Yol.RECIPES:
		check(str(recipe.id).begins_with("huy_") or recipe.id in dex, recipe.id + ": DEX satırı var")
	for i in 4:
		check(_plain(Yol.RECIPES[14 + i].how).contains(_plain(W3Kats.row("asfalt", Yol.NEED[i]).name)), Yol.NEED[i] + ": evrim tarifi doğru geliştirmeyi yazar")
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	var flew := false
	kat.cars.clear()
	for i in 3:
		kat._car(2, 9.0 + i * 5.0, 0.0)
	kat._release(2, [0, 1] as Array[int])
	for i in 60 * 2:
		game.tick_kat(STEP)
		flew = flew or kat.cars.any(func(car: Dictionary) -> bool: return car.air)
	check(flew and kat.yol.runs == 1 and p.asfalt.xp[0] == 1, "dalga arabayı uçurur, renk deneyim alır, kayda yazılır")
	check(p.dex.has("asfalt:tep_8") and kat.yol.bumps.size() == 1 and int(kat.yol.bumps[0].kind) == 0, "pembe ve mavi karışır, kasis turda kalır")
	# BOYA KAMYONU: her noktada üç şerit üç ayrı renk, uzun çizgiler; olay bitince eski yol.
	var plain: Array = range(36).map(func(n: int) -> int: return kat.mat_at(n * 25.0 + 5.0, 1))
	for runs: int in [0, 14]:
		var had_runs: int = kat.yol.runs
		kat.yol.runs = runs
		kat._start_event(kat.EVENTS.filter(func(item: Dictionary) -> bool: return item.id == "boya")[0])
		for n in 36:
			var row := {}
			for lane in 3:
				var tint: int = kat.mat_at(n * 25.0 + 5.0, lane)
				if tint >= 0 and tint < 4:
					row[tint] = true
			check(row.size() == 3, "boya: üç şeritte üç ayrı renk")
		check(kat.mat_at(5.0, 0) == kat.mat_at(70.0, 0) and kat.mat_at(5.0, 0) != kat.mat_at(80.0, 0), "boya çizgisi 75 metre sürer")
		kat.yol.runs = had_runs
	for i in 60 * 14:
		kat._step_event(STEP)
		if kat._event.is_empty():
			break
	check(kat._event.is_empty() and plain == range(36).map(func(n: int) -> int: return kat.mat_at(n * 25.0 + 5.0, 1)), "boya bitince yol eski rengine döner")
	# Az renk açıkken kendiliğinden gelmez.
	for runs: int in [0, 14]:
		kat.yol.runs = runs
		var tries := 0
		for i in 40:
			kat._event_next = 0.0
			kat._event = {}
			kat._step_event(STEP)
			tries += int(kat._event.get("id", "") == "boya")
		check((tries > 0) == (runs == 14), "boya kendiliğinden ancak üç renk açıkken gelir")
	kat._event = {}
	kat._event_next = 99.0
	kat.giant = {}
	kat.cars.clear()
	kat.yol.runs = 1
	kat.yol.xp.fill(20)
	for pair: Array in [[0, 1], [0, 1], [2, 3], [2, 3]]:
		kat._release(2, Array(pair, TYPE_INT, "", null))
	check(p.dex.has("asfalt:kay_18") and p.dex.has("asfalt:kay_23") and p.dex.has("asfalt:son_24"), "iki kaynaşma YOL RULOSU'nu açar")
	var kept: Variant = JSON.parse_string(JSON.stringify(p.state()))
	var bumps: int = kat.yol.bumps.size()
	game.leave_kat()
	var back := W3Progress.new()
	back.on_disk = false
	back.restore(kept)
	game.progress = back
	game.enter_kat(game.rooms[at])
	check(game.kat.yol.runs == 5 and game.kat.yol.bumps.size() == bumps and game.kat.yol.xp[0] == 22, "yolun renkleri ve kasisleri kayıttan döner: %s" % [game.kat.yol.xp])
	game.leave_kat()
	for bad: Variant in [{}, {"xp": [1]}, {"xp": ["a", 1, 2, 3], "glue": [], "ready": [], "bumps": []}, 7, {"xp": [0, 0, 0, 0], "glue": [0, 0, 0, 0, 0, 0], "ready": [false, false, false, false, false, false], "runs": 1, "bumps": [{"at": -4, "kind": 40}]}]:
		back.restore({"v": 2, "asfalt": bad})
		back.opened = W3Progress.COINS
		game.enter_kat(game.rooms[at])
		check(game.kat.yol.xp == [0, 0, 0, 0] and game.kat.yol.bumps.is_empty(), "bozuk yol kaydı baştan kurulur: %s" % [bad])
		game.leave_kat()
	fresh(1)
	var panel: Node = load("res://scripts/w3/w3_dene_ui.gd").new()
	panel.game = game
	game.add_child(panel)
	check(panel.events_of("asfalt").size() + panel.demos_of("asfalt").size() <= panel.EVENT_SLOTS, "asfalt: hazır eller panele sığar")
	for item: Dictionary in panel.demos_of("asfalt"):
		panel.run("asfalt", item.run)
		for i in 60 * 4:
			if panel._due.is_empty():
				break
			game.tick_kat(STEP)
			panel._process(STEP)
		check(panel._due.is_empty() and game.kat.yol.xp[0] >= 16, "F2 hazır yol: " + str(item.id))
		for i in 60 * 6:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
		check(not str(item.id).begins_with("son") or game.progress.dex.has("asfalt:son_%d" % (24 + int(str(item.id).right(1)))), "F2 son gösteri tek bırakışla gelir: " + str(item.id))
	panel.restore()
	check(game.progress.asfalt.is_empty(), "KAYDIMA DÖN yolu da geri koyar")


## YOL AYAĞA KALKTI: kat biriktikçe gelir, renkler parça olur, parça süpürür, kendi biter, boşta para yok.
func _test_asfalt_duvar() -> void:
	fresh(W3Progress.COINS)
	game.enter_kat(game.rooms[W3Progress.room_index("asfalt")])
	var kat: Node2D = game.kat
	kat.yol.runs = 14
	kat._event_next = 999.0
	kat._stack = 999.0
	kat.own_paint.assign([0])
	game.tick_kat(STEP)
	check(kat.stand.is_empty(), "tek katlık renkle duvar örülmez")
	kat.own_paint.assign([0, 0])
	kat._event = kat.EVENTS[0]
	kat._event_left = 9.0
	game.tick_kat(STEP)
	check(kat.stand.is_empty(), "olay sürerken yol ayağa kalkmaz")
	kat._event = {}
	game.tick_kat(STEP)
	check(not kat.stand.is_empty() and kat._stack == 0.0, "yeterince kat birikince yol ayağa kalkar")
	var tints := {}
	for i in 90:
		tints[kat.mat_at(float(kat.stand.from) + i / 3 * 7.0, i % 3)] = true
	check(tints.size() == 4 and not tints.has(-1), "duvarda çıplak asfalt yok, açılmış her renk var: %s %s" % [tints, kat.stand])
	for i in 60 * 3:
		game.tick_kat(STEP)
	check(kat.on_wall() and kat._event.is_empty(), "duvara çıkılır, araya olay girmez")
	# Boşta duran oyuncu para kazanmaz.
	var had: float = kat.gained
	for i in 60 * 3:
		kat.waves.clear()
		game.tick_kat(STEP)
	check(kat.on_wall() and kat.gained - had < 0.5 * kat._strength() * 20.0 and kat.slabs.is_empty(), "katlamadan parça kopmaz, boş duran para basmaz (%.2f)" % (kat.gained - had))
	for m in 4:
		kat.slabs.clear()
		kat.holes.clear()
		kat.cars.clear()
		kat._tear([m] as Array[int])
		check(kat.slabs.size() == 1 and int(kat.slabs[0].m) == m and kat.holes.size() == 1, "katlanan renk parça olup kopar: %d" % m)
		var car: Dictionary = kat._car(5, 26.0, kat.slabs[0].x)
		car.v = 0.0
		var most := 1
		var paid: float = kat.gained
		var wave: Dictionary = kat.slabs[0].wave
		for i in 50:
			kat._spawn = 9.0
			kat._step_slabs(STEP)
			most = maxi(most, kat.slabs.size())
		check(int(wave.hits) == 1 and car.air, "parça önüne çıkan tırı bile koparır: %d" % m)
		check(most == (2 if m == 1 else 1), "yalnız buz ikiye bölünür: %d" % m)
		for i in 60 * 3:
			kat._fall(car, STEP)
			if car.gone:
				break
		kat._pay_out(1.0)
		check(car.gone and kat.gained > paid, "duvardan düşen araba gözden kaybolunca öder: %d" % m)
	for i in 60 * 8:
		game.tick_kat(STEP)
		if kat.stand.get("phase", "") == "ters":
			break
	check(kat.gripping() and not kat.on_wall(), "duvarın sonunda tavana geçilir")
	kat.slabs.clear()
	kat._tear([2, 3] as Array[int])
	for i in 60 * 10:
		game.tick_kat(STEP)
		if kat.stand.is_empty():
			break
	check(kat.stand.is_empty() and kat.slabs.is_empty() and kat.holes.is_empty() and kat._stand_rest > 50.0, "yol kendi yere iner ve dinlenir")
	check(kat.waves.any(func(wave: Dictionary) -> bool: return int(wave.power) == 3 and int(wave.paints[2]) + int(wave.paints[3]) == 2), "iniş dalgası koparılan renkleri taşır")
	check(game.progress.dex.has("asfalt:duvar") and game.progress.dex.has("asfalt:tavan"), "duvar ve tavan deftere girer")
	kat._stack = 999.0
	game.tick_kat(STEP)
	check(kat.stand.is_empty(), "dinlenmeden bir daha kalkmaz")
	kat._stand_start()
	kat.wild_start()
	check(kat.stand.is_empty(), "coşku gelince yol yere iner")
	kat.wild_end()
	kat._stand_start()
	kat.demo("son1")
	check(kat.stand.is_empty(), "son gösteri düz yolda başlar")
	game.leave_kat()


## Kat 11: kelime uzar, bırakınca kapar; birleşir, evrimleşir, kaynaşır; kayıt, 27 hazır el, F2 sayfaları.
func _test_hece() -> void:
	const Agiz := preload("res://scripts/w3/kat/w3_hece_agiz.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	var at := W3Progress.room_index("hece")
	var dex: Array = W3Kats.fact("hece", "DEX").map(func(item: Dictionary) -> String: return item.id)
	for recipe: Dictionary in Agiz.RECIPES:
		check(str(recipe.id).begins_with("huy_") or recipe.id in dex, recipe.id + ": DEX satırı var")
	for i in 4:
		check(_plain(Agiz.RECIPES[14 + i].how).contains(_plain(W3Kats.row("hece", Agiz.NEED[i]).name)), Agiz.NEED[i] + ": evrim tarifi doğru geliştirmeyi yazar")
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	var prey: Vector2 = kat.herd[0].at
	for i in 60:
		kat.pad.clear()
		kat.pad.aim = prey
		kat.pad.tap = i == 0
		kat.pad.fire = true
		kat.step(STEP)
		if kat.stretch >= 1.0:
			break
	check(kat.holding and kat.tip.distance_to(prey) < 4.0, "basılı tutunca KOL ava kadar uzar")
	kat.pad.clear()
	kat.step(STEP)
	check(not kat.holding and p.feat("hece") >= 1.0 and p.agiz.xp[0] == 1, "bırakınca kapar, kelime deneyim alır, kayda yazılır")
	# TEKRAR HATTI: yarım söz beklemez, nefes yarı hızda iner; olay bitince ikisi de eskisi gibi.
	var line: Dictionary = kat.EVENTS.filter(func(item: Dictionary) -> bool: return item.id == "tekrar")[0]
	var spend := func() -> float:
		kat.act = kat.agiz.plan(-1, 0)
		kat.air = 1.0
		kat._extend(1.0)
		return 1.0 - kat.air
	var age_was: float = kat.agiz.age
	kat.agiz.age = 66.0
	kat._start_event(line)
	kat.agiz.half = 0
	kat.agiz.left = 2.8
	kat.pad.clear()
	for i in 60 * 6:
		kat.agiz.tick(kat, STEP)
	check(kat.agiz.half == 0 and is_equal_approx(kat.agiz.left, 2.8), "tekrar hattında yarım söz kaybolmaz")
	check(is_equal_approx(spend.call(), 0.27), "nefes yarı hızda iner")
	kat._events(13.0)
	for i in 60 * 3:
		kat.agiz.tick(kat, STEP)
	check(kat._event.is_empty() and kat.agiz.half == -1 and is_equal_approx(spend.call(), 0.54), "olay bitince yarım söz yine süreli, nefes eski hızında")
	kat._start_event(line)
	kat.wild_start()
	check(not kat.event("tekrar"), "coşku başlayınca tekrar hattı biter")
	kat.wild_end()
	for age: float in [0.0, 66.0]:
		kat.agiz.age = age
		var came := false
		for i in 40:
			kat._event = {}
			kat.left = 0.0
			kat.wait = 0.0
			kat._events(STEP)
			came = came or kat.event("tekrar")
		check(came == (age > 0.0), "tekrar hattı ancak ikinci kelime açılınca gelir")
	kat._event = {}
	kat.left = 0.0
	kat.wait = 99.0
	kat.agiz.age = age_was
	kat.air = 1.0
	kat.agiz.age = 66.0
	kat.agiz.xp.assign([12, 11, 10, 30])
	kat.agiz.ready[2] = true
	kat.finish()
	var kept: Variant = JSON.parse_string(JSON.stringify(p.state()))
	game.leave_kat()
	var back := W3Progress.new()
	back.on_disk = false
	back.restore(kept)
	game.progress = back
	game.enter_kat(game.rooms[at])
	check(game.kat.agiz.xp == [12, 11, 10, 30] and game.kat.agiz.ready[2] and game.kat.agiz.open_count() == 4 and not game.kat.first, "kelimeler ve bekleyen kaynaşma kayıttan döner: %s" % [game.kat.agiz.pack()])
	game.leave_kat()
	for bad: Variant in [{}, {"xp": [1]}, 7, {"age": 66, "selected": 9, "xp": [0, 0, 0, 0], "ready": [false, false, false, false, false, false]}, {"age": 66, "selected": 0, "xp": [0, 0, 0, 900], "ready": [false, false, false, false, false, false]}]:
		back.restore({"v": 2, "agiz": bad})
		back.opened = W3Progress.COINS
		game.enter_kat(game.rooms[at])
		check(game.kat.agiz.xp == [0, 0, 0, 0] and game.kat.agiz.open_count() == 1, "bozuk ağız kaydı baştan kurulur: %s" % [bad])
		game.leave_kat()
	fresh(1)
	var panel: Node = load("res://scripts/w3/w3_dene_ui.gd").new()
	panel.game = game
	game.add_child(panel)
	var seen := {}
	panel._select("hece")
	for i in 3:
		for item: Dictionary in panel._events:
			seen[item.name] = true
		panel._event_page += 1
		panel._sync()
	panel._select(W3Progress.rooms()[-1].id)
	check(seen.size() == 37 and panel._rows[-1][0].visible, "F2: 9 olay ve 28 hazır el üç sayfada, en son kat kendi sayfasında (%d)" % seen.size())
	for item: Dictionary in panel.demos_of("hece"):
		panel.run("hece", item.run)
		for i in 60 * 4:
			if panel._due.is_empty():
				break
			game.tick_kat(STEP)
			panel._process(STEP)
		check(panel._due.is_empty(), "F2 hazır el başlar: " + str(item.id))
		game.progress.dex.erase("hece:" + str(item.id))
		for i in 60 * 6:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
			if game.progress.dex.has("hece:" + str(item.id)):
				break
		check(str(item.id).begins_with("huy_") or game.progress.dex.has("hece:" + str(item.id)), "F2 hazır el sonucunu gösterir: " + str(item.id))
	panel.restore()
	check(game.progress.agiz.is_empty(), "KAYDIMA DÖN ağzı da geri koyar")


## MANŞET: üç kelime kapılınca haber olur, her fiil av toplar, yeni haber eskisinden çok öder, kendi biter.
func _test_hece_manset() -> void:
	fresh(W3Progress.COINS)
	game.enter_kat(game.rooms[W3Progress.room_index("hece")])
	var kat: Node2D = game.kat
	kat.first = false
	kat.wait = 999.0
	kat.agiz.age = 66.0
	var m: RefCounted = kat.manset
	m.wait = 0.0
	m.tick(STEP)
	for slot in 3:
		var h: Dictionary = kat.herd.filter(func(one: Dictionary) -> bool: return one.news.get("slot", -1) == slot)[0]
		kat._take(kat.herd.find(h))
		check((slot < 2 and m.slots[slot] >= 0) or (slot == 2 and not m.show.is_empty()), "kelime yerine oturur: %d" % slot)
	for did in 6:
		for by in 4:
			m.clear()
			kat.herd.clear()
			kat._refill()
			var xp: int = kat.agiz.xp[by]
			m.start(did, by, did, by)
			check(m.show.new, "ilk kez atılan haber yenidir")
			var most := 0
			for i in 60 * 7:
				kat._walk(STEP)
				kat._refill()
				m.tick(STEP)
				most = maxi(most, m.show.get("hits", 0))
				if m.show.is_empty():
					break
			check(m.show.is_empty() and most >= 3 and most <= m.MOST, "haber av toplar ve biter: %s %d, %d av" % [m.DID[did], by, most])
			check(kat.agiz.xp[by] >= mini(30, xp + 2) and kat.agiz.half == by and m.wait > 20.0, "haberi getiren söz büyür, yarım söz kalır")
	m.start(0, 0, 0, 0)
	check(not m.show.new, "aynı haber ikinci kez bayattır")
	kat.wild_start()
	check(m.show.is_empty() and not kat.herd.any(func(h: Dictionary) -> bool: return h.line >= 0 or h.pull), "coşku gelince haber kesilir")
	kat.wild_end()
	game.leave_kat()


## Buldok Güllesi: tarifler, sapan, direkte tur, karışım ve kulübe, iki kaynaşma SON, kayıt, bozuk kayıt, kapı bekçisi, F2 hazır elleri.
func _test_gulle() -> void:
	const Tasma := preload("res://scripts/w3/kat/w3_gulle_tasma.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	var at := W3Progress.room_index("gulle")
	var dex: Array = W3Kats.fact("gulle", "DEX").map(func(item: Dictionary) -> String: return item.id)
	for recipe: Dictionary in Tasma.RECIPES:
		check(str(recipe.id).begins_with("huy_") or recipe.id in dex, recipe.id + ": DEX satırı var")
	for i in 4:
		check(_plain(Tasma.RECIPES[14 + i].how).contains(_plain(W3Kats.row("gulle", Tasma.NEED[i]).name)), Tasma.NEED[i] + ": evrim tarifi doğru geliştirmeyi yazar")
	for a in 4:
		for b in 4:
			var kind := Tasma.pair(a, b)
			check(kind == Tasma.pair(b, a) and Tasma.entry_of(kind) in dex and Tasma.name_of(Tasma.entry_of(kind)) != "", "her iki uzuv bir şey yapar: %d %d" % [a, b])
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	# Sapan: sola çekince sağa gider.
	kat.things.clear()
	kat._started = 9
	for i in 9:
		kat._thing(2, Vector2(450 + (i % 3) * 30, 90 + i * 6), {"hp": 99.0})
	kat.at = Vector2(200, 252)
	var pull := func(way: Vector2) -> void:
		for i in 12:
			kat.pad.clear()
			kat.pad.aim = Vector2(320, 190) + way * minf(1.0, i / 8.0)
			kat.pad.tap = i == 0
			kat.pad.fire = true
			kat.step(STEP)
		kat.pad.clear()
		kat.pad.aim = Vector2(320, 190) + way
		kat.step(STEP)
	pull.call(Vector2(-84, 0))
	check(kat.mode == kat.FLY and kat.vel.x > 600.0 and absf(kat.vel.y) < 1.0, "geri çekip bırakınca tam ters yöne fırlar")
	# Direğe dolan: tam tur karışımı ateşler, kulübe kurar, uzuvları büyütür.
	kat.tasma.limbs.assign([0, 1])
	kat.tasma.xp.fill(0)
	kat._box_wait = 99.0
	kat.at = kat.SPOTS[0] + Vector2(60, 0)
	kat.vel = Vector2(0, 420)
	kat.mode = kat.FLY
	kat.boxes.clear()
	kat.pad.clear()
	kat.pad.tap = true
	kat.pad.fire = true
	kat.step(STEP)
	check(kat.mode == kat.ORBIT and int(kat.orbit.pole) == 0, "uçarken basınca en yakın direğe dolanır")
	for i in 240:
		kat.pad.clear()
		kat.pad.fire = true
		kat.step(STEP)
		if int(kat.orbit.turns) >= 1:
			break
	check(int(kat.tasma.huts[0].kind) == 0 and kat.tasma.xp[0] == 1 and kat.tasma.xp[1] == 1 and p.dex.has("gulle:tep_8") and kat.shots.size() > 0, "bir tam tur: karışım ateşlenir, kulübe kurulur, iki uzuv büyür: %s" % [kat.tasma.pack()])
	var way: Vector2 = kat.vel.normalized()
	kat.pad.clear()
	kat.step(STEP)
	check(kat.mode == kat.FLY and kat.vel.normalized().dot(way) > 0.95, "bırakınca gittiği yöne savrulur")
	# Uzuvsuz köpek de o direğin kulübesini çalıştırır.
	kat.tasma.limbs.clear()
	check(int(kat.tasma.turned(kat, 0, true).kind) == 0 and int(kat.tasma.turned(kat, 1, true).kind) == -1, "uzuvsuz turda kulübe konuşur, boş direk susar")
	# İki kaynaşma, dört uzuv: SON.
	kat.tasma.xp.fill(Tasma.XP[1])
	for item: Array in [[[0, 1], -1], [[2, 3], 0]]:
		kat.tasma.limbs.assign(item[0])
		kat.tasma.turned(kat, 1, true)
		var row: Dictionary = kat.tasma.turned(kat, 1, true)
		check(row.fused and int(row.last) == item[1], "aynı karışım ikinci kez kaynaşır: %s %s" % [item[0], row])
	check(p.dex.has("gulle:son_24") and not true in kat.tasma.ready, "iki kaynaşma SON olur ve harcanır")
	kat.tasma.xp.assign([140, 50, 3, 40])
	kat.tasma.limbs.assign([2, 3])
	kat.tasma.ready[2] = true
	kat.finish()
	var kept: Variant = JSON.parse_string(JSON.stringify(p.state()))
	# AVİZE ve ÇİFT TUR.
	kat.wild_skip()
	if not kat._event.is_empty():
		kat._event_left = 0.0
		kat.step(STEP)
	kat._event_next = 9999.0
	var lamp: Dictionary = W3Kats.fact("gulle", "EVENTS").filter(func(item: Dictionary) -> bool: return item.id == "avize")[0]
	var hang := func(pole: int) -> void:
		kat.at = kat.SPOTS[pole] + Vector2(50, 0)
		kat.vel = Vector2(0, 400)
		kat._hook(pole)
	kat.things.clear()
	kat.chain = 0
	kat._relayed = false
	hang.call(0)
	kat._let_go(false)
	check(kat._pole_left > 0.3, "direk bırakılınca ÇİFT TUR süresi başlar")
	hang.call(1)
	check(kat.chain == 1 and is_equal_approx(kat.breath(), 1.0), "hemen başka direğe dolanmak nefes yemez")
	for i in 5:
		kat._let_go(false)
		hang.call(i % 2)
	check(kat.chain > 3 and kat.breath() < 0.1, "ÇİFT TUR uçuş başına bir kezdir, nefes yine biter: %d" % kat.chain)
	kat._let_go(false)
	kat.mode = kat.STRETCH
	kat.pull = Vector2(-60, 0)
	kat._launch()
	check(not kat._relayed and kat._pole_left == 0.0 and kat.chain == 0, "yeni atış ÇİFT TUR hakkını geri verir")
	hang.call(0)
	kat._let_go(false)
	for i in 30:
		kat._step_event(STEP)
	hang.call(1)
	check(kat.chain == 2, "geç dolanan nefes harcar")
	kat._let_go(false)
	kat._start_event(lamp)
	kat.boxes.clear()
	kat._box_wait = 99.0
	kat.tasma.runs = 1
	var open_limbs: int = kat.tasma.opened()
	kat.mode = kat.REST
	kat.at = kat.avize.at
	kat._step_event(STEP)
	check(int(kat.avize.hp) == 3, "duran köpek avizeyi kırmaz")
	kat.mode = kat.FLY
	for i in 3:
		check(int(kat.avize.hp) == 3 - i, "avize %d. vuruşu bekler" % (i + 1))
		kat.avize.hurt = 0.0
		kat.at = kat.avize.at
		kat._step_event(STEP)
	check(kat.avize.is_empty() and kat.boxes.size() == mini(2, open_limbs) and kat.boxes.all(func(one: Dictionary) -> bool: return int(one.limb) < open_limbs) and kat._event_left <= 1.5, "üç vuruşta kırılır, yalnız açılmış uzuvların kutusu düşer: %s" % [kat.boxes])
	kat._start_event(lamp)
	kat._event_left = 0.0
	kat._step_event(STEP)
	check(kat._event.is_empty() and kat.avize.is_empty(), "süre bitince avize gider")
	kat._start_event(lamp)
	kat.wild_end()
	check(kat.avize.is_empty(), "coşku avizeyi geride bırakmaz")
	game.leave_kat()
	_gulle_tur()
	var back := W3Progress.new()
	back.on_disk = false
	back.restore(kept)
	game.progress = back
	game.enter_kat(game.rooms[at])
	check(game.kat.tasma.xp == [140, 50, 3, 40] and game.kat.tasma.limbs == [2, 3] and game.kat.tasma.ready[2] and int(game.kat.tasma.huts[0].kind) == 0 and game.kat.tasma.huts[1].fused, "uzuvlar, kulübeler ve bekleyen kaynaşma kayıttan döner: %s" % [game.kat.tasma.pack()])
	game.leave_kat()
	var clean: Dictionary = Tasma.new().pack()
	var broken: Array = [{}, {"xp": [1]}, 7]
	for item: Array in [["xp", [0, 0, 0, 900]], ["limbs", [9]], ["limbs", [1, 1, 1]], ["huts", [1, 2, 3, 4, 5]], ["ready", [1, 2, 3, 4, 5, 6]], ["runs", -4], ["glue", ["a", 0, 0, 0, 0, 0]]]:
		var bad := clean.duplicate(true)
		bad[item[0]] = item[1]
		broken.append(bad)
	for bad: Variant in broken:
		back.restore({"v": 2, "tasma": bad})
		back.opened = W3Progress.COINS
		game.enter_kat(game.rooms[at])
		check(game.kat.tasma.pack() == clean, "bozuk tasma kaydı baştan kurulur: %s" % [bad])
		game.leave_kat()
	# Kapıyı OTOMATİK DÜZELTME tutar.
	fresh(at)
	game.progress.hatch_open = true
	game.progress.boss_wins = 1
	game.progress.deep_wins["basyapit"] = 1
	game.progress.steps = W3Progress.steps_above(at)
	game.shaft.depth = game.shaft.target()
	game.rebuild()
	game.player.position = Vector2(20, game.shaft.depth)
	game.player.grounded = true
	check(game.progress.door_guard() == "duzelt" and str(game.shaft.offer().get("text", "")).contains("OTOMATİK DÜZELTME"), "kapıda doğru Boss'un adı yazar: %s" % [game.shaft.offer()])
	game.progress.deep_wins["duzelt"] = 1
	check(game.progress.door_guard() == "" and game.shaft.offer().get("id", "") == "door", "Boss yenilince kapı satılır")
	fresh(1)
	var panel: Node = load("res://scripts/w3/w3_dene_ui.gd").new()
	panel.game = game
	game.add_child(panel)
	var seen := {}
	panel._select("gulle")
	for i in 3:
		for item: Dictionary in panel._events:
			seen[item.name] = true
		panel._event_page += 1
		panel._sync()
	panel._select(W3Progress.rooms()[-1].id)
	check(seen.size() == W3Kats.fact("gulle", "EVENTS").size() + W3Kats.fact("gulle", "DEMOS").size() and panel._rows[-1][0].visible, "F2: her olay ve hazır el listede (%d)" % seen.size())
	for item: Dictionary in panel.demos_of("gulle"):
		panel.run("gulle", item.run)
		for i in 60 * 4:
			if panel._due.is_empty():
				break
			game.tick_kat(STEP)
			panel._process(STEP)
		check(panel._due.is_empty(), "F2 hazır el başlar: " + str(item.id))
		var want: String = {"son0": "son_24", "son1": "son_25", "son2": "son_26"}.get(item.id, "")
		game.progress.dex.erase("gulle:" + want)
		for i in 60 * 14:
			if want.is_empty() or game.progress.dex.has("gulle:" + want):
				break
			game.kat.bot(STEP)
			game.tick_kat(STEP)
		check(want.is_empty() or game.progress.dex.has("gulle:" + want), "F2 hazır el sonucunu gösterir: " + str(item.id))
	panel.restore()
	check(game.progress.tasma.is_empty(), "KAYDIMA DÖN tasmayı da geri koyar")


## DUVAR YIKILDI: çatlak, delme, komşular, dönüş; toplanan eşya, erken basış, kayan direkler.
func _gulle_tur() -> void:
	var kept := game.progress
	fresh(W3Progress.COINS)
	var room: W3Room = game.rooms[W3Progress.room_index("gulle")]
	game.enter_kat(room)
	var kat: Node2D = game.kat
	var tur: RefCounted = kat.tur
	kat._event_next = 9999.0
	kat._box_wait = 999.0
	# Çatlak kırdıkça ve oynadıkça dolar, boş duran kata dolmaz.
	for i in 60 * 20:
		kat.pad.clear()
		tur.step(STEP)
	check(tur.crack == 0.0, "hiç oynanmadan duvar çatlamaz")
	kat.tasma.runs = 9
	tur.due = 1.0
	for i in 60 * 20:
		tur.step(STEP)
	check(tur.crack > 0.2 and tur.crack < 0.9 and not tur.ready(), "çatlak eşyadan hızlı koşmaz: %.2f" % tur.crack)
	var hit_wall := func(way: float, speed: float) -> void:
		kat.mode = kat.FLY
		kat.at = Vector2(610.0 if way > 0.0 else 30.0, 200)
		kat.vel = Vector2(way * speed, 0)
		for i in 6:
			kat.pad.clear()
			kat.pad.aim = Vector2(320, 200)
			if not tur.on():
				kat._fly(STEP)
	hit_wall.call(1.0, 600.0)
	check(not tur.on(), "çatlak dolmadan duvar inmez")
	tur.crack = 1.0
	hit_wall.call(-1.0, 600.0)
	check(not tur.on(), "çatlamamış duvar inmez")
	hit_wall.call(1.0, 200.0)
	check(not tur.on(), "yavaş çarpma duvarı indirmez")
	kat._thing(0, Vector2(100, 100), {"hp": 77.0})
	var money := game.progress.earned[room.index]
	kat.tasma.limbs.assign([0, 2])
	kat.tasma.xp.fill(0)
	hit_wall.call(1.0, 500.0)
	check(tur.on() and tur.house == 1 and tur.most == 4 and tur.crack == 0.0 and kat.vel.x >= 600.0, "dolan çatlağa sert çarpınca duvar iner")
	check(not kat.wild_ready(), "tur sırasında coşkunun saati durur")
	check(kat.near_pole() < 0 or kat.near_pole() >= kat.SPOTS.size(), "turda evdeki direğe dolanılmaz")
	# Basılı tutmak yeter; bırakınca hep ileri gider; komşu direk evdeki kulübenin işini yapar.
	var pole: int = kat.SPOTS.size()
	check(kat.hut_of(pole) == 0 and kat.hut_of(pole + 1) == 1 and kat.hut_of(pole + 3) == 0, "komşu direkler evdeki kulübeleri sırayla taşır")
	kat.things.clear()
	kat.at = kat.spots[pole] - Vector2(60, 0)
	kat.lock = 0.0
	kat.pad.clear()
	kat.pad.fire = true
	kat._hand()
	check(kat.mode == kat.ORBIT and int(kat.orbit.pole) == pole, "turda basılı tutunca menzile giren direğe dolanır")
	kat.orbit.a = -PI * 0.5
	kat.orbit.way = -1.0
	kat._let_go(false)
	check(kat.vel.x > 0.0 and kat.near_pole() != pole, "direkten bırakınca hep ileri gider, aynı direğe yapışmaz")
	# Kırılan eşya yapışır, köpeği büyütür.
	var small: float = kat.radius()
	for i in 12:
		kat._break(kat._thing(2, kat.at, {"guest": true}), kat.shot)
	check(tur.stuck.size() == 12 and tur.taken == 12 and kat.radius() > small * 1.3, "kırdığı eşya üstüne yapışır, köpek büyür")
	# SON turda gelirse eve dönünce başlar.
	tur.last_kind = 1
	var steps := 0
	while tur.on() and steps < 60 * 40:
		steps += 1
		game.kat.bot(STEP)
		game.tick_kat(STEP)
	check(not tur.on() and steps < 60 * 24, "tur kendi kendine biter: %.1f sn, %d ev" % [steps / 60.0, tur.house])
	check(kat.cam == 0.0 and kat.area == kat.AREA and kat.spots.size() == kat.SPOTS.size() and kat.things.any(func(thing: Dictionary) -> bool: return float(thing.hp) > 40.0) and kat.AREA.has_point(kat.at), "ev, kamera ve direkler geri gelir")
	check(tur.side == -1 and tur.tours == 1 and tur.crack < 0.05, "sıradaki çatlak öbür duvarda açılır")
	check(not kat.finale.is_empty() and int(kat.finale.kind) == 1, "turda kazanılan SON evde başlar")
	check(mini(kat.tasma.xp[0], kat.tasma.xp[2]) >= 1 and not kat.boxes.is_empty() and game.progress.earned[room.index] > money and game.progress.dex.has("gulle:duvar"), "tur uzuvları büyütür, kutu ve para getirir")
	kat.wild_skip()
	# Tasma uzadıkça ve kaynaştıkça ev sayısı artar.
	game.progress.boards["gulle:uzun"] = 5
	kat.tasma.glue.fill(2)
	check(tur.reach() == 9, "uzun tasma ve kaynaşmalar yolu uzatır: %d" % tur.reach())
	# Tur yarıda kesilirse ev bozulmaz.
	kat.mode = kat.FLY
	tur.crack = 1.0
	hit_wall.call(-1.0, 600.0)
	check(tur.on() and tur.left_of(1) == -640.0 and tur.wall_of(1) == 0.0, "sol duvar da delinir")
	kat.at.x = tur.giant.x
	kat.at.y = tur.giant.y
	tur.house = tur.most
	tur._go(STEP)
	check(tur.awake >= 0.0 and tur.mode == tur.SNAG and game.progress.dex.has("gulle:devkomsu"), "son evdeki dev köpek uyanıp geri yollar")
	kat.wild_skip()
	check(not tur.on() and kat.cam == 0.0 and kat.area == kat.AREA, "coşku ve F2 turu temiz kapatır")
	# Oda boşalınca kalanlar toplanır; idman: aynı yerde kalmazlar.
	kat.things.clear()
	kat._started = 12
	for i in 4:
		kat._thing(2, Vector2(60 + i * 160, 290 if i % 2 == 0 else 90), {"born": 1.0, "hp": 50.0})
	kat.mode = kat.REST
	kat.dazed = 99.0
	kat.at = kat.spots[0] + Vector2(0, 30)
	kat._dry = 2.5
	for i in 60 * 6:
		kat.pad.clear()
		kat.step(STEP)
	check(kat.things.all(func(thing: Dictionary) -> bool: return range(kat.home_poles()).any(func(n: int) -> bool: return thing.at.distance_to(kat.spots[n]) < 80.0)), "kalan eşyalar bir direğin dibine toplanır")
	# Erken basış köpeği durdurmaz.
	kat.dazed = 0.0
	kat.things.clear()
	kat._thing(2, Vector2(600, 300), {"hp": 99.0})
	kat._started = 1
	kat.mode = kat.FLY
	kat.lock = 0.0
	kat.at = kat.spots[0] + Vector2(0, 0)
	var way := Vector2.RIGHT
	for turn in 64:
		var try := Vector2.from_angle(TAU * turn / 64.0)
		var spot: Vector2 = kat.spots[0] + try * (kat.leash() + 14.0)
		if range(kat.home_poles()).all(func(n: int) -> bool: return spot.distance_to(kat.spots[n]) > kat.leash() + 4.0) and kat.AREA.has_point(spot):
			kat.at = spot
			way = -try
	kat.vel = way * 420.0
	for i in 12:
		kat.pad.clear()
		kat.pad.fire = true
		kat.pad.tap = i == 0
		kat._hand()
		if kat.mode == kat.FLY:
			kat._fly(STEP)
	check(kat.mode == kat.ORBIT, "direğe bir an erken basmak köpeği durdurmaz, dolanır: %d" % kat.mode)
	# Direkler yeni odada kayar, eşyanın içine girmez.
	for layout: Array in kat.LAYOUTS:
		check(layout.size() == kat.SPOTS.size() and layout.all(func(spot: Vector2) -> bool: return kat.AREA.grow(-20.0).has_point(spot)), "her odanın direkleri salonun içinde")
	game.leave_kat()
	game.progress = kept


## Piyangonun altındaki sistem: eller, bağ, evrim, kaynaşma, son çivi; tahta kayda yazılır, F2 hazır tahtaları çalışır.
func _test_civi() -> void:
	const El := preload("res://scripts/w3/kat/w3_piyango_el.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	p.hatch_open = true
	p.boss_wins = 1
	var dex: Array = W3Kats.fact("piyango", "DEX").map(func(item: Dictionary) -> String: return item.id)
	for recipe: Dictionary in El.RECIPES:
		check(str(recipe.id).begins_with("huy_") or recipe.id in dex, recipe.id + ": DEX satırı var")
	for key: String in El.EVOLVES:
		var line: Dictionary = El.RECIPES.filter(func(recipe: Dictionary) -> bool: return recipe.id == "evrim_" + key)[0]
		check(_plain(line.how).contains(_plain(W3Kats.row("piyango", El.EVOLVES[key].up).name)), key + ": evrim tarifi doğru geliştirmeyi yazar")
	for suit: String in El.ORDER:
		check(El.OF_PIN.values().count(suit) == 3, suit + ": üç çivisi var")
	# Eller: her beşli bir ele çıkar.
	for item: Array in [[["karo"], ""], [["karo", "kupa"], ""], [["karo", "karo"], "per"], [["karo", "karo", "maca", "maca"], "doper"], [["kupa", "kupa", "kupa"], "uc"], [["karo", "kupa", "sinek", "maca"], "takim"], [["sinek", "sinek", "sinek", "maca", "maca"], "ful"], [["maca", "maca", "karo", "maca", "maca"], "kare"], [["karo", "karo", "karo", "karo", "karo"], "flos"]]:
		check(El.best(item[0]) == item[1], "el: %s = %s" % [item[0], item[1]])
	for n in 1024:
		var five := []
		for i in 5:
			five.append(El.ORDER[(n >> (i * 2)) & 3])
		if El.best(five) == "":
			check(false, "beş kâğıt elsiz kaldı: %s" % [five])
	game.enter_kat(game.rooms[W3Progress.room_index("piyango")])
	var kat: Node2D = game.kat
	check(kat.PINS.keys().all(func(kind: String) -> bool: return El.OF_PIN.has(kind) and El.EVOLVES.has(kind)) and kat._pins.size() == kat.BOARD_PINS, "her çivinin takımı ve evrimi var, tahta tam")
	# AÇIK EL: attığın top en az bulunan takımın kâğıdıyla çıkar; bedava toplar çıkmaz, olay bitince durur.
	var kept_kinds: Array = kat._pins.map(func(pin: Dictionary) -> String: return pin.kind)
	for least: String in El.ORDER:
		for pin: Dictionary in kat._pins:
			pin.kind = kat.PLAIN
		var n := 0
		for suit: String in El.ORDER:
			for i in 1 if suit == least else 2:
				kat._pins[n].kind = El.OF_PIN.find_key(suit)
				n += 1
		kat._start_event("dagitici")
		kat._balls.clear()
		kat._ammo = 5
		kat._shoot()
		check(not kat._balls.is_empty() and kat._balls.all(func(ball: Dictionary) -> bool: return ball.cards == [least]), "açık el eksik takımı verir: " + least)
	kat._balls.clear()
	kat._free_ball()
	check(kat._balls[0].cards.is_empty(), "bedava top kâğıtsız düşer")
	for i in 60 * 14:
		kat._step_event(STEP)
		if kat._event.is_empty():
			break
	kat._balls.clear()
	kat._ammo = 5
	kat._shoot()
	check(kat._event.is_empty() and kat._balls[0].cards.is_empty(), "olay bitince toplar kâğıtsız çıkar")
	for i in kat._pins.size():
		kat._pins[i].kind = kept_kinds[i]
	kat._balls.clear()
	# Beşinci kâğıt eli havada açar; düşen top kalan kâğıtları açar.
	for hand: Array in [["karo", "karo", "karo", "karo", "karo"], ["kupa", "kupa", "kupa", "kupa", "maca"], ["sinek", "sinek", "sinek", "maca", "maca"]]:
		kat._balls.clear()
		var ball: Dictionary = kat._spawn(Vector2(320, 150), Vector2.ZERO, 0.1)
		var had: float = ball.boost
		for suit: String in hand:
			kat.el._give_card(ball, suit)
		check(ball.cards.is_empty() and ball.boost > had and p.dex.has("piyango:el_" + El.best(hand)), "el havada açılır: " + El.best(hand))
	for hand: Array in [["karo", "karo"], ["karo", "karo", "maca", "maca"], ["karo", "kupa", "sinek", "maca"]]:
		var ball: Dictionary = kat._spawn(Vector2(320, 150), Vector2.ZERO, 0.1)
		ball.cards = hand.duplicate()
		kat._cash(ball, 1.0, Vector2(320, 320))
		check(kat.el.last_hand == El.best(hand), "el cepte açılır: " + kat.el.last_hand)
	for suit: String in El.ORDER:
		kat._balls.clear()
		var ball: Dictionary = kat._spawn(Vector2(320, 150), Vector2.ZERO, 0.1)
		ball.cards = [suit, suit, suit]
		kat._cash(ball, 1.0, Vector2(320, 320))
		check(kat.el.last_hand == "uc", suit + ": üç kâğıt cepte açılır")
	# Bağ: yan yana aynı takım iki kâğıt verir.
	kat.demo("evrim")
	for pin: Dictionary in kat._pins:
		pin.kind = kat.PLAIN
		pin.evo = false
		pin.lv = 1
		pin.at = pin.home
	var one: Dictionary = kat._closest(Vector2(300, 176))
	var two: Dictionary = kat._closest(one.home + Vector2(38, 0))
	for suit: String in ["kupa", "sinek", "maca"]:
		one.kind = El.OF_PIN.find_key(suit)
		two.kind = one.kind
		one.rest = 0.0
		kat.el._relink()
		kat.el.deal(kat._spawn(one.at, Vector2.ZERO, 0.1), one)
		check(p.dex.has("piyango:bag_" + suit), suit + " bağı yazılır")
	one.rest = 0.0
	one.kind = "altin"
	two.kind = "kumar"
	kat.el._relink()
	check(kat.el.links.size() == 1, "yan yana iki KARO bağlanır")
	kat._balls.clear()
	var ball: Dictionary = kat._spawn(one.at, Vector2.ZERO, 0.1)
	kat.el.deal(ball, one)
	check(ball.cards == ["karo", "karo"] and p.dex.has("piyango:bag_karo"), "bağlı çivi iki kâğıt verir")
	kat.el.deal(ball, one)
	check(ball.cards.size() == 2, "çivi dinlenmeden kâğıt vermez")
	# Kaynaşma: Sv.1 kaynaşmaz, Sv.2 her takım çiftiyle kaynaşır.
	for a: String in El.OF_PIN:
		for b: String in El.OF_PIN:
			one.kind = a
			one.lv = 1
			one.evo = false
			one.copy = 0.0
			if a == b:
				check(kat.el.what_if(b, one) == "ayni", a + ": aynısı büyütür")
				continue
			check(kat.el.what_if(b, one) == "sil", "%s Sv.1 kaynaşmaz" % a)
			one.lv = 2
			kat._nail(b, one.home, true)
			var key := El.pair(El.OF_PIN[a], El.OF_PIN[b])
			if El.OF_PIN[a] == El.OF_PIN[b]:
				check(one.kind == b, "%s + %s: aynı takım kaynaşmaz" % [a, b])
			else:
				check(one.kind == key and p.dex.has("piyango:kay_" + key), "%s + %s: %s" % [a, b, key])
				kat._nail(a, one.home, true)
				check(one.kind == key and one.lv == 2, key + ": takımından çiviyle beslenir")
	# Evrim: Sv.3 ve geliştirme ister.
	for key: String in El.EVOLVES:
		p.boards.erase("piyango:" + str(El.EVOLVES[key].up))
		one.kind = key
		one.lv = 3
		one.evo = false
		one.cool = 0.0
		kat.el._check_evolve(one)
		var early: bool = one.evo
		p.boards["piyango:" + str(El.EVOLVES[key].up)] = El.NEED
		kat.el._check_evolve(one)
		check(not early and one.evo and p.dex.has("piyango:evrim_" + key), key + ": evrimleşir")
		kat._balls.clear()
		var hit: Dictionary = kat._spawn(one.at, Vector2(0, 90), 0.1)
		kat._touch(hit, one)
	# Son çivi: her ikili.
	var mixes: Array = El.MIXES.keys()
	for i in mixes.size():
		for j in range(i + 1, mixes.size()):
			for pin: Dictionary in kat._pins:
				pin.kind = kat.PLAIN
				pin.evo = false
				pin.lv = 1
			one.kind = mixes[i]
			two.kind = mixes[j]
			var last := El.last_of(mixes[i], mixes[j])
			kat._deal_offer()
			check(kat._offer[0] == last, "%s ile %s: %s kartı" % [mixes[i], mixes[j], last])
			kat._offer_age = 1.0
			kat.pad.digit = 1
			kat._step_offer(STEP)
			kat.pad.settle()
			check(kat._pins.filter(func(pin: Dictionary) -> bool: return pin.kind == last).size() == 1 and kat._hold == "" and p.dex.has("piyango:son_" + last), last + ": iki çivi tek olur")
	# Yenileme bir kez.
	kat._deal_offer()
	kat._rolls = 1
	for i in 2:
		kat._offer_age = 1.0
		kat.pad.fill = true
		kat._step_offer(STEP)
		kat.pad.settle()
	check(kat._rolls == 0 and kat._offer.size() == 3, "seçenekler bir kez yenilenir")
	kat.wild_skip()
	# Tahta kayda yazılır, bozuk kayıt tahtayı bozmaz.
	one.kind = "kedi"
	one.lv = 4
	one.evo = true
	game.leave_kat()
	var again := W3Progress.new()
	again.on_disk = false
	again.restore(JSON.parse_string(JSON.stringify(p.state())))
	check(again.tahta.size() == 76, "tahta kayda yazılır")
	p.tahta = again.tahta
	game.enter_kat(game.rooms[W3Progress.room_index("piyango")])
	check(game.kat._pins.any(func(pin: Dictionary) -> bool: return pin.kind == "kedi" and pin.lv == 4 and pin.evo), "kurduğun tahta geri gelir")
	for bad: Array in [[], [1, 2], p.tahta.slice(0, 75) + [["a", 1, "yok", 2, true]], p.tahta.slice(0, 75) + [[null, "x", 4, 2, true]]]:
		game.leave_kat()
		p.tahta = bad
		game.enter_kat(game.rooms[W3Progress.room_index("piyango")])
		check(game.kat._pins.size() == 76, "bozuk tahta kaydı yeni tahta kurar")
	# KATALOG ve F2.
	var book := W3KatalogUI.new()
	book.game = game
	var rows := book._list_tarif().filter(func(row: Dictionary) -> bool: return str(row.sub).contains("PİYANGO"))
	check(rows.size() == El.RECIPES.size() and rows.all(func(row: Dictionary) -> bool: return row.got), "bütün piyango tarifleri bulunabilir")
	book.free()
	var panel: Node = load("res://scripts/w3/w3_dene_ui.gd").new()
	panel.game = game
	game.add_child(panel)
	check(panel.events_of("piyango").size() + panel.demos_of("piyango").size() <= panel.EVENT_SLOTS * 2, "piyango: hazır tahtalar panelin iki sayfasına sığar")
	for item: Dictionary in panel.demos_of("piyango") + [{"id": "kart", "run": "tarif:kart"}, {"id": "el", "run": "tarif:el"}, {"id": "evrim", "run": "tarif:evrim"}]:
		panel.run("piyango", item.run)
		for i in 60 * 4:
			if panel._due.is_empty():
				break
			game.tick_kat(STEP)
			panel._process(STEP)
		check(panel._due.is_empty(), "F2 hazır tahta: " + str(item.id))
		check(item.id != "kart" or game.kat._offer.size() == 3 and game.kat._pins.any(func(pin: Dictionary) -> bool: return game.kat.el.what_if(game.kat._offer[0], pin) == "kaynas"), "F2: kaynaşacak çivi elde")
		for i in 60 * 6:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
	panel.restore()
	_taban_rules()


## TABAN ÇÖKTÜ ve KOVA ZIPLAR: lambalar tabanı çökertir, şaplak topu fareye atar, kendi kendine biter, para kaybettirmez.
func _taban_rules() -> void:
	const El := preload("res://scripts/w3/kat/w3_piyango_el.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	p.hatch_open = true
	p.boss_wins = 1
	var at := W3Progress.room_index("piyango")
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	var taban: RefCounted = kat.taban
	kat._next_event = 1e9
	var start_sum: float = p.earned[at]
	for i in 60 * 40:
		game.tick_kat(STEP)
	check(taban.phase == "" and taban.share() == 0.0 and is_equal_approx(p.earned[at], start_sum), "taban: boş duran kat ne yanar ne kazanır (%s %s %s)" % [taban.phase, taban.share(), p.earned[at] - start_sum])
	# Lamba: topun son kâğıdının rengi.
	var plain: Array = kat._pins.filter(func(pin: Dictionary) -> bool: return pin.kind == kat.PLAIN)
	var ball: Dictionary = kat._spawn(Vector2(320, 150), Vector2.ZERO, 0.1)
	kat._touch(ball, plain[0])
	ball.cards.append("kupa")
	kat._touch(ball, plain[1])
	kat._touch(ball, plain[0])
	check(plain[0].lamp == "ak" and plain[1].lamp == "kupa", "taban: düz çivi topun son kâğıdının renginde yanar")
	for pin: Dictionary in plain:
		pin.lamp = "karo"
	check(taban.share() >= 1.0, "taban: bütün lambalar yanınca dolar")
	kat._start_event("altin")
	for i in 30:
		game.tick_kat(STEP)
	check(taban.phase == "", "taban: olay sürerken çökmez")
	kat._event = {}
	kat._balls.clear()
	kat._spawn(Vector2(320, 150), Vector2.ZERO, 0.1)
	for i in 30:
		game.tick_kat(STEP)
	check(taban.phase == "cat" and p.dex.has("piyango:taban"), "taban: lambalar dolunca çatlar")
	for i in 80:
		game.tick_kat(STEP)
	check(taban.phase == "oyun" and kat._pins.all(func(pin: Dictionary) -> bool: return pin.at.y < 250.0), "taban: çöker, çiviler yukarı sokulur")
	# Şaplak: top fareye doğru uçar, patinin kâğıdını alır; bir şaplak bir kere vurur.
	for side in 2:
		kat._balls.clear()
		kat._ammo = 0
		taban.arms[side].age = 9.0
		taban.arms[1 - side].age = 9.0
		ball = kat._spawn(Vector2(215 if side == 0 else 425, 300), Vector2(0, 40), 0.1)
		kat.pad.aim = Vector2(400 if side == 0 else 240, 120)
		var before: int = taban.hits
		kat.pad.tap = true
		for i in 4:
			game.tick_kat(STEP)
		check(taban.hits == before + 1 and ball.vel.y < -200.0 and signf(ball.vel.x) == (1.0 if side == 0 else -1.0), "taban: şaplak topu fareye atar %d" % side)
		check(ball.cards == [taban.arms[side].suit], "taban: pati kendi takımının kâğıdını takar %d" % side)
	# Yanan lamba kâğıdını verir, söner.
	ball.cards.clear()
	plain[4].lamp = "maca"
	kat._touch(ball, plain[4])
	kat._touch(ball, plain[4])
	check(ball.cards == ["maca"] and plain[4].lamp == "bos", "taban: lamba bir kere kâğıt verip söner")
	# Düşen top da öder. Dokunmayan oyuncuda da kendi biter.
	kat._balls.clear()
	taban.left = 2.0
	ball = kat._spawn(Vector2(252, 350), Vector2(0, 300), 1.0)
	var had: float = p.earned[at]
	kat._ammo = 0
	for i in 20:
		game.tick_kat(STEP)
	check(p.earned[at] > had, "taban: deliğe düşen top da öder")
	taban.stop()
	kat.demo("taban")
	var waited := 0
	while taban.busy() and waited < 60 * 30:
		game.tick_kat(STEP)
		waited += 1
	check(waited < 60 * 20 and taban.cool > 40.0 and kat._pins.all(func(pin: Dictionary) -> bool: return pin.lamp == ""), "taban: dokunmasan da 20 saniyede biter, lambalar söner")
	for i in 60:
		game.tick_kat(STEP)
	check(kat._pins.all(func(pin: Dictionary) -> bool: return pin.life >= 0.0 or pin.kind == "koyun" or pin.at.distance_to(pin.home) < 12.0), "taban: çiviler yerine döner")
	kat.demo("taban")
	kat.wild_beat(0)
	check(not taban.busy(), "taban: coşku dalgası gelince kapanır")
	# KOVA ZIPLAR: top kalmayınca sol tık; aynı topa en çok iki kafa.
	kat.wild_end()
	kat._event = {}
	kat._balls.clear()
	kat._ammo = 0
	kat._shot_left = -1.0
	kat._flip = 0.0
	kat.pad.aim = Vector2(kat._kova, 200)
	ball = kat._spawn(Vector2(kat._kova, 296), Vector2(0, 60), 0.1)
	kat.pad.tap = true
	game.tick_kat(STEP)
	for i in 8:
		if ball.kick == 0:
			game.tick_kat(STEP)
	check(ball.kick == 1 and ball.vel.y < -200.0, "kova zıplar, topa kafa atar")
	ball.kick = 2
	ball.vel = Vector2(0, 60)
	ball.at = Vector2(kat._kova, 285)
	kat._step_leap(STEP)
	check(ball.vel.y > 0.0, "kova aynı topa üçüncü kafayı atmaz")
	game.leave_kat()


## Büfenin altındaki sistem: tat, lezzet, sıra, kargo, evrim, kaynaşma, son alet; hat kayda yazılır, F2 hazır hatları çalışır.
func _test_hat() -> void:
	fresh(W3Progress.COINS)
	var p := game.progress
	p.hatch_open = true
	p.boss_wins = 1
	var dex: Array = W3Kats.fact("bufe", "DEX").map(func(item: Dictionary) -> String: return item.id)
	for recipe: Dictionary in Hat.RECIPES:
		check(str(recipe.id).begins_with("huy_") or recipe.id in dex, recipe.id + ": DEX satırı var")
	for kind: String in Hat.TOOLS:
		var row: Dictionary = Hat.TOOLS[kind]
		var line: Dictionary = Hat.RECIPES.filter(func(recipe: Dictionary) -> bool: return recipe.id == "evrim_" + kind)[0]
		check(kind in dex and _plain(line.how).contains(_plain(W3Kats.row("bufe", row.up).name)) and _plain(line.how).contains(_plain(row.name)), kind + ": evrim tarifi doğru alet ve geliştirmeyi yazar")
		check(_plain(Hat.RECIPES[Hat.ORDER.find(row.tat)].how).contains(_plain(row.name)), kind + ": tadının satırında yazılı")
	for tat: String in Hat.ORDER:
		check(Hat.TOOLS.values().filter(func(row: Dictionary) -> bool: return row.tat == tat).size() == 2, tat + ": iki aleti var")
	game.enter_kat(game.rooms[W3Progress.room_index("bufe")])
	var kat: Node2D = game.kat
	var hat: RefCounted = kat.hat
	check(Hat.chain_of(hat.line) == ["aci", "tatli"], "başta iki alet hazır, ilk tabak lezzetli gider")
	# Bir hattı kurar, tabağı yollar, varınca yolculuğu döndürür.
	var crew := func(kinds: Array) -> void:
		for i in 5:
			hat.line[i] = Hat.make(kinds[i]) if i < kinds.size() and kinds[i] != "" else {}
	var seat_all := func() -> Array:
		kat._line.clear()
		hat.rides.clear()
		hat.boxes = 0
		hat.till = 99
		kat._event = {}
		kat._event_next = 99.0
		for seat in 3:
			var guest: Dictionary = kat._come(0, seat, 2)
			guest.x = kat._seat_x(seat)
			guest.state = "bekler"
			guest.love = ""
		return kat._line
	var ride := func(copy := false) -> Dictionary:
		var guest: Dictionary = seat_all.call()[1]
		hat.send(guest, 1.0, true, hat._plain_items(guest), Vector2(262, 264), 0, copy)
		var one: Dictionary = hat.rides[0] if not hat.rides.is_empty() else {}
		for i in 240:
			if hat.rides.is_empty():
				break
			game.tick_kat(STEP)
		check(hat.rides.is_empty(), "tabak müşteriye varır")
		return one
	# Altı lezzet, iki yönde de; dört çift.
	for a: String in Hat.TOOLS:
		for b: String in Hat.TOOLS:
			if a == b or "tup" in [a, b] or "blender" in [a, b]:
				continue
			crew.call([a, b])
			var done: Dictionary = ride.call()
			var one: String = Hat.TOOLS[a].tat
			var two: String = Hat.TOOLS[b].tat
			check(done.tats == [one, two], "%s, %s: tatlar sırayla gelir" % [a, b])
			if one != two:
				check(done.lez.has(Hat.pair(one, two)) and p.dex.has("bufe:lez_" + Hat.FLAVORS[Hat.pair(one, two)].id), "%s + %s: lezzet yazılır" % [one, two])
	for kinds: Array in [["kart", "kart"], ["fan", "kavanoz"], ["fare", "fare"], ["buzluk", "yazici"]]:
		crew.call(kinds)
		ride.call()
		check(p.dex.has("bufe:cift_" + Hat.TOOLS[kinds[0]].tat), "çift yazılır: " + str(kinds))
	# GURME TADIM: yalnız eldeki tatlardan ister; o lezzet kargoyu üç sayar, başkası bir.
	var gourmet: Dictionary = kat.EVENTS.filter(func(item: Dictionary) -> bool: return item.id == "gurme")[0]
	crew.call(["kart", "", "fan", "fare"])
	for i in 40:
		kat._start_event(gourmet)
		check(kat._gurme in ["aci+tatli", "aci+eksi", "tatli+eksi"], "gurme eldeki tatlardan ister: " + kat._gurme)
	crew.call(["kart", "tup"])
	check(hat.can_make().is_empty(), "tek tatla lezzet istenmez")
	for wanted: String in ["aci+tatli", "eksi+tuzlu"]:
		crew.call(["kart", "fan"])
		var eater: Dictionary = seat_all.call()[1]
		kat._start_event(gourmet)
		kat._gurme = wanted
		hat.send(eater, 1.0, true, hat._plain_items(eater), Vector2(262, 264), 0, false)
		for i in 240:
			if hat.rides.is_empty():
				break
			game.tick_kat(STEP)
		check(hat.till == (96 if wanted == "aci+tatli" else 98), "gurme kargosu: %s, kalan %d" % [wanted, hat.till])
	kat._line.clear()
	for i in 60 * 16:
		kat._step_event(STEP)
		if kat._event.is_empty():
			break
	check(kat._event.is_empty() and kat._gurme == "", "gurme gidince istek silinir")
	# Sıraya bakan aletler.
	crew.call(["tup", "fan"])
	check(ride.call().tats == ["aci", "tatli", "tatli"], "Yangın Tüpü sonrakini iki kere çalıştırır")
	crew.call(["fan", "tup"])
	check(ride.call().tats == ["tatli", "aci"], "Yangın Tüpü sonda işe yaramaz: sıra önemli")
	crew.call(["kart", "blender"])
	check(ride.call().tats == ["aci", "eksi", "aci"], "Blender önceki tadı tekrarlar")
	crew.call(["blender"])
	check(ride.call().tats == ["eksi"], "Blender başta yalnız kendi tadını verir")
	# Tabaklar.
	crew.call(["kart", "fan", "fare", "buzluk"])
	ride.call()
	check(p.dex.has("bufe:tabak_dort") and not p.dex.has("bufe:tabak_hepsi"), "dört tat: DÖRT MEVSİM")
	crew.call(["kart", "kart", "kart", "kart"])
	ride.call()
	check(p.dex.has("bufe:tabak_saf"), "aynı dört tat: TEK DERT")
	kat.demo("hepsi")
	check(ride.call().lez.size() == 6 and p.dex.has("bufe:tabak_hepsi"), "altı lezzet: HER ŞEY DAHİL")
	# Aletsiz hat eskisi gibi hemen servis eder; coşkuda da kimse açıkta kalmaz.
	crew.call([])
	var served: int = kat._served
	ride.call()
	check(kat._served > served, "hat boşken tabak doğrudan gider")
	# Yoldaki müşteri beklerken sabrı bitmez, sevdiği tat daha çok öder.
	crew.call(["kart"])
	var guest: Dictionary = seat_all.call()[1]
	hat.send(guest, 1.0, true, hat._plain_items(guest), Vector2(262, 264))
	check(guest.state == "yolda" and not kat._waiting(guest), "tabağı yolda olan müşteriye ikinci tabak gitmez")
	guest.love = "aci"
	var loved := [["tatli"], ["aci"], ["aci", "aci", "aci", "aci"]].map(func(tats: Array) -> float: return hat._love({"tats": tats}, guest))
	check(loved[0] == 1.0 and loved[1] > 1.1 and loved[2] > loved[1] and loved[2] < 1.6, "sevdiği tadı bulan çok öder, üç kereden fazlası sayılmaz")
	# Bağımlı müşteri bir tabak daha ister, yalnız bir kez.
	crew.call(["fan", "buzluk"])
	var fan: Dictionary = seat_all.call()[1]
	for i in 2:
		hat.send(fan, 1.0, true, hat._plain_items(fan), Vector2(262, 264))
		for n in 60:
			game.tick_kat(STEP)
		check(fan.state == ("bekler" if i == 0 else "gider") or fan.state == "gider" and i == 1, "bağımlı %d. tabak" % (i + 1))
	# Yer değiştirme ve ters çevirme: gerçek tıklamayla.
	crew.call(["kart", "fan"])
	for i: int in [0, 3]:
		check(hat.click(hat.slot_at(i)), "alete tıklanır")
	check(hat.line[0].is_empty() and hat.line[3].kind == "kart" and p.mutfak[3][0] == "kart", "alet boş yere taşınır, kayda yazılır")
	crew.call(["aci+tatli"])
	hat.click(hat.slot_at(0))
	hat.click(hat.slot_at(0))
	check(Hat.tats_of(hat.line[0]) == ["tatli", "aci"] and hat.lifted < 0, "kaynaşmış alet ters çevrilir")
	# Kaynaşma: her çift; Sv.1 kaynaşmaz, tat sırası korunur.
	for a: String in Hat.TOOLS:
		for b: String in Hat.TOOLS:
			crew.call([a])
			if a == b:
				hat.place(b, 0)
				check(hat.line[0].kind == a and hat.line[0].lv == 2, a + ": aynısı büyütür")
				continue
			check(hat.what_if(b, hat.line[0]) == "sil", a + " Sv.1 kaynaşmaz")
			hat.line[0].lv = 2
			hat.place(b, 0)
			var one: String = Hat.TOOLS[a].tat
			var two: String = Hat.TOOLS[b].tat
			if one == two:
				check(hat.line[0].kind == b, "%s + %s: aynı tat kaynaşmaz" % [a, b])
			else:
				check(hat.line[0].kind == Hat.pair(one, two) and Hat.tats_of(hat.line[0]) == [one, two] and p.dex.has("bufe:kay_" + Hat.pair(one, two)), "%s + %s: kaynaşır, sırası %s %s" % [a, b, one, two])
				hat.place(a, 0)
				check(hat.line[0].lv == 2, "kaynaşmış alet kendi tadıyla beslenir")
	# Ustalık ve evrim: çalışarak Sv.3, sonra geliştirme.
	for kind: String in Hat.TOOLS:
		p.boards.erase("bufe:" + str(Hat.TOOLS[kind].up))
		crew.call([kind])
		hat.line[0].xp = Hat.XP_AT[1] - 1
		ride.call()
		check(hat.line[0].lv == 2, kind + ": çalıştıkça ustalaşır")
		hat.line[0].lv = 3
		hat.evolve()
		var early: bool = hat.line[0].evo
		p.boards["bufe:" + str(Hat.TOOLS[kind].up)] = Hat.NEED
		hat.evolve()
		check(not early and hat.line[0].evo and p.dex.has("bufe:evrim_" + kind), kind + ": evrimleşir")
		ride.call()
		p.boards.erase("bufe:" + str(Hat.TOOLS[kind].up))
	# Son alet: her ikili, kart ilk sırada gelir, bir yer boşalır.
	var mixes: Array = Hat.MIXES.keys()
	for i in mixes.size():
		for j in range(i + 1, mixes.size()):
			crew.call(["kart", mixes[i], "fan", mixes[j]])
			hat.boxes = 1
			hat.open()
			var last := Hat.last_of(mixes[i], mixes[j])
			check(hat.offer[0] == last and hat.offer.size() == 3, "%s ile %s: %s kartı" % [mixes[i], mixes[j], last])
			hat.offer_age = 1.0
			kat.pad.digit = 1
			game.tick_kat(STEP)
			check(hat.line[1].kind == last and hat.line[3].is_empty() and hat.boxes == 1 and p.dex.has("bufe:son_" + last), last + ": iki alet tek olur, yeni kargo gelir")
	for last: String in Hat.LASTS:
		crew.call([last, "kart"])
		seat_all.call()
		var had := p.earned[W3Progress.room_index("bufe")]
		for n in 7:
			ride.call()
		if last == "sef":
			seat_all.call()
			var before: int = hat.landed
			for n in 60 * 5:
				game.tick_kat(STEP)
			check(hat.landed > before, "Yapay Şef kendi tabağını yollar")
		check(p.earned[W3Progress.room_index("bufe")] > had, last + ": çalışır")
	# Kargo: servisle gelir, [F] açar, acele rakam kart seçmez, yenileme bir kez, sağ tık iade.
	crew.call(["kart"])
	seat_all.call()
	hat.till = 1
	hat._opened = 3
	hat.send(kat._line[0], 1.0, true, [], Vector2(262, 264))
	for i in 60:
		game.tick_kat(STEP)
	check(hat.boxes == 1 and hat.offer.is_empty(), "kargo servisle gelir, kendiliğinden araya girmez")
	kat.pad.fill = true
	game.tick_kat(STEP)
	check(hat.offer.size() == 3 and not kat.wild_ready(), "[F] kargoyu açar, mutfak durur")
	kat.pad.digit = 1
	game.tick_kat(STEP)
	check(hat.hold == "", "acele basılan rakam kart seçmez")
	for i in 2:
		hat.offer_age = 1.0
		kat.pad.fill = true
		game.tick_kat(STEP)
	check(hat.rolls == 0 and hat.offer.size() == 3, "kargo bir kez yenilenir")
	hat.offer_age = 1.0
	kat.pad.digit = 2
	game.tick_kat(STEP)
	var held: String = hat.hold
	hat.offer_age = 1.0
	kat.pad.alt = true
	game.tick_kat(STEP)
	check(held != "" and hat.hold == "" and hat.offer.size() == 3, "sağ tık kartlara döner")
	hat.offer_age = 1.0
	kat.pad.alt = true
	game.tick_kat(STEP)
	check(hat.offer.is_empty() and kat.wild_ready(), "sağ tık kargoyu iade eder")
	# Kayıt.
	crew.call(["blender", "aci+tuzlu", "", "sef"])
	hat.line[0].lv = 4
	hat.line[0].evo = true
	hat.line[1].flip = true
	game.leave_kat()
	var again := W3Progress.new()
	again.on_disk = false
	again.restore(JSON.parse_string(JSON.stringify(p.state())))
	p.mutfak = again.mutfak
	game.enter_kat(game.rooms[W3Progress.room_index("bufe")])
	var back: Array = game.kat.hat.line
	check(back[0].kind == "blender" and back[0].lv == 4 and back[0].evo and back[1].flip and back[2].is_empty() and back[3].kind == "sef", "kurduğun hat geri gelir")
	for bad: Array in [[], [1, 2], [[], [], [], [], []], [["yok", 1, 1, false, false], [], [], [], []], [["kart", "x", null, 2, 3], [], [], [], [], []]]:
		game.leave_kat()
		p.mutfak = bad
		game.enter_kat(game.rooms[W3Progress.room_index("bufe")])
		check(game.kat.hat.line.size() == 5 and Hat.chain_of(game.kat.hat.line) == ["aci", "tatli"], "bozuk hat kaydı yeni hat kurar")
	# KATALOG ve F2.
	var book := W3KatalogUI.new()
	book.game = game
	var rows := book._list_tarif().filter(func(row: Dictionary) -> bool: return str(row.sub).contains("BÜFE"))
	check(rows.size() == Hat.RECIPES.size() and rows.all(func(row: Dictionary) -> bool: return row.got), "bütün büfe tarifleri bulunabilir")
	book.free()
	var panel: Node = load("res://scripts/w3/w3_dene_ui.gd").new()
	panel.game = game
	game.add_child(panel)
	check(panel.events_of("bufe").size() + panel.demos_of("bufe").size() <= panel.EVENT_SLOTS * 2, "büfe: hazır hatlar panelin iki sayfasına sığar")
	for item: Dictionary in panel.demos_of("bufe") + [{"id": "kart", "run": "tarif:kart"}, {"id": "sira", "run": "tarif:sira"}]:
		panel.run("bufe", item.run)
		for i in 60 * 4:
			if panel._due.is_empty():
				break
			game.tick_kat(STEP)
			panel._process(STEP)
		check(panel._due.is_empty(), "F2 hazır hat: " + str(item.id))
		check(item.id != "kart" or game.kat.hat.offer.any(func(kind: String) -> bool: return game.kat.hat.line.any(func(tool: Dictionary) -> bool: return game.kat.hat.what_if(kind, tool) == "kaynas")), "F2: kaynaşacak alet elde")
		for i in 60 * 6:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
	panel.restore()


## Poligonun altındaki sistem: numara, şarjör, özel atış, ustalık, evrim, koli bandı, son silah; kılıf kayda yazılır, F2 hazır kılıfları çalışır.
func _test_kilif() -> void:
	fresh(W3Progress.COINS)
	var p := game.progress
	p.hatch_open = true
	p.boss_wins = 1
	var room := W3Progress.room_index("poligon")
	var dex: Array = W3Kats.fact("poligon", "DEX").map(func(item: Dictionary) -> String: return item.id)
	for recipe: Dictionary in Dolap.RECIPES:
		check(str(recipe.id).begins_with("huy_") or recipe.id in dex, recipe.id + ": DEX satırı var")
	for kind: String in Dolap.GUNS:
		var row: Dictionary = Dolap.GUNS[kind]
		var line: Dictionary = Dolap.RECIPES.filter(func(recipe: Dictionary) -> bool: return recipe.id == "evrim_" + kind)[0]
		check(kind in dex and _plain(line.how).contains(_plain(W3Kats.row("poligon", row.up).name)) and _plain(line.how).contains(_plain(row.name)), kind + ": evrim tarifi doğru silah ve geliştirmeyi yazar")
		check(_plain(Dolap.RECIPES[Dolap.ORDER.find(row.cins)].how).contains(_plain(row.name)), kind + ": cinsinin satırında yazılı")
	for cins: String in Dolap.ORDER:
		check(Dolap.GUNS.values().filter(func(row: Dictionary) -> bool: return row.cins == cins).size() == 2, cins + ": iki silahı var")
		check(Dolap.TRICKS.values().filter(func(row: Dictionary) -> bool: return row.cins == cins).size() == 3, cins + ": üç numarası var")
	for id: String in Dolap.TRICKS:
		check(Dolap.RECIPES.any(func(recipe: Dictionary) -> bool: return recipe.id == "num_" + id and recipe.how == Dolap.TRICKS[id].how), id + ": numara katalogda aynı yazılı")
	game.enter_kat(game.rooms[room])
	var kat: Node2D = game.kat
	var dolap: RefCounted = kat.dolap
	check(dolap.tool().kind == "zimba" and dolap.belt[1].is_empty(), "başta yalnız zımba var")
	# Boş salon: olay, dalga ve balon karışmasın.
	var calm := func() -> void:
		kat.foes.clear()
		kat.bullets.clear()
		kat.shots.clear()
		kat.event = -1
		kat.event_wait = 99.0
		kat.wave_rest = 99.0
		kat.hearts = 3
		kat.down = 0.0
		kat.safe = 99.0
		kat.roll = 0.0
		dolap.boxes = 0
		dolap.offer.clear()
		dolap.show_left = 0.0
		dolap.mag.clear()
		dolap._acts.clear()
		dolap._booms.clear()
		dolap._pulls.clear()
		dolap._rest.clear()
		dolap._gap = 0.0
		dolap._heads = 0
		dolap.last_trick = ""
		dolap.slow = 0.0
		for key: String in dolap._since:
			dolap._since[key] = 99.0
		kat.pad.fire = false
	var put := func(kind: String, x: float, z: float) -> Object:
		var foe: Object = kat._spawn(kind)
		foe.x = x
		foe.y = 0.0
		foe.z = z
		foe.sunk = 0.0
		foe.roof = false
		return foe
	# Vurulan slop oyuncunun mermisiyle devrilir.
	var shoot := func(foe: Object, head := false) -> void:
		dolap.direct = true
		kat._hurt(foe, foe.hp + 1.0, head)
		dolap.direct = false
	# On iki numara, her biri kendi yoluyla.
	for id: String in Dolap.TRICKS:
		calm.call()
		var foe: Object = put.call("cikti", 0.0, 3.0)
		match id:
			"kafa":
				shoot.call(put.call("cikti", 100.0, 3.0), true)
				dolap._since["cifte"] = 99.0
				check(dolap.mag.is_empty(), "tek kafa yetmez")
				shoot.call(foe, true)
			"uzak":
				foe.z = 6.0
				shoot.call(foe)
			"siper":
				kat.px = kat.COVERS_AT[1]
				for i in 40:
					game.tick_kat(STEP)
				foe = put.call("cikti", 0.0, 3.0)
				shoot.call(foe)
			"iade":
				var bullet := {"x": 0.0, "y": 60.0, "z": 2.0, "vx": 0.0, "vy": 0.0, "vz": -1.0, "owner": foe, "mine": false, "wool": false}
				kat.bullets.append(bullet)
				kat._deflect(bullet)
				shoot.call(foe)
			"hava":
				shoot.call(put.call("yarasa", 0.0, 3.0))
			"kilpayi":
				kat.px = 0.0
				kat.bullets.append({"x": 45.0, "y": 60.0, "z": 1.03, "vx": 0.0, "vy": 0.0, "vz": -2.0, "owner": foe, "mine": false, "wool": false})
				for i in 3:
					game.tick_kat(STEP)
				shoot.call(foe)
			"cifte":
				shoot.call(put.call("cikti", 100.0, 3.0))
				check(dolap.mag.is_empty(), "sıradan vuruş numara değildir")
				shoot.call(foe)
			"takla":
				kat.roll_wait = 0.0
				kat.pad.dash = true
				game.tick_kat(STEP)
				check(kat.roll > 0.0, "takla atılır")
				game.tick_kat(STEP)
				shoot.call(foe)
			"el":
				dolap.belt[1] = Dolap.make("yazici")
				kat.pad.fill = true
				game.tick_kat(STEP)
				check(dolap.tool().kind == "yazici", "[F] sıradaki silaha geçer")
				shoot.call(foe)
				dolap.belt[1] = {}
				dolap.held = 0
			"toplu":
				for i in 3:
					put.call("cikti", -60.0 + 60.0 * i, 3.0)
				kat._blast(0.0, 3.0, 300.0, 999.0)
			"varil":
				shoot.call(put.call("varil", 60.0, 3.0))
			"kavga":
				foe.fight = 2.0
				shoot.call(foe)
		check(dolap.last_trick == id and dolap.mag == [Dolap.TRICKS[id].cins] and p.dex.has("poligon:num_" + id), "%s: numara sayılır (%s)" % [id, dolap.last_trick])
		dolap._gap = 0.0
		dolap._rest.clear()
		check(not dolap.trick(id, Vector2(320, 180)), id + ": aynısı üst üste sayılmaz")
	kat.px = 0.0
	# On özel atış: şarjörden çıkar, slop devirir, kendi kendini doldurmaz.
	for a: String in Dolap.ORDER:
		for b: String in Dolap.ORDER:
			calm.call()
			for i in 6:
				put.call("cikti", -300.0 + i * 120.0, 3.2 + (i % 3) * 0.6)
			kat.pad.aim = kat._middle(kat.foes[2])
			dolap.mag.assign([a, b])
			dolap._ready_in = 0.0
			var before := p.feat("poligon")
			var made: int = dolap.specials
			var done: int = dolap.tricks
			kat.pad.fire = true
			kat.fire_wait = 0.0
			game.tick_kat(STEP)
			kat.pad.fire = false
			var id: String = Dolap.SPECIALS[Dolap.pair(a, b)].id
			check(dolap.specials == made + 1 and dolap.last_special == id and dolap.mag.is_empty() and p.dex.has("poligon:atis_" + id), "%s + %s: %s" % [a, b, id])
			for i in 60 * 7:
				kat.wave_rest = 99.0
				game.tick_kat(STEP)
			check(dolap._acts.is_empty() and dolap.tricks == done, id + ": biter, numara doğurmaz")
			check(id == "mola" or p.feat("poligon") > before, id + ": slop devirir")
	# Mola slop'u yavaşlatır.
	calm.call()
	var slowed := []
	for on: float in [0.0, 9.0]:
		dolap.slow = on
		var foe: Object = put.call("cikti", 0.0, 6.0)
		for i in 30:
			game.tick_kat(STEP)
		slowed.append(6.0 - foe.z)
		kat.foes.clear()
	check(slowed[1] < slowed[0] * 0.5 and slowed[1] > 0.0, "ÇAY MOLASI slop'u yavaşlatır")
	# Her silah gerçekten vurur.
	for row: Array in Dolap.GUNS.keys().map(func(kind: String) -> Array: return [kind, false]) + Dolap.GUNS.keys().map(func(kind: String) -> Array: return [kind, true]) + (Dolap.MIXES.keys() + Dolap.LASTS.keys()).map(func(kind: String) -> Array: return [kind, false]):
		calm.call()
		dolap.belt.assign([Dolap.make(row[0], 2, row[1]), {}, {}])
		dolap.held = 0
		var before := p.feat("poligon")
		for i in 60 * 5:
			kat.wave_rest = 99.0
			dolap.mag.clear()
			if kat.foes.size() < 4:
				put.call("cikti", randf_range(-200, 200), randf_range(3.0, 4.5))
			kat.pad.aim = kat._middle(kat.foes[0])
			kat.pad.fire = true
			game.tick_kat(STEP)
		check(p.feat("poligon") > before + 1.0, "%s%s: slop devirir (%d)" % [row[0], "!" if row[1] else "", p.feat("poligon") - before])
		check(int(dolap.tool().xp) > Dolap.XP_AT[1], str(row[0]) + ": vurdukça ustalaşır")
	# Ustalık ve evrim.
	for kind: String in Dolap.GUNS:
		calm.call()
		p.boards.erase("poligon:" + str(Dolap.GUNS[kind].up))
		dolap._seen_lv = 99
		dolap.belt.assign([Dolap.make(kind), {}, {}])
		dolap.tool().xp = Dolap.XP_AT[1] - 1
		shoot.call(put.call("cikti", 0.0, 3.0))
		check(dolap.tool().lv == 2, kind + ": seviye atlar")
		dolap.tool().lv = 3
		dolap.evolve()
		var early: bool = dolap.tool().evo
		p.boards["poligon:" + str(Dolap.GUNS[kind].up)] = Dolap.NEED
		dolap.evolve()
		check(not early and dolap.tool().evo and p.dex.has("poligon:evrim_" + kind), kind + ": evrimleşir")
		p.boards.erase("poligon:" + str(Dolap.GUNS[kind].up))
	# Balon: üç silah gelir, basılı tetik seçmez, vurulan silah alınır, bir kez yenilenir, sağ tık geri çevirir.
	calm.call()
	dolap.belt.assign([Dolap.make("zimba"), {}, {}])
	dolap.held = 0
	dolap._seen_lv = 0
	p.boards["poligon:silah"] = 1
	kat.wave_rest = 0.3
	dolap._box_age = 9.0
	game.tick_kat(STEP)
	check(dolap.offer.size() == 3 and not kat.wild_ready(), "SİLAH DOLABI alınca balon iner, salon durur")
	var frozen: Object = put.call("cikti", 0.0, 4.0)
	kat.pad.fire = true
	kat.pad.tap = true
	kat.pad.aim = dolap.card_area(0).get_center()
	game.tick_kat(STEP)
	check(dolap.offer.size() == 3 and frozen.z == 4.0, "balon iner inmez yapılan tık sayılmaz")
	for i in 60:
		kat.pad.fire = true
		game.tick_kat(STEP)
	check(dolap.offer.size() == 3, "basılı tutulan tetik balon seçmez")
	for i in 2:
		kat.pad.fill = true
		game.tick_kat(STEP)
		dolap.offer_age = 1.0
	check(dolap.rolls == 0 and dolap.offer.size() == 3, "balonlar bir kez yenilenir")
	dolap.offer.assign([{"kind": "tost"}, {"kind": "zimba"}, {"kind": "faks"}])
	kat.pad.tap = true
	kat.pad.aim = dolap.card_area(0).get_center()
	game.tick_kat(STEP)
	check(dolap.offer.is_empty() and dolap.tool().kind == "tost" and dolap.belt[1].kind == "tost" and kat.wild_ready(), "vurulan balon boş kılıfa girer")
	dolap.take({"kind": "zimba"})
	check(dolap.belt[0].lv == 2, "aynı silah büyür")
	dolap.boxes = 1
	kat.wave_rest = 0.3
	dolap._box_age = 9.0
	game.tick_kat(STEP)
	dolap.offer_age = 1.0
	kat.pad.alt = true
	game.tick_kat(STEP)
	check(dolap.offer.is_empty() and dolap.belt[2].is_empty(), "sağ tık balonları geri çevirir")
	# YÖNETMEN GELDİ: yapılabilir bir numara ister, yapılınca şarjör dolar ve atış BÜYÜK çıkar.
	calm.call()
	var director: int = kat.EVENTS.find_custom(func(item: Dictionary) -> bool: return item.id == "yonetmen")
	for i in 60:
		dolap.last_trick = ["uzak", "kafa", "siper", "takla"][i % 4]
		kat._start_event(director)
		check(kat.dir_trick in ["uzak", "kafa", "siper", "takla"] and kat.dir_trick != dolap.last_trick, "yönetmen yapılabilir numara ister: " + kat.dir_trick)
	put.call("yarasa", 0.0, 3.0)
	var asked := {}
	for i in 80:
		asked[kat.wish()] = true
	check(asked.has("hava"), "uçan varken onu da ister")
	calm.call()
	kat._start_event(director)
	kat.dir_trick = "hava"
	kat._step_event(STEP)
	check(kat.dir_trick != "hava", "uçan kalmayınca istek değişir")
	kat.dir_trick = "uzak"
	dolap.belt.assign([Dolap.make("tost"), {}, {}])
	dolap.held = 0
	dolap._since["takla"] = 0.0
	shoot.call(put.call("cikti", 0.0, 6.0))
	check(dolap.last_trick == "uzak" and dolap.mag == (["keskin", "keskin"] as Array[String]) and kat.dir_trick != "uzak", "istenen numara öne geçer, şarjörü tek seferde doldurur, yenisi istenir")
	dolap.release(Vector2(320, 180))
	check(dolap._acts[-1].big > 1.0 and not dolap.dir_big, "yönetmenin atışı BÜYÜK çıkar, yalnız bir kez")
	calm.call()
	kat._start_event(director)
	kat.dir_trick = "uzak"
	dolap._since["takla"] = 0.0
	shoot.call(put.call("cikti", 0.0, 3.0))
	check(dolap.mag.size() == 1 and not dolap.dir_big and kat.dir_trick == "uzak", "başka numara isteği bitirmez")
	for i in 60 * 15:
		kat._step_event(STEP)
		if kat.event < 0:
			break
	check(kat.event < 0 and kat.dir_trick == "", "yönetmen gidince istek silinir")
	# Koli bandı: her silah çifti.
	for a: String in Dolap.GUNS:
		for b: String in Dolap.GUNS:
			if a == b:
				continue
			calm.call()
			dolap.belt.assign([Dolap.make(a, 2), Dolap.make(b, 1), {}])
			check(dolap.plans().is_empty(), a + ": Sv.1 silah bantlanmaz")
			dolap.belt[1].lv = 2
			var same: bool = Dolap.GUNS[a].cins == Dolap.GUNS[b].cins
			check(dolap.plans().is_empty() == same, "%s + %s: ayrı cins bantlanır" % [a, b])
			if same:
				continue
			dolap.deal()
			check(dolap.offer[0].kind == "bant" and dolap.offer.size() == 3, "bant balonu ilk sırada")
			dolap.take(dolap.offer[0])
			var key := Dolap.pair(Dolap.GUNS[a].cins, Dolap.GUNS[b].cins)
			check(dolap.belt[0].kind == key and dolap.belt[1].is_empty() and p.dex.has("poligon:kay_" + key), "%s + %s: %s" % [a, b, key])
			check(dolap.what_if(a).act == "koy", "boş kılıf önce dolar")
	var mixes: Array = Dolap.MIXES.keys()
	for i in mixes.size():
		for j in range(i + 1, mixes.size()):
			calm.call()
			dolap.belt.assign([Dolap.make("zimba"), Dolap.make(mixes[i], 2), Dolap.make(mixes[j], 2)])
			dolap.deal()
			dolap.take(dolap.offer[0])
			var last := Dolap.last_of(mixes[i], mixes[j])
			check(dolap.belt[1].kind == last and dolap.belt[2].is_empty() and p.dex.has("poligon:son_" + last), "%s ile %s: %s" % [mixes[i], mixes[j], last])
	# Dolu kılıf: besler ya da en zayıfın yerine geçer.
	calm.call()
	dolap.belt.assign([Dolap.make("zimba"), Dolap.make("seken+patlak"), Dolap.make("tost", 3)])
	check(dolap.what_if("koyun") == {"act": "besle", "slot": 1}, "bantlı silah kendi cinsiyle büyür")
	check(dolap.what_if("yazici") == {"act": "degis", "slot": 0}, "yer yoksa en zayıf silah gider")
	# Kayıt.
	dolap.belt.assign([Dolap.make("modem", 4, true), {}, Dolap.make("projektor", 2)])
	dolap.held = 2
	game.leave_kat()
	var again := W3Progress.new()
	again.on_disk = false
	again.restore(JSON.parse_string(JSON.stringify(p.state())))
	p.silahlik = again.silahlik
	game.enter_kat(game.rooms[room])
	var back: Array = game.kat.dolap.belt
	check(back[0].kind == "modem" and back[0].lv == 4 and back[0].evo and back[1].is_empty() and back[2].kind == "projektor" and game.kat.dolap.held == 2, "kılıf geri gelir")
	for bad: Array in [[], [1, 2], [[], [], [], [0, 0, 0]], [["yok", 1, 1, false], [], [], [0, 0, 0]], [["zimba", 1, 1, false], [], [], "x"], [["zimba", 1], [], [], [0, 0, 0]]]:
		game.leave_kat()
		p.silahlik = bad
		game.enter_kat(game.rooms[room])
		check(game.kat.dolap.belt.size() == 3 and game.kat.dolap.tool().kind == "zimba", "bozuk kılıf kaydı zımbayla başlar")
	game.leave_kat()
	p.silahlik = [["zimba", "x", null, 7], [], [], [2, 0, 99]]
	game.enter_kat(game.rooms[room])
	check(game.kat.dolap.held == 0 and game.kat.dolap.tool().lv == 1 and game.kat.dolap.boxes <= Dolap.MOST_BOXES, "yanlış sayılar sınırına çekilir")
	# KATALOG ve F2.
	var book := W3KatalogUI.new()
	book.game = game
	for kind: String in Dolap.GUNS:
		p.dex["poligon:" + kind] = 1
	var rows := book._list_tarif().filter(func(row: Dictionary) -> bool: return str(row.sub).contains("POLİGON"))
	check(rows.size() == Dolap.RECIPES.size() and rows.all(func(row: Dictionary) -> bool: return row.got), "bütün poligon tarifleri bulunabilir")
	book.free()
	var panel: Node = load("res://scripts/w3/w3_dene_ui.gd").new()
	panel.game = game
	game.add_child(panel)
	check(panel.events_of("poligon").size() + panel.demos_of("poligon").size() <= panel.EVENT_SLOTS * 2, "poligon: hazır kılıflar panelin iki sayfasına sığar")
	for item: Dictionary in panel.demos_of("poligon") + [{"id": "bant", "run": "tarif:bant"}, {"id": "numara", "run": "tarif:numara"}, {"id": "balon", "run": "tarif:balon"}]:
		panel.run("poligon", item.run)
		for i in 60 * 4:
			if panel._due.is_empty():
				break
			game.tick_kat(STEP)
			panel._process(STEP)
		check(panel._due.is_empty(), "F2 hazır kılıf: " + str(item.id))
		check(item.id != "bant" or game.kat.dolap.offer[0].kind == "bant", "F2: koli bandı balonda")
		for i in 60 * 8:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
	panel.restore()


## SALON YÜRÜYOR: seriyle başlar, üç koridordan geçer, can almaz, kendi kendine biter; çemberi yalnız özel atış kırar.
func _test_kilif_yol() -> void:
	fresh(W3Progress.COINS)
	var p := game.progress
	p.hatch_open = true
	p.boss_wins = 1
	var room := W3Progress.room_index("poligon")
	game.enter_kat(game.rooms[room])
	var kat: Node2D = game.kat
	var yol: RefCounted = kat.yol
	# Robot sıradan oyunda 90 saniye içinde görür.
	var seen := -1.0
	for i in 60 * 90:
		kat.bot(STEP)
		game.tick_kat(STEP)
		if yol.active:
			seen = i * STEP
			break
	check(seen > 15.0, "salon ilk 90 saniyede yürür (%.0f. sn)" % seen)
	yol.stop()
	kat.dolap.put_off()
	# Süre dolsa da seri yoksa başlamaz: boş duran kat yürümez.
	kat.event = -1
	kat.event_wait = 999.0
	kat.boss_on = false
	kat.wave_rest = 0.0
	kat.down = 0.0
	kat.chain = 0.0
	kat.pad.fire = false
	yol.wait = -99.0
	yol.step(STEP)
	check(not yol.active, "seri yokken salon yürümez")
	kat.chain = yol.STREAK
	yol.step(STEP)
	check(yol.active and not kat.wild_ready(), "seri varken yürür, çılgınlık bekler")
	# Hiç dokunmadan: üç koridor sırayla geçer, mermi can almaz, usta sıkılıp yol verir, para gelmez.
	kat.hearts = 2
	# Kurtarılmış yardımcı kendi vurur, boş durmayı bozmasın.
	kat.pals.clear()
	var earned: float = p.earned[room]
	var halls: Array = []
	var boxes: int = kat.dolap.boxes
	var spent := 0.0
	while yol.active and spent < 90.0:
		if int(spent * 60.0) % 60 == 0:
			kat.bullets.append({"x": kat.px, "y": 55.0, "z": 1.2, "vx": 0.0, "vy": 0.0, "vz": -2.0, "owner": null, "mine": false, "wool": false})
		game.tick_kat(STEP)
		spent += STEP
		if yol.active and yol._hall >= 0 and yol._hall not in halls:
			halls.append(yol._hall)
	check(halls == [0, 1, 2, 3] and spent < 65.0, "üç koridor ve usta sırayla, kendi biter (%.0f sn)" % spent)
	check(kat.hearts == 2, "halı yürürken can gitmez")
	check(is_equal_approx(p.earned[room], earned) and kat.dolap.boxes == boxes, "boş durana para ve balon yok (para %+.1f, balon %+d)" % [p.earned[room] - earned, kat.dolap.boxes - boxes])
	check(kat.stones == kat.PLINTHS and not yol.inside() and yol.wait > 20.0, "salon eski yerine döner")
	# Kapalı kapı: ilk mermi açar, içerdeki VURMA YAZIYORDU sayılır.
	kat.dolap.belt.assign([Dolap.make("zimba", 2), {}, {}])
	kat.dolap.held = 0
	yol.start(yol.HALLS[1].at + 0.5)
	yol.props.clear()
	kat.foes.clear()
	var guest: Object = yol._add(yol.dist + 5.0, 330.0, "kabin")
	guest.sunk = 1.0
	guest.peek_z = 0.0
	var cabin := {"kind": "kabin", "x": 330.0, "at": yol.dist + 4.92, "half": 100.0, "tall": 290.0, "open": 0.0, "shut": true, "foe": guest, "tone": 0}
	yol.props.append(cabin)
	check(yol.blocks(kat._at(330.0, 150.0, 4.92), 4.5, 5.2, null) and not cabin.shut and guest.sunk == 0.0, "kapalı kapı mermiyi durdurur ve açılır")
	kat.dolap.mag.clear()
	kat.dolap._gap = 0.0
	kat.dolap._rest.clear()
	kat.dolap.last_trick = ""
	kat.dolap.direct = true
	kat._hurt(guest, guest.hp + 1.0, false)
	kat.dolap.direct = false
	check(kat.dolap.last_trick == "varil" and kat.dolap.mag == ["patlak"], "kapıdan çıkan PATLAK verir")
	# HEDEF USTA: sıradan mermi çember kırmaz, özel atış bir, BÜYÜK iki kırar.
	for big: bool in [false, true]:
		yol.start(yol.WALL_AT - yol.STAND)
		check(yol.facing() and yol.rings == 3, "hedefin karşısında durulur")
		check(yol.blocks(yol.center(), 3.0, 4.0, null) and yol.rings == 3, "sıradan mermi çember kırmaz")
		for i in 90:
			game.tick_kat(STEP)
		var peeks: Array = kat.foes.filter(func(foe: Object) -> bool: return foe.mode == "kenar")
		check(peeks.size() > 0 and peeks.all(func(foe: Object) -> bool: return foe.give.trim_prefix("cins:") in yol.pool()), "kenardan uzananın cinsi kılıftan gelir")
		kat.dolap.mag.clear()
		kat.dolap.direct = true
		kat._hurt(peeks[0], 99999.0, false)
		kat.dolap.direct = false
		check(kat.dolap.mag.size() == 1 and "cins:" + kat.dolap.mag[0] == peeks[0].give, "uzananı vurunca cinsi şarjöre girer")
		kat.dolap.mag.assign(["keskin", "keskin"] if big else ["patlak", "patlak"])
		kat.dolap.release(Vector2(320, 150))
		for i in 40:
			game.tick_kat(STEP)
		check(yol.rings == (1 if big else 2), "BÜYÜK iki çember kırar" if big else "özel atış bir çember kırar")
		if big:
			var had: int = kat.dolap.boxes
			kat.dolap.mag.assign(["keskin", "keskin"])
			kat.dolap.release(Vector2(320, 150))
			for i in 40:
				game.tick_kat(STEP)
			check(yol.opened and kat.dolap.boxes == had + 1 and p.dex.has("poligon:usta"), "usta delinir, silah balonu verir")
			for i in 60 * 4:
				game.tick_kat(STEP)
			check(not yol.active, "delikten geçip salona dönülür")
		yol.stop()


func _plain(words: String) -> String:
	for pair: Array in [["İ", "i"], ["I", "i"], ["ı", "i"], ["Ş", "ş"], ["Ğ", "ğ"], ["Ç", "ç"], ["Ö", "ö"], ["Ü", "ü"]]:
		words = words.replace(pair[0], pair[1])
	return words.to_lower()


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
	# Tempo: sayı geliştirmesi dikleşir, ucubenin fiyatı bundan etkilenmez.
	for data in W3Progress.rooms():
		var tight := data.steep
		var extra := data.dear
		var before := {}
		for tempo: float in [1.0, 2.0]:
			data.steep = tempo
			data.dear = tempo
			for item: Dictionary in W3Kats.board(data.id):
				p.boards[data.id + ":" + str(item.id)] = mini(1, int(item.most) - 1)
				var price := p.row_cost(data.id, item)
				if tempo == 1.0:
					before[item.id] = price
				elif item.get("kind", "") == "u":
					check(price == before[item.id], "%s:%s ucube, tempo fiyatını değiştirmez" % [data.id, item.id])
				elif item.id != "yavru":
					check(price > before[item.id] * 1.9, "%s:%s tempo ile pahalanır" % [data.id, item.id])
		data.steep = tight
		data.dear = extra
		p.boards.clear()
	# Buldok'un patisi: parası yeten ucube, ucuz sayıdan önce gelir.
	var shop := W3TezgahUI.new()
	shop.game = game
	shop.kat = "gol"
	p.feats["gol"] = 999.0
	p.wallet[0] = 1e6
	shop._refresh()
	check(shop._rows[shop._best()].get("kind", "") == "u", "pati alınabilir ucubeyi gösterir")
	p.wallet[0] = 8.0
	check(shop._rows[shop._best()].get("kind", "") != "u", "para azsa pati ucuz olanı gösterir")
	shop.free()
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
	# Hepsi bir anda açılınca yazılar üst üste birikmez (F1 TEZGÂHLAR DOLU).
	p.combos.clear()
	var hud: CanvasLayer = load("res://scripts/w3/w3_hud_ui.gd").new()
	hud.game = game
	game.add_child(hud)
	game.check_combos()
	check(hud._stamp.top == "YENİ KOMBO" and hud._later.size() == 1 and hud._later[0].name == "%d KOMBO DAHA" % (count - 1), "%d kombo iki yazıda biter" % count)
	hud._stamp_age = 99.0
	hud._process(STEP)
	check(hud._later.is_empty() and hud._stamp.top == "BİR ANDA", "özet yazı gösterilir, sıra biter")
	hud._on_event(&"combo", {"name": "A", "text": "", "baki": false})
	hud._on_event(&"full_sheet", {"id": "gol", "pup": true, "prize": 1.0})
	check(hud._later.size() == 2 and hud._later[0].name == "A", "tek gelen kombo kendi adıyla sırada bekler")
	hud.hush()
	check(hud._later.is_empty() and hud._stamp_age > hud.STAMP, "deneme başlarken eski yazılar silinir")
	hud.free()
	p.memories = 60.0
	for form: String in W3Forms.LIST:
		if form == "":
			continue
		p.form = form
		check(p.fresh_combos().size() == W3Progress.COINS, form + ": her katta bir Baki kombosu")


func _test_ust() -> void:
	const Masa := preload("res://scripts/w3/kat/w3_ust_masa.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	var at := W3Progress.room_index("ust")
	var dex: Array = W3Kats.fact("ust", "DEX").map(func(item: Dictionary) -> String: return item.id)
	for recipe: Dictionary in Masa.RECIPES:
		check(str(recipe.id).begins_with("huy_") or recipe.id in dex, recipe.id + ": DEX satırı var")
	for i in 4:
		check(_plain(Masa.RECIPES[20 + i].how).contains(_plain(W3Kats.row("ust", Masa.NEED[i]).name)), Masa.NEED[i] + ": evrim tarifi doğru geliştirmeyi yazar")
	for i in 6:
		check(str(Masa.RECIPES[24 + i].how).contains(" %d canlı" % Masa.GLUE) and Masa.PAIRS[i][0] + Masa.PAIRS[5 - i][0] >= 0 and range(4).all(func(n: int) -> bool: return n in Masa.PAIRS[i] + Masa.PAIRS[5 - i]), "yapışma tarifi doğru sayıyı yazar, karşısı dört dünyayı tamamlar: %d" % i)
	for i in 2:
		check(str(Masa.RECIPES[2 + i].how).begins_with("%d canlı" % Masa.OPEN_AT[2 + i]), "pencerenin açılma sayısı doğru yazılı: %d" % i)
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	check(kat.windows.size() == 2 and kat.menu == [0], "ilk masada iki pencere ve tek istek var")
	var hold := func(from: Vector2, to: Vector2, calm: int) -> void:
		for i in 14 + calm:
			kat.pad.clear()
			kat.pad.aim = from.lerp(to, minf(1.0, i / 13.0))
			kat.pad.tap = i == 0
			kat.pad.fire = true
			kat.step(STEP)
		kat.pad.clear()
		kat.pad.aim = to
		kat.step(STEP)
	var alone := func() -> void:
		kat.critters.clear()
		kat._spawn_wait = 99.0
		kat._event_next = 99.0
	# Sürükle: ince binerse şerit, çok binerse geniş.
	alone.call()
	kat.windows[0].at = Vector2(200, 180)
	kat.windows[1].at = Vector2(450, 180)
	hold.call(Vector2(450, 180), Vector2(200 + kat.BASE.x - 22.0, 180), 8)
	check(kat.zones.size() == 1 and int(kat.zones[0].kind) == 0, "kenardan azıcık binince NEHİR: %s" % [kat.zones.map(func(zone: Dictionary) -> int: return zone.kind)])
	hold.call(kat.windows[1].at, Vector2(262, 190), 8)
	check(kat.zones.size() == 1 and int(kat.zones[0].kind) == 1, "iyice binince VAHA: %s" % [kat.zones.map(func(zone: Dictionary) -> int: return zone.kind)])
	# İsteğini alan çabuk sevinir ve çok öder; yanlış yerdeki geç ve az.
	var spot: Vector2 = kat.zones[0].area.get_center()
	alone.call()
	var good: Dictionary = kat._critter(1, spot, {"born": 1.0, "z": 0.0})
	var odd: Dictionary = kat._critter(0, spot, {"born": 1.0, "z": 0.0})
	for i in 30:
		kat.pad.clear()
		kat.step(STEP)
	check(int(good.state) == 1 and good.match and int(odd.state) == 0 and p.dex.has("ust:c_1") and p.dex.has("ust:kes_1") and kat.masa.xp[0] == 2 and kat.masa.xp[1] == 2, "istediği yerdeki canlı önce sevinir, iki pencere de büyür: %s" % [kat.masa.xp])
	# Fırlatılan pencere kayar; sakin bırakılan durur.
	alone.call()
	var item: Dictionary = kat.windows[1]
	item.at = Vector2(150, 250)
	item.vel = Vector2.ZERO
	hold.call(Vector2(150, 250), Vector2(300, 250), 0)
	var left_at: float = item.at.x
	for i in 30:
		kat.step(STEP)
	check(item.at.x > left_at + 60.0, "fırlatılan pencere kayar: %.0f" % (item.at.x - left_at))
	# Donma ve çözülme.
	kat.masa.runs = 9
	alone.call()
	kat.windows[0].at = Vector2(240, 180)
	kat.windows[1].at = Vector2(300, 200)
	for i in int((kat.freeze_time() + 1.0) / STEP):
		alone.call()
		kat.pad.clear()
		kat.windows[0].vel = Vector2.ZERO
		kat.windows[1].vel = Vector2.ZERO
		kat.step(STEP)
	check(kat.zones[0].frozen, "hiç oynamayan kesişim donar")
	var icy: Dictionary = kat._critter(1, kat.zones[0].area.get_center(), {"born": 1.0, "z": 0.0})
	for i in 30:
		kat.step(STEP)
	check(int(icy.state) == 0, "donan kesişim kimseyi sevindirmez")
	alone.call()
	hold.call(kat.windows[1].at + Vector2(30, 20), kat.windows[1].at + Vector2(60, 30), 2)
	check(not kat.zones[0].frozen and p.job_count("ust", "don") == 1, "pencere oynayınca çözülür")
	# Kopya: sağ tık, sonra aslının üstüne.
	kat.masa.runs = 60
	kat._opened_new()
	check(kat.windows.size() == 4 and kat._open == 4, "canlı sevindikçe dört pencere açılır")
	for i in 4:
		var one: Dictionary = kat._base(i)
		one.at = [Vector2(110, 110), Vector2(530, 110), Vector2(110, 250), Vector2(530, 250)][i]
		one.vel = Vector2.ZERO
	alone.call()
	kat.copy_wait = 0.0
	kat.pad.clear()
	kat.pad.aim = Vector2(110, 110)
	kat.pad.alt = true
	kat.step(STEP)
	kat.pad.clear()
	check(kat.windows.size() == 5 and kat.windows[-1].copy and int(kat.windows[-1].id) == 0 and kat.copy_wait > 1.0, "sağ tık pencereyi kopyalar")
	for i in 30:
		kat.step(STEP)
	hold.call(kat.windows[-1].at, Vector2(110, 110), 6)
	check(kat.windows.size() == 4 and p.dex.has("ust:cift_0") and p.job_count("ust", "cift") == 1, "kopya aslının üstüne binince TUFAN olur ve kopya harcanır")
	# Yapışma: ikisi de Sv.2 iken o çiftte sevinenler.
	kat.masa.xp.assign([Masa.XP[1], Masa.XP[1], 0, 0])
	var born := false
	for i in Masa.GLUE:
		born = kat.masa.cheer(kat, 0, 1)
	check(born and kat.masa.saved == [0], "iki pencere yapışır: %s" % [kat.masa.pack()])
	kat._fused(0)
	check(kat.windows.any(func(one: Dictionary) -> bool: return int(one.id) == 10), "yapışan pencere masaya iner")
	kat.masa.saved.append(5)
	kat._window(15, Vector2(320, 180))
	for one: Dictionary in kat.windows:
		if int(one.id) == 10:
			one.at = Vector2(322, 182)
			one.vel = Vector2.ZERO
	kat.step(STEP)
	check(not kat.finale.is_empty() and int(kat.finale.kind) == 0 and p.dex.has("ust:son_0") and kat.masa.saved.is_empty(), "iki yapışık pencere üst üste SON olur ve harcanır")
	for i in 300:
		kat.pad.clear()
		kat.step(STEP)
	check(kat.finale.is_empty(), "SON biter")
	for kind in 12:
		kat._effect(kind, Rect2(250, 150, 90, 30), Vector2.RIGHT, Vector2(290, 165))
		kat._critter(kind, Vector2(300, 170), {"born": 1.0, "z": 0.0})
		for i in 70:
			kat.step(STEP)
	check(kat.critters.all(func(c: Dictionary) -> bool: return c.at.is_finite() and kat.AREA.grow(4.0).has_point(c.at)), "on iki kesişimin işi kimseyi masadan düşürmez")
	# Robotun az kullandığı ucubeler: cam, hapşırık, reklam, üçü bir arada.
	for up: String in ["cam", "titre", "reklam", "ucuncu"]:
		p.boards["ust:" + up] = 1
	var still := func(spots: Array) -> void:
		alone.call()
		kat.acts.clear()
		kat.spots.clear()
		kat.ads.clear()
		kat._ad_wait = 99.0
		kat.pad.clear()
		kat.windows.assign(kat.windows.filter(func(one: Dictionary) -> bool: return int(one.id) < 10 and not one.copy))
		for i in 4:
			var one: Dictionary = kat._base(i)
			one.at = spots[i]
			one.vel = Vector2.ZERO
			one.still = 0.0
			one.off = 0.0
			one.hit = 0.0
	still.call([Vector2(200, 180), Vector2(420, 180), Vector2(100, 280), Vector2(540, 280)])
	kat._base(0).vel = Vector2(900, 0)
	var broke := false
	for i in 30:
		kat.step(STEP)
		broke = broke or kat.shards.size() >= 10
	check(broke, "hızlı pencere çarpınca cam saçılır")
	still.call([Vector2(300, 180), Vector2(370, 180), Vector2(335, 230), Vector2(540, 100)])
	kat.step(STEP)
	check(kat.zones.any(func(zone: Dictionary) -> bool: return zone.soup), "üç pencerenin bindiği yer çorba olur")
	kat._ad(Vector2(300, 250))
	for i in 24:
		kat.step(STEP)
	check(kat.ads.size() == 1, "duran pencere reklamı kapatmaz")
	hold.call(Vector2(540, 100), Vector2(300, 250), 2)
	check(kat.ads.is_empty() and p.dex.has("ust:reklam"), "üstünden pencere geçen reklam kapanır")
	still.call([Vector2(240, 180), Vector2(300, 200), Vector2(560, 90), Vector2(560, 290)])
	for i in int((kat.freeze_time() + 0.5) / STEP):
		alone.call()
		kat._ad_wait = 99.0
		kat.step(STEP)
	var near: Dictionary = kat._critter(1, Vector2(270, 285), {"born": 1.0, "z": 0.0, "wait": 99.0})
	hold.call(Vector2(240, 180), Vector2(255, 185), 1)
	check(int(near.state) == 1, "donan kesişim çözülünce hapşırık yakındakini sevindirir")
	for up: String in ["cam", "titre", "reklam", "ucuncu"]:
		p.boards.erase("ust:" + up)
	kat.masa.xp.assign([200, 50, 3, 40])
	kat.masa.glue.assign([1, 2, 0, 4, 0, 6])
	kat.masa.saved.assign([2, 4])
	kat.masa.runs = 70
	kat.finish()
	var kept: Variant = JSON.parse_string(JSON.stringify(p.state()))
	# SİMGELEŞTİ ve KÖŞE.
	kat.wild_skip()
	if not kat._event.is_empty():
		kat._event_left = 0.0
		kat.step(STEP)
	kat._event_next = 9999.0
	var icon: Dictionary = W3Kats.fact("ust", "EVENTS").filter(func(item: Dictionary) -> bool: return item.id == "simge")[0]
	kat._start_event(icon)
	alone.call()
	kat._event_next = 9999.0
	kat.windows.assign([kat._base(0), kat._base(1)])
	kat.windows[0].at = Vector2(100, 90)
	kat.windows[1].at = Vector2(320, 250)
	kat.tray_win = {"id": 0, "at": Vector2(320, 302), "wait": 0.0}
	kat.held = kat.windows[1]
	kat.held.vel = Vector2.ZERO
	kat._step_event(STEP)
	check(not kat.tray_win.is_empty() and kat.spots.is_empty(), "simgenin üstünde duran pencere yetmez")
	kat.held.vel = Vector2(200, 0)
	kat._step_event(STEP)
	check(kat.tray_win.is_empty() and kat.spots.size() == 1 and int(kat.spots[0].kind) == Masa.pair(0, 1) * 2 + 1 and kat.spots[0].area.size.x > 500.0, "üstünden kaydırılınca iki pencerenin GENİŞ kesişimi ekranı kaplar")
	kat.held = {}
	var fan: Dictionary = kat._critter(int(kat.spots[0].kind), Vector2(560, 90), {"born": 1.0, "z": 0.0, "wait": 99.0})
	kat.windows[1].vel = Vector2.ZERO
	for i in 60:
		kat.pad.clear()
		kat.step(STEP)
	check(int(fan.state) == 1 or not fan in kat.critters, "tam ekran uzaktakini de sevindirir")
	for i in 150:
		alone.call()
		kat.step(STEP)
	check(kat.spots.is_empty(), "tam ekran üç saniyede kapanır")
	for what: int in [0, 13]:
		kat._start_event(icon)
		kat.tray_win = {"id": 0, "at": Vector2(320, 302), "wait": 0.0}
		kat.windows.assign([kat._window(what, Vector2(320, 260), {"vel": Vector2(200, 0)})])
		kat._step_event(STEP)
		check(kat.spots.size() == 1 and int(kat.spots[0].kind) >= 0 and int(kat.spots[0].kind) < 12, "aynı ya da yapışık pencere de simgeyi açar: %d" % what)
		kat.spots.clear()
	kat._start_event(icon)
	kat._event_left = 0.0
	kat._step_event(STEP)
	check(kat.tray_win.is_empty() and kat._event.is_empty(), "süre bitince simge gider")
	kat._start_event(icon)
	kat.wild_end()
	check(kat.tray_win.is_empty(), "coşku simgeyi geride bırakmaz")
	kat.masa.runs = 20
	kat._event_next = 9999.0
	kat.windows.clear()
	kat._window(0, Vector2(70, 80))
	kat._window(1, Vector2(90, 90))
	var cold := 0.0
	var pulled: Dictionary = {}
	for i in int(20.0 / STEP):
		if i == 5:
			kat.critters.clear()
			var spot_c: Vector2 = kat.zones[0].area.get_center()
			pulled = kat._critter(int(kat.zones[0].kind), spot_c + Vector2(110, 60), {"born": 1.0, "z": 0.0, "wait": 99.0})
			pulled.far = pulled.at.distance_to(spot_c)
		if i == 35:
			pulled.now = pulled.at.distance_to(kat.zones[0].area.get_center())
		if i > 35:
			alone.call()
		kat._spawn_wait = 99.0
		kat.pad.clear()
		for one: Dictionary in kat.windows:
			one.vel = Vector2.ZERO
		kat.step(STEP)
		if cold == 0.0 and not kat.zones.is_empty() and kat.zones[0].frozen:
			cold = i * STEP
	check(float(pulled.now) < float(pulled.far) - 10.0, "köşedeki kesişim isteyeni hafif çeker: %.0f > %.0f" % [pulled.far, pulled.now])
	check(cold > kat.freeze_time() * 1.8 and cold < kat.freeze_time() * 2.3, "köşede donma yarı hızda, ama yine donar: %.1f sn" % cold)
	game.leave_kat()
	var back := W3Progress.new()
	back.on_disk = false
	back.restore(kept)
	game.progress = back
	game.enter_kat(game.rooms[at])
	check(game.kat.masa.xp == [200, 50, 3, 40] and game.kat.masa.glue == [1, 2, 0, 4, 0, 6] and game.kat.masa.saved == [2, 4] and game.kat.windows.size() == 6, "pencereler ve yapışık olanlar kayıttan döner: %s" % [game.kat.masa.pack()])
	game.leave_kat()
	var clean: Dictionary = Masa.new().pack()
	var broken: Array = [{}, {"xp": [1]}, 7]
	for part: Array in [["xp", [0, 0, 0, 9000]], ["xp", [0, "a", 0, 0]], ["glue", [0, 0]], ["saved", [9]], ["saved", [1, 1]], ["saved", [0, 1, 2, 3]], ["runs", -4]]:
		var bad := clean.duplicate(true)
		bad[part[0]] = part[1]
		broken.append(bad)
	for bad: Variant in broken:
		back.restore({"v": 2, "pencere": bad})
		back.opened = W3Progress.COINS
		game.enter_kat(game.rooms[at])
		check(game.kat.masa.pack() == clean, "bozuk masa kaydı baştan kurulur: %s" % [bad])
		game.leave_kat()
	_ust_delik()
	for demo: Dictionary in W3Kats.fact("ust", "DEMOS"):
		fresh(W3Progress.COINS)
		game.enter_kat(game.rooms[at])
		game.kat.demo(demo.id)
		for i in 600:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
		check(game.progress.feat("ust") > 0.0, demo.id + ": F2 denemesi oynanır")
		game.leave_kat()


## EKRAN DELİNDİ: ölü piksel, üç pencere, yutma, öbür masaüstü, fışkıranlar; sallanan masa ve tutulanı isteyenler.
func _ust_delik() -> void:
	const Masa := preload("res://scripts/w3/kat/w3_ust_masa.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	var room: W3Room = game.rooms[W3Progress.room_index("ust")]
	game.enter_kat(room)
	var kat: Node2D = game.kat
	var hole: RefCounted = kat.delik
	kat._event_next = 9999.0
	hole.played = 999.0
	hole.step(STEP)
	check(hole.mode == hole.OFF, "üçüncü pencere açılmadan ölü piksel çıkmaz")
	kat.masa.runs = Masa.OPEN_AT[3]
	kat._opened_new()
	hole.played = 0.0
	kat._idle = 20.0
	for i in 60 * 60:
		hole.step(STEP)
	check(hole.mode == hole.OFF and hole.played == 0.0, "oynanmadan geçen süre sayılmaz")
	kat._idle = 0.0
	for i in 60 * 36:
		hole.step(STEP)
		if hole.mode == hole.READY:
			break
	check(hole.mode == hole.READY, "ilk ölü piksel 36 saniyede çıkar")
	# İki pencere ve bir kopya yetmez, üç ayrı pencere ister.
	for i in 4:
		kat._base(i).at = Vector2(90 if i % 2 == 0 else 550, 90 if i < 2 else 280)
	hole.spot = Vector2(320, 180)
	kat._base(0).at = Vector2(300, 170)
	kat._base(1).at = Vector2(340, 170)
	kat._window(0, Vector2(320, 190), {"copy": true, "left": 9.0})
	hole.step(STEP)
	check(hole.mode == hole.READY and hole.covering().size() == 2, "aynı pencerenin kopyası üçüncü sayılmaz")
	kat.windows.pop_back()
	p.dex.erase("ust:kes_7")
	for kind: int in [0, 1, 3, 5, 6]:
		p.dex["ust:kes_%d" % kind] = 1
	kat.masa.xp.fill(0)
	kat._base(2).at = Vector2(320, 200)
	hole.step(STEP)
	check(hole.on() and hole.trio == [0, 1, 2], "üç ayrı pencere pikseli örtünce ekran delinir")
	check(hole.lit == [0, 1, 3, 6], "yalnız bu üç pencerenin bilinen kesişimleri yanar: %s" % [hole.lit])
	check(not kat.wild_ready() and kat.windows.size() == 1, "coşku bekler, üç pencere deliğe girer")
	# Basılı tutunca delik fareye gider, yuttukça büyür.
	kat.critters.clear()
	kat._spawn_wait = 99.0
	for i in 12:
		kat._critter(0, Vector2(500 + i * 4, 250), {"born": 1.0, "z": 0.0})
	var small: float = hole.r
	for i in 60 * 3:
		kat.pad.clear()
		kat.pad.fire = true
		kat.pad.aim = Vector2(520, 250)
		kat._spawn_wait = 99.0
		if hole.mode == hole.OPEN:
			kat.step(STEP)
	check(hole.eaten == 12 and hole.r > small + 20.0 and hole.at.distance_to(Vector2(520, 250)) < 130.0, "delik sürüklenir, canlıları yutar, büyür: %d, %.0f" % [hole.eaten, hole.r])
	var desk: int = kat.desks
	var paid := p.earned[room.index]
	var steps := 0
	while hole.on() and steps < 60 * 20:
		steps += 1
		kat.pad.clear()
		game.tick_kat(STEP)
	check(not hole.on() and steps < 60 * 13 and hole.holes == 1, "delik kendi kapanır: %.1f sn" % (steps / 60.0))
	check(kat.desks == desk + 1 and p.earned[room.index] > paid, "arkadaki masaüstü öne geçer ve öder")
	check(range(4).all(func(n: int) -> bool: return not kat._base(n).is_empty()) and kat.windows.size() == 4, "bütün pencereler geri gelir")
	check(range(3).all(func(n: int) -> bool: return kat.masa.xp[n] >= 5) and kat.menu.all(func(kind: int) -> bool: return kind in [0, 1, 3, 6]), "yığılan pencereler büyür, istekler bildiklerinden olur: %s" % [kat.masa.xp])
	check(p.dex.has("ust:delik") and not p.dex.has("ust:kes_7"), "delik bilinmeyen tarifi kendiliğinden yazmaz")
	# Hemen yeniden delinmez.
	hole.step(STEP)
	check(hole.mode == hole.OFF and hole.played < 1.0, "sıradaki ölü piksel için yeniden oynamak gerekir")
	# Yarıda kesilirse masa bozulmaz.
	hole.appear(Vector2(320, 180))
	for n in 3:
		kat._base(n).at = Vector2(300 + n * 20, 180)
	hole.step(STEP)
	check(hole.on(), "ikinci delik de açılır")
	kat.wild_skip()
	check(not hole.on() and range(4).all(func(n: int) -> bool: return not kat._base(n).is_empty()), "yarıda kesilen delik pencereleri geri verir")
	# SALLANIYOR: eğim yön değiştirir.
	kat._event = {}
	kat.tilt = Vector2.ZERO
	kat._start_event(W3Kats.fact("ust", "EVENTS").filter(func(item: Dictionary) -> bool: return item.id == "egik")[0])
	var ways := {}
	for i in 60 * 8:
		kat._step_event(STEP)
		ways[signf(kat.tilt.x)] = true
	check(ways.has(1.0) and ways.has(-1.0), "masaüstü iki yana sallanır, kimse kenarda kalmaz")
	game.leave_kat()


func _test_ameliyat() -> void:
	const Organ := preload("res://scripts/w3/kat/w3_ameliyat_organ.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	var at := W3Progress.room_index("ameliyat")
	var dex: Array = W3Kats.fact("ameliyat", "DEX").map(func(item: Dictionary) -> String: return item.id)
	for recipe: Dictionary in Organ.RECIPES:
		check(str(recipe.id).begins_with("huy_") or recipe.id in dex, recipe.id + ": DEX satırı var")
	for i in 4:
		check(_plain(Organ.RECIPES[14 + i].how).contains(_plain(W3Kats.row("ameliyat", Organ.NEED[i]).name)), Organ.NEED[i] + ": evrim tarifi doğru geliştirmeyi yazar")
	for i in 6:
		check(str(Organ.RECIPES[18 + i].how).contains(" %d kez" % Organ.GLUE) and range(4).all(func(n: int) -> bool: return n in Organ.PAIRS[i] + Organ.PAIRS[5 - i]), "kaynaşma tarifi doğru sayıyı yazar, karşısı dört organı tamamlar: %d" % i)
	for i in 2:
		check(str(Organ.RECIPES[2 + i].how).begins_with("%d parça" % Organ.OPEN_AT[2 + i]), "organın açılma sayısı doğru yazılı: %d" % i)
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	check(kat.slots.size() == 2 and kat.hand.is_empty() and kat.left_inside() == kat._want(), "ilk hastada iki organ var, el boş")
	var tick := func(count: int) -> void:
		for i in count:
			kat.pad.clear()
			kat.clock += STEP
			kat.step(STEP)
	var click := func(where: Vector2) -> void:
		kat.pad.clear()
		kat.pad.aim = where
		kat.pad.tap = true
		kat.pad.fire = true
		kat.step(STEP)
		kat.pad.clear()
		kat.pad.aim = where
		kat.step(STEP)
	var press := func(where: Vector2, count: int) -> void:
		for i in count:
			kat.pad.clear()
			kat.pad.aim = where
			kat.pad.tap = i == 0
			kat.pad.fire = true
			kat.step(STEP)
		kat.pad.clear()
		kat.pad.aim = where
		kat.step(STEP)
	# Yalnız verilen parçalar kalsın; kalabalık karın hastayı göndermesin diye uzakta üç misafir olmayan parça durur.
	var only := func(list: Array) -> Array:
		kat.junk.clear()
		kat.acts.clear()
		kat._dry = -999.0
		kat.cheer = 0.0
		kat._event_next = 99.0
		for i in 3:
			kat._piece(0, Vector2(334, 90), {"mass": 5000.0, "born": 1.0, "hot": 0.8})
		return list.map(func(one: Array) -> Dictionary: return kat._piece(one[0], one[1], {"born": 1.0}))
	var home := func(what: int) -> Dictionary:
		for one: Dictionary in kat.slots:
			if int(one.what) == what:
				return one
		return {}
	# Tek tık yetmez, çift tık organı ele alır; geç gelen ikinci tık sayılmaz.
	var lung: Vector2 = home.call(0).at
	click.call(lung)
	tick.call(40)
	click.call(lung)
	check(kat.hand.is_empty(), "yavaş iki tık organı almaz")
	click.call(lung)
	check(kat.hand == [0] and home.call(0).is_empty(), "çift tık akciğeri ele alır: %s" % [kat.hand])
	# Akciğer dışa üfler: kenardaki çıkar, ortadaki yalnız yer değiştirir.
	var two: Array = only.call([[1, Vector2(500, 196)], [2, Vector2(334, 196)]])
	var runs: int = kat.organ.runs
	press.call(Vector2(470, 196), 50)
	tick.call(30)
	check(int(two[0].state) == 1 and int(two[1].state) == 0 and kat.organ.runs == runs + 1 and kat.organ.xp[0] == 1 and kat.organ.xp[1] == 0 and p.dex.has("ameliyat:disket"), "üflenen parça kenardan çıkar, yalnız eldeki organ büyür: %s" % [kat.organ.xp])
	# Yavaş parça kenardan döner.
	two = only.call([[1, Vector2(540, 196)]])
	two[0].vel = Vector2(90, 0)
	tick.call(60)
	check(int(two[0].state) == 0 and kat.edge(two[0].at) <= 1.0, "yavaş parça yumuşak kenardan geri seker")
	# Sağ tık geri koyar.
	kat.pad.clear()
	kat.pad.aim = lung
	kat.pad.alt = true
	kat.step(STEP)
	kat.pad.clear()
	check(kat.hand.is_empty() and not home.call(0).is_empty(), "sağ tık organı boş yerine koyar")
	# Kalp çeker, bırakınca atar.
	click.call(home.call(1).at)
	click.call(home.call(1).at if not home.call(1).is_empty() else lung)
	check(kat.hand == [1], "kalp elde: %s" % [kat.hand])
	two = only.call([[3, Vector2(430, 260)]])
	for i in 40:
		kat.pad.clear()
		kat.pad.aim = Vector2(500, 230)
		kat.pad.tap = i == 0
		kat.pad.fire = true
		kat.step(STEP)
	check(two[0].at.distance_to(Vector2(500, 230)) < 40.0, "kalp parçayı kendine çeker: %.0f" % two[0].at.distance_to(Vector2(500, 230)))
	tick.call(1)
	kat.pad.aim = Vector2(500, 230)
	tick.call(40)
	check(int(two[0].state) == 1, "bırakınca kenardan dışarı atar")
	# İki organ dikilir, karışım yazılır.
	click.call(home.call(0).at)
	click.call(home.call(0).at if not home.call(0).is_empty() else lung)
	check(kat.hand == [1, 0] and p.dex.has("ameliyat:kar_0") and p.job_count("ameliyat", "karisim") == 1, "iki organ dikilir: KÖRÜK POMPASI: %s" % [kat.hand])
	two = only.call([[4, Vector2(480, 200)], [5, Vector2(420, 190)]])
	press.call(Vector2(400, 196), 50)
	check(kat.acts.any(func(act: Dictionary) -> bool: return act.kind == "top"), "karışım kendi işini yapar")
	# Oynadıkça mide ve göz açılır.
	kat.organ.runs = Organ.OPEN_AT[3]
	kat._opened_new()
	check(kat._open == 4 and kat.slots.size() == 4, "parça çıktıkça dört organ açılır")
	# Mide yutar, geğirir; göz utandırır.
	kat.hand.assign([2])
	two = only.call([[6, Vector2(300, 190)], [7, Vector2(306, 196)]])
	press.call(Vector2(303, 193), 40)
	check(two.all(func(j: Dictionary) -> bool: return int(j.state) == 1) and p.job_count("ameliyat", "ye") == 2 and kat.belly == 0, "mide değdiğini yutar, bırakınca geğirir")
	kat.hand.assign([3])
	two = only.call([[17, Vector2(500, 190)]])
	check(not two[0].seen, "gizli dosya baştan görünmez")
	press.call(Vector2(500, 190), 36)
	check(two[0].seen and int(two[0].state) == 2, "göz saklıyı gösterir, utandırıp kaçırır")
	tick.call(60)
	check(int(two[0].state) == 1 and p.dex.has("ameliyat:gizli"), "utanan parça kendi ayağıyla çıkar")
	# Dertler: her biri dört organla da çözülür.
	for what in 4:
		for n: int in [kat.CORK, kat.GAS, kat.GUM, kat.HIDDEN, kat.GERM, kat.ICE]:
			kat.hand.assign([what])
			kat.belly = 0
			two = only.call([[n, Vector2(490, 200)]])
			kat.organ.runs = 3
			var tries := 0
			while tries < 14 and int(two[0].state) != 1:
				press.call(two[0].at + ((kat.MID - two[0].at).normalized() * 22.0 if what == 0 else Vector2.ZERO), 50)
				tick.call(30)
				tries += 1
			check(int(two[0].state) == 1, "%s %s derdini çözer: %d basış" % [Organ.ORGAN[what], kat.THINGS[n].id, tries])
	# TIKAÇ çıkınca arkasındakiler aynı delikten gider.
	two = only.call([[kat.CORK, Vector2(540, 196)], [1, Vector2(480, 180)], [2, Vector2(470, 220)]])
	kat._out(two[0])
	tick.call(70)
	check(int(two[1].state) == 1 and int(two[2].state) == 1, "tıkaç çıkınca yakındakiler de boşalır")
	# Çift: aynı organdan ikincisi sonraki hastadan gelir.
	kat.organ.runs = 80
	kat.hand.assign([0])
	kat._admit()
	kat.swap = 0.0
	click.call(home.call(0).at)
	click.call(home.call(0).at if not home.call(0).is_empty() else lung)
	check(kat.hand == [0, 0] and p.dex.has("ameliyat:cift_0") and p.job_count("ameliyat", "cift") == 1, "yeni hastanın aynı organıyla ÇİFT olur: %s" % [kat.hand])
	# Kaynaşma ve SON.
	kat.organ.xp.assign([Organ.XP[1], Organ.XP[1], 0, 0])
	var born := false
	for i in Organ.GLUE:
		born = kat.organ.sewn(kat, 0)
	check(born and kat.organ.saved == [0], "iki organ kaynaşır: %s" % [kat.organ.pack()])
	kat._born(0, Vector2(300, 190))
	check(kat.crew.size() == 1 and kat.hand.is_empty(), "hemşire masanın kenarına çıkar")
	kat.organ.saved.append(5)
	kat._nurse(5)
	kat.crew[0].at = Vector2(200, 60)
	kat.crew[1].at = Vector2(460, 60)
	tick.call(1)
	for i in 2:
		click.call(kat.crew[0].at)
	check(kat.hand == [10] and kat.crew.size() == 1, "hemşireye çift tık onu ele alır: %s" % [kat.hand])
	for i in 2:
		click.call(kat.crew[0].at if not kat.crew.is_empty() else Vector2.ZERO)
	check(not kat.finale.is_empty() and int(kat.finale.kind) == 0 and p.dex.has("ameliyat:son_0") and kat.organ.saved.is_empty() and kat.crew.is_empty(), "karşı iki hemşire dikilince SON olur ve harcanır")
	tick.call(300)
	check(kat.finale.is_empty(), "SON biter")
	for kind in 10:
		only.call([[1, Vector2(300, 170)], [4, Vector2(360, 220)], [14, Vector2(400, 170)], [18, Vector2(330, 200)], [19, Vector2(280, 230)]])
		kat._effect(kind, Vector2(334, 196), Vector2.RIGHT, 1.2)
		tick.call(200)
		check(kat.organ.runs > 0 and kat.junk.all(func(j: Dictionary) -> bool: return j.at.is_finite() and (int(j.state) == 1 or kat.edge(j.at) <= 1.05)), "%s kimseyi masada havada bırakmaz" % Organ.entry_of(kind))
	# Hırsız organı alır; vurulursa bırakıp kaçar.
	kat._admit()
	kat._start_event(W3Kats.fact("ameliyat", "EVENTS").filter(func(item: Dictionary) -> bool: return item.id == "hirsiz")[0])
	kat._push(kat.thief.at, 60.0, 300.0)
	check(kat.thief.away and p.dex.has("ameliyat:hirsiz"), "vurulan hırsız kaçar")
	kat.organ.xp.assign([200, 50, 3, 40])
	kat.organ.glue.assign([1, 2, 0, 4, 0, 6])
	kat.organ.saved.assign([2, 4])
	kat.organ.runs = 70
	kat.finish()
	var kept: Variant = JSON.parse_string(JSON.stringify(p.state()))
	# RÖNTGEN.
	kat.wild_skip()
	# Hemşireler ve içerideki organlar ölçüme karışmasın.
	kat.crew.clear()
	kat.slots.clear()
	if not kat._event.is_empty():
		kat._event_left = 0.0
		kat.step(STEP)
	kat._event_next = 9999.0
	var scan: Dictionary = W3Kats.fact("ameliyat", "EVENTS").filter(func(item: Dictionary) -> bool: return item.id == "rontgen")[0]
	only.call([])
	var plain: float = kat.reach_of()
	kat._start_event(scan)
	var files: Array = kat.junk.filter(func(j: Dictionary) -> bool: return int(j.n) == kat.HIDDEN)
	check(files.size() == 3 and files.all(func(j: Dictionary) -> bool: return not j.seen), "röntgen gelince karında gizli dosya vardır")
	files[0].at = Vector2(220, 190)
	files[1].at = Vector2(334, 190)
	files[2].at = Vector2(440, 190)
	var wide := 0
	var thin := 0
	for i in int(7.0 / STEP):
		kat.pad.clear()
		kat.pad.aim = Vector2(334, 196)
		kat.clock += STEP
		kat.step(STEP)
		if kat.reach_of() > plain * 1.4:
			wide += 1
		elif is_equal_approx(kat.reach_of(), plain):
			thin += 1
	check(files.all(func(j: Dictionary) -> bool: return bool(j.seen)), "bant geçtiği gizli dosyaları açar")
	check(wide > 20 and thin > 100, "menzil yalnız bandın içinde büyür: %d içeride, %d dışarıda" % [wide, thin])
	kat._event_left = 0.0
	tick.call(1)
	check(kat.xray < 0.0 and kat._event.is_empty() and is_equal_approx(kat.reach_of(), plain), "röntgen biter, menzil eskisi olur")
	kat._start_event(scan)
	tick.call(3)
	kat.wild_end()
	check(kat.xray < 0.0 and is_equal_approx(kat.reach_of(), plain), "coşku bandı geride bırakmaz")
	game.leave_kat()
	var back := W3Progress.new()
	back.on_disk = false
	back.restore(kept)
	game.progress = back
	game.enter_kat(game.rooms[at])
	check(game.kat.organ.xp == [200, 50, 3, 40] and game.kat.organ.glue == [1, 2, 0, 4, 0, 6] and game.kat.organ.saved == [2, 4] and game.kat.crew.size() == 2 and game.kat.slots.size() == 4, "organlar ve hemşireler kayıttan döner: %s" % [game.kat.organ.pack()])
	game.leave_kat()
	var clean: Dictionary = Organ.new().pack()
	var broken: Array = [{}, {"xp": [1]}, 7]
	for part: Array in [["xp", [0, 0, 0, 9000]], ["xp", [0, "a", 0, 0]], ["glue", [0, 0]], ["saved", [9]], ["saved", [1, 1]], ["saved", [0, 1, 2, 3]], ["runs", -4]]:
		var bad := clean.duplicate(true)
		bad[part[0]] = part[1]
		broken.append(bad)
	for bad: Variant in broken:
		back.restore({"v": 2, "nakil": bad})
		back.opened = W3Progress.COINS
		game.enter_kat(game.rooms[at])
		check(game.kat.organ.pack() == clean, "bozuk ameliyat kaydı baştan kurulur: %s" % [bad])
		game.leave_kat()
	_ameliyat_ic(at)
	for demo: Dictionary in W3Kats.fact("ameliyat", "DEMOS"):
		fresh(W3Progress.COINS)
		game.enter_kat(game.rooms[at])
		game.kat.demo(demo.id)
		for i in 400:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
		check(game.progress.feat("ameliyat") > 0.0, demo.id + ": F2 denemesi oynanır")
		game.leave_kat()


## HASTANIN İÇİNDEN HASTA ÇIKTI: çift tıkla dal, iki yer, bebek, hapşırık; kendi kendine de biter.
func _ameliyat_ic(at: int) -> void:
	const Organ := preload("res://scripts/w3/kat/w3_ameliyat_organ.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	kat.wild_skip()
	kat._event_next = 9999.0
	var tick := func(count: int) -> void:
		for i in count:
			kat.pad.clear()
			kat.clock += STEP
			kat.step(STEP)
	var press := func(where: Vector2, count: int) -> void:
		for i in count + 1:
			kat.pad.clear()
			kat.pad.aim = where
			kat.pad.tap = i == 0
			kat.pad.fire = i < count
			kat.clock += STEP
			kat.step(STEP)
	# Zamanı gelince karın boşalması iç içe hastayı açar.
	kat.organ.runs = 80
	kat.swap = 0.0
	kat.layers = 0
	kat._nest_in = 0.0
	kat.hand.assign([1, 0])
	kat.organ.xp.assign([Organ.XP[1], Organ.XP[1], 0, 0])
	kat.junk.clear()
	tick.call(1)
	check(kat.nest.on and kat.nest.phase == "kapi" and not kat.wild_ready(), "karın boşalınca içinden hasta çıkar, coşku bekler")
	press.call(kat.MID, 2)
	press.call(kat.MID, 2)
	check(kat.nest.phase == "dal" and kat.nest.busy(), "küçük hastaya çift tık içine daldırır")
	tick.call(60)
	check(kat.nest.level == 1 and kat.nest.place() >= 0 and kat.left_inside() >= 17 and kat.slots.size() == 2 and int(kat.slots[0].what) == 1, "içerisi başka bir yer, organı elindekinin eşi")
	var wide: float = kat.reach_of()
	kat.nest.level = 0
	check(wide > kat.reach_of() * 1.1, "içeride organ daha uzağa yetişir")
	kat.nest.level = 1
	var first: int = kat.nest.place()
	for j: Dictionary in kat.junk.duplicate():
		kat._out(j)
	check(kat.nest.cargo.size() >= 17, "çıkan parça hapşırığa saklanır")
	tick.call(100)
	check(kat.nest.phase == "kapi", "içi boşalınca bir küçüğü çıkar")
	tick.call(int((kat.nest.KAPI_TIME + kat.nest.DIVE) / STEP))
	check(kat.nest.level == 2 and kat.nest.place() != first, "dokunmasan da dalar, ikinci yer farklıdır")
	tick.call(int((kat.nest.ROOM_TIME + kat.nest.KAPI_TIME + kat.nest.DIVE) / STEP) + 5)
	check(kat.nest.level == 3 and kat.nest.phase == "oyna" and kat.junk.is_empty(), "dipte yalnız bebek var")
	var glue: int = kat.organ.glue[0]
	var jobs: float = game.vardiya.counts.get("hasta", 0.0)
	var tries := 0
	while kat.nest.phase == "oyna" and tries < 9:
		press.call(kat.MID + Vector2(90, 0), 40)
		tries += 1
	check(kat.nest.phase == "hapsu" and tries in [2, 3, 4], "gıdıklanan bebek hapşırır: %d basış" % tries)
	tick.call(int(kat.nest.BLAST / STEP) + 2)
	check(not kat.nest.on and p.dex.has("ameliyat:matruska") and game.vardiya.counts.get("hasta", 0.0) == jobs + 4 and kat.organ.glue[0] == glue + tries + 1, "beş hasta taburcu olur, dikili karışım bir dikiş kazanır")
	tick.call(60)
	var gifts: Array = kat.slots.filter(func(one: Dictionary) -> bool: return one.gift)
	check(gifts.size() == 1 and int(gifts[0].what) == 1 and kat._gift == -1, "sonraki hastada elindekinin kaçak eşi bekler")
	check(kat._nest_in > 90.0 and kat.wild_ready(), "iç içe hasta uzun süre tekrar etmez")
	# Boş oturan: üç dalış ve bebek kendiliğinden biter, para basmaz.
	kat.hand.clear()
	kat.nest.start()
	var had: float = kat.gained
	tick.call(int(60.0 / STEP))
	check(not kat.nest.on and kat.gained - had < 60.0, "dokunmayan için de biter, para basmaz: %.1f" % (kat.gained - had))
	# Dağınık kalan son parçalar bir yere toplanır.
	kat._admit()
	kat._nest_in = 999.0
	kat.swap = 0.0
	kat.layers = 0
	kat.slots.clear()
	kat.junk.clear()
	kat.acts.clear()
	for i in 6:
		kat._piece(0, kat.rim(TAU * i / 6.0, 0.8), {"born": 1.0})
	kat._dry = 0.0
	tick.call(int(3.4 / STEP))
	var far := 0.0
	for j: Dictionary in kat.junk:
		far = maxf(far, j.at.distance_to(kat.junk[0].at))
	check(kat.junk.size() == 6 and far < 90.0, "son parçalar bir araya toplanır: %.0f" % far)
	game.leave_kat()



func _test_korku() -> void:
	const Huy := preload("res://scripts/w3/kat/w3_korku_huy.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	var at := W3Progress.room_index("korku")
	var dex: Array = W3Kats.fact("korku", "DEX").map(func(item: Dictionary) -> String: return item.id)
	for recipe: Dictionary in Huy.RECIPES:
		check(str(recipe.id).begins_with("huy_") or recipe.id in dex, recipe.id + ": DEX satırı var")
	for i in 4:
		check(_plain(Huy.RECIPES[14 + i].how).contains(_plain(W3Kats.row("korku", Huy.NEED[i]).name)), Huy.NEED[i] + ": evrim tarifi doğru geliştirmeyi yazar")
	for i in 6:
		check(str(Huy.RECIPES[18 + i].how).contains(" %d kez" % Huy.GLUE) and range(4).all(func(n: int) -> bool: return n in Huy.PAIRS[i] + Huy.PAIRS[5 - i]), "kaynaşma tarifi doğru sayıyı yazar, karşısı dört huyu tamamlar: %d" % i)
	for i in range(1, 4):
		check(str(Huy.RECIPES[i].how).begins_with("%d yaratık" % Huy.OPEN_AT[i]), "huyun açılma sayısı doğru yazılı: %d" % i)
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	check(kat.beasts.size() == kat._want() and kat.held.is_empty() and kat._open == 1, "ilk gecede bir huy ve dolu bina var")
	check(kat.beasts.slice(0, 3).all(func(j: Dictionary) -> bool: return kat.cell(j.at) == Vector2i(1, 0)), "ilk ders için ortada üç yaratık durur")
	var tick := func(count: int) -> void:
		for i in count:
			kat.pad.clear()
			kat.clock += STEP
			kat.step(STEP)
	# Tut, taşı, bırak.
	var drag := func(from: Vector2, to: Vector2) -> void:
		for i in 3:
			kat.pad.clear()
			kat.pad.aim = from if i == 0 else to
			kat.pad.tap = i == 0
			kat.pad.fire = true
			kat.step(STEP)
		kat.pad.clear()
		kat.pad.aim = to
		kat.step(STEP)
	# Yalnız verilen yaratıklar kalsın; yenisi girmesin.
	var only := func(list: Array) -> Array:
		kat.beasts.clear()
		kat.shows.clear()
		kat.acts.clear()
		kat.held = {}
		kat._spawn_wait = 999.0
		kat._event_next = 999.0
		kat._koca_in = 999.0
		kat.night_out = 0
		return list.map(func(one: Array) -> Dictionary: return kat._beast(one[0], one[1], {"wait": 99.0, "lane": 0.0}))
	var mid := Vector2(320, 140)
	# Boşluğu tutmak bir şey yapmaz.
	var two: Array = only.call([[0, mid]])
	drag.call(Vector2(560, 300), Vector2(300, 140))
	check(kat.shows.is_empty() and kat.held.is_empty(), "boş yerden görüntü alınmaz")
	# Kendini gören ters yöne kaçar, kapıdan çıkar, sayılır.
	two = only.call([[0, mid], [0, Vector2(100, 300)]])
	var runs: int = kat.huy.runs
	drag.call(kat.body(two[0]), Vector2(250, 140))
	tick.call(20)
	check(int(two[0].state) == 1 and two[0].dir == Vector2i.RIGHT and bool(two[0].own) and int(two[1].state) == 0, "kendini gören ters yöne kaçar, öbür odadaki görmez")
	tick.call(240)
	check(int(two[0].state) == 5 and int(two[0].rooms) == 2 and kat.huy.runs == runs + 1 and kat.huy.xp[0] == 1 and p.dex.has("korku:tuylu") and p.job_count("korku", "surat") == 1, "iki oda koşup çıkar, huyu büyür: %d oda %s" % [int(two[0].rooms), kat.huy.xp])
	# Dört yön: ekranın öbür yanına.
	for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		check(kat.away(mid - Vector2(way) * 40.0, mid) == way, "kaçış yönü %s" % way)
	# Yolda bir daha kendini görürse döner; koştuğu oda sayısı büyür, sonsuza kadar sürmez.
	two = only.call([[0, mid]])
	kat._show(0, 0, Vector2(36, 134), {"life": 60.0, "copy": true})
	kat._show(0, 0, Vector2(604, 134), {"life": 60.0, "copy": true})
	kat._flee(two[0], Vector2i.RIGHT, [0], true)
	tick.call(1500)
	check(int(two[0].state) == 5 and int(two[0].rooms) >= 8 and p.dex.has("korku:tur"), "iki ekran arasında gidip gelir, sonunda çıkar: %d oda" % int(two[0].rooms))
	# Huylar: aynı ekrana dört ayrı cevap.
	kat.huy.runs = Huy.OPEN_AT[3]
	kat._opened_new()
	check(kat._open == 4 and kat.cast.size() == 4, "yaratık kaçtıkça dört huy açılır")
	for t in 4:
		two = only.call([[0 if t > 0 else 3, mid]])
		kat._show(t, t * 3, Vector2(250, 140))
		var saw := {}
		for i in 400:
			tick.call(1)
			saw[int(two[0].state)] = true
		check(saw.has([1, 2, 3, 4][t]) and saw.has(1) and int(two[0].state) == 5, "%s görüntüsü kendi işini yapar, sonunda kaçırır: %s" % [Huy.HUY[t], saw.keys()])
	# Özel yaratıklar.
	two = only.call([[kat.SLEEPER, mid]])
	kat._show(0, 0, Vector2(250, 140))
	tick.call(60)
	check(int(two[0].state) == 0, "uyurgezer ekranı görmez")
	kat._flee(two[0], Vector2i.LEFT, [0], false, 1)
	check(int(two[0].state) == 1, "ama çarpılınca kaçar")
	two = only.call([[kat.GIANT, mid]])
	kat._flee(two[0], Vector2i.LEFT, [0])
	check(int(two[0].state) == 0, "kapıya sığmayan ilk seferde zıplar")
	kat._flee(two[0], Vector2i.LEFT, [0])
	check(int(two[0].state) == 1, "ikincide kaçar")
	two = only.call([[kat.TWOFACE, mid]])
	kat._flee(two[0], Vector2i.LEFT, [0])
	check(kat.beasts.size() == 2 and kat.beasts[1].dir == Vector2i.RIGHT, "iki yüzlü ikiye ayrılır")
	# Çarpışma: kaçan, yolundakini de kaçırır.
	two = only.call([[0, Vector2(260, 134)], [6, Vector2(500, 134)]])
	kat._flee(two[0], Vector2i.RIGHT, [0])
	tick.call(200)
	check(int(two[1].state) == 5, "panik yolda bulaşır")
	# Sağ tık: flaş dondurur.
	two = only.call([[0, mid]])
	two[0].goal = Vector2(400, 180)
	kat.pad.clear()
	kat.pad.alt = true
	kat.step(STEP)
	var stood: Vector2 = two[0].at
	tick.call(20)
	check(kat.flash > 0.0 and two[0].at == stood, "flaş gezeni dondurur")
	tick.call(400)
	# Karışım, çift, kaynaşma.
	only.call([[0, mid], [3, Vector2(100, 140)]])
	kat._show(0, 0, Vector2(250, 140), {"life": 9.0})
	kat._drop({"t": 1, "who": 3, "age": 0.0}, Vector2(256, 144))
	check(kat.shows.size() == 1 and int(kat.shows[0].kind) == 0 and p.dex.has("korku:kar_0") and p.job_count("korku", "karisim") == 1, "iki ekran karışır: KÖR RANDEVU")
	kat._show(2, 6, Vector2(500, 140), {"life": 9.0})
	kat._drop({"t": 2, "who": 7, "age": 0.0}, Vector2(500, 144))
	check(p.dex.has("korku:cift_2") and p.job_count("korku", "cift") == 1, "aynı huydan ikisi ÇİFT olur")
	for kind in 10:
		var list: Array = only.call([[0, Vector2(280, 134)], [3, Vector2(360, 150)], [6, Vector2(120, 134)], [9, Vector2(520, 134)], [0, Vector2(320, 300)], [kat.SLEEPER, Vector2(300, 170)], [kat.GIANT, Vector2(350, 120)]])
		runs = kat.huy.runs
		kat._effect(kind, mid, [Huy.PAIRS[kind][0], Huy.PAIRS[kind][1]] if kind < 6 else [kind - 6, kind - 6])
		tick.call(560)
		check(kat.huy.runs >= runs + 2 and list.all(func(j: Dictionary) -> bool: return j.at.is_finite() and int(j.state) in [0, 5]) and kat.acts.is_empty(), "%s kaçırır, kimse yarıda kalmaz: %d kaçan" % [Huy.entry_of(kind), kat.huy.runs - runs])
	only.call([])
	kat.huy.xp.assign([Huy.XP[1], Huy.XP[1], 0, 0])
	kat.huy.glue.fill(0)
	var born := false
	for i in Huy.GLUE:
		born = kat.huy.sewn(kat, 0)
	check(born and kat.huy.saved == [0], "iki huy kaynaşır: %s" % [kat.huy.pack()])
	kat._born(0, Vector2(300, 100))
	check(kat.crew.size() == 1 and p.dex.has("korku:kay_0"), "kamera takılır")
	kat.huy.saved.append(5)
	kat._camera(5, Vector2(460, 100))
	drag.call(kat.crew[0].at, Vector2(200, 100))
	check(kat.crew.size() == 2 and kat.crew[0].at == Vector2(200, 100), "kamera tutulup taşınır")
	drag.call(kat.crew[0].at, kat.crew[1].at)
	check(not kat.finale.is_empty() and int(kat.finale.kind) == 0 and p.dex.has("korku:son_0") and kat.huy.saved.is_empty() and kat.crew.is_empty(), "karşı iki kamera SON olur ve harcanır")
	tick.call(300)
	check(kat.finale.is_empty(), "SON biter")
	# Gece: yeterince kaçınca bina değişir.
	var nights: int = kat.nights
	kat.night_out = kat.NIGHT - 1
	two = only.call([[0, Vector2(600, 134)]])
	kat.night_out = kat.NIGHT - 1
	kat._flee(two[0], Vector2i.RIGHT, [0])
	tick.call(60)
	check(kat.nights == nights + 1 and p.job_count("korku", "gece") >= 1, "gece biter, sıradaki bina gelir")
	# Olaylar: hepsi başlar, biter, kimseyi kilitli bırakmaz.
	for event: Dictionary in W3Kats.fact("korku", "EVENTS"):
		only.call([[0, mid], [3, Vector2(120, 300)]])
		kat._start_event(event)
		for i in 60 * 5:
			kat.pad.clear()
			kat.bot(STEP)
			kat.step(STEP)
		kat._event_left = 0.0
		tick.call(2)
		check(kat._event.is_empty() and not kat.locked and kat.moon < 0 and kat.beasts.size() <= kat.MOST + 8, event.id + ": olay başlar ve biter")
	kat.huy.xp.assign([200, 50, 3, 40])
	kat.huy.glue.assign([1, 2, 0, 4, 0, 6])
	kat.huy.saved.assign([2, 4])
	kat.huy.runs = 95
	kat.finish()
	var kept: Variant = JSON.parse_string(JSON.stringify(p.state()))
	# AYNA KORİDORU ve ekrana flaş.
	kat.wild_skip()
	if not kat._event.is_empty():
		kat._event_left = 0.0
		kat.step(STEP)
	kat._event_next = 9999.0
	var glass: Dictionary = W3Kats.fact("korku", "EVENTS").filter(func(item: Dictionary) -> bool: return item.id == "ayna")[0]
	var show: Dictionary = {}
	only.call([])
	kat._start_event(glass)
	kat.mirror_col = 0
	kat._show(0, 0, Vector2(150, 140))
	check(kat.shows.size() == 2 and kat.shows.any(func(one: Dictionary) -> bool: return bool(one.copy) and is_equal_approx(one.at.x, 286.0) and one.at.y == 140.0), "bırakılan ekran aynanın öbür yanına ters yansır")
	kat._show(0, 0, Vector2(560, 140))
	check(kat.shows.size() == 3, "aynaya uzak oda yansımaz")
	two = only.call([[0, Vector2(330, 140)], [0, Vector2(100, 140)]])
	kat._show(0, 0, Vector2(150, 140))
	tick.call(30)
	check(int(two[0].state) == 1 and int(two[1].state) == 1, "iki odadaki de kaçar")
	kat._event_left = 0.0
	tick.call(1)
	only.call([])
	kat._show(0, 0, Vector2(150, 140))
	check(kat.mirror_col < 0 and kat.shows.size() == 1, "olay bitince ayna kalkar")
	var snap := func(where: Vector2) -> void:
		kat.flash_wait = 0.0
		kat.flash = 0.0
		kat.pad.clear()
		kat.pad.aim = where
		kat.pad.alt = true
		kat.step(STEP)
		kat.pad.clear()
	for t in 4:
		var ends: Array = []
		for turned: bool in [false, true]:
			two = only.call([[0 if t > 0 else 3, mid]])
			show = kat._show(t, t * 3, Vector2(250, 140), {"life": 2.0})
			show.age = -1.0
			if turned:
				var had: float = show.left
				snap.call(show.at - Vector2(0, 14))
				check(show.turned and float(show.left) > had + 1.1 and float(show.left) <= float(show.life), "ekrana çakan flaş ömrünü uzatır")
			for i in 400:
				if int(two[0].state) == 1:
					break
				tick.call(1)
			ends.append(two[0].dir)
		if t == 1:
			# Âşık çağrılır: süre bitince yaratığın öbür yanına geçip gider.
			ends[0] = kat.away(Vector2(250, 140), mid)
		check(ends[0] == -ends[1], "%s: flaşlanan ekranın yönü döner: %s" % [Huy.HUY[t], ends])
	only.call([])
	show = kat._show(0, 0, Vector2(250, 140))
	snap.call(Vector2(560, 300))
	check(not show.turned and kat.flash > 0.0, "boşa çakan flaş ekranı çevirmez")
	kat.shows.clear()
	kat._start_event(glass)
	kat.wild_end()
	check(kat.mirror_col < 0, "coşku aynayı geride bırakmaz")
	game.leave_kat()
	var back := W3Progress.new()
	back.on_disk = false
	back.restore(kept)
	game.progress = back
	game.enter_kat(game.rooms[at])
	check(game.kat.huy.xp == [200, 50, 3, 40] and game.kat.huy.glue == [1, 2, 0, 4, 0, 6] and game.kat.huy.saved == [2, 4] and game.kat.crew.size() == 2 and game.kat._open == 4, "huylar ve kameralar kayıttan döner: %s" % [game.kat.huy.pack()])
	game.leave_kat()
	var clean: Dictionary = Huy.new().pack()
	var broken: Array = [{}, {"xp": [1]}, 7]
	for part: Array in [["xp", [0, 0, 0, 9000]], ["xp", [0, "a", 0, 0]], ["glue", [0, 0]], ["saved", [9]], ["saved", [1, 1]], ["saved", [0, 1, 2, 3]], ["runs", -4]]:
		var bad := clean.duplicate(true)
		bad[part[0]] = part[1]
		broken.append(bad)
	for bad: Variant in broken:
		back.restore({"v": 2, "kamera": bad})
		back.opened = W3Progress.COINS
		game.enter_kat(game.rooms[at])
		check(game.kat.huy.pack() == clean, "bozuk kamera kaydı baştan kurulur: %s" % [bad])
		game.leave_kat()
	_korku_koca(at)
	for demo: Dictionary in W3Kats.fact("korku", "DEMOS"):
		fresh(W3Progress.COINS)
		game.enter_kat(game.rooms[at])
		game.kat.demo(demo.id)
		for i in 400:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
		check(game.progress.feat("korku") > 0.0, demo.id + ": F2 denemesi oynanır")
		game.leave_kat()


## HİÇBİR ŞEYDEN KORKMAYAN: tek ekran yetmez, üç oda yeter; kamera ve karışım yardım eder; binayı sürükler, geri getirir. Boş oturana ödemez.
func _korku_koca(at: int) -> void:
	fresh(W3Progress.COINS)
	var p := game.progress
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	kat.wild_skip()
	var tick := func(count: int) -> void:
		for i in count:
			kat.pad.clear()
			kat.clock += STEP
			kat.step(STEP)
	var calm := func() -> void:
		kat.beasts.clear()
		kat.shows.clear()
		kat.acts.clear()
		kat.crew.clear()
		kat.held = {}
		kat._event_next = 999.0
		kat._spawn_wait = 999.0
	# Ekrana bırak: elden geçer.
	var put := func(room: Vector2i) -> void:
		for i in 3:
			kat.pad.clear()
			kat.pad.aim = kat.koca.spot() if i == 0 else kat.ground(room).get_center()
			kat.pad.tap = i == 0
			kat.pad.fire = i < 2
			kat.step(STEP)
	# Tahmin: ok kadar oda sayısı da doğru.
	calm.call()
	var one: Dictionary = kat._beast(0, Vector2(320, 140), {"wait": 99.0, "lane": 0.0})
	var guess: int = kat.forecast(one, 0, [0], Vector2(250, 140))
	kat._show(0, 0, Vector2(250, 140))
	tick.call(260)
	check(guess == 2 and int(one.rooms) == guess, "oda tahmini tutar: %d, koştu %d" % [guess, int(one.rooms)])
	calm.call()
	one = kat._beast(0, Vector2(320, 140), {"wait": 99.0, "lane": 0.0})
	kat._show(0, 0, Vector2(604, 134), {"life": 60.0, "copy": true, "age": -9.0})
	check(kat.forecast(one, 0, [0], Vector2(250, 140)) >= 5, "tahmin yoldaki ekrandan dönüşü de sayar")
	# Üçlü giriş.
	calm.call()
	kat.moon = kat.cast[0]
	kat._enter()
	check(kat.beasts.size() == 3 and kat.beasts.all(func(j: Dictionary) -> bool: return int(j.n) == kat.cast[0]), "aynı yüzden üçü birlikte girer")
	kat.moon = -1
	# Kendiliğinden gelir.
	calm.call()
	kat._koca_in = 0.0
	tick.call(1)
	check(kat.koca.on and kat.koca.need == 3 and not kat.wild_ready(), "zamanı gelince taşınır, üç göz ister, coşku bekler")
	kat.koca.home = Vector2i(1, 0)
	tick.call(30)
	put.call(Vector2i(1, 0))
	tick.call(2)
	check(kat.shows.size() == 1 and kat.koca.lit == 0, "kendi odasındaki ekran umurunda değildir")
	kat.shows.clear()
	put.call(Vector2i(0, 0))
	put.call(Vector2i(0, 0))
	tick.call(2)
	check(kat.koca.lit == 1, "aynı odaya iki ekran bir göz sayılır")
	put.call(Vector2i(2, 0))
	tick.call(2)
	check(kat.koca.lit == 2 and kat.koca.phase == "otur" and kat.shows.size() == 3, "koca ekranları ekran sınırına takılmaz, iki oda yetmez")
	# Koşan ona çarpınca geri seker.
	one = kat._beast(9, Vector2(180, 134), {"wait": 99.0, "lane": 0.0})
	kat._flee(one, Vector2i.RIGHT, [0])
	var turned := false
	for i in 90:
		tick.call(1)
		turned = turned or one.dir == Vector2i.LEFT
	check(turned, "koşan Koca'ya çarpınca geri seker")
	var nights: int = kat.nights
	put.call(Vector2i(1, 1))
	tick.call(2)
	check(kat.koca.riding() and p.dex.has("korku:koca"), "üç odadan görünce kaçar")
	var runs: int = kat.huy.runs
	var xp: Array = kat.huy.xp.duplicate()
	tick.call(int(3.0 / STEP))
	var cars := range(6).map(func(i: int) -> Dictionary: return kat.koca.wagon(Vector2i(i % 3, i / 3)))
	check(cars.all(func(car: Dictionary) -> bool: return car.s < 0.6 and car.at.is_finite()), "altı oda da vagon olur")
	tick.call(int(3.0 / STEP))
	check(not kat.koca.on and kat.nights == nights + 1 and kat.koca.wagon(Vector2i(2, 1)).s == 1.0, "bina başka bina olup yerine döner")
	check(kat.huy.runs >= runs + 12 and range(4).all(func(i: int) -> bool: return kat.huy.xp[i] > xp[i]), "içindekiler dökülür, dört huy birden büyür: %d" % (kat.huy.runs - runs))
	check(kat._koca_in > 90.0 and kat.wild_ready(), "uzun süre tekrar gelmez")
	# Kamera bir, karışım iki göz.
	calm.call()
	kat.koca.start()
	kat.koca.home = Vector2i(1, 0)
	kat.koca.need = 4
	kat._camera(0, kat.ground(Vector2i(0, 1)).get_center())
	kat._show(1, kat.cast[0], kat.ground(Vector2i(2, 1)).get_center())
	put.call(Vector2i(2, 1))
	tick.call(2)
	check(kat.koca.lit == 3 and kat.shows.any(func(show: Dictionary) -> bool: return int(show.kind) >= 0 and show.get("koca", false)), "kamera bir, karışım iki göz sayılır: %d" % kat.koca.lit)
	# Boş oturan para kazanmaz, Koca gider.
	calm.call()
	kat.koca.start()
	var had: float = kat.gained
	tick.call(int(30.0 / STEP))
	check(not kat.koca.on and is_equal_approx(kat.gained, had), "kimse uğraşmazsa sıkılıp gider, ödemez")
	game.leave_kat()



func _test_nakliyat() -> void:
	const Parca := preload("res://scripts/w3/kat/w3_nakliyat_parca.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	var at := W3Progress.room_index("nakliyat")
	var dex: Array = W3Kats.fact("nakliyat", "DEX").map(func(item: Dictionary) -> String: return item.id)
	for recipe: Dictionary in Parca.RECIPES:
		check(str(recipe.id).begins_with("organ_") or recipe.id in dex, recipe.id + ": DEX satırı var")
	for i in 4:
		check(_plain(Parca.RECIPES[14 + i].how).contains(_plain(W3Kats.row("nakliyat", Parca.NEED[i]).name)), Parca.NEED[i] + ": evrim tarifi doğru geliştirmeyi yazar")
	for i in 6:
		check(str(Parca.RECIPES[18 + i].how).contains(" %d kez" % Parca.GLUE) and range(4).all(func(n: int) -> bool: return n in Parca.PAIRS[i] + Parca.PAIRS[5 - i]), "kaynaşma tarifi doğru sayıyı yazar, karşısı dört organı tamamlar: %d" % i)
	for i in range(1, 4):
		check(str(Parca.RECIPES[i].how).begins_with("%d organ" % Parca.OPEN_AT[i]), "organın açılma sayısı doğru yazılı: %d" % i)
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	check(kat.carried() == 0 and kat._open == 1 and kat.things.filter(func(item: Dictionary) -> bool: return item.kind == "organ").size() >= 2, "ilk girişte kamyon boş, yolda iki göz var")
	var tick := func(count: int) -> void:
		for i in count:
			game.kat.pad.clear()
			game.kat.clock += STEP
			game.kat.step(STEP)
	# Tut, taşı, bırak: hedef kamyonla birlikte kaydığı için yerler her adımda yeniden okunur.
	var drag := func(from: Callable, to: Callable) -> void:
		for i in 3:
			kat.pad.clear()
			kat.pad.aim = from.call() if i == 0 else to.call()
			kat.pad.tap = i == 0
			kat.pad.fire = true
			kat.step(STEP)
		kat.pad.clear()
		kat.pad.aim = to.call()
		kat.step(STEP)
	# Düz, boş yol; kamyonda yalnız verilen organlar.
	var only := func(plan: Dictionary, turn := 0) -> void:
		kat.things.clear()
		kat.homes.clear()
		kat.pits.clear()
		kat.acts.clear()
		kat.held = {}
		kat.swing = {}
		kat._event_next = 999.0
		kat._last_home = INF
		kat.tasin.next = INF
		kat.made = 1000000
		kat.points.clear()
		kat._clear_truck()
		kat.ang = turn * PI * 0.5
		kat._quarter = turn
		kat.spin = 0.0
		for slot: int in plan:
			kat.truck[slot] = kat._part(plan[slot])
		kat.pos = Vector2(400, 280.0 - kat.ride(kat.ang))
		kat.vel = Vector2(100, 0)
		kat.grounded = true
		kat.cam = Vector2(190, 0)
	only.call({})
	tick.call(60)
	check(kat.pos.x > 440.0 and kat.grounded and absf(kat.pos.y - 250.0) < 2.0, "boş kamyon da gider: x %d y %d" % [int(kat.pos.x), int(kat.pos.y)])
	# Tak: tut, kamyonun altına bırak.
	var eye: Dictionary = kat._loose(kat._part(0), Vector2(520, 264))
	drag.call(func() -> Vector2: return kat.sc(eye.at), func() -> Vector2: return kat.sc(kat.pos + kat.arm(1)))
	check(kat.carried() == 1 and not kat.truck[1].is_empty() and kat.facing(1) == 0, "organ kamyonun altına takılır")
	var bare: float = 78.0
	check(kat.top_speed() > bare * 1.4, "altta göz teker olur, hızlanır: %d" % int(kat.top_speed()))
	# Yer değiştir.
	kat.truck[7] = kat._part(3)
	drag.call(func() -> Vector2: return kat.sc(kat.pos + kat.arm(1)), func() -> Vector2: return kat.sc(kat.pos + kat.arm(7)))
	check(int(kat.truck[7].t) == 0 and int(kat.truck[1].t) == 3, "dolu yere bırakınca ikisi yer değiştirir")
	# Devril: yönler döner.
	only.call({0: 0, 4: 1, 7: 2, 10: 3})
	check([0, 4, 7, 10].map(func(slot: int) -> int: return kat.facing(slot)) == [0, 1, 2, 3], "dört yan dört yöne bakar")
	kat.pad.clear()
	kat.pad.aim = kat.sc(kat.pos)
	kat.pad.tap = true
	kat.pad.fire = true
	kat.step(STEP)
	tick.call(110)
	check(kat._quarter == 1 and kat.facing(4) == 0 and kat.facing(0) == 3 and kat.grounded and p.job_count("nakliyat", "takla") == 1, "tıkla: bir yüz öne devrilir, ön alta gelir: %d" % kat._quarter)
	# 16 iş: her organ her yönde kendi işini görür.
	kat.sira.runs = Parca.OPEN_AT[3]
	kat._opened_new()
	for t in 4:
		for face in 4:
			only.call({face * 3 + 1: t})
			kat.sira.done.fill(false)
			for i in 14:
				var x := 460.0 + i * 70.0
				if t * 4 + face in [1, 3, 6, 10]:
					kat._thing("koli", 0, Vector2(x, 230 if face != 2 else 120))
				elif t * 4 + face in [5, 8, 9, 13]:
					kat._thing("engel", i % 6, Vector2(460.0 + i * 150.0, 260))
				elif t * 4 + face == 7:
					kat._loose(kat._part(0), Vector2(x, 264))
			if t * 4 + face == 3:
				for i in 6:
					kat._thing("koli", 0, Vector2(200 + i * 20, 120))
			if t * 4 + face in [2, 15]:
				kat.homes.append({"uid": 5, "x": 700.0, "t": 1, "body": 0, "done": 0, "gold": false, "joy": 0.0, "tip": false, "got": {}})
			if t * 4 + face in [12, 14]:
				kat.pits.append({"x0": 560.0, "x1": 690.0, "bar": Vector2(619, 122), "used": false})
			for i in 260:
				if kat._quarter == 0:
					kat.ang = clampf(kat.ang, -0.3, 0.3)
				tick.call(1)
			check(kat.sira.done[t * 4 + face], "%s %s: %s" % [Parca.ORGAN[t], Parca.YON[face], Parca.JOBS16[t * 4 + face].name])
	# Çukur: trambolin geri atar, kimse düşüp kalmaz.
	only.call({})
	kat.pits.append({"x0": 480.0, "x1": 620.0, "bar": Vector2(550, 122), "used": false})
	tick.call(400)
	check(kat.pos.x > 640.0 and p.dex.has("nakliyat:trambolin"), "çukurdan trambolinle çıkar: %d" % int(kat.pos.x))
	# Teslim: doğru organ gider, yanlış geri döner.
	only.call({1: 0, 7: 1})
	kat.homes.append({"uid": 9, "x": 560.0, "t": 0, "body": 0, "done": 0, "gold": false, "joy": 0.0, "tip": false, "got": {}})
	var runs: int = kat.sira.runs
	var door := func() -> Vector2: return kat.sc(Vector2(kat.homes[0].x, 280) + kat.FACE[0])
	drag.call(func() -> Vector2: return kat.sc(kat.pos + kat.arm(7)), door)
	check(kat.homes[0].done == 0 and kat.carried() == 2, "yanlış organ kamyona geri döner")
	kat.truck[1].km = 20.0
	drag.call(func() -> Vector2: return kat.sc(kat.pos + kat.arm(1)), door)
	check(kat.homes[0].done == 1 and kat.carried() == 1 and kat.sira.runs == runs + 1 and p.job_count("nakliyat", "tam") == 1, "doğru organ teslim edilir, kamyondan gider, tam fiyat sayılır")
	check(kat.worth({"t": 0, "km": 8.0, "done": []}) > kat.worth({"t": 0, "km": 0.0, "done": []}) * 2.0 and kat.worth({"t": 0, "km": 80.0, "done": []}) == kat.worth({"t": 0, "km": 8.0, "done": []}), "uzun yol çok öder ama sınırı var")
	# Fırlat: BASKET.
	only.call({})
	kat.homes.append({"uid": 9, "x": 620.0, "t": 0, "body": 0, "done": 0, "gold": false, "joy": 0.0, "tip": false, "got": {}})
	kat._loose(kat._part(0), Vector2(520, 200), {"state": 1, "vel": Vector2(260, -40), "thrown": true})
	tick.call(60)
	check(kat.homes[0].done == 1 and p.dex.has("nakliyat:basket"), "kapıya fırlatılan organ da teslim olur")
	# Korumasız kaza kimseyi durdurmaz.
	only.call({1: 0, 2: 0})
	for i in 8:
		kat._thing("engel", i % 6, Vector2(500 + i * 90, 260))
	tick.call(600)
	check(kat.pos.x > 900.0 and is_finite(kat.pos.y) and is_finite(kat.ang), "çarpa çarpa da yol alır: %d" % int(kat.pos.x))
	# Kamyon dolunca en eski düşer.
	only.call({0: 0, 1: 0, 2: 0, 3: 0, 4: 0})
	var sixth := {"part": kat._part(1), "from": -1, "age": 0.0}
	kat._stick(sixth, 7)
	check(kat.carried() == kat.room_for() and kat.truck[0].is_empty() and int(kat.truck[7].t) == 1, "dolu kamyonda en eski organ düşer")
	# Karışımlar.
	for kind in 10:
		var pair: Array = Parca.PAIRS[kind] if kind < 6 else [kind - 6, kind - 6]
		only.call({6: pair[0], 7: pair[1]})
		check(kat.pairs_now().size() == 1 and int(kat.pairs_now()[0].kind) == kind, "yan yana iki organ %s eder" % Parca.entry_of(kind))
		for i in 6:
			kat._thing("engel", i, Vector2(520 + i * 60, 260))
		var before: float = kat.gained
		kat.horn = 0.0
		kat.pad.clear()
		kat.pad.alt = true
		kat.step(STEP)
		tick.call(330)
		check(p.dex.has("nakliyat:" + Parca.entry_of(kind)) and kat.gained > before and not kat.acts.any(func(act: Dictionary) -> bool: return int(act.kind) == kind) and kat.pos.is_finite(), "%s çalar, öder, biter" % Parca.name_of(Parca.entry_of(kind)))
	only.call({2: 0, 3: 1})
	check(kat.pairs_now().size() == 1, "köşede de yan yana sayılır")
	only.call({2: 0, 4: 1})
	check(kat.pairs_now().is_empty(), "arada boş yer varsa karışmaz")
	# Kaynaşma ve son.
	only.call({6: 0, 7: 1})
	kat.sira.xp.assign([Parca.XP[1], Parca.XP[1], 0, 0])
	kat.sira.glue.fill(0)
	for i in Parca.GLUE:
		kat.truck[6] = kat._part(0) if kat.truck[6].is_empty() else kat.truck[6]
		kat.honk(true)
	check(kat.sira.saved == [0] and int(kat.truck[6].kay) == 0 and kat.truck[7].is_empty() and p.dex.has("nakliyat:kay_0"), "iki organ DEMİRBAŞ olur")
	kat.sira.saved.append(5)
	kat.truck[9] = kat._part(2, 5)
	drag.call(func() -> Vector2: return kat.sc(kat.pos + kat.arm(6)), func() -> Vector2: return kat.sc(kat.pos + kat.arm(9)))
	check(not kat.finale.is_empty() and int(kat.finale.kind) == 0 and p.dex.has("nakliyat:son_0") and kat.sira.saved.is_empty() and kat.carried() == 0, "karşı iki demirbaş SON olur ve harcanır")
	tick.call(330)
	check(kat.finale.is_empty(), "SON biter")
	for kind in [1, 2]:
		kat._last(kind)
		tick.call(330)
		check(kat.finale.is_empty() and kat.pos.is_finite(), "SON %d biter" % kind)
	# ALÇAK ÜST GEÇİT ve EL FRENİ.
	kat.wild_skip()
	if not kat._event.is_empty():
		kat._event_left = 0.0
		kat.step(STEP)
	kat._event_next = 9999.0
	var bridge: Dictionary = W3Kats.fact("nakliyat", "EVENTS").filter(func(item: Dictionary) -> bool: return item.id == "gecit")[0]
	var brake := func(on: int, off: int) -> void:
		for i in on + off:
			kat.pad.clear()
			kat.pad.move.x = -1.0 if i < on else 0.0
			kat.step(STEP)
	only.call({0: 0})
	brake.call(90, 60)
	check(kat._quarter == 0, "uzun fren yalnız yavaşlatır")
	brake.call(6, 40)
	check(kat._quarter == 0, "tek kısa fren devirmez")
	brake.call(6, 5)
	brake.call(6, 110)
	check(kat._quarter == 1, "[A] iki kez kısa basılınca çeyrek tur öne devrilir: %d" % kat._quarter)
	only.call({6: 0, 7: 0, 0: 0})
	kat._start_event(bridge)
	check(kat.bridge_x > kat.pos.x + 400.0 and kat.things.filter(func(item: Dictionary) -> bool: return item.kind == "engel").size() == 2, "köprü ileride belirir, ardında engel var")
	kat.pos.x = kat.bridge_x - 20.0
	kat.cam.x = kat.pos.x - 210.0
	tick.call(1)
	check(kat.carried() == 1 and not kat.truck[0].is_empty() and kat.things.filter(func(item: Dictionary) -> bool: return item.kind == "organ" and item.vel.x > 300.0).size() == 2, "üstteki organlar öne fırlar, alttaki kalır: %d" % kat.carried())
	check(kat.things.any(func(item: Dictionary) -> bool: return item.kind == "engel" and int(item.state) == 1), "fırlayanlar engelleri yıkar")
	check(kat.bridge_x > kat.pos.x + 400.0, "sıradaki köprü ileride")
	only.call({4: 0, 0: 0})
	kat.bridge_x = kat.pos.x + 10.0
	tick.call(1)
	check(kat.carried() == 2, "yandaki organ köprüye değmez")
	only.call({})
	kat.truck[7] = kat._part(0, 0)
	kat.bridge_x = kat.pos.x + 10.0
	tick.call(1)
	check(kat.carried() == 1, "demirbaş sökülmez")
	only.call({})
	kat.pits.append({"x0": 900.0, "x1": 1030.0, "bar": Vector2(960, 122), "used": false})
	check(kat.pit_at(kat._bridge(920.0)).is_empty(), "köprü çukura kurulmaz")
	kat._event_left = 0.0
	tick.call(1)
	check(kat.bridge_x < 0.0 and kat._event.is_empty(), "olay bitince köprü kalkar")
	kat._start_event(bridge)
	kat.wild_end()
	check(kat.bridge_x < 0.0, "coşku köprüyü geride bırakmaz")
	game.leave_kat()
	# Olaylar: robotla hepsi başlar, biter.
	for event: Dictionary in W3Kats.fact("nakliyat", "EVENTS"):
		game.enter_kat(game.rooms[at])
		kat = game.kat
		kat.demo("dolu")
		kat._start_event(event)
		var from: float = kat.pos.x
		for i in 60 * 7:
			kat.pad.clear()
			kat.bot(STEP)
			kat.clock += STEP
			kat.step(STEP)
		kat._event_left = 0.0
		tick.call(100)
		check(kat._event.is_empty() and kat.giant.is_empty() and kat.pos.x > from + 400.0 and kat.things.size() < 140, "%s: olay başlar ve biter, yol %d" % [event.id, int(kat.pos.x - from)])
		game.leave_kat()
	game.enter_kat(game.rooms[at])
	kat = game.kat
	kat.sira.xp.assign([200, 50, 3, 40])
	kat.sira.glue.assign([1, 2, 0, 4, 0, 6])
	kat.sira.saved.assign([2, 4])
	kat.sira.runs = 95
	kat.sira.done[5] = true
	kat.finish()
	var kept: Variant = JSON.parse_string(JSON.stringify(p.state()))
	game.leave_kat()
	var back := W3Progress.new()
	back.on_disk = false
	back.restore(kept)
	game.progress = back
	game.enter_kat(game.rooms[at])
	check(game.kat.sira.xp == [200, 50, 3, 40] and game.kat.sira.glue == [1, 2, 0, 4, 0, 6] and game.kat.sira.saved == [2, 4] and game.kat.sira.done[5] and game.kat.truck.filter(func(part: Dictionary) -> bool: return int(part.get("kay", -1)) >= 0).size() == 2 and game.kat._open == 4, "organlar ve demirbaşlar kayıttan döner")
	game.leave_kat()
	var clean: Dictionary = Parca.new().pack()
	var broken: Array = [{}, {"xp": [1]}, 7]
	for part: Array in [["xp", [0, 0, 0, 9000]], ["xp", [0, "a", 0, 0]], ["glue", [0, 0]], ["saved", [9]], ["saved", [1, 1]], ["saved", [0, 1, 2, 3]], ["runs", -4], ["done", [1]], ["done", 5]]:
		var bad := clean.duplicate(true)
		bad[part[0]] = part[1]
		broken.append(bad)
	for bad: Variant in broken:
		back.restore({"v": 2, "yuk": bad})
		back.opened = W3Progress.COINS
		game.enter_kat(game.rooms[at])
		check(game.kat.sira.pack() == clean, "bozuk yük kaydı baştan kurulur: %s" % [bad])
		game.leave_kat()
	for demo: Dictionary in W3Kats.fact("nakliyat", "DEMOS"):
		fresh(W3Progress.COINS)
		game.enter_kat(game.rooms[at])
		game.kat.demo(demo.id)
		for i in 400:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
		check(game.progress.feats.has("nakliyat") or game.kat.gained > 0.0, demo.id + ": F2 denemesi oynanır")
		game.leave_kat()
	_nakliyat_tasin(at)


## EV TAŞINIYOR: kuyruk uzar, organ vagonda çalışır, korna kuyruğu karıştırır, hepsi üst üste boşalır.
func _nakliyat_tasin(at: int) -> void:
	fresh(W3Progress.COINS)
	var p := game.progress
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	var tick := func(count: int) -> void:
		for i in count:
			kat.pad.clear()
			kat.clock += STEP
			kat.step(STEP)
	kat.sira.runs = 3
	kat.tasin.next = 0.0
	tick.call(5)
	check(kat.tasin.phase == 0, "ilk dört teslimden önce sokak taşınmaz")
	kat.demo("tasin")
	check(kat.tasin.on() and kat.tasin.wagons.size() == 1 and kat.tasin.wagons[0].ev and not kat.wild_ready(), "bir ev takılır, coşku bekler")
	tick.call(90)
	check(absf(kat.tasin.wagons[0].at.x - kat.tasin.place(0)) < 1.0, "ev kamyonun peşinde yerini alır")
	# Uçan engel kuyruğa takılır.
	var many: int = kat.tasin.wagons.size()
	var cone: Dictionary = kat._thing("engel", 1, kat.pos + Vector2(-60, 0))
	check(kat.tasin.take(cone) and int(cone.state) == 9 and kat.tasin.wagons.size() == many + 1 and not kat.tasin.wagons[-1].ev, "yoldaki şey de kuyruğa girer")
	kat.homes.append({"uid": 9001, "x": kat.pos.x - 40.0, "t": 1, "body": 2, "done": 0, "gold": false, "joy": 0.0, "tip": false, "got": {}})
	tick.call(1)
	check(kat.tasin.wagons[-1].ev and int(kat.tasin.wagons[-1].body) == 2 and not kat.homes.any(func(home: Dictionary) -> bool: return int(home.uid) == 9001), "geçilen ev küsmez, kuyruğa takılır")
	# Elle ver: hangi organ olsa alır, kamyondan gider.
	tick.call(60)
	var wagon: Dictionary = kat.tasin.wagons[0]
	var slot: int = range(12).filter(func(i: int) -> bool: return not kat.truck[i].is_empty() and int(kat.truck[i].t) != int(wagon.t))[0]
	var held: Dictionary = {"part": kat.truck[slot], "from": slot, "age": 0.0}
	kat.truck[slot] = {}
	var before: float = kat.gained
	var runs: int = kat.sira.runs
	kat._release(held, wagon.at + Vector2(0, -30))
	tick.call(20)
	check(wagon.got == held.part and kat.sira.runs == runs + 1 and kat.gained > before, "vagon her organı alır ve öder")
	check(kat.tasin.at(wagon.at + Vector2(0, -30)).get("uid", -1) != wagon.uid, "dolu vagon ikinci organı almaz")
	# Dört organ dört iş.
	for t in 4:
		while kat.tasin.wagons.size() > 1:
			kat.tasin.wagons.pop_back()
		kat.things.clear()
		wagon.got = kat._part(t)
		wagon.wait = 0.0
		wagon.work = 0.0
		kat._clear_truck()
		kat._thing("koli", 0, wagon.at + Vector2(-40, -60))
		if t == 3:
			kat._thing("engel", 2, wagon.at + Vector2(-90, -20))
		kat.tasin._work(0, wagon, STEP)
		var ok: bool = [kat.things[0].pull and kat.things[0].gold, int(kat.things[0].state) == 9, kat.things.size() > 1, kat.tasin.wagons.size() == 2][t]
		check(ok and float(wagon.work) > 0.0, "%s vagonda çalışır" % kat.tasin.WORK[t])
	check(kat.tasin.pull() > 0.0, "el kuyruğu iter")
	# Korna: yan yana iki organlı vagon karışır, son dikiş kamyona kalır.
	kat.tasin.wagons[0].got = kat._part(0)
	kat.tasin.wagons[1].got = kat._part(1)
	kat.sira.xp.assign([200, 200, 0, 0])
	kat.sira.glue.fill(0)
	for i in 12:
		kat.acts.clear()
		kat.honk(true)
	check(p.dex.has("nakliyat:kar_0") and int(kat.sira.glue[0]) == 6 and kat.sira.saved.is_empty(), "kuyruk karışır, dikişe sayılır, son dikiş kamyonda atılır: %s" % [kat.sira.glue])
	# Sınır ve bitiş.
	for i in 12:
		kat.tasin.take(kat._thing("engel", i % 6, kat.pos))
	check(kat.tasin.wagons.size() == kat.tasin.MOST, "kuyruk sınırlı")
	kat.tasin.left = 0.01
	tick.call(3)
	check(kat.tasin.phase == 2 and kat.tasin.wagons.is_empty() and kat.tasin.site.list.size() == kat.tasin.MOST, "süre bitince hepsi boşalır")
	tick.call(180)
	check(kat.tasin.phase == 0 and kat.tasin.site.get("full", false) and p.dex.has("nakliyat:tasin") and kat.tasin.next > 20.0, "yığın site olur, sıradaki taşınma beklenir")
	# Dokunulmayan kuyruk organ parası ödemez.
	kat._clear_truck()
	kat.tasin.start()
	runs = kat.sira.runs
	tick.call(60 * 30)
	check(kat.tasin.phase == 0 and kat.sira.runs == runs, "dokunmadan da biter, teslim saymaz")
	kat.tasin.start()
	kat.wild_start()
	check(kat.tasin.phase == 0 and kat.tasin.wagons.is_empty(), "coşku kuyruk bırakmaz")
	kat.wild_end()
	# Kaçan müşteri: aradığı organ varsa bir süre yanında koşar, sonra kalır.
	kat.homes.clear()
	kat._last_home = INF
	kat.tasin.next = 999.0
	kat._event_next = 999.0
	kat._clear_truck()
	kat.truck[7] = kat._part(1)
	kat.homes.append({"uid": 9002, "x": kat.pos.x - 90.0, "t": 1, "body": 2, "done": 0, "gold": false, "joy": 0.0, "tip": false, "got": {}})
	tick.call(90)
	check(not kat.homes.is_empty() and kat.pos.x - float(kat.homes[0].x) < 100.0, "kaçan müşteri yetişir")
	tick.call(200)
	check(kat.homes.is_empty() or kat.pos.x - float(kat.homes[0].x) > 100.0, "sonsuza kadar koşmaz")
	# Tutma: ekranda kayan organın az önceki yeri de tutulur.
	kat.vel.x = 300.0
	kat.things.clear()
	var eye: Dictionary = kat._loose(kat._part(0), kat.pos + Vector2(200, 0))
	check(kat.loose_at(eye.at + Vector2(60, 0), 38.0) == eye and kat.loose_at(eye.at - Vector2(60, 0), 38.0).is_empty(), "hızlı giderken organ rahat tutulur")
	game.leave_kat()


func _test_kale() -> void:
	const Kadro := preload("res://scripts/w3/kat/w3_kale_kadro.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	var at := W3Progress.room_index("kale")
	var dex: Array = W3Kats.fact("kale", "DEX").map(func(item: Dictionary) -> String: return item.id)
	for recipe: Dictionary in Kadro.RECIPES:
		check(str(recipe.id).begins_with("huy_") or recipe.id in dex, recipe.id + ": DEX satırı var")
	for i in 4:
		check(_plain(Kadro.RECIPES[14 + i].how).contains(_plain(W3Kats.row("kale", Kadro.NEED[i]).name)), Kadro.NEED[i] + ": evrim tarifi doğru geliştirmeyi yazar")
	for i in 6:
		check(str(Kadro.RECIPES[18 + i].how).contains(" %d kez" % Kadro.GLUE) and range(4).all(func(n: int) -> bool: return n in Kadro.PAIRS[i] + Kadro.PAIRS[5 - i]), "kaynaşma tarifi doğru sayıyı yazar, karşısı dört huyu tamamlar: %d" % i)
	for i in range(1, 4):
		check(str(Kadro.RECIPES[i].how).begins_with("%d gol" % Kadro.OPEN_AT[i]), "huyun açılma sayısı doğru yazılı: %d" % i)
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	check(kat.net.is_empty() and kat._open == 1 and kat.men.size() >= 7, "ilk girişte file boş, sahada altı oyuncu bir top var")
	var tick := func(count: int, fire := false, aim := Vector2.INF) -> void:
		for i in count:
			game.kat.pad.clear()
			game.kat.pad.fire = fire
			if aim != Vector2.INF:
				game.kat.pad.aim = aim
			game.kat.clock += STEP
			game.kat.step(STEP)
	# Boş saha, kale verilen yerde; yedek gelmez.
	var only := func(a: Vector2, b: Vector2) -> void:
		kat.men.clear()
		kat.shots.clear()
		kat.acts.clear()
		kat.net.clear()
		kat.fly = {}
		kat.grab = -1
		kat.posts[0] = a
		kat.posts[1] = b
		kat._old_mid = kat.mid()
		kat._idle = 0.0
		kat._spawn = 999.0
		kat._event_next = 999.0
		kat.score_now = 0
		kat.keeper.power = 1
		kat.keeper.out = 0.0
		kat.gate = Vector2(604, 212)
	var hold := func(post: int) -> void:
		kat.pad.clear()
		kat.pad.aim = kat.posts[post]
		kat.pad.tap = true
		kat.pad.fire = true
		kat.step(STEP)
	var bag := func(kinds: Array) -> Array[Dictionary]:
		var out: Array[Dictionary] = []
		for t: int in kinds:
			out.append({"t": t, "gold": false, "card": false, "at": kat.clock, "fan": false})
		return out
	# Tut, çek: öbür direk çakılı, aradaki yutulur.
	only.call(Vector2(150, 180), Vector2(150, 240))
	for i in 3:
		kat._man(Vector2(220, 192 + i * 12), {"calm": 99.0})
	kat._man(Vector2(400, 300), {"calm": 99.0})
	hold.call(0)
	check(kat.grab == 0, "yakın direk tutulur")
	tick.call(30, true, Vector2(290, 200))
	check(kat.posts[1].distance_to(Vector2(150, 240)) < 3.0 and kat.posts[0].distance_to(Vector2(290, 200)) < 3.0, "öbür direk yerinde kalır")
	check(kat.net.size() == 3 and kat.men.size() == 1, "file üstünden geçtiği üç kişiyi yutar, uzaktakini değil: %d" % kat.net.size())
	tick.call(60, true, Vector2(560, 200))
	check(kat.posts[0].distance_to(kat.posts[1]) < kat.stretch() + 2.0 and kat.posts[1].x > 240.0, "lastik bitince öbür direk peşinden gelir")
	# Bırak: çakılı direğe doğru uçar, içindekiler şut olur, gol sayılır.
	only.call(Vector2(210, 212), Vector2(330, 212))
	kat.net = bag.call([0, 0, 0])
	hold.call(0)
	tick.call(20, true, Vector2(200, 212))
	var goals: int = kat.kadro.runs
	tick.call(1)
	check(not kat.fly.is_empty() and kat.fly.dir.x > 0.95, "kale çakılı direğe doğru fırlar")
	tick.call(150)
	check(kat.kadro.runs == goals + 1 and kat.net.is_empty() and kat.fly.is_empty() and p.job_count("kale", "gol") >= 1, "kaleye bırakınca gol olur")
	# Boş file de uçar, yolda yutar.
	only.call(Vector2(210, 212), Vector2(330, 212))
	kat._man(Vector2(420, 212), {"calm": 99.0})
	kat.launch(Vector2.RIGHT, 1.0)
	tick.call(12)
	check(kat.net.size() == 1 and kat.men.is_empty(), "uçan boş kale de yutar")
	# Kaleci: yetersiz topak döner, yorulur, sonunda girer.
	only.call(Vector2(210, 190), Vector2(210, 240))
	kat.keeper.power = 4
	kat._shot(Vector2(560, kat.keeper.y), Vector2(400, 0), bag.call([0]))
	goals = kat.kadro.runs
	tick.call(20)
	check(kat.kadro.runs == goals and kat.keeper.power == 3 and kat.men.size() == 1, "kaleci cılız topağı tutar, yorulur; oyuncu yere düşer")
	kat._shot(Vector2(560, kat.keeper.y), Vector2(400, 0), bag.call([0, 0, 0]))
	tick.call(20)
	check(kat.kadro.runs == goals + 1 and p.dex.has("kale:kaleci"), "kalabalık topak kaleciyle birlikte girer")
	# Duvar ve ver kaç.
	only.call(Vector2(300, 180), Vector2(300, 240))
	kat._shot(Vector2(400, 130), Vector2(120, -420), bag.call([0, 0]))
	tick.call(20)
	check(int(kat.shots[0].bounce) == 1 if not kat.shots.is_empty() else true, "duvardan seker")
	only.call(Vector2(300, 180), Vector2(300, 240))
	var back_shot: Dictionary = kat._shot(Vector2(420, 210), Vector2(-420, 0), bag.call([0, 0]))
	back_shot.age = 0.5
	tick.call(30)
	check(kat.net.size() == 2 and kat.passes == 1 and p.dex.has("kale:verkac"), "seken topak fileye dönerse ver kaç olur")
	# Kaleye gitmeyen topak dağılır, oyuncular kaybolmaz.
	only.call(Vector2(100, 180), Vector2(100, 240))
	kat._shot(Vector2(300, 212), Vector2(60, 0), bag.call([0, 0, 0]))
	tick.call(5)
	check(kat.men.size() == 3 and kat.shots.is_empty(), "duran topak dağılır, üç oyuncu geri gelir")
	# Düdük.
	only.call(Vector2(200, 180), Vector2(200, 240))
	for i in 4:
		kat._man(Vector2(330, 150 + i * 40))
	kat.pad.clear()
	kat.pad.alt = true
	kat.step(STEP)
	check(kat.whistle > 4.0 and kat.pull > 0.0, "sağ tık düdük çalar")
	tick.call(100)
	check(kat.net.size() >= 2, "düdükle kaleye koşanlar fileye girer: %d" % kat.net.size())
	# Kart ve huylar.
	kat.kadro.runs = Kadro.OPEN_AT[3]
	kat._opened_new()
	check(kat._open == 4, "gol attıkça dört huy açılır")
	only.call(Vector2(300, 180), Vector2(300, 240))
	kat._man(Vector2(340, 210), {"t": 2, "think": 9.0})
	hold.call(0)
	tick.call(2, true, Vector2(306, 180))
	check(p.dex.has("kale:kimse"), "YATAN kale yaklaşınca kendi düşer")
	only.call(Vector2(100, 180), Vector2(100, 240))
	kat._man(Vector2(400, 210), {"t": 3, "age": 6.0, "think": 9.0})
	var near: Dictionary = kat._man(Vector2(430, 210), {"think": 9.0})
	tick.call(3)
	check(near.card, "HAKEM kart gösterir")
	# Karışımlar: son iki oyuncu belirler.
	for kind in 10:
		var pair: Array = Kadro.PAIRS[kind] if kind < 6 else [kind - 6, kind - 6]
		only.call(Vector2(210, 184), Vector2(210, 242))
		for i in 8:
			kat._man(Vector2(470 + (i % 4) * 26, 130 + (i / 4) * 165), {"t": i % 4, "calm": 1.0})
		kat.net = bag.call([3, 0] + pair)
		check(kat.mix_of(kat.net) == kind and kat.mix_of(bag.call(pair + [-1])) == kind, "son iki oyuncu %s eder, araya giren top sayılmaz" % Kadro.entry_of(kind))
		var before: float = kat.gained
		kat.launch(Vector2.RIGHT, 1.0)
		tick.call(420)
		check(p.dex.has("kale:" + Kadro.entry_of(kind)) and kat.gained > before and kat.acts.is_empty() and kat.shots.size() < 4, "%s çalışır, öder, biter" % Kadro.name_of(Kadro.entry_of(kind)))
	# Transfer ve son.
	only.call(Vector2(210, 184), Vector2(210, 242))
	kat.kadro.xp.assign([Kadro.XP[1], Kadro.XP[1], 0, 0])
	kat.kadro.glue.fill(0)
	kat.kadro.saved.clear()
	for i in Kadro.GLUE:
		kat._kick_off(Vector2(210, 212), Vector2.RIGHT, bag.call([0, 1]), 1.0, 1.0)
	check(kat.kadro.saved == [0] and p.dex.has("kale:kay_0"), "iki futbolcu TRANSFER olur")
	for i in 5:
		kat._man(Vector2(330 + i * 30, 200))
	kat.shots.clear()
	kat._auto[0] = 0.0
	kat.step(STEP)
	check(kat.shots.any(func(shot: Dictionary) -> bool: return shot.auto), "transfer kendi başına şut çeker")
	kat.kadro.saved.append(5)
	kat.grab = -1
	kat.pad.clear()
	kat.pad.aim = kat.SEATS[0]
	kat.pad.tap = true
	kat.pad.fire = true
	kat.step(STEP)
	check(kat.card == 0 and kat.grab == -1, "kulübedeki kart tutulur, direk tutulmaz")
	kat.pad.clear()
	kat.pad.aim = kat.SEATS[1]
	kat.step(STEP)
	check(not kat.finale.is_empty() and int(kat.finale.kind) == 0 and p.dex.has("kale:son_0") and kat.kadro.saved.is_empty(), "karşı iki transfer SON olur ve harcanır")
	tick.call(310)
	check(kat.finale.is_empty(), "SON biter")
	for kind in [1, 2]:
		kat._last(kind)
		tick.call(310)
		check(kat.finale.is_empty() and kat.mid().is_finite(), "SON %d biter" % kind)
	# Maç: beş gol, saha değişir.
	only.call(Vector2(210, 184), Vector2(210, 242))
	var wins: int = kat.kadro.wins
	for i in 5:
		kat._goal(kat._shot(Vector2(590, 212), Vector2(300, 0), bag.call([0])))
	check(kat.kadro.wins == wins + 1 and kat.score_now == 0 and kat.theme() == (wins + 1) % 4, "beş gol maçı bitirir, saha değişir")
	kat.kadro.wins = 500
	check(kat.need() <= kat.room_for(), "kaleci filenin aldığından fazlasını istemez")
	# PENALTI ve ALKIŞ.
	kat.wild_skip()
	if not kat._event.is_empty():
		kat._event_left = 0.0
		kat.step(STEP)
	kat._event_next = 9999.0
	var spot_kick: Dictionary = W3Kats.fact("kale", "EVENTS").filter(func(item: Dictionary) -> bool: return item.id == "penalti")[0]
	var crowd := func() -> void:
		only.call(Vector2(200, 183), Vector2(200, 241))
		for i in 3:
			kat._man(Vector2(270, 180 + i * 30), {"calm": 99.0, "think": 99.0, "goal": Vector2(270, 180 + i * 30), "t": 0})
	crowd.call()
	hold.call(0)
	tick.call(4, true, Vector2(200, 220))
	tick.call(1)
	check(kat.men.all(func(man: Dictionary) -> bool: return int(man.state) == 0) and not kat.fly.is_empty(), "kısa tık eskisi gibi yalnız zıplatır")
	crowd.call()
	hold.call(0)
	tick.call(30, true, Vector2(200, 232))
	tick.call(1)
	check(kat.men.size() == 3 and kat.men.all(func(man: Dictionary) -> bool: return int(man.state) == 1 and man.vel.x > 200.0), "direkler birleşip bırakılınca ALKIŞ yakındakileri ileri sektirir")
	var fee: float = kat.gained + kat._bank
	kat._clap()
	check(is_equal_approx(kat.gained + kat._bank, fee), "havadaki ya da yatan adam ALKIŞ'ta para etmez")
	kat._start_event(spot_kick)
	check(kat.spot_at != Vector2.ZERO and kat.OWN.has_point(kat.spot_at), "penaltı noktası sahada parlar")
	var shoot := func(full: bool) -> Dictionary:
		only.call(Vector2(260, 212), Vector2(340, 212))
		kat.spot_at = Vector2(300, 212)
		kat.keeper.power = 9
		if full:
			kat.net = bag.call([0])
		hold.call(0)
		tick.call(6, true, Vector2(240, 212))
		tick.call(1)
		return kat.fly.duplicate()
	var weak_fly: Dictionary = shoot.call(false)
	check(float(kat.keeper.out) <= 0.0 and not weak_fly.is_empty(), "boş file penaltı saymaz, kale yine uçar")
	var strong_fly: Dictionary = shoot.call(true)
	check(not strong_fly.is_empty() and is_equal_approx(float(strong_fly.strong), float(weak_fly.strong) * 1.6) and float(kat.keeper.out) > 1.0 and absf(float(kat.keeper.y) - kat.gate.y) > 20.0, "dolu fileyle 1,6 kat güçlü çıkar, kaleci köşeye yatar: %s" % [strong_fly])
	goals = kat.kadro.runs
	tick.call(120)
	check(kat.kadro.runs == goals + 1, "tek kişilik penaltı da gol olur")
	kat._event_left = 0.0
	tick.call(1)
	check(kat.spot_at == Vector2.ZERO and kat._event.is_empty(), "olay bitince nokta söner")
	kat._start_event(spot_kick)
	kat.wild_end()
	check(kat.spot_at == Vector2.ZERO, "coşku noktayı geride bırakmaz")
	game.leave_kat()
	for event: Dictionary in W3Kats.fact("kale", "EVENTS"):
		game.enter_kat(game.rooms[at])
		kat = game.kat
		kat.demo("dolu")
		kat._start_event(event)
		if event.id == "otobus":
			for i in 4:
				kat._hit_bus()
			check(kat.bus.is_empty() and p.dex.has("kale:otobus"), "otobüs dört vuruşta patlar")
		for i in 60 * 7:
			kat.pad.clear()
			kat.bot(STEP)
			kat.clock += STEP
			kat.step(STEP)
		kat._event_left = 0.0
		tick.call(100)
		check(kat._event.is_empty() and kat.bus.is_empty() and kat.gained > 0.0 and kat.men.size() < 60 and kat.mid().is_finite(), "%s: olay başlar ve biter, adam %d" % [event.id, kat.men.size()])
		game.leave_kat()
	game.enter_kat(game.rooms[at])
	kat = game.kat
	kat.kadro.xp.assign([200, 50, 3, 40])
	kat.kadro.glue.assign([1, 2, 0, 4, 0, 5])
	kat.kadro.saved.assign([2, 4])
	kat.kadro.runs = 95
	kat.kadro.wins = 6
	kat.finish()
	var kept: Variant = JSON.parse_string(JSON.stringify(p.state()))
	game.leave_kat()
	var back := W3Progress.new()
	back.on_disk = false
	back.restore(kept)
	game.progress = back
	game.enter_kat(game.rooms[at])
	check(game.kat.kadro.xp == [200, 50, 3, 40] and game.kat.kadro.glue == [1, 2, 0, 4, 0, 5] and game.kat.kadro.saved == [2, 4] and game.kat.kadro.wins == 6 and game.kat._open == 4 and game.kat.theme() == 2, "huylar, transferler ve maç kayıttan döner")
	game.leave_kat()
	var clean: Dictionary = Kadro.new().pack()
	var broken: Array = [{}, {"xp": [1]}, 7]
	for part: Array in [["xp", [0, 0, 0, 9000]], ["xp", [0, "a", 0, 0]], ["glue", [0, 0]], ["saved", [9]], ["saved", [1, 1]], ["saved", [0, 1, 2, 3]], ["runs", -4], ["wins", "çok"]]:
		var bad := clean.duplicate(true)
		bad[part[0]] = part[1]
		broken.append(bad)
	for bad: Variant in broken:
		back.restore({"v": 2, "fikstur": bad})
		back.opened = W3Progress.COINS
		game.enter_kat(game.rooms[at])
		check(game.kat.kadro.pack() == clean, "bozuk fikstür kaydı baştan kurulur: %s" % [bad])
		game.leave_kat()
	for demo: Dictionary in W3Kats.fact("kale", "DEMOS"):
		fresh(W3Progress.COINS)
		game.enter_kat(game.rooms[at])
		game.kat.demo(demo.id)
		for i in 400:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
		check(game.progress.feats.has("kale") or game.kat.gained > 0.0, demo.id + ": F2 denemesi oynanır")
		game.leave_kat()
	_kale_rakip(at)


## RAKİP KALE DE KAÇTI: avlanır, çalar, ısırılır, sersemler, bütünüyle yutulur ve kendi yerine şutlanır.
func _kale_rakip(at: int) -> void:
	fresh(W3Progress.COINS)
	var p := game.progress
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	var duel: RefCounted = kat.rakip
	var tick := func(count: int) -> void:
		for i in count:
			kat.pad.clear()
			kat.clock += STEP
			kat.step(STEP)
	var alone := func() -> void:
		kat.men.clear()
		kat.shots.clear()
		kat.net.clear()
		kat.fly = {}
		kat.grab = -1
		kat._recoil = Vector2.ZERO
		kat._idle = 0.0
		kat._spawn = 999.0
		kat._event_next = 999.0
		kat.posts[0] = Vector2(120, 184)
		kat.posts[1] = Vector2(120, 242)
		kat._old_mid = kat.mid()
	var man := func() -> Dictionary:
		return {"t": 0, "gold": false, "card": false, "at": 0.0, "fan": false}
	kat.kadro.runs = 4
	duel.next = 0.0
	tick.call(5)
	check(duel.phase == 0, "beş golden önce rakip kale yerinde durur")
	kat.demo("rakip")
	check(duel.phase == 1 and not kat.wild_ready(), "kalkar, coşku bekler")
	# Kendi avlanır, dolunca bize şut çeker, o topak para etmez ama fileye düşer.
	alone.call()
	for i in 5:
		kat._man(Vector2(480 - i * 14, 170 + i * 18), {"calm": 99.0})
	var before: float = kat.gained
	var spat := false
	# İlk buluş ödülü sayılmasın.
	p.dex["kale:verkac"] = 1
	for i in 600:
		tick.call(1)
		kat._idle = 0.0
		if kat.shots.any(func(shot: Dictionary) -> bool: return shot.has("theirs")):
			spat = true
			break
	check(spat and duel.net.is_empty(), "rakip kale adam yutar, dolunca bize atar")
	tick.call(150)
	kat.finish()
	check(kat.net.size() == 5 and kat.passes >= 1, "attığı fileye düşerse hepsi bizimdir: %d" % kat.net.size())
	check(kat.gained - before < 12.0 and kat.kadro.runs == 14, "dokunmadan gol sayılmaz: %.1f" % (kat.gained - before))
	# Boş duran fileden çalar.
	alone.call()
	duel.net.clear()
	duel.hurt = 0.0
	duel._steal = 0.0
	kat.net.append(man.call())
	kat.net.append(man.call())
	duel.posts[0] = kat.posts[0] + Vector2(6, 0)
	duel.posts[1] = kat.posts[1] + Vector2(6, 0)
	duel._meet(STEP)
	check(kat.net.size() == 1 and duel.net.size() == 1, "boş duran fileden bir adam çalar")
	# Fileyi üstünden çek: direk gevşer, yuttukları bize geçer.
	kat.grab = 0
	duel._meet(STEP)
	check(duel.pips == duel.PIPS - 1 and kat.net.size() == 2 and duel.net.is_empty() and duel.hurt > 0.5, "üstünden geçen file ısırır, adamı geri alır")
	duel._meet(STEP)
	check(duel.pips == duel.PIPS - 1, "arka arkaya ısırılmaz")
	# Şut: karışımlı topak iki direk sayılır, gol de sayılır.
	kat.grab = -1
	duel.hurt = 0.0
	var goals: int = kat.kadro.runs
	kat._shot(duel.mid(), Vector2(300, 0), [man.call(), man.call()], 6)
	duel._meet(STEP)
	check(duel.pips == duel.PIPS - 3 and kat.kadro.runs == goals + 1, "ağzına giren şut hem gol hem iki direktir")
	duel.pips = 1
	duel.bite(Vector2.ZERO, 1)
	check(duel.phase == 2, "direkler bitince sersemler")
	# Yut, şutla.
	alone.call()
	duel.hurt = 0.0
	duel.posts[0] = Vector2(300, 190)
	duel.posts[1] = Vector2(300, 230)
	kat.posts[0] = Vector2(290, 184)
	kat.posts[1] = Vector2(310, 242)
	tick.call(1)
	check(duel.phase == 3 and kat.net.size() == 1 and kat.net[0].has("kale"), "sersem kale bütünüyle fileye girer")
	goals = kat.kadro.runs
	kat.launch(Vector2.RIGHT, 1.0)
	tick.call(200)
	check(duel.phase == 0 and p.dex.has("kale:kalegol") and kat.kadro.runs == goals + 1 and kat.gate == duel.HOME and duel.next > 20.0, "kale kendi yerine gol olur, sahaya yeni kale gelir")
	# Sersemken şutlamak da olur.
	kat.demo("rakip")
	alone.call()
	duel.posts[0] = Vector2(300, 190)
	duel.posts[1] = Vector2(300, 230)
	duel._dizzy("DENEME")
	duel.hurt = 0.0
	var shot: Dictionary = kat._shot(duel.mid() - Vector2(40, 0), Vector2(320, 0), [man.call()])
	tick.call(10)
	check(duel.phase == 4 and shot.men.any(func(one: Dictionary) -> bool: return one.has("kale")), "şutlanan sersem kale topağa yapışır")
	kat._scatter(shot)
	check(duel.phase == 2, "topak dağılırsa kale oracıkta sersem kalır")
	# Kendi haline bırakılınca da biter.
	kat.demo("rakip")
	for i in 60 * 50:
		tick.call(1)
		if duel.phase == 0:
			break
	check(duel.phase == 0 and kat.gate == duel.HOME and not kat.net.any(func(one: Dictionary) -> bool: return one.has("kale")), "dokunmadan da biter")
	kat.demo("rakip")
	duel.phase = 2
	duel._swallowed()
	kat.wild_start()
	check(duel.phase == 0 and not kat.net.any(func(one: Dictionary) -> bool: return one.has("kale")), "coşku rakip kaleyi geride bırakmaz")
	game.leave_kat()


## ADAMDAN DEV: kurulur, parçası çekilince kopar, zincire girer; hepsi kopunca dağılır; dokunulmazsa kendi iner ve ödemez.
func _gures_dev(kat: Node2D, only: Callable, tick: Callable) -> void:
	var p: W3Progress = kat.game.progress
	var dev: RefCounted = kat.dev
	var raise := func() -> void:
		only.call([0, 1, 2, 3, 0])
		dev.build()
		kat.pad.clear()
		tick.call(120, false, Vector2(320, 92))
	var tear := func(part: int) -> void:
		# Uç neredeyse oradan tut, gövdeden uzağa çek.
		if kat.rope.men.is_empty():
			kat.pad.aim = dev.limbs[part].pts[-1]
			kat.holding = true
		dev.grip = part
		for i in 90:
			if not dev.on or not dev.limbs[part].on:
				return
			kat.clock += STEP
			dev.step(STEP)
			dev.pull(dev.root(part) + Vector2(150 if part != 1 else -150, 0), STEP)
	raise.call()
	check(dev.ready() and dev.remain() == 5 and dev.core.size() == 5 and kat.men.is_empty(), "ringdekiler tırmanır, beş parçalı dev olur")
	check(dev.limbs.all(func(limb: Dictionary) -> bool: return limb.pts.size() == limb.men.size() + 1 and limb.men.all(func(man: Dictionary) -> bool: return man.has("gone"))), "her parça güreşçidendir")
	# Gerçek elle: ucundan tut, çek.
	var hand: Vector2 = dev.limbs[1].pts[-1]
	kat._catch_wait = 0.0
	kat.pad.clear()
	kat.pad.aim = hand
	kat.pad.tap = true
	kat.pad.fire = true
	kat.step(STEP)
	check(dev.grip == 1, "devin elinden tutulur: %d" % dev.grip)
	tick.call(20, true, hand)
	check(dev.has(1), "çekmeden kopmaz")
	var spot := hand
	for i in 60:
		spot += Vector2(-5, 0)
		if dev.has(1):
			tick.call(1, true, spot.clamp(Vector2(10, 90), Vector2(630, 290)))
	check(not dev.has(1) and kat.rope.men.size() == 2 and dev.grip < 0 and dev.remain() == 4, "çekince kol kopar, iki kişi zincirine girer: %d" % kat.rope.men.size())
	check(kat.rope.pts.size() == kat.rope.men.size() + 1 and kat.pairs_of(kat.rope.men).size() == 1, "kopan kol el ele kalır, karışımı hazırdır")
	# Zincir elindeyken de koparılır; biçimi değişir.
	tear.call(3)
	check(dev.legs() == 1 and kat.rope.men.size() == 4, "bacak zincirin ucuna takılır")
	var low := 999.0
	var high := 0.0
	for i in 120:
		dev.step(STEP)
		low = minf(low, dev.at.y)
		high = maxf(high, dev.at.y)
	check(high - low > 40.0, "tek bacakla zıplar: %d" % int(high - low))
	tear.call(4)
	for i in 90:
		dev.step(STEP)
	check(dev.legs() == 0 and dev.at.y > kat.land(dev.at.x) - 60.0, "bacaksız yere iner, sürünür")
	tear.call(2)
	var from: float = dev.at.x
	var far := 0.0
	for i in 90:
		dev.step(STEP)
		far = maxf(far, absf(dev.at.x - from))
	check(dev.remain() == 1 and dev.has(0) and far > 60.0, "yalnız kafası kalınca yuvarlanır: %d" % int(far))
	var gained: float = kat._bank + kat.gained
	tear.call(0)
	check(not dev.on and p.dex.has("gures:dev") and p.dex.has("gures:dev_kafa") and kat._bank + kat.gained > gained and kat.men.size() == 5, "son parça kopunca gövde dağılır, KATALOG'a yazar")
	check(kat.rope.men.size() == 9, "dokuz kişilik zincir elinde kalır: %d" % kat.rope.men.size())
	kat._drop_rope()
	# Vurdukça gevşer, parçası düşer.
	raise.call()
	for i in 5:
		dev.hurt = 0.0
		dev.hit(dev.at, Vector2(500, 0), 1.0)
	check(dev.remain() == 4 and kat.men.size() >= 1, "vurunca gevşer, bir parça kendi düşer")
	# Dokunulmayan dev para basmaz.
	raise.call()
	kat._pay_out(0.0)
	kat._bank = 0.0
	gained = kat.gained
	var runs: int = kat.ekip.runs
	tick.call(60 * 29, false, Vector2(320, 92))
	check(not dev.on and kat.gained - gained < 1.0 and kat.ekip.runs == runs, "dokunulmazsa yorulup iner, ödemez: %.2f" % (kat.gained - gained))
	check(kat.men.size() >= 14 and kat.men.all(func(man: Dictionary) -> bool: return not man.has("gone")), "kimse kaybolmaz: %d, uçan %d" % [kat.men.size(), kat.ekip.runs - runs])
	# Sıra: ikinci çağrı devdir; coşku ve son onu dağıtır.
	only.call([])
	kat._event = {}
	kat._to_champ = 0
	kat._calls = 1
	kat.step(STEP)
	check(dev.on and kat.champ.is_empty() and kat._to_champ > 0 and not kat.wild_ready(), "ikinci çağrıda dev kurulur, coşku onu bekler")
	kat._last(1)
	check(not dev.on and not kat.finale.is_empty(), "SON gelince dev dağılır")
	tick.call(310)
	# Bırakma işareti ve karışım önizlemesi.
	only.call([0, 1])
	kat.rope = {"men": [kat.men.pop_front()], "pts": [Vector2(320, 150), Vector2(320, 196)], "vel": [Vector2(700, 0), Vector2(700, 0)], "loop": false}
	kat.pad.aim = Vector2(320, 150)
	check(kat.clear_side() == 1, "hızlı savrulurken çıkacağı ip yanar")
	kat.men[0].at = Vector2(350, 230)
	check(kat.next_mix().get("kind", -1) == 0, "sıradaki güreşçinin karışımı önceden yazar")
	kat.rope.vel = [Vector2.ZERO, Vector2.ZERO]
	check(kat.clear_side() == 0, "dururken ip yanmaz")
	only.call([])


func _test_gures() -> void:
	const Ekip := preload("res://scripts/w3/kat/w3_gures_ekip.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	var at := W3Progress.room_index("gures")
	var dex: Array = W3Kats.fact("gures", "DEX").map(func(item: Dictionary) -> String: return item.id)
	for recipe: Dictionary in Ekip.RECIPES:
		check(str(recipe.id).begins_with("huy_") or recipe.id in dex, recipe.id + ": DEX satırı var")
	for i in 4:
		check(_plain(Ekip.RECIPES[14 + i].how).contains(_plain(W3Kats.row("gures", Ekip.NEED[i]).name)), Ekip.NEED[i] + ": evrim tarifi doğru geliştirmeyi yazar")
	for i in 6:
		check(str(Ekip.RECIPES[18 + i].how).contains(" %d kez" % Ekip.GLUE) and range(4).all(func(n: int) -> bool: return n in Ekip.PAIRS[i] + Ekip.PAIRS[5 - i]), "kaynaşma tarifi doğru sayıyı yazar, karşısı dört huyu tamamlar: %d" % i)
	for i in range(1, 4):
		check(str(Ekip.RECIPES[i].how).begins_with("%d güreşçi" % Ekip.OPEN_AT[i]), "huyun açılma sayısı doğru yazılı: %d" % i)
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	check(kat.rope.men.is_empty() and kat._open == 1 and kat.men.size() == 7, "ilk girişte altı güreşçi, bir hakem")
	var tick := func(count: int, fire := false, aim := Vector2.INF) -> void:
		for i in count:
			game.kat.pad.clear()
			game.kat.pad.fire = fire
			if aim != Vector2.INF:
				game.kat.pad.aim = aim
			game.kat.clock += STEP
			game.kat.step(STEP)
	# Boş ring: yalnız verilen güreşçiler durur, yenisi gelmez.
	var only := func(plan: Array) -> void:
		kat._drop_rope()
		kat.men.clear()
		kat.flocks.clear()
		kat.acts.clear()
		kat.champ = {}
		kat.pin = {}
		kat.finale = {}
		kat._spawn = 9999.0
		kat._event_next = 9999.0
		kat._to_champ = 9999
		kat._catch_wait = 0.0
		kat._idle = 0.0
		for i in plan.size():
			kat._man(Vector2(200 + i * 60, 0), {"t": plan[i], "calm": 99.0})
	# Fareyle yakala: ucu sıradakine götür.
	var hook := func(count: int) -> void:
		kat.pad.clear()
		kat.pad.aim = kat.men[0].at - Vector2(0, 30)
		kat.pad.tap = true
		kat.pad.fire = true
		kat.step(STEP)
		for i in 400:
			if kat.rope.men.size() >= count or kat.men.is_empty():
				break
			var way: Vector2 = kat.men[0].at - kat.tail()
			tick.call(1, true, kat.pad.aim + way.normalized() * 5.0)
	only.call([0, 0, 0, 0])
	hook.call(1)
	check(kat.rope.men.size() == 1 and kat.men.size() == 3, "tutunca güreşçi eline gelir")
	tick.call(40, true, Vector2(200, 170))
	check(kat.rope.pts[0].distance_to(Vector2(200, 170)) < 2.0 and kat.tail().y > 200.0 and kat.tail().y < 232.0, "güreşçi fareden sarkar: %d" % int(kat.tail().y))
	hook.call(3)
	check(kat.rope.men.size() == 3 and kat.men.size() == 1 and kat.pairs_of(kat.rope.men).size() == 2, "boş eli sıradakini tutar, zincir uzar: %d" % kat.rope.men.size())
	for i in kat.rope.men.size():
		check(absf(kat.rope.pts[i].distance_to(kat.rope.pts[i + 1]) - kat.length_of(kat.rope.men[i])) < 9.0, "zincir kopmaz, uzamaz: %d" % i)
	# Savur, bırak: ringden uçar.
	only.call([0, 0, 0])
	hook.call(3)
	tick.call(20, true, Vector2(180, 150))
	for i in 24:
		tick.call(1, true, Vector2(180 + i * 13, 150))
	var before: int = kat.ekip.runs
	tick.call(1)
	check(kat.rope.men.is_empty() and kat.flocks.size() == 1, "bırakınca bütün zincir uçar")
	tick.call(200)
	check(kat.ekip.runs >= before + 2 and p.job_count("gures", "ring") >= 2 and kat.flocks.is_empty(), "hızlı savrulan zincir ringin dışına gider: %d" % (kat.ekip.runs - before))
	# Yavaş bırakılan içeride kalır, kimse kaybolmaz.
	only.call([0, 0, 0])
	hook.call(3)
	tick.call(60, true, Vector2(320, 170))
	before = kat.ekip.runs
	tick.call(160)
	check(kat.ekip.runs == before and kat.men.size() == 3, "yavaş bırakılan yere düşer, geri tutulur")
	# İp: yavaş gelen döner, hızlı gelen gider.
	only.call([])
	kat._man(Vector2(80, 260), {"state": 1, "vel": Vector2(-200, 0), "wait": 1.0})
	tick.call(40)
	check(kat.men.size() == 1 and p.dex.has("gures:ip"), "yavaş gelen ipten döner")
	before = kat.ekip.runs
	kat._man(Vector2(80, 260), {"state": 1, "vel": Vector2(-600, -50), "wait": 1.0})
	tick.call(40)
	check(kat.ekip.runs == before + 1, "hızlı gelen ipi aşar")
	# Sağ tık yalnız uçtakini atar.
	only.call([0, 0, 0])
	hook.call(3)
	kat.pad.clear()
	kat.pad.fire = true
	kat.pad.alt = true
	kat.step(STEP)
	check(kat.rope.men.size() == 2 and kat.flocks.size() == 1 and kat.flocks[0].men.size() == 1, "sağ tık yalnız uçtakini atar")
	# Tokat.
	only.call([0, 0])
	var hit: Dictionary = kat.men[1]
	kat.knock(hit, Vector2(300, -200))
	check(int(hit.state) == 1 and p.job_count("gures", "tokat") >= 1, "tokat devirir, iş sayılır")
	# Çember.
	only.call([0, 0, 0, 0])
	hook.call(4)
	for i in 200:
		if kat.rope.loop:
			break
		tick.call(1, true, kat.pad.aim.move_toward(kat.tail(), 8.0))
	check(kat.rope.loop and p.dex.has("gures:cember"), "ucu kendi eline değince çember olur")
	before = kat.ekip.runs
	tick.call(240)
	check(kat.ekip.runs == before + 4 and p.job_count("gures", "cember") == 1 and kat.acts.filter(func(act: Dictionary) -> bool: return int(act.kind) == 50).is_empty(), "çember yuvarlanır, dördü de gider")
	# Tuş: altıya kadar sayar.
	only.call([0])
	kat.men[0].state = 2
	kat.men[0].wait = 9.0
	kat._man(kat.men[0].at - Vector2(0, 50), {"state": 1, "wait": 1.2, "hurt": 0.1, "age": 5.0})
	tick.call(190)
	check(p.dex.has("gures:tus"), "üstüne düşülen altıda tuş olur")
	# Yolcu ve zamk.
	only.call([])
	kat.ekip.runs = Ekip.OPEN_AT[3]
	kat._opened_new()
	check(kat._open == 4, "adam uçtukça dört huy açılır")
	only.call([3, 0])
	kat.men[1].at.x = 420.0
	hook.call(1)
	tick.call(20, true, Vector2(250, 262))
	for i in 30:
		tick.call(1, true, Vector2(250 + i * 9, 262))
	check(p.dex.has("gures:yolcu") or kat.rope.men.size() == 2, "ALTI KOL yoldan yolcu alır ya da eldiven yakalar")
	# Karışımlar: el ele ikili patlar.
	for kind in 10:
		var pair: Array = Ekip.PAIRS[kind] if kind < 6 else [kind - 6, kind - 6]
		check(kat.pairs_of([{"t": pair[0]}, {"t": pair[1]}, {"t": -1}]).size() == 1 and int(kat.pairs_of([{"t": pair[1]}, {"t": pair[0]}])[0].kind) == kind, "el ele iki güreşçi %s eder" % Ekip.entry_of(kind))
		only.call([0, 1, 2, 3, 0, 1])
		var gained: float = kat.gained
		var one: Dictionary = {"uid": 9001, "t": pair[0]}
		var list: Array = []
		for t: int in pair:
			list.append(kat._man(Vector2(320, 200), {"t": t}))
			kat.men.pop_back()
		kat._send(list, [Vector2(320, 120), Vector2(320, 166), Vector2(320, 212)], Vector2(200, -100), 1.0)
		tick.call(360)
		check(one.t == pair[0] and p.dex.has("gures:" + Ekip.entry_of(kind)) and kat.gained > gained and kat.acts.filter(func(act: Dictionary) -> bool: return int(act.kind) < 50).is_empty() and kat.flocks.is_empty(), "%s patlar, öder, biter" % Ekip.name_of(Ekip.entry_of(kind)))
	# Ortak ve son.
	only.call([0, 1])
	kat.ekip.xp.assign([Ekip.XP[1], Ekip.XP[1], 0, 0])
	kat.ekip.glue.fill(0)
	kat.ekip.saved.clear()
	for i in Ekip.GLUE:
		kat.fuse(0, Vector2(320, 200), Vector2.RIGHT, 1.0, true)
	check(kat.ekip.saved == [0] and p.dex.has("gures:kay_0"), "iki güreşçi ORTAK olur")
	only.call([0, 0, 0, 0])
	kat._auto[0] = 0.0
	kat.step(STEP)
	check(kat.acts.any(func(act: Dictionary) -> bool: return int(act.kind) == 70), "ortak kendi başına dalar")
	kat.ekip.saved.append(5)
	kat.pad.clear()
	kat.pad.aim = kat.SEATS[0]
	kat.pad.tap = true
	kat.pad.fire = true
	kat.step(STEP)
	check(kat.card == 0 and kat.rope.men.is_empty(), "karttan tutulur, güreşçi tutulmaz")
	kat.pad.clear()
	kat.pad.aim = kat.SEATS[1]
	kat.step(STEP)
	check(not kat.finale.is_empty() and int(kat.finale.kind) == 0 and p.dex.has("gures:son_0") and kat.ekip.saved.is_empty(), "karşı iki ortak SON olur ve harcanır")
	tick.call(310)
	check(kat.finale.is_empty(), "SON biter")
	for kind in [1, 2]:
		kat._last(kind)
		tick.call(310)
		check(kat.finale.is_empty() and kat.men.size() < 60, "SON %d biter, adam %d" % [kind, kat.men.size()])
	# Şampiyon: vur, başı dönsün, at.
	only.call([])
	kat._to_champ = 0
	kat._calls = 0
	kat.dev.came = 1
	var wins: int = kat.ekip.wins
	tick.call(90)
	check(not kat.champ.is_empty() and kat.champ.at.y > 200.0, "şampiyon ringe iner")
	for i in 80:
		if not kat.champ.is_empty():
			kat.champ.hurt = 0.0
			kat._hurt_champ(2.0)
	check(kat.champ.is_empty() and kat.men.any(func(man: Dictionary) -> bool: return man.kind == "sampiyon"), "canı bitince başı döner, tutulur")
	kat._to_champ = 9999
	tick.call(60 * 15)
	check(not kat.champ.is_empty() and float(kat.champ.hp) == float(kat.champ.most) * 0.5, "zamanında atılmazsa yarı canla kalkar")
	kat.champ.hurt = 0.0
	kat.champ.hp = 0.1
	kat._hurt_champ(1.0)
	kat.pad.clear()
	kat.pad.aim = kat.men[0].at
	kat.pad.tap = true
	kat.pad.fire = true
	kat._catch_wait = 0.0
	kat.step(STEP)
	check(kat.rope.men.size() == 1 and kat.rope.men[0].kind == "sampiyon", "başı dönen şampiyon tutulur")
	var spot: Vector2 = kat.pad.aim
	for i in 60:
		spot = spot.move_toward(Vector2(580, 150), 12.0)
		tick.call(1, true, spot)
		if spot.x > 500.0:
			break
	tick.call(160)
	check(kat.ekip.wins == wins + 1 and kat.theme() == (wins + 1) % 4 and p.job_count("gures", "kemer") == 1, "şampiyon ringden uçar, kemer gelir, salon değişir")
	_gures_dev(kat, only, tick)
	# KÖŞE DİREĞİ.
	kat.wild_skip()
	if not kat._event.is_empty():
		kat._event_left = 0.0
		kat.step(STEP)
	kat._event_next = 9999.0
	var post: Dictionary = W3Kats.fact("gures", "EVENTS").filter(func(item: Dictionary) -> bool: return item.id == "kose")[0]
	only.call([0, 0])
	kat.men[1].at.x = 470.0
	hook.call(1)
	kat._start_event(post)
	kat.corner_side = 0
	for i in 240:
		if not kat.corner_ready:
			tick.call(1, true, kat.pad.aim.move_toward(kat.corner_at() - Vector2(0, 46), 8.0))
	check(kat.corner_ready and kat.rope.men.size() == 1, "zincirin ucu parlayan köşeye değer")
	for i in 60:
		tick.call(1, true, kat.pad.aim.move_toward(Vector2(200, 150), 8.0))
	check(not kat.corner_ready, "uç uzaklaşınca atlayış hazır kalmaz")
	for i in 240:
		if not kat.corner_ready:
			tick.call(1, true, kat.pad.aim.move_toward(kat.corner_at() - Vector2(0, 46), 8.0))
	kat.men[0].at.x = 380.0
	var bystander: Dictionary = kat.men[0]
	before = kat.ekip.runs
	tick.call(1)
	check(kat.flocks.size() == 1 and kat.flocks[0].has("dive") and kat.corner_side < 0 and kat._event_left <= 2.0, "bırakınca köşeden atlar, olay başına bir kez")
	var high := 999.0
	var land_x := 0.0
	var flew := false
	for i in 110:
		if not kat.flocks.is_empty():
			high = minf(high, kat.flocks[0].pts[0].y)
			land_x = kat.flocks[0].pts[0].x
		tick.call(1)
		flew = flew or int(bystander.state) == 1
	check(high < 170.0 and absf(land_x - 320.0) < 90.0 and kat.flocks.is_empty(), "zincir yükselir, minderin ortasına iner: tepe %d, x %d" % [int(high), int(land_x)])
	check(flew and kat.men.size() + kat.ekip.runs - before == 2, "ringdeki havaya savrulur, kimse kaybolmaz")
	only.call([0, 0, 0, 0])
	hook.call(4)
	kat._start_event(post)
	kat.corner_ready = true
	tick.call(1)
	check(kat.flocks.size() == 1 and kat.flocks[0].men.size() == 4, "bütün zincir birlikte atlar")
	for i in 110:
		tick.call(1)
	check(kat.flocks.is_empty() and kat.men.size() >= 1, "dört kişilik zincir de çözülür")
	kat._start_event(post)
	kat._event_left = 0.0
	tick.call(1)
	check(kat.corner_side < 0 and not kat.corner_ready and kat._event.is_empty(), "olay bitince köşe söner")
	kat._start_event(post)
	kat.wild_end()
	check(kat.corner_side < 0, "coşku köşeyi geride bırakmaz")
	game.leave_kat()
	for event: Dictionary in W3Kats.fact("gures", "EVENTS"):
		game.enter_kat(game.rooms[at])
		kat = game.kat
		kat.demo("dolu")
		kat._start_event(event)
		if event.id == "kola":
			for i in 3:
				kat.can.hurt = 0.0
				kat._hit_can(kat.can.at, Vector2(400, 0))
			check(kat.can.is_empty() and p.dex.has("gures:kola"), "kutu üç vuruşta patlar")
		if event.id == "kemer":
			kat.holding = true
			kat.pad.aim = kat.belt.at
			kat._step_belt(0.0)
			check(kat.belt.is_empty() and p.dex.has("gures:kemer"), "uçan kemer eldivenle yakalanır")
		for i in 60 * 7:
			kat.pad.clear()
			kat.bot(STEP)
			kat.clock += STEP
			kat.step(STEP)
		kat._event_left = 0.0
		tick.call(100)
		check(kat._event.is_empty() and kat.belt.is_empty() and kat.can.is_empty() and kat.gained > 0.0 and kat.men.size() < 60, "%s: olay başlar ve biter, adam %d" % [event.id, kat.men.size()])
		game.leave_kat()
	game.enter_kat(game.rooms[at])
	kat = game.kat
	kat.ekip.xp.assign([200, 50, 3, 40])
	kat.ekip.glue.assign([1, 2, 0, 4, 0, 6])
	kat.ekip.saved.assign([2, 4])
	kat.ekip.runs = 95
	kat.ekip.wins = 6
	kat.finish()
	var kept: Variant = JSON.parse_string(JSON.stringify(p.state()))
	game.leave_kat()
	var back := W3Progress.new()
	back.on_disk = false
	back.restore(kept)
	game.progress = back
	game.enter_kat(game.rooms[at])
	check(game.kat.ekip.xp == [200, 50, 3, 40] and game.kat.ekip.glue == [1, 2, 0, 4, 0, 6] and game.kat.ekip.saved == [2, 4] and game.kat.ekip.wins == 6 and game.kat._open == 4 and game.kat.theme() == 2, "huylar, ortaklar ve kemerler kayıttan döner")
	game.leave_kat()
	var clean: Dictionary = Ekip.new().pack()
	var broken: Array = [{}, {"xp": [1]}, 7]
	for part: Array in [["xp", [0, 0, 0, 9000]], ["xp", [0, "a", 0, 0]], ["glue", [0, 0]], ["saved", [9]], ["saved", [1, 1]], ["saved", [0, 1, 2, 3]], ["runs", -4], ["wins", "çok"]]:
		var bad := clean.duplicate(true)
		bad[part[0]] = part[1]
		broken.append(bad)
	for bad: Variant in broken:
		back.restore({"v": 2, "ring": bad})
		back.opened = W3Progress.COINS
		game.enter_kat(game.rooms[at])
		check(game.kat.ekip.pack() == clean, "bozuk ring kaydı baştan kurulur: %s" % [bad])
		game.leave_kat()
	for demo: Dictionary in W3Kats.fact("gures", "DEMOS"):
		fresh(W3Progress.COINS)
		game.enter_kat(game.rooms[at])
		game.kat.demo(demo.id)
		for i in 400:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
		check(game.progress.feats.has("gures") or game.kat.gained > 0.0, demo.id + ": F2 denemesi oynanır")
		game.leave_kat()


## TABLONUN İÇİNE: üç eserle girilir, üstteki eser dünyayı seçer; toplanan çizim kuleye, giren bekçi tabloya geçer.
func _muze_tablo(kat: Node2D, bare: Callable, tick: Callable) -> void:
	var p: W3Progress = kat.game.progress
	var tab: RefCounted = kat.tablo
	var dive := func(pile: Array) -> void:
		bare.call(Vector2(404, 230), pile)
		tab.clear()
		kat.slots[4].art = kat._art(0)
		kat.slots[4].wait = 1.0
		tab.gate = kat.slots[4]
	dive.call([0, 1])
	tick.call(60, false, Vector2(404, 172))
	check(not tab.on and kat.worn.size() == 2 and not kat.slots[4].art.is_empty(), "iki eserle tabloya girilmez, canlı tablo çalınmaz")
	for style in 4:
		dive.call([0, 1, style])
		for i in 3:
			kat._man("bekci", Vector2(340 + i * 60, 320), {"state": 1, "wait": 7.0})
		tick.call(60, false, Vector2(404, 172))
		check(tab.on and tab.style == style and p.dex.has("muze:tablo_%d" % style), "üstteki eser dünyayı seçer: %s" % tab.STYLES[style])
		check(tab.guards.size() == 3 and kat.men.is_empty() and tab.items.size() >= 5 and not kat.wild_ready(), "peşindekiler de girer, coşku bekler")
		tick.call(40, false, tab.ENTRY)
		tab.phase = 1
		tab.at = Vector2(320, 230)
		tab.cool = 0.0
		tab._wait_hand = 0.0
		tab.dizzy = 0.0
		for man: Dictionary in tab.guards:
			man.state = 1
			man.vel = Vector2.ZERO
		for i in 3:
			tab.guards[i].at = Vector2(320, 230) + Vector2.from_angle(i * TAU / 3.0) * 90.0
		var falls: float = kat.gained + kat._bank
		match style:
			0:
				tab.trail.clear()
				tab.trail.append({"at": tab.guards[0].at, "t": 1.0})
				tick.call(2, false, tab.at)
				check(int(tab.guards[0].state) == 3, "kuru boya çizgisine takılır")
			1:
				tick.call(30, true, tab.at)
				check(tab.guards.any(func(man: Dictionary) -> bool: return int(man.state) == 4), "mürekkebin içinde kalır")
			2:
				tab.items[0].at = tab.at + Vector2(70, 0)
				tick.call(100, true, tab.at)
				check(tab.got.size() >= 1, "kıvrımda çizim ağaca gelir")
				tick.call(2, false, tab.at)
			3:
				tick.call(2, true, tab.at)
				check(tab.guards.size() == 6 and tab.guards.all(func(man: Dictionary) -> bool: return float(man.size) < 0.8), "küpte bekçi ikiye bölünür")
		check(kat.gained + kat._bank > falls, "içeride devrilen de öder")
		tick.call(1, false, tab.at)
		tab.guards.assign([tab.guards[0], tab.guards[1]])
		for man: Dictionary in tab.guards:
			man.state = 3
			man.wait = 99.0
		for item: Dictionary in tab.items:
			item.at = tab.at
		tick.call(3, false, tab.at)
		check(tab.items.is_empty() and tab.got.size() >= 5, "çizimler koşarak toplanır: %d" % tab.got.size())
		var many: int = tab.got.size()
		# Yakalanınca yalnız çizim silinir, dışarının eseri durur.
		if style == 0:
			tab.safe = 0.0
			tab._caught(tab.guards[0])
			check(tab.got.size() == many - 1 and tab.items.size() == 1 and kat.worn.size() == 3, "yakalayan yalnız son çizimi siler")
			many -= 1
		tab.at = tab.EXIT
		tab.dizzy = 0.0
		tick.call(45, false, tab.EXIT)
		check(not tab.on and kat.worn.size() == 3 + many and int(kat.worn.back().ink) == style and kat.slots[4].art.has("guards") and int(kat.slots[4].art.guards) == 2, "çizimler gerçek eser olur, iki bekçi tabloda kalır")
		check(kat.weight(kat.worn.back()) == 0.0 and kat.value_of(kat.slots[4].art) > 2.0, "çizim yer tutmaz, bekçili tablo pahalıdır")
	# Bekçili tablo çalınır.
	bare.call(Vector2(404, 230), [])
	kat.slots[4].art = kat._art(0).merged({"ink": 1, "guards": 2}, true)
	kat.slots[4].wait = 1.0
	tick.call(50, false, Vector2(404, 172))
	check(kat.worn.size() == 1 and p.dex.has("muze:bekcili"), "bekçili tablo duvardan çalınır")
	# Dokunulmasa da biter; öylece durmak para basmaz.
	dive.call([0, 1, 2])
	tick.call(50, false, Vector2(404, 172))
	kat._pay_out(0.0)
	kat._bank = 0.0
	var had: float = kat.gained
	for i in 60 * 22:
		if tab.on:
			tick.call(1, true, Vector2(200, 230))
	check(not tab.on and kat.gained - had < 1.5, "süre bitince tablo dışarı atar, duran para basmaz: %.2f" % (kat.gained - had))
	# Kendi açılır, üç eserden önce açılmaz.
	bare.call(Vector2(320, 300), [])
	tab.clear()
	tab.next = 0.1
	for slot: Dictionary in kat.slots:
		slot.art = kat._art(0)
	kat._event = {}
	tick.call(30, false, Vector2(320, 300))
	check(not tab.gate.is_empty() and bool(tab.gate.wall), "sırası gelince duvardaki tablo canlanır")
	kat.wild_start()
	check(tab.gate.is_empty() and not tab.on, "coşku tabloyu kapatır")
	kat.wild_end()
	# Önizleme ve BÖÖ halkası.
	bare.call(Vector2(212, 260), [0])
	kat.slots[8].art = kat._art(1)
	check(kat.next_mix().get("kind", -1) == 0, "yakındaki eserin karışımı önceden yazar")
	kat.frozen = true
	for i in 3:
		kat._man("ziyaretci", Vector2(230, 260), {"state": 2})
	check(kat.boo_count() == 3, "heykelin halkası bakanları sayar")
	bare.call(Vector2(320, 300), [])
	tab.next = 9999.0


func _test_muze() -> void:
	const Depo := preload("res://scripts/w3/kat/w3_muze_depo.gd")
	fresh(W3Progress.COINS)
	var p := game.progress
	var at := W3Progress.room_index("muze")
	check(at == W3Progress.COINS - 1 and p.door_cost() == INF and W3Progress.leg_steps(at) == 0, "en altta satılacak kapı yok")
	var dex: Array = W3Kats.fact("muze", "DEX").map(func(item: Dictionary) -> String: return item.id)
	for recipe: Dictionary in Depo.RECIPES:
		check(str(recipe.id).begins_with("huy_") or recipe.id in dex, recipe.id + ": DEX satırı var")
	for i in 4:
		check(_plain(Depo.RECIPES[14 + i].how).contains(_plain(W3Kats.row("muze", Depo.NEED[i]).name)), Depo.NEED[i] + ": evrim tarifi doğru geliştirmeyi yazar")
	for i in 6:
		check(str(Depo.RECIPES[18 + i].how).contains(" %d kez" % Depo.GLUE) and range(4).all(func(n: int) -> bool: return n in Depo.PAIRS[i] + Depo.PAIRS[5 - i]), "kaynaşma tarifi doğru sayıyı yazar, karşısı dört cinsi tamamlar: %d" % i)
	for i in range(1, 4):
		check(str(Depo.RECIPES[i].how).begins_with("%d eser" % Depo.OPEN_AT[i]), "cinsin açılma sayısı doğru yazılı: %d" % i)
	game.enter_kat(game.rooms[at])
	var kat: Node2D = game.kat
	check(kat.worn.is_empty() and kat._open == 1 and kat.slots.size() == 12, "ilk girişte on iki eser, boş kule")
	var tick := func(count: int, fire := false, aim := Vector2.INF) -> void:
		for i in count:
			game.kat.pad.clear()
			game.kat.pad.fire = fire
			if aim != Vector2.INF:
				game.kat.pad.aim = aim
			game.kat.clock += STEP
			game.kat.step(STEP)
	# Boş salon: eser ve insan yalnız istenince.
	var bare := func(spot: Vector2, pile: Array) -> void:
		kat.men.clear()
		kat.loose.clear()
		kat.acts.clear()
		kat.trail.clear()
		kat.copies.clear()
		kat.worn.clear()
		kat.big = {}
		kat.finale = {}
		kat.alarm = 0.0
		kat._spawn = 9999.0
		kat._event_next = 9999.0
		kat._to_big = 9999
		kat._pose_wait = 0.0
		kat.frozen = false
		kat.me.at = spot
		kat.me.vel = Vector2.ZERO
		kat.me.safe = 0.0
		kat.me.dizzy = 0.0
		kat.pad.clear()
		kat.pad.aim = spot
		for slot: Dictionary in kat.slots:
			slot.art = {}
			slot.wait = 9999.0
		for t: int in pile:
			kat.worn.append(kat._art(t))
	bare.call(Vector2(320, 300), [])
	tick.call(60, false, Vector2(120, 260))
	check(kat.me.at.distance_to(Vector2(120, 260)) < 60.0, "hırsız fareye koşar")
	kat.slots[0].art = kat._art(0)
	kat.slots[0].wait = 1.0
	tick.call(60, false, Vector2(66, 170))
	check(kat.worn.size() == 1 and kat.slots[0].art.is_empty(), "duvardaki esere değince kuleye gelir")
	kat.slots[7].art = kat._art(0)
	kat.slots[7].wait = 1.0
	tick.call(60, false, kat.slots[7].home)
	check(kat.worn.size() == 2, "kaidedeki esere değince kuleye gelir")
	# Bekçi koşanı kovalar, heykeli görmez.
	bare.call(Vector2(200, 260), [0])
	var guard: Dictionary = kat._man("bekci", Vector2(290, 260), {"face": PI, "goal": Vector2(100, 260), "think": 9.0})
	tick.call(30, true)
	check(kat.frozen and int(guard.state) != 1, "duran heykeli bekçi kovalamaz")
	tick.call(40, true)
	check(int(guard.state) == 2, "bekçi heykele hayran kalır")
	var gained: float = kat.gained + kat._bank
	tick.call(90, true)
	check(kat.gained + kat._bank > gained, "hayran bilet öder")
	tick.call(1)
	check(not kat.frozen and int(guard.state) == 3, "heykel koşunca hayranın ödü kopar")
	bare.call(Vector2(200, 260), [0, 0])
	guard = kat._man("bekci", Vector2(290, 260), {"face": PI, "goal": Vector2(100, 260), "think": 9.0})
	tick.call(24)
	check(int(guard.state) == 1, "koşan ya da duran insanı bekçi kovalar")
	tick.call(120)
	check(kat.worn.size() == 1 and p.dex.has("muze:yakala") and kat._revenge, "yakalayan yalnız en üsttekini geri alır")
	# Son anda don: koşan bekçi heykele çarpar.
	bare.call(Vector2(200, 260), [1, 1])
	guard = kat._man("bekci", Vector2(330, 260), {"face": PI, "state": 1, "pace": 200.0, "wait": 7.0, "vel": Vector2(-200, 0)})
	for i in 90:
		if guard.at.distance_to(kat.me.at) < 50.0:
			break
		tick.call(1)
	tick.call(24, true)
	check(p.dex.has("muze:sonan") and p.job_count("muze", "sonan") == 1 and int(guard.state) == 3 and p.job_count("muze", "carp") >= 1, "son anda donunca bekçi duramaz, çarpar devrilir")
	# Kapı.
	bare.call(Vector2(560, 250), [0, 0, 0])
	kat.door = 1
	var before: int = kat.depo.runs
	tick.call(70, false, Vector2(620, 250))
	check(kat.worn.is_empty() and kat.depo.runs == before + 3 and p.job_count("muze", "kacir") == 3 and kat.door == 0, "ışıklı kapıda hepsi kaçar, öbür kapı yanar")
	bare.call(Vector2(560, 250), [0])
	kat.door = 0
	tick.call(40, false, Vector2(620, 250))
	check(kat.worn.size() == 1, "sönük kapı almaz")
	# Fırlatma.
	bare.call(Vector2(200, 260), [0, 0])
	guard = kat._man("bekci", Vector2(300, 260), {"face": 0.0, "calm": 9.0, "think": 9.0, "goal": Vector2(300, 260)})
	kat._throw_wait = 0.0
	kat.pad.clear()
	kat.pad.aim = Vector2(400, 260)
	kat.pad.alt = true
	kat.step(STEP)
	check(kat.worn.size() == 1 and kat.loose.size() == 1, "sağ tık en üstteki eseri fırlatır")
	tick.call(20, false, Vector2(200, 260))
	check(int(guard.state) == 3, "fırlatılan eser bekçiyi devirir")
	# Kule sınırı.
	bare.call(Vector2(200, 260), [0, 0, 0, 0, 0])
	check(kat.full(), "beş eserde kule dolar")
	kat.worn.assign([kat._art(2), kat._art(2), kat._art(0), kat._art(0), kat._art(0)])
	check(not kat.full(), "vazo yarım yer tutar")
	kat.depo.runs = Depo.OPEN_AT[3]
	kat._opened_new()
	check(kat._open == 4, "eser kaçtıkça dört cins açılır")
	# Karışımlar: üstteki iki eser, heykel olunca patlar.
	for kind in 10:
		var pair: Array = Depo.PAIRS[kind] if kind < 6 else [kind - 6, kind - 6]
		bare.call(Vector2(320, 280), [0] + pair)
		for i in 5:
			kat._man("bekci", Vector2(240 + i * 40, 230 + i % 2 * 60), {"calm": 30.0, "think": 30.0, "goal": Vector2(240 + i * 40, 230 + i % 2 * 60)})
		check(kat.ready_pair() == kind, "üstteki iki eser %s eder" % Depo.entry_of(kind))
		var falls: int = kat._falls + p.job_count("muze", "carp")
		tick.call(1, true, Vector2(420, 280))
		check(kat.ready_pair() == -1 and p.dex.has("muze:" + Depo.entry_of(kind)), "%s bir kez patlar" % Depo.name_of(Depo.entry_of(kind)))
		tick.call(170, true)
		check(kat._falls + p.job_count("muze", "carp") > falls, "%s bekçi devirir" % Depo.name_of(Depo.entry_of(kind)))
		tick.call(130)
		check(kat.acts.filter(func(act: Dictionary) -> bool: return int(act.kind) < 50).is_empty(), "%s biter" % Depo.name_of(Depo.entry_of(kind)))
	bare.call(Vector2(200, 260), [])
	kat._man("bekci", Vector2(216, 260), {"state": 4, "wait": 5.0})
	tick.call(2)
	check(kat.worn.size() == 1 and kat.worn[0].man and p.dex.has("muze:tasbekci"), "taş bekçi de çalınır")
	# Sergide kalan ve son.
	bare.call(Vector2(320, 300), [])
	kat.depo.xp.assign([Depo.XP[1], Depo.XP[1], 0, 0])
	kat.depo.glue.fill(0)
	kat.depo.saved.clear()
	for i in Depo.GLUE:
		kat.fuse(0, Vector2(320, 260), Vector2.RIGHT, 1.0, true)
	check(kat.depo.saved == [0] and p.dex.has("muze:kay_0"), "iki eser birleşip SERGİDE KALIR")
	bare.call(Vector2(320, 300), [])
	for i in 3:
		kat._man("bekci", Vector2(140 + i * 30, 220), {"calm": 9.0})
	kat._auto[0] = 0.0
	kat.step(STEP)
	check(kat.acts.any(func(act: Dictionary) -> bool: return int(act.kind) == 70), "sergideki kendi başına çalışır")
	kat.depo.saved.append(5)
	kat.pad.clear()
	kat.pad.aim = kat.SEATS[0]
	kat.pad.tap = true
	kat.pad.fire = true
	kat.step(STEP)
	check(kat.card == 0 and not kat.frozen, "karttan tutulur, heykel olunmaz")
	kat.pad.clear()
	kat.pad.aim = kat.SEATS[1]
	kat.step(STEP)
	check(not kat.finale.is_empty() and int(kat.finale.kind) == 0 and p.dex.has("muze:son_0") and kat.depo.saved.is_empty(), "karşı iki kart SON olur ve harcanır")
	tick.call(310)
	check(kat.finale.is_empty(), "SON biter")
	for kind in [1, 2]:
		for slot: Dictionary in kat.slots:
			slot.art = kat._art(0)
		before = kat.depo.runs
		kat._last(kind)
		tick.call(330)
		check(kat.finale.is_empty() and kat.depo.runs > before and kat.men.size() < 60, "SON %d eser kaçırır, biter, adam %d" % [kind, kat.men.size()])
	# Baş eser: camı bekçiyle kır, kap, kaçır.
	bare.call(Vector2(320, 320), [0])
	kat._to_big = 0
	tick.call(2)
	check(not kat.big.is_empty(), "baş eser salona gelir")
	kat._to_big = 9999
	var hp: float = kat.big.hp
	guard = kat._man("bekci", Vector2(320, 175), {"face": PI * 0.5, "state": 1, "pace": 200.0, "wait": 7.0})
	tick.call(60)
	check(float(kat.big.get("hp", 0.0)) < hp and int(guard.state) == 3, "kovalayan bekçi cama çarpar, cam çatlar")
	kat.men.clear()
	for i in 60:
		if not kat.big.is_empty():
			kat.big.hurt = 0.0
			kat._hit_big(kat.BIG_AT, 2.0)
	tick.call(90, false, kat.BIG_AT)
	check(kat.big.is_empty() and kat.has_big() and int(kat.worn[0].big) >= 0, "cam kırılınca baş eser kapılır, kulenin altına girer")
	var wins: int = kat.depo.wins
	tick.call(260, false, kat.door_at())
	check(kat.depo.wins == wins + 1 and p.job_count("muze", "bas") == 1 and kat.theme() == (wins + 1) % 4, "baş eser kaçınca salon değişir")
	_muze_tablo(kat, bare, tick)
	# TURİST KAFİLESİ ve POZ ZİNCİRİ.
	kat.wild_skip()
	if not kat._event.is_empty():
		kat._event_left = 0.0
		kat.step(STEP)
	kat._event_next = 9999.0
	var tour: Dictionary = W3Kats.fact("muze", "EVENTS").filter(func(item: Dictionary) -> bool: return item.id == "turist")[0]
	bare.call(Vector2(320, 260), [0, 1])
	kat._start_event(tour)
	check(kat.men.filter(func(man: Dictionary) -> bool: return man.has("tour")).size() == 5 and kat._turist_t > 2.0, "beş turist girer, ilk flaştan önce süre var")
	guard = kat._man("bekci", Vector2(420, 260), {"calm": 30.0, "think": 30.0, "goal": Vector2(420, 260)})
	var late: Dictionary = kat._man("bekci", Vector2(60, 200), {"calm": 30.0, "think": 30.0, "goal": Vector2(60, 200)})
	kat.worn.back().fired = true
	kat._turist_t = 0.5
	tick.call(20, true)
	guard.calm = 0.0
	guard.state = 1
	guard.at = Vector2(480, 260)
	guard.vel = Vector2.ZERO
	guard.wait = 7.0
	var fee: float = kat.gained + kat._bank
	kat._turist_t = 0.0
	kat._step_event(STEP)
	check(kat.flash_t > 0.3 and int(guard.state) == 0 and float(guard.calm) == 1.5 and not kat.sees(guard) and float(late.calm) > 20.0, "flaşta heykelsen yakındaki bekçi 1,5 sn kör olur")
	check(kat.gained + kat._bank > fee, "flaş pozu para öder")
	kat.me.stone = 3.0
	fee = kat.gained + kat._bank
	kat._turist_t = 0.0
	kat._step_event(STEP)
	check(is_equal_approx(kat.gained + kat._bank, fee), "hiç bozulmayan poz ikinci kez ödemez")
	kat.frozen = false
	kat._turist_t = 0.0
	kat._step_event(STEP)
	check(is_equal_approx(kat.gained + kat._bank, fee), "koşarken flaş ödemez")
	kat._event_left = 0.0
	tick.call(1)
	check(kat._event.is_empty() and not kat.men.any(func(man: Dictionary) -> bool: return man.has("tour")), "olay bitince turistler gider")
	kat._start_event(tour)
	kat.wild_end()
	check(not kat.men.any(func(man: Dictionary) -> bool: return man.has("tour")), "coşku turist bırakmaz")
	var scare := func() -> float:
		kat.men.clear()
		kat.frozen = false
		kat._man("bekci", kat.me.at + Vector2(40, 0), {"state": 1, "wait": 7.0})
		var had: float = kat.gained + kat._bank
		kat._freeze()
		return kat.gained + kat._bank - had
	bare.call(Vector2(320, 260), [0, 1])
	kat.worn.back().fired = true
	kat.sonan_chain = 0
	kat.sonan_left = 0.0
	var one_pay: float = scare.call()
	check(kat.sonan_chain == 1 and not kat.worn.back().has("refired"), "ilk SON ANDA zincir başlatır, karışım tazelenmez")
	var two_pay: float = scare.call()
	check(kat.sonan_chain == 2 and bool(kat.worn.back().get("refired", false)) and bool(kat.worn.back().fired) and two_pay > one_pay, "ikinci SON ANDA patlamış ikiliyi bir kez daha patlatır")
	kat.worn.back().fired = true
	for i in 6:
		two_pay = scare.call()
	check(kat.sonan_chain == 3 and bool(kat.worn.back().fired) and two_pay < one_pay * 2.0, "zincir üçte durur, karışım ikinci kez tazelenmez: %.2f / %.2f" % [two_pay, one_pay])
	kat.men.clear()
	kat.frozen = false
	tick.call(int(5.2 / STEP))
	check(kat.sonan_chain == 0, "beş saniye boş geçince zincir kopar")
	game.leave_kat()
	for event: Dictionary in W3Kats.fact("muze", "EVENTS"):
		game.enter_kat(game.rooms[at])
		kat = game.kat
		kat.demo("karisim")
		kat._start_event(event)
		if event.id == "supurge":
			for i in 3:
				kat.robot.hurt = 0.0
				kat._hit_robot(kat.robot.at)
			check(kat.robot.is_empty() and p.dex.has("muze:supurge") and kat.loose.size() >= 6, "süpürge üç darbede kusar")
		if event.id == "rakip":
			for man: Dictionary in kat.men:
				if man.kind == "rakip":
					man.at = kat.me.at
			tick.call(1)
			check(p.dex.has("muze:rakip") and kat.worn.size() >= 4, "rakibin kulesi senin olur")
		if event.id == "acik":
			kat.worn.append(kat._art(0))
			for i in 4:
				kat._man("ziyaretci", kat.me.at + Vector2(40 + i * 10, 10))
			tick.call(260, true)
			check(p.dex.has("muze:tokmak"), "artırmada duran satılır")
		for i in 60 * 7:
			kat.pad.clear()
			kat.bot(STEP)
			kat.clock += STEP
			kat.step(STEP)
		kat._event_left = 0.0
		tick.call(100)
		check(kat._event.is_empty() and kat.robot.is_empty() and kat.gained > 0.0 and kat.men.size() < 60, "%s: olay başlar ve biter, adam %d" % [event.id, kat.men.size()])
		game.leave_kat()
	game.enter_kat(game.rooms[at])
	kat = game.kat
	kat.depo.xp.assign([200, 50, 3, 40])
	kat.depo.glue.assign([1, 2, 0, 4, 0, 6])
	kat.depo.saved.assign([2, 4])
	kat.depo.runs = 95
	kat.depo.wins = 6
	kat.finish()
	var kept: Variant = JSON.parse_string(JSON.stringify(p.state()))
	game.leave_kat()
	var back := W3Progress.new()
	back.on_disk = false
	back.restore(kept)
	game.progress = back
	game.enter_kat(game.rooms[at])
	check(game.kat.depo.xp == [200, 50, 3, 40] and game.kat.depo.glue == [1, 2, 0, 4, 0, 6] and game.kat.depo.saved == [2, 4] and game.kat.depo.wins == 6 and game.kat._open == 4 and game.kat.theme() == 2, "cinsler, sergi ve baş eserler kayıttan döner")
	game.leave_kat()
	var clean: Dictionary = Depo.new().pack()
	var broken: Array = [{}, {"xp": [1]}, 7]
	for part: Array in [["xp", [0, 0, 0, 9000]], ["xp", [0, "a", 0, 0]], ["glue", [0, 0]], ["saved", [9]], ["saved", [1, 1]], ["saved", [0, 1, 2, 3]], ["runs", -4], ["wins", "çok"]]:
		var bad := clean.duplicate(true)
		bad[part[0]] = part[1]
		broken.append(bad)
	for bad: Variant in broken:
		back.restore({"v": 2, "sergi": bad})
		back.opened = W3Progress.COINS
		game.enter_kat(game.rooms[at])
		check(game.kat.depo.pack() == clean, "bozuk sergi kaydı baştan kurulur: %s" % [bad])
		game.leave_kat()
	for demo: Dictionary in W3Kats.fact("muze", "DEMOS"):
		fresh(W3Progress.COINS)
		game.enter_kat(game.rooms[at])
		game.kat.demo(demo.id)
		for i in 400:
			game.kat.bot(STEP)
			game.tick_kat(STEP)
		check(game.progress.feats.has("muze") or game.kat.gained > 0.0, demo.id + ": F2 denemesi oynanır")
		game.leave_kat()


func _test_pastes() -> void:
	fresh(W3Progress.COINS)
	check(W3Rules.all_mixes().size() == 7 * 6 + 12 * 7, "126 karışım: kuralı olmayan on iki katta yedisi de")
	var p := game.progress
	var own := W3Progress.rooms()[1].rule
	var before := p.global_gain()
	game.set_rule(game.rooms[0], own)
	check(game.rooms[0].has_rule(own) and p.found.size() == 1 and p.global_gain() > before, "seçilen kural işler, gelir artar")
	game.set_rule(game.rooms[0], "kavga")
	check(not game.rooms[0].has_rule(own) and game.rooms[0].has_rule("kavga"), "yeni seçim eskisinin yerine geçer")
	game.set_rule(game.rooms[0], own, true)
	check(game.rooms[0].has_rule(own) and game.rooms[0].has_rule("kavga"), "vardiyada seçilen üstüne eklenir")
	check(not p.state().has("stack") and p.room_rules("gol").size() == 3, "eklenen kural kaydedilmez")
	game.set_rule(game.rooms[0], "")
	check(not p.pastes.has("gol"), "kuralsız oynanır")
	for data in W3Progress.rooms():
		var hand := p.rule_cards(data.id)
		check(hand.size() == p.rule_choices() and data.rule not in hand and hand.any(func(rule: String) -> bool: return data.id + "+" + rule not in p.found), data.id + ": kural kartları, biri yeni")


## Vardiya: hedef, kural yığma, kasa, kaybetme, dört biçim; her katın özel işi ve belası gerçekten var mı.
func _test_vardiya() -> void:
	for id: String in W3Vardiya.PLAN:
		check(W3Progress.room_index(id) >= 0 and not W3KatDers.has(id), id + ": katı var, dersi yalnız gösteridir")
		var all: Variant = W3Kats.fact(id, "EVENTS")
		for which: String in W3Vardiya.PLAN[id].events:
			check(all.has(which) if all is Dictionary else (all as Array).any(func(item: Dictionary) -> bool: return item.id == which), "%s: bela var: %s" % [id, which])
		var jobs: Array = (W3Kats.fact(id, "JOBS") as Array).map(func(item: Dictionary) -> String: return item.id)
		for item: Dictionary in W3Vardiya.PLAN[id].extra:
			check(item.job in jobs, "%s: özel hedef işi var: %s" % [id, item.job])
		var last := 0.0
		for n: int in [1, 3, 5, 7]:
			var goal := W3Vardiya.goal_of(id, n)
			check(goal.job == "" and goal.need > last, id + ": hedef büyür")
			last = goal.need
	for id: String in W3KatDers.LINES:
		var jobs: Array = (W3Kats.fact(id, "JOBS") as Array).map(func(item: Dictionary) -> String: return item.id)
		for step in W3KatDers.steps(id):
			var when: String = step.when
			check(when in ["tap", "hold", "alt", "move", "jump", "dash", "fill", "digit", "feat", "oku", "shop"] or when.begins_with("is:") and when.trim_prefix("is:") in jobs, "%s: ders koşulu tanınır: %s" % [id, when])
	# Fişi biten kat sonsuz vardiyaya geçer.
	for id: String in ["piyango", "asfalt", "beyan", "bufe"]:
		var v := _chain(id, 7)
		var room: W3Room = game.rooms[W3Progress.room_index(id)]
		check(not v.chain and v.phase == "bekle", id + ": fiş bitince önce kural kartı seçilir")
		game.set_rule(room, "kavga")
		v.chosen()
		check(v.phase == "tur" and v.turn == 1, id + ": vardiya başlar")
		game.earn(room.index, 100.0)
		v.count("", v.need)
		v.tick(0.01)
		check(v.phase == "ara" and v.pot > 0.0 and game.progress.rekor[id] == 1, id + ": dolunca kasa birikir, rekor yazılır")
		game.set_rule(room, "yuvarla", true)
		v.chosen()
		check(v.turn == 2 and game.progress.stack[id] == ["yuvarla"], id + ": devam edince kural yığılır")
		var purse := game.progress.wallet[room.index]
		if v.plan.mode == "can":
			for i in 3:
				v.hurt()
				v._hurt_wait = 0.0
			v.tick(0.01)
		else:
			v.left = 0.001
			v.tick(0.01)
		check(v.pot == 0.0 and v.turn == 1 and v.phase == "tur" and not game.progress.stack.has(id) and game.progress.wallet[room.index] <= purse, id + ": dolmazsa kasa gider, baştan başlar")
		v.pot = 50.0
		purse = game.progress.wallet[room.index]
		game.leave_kat()
		check(v.phase == "" and is_equal_approx(game.progress.wallet[room.index] - purse, 50.0 * W3Vardiya.LEAVE), id + ": yarıda çıkan kasanın yarısını alır")


## Kata iş zincirinin istenen işinden girer: önceki işler bitmiş, gösteri izlenmiş sayılır.
func _chain(id: String, from := 0) -> W3Vardiya:
	fresh(W3Progress.COINS)
	var list := W3Progress.job_list(id)
	for i in from:
		game.progress.jobs[id + ":" + str(list[i].id)] = float(list[i].need)
	if from >= W3Progress.NEED:
		game.progress.wild.append(id)
	if from > 0:
		game.progress.seen.append_array(["izle_" + id, "isin_" + id])
	game.play_kat(game.rooms[W3Progress.room_index(id)])
	return game.vardiya


# Oyuncunun ilk hamlesi: iş ancak ondan sonra sayılır.
func _touch(v: W3Vardiya) -> void:
	v.kat.pad.aim += Vector2(40, 0)
	v.kat.pad.tap = true
	v.tick(STEP)
	v.kat.pad.tap = false


## İş zinciri: gösteri, ısınma, tek tek işler, saat ve can, çıldırma, MESAİ, sonsuz vardiya.
func _test_zincir() -> void:
	const KEYS: Array[String] = ["tut", "birak", "tikla", "cift", "surukle", "sag", "fare", "ad", "wasd", "f", "bosluk", "shift", "rakam", "bak"]
	var bold: Font = preload("res://assets/fonts/sloppy_kalin.ttf")
	for id: String in W3Vardiya.PLAN:
		var show: Dictionary = W3Kats.fact(id, "SHOW")
		check(show.steps.size() in [2, 3] and show.time >= 5.0 and show.time <= 15.0 and show.warm >= 1 and str(show.warm) in show.goal, id + ": gösteri ve ısınma tam")
		check(bold.get_string_size(show.verb, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x < 610.0 and bold.get_string_size(show.pay, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x < 580.0, id + ": başlık ekrana sığar")
		var all: Variant = W3Kats.fact(id, "EVENTS")
		var list := W3Progress.job_list(id)
		check(list.size() == 7 and list[-1].id == "mesai", id + ": son iş MESAİ")
		for i in list.size():
			var row: Dictionary = list[i]
			check(row.how.size() in [1, 2, 3] and str(row.did) != "" and row.need >= 1, "%s:%s nasıl yapılacağını söyler" % [id, row.id])
			var wide := 0.0
			for step: Array in row.how + (show.steps if i == 0 else []):
				check(step[0] in KEYS and str(step[1]) != "", "%s:%s adımın tuşu var: %s" % [id, row.id, step])
			for step: Array in row.how:
				wide += bold.get_string_size(step[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 52.0
			check(wide < 640.0, "%s:%s adımlar tek satıra sığar (%d)" % [id, row.id, wide])
			var bad: String = row.get("event", "")
			check(bad == "" or i >= W3Vardiya.CALM and (all.has(bad) if all is Dictionary else (all as Array).any(func(item: Dictionary) -> bool: return item.id == bad)), "%s:%s çağırdığı olay var" % [id, row.id])
	var told: Array[Dictionary] = []
	for id: String in ["piyango", "kale", "beyan", "poligon", "muze"]:
		var v := _chain(id)
		var p := game.progress
		var at := W3Progress.room_index(id)
		var list := W3Progress.job_list(id)
		told.clear()
		game.happened.connect(func(event: StringName, detail: Dictionary) -> void:
			if event in [&"goal", &"goal_done", &"pick_rule"]:
				told.append(detail.merged({"event": event})))
		check(v.chain and v.phase == "bekle" and v.calm(), id + ": önce gösteri beklenir")
		p.seen.append("izle_" + id)
		v.ready()
		check(v.warm and v.turn == 0 and v.untimed() and v.calm() and told[-1].warm and not told[-1].clock, id + ": sonra ısınma, saat ve olay yok")
		game.kat.feat(50.0)
		v.tick(STEP)
		check(v.phase == "tur" and v.have == 0.0, id + ": oyuncu dokunmadan hiçbir şey sayılmaz")
		_touch(v)
		game.showing = true
		game.kat.feat(50.0)
		game.showing = false
		v.tick(STEP)
		check(v.phase == "tur" and v.have == 0.0, id + ": Buldok'un yaptığı sayılmaz")
		game.kat.feat(v.need)
		v.tick(STEP)
		check(v.phase == "ara" and told[-1].event == &"goal_done" and told[-1].won and told[-1].warm and "isin_" + id in p.seen and p.jobs_done(at) == 0, id + ": ısınma biter, fişe yazılmaz")
		for i in W3Progress.NEED:
			v.next_job()
			var row: Dictionary = list[i]
			var other: Dictionary = list[(i + 1) % W3Progress.NEED]
			check(v.turn == i + 1 and v.goal.job == row.id and v.untimed() == (i < W3Vardiya.CALM), "%s: %d. iş sırasıyla gelir" % [id, i + 1])
			var full := v.time
			game.kat.job(row.id, 999.0)
			check(not p.job_done(id, row), "%s:%s dokunmadan bitmez" % [id, row.id])
			_touch(v)
			game.kat.job(other.id, 999.0)
			check(p.job_done(id, other) == (i == W3Progress.NEED - 1), "%s: yalnız sıradaki iş sayılır (%s sayılmaz)" % [id, other.id])
			if i == 2:
				# Süresi (canı) biten iş kaybolmaz: yarım kaldığı yerden, daha uzun süreyle yeniden gelir.
				if not row.get("most", false) and row.need > 1:
					game.kat.job(row.id, 1.0)
				var kept := p.job_count(id, row.id)
				if v.uses_time():
					v.left = 0.001
				else:
					v.hurt()
					check(v.hearts == W3Vardiya.HEARTS, id + ": iş başlarken üç saniye can gitmez")
					for n in W3Vardiya.HEARTS:
						v._hurt_wait = 0.0
						v.hurt()
				v.tick(0.01)
				check(v.phase == "ara" and not told[-1].won and p.job_count(id, row.id) == kept, id + ": süre (can) bitince sonuç gelir, ilerleme durur")
				v.next_job()
				check(v.turn == 3 and told[-1].again and is_equal_approx(v.time, full * 1.5) and v.hearts == W3Vardiya.HEARTS, id + ": yeniden denemede süre uzar, can dolar")
				_touch(v)
			game.kat.job(row.id, float(row.need))
			v.tick(STEP)
			check(p.job_done(id, row) and v.phase == ("cosku" if i == W3Progress.NEED - 1 else "ara"), "%s:%s biter" % [id, row.id])
		check(p.wild_due(at) and v.phase == "cosku", id + ": beşinci işten sonra kat çıldırır, sonuç bekler")
		p.wild.append(id)
		for i in int(W3Vardiya.AFTER_WILD / STEP) + 4:
			v.tick(STEP)
		check(v.phase == "ara" and told[-1].event == &"goal_done" and told[-1].turn == W3Progress.NEED, id + ": çıldırma bitince sonuç açılır")
		# Kazanç hızı: keşif ve iş ödülü sayılmaz.
		v = _chain(id, 2)
		_touch(v)
		var before: float = game.progress.earned[at]
		game.earn(at, 100.0)
		var made: float = game.progress.earned[at] - before
		v.windfall += 40.0
		v.spent = 10.0
		game.kat.job(list[2].id, float(list[2].need))
		v.tick(STEP)
		check(absf(game.progress.pace.get(id, 0.0) - (made - 40.0) / 10.0) < 0.2, "%s: hız keşifsiz ölçülür (%.2f)" % [id, game.progress.pace.get(id, 0.0)])
		# MESAİ: ölçülen kazanç hızının üstü istenir, zorlanana iner, fiş biter.
		v = _chain(id, 6)
		p = game.progress
		p.pace[id] = 5.0
		v._tries = -1
		v._quota = 0.0
		v.next_job()
		var asked := 5.0 * W3Vardiya.MESAI_SEC * W3Vardiya.MESAI_PUSH
		check(v.goal.job == "mesai" and v.uses_time() and is_equal_approx(v.time, W3Vardiya.MESAI_SEC) and absf(v.need - asked) < asked * 0.05, "%s: MESAİ kazanç hızının üstünü ister (%d)" % [id, v.need])
		var first := v.need
		v.next_job()
		check(v.need == first, id + ": MESAİ ilk yetişemeyişte aynı kalır")
		v._shift_last = first * 0.7
		v.next_job()
		check(absf(v.need - first * 0.7) < first * 0.05, id + ": sonra son denemede yapılana iner")
		v._shift_last = 0.0
		v.next_job()
		check(v.need > first * 0.3 and v.need < first * 0.4, id + ": bir seferde en çok yarıya iner")
		_touch(v)
		game.earn(at, v.need)
		v.tick(STEP)
		check(p.jobs_done(at) == 7 and v.phase == "ara", id + ": para gelince MESAİ biter, fiş dolar")
		v.next_job()
		check(not v.chain and v.phase == "bekle", id + ": sonra sonsuz vardiya")
		var back := W3Progress.new()
		back.on_disk = false
		back.restore(JSON.parse_string(JSON.stringify(p.state())))
		check(is_equal_approx(back.pace.get(id, 0.0), 5.0), id + ": kazanç hızı kayda yazılır")
	# Olaylı iş olayını kendi çağırır.
	for id: String in W3Vardiya.PLAN:
		var list := W3Progress.job_list(id)
		for i in list.size():
			if not list[i].has("event"):
				continue
			var v := _chain(id, i)
			for n in int(8.0 / STEP):
				game.tick_kat(STEP)
				if v._event_on():
					break
			check(v._event_on(), "%s:%s olayı sekiz saniyede gelir" % [id, list[i].id])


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


