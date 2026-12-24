class_name TdGame
extends Node2D
## World 2, "Çip Hurdalığı" (tower defense). Döngü: yetenek defteri (HUB) -> 10 dalgalı diyar (PLAY) -> zafer ya da mavi ekran -> defter.
## Lehim turda kalır, Hurda ve Çip TdProgress'te birikir. Bütün sayılar tools/build_world2.py'den gelir.
## Oyunun adımı tick()'tir; tools/td_check.gd aynı adımı ekransız sürer (quiet).

signal changed
signal phase_changed(phase: Phase)
signal said(sender: String, text: String)
signal wave_started(index: int)
signal finished(summary: Dictionary)

enum Phase { HUB, PLAY, WON, LOST }

const Art := preload("res://scripts/pixel_art.gd")
const Lines := preload("res://scripts/td/td_lines.gd")
const BossCard := preload("res://scripts/boss_card.gd")
const WAVES := 10
const START_MONEY := 115
const BASE_HEAT := 100.0
## Her dalgada düşman canının büyümesi.
const GROWTH := 1.5
## Aynı kulenin her kopyası bu kadar pahalanır.
const COPY_COST := 1.25
const FIRST_WAIT := 10.0
const WAVE_WAIT := 5.0
## Son slop indikten bu kadar sonra, saha boşalmasa da sıradaki dalga hazırlanır.
const LINGER := 9.0
## Dalga bu kadar uzarsa slopların sabrı taşar: itilmez, donmaz, hızlanırlar. Tur böylece hep biter.
const PATIENCE := 45.0
const SOCKET_RADIUS := 20.0
const CURSOR_DAMAGE := 6.0
const CURSOR_WAIT := 0.3
const CURSOR_RADIUS := 17.0
const OC_TIME := 6.0
const OC_REST := 30.0
const AIR_REST := 26.0
const CARD_SIZE := Vector2(60, 45)
## Diyarın sevdiği kule sınıfının hasar payı; diyar ikisini de seviyorsa pay küçülür.
const FAVOR := 0.15
const FAVOR_BOTH := 0.1

var phase := Phase.HUB
var progress: TdProgress
var board := TdBoard.new()
var index := 0
var money := 0
var heat := 0.0
var heat_max := BASE_HEAT
## Gelmekte olan ya da süren dalga, 0'dan başlar.
var wave := 0
## Sıradaki dalgaya kalan süre; dalga sürerken 0'dır.
var wait_left := 0.0
var time := 0.0
var towers: Array[TdTower] = []
var enemies: Array[TdEnemy] = []
var shots: Array[TdShot] = []
var puddles: Array[Dictionary] = []
## Karides Guru'nun gönderileri.
var cards: Array[Dictionary] = []
var boss: TdEnemy
var selected := -1
var holding := -1
var speed := 1
var oc_left := 0.0
var oc_rest := 0.0
var air_rest := 0.0
## "İleri > İleri > Son": son dizilişi para geldikçe kendi kurar.
var auto_build := true
var quiet := false
var run := {}

var _queue: Array[Dictionary] = []
var _spawn_left := 0.0
var _spawned := 0
var _linger := 0.0
var _cursor_left := 0.0
var _poking := false
var _dirty := false
var _skips := 0
var _revived := false
var _plan: Array = []
var _log: Array = []
var _floats: Array[Dictionary] = []
var _rings: Array[Dictionary] = []
var _flash := 0.0
var _hot_said := false
var _clock := 0.0
var _shake := 0.0
var _last_cue := {}
var _world := Node2D.new()
var _floor := Node2D.new()
var _front := Node2D.new()
var _leaving := false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if progress == null:
		progress = TdProgress.load_or_new()
	# Aşağıdaki kule yukarıdakinin önünde durur.
	_world.y_sort_enabled = true
	add_child(_world)
	_world.add_child(board)
	_floor.z_index = 1
	_floor.draw.connect(_draw_floor)
	_world.add_child(_floor)
	_front.z_index = 20
	_front.draw.connect(_draw_front)
	_world.add_child(_front)
	board.setup(TdProgress.board_data(progress.board))
	if quiet:
		return
	GameManager.current_world = preload("res://resources/worlds/chapter_2.tres")
	GameManager.progress_restored.connect(_on_save_wiped)
	SettingsManager.binds_changed.connect(changed.emit)
	GameManager.request_screen_shake.connect(shake)
	for part: Array in [["hud", 3], ["result", 8], ["tree", 2], ["guide", 6]]:
		var layer: CanvasLayer = load("res://scripts/td/td_%s_ui.gd" % part[0]).new()
		layer.name = str(part[0]).capitalize()
		layer.set("game", self)
		layer.layer = part[1]
		add_child(layer)
	_build_menus()
	_set_phase(Phase.HUB)


# Ayarlar ve imleç World 1 ile aynı pencerelerdir.
func _build_menus() -> void:
	var home := preload("res://scripts/td/td_home.gd").new()
	var admin := preload("res://scripts/td/td_admin_ui.gd").new()
	admin.game = self
	var cursor := preload("res://scripts/glove_cursor.gd").new()
	cursor.arena = self
	cursor.layer = 120
	cursor.process_mode = Node.PROCESS_MODE_ALWAYS
	var pause := preload("res://scripts/pause_menu_ui.gd").new()
	pause.layer = 95
	pause.process_mode = Node.PROCESS_MODE_ALWAYS
	pause.main_menu = home
	pause.cursor = cursor
	pause.admin = admin
	pause.case_menu = home
	var crt := preload("res://scripts/crt_overlay.gd").new()
	crt.layer = 115
	for node: CanvasLayer in [home, admin, cursor, pause, crt]:
		add_child(node)


func _exit_tree() -> void:
	if quiet:
		return
	GameManager.current_world = preload("res://resources/worlds/chapter_1.tres")
	AudioManager.music.order = ""
	progress.save()


# Ayarlardan kayıt silinirse World 2'nin anahtarı da gider: ana menüye dönülür.
func _on_save_wiped() -> void:
	if _leaving or GameManager.chapter2_unlocked:
		return
	_leaving = true
	progress.on_disk = false
	GameManager.open_chapter.call_deferred(GameManager.CHAPTER_1)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and progress != null and not quiet:
		progress.save()


# ---------------------------------------------------------------- tur

func select_board(to: int) -> void:
	if phase != Phase.HUB:
		return
	progress.board = clampi(to, 0, progress.last_board())
	board.setup(TdProgress.board_data(progress.board))
	changed.emit()


func start_run() -> void:
	if phase == Phase.PLAY:
		return
	_clear_field()
	index = progress.board
	board.setup(TdProgress.board_data(index))
	money = START_MONEY + int(progress.total("baslangic"))
	heat_max = BASE_HEAT + progress.total("can")
	heat = 0.0
	wave = 0
	time = 0.0
	wait_left = FIRST_WAIT
	oc_left = 0.0
	oc_rest = 0.0
	air_rest = 0.0
	_skips = int(progress.total("kilit"))
	_revived = false
	_hot_said = false
	_log = []
	_plan = (progress.layouts.get(str(index), []) as Array).duplicate() if progress.has("tekrar") and auto_build else []
	run = {"board": index, "wave": 0, "kills": 0, "scrap": 0.0, "chips": 0, "won": false, "time": 0.0, "first": false, "overtime": progress.is_overtime(index)}
	speed = mini(speed, max_speed())
	_set_phase(Phase.PLAY)
	cue("connect")
	_follow_plan()
	if not quiet:
		var story: Array = Lines.OVERTIME if run.overtime else Lines.OPENING[index]
		for i in story.size():
			_say_later(1.0 + i * 3.2, story[i])


func _clear_field() -> void:
	for group: Array in [towers, enemies, shots]:
		for item: Node in group:
			if item != null:
				item.queue_free()
	towers.clear()
	towers.resize(board.data.sockets.size() if board.data != null else 0)
	enemies.clear()
	shots.clear()
	puddles.clear()
	cards.clear()
	_queue.clear()
	_floats.clear()
	_rings.clear()
	boss = null
	selected = -1
	holding = -1


func _set_phase(to: Phase) -> void:
	phase = to
	if to == Phase.PLAY:
		towers.resize(board.data.sockets.size())
	_music()
	phase_changed.emit(to)
	changed.emit()


func _music() -> void:
	if quiet:
		return
	var order := "tree"
	match phase:
		Phase.PLAY:
			order = "run_%d" % (3 + index % 3)
			if boss != null:
				order = "boss_%d_%d" % [6 if boss.data.id == "ana_model" else 5, int(boss.rage)]
		Phase.WON, Phase.LOST:
			order = "-"
	AudioManager.music.order = order


## Zafer ya da mavi ekran penceresi kapandı.
func return_to_hub() -> void:
	_clear_field()
	board.setup(TdProgress.board_data(progress.board))
	_set_phase(Phase.HUB)


func give_up() -> void:
	if phase == Phase.PLAY:
		_finish(false)


func _finish(won: bool) -> void:
	var data := TdProgress.board_data(index)
	run.won = won
	run.time = time
	run.wave = wave
	progress.runs += 1
	progress.kills += run.kills
	progress.seconds += time
	if won:
		run.first = index == progress.cleared
		run.chips = data.chips if run.first else 1
		if run.first:
			progress.cleared += 1
	elif run.overtime:
		progress.best_overtime = maxi(progress.best_overtime, wave)
		run.chips = wave / 5
	progress.chips += run.chips
	if _log.size() > 0:
		progress.layouts[str(index)] = _log.duplicate(true)
	for tower in towers:
		if tower != null:
			tower.rest()
	oc_left = 0.0
	selected = -1
	holding = -1
	_set_phase(Phase.WON if won else Phase.LOST)
	# Yeni açılan diyar seçili gelsin.
	if run.first:
		progress.board = progress.last_board()
	progress.save()
	if not quiet:
		if won:
			AudioManager.play_boss_defeat(index % 5)
		else:
			cue("bsod")
	finished.emit(run)


func is_late() -> bool:
	return _linger > PATIENCE


func fighting() -> bool:
	return phase == Phase.PLAY


# ---------------------------------------------------------------- adım

func _process(delta: float) -> void:
	if quiet:
		return
	_clock += delta
	_flash = maxf(0.0, _flash - delta)
	_shake = maxf(0.0, _shake - delta * 14.0)
	_world.position = Vector2.from_angle(randf() * TAU) * _shake
	for list: Array in [_floats, _rings]:
		for item: Dictionary in list:
			item.age += delta
			if item.has("born"):
				item.born += delta
	_floats = _floats.filter(func(item: Dictionary) -> bool: return item.age < item.life)
	_rings = _rings.filter(func(item: Dictionary) -> bool: return item.age < 0.3)
	if phase == Phase.PLAY and not GameManager.guide_open:
		# Hızlandırılınca adım büyümez, adım sayısı artar.
		var left := minf(delta, 0.1) * speed
		while left > 0.0 and phase == Phase.PLAY:
			tick(minf(left, 0.034))
			left -= 0.034
		if not Input.is_action_pressed(&"attack"):
			_poking = false
		elif _poking:
			poke(get_global_mouse_position())
	_floor.queue_redraw()
	_front.queue_redraw()
	if _dirty:
		_dirty = false
		changed.emit()


func tick(delta: float) -> void:
	if phase != Phase.PLAY:
		return
	time += delta
	_cursor_left = maxf(0.0, _cursor_left - delta)
	oc_rest = maxf(0.0, oc_rest - delta)
	air_rest = maxf(0.0, air_rest - delta)
	oc_left = maxf(0.0, oc_left - delta)
	heat = maxf(0.0, heat - progress.total("sogutma") * delta)
	if wait_left > 0.0:
		wait_left -= delta
		if wait_left <= 0.0:
			_begin_wave()
	_spawn(delta)
	for tower in towers:
		if tower != null:
			tower.tick(delta, self)
	for shot in shots:
		shot.tick(delta, self)
	_tick_puddles(delta)
	# Tick sırasında yeni slop eklenebilir (bölünme, çağırma).
	for foe: TdEnemy in enemies.duplicate():
		if foe.alive and foe.tick(delta, self):
			_reach_core(foe)
			if phase != Phase.PLAY:
				return
	_sweep()
	if wait_left <= 0.0 and _queue.is_empty():
		if _linger <= PATIENCE and _linger + delta > PATIENCE:
			puff(Vector2(320, 150), "SLOPLARIN SABRI TAŞTI!", RetroUI.ACCENT_RED, 1.6)
			cue("horn")
		_linger += delta
		var last: bool = wave >= WAVES - 1 and not run.overtime
		if enemies.is_empty() or (_linger > LINGER and boss == null and not last):
			_end_wave()


func _tick_puddles(delta: float) -> void:
	for spot in puddles:
		spot.left -= delta
		spot.beat -= delta
		if spot.beat <= 0.0:
			spot.beat += 0.4
			for foe in enemies_near(spot.at, spot.radius, true):
				foe.slow(spot.slow, 0.6)
				hit(foe, spot.damage * 0.4, "macun", false)
	puddles = puddles.filter(func(spot: Dictionary) -> bool: return spot.left > 0.0)


func _sweep() -> void:
	for list: Array in [enemies, shots]:
		for item: Node in list:
			if not item.alive:
				item.queue_free()
	enemies = enemies.filter(func(foe: TdEnemy) -> bool: return foe.alive)
	shots = shots.filter(func(shot: TdShot) -> bool: return shot.alive)


# ---------------------------------------------------------------- dalga

func wave_text(at: int) -> String:
	if not run.get("overtime", false):
		return board.data.waves[at] if at < WAVES else ""
	# Fazla mesai: bütün diyarların dalgaları karışır, her onuncusu bir büyük sloptur.
	var random := RandomNumberGenerator.new()
	random.seed = at * 7919 + 13
	var pool := TdProgress.pool("boards")
	if at % WAVES == WAVES - 1:
		return (pool[(at / WAVES) % pool.size()] as TdBoardData).waves[WAVES - 1]
	var from := pool[random.randi_range(1, pool.size() - 1)] as TdBoardData
	return from.waves[random.randi_range(2, WAVES - 2)] + " " + from.waves[random.randi_range(1, WAVES - 2)]


## Dalgadaki sloplar: [TdEnemyData, adet].
func wave_parts(at: int) -> Array:
	var parts := []
	for group in wave_text(at).split(" ", false):
		parts.append([TdProgress.enemy(group.get_slice("*", 0)), _count_of(group)])
	return parts


# "parmak*6@1.2" -> 6. int("6@1.2") Godot'ta 61 okur, önce @ ayrılmalı.
func _count_of(group: String) -> int:
	return int(group.get_slice("@", 0).get_slice("*", 1))


func toughness(at: int) -> float:
	return board.data.hp_scale * pow(GROWTH, at)


func _begin_wave() -> void:
	wait_left = 0.0
	_queue.clear()
	for group in wave_text(wave).split(" ", false):
		var data := TdProgress.enemy(group.get_slice("*", 0))
		for i in _count_of(group):
			_queue.append({"data": data, "wait": float(group.get_slice("@", 1))})
	_spawn_left = 0.2
	_spawned = 0
	_linger = 0.0
	for tower in towers:
		if tower != null and tower.data.attack == TdTowerData.Attack.TEA:
			money += 5 * tower.level
			puff(tower.home + Vector2(0, -20), "+%d" % (5 * tower.level), RetroUI.ACCENT_AMBER)
	cue("message")
	if not quiet:
		_introduce()
	wave_started.emit(wave)
	changed.emit()


# Yeni görülen slopun ipucu, yoksa akıştan rastgele gönderi.
func _introduce() -> void:
	for part: Array in wave_parts(wave):
		var data: TdEnemyData = part[0]
		if not data.tip.is_empty() and data.id not in progress.met:
			progress.met.append(data.id)
			said.emit("", data.tip)
			return
	if wave > 0 and wave < WAVES - 1:
		var line: Array = Lines.CHATTER.pick_random()
		said.emit(line[0], line[1])


func _spawn(delta: float) -> void:
	if _queue.is_empty():
		return
	_spawn_left -= delta
	while _spawn_left <= 0.0 and not _queue.is_empty():
		var next: Dictionary = _queue.pop_front()
		_spawn_left += next.wait
		var data: TdEnemyData = next.data
		var foe := add_enemy(data, _spawned % board.path_count(), 0.0)
		_spawned += 1
		if foe.is_boss():
			_boss_arrives(foe)


func add_enemy(data: TdEnemyData, path: int, at: float) -> TdEnemy:
	var foe := TdEnemy.new()
	foe.setup(data, board, path, toughness(wave), at)
	_world.add_child(foe)
	enemies.append(foe)
	return foe


func _end_wave() -> void:
	var scale := board.data.scrap_scale
	_earn_scrap(4.0 * (wave + 1) * scale * progress.mult("dalga"))
	heat = maxf(0.0, heat - progress.total("dalga_sogut"))
	wave += 1
	run.wave = wave
	if wave >= WAVES and not run.overtime:
		_finish(true)
		return
	money += 18 + 5 * mini(wave, 20) + int(money * progress.total("faiz"))
	wait_left = WAVE_WAIT
	cue("collect")
	_follow_plan()
	changed.emit()


## Dalgayı erken çağırma ödülü.
func early_bonus() -> int:
	return ceili(wait_left * 1.6 * progress.mult("erken")) if wait_left > 0.0 and wave > 0 else 0


func call_early() -> void:
	if phase != Phase.PLAY or wait_left <= 0.0:
		return
	var bonus := early_bonus()
	money += bonus
	if bonus > 0:
		puff(board.spot(0, 30.0), "+%d Lehim" % bonus, RetroUI.ACCENT_AMBER)
	_begin_wave()


# ---------------------------------------------------------------- ısı

## Gösterge: 30 derece serin, 100 mavi ekran.
func degrees() -> int:
	return mini(100, 30 + floori(70.0 * heat / heat_max))


func is_hot() -> bool:
	return heat > heat_max * 0.5


func _reach_core(foe: TdEnemy) -> void:
	foe.alive = false
	if foe == boss:
		boss = null
	if _skips > 0 and not foe.is_boss():
		_skips -= 1
		puff(board.data.cpu + Vector2(0, -34), "KİLİTLİ!", RetroUI.ACCENT_GREEN)
		return
	var burn: float = foe.data.heat * HEAT_SCALE[mini(index, HEAT_SCALE.size() - 1)] * maxf(0.2, 1.0 - progress.total("filtre"))
	if foe.is_boss():
		burn = heat_max * (0.4 if foe.errand else 1.0)
	heat += burn
	_flash = 0.3
	shake(4.0, 0.2)
	puff(board.data.cpu + Vector2(0, -34), "+%d°" % maxi(1, roundi(70.0 * burn / heat_max)), RetroUI.ACCENT_RED)
	cue("danger")
	if heat >= heat_max:
		if progress.has("c_format") and not _revived:
			_format()
		else:
			heat = heat_max
			_finish(false)
	elif is_hot() and not _hot_said and not quiet:
		_hot_said = true
		var line: Array = Lines.HOT.pick_random()
		said.emit(line[0], line[1])
	changed.emit()


## Diyar büyüdükçe sloplar da ısıtır; dayanma kartları bunu karşılar.
const HEAT_SCALE := [1.0, 1.4, 2.6, 5.0, 11.0]


func _format() -> void:
	_revived = true
	heat = heat_max * 0.35
	for foe in enemies:
		if foe.alive:
			if foe.is_boss():
				foe.gone *= 0.4
				foe.hurt(foe.hp * 0.15)
			else:
				_kill(foe)
	cards.clear()
	puff(Vector2(320, 150), "FORMAT ATILDI", RetroUI.ACCENT_GREEN, 1.6)
	cue("nova")
	shake(6.0, 0.3)


# ---------------------------------------------------------------- Boss

func _boss_arrives(foe: TdEnemy) -> void:
	boss = foe
	if quiet:
		return
	var talk: Dictionary = Lines.BOSSES[foe.data.id]
	_banner(talk.small, [talk.name], talk.tint)
	AudioManager.play_boss_intro()
	_say_later(1.8, ["", talk.hint])
	_music()


func _banner(small: String, lines: PackedStringArray, tint: Color) -> void:
	var card := BossCard.new()
	card.always = true
	card.setup(small, lines, tint)
	add_child(card)


func on_boss_cast(foe: TdEnemy) -> void:
	if not quiet:
		puff(foe.position + Vector2(0, -44), Lines.BOSSES[foe.data.id].casts.pick_random(), Color.WHITE, 1.5)
		AudioManager.play_boss_cry()


func on_boss_rage(foe: TdEnemy) -> void:
	if quiet:
		return
	var talk: Dictionary = Lines.BOSSES[foe.data.id]
	_banner("CANI YARIYA İNDİ, SİNİRİ ÇIKTI", [talk.rage], talk.tint)
	AudioManager.play_boss_phase()
	shake(6.0, 0.3)
	_music()


func boss_cast(foe: TdEnemy, power: String) -> void:
	match power:
		"sleep":
			var awake: Array[TdTower] = []
			for tower in towers:
				if tower != null and tower.asleep <= 0.0:
					awake.append(tower)
			awake.sort_custom(func(a: TdTower, b: TdTower) -> bool:
				return a.home.distance_squared_to(foe.position) < b.home.distance_squared_to(foe.position))
			for i in mini(2 if foe.rage else 1, awake.size()):
				awake[i].asleep = 5.0
				awake[i].tangled = true
				puff(awake[i].home + Vector2(0, -40), "DOLANDI!", Color("f7d878"))
				wave_ring(awake[i].home, 30.0, RetroUI.ACCENT_RED)
			cue("horn")
		"cards":
			for i in 3 if foe.rage else 2:
				if cards.size() < 6:
					cards.append({"at": _card_spot(), "look": randi_range(0, 4), "age": 0.0})
			cue("message")
		"blink":
			var from := foe.position
			foe.gone += 62.0
			foe.position = board.spot(foe.path, foe.gone)
			puff(from, "UNUTTU", Color("5fd0f0"))
			wave_ring(from, 26.0, Color("5fd0f0"))
			wave_ring(foe.position, 26.0, Color("5fd0f0"))
			cue("evade")
		"call":
			var small := TdProgress.enemy("token")
			for i in 8 if foe.rage else 5:
				add_enemy(small, foe.path, maxf(0.0, foe.gone - 24.0 + i * 8.0))
			add_enemy(TdProgress.enemy("kopekbaligi"), foe.path, foe.gone)
			wave_ring(foe.position, 34.0, Color("c58af0"))
			cue("horn")


func _card_spot() -> Vector2:
	for i in 20:
		var at := Vector2(randf_range(60, 580), randf_range(70, 280))
		if cards.all(func(card: Dictionary) -> bool: return at.distance_to(card.at) > 60.0):
			return at
	return Vector2(randf_range(60, 580), randf_range(70, 280))


## Ana Model eski bir büyük slopu küçük boy yeniden üretir.
func summon_ghost(foe: TdEnemy, turn: int) -> void:
	var who: String = ["makarna", "karides", "vayb"][turn - 1]
	var guest := add_enemy(TdProgress.enemy(who), turn % board.path_count(), 0.0)
	guest.errand = true
	guest.max_hp = foe.max_hp * 0.14
	guest.hp = guest.max_hp
	if not quiet:
		said.emit("Ana Model", "Tabii! İşte sizin için yeniden üretilmiş: %s" % Lines.BOSSES[who].name)


# ---------------------------------------------------------------- dövüş

## Menzildeki düşmanlar, Disket'e en yakın olan önde.
func enemies_near(point: Vector2, radius: float, grounded := false) -> Array[TdEnemy]:
	var found: Array[TdEnemy] = []
	for foe in enemies:
		if foe.alive and not (grounded and foe.is_flying()) and foe.position.distance_squared_to(point) <= pow(radius + foe.data.radius * 0.5, 2.0):
			found.append(foe)
	found.sort_custom(func(a: TdEnemy, b: TdEnemy) -> bool: return a.remaining() < b.remaining())
	return found


## Kulelerin ortak hız çarpanı (Overclock, kırmızı ışık).
func tempo() -> float:
	var pace := 1.0
	if oc_left > 0.0:
		pace += 0.6 + progress.total("oc_guc")
	if is_hot():
		pace += progress.total("sicak")
	return pace


func walk_pace() -> float:
	return 1.0 - progress.total("agir")


func shoot(tower: TdTower, target: TdEnemy, look: TdShot.Look) -> TdShot:
	var shot := TdShot.new()
	shot.look = look
	shot.target = target
	shot.damage = tower.damage
	shot.source = tower.data.id
	shot.position = tower.position + Vector2(0, -16)
	shot.z_index = 8
	_world.add_child(shot)
	shots.append(shot)
	return shot


func chain(tower: TdTower, first: TdEnemy, hops: int) -> void:
	var points: Array[Vector2] = [tower.position + Vector2(0, -40)]
	var visited: Array[TdEnemy] = []
	var next := first
	while next != null and visited.size() < hops:
		visited.append(next)
		points.append(next.position)
		var spot := next.position
		next = null
		var near := 74.0
		for foe in enemies:
			if foe.alive and foe not in visited and foe.position.distance_to(spot) < near:
				near = foe.position.distance_to(spot)
				next = foe
	for foe in visited:
		hit(foe, tower.damage, tower.data.id)
	if not quiet:
		var bolt := MailChainVFX.new()
		add_child(bolt)
		bolt.setup(points)
		AudioManager.play_electric_zap(visited.size() - 1)


func pour(tower: TdTower, target: TdEnemy, radius: float, seconds: float, slow: float) -> void:
	# Hedefin bir adım önüne döker.
	var at := target.position
	if not target.is_flying():
		at = board.spot(target.path, minf(target.gone + 12.0, board.length(target.path)))
	puddles.append({"at": at, "radius": radius, "left": seconds, "life": seconds, "beat": 0.0, "damage": tower.damage, "slow": minf(slow, 0.75)})


func explode(at: Vector2, radius: float, damage: float, stuns: float, source: String) -> void:
	for foe in enemies_near(at, radius):
		if stuns > 0.0:
			foe.stun(stuns)
		hit(foe, damage, source)
	wave_ring(at, radius, RetroUI.ACCENT_AMBER)
	cue("boom")
	shake(1.5, 0.1)
	if not quiet:
		Art.burst(_world, at, Color("ffb13d"), false, 10)


func hit(foe: TdEnemy, amount: float, source := "", loud := true) -> void:
	if not foe.alive:
		return
	if foe.shield > 0 and loud:
		foe.shield -= 1
		foe.hurt(0.0)
		puff(foe.position + Vector2(0, -14), "FİLTRE", Color("ffb0e0"))
		return
	var critical := loud and randf() < 0.05 + progress.total("kritik")
	if critical:
		amount *= 2.0 * progress.mult("kritik_guc")
	if foe.data.quirk == TdEnemyData.Trait.ARMOR:
		amount = maxf(amount * 0.25, amount - foe.max_hp * foe.data.power * maxf(0.0, 1.0 - progress.total("zirh_del")))
	if foe.is_boss():
		amount *= progress.mult("boss")
		if not cards.is_empty() and not foe.errand:
			amount *= 0.4
	foe.hurt(amount)
	if quiet and not source.is_empty():
		run[source] = float(run.get(source, 0.0)) + amount
	if loud:
		_tally(foe, amount, critical)
		cue("hit")
	if foe.hp <= 0.0:
		_kill(foe)


# Aynı düşmana üst üste gelen vuruşlar tek sayıda toplanır, yoksa sayılar okunmaz.
func _tally(foe: TdEnemy, amount: float, critical: bool) -> void:
	if quiet:
		return
	var id := foe.get_instance_id()
	for item in _floats:
		if item.get("foe", 0) == id and item.born < 0.45:
			item.sum += amount
			item.age = 0.0
			item.critical = item.critical or critical
			item.text = TdProgress.short(maxf(1.0, item.sum)) + ("!" if item.critical else "")
			item.tint = RetroUI.ACCENT_AMBER if item.critical else Color.WHITE
			return
	var count := _floats.size()
	puff(foe.position + Vector2(0, -12), TdProgress.short(maxf(1.0, amount)) + ("!" if critical else ""), RetroUI.ACCENT_AMBER if critical else Color.WHITE)
	if _floats.size() > count:
		_floats[-1].merge({"foe": id, "sum": amount, "critical": critical, "born": 0.0})


func _kill(foe: TdEnemy) -> void:
	foe.alive = false
	run.kills += 1
	# Küsurat şansa çevrilir, yoksa ucuz düşmanda zam işlemezdi.
	var pay := foe.data.pay * progress.mult("lehim")
	money += int(pay) + int(randf() < fmod(pay, 1.0))
	var scrap := foe.data.scrap * board.data.scrap_scale * (1.0 + 0.12 * wave)
	if foe.is_boss() and not foe.errand:
		scrap *= progress.mult("taki")
	if randf() < progress.total("sansli"):
		scrap *= 10.0
		puff(foe.position + Vector2(0, -24), "BU NE LAN!", RetroUI.ACCENT_GREEN, 1.0)
	_earn_scrap(scrap)
	match foe.data.quirk:
		TdEnemyData.Trait.SPLIT:
			for i in int(foe.data.power):
				add_enemy(TdProgress.enemy("kaynak"), foe.path, maxf(0.0, foe.gone - 9.0 + i * 9.0))
		TdEnemyData.Trait.CARRIER:
			for i in int(foe.data.power):
				add_enemy(TdProgress.enemy("token"), foe.path, maxf(0.0, foe.gone - 20.0 + i * 8.0))
	_dirty = true
	if foe == boss:
		boss = null
		cards.clear()
		if not quiet:
			said.emit("", Lines.BOSSES[foe.data.id].bye)
			AudioManager.play_boss_stun()
			shake(9.0, 0.5)
			Art.burst(_world, foe.position, RetroUI.ACCENT_AMBER, true)
			_music()
	elif not quiet:
		cue("squish")
		Art.burst(_world, foe.position, Color("b98a52"), false, 7)
		CastArt.toss_accessory(_world, "acc_enemy", foe.position)


func _earn_scrap(amount: float) -> void:
	amount *= progress.mult("hurda")
	run.scrap += amount
	progress.scrap += amount


# ---------------------------------------------------------------- oyuncunun eli

func cursor_radius() -> float:
	return CURSOR_RADIUS + progress.total("imlec_alan")


func cursor_damage() -> float:
	# İmleç kule kartlarından da pay alır, yoksa geç diyarlarda sinek kovalar.
	return CURSOR_DAMAGE * progress.mult("imlec") * progress.mult("hasar")


func cursor_wait() -> float:
	return CURSOR_WAIT / progress.mult("imlec_hiz")


func cursor_wait_share() -> float:
	return _cursor_left / cursor_wait()


## Basılı tutulan imleç vurur, gönderiyi kapatır, dolanan kuleyi kurtarır.
func poke(point: Vector2) -> void:
	if phase != Phase.PLAY or _cursor_left > 0.0:
		return
	if close_card(point):
		return
	var found := enemies_near(point, cursor_radius())
	if found.is_empty():
		return
	_cursor_left = cursor_wait()
	for foe in found:
		if progress.has("islak"):
			foe.slow(0.35, 1.2)
		hit(foe, cursor_damage(), "imlec")
	if not quiet:
		GameManager.player_slapped.emit(point, false)


func close_card(point: Vector2) -> bool:
	for card in cards:
		if Rect2(card.at - CARD_SIZE * 0.5, CARD_SIZE).has_point(point):
			cards.erase(card)
			puff(card.at, "KAPATILDI", RetroUI.ACCENT_GREEN)
			cue("close")
			return true
	return false


func wake(tower: TdTower) -> bool:
	if tower == null or tower.asleep <= 0.0:
		return false
	tower.asleep = 0.0
	tower.tangled = false
	puff(tower.home + Vector2(0, -40), "KURTULDUM!", RetroUI.ACCENT_GREEN)
	cue("wake")
	return true


func overclock() -> bool:
	if phase != Phase.PLAY or not progress.has("overclock") or oc_rest > 0.0:
		return false
	oc_left = OC_TIME + progress.total("oc_sure")
	oc_rest = OC_REST * (1.0 - progress.total("oc_bekle"))
	puff(Vector2(320, 150), "OVERCLOCK!", Color("ff8129"), 1.2)
	cue("rage")
	shake(4.0, 0.2)
	changed.emit()
	return true


func blow_air() -> bool:
	if phase != Phase.PLAY or not progress.has("hava") or air_rest > 0.0:
		return false
	air_rest = AIR_REST * (1.0 - progress.total("hava_bekle"))
	for foe in enemies.duplicate():
		foe.shove(48.0 * progress.mult("hava_guc") * (0.4 if foe.is_boss() else 1.0))
		foe.stun(1.0)
		if progress.has("hava_hasar"):
			hit(foe, 14.0 * progress.level_of("hava_hasar") * progress.mult("hasar"), "hava")
	for i in 5:
		_rings.append({"at": board.data.cpu, "radius": 90.0 + 70.0 * i, "tint": Color("bfe9ff"), "age": -0.05 * i})
	cue("air")
	shake(5.0, 0.25)
	changed.emit()
	return true


func max_speed() -> int:
	return 3 if progress.has("turbo") else 2


func cycle_speed() -> void:
	speed = speed % max_speed() + 1
	changed.emit()


# ---------------------------------------------------------------- kuleler

## Kurulabilen kuleler, menü sırasıyla.
func shop() -> Array:
	return TdProgress.pool("towers").filter(func(data: TdTowerData) -> bool: return data.unlock_card.is_empty() or progress.has(data.unlock_card))


func socket_at(point: Vector2) -> int:
	for i in board.data.sockets.size():
		if point.distance_to(board.data.sockets[i]) <= SOCKET_RADIUS + 3.0:
			return i
	return -1


func price(data: TdTowerData) -> int:
	var owned := 0
	for tower in towers:
		if tower != null and tower.data == data:
			owned += 1
	return roundi(data.cost * pow(COPY_COST - progress.total("toptan"), owned))


func upgrade_price(tower: TdTower) -> int:
	return roundi(tower.data.cost * TdTower.LEVEL_COST[tower.level - 1] * (1.0 - progress.total("usta")))


func build(data: TdTowerData, at: int) -> bool:
	if phase != Phase.PLAY or towers[at] != null or money < price(data):
		return false
	var tower := TdTower.new()
	tower.setup(data, at, board.data.sockets[at])
	tower.spent = price(data)
	tower.level = 2 if progress.has("kidem") else 1
	money -= tower.spent
	towers[at] = tower
	_world.add_child(tower)
	_log.append([at, data.id])
	refresh()
	cue("build")
	if not quiet:
		tower.scale = Vector2(1.5, 0.6)
		tower.create_tween().tween_property(tower, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		wave_ring(tower.home, 26.0, data.tint)
	return true


func upgrade(at: int) -> bool:
	var tower := towers[at]
	if phase != Phase.PLAY or tower == null or tower.is_master() or money < upgrade_price(tower):
		return false
	money -= upgrade_price(tower)
	tower.spent += upgrade_price(tower)
	tower.level += 1
	_log.append([at, "+"])
	refresh()
	cue("level")
	wave_ring(tower.home, 30.0, RetroUI.ACCENT_AMBER)
	if tower.is_master():
		puff(tower.home + Vector2(0, -26), "USTALAŞTI!", RetroUI.ACCENT_AMBER, 1.0)
	return true


## İlk dalga gelmeden satış tam para verir: dizilim cezasız denenir.
func refund(tower: TdTower) -> int:
	return tower.spent if wave == 0 and wait_left > 0.0 else roundi(tower.spent * 0.75)


func sell(at: int) -> bool:
	var tower := towers[at]
	if phase != Phase.PLAY or tower == null:
		return false
	money += refund(tower)
	towers[at] = null
	tower.queue_free()
	_log = _log.filter(func(entry: Array) -> bool: return int(entry[0]) != at)
	_plan = _plan.filter(func(entry: Array) -> bool: return int(entry[0]) != at)
	selected = -1
	refresh()
	cue("collect")
	return true


## Bu diyar kulenin sınıfını seviyorsa hasar payı.
func favor_share(data: TdTowerData) -> float:
	if board.data.favors == TdBoardData.Favor.BOTH:
		return FAVOR_BOTH
	return FAVOR if int(board.data.favors) == int(data.kind) else 0.0


## Soketler, diyar, komşu çaycılar ve kartlarla bütün kulelerin son değerlerini yazar.
func refresh() -> void:
	var p := progress
	var kinds := {}
	for tower in towers:
		if tower != null:
			kinds[tower.data.id] = true
	var team := 1.0 + p.total("ekip") * kinds.size()
	var special := 1.0 + p.total("soket")
	for tower in towers:
		if tower == null:
			continue
		var data := tower.data
		var kind := board.data.socket_kinds[tower.socket]
		tower.damage = data.damage * TdTower.LEVEL_DAMAGE[tower.level - 1] * p.mult("hasar") * p.mult("hasar_" + data.id) * team * (1.0 + favor_share(data))
		tower.interval = data.interval / (p.mult("hiz") * p.mult("hiz_" + data.id))
		tower.reach = data.reach * p.mult("menzil") * p.mult("menzil_" + data.id)
		match kind:
			TdBoardData.Socket.GOLD:
				tower.damage *= 1.0 + 0.5 * special
			TdBoardData.Socket.COOL:
				tower.interval /= 1.0 + 0.4 * special
			TdBoardData.Socket.HIGH:
				tower.reach *= 1.0 + 0.3 * special
	for tower in towers:
		if tower == null:
			continue
		tower.tea = 0.0
		var strong := false
		for other in towers:
			if other != null and other != tower and other.data.attack == TdTowerData.Attack.TEA \
					and (p.has("c_cay") or other.home.distance_to(tower.home) <= other.reach):
				tower.tea = maxf(tower.tea, other.data.power * TdTower.LEVEL_TEA[other.level - 1] * p.mult("cay"))
				strong = strong or other.is_master()
		if strong:
			tower.damage *= 1.2
	changed.emit()


# Son dizilişi sırasıyla kurar; para yetmeyince bekler.
func _follow_plan() -> void:
	while not _plan.is_empty():
		var at := int(_plan[0][0])
		var what := str(_plan[0][1])
		if at < 0 or at >= towers.size():
			_plan.pop_front()
			continue
		if what == "+":
			if towers[at] == null or towers[at].is_master():
				_plan.pop_front()
				continue
			if not upgrade(at):
				return
		else:
			var data: TdTowerData = null
			for item: TdTowerData in shop():
				if item.id == what:
					data = item
			if data == null or towers[at] != null:
				_plan.pop_front()
				continue
			if not build(data, at):
				return
		_plan.pop_front()


func toggle_auto() -> void:
	auto_build = not auto_build
	if not auto_build:
		_plan.clear()
	changed.emit()


func plan_left() -> int:
	return _plan.size()


# ---------------------------------------------------------------- girdi

func hold(kind: int) -> void:
	holding = -1 if kind == holding or kind >= shop().size() or phase != Phase.PLAY else kind
	if holding >= 0:
		# Boş soket seçiliyken karta basmak doğrudan oraya kurar.
		if selected >= 0 and towers[selected] == null:
			if build(shop()[holding], selected):
				holding = -1
			else:
				_broke(selected)
		else:
			selected = -1
	changed.emit()


func _broke(at: int) -> void:
	puff(board.data.sockets[at], "Lehim yetmiyor", RetroUI.ACCENT_RED)
	if not quiet:
		AudioManager.play_ui(&"broke")


func _unhandled_input(event: InputEvent) -> void:
	if phase != Phase.PLAY or GameManager.guide_open:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_9:
			hold(event.keycode - KEY_1)
			return
	if event.is_action_pressed(&"start"):
		call_early()
	elif event.is_action_pressed(&"rage"):
		overclock()
	elif event.is_action_pressed(&"spray"):
		blow_air()
	elif event.is_action_pressed(&"finish"):
		give_up()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			holding = -1
			selected = -1
			changed.emit()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			_click(get_global_mouse_position())
		if event.is_action_pressed(&"attack") and socket_at(get_global_mouse_position()) < 0:
			_poking = true
			poke(get_global_mouse_position())


func _click(point: Vector2) -> void:
	if close_card(point):
		return
	var at := socket_at(point)
	if at < 0:
		selected = -1
	elif towers[at] != null:
		if not wake(towers[at]):
			selected = -1 if selected == at else at
		holding = -1
	elif holding >= 0:
		if build(shop()[holding], at):
			selected = -1
			# Shift basılıyken aynı karttan dizmeye devam edilir.
			if not Input.is_key_pressed(KEY_SHIFT):
				holding = -1
		else:
			_broke(at)
	else:
		selected = -1 if selected == at else at
	changed.emit()


# ---------------------------------------------------------------- ses ve gösteri

const CUES := {
	"hit": [70, &"play_hit", [true]], "squish": [45, &"play_roach_squish", []], "danger": [250, &"play_base_warning", []], "collect": [60, &"play_collect", []],
	"build": [0, &"play_upgrade", []], "level": [0, &"play_level_up", []], "connect": [0, &"play_run_start", []], "nova": [0, &"play_rage_nova", []],
	"rage": [0, &"play_rage_start", []], "evade": [0, &"play_sniper_evade", []], "close": [0, &"play_zip_pop", []],
}


## Aynı ses üst üste binip kulak tırmalamasın diye aralıklı çalar. CUES'ta olmayan ad w2_<ad> sesidir.
func cue(id: String) -> void:
	if quiet:
		return
	var known := CUES.has(id)
	var gap: int = CUES[id][0] if known else 90
	var now := Time.get_ticks_msec()
	if now - int(_last_cue.get(id, -9999)) < gap:
		return
	_last_cue[id] = now
	if known:
		AudioManager.callv(CUES[id][1], CUES[id][2])
	else:
		AudioManager.play_td(id)


func shake(strength: float, _duration := 0.0) -> void:
	if not quiet and SettingsManager.get_value(&"shake"):
		_shake = maxf(_shake, strength)


func puff(at: Vector2, text: String, tint: Color, life := 0.7) -> void:
	if not quiet and (_floats.size() < 42 or life > 0.7):
		_floats.append({"at": at, "text": text, "tint": tint, "age": 0.0, "life": life})


func wave_ring(at: Vector2, radius: float, tint: Color) -> void:
	if not quiet:
		_rings.append({"at": at, "radius": radius, "tint": tint, "age": 0.0})


func _say_later(seconds: float, line: Array) -> void:
	var from := run
	get_tree().create_timer(seconds, false).timeout.connect(func() -> void:
		if phase == Phase.PLAY and run == from:
			said.emit(line[0], line[1]))


# ---------------------------------------------------------------- çizim

func _draw_floor() -> void:
	for spot in puddles:
		var fade: float = clampf(spot.left / 0.5, 0.0, 1.0)
		var r: float = spot.radius * (0.7 + 0.3 * clampf((spot.life - spot.left) * 6.0, 0.0, 1.0))
		_floor.draw_set_transform(spot.at, 0.0, Vector2(1, 0.62))
		_floor.draw_circle(Vector2.ZERO, r + 1.5, Color(RetroUI.INK_BLACK, 0.7 * fade))
		_floor.draw_circle(Vector2.ZERO, r, Color("c3c9d8", 0.95 * fade))
		_floor.draw_circle(Vector2(-r * 0.3, -r * 0.3), r * 0.35, Color(1, 1, 1, 0.8 * fade))
		for i in 3:
			_floor.draw_circle(Vector2.from_angle(i * 2.1 + spot.at.x) * r * 0.5, 2.0 + fmod(_clock * 3.0 + i, 1.0) * 2.0, Color("e8ecf4", fade))
		_floor.draw_set_transform(Vector2.ZERO)
	if phase == Phase.HUB:
		return
	_draw_core()
	var hover := socket_at(get_global_mouse_position())
	for i in towers.size():
		var at := board.data.sockets[i]
		if holding >= 0 and towers[i] == null:
			var pulse := 0.5 + 0.35 * sin(_clock * 6.0)
			_floor.draw_rect(Rect2(at - Vector2(19, 19), Vector2(38, 38)), Color(RetroUI.ACCENT_GREEN, pulse), false, 2.0)
		if i == selected or i == hover:
			_floor.draw_rect(Rect2(at - Vector2(20, 20), Vector2(40, 40)), RetroUI.ACCENT_AMBER, false, 2.0)
	if holding >= 0 and hover >= 0 and towers[hover] == null:
		var data: TdTowerData = shop()[holding]
		var reach := data.reach * progress.mult("menzil") * progress.mult("menzil_" + data.id)
		if board.data.socket_kinds[hover] == TdBoardData.Socket.HIGH:
			reach *= 1.0 + 0.3 * (1.0 + progress.total("soket"))
		_draw_reach(board.data.sockets[hover], reach, data.tint)
	elif selected >= 0 and towers[selected] != null:
		_draw_reach(towers[selected].home, towers[selected].reach, towers[selected].data.tint)
	elif hover >= 0 and towers[hover] != null:
		_draw_reach(towers[hover].home, towers[hover].reach, towers[hover].data.tint)


func _draw_reach(at: Vector2, radius: float, tint: Color) -> void:
	_floor.draw_circle(at, radius, Color(tint, 0.13))
	_floor.draw_arc(at, radius, 0, TAU, 64, RetroUI.INK_BLACK, 3.0)
	_floor.draw_arc(at, radius, 0, TAU, 64, tint.lightened(0.3), 1.5)


func _draw_core() -> void:
	var share := heat / heat_max
	var frame := 4 if phase == Phase.LOST else (3 if _flash > 0.0 else (2 if share > 0.6 else (1 if share > 0.25 else 0)))
	var at := board.data.cpu
	if share > 0.5:
		at += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * share
	at.y -= 6.0
	_floor.draw_set_transform(at)
	CastArt.stamp(_floor, "w2_disket", frame, 0, CastArt.PX * (0.92 + 0.02 * sin(_clock * 3.0)), Color(1.6, 1.2, 1.2) if _flash > 0.2 else Color.WHITE)
	_floor.draw_set_transform(Vector2.ZERO)
	# Isındıkça duman tüter.
	for i in int(share * 7.0):
		var y := fposmod(_clock * 22.0 + i * 11.0, 40.0)
		_floor.draw_circle(at + Vector2(sin(i * 4.0 + _clock) * 14.0, -14 - y), 2.0 + y * 0.1, Color(0.9, 0.9, 0.95, 0.5 * (1.0 - y / 40.0)))


func _draw_front() -> void:
	for ring in _rings:
		if ring.age >= 0.0:
			var t: float = ring.age / 0.3
			_front.draw_arc(ring.at, ring.radius * (0.5 + 0.5 * t), 0, TAU, 40, Color(ring.tint, 0.8 * (1.0 - t)), 3.0)
	for card in cards:
		var pop := 1.0 + 0.04 * sin(_clock * 5.0 + card.at.x)
		_front.draw_set_transform(card.at, 0.05 * sin(_clock * 2.0 + card.at.y), Vector2.ONE * pop)
		CastArt.stamp(_front, "w2_gonderi", card.look)
		_front.draw_set_transform(Vector2.ZERO)
	var font := ThemeDB.fallback_font
	for item in _floats:
		var big: bool = item.life > 0.7
		var size := 11 if big else 8
		var at: Vector2 = item.at - Vector2(110, 24.0 * item.age / item.life)
		at.x = clampf(at.x, -60.0, 480.0)
		var fade := clampf((item.life - item.age) / 0.25, 0.0, 1.0)
		_front.draw_string_outline(font, at, item.text, HORIZONTAL_ALIGNMENT_CENTER, 220, size, 4, Color(RetroUI.INK_BLACK, fade))
		_front.draw_string(font, at, item.text, HORIZONTAL_ALIGNMENT_CENTER, 220, size, Color(item.tint, fade))
	if phase == Phase.PLAY and oc_left > 0.0:
		_front.draw_rect(Rect2(0, 0, 640, 360), Color("ff8129", 0.07 + 0.03 * sin(_clock * 12.0)))
