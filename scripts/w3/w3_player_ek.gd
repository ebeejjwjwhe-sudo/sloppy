class_name W3PlayerEk
extends W3PlayerKat4
## Parkurun son ekleri: ekran dönünce tavanda koşar, BOYUT.DLL silinince dev olur, PANİK AYAK'la kayıttan sonra hızlanır.
## Ters dururken vel.y yereldir: artı tavana doğru. position yine kutunun altıdır; çarpışma aynalanır.

const BIG := 1.9

var _big := 1.0
var _hand_at := Vector2.ZERO
var _hand_turn := 0.0


func _lane() -> W3TrackEk:
	return game.lane as W3TrackEk


func arrive(at: Vector2) -> void:
	flipped = false
	super.arrive(at)


func swift() -> float:
	var lane := _lane()
	return super.swift() + (0.24 if lane != null and lane.rush > 0.0 else 0.0)


func tick(delta: float) -> void:
	var lane := _lane()
	var turn := lane != null and lane.running and lane.flips_at(center())
	if turn != flipped:
		flipped = turn
		vel.y = -vel.y * 0.7
		grounded = false
		climbing = false
		_coyote = 0.0
		_boost = true
		_spare = spares()
		game.audio.play("beta_ters", 1.2 if turn else 0.9, 90, -4.0)
		game.fx.ring(center(), RetroUI.ACCENT_AMBER, 26.0, 0.25)
	super.tick(delta)


func ceiling_speed(delta: float) -> float:
	return INF if flipped else super.ceiling_speed(delta)


func _shift(delta: float) -> void:
	if not flipped:
		super._shift(delta)
		return
	if is_finite(_vertical):
		vel.y = _vertical
	position.x += vel.x * delta
	for item in game.solids(box().grow(30.0)):
		var me := box()
		me.position.y += 3.0
		me.size.y -= 4.0
		if me.intersects(item):
			position.x = item.position.x - HALF - 0.01 if me.get_center().x < item.get_center().x else item.end.x + HALF + 0.01
			vel.x = 0.0
	var before := position.y - TALL
	position.y -= vel.y * delta
	var was := grounded
	grounded = false
	for item in game.solids(box().grow(30.0)):
		if not box().intersects(item):
			continue
		if vel.y >= 0.0 and before >= item.end.y - 6.0:
			position.y = item.end.y + TALL
			grounded = true
		elif vel.y < 0.0 and before + TALL <= item.position.y + 6.0:
			position.y = item.position.y - 0.01
			vel.y = 0.0
	if grounded:
		if not was:
			_touch_down(vel.y)
		vel.y = 0.0


# Beden ve el her karede düz hesaplanır; ters duruş ve devlik en son eklenir.
func _dress(delta: float) -> void:
	_hand.position = _hand_at
	_hand.rotation = _hand_turn
	super._dress(delta)
	_hand_at = _hand.position
	_hand_turn = _hand.rotation
	var lane := _lane()
	_big = lerpf(_big, BIG if lane != null and lane.giant > 0.0 else 1.0, 1.0 - exp(-14.0 * delta))
	_body.scale *= _big
	_body.position.y *= _big
	_hand.position *= _big
	_hand.scale = Vector2.ONE * _big
	if flipped:
		_body.scale.y *= -1.0
		_body.position.y = -TALL - _body.position.y
		_hand.position.y = -TALL - _hand.position.y
		_hand.rotation = -_hand.rotation
