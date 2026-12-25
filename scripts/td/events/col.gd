extends RefCounted
## 4. diyar, Prompt Çölü: kum fırtınası, Slopcoin, HEPSİNİ KABUL ET düğmesi ve Timsah Hava Yolları.


## Rüzgâr katları kuma gömer: gömülen kat çalışmaz. Üstüne imleç sürtülünce açılır; tertemiz kule rüzgârla hızlanır.
class Kum extends TdEvent:
	const BURIED := 0.55
	## Kat kimliği -> üstündeki kum (0-1).
	var _dust := {}
	var _wait := 0.2
	var _last := Vector2.ZERO
	var _cleaned := 0
	var _clear_time := 0.0
	var _gust := 0.0

	func _begin() -> void:
		_last = game.aim_point

	func _dust_of(floor_: TdFloor) -> float:
		return _dust.get(floor_.get_instance_id(), 0.0)

	func _tick(delta: float) -> void:
		_gust = maxf(0.0, _gust - delta)
		_wait -= delta
		if _wait <= 0.0 and left > 2.0 and not game.floors.is_empty():
			_wait = 2.7
			_gust = 0.8
			game.cue("fan")
			var order := game.floors.duplicate()
			order.shuffle()
			for i in 1 + order.size() / 4:
				_dust[order[i].get_instance_id()] = 1.0
		var moved := game.aim_point.distance_to(_last)
		_last = game.aim_point
		var clear := true
		for i in game.floors.size():
			var floor_ := game.floors[i]
			if _dust_of(floor_) <= 0.0:
				continue
			if absf(game.aim_point.x - CENTER) < 46.0 and absf(game.aim_point.y - floor_spot(i).y) < floor_.tall * 0.5 + 5.0:
				_wipe(i, minf(moved, 60.0) / 130.0)
			if _dust_of(floor_) > BURIED:
				floor_.sulk(0.2, "")
				clear = false
		_clear_time += delta * float(clear)

	func _wipe(at: int, amount: float) -> void:
		if amount <= 0.0:
			return
		var floor_ := game.floors[at]
		var now := maxf(0.0, _dust_of(floor_) - amount)
		_dust[floor_.get_instance_id()] = now
		if not game.quiet and randf() < 0.5:
			pop(game.aim_point, Color("f0c878"), 2)
		if now <= 0.0:
			_cleaned += 1
			pay(0.13, floor_spot(at) + Vector2(46, 0))
			game.cue("yapis")

	func _timeout() -> void:
		var share := _clear_time / data.seconds
		done(Grade.GREAT if share > 0.5 else (Grade.FAIR if _cleaned > 0 else Grade.BAD), "%d kat kumdan çıkarıldı." % _cleaned if _cleaned > 0 else "Kule plaj oldu. Şezlong kiralıyorlar.")

	func _is_clear() -> bool:
		return game.floors.all(func(floor_: TdFloor) -> bool: return _dust_of(floor_) <= BURIED)

	func tempo() -> float:
		return 1.4 if _is_clear() else 1.0

	func walk() -> float:
		return 0.85

	func meter() -> String:
		return "HIZ x1.4" if _is_clear() else "KUMU SİL!"

	func robot(luck: RandomNumberGenerator) -> void:
		for i in game.floors.size():
			if _dust_of(game.floors[i]) > 0.0 and luck.randf() < 0.75:
				_wipe(i, 0.55)
				return

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.24)

	func front(canvas: CanvasItem) -> void:
		var show := mood()
		canvas.draw_rect(Rect2(-12, -12, 664, 384), Color("e0a050", (0.1 + 0.16 * _gust) * show))
		for i in 54:
			var pace := 380.0 + i % 5 * 70.0
			var at := Vector2(fposmod(i * 137.0 + clock * pace, 720.0) - 40.0, fposmod(i * 71.0 + clock * 40.0, 290.0) + 20.0)
			canvas.draw_rect(Rect2(at.round(), Vector2(12 + i % 4 * 7, 1 + i % 2)), Color("ffdfa8", (0.4 + 0.4 * _gust) * show))
		if stage != Stage.LIVE:
			return
		var worst := -1
		for i in game.floors.size():
			var dust := _dust_of(game.floors[i])
			if dust <= 0.0:
				continue
			var spot := floor_spot(i)
			pic(canvas, "kum", int(clock * 2.0 + i) % 2, spot + Vector2(0, 2), Vector2(1.02, 0.25 + 0.6 * dust), 0.03 * sin(clock * 20.0) * dust, Color(1, 1, 1, 0.45 + 0.55 * dust))
			if dust > BURIED:
				worst = i
		if worst >= 0:
			# Silme hareketini gösteren ok çifti.
			var spot := floor_spot(worst) + Vector2(10.0 * sin(clock * 9.0), 0)
			arrow(canvas, spot + Vector2(58, 0), AMBER, 0.0)
			arrow(canvas, spot + Vector2(-58, 0), AMBER, PI)


## Slopcoin tırmanır. SAT'a ne kadar geç basılırsa o kadar çok Hurda; çakılırsa hiç yok, üstelik para kuleye düşer.
class Slopcoin extends TdEvent:
	const SCREEN := Rect2(474, 104, 144, 80)
	const BUTTON := Rect2(490, 226, 112, 30)
	const NAMES := ["SLOPCOIN", "KARİDESCOIN"]
	var _round := 0
	var _age := 0.0
	var _crash := 0.0
	var _points: Array[float] = []
	var _wait := 0.0
	var _sold := 0.0
	var _total := 0.0
	var _rest := 0.0
	var _falling := {}

	func _prepare() -> void:
		_crash = randf_range(2.8, 6.4)

	func _price() -> float:
		return 0.22 * exp(0.36 * _age) * (1.0 + 0.05 * sin(_age * 9.0))

	func _tick(delta: float) -> void:
		if not _falling.is_empty():
			_falling.speed += 700.0 * delta
			_falling.at.y += _falling.speed * delta
			_falling.at.x = lerpf(_falling.at.x, CENTER, 1.0 - exp(-4.0 * delta))
			if _falling.at.y > game.top_point().y:
				if not game.floors.is_empty():
					scratch(game.floors[-1], 0.25)
				game.warm(0.05)
				game.cue("boom")
				game.shake(5.0, 0.2)
				pop(_falling.at, Color("8a8072"), 14)
				_falling = {}
		if _rest > 0.0:
			_rest -= delta
			if _rest <= 0.0:
				_round += 1
				if _round >= NAMES.size():
					_timeout()
					return
				_age = 0.0
				_sold = 0.0
				_points.clear()
				_prepare()
			return
		_age += delta
		_wait -= delta
		if _wait <= 0.0:
			_wait = 0.1
			_points.append(_price())
		if _age >= _crash:
			_points.append(0.0)
			_rest = 1.3
			game.cue("bsod")
			say(Vector2(546, 96), "ÇAKILDI!", RED, 1.3)
			_falling = {"at": Vector2(560, 60), "speed": -160.0}

	func click(point: Vector2) -> bool:
		if not BUTTON.grow(4.0).has_point(point) and not Rect2(466, 86, 160, 116).has_point(point):
			return false
		_sell()
		return true

	func _sell() -> void:
		if _rest > 0.0:
			return
		_sold = _price()
		_total += _sold
		_rest = 1.3
		pay(_sold, Vector2(546, 100))
		game.cue("level")
		pop(Vector2(546, 150), AMBER, 16)

	func _timeout() -> void:
		done(Grade.GREAT if _total > 1.6 else (Grade.FAIR if _total > 0.0 else Grade.BAD), "Zirvede olmasa da sattın. Danışman oldun." if _total > 0.0 else "Satmadın. \"Uzun vadeli tutuyorum\" diyorsun.")

	func meter() -> String:
		return NAMES[mini(_round, 1)]

	func robot(luck: RandomNumberGenerator) -> void:
		if _rest <= 0.0 and _age > 2.6 and luck.randf() < 0.3:
			_sell()

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.14)

	func front(canvas: CanvasItem) -> void:
		var show := (1.0 - ease(1.0 - mood(), 0.4)) if stage == Stage.OMEN else (1.0 if stage == Stage.LIVE else presence())
		var off := Vector2(190.0 * (1.0 - show), 0)
		pic(canvas, "borsa", 0, Vector2(546, 154) + off, Vector2.ONE)
		var screen := Rect2(SCREEN.position + off, SCREEN.size)
		for i in 4:
			canvas.draw_line(screen.position + Vector2(2, 14 + i * 17), screen.position + Vector2(screen.size.x - 2, 14 + i * 17), Color("2c4a4a", 0.7), 1.0)
		if not _points.is_empty():
			var top := maxf(1.0, _points.max() * 1.15)
			var line := PackedVector2Array()
			for i in _points.size():
				line.append(screen.position + Vector2(4.0 + (screen.size.x - 36.0) * i / maxf(18.0, _points.size() - 1.0), screen.size.y - 8.0 - (screen.size.y - 26.0) * _points[i] / top))
			var fell := _points[-1] <= 0.0
			var tint := RED if fell else GREEN
			if line.size() > 1:
				var fill := line.duplicate()
				fill.append(Vector2(line[-1].x, screen.end.y - 6))
				fill.append(Vector2(line[0].x, screen.end.y - 6))
				if not fell:
					canvas.draw_colored_polygon(fill, Color(tint, 0.2))
				canvas.draw_polyline(line, INK, 5.0)
				canvas.draw_polyline(line, tint, 2.5)
			if not fell:
				pic(canvas, "coin", int(_points[-1] > 0.9), line[-1] + Vector2(4, -13.0 - 3.0 * absf(sin(clock * 12.0))), Vector2.ONE * 0.62, 0.12 * sin(clock * 10.0))
		if not _falling.is_empty():
			pic(canvas, "coin", 2, _falling.at, Vector2.ONE * 1.1, clock * 7.0)
		if stage == Stage.LIVE:
			var closed := _rest > 0.0
			var share := clampf(_price() / 2.0, 0.0, 1.0)
			TdEvent.button(canvas, BUTTON, ("SATTIN x%.1f" % _sold if _sold > 0.0 else "GEÇ KALDIN") if closed else "SAT  x%.1f" % _price(), Color("8a8078") if closed else GREEN.lerp(RED, share), 14, not closed and fmod(clock, 0.4) < 0.2)


## Şartlar okunmaz, kabul edilir. Her basış prompt'u güçlendirir, bir hata getirir; fazlası düğmeyi yakar.
class Kabul extends TdEvent:
	const AT := Vector2(546, 252)
	const TERMS := ["Kabul ediyorum: çerezler, kekler, börekler.", "Parmak sayım değişebilir.", "Kedim eğitim verisi olabilir.", "Kulem gece kendi kendine konuşabilir.", "Ruhum 7 gün ücretsiz denenecek.", "Karides fotoğraflarım herkese açıktır.", "Bu maddeyi okumadım.", "Okumadığımı da okumadım."]
	var _count := 0
	var _limit := 6
	var _press := 0.0
	var _burned := false
	var _bug := ""

	func _prepare() -> void:
		_limit = randi_range(4, 8)

	func _tick(delta: float) -> void:
		_press = maxf(0.0, _press - delta * 4.0)

	func click(point: Vector2) -> bool:
		if point.distance_to(AT) > 52.0:
			return false
		_accept()
		return true

	func _accept() -> void:
		if _press > 0.35:
			return
		_count += 1
		_press = 1.0
		game.cue("connect")
		if _count >= _limit:
			_burned = true
			for floor_ in game.floors:
				floor_.sulk(3.0, "HATA")
			game.warm(0.08)
			game.shake(8.0, 0.4)
			game.cue("bsod")
			pop(AT, Color("ff8a3a"), 26)
			say(AT + Vector2(0, -60), "SUNUCU YANDI!", RED, 1.4)
			done(Grade.BAD, "%d kez kabul ettin. Sonuncusu fazlaydı." % _count)
			return
		_glitch()

	# Kabulün bedeli.
	func _glitch() -> void:
		match randi() % 5:
			0:
				_bug = "HATA: slop yüklendi"
				hatch("parmak", 1 + _count / 2, AT + Vector2(0, 10))
			1 when game.floors.size() > 1:
				_bug = "HATA: iki katın yeri karıştı"
				var at := randi() % (game.floors.size() - 1)
				game.swap_floors(at, at + 1)
			2:
				_bug = "HATA: Disket ısındı"
				game.warm(0.05)
			3 when not game.floors.is_empty():
				_bug = "HATA: bir kat dondu"
				(game.floors.pick_random() as TdFloor).sulk(3.5, "HATA")
			_:
				_bug = "Hata yok. Şüpheli."
		say(AT + Vector2(-20, -84), _bug, RED if _bug.begins_with("HATA") else GREEN, 1.3)

	func _timeout() -> void:
		if _count > 0:
			pay(0.27 * _count, AT + Vector2(0, -50))
		done(Grade.GREAT if _count >= 4 else (Grade.FAIR if _count > 0 else Grade.BAD), "%d şart kabul edildi, %d hata bedava." % [_count, _count] if _count > 0 else "Şartları okudun mu? Düğme de şaşırdı.")

	func charge(_by_hand: bool) -> float:
		return 1.0 + 0.3 * _count

	func meter() -> String:
		return "x%.1f" % charge(true)

	func robot(luck: RandomNumberGenerator) -> void:
		if _count < 4 and luck.randf() < 0.3:
			_accept()

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.1 + 0.03 * _count)
		var show := (1.0 - ease(1.0 - mood(), 0.4)) if stage == Stage.OMEN else (1.0 if stage == Stage.LIVE else presence())
		var fear := 0.012 * _count
		pic(canvas, "dugme", 2 if _burned else int(_press > 0.3), AT + Vector2(randf_range(-1, 1) * _count * 0.4, 110.0 * (1.0 - show)), Vector2(1.0 + 0.08 * _press, 1.0 - 0.08 * _press) * (1.2 + 0.02 * _count), fear * sin(clock * 40.0))
		# Isındıkça duman: sınır yaklaşıyor.
		for i in maxi(0, _count - 1) * 2:
			var rise := fposmod(clock * 0.8 + i * 0.173, 1.0)
			canvas.draw_circle(AT + Vector2(sin(i * 5.0 + clock) * 34.0, -30.0 - rise * 46.0), 3.0 + rise * 5.0, Color(0.3, 0.28, 0.3, 0.6 * (1.0 - rise) * show))

	func over(canvas: CanvasItem) -> void:
		if stage == Stage.LIVE:
			bubble(canvas, AT + Vector2(0, -58), "%s\nMadde %d: %s" % ["KULLANIM ŞARTLARI", _count + 1, TERMS[_count % TERMS.size()]], 146.0, 9)


## Timsah pilot kuleye bomba yağdırır. Tıklanan bomba seker, slopların başında patlar.
class Bomba extends TdEvent:
	const REACH := 27.0
	var _bombs: Array[Dictionary] = []
	var _wait := 0.5
	var _back := 0
	var _taken := 0

	func _plane() -> Vector2:
		var lap := fposmod(clock / 4.4, 2.0)
		var x := lerpf(-70.0, 710.0, lap) if lap < 1.0 else lerpf(710.0, -70.0, lap - 1.0)
		return Vector2(x, 86.0 + 6.0 * sin(clock * 3.0))

	func _heading() -> float:
		return 1.0 if fposmod(clock / 4.4, 2.0) < 1.0 else -1.0

	func _tick(delta: float) -> void:
		_wait -= delta
		var from := _plane()
		if _wait <= 0.0 and left > 2.6 and absf(from.x - CENTER) > 60.0 and absf(from.x - CENTER) < 290.0:
			_wait = 0.85
			_throw({"back": false}, from + Vector2(0, 16), Vector2(CENTER, game.top_point().y + 20.0), 2.0)
			game.cue("evade")
		for bomb in _bombs:
			bomb.push.y += bomb.pull * delta
			bomb.at += bomb.push * delta
			bomb.left -= delta
			if bomb.left <= 0.0:
				_boom(bomb)
		_bombs = _bombs.filter(func(bomb: Dictionary) -> bool: return bomb.left > 0.0)

	# Verilen sürede hedefe varan atış.
	func _throw(bomb: Dictionary, from: Vector2, to: Vector2, seconds: float) -> void:
		var pull := 70.0 if not bomb.back else 620.0
		bomb.merge({"at": from, "pull": pull, "left": seconds, "push": Vector2((to.x - from.x) / seconds, (to.y - from.y) / seconds - pull * seconds * 0.5)}, true)
		if bomb not in _bombs:
			_bombs.append(bomb)

	func _boom(bomb: Dictionary) -> void:
		game.cue("boom")
		game.wave_ring(bomb.at, 62.0, Color("ffb13d"))
		pop(bomb.at, Color("ff8a3a"), 14)
		if bomb.back:
			var struck := smite(bomb.at, 68.0, 0.5, 0.8)
			pay(0.14 + 0.03 * mini(4, struck), bomb.at + Vector2(0, -28))
			return
		_taken += 1
		game.shake(5.0, 0.2)
		game.warm(0.035)
		if not game.floors.is_empty():
			scratch(game.floors[-1], 0.3)

	func click(point: Vector2) -> bool:
		for bomb in _bombs:
			if not bomb.back and point.distance_to(bomb.at) < REACH:
				_bounce(bomb)
				return true
		return false

	func _bounce(bomb: Dictionary) -> void:
		bomb.back = true
		_back += 1
		_throw(bomb, bomb.at, crowd(), 0.7)
		say(bomb.at + Vector2(0, -18), "SEKTİ!", GREEN, 0.7)
		game.wave_ring(bomb.at, 26.0, Color.WHITE)
		game.cue("yapis")

	func on_topple(side: int, _reach: float) -> void:
		for bomb in _bombs:
			if not bomb.back and (bomb.at.x - CENTER) * side > 0.0:
				_bounce(bomb)

	func _timeout() -> void:
		done(Grade.GREAT if _back > _taken * 2 and _back > 3 else (Grade.FAIR if _back > 0 else Grade.BAD), "%d bomba iade edildi, %d tanesi kulede kaldı." % [_back, _taken])

	func meter() -> String:
		return "%d SEKTİ" % _back

	func robot(luck: RandomNumberGenerator) -> void:
		for bomb in _bombs:
			if not bomb.back and bomb.left < 1.5 and luck.randf() < 0.55:
				_bounce(bomb)
				return

	func back(canvas: CanvasItem) -> void:
		air(canvas, 0.12)

	func over(canvas: CanvasItem) -> void:
		var show := mood()
		var at := _plane() + Vector2(0, -90.0 * (1.0 - show))
		var way := _heading()
		var kind := TdProgress.enemy("timsah")
		canvas.draw_set_transform(at, 0.05 * sin(clock * 4.0), Vector2(way, 1.0))
		CastArt.stamp(canvas, kind.sheet, int(clock * 10.0) % 6, 0, PX * kind.zoom * 2.1)
		canvas.draw_set_transform(Vector2.ZERO)
		# Uçağın çektiği pankart.
		var tail := at + Vector2(-way * 96.0, 2.0 + 2.0 * sin(clock * 5.0))
		canvas.draw_line(at + Vector2(-way * 32.0, 0), tail + Vector2(way * 38.0, 0), INK, 2.0)
		canvas.draw_rect(Rect2(tail - Vector2(40, 9), Vector2(80, 18)), INK)
		canvas.draw_rect(Rect2(tail - Vector2(38.5, 7.5), Vector2(77, 15)), Color("fff4d8"))
		canvas.draw_string(RetroUI.TITLE_FONT, tail + Vector2(-38, 4), "BAGAJINIZ DÜŞTÜ", HORIZONTAL_ALIGNMENT_CENTER, 76, 8, RetroUI.PEN_RED)
		for bomb in _bombs:
			if not bomb.back:
				var near: bool = bomb.left < 0.9
				canvas.draw_arc(bomb.at, 19.0 + 2.0 * sin(clock * 16.0), 0, TAU, 24, Color(RED if near else AMBER, 0.85), 2.0)
			pic(canvas, "bomba", int(bomb.back or bomb.left < 0.9), bomb.at, Vector2.ONE * 1.15, bomb.push.angle() - PI * 0.5 if not bomb.back else clock * 16.0)
