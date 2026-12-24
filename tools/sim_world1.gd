extends Node
# World 1 denge olcumu. Gercek oyun sahnesini hizli oynatan sanal oyuncu.
# Kayit dosyasini ezmemek icin APPDATA'yi gecici bir klasore yonlendirip calistirin:
#   Godot.exe --headless --fixed-fps 30 --path . res://tools/sim_world1.tscn -- <tohum> <beceri 0-1> <en fazla dakika>

var gm: Node
var spawner: Node2D
var cursor := Vector2(320, 200)
var goal: Node2D
var think := 0.0
var skill := 0.7
var limit := 100.0
var clock := 0.0
var boss_at := 0.0
var runs := 0
var stuck := 0
var parry_wait := 0.0
var bought: Array[String] = []
var left := 1.0
var full_at := INF
var desk: MelezDesk
var glued := 0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	seed(int(args[0]) if args.size() > 0 else 1)
	skill = float(args[1]) if args.size() > 1 else 0.7
	limit = float(args[2]) if args.size() > 2 else 100.0
	_play.call_deferred()


func _play() -> void:
	gm = GameManager
	if "sloppy_sim" not in OS.get_user_data_dir().replace("\\", "/"):
		push_error("Guvenlik: APPDATA 'sloppy_sim' iceren gecici bir klasor olmali.")
		get_tree().quit(1)
		return
	gm.reset_save()
	get_tree().root.add_child(load("res://scenes/world_scene.tscn").instantiate())
	for i in 5:
		await get_tree().process_frame
	for node in get_tree().root.find_children("*", "", true, false):
		if node.get_script() != null and node.get_script().resource_path.ends_with("main_menu_ui.gd"):
			node.free()
			break
	get_tree().paused = false
	spawner = get_tree().get_first_node_in_group(&"roach_spawners")
	desk = get_tree().get_first_node_in_group(MelezDesk.GROUP)
	gm.run_ended.connect(_on_end)
	gm.storage_full.connect(func() -> void: full_at = minf(full_at, gm.run_elapsed))
	_shop()
	gm.start_run()


func _process(delta: float) -> void:
	if gm == null or spawner == null:
		return
	if gm.is_gameplay_active():
		if is_instance_valid(spawner.boss):
			left = spawner.boss.hp_ratio()
		_act(delta)
	if Engine.get_process_frames() % 30000 == 0:
		printerr("kare %d, gercek %.1fs, tur suresi %.0f, aktif %s" % [Engine.get_process_frames(), Time.get_ticks_msec() / 1000.0, gm.run_elapsed, gm.is_gameplay_active()])


func _act(delta: float) -> void:
	think -= delta
	parry_wait -= delta
	if gm.rage_unlocked and gm.rage_current >= gm.rage_max:
		gm.activate_rage()
	if gm.parry_unlocked and parry_wait <= 0.0:
		for shot in spawner.get_children():
			if shot is RaidProjectile and shot.can_parry() and shot.position.distance_to(BaseZone.CONTACT.get_center()) < 90.0:
				parry_wait = 0.5
				if randf() < skill:
					cursor = shot.position
					spawner._aim = cursor
					spawner._catch_bullet()
				break
	if _dodge(delta):
		return
	if not _alive(goal) or think <= 0.0:
		goal = _pick()
		think = 0.5
	if goal == null:
		return
	var half := _half()
	_move(half if half.is_finite() else goal.global_position, delta)
	if gm.can_player_attack() and randf() < 0.25 + 0.5 * skill:
		spawner._try_hit(cursor)


# Beceri oraninda tehlikeyi gorur ve guvenli noktaya kacar.
func _dodge(delta: float) -> bool:
	var threats := []
	for hazard: BossHazard in get_tree().get_nodes_in_group(BossHazard.GROUP):
		if not hazard.has_meta("seen"):
			hazard.set_meta("seen", randf() < 0.35 + 0.6 * skill)
		if hazard.get_meta("seen") and hazard._age > 0.35:
			threats.append(hazard)
	if threats.is_empty() or not threats.any(func(h: BossHazard) -> bool: return h.will_hit(cursor)):
		return false
	var best := cursor
	var score := INF
	for ring in [50.0, 90.0, 140.0, 220.0, 320.0]:
		for i in 16:
			var point: Vector2 = cursor + Vector2.from_angle(i * TAU / 16) * ring
			if Rect2(20, 66, 600, 270).has_point(point) and not threats.any(func(h: BossHazard) -> bool: return h.will_hit(point)) and point.distance_to(cursor) < score:
				score = point.distance_to(cursor)
				best = point
	_move(best, delta)
	return true


# Yarımlar: boş elle yakındakine, dolu elle eşine uzanır. Becerisi düşük oyuncu çoğunu kaçırır.
func _half() -> Vector2:
	var best := 90.0 + 190.0 * skill
	var spot := Vector2.INF
	for half in desk.halves:
		if half.age < 0.5 or (not desk.held.is_empty() and half.top == desk.held.top) or hash(half.uid) % 100 > 100.0 * (0.25 + 0.7 * skill):
			continue
		if cursor.distance_to(half.at) < best:
			best = cursor.distance_to(half.at)
			spot = half.at
	return spot


func _move(to: Vector2, delta: float) -> void:
	cursor = cursor.move_toward(to, (350.0 + 450.0 * skill) * delta)
	desk.scripted_hand = cursor
	var motion := InputEventMouseMotion.new()
	motion.position = cursor
	motion.global_position = cursor
	get_tree().root.push_input(motion, true)


func _alive(node: Variant) -> bool:
	return is_instance_valid(node) and not node.is_queued_for_deletion() and node.can_take_damage()


func _pick() -> Node2D:
	var best: Node2D
	var score := INF
	var boss: Node2D = spawner.boss
	for hazard: BossHazard in get_tree().get_nodes_in_group(BossHazard.PROPS):
		if hazard.kind in [BossHazard.Kind.FILE, BossHazard.Kind.SEEKER] and hazard.can_take_damage() and hazard.position.y > 150.0 and randf() < skill + 0.2:
			return hazard
	if _alive(boss):
		for slot in boss._slots:
			if slot.role == BossCockroach.Role.CHARGE and _alive(slot.item):
				return slot.item
	for group in [&"slop_objects", &"cockroaches", &"cursor_boss", &"code_blocks"]:
		for item: Node2D in get_tree().get_nodes_in_group(group):
			if not _alive(item):
				continue
			var value := cursor.distance_to(item.global_position)
			if item is Cockroach:
				value -= 60.0 + maxf(0.0, 200.0 - item.global_position.distance_to(BaseZone.CONTACT.get_center()))
			elif item.is_in_group(&"cursor_boss"):
				value -= 330.0
			if value < score:
				score = value
				best = item
	return best


func _on_end(summary: Dictionary) -> void:
	runs += 1
	glued += gm.run_melez
	clock += summary.time + 5.0
	_after.call_deferred(summary)


func _after(summary: Dictionary) -> void:
	var before := bought.size()
	var won: bool = summary.reason == "boss"
	gm.victory_open = false
	var bank: float = gm.current_bytes
	var cap: float = gm.max_storage
	_shop()
	stuck = 0 if bought.size() > before or won else stuck + 1
	print("%5.1fdk #%d %s P%d sure %3.0f (depo %s) bar %3d%% byte +%s kasa %s/%s dex %d ucube %d/%d sv %d al %d hasar %d can %d kalkan %d | %s" % [
		clock / 60.0, runs, "KAZANDI" if won else ("boss%2d%%" % roundi(100 * left) if summary.boss_reached else "       "), gm.prestige, summary.time,
		"%2.0f" % full_at if full_at < INF else "--", roundi(100 * summary.boss_progress), gm.format_bytes(summary.bytes), gm.format_bytes(bank), gm.format_bytes(cap), gm.discovered_slopdex.size(), gm.run_melez, gm.melez_found.size(), gm.player_level,
		bought.size() - before, gm.click_damage, gm.max_hp, gm.max_shield, " ".join(bought.slice(before))])
	if won:
		print("### BOSS %d: %.1f dk (bu surum %.1f dk)" % [gm.prestige, clock / 60.0, (clock - boss_at) / 60.0])
		boss_at = clock
	if gm.prestige >= 5 or clock > limit * 60.0:
		var done := 0
		for data in gm.get_upgrades():
			done += gm.get_upgrade_level(data.id)
		print("### BITTI %.1f dk, %d tur, surum %d, %d seviye alindi" % [clock / 60.0, runs, gm.prestige, done])
		get_tree().quit()
		return
	full_at = INF
	await get_tree().process_frame
	gm.start_run()


func _shop() -> void:
	# Depo turun ortasinda dolduysa gercek oyuncu once depo alir.
	for data in gm.get_upgrades():
		if data.id == "storage_capacity" and full_at < INF and gm.can_buy_upgrade(data):
			gm.buy_upgrade(data)
			bought.append(data.id)
			clock += 1.5
	while true:
		var options: Array = []
		for data in gm.get_upgrades():
			if gm.can_buy_upgrade(data):
				options.append(data)
		if options.is_empty():
			return
		options.sort_custom(func(a: UpgradeData, b: UpgradeData) -> bool: return gm.get_upgrade_cost(a) < gm.get_upgrade_cost(b))
		var data: UpgradeData = options[randi() % mini(3, options.size())]
		gm.buy_upgrade(data)
		bought.append(data.id)
		clock += 1.5
