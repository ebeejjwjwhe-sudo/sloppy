extends Node2D
## Boss'un canı %10'a inince gelen iki özel korumadan biri. Yaşadıkları sürece Boss'a vurulamaz.
## Her birinin tek hareketi vardır; çizimleri guardian sayfasında satır satırdır (sürüm x 2 + sıra).

const Art := preload("res://scripts/pixel_art.gd")
const GROUP := &"boss_guards"
const CREW := [
	[["KAPICI KAZIM", "mop", "MERDIVEN SILINDI, BASMA!"], ["TERLIKCI NERMIN TEYZE", "slipper", "GEL BURAYA!"]],
	[["IK CANAVARI NURTEN", "stamp", "ISTEN CIKARILDIN!"], ["AVUKAT BUGRA", "contract", "SOZLESMEYI OKUDUN MU?"]],
	[["KEYGEN KEMAL", "keygen", "SERIAL: 1234-VIRUS"], ["TOOLBAR TUNCAY", "toolbar", "BENI DE KURDUN!"]],
	[["TELLAK ZEKI", "scrub", "KESE ZAMANI!"], ["KOPUKCU SABRI", "foam", "KOPUGU SEV!"]],
	[["ROBOT SUPURGE RECEP", "vacuum", "HARITA CIKARILIYOR..."], ["AKILLI TOSTCU TAHSIN", "toast", "TOSTUN HAZIR!"]],
]
const HEALTH := 0.03
const HIT_RADIUS := 27.0
const DROP := 0.5
const WINDUP := 0.4
const LANE_TINT := Color("ffb02e")

var boss: BossCockroach
var side := 1
var title := ""
var max_hp := 1.0
var hp := 1.0
var _move := ""
var _line := ""
var _row := 0
var _age := 0.0
var _wait := 1.0
var _hurt := 0.0
var _say := 0.0
var _charge := {}


## which: 0 soldaki, 1 sağdaki.
func setup(source: BossCockroach, which: int) -> void:
	var kit: Array = CREW[BossCockroach.version()][which]
	boss = source
	side = -1 if which == 0 else 1
	title = kit[0]
	_move = kit[1]
	_line = kit[2]
	_row = BossCockroach.version() * 2 + which
	# Nurten ile Bugra'nın ortak numarası görülebilsin diye ömürleri uzun; numara ikisinden %70 götürür.
	max_hp = source.max_hp * HEALTH * (1.5 if source.act != null else 1.0)
	hp = max_hp
	_wait = 0.9 + 0.8 * which
	z_index = 6
	position = Vector2(320 + side * 150, -40)
	add_to_group(GROUP)
	add_to_group(&"cursor_boss")
	add_to_group(&"boss_targets")


static func names(row: int) -> PackedStringArray:
	return PackedStringArray([CREW[row][0][0], CREW[row][1][0]])


func hp_ratio() -> float:
	return hp / max_hp


func can_take_damage() -> bool:
	return GameManager.boss_active and hp > 0.0 and _age >= DROP and not GameManager.boss_cinematic and not is_queued_for_deletion()


func take_damage(amount: float, bot := false, electric := false, parry := false) -> void:
	if not can_take_damage():
		return
	hp = maxf(0.0, hp - amount)
	_hurt = 0.14
	if not bot and not electric and not parry:
		AudioManager.play_hit()
		Art.burst(get_parent(), global_position, Color("ffd43b"), false, 6)
	if hp <= 0.0:
		die()


## Canı ne olursa olsun, gösteri sürerken de öldürür.
func die() -> void:
	hp = 0.0
	queue_free()
	Art.burst(get_parent(), global_position, Color.GOLD, true)
	Art.burst(get_parent(), global_position + Vector2(0, -16), Color("ff3749"), true)
	GameManager.request_screen_shake.emit(8.0, 0.3)
	AudioManager.play_end_task_slam()
	boss.guard_down(self)


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	if not is_instance_valid(boss) or not GameManager.boss_active:
		queue_free()
		return
	queue_redraw()
	var before := _age
	_age += delta
	_hurt = maxf(0.0, _hurt - delta)
	_say = maxf(0.0, _say - delta)
	var post := Vector2(clampf(boss.position.x + side * 112.0, 50.0, 590.0), clampf(boss.position.y + 34.0, 100.0, 230.0) + sin(_age * 3.0 + side) * 9.0)
	if _age < DROP:
		position = Vector2(320 + side * 150, lerpf(-40.0, 170.0, pow(_age / DROP, 2.0)))
		return
	if before < DROP:
		Art.burst(get_parent(), global_position + Vector2(0, 20), Color("cdbb9a"), true)
		GameManager.request_screen_shake.emit(7.0, 0.2)
		AudioManager.play_end_task_slam()
	if GameManager.boss_cinematic:
		return
	if not _charge.is_empty():
		_charge.age += delta
		var t := clampf(_charge.age / 0.75, 0.0, 1.0)
		position = (_charge.from as Vector2).lerp(_charge.to, t * t)
		if t >= 1.0:
			_charge = {}
		return
	position = position.move_toward(post, 130.0 * delta)
	_wait -= delta
	if _wait <= 0.0:
		_wait = 2.7
		_say = 1.3
		_act()


func _hazard(kind: BossHazard.Kind, point: Vector2, delay := 0.0) -> BossHazard:
	var hazard := BossHazard.new()
	hazard.setup(kind, boss, point, delay)
	hazard.hurt = 0.08
	hazard.warn = 0.75
	get_parent().add_child(hazard)
	return hazard


# Nişan alıp kilitlenen ince şerit.
func _lane(point: Vector2, angle: float, half: float, words: String, delay := 0.0) -> void:
	var lane := _hazard(BossHazard.Kind.LANE, point, delay)
	lane.angle = angle
	lane.radius = half
	lane.caption = words
	lane.tint = LANE_TINT
	lane.live = 0.25


func _act() -> void:
	# Damga ve sözleşme boss_cevdet.gd'de yürür.
	if boss.act != null:
		return
	AudioManager.play_sniper_charge()
	var aim := boss.aim_point()
	match _move:
		"mop":
			for i in 2:
				var wave := _hazard(BossHazard.Kind.ROLLER, aim, 0.45 * i)
				wave.velocity = Vector2(420.0 * (1.0 if i == 0 else -1.0), 0)
				wave.track = 0.5
				wave.prop = 2
				wave.tint = Color("6fd0ff")
		"slipper":
			_lane(aim, position.angle_to_point(aim), 15.0, "")
			_lane(position, position.angle_to_point(aim) + 0.35, 15.0, "", 0.3)
		"stamp":
			var seal := _hazard(BossHazard.Kind.BLAST, aim)
			seal.radius = 74.0
			seal.track = 0.5
			seal.warn = 0.9
			seal.caption = "KOVULDUN"
		"contract":
			for i in 3:
				_lane(aim + Vector2((i - 1) * 88, 0), 1.15, 13.0, "MADDE %d" % (i + 1), 0.16 * i)
		"keygen":
			for i in 2:
				var bug := _hazard(BossHazard.Kind.SEEKER, position + Vector2(i * 30 - 15, 0), 0.25 * i)
				bug.spin = 135.0
				bug.tint = Color("7dffa0")
		"toolbar":
			_lane(aim, 0.0, 27.0, "ARAMA CUBUGU KURULDU")
		"scrub":
			var way := Vector2.from_angle(randf() * TAU)
			for i in 4:
				var rub := _hazard(BossHazard.Kind.BLAST, aim + way * (i - 1) * 58.0, 0.13 * i)
				rub.radius = 35.0
				rub.tint = Color("f08bb0")
		"foam":
			var ring := _hazard(BossHazard.Kind.RING, position)
			ring.spin = 165.0
			ring.gap = position.angle_to_point(aim) + randf_range(-0.9, 0.9)
			ring.gap_half = 0.55
			ring.tint = Color("bfe6f2")
		"vacuum":
			_charge = {"from": position, "to": aim, "age": 0.0}
			_hazard(BossHazard.Kind.BLAST, aim).radius = 58.0
		"toast":
			for i in 5:
				var slice := _hazard(BossHazard.Kind.BLAST, aim + (Vector2.ZERO if i == 0 else Vector2.from_angle(PI / 4 + i * PI / 2) * 66.0), 0.0 if i == 0 else 0.4)
				slice.radius = 32.0
				slice.tint = Color("ef8432")


func _draw() -> void:
	CastArt.shadow(self, 32, 44)
	var pose := int(_age * 3.0) % 2
	if _hurt > 0.0:
		pose = 3
	elif _wait < WINDUP or not _charge.is_empty() or _age < DROP:
		pose = 2
	var hop := absf(sin(_age * 5.0)) * 3.0
	draw_set_transform(Vector2(0, -hop), 0.05 * sin(_age * 4.0), Vector2.ONE * (1.0 + (0.12 if pose == 2 else 0.0)))
	CastArt.stamp(self, "guardian", pose, _row, 0.8, Color(3, 3, 3) if _hurt > 0.07 else Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	if _age < DROP:
		return
	draw_rect(Rect2(-24, 36, 48, 6), RetroUI.INK_BLACK)
	draw_rect(Rect2(-23, 37, 46 * hp_ratio(), 4), Color("ff3749"))
	var font := ThemeDB.fallback_font
	draw_string_outline(font, Vector2(-90, 52), title, HORIZONTAL_ALIGNMENT_CENTER, 180, 8, 4, RetroUI.INK_BLACK)
	draw_string(font, Vector2(-90, 52), title, HORIZONTAL_ALIGNMENT_CENTER, 180, 8, Color.WHITE)
	RetroUI.draw_bubble(self, Vector2(0, -32), _line if _say > 0.0 else "")
