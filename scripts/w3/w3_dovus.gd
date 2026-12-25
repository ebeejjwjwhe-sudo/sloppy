class_name W3Dovus
extends W3Prey
## Arenanın dövüşçüsü: antivirüs ya da hızlandırıcı. En yakın rakibine koşar, kapışır, kazanırsa irileşir. Rakip yoksa sana döner.

const MOST_WINS := 6
const REACH := 30.0

var _wait := 0.0
var _way := 1.0


func brawls_alone() -> bool:
	return true


## KAVGA açıkken takım renkleri söner, herkesin gözü döner.
func tick(delta: float) -> void:
	super(delta)
	if not gone and not game.quiet and _flash <= 0.0 and room.has_rule("kavga"):
		body.modulate *= Color(1.05, 0.62, 0.62)


func _think(delta: float) -> void:
	var gap := player_gap()
	var goal := 0.0
	if foe() != null:
		face = 1 if _rival.position.x > position.x else -1
		_brawl(delta)
		if gone:
			return
	else:
		var other := _nearest()
		if other != null:
			var far := other.position.x - position.x
			goal = signf(far) * 62.0
			if absf(far) < REACH and on_floor() and other.on_floor():
				_rival = other
				other._rival = self
				_beat = 0.3
				other._beat = 0.55
		elif absf(gap.x) < 170.0 and absf(gap.y) < 90.0 and not ghost:
			goal = signf(gap.x) * 66.0
			if _bump(0.9 + 0.12 * wins + grow):
				vel.x = -signf(gap.x) * 150.0
		else:
			_wait -= delta
			if _wait <= 0.0:
				_wait = randf_range(0.8, 2.0)
				_way = [-1.0, 0.0, 1.0].pick_random()
			goal = _way * 30.0
		if absf(vel.x) > 4.0:
			face = 1 if vel.x > 0.0 else -1
	vel.x = move_toward(vel.x, goal, 380.0 * delta)
	_walk(delta)
	var pose := int(age * (3.0 + absf(vel.x) * 0.12)) % 6
	if _flash > 0.0 or _squash > 0.5:
		pose = 7
	elif foe() != null and _beat < 0.18:
		pose = 6
	W3Art.show_frame(body, pose)


# Sırayla vururlar. Şampiyon daha sert vurur.
func _brawl(delta: float) -> void:
	if absf(_rival.position.x - position.x) > REACH * 2.2:
		_rival._rival = null
		_rival = null
		return
	_beat -= delta
	if _beat > 0.0:
		return
	_beat = 0.5
	var other := _rival
	W3Kavga.blow(self, other, randf_range(0.14, 0.32) * (1.0 + 0.2 * wins))
	if other.hp <= 0.0 and room is W3Cakisma:
		_rival = null
		(room as W3Cakisma).settle(self, other as W3Dovus)


func _nearest() -> W3Dovus:
	var best: W3Dovus = null
	var all := room.has_rule("kavga")
	for item in room.prey:
		if item == self or item.gone or not item is W3Dovus or (item.kind == kind and not all) or (item as W3Dovus).foe() != null:
			continue
		if best == null or absf(item.position.x - position.x) < absf(best.position.x - position.x):
			best = item as W3Dovus
	return best


func _at_wall() -> void:
	_way = -_way
	vel.x = _way * 40.0


func die(way: Vector2) -> void:
	if not gone:
		game.audio.play("dovus_ol", randf_range(0.75, 0.9), 90)
	super(way)

