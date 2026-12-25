extends Node
## World 2 denetimi. Ekransız:  godot --headless --path . res://tools/td_check.tscn -- [test | denge <tohum> <en çok tur> | sira <diyar> <harcanan Hurda> | olay <deneme>]
## test: kural denetimleri. denge: kendi kendine oynayan bir oyuncu World 2'yi baştan bitirir, her turu bir satır yazar.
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
var _failed := 0
var _stamps := []
## Son turda Boss'un canının ne kadarı gitti.
var _boss_hurt := 0.0
## Kaç kat çöktü.
var _fell := 0


func _ready() -> void:
	var words := OS.get_cmdline_user_args()
	if words.is_empty() or words[0] == "test":
		_test()
		await _lost_targets()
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
				if key in ["imlec", "disket", "devril", "atik", "cokme", "sigorta"] or TdProgress.floor_of(key) != null:
					share.append([key, game.run[key]])
			share.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
			var sum: float = share.reduce(func(total: float, item: Array) -> float: return total + item[1], 0.0)
			print("      hasar payı: ", ", ".join(share.map(func(item: Array) -> String: return "%s %%%d" % [item[0], roundi(100.0 * item[1] / maxf(1.0, sum))])), "   ısı %d°" % game.degrees())
			print("      kule: ", " > ".join(game.floors.map(func(floor_: TdFloor) -> String: return floor_.data.id + str(floor_.level))))
		if game.run.won:
			story.append("%d. diyar %d turda (%.0f. dk)" % [board + 1, tries, minutes])
			tries = 0
		if detail:
			print("      dalga başları ", _stamps)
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
	_check(cards.size() == 109 and TdProgress.pool("boards").size() == 5 and TdProgress.pool("floors").size() == 18, "veri: 109 kart, 5 diyar, 18 kat (%d, %d)" % [cards.size(), TdProgress.pool("floors").size()])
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
	_check(game.shop().size() == 18, "bütün katlar vince gelir")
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
