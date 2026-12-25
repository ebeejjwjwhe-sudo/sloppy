extends Node
## Baştan sona oynayan denge robotu: gerçek oyun adımını (W3Game.tick) sürer, yürür, tırmanır, keser, satın alır, yapıştırır.
## Parkuru zıplamaz (onu w3_track_bot kanıtlar): kapıya yürür, insan süresi kadar bekler, turu bitirilmiş sayar.
## "denge <tohum> dip" Boss'tan sonra ikinci kuyuyu da oynar: son odanın parkuru bitene ve tezgâhı beşlenene dek.
## Ölçer: ilk tur, ilk yapıştırma, kapılar, en uzun "yapacak bir şey yok" boşluğu, Boss, toplam süre.

const STEP := 1.0 / 30.0
const LIMIT := 60.0 * 45.0
const DEEP_LIMIT := 60.0 * 100.0

var game: W3Game
var p: W3Progress
var _marks: Array[String] = []
var _last_buy := 0.0
var _gap := 0.0
var _gap_at := 0.0
var _spent := 0
var _losses := 0
var _pasted := -1.0
var _goal := {}
var deep := false
var _won_at := -1.0
var _goal_age := 0.0
var _stuck := 0
var _first_lap := -1.0
## Odanın tezgâhına son gidiş: insan her kuruş için yol yapmaz, toplu alır.
var _shop_at: Array[float] = []
var _lap_left := 0.0
## Hangi iş kaç saniye tuttu.
var _use := {}
var _lap_at := 0.0


## Denge denemesi: W3_KAT="kapı,basamak,tezgâh,can" alt dört odanın fiyatlarını bu koşu için çarpar.
func _scale() -> void:
	var by := OS.get_environment("W3_KAT").split_floats(",")
	if by.size() < 4:
		return
	for i in range(W3Progress.HATCH_ROOMS, W3Progress.COINS):
		var data := W3Progress.rooms()[i]
		data.door_cost *= by[0]
		data.step_cost *= by[1]
		data.pup_cost *= by[2]
		data.hp *= by[3]
		var rows := PackedStringArray()
		for row in data.board:
			var cells := row.split("|")
			cells[2] = str(float(cells[2]) * by[2])
			rows.append("|".join(cells))
		data.board = rows


func play() -> int:
	_scale()
	p = W3Progress.new()
	p.on_disk = false
	_shop_at.resize(W3Progress.COINS)
	_shop_at.fill(0.0)
	game = W3Game.new()
	game.quiet = true
	game.progress = p
	game.happened.connect(_on_event)
	add_child(game)
	while (p.seconds < DEEP_LIMIT and not _bottomed()) if deep else (p.seconds < LIMIT and p.boss_wins == 0):
		_shop()
		_think()
		game.tick(STEP)
		var job := "%s%s" % [_goal.get("do", "?"), _goal.room.index if _goal.get("room") != null else ""]
		_use[job] = _use.get(job, 0.0) + STEP
		if OS.has_environment("W3_IZ") and int(p.seconds / 100.0) != int((p.seconds - STEP) / 100.0):
			print("iz %4d sn hedef=%s/%s/%s yaş=%.0f yer=%s oda=%s cüzdan=%s basamak=%d bacak=%d fiyat=%.0f açık=%d kapı=%.0f" % [int(p.seconds), _goal.get("do"), _goal.get("at"), (_goal.room.data.id if _goal.get("room") != null else "-"), _goal_age, game.player.position.round(), game.here.data.id if game.here != null else "-", p.wallet.map(func(v: float) -> int: return int(v)), p.steps, p.leg(), p.step_price(), p.opened, p.door_cost()])
		var now := _count()
		if now != _spent or game.shaft.paying:
			_spent = now
			_last_buy = p.seconds
		elif game.boss == null and p.seconds - _last_buy > _gap:
			_gap = p.seconds - _last_buy
			_gap_at = p.seconds
	print("\n".join(_marks))
	var jobs := _use.keys()
	jobs.sort()
	print("VAKİT: ", " ".join(jobs.map(func(id: String) -> String: return "%s=%d" % [id, int(_use[id])])))
	print("PARKUR: ilk tur=%.0f sn | turlar=%s kopyalar=%s ödüller=%s" % [_first_lap, p.laps, p.clones, p.prizes])
	print("DENGE: bitti=%s süre=%.1f dk | ilk yapıştırma=%.0f sn | en uzun boşluk=%.0f sn (%.1f dk'da) | yenilgi=%d | av=%d | hasar=%.0f | kart=%d | karışım=%d | takılma=%d" % [
		p.boss_wins > 0, p.seconds / 60.0, _pasted, _gap, _gap_at / 60.0, _losses, p.kills, p.damage(), _sum(p.levels), p.found.size(), _stuck])
	if deep:
		print("DİP: bitti=%s Boss=%.1f dk, dip=%.1f dk (fark %.1f) açık=%d turlar=%s tezgâh=%s" % [_bottomed(), _won_at / 60.0, p.seconds / 60.0, (p.seconds - _won_at) / 60.0, p.opened, p.laps, p.boards])
		var sound := _bottomed() and _gap <= 90.0 and p.seconds - _won_at >= 900.0 and p.seconds - _won_at <= 2100.0
		print("HEDEF: ", "TUTTU" if sound else "TUTMADI")
		return 0 if sound else 1
	var ok := p.boss_wins > 0 and _first_lap <= 150.0 and _pasted > 0.0 and _pasted <= 270.0 and _gap <= 90.0 and p.seconds >= 1200.0 and p.seconds <= 1800.0
	print("HEDEF: ", "TUTTU" if ok else "TUTMADI")
	return 0 if ok else 1


func _on_event(event: StringName, detail: Dictionary) -> void:
	if event in [&"lap", &"door", &"hatch", &"boss", &"lost", &"won", &"atelier", &"pasted", &"rage"]:
		if event == &"pasted" and _pasted < 0.0:
			_pasted = p.seconds
		if event == &"lap":
			if _first_lap < 0.0:
				_first_lap = p.seconds
			if not detail.first:
				return
		if event == &"lost":
			_losses += 1
		_marks.append("  %5.1f dk  %s %s" % [p.seconds / 60.0, event, detail])


## İkinci kuyu bitti sayılır: son parkur koşuldu, son odanın tezgâhından beş alışveriş yapıldı.
func _bottomed() -> bool:
	if p.boss_wins > 0 and _won_at < 0.0:
		_won_at = p.seconds
		_gap = 0.0
		_last_buy = p.seconds
	if p.opened < W3Progress.COINS or p.laps[-1] == 0:
		return false
	var bought := 0
	for i in 3:
		bought += p.board_level(W3Progress.rooms()[-1].id, i)
	return bought >= 5


static func _add(row: Array[int]) -> int:
	return row.reduce(func(sum: int, each: int) -> int: return sum + each, 0)


static func _sum(table: Dictionary) -> int:
	var total := 0
	for key: String in table:
		total += table[key]
	return total


func _count() -> int:
	return p.steps + p.opened + _sum(p.boards) + _sum(p.levels) + _add(p.pups) + _add(p.clones) + _add(p.prizes) + p.laps.filter(func(laps: int) -> bool: return laps > 0).size() + p.found.size()


func _shop() -> void:
	for card in W3Progress.cards():
		# Kapı parasını pahalı karta gömmez (tezgâhtaki kuralın aynısı).
		var saving := W3Progress.coin_index(card.currency_type) == p.door_coin() and (not p.hatch_open or p.below_open() and p.opened < W3Progress.COINS)
		if game.boss == null and p.can_buy(card) and (not saving or p.card_cost(card) < maxf(30.0, (p.door_cost() - p.door_paid) * 0.3)):
			p.buy_card(card)


# ---------------------------------------------------------------- karar

func _think() -> void:
	var me := game.player
	me.attacking = false
	me.jump_pressed = false
	me.jump_held = true
	me.move = 0.0
	me.climb = 0.0
	if game.boss is W3Master:
		_fight_master(game.boss as W3Master)
		return
	if game.boss != null:
		_fight()
		return
	_goal_age += STEP
	if _goal.is_empty() or _goal_age > 25.0 or _done():
		if _goal_age > 25.0 and _goal.get("do", "") != "hunt":
			_stuck += 1
			if OS.has_environment("W3_IZ"):
				print("TAKILDI %.0f sn %s x=%s y=%s ben=%s hiz=%s yerde=%s tirman=%s iskele=%.0f bacak=%d açık=%d cüzdan=%s fiyat=%.0f kapı=%.0f/%.0f" % [p.seconds, _goal.do, _goal.get("x"), _goal.get("y"), me.position.round(), me.vel.round(), me.grounded, me.climbing, game.shaft.depth, p.leg(), p.opened, p.wallet.map(func(v: float) -> int: return int(v)), p.step_price(), p.door_paid, p.door_cost()])
		_goal = _choose()
		_goal_age = 0.0
	if _goal.do == "hunt" and game.here == _goal.room:
		_hunt()
		return
	if _goal.do == "boss":
		if _reach(null, W3Arena.ICON.x + 34.0, W3Arena.info().floor_y()):
			me.aim = Vector2.LEFT
			me.attacking = true
		return
	if _goal.do == "master":
		if _reach(_goal.room, _goal.x, _goal.y):
			me.aim = Vector2.LEFT
			me.attacking = true
		return
	if _goal.do == "dig":
		_goal.y = game.shaft.depth
	if _goal.do == "lap":
		_run_lap()
		return
	if _reach(_goal.room, _goal.x, _goal.y):
		match _goal.do:
			"copy":
				game.copy()
				_goal = {}
			"paste":
				if game.pasted(_goal.room) != "":
					game.strip()
				if p.pastes.size() >= p.capacity():
					p.pastes.erase(p.pastes.keys()[0])
				game.paste()
				_goal = {}


# İnsan süresi: ilk tur düşe kalka gümüşün iki katı, sonrakiler altına yaklaşır.
func _run_lap() -> void:
	var track: W3Track = _goal.lane
	if not _reach(track.room, _goal.x, _goal.y):
		return
	var fresh := p.laps[track.index] == 0
	if _lap_left <= 0.0:
		_lap_left = _lap_time(track)
	_goal_age = 0.0
	_lap_left -= STEP
	if fresh:
		# Kayıt noktasından kayıt noktasına ilerliyor: boşluk sayılmaz.
		_last_buy = p.seconds
	if _lap_left > 0.0:
		return
	track.begin()
	track.time = _lap_time(track)
	track.stop = track.stops.size()
	for bit in track.bits:
		track._gather(bit.at)
	track.finish()
	_lap_at = p.seconds
	_goal = {}


func _lap_time(track: W3Track) -> float:
	var times: Array = track.info.times
	if p.laps[track.index] == 0:
		return times[0] * 2.0
	return maxf(times[1] * 0.97, times[0] * (1.2 - 0.1 * p.laps[track.index]))


func _lap_goal(at: int) -> Dictionary:
	var track := game.lanes[at]
	return {"do": "lap", "lane": track, "room": track.room, "x": track.spot(-40.0, 0.0).x, "y": track.room.data.floor_y()}


func _done() -> bool:
	match _goal.do:
		"boss":
			return p.boss_wins > 0
		"master":
			return p.master_wins > 0
		"pad":
			return p.pad_cost(_goal.room.data, _goal.at) > p.wallet[_goal.room.index] or not p.pad_shown(_goal.room.data, _goal.at)
		"dig":
			return not p.can_dig() or p.step_price() > p.wallet[p.leg()]
		"door":
			return p.opened != _goal.at or p.hatch_open and p.boss_wins == 0
		"hunt":
			return _goal_age > 6.0
	return false


func _choose() -> Dictionary:
	if p.hatch_open and p.boss_wins == 0:
		return {"do": "boss", "room": null}
	if p.sealed():
		var studio := game.atelier.data
		return {"do": "master", "room": game.atelier, "x": studio.inward(W3Atolye.CANVAS_AT - 56.0), "y": studio.floor_y()}
	# Kapı ve kapak
	var coin := p.door_coin()
	var ready := p.leg() >= p.opened or p.leg() < 0
	if ready and p.wallet[coin] >= (p.door_cost() - p.door_paid):
		var next := game.shaft.next_door()
		if next != null:
			return {"do": "door", "at": p.opened, "room": null, "x": next.data.side() * 31.0, "y": next.data.floor_y()}
		return {"do": "door", "at": p.opened, "room": null, "x": 0.0, "y": game.shaft.depth}
	if p.can_dig() and p.wallet[p.leg()] >= p.step_price() * 1.2:
		return {"do": "dig", "room": null, "x": 0.0, "y": game.shaft.depth}
	# Yeni odanın parkuru: Buldok gösterir, oyuncu gider dener (ilk odada önce bıçak alınır).
	for i in p.opened:
		if p.laps[i] == 0 and game.lanes[i].is_unlocked() and (i > 0 or p.board_level("otlak", 0) > 0):
			return _lap_goal(i)
	# Denenmemiş karışım
	for from in p.opened:
		for to in p.opened:
			var rule := game.rooms[from].data.rule
			if rule != "" and from != to and game.rooms[to].data.id + "+" + rule not in p.found:
				if p.carried == rule:
					return {"do": "paste", "room": game.rooms[to], "x": game.rooms[to].data.inward(W3Room.SLOT_AT), "y": game.rooms[to].data.floor_y()}
				return {"do": "copy", "room": game.rooms[from], "x": game.rooms[from].data.inward(W3Room.FILE_AT), "y": game.rooms[from].data.floor_y()}
	# Pano: kapıya ayrılan para korunmaz, ucuz olan alınır
	for i in range(p.opened - 1, -1, -1):
		var there := game.lane == game.lanes[i]
		if there:
			_shop_at[i] = p.seconds
		elif p.seconds - _shop_at[i] < (30.0 if i == p.opened - 1 else 120.0):
			continue
		for at in W3Room.PADS:
			var cost := p.pad_cost(game.rooms[i].data, at)
			if p.pad_shown(game.rooms[i].data, at) and cost <= p.wallet[i] and (i != coin or cost < (p.door_cost() - p.door_paid) * 0.3 or p.opened == 1):
				return {"do": "pad", "at": at, "lane": game.lanes[i], "room": game.rooms[i], "x": game.rooms[i].pad_x(at), "y": game.rooms[i].data.floor_y()}
	# Oyuncu aklı: yavrusuz oda bırakmaz; bıçağı yetmiyorsa bıçak parası (TIK) için otlağa döner.
	var at := p.opened - 1
	for i in p.opened - 1:
		if p.pups[i] == 0:
			at = i
			break
	# Arada bir tur: rekor kopyaları da hızlandırır. Bıçak yetmiyorsa para parkurdan gelir.
	var weak := at == p.opened - 1 and game.rooms[at].base_hp() > game.blade(game.rooms[at]) * 4.0
	if p.laps[at] > 0 and p.seconds - _lap_at > (6.0 if weak else 45.0):
		return _lap_goal(at)
	if weak:
		at = 0
	return {"do": "hunt", "room": game.rooms[at], "x": game.rooms[at].data.inward(200.0), "y": game.rooms[at].data.floor_y()}


# ---------------------------------------------------------------- yürüyüş

## Hedefe yürür/tırmanır; vardıysa true. room null: merdiven boşluğu ya da arena.
func _reach(room: W3Room, x: float, y: float) -> bool:
	var me := game.player
	var inside := game.here
	var lane: W3Track = _goal.get("lane")
	if game.lane != null and game.lane != lane:
		me.move = -game.lane.side
		return false
	if lane != null and game.lane == null and inside == room:
		me.move = lane.side
		return false
	if lane != null and game.lane == lane:
		if absf(me.position.x - x) > 5.0:
			me.move = signf(x - me.position.x)
			return false
		return me.grounded
	if inside != room and not (inside == game.arena and absf(y - game.arena.data.floor_y()) < 1.0):
		if inside != null and inside != game.arena:
			me.move = -signf(me.position.x)
			return false
		if not _level(x, y):
			return false
	elif room == null and inside == null and not _level(x, y):
		return false
	if absf(me.position.x - x) > 5.0:
		me.move = signf(x - me.position.x)
		return false
	return me.grounded


# Boşlukta istenen kata iner/çıkar; sahanlığa oyuncu gibi yana basarak geçer.
func _level(x: float, y: float) -> bool:
	var me := game.player
	if me.grounded and absf(me.position.y - y) < 2.0:
		return true
	if me.climbing and absf(me.position.y - y) < 10.0 and absf(x) > 5.0:
		me.move = signf(x)
	elif absf(me.position.x) > 5.0 and not me.climbing:
		me.move = -signf(me.position.x)
	else:
		me.climb = signf(y - me.position.y)
	return false


func _hunt() -> void:
	var me := game.player
	var best: W3Prey = null
	var far := 1e9
	for item in game.here.prey:
		var gap := item.center().distance_to(me.center()) + (60.0 if item.center().y < me.position.y - 90.0 else 0.0)
		if not item.gone and gap < far:
			far = gap
			best = item
	var spot := Vector2(game.here.data.inward(260.0), me.position.y)
	if game.here.ball != null and far > 90.0:
		spot = game.here.ball.position
	elif best != null:
		spot = best.weak_spot().get_center() if best.weak_spot().size.x > 0.0 else best.center()
	me.aim = (spot - me.center()).normalized()
	if absf(spot.x - me.position.x) > 26.0:
		me.move = signf(spot.x - me.position.x)
	if spot.y < me.position.y - 52.0 and absf(spot.x - me.position.x) < 60.0 and me.grounded:
		me.jump_pressed = true
	me.attacking = spot.distance_to(me.center()) < me.reach() + 14.0


# BAŞYAPIT: imzadan çekilir, paleti geri yollar, yazıyı okuyup gerçeğe gider, silinen sütundan çıkar, çerçeveden kaçar.
func _fight_master(boss: W3Master) -> void:
	var me := game.player
	var area := game.atelier.data.area
	var gap := boss.position.x - me.position.x
	var goal := boss.position.x - signf(gap) * 46.0
	me.aim = (boss.center() - me.center()).normalized()
	me.attacking = absf(gap) < 80.0
	for item in boss.signs:
		var low: float = item.dots[0].x
		var high := low
		for dot: Vector2 in item.dots:
			low = minf(low, dot.x)
			high = maxf(high, dot.x)
		if me.position.x > low - 20.0 and me.position.x < high + 20.0:
			goal = low - 26.0 if low - 26.0 > area.position.x + 10.0 and (me.position.x < (low + high) * 0.5 or high + 26.0 > area.end.x - 10.0) else high + 26.0
	for plate in boss.palettes:
		if not plate.back and plate.at.distance_to(me.center()) < 90.0:
			goal = me.position.x
			me.aim = (plate.at - me.center()).normalized()
			me.attacking = plate.at.distance_to(me.center()) < 56.0
	if not boss.chosen.is_empty():
		var best := INF
		for at in W3Master.COLUMNS:
			var span := boss.column(at)
			if at in boss.chosen:
				continue
			var x := clampf(me.position.x, span.x + 16.0, span.y - 16.0)
			if absf(x - me.position.x) < best:
				best = absf(x - me.position.x)
				goal = x
	for item in boss.frames:
		if item.age >= W3Master.FRAME_CHASE - 0.1:
			var way := signf(me.position.x - item.at.x + 0.01)
			if absf(me.position.x - area.position.x) < 50.0:
				way = 1.0
			elif absf(me.position.x - area.end.x) < 50.0:
				way = -1.0
			goal = me.position.x + way * 60.0
	if absf(goal - me.position.x) > 6.0:
		me.move = signf(goal - me.position.x)


func _fight() -> void:
	var me := game.player
	var boss := game.boss
	var gap := boss.position.x - me.position.x
	me.aim = (boss.center() - me.center()).normalized()
	me.attacking = absf(gap) < 80.0
	match boss.move:
		W3Boss.Move.NEXT:
			# Üstünden zıpla
			if boss.clock > 0.5 and absf(gap) < 120.0 and me.grounded:
				me.jump_pressed = true
			me.move = signf(gap) if not me.grounded else -signf(gap) * 0.4
		W3Boss.Move.DEAL:
			var ledge: float = W3Arena.LEDGES[0]
			for x: float in W3Arena.LEDGES:
				if absf(x - me.position.x) < absf(ledge - me.position.x) and x != 0.0:
					ledge = x
			if absf(ledge - me.position.x) > 12.0:
				me.move = signf(ledge - me.position.x)
			elif me.grounded and me.position.y > game.arena.data.floor_y() - 10.0:
				me.jump_pressed = true
		_:
			for bar in boss.bars:
				if absf(bar.x - me.position.x) < 30.0:
					me.move = signf(me.position.x - bar.x + 0.01)
					return
			for hand in boss.hands:
				if hand.wait <= 0.0 and absf(hand.at.x - me.position.x) < 60.0 and me.grounded and hand.at.y > game.arena.data.floor_y() - 30.0:
					me.jump_pressed = true
			if absf(gap) > 58.0:
				me.move = signf(gap)
			elif absf(gap) < 42.0:
				me.move = -signf(gap)