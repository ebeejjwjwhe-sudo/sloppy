class_name W3Portre
extends W3Prey
## Duvardaki portre. Yüzüne bakarsan poz verir: kalın çerçeve bıçağın yarısını yer. Sırtını dönünce sarkıp yakana uzanır.
## Sarkarken kesilen 2.5 kat eder.

const SIGHT := 270.0
const STRETCH := 46.0

var home := Vector2.ZERO
## 0 = tablonun içinde, 1 = iyice sarkmış.
var lean := 0.0
var _dazed := 0.0


func _born() -> void:
	home = position


## Flaş: gözü kamaşan portre içeri kaçamaz.
func daze(seconds: float) -> void:
	_dazed = maxf(_dazed, seconds)


func out() -> bool:
	return lean > 0.55


func deed() -> float:
	return 2.5 if out() else 1.0


func weak_spot() -> Rect2:
	return Rect2(center() + Vector2(face * 6.0 - 8.0, -14.0), Vector2(16, 16)) if out() else Rect2()


func weak_bonus() -> float:
	return 1.6


func hurt(amount: float, way: Vector2, power := 1.0) -> void:
	super(amount * (1.0 if out() else 0.5), way, power)


# Çerçeveyle kapışır. Kavgadayken sarkmış sayılmaz: 2.5 kat yalnız kazananın sersemliğinde açılır.
func _wrestle(delta: float) -> void:
	lean = 0.0
	_dazed = 0.0
	super(delta)


func _won(_loser: W3Prey) -> void:
	daze(0.8)


func _think(delta: float) -> void:
	_dazed -= delta
	var gap := player_gap()
	var near := gap.x != INF and gap.length() < SIGHT
	var stared := near and signf(-gap.x) == float(game.player.face)
	if _dazed > 0.0:
		lean = move_toward(lean, 1.0, delta * 6.0)
	elif stared or not near:
		lean = move_toward(lean, 0.0, delta * 1.5)
	else:
		if lean == 0.0 and gap.length() < 150.0:
			game.audio.play("portre_homur", randf_range(0.9, 1.15), 700)
		lean = move_toward(lean, 1.0, delta * 0.85)
	vel = vel.lerp(Vector2.ZERO, minf(1.0, delta * 8.0))
	var reach := gap.normalized() * STRETCH * lean if near and _dazed <= 0.0 else Vector2.ZERO
	position = position.lerp(home + reach, minf(1.0, delta * 5.0)) + vel * delta
	if out() and _dazed <= 0.0 and _bump(0.8 + grow):
		lean = 0.0
	if game.quiet:
		return
	if near:
		face = 1 if gap.x > 0.0 else -1
	W3Art.show_frame(body, 6 if _flash > 0.0 or _squash > 0.5 else (int(age * 1.3) % 2 if lean < 0.12 else 2 + mini(3, int(lean * 4.0))))
	body.rotation = 0.05 * sin(age * 1.7) * (1.0 - lean)


func _on_hurt(_amount: float, _way: Vector2) -> void:
	lean = maxf(0.0, lean - 0.25)
	if game.progress.board_level("galeri", 1) > 0:
		room.tip(self, 0.12 * game.progress.board_level("galeri", 1))


func die(way: Vector2) -> void:
	if not gone:
		game.audio.play("portre_ol", randf_range(0.92, 1.1), 90)
	super(way)


# Çiviye bağlı ip: sarksa da nereye ait olduğu görünür.
func _draw() -> void:
	draw_line(home - position - Vector2(0, 30), Vector2(0, -20), RetroUI.WOOD, 1.5)
	draw_rect(Rect2(home - position - Vector2(2, 32), Vector2(4, 4)), RetroUI.PENCIL)
	super()
