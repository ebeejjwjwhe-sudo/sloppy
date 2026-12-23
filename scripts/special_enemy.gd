class_name SpecialEnemy
extends Cockroach

enum Species { CAPACITOR, NULL_POINTER, FIREWALL }
const IDS := ["enemy_kapasitor", "enemy_null_pointer", "enemy_firewall"]
const INTERVALS := [16.0, 14.0, 30.0]
const HP_MULT := [3.0, 2.0, 5.0]
const BYTE_MULT := [4.0, 3.0, 12.0]
const SPECIAL_GROUP := &"special_enemies"
const Targets := preload("res://scripts/chain_targets.gd")
const COLORS := [Color("48eaff"), Color("dba3ff"), Color("ff7933")]
const PATTERNS := [
	["...y...y...", "..#yyyyy#..", ".#wcccccb#.", "y#wcbbbbd#y", ".#wbyyybd#.", "c#bbybbbd#c", ".#byyybbd#.", "y#bbbybbd#y", ".#ccccccb#.", "..#yyyyy#..", "...dwwwd..."],
	["..p.....p..", "...ppppp...", "..pwwpwwp..", ".pvvvvvvvp.", "...ppwwp...", "....vpwwp..", ".....vpwwp.", "..ppppwwp..", ".pwwpppv...", "..vpp......", "....pwwp..."],
	["r.........r", "or..ooo..ro", "yorrrrrrroy", ".rrwwwwwrr.", "orrrrrrrrro", "yoorrrrrooy", ".ryoooooyr.", "or.ryyyr.ro", "r.oo...oo.r", "..r.....r..", ".y.......y."],
]
const PALETTE := {"y":"ffdf48", "c":"46eaff", "b":"2275eb", "d":"163778", "w":"ffffff",
	"p":"cc87ff", "v":"7936d4", "o":"ff7426", "r":"c51e30", "#":"0e0e14"}
static var _textures: Dictionary = {}

var species: Species
var _reward: float
var _action_time := 0.0
var _direction := 1.0
var _zig := 1.0


func configure(which: Species, origin: Vector2) -> void:
	species = which
	position = origin
	_direction = signf(320.0 - position.x)
	destination = BaseZone.contact_point(origin)
	hp = GameManager.get_current_orb_base_hp() * HP_MULT[which]
	max_hp = hp
	_reward = GameManager.get_current_orb_base_byte() * BYTE_MULT[which]
	scale = Vector2.ONE * 0.68
	z_index = 5
	_sprite.texture_filter = TEXTURE_FILTER_NEAREST
	_sprite.texture = _texture_for(which)
	add_child(_sprite)
	add_to_group(GROUP)
	add_to_group(SPECIAL_GROUP)
	died.connect(_synergy)


static func _texture_for(which: Species) -> Texture2D:
	if _textures.has(which):
		return _textures[which]
	var image := Image.create(26, 26, false, Image.FORMAT_RGBA8)
	for border in [true, false]:
		for y in 11:
			for x in 11:
				var key: String = PATTERNS[which][y][x]
				if key == ".":
					continue
				var pixel := Rect2i(2 + x * 2, 2 + y * 2, 2, 2)
				if border:
					image.fill_rect(pixel.grow(2), Color("0e0e14"))
				else:
					image.fill_rect(pixel, Color(PALETTE[key]))
	_textures[which] = ImageTexture.create_from_image(image)
	return _textures[which]


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active() or not can_take_damage():
		return
	queue_redraw()
	_phase += delta
	_action_time += delta
	match species:
		Species.CAPACITOR:
			position = position.move_toward(destination, 35.0 * delta)
			_sprite.rotation = position.direction_to(destination).angle() - PI / 2 + sin(_phase * 28) * 0.09
			if BaseZone.CONTACT.has_point(position):
				hp = 0
				remove_from_group(GROUP)
				remove_from_group(SPECIAL_GROUP)
				queue_free()
				AudioManager.play_roach_bite()
				GameManager.screen_bitten.emit()
				GameManager.take_player_damage(GameManager.max_hp * 0.06)
		Species.NULL_POINTER:
			position += Vector2(_direction * 0.8, _zig * 0.6) * 90.0 * delta
			if position.y >= 196 or position.y <= 84:
				_zig = -1.0 if position.y >= 196 else 1.0
			elif floori(_phase / 0.72) != floori((_phase - delta) / 0.72):
				_zig *= -1.0
			var glitch := fmod(_phase, 0.83) < 0.07
			_sprite.position.x = randi_range(-4, 4) if glitch else 0
			_sprite.self_modulate.a = 0.45 if glitch else 0.85
			if _action_time >= 3.0:
				_action_time -= 3.0
				var shot := RaidProjectile.new()
				get_parent().add_child(shot)
				shot.damage_ratio = 0.03
				shot.launch(self)
		Species.FIREWALL:
			position.x += _direction * 32.0 * delta
			position.y = 87.0 + 23.0 * sin(_phase * 1.4)
			if _action_time >= 6.0:
				_action_time -= 6.0
				FirewallWallPiece.build_wall(get_parent(), position + Vector2.DOWN * 46)
	if position.x >= 574 or position.x <= 66:
		_direction = -1.0 if position.x >= 574 else 1.0


func _draw() -> void:
	draw_rect(Rect2(-13, -18, 26, 4), Color("0e0e14"))
	draw_rect(Rect2(-12, -17, 24 * hp / max_hp, 2), COLORS[species])


func _squish(electric: bool, parried: bool) -> void:
	remove_from_group(SPECIAL_GROUP)
	AudioManager.play_roach_squish()
	Art.burst(get_parent(), global_position, COLORS[species], true)
	GameManager.add_xp(2.0)
	GameManager.on_roach_killed(electric, false, parried, _reward)
	queue_free()


func _synergy(point: Vector2, depth: int, visited: Dictionary) -> void:
	var spawner := get_parent() as CockroachSpawner
	if spawner == null or GameManager.boss_active or not GameManager.is_gameplay_active():
		return
	match species:
		Species.CAPACITOR:
			AudioManager.play_overcharge()
			spawner.shockwave(point, 120, COLORS[species], 0.36)
			for orb: SlopObject in get_tree().get_nodes_in_group(SlopObject.GROUP):
				if global_position.distance_squared_to(orb.global_position) <= 120 * 120:
					orb.apply_overcharge(5.0)
		Species.NULL_POINTER:
			AudioManager.play_segfault()
			_popup("SEGFAULT!", COLORS[species])
			GameManager.daemon_haste_time_left = 5.0
		Species.FIREWALL:
			AudioManager.play_kernel_panic()
			_popup("KERNEL PANIC!", COLORS[species])
			_panic(spawner, depth, visited)


func _panic(spawner: CockroachSpawner, depth: int, visited: Dictionary) -> void:
	var centers: Array[Vector2] = []
	for piece: FirewallWallPiece in get_tree().get_nodes_in_group(FirewallWallPiece.GROUP):
		centers.append(piece.global_position)
		spawner.shockwave(spawner.to_local(piece.global_position), 42, COLORS[species], 0.3)
		piece.destroy()
	if depth >= Targets.MAX_DEPTH or centers.is_empty():
		return
	var power := GameManager.get_current_orb_base_hp() * 0.5
	for group in [SlopObject.GROUP, CodeBlock.GROUP, GROUP]:
		for target: Node2D in get_tree().get_nodes_in_group(group):
			for center in centers:
				if center.distance_squared_to(target.global_position) <= 42 * 42:
					Targets.hit(target, power, center, depth + 1, visited)
					if not is_inside_tree():
						return
					break
