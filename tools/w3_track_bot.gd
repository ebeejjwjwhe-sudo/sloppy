extends Node
## Parkurların gerçekten bitirilebildiğini kanıtlar: oyunun kendi fiziğiyle (W3Player + W3Track) arama yapan robot.
## Kendi APPDATA kopyasında çalışır (yolu "sloppy_sim" içermeli).
##   ... --headless res://tools/w3_track_bot.tscn -- <parkur 0-3> [altin]
## "altin": gizli altın kısayola, bütün hareketler açıkken ulaşılabildiğini dener.
## Her 0.1 saniyede bir karar verir (insan eli kadar kaba), yani yalnız kusursuz elle geçilen yer bırakmaz.

const TICK := 1.0 / 60.0
const TICKS := 6
const WIDTH := 44
const LIMIT := 90.0
const KEEP := ["position", "vel", "grounded", "climbing", "face", "stun", "safe", "wall", "_wall_side", "_wall_left", "_wall_lock", "_boost", "_coyote", "_buffer", "_drop", "_spare", "_dash", "_dash_rest", "_dash_way", "_age", "_cool", "_swing", "_diving", "landed"]

var game: W3Game
var track: W3Track
var _way: Array[Vector2] = []


func _ready() -> void:
	if not OS.get_environment("APPDATA").contains("sloppy_sim"):
		push_error("Bu araç yalnız deneme klasöründe çalışır.")
		get_tree().quit(1)
		return
	seed(3)
	var args := OS.get_cmdline_user_args()
	var at := int(args[0]) if args.size() > 0 else 0
	var gold := args.has("altin")
	var p := W3Progress.new()
	p.on_disk = false
	p.opened = 4
	for i in W3Tracks.ORDER.slice(0, W3Tracks.turn(3) if gold else W3Tracks.turn(at)):
		p.laps[i] = 1
	game = W3Game.new()
	game.quiet = true
	game.progress = p
	add_child(game)
	track = game.lanes[at]
	(track as W3TrackEk).bare = true
	for point: Array in track.info.way:
		_way.append(track.spot(point[0], point[1]))
	var ok := _search(gold)
	get_tree().quit(0 if ok else 1)


func _save_world() -> Dictionary:
	var kept := {"clock": track.clock, "don": []}
	for item in track.movers:
		if item.kind in ["don", "balon"]:
			kept.don.append([item.get("hold", 0.0), item.gone])
	return kept


func _load_world(kept: Dictionary) -> void:
	track.clock = kept.clock
	var i := 0
	for item in track.movers:
		if item.kind in ["don", "balon"]:
			if item.has("hold"):
				item.hold = kept.don[i][0]
			item.gone = kept.don[i][1]
			i += 1
	track._move_all()


func _snap(at: int) -> Dictionary:
	var me := {}
	for field: String in KEEP:
		me[field] = game.player.get(field)
	return {"me": me, "world": _save_world(), "at": at, "stop": track.stop, "running": track.running}


func _load(state: Dictionary) -> void:
	for field: String in KEEP:
		game.player.set(field, state.me[field])
	_load_world(state.world)
	track.stop = state.stop
	track.running = state.running


func _search(gold: bool) -> bool:
	var me := game.player
	me.position = track.spot(-20.0, 0.0)
	game.lane = track
	track._was = -20.0
	track.gold = track.gold if gold else Vector2.INF
	if gold:
		return _reach_gold()
	return _run([_snap(0)], track.goal, "TUR")


# Altına, yola en yakın duraklardan birinden çıkılır.
func _reach_gold() -> bool:
	var order := _way.duplicate()
	order.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(track.gold) < b.distance_to(track.gold))
	for from: Vector2 in order.slice(0, 4):
		game.player.arrive(from)
		track.begin()
		track.stop = 0
		_way.assign([track.gold])
		if _run([_snap(0)], track.gold, "ALTIN", 14.0):
			return true
	return false


func _run(beam: Array, goal: Vector2, title: String, limit := LIMIT) -> bool:
	var me := game.player
	var clock := 0.0
	var far := 0
	var stalled := 0.0
	var fell := [0]
	var catch := func(event: StringName, _detail: Dictionary) -> void:
		if event == &"fell":
			fell[0] += 1
	game.happened.connect(catch)
	var golds := game.progress.golds
	while clock < limit and stalled < 9.0:
		clock += TICKS * TICK
		stalled += TICKS * TICK
		var next := {}
		for state: Dictionary in beam:
			var can_dash: bool = game.progress.can_move("atil") and state.me._dash_rest <= 0.0
			for way: float in [1.0, -1.0, 0.0]:
				for jump in 4 if can_dash else 3:
					_load(state)
					fell[0] = 0
					me.move = way * track.side
					me.climb = 0.0
					me.jump_held = jump == 1 or jump == 2
					me.jump_pressed = jump == 1
					me.dash_pressed = jump == 3
					var laps := game.progress.laps[track.index]
					for i in TICKS:
						track.move(TICK)
						me.tick(TICK)
						track.touch(TICK)
						if fell[0] > 0 or game.progress.laps[track.index] > laps or golds[track.index] and title == "ALTIN":
							break
					if fell[0] > 0:
						continue
					if game.progress.laps[track.index] > laps or (title == "ALTIN" and golds[track.index]):
						print("%s %s: %.1f sn, durak %d/%d" % [title, track.info.name, clock, _way.size(), _way.size()])
						game.happened.disconnect(catch)
						return true
					var at: int = state.at
					while at < _way.size() and me.position.distance_to(_way[at]) < 30.0:
						at += 1
					if at > far:
						far = at
						stalled = 0.0
						if OS.has_environment("W3_IZ"):
							print("  %d. durak, %.1f sn (gerçek %d ms)" % [far, clock, Time.get_ticks_msec()])
					var target := _way[mini(at, _way.size() - 1)]
					var score := at * 1000.0 - me.position.distance_to(target)
					var key := "%d/%d/%d/%d/%d" % [int(me.position.x / 9.0), int(me.position.y / 9.0), int(me.vel.x / 90.0), int(me.vel.y / 110.0), me._spare]
					if not next.has(key) or next[key].score < score:
						var fresh := _snap(at)
						fresh["score"] = score
						next[key] = fresh
		if next.is_empty():
			break
		var all := next.values()
		all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.score > b.score)
		beam = all.slice(0, WIDTH)
		# Kıpırdayan zemini bekleyenler de yaşasın.
		var waiting := all.slice(WIDTH).filter(func(state: Dictionary) -> bool: return state.me.grounded and state.at >= far - 1)
		beam.append_array(waiting.slice(0, 12))
	var stuck_at := _way[mini(far, _way.size() - 1)]
	print("%s %s: BİTMEDİ. %d/%d durakta kaldı, sıradaki a=%.0f v=%.0f (%.0f sn)" % [title, track.info.name, far, _way.size(), track.along(stuck_at.x), track.over(stuck_at.y), clock])
	game.happened.disconnect(catch)
	return false
