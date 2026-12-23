class_name BaseZone
extends Node2D

const Art := preload("res://scripts/pixel_art.gd")
const CONTACT := Rect2(280, 318, 80, 36)
const CENTER := Vector2(320, 342)
const RADIUS := 62.0
## Skinsiz priz; o da göz kırpar ve ışıkları yanıp söner.
const PLAIN := "res://assets/sprites/skins/base/anim_uclu_priz.png"
var _danger := false
var _cooldown := 0.0
var _phase := 0.0
var _flash := 0
var _impact_delay := 0.0
var _shock := 0.0
var _beat := -1


static func contact_point(origin: Vector2) -> Vector2:
	if origin.y > 235 and absf(origin.x - CONTACT.get_center().x) > 40:
		return Vector2(280 if origin.x < 320 else 359, randf_range(318, 330))
	return Vector2(randf_range(280, 359), CONTACT.position.y)


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	GameManager.skin_equipped.connect(_skin.unbind(2))
	GameManager.progress_restored.connect(_skin)
	_skin()
	GameManager.base_damaged.connect(_impact)
	GameManager.run_started.connect(_reset)
	GameManager.progress_restored.connect(_reset)
	GameManager.run_ended.connect(_reset.unbind(1))


func _skin() -> void:
	_beat = -1
	queue_redraw()


func _strip() -> Texture2D:
	var skin := SkinCatalog.worn("power_strip")
	if skin != null:
		return SkinCatalog.icon(skin)
	return Art.cut(PLAIN, Rect2i(96 * SkinCatalog.beat(), 0, 96, 48))


func _reset() -> void:
	_danger = false
	_flash = 0
	_shock = 0
	_cooldown = 0
	_impact_delay = 0
	queue_redraw()


func _impact(broken: bool) -> void:
	if broken:
		_shock = 0.38
	if _impact_delay > 0 and not broken:
		return
	_impact_delay = 0.28
	_flash = 3
	Art.burst(self, global_position + Vector2(randf_range(-28, 28), -16), Color.GOLD)
	queue_redraw()


func _process(delta: float) -> void:
	if _beat != SkinCatalog.beat():
		_beat = SkinCatalog.beat()
		queue_redraw()
	if not GameManager.is_gameplay_active():
		return
	var previous := _phase
	_phase += delta
	match GameManager.equipped_skins.power_strip:
		"pasli_priz":
			if int(previous / 2.7) != int(_phase / 2.7):
				Art.burst(self, global_position + Vector2(-18, -7), Color.YELLOW, false, 2)
		"altin_priz":
			if int(previous * 2) != int(_phase * 2):
				Art.burst(self, global_position + Vector2(26 * sin(_phase * 4), -9), Color.GOLD, false, 2)
		"tost_priz":
			if int(previous / 1.8) != int(_phase / 1.8):
				Art.burst(self, global_position + Vector2(randi_range(-1, 1) * 19 - 7, -24), Color("d5dae6"), false, 3)
	_cooldown -= delta
	_impact_delay -= delta
	_shock = maxf(0, _shock - delta)
	_danger = false
	for bug: Cockroach in get_tree().get_nodes_in_group(Cockroach.GROUP):
		if bug.can_take_damage() and global_position.distance_to(bug.global_position) <= RADIUS:
			_danger = true
			break
	if not _danger:
		for bullet: RaidProjectile in get_tree().get_nodes_in_group(&"raid_bullets"):
			if bullet.incoming() and global_position.distance_to(bullet.global_position) <= RADIUS:
				_danger = true
				break
	if _danger and _cooldown <= 0:
		AudioManager.play_base_warning()
		_cooldown = 1.5
	queue_redraw()


func _draw() -> void:
	var tint := Color("61ffd940")
	if _danger:
		tint = Color(1, 0.23, 0.09, 0.65 + 0.3 * sin(_phase * 10))
	for i in 32:
		var a := i * TAU / 32
		draw_arc(Vector2.ZERO, RADIUS, a, a + 0.12, 4, tint, 2)
		if i % 4 == 0:
			draw_rect(Rect2((Vector2.from_angle(a) * RADIUS).round() - Vector2(2, 2), Vector2(4, 4)), tint)
	draw_set_transform(Vector2(0, -4), 0.0, Vector2.ONE * 0.88)
	draw_texture(_strip(), Vector2(-48, -24), Color(25, 25, 25) if _flash > 0 else Color.WHITE)
	if GameManager.equipped_skins.power_strip == "ups_prizi":
		draw_rect(Rect2(29, 2, 5, 3), Color.GREEN if sin(_phase * 6) > 0 else Color.ORANGE)
	if _flash > 0:
		_flash -= 1
	elif _danger:
		for x in [-46, 42]:
			for y in [-11, -1, 9]:
				draw_rect(Rect2(x, y, 4, 3), Color("ff303e"))
	draw_set_transform(Vector2.ZERO)
	if _shock > 0:
		for i in 96:
			var p := Vector2.from_angle(i * TAU / 96) * (92 - 170 * _shock)
			draw_rect(Rect2(p.round(), Vector2(4, 4)), Color(0.22, 0.72, 1, _shock / 0.38))
