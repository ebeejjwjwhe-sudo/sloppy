class_name W3Room
extends Node2D
## Bir klasör odası: avlar, YUVARLA topu, TEKRAR hayaletleri, duvardaki kural dosyası, yavrular.
## Odanın öbür ucundaki kapıdan parkura çıkılır; tezgâhlar parkurun başındadır (W3Track, çizimi W3Stand).
## Neyin nasıl çıktığı alt sınıflardadır (_spawn). Görünüş W3Stage'dedir.

## Tezgâhlar odanın uzak duvarından sonra dizilir.
const PADS := 6
const PAD_FIRST := 42.0
const PAD_STEP := 60.0
const PAD_WIDE := 34.0
## Bu kadar yaklaşınca bilgi kartı açılır.
const PAD_NEAR := 29.0
const FILE_AT := 44.0
const SLOT_AT := 104.0
const WALL_Y := 66.0
const HUNT_FROM := 156.0
## Tezgâhta durunca düğme yavaşça iner, dibe değince alır; durdukça hızlanır. Üstüne zıplayan hemen alır.
const PAD_WAIT := 0.55
const PAD_STOMP := 150.0
const PAD_FASTEST := 0.07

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
## Üstünde durulan ve yanında durulan tezgâh (-1 yok); düğmenin inişi 0-1.
var pad := -1
var near_pad := -1
var pad_push := 0.0
var pad_flash := -1.0
var last_pad := -1
var _pad_left := 0.0
var _pad_pace := PAD_WAIT
var _spawn_left := 0.0
var _refused := 0.0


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


func pad_x(at: int) -> float:
	return data.inward(data.area.size.x + 8.0 + PAD_FIRST + at * PAD_STEP)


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
	match kind:
		"koyun", "pembe", "altin", "inek":
			return W3Koyun.new()
		"tebrik", "yalniz", "virus":
			return W3Pencere.new()
		"mp3", "film", "korsan":
			return W3Balik.new()
		"yarasa":
			return W3Yarasa.new()
		"cikti":
			return W3Cikti.new()
		"cubuk":
			return W3Cubuk.new()
		"portre":
			return W3Portre.new()
		"alti_parmak", "altin_kedi":
			return W3El.new()
		"taslak":
			return W3Taslak.new()
		"silgi":
			return W3Silgi.new()
		"kova":
			return W3Kova.new()
		"paket", "beta_paket":
			return W3Paket.new()
		"antivirus", "hizlandirici":
			return W3Dovus.new()
	return W3Prey.new()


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


# ---------------------------------------------------------------- pano

## Oyuncu parkurdayken W3Game çağırır.
func tick_pads(delta: float) -> void:
	_refused = maxf(0.0, _refused - delta)
	pad_flash -= delta
	var me := game.player
	var level := absf(me.position.y - data.floor_y()) < 40.0
	near_pad = -1
	for i in PADS:
		if level and absf(me.position.x - pad_x(i)) < PAD_NEAR and game.progress.pad_shown(data, i):
			near_pad = i
	var spot := near_pad if near_pad >= 0 and me.grounded and absf(me.position.x - pad_x(near_pad)) < PAD_WIDE * 0.5 else -1
	if spot != pad:
		pad = spot
		_pad_left = PAD_WAIT
		_pad_pace = PAD_WAIT
	# Koşup geçerken alışveriş yapılmaz.
	if pad < 0:
		pad_push = 0.0
		return
	if me.landed > PAD_STOMP:
		_pad_left = 0.0
	elif absf(me.vel.x) > 60.0:
		_pad_left = _pad_pace
		pad_push = 0.0
		return
	_pad_left -= delta
	pad_push = clampf(1.0 - _pad_left / _pad_pace, 0.0, 1.0)
	if _pad_left > 0.0:
		return
	if game.progress.buy_pad(data, pad):
		_pad_pace = maxf(PAD_FASTEST, _pad_pace * 0.82)
		_pad_left = _pad_pace
		pad_flash = 0.18
		last_pad = pad
		game.bought(self, pad)
	else:
		_pad_left = _pad_pace
		if _refused <= 0.0 and game.progress.pad_cost(data, pad) < INF:
			_refused = 1.4
			game.audio.play("ret", 1.0, 900)


## Oyuncu tezgâhlardan çıktı.
func leave_pads() -> void:
	pad = -1
	near_pad = -1
	pad_push = 0.0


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