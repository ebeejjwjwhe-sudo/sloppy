extends Node
# Arayuz ve karakterlerin ekran goruntulerini alir. Kaydi ezmemek icin APPDATA'yi gecici klasore yonlendirin:
#   Godot.exe --audio-driver Dummy --path . res://tools/shots.tscn -- <cikti klasoru> [ad,ad,...]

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
	_find("main_menu_ui.gd")._play()
	spawner = get_tree().get_first_node_in_group(&"roach_spawners")
	await _wait(0.3)
	if _want("tree_new"):
		await _snap("tree_new")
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
	if _want("dex"):
		gm.is_slopdex_open = true
		await _wait(0.2)
		await _snap("dex")
		gm.is_skill_tree_open = true
	if _want("case"):
		gm.case_requested.emit()
		await _wait(0.2)
		await _snap("case")
		_find("case_hack_ui.gd")._show_inventory(0)
		await _wait(0.2)
		await _snap("bag")
		_find("case_hack_ui.gd").close()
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
