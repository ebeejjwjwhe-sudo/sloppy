class_name W3Room
extends Node2D
## Bir klasör odası, yani katın girişi: duvardaki kural dosyası, boş yuva, TEZGÂH ve katın oyununu açan MAKİNE.
## Katın kendi oyunu W3Kat'tadır. Av, top ve hayalet yalnız Boss arenasında (W3Arena) kullanılır. Görünüş W3Stage'dedir.

const FILE_AT := 44.0
const SLOT_AT := 104.0
const SHOP_AT := 196.0
const PLAY_AT := 320.0
## Derin Boss'un kapısı (yalnız W3Progress.DEEP'teki odalarda, fiş yolu açınca).
const DEEP_AT := 430.0
const WALL_Y := 66.0
const HUNT_FROM := 156.0

var game: W3Game
var index := 0
var data: W3RoomData
var prey: Array[W3Prey] = []
var ball: W3Ball
var haunts: Array[Dictionary] = []
var dogs: Array[W3Pup] = []
var rules: Array[String] = []
## KAVGA: sıradaki kavgaya kalan süre.
var fight_wait := 0.0
## KAVGA: ikizini bekleyen av ve ikizden sonraya ertelenen doğum süresi.
var twin: W3Prey
var twin_wait := 0.0
var _spawn_left := 0.0


func setup(to_game: W3Game, at: int, info: W3RoomData) -> void:
	game = to_game
	index = at
	data = info
	name = "Oda_" + info.id
	refresh_rules()
	_furnish()


## Alt sınıf saksı, tünek gibi yerlerini kurar.
func _furnish() -> void:
	pass


func _spawn(_delta: float) -> void:
	pass


## Tek yönlü çıkıntılar.
func ledges() -> Array[Rect2]:
	return []


func refresh_rules() -> void:
	_swap_rules(game.progress.room_rules(data.id))


# Sökülen kural arkasını toplar ("removed").
func _swap_rules(to: Array[String]) -> void:
	var gone: Array[String] = []
	for id in rules:
		if id not in to:
			gone.append(id)
	rules = to
	game.rules.fire(gone, "removed", self, null)


func has_rule(id: String) -> bool:
	return id in rules


func is_open() -> bool:
	return index < game.progress.opened


func has_player() -> bool:
	return game.here == self


func base_hp() -> float:
	return data.hp


## Avların gezdiği x aralığı.
func span() -> Vector2:
	return Vector2(data.area.position.x + 6.0, data.area.end.x - 6.0)


func rand_x(from := HUNT_FROM) -> float:
	return data.inward(randf_range(from, data.area.size.x - 24.0))


func fire(event: String, first: Variant, second: Variant) -> void:
	game.rules.fire(rules, event, first, second)


# ---------------------------------------------------------------- adım

func tick(delta: float) -> void:
	_spawn_left -= delta
	var before := prey.size()
	_spawn(delta)
	if has_rule("kavga"):
		W3Kavga.pair_up(self, before)
	fire("tick", self, delta)
	for item: W3Prey in prey.duplicate():
		if not item.gone:
			item.tick(delta)
	if ball != null:
		ball.tick(delta)
	for i in range(haunts.size() - 1, -1, -1):
		haunts[i].left -= delta
		if haunts[i].left <= 0.0:
			var ghost: Dictionary = haunts[i]
			haunts.remove_at(i)
			_replay(ghost)
	if not game.quiet:
		_tick_dogs(delta)


func add_prey(kind: String, at: Vector2) -> W3Prey:
	var item := _make(kind)
	item.setup(game, self, kind, at)
	add_child(item)
	prey.append(item)
	fire("spawned", item, null)
	return item


func _make(kind: String) -> W3Prey:
	return W3Cubuk.new() if kind == "cubuk" else W3Prey.new()


func count(kinds: Array) -> int:
	var total := 0
	for item in prey:
		if item.kind in kinds:
			total += 1
	return total


## Ödülsüz gider: kaçtı, patladı, indi.
func lose(item: W3Prey) -> void:
	item.gone = true
	_remove(item)


## KAVGA'da biri yere serildi (arena Boss'u yaralar).
func knocked(_loser: W3Prey) -> void:
	pass


func _remove(item: W3Prey) -> void:
	prey.erase(item)
	item.queue_free()


## Av öldü: ödül, kurallar, gösteri.
func caught(item: W3Prey, way: Vector2) -> void:
	var value := item.value()
	game.progress.kills += 1
	pay(item.center(), value, item.worth >= 4.0)
	fire("died", item, value)
	var spill: Color = item.look.spill
	game.fx.burst(item.center(), spill, 10 + int(item.extent().x * 0.25), 150.0, way * 90.0)
	game.fx.split(item.body, way.angle() if way != Vector2.UP else randf() * TAU, spill)
	game.audio.play("ol", clampf(1.25 - item.extent().x * 0.006, 0.7, 1.3), 40)
	if has_player():
		game.killed(item)
	_remove(item)


## Ödülü yazar, parayı saçar.
## Ödül paralarının sesi (W3Audio.coin). Boşsa ortak ses.
func coin_voice() -> String:
	return ""


func pay(at: Vector2, value: float, big := false) -> void:
	var amount := game.earn(index, value)
	if game.quiet or not has_player():
		return
	game.fx.word(at - Vector2(0, 12), "+" + W3Progress.short(maxf(amount, 0.0)) if amount >= 1.0 else "+%.1f" % amount, data.coin_tint, 13 if big else 10)
	game.fx.pay(at, data.coin_sheet, clampi(int(1 + value), 1, 9), coin_voice())


## Ölmeden sızan pay (inek sütü).
func tip(item: W3Prey, value: float) -> void:
	pay(item.center(), value * item.own_value() / maxf(1.0, item.worth))


# ---------------------------------------------------------------- kuralların odadaki eli

func feed_ball(at: Vector2, value: float, sheet: String) -> void:
	if ball == null:
		ball = W3Ball.new()
		ball.game = game
		ball.room = self
		ball.position = at
		ball.vel = Vector2([-90.0, 90.0].pick_random(), -110.0)
		add_child(ball)
	ball.feed(value, sheet)


func drop_ball(item: W3Ball) -> void:
	if ball == item:
		ball = null
	item.queue_free()


func haunt(item: W3Prey, value: float) -> void:
	if haunts.size() < 24:
		haunts.append({"left": W3Rules.GHOST_WAIT, "at": item.center(), "sheet": item.look.sheet, "frame": item.body.frame, "scale": item.body.scale, "value": value, "angle": game.player.swing_angle})


# Hayalet aynı yerde, aynı kesişle bir daha ölür; kesiş yanındakileri de yaralar.
func _replay(ghost: Dictionary) -> void:
	pay(ghost.at, ghost.value)
	game.fx.slash(ghost.at, ghost.angle, 30.0, 1.0, W3Rules.tint("tekrar"), 0.22)
	game.fx.burst(ghost.at, W3Rules.tint("tekrar"), 9, 110.0, Vector2(0, -40), 40.0)
	if has_player():
		game.audio.play("hayalet", randf_range(0.95, 1.1), 60)
	for item: W3Prey in prey.duplicate():
		if not item.gone and item.center().distance_to(ghost.at) < 40.0:
			item.hurt(game.blade(self) * 0.5 * game.progress.rule_power(), Vector2.from_angle(ghost.angle), 0.5)


# ---------------------------------------------------------------- yavrular

func _tick_dogs(delta: float) -> void:
	var want := mini(3, game.progress.dogs(index))
	while dogs.size() < want:
		var dog := W3Pup.new()
		dog.setup(game, self, data.inward(150.0 + 60.0 * dogs.size()))
		add_child(dog)
		dogs.append(dog)
	for dog in dogs:
		dog.tick(delta)