extends Node
## World 3 denetimi (ekransız). Kendi APPDATA kopyasında çalışır (yolu "sloppy_sim" içermeli).
##   ... --headless res://tools/w3_check.tscn -- test            kurallar, odalar, kayıt, Boss
##   ... --headless res://tools/w3_check.tscn -- test 0/4        denetimlerin dörtte biri (parçalar aynı anda, ayrı APPDATA ile koşar)
##   ... --headless res://tools/w3_check.tscn -- denge [tohum]   baştan sona oynayan robot
##   ... --headless res://tools/w3_check.tscn -- gelir <kural> <oda 0-7> [dakika] [bekle]   kuralın elle av gelirine etkisi (kuralsız odaya oranı)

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
	if args.has("gelir"):
		_measure(args[1], int(args[2]), float(args[3]) if args.size() > 3 else 10.0, args.has("bekle"))
		get_tree().quit()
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


# ---------------------------------------------------------------- karışım puanı, prim sepeti, KAVGA

func _test_score() -> void:
	fresh()
	var p := game.progress
	var id := 0
	for step: Array in [[0, 0.0], [28, 28.0], [36, 31.2], [60, 40.8]]:
		while p.found.size() < step[0]:
			p.found.append("deneme%d" % id)
			id += 1
		check(is_equal_approx(p.mix_score(), step[1]), "%d karışım = %.1f puan: %.2f" % [step[0], step[1], p.mix_score()])
	check(is_equal_approx(p.global_gain(), 3.04), "60 karışımda gelir x3,04: %.3f" % p.global_gain())
	check(W3Rules.MIXES.values().all(func(mix: Dictionary) -> bool: return mix.auto <= 1.7), "yavru payı 1,7'yi geçmez")


func _test_basket() -> void:
	fresh()
	put(0, 60.0)
	var sheep := game.rooms[0].add_prey("koyun", Vector2(-300, game.rooms[0].data.floor_y()))
	check(is_equal_approx(sheep.value(), 1.0), "primsiz av kendi değerinde")
	sheep.grow = 0.4
	sheep.perks["a"] = 0.3
	sheep.perks["b"] = 0.1
	check(is_equal_approx(sheep.value(), 2.0), "primler toplanır, çarpılmaz: %.2f" % sheep.value())
	game.progress.levels["kalite"] = 5
	game.progress.recount()
	check(is_equal_approx(sheep.value(), 2.75), "Yüksek Kalite sepetin içini büyütür: %.2f" % sheep.value())
	sheep.perks["a"] = 9.0
	check(is_equal_approx(sheep.value(), 3.0), "sepet tavanı: av en çok 3 kat: %.2f" % sheep.value())


# Yalnız verilen avların olduğu, KAVGA yapıştırılmış oda.
func _ring(at: int, kinds: Array, gap: float) -> Array[W3Prey]:
	fresh(maxi(4, at + 1))
	game.progress.pastes[W3Progress.rooms()[at].id] = "kavga"
	var room := game.rooms[at]
	room.refresh_rules()
	put(at, 40.0)
	game.player.safe = 1e6
	_hush(room)
	var result: Array[W3Prey] = []
	for i in kinds.size():
		var y := room.data.floor_y()
		if W3Prey.LOOKS[kinds[i]].get("fly", false):
			y -= 110.0
		result.append(room.add_prey(kinds[i], Vector2(room.data.inward(330.0 + i * gap), y)))
	return result


# Oda kendiliğinden av çıkarmaz.
func _hush(room: W3Room) -> void:
	for item: W3Prey in room.prey.duplicate():
		room.lose(item)
	room._spawn_left = 1e6
	if room is W3Bahce:
		for pot in (room as W3Bahce).pots:
			pot.wait = 1e6
	elif room is W3Galeri:
		for hook in (room as W3Galeri).hooks:
			hook.wait = 1e6
	elif room is W3Tuval:
		(room as W3Tuval)._erasers_left = 1e6
	elif room is W3Otlak:
		(room as W3Otlak)._rare = 1e6


# Kavga bitene kadar yalnız dövüşçüleri adımlar (rastgele inek gibi konuklar karışmasın).
func _fight(room: W3Room, seconds := 8.0) -> W3Prey:
	for i in int(seconds / STEP):
		room.fire("tick", room, STEP)
		for item: W3Prey in room.prey.duplicate():
			if not item.gone:
				item.tick(STEP)
		for item in room.prey:
			if item.wins > 0:
				return item
	return null


func _test_kavga() -> void:
	# Toplam korunur
	var pair := _ring(0, ["koyun", "pembe"], 16.0)
	var champ := _fight(game.rooms[0])
	check(champ != null and is_equal_approx(champ.raw(), 3.0) and is_equal_approx(champ.value(), 3.0 * (1.0 + W3Kavga.RINGS.otlak.prize)) and champ.bulk() > 1.05 and champ.hp == champ.max_hp and game.rooms[0].prey.size() == 1, "koyun: ganimet taşınır, prim bir kez eklenir, kazanan irileşir")
	check(game.progress.wallet[0] == 0.0, "kavga para basmaz")
	# Şişmişlerin toplamı da korunur, prim bir kez uygulanır
	pair = _ring(0, ["koyun", "koyun"], 16.0)
	pair[0].set_grow(0.8)
	pair[1].set_grow(0.2)
	var sum := pair[0].value() + pair[1].value()
	champ = _fight(game.rooms[0])
	if champ != null:
		champ.perks.clear()
	check(champ != null and is_equal_approx(champ.value(), sum), "şişmiş ganimet ne artar ne eksilir: %.2f / %.2f" % [champ.value() if champ != null else 0.0, sum])
	# İnek ve altın karışmaz
	pair = _ring(0, ["inek", "altin", "koyun"], 4.0)
	run(0.2)
	check(pair.all(func(item: W3Prey) -> bool: return item.foe() == null), "inek ve altın dövüşmez")
	# Aynı anda iki kavga, üç galibiyet
	pair = _ring(0, ["koyun", "koyun", "koyun", "koyun", "koyun", "koyun"], 3.0)
	run(0.1)
	check(pair.filter(func(item: W3Prey) -> bool: return item.foe() != null).size() == 4, "aynı anda en çok iki kavga")
	pair = _ring(0, ["koyun", "koyun"], 16.0)
	pair[0].wins = W3Kavga.WINS
	run(0.3)
	check(pair[0].foe() == null, "üç galibiyetten sonra yutmaz")
	# Tavan
	pair = _ring(0, ["koyun", "koyun"], 16.0)
	pair[0].loot = 5.0
	pair[1].loot = 5.0
	champ = _fight(game.rooms[0])
	check(champ != null and is_equal_approx(champ.raw(), W3Kavga.CAP), "taşınan değer tavanı 6 kat")
	if champ != null:
		champ.wins = 3
		W3Kavga.reward(champ)
		check(is_equal_approx(champ.value(), champ.raw() * 3.0), "galibiyet primi sepet tavanını (x3) aşamaz: %.2f" % champ.value())
	# Odadan çıkınca dağılır, sökünce normale döner, kesilenin rakibi serbest kalır
	pair = _ring(0, ["koyun", "koyun"], 16.0)
	run(0.1)
	check(pair[0].foe() == pair[1], "kapışırlar")
	put(1, 200.0)
	check(pair[0].foe() == null and pair[1].foe() == null, "odadan çıkınca kavga dağılır")
	pair = _ring(0, ["koyun", "koyun"], 16.0)
	run(0.1)
	pair[0].hurt(1e6, Vector2.UP)
	check(pair[1].foe() == null and pair[1].rest > 0.0, "rakibi kesilen serbest kalır")
	pair = _ring(0, ["koyun", "koyun", "koyun", "koyun"], 14.0)
	champ = _fight(game.rooms[0])
	put(0, W3Room.SLOT_AT)
	game.strip()
	check(champ != null and game.rooms[0].prey.all(func(item: W3Prey) -> bool: return item.foe() == null and item.wins == 0 and item.loot == 0.0 and item.perks.is_empty() and is_equal_approx(item.bulk(), 1.0)), "sökünce av normale döner")
	run(3.0)
	check(game.rooms[0].prey.all(func(item: W3Prey) -> bool: return item.foe() == null), "sökülünce kavga başlamaz")


func _test_kavga_rooms() -> void:
	# Pencere: yalnız olgunlar, bir tam ekran, dört saniye
	var pair := _ring(1, ["tebrik", "yalniz"], 90.0)
	run(0.2)
	check(pair[0].foe() == null, "olgunlaşmamış pencere kapışmaz")
	for item in pair:
		(item as W3Pencere).bloom = 1.0
	var sum := pair[0].raw() + pair[1].raw()
	var champ := _fight(game.rooms[1])
	check(champ != null and is_equal_approx(champ.raw(), sum) and champ.perks.has("tam_ekran"), "tam ekran reklam primi")
	if champ != null:
		champ.grow = 0.0
		check(is_equal_approx(champ.value(), sum * (1.0 + W3Pencere.FULL_WORTH)), "prim toplamın üstüne bir kez: %.2f" % champ.value())
	run(4.3)
	check(champ != null and is_instance_valid(champ) and champ.perks.is_empty(), "tam ekran dört saniyede küçülür")
	# İndirme: 0,8 sn, kazanan %90'a dolar, bir daha kavga etmez
	pair = _ring(2, ["mp3", "korsan"], 14.0)
	var from := pair[0].position.y
	run(0.7)
	check(pair[0].foe() == pair[1] and absf(pair[0].position.y - from) < 12.0, "kavga sürerken düşmezler: %.0f" % (pair[0].position.y - from))
	run(0.3)
	champ = game.rooms[2].prey[0]
	check(game.rooms[2].prey.size() == 1 and (champ as W3Balik).share() >= 0.9 and champ.loot > 0.0 and not champ.wins < 1, "kazanan indirme dolar")
	# Zip: uyuyan karışmaz, dosyalar toplanır, en çok 10
	pair = _ring(3, ["yarasa", "yarasa"], 16.0)
	run(0.2)
	check(pair[0].foe() == null, "uyuyan zip karışmaz")
	game.progress.boards["zip:1"] = 4
	for item in pair:
		(item as W3Yarasa)._enter(W3Yarasa.Mood.FLY, 9.0)
	champ = _fight(game.rooms[3])
	check(champ != null and (champ as W3Yarasa).files() == W3Yarasa.MOST_FILES, "dökülen dosya en çok 10")
	if champ != null:
		champ.die(Vector2.UP)
		check(game.rooms[3].count(["cikti"]) == 10, "on dosya dökülür")
		check(game.rooms[3].prey.all(func(item: W3Prey) -> bool: return item.kind != "cikti" or item.perks.has("zafer")), "prim dökülen dosyalara geçer")
	# Zip: uyanan yanındakini de uyandırır
	_ring(3, ["yarasa", "yarasa", "yarasa"], 40.0)
	game.player.position.x = game.rooms[3].data.inward(40.0)
	(game.rooms[3] as W3Zip)._stir(W3Zip.CALM + 0.1)
	check(game.rooms[3].prey.filter(func(item: W3Prey) -> bool: return (item as W3Yarasa).mood == W3Yarasa.Mood.STIR).size() == 2, "iki zip birlikte uyanır")
	# Portre: kavgada sarkmış sayılmaz, kazanan kısa süre sersem
	pair = _ring(4, ["portre", "portre"], 64.0)
	for item in pair:
		(item as W3Portre).daze(5.0)
	run(0.3)
	check(pair[0].foe() == pair[1] and not (pair[0] as W3Portre).out() and is_equal_approx(pair[0].deed(), 1.0), "kavgadaki portre sarkmış sayılmaz")
	champ = _fight(game.rooms[4])
	check(champ != null and is_equal_approx(champ.loot, 1.0), "portre imzayı alır: %.2f" % (champ.loot if champ != null else 0.0))
	run(0.4)
	check(champ != null and (champ as W3Portre).out(), "kazanan sersemken sarkar")
	run(2.0)
	check(champ != null and is_instance_valid(champ) and not (champ as W3Portre).out(), "sersemlik geçer")
	# Tuval: taslak taslakla dövüşmez, silgi yarısını yutar
	pair = _ring(5, ["taslak", "taslak"], 10.0)
	run(0.3)
	check(pair[0].foe() == null, "taslaklar birbirine girmez")
	pair = _ring(5, ["taslak", "silgi"], 24.0)
	pair[0].hp = 0.001
	var ink := pair[1].worth
	champ = _fight(game.rooms[5])
	check(champ == pair[1] and is_equal_approx(champ.worth, ink) and champ.loot > 0.2 and champ.loot < 0.5, "silgi taslağın yarısını yutar: %.2f" % (champ.loot if champ != null else 0.0))
	pair = _ring(5, ["taslak", "silgi"], 24.0)
	pair[1].hp = 0.001
	champ = _fight(game.rooms[5])
	check(champ == pair[0] and is_equal_approx(champ.loot, ink), "taslak da kazanabilir")
	# Bant: sıradaki girmez, kazanan küçük numarayı alır, zincir şaşmaz
	pair = _ring(6, ["paket", "paket", "paket"], 20.0)
	var least := (pair[1] as W3Paket).number
	run(0.1)
	check(pair[0].foe() == null and pair[1].foe() == pair[2], "sıradaki paket kavgaya girmez")
	champ = _fight(game.rooms[6])
	check(champ != null and (champ as W3Paket).number == least and is_equal_approx(champ.value(), 2.0 * (1.0 + W3Kavga.RINGS.bant.prize)), "sürüm: küçük numara, toplam + prim: %.2f" % (champ.value() if champ != null else 0.0))
	check(game.rooms[6].fight_wait > 1.0, "iki kavganın arası açılır")
	pair[0].hurt(1e6, Vector2.UP)
	if champ != null:
		champ.hurt(1e6, Vector2.UP)
	check((game.rooms[6] as W3Bant).chain == 2, "kavga zinciri koparmaz")
	# Arena: takım kalmaz, küçük prim, tavan 18; sökünce takımlar döner
	pair = _ring(7, ["antivirus", "antivirus"], 20.0)
	sum = pair[0].value() + pair[1].value()
	champ = _fight(game.rooms[7])
	check(champ != null and is_equal_approx(champ.raw(), sum) and champ.value() < sum * 1.1, "herkes herkese: ganimet aynen taşınır, prim küçük")
	pair = _ring(7, ["antivirus", "antivirus"], 20.0)
	pair[0].worth = 12.0
	pair[1].worth = 12.0
	champ = _fight(game.rooms[7])
	check(champ != null and is_equal_approx(champ.worth, W3Kavga.ARENA_CAP), "arenada değer tavanı 18")
	pair = _ring(7, ["antivirus", "antivirus"], 20.0)
	run(0.2)
	check(pair[0].foe() == pair[1], "aynı takım kapışır")
	put(7, W3Room.SLOT_AT)
	game.strip()
	run(1.0)
	check(pair[0].foe() == null and pair[1].foe() == null, "sökünce takımlar geri gelir")
	# İkiz doğum: avlar yan yana gelir, sayıları artmaz
	for at: int in [0, 6]:
		var born: Array[int] = []
		for on in [false, true]:
			seed(5)
			_ring(at, [], 0.0)
			var room := game.rooms[at]
			if not on:
				game.progress.pastes.clear()
				room.refresh_rules()
			room._spawn_left = 0.0
			var total := 0
			for i in int(30.0 / STEP):
				room._spawn_left -= STEP
				var before := room.prey.size()
				room._spawn(STEP)
				if on:
					W3Kavga.pair_up(room, before)
				for item: W3Prey in room.prey.duplicate():
					total += int(item.kind in W3Kavga.ring(room).kinds)
				if room.prey.size() >= 2 or not on:
					if on and room.twin == null and room.prey.size() == 2 and room.prey.all(func(item: W3Prey) -> bool: return item.kind in W3Kavga.ring(room).kinds):
						check(room.prey[0].center().distance_to(room.prey[1].center()) < 60.0, "ikizler yan yana doğar")
					for item: W3Prey in room.prey.duplicate():
						room.lose(item)
				elif room.prey.size() == 1:
					total -= int(room.prey[0].kind in W3Kavga.ring(room).kinds)
			born.append(total)
		check(absi(born[1] - born[0]) <= 2, "ikiz doğum av sayısını artırmaz: %s" % [born])
	# Dosya duvarda durur ama kendi odasında işlemez
	fresh(8)
	check(game.rooms[7].rules.is_empty(), "KAVGA kendi odasında kendiliğinden işlemez")
	put(7, W3Room.FILE_AT)
	game.copy()
	check(game.progress.carried == "kavga", "KAVGA duvardan kopyalanır")
	put(7, W3Room.SLOT_AT)
	game.paste()
	check(game.rooms[7].rules == ["kavga"] and "cakisma+kavga" in game.progress.found, "ev sahibi hücre yapışır")


## Ölçüm bu kadar tohumun ortalamasıdır.
const SEEDS := 3


## Kuralın elle av gelirine etkisi. Avcı kavgadakine dokunmaz, en değerliye gider.
## wait: her avdan önce kavga kazananını en çok 4 sn bekler (iki koşuda da aynı oyuncu değil: kuralsız odada beklemez).
func _measure(rule: String, at: int, minutes: float, wait := false) -> void:
	var gain: Array[float] = []
	var kill_rate: Array[float] = []
	var bouts := 0
	for turn in SEEDS * 2:
		var on := turn >= SEEDS
		seed(11 + turn % SEEDS)
		fresh(8)
		var id := W3Progress.rooms()[at].id
		if on:
			game.progress.pastes[id] = rule
			game.rooms[at].refresh_rules()
		for slot in 3:
			game.progress.boards["%s:%d" % [id, slot]] = 1 if slot < 2 else 3
		# Bıçak odaya göre: ortalama av iki kesişte ölür.
		for level in 200:
			if game.progress.damage() * 2.0 >= game.rooms[at].base_hp():
				break
			game.progress.boards["otlak:0"] = level
		put(at, 250.0)
		var from := game.progress.earned[at]
		var seen := {}
		var idle := 0.0
		var kills := game.progress.kills
		var first := kills
		for i in int(minutes * 60.0 / STEP):
			if game.progress.kills != kills:
				kills = game.progress.kills
				idle = 0.0
			idle += STEP
			if on and wait and idle < 4.0 and not game.rooms[at].prey.any(func(item: W3Prey) -> bool: return item.wins > 0):
				game.player.move = 0.0
				game.player.attacking = false
			else:
				_hunt(at)
			game.tick(STEP)
			for item in game.rooms[at].prey:
				if item.wins > seen.get(item.get_instance_id(), 0):
					seen[item.get_instance_id()] = item.wins
					bouts += int(on)
		gain.append((game.progress.earned[at] - from) / game.progress.unit(at) / minutes)
		kill_rate.append((game.progress.kills - first) / minutes)
	var plain := _mean(gain.slice(0, SEEDS))
	var ruled := _mean(gain.slice(SEEDS))
	print("tohum tohum: ", range(SEEDS).map(func(k: int) -> String: return "x%.2f" % (gain[SEEDS + k] / maxf(0.01, gain[k]))), " | kesiş/dk %.1f -> %.1f" % [_mean(kill_rate.slice(0, SEEDS)), _mean(kill_rate.slice(SEEDS))])
	print("GELİR %s+%s: kuralsız %.1f, kurallı %.1f av değeri/dk -> x%.2f | dakikada %.1f kavga%s" % [W3Progress.rooms()[at].id, rule, plain, ruled, ruled / maxf(0.01, plain), bouts / minutes / SEEDS, " (bekleyen avcı)" if wait else ""])


func _mean(row: Array[float]) -> float:
	return row.reduce(func(sum: float, each: float) -> float: return sum + each, 0.0) / row.size()


func _hunt(at: int) -> void:
	var me := game.player
	me.move = 0.0
	me.climb = 0.0
	me.attacking = false
	if game.here != game.rooms[at]:
		put(at, 250.0)
		return
	var best: W3Prey = null
	var top := 0.0
	for item in game.here.prey:
		if item.gone or item.foe() != null:
			continue
		if item is W3Paket and (item as W3Paket).number != (game.here as W3Bant).front():
			continue
		var score := item.value() / (60.0 + item.center().distance_to(me.center()))
		if score > top:
			top = score
			best = item
	if best == null:
		return
	var gap := best.center() - me.center()
	me.aim = gap.normalized()
	me.attacking = gap.length() < 60.0
	me.move = signf(gap.x) if absf(gap.x) > 22.0 else 0.0
	me.jump_pressed = gap.y < -36.0 and absf(gap.x) < 70.0 and me.grounded
	me.jump_held = true
	me.climb = 1.0 if gap.y > 50.0 else 0.0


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
			# Zarlı vuruşlar kimseyi öldürmemiş olabilir (arenada kazanan canını doldurur): biri kesin kesilir.
			var before := game.progress.kills
			var left := game.rooms[i].prey.filter(func(item: W3Prey) -> bool: return not item.gone and not item.ghost)
			if not left.is_empty():
				left[0].hurt(1e9, Vector2.RIGHT)
			check(game.progress.kills > (before if not left.is_empty() else 0), id + " oynanır")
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
	p.met_baki = true
	p.memories = 12.0
	p.form = "hinc"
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


# ---------------------------------------------------------------- BAKİ.BAK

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
	var price := p.pad_cost(game.rooms[0].data, 0)
	p.pups[0] = 2
	var idle := p.passive(0)
	check(game.baki.wear("istif") and is_equal_approx(p.global_gain(), money + 0.3) and p.pad_cost(game.rooms[0].data, 0) > price, "İSTİF: gelir artar, fiyat artar")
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


# Olay yapılır, beklenen sesler duyuldu mu bakılır.
func _hears(ear: Ear, cues: Array, act: Callable) -> void:
	ear.heard.clear()
	act.call()
	for cue: String in cues:
		check(cue in ear.heard, "ses çalar: %s (duyulan: %s)" % [cue, ear.heard])


func _test_kat4_sounds() -> void:
	fresh(8)
	var ear := Ear.new()
	game.add_child(ear)
	game.audio = ear
	var p := game.progress
	# Güncelleme Bandı.
	put(6, 420.0)
	var belt := game.rooms[6] as W3Bant
	var parcel := func() -> W3Paket:
		var item := belt.add_prey("paket", Vector2(belt.data.inward(300.0), belt.data.floor_y())) as W3Paket
		item.number = -1
		return item
	belt._spawn_left = 0.0
	_hears(ear, ["paket_dogdu"], func() -> void: belt._spawn(STEP))
	belt.chain = 4
	_hears(ear, ["zincir"], func() -> void: belt.cut(parcel.call()))
	belt.chain = 3
	_hears(ear, ["zincir_kop"], func() -> void: belt.snap(Vector2.ZERO, "KAÇTI"))
	p.boards["bant:0"] = 1
	_hears(ear, ["ertele"], func() -> void: belt.arrived(parcel.call()))
	p.boards["bant:0"] = 0
	_hears(ear, ["beta_ters"], func() -> void: belt.arrived(belt.add_prey("beta_paket", Vector2(belt.data.inward(300.0), belt.data.floor_y())) as W3Paket))
	p.boards["bant:2"] = int(belt.data.board_row(2)[4])
	belt.chain = 14
	belt.reverse = 0.0
	_hears(ear, ["buyuk_surum"], func() -> void:
		belt.cut(parcel.call())
		check(not "zincir" in ear.heard, "büyük sürümde zincir susar")
		belt.tick(STEP))
	check(belt.prey.all(func(item: W3Prey) -> bool: return item.gone or item.hp < item.max_hp), "büyük sürüm bütün paketleri vurur")
	check(belt.coin_voice() == "bant" and game.rooms[7].coin_voice() == "cakisma" and game.rooms[0].coin_voice() == "", "4. katın para sesi kendinin")
	# Çakışma Arenası.
	put(7, 326.0)
	var ring := game.rooms[7] as W3Cakisma
	p.boards["cakisma:0"] = 1
	var fighter := func(kind: String) -> W3Dovus: return ring.add_prey(kind, Vector2(ring.data.inward(326.0), ring.data.floor_y())) as W3Dovus
	_hears(ear, ["tokat"], func() -> void: W3Kavga.blow(fighter.call("antivirus"), fighter.call("hizlandirici"), 0.1))
	_hears(ear, ["nakavt", "kafes"], func() -> void: ring.settle(fighter.call("antivirus"), fighter.call("hizlandirici")))
	_hears(ear, ["duduk", "dovus_ol"], func() -> void:
		var one: W3Dovus = fighter.call("antivirus")
		var two: W3Dovus = fighter.call("hizlandirici")
		one._rival = two
		two._rival = one
		ring._whistle(400.0))
	# Parkur.
	var me := game.player as W3PlayerKat4
	var lane := game.lanes[6] as W3TrackKat4
	game.lane = lane
	lane.begin()
	var rail := -1
	for i in lane.rails.size():
		if float(lane.rails[i].launch) > 0.0:
			rail = i
	if rail < 0:
		lane = game.lanes[7] as W3TrackKat4
		game.lane = lane
		lane.begin()
		for i in lane.rails.size():
			if float(lane.rails[i].launch) > 0.0:
				rail = i
	var bar: Dictionary = lane.rails[rail]
	me.position = lane.spot(float(bar.a) + float(bar.w) * 0.3, float(bar.v) + float(bar.dv) * 0.3)
	me.vel = Vector2.ZERO
	me.grounded = false
	me.climb = 0.0
	_hears(ear, ["ray_bin", "ray_kay", "ray_yuz"], func() -> void:
		for i in 180:
			lane.ride(me, STEP)
			if "ray_yuz" in ear.heard:
				break)
	var card: Dictionary = lane.dlls[0]
	lane.hand.clear()
	card.taken = false
	me.position = card.at
	_hears(ear, ["dll_al"], func() -> void: lane.touch(STEP))
	lane.hand.assign(["roket", "zipla"])
	game.quiet = false
	_hears(ear, ["dll_takas"], func() -> void: lane.swap_dll())
	game.quiet = true
	for pair: Array in [["roket", "roket"], ["zipla", "dll_zipla"], ["dondur", "don"]]:
		me.grounded = false
		lane.hand.assign([pair[0]])
		_hears(ear, [pair[1]], func() -> void: lane.delete_dll(me))
	_hears(ear, ["don_biter"], func() -> void:
		for i in 100:
			lane.move(STEP))
	for name_of: String in ["odak", "cakis_uyari"]:
		var track: W3TrackKat4 = null
		for item in game.lanes:
			if item is W3TrackKat4 and not ((item as W3TrackKat4).focuses if name_of == "odak" else (item as W3TrackKat4).punches).is_empty():
				track = item
		var piece: Dictionary = (track.focuses if name_of == "odak" else track.punches)[0]
		me.position = (piece.box as Rect2).get_center()
		_hears(ear, [name_of], func() -> void:
			for i in 200:
				track.move(STEP))
		me.position += Vector2(0, -2000)
		ear.heard.clear()
		for i in 200:
			track.move(STEP)
		check(not name_of in ear.heard, "uzaktan duyulmaz: " + name_of)
	p.laps[6] = 1
	p.laps[7] = 1
	me._dash_rest = 0.4
	_hears(ear, ["gorev"], func() -> void: me._leap_wall())
	ear.heard.clear()
	me._leap_wall()
	check(not "gorev" in ear.heard, "atılma hazırsa GÖREV YÖNETİCİSİ susar")
	me.jump_pressed = true
	me.grounded = true
	_hears(ear, ["kaydir"], func() -> void: me._tick_dash(STEP))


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
	if game.arena.hearts <= 0 and game.boss != null:
		game.arena._lose()