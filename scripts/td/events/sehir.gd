extends RefCounted
## 3. diyar, Halüsinasyon Şehri: kesilen elektrik, revizyoncu müşteri, bul karayı al parayı, zincir mesaj.


## Işık gider, vinç dâhil her şey durur: yalnız elle prompt yürür, o da üç kat güçlüdür. Fenerle üç sigorta bulunursa ışık gelir.
class Kesinti extends TdEvent:
	const SPOTS := [Vector2(46, 238), Vector2(112, 262), Vector2(188, 236), Vector2(246, 262), Vector2(398, 256), Vector2(474, 222), Vector2(540, 120), Vector2(596, 176), Vector2(532, 262), Vector2(600, 250)]
	const LIGHT := 52.0
	var _fuses: Array[Dictionary] = []
	var _fixed := 0

	func _prepare() -> void:
		var spots := SPOTS.duplicate()
		spots.shuffle()
		# İkisi aynı köşede çıkmasın.
		for spot: Vector2 in spots:
			if _fuses.size() < 3 and _fuses.all(func(fuse: Dictionary) -> bool: return spot.distance_to(fuse.at) > 130.0):
				_fuses.append({"at": spot, "on": false, "seen": false})

	func _begin() -> void:
		game.cue("bsod")

	func _tick(_delta: float) -> void:
		for fuse in _fuses:
			if not fuse.seen and game.aim_point.distance_to(fuse.at) < LIGHT:
				fuse.seen = true
				say(fuse.at + Vector2(0, -30), "SİGORTA! TIKLA", AMBER)

	func click(point: Vector2) -> bool:
		for fuse in _fuses:
			if not fuse.on and point.distance_to(fuse.at) < 27.0:
				_fix(fuse)
				return true
		return false

	func _fix(fuse: Dictionary) -> void:
		fuse.on = true
		_fixed += 1
		game.cue("wake")
		pop(fuse.at, Color("bff4ff"), 12)
		if not tame:
			pay(0.2, fuse.at + Vector2(0, -26))
		if _fixed < _fuses.size():
			return
		# Birikmiş elektrik kuleye bir anda biner.
		say(Vector2(CENTER, 140), "IŞIK GELDİ!", GREEN, 1.4)
		for i in 3:
			game.launch(1.6, false)
			game.pulses[-1].wait += i * 0.22
		for foe: TdEnemy in game.enemies.duplicate():
			foe.stun(1.2)
		game.cue("nova")
		if not tame:
			pay(0.5, Vector2(CENTER, 160))
		done(Grade.GREAT, "Sigorta attı, sen taktın. Kule çarpıldı ama iyi anlamda.")

	func _timeout() -> void:
		done(Grade.FAIR if _fixed > 0 else Grade.BAD, "%d/%d sigorta. Işık kendi kendine geldi." % [_fixed, _fuses.size()])

	func holds_prompt() -> bool:
		return is_live()

	func charge(by_hand: bool) -> float:
		return 3.0 if by_hand else 1.0

	func meter() -> String:
		return "%d/%d" % [_fixed, _fuses.size()]

	func robot(luck: RandomNumberGenerator) -> void:
		if luck.randf() < 0.13:
			for fuse in _fuses:
				if not fuse.on:
					_fix(fuse)
					return

	func back(_canvas: CanvasItem) -> void:
		pass

	func front(canvas: CanvasItem) -> void:
		var dark := mood()
		# Duyuruda ışık titrer.
		if stage == Stage.OMEN:
			dark = (0.75 if fmod(clock * 7.0, 2.0) < 1.0 else 0.15) * clampf(clock / OMEN, 0.0, 1.0)
		for fuse in _fuses:
			if not fuse.on and stage == Stage.LIVE:
				pic(canvas, "sigorta", 0, fuse.at, Vector2.ONE, 0.06 * sin(clock * 14.0) if fuse.seen else 0.0)
		var night := Color(0.02, 0.02, 0.09)
		var at := game.aim_point
		canvas.draw_arc(at, 520.0 + LIGHT * 1.35, 0, TAU, 48, Color(night, 0.8 * dark), 1040.0)
		canvas.draw_arc(at, LIGHT * 1.175, 0, TAU, 40, Color(night, 0.42 * dark), LIGHT * 0.35)
		canvas.draw_circle(at, LIGHT, Color(1.0, 0.95, 0.7, 0.1 * dark))
		for fuse in _fuses:
			if fuse.on:
				canvas.draw_circle(fuse.at, 38.0 + 2.0 * sin(clock * 11.0), Color("9affc0", 0.14 * dark))
				pic(canvas, "sigorta", 1, fuse.at)


## Müşteri kulenin sırasını beğenmez. Katı söküp istediği yere takınca öder, sonra bir revize daha ister.
class Revizyon extends TdEvent:
	enum Want { TOP, BOTTOM, BESIDE }
	const MOST := 3
	const EXCUSES := ["Çok beğendim. Baştan yapalım.", "Küçücük bir revizem var:", "Patron rüyasında görmüş:", "Dosya adı final_son_v7 olsun:", "Daha ucube ama kurumsal:", "Dün konuştuğumuzun tersi:"]
	var _who := ""
	var _mate := ""
	var _want := Want.TOP
	var _excuse := ""
	var _done := 0
	var _smile := 0.0

	func fits(with: TdGame) -> bool:
		return _kinds(with).size() >= 3

	static func _kinds(with: TdGame) -> Array:
		var kinds := []
		for floor_ in with.floors:
			if floor_.data.id not in kinds:
				kinds.append(floor_.data.id)
		return kinds

	func _prepare() -> void:
		_ask()

	func _ask() -> void:
		var kinds := _kinds(game)
		_excuse = EXCUSES[randi() % EXCUSES.size()]
		for attempt in 30:
			kinds.shuffle()
			if kinds.size() < 2:
				return
			_who = kinds[0]
			_mate = kinds[1]
			_want = [Want.TOP, Want.BOTTOM, Want.BESIDE].pick_random()
			if not _met():
				return

	func _met() -> bool:
		var floors := game.floors
		if floors.is_empty() or not game.hand.is_empty():
			return false
		match _want:
			Want.TOP:
				return floors[-1].data.id == _who
			Want.BOTTOM:
				return floors[0].data.id == _who
		for i in floors.size() - 1:
			if [floors[i].data.id, floors[i + 1].data.id] in [[_who, _mate], [_mate, _who]]:
				return true
		return false

	func _find(id: String) -> int:
		for i in game.floors.size():
			if game.floors[i].data.id == id:
				return i
		return -1

	func _tick(delta: float) -> void:
		_smile = maxf(0.0, _smile - delta)
		# İstenen kat kuleden de elden de gittiyse müşteri fikir değiştirir.
		if game.hand.is_empty() and (_find(_who) < 0 or (_want == Want.BESIDE and _find(_mate) < 0)):
			_ask()
		if not _met():
			return
		_done += 1
		_smile = 1.0
		pay(0.55, Vector2(546, 190))
		game.cue("print")
		if _done >= MOST:
			done(Grade.GREAT, "%d revize onaylandı. Ödeme 90 gün sonra, Hurda şimdi." % _done)
		else:
			_ask()

	func _timeout() -> void:
		if _done == 0:
			hatch("kopekbaligi", 2, Vector2(546, GROUND - 24.0))
			done(Grade.BAD, "Müşteri başka kuleyle anlaştı, iki de avukat yolladı.")
		else:
			done(Grade.FAIR, "%d revize onaylandı. Kalanı bir sonraki sürüme." % _done)

	func meter() -> String:
		return "%d/%d" % [_done, MOST]

	func robot(luck: RandomNumberGenerator) -> void:
		if not game.hand.is_empty() or game.topple >= 0.0 or luck.randf() > 0.3:
			return
		var at := _find(_who)
		if at < 0:
			return
		game.lift_floor(at)
		match _want:
			Want.TOP:
				game.place(game.floors.size())
			Want.BOTTOM:
				game.place(0)
			Want.BESIDE:
				game.place(maxi(0, _find(_mate)))

	func _order() -> String:
		var who := TdProgress.floor_of(_who).title
		match _want:
			Want.TOP:
				return "%s → EN ÜSTE" % who
			Want.BOTTOM:
				return "%s → EN ALTA" % who
		return "%s ile %s YAN YANA" % [who, TdProgress.floor_of(_mate).title]

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.1)
		var show := (1.0 - ease(1.0 - mood(), 0.4)) if stage == Stage.OMEN else (1.0 if stage == Stage.LIVE else presence())
		var look := 1 if _smile > 0.0 or (stage == Stage.LEAVE and grade != Grade.BAD) else (2 if stage != Stage.OMEN and left < 5.0 else 0)
		pic(canvas, "musteri", look, Vector2(556 + 130.0 * (1.0 - show), 246.0 + 2.0 * sin(clock * 5.0)), Vector2.ONE * 1.2, 0.03 * sin(clock * (14.0 if look == 2 else 4.0)))

	func front(canvas: CanvasItem) -> void:
		if stage != Stage.LIVE:
			return
		# İstenen kat ve gideceği yer kulede işaretlidir.
		var at := _find(_who)
		if at >= 0:
			var spot := floor_spot(at)
			canvas.draw_rect(Rect2(spot - Vector2(30, 12), Vector2(60, 24)), Color(AMBER, 0.6 + 0.4 * sin(clock * 9.0)), false, 2.5)
			arrow(canvas, spot + Vector2(-34, 0), AMBER, 0.0)
		var goal := game.top_point().y - 14.0
		if _want == Want.BOTTOM:
			goal = GROUND
		elif _want == Want.BESIDE:
			var mate := _find(_mate)
			goal = floor_spot(mate).y if mate >= 0 else goal
		arrow(canvas, Vector2(CENTER + 36.0, goal), GREEN, PI)

	func over(canvas: CanvasItem) -> void:
		if stage == Stage.LIVE:
			bubble(canvas, Vector2(546, 184), "%s\n%s" % [_excuse, _order()], 150.0, 9, RetroUI.STICKER, 14.0)


## Altı Parmak üç bardağı karıştırır. Çip hangisindeyse para onda; yanlış bardaktan token dökülür.
class Bardak extends TdEvent:
	enum Step { SHOW, MIX, PICK, REVEAL }
	const TABLE := Vector2(546, 236)
	const GAP := 56.0
	var _step := Step.SHOW
	var _left := 0.9
	var _round := 0
	var _wins := 0
	var _chip := 1
	## Bardağın masadaki yeri ve o anki takası.
	var _slots := [0, 1, 2]
	var _swaps := 0
	var _pair := [0, 1]
	var _picked := -1

	func _pace() -> float:
		return 0.42 if _round == 0 else 0.3

	func _tick(delta: float) -> void:
		_left -= delta
		if _left > 0.0:
			return
		match _step:
			Step.SHOW:
				_step = Step.MIX
				_swaps = 6 if _round == 0 else 8
				_next_swap()
			Step.MIX:
				var held: int = _slots[_pair[0]]
				_slots[_pair[0]] = _slots[_pair[1]]
				_slots[_pair[1]] = held
				_swaps -= 1
				if _swaps > 0:
					_next_swap()
				else:
					_step = Step.PICK
					_left = 4.0
			Step.PICK:
				say(TABLE + Vector2(0, -90), "ÇOK DÜŞÜNDÜN!", RED)
				_next_round()
			Step.REVEAL:
				_next_round()

	func _next_swap() -> void:
		_left = _pace()
		var a := randi() % 3
		_pair = [a, (a + 1 + randi() % 2) % 3]
		game.cue("grab")

	func _next_round() -> void:
		_round += 1
		if _round >= 2:
			_timeout()
			return
		_step = Step.SHOW
		_left = 0.8
		_picked = -1
		_chip = randi() % 3

	func _cup(i: int) -> Vector2:
		var x: float = (_slots[i] - 1) * GAP
		var lift := 0.0
		if _step == Step.MIX and i in _pair:
			var other: int = _pair[1] if _pair[0] == i else _pair[0]
			var t := ease(1.0 - clampf(_left / _pace(), 0.0, 1.0), -1.8)
			x = lerpf(x, (_slots[other] - 1) * GAP, t)
			lift = sin(t * PI) * (13.0 if _pair[0] == i else -11.0)
		return TABLE + Vector2(x, -36.0 + lift)

	func click(point: Vector2) -> bool:
		if _step != Step.PICK:
			return Rect2(TABLE - Vector2(86, 66), Vector2(172, 90)).has_point(point)
		for i in 3:
			if point.distance_to(_cup(i)) < 27.0:
				_choose(i)
				return true
		return false

	func _choose(i: int) -> void:
		_picked = i
		_step = Step.REVEAL
		_left = 1.0
		var at := _cup(i)
		if i == _chip:
			_wins += 1
			pay(0.8, at + Vector2(0, -34))
			say(at + Vector2(0, -50), "BULDUN!", GREEN, 1.1)
			pop(at, AMBER, 16)
			game.cue("level")
		else:
			say(at + Vector2(0, -34), "BOŞ! TOKEN DOLU", RED, 1.1)
			for n in 5:
				game.add_enemy(TdProgress.enemy("token"), 1, at + Vector2(n * 8.0 - 16.0, 10.0))
			game.cue("squish")

	func _timeout() -> void:
		done(Grade.GREAT if _wins == 2 else (Grade.FAIR if _wins == 1 else Grade.BAD), ["Altı parmakla karıştırınca olmuyor tabii.", "Birini buldun. Kasa yine kazandı.", "İkisini de buldun! Masayı topladı, kaçıyor."][_wins])

	func meter() -> String:
		return "%d/2" % _wins

	func robot(luck: RandomNumberGenerator) -> void:
		if _step == Step.PICK and luck.randf() < 0.6:
			_choose(_chip if luck.randf() < 0.65 else (_chip + 1) % 3)

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.1)

	func front(canvas: CanvasItem) -> void:
		var show := (1.0 - ease(1.0 - mood(), 0.4)) if stage == Stage.OMEN else (1.0 if stage == Stage.LIVE else presence())
		var off := Vector2(0, -260.0 * (1.0 - show))
		# Tezgah vinç zincirine asılı gelir.
		for side: float in [-1.0, 1.0]:
			canvas.draw_line(TABLE + off + Vector2(side * 78.0, -18), TABLE + off + Vector2(side * 60.0, -260), INK, 4.0)
			canvas.draw_line(TABLE + off + Vector2(side * 78.0, -18), TABLE + off + Vector2(side * 60.0, -260), Color("9aa4bc"), 1.6)
		var busy := _cup(_pair[0]).x - TABLE.x if _step == Step.MIX else 0.0
		pic(canvas, "el", int(_step == Step.MIX), TABLE + off + Vector2(busy * 0.7, -96.0 + 3.0 * sin(clock * 6.0)), Vector2(0.72, -0.72 if _step == Step.MIX else 0.72))
		pic(canvas, "tezgah", 0, TABLE + off, Vector2.ONE)
		var order := [0, 1, 2]
		order.sort_custom(func(a: int, b: int) -> bool: return _cup(a).y < _cup(b).y)
		for i: int in order:
			var at := _cup(i) + off
			var up := 0.0
			if _step == Step.SHOW and i == _chip:
				up = 26.0 * clampf(_left * 4.0, 0.0, 1.0)
			elif _step == Step.REVEAL and (i == _picked or (i == _chip and _left < 0.55)):
				up = 26.0
			if up > 0.0 and i == _chip:
				pic(canvas, "cip", 0, at + Vector2(0, 9))
			pic(canvas, "bardak", int(up > 0.0), at - Vector2(0, up), Vector2.ONE, 0.05 * sin(clock * 9.0 + i) if _step == Step.PICK else 0.0)
			if _step == Step.PICK and stage == Stage.LIVE:
				arrow(canvas, at + Vector2(0, -28), AMBER)
		if _step == Step.PICK and stage == Stage.LIVE:
			ring(canvas, TABLE + Vector2(76, -52), 9.0, _left / 4.0, AMBER)


## Zincir mesaj kulede elden ele çıkar: halka yeşilken iletilmezse o katta patlar, tepeye varırsa slopların başına düşer.
class Zincir extends TdEvent:
	const HOPS := 5
	const OPENS := 0.55
	const WORDS := ["Bunu 5 kata ilet!!", "İletmeyenin pili %1 olur", "Müdür de iletti, GERÇEK", "Doktorlar bunu saklıyor", "SON 1 KAT KALDI!!"]
	var _hop := 0
	var _age := -0.4
	var _sent := 0
	var _spot := Vector2(CENTER + 58.0, GROUND - 20.0)
	var _flight := {}

	func fits(with: TdGame) -> bool:
		return with.floors.size() >= 2

	func _cycle() -> float:
		return maxf(0.75, 1.2 - 0.12 * _sent)

	func _floor() -> TdFloor:
		var last := game.floors.size() - 1
		return game.floors[clampi(roundi(float(_hop) / (HOPS - 1) * last), 0, last)] if last >= 0 else null

	func _tick(delta: float) -> void:
		if not _flight.is_empty():
			_flight.age += delta
			if _flight.age >= 0.55:
				_land()
			return
		var host := _floor()
		if host == null:
			return
		_spot = _spot.lerp(Vector2(CENTER + 58.0, GROUND - host.lift - host.tall * 0.5), 1.0 - exp(-14.0 * delta))
		_age += delta
		if _age > _cycle():
			host.sulk(4.0, "KÜS")
			game.warm(0.03)
			game.cue("boom")
			game.shake(3.0, 0.15)
			pop(_spot, RED, 14)
			say(_spot + Vector2(20, -16), "İLETMEDİN! LANETLENDİ", RED, 1.2)
			_restart()

	func _restart() -> void:
		_hop = 0
		_age = -0.5

	func click(point: Vector2) -> bool:
		if not _flight.is_empty() or point.distance_to(_spot) > 30.0:
			return false
		_forward()
		return true

	func _forward() -> void:
		if _age < _cycle() * OPENS:
			if _age > 0.15:
				_age = 0.0
				_hop = maxi(0, _hop - 1)
				say(_spot + Vector2(0, -20), "ERKEN! BİR KAT DÜŞTÜ", RED)
			return
		_age = 0.0
		_hop += 1
		game.cue("message")
		if _hop >= HOPS:
			_flight = {"from": game.top_point(), "to": crowd(), "age": 0.0}
			game.cue("evade")

	func _land() -> void:
		var at: Vector2 = _flight.to
		_flight = {}
		_sent += 1
		game.explode(at, 96.0, 0.0, 1.4, "olay")
		smite(at, 96.0, 0.55)
		pay(0.55, at + Vector2(0, -34))
		say(at + Vector2(0, -52), "HERKESE İLETİLDİ!", AMBER, 1.2)
		_restart()

	func _timeout() -> void:
		done(Grade.GREAT if _sent >= 2 else (Grade.FAIR if _sent == 1 else Grade.BAD), "%d zincir tamamlandı. Kimse okumadı." % _sent if _sent > 0 else "Zincir koptu. Pilin %1 oldu bile.")

	func meter() -> String:
		return "%d. kat" % mini(HOPS, _hop + 1)

	func robot(luck: RandomNumberGenerator) -> void:
		if _flight.is_empty() and _age > _cycle() * OPENS - 0.1 and luck.randf() < 0.82:
			_age = maxf(_age, _cycle() * OPENS)
			_forward()

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.12)
		for i in 12:
			var at := Vector2(fposmod(i * 71.0 + clock * (24.0 + i % 3 * 12.0), 700.0) - 30.0, 50.0 + fposmod(i * 47.0, 190.0) + 6.0 * sin(clock * 2.0 + i))
			pic(canvas, "mesaj", 0, at, Vector2.ONE * 0.45, 0.2 * sin(clock + i), Color(0.7, 0.6, 0.9, 0.35 * mood()))

	func over(canvas: CanvasItem) -> void:
		if stage == Stage.OMEN:
			return
		if not _flight.is_empty():
			var t: float = _flight.age / 0.55
			var from: Vector2 = _flight.from
			pic(canvas, "mesaj", 2, from.lerp(_flight.to, t) + Vector2(0, -90.0 * sin(t * PI)), Vector2.ONE * 1.4, clock * 14.0)
			return
		if stage != Stage.LIVE:
			return
		var share := clampf(_age / _cycle(), 0.0, 1.0)
		var open := share >= OPENS
		var pulse := 1.0 + (0.12 * sin(clock * 30.0) if open else 0.0)
		canvas.draw_circle(_spot, 27.0, Color(INK, 0.55))
		ring(canvas, _spot, 25.0, share, GREEN if open else RED)
		canvas.draw_line(_spot + Vector2.from_angle(-PI * 0.5 + TAU * OPENS) * 20.0, _spot + Vector2.from_angle(-PI * 0.5 + TAU * OPENS) * 30.0, Color.WHITE, 2.0)
		pic(canvas, "mesaj", int(open), _spot, Vector2.ONE * pulse, 0.08 * sin(clock * 12.0))
		var words: String = "ŞİMDİ!" if open else WORDS[mini(_hop, WORDS.size() - 1)]
		canvas.draw_string_outline(RetroUI.TITLE_FONT, _spot + Vector2(34, 4), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 13 if open else 9, 5, INK)
		canvas.draw_string(RetroUI.TITLE_FONT, _spot + Vector2(34, 4), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 13 if open else 9, GREEN if open else Color.WHITE)
