class_name TdGame
extends Node2D
## World 2, "Kapağa Çıkan Kule": geri dönüşüm kutusunun dibinden kapağa. Yol, soket ve kule dizme yoktur: ortada tek bir ucube totem durur ve onu oyuncu yapıştırır.
## PROMPT alttan girer, her kata sırayla uğrar, çıktıkça büyür; tepedeki Disket onu CEVAP olarak ateşler. Sıra her şeydir.
## Vinç dalga aralarında kat getirir, bayılan slop da yakalanıp kat yapılır. Aynı iki kat değince birleşir.
## Sloplar iki yandan gelir, birbirinin omzuna çıkar ve hizasındaki katı kemirir; yıkılan katın üstü aşağı çöker.
## Döngü: defter (HUB) -> 10 dalgalı diyar (PLAY) -> zafer ya da mavi ekran -> defter. Sayılar tools/build_world2.py'den gelir.
## Turda üç kez diyar olayı olur (TdEvents seçer, TdEvent oynatır).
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
const Act := TdFloorData.Act
const CENTER := 320.0
const GROUND := 296.0
const WAVES := 10
const WAVE_WAIT := 5.5
const LINGER := 9.0
## Dalga bu kadar uzarsa slopların sabrı taşar: itilmez, donmaz, hızlanır, gitgide sert ısırırlar. Tur böylece hep biter.
const PATIENCE := 45.0

## Prompt'un ilk şarjı, kat başına büyümesi, iki prompt arası ve kat başına tırmanma süresi.
const BASE_CHARGE := 10.0
const CLIMB := 0.12
const BEAT := 1.5
const STEP := 0.075
## Oyuncunun tıklayarak yolladığı prompt.
const CLICK_POWER := 0.32
const CLICK_WAIT := 0.27
## Çeteciler: vurmaz, prompt'u hazırlar; tekrarı ve övgüyü harcamaz, üstteki vurana aktarır.
## Aynı destek üst üste binmez, en güçlüsü sayılır: iyi kule destek yığını değil, destek-vuran-destek-vuran dizisidir.
const GANG := [Act.TEA, Act.TOKEN, Act.AGAIN, Act.PRAISE, Act.WALL, Act.FILTER, Act.CARGO]
## Bir kat tek prompt'ta en çok bu kadar fazladan çalışır.
const MOST_AGAIN := 2
const BASE_ROOF := 5
const MAX_ROOF := 11
## Kulenin ekrana sığacağı boy; uzayınca katlar birbirine gömülür.
const TALLEST := 208.0
const FLOOR_HP := 34.0
const BASE_HEAT := 100.0
const HEAL := 0.3
## Diyar büyüdükçe sloplar da sert ısırır; dayanma kartları bunu karşılar.
const HEAT_SCALE := [1.0, 1.4, 2.6, 5.0, 11.0]
const PILE_ROOM := 9
const OFFERS := 3
const HOOKS := [Vector2(62, 92), Vector2(140, 92), Vector2(218, 92), Vector2(422, 92)]
const OFFER_SIZE := Vector2(72, 80)
const FIRST_MESAI := 9.0
const BODY_LIFE := 9.0
const OC_TIME := 6.0
const OC_REST := 30.0
const TOPPLE_REST := 34.0
const TOPPLE_FALL := 0.42
const TOPPLE_DOWN := 0.35
const TOPPLE_RISE := 0.65
const CARD_SIZE := Vector2(60, 45)
## Diyar olayının geldiği dalgalar (0'dan sayılır). Boss dalgasına olay konmaz.
const EVENT_WAVES := [2, 5, 7]
## Olay Disket'i en çok bu kadar ısıtır: tek başına mavi ekrana düşürmez.
const EVENT_HEAT := 0.88
## Biten olayın fişi ekranda bu kadar durur.
const RECEIPT := 3.2
const FAVOR := 0.2
const FAVOR_BOTH := 0.12

var phase := Phase.HUB
var progress: TdProgress
var data: TdBoardData
var index := 0
## Alttan üste.
var floors: Array[TdFloor] = []
var enemies: Array[TdEnemy] = []
var shots: Array[TdShot] = []
## {charge, at, wait, again, boost, brew, hand, child}
var pulses: Array[Dictionary] = []
var puddles: Array[Dictionary] = []
## Karides Guru'nun gönderileri.
var cards: Array[Dictionary] = []
## Yere serilen, yakalanabilir sloplar: {data, at, fall, left}
var bodies: Array[Dictionary] = []
## Vincin getirdikleri: {data, level}
var offers: Array[Dictionary] = []
## Süren diyar olayı (yoksa null) ve biten olayın fişi: {title, words, scrap, grade, age} ya da boş.
var event: TdEvent
var receipt := {}
## Kulenin yatıklığı (radyan): yalnız ZEMİN KAYIYOR değiştirir.
var lean := 0.0
## Makarna Yiyen Adam'ın ağzındaki kat: {data, level, at, left, need} ya da boş. Kaybolmaz, yalnız geri alınır.
var eaten := {}
## Unutan Küp kuleyi ters çevirdiyse düzelmesine kalan süre.
var flipped := 0.0
## Yıkılan katların kök tuttuğu bodrum ve prompt'u döndüren uzatma kablosu.
var cellar := TdCellar.new()
var loop := TdLoop.new()
var rebound := TdRebound.new()
var barricade := TdBarricade.new()
## Elementler, kaynaştırma, hedef önceliği ve düşman atışları.
var spells := TdSpells.new()
var threats := TdThreats.new()
## Evrimler, özel maddeler, kalkan ve diken.
var matter := TdMatter.new()
## Eldeki kat: {data, level} ya da boş.
var hand := {}
var boss: TdEnemy
var picks := 0
var rolls := 0
var mesai := 0.0
var mesai_need := FIRST_MESAI
var heat := 0.0
var heat_max := BASE_HEAT
var wave := 0
var wait_left := 0.0
var time := 0.0
var speed := 1
var oc_left := 0.0
var oc_rest := 0.0
var topple_rest := 0.0
## Devrilme: -1 yok, 0'dan başlayarak süre.
var topple := -1.0
var topple_side := 1
## "İleri > İleri > Son": vinçten kendi seçer.
var auto_pick := false
var quiet := false
## Halis'in bariyerinin içi (td_lesson.gd): dalga gelmez, kayıt ayrıdır, kule yıkılmaz.
var sandbox := false
var run := {}
var aim_point := Vector2(CENTER, 200)

var _piles := {-1: [] as Array[TdEnemy], 1: [] as Array[TdEnemy]}
var _queue: Array[Dictionary] = []
var _spawn_left := 0.0
var _plan: Array[Dictionary] = []
var _planned_wave := -1
var _linger := 0.0
var _beat := 0.0
var _click_left := 0.0
var _holding := false
var _aiming := 0.0
var _smash := false
var _auto_wait := 0.0
var _skips := 0
var _revived := false
var _dirty := false
var _floats: Array[Dictionary] = []
var _rings: Array[Dictionary] = []
var _beams: Array[Dictionary] = []
var _flash := 0.0
var _hot_said := false
var _clock := 0.0
var _shake := 0.0
var _climbed := 0.0
var _last_cue := {}
var _hook_drop := 0.0
var _sky := TdSky.new()
var _world := Node2D.new()
var _back := Node2D.new()
var _front := Node2D.new()
var _leaving := false



func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if progress == null:
		progress = TdProgress.load_or_new()
	cellar.game = self
	loop.game = self
	rebound.game = self
	barricade.game = self
	spells.game = self
	threats.game = self
	matter.game = self
	add_child(_world)
	_world.add_child(_sky)
	_back.z_index = 2
	_back.draw.connect(_draw_back)
	_world.add_child(_back)
	_front.z_index = 40
	_front.draw.connect(_draw_front)
	_world.add_child(_front)
	_show_board(progress.board)
	if quiet:
		return
	GameManager.current_world = preload("res://resources/worlds/chapter_2.tres")
	GameManager.progress_restored.connect(_on_save_wiped)
	SettingsManager.binds_changed.connect(changed.emit)
	GameManager.request_screen_shake.connect(shake)
	for part: Array in [["hud", 3], ["result", 8], ["tree", 2], ["guide", 6], ["lesson", 7]]:
		var layer: CanvasLayer = load("res://scripts/td/td_%s.gd" % (part[0] if part[0] == "lesson" else part[0] + "_ui")).new()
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
	var cinema := preload("res://scripts/replay_ui.gd").new()
	var guide := get_node("Guide")
	cinema.host = "HALİS"
	cinema.talks = guide.heard
	cinema.replay = guide.present.bind(true)
	cinema.busy = func() -> bool: return GameManager.guide_open or sandbox
	var index_ui := preload("res://scripts/td/td_index_ui.gd").new()
	index_ui.game = self
	for node: CanvasLayer in [home, admin, cursor, pause, crt, cinema, index_ui]:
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
	if sandbox:
		get_node("Lesson").stop()
	progress.on_disk = false
	GameManager.open_chapter.call_deferred(GameManager.CHAPTER_1)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and progress != null and not quiet:
		progress.save()


# ---------------------------------------------------------------- tur

func _show_board(at: int) -> void:
	data = TdProgress.board_data(at)
	_climbed = 0.0
	if not quiet:
		_sky.setup(data)


func select_board(to: int) -> void:
	if phase != Phase.HUB:
		return
	progress.board = clampi(to, 0, progress.last_board())
	_show_board(progress.board)
	changed.emit()


func start_run() -> void:
	if phase == Phase.PLAY:
		return
	_clear_field()
	index = progress.board
	if not quiet:
		Backdrop.shuffle(2)
	_show_board(index)
	heat_max = BASE_HEAT + progress.total("can")
	heat = 0.0
	wave = 0
	time = 0.0
	# İlk dalga, ilk kat yapıştırılana kadar bekler.
	wait_left = INF
	oc_left = 0.0
	oc_rest = 0.0
	topple_rest = 0.0
	mesai = 0.0
	mesai_need = FIRST_MESAI
	rolls = int(progress.total("vinc_yenile"))
	_skips = int(progress.total("kilit"))
	_revived = false
	_hot_said = false
	_beat = 0.6
	run = {"board": index, "wave": 0, "kills": 0, "scrap": 0.0, "chips": 0, "won": false, "time": 0.0, "first": false, "overtime": progress.is_overtime(index),
		"height": 0, "peak": 0.0, "merges": 0, "caught": 0, "returns": 0, "streak": 0, "walls": 0, "blocks": 0, "reacts": 0, "fusions": 0, "shot_down": 0, "events": [], "guest": randi_range(1, 2)}
	spells.deal()
	speed = mini(speed, max_speed())
	_set_phase(Phase.PLAY)
	cue("connect")
	insert(0, TdProgress.floor_of("dayi"), 1 + int(progress.total("kidem")))
	picks = 1 + int(progress.total("baslangic"))
	_call_crane()
	# Halis ilk turun içinde ortaya çıkar; bariyeri dağılınca tur baştan başlar.
	if not quiet and get_node("Lesson").due():
		get_node("Lesson").enter()
	elif not quiet:
		var story: Array = Lines.OVERTIME if run.overtime else Lines.OPENING[index]
		for i in story.size():
			_say_later(1.0 + i * 3.2, story[i])


func _clear_field() -> void:
	close_event()
	rebound.reset()
	spells.reset()
	threats.reset()
	matter.reset()
	barricade.walls.clear()
	barricade.built_at = -1
	_planned_wave = -1
	_plan.clear()
	_holding = false
	_aiming = 0.0
	_click_left = 0.0
	for group: Array in [floors, enemies, shots]:
		for item: Node in group:
			item.queue_free()
		group.clear()
	for list: Array in [pulses, puddles, cards, bodies, offers, _queue, _floats, _rings, _beams, _piles[-1], _piles[1]]:
		list.clear()
	hand = {}
	cellar.reset()
	loop.reset()
	boss = null
	receipt = {}
	eaten = {}
	flipped = 0.0
	picks = 0
	topple = -1.0


func _set_phase(to: Phase) -> void:
	phase = to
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
	_show_board(progress.board)
	_set_phase(Phase.HUB)


func give_up() -> void:
	if phase == Phase.PLAY and not sandbox:
		_finish(false)


func _finish(won: bool) -> void:
	if sandbox:
		return
	close_event()
	run.won = won
	run.time = time
	run.wave = wave
	progress.runs += 1
	progress.kills += run.kills
	progress.seconds += time
	progress.tallest = maxi(progress.tallest, run.height)
	progress.peak = maxf(progress.peak, run.peak)
	if won:
		run.first = index == progress.cleared
		run.chips = data.chips if run.first else 1
		if run.first:
			progress.cleared += 1
	elif run.overtime:
		progress.best_overtime = maxi(progress.best_overtime, wave)
		run.chips = wave / 5
	progress.chips += run.chips
	oc_left = 0.0
	offers.clear()
	hand = {}
	pulses.clear()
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
			# Kaybedince kule sahiden yıkılır.
			for floor_ in floors:
				floor_.speed = randf_range(-420, -160)
				floor_.focus = [-1, 1].pick_random()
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
	spells.fx.tick(delta)
	_shake = maxf(0.0, _shake - delta * 14.0)
	_hook_drop = minf(1.0, _hook_drop + delta * 2.2)
	_world.position = Vector2.from_angle(randf() * TAU) * _shake
	for list: Array in [_floats, _rings, _beams]:
		for item: Dictionary in list:
			item.age += delta
			if item.has("born"):
				item.born += delta
	_floats = _floats.filter(func(item: Dictionary) -> bool: return item.age < item.life)
	_rings = _rings.filter(func(item: Dictionary) -> bool: return item.age < 0.3)
	_beams = _beams.filter(func(item: Dictionary) -> bool: return item.age < 0.16)
	if phase == Phase.PLAY and not GameManager.guide_open:
		_read_mouse(delta)
		# Hızlandırılınca adım büyümez, adım sayısı artar.
		var left := minf(delta, 0.1) * speed
		while left > 0.0 and phase == Phase.PLAY:
			tick(minf(left, 0.034))
			left -= 0.034
	elif phase == Phase.LOST:
		_tumble(delta)
	var share := float(wave) / (WAVES - 1) if not run.get("overtime", false) else 0.5 + 0.5 * sin(wave * 0.35)
	_climbed = lerpf(_climbed, clampf(share, 0.0, 1.0) if phase != Phase.HUB else 0.0, 1.0 - exp(-1.1 * delta))
	_sky.climb(_climbed, height())
	for i in floors.size():
		_pose(floors[i], i)
	_back.queue_redraw()
	_front.queue_redraw()
	if _dirty:
		_dirty = false
		changed.emit()


func _read_mouse(delta: float) -> void:
	aim_point = get_global_mouse_position()
	_aiming = maxf(0.0, _aiming - delta)
	if not Input.is_action_pressed(&"attack"):
		_holding = false
	elif _holding:
		_aiming = 0.5
		send_prompt()


func tick(delta: float) -> void:
	if phase != Phase.PLAY:
		return
	time += delta
	_click_left = maxf(0.0, _click_left - delta)
	oc_rest = maxf(0.0, oc_rest - delta)
	oc_left = maxf(0.0, oc_left - delta)
	topple_rest = maxf(0.0, topple_rest - delta)
	heat = maxf(0.0, heat - progress.total("sogutma") * delta)
	if wait_left > 0.0:
		wait_left -= delta
		if wait_left <= 0.0:
			_begin_wave()
	_spawn(delta)
	rebound.tick(delta)
	barricade.tick(delta)
	spells.tick(delta)
	threats.tick(delta)
	matter.tick(delta)
	if phase != Phase.PLAY:
		return
	_tick_floors(delta)
	if topple >= 0.0:
		_tick_topple(delta)
	else:
		if (event == null or not event.holds_prompt()):
			_beat -= delta * tempo()
		if _beat <= 0.0:
			_beat += BEAT
			launch(1.0, false)
		_tick_pulses(delta)
		loop.tick(delta)
	cellar.tick(delta)
	for shot in shots:
		shot.tick(delta, self)
	_tick_puddles(delta)
	_tick_bodies(delta)
	_tick_event(delta)
	_tick_tricks(delta)
	_arrange_piles()
	# Tick sırasında yeni slop eklenebilir (bölünme, çağırma).
	for foe: TdEnemy in enemies.duplicate():
		if foe.alive:
			foe.tick(delta, self)
			if phase != Phase.PLAY:
				return
	_sweep()
	if auto_pick or quiet:
		_auto_wait -= delta
		if _auto_wait <= 0.0:
			_auto_wait = 0.5
			TdChain.autopilot(self)
	if wait_left <= 0.0 and _queue.is_empty() and not sandbox:
		if _linger <= PATIENCE and _linger + delta > PATIENCE:
			puff(Vector2(320, 130), "SLOPLARIN SABRI TAŞTI!", RetroUI.ACCENT_RED, 1.6)
			cue("horn")
		_linger += delta
		var last: bool = wave >= WAVES - 1 and not run.overtime
		if enemies.is_empty() or (_linger > LINGER * 2.0 and boss == null and not last):
			_end_wave()


func _sweep() -> void:
	for list: Array in [enemies, shots]:
		for item: Node in list:
			if not item.alive:
				item.queue_free()
	for side: int in _piles:
		_piles[side].assign(_piles[side].filter(func(foe: TdEnemy) -> bool: return foe.alive and foe.mode == TdEnemy.Mode.PILE))
	enemies = enemies.filter(func(foe: TdEnemy) -> bool: return foe.alive)
	shots = shots.filter(func(shot: TdShot) -> bool: return shot.alive)


# ---------------------------------------------------------------- dalga

func wave_text(at: int) -> String:
	if not run.get("overtime", false):
		return data.waves[at] if at < WAVES else ""
	# Fazla mesai: bütün diyarların dalgaları karışır, her onuncusu bir büyük sloptur.
	var random := RandomNumberGenerator.new()
	random.seed = at * 7919 + 13
	var pool := TdProgress.pool("boards")
	if at % WAVES == WAVES - 1:
		return (pool[(at / WAVES) % pool.size()] as TdBoardData).waves[WAVES - 1]
	var from := pool[random.randi_range(1, pool.size() - 1)] as TdBoardData
	return from.waves[random.randi_range(2, WAVES - 2)] + " " + from.waves[random.randi_range(1, WAVES - 2)]


## Aynı planı vinç, tabelalar ve sahadaki sıra kullanır. İlk düşman çıkınca da değişmez.
func forecast() -> Array[Dictionary]:
	if _planned_wave != wave:
		_plan = TdRaid.plan(self, wave)
		_planned_wave = wave
	return _plan


## Dalgadaki sloplar: [TdEnemyData, adet].
func wave_parts(at: int) -> Array:
	var counts := {}
	for unit: Dictionary in forecast() if at == wave else TdRaid.plan(self, at):
		counts[unit.data] = counts.get(unit.data, 0) + 1
	var parts := []
	for kind: TdEnemyData in counts:
		parts.append([kind, counts[kind]])
	return parts


# "parmak*6@1.2" -> 6. int("6@1.2") Godot'ta 61 okur, önce @ ayrılmalı.
func _count_of(group: String) -> int:
	return int(group.get_slice("@", 0).get_slice("*", 1))


func toughness(at: int) -> float:
	return data.hp_scale * pow(data.growth, at)


func _begin_wave() -> void:
	wait_left = 0.0
	_queue.assign(forecast())
	_spawn_left = 0.2
	_linger = 0.0
	cue("message")
	if not quiet:
		_introduce()
	wave_started.emit(wave)
	if wave % WAVES in EVENT_WAVES:
		if wave % WAVES == EVENT_WAVES[0]:
			run.events.clear()
		start_event(TdEvents.pick(self))
	changed.emit()


# ---------------------------------------------------------------- diyar olayı

## omen: duyurunun süresi. Süren olay varsa önce o kapanır.
func start_event(id: String, omen := TdEvent.OMEN) -> void:
	close_event()
	receipt = {}
	event = TdEvents.make(id)
	event.setup(self, TdEvents.about(id), omen)
	run.events.append(id)
	progress.remember(id)
	cue("horn")
	changed.emit()


## Olayı ödülsüz keser; elinde kat varsa geri verir.
func close_event() -> void:
	if event == null:
		return
	var old := event
	old.close()
	event = null
	lean = 0.0


func on_event_done(of: TdEvent) -> void:
	lean = 0.0
	run["olay_%s" % of.data.id] = int(of.grade)
	cue("level" if of.grade == TdEvent.Grade.GREAT else "close")
	if not of.tame:
		receipt = {"title": of.data.title, "words": of.words, "scrap": of.scrap, "grade": of.grade, "age": 0.0}
	changed.emit()


# Olay gerçek saniyeyle işler: x3 hızda da oyuncunun tepki süresi aynıdır.
func _tick_event(delta: float) -> void:
	if not receipt.is_empty():
		receipt.age += delta / speed
		if receipt.age > RECEIPT:
			receipt = {}
	if event == null:
		return
	event.advance(delta / speed)
	if event != null and event.stage == TdEvent.Stage.OVER:
		event = null
		changed.emit()


## Olay ödülü: share 1.0 iken bir dalganın bitiş ödülü kadardır. Yazılacak tutarı döner.
func event_pay(share: float) -> float:
	var amount := share * 4.0 * (wave + 1) * data.scrap_scale
	_earn_scrap(amount)
	return amount * progress.mult("hurda")


## Olayın ısısı: canın payı kadar, ama tek başına turu bitirmez.
func warm(share: float) -> void:
	var to := clampf(heat + heat_max * share, heat, maxf(heat, heat_max * EVENT_HEAT))
	if to > heat:
		puff(top_point() + Vector2(0, -28), "+%d°" % maxi(1, roundi(70.0 * (to - heat) / heat_max)), RetroUI.ACCENT_RED)
		heat = to
		_flash = 0.3
		cue("danger")


## Kart, kat ya da gönderi olmayan boş yer: "herhangi bir yere tıkla" diyen olaylar buna bakar.
func is_open(point: Vector2) -> bool:
	return offer_at(point) < 0 and floor_at(point) < 0 and (hand.is_empty() or not near_tower(point))

func swap_floors(a: int, b: int) -> void:
	var held := floors[a]
	floors[a] = floors[b]
	floors[b] = held
	for spot: int in [a, b]:
		wave_ring(Vector2(CENTER, GROUND - floors[spot].lift - 12), 34.0, Color("5fd0f0"))
	_dirty = true


# Yeni görülen slopun ipucu, yoksa akıştan rastgele gönderi.
func _introduce() -> void:
	for part: Array in wave_parts(wave):
		var kind: TdEnemyData = part[0]
		if not kind.tip.is_empty() and kind.id not in progress.met:
			progress.met.append(kind.id)
			said.emit("", kind.tip)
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
		var foe := add_enemy(next.data, next.side)
		if foe.is_boss():
			_boss_arrives(foe)


func add_enemy(kind: TdEnemyData, side: int, at := Vector2.INF) -> TdEnemy:
	var foe := TdEnemy.new()
	var spot := at
	if not at.is_finite():
		spot = Vector2(CENTER + side * 350.0, randf_range(60, 150) if kind.quirk == TdEnemyData.Trait.FLY else GROUND - 20.0)
	foe.setup(kind, side, toughness(wave), spot)
	_world.add_child(foe)
	enemies.append(foe)
	return foe


func _end_wave() -> void:
	_earn_scrap(4.0 * (wave + 1) * data.scrap_scale * progress.mult("dalga"))
	heat = maxf(0.0, heat - progress.total("dalga_sogut"))
	for floor_ in floors:
		floor_.hp = minf(floor_.max_hp, floor_.hp + floor_.max_hp * (HEAL + progress.total("onar")))
		floor_.waves += 1
	wave += 1
	run.wave = wave
	if wave >= WAVES and not run.overtime:
		_finish(true)
		return
	picks += 1
	wait_left = WAVE_WAIT
	cue("collect")
	_call_crane()
	changed.emit()


## Dalgayı erken çağırma ödülü.
func early_bonus() -> float:
	return ceilf(wait_left) * 0.6 * (wave + 1) * data.scrap_scale * progress.mult("erken") if wave > 0 and wait_left > 0.0 and is_finite(wait_left) else 0.0


func call_early() -> void:
	if phase != Phase.PLAY or wait_left <= 0.0 or not is_finite(wait_left):
		return
	var bonus := early_bonus()
	if bonus > 0.0:
		_earn_scrap(bonus)
		puff(Vector2(320, 60), "+%s Hurda" % TdProgress.short(bonus), RetroUI.ACCENT_AMBER)
	_begin_wave()


# ---------------------------------------------------------------- vinç ve el

func shop() -> Array:
	return TdProgress.pool("floors").filter(func(item: TdFloorData) -> bool:
		if item.act in [Act.SPELL, Act.MATTER]:
			# Kaynaşma katı vinçten gelmez, oyuncu yapar. Elementlerin üçü bu turun payına düşer.
			return not item.is_fused() and item.id in spells.deck
		return item.from_board <= index if item.is_slop() else (item.unlock_card.is_empty() or progress.has(item.unlock_card)))


func offer_count() -> int:
	return mini(HOOKS.size(), OFFERS + int(progress.total("vinc_secenek")))


func hook_point(i: int) -> Vector2:
	var drop := ease(clampf(_hook_drop * 1.6 - i * 0.18, 0.0, 1.0), 0.3) if not quiet else 1.0
	# Bariyerin içine yalnız üçüncü kanca sığar.
	return (HOOKS[mini(i + 2 * int(sandbox), HOOKS.size() - 1)] as Vector2) + Vector2(1.5 * sin(_clock * 1.7 + i * 2.0), -150.0 * (1.0 - drop))


func _call_crane() -> void:
	if picks <= 0 or not offers.is_empty():
		return
	_roll()


func _roll() -> void:
	offers.clear()
	var draft := TdDraft.candidates(self)
	var pool := shop() if draft.is_empty() else []
	for i in offer_count():
		var item := _draw_offer(pool) if draft.is_empty() else draft[i]
		offers.append({"data": item, "level": 1 + int(randf() < progress.total("vinc_kalite")) + int(randf() < progress.total("vinc_kalite") * 0.35)})
	_hook_drop = 0.0
	cue("vinc")
	changed.emit()


# Kuledeki katlar daha sık gelir, yoksa birleştirmek şansa kalırdı.
func _draw_offer(pool: Array) -> TdFloorData:
	for attempt in 12:
		var item: TdFloorData = pool.pick_random()
		if not floors.is_empty() and randf() < 0.38:
			item = (floors.pick_random() as TdFloor).data
			if item.is_fused():
				# Son kaynaşmanın malzemesi bir damardır, vinçten gelmez.
				item = null if item.is_final() else TdProgress.floor_of(item.ingredients[randi() % 2])
		elif randf() < 0.24 and not spells.deck.is_empty():
			item = TdProgress.floor_of(spells.deck.pick_random())
		if item not in pool:
			continue
		if item.is_slop() and randf() < 0.45:
			continue
		if offers.all(func(offer: Dictionary) -> bool: return offer.data != item):
			return item
	for item: TdFloorData in pool:
		if offers.all(func(offer: Dictionary) -> bool: return offer.data != item):
			return item
	return pool.pick_random()


func reroll() -> void:
	if phase == Phase.PLAY and rolls > 0 and not offers.is_empty():
		rolls -= 1
		_roll()


## Vinçten bir kat alınır, ötekiler geri çekilir. Eli doluysa eldeki yere atılır.
func take_offer(i: int) -> void:
	if phase != Phase.PLAY or i < 0 or i >= offers.size():
		return
	drop_hand()
	hand = offers[i]
	offers.clear()
	picks -= 1
	cue("grab")
	changed.emit()


## Eldeki atılır: yere düştüğü yanda patlar.
func drop_hand() -> void:
	if hand.is_empty():
		return
	_dump(hand.data, hand.level, 1 if aim_point.x > CENTER else -1)
	hand = {}
	_after_place()


func _dump(what: TdFloorData, level: int, side: int) -> void:
	var at := Vector2(CENTER + side * 60.0, GROUND - 14.0)
	puff(at + Vector2(0, -30), "AŞAĞI!", RetroUI.ACCENT_AMBER)
	explode(at, 52.0, base_charge() * 3.0 * pow(TdFloor.LEVEL_POWER, level - 1), 0.6, "atik")


func roof() -> int:
	return mini(MAX_ROOF, BASE_ROOF + int(progress.total("kat"))) - int(not eaten.is_empty()) - (event.holding() if event != null else 0)


## Fare hangi katın arasında: yapıştırma sırası.
func slot_at(point: Vector2) -> int:
	point = _upright(point)
	for i in floors.size():
		if point.y > GROUND - floors[i].lift - floors[i].tall * squeeze() * 0.5:
			return i
	return floors.size()


func near_tower(point: Vector2) -> bool:
	point = _upright(point)
	return absf(point.x - CENTER) < 62.0 and point.y > GROUND - height() - 90.0 and point.y < GROUND + 14.0


## Buraya konursa hangi katla birleşir; -1 birleşmez.
func partner(at: int, id: String, level: int) -> int:
	if at < floors.size() and floors[at].same(id, level):
		return at
	if at > 0 and floors[at - 1].same(id, level):
		return at - 1
	return -1


func place(at: int) -> bool:
	if phase != Phase.PLAY or hand.is_empty():
		return false
	var item := hand
	hand = {}
	at = clampi(at, 0, floors.size())
	if partner(at, item.data.id, item.level) < 0 and floors.size() >= roof():
		# Kule dolu: yerini aldığı kat aşağı atılır.
		var old := floors[mini(at, floors.size() - 1)]
		at = floors.find(old)
		_dump(old.data, old.level, 1 if aim_point.x > CENTER else -1)
		_remove(old)
	insert(at, item.data, item.level)
	_after_place()
	return true


func _after_place() -> void:
	_find_combos()
	if not is_finite(wait_left):
		wait_left = 1.2
	if picks > 0:
		_call_crane()
	changed.emit()


func insert(at: int, what: TdFloorData, level: int) -> void:
	var twin := partner(at, what.id, level)
	if twin >= 0:
		_level_up(twin)
		return
	var floor_ := TdFloor.new()
	floor_.setup(what, level)
	_world.add_child(floor_)
	floor_.lift = (floors[at].lift if at < floors.size() else height()) + (26.0 if not quiet else 0.0)
	floors.insert(at, floor_)
	refresh()
	floor_.hp = floor_.max_hp
	_note_evolution(floor_)
	run.height = maxi(run.height, floors.size())
	cue("yapis")
	wave_ring(CENTER * Vector2.RIGHT + Vector2(0, GROUND - floor_.lift - 12.0), 34.0, what.tint)


func _level_up(at: int) -> void:
	var floor_ := floors[at]
	floor_.level += 1
	run.merges += 1
	refresh()
	floor_.hp = floor_.max_hp
	floor_.swing = 1.0
	var spot := Vector2(CENTER, GROUND - floor_.lift - floor_.tall * 0.5)
	var evolved := floor_.level <= 3 and not floor_.data.evo_titles.is_empty()
	puff(spot + Vector2(0, -18), "EVRİM! %s" % MelezCatalog.upper(floor_.title()) if evolved else ("BİRLEŞTİ! Sv.%d" % floor_.level if floor_.level != 3 else "USTALAŞTI!"), RetroUI.ACCENT_AMBER, 1.5 if evolved else 1.0)
	wave_ring(spot, 46.0, RetroUI.ACCENT_AMBER)
	if evolved:
		spells.fx.evolve(spot, TdMatter.tint_of(floor_.data.element))
	_note_evolution(floor_)
	cue("level")
	if not quiet:
		Art.burst(_world, spot, RetroUI.ACCENT_AMBER, false, 14)
	_join(at)


# İlk kez görülen evrim KATALOG'a yazılır ve bir kez Hurda verir. Sv.3 vinçten gelirse Sv.2'si de öğrenilir.
func _note_evolution(floor_: TdFloor) -> void:
	if floor_.data.evo_titles.is_empty():
		return
	for stage in range(2, mini(floor_.level, 3) + 1):
		var id := "%s:%d" % [floor_.data.id, stage]
		if id in progress.evos:
			continue
		progress.evos.append(id)
		_earn_scrap(8.0 * (wave + 1) * data.scrap_scale)
		said.emit("", "YENİ EVRİM: %s. %s" % [floor_.data.title_at(stage), floor_.data.role_at(stage)])


# Çökme ya da birleşmeyle yan yana gelen ikizler de birleşir.
func _join(at: int) -> void:
	for next: int in [at - 1, at]:
		if next >= 0 and next + 1 < floors.size() and floors[next].same(floors[next + 1].data.id, floors[next + 1].level):
			_remove(floors[next + 1])
			_level_up(next)
			return


func _remove(floor_: TdFloor) -> void:
	var at := floors.find(floor_)
	floors.remove_at(at)
	for pulse in pulses:
		if pulse.at >= at:
			pulse.at -= 1
	floor_.queue_free()


## Kattan tutup ele al: sıra değiştirmek için.
func lift_floor(at: int) -> void:
	if phase != Phase.PLAY or at < 0 or at >= floors.size() or floors.size() < 2 or not hand.is_empty() or topple >= 0.0:
		return
	var floor_ := floors[at]
	if floor_.asleep > 0.0:
		wake(floor_)
		return
	hand = {"data": floor_.data, "level": floor_.level}
	_remove(floor_)
	cue("grab")
	_join(at - 1)
	changed.emit()


func floor_at(point: Vector2) -> int:
	point = _upright(point)
	if topple >= 0.0 or absf(point.x - CENTER) > 30.0:
		return -1
	for i in floors.size():
		var foot := GROUND - floors[i].lift
		if point.y <= foot and point.y > foot - floors[i].tall * squeeze():
			return i
	return -1


# ---------------------------------------------------------------- kulenin gövdesi

## Katın ortası.
func floor_point(floor_: TdFloor) -> Vector2:
	return _leaning(Vector2(CENTER, GROUND - floor_.lift - floor_.tall * 0.5))


# Yatık kulede imlecin dik kuledeki karşılığı.
func _upright(point: Vector2) -> Vector2:
	return point if lean == 0.0 else Vector2(CENTER, GROUND) + (point - Vector2(CENTER, GROUND)).rotated(-lean)


# Dik kuledeki noktanın yatık kuledeki yeri.
func _leaning(point: Vector2) -> Vector2:
	return point if lean == 0.0 else Vector2(CENTER, GROUND) + (point - Vector2(CENTER, GROUND)).rotated(lean)


func height() -> float:
	return floors[-1].lift + floors[-1].tall * squeeze() if not floors.is_empty() else 0.0


## Kule ekrana sığmayınca katlar birbirine gömülür.
func squeeze() -> float:
	var sum := 0.0
	for floor_ in floors:
		sum += floor_.tall
	return minf(1.0, TALLEST / maxf(1.0, sum))


## Disket'in durduğu yer.
func top_point() -> Vector2:
	return _leaning(Vector2(CENTER, GROUND - height() - 16.0))


func _tick_floors(delta: float) -> void:
	var q := squeeze()
	var target := 0.0
	for i in floors.size():
		var floor_ := floors[i]
		floor_.asleep = maxf(0.0, floor_.asleep - delta)
		floor_.mute = maxf(0.0, floor_.mute - delta / speed)
		floor_.bless = maxf(0.0, floor_.bless - delta)
		floor_.safe = maxf(0.0, floor_.safe - delta)
		matter.tend(floor_, delta)
		if floor_.settle(target, delta) > 170.0 and _smash:
			_smash = false
			_crush(floors.size() - i)
		# Üstündeki, alttakinin gerçek yerine oturur: katlar sırayla düşer.
		target = maxf(target, floor_.lift) + floor_.tall * q


# Yıkılan katın üstü düşünce dipteki yığını ezer.
func _crush(count: int) -> void:
	for side: int in _piles:
		for foe: TdEnemy in _piles[side].duplicate():
			hit(foe, base_charge() * 1.6 * count, "cokme")
			if foe.alive:
				foe.shove(16.0)
	shake(4.0 + count, 0.2)
	cue("boom")
	puff(Vector2(CENTER, GROUND - 30), "GÜM!", RetroUI.ACCENT_RED, 0.9)


func _pose(floor_: TdFloor, i: int) -> void:
	floor_.z_index = 10 + i
	if topple >= 0.0:
		var spin := _topple_angle()
		floor_.position = Vector2(CENTER, GROUND) + Vector2(0, -floor_.lift).rotated(spin)
		floor_.rotation = spin
		return
	var sway := sin(_clock * 1.35 + i * 0.32) * i * 0.75
	floor_.position = _leaning(Vector2(CENTER + sway, GROUND - floor_.lift))
	floor_.rotation = cos(_clock * 1.35 + i * 0.32) * 0.012 * i + lean


# Kaybedince katlar sağa sola saçılır.
func _tumble(delta: float) -> void:
	for floor_ in floors:
		floor_.speed += 900.0 * delta
		floor_.lift = floor_.lift - floor_.speed * delta
		if floor_.lift < 0.0:
			floor_.lift = 0.0
			floor_.speed *= -0.35
		floor_.position.x += floor_.focus * 120.0 * delta
		floor_.position.y = GROUND - floor_.lift
		floor_.rotation += floor_.focus * 3.0 * delta


## Aynı hizadaki kat, yoksa Disket kemirilir.
func bite(foe: TdEnemy) -> void:
	var harm: float = foe.data.heat * HEAT_SCALE[mini(index, HEAT_SCALE.size() - 1)] * maxf(0.2, 1.0 - progress.total("filtre")) * (0.42 if not foe.is_boss() else 0.55) * (1.0 + maxf(0.0, _linger - PATIENCE) * 0.05)
	if topple >= 0.0:
		return
	var level := GROUND - foe.position.y
	for i in floors.size():
		var floor_ := floors[i]
		if level < floor_.lift + floor_.tall * squeeze():
			if floor_.safe > 0.0:
				return
			if floor_.shield > 0:
				floor_.shield -= 1
				matter.shield_broke(floor_, foe)
				return
			matter.thorns(i, foe)
			floor_.hp -= harm
			floor_.hurt = 0.14
			cue("isir")
			if floor_.hp <= 0.0:
				_break_floor(i)
			return
	burn(harm * 1.5)


func _break_floor(at: int) -> void:
	var floor_ := floors[at]
	var spot := Vector2(CENTER, GROUND - floor_.lift - floor_.tall * 0.5)
	puff(spot, "%s ÇÖKTÜ!" % MelezCatalog.upper(floor_.title()), RetroUI.ACCENT_RED, 1.1)
	cellar.bury(floor_)
	if not quiet:
		Art.burst(_world, spot, floor_.data.tint, true, 16)
	_remove(floor_)
	_smash = at < floors.size()
	cue("kirik")
	shake(5.0, 0.25)
	_join(at - 1)
	cellar.rise()
	refresh()


## Disket ısınır.
func burn(amount: float) -> void:
	if _skips > 0:
		_skips -= 1
		puff(top_point() + Vector2(0, -24), "KİLİTLİ!", RetroUI.ACCENT_GREEN)
		return
	heat += amount
	_flash = 0.3
	shake(3.0, 0.15)
	puff(top_point() + Vector2(0, -28), "+%d°" % maxi(1, roundi(70.0 * amount / heat_max)), RetroUI.ACCENT_RED)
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
	_dirty = true


## Gösterge: 30 derece serin, 100 mavi ekran.
func degrees() -> int:
	return mini(100, 30 + floori(70.0 * heat / heat_max))


func is_hot() -> bool:
	return heat > heat_max * 0.5


## Timsah Disket'e çakıldı.
func crash(foe: TdEnemy) -> void:
	foe.alive = false
	wave_ring(foe.position, 30.0, RetroUI.ACCENT_RED)
	cue("boom")
	burn(foe.data.heat * 1.6 * HEAT_SCALE[mini(index, HEAT_SCALE.size() - 1)] * maxf(0.2, 1.0 - progress.total("filtre")))


func _format() -> void:
	_revived = true
	heat = heat_max * 0.35
	for foe: TdEnemy in enemies.duplicate():
		if foe.alive:
			if foe.is_boss():
				foe.hurt(foe.hp * 0.15)
				foe.stun(3.0)
			else:
				_kill(foe)
	cards.clear()
	puff(Vector2(320, 130), "FORMAT ATILDI", RetroUI.ACCENT_GREEN, 1.6)
	cue("nova")
	shake(6.0, 0.3)


# ---------------------------------------------------------------- yığın

func join_pile(foe: TdEnemy) -> void:
	if foe.is_boss():
		foe.mode = TdEnemy.Mode.PILE
		foe.perch = foe.position
		return
	var pile: Array[TdEnemy] = _piles[foe.side]
	if foe not in pile:
		pile.append(foe)
	foe.mode = TdEnemy.Mode.PILE


# Gelen gelenin omzuna çıkar. Kuleden bir sıra yükseğe kadar; sığmayan arkada bekler.
func _arrange_piles() -> void:
	for side: int in _piles:
		var tall := 0.0
		var row := 0
		var waiting := 0
		var limit := height() + 26.0
		for foe: TdEnemy in _piles[side]:
			if not foe.alive or foe.mode != TdEnemy.Mode.PILE:
				continue
			var step := minf(21.0, foe.half() * 1.15)
			if row < PILE_ROOM and tall < limit:
				foe.row = row
				foe.perch = Vector2(CENTER + side * (foe.contact() + 2.0 * sin(row * 2.4)), GROUND - tall - foe.half())
				tall += step
			else:
				foe.row = 0
				foe.perch = Vector2(CENTER + side * (foe.contact() + 34.0 + 9.0 * waiting), GROUND - foe.half())
				waiting += 1
				foe._bite = 0.6
			row += 1


# ---------------------------------------------------------------- prompt

func base_charge() -> float:
	return BASE_CHARGE * progress.mult("hasar")


func climb_share() -> float:
	return CLIMB + progress.total("tirman")


## Kulenin ortak hızı.
func tempo() -> float:
	var pace := progress.mult("hiz")
	if oc_left > 0.0:
		pace *= 1.6 + progress.total("oc_guc")
	if is_hot():
		pace *= 1.0 + progress.total("sicak")
	if event != null and event.is_live():
		pace *= event.tempo()
	var rush := 0.0
	for floor_ in floors:
		if floor_.data.act == Act.RUSH and floor_.asleep <= 0.0:
			rush = maxf(rush, floor_.data.power * floor_.soft() * progress.mult("slop_guc"))
	return pace * (1.0 + rush)


func walk_pace() -> float:
	return (1.0 - progress.total("agir")) * (event.walk() if event != null and event.is_live() else 1.0)


func launch(share: float, by_hand: bool, from := -1, child := false) -> void:
	pulses.append({"charge": base_charge() * share * (event.charge(by_hand) if event != null and event.is_live() else 1.0), "at": from, "wait": STEP, "again": 0, "boost": 1.0, "brew": 0.0, "hand": by_hand, "child": child, "alive": true, "lap": 0, "charm": ""})
	if from < 0:
		cellar.prime(pulses[-1])


func has_cellar() -> bool:
	return progress.has("bodrum")


func has_cable() -> bool:
	return progress.has("kablo")


func click_share() -> float:
	return CLICK_POWER * progress.mult("imlec")


func click_wait() -> float:
	return CLICK_WAIT / progress.mult("imlec_hiz")


## Eldiven imlecin halkası (glove_cursor.gd).
func cursor_radius() -> float:
	return maxf(14.0, splash())


func cursor_wait_share() -> float:
	return _click_left / click_wait()


func splash() -> float:
	return progress.total("imlec_alan")


## Oyuncu elle prompt yollar; o sırada bütün katlar imlecin gösterdiği slopa vurur.
func send_prompt() -> void:
	if phase != Phase.PLAY or _click_left > 0.0 or topple >= 0.0:
		return
	_click_left = click_wait()
	launch(click_share(), true)
	if event != null and event.is_live():
		event.on_prompt()


func _tick_pulses(delta: float) -> void:
	for pulse in pulses.duplicate():
		pulse.wait -= delta * (maxf(1.0, tempo()) if pulse.lap == 0 else 1.0)
		while pulse.wait <= 0.0 and pulse.alive:
			pulse.wait += STEP * (1.0 if pulse.lap == 0 else TdLoop.PACE)
			pulse.at += 1
			loop.turn(pulse)
			if not pulse.alive:
				break
			if pulse.at >= floors.size():
				_answer(pulse)
				pulse.alive = false
			else:
				_visit(pulse, floors[pulse.at], pulse.at)
	pulses = pulses.filter(func(pulse: Dictionary) -> bool: return pulse.alive)


func _visit(pulse: Dictionary, floor_: TdFloor, at: int) -> void:
	if floor_.asleep > 0.0:
		pulse.alive = false
		puff(Vector2(CENTER + 40, GROUND - floor_.lift - 10), "TAKILDI!", Color("f7d878"))
		return
	# Kabloda dönerken destekler yalnız ilk turda çalışır, yoksa çarpanlar patlardı.
	if floor_.mute > 0.0 or (pulse.lap > 0 and _job(at) in GANG):
		return
	floor_.swing = 1.0
	var times := 1
	var boost := 1.0
	if _job(at) not in GANG:
		times += mini(MOST_AGAIN, pulse.again)
		boost = pulse.boost
		pulse.again = 0
		# Yağ Fıçısı Yalaka'nın övgüsü iki silaha yeter.
		if pulse.get("cheer", false):
			pulse.cheer = false
		else:
			pulse.boost = 1.0
	if randf() < progress.total("tekrar_" + floor_.data.id):
		times += 1
	# Alttaki elementin ısıttığı silah o elementle vurur.
	var mine := TdMatter.own(floor_.data, floor_.level)
	if _job(at) not in GANG and _job(at) != Act.SPELL:
		# Evrimli silah kendi elementini de taşır: ikisi tek vuruşta tepkime çıkarır.
		spells.charm = TdMatter.mix(pulse.charm, mine)
		if not pulse.charm.is_empty():
			floor_.charm_tint = TdMatter.tint_of(pulse.charm)
			floor_.charm_left = 0.7
		pulse.charm = ""
	for i in times:
		var carried := spells.charm
		_act(floor_, floor_.data, floor_, at, pulse, boost)
		spells.charm = carried
	spells.charm = ""
	# Evrimli destek vurmaz, elementini üstündeki silaha verir.
	if _job(at) in GANG and not mine.is_empty() and pulse.charm.is_empty():
		pulse.charm = mine
	if times > 1 and not pulse.hand:
		puff(Vector2(CENTER - 44, GROUND - floor_.lift - 12), "x%d" % times, RetroUI.ACCENT_AMBER)
	if pulse.lap == 0:
		pulse.charge *= 1.0 + climb_share()
	var pair := combo_at(at)
	if pair != null and pulse.lap == 0:
		pulse.charge *= 1.0 + pair.power
	if not quiet:
		AudioManager.play_kule(at, pulse.hand)


## Bu kat altındakiyle denk düşüyorsa ikili, yoksa null.
func combo_at(at: int) -> TdComboData:
	return TdProgress.combo(floors[at - 1].data.id, floors[at].data.id) if at > 0 and at < floors.size() else null


## Buraya yapışsa kuracağı ilk denk ikili.
func combo_if(at: int, id: String) -> TdComboData:
	var pair: TdComboData = TdProgress.combo(floors[at - 1].data.id, id) if at > 0 else null
	if pair == null and at < floors.size():
		pair = TdProgress.combo(id, floors[at].data.id)
	return pair


# Yeni bulunan ikili bir kez Hurda verir.
func _find_combos() -> void:
	for at in floors.size():
		var pair := combo_at(at)
		if pair == null:
			continue
		var id := "%s+%s" % [pair.below, pair.above]
		if id in progress.combos:
			continue
		progress.combos.append(id)
		var gift := 12.0 * (wave + 1) * data.scrap_scale
		_earn_scrap(gift)
		var spot := Vector2(CENTER, GROUND - floors[at].lift)
		puff(spot + Vector2(0, -34), "DENK DÜŞTÜ: %s" % MelezCatalog.upper(pair.title), RetroUI.ACCENT_AMBER, 2.0)
		wave_ring(spot, 60.0, RetroUI.ACCENT_AMBER)
		cue("level")
		said.emit("", "%s! %s (%d/%d ikili bulundu)" % [pair.title, pair.joke, progress.combos.size(), TdProgress.pool("combos").size()])


# Katın o anki işi: Halüsinasyon alttakinin işini yapar.
func _job(at: int) -> Act:
	var act := floors[at].data.act
	return floors[at - 1].data.act if act == Act.ECHO and at > 0 else act


# who: işi yapan veri (Halüsinasyon alttakinin verisiyle çalışır), floor_: gücü ve yeri veren kat.
func _act(floor_: TdFloor, who: TdFloorData, host: TdFloor, at: int, pulse: Dictionary, boost: float) -> void:
	var p := progress
	var power: float = pulse.charge * who.damage * floor_.force() * boost * _own_mult(who) * (1.0 + favor_share(who)) * _team() * (2.0 if host.bless > 0.0 else 1.0)
	var gang := floor_.soft() * boost * (p.mult("slop_guc") if who.is_slop() else 1.0)
	var from := Vector2(host.position.x if not quiet else CENTER, GROUND - host.lift - host.tall * 0.5)
	match who.act:
		Act.SPELL:
			spells.cast(who, floor_, from, power, pulse)
		Act.MATTER:
			matter.cast(who, floor_, host, at, from, power, pulse)
		Act.SLIPPER:
			var count := 1 + int(floor_.is_master()) + int(p.total("ek_dayi"))
			var found := targets(count, false, who.id)
			for i in mini(found.size(), count):
				if floor_.is_master():
					matter.boomerang("terlik", from, found[i], power * 0.55, who.id, spells.charm)
				else:
					shoot(from, found[i], TdShot.Look.SLIPPER, power, who.id)
			host.count += 1
			if p.has("dayi_hop") and host.count % 5 == 0:
				for foe in enemies:
					foe.stun(0.7)
				puff(from + Vector2(0, -20), "HOP HEMŞERİM!", RetroUI.ACCENT_AMBER)
		Act.GUST:
			for foe in enemies_near(Vector2(CENTER, GROUND - 60), who.power * p.mult("alan_fan")):
				hit(foe, power, who.id)
				if not pulse.hand and foe.alive:
					foe.shove(13.0 * p.mult("itme"))
				if floor_.is_master():
					foe.slow(0.3, 1.5)
			if floor_.is_master():
				for side: int in [-1, 1]:
					matter.tornado("hortum", side, power * 0.45, who.id, spells.charm, 24.0 * p.mult("alan_fan"))
			wave_ring(from, 60.0, who.tint)
			cue("fan")
		Act.SMASH:
			var found := targets(1, true, who.id)
			if not found.is_empty():
				var spot := found[0].position
				for foe in enemies_near(spot, who.power * p.mult("alan_stajyer"), true):
					if floor_.is_master():
						foe.stun(0.45)
					hit(foe, power, who.id)
				if floor_.is_master():
					for side: int in [-1, 1]:
						var wave_ := matter.roll("sarsinti", side, power * 0.55, who.id, spells.charm, (spot.x - CENTER) * side, 130.0)
						wave_.stuns = 0.3
				wave_ring(spot, who.power, who.tint)
				_beam(from, spot, who.tint, 5.0)
		Act.CHAIN:
			var found := targets(1, false, who.id)
			if not found.is_empty():
				_chain(from, found[0], int(who.power) + int(p.total("ek_bot")) + (3 if floor_.is_master() else 0), power, who.id, floor_.is_master())
		Act.PUDDLE:
			for side: int in [-1, 1]:
				_pour(side, 30.0 * (1.5 if floor_.is_master() else 1.0), who.power * p.mult("sure_macun"), power, minf(0.75, 0.35 + p.total("yavas")), floor_.is_master())
			cue("splat")
		Act.SNIPE:
			var target: TdEnemy = null
			if spells.aim_of(who.id) != TdSpells.Aim.NEAR:
				target = targets(1, false, who.id).pop_front()
			else:
				for foe in enemies:
					if foe.alive and (target == null or foe.hp > target.hp):
						target = foe
			if target != null:
				host.count += 1
				if floor_.is_master():
					# Matkap durmaz: hedefi deler, kanadın sonuna kadar gider.
					var drill := matter.throw(TdMatter.Move.PIERCE, "fatura", from, from.direction_to(target.position), power * (3.0 if host.count % 3 == 0 else 1.0), who.id, spells.charm)
					drill.speed = 620.0
					drill.radius = 17.0
					drill.reach = 340.0
				else:
					shoot(from, target, TdShot.Look.PAPER, power, who.id)
				cue("print")
		Act.BLAST:
			host.count += 1
			if host.count % 3 != 0:
				return
			var found := targets(1, false, who.id)
			if not found.is_empty():
				var shot := shoot(from, found[0], TdShot.Look.FUSE, power, who.id)
				shot.blast = who.power * p.mult("alan_psu")
				shot.stuns = 0.6 if floor_.is_master() else 0.0
				shot.splits = 3 if floor_.is_master() else 0
		Act.BEAM:
			var found := targets(2 if floor_.is_master() else 1, false, who.id)
			if found.is_empty():
				return
			var id := found[0].get_instance_id()
			host.heat = minf(1.0, host.heat + 0.12) if id == host.focus or floor_.is_master() else 0.0
			host.focus = id
			for foe in found:
				var glow := Color("7dff6a").lerp(Color("ff5a3c"), host.heat)
				var hot := power * (1.0 + (who.power - 1.0) * p.mult("rampa") * host.heat)
				if floor_.is_master():
					matter.ray(from, foe, hot, who.id, glow, 5.0 + 5.0 * host.heat)
				else:
					_beam(from, foe.position, glow, 3.0 + 4.0 * host.heat)
					hit(foe, hot, who.id)
		Act.TEA:
			var gain := maxf(pulse.brew, who.power * gang * p.mult("cay"))
			pulse.charge *= (1.0 + gain) / (1.0 + pulse.brew)
			pulse.brew = gain
			_steam(from)
			if floor_.is_master():
				_jab_all(enemies_near(Vector2(CENTER, GROUND - 34.0), 84.0), matter.jab(who, floor_, pulse), who)
		Act.TOKEN:
			pulse.charge += base_charge() * who.power * gang * (click_share() if pulse.hand else 1.0)
			if floor_.is_master():
				for foe in targets(3, false, who.id):
					matter.drop("token", foe.position, matter.jab(who, floor_, pulse), 16.0, who.id, who.element)
		Act.AGAIN:
			pulse.again = maxi(pulse.again, 1 + int((floor_.level - 1) * 0.5))
			if floor_.is_master():
				for foe in targets(1, false, who.id):
					_beam(from, foe.position, who.tint, 9.0)
					_jab_all([foe], matter.jab(who, floor_, pulse), who)
					if foe.alive and not pulse.hand:
						foe.shove(14.0)
		Act.PRAISE:
			pulse.boost = maxf(pulse.boost, 1.0 + who.power * gang)
			if floor_.is_master():
				pulse["cheer"] = true
				for foe in targets(2, false, who.id):
					foe.stun(0.3)
		Act.ECHO:
			if at > 0 and floors[at - 1].data.act != Act.ECHO:
				_act(floor_, floors[at - 1].data, host, at - 1, pulse, boost * who.power * (p.mult("slop_guc")))
			# Çift Gören Halü üstündekini de uydurur (destekleri değil, çarpan patlamasın).
			if floor_.is_master() and at + 1 < floors.size() and host == floor_ and floors[at + 1].data.act not in GANG and floors[at + 1].data.act != Act.ECHO:
				if spells.charm.is_empty():
					spells.charm = TdMatter.own(who, floor_.level)
				_act(floor_, floors[at + 1].data, host, at + 1, pulse, boost * who.power * p.mult("slop_guc"))
		Act.RUSH:
			var found := targets(1, false, who.id)
			if not found.is_empty():
				if floor_.is_master():
					var fish := matter.roll("w2_kopekbaligi", 1 if found[0].position.x > CENTER else -1, power * 0.8, who.id, spells.charm, 24.0, 250.0)
					fish.move = TdMatter.Move.BOOM
				hit(found[0], power, who.id)
				_beam(from, found[0].position, who.tint, 3.0)
		Act.WALL:
			for next: int in [at - 1, at, at + 1]:
				if next >= 0 and next < floors.size():
					floors[next].hp = minf(floors[next].max_hp, floors[next].hp + floors[next].max_hp * who.power * gang)
			if floor_.is_master() and not pulse.hand:
				host.count += 1
				if host.count % 4 == 0:
					var pile := enemies_near(Vector2(CENTER, GROUND - 40.0), 130.0)
					for foe in pile:
						foe.stun(0.5)
					_jab_all(pile, matter.jab(who, floor_, pulse) * 3.4 * (0.4 + 0.6 * host.hp / host.max_hp), who)
					wave_ring(Vector2(CENTER, GROUND - 20.0), 120.0, who.tint)
					puff(from + Vector2(-50, 0), "GÜM TAK!", RetroUI.ACCENT_AMBER, 0.6)
		Act.FILTER:
			# Kalkanı prompt değil zaman takar: TdMatter.tend().
			pass
		Act.CARGO:
			host.count += 1
			if host.count % (2 if floor_.is_master() else 4) == 0 and not pulse.child:
				if floor_.is_master():
					matter.roll("w2_kamyon", matter.busy_side(), matter.jab(who, floor_, pulse), who.id, who.element)
				launch(1.0, false, at, true)
				pulses[-1].charge = pulse.charge * minf(1.0, who.power * gang)
				puff(from + Vector2(46, 0), "KARGO!", RetroUI.ACCENT_AMBER)
		Act.BOMBS:
			if floor_.is_master():
				# Halı bombardımanı: en kalabalık kanada dizi dizi.
				var side := matter.busy_side()
				var count := int(who.power) + floor_.level
				var row := enemies.filter(func(foe: TdEnemy) -> bool: return foe.alive and signf(foe.position.x - CENTER) == side)
				row.sort_custom(func(a: TdEnemy, b: TdEnemy) -> bool: return absf(a.position.x - CENTER) < absf(b.position.x - CENTER))
				for i in count if not row.is_empty() else 0:
					var spot: Vector2 = row[i % row.size()].position + Vector2(randf_range(-9, 9), 0)
					matter.drop("bomba", spot, power, 30.0, who.id, spells.charm, 0.0, 0.05 * i)
				return
			for i in int(who.power) + floor_.level:
				if enemies.is_empty():
					break
				var foe: TdEnemy = enemies.pick_random()
				if foe.alive:
					var shot := shoot(from, foe, TdShot.Look.FUSE, power, who.id)
					shot.blast = 24.0


# Desteğin kendi vuruşu, kendi elementiyle.
func _jab_all(list: Array[TdEnemy], power: float, who: TdFloorData) -> void:
	spells.charm = who.element
	for foe in list:
		hit(foe, power, who.id)
	spells.charm = ""


# Kartların kata kattığı güç: elementin ve kaynaşmışın kendi kartı yoktur, tank katını dayanıklılık kartları da besler.
func _own_mult(who: TdFloorData) -> float:
	if not who.is_fused() and who.act != Act.SPELL:
		return progress.mult("hasar_" + who.id)
	return maxf(progress.spell_mult(), matter.bulk()) if who.vein == TdFloorData.Vein.KEEPER else progress.spell_mult()


## Tepedeki Disket prompt'u cevap olarak ateşler.
func _answer(pulse: Dictionary) -> void:
	rebound.feed(pulse)
	if not pulse.hand and not pulse.child and pulse.lap == 0:
		barricade.reply(pulse.charge)
	run.peak = maxf(run.peak, pulse.charge)
	var found := targets(1 + int(progress.total("cevap_ek")))
	var from := top_point()
	# En üstte kalan element Disket'in cevabına da geçer.
	spells.charm = pulse.charm
	for foe in found:
		var shot := shoot(from, foe, TdShot.Look.ANSWER, pulse.charge * progress.mult("cevap") * (3.5 if progress.has("c_agi") and not pulse.hand and randf() < 0.2 else 1.0), "imlec" if pulse.hand else "disket")
		shot.blast = splash() if pulse.hand else progress.total("cevap_alan")
		shot.slows = 0.35 if pulse.hand and progress.has("islak") else 0.0
	spells.charm = ""
	if not pulse.hand:
		_flash_answer(pulse.charge)


func _flash_answer(charge: float) -> void:
	if quiet:
		return
	# Olay sırasında üst orta afiş ve talimatındır: sayı Disket'in yanına kayar.
	puff(top_point() + (Vector2(0, -30) if event == null else Vector2(46, -2)), TdProgress.short(charge), Color("ffe08a"), 0.7)
	_floats[-1]["size"] = clampi(10 + int(log(charge / BASE_CHARGE + 1.0) * 2.4), 10, 26)


func _team() -> float:
	var share := progress.total("ekip")
	if share <= 0.0:
		return 1.0
	var kinds := {}
	for floor_ in floors:
		kinds[floor_.data.id] = true
	return 1.0 + share * kinds.size()


## Bu diyar katın sınıfını seviyorsa hasar payı.
func favor_share(what: TdFloorData) -> float:
	if what.is_slop():
		return 0.0
	if data.favors == TdBoardData.Favor.BOTH or what.act == Act.MATTER:
		return FAVOR_BOTH
	return FAVOR if int(data.favors) == int(what.kind) else 0.0


## Kartlarla katların canını yeniden yazar.
func refresh() -> void:
	for floor_ in floors:
		var before := floor_.hp / floor_.max_hp
		floor_.max_hp = FLOOR_HP * HEAT_SCALE[mini(index, HEAT_SCALE.size() - 1)] * pow(1.6, floor_.level - 1) * progress.mult("kule_can") * floor_.data.sturdy
		floor_.hp = floor_.max_hp * before
	changed.emit()


# ---------------------------------------------------------------- dövüş

## Vurulacak sloplar: oyuncu tıklıyorsa imlecin yanındakiler, yoksa katın hedef önceliği (TdSpells.rank).
func targets(count: int, grounded := false, who := "") -> Array[TdEnemy]:
	var found: Array[TdEnemy] = []
	for foe in enemies:
		if foe.alive and not (grounded and foe.is_flying()) and absf(foe.position.x - CENTER) < 330.0:
			found.append(foe)
	if _aiming > 0.0:
		found.sort_custom(func(a: TdEnemy, b: TdEnemy) -> bool: return a.position.distance_squared_to(aim_point) < b.position.distance_squared_to(aim_point))
	else:
		# Tepeye çıkan ve uçan slop önce gelir, Disket'i onlar yakar.
		var mode := spells.aim_of(who)
		var ranks := {}
		for foe in found:
			ranks[foe] = spells.rank(foe, mode)
		found.sort_custom(func(a: TdEnemy, b: TdEnemy) -> bool: return ranks[a] < ranks[b])
	if found.size() > count:
		found.resize(count)
	return found


func enemies_near(point: Vector2, radius: float, grounded := false) -> Array[TdEnemy]:
	var found: Array[TdEnemy] = []
	for foe in enemies:
		if foe.alive and not (grounded and foe.is_flying()) and foe.position.distance_squared_to(point) <= pow(radius + foe.data.radius * 0.5, 2.0):
			found.append(foe)
	return found


func shoot(from: Vector2, target: TdEnemy, look: TdShot.Look, damage: float, source: String) -> TdShot:
	var shot := TdShot.new()
	shot.look = look
	shot.target = target
	shot.damage = damage
	shot.source = source
	shot.element = spells.charm
	shot.position = from
	shot.z_index = 30
	_world.add_child(shot)
	shots.append(shot)
	return shot


func _chain(from: Vector2, first: TdEnemy, hops: int, damage: float, source: String, fork := false) -> void:
	if fork:
		_fork(from, first, hops, damage, source)
		return
	var points: Array[Vector2] = [from]
	var visited: Array[TdEnemy] = []
	var next := first
	while next != null and visited.size() < hops:
		visited.append(next)
		points.append(next.position)
		var spot := next.position
		next = null
		var near := 96.0
		for foe in enemies:
			if foe.alive and foe not in visited and foe.position.distance_to(spot) < near:
				near = foe.position.distance_to(spot)
				next = foe
	for foe in visited:
		hit(foe, damage, source)
	if not quiet:
		var bolt := MailChainVFX.new()
		bolt.z_index = 30
		add_child(bolt)
		bolt.setup(points)
		AudioManager.play_electric_zap(visited.size() - 1)


# Herkese Cevap: maili alan iki kişiye daha yollar.
func _fork(from: Vector2, first: TdEnemy, hops: int, damage: float, source: String) -> void:
	var line: Array = [[from, first]]
	var visited: Array[TdEnemy] = [first]
	var at := 0
	while at < line.size():
		var spot: Vector2 = (line[at][1] as TdEnemy).position
		at += 1
		for i in 2:
			var next: TdEnemy = null
			var near := 170.0
			for foe in enemies:
				if foe.alive and foe not in visited and foe.position.distance_to(spot) < near:
					near = foe.position.distance_to(spot)
					next = foe
			if next == null or visited.size() >= hops * 2:
				break
			visited.append(next)
			line.append([spot, next])
	for link: Array in line:
		_beam(link[0], link[1].position, Color("ffdc47"), 2.5)
	for foe in visited:
		hit(foe, damage, source)
	if not quiet:
		AudioManager.play_electric_zap(visited.size() - 1)


# Macun kulenin dibine dökülür: yığının tam altına.
func _pour(side: int, radius: float, seconds: float, damage: float, slow: float, geyser := false) -> void:
	for spot in puddles:
		if spot.side == side and spot.left > 0.0:
			spot.left = seconds
			spot.life = maxf(spot.life, seconds)
			spot.radius = radius
			spot.damage = maxf(spot.damage, damage)
			spot.slow = slow
			spot.geyser = spot.geyser or geyser
			if not spells.charm.is_empty():
				spot.element = spells.charm
			return
	puddles.append({"side": side, "radius": radius, "left": seconds, "life": seconds, "beat": 0.0, "damage": damage, "slow": slow, "element": spells.charm, "geyser": geyser, "gush": 0.8})


func _tick_puddles(delta: float) -> void:
	for spot in puddles:
		spot.left -= delta
		spot.beat -= delta
		if spot.beat <= 0.0:
			spot.beat += 0.4
			for foe in enemies:
				if foe.alive and not foe.is_flying() and foe.side == spot.side and absf(foe.position.x - CENTER) < 26.0 + spot.radius * 2.0:
					foe.slow(spot.slow, 0.6)
					spells.touch(foe, spot.element, spot.damage * 0.4)
					hit(foe, spot.damage * 0.4, "macun", false)
			spot.gush -= 0.4
			if spot.geyser and spot.gush <= 0.0:
				spot.gush = 1.6
				# Fışkıran macun yığının tepesine ve uçana da değer.
				spells.charm = spot.element
				for foe in enemies:
					if foe.alive and foe.side == spot.side and absf(foe.position.x - CENTER) < 40.0 + spot.radius * 2.0:
						hit(foe, spot.damage * 1.8, "macun")
				spells.charm = ""
	puddles = puddles.filter(func(spot: Dictionary) -> bool: return spot.left > 0.0)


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
	if loud and foe.shield <= 0 and not spells.charm.is_empty():
		# Tepkimenin kendi vuruşları yeniden element taşımasın.
		var element := spells.charm
		spells.charm = ""
		spells.touch(foe, element, amount)
		spells.charm = element
		if not foe.alive:
			return
	if foe.shield > 0 and loud:
		foe.shield -= 1
		foe.hurt(0.0)
		puff(foe.position + Vector2(0, -14), "YANSIDI!" if foe.data.id == "ayna" else "FİLTRE", Color("ffb0e0"))
		return
	var critical := loud and randf() < 0.05 + progress.total("kritik")
	if critical:
		amount *= 2.0 * progress.mult("kritik_guc")
	if foe.data.quirk == TdEnemyData.Trait.ARMOR:
		# Asit zırhı bütünüyle, alev yarıdan çok açar.
		var plate := 0.0 if foe.corroded > 0.0 else (0.4 if foe.burning > 0.0 else 1.0)
		amount = maxf(amount * 0.35, amount - foe.max_hp * foe.data.power * plate * maxf(0.0, 1.0 - progress.total("zirh_del")))
	if foe.is_boss():
		amount *= progress.mult("boss")
		if not cards.is_empty() and not foe.errand:
			amount *= 0.4
	foe.hurt(amount)
	if foe == boss and not eaten.is_empty():
		eaten.need -= amount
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
	var scrap := foe.data.scrap * data.scrap_scale * (1.0 + 0.12 * wave)
	if foe.is_boss() and not foe.errand:
		scrap *= progress.mult("taki")
	if randf() < progress.total("sansli"):
		scrap *= 10.0
		puff(foe.position + Vector2(0, -24), "BU NE LAN!", RetroUI.ACCENT_GREEN, 1.0)
	_earn_scrap(scrap)
	_work(foe.data.scrap)
	match foe.data.quirk:
		TdEnemyData.Trait.SPLIT:
			for i in int(foe.data.power):
				add_enemy(TdProgress.enemy("kaynak"), foe.side, foe.position + Vector2(i * 9.0 - 9.0, 0))
		TdEnemyData.Trait.CARRIER:
			for i in int(foe.data.power):
				add_enemy(TdProgress.enemy("token"), foe.side, foe.position + Vector2(i * 8.0 - 20.0, 0))
	_faint(foe)
	threats.killed(foe)
	_dirty = true
	if foe == boss:
		boss = null
		_spit_floor()
		if flipped > 0.0:
			_flip_tower(0.0)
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


# Mesai çubuğu: silinen slop vinci yeniden getirir.
func _work(worth: float) -> void:
	if sandbox:
		return
	mesai += clampf(worth, 0.35, 5.0) * progress.mult("mesai")
	while mesai >= mesai_need:
		mesai -= mesai_need
		mesai_need = mesai_need * 1.16 + 3.0
		picks += 1
		puff(Vector2(140, 60), "MESAİ DOLDU: VİNÇ!", RetroUI.ACCENT_GREEN, 1.2)
		_call_crane()


# Bayılan slop kısa süre yerde yatar: üstünden geçen eline alır.
func _faint(foe: TdEnemy) -> void:
	var twin := TdProgress.floor_of(foe.data.id)
	if twin == null or sandbox or foe.errand or bodies.size() >= 3 or randf() >= 0.05 + progress.total("yakala"):
		return
	bodies.append({"data": twin, "at": foe.position, "fall": 0.0, "left": BODY_LIFE, "age": 0.0})


func _tick_bodies(delta: float) -> void:
	for body in bodies:
		body.age += delta
		body.left -= delta
		if body.at.y < GROUND:
			body.fall += 900.0 * delta
			body.at.y = minf(GROUND, body.at.y + body.fall * delta)
	bodies = bodies.filter(func(body: Dictionary) -> bool: return body.left > 0.0)
	if quiet or not hand.is_empty():
		return
	for body in bodies:
		if body.age > 0.3 and aim_point.distance_to(body.at + Vector2(0, -12)) < 20.0:
			catch_body(body)
			return


func catch_body(body: Dictionary) -> void:
	bodies.erase(body)
	hand = {"data": body.data, "level": 1}
	run.caught += 1
	puff(body.at + Vector2(0, -30), "YAKALANDI!", RetroUI.ACCENT_GREEN)
	cue("grab")
	changed.emit()


func _earn_scrap(amount: float) -> void:
	amount *= progress.mult("hurda")
	run.scrap += amount
	progress.scrap += amount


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
			var awake := floors.filter(func(floor_: TdFloor) -> bool: return floor_.asleep <= 0.0)
			awake.shuffle()
			for i in mini(2 if foe.rage else 1, awake.size()):
				awake[i].asleep = 6.0
				puff(Vector2(CENTER, GROUND - awake[i].lift - 20), "DOLANDI!", Color("f7d878"))
			cue("horn")
		"cards":
			for i in 3 if foe.rage else 2:
				if cards.size() < 6:
					cards.append({"at": _card_spot(), "look": randi_range(0, 4), "age": 0.0})
			cue("message")
		"swap":
			for i in 2 if foe.rage else 1:
				if floors.size() > 1:
					var a := randi() % floors.size()
					var b := (a + 1 + randi() % (floors.size() - 1)) % floors.size()
					swap_floors(a, b)
			foe.side = -foe.side
			foe.position.x = CENTER + foe.side * 150.0
			foe.mode = TdEnemy.Mode.WALK
			puff(Vector2(CENTER, GROUND - height() * 0.5), "SIRAYI UNUTTU!", Color("5fd0f0"), 1.2)
			cue("evade")
		"yut":
			if eaten.is_empty() and floors.size() > 2 and topple < 0.0:
				var at := randi_range(1, floors.size() - 1)
				eaten = {"data": floors[at].data, "level": floors[at].level, "at": at, "left": 9.0, "need": foe.max_hp * 0.08}
				_remove(floors[at])
				_dirty = true
				puff(foe.position + Vector2(0, -60), "KATI YUTTU! VUR, TÜKÜRSÜN!", RetroUI.ACCENT_RED, 1.8)
				cue("grab")
				changed.emit()
		"yayin":
			var fans := 0
			for guest in enemies:
				if guest != foe and guest.alive and fans < 8:
					guest.shield = maxi(guest.shield, 3)
					fans += 1
			puff(foe.position + Vector2(0, -60), "CANLI YAYIN: HERKESE FİLTRE!", Color("ffb0e0"), 1.6)
			cue("message")
		"ters":
			if flipped <= 0.0 and floors.size() > 1:
				_flip_tower(7.0)
		"cokus":
			pulses.clear()
			start_event("kesinti", 0.0)
			event.tame = true
			event.advance(0.0)
			event.left = 6.0
		"call":
			for i in 8 if foe.rage else 5:
				add_enemy(TdProgress.enemy("token"), -1 if i % 2 == 0 else 1)
			for side: int in [-1, 1]:
				add_enemy(TdProgress.enemy("kopekbaligi"), side)
			cue("horn")


# Ağızdaki kat: Boss yeterince canı yanınca ya da süre dolunca tükürür.
func _tick_tricks(delta: float) -> void:
	if not eaten.is_empty():
		eaten.left -= delta
		if eaten.left <= 0.0 or eaten.need <= 0.0:
			_spit_floor()
	if flipped > 0.0:
		flipped -= delta
		if flipped <= 0.0:
			_flip_tower(0.0)


func _spit_floor() -> void:
	if eaten.is_empty():
		return
	var back := eaten
	eaten = {}
	insert(mini(back.at, floors.size()), back.data, back.level)
	_dirty = true
	puff(Vector2(CENTER, GROUND - height() * 0.5), "TÜKÜRDÜ!", RetroUI.ACCENT_GREEN, 1.2)
	changed.emit()


func _flip_tower(seconds: float) -> void:
	flipped = seconds
	floors.reverse()
	_dirty = true
	for floor_ in floors:
		wave_ring(Vector2(CENTER, GROUND - floor_.lift - 12), 34.0, Color("5fd0f0"))
	puff(Vector2(CENTER, GROUND - height() * 0.5), "TERS DÖNDÜ!" if seconds > 0.0 else "DÜZELDİ", Color("5fd0f0"), 1.2)
	cue("evade")
	changed.emit()


func _card_spot() -> Vector2:
	for i in 20:
		var at := Vector2(randf_range(60, 580), randf_range(60, 230))
		if absf(at.x - CENTER) > 60.0 and cards.all(func(card: Dictionary) -> bool: return at.distance_to(card.at) > 60.0):
			return at
	return Vector2(randf_range(60, 230), randf_range(60, 230))


## Ana Model eski bir büyük slopu küçük boy yeniden üretir.
func summon_ghost(foe: TdEnemy, turn: int) -> void:
	var who: String = ["makarna", "karides", "vayb"][turn - 1]
	var guest := add_enemy(TdProgress.enemy(who), -foe.side)
	guest.errand = true
	guest.max_hp = foe.max_hp * 0.14
	guest.hp = guest.max_hp
	if not quiet:
		said.emit("Ana Model", "Tabii! İşte sizin için yeniden üretilmiş: %s" % Lines.BOSSES[who].name)


func close_card(point: Vector2) -> bool:
	for card in cards:
		if Rect2(card.at - CARD_SIZE * 0.5, CARD_SIZE).has_point(point):
			cards.erase(card)
			puff(card.at, "KAPATILDI", RetroUI.ACCENT_GREEN)
			cue("close")
			return true
	return false


func wake(floor_: TdFloor) -> bool:
	if floor_.asleep <= 0.0:
		return false
	floor_.asleep = 0.0
	puff(Vector2(CENTER, GROUND - floor_.lift - 24), "KURTULDUM!", RetroUI.ACCENT_GREEN)
	cue("wake")
	return true


# ---------------------------------------------------------------- yetenekler

func overclock() -> bool:
	if phase != Phase.PLAY or not progress.has("overclock") or oc_rest > 0.0:
		return false
	oc_left = OC_TIME + progress.total("oc_sure")
	oc_rest = OC_REST * (1.0 - progress.total("oc_bekle"))
	puff(Vector2(320, 130), "OVERCLOCK!", Color("ff8129"), 1.2)
	cue("rage")
	shake(4.0, 0.2)
	changed.emit()
	return true


## DEVRİL: bütün kule imlecin olduğu yana yıkılır, altında kalanı ezer, sonra yaylanıp kalkar.
func topple_tower(side := 0) -> bool:
	if phase != Phase.PLAY or not progress.has("devril") or topple_rest > 0.0 or topple >= 0.0 or floors.size() < 3:
		return false
	topple_rest = TOPPLE_REST * (1.0 - progress.total("devril_bekle"))
	fall_over(side if side != 0 else (1 if aim_point.x > CENTER else -1))
	changed.emit()
	return true


## Kule o yana yatar ve kalkar; DEVRİL'in dinlenmesine dokunmaz.
func fall_over(side: int) -> void:
	topple = 0.0
	topple_side = side
	puff(Vector2(320, 120), "KULE DEVRİLİYOOOR!", RetroUI.ACCENT_RED, 1.3)
	cue("devril")


func _topple_angle() -> float:
	var share := 0.0
	if topple < TOPPLE_FALL:
		share = pow(topple / TOPPLE_FALL, 2.2)
	elif topple < TOPPLE_FALL + TOPPLE_DOWN:
		share = 1.0 - 0.05 * absf(sin((topple - TOPPLE_FALL) * 24.0)) * (1.0 - (topple - TOPPLE_FALL) / TOPPLE_DOWN)
	else:
		share = 1.0 - ease((topple - TOPPLE_FALL - TOPPLE_DOWN) / TOPPLE_RISE, 0.35)
	return share * topple_side * PI * 0.47


func _tick_topple(delta: float) -> void:
	var before := topple
	topple += delta
	if before < TOPPLE_FALL and topple >= TOPPLE_FALL:
		var weight := 0.0
		for floor_ in floors:
			weight += floor_.force()
		var reach := height() + 44.0
		for foe: TdEnemy in enemies.duplicate():
			var away := (foe.position.x - CENTER) * topple_side
			if foe.alive and away > -10.0 and away < reach and foe.position.y > GROUND - 130.0:
				foe.stun(1.2 + progress.total("devril_sersem"))
				hit(foe, base_charge() * weight * 1.6 * progress.mult("devril_guc"), "devril")
		if event != null and event.is_live():
			event.on_topple(topple_side, reach)
		for i in 5:
			_rings.append({"at": Vector2(CENTER + topple_side * reach * (i + 1) / 5.0, GROUND - 8), "radius": 40.0, "tint": Color("ffd9a0"), "age": -0.03 * i})
		shake(9.0, 0.4)
		cue("boom")
		cue("devril_dip")
	if topple >= TOPPLE_FALL + TOPPLE_DOWN + TOPPLE_RISE:
		topple = -1.0


func max_speed() -> int:
	return 3 if progress.has("turbo") else 2


func cycle_speed() -> void:
	speed = speed % max_speed() + 1
	changed.emit()


func toggle_auto() -> void:
	auto_pick = not auto_pick
	changed.emit()


# ---------------------------------------------------------------- girdi

func _unhandled_input(event: InputEvent) -> void:
	if phase != Phase.PLAY or GameManager.guide_open:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode >= KEY_1 and event.keycode <= KEY_4:
		take_offer(event.keycode - KEY_1)
	elif event.is_action_pressed(&"start"):
		if wait_left > 0.0:
			call_early()
		else:
			rebound.fire(-1 if get_global_mouse_position().x < CENTER else 1)
	elif event.is_action_pressed(&"rage"):
		overclock()
	elif event.is_action_pressed(&"spray"):
		topple_tower()
	elif event.is_action_pressed(&"finish"):
		give_up()
	elif event is InputEventKey and event.is_action_pressed(&"attack"):
		_holding = true
		_aiming = 0.5
		send_prompt()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			var at := floor_at(get_global_mouse_position())
			if loop.cancel():
				pass
			elif hand.is_empty() and at >= 0:
				spells.cycle_floor(floors[at])
			else:
				drop_hand()
		elif event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			spells.cycle(1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)
		elif event.button_index == MOUSE_BUTTON_LEFT and _click(get_global_mouse_position()):
			return
		if event.is_action_pressed(&"attack"):
			_holding = true
			_aiming = 0.5
			send_prompt()


# true: tıklama bir şeye değdi, prompt gitmez.
func _click(point: Vector2) -> bool:
	aim_point = point
	if threats.click(point):
		run.shot_down += 1
		return true
	if close_card(point):
		return true
	if event != null and event.is_live() and event.click(point):
		return true
	if loop.click(point):
		return true
	var hook := offer_at(point)
	if hook >= 0:
		take_offer(hook)
		return true
	if not hand.is_empty() and near_tower(point):
		return place(slot_at(point))
	if barricade.place(barricade.pad(point)):
		return true
	if spells.fuse(spells.seam_at(point)):
		return true
	var at := floor_at(point)
	if at >= 0 and hand.is_empty():
		lift_floor(at)
		return true
	return false


func offer_at(point: Vector2) -> int:
	for i in offers.size():
		if Rect2(hook_point(i) - Vector2(OFFER_SIZE.x * 0.5, 0), OFFER_SIZE).has_point(point):
			return i
	return -1


# ---------------------------------------------------------------- ses ve gösteri

const CUES := {
	"hit": [70, &"play_hit", [true]], "squish": [45, &"play_roach_squish", []], "danger": [250, &"play_base_warning", []], "collect": [60, &"play_collect", []],
	"level": [0, &"play_level_up", []], "connect": [0, &"play_run_start", []], "nova": [0, &"play_rage_nova", []],
	"rage": [0, &"play_rage_start", []], "evade": [0, &"play_sniper_evade", []], "close": [0, &"play_zip_pop", []],
	"yapis": [0, &"play_kes", ["snap"]], "grab": [0, &"play_kes", ["grab"]],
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


func _beam(from: Vector2, to: Vector2, tint: Color, width: float) -> void:
	if not quiet:
		_beams.append({"from": from, "to": to, "tint": tint, "width": width, "age": 0.0})


func _steam(at: Vector2) -> void:
	if not quiet:
		puff(at + Vector2(-40, -4), "~", Color.WHITE)


func _say_later(seconds: float, line: Array) -> void:
	var from := run
	get_tree().create_timer(seconds, false).timeout.connect(func() -> void:
		if phase == Phase.PLAY and run == from:
			said.emit(line[0], line[1]))


# ---------------------------------------------------------------- çizim

func _draw_back() -> void:
	if phase == Phase.PLAY and event != null:
		event.back(_back)
	for spot in puddles:
		var fade: float = clampf(spot.left / 0.5, 0.0, 1.0)
		var x: float = CENTER + spot.side * (26.0 + spot.radius)
		_back.draw_set_transform(Vector2(x, GROUND + 1), 0.0, Vector2(1.6, 0.3))
		_back.draw_circle(Vector2.ZERO, spot.radius + 1.5, Color(RetroUI.INK_BLACK, 0.7 * fade))
		_back.draw_circle(Vector2.ZERO, spot.radius, Color("c3c9d8", 0.95 * fade))
		_back.draw_circle(Vector2(-spot.radius * 0.3, -spot.radius * 0.3), spot.radius * 0.35, Color(1, 1, 1, 0.8 * fade))
		if spot.geyser and spot.gush > 1.0:
			var up: float = sin((1.6 - spot.gush) / 0.6 * PI)
			_back.draw_set_transform(Vector2(x, GROUND))
			for i in 5:
				var foot := Vector2((i - 2) * spot.radius * 0.5, 0)
				var tall := (120.0 - absf(i - 2.0) * 34.0) * up
				_back.draw_line(foot, foot + Vector2(sin(i * 3.0 + _clock * 9.0) * 5.0, -tall), Color(RetroUI.INK_BLACK, 0.7), 11.0)
				_back.draw_line(foot, foot + Vector2(sin(i * 3.0 + _clock * 9.0) * 5.0, -tall), Color("b9e86a"), 7.0)
				_back.draw_circle(foot + Vector2(sin(i * 3.0 + _clock * 9.0) * 5.0, -tall), 6.0, Color("e6ffb0"))
	_back.draw_set_transform(Vector2.ZERO)
	if phase == Phase.HUB:
		return
	cellar.draw(_back, _clock)
	for body in bodies:
		if body.left < 2.0 and fmod(body.left, 0.3) < 0.12:
			continue
		var bob := 2.0 * sin(_clock * 6.0 + body.at.x)
		_back.draw_arc(body.at + Vector2(0, -12), 17.0 + bob, 0, TAU, 24, Color(RetroUI.ACCENT_GREEN, 0.8), 2.0)
		_back.draw_set_transform(body.at, 0.12 * sin(_clock * 3.0))
		TdFloor.stamp(_back, body.data, 1, CastArt.grid(body.data.sheet).x - 1, 0.9)
		_back.draw_set_transform(Vector2.ZERO)


# Kulenin tepesindeki Disket.
func _draw_core() -> void:
	var share := heat / heat_max
	var frame := 4 if phase == Phase.LOST else (3 if _flash > 0.0 else (2 if share > 0.6 else (1 if share > 0.25 else 0)))
	var i := floors.size()
	var at := Vector2(CENTER + sin(_clock * 1.35 + i * 0.32) * i * 0.75, GROUND - height() - 15.0)
	var spin := 0.04 * sin(_clock * 1.35) + lean
	at = _leaning(at)
	if topple >= 0.0:
		spin = _topple_angle()
		at = Vector2(CENTER, GROUND) + Vector2(0, -height() - 15.0).rotated(spin)
	if share > 0.5:
		at += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * share
	_front.draw_set_transform(at, spin)
	CastArt.stamp(_front, "w2_disket", frame, 0, CastArt.PX * (0.72 + 0.02 * sin(_clock * 3.0)), Color(1.6, 1.2, 1.2) if _flash > 0.2 else Color.WHITE)
	_front.draw_set_transform(Vector2.ZERO)
	# Isındıkça duman tüter.
	for k in int(share * 7.0):
		var y := fposmod(_clock * 22.0 + k * 11.0, 40.0)
		_front.draw_circle(at + Vector2(sin(k * 4.0 + _clock) * 14.0, -14 - y), 2.0 + y * 0.1, Color(0.9, 0.9, 0.95, 0.5 * (1.0 - y / 40.0)))


# Boss'un ağzındaki kat ve kalan süresi.
func _draw_eaten() -> void:
	if not eaten.is_empty() and boss != null:
		var mouth := boss.position + Vector2(0, -boss.half() - 6.0)
		_front.draw_set_transform(mouth, 0.25 * sin(_clock * 9.0))
		TdFloor.stamp(_front, eaten.data, eaten.level, 0, 0.9)
		_front.draw_set_transform(Vector2.ZERO)
		_front.draw_arc(mouth + Vector2(0, -10), 19.0, -PI * 0.5, -PI * 0.5 + TAU * eaten.left / 9.0, 28, RetroUI.ACCENT_RED, 3.0)



func _draw_front() -> void:
	if phase == Phase.PLAY:
		_draw_eaten()
		barricade.draw(_front, _clock)
		rebound.draw(_front)
	if phase != Phase.HUB:
		_draw_core()
	if phase == Phase.PLAY:
		loop.draw(_front, _clock)
	if phase == Phase.PLAY and event != null:
		event.front(_front)
	for beam in _beams:
		var fade: float = 1.0 - beam.age / 0.16
		_front.draw_line(beam.from, beam.to, Color(beam.tint, 0.4 * fade), beam.width * 2.2)
		_front.draw_line(beam.from, beam.to, Color((beam.tint as Color).lightened(0.6), fade), beam.width * 0.7)
	_draw_pulses()
	if phase == Phase.PLAY:
		matter.draw(_front)
		spells.draw(_front, _clock)
		threats.draw(_front)
	for ring in _rings:
		if ring.age >= 0.0:
			var t: float = ring.age / 0.3
			_front.draw_arc(ring.at, ring.radius * (0.5 + 0.5 * t), 0, TAU, 40, Color(ring.tint, 0.8 * (1.0 - t)), 3.0)
	for card in cards:
		var pop := 1.0 + 0.04 * sin(_clock * 5.0 + card.at.x)
		_front.draw_set_transform(card.at, 0.05 * sin(_clock * 2.0 + card.at.y), Vector2.ONE * pop)
		CastArt.stamp(_front, "w2_gonderi", card.look)
		_front.draw_set_transform(Vector2.ZERO)
	if phase == Phase.PLAY and not hand.is_empty():
		_draw_hand()
	var font := ThemeDB.fallback_font
	for item in _floats:
		var big: bool = item.life > 0.7
		var size: int = item.get("size", 11 if big else 8)
		var at: Vector2 = item.at - Vector2(110, 24.0 * item.age / item.life)
		at.x = clampf(at.x, -60.0, 480.0)
		var fade := clampf((item.life - item.age) / 0.25, 0.0, 1.0)
		_front.draw_string_outline(font, at, item.text, HORIZONTAL_ALIGNMENT_CENTER, 220, size, 4, Color(RetroUI.INK_BLACK, fade))
		_front.draw_string(font, at, item.text, HORIZONTAL_ALIGNMENT_CENTER, 220, size, Color(item.tint, fade))
	if phase == Phase.PLAY and oc_left > 0.0:
		_front.draw_rect(Rect2(0, 0, 640, 360), Color("ff8129", 0.07 + 0.03 * sin(_clock * 12.0)))


# Kuleyi tırmanan prompt: parlak top ve büyüyen sayı.
func _draw_pulses() -> void:
	for pulse in pulses:
		var t: float = 1.0 - clampf(pulse.wait / STEP, 0.0, 1.0)
		var at := int(pulse.at)
		var low := (floors[at].lift + floors[at].tall * 0.5) if at >= 0 and at < floors.size() else 0.0
		var next := at + 1
		var high := (floors[next].lift + floors[next].tall * 0.5) if next < floors.size() else height() + 14.0
		var spot := _leaning(Vector2(CENTER, GROUND - lerpf(low, high, t)))
		var size := 3.0 if pulse.hand else clampf(4.0 + log(pulse.charge / BASE_CHARGE + 1.0) * 1.2, 4.0, 13.0)
		var tint := Color("6fe6ff") if pulse.hand else Color("ffb53a")
		_front.draw_rect(Rect2(spot.x - 27.0, spot.y - 1.5, 54.0, 3.0), Color(tint, 0.55))
		_front.draw_circle(spot, size + 4.0, Color(tint, 0.3))
		_front.draw_circle(spot, size + 1.5, RetroUI.INK_BLACK)
		_front.draw_circle(spot, size, tint)
		_front.draw_circle(spot - Vector2(size, size) * 0.3, size * 0.4, Color.WHITE)
		if not pulse.hand and speed < 3:
			var text := TdProgress.short(pulse.charge)
			_front.draw_string_outline(RetroUI.TITLE_FONT, spot + Vector2(32, 4), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 5, RetroUI.INK_BLACK)
			_front.draw_string(RetroUI.TITLE_FONT, spot + Vector2(32, 4), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, tint)


func _draw_hand() -> void:
	var item: TdFloorData = hand.data
	var over := near_tower(aim_point)
	var pad := barricade.pad(aim_point)
	var spot := TdBarricade.spot(pad) - Vector2(0, 4) if pad != 0 else aim_point + Vector2(0, 14)
	if over:
		var at := slot_at(aim_point)
		var twin := partner(at, item.id, hand.level)
		var lift := floors[at].lift if at < floors.size() else height()
		var note := "BURAYA YAPIŞTIR"
		var tint := RetroUI.ACCENT_GREEN
		if twin >= 0:
			note = "EVRİM: %s" % item.title_at(int(hand.level) + 1) if not item.evo_titles.is_empty() and int(hand.level) < 3 else "BİRLEŞİR: Sv.%d" % (int(hand.level) + 1)
			tint = RetroUI.ACCENT_AMBER
			lift = floors[twin].lift + floors[twin].tall * 0.4
		elif floors.size() >= roof():
			note = "KULE DOLU: YERİNE GEÇER"
			tint = RetroUI.ACCENT_RED
			lift = floors[mini(at, floors.size() - 1)].lift
		elif combo_if(at, item.id) != null:
			var pair := combo_if(at, item.id)
			note = "DENK: %s" % (pair.title if "%s+%s" % [pair.below, pair.above] in progress.combos else "???")
			tint = RetroUI.ACCENT_AMBER
		spot = Vector2(CENTER, GROUND - lift)
		_front.draw_line(spot + Vector2(-46, 0), spot + Vector2(46, 0), RetroUI.INK_BLACK, 5.0)
		_front.draw_line(spot + Vector2(-45, 0), spot + Vector2(45, 0), tint, 3.0)
		var gain := TdChain.preview(self, at)
		note += "   güç %s" % gain
		_front.draw_string_outline(RetroUI.TITLE_FONT, spot + Vector2(54, 4), note, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 5, RetroUI.INK_BLACK)
		_front.draw_string(RetroUI.TITLE_FONT, spot + Vector2(54, 4), note, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, tint)
	_front.draw_set_transform(spot, 0.08 * sin(_clock * 6.0))
	TdFloor.stamp(_front, item, hand.level, 0, 0.53 if pad != 0 else 1.0, Color(1, 1, 1, 0.75 if over else 1.0))
	TdFloor.stars(_front, hand.level, Vector2(0, 7))
	_front.draw_set_transform(Vector2.ZERO)
