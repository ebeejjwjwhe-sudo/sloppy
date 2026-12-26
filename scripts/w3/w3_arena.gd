class_name W3Arena
extends W3Room
## En alttaki kurulum odası. Simgeyi kesince Boss açılır. Yuvasına yapıştırılan kural dövüşte işler (bellek harcamaz).
## Zaferden sonra sağdaki "devamı" kapısı açılır.

const BASE_HEARTS := 6
const LEDGES := [-205.0, 0.0, 205.0]
const ICON := Vector2(-96, 0)
const DOOR_X := 292.0

var rule := ""
var hearts := 0
var most_hearts := 0
## Dövüş bitince geçen süre (zafer sahnesi).
var after := -1.0
var _knock := 0
## Bu oturumda varılan en ileri sayfa: yenilen bir sayfa geriden devam eder.
var reached := 0
## Son Yedek kartı bu dövüşte kullanıldı mı?
var _restored := false
var _ball_wait := 0.0
var _door_told := false


static func info() -> W3RoomData:
	var data := W3RoomData.new()
	data.id = "kurulum"
	data.title = "ÜCRETSİZ_FULL_KURULUM.EXE"
	data.path = "C:\\İndirilenler\\kurulum"
	data.coin = "DİŞ"
	data.coin_sheet = "dis"
	data.coin_tint = Color("8fdcff")
	data.area = Rect2(-330, 950, 660, 230)
	data.worth = 1.0
	data.hp = 1.0
	data.ambient = Color("5a4a86")
	data.light = Color("8f9cff")
	data.music = "run_2"
	return data


func is_open() -> bool:
	return game.progress.hatch_open


func inward(distance: float) -> float:
	return data.area.position.x + distance


func base_hp() -> float:
	return game.progress.damage() * 2.6


func refresh_rules() -> void:
	var now: Array[String] = []
	if not rule.is_empty():
		now.append(rule)
	_swap_rules(now)


func ledges() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for x: float in LEDGES:
		result.append(Rect2(x - 38.0, data.floor_y() - (56.0 if x != 0.0 else 84.0), 76.0, 6.0))
	return result


func set_rule(to: String) -> void:
	rule = to
	refresh_rules()


func icon_box() -> Rect2:
	return Rect2(ICON.x - 22.0, data.floor_y() - 52.0, 44.0, 52.0)


## Simgeye çift tıklanır: iki kesiş.
func poke() -> void:
	if game.boss != null or after >= 0.0:
		return
	_knock += 1
	game.fx.burst(icon_box().get_center(), Color("8f9cff"), 14, 150.0)
	game.jolt(2.0, 0.15)
	game.audio.play("et_0")
	if _knock >= 2:
		start()


func start() -> void:
	_knock = 0
	_restored = false
	after = -1.0
	hearts = BASE_HEARTS + int(game.progress.total("can"))
	most_hearts = hearts
	for item: W3Prey in prey.duplicate():
		lose(item)
	var foe := W3Boss.new()
	foe.setup(game, Vector2(60, data.floor_y()), clampi(reached - 1, 0, 2))
	add_child(foe)
	game.boss = foe
	game.rebuild()
	game._music()
	game.tell(&"boss", {"again": game.progress.boss_wins > 0})


func tick(delta: float) -> void:
	_ball_wait -= delta
	if game.boss != null:
		game.boss.tick(delta)
		if game.boss != null and not rules.is_empty():
			game.rules.fire(rules, "boss", game.boss, delta)
	if after >= 0.0:
		after += delta
		if after > 3.0:
			after = -1.0
	if has_player():
		super(delta)
		if game.progress.boss_wins > 0 and game.boss == null and absf(game.player.position.x - DOOR_X) < 22.0 and game.player.grounded:
			if not _door_told:
				_door_told = true
				game.tell(&"next_door")
		else:
			_door_told = false


# Arenada pano ve yavru yoktur.
func _tick_dogs(_delta: float) -> void:
	pass


## Kurulum yavrusu ölünce Boss da acır; şişmişi yanında patlar.
func caught(item: W3Prey, way: Vector2) -> void:
	fire("died", item, 0.6 + item.grow)
	game.fx.burst(item.center(), item.look.spill, 14, 170.0, way * 90.0)
	game.fx.split(item.body, way.angle(), item.look.spill)
	game.audio.play("ol", 1.3, 40)
	game.killed(item)
	if game.boss != null:
		var share := 1.2 + (5.0 * item.grow * game.progress.rule_power() if item.grow > 0.0 else 0.0)
		if item.grow > 0.4:
			game.fx.ring(item.center(), W3Rules.tint("buyume"), 90.0, 0.4)
			game.audio.play("patla", 1.2)
		game.fx.spores(item.center(), game.boss.center(), item.look.spill)
		game.boss.hurt(game.progress.damage() * share, Vector2.UP)
	_remove(item)


## KAVGA: kopyalar birbirini döver, yere serilenin payı yine Boss'tan çıkar.
func knocked(loser: W3Prey) -> void:
	if game.boss != null:
		game.fx.spores(loser.center(), game.boss.center(), loser.look.spill)
		game.boss.hurt(game.progress.damage() * 1.2, Vector2.UP)


func pay(_at: Vector2, _value: float, _big := false) -> void:
	pass


## YUVARLA: arenada hep vurulacak bir top bulunur.
func keep_ball() -> void:
	if ball != null or _ball_wait > 0.0:
		return
	_ball_wait = 5.0
	for i in 4:
		feed_ball(Vector2(-game.boss.position.x * 0.4, data.area.position.y + 40.0), 0.0, "cubuk")


## Hayalet arenada para vermez, Boss'u yaralar.
func _replay(ghost: Dictionary) -> void:
	super(ghost)
	if game.boss != null:
		game.boss.hurt(game.progress.damage() * 1.0, Vector2.UP)


func _clear() -> void:
	for item: W3Prey in prey.duplicate():
		lose(item)
	haunts.clear()
	if ball != null:
		drop_ball(ball)


## Sayfa yırtılınca bir can geri gelir.
func heal() -> void:
	if hearts < most_hearts:
		hearts += 1
		game.fx.word(game.player.center() - Vector2(0, 30), "+1 YEDEK", RetroUI.ACCENT_GREEN, 12, 1.2)
		game.audio.play("al", 1.2)
	game.changed.emit()


func hit_player() -> void:
	hearts -= 1
	if hearts <= 0 and not _restored and game.progress.has("son_yedek"):
		_restored = true
		hearts = 1
		game.player.safe = 2.0
		game.baki.rewind_show(game.player.center(), "GERİ YÜKLENDİ")
		game.tell(&"restored")
	game.changed.emit()
	if hearts <= 0:
		_lose.call_deferred()


# Kaybeden kapağın üstünde ayılır; hiçbir şey eksilmez.
func _lose() -> void:
	if game.boss == null:
		return
	var left := game.boss.hp / game.boss.max_hp
	game.boss.queue_free()
	game.boss = null
	_clear()
	game.player.position = Vector2(0, W3Progress.HATCH_Y - 60.0)
	game.player.vel = Vector2.ZERO
	game.player.stun = 0.0
	game.player.climbing = true
	game.rebuild()
	game._music()
	game.audio.play("ofke", 0.7)
	game.tell(&"lost", {"left": left})
	game.changed.emit()


func win() -> void:
	var first := game.progress.boss_wins == 0
	game.boss = null
	reached = 0
	_clear()
	after = 0.0
	game.progress.boss_wins += 1
	game.earn(3, 120.0 if first else 60.0)
	game.rebuild()
	game._music()
	game.tell(&"won", {"first": first})
	game.progress.save()
	game.changed.emit()