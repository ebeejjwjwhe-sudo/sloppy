extends "res://scripts/menu_ui.gd"
## World 2'nin F1 deneme paneli. World 1 paneliyle aynı kilide bakar (AdminLock).

const Lock := preload("res://scripts/admin_lock_ui.gd")

var game: TdGame
var _stats: Label
## OLAY BAŞLAT'ın açtığı pencere: bütün diyar olayları.
var _events: Array[CanvasItem] = []


func _ready() -> void:
	layer = 100
	hide()
	var bar := RetroUI.dress_window(_panel(Rect2(150, 60, 340, 260), RetroUI.make_window_style()), "WORLD 2 DENEME PANELİ", true)
	RetroUI.close_button(bar).pressed.connect(close)
	var actions := [
		["+1K HURDA", func() -> void: game.progress.scrap += 1000], ["HURDA x10", func() -> void: game.progress.scrap = maxf(1000.0, game.progress.scrap * 10.0)],
		["+10 ÇİP", func() -> void: game.progress.chips += 10], ["DİYAR AÇ", _open_board],
		["BÜTÜN KARTLAR", _all_cards], ["KAYDI SIFIRLA", _wipe],
		["+3 VİNÇ", _more_floors], ["DALGAYI SİL", _clear_wave],
		["SON DALGA", func() -> void: game.wave = TdGame.WAVES - 1], ["ISI SIFIRLA", func() -> void: game.heat = 0.0],
		["TURU KAZAN", func() -> void: _end(true)], ["MAVİ EKRAN", func() -> void: _end(false)],
		["WORLD 1'E DÖN", _world1], ["OLAY BAŞLAT", _event],
	]
	for i in actions.size():
		var action: Callable = actions[i][1]
		_button(actions[i][0], Rect2(162 + (i % 2) * 160, 84 + (i / 2) * 28, 154, 25), func() -> void:
			action.call()
			game.refresh()
			if action != _event:
				_sync(), PLAIN, 10)
	_stats = _label("", Rect2(162, 284, 316, 28), 9, INK)
	_build_events()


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
	_show_events(false)
	hide()
	GameManager.is_admin_open = false
	game.progress.save()


func _sync() -> void:
	var p := game.progress
	_stats.text = "Tur %d   /   %d dk   /   %d slop   /   prompt x%.1f   /   en yüksek %d kat" % [p.runs, int(p.seconds / 60.0), p.kills, p.mult("hasar"), p.tallest]


# Ertelenir: düğme işi bitmeden sahne silinmesin.
func _world1() -> void:
	close()
	GameManager.open_chapter.call_deferred(GameManager.CHAPTER_1)


# Tur dışında olay başlamaz: önce tur açılır.
func _event() -> void:
	if game.phase != TdGame.Phase.PLAY:
		_stats.text = "Önce bir tur başlat, sonra olay seç."
		return
	_show_events(true)


func _build_events() -> void:
	var from := get_child_count()
	var bar := RetroUI.dress_window(_panel(Rect2(96, 34, 448, 292), RetroUI.make_window_style()), "OLAY SEÇ", true)
	RetroUI.close_button(bar).pressed.connect(_show_events.bind(false))
	var pool := TdProgress.pool("events")
	for i in pool.size():
		var about: TdEventData = pool[i]
		var button := _button("%s %s" % ["*" if about.board < 0 else str(about.board + 1), about.title], Rect2(106 + (i % 3) * 144, 60 + (i / 3) * 28, 140, 25), func() -> void:
			close()
			game.start_event(about.id), PLAIN, 8)
		button.clip_text = true
	for i in range(from, get_child_count()):
		_events.append(get_child(i))
	_show_events(false)


func _show_events(on: bool) -> void:
	for item in _events:
		item.visible = on


func _open_board() -> void:
	game.progress.cleared = mini(game.progress.cleared + 1, TdProgress.pool("boards").size())
	if game.phase == TdGame.Phase.HUB:
		game.select_board(game.progress.last_board())


func _all_cards() -> void:
	for data: UpgradeData in TdProgress.pool("cards"):
		if data.min_prestige <= game.progress.cleared:
			game.progress.levels[data.id] = data.max_level
	game.progress.recount()


func _more_floors() -> void:
	if game.phase == TdGame.Phase.PLAY:
		game.picks += 3
		game._call_crane()


func _wipe() -> void:
	if game.phase == TdGame.Phase.HUB:
		game.progress.restore({})
		game.select_board(0)


func _clear_wave() -> void:
	for foe in game.enemies.duplicate():
		game.hit(foe, foe.max_hp * 40.0)


func _end(won: bool) -> void:
	if game.phase == TdGame.Phase.PLAY:
		game._finish(won)
