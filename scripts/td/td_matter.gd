class_name TdMatter
extends RefCounted
## Evrimler ve özel maddeler. Sv.2'de kat kendi elementini kazanır, Sv.3'te saldırısı değişir (bumerang, hortum, gayzer...).
## Evrimli iki kat özel bir maddeye, kaynaşmış iki kat SON KAYNAŞMAYA iner (tarifler TdSpells.blend). Kaynaşmışların işi cast()'tadır.
## Yol alan saldırılar (Flyer) burada yürür; kalkan ve diken de buradan verilir, tank kurmanın bütün hesabı tek yerde dursun.

const Act := TdFloorData.Act
const Vein := TdFloorData.Vein
## Selfie kalkanı bu aralıkla takar. Tıklamayla ya da overclock ile hızlanmaz.
const SHIELD_EVERY := 4.5
## Bir katta duran en çok kalkan ve kırılan kalkanın ısırıkları savuşturduğu süre.
const MOST_SHIELD := 3
const SAFE := 0.6
const MOST_FLYERS := 46
## Denge hesabı (TdChain): kaynaşmışın bir vuruşu ortalama kaç slopluk iş yapar.
const CROWD := {"karanlik": 2.7, "kirkayak": 5.6, "gunes": 3.6, "cuzdan": 0.8, "haciz": 2.0, "kopeknado": 6.5, "toplanti": 4.6, "recel": 4.2, "ruya": 3.4, "nukleer": 0.75,
	"kutukguzeli": 2.4, "demlik": 2.6, "kale": 4.0, "surat": 2.8, "kiyamet": 5.0, "kusan": 3.6, "yumruk": 1.6, "bulamac": 4.2, "yosun": 3.6, "muteahhit": 3.2}
## Saldırısı değişen Sv.3 katın eskisine göre kazancı. Destekler vurmaya başlar: şarjın katı.
const EVOLVED := {Act.SLIPPER: 1.45, Act.GUST: 1.7, Act.SMASH: 1.5, Act.CHAIN: 1.5, Act.PUDDLE: 1.5, Act.SNIPE: 1.7, Act.BLAST: 1.7, Act.BEAM: 1.5, Act.BOMBS: 1.25, Act.RUSH: 1.9}
const JABS := {Act.TEA: 0.45, Act.TOKEN: 0.3, Act.AGAIN: 0.8, Act.CARGO: 0.9, Act.WALL: 0.9}

enum Move { BOOM, PIERCE, TWIST, HOLE, FALL }


class Flyer:
	var move := Move.PIERCE
	var look := ""
	var at := Vector2.ZERO
	var way := Vector2.RIGHT
	var speed := 300.0
	var reach := 200.0
	var gone := 0.0
	var radius := 16.0
	## Doluysa yerden giden kutu: boyu bu kadar.
	var tall := 0.0
	var power := 0.0
	var source := ""
	var element := ""
	var stuns := 0.0
	var pull := 0.0
	var share := 0.0
	var back := false
	var life := 1.0
	var beat := 0.0
	var tint := Color.WHITE
	var struck: Dictionary[int, bool] = {}
	## İnince macun bırakır / çevreye sıçrar.
	var sticky := false
	var spin := 0.0


var game: TdGame
var _flyers: Array[Flyer] = []


func reset() -> void:
	_flyers.clear()


static func tint_of(element: String) -> Color:
	var who := TdProgress.floor_of(element.get_slice("+", element.get_slice_count("+") - 1))
	return who.tint if who != null else Color.WHITE


## Kat bu seviyede kendi elementini taşıyor mu.
static func own(who: TdFloorData, level: int) -> String:
	return who.element if who.act == Act.MATTER or (level >= 2 and not who.evo_titles.is_empty()) else ""


## Alttan gelen element ile katın kendisininki birleşir: tek vuruşta tepkime çıkar.
static func mix(below: String, mine: String) -> String:
	if below.is_empty() or mine.is_empty():
		return below + mine
	return below if mine in below.split("+") else below + "+" + mine


## Dayanıklılık kartları tank katlarını sert de vurdurur.
func bulk() -> float:
	return pow(game.progress.mult("kule_can"), 0.3)


# ---------------------------------------------------------------- yol alan saldırılar

func throw(move: Move, look: String, from: Vector2, way: Vector2, power: float, source: String, element: String) -> Flyer:
	if _flyers.size() >= MOST_FLYERS:
		_flyers.pop_front()
	var f := Flyer.new()
	f.move = move
	f.look = look
	f.at = from
	f.way = way
	f.power = power
	f.source = source
	f.element = element
	f.tint = TdProgress.floor_of(source).tint
	_flyers.append(f)
	return f


## Hedefe gider, onu aşar, kuleye döner. İki yolda da değdiğine vurur.
func boomerang(look: String, from: Vector2, foe: TdEnemy, power: float, source: String, element: String, radius := 15.0) -> Flyer:
	var f := throw(Move.BOOM, look, from, from.direction_to(foe.position), power, source, element)
	f.speed = 430.0
	f.radius = radius
	f.reach = maxf(170.0, from.distance_to(foe.position) + 46.0)
	return f


## Yerden giden ve önüne geleni ezen: sarsıntı, tren, torpido.
func roll(look: String, side: int, power: float, source: String, element: String, from := 24.0, reach := 300.0) -> Flyer:
	var f := throw(Move.PIERCE, look, Vector2(TdGame.CENTER + side * from, TdGame.GROUND - 16.0), Vector2(side, 0), power, source, element)
	f.speed = 330.0
	f.radius = 20.0
	f.tall = 44.0
	f.reach = reach
	return f


func tornado(look: String, side: int, power: float, source: String, element: String, radius: float) -> void:
	# Aynı kanatta ikinci hortum açılmaz, dönen beslenir: ne kadar sık prompt gelirse o kadar uzun döner.
	for f in _flyers:
		if f.move == Move.TWIST and f.source == source and signf(f.way.x) == side and f.life > 0.0 and f.gone < 90.0:
			f.power = maxf(f.power, power)
			f.life = minf(2.4, f.life + 0.5)
			return
	var f := throw(Move.TWIST, look, Vector2(TdGame.CENTER + side * 40.0, TdGame.GROUND - 24.0), Vector2(side, 0), power, source, element)
	f.speed = 85.0
	f.radius = radius
	f.tall = 62.0
	f.life = 2.2


func drop(look: String, spot: Vector2, power: float, radius: float, source: String, element: String, stuns := 0.0, delay := 0.0) -> Flyer:
	var f := throw(Move.FALL, look, Vector2(spot.x, minf(spot.y - 150.0, 90.0) - delay * 420.0), Vector2.DOWN, power, source, element)
	f.speed = 420.0
	f.reach = spot.y - f.at.y
	f.radius = radius
	f.stuns = stuns
	return f


## Patlamanın çevreye sıçrayan parçaları.
func scatter(at: Vector2, count: int, power: float, radius: float, source: String, element: String) -> void:
	for i in count:
		var spot := Vector2(at.x + (i - (count - 1) * 0.5) * radius * 1.5, minf(at.y, TdGame.GROUND - 12.0))
		drop("kivilcim", spot, power, radius, source, element, 0.0, 0.05 * i)


func tick(delta: float) -> void:
	for f: Flyer in _flyers.duplicate():
		_fly(f, delta)
		if game.phase != TdGame.Phase.PLAY:
			return
	_flyers = _flyers.filter(func(f: Flyer) -> bool: return f.life > 0.0)


func _fly(f: Flyer, delta: float) -> void:
	f.spin += delta
	match f.move:
		Move.HOLE:
			f.life -= delta
			f.beat -= delta
			for foe in game.enemies_near(f.at, f.radius):
				if foe.mode == TdEnemy.Mode.WALK and not foe.is_boss():
					foe.position.x += clampf(f.at.x - foe.position.x, -1.0, 1.0) * 60.0 * delta
			if f.beat <= 0.0:
				f.beat += 0.2
				for foe in game.enemies_near(f.at, f.radius):
					# Tankı canının payı eritir; Boss'ta pay küçüktür.
					_strike(f, foe, f.power + minf(f.power * 6.0, foe.max_hp * f.share * (0.12 if foe.is_boss() else 1.0)))
			return
		Move.TWIST:
			f.life -= delta
			f.gone += f.speed * delta
			f.at.x += f.way.x * f.speed * delta * (0.35 if f.gone > 130.0 else 1.0)
			f.beat -= delta
			if f.beat <= 0.0:
				f.beat += 0.32
				for foe in _under(f):
					_strike(f, foe, f.power)
					if foe.alive and not foe.is_boss():
						foe.shove(9.0)
			return
	var step := f.speed * delta
	f.at += f.way * step
	f.gone += step
	if f.move == Move.FALL:
		if f.gone >= f.reach:
			f.life = 0.0
			game.spells.charm = f.element
			game.explode(f.at, f.radius, f.power, f.stuns, f.source)
			if f.sticky:
				game._pour(1 if f.at.x > TdGame.CENTER else -1, 34.0, 2.6, f.power * 0.7, 0.4)
			game.spells.charm = ""
		return
	f.at.y = minf(f.at.y, TdGame.GROUND - 10.0)
	for foe in _under(f):
		var id := foe.get_instance_id()
		if not f.struck.has(id):
			f.struck[id] = true
			if f.pull != 0.0 and foe.mode == TdEnemy.Mode.WALK and not foe.is_boss():
				foe.position.x += f.pull * f.way.x * (1.0 - foe.data.weight)
			_strike(f, foe, f.power)
	if f.move == Move.BOOM and not f.back and f.gone >= f.reach:
		f.back = true
		f.gone = 0.0
		f.struck.clear()
	elif f.gone >= f.reach:
		f.life = 0.0
	if f.move == Move.BOOM and f.back:
		var home := Vector2(TdGame.CENTER, TdGame.GROUND - game.height() * 0.5)
		f.way = f.at.direction_to(home)
		f.reach = f.gone + f.at.distance_to(home)
		if f.at.distance_to(home) < 18.0:
			f.life = 0.0


func _under(f: Flyer) -> Array[TdEnemy]:
	if f.tall <= 0.0:
		return game.enemies_near(f.at, f.radius)
	var found: Array[TdEnemy] = []
	for foe in game.enemies:
		if foe.alive and absf(foe.position.x - f.at.x) < f.radius + foe.data.radius * 0.5 and foe.position.y > TdGame.GROUND - f.tall - foe.half():
			found.append(foe)
	return found


func _strike(f: Flyer, foe: TdEnemy, power: float) -> void:
	if f.stuns > 0.0:
		foe.stun(f.stuns)
	game.spells.charm = f.element
	# Trenin altında ağır olan daha çok ezilir.
	game.hit(foe, power * (2.0 if f.source == "haciz" and foe.data.weight >= 0.6 else 1.0), f.source)
	game.spells.charm = ""


# ---------------------------------------------------------------- Sv.3 destek katları da vurur

## Desteğin kendi vuruşu: şarjın payı kadar.
func jab(who: TdFloorData, floor_: TdFloor, pulse: Dictionary) -> float:
	var p := game.progress
	return pulse.charge * float(JABS[who.act]) * floor_.force() * p.mult("slop_guc" if who.is_slop() else "cay") * (bulk() if who.act == Act.WALL else 1.0)


## Kalabalık olan kanat.
func busy_side() -> int:
	var sum := 0
	for foe in game.enemies:
		if foe.alive:
			sum += 1 if foe.position.x > TdGame.CENTER else -1
	return 1 if sum >= 0 else -1


## Işının çizgisindekiler: hedefi deler, arkasına da değer.
func along(from: Vector2, to: Vector2, width := 17.0) -> Array[TdEnemy]:
	var way := from.direction_to(to)
	var found: Array[TdEnemy] = []
	for foe in game.enemies:
		if foe.alive and way.dot(foe.position - from) > 0.0 and absf(way.cross(foe.position - from)) < width + foe.data.radius * 0.4:
			found.append(foe)
	return found


func ray(from: Vector2, foe: TdEnemy, power: float, source: String, tint: Color, width: float) -> void:
	var end := from + from.direction_to(foe.position) * maxf(300.0, from.distance_to(foe.position) + 30.0)
	if end.y > TdGame.GROUND:
		end = from.lerp(end, (TdGame.GROUND - from.y) / maxf(1.0, end.y - from.y))
	game._beam(from, end, tint, width)
	for other in along(from, foe.position):
		game.hit(other, power, source)


# ---------------------------------------------------------------- tank kurmak: kalkan, diken, onarım

func _keeps(floor_: TdFloor, ids: Array) -> bool:
	return floor_.asleep <= 0.0 and floor_.mute <= 0.0 and (floor_.data.id in ids or (floor_.data.act == Act.FILTER and "filtre" in ids))


## Kalkan zamanla gelir: en yaralı ve kalkanı az olan kata.
func tend(floor_: TdFloor, delta: float) -> void:
	if not _keeps(floor_, ["filtre", "kutukguzeli", "surat", "muteahhit"]) or game.wait_left > 0.0:
		return
	floor_.knit += delta
	# Ayna Selfie sık takar: tank kasan kule kalkanla yaşar.
	var every := SHIELD_EVERY * (0.6 if floor_.data.act == Act.FILTER and floor_.is_master() else 1.0) * (0.5 if floor_.data.id == "muteahhit" and floor_.is_master() else 1.0)
	if floor_.knit < every:
		return
	floor_.knit = 0.0
	if floor_.data.id == "muteahhit":
		for other in game.floors:
			shield(other, 1)
		return
	var count := 1 + int(floor_.is_master())
	for i in count:
		var pick: TdFloor = null
		for other in game.floors:
			if other.shield < MOST_SHIELD and (pick == null or other.hp / other.max_hp + other.shield < pick.hp / pick.max_hp + pick.shield):
				pick = other
		if pick != null:
			shield(pick, 1 + int(floor_.data.act == Act.FILTER and floor_.soft() * game.progress.mult("slop_guc") >= 2.0))


func shield(floor_: TdFloor, count: int) -> void:
	floor_.shield = mini(MOST_SHIELD, floor_.shield + count)
	floor_.shine = 0.4


func heal(share: float) -> void:
	for floor_ in game.floors:
		floor_.hp = minf(floor_.max_hp, floor_.hp + floor_.max_hp * share)


## Kalkan kırıldı: kat kısa süre ısırılmaz, evrimli Selfie ısıranı dondurur, sonra misliyle yansıtır.
func shield_broke(floor_: TdFloor, foe: TdEnemy) -> void:
	floor_.safe = SAFE
	var best := 0
	var force := 0.0
	for other in game.floors:
		if _keeps(other, ["filtre", "kutukguzeli", "surat", "muteahhit"]):
			best = maxi(best, 3 if other.data.is_fused() else other.level)
			force = maxf(force, other.force() * (2.4 if other.data.is_fused() else 1.0))
	if best < 2:
		return
	game.puff(foe.position + Vector2(0, -16), "YANSIDI!" if best >= 3 else "DONDU!", RetroUI.SHIELD_BLUE, 0.6)
	for other in game.enemies_near(foe.position, 34.0):
		other.stun(0.5)
		game.spells.charm = TdSpells.COLD
		game.hit(other, game.base_charge() * force * bulk() * (3.6 if best >= 3 else 0.9), "filtre")
		game.spells.charm = ""


## Köz Kütük: onu ya da komşusunu ısıran yanar.
func thorns(at: int, foe: TdEnemy) -> void:
	var force := 0.0
	var source := ""
	for next: int in range(maxi(0, at - 1), mini(game.floors.size(), at + 2)):
		var other := game.floors[next]
		if _keeps(other, ["kutukguzeli", "kale", "muteahhit"]) or (other.data.act == Act.WALL and other.level >= 2 and other.mute <= 0.0):
			var f := other.force() * (1.0 if other.data.act == Act.WALL else 2.2)
			if f > force:
				force = f
				source = other.data.id
	if force > 0.0 and foe.alive:
		game.spells.charm = TdSpells.FIRE
		game.hit(foe, game.base_charge() * 1.3 * force * bulk(), source)
		game.spells.charm = ""


# ---------------------------------------------------------------- kaynaşmışların işi

func cast(who: TdFloorData, floor_: TdFloor, host: TdFloor, at: int, from: Vector2, power: float, pulse: Dictionary) -> void:
	var master := floor_.is_master()
	var element := game.spells.charm
	host.count += 1
	var found := game.targets(1, false, who.id)
	var first: TdEnemy = found[0] if not found.is_empty() else null
	var base := Vector2(TdGame.CENTER, TdGame.GROUND - 40.0)
	# Onarım ve destek, slop olmasa da çalışır.
	match who.id:
		"kutukguzeli", "kale":
			for next: int in range(maxi(0, at - 1), mini(game.floors.size(), at + 2)):
				game.floors[next].hp = minf(game.floors[next].max_hp, game.floors[next].hp + game.floors[next].max_hp * 0.045 * floor_.soft())
		"demlik":
			var gain := maxf(pulse.brew, (0.42 if master else 0.3) * floor_.soft())
			pulse.charge *= (1.0 + gain) / (1.0 + pulse.brew)
			pulse.brew = gain
			pulse.boost = maxf(pulse.boost, 1.0 + (0.7 if master else 0.5) * floor_.soft())
			heal(0.012)
			game._steam(from)
		"yosun":
			heal(0.04 if master else 0.02)
		"cuzdan":
			pulse.charge += game.base_charge() * 0.35 * floor_.soft() * (game.click_share() if pulse.hand else 1.0)
	if first == null:
		return
	match who.id:
		"karanlik":
			for i in 2 if master else 1:
				var target := first if i == 0 else (game.targets(2, false, who.id).back() as TdEnemy)
				var f := boomerang("karanlik", from, target, power, who.id, element, who.power)
				f.pull = -16.0
				f.reach += 60.0
		"kirkayak":
			var list := game.targets(9 if master else 6, false, who.id)
			for i in 9 if master else 6:
				game.shoot(from + Vector2(randf_range(-10, 10), randf_range(-8, 8)), list[i % list.size()], TdShot.Look.SLIPPER, power, who.id)
		"gunes":
			host.heat = minf(1.0, host.heat + 0.08)
			var hot := power * (1.0 + (who.power - 1.0) * game.progress.mult("rampa") * host.heat)
			ray(from, first, hot, who.id, Color("ffd23a").lerp(Color("ff5a3c"), host.heat), 5.0 + 5.0 * host.heat)
			if master:
				for foe in game.targets(12, false, who.id):
					if signf(foe.position.x - TdGame.CENTER) != signf(first.position.x - TdGame.CENTER):
						ray(from, foe, hot, who.id, Color("ffd23a").lerp(Color("ff5a3c"), host.heat), 5.0 + 5.0 * host.heat)
						break
		"cuzdan":
			if host.count % 2 == 0:
				var shot := game.shoot(from, first, TdShot.Look.FUSE, power, who.id)
				shot.blast = who.power
				shot.splits = 3 if master else 0
		"haciz":
			var side := 1 if first.position.x > TdGame.CENTER else -1
			roll("w2_kamyon", side, power, who.id, element)
			if master:
				roll("w2_kamyon", -side, power, who.id, element)
			game.cue("horn" if host.count % 9 == 1 else "hit")
		"kopeknado":
			for side: int in [-1, 1]:
				tornado("kopeknado", side, power, who.id, element, who.power * (1.4 if master else 1.0))
			game.cue("fan")
		"toplanti":
			var last := from
			for foe in game.targets(int(who.power), false, who.id):
				game._beam(last, foe.position, who.tint, 2.0)
				last = foe.position
				if master:
					foe.stun(0.35)
				game.hit(foe, power, who.id)
			if not game.quiet:
				AudioManager.play_electric_zap(3)
		"recel":
			var list := game.targets(5 if master else 3, false, who.id)
			for i in 5 if master else 3:
				var foe := list[i % list.size()]
				drop("recel", foe.position + Vector2(randf_range(-14, 14), 0), power, 34.0, who.id, element, 0.0, 0.06 * i).sticky = true
			game.cue("splat")
		"ruya":
			for foe in game.targets(5 if master else 3, false, who.id):
				game._beam(from, foe.position, [who.tint, RetroUI.SHIELD_BLUE, RetroUI.ACCENT_AMBER][foe.get_instance_id() % 3], 4.0)
				game.hit(foe, power, who.id)
		"nukleer":
			if host.count % 3 == 0:
				drop("nukleer", first.position, power, who.power, who.id, element, 0.6)
				if master:
					scatter(first.position, 3, power * 0.35, 46.0, who.id, element)
		"kutukguzeli", "demlik", "surat", "muteahhit", "yosun":
			var list := game.enemies_near(base, who.power)
			for foe in list:
				match who.id:
					"surat":
						foe.slow(0.35, 1.4)
						if not pulse.hand:
							foe.shove(9.0)
					"yosun":
						foe.slow(0.5, 1.6)
					"muteahhit":
						if not pulse.hand and host.count % 3 == 0:
							foe.stun(0.45)
				game.hit(foe, power, who.id)
			if not list.is_empty():
				game.wave_ring(base, who.power * 0.8, who.tint)
				game.cue("fan" if who.id in ["surat", "demlik"] else "boom")
		"kale":
			for side: int in [-1, 1]:
				game._pour(side, 52.0, who.power, power, 0.5, master)
			game.cue("splat")
		"kiyamet":
			# En iri slop: Boss, sonra canı en çok olan.
			var prey := first
			for foe in game.enemies:
				if foe.alive and foe.hp > prey.hp:
					prey = foe
			for f in _flyers:
				if f.move == Move.HOLE and f.life > 0.35:
					f.power = maxf(f.power, power)
					return
			var hole := throw(Move.HOLE, "delik", prey.position, Vector2.ZERO, power, who.id, element)
			hole.life = 2.0 if master else 1.3
			hole.radius = who.power
			hole.share = 0.02
			game.cue("nova")
		"kusan":
			host.heat = minf(1.0, host.heat + 0.06)
			var both := {}
			for foe in game.targets(16, false, who.id):
				var side := signf(foe.position.x - TdGame.CENTER)
				if both.has(side):
					continue
				both[side] = true
				if master:
					for other in along(from, foe.position, 24.0):
						other.corroded = maxf(other.corroded, 1.5)
				ray(from, foe, power * (1.0 + 1.2 * host.heat), who.id, who.tint.lerp(Color.WHITE, host.heat * 0.5), 9.0 + 6.0 * host.heat)
		"yumruk":
			drop("yumruk", first.position, power, who.power, who.id, element, 0.5)
			if master and not pulse.hand:
				for side: int in [-1, 1]:
					roll("sarsinti", side, power * 0.35, who.id, element, absf(first.position.x - TdGame.CENTER), 120.0)
		"bulamac":
			for i in 2 if master and not pulse.hand else 1:
				for foe in game.targets(int(who.power), false, who.id):
					drop("corba", foe.position + Vector2(0, 4), power * 0.6, 26.0, who.id, element, 0.0, 0.1 * i)
			game.cue("splat")


# ---------------------------------------------------------------- çizim

func draw(canvas: Node2D) -> void:
	for f in _flyers:
		_draw_flyer(canvas, f)
	canvas.draw_set_transform(Vector2.ZERO)


func _draw_flyer(c: Node2D, f: Flyer) -> void:
	var ink := RetroUI.INK_BLACK
	var glow := Color(tint_of(f.element) if not f.element.is_empty() else f.tint, 0.45)
	match f.move:
		Move.TWIST:
			var fade := clampf(f.life / 0.3, 0.0, 1.0)
			for i in 7:
				var u := i / 6.0
				var wide := f.radius * (0.25 + 0.85 * u)
				var spot := f.at + Vector2(sin(f.spin * 9.0 + i * 0.9) * 5.0 * u, 22.0 - 62.0 * u)
				c.draw_set_transform(spot, 0.0, Vector2(1.0, 0.32))
				c.draw_arc(Vector2.ZERO, wide, f.spin * 14.0 + i, f.spin * 14.0 + i + 4.6, 16, Color(ink, 0.7 * fade), 7.0)
				c.draw_arc(Vector2.ZERO, wide, f.spin * 14.0 + i, f.spin * 14.0 + i + 4.6, 16, Color(f.tint.lerp(Color.WHITE, 0.25 + 0.4 * (i % 2)), 0.9 * fade), 4.0)
			if f.look == "kopeknado":
				for i in 2:
					var a := f.spin * 6.0 + i * PI
					c.draw_set_transform(f.at + Vector2(cos(a) * f.radius * 0.8, -10.0 - i * 18.0), 0.5 * sin(a), Vector2(signf(-sin(a)) if absf(sin(a)) > 0.05 else 1.0, 1.0))
					CastArt.stamp(c, "w2_kopekbaligi", int(f.spin * 8.0) % 2, 0, CastArt.PX * 0.6, Color(1, 1, 1, fade))
		Move.HOLE:
			var size := f.radius * 0.42 * clampf(f.life * 4.0, 0.0, 1.0) * clampf(f.spin * 5.0, 0.2, 1.0)
			c.draw_circle(f.at, size * 1.5, Color(f.tint, 0.22))
			for i in 4:
				c.draw_arc(f.at, size * (1.7 - 0.3 * fposmod(f.spin * 2.0 + i * 0.25, 1.0) * 2.0), f.spin * 7.0 + i * 1.6, f.spin * 7.0 + i * 1.6 + 1.9, 14, [f.tint, Color("ff6ae0"), Color("7ffbff"), Color.WHITE][i], 3.0)
			c.draw_circle(f.at, size + 2.0, Color("c9a8ff"))
			c.draw_circle(f.at, size, Color("0c0418"))
			# Deliğin ağzı.
			for i in 5:
				var x := (i - 2) * size * 0.3
				c.draw_colored_polygon(PackedVector2Array([f.at + Vector2(x - 3, size * 0.15), f.at + Vector2(x + 3, size * 0.15), f.at + Vector2(x, size * 0.15 + 6)]), Color("fff8e8"))
		Move.FALL:
			if f.at.y < 0.0:
				return
			c.draw_line(f.at - Vector2(0, 26), f.at, glow, 6.0)
			match f.look:
				"yumruk":
					c.draw_line(f.at - Vector2(0, 220), f.at, ink, 17.0)
					c.draw_line(f.at - Vector2(0, 220), f.at, Color("a07a6a"), 13.0)
					c.draw_circle(f.at, 19.0, ink)
					c.draw_circle(f.at, 17.0, Color("d8a07a"))
					for i in 4:
						c.draw_line(f.at + Vector2(-11 + i * 7, 2), f.at + Vector2(-11 + i * 7, 13), ink, 2.0)
				"nukleer":
					c.draw_set_transform(f.at, 0.2 * sin(f.spin * 12.0))
					c.draw_rect(Rect2(-11, -30, 22, 9), ink)
					c.draw_circle(Vector2(0, -8), 17.0, ink)
					c.draw_circle(Vector2(0, -8), 15.0, f.tint.darkened(0.25))
					for i in 3:
						c.draw_circle(Vector2(0, -8) + Vector2.from_angle(i * TAU / 3.0 + f.spin * 5.0) * 7.0, 4.0, Color("ffe83a"))
					c.draw_circle(Vector2(0, -8), 2.5, ink)
				"token":
					c.draw_set_transform(f.at, 0.0, Vector2(maxf(0.25, absf(cos(f.spin * 14.0))), 1.0))
					c.draw_circle(Vector2.ZERO, 7.0, ink)
					c.draw_circle(Vector2.ZERO, 5.5, RetroUI.ACCENT_AMBER)
				"recel", "corba":
					c.draw_circle(f.at, 8.0, ink)
					c.draw_circle(f.at, 6.5, f.tint)
					c.draw_circle(f.at - Vector2(2, 2), 2.0, Color.WHITE)
				"bomba":
					c.draw_circle(f.at, 7.0, ink)
					c.draw_circle(f.at, 5.0, f.tint.darkened(0.3))
					c.draw_line(f.at - Vector2(0, 7), f.at - Vector2(2, 12), RetroUI.ACCENT_AMBER, 2.0)
				_:
					c.draw_circle(f.at, 5.5, ink)
					c.draw_circle(f.at, 4.0, Color("ffd76a"))
		_:
			c.draw_line(f.at - f.way * 30.0, f.at, glow, 10.0)
			match f.look:
				"terlik":
					c.draw_circle(f.at, 13.0, Color(glow, 0.4))
					c.draw_set_transform(f.at, f.spin * 20.0)
					CastArt.stamp(c, "slipper", 0, 0, CastArt.PX * 1.25)
				"karanlik":
					c.draw_circle(f.at, 24.0, Color(f.tint, 0.28))
					c.draw_circle(f.at, 15.0, Color("0c0418", 0.9))
					for i in 3:
						c.draw_arc(f.at, 17.0 + i * 3.0, f.spin * -11.0 + i * 2.1, f.spin * -11.0 + i * 2.1 + 1.5, 9, [f.tint, Color("ff6ae0"), Color("7ffbff")][i], 3.0)
					c.draw_set_transform(f.at, f.spin * 20.0)
					CastArt.stamp(c, "slipper", 0, 0, CastArt.PX * 1.4, Color(0.55, 0.35, 0.95))
				"fatura":
					c.draw_set_transform(f.at, f.way.angle())
					c.draw_rect(Rect2(-20, -7, 34, 14), ink)
					c.draw_rect(Rect2(-19, -6, 32, 12), RetroUI.STICKER)
					c.draw_colored_polygon(PackedVector2Array([Vector2(13, -7), Vector2(25, 0), Vector2(13, 7)]), RetroUI.ACCENT_RED)
					for i in 3:
						c.draw_line(Vector2(-16, -3 + i * 3), Vector2(8 - i * 4, -3 + i * 3), RetroUI.PENCIL, 1.0)
				"sarsinti":
					for i in 4:
						var x := -f.way.x * i * 9.0
						var tall := (24.0 - i * 5.0) * (0.7 + 0.3 * sin(f.spin * 30.0 + i))
						var foot := Vector2(f.at.x + x, TdGame.GROUND + 1.0)
						c.draw_colored_polygon(PackedVector2Array([foot + Vector2(-7, 0), foot + Vector2(f.way.x * 5.0, -tall), foot + Vector2(7, 0)]), ink)
						c.draw_colored_polygon(PackedVector2Array([foot + Vector2(-4, 0), foot + Vector2(f.way.x * 4.0, -tall + 5.0), foot + Vector2(4, 0)]), f.tint.lerp(Color("a8764a"), 0.4))
				_:
					# Kendisi giden slop: tren ya da torpido.
					c.draw_set_transform(Vector2(f.at.x, TdGame.GROUND - 17.0 + sin(f.spin * 26.0) * 1.5), 0.0, Vector2(signf(f.way.x), 1.0))
					CastArt.stamp(c, f.look, int(f.spin * 12.0) % 2, 0, CastArt.PX * 0.95)
	c.draw_set_transform(Vector2.ZERO)
