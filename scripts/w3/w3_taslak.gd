class_name W3Taslak
extends W3Prey
## Yarım çizilmiş adam: bir uzvu hep eksiktir. Rahat bırakılırsa kendini tamamlar ve değeri dörde katlanır. Silgiden kaçar.

const DRAW_TIME := 9.0

## 0 = karalama, 1 = bitti.
var done := 0.0
## Hangi uzvu eksik (sayfadaki dört yürüyüşten biri).
var _miss := 0
var _wait := 0.0
var _way := 1.0
var _thrown := 0.0


func _born() -> void:
	_miss = randi() % 4
	_way = [-1.0, 1.0].pick_random()


func value() -> float:
	return super() * (0.5 + 1.5 * done)


func _think(delta: float) -> void:
	if done < 1.0:
		done = minf(1.0, done + delta / DRAW_TIME)
		if done >= 1.0 and room.has_player():
			game.fx.ring(center(), RetroUI.ACCENT_AMBER, 26.0, 0.3)
	_thrown -= delta
	if _thrown <= 0.0:
		var goal := _way * 26.0
		var foe := _eraser()
		var gap := player_gap()
		if foe != null:
			goal = signf(position.x - foe.position.x) * 60.0
		elif absf(gap.x) < 70.0 and absf(gap.y) < 50.0:
			goal = -signf(gap.x) * 92.0
		else:
			_wait -= delta
			if _wait <= 0.0:
				_wait = randf_range(0.8, 2.2)
				_way = [-1.0, 0.0, 1.0].pick_random()
		vel.x = move_toward(vel.x, goal, 420.0 * delta)
	if grow > 0.55:
		_bump(0.6 + grow)
	_walk(delta)
	if gone:
		return
	if absf(vel.x) > 4.0:
		face = 1 if vel.x > 0.0 else -1
	W3Art.show_frame(body, 24 if _flash > 0.0 or _squash > 0.5 else _miss * 6 + (int(age * absf(vel.x) * 0.17) % 6 if absf(vel.x) > 6.0 else 0))


func _eraser() -> W3Prey:
	for other in room.prey:
		if other.kind == "silgi" and not other.gone and absf(other.position.x - position.x) < 80.0:
			return other
	return null


# Lastik çerçeve: savrulan taslak duvardan seker, her sekişte yara alır.
func _at_wall() -> void:
	var level := game.progress.board_level("tuval", 1)
	if _thrown > 0.0 and level > 0 and absf(vel.x) > 60.0:
		vel = Vector2(-vel.x * 1.1, -120.0)
		_thrown = 0.5
		game.fx.ring(position + Vector2(0, -20), RetroUI.SHIELD_BLUE, 18.0, 0.2)
		_flash = FLASH
		hp -= game.blade(room) * 0.3 * level
		if hp <= 0.0:
			die(Vector2(signf(vel.x), 0.0))
		return
	_way = -_way
	vel.x = _way * 40.0


func _on_hurt(_amount: float, _hit: Vector2) -> void:
	_thrown = 0.45
	game.audio.play("taslak_vur", randf_range(0.92, 1.12), 90)


func die(way: Vector2) -> void:
	if not gone:
		game.audio.play("taslak_ol", randf_range(0.93, 1.1), 90)
		if done >= 1.0 and room is W3Tuval:
			(room as W3Tuval).share(self)
	super(way)


# Çizim çubuğu: dolunca yıldız olur.
func _draw() -> void:
	super()
	var top := Vector2(0, -extent().y - 12.0)
	if done >= 1.0:
		var bob := 1.5 * sin(age * 5.0)
		for turn in 4:
			draw_line(top + Vector2(0, bob) - Vector2.from_angle(turn * PI / 4.0) * 4.0, top + Vector2(0, bob) + Vector2.from_angle(turn * PI / 4.0) * 4.0, RetroUI.ACCENT_AMBER, 1.5)
	else:
		draw_rect(Rect2(top - Vector2(11, 1), Vector2(22, 3)), RetroUI.INK_BLACK)
		draw_rect(Rect2(top - Vector2(10, 0), Vector2(20.0 * done, 1)), RetroUI.STICKER)
