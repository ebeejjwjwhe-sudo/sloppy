class_name TdSpells
extends RefCounted
## Çöpten element. Üç iş birden: element katları büyü atar, ÜSTLERİNDEKİ silahı ısıtır (o silah o elementle vurur)
## ve iki element katı istenirse tek büyü katına KAYNAŞIR (malzemeler: TdFloorData.ingredients).
## Slopun üstünde iki element buluşunca TEPKİME olur. Hangi elementin neye değdiği önemlidir, hasar sayısından çok sıra kazandırır.
## Hedef önceliği de buradadır: bütün kulenin ve istenirse tek tek katların.

const FIRE := "rezistans"
const WATER := "damacana"
const SHOCK := "aku"
const COLD := "dondurucu"
const ACID := "asit"
const PULL := "miknatis"
const BASE := [FIRE, WATER, SHOCK, COLD, ACID, PULL]
const WORD := {FIRE: "ALEV", WATER: "SU", SHOCK: "ELEKTRİK", COLD: "BUZ", ACID: "ASİT", PULL: "ÇEKİM"}
## Bir turda altı elementin üçü çıkar: her tur başka tarif denenir. Her üçlüde en az iki kaynaşma vardır.
const DECKS := [
	[FIRE, WATER, SHOCK], [WATER, SHOCK, PULL], [COLD, WATER, ACID], [FIRE, PULL, SHOCK], [WATER, ACID, PULL],
	[COLD, ACID, PULL], [FIRE, WATER, COLD], [ACID, WATER, SHOCK], [FIRE, PULL, ACID], [COLD, WATER, FIRE],
]
## İlk turun üçlüsü sabit: su + elektrik + ateş en kolay anlaşılanıdır.
const LASTS := {FIRE: 3.5, WATER: 4.5, SHOCK: 0.6, COLD: 2.6, ACID: 5.0}
## Aynı slopta iki tepkime arası.
const REST := 0.7
## Denge hesabı (TdChain) için: bir vuruş ortalama kaç slopluk iş yapar.
const CROWD := {FIRE: 1.15, WATER: 1.7, SHOCK: 1.5, COLD: 0.95, ACID: 0.95, PULL: 0.9,
	"kazan": 1.6, "bobin": 1.6, "ark": 1.2, "dolu": 1.5, "termit": 1.2, "ray": 1.6, "pas": 1.4, "azot": 1.2, "sis": 1.6}
## Isınan silahın tahmini kazancı.
const CHARM_GAIN := 1.18

enum Aim { NEAR, CASTER, TANK, CROWD }
const AIM_WORDS := ["YAKIN", "BÜYÜCÜ", "TANK", "SÜRÜ"]
const AIM_TINTS := [RetroUI.STICKER, RetroUI.SHIELD_BLUE, RetroUI.ACCENT_RED, RetroUI.ACCENT_AMBER]

var game: TdGame
var fx := TdSpellFx.new()
var deck: Array = []
## Kulenin önceliği ve ona uymayan katlar (kat adı -> Aim). Kat sökülüp takılsa da unutulmaz.
var aim := Aim.NEAR
var aims: Dictionary[String, int] = {}
## O an vuran silahın taşıdığı element. hit() okur, iş bitince boşalır.
var charm := ""
# Yeni yazılan tepkimeler: söz -> kalan süre. Kalabalıkta aynı söz üst üste yığılmasın.
var _shouts: Dictionary[String, float] = {}


func reset() -> void:
	_shouts.clear()
	fx.reset()
	aims.clear()
	charm = ""


func deal() -> void:
	deck = DECKS[0] if game.progress.runs == 0 else DECKS.pick_random()


# ---------------------------------------------------------------- hedef

func aim_of(id: String) -> Aim:
	return aims.get(id, aim) as Aim


func cycle(step := 1) -> void:
	aim = posmod(aim + step, Aim.size()) as Aim
	game.changed.emit()


## Tek katın önceliği: kuleninki > yakın > büyücü > tank > sürü > yine kuleninki.
func cycle_floor(floor_: TdFloor) -> void:
	var next: int = aims.get(floor_.data.id, -1) + 1
	if next >= Aim.size():
		aims.erase(floor_.data.id)
	else:
		aims[floor_.data.id] = next
	game.puff(game.floor_point(floor_) + Vector2(0, -16), "HEDEF: " + (AIM_WORDS[next] if next < Aim.size() else "KULEYE UY"), RetroUI.ACCENT_AMBER, 0.9)
	game.cue("grab")


## Küçük olan önce vurulur. Aranan türden slop yoksa sıra kendiliğinden en yakına döner.
func rank(foe: TdEnemy, mode: Aim) -> float:
	var near := foe.remaining() - foe.row * 9.0 - 60.0 * int(foe.is_flying())
	match mode:
		Aim.CASTER:
			if foe.is_ranged() or foe.data.id == "kaynakci" or foe.data.quirk == TdEnemyData.Trait.HEAL:
				near -= 1000.0 + 400.0 * int(foe.charging > 0.0)
		Aim.TANK:
			if foe.data.weight >= 0.6 or foe.data.quirk in [TdEnemyData.Trait.ARMOR, TdEnemyData.Trait.CARRIER]:
				near -= 1000.0
		Aim.CROWD:
			for other in game.enemies:
				if other.alive and other.position.distance_squared_to(foe.position) < 2300.0:
					near -= 45.0
	return near


# ---------------------------------------------------------------- büyüler

func tick(delta: float) -> void:
	for word: String in _shouts.keys():
		_shouts[word] -= delta
		if _shouts[word] <= 0.0:
			_shouts.erase(word)
	for foe: TdEnemy in game.enemies.duplicate():
		if not foe.alive:
			continue
		foe.react_rest = maxf(0.0, foe.react_rest - delta)
		if foe.burning > 0.0:
			foe.burn_beat -= delta
			if foe.burn_beat <= 0.0:
				foe.burn_beat += 0.5
				game.hit(foe, foe.burn_power * 0.5, FIRE, false)
				if foe.alive and foe.burning <= delta:
					foe.burn_power = 0.0


## Bir element katının işi. power: bu vuruşun gücü.
func cast(who: TdFloorData, floor_: TdFloor, from: Vector2, power: float, pulse: Dictionary) -> void:
	var master := floor_.is_master()
	var found := game.targets(1, false, who.id)
	if who.id in BASE:
		pulse.charm = who.id
	if found.is_empty():
		return
	var first := found[0]
	var spot := first.position
	var struck: Array[TdEnemy] = []
	match who.id:
		FIRE:
			struck = near(spot, 34.0) if master else found
			_strike(struck, [FIRE], power * 0.62, who.id)
		WATER:
			struck = near(spot, 58.0 if master else 40.0)
			_strike(struck, [WATER], power, who.id)
		SHOCK:
			struck = hops(first, 3 if master or first.soaked > 0.0 else 1)
			_strike(struck, [SHOCK], power * 0.9, who.id)
		COLD:
			struck = game.targets(2 if master else 1, false, who.id)
			_strike(struck, [COLD], power, who.id)
		ACID:
			struck = near(spot, 42.0) if master else found
			_strike(struck, [ACID], power, who.id)
		PULL:
			struck = near(spot, 125.0 if master else 88.0)
			gather(struck, first)
			_strike(struck, [PULL], power * 0.4, who.id)
		"kazan":
			struck = near(spot, 72.0 if master else 54.0)
			_strike(struck, [WATER], power * 0.75, who.id)
			for foe in struck:
				if foe.alive:
					foe.shove(24.0 if master else 16.0)
		"bobin":
			struck = hops(first, 5 if master else 3)
			_strike(struck, [WATER, SHOCK], power * 0.55, who.id)
		"ark":
			struck = game.targets(2 if master else 1, false, who.id)
			_strike(struck, [FIRE], power * 0.7, who.id)
			for foe in struck:
				foe.shocked = maxf(foe.shocked, 0.5)
		"dolu":
			struck = near(spot, 68.0 if master else 48.0)
			_strike(struck, [WATER, COLD], power * 0.62, who.id)
		"termit":
			struck = near(spot, 44.0) if master else found
			# Önce zırh erir, alev açık metale değer.
			for foe in struck:
				foe.corroded = maxf(foe.corroded, LASTS[ACID])
			_strike(struck, [FIRE], power * 0.7, who.id)
		"ray":
			struck = row(first, 6 if master else 4)
			_strike(struck, [SHOCK], power * 0.6, who.id)
		"pas":
			struck = near(spot, 112.0 if master else 80.0)
			gather(struck, first)
			_strike(struck, [ACID], power * 0.55, who.id)
		"azot":
			struck = game.targets(3 if master else 1, false, who.id)
			_strike(struck, [ACID, COLD], power, who.id)
		"sis":
			struck = near(spot, 82.0 if master else 58.0)
			_strike(struck, [WATER, ACID], power * 0.55, who.id)
	if not game.quiet:
		_show(who, floor_, from, spot, struck)


func _show(who: TdFloorData, floor_: TdFloor, from: Vector2, spot: Vector2, struck: Array[TdEnemy]) -> void:
	var last := from
	match who.id:
		SHOCK, "bobin":
			for foe in struck:
				fx.fire(who.id, last, foe.position, who.tint, floor_.level)
				last = foe.position
			AudioManager.play_electric_zap(maxi(0, struck.size() - 1))
		"ray":
			var end := Vector2(TdGame.CENTER + signf(spot.x - TdGame.CENTER) * 300.0, spot.y)
			fx.fire(who.id, from, end, who.tint, floor_.level)
			AudioManager.play_electric_zap(2)
		FIRE, COLD, "azot", "ark", "termit":
			for foe in struck:
				fx.fire(who.id, from, foe.position, who.tint, floor_.level)
			game.cue("boom" if who.id in ["ark", "termit"] else "hit")
		_:
			fx.fire(who.id, from, spot, who.tint, floor_.level)
			game.cue("fan" if who.id in ["kazan", "dolu"] else ("yapis" if who.id == PULL else "splat"))


func _strike(list: Array[TdEnemy], elements: Array, power: float, source: String) -> void:
	for foe in list:
		for element: String in elements:
			if foe.alive:
				touch(foe, element, power)
		if foe.alive:
			game.hit(foe, power, source)


## Ana hedef her zaman listededir, kalabalıkta da.
func near(spot: Vector2, radius: float) -> Array[TdEnemy]:
	return game.enemies_near(spot, radius)


## Elektriğin yolu: ıslak sloplar önce, sonra en yakın.
func hops(first: TdEnemy, count: int) -> Array[TdEnemy]:
	var path: Array[TdEnemy] = [first]
	while path.size() < count:
		var best: TdEnemy
		var least := INF
		for foe in game.enemies:
			if not foe.alive or foe in path:
				continue
			var gap := foe.position.distance_to(path[-1].position)
			if gap < 105.0 and gap - 80.0 * int(foe.soaked > 0.0) < least:
				least = gap - 80.0 * int(foe.soaked > 0.0)
				best = foe
		if best == null:
			break
		path.append(best)
	return path


## Ray'in yolu: hedefin kanadında, aynı boyda duranlar.
func row(first: TdEnemy, count: int) -> Array[TdEnemy]:
	var line: Array[TdEnemy] = [first]
	for foe in game.enemies:
		if line.size() >= count:
			break
		if foe.alive and foe != first and signf(foe.position.x - TdGame.CENTER) == signf(first.position.x - TdGame.CENTER) and absf(foe.position.y - first.position.y) < 26.0:
			line.append(foe)
	return line


## Mıknatıs: yürüyenler hedefin yanına toplanır ve üstündeki element onlara BULAŞIR.
func gather(list: Array[TdEnemy], first: TdEnemy) -> void:
	var spread := false
	for foe in list:
		if foe == first or not foe.alive:
			continue
		if foe.mode == TdEnemy.Mode.WALK and foe.side == first.side and not foe.is_boss():
			var way := (first.position.x - foe.position.x) * (1.0 - foe.data.weight) * 0.55
			foe.position.x += clampf(way, -46.0, 46.0)
		for part: StringName in [&"soaked", &"burning", &"corroded", &"chilled"]:
			if first.get(part) > 0.5 and foe.get(part) <= 0.0:
				foe.set(part, first.get(part) * 0.7)
				spread = true
				if part == &"burning":
					foe.burn_power = first.burn_power * 0.7
	if spread:
		_found("bulasti", first.position, "BULAŞTI!", RetroUI.ACCENT_GREEN)


# ---------------------------------------------------------------- tepkimeler

## Slopa bir element değer. Üstündeki elementle buluşursa ikisi de harcanır ve tepkime olur.
func touch(foe: TdEnemy, element: String, power: float) -> void:
	if not foe.alive or element.is_empty():
		return
	# Evrimli silah iki element birden taşıyabilir: "rezistans+aku".
	if element.contains("+"):
		for part in element.split("+"):
			touch(foe, part, power)
		return
	if foe.react_rest <= 0.0 and _react(foe, element, power):
		foe.react_rest = REST
		return
	match element:
		WATER:
			foe.soaked = LASTS[WATER]
		FIRE:
			foe.burning = LASTS[FIRE]
			foe.burn_power = maxf(foe.burn_power, power * 0.3)
		COLD:
			foe.chilled = LASTS[COLD]
			foe.slow(0.4, LASTS[COLD])
		ACID:
			foe.corroded = LASTS[ACID]
		SHOCK:
			# Hazırlanan atışı keser (TdThreats).
			foe.shocked = maxf(foe.shocked, 0.2 if foe.is_boss() else LASTS[SHOCK])


func _react(foe: TdEnemy, element: String, power: float) -> bool:
	var at := foe.position
	if (element == SHOCK and foe.soaked > 0.0) or (element == WATER and foe.shocked > 0.0):
		var path := hops(foe, 4)
		foe.shocked = 0.6
		for other in path:
			if other.alive and (other == foe or other.soaked > 0.0):
				other.soaked = 0.0
				other.stun(0.4)
				if other != foe and not game.quiet:
					fx.fire(SHOCK, at, other.position, RetroUI.SHIELD_BLUE, 2)
				game.hit(other, power * 0.9, "tepki")
		return _found("carpti", at, "ÇARPILDI!", RetroUI.ACCENT_AMBER)
	if (element == COLD and foe.soaked > 0.0) or (element == WATER and foe.chilled > 0.0):
		foe.soaked = 0.0
		foe.chilled = LASTS[COLD]
		foe.slow(0.5, LASTS[COLD])
		foe.stun(1.3)
		game.hit(foe, power * 0.5, "tepki")
		return _found("dondu", at, "BUZ KESTİ!", RetroUI.SHIELD_BLUE)
	if (element == COLD and foe.burning > 0.0) or (element == FIRE and foe.chilled > 0.0):
		# Isı şoku: tankın derdine kart değil sıra çare olur. Canın payı kadar vurur, gücün katıyla sınırlı.
		var heavy := foe.data.weight >= 0.6 and not foe.is_boss()
		foe.burning = 0.0
		foe.chilled = 0.0
		foe.corroded = LASTS[ACID]
		game.hit(foe, minf(power * (14.0 if heavy else 5.0), foe.max_hp * (0.02 if foe.is_boss() else 0.16)) + power * 0.5, "tepki")
		return _found("catladi", at, "ÇATLADI!", RetroUI.STICKER)
	if (element == FIRE and foe.soaked > 0.0) or (element == WATER and foe.burning > 0.0):
		foe.soaked = 0.0
		foe.burning = 0.0
		for other in near(at, 48.0):
			game.hit(other, power * 0.55, "tepki")
			if other.alive:
				other.shove(15.0)
		game.wave_ring(at, 48.0, RetroUI.STICKER)
		return _found("buhar", at, "BUHARLAŞTI!", RetroUI.STICKER)
	if (element == FIRE and foe.corroded > 0.0) or (element == ACID and foe.burning > 0.0):
		foe.burning = 0.0
		for other in near(at, 52.0):
			other.corroded = maxf(other.corroded, 2.5)
			game.hit(other, power * 0.7, "tepki")
		game.wave_ring(at, 52.0, RetroUI.ACCENT_GREEN)
		return _found("zehir", at, "ZEHİRLİ ALEV!", RetroUI.ACCENT_GREEN)
	if (element == SHOCK and foe.corroded > 0.0) or (element == ACID and foe.shocked > 0.0):
		foe.shocked = 0.6
		game.hit(foe, power * 1.5, "tepki")
		return _found("pil", at, "PİL PATLADI!", RetroUI.ACCENT_AMBER)
	return false


# Tepkimeyi yazar. İlk bulunuşu bir kez Hurda verir.
func _found(id: String, at: Vector2, word: String, tint: Color) -> bool:
	game.run.reacts += 1
	if not _shouts.has(word):
		game.puff(at + Vector2(0, -26 - 12 * _shouts.size()), word, tint, 0.75)
		_shouts[word] = 0.8
	_learn(id, at, word.trim_suffix("!"))
	return true


func _learn(id: String, at: Vector2, words: String) -> void:
	if id in game.progress.recipes:
		return
	game.progress.recipes.append(id)
	game._earn_scrap(10.0 * (game.wave + 1) * game.data.scrap_scale)
	game.wave_ring(at, 60.0, RetroUI.ACCENT_AMBER)
	game.said.emit("", "YENİ TARİF: %s (%d/%d)" % [words, game.progress.recipes.size(), TdProgress.recipe_ids().size()])


# ---------------------------------------------------------------- kaynaştırma

const VEIN_IDS := ["", "@vuran", "@sacan", "@dayanan"]
const VEIN_WORDS := ["", "VURAN", "SAÇAN", "DAYANAN"]
## Evrimlerin kaynaşması için iki kat da en az bu seviyede olmalı.
const RIPE := 2


## İki kattan çıkan kat, yoksa null. Sıra fark etmez, seviyeye bakmaz. Üç tur vardır:
## element + element, evrimli kat + evrimli kat, kaynaşmış + kaynaşmış (bunda ad değil damar sayılır, her ikili tutar).
static func blend(a: TdFloorData, b: TdFloorData) -> TdFloorData:
	if a == null or b == null or a.is_final() or b.is_final() or a.is_fused() != b.is_fused():
		return null
	var last := a.is_fused()
	if a == b and not last:
		return null
	var x: String = VEIN_IDS[a.vein] if last else a.id
	var y: String = VEIN_IDS[b.vein] if last else b.id
	for item: TdFloorData in TdProgress.pool("floors"):
		if item.is_fused() and item.is_final() == last and ((item.ingredients[0] == x and item.ingredients[1] == y) or (item.ingredients[0] == y and item.ingredients[1] == x)):
			return item
	return null


## Bu ikisi kaynaşır ama daha evrilmedi mi.
static func raw(made: TdFloorData, low: int, high: int) -> bool:
	return made != null and made.act == TdFloorData.Act.MATTER and not made.is_final() and mini(low, high) < RIPE


func seam(at: int) -> TdFloorData:
	if at < 0 or at + 1 >= game.floors.size():
		return null
	var low := game.floors[at]
	var high := game.floors[at + 1]
	var made := blend(low.data, high.data)
	return null if raw(made, low.level, high.level) else made


func seam_point(at: int) -> Vector2:
	return game._leaning(Vector2(TdGame.CENTER + 45.0, TdGame.GROUND - game.floors[at + 1].lift))


func seam_at(point: Vector2) -> int:
	if game.topple < 0.0 and game.hand.is_empty():
		for i in game.floors.size() - 1:
			if point.distance_to(seam_point(i)) < 13.0 and seam(i) != null:
				return i
	return -1


## İki malzeme tek kata iner: yer açılır, ama altındaki elementin silah ısıtması gider. Seçim oyuncunun.
func fuse(at: int) -> bool:
	var made := seam(at)
	if made == null or game.topple >= 0.0:
		return false
	var low := game.floors[at]
	var high := game.floors[at + 1]
	if low.asleep > 0.0 or high.asleep > 0.0:
		return false
	var level := maxi(low.level, high.level)
	var spot := game.floor_point(high)
	game._remove(high)
	game._remove(low)
	game.insert(at, made, level)
	game.run.fusions += 1
	fx.evolve(spot, made.tint)
	game.puff(spot + Vector2(0, -34), ("SON KAYNAŞMA: %s" if made.is_final() else "KAYNAŞTI: %s") % MelezCatalog.upper(made.title), made.tint, 2.0 if made.is_final() else 1.5)
	game.cue("nova")
	game.shake(9.0 if made.is_final() else 4.0, 0.5 if made.is_final() else 0.2)
	if made.is_final():
		game.wave_ring(spot, 150.0, made.tint)
	_learn(made.id, spot, made.title)
	game._find_combos()
	game.changed.emit()
	return true


## Kulede bu katla kaynaşacak malzeme var mı.
func fits(item: TdFloorData) -> bool:
	return game.floors.any(func(floor_: TdFloor) -> bool: return blend(floor_.data, item) != null)


## Vinçte ve eldeyken okunan tek satır.
func hint(item: TdFloorData) -> String:
	if item.act != TdFloorData.Act.SPELL and not item.is_fused():
		# Kuledeki eşiyle hangi maddeye gider; bilmediği tarifin yalnız eşi yazar.
		for floor_ in game.floors:
			var mixed := blend(floor_.data, item)
			if mixed != null:
				return "%s ile kaynaşır: %s\n(ikisi de Sv.2 olunca)" % [floor_.data.title, mixed.title if mixed.id in game.progress.recipes else "???"]
		return ""
	if not item.ingredients.is_empty():
		return item.master_text
	var words := PackedStringArray()
	for id: String in deck:
		var made := blend(item, TdProgress.floor_of(id))
		if made != null:
			words.append("%s = %s" % [TdProgress.floor_of(id).title, made.title if made.id in game.progress.recipes else "???"])
	return "Üstteki silah: %s   +%s" % [WORD[item.id], "\n+".join(words)]


# ---------------------------------------------------------------- çizim

func draw(canvas: Node2D, clock: float) -> void:
	fx.draw(canvas)
	var hover := seam_at(game.aim_point)
	for i in game.floors.size() - 1:
		var made := seam(i)
		if made == null and game.topple < 0.0 and game.hand.is_empty():
			var wish := blend(game.floors[i].data, game.floors[i + 1].data)
			if wish != null:
				_word(canvas, seam_point(i) + Vector2(-4, 4), "+ ikisi Sv.2 olursa kaynaşır", RetroUI.TEXT_DIM.lightened(0.25), 8)
		if made == null or game.topple >= 0.0 or not game.hand.is_empty():
			continue
		var at := seam_point(i)
		var lit := i == hover
		var size := 9.0 + 1.2 * sin(clock * 6.0) + 2.0 * int(lit)
		canvas.draw_line(at - Vector2(18, 0), at, RetroUI.INK_BLACK, 5.0)
		canvas.draw_line(at - Vector2(18, 0), at, made.tint, 2.0)
		canvas.draw_circle(at, size + 2.0, RetroUI.INK_BLACK)
		canvas.draw_circle(at, size, RetroUI.ACCENT_GREEN if lit else RetroUI.ACCENT_AMBER)
		canvas.draw_line(at - Vector2(4, 0), at + Vector2(4, 0), RetroUI.INK_BLACK, 2.5)
		canvas.draw_line(at - Vector2(0, 4), at + Vector2(0, 4), RetroUI.INK_BLACK, 2.5)
		var known := made.id in game.progress.recipes
		_word(canvas, at + Vector2(16, 0 if lit else 4), "KAYNAŞTIR: %s" % (made.title if known else "???") if lit else "KAYNAŞTIR", RetroUI.ACCENT_GREEN if lit else RetroUI.ACCENT_AMBER, 10)
		if lit:
			_word(canvas, at + Vector2(16, 12), made.role if known else "İki kat tek kat olur, yer açılır", RetroUI.STICKER, 8)
	for floor_ in game.floors:
		if aims.has(floor_.data.id) and floor_.asleep <= 0.0 and floor_.mute <= 0.0:
			var mode := aims[floor_.data.id]
			_word(canvas, game.floor_point(floor_) + Vector2(-78, 4), AIM_WORDS[mode], AIM_TINTS[mode], 8)


func _word(canvas: Node2D, at: Vector2, words: String, tint: Color, size: int) -> void:
	canvas.draw_string_outline(RetroUI.TITLE_FONT, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, RetroUI.INK_BLACK)
	canvas.draw_string(RetroUI.TITLE_FONT, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)
