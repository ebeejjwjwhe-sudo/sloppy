extends Node
## Bütün dünyayı sırayla oynayan robot (w3_check.gd -- denge): en alttaki açık katı kendi robotuyla oynar, geliştirme alır, hedef bitince basamak ve kapı alır.
## Yürüme oynanmaz; her geçişe WALK saniye yazılır. Amaç kapıların ve Boss'un kaçıncı dakikada geldiğini görmek.

const TICK := 1.0 / 60.0
const WALK := 12.0
const LIMIT := 5400.0
## Boss dövüşü için yazılan süre.
const FIGHT := 150.0

var game: W3Game
var _extra := 0.0


func _ready() -> void:
	var p := W3Progress.new()
	p.on_disk = false
	game = W3Game.new()
	game.quiet = true
	game.progress = p
	add_child(game)
	var last := 0.0
	while not p.cleared(W3Progress.COINS - 1) and _time() < LIMIT:
		var at := p.opened - 1
		if game.kat == null or game.kat.index != at:
			game.leave_kat()
			_extra += WALK
			game.enter_kat(game.rooms[at])
		for i in 60:
			game.kat.bot(TICK)
			game.tick_kat(TICK)
		_cards()
		_shop(at)
		if at < W3Progress.COINS - 1 and _dig(at):
			print("%5.1f dk  %s açıldı (bu kat %.1f dk sürdü), %d geliştirme, gelir %s/sn" % [_time() / 60.0, "BOSS KAPAĞI" if p.opened == W3Progress.HATCH_ROOMS and p.boss_wins == 0 and p.hatch_open else W3Progress.rooms()[p.opened - 1].title, (_time() - last) / 60.0, _bought(), W3Progress.short(game.rate[at])])
			last = _time()
			if p.hatch_open and p.boss_wins == 0:
				_extra += FIGHT
				print("        Boss: bıçak %.0f, can %.0f, saniyede bir kesişle %.0f sn" % [p.damage(), W3Boss.HEALTH, W3Boss.HEALTH / p.damage() / 3.0])
				p.boss_wins = 1
	print("%5.1f dk  %s hedefi doldu (%.1f dk), genel çarpan x%.1f" % [_time() / 60.0, W3Progress.rooms()[-1].title, (_time() - last) / 60.0, p.global_gain()])
	print("SON: %.1f dk, %d kat, %d kart, %d geliştirme" % [_time() / 60.0, p.opened, p.levels.size(), _bought()])
	get_tree().quit()


func _time() -> float:
	return game.progress.seconds + _extra


func _bought() -> int:
	var sum := 0
	for key: String in game.progress.boards:
		sum += int(game.progress.boards[key])
	return sum


# Sıradaki basamaklar ve kapı için gereken para.
func _goal() -> float:
	var p := game.progress
	return p.step_price() if p.can_dig() else p.door_cost()


func _shop(at: int) -> void:
	var p := game.progress
	var id := W3Progress.rooms()[at].id
	for turn in 6:
		var pick := {}
		var low := INF
		for item: Dictionary in W3Kats.board(id):
			var price := p.row_cost(id, item)
			if p.row_shown(id, item) and price < low:
				low = price
				pick = item
		# Hedef bittiyse yalnız ucuz olanlar alınır, gerisi basamağa kalır.
		if pick.is_empty() or low > p.wallet[at] or p.cleared(at) and low > _goal() * 0.6:
			return
		p.buy_row(id, pick)
		game.check_combos()


func _cards() -> void:
	var p := game.progress
	for card: UpgradeData in W3Progress.cards():
		if p.buy_card(card):
			return


func _dig(at: int) -> bool:
	var p := game.progress
	while p.can_dig() and p.wallet[at] >= p.step_price():
		p.buy_step()
	if p.can_dig() or not p.cleared(at) or p.leg() == at and at < W3Progress.HATCH_ROOMS - 1:
		return false
	if p.wallet[p.door_coin()] < p.door_cost():
		return false
	return p.pay_door(INF)
