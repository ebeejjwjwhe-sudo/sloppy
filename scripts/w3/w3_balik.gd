class_name W3Balik
extends W3Prey
## Şelaleden inen dosya. Yüzdesi doldukça değerlenir; %100 olunca yere iner ve içi boş çıkar.
## Bıçak onu yukarı sektirir: havada tutup son anda kesmek en çok kazandırır.

const DROP := 46.0

## KAVGA kazananı bir kez bu kadara dolar.
const FILLED := 0.9

var _side := 0.0
var _filled := 0.0


func _born() -> void:
	face = [-1, 1].pick_random()
	vel.y = DROP


func share() -> float:
	var top := room.data.area.position.y + 22.0
	return clampf((position.y - top) / (room.data.floor_y() - 26.0 - top), _filled, 1.0)


func _won(_loser: W3Prey) -> void:
	_filled = FILLED


func calm() -> void:
	super()
	_filled = 0.0


func deed() -> float:
	var k := share()
	return (0.3 + (1.5 + 1.2 * game.progress.board_gain("selale", 1)) * k * k) * (1.6 if k > 0.86 else 1.0)


func _think(delta: float) -> void:
	var fall := DROP * (0.62 if kind == "film" else 1.0) / (1.0 + game.progress.board_gain("selale", 2))
	vel.y = move_toward(vel.y, fall, 420.0 * delta)
	if kind == "korsan":
		_side = 92.0 * cos(age * 2.6)
	else:
		_side = 12.0 * sin(age * 2.0)
	vel.x = move_toward(vel.x, _side, 380.0 * delta)
	position += vel * delta
	var span := room.span()
	position.x = clampf(position.x, span.x + 90.0, span.y - 20.0)
	position.y = maxf(position.y, room.data.area.position.y + 22.0)
	if kind == "korsan" and absf(vel.x) > 20.0:
		face = 1 if vel.x > 0.0 else -1
	if grow > 0.5:
		_bump(0.8 + grow)
	if share() >= 1.0:
		game.fx.burst(position, Color("bfe8ff"), 9, 90.0, Vector2(0, -90))
		if room.has_player():
			game.fx.word(position - Vector2(0, 14), "%100. İÇİ BOŞ", RetroUI.TEXT_DIM, 8)
		room.lose(self)
		return
	if not game.quiet:
		W3Art.show_frame(body, 6 if _flash > 0.0 or _squash > 0.5 else int(age * 9.0) % 6)
		body.rotation = clampf(vel.y * 0.004, -0.7, 0.35) * face


func _on_hurt(_amount: float, way: Vector2) -> void:
	vel.y = minf(vel.y, -70.0) - 85.0 * maxf(0.3, -way.y) / look.weight
	game.audio.play("balik", randf_range(0.9, 1.2), 70)


func _draw() -> void:
	super()
	if ghost:
		return
	# İndirme çubuğu: ne kadar beklediğini söyler.
	var k := share()
	var spot := Vector2(-16, extent().y * 0.5 + 3)
	draw_rect(Rect2(spot - Vector2.ONE, Vector2(34, 5)), RetroUI.INK_BLACK)
	draw_rect(Rect2(spot, Vector2(32.0 * k, 3)), RetroUI.ACCENT_AMBER if k > 0.86 else Color("6fd6ff"))
	draw_string(ThemeDB.fallback_font if W3Fx.FONT == null else W3Fx.FONT, spot + Vector2(36, 5), "%%%d" % int(k * 100.0), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.TEXT_LIGHT)