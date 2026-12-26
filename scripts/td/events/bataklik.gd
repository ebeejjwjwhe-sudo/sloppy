extends RefCounted
## 2. diyar, Lehim Bataklığı: kabaran çamur, damlayan lehim, davulcu kütük, karides avı.


## Çamur yükselir. Yeşil çizgide tutulursa slopları yavaşlatır ve para verir; taşarsa kulenin dibini yer.
class Camur extends TdEvent:
	const LOW := 9.0
	const HIGH := 25.0
	const TOP := 66.0
	const GROW := 2.3
	var _level := 6.0
	var _shown := 0.0
	var _bubbles: Array[Dictionary] = []
	var _wait := 0.3
	var _held := 0.0
	var _paid := 0.0

	func _tick(delta: float) -> void:
		_level = clampf(_level + 3.4 * delta, 0.0, TOP)
		_shown = lerpf(_shown, _level, 1.0 - exp(-7.0 * delta))
		_wait -= delta
		if _wait <= 0.0 and left > 1.5:
			_wait = 0.72
			var side := -1.0 if randf() < 0.5 else 1.0
			_bubbles.append({"x": CENTER + side * randf_range(70.0, 270.0), "age": 0.0, "burst": -1.0})
		for bubble_ in _bubbles:
			if bubble_.burst >= 0.0:
				bubble_.burst += delta
				continue
			bubble_.age += delta
			if bubble_.age >= GROW:
				# Kendi patlarsa çamur kabarır.
				bubble_.burst = 0.0
				_level += 6.0
				say(_spot(bubble_), "KABARDI!", RED, 0.8)
				game.cue("splat")
		_bubbles = _bubbles.filter(func(item: Dictionary) -> bool: return item.burst < 0.3)
		for floor_ in game.floors:
			if floor_.lift + 8.0 < _shown and floor_.lift + 8.0 < _level - 4.0:
				scratch(floor_, 0.055 * delta)
				floor_.hurt = 0.0
		if _level >= LOW and _level <= HIGH:
			_held += delta
			_paid += delta
			if _paid >= 1.0:
				_paid -= 1.0
				pay(0.14, Vector2(CENTER + 60.0, GROUND - _shown - 12.0))

	func _spot(item: Dictionary) -> Vector2:
		return Vector2(item.x, GROUND + 2.0 - _shown + 2.0 * sin(clock * 2.0 + item.x))

	func click(point: Vector2) -> bool:
		for item in _bubbles:
			if item.burst < 0.0 and item.age > 0.25 and point.distance_to(_spot(item)) < 22.0:
				_burst(item)
				return true
		return false

	func _burst(item: Dictionary) -> void:
		item.burst = 0.0
		_level = maxf(0.0, _level - 6.5)
		game.cue("squish")
		pop(_spot(item), Color("8ed46a"), 9)

	func on_topple(side: int, _reach: float) -> void:
		for item in _bubbles:
			if item.burst < 0.0 and (item.x - CENTER) * side > 0.0:
				_burst(item)

	func _timeout() -> void:
		var share := _held / data.seconds
		done(Grade.GREAT if share > 0.7 else (Grade.FAIR if share > 0.25 else Grade.BAD), "%d saniye tam kıvamında tuttun." % roundi(_held) if share > 0.25 else "Kıvam tutmadı. Kaşık sallayan da yok.")

	func walk() -> float:
		return 1.0 - 0.5 * clampf(_level / HIGH, 0.0, 1.0)

	func meter() -> String:
		return "KIVAMINDA" if _level >= LOW and _level <= HIGH else ("AZ" if _level < LOW else "TAŞIYOR!")

	func robot(luck: RandomNumberGenerator) -> void:
		var ripe := _bubbles.filter(func(item: Dictionary) -> bool: return item.burst < 0.0)
		if not ripe.is_empty() and _level > LOW + 5.0 and luck.randf() < 0.75:
			_burst(ripe[0])

	func front(canvas: CanvasItem) -> void:
		var tall := _shown if stage != Stage.OMEN else 6.0 * mood()
		tall *= presence() if stage == Stage.LEAVE else 1.0
		for band: Array in [[0.0, Color("2f5a3c", 0.92)], [4.0, Color("3f7b4a", 0.88)]]:
			var line := PackedVector2Array([Vector2(-12, GROUND + 12)])
			for i in 45:
				line.append(Vector2(i * 15.0 - 12.0, GROUND + 4.0 + band[0] - tall + roundf(3.0 * sin(clock * 2.0 + i * 0.7 + band[0]))))
			line.append(Vector2(660, GROUND + 12))
			canvas.draw_colored_polygon(line, band[1])
			line.remove_at(0)
			line.remove_at(line.size() - 1)
			canvas.draw_polyline(line, Color("b6f08a") if band[0] < 1.0 else Color("5a9a5a"), 2.0)
		for i in 14:
			var spot := Vector2(fposmod(i * 53.0 + clock * 5.0, 640.0), GROUND + 6.0 - fposmod(i * 7.0, maxf(1.0, tall)))
			canvas.draw_rect(Rect2(spot, Vector2(5 + i % 3 * 3, 2)), Color("8ed46a", 0.45))
		if stage == Stage.LIVE:
			# İyi kıvam aralığı: iki kenarda cetvel.
			for x: float in [30.0, 596.0]:
				var good := _level >= LOW and _level <= HIGH
				canvas.draw_rect(Rect2(x - 2, GROUND + 2 - TOP, 14, TOP), INK)
				canvas.draw_rect(Rect2(x, GROUND + 4 - TOP, 10, TOP - 4), Color("6a5648"))
				canvas.draw_rect(Rect2(x, GROUND + 4 - HIGH, 10, HIGH - LOW), GREEN if good else GREEN.darkened(0.35))
				canvas.draw_rect(Rect2(x - 4, GROUND + 3 - _shown, 18, 3), Color.WHITE)
		for item in _bubbles:
			var share: float = item.age / GROW
			if item.burst >= 0.0:
				pic(canvas, "baloncuk", 3, _spot(item), Vector2.ONE * (0.8 + item.burst * 3.0), 0.0, Color(1, 1, 1, 1.0 - item.burst / 0.3))
			else:
				var wobble := 0.05 * sin(clock * (8.0 + share * 20.0))
				pic(canvas, "baloncuk", 2 if share > 0.65 else int(fmod(clock * 3.0, 2.0)), _spot(item), Vector2(1.0 + wobble, 1.0 - wobble) * (0.35 + 0.65 * minf(1.0, share * 1.5)))


## Tepede gezen havyadan lehim damlar. Kovayı imleç taşır; dolunca slopa dökülürse dondurur, kuleye dökülürse onarır.
class Lehim extends TdEvent:
	const FULL := 4
	var _iron := 160.0
	var _goal := 460.0
	var _wait := 0.6
	var _drops: Array[Dictionary] = []
	var _fill := 0
	var _poured := 0
	var _fixed := 0
	var _splash := {}
	var _dip := 0.0

	func _bucket() -> Vector2:
		return Vector2(clampf(game.aim_point.x, 30.0, 610.0), clampf(game.aim_point.y + 16.0, 110.0, GROUND - 22.0))

	func _tick(delta: float) -> void:
		_dip = maxf(0.0, _dip - delta * 3.0)
		_iron = move_toward(_iron, _goal, 135.0 * delta)
		if absf(_iron - _goal) < 2.0:
			_goal = randf_range(60.0, 580.0)
		_wait -= delta
		if _wait <= 0.0 and left > 1.2:
			_wait = 0.62
			_drops.append({"at": Vector2(_iron, 88.0), "fall": 40.0})
		for drop in _drops:
			drop.fall += 170.0 * delta
			drop.at.y += drop.fall * delta
			var mouth := _bucket() + Vector2(0, -12)
			if _fill < FULL and absf(drop.at.x - mouth.x) < 21.0 and absf(drop.at.y - mouth.y) < 14.0:
				drop.fall = -1.0
				_fill += 1
				_dip = 1.0
				game.cue("collect")
				if _fill == FULL:
					say(mouth + Vector2(0, -22), "DOLDU! TIKLA, DÖK", GREEN, 1.1)
			elif absf(drop.at.x - CENTER) < 24.0 and drop.at.y > game.top_point().y + 10.0 and not game.floors.is_empty():
				drop.fall = -1.0
				scratch(game.floors[-1], 0.12)
				say(drop.at, "CIZZZ", RED, 0.8)
				game.cue("isir")
			elif drop.at.y > GROUND - 8.0:
				drop.fall = -1.0
				smite(drop.at, 24.0, 0.12)
				pop(drop.at, Color("dfe6f6"), 5)
		_drops = _drops.filter(func(drop: Dictionary) -> bool: return drop.fall >= 0.0)
		if not _splash.is_empty():
			_splash.age += delta
			if _splash.age > 0.5:
				_splash = {}

	func click(point: Vector2) -> bool:
		if _fill < FULL or game.offer_at(point) >= 0:
			return false
		_pour(absf(point.x - CENTER) < 54.0)
		return true

	func _pour(on_tower: bool) -> void:
		var at := _bucket()
		_fill = 0
		_poured += 1
		_splash = {"at": at, "age": 0.0, "tower": on_tower}
		if on_tower:
			_fixed += 1
			for floor_ in game.floors:
				floor_.hp = minf(floor_.max_hp, floor_.hp + floor_.max_hp * 0.35)
				game.matter.shield(floor_, 1)
				game.wave_ring(Vector2(CENTER, GROUND - floor_.lift - 12.0), 34.0, Color("dfe6f6"))
			say(Vector2(CENTER, at.y - 24.0), "KULE LEHİMLENDİ!", GREEN, 1.2)
			game.cue("level")
			return
		var spot := Vector2(at.x, GROUND - 16.0)
		var frozen := 0
		for foe in game.enemies_near(spot, 92.0):
			foe._stun_rest = 0.0
			foe.stun(3.4)
			frozen += 1
		smite(spot, 92.0, 0.3)
		if frozen > 0:
			pay(0.13 * minf(5.0, frozen), spot + Vector2(0, -40))
			say(spot + Vector2(0, -56), "%d SLOP DONDU" % frozen, Color("bcd0ff"), 1.2)
		game.wave_ring(spot, 92.0, Color("dfe6f6"))
		game.cue("splat")
		pop(spot, Color("dfe6f6"), 18)

	func _timeout() -> void:
		done(Grade.GREAT if _poured >= 3 else (Grade.FAIR if _poured > 0 else Grade.BAD), "%d kova döktün%s" % [_poured, ", %d tanesi kuleye." % _fixed if _fixed > 0 else "."] if _poured > 0 else "Yerler hep lehim oldu. Paspas yok.")

	func meter() -> String:
		return "%d/%d" % [_fill, FULL]

	func robot(luck: RandomNumberGenerator) -> void:
		if _fill >= FULL:
			game.aim_point = crowd()
			_pour(game.floors.any(func(floor_: TdFloor) -> bool: return floor_.hp < floor_.max_hp * 0.4))
		elif not _drops.is_empty() and luck.randf() < 0.65:
			game.aim_point = Vector2(_drops[0].at.x + luck.randf_range(-16, 16), 230.0)

	func over(canvas: CanvasItem) -> void:
		var show := mood() if stage == Stage.OMEN else presence()
		var hot := _wait < 0.25
		pic(canvas, "havya", int(hot), Vector2(_iron, 58.0 - 110.0 * (1.0 - show)), Vector2.ONE * 1.05, 0.08 * sin(clock * 3.0))
		for drop in _drops:
			pic(canvas, "damla", int(fmod(clock * 6.0, 2.0)), drop.at)
		if stage == Stage.LIVE:
			var at := _bucket()
			pic(canvas, "kova", _fill, at, Vector2(1.0 + 0.14 * _dip, 1.0 - 0.14 * _dip) * 1.1, 0.06 * sin(clock * 5.0))
			if _fill == FULL:
				ring(canvas, at, 25.0 + 2.0 * sin(clock * 9.0), 1.0, GREEN, 2.5)
		if not _splash.is_empty():
			var t: float = _splash.age / 0.5
			var x: float = CENTER if _splash.tower else _splash.at.x
			for i in 7:
				canvas.draw_rect(Rect2(x - 21.0 + i * 6.0, lerpf(_splash.at.y, GROUND, maxf(0.0, t * 1.4 - 0.5)), 5.0, (GROUND - _splash.at.y) * minf(1.0, t * 1.6) * (1.0 - t)), Color("e9eefc", 0.9))


## Davulcu Kütük çalar: halka davula oturduğu anda tıklanırsa bütün sloplar oynar. Tutan ritim halaya döner.
class Davul extends TdEvent:
	const PERFECT := 0.13
	const FINE := 0.25
	const SPOT := Vector2(546, 236)
	var _beats: Array[float] = []
	var _at := 0
	var _hits := 0
	var _combo := 0
	var _struck := 0.0
	var _verdict := ""
	var _dance := 0.0
	var _angry := 0.0
	var _notes: Array[Dictionary] = []

	func _prepare() -> void:
		# Tek, tek, tek, çift: giderek sıklaşır.
		var t := 1.3
		for i in 16:
			_beats.append(t)
			t += [0.95, 0.95, 0.95, 0.5][i % 4] if i < 8 else [0.8, 0.8, 0.45, 0.45][i % 4]

	func _tick(delta: float) -> void:
		_struck = maxf(0.0, _struck - delta * 5.0)
		_dance = maxf(0.0, _dance - delta)
		_angry = maxf(0.0, _angry - delta)
		if _at < _beats.size() and age > _beats[_at] + FINE:
			_miss("KAÇTI")
			_at += 1
		for note in _notes:
			note.age += delta
			note.at += note.push * delta
		_notes = _notes.filter(func(note: Dictionary) -> bool: return note.age < 1.1)
		if _at >= _beats.size():
			_timeout()

	func _miss(text: String) -> void:
		if _combo > 1:
			_angry = 1.2
		_combo = 0
		_verdict = text

	# Tıklama hem davula vurur hem prompt yollar.
	func click(point: Vector2) -> bool:
		if game.offer_at(point) >= 0 or _at >= _beats.size():
			return false
		var off := absf(age - _beats[_at])
		if off <= FINE:
			_strike(off <= PERFECT)
		elif off < 0.45:
			_miss("ERKEN")
		return point.distance_to(SPOT) < 50.0

	func _strike(perfect: bool) -> void:
		_at += 1
		_hits += 1
		_combo += 1
		_struck = 1.0
		_verdict = "TAM!" if perfect else "İYİ"
		game.cue("devril_dip")
		game.shake(2.0, 0.1)
		for i in 3:
			_notes.append({"at": SPOT + Vector2(randf_range(-30, 30), -30), "push": Vector2(randf_range(-60, 20), randf_range(-70, -40)), "age": 0.0, "look": i})
		pay(0.1 if perfect else 0.06, SPOT + Vector2(0, -56))
		var feast := _combo % 4 == 0
		for foe: TdEnemy in game.enemies.duplicate():
			if foe.alive and not foe.is_flying():
				if feast:
					foe._stun_rest = 0.0
				foe.stun(1.5 if feast else 0.4)
				if feast:
					game.hit(foe, foe.max_hp * (0.03 if foe.is_boss() else 0.22), "olay")
		if feast:
			_dance = 1.5
			say(Vector2(CENTER, 150), "SLOPLAR HALAYDA!", AMBER, 1.2)
			game.launch(2.0, false)

	func _timeout() -> void:
		var share := _hits / float(_beats.size())
		done(Grade.GREAT if share > 0.7 else (Grade.FAIR if share > 0.35 else Grade.BAD), "%d vuruşun %d tanesi tuttu." % [_beats.size(), _hits] if _hits > 0 else "Kütük küstü. Davulu kendine sakladı.")

	func walk() -> float:
		return 1.3 if _angry > 0.0 else 1.0

	func meter() -> String:
		return "%d SERİ" % _combo if _combo > 1 else ""

	func robot(luck: RandomNumberGenerator) -> void:
		if _at < _beats.size() and absf(age - _beats[_at]) < 0.4 and luck.randf() < 0.62:
			_strike(luck.randf() < 0.5)

	func front(canvas: CanvasItem) -> void:
		var show := (1.0 - ease(1.0 - mood(), 0.4)) if stage == Stage.OMEN else (1.0 if stage == Stage.LIVE else presence())
		var at := SPOT + Vector2(150.0 * (1.0 - show), 0)
		var hop := -6.0 * _struck
		canvas.draw_set_transform(at + Vector2(0, -44.0 + hop), 0.08 * sin(clock * 6.0), Vector2.ONE)
		CastArt.stamp(canvas, "w2_kutuk", int(clock * 6.0) % 6, 0, PX * 1.5)
		canvas.draw_set_transform(Vector2.ZERO)
		pic(canvas, "davul", int(_struck > 0.3), at + Vector2(0, 26), Vector2(1.0 + 0.12 * _struck, 1.0 - 0.14 * _struck) * 1.35)
		for note in _notes:
			pic(canvas, "nota", note.look, note.at, Vector2.ONE, 0.3 * sin(clock * 6.0 + note.look), Color(1, 1, 1, clampf((1.1 - note.age) * 3.0, 0.0, 1.0)))
		if stage != Stage.LIVE:
			return
		var drum := SPOT + Vector2(0, 14)
		for i in range(_at, mini(_at + 2, _beats.size())):
			var wait: float = _beats[i] - age
			if wait < 1.2 and wait > -FINE:
				var close := absf(wait) < PERFECT
				canvas.draw_arc(drum, 34.0 + maxf(0.0, wait) * 78.0, 0, TAU, 44, INK, 7.0)
				canvas.draw_arc(drum, 34.0 + maxf(0.0, wait) * 78.0, 0, TAU, 44, GREEN if close else (AMBER if i == _at else Color(AMBER, 0.45)), 4.0)
		canvas.draw_arc(drum, 34.0, 0, TAU, 44, Color(1, 1, 1, 0.85), 2.0)
		if _verdict != "":
			write(canvas, SPOT + Vector2(0, -86), _verdict, 13 if _struck > 0.0 else 10, GREEN if _verdict in ["TAM!", "İYİ"] else RED)
		if _dance > 0.0:
			for foe in game.enemies:
				if foe.alive and not foe.is_flying():
					pic(canvas, "nota", int(foe.position.x) % 3, foe.position + Vector2(6.0 * sin(clock * 9.0), -28.0 - 3.0 * absf(sin(clock * 9.0))), Vector2.ONE * 0.7)


## Çamurda yüzenleri kancayla avla. Altın karides çok hızlıdır; altı parmak kancaya gelirse arkadaşlarını getirir.
class Olta extends TdEvent:
	enum Kind { SHRIMP, GOLD, HAND, BOOT }
	const DEPTH := 283.0
	const ROD := 176.0
	var _fish: Array[Dictionary] = []
	## Kancanın boyu, yönü (0 bekler, 1 iner, -1 çıkar), yeri ve yakaladığı.
	var _reach := 0.0
	var _way := 0
	var _x := CENTER
	var _catch := {}
	var _caught := 0
	var _golds := 0
	var _wait := 0.0
	var _count := 0

	func _prepare() -> void:
		for i in 4:
			_spawn(true)

	func _spawn(inside := false) -> void:
		_count += 1
		var kind: Kind = [Kind.SHRIMP, Kind.HAND, Kind.SHRIMP, Kind.GOLD, Kind.SHRIMP, Kind.BOOT][_count % 6]
		var side := -1.0 if randf() < 0.5 else 1.0
		var pace: float = {Kind.SHRIMP: 46.0, Kind.GOLD: 92.0, Kind.HAND: 34.0, Kind.BOOT: 20.0}[kind] * randf_range(0.85, 1.2)
		_fish.append({"kind": kind, "x": randf_range(60, 580) if inside else CENTER + side * 340.0, "pace": -side * pace, "deep": randf_range(-4.0, 6.0)})

	func _tick(delta: float) -> void:
		_wait -= delta
		if _wait <= 0.0 and _fish.size() < 6:
			_wait = 0.9
			_spawn()
		for fish in _fish:
			fish.x += fish.pace * delta
		_fish = _fish.filter(func(fish: Dictionary) -> bool: return absf(fish.x - CENTER) < 350.0)
		if _way == 0:
			_x = lerpf(_x, clampf(game.aim_point.x, 24.0, 616.0), 1.0 - exp(-16.0 * delta))
			return
		_reach = clampf(_reach + _way * (520.0 if _way > 0 else 400.0) * delta, 0.0, DEPTH - ROD)
		if _way > 0 and _reach >= DEPTH - ROD:
			_way = -1
			game.cue("splat")
			pop(Vector2(_x, DEPTH), Color("8ed46a"), 6)
			var best := 19.0
			for fish in _fish:
				if absf(fish.x - _x) < best:
					best = absf(fish.x - _x)
					_catch = fish
			_fish.erase(_catch)
		elif _way < 0 and _reach <= 0.0:
			_way = 0
			_land()

	func _land() -> void:
		if _catch.is_empty():
			return
		var at := Vector2(_x, ROD - 10.0)
		match _catch.kind:
			Kind.SHRIMP:
				_caught += 1
				pay(0.14, at)
			Kind.GOLD:
				_caught += 1
				_golds += 1
				pay(0.6, at)
				say(at + Vector2(0, -16), "31 MİLYON BEĞENİ!", AMBER, 1.3)
				pop(at, AMBER, 18)
				game.cue("level")
			Kind.HAND:
				say(at + Vector2(0, -16), "SELAM VERDİ, ARKADAŞI DA VAR", RED, 1.2)
				hatch("parmak", 2, Vector2(_x, GROUND - 20.0))
			Kind.BOOT:
				say(at + Vector2(0, -16), "TERLİK DEĞİL, ÇİZME", Color.WHITE)
		_catch = {}

	func click(point: Vector2) -> bool:
		if _way != 0 or not game.is_open(point):
			return false
		_cast()
		return true

	func _cast() -> void:
		_way = 1
		_catch = {}
		game.cue("grab")

	func _timeout() -> void:
		done(Grade.GREAT if _golds > 0 else (Grade.FAIR if _caught > 1 else Grade.BAD), "%d karides%s" % [_caught, ", %d tanesi altın." % _golds if _golds > 0 else ". Hiçbiri elle yapılmamış."] if _caught > 0 else "Kova boş. Guru yine de fotoğrafını paylaştı.")

	func meter() -> String:
		return "%d karides" % _caught

	func robot(luck: RandomNumberGenerator) -> void:
		if _way != 0:
			return
		for fish in _fish:
			if fish.kind in [Kind.SHRIMP, Kind.GOLD] and absf(fish.x - CENTER) < 270.0:
				_x = fish.x + fish.pace * 0.22 + luck.randf_range(-34, 34)
				game.aim_point.x = _x
				_cast()
				return

	func _look(kind: Kind) -> int:
		var beat := int(fmod(clock * 6.0, 2.0))
		return {Kind.SHRIMP: beat, Kind.GOLD: 2 + beat, Kind.HAND: 4 + beat, Kind.BOOT: 6}[kind]

	func front(canvas: CanvasItem) -> void:
		var show := mood() if stage == Stage.OMEN else (1.0 if stage == Stage.LIVE else presence())
		var top := GROUND + 6.0 - 34.0 * show
		canvas.draw_rect(Rect2(-12, top, 664, 48), Color("2c4a3a", 0.8))
		for fish in _fish:
			pic(canvas, "av", _look(fish.kind), Vector2(fish.x, DEPTH + fish.deep + 34.0 * (1.0 - show)), Vector2(signf(fish.pace) if fish.kind != Kind.HAND else 1.0, 1.0), 0.08 * sin(clock * 5.0 + fish.x * 0.05))
		var line := PackedVector2Array()
		for i in 45:
			line.append(Vector2(i * 15.0 - 12.0, top + roundf(2.0 * sin(clock * 2.4 + i * 0.8))))
		canvas.draw_polyline(line, Color("9ae07a"), 2.5)
		for i in 16:
			canvas.draw_rect(Rect2(fposmod(i * 43.0 - clock * 12.0, 650.0) - 5.0, top + 7.0 + i % 4 * 6.0, 12, 2), Color("6fae6a", 0.4))

	func over(canvas: CanvasItem) -> void:
		if stage == Stage.LIVE:
			var hook := Vector2(_x, ROD + _reach)
			canvas.draw_line(Vector2(_x, 20), hook + Vector2(0, -12), INK, 3.0)
			canvas.draw_line(Vector2(_x, 20), hook + Vector2(0, -12), Color("d5dae6"), 1.2)
			if not _catch.is_empty():
				pic(canvas, "av", _look(_catch.kind), hook + Vector2(0, 18), Vector2.ONE * 1.15, 1.2 + 0.2 * sin(clock * 20.0))
			pic(canvas, "kanca", 0, hook, Vector2.ONE * 1.3)
			if _way == 0:
				canvas.draw_set_transform(Vector2(_x, DEPTH), 0.0, Vector2(1.0, 0.35))
				canvas.draw_arc(Vector2.ZERO, 22.0, 0, TAU, 26, Color(1, 1, 1, 0.7), 4.0)
				canvas.draw_set_transform(Vector2.ZERO)
