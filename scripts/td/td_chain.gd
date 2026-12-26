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
	var charm := false
	var brews: Array[String] = []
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
			Act.SPELL:
				var blow := charge * body.damage * force * with * times * float(TdSpells.CROWD.get(body.id, 1.0)) * p.spell_mult() * (1.0 + game.favor_share(body))
				# Ustalaşan büyü yayılır ya da bir hedef daha bulur.
				total += blow * (1.4 if level >= 3 else 1.0)
				charm = not body.is_fused()
				if body.id not in brews:
					brews.append(body.id)
			Act.CARGO:
				total += charge * 0.8 * soft * (1.8 if level >= 3 else 1.0)
			Act.MATTER:
				var keeper := body.vein == TdFloorData.Vein.KEEPER
				total += charge * body.damage * force * with * times * float(TdMatter.CROWD.get(body.id, 2.0)) * (1.2 if level >= 3 else 1.0) * maxf(p.spell_mult(), game.matter.bulk() if keeper else 1.0) * (1.0 + game.favor_share(body)) * (TdSpells.CHARM_GAIN if charm else 1.0)
				charm = false
				guard += (0.18 if body.is_final() else 0.12) * soft if keeper else 0.0
				match body.id:
					"demlik":
						var gain := maxf(brew, (0.42 if level >= 3 else 0.3) * soft)
						charge *= (1.0 + gain) / (1.0 + brew)
						brew = gain
						boost = maxf(boost, 1.0 + (0.7 if level >= 3 else 0.5) * soft)
					"cuzdan":
						charge += TdGame.BASE_CHARGE * p.mult("hasar") * 0.35 * soft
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
				if charm:
					crowd *= TdSpells.CHARM_GAIN
					charm = false
				if level >= 2:
					crowd *= TdSpells.CHARM_GAIN
				if level >= 3:
					crowd *= TdMatter.EVOLVED.get(act, 1.0)
				# Çift Gören Halü üstündekini de uydurur.
				if who.act == Act.ECHO and level >= 3 and i + 1 < chain.size() and (chain[i + 1][0] as TdFloorData).act not in TdGame.GANG:
					crowd *= 1.7
				total += charge * body.damage * force * with * times * crowd * p.mult("hasar_" + body.id) * (1.0 + game.favor_share(body))
				if act == Act.RUSH:
					pace = maxf(pace, 1.0 + body.power * soft * p.mult("slop_guc"))
		if act in TdGame.GANG and level >= 2 and not who.evo_titles.is_empty():
			charm = true
			if level >= 3:
				total += charge * float(TdMatter.JABS.get(act, 0.0)) * force * 1.6 * p.mult("slop_guc" if body.is_slop() else "cay")
		charge *= 1.0 + game.climb_share()
		var pair := TdProgress.combo((chain[i - 1][0] as TdFloorData).id, who.id) if i > 0 else null
		if pair != null:
			charge *= 1.0 + pair.power
	track.append(charge * p.mult("cevap"))
	total += charge * p.mult("cevap") * (1.0 + p.total("cevap_ek"))
	# Farklı elementler buluştukça tepkime çıkar.
	total *= 1.0 + 0.12 * clampi(brews.size() - 1, 0, 2)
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
		var chain := with(game, item, level, at)
		var value := power_of(game, chain)
		# Yan yana gelince kaynaşacaksa kaynaşmış hali sayılır.
		for i in chain.size() - 1:
			var made := TdSpells.blend(chain[i][0], chain[i + 1][0])
			if made != null and not TdSpells.raw(made, chain[i][1], chain[i + 1][1]):
				var mixed := chain.duplicate()
				mixed[i] = [made, maxi(chain[i][1], chain[i + 1][1])]
				mixed.remove_at(i + 1)
				value = maxf(value, power_of(game, mixed) * 1.1)
		# Birleştirme can da verir, eşit durumda o seçilir.
		if game.partner(at, item.id, level) >= 0:
			value *= 1.05
		if value > best:
			best = value
			spot = at
	return [best, spot]


# Dolu kulede az kayıp göze alınır: boşalan yere yeni kat gelir.
static func _worth_fusing(game: TdGame, at: int) -> bool:
	var chain := list_of(game)
	var before := power_of(game, chain)
	var made := game.spells.seam(at)
	var level := maxi(chain[at][1], chain[at + 1][1])
	chain[at] = [made, level]
	chain.remove_at(at + 1)
	return power_of(game, chain) > before * (0.9 if game.floors.size() >= game.roof() else 1.0)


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
	if game.hand.is_empty():
		for i in game.floors.size() - 1:
			if game.spells.seam(i) != null and _worth_fusing(game, i):
				game.spells.fuse(i)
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
			# Dolu kulede daha zayıf katı atmak yerine en kalabalık açık kanadı koru.
			var left := game.rebound.crowd(-1)
			var right := game.rebound.crowd(1)
			for enemy in game._queue if game.wait_left <= 0.0 else game.forecast():
				if enemy.data.quirk != TdEnemyData.Trait.FLY:
					if enemy.side < 0:
						left += 1
					else:
						right += 1
			var first := -1 if left > right else 1
			if not game.barricade.place(first) and not game.barricade.place(-first):
				game.drop_hand()
		else:
			game.place(spot[1])
	elif game.quiet and not game.bodies.is_empty():
		game.catch_body(game.bodies[0])
