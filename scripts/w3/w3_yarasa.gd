class_name W3Yarasa
extends W3Prey
## Zip yarasası tavanda uyur. Uykuda vurulursa iki kat yer. Uyanınca pike yapar. Ölünce fermuarı açılır, içindeki dosyalar kaçışır.

enum Mood { SLEEP, STIR, FLY, AIM, DIVE }

var mood := Mood.SLEEP
var home := Vector2.ZERO
var _left := 0.0
var _goal := Vector2.ZERO
## KAVGA'da yuttuğu zip'lerin dosyaları.
var _more := 0

const MOST_FILES := 10


func _born() -> void:
	home = position


func _think(delta: float) -> void:
	_left -= delta
	var gap := player_gap()
	match mood:
		Mood.SLEEP:
			vel = Vector2.ZERO
			position = home
			if gap.length() < 74.0 and not ghost:
				_enter(Mood.STIR, 0.7)
		Mood.STIR:
			position = home + Vector2(randf_range(-1, 1), 0)
			if _left <= 0.0:
				_enter(Mood.FLY, randf_range(1.2, 2.2))
				game.audio.play("yarasa", randf_range(0.9, 1.2), 200)
		Mood.FLY:
			var spot := home + Vector2(70.0 * sin(age * 1.5), 46.0 + 20.0 * sin(age * 3.1))
			if gap.x != INF:
				spot = Vector2(clampf(game.player.position.x + 80.0 * sin(age * 1.1), home.x - 150.0, home.x + 150.0), game.player.position.y - 96.0 + 16.0 * sin(age * 3.0))
			vel = vel.move_toward((spot - position).limit_length(1.0 if position.distance_to(spot) < 6.0 else 95.0), 330.0 * delta)
			if _left <= 0.0:
				if gap.length() < 190.0:
					_enter(Mood.AIM, 0.42)
				else:
					_left = 1.0
		Mood.AIM:
			vel = vel.move_toward(Vector2(0, -30), 500.0 * delta)
			_goal = game.player.center()
			if _left <= 0.0:
				vel = (_goal - position).normalized() * 265.0
				_enter(Mood.DIVE, 0.55)
		Mood.DIVE:
			if _bump(1.1):
				vel = -vel * 0.5
				_left = 0.0
			if _left <= 0.0:
				_enter(Mood.FLY, randf_range(1.4, 2.6))
	if mood >= Mood.FLY:
		position += vel * delta
		var span := room.span()
		position.x = clampf(position.x, span.x + 20.0, span.y - 20.0)
		position.y = clampf(position.y, room.data.area.position.y + 26.0, room.data.floor_y() - 18.0)
	if game.quiet:
		return
	face = -1 if gap.x != INF and gap.x < 0.0 and mood > Mood.SLEEP else 1
	var pose := 0
	if _flash > 0.0 or _squash > 0.5:
		pose = 6
	elif mood == Mood.STIR or mood == Mood.AIM:
		pose = 1
	elif mood >= Mood.FLY:
		pose = 2 + int(age * (11.0 if mood == Mood.FLY else 20.0)) % 4
	W3Art.show_frame(body, pose)
	body.rotation = vel.x * 0.0016


func _enter(to: Mood, wait: float) -> void:
	mood = to
	_left = wait


## Uyuyan karışmaz, dalışa geçen de.
func can_fight() -> bool:
	return mood == Mood.FLY


func files() -> int:
	return mini(MOST_FILES, 3 + game.progress.board_level("zip", 1) + _more)


func _won(loser: W3Prey) -> void:
	_more += (loser as W3Yarasa).files()
	_enter(Mood.FLY, 2.0)


func calm() -> void:
	super()
	_more = 0


## Uykuda vurulan iki kat yer.
func soft() -> bool:
	return mood == Mood.SLEEP or mood == Mood.STIR


func _on_hurt(_amount: float, _way: Vector2) -> void:
	if soft():
		_enter(Mood.FLY, 1.0)


func die(way: Vector2) -> void:
	if gone:
		return
	super(way)
	if ghost:
		return
	game.audio.play("zipac", randf_range(0.95, 1.1), 90)
	for i in files():
		var file: W3Prey = room.add_prey("cikti", center() + Vector2(randf_range(-8, 8), 4))
		file.vel = Vector2(randf_range(-150, 150), randf_range(-210, -90))
		# Kavga primi dosyalara da geçer.
		file.perks = perks.duplicate()
		if grow > 0.0:
			file.set_grow(grow * 0.6)