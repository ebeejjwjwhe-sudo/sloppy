extends Node
## WORLD 4 v2 Bağımsız Test ve Denge Betiği.
## Çalıştırma (APPDATA ve LOCALAPPDATA mutlaka sloppy_sim içeren geçici klasörde olmalı!):
##   Godot_v4.8-stable_win64.exe --headless --path . res://docs/bekleyen_w45/w4/w4_self_test.tscn

const YolV2 := preload("res://docs/bekleyen_w45/w4/w4_yol_v2.gd")
const GameV2 := preload("res://docs/bekleyen_w45/w4/w4_game_v2.gd")

var _passed := 0
var _failed := 0


func _ready() -> void:
	if not OS.get_environment("APPDATA").contains("sloppy_sim"):
		push_error("GÜVENLİK: APPDATA 'sloppy_sim' içermiyor! Gerçek kayda dokunmamak için çıkılıyor.")
		get_tree().quit(1)
		return
	call_deferred("_run_all")


func check(ok: bool, title: String) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("  [KALDI] ", title)


func _run_all() -> void:
	seed(42)
	print("=== W4 v2 SELF TEST BAŞLADI ===")
	_test_rules()
	await _test_ui_viewport()
	_test_bot_balance(12, 1)
	print("=== SONUÇ: %d geçti, %d kaldı ===" % [_passed, _failed])
	get_tree().quit(int(_failed > 0))


func _test_rules() -> void:
	# 1) Geriye uyumlu temel W4Yol API kontrolleri
	var yol := YolV2.new()
	yol.on_disk = false
	yol.start()
	yol.foes.clear()
	yol._due.clear()
	check(yol.state == "yol" and yol.slots.size() == YolV2.SLOTS, "yürüyüş başlar ve 6 yuva açılır")
	for pair: String in YolV2.PAIRS:
		check(YolV2.TILES.has(pair.get_slice("+", 0)) and YolV2.TILES.has(pair.get_slice("+", 1)), "çift taşları geçerli: " + pair)
	for fid: String in YolV2.FUSIONS:
		var f := YolV2.FUSIONS[fid]
		check(YolV2.TILES.has(f.a) and YolV2.TILES.has(f.b), "kaynaşma taşları geçerli: " + fid)

	var hits: Array[float] = []
	yol.happened.connect(func(event: StringName, detail: Dictionary) -> void:
		if event == &"hit":
			hits.append(detail.amount))
	yol._spawn("dugum", 20.0)
	yol.slots.assign([{"id": "zipla", "lv": 1}, {"id": "kilic", "lv": 1}, {}, {}, {}, {}])
	yol._foot()
	yol._foot()
	check(hits.size() == 1 and is_equal_approx(hits[0], 18.0), "zıpla+kılıç: üç kat hasar (%s)" % [hits])

	hits.clear()
	yol.cursor = 2
	yol.last = ""
	yol.way = -1
	yol._foot()
	yol._foot()
	check(yol.last == "zipla" and hits.size() == 2 and is_equal_approx(hits[1], 6.0), "geri yürüyünce sıra ters: vur kaç (%s)" % [hits])

	# Kalkan & düğüm & DÜĞÜM counterplay
	yol.air = 0.0
	yol.shield = 1
	var hp_before := yol.hp
	yol.struck(5.0, {"boss": true})
	check(yol.hp == hp_before and yol.shield == 0, "kalkan darbeyi yutar")

	yol.slots[1]["tied"] = true
	yol.swap(0, 1)
	check(yol.slots[0].id == "zipla", "bağlı yuva taşınmaz")
	var dugum_hp := float(yol.foes[0].hp)
	yol._backs = 0
	yol.way = -1
	for i in 3:
		yol._foot()
	check(not yol.slots[1].has("tied"), "geri 3 adım düğümü çözer")
	check(float(yol.foes[0].hp) < dugum_hp and float(yol.foes[0].stun) > 0.0, "DÜĞÜM counterplay: ip kopunca geri tepme + sersemlik")

	# 2) Sv.3 EVRİM testi
	var evolved_fired := [false]
	yol.happened.connect(func(ev: StringName, _d: Dictionary) -> void:
		if ev == &"evolve":
			evolved_fired[0] = true)
	yol.put({"id": "zipla", "lv": 1}, 0)
	check(yol.slots[0].lv == 2 and not YolV2.is_evolved(yol.slots[0]), "Sv.2 henüz evrim değil")
	yol.put({"id": "zipla", "lv": 1}, 0)
	check(yol.slots[0].lv == 3 and YolV2.is_evolved(yol.slots[0]) and evolved_fired[0], "Sv.3 EVRİM açılır")
	check("zipla" in yol.evolved_seen, "evrim kalıcı listeye yazılır")

	# 3) KAYNAŞMA testi (ÖRS + tek yuvaya inme + boş yuva açma)
	yol.slots[0] = {"id": "kilic", "lv": 2}
	yol.slots[1] = {"id": "ates", "lv": 2}
	check(yol.can_fuse_slots(0, 1, false) == "", "ÖRS yoksa kampta kaynaşma kapalı")
	check(yol.can_fuse_slots(0, 1, true) == "ates_kilic", "ÖRS olayında Sv.2+Sv.2 kaynaşabilir")
	yol.houses["ors"] = 1
	check(yol.can_fuse_slots(0, 1, false) == "ates_kilic", "ÖRS Sv.1 kampta kaynaşma açar")
	check(yol.fuse(0, 1, false), "kaynaşma gerçekleşir")
	check(yol.slots[0].id == "ates_kilic" and yol.slots[1].is_empty(), "kaynaşma tek yuvaya iner, 2. yuva boşalır")
	check("ates_kilic" in yol.fusions_seen, "kaynaşma kalıcı koleksiyona eklenir")
	var prev_foes_hp := float(yol.foes[0].hp)
	yol.cursor = -1
	yol.way = 1
	yol._foot()
	check(float(yol.foes[0].hp) < prev_foes_hp and float(yol.foes[0].burn) > 0.0, "ALEV KILICI hem keser hem yakar")

	# 4) Yeni Düşman Arketipleri
	yol.foes.clear()
	var kalkanli := yol._spawn("kalkanli", 20.0)
	check(int(kalkanli.armor) == 2, "kalkanli 2 zırhla doğar")
	var khp := float(kalkanli.hp)
	yol.hurt(kalkanli, 5.0, "kilic")
	check(int(kalkanli.armor) == 1 and is_equal_approx(float(kalkanli.hp), khp), "kılıç zırha takılır")
	yol.slots[0] = {"id": "tekme", "lv": 1}
	yol.cursor = -1
	yol._foot()
	check(int(kalkanli.armor) == 0 and float(kalkanli.hp) < khp, "tekme zırhı tek vuruşta kırar")

	yol.foes.clear()
	var bomba := yol._spawn("bomba", 20.0)
	yol.shield = 0
	yol.air = 0.0
	var hp_pre_blast := yol.hp
	yol.hurt(bomba, 999.0, "kilic")
	check(yol.hp < hp_pre_blast, "bomba ölürken yakındaysa patlar")

	# 5) MAKAS ADIM & Koşu Nefes Patlaması
	yol.foes.clear()
	yol.hp = yol.most_hp
	yol._prev_way = 1
	yol._switch_cd = 0.0
	yol.way = -1
	yol.tick(0.05)
	check(yol.scissor_ready, "yön değiştirince MAKAS ADIM açılır")
	yol.way = 1
	yol.running = true
	yol.breath = 0.01
	yol._sprint_time = 1.2
	var burst_fired := [false]
	yol.happened.connect(func(ev: StringName, _d: Dictionary) -> void:
		if ev == &"sprint_burst":
			burst_fired[0] = true)
	yol.tick(0.1)
	check(burst_fired[0], "koşu nefesi bitince NEFES PATLAMASI tetiklenir")

	# 6) Boss Counterplay: SAKIZ & SOL TEK
	yol.foes.clear()
	var sakiz := yol._spawn("sakiz", 20.0)
	var sakiz_hp := float(sakiz.hp)
	yol.way = -1
	yol._tie = 0.0
	yol._trick(sakiz, 0.1)
	check(float(sakiz.hp) < sakiz_hp and float(sakiz.stun) > 0.0, "SAKIZ counterplay: geri yürüyen sakızı geri teper")

	yol.foes.clear()
	var soltek := yol._spawn("soltek", 20.0)
	var st_hp := float(soltek.hp)
	yol._mirror(soltek, "kalkan")
	check(float(soltek.hp) < st_hp and float(soltek.stun) > 0.0, "SOL TEK counterplay: kalkan aynalanınca tökezler")

	# 7) Yol Olayları
	for ev_id: String in YolV2.ROAD_EVENTS:
		yol.trigger_event_now(ev_id)
		check(yol.state == "olay", "yol olayı açılır: " + ev_id)
		var out := yol.choose_event(0)
		check(yol.state == "yol" and out != "", "yol olayı çözülür: " + ev_id)

	# 8) Yeni Köy Binaları (TEZGÂH yenileme, DOLAP başlangıç taşı, YANKI)
	yol.laces = 2000
	for h in YolV2.HOUSES:
		check(yol.build(h), "köy binası kurulur: " + str(h.id))
	check(yol.set_starter("ates"), "DOLAP başlangıç taşı seçilir")
	yol.start()
	check(yol.slots[0].id == "ates", "seçilen başlangıç taşı 0. yuvada başlar")
	yol._arrive()
	check(yol.state == "kamp" and yol.rerolls == 1, "TEZGÂH kampta yenileme hakkı verir")
	check(yol.reroll_camp() and yol.rerolls == 0, "kamp yenilemesi çalışır")

	# 9) Kayıt, geriye uyumluluk (eski W4Yol JSON) ve bozuk kayıt dayanıklılığı
	yol.on_disk = true
	yol.store()
	var back := YolV2.new()
	back.restore()
	check(back.laces == yol.laces and back.house("ors") == yol.house("ors") and back.starter_tile == "ates", "v2 kaydı tam geri gelir")
	check("ates_kilic" in back.fusions_seen and "zipla" in back.evolved_seen, "evrim ve kaynaşma kaydı korunur")

	# Eski v1 formatı yükleme testi
	var f_old := FileAccess.open(YolV2.SAVE, FileAccess.WRITE)
	f_old.store_string('{"laces":77,"houses":{"firin":2,"demirci":1},"best":5,"wins":1,"seen":["zipla+kilic"]}')
	f_old.close()
	var v1_load := YolV2.new()
	v1_load.restore()
	check(v1_load.laces == 77 and v1_load.house("firin") == 2 and v1_load.house("ors") == 0 and v1_load.wins == 1, "eski v1 kaydı %100 uyumlu yüklenir")

	for junk: String in ["", "[1]", '{"laces":"x","houses":[1],"best":1e999,"seen":{},"evolved_seen":123}']:
		var f_bad := FileAccess.open(YolV2.SAVE, FileAccess.WRITE)
		f_bad.store_string(junk)
		f_bad.close()
		var safe := YolV2.new()
		safe.restore()
		check(safe.laces == 0 and safe.house("firin") == 0 and safe.evolved_seen.is_empty(), "bozuk kayıt güvenle yutulur: " + junk.left(12))


func _test_ui_viewport() -> void:
	print("--- SubViewport UI & Çizim Testi ---")
	var vp := SubViewport.new()
	vp.size = Vector2i(640, 360)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)

	var game := GameV2.new()
	game.yol.on_disk = false
	game.yol.laces = 400
	game.yol.houses = {"firin": 2, "demirci": 1, "taban": 1, "ors": 1, "tezgah": 1, "yanki": 1, "dolap": 1}
	vp.add_child(game)
	await get_tree().process_frame
	await get_tree().process_frame

	# Köy + Tarif Defteri çizimi
	game._codex_open = true
	await get_tree().process_frame
	game._codex_open = false
	await get_tree().process_frame
	check(game.yol.state == "koy", "UI: köy ekranı hatasız çizildi")

	# Yürüyüş + sürükleme önizlemesi
	game.yol.start()
	game.yol.slots[0] = {"id": "kilic", "lv": 2}
	game.yol.slots[1] = {"id": "ates", "lv": 2}
	game._drag = 0
	game.mouse = game._belt(1).get_center()
	for i in 4:
		await get_tree().process_frame
	game._drag = -1
	check(game.yol.state == "yol", "UI: yürüyüş ve sürükleme önizlemesi hatasız çizildi")

	# Yol Olayı
	game.yol.trigger_event_now("tas_orsu")
	await get_tree().process_frame
	check(game.yol.state == "olay", "UI: yol olayı ekranı hatasız çizildi")
	game.yol.choose_event(0)
	await get_tree().process_frame

	# Kamp (kaynaşma + yenileme)
	game.yol.slots[0] = {"id": "zipla", "lv": 2}
	game.yol.slots[1] = {"id": "tekme", "lv": 2}
	game.yol._arrive()
	await get_tree().process_frame
	check(game.yol.state == "kamp", "UI: kamp ekranı hatasız çizildi")

	# F2 Hileleri: 3 Boss + Son ekranı
	var cheats := game._cheats()
	check(cheats.size() >= 10, "UI: F2 hile menüsü eksiksiz (%d satır)" % cheats.size())
	for b_idx in 3:
		(cheats[b_idx][1] as Callable).call()
		for f in 3:
			await get_tree().process_frame
	game.yol.struck(9999.0, {"boss": true})
	await get_tree().process_frame
	check(game.yol.state == "son", "UI: 3 Boss ve son ekranı hatasız çizildi")

	game.queue_free()
	vp.queue_free()
	await get_tree().process_frame


func _test_bot_balance(runs: int, seed_val: int) -> void:
	print("--- %d Koşuluk Bot Denge Simülasyonu (seed=%d) ---" % [runs, seed_val])
	seed(seed_val)
	var yol := YolV2.new()
	yol.on_disk = false
	var sum_time := 0.0
	var wins_count := 0
	var first_win := -1
	for run in runs:
		yol.bot()
		yol.clock = 0.0
		var left := 60 * 60 * 20
		while yol.state not in ["son", "koy"] and left > 0:
			left -= 1
			yol.bot()
			yol.tick(1.0 / 60.0)
		sum_time += yol.clock
		var won := yol.hp > 0.0
		if won:
			wins_count += 1
			if first_win < 0:
				first_win = run + 1
		print("%2d. koşu: yürüyüş %2d%s, %.1f dk, %2d düşman, evrim:%d kayn:%d olay:%d, bağcık:%d" % [
			run + 1, yol.leg + 1, " KAZANDI" if won else "", yol.clock / 60.0, yol.kills,
			yol.run_evolutions, yol.run_fusions, yol.run_events, yol.laces
		])
	var counts := yol.discovered_counts()
	print("ÖZET: toplam %.1f dk | kazanan %d/%d (ilk zafer: %d. koşu) | keşif: çift %d/%d, evrim %d/%d, kaynaşma %d/%d" % [
		sum_time / 60.0, wins_count, runs, first_win,
		counts.pairs, counts.pairs_total, counts.evos, counts.evos_total, counts.fusions, counts.fusions_total
	])
	check(wins_count >= 1, "bot 12 koşuda en az 1 kez oyunu bitirir")
	check(counts.pairs >= 4, "bot en az 4 çift keşfeder")
	check(counts.evos >= 1 or counts.fusions >= 1, "bot evrim veya kaynaşma açar")
