extends "res://scripts/menu_ui.gd"
## F2: Bittekin'in her sahnesini, konusunu ve harita olayını tek tuşla izletir. Admin kodu girilince açılır (admin_lock_ui.gd).
## guide ve visit world_scene.gd'den verilir.

const AdminLock := preload("res://scripts/admin_lock_ui.gd")
const Lines := preload("res://scripts/bittekin_lines.gd")
const Flashback := preload("res://scripts/bittekin_flashback.gd")
const VISITS := [["Hiz buffi", "hiz"], ["Guc buffi", "guc"], ["Sumuk mayini", "sumuk"], ["Yara bandi", "yara"], ["Hapsirik (Byte)", "hapsirik"], ["LOCK IN KATLIAM", "kiyim"]]

var guide: CanvasLayer
var visit: Node2D


func _ready() -> void:
	layer = 101
	hide()
	var shade := ColorRect.new()
	shade.color = Color(RetroUI.BG_CRT, 0.8)
	_place(shade, Rect2(0, 0, 640, 360))
	var bar := RetroUI.dress_window(_panel(Rect2(14, 10, 612, 340), RetroUI.make_window_style()), "BİTTEKİN SİNEMASI  [F2]", true)
	RetroUI.close_button(bar).pressed.connect(close)
	_column("ESKI HAYATI", 26)
	_item("ACILIS FILMI", 26, 60, _opening)
	var y := 85
	for id: String in Flashback.FILMS:
		_item(Flashback.FILMS[id].title, 26, y, _film.bind([id]))
		y += 25
	_item("HEPSINI SIRAYLA IZLE", 26, y + 4, _film.bind(Flashback.FILMS.keys()), AMBER)
	_column("ANLATTIKLARI", 226)
	y = 60
	for id: String in Lines.TOPICS:
		_item(Lines.TOPICS[id].band, 226, y, _topic.bind(id))
		y += 25
	_column("HARITA ZIYARETI", 426)
	y = 60
	for item: Array in VISITS:
		_item(item[0], 426, y, _visit.bind(item[1]), RED if item[1] == "kiyim" else PLAIN)
		y += 25
	_item("EKRANI 100 PARCAYA BOL", 426, y + 8, _shatter, RED)
	_item("Cikista dalga gecme", 426, y + 33, _taunt)
	_item("Boss zorlugunu ac (3+5)", 426, y + 58, _ease)
	_item("Anlattiklarini unuttur", 426, y + 83, func() -> void: GameManager.debug_replay_guide(); close())


func _column(caption: String, x: int) -> void:
	_label(caption, Rect2(x, 36, 188, 18), 11, RetroUI.PEN_GOLD)


func _item(caption: String, x: int, y: int, action: Callable, accent := PLAIN) -> void:
	var button := _button(caption, Rect2(x, y, 188, 22), action, accent, 9)
	button.focus_mode = Control.FOCUS_NONE
	button.clip_text = true


func _input(event: InputEvent) -> void:
	if not AdminLock.unlocked or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_F2:
		get_viewport().set_input_as_handled()
		if visible:
			close()
		elif not guide._shatter.active and visit._cut < 0.0 and not GameManager.is_admin_open and not get_tree().paused:
			show()
			GameManager.is_admin_open = true
	elif visible and event.is_action(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _exit_tree() -> void:
	if visible:
		GameManager.is_admin_open = false


func close() -> void:
	hide()
	GameManager.is_admin_open = false


func _film(ids: Array) -> void:
	close()
	guide.watch(ids)


# Açılış filmi ana menüdeki gibi duraklamış oyunun üstünde oynar.
func _opening() -> void:
	close()
	var film := get_parent().get_node("OpeningFilm")
	get_tree().paused = true
	film.finished.connect(func() -> void: get_tree().paused = false, CONNECT_ONE_SHOT)
	film.play()


func _topic(id: String) -> void:
	close()
	guide.present(id, true)


func _shatter() -> void:
	close()
	guide.smash()


# Haritada değilse tur açar; katliamda kesecek birileri olsun diye böcek de çağırır.
func _visit(gift: String) -> void:
	close()
	guide.cancel()
	if GameManager.victory_open or GameManager.boss_active:
		return
	GameManager.start_run()
	var spawner := get_tree().get_first_node_in_group(CockroachSpawner.GROUP) as CockroachSpawner
	if spawner != null and gift in ["kiyim", "sumuk"]:
		for i in 6:
			spawner._spawn((i % 4) as Cockroach.Type, Vector2(80 + i * 96, 90 + 34 * (i % 3)))
	visit.summon(gift)


func _taunt() -> void:
	close()
	if GameManager.run_state == GameManager.RunState.ACTIVE:
		GameManager.end_run("manual")
	else:
		guide.heckle()


func _ease() -> void:
	GameManager.boss_ease_unlocked = 2
	GameManager.save_game()
	close()
