extends RefCounted
## Her diyarda çıkabilen olaylar: KUTUYU BOŞALT, hırsız, reklam, indirim, captcha, mahkeme. Turda bir tanesi gelir.


## Kapak iner, sayaç işler. Düğme kırılırsa patlama slopları yer; kırılmazsa slopların Hurdası da çöpe gider.
class Bosalt extends TdEvent:
	const AT := Vector2(546, 246)
	const TOUGH := 15
	var _hits := 0
	var _dent := 0.0
	var _second := 99
	var _broken := false

	func _tick(delta: float) -> void:
		_dent = maxf(0.0, _dent - delta * 6.0)
		var now := ceili(left)
		if now != _second and now <= 5:
			game.cue("danger")
		_second = now

	func click(point: Vector2) -> bool:
		if point.distance_to(AT) > 62.0:
			return false
		_strike(1)
		return true

	func _strike(count: int) -> void:
		_hits += count
		_dent = 1.0
		game.cue("yapis")
		game.shake(1.5, 0.05)
		pop(AT + Vector2(randf_range(-30, 30), -20), RED, 4)
		if _hits < TOUGH:
			return
		_broken = true
		pay(0.8, AT + Vector2(0, -50))
		say(Vector2(CENTER, 130), "DÜĞME KIRILDI!", GREEN, 1.5)
		pop(AT, RED, 30)
		game.wave_ring(AT, 300.0, Color("ffd9a0"))
		game.shake(9.0, 0.4)
		game.cue("boom")
		smite(Vector2(CENTER, 200), 420.0, 0.45, 1.0)
		done(Grade.GREAT, "Düğme kırıldı. Garantisi yoktu.")

	func on_topple(side: int, _reach: float) -> void:
		if side > 0:
			say(AT + Vector2(0, -56), "KULE DÜĞMEYE BASTI!", AMBER, 1.2)
			_strike(6)

	# Boşaltılan slopların Hurdası da çöpe gider.
	func _timeout() -> void:
		var lost := 0
		for foe in game.enemies:
			if foe.alive and not foe.is_boss():
				foe.alive = false
				lost += 1
				pop(foe.position, Color("8a90a8"), 4)
		game.warm(0.14)
		game.shake(8.0, 0.4)
		game.cue("bsod")
		say(Vector2(CENTER, 130), "KUTU BOŞALTILDI", RED, 1.6)
		done(Grade.BAD, "%d slop Hurdasıyla birlikte silindi. Kule kapağa takıldı, kurtuldu." % lost)

	func meter() -> String:
		return "%d" % ceili(left)

	func robot(luck: RandomNumberGenerator) -> void:
		if luck.randf() < 0.72:
			_strike(1)

	func back(canvas: CanvasItem) -> void:
		var alarm := 0.5 + 0.5 * sin(clock * 7.0)
		air(canvas, 0.1 + 0.14 * alarm)
		var show := (1.0 - ease(1.0 - mood(), 0.4)) if stage == Stage.OMEN else (1.0 if stage == Stage.LIVE else presence())
		var look := 4 if _broken else mini(3, _hits * 4 / TOUGH)
		pic(canvas, "bosalt", look, AT + Vector2(randf_range(-2, 2) * _dent, 130.0 * (1.0 - show)), Vector2(1.0 + 0.07 * _dent, 1.0 - 0.09 * _dent) * 1.08)

	func front(canvas: CanvasItem) -> void:
		# Kapak: süre azaldıkça iner, dişleri görünür.
		var fall := 0.0
		match stage:
			Stage.OMEN:
				fall = 0.25 * mood()
			Stage.LIVE:
				fall = lerpf(1.0, 0.25, left / data.seconds)
			Stage.LEAVE:
				fall = 0.6 * presence()
		pic(canvas, "kapak", 0, Vector2(CENTER, -24.0 + 88.0 * fall + 1.5 * sin(clock * 30.0) * float(is_live())), Vector2(3.05, 1.7))
		if stage != Stage.LIVE:
			return

		ring(canvas, AT + Vector2(0, -72), 17.0, left / data.seconds, RED if left < 5.0 else AMBER, 5.0)
		write(canvas, AT + Vector2(0, -65), str(ceili(left)), 19 if fmod(left, 1.0) > 0.7 else 16, Color.WHITE, 60.0)
		var bar := Rect2(AT.x - 52, AT.y + 38, 104, 7)
		canvas.draw_rect(bar.grow(1.5), INK)
		canvas.draw_rect(Rect2(bar.position, Vector2(bar.size.x * minf(1.0, _hits / float(TOUGH)), 6)), GREEN)


## El bir katı kapıp dolaşır. Dört vuruşta bırakır; yakalanmazsa kat kendi döner ama bir süre küstür.
class Hirsiz extends TdEvent:
	const TOUGH := 4
	var _taken := {}
	var _hits := 0
	var _hurt := 0.0
	var _angle := 0.0
	var _at := Vector2(CENTER, -60)

	func fits(with: TdGame) -> bool:
		return with.floors.size() >= 3 and with.eaten.is_empty() and with.flipped <= 0.0

	func _tick(delta: float) -> void:
		_hurt = maxf(0.0, _hurt - delta * 2.5)
		if _taken.is_empty():
			_grab(delta)
			return
		# Vuruldukça telaşlanır.
		_angle += delta * (1.25 + 0.28 * _hits) * (0.25 if _hurt > 0.3 else 1.0)
		var goal := Vector2(CENTER + 236.0 * sin(_angle), 172.0 + 62.0 * sin(_angle * 2.3))
		_at = _at.lerp(goal, 1.0 - exp(-6.0 * delta))

	func _grab(delta: float) -> void:
		if game.topple >= 0.0 or game.floors.size() < 2:
			return
		var top := game.top_point() + Vector2(0, -20)
		_at = _at.move_toward(top, 420.0 * delta)
		if _at.distance_to(top) > 4.0:
			return
		var at := randi_range(1, game.floors.size() - 1)
		var floor_ := game.floors[at]
		_taken = {"data": floor_.data, "level": floor_.level, "at": at}
		game._remove(floor_)
		game.changed.emit()
		game.cue("grab")
		say(top + Vector2(0, -44), "%s ÇALINDI!" % MelezCatalog.upper(floor_.data.title), RED, 1.4)

	func click(point: Vector2) -> bool:
		if _taken.is_empty() or point.distance_to(_at) > 46.0:
			return false
		_slap()
		return true

	func _slap() -> void:
		_hits += 1
		_hurt = 1.0
		game.cue("hit")
		pop(_at, Color("ff8f7a"), 8)
		say(_at + Vector2(0, -54), ["AY!", "PARMAĞIM!", "BEŞİNCİSİ!", "ALTINCISI DA!"][mini(_hits, 4) - 1], Color.WHITE)
		if _hits < TOUGH:
			return
		pay(0.9, _at + Vector2(0, -20))
		done(Grade.GREAT, "Kat geri alındı. Altı parmak izi bıraktı, kimlik belli.")

	func on_topple(side: int, _reach: float) -> void:
		if not _taken.is_empty() and (_at.x - CENTER) * side > 0.0:
			_hits += 1
			_slap()

	func _timeout() -> void:
		done(Grade.BAD, "Kaçtı. Kat gece taksiyle döndü, seninle konuşmuyor.")

	# Kat her durumda yerine döner.
	func _clean() -> void:
		if _taken.is_empty():
			return
		var held := _taken
		_taken = {}
		var at := mini(held.at, game.floors.size())
		game.insert(at, held.data, held.level)
		if grade == Grade.BAD and at < game.floors.size():
			game.floors[at].sulk(6.0, "KÜS")
		game.changed.emit()

	func holding() -> int:
		return int(not _taken.is_empty())

	func meter() -> String:
		return "%d/%d" % [_hits, TOUGH]

	func robot(luck: RandomNumberGenerator) -> void:
		if not _taken.is_empty() and luck.randf() < 0.28:
			_slap()

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.12)

	func over(canvas: CanvasItem) -> void:
		var at := _at
		if stage == Stage.OMEN:
			at = Vector2(CENTER, -70.0 + 60.0 * mood())
		elif stage == Stage.LEAVE:
			at = _at + Vector2(0, -260.0 * (1.0 - presence()))
		var look := 2 if _hurt > 0.35 or (stage == Stage.LEAVE and grade == Grade.GREAT) else int(not _taken.is_empty())
		if not _taken.is_empty():
			canvas.draw_set_transform(at + Vector2(0, 74), 0.25 * sin(clock * 9.0))
			TdFloor.stamp(canvas, _taken.data, _taken.level, 0, 1.0)
			canvas.draw_set_transform(Vector2.ZERO)
		# El baş aşağı sarkar: kolu yukarıdan gelir.
		pic(canvas, "el", look, at, Vector2(0.95, -0.95) * (1.0 + 0.08 * _hurt), 0.12 * sin(clock * 5.0))
		if not _taken.is_empty() and stage == Stage.LIVE:
			canvas.draw_arc(at, 48.0 + 2.0 * sin(clock * 10.0), 0, TAU, 36, Color(AMBER, 0.75), 2.5)


## Reklam açık kaldıkça para yazar, kule kendi kendine prompt yollamaz. Kapatma çarpısı kaçar, üç kaçışta yorulur.
class Reklam extends TdEvent:
	const AT := Vector2(546, 176)
	const TIRED := 3
	var _look := 0
	var _cross := AT + Vector2(56, -60)
	var _goal := AT + Vector2(56, -60)
	var _flees := 0
	var _paid := 0.0
	var _earned := 0.0
	var _calm := 0.6

	func _prepare() -> void:
		_look = randi() % 3

	func _tick(delta: float) -> void:
		_calm = maxf(0.0, _calm - delta)
		_paid += delta
		if _paid >= 1.0:
			_paid -= 1.0
			_earned += 0.12
			pay(0.12, AT + Vector2(randf_range(-40, 40), -78))
		if _flees < TIRED and _calm <= 0.0 and game.aim_point.distance_to(_cross) < 40.0:
			_flee()
		_cross = _cross.move_toward(_goal, 460.0 * delta)

	func _flee() -> void:
		_flees += 1
		_calm = 0.45
		var spots := [Vector2(420, 236), Vector2(606, 88), Vector2(470, 82), Vector2(214, 236), Vector2(606, 262), Vector2(96, 246)]
		spots = spots.filter(func(spot: Vector2) -> bool: return spot.distance_to(_cross) > 90.0)
		_goal = spots.pick_random()
		game.cue("evade")
		say(_cross + Vector2(0, -24), ["YAKALAYAMAZSIN", "30 SANİYE DAHA", "TAMAM... YORULDUM"][_flees - 1], AMBER)

	func click(point: Vector2) -> bool:
		if point.distance_to(_cross) < 22.0:
			_close()
			return true
		return Rect2(AT - Vector2(68, 70), Vector2(136, 140)).has_point(point)

	func _close() -> void:
		game.cue("close")
		pop(_cross, RED, 12)
		done(Grade.GREAT if _earned > 0.7 else Grade.FAIR, "Reklamı tam %d saniye izledin. Rekor." % roundi(age))

	func _timeout() -> void:
		done(Grade.FAIR, "Reklam bitti. Şimdi reklamın reklamı.")

	func holds_prompt() -> bool:
		return is_live()

	func meter() -> String:
		return "KULE BEKLİYOR"

	func robot(luck: RandomNumberGenerator) -> void:
		if age > 4.5 and luck.randf() < 0.28:
			_close()

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.12)

	func over(canvas: CanvasItem) -> void:
		var show := presence()
		if show <= 0.0:
			return
		var pop_ := Vector2.ONE * show * (1.0 + 0.015 * sin(clock * 6.0))
		pic(canvas, "reklam", _look, AT, pop_, 0.015 * sin(clock * 3.0))
		if stage != Stage.LIVE:
			return
		var tired := _flees >= TIRED
		var running := _cross.distance_to(_goal) > 2.0
		canvas.draw_circle(_cross, 21.0, Color(INK, 0.35))
		pic(canvas, "carpi", 2 if tired else int(fmod(clock * (14.0 if running else 3.0), 2.0)), _cross + Vector2(0, -2.0 * absf(sin(clock * 10.0)) * float(running)))
		if tired:
			arrow(canvas, _cross + Vector2(0, -20), GREEN)


## Bantta indirimli katlar geçer. Adı doğru yazılan eline gelir; bozuk yazılanın içinden slop çıkar.
class Indirim extends TdEvent:
	const LINE := 216.0
	const GAP := 104.0
	const PACE := 112.0
	var _boxes: Array[Dictionary] = []

	func _prepare() -> void:
		var pool := game.shop().filter(func(item: TdFloorData) -> bool: return not item.is_slop())
		pool.shuffle()
		var level := 1
		if not game.floors.is_empty():
			var sum := 0
			for floor_ in game.floors:
				sum += floor_.level
			level = clampi(roundi(float(sum) / game.floors.size()), 1, 4)
		for i in 6:
			var item: TdFloorData = pool[i % pool.size()]
			var fake := i % 2 == 1
			_boxes.append({"data": item, "fake": fake, "name": _misspell(item.title) if fake else item.title, "level": level + (1 if fake or i == 0 else 0), "look": randi() % 2, "tag": randi() % 2})
		_boxes.shuffle()

	# Yapay zekâ imlası: yan yana iki harf yer değiştirir ya da biri çiftlenir.
	static func _misspell(title: String) -> String:
		for attempt in 12:
			var at := randi_range(1, maxi(1, title.length() - 2))
			var other := title.substr(0, at) + title.substr(at + 1, 1) + title.substr(at, 1) + title.substr(at + 2)
			if other != title and " " not in title.substr(at, 2):
				return other
		return title + title.right(1)

	func _spot(i: int) -> Vector2:
		return Vector2(-50.0 - i * GAP + PACE * age, LINE + 1.5 * sin(clock * 9.0 + i))

	func click(point: Vector2) -> bool:
		for i in _boxes.size():
			if Rect2(_spot(i) - Vector2(40, 38), Vector2(80, 76)).has_point(point):
				_buy(i)
				return true
		return false

	func _buy(i: int) -> void:
		var box := _boxes[i]
		var at := _spot(i)
		pop(at, Color("d8a860"), 16)
		if box.fake:
			hatch("parmak", 3, at)
			say(at + Vector2(0, -56), "SAHTE ÜRÜN!", RED, 1.3)
			done(Grade.BAD, "\"%s\" diye bir şey yokmuş. İadesi de yok." % box.name)
			return
		game.drop_hand()
		game.hand = {"data": box.data, "level": box.level}
		game.changed.emit()
		say(at + Vector2(0, -50), "KAPTIN! KULEYE TAK", GREEN, 1.4)
		game.cue("level")
		done(Grade.GREAT, "%s, Sv.%d. Eski fiyatı da uydurmaydı." % [box.data.title, box.level])

	func _timeout() -> void:
		done(Grade.BAD, "Bant bitti. İndirim zaten yoktu.")

	func robot(luck: RandomNumberGenerator) -> void:
		for i in _boxes.size():
			var x := _spot(i).x
			if x > 60.0 and x < 580.0 and luck.randf() < 0.14:
				_buy(i)
				return

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.14)
		var show := mood() if stage == Stage.OMEN else (1.0 if stage == Stage.LIVE else presence())
		var y := LINE + 37.0 + 60.0 * (1.0 - show)
		canvas.draw_rect(Rect2(-12, y, 664, 11), INK)
		canvas.draw_rect(Rect2(-12, y + 1.5, 664, 8), Color("5a5470"))
		for i in 30:
			canvas.draw_rect(Rect2(fposmod(i * 24.0 + clock * PACE, 700.0) - 30.0, y + 3.0, 10, 5), Color("8a84a4"))
		if stage != Stage.LIVE:
			return
		for i in _boxes.size():
			var at := _spot(i)
			if at.x < -50.0 or at.x > 690.0:
				continue
			var box := _boxes[i]
			var lit := Rect2(at - Vector2(40, 38), Vector2(80, 76)).has_point(game.aim_point)
			pic(canvas, "kutu", box.look, at, Vector2.ONE * (1.07 if lit else 1.0))
			canvas.draw_set_transform(at + Vector2(0, 7), 0.05 * sin(clock * 4.0 + i))
			TdFloor.stamp(canvas, box.data, box.level, 0, 0.95)
			canvas.draw_set_transform(Vector2.ZERO)
			TdFloor.stars(canvas, box.level, at + Vector2(0, 11))
			canvas.draw_string(RetroUI.TITLE_FONT, at + Vector2(-37, 26), box.name, HORIZONTAL_ALIGNMENT_CENTER, 74, 9 if (box.name as String).length() < 13 else 7, INK)
			pic(canvas, "etiket", box.tag, at + Vector2(26, -32), Vector2.ONE * 0.95, 0.2 + 0.1 * sin(clock * 5.0 + i))


## "Ben robot değilim." Karidesli kareler seçilir; yanlış karede slop doğar. İki sayfa.
class Captcha extends TdEvent:
	const FROM := Vector2(484, 98)
	const CELL := 42.0
	const PAGES := 2
	var _tiles: Array[Dictionary] = []
	var _page := 0
	var _wrong := 0
	var _flash := 0.0

	func _prepare() -> void:
		_deal()

	func _deal() -> void:
		_tiles.clear()
		var good := randi_range(3, 4)
		for i in 9:
			_tiles.append({"look": (i % 4) if i < good else 4 + (i - good) % 4, "on": false, "bad": false})
		_tiles.shuffle()

	func _tick(delta: float) -> void:
		_flash = maxf(0.0, _flash - delta)

	func _cell(i: int) -> Rect2:
		return Rect2(FROM + Vector2(i % 3, i / 3) * CELL, Vector2.ONE * (CELL - 2.0))

	func click(point: Vector2) -> bool:
		for i in 9:
			if _cell(i).has_point(point):
				_mark(i)
				return true
		return Rect2(FROM - Vector2(6, 34), Vector2(CELL * 3 + 12, CELL * 3 + 40)).has_point(point)

	func _mark(i: int) -> void:
		var tile := _tiles[i]
		if tile.on or tile.bad:
			return
		if tile.look > 3:
			tile.bad = true
			_wrong += 1
			_flash = 0.4
			game.warm(0.02)
			hatch("parmak", 1, Vector2(546, 262))
			return
		tile.on = true
		game.cue("yapis")
		pay(0.07, _cell(i).get_center())
		if _tiles.any(func(other: Dictionary) -> bool: return other.look < 4 and not other.on):
			return
		_page += 1
		pay(0.4, FROM + Vector2(62, -40))
		game.cue("level")
		if _page < PAGES:
			_deal()
			return
		done(Grade.GREAT if _wrong == 0 else Grade.FAIR, "İnsan olduğun onaylandı. Belge e-postana gelmeyecek." if _wrong == 0 else "%d yanlışla geçtin. Sistem seni \"kısmen insan\" saydı." % _wrong)

	func _timeout() -> void:
		done(Grade.FAIR if _page > 0 else Grade.BAD, "Süre doldu. Resmen robotsun." if _page == 0 else "Yarı insan çıktın. Alt yarı olabilir.")

	func meter() -> String:
		return "%d/%d" % [_page, PAGES]

	func robot(luck: RandomNumberGenerator) -> void:
		if luck.randf() > 0.6:
			return
		var wild := luck.randf() < 0.1
		for i in 9:
			if not _tiles[i].on and not _tiles[i].bad and (_tiles[i].look < 4) != wild:
				_mark(i)
				return

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.1)

	func over(canvas: CanvasItem) -> void:
		var show := presence()
		if show <= 0.0:
			return
		var off := Vector2(180.0 * (1.0 - show), 0)
		var box := Rect2(FROM - Vector2(6, 34) + off, Vector2(CELL * 3 + 10, CELL * 3 + 38))
		canvas.draw_rect(box.grow(2.0), INK)
		canvas.draw_rect(box, Color("fff8ea") if _flash <= 0.0 else Color("ffc0b8"))
		canvas.draw_rect(Rect2(box.position, Vector2(box.size.x, 30)), Color("3f86d8"))
		canvas.draw_string(ThemeDB.fallback_font, box.position + Vector2(6, 11), "İçinde şundan olan kareler:", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
		canvas.draw_string(RetroUI.TITLE_FONT, box.position + Vector2(6, 25), "KARİDES", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
		for i in 9:
			var tile := _tiles[i]
			var cell := _cell(i)
			var at := cell.get_center() + off
			var lit := cell.has_point(game.aim_point)
			pic(canvas, "karo", tile.look, at, Vector2.ONE * (0.84 if tile.on else (1.02 if lit else 0.98)))
			if tile.on:
				canvas.draw_circle(at + Vector2(-13, -13), 8.0, INK)
				canvas.draw_circle(at + Vector2(-13, -13), 6.5, GREEN)
				canvas.draw_polyline(PackedVector2Array([at + Vector2(-16, -13), at + Vector2(-14, -10), at + Vector2(-10, -16)]), Color.WHITE, 2.0)
			elif tile.bad:
				canvas.draw_rect(Rect2(cell.position + off, cell.size), Color(RED, 0.5))
				write(canvas, at + Vector2(0, 5), "HAYIR", 11, Color.WHITE, 60.0)


## İki kat davalıktır. Seçilen iki kat güçlenir, öbürü bir süre küser; karar verilmezse ikisi de.
class Mahkeme extends TdEvent:
	const PLEAS := ["Ben taşıyorum burayı!", "O bana terlik attı.", "Kuleyi tek başıma yaptım.", "O zaten yapay, bana bak!", "Çayımı içti hâkim bey.", "Üstüme oturuyor yıllardır.", "Parmak sayısı yalan!", "Şahidim var: karides."]
	const BLESSING := 22.0
	var _pair: Array[TdFloor] = []
	var _pleas: Array = []
	var _verdict := -1

	func fits(with: TdGame) -> bool:
		return with.floors.size() >= 3

	func _begin() -> void:
		var order := game.floors.duplicate()
		order.shuffle()
		# İkisi yan yana çıkarsa balonlar üst üste biner; en uzaktaki çift seçilir.
		order.sort_custom(func(a: TdFloor, b: TdFloor) -> bool: return a.lift < b.lift)
		var first := randi() % maxi(1, order.size() / 2)
		_pair.assign([order[first], order[first + maxi(1, order.size() / 2)]])
		_pleas = PLEAS.duplicate()
		_pleas.shuffle()
		game.cue("devril_dip")

	func _alive() -> bool:
		return _pair.size() == 2 and _pair.all(func(floor_: Variant) -> bool: return is_instance_valid(floor_) and floor_ in game.floors)

	func _tick(_delta: float) -> void:
		if not _alive():
			done(Grade.FAIR, "Taraflardan biri ortadan kayboldu. Dava düştü.")

	func _box(i: int) -> Rect2:
		var x := CENTER + (112.0 if i == 0 else -112.0)
		return Rect2(x - 62.0, GROUND - _pair[i].lift - _pair[i].tall * 0.5 - 17.0, 124, 34)

	func click(point: Vector2) -> bool:
		if not _alive():
			return false
		var at := game.floor_at(point)
		for i in 2:
			if _box(i).has_point(point) or (at >= 0 and game.floors[at] == _pair[i]):
				_judge(i)
				return true
		return false

	func _judge(i: int) -> void:
		_verdict = i
		_pair[i].bless = BLESSING
		_pair[1 - i].sulk(8.0, "KÜS")
		pay(0.5, Vector2(546, 190))
		game.cue("devril_dip")
		game.shake(3.0, 0.15)
		game.wave_ring(Vector2(CENTER, GROUND - _pair[i].lift - 12.0), 50.0, AMBER)
		done(Grade.GREAT, "%s haklı: %d saniye iki kat güçlü. %s küstü." % [_pair[i].data.title, int(BLESSING), _pair[1 - i].data.title])

	func _timeout() -> void:
		for floor_ in _pair:
			floor_.sulk(5.0, "KÜS")
		done(Grade.BAD, "Karar çıkmadı. İkisi de küs, hâkim 404 verdi.")

	func robot(luck: RandomNumberGenerator) -> void:
		if age > 1.5 and luck.randf() < 0.35 and _alive():
			_judge(luck.randi() % 2)

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.14)
		var show := (1.0 - ease(1.0 - mood(), 0.4)) if stage == Stage.OMEN else (1.0 if stage == Stage.LIVE else presence())
		var look := 1 if _verdict >= 0 else (2 if (stage == Stage.LEAVE and grade == Grade.BAD) or fmod(clock, 4.0) < 0.5 else 0)
		pic(canvas, "hakim", look, Vector2(556 + 140.0 * (1.0 - show), 244.0), Vector2.ONE * 1.2)

	func over(canvas: CanvasItem) -> void:
		if stage != Stage.LIVE or not _alive():
			return
		for i in 2:
			var box := _box(i)
			var lit := box.has_point(game.aim_point)
			var tint := [Color("ffb0a0"), Color("a8d8ff")][i] as Color
			var edge := box.position.x if i == 0 else box.end.x
			var spot := Vector2(CENTER + (28.0 if i == 0 else -28.0), box.get_center().y)
			canvas.draw_line(Vector2(edge, spot.y), spot, INK, 5.0)
			canvas.draw_line(Vector2(edge, spot.y), spot, tint, 2.5)
			canvas.draw_rect(box.grow(3.0 if lit else 1.5), AMBER if lit else INK)
			canvas.draw_rect(box, tint)
			canvas.draw_string(RetroUI.TITLE_FONT, box.position + Vector2(0, 12), "%s Sv.%d" % [_pair[i].data.title, _pair[i].level], HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 9, INK)
			canvas.draw_string(ThemeDB.fallback_font, box.position + Vector2(0, 25), "\"%s\"" % _pleas[i], HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 8, RetroUI.TEXT_DARK)
