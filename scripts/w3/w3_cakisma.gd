class_name W3Cakisma
extends W3Room
## Çakışma Arenası: antivirüsle hızlandırıcı birbirini görünce kapışır. Kazanan kaybedenin ganimetini yutar, irileşir.
## Hemen kesersen az, dövüşün bitmesini beklersen çok alırsın. Ama şampiyon sana da vurur.
## Tezgâhlar: 0 sistem kafesi (içindeki kavga iki kat ganimet), 1 mavi ekran düdüğü (kavganın üstüne dalış ikisini de atar), 2 hata günlüğü (gelir; dolunca kaybeden de öder).

const LEDGES := [[214.0, 64.0, 60.0], [326.0, 88.0, 116.0], [438.0, 62.0, 64.0]]
const TEAMS := ["antivirus", "hizlandirici"]

var _turn := 0


func ledges() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for shelf: Array in LEDGES:
		result.append(Rect2(data.inward(shelf[0]) - shelf[1] * 0.5, data.floor_y() - shelf[2], shelf[1], 6.0))
	return result


func _spawn(_delta: float) -> void:
	if _spawn_left > 0.0 or count(TEAMS) >= 6:
		return
	_spawn_left = 1.3
	_turn = 1 - _turn
	if count([TEAMS[_turn]]) >= 4:
		_turn = 1 - _turn
	add_prey(TEAMS[_turn], Vector2(rand_x(190.0), data.floor_y()))


func coin_voice() -> String:
	return data.id


func cage() -> float:
	var level := game.progress.board_level("cakisma", 0)
	return 34.0 + 16.0 * level if level > 0 else 0.0


func caged(at: Vector2) -> bool:
	return absf(at.x - data.inward(326.0)) < cage()


## Kavga bitti: kazanan ganimeti yutar. KAVGA yapıştırılmışsa takım yoktur, şampiyon şampiyonu da yutar: prim küçüktür, tavan vardır.
func settle(winner: W3Dovus, loser: W3Dovus) -> void:
	var inside := caged(winner.position)
	if winner.wins < W3Dovus.MOST_WINS:
		var before := winner.worth
		winner.worth += loser.raw() * (2.0 if inside else 1.0)
		if has_rule("kavga"):
			winner.worth = minf(winner.worth, maxf(before, W3Kavga.ARENA_CAP))
	winner.wins += 1
	if has_rule("kavga"):
		W3Kavga.reward(winner)
	winner.hp = winner.max_hp
	if game.progress.board_level("cakisma", 2) >= int(data.board_row(2)[4]):
		pay(loser.center(), loser.value() * 0.5)
	game.fx.burst(loser.center(), loser.look.spill, 12, 130.0)
	if has_player():
		game.fx.word(winner.center() - Vector2(0, 30), "NAKAVT x%d" % winner.wins, RetroUI.ACCENT_AMBER if inside else RetroUI.STICKER, 10)
		game.audio.play("nakavt", 1.0 + 0.04 * winner.wins, 200)
		if inside:
			game.audio.play("kafes")
	lose(loser)


func tick(delta: float) -> void:
	super(delta)
	var level := game.progress.board_level("cakisma", 1)
	if level > 0 and has_player() and game.player._diving:
		_whistle(40.0 + 14.0 * level)
	if not game.quiet:
		queue_redraw()


# Dalış kavganın üstüne indi: iki taraf da diskalifiye.
func _whistle(reach: float) -> void:
	for item: W3Prey in prey.duplicate():
		if not item is W3Dovus or item.gone:
			continue
		var one := item as W3Dovus
		var two := one.foe() as W3Dovus
		if two == null or one.position.distance_to(game.player.position) > reach:
			continue
		game.fx.ring(one.center(), RetroUI.SHIELD_BLUE, reach, 0.35)
		game.fx.word(one.center() - Vector2(0, 40), "DİSKALİFİYE!", RetroUI.SHIELD_BLUE, 13)
		game.audio.play("duduk", 1.0, 200)
		for side: W3Dovus in [one, two]:
			side.worth *= 1.5
			side.die(Vector2.UP)


# Elektrikli kafes.
func _draw() -> void:
	var half := cage()
	if half <= 0.0:
		return
	var foot := Vector2(data.inward(326.0), data.floor_y())
	for way: int in [-1, 1]:
		var x := foot.x + way * half
		draw_rect(Rect2(x - 4, foot.y - 62, 8, 62), RetroUI.INK_BLACK)
		draw_rect(Rect2(x - 3, foot.y - 61, 6, 61), RetroUI.PENCIL)
		draw_circle(Vector2(x, foot.y - 64), 6.0, RetroUI.INK_BLACK)
		draw_circle(Vector2(x, foot.y - 64), 4.5, RetroUI.SHIELD_BLUE)
	for row in 3:
		var y := foot.y - 16.0 - row * 18.0
		var line := PackedVector2Array()
		for i in 13:
			line.append(Vector2(foot.x + lerpf(-half, half, i / 12.0), y + (randf_range(-2.0, 2.0) if i % 12 != 0 else 0.0)))
		draw_polyline(line, Color(RetroUI.SHIELD_BLUE, 0.55), 1.5)
