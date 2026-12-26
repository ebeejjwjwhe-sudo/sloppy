extends Node
## World 2 denetimi. Ekransız:  godot --headless --path . res://tools/td_check.tscn -- [test | kural | buyu | evrim | denge <tohum> <en çok tur> | sira <diyar> <harcanan Hurda> | olay <deneme>]
## test: kural denetimleri (kural, buyu ve evrim onun üç parçası). denge: kendi kendine oynayan bir oyuncu World 2'yi baştan bitirir, her turu bir satır yazar.
## olay: her diyar olayını vasat bir oyuncuyla oynatır; ne sıklıkta HARİKA / İDARE EDER / OLMADI çıktığını ve ortalama ödülünü yazar.
## sira: aynı kartlarla iyi ve rastgele kat sırasını karşılaştırır; sıranın ne kadar işe yaradığı böyle ölçülür.
## Sayı denemek için: hp=1,7,40,220,1500 (diyar başına can), artis=... (dalga başına can katı), hurda=... (diyar başına ödül), fiyat=1,1,1,1,1 (diyar başına fiyat çarpanı).

const STEP := 0.08
## Oyuncunun tepki süresi ve elle prompt yollama payı.
const THINK := 0.5
const CLICKS := 0.55

var game: TdGame
var _random := RandomNumberGenerator.new()
var _scatter := false
var _use_return := true
var _failed := 0
var _stamps := []
## Son turda Boss'un canının ne kadarı gitti.
var _boss_hurt := 0.0
## Kaç kat çöktü.
var _fell := 0


func _ready() -> void:
	# Başsız denetimde ilk karede menü müziği yüklenmesin.
	AudioManager.music.order = "-"
	var words := OS.get_cmdline_user_args()
	if "buyu" in words or "evrim" in words or "kural" in words:
		# Uzun denetimin parçaları ayrı pencerelerde aynı anda koşabilsin.
		if "kural" in words:
			_test()
			await _lost_targets()
		elif "buyu" in words:
			_spell_rules()
		else:
			_evo_rules()
		print("BİTTİ, hata: ", _failed)
		get_tree().quit(1 if _failed > 0 else 0)
		return
	_use_return = "iadesiz" not in words
	if words.is_empty() or words[0] == "test":
		_test()
		await _lost_targets()
		_spell_rules()
		_evo_rules()
		print("BİTTİ, hata: ", _failed)
	elif words[0] == "olay":
		_odds(int(words[1]) if words.size() > 1 else 20)
	elif words[0] == "sira":
		_order(int(words[1]), float(words[2]))
	else:
		_balance(int(words[1]) if words.size() > 1 else 1, int(words[2]) if words.size() > 2 else 60)
	get_tree().quit(1 if _failed > 0 else 0)


func _new_game(progress: TdProgress) -> TdGame:
	var made := TdGame.new()
	made.quiet = true
	progress.on_disk = false
	made.progress = progress
	add_child(made)
	return made


# ---------------------------------------------------------------- denge

func _balance(seed_number: int, limit: int) -> void:
	_override()
	seed(seed_number)
	_random.seed = seed_number
	game = _new_game(TdProgress.new())
	var p := game.progress
	var started := Time.get_ticks_msec()
	var minutes := 0.0
	var tries := 0
	var story := []
	var detail := "ayrinti" in OS.get_cmdline_user_args()
	print("tur diyar dalga  sure  hurda      kart  hasar  dk")
	for turn in limit:
		game.select_board(p.last_board())
		if p.cleared >= 5:
			break
		tries += 1
		var before := p.scrap
		var board := p.board
		_play()
		minutes += game.time / 60.0
		var gained := p.scrap - before
		var levels := _shop()
		print("%3d  %d    %2d%s  %4d  %-9s  +%-3d  x%-7.1f %.1f   kule %d kat, %d birleşme, %d çöküş, şarj %s, %d fiş, %d kök" % [turn + 1, board + 1, game.run.wave, "*" if game.run.won else " ", int(game.time),
			TdProgress.short(gained), levels, p.mult("hasar"), minutes, game.run.height, game.run.merges, _fell, TdProgress.short(game.run.peak), game.run.get("fis", 0), game.run.get("kok", 0)])
		if game.run.won or detail:
			var share := []
			for key: String in game.run:
				if key in ["imlec", "disket", "devril", "atik", "cokme", "sigorta", "iade", "barikat", "tepki", "varil"] or TdProgress.floor_of(key) != null:
					share.append([key, game.run[key]])
			share.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
			var sum: float = share.reduce(func(total: float, item: Array) -> float: return total + item[1], 0.0)
			print("      hasar payı: ", ", ".join(share.map(func(item: Array) -> String: return "%s %%%d" % [item[0], roundi(100.0 * item[1] / maxf(1.0, sum))])), "   ısı %d°" % game.degrees())
			print("      kule: ", " > ".join(game.floors.map(func(floor_: TdFloor) -> String: return floor_.data.id + str(floor_.level))))
		if game.run.won:
			story.append("%d. diyar %d turda (%.0f. dk)" % [board + 1, tries, minutes])
			tries = 0
		if detail:
			print("      dalga başları ", _stamps, " İADE ", game.run.returns, " en iyi x", game.run.streak, " barikat ", game.run.walls, " tepkime ", game.run.reacts, " kaynaşma ", game.run.fusions)
		game.return_to_hub()
		if Time.get_ticks_msec() - started > 100000:
			print("SÜRE DOLDU")
			break
	print("ÖZET ", ", ".join(story))
	print("SONUÇ tohum %d: %d diyar, %d tur, %.1f dk oyun süresi, %d kart seviyesi" % [seed_number, p.cleared, p.runs, minutes, p.levels.values().reduce(func(a: int, b: int) -> int: return a + b, 0)])


func _order(at: int, purse: float) -> void:
	_override()
	for mode in 2:
		_scatter = mode == 1
		var line := ""
		var sum := 0.0
		for i in 8:
			seed(i + 1)
			_random.seed = 7
			var p := TdProgress.new()
			p.cleared = at
			p.scrap = purse
			game = _new_game(p)
			_shop()
			_random.seed = i + 1
			game.select_board(at)
			_play()
			var far: float = game.run.wave + (0.0 if game.run.won else _boss_hurt)
			sum += far
			line += " %.1f%s" % [far, "*" if game.run.won else ""]
			game.free()
		print("%s sıra: ortalama dalga %.1f  |%s" % ["rastgele" if _scatter else "iyi     ", sum / 8.0, line])


# Olay başına sonuç dağılımı. Ödül, bir dalganın bitiş ödülünün katıdır.
func _odds(tries: int) -> void:
	game = _new_game(TdProgress.new())
	game.progress.cleared = 5
	# Yedi katlık kule tavana sığsın; sığmazsa taşınan kat aşağı atılır ve ölçüm yanılır.
	for card: UpgradeData in TdProgress.pool("cards"):
		if card.effect_type == "kat":
			game.progress.levels[card.id] = card.max_level
	game.progress.recount()
	print("olay         harika idare olmadı   ödül  çöken")
	for item: TdEventData in TdProgress.pool("events"):
		var grades := [0, 0, 0]
		var sum := 0.0
		var fell := 0
		for i in tries:
			seed(i + 1)
			_random.seed = i + 1
			game.select_board(maxi(0, item.board))
			game.start_run()
			game._auto_wait = INF
			game.drop_hand()
			for id: String in ["token", "fan", "cayci", "stajyer", "bot", "yazici"]:
				game.insert(game.floors.size(), TdProgress.floor_of(id), 2)
			for k in 60:
				game._tick_floors(0.05)
			game.heat_max = 1.0e9
			game.wave = 4
			game.wait_left = INF
			var tall := game.floors.size()
			game.start_event(item.id)
			var event := game.event
			var think := 0.0
			while game.event == event:
				game.tick(0.05)
				game.wait_left = INF
				if _random.randf() < 0.05 and game.enemies.size() < 9:
					game.add_enemy(TdProgress.enemy("parmak"), -1 if _random.randf() < 0.5 else 1).max_hp *= 3.0
				think -= 0.05
				if think <= 0.0 and event.is_live():
					think = THINK
					event.robot(_random)
			grades[event.grade] += 1
			sum += event.scrap / game.event_pay(1.0) if event.scrap > 0.0 else 0.0
			fell += maxi(0, tall - game.floors.size())
			game.give_up()
			game.return_to_hub()
		print("%-12s %%%-5d %%%-5d %%%-6d  %.2f   %d" % [item.id, 100 * grades[2] / tries, 100 * grades[1] / tries, 100 * grades[0] / tries, sum / tries, fell])


func _override() -> void:
	for word in OS.get_cmdline_user_args():
		var values := word.get_slice("=", 1).split_floats(",")
		if values.size() != 5:
			continue
		for i in 5:
			var board: TdBoardData = TdProgress.pool("boards")[i]
			match word.get_slice("=", 0):
				"hp":
					board.hp_scale = values[i]
				"artis":
					board.growth = values[i]
				"hurda":
					board.scrap_scale = values[i]
				"fiyat":
					for card: UpgradeData in TdProgress.pool("cards"):
						if card.min_prestige == i and card.currency_type == "byte":
							card.base_cost *= values[i]


func _play() -> void:
	game.start_run()
	_stamps.clear()
	_boss_hurt = 0.0
	_fell = 0
	# Katları denetimin oyuncusu dizer; TdGame'inki kapalı kalsın.
	game._auto_wait = INF
	var think := 0.0
	var early := _random.randf_range(2.0, 5.0)
	var tall := game.floors.size()
	while game.phase == TdGame.Phase.PLAY and game.time < 900.0:
		game.tick(STEP)
		if game.phase != TdGame.Phase.PLAY:
			return
		_fell += maxi(0, tall - game.floors.size())
		if game.boss != null:
			_boss_hurt = 1.0 - game.boss.hp / game.boss.max_hp
		if _stamps.size() <= game.wave and game.wait_left <= 0.0:
			_stamps.append(int(game.time))
		if not game.enemies.is_empty() and _random.randf() < CLICKS * 0.35:
			game.send_prompt()
		think -= STEP
		if think <= 0.0:
			think = THINK
			_act(early)
			if game.event != null and game.event.is_live():
				game.event.robot(_random)
		tall = game.floors.size()
	if game.phase == TdGame.Phase.PLAY:
		_failed += 1
		print("      TAKILDI, dalga ", game.wave + 1, ": ", game.enemies.map(func(foe: TdEnemy) -> String: return "%s can %%%d" % [foe.data.id, roundi(100 * foe.hp / foe.max_hp)]))
		game.give_up()


func _act(early: float) -> void:
	game.loop.robot()
	# Uçan atışı gören oyuncu çoğunu düşürür.
	if not game.threats.shots.is_empty() and _random.randf() < 0.45:
		game.threats.click(game.threats.shots[0].point)
	if _use_return and game.rebound.ready():
		var left := game.rebound.crowd(-1)
		var right := game.rebound.crowd(1)
		if maxi(left, right) >= 3 or (game._queue.is_empty() and left + right > 0):
			game.rebound.fire(1 if right > left else -1)
	if not game.cards.is_empty() and _random.randf() < 0.7:
		game.close_card(game.cards[0].at)
	for floor_ in game.floors:
		if floor_.asleep > 0.0 and _random.randf() < 0.5:
			game.wake(floor_)
	if game.topple < 0.0 and _random.randf() < 0.7:
		if _scatter:
			_random_pick()
		else:
			TdChain.autopilot(game)
	var close := game.enemies.filter(func(foe: TdEnemy) -> bool: return absf(foe.position.x - TdGame.CENTER) < 170.0)
	if close.size() > 6 or game.boss != null:
		if _random.randf() < 0.3:
			game.overclock()
		if close.size() > 3:
			var right := close.filter(func(foe: TdEnemy) -> bool: return foe.side > 0).size()
			game.topple_tower(1 if right * 2 > close.size() else -1)
	if game.wave > 0 and is_finite(game.wait_left) and game.wait_left > 0.0 and game.wait_left < TdGame.WAVE_WAIT - early * 0.5 and game.offers.is_empty() and game.heat < game.heat_max * 0.3:
		game.call_early()


# Sıraya bakmayan oyuncu: en güçlü katı alır ama rastgele yere yapıştırır.
func _random_pick() -> void:
	if game.hand.is_empty() and not game.offers.is_empty():
		game.take_offer(_random.randi_range(0, game.offers.size() - 1))
	if not game.hand.is_empty():
		for at in game.floors.size() + 1:
			if game.partner(at, game.hand.data.id, game.hand.level) >= 0:
				game.place(at)
				return
		game.place(_random.randi_range(0, game.floors.size()))


# Ağaçtan alışveriş: ucuz ve işe yarayan önce.
func _shop() -> int:
	const LOVE := {"hasar": 2.0, "hurda": 1.7, "kule": 1.4, "hiz": 1.6, "tirman": 1.7, "kat": 2.6, "baslangic": 2.0, "imlec": 0.9, "kule_can": 1.4, "boss": 1.2, "cevap": 1.0, "vinc_secenek": 2.0, "mesai": 1.2, "devril": 1.6, "oc": 1.4, "bodrum": 1.6, "dongu": 1.6}
	var p := game.progress
	var bought := 0
	while true:
		var pick: UpgradeData = null
		var best := 0.0
		for data: UpgradeData in TdProgress.pool("cards"):
			# "sade": iki yeni kart hiç alınmaz, etkileri böyle ölçülür.
			if p.can_buy(data) and not (data.id in ["bodrum", "kablo"] and "sade" in OS.get_cmdline_user_args()):
				var love: float = LOVE.get(data.effect_type, 0.8) * _random.randf_range(0.7, 1.3)
				if data.effect_type.begins_with("hasar_"):
					love = 0.9
				var score := love / p.cost(data)
				if data.currency_type == "core":
					score = 1000.0
				if score > best:
					best = score
					pick = data
		if pick == null:
			return bought
		p.buy(pick)
		bought += 1
	return bought


# ---------------------------------------------------------------- kurallar

func _check(ok: bool, what: String) -> void:
	print("  ", "tamam " if ok else "HATA  ", what)
	if not ok:
		_failed += 1


func _put(id: String, at: int, level := 1) -> void:
	game.hand = {"data": TdProgress.floor_of(id), "level": level}
	game.place(at)


func _names() -> String:
	return " ".join(game.floors.map(func(floor_: TdFloor) -> String: return floor_.data.id + str(floor_.level)))


# Bir prompt'u hemen sonuna kadar yürütür.
func _pulse() -> void:
	game.launch(1.0, false)
	for i in 80:
		game._tick_pulses(0.05)


func _test() -> void:
	print("World 2 kural denetimi")
	var cards := TdProgress.pool("cards")
	_check(cards.size() == 109 and TdProgress.pool("boards").size() == 5 and TdProgress.pool("floors").size() == 53, "veri: 109 kart, 5 diyar, 53 kat (%d, %d)" % [cards.size(), TdProgress.pool("floors").size()])
	for item: Resource in TdProgress.pool("floors") + TdProgress.pool("enemies"):
		if not ResourceLoader.exists("res://assets/sprites/cast/%s.png" % item.sheet) or not CastArt.GRID.has(item.sheet):
			_check(false, "çizim yok, oyun çöker: " + item.sheet)
	var used := {}
	for data: UpgradeData in cards:
		used[data.effect_type] = true
		if data.effect_type != "kule" and not ResourceLoader.exists("res://assets/sprites/upgrades/w2_%s.png" % data.id):
			_check(false, "simge " + data.id)
	var source := ""
	for file in ["td_game", "td_floor", "td_enemy", "td_progress", "td_hud_ui"]:
		source += FileAccess.get_file_as_string("res://scripts/td/%s.gd" % file)
	var idle := []
	for effect: String in used:
		var part := effect.get_slice("_", 0) + "_"
		var by_floor := part in ["hasar_", "tekrar_"] and source.contains("\"%s\" + " % part)
		if not source.contains("\"%s\"" % effect) and not by_floor:
			idle.append(effect)
	# Tek seviyelik anahtar kartlar kimliğiyle sorulur.
	for data: UpgradeData in cards:
		if data.effect_type in idle and source.contains("has(\"%s\")" % data.id):
			idle.erase(data.effect_type)
	idle.erase("kule")
	_check(idle.is_empty(), "her kartın etkisi kodda karşılık buluyor %s" % [idle])

	var p := TdProgress.new()
	var scrap_before := 0.0
	game = _new_game(p)
	game.start_run()
	game._auto_wait = INF
	_check(game.phase == TdGame.Phase.PLAY and _names() == "dayi1", "tur bir Dayı ile başlar")
	_check(game.offers.size() == 3 and not is_finite(game.wait_left), "vinç üç kat getirir, dalga ilk katı bekler")
	for i in 100:
		game.tick(STEP)
	_check(game.wave == 0 and game.enemies.is_empty(), "kat yapıştırılmadan dalga başlamaz")
	game.take_offer(1)
	_check(not game.hand.is_empty() and game.offers.is_empty(), "biri alınınca ötekiler geri çekilir")
	game.drop_hand()
	_put("fan", 1)
	_check(_names() == "dayi1 fan1", "kat istenen sıraya yapışır")
	_put("fan", 1)
	_check(_names() == "dayi1 fan2", "aynı iki kat birleşir")
	_put("dayi", 2)
	game.lift_floor(1)
	_check(_names() == "dayi2" and game.hand.level == 2, "aradaki sökülünce ikizler birleşir, sökülen elde kalır")
	game.place(1)
	for i in 6:
		_put(["fan", "token", "halu", "parmak", "kutuk", "yalaka"][i], game.floors.size())
	_check(game.floors.size() == game.roof(), "kule %d katı geçmez, fazlası en üsttekinin yerine geçer: %s" % [game.roof(), _names()])

	# Zincir: sıranın anlamı var.
	var plain := func(ids: Array) -> float:
		return TdChain.power_of(game, ids.map(func(id: String) -> Array: return [TdProgress.floor_of(id), 1]))
	_check(plain.call(["cayci", "dayi"]) > plain.call(["dayi", "cayci"]), "Çaycı altta daha iyi")
	_check(plain.call(["parmak", "yazici"]) > plain.call(["yazici", "parmak"]), "Altı Parmak vuranın altında daha iyi")
	_check(plain.call(["dayi", "parmak", "yalaka", "yazici"]) > plain.call(["parmak", "yalaka", "dayi", "yazici"]), "övgü ve tekrar, en ağır vuranın altında daha iyi")
	# Denk katlar.
	for floor_ in game.floors:
		floor_.queue_free()
	game.floors.clear()
	p.combos.clear()
	game.insert(0, TdProgress.floor_of("dayi"), 1)
	scrap_before = p.scrap
	_put("fan", 1)
	_check(game.combo_at(1) != null and p.combos == ["dayi+fan"] and p.scrap > scrap_before, "Dayı üstüne Fan denk düşer, ilk bulan Hurda alır")
	scrap_before = p.scrap
	game._find_combos()
	_check(p.scrap == scrap_before, "aynı ikili ikinci kez ödül vermez")
	_check(TdProgress.combo("fan", "dayi") == null, "ters sıra denk düşmez")
	game.return_to_hub()
	game.start_run()
	game._auto_wait = INF
	game.drop_hand()
	var dummy := game.add_enemy(TdProgress.enemy("ana_model"), 1, Vector2(420, 260))
	dummy.errand = true
	for chain: Array in [["dayi"], ["token", "dayi"], ["dayi", "parmak", "dayi"], ["yalaka", "dayi"], ["dayi", "halu"], ["yazici", "parmak", "yazici"], ["cayci", "stajyer"]]:
		for floor_ in game.floors:
			floor_.queue_free()
		game.floors.clear()
		for id: String in chain:
			game.insert(game.floors.size(), TdProgress.floor_of(id), 1)
		dummy.max_hp = 1.0e9
		dummy.hp = 1.0e9
		seed(3)
		for i in 6:
			_pulse()
			for k in 40:
				for shot in game.shots:
					shot.tick(0.05, game)
				game.shots = game.shots.filter(func(shot: TdShot) -> bool: return shot.alive)
		var dealt := (1.0e9 - dummy.hp) / 6.0
		var hoped := TdChain.power_of(game, TdChain.list_of(game))
		_check(dealt > hoped * 0.45 and dealt < hoped * 2.2, "hesap ile gerçek yakın: %s  (%.0f / %.0f)" % ["+".join(chain), dealt, hoped])
	dummy.alive = false
	game._sweep()

	# Kemirme ve çöküş.
	for floor_ in game.floors:
		floor_.queue_free()
	game.floors.clear()
	for id: String in ["dayi", "fan", "dayi"]:
		game.insert(game.floors.size(), TdProgress.floor_of(id), 1)
	for i in 60:
		game._tick_floors(0.05)
	var foe := game.add_enemy(TdProgress.enemy("parmak"), -1, Vector2(290, 286))
	game.floors[1].hp = 0.1
	foe.position.y = TdGame.GROUND - game.floors[1].lift - 8.0
	game.bite(foe)
	_check(_names() == "dayi2", "yıkılan katın üstü düşer, ikizler birleşir: " + _names())
	foe.position = Vector2(290, 100)
	var before := game.heat
	game.bite(foe)
	_check(game.heat > before, "kuleden yüksekteki slop Disket'i ısırır")
	foe.stun(1.0)
	foe.tick(1.0, game)
	foe.stun(1.0)
	_check(foe.stun_left <= 0.0, "sersemlik üst üste binmez")
	var scrap := p.scrap
	game.hit(foe, 9999.0)
	_check(p.scrap > scrap and game.mesai > 0.0, "silinen slop Hurda ve mesai bırakır")
	game.mesai = game.mesai_need
	var picks := game.picks
	game._work(1.0)
	_check(game.picks == picks + 1, "mesai dolunca vinç bir kat daha getirir")

	# Yakalama.
	game.return_to_hub()
	game.start_run()
	game._auto_wait = INF
	game.bodies.append({"data": TdProgress.floor_of("parmak"), "at": Vector2(200, 290), "fall": 0.0, "left": 5.0, "age": 1.0})
	game.catch_body(game.bodies[0])
	_check(game.hand.data.id == "parmak" and game.run.caught == 1, "bayılan slop ele alınır")
	game.place(1)
	_check(_names() == "dayi1 parmak1", "yakalanan slop kat olur")

	# Kaybetme: çok zayıf kule.
	game.wave = 7
	scrap = p.scrap
	for i in 20000:
		if game.phase != TdGame.Phase.PLAY:
			break
		game.tick(STEP)
	_check(game.phase == TdGame.Phase.LOST and game.degrees() == 100, "zayıf kule mavi ekran verir")
	_check(p.runs == 1 and p.cleared == 0, "kaybedince tur sayılır, diyar açılmaz")
	game.return_to_hub()

	_events(p)
	_cellar_and_loop()

	# Boss numaraları: kat kaybolmaz, sıra geri gelir.
	game.start_run()
	game._auto_wait = INF
	game.drop_hand()
	for id: String in ["fan", "token", "kutuk"]:
		_put(id, game.floors.size())
	game.wait_left = INF
	var order := _names()
	var chief := game.add_enemy(TdProgress.enemy("makarna"), 1, Vector2(560, 260))
	game.boss = chief
	game.boss_cast(chief, "yut")
	_check(game.floors.size() == 3 and not game.eaten.is_empty(), "boss kat yutar")
	game.eaten.need = 0.0
	game._tick_tricks(0.05)
	_check(_names() == order and game.eaten.is_empty(), "canı yanınca katı yerine tükürür")
	game.boss_cast(chief, "yut")
	game.hit(chief, 1.0e12)
	_check(_names() == order and game.boss == null, "boss ölünce yutulan kat döner")
	chief = game.add_enemy(TdProgress.enemy("kup"), 1, Vector2(560, 260))
	game.boss = chief
	game.boss_cast(chief, "ters")
	_check(game.floors[0].data.id == "kutuk", "kule ters döner")
	game._tick_tricks(8.0)
	_check(_names() == order, "kule kendiliğinden düzelir")
	var fan := game.add_enemy(TdProgress.enemy("parmak"), 1, Vector2(600, 260))
	game.boss_cast(chief, "yayin")
	_check(fan.shield == 3 and chief.shield == 0, "canlı yayın yanındakilere kalkan verir")
	game.boss_cast(chief, "cokus")
	_check(game.event != null and game.event.data.id == "kesinti" and game.event.is_live() and game.event.left <= 6.0, "sunucu çöküşü kısa elektrik kesintisidir")
	game.give_up()
	game.return_to_hub()

	# Bütün huylar ve Boss'lar: bütün kartlar.
	p.cleared = 5
	for data: UpgradeData in cards:
		p.levels[data.id] = data.max_level
	p.recount()
	game.select_board(4)
	game.start_run()
	_check(game.shop().size() == 21, "18 kat ve turun üç elementi vince gelir (%d)" % game.shop().size())
	game.return_to_hub()
	_check(game.roof() == TdGame.MAX_ROOF, "bütün kartlarla kule %d kat (tavan %d)" % [game.roof(), TdGame.MAX_ROOF])
	for board in 6:
		p.cleared = maxi(p.cleared, 5)
		game.select_board(board)
		game.start_run()
		game._auto_wait = 0.0
		var most := 0
		var steps := 0
		while game.phase == TdGame.Phase.PLAY and steps < 40000 and game.wave < 12:
			steps += 1
			game.tick(STEP)
			most = maxi(most, game.enemies.size())
			if steps % 40 == 0:
				game.overclock()
				game.topple_tower(1 if steps % 80 == 0 else -1)
		if board < 5:
			_check(game.phase == TdGame.Phase.WON, "%d. diyar bütün kartlarla temizlenir (dalga %d, en kalabalık %d, ısı %d°, kule %s)" % [board + 1, game.wave, most, game.degrees(), _names()])
		else:
			_check(game.wave >= 12 or game.phase == TdGame.Phase.LOST, "fazla mesai 10. dalgadan sonra sürer (dalga %d)" % game.wave)
			game.give_up()
		game.return_to_hub()
	var again := TdProgress.new()
	again.restore(JSON.parse_string(JSON.stringify({"scrap": 12.5, "chips": 3, "cleared": 2, "levels": {"tornavida": 99, "hava": 1, "olmayan": 4}, "layouts": {"0": [[1, "dayi"]]}, "met": ["parmak"], "combos": ["dayi+fan", "fan+dayi", 4], "events": ["kum", "yok", 3, "kum", "goz"]})))
	_check(again.combos == ["dayi+fan"], "bulunan ikililer kayıttan gelir, bozuk olan atlanır")
	_check(again.events == ["kum", "goz"], "görülen olaylar kayıttan gelir, bozuk olan atlanır")
	_check(again.level_of("tornavida") == 10 and not again.levels.has("olmayan") and not again.levels.has("hava") and again.cleared == 2, "eski kayıt okunur, bozuk ve kalkmış kartlar atlanır")
	_raid_rules()


func _raid_rules() -> void:
	var p := TdProgress.new()
	game = _new_game(p)
	game.start_run()
	game._auto_wait = INF
	var ids := game.offers.map(func(o: Dictionary) -> String: return o.data.id)
	_check(ids == TdDraft.OPENING, "ilk vinç alan, güç ve hız sunar")
	game.call_early()
	_check(not is_finite(game.wait_left) and game._queue.is_empty(), "ilk kez kat seçmeden erken çağrı yapılamaz")
	var wave_ok := true
	var draws_ok := true
	var titles := {}
	for n in 10:
		p.runs = n
		for w in TdGame.WAVES:
			var plan := TdRaid.plan(game, w)
			var last := 0
			if w == 0:
				titles[TdRaid.title(game, w)] = true
			for entry in plan:
				wave_ok = wave_ok and entry.data != null and entry.wait > 0.0 and absi(entry.side) == 1
				if w == 9:
					wave_ok = wave_ok and last != entry.side
				last = entry.side
			wave_ok = wave_ok and not plan.is_empty() and plan == TdRaid.plan(game, w)
		for w in 3:
			game.wave = w
			game._roll()
			var seen := []
			for item in game.offers:
				draws_ok = draws_ok and item.data in game.shop() and item.data not in seen
				seen.append(item.data)
	_check(titles.size() == 3 and wave_ok, "10 tur ve 100 dalgada plan tutarlı, üç açılış, Boss sırası sabit")
	_check(draws_ok, "30 vinç elinde kilitli kat ve çift kanca yok")
	game.return_to_hub()
	p.runs = 0
	game.start_run()
	game._auto_wait = INF
	game.take_offer(0)
	_check(not game.barricade.place(-1), "ilk kat yere kurulmaz")
	game.place(1)
	game.call_early()
	var plan := game.forecast()
	game._spawn(0.21)
	_check(plan.size() == game._queue.size() + 1 and game.enemies[0].data == plan[0].data and game.enemies[0].side == plan[0].side, "ilk düşman tabeladan gelir, önizleme kuyruğu eksilmez")
	var r := game.rebound
	var first := game.enemies[0]
	first.position = Vector2(202, 280)
	var second := game.add_enemy(TdProgress.enemy("parmak"), -1, Vector2(165, 280))
	var other := game.add_enemy(TdProgress.enemy("parmak"), 1, Vector2(450, 280))
	var fly := game.add_enemy(TdProgress.enemy("timsah"), -1, Vector2(172, 160))
	_check(r.fire(-1) and not r.fire(1) and first.mode == TdEnemy.Mode.ROLL, "iki yön tek İADE hakkını paylaşır")
	r.tick(0.15)
	_check(second.hp < second.max_hp and other.hp == other.max_hp and fly.hp == fly.max_hp and game.run.streak == 2, "İADE sadece kendi kanadındaki kara sloplarına değer")
	game.hit(first, first.max_hp * 10)
	game._sweep()
	r.tick(1.0)
	_check(r.side == 0 and not r.ready(), "öndeki silinince darbe biter, şarj harcanmıştır")
	for source: Array in [[true, false, 0], [false, true, 0], [false, false, 1]]:
		r.feed({"hand": source[0], "child": source[1], "lap": source[2], "charge": 20.0})
	_check(r.loaded == 0, "elle gönderilen, kargo ve kablo cevapları yayı doldurmaz")
	for i in TdRebound.LOAD:
		r.tick(1.5)
		r.feed({"hand": false, "child": false, "lap": 0, "charge": 20.0})
	_check(r.ready(), "dört ayrı otomatik cevap yayı kurar")
	var big := game.add_enemy(TdProgress.enemy("makarna"), 1, Vector2(390, 270))
	game._boss_arrives(big)
	big._casting = 0.7
	r.fire(1)
	_check(big._casting == 0 and big.mode == TdEnemy.Mode.WALK and game.run.blocks == 1, "zamanında İADE Boss hamlesini keser, Boss savrulmaz")
	big._casting = 0.8
	_check(big.counter_window() == 0, "sonraki Boss saldırısı korunur")
	var b := game.barricade
	game.hand = {"data": TdProgress.floor_of("token"), "level": 1}
	_check(b.place(1) and game.hand.is_empty() and b.walls[1].hp == 8, "destek katı kalın barikat olur")
	game.hand = {"data": TdProgress.floor_of("dayi"), "level": 2}
	_check(not b.place(-1) and not game.hand.is_empty(), "aynı dalgada ikinci barikat kurulamaz, eldeki kat kalır")
	other.position.x = 466
	_check(b.stops(other, 0.5) and b.walls[1].hp == 7, "barikat ısırık yiyip yolu kapatır")
	big.position.x = 466
	_check(not b.stops(big, 0.1) and not b.walls.has(1), "Boss barikatı ezer")
	game.wave += 1
	_check(b.place(-1) and b.walls[-1].kind == TdBarricade.Kind.VOLLEY, "sonraki dalgada tekli barikat kurulur")
	var n_shots := game.shots.size()
	b.reply(12)
	_check(game.shots.size() == n_shots + 1, "tekli barikat kendi önüne atış yapar")
	game.wave += 1
	game.hand = {"data": TdProgress.floor_of("fan"), "level": 1}
	b.place(1)
	var before := other.hp
	b.reply(12)
	_check(other.hp < before and other.stun_left > 0, "alan barikatı grubu sersemletir")
	game.give_up()
	game.return_to_hub()
	game.start_run()
	_check(game.run.returns == 0 and game.barricade.walls.is_empty() and game.barricade.built_at == -1 and r.loaded == TdRebound.LOAD and r.side == 0, "yeni tura önceki İADE ve barikatlar taşınmaz")
	game._auto_wait = INF
	var one_side := true
	for i in 12:
		var foe := game.add_enemy(TdProgress.enemy("parmak"), -1)
		game.join_pile(foe)
	game._arrange_piles()
	for foe in game.enemies:
		one_side = one_side and foe.perch.x < TdGame.CENTER - 24.0
	_check(one_side, "kısa kulede 12 kişilik yığın öbür yana taşmaz")
	game.queue_free()


# KAÇAK BODRUM ve SONSUZ DÖNGÜ kuralları, kendi ilerlemesiyle.
func _cellar_and_loop() -> void:
	var main := game
	var p := TdProgress.new()
	game = _new_game(p)
	var build := func(ids: Array) -> void:
		for floor_ in game.floors:
			floor_.queue_free()
		game.floors.clear()
		for id: String in ids:
			game.insert(game.floors.size(), TdProgress.floor_of(id), 1)
		for i in 60:
			game._tick_floors(0.05)
		game.pulses.clear()
	game.start_run()
	game._auto_wait = INF
	game.drop_hand()
	build.call(["cayci", "fan", "dayi", "token", "stajyer"])
	game.floors[0].waves = 5
	game._break_floor(0)
	_check(game.cellar.roots.is_empty() and not game.loop.plug(game.floors[0], game.floors[1]), "kartsız bodrum da kablo da yok")
	p.levels = {"bodrum": 1, "kablo": 1}
	p.recount()
	build.call(["cayci", "fan", "dayi", "token", "stajyer"])
	game._break_floor(0)
	_check(game.cellar.roots.is_empty(), "yeni kat bodruma inmez")
	build.call(["cayci", "fan", "dayi", "token", "stajyer"])
	var before := TdChain.power_of(game, TdChain.list_of(game).slice(1))
	game.floors[0].waves = 2
	game._break_floor(0)
	_check(game.cellar.roots.size() == 1 and TdChain.power_of(game, TdChain.list_of(game)) > before * 1.1, "eski kat bodruma iner, prompt oradan büyüyerek girer")
	var track := []
	TdChain.power_of(game, TdChain.list_of(game), track)
	game.launch(1.0, false)
	_check(is_equal_approx(game.pulses[-1].charge, track[0]), "bodrum hesabı oyunla aynı (%.2f / %.2f)" % [game.pulses[-1].charge, track[0]])
	game.floors[0].waves = 2
	game._break_floor(0)
	_check(game.cellar.roots.size() == 2 and game.floors.size() == 3, "ikinci kök")
	game.floors[0].waves = 2
	game._break_floor(0)
	_check(game.cellar.roots.is_empty() and game.floors.size() == 5 and game.floors[0].hp < game.floors[0].max_hp * 0.5, "iki kata inince TERS KULE: kökler yukarı çıkar (%s)" % _names())
	for i in 3:
		game.floors[0].waves = 2
		game._break_floor(0)
	_check(game.floors.size() == 2 and game.cellar.roots.size() == 3, "ters kule turda bir kez")
	game.give_up()
	game.return_to_hub()
	_check(game.cellar.roots.is_empty(), "tur bitince bodrum boşalır")

	# Kablo: tur sayısı, ısı, fiş, sigorta.
	for mode in 3:
		game.start_run()
		game._auto_wait = INF
		game.drop_hand()
		game.wait_left = INF
		build.call(["dayi", "cayci", "fan", "stajyer"])
		var foe := game.add_enemy(TdProgress.enemy("ana_model"), 1, Vector2(360, 260))
		foe.max_hp = 1.0e9
		foe.hp = 1.0e9
		foe.errand = true
		_check(game.loop.plug(game.floors[0], game.floors[3]), "kablo takılır")
		game.launch(1.0, false)
		var pulse := game.pulses[-1]
		var steps := 0
		while steps < 4000 and pulse.alive and pulse.lap < (4 if mode == 0 else 99):
			steps += 1
			game._tick_pulses(0.02)
			game.loop.tick(0.02)
			if mode == 2 and pulse.lap == 2 and game.floors.size() == 4:
				game._remove(game.floors[3])
		if mode == 0:
			var plain := game.base_charge()
			_check(game.loop.busy() and is_equal_approx(game.heat, game.heat_max * 0.14), "dört tur %%14 ısıtır (%.3f)" % (game.heat / game.heat_max))
			game.loop.pull()
			_check(is_zero_approx(game.heat), "zamanında çekilen fiş ısısını geri verir")
			_check(not pulse.alive and not game.loop.on and game.loop.rest > 0.0 and game.shots.size() > 0 and pulse.charge > plain * 2.0, "fiş çekilince birikmiş şarj tek CEVAP olur")
			_check(not game.loop.plug(game.floors[0], game.floors[3]), "kablo dinlenirken takılmaz")
		elif mode == 1:
			_check(pulse.lap == TdLoop.LAPS and game.floors[0].mute > 0.0 and game.floors[3].mute > 0.0 and foe.hp < foe.max_hp and game.phase == TdGame.Phase.PLAY, "sekizinci turda SİGORTA: iki uç susar, dipteki yanar, tur bitmez")
		else:
			_check(steps < 4000 and not game.loop.busy() and game.floors.size() == 3, "ucu sökülen kablo prompt'u bırakır")
		game.give_up()
		game.return_to_hub()
	game.queue_free()
	game = main


# Her diyar olayı: başlar, etkisi olur, temiz biter; kat yıkmaz, kalıcı silmez, turu tek başına bitirmez.
func _events(p: TdProgress) -> void:
	var pool := TdProgress.pool("events")
	_check(pool.size() == TdEvents.KINDS.size() and pool.all(func(item: TdEventData) -> bool: return TdEvents.KINDS.has(item.id) and TdEvent.SHEETS.has(item.icon)), "%d olayın verisi, sınıfı ve simgesi var" % pool.size())
	for board in 5:
		_check(pool.filter(func(item: TdEventData) -> bool: return item.board == board).size() >= 4, "%d. diyarın en az 4 olayı var" % (board + 1))
	for sheet: String in TdEvent.SHEETS:
		if not ResourceLoader.exists(TdEvent.FOLDER % sheet):
			_check(false, "olay çizimi " + sheet)
	game.select_board(0)
	# 0: hiç dokunmayan, 1: oynayan oyuncu, 2: yarıda biten tur.
	for item: TdEventData in pool:
		var notes := []
		for mode in 3:
			seed(11 + mode)
			_random.seed = 5 + mode
			game.start_run()
			game._auto_wait = INF
			game.drop_hand()
			game.picks = 0
			game.offers.clear()
			for id: String in ["fan", "cayci", "stajyer", "bot"]:
				_put(id, game.floors.size())
			for i in 60:
				game._tick_floors(0.05)
			game.wait_left = INF
			var tower := game.floors.map(func(floor_: TdFloor) -> String: return floor_.data.id + str(floor_.level))
			tower.sort()
			for i in 8:
				var foe := game.add_enemy(TdProgress.enemy("kopekbaligi"), -1 if i % 2 == 0 else 1, Vector2(150 + i * 45 + (60 if i > 3 else 0), 270))
				foe.max_hp = 1.0e7
				foe.hp = foe.max_hp
				foe.stun_left = 99.0
				# Olayın kendi sersemletmesi bu dondurmayı kısaltmasın.
				foe._stun_rest = 99.0
			var started := [_mark(), game.tempo(), game.walk_pace(), p.scrap]
			game.heat = game.heat_max * 0.8
			game.start_event(item.id)
			var event := game.event
			var touched := false
			var steps := 0
			var think := 0.0
			while game.event == event and steps < 800:
				steps += 1
				game.tick(0.05)
				game.wait_left = INF
				touched = touched or (event.is_live() and (_mark() != started[0] or not is_equal_approx(game.tempo(), started[1]) or not is_equal_approx(game.walk_pace(), started[2]) or event.charge(true) != 1.0 or event.holds_prompt()))
				think -= 0.05
				if mode > 0 and think <= 0.0 and event.is_live():
					think = 0.5
					event.robot(_random)
				if mode == 2 and event.is_live() and event.age > 4.0:
					game.give_up()
			if game.phase == TdGame.Phase.PLAY and not game.hand.is_empty():
				game.drop_hand()
			var after := game.floors.map(func(floor_: TdFloor) -> String: return floor_.data.id + str(floor_.level))
			after.sort()
			if mode == 1 and not touched and p.scrap <= started[3]:
				notes.append("etkisi yok")
			if game.event != null or steps >= 800:
				notes.append("bitmiyor")
			if game.lean != 0.0 or (game.phase == TdGame.Phase.PLAY and (game.tempo() != started[1] or game.walk_pace() != started[2])):
				notes.append("iz bırakıyor")
			if after != tower:
				notes.append("kule değişti: %s" % [after])
			if mode < 2 and game.phase != TdGame.Phase.PLAY:
				notes.append("turu bitirdi")
			if mode < 2 and (game.receipt.is_empty() or (game.receipt.words as String).is_empty()):
				notes.append("fiş yok")
			if game.phase == TdGame.Phase.PLAY:
				game.give_up()
			game.return_to_hub()
		_check(notes.is_empty(), "olay: %s%s" % [item.id, "" if notes.is_empty() else "  -> %s" % [notes]])

	# Torba: turda tekrar yok, ilk giriş kendi olayı, arka arkaya turlarda aynısı gelmez, ortak olay turda bir tane.
	p.events.clear()
	var clean := true
	var first := ""
	var last: Array = []
	var repeats := 0
	var seen := {}
	for turn in 12:
		game.start_run()
		game._auto_wait = INF
		for id: String in ["fan", "cayci", "stajyer", "bot"]:
			game.insert(game.floors.size(), TdProgress.floor_of(id), 1)
		for wave: int in TdGame.EVENT_WAVES:
			game.start_event(TdEvents.pick(game))
		var ids: Array = game.run.events.duplicate()
		if turn == 0:
			first = ids[0]
		var guests := ids.filter(func(id: String) -> bool: return TdEvents.about(id).board < 0).size()
		clean = clean and ids.size() == 3 and ids[0] != ids[1] and ids[1] != ids[2] and ids[0] != ids[2] and guests == 1
		clean = clean and ids.all(func(id: String) -> bool: return TdEvents.about(id).board in [-1, 0])
		repeats += ids.filter(func(id: String) -> bool: return id in last).size()
		last = ids
		for id: String in ids:
			seen[id] = true
		game.give_up()
		game.return_to_hub()
	_check(clean and first == "yagmur", "turda 3 ayrı olay, biri ortak; ilk giriş diyarın kendi olayı")
	_check(repeats == 0 and seen.size() == 10, "12 turda art arda tekrar yok (%d), hepsi görülür (%d/10)" % [repeats, seen.size()])
	p.events.clear()


# Olayın değiştirebileceği her şey tek yazıda.
func _mark() -> String:
	var line := "%d %.3f %d %d " % [game.enemies.size(), game.heat, game.bodies.size(), int(game.topple >= 0.0)]
	for floor_ in game.floors:
		line += "%s%.2f%d%d " % [floor_.data.id, floor_.hp, int(floor_.mute > 0.0), int(floor_.bless > 0.0)]
	return line


## Ölen düşman bellekten ancak kare bitince silinir: her adımdan sonra gerçekten bir kare beklenir,
## yoksa "silinmiş nesneye bakan kod" hatası denetimde görünmez.
func _lost_targets() -> void:
	var p := TdProgress.new()
	for data: UpgradeData in TdProgress.pool("cards"):
		p.levels[data.id] = data.max_level
	p.recount()
	p.cleared = 5
	game = _new_game(p)
	game.select_board(2)
	game.start_run()
	for i in 700:
		game.tick(0.05)
		if game.wait_left > 0.0 and is_finite(game.wait_left):
			game.call_early()
		await get_tree().process_frame
	_check(game.run.kills > 25, "hedefi silinen atışlar ve ışınlar çökmez (%d slop)" % game.run.kills)
	game.queue_free()


# Elementler: ısıtma, tepkimeler, kaynaştırma, hedef önceliği, düşman atışları ve kartsız tank denemesi.
func _spell_rules() -> void:
	var p := TdProgress.new()
	game = _new_game(p)
	game.start_run()
	game._auto_wait = INF
	var s := game.spells
	for deck: Array in TdSpells.DECKS:
		var pairs := 0
		for i in 3:
			for j in range(i + 1, 3):
				pairs += int(TdSpells.blend(TdProgress.floor_of(deck[i]), TdProgress.floor_of(deck[j])) != null)
		if pairs < 2:
			_check(false, "üçlüde en az iki kaynaşma: %s (%d)" % [deck, pairs])
	_check(s.deck.size() == 3 and game.shop().all(func(item: TdFloorData) -> bool: return item.ingredients.is_empty()), "turda üç element çıkar, kaynaşma vinçten gelmez")
	game.drop_hand()
	var fresh := func(id: String) -> TdEnemy:
		for foe in game.enemies:
			foe.alive = false
		game._sweep()
		var foe := game.add_enemy(TdProgress.enemy(id), -1, Vector2(200, 270))
		foe.max_hp = 1000.0
		foe.hp = 1000.0
		return foe
	# Tepkimeler: hangi iki element, hangi sonuç; sıra fark etmez.
	for case: Array in [["damacana", "aku", "carpti"], ["damacana", "dondurucu", "dondu"], ["rezistans", "dondurucu", "catladi"], ["damacana", "rezistans", "buhar"], ["asit", "rezistans", "zehir"], ["asit", "aku", "pil"]]:
		for flip in 2:
			var foe: TdEnemy = fresh.call("parmak")
			p.recipes.clear()
			s.touch(foe, case[flip], 10.0)
			s.touch(foe, case[1 - flip], 10.0)
			_check(p.recipes == [case[2]] and foe.hp < 1000.0, "%s + %s = %s" % [case[flip], case[1 - flip], case[2]])
	# Zırh: aynı vuruş çıplak zırha, yanan zırha ve asitli zırha.
	var tank: TdEnemy = fresh.call("termos")
	seed(1)
	game.hit(tank, 60.0, "", false)
	var bare := 1000.0 - tank.hp
	tank.hp = 1000.0
	tank.burning = 1.0
	game.hit(tank, 60.0, "", false)
	var hot := 1000.0 - tank.hp
	tank.hp = 1000.0
	tank.corroded = 1.0
	game.hit(tank, 60.0, "", false)
	_check(bare < hot and hot < 1000.0 - tank.hp and is_equal_approx(1000.0 - tank.hp, 60.0), "termos zırhı: çıplak %.0f < alev %.0f < asit 60" % [bare, hot])
	# Isıtma: elementin üstündeki silah o elementle vurur, destek kat harcamaz.
	var build := func(ids: Array) -> void:
		for floor_ in game.floors:
			floor_.queue_free()
		game.floors.clear()
		for id: String in ids:
			game.insert(game.floors.size(), TdProgress.floor_of(id), 1)
		for i in 80:
			game._tick_floors(0.05)
	build.call(["damacana", "cayci", "dayi"])
	var foe: TdEnemy = fresh.call("parmak")
	game.shots.clear()
	_pulse()
	_check(game.shots.any(func(shot: TdShot) -> bool: return shot.source == "dayi" and shot.element == "damacana") and s.charm.is_empty(), "Damacana, aradaki Çaycı'dan geçip terliği ıslatır")
	foe.soaked = 0.0
	for i in 60:
		for shot in game.shots:
			if shot.alive:
				shot.tick(0.05, game)
	_check(foe.soaked > 0.0, "ıslak terlik slopu ıslatır")
	game._sweep()
	# Kaynaştırma: her tarif, iki sırada da.
	var brewed := true
	for item: TdFloorData in TdProgress.pool("floors"):
		if not item.is_fused() or item.act != TdFloorData.Act.SPELL:
			continue
		for flip in 2:
			build.call([item.ingredients[flip], item.ingredients[1 - flip], "dayi"])
			brewed = s.fuse(0) and _names() == item.id + "1 dayi1" and brewed
			foe = fresh.call("parmak")
			var before := foe.hp
			_pulse()
			brewed = brewed and foe.hp < before
	_check(brewed, "dokuz kaynaşma iki sırada da kurulur ve vurur")
	build.call(["dayi", "fan"])
	_check(not s.fuse(0) and _names() == "dayi1 fan1", "element olmayanlar kaynaşmaz")
	_check(p.recipes.filter(func(id: String) -> bool: return TdProgress.floor_of(id) != null).size() == 9, "dokuz kaynaşma tarif olarak yazılır")
	var back := TdProgress.new()
	back.restore({"recipes": ["kazan", "carpti", "yok", "kazan", 4]})
	_check(back.recipes == ["kazan", "carpti"], "tarifler kayıttan gelir, bozuk olan atlanır")
	# Hedef önceliği.
	var close: TdEnemy = fresh.call("parmak")
	close.position.x = 280
	var mage := game.add_enemy(TdProgress.enemy("buyucu"), -1, Vector2(150, 270))
	var heavy := game.add_enemy(TdProgress.enemy("termos"), 1, Vector2(480, 270))
	game._aiming = 0.0
	var picks := []
	for mode in 3:
		s.aim = mode as TdSpells.Aim
		picks.append(game.targets(1)[0])
	_check(picks == [close, mage, heavy], "öncelik: yakın, büyücü, tank")
	s.aim = TdSpells.Aim.NEAR
	s.aims["dayi"] = TdSpells.Aim.TANK
	_check(game.targets(1, false, "dayi")[0] == heavy and game.targets(1, false, "fan")[0] == close, "tek katın önceliği kuleninkinden ayrıdır")
	mage.alive = false
	game._sweep()
	s.aim = TdSpells.Aim.CASTER
	_check(game.targets(1)[0] == close, "aranan tür yoksa en yakına döner")
	s.aim = TdSpells.Aim.NEAR
	# Düşman atışları.
	build.call(["dayi", "fan"])
	mage = fresh.call("buyucu")
	var t := game.threats
	t.reset()
	game._linger = 0.0
	for i in 20:
		t.tick(0.05)
	_check(t.shots.size() == 1, "büyücü nişan alıp atar")
	_check(t.click(t.shots[0].point) and t.shots.is_empty(), "uçan atış tıklanınca düşer")
	mage.ranged_rest = 0.0
	t._gap = 0.0
	t.tick(0.05)
	s.touch(mage, "aku", 1.0)
	t.tick(0.05)
	_check(mage.charging == 0.0 and t.shots.is_empty(), "elektrik hazırlanan atışı keser")
	mage.shocked = 0.0
	mage.ranged_rest = 0.0
	t._gap = 0.0
	for i in 60:
		t.tick(0.05)
	_check(game.floors[-1].mute > 0.0, "düşürülmeyen büyü üst katı susturur")
	var glass: TdEnemy = fresh.call("ayna")
	t.reset()
	game.hit(glass, 5.0)
	for i in 20:
		t.tick(0.05)
	_check(glass.hp == 1000.0 and t.shots.size() == 1, "ayna vuruşu geri yollar")
	var drum: TdEnemy = fresh.call("varil")
	var beside := game.add_enemy(TdProgress.enemy("parmak"), -1, Vector2(215, 270))
	game.hit(drum, 1.0e6)
	_check(not beside.alive, "varil patlayınca yanındakini götürür")
	game.give_up()
	game.return_to_hub()
	# Kartsız ve evrimsiz kule, iki tank. Aynı boyda düz kule ile element dizilişi kıyaslanır.
	var dealt := []
	for ids: Array in [["token", "dayi", "fan", "dayi", "bot"], ["asit", "dayi", "rezistans", "fan", "dondurucu"]]:
		seed(4)
		game.start_run()
		game._auto_wait = INF
		game.offers.clear()
		game.picks = 0
		build.call(ids)
		for floor_ in game.floors:
			floor_.level = 1
		game.refresh()
		game.wave = 6
		game.wait_left = INF
		for side: int in [-1, 1]:
			game.add_enemy(TdProgress.enemy("termos"), side)
		var full := game.enemies[0].max_hp * 2.0
		var clock := 0.0
		while not game.enemies.is_empty() and clock < 40.0 and game.phase == TdGame.Phase.PLAY:
			clock += 0.05
			game.tick(0.05)
			game.wait_left = INF
			game.heat = 0.0
			for floor_ in game.floors:
				floor_.hp = floor_.max_hp
		var rest := 0.0
		for foe_ in game.enemies:
			rest += foe_.hp
		dealt.append(100.0 * (1.0 - rest / full))
		print("      ", ids, " %.0f sn, %d tepkime" % [clock, game.run.reacts])
		game.give_up()
		game.return_to_hub()
	_check(dealt[1] > dealt[0] * 1.8 and dealt[1] > 55.0, "kartsız Sv.1 kule, iki tank, 40 sn: düz kule canın %%%.0f kadarını, element dizilişi %%%.0f kadarını alır" % dealt)
	game.queue_free()


# Evrimler, özel maddeler, son kaynaşma, kalkan ve tank kurmanın kuralları.
func _evo_rules() -> void:
	var p := TdProgress.new()
	game = _new_game(p)
	game.start_run()
	game._auto_wait = INF
	game.drop_hand()
	var s := game.spells
	var m := game.matter
	var floors_ := TdProgress.pool("floors")
	var plain := floors_.filter(func(item: TdFloorData) -> bool: return not item.is_fused() and item.act != TdFloorData.Act.SPELL)
	var mixes := floors_.filter(func(item: TdFloorData) -> bool: return item.act == TdFloorData.Act.MATTER and not item.is_final())
	var brews := floors_.filter(func(item: TdFloorData) -> bool: return item.is_fused() and not item.is_final())
	_check(plain.size() == 18 and plain.all(func(item: TdFloorData) -> bool: return item.evo_titles.size() == 2 and item.element in TdSpells.BASE), "18 katın ikişer evrimi ve elementi var")
	_check(plain.all(func(item: TdFloorData) -> bool: return mixes.any(func(made: TdFloorData) -> bool: return item.id in made.ingredients)), "her kat en az bir özel maddeye girer (%d madde)" % mixes.size())
	_check(brews.all(func(a: TdFloorData) -> bool: return brews.all(func(b: TdFloorData) -> bool: return TdSpells.blend(a, b) != null and TdSpells.blend(a, b).is_final())), "kaynaşmış her iki kat bir daha kaynaşır (%d x %d)" % [brews.size(), brews.size()])
	var fresh := func(id: String, x := 200.0, hp := 1000.0) -> TdEnemy:
		for foe in game.enemies:
			foe.alive = false
		game._sweep()
		m.reset()
		game.shots.clear()
		game.puddles.clear()
		var foe := game.add_enemy(TdProgress.enemy(id), -1, Vector2(x, 270))
		foe.max_hp = hp
		foe.hp = hp
		return foe
	var build := func(list: Array) -> void:
		for floor_ in game.floors:
			floor_.queue_free()
		game.floors.clear()
		for item: Array in list:
			game.insert(game.floors.size(), TdProgress.floor_of(item[0]), item[1])
		for i in 80:
			game._tick_floors(0.05)
	# Prompt'u ve ondan doğan bütün saldırıları sonuna kadar yürütür.
	var fire := func(times := 1, hand := false) -> void:
		for n in times:
			game.launch(1.0, hand)
			for i in 40:
				game._tick_pulses(0.05)
				m.tick(0.05)
				game._tick_puddles(0.05)
				for shot in game.shots:
					if shot.alive:
						shot.tick(0.05, game)
				game.shots = game.shots.filter(func(shot: TdShot) -> bool: return shot.alive)
	# Evrim: iki Dayı birleşir, adı ve elementi değişir, KATALOG'a yazılır.
	build.call([["dayi", 1]])
	game.insert(1, TdProgress.floor_of("dayi"), 1)
	_check(_names() == "dayi2" and game.floors[0].title() == "Közlü Dayı" and p.evos == ["dayi:2"], "iki Dayı Közlü Dayı olur, evrim yazılır")
	var foe: TdEnemy = fresh.call("parmak")
	fire.call()
	_check(foe.burn_power > 0.0, "Közlü Dayı'nın terliği yakar")
	# Her Sv.2 vuran kat kendi elementiyle, her Sv.2 destek üstündeki silahı ısıtarak vurur.
	var marked := []
	for item: TdFloorData in plain:
		build.call([["dayi", 1], [item.id, 2]] if item.act == TdFloorData.Act.ECHO else ([[item.id, 2], ["fan", 1]] if item.act in TdGame.GANG and item.act != TdFloorData.Act.ECHO else [[item.id, 2]]))
		foe = fresh.call("parmak", 270.0, 1.0e6)
		foe.shocked = 0.0
		for i in 3:
			fire.call()
		var left: float = {"rezistans": foe.burn_power, "damacana": foe.soaked, "aku": foe.shocked, "dondurucu": foe.chilled, "asit": foe.corroded}[item.element]
		if left <= 0.0:
			marked.append(item.id)
	_check(marked.is_empty(), "Sv.2 her kat elementini slopa taşır %s" % [marked])
	# Bumerang: tek prompt'ta aynı slopa iki kez değer.
	build.call([["dayi", 3]])
	foe = fresh.call("parmak", 200.0, 1.0e6)
	var hits := []
	game.launch(1.0, false)
	var last := foe.hp
	for i in 60:
		if game.pulses.size() > 0 and game.pulses[0].at < 0:
			game._tick_pulses(0.05)
		m.tick(0.05)
		if foe.hp < last:
			hits.append(roundi(last - foe.hp))
		last = foe.hp
	game.pulses.clear()
	_check(hits.size() >= 2 and m._flyers.is_empty(), "bumerang terlik giderken de dönerken de vurur %s" % [hits])
	# Her Sv.3 kat ve her kaynaşmış, düz halinden sert vurur; hiçbir saldırı takılı kalmaz.
	var weak := []
	for item: TdFloorData in plain + mixes + floors_.filter(func(made: TdFloorData) -> bool: return made.is_final()):
		var sum := []
		for level in [2, 3]:
			var under := [["token", 1]] if item.act == TdFloorData.Act.ECHO else []
			build.call(under + [[item.id, level]] + ([["dayi", 1]] if item.act == TdFloorData.Act.ECHO else []))
			foe = fresh.call("parmak", 262.0, 1.0e9)
			for i in 5:
				var other := game.add_enemy(TdProgress.enemy("parmak"), -1 if i % 2 == 0 else 1, Vector2([240, 400, 180, 460, 210][i], 270))
				other.max_hp = 1.0e9
				other.hp = 1.0e9
			game.run["disket"] = 0.0
			seed(5)
			fire.call(6)
			var dealt := 0.0
			for each in game.enemies:
				dealt += each.max_hp - each.hp
			sum.append(dealt - float(game.run["disket"]))
			for i in 100:
				m.tick(0.05)
			if not m._flyers.is_empty():
				weak.append(item.id + " takıldı")
		if sum[1] <= sum[0] * 1.15 and item.id not in ["filtre", "yalaka"]:
			weak.append("%s %.0f>%.0f" % [item.id, sum[0], sum[1]])
	_check(weak.is_empty(), "Sv.3 her kat Sv.2'den sert vurur, saldırılar biter %s" % [weak])
	# Kaynaşma: Sv.1'ler kaynaşmaz, Sv.2'ler iki sırada da kaynaşır; sonra ikisi bir daha.
	build.call([["dayi", 1], ["halu", 2]])
	_check(not s.fuse(0) and TdSpells.raw(TdSpells.blend(TdProgress.floor_of("dayi"), TdProgress.floor_of("halu")), 1, 2), "evrilmemiş kat kaynaşmaz")
	var good := true
	for item: TdFloorData in mixes:
		for flip in 2:
			build.call([[item.ingredients[flip], 2], [item.ingredients[1 - flip], 2]])
			good = s.fuse(0) and _names() == item.id + "2" and good
	_check(good, "%d özel madde iki sırada da kurulur" % mixes.size())
	good = true
	for pair: Array in [["karanlik", "kazan"], ["gunes", "ark"], ["recel", "haciz"], ["bobin", "sis"], ["kale", "toplanti"], ["surat", "kutukguzeli"]]:
		build.call([[pair[0], 2], [pair[1], 2]])
		good = s.fuse(0) and game.floors[0].data.is_final() and good
	build.call([["kiyamet", 2], ["karanlik", 2]])
	_check(good and not s.fuse(0) and p.recipes.filter(func(id: String) -> bool: return TdProgress.floor_of(id) != null and TdProgress.floor_of(id).is_final()).size() == 6, "altı son kaynaşmanın altısı da kurulur, üstüne bir daha kaynaşmaz")
	for i in 40:
		game._draw_offer(game.shop())
	# Kalkan: tıklamak kalkan yığmaz, tavanı vardır, zamanla gelir.
	build.call([["filtre", 3], ["dayi", 1], ["fan", 1]])
	game.wait_left = 0.0
	for floor_ in game.floors:
		floor_.shield = 0
		floor_.knit = 0.0
	fire.call(20, true)
	_check(game.floors.all(func(floor_: TdFloor) -> bool: return floor_.shield == 0), "elle prompt kalkan yığmaz")
	for i in 1600:
		game._tick_floors(0.05)
	_check(game.floors.all(func(floor_: TdFloor) -> bool: return floor_.shield == TdMatter.MOST_SHIELD), "kalkan zamanla gelir, katta en çok %d durur" % TdMatter.MOST_SHIELD)
	foe = fresh.call("parmak", 290.0)
	foe.position.y = TdGame.GROUND - 6.0
	game.bite(foe)
	_check(foe.hp < 1000.0 and foe.stun_left > 0.0 and game.floors[0].shield == TdMatter.MOST_SHIELD - 1, "Ayna Selfie: kırılan kalkan ısırığı yansıtır")
	build.call([["kutuk", 2], ["dayi", 1]])
	foe = fresh.call("parmak", 290.0)
	foe.position.y = TdGame.GROUND - game.floors[1].lift - 6.0
	game.bite(foe)
	_check(foe.hp < 1000.0 and foe.burn_power > 0.0, "Köz Kütük komşusunu ısıranı da yakar")
	var back := TdProgress.new()
	back.restore({"evos": ["dayi:3", "dayi:4", "yok:2", "dayi:3", 7], "recipes": ["karanlik", "kiyamet"]})
	_check(back.evos == ["dayi:3"] and back.recipes == ["karanlik", "kiyamet"], "evrimler kayıttan gelir, bozuk olan atlanır")
	game.give_up()
	game.return_to_hub()
	_builds()
	_advised()
	game.queue_free()


# KATALOG'un önerdiği altı kule: katları gerçek, sekiz tankı atlatırlar (FIRTINA 26 küçüğü, ucuz TEPKİME iki tankı).
func _advised() -> void:
	var Talk := preload("res://scripts/td/td_lines.gd")
	var lost := []
	for build: Dictionary in Talk.BUILDS:
		if build.floors.any(func(item: Array) -> bool: return TdProgress.floor_of(item[0]) == null):
			lost.append(build.name)
			continue
		var told := _trial(build.floors, 2 if build.name == "TEPKİME MUTFAĞI" else (26 if build.name == "FIRTINA" else 8), build.name == "FIRTINA")
		print("      %-16s %.0f sn, canın %%%.0f'i, %d kat ayakta" % [build.name, told.clock, told.share * 100.0, told.floors])
		if told.share < 0.999:
			lost.append(build.name)
	_check(lost.is_empty(), "KATALOG'daki kuleler kendi dalgasını atlatır %s" % [lost])
	for sign_: Dictionary in Talk.SIGNS:
		for piece: Variant in sign_.show:
			if piece is Array and TdProgress.floor_of(piece[0]) == null:
				_check(false, "işaret resmi yok: " + sign_.name)


# Kartsız kule, 7. dalga canı, yarısı kütük yarısı termos.
func _trial(list: Array, count: int, small := false) -> Dictionary:
	seed(4)
	game.start_run()
	game._auto_wait = INF
	game.drop_hand()
	game.offers.clear()
	game.picks = 0
	for floor_ in game.floors:
		floor_.queue_free()
	game.floors.clear()
	for item: Array in list:
		game.insert(game.floors.size(), TdProgress.floor_of(item[0]), item[1])
	game.wave = 7
	for i in count:
		game.add_enemy(TdProgress.enemy("parmak" if small else ("kutuk" if i % 2 == 0 else "termos")), -1 if i < count / 2 else 1)
	var sum := 0.0
	for foe in game.enemies:
		sum += foe.max_hp
	var clock := 0.0
	while not game.enemies.is_empty() and clock < 90.0 and game.phase == TdGame.Phase.PLAY:
		clock += 0.05
		game.wait_left = INF
		game.offers.clear()
		game.picks = 0
		game.tick(0.05)
	var rest := 0.0
	for foe in game.enemies:
		rest += foe.hp
	var told := {"clock": clock, "share": 1.0 - rest / sum, "floors": game.floors.size()}
	game.give_up()
	game.return_to_hub()
	return told


# Üç kule, aynı masraf, kart yok, altı tanklı kalabalık: düz kule yetmez; vuran da dayanan da başarır, biri çabuk öteki uzun yoldan.
func _builds() -> void:
	var told := {}
	for case: Array in [["düz", [["token", 2], ["dayi", 2], ["fan", 2], ["bot", 2], ["dayi", 1]]], ["vuran", [["yalaka", 2], ["karanlik", 2], ["fan", 2], ["gunes", 2]]], ["dayanan", [["kutuk", 2], ["surat", 2], ["kale", 2], ["dayi", 2]]]]:
		seed(4)
		game.start_run()
		game._auto_wait = INF
		game.drop_hand()
		game.offers.clear()
		game.picks = 0
		for floor_ in game.floors:
			floor_.queue_free()
		game.floors.clear()
		for item: Array in case[1]:
			game.insert(game.floors.size(), TdProgress.floor_of(item[0]), item[1])
		game.wave = 7
		var clock := 0.0
		for i in 8:
			game.add_enemy(TdProgress.enemy("kutuk" if i % 2 == 0 else "termos"), -1 if i < 4 else 1)
		game.wait_left = INF
		var sum := 0.0
		for foe in game.enemies:
			sum += foe.max_hp
		while not game.enemies.is_empty() and clock < 90.0 and game.phase == TdGame.Phase.PLAY:
			clock += 0.05
			game.tick(0.05)
			game.wait_left = INF
			game.offers.clear()
			game.picks = 0
		var rest := 0.0
		for foe in game.enemies:
			rest += foe.hp
		var life := 0.0
		for floor_ in game.floors:
			life += floor_.hp / floor_.max_hp
		told[case[0]] = [rest <= 0.0 and game.phase == TdGame.Phase.PLAY, clock]
		print("      %-8s %.0f sn, tank canının %%%.0f'i gitti, %d kat ayakta (can %.1f), ısı %d°   %s" % [case[0], clock, 100.0 * (1.0 - rest / sum), game.floors.size(), life, game.degrees(), _names()])
		game.give_up()
		game.return_to_hub()
	_check(told["vuran"][0] and told["dayanan"][0] and told["vuran"][1] < told["dayanan"][1], "sekiz tank: vuran kule de dayanan kule de temizler, vuran daha çabuk")
