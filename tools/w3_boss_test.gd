extends Node
## İlk Boss'u gerçek tuş ve gerçek fizikle oynayan robot. Kendi APPDATA kopyasında çalışır (yolu "sloppy_sim" içermeli).
## Kullanım: Godot --headless --path . res://tools/w3_boss_test.tscn -- bot <dövüş sayısı> [dikkat 0-1] [kural]
##           Godot --path . res://tools/w3_boss_test.tscn -- resim <klasör> <saniye...> [ders] [form2|form3] [kes]
##           Godot --path . res://tools/w3_boss_test.tscn -- canli      gerçek fare ve gerçek karelerle: ders, sağ tık, yavaşlama, son kesik
## Bıçak, World 3'ün denge robotunun kapaktaki gücüne (W3Boss.BLADE) ölçeklenir. W3_TOHUM: rastgelelik tohumu.

const TICK := 1.0 / 60.0
const LIMIT := 420.0

var _view := SubViewport.new()
var _game: W3Game
var _care := 0.85
var _ignored := {}
var _want := 2
var _lazy := 0.0
var _time := 0.0
var _word := {}


func _ready() -> void:
	if not OS.get_environment("APPDATA").contains("sloppy_sim"):
		push_error("Bu araç yalnız deneme klasöründe çalışır.")
		get_tree().quit(1)
		return
	seed(int(OS.get_environment("W3_TOHUM")) if OS.get_environment("W3_TOHUM") != "" else 1)
	var args := OS.get_cmdline_user_args()
	if args[0] == "bot":
		_measure(int(args[1]), float(args[2]) if args.size() > 2 else 0.85, args[3] if args.size() > 3 else "")
	elif args[0] == "canli":
		await _live()
	else:
		await _pictures(args)
	get_tree().quit()


func _new_fight(quiet: bool, rule := "", taught := true) -> void:
	if _game != null:
		_game.free()
	var p := W3Progress.new()
	p.on_disk = false
	p.opened = 4
	p.seconds = 10.0
	p.steps = W3Progress.steps_above(W3Progress.HATCH_ROOMS)
	p.hatch_open = true
	for id: String in W3Lines.ids():
		p.seen.append(id)
	if taught:
		p.seen.append(W3Boss.SEEN)
	if quiet:
		_game = W3Game.new()
		_game.quiet = true
		_game.progress = p
		add_child(_game)
	else:
		_game = load("res://scenes/world3.tscn").instantiate()
		_game.progress = p
		_view.add_child(_game)
	_game.shaft.depth = _game.shaft.target()
	_game.rebuild()
	_game.player.position = Vector2(-60, _game.arena.data.floor_y())
	_game._find_room()
	if rule != "":
		_game.arena.set_rule(rule)
	_game.arena.start()
	var foe := _game.boss
	# Bıçak kapaktaki güçteymiş gibi: can / bıçak oranı korunur.
	var k := W3Boss.HEALTH * p.damage() / W3Boss.BLADE / foe.max_hp
	foe.max_hp *= k
	foe.hp *= k
	_time = 0.0
	_ignored.clear()


func _measure(fights: int, care: float, rule: String) -> void:
	_care = care
	var sum := {"time": 0.0, "hits": 0, "wins": 0, "slices": 0, "cut": 0, "counters": 0}
	var pages := [0.0, 0.0, 0.0]
	var harm := [0, 0, 0]
	var by := {}
	var seen := {}
	for n in fights:
		_new_fight(true, rule)
		_game.arena.hearts = 99
		_game.arena.most_hearts = 99
		var foe := _game.boss
		var tally: Dictionary = foe.tally
		while _game.boss != null and _time < LIMIT:
			var page := foe.page
			var before: int = tally.hits
			pages[page] += TICK
			_play(TICK)
			_game.tick(TICK)
			harm[page] += tally.hits - before
			_time += TICK
		for who: String in tally.by:
			by[who] = by.get(who, 0) + tally.by[who]
		for id: String in tally.seen:
			seen[id] = seen.get(id, 0) + tally.seen[id]
		sum.time += _time
		sum.hits += tally.hits
		# Altı kalp, form aralarında bir ve iki, kestikçe kazanılanlar.
		sum.wins += int(tally.hits < W3Arena.BASE_HEARTS + 3 + tally.cut / W3Boss.PATCH_EVERY and _game.boss == null)
		for id: String in ["slices", "cut", "counters"]:
			sum[id] += tally[id]
		print("  %d: %.0f sn, %d darbe, %d kesik, %d şey kesildi (en çok %d), en uzun kombo %d, karşı kesik %d%s" % [n + 1, _time, tally.hits, tally.slices, tally.cut, tally.best, tally.combo, tally.counters, "" if _game.boss == null else "  BİTMEDİ"])
	print("ORT %s dikkat %.2f: %.0f sn (form %.0f/%.0f/%.0f), %.1f darbe (%.1f/%.1f/%.1f), yenen: %d/%d, kesik %.1f, kesilen %.1f, karşı %.1f, kim vurdu %s, saldırılar %s" % [rule, care, sum.time / fights, pages[0] / fights, pages[1] / fights, pages[2] / fights, float(sum.hits) / fights, float(harm[0]) / fights, float(harm[1]) / fights, float(harm[2]) / fights, sum.wins, fights, float(sum.slices) / fights, float(sum.cut) / fights, float(sum.counters) / fights, by, seen])


# Bu tehdide dikkat ediyor mu? Her tehdit için bir kez zar atılır.
func _sees(id: String) -> bool:
	if not _ignored.has(id):
		_ignored[id] = randf() > _care
	return not _ignored[id]


func _play(delta: float) -> void:
	var foe := _game.boss
	var me := _game.player
	var floor_y := _game.arena.data.floor_y()
	me.attacking = false
	me.move = 0.0
	me.climb = 0.0
	me.jump_held = true
	_lazy -= delta
	if foe.move == W3Boss.Move.LAST:
		if foe.clock > 1.6:
			foe.slice(foe.position + Vector2(-40, -50), foe.position + Vector2(40, 50))
		return
	if foe.move == W3Boss.Move.CUT:
		if foe.can_aim() and _lazy <= 0.0:
			_lazy = 1.2
			var at := foe.position + Vector2(randf_range(-80, 80), randf_range(-40, 40))
			foe.slice(at, at + Vector2.from_angle(randf() * TAU) * 60.0)
		return
	var goal := foe.position.x + 36.0 * signf(me.position.x - foe.position.x + 0.01)
	var hop := false
	var stay := false
	var target := Vector2.INF
	for item in foe.boxes:
		if item.pick == foe.asked:
			goal = item.at.x
			if absf(goal - me.position.x) < 34.0:
				target = item.at
	for chunk in foe.chunks:
		if chunk.wild and (chunk.at as Vector2).distance_to(me.center()) < 60.0:
			target = chunk.at
			hop = hop or chunk.state == "run" and absf(chunk.at.x - me.position.x) < 26.0 and _sees(chunk.id)
	for item in _game.arena.prey:
		if not target.is_finite() and item.center().distance_to(me.center()) < 46.0:
			target = item.center()
	if foe.position.y < me.center().y - 74.0 and absf(foe.position.x - me.position.x) < 50.0 and foe.page == 2:
		hop = true
	var safe := {}
	for shot in foe.shots:
		if not _sees(shot.id):
			continue
		var gap: Vector2 = shot.at - me.center()
		match shot.kind:
			"ileri", "madde":
				var high := floor_y - (shot.at.y as float)
				if high < 30.0 and shot.wait <= 0.0 and gap.x * shot.way < 0.0 and absf(gap.x) < (78.0 if shot.kind == "ileri" else 118.0):
					hop = true
					# Uzun şeridin üstünden ona doğru koşarak atlanır.
					if shot.kind == "madde":
						goal = me.position.x + 80.0 * signf(gap.x)
				elif high >= 30.0 and shot.wait < 0.3 and absf(gap.x) < 210.0:
					stay = true
					if me.position.y < floor_y - 30.0 and me.grounded:
						me.climb = 1.0
			"dalga":
				if gap.x * shot.way < 0.0 and absf(gap.x) < 56.0:
					hop = true
			"metin":
				if shot.flip:
					stay = true
				elif shot.age < 3.3:
					var deck := -205.0 if me.position.x < 0.0 else 205.0
					goal = deck
					target = Vector2.INF
					if absf(deck - me.position.x) < 34.0:
						hop = me.position.y > floor_y - 10.0
						if not hop:
							goal = me.position.x
			"cubuk", "kopya":
				var wide := 28.0 if shot.kind == "cubuk" else 46.0
				if (shot.wait < 0.5 and shot.kind == "cubuk" or shot.kind == "kopya" and shot.hang < 0.6) and absf(gap.x) < wide:
					goal = me.position.x + (70.0 if gap.x <= 0.0 else -70.0)
			"el":
				if shot.wait <= 0.0 and not shot.flip and gap.x * shot.way < 0.0 and gap.y > -20.0 and absf(gap.x) < 70.0:
					hop = true
				elif shot.flip and shot.wait > 0.0 and shot.wait < 0.55 and absf(gap.x) < 24.0:
					goal = me.position.x + (70.0 if gap.x <= 0.0 else -70.0)
			"cerez":
				if shot.wait <= 0.0 and shot.fuse - shot.age * foe.pace() < 1.0 and gap.length() < 66.0:
					goal = me.position.x - signf(gap.x + 0.01) * 90.0
			"laf":
				var speed: Vector2 = shot.vel
				if speed != Vector2.ZERO:
					var near := Geometry2D.get_closest_point_to_segment(me.center(), shot.at, shot.at + speed * 0.5)
					if near.distance_to(me.center()) < 38.0:
						if absf(speed.x) > absf(speed.y) and shot.at.y > me.position.y - 44.0:
							hop = true
						else:
							goal = me.position.x + (80.0 if near.x <= me.position.x else -80.0)
			"hata":
				if shot.wait > 0.0 and shot.wait < 0.6 and foe.shot_box(shot).grow(4.0).intersects(me.box()):
					goal = me.position.x + (80.0 if gap.x <= 0.0 else -80.0)
			"isin":
				if shot.wait > 0.0 and shot.wait < 1.0:
					safe[roundi(shot.at.x / W3BossSaldiri.COLUMN)] = true
			"kablo":
				if shot.wait > 0.0 and shot.wait < 0.5:
					var near := Geometry2D.get_closest_point_to_segment(me.center(), foe.position, shot.at)
					if near.distance_to(me.center()) < 26.0:
						goal = me.position.x + (70.0 if gap.x <= 0.0 else -70.0)
	if not safe.is_empty():
		var best := INF
		for k in range(-3, 4):
			var x := k * W3BossSaldiri.COLUMN
			if not safe.has(k) and absf(x - me.position.x) < absf(best - me.position.x):
				best = x
		if best != INF:
			goal = best
			hop = false
	if foe.move == W3Boss.Move.SLAM and not foe._down and foe.clock > 0.45 and _sees("slam%d" % (foe._turns * 4 + foe._slams)):
		var left := foe.box().position.x - 16.0
		var right := foe.box().end.x + 16.0
		var go_left := me.position.x - left < right - me.position.x
		if left < -312.0:
			go_left = false
		elif right > 312.0:
			go_left = true
		goal = minf(left, me.position.x) if go_left else maxf(right, me.position.x)
		hop = false
	if foe.move == W3Boss.Move.DRAG:
		stay = true
		if me.position.y < floor_y - 30.0 and me.grounded:
			me.climb = 1.0
	if foe.move == W3Boss.Move.DASH and not foe.dash.is_empty() and foe.dash.left < 0.24 and _sees("dash%d" % (foe._turns * 8 + foe._dashes)):
		var way: Vector2 = foe.dash.to - foe.dash.from
		if absf(way.x) > absf(way.y):
			hop = true
		else:
			goal = me.position.x + (90.0 if me.position.x < 0.0 else -90.0)
	if absf(goal - me.position.x) > 8.0:
		me.move = signf(goal - me.position.x)
	# Zemindeyken alçak şey gelirse kısa zıplar; üst sıradaki üstünden geçer.
	me.jump_held = not stay
	if hop and me.grounded:
		me.jump_pressed = true
	if not target.is_finite() and foe.can_hurt():
		var spot := foe._reach_body(me.center(), -PI * 0.5, 47.0, PI)
		if spot.is_finite():
			target = spot
	if target.is_finite():
		me.aim = (target - me.center()).normalized()
		me.attacking = true
	_snip(foe)


# Makas: uçanların ikisinden geçen çizgilerden en çok şey keseni seçer. İnsan gibi arada bakar, tek şeye makas harcamaz.
func _snip(foe: W3Boss) -> void:
	if _lazy > 0.0 or not foe.can_aim():
		return
	_lazy = randf_range(0.2, 0.5)
	if randf() > _care:
		return
	var spots: Array[Vector2] = []
	for shot in foe.shots:
		if foe.soft(shot):
			spots.append(shot.at)
	if foe.move == W3Boss.Move.DASH and foe.dash.get("go", false):
		foe.slice(foe.position + Vector2(-50, -40), foe.position + Vector2(50, 40))
		return
	var most := 0
	var line := PackedVector2Array()
	for one in spots:
		for two in spots:
			var way := (two - one).normalized() if one != two else Vector2.RIGHT
			var from := one - way * 40.0
			var to := one + way * minf(300.0, one.distance_to(two) + 40.0)
			var found := foe.hits(from, to)
			var count: int = found.shots.size() + found.chunks.size()
			if count > most:
				most = count
				line = PackedVector2Array([from, to])
	# Üstüne geleni son anda keser.
	var close := false
	for shot in foe.shots:
		close = close or foe.soft(shot) and foe.shot_box(shot).grow(34.0).intersects(_game.player.box())
	if most >= 2 or most == 1 and (close or foe.cuts > 2.9):
		foe.slice(line[0], line[1])


# ---------------------------------------------------------------- resim

func _open_view() -> void:
	_view.size = Vector2i(1920, 1080)
	_view.size_2d_override = Vector2i(640, 360)
	_view.size_2d_override_stretch = true
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(_view)


func _pictures(args: PackedStringArray) -> void:
	var folder := args[1]
	DirAccess.make_dir_recursive_absolute(folder)
	_open_view()
	_new_fight(false, "", not "ders" in args)
	# Oyunun kendi adımı durur, gösterge açık kalır; adımı bu araç atar.
	_game.set_process(false)
	var foe := _game.boss
	_game.arena.hearts = 60
	for want in args:
		if want.begins_with("form"):
			for i in int(want.trim_prefix("form")) - 1:
				foe.page = i
				if i == 0:
					for cut: PackedVector2Array in [PackedVector2Array([Vector2(-120, -10), Vector2(-20, -90)]), PackedVector2Array([Vector2(70, -80), Vector2(90, 80)]), PackedVector2Array([Vector2(-60, 62), Vector2(60, 40)])]:
						foe.tear(foe.split(foe.position + cut[0], foe.position + cut[1]), Vector2(0, -100))
				foe._close_cut()
			foe.hp = foe.max_hp * foe.page_top()
		elif want == "kes":
			foe.hp = foe.page_floor() + 1.0
	var times: Array[float] = []
	for word in args.slice(2):
		if word.is_valid_float():
			times.append(float(word))
	var shot := 0
	var step := 0
	while shot < times.size() and is_instance_valid(foe) and _game.boss != null:
		var pace := foe.tempo(TICK)
		if foe.lesson == 1:
			var guide := foe.guide_line()
			if _time > 2.0 and _time < 3.6:
				foe.read(guide[0].lerp(guide[1], clampf((_time - 2.0) / 1.2, 0.0, 1.0)), true)
			elif _time >= 3.6:
				foe.read(foe.mouse, false)
		elif pace > 0.0 and not foe.aiming:
			_play(TICK)
		if pace > 0.0:
			_game.tick(TICK * pace)
		else:
			_game.fx.tick(TICK * 0.2)
		_game._freeze = 0.0
		_game._move_camera(TICK)
		_time += TICK
		step += 1
		if _time >= times[shot]:
			await _save("%s/b_%05.1f.png" % [folder, times[shot]])
			shot += 1
		elif step % 3 == 0:
			await get_tree().process_frame


func _save(path: String) -> void:
	await RenderingServer.frame_post_draw
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_view.get_texture().get_image().save_png(path)


# ---------------------------------------------------------------- canlı

func _point(world: Vector2) -> void:
	var move := InputEventMouseMotion.new()
	move.position = _view.canvas_transform * world * 3.0
	move.global_position = move.position
	_view.push_input(move)


func _button(index: MouseButton, down: bool) -> void:
	var press := InputEventMouseButton.new()
	press.button_index = index
	press.pressed = down
	Input.parse_input_event(press)
	Input.flush_buffered_events()


func _tell(title: String, ok: bool) -> void:
	print("CANLI %s: %s" % ["geçti" if ok else "KALDI", title])


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


# Çizgiyi gerçek fareyle çizer; bırakmadan önceki aralığı döndürür.
func _draw_line_live(from: Vector2, to: Vector2, seconds: float) -> void:
	_point(from)
	await get_tree().process_frame
	_button(MOUSE_BUTTON_RIGHT, true)
	var steps := int(seconds * 60.0)
	for i in steps:
		_point(from.lerp(to, float(i + 1) / steps))
		await get_tree().process_frame


func _live() -> void:
	_open_view()
	_new_fight(false, "", false)
	var foe := _game.boss
	await _wait(1.8)
	_tell("ders 1. adımda bekler", foe.lesson == 1 and foe.can_aim())
	var line := foe.guide_line()
	var clock := foe._age
	await _draw_line_live(line[0], line[1], 0.8)
	_tell("sağ tık basılıyken nişan alınır, zaman yavaşlar (%.2f sn yerine %.2f)" % [0.8, foe._age - clock], foe.aiming and foe._age - clock < 0.25)
	_button(MOUSE_BUTTON_RIGHT, false)
	await get_tree().process_frame
	await get_tree().process_frame
	clock = foe._age
	await _wait(0.1)
	_tell("kesik inerken oyun durur", foe._age - clock < 0.001 and not foe.aiming)
	await _wait(0.5)
	_tell("üç düğme tek çizgide kesildi", foe.lesson == 2 and foe.tally.cut == 3)
	await _wait(1.2)
	_tell("yarımlar Boss'a döndü", foe.halves.is_empty() and foe.hp < foe.max_hp)
	# Gerçek sol tıkla Boss'a vurup makası doldurur.
	_button(MOUSE_BUTTON_LEFT, true)
	for i in 900:
		if foe.lesson != 2:
			break
		_game.player.position.x = foe.position.x - 30.0
		_point(foe.position)
		await get_tree().process_frame
	_button(MOUSE_BUTTON_LEFT, false)
	_tell("makas bıçakla doldu", foe.lesson == 3 and foe.cuts >= 0.99)
	await _wait(3.6)
	_tell("ders biter", foe.lesson == 0 and W3Boss.SEEN in _game.progress.seen)
	# Form arası: gerçek fareyle pencere kesilir.
	_game.arena.hearts = 99
	foe.hurt(1e9, Vector2.UP)
	await _wait(1.0)
	_tell("form biter, pencere kesilmeyi bekler", foe.move == W3Boss.Move.CUT)
	for i in 3:
		var side := Vector2(60, 0).rotated(i * 2.1)
		await _draw_line_live(foe.position + side + side.orthogonal(), foe.position + side - side.orthogonal(), 0.35)
		_button(MOUSE_BUTTON_RIGHT, false)
		await _wait(0.7)
	_tell("üç kesik pencereye indi (%%%d kaldı)" % int(foe.body_share() * 100.0), foe.body_share() < 0.85)
	await _wait(2.2)
	_tell("ikinci form açıldı", foe.page == 1)
	foe.finish()
	await _wait(1.4)
	_tell("can bitince son kesik beklenir", foe.move == W3Boss.Move.LAST)
	await _draw_line_live(foe.position + Vector2(-50, -60), foe.position + Vector2(50, 50), 0.5)
	_button(MOUSE_BUTTON_RIGHT, false)
	for i in 900:
		await get_tree().process_frame
		if _game.boss == null:
			break
		var guide := _game.get_node_or_null("Guide")
		if guide != null:
			guide._age = 99.0
	_tell("sihirbaz bölünür, dövüş biter", _game.boss == null and _game.progress.boss_wins == 1)
