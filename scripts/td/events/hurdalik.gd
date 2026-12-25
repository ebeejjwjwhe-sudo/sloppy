extends RefCounted
## 1. diyar, Hurdalık Kapısı: gökten düşen hurda, çöp kamyonu, çıldıran mıknatıs, kayan zemin.


## Hurda yağar: imleçle toplanır, kaçırmadıkça ödül katlanır. Küflü tosta değen zinciri kırar ve ısınır.
class Yagmur extends TdEvent:
	const GOLD := 4
	const MOLD := 5
	var _items: Array[Dictionary] = []
	var _wait := 0.0
	var _count := 0
	var _chain := 0
	var _best := 0
	var _caught := 0
	var _good := 0

	func _tick(delta: float) -> void:
		_wait -= delta
		if _wait <= 0.0 and left > 2.4:
			_wait = 0.58
			_count += 1
			var side := -1.0 if _count % 2 == 0 else 1.0
			var kind := GOLD if _count % 8 == 5 else (MOLD if _count % 4 == 3 else _count % 4)
			_good += int(kind != MOLD)
			_items.append({"at": Vector2(CENTER + side * randf_range(60.0, 270.0), -14.0), "fall": randf_range(95.0, 135.0) * (1.25 if kind == GOLD else 1.0), "spin": randf() * TAU, "kind": kind, "turn": randf_range(-3.0, 3.0)})
		for item in _items:
			item.at.y += item.fall * delta
			item.spin += item.turn * delta
			if item.at.y > 24.0 and game.aim_point.distance_to(item.at) < 25.0:
				_take(item)
			elif item.at.y > GROUND - 6.0:
				item.fall = 0.0
				if item.kind == MOLD:
					# Küflü tost yere düşünce sloplar yer, karınları bozulur.
					if smite(item.at, 46.0, 0.2, 0.8) > 0:
						say(item.at + Vector2(0, -20), "SLOP YEDİ, MİDESİ BOZULDU", GREEN)
				elif _chain > 0:
					_chain = 0
					say(item.at + Vector2(0, -20), "KAÇTI!", RED)
		_items = _items.filter(func(item: Dictionary) -> bool: return item.fall > 0.0)

	func _take(item: Dictionary) -> void:
		item.fall = 0.0
		pop(item.at, Color("7fd08a") if item.kind == MOLD else AMBER, 8)
		if item.kind == MOLD:
			_chain = 0
			game.warm(0.05)
			say(item.at, "KÜFLÜ! ZİNCİR KIRILDI", RED)
			game.cue("splat")
			return
		_chain += 1
		_caught += 1
		_best = maxi(_best, _chain)
		pay(0.08 * (4.0 if item.kind == GOLD else 1.0) * (1.0 + 0.12 * minf(_chain - 1, 10.0)), item.at)

	func _timeout() -> void:
		var share := _caught / maxf(1.0, _good)
		done(Grade.GREAT if share > 0.65 else (Grade.FAIR if share > 0.3 else Grade.BAD), "%d parça, en uzun zincir %d." % [_caught, _best] if _caught > 0 else "Hepsi yere düştü. Dayı ağlıyor.")

	func meter() -> String:
		return "x%.1f" % (1.0 + 0.12 * minf(_chain, 10.0)) if _chain > 0 else ""

	func robot(luck: RandomNumberGenerator) -> void:
		var near := _items.filter(func(item: Dictionary) -> bool: return item.kind != MOLD and item.at.y > 60.0 and item.fall > 0.0)
		if not near.is_empty() and luck.randf() < 0.55:
			_take(near[0])

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.16)
		# Uzakta yağan ufak hurda: hava bununla kurulur.
		for i in 26:
			var spot := Vector2(fposmod(i * 97.0, 660.0) - 10.0, fposmod(i * 61.0 + clock * (150.0 + i % 4 * 40.0), 320.0) - 16.0)
			pic(canvas, "hurda", i % 4, spot, Vector2.ONE * 0.42, clock * 2.0 + i, Color(0.5, 0.42, 0.42, 0.75 * mood()))

	func over(canvas: CanvasItem) -> void:
		for item in _items:
			var bad: bool = item.kind == MOLD
			canvas.draw_arc(item.at, 17.0, 0, TAU, 22, Color(RED if bad else (AMBER if item.kind == GOLD else GREEN), 0.75), 2.0)
			pic(canvas, "hurda", item.kind, item.at, Vector2.ONE * (1.15 if item.kind == GOLD else 1.0), sin(item.spin) * 0.5)


## Çöp kamyonu geri geri gelir, torbaları döker. Yırtılan torbadan hurda, altın, slop ya da bütün bir kat çıkar.
class Kamyon extends TdEvent:
	const SPOTS := [96.0, 158.0, 218.0, 420.0, 474.0, 528.0, 584.0]
	const KIND := ["altin", "slop", "slop", "kat", "hurda", "hurda", "hurda"]
	const TEARS := 3
	var _bags: Array[Dictionary] = []
	var _opened := 0
	var _gold := false

	func _prepare() -> void:
		var inside := KIND.duplicate()
		inside.shuffle()
		for i in SPOTS.size():
			_bags.append({"to": SPOTS[i] + randf_range(-8, 8), "kind": inside[i], "tears": 0, "born": 0.15 + i * 0.16, "shake": 0.0, "open": false})

	func _tick(delta: float) -> void:
		for bag in _bags:
			bag.shake = maxf(0.0, bag.shake - delta * 4.0)
			if age - delta < bag.born + 0.7 and age >= bag.born + 0.7:
				game.cue("yapis")
				if smite(_spot(bag), 26.0, 0.15) > 0:
					say(_spot(bag) + Vector2(0, -26), "KAFASINA DÜŞTÜ", AMBER)
		if _bags.all(func(bag: Dictionary) -> bool: return bag.open):
			_timeout()

	# Torba kasadan yay çizerek yerine uçar.
	func _spot(bag: Dictionary) -> Vector2:
		var t := clampf((age - bag.born) / 0.7, 0.0, 1.0)
		return Vector2(lerpf(548.0, bag.to, t), lerpf(200.0, GROUND - 13.0, t) - 90.0 * sin(t * PI))

	func click(point: Vector2) -> bool:
		for bag in _bags:
			if not bag.open and age > bag.born + 0.7 and point.distance_to(_spot(bag)) < 22.0:
				_tear(bag)
				return true
		return false

	func _tear(bag: Dictionary) -> void:
		var at := _spot(bag)
		bag.tears += 1
		bag.shake = 1.0
		game.cue("grab")
		pop(at, Color("4a5a78"), 5)
		if bag.tears < TEARS:
			return
		bag.open = true
		_opened += 1
		match bag.kind:
			"altin":
				_gold = true
				pay(1.1, at + Vector2(0, -20))
				say(at + Vector2(0, -34), "ALTIN TOST!", AMBER, 1.3)
				pop(at, AMBER, 18)
			"slop":
				hatch("parmak" if game.index < 2 else "kopekbaligi", 2, at)
			"kat":
				var gift: TdFloorData = game.shop().pick_random()
				game.bodies.append({"data": gift, "at": at + Vector2(0, -8), "fall": -160.0, "left": 9.0, "age": 0.0})
				say(at + Vector2(0, -34), "SAĞLAM KAT ÇIKTI!", GREEN, 1.3)
			_:
				pay(0.28, at + Vector2(0, -20))

	func on_topple(side: int, reach: float) -> void:
		for bag in _bags:
			var away := (_spot(bag).x - CENTER) * side
			if not bag.open and away > 0.0 and away < reach:
				bag.tears = TEARS - 1
				_tear(bag)

	func _timeout() -> void:
		done(Grade.GREAT if _gold else (Grade.FAIR if _opened > 2 else Grade.BAD), "%d torba açıldı%s" % [_opened, ", altın sende." if _gold else ". Altın çöpe gitti."])

	func meter() -> String:
		return "%d/%d" % [_opened, _bags.size()]

	func robot(luck: RandomNumberGenerator) -> void:
		if luck.randf() < 0.75:
			for bag in _bags:
				if not bag.open and age > bag.born + 0.7:
					_tear(bag)
					return

	func _truck_x() -> float:
		return 590.0 + 170.0 * (1.0 - ease(clampf(clock / 1.9, 0.0, 1.0), 0.4)) + 190.0 * ease(clampf(age - 2.2, 0.0, 1.0), 2.0) * float(stage != Stage.OMEN)

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.14)
		var pouring := stage == Stage.LIVE and age < 1.9
		var jolt := Vector2(0, sin(clock * 34.0) * (1.5 if pouring or clock < 1.9 else 0.4))
		pic(canvas, "kamyon", int(pouring or (stage == Stage.OMEN and left < 0.3)), Vector2(_truck_x(), 236.0) + jolt, Vector2.ONE * 1.25)

	func front(canvas: CanvasItem) -> void:
		if stage == Stage.OMEN:
			if clock > 0.5 and fmod(clock, 0.7) < 0.45:
				bubble(canvas, Vector2(_truck_x() - 34.0, 176.0), "GERİ GELİYORUM. GERİ GELİYORUM.", 90.0)
			return
		for bag in _bags:
			if age < bag.born:
				continue
			var twitch: float = bag.shake + (0.35 if bag.kind == "slop" and fmod(clock + bag.to, 1.3) < 0.3 else 0.0)
			var size := Vector2(1.0 + 0.16 * bag.shake, 1.0 - 0.16 * bag.shake) * 1.1
			var tint := Color(1, 1, 1, presence() if stage == Stage.LEAVE else 1.0)
			pic(canvas, "torba", 2 if bag.open else int(bag.tears > 0), _spot(bag), size, 0.22 * sin(clock * 38.0) * twitch, tint)
			if not bag.open and bag.tears > 0:
				ring(canvas, _spot(bag) + Vector2(0, -22), 5.0, bag.tears / float(TEARS), AMBER, 3.0)


## Mıknatıslı vinç sağa sola savrulur; tıklayınca taşıdığı arabayı bırakır. Kulenin üstünde bırakılırsa kendi katını ezer.
class Miknatis extends TdEvent:
	const RELOAD := 1.5
	var _reload := 0.0
	var _cars: Array[Dictionary] = []
	var _hits := 0
	var _own := 0
	var _look := 0

	func _at() -> Vector2:
		var swing := sin(clock * 1.35)
		return Vector2(CENTER + 262.0 * swing, 66.0 + 16.0 * cos(clock * 2.7) - 120.0 * (1.0 - presence()))

	func _tick(delta: float) -> void:
		_reload = maxf(0.0, _reload - delta)
		for car in _cars:
			car.fall += 900.0 * delta
			car.at += Vector2(car.push, car.fall) * delta
			car.push *= exp(-1.5 * delta)
			car.spin += delta * car.push * 0.01
			var on_tower: bool = absf(car.at.x - CENTER) < 40.0 and not game.floors.is_empty()
			if on_tower and car.at.y > game.top_point().y - 8.0:
				car.gone = true
				_own += 1
				scratch(game.floors[-1], 0.5)
				game.warm(0.06)
				say(car.at + Vector2(0, -24), "KENDİ KULENE ATTIN!", RED, 1.2)
				_crash(car.at)
			elif car.at.y > GROUND - 12.0:
				car.gone = true
				var struck := smite(Vector2(car.at.x, GROUND - 16.0), 66.0, 0.8, 1.0)
				_hits += struck
				if struck > 0:
					pay(0.2 * struck, car.at + Vector2(0, -30))
					say(car.at + Vector2(0, -44), "%d SLOP EZİLDİ" % struck if struck > 1 else "EZDİ!", AMBER, 1.1)
				_crash(car.at)
		_cars = _cars.filter(func(car: Dictionary) -> bool: return not car.gone)

	func _crash(at: Vector2) -> void:
		game.cue("boom")
		game.shake(5.0, 0.2)
		game.wave_ring(at, 66.0, Color("ffd9a0"))
		pop(at, Color("5f8fb8"), 16)

	func _drop() -> void:
		_reload = RELOAD
		_cars.append({"at": _at() + Vector2(0, 40), "fall": 60.0, "push": 262.0 * 1.35 * cos(clock * 1.35) * 0.35, "spin": 0.0, "look": _look, "gone": false})
		_look = 1 - _look
		game.cue("vinc")

	func click(point: Vector2) -> bool:
		if _reload > 0.0 or not game.is_open(point):
			return false
		_drop()
		return true

	func _timeout() -> void:
		done(Grade.GREAT if _hits >= 4 else (Grade.FAIR if _hits > 0 else Grade.BAD), "%d slop arabanın altında kaldı%s" % [_hits, "." if _own == 0 else ", kule de %d kez." % _own])

	func meter() -> String:
		return "%d ezik" % _hits

	func robot(luck: RandomNumberGenerator) -> void:
		var spot := _at()
		if _reload <= 0.0 and absf(spot.x - CENTER) > 50.0 and not game.enemies_near(Vector2(spot.x, GROUND - 20.0), 60.0).is_empty() and luck.randf() < 0.7:
			_drop()

	func over(canvas: CanvasItem) -> void:
		var at := _at()
		var tilt := -0.5 * cos(clock * 1.35)
		var show := 1.0 if stage == Stage.OMEN else presence()
		if stage == Stage.OMEN:
			at.y = 66.0 - 130.0 * (1.0 - mood())
		var loaded := _reload < 0.5
		# Nişan: gölge nereye düşeceğini gösterir.
		if stage == Stage.LIVE and loaded:
			var bad := absf(at.x - CENTER) < 40.0
			var tint := Color(RED if bad else GREEN, 0.75)
			for i in 9:
				var y := at.y + 58.0 + fposmod(i * 24.0 + clock * 60.0, 216.0)
				if y < GROUND - 12.0:
					canvas.draw_rect(Rect2(at.x - 1.5, y, 3, 9), Color(tint, 0.6))
			canvas.draw_set_transform(Vector2(at.x, GROUND - 2.0), 0.0, Vector2(1.0, 0.25))
			canvas.draw_arc(Vector2.ZERO, 44.0, 0, TAU, 30, tint, 5.0)
			canvas.draw_set_transform(Vector2.ZERO)
		canvas.draw_line(Vector2(CENTER, -60), at + Vector2(0, -24), INK, 5.0)
		canvas.draw_line(Vector2(CENTER, -60), at + Vector2(0, -24), Color("9aa4bc"), 2.0)
		if loaded:
			pic(canvas, "araba", _look, at + Vector2(0, 40).rotated(tilt), Vector2.ONE * minf(1.0, 1.0 - _reload * 1.6), tilt + 0.05 * sin(clock * 20.0), Color(1, 1, 1, show))
		pic(canvas, "miknatis", int(fmod(clock, 1.6) < 0.8), at, Vector2.ONE * 1.1, tilt + 0.04 * sin(clock * 31.0), Color(1, 1, 1, show))
		if fmod(clock, 0.2) < 0.1:
			for side: float in [-1.0, 1.0]:
				var foot := at + Vector2(side * 21.0, 26.0).rotated(tilt)
				canvas.draw_polyline(PackedVector2Array([foot, foot + Vector2(4, 6), foot + Vector2(-3, 11), foot + Vector2(3, 17)]), Color("bff4ff", show), 1.5)
		for car in _cars:
			pic(canvas, "araba", car.look, car.at, Vector2.ONE, car.spin)


## Temel kayar: kule bir yana yatar. Eğildikçe prompt güçlenir, sınırı aşarsa devrilir. Tıklanan yan itilir.
class Zemin extends TdEvent:
	const LIMIT := 0.3
	const NUDGE := 0.12
	var _lean := 0.0
	var _speed := 0.0
	var _jolt := 0.4
	var _peak := 0.0
	var _paid := 0.0

	func fits(with: TdGame) -> bool:
		return with.floors.size() >= 3

	func _begin() -> void:
		_speed = 0.1 * [-1, 1].pick_random()
		game.cue("devril")

	func _tick(delta: float) -> void:
		if game.topple >= 0.0:
			_lean = 0.0
			_speed = 0.0
			game.lean = 0.0
			return
		_jolt -= delta
		if _jolt <= 0.0:
			_jolt = randf_range(1.5, 2.4)
			_speed += randf_range(0.06, 0.12) * [-1, 1].pick_random()
			game.shake(2.5, 0.1)
		_speed += _lean * 1.25 * delta
		_speed *= exp(-0.9 * delta)
		_lean += _speed * delta
		game.lean = _lean
		_peak = maxf(_peak, absf(_lean))
		_paid += delta * absf(_lean) / LIMIT
		if _paid >= 1.0:
			_paid -= 1.0
			pay(0.16, game.top_point() + Vector2(40, 0))
		if absf(_lean) >= LIMIT:
			var side := 1 if _lean > 0.0 else -1
			for floor_ in game.floors:
				scratch(floor_, 0.15)
			game.lean = 0.0
			game.fall_over(side)
			say(Vector2(CENTER, 130), "TEMEL KAYDI!", RED, 1.4)
			done(Grade.BAD, "Kule yattı. Altında kalanlar şikâyetçi.")

	func click(point: Vector2) -> bool:
		if game.is_open(point):
			_push(1 if point.x > CENTER else -1)
		return false

	func _push(side: int) -> void:
		_speed += NUDGE * side
		game.cue("yapis")
		game.wave_ring(Vector2(CENTER + side * 34.0, GROUND - 20.0), 30.0, GREEN)

	func _timeout() -> void:
		done(Grade.GREAT if _peak > LIMIT * 0.55 else Grade.FAIR, "En çok %d derece yattı, yıkılmadı. Mühendisi arayın." % roundi(rad_to_deg(_peak)))

	func _clean() -> void:
		game.lean = 0.0

	func charge(_by_hand: bool) -> float:
		return 1.0 + 1.3 * minf(1.0, absf(_lean) / LIMIT)

	func meter() -> String:
		return "x%.1f" % charge(true)

	func robot(luck: RandomNumberGenerator) -> void:
		for i in 1 + int(absf(_lean) > 0.14):
			if absf(_lean) > 0.07 and luck.randf() < 0.8:
				_push(-1 if _lean > 0.0 else 1)

	func front(canvas: CanvasItem) -> void:
		# Çatlayan yer ve toz.
		var show := mood()
		for i in 12:
			var x := CENTER - 150.0 + i * 27.0
			canvas.draw_polyline(PackedVector2Array([Vector2(x, GROUND + 3), Vector2(x + 7, GROUND + 8 + i % 3 * 2), Vector2(x + 13, GROUND + 4), Vector2(x + 21, GROUND + 11)]), Color(INK, show), 2.5)
		for i in 10:
			var rise := fposmod(clock * 0.7 + i * 0.137, 1.0)
			canvas.draw_circle(Vector2(CENTER - 70.0 + i * 15.0, GROUND - rise * 26.0), 3.0 + rise * 5.0, Color("d8b48a", 0.5 * (1.0 - rise) * show))

	func over(canvas: CanvasItem) -> void:
		var show := presence()
		if show <= 0.0:
			return
		var at := Vector2(546.0 + 160.0 * (1.0 - show), 92.0)
		pic(canvas, "terazi", 0, at, Vector2.ONE * 1.1)
		var share := clampf(_lean / LIMIT, -1.0, 1.0)
		for side: float in [-1.0, 1.0]:
			canvas.draw_rect(Rect2(at + Vector2(side * 41.0 - 8.0, -5.0), Vector2(16, 9)), Color(RED, 0.75))
		var spot := at + Vector2(share * 44.0, 0)
		canvas.draw_circle(spot, 6.5, INK)
		canvas.draw_circle(spot, 5.0, Color("eaffd8") if absf(share) < 0.7 else RED)
		canvas.draw_circle(spot + Vector2(-1.5, -1.5), 1.5, Color.WHITE)
		if stage == Stage.LIVE and absf(share) > 0.35:
			var side := -signf(share)
			arrow(canvas, Vector2(CENTER + side * 60.0, GROUND - 60.0), RED if absf(share) > 0.7 else AMBER, 0.0 if side > 0.0 else PI)
			write(canvas, Vector2(CENTER + side * 100.0, GROUND - 76.0), "BU YANA TIKLA", 9, RED if absf(share) > 0.7 else AMBER)
