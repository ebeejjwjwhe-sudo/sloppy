extends Node
## Bütün dünyayı sırayla oynayan robot (w3_check.gd -- denge): en alttaki açık katı kendi robotuyla oynar, geliştirme alır, hedef bitince basamak ve kapı alır.
## Yürüme oynanmaz; her geçişe WALK saniye yazılır. Amaç kapıların ve Boss'un kaçıncı dakikada geldiğini görmek.

const TICK := 1.0 / 60.0
const WALK := 12.0
const LIMIT := 5400.0
## Boss dövüşü için yazılan süre.
const FIGHT := 150.0
## Alımlar arası en çok bu kadar saniye "bekleme" sayılmaz.
const DRY := 30.0
## Görünen ucube bu kadar saniyelik gelirle alınabiliyorsa robot da insan gibi ona para biriktirir.
const SAVE := 45.0

var game: W3Game
var _extra := 0.0
## Bu katın fişinin yolu açtığı an.
var _open_at := 0.0
## Bu katta alım yapılan anlar (tempo ölçümü).
var _buys: Array[float] = []


func _ready() -> void:
	var p := W3Progress.new()
	p.on_disk = false
	# W3_DIK="poligon=1.4*2,maden=1.5": dikliği (ve * ile sayı geliştirmelerinin fiyatını) dosyaya yazmadan dene.
	for part: String in OS.get_environment("W3_DIK").split(",", false):
		W3Progress.rooms()[W3Progress.room_index(part.get_slice("=", 0))].steep = float(part.get_slice("=", 1).get_slice("*", 0))
		if "*" in part:
			W3Progress.rooms()[W3Progress.room_index(part.get_slice("=", 0))].dear = float(part.get_slice("*", 1))
	game = W3Game.new()
	game.quiet = true
	game.progress = p
	add_child(game)
	# W3_KAT=etiket: baştan oynamadan o kattan başla. Kartların çoğu, ilk iki Boss ve birer yavru alınmış sayılır (tek katın hızlı ölçümü).
	if OS.has_environment("W3_KAT"):
		_skip_to(W3Progress.room_index(OS.get_environment("W3_KAT")))
	var last := 0.0
	while (not p.cleared(W3Progress.COINS - 1) or p.wild_due(W3Progress.COINS - 1)) and _time() < LIMIT:
		var at := p.opened - 1
		if game.kat == null or game.kat.index != at:
			game.leave_kat()
			_extra += WALK
			game.enter_kat(game.rooms[at])
			# Zincirli katta oyuncu gibi sıradaki işi oynar (ders ve pencere beklemeden).
			if W3Vardiya.has(game.kat.id):
				game.vardiya.auto = true
				game.vardiya.arrive(game.kat)
		for i in 60:
			game.kat.bot(TICK)
			game.tick_kat(TICK)
		if _open_at < last and p.cleared(at):
			_open_at = _time()
		_cards()
		_shop(at)
		# İnsan gibi: coşku bitmeden inmez.
		if at < W3Progress.COINS - 1 and not p.wild_due(at) and _dig(at):
			print("%5.1f dk  %s açıldı (bu kat %.1f dk sürdü), %d geliştirme, gelir %s/sn" % [_time() / 60.0, "BOSS KAPAĞI" if p.opened == W3Progress.HATCH_ROOMS and p.boss_wins == 0 and p.hatch_open else W3Progress.rooms()[p.opened - 1].title, (_time() - last) / 60.0, _bought(), W3Progress.short(game.rate[at])])
			_tempo(last)
			last = _time()
			if p.hatch_open and p.boss_wins == 0:
				_extra += FIGHT
				print("        Boss: bıçak %.0f (W3Boss.BLADE %.0f). Dövüşün süresi: w3_boss_test" % [p.damage(), W3Boss.BLADE])
				p.boss_wins = 1
			# W3_TEK=1: tek katı ölç, ilk kapıda dur.
			if OS.has_environment("W3_TEK"):
				break
	print("%5.1f dk  %s hedefi doldu (%.1f dk), genel çarpan x%.1f" % [_time() / 60.0, W3Progress.rooms()[-1].title, (_time() - last) / 60.0, p.global_gain()])
	_tempo(last)
	print("SON: %.1f dk, %d kat, %d kart, %d geliştirme" % [_time() / 60.0, p.opened, p.levels.size(), _bought()])
	get_tree().quit()


func _skip_to(at: int) -> void:
	var p := game.progress
	p.opened = at + 1
	p.hatch_open = true
	p.boss_wins = 1
	for item in W3Progress.DEEP:
		if item.room < at:
			p.deep_wins[item.id] = 1
	p.steps = W3Progress.steps_above(at)
	for i in at:
		p.wallet[i] = 1e9
		p.pups[i] = 1
		for item: Dictionary in W3Progress.job_list(W3Progress.rooms()[i].id).slice(0, W3Progress.NEED):
			p.jobs[W3Progress.rooms()[i].id + ":" + item.id] = float(item.need)
		p.wild.append(W3Progress.rooms()[i].id)
	for i in 35:
		_cards()
	for i in at:
		p.wallet[i] = 0.0


func _time() -> float:
	return game.progress.seconds + _extra


## Kat biterken: kaç saniyede bir geliştirme alındı, ilk dakikada kaç tane, en uzun bekleme ne kadar?
func _tempo(from: float) -> void:
	var longest := 0.0
	var waits := 0
	var before := from
	for at: float in _buys:
		longest = maxf(longest, at - before)
		waits += int(at - before > DRY)
		before = at
	var id := game.kat.id if game.kat != null else ""
	# Son iş kattan çıkarken bittiyse döngü onu görmemiştir.
	if _open_at < from:
		_open_at = _time()
	print("        fiş: yol %.1f dk'da açıldı, %d/7 iş, eksik: %s" % [(_open_at - from) / 60.0, game.progress.jobs_done(W3Progress.room_index(id)), " ".join(W3Progress.job_list(id).filter(func(item: Dictionary) -> bool: return game.progress.job_count(id, item.id) < float(item.need)).map(func(item: Dictionary) -> String: return "%s(%d/%d)" % [item.id, game.progress.job_count(id, item.id), item.need])) if not id.is_empty() else ""])
	var odd: Array = W3Kats.board(id).filter(func(item: Dictionary) -> bool: return item.get("kind", "") == "u") if not id.is_empty() else []
	var had := odd.filter(func(item: Dictionary) -> bool: return game.progress.owns(id, item.id)).size()
	print("        tempo: %d alım, %.0f sn'de bir, ilk dakikada %d, en uzun bekleme %.0f sn, 30 sn üstü bekleme %d, ucube %d/%d" % [_buys.size(), (_time() - from) / maxf(1.0, _buys.size()), _buys.filter(func(at: float) -> bool: return at < from + 60.0 + WALK).size(), longest, waits, had, odd.size()])
	_buys.clear()


func _bought() -> int:
	var sum := 0
	for key: String in game.progress.boards:
		sum += int(game.progress.boards[key])
	return sum


# Sıradaki kapı için gereken para.
func _goal() -> float:
	return game.progress.door_cost()


func _shop(at: int) -> void:
	var p := game.progress
	var id := W3Progress.rooms()[at].id
	for item: Dictionary in W3Kats.board(id):
		var price := p.row_cost(id, item)
		if item.get("kind", "") == "u" and p.row_shown(id, item) and price < p.wallet[at] + SAVE * game.rate[at]:
			if price > p.wallet[at]:
				return
			p.buy_row(id, item)
			_buys.append(_time())
			game.check_combos()
	for turn in 6:
		var pick := {}
		var low := INF
		for item: Dictionary in W3Kats.board(id):
			var price := p.row_cost(id, item)
			if p.row_shown(id, item) and price < low:
				low = price
				pick = item
		# Hedef bittiyse yalnız ucuz olanlar alınır, gerisi kapıya kalır.
		if pick.is_empty() or low > p.wallet[at] or p.cleared(at) and low > _goal() * 0.1:
			return
		p.buy_row(id, pick)
		_buys.append(_time())
		game.check_combos()


func _cards() -> void:
	var p := game.progress
	# W3_KART="uzun=3,hiz=0": bu kartlar bu seviyede sabit, başka kart alınmaz (bir kartın etkisini ayırmak için).
	if OS.has_environment("W3_KART"):
		p.levels.clear()
		for part: String in OS.get_environment("W3_KART").split(",", false):
			p.levels[part.get_slice("=", 0)] = int(part.get_slice("=", 1))
		p.recount()
		return
	while p.owed() > 0:
		if not p.buy_card(p.offer()[0]):
			return


func _dig(at: int) -> bool:
	var p := game.progress
	while p.lay_step():
		pass
	if not p.cleared(at) or p.leg() == at and at < W3Progress.HATCH_ROOMS - 1:
		return false
	if p.wallet[p.door_coin()] < p.door_cost():
		return false
	if p.door_guard() != "":
		_extra += FIGHT
		p.deep_wins[p.door_guard()] = 1
	return p.pay_door(INF)
