extends Node
## Hangi müziğin çalacağına oyunun durumuna bakarak kendisi karar verir. AudioManager ekler.
## Parçaları tools/build_music.py üretir: menu, tree, run_0..2, boss_<sürüm>_<faz>.

const ROOT := "res://assets/audio/music/"
const BOSSES := 5
const RUNS := 3
const DB := {"menu": -13.0, "tree": -16.0, "run": -15.0, "boss": -12.0}
## Bütün Boss'larda tek parça istenirse adı buraya yazılır (ör. "boss_3_1"). Boş: her Boss'un kendi müziği.
const ONE_BOSS_TRACK := ""
## Zafer müziği bitene kadar susar.
const VICTORY_HUSH := 5.0

var menu_open := false
## Boss'un sahnedeki fazı: -1 sessizlik (iniş ve dönüşüm anı), 0 normal, 1 öfke, 2 gardiyanlar.
var boss_phase := -1
## Bittekin'in film müziği çalarken susar.
var mood_playing := false
var track := ""

var _streams: Dictionary[String, AudioStream] = {}
var _decks: Array[AudioStreamPlayer] = []
var _gain: Array[float] = [0.0, 0.0]
var _live := 0
## Menü ve ağaç müziği kaldığı yerden sürer.
var _spots := {}
var _run := -1
var _hush := 0.0
var _last := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		var deck := AudioStreamPlayer.new()
		deck.bus = &"Music"
		add_child(deck)
		_decks.append(deck)
	var names := ["menu", "tree"]
	for i in RUNS:
		names.append("run_%d" % i)
	for version in BOSSES:
		for phase in 3:
			names.append("boss_%d_%d" % [version, phase])
	for id: String in names:
		var stream: AudioStreamOggVorbis = load(ROOT + id + ".ogg")
		stream.loop = true
		_streams[id] = stream
	_last = Time.get_ticks_msec()
	_connect.call_deferred()


# GameManager bu düğümden sonra yüklenir.
func _connect() -> void:
	GameManager.run_started.connect(func() -> void: _run = (_run + 1) % RUNS)
	GameManager.boss_victory.connect(func(_tokens: int) -> void: _hush = VICTORY_HUSH)


func _wanted() -> String:
	if menu_open:
		return "menu"
	if GameManager.boss_active:
		if boss_phase < 0 or GameManager.boss_dying:
			return ""
		return "boss_%d_%d" % [BossCockroach.version(), boss_phase] if ONE_BOSS_TRACK.is_empty() else ONE_BOSS_TRACK
	if GameManager.run_state == GameManager.RunState.ACTIVE:
		return "run_%d" % maxi(0, _run)
	return "" if _hush > 0.0 and GameManager.victory_open else "tree"


func _process(_delta: float) -> void:
	# Vuruş anındaki ağır çekim müziği etkilemesin.
	var now := Time.get_ticks_msec()
	var delta := minf(0.1, (now - _last) / 1000.0)
	_last = now
	_hush = maxf(0.0, _hush - delta)
	var wanted := _wanted()
	if wanted != track:
		_switch(wanted)
	for i in 2:
		var deck := _decks[i]
		if not deck.playing and not deck.stream_paused:
			continue
		var goal := 1.0 if i == _live and not track.is_empty() else 0.0
		if mood_playing:
			goal = 0.0
		_gain[i] = move_toward(_gain[i], goal, (2.0 if goal > _gain[i] else 1.8) * delta)
		deck.volume_db = _level(i) + linear_to_db(maxf(0.0001, _gain[i]))
		var silent := _gain[i] <= 0.0
		if silent and (i != _live or track.is_empty()):
			deck.stream_paused = false
			deck.stop()
		else:
			deck.stream_paused = silent and mood_playing


func _level(i: int) -> float:
	return DB[str(_decks[i].get_meta(&"track", "menu")).get_slice("_", 0)]


func _switch(wanted: String) -> void:
	if track in ["menu", "tree"] and _decks[_live].playing:
		_spots[track] = _decks[_live].get_playback_position()
	var hard := track.begins_with("boss") or wanted.begins_with("boss")
	track = wanted
	if hard:
		# Boss geçişleri keskindir: eski parça hemen kesilir.
		_gain[_live] = minf(_gain[_live], 0.25)
	if wanted.is_empty():
		return
	_live = 1 - _live
	var deck := _decks[_live]
	deck.stream_paused = false
	deck.stream = _streams[wanted]
	deck.set_meta(&"track", wanted)
	_gain[_live] = 1.0 if wanted.begins_with("boss") else 0.0
	deck.volume_db = _level(_live) + linear_to_db(maxf(0.0001, _gain[_live]))
	deck.play(_spots.get(wanted, 0.0))
