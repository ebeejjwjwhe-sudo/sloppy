extends Node
## w3_track_bot'un ışın araması. Yol tarifi yalnız puan verir, Disket'i asla taşımaz.
## --headless res://tools/w3_track_bot_kat3.tscn -- 4 [altin]    (Tuval için 5)
## Her iki kipte de kapıdan çıkılır. Altın kipinde aynı turda hem altın hem bitiş şart.

const STUDIO := preload("res://tools/w3_kat3_prova.gd")
const TICK := 1.0 / 60.0
const TICKS := 6
const WIDTH := 16
const KEEP := ["position", "vel", "grounded", "climbing", "face", "stun", "safe", "wall", "_wall_side",
	"_wall_left", "_wall_lock", "_boost", "_coyote", "_buffer", "_drop", "_spare", "_dash", "_dash_rest",
	"_dash_way", "_age", "_cool", "_swing", "_diving", "landed", "ruler"]
const WORLD := ["clock", "time", "stop", "running", "_was", "_tape_left", "tape", "grip", "charged",
	"nail", "pen", "up_next", "erasing", "painting"]

var game: STUDIO
var track: W3TrackKat3
var me: W3PlayerKat3
var _way: Array[Vector2] = []
var _gold: bool = false
var _at: int = 4
var _started: int = 0
var _last: int = 0


func _ready() -> void:
	if not OS.get_environment("APPDATA").contains("sloppy_sim"):
		push_error("Bu araç yalnız deneme klasöründe çalışır.")
		get_tree().quit(1)
		return
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and args[0] not in ["4", "5"]:
		push_error("Galeri için 4, Tuval için 5 yaz. Kestirme için sonuna altin ekle.")
		get_tree().quit(1)
		return
	_at = 4 if args.is_empty() else int(args[0])
	_gold = args.has("altin")
	_started = Time.get_ticks_msec()
	_mount()
	for point: Array in STUDIO.TRACKS.route(_at, _gold):
		_way.append(track.spot(point[0], point[1]))
	var path := _search()
	var ok := not path.is_empty() and _replay(path)
	if not ok:
		printerr("BİTMEDİ. Sıradaki durak %d/%d." % [_last + 1, _way.size()])
	print("Arama ve doğrulama %.2f sn sürdü." % ((Time.get_ticks_msec() - _started) / 1000.0))
	get_tree().quit(0 if ok else 1)


func _mount() -> void:
	if game != null:
		game.free()
	seed(3)
	game = STUDIO.new()
	add_child(game)
	track = game.start(_at) as W3TrackKat3
	me = game.player as W3PlayerKat3


func _snap(at: int, path: PackedByteArray, score: float) -> Dictionary:
	var player: Array = []
	for key: String in KEEP:
		player.append(me.get(key))
	var world: Array = []
	for key: String in WORLD:
		world.append(track.tape.duplicate() if key == "tape" else track.get(key))
	var bits := 0
	for i in track.bits.size():
		if track.bits[i].taken:
			bits |= 1 << i
	var purse := mini(_at, W3Progress.COINS - 1)
	return {"me": player, "world": world, "bits": bits, "at": at, "path": path, "score": score,
		"gold": game.progress.golds[_at], "wallet": game.progress.wallet[purse],
		"earned": game.progress.earned[purse], "recent": game._recent[purse]}


func _load(state: Dictionary) -> void:
	for i in KEEP.size():
		me.set(KEEP[i], state.me[i])
	for i in WORLD.size():
		track.set(WORLD[i], state.world[i].duplicate() if WORLD[i] == "tape" else state.world[i])
	for i in track.bits.size():
		track.bits[i].taken = bool(state.bits & (1 << i))
	track.falls = 0
	track.stuck = 0
	track.flash = 0.0
	game.progress.golds[_at] = state.gold
	var purse := mini(_at, W3Progress.COINS - 1)
	game.progress.wallet[purse] = state.wallet
	game.progress.earned[purse] = state.earned
	game._recent[purse] = state.recent


func _input_step(code: int, step: int) -> void:
	var action := code % 5
	me.move = (code / 5 - 1) * track.side
	me.climb = -1.0 if action == 2 else 0.0
	me.jump_pressed = action == 1 and step == 0
	me.jump_held = action == 3 or (action == 1 and step < TICKS - 1)
	me.dash_pressed = action == 4 and step == 0


func _search() -> PackedByteArray:
	var beam: Array = [_snap(0, PackedByteArray(), 0.0)]
	var stalled := 0
	for turn in 420:
		if stalled > 28 or Time.get_ticks_msec() - _started > 105000:
			break
		stalled += 1
		var pool: Dictionary = {}
		for state: Dictionary in beam:
			_load(state)
			var dash := me._dash_rest <= TICK
			var holding := not track.painting and me.vel.y < 0.0 and not me._boost
			for code in 15:
				if (code % 5 == 4 and not dash) or (code % 5 == 3 and not holding):
					continue
				_load(state)
				for step in TICKS:
					_input_step(code, step)
					track.move(TICK)
					me.tick(TICK)
					track.touch(TICK)
					if track.falls > 0 or game.progress.laps[_at] > 0:
						break
				if game.progress.laps[_at] > 0:
					var result: PackedByteArray = state.path.duplicate()
					result.append(code)
					return result
				if track.falls > 0 or turn > 4 and not track.running:
					continue
				if game.progress.golds[_at] and not _gold:
					continue
				var at: int = state.at
				while at < _way.size() and _reached(at):
					at += 1
				if at > _last:
					_last = at
					stalled = 0
					if OS.has_environment("W3_IZ"):
						print("%2d  %.1f  a%.0f v%.0f  kayıt %d" % [at, track.time, track.along(me.position.x), track.over(me.position.y), track.stop])
				var target := _way[mini(at, _way.size() - 1)]
				var score := at * 1000.0 - me.position.distance_to(target)
				var key := Vector4i(floori(me.position.x / 10.0), floori(me.position.y / 10.0), roundi(me.vel.x / 105.0), roundi(me.vel.y / 110.0))
				if not pool.has(key) or pool[key].score < score:
					var path: PackedByteArray = state.path.duplicate()
					path.append(code)
					pool[key] = _snap(at, path, score)
		if pool.is_empty():
			break
		var all := pool.values()
		all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.score > b.score)
		beam = all.slice(0, WIDTH)
	if not beam.is_empty():
		_load(beam[0])
		print("Disket a%.0f v%.0f, kayıt %d, altın %s, el %d" % [track.along(me.position.x), track.over(me.position.y), track.stop, game.progress.golds[_at], track.grip])
	return PackedByteArray()


func _reached(at: int) -> bool:
	var target := _way[at]
	if me.position.distance_to(target) > 30.0:
		return false
	if _gold and target.distance_to(track.gold) < 25.0 and not game.progress.golds[_at]:
		return false
	for i in track.stops.size():
		if target.distance_to(track.stops[i]) < 28.0 and track.stop <= i:
			return false
	for i in track.hands.size():
		var hand := track.hands[i]
		if track.spot(hand[1], hand[2]) == target:
			return track.grip == i and track.charged
	return true


## Aramayı tümüyle atıp tertemiz bir oyunda yalnız tuşları yeniden bas.
func _replay(path: PackedByteArray) -> bool:
	_mount()
	var flags: Array[int] = []
	var trace := PackedVector2Array()
	var used := {}
	for code in path:
		for step in TICKS:
			_input_step(code, step)
			var before := track.stop
			game.tick(TICK)
			if track.falls > 0 or game.lane != track:
				return false
			if track.stop != before:
				flags.append(track.stop)
			if track.charged:
				used["avuç"] = true
			if track.nail >= 0:
				used["tırnak"] = true
			if track.pen != 0.0:
				used["çizgi"] = true
			if track.erasing:
				used["silgi"] = true
			trace.append(Vector2(track.along(me.position.x), track.over(me.position.y)))
			if game.progress.laps[_at] > 0:
				return _report(path, flags, used, trace)
	return false


func _report(path: PackedByteArray, flags: Array[int], used: Dictionary, trace: PackedVector2Array) -> bool:
	var p := game.progress
	var best := p.best[_at]
	print("%s  %s  %.3f sn, kayıtlar %s, düşüş %d, altın %s, hareket %s, %s" % [track.info.name, "KESTİRME" if _gold else "TUR", best, flags, track.falls, p.golds[_at], track.info.gift, used.keys()])
	print("Kopya %d kare, gelir %.3f/sn, hedef gümüş %.1f altın %.1f." % [p.tapes[_at].size() / 3, p.copy_income(_at), best * 2.5, best * 1.7])
	if p.golds[_at] != _gold or not p.can_move(track.info.gift) or p.copy_income(_at) <= 0.0 or p.tapes[_at].is_empty():
		return false
	if _gold == (flags.size() == track.stops.size()) or track.stop != track.stops.size():
		return false
	var file := FileAccess.open("user://kat3_%d_%d.json" % [_at, int(_gold)], FileAccess.WRITE)
	if file == null:
		return false
	var points: Array = []
	for pos in trace:
		points.append([roundi(pos.x), roundi(pos.y)])
	file.store_string(JSON.stringify({"codes": Array(path), "points": points, "time": best, "flags": flags}))
	return true
