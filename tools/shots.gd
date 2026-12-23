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
	# Bittekin öteki görüntülerin önüne çıkmasın.
	var guide := _find("bittekin_ui.gd")
	guide.muted = true
	var visit := _find("bittekin_visit.gd")
	visit.muted = true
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
	if _want("bit_talk"):
		await _bit_talk(guide)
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
		while gm.owned_skins.size() < SkinCatalog.all.size() and not stuck:
			var before: int = gm.owned_skins.size()
			ui._open()
			stuck = gm.owned_skins.size() != before + 1 or ui._show.playing or not ui._verdict.visible
			ui._wear_winner()
			if gm.equipped_skins[ui._won.key] != ui._won.id:
				stuck = true
		print("KONTROL butun kozmetikler kasadan cikip takildi: ", not stuck, " ", gm.owned_skins.size(), " kalan anahtar ", gm.boss_tokens)
		await _wait(0.1)
		await _snap("show_quick")
		ui._show_case()
		await _wait(0.1)
		await _snap("show_done")
		var worn: Dictionary = gm.equipped_skins.duplicate()
		gm.load_game()
		print("KONTROL kayittan geri geldi: ", gm.equipped_skins == worn and gm.owned_skins.size() == SkinCatalog.all.size())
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

# Konular: sırası, her satırın kutuya sığması, düğmesi, tuşları.
func _bit_talk(guide: Node) -> void:
	gm.guide_seen.clear()
	guide.muted = false
	await _wait(0.9)
	print("KONTROL once kendini tanitir: ", guide._topic == "intro" and gm.guide_open)
	await _wait(0.6)
	await _snap("bit_salak")
	gm.request_run()
	print("KONTROL konusurken tur baslamaz: ", gm.run_state == gm.RunState.HUB and not _find("run_transition_ui.gd")._starting)
	guide._finish()
	await _wait(0.7)
	print("KONTROL sonra slopdex: ", guide._topic == "slopdex")
	guide._finish()
	await _wait(0.7)
	print("KONTROL boss kesince kusturmatik: ", guide._topic == "case")
	guide._finish()
	await _wait(0.7)
	print("KONTROL anlatilan tekrar etmez: ", not guide._stage.visible and guide._nest.visible)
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
			guide._text.text = words
			if guide._text.get_line_count() * guide._text.get_line_height() > 92 or words.contains("{"):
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
	guide.present("case")
	guide._queue = ["l|" + (guide.Lines.TOPICS.case.lines[2] as String).substr(2), "s|" + guide.Lines.fill((guide.Lines.TOPICS.case.lines[6] as String).substr(2))]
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
	guide.advance()
	await _wait(0.2)
	await _snap("bit_dugme")
	guide._run_action()
	await _wait(0.3)
	print("KONTROL dugme kusturmatigi acar: ", gm.is_case_open and not gm.guide_open)
	await _snap("bit_kustur")
	_find("case_hack_ui.gd").close()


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
	for at: float in [0.5, 1.6, 2.6, 3.9, 4.7, 5.8]:
		while visit._cut >= 0.0 and visit._cut < at:
			await get_tree().process_frame
		await _snap("kiyim%d" % roundi(at * 10))
	print("KONTROL sahnede tur donar: ", gm.run_elapsed == elapsed, " canli: ", alive, " -> ", count.call())
	while visit._cut >= 0.0:
		await get_tree().process_frame
	var orbs := get_tree().get_nodes_in_group(SlopObject.GROUP)
	await _wait(0.12)
	print("KONTROL dusman kalmaz: ", get_tree().get_node_count_in_group(Cockroach.GROUP), " eski orb: ", orbs.filter(func(orb: Node) -> bool: return is_instance_valid(orb) and orb.can_take_damage()).size(), " tur surer: ", gm.is_gameplay_active())
	await _wait(0.7)
	await _snap("kiyim_yalar")
	await _wait(1.6)
	await _snap("kiyim_terlik")
	await _wait(4.6)
	print("KONTROL gider: ", visit.step == visit.Step.AWAY)
	gm.end_run("menu")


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
