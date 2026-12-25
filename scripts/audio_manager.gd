extends Node

const POOL_SIZE := 14
## Sesleri tools/build_sfx.py üretir. VARIED sesleri üçer çeşittir, her çalışta biri seçilir.
const ROOT := "res://assets/audio/sfx/"
const KEYS: Array[StringName] = [
	&"mech", &"crt", &"laser", &"modem", &"thump", &"overcharge", &"segfault", &"kernel_panic",
	&"tick", &"reveal", &"legend", &"stack", &"ram", &"zip", &"bsod", &"bolt",
	&"cmos", &"slam", &"boss_intro", &"boss_cry", &"boss_phase", &"boss_stun", &"boss_defeat", &"win_rifki", &"win_ceo", &"win_truva", &"win_agi", &"evade",
	&"charge", &"parry", &"ready", &"rage", &"nova", &"level", &"danger", &"zap",
	&"zap_chain", &"crit", &"bite", &"break", &"collect", &"upgrade", &"discovery", &"epic",
	&"mythic", &"overtime", &"full", &"connect", &"disconnect",
	&"case_hack", &"case_copy", &"case_beam", &"case_gulp", &"case_burp", &"case_birth", &"bit_lock", &"bit_slash", &"bit_shatter", &"bit_rewind",
	&"bit_saga", &"bit_dread", &"bit_near", &"bit_threat", &"bit_lick", &"bit_splat", &"bit_gift",
	&"ui_slide", &"ui_open", &"ui_close", &"ui_page", &"ui_sticker", &"ui_equip", &"ui_unequip", &"ui_on", &"ui_off", &"ui_locked", &"ui_broke",
	&"kes_grab", &"kes_snap", &"kes_new", &"kes_original", &"kes_pop",
	&"kes_gece", &"kes_isik", &"kes_makas", &"kes_kalp", &"w2_bodrum", &"w2_fis", &"w2_dongu", &"w2_sigorta",
	&"halis_goof", &"halis_serious", &"halis_lock", &"halis_relapse",
	&"kule_kat", &"w2_vinc", &"w2_isir", &"w2_kirik", &"w2_devril", &"w2_devril_dip",
	&"w2_fan", &"w2_splat", &"w2_print", &"w2_boom", &"w2_horn", &"w2_message", &"w2_wake", &"w2_air", &"w2_bsod",
]
## Açılış filminin sesleri (opening_film.gd) ve dB değerleri.
const FILM := {"box": -9.0, "lullaby": -10.0, "rain": -21.0, "pencil": -19.0, "erase": -14.0, "tick": -15.0, "ding": -9.0, "slap": -7.0, "keys": -16.0, "engine": -18.0,
	"jackpot": -9.0, "likes": -15.0, "flood": -10.0, "papers": -13.0, "stamp": -4.0, "steps": -14.0, "motor": -8.0, "truck": -6.0, "freeze": -6.0, "crash": -5.0, "snap": -4.0,
	"loom": -8.0, "blink": -7.0, "wake": -8.0, "dark": -9.0}
## Plan değişse de sürenler.
const FILM_TUNES := ["box", "lullaby"]
const VARIED: Array[StringName] = [&"hit", &"final", &"squish", &"bit_goof", &"bit_serious", &"ui_click"]

const CUSTOM_DIR := "user://custom_sfx"
var _custom: AudioStream
var _preview := AudioStreamPlayer.new()
## Bittekin'in uzun sahne muzigi; yarida kesilebilir.
var _mood := AudioStreamPlayer.new()
var _mood_fade: Tween
var _last_custom := -60
var _players: Array[AudioStreamPlayer] = []
## Arayuz sesleri oyun duraklasa da calar.
var _ui: Array[AudioStreamPlayer] = []
var _last_slide := -80
## Film sesleri: oyun duraklasa da çalar, yarıda kesilebilir.
var _film: Array[AudioStreamPlayer] = []
const UI_DB := {&"click": -15.0, &"slide": -22.0, &"broke": -9.0, &"locked": -13.0, &"equip": -9.0, &"page": -11.0}
var music := preload("res://scripts/music_player.gd").new()
var _sounds: Dictionary[StringName, Array] = {}
var _random := RandomNumberGenerator.new()
var _last_bolt := -90
var _last_bsod := -40
var _last_zap := -60
var _last_collect := -1000
var _last_full := -1500
var _combo := 0


func _ready() -> void:
	for i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.bus = &"SFX"
		add_child(player)
		_players.append(player)
	for i in 6:
		var player := AudioStreamPlayer.new()
		player.bus = &"SFX"
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(player)
		_ui.append(player)
	for i in 8:
		var player := AudioStreamPlayer.new()
		player.bus = &"SFX"
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(player)
		_film.append(player)
	add_child(music)
	add_child(preload("res://scripts/ui_feel.gd").new())
	_mood.finished.connect(func() -> void: music.mood_playing = false)
	_preview.bus = &"SFX"
	_preview.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_preview)
	_mood.bus = &"SFX"
	add_child(_mood)
	_custom = _read_audio(SettingsManager.get_value(&"custom_hit_sfx_path"))
	if _custom != null and not _valid_length(_custom.get_length()):
		_custom = null
	for key: StringName in KEYS:
		_sounds[key] = [load(ROOT + key + ".wav")]
	for cue: String in FILM:
		_sounds[StringName("film_" + cue)] = [load(ROOT + "film_%s.wav" % cue)]
	for key: StringName in VARIED:
		for i in 3:
			_sounds.get_or_add(key, []).append(load(ROOT + "%s_%d.wav" % [key, i]))


## Prompt kuleyi tırmanırken her kat bir basamak tiz çalar (pentatonik).
func play_kule(at: int, by_hand := false) -> void:
	_play(&"kule_kat", -21.0 if by_hand else -13.0, pow(2.0, ([0, 2, 4, 7, 9][at % 5] + 12 * (at / 5)) / 12.0) * (1.5 if by_hand else 1.0))


## KES-YAPIŞTIR sesleri: grab (bant), snap (ŞLAK), new, original, pop.
func play_kes(cue: String, pitch := 1.0) -> void:
	_play(StringName("kes_" + cue), {"grab": -15.0, "snap": -5.0, "new": -11.0, "original": -6.0}.get(cue, -13.0), pitch)


const TD_DB := {"fan": -21.0, "splat": -18.0, "print": -17.0, "boom": -14.0, "message": -16.0, "wake": -13.0}


## World 2 sesleri: fan, splat, print, boom, horn, message, wake, air, bsod.
func play_td(cue: String) -> void:
	_play(StringName("w2_" + cue), TD_DB.get(cue, -10.0), _random.randf_range(0.94, 1.07))


## Arayuz sesi: click, slide, open, close, page, sticker, equip, unequip, on, off, locked, broke.
func play_ui(cue: StringName) -> void:
	if cue == &"slide":
		var now := Time.get_ticks_msec()
		if now - _last_slide < 55:
			return
		_last_slide = now
	_play_stream(_sounds[StringName("ui_" + cue)].pick_random(), UI_DB.get(cue, -12.0), _random.randf_range(0.96, 1.05), _ui)


## Açılış filminin sesi: FILM tablosundaki adlar.
func play_film(id: String) -> void:
	for player in _film:
		if not player.playing:
			player.set_meta(&"cue", id)
			_play_stream(_sounds[StringName("film_" + id)][0], FILM[id], 1.0, [player] as Array[AudioStreamPlayer])
			return


## Süren film seslerini kısarak keser. keep_tune: müzik kutusu sürsün.
func stop_film(keep_tune := false) -> void:
	for player in _film:
		if not player.playing or (keep_tune and player.get_meta(&"cue", "") in FILM_TUNES):
			continue
		var fade := player.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		fade.tween_property(player, "volume_db", -50.0, 0.16)
		fade.tween_callback(player.stop)


func play_stack_overflow() -> void:
	_play(&"stack", -10)


func play_ram_chain(step: int) -> void:
	_play(&"ram", -12, pow(2.0, (clampi(step, 1, 4) - 1) / 4.0))


func play_zip_pop() -> void:
	_play(&"zip", -10)


func play_bsod_pop() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_bsod >= 40:
		_last_bsod = now
		_play(&"bsod", -7, _random.randf_range(0.9, 1.15))


func play_pulse_bolt() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_bolt >= 90:
		_last_bolt = now
		_play(&"bolt", -13)


func play_cmos_beep() -> void:
	_play(&"cmos", -13.0)


func play_end_task_slam() -> void:
	_play(&"slam", -4.0)


func play_boss_cry() -> void:
	_play(&"boss_cry", -8)


func play_boss_intro() -> void:
	_play(&"boss_intro", -7)


func play_boss_phase() -> void:
	_play(&"boss_phase", -7)


func play_boss_stun() -> void:
	_play(&"boss_stun", -7)


## Her Boss'un zafer müziği ayrıdır (oyun havası boss_defeat, Prompt Kralı'nındır).
const WINS: Array[StringName] = [&"win_rifki", &"win_ceo", &"win_truva", &"boss_defeat", &"win_agi"]


func play_boss_defeat(version: int) -> void:
	_play(WINS[clampi(version, 0, WINS.size() - 1)], -7)


func play_sniper_evade() -> void:
	_play(&"evade", -10)


func play_sniper_charge() -> void:
	_play(&"charge", -16)


func play_parry(combo: int, is_perfect: bool) -> void:
	var pitch := 1.0 + 0.065 * clampi(combo - 1, 0, 8)
	_play(&"parry", -6, pitch)
	if is_perfect:
		_play(&"parry", -10, pitch * 1.5)


func play_rage_ready() -> void:
	_play(&"ready", -11)


func play_rage_start() -> void:
	_play(&"rage", -9)


func play_rage_slam() -> void:
	_play(&"slam", -3, 0.8)
	_play(&"kernel_panic", -8)


func play_rage_nova() -> void:
	_play(&"nova", -5)


func play_roach_squish() -> void:
	_play(&"squish", -9.0, _random.randf_range(0.9, 1.12))


func play_roach_bite() -> void:
	_play(&"bite", -10.0)


func play_run_start() -> void:
	_play(&"connect", -12.0)


func play_timer_tick() -> void:
	_play(&"tick", -16.0)


func play_run_end() -> void:
	_play(&"disconnect", -12.0)


func play_electric_zap(hops: int = 0) -> void:
	var now := Time.get_ticks_msec()
	if now - _last_zap < 60:
		return
	_last_zap = now
	var strength := clampi(hops, 0, 6)
	_play(&"zap_chain" if strength > 0 else &"zap", -17.0 + strength * 0.7, 1.0 + strength * 0.045)


func _play(key: StringName, db: float, pitch := 1.0) -> void:
	_play_stream(_sounds[key].pick_random(), db, pitch)


func _play_stream(stream: AudioStream, db: float, pitch: float, pool := _players) -> void:
	for player in pool:
		if not player.playing:
			player.stream = stream
			player.volume_db = db
			player.pitch_scale = pitch
			player.play()
			return


## Kasa gösterisinin sesleri: hack, copy, beam, gulp, burp, birth.
func play_case(cue: String, pitch := 1.0) -> void:
	_play(StringName("case_" + cue), -9.0, pitch)


## Sahne müziği: saga (eski hayatı), dread (karanlık).
func play_mood(cue: String) -> void:
	if _mood_fade != null:
		_mood_fade.kill()
	_mood.stream = _sounds[StringName("bit_" + cue)][0]
	_mood.volume_db = -10.0 if cue == "saga" else -5.0
	_mood.play()
	music.mood_playing = true


func stop_mood() -> void:
	music.mood_playing = false
	if not _mood.playing:
		return
	if _mood_fade != null:
		_mood_fade.kill()
	_mood_fade = create_tween()
	_mood_fade.tween_property(_mood, "volume_db", -50.0, 0.5)
	_mood_fade.tween_callback(_mood.stop)


## Bittekin'in sesleri: goof, serious, lock, slash, shatter, rewind, near, threat, lick, splat, gift.
func play_guide(cue: String) -> void:
	var chatter := cue in ["goof", "serious"]
	_play(StringName("bit_" + cue), -17.0 if chatter else -8.0, _random.randf_range(0.9, 1.15) if chatter else 1.0)


## Halis Nasyon'un sesi: goof, serious, lock, relapse.
func play_halis(cue: String) -> void:
	var chatter := cue in ["goof", "serious"]
	_play(StringName("halis_" + cue), -18.0 if chatter else -9.0, _random.randf_range(0.88, 1.2) if chatter else 1.0)


func play_case_knock(step: int) -> void:
	_play(&"thump", -10.0, 0.9 + 0.03 * step)
	_play(&"tick", -14.0, 0.8 + 0.05 * step)


## Slopdex'in Secret kaydi da bunu calar.
func play_case_legendary() -> void:
	_play(&"legend", -11.0)


func play_case_slam() -> void:
	_play(&"slam", -5.0)


func play_level_up() -> void:
	_play(&"level", -12.0)


func play_base_warning() -> void:
	_play(&"danger", -15.0)


func play_crit() -> void:
	_play(&"crit", -10.0)


func _hit_stream() -> AudioStream:
	var preset: String = SettingsManager.get_value(&"hit_sfx_preset")
	if preset == "custom" and _custom != null:
		return _custom
	return _sounds.get(StringName(preset), _sounds[&"hit"]).pick_random()


func play_hit(is_bot: bool = false) -> void:
	var stream := _hit_stream()
	var pitch := _random.randf_range(0.92, 1.12) * (1.18 if is_bot else 1.0)
	if stream == _custom:
		var now := Time.get_ticks_msec()
		if now - _last_custom < 60:
			return
		_last_custom = now
		pitch = _random.randf_range(0.94, 1.06)
	_play_stream(stream, -24.0 if is_bot else -15.0, pitch)
	if not is_bot:
		_play(&"thump", -11.0, _random.randf_range(0.9, 1.1))


func stop_game_sounds() -> void:
	for player in _players:
		player.stop()


func stop_hit_preview() -> void:
	_preview.stop()


func play_hit_preview() -> void:
	_preview.stop()
	_preview.stream = _hit_stream()
	_preview.volume_db = -15.0
	_preview.play()


func play_break(is_final_stage: bool = false) -> void:
	if is_final_stage:
		_play(&"final", -10.0, _random.randf_range(0.94, 1.08))
	else:
		_play(&"break", -13.0)


func play_overcharge() -> void:
	_play(&"overcharge", -13.0)


func play_segfault() -> void:
	_play(&"segfault", -14.0)


func play_kernel_panic() -> void:
	_play(&"kernel_panic", -11.0)


func play_collect() -> void:
	var now := Time.get_ticks_msec()
	var elapsed := now - _last_collect
	if elapsed < 35:
		return
	_combo = mini(_combo + 1, 6) if elapsed <= 250 else 0
	_last_collect = now
	_play(&"collect", -19.0, 1.0 + 0.125 * _combo)


func play_upgrade() -> void:
	_play(&"upgrade", -14.0)


func play_slopdex(rarity_tier: String) -> void:
	match rarity_tier:
		"Epic": _play(&"epic", -12.0)
		"Mythic", "Secret": _play(&"mythic", -11.0)
		_: _play(&"discovery", -15.0)


func play_overtime() -> void:
	_play(&"overtime", -8.0)


func play_storage_full() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_full < 1500:
		return
	_last_full = now
	_play(&"full", -16.0)


func _read_audio(path: String) -> AudioStream:
	if path.is_empty() or not FileAccess.file_exists(path):
		return null
	match path.get_extension().to_lower():
		"wav":
			var wav := AudioStreamWAV.load_from_file(path)
			if wav != null:
				wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
			return wav
		"ogg":
			var ogg := AudioStreamOggVorbis.load_from_file(path)
			if ogg != null:
				ogg.loop = false
			return ogg
		"mp3":
			var mp3 := AudioStreamMP3.load_from_file(path)
			if mp3 != null:
				mp3.loop = false
			return mp3
	return null


func _valid_length(seconds: float) -> bool:
	return seconds > 0.0 and seconds <= 2.05


func custom_duration() -> float:
	return _custom.get_length() if _custom != null else 0.0


func load_custom_hit_sfx(source_path: String) -> Dictionary:
	var ext := source_path.get_extension().to_lower()
	if ext not in ["wav", "ogg", "mp3"]:
		return {"ok": false, "error": "WAV, OGG veya MP3 secin."}
	var stream := _read_audio(source_path)
	if stream == null:
		return {"ok": false, "error": "Ses dosyasi okunamadi."}
	var seconds := stream.get_length()
	if not _valid_length(seconds):
		return {"ok": false, "error": "Ses dosyasi en fazla 2.0 saniye olabilir! (Secilen: %.2f sn)" % seconds}
	var dest := CUSTOM_DIR.path_join("hit_sfx." + ext)
	var temp := dest + ".tmp"
	if DirAccess.make_dir_recursive_absolute(CUSTOM_DIR) != OK or DirAccess.copy_absolute(source_path, temp) != OK:
		return {"ok": false, "error": "Ses kopyalanamadi."}
	if DirAccess.rename_absolute(temp, dest) != OK:
		DirAccess.remove_absolute(temp)
		return {"ok": false, "error": "Ses kaydedilemedi."}
	_custom = stream
	SettingsManager.custom_file_name = source_path.get_file()
	SettingsManager.set_value(&"custom_hit_sfx_path", dest)
	SettingsManager.set_value(&"hit_sfx_preset", "custom")
	SettingsManager.save()
	return {"ok": true, "duration": seconds, "name": source_path.get_file()}
