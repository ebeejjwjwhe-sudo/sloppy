extends Node

signal rage_changed(current: float, max_val: float, is_active: bool, time_left: float)
signal rage_triggered()
signal rage_ended(trigger_nova: bool)
signal xp_changed()
signal level_up(new_level: int)
signal base_damaged(shield_broken: bool)
signal debug_golden_requested()
signal golden_orb_requested()
signal admin_panel_changed(open: bool)
signal glove_changed(glove: GloveData)
signal player_slapped(world_pos: Vector2, is_crit: bool)
signal storage_changed(current: float, max_cap: float)
signal storage_full()
signal request_screen_shake(intensity: float, duration: float)
signal world_changed(world: WorldData)
signal screen_bitten()
signal hp_changed(current_hp: float, max_hp: float, current_shield: float, max_shield: float)
signal critical_changed(active: bool)
signal boss_progress_changed(ratio: float)
signal prestige_changed(level: int)
signal revived()
signal boss_landed()
signal boss_named(title: String)
signal pause_requested()
signal boss_ready()
signal chaos_wave_requested()
signal data_leaked(point: Vector2)
signal pulse_requested(point: Vector2, count: int)
signal boss_banner(title: String, quote: String)
signal boss_vitals(ratio: float, phase: String, balance: float)
signal boss_victory(tokens: int)
signal victory_closed()
signal keys_changed(keys: int)
signal skin_unlocked(skin_id: String)
signal skin_equipped(slot_key: String, skin_id: String)
signal case_requested()
signal wardrobe_requested()
signal boss_ease_changed(level: int)
## Agacta parasi yetmeyen karta basildi.
signal purchase_denied()

const CASE_WEIGHTS := [60.0, 27.0, 10.0, 3.0]
## Kusturmatik'ten çıkan imleçler. Öbür kozmetikler bedavadır, buraya yazılmaz (owns_skin).
var owned_skins: Array[String] = []
## SkinCatalog.keys() anahtarlari; bos deger varsayilan gorunumdur.
var equipped_skins := {"cursor": "", "power_strip": ""}
## Kasa gosterisi imleci kacirdiginda oyuncunun imleci cizilmez.
var cursor_hijacked := false
var since_epic := 0
var since_legendary := 0
var _case_rng := RandomNumberGenerator.new()

var chapter1_boss_defeated := false
var chapter2_unlocked := false
var boss_tokens := 0
var boss_active := false
var boss_dying := false
## Öfke ve gardiyan gösterisi sürerken can akmaz.
var boss_cinematic := false
var barrier_slow := false
## Rıfkı can barına oturunca akış katı.
var drain_load := 1.0
## GECE BASKINI: ışık kapalı, botlar kör (night_raid.gd).
var lights_out := false
## ARAYÜZÜ KES: saat bir melezin kolunda, Boss çubuğunun ucu kopuk (hud_cut.gd).
var clock_out := false
## Cevdet Bey'in kovduğu kartlar (etkisi durur) ve tazminatla dönenler (kalan sn, iki kat). Savaşla biter, kayda yazılmaz.
var laid_off: Array[String] = []
var severance: Dictionary[String, float] = {}
var boss_cut := false
const DARK_DRAIN := 1.25
const CUT_FILL := 0.25
const CUT_BOSS_HP := 0.8
const CUT_BYTES := 0.75
## Çubuğu kesilen Boss en erken bu saniyede gelir.
const CUT_EARLIEST := 60.0
var victory_open := false

signal upgrades_changed()
signal skill_tree_changed(open: bool)
signal slopdex_panel_changed(open: bool)
signal slopdex_discovered(entry: SlopdexEntryData, is_new: bool)
signal slopdex_changed()
signal progress_restored()
## Oyuncu yeni tur istedi. Gecis animasyonu bitince start_run cagrilir.
signal run_requested()
## Tur kapanisi bitti, yetenek agaci acik.
signal hub_entered()
signal run_started()
signal run_ended(summary: Dictionary)
signal run_clock_changed(elapsed: float)

enum RunState { HUB, ACTIVE }

var run_state: RunState = RunState.HUB
## Tur suresi yok: can surekli akar, can bitince tur biter.
const BASE_DRAIN := 5.0
## Her turda sifirdan dolar. Zaman ve oldurmeler doldurur, dolunca Boss gelir.
const BOSS_FILL_TIME := 80.0
const BOSS_FILL_KILL := 0.0045
const BOSS_FILL_ORB := 0.0025
var run_elapsed := 0.0
## Giris animasyonu surerken sure ve can akmaz.
var run_intro := false
var boss_progress := 0.0
var prestige := 0
var boss_cores := 0
var total_cores := 0
var drain_resist := 0.0
var _revive_used := false
var _passive_clock := 0.0
var _turret_clock := 0.0
var _stats: Dictionary[String, float] = {}
var run_bytes_collected: float = 0.0
var run_objects_broken: int = 0
var run_slopdex_found: int = 0
## KES-YAPIŞTIR: şimdiye kadar yapıştırılan melezler, "üst+alt" -> kaç kez.
var melez_found: Dictionary[String, int] = {}
var run_melez := 0
## Albüm penceresinin sayfası: 0 çıkartmalar, 1 ucubeler.
var album_page := 0
## Albümdeki her ayrı melezin kalıcı Byte payı.
const MELEZ_SHARE := 0.004
## Bu turda ilk kez bulunanlar; tur bitince tek tek tanitilir.
var run_new_entries: Array[SlopdexEntryData] = []
var reveal_open := false
var is_case_open := false
## Bittekin konusurken tur baslamaz.
var guide_open := false
## Bittekin'in sahnesi (katliam, film, ekran kirma) sirasinda tur donar.
var bit_show := false
## Bittekin'in haritada verdigi buff'larin kalan suresi.
const BIT_TIME := 8.0
const BIT_BOOST := 1.5
var bit_speed_left := 0.0
var bit_power_left := 0.0
## Bittekin'in anlattigi konular (bittekin_lines.gd TOPICS anahtarlari).
var guide_seen: Array[String] = []

## Boss zorlugu: 0 normal. 1, ayni Boss'a EASE_LOSSES[0] kez yenilince; 2, kolay moddayken EASE_LOSSES[1] kez yenilince acilir.
const EASE_LOSSES := [3, 5]
const EASE_NAMES := ["NORMAL (INSAN GIBI)", "MAL MISIN LAN SEN LOSER DOG", "BUNU SECIYOSAN OYNAMASAN DAHA IYI LAN IT"]
const EASE_HP := [1.0, 0.7, 0.4]
const EASE_DAMAGE := [1.0, 0.65, 0.35]
var boss_ease := 0
var boss_ease_unlocked := 0
var boss_losses := 0
var ease_losses := 0
## Boss dovusunde oyuncunun yedigi her hasarin carpani.
var boss_mercy: float:
	get:
		return EASE_DAMAGE[boss_ease] if boss_active else 1.0
var _strikes := 0
var player_level: int = 1
var current_xp: float = 0.0
var xp_to_next_level: int = 50
var available_jp: int = 0
var total_jp_earned: int = 0
var run_xp_gained: float = 0.0
var xp_multiplier := 1.0
var golden_orb_chance := 0.0
var no_parry_taunt_mode := false
var parry_unlocked := false
var rage_unlocked := false
var rage_current := 0.0
var rage_max := 100.0
var is_rage_active := false
var rage_time_left := 0.0
var rage_duration: float:
	get:
		return 6.0 + upgrade_bonus("jp_rage_duration")
var hit_scale: float:
	get:
		return 1.25 if is_rage_active else 1.0
var bot_speed: float:
	get:
		return 1.8 if is_rage_active and get_upgrade_level("jp_rage_bots") > 0 else 1.0
## Surum (prestige) carpanlari. Formul oldugu icin 5. Boss'tan sonra da surer.
var enemy_scale: float:
	get:
		return pow(3.0, prestige)
var reward_scale: float:
	get:
		return pow(2.0, prestige)
var orb_scale: float:
	get:
		return pow(1.9, prestige)
var xp_scale: float:
	get:
		return pow(1.5, prestige)
var pressure: float:
	get:
		return pow(1.5, prestige)
var boss_max_hp: float:
	get:
		return (2600.0 if prestige > 0 else 2200.0) * pow(7.6, prestige) * EASE_HP[boss_ease] * (CUT_BOSS_HP if boss_cut else 1.0)
var drain_per_second: float:
	get:
		var amount := BASE_DRAIN * pressure * (1.0 + run_elapsed / 60.0) * (1.0 - drain_resist) * boss_mercy * drain_load * (DARK_DRAIN if lights_out else 1.0)
		return amount * 0.5 if is_rage_active else amount
var total_runs: int = 0

const SAVE_PATH := "user://sloppy_save.json"
const LEGACY_PATH := "user://slopdex.cfg"

const BASE_CLICK_DAMAGE := 10.0
const BASE_MAGNET_RADIUS := 40.0
const BASE_HOLD_ATTACK_INTERVAL := 0.45
## Kesilen her Boss nadir esya sansini artirir.
const LUCK_PER_BOSS := 0.20

var base_max_storage: float = 900.0
var base_max_hp: float = 100.0
var max_hp: float = 100.0
var current_hp: float = 100.0
var damage_reduction: float = 0.0:
	set(value):
		damage_reduction = clampf(value, 0.0, 0.60)
var max_shield: float = 0.0
var current_shield: float = 0.0
var hit_area_bonus := 0.0
var run_roaches_squished: int = 0
## Can kritik seviyede (%25 alti).
var is_critical := false
var attack_cooldown_left: float = 0.0
var attack_duration := 0.0
var difficulty_percent: float:
	get:
		return 100.0 * boss_progress

var base_max_orbs: int = 4
var max_active_orbs: int = base_max_orbs
var orb_respawn_time: float = 2.0

var is_admin_open := false:
	set(value):
		is_admin_open = value
		admin_panel_changed.emit(value)
var debug_free_upgrades := false
var debug_reveal_all_upgrades := false
var debug_infinite_storage := false
var debug_freeze_timer := false
## Admin: hiçbir şey can ya da kalkan azaltmaz.
var debug_god_mode := false

var current_bytes: float = 0.0
var save_dirty := false
var debounce_save_timer := Timer.new()
var max_storage := base_max_storage
var _click_damage := BASE_CLICK_DAMAGE
var click_damage: float:
	get:
		return _click_damage * (2.0 + 0.15 * get_upgrade_level("jp_rage_power") if is_rage_active else 1.0) * (BIT_BOOST if bit_power_left > 0.0 else 1.0)
var _attack_interval := BASE_HOLD_ATTACK_INTERVAL
var daemon_haste_time_left: float = 0.0
var hold_attack_interval: float:
	get:
		var speed := 1.60 + 0.08 * get_upgrade_level("jp_rage_power") if is_rage_active else 1.0
		if daemon_haste_time_left > 0.0:
			speed *= 1.30
		if bit_speed_left > 0.0:
			speed *= BIT_BOOST
		return maxf(0.10, _attack_interval / speed) / (0.6 if barrier_slow else 1.0)
var magnet_radius := BASE_MAGNET_RADIUS
var magnet_speed_bonus: float = 0.0
var crit_chance: float = 0.05:
	set(value):
		crit_chance = clampf(value, 0.0, 0.85)
var crit_multiplier: float = 2.0
const ORBS: Array[SlopObjectData] = [
	preload("res://resources/orbs/orb_bozuk_disket.tres"),
	preload("res://resources/orbs/orb_cizik_cd.tres"),
	preload("res://resources/orbs/orb_korsan_mp3.tres"),
	preload("res://resources/orbs/orb_kacak_ram.tres"),
	preload("res://resources/orbs/orb_bsod_core.tres"),
]
## Kademelerin kardeş orbları. Ağaçtaki "orb_kind" kartları açar.
const EXTRA_ORBS: Array[SlopObjectData] = [
	preload("res://resources/orbs/orb_bulunan_usb.tres"),
	preload("res://resources/orbs/orb_bayat_cay.tres"),
	preload("res://resources/orbs/orb_klavye_tostu.tres"),
	preload("res://resources/orbs/orb_strecli_kumanda.tres"),
	preload("res://resources/orbs/orb_kalemli_kaset.tres"),
	preload("res://resources/orbs/orb_toplu_fare.tres"),
	preload("res://resources/orbs/orb_gece_modemi.tres"),
	preload("res://resources/orbs/orb_tuplu_ekran.tres"),
	preload("res://resources/orbs/orb_garaj_sunucusu.tres"),
	preload("res://resources/orbs/orb_kavanoz_ai.tres"),
]
var gloves: Array[GloveData] = [
	preload("res://resources/gloves/eksik_cur.tres"),
	preload("res://resources/gloves/terminal_satiri.tres"),
	preload("res://resources/gloves/epilepsi_rgb.tres"),
	preload("res://resources/gloves/clr_cmos.tres"),
	preload("res://resources/gloves/yedi_parmak.tres"),
	preload("res://resources/gloves/end_task.tres"),
]
var ps2_companion_level: int = 0
var twitch_mod_level: int = 0
var electric_bot_count: int = 0
var base_chain_length: int = 2
var chain_length: int = 2
var base_chain_range: float = 115.0
var chain_range: float = 115.0
var electric_damage: float:
	get:
		return click_damage * (0.35 + stat("bot_damage")) * bot_power
var electric_attack_interval: float = 1.15
var swarm_count: int = 0
var bot_power := 1.0
var swarm_damage: float:
	get:
		return click_damage * 0.5 * (1.0 + stat("intern_dmg")) * bot_power
var swarm_interval := 0.9
var guard_damage: float:
	get:
		return click_damage * 0.6 * (1.0 + stat("guard_dmg")) * bot_power
var guard_interval := 0.8
var disabled_features: Dictionary = {}
var zip_byte_buff_time: float = 0.0
var zip_buff_time_left: float:
	get:
		return zip_byte_buff_time

var upgrade_levels: Dictionary[String, int] = {}
var _upgrades: Dictionary[String, UpgradeData] = {}
var _purchased: Dictionary[String, UpgradeData] = {}
var current_world: WorldData = preload("res://resources/worlds/chapter_1.tres")
var chapter_breaks: int = 0
var slopdex_entries: Array[SlopdexEntryData] = []
var discovered_slopdex: Dictionary[String, int] = {}
var byte_multiplier := 1.0
var damage_multiplier := 1.0
var slop_luck := 1.0
var is_slopdex_open := false:
	set(value):
		if value and (run_state == RunState.ACTIVE):
			return
		if is_slopdex_open != value:
			if value:
				is_skill_tree_open = false
			is_slopdex_open = value
			slopdex_panel_changed.emit(value)
var is_skill_tree_open := false:
	set(value):
		if value and (run_state == RunState.ACTIVE):
			return
		if is_skill_tree_open != value:
			if value:
				is_slopdex_open = false
			is_skill_tree_open = value
			skill_tree_changed.emit(value)

var magnet_speed: float = 420.0


func is_gameplay_active() -> bool:
	return run_state == RunState.ACTIVE and not is_any_panel_open() and not bit_show


func get_xp_required_for_level(lvl: int) -> int:
	return int(round((30.0 * pow(lvl, 1.55) + 20.0 * lvl) / 5.0) * 5.0)


func add_xp(amount: float) -> void:
	if amount <= 0.0 or not is_finite(amount):
		return
	var gain := amount * xp_multiplier
	current_xp = snappedf(current_xp + gain, 0.000001)
	if is_gameplay_active():
		run_xp_gained = snappedf(run_xp_gained + gain, 0.000001)
	while current_xp >= xp_to_next_level:
		current_xp -= xp_to_next_level
		player_level += 1
		xp_to_next_level = get_xp_required_for_level(player_level)
		available_jp += 1
		total_jp_earned += 1
		level_up.emit(player_level)
		AudioManager.play_level_up()
	xp_changed.emit()
	save_dirty = true
	if debounce_save_timer.is_stopped():
		debounce_save_timer.start()


func debug_add_jp() -> void:
	available_jp += 5
	total_jp_earned += 5
	xp_changed.emit()
	save_game()


func respec_jp_upgrades() -> void:
	if run_state != RunState.HUB:
		return
	for data: UpgradeData in _upgrades.values():
		if data.currency_type == "jp":
			upgrade_levels[data.id] = 0
			_purchased.erase(data.id)
	available_jp = total_jp_earned
	_recalculate_stats()
	xp_changed.emit()
	upgrades_changed.emit()
	save_game()


func _emit_rage() -> void:
	rage_changed.emit(rage_current, rage_max, is_rage_active, rage_time_left)


func add_rage(amount: float) -> void:
	if not rage_unlocked or is_rage_active or not is_gameplay_active() or rage_current >= rage_max:
		return
	rage_current = minf(rage_max, rage_current + amount)
	if rage_current >= rage_max:
		AudioManager.play_rage_ready()
	_emit_rage()


func activate_rage() -> bool:
	if not is_gameplay_active() or not rage_unlocked or is_rage_active or rage_current < rage_max:
		return false
	rage_current = 0.0
	is_rage_active = true
	rage_time_left = rage_duration
	AudioManager.play_rage_start()
	rage_triggered.emit()
	_emit_rage()
	return true


func _stop_rage(expired: bool) -> void:
	var was_active := is_rage_active
	is_rage_active = false
	rage_time_left = 0.0
	if was_active:
		rage_ended.emit(expired and get_upgrade_level("jp_rage_nova") > 0)
	_emit_rage()


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _reset_run() -> void:
	_clear_boss()
	victory_open = false
	run_xp_gained = 0.0
	run_roaches_squished = 0
	run_elapsed = 0.0
	bit_speed_left = 0.0
	bit_power_left = 0.0
	boss_progress = 0.0
	boss_cut = false
	_revive_used = false
	_passive_clock = 0.0
	_turret_clock = 0.0
	current_hp = max_hp
	current_shield = max_shield
	is_critical = false
	hp_changed.emit(current_hp, max_hp, current_shield, max_shield)
	critical_changed.emit(false)
	boss_progress_changed.emit(0.0)
	run_bytes_collected = 0.0
	run_objects_broken = 0
	run_slopdex_found = 0
	run_melez = 0
	run_new_entries.clear()
	_strikes = 0


func request_run() -> void:
	if run_state == RunState.HUB and not victory_open and not reveal_open and not is_case_open and not guide_open:
		run_requested.emit()


## Anahtar ve imlec skini yalnizca Boss kesince gelir.
func is_case_unlocked() -> bool:
	return prestige > 0 or boss_tokens > 0 or not owned_skins.is_empty()


## Bedava kozmetikler ilk turdan sonra giyilebilir.
func is_wardrobe_unlocked() -> bool:
	return total_runs > 0 or is_case_unlocked()


func owns_skin(skin: SkinData) -> bool:
	return skin.slot != SkinData.Slot.CURSOR or skin.id in owned_skins


func is_case_finished() -> bool:
	return owned_skins.size() >= SkinCatalog.prizes().size()


## Son Boss anahtar vermez: o kesilince World 2'ye gecilir, imlecler ondan once tamamlanir.
func key_bosses() -> int:
	return maxi(1, current_world.boss_goal - 1)


func keys_per_boss() -> int:
	return ceili(SkinCatalog.prizes().size() / float(key_bosses()))


# Bu kadar Boss kesmis oyuncunun eksik anahtari. Eski kayitlar da boylece tamamlanir.
func _missing_keys(bosses: int) -> int:
	var due := mini(keys_per_boss() * bosses, SkinCatalog.prizes().size())
	return maxi(0, due - owned_skins.size() - boss_tokens)


func is_slopdex_unlocked() -> bool:
	return not discovered_slopdex.is_empty()


## Albüm penceresi: çıkartmalar ya da ucubelerden biri başladıysa açılır.
func is_album_unlocked() -> bool:
	return is_slopdex_unlocked() or not melez_found.is_empty()


func start_run() -> void:
	if run_state != RunState.HUB or victory_open:
		return
	is_skill_tree_open = false
	is_slopdex_open = false
	_reset_run()
	rage_current = 0.0
	_stop_rage(false)
	run_state = RunState.ACTIVE
	AudioManager.play_run_start()
	run_started.emit()
	if stat("start_rage") > 0.0:
		add_rage(rage_max)
	if stat("gold_start") > 0.0:
		golden_orb_requested.emit()
	run_clock_changed.emit(0.0)


func end_run(reason: String = "time_up") -> void:
	Engine.time_scale = 1.0
	if run_state != RunState.ACTIVE:
		return
	daemon_haste_time_left = 0.0
	zip_byte_buff_time = 0.0
	var boss_was_active := boss_active
	var show_parry_tip := no_parry_taunt_mode and reason == "hp_zero"
	run_state = RunState.HUB
	if boss_was_active and reason == "hp_zero":
		count_boss_loss()
	_clear_boss()
	rage_current = 0.0
	_stop_rage(false)
	if is_critical:
		is_critical = false
		critical_changed.emit(false)
	total_runs += 1
	save_game()
	if reason != "boss":
		AudioManager.play_run_end()
	run_ended.emit({
		"parry_tip": show_parry_tip, "time": run_elapsed, "boss_progress": 1.0 if boss_was_active else boss_progress,
		"boss_reached": boss_was_active,
		"xp": run_xp_gained, "bytes": run_bytes_collected, "objects": run_objects_broken,
		"roaches": run_roaches_squished, "slopdex": run_slopdex_found, "reason": reason,
	})


func count_boss_loss() -> void:
	if boss_ease == 0:
		boss_losses += 1
		if boss_losses >= EASE_LOSSES[0]:
			boss_ease_unlocked = maxi(boss_ease_unlocked, 1)
	elif boss_ease == 1:
		ease_losses += 1
		if ease_losses >= EASE_LOSSES[1]:
			boss_ease_unlocked = maxi(boss_ease_unlocked, 2)


## Tur ortasinda degismez.
func set_boss_ease(level: int) -> void:
	level = clampi(level, 0, boss_ease_unlocked)
	if run_state != RunState.HUB or level == boss_ease:
		return
	boss_ease = level
	save_game()
	boss_ease_changed.emit(level)


func can_player_attack() -> bool:
	return attack_cooldown_left <= 0.0


func consume_player_attack() -> bool:
	if not can_player_attack():
		return false
	attack_duration = maxf(hold_attack_interval, 0.10)
	attack_cooldown_left = attack_duration
	return true


func _process(delta: float) -> void:
	attack_cooldown_left = maxf(0.0, attack_cooldown_left - delta) if is_gameplay_active() else 0.0
	if not is_gameplay_active() or run_intro:
		return
	if current_hp <= 0.0:
		end_run("hp_zero")
		return
	daemon_haste_time_left = maxf(0.0, daemon_haste_time_left - delta)
	zip_byte_buff_time = maxf(0.0, zip_byte_buff_time - delta)
	bit_speed_left = maxf(0.0, bit_speed_left - delta)
	bit_power_left = maxf(0.0, bit_power_left - delta)
	if is_rage_active:
		rage_time_left -= delta
		if rage_time_left <= 0.0:
			_stop_rage(true)
		else:
			_emit_rage()
	run_elapsed += delta * (2.0 if clock_out else 1.0)
	run_clock_changed.emit(run_elapsed)
	_tick_automation(delta)
	if not boss_active:
		add_boss_progress(delta / BOSS_FILL_TIME)
	if debug_freeze_timer or boss_dying or boss_cinematic or not is_gameplay_active():
		return
	# Kalkan akistan etkilenmez, yalnizca darbeleri emer.
	_lose_hp(drain_per_second * delta)


func _tick_automation(delta: float) -> void:
	if stat("passive") > 0.0:
		_passive_clock += delta
		if _passive_clock >= 1.0:
			_passive_clock -= 1.0
			add_bytes(stat("passive") * get_current_orb_base_byte() * byte_multiplier)
	var bolts := int(stat("turret"))
	if bolts > 0 and not lights_out:
		_turret_clock += delta * bot_speed
		var wait := 1.7 / (1.0 + stat("turret_rate"))
		if _turret_clock >= wait:
			_turret_clock -= wait
			pulse_requested.emit(Vector2(320, 316), bolts)


func add_boss_progress(amount: float) -> void:
	if boss_active or not is_gameplay_active():
		return
	boss_progress = minf(0.999 if boss_cut and run_elapsed < CUT_EARLIEST else 1.0, boss_progress + amount)
	boss_progress_changed.emit(boss_progress)
	if boss_progress >= 1.0:
		# Bar bir oldurmeyle dolabilir: olen dusman isini bitirmeden sahne temizlenmesin.
		start_boss_fight.call_deferred()


## Boss çubuğunun ucu kopar: Boss erken ve az canla gelir, turun geri kalanında Byte azalır.
func cut_boss_bar() -> void:
	boss_cut = true
	add_boss_progress(CUT_FILL)


## Delinen çuval: paranın bir payı yere saçılır, toplanabilir.
func spill(share: float, onto: Node, at: Vector2) -> void:
	var amount := current_bytes * share
	if amount <= 0.0 or onto == null:
		return
	current_bytes = snappedf(current_bytes - amount, 0.000001)
	run_bytes_collected = maxf(0.0, run_bytes_collected - amount)
	storage_changed.emit(current_bytes, max_storage)
	ByteDrop.scatter(onto, at, amount)


func _lose_hp(amount: float) -> void:
	if debug_god_mode:
		return
	current_hp = maxf(0.0, current_hp - amount)
	if current_hp <= 0.0 and stat("revive") > 0.0 and not _revive_used:
		_revive_used = true
		current_hp = max_hp * stat("revive")
		request_screen_shake.emit(7.0, 0.3)
		AudioManager.play_level_up()
		revived.emit()
	hp_changed.emit(current_hp, max_hp, current_shield, max_shield)
	var critical := current_hp > 0.0 and current_hp < max_hp * 0.25
	if critical != is_critical:
		is_critical = critical
		critical_changed.emit(critical)
		if critical:
			AudioManager.play_overtime()
	if current_hp <= 0.0:
		end_run("hp_zero")


# Boss'a elle her vurusun bedeli vardir. Once kalkan yanar.
func boss_recoil() -> void:
	if debug_god_mode or not is_gameplay_active():
		return
	var amount := 1.3 * pressure * (1.0 - minf(0.6, stat("recoil"))) * boss_mercy
	var absorbed := minf(current_shield, amount)
	current_shield -= absorbed
	_lose_hp(amount - absorbed)


func take_player_damage(amount: float, armor_weight := 1.0) -> void:
	if debug_god_mode or amount <= 0.0 or not is_gameplay_active():
		return
	var enemies := get_tree().get_node_count_in_group(&"cockroaches")
	var bonus_dr := minf(enemies * upgrade_bonus("swarm_armor_per_enemy"), 0.35)
	amount *= (1.0 - minf(damage_reduction * armor_weight + bonus_dr, 0.75)) * boss_mercy
	var absorbed := minf(current_shield, amount)
	current_shield -= absorbed
	base_damaged.emit(absorbed > 0.0 and current_shield == 0.0)
	_lose_hp(amount - absorbed)


## Boss'un alan saldirilari (sutun, isin, patlama). Zirh ucte bir isler.
func hazard_hit(ratio: float) -> void:
	request_screen_shake.emit(6.0, 0.22)
	AudioManager.play_roach_bite()
	screen_bitten.emit()
	take_player_damage(max_hp * ratio, 0.33)


func reward_perfect_parry() -> void:
	if max_shield > 0:
		current_shield = minf(max_shield, current_shield + maxf(2.0, max_shield * 0.08))
		hp_changed.emit(current_hp, max_hp, current_shield, max_shield)
	else:
		heal_player(max_hp * 0.03)


func heal_player(amount: float) -> void:
	if amount > 0.0 and current_hp < max_hp:
		current_hp = minf(max_hp, current_hp + amount)
		hp_changed.emit(current_hp, max_hp, current_shield, max_shield)


func on_roach_killed(was_electric: bool, was_midair: bool, parried := false, special_reward := 0.0, source: Node2D = null, base_reward := 2.0) -> void:
	if not is_gameplay_active():
		return
	run_roaches_squished += 1
	add_rage(5.0)
	add_boss_progress(BOSS_FILL_KILL)
	if stat("shield_kill") > 0.0 and current_shield < max_shield:
		current_shield = minf(max_shield, current_shield + stat("shield_kill"))
	heal_player(stat("heal_kill"))
	var bounty := byte_multiplier * (1.0 + stat("bounty"))
	if special_reward > 0.0:
		add_bytes(special_reward * bounty)
		return
	var reward := base_reward * reward_scale * bounty * (2.0 if was_midair else 1.0) * (2.0 if parried else 1.0)
	if source != null:
		reward *= NightRaid.pay(source)
	if was_electric and source != null and source.get_local_mouse_position().length() > magnet_radius:
		# Yere saçılan parayı çuval toplarken çarpar; burada da çarpılırsa iki kez sayılır.
		ByteDrop.scatter(source.get_parent(), source.global_position, reward)
	else:
		add_bytes(reward * (HudCut.bag_pay(source.global_position) if source != null else 1.0))


func start_boss_fight() -> void:
	if not is_gameplay_active() or boss_active:
		return
	boss_active = true
	no_parry_taunt_mode = not parry_unlocked
	if rage_unlocked:
		_stop_rage(false)
		add_rage(rage_max)
	boss_ready.emit()


func _clear_boss() -> void:
	attack_cooldown_left = 0.0
	no_parry_taunt_mode = false
	boss_active = false
	boss_dying = false
	boss_cinematic = false
	barrier_slow = false
	drain_load = 1.0
	parry_unlocked = get_upgrade_level("jp_parry_unlock") > 0
	restore_cards()


## Alınmış ve etkisi bu türlerden olan kartlar.
func fireable(kinds: Array) -> Array[UpgradeData]:
	var pool: Array[UpgradeData] = []
	for data: UpgradeData in _purchased.values():
		if data.effect_type in kinds and get_upgrade_level(data.id) > 0 and data.id not in laid_off and not severance.has(data.id):
			pool.append(data)
	return pool


func lay_off(id: String) -> void:
	if id not in laid_off:
		laid_off.append(id)
		_recalculate_stats()


func rehire(id: String) -> void:
	if id in laid_off:
		laid_off.erase(id)
		_recalculate_stats()


func pay_severance(id: String, seconds: float) -> void:
	severance[id] = seconds
	_recalculate_stats()


func tick_severance(delta: float) -> void:
	for id: String in severance.keys():
		severance[id] -= delta
		if severance[id] <= 0.0:
			severance.erase(id)
			_recalculate_stats()


func restore_cards() -> void:
	if laid_off.is_empty() and severance.is_empty():
		return
	laid_off.clear()
	severance.clear()
	_recalculate_stats()


func defeat_boss() -> void:
	if not boss_active:
		return
	chapter1_boss_defeated = true
	var reward := _missing_keys(prestige + 1)
	boss_tokens += reward
	boss_cores += prestige + 2
	total_cores += prestige + 2
	prestige += 1
	boss_losses = 0
	ease_losses = 0
	chapter2_unlocked = chapter2_unlocked or prestige >= current_world.boss_goal
	victory_open = true
	end_run("boss")
	AudioManager.play_boss_defeat(prestige - 1)
	keys_changed.emit(boss_tokens)
	_recalculate_stats()
	prestige_changed.emit(prestige)
	upgrades_changed.emit()
	boss_victory.emit(reward)


func record_orb_break() -> void:
	add_rage(4.0)
	run_objects_broken += 1
	chapter_breaks += 1
	if chapter_breaks == current_world.break_goal:
		_recalculate_stats()
	heal_player(stat("heal_orb"))
	add_boss_progress(BOSS_FILL_ORB)
	save_dirty = true
	if debounce_save_timer.is_stopped():
		debounce_save_timer.start()


func format_bytes(value: float) -> String:
	const UNITS := ["B", "KB", "MB", "GB", "TB", "PB"]
	var unit := 0
	while absf(value) >= 1024.0 and unit < UNITS.size() - 1:
		value /= 1024.0
		unit += 1
	if unit == 0:
		return "%d B" % int(value)
	return "%.2f %s" % [value, UNITS[unit]]


func _ready() -> void:
	get_tree().set_auto_accept_quit(false)
	debounce_save_timer.wait_time = 1.0
	debounce_save_timer.one_shot = true
	debounce_save_timer.ignore_time_scale = true
	debounce_save_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	debounce_save_timer.timeout.connect(_save_pending_bytes)
	add_child(debounce_save_timer)

	for file in ResourceLoader.list_directory(current_world.slopdex_dir):
		if file.ends_with(".tres"):
			var found := load(current_world.slopdex_dir.path_join(file)) as SlopdexEntryData
			if found != null:
				slopdex_entries.append(found)
	slopdex_entries.sort_custom(func(a: SlopdexEntryData, b: SlopdexEntryData) -> bool:
		return a.drop_odds > b.drop_odds
	)
	for file in ResourceLoader.list_directory(current_world.upgrades_dir):
		if file.ends_with(".tres"):
			var upgrade := load(current_world.upgrades_dir.path_join(file)) as UpgradeData
			if upgrade != null:
				_upgrades[upgrade.id] = upgrade
	load_game()
	var autosave := Timer.new()
	autosave.wait_time = 10.0
	autosave.timeout.connect(save_game)
	add_child(autosave)
	autosave.start()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_CLOSE_REQUEST:
			save_game()
			get_tree().quit()
		NOTIFICATION_EXIT_TREE:
			save_game()


func _save_pending_bytes() -> void:
	if save_dirty:
		save_game()


func _restore_skins(state: Dictionary) -> void:
	owned_skins.clear()
	var ids: Variant = state.get("owned_skins", [])
	var slots: Variant = state.get("equipped_skins", {})
	if ids is Array:
		for skin in SkinCatalog.prizes():
			if skin.id in ids:
				owned_skins.append(skin.id)
	for key in SkinCatalog.keys():
		var id := str(slots.get(key, "")) if slots is Dictionary else ""
		var skin := SkinCatalog.by_id(id)
		equipped_skins[key] = id if skin != null and skin.key == key and owns_skin(skin) else ""
	since_epic = _count(state, "since_epic")
	since_legendary = _count(state, "since_legendary")


func debug_clear_skins() -> void:
	_restore_skins({})
	save_game()
	for key in SkinCatalog.keys():
		skin_equipped.emit(key, "")


func equip_skin(key: String, id: String) -> bool:
	if key not in SkinCatalog.keys():
		return false
	var skin := SkinCatalog.by_id(id)
	if id != "" and (skin == null or not owns_skin(skin) or skin.key != key):
		return false
	var previous: String = equipped_skins[key]
	equipped_skins[key] = id
	if not save_game():
		equipped_skins[key] = previous
		return false
	skin_equipped.emit(key, id)
	return true


# Çekiliş ve gösterilen oranlar aynı anlık havuzu kullanır.
func _case_pool() -> Array:
	var groups := [[], [], [], []]
	var minimum := 3 if since_legendary >= 11 else (2 if since_epic >= 5 else 0)
	var eligible := false
	for skin in SkinCatalog.prizes():
		if skin.id not in owned_skins:
			groups[skin.rarity].append(skin)
			eligible = eligible or skin.rarity >= minimum
	if eligible:
		for tier in minimum:
			groups[tier].clear()
	return groups


func _weights(groups: Array) -> PackedFloat32Array:
	var weights := PackedFloat32Array(CASE_WEIGHTS)
	for tier in groups.size():
		if groups[tier].is_empty():
			weights[tier] = 0
	return weights


func get_live_case_odds() -> Dictionary:
	var weights := _weights(_case_pool())
	var total := 0.0
	for weight in weights:
		total += weight
	var odds := {}
	for tier in weights.size():
		odds[tier] = weights[tier] * 100.0 / total if total > 0 else 0.0
	return odds


func _draw_skin(groups: Array, weights: PackedFloat32Array) -> SkinData:
	var group: Array = groups[_case_rng.rand_weighted(weights)]
	return group[_case_rng.randi_range(0, group.size() - 1)]


## Bir anahtar harcar ve cikan imleci dondurur; acilamadiysa null.
func open_tozlu_kasa() -> SkinData:
	if boss_tokens < 1 or is_case_finished():
		return null
	var groups := _case_pool()
	var weights := _weights(groups)
	var old_epic := since_epic
	var old_legendary := since_legendary
	boss_tokens -= 1
	var won := _draw_skin(groups, weights)
	owned_skins.append(won.id)
	since_epic = 0 if won.rarity >= SkinData.Rarity.EPIC else since_epic + 1
	since_legendary = 0 if won.rarity == SkinData.Rarity.LEGENDARY else since_legendary + 1
	if not save_game():
		boss_tokens += 1
		owned_skins.pop_back()
		since_epic = old_epic
		since_legendary = old_legendary
		return null
	keys_changed.emit(boss_tokens)
	skin_unlocked.emit(won.id)
	return won


func save_game() -> bool:
	var state := {
		"save_version": 6,
		"prestige": prestige, "boss_cores": boss_cores, "total_cores": total_cores,
		"player_level": player_level, "current_xp": current_xp,
		"xp_to_next_level": xp_to_next_level, "run_xp_gained": run_xp_gained,
		"available_jp": available_jp, "total_jp_earned": total_jp_earned,
		"total_runs": total_runs,
		"boss_tokens": boss_tokens,
		"boss_ease": boss_ease, "boss_ease_unlocked": boss_ease_unlocked,
		"boss_losses": boss_losses, "ease_losses": ease_losses, "guide_seen": guide_seen,
		"owned_skins": owned_skins, "equipped_skins": equipped_skins,
		"since_epic": since_epic, "since_legendary": since_legendary,
		"chapter1_boss_defeated": chapter1_boss_defeated,
		"chapter2_unlocked": chapter2_unlocked,
		"current_bytes": minf(current_bytes, max_storage) if debug_infinite_storage else current_bytes,
		"upgrade_levels": upgrade_levels,
		"disabled_features": disabled_features,
		"discovered_slopdex": discovered_slopdex,
		"chapter_breaks": chapter_breaks,
		"melez_found": melez_found,
	}
	# Eksik yazılan bir dosya sağlam kaydın yerini almasın.
	var temp := SAVE_PATH + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		push_warning("Kayıt dosyası açılamadı.")
		return false
	var written := file.store_string(JSON.stringify(state, "", true, true))
	file.flush()
	var error := file.get_error()
	file.close()
	if not written or error != OK or DirAccess.rename_absolute(temp, SAVE_PATH) != OK:
		push_warning("Oyun kaydedilemedi.")
		return false
	save_dirty = false
	return true


func load_game() -> void:
	var state: Dictionary = {}
	var migrate := false
	if FileAccess.file_exists(SAVE_PATH):
		var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file != null:
			var json := JSON.new()
			if json.parse(file.get_as_text()) == OK and json.data is Dictionary:
				state = json.data
	elif FileAccess.file_exists(LEGACY_PATH):
		state = _legacy_state()
		migrate = not state.is_empty()
	if not FileAccess.file_exists(SettingsManager.PATH):
		SettingsManager.set_value(&"quick_case", is_same(state.get("quick_case_open"), true))
		if is_same(state.get("is_muted"), true):
			SettingsManager.set_value(&"sfx", 0.0)
		SettingsManager.save()
	if not state.is_empty() and _count(state, "save_version") < 6:
		_migrate_v6(state)
		migrate = true
	_restore(state)
	if migrate:
		save_game()


# v6 agaci, ekonomiyi ve Boss dongusunu bastan kurdu. Eski kayit yedeklenir,
# koleksiyon (Slopdex, kozmetik, anahtar) korunur, ilerleme sifirdan baslar.
func _migrate_v6(state: Dictionary) -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.copy_absolute(SAVE_PATH, "user://sloppy_save_v5_yedek.json")
	for key: String in ["current_bytes", "current_xp", "player_level", "available_jp", "total_jp_earned",
			"upgrade_levels", "disabled_features", "run_xp_gained", "chapter2_unlocked", "chapter1_boss_defeated"]:
		state.erase(key)
	print("Kayit v6'ya tasindi. Eski kayit: user://sloppy_save_v5_yedek.json")


func _legacy_state() -> Dictionary:
	var config := ConfigFile.new()
	if config.load(LEGACY_PATH) != OK:
		return {}
	var counts := {}
	var breaks := {}
	for id: String in ["world_1_floppy", "world_2_cdr"]:
		breaks[id] = config.get_value("breaks", id, 0)
	for entry in slopdex_entries:
		counts[entry.id] = config.get_value("counts", entry.id, 0)
	return {"discovered_slopdex": counts, "world_breaks": breaks}


func _number(value: Variant) -> float:
	if (value is int or value is float) and is_finite(float(value)) and value >= 0:
		return float(value)
	return 0.0


func _count(values: Variant, key: String) -> int:
	if values is Dictionary:
		return int(minf(_number(values.get(key)), 2147483647.0))
	return 0


func _restore(state: Dictionary) -> void:
	Engine.time_scale = 1.0
	rage_current = 0.0
	_stop_rage(false)
	debounce_save_timer.stop()
	run_state = RunState.HUB
	total_runs = _count(state, "total_runs")
	boss_tokens = _count(state, "boss_tokens")
	boss_ease_unlocked = mini(2, _count(state, "boss_ease_unlocked"))
	boss_ease = mini(boss_ease_unlocked, _count(state, "boss_ease"))
	boss_losses = _count(state, "boss_losses")
	ease_losses = _count(state, "ease_losses")
	guide_seen.clear()
	var told: Variant = state.get("guide_seen", [])
	if told is Array:
		for topic: Variant in told:
			guide_seen.append(str(topic))
	chapter1_boss_defeated = state.get("chapter1_boss_defeated", false) == true
	prestige = _count(state, "prestige")
	total_cores = _count(state, "total_cores")
	boss_cores = mini(total_cores, _count(state, "boss_cores"))
	_restore_skins(state)
	boss_tokens += _missing_keys(prestige)
	keys_changed.emit(boss_tokens)
	chapter2_unlocked = state.get("chapter2_unlocked", false) == true
	save_dirty = false
	is_skill_tree_open = false
	is_slopdex_open = false
	upgrade_levels.clear()
	disabled_features.clear()
	daemon_haste_time_left = 0.0
	zip_byte_buff_time = 0.0
	var disabled: Variant = state.get("disabled_features", {})
	_purchased.clear()
	discovered_slopdex.clear()
	chapter_breaks = _count(state, "chapter_breaks")
	for id: String in ["world_1_floppy", "world_2_cdr"]:
		chapter_breaks += _count(state.get("world_breaks"), id)
	for entry in slopdex_entries:
		var count := _count(state.get("discovered_slopdex"), entry.id)
		if count > 0:
			discovered_slopdex[entry.id] = count
	melez_found.clear()
	var glued: Variant = state.get("melez_found")
	if glued is Dictionary:
		for pair: Variant in glued:
			var ids := str(pair).split("+")
			if ids.size() == 2 and MelezCatalog.knows(ids[0]) and MelezCatalog.knows(ids[1]) and _count(glued, str(pair)) > 0:
				melez_found[str(pair)] = _count(glued, str(pair))
	for upgrade: UpgradeData in _upgrades.values():
		var level := mini(_count(state.get("upgrade_levels"), upgrade.id), upgrade.max_level)
		if level > 0 and not is_choice_locked(upgrade):
			upgrade_levels[upgrade.id] = level
			_purchased[upgrade.id] = upgrade
			if upgrade.is_toggleable_feature and disabled is Dictionary and disabled.get(upgrade.id) == true:
				disabled_features[upgrade.id] = true
	_recalculate_stats()
	_reset_run()
	player_level = maxi(1, _count(state, "player_level"))
	xp_to_next_level = get_xp_required_for_level(player_level)
	current_xp = minf(_number(state.get("current_xp")), xp_to_next_level - 0.000001)
	run_xp_gained = _number(state.get("run_xp_gained"))
	total_jp_earned = _count(state, "total_jp_earned")
	available_jp = mini(total_jp_earned, _count(state, "available_jp"))
	xp_changed.emit()
	prestige_changed.emit(prestige)
	# Eski CD-R deposundan taşan bakiye harcanabilir, kapasite doluyken yeni Byte alınmaz.
	current_bytes = _number(state.get("current_bytes"))
	progress_restored.emit()
	glove_changed.emit(get_equipped_glove())
	upgrades_changed.emit()
	slopdex_changed.emit()
	world_changed.emit(current_world)
	storage_changed.emit(current_bytes, max_storage)


const CHAPTER_1 := "res://scenes/world_scene.tscn"
const CHAPTER_2 := "res://scenes/world2.tscn"
const CHAPTER_3 := "res://scenes/world3.tscn"
const CHAPTER_3_SAVE := "user://sloppy_world3.json"
## Prototipler. Gerçek açılış şartları daha yok: F1 ya da F2'den bir kez girilince kayıtları oluşur ve ana menüde görünürler.
const CHAPTER_4 := "res://scenes/world4.tscn"
const CHAPTER_5 := "res://scenes/world5.tscn"
const CHAPTER_4_SAVE := W4Yol.SAVE
const CHAPTER_5_SAVE := W5Oda.SAVE


## Bölüm 3, World 2'nin son diyarı (Ana Model) temizlenince açılır. Tek kaynağı World 2 kaydıdır.
func is_chapter3_open() -> bool:
	return chapter2_unlocked and ResourceLoader.exists(CHAPTER_3) and TdProgress.load_or_new().cleared >= TdProgress.pool("boards").size()


## Bolumler arasi gecis: kaydeder, oyunu acilistaki temiz haline getirir ve sahneyi degistirir.
func open_chapter(scene: String) -> void:
	if run_state == RunState.ACTIVE:
		end_run("menu")
	AudioManager.stop_mood()
	AudioManager.stop_film()
	AudioManager.stop_game_sounds()
	# Kayit yazilamadiysa bellekteki ilerleme korunur.
	if save_game():
		load_game()
	victory_open = false
	reveal_open = false
	guide_open = false
	bit_show = false
	run_intro = false
	cursor_hijacked = false
	is_case_open = false
	is_admin_open = false
	is_slopdex_open = false
	is_skill_tree_open = false
	AudioManager.music.menu_open = false
	Engine.time_scale = 1.0
	get_tree().paused = false
	get_tree().change_scene_to_file(scene)


func reset_save() -> void:
	debug_free_upgrades = false
	debug_reveal_all_upgrades = false
	debug_infinite_storage = false
	debug_freeze_timer = false
	debug_god_mode = false
	for path: String in [LEGACY_PATH, SAVE_PATH, SAVE_PATH + ".tmp", "user://td_deneme.json", TdProgress.PATH, TdProgress.PATH + ".tmp", CHAPTER_3_SAVE, CHAPTER_3_SAVE + ".tmp", CHAPTER_4_SAVE, CHAPTER_5_SAVE]:
		if FileAccess.file_exists(path) and DirAccess.remove_absolute(path) != OK:
			push_warning("Kayıt silinemedi: " + path)
	_restore({})


func is_any_panel_open() -> bool:
	return is_skill_tree_open or is_slopdex_open


func try_roll_slopdex(stage_luck_mult: float = 1.0) -> SlopdexEntryData:
	for entry in slopdex_entries:
		if randf() < (slop_luck * stage_luck_mult) / float(entry.drop_odds):
			_register_slopdex(entry)
			return entry
	return null


func _register_slopdex(entry: SlopdexEntryData) -> void:
	var count: int = discovered_slopdex.get(entry.id, 0)
	discovered_slopdex[entry.id] = count + 1
	if is_gameplay_active():
		run_slopdex_found += 1
		if count == 0:
			run_new_entries.append(entry)
	if count == 0:
		_recalculate_stats()
	save_game()
	if count == 0 or entry.rarity_tier in ["Rare", "Epic", "Mythic", "Secret"]:
		AudioManager.play_slopdex(entry.rarity_tier)
	if entry.rarity_tier == "Mythic":
		request_screen_shake.emit(6.5, 0.24)
	slopdex_discovered.emit(entry, count == 0)
	slopdex_changed.emit()


func debug_discover() -> void:
	if not slopdex_entries.is_empty():
		_register_slopdex(slopdex_entries.pick_random())


func debug_unlock_skins() -> void:
	for skin in SkinCatalog.prizes():
		if skin.id not in owned_skins:
			owned_skins.append(skin.id)
			skin_unlocked.emit(skin.id)
	save_game()


## Admin: her karaktere ve her yuvaya rastgele bir kozmetik takar (hepsini acar).
func debug_wear_random() -> void:
	debug_unlock_skins()
	for key in SkinCatalog.keys():
		var fits := SkinCatalog.all.filter(func(skin: SkinData) -> bool: return skin.key == key)
		equipped_skins[key] = fits.pick_random().id
	save_game()
	for key in SkinCatalog.keys():
		skin_equipped.emit(key, equipped_skins[key])


## Admin: Bittekin her seyi bastan anlatir.
func debug_replay_guide() -> void:
	guide_seen.clear()
	save_game()


func debug_low_hp() -> void:
	if is_gameplay_active():
		_lose_hp(maxf(0.0, current_hp - max_hp * 0.1))


func debug_set_prestige(step: int) -> void:
	if run_state != RunState.HUB:
		return
	prestige = maxi(0, prestige + step)
	if step > 0:
		boss_cores += prestige + 1
		total_cores += prestige + 1
	_recalculate_stats()
	prestige_changed.emit(prestige)
	upgrades_changed.emit()
	save_game()


func storage_limit_text() -> String:
	return "SINIRSIZ" if debug_infinite_storage else format_bytes(max_storage)


func can_collect_bytes() -> bool:
	return debug_infinite_storage or current_bytes < max_storage


func add_bytes(amount: float) -> void:
	if amount <= 0.0 or not can_collect_bytes():
		return

	if zip_byte_buff_time > 0.0:
		amount *= 1.25
	if boss_cut and run_state == RunState.ACTIVE:
		amount *= CUT_BYTES
	var previous_bytes := current_bytes
	current_bytes = snappedf(current_bytes + amount, 0.000001)
	if not debug_infinite_storage:
		current_bytes = minf(current_bytes, max_storage)
	if current_bytes != previous_bytes:
		if is_gameplay_active():
			run_bytes_collected = snappedf(run_bytes_collected + (current_bytes - previous_bytes), 0.000001)
		save_dirty = true
		if debounce_save_timer.is_stopped():
			debounce_save_timer.start()
	storage_changed.emit(current_bytes, max_storage)
	if not can_collect_bytes():
		AudioManager.play_storage_full()
		storage_full.emit()


func roll_player_hit_damage(base_dmg: float, target: Node2D = null) -> Dictionary:
	_strikes += 1
	var critical := randf() < crit_chance
	var damage := base_dmg * crit_multiplier if critical else base_dmg
	var caption := ""
	if critical and randf() < stat("big_crit"):
		damage *= 4.0
		caption = "UZGUNUM, x4!"
	if _strikes % 10 == 0 and stat("tenth_hit") > 0.0:
		damage *= 1.0 + stat("tenth_hit")
		caption = "TIMSAH UCAK!"
		critical = true
	if is_critical:
		damage *= 1.0 + stat("last_stand")
	if target != null and target.has_method("hp_ratio"):
		var ratio: float = target.hp_ratio()
		if ratio >= 1.0:
			damage *= 1.0 + stat("first_strike")
		elif ratio <= 0.35:
			damage *= 1.0 + stat("execute")
		if target.is_in_group(&"cursor_boss"):
			damage *= 1.0 + stat("boss_dmg")
	return {"damage": damage, "is_crit": critical, "glitch_text": caption}


func is_feature_enabled(upgrade_id: String) -> bool:
	var data: UpgradeData = _upgrades.get(upgrade_id)
	return data != null and data.is_toggleable_feature and get_upgrade_level(upgrade_id) > 0 and not disabled_features.has(upgrade_id)


func toggle_feature(upgrade_id: String) -> void:
	var data: UpgradeData = _upgrades.get(upgrade_id)
	if data == null or not data.is_toggleable_feature or get_upgrade_level(upgrade_id) == 0:
		return
	if disabled_features.has(upgrade_id):
		disabled_features.erase(upgrade_id)
	else:
		disabled_features[upgrade_id] = true
	upgrades_changed.emit()
	save_game()


func get_orb_tier() -> int:
	for tier in range(ORBS.size(), 1, -1):
		if get_upgrade_level("orb_tier_%d" % tier) > 0:
			return tier
	return 1


## Kademedeki açık orblardan birini seçer.
func pick_orb(tier: int) -> SlopObjectData:
	var pool: Array[SlopObjectData] = [ORBS[tier - 1]]
	for orb in EXTRA_ORBS:
		if orb.tier == tier and get_upgrade_level(orb.upgrade_id) > 0:
			pool.append(orb)
	return pool.pick_random()


## Orb açan kartın orbu, başka kartlarda null.
func orb_of_card(data: UpgradeData) -> SlopObjectData:
	if data.effect_type == "unlock_orb":
		return ORBS[int(data.effect_value) - 1]
	for orb in EXTRA_ORBS:
		if orb.upgrade_id == data.id:
			return orb
	return null


func get_current_orb_base_hp() -> float:
	return ORBS[get_orb_tier() - 1].max_hp * orb_scale


func get_current_orb_base_byte() -> float:
	return ORBS[get_orb_tier() - 1].byte_reward * reward_scale


func get_upgrades() -> Array[UpgradeData]:
	return _upgrades.values()


func get_upgrade_level(id: String) -> int:
	return upgrade_levels.get(id, 0)


func upgrade_bonus(id: String) -> float:
	var data: UpgradeData = _purchased.get(id)
	return data.effect_value * get_upgrade_level(id) if data != null else 0.0


func get_upgrade_cost(data: UpgradeData) -> int:
	if debug_free_upgrades:
		return 0
	if data.currency_type != "byte":
		var level := get_upgrade_level(data.id)
		return data.jp_costs[level] if level < data.jp_costs.size() else int(data.base_cost)
	return roundi(data.base_cost * pow(data.cost_multiplier, get_upgrade_level(data.id)))


func is_choice_locked(data: UpgradeData) -> bool:
	return not data.exclusive_with_id.is_empty() and get_upgrade_level(data.exclusive_with_id) > 0


func is_upgrade_unlocked(data: UpgradeData) -> bool:
	if prestige < data.min_prestige and not debug_free_upgrades:
		return false
	if is_choice_locked(data):
		return false
	if not data.secondary_required_id.is_empty():
		return get_upgrade_level(data.parent_id) > 0 and get_upgrade_level(data.secondary_required_id) > 0
	if debug_free_upgrades:
		return true
	return data.parent_id.is_empty() or get_upgrade_level(data.parent_id) > 0


func cursor_radius() -> float:
	return (14.0 + hit_area_bonus) * hit_scale


func cursor_strike(primary: Node2D, point: Vector2, hit: Dictionary) -> void:
	player_slapped.emit(point, hit.is_crit)
	if randf() < stat("double_hit") and is_instance_valid(primary) and primary.can_take_damage():
		primary.take_damage(hit.damage * 0.7)
	if hit_area_bonus <= 0.0:
		return
	var radius := cursor_radius()
	for group in [&"slop_objects", &"cockroaches", &"cursor_boss", &"code_blocks"]:
		for target: Node2D in get_tree().get_nodes_in_group(group):
			var reach: float = radius + (target.body_radius() * 0.6 if target is Cockroach else 0.0)
			if target != primary and target.global_position.distance_to(point) <= reach and target.can_take_damage():
				if target is SlopObject:
					target.take_damage(hit.damage * 0.75, false, false, false, "", 1.0, point)
				else:
					target.take_damage(hit.damage * 0.75)


func get_glove(glove_id: String) -> GloveData:
	for glove in gloves:
		if glove.id == glove_id:
			return glove
	return null


func get_equipped_glove() -> GloveData:
	var cosmetic := get_glove(equipped_skins.cursor)
	return cosmetic if cosmetic != null else get_glove("epilepsi_rgb")


func wallet(currency: String) -> float:
	match currency:
		"jp":
			return available_jp
		"core":
			return boss_cores
	return current_bytes


func can_buy_upgrade(data: UpgradeData) -> bool:
	return (
		run_state == RunState.HUB and data != null and is_upgrade_unlocked(data)
		and _upgrades.get(data.id) == data
		and get_upgrade_level(data.id) < data.max_level
		and wallet(data.currency_type) >= get_upgrade_cost(data)
	)


func buy_upgrade(data: UpgradeData) -> bool:
	if not can_buy_upgrade(data):
		return false
	match data.currency_type:
		"jp":
			available_jp -= get_upgrade_cost(data)
		"core":
			boss_cores -= get_upgrade_cost(data)
		_:
			current_bytes -= get_upgrade_cost(data)
	upgrade_levels[data.id] = get_upgrade_level(data.id) + 1
	_purchased[data.id] = data
	if data.currency_type == "jp":
		xp_changed.emit()
	_recalculate_stats()
	storage_changed.emit(current_bytes, max_storage)
	upgrades_changed.emit()
	AudioManager.play_upgrade()
	save_game()
	return true


func _recalculate_stats() -> void:
	parry_unlocked = get_upgrade_level("jp_parry_unlock") > 0
	rage_unlocked = get_upgrade_level("jp_rage_unlock") > 0
	if not rage_unlocked:
		rage_current = 0.0
	_emit_rage()
	byte_multiplier = 1.0
	damage_multiplier = 1.0
	slop_luck = 1.0 + LUCK_PER_BOSS * prestige
	_stats.clear()
	for gift: Array in MelezCatalog.GIFTS:
		if melez_found.size() >= gift[0]:
			_stats[gift[1]] = stat(gift[1]) + gift[2]
	for entry in slopdex_entries:
		if discovered_slopdex.has(entry.id):
			match entry.bonus_type:
				"byte_mult":
					byte_multiplier += entry.bonus_value
				"damage_mult":
					damage_multiplier += entry.bonus_value
				"slop_luck":
					slop_luck += entry.bonus_value
				_:
					_stats[entry.bonus_type] = stat(entry.bonus_type) + entry.bonus_value
	var dmg_mult := 1.0
	var gain_mult := 1.0
	bot_power = 1.0
	for data: UpgradeData in _purchased.values():
		var level := get_upgrade_level(data.id) * (2 if severance.has(data.id) else 1)
		if level <= 0 or data.id in laid_off:
			continue
		match data.effect_type:
			"dmg_mult":
				dmg_mult *= data.effect_value
			"byte_mult":
				gain_mult *= data.effect_value
			"bot_mult":
				bot_power *= data.effect_value
			_:
				_stats[data.effect_type] = stat(data.effect_type) + data.effect_value * level
	bot_power *= 1.0 + stat("bot_all")
	_click_damage = (BASE_CLICK_DAMAGE + stat("dmg_flat")) * (1.0 + stat("dmg_pct")) * damage_multiplier * dmg_mult
	_attack_interval = BASE_HOLD_ATTACK_INTERVAL / (1.0 + stat("attack_speed"))
	crit_chance = 0.05 + stat("crit_chance")
	crit_multiplier = 2.0 + stat("crit_damage")
	hit_area_bonus = stat("hit_area")
	max_storage = base_max_storage * pow(2.2, get_upgrade_level("storage_capacity")) * (1.0 + stat("storage_pct"))
	max_active_orbs = base_max_orbs + int(stat("orb_count"))
	orb_respawn_time = 2.0 / (1.0 + stat("orb_respawn"))
	golden_orb_chance = stat("golden")
	slop_luck += stat("slop_luck")
	xp_multiplier = 1.0 + stat("xp_pct")
	max_hp = base_max_hp + stat("max_hp")
	max_shield = stat("max_shield")
	damage_reduction = stat("armor")
	drain_resist = minf(0.6, stat("drain"))
	swarm_count = int(stat("interns"))
	swarm_interval = 0.9 / (1.0 + stat("intern_speed"))
	guard_interval = 0.8 / (1.0 + stat("guard_speed"))
	electric_bot_count = int(stat("reply_bots"))
	electric_attack_interval = 1.3 / (1.0 + stat("bot_speed"))
	chain_length = base_chain_length + int(stat("chain"))
	if chapter_breaks >= current_world.break_goal and discovered_slopdex.size() == slopdex_entries.size():
		byte_multiplier += 0.25
	byte_multiplier *= (1.0 + stat("byte_pct")) * gain_mult * (1.0 + melez_bonus())


## Albümün toplam Byte payı.
func melez_bonus() -> float:
	return melez_found.size() * (MELEZ_SHARE + stat("album"))


## Yeni bir melez yapıştırıldı; ilk kez görülüyorsa true döner.
func record_melez(top: String, bottom: String) -> bool:
	var pair := MelezCatalog.key(top, bottom)
	var fresh := not melez_found.has(pair)
	melez_found[pair] = int(melez_found.get(pair, 0)) + 1
	if fresh:
		_recalculate_stats()
	save_dirty = true
	if debounce_save_timer.is_stopped():
		debounce_save_timer.start()
	return fresh


## Ayni etki anahtarini tasiyan butun kartlarin toplami.
func stat(key: String) -> float:
	return _stats.get(key, 0.0)
