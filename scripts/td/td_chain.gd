class_name TdChain
extends RefCounted
## Kulenin gücünü hesaplar: bir prompt'un baştan sona vereceği tahmini hasar.
## Yapıştırma önizlemesi, "İleri > İleri > Son" kartı ve denge simülasyonu aynı hesabı kullanır.

const Act := TdFloorData.Act
## Alan ve sürü vuruşları ortalama kaç slopa değer.
const CROWD := {Act.GUST: 3.0, Act.SMASH: 2.2, Act.CHAIN: 0.8, Act.PUDDLE: 2.6, Act.BLAST: 0.9, Act.BEAM: 1.8, Act.BOMBS: 1.2, Act.SNIPE: 0.9, Act.SLIPPER: 1.0, Act.RUSH: 1.0}


## chain: [[TdFloorData, seviye], ...] alttan üste. İşin kendisi TdGame._act() ile aynı sırayı izler.
## track verilirse prompt'un her kata vardığı andaki şarj, sona da cevabınki yazılır.
static func power_of(game: TdGame, chain: Array, track: Array = []) -> float:
	var p := game.progress
	var charge := TdGame.BASE_CHARGE * p.mult("hasar")
	var total := 0.0
	var again := 0.0
	var brew := 0.0
	var boost := 1.0
	var pace := 1.0
	var guard := 0.0
	# Bodrum: TdCellar.prime() ile aynı sıra, en dipten yukarı.
	for i in range(game.cellar.roots.size() - 1, -1, -1):
		var root := game.cellar.roots[i]
		var gang := game.cellar.gang_of(root)
		match (root.data as TdFloorData).act:
			Act.TEA:
				var gain := maxf(brew, root.data.power * gang * p.mult("cay"))
				charge *= (1.0 + gain) / (1.0 + brew)
				brew = gain
			Act.TOKEN:
				charge += TdGame.BASE_CHARGE * p.mult("hasar") * root.data.power * gang
			Act.PRAISE:
				boost = maxf(boost, 1.0 + root.data.power * gang)
			Act.AGAIN:
				again = maxf(again, TdCellar.SHARE)
		charge *= 1.0 + TdCellar.GROW
	for i in chain.size():
		var who: TdFloorData = chain[i][0]
		var level: int = chain[i][1]
		track.append(charge)
		var force := pow(TdFloor.LEVEL_POWER, level - 1)
		var soft := 1.0 + TdFloor.LEVEL_SOFT * (level - 1)
		var act := who.act
		var body := who
		var echo := 1.0
		if act == Act.ECHO:
			if i == 0 or (chain[i - 1][0] as TdFloorData).act == Act.ECHO:
				charge *= 1.0 + game.climb_share()
				continue
			body = chain[i - 1][0]
			act = body.act
			echo = who.power * p.mult("slop_guc")
		var times := 1.0 + p.total("tekrar_" + who.id)
		var with := echo
		if act not in TdGame.GANG:
			times += minf(TdGame.MOST_AGAIN, again)
			with *= boost
			again = 0.0
			boost = 1.0
		var gang := soft * echo * (p.mult("slop_guc") if body.is_slop() else 1.0)
		match act:
			Act.TEA:
				var gain := maxf(brew, body.power * gang * p.mult("cay"))
				charge *= (1.0 + gain) / (1.0 + brew)
				brew = gain
			Act.TOKEN:
				charge += TdGame.BASE_CHARGE * p.mult("hasar") * body.power * gang * times
			Act.AGAIN:
				again = maxf(again, 1 + int((level - 1) * 0.5))
			Act.PRAISE:
				boost = maxf(boost, 1.0 + body.power * gang)
			Act.WALL, Act.FILTER:
				guard += 0.05 * soft
			Act.CARGO:
				total += charge * 0.8 * soft
			_:
				var crowd: float = CROWD.get(act, 1.0)
				if act == Act.CHAIN:
					crowd *= minf(5.0, body.power + p.total("ek_bot") + (3.0 if level >= 3 else 0.0))
				elif act == Act.SLIPPER:
					crowd += p.total("ek_dayi") + float(level >= 3)
				elif act == Act.BOMBS:
					crowd *= body.power + level
				elif act == Act.BEAM and level >= 3:
					crowd *= 1.8
				total += charge * body.damage * force * with * times * crowd * p.mult("hasar_" + body.id) * (1.0 + game.favor_share(body))
				if act == Act.RUSH:
					pace = maxf(pace, 1.0 + body.power * soft * p.mult("slop_guc"))
		charge *= 1.0 + game.climb_share()
		var pair := TdProgress.combo((chain[i - 1][0] as TdFloorData).id, who.id) if i > 0 else null
		if pair != null:
			charge *= 1.0 + pair.power
	track.append(charge * p.mult("cevap"))
	total += charge * p.mult("cevap") * (1.0 + p.total("cevap_ek"))
	return total * pace * (1.0 + guard) * (1.0 + 0.03 * chain.size())


static func list_of(game: TdGame) -> Array:
	return game.floors.map(func(floor_: TdFloor) -> Array: return [floor_.data, floor_.level])


## Kat buraya konsa kule nasıl görünürdü (birleşme ve yer değiştirme dahil).
static func with(game: TdGame, item: TdFloorData, level: int, at: int) -> Array:
	var chain := list_of(game)
	var twin := game.partner(at, item.id, level)
	if twin >= 0:
		chain[twin][1] += 1
		return chain
	if chain.size() >= game.roof():
		chain[mini(at, chain.size() - 1)] = [item, level]
	else:
		chain.insert(at, [item, level])
	return chain


## "1.2K > 1.9K"
static func preview(game: TdGame, at: int) -> String:
	return "%s > %s" % [TdProgress.short(power_of(game, list_of(game))), TdProgress.short(power_of(game, with(game, game.hand.data, game.hand.level, at)))]


## En iyi [güç, yer].
static func best_spot(game: TdGame, item: TdFloorData, level: int) -> Array:
	var best := -1.0
	var spot := 0
	for at in game.floors.size() + 1:
		var value := power_of(game, with(game, item, level, at))
		# Birleştirme can da verir, eşit durumda o seçilir.
		if game.partner(at, item.id, level) >= 0:
			value *= 1.05
		if value > best:
			best = value
			spot = at
	return [best, spot]


## Vinçten en iyisini alır, en iyi yere yapıştırır; gerekirse gönderi kapatır, dolanan katı kurtarır.
static func autopilot(game: TdGame) -> void:
	if not game.cards.is_empty():
		game.close_card(game.cards[0].at)
		return
	for floor_ in game.floors:
		if game.wake(floor_):
			return
	if game.topple >= 0.0:
		return
	if game.hand.is_empty() and not game.offers.is_empty():
		var best := -1.0
		var pick := 0
		for i in game.offers.size():
			var value: float = best_spot(game, game.offers[i].data, game.offers[i].level)[0]
			if value > best:
				best = value
				pick = i
		if best < power_of(game, list_of(game)) and game.rolls > 0:
			game.reroll()
			return
		game.take_offer(pick)
	if not game.hand.is_empty():
		var spot := best_spot(game, game.hand.data, game.hand.level)
		if spot[0] < power_of(game, list_of(game)):
			game.drop_hand()
		else:
			game.place(spot[1])
	elif game.quiet and not game.bodies.is_empty():
		game.catch_body(game.bodies[0])
