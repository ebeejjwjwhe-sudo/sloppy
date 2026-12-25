extends Node
## World 3 denetimi (ekransız). Kendi APPDATA kopyasında çalışır (yolu "sloppy_sim" içermeli).
##   ... --headless res://tools/w3_check.tscn -- test            kurallar, odalar, kayıt, Boss
##   ... --headless res://tools/w3_check.tscn -- test 0/4        denetimlerin dörtte biri (parçalar aynı anda, ayrı APPDATA ile koşar)
##   ... --headless res://tools/w3_check.tscn -- denge [tohum]   baştan sona oynayan robot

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
		if args.size() > 1:
			seed(int(args[1]))
		var bot: Node = preload("res://tools/w3_check_bot.gd").new()
		add_child(bot)
		bot.deep = args.has("dip")
		get_tree().quit(bot.play())
		return
	var part := args[1].split("/") if args.size() > 1 else PackedStringArray(["0", "1"])
	var names := get_method_list().map(func(method: Dictionary) -> String: return method.name).filter(func(id: String) -> bool: return id.begins_with("_test_"))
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


# ---------------------------------------------------------------- hareket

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
	check(game.here == game.rooms[0], "otlağa girer")
	run(3.4)
	check(game.lane == game.lanes[0] and game.here == null, "odanın öbür ucundan parkura çıkar: %s" % p.position)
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
	p.position = Vector2(0, 0)
	p.climb = 1.0
	for i in 600:
		p.move = -1.0 if absf(p.position.y - 250.0) < 10.0 else 0.0
		game.tick(STEP)
		if p.grounded and p.position.y > 100.0:
			break
	check(p.grounded and absf(p.position.y - 250.0) < 1.0, "kayarken sahanlığa tutunur: %s" % p.position)
	p.climb = 0.0
	p.move = -1.0
	run(0.6)
	check(game.here == game.rooms[0], "sahanlıktan odaya yürür")
	p.move = 0.0


func _test_slash() -> void:
	fresh()
	put(0, 250.0)
	var sheep := game.rooms[0].add_prey("koyun", game.player.position + Vector2(-24, 0))
	game.player.aim = Vector2.LEFT
	game.player.attacking = true
	var before := game.progress.wallet[0]
	run(1.4)
	check(sheep == null or not is_instance_valid(sheep) or sheep.gone or sheep.hp < sheep.max_hp, "bıçak keser")
	run(3.0)
	check(game.progress.wallet[0] > before, "av para verir")
	check(game.progress.kills > 0, "av sayılır")


# ---------------------------------------------------------------- odalar

func _test_rooms() -> void:
	for i in W3Progress.COINS:
		fresh(i + 1)
		put(i, 260.0)
		var room := game.rooms[i]
		run(6.0)
		# Bahçede bütün pencereler aynı anda patlamış olabilir: bir av görünene dek bekle.
		for wait in 40:
			if room.prey.is_empty():
				run(0.25)
		check(room.prey.size() > 0, room.data.id + ": av çıkar")
		check(game.here == room, room.data.id + ": oyuncu odada")
		for item: W3Prey in room.prey.duplicate():
			if is_instance_valid(item) and not item.gone:
				item.hurt(item.max_hp * 2.0, Vector2.LEFT)
		check(game.progress.wallet[i] > 0.0, room.data.id + ": kendi parasını verir")
		run(6.0)


func _test_gallery() -> void:
	fresh(5)
	put(4, 250.0)
	var room := game.rooms[4] as W3Galeri
	run(5.0)
	for item: W3Prey in room.prey.duplicate():
		room.lose(item)
	room._spawn_left = 99.0
	for hook in room.hooks:
		hook.wait = 99.0
	var art := room.add_prey("portre", game.player.position + Vector2(-90, -100)) as W3Portre
	game.player.face = -1
	run(1.0)
	check(art.lean < 0.1, "bakılan portre poz verir")
	game.player.face = 1
	run(1.6)
	check(is_instance_valid(art) and art.lean > 0.5 or game.player.stun > 0.0, "sırtını dönünce sarkar: %.2f" % art.lean)
	game.progress.boards["galeri:0"] = 1
	put(4, 440.0)
	var hand := room.add_prey("alti_parmak", Vector2(room.data.inward(W3Galeri.TRAPS[0]), room.data.floor_y()))
	var before := hand.worth
	run(0.1)
	check(is_instance_valid(hand) and hand.worth > before * 1.9, "çerçeve tuzağı iki kat eder")


func _test_canvas() -> void:
	fresh(6)
	put(5, 60.0)
	game.player.safe = 1e6
	var room := game.rooms[5] as W3Tuval
	room._spawn_left = 999.0
	room._erasers_left = 999.0
	var far := room.data.inward(430.0)
	var man := room.add_prey("taslak", Vector2(far, room.data.floor_y())) as W3Taslak
	var before := man.value()
	run(9.5)
	check(is_instance_valid(man) and man.value() > before * 3.0, "taslak kendini tamamlar")
	var foe := room.add_prey("silgi", Vector2(far, room.data.floor_y())) as W3Silgi
	var poor := foe.worth
	run(12.0)
	check((not is_instance_valid(man) or man.gone) and foe.worth > poor, "silgi taslağı yer, değerlenir")
	game.progress.boards["tuval:0"] = 1
	run(1.5)
	check(room.count(["kova"]) == 1, "kova asılır")
	man = room.add_prey("taslak", foe.position) as W3Taslak
	for item: W3Prey in room.prey.duplicate():
		if item.kind == "kova":
			man.position = item.position + Vector2(20, 40)
			before = man.worth
			item.hurt(1e6, Vector2.UP)
	check(not is_instance_valid(man) or man.gone or man.worth > before * 1.4, "kova boyar")


func _test_belt() -> void:
	fresh(7)
	put(6, 60.0)
	game.player.safe = 1e6
	var room := game.rooms[6] as W3Bant
	room._spawn_left = 999.0
	for item: W3Prey in room.prey.duplicate():
		room.lose(item)
	for i in 6:
		room.add_prey("paket", Vector2(room.data.inward(300.0 + i * 20.0), room.data.floor_y()))
	var line: Array = room.prey.duplicate()
	for i in 3:
		line[i].hurt(1e6, Vector2.UP)
	check(room.chain == 3 and is_equal_approx(room.bonus(), 1.36), "sırayla kesince zincir: %d" % room.chain)
	line[5].hurt(1e6, Vector2.UP)
	check(room.chain == 0, "sıra bozulunca kopar")
	game.progress.boards["bant:0"] = 1
	line[3].position.x = room.data.inward(W3Bant.EXIT)
	run(0.05)
	check(is_instance_valid(line[3]) and not line[3].gone and line[3].bounces == 1, "ertelenen paket geri seker")
	run(20.0)
	check(room.prey.is_empty(), "kaçan paket düşer: %d" % room.prey.size())


func _test_brawl() -> void:
	fresh(8)
	put(7, 60.0)
	game.player.safe = 1e6
	var room := game.rooms[7] as W3Cakisma
	room._spawn_left = 999.0
	for item: W3Prey in room.prey.duplicate():
		room.lose(item)
	var x := room.data.inward(440.0)
	var one := room.add_prey("antivirus", Vector2(x, room.data.floor_y())) as W3Dovus
	var two := room.add_prey("hizlandirici", Vector2(x - 60.0 * room.data.side(), room.data.floor_y())) as W3Dovus
	run(12.0)
	check(room.prey.size() == 1, "kavgadan biri çıkar: %d" % room.prey.size())
	var left := room.prey[0] as W3Dovus
	check(left.wins == 1 and left.worth > 2.5, "kazanan ganimeti yutar: %.1f" % left.worth)
	game.progress.boards["cakisma:1"] = 1
	one = room.add_prey("antivirus", Vector2(x, room.data.floor_y())) as W3Dovus
	two = room.add_prey("hizlandirici", Vector2(x + 10.0, room.data.floor_y())) as W3Dovus
	one._rival = two
	two._rival = one
	game.player.position = Vector2(x, room.data.floor_y())
	game._find_room()
	game.player._diving = true
	var before := game.progress.wallet[7]
	room.tick(1.0 / 60.0)
	check((not is_instance_valid(one) or one.gone) and (not is_instance_valid(two) or two.gone) and game.progress.wallet[7] > before, "düdük ikisini de atar")


## İkinci kuyu: Boss'tan sonra zemin açılır, merdiven aşağı sürer, kapılar oradadır.
func _test_below() -> void:
	fresh(4)
	var p := game.progress
	p.steps = W3Progress.steps_above(4)
	p.hatch_open = true
	run(0.1)
	check(not p.below_open() and game.shaft.next_door() == null and p.door_cost() == INF, "Boss yenilmeden alt kuyu kapalı")
	check(game.ladder_bottom() == game.arena.data.floor_y(), "merdiven arenada biter")
	p.boss_wins = 1
	game.rebuild()
	run(0.1)
	var gallery := game.rooms[4].data
	check(is_equal_approx(game.shaft.depth, gallery.floor_y()), "iskele galeri hizasına kurulur: %.0f" % game.shaft.depth)
	game.player.position = Vector2(-60, game.arena.data.floor_y())
	game.player.move = 1.0
	run(1.0)
	check(absf(game.player.position.y - game.arena.data.floor_y()) < 1.0 and game.player.position.x > 44.0, "deliğin üstünden yürünür: %s" % game.player.position)
	game.player.move = 0.0
	game.player.position = Vector2(0, game.arena.data.floor_y())
	game.player.climb = 1.0
	run(4.0)
	game.player.climb = 0.0
	check(absf(game.player.position.y - gallery.floor_y()) < 1.0, "merdivenle iskeleye iner: %s" % game.player.position)
	p.wallet[3] = 1e6
	game.player.move = -1.0
	run(3.0)
	check(p.opened == 5 and game.here == game.rooms[4], "galerinin kapısı DİŞ ile açılır: açık=%d yer=%s" % [p.opened, game.player.position])
	game.player.move = 0.0
	game.player.position = Vector2(0, gallery.floor_y())
	p.wallet[4] = 1e6
	p.laps[4] = 1
	p.best[4] = 40.0
	run(9.0)
	check(p.steps == W3Progress.steps_above(5) and is_equal_approx(game.shaft.depth, game.rooms[5].data.floor_y()), "galeri bacağı kazılır: %.0f" % game.shaft.depth)
	game.player.move = 1.0
	run(3.0)
	game.player.move = 0.0
	check(p.opened == 6, "tuval kapısı açılır")
	game.player.position = Vector2(0, game.rooms[5].data.floor_y())
	game.player.climb = -1.0
	run(9.0)
	game.player.climb = 0.0
	check(game.player.position.y < game.arena.data.floor_y() - 100.0, "yukarı da çıkılır: %s" % game.player.position)
	# Tekrar dövüş: zemin kapanır.
	game.player.position = Vector2(-60, game.arena.data.floor_y())
	run(0.1)
	game.arena.start()
	check(not game.pit_open(), "dövüşte zemin kapalı")


func _test_bats() -> void:
	fresh(4)
	put(3, 250.0)
	run(9.0)
	check(game.rooms[3].prey.any(func(item: W3Prey) -> bool: return item is W3Yarasa and (item as W3Yarasa).mood >= W3Yarasa.Mood.FLY), "yerde durana yarasa kendiliğinden gelir")


func _test_shaft() -> void:
	fresh()
	game.progress.wallet[0] = 100000.0
	game.player.position = Vector2(0, 250)
	run(3.0)
	check(game.progress.steps == 0 and game.progress.dig_block() == 0, "parkur bitmeden kazılmaz")
	game.progress.laps[0] = 1
	game.progress.best[0] = 40.0
	run(9.0)
	check(game.progress.steps == W3Progress.rooms()[0].steps, "iskele birinci bacağı kazar: %d" % game.progress.steps)
	check(absf(game.shaft.depth - 430.0) < 0.1 and absf(game.player.position.y - 430.0) < 1.0, "oyuncu iskeleyle iner")
	game.player.move = 1.0
	run(3.0)
	game.player.move = 0.0
	check(game.progress.opened == 2, "kapı açılır")
	game.player.move = 1.0
	run(1.0)
	check(game.here == game.rooms[1], "açılan odaya girilir")
	var before := game.progress.steps
	game.player.move = 0.0
	game.player.position = Vector2(0, 430)
	run(3.0)
	check(game.progress.steps == before, "parasız basamak yok")


func _test_pads() -> void:
	fresh()
	game.progress.wallet[0] = 50000.0
	var data := W3Progress.rooms()[0]
	check(game.progress.pad_shown(data, 0) and not game.progress.pad_shown(data, 1) and not game.progress.pad_shown(data, 4), "başta tek tezgâh vardır")
	for i in 4:
		_stand(i)
		run(0.3)
		check(game.rooms[0].near_pad == i and game.progress.pad_level(data, i) == 0, "tezgâh %d önce kartını gösterir, hemen almaz" % i)
		run(1.2)
		check(game.progress.pad_level(data, i) > 0, "tezgâh %d alınır" % i)
	_stand(4)
	run(1.0)
	check(game.progress.pad_level(data, 4) == 0, "tur bitmeden kopya satılmaz")
	game.progress.laps[0] = 1
	game.progress.best[0] = 30.0
	for i in [4, 5]:
		_stand(i)
		run(1.5)
		check(game.progress.pad_level(data, i) > int(i == 4), "parkur tezgâhı %d alınır" % i)
	# Koşup geçmek almaz, üstüne zıplamak hemen alır.
	fresh()
	game.progress.wallet[0] = 50000.0
	_stand(-1)
	game.player.move = -1.0
	run(1.0)
	game.player.move = 0.0
	check(game.progress.board_level("otlak", 0) == 0, "koşup geçen almaz")
	_stand(0)
	game.player.position.y -= 40.0
	game.player.grounded = false
	run(0.45)
	check(game.progress.board_level("otlak", 0) == 1, "üstüne zıplayan hemen alır: %d" % game.progress.board_level("otlak", 0))
	# Öneri her zaman görünen bir tezgâhtır.
	for purse: float in [0.0, 30.0, 5000.0]:
		game.progress.wallet[0] = purse
		var tip := game.progress.advice(data)
		check(tip[0] >= 0 and game.progress.pad_shown(data, tip[0]) and tip[1] == (game.progress.pad_cost(data, tip[0]) <= purse), "öneri tutarlı: %s" % [tip])
	check(game.progress.boards.size() == 1 and game.progress.pups[0] == 0, "öneri hesabı kaydı değiştirmez")
	for i in 3:
		game.progress.boards["otlak:%d" % i] = int(data.board_row(i)[4])
		check(game.progress.pad_cost(data, i) == INF, "dolu pano satmaz")


func _stand(pad: int) -> void:
	game.player.position = Vector2(game.rooms[0].pad_x(pad), game.rooms[0].data.floor_y())
	game.player.vel = Vector2.ZERO
	game._find_room()


# ---------------------------------------------------------------- parkur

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
	fresh()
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
	var purse := game.progress.wallet[0]
	p.position = track.goal + Vector2(track.side * 20.0, 0)
	p.move = -track.side
	run(0.4)
	p.move = 0.0
	check(game.progress.laps[0] == 1 and not track.running, "tur biter")
	check(game.progress.wallet[0] >= purse + 30.0, "tur para verir")
	check(game.progress.can_move("duvar") and game.progress.copies(0) == 1, "ilk tur hareket ve kopya kazandırır")
	check(game.progress.tapes[0].size() >= 6, "tur kaydedilir")
	# Kopya koşar, para kazandırır, kafasına basılır
	purse = game.progress.wallet[0]
	run(3.0)
	check(game.progress.wallet[0] > purse, "kopya kendi kendine kazanır")
	game.progress.clones[0] = 7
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


func _test_goals() -> void:
	check(W3Tracks.LIST.size() == W3Progress.rooms().size(), "her odanın parkuru var")
	for i in W3Tracks.LIST.size():
		var data := W3Tracks.data(i)
		check(data.times[0] > data.times[1] and W3Tracks.medal(i, data.times[1]) == 2 and W3Tracks.medal(i, 999.0) == 0, "madalya süreleri: " + data.name)
		check(W3Tracks.parts(i, "kayit").size() >= 2 and W3Tracks.parts(i, "son").size() == 1 and W3Tracks.parts(i, "altin").size() == 1, "kayıt noktası, bitiş, altın: " + data.name)
		check(data.need == "" or W3Tracks.giver(data.need) < i, "gereken hareket önceki parkurdan gelir: " + data.name)


# ---------------------------------------------------------------- kurallar

func _test_rules() -> void:
	# YUVARLA
	fresh(2)
	put(0, 300.0)
	game.rooms[0].add_prey("koyun", game.player.position + Vector2(-60, 0)).hurt(999.0, Vector2.LEFT)
	check(game.rooms[0].ball != null, "YUVARLA top yapar")
	run(1.0)
	var before := game.progress.wallet[0]
	if game.rooms[0].ball != null:
		game.rooms[0].ball.pop()
	check(game.progress.wallet[0] > before, "top patlayınca öder")
	# BÜYÜME
	fresh(2)
	put(1, 160.0)
	run(9.0)
	var top := 0.0
	for item in game.rooms[1].prey:
		top = maxf(top, item.grow)
	check(top > 0.2, "BÜYÜME şişirir: %.2f" % top)
	# TEKRAR
	fresh(3)
	put(2, 160.0)
	game.rooms[2].add_prey("mp3", Vector2(-300, 560)).hurt(9999.0, Vector2.LEFT)
	check(game.rooms[2].haunts.size() == 1, "TEKRAR hayalet bırakır")
	before = game.progress.wallet[2]
	game.rooms[2]._spawn_left = 99.0
	run(1.3)
	check(game.progress.wallet[2] > before, "hayalet öder")
	# BULAŞMA
	fresh(4)
	put(3, 160.0)
	var zip := game.rooms[3]
	zip._spawn_left = 99.0
	var a := zip.add_prey("yarasa", Vector2(300, 700))
	var b := zip.add_prey("yarasa", Vector2(350, 700))
	a.hurt(1.0, Vector2.LEFT)
	check(a.mark > 0.0, "BULAŞMA işaretler")
	a.hurt(99999.0, Vector2.LEFT)
	check(b.mark > 0.0, "ölünce sıçrar")
	var hp := b.hp
	run(0.5)
	check(not is_instance_valid(b) or b.hp < hp, "işaret çürütür")


func _test_mixes() -> void:
	var wanted := 0
	for room in W3Progress.rooms():
		for rule: String in W3Rules.LIST:
			wanted += int(room.rule != rule)
	check(W3Rules.MIXES.size() == wanted, "%d karışım tanımlı" % wanted)
	var names := {}
	for id: String in W3Rules.MIXES:
		names[W3Rules.MIXES[id].name] = true
	check(names.size() == wanted, "adlar farklı")
	for i in W3Progress.COINS:
		for rule: String in W3Rules.LIST:
			var room := W3Progress.rooms()[i]
			fresh(maxi(4, i + 1))
			put(i, W3Room.SLOT_AT)
			game.progress.carried = rule
			game.paste()
			if rule == room.rule:
				check(not game.progress.pastes.has(room.id), "kendi kuralı yapışmaz: " + room.id)
				continue
			var id := room.id + "+" + rule
			check(game.progress.pastes.get(room.id, "") == rule and id in game.progress.found, id + " yapışır ve bulunur")
			check(game.progress.wallet[i] > 0.0, id + " ilk ödül")
			put(i, 250.0)
			game.player.attacking = true
			for turn in 10:
				game.player.aim = Vector2.from_angle(turn * 0.7)
				run(1.0)
				for item: W3Prey in game.rooms[i].prey.duplicate():
					if is_instance_valid(item) and not item.gone and randf() < 0.4:
						item.hurt(item.max_hp * 0.7, Vector2.RIGHT)
			game.player.attacking = false
			check(game.progress.kills > 0, id + " oynanır")
	# Bellek sınırı ve sökme
	fresh(3)
	put(0, W3Room.SLOT_AT)
	game.progress.carried = "buyume"
	game.paste()
	put(1, W3Room.SLOT_AT)
	game.progress.carried = "tekrar"
	game.paste()
	check(game.progress.pastes.size() == 1, "RAM sınırı")
	put(0, W3Room.SLOT_AT)
	game.strip()
	check(game.progress.pastes.is_empty(), "sökülür")
	put(0, W3Room.FILE_AT)
	game.copy()
	check(game.progress.carried == "yuvarla", "duvardan kopyalanır")


func _test_pups() -> void:
	fresh(2)
	game.progress.pups[0] = 2
	put(1, 200.0)
	var before := game.progress.wallet[0]
	run(4.0)
	var plain := game.progress.wallet[0] - before
	check(plain > 0.0, "yavru uzaktayken kazanır")
	game.progress.pastes["otlak"] = "bulasma"
	before = game.progress.wallet[0]
	run(4.0)
	check(game.progress.wallet[0] - before > plain * 1.4, "yapışık kural yavru gelirine yansır")


# ---------------------------------------------------------------- kayıt

func _test_save() -> void:
	fresh(3)
	var p := game.progress
	p.on_disk = true
	p.wallet[1] = 321.0
	p.earned[1] = 900.0
	p.boards["otlak:0"] = 4
	p.levels["klasor"] = 1
	p.pups[0] = 3
	p.pastes["otlak"] = "tekrar"
	p.carried = "buyume"
	p.found.assign(["otlak+tekrar"])
	p.boss_wins = 1
	p.laps[0] = 2
	p.best[0] = 31.5
	p.tapes[0] = [10, 0, 104, 30, 20, 112]
	p.clones[0] = 2
	p.prizes[0] = 1
	p.golds[0] = true
	p.skin = W3Skins.all[1].id
	p.trail = W3Iz.NAMES.keys()[0]
	p.recount()
	p.save()
	var back := W3Progress.load_or_new()
	check(JSON.stringify(back.state()) == JSON.stringify(p.state()), "kayıt aynen geri gelir")
	for broken: String in ["", "{", "[1,2]", "null", '{"wallet":"x","opened":99,"steps":-5,"pastes":{"otlak":"yuvarla","zip":7},"levels":{"klasor":99},"boards":[1],"found":[3,"otlak+tekrar"],"carried":12}',
			'{"laps":[3,-1,"x"],"best":[0,1e999],"tapes":[[1,2],[1,2,199],"q"],"clones":[99],"golds":[1,true],"prizes":7}', '{"wallet":[1e999,null,"a"],"earned":{},"pups":[99,-4],"seconds":"x","seen":{}}']:
		var file := FileAccess.open(W3Progress.PATH, FileAccess.WRITE)
		file.store_string(broken)
		file.close()
		var safe := W3Progress.load_or_new()
		check(safe.opened >= 1 and safe.opened <= W3Progress.HATCH_ROOMS and safe.steps >= 0 and safe.wallet.size() == W3Progress.COINS and is_finite(safe.wallet[0]) and not safe.pastes.has("otlak") and safe.level_of("klasor") <= 1
				and safe.copies(0) <= W3Tracks.MOST_COPIES and safe.tapes.size() == W3Progress.COINS and is_finite(safe.passive(0)), "bozuk kayıt: " + broken.left(24))
	# Dört odalı eski kayıt: hiçbir şey eksilmeden açılır, Boss'u yenmişse alt kuyu hazırdır.
	var old := FileAccess.open(W3Progress.PATH, FileAccess.WRITE)
	old.store_string('{"wallet":[10,20,30,40],"earned":[100,200,300,400],"pups":[1,2,3,4],"laps":[1,1,1,1],"best":[30,20,30,26],"tapes":[[],[],[],[]],"clones":[1,0,0,0],"prizes":[0,0,0,0],"golds":[true,false,false,false],"opened":4,"steps":24,"hatch_open":true,"boss_wins":2}')
	old.close()
	var veteran := W3Progress.load_or_new()
	check(veteran.wallet[3] == 40.0 and veteran.wallet[4] == 0.0 and veteran.pups[3] == 4 and veteran.golds[0] and veteran.steps == 24 and veteran.below_open() and veteran.door_cost() == W3Progress.rooms()[4].door_cost, "dört odalı eski kayıt açılır")
	DirAccess.remove_absolute(W3Progress.PATH)
	p.on_disk = false


func _test_cards() -> void:
	check(W3Audio.DB.keys().all(func(cue: String) -> bool: return ResourceLoader.exists(W3Audio.ROOT % cue)), "her sesin w3_ dosyası var")
	check(W3Progress.cards().all(func(card: UpgradeData) -> bool: return ResourceLoader.exists("res://assets/sprites/w3/icons/%s.png" % card.id)), "her kartın simgesi var")
	fresh(4)
	var p := game.progress
	check(W3Progress.cards().size() >= 20, "en az 20 kart: %d" % W3Progress.cards().size())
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
	put(4, 250.0)
	var room := game.rooms[4]
	room._spawn_left = 999.0
	var base := p.damage()
	p.levels = {"katmaniz": 1, "gorevyon": 1, "karsivurus": 1, "imza_bicagi": 1, "altin_kopru": 1}
	p.found.assign(W3Rules.MIXES.keys().slice(0, 10))
	p.recount()
	check(is_equal_approx(p.damage(), base * 1.1), "imza: karışım başına hasar")
	var hand := room.add_prey("alti_parmak", Vector2(room.data.inward(440.0), room.data.floor_y()))
	hand.hurt(hand.max_hp * 0.92, Vector2.RIGHT)
	check(hand.gone, "görev yöneticisi bitirir")
	hand = room.add_prey("alti_parmak", game.player.position + Vector2(60, 0))
	game.player.sore = 1.0
	game.slashed(game.player.center(), PI, 40.0, 0.5, 10.0)
	check(hand.max_hp - hand.hp >= 14.9 and game.echoes.size() == 1, "geri al: şok dalgası")
	game.echoes[0].angle = 0.0
	game.echoes[0].far = 90.0
	var before := hand.hp
	hand.position = game.player.position + Vector2(50, 0)
	game._find_room()
	game._tick_echoes(0.5)
	check(hand.hp < before and game.echoes.is_empty(), "hayalet katman bir daha keser")


# ---------------------------------------------------------------- Boss

func _open_boss() -> void:
	fresh(4)
	game.progress.steps = W3Progress.steps_above(W3Progress.HATCH_ROOMS)
	game.progress.hatch_open = true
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
	var seen := {}
	var god := game.player
	for i in int(70.0 / STEP):
		god.safe = 1.0
		game.tick(STEP)
		seen[game.boss.move] = true
	check(seen.has(W3Boss.Move.NEXT) and seen.has(W3Boss.Move.BARS) and seen.has(W3Boss.Move.DEAL) and seen.has(W3Boss.Move.HANDS) and seen.has(W3Boss.Move.STUCK), "beş hamle de görülür: %s" % [seen.keys()])
	game.boss.move = W3Boss.Move.REST
	game.boss.hurt(game.boss.max_hp * 0.55, Vector2.LEFT)
	check(game.boss.rage and game.boss.move == W3Boss.Move.RAGE, "yarıda öfke")
	run(3.0)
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
	game.boss.move = W3Boss.Move.REST
	game.boss.hurt(1e9, Vector2.UP)
	run(3.0)
	check(game.boss == null and game.progress.boss_wins == 1, "Boss ölür")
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


# call_deferred işlensin diye bekleyen çağrıları elle bitirir.
func await_frame() -> void:
	if game.boss != null and game.boss.den.hearts <= 0:
		game.boss.den._lose()


# ---------------------------------------------------------------- BAŞYAPIT

func _open_atelier() -> W3Master:
	fresh(6)
	var p := game.progress
	p.steps = W3Progress.steps_above(W3Progress.MASTER_LEG) + W3Progress.MASTER_STEP
	game.shaft.depth = game.shaft.target()
	game.rebuild()
	game.player.position = Vector2(game.atelier.data.inward(W3Atolye.CANVAS_AT - 54.0), game.atelier.data.floor_y())
	run(0.1)
	game.atelier.start()
	return game.boss as W3Master


## Oyuncu dokunulmazken yalnız istenen hamle oynanır; bitene kadar.
func _play_move(boss: W3Master, move: W3Boss.Move, seconds := 9.0) -> void:
	boss._drop_all()
	boss._enter(move)
	for i in int(seconds / STEP):
		game.player.safe = 1.0
		game.tick(STEP)
		if game.boss == null or boss.move != move:
			break


func _test_atelier_door() -> void:
	fresh(6)
	var p := game.progress
	var studio := game.atelier.data
	p.laps[5] = 1
	p.best[5] = 40.0
	p.wallet[5] = 1e9
	game.player.position = Vector2(0, game.rooms[5].data.floor_y())
	check(not game.atelier.is_open() and p.can_dig(), "atölye kapısına inilmeden kapalı")
	run(9.0)
	check(p.sealed() and not p.can_dig() and p.steps == W3Progress.steps_above(5) + W3Progress.MASTER_STEP, "iskele atölyenin önünde durur: %d" % p.steps)
	check(is_equal_approx(game.shaft.depth, studio.floor_y()), "basamak atölyenin tabanına denk gelir: %.1f" % game.shaft.depth)
	game.player.move = -1.0
	run(1.6)
	game.player.move = 0.0
	check(game.here == game.atelier, "kapıdan yürüyerek girilir: %s" % game.player.position)
	game.player.position = Vector2(studio.inward(W3Atolye.CANVAS_AT - 54.0), studio.floor_y())
	game.player.aim = Vector2.LEFT
	game.player.attacking = true
	run(1.2)
	game.player.attacking = false
	check(game.boss is W3Master and game.atelier.fighting() and not game.arena.fighting(), "tuval kesilince BAŞYAPIT çıkar")
	game.player.safe = 99.0
	game.player.position = Vector2(studio.area.end.x - 20.0, studio.floor_y())
	game.player.vel = Vector2.ZERO
	game.player.move = 1.0
	run(1.0)
	game.player.move = 0.0
	check(studio.area.has_point(game.player.center()), "dövüşte kapı kapalı: %s" % game.player.position)
	# Daha aşağıda kalmış eski kayıt yolda kalmaz.
	var old := W3Progress.new()
	old.on_disk = false
	old.restore({"hatch_open": true, "boss_wins": 1, "opened": 8, "steps": W3Progress.all_steps()})
	check(old.opened == 8 and old.master_open() and not old.sealed() and old.master_wins == 0, "eski kayıt: atölye açık, yol açık")
	old.master_wins = 2
	var copy := W3Progress.new()
	copy.on_disk = false
	copy.restore(JSON.parse_string(JSON.stringify(old.state())))
	check(copy.master_wins == 2 and copy.capacity() == old.capacity(), "BAŞYAPIT kayda yazılır")
	copy.restore({"master_wins": "bozuk", "boss_wins": 1, "hatch_open": true})
	check(copy.master_wins == 0, "bozuk değer sıfır sayılır")


func _test_master() -> void:
	var boss := _open_atelier()
	var me := game.player
	var floor_y := game.atelier.data.floor_y()
	var seen := {}
	for i in int(60.0 / STEP):
		me.safe = 1.0
		game.tick(STEP)
		seen[boss.move] = true
	for move: W3Boss.Move in [W3Boss.Move.SIGN, W3Boss.Move.ADMIRE, W3Boss.Move.PALETTE, W3Boss.Move.DRAFTS, W3Boss.Move.ERASE, W3Boss.Move.FRAME]:
		check(seen.has(move), "hamle görülür: " + str(W3Master.WORDS[move]))
	# İmza: yerinde duran boyanır, uyarıda kimse yanmaz.
	boss._drop_all()
	boss.position.x = game.atelier.data.inward(90.0)
	me.position = Vector2(game.atelier.data.inward(300.0), floor_y)
	me.vel = Vector2.ZERO
	game.atelier.hearts = 9
	boss._enter(W3Boss.Move.SIGN)
	me.safe = 0.0
	run(W3Master.SIGN_WARN - 0.1)
	check(game.atelier.hearts == 9, "imza önce çizilir, can yakmaz")
	run(1.2)
	check(game.atelier.hearts == 8, "boya üstünden geçince can yakar: %d" % game.atelier.hearts)
	# Palet: bıçakla geri yollanır.
	boss._drop_all()
	boss.position.x = game.atelier.data.inward(90.0)
	me.position = Vector2(game.atelier.data.inward(300.0), floor_y)
	me.safe = 9.0
	var before := boss.hp
	boss._enter(W3Boss.Move.PALETTE)
	for i in int(4.0 / STEP):
		if not boss.palettes.is_empty() and boss.palettes[0].at.distance_to(me.center()) < 44.0:
			me.aim = (boss.palettes[0].at - me.center()).normalized()
			me.attacking = true
		game.tick(STEP)
		if boss.move == W3Boss.Move.STUCK:
			break
	me.attacking = false
	check(boss.move == W3Boss.Move.STUCK and boss.hp < before and boss.softness() > 2.0, "geri dönen palet sersemletir")
	# Kopyalar: sahte patlar, gerçeği sersemler.
	boss._drop_all()
	boss._enter(W3Boss.Move.DRAFTS)
	run(0.5)
	check(boss.fakes.size() == 2, "iki sahte çıkar")
	if boss.fakes.size() == 2:
		var x: float = boss.fakes[0].x
		game.strike(Vector2(x - 20.0, floor_y - 40.0), 0.0, 45.0, 1.0, 1.0, 1.0, [])
		check(boss.fakes.size() == 1 and boss.move == W3Boss.Move.DRAFTS and boss.drops.size() == 2, "yanlış kopya boya saçar")
		game.strike(boss.position + Vector2(-20.0, -40.0), 0.0, 45.0, 1.0, 1.0, 1.0, [])
		check(boss.move == W3Boss.Move.STUCK and boss.fakes.is_empty(), "gerçeği kesilince sersemler")
	# Silgi: seçilen sütun yakar, seçilmeyen yakmaz.
	for hit: bool in [true, false]:
		boss._drop_all()
		boss._enter(W3Boss.Move.ERASE)
		run(0.1)
		for at in W3Master.COLUMNS:
			if (at in boss.chosen) == hit:
				me.position = Vector2((boss.column(at).x + boss.column(at).y) * 0.5, floor_y)
				boss.position.x = game.atelier.data.inward(60.0 if me.position.x < game.atelier.data.center().x else 440.0)
				break
		me.vel = Vector2.ZERO
		me.safe = 0.0
		game.atelier.hearts = 9
		run(W3Master.ERASE_WARN + W3Master.ERASE_HOLD)
		check((game.atelier.hearts < 9) == hit, "silgi %s sütunda: %d" % ["seçili" if hit else "boş", game.atelier.hearts])
	# Çerçeve: duran yakalanır, koşan kurtulur.
	for run_away: bool in [false, true]:
		boss._drop_all()
		boss.position.x = game.atelier.data.inward(60.0)
		me.position = Vector2(game.atelier.data.inward(300.0), floor_y)
		me.vel = Vector2.ZERO
		me.safe = 0.0
		game.atelier.hearts = 9
		boss._enter(W3Boss.Move.FRAME)
		for i in int(1.75 / STEP):
			me.move = -1.0 if run_away and not boss.frames.is_empty() and boss.frames[0].age > W3Master.FRAME_CHASE else 0.0
			game.tick(STEP)
		me.move = 0.0
		check((game.atelier.hearts == 9) == run_away, "çerçeve, %s" % ("kaçan" if run_away else "duran"))
	# Öfke
	me.safe = 99.0
	boss._enter(W3Boss.Move.REST)
	boss.hurt(boss.max_hp * 0.55, Vector2.LEFT)
	check(boss.rage and boss.move == W3Boss.Move.RAGE, "yarıda öfke")
	run(2.0)
	boss._drop_all()
	boss._enter(W3Boss.Move.SIGN)
	run(1.2)
	check(boss.signs.size() == 2, "öfkede iki imza")
	for move: W3Boss.Move in [W3Boss.Move.PALETTE, W3Boss.Move.DRAFTS, W3Boss.Move.ERASE, W3Boss.Move.FRAME]:
		_play_move(boss, move, 12.0)
		check(boss.move != move, "öfkede hamle biter: " + str(W3Master.WORDS[move]))
	for rule: String in W3Rules.LIST:
		game.atelier.set_rule(rule)
		boss.hp = boss.max_hp * 0.4
		var was := boss.hp
		for i in int(8.0 / STEP):
			me.safe = 1.0
			game.tick(STEP)
			if i % 60 == 0 and boss.move != W3Boss.Move.RAGE:
				boss.hurt(1.0, Vector2.UP)
			for item: W3Prey in game.atelier.prey.duplicate():
				if is_instance_valid(item) and not item.gone and randf() < 0.01:
					item.hurt(9999.0, Vector2.UP)
		check(game.boss != null and boss.hp < was, "atölyede " + rule)
	# Zafer
	var gain := game.progress.global_gain()
	var room := game.progress.capacity()
	boss._enter(W3Boss.Move.REST)
	boss.hurt(1e9, Vector2.UP)
	run(3.0)
	check(game.boss == null and game.progress.master_wins == 1, "BAŞYAPIT tuvaline döner")
	check(is_equal_approx(game.progress.global_gain(), gain * W3Progress.MASTER_GAIN) and game.progress.capacity() == room + 1, "kalıcı ödül: gelir ve bir kopya")
	check(not game.progress.sealed(), "iskele yeniden iner")
	run(3.2)
	game.atelier.start()
	check(game.boss != null and game.boss.max_hp > W3Master.MASTER_HEALTH * 1.5, "ikinci dövüş daha çetin")


func _test_master_lost() -> void:
	_open_atelier()
	for i in 40:
		if game.boss == null:
			break
		game.player.safe = 0.0
		game.shove(game.player.position + Vector2(5, 0), 1.0)
		await_frame()
	run(0.5)
	check(game.boss == null and game.progress.master_wins == 0, "can bitince dövüş biter")
	check(absf(game.player.position.x) < 44.0 and absf(game.player.position.y - game.atelier.data.floor_y()) < 2.0, "kapının önünde ayılır: %s" % game.player.position)
	game.player.move = -1.0
	run(1.0)
	game.player.move = 0.0
	check(game.here == game.atelier, "kapı yeniden açılır")