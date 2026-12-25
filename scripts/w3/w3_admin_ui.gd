extends "res://scripts/menu_ui.gd"
## World 3'ün F1 deneme paneli. Öbür panellerle aynı kilide bakar (AdminLock).

const Lock := preload("res://scripts/admin_lock_ui.gd")

var game: W3Game
var _stats: Label


func _ready() -> void:
	layer = 100
	hide()
	var bar := RetroUI.dress_window(_panel(Rect2(150, 46, 340, 304), RetroUI.make_window_style()), "WORLD 3 DENEME PANELİ", true)
	RetroUI.close_button(bar).pressed.connect(close)
	var actions := [
		["HER PARADAN +500", _pay.bind(500.0)], ["PARALAR x10", _times], ["SIRADAKİ KAPI", _next_door], ["BÜTÜN ODALAR", _all_rooms],
		["BOSS KAPAĞI", _hatch], ["BOSS'U BAŞLAT", _fight], ["KURAL VER", _rule], ["BÜTÜN KARIŞIMLAR", _mixes],
		["BÜTÜN KARTLAR", _all_cards], ["YAVRU +1 (her oda)", _pups], ["BOSS'U YEN", _win], ["ALTIN KISAYOL", _gold],
		["PARKURLARI BİTİR", _laps], ["KOPYA +1 (her oda)", _clones], ["KAYDI SIFIRLA", _wipe], ["WORLD 1'E DÖN", _world1],
		["BAŞYAPIT'I BAŞLAT", _master],
	]
	for i in actions.size():
		var action: Callable = actions[i][1]
		_button(actions[i][0], Rect2(162 + (i % 2) * 160, 70 + (i / 2) * 26, 154, 24), func() -> void:
			action.call()
			game.rebuild()
			game.changed.emit()
			_sync(), PLAIN, 10)
	_stats = _label("", Rect2(162, 305, 316, 40), 9, INK)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1 and Lock.unlocked:
		get_viewport().set_input_as_handled()
		if visible:
			close()
		else:
			show()
			GameManager.is_admin_open = true
			_sync()


func close() -> void:
	hide()
	GameManager.is_admin_open = false
	game.progress.save()


func _sync() -> void:
	var p := game.progress
	_stats.text = "%d dk  /  %d av  /  hasar %.1f  /  oda %d  /  basamak %d  /  karışım %d\npanoda: %s" % [int(p.seconds / 60.0), p.kills, p.damage(), p.opened, p.steps, p.found.size(), p.carried if p.carried != "" else "boş"]


func _pay(amount: float) -> void:
	for i in W3Progress.COINS:
		game.progress.gain(i, amount)


func _times() -> void:
	for i in W3Progress.COINS:
		game.progress.wallet[i] = maxf(100.0, game.progress.wallet[i] * 10.0)


func _steps_to(rooms: int) -> void:
	var count := 0
	for i in rooms:
		count += W3Progress.leg_steps(i)
	game.progress.steps = maxi(game.progress.steps, count)


func _next_door() -> void:
	var room := game.shaft.next_door()
	if room == null:
		return
	_steps_to(game.progress.opened)
	game.progress.opened += 1
	game.shaft.opening[room.index] = 0.0


func _all_rooms() -> void:
	while game.shaft.next_door() != null:
		_next_door()
	# İkinci kuyu Boss yenilmiş sayılarak açılır.
	if game.progress.hatch_next():
		_steps_to(W3Progress.HATCH_ROOMS)
		game.progress.hatch_open = true
	if game.progress.boss_wins == 0:
		game.progress.boss_wins = 1
	while game.shaft.next_door() != null:
		_next_door()


func _hatch() -> void:
	while game.progress.opened < W3Progress.HATCH_ROOMS:
		_next_door()
	_steps_to(W3Progress.HATCH_ROOMS)
	game.progress.hatch_open = true
	game.rebuild()
	game.player.position = Vector2(-160, W3Arena.info().floor_y())
	game.player.climbing = false


func _fight() -> void:
	if game.boss == null:
		_hatch()
		game.arena.start()


func _master() -> void:
	if game.boss != null:
		return
	while game.progress.opened < W3Progress.MASTER_LEG + 1:
		if game.progress.opened == W3Progress.HATCH_ROOMS:
			_hatch()
			game.progress.boss_wins = maxi(1, game.progress.boss_wins)
		_next_door()
	game.progress.steps = maxi(game.progress.steps, W3Progress.steps_above(W3Progress.MASTER_LEG) + W3Progress.MASTER_STEP)
	game.shaft.depth = game.shaft.target()
	game.rebuild()
	game.player.position = Vector2(game.atelier.data.inward(200.0), game.atelier.data.floor_y())
	game.player.climbing = false
	game._find_room()
	game.atelier.start()


func _rule() -> void:
	var ids := W3Rules.LIST.keys()
	game.progress.carried = ids[(ids.find(game.progress.carried) + 1) % ids.size()]


func _mixes() -> void:
	game.progress.found.assign(W3Rules.MIXES.keys())


func _all_cards() -> void:
	for card in W3Progress.cards():
		game.progress.levels[card.id] = card.max_level
	game.progress.recount()


func _pups() -> void:
	for i in W3Progress.COINS:
		game.progress.pups[i] = mini(W3Progress.MOST_PUPS, game.progress.pups[i] + 1)


## Kaydı olmayan parkura düz bir koşu yazar: kopyalar görünsün.
func _laps() -> void:
	for i in W3Progress.COINS:
		if game.progress.laps[i] == 0:
			game.progress.laps[i] = 1
			game.progress.best[i] = W3Tracks.data(i).times[0]


func _clones() -> void:
	for i in W3Progress.COINS:
		game.progress.clones[i] = mini(W3Tracks.MOST_COPIES - 1, game.progress.clones[i] + 1)


func _win() -> void:
	if game.boss != null:
		game.boss.move = W3Boss.Move.REST
		game.boss.rage = true
		game.boss.hurt(game.boss.max_hp * 2.0, Vector2.UP)


func _gold() -> void:
	game.rooms[0].add_prey("altin", Vector2(game.rooms[0].rand_x(), game.rooms[0].data.floor_y()))


func _wipe() -> void:
	game.progress.restore({})
	game.shaft.depth = game.shaft.target()
	for room in game.rooms:
		room.refresh_rules()
	game.player.position = Vector2.ZERO


# Ertelenir: düğme işi bitmeden sahne silinmesin.
func _world1() -> void:
	close()
	GameManager.open_chapter.call_deferred(GameManager.CHAPTER_1)