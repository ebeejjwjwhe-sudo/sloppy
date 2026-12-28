extends Node
# Arayuz ve karakterlerin ekran goruntulerini alir. Kaydi ezmemek icin APPDATA'yi gecici klasore yonlendirin:
#   Godot.exe --audio-driver Dummy --path . res://tools/shots.tscn -- <cikti klasoru> [ad,ad,...]
# Bittekin bolumleri (bit_*) kaydi sifirlar ve menuye doner: `audio` bolumunu onlarla ayni kosuda verme, ayri surecte calistir.

var gm: Node
var spawner: CockroachSpawner
var out := ""
var only: PackedStringArray = []


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	if args.size() > 1:
		only = args[1].split(",")
	_play.call_deferred()


func _want(id: String) -> bool:
	return only.is_empty() or id in only


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _snap(id: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(id + ".png"))


func _find(script: String) -> Node:
	for node in get_tree().root.find_children("*", "", true, false):
		if node.get_script() != null and node.get_script().resource_path.ends_with(script):
			return node
	return null


func _level(id: String, level: int) -> void:
	for data: UpgradeData in gm.get_upgrades():
		if data.id == id:
			gm.upgrade_levels[id] = mini(level, data.max_level)
			gm._purchased[id] = data


# KES-YAPIŞTIR: ilk yarım, eldeki yarım, doğan melez, orijinal, çok kafalı melez ve kalabalık masa.
func _cut_paste() -> void:
	var desk: MelezDesk = get_tree().get_first_node_in_group(MelezDesk.GROUP)
	desk.scripted_hand = Vector2(40, 330)
	gm.debug_freeze_timer = true
	gm.start_run()
	await _wait(0.6)
	desk.halves.clear()
	desk.held = {}
	desk.add_half("orb_tost", true, Vector2(210, 150))
	desk.add_half("roach_normal", false, Vector2(420, 170))
	desk.halves[0].vel = Vector2.ZERO
	desk.halves[1].vel = Vector2.ZERO
	await _wait(0.6)
	await _snap("kes_1_yarim")
	desk.scripted_hand = desk.halves[0].at
	await _wait(0.1)
	print("KONTROL yarim ele yapisti: ", not desk.held.is_empty())
	desk.scripted_hand = Vector2(320, 160)
	await _wait(0.25)
	await _snap("kes_2_elde")
	desk.scripted_hand = desk.halves[0].at
	await _wait(0.12)
	await _snap("kes_3_slak")
	print("KONTROL melez dogdu: ", desk.melezler.size() == 1 and gm.melez_found.has("orb_tost+roach_normal"), " ", MelezCatalog.title("orb_tost", "roach_normal"))
	desk.scripted_hand = Vector2(40, 330)
	await _wait(0.5)
	await _snap("kes_4_melez")
	for pair: Array in [["orb_cay", "orb_fare"], ["orb_kavanoz", "roach_tank"], ["orb_bsod", "orb_kumanda"]]:
		desk.snap({"id": pair[0], "top": true}, {"id": pair[1], "top": false}, Vector2(randf_range(120, 520), randf_range(100, 260)))
		await _wait(0.3)
	await _wait(0.3)
	await _snap("kes_5_suru")
	desk.snap({"id": "orb_disket", "top": true}, {"id": "orb_disket", "top": false}, Vector2(320, 180))
	await _wait(0.35)
	await _snap("kes_6_orijinal")
	desk._crown(desk.melezler[-1], "orb_tup")
	desk._crown(desk.melezler[-1], "roach_carrier")
	await _wait(0.5)
	await _snap("kes_7_kafa")
	print("KONTROL en cok ", MelezDesk.BASE_MELEZ, " melez: ", desk.melezler.size() <= MelezDesk.BASE_MELEZ, " kafa: ", desk.melezler[-1].heads.size())
	# Albüm ödülü: onuncu ayrı ucube.
	var life: float = gm.stat("melez_life")
	for id: String in MelezCatalog.PARTS:
		if gm.melez_found.size() < 9:
			gm.record_melez("roach_tank", id)
	print("KONTROL 9 ucubede odul yok: ", gm.melez_found.size() == 9 and gm.stat("melez_life") == life)
	desk.snap({"id": "roach_fast", "top": true}, {"id": "roach_fast", "top": false}, Vector2(200, 220))
	print("KONTROL 10. ucube odul verir: ", gm.melez_found.size() == 10 and is_equal_approx(gm.stat("melez_life"), life + 0.3))
	await _wait(0.4)
	await _snap("kes_9_odul")
	var before: int = gm.melez_found.size()
	gm.save_game()
	gm.load_game()
	print("KONTROL album kayitta kaldi: ", gm.melez_found.size() == before, " ", before)
	desk.scripted_hand = Vector2.INF
	gm.debug_freeze_timer = false
	gm.end_run("menu")
	gm.album_page = 1
	gm.is_slopdex_open = true
	await _wait(0.5)
	await _snap("kes_8_album")
	gm.album_page = 0
	gm.is_skill_tree_open = true
	await _wait(0.4)


# Kusturmatik ekonomisi: ilk Boss'tan once gardirop, bes Boss'un anahtari, eski kaydin tamamlanmasi.
# GECE BASKINI, ARAYÜZÜ KES ve Rıfkı'nın can barına oturması.
func _night_and_cut() -> void:
	var desk: MelezDesk = get_tree().get_first_node_in_group(MelezDesk.GROUP)
	var spawner: CockroachSpawner = get_tree().get_first_node_in_group(CockroachSpawner.GROUP)
	var night := NightRaid.one
	var cut := HudCut.one
	desk.scripted_hand = Vector2(40, 330)
	gm.debug_freeze_timer = true
	gm.start_run()
	await _wait(0.6)
	print("KONTROL kartsiz gorunmez: ", not night._screen.visible and not cut._screen.visible and not night.toggle())
	_level("gece", 1)
	_level("arayuz", 1)
	_level("guard", 1)
	gm._recalculate_stats()
	gm.start_run()
	await _wait(1.2)
	await _snap("gece_0_lamba")
	print("KONTROL isik kapandi: ", night.toggle() and gm.lights_out)
	for i in 14:
		spawner._spawn([Cockroach.Type.NORMAL, Cockroach.Type.FAST, Cockroach.Type.TANK][i % 3], Vector2(60 + i * 40, 60))
	await _wait(4.0)
	desk.snap({"id": "orb_cay", "top": true}, {"id": "orb_fare", "top": false}, Vector2(420, 170))
	await _wait(0.25)
	await _snap("gece_1_karanlik")
	await _wait(1.6)
	var share := minf(NightRaid.BEST, 1.0 + NightRaid.SHARE * night.age)
	night.toggle()
	print("KONTROL carpan ", night.mult, " bekleyen ", snappedf(share, 0.01), " kalabalik ", night._crowd.size())
	await _wait(0.12)
	await _snap("gece_2_sucustu")
	var prey := 0
	for bug: Cockroach in get_tree().get_nodes_in_group(Cockroach.GROUP):
		if prey < 3 and bug.can_take_damage():
			prey += 1
			bug.take_damage(99999.0)
	await _wait(0.9)
	await _snap("gece_3_kacis")
	await _wait(2.4)
	print("KONTROL gece bitti: ", night.phase == NightRaid.Phase.DAY, " kacan ", night.escaped.size(), " ezilen ", night.kills)
	# Makas
	for id: String in ["can", "canta", "saat"]:
		cut.rest = 0.0
		gm.heal_player(9999.0)
		print("KONTROL kesildi ", id, ": ", cut.slice(id))
		await _wait(0.2)
		await _snap("kes_%s_0" % id)
		for i in 5:
			spawner._spawn(Cockroach.Type.NORMAL, Vector2(240 + i * 40, 215 if id == "can" else 150))
		await _wait(2.6)
		print("KONTROL ", id, " yipranma ", snappedf(cut.wear, 0.1), " / ", snappedf(cut.strength(), 0.1), " saat ", gm.clock_out)
		await _snap("kes_%s_1" % id)
		if cut.part == id:
			cut.release(HudCut.slot(id).get_center())
		await _wait(0.2)
		print("KONTROL geri yapisti: ", cut.part.is_empty() and not gm.clock_out)
	cut.rest = 0.0
	cut._hold = "can"
	cut._held = 0.6
	cut._screen.queue_redraw()
	var before: float = gm.boss_progress
	print("KONTROL boss ucu: ", cut.slice("boss"), " ", gm.boss_progress - before)
	await _wait(0.4)
	await _snap("kes_boss")
	await _wait(1.0)
	# Tahterevalli
	gm.debug_freeze_timer = false
	gm.prestige = 0
	gm.start_boss_fight()
	await _wait(4.5)
	var boss: BossCockroach = spawner.boss
	boss.max_hp *= 40.0
	boss.hp = boss.max_hp
	boss._halt()
	boss._attack("sit")
	await _wait(1.0)
	await _snap("otur_0_golge")
	await _wait(1.6)
	await _snap("otur_1_oturdu")
	print("KONTROL oturuyor: ", boss.seated(), " akis x", gm.drain_load)
	var hp: float = boss.hp
	for i in 3:
		var tries := 0
		while boss._levers.size() <= i and boss.seated() and tries < 60:
			tries += 1
			spawner._try_hit(boss.lever())
			await get_tree().process_frame
	await _wait(0.3)
	await _snap("otur_2_firladi")
	await _wait(1.0)
	await _snap("otur_3_sersem")
	print("KONTROL firladi: can payi ", snappedf((hp - boss.hp) / boss.max_hp, 0.01), " sersem ", snappedf(boss.stun, 0.1), " akis x", gm.drain_load)


# Cuval ve gece kurallari: para bir kez carpilir, cekilen bocek oyuncuyu degil cuvali yorar, kacis kapisi her gece yeniden secilir.
func _sack_rules() -> void:
	var spawner: CockroachSpawner = get_tree().get_first_node_in_group(CockroachSpawner.GROUP)
	var night := NightRaid.one
	var cut := HudCut.one
	gm.debug_freeze_timer = true
	gm.debug_infinite_storage = true
	_level("gece", 1)
	_level("arayuz", 1)
	gm._recalculate_stats()
	gm.start_run()
	await _wait(1.0)
	spawner.set_process(false)
	cut.slice("canta")
	await _wait(0.7)
	var clear := func() -> void:
		for bug: Node in get_tree().get_nodes_in_group(Cockroach.GROUP):
			bug.remove_from_group(Cockroach.GROUP)
			bug.queue_free()
	var pays := []
	for electric: bool in [false, true]:
		clear.call()
		spawner._spawn(Cockroach.Type.NORMAL, cut.at + Vector2(30, 0))
		var bug: Cockroach = get_tree().get_nodes_in_group(Cockroach.GROUP)[-1]
		bug.position = cut.at + Vector2(30, 0)
		var before: float = gm.current_bytes
		gm.on_roach_killed(electric, false, false, 0.0, bug, 1000000.0)
		await _wait(0.5)
		pays.append(gm.current_bytes - before)
	print("KONTROL cuval parayi bir kez carpar: ", absf(pays[1] / pays[0] - 1.0) < 0.05, " oran ", snappedf(pays[1] / pays[0], 0.01))
	clear.call()
	var bites := [0]
	var count := func() -> void: bites[0] += 1
	gm.screen_bitten.connect(count)
	spawner._spawn(Cockroach.Type.CARRIER, cut.at + Vector2(60, 0))
	var bomb: Cockroach = get_tree().get_nodes_in_group(Cockroach.GROUP)[-1]
	bomb.position = cut.at + Vector2(36, 0)
	bomb.destination = cut.at
	bomb.set_meta(&"cuval", true)
	cut.wear = 0.0
	for i in 200:
		if not is_instance_valid(bomb):
			break
		await get_tree().process_frame
	print("KONTROL cuvaldaki patlama oyuncuyu isirmaz: ", bites[0] == 0 and cut.wear > 0.0, " isirik ", bites[0], " yipranma ", snappedf(cut.wear, 0.1))
	gm.screen_bitten.disconnect(count)
	cut.restore()
	clear.call()
	await _wait(0.1)
	night.rest = 0.0
	spawner._spawn(Cockroach.Type.TANK, Vector2(560, 150))
	var late: Cockroach = get_tree().get_nodes_in_group(Cockroach.GROUP)[-1]
	late.position = Vector2(560, 150)
	late.set_meta(&"kapi", Vector2(-22, 150))
	late.set_meta(&"hiz", 80.0)
	night.toggle()
	await _wait(0.3)
	night.toggle()
	print("KONTROL kacis kapisi yenilenir: ", not late.has_meta(&"kapi"))
	spawner.set_process(true)
	gm.debug_infinite_storage = false


# Cevdet Bey: kovma, toplanti, evrak ve oylama. Imlec boss'un yerine sahte olarak yurutulur.
func _cevdet() -> void:
	gm.debug_freeze_timer = true
	gm.debug_god_mode = true
	for id: String in ["click_damage", "crit_chance", "attack_speed", "hit_area"]:
		_level(id, 3)
	gm.prestige = 1
	gm._recalculate_stats()
	gm.start_run()
	await _wait(0.5)
	gm.start_boss_fight()
	await _wait(3.2)
	var boss: BossCockroach = spawner.boss
	var act: BossCevdet = boss.act
	boss.max_hp *= 60.0
	boss.hp = boss.max_hp
	boss._halt()
	_hand_to(Vector2(320, 300))
	var damage: float = gm.click_damage
	boss._attack("layoff")
	await _wait(0.8)
	await _snap("cevdet_0_damga")
	await _wait(1.9)
	print("KONTROL kovulan ", gm.laid_off.size(), " kart, etkisi durdu: ", gm.click_damage < damage or "click_damage" not in gm.laid_off)
	await _snap("cevdet_1_yuruyor")
	var hp: float = boss.hp
	var early := true
	_hand_to(Vector2(520, 320))
	while act.mode == BossCevdet.Mode.FIRE:
		for walker in act.walkers:
			if not walker.gone and walker.at.x > act.strip() + 12.0:
				_hand_to(walker.at)
				if early:
					early = false
					await _wait(0.1)
					await _snap("cevdet_2_tazminat")
				break
		await get_tree().process_frame
	await _wait(0.3)
	print("KONTROL uc tazminat: ", act.solved == 1, " pay ", snappedf((hp - boss.hp) / boss.max_hp, 0.01), " sersem ", snappedf(boss.stun, 0.1), " iki kat ", gm.severance.size(), " kovulan ", gm.laid_off.size())
	await _snap("cevdet_3_batti")
	# Kacirilan kart savas bitene kadar yok.
	boss.stun = 0.0
	gm.severance.clear()
	_hand_to(Vector2(320, 320))
	boss._attack("layoff")
	await _wait(8.6)
	print("KONTROL kacan kart ", gm.laid_off.size(), " numara bitti ", act.mode == BossCevdet.Mode.NONE)
	await _snap("cevdet_4_kacti")
	boss.phase = 1
	boss._halt()
	boss._attack("meeting")
	await _wait(2.4)
	await _snap("cevdet_5_yesil")
	while not act.red():
		await get_tree().process_frame
	gm.attack_cooldown_left = 0.0
	hp = boss.hp
	spawner._try_hit(boss.position)
	print("KONTROL kirmizida vurus cezali: ", act._scold > 0.0 and boss.hp == hp)
	await _wait(0.1)
	await _snap("cevdet_6_kirmizi")
	while not act.file.has_area():
		await get_tree().process_frame
	await _wait(0.2)
	await _snap("cevdet_7_dosya")
	gm.attack_cooldown_left = 0.0
	hp = boss.hp
	spawner._try_hit(act.file.get_center())
	print("KONTROL dosya: pay ", snappedf((hp - boss.hp) / boss.max_hp, 0.01), " sersem ", snappedf(boss.stun, 0.1))
	boss.stun = 0.0
	boss.hp = boss.max_hp * 0.101
	boss.take_damage(boss.max_hp, false, false, false, true)
	await _wait(2.9)
	print("KONTROL gardiyan: ", boss.shielded(), " faz ", boss.phase)
	while not act.paper_ready():
		await get_tree().process_frame
	_hand_to(act.paper.position + Vector2(16, 26))
	gm.attack_cooldown_left = 0.0
	spawner._try_hit(act.paper.position + Vector2(16, 26))
	_hand_to(Vector2(320, 210))
	while act.seal_warning() < 0.6:
		await get_tree().process_frame
	await _snap("cevdet_8_damga_altina")
	var life: float = boss._guards[0].hp_ratio()
	while not act._sealed:
		await get_tree().process_frame
	print("KONTROL ikisi birden: ", snappedf(life, 0.01), " -> ", boss._guards.map(func(guard: Node2D) -> float: return snappedf(guard.hp_ratio(), 0.01)))
	while act._form <= 0.0:
		await get_tree().process_frame
	await _wait(0.3)
	_hand_to(Vector2(380, 180))
	await get_tree().process_frame
	await get_tree().process_frame
	print("KONTROL form kipirdarken engeller: ", act.form_blocks())
	await _wait(0.5)
	print("KONTROL form dururken gecer: ", not act.form_blocks())
	await _snap("cevdet_9_form")
	boss.debug_kill_guards()
	boss.take_damage(boss.max_hp, false, false, false, true)
	await _wait(1.2)
	for i in 3:
		gm.attack_cooldown_left = 0.0
		spawner._try_hit(boss.position)
	await _wait(0.9)
	await _snap("cevdet_10_oylama")
	print("KONTROL oy ", act.votes)
	await _wait(3.0)
	print("KONTROL Boss oldu: ", gm.prestige == 2, " kartlar geri: ", gm.laid_off.is_empty() and gm.severance.is_empty())


func _hand_to(point: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	get_tree().root.push_input(motion, true)
	if is_instance_valid(spawner.boss) and spawner.boss.act != null:
		spawner.boss.act.scripted_hand = point


func _boss_keys() -> void:
	var ui := _find("case_hack_ui.gd")
	gm.reset_save()
	gm.is_skill_tree_open = true
	print("KONTROL ilk turdan once gardirop kapali: ", not gm.is_wardrobe_unlocked())
	gm.total_runs = 1
	gm.upgrades_changed.emit()
	await _wait(0.3)
	await _snap("keys_agac")
	gm.case_requested.emit()
	await _wait(0.3)
	await _snap("keys_gardirop")
	var free := 0
	for skin in SkinCatalog.all:
		free += int(gm.equip_skin(skin.key, skin.id))
	print("KONTROL bedavalar giyilir, imlec giyilmez: ", free == SkinCatalog.all.size() - SkinCatalog.prizes().size(), " ", free, " kasa kapali: ", ui._tab.disabled)
	var worn: Dictionary = gm.equipped_skins.duplicate()
	gm.save_game()
	gm.load_game()
	print("KONTROL bedavalar kayittan geri gelir: ", worn == gm.equipped_skins)
	ui.close()
	var got: Array[int] = []
	var cursors := true
	var done_at := 0
	for i in 7:
		var before: int = gm.boss_tokens
		gm.boss_active = true
		gm.defeat_boss()
		got.append(gm.boss_tokens - before)
		await _wait(0.2)
		if i == 0:
			await _wait(2.5)
			await _snap("keys_zafer")
		_find("boss_victory_ui.gd").hide()
		gm.victory_open = false
		while not gm.is_case_finished() and gm.boss_tokens > 0:
			cursors = cursors and gm.open_tozlu_kasa().slot == SkinData.Slot.CURSOR
		if gm.is_case_finished() and done_at == 0:
			done_at = i + 1
	print("KONTROL Boss basina anahtar: ", got, " hepsi imlec: ", cursors, " 4. Bossta tamam: ", done_at == 4, " artan: ", gm.boss_tokens)
	# Iki Boss kesmis eski kayit; iki anahtari priz ve sapkaya gitmis.
	gm._restore({"prestige": 2, "boss_tokens": 1, "owned_skins": ["eksik_cur", "altin_priz", "acc_baret"], "equipped_skins": {"power_strip": "altin_priz"}})
	print("KONTROL eski kayit tamamlanir: ", gm.boss_tokens + gm.owned_skins.size() == 2 * gm.keys_per_boss() and gm.equipped_skins.power_strip == "altin_priz", " anahtar ", gm.boss_tokens)
	gm.is_skill_tree_open = true
	gm.case_requested.emit()
	await _wait(0.3)
	await _snap("keys_kasa")
	ui.close()


# Orta oyun kaydı. Bölümler kaydı sıfırlayabildiği için buna ihtiyaç duyan her bölüm kendisi çağırır.
func _stock() -> void:
	for id in ["click_damage", "attack_speed", "storage_capacity", "max_hp", "swarm_bots", "guard", "slop_farm", "finger_7", "crit_chance"]:
		_level(id, 3)
	for id in ["electric_bot_count", "max_shield", "jp_rage_unlock", "jp_parry_unlock", "hit_area", "byte_mult"]:
		_level(id, 1)
	gm.discovered_slopdex.clear()
	for i in 24:
		gm.discovered_slopdex[gm.slopdex_entries[i].id] = 1 + i % 4
	gm.prestige = 1
	gm.boss_tokens = 2
	gm.boss_cores = 3
	gm.total_cores = 3
	gm.available_jp = 4
	gm.total_jp_earned = 9
	gm._recalculate_stats()
	gm.current_bytes = gm.max_storage * 0.7
	gm.slopdex_changed.emit()
	gm.upgrades_changed.emit()
	gm.xp_changed.emit()


func _play() -> void:
	gm = GameManager
	if "sloppy_sim" not in OS.get_user_data_dir().replace("\\", "/"):
		push_error("Guvenlik: APPDATA 'sloppy_sim' iceren gecici bir klasor olmali.")
		get_tree().quit(1)
		return
	gm.reset_save()
	seed(7)
	get_tree().root.add_child(load("res://scenes/world_scene.tscn").instantiate())
	await _wait(0.5)
	if _want("menu"):
		await _wait(2.0)
		await _snap("menu")
		# Bütün bölümler açık menü ve World 1'in son zaferi.
		var home := _find("main_menu_ui.gd")
		gm.chapter2_unlocked = true
		home._arrange()
		var open_now: bool = home._hunt.visible
		var state := TdProgress.new()
		state.cleared = TdProgress.pool("boards").size()
		state.save()
		home._arrange()
		print("KONTROL Bolum 3 World 2 bitince acilir: ", not open_now and home._hunt.visible)
		await _snap("menu_bolumler")
		W4Yol.new().store()
		W5Oda.new().store()
		home._arrange()
		await _snap("menu_prototip")
		gm.prestige = gm.current_world.boss_goal
		home.hide()
		get_tree().paused = false
		_find("boss_victory_ui.gd")._present(5)
		await _wait(3.2)
		await _snap("zafer_son")
		# Ara zaferlerin hikâyesi de kutusuna sığmalı.
		var party := _find("boss_victory_ui.gd")
		var fits := true
		for level in range(1, 5):
			gm.prestige = level
			party._present(5)
			await get_tree().process_frame
			await get_tree().process_frame
			fits = fits and party._story.get_visible_line_count() >= party._story.get_line_count()
			if level == 3:
				await _wait(3.2)
				await _snap("zafer_3")
		print("KONTROL zafer yazilari sigar: ", fits)
		_find("boss_victory_ui.gd").hide()
		get_tree().paused = true
		home.show()
		gm.reset_save()
	if _want("opening"):
		await _opening()
	else:
		gm.guide_seen.append("acilis")
		_find("main_menu_ui.gd")._play()
	# Bittekin öteki görüntülerin önüne çıkmasın.
	var guide := _find("bittekin_ui.gd")
	guide.muted = true
	var visit := _find("bittekin_visit.gd")
	visit.muted = true
	_find("bittekin_meet.gd").muted = true
	spawner = get_tree().get_first_node_in_group(&"roach_spawners")
	await _wait(0.3)
	if _want("tree_new"):
		await _snap("tree_new")
	_stock()
	await _wait(0.3)
	if _want("tree"):
		await _snap("tree")
		var tree := _find("skill_tree_ui.gd")
		tree._set_hover("click_damage")
		if gm.buy_upgrade(tree._by_id["click_damage"]):
			tree._celebrate(tree._by_id["click_damage"])
		await _wait(0.12)
		await _snap("tree_buy")
		tree._zoom_at(1, Vector2(200, 100))
		await _wait(0.2)
		await _snap("tree_zoom")
		tree._center()
		tree._zoom_at(-2, Vector2(310, 127))
		await _wait(0.2)
		await _snap("tree_far")
		tree._center()
	if _want("kes"):
		await _cut_paste()
	if _want("cevdet"):
		await _cevdet()
	if _want("gece"):
		await _night_and_cut()
	if _want("cuval"):
		await _sack_rules()
	if _want("bit_talk"):
		await _bit_talk(guide)
	if _want("bit_meet"):
		await _bit_meet()
	if _want("sinema"):
		await _cinema(guide)
	if _want("bit_music"):
		await _film_music(guide)
	for id: String in guide.Lines.TOPICS:
		if guide.Lines.TOPICS[id].get("tour", false) and _want("tur_" + id):
			await _bit_tour(guide, id)
	if _want("bit_poke"):
		await _bit_poke(guide)
	for id: String in guide.Flashback.FILMS:
		if _want("film_" + id):
			await _bit_reel(guide, id)
	if _want("bit_visit"):
		await _bit_visit(guide, visit)
	if _want("bit_rampage"):
		await _bit_rampage(visit)
	if _want("bit_panel"):
		await _bit_panel(guide, visit)
	if _want("bit_ease"):
		await _bit_ease(guide)
	if _want("audio"):
		_stock()
		await _audio()
	if _want("dex"):
		gm.is_slopdex_open = true
		await _wait(0.2)
		await _snap("dex")
		gm.is_skill_tree_open = true
	if _want("case"):
		gm.case_requested.emit()
		await _wait(0.2)
		await _snap("case")
		var window := _find("case_hack_ui.gd")
		gm.debug_unlock_skins()
		for slot in SkinCatalog.TABS.size():
			window._show_inventory(slot)
			await _wait(0.15)
			await _snap("bag%d" % slot)
			var first: Texture2D = window._live[0][0].texture
			await _wait(0.3)
			var moved: bool = window._live[0][0].texture != first
			# Tekerlek kartin ustundeyken de kaydirmali; kusaninca yer kaybolmamali.
			for i in 30:
				var wheel := InputEventMouseButton.new()
				wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
				wheel.pressed = true
				wheel.position = Vector2(960, 640)
				wheel.global_position = wheel.position
				Input.parse_input_event(wheel)
				await get_tree().process_frame
			var at: int = window._scroll.scroll_vertical
			var room: int = int(window._shelf.size.y - window._scroll.size.y)
			var last: SkinData = SkinCatalog.by_slot(slot).back()
			window._wear(last.key, last.id)
			await _wait(0.15)
			print("KONTROL envanter ", slot, " hareket: ", moved, " kaydi: ", at, "/", room, " kusaninca yerinde: ", window._scroll.scroll_vertical == at)
			await _snap("bag%d_alt" % slot)
		window.close()
	if "keys" in only:
		await _boss_keys()
	if _want("show"):
		# Kasa gosterisi: secilen saniyelerde kare alir, sonra kurallari denetler.
		gm.debug_clear_skins()
		gm.boss_tokens = 200
		gm.case_requested.emit()
		var ui := _find("case_hack_ui.gd")
		ui._open()
		print("KONTROL 1 anahtar 1 kozmetik: ", gm.boss_tokens == 199 and gm.owned_skins.size() == 1)
		for at: float in [0.5, 1.0, 1.9, 2.3, 3.0, 3.8, 5.2, 5.6, 6.4, 6.85, 7.2, 7.9, 8.3, 8.6, 9.4]:
			while ui._show._t < at:
				await get_tree().process_frame
			await _snap("show%03d" % roundi(at * 100))
		print("KONTROL gosteri bitti, imlec geri geldi: ", not ui._show.playing and not gm.cursor_hijacked)
		ui._open()
		while ui._show._t < 1.5:
			await get_tree().process_frame
		ui.close()
		print("KONTROL yarida kapatinca imlec geri gelir: ", not gm.cursor_hijacked and not ui.visible and gm.owned_skins.size() == 2)
		gm.case_requested.emit()
		SettingsManager.set_value(&"quick_case", true)
		var stuck := false
		while not gm.is_case_finished() and not stuck:
			var before: int = gm.owned_skins.size()
			ui._open()
			stuck = gm.owned_skins.size() != before + 1 or ui._show.playing or not ui._verdict.visible
			ui._wear_winner()
			if gm.equipped_skins[ui._won.key] != ui._won.id:
				stuck = true
		print("KONTROL butun imlecler kasadan cikip takildi: ", not stuck, " ", gm.owned_skins.size(), " kalan anahtar ", gm.boss_tokens)
		await _wait(0.1)
		await _snap("show_quick")
		ui._show_case()
		await _wait(0.1)
		await _snap("show_done")
		var worn: Dictionary = gm.equipped_skins.duplicate()
		gm.load_game()
		print("KONTROL kayittan geri geldi: ", gm.equipped_skins == worn and gm.is_case_finished())
		SettingsManager.set_value(&"quick_case", false)
		ui.close()
	if _want("skins"):
		# Her karakter, skini ve aksesuariyla: once sapkalar, sonra gozluk ve yuzenler.
		for id in ["swarm_bots", "guard", "electric_bot_count"]:
			_level(id, 3)
		gm._recalculate_stats()
		gm.debug_freeze_timer = true
		gm.debug_wear_random()
		# 14 tur: her skin, aksesuar, priz ve imlec en az bir kez gorunur.
		for n in 14:
			for key in SkinCatalog.keys():
				var fits := SkinCatalog.all.filter(func(skin: SkinData) -> bool: return skin.key == key)
				gm.equipped_skins[key] = fits[n % fits.size()].id
			gm.skin_equipped.emit("cursor", "")
			get_viewport().warp_mouse(Vector2(960, 640))
			gm.start_run()
			await _wait(1.2)
			for i in 6:
				spawner._spawn(i as Cockroach.Type, Vector2(70 + i * 100, 100))
			for i in 4:
				spawner.spawn_minion(i as SlopMinion.Species, Vector2(110 + i * 140, 180))
			for i in 3:
				spawner._spawn_special(i as SpecialEnemy.Species)
			await _wait(0.45)
			for bug in get_tree().get_nodes_in_group(Cockroach.GROUP):
				if bug is SlopMinion and bug.species == SlopMinion.Species.DEEPFAKE:
					bug._reveal()
			await _wait(0.12)
			await _snap("skins%d" % n)
			for bug in get_tree().get_nodes_in_group(Cockroach.GROUP):
				bug.take_damage(1e9)
			if n < 2:
				await _wait(0.25)
				await _snap("skins%d_pop" % n)
			gm.end_run("menu")
			await _wait(0.2)
	if _want("hand"):
		# Butun imlecler ve aksesuarlari. Pencere odakta degilken de gorunsun, gercek fareye bagli kalmasin.
		gm.debug_unlock_skins()
		var hand := _find("glove_cursor.gd")
		var charms := SkinCatalog.by_slot(SkinData.Slot.ACC_CURSOR)
		var tips := SkinCatalog.by_slot(SkinData.Slot.CURSOR)
		for n in tips.size():
			gm.equipped_skins["cursor"] = tips[n].id
			gm.equipped_skins["acc_cursor"] = charms[n % charms.size()].id
			hand._focused = true
			hand._sync()
			var seen := {}
			var until := Time.get_ticks_msec() + 900
			while Time.get_ticks_msec() < until:
				await get_tree().process_frame
				seen[hand._body.texture] = true
			print("KONTROL imlec ", tips[n].id, " hareket: ", seen.size() == SkinCatalog.PHASES, " kare: ", seen.size())
			hand.set_process(false)
			hand._pivot.position = Vector2(320, 180)
			await get_tree().process_frame
			await _snap("hand%d" % n)
			hand.set_process(true)
	if _want("pause"):
		gm.pause_requested.emit()
		await _wait(0.2)
		await _snap("pause")
		_find("key_binds_ui.gd").open()
		await _wait(0.2)
		await _snap("keys")
		_find("pause_menu_ui.gd").close()
	if _want("start"):
		gm.request_run()
		for i in 5:
			await _wait(0.17)
			await _snap("start%d" % i)
		await _wait(0.6)
	gm.debug_freeze_timer = true
	if _want("tree_orbs"):
		for id in ["slop_farm", "orb_tier_2", "orb_tier_3", "orb_kind_usb", "orb_kind_tost", "orb_kind_kaset"]:
			_level(id, 1)
		gm.upgrades_changed.emit()
		var page := _find("skill_tree_ui.gd")
		page._canvas.position = Vector2(310, 127) - page._by_id["orb_tier_2"].tree_position
		await _wait(0.2)
		await _snap("tree_orbs")
	if _want("orbs"):
		for tier in range(2, 6):
			_level("orb_tier_%d" % tier, 1)
		for orb in gm.EXTRA_ORBS:
			_level(orb.upgrade_id, 1)
		_level("slop_farm", 6)
		gm._recalculate_stats()
		gm.start_run()
		var all: Array = gm.ORBS + gm.EXTRA_ORBS
		var live := get_tree().get_nodes_in_group(SlopObject.GROUP)
		for i in live.size():
			live[i].data = all[i % all.size()]
			live[i]._load_orb()
		await _wait(0.45)
		for i in mini(4, live.size()):
			if is_instance_valid(live[i]):
				live[i].take_damage(live[i].max_hp * 0.6)
		await _wait(0.08)
		await _snap("orbs")
		await _wait(0.4)
		await _snap("orbs2")
		gm.end_run("menu")
	if _want("admin"):
		gm.debug_freeze_timer = false
		gm.start_run()
		var admin := _find("admin_panel_ui.gd")
		admin._toggle_god()
		var before: Array = [gm.current_hp, gm.current_shield]
		gm.take_player_damage(1e9)
		gm.boss_recoil()
		await _wait(0.5)
		print("KONTROL sinirsiz can: ", before == [gm.current_hp, gm.current_shield] and gm.is_gameplay_active())
		gm.start_boss_fight()
		await _wait(3.4)
		for ratio: float in [0.01, 0.1]:
			var hp: float = spawner.boss.hp_ratio()
			admin._damage_boss(ratio)
			print("KONTROL boss -", ratio, ": ", snappedf(hp - spawner.boss.hp_ratio(), 0.0001))
		admin._toggle_god()
		var full: float = gm.current_hp + gm.current_shield
		gm.take_player_damage(5.0)
		print("KONTROL kapaninca hasar isler: ", gm.current_hp + gm.current_shield < full)
		admin._toggle_god()
		admin._refresh()
		admin.show()
		await _wait(0.2)
		await _snap("admin")
		admin._kill_guards()
		print("KONTROL gardiyan yokken soyler: ", admin._guards.text == "Gardiyan yok")
		# %50 ve %10 gosterileri: gardiyanlar gelince panelden oldurulur, Boss'a yeniden vurulur.
		var king: BossCockroach = spawner.boss
		king.take_damage(king.max_hp * 0.6, true, false, false, true)
		for i in 60:
			if king.phase == 2 and king.shielded():
				break
			await _wait(0.25)
			if king.phase == 1 and king.can_take_damage():
				king.take_damage(king.max_hp * 0.5, true, false, false, true)
		await _wait(0.2)
		print("KONTROL gardiyanlar geldi: ", king.shielded(), " gosteri suruyor: ", gm.boss_cinematic)
		await _snap("admin_gardiyan")
		admin._kill_guards()
		print("KONTROL gardiyanlar oldu: ", not king.shielded() and admin._guards.text == "2 gardiyan oldu!")
		await _snap("admin_gardiyan_oldu")
		for i in 24:
			if not gm.boss_cinematic:
				break
			await _wait(0.25)
		var left: float = king.hp
		admin._damage_boss(0.01)
		print("KONTROL sonra Boss hasar alir: ", king.hp < left, " panel: ", admin._guards.text)
		admin._toggle_god()
		if "world3" in only:
			gm.is_admin_open = true
			get_tree().current_scene = spawner.owner
			admin._travel(gm.CHAPTER_3)
			await _wait(2.0)
			var hunt := get_tree().current_scene as W3Game
			print("KONTROL World 3 acildi: ", hunt != null, " panel kapandi: ", not gm.is_admin_open, " Boss bitti: ", not gm.boss_active)
			await _snap("admin_world3")
			_find("w3_admin_ui.gd")._world1()
			await _wait(1.2)
			print("KONTROL World 3'ten donuldu: ", get_tree().current_scene != null and not get_tree().current_scene is W3Game, " oyun acik degil: ", not gm.guide_open)
			await _snap("admin_menu3")
			get_tree().quit()
			return
		if "world2" in only:
			# Boss savasinin ortasindan, panel acikken gecis ve geri donus.
			gm.is_admin_open = true
			get_tree().current_scene = spawner.owner
			admin._travel(gm.CHAPTER_2)
			await _wait(1.2)
			var there := get_tree().current_scene as TdGame
			print("KONTROL World 2 acildi: ", there != null, " panel kapandi: ", not gm.is_admin_open, " Boss bitti: ", not gm.boss_active)
			var second := _find("td_admin_ui.gd")
			second.show()
			gm.is_admin_open = true
			second._sync()
			await _wait(0.2)
			await _snap("admin_world2")
			second._world1()
			await _wait(1.2)
			print("KONTROL World 1'e donuldu: ", get_tree().current_scene != null and not get_tree().current_scene is TdGame, " Bolum 2 acik kaldi: ", gm.chapter2_unlocked)
			await _snap("admin_menu")
			get_tree().quit()
			return
		admin.hide()
		gm.end_run("menu")
		gm.debug_freeze_timer = true
	if _want("game"):
		gm.start_run()
		await _wait(2.0)
		for i in 6:
			spawner._spawn(i as Cockroach.Type, spawner._edge())
			spawner._spawn(i as Cockroach.Type, Vector2(80 + i * 96, 90 + 30 * (i % 2)))
		for i in 4:
			spawner.spawn_minion(i as SlopMinion.Species, Vector2(120 + i * 130, 170))
		for i in 3:
			spawner._spawn_special(i as SpecialEnemy.Species)
		await _wait(0.5)
		await _snap("game")
		await _wait(0.9)
		for bug in get_tree().get_nodes_in_group(Cockroach.GROUP).slice(0, 9):
			bug.take_damage(4.0 if randf() < 0.4 else 9999.0)
		await _wait(0.1)
		await _snap("game2")
		await _wait(0.5)
		await _snap("game3")
		if _want("end"):
			gm.end_run("hp_zero")
			for i in 6:
				await _wait(0.16)
				await _snap("end%d" % i)
			await _wait(2.5)
			await _snap("reveal")
		gm.run_state = gm.RunState.ACTIVE
		gm.end_run("menu")
	for i in 5:
		if not _want("boss%d" % i):
			continue
		gm.run_new_entries.clear()
		gm.prestige = i
		gm._recalculate_stats()
		gm.start_run()
		await _wait(0.2)
		gm.current_hp = 1e6
		gm.max_hp = 1e6
		gm.start_boss_fight()
		await _wait(3.4)
		await _snap("boss%d" % i)
		if spawner.boss != null:
			spawner.boss.take_damage(spawner.boss.max_hp * 0.4, false, false, false, true)
			spawner.boss._stagger(2.0)
			await _wait(0.6)
			await _snap("boss%d_stun" % i)
			spawner.boss.stun = 0.0
			spawner.boss.take_damage(spawner.boss.max_hp * 0.2, true, false, false, true)
			await _wait(0.6)
			await _snap("boss%d_card" % i)
			await _wait(1.7)
			for move: String in BossCockroach.KITS[i]:
				# Hamleler tek tek görünsün diye önceki temizlenir.
				get_tree().call_group(BossHazard.GROUP, "queue_free")
				spawner.boss._halt()
				spawner.boss._next = 9.0
				spawner.boss._attack(move)
				spawner.boss._next = 9.0
				await _wait(1.0)
				await _snap("boss%d_%s" % [i, move])
			spawner.boss.take_damage(spawner.boss.max_hp, true, false, false, true)
			await _wait(1.5)
			await _snap("boss%d_guards" % i)
			await _wait(2.4)
			await _snap("boss%d_guards2" % i)
		gm.end_run("menu")
		await _wait(0.1)
	if _want("win"):
		gm.prestige = 1
		gm.start_run()
		gm.boss_active = true
		gm.defeat_boss()
		await _wait(3.4)
		await _snap("win")
	get_tree().quit()

# Açılış filmi: ilk OYNA'da oynar, atlanır, göz gerçek tıklarla açılır, ikinci kez çıkmaz.
func _opening() -> void:
	var menu := _find("main_menu_ui.gd")
	var film := _find("opening_film.gd")
	var ends := [0]
	film.finished.connect(func() -> void: ends[0] += 1)
	_find("bittekin_ui.gd").muted = true
	print("KONTROL film kod kilidinin altinda: ", film.get_parent().get_child(-1).name == &"AdminLockUI" and film.layer > menu.layer)
	print("KONTROL menude ACILISI IZLE gizli: ", not menu._replay.visible)
	await _click(menu._buttons[0].get_global_rect().get_center())
	print("KONTROL ilk OYNA filmi acar: ", film.playing and film.visible and not menu.visible and get_tree().paused and gm.cursor_hijacked)
	var total := 0.0
	for shot: Array in film.SHOTS:
		total += shot[1]
	print("KONTROL sure: ", snappedf(total, 0.1), " sn: ", total >= 45.0 and total <= 66.0)
	# Gerçek hızda oynar; her planda istenen anlarda kare alınır.
	var stops := {"desk": [1.4, 4.4], "paper": [2.6, 5.4], "post": [4.7], "prompt": [2.2, 4.9], "flood": [1.7, 3.95], "doors": [1.75, 3.8, 5.6], "rain": [2.9, 4.4], "truck": [2.05, 3.2, 4.0], "sheets": [3.8], "maker": [1.25, 2.2, 3.7, 9.7], "vow": [2.5, 5.3]}
	var began := Time.get_ticks_msec()
	var frames := 0
	var worst := 0.0
	var seen: Array = []
	var last := -1
	while film._clicks < 0:
		if film._shot != last:
			last = film._shot
			seen.append(film.SHOTS[last][0])
		var id: String = film.SHOTS[last][0]
		if stops.has(id) and not (stops[id] as Array).is_empty() and film._t >= float(stops[id][0]):
			await _snap("acilis_%02d_%s_%d" % [last + 1, id, roundi(float(stops[id].pop_front()) * 10)])
		else:
			var before := Time.get_ticks_usec()
			await get_tree().process_frame
			worst = maxf(worst, (Time.get_ticks_usec() - before) / 1000.0)
			frames += 1
	var real := (Time.get_ticks_msec() - began) / 1000.0
	print("KONTROL butun planlar oynadi: ", seen.size() == film.SHOTS.size(), " ", snappedf(real, 0.1), " sn, en uzun kare ", snappedf(worst, 0.1), " ms, kare/sn ", roundi(frames / real))
	await _eyes(film, "acilis_12")
	print("KONTROL film biter, oyun acilir: ", ends[0] == 1 and not film.visible and not film.playing and not get_tree().paused and not menu.visible and not gm.cursor_hijacked)
	print("KONTROL izlendi diye yazilir: ", "acilis" in gm.guide_seen, " muzik geri geldi: ", not AudioManager.music.mood_playing and not AudioManager.music.menu_open)
	gm.guide_seen.clear()
	gm.load_game()
	print("KONTROL kayitta da durur: ", "acilis" in gm.guide_seen)
	await _snap("acilis_13_oyun")
	# İkinci kez çıkmaz, menüden yeniden izlenir.
	menu.open()
	await _wait(0.2)
	await _snap("acilis_menu")
	await _click(menu._buttons[0].get_global_rect().get_center())
	print("KONTROL ikinci OYNA'da film yok: ", not film.playing and not menu.visible and not get_tree().paused)
	menu.open()
	await _wait(0.1)
	await _click(menu._replay.get_global_rect().get_center())
	print("KONTROL menuden yeniden izlenir: ", film.playing and menu.visible)
	# Tık sonraki plana geçirir (0.4 sn dolmadan geçirmez), ESC doğrudan göze götürür.
	await _click(Vector2(320, 200))
	var early: int = film._shot
	await _wait(0.45)
	await _click(Vector2(320, 200))
	print("KONTROL tik plan atlatir: ", early == 0 and film._shot == 1, " menuye sizmaz: ", menu.visible and film.playing)
	await _wait(0.5)
	await _press(KEY_ESCAPE)
	print("KONTROL ESC goze goturur: ", film.playing and film._clicks == 0, " duraklatma menusu acilmaz: ", not _find("pause_menu_ui.gd").visible)
	await _wait(1.0)
	await _press(KEY_ESCAPE)
	print("KONTROL sonda ESC bitirir: ", not film.playing and ends[0] == 2 and menu.visible and get_tree().paused)
	menu._watch()
	await _wait(0.5)
	await _click(film.SKIP.get_center())
	print("KONTROL GEC dugmesi goze goturur: ", film._clicks == 0)
	film.stop()
	print("KONTROL stop() haber vermeden keser: ", ends[0] == 2 and not film.visible and not gm.cursor_hijacked)
	menu._play()


# Göz kapakları: üç gerçek tık.
func _eyes(film: Node, id: String) -> void:
	await _wait(1.1)
	await _snap(id + "_goz_0")
	for n in 3:
		await _click(Vector2(320, 200))
		if n < 2:
			await _wait(0.25)
			await _snap("%s_goz_%d_acik" % [id, n + 1])
			await _wait(1.3)
			await _snap("%s_goz_%d_dusuk" % [id, n + 1])
			print("KONTROL ", n + 1, ". tik kapagi araladi: ", film._clicks == n + 1 and film.playing)
	await _wait(0.28)
	await _snap(id + "_goz_3")
	# Görüntü kaydı kareyi uzatır, film ise uzun kareyi kırpar: süre yerine bitişi bekle.
	var limit := Time.get_ticks_msec() + 3000
	while film.playing and Time.get_ticks_msec() < limit:
		await get_tree().process_frame
	await _wait(0.1)


func _press(code: Key) -> void:
	for down: bool in [true, false]:
		var key := InputEventKey.new()
		key.keycode = code
		key.physical_keycode = code
		key.pressed = down
		Input.parse_input_event(key)
		await _wait(0.06)


# Konular: sırası, her satırın kutuya sığması, düğmesi, tuşları.
func _bit_talk(guide: Node) -> void:
	gm.guide_seen.clear()
	# Önce "kes" bölümü koştuysa onun konusu araya girmesin.
	gm.guide_seen.append("kes")
	guide.muted = false
	await _wait(0.9)
	print("KONTROL once kendini tanitir: ", guide._topic == "intro" and gm.guide_open)
	await _wait(0.6)
	await _snap("bit_salak")
	gm.request_run()
	print("KONTROL konusurken tur baslamaz: ", gm.run_state == gm.RunState.HUB and not _find("run_transition_ui.gd")._starting)
	guide._walk.skip()
	await _wait(0.7)
	print("KONTROL sonra slopdex: ", guide._topic == "slopdex")
	guide._walk.skip()
	await _wait(0.3)
	print("KONTROL slopdex kendiliginden acilir: ", gm.is_slopdex_open)
	gm.is_skill_tree_open = true
	await _wait(0.7)
	print("KONTROL boss kesince kusturmatik: ", guide._topic == "case")
	guide._walk.skip()
	await _wait(0.3)
	print("KONTROL kusturmatik kendiliginden acilir: ", gm.is_case_open)
	_find("case_hack_ui.gd").close()
	await _wait(0.7)
	print("KONTROL anlatilan tekrar etmez: ", not guide._stage.visible and not guide._walk.active and guide._nest.visible)
	guide.muted = true
	var font: Font = guide._text.get_theme_font("font")
	var broken: Array = []
	for topic: String in guide.Lines.TOPICS:
		for line: String in guide.Lines.TOPICS[topic].lines:
			var words: String = guide.Lines.fill(line.substr(line.find("|") + 1))
			if line.begins_with("f:"):
				if not guide.Flashback.FILMS.has(line.substr(2, line.find("|") - 2)):
					broken.append(line)
				continue
			if guide.Lines.TOPICS[topic].has("tour") or guide.Lines.TOPICS[topic].has("meet"):
				guide._walk._text.text = words
				if guide._walk._text.get_line_count() * guide._walk._text.get_line_height() > guide._walk.TEXT_ROOM.y:
					broken.append("rehbere sigmadi: " + words)
			guide._text.text = words
			if guide._text.get_line_count() * guide._text.get_line_height() > 92 or words.contains("{") and not words.contains("{won}"):
				broken.append(words)
			for letter in words:
				if not font.has_char(letter.unicode_at(0)):
					broken.append("harf yok: " + letter)
	for pool: String in guide.Lines.POOLS:
		for line: String in guide.Lines.POOLS[pool]:
			for letter in line:
				if not font.has_char(letter.unicode_at(0)):
					broken.append("harf yok: " + letter)
	print("KONTROL butun satirlar sigar, harfler tam: ", broken.is_empty(), " ", broken)
	guide.present("boss_5")
	guide._queue = ["l|" + (guide.Lines.TOPICS.boss_5.lines[1] as String).substr(2), "s|" + guide.Lines.fill((guide.Lines.TOPICS.boss_5.lines[4] as String).substr(2))]
	guide._step()
	await _wait(0.2)
	await _snap("bit_sumuk")
	await _wait(0.45)
	await _snap("bit_lockin")
	await _wait(1.6)
	await _snap("bit_ciddi")
	guide.advance()
	guide.advance()
	await _wait(0.15)
	await _snap("bit_gerizeka")
	guide.cancel()
	guide.present("ease_1")
	guide._queue.clear()
	guide._step()
	await _wait(0.2)
	print("KONTROL anlatim kapaninca oyun acik kalir: ", not gm.guide_open and not gm.bit_show)


# Tanışma: ilk run'da imleci yakalar, oyun donar, bitince imleç geri gelir; ikinci run'da çıkmaz.
func _bit_meet() -> void:
	var meet := _find("bittekin_meet.gd")
	gm.debug_freeze_timer = false
	gm.guide_seen.erase("tanis")
	gm.is_skill_tree_open = true
	meet.muted = false
	get_viewport().warp_mouse(Vector2(1200, 560))
	gm.request_run()
	while not meet.active:
		await get_tree().process_frame
	print("KONTROL kepenk acilirken baslar: ", gm.run_state == gm.RunState.ACTIVE and gm.bit_show and not gm.cursor_hijacked)
	for at: float in [0.62, 0.95, 1.5]:
		while meet._phase == "in" and meet._since < at:
			await get_tree().process_frame
		await _snap("tanis_a%d" % roundi(at * 100))
	while meet._phase == "in":
		await get_tree().process_frame
	print("KONTROL imleci yakaladi: ", gm.cursor_hijacked, " oyun donuk: ", gm.run_elapsed == 0.0)
	var n := 0
	while meet._phase == "talk":
		await _wait(0.75)
		if meet._act == "wait":
			await _snap("tanis_say")
			await _wait(1.6)
		meet._text.visible_characters = -1
		await _wait(3.0 if meet._act == "bald" else 0.25)
		await _snap("tanis_%d" % n)
		n += 1
		meet.advance()
		await get_tree().process_frame
	await _wait(0.25)
	await _snap("tanis_firlatir")
	while meet.active:
		await get_tree().process_frame
	await _wait(0.3)
	print("KONTROL satir: ", n, " bitince imlec serbest, oyun surer: ", not gm.cursor_hijacked and not gm.bit_show and not gm.guide_open and gm.run_elapsed > 0.0)
	gm.end_run("menu")
	await _wait(0.3)
	gm.request_run()
	await _wait(1.3)
	print("KONTROL ikinci runda cikmaz: ", not meet.active and "tanis" in gm.guide_seen and gm.is_gameplay_active())
	gm.end_run("menu")
	await _wait(0.2)
	meet.play(true)
	await _wait(1.0)
	await _press(KEY_ESCAPE)
	print("KONTROL ESC gecer, kilit kalmaz: ", not meet.active and not gm.cursor_hijacked and not gm.bit_show and not gm.guide_open and not _find("pause_menu_ui.gd").visible)
	meet.muted = true


# Sinema: duraklatmadan açılır, yalnız görüleni listeler, film ve konuşma oynar, bitince geri gelir, sonunda kilit kalmaz.
func _cinema(guide: Node) -> void:
	var cinema := _find("replay_ui.gd")
	var pause := _find("pause_menu_ui.gd")
	gm.guide_seen.assign(["acilis"])
	cinema.open()
	await _wait(0.2)
	print("KONTROL bos sinemada yalniz acilis: ", cinema._shelves[0].get_child_count() == 1 and cinema._empty[1].visible)
	cinema.close()
	gm.guide_seen.assign(["acilis", "tanis", "intro", "slopdex", "case", "boss_2", "boss_3", "boss_4"])
	pause.open()
	await _wait(0.2)
	await _snap("sinema_ayar")
	await _click(pause._cinema.get_global_rect().get_center())
	await _wait(0.2)
	print("KONTROL duraklatmadan acilir: ", cinema.visible and not pause.visible and get_tree().paused, " film ", cinema._shelves[0].get_child_count(), " konusma ", cinema._shelves[1].get_child_count())
	await _snap("sinema_pencere")
	await _click(cinema._shelves[0].get_child(1).get_global_rect().get_center())
	await _wait(1.0)
	print("KONTROL film oynar: ", cinema._film.playing)
	await _snap("sinema_film")
	await _press(KEY_ESCAPE)
	print("KONTROL ESC filmi keser, pencere kalir: ", not cinema._film.playing and cinema.visible and get_tree().paused)
	for i: int in [0, 4]:
		await _click(cinema._shelves[1].get_child(i).get_global_rect().get_center())
		await _wait(0.6)
		var on: bool = not cinema.visible and not get_tree().paused and (gm.guide_open or gm.bit_show)
		while _find("bittekin_meet.gd").active or guide._walk.active:
			_find("bittekin_meet.gd").skip()
			guide._walk.skip()
			await get_tree().process_frame
		await _wait(0.3)
		print("KONTROL konusma oynar, bitince pencere doner: ", on and cinema.visible and get_tree().paused)
	await _press(KEY_ESCAPE)
	print("KONTROL kapaninca kilit kalmaz: ", not cinema.visible and not get_tree().paused and not gm.guide_open and not gm.bit_show and not gm.cursor_hijacked)


# Bölüm 4'ün sonundaki müzik kutusu: plan atlanınca da film bitince de susar.
func _film_music(guide: Node) -> void:
	var loud := func() -> bool:
		return AudioManager._film.any(func(player: AudioStreamPlayer) -> bool: return player.playing) or AudioManager._mood.playing
	for how: String in ["atla", "gec", "bitir"]:
		guide.present("boss_5", true)
		guide._film.play("last")
		var film: Node = guide._film
		while film._scene != "mercy":
			film._t = 1.0
			film.skip()
			await get_tree().process_frame
		await _wait(1.2)
		var box: bool = AudioManager._film.any(func(player: AudioStreamPlayer) -> bool: return player.playing)
		if how == "atla":
			film.skip()
			while film.playing:
				film._t = 1.0
				film.skip()
		elif how == "gec":
			guide.cancel()
		else:
			while film.playing:
				await get_tree().process_frame
		await _wait(1.6)
		print("KONTROL muzik kutusu ", how, ": caldi ", box, " sustu ", not loud.call())
		guide.cancel()


# Rehber: her satırın hedefi ekranda mı, kutu hedefi örtüyor mu; Kusturmatik'te gerçek tıklamayla açılır ve giyilir.
func _bit_tour(guide: Node, id: String) -> void:
	_stock()
	gm.is_skill_tree_open = true
	if id == "kes":
		for pair: Array in [["orb_tost", "roach_normal"], ["roach_normal", "roach_fast"]]:
			gm.record_melez(pair[0], pair[1])
	if id.begins_with("boss_"):
		gm.prestige = int(id.right(1))
	gm.upgrades_changed.emit()
	var keys: int = gm.boss_tokens
	var walk: Node = guide._walk
	var window := _find("case_hack_ui.gd")
	guide.present(id)
	var n := 0
	var lost: Array = []
	while walk.active:
		if walk._film.playing:
			walk._film.stop()
			walk._step()
			continue
		if walk._waiting == "gag":
			for at: float in [1.4, 1.85, 2.6, 3.3, 4.4, 6.0, 7.4, 9.9, 11.4]:
				while walk._waiting == "gag" and walk._gag < at:
					await get_tree().process_frame
				await _snap("tur_gag%03d" % roundi(at * 10))
			while walk._waiting == "gag":
				await get_tree().process_frame
			continue
		if walk._waiting == "rew":
			while walk._waiting == "rew" and walk._gag > 6.9:
				await get_tree().process_frame
			await _snap("tur_geri")
			while walk._waiting == "rew":
				await get_tree().process_frame
			print("KONTROL zaman geri geldi, kasa yerinde: ", window._kasa.modulate.a == 1.0 and gm.boss_tokens == keys)
			continue
		await _wait(0.85)
		walk._text.visible_characters = -1
		await _wait(0.35)
		await _snap("tur_%s_%02d" % [id, n])
		if not walk._aim.is_empty() and not walk._goal.has_area():
			lost.append(walk._aim)
		if walk._goal.has_area() and walk._panel.get_rect().intersects(walk._goal.grow(-2)):
			lost.append("ustunu orttu: " + walk._aim)
		n += 1
		match walk._waiting:
			"press":
				await _click(Vector2(600, 200))
				print("KONTROL yanlis yere tiklayana kizar, anahtar gitmez: ", walk._text.text in walk.NUDGES and gm.boss_tokens == keys)
				await _click(walk._goal.get_center())
				print("KONTROL kustur dugmesine gercek tik: ", window._show.playing and gm.boss_tokens == keys - 1, " rehber cekilir: ", not walk._view.visible)
				await _wait(0.5)
				await _click(Vector2(320, 100))
				await _wait(0.3)
				print("KONTROL gosteri bitince geri gelir: ", walk._view.visible and walk._waiting == "wear")
			"wear":
				await _click(walk._goal.get_center())
				await _wait(0.1)
				print("KONTROL yeni imlec takildi: ", gm.equipped_skins.cursor != "")
			_:
				walk.advance()
	await _wait(0.2)
	print("KONTROL tur ", id, ": satir ", n, " kayip hedef: ", lost, " agaca doner: ", gm.is_skill_tree_open and not gm.is_case_open and not gm.guide_open)
	gm.equipped_skins["cursor"] = ""
	gm.prestige = 1


# Filmin her planından, ortasına yakın bir kare.
func _bit_reel(guide: Node, id: String) -> void:
	guide.watch([id])
	var film: Node = guide._film
	var wide: Array = []
	for i in film._film.size():
		var shot: Array = film._film[i]
		if RetroUI.TITLE_FONT.get_string_size(shot[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x > 625.0:
			wide.append(shot[2])
		for letter: String in shot[2]:
			if not RetroUI.TITLE_FONT.has_char(letter.unicode_at(0)):
				wide.append("harf yok: " + letter)
		for part: float in [0.42, 0.8]:
			while film._shot == i and film._t < film._length * part:
				await get_tree().process_frame
			await _snap("film_%s_%d%s" % [id, i, "a" if part < 0.5 else "b"])
		while film.playing and film._shot == i:
			await get_tree().process_frame
	await _wait(0.1)
	print("KONTROL film biter: ", id, " ", not guide._stage.visible and not gm.guide_open and not gm.bit_show, " tasan: ", wide)


func _bit_visit(guide: Node, visit: Node) -> void:
	gm.guide_seen.assign(["intro", "slopdex", "case"])
	gm.debug_freeze_timer = true
	gm.start_run()
	await _wait(0.4)
	visit.muted = false
	visit._due = 0.0
	await _wait(1.5)
	print("KONTROL kendiliginden gelir, bekler: ", visit.step == visit.Step.WAIT)
	await _snap("ziyaret_bekler")
	var speed: float = gm.hold_attack_interval
	var power: float = gm.click_damage
	visit._forced = "hiz"
	visit._age = 0.0
	# Gercek tiklama.
	var spot: Vector2 = visit.position + Vector2(0, -40)
	get_viewport().warp_mouse(spot * 3.0)
	await _wait(0.1)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = spot * 3.0
	click.global_position = click.position
	Input.parse_input_event(click)
	var up := click.duplicate()
	up.pressed = false
	Input.parse_input_event(up)
	await _wait(0.1)
	print("KONTROL gercek tiklama hediye verir: ", visit.step == visit.Step.GIVE)
	await _wait(0.9)
	print("KONTROL hiz: ", snappedf(speed / gm.hold_attack_interval, 0.01))
	await _snap("ziyaret_hiz")
	await _wait(1.7)
	await _snap("ziyaret_ragebait")
	visit.summon("guc")
	while visit.step != visit.Step.GIVE or visit._age < 1.0:
		await get_tree().process_frame
	print("KONTROL guc: ", snappedf(gm.click_damage / power, 0.01))
	gm.debug_low_hp()
	var hp: float = gm.current_hp
	visit.summon("yara")
	while visit.step != visit.Step.GIVE or visit._age < 1.0:
		await get_tree().process_frame
	print("KONTROL can: ", snappedf((gm.current_hp - hp) / gm.max_hp, 0.01))
	visit.summon("hapsirik")
	while visit.step != visit.Step.GIVE or visit._age < 0.68:
		await get_tree().process_frame
	print("KONTROL byte sacildi: ", get_tree().get_node_count_in_group(ByteDrop.GROUP) > 0)
	await _snap("ziyaret_hapsirik")
	visit.summon("sumuk")
	while visit.step != visit.Step.GIVE or visit._age < 1.5:
		await get_tree().process_frame
	spawner.clear_roaches.call_deferred()
	await _wait(0.1)
	print("KONTROL temizlenince sumuk kalmaz: ", visit.Slime.pools.is_empty())
	visit._given = false
	visit._age = 0.5
	await _wait(1.2)
	var pool: Node2D = visit.Slime.pools[0]
	var bugs: Array = []
	for at: Vector2 in [pool.position + Vector2(0, -20), Vector2(40, 90)]:
		spawner._spawn(Cockroach.Type.TANK, at)
		bugs.append(spawner.get_child(-1))
	var from: Array = bugs.map(func(bug: Node2D) -> Vector2: return bug.position)
	await _wait(0.6)
	print("KONTROL sumukte yavas: ", snappedf(bugs[0].position.distance_to(from[0]) / bugs[1].position.distance_to(from[1]), 0.01))
	await _snap("ziyaret_sumuk")
	gm.end_run("manual")
	print("KONTROL tur bitince gider, buff kalmaz: ", visit.step == visit.Step.AWAY and not visit.visible)
	guide.muted = false
	for i in 12:
		await _wait(0.3)
		for button: Button in get_tree().root.find_children("*", "Button", true, false):
			if button.text == "TUMUNU GEC" and button.is_visible_in_tree():
				button.pressed.emit()
	await _wait(0.8)
	print("KONTROL her cikista laf: ", guide._note.visible, " ", guide._note.text)
	await _snap("ziyaret_cikis")
	gm.start_run()
	print("KONTROL yeni turda buff yok: ", gm.bit_speed_left == 0.0 and gm.bit_power_left == 0.0)
	gm.end_run("menu")
	guide.muted = true
	visit.muted = true


func _bit_rampage(visit: Node) -> void:
	gm.debug_freeze_timer = true
	gm.start_run()
	await _wait(0.5)
	for i in 6:
		spawner._spawn(i as Cockroach.Type, Vector2(80 + i * 96, 90 + 34 * (i % 3)))
	for i in 4:
		spawner.spawn_minion(i as SlopMinion.Species, Vector2(120 + i * 130, 200))
	visit.summon("kiyim")
	while visit._cut < 0.0:
		await get_tree().process_frame
	var count := func() -> int: return get_tree().get_node_count_in_group(Cockroach.GROUP) + get_tree().get_node_count_in_group(SlopObject.GROUP)
	# Duraklatinca sahne bekler.
	gm.is_admin_open = true
	var held: float = visit._cut
	await _wait(0.3)
	print("KONTROL panel acikken sahne bekler: ", visit._cut == held)
	gm.is_admin_open = false
	var elapsed: float = gm.run_elapsed
	var alive: int = count.call()
	for at: float in [0.5, 0.95, 1.2, 1.9, 2.6, 3.3, 3.64, 4.5, 5.3, 6.5, 7.33]:
		while visit._cut >= 0.0 and visit._cut < at:
			await get_tree().process_frame
		await _snap("kiyim%03d" % roundi(at * 100))
	print("KONTROL sahnede tur donar: ", gm.run_elapsed == elapsed, " canli: ", alive, " -> ", count.call())
	while visit._cut >= 0.0:
		await get_tree().process_frame
	var orbs := get_tree().get_nodes_in_group(SlopObject.GROUP)
	await _wait(0.12)
	await _snap("kiyim_patlar")
	print("KONTROL dusman kalmaz: ", get_tree().get_node_count_in_group(Cockroach.GROUP), " eski orb: ", orbs.filter(func(orb: Node) -> bool: return is_instance_valid(orb) and orb.can_take_damage()).size(), " tur surer: ", gm.is_gameplay_active())
	await _wait(0.7)
	await _snap("kiyim_yalar")
	await _wait(1.6)
	await _snap("kiyim_terlik")
	await _wait(4.6)
	print("KONTROL gider: ", visit.step == visit.Step.AWAY)
	print("KONTROL sahneden sonra kilit kalmaz: ", not gm.bit_show and not gm.guide_open and not get_tree().paused and gm.is_gameplay_active())
	gm.end_run("menu")
	await _wait(1.0)
	print("KONTROL katliamdan sonra tur biter, defter acilir: ", gm.is_skill_tree_open)


# F2 paneli: acilir, her dugmesi bir sey yapar, sonunda hicbir kilit kalmaz.
func _bit_panel(guide: Node, visit: Node) -> void:
	var panel := _find("bittekin_panel_ui.gd")
	var key := InputEventKey.new()
	key.keycode = KEY_F2
	key.pressed = true
	Input.parse_input_event(key)
	await _wait(0.2)
	print("KONTROL F2 acar: ", panel.visible and gm.is_admin_open)
	await _snap("sinema")
	var buttons := panel.find_children("*", "Button", true, false)
	print("KONTROL dugme sayisi: ", buttons.size())
	panel._film(["byte"])
	print("KONTROL film: ", guide._film.playing and gm.bit_show and not panel.visible)
	guide.cancel()
	panel._topic("boss_5")
	print("KONTROL konu: ", guide._topic == "boss_5" and "boss_5" not in gm.guide_seen)
	guide.cancel()
	panel._visit("hiz")
	print("KONTROL ziyaret: ", gm.is_gameplay_active() and visit.step == visit.Step.ENTER)
	# Tur ortasinda film: tur donar, bitince surer.
	await _wait(0.3)
	guide.watch(["jars"])
	var elapsed: float = gm.run_elapsed
	await _wait(0.5)
	print("KONTROL film sirasinda tur donar: ", gm.run_elapsed == elapsed)
	guide.cancel()
	await _wait(0.2)
	print("KONTROL sonra surer: ", gm.run_elapsed > elapsed and not gm.bit_show and not gm.guide_open)
	# Açılış filmi F2'den: oyun durur, iki ESC ile biter, oyun sürer.
	gm.end_run("menu")
	var film := _find("opening_film.gd")
	panel._opening()
	print("KONTROL F2 acilis filmi: ", film.playing and get_tree().paused and not panel.visible)
	await _wait(0.3)
	await _press(KEY_ESCAPE)
	await _wait(0.3)
	await _press(KEY_ESCAPE)
	print("KONTROL film bitince oyun surer: ", not film.playing and not get_tree().paused and not _find("pause_menu_ui.gd").visible)
	panel._ease()
	print("KONTROL zorluk acildi: ", gm.boss_ease_unlocked == 2)
	gm.end_run("menu")


func _bit_poke(guide: Node) -> void:
	gm.guide_seen.assign(["intro"])
	await _wait(1.0)
	await _snap("bit_yuva")
	guide._say(guide.Lines.DEATH[0])
	await _wait(0.5)
	await _snap("bit_laf")
	for i in 13:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		click.position = Vector2(58, 285) * 3.0
		click.global_position = click.position
		Input.parse_input_event(click)
		var up := click.duplicate()
		up.pressed = false
		Input.parse_input_event(up)
		await _wait(0.12)
		if i in [4, 8]:
			await _snap("bit_uyari%d" % i)
	print("KONTROL 13 durtme sabri tasirir: ", guide._doom > 0.0)
	await _wait(0.8)
	await _snap("bit_sakin")
	while not guide._shatter.visible:
		await get_tree().process_frame
	print("KONTROL parca sayisi: ", guide._shatter.shards.size())
	for at: float in [0.3, 1.1, 2.0, 3.5, 4.7, 5.6, 6.6, 7.3, 9.0, 10.1, 11.1, 11.9]:
		while guide._shatter._t < at:
			await get_tree().process_frame
		await _snap("bit_kir%03d" % roundi(at * 100))
	while guide._shatter.active:
		await get_tree().process_frame
	await _wait(0.3)
	print("KONTROL ekran geri geldi: ", not gm.guide_open and not guide._shatter.visible and not gm.cursor_hijacked and guide._grudge > 0.0)
	guide.poke()
	await _wait(0.4)
	await _snap("bit_kus")


func _bit_ease(guide: Node) -> void:
	gm.prestige = 0
	gm.debug_freeze_timer = true
	var normal: float = gm.boss_max_hp
	var lose := func() -> void:
		gm.start_run()
		gm.start_boss_fight()
		# Dirilme bonusu varsa ikinci darbe gerekir.
		while gm.run_state == gm.RunState.ACTIVE:
			gm._lose_hp(1e9)
	for i in 2:
		lose.call()
	gm.start_run()
	gm.end_run("hp_zero")
	print("KONTROL 2 yenilgi yetmez: ", gm.boss_ease_unlocked == 0 and gm.boss_losses == 2)
	# Tur kapanışı ayarların üstünü örtmesin.
	await _wait(2.6)
	gm.pause_requested.emit()
	await _wait(0.2)
	await _snap("bit_ayar0")
	_find("pause_menu_ui.gd").close()
	lose.call()
	print("KONTROL 3. yenilgi loser dog acar: ", gm.boss_ease_unlocked == 1 and gm.boss_ease == 0)
	gm.is_skill_tree_open = true
	gm.guide_seen.assign(["intro", "slopdex", "case"])
	await _wait(1.6)
	guide.muted = false
	await _wait(1.0)
	print("KONTROL Bittekin haber verir: ", guide._topic == "ease_1")
	guide.muted = true
	guide._run_action()
	await _wait(0.2)
	var menu := _find("pause_menu_ui.gd")
	menu._cycle_ease()
	await _wait(0.2)
	await _snap("bit_ayar1")
	menu.close()
	print("KONTROL can %70: ", is_equal_approx(gm.boss_max_hp, normal * 0.7))
	for i in 4:
		lose.call()
	print("KONTROL 4 kolay yenilgi yetmez: ", gm.boss_ease_unlocked == 1)
	lose.call()
	print("KONTROL 5. kolay yenilgi ikinciyi acar: ", gm.boss_ease_unlocked == 2)
	gm.set_boss_ease(2)
	print("KONTROL can %40: ", is_equal_approx(gm.boss_max_hp, normal * 0.4))
	await _wait(2.6)
	menu.open()
	await _wait(0.2)
	await _snap("bit_ayar2")
	menu.close()
	gm.load_game()
	print("KONTROL kayittan geldi: ", gm.boss_ease == 2 and gm.boss_ease_unlocked == 2 and "ease_1" in gm.guide_seen)
	gm.start_run()
	var full: float = gm.current_hp + gm.current_shield
	gm.take_player_damage(10.0, 0.0)
	var plain: float = full - gm.current_hp - gm.current_shield
	gm.start_boss_fight()
	full = gm.current_hp + gm.current_shield
	gm.take_player_damage(10.0, 0.0)
	print("KONTROL Boss'ta hasar %35, disarida tam: ", snappedf((full - gm.current_hp - gm.current_shield) / plain, 0.01))
	gm.set_boss_ease(0)
	print("KONTROL tur ortasinda degismez: ", gm.boss_ease == 2)
	await _wait(1.6)
	await _snap("bit_kart")
	gm.defeat_boss()
	print("KONTROL zafer sayaclari sifirlar, ayar kalir: ", gm.boss_losses == 0 and gm.ease_losses == 0 and gm.boss_ease == 2)
	gm.reset_save()
	print("KONTROL sifirlama kolayligi da siler: ", gm.boss_ease == 0 and gm.boss_ease_unlocked == 0 and gm.guide_seen.is_empty())

# Gercek sol tik. Konum 640x360 arayuz pikselidir.
func _click(spot: Vector2) -> void:
	for down: bool in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = down
		click.position = spot * 3.0
		click.global_position = click.position
		Input.parse_input_event(click)
		await _wait(0.06)


func _heard(cue: String) -> bool:
	for player: AudioStreamPlayer in AudioManager._ui:
		if player.stream != null and player.stream.resource_path.get_file().begins_with("ui_" + cue):
			return true
	return false


func _quiet() -> void:
	for player: AudioStreamPlayer in AudioManager._ui:
		player.stop()
		player.stream = null


# Muzik gecisleri ve arayuz sesleri.
func _audio() -> void:
	var music: Node = AudioManager.music
	var pause := _find("pause_menu_ui.gd")
	var tree := _find("skill_tree_ui.gd")
	await _wait(1.2)
	print("KONTROL agac muzigi: ", music.track, " ", music._decks[music._live].playing)
	pause.open()
	await _wait(0.5)
	var deck: AudioStreamPlayer = music._decks[music._live]
	var at := deck.get_playback_position()
	await _wait(0.4)
	print("KONTROL ayarlarda calmaya devam eder: ", not deck.stream_paused and deck.get_playback_position() > at and music._gain[music._live] == 1.0)
	await _snap("ses_ayar")
	_quiet()
	await _click(pause._toggles[&"shake"].get_global_rect().get_center())
	print("KONTROL ayar dugmesi sesli (oyun duraklamisken): ", _heard("click") and (_heard("on") or _heard("off")), " ", get_tree().paused)
	await _click(pause._toggles[&"shake"].get_global_rect().get_center())
	pause._sliders[&"music"].value = 55
	await _wait(0.5)
	print("KONTROL muzik ayari bus: ", snappedf(db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))), 0.01))
	pause._sliders[&"music"].value = 80
	at = deck.get_playback_position()
	pause.close()
	await _wait(0.4)
	print("KONTROL kapaninca ayni parca kesintisiz: ", deck == music._decks[music._live] and deck.playing and deck.get_playback_position() > at)
	# Parasiz kart.
	var card: UpgradeData = tree._by_id["click_damage"]
	var purse: float = gm.current_bytes
	gm.current_bytes = 0.0
	gm.upgrades_changed.emit()
	_quiet()
	var spot: Vector2 = tree._window.global_position + tree._canvas.position + card.tree_position * tree._canvas.scale - Vector2(0, 12)
	await _click(spot)
	await _snap("ses_parasiz")
	print("KONTROL parasiz ses ve titreme: ", _heard("broke"), " ", tree._refused.has(card.id))
	gm.current_bytes = purse
	gm.upgrades_changed.emit()
	_quiet()
	await _click(tree._dex.get_global_rect().get_center())
	await _wait(0.2)
	print("KONTROL slopdex dugmesi: ", _heard("click") and _heard("page") and gm.is_slopdex_open)
	var dex := _find("slopdex_ui.gd")
	for hidden: bool in [false, true]:
		_quiet()
		var known: Panel = dex._cards.back() if not hidden else dex._cards[0]
		await _click(known.get_global_rect().get_center())
		print("KONTROL slopdex kaydi ", "kapali: " if hidden else "acik: ", _heard("locked" if hidden else "sticker"))
	await _snap("ses_dex")
	gm.is_skill_tree_open = true
	gm.debug_unlock_skins()
	gm.case_requested.emit()
	var window := _find("case_hack_ui.gd")
	window._show_inventory(0)
	await _wait(0.2)
	for cue: String in ["equip", "unequip"]:
		_quiet()
		await _click(window._shelf.get_child(1).get_global_rect().get_center())
		if cue == "equip":
			await _snap("ses_kusan")
		await _wait(0.2)
		print("KONTROL skin ", cue, ": ", _heard(cue))
	window.close()
	gm.debug_clear_skins()
	var menu := _find("main_menu_ui.gd")
	menu.open()
	await _wait(0.3)
	print("KONTROL menu muzigi: ", music.track)
	menu._play()
	# Turlar ve Boss fazlari.
	gm.debug_freeze_timer = true
	var level: int = gm.prestige
	var heard: Array = []
	for i in 5:
		gm.prestige = i
		gm._recalculate_stats()
		gm.start_run()
		await _wait(0.4)
		heard.append(music.track)
		gm.current_hp = 1e6
		gm.max_hp = 1e6
		gm.start_boss_fight()
		await _wait(0.3)
		var hush: String = music.track
		await _wait(3.0)
		var row := [music.track]
		for step in 2:
			spawner.boss.take_damage(spawner.boss.max_hp, true, false, false, true)
			await _wait(0.2)
			hush += music.track
			await _wait(2.6)
			row.append(music.track)
		print("KONTROL boss ", i, ": ", row, " gecisler sessiz: ", hush.is_empty(), " caliyor: ", music._decks[music._live].playing, " eski sustu: ", not music._decks[1 - music._live].playing)
		if i == 0:
			pause.open()
			await _wait(0.4)
			pause.close()
			await _wait(0.3)
			print("KONTROL boss'ta ayar sonrasi: ", music.track, " ", not music._decks[music._live].stream_paused)
		gm.end_run("menu")
		await _wait(0.2)
	print("KONTROL turlar: ", heard, " donuste: ", music.track)
	gm.start_run()
	gm.start_boss_fight()
	await _wait(3.0)
	gm.defeat_boss()
	await _wait(0.5)
	print("KONTROL zaferde susar: '", music.track, "'")
	_find("boss_victory_ui.gd")._close()
	await _wait(0.2)
	print("KONTROL zaferden sonra: ", music.track)
	gm.prestige = level
	gm.run_new_entries.clear()
	gm._recalculate_stats()
