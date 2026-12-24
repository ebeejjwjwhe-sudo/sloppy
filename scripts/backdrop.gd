class_name Backdrop
extends Node2D
## Oyuncunun bedava değiştirdiği arkaplanlar. Yeni arkaplan = TITLES satırı + listeye adı + `_still_<ad>` ve `_live_<ad>`.
## Durgun katman bir kez, canlı katman saniyede 20 kez çizilir. Seçim SettingsManager'da `backdrop_w1` / `backdrop_2` olarak durur.

const SHARED: Array[String] = ["tepe", "uzay", "akvaryum", "kod", "mahalle", "dalga", "mavi", "kar",
	"cay", "lav", "dvd", "tahta", "yagmur", "metro", "balon", "orman", "anten", "masaustu"]
const BIOMES: Array[String] = ["hurdalik", "bataklik", "sehir", "col", "tapinak"]
const TITLES := {
	"masa": "KAFE MASASI", "diyar": "DİYARA GÖRE", "hurdalik": "HURDALIK", "bataklik": "BATAKLIK",
	"sehir": "ŞEHİR", "col": "ÇÖL", "tapinak": "TAPINAK", "tepe": "STOK TEPELER", "uzay": "KORSAN UZAY",
	"akvaryum": "AKVARYUM", "kod": "KOD YAĞMURU", "mahalle": "MAHALLE", "dalga": "DALGA 1984",
	"mavi": "MAVİ EKRAN", "kar": "KARLI GECE", "cay": "ÇAY OCAĞI", "lav": "LAV LAMBASI", "dvd": "DVD BEKLEME",
	"tahta": "KARA TAHTA", "yagmur": "YAĞMURLU CAM", "metro": "SON METRO", "balon": "BALONLAR",
	"orman": "ATEŞBÖCEĞİ", "anten": "YAYIN YOK", "masaustu": "MASAÜSTÜ",
}
const SKIES := {
	"tepe": ["3f6fa6", "6f9fc0", "a9c6c4"], "uzay": ["0b0a1e", "1a1438", "38224f"],
	"akvaryum": ["15607c", "0c4166", "082642"], "kod": ["04110c", "07201a", "04110c"],
	"mahalle": ["12122c", "2a2450", "63405f"], "dalga": ["1a0b36", "551a5c", "b8436a"],
	"mavi": ["1546a8", "123c94", "0f3282"], "kar": ["16233f", "2f4a70", "6f90a8"],
	"cay": ["523440", "3e2832"], "lav": ["1c0d2a", "35103a", "4a1636"], "dvd": ["0a0a12", "0e0e1a"],
	"tahta": ["234b40", "1b3b33"], "yagmur": ["182434", "22364a", "30465a"], "metro": ["14161f", "1d2130"],
	"balon": ["43588e", "a5788e", "cf9c78"], "orman": ["0d1f2a", "14343a", "1f4c40"], "anten": ["2c2c34", "1e1e24"],
	"masaustu": ["1f6d70", "185a5e"],
}
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
## Sarsıntı ve tırmanış payıyla birlikte çizilen alan.
const AREA := Rect2(-48, -110, 736, 520)
const CLIMB := 60.0
const GLYPHS := "01<>/{}=+SLOP"

static var _skies := {}

var id := ""
## Küçük resimlerde canlı katman durur.
var frozen := false
var _still := Node2D.new()
var _live := Node2D.new()
var _held: Array[Texture2D] = []
var _t := 3.0
var _wait := 0.0


static func choices(world: int) -> Array[String]:
	# İlk sıradaki varsayılandır.
	var list: Array[String] = ["kod", "masa"]
	if world == 2:
		list = ["diyar"]
		list.append_array(BIOMES)
	for id_now in SHARED:
		if id_now not in list:
			list.append(id_now)
	return list


static func key(world: int) -> StringName:
	return &"backdrop_2" if world == 2 else &"backdrop_w1"


static func picked(world: int) -> String:
	var name_now: String = SettingsManager.get_value(key(world))
	return name_now if name_now in choices(world) else choices(world)[0]


## "Her tur değiş" açıksa yeni turda başka bir arkaplan seçer.
static func shuffle(world: int) -> void:
	if not SettingsManager.get_value(&"backdrop_shuffle"):
		return
	var list := choices(world)
	list.erase(picked(world))
	SettingsManager.set_value(key(world), list.pick_random())


## Pencerelerdeki küçük resim; üstüne gelinene kadar durur.
static func thumb(parent: Control, bounds: Rect2, to := "") -> Backdrop:
	var frame := Control.new()
	frame.clip_contents = true
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.position = bounds.position
	frame.size = bounds.size
	parent.add_child(frame)
	var view := Backdrop.new()
	view.scale = bounds.size / Vector2(640, 360)
	view.frozen = true
	frame.add_child(view)
	if not to.is_empty():
		view.show_id(to)
	return view


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for layer: Node2D in [_still, _live]:
		add_child(layer)
	_still.draw.connect(_paint.bind(_still, "_still_"))
	_live.draw.connect(_paint.bind(_live, "_live_"))


func show_id(to: String) -> void:
	if id == to:
		return
	id = to
	_held.clear()
	if id in BIOMES or id == "diyar":
		for biome: String in ([id] if id in BIOMES else BIOMES):
			_held.append(load("res://assets/sprites/kule/sky_%s.png" % biome))
	_still.queue_redraw()
	_live.queue_redraw()


## World 2 kulesi yükseldikçe manzara aşağı kayar.
func climb(share: float) -> void:
	_still.position.y = roundf(clampf(share, 0.0, 1.0) * CLIMB)
	_live.position.y = _still.position.y


func _process(delta: float) -> void:
	if frozen or not is_visible_in_tree():
		return
	_t += delta
	_wait -= delta
	if _wait <= 0.0:
		_wait = 0.05
		_live.queue_redraw()


func _paint(c: Node2D, layer: String) -> void:
	if layer == "_still_":
		if SKIES.has(id):
			c.draw_set_transform(AREA.position, 0.0, Vector2(2, 2))
			c.draw_texture_rect(_sky(id), Rect2(Vector2.ZERO, AREA.size / 2), true)
			c.draw_set_transform(Vector2.ZERO)
		elif id == "masa":
			RetroUI.draw_cloth(c, Rect2(-48, -48, 768, 480))
		for i in _held.size():
			var art := _held[i]
			var wide := 640.0 / _held.size()
			c.draw_texture_rect_region(art, Rect2(i * wide, 0, wide, 360), Rect2(15 + i * wide * 1.5, art.get_height() - 555, wide * 1.5, 540))
	if has_method(layer + id):
		call(layer + id, c)


# Titrekli (dither) renk geçişi: 4 piksel enindeki şerit yana döşenir.
static func _sky(of: String) -> ImageTexture:
	if not _skies.has(of):
		var stops: Array = SKIES[of]
		var image := Image.create_empty(4, 260, false, Image.FORMAT_RGB8)
		for y in 260:
			for x in 4:
				var level := floorf(y / 260.0 * (stops.size() - 1) * 6.0 + BAYER[(y % 4) * 4 + x] / 16.0) / 6.0
				var at := mini(int(level), stops.size() - 2)
				image.set_pixel(x, y, Color(stops[at]).lerp(Color(stops[at + 1]), level - at))
		_skies[of] = ImageTexture.create_from_image(image)
	return _skies[of]


# Aynı sayıya hep aynı rastgeleliği verir (0-1).
static func _r(i: int, salt := 0) -> float:
	return fposmod(sin(i * 12.9898 + salt * 78.233) * 43758.5453, 1.0)


func _px(c: Node2D, x: float, y: float, w: float, h: float, tint: Color) -> void:
	c.draw_rect(Rect2(roundf(x / 2) * 2, roundf(y / 2) * 2, w, h), tint)


func _hill(c: Node2D, base: float, high: float, wave: float, shift: float, tint: Color, edge: Color) -> void:
	for x in range(-48, 688, 4):
		var y := roundf((base - high * sin(x * wave + shift) - high * 0.35 * sin(x * wave * 2.7 + shift * 2)) / 2) * 2
		c.draw_rect(Rect2(x, y, 4, 412 - y), tint)
		c.draw_rect(Rect2(x, y, 4, 4), edge)


# ---------------------------------------------------------------- stok tepeler

func _still_tepe(c: Node2D) -> void:
	_hill(c, 262, 20, 0.011, 2.2, Color("4d8a6a"), Color("659f77"))
	_hill(c, 296, 26, 0.008, 0.4, Color("437f43"), Color("62a04c"))
	for i in 70:
		_px(c, _r(i) * 700 - 40, 318 + _r(i, 1) * 80, 2, 2, Color("d8cf6a") if i % 3 else Color("e2e6d4"))
	for i in 9:
		c.draw_set_transform(Vector2(i % 3 * 230 + 20, 60 + int(i / 3.0) * 120), -0.35)
		c.draw_string(ThemeDB.fallback_font, Vector2.ZERO, "STOK FOTO", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, 0.09))
	c.draw_set_transform(Vector2.ZERO)


func _live_tepe(c: Node2D) -> void:
	for i in 6:
		var x := fposmod(_r(i, 2) * 860 + _t * (4 + i * 1.5), 860) - 130
		var y := 24 + _r(i, 3) * 150
		for part: Array in [[0, 8, 88, 12], [12, 0, 44, 10], [34, -8, 28, 10], [-10, 14, 104, 8]]:
			_px(c, x + part[0], y + part[1], part[2], part[3], Color(0.92, 0.96, 0.96, 0.42))


# ---------------------------------------------------------------- korsan uzay

func _still_uzay(c: Node2D) -> void:
	for i in 170:
		_px(c, _r(i) * 736 - 48, _r(i, 1) * 510 - 108, 2, 2, Color(0.8, 0.82, 1, 0.2 + 0.5 * _r(i, 2)))
	c.draw_circle(Vector2(520, 96), 42, Color("7a4a86"))
	c.draw_circle(Vector2(510, 88), 32, Color("95609a"))
	for i in 4:
		c.draw_rect(Rect2(486 + i * 5, 74 + i * 14, 62 - i * 7, 4), Color("5f3873"))
	c.draw_set_transform(Vector2(520, 98), -0.3, Vector2(1, 0.26))
	c.draw_arc(Vector2.ZERO, 66, -0.35, PI + 0.35, 40, Color("c9a65f"), 6)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_circle(Vector2(96, 262), 20, Color("3f6d7c"))
	c.draw_circle(Vector2(90, 256), 13, Color("548a94"))


func _live_uzay(c: Node2D) -> void:
	for i in 26:
		var glow := 0.5 + 0.5 * sin(_t * (1.0 + _r(i, 5) * 2) + i)
		var at := Vector2(_r(i, 6) * 640, _r(i, 7) * 350)
		_px(c, at.x - 2, at.y, 6, 2, Color(1, 1, 1, 0.55 * glow))
		_px(c, at.x, at.y - 2, 2, 6, Color(1, 1, 1, 0.55 * glow))
	# Kayan yıldız, 5 saniyede bir.
	var dash := fmod(_t, 5.0)
	if dash < 0.9:
		var from := Vector2(_r(int(_t / 5.0), 8) * 420 + 160, 20)
		for i in 10:
			var tail := from + Vector2(-240, 110) * (dash - i * 0.025)
			_px(c, tail.x, tail.y, 4, 2, Color(1, 0.95, 0.75, 0.8 - i * 0.08))


# ---------------------------------------------------------------- akvaryum

func _still_akvaryum(c: Node2D) -> void:
	for i in 5:
		var x := 40.0 + i * 140
		c.draw_colored_polygon(PackedVector2Array([Vector2(x, -110), Vector2(x + 44, -110), Vector2(x - 50, 410), Vector2(x - 150, 410)]), Color(0.7, 0.95, 1, 0.045))
	_hill(c, 334, 7, 0.02, 1, Color("8c7b5c"), Color("a8956d"))
	for i in 60:
		_px(c, _r(i) * 720 - 44, 348 + _r(i, 1) * 56, 4, 2, Color("6f6048"))


func _live_akvaryum(c: Node2D) -> void:
	for i in 13:
		var x := -20.0 + i * 54 + _r(i) * 20
		for j in 7 + int(_r(i, 1) * 9):
			_px(c, x + sin(_t * 1.3 + j * 0.5 + i) * j * 0.7, 340 - j * 8, 6, 8, Color("2f7a5a") if i % 2 else Color("3b6f4a"))
	for i in 26:
		var rise := fposmod(_r(i, 2) * 400 + _t * (16 + 14 * _r(i, 3)), 400)
		c.draw_arc(Vector2(_r(i, 4) * 640 + sin(_t * 2 + i) * 4, 350 - rise).round(), 2 + i % 3, 0, TAU, 10, Color(0.8, 0.95, 1, 0.35), 1)
	for i in 7:
		var way := 1.0 if i % 2 else -1.0
		var x := fposmod(_r(i, 5) * 760 + way * _t * (12 + 16 * _r(i, 6)), 760) - 60
		var y := 50 + i * 36 + sin(_t + i * 2) * 6
		var tint: Color = [Color("c9824a"), Color("b8a24a"), Color("8a6fae")][i % 3]
		tint.a = 0.6
		_px(c, x - 10, y - 4, 20, 10, tint)
		_px(c, x - 6, y - 6, 12, 14, tint)
		_px(c, x - way * 14 - 3, y - 6 + 2 * sin(_t * 8 + i), 6, 12, tint.darkened(0.2))
		_px(c, x + way * 6, y - 2, 2, 2, Color(0.05, 0.05, 0.1, 0.8))


# ---------------------------------------------------------------- kod yağmuru

func _live_kod(c: Node2D) -> void:
	for i in 34:
		var speed := 34 + 50 * _r(i, 1)
		var head := int(fposmod(_r(i) * 560 + _t * speed, 560) / 12)
		for j in 10:
			var tint := Color(0.75, 1, 0.8, 0.5) if j == 0 else Color(0.25, 0.8, 0.45, 0.36 - j * 0.034)
			var glyph := GLYPHS[int(_r(i * 31 + head - j, 2 + int(_t * 1.5) * int(j == 0)) * GLYPHS.length())]
			c.draw_string(ThemeDB.fallback_font, Vector2(-14 + i * 20, (head - j) * 12 - 40), glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, tint)


# ---------------------------------------------------------------- gece mahallesi

func _block(i: int, near: bool) -> Rect2:
	var salt := 10 if near else 20
	var high := (70 if near else 130) + int(_r(i, salt) * 7) * 12
	return Rect2(-52 + i * 76 + (0 if near else 34), 366 - high, 70 if near else 60, high + 50)


func _still_mahalle(c: Node2D) -> void:
	for i in 60:
		_px(c, _r(i) * 736 - 48, _r(i, 1) * 260 - 100, 2, 2, Color(1, 1, 0.9, 0.35))
	c.draw_circle(Vector2(120, 74), 24, Color("d8cfa8"))
	c.draw_circle(Vector2(130, 68), 21, Color("20204a"))
	for near: bool in [false, true]:
		var wall := Color("1d1836") if near else Color("2d2549")
		for i in 10:
			var box := _block(i, near)
			c.draw_rect(box, wall)
			c.draw_rect(Rect2(box.position, Vector2(box.size.x, 4)), wall.lightened(0.12))
			for w in int(box.size.y / 18) * 4:
				var lit := _r(w + i * 50, 3) > (0.62 if near else 0.8)
				_px(c, box.position.x + 8 + w % 4 * 14, box.position.y + 12 + int(w / 4.0) * 18, 8, 10, Color("b98f4c") if lit else wall.darkened(0.25))
			if near:
				# Çanak anten.
				var dish := box.position + Vector2(14 + 36 * _r(i, 4), -8)
				c.draw_line(dish, dish + Vector2(0, 8), wall.lightened(0.2), 2)
				c.draw_arc(dish + Vector2(2, -2), 7, 0.6, 3.6, 10, Color("6d6688"), 3)


func _live_mahalle(c: Node2D) -> void:
	# Televizyonu açık kalan evler.
	for i in 9:
		var box := _block(i, true)
		var tv := Color("5f8fc4").lerp(Color("9a6fb0"), _r(int(_t * 3) + i * 9))
		_px(c, box.position.x + 8 + i % 4 * 14, box.position.y + 30, 8, 10, Color(tv, 0.85))
	# Çatıdaki kedi.
	var roof := _block(4, true).position + Vector2(44, 0)
	_px(c, roof.x, roof.y - 10, 14, 10, Color("0d0a1c"))
	_px(c, roof.x + 8, roof.y - 18, 10, 10, Color("0d0a1c"))
	_px(c, roof.x + 8, roof.y - 20, 2, 2, Color("0d0a1c"))
	_px(c, roof.x + 16, roof.y - 20, 2, 2, Color("0d0a1c"))
	_px(c, roof.x - 4 + sin(_t * 2) * 3, roof.y - 18, 2, 14, Color("0d0a1c"))
	if fmod(_t, 4.0) > 0.2:
		_px(c, roof.x + 10, roof.y - 14, 2, 2, Color("d9c94f"))
		_px(c, roof.x + 14, roof.y - 14, 2, 2, Color("d9c94f"))


# ---------------------------------------------------------------- dalga 1984

func _still_dalga(c: Node2D) -> void:
	for i in 50:
		_px(c, _r(i) * 736 - 48, _r(i, 1) * 230 - 100, 2, 2, Color(1, 0.8, 1, 0.4))
	c.draw_circle(Vector2(320, 176), 74, Color("d98a4e"))
	c.draw_circle(Vector2(320, 164), 60, Color("e0a659"))
	for i in 6:
		c.draw_rect(Rect2(236, 160 + i * 14, 168, 2 + i * 1.5), Color("8f3566"))
	for i in 14:
		var x := -60.0 + i * 56
		var high := 24 + 44 * _r(i, 2)
		c.draw_colored_polygon(PackedVector2Array([Vector2(x - 50, 232), Vector2(x, 232 - high), Vector2(x + 50, 232)]), Color("2c1147"))
	c.draw_rect(Rect2(-48, 230, 736, 180), Color("1c0c34"))
	for i in range(-16, 17):
		c.draw_line(Vector2(320 + i * 22, 230), Vector2(320 + i * 110, 410), Color(0.35, 0.65, 0.8, 0.35), 1)
	c.draw_rect(Rect2(-48, 229, 736, 2), Color(0.55, 0.8, 0.9, 0.6))


func _live_dalga(c: Node2D) -> void:
	for i in 10:
		var far := (i + fmod(_t * 0.6, 1.0)) / 10.0
		c.draw_rect(Rect2(-48, roundf(230 + 180 * far * far), 736, 1), Color(0.35, 0.65, 0.8, 0.15 + 0.35 * far))


# ---------------------------------------------------------------- mavi ekran

func _still_mavi(c: Node2D) -> void:
	var ink := Color(0.85, 0.92, 1, 0.3)
	var font := ThemeDB.fallback_font
	c.draw_string(font, Vector2(84, 128), ":(", HORIZONTAL_ALIGNMENT_LEFT, -1, 64, ink)
	var lines := ["Bilgisayarın bir slopla karşılaştı ve küstü.", "Hata bilgisi topluyormuş gibi yapıyoruz."]
	for i in lines.size():
		c.draw_string(font, Vector2(86, 160 + i * 16), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ink)
	c.draw_string(font, Vector2(164, 244), "Durdurma kodu: COK_FAZLA_SEKME", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, ink)
	c.draw_string(font, Vector2(164, 260), "Kareyi okutma, bir yere gitmiyor.", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, ink)
	for i in 196:
		if _r(i, 9) > 0.48:
			c.draw_rect(Rect2(88 + i % 14 * 4, 220 + int(i / 14.0) * 4, 4, 4), ink)


func _live_mavi(c: Node2D) -> void:
	# %99'a gelir, vazgeçer.
	var done := mini(99, int(fmod(_t, 26.0) * 5))
	c.draw_string(ThemeDB.fallback_font, Vector2(86, 200), "%%%d tamamlandı" % done, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.85, 0.92, 1, 0.38))
	c.draw_rect(Rect2(-48, fmod(_t * 40, 460) - 50, 736, 14), Color(1, 1, 1, 0.025))


# ---------------------------------------------------------------- karlı gece

func _still_kar(c: Node2D) -> void:
	_hill(c, 270, 18, 0.012, 1.4, Color("7f9db4"), Color("9db7c8"))
	for i in 15:
		var foot := Vector2(-30 + i * 50 + _r(i) * 24, 292 + _r(i, 1) * 18)
		var size_now := 0.7 + 0.6 * _r(i, 2)
		for j in 3:
			var wide := (24 - j * 6) * size_now
			var y := foot.y - j * 16 * size_now
			c.draw_colored_polygon(PackedVector2Array([Vector2(foot.x - wide, y), Vector2(foot.x, y - 26 * size_now), Vector2(foot.x + wide, y)]), Color("24483f"))
			c.draw_colored_polygon(PackedVector2Array([Vector2(foot.x - wide * 0.4, y - 15 * size_now), Vector2(foot.x, y - 26 * size_now), Vector2(foot.x + wide * 0.4, y - 15 * size_now)]), Color("a9c0cc"))
	_hill(c, 316, 10, 0.009, 0.2, Color("a3bccb"), Color("bdd0da"))


func _live_kar(c: Node2D) -> void:
	var bulbs := [Color("d8584a"), Color("dcb43f"), Color("5fae5a"), Color("4f8fce")]
	var last := Vector2(-20, 44)
	for i in 34:
		var at := Vector2(-20 + i * 21, 44 + 16 * absf(sin(i * PI / 8)))
		c.draw_line(last, at, Color("1a2030"), 1)
		var on := (i + int(_t * 2)) % 3 != 0
		_px(c, at.x - 2, at.y, 4, 6, bulbs[i % 4] if on else bulbs[i % 4].darkened(0.55))
		last = at
	for i in 90:
		var fall := fposmod(_r(i, 3) * 420 + _t * (18 + 26 * _r(i, 4)), 420) - 30
		_px(c, _r(i, 5) * 660 - 10 + sin(_t + i) * 8, fall, 2 + i % 2 * 2, 2 + i % 2 * 2, Color(1, 1, 1, 0.55))


# ---------------------------------------------------------------- çay ocağı

func _glass(i: int) -> Vector2:
	return Vector2(-10 + i % 12 * 60 + _r(i) * 14, 104 + int(i / 12.0) * 104)


func _still_cay(c: Node2D) -> void:
	for x in range(-48, 688, 32):
		c.draw_rect(Rect2(x, -110, 2, 520), Color(0, 0, 0, 0.12))
	for y in range(-110, 410, 32):
		c.draw_rect(Rect2(-48, y, 736, 2), Color(0, 0, 0, 0.12))
	for i in 3:
		c.draw_rect(Rect2(-48, 106 + i * 104, 736, 8), Color("7a5236"))
		c.draw_rect(Rect2(-48, 114 + i * 104, 736, 4), Color("3a2420"))
	for i in 36:
		if _r(i, 1) < 0.3:
			continue
		var at := _glass(i)
		_px(c, at.x - 10, at.y, 20, 2, Color("a89a92"))
		_px(c, at.x - 6, at.y - 20, 12, 6, Color("8f8a92"))
		_px(c, at.x - 6, at.y - 14, 12, 4, Color("9c4428"))
		_px(c, at.x - 4, at.y - 10, 8, 4, Color("8a3820"))
		_px(c, at.x - 6, at.y - 6, 12, 6, Color("9c4428"))


func _live_cay(c: Node2D) -> void:
	for i in 36:
		if _r(i, 1) < 0.3:
			continue
		var at := _glass(i)
		for j in 5:
			var up := fposmod(_t * 9 + j * 8 + i * 5, 40)
			_px(c, at.x + sin(_t * 1.6 + up * 0.18 + i) * 4, at.y - 24 - up, 2, 4, Color(1, 0.95, 0.9, 0.24 * (1 - up / 40)))


# ---------------------------------------------------------------- lav lambası

func _live_lav(c: Node2D) -> void:
	# Önce büyük koyu daireler, sonra açıklar: değen damlalar birleşmiş görünür.
	for layer: Array in [[8, Color("7a2447")], [0, Color("a83c4c")], [-10, Color("c45f4c")]]:
		for i in 16:
			var size_now: float = 16 + 24 * _r(i) + layer[0]
			if size_now < 6:
				continue
			var at := Vector2(20 + i * 40 + 16 * sin(_t * 0.3 + i), 170 + 210 * sin(_t * (0.12 + 0.14 * _r(i, 1)) + i * 2.1))
			c.draw_circle((at + Vector2(0.4, 0.6) * layer[0]).round(), size_now, layer[1])


# ---------------------------------------------------------------- DVD beklemesi

func _live_dvd(c: Node2D) -> void:
	var at := Vector2(pingpong(_t * 46, 540), 24 + pingpong(_t * 34, 270)).round()
	var tints := [Color("c25b5b"), Color("5b9ac2"), Color("6fae62"), Color("c2a24f"), Color("9a6bc0")]
	var tint: Color = tints[(int(_t * 46 / 540) + int(_t * 34 / 270)) % tints.size()]
	c.draw_string(ThemeDB.fallback_font, at + Vector2(0, 28), "SLOP", HORIZONTAL_ALIGNMENT_CENTER, 100, 32, tint)
	c.draw_set_transform(at + Vector2(50, 40), 0, Vector2(1, 0.24))
	c.draw_circle(Vector2.ZERO, 44, tint)
	c.draw_circle(Vector2.ZERO, 10, Color("0a0a12"))
	c.draw_set_transform(Vector2.ZERO)
	c.draw_string(ThemeDB.fallback_font, Vector2(0, 236), "KÖŞEYE DEĞDİĞİNİ GÖREN: 0 KİŞİ", HORIZONTAL_ALIGNMENT_CENTER, 640, 10, Color(1, 1, 1, 0.2))


# ---------------------------------------------------------------- kara tahta

func _still_tahta(c: Node2D) -> void:
	for i in 12:
		c.draw_set_transform(Vector2(_r(i) * 640, _r(i, 1) * 340), _r(i, 2) - 0.5)
		c.draw_rect(Rect2(-70, -12, 140, 24), Color(1, 1, 1, 0.025))
	var chalk := Color(0.92, 0.96, 0.9, 0.3)
	for note: Array in [[60, 96, "2 + 2 = 5", 24, -0.05], [410, 84, "ÖDEV: slop yapma", 14, 0.04], [70, 250, "yapay zeka dedi ki:", 12, -0.03],
			[84, 270, "el = 7 parmak", 16, -0.03], [420, 250, "Konuşanlar: Disket", 13, 0.03], [432, 268, "Disket x2, Disket x3", 11, 0.03]]:
		c.draw_set_transform(Vector2(note[0], note[1]), note[4])
		c.draw_string(ThemeDB.fallback_font, Vector2.ZERO, note[2], HORIZONTAL_ALIGNMENT_LEFT, -1, note[3], chalk)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_polyline(PackedVector2Array([Vector2(270, 270), Vector2(270, 230), Vector2(300, 206), Vector2(330, 230), Vector2(330, 270), Vector2(270, 270)]), chalk, 2)


func _live_tahta(c: Node2D) -> void:
	# Saniyede 4 kez yeniden çizilmiş gibi titreyen tebeşir.
	var beat := int(_t * 4)
	var chalk := Color(0.95, 0.88, 0.55, 0.34)
	var sun := Vector2(330, 110) + Vector2(_r(beat), _r(beat, 1)) * 2
	c.draw_arc(sun, 18, 0, TAU, 14, chalk, 2)
	for i in 8:
		var way := Vector2.from_angle(i * TAU / 8 + _r(beat + i, 2) * 0.16)
		c.draw_line(sun + way * 24, sun + way * (32 + 4 * _r(beat + i, 3)), chalk, 2)
	var man := Vector2(372, 270)
	var ink := Color(0.92, 0.96, 0.9, 0.34)
	c.draw_arc(man + Vector2(0, -44), 7, 0, TAU, 12, ink, 2)
	c.draw_line(man + Vector2(0, -37), man + Vector2(0, -16), ink, 2)
	c.draw_line(man + Vector2(0, -16), man + Vector2(-8, 0), ink, 2)
	c.draw_line(man + Vector2(0, -16), man + Vector2(8, 0), ink, 2)
	c.draw_line(man + Vector2(0, -32), man + Vector2(-12, -24), ink, 2)
	c.draw_line(man + Vector2(0, -32), man + Vector2(12, -42 + 8 * (beat % 2)), ink, 2)


# ---------------------------------------------------------------- camda yağmur

func _still_yagmur(c: Node2D) -> void:
	for i in 30:
		var tint: Color = [Color("d9a05a"), Color("c96a5a"), Color("6fa3c9"), Color("8fb873")][i % 4]
		c.draw_circle(Vector2(_r(i) * 680 - 20, 150 + _r(i, 1) * 200), 10 + 16 * _r(i, 2), Color(tint, 0.13))
	c.draw_rect(Rect2(316, -110, 8, 520), Color("141c28"))
	c.draw_rect(Rect2(-48, 150, 736, 8), Color("141c28"))


func _live_yagmur(c: Node2D) -> void:
	for i in 40:
		var fall := fposmod(_r(i, 3) * 440 + _t * 330, 440) - 40
		c.draw_line(Vector2(_r(i, 4) * 680, fall), Vector2(_r(i, 4) * 680 - 4, fall + 16), Color(0.75, 0.85, 1, 0.13), 1)
	# Camdaki damlalar duraklayıp akar.
	for i in 34:
		var clock := _t * (0.1 + 0.12 * _r(i, 5)) + _r(i, 6) * 5
		var y := (floorf(clock * 6) + smoothstep(0.6, 1.0, fmod(clock * 6, 1.0))) / 6.0
		var at := Vector2(_r(i + int(clock) * 40, 7) * 640, fmod(y, 1.0) * 400 - 20)
		_px(c, at.x, at.y - 26, 2, 24, Color(0.8, 0.9, 1, 0.1))
		_px(c, at.x - 2, at.y, 6, 8, Color(0.75, 0.88, 1, 0.38))
		_px(c, at.x, at.y + 2, 2, 2, Color(1, 1, 1, 0.55))


# ---------------------------------------------------------------- son metro

func _still_metro(c: Node2D) -> void:
	for y: int in [40, 52, 64]:
		c.draw_rect(Rect2(-48, y, 736, 4), Color("2c3040"))
	c.draw_rect(Rect2(-48, 262, 736, 148), Color("0f1118"))
	c.draw_rect(Rect2(-48, 262, 736, 4), Color("353a4c"))
	c.draw_rect(Rect2(-48, 292, 736, 4), Color("4a4f60"))


func _live_metro(c: Node2D) -> void:
	# Her 12 saniyede bir istasyon geçer, tren durmaz.
	var stop := fmod(_t, 12.0)
	var left := 700 - stop * 380
	if left > -760:
		c.draw_rect(Rect2(left, 84, 700, 178), Color("5b6270"))
		c.draw_rect(Rect2(left, 84, 700, 10), Color("8d8a72"))
		var sign_text: String = ["SLOPTEPE", "PROMPTKÖY", "BYTEDÜZÜ", "DURMAYIZ"][int(_t / 12.0) % 4]
		for i in 3:
			c.draw_rect(Rect2(left + 40 + i * 230, 124, 150, 30), Color("27457c"))
			c.draw_string(ThemeDB.fallback_font, Vector2(left + 40 + i * 230, 146), sign_text, HORIZONTAL_ALIGNMENT_CENTER, 150, 18, Color("c9cfdd"))
	for i in 5:
		var x := fposmod(i * 170 - _t * 240, 850) - 110
		_px(c, x - 26, 104, 92, 6, Color(1, 0.85, 0.55, 0.12))
		_px(c, x, 102, 40, 8, Color(1, 0.88, 0.6, 0.6))
	for i in 4:
		c.draw_rect(Rect2(fposmod(i * 230 - _t * 380, 920) - 140, -110, 26, 520), Color(0.04, 0.05, 0.08, 0.6))


# ---------------------------------------------------------------- balonlar

func _still_balon(c: Node2D) -> void:
	_hill(c, 286, 14, 0.013, 0.7, Color("8f6472"), Color("a87880"))
	for i in 13:
		var foot := Vector2(-30 + i * 56 + _r(i) * 24, 352)
		var high := 60 + 74 * _r(i, 1)
		c.draw_colored_polygon(PackedVector2Array([foot + Vector2(-26, 0), foot + Vector2(-8, -high), foot + Vector2(8, -high), foot + Vector2(26, 0)]), Color("a37a68"))
		c.draw_colored_polygon(PackedVector2Array([foot + Vector2(4, 0), foot + Vector2(2, -high), foot + Vector2(8, -high), foot + Vector2(26, 0)]), Color("85605a"))
		c.draw_colored_polygon(PackedVector2Array([foot + Vector2(-15, -high), foot + Vector2(0, -high - 20), foot + Vector2(15, -high)]), Color("5e4450"))
		_px(c, foot.x - 6, foot.y - high * 0.5, 6, 8, Color("5e4450"))
	_hill(c, 340, 8, 0.01, 2.0, Color("7a5560"), Color("94696c"))


func _live_balon(c: Node2D) -> void:
	for i in 8:
		var big := 13 + 13 * _r(i, 2)
		var at := Vector2(fposmod(_r(i, 3) * 760 + _t * (3 + 4 * _r(i, 4)), 760) - 60, 70 + 150 * _r(i, 5) + 10 * sin(_t * 0.5 + i)).round()
		var tint: Color = [Color("b8524a"), Color("4f7fa8"), Color("c29a48"), Color("6a955c")][i % 4]
		c.draw_circle(at, big, tint)
		c.draw_colored_polygon(PackedVector2Array([at + Vector2(-big * 0.8, big * 0.6), at + Vector2(big * 0.8, big * 0.6), at + Vector2(3, big * 1.5), at + Vector2(-3, big * 1.5)]), tint)
		c.draw_rect(Rect2(at + Vector2(-big * 0.25, -big), Vector2(big * 0.5, big * 2.2)), tint.lightened(0.25))
		c.draw_rect(Rect2(at + Vector2(-4, big * 1.5 + 4), Vector2(8, 6)), Color("5a3d2c"))


# ---------------------------------------------------------------- ateşböcekleri

func _still_orman(c: Node2D) -> void:
	for near: bool in [false, true]:
		var bark := Color("0c1c1e") if near else Color("173a38")
		for i in 9 if near else 15:
			var x := -40 + i * (84 if near else 50) + _r(i, 1 + int(near)) * 30
			var wide := 18 + 10 * _r(i, 3) if near else 8 + 6 * _r(i, 4)
			_px(c, x, -110, wide, 520, bark)
			var y := 60 + 120 * _r(i, 5)
			c.draw_line(Vector2(x + wide / 2, y + 26), Vector2(x + wide / 2 + (40 if i % 2 else -40), y - 10), bark, 6 if near else 3)
	_hill(c, 320, 10, 0.014, 0.6, Color("0f2a25"), Color("1d4a38"))


func _live_orman(c: Node2D) -> void:
	for i in 34:
		var at := Vector2(_r(i, 6) * 640 + 26 * sin(_t * 0.5 + i * 1.7), 60 + _r(i, 7) * 270 + 16 * sin(_t * 0.8 + i))
		var glow := maxf(0, sin(_t * (0.8 + _r(i, 8)) + i * 2.3))
		_px(c, at.x - 4, at.y - 4, 10, 10, Color(0.8, 1, 0.4, 0.12 * glow))
		_px(c, at.x, at.y, 2, 2, Color(0.9, 1, 0.55, 0.2 + 0.8 * glow))
	# Ağacın arkasından bakan gözler, arada kırpar.
	for i in 3:
		if fmod(_t + i * 1.7, 5.0) > 0.3:
			for side: int in [0, 10]:
				_px(c, 126 + i * 190 + side, 130 + i * 24, 4, 4, Color("c9b04a"))


# ---------------------------------------------------------------- karıncalı kanal

func _still_anten(c: Node2D) -> void:
	var bars := ["8a8a86", "8a8648", "48868a", "488a4c", "86488a", "8a4848", "48488a"]
	for i in bars.size():
		c.draw_rect(Rect2(-48 + i * 106, -110, 106, 380), Color(Color(bars[i]), 0.4))
	c.draw_arc(Vector2(320, 150), 104, 0, TAU, 60, Color(1, 1, 1, 0.16), 3)
	c.draw_rect(Rect2(170, 136, 300, 28), Color(0, 0, 0, 0.45))
	c.draw_string(ThemeDB.fallback_font, Vector2(170, 154), "YAYINIMIZ SLOP YÜZÜNDEN KESİLDİ", HORIZONTAL_ALIGNMENT_CENTER, 300, 11, Color(1, 1, 1, 0.4))


func _live_anten(c: Node2D) -> void:
	var beat := int(_t * 20)
	for i in 170:
		c.draw_rect(Rect2(roundf(_r(i + beat * 7, 1) * 330) * 2 - 10, roundf(_r(i + beat * 7, 2) * 180) * 2, 4 + i % 4 * 4, 2), Color(1, 1, 1, 0.12) if i % 2 else Color(0, 0, 0, 0.22))
	c.draw_rect(Rect2(-48, fmod(_t * 60, 460) - 60, 736, 34), Color(1, 1, 1, 0.045))


# ---------------------------------------------------------------- eski masaüstü

func _still_masaustu(c: Node2D) -> void:
	var names := ["Çöp (dolu)", "Ödev_son", "Ödev_son2", "virüs.exe"]
	for i in names.size():
		var at := Vector2(26, 62 + i * 54)
		_px(c, at.x, at.y, 24, 20, [Color("8f9a9c"), Color("b89c50"), Color("b89c50"), Color("8a5a86")][i])
		_px(c, at.x + 4, at.y + 4, 16, 4, Color(1, 1, 1, 0.25))
		c.draw_string(ThemeDB.fallback_font, at + Vector2(-22, 32), names[i], HORIZONTAL_ALIGNMENT_CENTER, 68, 9, Color(1, 1, 1, 0.5))
	c.draw_rect(Rect2(-48, 336, 736, 74), Color("7d8280"))
	c.draw_rect(Rect2(-48, 336, 736, 2), Color("a5aaa6"))


func _live_masaustu(c: Node2D) -> void:
	# Hata pencereleri birikir, sonra hepsi kapanır.
	for i in int(fmod(_t * 1.6, 17.0)):
		var at := Vector2(130 + i % 9 * 26 + int(i / 9.0) * 170, 50 + i % 9 * 18)
		c.draw_rect(Rect2(at + Vector2(3, 3), Vector2(140, 62)), Color(0, 0, 0, 0.25))
		c.draw_rect(Rect2(at, Vector2(140, 62)), Color("7f8583"))
		c.draw_rect(Rect2(at + Vector2(2, 2), Vector2(136, 12)), Color("27407c"))
		c.draw_rect(Rect2(at + Vector2(126, 4), Vector2(9, 8)), Color("9aa09c"))
		c.draw_string(ThemeDB.fallback_font, at + Vector2(6, 11), "Hata %d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1, 1, 1, 0.7))
		c.draw_circle(at + Vector2(20, 36), 9, Color("97403c"))
		c.draw_string(ThemeDB.fallback_font, at + Vector2(36, 40), "Hata bulunamadı.", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("23282a"))
