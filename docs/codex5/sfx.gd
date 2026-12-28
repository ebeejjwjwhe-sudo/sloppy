extends Node

# Bağımsız demo. Her katman [gecikme ms, süre ms, ilk Hz, son Hz, güç, hışırtı payı].
const RATE := 22050
const VOICES := 6
const EFFECTS := {
	"snap": [[0, 80, 1300, 110, 0.87, 0.65], [19, 275, 510, 246, 0.59, 0.08], [58, 148, 953, 186, 0.3, 0.14]],
	"rewind": [[0, 315, 88, 1000, 0.40, 0.28], [65, 162, 188, 960, 0.38, 0.38], [151, 118, 355, 1370, 0.38, 0.48]],
	"step": [[0, 62, 146, 67, 0.38, 0.34], [17, 29, 320, 148, 0.18, 0.65]],
	"flip": [[0, 82, 270, 830, 0.55, 0.19], [48, 61, 730, 360, 0.45, 0.12]],
	"coin": [[0, 57, 1030, 1040, 0.55, 0.03], [36, 135, 1570, 1550, 0.45, 0.0]],
	"strike": [[0, 48, 1500, 170, 0.72, 0.78], [15, 100, 240, 56, 0.84, 0.13]],
	"block": [[0, 52, 420, 210, 0.68, 0.43], [3, 112, 867, 837, 0.46, 0.02], [4, 72, 1498, 1476, 0.24, 0.0]],
	"hurt": [[0, 155, 256, 65, 0.86, 0.26], [42, 127, 177, 57, 0.54, 0.45]],
	"heal": [[0, 182, 360, 730, 0.58, 0.0], [68, 196, 712, 1080, 0.44, 0.0]],
	"burst": [[0, 255, 154, 42, 0.91, 0.37], [23, 136, 1850, 230, 0.66, 0.78], [96, 110, 420, 74, 0.5, 0.52]],
	"build": [[0, 80, 240, 96, 0.78, 0.24], [83, 111, 346, 139, 0.82, 0.26], [91, 100, 954, 923, 0.26, 0.0]],
	"pick": [[0, 56, 465, 900, 0.53, 0.02], [9, 35, 820, 1280, 0.23, 0.14]],
	"win": [[0, 173, 210, 850, 0.64, 0.06], [100, 295, 880, 883, 0.55, 0.0], [129, 265, 1320, 1322, 0.35, 0.0]],
	"lose": [[0, 394, 362, 56, 0.68, 0.05], [34, 377, 338, 48, 0.42, 0.12]],
	"kill": [[0, 100, 633, 97, 0.67, 0.22], [42, 154, 190, 39, 0.79, 0.44]],
	"start": [[0, 140, 109, 460, 0.72, 0.07], [61, 180, 420, 830, 0.43, 0.04]],
}

var _players: Array[AudioStreamPlayer] = []
var _sounds: Dictionary[String, AudioStreamWAV] = {}
var _rng := RandomNumberGenerator.new()
var _next := 0
var muted := false:
	set(value):
		muted = value
		if muted:
			for player in _players:
				player.stop()


func _ready() -> void:
	_rng.seed = 481
	for key: String in EFFECTS:
		_sounds[key] = _render(EFFECTS[key])
	for i in VOICES:
		var player := AudioStreamPlayer.new()
		player.volume_db = -16.0
		add_child(player)
		_players.append(player)
	_rng.randomize()


func play(key: String) -> void:
	if muted or not _sounds.has(key):
		return
	for offset in VOICES:
		var slot := (_next + offset) % VOICES
		if not _players[slot].playing:
			_next = slot
			break
	var player := _players[_next]
	if player.playing and key == "step":
		return
	_next = (_next + 1) % VOICES
	player.stream = _sounds[key]
	player.pitch_scale = _rng.randf_range(0.93, 1.07) if key in ["step", "strike", "coin", "kill"] else 1.0
	player.play()


func _render(layers: Array) -> AudioStreamWAV:
	var mix := PackedFloat32Array()
	for layer: Array in layers:
		var first := roundi(layer[0] * RATE * 0.001)
		var count := roundi(layer[1] * RATE * 0.001)
		if first + count > mix.size():
			mix.resize(first + count)
		var phase := 0.0
		var noise := 0.0
		for i in count:
			var t := float(i) / count
			phase += lerpf(layer[2], layer[3], t) * TAU / RATE
			if i % 3 == 0:
				noise = _rng.randf_range(-1.0, 1.0)
			var tone := sin(phase) * 0.83 + sin(phase * 3.0) * 0.17
			var envelope := minf(i / 32.0, 1.0) * (1.0 - t) * (1.0 - t)
			mix[first + i] += lerpf(tone, noise, layer[5]) * envelope * layer[4]
	var pcm := PackedByteArray()
	pcm.resize(mix.size() * 2)
	for i in mix.size():
		pcm.encode_s16(i * 2, roundi(tanh(mix[i]) * 32767.0))
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = RATE
	sound.data = pcm
	return sound
