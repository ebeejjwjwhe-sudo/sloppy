extends Node
## World 3'ün tek bir katını dener. APPDATA "sloppy_sim" içeren bir klasöre yönlendirilmiş olmalı.
##   --headless res://tools/w3_kat_test.tscn -- <id> sim [saniye] [tohum]    robot oynar, en ucuzu alır; dakika başına kazancı ve hedefi yazar
##   --headless res://tools/w3_kat_test.tscn -- <id> hepsi                    her kural, kombo, form ve ucube geliştirme ile 15 sn; hata var mı, geliri ne
##       W3_YALNIZ=form yalnız adında "form" geçenleri, W3_TOHUM=3 başka tohumla dener
##   --headless res://tools/w3_kat_test.tscn -- kuzu eller [gece]              kaynaşmış silahlar, yapıldıkları iki Sv.3 silaha göre ne kadar güçlü (piyango eller, bufe eller, poligon eller: hazır tahtalar, hatlar, tek tek silahlar)
##   --headless res://tools/w3_kat_test.tscn -- <id> hiz                      bir adım kaç ms sürüyor (boş ve dolu)
##       W3_GORDU=maden_ders3 oynatarak öğreten dersi atlar; resimde "kip3" o kipe dek bekler, "+0.4" 0,4 sn sonrasını çeker
##   --headless res://tools/w3_kat_test.tscn -- <id> vardiya [sn] [tohum] [dolu]  robot iş zincirini oynar: her iş kaç saniye, hangisinde takıldı (W3_SONSUZ=1: sonraki sonsuz turlar da)
##   res://tools/w3_kat_test.tscn -- <id> resim <klasör> [saniyeler...] [dolu] gerçek çizimle oynar, o saniyelerde ekran görüntüsü alır; "dolu": bütün geliştirmeler alınmış, "is:<iş>": zincire o işten gir

var _game: W3Game
var _view := SubViewport.new()


func _ready() -> void:
	if not OS.get_environment("APPDATA").contains("sloppy_sim"):
		push_error("Bu araç yalnız deneme klasöründe çalışır.")
		get_tree().quit(1)
		return
	var args := OS.get_cmdline_user_args()
	_guest(args[0])
	match args[1]:
		"sim":
			seed(int(args[3]) if args.size() > 3 else 1)
			_sim(args[0], float(args[2]) if args.size() > 2 else 480.0)
			get_tree().quit()
		"hepsi":
			_all(args[0])
			get_tree().quit()
		"eller":
			if args[0] == "piyango":
				_boards()
			elif args[0] == "bufe":
				_lines()
			elif args[0] == "poligon":
				_guns()
			else:
				_hands(args[0], int(args[2]) if args.size() > 2 else 3)
			get_tree().quit()
		"vardiya":
			seed(int(args[3]) if args.size() > 3 else 1)
			_shifts(args[0], float(args[2]) if args.size() > 2 else 240.0, "dolu" in args)
			get_tree().quit()
		"hiz":
			_speed(args[0])
			get_tree().quit()
		"resim":
			await _shots(args[0], args[2], args.slice(3))
			get_tree().quit()


## Oyuna daha bağlanmamış kat (yalnız dosyası var): denemede son odanın yerine geçer.
func _guest(id: String) -> void:
	if W3Progress.room_index(id) >= 0:
		return
	var data: W3RoomData = W3Progress.rooms()[-1].duplicate()
	data.id = id
	data.rule = ""
	data.title = str(W3Kats.fact(id, "NAME"))
	W3Progress.rooms()[-1] = data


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
	for talk: String in W3Lines.ids():
		p.seen.append(talk)
	p.seen.append("kat_" + id)
	# W3_GORDU: oynatarak öğreten dersler atlansın (ör. maden_ders3).
	for key: String in OS.get_environment("W3_GORDU").split(",", false):
		p.seen.append(key)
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
	var jobs := PackedStringArray()
	var bought := PackedStringArray()
	for second in int(seconds):
		_run(1.0)
		# W3_IZ=1: robot nerede takılıyor?
		if OS.has_environment("W3_IZ") and second % 6 == 0 and _game.kat.has_method("trace"):
			print("%d sn  %s" % [second, _game.kat.trace()])
		for item: Dictionary in W3Progress.job_list(id):
			if p.job_done(id, item) and not Array(jobs).any(func(word: String) -> bool: return word.begins_with(item.id + "@")):
				jobs.append("%s@%d" % [item.id, second])
		if done < 0.0 and p.cleared(at):
			done = second
		for item: Dictionary in W3Kats.board(id):
			while p.buy_row(id, item):
				bought.append("%s@%d" % [item.id, second])
		if (second + 1) % 60 == 0:
			print("%d. dk  kazanç/dk %.0f  hedef sayacı %.0f  dex %d  geliştirme %d" % [(second + 1) / 60, p.earned[at] - last, p.feat(id), p.dex.size(), bought.size()])
			last = p.earned[at]
	print("işler %s   kalan %s" % [", ".join(jobs), ", ".join(W3Progress.job_list(id).filter(func(item: Dictionary) -> bool: return not p.job_done(id, item)).map(func(item: Dictionary) -> String: return "%s %d/%d" % [item.id, p.job_count(id, item.id), item.need]))])
	print("yol %s  alınanlar: %s" % ["%.0f. sn" % done if done >= 0.0 else "TAMAMLANMADI", ", ".join(bought)])


## Kuzu: her hazır el 40 saniyede kaç koyun yatıştırır? Kart seçilmez, sürü aynı hızda gelir.
func _hands(id: String, night: int) -> void:
	var tries: Array[Dictionary] = [{"bicak": 3, "makas": 3}, {"mayin": 3, "yun": 3}, {"kirkma": 3, "menu": 3}, {"kopek": 3, "pencere": 3}]
	for item: Dictionary in W3Kats.fact(id, "DEMOS"):
		for rank in ([1, 3] if not item.id.begins_with("son") else [1]):
			tries.append({item.id: rank})
	for arms in tries:
		if OS.has_environment("W3_YALNIZ") and not str(arms).contains(OS.get_environment("W3_YALNIZ")):
			continue
		var sum := 0.0
		var full := 0.0
		for n in 3:
			seed(n + 1)
			_new_game(id, true)
			var kat: Node2D = _game.kat
			kat.night = night
			kat.time = 34.0
			kat.arms.assign(arms)
			kat.huy.refresh()
			var before := _game.progress.feat(id)
			for i in 60 * 40:
				kat.xp = 0.0
				kat.hp = 60.0
				kat.time = 34.0
				kat.bot(1.0 / 60.0)
				_game.tick_kat(1.0 / 60.0)
				full += kat.herd.size() / 7200.0
			sum += (_game.progress.feat(id) - before) / 3.0
		print("%-34s koyun %4.0f   bekleyen sürü %3.0f" % [arms, sum, full])


## Piyango: her hazır tahta 40 saniyede ne kazanır? Çivi seçilmez, tahta sabittir; geliştirmeler yarı dolu.
func _boards() -> void:
	for what: String in ["", "el", "evrim"] + W3Kats.fact("piyango", "DEMOS").map(func(item: Dictionary) -> String: return item.id):
		if OS.has_environment("W3_YALNIZ") and what not in OS.get_environment("W3_YALNIZ").split(","):
			continue
		var sum := 0.0
		var hands := 0.0
		for n in 4:
			seed(n + 1)
			_new_game("piyango", true)
			var p := _game.progress
			for item: Dictionary in W3Kats.fact("piyango", "BOARD"):
				if item.get("kind", "") != "u":
					p.boards["piyango:" + item.id] = int(item.most) / 2
			var kat: Node2D = _game.kat
			# İlk buluş ödülleri ölçüme karışmasın.
			for item: Dictionary in W3Kats.fact("piyango", "DEX"):
				p.dex["piyango:" + item.id] = 1
			if what != "":
				kat.demo(what)
			var before := p.earned[W3Progress.room_index("piyango")]
			for i in 60 * 40:
				kat._craft = 0
				kat.bot(1.0 / 60.0)
				_game.tick_kat(1.0 / 60.0)
			sum += (p.earned[W3Progress.room_index("piyango")] - before) / 4.0
			hands += kat.el.hands / 4.0
		print("%-14s kazanç %6.0f   el %4.0f" % ["(başlangıç)" if what == "" else what, sum, hands])


## Büfe: her hazır hat 40 saniyede ne kazanır? Kargo gelmez, aletler büyümez; geliştirmeler yarı dolu.
func _lines() -> void:
	for what: String in ["-", "", "sira"] + W3Kats.fact("bufe", "DEMOS").map(func(item: Dictionary) -> String: return item.id):
		var sum := 0.0
		var plates := 0.0
		for n in 4:
			seed(n + 1)
			_new_game("bufe", true)
			var p := _game.progress
			for item: Dictionary in W3Kats.fact("bufe", "BOARD"):
				if item.get("kind", "") != "u":
					p.boards["bufe:" + item.id] = int(item.most) / 2
			# İlk buluş ödülleri ölçüme karışmasın.
			for item: Dictionary in W3Kats.fact("bufe", "DEX"):
				p.dex["bufe:" + item.id] = 1
			var kat: Node2D = _game.kat
			if what == "-":
				for i in 5:
					kat.hat.line[i] = {}
			elif what != "":
				kat.demo(what)
			var before := p.earned[W3Progress.room_index("bufe")]
			for i in 60 * 40:
				kat.hat.till = 99
				kat.hat.boxes = 0
				for tool: Dictionary in kat.hat.line:
					if not tool.is_empty():
						tool.xp = 0
				kat.bot(1.0 / 60.0)
				_game.tick_kat(1.0 / 60.0)
			sum += (p.earned[W3Progress.room_index("bufe")] - before) / 4.0
			plates += kat.hat.landed / 4.0
		print("%-14s kazanç %6.0f   tabak %4.0f" % [{"": "(başlangıç)", "-": "(aletsiz)"}.get(what, what), sum, plates])


## Poligon: her silah tek başına 40 saniyede kaç slop devirir? Balon inmez, silah büyümez; geliştirmeler yarı dolu, dalga sabit.
func _guns() -> void:
	const Dolap := preload("res://scripts/w3/kat/w3_poligon_dolap.gd")
	var tries: Array = []
	for kind: String in Dolap.GUNS:
		tries.append([kind, 1, false])
	for kind: String in Dolap.GUNS:
		tries.append([kind, 3, true])
	for kind: String in Dolap.MIXES.keys() + Dolap.LASTS.keys():
		tries.append([kind, 2, false])
	for row: Array in tries:
		if OS.has_environment("W3_YALNIZ") and row[0] not in OS.get_environment("W3_YALNIZ").split(","):
			continue
		var sum := 0.0
		var kills := 0.0
		for n in 4:
			seed(n + 1)
			_new_game("poligon", true)
			var p := _game.progress
			for item: Dictionary in W3Kats.fact("poligon", "BOARD"):
				if item.get("kind", "") != "u":
					p.boards["poligon:" + item.id] = int(item.most) / 2
			# İlk buluş ödülleri ölçüme karışmasın.
			for item: Dictionary in W3Kats.fact("poligon", "DEX"):
				p.dex["poligon:" + item.id] = 1
			var kat: Node2D = _game.kat
			kat.dolap._started = true
			kat.dolap._seen_lv = 99
			var before := p.earned[W3Progress.room_index("poligon")]
			var count := p.feat("poligon")
			for i in 60 * 40:
				kat.dolap.belt.assign([Dolap.make(row[0], row[1], row[2]), {}, {}])
				kat.dolap.held = 0
				kat.dolap.boxes = 0
				if OS.has_environment("W3_OZELSIZ"):
					kat.dolap.mag.clear()
				kat.wave = 9
				kat.bot(1.0 / 60.0)
				_game.tick_kat(1.0 / 60.0)
			sum += (p.earned[W3Progress.room_index("poligon")] - before) / 4.0
			kills += (p.feat("poligon") - count) / 4.0
		print("%-16s Sv.%d%s kazanç %6.0f   slop %4.0f" % [row[0], row[1], "!" if row[2] else " ", sum, kills])


func _shift_step(event: StringName, detail: Dictionary, id: String, log: Array[String]) -> void:
	var v := _game.vardiya
	match event:
		&"goal_done":
			var what := "ısınma" if detail.warm else str(v.goal.job)
			log.append("%s %.0f" % [what, v.spent] if detail.won else "%s KALDI(%.0f sn %.0f/%.0f)" % [what, v.spent, detail.have, detail.need])
			# Sonuç penceresindeki oyuncu gibi: parası yeten en ucuz üç şeyi alır.
			for i in 3:
				var able := W3Kats.board(id).filter(func(item: Dictionary) -> bool: return _game.progress.row_shown(id, item) and _game.progress.row_cost(id, item) <= _game.progress.wallet[W3Progress.room_index(id)])
				if able.is_empty():
					break
				able.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _game.progress.row_cost(id, a) < _game.progress.row_cost(id, b))
				_game.progress.buy_row(id, able[0])
				_game.bought(id, able[0])
		&"pick_rule":
			_game.set_rule(v.kat.room, _game.progress.rule_cards(id)[0])
			v.chosen()
		&"shift_done":
			log.append("| %d:%.0f" % [detail.turn, v.spent])
			var more := _game.progress.rule_cards(id, true)
			if not more.is_empty():
				_game.set_rule(v.kat.room, more[0], true)
			v.chosen()
		&"shift_fail":
			log.append("| %d:BİTTİ(%.0f/%.0f %s)" % [detail.turn, v.have, v.need, v.goal.job])
			v.chosen()


## Vardiya: robot önce yedi işin zincirini, sonra sonsuz vardiyayı oynar. Her iş ve tur kaç saniye sürdü, nerede kaldı?
func _shifts(id: String, seconds: float, full: bool) -> void:
	_new_game(id, true)
	if full:
		_fill(id)
	var log: Array[String] = []
	var v := _game.vardiya
	_game.happened.connect(_shift_step.bind(id, log))
	v.auto = true
	v.arrive(_game.kat)
	var road := 0.0
	var sheet := 0.0
	for second in int(seconds):
		_run(1.0)
		if OS.has_environment("W3_IZ") and second % 6 == 0:
			print("%d sn  %s %.1f/%.1f  %s" % [second, v.goal.get("job", ""), v.have, v.need, _game.kat.trace() if _game.kat.has_method("trace") else ""])
		if road == 0.0 and _game.progress.cleared(W3Progress.room_index(id)):
			road = second
		if not v.chain:
			sheet = second
			if not OS.has_environment("W3_SONSUZ"):
				break
	print("%-9s yol %3.0f sn  fiş %3.0f sn  %s%s" % [id, road, sheet, "  ".join(log), "  !! şimdi: %s %.1f/%.1f" % [v.goal.job, v.have, v.need] if v.chain else ""])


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
		if OS.has_environment("W3_YALNIZ") and not trial.name.contains(OS.get_environment("W3_YALNIZ")):
			continue
		seed(int(OS.get_environment("W3_TOHUM")) if OS.has_environment("W3_TOHUM") else 7)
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


## Her şey açıkken bir adım kaç ms sürüyor? (60 karede bütçe 16,6 ms, çizim de bunun içinde.)
func _speed(id: String) -> void:
	# Oyunda kayıt açılırken bütün katların kodu yüklenir; ölçüme karışmasın.
	for data in W3Progress.rooms():
		W3Kats.fact(data.id, "NAME")
	for full: bool in [false, true]:
		_new_game(id, true)
		if full:
			_fill(id)
		# "hiz cosku": fiş dolu, coşkunun son iki dalgası hiç bitmez.
		var mad := "cosku" in OS.get_cmdline_user_args()
		if mad:
			for item: Dictionary in W3Progress.job_list(id).slice(0, 5):
				_game.work(id, item.id, 9999.0)
		var times: Array[float] = []
		for i in 3600:
			if mad and _game.cosku._count >= 6:
				_game.cosku.left = 9.0
				_game.cosku._count = 4
			_game.kat.bot(1.0 / 60.0)
			var from := Time.get_ticks_usec()
			_game.tick_kat(1.0 / 60.0)
			times.append((Time.get_ticks_usec() - from) / 1000.0)
		times.sort()
		print("%s  orta %.2f ms  %%99 %.2f ms  en uzun %.2f ms" % ["dolu" if full else "boş", times[1800], times[3564], times[-1]])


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
	# Arayüzün saati de oyunla birlikte ilerlesin: araç oyunu gerçek zamandan hızlı sürer.
	var hud := _game.find_children("*", "CanvasLayer", true, false).filter(func(node: Node) -> bool: return node.get_script() != null and (node.get_script() as Script).resource_path.ends_with("w3_hud_ui.gd"))
	for node: Node in hud:
		node.set_process(false)
	if "dolu" in times:
		_fill(id)
	var spent := 0.0
	for word: String in times:
		if word == "dolu":
			continue
		# "olay:gece": katın o olayını hemen başlat (sonraki sözcük ne kadar bekleneceğidir).
		if word.begins_with("olay:"):
			for item: Dictionary in _game.kat.get("EVENTS"):
				if item.id == word.trim_prefix("olay:"):
					_game.kat.call("_start_event", item)
			continue
		# "tarif:son": F2 panelindeki hazır el.
		if word.begins_with("tarif:"):
			_game.kat.call("demo", word.trim_prefix("tarif:"))
			continue
		# "is:birinci": iş zincirine o işten gir, robot oynasın.
		if word.begins_with("is:"):
			for item: Dictionary in W3Progress.job_list(id):
				if item.id == word.trim_prefix("is:"):
					break
				_game.progress.jobs[id + ":" + str(item.id)] = float(item.need)
			_game.progress.wild.append(id)
			_game.progress.seen.append_array(["izle_" + id, "isin_" + id])
			_game.vardiya.auto = true
			_game.vardiya.arrive(_game.kat)
			continue
		# "cosku": geçiş fişinin ilk beş işini bitirir, kat hazır olunca coşar; "cosku-son": coşkunun son anına atla.
		if word == "cosku":
			for item: Dictionary in W3Progress.job_list(id).slice(0, 5):
				_game.work(id, item.id, 999.0)
			continue
		if word == "cosku-son":
			_game.cosku.left = minf(_game.cosku.left, 0.6)
			continue
		# "kur:_plug=true": katın bir değişkenini değiştir.
		if word.begins_with("kur:"):
			_game.kat.set(word.get_slice("=", 0).trim_prefix("kur:"), str_to_var(word.get_slice("=", 1)))
			continue
		# "kip3": kat o kipe girene dek oynat; "+0.4": şu andan 0.4 sn sonrası.
		var till := float(word)
		if word.begins_with("+"):
			till = spent + float(word)
		elif word.begins_with("kip"):
			till = spent + 90.0
		while spent < till and not (word.begins_with("kip") and int(_game.kat.get("_mode")) == int(word.substr(3))):
			_game.kat.bot(1.0 / 60.0)
			_game.tick_kat(1.0 / 60.0)
			for node: Node in hud:
				node._process(1.0 / 60.0)
			spent += 1.0 / 60.0
			if int(spent * 60.0) % 20 == 0:
				await get_tree().process_frame
		for i in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_view.get_texture().get_image().save_png("%s/%s_%s%s.png" % [folder, id, word if word.is_valid_float() and not word.begins_with("+") else "%.2f" % spent, "_dolu" if "dolu" in times else ""])
	if "tezgah" in OS.get_environment("W3_EK"):
		_game.progress.wallet[_game.kat.index] = 300.0
		_game.open_shop()
		for i in 20:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_view.get_texture().get_image().save_png("%s/%s_tezgah.png" % [folder, id])
