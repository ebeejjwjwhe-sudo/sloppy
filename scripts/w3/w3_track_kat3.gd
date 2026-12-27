class_name W3TrackKat3
extends W3TrackEk
## Resimlerim. Alışveriş, tur, para, kayıt ve kopyalar üst sınıfta kalır.
## Tırnak ve avuç yukarıyı ya da zıplamayı basılı tutunca çalışır; yanına gelince tuşu yazar. Parmak Disket'i duvardan geçiremez.

const BRUSH := 148.0
const PULL := 304.0
const ART := preload("res://scripts/w3/w3_resimler.gd")

var nails: Array[Array] = []
var hands: Array[Array] = []
var erasers: Array[Rect2] = []
var stains: Array[Rect2] = []
var paper: Rect2
var grip: int = -1
var charged: bool = false
## Tutulabilecek bir parça yakında mı (tuş ipucu için).
var near_piece := false
var nail: int = -1
var pen: float = 0.0
var up_next: bool = true
var erasing: bool = false
var painting: bool = false
var _trail: PackedVector2Array = []


func _build() -> void:
	super._build()
	for part: Array in info.parts:
		match part[0]:
			"tirnak":
				nails.append(part)
			"citlat":
				hands.append(part)
			"tuval", "silgi", "leke":
				var box := slab(part[1], part[2] + part[4], part[3], part[4])
				match part[0]:
					"tuval":
						paper = box
					"silgi":
						erasers.append(box)
					"leke":
						stains.append(box)
	if not game.quiet:
		# Sahnedeki eski pist çiziminin arka planıyla tabelaları arasında.
		z_index = -14
		material = W3Art.bright()
		ART.decorate(self)


func _clear() -> void:
	super._clear()
	_let_go()


func _let_go() -> void:
	near_piece = false
	grip = -1
	charged = false
	nail = -1
	pen = 0.0
	up_next = true
	erasing = false
	painting = false
	_trail.clear()


func fail() -> void:
	_let_go()
	super.fail()


func carry() -> void:
	if can_carry():
		_let_go()
	super.carry()


## Tuvalde fırça tutar: kart orada işlemez.
func delete_dll(me: W3PlayerKat4) -> bool:
	if painting:
		return false
	if super.delete_dll(me):
		_let_go()
		return true
	return false


func move(delta: float) -> void:
	super.move(delta)
	var me := game.player
	if not running:
		return
	painting = paper.has_point(me.center())
	if painting:
		var rub := false
		for box in erasers:
			if box.has_point(me.center()):
				rub = true
				break
		# İlk değdiğinde tek kez düzelt. İçinde kalan yeniden çizgi çekebilsin.
		if rub and not erasing:
			pen = 0.0
			me._dash_rest = 0.0
			me._spare = me.spares()
			game.audio.play("silgi", 1.1)
			game.fx.ring(me.center(), RetroUI.STICKER, 22.0, 0.2)
		erasing = rub
		if me.is_dashing() or (me.dash_pressed and me._dash_rest <= delta):
			pen = 0.0
	else:
		erasing = false
		pen = 0.0
		up_next = true
	if me.is_dashing() or me.dash_pressed and me._dash_rest <= delta:
		grip = -1
		nail = -1
		charged = false
	if not game.quiet:
		if painting:
			_trail.append(me.center())
			if _trail.size() > 28:
				_trail.remove_at(0)
		queue_redraw()


## W3PlayerKat3 koşarken sorar. INF normal düşüş demektir.
func stroke(me: W3PlayerKat3, delta: float) -> float:
	if not running:
		return INF
	if painting:
		if me.climb < 0.0 and me._earned("cirt"):
			var pull := me.ceiling_speed(delta)
			if is_finite(pull):
				pen = 0.0
				up_next = false
				return pull
		if me.jump_pressed:
			pen = -BRUSH if up_next and me.climb <= 0.0 else BRUSH
			up_next = pen > 0.0
			game.audio.play("firca_yukari" if pen < 0.0 else "firca_asagi", randf_range(0.95, 1.06))
			game.fx.ring(me.center(), RetroUI.SHIELD_BLUE, 18.0, 0.18)
		return pen
	var a := along(me.position.x)
	var v := over(me.position.y)
	var was := nail
	nail = -1
	var hold := me.climb < 0.0 or me.jump_held
	near_piece = false
	if grip >= 0:
		var hand := hands[grip]
		if not hold:
			grip = -1
			if charged:
				me.bounce(hand[4])
				me._buffer = 0.0
				game.audio.play("cit")
				game.fx.word(me.center(), "ÇIT!", RetroUI.ACCENT_AMBER, 13)
			charged = false
			return INF
		# El kapanırken merkeze toplar, dolduktan sonra istediğin kadar bekler.
		me.vel.x = clampf((spot(hand[1], 0).x - me.position.x) / delta, -186.0, 186.0)
		if not charged and absf(hand[2] - v) < 4.0:
			charged = true
			game.fx.word(me.center(), "BIRAK!", RetroUI.ACCENT_GREEN, 10)
			game.audio.play("birak")
		return clampf((v - hand[2]) / delta, -PULL, PULL)
	for i in hands.size():
		var hand := hands[i]
		if absf(a - hand[1]) <= hand[3] and absf(v - hand[2]) < 70.0:
			near_piece = true
	for bar: Array in nails:
		var share: float = (a - bar[1]) / bar[3]
		if share > -0.1 and share < 0.95 and absf(bar[2] + bar[4] * share - v) < bar[5] + 30.0:
			near_piece = true
	if not hold:
		return INF
	for i in hands.size():
		var hand := hands[i]
		if absf(a - hand[1]) <= hand[3] * 0.5 and v >= hand[2] - 58.0 and v <= hand[2] + 22.0 and me.vel.y >= -PULL:
			grip = i
			charged = false
			game.audio.play("avuc")
			return clampf((v - hand[2]) / delta, -PULL, PULL)
	for i in nails.size():
		var bar := nails[i]
		var t: float = (a - bar[1]) / bar[3]
		if t < 0.0 or t > 1.0:
			continue
		var gap: float = bar[2] + bar[4] * t - v
		if gap < -38.0 or gap > bar[5]:
			continue
		nail = i
		if was != i:
			game.audio.play("tirnak")
		if absf(gap) < 4.0:
			me._spare = me.spares()
		return clampf(-gap / delta, -PULL, PULL)
	return INF


func touch(delta: float) -> void:
	var me := game.player
	if running:
		for stain in stains:
			# Taşan mürekkep süs. Sadece kırmızı göbek leke bırakır.
			if me.box().grow(-2.0).intersects(stain.grow(-2.0)):
				game.audio.play("islak_boya")
				fail()
				return
		if over(me.position.y) <= info.pit + 6.0:
			fail()
			return
	super.touch(delta)


func _draw() -> void:
	super._draw()
	if game == null or game.quiet or not running:
		return
	var me := game.player
	if nail >= 0:
		var bar := nails[nail]
		var v: float = bar[2] + bar[4] * (along(me.position.x) - bar[1]) / bar[3]
		var tip := Vector2(me.position.x, spot(0, v + 38.0).y)
		draw_line(tip, me.center(), RetroUI.STICKER, 2.0)
		draw_rect(Rect2(tip - Vector2(6, 3), Vector2(12, 5)), RetroUI.SHIELD_BLUE)
	if near_piece and nail < 0 and grip < 0:
		var words := "[%s] BASILI TUT" % W3Lines.key_name("w3_up")
		var wide := W3Fx.FONT.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		var at := me.position + Vector2(-wide * 0.5, -52)
		draw_string_outline(W3Fx.FONT, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 4, RetroUI.INK_BLACK)
		draw_string(W3Fx.FONT, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, RetroUI.ACCENT_GREEN)
	if grip >= 0:
		draw_arc(me.center(), 26.0, clock * 4.0, clock * 4.0 + (TAU if charged else PI), 24, RetroUI.ACCENT_GREEN if charged else RetroUI.ACCENT_AMBER, 2.0)
	if painting:
		if _trail.size() > 1:
			draw_polyline(_trail, Color(RetroUI.SHIELD_BLUE, 0.75), 3.0)
		var tip := me.center() + Vector2(16 * me.face, -16 if up_next else 16)
		for way: int in [-1, 1]:
			draw_line(tip, tip + Vector2(way * 4, 5 if up_next else -5), RetroUI.STICKER, 2.0)
