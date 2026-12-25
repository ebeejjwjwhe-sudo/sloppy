class_name W3Silgi
extends W3Prey
## Silgi canavarı: en yakın taslağı kovalar, yetişince siler. Yediği her taslakla değeri artar. Taslak kalmayınca sana döner.

var fed := 0
var _chew := 0.0


func _think(delta: float) -> void:
	_chew -= delta
	var food := _food()
	var gap := player_gap()
	var goal := 0.0
	if _chew <= 0.0:
		if food != null:
			goal = signf(food.position.x - position.x) * 82.0
			if absf(food.position.x - position.x) < 22.0:
				_eat(food)
		elif gap.x != INF and not ghost:
			goal = signf(gap.x) * 70.0
	if _bump(1.0 + grow):
		vel.x = -signf(gap.x) * 120.0
	vel.x = move_toward(vel.x, goal, 300.0 * delta)
	_walk(delta)
	if absf(vel.x) > 4.0:
		face = 1 if vel.x > 0.0 else -1
	W3Art.show_frame(body, 8 if _flash > 0.0 or _squash > 0.5 else int(age * (14.0 if _chew > 0.0 else 7.0)) % 8)


func _food() -> W3Prey:
	var best: W3Prey = null
	for other in room.prey:
		if other.kind == "taslak" and not other.gone and (best == null or absf(other.position.x - position.x) < absf(best.position.x - position.x)):
			best = other
	return best


func _eat(food: W3Prey) -> void:
	fed += 1
	_chew = 0.9
	# KAVGA açıkken yemek de yutmak kadar öder: ikisi üst üste binmez.
	worth += food.raw() * (W3Kavga.EAT_SHARE if room.has_rule("kavga") else 0.9)
	if room.has_player():
		game.fx.burst(food.center(), RetroUI.STICKER, 14, 110.0, Vector2(0, -40))
		game.fx.word(food.center() - Vector2(0, 26), "SİLİNDİ", RetroUI.ACCENT_RED, 9)
		game.audio.play("silgi", randf_range(0.95, 1.1), 200)
	room.lose(food)


func appetite() -> float:
	return W3Kavga.EAT_SHARE


func _won(_loser: W3Prey) -> void:
	fed += 1
	_chew = W3Kavga.REST


func _on_hurt(_amount: float, _way: Vector2) -> void:
	_chew = maxf(_chew, 0.25)
	game.audio.play("silgi_vur", randf_range(0.94, 1.08), 90)


func die(way: Vector2) -> void:
	if not gone:
		game.audio.play("silgi_ol", randf_range(0.95, 1.05), 90)
	super(way)


# Karnındaki taslak sayısı.
func _draw() -> void:
	super()
	for i in mini(fed, 6):
		draw_rect(Rect2(Vector2(-12 + i * 5, -extent().y - 13.0), Vector2(4, 4)), RetroUI.INK_BLACK)
		draw_rect(Rect2(Vector2(-11 + i * 5, -extent().y - 12.0), Vector2(2, 2)), RetroUI.ACCENT_RED)
