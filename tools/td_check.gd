extends Node
## World 2 denetimi. Ekransız:  godot --headless --path . res://tools/td_check.tscn -- [test | denge <tohum> <en çok tur> [rastgele]]
## test: kural denetimleri. denge: kendi kendine oynayan bir oyuncu World 2'yi baştan bitirir, her turu bir satır yazar.
## Sayı denemek için: hp=1,7,40,220,1500 (diyar başına can), hurda=... (diyar başına ödül), fiyat=1,1,1,1,1 (diyar başına fiyat çarpanı).
## yerlesim <kasa> <harcanan Hurda>: aynı kartlarla iyi ve rastgele dizilimi 10'ar turda karşılaştırır.
## "rastgele" verilirse kuleler rastgele sokete konur: yerleşimin ne kadar işe yaradığı böyle ölçülür.

const STEP := 0.08
## Oyuncunun tepki süresi ve imleci kullanma payı.
const THINK := 0.4
const CURSOR_USE := 0.6
## Bir kulenin aynı anda kaç düşmana değdiğinin kaba tahmini (kule seçerken).
const CROWD := {
	TdTowerData.Attack.SLIPPER: 1.0, TdTowerData.Attack.GUST: 2.4, TdTowerData.Attack.SMASH: 1.8, TdTowerData.Attack.CHAIN: 2.4,
	TdTowerData.Attack.PUDDLE: 3.0, TdTowerData.Attack.SNIPE: 0.9, TdTowerData.Attack.BEAM: 2.2, TdTowerData.Attack.BLAST: 2.4, TdTowerData.Attack.TEA: 0.0,
}

var game: TdGame
var _random := RandomNumberGenerator.new()
var _scatter := false
var _failed := 0
var _cover := {}
var _stamps := []
## Son turda Boss'un canının ne kadarı gitti.
var _boss_hurt := 0.0


func _ready() -> void:
	var words := OS.get_cmdline_user_args()
	if words.is_empty() or words[0] == "test":
		_test()
		await _lost_targets()
		print("BİTTİ, hata: ", _failed)
	elif words[0] == "yerlesim":
		_placement(int(words[1]), float(words[2]))
	else:
		_scatter = "rastgele" in words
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
		print("%3d  %d    %2d%s  %4d  %-9s  +%-3d  x%-7.1f %.1f" % [turn + 1, board + 1, game.run.wave, "*" if game.run.won else " ", int(game.time),
			TdProgress.short(gained), levels, p.mult("hasar"), minutes])
		if game.run.won or "ayrinti" in OS.get_cmdline_user_args():
			var share := []
			for key: String in game.run:
				if key in ["dayi", "fan", "stajyer", "bot", "macun", "yazici", "cayci", "psu", "gpu", "imlec", "hava"]:
					share.append([key, game.run[key]])
			share.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
			var sum: float = share.reduce(func(total: float, item: Array) -> float: return total + item[1], 0.0)
			print("      hasar payı: ", ", ".join(share.map(func(item: Array) -> String: return "%s %%%d" % [item[0], roundi(100.0 * item[1] / maxf(1.0, sum))])),
				"   ısı %d°" % game.degrees())
		if game.run.won:
			story.append("%d. diyar %d turda (%.0f. dk)" % [board + 1, tries, minutes])
			tries = 0
		if "ayrinti" in OS.get_cmdline_user_args():
			print("      dalga başları ", _stamps)
		game.return_to_hub()
		if Time.get_ticks_msec() - started > 100000:
			print("SÜRE DOLDU")
			break
	print("ÖZET ", ", ".join(story))
	print("SONUÇ tohum %d: %d diyar, %d tur, %.1f dk oyun süresi, %d kart seviyesi" % [seed_number, p.cleared, p.runs, minutes, p.levels.values().reduce(func(a: int, b: int) -> int: return a + b, 0)])


func _placement(at: int, purse: float) -> void:
	_override()
	for mode in 2:
		_scatter = mode == 1
		var line := ""
		var sum := 0.0
		for i in 10:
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
		print("%s dizilim: ortalama dalga %.1f  |%s" % ["rastgele" if _scatter else "iyi     ", sum / 10.0, line])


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
				"hurda":
					board.scrap_scale = values[i]
				"fiyat":
					for card: UpgradeData in TdProgress.pool("cards"):
						if card.min_prestige == i and card.currency_type == "byte":
							card.base_cost *= values[i]


func _play() -> void:
	game.start_run()
	_cover.clear()
	_stamps.clear()
	_boss_hurt = 0.0
	var think := 0.0
	var early := _random.randf_range(2.0, 5.0)
	while game.phase == TdGame.Phase.PLAY and game.time < 800.0:
		game.tick(STEP)
		if game.phase != TdGame.Phase.PLAY:
			return
		if game.boss != null:
			_boss_hurt = 1.0 - game.boss.hp / game.boss.max_hp
		if _stamps.size() <= game.wave and game.wait_left <= 0.0:
			_stamps.append(int(game.time))
		if game._cursor_left <= 0.0 and not game.enemies.is_empty() and _random.randf() < CURSOR_USE * 0.2:
			game.poke(_target())
		think -= STEP
		if think > 0.0:
			continue
		think = THINK
		if not game.cards.is_empty() and _random.randf() < 0.6:
			game.close_card(game.cards[0].at)
		for tower in game.towers:
			if tower != null and tower.asleep > 0.0 and _random.randf() < 0.4:
				game.wake(tower)
		_spend()
		var pressed := game.enemies.size() > 6 or game.boss != null
		if pressed and _random.randf() < 0.3:
			game.overclock()
		if pressed and _lead() > 0.7:
			game.blow_air()
		if game.wait_left > 0.0 and game.wave > 0 and game.wait_left < TdGame.WAVE_WAIT - early * 0.5 and game.heat < game.heat_max * 0.3:
			game.call_early()
	if game.phase == TdGame.Phase.PLAY:
		_failed += 1
		print("      TAKILDI, dalga ", game.wave + 1, ": ", game.enemies.map(func(foe: TdEnemy) -> String: return "%s can %%%d yol %%%d itiş %.2f" % [foe.data.id, roundi(100 * foe.hp / foe.max_hp), roundi(100 * foe.gone / (foe.gone + foe.remaining())), foe._grip]), "  kuleler ", game.towers.map(func(tower: TdTower) -> String: return "-" if tower == null else tower.data.id + str(tower.level)))
		game.give_up()


func _lead() -> float:
	var far := 0.0
	for foe in game.enemies:
		far = maxf(far, foe.gone / (foe.gone + foe.remaining()))
	return far


func _target() -> Vector2:
	var best := game.enemies[0]
	for foe in game.enemies:
		if foe.remaining() < best.remaining():
			best = foe
	return best.position + Vector2(_random.randf_range(-9, 9), _random.randf_range(-9, 9))


# Soketin, verilen menzilde yolun kaç pikselini gördüğü.
func _coverage(socket: int, reach: float) -> float:
	var key := "%d_%d" % [socket, roundi(reach)]
	if not _cover.has(key):
		var seen := 0.0
		for path in game.board.path_count():
			var gone := 0.0
			while gone < game.board.length(path):
				if game.board.spot(path, gone).distance_to(game.board.data.sockets[socket]) <= reach:
					seen += 8.0
				gone += 8.0
		_cover[key] = seen / game.board.path_count()
	return _cover[key]


func _worth(data: TdTowerData, level: int, socket: int) -> float:
	var p := game.progress
	var reach := data.reach * p.mult("menzil") * p.mult("menzil_" + data.id)
	if data.attack == TdTowerData.Attack.TEA:
		var near := 0.0
		for tower in game.towers:
			if tower != null and tower.socket != socket and tower.home.distance_to(game.board.data.sockets[socket]) <= reach and tower.tea <= 0.0:
				near += _worth(tower.data, tower.level, tower.socket)
		return near * data.power * TdTower.LEVEL_TEA[level - 1] * p.mult("cay")
	var kind := game.board.data.socket_kinds[socket]
	var bonus := 1.0
	match kind:
		TdBoardData.Socket.GOLD:
			bonus = 1.5
		TdBoardData.Socket.COOL:
			bonus = 1.4
		TdBoardData.Socket.HIGH:
			reach *= 1.3
	var rate: float = data.damage * TdTower.LEVEL_DAMAGE[level - 1] / data.interval * p.mult("hasar_" + data.id) * p.mult("hiz_" + data.id) * bonus
	if data.attack == TdTowerData.Attack.BEAM:
		rate = data.damage * TdTower.LEVEL_DAMAGE[level - 1] * p.mult("hasar_gpu") * bonus
	return rate * CROWD[data.attack] * _coverage(socket, reach)


# Lehim başına en çok iş görecek kuleyi ya da yükseltmeyi seçer; parası yetmiyorsa biriktirir.
func _spend() -> void:
	for round_index in 6:
		var best := 0.0
		var act := Callable()
		var cost := 0
		var kinds := {}
		for tower in game.towers:
			if tower != null:
				kinds[tower.data.id] = kinds.get(tower.data.id, 0) + 1
		for i in game.towers.size():
			var tower := game.towers[i]
			if tower != null:
				if tower.is_master():
					continue
				var price := game.upgrade_price(tower)
				var gain := (_worth(tower.data, tower.level + 1, i) - _worth(tower.data, tower.level, i)) / price
				if gain > best:
					best = gain
					act = game.upgrade.bind(i)
					cost = price
				continue
			for data: TdTowerData in game.shop():
				# Gerçek oyuncu çeşit sever: aynı kuleden yığmaz.
				var gain := _worth(data, 1, i) / game.price(data) / (1.0 + 0.35 * int(kinds.get(data.id, 0)))
				if gain > best:
					best = gain
					act = game.build.bind(data, i)
					cost = game.price(data)
		if not act.is_valid() or game.money < cost:
			return
		if _scatter and act.get_method() == &"build":
			var empty := []
			for i in game.towers.size():
				if game.towers[i] == null:
					empty.append(i)
			game.build(act.get_bound_arguments()[0], empty[_random.randi_range(0, empty.size() - 1)])
		else:
			act.call()


# Ağaçtan alışveriş: ucuz ve işe yarayan önce.
func _shop() -> int:
	const LOVE := {"hasar": 2.0, "hurda": 1.7, "kule": 2.2, "hiz": 1.5, "baslangic": 1.2, "imlec": 1.3, "lehim": 1.2, "boss": 1.2}
	var p := game.progress
	var bought := 0
	while true:
		var pick: UpgradeData = null
		var best := 0.0
		for data: UpgradeData in TdProgress.pool("cards"):
			if p.can_buy(data):
				var love: float = LOVE.get(data.effect_type, 0.8) * _random.randf_range(0.7, 1.3)
				if data.effect_type.begins_with("hasar_"):
					love = 1.3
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


func _test() -> void:
	print("World 2 kural denetimi")
	var cards := TdProgress.pool("cards")
	_check(cards.size() == 95 and TdProgress.pool("boards").size() == 5 and TdProgress.pool("towers").size() == 9, "veri: 95 kart, 5 diyar, 9 kule")
	var used := {}
	for data: UpgradeData in cards:
		used[data.effect_type] = true
		if data.effect_type != "kule" and not ResourceLoader.exists("res://assets/sprites/upgrades/w2_%s.png" % data.id):
			_check(false, "simge " + data.id)
	var source := ""
	for file in ["td_game", "td_tower", "td_enemy", "td_progress"]:
		source += FileAccess.get_file_as_string("res://scripts/td/%s.gd" % file)
	var idle := []
	for effect: String in used:
		var part := effect.get_slice("_", 0) + "_"
		var by_tower := part in ["hasar_", "hiz_", "menzil_"] and source.contains("\"%s\" + data.id" % part)
		if not source.contains("\"%s\"" % effect) and not by_tower:
			idle.append(effect)
	# Tek seviyelik anahtar kartlar kimliğiyle sorulur.
	for data: UpgradeData in cards:
		if data.effect_type in idle and source.contains("has(\"%s\")" % data.id):
			idle.erase(data.effect_type)
	idle.erase("kule")
	_check(idle.is_empty(), "her kartın etkisi kodda karşılık buluyor %s" % [idle])

	var p := TdProgress.new()
	game = _new_game(p)
	_check(not game.build(TdProgress.pool("towers")[0], 0), "defterdeyken kule kurulamaz")
	game.start_run()
	_check(game.phase == TdGame.Phase.PLAY and game.money == TdGame.START_MONEY, "tur başlar")
	_check(game.shop().size() == 2, "başta iki kule açık")
	_check(game.build(game.shop()[0], 0) and game.money == TdGame.START_MONEY - 50, "kule kurulur, para düşer")
	_check(not game.build(game.shop()[1], 0), "dolu sokete kurulmaz")
	_check(game.sell(0) and game.money == TdGame.START_MONEY, "ilk dalgadan önce satış tam iade")
	for i in 400:
		game.tick(STEP)
	_check(game.wait_left <= 0.0 and game.enemies.size() > 0, "ilk dalga kendiliğinden gelir")
	var foe := game.enemies[0]
	foe.gone = 0.0
	foe.shove(50.0)
	foe.tick(STEP, game)
	_check(foe.gone >= 0.0, "itilen slop yolun başından geri çıkmaz")
	foe.stun(1.0)
	foe.tick(1.0, game)
	foe.stun(1.0)
	_check(foe.stun_left <= 0.0, "sersemlik üst üste binmez")
	var scrap := p.scrap
	game.hit(foe, 9999.0)
	_check(p.scrap > scrap, "silinen slop Hurda bırakır")
	while game.phase == TdGame.Phase.PLAY:
		game.tick(STEP)
	_check(game.phase == TdGame.Phase.LOST and game.degrees() == 100, "savunmasız diyar mavi ekran verir")
	_check(p.scrap > scrap and p.runs == 1 and p.cleared == 0, "kaybedince Hurda kalır")
	game.return_to_hub()

	# Bütün huylar ve Boss'lar: ölümsüz kasa, bütün kartlar.
	p.cleared = 5
	for data: UpgradeData in cards:
		p.levels[data.id] = data.max_level
	p.recount()
	_check(game.shop().size() == 9, "bütün kuleler açılır")
	for board in 6:
		p.cleared = maxi(p.cleared, 5)
		game.select_board(board)
		game.start_run()
		game.money = 99999
		var shop := game.shop()
		for i in game.towers.size():
			game.build(shop[i % shop.size()], i)
			game.upgrade(i)
			game.upgrade(i)
		var most := 0
		var steps := 0
		while game.phase == TdGame.Phase.PLAY and steps < 40000 and game.wave < 12:
			steps += 1
			game.tick(STEP)
			most = maxi(most, game.enemies.size())
			if steps % 40 == 0:
				game.overclock()
				game.blow_air()
				if not game.cards.is_empty():
					game.close_card(game.cards[0].at)
				for tower in game.towers:
					game.wake(tower)
			if game.wait_left > 0.0:
				game.call_early()
		if board < 5:
			_check(game.phase == TdGame.Phase.WON, "%d. diyar bütün kartlarla temizlenir (dalga %d, en kalabalık %d)" % [board + 1, game.wave, most])
		else:
			_check(game.wave >= 12 or game.phase == TdGame.Phase.LOST, "fazla mesai 10. dalgadan sonra sürer (dalga %d)" % game.wave)
			game.give_up()
		game.return_to_hub()
	var again := TdProgress.new()
	again.restore(JSON.parse_string(JSON.stringify({"scrap": 12.5, "chips": 3, "cleared": 2, "levels": {"tornavida": 99, "olmayan": 4}, "layouts": {"0": [[1, "dayi"], [1, "+"]]}, "met": ["parmak"]})))
	_check(again.level_of("tornavida") == 10 and not again.levels.has("olmayan") and again.cleared == 2, "kayıt okunur, bozuk değerler kırpılır")
	again.levels["tekrar"] = 1
	again.recount()
	again.board = 0
	var second := _new_game(again)
	second.money = 0
	second.start_run()
	_check(second.towers[1] != null and second.towers[1].data.id == "dayi", "İleri > İleri > Son dizilişi kurar")


## Lazer çökmesinin denetimi. Ölen düşman bellekten ancak kare bitince silinir: her adımdan sonra gerçekten bir kare beklenir,
## yoksa "silinmiş nesneye bakan kule" hatası burada görünmez. Hata olursa ışın susar, hasarı sıfırda kalır.
func _lost_targets() -> void:
	var p := TdProgress.new()
	for data: UpgradeData in TdProgress.pool("cards"):
		p.levels[data.id] = data.max_level
	p.recount()
	p.cleared = 5
	game = _new_game(p)
	# Çizim de listeyi temizler; gizliyken yalnızca tick yolu sınanır.
	game.hide()
	game.select_board(0)
	game.start_run()
	game.money = 999999
	var beam: TdTowerData = game.shop().filter(func(data: TdTowerData) -> bool: return data.attack == TdTowerData.Attack.BEAM)[0]
	for i in game.towers.size():
		game.build(beam, i)
		game.upgrade(i)
		game.upgrade(i)
	var seen := 0
	for i in 500:
		game.tick(0.05)
		if game.wait_left > 0.0:
			game.call_early()
		await get_tree().process_frame
		for tower in game.towers:
			for at in (tower._focus.size() if tower != null else 0):
				seen += int(not is_instance_valid(tower._focus[at]))
	_check(seen > 0, "denetim gerçekten silinmiş hedefle karşılaştı (%d kez)" % seen)
	_check(game.run.kills > 25 and float(game.run.get("gpu", 0.0)) > 0.0, "lazer, hedefi silinince de çalışır (%d slop)" % game.run.kills)
	game.queue_free()
