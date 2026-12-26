extends "res://scripts/td/td_halis_talk.gd"
## HALİS'İN KODLADIĞI OYUN: ilk turda sloplar basar, Halis ortaya çıkıp bariyerini açar ve kendi yazdığı dünyada oyunu tek tek öğretir.
## Kule, vinç, evrim, kaynaşma, barikat ve İADE gerçeğin kendisidir (TdGame); yalnız kayıt geçicidir ve kule yıkılmaz (TdGame.sandbox).
## Basamaklar ve laflar td_lines.gd'deki LESSON'dadır; bir basamağın bittiğini _done(), okun yerini _guide() bilir.
## Son basamaktan sonra bariyer dağılır, asıl tur baştan başlar. Defterdeki SİNEMA'dan yeniden oynanır (replay).

const Dome := preload("res://scripts/td/td_dome.gd")
enum Stage { OFF, RUSH, TALK, DO, CHEER, BREAK }
## Baskın sahnesi: Halis'in düştüğü, bariyerin açıldığı ve konuşmanın başladığı saniye.
const DROP := 1.7
const OPENS := 2.2
const STARTS := 3.3
const CHEER_TIME := 2.1
const BREAK_TIME := 1.3
const TASK_BOX := Rect2(398, 26, 236, 66)
## Tepkime görülmezse bu kadar sonra yine de geçilir.
const LONGEST_REACT := 7.0
## Basamağa göre gelen slopların canı: kule güçlendikçe artar.
const TOUGH := {"sira": 1.0, "el": 1.6, "evrim": 1.4, "evrim2": 2.6, "denk": 4.0, "element": 9.0, "kaynas": 7.0, "barikat": 8.0, "son": 7.0}
const CROWD := 5
const FINAL_WAVE := 14
## Son provada kalanlar bu kadar sonra kendiliğinden erir.
const FINAL_TIME := 38.0

var muted := false
var _stage := Stage.OFF
var _dome: Dome
var _real: TdProgress
var _again := false
var _ending := false
var _leaving := false
var _at := -1
## Aşamanın ve basamağın yaşı.
var _time := 0.0
var _task := Panel.new()
var _task_text := Label.new()
var _task_mark := Label.new()
var _note := ""
var _spawn_wait := 0.0
var _spawn_side := 1
var _left := 0
var _clicks := 0
var _last_click := 0.0
var _reacts := 0
var _returns := 0
var _lost := 0.0
var _losses := 0
## Görev kutusundaki söz bu süre değişmez.
var _hold := 0.0
var _placed := 0.0
var _landed := false


func _ready() -> void:
	super()
	layer = 7
	RetroUI.apply_panel(_task, RetroUI.make_window_style(true))
	_task.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_task.position = TASK_BOX.position
	_view.add_child(_task)
	_task.size = TASK_BOX.size
	for item: Array in [[_task_mark, Rect2(8, 4, 160, 13), 8, RetroUI.ACCENT_AMBER], [_task_text, Rect2(8, 17, 220, 45), 10, Color("cfefff")]]:
		var label: Label = item[0]
		label.add_theme_font_size_override("font_size", item[2])
		label.add_theme_color_override("font_color", item[3])
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.position = (item[1] as Rect2).position
		_task.add_child(label)
		label.size = (item[1] as Rect2).size
	_task_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_task_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_task_text.size = Vector2(220, 45)
	var pass_by := Button.new()
	RetroUI.apply_button(pass_by)
	pass_by.add_theme_font_size_override("font_size", 8)
	pass_by.text = "GEÇ"
	pass_by.focus_mode = Control.FOCUS_NONE
	pass_by.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pass_by.pressed.connect(skip)
	pass_by.position = Vector2(192, 4)
	_task.add_child(pass_by)
	pass_by.size = Vector2(38, 14)
	_task.hide()


func _exit_tree() -> void:
	_leaving = true
	super()


# ---------------------------------------------------------------- giriş ve çıkış

## Tur başlarken Halis araya girsin mi.
func due() -> bool:
	return _again or (not muted and not active and game.progress.cleared == 0 and "halis_ders" not in GameManager.guide_seen)


## SİNEMA'dan yeniden oynanış: bitince deftere dönülür.
func replay() -> void:
	_again = true
	game.start_run()


## Tur kurulduktan hemen sonra: gerçek kayıt kenara konur, sahneyi Halis devralır.
func enter() -> void:
	begin([])
	GameManager.guide_open = false
	_real = game.progress
	_real.save()
	game.progress = TdProgress.new()
	game.progress.on_disk = false
	game.sandbox = true
	game.speed = 1
	game.auto_pick = false
	game.rolls = 0
	game.offers.clear()
	game.picks = 0
	game.wait_left = 0.0
	game._linger = 0.0
	game.barricade.open = false
	game.rebound.loaded = 0
	game._show_board(0)
	_at = -1
	_note = ""
	_losses = 0
	_landed = false
	_goal = Rect2()
	_spot = Rect2()
	_x = LEFT
	_feet = GROUND
	_enter = 1.0
	_task.hide()
	_view.hole = Rect2()
	_dome = Dome.new()
	_dome.setup(game._world)
	_go(Stage.RUSH)
	# Tek katla karşılanamayacak bir kalabalık.
	for i in 12:
		var side := -1 if i % 2 == 0 else 1
		game.add_enemy(TdProgress.enemy("parmak"), side, Vector2(TdGame.CENTER + side * (345.0 + i * 17.0), TdGame.GROUND - 20.0)).max_hp *= 6.0
	for foe in game.enemies:
		foe.hp = foe.max_hp
	game.cue("horn")
	game.changed.emit()


func skip() -> void:
	if active:
		_over()


func _over() -> void:
	var back := _again
	_again = false
	if "halis_ders" not in GameManager.guide_seen:
		GameManager.guide_seen.append("halis_ders")
		GameManager.save_game()
	_ending = true
	stop()
	_ending = false
	if back:
		game.return_to_hub()
	else:
		# Asıl tur: aynı diyar, boş saha.
		game.phase = TdGame.Phase.HUB
		game.start_run()
	finished.emit()


# Bariyer nasıl kapanırsa kapansın gerçek kayıt geri gelir.
func _clean() -> void:
	super()
	_stage = Stage.OFF
	_task.hide()
	if _dome != null:
		_dome.free_all()
		_dome = null
	if _real == null:
		return
	game.progress = _real
	_real = null
	game.sandbox = false
	game.barricade.open = true
	game.index = game.progress.board
	if not _ending and not _leaving:
		_again = false
		if not game._leaving:
			game.return_to_hub.call_deferred()


func _go(to: Stage) -> void:
	_stage = to
	_time = 0.0


# ---------------------------------------------------------------- arayüzün sorduğu

## Üst şeritteki yazı.
func status() -> String:
	if _stage == Stage.RUSH and _time < OPENS:
		return "DALGA 1/%d  /  %d SLOP" % [TdGame.WAVES, game.enemies.size()]
	return "HALİS.EXE  /  BARİYER %%%d" % roundi(100.0 * _dome.power) if _dome != null else ""


## Bu basamağa gelindi mi: düğmeler sırası gelince görünür.
func shows(id: String) -> bool:
	for i in Talk.LESSON.size():
		if Talk.LESSON[i].id == id:
			return _at >= i
	return false


func _id() -> String:
	return Talk.LESSON[_at].id if _at >= 0 and _at < Talk.LESSON.size() else ""


# ---------------------------------------------------------------- akış

func _finale() -> void:
	match _stage:
		Stage.TALK:
			if _at < 0:
				_next_step()
			elif _at < Talk.LESSON.size():
				_start_doing()
			else:
				_panel.hide()
				GameManager.guide_open = false
				_view.hole = Rect2()
				_goal = Rect2()
				_go(Stage.BREAK)
				_dome.shatter()
				_voice("lock")
				game.cue("nova")
				game.cue("kirik")


func _say_lines(lines: Array) -> void:
	_queue = lines.duplicate()
	_task.hide()
	_view.hole = Rect2()
	_goal = Rect2()
	_spot = Rect2()
	_enter = 0.0
	_mood = "s"
	GameManager.guide_open = true
	_go(Stage.TALK)
	_step()


func _next_step() -> void:
	_at += 1
	if _at >= Talk.LESSON.size():
		_say_lines(Talk.LESSON_END)
		return
	_dome.aim_power(1.0 - 0.93 * _at / (Talk.LESSON.size() - 1.0))
	_prepare()
	_say_lines(Talk.LESSON[_at].lines)


# Kule bu basamağın başındaki haline getirilir, vinç dersin katını indirir.
func _prepare() -> void:
	var step: Dictionary = Talk.LESSON[_at]
	var same: bool = game.hand.is_empty() and game.floors.size() == step.tower.size()
	for i in step.tower.size() if same else 0:
		same = same and game.floors[i].same(step.tower[i][0], step.tower[i][1])
	if not same:
		_rebuild()
	_give()
	_clicks = 0
	_last_click = game._click_left
	_reacts = game.run.reacts
	_returns = game.run.returns
	_lost = 0.0
	_placed = 0.0
	_left = 0
	if step.id == "barikat":
		game.barricade.open = true
	elif step.id == "iade":
		_crowd()
	elif step.id == "son":
		_dismiss()
		_left = FINAL_WAVE


func _rebuild() -> void:
	game.hand = {}
	game.pulses.clear()
	for floor_: TdFloor in game.floors.duplicate():
		game._remove(floor_)
	for part: Array in Talk.LESSON[_at].tower:
		game.insert(game.floors.size(), TdProgress.floor_of(part[0]), part[1])
	if _id() == "barikat":
		game.barricade.walls.clear()
		game.barricade.built_at = -1


func _give() -> void:
	var step: Dictionary = Talk.LESSON[_at]
	game.offers.clear()
	game.picks = 0
	if step.has("gift"):
		game.offers.append({"data": TdProgress.floor_of(step.gift[0]), "level": step.gift[1]})
		game.picks = 1
		game._hook_drop = 0.0
		game.cue("vinc")
	game.changed.emit()


func _start_doing() -> void:
	_panel.hide()
	GameManager.guide_open = false
	# Bütün saha oyuncunundur, yalnız görev kutusu üstte kalır.
	_view.hole = SCREEN.grow(20)
	_goal = Rect2()
	_spot = Rect2()
	_task_mark.text = "GÖREV %d/%d" % [_at + 1, Talk.LESSON.size()]
	_note = ""
	_hold = 0.0
	_write(Talk.LESSON[_at].task)
	_task.show()
	RetroUI.pop_label(_task, 1.08)
	_go(Stage.DO)


func _write(text: String, tint := Color("cfefff")) -> void:
	text = _fill(text)
	if text == _note or _hold > 0.0:
		return
	_note = text
	_task_text.text = text
	_task_text.add_theme_color_override("font_color", tint)
	if _task.visible:
		RetroUI.pop_label(_task_text, 1.06)


func _on_line() -> void:
	super()
	match _act:
		"kur":
			_dome.build()
			game.cue("nova")
			game.shake(4.0)
		"catla":
			_dome.aim_power(0.03)
			_dome.crack()
			game.cue("kirik")
			_bump(5.0)


# ---------------------------------------------------------------- her kare

func _tick(delta: float) -> void:
	_time += delta
	if _dome == null:
		return
	_dome.tick(delta)
	_tend(delta)
	match _stage:
		Stage.RUSH:
			_tick_rush(delta)
		Stage.TALK:
			var now := _target(_aim) if _panel.visible else Rect2()
			if now != _goal:
				_goal = now
				_place_hero()
				_panel.position = _layout()
			_follow(delta)
		Stage.DO:
			_tick_do(delta)
		Stage.CHEER:
			_goal = Rect2()
			_follow(delta)
			_feed(delta)
			if _time >= CHEER_TIME:
				_next_step()
		Stage.BREAK:
			if _time >= BREAK_TIME:
				_over()


# Bariyerin içinde kule yıkılmaz, Disket ısınmaz, sıradaki dalga gelmez.
func _tend(_delta: float) -> void:
	game.wait_left = 0.0
	game._linger = 0.0
	game.heat = 0.0
	game.mesai = 0.0
	for floor_ in game.floors:
		floor_.hp = floor_.max_hp
	if not shows("iade"):
		game.rebound.loaded = 0


func _tick_rush(delta: float) -> void:
	for foe in game.enemies:
		if not foe.alive:
			continue
		var far := absf(foe.position.x - TdGame.CENTER)
		if _time < OPENS and far > 60.0:
			foe.position.x -= foe.side * 95.0 * delta
		elif _time >= OPENS and far < _dome.half_width():
			# Açılan bariyer herkesi dışarı süpürür.
			foe.position.x = TdGame.CENTER + foe.side * _dome.half_width()
			foe.mode = TdEnemy.Mode.WALK
			foe.stun(1.0)
	if not _landed and _time >= DROP:
		_landed = true
		_voice("goof")
		game.cue("boom")
		_bump(5.0)
	if _time >= OPENS and not _dome.is_open():
		_dome.open()
		game.cue("nova")
		game.shake(8.0)
	if _time >= STARTS:
		_dismiss()
		_say_lines(Talk.TOPICS.halis_ders.lines)
		_enter = 1.0


# Sloplar sahadan ses ve ganimet bırakmadan gider.
func _dismiss() -> void:
	for foe in game.enemies:
		foe.alive = false
		foe.hide()


func _spawn(side: int, x: float, tough: float) -> TdEnemy:
	var foe := game.add_enemy(TdProgress.enemy("parmak"), side, Vector2(TdGame.CENTER + side * x, TdGame.GROUND - 20.0))
	foe.max_hp *= tough
	foe.hp = foe.max_hp
	# Halis'in çizdiği sloplar kendi dünyasının renginde.
	foe.modulate = Color(0.72, 1.0, 0.94)
	return foe


# Kulenin vuracağı bir şey hep olsun.
func _feed(delta: float) -> void:
	if _id() in ["iade", "son"] or _id().is_empty():
		return
	_spawn_wait -= delta
	if _spawn_wait > 0.0 or game.enemies.size() >= 7:
		return
	_spawn_wait = 1.1
	_spawn_side = -_spawn_side
	_spawn(1 if _id() == "barikat" else _spawn_side, 262.0, TOUGH[_id()])


# İADE'nin sürüsü: sağda, arka arkaya. İADE yapılana kadar ölmezler.
func _crowd() -> void:
	_dismiss()
	for i in CROWD:
		_spawn(1, 170.0 + i * 24.0, 12.0)


func _tick_do(delta: float) -> void:
	_feed(delta)
	if game._click_left > _last_click:
		_clicks += 1
	_last_click = game._click_left
	match _id():
		"iade":
			var fired: bool = game.run.returns > _returns
			for foe in game.enemies:
				if not foe.alive:
					continue
				# Yuvarlanan değdiğini devirir; kule zinciri yarıda bozmasın diye ötekiler sapasağlamdır.
				if fired and foe.mode != TdEnemy.Mode.ROLL and game.rebound._struck.has(foe.get_instance_id()):
					foe.hp = 0.0
					game._kill(foe)
				else:
					foe.hp = foe.max_hp
			if not fired:
				game.rebound.loaded = TdRebound.LOAD
				if game.rebound.crowd(1) < 3 and game.rebound.side == 0:
					_crowd()
		"son":
			_spawn_wait -= delta
			if _left > 0 and _spawn_wait <= 0.0:
				_spawn_wait = 0.55
				_left -= 1
				_spawn(1 if _left % 2 == 0 else -1, 262.0, TOUGH.son)
			if _time > FINAL_TIME:
				for foe in game.enemies:
					foe.hp = minf(foe.hp, 1.0)
	_hold = maxf(0.0, _hold - delta)
	if _done(delta):
		_hold = 0.0
		for foe in game.enemies:
			foe.hp = minf(foe.hp, foe.data.hp)
		_goal = Rect2()
		_task_mark.text = "TAMAM %d/%d" % [_at + 1, Talk.LESSON.size()]
		_write(Talk.LESSON[_at].cheer, RetroUI.ACCENT_GREEN)
		RetroUI.pop_label(_task, 1.12)
		game.cue("level")
		_voice("goof")
		_go(Stage.CHEER)
		return
	_goal = _guide(delta)
	_follow(delta)


# ---------------------------------------------------------------- görev

func _find(id: String, least := 1) -> int:
	for i in game.floors.size():
		if game.floors[i].data.id == id and game.floors[i].level >= least:
			return i
	return -1


# below, above'un hemen altında mı.
func _stacked(below: String, above: String) -> bool:
	for i in game.floors.size() - 1:
		if game.floors[i].data.id == below and game.floors[i + 1].data.id == above:
			return true
	return false


func _done(delta: float) -> bool:
	match _id():
		"sira":
			return _stacked("token", "dayi")
		"el":
			return _clicks >= 6
		"evrim":
			return _find("dayi", 2) >= 0
		"evrim2":
			return _find("dayi", 3) >= 0
		"denk":
			return _stacked("dayi", "fan")
		"element":
			if not _stacked("damacana", "dayi"):
				_placed = 0.0
				_reacts = game.run.reacts
				return false
			_placed += delta
			return game.run.reacts > _reacts or _placed > LONGEST_REACT
		"kaynas":
			return _find("kazan") >= 0
		"barikat":
			return not game.barricade.walls.is_empty()
		"iade":
			return game.run.returns > _returns and game.rebound.side == 0
		"son":
			return _left <= 0 and game.enemies.is_empty()
	return true


## Okun göstereceği yer; görev yazısını da o ana uydurur.
func _guide(delta: float) -> Rect2:
	var step: Dictionary = Talk.LESSON[_at]
	if step.id == "iade":
		_write(step.task)
		return _target("iade") if game.run.returns == _returns else Rect2()
	if not step.has("gift"):
		_write(step.task)
		return Rect2()
	if not _whole():
		# Atılan ya da ezilen kat yeniden gelir.
		_lost += delta
		if _lost > 0.6:
			_lost = 0.0
			_rebuild()
			_give()
			_losses += 1
			_write(Talk.LOST_GIFT[_losses % Talk.LOST_GIFT.size()], RetroUI.ACCENT_AMBER)
			_hold = 2.6
		return Rect2()
	_lost = 0.0
	if not game.offers.is_empty():
		if game.hand.is_empty():
			_write(step.task)
			return _target("vinc")
		_write(Talk.PUT_BACK)
		return _slot(_home())
	if not game.hand.is_empty():
		if game.hand.data.id != step.gift[0]:
			_write(Talk.PUT_BACK)
			return _slot(_home())
		_write(step.task)
		return _target("siper") if step.id == "barikat" else _slot(_home())
	if step.id == "kaynas":
		for i in game.floors.size() - 1:
			if game.spells.seam(i) != null:
				_write(step.more)
				return Rect2(game.spells.seam_point(i) - Vector2(10, 10), Vector2(20, 20))
	if step.id == "element" and _stacked("damacana", "dayi"):
		_write(step.more)
		return Rect2()
	_write(step.wrong, RetroUI.ACCENT_AMBER)
	return _target("kat:" + step.gift[0])


# Dersin katları kulede, elde ya da vinçte duruyor mu.
func _whole() -> bool:
	var have: Array[String] = []
	for floor_ in game.floors:
		have.append("%s%d" % [floor_.data.id, floor_.level])
	for item: Dictionary in game.offers + ([game.hand] if not game.hand.is_empty() else []):
		have.append("%s%d" % [item.data.id, item.level])
	var step: Dictionary = Talk.LESSON[_at]
	for part: Array in step.tower + [step.gift]:
		var id := "%s%d" % [part[0], part[1]]
		if id not in have:
			return false
		have.erase(id)
	return true


# Eldeki katın takılacağı sıra.
func _home() -> int:
	var id: String = game.hand.data.id
	var step: Dictionary = Talk.LESSON[_at]
	if id == step.get("gift", [""])[0]:
		match step.id:
			"sira", "element":
				return maxi(0, _find("dayi"))
			"evrim", "evrim2", "denk":
				return _find("dayi") + 1
			"kaynas":
				return _find("damacana") + 1
	# Yerinden sökülen kat: altındaki komşusunun üstü.
	for i in step.tower.size():
		if step.tower[i][0] == id:
			return _find(step.tower[i - 1][0]) + 1 if i > 0 else 0
	return game.floors.size()


func _slot(at: int) -> Rect2:
	var lift := game.floors[at].lift if at < game.floors.size() else game.height()
	return Rect2(TdGame.CENTER - 38.0, TdGame.GROUND - lift - 8.0, 76.0, 14.0)


# ---------------------------------------------------------------- hedefler

func _target(id: String) -> Rect2:
	if id.begins_with("kat:"):
		var at := _find(id.substr(4))
		if at < 0:
			return Rect2()
		var floor_ := game.floors[at]
		var tall := floor_.tall * game.squeeze()
		return Rect2(TdGame.CENTER - 32.0, TdGame.GROUND - floor_.lift - tall, 64.0, tall)
	match id:
		"serit":
			return Rect2(0, 315, 640, 45)
		"vinc":
			return Rect2(game.hook_point(0) - Vector2(TdGame.OFFER_SIZE.x * 0.5, 0), TdGame.OFFER_SIZE) if not game.offers.is_empty() else Rect2()
		"bos":
			return Rect2(444, 190, 84, 58)
		"siper":
			return Rect2(TdBarricade.spot(1) - Vector2(TdBarricade.WIDTH, 52), Vector2(TdBarricade.WIDTH * 2.0, 52))
		"iade":
			return game.get_node("Hud")._lanes[1].get_global_rect()
		"hedef":
			return game.get_node("Hud")._aim.get_global_rect()
	return Rect2()


# Kule kutunun altında kalmasın.
func _layout() -> Vector2:
	var x := 156.0 if _x < 320.0 else 146.0
	if not _goal.has_area():
		return Vector2(x, 44)
	if _goal.get_center().y < 170.0:
		return Vector2(x, clampf(_goal.end.y + 34.0, 130.0, 246.0))
	return Vector2(x, clampf(_goal.position.y - 148.0, 28.0, 110.0))


# ---------------------------------------------------------------- girdi

# ESC duraklatma menüsünündür. Görev sürerken tuşlar oyuna gider, konuşurken ilerletir.
func _input(event: InputEvent) -> void:
	if not active or not event is InputEventKey or event.keycode in [KEY_F1, KEY_F2] or get_tree().paused:
		return
	if event.is_action(&"ui_cancel") or event.is_action(&"pause") or _stage in [Stage.DO, Stage.CHEER]:
		return
	get_viewport().set_input_as_handled()
	if _stage == Stage.TALK and event.pressed and not event.echo and (event.keycode in [KEY_SPACE, KEY_ENTER] or event.is_action(&"start")):
		advance()


func _may_advance() -> bool:
	return _stage == Stage.TALK


# ---------------------------------------------------------------- çizim

func _paint() -> void:
	match _stage:
		Stage.TALK:
			super()
		Stage.RUSH:
			var fall := clampf((_time - DROP + 0.32) / 0.32, 0.0, 1.0)
			_paint_halis(Vector2(LEFT, lerpf(-40.0, GROUND, fall * fall)), 1.0)
			if _landed:
				var pop := 1.0 + 0.8 * pow(maxf(0.0, 1.0 - (_time - DROP) * 5.0), 2.0)
				_say("DURUUUN!", Vector2(320, 96), int(38 * pop), RetroUI.ACCENT_AMBER, 0.03 * sin(_time * 40.0))
		Stage.DO, Stage.CHEER:
			if _spot.has_area():
				_paint_marker(_spot.grow(4.0))
			_paint_halis(Vector2(TASK_BOX.position.x - 28.0, TASK_BOX.end.y + 6.0), 0.46, true)
		Stage.BREAK:
			_paint_halis(Vector2(LEFT, GROUND + 260.0 * pow(_time / BREAK_TIME, 3.0)), 1.0)


# Ok, görev sürerken küçük kutudan çıkar.
func _marker_box() -> Rect2:
	return _task.get_rect() if _stage in [Stage.DO, Stage.CHEER] else super()


# Halis'in kodladığı dünya arkada görünsün.
func _shade_tint() -> Color:
	var tint := super()
	return Color(tint, tint.a * 0.62)
