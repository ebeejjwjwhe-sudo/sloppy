class_name TdDraft
extends RefCounted
## Hurdalık girişinde vinç, gelen dalgaya ve oyuncunun kurduğu kuleye bakar.
## Seviye zarları, seçim sayısı ve kart kilitleri TdGame'de kalır.

const Act := TdFloorData.Act
const OPENING := ["fan", "token", "kopekbaligi"]
const AREA := [Act.GUST, Act.SMASH, Act.CHAIN, Act.PUDDLE, Act.BLAST]


static func candidates(game: TdGame) -> Array[TdFloorData]:
	if game.index != 0 or game.wave >= 3:
		return []
	var count := game.offer_count()
	var pool: Array[TdFloorData] = []
	pool.assign(game.shop())
	if pool.size() < count:
		return []
	var last: PackedStringArray = game.run.get("last_draft", PackedStringArray())
	var hand: Array[TdFloorData] = []
	if game.wave == 0 and last.is_empty() and game.progress.runs == 0 and game.progress.levels.is_empty():
		for id: String in OPENING:
			var item := TdProgress.floor_of(id)
			if item in pool:
				hand.append(item)
	if hand.size() != count:
		hand = _deal(game, pool, last, count)
	# Yalnızca bu turda hatırla. Vincin yenilenmesi de yeni bir el sayılır.
	var ids := PackedStringArray()
	for item in hand:
		ids.append(item.id)
	game.run.last_draft = ids
	return hand


static func _deal(game: TdGame, pool: Array[TdFloorData], last: PackedStringArray, count: int) -> Array[TdFloorData]:
	var crowd := false
	for part: Array in game.wave_parts(game.wave):
		if part[0].id == "token" or part[1] >= 10:
			crowd = true
	var attacks: Array[TdFloorData] = []
	var partners: Array[TdFloorData] = []
	var fresh: Array[TdFloorData] = []
	pool.shuffle()
	# Kulede element yokken bir tane mutlaka gelir, varken onunla kaynaşan öne geçer.
	var brews: Array[TdFloorData] = []
	var bare := not game.floors.any(func(floor_: TdFloor) -> bool: return floor_.data.act == Act.SPELL)
	for item in pool:
		if item.act == Act.SPELL and (bare or game.spells.fits(item)):
			brews.append(item)
		if item.damage > 0.0 and (not crowd or item.act in AREA):
			attacks.append(item)
		if item.id not in last:
			fresh.append(item)
		for floor_ in game.floors:
			var other := floor_.data.id
			if floor_.same(item.id, 1) or TdProgress.combo(other, item.id) != null or TdProgress.combo(item.id, other) != null:
				partners.append(item)
				break
	# Bir vuran, bir eş ya da denk kat ve önceki elde olmayan bir seçenek.
	# Dördüncü kanca veya eksik kalan rol için tüm açık katlar adaydır.
	var hand: Array[TdFloorData] = []
	for group: Array in [brews, attacks, partners, fresh]:
		for item: TdFloorData in group:
			if item not in hand and hand.size() < count:
				hand.append(item)
				break
	for item in pool:
		if hand.size() >= count:
			break
		if item not in hand:
			hand.append(item)
	hand.shuffle()
	return hand


static func hint(game: TdGame, item: TdFloorData) -> String:
	if game.index != 0 or game.wave >= 3 or game.floors.is_empty():
		return ""
	for offer in game.offers:
		if offer.data == item:
			for floor_ in game.floors:
				if floor_.same(item.id, offer.level):
					return "Eşinin yanına koy, seviye atla"
			break
	match item.act:
		Act.GUST:
			return "Üste koy, sürüyü geri it"
		Act.TOKEN, Act.TEA:
			return "Dibe koy, üst katları güçlendir"
		Act.RUSH:
			return "Alta koy, daha sık ateş et"
		Act.AGAIN:
			return "Vuranın altına koy, iki kez vur"
		Act.ECHO:
			return "Kopyalayacağın katın üstüne koy"
		Act.SMASH, Act.CHAIN:
			return "Üste koy, kalabalığa nişan al"
	return ""
