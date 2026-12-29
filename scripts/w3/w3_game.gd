class_name W3Game
extends Node2D
## World 3, "Masaüstü Avı". Ekran bilgisayarın kesitidir: ortada merdiven boşluğu, iki yanında klasör odaları.
## Her oda BAŞKA BİR OYUNUN kapısıdır (W3Kat): balık, parkur, arkadan nişancı, maden, kuzu gecesi, pachinko, büfe.
## Makineye oturunca bir KURAL KARTI seçilir, vardiya bitince üstüne bir daha eklenir (w3_vardiya.gd). Hiçbir şey kendiliğinden satın alınmaz: yanına gelince kart açılır, [E] alır (prompt).
## Bu dosya yalnız ev sahibidir: kurar, adımlar, olayları dağıtır. Para W3Progress, kurallar W3Rules, görünüş W3Stage'dedir.
## Oyunun adımı tick()'tir; tools/w3_check.gd aynı adımı ekransız sürer (quiet).

signal changed
## Anlatıcıya haber: Buldok ne diyeceğine kendi karar verir.
signal happened(event: StringName, detail: Dictionary)

const WORLD_EDGE := 392.0
const SAVE_EVERY := 15.0
const DROP_SHARE := 0.05
## Arena para basmaz: sırası hiçbir odayla çakışmaz.
const ARENA_INDEX := 99

var progress: W3Progress
var rules: W3Rules
var fx := W3Fx.new()
var audio := W3Audio.new()
var player: W3Player = W3PlayerEk.new()
var shaft := W3Shaft.new()
var baki := W3Baki.new()
var cilgin := W3Cilgin.new()
var cosku := preload("res://scripts/w3/w3_cosku.gd").new()
var kaos := W3Kaos.new()
var vardiya := W3Vardiya.new()
var stage: W3Stage
var rooms: Array[W3Room] = []
var lanes: Array[W3Track] = []
## Oyuncunun içinde olduğu parkur (tezgâhlar dahil); yoksa null.
var lane: W3Track
var arena: W3Arena
var boss: W3Boss
## Oynanan kat (bütün ekran); yoksa null.
var kat: W3Kat
## Derin Boss'ta varılan form: her Boss ID'si kendi formunu ayrı tutar (oturumluk).
var deep_pages: Dictionary = {}
var _deep_id := ""
## Son girilen/güncellenen derin Boss'un formu (F2 ve w3_deep_test.gd ile geriye uyumlu).
var deep_page: int:
	get:
		return int(deep_pages.get(_deep_id, 0)) if not _deep_id.is_empty() else 0
	set(value):
		if value == 0 and kat == null:
			deep_pages.clear()
			_deep_id = ""
			return
		var target := kat.id if kat is W3KatBoss else _deep_id
		if not target.is_empty():
			deep_pages[target] = value
			_deep_id = target
## [E] ile yapılabilecek iş: {title, text, coin, cost, act}; yoksa boş.
var prompt := {}
## [E] basılı tutulunca basamaklar art arda gelir.
var _use_wait := 0.0
var _use_pace := 0.3
var _kat_layer: CanvasLayer
## Oyuncunun içinde olduğu oda; boşluk ve masaüstünde null.
var here: W3Room
var quiet := false
## Giriş filmi, menü gibi şeyler oynarken adım durur.
var held := false
## BULDOK GÖSTERİYOR: katı kendi robotu oynar, oyuncunun girdisi okunmaz (w3_goster_ui.gd).
var showing := false
## Katta hangi tuş en son ne zaman kullanıldı (robot da oyuncu da): adım şeridi buna bakıp yanar. Adları W3GosterUI.KEYS'tedir.
var touched: Dictionary[String, float] = {}
var _held_fire := false
var _last_tap := -9.0
var _last_aim := Vector2.ZERO
var time := 0.0
var view := Rect2(-320, -180, 640, 360)
## Son saniyelerin gelir ölçümü (oda başına).
var rate: Array[float] = []
var _recent: Array[float] = []
var _solids: Array[Rect2] = []
var _shelves: Array[Rect2] = []
var _camera := Camera2D.new()
var _look := Vector2.ZERO
var _freeze := 0.0
var _shake := 0.0
var _shake_left := 0.0
var _shake_full := 1.0
var _save_left := SAVE_EVERY
var _leaving := false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if progress == null:
		progress = W3Progress.load_or_new()
	for i in W3Progress.COINS:
		rate.append(0.0)
		_recent.append(0.0)
	rules = W3Rules.new(self)
	fx.game = self
	player.game = self
	audio.quiet = quiet
	add_child(audio)
	for i in W3Progress.rooms().size():
		_add_room(W3Room.new(), i, W3Progress.rooms()[i])
	for i in W3Tracks.LIST.size():
		var place := W3PistRoom.new()
		place.setup(self, i, W3Progress.pists()[i])
		add_child(place)
		var track := _track_script(i)
		track.setup(self, place)
		lanes.append(track)
		add_child(track)
	arena = W3Arena.new()
	arena.setup(self, ARENA_INDEX, W3Arena.info())
	add_child(arena)
	shaft.setup(self)
	add_child(shaft)
	baki.setup(self)
	add_child(baki)
	add_child(player)
	cilgin.setup(self)
	cosku.game = self
	vardiya.game = self
	add_child(cilgin)
	add_child(fx)
	kaos.setup(self)
	add_child(kaos)
	player.position = Vector2(-150, 0) if progress.seconds < 1.0 else Vector2(0, 0)
	rebuild()
	if quiet:
		return
	# Dosya hemen oluşur: _on_save_wiped kaydın silindiğini dosyanın yokluğundan anlar.
	progress.save()
	W3Input.install()
	stage = W3Stage.new()
	stage.setup(self)
	add_child(stage)
	move_child(stage, 0)
	add_child(_camera)
	_camera.make_current()
	_look = _aim_camera()
	_move_camera(0.0)
	GameManager.current_world = load("res://resources/w3/chapter_3.tres")
	GameManager.progress_restored.connect(_on_save_wiped)
	GameManager.request_screen_shake.connect(jolt)
	W3Menus.build(self)
	_music()


# Müze parkurlarının tablosu, eli ve tuvali ayrı sınıftadır; gerisini ortak sınıf bilir.
func _track_script(at: int) -> W3Track:
	return W3TrackKat3.new() if W3Tracks.data(at).look == "muze" else W3TrackEk.new()


func _add_room(room: W3Room, at: int, data: W3RoomData) -> void:
	room.setup(self, at, data)
	rooms.append(room)
	add_child(room)


func _exit_tree() -> void:
	if quiet:
		return
	GameManager.current_world = load("res://resources/worlds/chapter_1.tres")
	AudioManager.music.order = ""
	progress.save()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and progress != null and not quiet:
		progress.save()


# Ayarlardan kayıt silinirse World 3'ün ilerlemesi de gider: ana menüye dönülür.
func _on_save_wiped() -> void:
	if _leaving or FileAccess.file_exists(W3Progress.PATH):
		return
	_leaving = true
	progress.on_disk = false
	GameManager.open_chapter.call_deferred(GameManager.CHAPTER_1)


# ---------------------------------------------------------------- adım

func _process(delta: float) -> void:
	if quiet:
		return
	delta = minf(delta, 1.0 / 20.0)
	if not held:
		_read_input()
		if _freeze > 0.0:
			_freeze -= delta
			fx.tick(delta * 0.15)
		elif kat != null:
			tick_kat(delta)
		else:
			# Boss'ta sağ tıkla çizerken zaman yavaşlar, kesik inerken durur.
			var pace := boss.tempo(delta) if boss != null else 1.0
			if pace > 0.0:
				tick(delta * pace)
			else:
				fx.tick(delta * 0.2)
			_use(delta)
	_move_camera(delta)


func _read_input() -> void:
	if GameManager.is_admin_open:
		player.move = 0.0
		player.climb = 0.0
		player.attacking = false
		if boss != null:
			boss.stop_aim()
		if kat != null:
			kat.pad.clear()
		return
	if kat != null:
		if not showing:
			_read_kat()
		elif Input.is_action_just_pressed(&"w3_out"):
			leave_kat()
		return
	if lane != null and Input.is_action_just_pressed(&"w3_out"):
		leave_lane()
		return
	if lane != null and Input.is_action_just_pressed(&"w3_act"):
		open_shop("parkur")
		return
	player.move = Input.get_axis(&"w3_left", &"w3_right")
	player.climb = Input.get_axis(&"w3_up", &"w3_down")
	player.jump_held = Input.is_action_pressed(&"w3_jump")
	if Input.is_action_just_pressed(&"w3_jump"):
		player.jump_pressed = true
	if Input.is_action_just_pressed(&"w3_dash"):
		player.dash_pressed = true
	player.attacking = Input.is_action_pressed(&"attack")
	if boss != null:
		boss.read(get_global_mouse_position(), Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT))
		player.attacking = player.attacking and not boss.aiming
	var way := get_global_mouse_position() - player.center()
	if way.length() > 4.0:
		player.aim = way.normalized()
	if Input.is_action_just_pressed(&"w3_strip"):
		strip()
	if Input.is_action_just_pressed(&"w3_form"):
		baki.ask()


## Hayalet Katman kartı: havada asılı kesişler {from, angle, far, spread, amount, left}.
var echoes: Array[Dictionary] = []
const ECHO_WAIT := 0.4
const REVENGE := 110.0


## Oyuncu bıçağını savurdu: kartların kesişe eklediği her şey burada.
func slashed(from: Vector2, angle: float, far: float, spread: float, amount: float) -> void:
	if lane != null or here != arena:
		return
	if progress.has("katmaniz"):
		echoes.append({"from": from, "angle": angle, "far": far, "spread": spread, "amount": amount * progress.total("katmaniz"), "left": ECHO_WAIT})
	if player.sore > 0.0 and progress.has("karsivurus"):
		player.sore = 0.0
		fx.ring(from, RetroUI.SHIELD_BLUE, REVENGE, 0.35)
		fx.word(from - Vector2(0, 40), "GERİ ALINDI!", RetroUI.SHIELD_BLUE, 13)
		audio.play("sok")
		for item: W3Prey in here.prey.duplicate():
			if not item.gone and item.center().distance_to(from) < REVENGE:
				item.hurt(amount * 1.5 * progress.total("karsivurus"), (item.center() - from).normalized(), 1.6)


func _tick_echoes(delta: float) -> void:
	for echo: Dictionary in echoes.duplicate():
		echo.left -= delta
		if echo.left <= 0.0:
			echoes.erase(echo)
			if lane == null and here != null:
				strike(echo.from, echo.angle, echo.far, echo.spread, echo.amount, 0.2, [])
				if not quiet:
					fx.slash(echo.from, echo.angle, echo.far, 1, Color(RetroUI.SHIELD_BLUE, 0.6), 0.2)


func tick(delta: float) -> void:
	# Coşku açılırken koşu da saati de donar.
	if kaos.frozen():
		cosku.tick(delta, W3Progress.PARKUR, cilgin)
		return
	time += delta
	_tick_echoes(delta)
	progress.seconds += delta
	if lane != null:
		lane.move(delta)
	var previous := player.center()
	player.tick(delta)
	# Yavaş karede çukurun son 10 pikseli tek adımda aşılabilir.
	# Alttaki piste geçmeden önce düşüşü mevcut pistin touch() işlesin.
	if lane == null or not lane.area.has_point(previous) or player.center().y < lane.area.end.y:
		_find_room()
	if lane != null:
		lane.touch(delta)
	if lane != null:
		cosku.tick(delta, W3Progress.PARKUR, cilgin)
	cilgin.tick(delta)
	shaft.tick(delta)
	baki.tick(delta)
	for room in rooms:
		if room == here or (not quiet and room.data.area.intersects(view.grow(20.0))):
			room.tick(delta)
	arena.tick(delta)
	_tick_income(delta)
	_find_prompt()
	if not quiet:
		fx.tick(delta)


## Katın içindeki adım: dünya durur, para ve Baki işler.
func tick_kat(delta: float) -> void:
	time += delta
	progress.seconds += delta
	_tick_income(delta)
	baki.tick(delta)
	if kat is W3KatBoss:
		kat.tick(delta)
		return
	cosku.tick(delta, kat.index, kat)
	if kaos.frozen():
		kat.pad.settle()
		return
	if showing:
		kat.bot(delta)
	if not quiet:
		_note_touch(kat.pad)
	vardiya.tick(delta)
	kat.tick(delta * kaos.pace())


func _note_touch(pad: W3Pad) -> void:
	if pad.fire:
		touched["tut"] = time
	elif _held_fire:
		touched["birak"] = time
	_held_fire = pad.fire
	if pad.tap:
		touched["tikla"] = time
		if time - _last_tap < 0.4:
			touched["cift"] = time
		_last_tap = time
	if pad.alt or pad.grip:
		touched["sag"] = time
	if pad.move.x != 0.0:
		touched["ad"] = time
	if pad.move != Vector2.ZERO:
		touched["wasd"] = time
	if pad.fill:
		touched["f"] = time
	if pad.hop:
		touched["bosluk"] = time
	if pad.dash:
		touched["shift"] = time
	if pad.digit > 0:
		touched["rakam"] = time
	if pad.aim.distance_to(_last_aim) > 1.5:
		touched["fare"] = time
		if pad.fire:
			touched["surukle"] = time
	_last_aim = pad.aim


func _tick_income(delta: float) -> void:
	for i in W3Progress.COINS:
		var income := progress.passive(i) * delta
		if income > 0.0:
			progress.gain(i, income)
			_recent[i] += income
		rate[i] = lerpf(rate[i], _recent[i] / delta, 1.0 - exp(-delta * 0.35))
		_recent[i] = 0.0
	_save_left -= delta
	if _save_left <= 0.0:
		_save_left = SAVE_EVERY
		progress.save()


func _find_room() -> void:
	var before := here
	var from := lane
	here = null
	lane = null
	var spot := player.center()
	for track in lanes:
		if track.room.is_open() and track.area.has_point(spot):
			lane = track
	if from != lane:
		if from != null:
			from.running = false
		if lane != null:
			lane._was = lane.along(player.position.x)
			tell(&"lane", {"id": lane.room.data.id})
		_music()
		changed.emit()
	for room in rooms:
		if room.is_open() and room.data.area.grow_individual(2, 0, 2, 4).has_point(spot):
			here = room
	if arena.data.area.has_point(spot):
		here = arena
	if here != before:
		if before != null:
			rules.fire(before.rules, "left", before, null)
		if here != null:
			tell(&"room", {"id": here.data.id})
		_music()
		changed.emit()


# ---------------------------------------------------------------- [E]: kat, tezgâh, basamak, kapı

func _find_prompt() -> void:
	var before: String = prompt.get("id", "")
	prompt = {}
	if boss != null or not player.grounded:
		return
	if here != null and here != arena:
		var data := here.data
		if absf(player.position.x - data.inward(W3Room.SHOP_AT)) < 34.0:
			prompt = {"id": "shop", "title": "%s TEZGÂHI" % W3Kats.fact(data.id, "NAME"), "text": "Geliştirmeleri oku, beğendiğini al.", "act": open_shop.bind(data.id)}
		elif absf(player.position.x - data.inward(W3Room.PLAY_AT)) < 52.0:
			prompt = {"id": "kat", "kat": data.id, "title": str(W3Kats.fact(data.id, "NAME")), "text": str((W3Kats.fact(data.id, "HOW") as Array)[0]), "act": play_kat.bind(here)}
		elif absf(player.position.x - data.inward(W3Room.DEEP_AT)) < 44.0 and not progress.deep_in(here.index).is_empty():
			var foe := progress.deep_in(here.index)
			prompt = {"id": "deep", "title": "BOSS: %s" % W3Kats.fact(foe, "NAME"), "text": str((W3Kats.fact(foe, "HOW") as Array)[0]), "act": enter_boss.bind(foe)}
	elif here == arena:
		if absf(player.position.x - arena.data.inward(W3Room.SLOT_AT)) < 34.0:
			prompt = {"id": "rule", "title": "DÖVÜŞÜN KURALI", "text": "Bir kural kartı seç, Boss dövüşünde işlesin.", "act": tell.bind(&"pick_rule", {"add": false})}
	elif here == null and lane == null:
		if absf(player.position.x - W3Surface.CLOSET_AT.x) < 26.0 and player.position.y < 4.0:
			prompt = {"id": "dolap", "title": "KILIK DOLABI", "text": "Kılık ve iz. Hepsi bedava.", "act": tell.bind(&"wardrobe")}
		else:
			prompt = shaft.offer()
	if prompt.get("id", "") != before:
		_use_wait = 0.0
		_use_pace = 0.3
		if not prompt.is_empty():
			audio.play("odak", 1.2, 200)


# Basılı tutunca yalnız basamak art arda dizilir.
func _use(delta: float) -> void:
	_use_wait -= delta
	if prompt.is_empty() or not Input.is_action_pressed(&"w3_act"):
		_use_pace = 0.3
		return
	if Input.is_action_just_pressed(&"w3_act") or prompt.id == "step" and _use_wait <= 0.0:
		_use_wait = _use_pace
		_use_pace = maxf(0.09, _use_pace * 0.86)
		use()


func use() -> void:
	if prompt.is_empty():
		return
	if prompt.has("cost") and progress.wallet[prompt.coin] < prompt.cost:
		_deny("%s %s eksik. Bu katı oyna, kazan." % [W3Progress.short(ceilf(prompt.cost - progress.wallet[prompt.coin])), W3Progress.rooms()[prompt.coin].coin])
		return
	if prompt.has("act"):
		(prompt.act as Callable).call()


func enter_kat(room: W3Room) -> void:
	if kat != null or not room.is_open():
		return
	_open_kat(room.data.id, room)


## Makineye oturuldu: kat açılır, vardiyası başlar (w3_vardiya.gd: önce ders, sonra kural kartı).
func play_kat(room: W3Room) -> void:
	enter_kat(room)
	if kat != null:
		vardiya.arrive(kat)


## İkinci ve sonraki Boss'lar: kat gibi tam ekrandır (W3KatBoss).
func enter_boss(id: String, page := -1) -> void:
	if kat != null:
		return
	_deep_id = id
	if page >= 0:
		deep_pages[id] = page
	var row: Dictionary = W3Progress.DEEP.filter(func(item: Dictionary) -> bool: return item.id == id)[0]
	_open_kat(id, rooms[row.room])


func deep_page_of(boss_id: String) -> int:
	return int(deep_pages.get(boss_id, 0))


func set_deep_page(boss_id: String, value: int) -> void:
	deep_pages[boss_id] = value
	_deep_id = boss_id


func _open_kat(id: String, room: W3Room) -> void:
	kat = W3Kats.script_of(id).new() as W3Kat
	kat.setup(self, room)
	if quiet:
		add_child(kat)
	else:
		_kat_layer = CanvasLayer.new()
		_kat_layer.layer = 2
		add_child(_kat_layer)
		_kat_layer.add_child(kat)
	audio.play("kapi", 1.3)
	prompt = {}
	_music()
	tell(&"kat", {"id": id})
	changed.emit()


func leave_kat() -> void:
	if kat == null:
		return
	cosku.stop()
	vardiya.leave()
	showing = false
	touched.clear()
	kat.finish()
	if progress.stack.erase(kat.id):
		kat.room.refresh_rules()
	kat.queue_free()
	if _kat_layer != null:
		_kat_layer.queue_free()
		_kat_layer = null
	kat = null
	player.safe = 0.3
	_music()
	tell(&"kat_out", {})
	progress.save()
	changed.emit()


func beat_deep(foe: W3KatBoss) -> void:
	var first := not progress.deep_wins.has(foe.id)
	progress.deep_wins[foe.id] = int(progress.deep_wins.get(foe.id, 0)) + 1
	set_deep_page(foe.id, 0)
	earn(foe.index, 160.0 if first else 80.0)
	leave_kat.call_deferred()
	tell(&"deep_won", {"id": foe.id, "first": first})


func open_shop(id := "") -> void:
	if kat is W3KatBoss:
		return
	tell(&"shop", {"id": id if not id.is_empty() else kat.id})


## Tezgâhtan alındı.
func bought(id: String, up: Dictionary) -> void:
	audio.play("al", 1.0 + 0.04 * mini(12, progress.kat_level(id, up.id)), 30)
	if up.get("kind", "") == "u":
		audio.play("karisim", 1.2)
	tell(&"bought", {"id": id, "up": up.id, "name": up.name, "ucube": up.get("kind", "") == "u"})
	check_combos()
	changed.emit()


## Yeni kombo açıldı mı? Tezgâhtan, defterden ve form değişince bakılır.
func check_combos() -> void:
	for item in progress.fresh_combos():
		tell(&"combo", item)


## Parkur salonundan bir parkura.
func enter_lane(at: int) -> void:
	leave_kat()
	var track := lanes[at]
	player.arrive(track.spot(-70.0, 0.0))
	player.face = track.side
	lane = track
	track._was = track.along(player.position.x)
	_look = _aim_camera()
	tell(&"lane", {"id": track.room.data.id})
	_music()
	changed.emit()


func leave_lane() -> void:
	if lane == null:
		return
	cosku.stop()
	lane.running = false
	lane = null
	var home := rooms[W3Progress.PARKUR].data
	player.arrive(Vector2(home.inward(W3Room.PLAY_AT), home.floor_y()))
	_find_room()
	_look = _aim_camera()
	audio.play("kapi", 1.4)
	enter_kat(rooms[W3Progress.PARKUR])


## YERÇEKİMİ YOK: düşerken zıplamayı basılı tutan süzülür (parkurda ya da Boss'a yapıştırılınca).
func floats() -> bool:
	return "yercekimsiz" in progress.room_rules("parkur") if lane != null else here == arena and arena.has_rule("yercekimsiz")


func _read_kat() -> void:
	var pad := kat.pad
	pad.move = Vector2(Input.get_axis(&"w3_left", &"w3_right"), Input.get_axis(&"w3_up", &"w3_down"))
	pad.aim = kat.get_local_mouse_position()
	pad.fire = Input.is_action_pressed(&"attack")
	pad.jump = Input.is_action_pressed(&"w3_jump")
	pad.grip = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	pad.fill = pad.fill or Input.is_action_just_pressed(&"w3_fill")
	pad.tap = pad.tap or Input.is_action_just_pressed(&"attack")
	pad.hop = pad.hop or Input.is_action_just_pressed(&"w3_jump")
	pad.dash = pad.dash or Input.is_action_just_pressed(&"w3_dash")
	if Input.is_action_just_pressed(&"w3_out"):
		leave_kat()
	elif Input.is_action_just_pressed(&"w3_act"):
		open_shop()
	elif Input.is_action_just_pressed(&"w3_form"):
		baki.ask()


func _unhandled_input(event: InputEvent) -> void:
	if kat == null or held or showing:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		kat.pad.alt = true
	elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_9:
		kat.pad.digit = event.physical_keycode - KEY_0


func _music() -> void:
	if quiet:
		return
	var order: String = AudioManager.music.order
	if boss != null:
		order = "boss_2_%d" % int(boss.rage)
	elif kat is W3KatBoss:
		order = kat.call("music")
	elif here != null:
		order = here.data.music
	elif lane != null:
		order = lane.room.data.music
	elif player.position.y < 40.0:
		order = "tree"
	elif not order.begins_with("run_"):
		order = "run_0"
	AudioManager.music.order = order


func tell(event: StringName, detail := {}) -> void:
	happened.emit(event, detail)


# ---------------------------------------------------------------- dünyanın katı yerleri

## Kapı açılınca, basamak inince yeniden kurulur.
func rebuild() -> void:
	_solids.clear()
	_shelves.clear()
	var half := W3Shaft.HALF

	for side: float in [-1.0, 1.0]:
		_solids.append(Rect2(-520.0 if side < 0.0 else half, 0, 520.0 - half, 16))
		_solids.append(Rect2(side * (WORLD_EDGE + 10.0) - 10.0, -4000, 20, 4000))
		# Boşluğun duvarı, kapı aralarıyla
		_shaft_wall(side, 16.0, arena.data.area.position.y, 0, W3Progress.HATCH_ROOMS)
		_shaft_wall(side, arena.data.area.end.y + 24.0, rooms[-1].data.floor_y() + 30.0, W3Progress.HATCH_ROOMS, rooms.size())
	for room in rooms:
		_box_in(room.data.area)
		var y := room.data.floor_y()
		_shelves.append(Rect2(10.0 if room.data.side() > 0 else -half, y, half - 10.0, 4))
		_shelves.append_array(room.ledges())
	var pit := arena.data.area
	if pit_open():
		# Zemin ortasından delik: merdiven alttaki kuyuya iner, üstünden yürünür.
		_solids.append(Rect2(pit.position.x - 20, pit.end.y, pit.size.x * 0.5 + 20 - half, 24))
		_solids.append(Rect2(half, pit.end.y, pit.size.x * 0.5 + 20 - half, 24))
		_shelves.append(Rect2(-half, pit.end.y, half * 2.0, 4))
	else:
		_solids.append(Rect2(pit.position.x - 20, pit.end.y, pit.size.x + 40, 24))
	for side: float in [-1.0, 1.0]:
		_solids.append(Rect2(pit.position.x - 20 if side < 0.0 else pit.end.x, pit.position.y - 20, 20, pit.size.y + 20))
		_solids.append(Rect2(pit.position.x if side < 0.0 else half, pit.position.y - 20, pit.size.x * 0.5 - half, 34))
	if shaft.has_deck():
		_solids.append(Rect2(-half, shaft.depth, half * 2.0, 10))
	if progress.hatch_open and boss != null:
		_solids.append(Rect2(-half, W3Progress.HATCH_Y, half * 2.0, 10))
	_shelves.append_array(arena.ledges())
	_shelves.append(Rect2(-half, 0, half * 2.0, 4))


# Boşluğun bir yan duvarı, kapı aralarıyla.
func _shaft_wall(side: float, from: float, to: float, first: int, last: int) -> void:
	var x := W3Shaft.HALF if side > 0.0 else -W3Shaft.HALF - W3Shaft.WALL
	for i in range(first, last):
		var room := rooms[i]
		if room.data.side() != int(side):
			continue
		var top := room.data.floor_y() - W3Shaft.DOOR
		_solids.append(Rect2(x, from, W3Shaft.WALL, top - from))
		if not room.is_open():
			_solids.append(Rect2(x, top, W3Shaft.WALL, W3Shaft.DOOR))
		from = room.data.floor_y()
	_solids.append(Rect2(x, from, W3Shaft.WALL, to - from))


## Arenanın zemini delik mi? Boss dövüşü sürerken kapanır.
func pit_open() -> bool:
	return progress.below_open() and boss == null


# Uzak duvarın ardı kapalıdır; parkurlara salondan girilir.
func _box_in(area: Rect2) -> void:
	var side := -1 if area.position.x < 0.0 else 1
	_solids.append(Rect2(area.position.x - 8, area.end.y, area.size.x + 16, 16))
	_solids.append(Rect2(area.position.x, area.position.y - 8, area.size.x, 22))
	_solids.append(Rect2(area.end.x if side > 0 else area.position.x - 8, area.position.y, 8, area.size.y))


# Parkurun kendi listesi vardır: hem hızlıdır hem kıpırdayan zemini bilir.
func _lane_at(spot: Vector2) -> W3Track:
	if absf(spot.x) < 530.0:
		return null
	for track in lanes:
		if track.area.has_point(spot):
			return track
	return null


func solids(near: Rect2) -> Array[Rect2]:
	var track := _lane_at(near.get_center())
	if track != null:
		return track.solids(near)
	return _solids.filter(func(item: Rect2) -> bool: return item.intersects(near))


func shelves(near: Rect2) -> Array[Rect2]:
	var track := _lane_at(near.get_center())
	if track != null:
		return track.shelves(near)
	return _shelves.filter(func(item: Rect2) -> bool: return item.intersects(near))


func on_shelf(spot: Vector2) -> bool:
	for item in _shelves:
		if absf(item.position.y - spot.y) < 1.5 and spot.x > item.position.x - 6.0 and spot.x < item.end.x + 6.0:
			return true
	return false


## Verilen yükseklikte, o yandaki sahanlık (yoksa INF).
func landing(y: float, side: float) -> float:
	for room in rooms:
		var deck := room.data.floor_y()
		if room.data.side() == int(side) and deck <= shaft.depth + 1.0 and absf(y - deck) < W3Player.CATCH:
			return deck
	if pit_open() and absf(y - arena.data.floor_y()) < W3Player.CATCH:
		return arena.data.floor_y()
	return INF


func ladder_top() -> float:
	return 0.0


func ladder_bottom() -> float:
	if pit_open():
		return shaft.depth
	if progress.hatch_open and boss == null:
		return arena.data.floor_y()
	return W3Progress.HATCH_Y if progress.hatch_open else shaft.depth


func on_ladder(spot: Vector2, half: float) -> bool:
	return absf(spot.x) < half and spot.y > ladder_top() - 1.0 and spot.y < ladder_bottom() + 2.0


func ladder_below(spot: Vector2) -> bool:
	return absf(spot.x) < W3Player.LADDER_HALF and spot.y < ladder_bottom() - 4.0


# ---------------------------------------------------------------- av

func blade(_room: W3Room) -> float:
	return progress.damage()


## Bir kesişin alanındaki herkesi keser; struck bu kesişte zaten yenenlerdir.
func strike(from: Vector2, angle: float, far: float, spread: float, amount: float, power: float, struck: Array) -> int:
	if lane != null:
		return lane.strike(from, angle, far, spread, struck)
	if here == null:
		return 0
	var landed := 0
	var way := Vector2.from_angle(angle)
	var room := here
	for item: W3Prey in room.prey.duplicate():
		if item.gone or item in struck or not _in_arc(item.box(), from, angle, far, spread):
			continue
		struck.append(item)
		landed += 1
		_cut(item, from, way, angle, far, amount, power)
	if room.ball != null and room.ball not in struck and _in_arc(room.ball.box(), from, angle, far, spread):
		struck.append(room.ball)
		landed += 1
		room.ball.kick(way, power)
	# Boss'un simgesi: iki kesiş çift tıklamadır.
	if here == arena and boss == null and arena not in struck and _in_arc(arena.icon_box(), from, angle, far, spread):
		struck.append(arena)
		landed += 1
		arena.poke()
	if boss != null:
		landed += boss.strike(from, angle, far, spread, amount, struck)
	return landed


func _cut(item: W3Prey, from: Vector2, way: Vector2, angle: float, far: float, amount: float, power: float) -> void:
	var weak := item.weak_spot()
	var bull := weak.size.x > 0.0 and _in_arc(weak, from, angle, far, 0.62)
	var crit := _crits()
	var hurt := amount * (2.5 if crit else 1.0) * (item.weak_bonus() if bull else 1.0)
	_impact(weak.get_center() if bull else item.center() - way * 8.0, hurt, crit, bull)
	if bull:
		item.worth *= 1.12
		fx.ring(weak.get_center(), RetroUI.ACCENT_RED, 22.0, 0.2)
		audio.play("carpi", randf_range(0.95, 1.1), 40)
	var lift := way if way.y < 0.2 else Vector2(way.x, way.y * 0.4)
	item.hurt(hurt, (lift + Vector2(0, -0.35)).normalized(), power)


func _crits() -> bool:
	return randf() < progress.total("kritik") + progress.form_power("kritik")


func _impact(at: Vector2, amount: float, crit: bool, bull: bool) -> void:
	if quiet:
		return
	audio.vary("et", 0.85 if crit else 1.0)
	freeze(0.075 if crit or bull else 0.04)
	jolt(2.6 if crit or bull else 1.4, 0.1)
	fx.burst(at, Color("ff9a8a") if bull else Color("fff3c0"), 8 if crit or bull else 5, 170.0)
	fx.word(at - Vector2(0, 10), W3Progress.short(maxf(1.0, amount)) + ("!" if crit or bull else ""), RetroUI.ACCENT_RED if bull else (RetroUI.ACCENT_AMBER if crit else Color.WHITE), 13 if crit or bull else 9)


static func _in_arc(target: Rect2, from: Vector2, angle: float, far: float, spread: float) -> bool:
	var gap := from.clamp(target.position, target.end) - from
	if gap.length() > far:
		return false
	if gap.length() < 9.0:
		return true
	return absf(angle_difference(gap.angle(), angle)) < spread or absf(angle_difference((target.get_center() - from).angle(), angle)) < spread


## Sürükle ve Bırak: yere iniş dalgası.
func quake(at: Vector2) -> void:
	fx.ring(at, Color("ffe08a"), 74.0, 0.3)
	fx.dust(at, 0.0, 12)
	jolt(4.0, 0.2)
	audio.play("patla", 0.8)
	if here == null:
		return
	for item: W3Prey in here.prey.duplicate():
		if not item.gone and item.center().distance_to(at) < 74.0:
			item.hurt(blade(here) * 1.5, Vector2(signf(item.position.x - at.x) * 0.4, -1.0).normalized(), 1.8)
	if boss != null and boss.box().grow(50.0).has_point(at):
		boss.hurt(progress.damage() * 1.5, Vector2.UP)


func killed(item: W3Prey) -> void:
	freeze(0.05 if item.worth < 4.0 else 0.11)
	tell(&"kill", {"kind": item.kind})


## Av çarptı: savurur, cebinden biraz para döker. Boss dövüşünde can yakar.
func shove(from: Vector2, power: float) -> void:
	if player.safe > 0.0:
		return
	player.throw(from, power)
	player.sore = 1.0
	audio.play("vur")
	jolt(4.0, 0.18)
	freeze(0.06)
	if boss != null:
		boss.player_hit()
		return
	if here == null or here.index >= W3Progress.COINS:
		return
	tell(&"shoved")
	var lost := progress.wallet[here.index] * DROP_SHARE
	if lost >= 1.0 and not progress.has("yedek"):
		progress.wallet[here.index] -= lost
		fx.word(player.center() - Vector2(0, 22), "-" + W3Progress.short(lost), RetroUI.ACCENT_RED, 11)
		fx.burst(player.center(), here.data.coin_tint, 9, 150.0)


func earn(at: int, value: float) -> float:
	var purse := mini(at, W3Progress.COINS - 1)
	var amount := value * progress.unit(purse)
	if cosku.on(purse):
		amount *= cosku.PAY
		cosku.sum += amount
	progress.gain(purse, amount)
	_recent[purse] += amount
	return amount


func lantern_reach() -> float:
	var base := 105.0
	return base * (1.0 + progress.total("isik"))


# ---------------------------------------------------------------- geçiş fişi

## Fişteki işe sayar. Biten iş bir basamak ve para, bütün fiş bir yavru verir.
func work(id: String, job: String, amount := 1.0) -> void:
	var p := progress
	var before := p.job_count(id, job)
	var done := p.work(id, job, amount)
	if floorf(p.job_count(id, job)) <= floorf(before):
		return
	var at := W3Progress.room_index(id)
	var prize := W3Progress.job_prize(at) if done else 0.0
	tell(&"job", {"id": id, "job": job, "done": done, "prize": prize, "count": p.jobs_done(at)})
	if not done:
		return
	p.gain(at, prize)
	vardiya.windfall += prize
	audio.play("basamak", 0.8 + 0.06 * p.jobs_done(at), 60)
	audio.play("al", 1.2, 60)
	if p.jobs_done(at) == W3Progress.NEED:
		tell(&"cleared", {"id": id})
	elif p.jobs_done(at) == W3Progress.job_list(id).size():
		var room_left := p.pups[at] < W3Progress.MOST_PUPS
		if room_left:
			p.pups[at] += 1
		else:
			p.gain(at, prize * 5.0)
		tell(&"full_sheet", {"id": id, "pup": room_left, "prize": prize * 5.0})
	p.save()


# ---------------------------------------------------------------- satın alma olayları

func stepped() -> void:
	audio.play("basamak", randf_range(0.92, 1.08), 30)
	jolt(1.4, 0.09)
	fx.dust(Vector2(-30, shaft.depth), -0.4, 4)
	fx.dust(Vector2(30, shaft.depth), 0.4, 4)
	tell(&"step", {"leg": progress.leg()})
	changed.emit()


## room null ise Boss kapağı açıldı.
func opened_door(room: W3Room) -> void:
	audio.play("kapi")
	jolt(6.0, 0.4)
	freeze(0.12)
	if room != null:
		var at := Vector2(room.data.side() * 48.0, room.data.floor_y() - 22.0)
		fx.burst(at, Color("cfe6ff"), 46, 240.0, Vector2(room.data.side() * 90.0, -40.0))
		fx.ring(at, room.data.light, 90.0, 0.5)
		tell(&"door", {"id": room.data.id})
	else:
		fx.burst(Vector2(0, W3Progress.HATCH_Y), Color("cfe6ff"), 40, 240.0)
		tell(&"hatch")
	rebuild()
	progress.save()
	changed.emit()


# ---------------------------------------------------------------- parkur olayları

func finished_lap(track: W3Track, detail: Dictionary) -> void:
	audio.play("karisim" if detail.record else "al", 1.0 if detail.record else 1.2)
	jolt(4.0 if detail.record else 2.0, 0.2)
	freeze(0.12 if detail.record else 0.06)
	fx.ring(track.goal - Vector2(0, 24), W3Tracks.MEDAL_TINTS[detail.medal], 80.0, 0.45)
	fx.burst(track.goal - Vector2(0, 24), W3Tracks.MEDAL_TINTS[detail.medal], 34, 230.0)
	fx.pay(track.goal - Vector2(0, 24), W3Progress.rooms()[W3Progress.PARKUR].coin_sheet, 12)
	if detail.first:
		progress.feats["parkur"] = progress.feat("parkur") + 1.0
		var gift: Dictionary = W3Tracks.MOVES[W3Tracks.data(track.index).gift]
		if gift.has("dll") and progress.pocket_ready().size() < progress.pocket_size():
			progress.put_pocket(gift.dll)
	fx.word(track.goal - Vector2(0, 62), "+" + W3Progress.short(detail.paid), track.room.data.coin_tint, 16, 1.2)
	tell(&"lap", detail)
	# Turun damgası önce çıksın, fişinki sıraya girsin.
	if detail.first:
		work("parkur", "yeni")
	work("parkur", "tur")
	if detail.falls == 0:
		work("parkur", "temiz")
	if detail.medal > 0:
		work("parkur", "madalya")
	if detail.record and not detail.first:
		work("parkur", "rekor")
	if detail.first or detail.record:
		progress.save()
	changed.emit()


func found_gold(track: W3Track) -> void:
	progress.golds[track.index] = true
	earn(W3Progress.PARKUR, 40.0)
	work("parkur", "altin")
	audio.play("karisim", 1.4)
	freeze(0.1)
	fx.ring(track.gold, RetroUI.ACCENT_AMBER, 90.0, 0.6)
	fx.burst(track.gold, RetroUI.ACCENT_AMBER, 40, 240.0)
	tell(&"gold", {"id": track.room.data.id, "count": progress.golds.count(true)})
	progress.save()
	changed.emit()


## Kopyanın kafasına basıldı.
func stomped(at: Vector2, kind: int) -> void:
	audio.play("me", 0.6 + 0.12 * kind)
	fx.dust(at - Vector2(0, W3Player.TALL), 0.0, 6)
	fx.word(at - Vector2(0, W3Player.TALL + 14.0), ["KAFAM!", "BEN DE SENİM!", "ORİJİNAL BENİM", "AH (2)", "ŞİKÂYETÇİYİM", "UF_SON.WAV"].pick_random(), RetroUI.TEXT_LIGHT, 9)
	tell(&"stomp", {"kind": kind})
	work("parkur", "kafa")


# ---------------------------------------------------------------- kural kartı

## Odada seçili kural ("" yok).
func pasted(room: W3Room) -> String:
	return arena.rule if room == arena else progress.pastes.get(room.data.id, "")


## Seçilen kural kartı işler. rule "" ise katın seçili kuralı kalkar. add: vardiya arasında üstüne eklenir.
func set_rule(room: W3Room, rule: String, add := false) -> void:
	var id := room.data.id
	if room == arena:
		arena.set_rule(rule)
	elif rule.is_empty():
		progress.pastes.erase(id)
		room.refresh_rules()
	else:
		progress.put_rule(id, rule, add)
		room.refresh_rules()
	if rule.is_empty():
		changed.emit()
		return
	audio.play("yapis")
	jolt(5.0, 0.3)
	if kat == null:
		var at := Vector2(room.data.inward(W3Room.SLOT_AT), room.data.floor_y() - W3Room.WALL_Y)
		fx.ring(at, W3Rules.tint(rule), 130.0, 0.6)
		fx.burst(at, W3Rules.tint(rule), 50, 260.0, Vector2.ZERO, 120.0)
	var fresh := progress.note_mix(id, rule)
	if fresh:
		# İlk bulunuş: 25 avlık para, bir de kalıcı +%5 (W3Progress.global_gain).
		earn(room.index, 25.0 * (1.0 + progress.total("kasif")))
		audio.play("karisim")
	tell(&"pasted", {"id": id, "rule": rule, "fresh": fresh})
	progress.save()
	changed.emit()


## [X]: parkurda Buldok sonraki noktaya taşır.
func strip() -> void:
	if lane != null:
		lane.carry()


func _deny(why: String) -> void:
	audio.play("ret", 1.0, 300)
	tell(&"denied", {"why": why})


# ---------------------------------------------------------------- kamera ve darbe hissi

func freeze(seconds: float) -> void:
	if not quiet:
		_freeze = maxf(_freeze, seconds)


func jolt(strength: float, seconds: float) -> void:
	if quiet or not SettingsManager.get_value(&"shake") or strength < _shake * _shake_left / _shake_full:
		return
	_shake = strength
	_shake_left = seconds
	_shake_full = maxf(0.01, seconds)


func shake_now() -> Vector2:
	return Vector2.from_angle(randf() * TAU) * _shake * _shake_left / _shake_full if _shake_left > 0.0 else Vector2.ZERO


func _aim_camera() -> Vector2:
	var spot := player.position + Vector2(player.face * 26.0, -34.0 + clampf(player.vel.y * 0.16, -20.0, 46.0))
	if here == arena:
		return Vector2(clampf(spot.x * 0.35, -26.0, 26.0), arena.data.area.get_center().y - 8.0 + (spot.y - arena.data.floor_y()) * 0.06)
	if here != null:
		var middle := here.data.area.get_center()
		return Vector2(lerpf(spot.x, middle.x - here.data.side() * 24.0, 0.45), lerpf(spot.y, middle.y + 6.0, 0.62))
	if lane != null:
		# Pist boydan boya görünür: yatayda önüne bakar, dikeyde yumuşak izler.
		var ahead := player.position.x + player.face * 34.0 + clampf(player.vel.x * 0.16, -34.0, 34.0)
		var low := lane.area.end.y - 150.0
		var high := lane.area.position.y + 150.0
		return Vector2(ahead, clampf(player.position.y - 40.0, minf(high, low), maxf(high, low)))
	if player.position.y <= 0.5:
		return Vector2(clampf(spot.x * 0.6, -90.0, 90.0), minf(-92.0, spot.y - 30.0))
	return Vector2(spot.x * 0.4, spot.y + 24.0)


func _move_camera(delta: float) -> void:
	_look = _look.lerp(_aim_camera(), 1.0 - exp(-6.5 * delta))
	_shake_left = maxf(0.0, _shake_left - delta)
	var push := shake_now()
	_camera.position = ((_look + push) * 3.0).round() / 3.0
	view = Rect2(_camera.position - Vector2(320, 180), Vector2(640, 360))
