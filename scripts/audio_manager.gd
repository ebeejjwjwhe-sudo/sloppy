extends Node

const RATE := 22050
const POOL_SIZE := 10

const CUSTOM_DIR := "user://custom_sfx"
var _custom: AudioStream
var _preview := AudioStreamPlayer.new()
var _last_custom := -60
var _players: Array[AudioStreamPlayer] = []
var _sounds: Dictionary[StringName, AudioStreamWAV] = {}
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
	_preview.bus = &"SFX"
	_preview.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_preview)
	_custom = _read_audio(SettingsManager.get_value(&"custom_hit_sfx_path"))
	if _custom != null and not _valid_length(_custom.get_length()):
		_custom = null
	_sounds[&"mech"] = _impact(0.088, 670.0, 0.56)
	_sounds[&"crt"] = _zap(0.069, 0.02)
	_sounds[&"laser"] = _laser()
	_sounds[&"thump"] = _impact(0.11, 165.0, 0.22)
	_sounds[&"overcharge"] = _notes([740.0, 1480.0, 2220.0], 0.046)
	_sounds[&"segfault"] = _notes([1760.0, 330.0, 1320.0, 220.0], 0.034)
	_sounds[&"kernel_panic"] = _impact(0.32, 96.0, 0.58)
	_sounds[&"tick"] = _notes([1550.0], 0.018)
	_sounds[&"reveal"] = _notes([440.0, 660.0, 880.0], 0.08)
	_sounds[&"legend"] = _notes([220.0, 440.0, 554.4, 659.3, 880.0, 1108.7, 1760.0], 0.095)
	_sounds[&"modem"] = _notes([1250.0, 2170.0, 980.0, 1730.0], 0.022)
	_sounds[&"stack"] = _notes([330.0, 660.0, 990.0, 1320.0, 1760.0], 0.055)
	_sounds[&"ram"] = _notes([440.0, 660.0], 0.065)
	_sounds[&"zip"] = _notes([180.0, 1046.5, 784.0, 1568.0], 0.07)
	_sounds[&"bsod"] = _impact(0.19, 148.0, 0.48)
	_sounds[&"bolt"] = _notes([1976.0, 1318.5, 880.0], 0.024)
	_sounds[&"cmos"] = _notes([1568.0, 2093.0], 0.038)
	_sounds[&"slam"] = _impact(0.28, 72.0, 0.38)
	_sounds[&"boss_intro"] = _fan_scrape()
	_sounds[&"boss_cry"] = _zap(0.48, 0.22)
	_sounds[&"boss_phase"] = _notes([165.0, 220.0, 311.0, 440.0], 0.14)
	_sounds[&"boss_stun"] = _notes([784.0, 554.0, 392.0, 196.0], 0.09)
	_sounds[&"boss_defeat"] = _notes([130.8, 196.0, 261.6, 329.6, 392.0, 523.2, 784.0], 0.16)
	_sounds[&"evade"] = _notes([520.0, 840.0, 1240.0], 0.043)
	_sounds[&"charge"] = _notes([330.0, 440.0, 660.0, 880.0, 1320.0], 0.11)
	_sounds[&"parry"] = _notes([852.0, 1457.0, 2365.0, 3495.0], 0.32, true)
	_sounds[&"ready"] = _notes([587.33, 880.0, 1174.66], 0.08)
	_sounds[&"rage"] = _notes([146.83, 293.66, 440.0, 587.33], 0.075)
	_sounds[&"nova"] = _impact(0.66, 104, 0.34)
	_sounds[&"level"] = _notes([784.0, 1174.66, 1568.0], 0.105)
	_sounds[&"danger"] = _notes([698.46], 0.07)
	_sounds[&"zap"] = _zap(0.135, 0.12)
	_sounds[&"zap_chain"] = _zap(0.18, 0.32)
	_sounds[&"crit"] = _notes([1568.0, 2349.32, 1046.5], 0.045)
	_sounds[&"squish"] = _impact(0.135, 485.0, 0.72)
	_sounds[&"bite"] = _impact(0.16, 128.0, 0.24)
	_sounds[&"hit"] = _impact(0.065, 210.0, 0.12)
	_sounds[&"break"] = _impact(0.14, 310.0, 0.66)
	_sounds[&"final"] = _impact(0.24, 168.0, 0.44)
	_sounds[&"collect"] = _notes([880.0], 0.085)
	_sounds[&"upgrade"] = _notes([523.25, 784.0], 0.12)
	_sounds[&"discovery"] = _notes([659.25, 988.0], 0.105)
	_sounds[&"epic"] = _notes([523.25, 659.25, 1046.5], 0.13)
	_sounds[&"mythic"] = _notes([392.0, 523.25, 659.25, 1046.5], 0.145)
	_sounds[&"overtime"] = _notes([440.0, 330.0, 220.0], 0.09)
	_sounds[&"full"] = _notes([330.0, 247.0], 0.085)
	_sounds[&"connect"] = _notes([392.0, 659.25, 880.0, 1318.5], 0.065)
	_sounds[&"tick"] = _impact(0.055, 1720.0, 0.15)
	_sounds[&"disconnect"] = _notes([784.0, 523.25, 261.63], 0.115)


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


func _fan_scrape() -> AudioStreamWAV:
	var samples := PackedByteArray()
	var frames := roundi(RATE * 0.72)
	samples.resize(frames * 2)
	var phase := 0.0
	var grit := 0.0
	for i in frames:
		var t := float(i) / frames
		phase += TAU * (42.0 + t * 84.0) / RATE
		grit = lerpf(grit, _random.randf_range(-1, 1), 0.28)
		var scrape := pow(maxf(0, sin(phase * 0.22)), 4) * grit
		var wave := 0.42 * sin(phase) + 0.19 * sin(phase * 3) + 0.8 * scrape
		samples.encode_s16(i * 2, roundi(21000 * wave * sin(PI * t)))
	return _wav(samples)


func play_boss_cry() -> void:
	_play(&"boss_cry", -8)


func play_boss_intro() -> void:
	_play(&"boss_intro", -7)


func play_boss_phase() -> void:
	_play(&"boss_phase", -7)


func play_boss_stun() -> void:
	_play(&"boss_stun", -7)


func play_boss_defeat() -> void:
	_play(&"boss_defeat", -7)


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


func _wav(samples: PackedByteArray) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = samples
	return stream


func _zap(duration: float, bass: float) -> AudioStreamWAV:
	var frames := roundi(RATE * duration)
	var samples := PackedByteArray()
	samples.resize(frames * 2)
	var phase := 0.0
	var crackle := 0.0
	for i in frames:
		var t := float(i) / frames
		if i % 3 == 0:
			crackle = _random.randf_range(-1.0, 1.0)
		phase += TAU * (2450.0 - 1620.0 * t + 500.0 * crackle) / RATE
		var pulse := 0.7 + 0.3 * cos(t * TAU * 6.0)
		var wave := lerpf(0.55 * signf(sin(phase)) + 0.45 * crackle, sin(phase * 0.25), bass)
		samples.encode_s16(i * 2, roundi(25000.0 * wave * pulse * (1.0 - t)))
	return _wav(samples)


func play_electric_zap(hops: int = 0) -> void:
	var now := Time.get_ticks_msec()
	if now - _last_zap < 60:
		return
	_last_zap = now
	var strength := clampi(hops, 0, 6)
	_play(&"zap_chain" if strength > 0 else &"zap", -17.0 + strength * 0.7, 1.0 + strength * 0.045)


func _impact(duration: float, frequency: float, noise_mix: float) -> AudioStreamWAV:
	var frames := roundi(duration * RATE)
	var samples := PackedByteArray()
	samples.resize(frames * 2)
	var phase := 0.0
	var noise := 0.0
	for i in frames:
		var progress := float(i) / frames
		phase += TAU * frequency * (1.0 - 0.83 * progress) / RATE
		noise = lerpf(noise, _random.randf_range(-1.0, 1.0), 0.55)
		var envelope := minf(1.0, i / 32.0) * pow(1.0 - progress, 2.5)
		var sample := lerpf(sin(phase), noise, noise_mix)
		samples.encode_s16(i * 2, roundi(24000.0 * sample * envelope))
	return _wav(samples)


func _notes(frequencies: Array[float], seconds: float, chord := false) -> AudioStreamWAV:
	var frames := roundi(seconds * RATE)
	var samples := PackedByteArray()
	samples.resize(2 * frames * (1 if chord else frequencies.size()))
	for i in frames:
		var t := float(i) / RATE
		var envelope := minf(1.0, t / 0.004) * pow(1.0 - t / seconds, 1.6)
		var mix := 0.0
		for n in frequencies.size():
			var phase := TAU * frequencies[n] * t
			var tone := (sin(phase) + 0.24 * sin(3.0 * phase)) * envelope
			if chord:
				mix += tone / frequencies.size()
			else:
				samples.encode_s16(2 * (n * frames + i), roundi(20000.0 * tone))
		if chord:
			samples.encode_s16(2 * i, roundi(24000.0 * mix))
	return _wav(samples)


func _play(key: StringName, db: float, pitch := 1.0) -> void:
	_play_stream(_sounds[key], db, pitch)


func _play_stream(stream: AudioStream, db: float, pitch: float) -> void:
	for player in _players:
		if not player.playing:
			player.stream = stream
			player.volume_db = db
			player.pitch_scale = pitch
			player.play()
			return


func play_case_tick() -> void:
	_play(&"tick", -19.0)


func play_case_reveal(rarity: int) -> void:
	_play(&"reveal", -14.0, 1.0 + rarity * 0.15)


func play_case_legendary() -> void:
	_play(&"legend", -11.0)


func play_level_up() -> void:
	_play(&"level", -12.0)


func play_base_warning() -> void:
	_play(&"danger", -21.0)


func play_crit() -> void:
	_play(&"crit", -10.0)


func _hit_stream() -> AudioStream:
	var preset: String = SettingsManager.get_value(&"hit_sfx_preset")
	if preset == "custom" and _custom != null:
		return _custom
	return _sounds.get(StringName(preset), _sounds[&"hit"])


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
		_play(&"final", -10.0)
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


func _laser() -> AudioStreamWAV:
	var samples := PackedByteArray()
	var frames := roundi(0.11 * RATE)
	samples.resize(frames * 2)
	var phase := 0.0
	for i in frames:
		var t := float(i) / frames
		phase += TAU * (2100.0 - 210.0 * floorf(t * 8.0)) / RATE
		samples.encode_s16(i * 2, roundi(13000.0 * signf(sin(phase)) * (1.0 - t)))
	return _wav(samples)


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
