extends Node
## 4. Kat ışın araması (gerçek oyun fiziğiyle). Yol tarifi yalnız puan verir, Disket'i asla taşımaz.
##   --headless res://tools/w3_track_bot_kat4.tscn -- 6 [altin|yavas]
##   --headless res://tools/w3_track_bot_kat4.tscn -- 7 [altin|yavas]
## Arama durumu .dll elini, ray/roket/donma durumunu ve geçici pencereleri içerir. 105 sn sınırı.

const STUDIO := preload("res://tools/w3_kat4_prova.gd")
const TICK := 1.0 / 60.0
const TICKS := 6
const WIDTH := 26
const WAIT_KEEP := 8
const LIMIT_MS := 105000

const KEEP: Array[String] = [
	"position", "vel", "grounded", "climbing", "face", "stun", "safe", "wall", "_wall_side",
	"_wall_left", "_wall_lock", "_boost", "_coyote", "_buffer", "_drop", "_spare", "_dash",
	"_dash_rest", "_dash_way", "_age", "_cool", "_swing", "_diving", "landed", "ruler",
	"rocket", "rocket_way", "scroll_boost", "scroll_way", "_down_was",
]
const WORLD: Array[String] = [
	"clock", "time", "stop", "running", "_was", "_tape_left",
	"fight_clock", "world_freeze", "rail", "rail_cool", "_cp_taken",
]

var game: STUDIO
var track: W3TrackKat4
var me: W3PlayerKat4
var _way: Array[Vector2] = []
var _gold: bool = false
var _slow: bool = false
var _at: int = 6
var _started: int = 0
var _last: int = 0


func _ready() -> void:
	if not OS.get_environment("APPDATA").contains("sloppy_sim"):
		push_error("Bu araç yalnız deneme klasöründe çalışır.")
		get_tree().quit(1)
		return
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if not args.is_empty() and args[0] not in ["6", "7"]:
		push_error("Güncelleme Bandı için 6, Çakışma Arenası için 7 yaz. İsteğe bağlı: altin ya da yavas.")
		get_tree().quit(1)
		return
	_at = 6 if args.is_empty() else int(args[0])
	_gold = args.has("altin")
	_slow = args.has("yavas") and not _gold
	_started = Time.get_ticks_msec()
	_mount()
	for point: Array in STUDIO.TRACKS.route(_at, _gold, _slow):
		_way.append(track.spot(float(point[0]), float(point[1])))
	var path: PackedByteArray = _search()
	var ok: bool = not path.is_empty() and _replay(path)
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
	track = game.start(_at) as W3TrackKat4
	me = game.player as W3PlayerKat4


func _snap(at: int, path: PackedByteArray, score: float) -> Dictionary:
	var p_vals: Array = []
	for key: String in KEEP:
		p_vals.append(me.get(key))
	var w_vals: Array = []
	for key: String in WORLD:
		w_vals.append(track.get(key))
	var bits: int = 0
	for i in track.bits.size():
		if bool(track.bits[i].taken):
			bits |= 1 << i
	var movers_state: Array = []
	for item: Dictionary in track.movers:
		var kind: String = str(item.kind)
		if kind == "don":
			movers_state.append([float(item.hold), float(item.gone)])
		elif kind == "yay":
			movers_state.append([float(item.kick)])
		elif kind == "balon":
			movers_state.append([float(item.gone)])
	var pads: Array = []
	for pad: Dictionary in track.frozen_pads:
		pads.append({"box": pad.box as Rect2, "left": float(pad.left)})
	var purse: int = mini(_at, W3Progress.COINS - 1)
	return {
		"me": p_vals,
		"world": w_vals,
		"tape": track.tape.duplicate(),
		"hand": track.hand.duplicate(),
		"cp_hand": track._cp_hand.duplicate(),
		"bits": bits,
		"dlls": track.dll_mask(),
		"movers": movers_state,
		"pads": pads,
		"grounded": me.grounded,
		"at": at,
		"path": path,
		"score": score,
		"gold": game.progress.golds[_at],
		"wallet": game.progress.wallet[purse],
		"earned": game.progress.earned[purse],
		"recent": game._recent[purse],
	}


func _load(state: Dictionary) -> void:
	var p_vals: Array = state.me
	for i in KEEP.size():
		me.set(KEEP[i], p_vals[i])
	me.jump_pressed = false
	me.dash_pressed = false
	me.delete_pressed = false
	var w_vals: Array = state.world
	for i in WORLD.size():
		track.set(WORLD[i], w_vals[i])
	var saved_tape: PackedInt32Array = state.tape
	track.tape = saved_tape.duplicate()
	var saved_hand: Array = state.hand
	track.hand.assign(saved_hand)
	var saved_cp_hand: Array = state.cp_hand
	track._cp_hand.assign(saved_cp_hand)
	var bits: int = int(state.bits)
	for i in track.bits.size():
		track.bits[i].taken = (bits & (1 << i)) != 0
	track.set_dll_mask(int(state.dlls))
	var movers_state: Array = state.movers
	var mi: int = 0
	for item: Dictionary in track.movers:
		var kind: String = str(item.kind)
		if kind == "don":
			var row: Array = movers_state[mi]
			item.hold = float(row[0])
			item.gone = float(row[1])
			mi += 1
		elif kind == "yay":
			var row: Array = movers_state[mi]
			item.kick = float(row[0])
			mi += 1
		elif kind == "balon":
			var row: Array = movers_state[mi]
			item.gone = float(row[0])
			mi += 1
	track.frozen_pads.clear()
	var pads: Array = state.pads
	for pad: Dictionary in pads:
		track.frozen_pads.append({"box": pad.box as Rect2, "left": float(pad.left)})
	track._move_all()
	track.sync_pieces()
	track.falls = 0
	track.stuck = 0
	track.flash = 0.0
	game.progress.laps[_at] = 0
	game.progress.best[_at] = 0.0
	game.progress.tapes[_at] = []
	game.progress.golds[_at] = bool(state.gold)
	var purse: int = mini(_at, W3Progress.COINS - 1)
	game.progress.wallet[purse] = float(state.wallet)
	game.progress.earned[purse] = float(state.earned)
	game._recent[purse] = float(state.recent)


func _dll_id(kind: String) -> int:
	match kind:
		"roket":
			return 1
		"zipla":
			return 2
		"dondur":
			return 3
	return 0


func _state_key() -> int:
	var qx: int = clampi(floori(track.along(me.position.x) / 12.0) + 64, 0, 511)
	var qy: int = clampi(floori(track.over(me.position.y) / 12.0) + 32, 0, 127)
	var qvx: int = clampi(roundi(me.vel.x / 115.0) + 7, 0, 15)
	var qvy: int = clampi(roundi(me.vel.y / 115.0) + 7, 0, 15)
	var h0: int = _dll_id(track.hand[0]) if track.hand.size() > 0 else 0
	var h1: int = _dll_id(track.hand[1]) if track.hand.size() > 1 else 0
	var hand_bits: int = h0 | (h1 << 2)
	var flags: int = (
		int(track.rail >= 0)
		| (int(me.rocket > 0.0) << 1)
		| (int(track.world_freeze > 0.0) << 2)
		| (int(not track.frozen_pads.is_empty()) << 3)
		| (int(game.progress.golds[_at]) << 4)
		| (clampi(track.stop, 0, 7) << 5)
		| (int(me._spare > 0) << 8)
	)
	return qx | (qy << 9) | (qvx << 16) | (qvy << 20) | (hand_bits << 24) | (flags << 28)


func _input_step(code: int, step: int) -> void:
	var action: int = code % 6
	me.move = float(code / 6 - 1) * float(track.side)
	me.climb = -1.0 if action == 2 else 0.0
	me.jump_pressed = action == 1 and step == 0
	me.jump_held = action == 3 or (action == 1 and step < TICKS - 1)
	me.dash_pressed = action == 4 and step == 0
	me.delete_pressed = action == 5 and step == 0


func _search() -> PackedByteArray:
	var beam: Array = [_snap(0, PackedByteArray(), 0.0)]
	var stalled: int = 0
	for turn in 480:
		if stalled > 55 or Time.get_ticks_msec() - _started > LIMIT_MS:
			break
		stalled += 1
		var pool: Dictionary = {}
		for state: Dictionary in beam:
			_load(state)
			var can_dash: bool = me._dash_rest <= TICK and me.rocket <= 0.0
			var holding: bool = (me.vel.y < 0.0 and not me._boost) or me.ruler > 0.0 or me.is_dashing()
			var can_cling: bool = not me.grounded
			var can_del: bool = not _slow and (
				(not me.grounded and not track.hand.is_empty())
				or (me.grounded and track.hand.size() >= 2)
			)
			for code in 18:
				var action: int = code % 6
				if action == 2 and not can_cling:
					continue
				if action == 3 and not holding:
					continue
				if action == 4 and not can_dash:
					continue
				if action == 5 and not can_del:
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
					if game.progress.golds[_at] == _gold:
						var result: PackedByteArray = (state.path as PackedByteArray).duplicate()
						result.append(code)
						return result
					continue
				if track.falls > 0 or (turn > 4 and not track.running):
					continue
				if game.progress.golds[_at] and not _gold:
					continue
				var at: int = int(state.at)
				while at < _way.size() and _reached(at):
					at += 1
				if at > _last:
					_last = at
					stalled = 0
					if OS.has_environment("W3_IZ"):
						print("%2d  %.1f  a%.0f v%.0f  kayıt %d  el %s" % [at, track.time, track.along(me.position.x), track.over(me.position.y), track.stop, track.hand])
				var target: Vector2 = _way[mini(at, _way.size() - 1)]
				var bonus: float = 0.0
				if _gold and game.progress.golds[_at]:
					bonus += 200.0
				elif _gold and not game.progress.golds[_at] and ("zipla" in track.hand or "dondur" in track.hand):
					bonus += 40.0
				var score: float = float(at) * 1000.0 - me.position.distance_to(target) + bonus
				var key: int = _state_key()
				if not pool.has(key) or float(pool[key].score) < score:
					var next_path: PackedByteArray = (state.path as PackedByteArray).duplicate()
					next_path.append(code)
					pool[key] = _snap(at, next_path, score)
		if pool.is_empty():
			break
		var all: Array = pool.values()
		all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.score) > float(b.score))
		beam = all.slice(0, WIDTH)
		var waiting: Array = all.slice(WIDTH).filter(func(s: Dictionary) -> bool: return bool(s.grounded) and int(s.at) >= _last - 1)
		beam.append_array(waiting.slice(0, WAIT_KEEP))
	if not beam.is_empty():
		_load(beam[0])
		print("Disket a%.0f v%.0f, kayıt %d, altın %s, el %s, ray %d" % [track.along(me.position.x), track.over(me.position.y), track.stop, game.progress.golds[_at], track.hand, track.rail])
	return PackedByteArray()


func _reached(at: int) -> bool:
	var target: Vector2 = _way[at]
	if me.position.distance_to(target) > 34.0:
		return false
	if _gold and target.distance_to(track.gold) < 34.0 and not game.progress.golds[_at]:
		return false
	for i in track.stops.size():
		if target.distance_to(track.stops[i]) < 28.0 and track.stop <= i:
			return false
	if not _slow:
		for item: Dictionary in track.dlls:
			var kind: String = str(item.kind)
			if target.distance_to(item.at as Vector2) < 32.0 and not bool(item.taken) and track.hand.size() < W3TrackKat4.MAX_HAND and not (kind in track.hand):
				return false
	return true


## Aramayı tümüyle atıp tertemiz bir oyunda yalnız tuşları yeniden bas.
func _replay(path: PackedByteArray) -> bool:
	_mount()
	var flags: Array[int] = []
	var trace := PackedVector2Array()
	var used: Dictionary[String, bool] = {}
	var dll_uses: int = 0
	for code in path:
		for step in TICKS:
			_input_step(code, step)
			var before_stop: int = track.stop
			var before_dll: String = track.last_dll
			game.tick(TICK)
			if track.falls > 0 or game.lane != track:
				return false
			if track.stop != before_stop:
				flags.append(track.stop)
			if track.last_dll != before_dll and not track.last_dll.is_empty():
				used["dll_" + track.last_dll] = true
				dll_uses += 1
				track.last_dll = ""
			if track.rail >= 0:
				used["ray"] = true
			if track.world_freeze > 0.0:
				used["donma"] = true
			if not track.frozen_pads.is_empty():
				used["don_pencere"] = true
			if me.rocket > 0.0:
				used["roket"] = true
			if me.scroll_boost > 0.0:
				used["kaydir"] = true
			if me.grounded:
				for item: Dictionary in track.clashes:
					if track._stood_on(me, item.box as Rect2):
						used["kavga"] = true
						break
				for item: Dictionary in track.focuses:
					if bool(item.active) and track._stood_on(me, item.box as Rect2):
						used["odak"] = true
						break
			trace.append(Vector2(track.along(me.position.x), track.over(me.position.y)))
			if game.progress.laps[_at] > 0:
				return _report(path, flags, used, dll_uses, trace)
	return false


func _report(path: PackedByteArray, flags: Array[int], used: Dictionary[String, bool], dll_uses: int, trace: PackedVector2Array) -> bool:
	var p: W3Progress = game.progress
	var best: float = p.best[_at]
	var mode: String = "KESTİRME" if _gold else ("YAVAŞ" if _slow else "TUR")
	var income: float = game.track_copy_income(_at)
	print("%s  %s  %.3f sn, kayıtlar %s, düşüş %d, altın %s, hareket %s, %s" % [track.info.name, mode, best, flags, track.falls, p.golds[_at], track.info.gift, used.keys()])
	print("Kopya %d kare, gelir %.3f/sn, hedef gümüş %.1f altın %.1f." % [p.tapes[_at].size() / 3, income, best * 2.5, best * 1.7])
	if p.golds[_at] != _gold or not game.has_move(str(track.info.gift)) or income <= 0.0 or p.tapes[_at].is_empty():
		return false
	if _slow and dll_uses > 0:
		return false
	if _gold == (flags.size() == track.stops.size()) or track.stop != track.stops.size():
		return false
	var tag: String = "yavas" if _slow else str(int(_gold))
	var file: FileAccess = FileAccess.open("user://kat4_%d_%s.json" % [_at, tag], FileAccess.WRITE)
	if file == null:
		return false
	var points: Array = []
	for pos in trace:
		points.append([roundi(pos.x), roundi(pos.y)])
	file.store_string(JSON.stringify({"codes": Array(path), "points": points, "time": best, "flags": flags, "used": used.keys()}))
	return true
