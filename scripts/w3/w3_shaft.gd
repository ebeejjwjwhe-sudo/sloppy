class_name W3Shaft
extends Node2D
## Merdiven boşluğu: basamak satın alma, kapılar, Boss kapağı. Ödeme hep "üstünde dur" ile yapılır.
## Kuyu ikidir: masaüstünden Boss kapağına, Boss yenilince arenanın altından Resimlerim'e.

const HALF := 44.0
const WALL := 8.0
const DOOR := 46.0
const STEP_WAIT := 0.42
const STEP_FASTEST := 0.1

var game: W3Game
## İskelenin şu anki yüksekliği (satın alınana doğru süzülür).
var depth := 0.0
var paying := false
## Açılan kapının gösterisi: oda sırası -> geçen süre
var opening: Dictionary[int, float] = {}
var _hold := 0.0
var _pace := STEP_WAIT
var _tell := 0.0
var _clock := 0.0
var _lamp: PointLight2D
var _swing := 0.0
## Arena zemininin deliği: pencere çerçevesinin üstüne çizilir.
var _pit := Node2D.new()


func setup(to_game: W3Game) -> void:
	game = to_game
	depth = target()
	z_index = 4
	if not game.quiet:
		_lamp = W3Art.lamp(Color("ffcf7a"), 120.0, 0.9)
		add_child(_lamp)
		_pit.z_as_relative = false
		_pit.z_index = 10
		_pit.draw.connect(_draw_pit)
		add_child(_pit)


func target() -> float:
	return W3Progress.depth_at(game.progress.steps, game.progress.below_open())


## İskele kapak açılınca kalkar, ikinci kuyuda yeniden kurulur.
func has_deck() -> bool:
	return not game.progress.hatch_open or game.progress.below_open()


## Oyuncu iskelede mi?
func aboard() -> bool:
	return game.player.grounded and absf(game.player.position.y - depth) < 2.0 and absf(game.player.position.x) < 34.0 and has_deck()


## Sıradaki kapının odası (yoksa null).
func next_door() -> W3Room:
	var at := game.progress.opened
	if at >= game.rooms.size() or (at >= W3Progress.HATCH_ROOMS and not game.progress.below_open()):
		return null
	return game.rooms[at]


func at_door(room: W3Room) -> bool:
	return game.player.grounded and absf(game.player.position.y - room.data.floor_y()) < 2.0 and int(signf(game.player.position.x)) == room.data.side() and absf(game.player.position.x) > 22.0 and absf(game.player.position.x) < HALF + 2.0


func at_hatch() -> bool:
	return aboard() and game.progress.hatch_next() and game.progress.at_hatch_depth()


func tick(delta: float) -> void:
	_clock += delta
	_tell -= delta
	_swing = lerpf(_swing, 0.0, minf(1.0, delta * 3.0))
	var goal := target()
	if goal > W3Progress.HATCH_Y and depth <= W3Progress.HATCH_Y:
		# Boss yenildi: iskele arenanın altındaki kuyuya kurulur, kimseyi taşımaz.
		depth = goal
		game.rebuild()
	elif depth < goal:
		var before := depth
		depth = minf(goal, depth + 170.0 * delta)
		# Üstündeki de birlikte iner.
		if game.player.grounded and absf(game.player.position.y - before) < 2.0 and absf(game.player.position.x) < HALF:
			game.player.position.y = depth
		game.rebuild()
	paying = false
	_tick_steps(delta)
	_tick_door(delta)
	for at: int in opening.keys():
		opening[at] += delta
		if opening[at] > 1.2:
			opening.erase(at)
	if _lamp != null:
		_lamp.position = Vector2(22, depth - 26)
		_lamp.energy = 0.85 + 0.08 * sin(_clock * 7.0) + 0.04 * sin(_clock * 17.0)
		_lamp.visible = has_deck()
		_pit.visible = game.pit_open()
		_pit.queue_redraw()
		queue_redraw()


func _tick_steps(delta: float) -> void:
	if not aboard() or not game.progress.can_dig() or absf(game.player.vel.x) > 60.0:
		_hold = 0.0
		_pace = STEP_WAIT
		return
	_hold += delta
	if _hold < _pace:
		return
	_hold = 0.0
	if game.progress.buy_step():
		_pace = maxf(STEP_FASTEST, _pace * 0.86)
		_swing = 1.0
		game.stepped()
	elif _tell <= 0.0:
		_tell = 2.0
		game.audio.play("ret", 1.0, 900)


func _tick_door(delta: float) -> void:
	var room := next_door()
	var on_it := false
	if room != null:
		on_it = depth >= room.data.floor_y() - 0.5 and at_door(room)
	else:
		on_it = at_hatch()
	if not on_it or game.progress.wallet[game.progress.door_coin()] <= 0.0:
		return
	var cost := game.progress.door_cost()
	paying = true
	if fmod(_clock, 0.07) < delta:
		game.audio.play("para", 0.9 + 0.8 * game.progress.door_paid / cost, 50)
		var lean := 60.0 * room.data.side() if room != null else 0.0
		game.fx.burst(game.player.center(), game.rooms[game.progress.door_coin()].data.coin_tint, 1, 60.0, Vector2(lean, -20.0))
	if game.progress.pay_door(cost * delta * 0.9):
		if room != null:
			opening[room.index] = 0.0
		game.opened_door(room)


# ---------------------------------------------------------------- çizim

func _draw() -> void:
	var bottom := game.ladder_bottom()
	var rail := W3Art.texture("merdiven")
	if rail != null:
		var tile := rail.get_size() * W3Art.PX
		var y := maxf(0.0, floorf(game.view.position.y / tile.y) * tile.y)
		while y < minf(bottom, game.view.end.y + tile.y):
			var tall := minf(tile.y, bottom - y)
			draw_texture_rect_region(rail, Rect2(-tile.x * 0.5, y, tile.x, tall), Rect2(0, 0, rail.get_width(), tall / W3Art.PX))
			y += tile.y
	else:
		for x: float in [-9.0, 7.0]:
			draw_rect(Rect2(x, 0, 2, bottom), Color("a8743c"))
		for i in int(bottom / 10.0):
			draw_rect(Rect2(-9, i * 10 + 4, 18, 2), Color("c98a4e"))
	for room: W3Room in game.rooms + ([game.atelier] as Array[W3Room]):
		_draw_landing(room)
	if has_deck():
		_draw_scaffold()


# Boss gidince zeminin ortası düşer, merdiven aşağıda sürer.
func _draw_pit() -> void:
	var top := game.arena.data.floor_y()
	var hole := Rect2(-HALF, top, HALF * 2.0, 24)
	_pit.draw_rect(hole.grow_individual(3, 0, 3, 0), RetroUI.INK_BLACK)
	_pit.draw_rect(hole, RetroUI.HEADER_DARK)
	var rail := W3Art.texture("merdiven")
	if rail != null:
		var wide := rail.get_width() * W3Art.PX
		_pit.draw_texture_rect_region(rail, Rect2(-wide * 0.5, top, wide, 24), Rect2(0, 0, rail.get_width(), 24.0 / W3Art.PX))
	for i in 8:
		_pit.draw_rect(Rect2(-HALF + i * 11.0, top, 11, 3), RetroUI.ACCENT_AMBER if i % 2 == 0 else RetroUI.INK_BLACK)


func _draw_landing(room: W3Room) -> void:
	var y := room.data.floor_y()
	var side := room.data.side()
	if y > depth + 1.0:
		return
	var plank := W3Art.texture("sahanlik")
	if plank != null:
		var size := plank.get_size() * W3Art.PX
		draw_set_transform(Vector2(side * 27.0, y), 0.0, Vector2(side, 1))
		draw_texture_rect(plank, Rect2(-size.x * 0.5, -1.0, size.x, size.y), false)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_rect(Rect2(10.0 if side > 0 else -44.0, y, 34, 4), Color("8f5a3c"))


func _draw_scaffold() -> void:
	draw_set_transform(Vector2(0, depth), 0.05 * sin(_clock * 30.0) * _swing)
	var deck := W3Art.texture("iskele")
	if deck != null:
		var size := deck.get_size() * W3Art.PX
		draw_texture_rect(deck, Rect2(-size.x * 0.5, -46.0, size.x, size.y), false)
	else:
		draw_rect(Rect2(-42, 0, 84, 6), Color("6a4a36"))
		draw_rect(Rect2(-42, 0, 84, 2), Color("c98a4e"))
	draw_set_transform(Vector2.ZERO)