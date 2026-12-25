class_name BossCevdet
extends Node2D
## Sinerji CEO'su Cevdet Bey'in üç numarası ve veda oylaması. Boss'un üstünde ayrı düğümdür; saatini BossCockroach işletir.
## 1. faz KOVMA: üç kartın etkisi durur, koliyle kapıya yürürler; sarı şeritte yakalanan tazminatla (iki kat) döner.
## 2. faz TOPLANTI: mikrofon kırmızıyken vurmak can yakar; yanlış ekran paylaşımındaki dosyaya vurmak onu sersemletir.
## 3. faz EVRAK: Bugra'nın sözleşmesi Nurten'in damgasının altına taşınırsa ikisi birden yanar.
## Kartlar GameManager.laid_off / severance ile yalnız savaş boyunca değişir, kayda yazılmaz.

enum Mode { NONE, FIRE, CALL, VOTE }

const Icons := preload("res://scripts/upgrade_icons.gd")
## Etkisi durup dönebilen kartlar. Can, depo, sayı ve kilit açan etkiler bilerek yok.
const FIREABLE := ["dmg_flat", "dmg_pct", "crit_chance", "crit_damage", "attack_speed", "hit_area", "bot_all", "bot_damage", "bot_speed", "guard_dmg", "guard_speed", "intern_dmg", "intern_speed", "boss_dmg", "double_hit", "melez_dmg"]
const PRIZE := 0.10
## Kolay ayarlarda uyarılar uzar (BOSS ZORLUĞU).
const EASE := [1.0, 1.35, 1.7]

const STAMP := 1.5
const WALK := 5.0
const GAP := 0.9
const START := 92.0
const DOOR := 590.0
const STRIP := 500.0
const LANES := [138.0, 198.0, 258.0]
const CATCH := 24.0
const SEVERANCE := 10.0
const BOX_HURT := 0.015
## Bir savaşta aynı anda en çok bu kadar kart işsiz kalır.
const MOST_FIRED := 4

const KNOCK := 1.2
const TALK := 12.0
const GRID := Rect2(8, 44, 624, 288)
const MUTED := 2.2
const LIVE := 1.6
const SHIVER := 0.7
const SHARE := 2.5
const FILE := Vector2(156, 62)
const RED_HURT := 0.04

const PAPERS := 9.5
const PAPER_WARN := 1.2
const PAPER_LIFE := 8.0
const PAPER := Vector2(104, 76)
const SEAL_AT := 2.4
const SEAL_WARN := 1.2
const FORM := 3.0
const STILL := 45.0
const PAPER_HURT := 0.08
const DODGES := 4
const VOTES := 2.6

var boss: BossCockroach
var mode := Mode.NONE
var age := 0.0
## Robot ve ekran testi okur.
var tried := 0
var solved := 0
var walkers: Array[Dictionary] = []
var file := Rect2()
var paper := Rect2()
var carried := false
var votes := 0
var _golden := 0
var _share_at := 0.0
var _shared := 0.0
var _seat := Vector2(320, 92)
var _scold := 0.0
var _boxes: Array[Dictionary] = []
var _papers := -1.0
var _sealed := false
var _form := 0.0
var _still := 0.0
var _button := Vector2.ZERO
var _dodged := 0
var _hand := Vector2(320, 180)
## Ekran testi: doluysa gerçek imlecin yerine geçer.
var scripted_hand := Vector2.INF
var _last_hand := Vector2(320, 180)
var _speed := 0.0
var _yell := 0.0
var _clock := 0.0


func setup(source: BossCockroach) -> void:
	boss = source
	z_index = 7
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _exit_tree() -> void:
	GameManager.restore_cards()


## Numara sürüyor: Boss başka hamle yapmaz, öfke kapısı bekler.
func busy() -> bool:
	return mode == Mode.FIRE or mode == Mode.CALL


func voting() -> bool:
	return mode == Mode.VOTE


func state() -> String:
	match mode:
		Mode.FIRE:
			return "KARTLARIN KOVULUYOR: SARIDA YAKALA!"
		Mode.CALL:
			return "MIKROFON ACIK: VURMA!" if red() else "TOPLANTI: YESILDE VUR"
	return ""


## Boss'un numara sürerken duracağı yer.
func seat() -> Vector2:
	return _seat


func _warn(seconds: float) -> float:
	return seconds * float(EASE[GameManager.boss_ease])


func _grace() -> float:
	return 0.5 if GameManager.parry_unlocked else 0.0


# ---------------------------------------------------------------- 1. faz: kovma

## false: kovulacak kart yok, Boss eski duvarlarını kullanır.
func fire() -> bool:
	var pool: Array[UpgradeData] = GameManager.fireable(FIREABLE)
	var count := mini(mini(3, pool.size()), MOST_FIRED - GameManager.laid_off.size())
	if count <= 0:
		return false
	pool.shuffle()
	_begin(Mode.FIRE)
	_golden = 0
	walkers.clear()
	for i in count:
		walkers.append({"id": pool[i].id, "title": pool[i].title, "icon": Icons.texture(pool[i].id), "at": Vector2(START, LANES[i]), "wait": _warn(STAMP) + GAP * i, "gone": false, "hit": false})
	_seat = Vector2(320, 92)
	return true


func _begin(what: Mode) -> void:
	mode = what
	age = 0.0
	tried += 1


func _tick_fire(delta: float) -> void:
	var before := _last_hand
	for walker in walkers:
		if walker.gone:
			continue
		if not walker.hit and age >= _warn(STAMP) * 0.7:
			walker.hit = true
			AudioManager.play_end_task_slam()
			GameManager.request_screen_shake.emit(3.0, 0.1)
			GameManager.lay_off(walker.id)
			if walker == walkers[0]:
				boss._popup("KARTLARINIZLA YOLLARIMIZI AYIRIYORUZ. YOL DA ONLARIN DEGIL.")
		walker.wait -= delta
		if walker.wait > 0.0:
			continue
		var from: float = walker.at.x
		walker.at.x += (DOOR - START) / WALK * delta
		if from < STRIP and walker.at.x >= STRIP and walker == walkers[-1]:
			boss._popup("BUNU KISISEL ALGILAMA. KISI BASI ALGILA.")
		if walker.at.distance_to(Geometry2D.get_closest_point_to_segment(walker.at, before, _hand)) <= CATCH:
			_catch(walker)
		elif walker.at.x >= DOOR:
			walker.gone = true
			AudioManager.play_end_task_slam()
			BossCockroach.Art.burst(get_parent(), walker.at, RetroUI.ACCENT_RED, true)
	if walkers.all(func(walker: Dictionary) -> bool: return walker.gone) and _boxes.is_empty():
		_close()


func strip() -> float:
	return STRIP - (40.0 if GameManager.parry_unlocked else 0.0)


func _catch(walker: Dictionary) -> void:
	walker.gone = true
	GameManager.rehire(walker.id)
	# Şeridin başında bekleyen el kartı kenarından yakalar; o da sarı sayılır.
	if walker.at.x < strip() - CATCH:
		AudioManager.play_kes("grab")
		BossCockroach.Art.burst(get_parent(), walker.at, RetroUI.ACCENT_GREEN, false, 8)
		return
	_golden += 1
	GameManager.pay_severance(walker.id, SEVERANCE)
	AudioManager.play_kes("original")
	BossCockroach.Art.burst(get_parent(), walker.at, Color.GOLD, true)
	boss._popup("TAZMINAT! %s 10 SN IKI KAT" % walker.title.to_upper())
	_boxes.append({"from": walker.at, "age": 0.0, "last": _golden == walkers.size()})


func _tick_boxes(delta: float) -> void:
	for box in _boxes.duplicate():
		box.age += delta
		if box.age < 0.45:
			continue
		_boxes.erase(box)
		BossCockroach.Art.burst(get_parent(), boss.position, RetroUI.CARDBOARD, true)
		if box.last:
			_win("HEPSI TAZMINATLI! SIRKET BATTI", 2.5)
			return
		boss.take_damage(boss.max_hp * BOX_HURT, false, false, true, true)


# ---------------------------------------------------------------- 2. faz: toplantı

func call_meeting() -> void:
	_begin(Mode.CALL)
	file = Rect2()
	_shared = 0.0
	_share_at = _warn(KNOCK) + randf_range(3.5, 5.0)
	_scold = 0.0
	_seat = _cell(1)
	boss._popup("BIR DAKIKANIZI ALACAGIM. KIRK DAKIKADIR ALIYORUM.")


func _cell(index: int) -> Vector2:
	var size := GRID.size / 3.0
	return GRID.position + Vector2((index % 3 + 0.5) * size.x, (floori(index / 3.0) + 0.5) * size.y)


func _beat() -> float:
	return fmod(age - _warn(KNOCK), MUTED + LIVE)


func red() -> bool:
	return mode == Mode.CALL and age >= _warn(KNOCK) and _beat() >= MUTED


## Işık kırmızıya dönmeden önce titrer.
func shivers() -> bool:
	return mode == Mode.CALL and age >= _warn(KNOCK) and _beat() >= MUTED - SHIVER and not red()


func _tick_call(delta: float) -> void:
	_scold = maxf(0.0, _scold - delta)
	var talk := age - _warn(KNOCK)
	if talk < 0.0:
		return
	if int(talk / 3.0) != int((talk - delta) / 3.0):
		_seat = _cell([0, 1, 2].pick_random())
	if file.has_area():
		_shared -= delta
		if _shared <= 0.0:
			file = Rect2()
	elif age >= _share_at and talk < TALK - 1.0:
		_share_at = _share_at + 4.6 if _share_at < _warn(KNOCK) + 5.1 else INF
		_shared = SHARE + _grace()
		file = Rect2(_cell([3, 4, 5].pick_random()) - FILE * 0.5, FILE)
		AudioManager.play_kes("new")
		boss._popup("EKRANIMI GORUYOR MUSUNUZ? GORMEYIN!")
	if talk >= TALK:
		_close()


# ---------------------------------------------------------------- 3. faz: evrak

func _guard(which: int) -> Node2D:
	var guards: Array = boss._guards
	return guards[which] if which < guards.size() and is_instance_valid(guards[which]) and guards[which].hp > 0.0 else null


func _tick_papers(delta: float) -> void:
	_form = maxf(0.0, _form - delta)
	_still = _still + delta if _speed < STILL else 0.0
	var clerk := _guard(0)
	var lawyer := _guard(1)
	if clerk == null and lawyer == null:
		_drop_papers()
		return
	if GameManager.boss_cinematic:
		return
	var before := _papers
	_papers = 0.0 if before < 0.0 else before + delta
	if _papers >= PAPERS + _warn(PAPER_WARN):
		_papers = 0.0
		_sealed = false
		tried += 1
	if lawyer != null and before < 0.1 and _papers >= 0.1:
		paper = Rect2((Vector2(320, 210) - PAPER * 0.5 + Vector2(randf_range(-150, 150), 0)).round(), PAPER)
		carried = false
		_dodged = 0
		_button = Vector2(PAPER.x * 0.5, PAPER.y - 14)
		AudioManager.play_kes("new")
		boss._popup("AVUKAT BUGRA SOZLESME ACTI: DAMGANIN ALTINA TASI!")
	if lawyer == null:
		_shred()
	if paper.has_area():
		if carried:
			paper.position = (_hand - Vector2(PAPER.x * 0.5, 8)).clamp(Vector2(4, 60), Vector2(636, 332) - PAPER)
		elif _dodged < DODGES and _hand.distance_to(paper.position + _button) < 22.0 and paper_ready():
			_dodged += 1
			_button = Vector2(randf_range(26, PAPER.x - 26), randf_range(40, PAPER.y - 12))
			AudioManager.play_sniper_evade()
		if _papers >= _warn(PAPER_WARN) + PAPER_LIFE:
			_shred()
			boss._popup("OKUMADIN, KABUL ETTIN: CAYMA BEDELI!")
			GameManager.screen_bitten.emit()
			GameManager.take_player_damage(GameManager.max_hp * PAPER_HURT)
			return
	if clerk != null and not _sealed and _papers >= SEAL_AT + _warn(SEAL_WARN):
		_sealed = true
		_seal()


func paper_ready() -> bool:
	return paper.has_area() and _papers >= _warn(PAPER_WARN)


## 0-1: damga inmek üzere, imleci izler. Damga yoksa -1.
func seal_warning() -> float:
	if _papers < SEAL_AT or _sealed or _guard(0) == null:
		return -1.0
	return clampf((_papers - SEAL_AT) / _warn(SEAL_WARN), 0.0, 1.0)


## Form doldurma: vuruş yalnız imleç dururken geçer.
func form_blocks() -> bool:
	return _form > 0.0 and _still < 0.12


func _seal() -> void:
	AudioManager.play_end_task_slam()
	GameManager.request_screen_shake.emit(8.0, 0.2)
	if not (carried and paper_ready()):
		_form = FORM
		boss._popup("NURTEN DAMGALADI! FORM DOLDUR: IMLEC DURURKEN VUR")
		return
	solved += 1
	_shred()
	_yell = 1.2
	boss._popup("KENDI KENDILERINI ISTEN CIKARDILAR!")
	for which in 2:
		var guard := _guard(which)
		if guard != null:
			BossCockroach.Art.burst(get_parent(), guard.position, Color.GOLD, true)
			guard.take_damage(guard.max_hp * 0.7, false, false, true)


func _shred() -> void:
	if paper.has_area():
		BossCockroach.Art.burst(get_parent(), paper.get_center(), RetroUI.PANEL_BEIGE, true)
	paper = Rect2()
	carried = false


func _drop_papers() -> void:
	_papers = -1.0
	_sealed = false
	_form = 0.0
	paper = Rect2()
	carried = false


# ---------------------------------------------------------------- ortak

func tick(delta: float) -> void:
	_clock += delta
	_last_hand = _hand
	_hand = scripted_hand if scripted_hand.is_finite() else boss.get_global_mouse_position()
	_speed = lerpf(_speed, _last_hand.distance_to(_hand) / maxf(delta, 0.001), minf(1.0, delta * 20.0))
	_yell = maxf(0.0, _yell - delta)
	GameManager.tick_severance(delta)
	queue_redraw()
	if mode == Mode.VOTE:
		age += delta
		if age >= VOTES:
			mode = Mode.NONE
		return
	if boss.shielded():
		_tick_papers(delta)
	elif _papers >= 0.0:
		_drop_papers()
	_tick_boxes(delta)
	if not busy():
		return
	age += delta
	if mode == Mode.FIRE:
		_tick_fire(delta)
	else:
		_tick_call(delta)


func _win(words: String, seconds: float) -> void:
	solved += 1
	_yell = 1.2
	_boxes.clear()
	_close()
	boss._popup(words)
	boss.take_damage(boss.max_hp * PRIZE, false, false, true, true)
	if boss.hp > 0.0 and boss._show <= 0.0:
		boss._stagger(seconds)


func _close() -> void:
	mode = Mode.NONE
	file = Rect2()
	walkers.clear()


## Numara yarıda kesildi: yoldaki kartlar geri döner, kapıdan çıkan çıkmıştır.
func stop() -> void:
	if mode == Mode.VOTE:
		return
	for walker in walkers:
		if not walker.gone:
			GameManager.rehire(walker.id)
	_boxes.clear()
	_close()


func vote() -> void:
	_drop_papers()
	stop()
	mode = Mode.VOTE
	age = 0.0
	votes = 0
	boss._popup("ISTIFAMI KABUL... ETMEYIN... REDDEDIN...")


## Oyuncunun vuruşu önce buraya sorulur. true: vuruş burada harcandı.
func strike(point: Vector2) -> bool:
	if mode == Mode.VOTE:
		if GameManager.consume_player_attack():
			votes += 1
			AudioManager.play_kes("snap", 0.9 + 0.05 * votes)
		return true
	if mode == Mode.CALL:
		if file.has_area() and file.grow(4).has_point(point):
			if GameManager.consume_player_attack():
				_win("DOKUZ KUTU BIRDEN: ZAM YOK MUYDU HANI?!", 3.0)
			return true
		if red():
			if GameManager.consume_player_attack() and _scold <= 0.0:
				_scold = 0.6
				_yell = 0.5
				boss._popup("MIKROFONUN ACIK. NEFESIN TOPLANTIYA KATILDI.")
				AudioManager.play_boss_cry()
				GameManager.screen_bitten.emit()
				GameManager.take_player_damage(GameManager.max_hp * RED_HURT)
			return true
	if paper_ready() and not carried and paper.has_point(point):
		if not GameManager.consume_player_attack():
			return true
		if point.distance_to(paper.position + _button) < 16.0:
			_shred()
			boss._popup("OKUDUM DEDIN. KIMSE INANMADI.")
		else:
			carried = true
			AudioManager.play_kes("grab")
		return true
	if form_blocks():
		if GameManager.consume_player_attack():
			AudioManager.play_electric_zap()
		return true
	return false


# ---------------------------------------------------------------- çizim

func _draw() -> void:
	if mode == Mode.CALL:
		_draw_call()
	elif mode == Mode.FIRE:
		_draw_fire()
	for box in _boxes:
		var t: float = box.age / 0.45
		_box((box.from as Vector2).lerp(boss.position, t) + Vector2.UP * sin(PI * t) * 50.0, 1.4)
	_draw_missing()
	_draw_papers()
	if mode == Mode.VOTE:
		_draw_vote()


func _write(at: Vector2, text: String, size: int, tint: Color, width := 200.0) -> void:
	at -= Vector2(width * 0.5, 0)
	draw_string_outline(RetroUI.TITLE_FONT, at, text, HORIZONTAL_ALIGNMENT_CENTER, width, size, 5, RetroUI.INK_BLACK)
	draw_string(RetroUI.TITLE_FONT, at, text, HORIZONTAL_ALIGNMENT_CENTER, width, size, tint)


func _panel(area: Rect2, tint: Color) -> void:
	draw_rect(area.grow(2), RetroUI.INK_BLACK)
	draw_rect(area, tint)


func _box(at: Vector2, zoom := 1.0) -> void:
	var size := Vector2(20, 13) * zoom
	_panel(Rect2(at - size * 0.5, size), RetroUI.CARDBOARD)
	draw_rect(Rect2(at - Vector2(2 * zoom, size.y * 0.5), Vector2(4 * zoom, size.y)), RetroUI.ACCENT_AMBER)


func _draw_fire() -> void:
	var left := strip()
	draw_rect(Rect2(left, 104, DOOR - 22 - left, 184), Color(RetroUI.ACCENT_AMBER, 0.24 + 0.1 * sin(_clock * 8.0)))
	for i in 9:
		draw_line(Vector2(left, 108 + i * 21), Vector2(left + 10, 118 + i * 21), RetroUI.INK_BLACK, 4.0)
	_write(Vector2((left + DOOR - 22) * 0.5, 100), "TAZMINAT", 9, RetroUI.ACCENT_AMBER)
	_panel(Rect2(DOOR - 18, 104, 44, 184), RetroUI.WOOD)
	draw_rect(Rect2(DOOR - 12, 110, 32, 172), Color("4a3022"))
	draw_circle(Vector2(DOOR - 6, 198), 4, RetroUI.ACCENT_AMBER)
	_write(Vector2(DOOR + 4, 100), "CIKIS", 10, Color.WHITE, 60)
	for walker in walkers:
		if walker.gone:
			continue
		var moving: bool = walker.wait <= 0.0
		var at: Vector2 = walker.at + Vector2(0, -absf(sin(_clock * 9.0)) * 4.0 if moving else 0.0)
		var ripe: bool = walker.at.x >= left
		if moving:
			for side: int in [-1, 1]:
				draw_line(at + Vector2(side * 6, 14), at + Vector2(side * 6 + 5 * sin(_clock * 12.0 + side), 23), RetroUI.INK_BLACK, 4.0)
		_panel(Rect2(at - Vector2(15, 15), Vector2(30, 30)), Color.GOLD if ripe else RetroUI.STICKER)
		draw_texture_rect(walker.icon, Rect2(at - Vector2(12, 12), Vector2(24, 24)), false)
		if moving:
			_box(at + Vector2(12, 11))
		_write(at + Vector2(0, -20), walker.title, 9, Color.GOLD if ripe else Color.WHITE)
		# Damga: önce büyük ve soluk, sonra küt.
		var fall := clampf(age / (_warn(STAMP) * 0.7), 0.0, 1.0)
		if age < _warn(STAMP) + 0.8:
			draw_set_transform(at, -0.25, Vector2.ONE * lerpf(3.2, 1.0, fall * fall))
			draw_rect(Rect2(-29, -8, 58, 16), Color(RetroUI.ACCENT_RED, 0.25 + 0.75 * fall), false, 3.0)
			_write(Vector2(0, 5), "KOVULDU", 11, Color(RetroUI.ACCENT_RED, 0.25 + 0.75 * fall))
			draw_set_transform(Vector2.ZERO)


# Kapıdan çıkan kartın yerinde koli bandı izi kalır: hata değil, Cevdet.
func _draw_missing() -> void:
	var row := 0
	for id: String in GameManager.laid_off:
		if walkers.any(func(walker: Dictionary) -> bool: return walker.id == id and not walker.gone):
			continue
		var at := Vector2(14, 128 + row * 26)
		draw_texture_rect(Icons.texture(id), Rect2(at - Vector2(9, 9), Vector2(18, 18)), false, Color(0.45, 0.45, 0.5, 0.9))
		draw_line(at + Vector2(-11, 8), at + Vector2(11, -8), RetroUI.CARDBOARD, 5.0)
		row += 1
	for id: String in GameManager.severance:
		var at := Vector2(14, 128 + row * 26)
		draw_texture_rect(Icons.texture(id), Rect2(at - Vector2(9, 9), Vector2(18, 18)), false)
		_write(at + Vector2(24, 5), "x2  %d" % ceili(GameManager.severance[id]), 9, Color.GOLD, 60)
		row += 1


func _draw_call() -> void:
	var size := GRID.size / 3.0
	var open := clampf(age / _warn(KNOCK), 0.0, 1.0)
	var hot := red()
	for i in 9:
		var area := Rect2(GRID.position + Vector2(i % 3, floori(i / 3.0)) * size, size).grow(-3)
		var mine := i == 8
		var tint := RetroUI.ACCENT_RED if hot or _yell > 0.0 else (RetroUI.ACCENT_GREEN if mine else RetroUI.BEVEL_COOL)
		draw_rect(area, Color(RetroUI.HEADER_DARK, 0.28 * open))
		draw_rect(area, RetroUI.INK_BLACK, false, 5.0)
		draw_rect(area, Color(tint, open), false, 2.0)
		if mine:
			continue
		var face := area.end - Vector2(24, 22)
		if _yell > 0.0 or hot:
			face += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (2.5 if _yell > 0.0 else 0.7)
		CastArt.stamp(self, "guardian", 2 if _yell > 0.0 else 0, (i * 3 + 1) % 10, 0.42, Color(1, 1, 1, open), face)
		if _yell > 0.0:
			_write(face + Vector2(-34, 0), "HAYIR!" if boss.stun <= 0.0 else "ZAM!", 11, RetroUI.ACCENT_RED, 80)
	var mine_at := _cell(8)
	var lit := hot or (shivers() and fmod(_clock, 0.16) < 0.08)
	_mic(mine_at + Vector2(-72, 0) + (Vector2(randf_range(-2, 2), 0) if shivers() else Vector2.ZERO), 1.5, lit)
	_write(mine_at + Vector2(16, -6), "SEN", 12, Color.WHITE, 130)
	_write(mine_at + Vector2(16, 12), "BENI DUYUYOR MUSUNUZ?" if open < 1.0 else ("MIKROFON ACIK: VURMA" if hot else ("ACILIYOR..." if shivers() else "SESSIZDE: VUR")), 9, RetroUI.ACCENT_RED if lit else RetroUI.ACCENT_GREEN, 140)
	# İmlecin yanındaki ikinci ışık: göz Boss'tan ayrılmadan okunur.
	_mic(_hand + Vector2(24, -22), 0.8, lit)
	if file.has_area():
		_panel(file, RetroUI.PANEL_BEIGE)
		draw_rect(Rect2(file.position, Vector2(file.size.x, 14)), RetroUI.PEN_GREEN)
		draw_rect(file.grow(5), Color(Color.GOLD, 0.5 + 0.5 * sin(_clock * 14.0)), false, 3.0)
		_write(file.position + Vector2(file.size.x * 0.5, 11), "CEVDET EKRAN PAYLASIYOR", 8, Color.WHITE, file.size.x)
		_write(file.get_center() + Vector2(0, 11), "zam_yok_GIZLI.xlsx", 11, Color.WHITE, file.size.x)
		_write(file.position + Vector2(file.size.x * 0.5, file.size.y - 5), "VUR!", 10, Color.GOLD, file.size.x)


func _mic(at: Vector2, zoom: float, hot: bool) -> void:
	draw_circle(at, 13 * zoom, RetroUI.INK_BLACK)
	draw_circle(at, 11 * zoom, RetroUI.ACCENT_RED if hot else RetroUI.ACCENT_GREEN)
	draw_rect(Rect2(at - Vector2(3, 7) * zoom, Vector2(6, 9) * zoom), Color.WHITE)
	draw_rect(Rect2(at + Vector2(-1, 3) * zoom, Vector2(2, 5) * zoom), Color.WHITE)
	# Yalnız renge güvenme: sessizde çizgi var, açıkta ses dalgası.
	if hot:
		for side: float in [0.0, PI]:
			draw_arc(at, 16 * zoom, side - 0.6, side + 0.6, 8, RetroUI.ACCENT_RED, 2.5)
	else:
		draw_line(at + Vector2(-8, 8) * zoom, at + Vector2(8, -8) * zoom, RetroUI.INK_BLACK, 3.0 * zoom)


func _draw_papers() -> void:
	if paper.has_area():
		var ready := paper_ready()
		var fade := 1.0 if ready else 0.35 + 0.3 * absf(sin(_clock * 12.0))
		draw_rect(paper.grow(2), Color(RetroUI.INK_BLACK, fade))
		draw_rect(paper, Color(RetroUI.STICKER, fade))
		_write(paper.position + Vector2(PAPER.x * 0.5, 13), "SOZLESME", 10, Color(RetroUI.ACCENT_AMBER, fade), PAPER.x)
		for i in 4:
			draw_rect(Rect2(paper.position + Vector2(8, 20 + i * 7), Vector2(88 - (i * 23) % 31, 2)), Color(RetroUI.PENCIL, fade))
		if ready:
			var key := Rect2(paper.position + _button - Vector2(23, 8), Vector2(46, 16))
			_panel(key, RetroUI.ACCENT_GREEN)
			_write(key.get_center() + Vector2(0, 4), "OKUDUM", 9, Color.WHITE, 60)
			var left := clampf(1.0 - (_papers - _warn(PAPER_WARN)) / PAPER_LIFE, 0.0, 1.0)
			draw_rect(Rect2(paper.position + Vector2(0, PAPER.y + 4), Vector2(PAPER.x * left, 4)), RetroUI.ACCENT_RED)
			_write(paper.position + Vector2(PAPER.x * 0.5, -6), "DAMGAYI BEKLE!" if carried else "VUR: YAPISIR", 9, Color.WHITE)
	var warn := seal_warning()
	if warn >= 0.0:
		var at := _hand + Vector2(0, lerpf(-120.0, -26.0, warn * warn))
		draw_circle(_hand, 34.0 * warn, Color(RetroUI.ACCENT_RED, 0.3))
		_panel(Rect2(at + Vector2(-7, -34), Vector2(14, 24)), RetroUI.WOOD)
		_panel(Rect2(at + Vector2(-24, -10), Vector2(48, 12)), RetroUI.ACCENT_RED)
		_write(at + Vector2(0, -40), "NURTEN", 9, Color.WHITE)
	if _form > 0.0:
		var ok := not form_blocks()
		draw_arc(_hand, 30, -PI * 0.5, -PI * 0.5 + TAU * _form / FORM, 24, RetroUI.INK_BLACK, 7.0)
		draw_arc(_hand, 30, -PI * 0.5, -PI * 0.5 + TAU * _form / FORM, 24, RetroUI.ACCENT_GREEN if ok else RetroUI.ACCENT_RED, 4.0)
		_write(_hand + Vector2(0, 48), "DURUYORSUN: VUR" if ok else "KIPIRDAMA", 10, RetroUI.ACCENT_GREEN if ok else RetroUI.ACCENT_RED)


func _draw_vote() -> void:
	var area := Rect2(190, 214, 260, 96)
	var done := clampf(age / (VOTES - 0.7), 0.0, 1.0)
	_panel(area, RetroUI.PANEL_BEIGE)
	draw_rect(Rect2(area.position, Vector2(area.size.x, 18)), RetroUI.PEN_BLUE)
	_write(area.position + Vector2(130, 14), "ANKET: CEVDET KALSIN MI?", 11, Color.WHITE, 260)
	for i in 2:
		var share := (0.98 if i == 0 else 0.02) * done
		var line := area.position + Vector2(12, 26 + i * 24)
		_panel(Rect2(line, Vector2(236, 16)), RetroUI.PANEL_BIOS)
		draw_rect(Rect2(line, Vector2(236 * share, 16)), RetroUI.ACCENT_RED if i == 0 else RetroUI.ACCENT_GREEN)
		_write(line + Vector2(118, 13), "%s  %%%d" % ["HAYIR" if i == 0 else "CEVDET", roundi(share * 100.0)], 11, Color.WHITE, 236)
	_write(area.position + Vector2(130, 88), "VUR, OY VER!   SENIN OYUN: %d" % votes, 10, RetroUI.ACCENT_AMBER, 260)
