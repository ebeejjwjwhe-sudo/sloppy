extends Node
## World 3'ün tek bir katını dener. APPDATA "sloppy_sim" içeren bir klasöre yönlendirilmiş olmalı.
##   --headless res://tools/w3_kat_test.tscn -- <id> sim [saniye] [tohum]    robot oynar, en ucuzu alır; dakika başına kazancı ve hedefi yazar
##   --headless res://tools/w3_kat_test.tscn -- <id> hepsi                    her kural, kombo, form ve ucube geliştirme ile 15 sn; hata var mı, geliri ne
##   res://tools/w3_kat_test.tscn -- <id> resim <klasör> [saniyeler...] [dolu] gerçek çizimle oynar, o saniyelerde ekran görüntüsü alır; "dolu": bütün geliştirmeler alınmış

var _game: W3Game
var _view := SubViewport.new()


func _ready() -> void:
	if not OS.get_environment("APPDATA").contains("sloppy_sim"):
		push_error("Bu araç yalnız deneme klasöründe çalışır.")
		get_tree().quit(1)
		return
	var args := OS.get_cmdline_user_args()
	match args[1]:
		"sim":
			seed(int(args[3]) if args.size() > 3 else 1)
			_sim(args[0], float(args[2]) if args.size() > 2 else 480.0)
			get_tree().quit()
		"hepsi":
			_all(args[0])
			get_tree().quit()
		"resim":
			await _shots(args[0], args[2], args.slice(3))
			get_tree().quit()


func _new_game(id: String, quiet: bool) -> W3Game:
	if _game != null:
		_game.free()
	_game = W3Game.new()
	_game.quiet = quiet
	var p := W3Progress.new()
	p.on_disk = false
	p.opened = W3Progress.COINS
	p.hatch_open = true
	p.boss_wins = 1
	p.met_baki = true
	p.memories = 60.0
	for talk: String in W3Lines.TALKS.keys() + W3Lines.LESSONS.keys():
		p.seen.append(talk)
	_game.progress = p
	(self if quiet else _view).add_child(_game)
	_game.enter_kat(_game.rooms[W3Progress.room_index(id)])
	return _game


func _fill(id: String, but := "") -> void:
	for item: Dictionary in W3Kats.fact(id, "BOARD"):
		if item.id != but:
			_game.progress.boards[id + ":" + item.id] = int(item.most)
	# Katlar arası kombolar da açılsın.
	for item: Dictionary in W3Kats.fact(id, "COMBOS"):
		for part: String in [item.a, item.b]:
			if ":" in part:
				_game.progress.boards[part] = 1


func _run(seconds: float) -> void:
	for i in int(seconds * 60.0):
		_game.kat.bot(1.0 / 60.0)
		_game.tick_kat(1.0 / 60.0)


## Boss ödülü ve alt kat çarpanı olmadan, yalnız bu katın kendi büyümesi ölçülür.
func _sim(id: String, seconds: float) -> void:
	_new_game(id, true)
	_game.progress.boss_wins = 0
	var at := W3Progress.room_index(id)
	var p := _game.progress
	var last := 0.0
	var done := -1.0
	var bought := PackedStringArray()
	for second in int(seconds):
		_run(1.0)
		if done < 0.0 and p.cleared(at):
			done = second
		for item: Dictionary in W3Kats.board(id):
			while p.buy_row(id, item):
				bought.append("%s@%d" % [item.id, second])
		if (second + 1) % 60 == 0:
			print("%d. dk  kazanç/dk %.0f  hedef sayacı %.0f  dex %d  geliştirme %d" % [(second + 1) / 60, p.earned[at] - last, p.feat(id), p.dex.size(), bought.size()])
			last = p.earned[at]
	print("hedef %s  alınanlar: %s" % ["%.0f. sn" % done if done >= 0.0 else "TAMAMLANMADI", ", ".join(bought)])


func _all(id: String) -> void:
	var at := W3Progress.room_index(id)
	var tries: Array[Dictionary] = [{"name": "boş"}]
	for rule: String in W3Rules.LIST:
		tries.append({"name": "kural " + rule, "rule": rule})
	for form: String in W3Forms.LIST:
		tries.append({"name": "form " + form, "form": form, "full": true})
	for item: Dictionary in W3Kats.fact(id, "BOARD"):
		tries.append({"name": "yalnız " + item.id, "one": item.id})
	tries.append({"name": "hepsi dolu", "full": true})
	for trial in tries:
		seed(7)
		_new_game(id, true)
		var p := _game.progress
		if trial.has("rule") and trial.rule != _game.rooms[at].data.rule:
			p.pastes[id] = trial.rule
			_game.rooms[at].refresh_rules()
		p.form = trial.get("form", "")
		if trial.get("full", false):
			_fill(id)
		if trial.has("one"):
			p.boards[id + ":" + trial.one] = int(W3Kats.row(id, trial.one).most)
		_run(40.0)
		print("%-26s 40 sn kazanç %.0f  hedef sayacı %.0f" % [trial.name, p.earned[at], p.feat(id)])


func _shots(id: String, folder: String, times: Array) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	_view.size = Vector2i(1280, 720)
	_view.size_2d_override = Vector2i(640, 360)
	_view.size_2d_override_stretch = true
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(_view)
	_new_game(id, false)
	_game.set_process(false)
	if "dolu" in times:
		_fill(id)
	var spent := 0.0
	for word: String in times:
		if word == "dolu":
			continue
		while spent < float(word):
			_game.kat.bot(1.0 / 60.0)
			_game.tick_kat(1.0 / 60.0)
			spent += 1.0 / 60.0
			if int(spent * 60.0) % 20 == 0:
				await get_tree().process_frame
		for i in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_view.get_texture().get_image().save_png("%s/%s_%s%s.png" % [folder, id, word, "_dolu" if "dolu" in times else ""])
	if "tezgah" in OS.get_environment("W3_EK"):
		_game.progress.wallet[_game.kat.index] = 300.0
		_game.open_shop()
		for i in 20:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_view.get_texture().get_image().save_png("%s/%s_tezgah.png" % [folder, id])
