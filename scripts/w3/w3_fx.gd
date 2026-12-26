class_name W3Fx
extends Node2D
## Bütün uçuşan şeyler: iz, kıvılcım, sayı, para, ikiye bölünen av. Oyun kuralı içermez.

const FONT := preload("res://assets/fonts/sloppy_kalin.ttf")
const CUT := "shader_type canvas_item; uniform vec2 side; uniform float edge; uniform vec4 spill : source_color; void fragment(){ vec2 f = UV / TEXTURE_PIXEL_SIZE; vec4 c = texture(TEXTURE, UV); float d = dot(f - vec2(REGION_RECT.xy + REGION_RECT.zw * .5) / TEXTURE_PIXEL_SIZE, side) - edge; if (d < 0.0) discard; if (d < 3.0 && c.a > .5) c.rgb = mix(spill.rgb, vec3(1.0), step(d, 1.0)); COLOR = c * COLOR; }"
const MOST_BITS := 260
const MOST_HALVES := 14

var game: W3Game
## Paraların uçtuğu yer; INF ise oyuncu.
var goal := Vector2.INF
## {at, vel, tint, size, life, full, fall, spin}
var bits: Array[Dictionary] = []
var rings: Array[Dictionary] = []
var trails: Array[Dictionary] = []
var words: Array[Dictionary] = []
var coins: Array[Dictionary] = []
var links: Array[Dictionary] = []
var ghosts: Array[Dictionary] = []
var halves: Array[Dictionary] = []
var _cut: Shader
var _random := RandomNumberGenerator.new()
var _time := 0.0


func _ready() -> void:
	material = W3Art.bright()
	z_index = 60
	_cut = Shader.new()
	_cut.code = CUT


func quiet() -> bool:
	return game == null or game.quiet


# ---------------------------------------------------------------- çağrılar

func burst(at: Vector2, tint: Color, count: int, speed := 130.0, lean := Vector2.ZERO, fall := 420.0) -> void:
	if quiet():
		return
	for i in mini(count, MOST_BITS - bits.size()):
		var way := Vector2.from_angle(_random.randf() * TAU) * speed * _random.randf_range(0.25, 1.0) + lean * _random.randf_range(0.4, 1.1)
		var life := _random.randf_range(0.25, 0.7)
		bits.append({"at": at, "vel": way, "tint": tint.lightened(_random.randf() * 0.35), "size": _random.randf_range(1.0, 2.7), "life": life, "full": life, "fall": fall})


func dust(at: Vector2, way := 0.0, count := 4) -> void:
	if quiet():
		return
	for i in count:
		var life := _random.randf_range(0.25, 0.5)
		bits.append({"at": at + Vector2(_random.randf_range(-6, 6), -1), "vel": Vector2(way * _random.randf_range(20, 60) + _random.randf_range(-16, 16), _random.randf_range(-34, -8)), "tint": Color(0.86, 0.84, 0.95, 0.5), "size": _random.randf_range(1.5, 3.2), "life": life, "full": life, "fall": -20.0})


func ring(at: Vector2, tint: Color, reach := 40.0, life := 0.3) -> void:
	if not quiet():
		rings.append({"at": at, "tint": tint, "reach": reach, "life": life, "full": life})


## Hilal biçimli bıçak izi.
func slash(at: Vector2, angle: float, reach: float, turn: float, tint: Color, life := 0.16) -> void:
	if not quiet():
		trails.append({"at": at, "angle": angle, "reach": reach, "turn": turn, "tint": tint, "life": life, "full": life})


func word(at: Vector2, text: String, tint: Color, size := 10, life := 0.7) -> void:
	if quiet():
		return
	if words.size() > 26:
		words.pop_front()
	words.append({"at": at + Vector2(_random.randf_range(-7, 7), 0), "vel": Vector2(_random.randf_range(-14, 14), -58), "text": text, "tint": tint, "size": size, "life": life, "full": life})


func spores(from: Vector2, to: Vector2, tint: Color) -> void:
	if not quiet():
		links.append({"from": from, "to": to, "tint": tint, "life": 0.3})


## Paralar saçılır, sonra oyuncuya uçar. Değer zaten yazılmıştır.
## voice: paraların inerken çalacağı oda sesi (boşsa ortak para sesi).
func pay(at: Vector2, sheet: String, count: int, voice := "") -> void:
	if quiet():
		return
	for i in mini(count, 40 - coins.size()):
		coins.append({"at": at, "vel": Vector2(_random.randf_range(-90, 90), _random.randf_range(-190, -70)), "sheet": sheet, "voice": voice, "age": -_random.randf_range(0.0, 0.12), "phase": _random.randf() * 4.0})


## Av bıçağın yönünde ikiye bölünür.
func split(body: Sprite2D, angle: float, spill: Color) -> void:
	if quiet() or body == null or body.texture == null:
		return
	if halves.size() >= MOST_HALVES:
		(halves.pop_front().node as Node).queue_free()
	for way: float in [-1.0, 1.0]:
		var piece := Sprite2D.new()
		piece.texture = body.texture
		piece.hframes = body.hframes
		piece.frame = body.frame
		piece.flip_h = body.flip_h
		piece.global_transform = body.global_transform
		piece.show_behind_parent = true
		var paint := ShaderMaterial.new()
		paint.shader = _cut
		var normal := Vector2.from_angle(angle + PI * 0.5) * way
		if body.global_scale.x < 0.0:
			normal.x = -normal.x
		paint.set_shader_parameter("side", normal)
		paint.set_shader_parameter("edge", 0.0)
		paint.set_shader_parameter("spill", spill)
		piece.material = paint
		add_child(piece)
		halves.append({"node": piece, "vel": Vector2.from_angle(angle) * 60.0 + Vector2.from_angle(angle + PI * 0.5) * way * 70.0 + Vector2(0, -80), "spin": way * _random.randf_range(2.0, 6.0), "life": 0.6})


func clear() -> void:
	for list: Array in [bits, rings, trails, words, coins, links]:
		list.clear()


# ---------------------------------------------------------------- adım ve çizim

func tick(delta: float) -> void:
	_time += delta
	_age(rings, delta)
	_age(trails, delta)
	_age(links, delta)
	for i in range(bits.size() - 1, -1, -1):
		var bit := bits[i]
		bit.life -= delta
		if bit.life <= 0.0:
			bits.remove_at(i)
			continue
		bit.vel.y += bit.fall * delta
		bit.at += bit.vel * delta
	for i in range(words.size() - 1, -1, -1):
		var item := words[i]
		item.life -= delta
		if item.life <= 0.0:
			words.remove_at(i)
			continue
		item.vel *= exp(-3.5 * delta)
		item.at += item.vel * delta
	for i in range(coins.size() - 1, -1, -1):
		var coin := coins[i]
		coin.age += delta
		if coin.age < 0.34:
			coin.vel.y += 620.0 * delta
			coin.at += coin.vel * delta
			continue
		var home: Vector2 = game.player.center() if goal == Vector2.INF else goal
		coin.at = coin.at.move_toward(home, (120.0 + 900.0 * (coin.age - 0.34)) * delta)
		if coin.at.distance_to(home) < 8.0 or coin.age > 1.6:
			coins.remove_at(i)
			game.audio.coin(coin.voice)
	for i in range(halves.size() - 1, -1, -1):
		var half := halves[i]
		half.life -= delta
		var node: Sprite2D = half.node
		if half.life <= 0.0:
			node.queue_free()
			halves.remove_at(i)
			continue
		half.vel.y += 520.0 * delta
		node.position += half.vel * delta
		node.rotation += half.spin * delta
		node.modulate.a = minf(1.0, half.life / 0.25)
	queue_redraw()


func _age(list: Array[Dictionary], delta: float) -> void:
	for i in range(list.size() - 1, -1, -1):
		list[i].life -= delta
		if list[i].life <= 0.0:
			list.remove_at(i)


func _draw() -> void:
	for bit in bits:
		var k: float = bit.life / bit.full
		var size: float = bit.size * (0.4 + 0.6 * k)
		draw_rect(Rect2(bit.at - Vector2.ONE * size * 0.5, Vector2.ONE * size), Color(bit.tint, bit.tint.a * minf(1.0, k * 2.0)))
	for item in rings:
		var t: float = 1.0 - item.life / item.full
		draw_arc(item.at, item.reach * (0.25 + 0.75 * sqrt(t)), 0, TAU, 30, Color(item.tint, 1.0 - t), 3.0 * (1.0 - t) + 0.7)
	for item in trails:
		_draw_slash(item)
	for item in links:
		var bend: Vector2 = (item.from + item.to) * 0.5 + Vector2(0, -16)
		for i in 8:
			var t := i / 7.0
			var spot: Vector2 = item.from.lerp(bend, t).lerp(bend.lerp(item.to, t), t)
			draw_rect(Rect2(spot - Vector2.ONE, Vector2(2, 2)), Color(item.tint, item.life / 0.3))
	for coin in coins:
		W3Art.stamp(self, coin.sheet, int(_time * 14.0 + coin.phase) % 4, coin.at, W3Art.PX)
	for item in words:
		var k: float = item.life / item.full
		var grow := 1.0 + 0.5 * maxf(0.0, k - 0.8) / 0.2
		var size := int(item.size * grow)
		var wide := FONT.get_string_size(item.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var spot: Vector2 = (item.at - Vector2(wide * 0.5, 0)).round()
		var alpha := minf(1.0, k * 3.0)
		draw_string_outline(FONT, spot, item.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, Color(RetroUI.INK_BLACK, alpha))
		draw_string(FONT, spot, item.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(item.tint, alpha))


# İz, bıçağın döndüğü yönde incelen bir hilaldir; iç kenarı beyaz.
func _draw_slash(item: Dictionary) -> void:
	var t: float = 1.0 - item.life / item.full
	var reach: float = item.reach
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var hot := PackedVector2Array()
	for i in 15:
		var k := i / 14.0
		var a: float = item.angle + (k - 0.5) * 2.5 * item.turn
		var thick := sin(k * PI) * pow(k, 0.6) * reach * 0.5 * (1.0 - t)
		var far := reach * (0.94 + 0.12 * t)
		var way := Vector2.from_angle(a)
		outer.append(item.at + way * far)
		inner.append(item.at + way * (far - thick - 0.6))
		hot.append(item.at + way * (far - thick * 0.45 - 0.3))
	inner.reverse()
	hot.reverse()
	var alpha := 1.0 - t * t
	draw_colored_polygon(outer + inner, Color(item.tint, 0.75 * alpha))
	draw_colored_polygon(outer + hot, Color(1, 1, 1, 0.95 * alpha))