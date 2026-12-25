extends RefCounted
## 5. diyar, Ana Model'in Tapınağı: bitmeyen güncelleme, bakan göz, insan mı robot mu, çalınan çizimler.


## Güncelleme penceresi yer değiştirir. ERTELE'ye her basış prompt'u güçlendirir; çubuk dolarsa katların yeri karışır.
class Guncelleme extends TdEvent:
	const BOX := Vector2(142, 66)
	const SPOTS := [Vector2(112, 252), Vector2(212, 246), Vector2(430, 232), Vector2(546, 110), Vector2(550, 190), Vector2(540, 256)]
	const NOTES := ["Yeni: daha yavaş açılış", "Düzeltildi: çalışan her şey", "Katlar yeniden sıralanacak", "Boyut: 48 GB (yalnız simge)", "Ertelemeyi ertelediniz", "Geri dönüş yoktur"]
	var _spot := Vector2(546, 190)
	var _fill := 0.0
	var _put_off := 0
	var _updates := 0
	var _swapped := false
	var _pop := 0.0

	func _prepare() -> void:
		_move()

	func _move() -> void:
		var open := SPOTS.filter(func(spot: Vector2) -> bool: return spot.distance_to(_spot) > 120.0)
		_spot = open.pick_random()
		_fill = 0.0
		_pop = 0.0
		# İki düğmenin yeri de karışır.
		_swapped = randf() < 0.5

	func _span() -> float:
		return maxf(1.55, 3.3 * pow(0.88, _put_off))

	func _tick(delta: float) -> void:
		_pop = minf(1.0, _pop + delta * 5.0)
		_fill += delta / _span()
		if _fill >= 1.0:
			_update()

	func _update() -> void:
		_updates += 1
		_put_off = maxi(0, _put_off - 2)
		for i in 2:
			if game.floors.size() > 1:
				var a := randi() % game.floors.size()
				game.swap_floors(a, (a + 1 + randi() % (game.floors.size() - 1)) % game.floors.size())
		say(Vector2(CENTER, 130), "KATLAR GÜNCELLENDİ!", RED, 1.3)
		game.cue("bsod")
		_move()

	func _button(first: bool) -> Rect2:
		return Rect2(_spot + Vector2(-64 if first else 3, 8), Vector2(61, 19))

	func click(point: Vector2) -> bool:
		if not Rect2(_spot - BOX * 0.5, BOX).has_point(point):
			return false
		if _button(not _swapped).grow(2.0).has_point(point):
			_postpone()
		elif _button(_swapped).has_point(point):
			_update()
		return true

	func _postpone() -> void:
		_put_off += 1
		pay(0.13, _spot + Vector2(0, -36))
		game.cue("close")
		_move()

	func _timeout() -> void:
		done(Grade.GREAT if _updates == 0 else (Grade.FAIR if _put_off > 2 else Grade.BAD), "Güncelleme yarına kaldı. Yarın da yarına kalacak." if _updates == 0 else "%d kez güncellendi. Hiçbir şey değişmedi, yerleri hariç." % _updates)

	func charge(_by_hand: bool) -> float:
		return 1.0 + 0.2 * mini(7, _put_off)

	func meter() -> String:
		return "x%.1f" % charge(true)

	func robot(luck: RandomNumberGenerator) -> void:
		if _fill > 0.35 and luck.randf() < 0.68:
			_postpone()

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.16)
		# Gökte dönen yükleme halkası.
		for i in 10:
			var a := i * TAU / 10.0 + clock * 2.4
			canvas.draw_circle(Vector2(CENTER, 120) + Vector2.from_angle(a) * 92.0, 4.0 + i * 0.8, Color("bfe0ff", (0.08 + i * 0.05) * mood()))

	func over(canvas: CanvasItem) -> void:
		if stage != Stage.LIVE:
			return
		var size := BOX * (0.6 + 0.4 * _pop)
		var box := Rect2(_spot - size * 0.5, size)
		canvas.draw_rect(box.grow(2.0), INK)
		canvas.draw_rect(box, RetroUI.PANEL_BEIGE)
		canvas.draw_rect(Rect2(box.position, Vector2(box.size.x, 14)), Color("3a6fd8"))
		if _pop < 0.8:
			return
		canvas.draw_string(RetroUI.TITLE_FONT, box.position + Vector2(5, 11), "GÜNCELLEME %%%d" % int(_fill * 100.0), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)
		canvas.draw_string(ThemeDB.fallback_font, box.position + Vector2(0, 24), NOTES[(_put_off + _updates) % NOTES.size()], HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 8, INK)
		var bar := Rect2(box.position + Vector2(7, 28), Vector2(box.size.x - 14, 8))
		canvas.draw_rect(bar.grow(1.0), INK)
		canvas.draw_rect(Rect2(bar.position, Vector2(bar.size.x * _fill, 8)), Color("4aa0ff") if _fill < 0.65 else RED)
		TdEvent.button(canvas, _button(not _swapped), "ERTELE", GREEN, 10, fmod(clock, 0.5) < 0.25)
		TdEvent.button(canvas, _button(_swapped), "ŞİMDİ", Color("b8ac98"), 10, false)


## Ana Model'in gözü gezer. Kapalıyken elle prompt dört kat güçlüdür; açıkken tıklayan yakalanır.
class Goz extends TdEvent:
	enum Lid { SHUT, PEEK, OPEN }
	const AT := Vector2(536, 138)
	var _lid := Lid.SHUT
	var _wait := 1.8
	var _caught := false
	var _times := 0
	var _calm := 0
	var _shots := 0

	func _tick(delta: float) -> void:
		_wait -= delta
		if _wait > 0.0:
			return
		match _lid:
			Lid.SHUT:
				_lid = Lid.PEEK
				_wait = 0.65
				game.cue("danger")
			Lid.PEEK:
				_lid = Lid.OPEN
				_wait = randf_range(1.0, 1.7)
				_caught = false
				game.cue("horn")
			Lid.OPEN:
				_lid = Lid.SHUT
				_wait = randf_range(1.5, 2.6)
				if not _caught:
					_calm += 1
					pay(0.24, AT + Vector2(0, 60))

	func on_prompt() -> void:
		if _lid != Lid.OPEN:
			_shots += 1
			return
		if _caught:
			return
		_caught = true
		_times += 1
		game.warm(0.06)
		game.shake(5.0, 0.25)
		game.cue("rage")
		say(game.aim_point + Vector2(0, -24), "SENİ GÖRDÜ!", RED, 1.2)
		if not game.floors.is_empty():
			(game.floors.pick_random() as TdFloor).sulk(3.0, "KORKTU")

	func charge(by_hand: bool) -> float:
		return 4.0 if by_hand and _lid != Lid.OPEN else 1.0

	func _timeout() -> void:
		done(Grade.GREAT if _times == 0 and _calm > 1 else (Grade.FAIR if _times < 2 else Grade.BAD), "Hiç görülmedin. Kapağın altında bir gölgesin." if _times == 0 else "%d kez göz göze geldiniz. Tuhaftı." % _times)

	func meter() -> String:
		return ["TIKLA! x4", "DUR...", "KIPIRDAMA!"][_lid]

	func robot(luck: RandomNumberGenerator) -> void:
		if _lid == Lid.SHUT or luck.randf() < 0.1:
			for i in 2:
				game._click_left = 0.0
				game.send_prompt()

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.2 if _lid != Lid.OPEN else 0.3, data.tint if _lid == Lid.OPEN else Color("4a3a8a"))
		var show := mood() if stage == Stage.OMEN else (1.0 if stage == Stage.LIVE else presence())
		var look := 0 if stage != Stage.LIVE else int(_lid)
		var squash := 1.0 + 0.03 * sin(clock * 3.0)
		pic(canvas, "goz", look, AT + Vector2(0, -190.0 * (1.0 - ease(show, 0.4))), Vector2(squash, 2.0 - squash) * (1.0 if look != 2 else 1.06))

	func front(canvas: CanvasItem) -> void:
		if stage != Stage.LIVE or _lid != Lid.OPEN:
			return
		# Bakışın ışığı imleci izler.
		var way := (game.aim_point - AT).normalized()
		var side := way.orthogonal()
		var far := AT + way * 760.0
		var tint := Color("ff5a6a") if _caught else Color("7fe8ff")
		canvas.draw_colored_polygon(PackedVector2Array([AT + side * 13.0, AT - side * 13.0, far - side * 150.0, far + side * 150.0]), Color(tint, 0.2))
		canvas.draw_colored_polygon(PackedVector2Array([AT + side * 8.0, AT - side * 8.0, far - side * 70.0, far + side * 70.0]), Color(tint, 0.16))

	func over(canvas: CanvasItem) -> void:
		if stage == Stage.LIVE:
			write(canvas, AT + Vector2(0, 80), ["UYUYOR: TIKLA!", "UYANIYOR...", "KIPIRDAMA!"][_lid], 13, [GREEN, AMBER, RED][_lid])


## İki kese kâğıdı da "insanım" der. Sözüne bakıp insan olan seçilir; robot seçilirse arkadaşları gelir.
class Turing extends TdEvent:
	const ROUNDS := 3
	const SEATS := [Vector2(150, 252), Vector2(490, 252)]
	## [insanın sözü, robotun sözü]
	const TALK := [
		["Şarjım bitiyo, hızlı ol", "Merhaba! Size nasıl yardımcı olabilirim?"], ["Pazartesiden nefret ediyorum", "Pazartesi, haftanın birinci günüdür."],
		["Makarnayı fazla tuzlamışım ya", "Makarnayı altı parmağımla yerim."], ["Valla bilmiyorum kardeş", "Harika bir soru! Üç maddede özetleyeyim:"],
		["Çorabımın teki yine kayıp", "Her insan gibi 2,4 çorap giyerim."], ["Şifremi unuttum, yine", "Ben insanım. İnsanlar insandır. Merhaba."],
		["Dün gece hiç uyumadım", "Uyku modum güncel ve kararlıdır."], ["Of, karnım acıktı", "Akşamları enerji tüketmeyi severim."],
		["Bu kule niye sallanıyo?", "Kule sallanmıyor. Siz de sallanmıyorsunuz."], ["Kumandayı kim aldı yine", "Kumandayı aldığım için özür dilerim. Almadım."],
		["Bi dakka, kapı çaldı", "Kapıyı duydum. Kulaklarımla. İkisiyle de."], ["Yarın başlarım, söz", "Görevi 0,3 saniyede tamamladım, dostum insan."],
	]
	var _order: Array = []
	var _round := 0
	var _human := 0
	var _wait := 0.0
	var _picked := -1
	var _right := 0

	func _prepare() -> void:
		_order = range(TALK.size())
		_order.shuffle()
		_human = randi() % 2

	func _tick(delta: float) -> void:
		if _picked < 0:
			_wait += delta
			if _wait > 4.8:
				say(Vector2(CENTER, 150), "İKİSİ DE SIKILDI", AMBER)
				_next()
			return
		_wait -= delta
		if _wait <= 0.0:
			_next()

	func _next() -> void:
		_round += 1
		_picked = -1
		_wait = 0.0
		_human = randi() % 2
		if _round >= ROUNDS:
			_timeout()

	func click(point: Vector2) -> bool:
		if _picked >= 0:
			return false
		for i in 2:
			if Rect2(SEATS[i] - Vector2(72, 92), Vector2(144, 136)).has_point(point):
				_choose(i)
				return true
		return false

	func _choose(i: int) -> void:
		_picked = i
		_wait = 1.0
		var at: Vector2 = SEATS[i] + Vector2(0, -44)
		if i == _human:
			_right += 1
			pay(0.5, at)
			say(at + Vector2(0, -18), "İNSANMIŞ!", GREEN, 1.0)
			game.cue("level")
		else:
			say(at + Vector2(0, -18), "BİP BOP. ROBOTTU!", RED, 1.0)
			hatch("yalaka", 1, SEATS[i])
			game.warm(0.03)

	func _timeout() -> void:
		done([Grade.BAD, Grade.FAIR, Grade.FAIR, Grade.GREAT][_right], ["Üçü de robottu sanıyorsun. Belki sen de öylesin.", "Bir insan bulundu. Geçmiş olsun.", "İki insan bulundu, çay içiyorlar.", "Üçünü de bildin. Demek ki insansın. Sanırım."][_right])

	func meter() -> String:
		return "%d/%d" % [_right, ROUNDS]

	func robot(luck: RandomNumberGenerator) -> void:
		if _picked < 0 and _wait > 1.5 and luck.randf() < 0.5:
			_choose(_human if luck.randf() < 0.75 else 1 - _human)

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.16)
		var show := (1.0 - ease(1.0 - mood(), 0.4)) if stage == Stage.OMEN else (1.0 if stage == Stage.LIVE else presence())
		for i in 2:
			var look := 0 if _picked < 0 else (1 if i == _human else 2)
			pic(canvas, "kisi", look, SEATS[i] + Vector2(0, 120.0 * (1.0 - show) + 2.0 * absf(sin(clock * 4.0 + i))), Vector2.ONE * 1.25, 0.04 * sin(clock * 3.0 + i * 2.0))

	func over(canvas: CanvasItem) -> void:
		if stage != Stage.LIVE or _round >= ROUNDS:
			return
		var talk: Array = TALK[_order[_round]]
		for i in 2:
			bubble(canvas, SEATS[i] + Vector2(0, -48), talk[0 if i == _human else 1], 132.0, 9, RetroUI.STICKER if _picked < 0 else (Color("d8f7c8") if i == _human else Color("ffc8c0")))
		if _picked < 0:
			ring(canvas, Vector2(CENTER, 62), 9.0, 1.0 - _wait / 4.8, AMBER)


## Pençeler duvardaki çizimleri eğitim verisi diye toplar. İki tıkta bırakırlar; giden çizimin ucube kopyası iner.
class Cizim extends TdEvent:
	const PLACES := [Vector2(92, 238), Vector2(206, 232), Vector2(436, 232), Vector2(566, 226)]
	const COPY := "ÇOK BENZER KOPYASI ÇIKTI!"
	var _sheets: Array[Dictionary] = []
	var _claws: Array[Dictionary] = []
	var _wait := 0.3
	var _saved := 0

	func _prepare() -> void:
		var looks := range(5)
		looks.shuffle()
		for i in PLACES.size():
			_sheets.append({"home": PLACES[i], "at": PLACES[i], "look": looks[i], "held": false, "gone": false})

	func _tick(delta: float) -> void:
		_wait -= delta
		var free := _sheets.filter(func(sheet_: Dictionary) -> bool: return not sheet_.held and not sheet_.gone)
		if _wait <= 0.0 and left > 2.8 and not free.is_empty():
			_wait = 1.55
			var goal: Dictionary = free.pick_random()
			goal.held = true
			_claws.append({"sheet": goal, "at": Vector2(goal.home.x, -10.0), "grip": false, "hits": 0, "hurt": 0.0, "off": false})
			game.cue("vinc")
		for claw in _claws:
			claw.hurt = maxf(0.0, claw.hurt - delta * 4.0)
			var goal: Dictionary = claw.sheet
			if claw.off:
				claw.at.y -= 420.0 * delta
			elif not claw.grip:
				claw.at.y = minf(goal.home.y - 32.0, claw.at.y + 260.0 * delta)
				if claw.at.y >= goal.home.y - 32.0:
					claw.grip = true
					game.cue("grab")
			else:
				claw.at.y -= (74.0 if claw.hurt <= 0.0 else 0.0) * delta
				goal.at = claw.at + Vector2(0, 32)
				if claw.at.y < 12.0:
					goal.gone = true
					claw.off = true
					say(Vector2(goal.home.x, 70), COPY, RED, 1.3)
					game.add_enemy(TdProgress.enemy("halu"), -1 if goal.home.x < CENTER else 1, Vector2(goal.home.x, 40.0))
					game.cue("squish")
		_claws = _claws.filter(func(claw: Dictionary) -> bool: return claw.at.y > -40.0)
		for sheet_ in _sheets:
			if not sheet_.held:
				sheet_.at = (sheet_.at as Vector2).move_toward(sheet_.home, 340.0 * delta)

	func click(point: Vector2) -> bool:
		for claw in _claws:
			if not claw.off and point.distance_to(claw.at + Vector2(0, 14)) < 36.0:
				_poke(claw)
				return true
		return false

	func _poke(claw: Dictionary) -> void:
		claw.hits += 1
		claw.hurt = 1.0
		game.cue("hit")
		pop(claw.at, Color("c77dff"), 6)
		if claw.hits < 2:
			return
		claw.off = true
		claw.sheet.held = false
		_saved += 1
		pay(0.17, claw.at + Vector2(0, -20))
		say(claw.at + Vector2(0, -36), ["BIRAKTI!", "TELİF HAKKI!", "O BENİM ÇİZİMİM!"].pick_random(), GREEN, 0.9)

	func on_topple(side: int, _reach: float) -> void:
		for claw in _claws:
			if not claw.off and (claw.at.x - CENTER) * side > 0.0:
				claw.hits = 1
				_poke(claw)

	func _timeout() -> void:
		var kept := _sheets.filter(func(sheet_: Dictionary) -> bool: return not sheet_.gone).size()
		pay(0.2 * kept, Vector2(CENTER, 150))
		done(Grade.GREAT if kept == 4 else (Grade.FAIR if kept > 1 else Grade.BAD), "%d çizim duvarda kaldı. Beş parmaklı elin hâlâ en iyisi." % kept if kept > 0 else "Hepsi gitti. Yarın \"kendi tarzı\" diye satacak.")

	func meter() -> String:
		return "%d/4 duvarda" % _sheets.filter(func(sheet_: Dictionary) -> bool: return not sheet_.gone).size()

	func robot(luck: RandomNumberGenerator) -> void:
		for claw in _claws:
			if not claw.off and luck.randf() < 0.75:
				_poke(claw)
				return

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.14)

	func over(canvas: CanvasItem) -> void:
		var show := mood() if stage == Stage.OMEN else (1.0 if stage == Stage.LIVE else presence())
		for sheet_ in _sheets:
			var tint := Color(1, 1, 1, show)
			if sheet_.gone:
				canvas.draw_rect(Rect2(sheet_.home - Vector2(19, 15), Vector2(38, 30)), Color(INK, 0.3 * show))
				canvas.draw_rect(Rect2(sheet_.home - Vector2(19, 15), Vector2(38, 30)), Color(1, 1, 1, 0.3 * show), false, 1.5)
				write(canvas, sheet_.home + Vector2(0, 4), "ALINDI", 8, Color(RED, show), 60.0, 3)
			else:
				pic(canvas, "cizim", sheet_.look, sheet_.at, Vector2.ONE * 1.05, 0.05 * sin(clock * (18.0 if sheet_.held else 2.0) + sheet_.home.x), tint)
		for claw in _claws:
			var at: Vector2 = claw.at + Vector2(randf_range(-2, 2) * claw.hurt, 0)
			canvas.draw_line(Vector2(at.x, -10), at + Vector2(0, -20), INK, 5.0)
			canvas.draw_line(Vector2(at.x, -10), at + Vector2(0, -20), Color("a08ad8"), 2.0)
			pic(canvas, "pence", int(claw.grip and not claw.off), at, Vector2.ONE * (1.15 + 0.12 * claw.hurt), 0.0, Color(1.6, 1.1, 1.1) if claw.hurt > 0.4 else Color.WHITE)
			if claw.grip and not claw.off:
				canvas.draw_arc(at + Vector2(0, 14), 33.0 + 2.0 * sin(clock * 12.0), 0, TAU, 30, Color(RED, 0.8), 2.0)
