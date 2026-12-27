class_name W3Player
extends Node2D
## Avcı Disket. position = ayaklar. Hareket kendi kutu çarpışmasıyla yürür; duvarları W3Game.solids(), tek yönlü zeminleri W3Game.shelves() verir.
## Girdi alanlarını (move, climb, jump...) oyun ya da denetim robotu doldurur.

const HALF := 7.0
const TALL := 32.0
const RUN := 152.0
const GROUND_PULL := 1500.0
const GROUND_BRAKE := 1900.0
const AIR_PULL := 950.0
const GRAVITY := 900.0
const FALL_LIMIT := 430.0
const JUMP := 335.0
const COYOTE := 0.09
const BUFFER := 0.11
const CLIMB := 112.0
const SLIDE := 265.0
const LADDER_HALF := 10.0
## Merdivendeyken sahanlığa bu kadar yakından tutunulur.
const CATCH := 14.0
const REACH := 47.0
const COOLDOWN := 0.31
const SWING := 0.13
const SPREAD := 1.2
const DASH_TIME := 0.17
const DASH_SPEED := 430.0
## Duvara yaslanınca kayma hızı ve duvardan zıplama.
const WALL_SLIP := 78.0
const WALL_JUMP := Vector2(196.0, -312.0)
const WALL_GRACE := 0.1

var game: W3Game
# Girdi
var move := 0.0
var climb := 0.0
var jump_pressed := false
var jump_held := false
var attacking := false
var dash_pressed := false
var aim := Vector2.RIGHT

var vel := Vector2.ZERO
var grounded := false
var climbing := false
var face := 1
var swing_angle := 0.0
var combo := 0
var stun := 0.0
var safe := 0.0
## Darbe yedikten sonra karşı vuruş süresi (Hızlı Geri Al kartı).
var sore := 0.0
## Bu adımda yere değme hızı (tezgâh düğmesine üstünden atlayan hemen alır).
var landed := 0.0
## Yaslandığı duvarın yönü (-1, 0, 1).
var wall := 0
## Ekran döndü: yerçekimi tavana çeker (W3PlayerEk).
var flipped := false
var _wall_side := 0
var _wall_left := 0.0
var _wall_lock := 0.0
var _boost := false
var _coyote := 0.0
var _buffer := 0.0
var _drop := 0.0
var _cool := 0.0
var _swing := -1.0
var _kyouma_word := 0.0
var _kyouma_ghost := 0.0
var _side := 1.0
var _heavy := false
var _struck: Array = []
var _spare := 0
var _dash := 0.0
var _dash_rest := 0.0
var _dash_way := 1.0
var _diving := false
var _age := 0.0
var _stretch := Vector2.ONE
var _land := 0.0
var _pose := 0.0
var _pose_kind := 0
var _step := 0
var _hang := 0.0
var _body: Sprite2D
var _hand := Node2D.new()
var _blade: Sprite2D
var _glove: Sprite2D
var _card: Sprite2D
var _lamp: PointLight2D
var _trail: Array[Dictionary] = []


func _ready() -> void:
	z_index = 12
	_body = W3Art.sprite("disket")
	_body.position.y = -44.0 * W3Art.PX
	add_child(_body)
	_card = W3Art.sprite("dosya")
	_card.scale *= 0.5
	_card.material = W3Art.bright()
	_card.position = Vector2(-13, -36)
	add_child(_card)
	add_child(_hand)
	_blade = W3Art.sprite("disket_bicak")
	_blade.position.x = 21.0 * W3Art.PX
	_hand.add_child(_blade)
	_glove = W3Art.sprite("disket_el")
	_hand.add_child(_glove)
	_lamp = W3Art.lamp(Color("ffe6b8"), 105.0, 0.75, 30.0)
	_lamp.position = Vector2(0, -26)
	add_child(_lamp)


func center() -> Vector2:
	return position - Vector2(0, TALL * 0.5)


func box() -> Rect2:
	return Rect2(position.x - HALF, position.y - TALL, HALF * 2.0, TALL)


func reach() -> float:
	return REACH * (1.0 + game.progress.total("menzil") + game.progress.form_power("menzil"))


func swift() -> float:
	return 1.0 + game.progress.total("kosu") + (0.15 if game.progress.can_move("turbo") else 0.0)


## Havada kaç kez daha zıplar: parkur ödülü ile kart üst üste binir.
func spares() -> int:
	return int(game.progress.total("zipla")) + int(game.progress.can_move("cift"))


func is_dashing() -> bool:
	return _dash > 0.0


## Yay, balon, kopya kafası: verilen yüksekliğe fırlatır, havadaki hakları tazeler.
func bounce(height: float) -> void:
	vel.y = -sqrt(2.0 * GRAVITY * height)
	_boost = true
	_spare = spares()
	_dash_rest = 0.0
	_coyote = 0.0
	_drop = 0.0
	grounded = false
	climbing = false
	_diving = false
	_stretch = Vector2(0.72, 1.3)


## Yükleme akıntısı yukarı taşır.
func lift(delta: float) -> void:
	vel.y = move_toward(vel.y, -165.0, 2300.0 * delta)
	_boost = true
	_spare = spares()


## Işınlanma: kayıt noktasına dönüş, Buldok'un taşıması.
func arrive(at: Vector2) -> void:
	position = at
	vel = Vector2.ZERO
	stun = 0.12
	safe = 0.5
	climbing = false
	grounded = true
	wall = 0
	_dash = 0.0
	_dash_rest = 0.0
	_boost = false
	_buffer = 0.0
	_spare = spares()
	_stretch = Vector2(1.3, 0.7)


# ---------------------------------------------------------------- adım

func tick(delta: float) -> void:
	_age += delta
	landed = 0.0
	stun = maxf(0.0, stun - delta)
	sore = maxf(0.0, sore - delta)
	safe = maxf(0.0, safe - delta)
	_cool -= delta
	_dash_rest -= delta
	_drop -= delta
	_land = maxf(0.0, _land - delta)
	_pose = maxf(0.0, _pose - delta)
	_coyote = COYOTE if grounded else _coyote - delta
	_buffer = BUFFER if jump_pressed else _buffer - delta
	if dash_pressed and _dash_rest <= 0.0 and stun <= 0.0 and (game.progress.has("atilma") or game.progress.can_move("atil")):
		_start_dash()
	if _dash > 0.0:
		_tick_dash(delta)
	elif climbing:
		_tick_climb(delta)
	else:
		_tick_run(delta)
	_tick_blade(delta)
	jump_pressed = false
	dash_pressed = false
	if not game.quiet:
		_dress(delta)


func _tick_run(delta: float) -> void:
	var want := move * RUN * swift() if stun <= 0.0 else 0.0
	var pull := (GROUND_PULL if move != 0.0 else GROUND_BRAKE) if grounded else AIR_PULL
	if stun > 0.0:
		pull = 260.0
	# Duvardan zıplayan kısa süre geri dönemez, yoksa hiç ayrılamaz.
	_wall_lock = maxf(0.0, _wall_lock - delta)
	if _wall_lock > 0.0:
		pull *= 0.12
	vel.x = move_toward(vel.x, want, pull * delta)
	_feel_wall(delta)
	if absf(move) > 0.1 and _swing < 0.0:
		face = 1 if move > 0.0 else -1
	# Merdivene tutunma
	if climb != 0.0 and stun <= 0.0 and _drop <= 0.0 and game.on_ladder(position + Vector2(0, 3.0 if climb > 0.0 else -4.0), LADDER_HALF):
		if climb < 0.0 or not grounded or game.ladder_below(position):
			climbing = true
			grounded = false
			vel = Vector2.ZERO
			return
	if climb > 0.0 and grounded and _drop <= 0.0 and game.on_shelf(position):
		_drop = 0.16
		grounded = false
	if _buffer > 0.0 and stun <= 0.0:
		if _coyote > 0.0:
			_jump(1.0)
		elif _wall_left > 0.0:
			_leap_wall()
		elif _spare > 0:
			_spare -= 1
			_jump(0.92)
			game.fx.ring(position, Color("bfe8ff"), 16.0, 0.22)
	var heavy := 1.0
	if vel.y >= 0.0:
		_boost = false
	if vel.y < 0.0 and not jump_held and not _boost:
		heavy = 1.9
	elif absf(vel.y) < 46.0:
		heavy = 0.62
	elif jump_held and vel.y > 0.0 and game.floats():
		heavy = 0.5
	vel.y = minf(FALL_LIMIT if heavy != 0.5 else FALL_LIMIT * 0.5, vel.y + GRAVITY * heavy * delta)
	if wall != 0 and vel.y > WALL_SLIP:
		vel.y = WALL_SLIP
		if fmod(_age, 0.08) < delta:
			game.fx.dust(position + Vector2(wall * HALF, -18), -wall * 0.4, 1)
	_shift(delta)


# Duvar yanında mı? Yaslanınca yavaş kayar; ayrıldıktan bir an sonra da duvardan zıplanır.
func _feel_wall(delta: float) -> void:
	wall = 0
	_wall_left -= delta
	if grounded or stun > 0.0 or not game.progress.can_move("duvar"):
		_wall_left = 0.0
		return
	for way: int in [-1, 1]:
		var skin := Rect2(position.x + (HALF if way > 0 else -HALF - 3.0), position.y - TALL + 7.0, 3.0, TALL - 14.0)
		if game.solids(skin).is_empty():
			continue
		_wall_side = way
		_wall_left = WALL_GRACE
		if signf(move) == way:
			wall = way


func _leap_wall() -> void:
	_jump(1.0)
	vel = Vector2(-_wall_side * WALL_JUMP.x, WALL_JUMP.y)
	face = -_wall_side
	_wall_left = 0.0
	_wall_lock = 0.17
	wall = 0
	game.fx.dust(position + Vector2(_wall_side * HALF, -12), -_wall_side * 1.0, 6)


func _jump(power: float) -> void:
	vel.y = -JUMP * power
	_buffer = 0.0
	_coyote = 0.0
	grounded = false
	climbing = false
	if game.progress.skin == "kyouma":
		_stretch = Vector2(0.74, 1.30)
		game.fx.ring(position - Vector2(0, 14), Color("ff9e32"), 34.0, 0.26)
		game.fx.burst(position - Vector2(0, 8), Color("ffaa33"), 8, 125.0, Vector2(0, -55))
		if _kyouma_word <= 0.0:
			_kyouma_word = 3.2
			game.fx.word(position - Vector2(0, 44), ["1.048596%", "MUHAHAHA!", "MUZ JEL OLDU!", "ÖRGÜT İŞİ!"].pick_random(), Color("ffbe5c"), 9, 0.75)
	else:
		_stretch = Vector2(0.78, 1.24)
		game.fx.dust(position, 0.0, 5)
	game.audio.play("zipla", randf_range(0.95, 1.08))


func _tick_climb(delta: float) -> void:
	position.x = move_toward(position.x, 0.0, 130.0 * delta)
	var fast := CLIMB * swift()
	var is_kyouma := game.progress.skin == "kyouma"
	if climb > 0.0:
		# Aşağı basılı tutunca kayar.
		_hang = minf(1.0, _hang + delta * 2.6)
		vel.y = move_toward(vel.y, SLIDE * swift(), 900.0 * delta) if _hang > 0.3 else fast
		if _hang > 0.5 and fmod(_age, 0.05) < delta:
			if is_kyouma:
				game.fx.burst(position + Vector2([-7.0, 7.0].pick_random(), -24), Color("ff9e32") if randf() < 0.65 else Color("56f59a"), 2, 55.0, Vector2(0, -90))
			else:
				game.fx.burst(position + Vector2([-5.0, 5.0].pick_random(), -20), RetroUI.ACCENT_AMBER, 1, 40.0, Vector2(0, -60))
			game.audio.play("kay", 1.0, 130)
	else:
		_hang = 0.0
		vel.y = -fast if climb < 0.0 else 0.0
		if is_kyouma and climb < 0.0 and fmod(_age, 0.11) < delta:
			game.fx.burst(position + Vector2(0, -18), Color("ffaa33"), 1, 35.0, Vector2(0, 30))
	position.y += vel.y * delta
	if climb < 0.0 and position.y < game.ladder_top() + 2.0:
		position.y = game.ladder_top()
		climbing = false
		grounded = true
		vel = Vector2.ZERO
		return
	var bottom := game.ladder_bottom()
	if position.y >= bottom:
		position.y = bottom
		climbing = false
		grounded = true
		_touch_down(vel.y)
		vel = Vector2.ZERO
		return
	# Sahanlık hizasında yana basan, hızlı kaysa da sahanlığa tutunur.
	if absf(move) > 0.1:
		var deck := game.landing(position.y, signf(move))
		if is_finite(deck):
			position = Vector2(signf(move) * 12.0, deck)
			climbing = false
			grounded = true
			_touch_down(vel.y)
			vel = Vector2(move * RUN * 0.8, 0.0)
			return
	if _buffer > 0.0:
		climbing = false
		_drop = 0.2
		_hang = 0.0
		if climb > 0.0:
			vel.y = 40.0
			_buffer = 0.0
		else:
			_jump(0.8)
		vel.x = move * RUN
	elif absf(move) > 0.1 and climb == 0.0:
		climbing = false
		_drop = 0.12
		vel = Vector2(move * RUN * 0.8, 0.0)


func _start_dash() -> void:
	_dash = DASH_TIME
	# Ctrl+X kartı ile parkur ödülü birleşince iki kat çabuk dolar.
	_dash_rest = 0.42 if game.progress.has("atilma") and game.progress.can_move("atil") else 0.85
	_dash_way = signf(move) if move != 0.0 else float(face)
	face = int(_dash_way)
	climbing = false
	safe = maxf(safe, DASH_TIME + 0.12)
	_struck.clear()
	game.audio.play("atil")
	_stretch = Vector2(1.35, 0.74)


func _tick_dash(delta: float) -> void:
	_dash -= delta
	vel = Vector2(_dash_way * DASH_SPEED, 0.0)
	_shift(delta)
	game.strike(center(), 0.0 if _dash_way > 0.0 else PI, 34.0, PI, game.blade(game.here) * 1.3, 1.2, _struck)
	if not game.quiet:
		_trail.append({"at": position, "frame": _body.frame, "face": face, "life": 0.22})
	if _dash <= 0.0:
		vel.x = _dash_way * RUN


# Önce yatay, sonra dikey; her eksende kutu kutuya bakılır.
func _shift(delta: float) -> void:
	position.x += vel.x * delta
	for wall in game.solids(box().grow(30.0)):
		var me := box()
		me.position.y += 1.0
		me.size.y -= 4.0
		if me.intersects(wall):
			position.x = wall.position.x - HALF - 0.01 if me.get_center().x < wall.get_center().x else wall.end.x + HALF + 0.01
			vel.x = 0.0
	var before := position.y
	position.y += vel.y * delta
	var was := grounded
	grounded = false
	for wall in game.solids(box().grow(30.0)):
		if not box().intersects(wall):
			continue
		if vel.y >= 0.0 and before <= wall.position.y + 6.0:
			position.y = wall.position.y
			grounded = true
		elif vel.y < 0.0 and before - TALL >= wall.end.y - 6.0:
			position.y = wall.end.y + TALL + 0.01
			vel.y = 0.0
	if vel.y >= 0.0 and not grounded and _drop <= 0.0:
		for shelf in game.shelves(box().grow(30.0)):
			if position.x + HALF > shelf.position.x and position.x - HALF < shelf.end.x and before <= shelf.position.y + 3.0 and position.y >= shelf.position.y - 0.01:
				position.y = shelf.position.y
				grounded = true
				break
	if grounded:
		if not was:
			_touch_down(vel.y)
		vel.y = 0.0


func _touch_down(speed: float) -> void:
	landed = speed
	_boost = false
	_spare = spares()
	_hang = 0.0
	if speed > 120.0:
		var hard := clampf(speed / FALL_LIMIT, 0.3, 1.0)
		_stretch = Vector2(1.0 + 0.36 * hard, 1.0 - 0.32 * hard)
		_land = 0.12
		game.fx.dust(position, 0.0, 3 + int(hard * 5.0))
		game.audio.play("kon", randf_range(0.9, 1.1))
		if hard > 0.95:
			game.jolt(2.0, 0.12)
	if _diving:
		_diving = false
		if game.progress.has("dalis") and speed > 150.0:
			game.quake(position)


# ---------------------------------------------------------------- bıçak

func _tick_blade(delta: float) -> void:
	if attacking and _cool <= 0.0 and stun <= 0.0:
		_start_swing()
	if _swing < 0.0:
		return
	var before := _swing
	_swing += delta
	# Kesiş hareketin ilk yarısında işler; aynı av bir kez yenir.
	if before < SWING * 0.7:
		var far := reach() * (1.35 if _heavy else 1.0)
		var amount := game.blade(game.here) * (2.0 if _heavy else 1.0)
		var landed := game.strike(center(), swing_angle, far, SPREAD * (1.35 if _heavy else 1.0), amount, 1.5 if _heavy else 1.0, _struck)
		if landed > 0:
			# Havada aşağı kesiş zıplatır.
			if not grounded and sin(swing_angle) > 0.55 and vel.y > -80.0:
				vel.y = -JUMP * 0.86
				_spare = spares()
			elif grounded:
				vel.x -= cos(swing_angle) * 34.0
	if _swing >= SWING:
		_swing = -1.0


func _start_swing() -> void:
	swing_angle = aim.angle()
	_cool = COOLDOWN / (1.0 + game.progress.total("hiz") + game.progress.form_power("hiz"))
	_swing = 0.0
	_side = -_side
	combo += 1
	_heavy = combo % 3 == 0 and game.progress.has("ucuncu")
	_struck.clear()
	if absf(aim.x) > 0.12:
		face = 1 if aim.x > 0.0 else -1
	if not grounded and sin(swing_angle) > 0.7:
		_diving = true
	if grounded and absf(move) < 0.1:
		vel.x += cos(swing_angle) * 46.0
	game.slashed(center(), swing_angle, reach(), SPREAD, game.blade(game.here))
	var hue := Color("ffe08a") if _heavy else Color("8fdcff")
	if not game.progress.carried.is_empty():
		hue = hue.lerp(W3Rules.tint(game.progress.carried), 0.55)
	game.fx.slash(center(), swing_angle, reach() * (1.35 if _heavy else 1.0), _side, hue, 0.2 if _heavy else 0.15)
	game.audio.vary("kes", 0.8 if _heavy else 1.0)


## Dışarıdan itme.
func throw(from: Vector2, power: float) -> void:
	var way := signf(position.x - from.x)
	if way == 0.0:
		way = -face
	vel = Vector2(way * 210.0, -190.0) * clampf(power, 0.7, 1.6)
	climbing = false
	grounded = false
	stun = 0.26
	safe = 0.9
	_dash = 0.0


## Kopyala / yapıştır duruşu.
func act(kind: int) -> void:
	_pose = 0.42
	_pose_kind = kind


# ---------------------------------------------------------------- görünüş

## Şu anki kare; kopyaların kaydı da bunu yazar.
func pose_now() -> int:
	if _pose > 0.0:
		return 24 + int(_pose < 0.21)
	if stun > 0.0:
		return 22
	if climbing:
		return 14 + (int(position.y * 0.11) & 3 if vel.y <= CLIMB * 1.3 else 0)
	if _swing >= 0.0:
		return 18 + mini(3, int(_swing / SWING * 4.0))
	if wall != 0:
		return 13
	if not grounded:
		return 12 if vel.y < 30.0 else 13
	if _land > 0.0 and absf(vel.x) < 40.0:
		return 23
	if absf(vel.x) > 14.0:
		return 4 + int(_age * absf(vel.x) * 0.105) % 8
	return int(_age * 4.0) % 4


func _dress(delta: float) -> void:
	_stretch = _stretch.lerp(Vector2.ONE, 1.0 - exp(-13.0 * delta))
	_kyouma_word = maxf(0.0, _kyouma_word - delta)
	_kyouma_ghost = maxf(0.0, _kyouma_ghost - delta)
	var pose := pose_now()
	if pose >= 4 and pose < 12:
		var foot := int(_age * absf(vel.x) * 0.105) / 4
		if foot != _step:
			_step = foot
			game.audio.play("adim", randf_range(0.85, 1.2))
			game.fx.dust(position, -face * 0.6, 1)
	W3Art.show_frame(_body, pose)
	_body.scale = Vector2(face * _stretch.x, _stretch.y) * W3Art.PX
	_body.position.y = -44.0 * W3Art.PX * _stretch.y
	if game.progress.skin == "kyouma":
		if climbing and climb > 0.0 and _hang > 0.3:
			_body.rotation = sin(_age * 16.0) * 0.08
			if _kyouma_ghost <= 0.0 and not game.quiet:
				_kyouma_ghost = 0.06
				_trail.append({"at": position, "frame": pose, "face": face, "life": 0.2})
		elif not grounded and vel.y < -40.0:
			_body.rotation = face * -0.14
			if _kyouma_ghost <= 0.0 and not game.quiet:
				_kyouma_ghost = 0.075
				_trail.append({"at": position, "frame": pose, "face": face, "life": 0.18})
		else:
			_body.rotation = clampf(vel.x * 0.0007, -0.11, 0.11) if not climbing else 0.0
	else:
		_body.rotation = clampf(vel.x * 0.0007, -0.11, 0.11) if not climbing else 0.0
	_body.modulate = Color(1.5, 0.6, 0.6) if stun > 0.0 else (Color(1, 1, 1, 0.55 + 0.45 * float(int(_age * 24.0) % 2)) if safe > 0.0 and _dash <= 0.0 else Color.WHITE)
	_dress_hand(delta)
	var held := game.progress.carried
	_card.visible = not held.is_empty() and not climbing
	if _card.visible:
		W3Art.show_frame(_card, W3Rules.LIST[held].icon)
		_card.position = _card.position.lerp(Vector2(-face * 17.0, -40.0 + 2.0 * sin(_age * 3.0)), 1.0 - exp(-9.0 * delta))
		_card.rotation = 0.1 * sin(_age * 2.2)
	_lamp.texture_scale = game.lantern_reach() / 64.0
	for i in range(_trail.size() - 1, -1, -1):
		_trail[i].life -= delta
		if _trail[i].life <= 0.0:
			_trail.remove_at(i)
	queue_redraw()


func _dress_hand(delta: float) -> void:
	var goal := Vector2(face * 12.0, -15.0 + 1.2 * sin(_age * 3.4))
	var turn := (0.5 if face > 0 else PI - 0.5) + 0.05 * sin(_age * 3.4)
	if _swing >= 0.0:
		var t := clampf(_swing / SWING, 0.0, 1.0)
		t = 1.0 - pow(1.0 - t, 2.4)
		turn = swing_angle + (t - 0.5) * 2.7 * _side
		goal = Vector2(0, -17) + Vector2.from_angle(turn) * 17.0
		_hand.position = goal
		_hand.rotation = turn
	else:
		if climbing:
			goal = Vector2(-9.0, -20.0)
			turn = 1.9
		elif absf(vel.x) > 30.0 and grounded:
			goal = Vector2(-face * 11.0, -17.0 + 2.0 * sin(_age * 16.0))
			turn = (PI - 0.35) if face > 0 else 0.35
		_hand.position = _hand.position.lerp(goal, 1.0 - exp(-20.0 * delta))
		_hand.rotation = lerp_angle(_hand.rotation, turn, 1.0 - exp(-18.0 * delta))
	_blade.flip_v = cos(_hand.rotation) < 0.0
	W3Art.show_frame(_blade, 2 if not game.progress.carried.is_empty() else (1 if _swing >= 0.0 else 0))


func _draw() -> void:
	var ghost_hue := Color("ff9e32") if game.progress.skin == "kyouma" else W3Forms.tint(game.progress.form)
	for ghost in _trail:
		draw_set_transform(ghost.at - position + Vector2(0, -44.0 * W3Art.PX), 0.0, Vector2(ghost.face, 1) * W3Art.PX)
		var look := W3Skins.resolve(game.progress.skin, game.progress.form)
		W3Skins.draw_part(self, look, "disket", ghost.frame, _age, Color(ghost_hue, ghost.life * 2.2))
	draw_set_transform(Vector2.ZERO)
