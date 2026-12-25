extends Node
## World 3 denetimi (ekransız). Kendi APPDATA kopyasında çalışır (yolu "sloppy_sim" içermeli).
##   ... --headless res://tools/w3_check.tscn -- test            kurallar, odalar, kayıt, Boss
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
		get_tree().quit(bot.play())
		return
	for method: Dictionary in get_method_list():
		if str(method.name).begins_with("_test_"):
			call(method.name)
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
	for i in rooms - 1:
		p.steps += W3Progress.rooms()[i].steps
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
	for i in 4:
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
	for i in 4:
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
	check(W3Rules.MIXES.size() == 12, "12 karışım tanımlı")
	var names := {}
	for id: String in W3Rules.MIXES:
		names[W3Rules.MIXES[id].name] = true
	check(names.size() == 12, "adlar farklı")
	for i in 4:
		for rule: String in W3Rules.LIST:
			var room := W3Progress.rooms()[i]
			fresh(4)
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
		check(safe.opened >= 1 and safe.opened <= 4 and safe.steps >= 0 and safe.wallet.size() == 4 and is_finite(safe.wallet[0]) and not safe.pastes.has("otlak") and safe.level_of("klasor") <= 1
				and safe.copies(0) <= W3Tracks.MOST_COPIES and safe.tapes.size() == 4 and is_finite(safe.passive(0)), "bozuk kayıt: " + broken.left(24))
	DirAccess.remove_absolute(W3Progress.PATH)
	p.on_disk = false


func _test_cards() -> void:
	check(W3Audio.DB.keys().all(func(cue: String) -> bool: return ResourceLoader.exists(W3Audio.ROOT % cue)), "her sesin w3_ dosyası var")
	check(W3Progress.cards().all(func(card: UpgradeData) -> bool: return ResourceLoader.exists("res://assets/sprites/w3/icons/%s.png" % card.id)), "her kartın simgesi var")
	fresh(4)
	var p := game.progress
	check(W3Progress.cards().size() >= 20, "en az 20 kart: %d" % W3Progress.cards().size())
	for i in 4:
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
	check(p.capacity() == 3, "RAM kartı")


# ---------------------------------------------------------------- Boss

func _open_boss() -> void:
	fresh(4)
	game.progress.steps = W3Progress.all_steps()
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
	if game.arena.hearts <= 0 and game.boss != null:
		game.arena._lose()