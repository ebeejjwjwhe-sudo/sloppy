class_name W3Galeri
extends W3Room
## Altı Parmak Galerisi: portreler bakınca poz verir, sırtını dönünce çerçeveden sarkar. Yerde altı parmaklı bekçiler gezer.
## Tezgâhlar: 0 çerçeve tuzağı (yerdeki av donar, iki kat eder), 1 yedinci parmak (her kesişte sızar), 2 flaş (gelir; dolunca her beşinci av herkesi kör eder).

## İçeri uzaklık ve tabandan yükseklik.
const HOOKS := [[186.0, 88.0], [282.0, 104.0], [400.0, 98.0], [372.0, 152.0], [300.0, 172.0], [458.0, 116.0]]
const LEDGES := [[220.0, 66.0, 56.0], [336.0, 76.0, 108.0], [434.0, 62.0, 62.0]]
const TRAPS := [250.0, 390.0, 320.0]
const TRAP_REST := 7.0
const FLASH_EVERY := 5

## Duvardaki çiviler: {at, art, wait}
var hooks: Array[Dictionary] = []
var _trap_rest: Array[float] = [0.0, 0.0, 0.0]
var _rare := 18.0
var _cuts := 0
var _flare := 0.0


func _furnish() -> void:
	for spot: Array in HOOKS:
		hooks.append({"at": Vector2(data.inward(spot[0]), data.floor_y() - spot[1]), "art": null, "wait": randf_range(0.0, 1.6)})


func ledges() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for shelf: Array in LEDGES:
		result.append(Rect2(data.inward(shelf[0]) - shelf[1] * 0.5, data.floor_y() - shelf[2], shelf[1], 6.0))
	return result


func _spawn(delta: float) -> void:
	for hook in hooks:
		if hook.art != null and is_instance_valid(hook.art) and not hook.art.gone:
			continue
		hook.art = null
		hook.wait -= delta
		if hook.wait <= 0.0:
			hook.wait = randf_range(1.8, 3.4)
			hook.art = add_prey("portre", hook.at)
	if _spawn_left <= 0.0 and count(["alti_parmak"]) < 3:
		_spawn_left = 2.2
		add_prey("alti_parmak", Vector2(rand_x(230.0), data.floor_y()))
	if not has_player():
		return
	_rare -= delta * (1.0 + game.progress.total("nadir"))
	if _rare <= 0.0:
		_rare = randf_range(26.0, 40.0)
		var cat := add_prey("altin_kedi", Vector2(data.inward(data.area.size.x - 30.0), data.floor_y()))
		game.fx.ring(cat.center(), RetroUI.ACCENT_AMBER, 60.0, 0.5)
		game.fx.word(cat.center() - Vector2(0, 26), "ALTI BACAKLI ALTIN!", RetroUI.ACCENT_AMBER, 12, 1.2)
		game.audio.play("kedi_miyav", 1.0, 500)


func traps() -> int:
	return game.progress.board_level("galeri", 0)


func tick(delta: float) -> void:
	super(delta)
	_flare = maxf(0.0, _flare - delta * 2.4)
	for i in traps():
		_trap_rest[i] -= delta
		if _trap_rest[i] > 0.0:
			continue
		var x := data.inward(TRAPS[i])
		for item in prey:
			if item is W3El and not item.gone and absf(item.position.x - x) < 14.0 and (item as W3El).hang(2.6):
				_trap_rest[i] = TRAP_REST
				item.worth *= 2.0
				game.fx.ring(item.center(), RetroUI.ACCENT_AMBER, 34.0, 0.3)
				game.fx.word(item.center() - Vector2(0, 26), "SANAT OLDU", RetroUI.ACCENT_AMBER, 9)
				if has_player():
					game.audio.play("cit", 1.0, 200, -4.0)
				break
	if not game.quiet:
		queue_redraw()


func caught(item: W3Prey, way: Vector2) -> void:
	super(item, way)
	if game.progress.board_level("galeri", 2) < int(data.board_row(2)[4]):
		return
	_cuts += 1
	if _cuts % FLASH_EVERY == 0:
		_flash()


# Flaş: portreler sarkık kalır, bekçiler donar.
func _flash() -> void:
	_flare = 1.0
	game.audio.play("cit", 1.4, 200)
	for item in prey:
		if item is W3Portre:
			(item as W3Portre).daze(2.0)
		elif item is W3El:
			(item as W3El).hang(1.4)


# Çerçeve tuzakları ve flaşın beyazı.
func _draw() -> void:
	for i in traps():
		var foot := Vector2(data.inward(TRAPS[i]), data.floor_y())
		var ready := _trap_rest[i] <= 0.0
		var tint := RetroUI.ACCENT_AMBER if ready else RetroUI.WOOD
		var box := Rect2(foot - Vector2(25, 50), Vector2(50, 50))
		draw_rect(box.grow(1.0), RetroUI.INK_BLACK, false, 6.0)
		draw_rect(box, tint, false, 4.0)
		draw_rect(box.grow(-3.0), tint.darkened(0.4), false, 1.0)
		for corner: Vector2 in [box.position, Vector2(box.end.x, box.position.y)]:
			draw_rect(Rect2(corner - Vector2(4, 4), Vector2(8, 8)), RetroUI.INK_BLACK)
			draw_rect(Rect2(corner - Vector2(3, 3), Vector2(6, 6)), tint.lightened(0.3))
	if _flare > 0.0:
		draw_rect(data.area, Color(RetroUI.STICKER, 0.5 * _flare * _flare))
