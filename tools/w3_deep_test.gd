extends Node
## Derin Boss'ları (W3KatBoss) dener. APPDATA "sloppy_sim" içeren bir klasöre yönlendirilmiş olmalı.
##   --headless res://tools/w3_deep_test.tscn -- <id> bot [sayı] [tohum]      robot baştan sona dövüşür: süre, darbe, formlar, kullanılan şekiller
##   --headless res://tools/w3_deep_test.tscn -- <id> kural                    basyapit ya da duzelt: Boss'un kuralları tek tek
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
			_bot(args[0], int(args[2]) if args.size() > 2 else 3, int(args[3]) if args.size() > 3 else 1)
			get_tree().quit()
		"kural":
			if args[0] == "duzelt":
				_rules_duzelt()
			else:
				_rules()
			print("SONUÇ: %d geçti, %d kaldı" % [_passed, _failed])
			get_tree().quit(1 if _failed > 0 else 0)
		"canli":
			if args[0] == "duzelt":
				await _live_duzelt()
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


func _bot(id: String, count: int, first: int) -> void:
	for n in count:
		seed(first + n)
		var foe := _new_game(id, true)
		var real := foe.most_hearts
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
			for i in 90:
				_game.tick(STEP)
				_game._move_camera(STEP)
				if i % 10 == 0:
					await get_tree().process_frame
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
