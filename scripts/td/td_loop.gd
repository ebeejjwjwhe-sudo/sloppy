class_name TdLoop
extends RefCounted
## SONSUZ DÖNGÜ: uzatma kablosu üst kattan alt kata bağlanır; sıradaki prompt tepeye çıkmaz, arada dönüp durur.
## Her tur şarjı ve ısıyı artırır. Kabloya tıklayınca fiş çekilir ve biriken şarj tek CEVAP olur; geç kalınırsa SİGORTA atar.
## Isı kulenin canıdır: kablonun ısısı ödünçtür, fiş zamanında çekilirse geri iner; sigorta atarsa kalır.
## "Uzatma Kablosu" kartı açar (etki: dongu).

const REEL := Vector2(604, 280)
const REST := 12.0
const GROW := 0.25
const LAPS := 8
const HOTTEST := 0.9
## Dönen prompt gözle izlensin diye kat başına daha ağır yürür.
const PACE := 1.2
const FUSE_POWER := 2.0
const FUSE_SLEEP := 5.0
const FUSE_REACH := 74.0

var game: TdGame
var on := false
var rest := 0.0
## Kablonun iki ucu. Kat yer değiştirse de uç onunla gider.
var ends: Array[TdFloor] = []
## Fiş elde: tıklanan ilk kat burada bekler.
var held := false
var first: TdFloor
var caught := {}
var _zap := 0.0
var _lent := 0.0


func reset() -> void:
	on = false
	rest = 0.0
	ends.clear()
	held = false
	first = null
	caught = {}
	_lent = 0.0


func laps() -> int:
	return int(caught.lap) if busy() else 0


func busy() -> bool:
	return on and not caught.is_empty() and caught.alive and game.pulses.any(func(pulse: Dictionary) -> bool: return is_same(pulse, caught))


## [alt sıra, üst sıra]; uçlardan biri artık kulede değilse boş.
func span() -> Array[int]:
	if ends.size() < 2 or not is_instance_valid(ends[0]) or not is_instance_valid(ends[1]):
		return []
	var a := game.floors.find(ends[0])
	var b := game.floors.find(ends[1])
	if a < 0 or b < 0 or a == b:
		return []
	return [mini(a, b), maxi(a, b)]


func plug(a: TdFloor, b: TdFloor) -> bool:
	if not game.has_cable() or rest > 0.0 or on or a == b or game.heat >= game.heat_max * HOTTEST:
		return false
	ends = [a, b]
	if span().is_empty():
		ends.clear()
		return false
	on = true
	caught = {}
	_drop_plug()
	game.puff(middle(), "KABLO TAKILDI", Color("6fe6ff"), 1.0)
	game.cue("fis")
	return true


## Fişi çeker: dönen prompt biriktirdiğiyle doğrudan CEVAP olur.
func pull() -> void:
	if not on:
		return
	var pulse := caught if busy() else {}
	_off()
	game.cue("fis")
	if pulse.is_empty() or pulse.lap <= 0:
		return
	pulse.alive = false
	game.run["fis"] = int(game.run.get("fis", 0)) + 1
	game.puff(Vector2(TdGame.CENTER, 110), "FİŞ ÇEKİLDİ: %d TUR" % pulse.lap, RetroUI.ACCENT_GREEN, 1.4)
	game.shake(3.0 + pulse.lap, 0.25)
	game._answer(pulse)


func _off() -> void:
	on = false
	caught = {}
	rest = REST
	game.heat = maxf(0.0, game.heat - _lent)
	_lent = 0.0


## Prompt bir kat ilerleyince çağrılır: kablonun üst ucunu geçtiyse alt uca döner.
func turn(pulse: Dictionary) -> void:
	if not on or pulse.hand or pulse.child:
		return
	var where := span()
	if where.is_empty() or pulse.at <= where[1]:
		return
	if pulse.lap == 0:
		if busy() or pulse.at != where[1] + 1:
			return
		caught = pulse
	pulse.lap += 1
	pulse.charge *= 1.0 + GROW
	var warm: float = game.heat_max * 0.01 * (1 + pulse.lap)
	game.heat += warm
	_lent += warm
	pulse.at = where[0]
	_zap = 1.0
	if pulse.lap >= LAPS or game.heat >= game.heat_max * HOTTEST:
		game.heat = minf(game.heat, game.heat_max * HOTTEST)
		_blow(pulse)
		return
	game.cue("dongu")


func _blow(pulse: Dictionary) -> void:
	_lent = 0.0
	pulse.alive = false
	for floor_ in ends:
		floor_.sulk(FUSE_SLEEP, "SİGORTA ATTI")
	ends.clear()
	_off()
	for foe: TdEnemy in game.enemies.duplicate():
		if foe.alive and absf(foe.position.x - TdGame.CENTER) < FUSE_REACH:
			game.hit(foe, pulse.charge * FUSE_POWER, "sigorta")
	game.puff(Vector2(TdGame.CENTER, 120), "SİGORTA ATTI!", RetroUI.ACCENT_RED, 1.6)
	game.wave_ring(Vector2(TdGame.CENTER, TdGame.GROUND - 40), FUSE_REACH, Color("ffe66d"))
	game.shake(9.0, 0.4)
	game.cue("sigorta")


func tick(delta: float) -> void:
	rest = maxf(0.0, rest - delta)
	_zap = maxf(0.0, _zap - delta * 4.0)
	if not on:
		return
	# Katı yıkılan ya da prompt'u sönen kablo boşa düşer.
	if span().is_empty():
		ends.clear()
		_off()
	elif not caught.is_empty() and not busy():
		_off()


## Ekransız robot: kuleyi baştan sona bağlar, beş turda ya da ısınınca çeker.
func robot() -> void:
	if not game.has_cable():
		return
	if on:
		if laps() >= 5 or (laps() > 0 and game.heat > game.heat_max * 0.6):
			pull()
	elif rest <= 0.0 and game.floors.size() >= 3 and not game.enemies.is_empty() and game.heat < game.heat_max * 0.35:
		plug(game.floors[0], game.floors[-1])


# ---------------------------------------------------------------- girdi

## true: tıklama kabloya gitti.
func click(point: Vector2) -> bool:
	if not game.has_cable() or not game.hand.is_empty():
		return false
	if held:
		var at := game.floor_at(point)
		if at < 0:
			_drop_plug()
			return true
		if first == null or not is_instance_valid(first) or first not in game.floors:
			first = game.floors[at]
			game.cue("grab")
		elif not plug(first, game.floors[at]):
			_drop_plug()
		return true
	if ends.size() == 2 and _on_cable(point):
		if on:
			pull()
		else:
			_replug()
		return true
	if point.distance_to(REEL) > 19.0:
		return false
	if on:
		pull()
	elif rest > 0.0 or game.heat >= game.heat_max * HOTTEST:
		game.puff(REEL + Vector2(-20, -24), "%d sn" % ceili(rest) if rest > 0.0 else "ÇOK SICAK", RetroUI.ACCENT_RED)
	elif game.floors.size() < 2:
		game.puff(REEL + Vector2(-40, -24), "İKİ KAT LAZIM", RetroUI.ACCENT_RED)
	else:
		held = true
		first = null
		game.cue("grab")
	return true


func _replug() -> void:
	if rest <= 0.0:
		plug(ends[0], ends[1])


func cancel() -> bool:
	var was := held
	_drop_plug()
	return was


func _drop_plug() -> void:
	held = false
	first = null


func _on_cable(point: Vector2) -> bool:
	for spot in path():
		if spot.distance_to(point) < 12.0:
			return true
	return false


# ---------------------------------------------------------------- çizim

func _socket(floor_: TdFloor) -> Vector2:
	return game._leaning(Vector2(TdGame.CENTER - 20.0, TdGame.GROUND - floor_.lift - floor_.tall * 0.4))


func _bow(from: Vector2, to: Vector2, bulge: float) -> PackedVector2Array:
	var line := PackedVector2Array()
	for i in 17:
		line.append(from.bezier_interpolate(from + Vector2(bulge, 0), to + Vector2(bulge, 0), to, i / 16.0))
	return line


func path() -> PackedVector2Array:
	var where := span()
	if where.is_empty():
		return PackedVector2Array()
	return _bow(_socket(game.floors[where[1]]), _socket(game.floors[where[0]]), -74.0)


func middle() -> Vector2:
	var line := path()
	return line[8] if not line.is_empty() else Vector2(TdGame.CENTER - 60, 200)


func draw(canvas: Node2D, clock: float) -> void:
	if not game.has_cable() or game.topple >= 0.0:
		return
	var ready := rest <= 0.0
	# Makara: kablo buradan alınır.
	canvas.draw_circle(REEL, 17.0, RetroUI.INK_BLACK)
	canvas.draw_circle(REEL, 15.0, Color("d8542f") if ready else Color("6c5f66"))
	canvas.draw_arc(REEL, 9.5, 0, TAU, 24, Color("ffe9c8") if not held else Color("5a4a50"), 5.0)
	canvas.draw_circle(REEL, 4.0, RetroUI.INK_BLACK)
	if not ready:
		canvas.draw_arc(REEL, 15.0, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - rest / REST), 24, RetroUI.ACCENT_AMBER, 3.0)
	_write(canvas, REEL + Vector2(-50, -21), "ÇEK" if on else ("KABLO" if ready else str(ceili(rest))), 9, Color.WHITE)
	if held:
		var from := REEL if first == null or not is_instance_valid(first) else _socket(first)
		_cord(canvas, _bow(from, game.aim_point, -40.0), Color("ff9a3c"))
		_plug(canvas, game.aim_point)
		_write(canvas, Vector2(120, 306), "Kablonun bir ucunu bir kata, öbürünü başka kata tak." if first == null else "Şimdi öbür kat. Prompt ikisi arasında dönecek.", 10, Color.WHITE, 400)
		return
	var line := path()
	if line.is_empty():
		return
	var turns := laps()
	var tint := Color("6fe6ff").lerp(RetroUI.ACCENT_RED, float(turns) / LAPS) if on else Color("6c6480")
	_cord(canvas, line, tint)
	for end: Vector2 in [line[0], line[-1]]:
		_plug(canvas, end)
	if not on:
		if ready:
			_write(canvas, middle() + Vector2(-70, 4), "TAK", 10, RetroUI.ACCENT_GREEN)
		return
	for i in 2 + turns:
		var spot := line[int(fposmod(clock * (14.0 + turns * 3.0) + i * 16.0 / (2 + turns), 16.0))]
		canvas.draw_circle(spot, 3.0 + _zap * 2.0, Color.WHITE)
	if turns > 0:
		_write(canvas, middle() + Vector2(-84, -4), "%d/%d" % [turns, LAPS], 14, tint)
		if fmod(clock, 0.4) < 0.26:
			_write(canvas, middle() + Vector2(-84, 11), "FİŞİ ÇEK!", 10, Color.WHITE)


func _cord(canvas: Node2D, line: PackedVector2Array, tint: Color) -> void:
	canvas.draw_polyline(line, RetroUI.INK_BLACK, 7.0)
	canvas.draw_polyline(line, tint, 4.0)


func _plug(canvas: Node2D, at: Vector2) -> void:
	canvas.draw_rect(Rect2(at - Vector2(7, 6), Vector2(14, 12)), RetroUI.INK_BLACK)
	canvas.draw_rect(Rect2(at - Vector2(5, 4), Vector2(10, 8)), Color("ffe9c8"))
	for side: float in [-1.0, 1.0]:
		canvas.draw_rect(Rect2(at + Vector2(6, side * 2.5 - 1.0), Vector2(5, 2)), Color("b9bcc9"))


func _write(canvas: Node2D, at: Vector2, text: String, size: int, tint: Color, width := 100.0) -> void:
	canvas.draw_string_outline(RetroUI.TITLE_FONT, at, text, HORIZONTAL_ALIGNMENT_CENTER, width, size, 5, RetroUI.INK_BLACK)
	canvas.draw_string(RetroUI.TITLE_FONT, at, text, HORIZONTAL_ALIGNMENT_CENTER, width, size, tint)
