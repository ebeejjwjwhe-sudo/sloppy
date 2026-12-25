class_name W3Kavga
extends RefCounted
## KAVGA kuralının eli: çarpışan iki av dövüşür, kazanan kaybedenin ganimetini yutar, irileşir ve sana daha sert vurur.
## Ganimet taşınır (W3Prey.loot), kazananın primi (prize) sepete girer ve sepetin tavanına uyar. Çakışma Arenası kendi kavgasını yapar (W3Dovus), buradan yalnız vuruşu alır.

## Gövde ortaları bu kadar yaklaşınca kapışırlar.
const REACH := 30.0
## Bir vuruşun arası ve kopardığı can payı.
const BEAT := 0.5
const BITE_LOW := 0.18
const BITE_HIGH := 0.30
## Kazananın yuttuğu pay. Silgi taslağı yutarken yarısını siler.
const SHARE := 1.0
const EAT_SHARE := 0.5
const WINS := 3
## Taşınan toplam, iki tarafın kendi değerinden büyük olanının en çok bu kadar katıdır.
const CAP := 6.0
## Arenada şampiyon şampiyonu yutarken değerin tavanı.
const ARENA_CAP := 18.0
const PAIRS := 2
## İkizlerin doğum arası.
const TWIN_GAP := 0.1
## Kazananın dinlenmesi.
const REST := 1.0

## Oda başına: kimler dövüşür. reach, wins, pairs, time (süre dolunca canı çok olan kazanır), wait (iki kavganın arası),
## seek (bu kadar uzaktan görüp üstüne koşar, yumruk yine REACH'te başlar), rivals (yalnız farklı tür), prize (galibiyet başına sepete giren prim), twin (avlar ikişer doğar; sayı aynı, ara iki katı), lift (galibiyet noktalarının yüksekliği), start/end: kavga başı ve sonu sözü.
const RINGS: Dictionary[String, Dictionary] = {
	"otlak": {"kinds": ["koyun", "pembe"], "seek": 150.0, "twin": true, "time": 0.6, "prize": 1.6, "start": "MEEE!", "end": "KOÇ OLDU"},
	"bahce": {"kinds": ["tebrik", "yalniz", "virus"], "reach": 98.0, "pairs": 1, "start": "ÖNE BEN GEÇECEĞİM!", "end": "TAM EKRAN REKLAM"},
	"selale": {"kinds": ["mp3", "film", "korsan"], "wins": 1, "time": 0.8, "prize": 0.25, "start": "BANT BENİM!", "end": "%90'A DOLDU"},
	"zip": {"kinds": ["yarasa"], "seek": 150.0, "wins": 2, "time": 1.0, "prize": 1.2, "start": "SIKIŞTIRIRIM SENİ!", "end": "DENEME SÜRESİ (4000. GÜN)"},
	"galeri": {"kinds": ["portre"], "reach": 80.0, "prize": 0.7, "start": "İTİRAZ!", "end": "TELİF BENDE"},
	"tuval": {"kinds": ["taslak", "silgi"], "rivals": true, "prize": 1.5, "lift": 22.0, "start": "SİLEMEZSİN!", "end": "SON DÜZELTME"},
	"bant": {"kinds": ["paket", "beta_paket"], "reach": 58.0, "wait": 3.0, "twin": true, "time": 0.6, "prize": 1.6, "lift": 24.0, "start": "ESKİ SÜRÜM SENSİN!", "end": "v9.9.9-FINAL"},
	"cakisma": {"prize": 0.08},
	"kurulum": {"kinds": ["cubuk"], "start": "ASIL KOPYA BENİM!", "end": "İSYAN!"},
}


static func ring(room: W3Room) -> Dictionary:
	return RINGS.get(room.data.id, {})


## Kavganın başladığı uzaklık.
static func sight(info: Dictionary) -> float:
	return info.get("seek", info.get("reach", REACH))


## Dinlenenleri sayar, çarpışanları eşleştirir.
static func tick(room: W3Room, delta: float) -> void:
	var info := ring(room)
	if not info.has("kinds"):
		return
	room.fight_wait = maxf(0.0, room.fight_wait - delta)
	var able: Array[W3Prey] = []
	var fighting := 0
	var busy := false
	for item: W3Prey in room.prey.duplicate():
		if item.gone:
			continue
		item.rest = maxf(0.0, item.rest - delta)
		busy = busy or item.perks.has("tam_ekran")
		if item.foe() != null:
			fighting += 1
			continue
		if item.wins > 0 and item.can_fight():
			item._bump(0.7 + 0.2 * item.wins)
		if item.kind in info.kinds and item.rest <= 0.0 and item.wins < info.get("wins", WINS) and not item.ghost and item.can_fight() and (item.flies() or item.on_floor() or info.has("twin")):
			able.append(item)
	if busy or room.fight_wait > 0.0 or not room.has_player():
		return
	var free := int(info.get("pairs", PAIRS)) - fighting / 2
	# En yeniler önce: en eski av genelde oyuncunun kesmek üzere olduğudur.
	for i in range(able.size() - 1, 0, -1):
		if free <= 0:
			return
		if able[i].foe() != null:
			continue
		for j in range(i - 1, -1, -1):
			var one := able[i]
			var two := able[j]
			if two.foe() != null or (info.has("rivals") and one.kind == two.kind) or one.center().distance_to(two.center()) > sight(info):
				continue
			_start(one, two, info)
			free -= 1
			if room.fight_wait > 0.0:
				return
			break


## Avlar ikişer doğsun ki gelir gelmez kapışacak birini bulsunlar. Odanın _spawn'ından hemen sonra çağrılır; ortalama doğum hızı değişmez.
static func pair_up(room: W3Room, before: int) -> void:
	var info := ring(room)
	if not info.get("twin", false) or room.prey.size() <= before or not room.has_player():
		return
	var born: W3Prey = room.prey[-1]
	if not born.kind in info.kinds:
		return
	if room.twin_wait <= 0.0:
		room.twin_wait = room._spawn_left
		room.twin = born
		room._spawn_left = TWIN_GAP
		return
	room._spawn_left += room.twin_wait - TWIN_GAP
	room.twin_wait = 0.0
	if is_instance_valid(room.twin) and not room.twin.gone:
		born.position.x = room.twin.position.x + room.data.side() * (born.extent().x + room.twin.extent().x) * 0.5
	room.twin = null


## Galibiyet primi: her galibiyette büyür.
static func reward(winner: W3Prey) -> void:
	var prize: float = ring(winner.room).get("prize", 0.0)
	if prize > 0.0:
		winner.perks["zafer"] = prize * winner.wins


static func _start(one: W3Prey, two: W3Prey, info: Dictionary) -> void:
	one.room.fight_wait = info.get("wait", 0.0)
	one.meet(two, 0.3)
	two.meet(one, 0.55)
	if one.room.has_player():
		one.game.fx.word((one.center() + two.center()) * 0.5 - Vector2(0, 30), info.start, W3Rules.tint("kavga"), 9)


## Bir yumruk: canın bir payını koparır. Ölümü çağıran yargılar.
static func blow(from: W3Prey, to: W3Prey, share: float) -> void:
	to.hp -= to.max_hp * share
	to._flash = W3Prey.FLASH
	to._squash = 0.8
	if from.room.has_player():
		from.game.fx.burst((from.center() + to.center()) * 0.5, RetroUI.STICKER, 4, 90.0)
		if from is W3Dovus:
			from.game.audio.play("tokat", randf_range(0.8, 1.2), 160)
		else:
			from.game.audio.play("el_vur", randf_range(0.8, 1.2), 160, -6.0)


## İki tarafı da bırakır.
static func part(item: W3Prey) -> void:
	var other := item.foe()
	item.let_go()
	if other != null:
		other.let_go()


## Kavga bitti. Yutulan ham değerdir: prim sepeti toplam üzerinden bir kez uygulanır.
static func settle(winner: W3Prey, loser: W3Prey) -> void:
	var room := winner.room
	var own := winner.core()
	var bite := loser.raw() * winner.appetite()
	var total := winner.raw() + bite
	var most := CAP * maxf(own, loser.core())
	# Şişmeler değer ağırlığıyla karışır: iki şişmişin toplamı ne artar ne eksilir.
	if total > 0.0 and winner.grow != loser.grow:
		winner.set_grow(lerpf(winner.grow, loser.grow, bite / total))
	winner.loot = maxf(0.0, minf(total, most) - own)
	winner.wins += 1
	reward(winner)
	winner.hp = winner.max_hp
	part(winner)
	winner._won(loser)
	var game := winner.game
	game.fx.burst(loser.center(), loser.look.spill, 12, 130.0)
	if room.has_player():
		game.fx.ring(winner.center(), W3Rules.tint("kavga"), 34.0, 0.3)
		game.fx.word(winner.center() - Vector2(0, 34), ring(room).end, RetroUI.ACCENT_AMBER, 10, 1.0)
		game.audio.play("kilit", 0.8, 200, -5.0)
	room.knocked(loser)
	room.lose(loser)


## Kural söküldü: herkes doğal haline döner.
static func clear(room: W3Room) -> void:
	room.fight_wait = 0.0
	room.twin_wait = 0.0
	room.twin = null
	for item in room.prey:
		part(item)
		item.perks.erase("zafer")
		if RINGS.has(room.data.id):
			item.calm()


## Galibiyet noktaları ve kavganın kızgın çizgisi (avın kendi _draw'ından).
static func draw_on(item: W3Prey) -> void:
	var other := item.foe()
	if other != null and item.get_instance_id() < other.get_instance_id():
		var far := item.to_local(other.center())
		var near := item.to_local(item.center())
		var line := PackedVector2Array()
		for i in 7:
			line.append(near.lerp(far, i / 6.0) + (Vector2(randf_range(-3, 3), randf_range(-4, 4)) if i % 6 != 0 else Vector2.ZERO))
		draw_wire(item, line)
	var count := mini(item.wins, W3Dovus.MOST_WINS)
	var top := (-item.extent().y * 0.5 if item.flies() else -item.extent().y) - float(ring(item.room).get("lift", 12.0))
	for i in count:
		var at := Vector2((i - (count - 1) * 0.5) * 7.0, top)
		item.draw_circle(at, 3.0, RetroUI.INK_BLACK)
		item.draw_circle(at, 2.0, RetroUI.ACCENT_AMBER)


static func draw_wire(item: W3Prey, line: PackedVector2Array) -> void:
	item.draw_polyline(line, RetroUI.INK_BLACK, 4.0)
	item.draw_polyline(line, W3Rules.tint("kavga"), 2.0)
