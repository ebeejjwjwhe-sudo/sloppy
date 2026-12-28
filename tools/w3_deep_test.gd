extends Node
## Derin Boss'ları (W3KatBoss) dener. APPDATA "sloppy_sim" içeren bir klasöre yönlendirilmiş olmalı.
##   --headless res://tools/w3_deep_test.tscn -- <id> bot [sayı] [tohum] [silah gücü]      robot baştan sona dövüşür: süre, darbe, formlar, kullanılan şekiller
##   --headless res://tools/w3_deep_test.tscn -- <id> kural                    basyapit, duzelt, acik ya da kus: Boss'un kuralları tek tek
##   res://tools/w3_deep_test.tscn -- basyapit canli                           gerçek fare olaylarıyla beş şekli çizer (oyun kendi hızında işler)
##   res://tools/w3_deep_test.tscn -- <id> resim <klasör> <sahne...>           sahne: saldırı adı, "form0-2", "ders", "ara", "son", "oda"; "adı+2.5" o kadar sn sonra çeker

const STEP := 1.0 / 60.0
const LIMIT := 480.0

var _game: W3Game
var _view := SubViewport.new()
var _passed := 0
var _failed := 0


func _ready() -> void:
	if not OS.get_environment("APPDATA").contains("sloppy_sim"):
		push_error("Bu araç yalnız deneme klasöründe çalışır.")
		get_tree().quit(1)
		return
	var args := OS.get_cmdline_user_args()
	match args[1]:
		"bot":
			_bot(args[0], int(args[2]) if args.size() > 2 else 3, int(args[3]) if args.size() > 3 else 1, float(args[4]) if args.size() > 4 else 1.0)
			get_tree().quit()
		"kural":
			if args[0] == "duzelt":
				_rules_duzelt()
			elif args[0] == "acik":
				_rules_acik()
			elif args[0] == "kus":
				_rules_kus()
			else:
				_rules()
			print("SONUÇ: %d geçti, %d kaldı" % [_passed, _failed])
			get_tree().quit(1 if _failed > 0 else 0)
		"canli":
			if args[0] == "duzelt":
				await _live_duzelt()
			elif args[0] == "acik":
				await _live_acik()
			elif args[0] == "kus":
				await _live_kus()
			else:
				await _live(args[0])
			print("SONUÇ: %d geçti, %d kaldı" % [_passed, _failed])
			get_tree().quit(1 if _failed > 0 else 0)
		"resim":
			await _shots(args[0], args[2], args.slice(3))
			get_tree().quit()


func check(ok: bool, title: String) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("  KALDI: ", title)


func _new_game(id: String, quiet: bool, page := 0, lesson := false) -> W3KatBoss:
	if _game != null:
		_game.free()
	var p := W3Progress.new()
	p.on_disk = false
	p.opened = W3Progress.COINS
	p.hatch_open = true
	p.boss_wins = 1
	p.steps = W3Progress.all_steps()
	for talk: String in W3Lines.ids():
		p.seen.append(talk)
	if not lesson:
		p.seen.append("boss_" + id)
	_game = W3Game.new()
	_game.quiet = quiet
	_game.progress = p
	(self if quiet else _view).add_child(_game)
	_game.set_process(false)
	_game.enter_boss(id, page)
	return _game.kat as W3KatBoss


func _run(seconds: float, robot := true) -> void:
	for i in int(seconds / STEP):
		if _game.kat == null:
			return
		if robot:
			_game.kat.bot(STEP)
		_game.tick_kat(STEP)


func _bot(id: String, count: int, first: int, strong: float) -> void:
	for n in count:
		seed(first + n)
		var foe := _new_game(id, true)
		var real := foe.most_hearts
		foe.max_hp /= strong
		foe.hp = foe.max_hp * foe.page_top()
		foe.hearts = 99
		foe.most_hearts = 99
		var spent := 0.0
		var marks: Array[int] = []
		var page := 0
		while _game.progress.deep_wins.is_empty() and spent < LIMIT:
			_run(STEP * 1.5)
			spent += STEP
			if is_instance_valid(foe) and foe.page != page:
				page = foe.page
				marks.append(int(spent))
		print("%d: %.0f sn (formlar %s), %d darbe (%d kalp), %s\n    çizdikleri %s\n    gördükleri %s" % [first + n, spent, marks, foe.tally.hits, real, foe.tally.by, foe.get("drawn"), foe.get("seen").keys()])


# ---------------------------------------------------------------- kurallar

func _shape(kind: String, size: float, at: Vector2, shake := 0.0) -> PackedVector2Array:
	var pts := W3Cizgi.even(Transform2D(randf_range(-0.4, 0.4) if shake > 0.0 else 0.0, Vector2.ONE * size, 0.0, at) * W3Cizgi.sample(kind), 60)
	for i in pts.size():
		pts[i] += Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	return pts


func _still(foe: Node, page := 0) -> void:
	foe.page = page
	foe._clear()
	foe.mine.clear()
	foe.backs.clear()
	foe.move = foe.Move.DAZE
	foe.clock2 = -9999.0
	foe.at = Vector2(480, 150)
	foe.me = Vector2(150, 220)
	foe.shield = {}
	foe.safe = 0.0
	foe.pad.clear()
	foe.hearts = 99
	foe.lost = -1.0


func _rules() -> void:
	seed(5)
	for kind: String in W3Cizgi.KINDS:
		var right := 0
		for i in 60:
			right += int(W3Cizgi.read(_shape(kind, randf_range(24.0, 70.0), Vector2(200, 180), 1.6)).kind == kind)
		check(right >= 56, "%s titrek elle de okunur (%d/60)" % [kind, right])
	var foe: Node = _new_game("basyapit", true)
	check(foe.id == "basyapit" and foe.hearts >= 6 and _game.kat == foe, "Boss tam ekran açılır")
	_game.open_shop()
	check(_game.kat == foe, "Boss'ta tezgâh yok")
	for kind: String in W3Cizgi.KINDS:
		_still(foe)
		foe.recent.clear()
		foe.hp = foe.max_hp
		var spot := Vector2(300, 185) if kind != "zikzak" else Vector2(440, 160)
		foe._use_stroke(W3Cizgi.read(_shape(kind, 40.0, spot)))
		_run(8.0, false)
		check(foe.hp < foe.max_hp - 3.0, "%s ressama hasar verir (%.0f)" % [kind, foe.max_hp - foe.hp])
		check(foe.album[0].kind == kind and foe.album.size() <= 5, kind + " albüme girer")
	_still(foe)
	foe._use_stroke(W3Cizgi.read(_shape("daire", 30.0, foe.me)))
	check(not foe.shield.is_empty(), "etrafına çizilen daire kalkandır")
	var hearts: int = foe.hearts
	foe._struck("deneme", Vector2.ZERO)
	check(foe.shield.is_empty() and foe.hearts == hearts and foe.backs.size() == 1, "kalkan darbeyi yutar, geri verir")
	foe.safe = 0.0
	foe._struck("deneme", Vector2.ZERO)
	check(foe.hearts == hearts - 1 and foe.safe > 0.5, "kalkansız darbe bir kalp götürür")
	foe.recent.clear()
	check(foe.gain_of("daire") > 1.0, "yeni şekil taze")
	foe.recent.assign(["daire", "daire"])
	check(foe.gain_of("daire") < 1.0 and foe.gain_of("cizgi") > 1.0, "üst üste aynısı ezberlenir")
	for kind: String in W3Cizgi.KINDS:
		_still(foe, 1)
		foe.me = Vector2(80, 300)
		foe._copy({"kind": kind, "pts": _shape(kind, 34.0, Vector2.ZERO)}, 0.0, Vector2(320, 170))
		check(foe.foes.size() == 1, kind + " kopyalanır")
		_run(0.3, false)
		var middle: Vector2 = foe._middle(foe.foes[0])
		foe.hp = foe.max_hp * foe.page_top()
		foe._use_stroke(W3Cizgi.read(PackedVector2Array([middle - Vector2(0, 80), middle + Vector2(0, 80)])))
		check(foe.foes.is_empty(), kind + " kopyasının üstü çizilince geri alınır")
		_still(foe, 1)
		foe._copy({"kind": kind, "pts": _shape(kind, 34.0, Vector2.ZERO)})
		_run(14.0, false)
		check(foe.foes.is_empty(), kind + " kopyası kendiliğinden biter")
	for key: String in foe.MIXES:
		_still(foe)
		foe._use_stroke(W3Cizgi.read(_shape(key.get_slice("|", 0), 40.0, Vector2(260, 180))))
		foe._use_stroke(W3Cizgi.read(_shape(key.get_slice("|", 1), 40.0, Vector2(262, 182))))
		check(foe.seen.has("mix:" + key), "karışım: " + foe.MIXES[key])
		foe.hp = foe.max_hp
		_run(12.0, false)
		check(foe.hp < foe.max_hp, foe.MIXES[key] + " hasar verir (%.0f)" % (foe.max_hp - foe.hp))
	foe.hearts = 99
	for what: String in foe.ATTACKS:
		for level in 3:
			_still(foe, 2)
			foe.history.assign([{"kind": "cizgi", "pts": _shape("cizgi", 40.0, Vector2(300, 200))}])
			foe._levels[what] = level
			foe._cast(what)
			check(not (foe.foes.is_empty() and foe.blobs.is_empty() and foe.zones.is_empty() and foe.fakes.is_empty() and foe.mimic.is_empty() and foe.spin_goal == 0.0), "%s Sv.%d bir şey yapar" % [what, level + 1])
			_run(16.0, false)
			check(foe.foes.is_empty() and foe.zones.is_empty() and foe.fakes.is_empty() and foe.mimic.is_empty() and absf(foe.spin_goal) == 0.0, "%s Sv.%d temizlenir" % [what, level + 1])
	# Baş aşağı tuvalde fare hâlâ doğru yeri çizer.
	foe.spin = PI
	var spot: Vector2 = foe.view() * Vector2(100, 100)
	check((foe.view().affine_inverse() * spot).distance_to(Vector2(100, 100)) < 0.1 and spot.x > 400.0, "tuval dönünce fare de döner")
	# Her saldırı bir formun torbasındadır.
	var pooled: Array = foe.POOLS[0] + foe.POOLS[1] + foe.POOLS[2]
	check(foe.ATTACKS.keys().all(func(id: String) -> bool: return id in pooled) and pooled.size() == foe.ATTACKS.size(), "her saldırı bir formda")
	_rules_katman(foe)
	foe = _new_game("basyapit", true)
	foe.finish_page()
	check(foe.move == foe.Move.TURN and is_equal_approx(foe.hp, foe.page_floor()), "form biter, çerçeve kırılmayı bekler")
	_run(10.0)
	check(foe.page == 1 and _game.deep_page == 1, "sıradaki form açılır")
	foe.hearts = 1
	foe.safe = 0.0
	foe.shield = {}
	foe._struck("deneme", Vector2.ZERO)
	_run(3.0, false)
	check(foe.lost != -1.0, "kalp bitince yenilir")
	_game.leave_kat()
	_game.enter_boss("basyapit")
	foe = _game.kat
	check(foe.page == 1 and foe.hearts > 1, "yenilen aynı formdan sürdürür")
	foe.demo("son")
	check(foe.move == foe.Move.LAST, "can bitince imza beklenir")
	_run(5.0, false)
	check(foe.move == foe.Move.LAST and _game.progress.deep_wins.is_empty(), "imza atılmadan bitmez")
	var before := _game.progress.global_gain()
	_run(12.0)
	check(_game.progress.deep_wins.get("basyapit", 0) == 1 and not _game.progress.imza.is_empty(), "imza atılır, Boss yenilir")
	check(_game.progress.global_gain() > before * 1.4, "ödül: gelir artar")
	var copy := W3Progress.new()
	copy.on_disk = false
	copy.restore(JSON.parse_string(JSON.stringify(_game.progress.state())))
	check(copy.deep_wins.get("basyapit", 0) == 1 and copy.imza.size() == _game.progress.imza.size(), "zafer ve imza kayda yazılır")
	copy.restore({"v": W3Progress.VERSION, "deep_wins": {"basyapit": "çok", "yok": 3}, "imza": ["a", [1], [1, "b", 9e99, 4, 5]]})
	check(copy.deep_wins.is_empty() and copy.imza.size() == 1 and copy.imza[0].size() == 4, "bozuk kayıt temizlenir")
	# Kapı: fiş yolu açınca belirir, [E] kartı açar.
	var p := W3Progress.new()
	p.on_disk = false
	p.opened = W3Progress.COINS
	check(p.deep_in(6) == "", "iş bitmeden tuval yok")
	for item: Dictionary in W3Progress.job_list("bufe").slice(0, W3Progress.NEED):
		p.jobs["bufe:" + item.id] = float(item.need)
	check(p.deep_in(6) == "basyapit" and p.deep_in(3) == "", "beş iş bitince tuval kurulur")
	_new_game("basyapit", true)
	_game.leave_kat()
	_game.progress.jobs = p.jobs
	var room := _game.rooms[6]
	_game.player.position = Vector2(room.data.inward(W3Room.DEEP_AT), room.data.floor_y())
	for i in 20:
		_game.tick(STEP)
	check(_game.prompt.get("id", "") == "deep", "tuvalin yanında [E] kartı çıkar")
	_game.use()
	check(_game.kat is W3KatBoss, "[E] dövüşü açar")


# F2'nin yolu (W3DeneUi.run): Boss'a girer, demo'yu çağırır, oyuncunun kaydına yazmaz.
func _by_f2(id: String, what: String) -> Node:
	_new_game(id, true)
	_game.leave_kat()
	var panel: Node = load("res://scripts/w3/w3_dene_ui.gd").new()
	panel.game = _game
	_game.add_child(panel)
	panel.run(id, "saldiri:" + what)
	check(_game.kat is W3KatBoss and _game.kat.id == id and panel.trying(), "F2: saldiri:%s açılır" % what)
	return _game.kat


# Katman Gözü ve boya lekeleri.
func _rules_katman(foe: Node) -> void:
	var ghosts := func(form: int, late := 0.0) -> void:
		_still(foe, form)
		foe.move = foe.Move.REST
		foe.me = Vector2(60, 320)
		for i in 2:
			foe._foe("daire", _shape("daire", 30.0, Vector2(200 + 140 * i, 150)), 0.1, "dur", {"left": 30.0, "late": late if i == 1 else 0.0})
		foe._eye_wait = 0.05
	ghosts.call(0)
	_run(1.0, false)
	check(foe.eye.is_empty(), "birinci formda göz yok")
	ghosts.call(1)
	foe.foes.clear()
	_run(1.0, false)
	check(foe.eye.is_empty(), "kopya yokken göz çıkmaz")
	ghosts.call(1, 50.0)
	_run(0.5, false)
	check(not foe.eye.is_empty(), "kopya varken göz açılır")
	foe._use_stroke(W3Cizgi.read(_shape("cizgi", 30.0, Vector2(300, 290))))
	check(not foe.eye.is_empty() and foe.foes.size() == 2, "başka yere çizmek gözü açmaz")
	foe.backs.clear()
	foe._use_stroke(W3Cizgi.read(PackedVector2Array([foe.EYE_AT - Vector2(30, 0), foe.EYE_AT + Vector2(30, 0)])))
	check(foe.eye.is_empty() and foe.backs.size() == 1 and foe.foes.size() == 1 and foe.foes[0].late > 0.0, "göz çizilince görünen kopya döner, çıkmamış saldırı kalır")
	check(foe.move == foe.Move.DAZE, "göz açılınca sersemler")
	_run(1.3, false)
	check(foe.move == foe.Move.DAZE, "sersemlik hemen bitmez")
	_run(0.4, false)
	check(foe.move != foe.Move.DAZE, "sersemlik kısadır")
	ghosts.call(2)
	foe.fakes.assign([{"at": foe.at, "home": foe.at, "word": "A", "real": true, "wait": 9.0, "age": 0.0}, {"at": foe.at, "home": foe.at, "word": "B", "real": false, "wait": 9.0, "age": 0.0}])
	foe._hide_layer()
	foe._open_eye()
	check(foe.move == foe.Move.REST and foe.eye.is_empty(), "üç ressam sürerken sersemlemez")
	ghosts.call(1)
	foe.clock2 = -9999.0
	_run(0.5, false)
	var hearts: int = foe.hearts
	_run(8.0, false)
	check(foe.eye.is_empty() and foe.hearts == hearts and foe.move == foe.Move.REST and foe.foes.size() == 2, "bakılmayan göz kendi kapanır, kopyalar kalır")
	check(foe._eye_wait > 10.0, "göz hemen geri gelmez")
	# Boya lekesi: akıntı bitince kalır, içinden başlayan çizim boyanır, sonra kurur.
	for i in 12:
		_still(foe, 1)
		foe._cast("akinti")
		_run(5.0, false)
		if not foe.puddles.is_empty():
			break
	check(not foe.puddles.is_empty() and foe.puddles.size() <= 4 and foe.puddles.all(func(p: Dictionary) -> bool: return foe.FIELD.has_point(p.at)), "akıntı boya lekesi bırakır")
	_run(7.0, false)
	check(foe.puddles.is_empty(), "leke kurur")
	var gains := {}
	for kind: String in ["", "pembe", "turkuaz"]:
		_still(foe, 1)
		foe.recent.clear()
		var stroke := W3Cizgi.read(_shape("ucgen", 34.0, Vector2(300, 200)))
		if kind != "":
			foe.puddles.append({"at": stroke.pts[0], "r": 26.0, "left": 5.0, "kind": kind})
		foe._blob("damla", Vector2(300, 260), Vector2(100, 0))
		foe._use_stroke(stroke)
		gains[kind] = {"gain": foe.mine[0].gain, "left": foe.mine[0].left, "backs": foe.backs.size(), "slow": foe.blobs[0].vel.length()}
	check(gains.pembe.gain > gains[""].gain * 1.3 and gains.pembe.backs == gains[""].backs + 3, "pembe boya güç verir, saçılır")
	check(gains.turkuaz.left > gains[""].left + 1.9 and gains.turkuaz.slow < gains[""].slow * 0.7 and gains.turkuaz.gain == gains[""].gain, "turkuaz boya uzatır, damlaları yavaşlatır")
	for how: String in ["form", "son"]:
		ghosts.call(1 if how == "form" else 2)
		foe._hide_layer()
		foe.puddles.append({"at": Vector2(200, 200), "r": 26.0, "left": 5.0, "kind": "pembe"})
		if how == "form":
			foe.form_done()
		else:
			foe.dead()
		check(foe.eye.is_empty() and foe.puddles.is_empty(), how + " bitince göz ve leke kalmaz")
		_run(0.5, false)
		check(foe.eye.is_empty(), how + " arasında göz açılmaz")
	foe = _by_f2("basyapit", "katman")
	check(foe.page == 1 and not foe.eye.is_empty() and foe.foes.size() == 2 and foe.puddles.size() == 2, "F2: göz, iki kopya, iki leke hazır")
	foe.me = Vector2(60, 320)
	_run(1.0, false)
	foe._use_stroke(W3Cizgi.read(PackedVector2Array([foe.EYE_AT - Vector2(30, 0), foe.EYE_AT + Vector2(30, 0)])))
	check(foe.eye.is_empty() and foe.backs.size() >= 2, "F2: göz açılır")


# CTRL+F araması ve deyimin eşi.
func _rules_arama(foe: Node) -> void:
	var dict := W3Progress.SOZLUK
	var near := {true: 0, false: 0}
	for wanted: bool in near:
		_calm(foe, 2)
		foe.pocket.assign(["B", "K", "M", "P"])
		for i in 300:
			foe._last.clear()
			foe.made.clear()
			if wanted:
				foe.made.append({"word": "KUŞ", "left": 5.0})
			near[wanted] += int(dict.turns(foe._pick()).any(func(row: Dictionary) -> bool: return row.to == "BAŞ" and row.letter in foe.pocket))
	check(near[true] > 180 and near[true] < 295 and near[true] > near[false] * 2, "deyimin eşi sık gelir (%d, normalde %d / 300)" % [near[true], near[false]])
	_calm(foe, 1)
	foe.lines.append({"a": Vector2(20, 60), "b": Vector2(600, 60), "age": 0.0, "warn": 9.0})
	foe._pair("KUŞ", Vector2(300, 150))
	check(foe.lines.size() == 1, "tek kelime çizgi silmez")
	foe._pair("BAŞ", Vector2(300, 150))
	check(foe.lines.is_empty(), "deyim kırmızı çizgileri siler")
	# Arama yalnız üçüncü formda açılır.
	for form in 3:
		_calm(foe, form)
		foe._search_wait = 0.2
		_run(0.5, false)
		check(foe.search.is_empty() == (form < 2), "form %d: arama %s" % [form, "açılır" if form == 2 else "yok"])
	# Harf cepteki bir kelimeden gelir, uymayan kelime kutuyu bozmaz.
	_calm(foe, 2)
	foe.pocket.assign(["K", "M", "P", "F"])
	var item: Dictionary = foe._word("TAŞ", Vector2(300, 150), "dur")
	foe._open_search()
	check(foe.search.letter == "A", "aranan harf eldeki kelimeden çıkar")
	foe.move = foe.Move.REST
	foe.hp = foe.max_hp * foe.page_top()
	var before: float = foe.hp
	foe._check_search("KUŞ", Vector2(300, 150))
	check(not foe.search.is_empty() and foe.hp == before, "uymayan kelime aramayı bozmaz")
	foe._fix(item, 0, 0)
	check(item.word == "KAŞ" and foe.search.is_empty() and foe.hp < before - 10.0 and foe.move == foe.Move.DAZE, "uyan kelime kutuyu patlatır, sersemletir")
	foe._feed_wait = 9999.0
	_run(1.3, false)
	check(foe.move == foe.Move.DAZE, "arama sersemliği hemen bitmez")
	_run(0.4, false)
	check(foe.move != foe.Move.DAZE, "arama sersemliği kısadır")
	# Aynı kelime hem deyim hem arama olursa uzun sersemlik kısalmaz.
	_calm(foe, 2)
	foe.move = foe.Move.REST
	foe.search = {"letter": "İ", "pos": 1, "left": 9.0, "max_left": 10.0}
	foe._pair("KUŞ", Vector2(300, 150))
	foe._pair("DİL", Vector2(300, 150))
	foe._check_search("DİL", Vector2(300, 150))
	check(foe.move == foe.Move.DAZE and foe._daze_time > 2.0 and foe.search.is_empty(), "deyimin sersemliğini arama kısaltmaz")
	_calm(foe, 2)
	foe._open_search()
	before = foe.hp
	_run(10.2, false)
	check(foe.search.is_empty() and foe._search_wait > 10.0 and foe.hp == before, "bakılmayan arama kendi kapanır")
	for how: String in ["form", "son"]:
		_calm(foe, 1 if how == "form" else 2)
		foe._open_search()
		if how == "form":
			foe.form_done()
		else:
			foe.dead()
		check(foe.search.is_empty(), how + " bitince arama kalmaz")
	foe = _by_f2("duzelt", "arama")
	check(foe.page == 2 and not foe.search.is_empty() and foe.words.any(func(w: Dictionary) -> bool: return foe.options(w).any(func(row: Dictionary) -> bool: return str(row.to)[1] == foe.search.letter)), "F2: aranan kelime ekrandadır")


# GÜNCELLEME VAR bildirimi ve SNAP.
func _rules_bildirim(foe: Node) -> void:
	for form in 3:
		_still_acik(foe, form)
		foe._toast_wait = 0.2
		_run(0.5, false)
		check(foe.toast.is_empty() == (form == 0), "form %d: bildirim %s" % [form, "çıkar" if form > 0 else "yok"])
	var fill := func(a: float, b: float) -> void:
		foe.slots.assign([{"kind": "yumruk", "grow": a, "age": 1.0, "home": Vector2(200, 200), "count": 1}, {"kind": "yastik", "grow": b, "age": 0.0, "home": Vector2(200, 200), "count": 1}])
	var tap := func() -> void:
		foe.pad.aim = foe.TOAST_AREA.get_center()
		foe._aim()
		foe._click()
	_still_acik(foe, 1)
	fill.call(2.0, 1.2)
	foe._open_toast()
	tap.call()
	check(foe.toast.is_empty() and foe.slots[1].grow == 3.0 and foe.slots[0].grow == 2.0, "bildirime tık en küçük yuvayı %300 yapar")
	fill.call(1.4, 1.2)
	foe.locks.assign([0.0, 5.0])
	foe._open_toast()
	tap.call()
	check(foe.slots[0].grow == 3.0 and foe.slots[1].grow == 1.2, "kilitli yuvaya işlemez")
	foe.slots.assign([{}, {}])
	foe._open_toast()
	tap.call()
	check(foe.toast.is_empty() and foe.slots[0].is_empty(), "çubuk boşsa yalnız kapanır")
	_still_acik(foe, 1)
	fill.call(1.0, 1.0)
	foe._open_toast()
	_run(2.0, false)
	foe._open_toast()
	var hearts: int = foe.hearts
	_run(1.0, false)
	check(foe.slots[0].grow < 2.5 and not foe.toast.is_empty(), "bakılmayan bildirim yuvaya dokunmaz")
	foe.slots.assign([{}, {}])
	_run(5.0, false)
	check(foe.toast.is_empty() and foe._toast_wait > 9.0 and foe.hearts == hearts and foe.locks == [0.0, 0.0], "bakılmayan bildirim cezasız kapanır")
	# SNAP: iki kenar, kısa ara.
	for how: String in ["snap", "yan", "gec"]:
		_still_acik(foe, 1)
		foe.seen.erase("snap")
		foe.hp = foe.max_hp * foe.page_top()
		foe.at = Vector2(480, 140)
		fill.call(3.0, 3.0)
		foe._launch(0, Vector2(60, 280))
		if how == "gec":
			_run(foe.PAIR_TIME + 0.2, false)
		var before: float = foe.hp
		foe._launch(1, Vector2(90 if how == "yan" else 590, 280))
		check(foe.seen.has("snap") == (how == "snap"), {"snap": "iki kenar SNAP yapar", "yan": "aynı kenar SNAP yapmaz", "gec": "geç açılan SNAP yapmaz"}[how])
		if how == "snap":
			check(foe.hp < before - 40.0 and foe.at.x < 480.0 and foe.snap_fx > 0.0, "SNAP vurur, ortaya iter (%.0f)" % (before - foe.hp))
			_run(1.0, false)
			check(foe.snap_fx == 0.0, "SNAP yazısı söner")
	for how: String in ["form", "son"]:
		_still_acik(foe, 1 if how == "form" else 2)
		foe._open_toast()
		foe.snap_fx = 0.4
		if how == "form":
			foe.form_done()
		else:
			foe.dead()
		foe._toast_wait = 0.0
		_run(0.5, false)
		check(foe.toast.is_empty() and foe.snap_fx == 0.0, how + " arasında bildirim yok")
	foe = _by_f2("acik", "bildirim")
	check(foe.page == 1 and not foe.toast.is_empty() and foe.slots.all(func(item: Dictionary) -> bool: return item.grow < 2.0), "F2: bildirim ve iki küçük pencere hazır")
	foe = _by_f2("acik", "snap")
	check(foe.seen.has("snap") and foe.slots.all(func(item: Dictionary) -> bool: return not item.is_empty() and item.grow == 3.0), "F2: SNAP olur, çubuk yine dolu")


# Harf değiştirme, cep, zincir, deyim, düello, misket, cümle, kayıt.
func _rules_duzelt() -> void:
	seed(5)
	var dict := W3Progress.SOZLUK
	var page := W3Art.texture("duzelt_esya")
	check(page != null and page.get_width() == dict.WORDS.size() * 80, "her kelimenin resmi var")
	for word: String in dict.WORDS:
		check(not dict.turns(word).is_empty(), word + " tek harfle başka kelime olur")
		check(dict.HELP.has(dict.WORDS[word].good), word + " işi tanımlı")
	for row: Dictionary in dict.PAIRS:
		check(dict.WORDS.has(row.a) and dict.WORDS.has(row.b) and dict.pair(row.b, row.a) == row, "deyim: " + row.name)
	var foe: Node = _new_game("duzelt", true)
	check(foe.id == "duzelt" and _game.kat == foe, "Boss tam ekran açılır")
	# Her kelime: saldırır, düzelince Boss'a işler.
	for word: String in dict.WORDS:
		_calm(foe)
		var item: Dictionary = foe._word(word, Vector2(300, 150))
		_run(16.0, false)
		check(foe.words.is_empty(), word + " saldırısı kendiliğinden biter")
		_calm(foe)
		foe.hp = foe.max_hp
		var turn: Dictionary = dict.turns(word)[0]
		item = foe._word(turn.to, Vector2(300, 150), "dur")
		var back: Dictionary = dict.turns(turn.to).filter(func(row: Dictionary) -> bool: return row.to == word)[0]
		foe.pocket[0] = back.letter
		foe._fix(item, back.i, 0)
		check(item.mine and item.word == word and foe.pocket[0] == (turn.to as String)[back.i], "%s > %s, düşen harf cebe girer" % [turn.to, word])
		_run(5.0, false)
		check(foe.hp < foe.max_hp - 1.0, "%s Boss'a işler (%.0f)" % [word, foe.max_hp - foe.hp])
	# Zincir: TAŞ > KAŞ > KUŞ. Eski haline dönülmez.
	_calm(foe)
	foe.recent.clear()
	foe.pocket.assign(["K", "U", "M", "P"])
	var chain: Dictionary = foe._word("TAŞ", Vector2(300, 150), "dur")
	foe._fix(chain, 0, 0)
	check(foe.options(chain).all(func(row: Dictionary) -> bool: return row.to != "TAŞ"), "kelime eski haline dönmez")
	foe._fix(chain, 1, 1)
	check(chain.word == "KUŞ" and chain.chain == 1, "ikinci harf zincir olur")
	# Tıklama: fare kelimenin üstündeyken parlayan harf değişir, uymayan harfe tık bozmaz.
	_calm(foe)
	foe.pocket.assign(["K", "M", "P", "F"])
	foe._word("TAŞ", Vector2(300, 150), "dur")
	foe.pad.aim = Vector2(300, 150)
	foe._aim()
	check(foe.hover.get("to", "") == "KAŞ", "kelimenin üstünde sonuç görünür")
	foe._click()
	check(foe.words[0].word == "KAŞ" and foe.words[0].mine, "tık kelimeyi çevirir")
	_calm(foe)
	foe.pocket.assign(["F", "F", "F", "F"])
	foe._word("TAŞ", Vector2(300, 150), "dur")
	foe._aim()
	foe._click()
	check(foe.words[0].word == "TAŞ" and not foe.words[0].mine, "uymayan harf hiçbir şeyi bozmaz")
	# Deyimler.
	for row: Dictionary in dict.PAIRS:
		_calm(foe)
		foe._pair(row.a, Vector2(300, 150))
		foe._pair(row.b, Vector2(300, 150))
		check(foe.seen.has("deyim:" + row.name) and foe.backs.size() >= 8, row.name + " çıkar")
	# Düello: editör geri çevirir, üçüncüden sonra kalemi kırılır.
	_calm(foe, 1)
	var duel: Dictionary = foe._word("KAŞ", Vector2(300, 150), "dur")
	for i in 3:
		duel.mine = true
		foe._undo(duel)
		check(not duel.mine and duel.rally == i + 1 and dict.WORDS.has(duel.word), "editör geri düzeltir %d" % (i + 1))
	foe._daze_wait = 0.0
	foe._undo(duel)
	check(foe.move == foe.Move.DAZE and duel.rally == 4, "dördüncüde kalemi kırılır")
	# Yarım kelime: boşluğa uyan harf yeter.
	_calm(foe, 2)
	foe.pocket.assign(["K", "M", "P", "F"])
	var half: Dictionary = foe._word("TAŞ", Vector2(300, 150), "dur", {"hole": 0})
	check(foe.options(half).all(func(row: Dictionary) -> bool: return row.i == 0) and not foe.options(half).is_empty(), "yarım kelimede yalnız boşluk dolar")
	foe._fix(half, 0, 0)
	check(half.hole == -1 and half.word == "KAŞ", "yarım kelime tamamlanır")
	# Boss'un kelimesi hiç bitmez, cebe hep biri uyar.
	for form in 3:
		foe = _new_game("duzelt", true, form)
		foe.hearts = 999
		foe.most_hearts = 999
		var empty := 0
		var stuck := 0
		for i in 1800:
			_run(STEP * 1.5, false)
			foe.hp = foe.max_hp * foe.page_top()
			foe.hearts = 999
			if i % 30 == 0 and i > 240 and foe.can_hurt():
				empty += int(foe.words.is_empty())
				stuck += int(foe.words.all(func(item: Dictionary) -> bool: return foe.options(item).is_empty()))
				if not foe.hover.is_empty():
					foe._click()
				elif not foe.words.is_empty() and not foe.words[0].opts.is_empty():
					foe._fix(foe.words[0], foe.words[0].opts[0].i, foe.words[0].opts[0].slot)
		check(empty <= 8 and stuck <= 14, "form %d: kelime akar (%d boş, %d uymaz an)" % [form, empty, stuck])
	foe = _new_game("duzelt", true)
	foe.hearts = 99
	for what: String in foe.ATTACKS:
		for level in 3:
			_calm(foe, 2)
			foe._levels[what] = level
			foe._cast(what)
			check(foe.words.size() + foe.blobs.size() + foe.zones.size() + foe.lines.size() + foe.misket.size() > 0, "%s Sv.%d bir şey yapar" % [what, level + 1])
			_run(20.0, false)
			check(foe.words.is_empty() and foe.zones.is_empty() and foe.lines.is_empty() and foe.blobs.is_empty() and foe.misket.is_empty(), "%s Sv.%d temizlenir" % [what, level + 1])
	var pooled: Array = foe.POOLS[0] + foe.POOLS[1] + foe.POOLS[2]
	check(foe.ATTACKS.keys().all(func(key: String) -> bool: return key in pooled) and pooled.size() == foe.ATTACKS.size(), "her saldırı bir formda")
	_calm(foe, 2)
	foe._cast("sen")
	foe.pad.aim = foe.me - Vector2(0, 20)
	foe._click()
	check(foe.misket.is_empty(), "adına tıklayınca MİSKET yine DİSKET olur")
	_rules_arama(foe)
	# Ders.
	foe = _new_game("duzelt", true, 0, true)
	check(foe.lesson == 1 and foe.words.size() == 1, "ders TAŞ ile başlar")
	_run(40.0)
	check(foe.lesson == 0 and "boss_duzelt" in _game.progress.seen, "robot dersi bitirir")
	# Formlar ve son.
	foe = _new_game("duzelt", true)
	foe.finish_page()
	check(foe.move == foe.Move.TURN and foe.plate == "HOCA", "form biter, yakası açılır")
	foe._click()
	foe.clock2 = 1.0
	foe.pad.aim = foe.plate_tile(0).get_center()
	foe._click()
	check(foe.page == 1 and _game.deep_page == 1, "H gidince KOCA olur")
	foe.finish_page()
	foe.clock2 = 1.0
	for i in 4:
		foe.pad.aim = foe.plate_tile(i).get_center()
		foe._click()
	check(foe.page == 2, "dört harf sökülünce sözlük çöker")
	foe.demo("son")
	check(foe.move == foe.Move.LAST, "can bitince son cümle gelir")
	_run(5.0, false)
	check(foe.move == foe.Move.LAST and _game.progress.deep_wins.is_empty(), "cümle düzelmeden bitmez")
	foe.pad.aim = foe.card(2).get_center()
	foe._click()
	check(foe.picked == -1, "fiil yerinde kalır")
	var before := _game.progress.global_gain()
	_run(12.0)
	check(foe == null or _game.progress.deep_wins.get("duzelt", 0) == 1, "cümle düzelir, Boss yenilir")
	check(_game.progress.global_gain() > before * 1.4, "ödül: gelir artar")
	_game.progress.sozcuk.assign(["TAŞ", "KUŞ"])
	var copy := W3Progress.new()
	copy.on_disk = false
	copy.restore(JSON.parse_string(JSON.stringify(_game.progress.state())))
	check(copy.deep_wins.get("duzelt", 0) == 1 and copy.sozcuk.size() == 2, "zafer ve kelimeler kayda yazılır")
	copy.restore({"v": W3Progress.VERSION, "sozcuk": ["YOKK", 3, "TAŞ", "TAŞ", {}]})
	check(copy.sozcuk.size() == 1, "bozuk kelime listesi temizlenir")


# Küçült, büyüt, aç; taşma, kilit, hırsız el, birleşik işlem, uyandırma, düğme, kayıt.
func _still_acik(foe: Node, form := 0) -> void:
	foe.page = form
	foe._clear()
	foe.lesson = 0
	foe.move = foe.Move.DAZE
	foe.clock2 = -9999.0
	foe._feed_wait = 9999.0
	foe._gone_wait = 9999.0
	foe._daze_wait = 9999.0
	foe.at = Vector2(480, 140)
	foe.me = Vector2(120, 250)
	foe.pad.clear()
	foe.pad.aim = Vector2(20, 350)
	foe.hearts = 99
	foe.most_hearts = 99
	foe.lost = -1.0


func _rules_acik() -> void:
	seed(5)
	var islem := W3Progress.ISLEM
	var page := W3Art.texture("acik_esya")
	check(page != null and page.get_width() == islem.KINDS.size() * 96, "her pencerenin resmi var")
	var foe: Node = _new_game("acik", true)
	check(foe.id == "acik" and _game.kat == foe, "Boss tam ekran açılır")
	for kind: String in islem.KINDS:
		check(islem.WINDOWS.has(kind) and islem.AILE.has(islem.WINDOWS[kind].aile), kind + " tanımlı")
	var kins: Array = islem.AILE.keys()
	for a: String in kins:
		for b: String in kins:
			check(islem.PAIRS.has(islem.pair(a, b)), "birleşir: %s %s" % [a, b])
	# Her pencere: kendi biter, küçülür, senin olunca Boss'a işler.
	for kind: String in islem.KINDS:
		_still_acik(foe)
		foe._cast_one(kind, 0.0) if foe.ATTACKS.has(kind) and kind not in ["kapak", "kapat", "mini"] else foe._window(kind, Vector2(300, 150), {"left": 6.0})
		_run(22.0, false)
		check(foe.wins.is_empty() and foe.waves.is_empty(), "%s kendiliğinden biter (%d pencere, %d dalga)" % [kind, foe.wins.size(), foe.waves.size()])
		_still_acik(foe)
		var w: Dictionary = foe._window(kind, Vector2(300, 150), {"left": 60.0, "from": Vector2(300, 150)})
		_run(0.3, false)
		foe.pad.aim = foe._hand_on(w)
		foe._aim()
		check(not foe.hover.is_empty(), kind + " farenin altında seçilir")
		foe._click()
		check(w.dead and foe.slots[0].get("kind", "") == kind, kind + " çubuğa küçülür")
		foe.wins.clear()
		foe.slots[0].grow = 2.0
		foe.opened_kinds.assign(["yumruk", "yastik"])
		foe.hp = foe.max_hp
		foe._launch(0, foe.at + Vector2(4, 0))
		_run(4.5, false)
		check(foe.hp < foe.max_hp - 1.0 and foe.slots[0].is_empty(), "%s kafasında açılınca işler (%.0f)" % [kind, foe.max_hp - foe.hp])
		check(foe.wins.is_empty(), kind + " senin olunca da biter")
	# Yer önemli: uzakta açılan yumruk gider, kapak ıskalar.
	_still_acik(foe)
	foe.hp = foe.max_hp
	foe._mine("kapak", Vector2(100, 150), 1.0)
	_run(2.0, false)
	check(foe.hp == foe.max_hp, "uzakta açılan kapak boşa gider")
	# Büyüme: bekledikçe ağırlaşır.
	check(foe.force(3.0) > foe.force(1.0) * 3.0, "%%300 pencere üç kattan çok vurur")
	_still_acik(foe)
	foe._store(foe._window("yumruk", Vector2(300, 150)))
	foe._store(foe._window("yastik", Vector2(340, 150)))
	_run(foe.GROW_TIME + 0.2, false)
	check(foe.slots[0].grow >= 3.0, "çubukta %%300 olur")
	# Üçüncüsü en eskiyi kızgın açar.
	foe._store(foe._window("mini", Vector2(300, 100)))
	var popped: Array = foe.wins.filter(func(w: Dictionary) -> bool: return w.angry and w.kind == "yumruk")
	check(popped.size() == 1 and popped[0].big > 1.4, "üçüncüsü en eskiyi büyümüş ve kızgın açar")
	foe._store(foe._window("mini", Vector2(300, 100)))
	check(foe.slots.any(func(item: Dictionary) -> bool: return not item.is_empty() and item.kind == "mini" and item.count == 2), "minikler aynı yerde toplanır")
	# Çok bekleyen taşar.
	_still_acik(foe)
	foe._store(foe._window("yumruk", Vector2(300, 150)))
	_run(foe.GROW_TIME + foe.OVER + 0.6, false)
	check(foe.slots[0].is_empty(), "çok bekleyen taşar")
	# Kilit ve hırsız el.
	_still_acik(foe, 1)
	foe._cast_one("kilit", 0.0)
	_run(6.0, false)
	check(foe.locks[0] > 0.0 or foe.locks[1] > 0.0, "kilit yerini kapatır")
	foe.locks.assign([5.0, 5.0])
	check(not foe._store(foe._window("yumruk", Vector2(300, 150))), "iki yer de kilitliyken küçülmez")
	_still_acik(foe, 1)
	foe._store(foe._window("yumruk", Vector2(300, 150)))
	foe._cast_one("sonlandir", 0.0)
	_run(5.0, false)
	check(foe.slots[0].is_empty(), "el sakladığını çalar")
	# Arkadan gelen, yeniden başlayan, tam köşe.
	_still_acik(foe, 1)
	foe._store(foe._window("oncelik", Vector2(300, 150)))
	check(foe.wins.any(func(w: Dictionary) -> bool: return w.fast), "öncelikli pencerenin arkasından hızlısı çıkar")
	_still_acik(foe, 2)
	foe._store(foe._window("yeniden", Vector2(300, 150)))
	_run(2.5, false)
	check(foe.wins.any(func(w: Dictionary) -> bool: return w.kind == "yeniden" and w.again), "yeniden başlatılan bir kere daha gelir")
	_still_acik(foe)
	var saver: Dictionary = foe._window("koruyucu", Vector2(60, 70), {"from": Vector2(60, 70), "age": 5.0, "left": 5.0})
	saver.vel = Vector2(-100, -100)
	_run(0.5, false)
	check(saver.gold, "tam köşeye değen koruyucu altın olur")
	# Birleşik işlemler: hepsi açılır, kayda yazılır.
	_game.progress.islem.clear()
	var by_kin := {"agir": "yumruk", "elek": "elektrik", "ruzgar": "esneme", "ses": "horultu"}
	for key: String in islem.PAIRS:
		_still_acik(foe, 1)
		foe.hp = foe.max_hp * 0.7
		var before: float = foe.hp
		foe._window("yastik", Vector2(200, 200), {"left": 9.0})
		foe.slots.assign([{"kind": by_kin[key.get_slice("+", 0)], "grow": 2.0, "age": 1.0, "home": Vector2(200, 200), "count": 1}, {"kind": by_kin[key.get_slice("+", 1)], "grow": 2.0, "age": 0.0, "home": Vector2(200, 200), "count": 1}])
		foe._launch(0, Vector2(300, 60))
		foe._launch(1, Vector2(300, 60))
		check(key in _game.progress.islem, islem.PAIRS[key].name + " çıkar")
		_run(3.0, false)
		check(foe.hp < before - 1.0 or foe.move == foe.Move.TURN, islem.PAIRS[key].name + " işler")
	check(_game.progress.islem.size() == 10, "on birleşik işlem")
	# Parçalar bir aradayken büyük pencere hepsine değer.
	_still_acik(foe, 2)
	foe.spin = PI * 1.5 / 0.8
	var together: float = foe._cover(Rect2(foe.at - Vector2(22, 22), Vector2(44, 44)))
	foe.spin = PI * 0.5 / 0.8
	check(together > foe._cover(Rect2(foe.at - Vector2(22, 22), Vector2(44, 44))), "parçalar toplanınca vuruş artar")
	# Saldırılar her basamakta çalışır ve temizlenir.
	for what: String in foe.ATTACKS:
		for level in 3:
			_still_acik(foe, 2)
			foe._levels[what] = level
			foe._cast(what)
			check(not foe.wins.is_empty(), "%s Sv.%d bir şey açar" % [what, level + 1])
			_run(26.0, false)
			check(foe.wins.is_empty() and foe.waves.is_empty(), "%s Sv.%d temizlenir" % [what, level + 1])
	var pooled: Array = foe.POOLS[0] + foe.POOLS[1] + foe.POOLS[2]
	check(foe.ATTACKS.keys().all(func(key: String) -> bool: return key in pooled) and pooled.size() == foe.ATTACKS.size(), "her saldırı bir formda")
	# Oyuncu ne kadar küçültse de masaüstü boş kalmaz.
	for form in 3:
		foe = _new_game("acik", true, form)
		var empty := 0
		for i in 1800:
			_run(STEP * 1.5, false)
			foe.hp = foe.max_hp * foe.page_top()
			foe.hearts = 99
			if i > 240 and i % 20 == 0 and foe.can_hurt():
				empty += int(foe.wins.is_empty())
				for w: Dictionary in foe.wins if i % 60 == 0 else []:
					if w.late <= 0.0 and not w.mine:
						foe._store(w)
						break
				foe.slots.assign([{}, {}])
		check(empty <= 15, "form %d: pencere akar (%d boş an)" % [form, empty])
	# Işık, ses, zemin.
	foe = _new_game("acik", true, 2)
	var outs := {}
	for i in 2600:
		_run(STEP * 1.5, false)
		foe.hp = foe.max_hp * foe.page_top()
		foe.hearts = 99
		if foe.gone != "":
			outs[foe.gone] = true
	check(outs.size() == 3, "ışık, ses ve zemin sırayla gider: %s" % [outs.keys()])
	_rules_bildirim(foe)
	# Ders.
	foe = _new_game("acik", true, 0, true)
	check(foe.lesson == 1 and foe.wins.size() == 1, "ders bir pencereyle başlar")
	_run(40.0)
	check(foe.lesson == 0 and "boss_acik" in _game.progress.seen, "robot dersi bitirir")
	# Formlar ve son.
	foe = _new_game("acik", true)
	foe.finish_page()
	check(foe.move == foe.Move.TURN, "form biter, ekran uyur")
	_run(2.0, false)
	check(foe.page == 0, "sallamadan uyanmaz")
	_run(4.0)
	check(foe.page == 1 and _game.deep_page == 1, "fare sallanınca yönetici uyanır (%.2f)" % foe.shake)
	foe.finish_page()
	foe.clock2 = 1.0
	for i in 3:
		foe.pad.aim = foe.kill_area().get_center()
		foe._click_turn()
	_run(0.1, false)
	check(foe.page == 2, "üç kere sonlandırınca kapatılmaya başlar")
	foe.demo("cift")
	check(foe.next_slot() == 0 and foe.slots[1].grow == 3.0, "F2: iki pencere hazır gelir")
	foe.demo("son")
	check(foe.move == foe.Move.LAST and foe.stage == 0, "can bitince yalnız düğme kalır")
	_run(3.0, false)
	foe.pad.aim = foe.BUTTON
	foe._click_last()
	check(foe.stage == 1, "düğmeye basınca Boss arkasından çıkar")
	foe.hearts = 2
	foe.me = Vector2(320, 300)
	foe.safe = 0.0
	_run(5.0, false)
	check(foe.hearts >= 1 and foe.lost == -1.0 and foe.stage == 1, "son sahne öldürmez")
	foe.clock2 = 1.0
	foe.pad.aim = foe.at
	foe._click_last()
	check(foe.stage == 2 and foe.slots[0].kind == "boss", "Boss çubuğa küçülür")
	foe.pad.aim = foe.BUTTON
	foe._open_last()
	check(foe.stage == 2, "hafifken açılmaz")
	_run(3.5, false)
	foe.pad.aim = Vector2(40, 60)
	foe._open_last()
	check(foe.stage == 2, "düğmenin üstünde değilse açılmaz")
	foe.pad.aim = foe.BUTTON
	foe._open_last()
	check(foe.stage == 3, "ağırlaşınca düğmenin üstüne düşer")
	var gain := _game.progress.global_gain()
	_run(8.0, false)
	check(_game.progress.deep_wins.get("acik", 0) == 1, "Boss kapanır")
	check(_game.progress.global_gain() > gain * 1.4, "ödül: gelir artar")
	_game.progress.islem.assign(["agir+agir", "ses+ses"])
	var copy := W3Progress.new()
	copy.on_disk = false
	copy.restore(JSON.parse_string(JSON.stringify(_game.progress.state())))
	check(copy.deep_wins.get("acik", 0) == 1 and copy.islem.size() == 2, "zafer ve işlemler kayda yazılır")
	copy.restore({"v": W3Progress.VERSION, "islem": ["yok+yok", 3, "ses+ses", "ses+ses", {}]})
	check(copy.islem.size() == 1, "bozuk işlem listesi temizlenir")


func _calm(foe: Node, form := 0) -> void:
	foe.page = form
	foe._clear()
	foe.made.clear()
	foe.recent.clear()
	foe.shield = {}
	foe.yeast = false
	foe.lesson = 0
	foe.move = foe.Move.OPEN
	# Akış kapalı, vuruş açık.
	foe.move = foe.Move.DAZE
	foe.clock2 = -9999.0
	foe._feed_wait = 9999.0
	foe._gold_wait = 9999.0
	foe._heal_wait = 0.0
	foe._daze_wait = 9999.0
	foe.at = Vector2(480, 120)
	foe.me = Vector2(150, 230)
	foe.pad.clear()
	foe.pad.aim = Vector2(20, 350)
	foe.hearts = 99
	foe.lost = -1.0


# ---------------------------------------------------------------- resim

func _open_view() -> void:
	_view.size = Vector2i(1280, 720)
	_view.size_2d_override = Vector2i(640, 360)
	_view.size_2d_override_stretch = true
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(_view)


func _point(at: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = at
	event.global_position = at
	_view.push_input(event, true)


func _live(id: String) -> void:
	_open_view()
	for turned in [false, true]:
		var foe := _new_game(id, false, 2)
		_game.set_process(true)
		foe.hearts = 99
		await get_tree().create_timer(2.6).timeout
		for kind: String in W3Cizgi.KINDS:
			if turned:
				foe.set("spin", PI)
				foe.set("spin_goal", PI)
			foe.set("ink", 1.0)
			var before: Dictionary = (foe.get("drawn") as Dictionary).duplicate()
			var pts := _shape(kind, 38.0, Vector2(330, 200), 0.8)
			_point(foe.call("view") * pts[0])
			await get_tree().process_frame
			Input.action_press(&"attack")
			for p in pts:
				_point(foe.call("view") * p)
				await get_tree().process_frame
			Input.action_release(&"attack")
			await get_tree().create_timer(0.15).timeout
			var after: Dictionary = foe.get("drawn")
			check(after.get(kind, 0) > before.get(kind, 0) or after.get("geri", 0) > before.get("geri", 0), "fareyle %s%s: %s" % [kind, " (baş aşağı)" if turned else "", after])


# Gerçek fareyle: kelimeye tıkla, zincirle, sağ tıkla harf seç, son cümleyi düzelt.
func _live_duzelt() -> void:
	_open_view()
	var foe: Node = _new_game("duzelt", false, 0, true)
	_game.set_process(true)
	await get_tree().create_timer(1.8).timeout
	for step in 2:
		var item: Dictionary = foe.words[0]
		_point(foe.tile(item, step).get_center())
		await get_tree().create_timer(0.1).timeout
		await _press(&"attack")
		check(item.mine, "tık %d: %s, fare %s, kelime %s, ders %s" % [step + 1, item.word, foe.pad.aim, item.at, foe.hover.get("to", "-")])
	check(foe.lesson == 3 and foe.drawn.has("KUŞ"), "ders fareyle biter: %s" % [foe.drawn.keys()])
	var before: int = foe.chosen
	var right := InputEventMouseButton.new()
	right.button_index = MOUSE_BUTTON_RIGHT
	right.pressed = true
	_view.push_input(right, true)
	await get_tree().create_timer(0.1).timeout
	check(foe.chosen == (before + 1) % 4, "sağ tık sıradaki harfi seçer")
	foe.demo("son")
	await get_tree().create_timer(1.6).timeout
	for i in 2:
		_point(foe.card(i).get_center())
		await get_tree().create_timer(0.1).timeout
		await _press(&"attack")
	check(foe.solved >= 0.0, "cümle iki tıkla düzelir")
	await get_tree().create_timer(6.5).timeout
	check(_game.progress.deep_wins.has("duzelt") and _game.kat == null, "Boss yenilir, odaya dönülür")


# Gerçek fareyle: küçült, bekle, sağ tıkla aç; çubuktan sürükle; ekranı salla; son sahne.
# Kesme, karşılama, atılma, tercih soran üç saldırı, misafirler, kayıt, jackpot, son.
func _rules_kus() -> void:
	seed(5)
	for page: String in ["ks_kus", "ks_yan", "ks_ofke", "ks_alan"]:
		check(W3Art.texture(page) != null and W3Art.texture(page).get_width() % int(W3Art.FRAMES[page]) == 0, page + " resmi var")
	var foe: Node = _new_game("kus", true)
	check(foe.id == "kus" and _game.kat == foe and foe.hearts >= 6, "Boss tam ekran açılır")
	var pooled: Array = foe.POOLS[0] + foe.POOLS[1] + foe.POOLS[2] + foe.JACK
	check(foe.ATTACKS.keys().all(func(id: String) -> bool: return id in pooled), "her saldırı bir formda")
	check(foe.POOLS.all(func(list: Array) -> bool: return list.size() == 6), "her formun altı kendi saldırısı var")
	# Ders üç hamleyi sırayla oynatır.
	foe = _new_game("kus", true, 0, true)
	check(foe.lesson == 1, "ilk girişte ders var")
	_run(40.0)
	check(foe.lesson == 0 and foe.hearts == foe.most_hearts or foe.lesson == 0 and foe.tally.hits < 6, "robot dersi bitirir (%d)" % foe.lesson)
	# Kılıç: tüy dağılır, eşya döner, alev kesilmez.
	for kind: String in foe.SHOTS:
		_perch(foe)
		foe.pad.aim = foe.me + Vector2(100, 0)
		foe._shoot(kind, foe.me + Vector2(40, 0), Vector2.ZERO)
		foe.pad.tap = true
		_run(0.1, false)
		var cut := int(foe.SHOTS[kind].cut)
		check(foe.shots.is_empty() if cut == 1 else foe.shots[0].mine == (cut == 2), "%s kılıçla %s" % [kind, ["kesilmez", "dağılır", "sahibine döner"][cut]])
	_perch(foe)
	foe.pad.aim = foe.me + Vector2(100, 0)
	foe._shoot("video", foe.me + Vector2(40, 0), Vector2.ZERO)
	foe.pad.tap = true
	_run(2.0, false)
	check(foe.hp < foe.max_hp, "dönen eşya Boss'a işler")
	# Karşılama her şeyi geri çevirir; zamansız basış korumaz.
	for kind: String in foe.SHOTS:
		_perch(foe)
		var hearts: int = foe.hearts
		foe._shoot(kind, foe.me + Vector2(60, 0), Vector2(-200, 0))
		_run(0.05, false)
		foe.pad.alt = true
		_run(0.3, false)
		check(foe.hearts == hearts and (foe.shots.is_empty() or foe.shots[0].mine), kind + " karşılanır")
	_perch(foe)
	foe.pad.alt = true
	_run(0.4, false)
	foe._shoot("tuy", foe.me + Vector2(20, 0), Vector2(-200, 0))
	foe.pad.alt = true
	_run(0.2, false)
	check(foe.hearts == 98, "erken basınca karşılama boşa gider")
	_perch(foe)
	foe.pad.move = Vector2.RIGHT
	foe.pad.hop = true
	_run(0.05, false)
	foe._shoot("tuy", foe.me, Vector2.ZERO)
	_run(0.1, false)
	check(foe.hearts == 99 and foe.me.x > 170.0, "atılırken içinden geçilir")
	# Her saldırı, her seviye: bir şey yapar ve biter.
	for what: String in foe.ATTACKS:
		for level in 3:
			_perch(foe, 2)
			foe._levels[what] = level
			if what in foe.JACK:
				foe.jack = 5.0
			foe._cast(what)
			var acted := false
			for i in 80:
				_run(0.25, false)
				foe.hearts = 99
				acted = acted or foe.mode != "" or not (foe.shots.is_empty() and foe.zones.is_empty() and foe.foes.is_empty() and foe.rushes.is_empty() and foe.beams.is_empty() and foe.guests.here.is_empty() and foe.rage.is_empty())
				if foe.casting != what:
					break
			check(acted and foe.casting != what, "%s Sv.%d oynar ve biter" % [what, level + 1])
	# minik: yanında dur, kalp verir; kaç ya da vur, kaçılmaz darbe.
	_perch(foe)
	foe._cast("minik")
	foe.hearts = 5
	foe.most_hearts = 9
	foe.at = foe.me + Vector2(20, 0)
	_run(1.4, false)
	check(foe.hearts == 6 and foe.respect >= 1 and foe.move == foe.Move.DAZE, "yanında durunca oynar, kalp verir")
	for how: String in ["kac", "vur"]:
		_perch(foe)
		foe.most_hearts = 99
		foe._cast("minik")
		if how == "vur":
			foe.at = foe.me + Vector2(30, 0)
			foe.pad.aim = foe.at
			foe.pad.tap = true
			_run(0.1, false)
		else:
			for i in 90:
				foe.me = Vector2(40, 320) if foe.at.x > 320.0 else Vector2(600, 320)
				_run(0.1, false)
				if foe.move == foe.Move.RAGE:
					break
		check(foe.move == foe.Move.RAGE, how + ": minik küser")
		foe.pad.hop = true
		foe.safe = 9.0
		_run(1.9, false)
		check(foe.hearts == 98, how + ": darbe kaçılmaz")
	# ruya: kabarcığa dokunma.
	_perch(foe, 1)
	foe._cast("ruya")
	_run(0.2, false)
	foe.me = foe.bubble() + Vector2(-30, 0)
	foe.pad.aim = foe.bubble()
	foe.pad.tap = true
	var angry: int = foe.anger
	_run(0.1, false)
	check(foe.move == foe.Move.RAGE and foe.anger == angry + 1, "kabarcığa kılıç değince öfke")
	_perch(foe, 1)
	foe._cast("ruya")
	for i in 80:
		foe.hearts = 99
		_run(0.1, false)
		if foe.casting == "":
			break
	check(foe.move == foe.Move.DAZE and foe.seen.has("ruyasi"), "dokunulmazsa dalar, sersemler")
	# tilki: vurursan hızlanır, kaçarsan saygı.
	_perch(foe, 1)
	foe._cast("tilki")
	var fast: float = foe.pace()
	_run(0.5, false)
	foe._hit_foe(foe.foes[0])
	check(foe.pace() > fast, "vurulan tilki onu hızlandırır")
	for i in 90:
		foe.hearts = 99
		_run(0.1, false)
		if foe.casting == "":
			break
	check(foe.respect == 0 and foe.foes.is_empty(), "tilkiye vurana saygı yok")
	_perch(foe, 1)
	foe._cast("tilki")
	for i in 90:
		foe.hearts = 99
		_run(0.1, false)
		if foe.casting == "":
			break
	check(foe.respect == 1 and foe.pace() < fast, "vurmayan saygı kazanır, kuş yavaşlar")
	# Misafirler.
	_perch(foe)
	foe.guests.invite("eubar")
	_run(3.0, false)
	check(not foe.debuff.is_empty(), "EUBAR sözünü bitirirse kötü etki bırakır")
	_perch(foe)
	foe.guests.invite("eubar")
	foe.me = foe.guests.here[0].at + Vector2(30 if foe.guests.here[0].left else -30, 0)
	foe.pad.aim = foe.guests.here[0].at
	foe.pad.tap = true
	_run(3.5, false)
	check(foe.debuff.is_empty() and foe.guests.here.is_empty(), "vurulan EUBAR susar")
	_perch(foe)
	for i in foe.guests.BAIT_AT[0]:
		foe.guests.counted()
	check(not foe.guests.find("eubar").is_empty(), "çok vurunca EUBAR kendiliğinden gelir")
	_perch(foe)
	foe.guests.invite("tukenmez")
	foe.hearts = 7
	_run(2.2, false)
	check(foe.robbed >= 0.0 and foe.hearts == 6 and not foe.armed(), "TÜKENMEZ kılıcı çalar")
	foe.pad.tap = true
	_run(0.05, false)
	check(foe.slash.is_empty(), "kılıçsız kesilmez")
	foe.hearts = 3
	_run(8.0, false)
	check(foe.armed() and foe.hearts == 6 and foe.seen.has("kayit"), "eski kayda dönülür: kılıç ve o anki kalpler geri gelir (%d)" % foe.hearts)
	_perch(foe)
	foe.guests.invite("tukenmez")
	for i in 200:
		var pen: Dictionary = foe.guests.find("tukenmez")
		if pen.is_empty() or pen.age >= pen.warn - 0.02:
			break
		_run(STEP * 1.01, false)
	foe.pad.alt = true
	_run(1.0, false)
	check(foe.armed() and foe.hearts == 99 and foe.hp < foe.max_hp, "karşılanan TÜKENMEZ kuşa saplanır")
	_perch(foe)
	foe.hp = foe.max_hp * 0.9
	foe.guests.invite("kedi")
	_run(12.0, false)
	check(foe.hp > foe.max_hp * 0.92, "kedi kulağını ısırır, kuş can kazanır")
	_perch(foe)
	foe.hp = foe.max_hp * 0.9
	foe.guests.invite("kedi")
	foe.me = foe.guests.here[0].at + Vector2(26, 0)
	foe.pad.aim = foe.guests.here[0].at
	foe.pad.tap = true
	_run(8.0, false)
	check(foe.hp <= foe.max_hp * 0.9 and foe.guests.here.is_empty(), "vurulan kedi kaçar")
	_perch(foe)
	foe.move = foe.Move.REST
	foe.guests.invite("kutu")
	var box: Dictionary = foe.guests.here[0]
	foe.me = box.at + Vector2(0, 24)
	for i in 200:
		foe.pad.aim = box.at + Vector2.from_angle(i * 0.2) * 40.0
		foe.hearts = 99
		_run(STEP * 1.01, false)
	check(foe.guests.asleep() and foe.casting == "", "müzik kutusu çaldıkça kuş uyur")
	check(foe.guests.songs.size() > 0 and foe.gain() > 1.5, "şarkı sözleri yükselir, uyurken çok acır")
	_run(12.0, false)
	check(not foe.guests.asleep(), "müzik bitince uyanır")
	_perch(foe)
	foe.guests.invite("kutu")
	box = foe.guests.here[0]
	for i in 900:
		foe.me = box.at + Vector2(0, 24)
		foe.pad.aim = box.at + Vector2.from_angle(i * 0.3) * 40.0
		foe.hearts = 99
		_run(STEP * 1.01, false)
	check(foe.guests.find("kutu").is_empty() and not foe.guests.asleep(), "durmadan çevrilen kutunun yayı kopar")
	# Slot ve jackpot.
	_perch(foe, 1)
	foe.guests.spins = 2
	foe.guests._pull_lever(false)
	check(foe.guests.slot.win, "üçüncü dönüş hep tutar")
	_run(4.0, false)
	check(foe.guests.jack_ready, "üç aynı: JACKPOT hazır")
	foe._enter(foe.Move.REST)
	foe._begin()
	check(foe.jack > 0.0 and foe.dancing() and is_equal_approx(foe.gain(), 1.0), "dans ederken zırhı açıktır")
	foe._cast("simsek")
	check(is_equal_approx(foe.gain(), foe.ARMOR), "dans dışında hasar düşer")
	var slow: float = foe.pace()
	foe._cast("dans")
	check(foe.pace() > slow, "dans ettikçe hızlanır")
	for i in 100:
		foe.hearts = 99
		_run(0.25, false)
		if foe.jack <= 0.0 and foe.move == foe.Move.DAZE:
			break
	check(foe.jack <= 0.0 and foe.move == foe.Move.DAZE, "şansı bitince sersemler")
	_rules_duello(foe)
	# Formlar, son jeton, son sahne, ödül.
	foe = _new_game("kus", true)
	foe.hearts = 99
	foe.most_hearts = 99
	foe.finish_page()
	check(foe.move == foe.Move.TURN and is_equal_approx(foe.hp, foe.page_floor()), "form biter, yumak kesilmeyi bekler")
	_run(9.0)
	check(foe.page == 1 and _game.deep_page == 1, "yumak kesilince mavi kuş çıkar")
	foe.finish_page()
	_run(9.0)
	check(foe.page == 2, "sonra gece efendisi")
	foe.jacks = 0
	foe.finish_page()
	check(foe.move == foe.Move.SPIN and foe.hp > 0.0, "hiç tutturamadıysa son jetonu atar")
	for i in 60:
		_run(0.1, false)
		if foe.jack > 0.0:
			break
	check(foe.jack > 0.0, "son jeton hep tutar")
	foe.finish_page()
	check(foe.move == foe.Move.LAST, "sonra küçülür")
	foe.pad.clear()
	_run(6.0, false)
	check(foe.stage == 1 and _game.progress.deep_wins.is_empty(), "yanına gidilmeden bitmez")
	var gain := _game.progress.global_gain()
	_run(14.0)
	check(_game.progress.deep_wins.get("kus", 0) == 1 and _game.progress.global_gain() > gain * 1.4, "birlikte oynanınca biter, gelir artar")
	foe = _new_game("kus", true, 1)
	check(foe.page == 1, "yenilen aynı formdan sürdürür")
	for what: String in foe.GUEST_LIST:
		foe = _new_game("kus", true, 1)
		foe.hearts = 99
		foe.demo(what)
		_run(6.0)
		check(foe.seen.size() > 0 or foe.move != foe.Move.REST, "F2: " + what)
	var p := W3Progress.new()
	p.on_disk = false
	p.opened = W3Progress.COINS
	check(p.deep_in(18) == "", "iş bitmeden merdiven yok")
	for item: Dictionary in W3Progress.job_list("muze").slice(0, W3Progress.NEED):
		p.jobs["muze:" + item.id] = float(item.need)
	check(p.deep_in(18) == "kus", "beş iş bitince merdiven iner")


## Düello atışlarını bekler; parry ise tam değerken karşılar. Süreyi döner.
func _fight_duel(foe: Node, parry: bool) -> float:
	var spent := 0.0
	while not foe.duel.is_empty() and spent < 15.0:
		foe.pad.alt = parry and foe.shots.any(func(shot: Dictionary) -> bool: return not shot.mine and shot.late <= 0.0 and (shot.at as Vector2).distance_to(foe.me) < 40.0)
		_run(STEP * 1.01, false)
		foe.pad.alt = false
		spent += STEP
	return spent


# Saygı düellosu ve altın nota.
func _rules_duello(foe: Node) -> void:
	# Kendiliğinden: saygıyla üçüncü forma gelene bir kez.
	for row: Array in [[2, 0, true], [1, 0, false], [3, 1, false]]:
		_perch(foe, 1)
		foe.seen.erase("duello")
		foe._duel_pending = false
		foe.respect = row[0]
		foe.anger = row[1]
		foe._next_form()
		foe.hearts = 99
		_run(4.0, false)
		check(foe.seen.has("duello") == row[2], "saygı %d öfke %d: düello %s" % [row[0], row[1], "başlar" if row[2] else "yok"])
	# Uzaktan bile üçü de karşılanabilir; o sırada misafir gelmez.
	for far: float in [90.0, 560.0]:
		_perch(foe, 2)
		foe.at = Vector2(60.0 + far, 200)
		foe.goal = foe.at
		foe.me = Vector2(40, 210)
		foe._start_duel()
		foe.guests._wait = 0.0
		foe.guests.strikes = 999
		foe.guests.counted()
		check(foe.guests.here.is_empty(), "düelloda misafir çıkmaz")
		var full: float = foe.hp
		var spent := _fight_duel(foe, true)
		check(foe.move == foe.Move.DAZE and foe.hearts == 99 and foe.hp < full - 20.0, "üç karşılama dengesini bozar (uzaklık %.0f, %.1f sn, %d kalp)" % [far, spent, foe.hearts])
	# Dengesi dolmak üzereyken de düello yarıda kalmaz.
	_perch(foe, 2)
	foe.at = Vector2(300, 200)
	foe.stagger = 0.94
	foe._start_duel()
	foe._tilt(0.09)
	foe._tilt(0.09)
	check(not foe.duel.is_empty() and foe.move == foe.Move.CAST, "düello yarıda kesilmez")
	_fight_duel(foe, true)
	check(foe.move == foe.Move.DAZE, "sonunda yine sersemler")
	# Karşılamayan: en çok üç kalp, sonra dövüş sürer, düello bir daha gelmez.
	_perch(foe, 2)
	foe._start_duel()
	var lasted := _fight_duel(foe, false)
	check(lasted < 9.0 and foe.duel.is_empty() and foe.hearts < 99 and foe.hearts >= 96 and foe.stagger < 1.0, "karşılamayan kalp kaybeder, düello biter (%.1f sn, %d)" % [lasted, 99 - foe.hearts])
	foe.seen.erase("duello")
	foe.respect = 3
	for i in 30:
		_run(0.2, false)
		foe.hearts = 99
	check(foe.casting != "" or not foe._levels.is_empty() and foe.duel.is_empty(), "düellodan sonra saldırılar sürer")
	check(not foe.seen.has("duello"), "düello bir kezdir")
	# Kılıç çalınmışken başlamaz, gelince başlar.
	_perch(foe, 2)
	foe.respect = 2
	foe._duel_pending = true
	foe.rob()
	foe._enter(foe.Move.REST)
	_run(1.5, false)
	check(foe.duel.is_empty() and foe._duel_pending, "kılıçsızken düello beklenir")
	# Temizlik.
	for how: String in ["form", "son"]:
		_perch(foe, 1 if how == "form" else 2)
		foe._start_duel()
		foe.armor_break = 2.0
		foe.haste_sword = 3.0
		if how == "form":
			foe.form_done()
		else:
			foe.dead()
		check(foe.duel.is_empty() and foe.armor_break == 0.0 and foe.haste_sword == 0.0 and foe._plan.is_empty(), how + " bitince düello ve kırık zırh kalmaz")
	# Altın nota.
	_perch(foe, 1)
	foe._start_jack()
	foe._cast("dans")
	foe.at = Vector2(320, 176)
	foe.me = Vector2(40, 320)
	var golds := 0
	for i in 200:
		_run(STEP * 1.01, false)
		foe.hearts = 99
		golds = maxi(golds, foe.shots.filter(func(shot: Dictionary) -> bool: return shot.has("gold")).size())
		if not foe.dancing():
			break
	check(golds > 0 and golds <= 2, "dansta altın nota uçar (%d)" % golds)
	for kind: String in ["düz", "altın"]:
		_perch(foe, 1)
		foe._start_jack()
		foe._cast("dans")
		foe._plan.clear()
		foe._shoot("nota", foe.me + Vector2(50, 0), Vector2(-150, 0), {"gold": true} if kind == "altın" else {})
		foe.pad.alt = true
		_run(0.1, false)
		foe.pad.alt = false
		check((foe.armor_break == 2.0) == (kind == "altın"), kind + " nota: zırh %s" % ("kırılır" if kind == "altın" else "durur"))
		foe._swing(true)
		check((foe._swing_wait < foe.SLASH_WAIT * 0.9) == (kind == "altın"), kind + " nota: kılıç hızı")
		_run(0.5, false)
		foe._cast("simsek")
		check(is_equal_approx(foe.gain(), 1.0 if kind == "altın" else foe.ARMOR), kind + " nota: dans bitince hasar x%.2f" % foe.gain())
		foe.me = Vector2(40, 320)
		foe.hearts = 99
		_run(2.1, false)
		foe.casting = "simsek"
		foe.move = foe.Move.CAST
		check(foe.jack > 0.0 and is_equal_approx(foe.gain(), foe.ARMOR), kind + " nota: iki saniye sonra zırh yerinde")
	foe = _by_f2("kus", "duello")
	check(foe.page == 2 and not foe.duel.is_empty() and foe.banner() != "", "F2: düello başlar")
	foe = _by_f2("kus", "dans")
	check(foe.dancing(), "F2: altın notalı dans başlar")


func _perch(foe: Node, page := 0) -> void:
	foe.lesson = 0
	foe.page = page
	foe._clear()
	foe.guests._wait = 9999.0
	foe.guests._spin_wait = 9999.0
	foe.guests.strikes = 0
	foe.move = foe.Move.DAZE
	foe.patience = 9999.0
	foe.clock2 = 0.0
	foe.hp = foe.max_hp * foe.page_top()
	foe.at = Vector2(480, 200)
	foe.me = Vector2(150, 230)
	foe.slash = {}
	foe.guard = 0.0
	foe._guard_wait = 0.0
	foe._swing_wait = 0.0
	foe._dash_wait = 0.0
	foe._dash_left = 0.0
	foe.robbed = -1.0
	foe.pull = 0.0
	foe.anger = 0
	foe.respect = 0
	foe.safe = 0.0
	foe.pad.clear()
	foe.hearts = 99
	foe.most_hearts = 99
	foe.lost = -1.0


func _live_kus() -> void:
	_open_view()
	var foe: Node = _new_game("kus", false, 0, true)
	_game.set_process(true)
	for i in 200:
		await get_tree().create_timer(0.03).timeout
		if not foe.shots.is_empty() and (foe.shots[0].at as Vector2).distance_to(foe.me) < 46.0:
			_point(foe.shots[0].at)
			await get_tree().process_frame
			await _press(&"attack")
			break
	await get_tree().create_timer(0.2).timeout
	check(foe.lesson == 2, "sol tık keser, ders ilerler (%d)" % foe.lesson)
	for i in 1500:
		await get_tree().process_frame
		if not foe.shots.is_empty() and foe.shots[0].kind == "alev" and (foe.shots[0].at as Vector2).distance_to(foe.me) < 44.0:
			_right(foe.shots[0].at)
			break
	await get_tree().create_timer(0.3).timeout
	check(foe.lesson == 3, "sağ tık karşılar, ders ilerler (%d)" % foe.lesson)
	for i in 1500:
		await get_tree().process_frame
		if not foe.shots.is_empty() and foe.shots.any(func(shot: Dictionary) -> bool: return (shot.at as Vector2).distance_to(foe.me) < 34.0):
			await _press(&"w3_jump")
			break
	await get_tree().create_timer(0.4).timeout
	check(foe.lesson == 0, "Boşluk atılır, ders biter (%d)" % foe.lesson)
	foe.demo("kutu")
	var box: Dictionary = foe.guests.here[0]
	foe.me = box.at + Vector2(0, 24)
	foe.hearts = 99
	for i in 150:
		_point((box.at as Vector2) + Vector2.from_angle(i * 0.35) * 42.0)
		await get_tree().process_frame
	check(box.wound > 1.0, "fare çevrilince kutu kurulur (%.1f)" % box.wound)


func _live_acik() -> void:
	_open_view()
	var foe: Node = _new_game("acik", false, 0, true)
	_game.set_process(true)
	await get_tree().create_timer(1.6).timeout
	_point(foe.wins[0].at)
	await get_tree().create_timer(0.1).timeout
	await _press(&"attack")
	check(foe.lesson == 2 and foe.slots[0].get("kind", "") == "yumruk", "sol tık küçültür")
	await get_tree().create_timer(3.2).timeout
	check(foe.lesson == 3, "çubukta büyür")
	_point(foe.at)
	await get_tree().create_timer(0.05).timeout
	_right(foe.at)
	await get_tree().create_timer(0.8).timeout
	check(foe.lesson == 4, "sağ tık Boss'un üstünde açar")
	await get_tree().create_timer(3.6).timeout
	check("boss_acik" in _game.progress.seen, "ders fareyle biter")
	# Çubuktan sürükleyip bırakmak da açar.
	foe.demo("cift")
	_point(foe.slot_area(1).get_center())
	await get_tree().create_timer(0.1).timeout
	await get_tree().process_frame
	Input.action_press(&"attack")
	await get_tree().create_timer(0.1).timeout
	_point(foe.at)
	await get_tree().create_timer(0.1).timeout
	Input.action_release(&"attack")
	await get_tree().create_timer(0.1).timeout
	check(foe.slots[1].is_empty() and not foe.slots[0].is_empty(), "çubuktan sürüklenen bırakılan yerde açılır")
	foe.finish_page()
	await get_tree().create_timer(0.7).timeout
	for i in 60:
		_point(Vector2(260 + 120 * (i % 2), 180))
		await get_tree().process_frame
	await get_tree().create_timer(0.2).timeout
	check(foe.page == 1, "fare sallanınca uyanır (%.2f)" % foe.shake)
	foe.demo("son")
	await get_tree().create_timer(1.9).timeout
	_point(foe.BUTTON)
	await get_tree().create_timer(0.1).timeout
	await _press(&"attack")
	check(foe.stage == 1, "düğmeye basılır")
	await get_tree().create_timer(0.7).timeout
	_point(foe.at)
	await get_tree().create_timer(0.05).timeout
	await _press(&"attack")
	check(foe.stage == 2, "Boss küçülür")
	await get_tree().create_timer(3.2).timeout
	_point(foe.BUTTON)
	await get_tree().create_timer(0.05).timeout
	_right(foe.BUTTON)
	await get_tree().create_timer(6.8).timeout
	check(_game.progress.deep_wins.has("acik") and _game.kat == null, "Boss kapanır, odaya dönülür")


func _right(at: Vector2) -> void:
	for down: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_RIGHT
		event.pressed = down
		event.position = at
		event.global_position = at
		_view.push_input(event, true)


# Kare başında basılır, yoksa oyun "bu karede basıldı"yı kaçırır.
func _press(action: StringName) -> void:
	await get_tree().process_frame
	Input.action_press(action)
	await get_tree().create_timer(0.08).timeout
	Input.action_release(action)
	await get_tree().create_timer(0.08).timeout


func _shots(id: String, folder: String, scenes: Array) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	_open_view()
	for scene: String in scenes:
		seed(3)
		var what := scene.get_slice("+", 0)
		var wait := float(scene.get_slice("+", 1)) if "+" in scene else 1.6
		var page := int(what.trim_prefix("form")) if what.begins_with("form") else 0
		var foe := _new_game(id, false, page, what == "ders")
		foe.hearts = 99
		# Açılış perdesi kalksın.
		await get_tree().create_timer(1.1).timeout
		if what == "oda":
			var spot: int = W3Progress.DEEP.filter(func(item: Dictionary) -> bool: return item.id == id)[0].room
			_game.leave_kat()
			for item: Dictionary in W3Progress.job_list(_game.rooms[spot].data.id).slice(0, W3Progress.NEED):
				_game.progress.jobs[_game.rooms[spot].data.id + ":" + item.id] = float(item.need)
			if wait > 5.0:
				_game.progress.deep_wins = {id: 1}
				_game.progress.imza = [[-1.0, 0.2, -0.5, -0.6, 0.0, 0.5, 0.5, -0.5, 1.0, 0.3]]
			var room := _game.rooms[spot]
			_game.player.position = Vector2(room.data.inward(W3Room.DEEP_AT) + 40, room.data.floor_y())
			_game._look = _game._aim_camera()
			for i in 90:
				_game.tick(STEP)
				_game._move_camera(STEP)
				if i % 10 == 0:
					await get_tree().process_frame
			# Oda perdesi kalksın.
			await get_tree().create_timer(1.2).timeout
		else:
			if what == "ara":
				foe.call("finish_page")
			elif not what.begins_with("form") and what != "ders":
				for i in 3:
					if what in (W3Kats.fact(id, "POOLS") as Array)[i]:
						foe.page = i
						foe.hp = foe.max_hp * foe.page_top() * 0.9
				foe.call("demo", what)
			foe.hearts = foe.most_hearts
			for i in int(wait / STEP):
				foe.hearts = maxi(foe.hearts, 2)
				foe.bot(STEP)
				_game.tick_kat(STEP)
				if i % 12 == 0:
					await get_tree().process_frame
		for i in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		_view.get_texture().get_image().save_png("%s/%s.png" % [folder, scene.replace("+", "_")])
