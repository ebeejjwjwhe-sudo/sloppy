extends RefCounted
## Açılış filminin kurşun kalemi: çizgileri sırayla toplar, hepsini tek bir ağa (ArrayMesh) çevirir.
## Ağı opening_film.gd'deki INK gölgelendiricisi basar: UV.x çizginin doğduğu an (sn), UV.y enine konum
## (-1..1); UV.y 9 ise düz boyadır. Böylece "kendi kendine çizilme" kare başına tek çizim komutudur.
## Yollar yazıyla verilir: "10,20 30,40 50,20". Başta "/" köşeli, sonda "z" kapalı demektir.

const LEAD := Color("38343f")
const PAPER := Color("f6ecd4")
## El yazısı: her harf çizgilerden, her nokta onaltılık x ve y basamağından oluşur; "~" kıvrımlıdır.
## Büyük harfin üstü y=3, tabanı y=b (11). Üst işaretler 0-2, kuyruklar c-e.
const LETTERS := {
	"A": "0b 33 6b|18 58", "B": "03 0b|~03 43 55 47 07|~07 57 69 4b 0b", "C": "~64 43 13 05 09 1b 4b 6a", "Ç": "~64 43 13 05 09 1b 4b 6a|~3b 4d 2e",
	"D": "03 0b|~03 33 56 68 4b 0b", "E": "63 03 0b 6b|07 57", "F": "63 03 0b|07 57", "G": "~64 43 13 05 09 1b 4b 69|69 67 37", "Ğ": "~64 43 13 05 09 1b 4b 69|69 67 37|~10 32 50",
	"H": "03 0b|63 6b|07 67", "I": "03 0b", "İ": "03 0b|00 01", "J": "~53 49 3b 1b 09", "K": "03 0b|53 07 6b", "L": "03 0b 5b", "M": "0b 03 37 63 6b", "N": "0b 03 6b 63",
	"O": "~33 14 06 09 2b 4b 69 65 43 23", "Ö": "~33 14 06 09 2b 4b 69 65 43 23|20 21|50 51", "P": "0b 03|~03 43 65 57 37 07", "Q": "~33 14 06 09 2b 4b 69 65 43 23|49 6c",
	"R": "0b 03|~03 43 65 57 07|37 6b", "S": "~64 43 13 05 17 47 69 4b 1b 0a", "Ş": "~64 43 13 05 17 47 69 4b 1b 0a|~3b 4d 2e", "T": "03 63|33 3b", "U": "~03 08 1b 4b 68 63",
	"Ü": "~03 08 1b 4b 68 63|20 21|50 51", "V": "03 3b 63", "W": "03 1b 35 5b 63", "X": "03 6b|63 0b", "Y": "03 37 63|37 3b", "Z": "03 63 0b 6b",
	"0": "~33 14 06 09 2b 4b 69 65 43 23", "1": "05 23 2b", "2": "~05 23 43 65 57 0b|0b 6b", "3": "~04 23 53 65 37|~37 67 69 4b 1b 0a", "4": "43 09 69|46 4b", "5": "63 13 07|~07 46 68 5b 2b 0a",
	"6": "~53 15 08 2b 5b 69 57 27 08", "7": "03 63 2b", "8": "~33 14 26 47 69 4b 1b 09 27 56 64 33", "9": "~65 43 14 06 28 56 65|65 5b",
	".": "0b 0a", ",": "1a 0d", ":": "06 07|0a 0b", "!": "03 08|0a 0b", "?": "~04 23 53 65 47 38|3a 3b", "(": "~22 05 09 2c", ")": "~02 25 29 0c", "'": "03 05", "-": "07 47", "/": "0b 63", "%": "0b 63|04 13|5a 6b", "+": "07 67|34 3a",
}

## Sıradaki çizginin doğacağı an.
var clock := 0.0
## Kalemin hızı (px/sn) ve çizgiler arasındaki duraklama.
var speed := 620.0
var rest := 0.02
## Elin titremesi (px).
var shake := 0.55
var place := Transform2D.IDENTITY
var fat := 1.0
## Doluysa kalemin ucu izlenir: [an, nokta].
var trail: Array = []
var trace := false

var _spots := PackedVector2Array()
var _marks := PackedVector2Array()
var _tints := PackedColorArray()
var _faces := PackedInt32Array()
var _luck := RandomNumberGenerator.new()


func _init(luck := 1) -> void:
	_luck.seed = luck * 7919


## Kalemi verilen ana ve hıza alır.
func at(moment: float, pace := 620.0) -> void:
	clock = moment
	speed = pace


func put(spot: Vector2, zoom := 1.0, turn := 0.0, flip := false) -> void:
	place = Transform2D(turn, Vector2(-zoom if flip else zoom, zoom), 0.0, spot)
	fat = 1.0


func home() -> void:
	place = Transform2D.IDENTITY


# ---------------------------------------------------------------- yollar

func path(source: Variant) -> PackedVector2Array:
	if source is PackedVector2Array:
		return source
	var words: PackedStringArray = str(source).split(" ", false)
	var sharp := words[0] == "/"
	var closed := words[-1] == "z"
	var raw := PackedVector2Array()
	for word in words:
		if word != "/" and word != "z":
			var cut := word.split(",")
			raw.append(place * Vector2(float(cut[0]), float(cut[1])))
	if closed:
		raw.append(raw[0])
	return raw if sharp else round_off(raw, closed)


## Noktalardan geçen yumuşak eğri (Catmull-Rom).
static func round_off(raw: PackedVector2Array, closed := false, step := 5.0) -> PackedVector2Array:
	if raw.size() < 3:
		return raw
	var out := PackedVector2Array()
	var last := raw.size() - 1
	for i in last:
		var a := raw[i]
		var b := raw[i + 1]
		var before := raw[i - 1] if i > 0 else (raw[last - 1] if closed else a)
		var after := raw[i + 2] if i + 2 <= last else (raw[1] if closed else b)
		var bits := clampi(ceili(a.distance_to(b) / step), 2, 14)
		for k in bits:
			out.append(a.cubic_interpolate(b, before, after, float(k) / bits))
	out.append(raw[last])
	return out


func oval(center: Vector2, rx: float, ry: float, turn := 0.0, from := 0.0, sweep := TAU) -> PackedVector2Array:
	var out := PackedVector2Array()
	var bits := clampi(ceili((rx + ry) * place.get_scale().y * absf(sweep) / 9.0), 8, 48)
	for i in bits + 1:
		out.append(place * (center + (Vector2.from_angle(from + sweep * i / bits) * Vector2(rx, ry)).rotated(turn)))
	return out


# ---------------------------------------------------------------- kalem izi

## Çizgi. passes 2 ise üstünden bir kez daha, biraz kaçık geçilir (eskiz havası).
func ink(source: Variant, tint := LEAD, width := 1.35, passes := 2) -> void:
	var way := path(source)
	for i in passes:
		_stroke(way, Color(tint, tint.a * (1.0 if i == 0 else 0.6)), width * fat * (1.0 if i == 0 else 0.7), shake if i == 0 else shake * 2.2)
		clock += rest


func _stroke(way: PackedVector2Array, tint: Color, width: float, wander: float) -> void:
	if way.size() < 2:
		return
	var total := 0.0
	for i in way.size() - 1:
		total += way[i].distance_to(way[i + 1])
	total = maxf(total, 0.01)
	# Uzun doğru parçaları bölünür ki titreme görünsün.
	var fine := PackedVector2Array()
	for i in way.size() - 1:
		var bits := maxi(1, ceili(way[i].distance_to(way[i + 1]) / 14.0))
		for k in bits:
			fine.append(way[i].lerp(way[i + 1], float(k) / bits))
	fine.append(way[-1])
	var base := _spots.size()
	var gone := 0.0
	var a := _luck.randf() * TAU
	var b := _luck.randf() * TAU
	var press := _luck.randf_range(0.82, 1.0)
	for i in fine.size():
		if i > 0:
			gone += fine[i - 1].distance_to(fine[i])
		var way_on := gone / total
		var ahead := (fine[mini(i + 1, fine.size() - 1)] - fine[maxi(i - 1, 0)]).normalized()
		var side := ahead.orthogonal()
		var spot := fine[i] + side * wander * (sin(gone * 0.11 + a) + 0.6 * sin(gone * 0.27 + b))
		# Kalem basarak başlar, kalkarak biter.
		var body := width * 0.5 * (0.62 + 0.38 * sin(PI * clampf(way_on, 0.04, 0.9))) * (0.9 + 0.2 * sin(gone * 0.06 + b))
		_spots.append(spot + side * body)
		_spots.append(spot - side * body)
		var born := clock + gone / speed
		_marks.append(Vector2(born, 1.0))
		_marks.append(Vector2(born, -1.0))
		var shade := Color(tint, tint.a * press * (0.86 + 0.14 * sin(gone * 0.09 + a)))
		_tints.append(shade)
		_tints.append(shade)
		if trace:
			trail.append([born, spot])
		if i > 0:
			var k := base + i * 2
			_faces.append_array([k - 2, k - 1, k, k - 1, k + 1, k])
	clock += total / speed


## Düz boya: arkasını kapatır. Varsayılan renk kâğıdın kendisidir.
func flat(source: Variant, tint := PAPER) -> void:
	var way := path(source)
	if way.size() > 1 and way[0].is_equal_approx(way[-1]):
		way = way.slice(0, -1)
	var corners := Geometry2D.triangulate_polygon(way)
	if corners.is_empty():
		push_warning("Boyanamayan yol: %s" % str(source).left(60))
		return
	var base := _spots.size()
	for spot in way:
		_spots.append(spot)
		_marks.append(Vector2(clock, 9.0))
		_tints.append(tint)
	for corner in corners:
		_faces.append(base + corner)


## Boya + dış çizgi.
func shape(source: Variant, fill := PAPER, tint := LEAD, width := 1.35, passes := 2) -> void:
	flat(source, fill)
	ink(source, tint, width, passes)


## Tarama: alanı paralel kalem izleriyle doldurur. holes içindeki yollar boş kalır. seconds: ne kadar sürede dolar.
func hatch(source: Variant, tint: Color, slant := -52.0, gap := 3.0, width := 2.4, seconds := 0.6, holes: Array = [], mess := 2.0) -> void:
	var loops: Array[PackedVector2Array] = [path(source)]
	for hole: Variant in holes:
		loops.append(path(hole))
	var turn := deg_to_rad(slant)
	var low := INF
	var high := -INF
	var turned: Array[PackedVector2Array] = []
	for n in loops.size():
		var loop := loops[n]
		var flatways := Transform2D(-turn, Vector2.ZERO) * loop
		if not flatways[0].is_equal_approx(flatways[-1]):
			flatways.append(flatways[0])
		turned.append(flatways)
		if n == 0:
			for spot in flatways:
				low = minf(low, spot.y)
				high = maxf(high, spot.y)
	var start := clock
	var pace := speed
	speed = 2600.0
	var back := Transform2D(turn, Vector2.ZERO)
	var y := low + gap * 0.5
	while y < high:
		var spans := _crossings(turned[0], y)
		for i in range(1, turned.size()):
			spans = _carve(spans, _crossings(turned[i], y))
		clock = start + seconds * (y - low) / maxf(1.0, high - low)
		for i in range(0, spans.size() - 1, 2):
			var from := spans[i] - _luck.randf() * mess
			var to := spans[i + 1] + _luck.randf() * mess
			if to - from < 1.5:
				continue
			var tilt := _luck.randf_range(-0.6, 0.6)
			_stroke(back * PackedVector2Array([Vector2(from, y - tilt), Vector2((from + to) * 0.5, y + _luck.randf_range(-0.4, 0.4)), Vector2(to, y + tilt)]), Color(tint, tint.a * _luck.randf_range(0.72, 1.0)), width, 0.4)
		y += gap * _luck.randf_range(0.8, 1.2)
	clock = start + seconds
	speed = pace


# Yatay çizginin yolu kestiği yerler, sıralı.
static func _crossings(loop: PackedVector2Array, y: float) -> PackedFloat32Array:
	var hits := PackedFloat32Array()
	for i in loop.size() - 1:
		var a := loop[i]
		var b := loop[i + 1]
		if (a.y <= y) != (b.y <= y):
			hits.append(a.x + (b.x - a.x) * (y - a.y) / (b.y - a.y))
	hits.sort()
	return hits


# Aralıklardan boşlukları çıkarır.
static func _carve(spans: PackedFloat32Array, gaps: PackedFloat32Array) -> PackedFloat32Array:
	for k in range(0, gaps.size() - 1, 2):
		var left := PackedFloat32Array()
		for i in range(0, spans.size() - 1, 2):
			if gaps[k] > spans[i]:
				left.append_array([spans[i], minf(spans[i + 1], gaps[k])])
			if gaps[k + 1] < spans[i + 1]:
				left.append_array([maxf(spans[i], gaps[k + 1]), spans[i + 1]])
		spans = left
	return spans


## Küçük dolu yuvarlak (göz, düğme).
func dot(center: Vector2, r: float, tint := LEAD) -> void:
	flat(oval(center, r, r), tint)


# ---------------------------------------------------------------- el yazısı

static func measure(text: String, size: float) -> float:
	var at_x := 0.0
	for letter in text:
		at_x += _advance(letter)
	return maxf(0.0, at_x - 2.0) * size / 8.0


static func _advance(letter: String) -> float:
	if not LETTERS.has(letter):
		return 5.6
	var far := 0
	for part: String in (LETTERS[letter] as String).split("|"):
		for word in part.trim_prefix("~").split(" ", false):
			far = maxi(far, word.left(1).hex_to_int())
	return far + 2.5


## Yazıyı kalemle yazar. spot: ilk harfin tabanı. align 0 sol, 0.5 orta, 1 sağ.
func write(text: String, spot: Vector2, size := 13.0, tint := LEAD, width := 1.5, align := 0.0, twice := 1) -> void:
	var unit := size / 8.0
	var x := spot.x - measure(text, size) * align
	for letter in text:
		if LETTERS.has(letter):
			var hop := Vector2(x, spot.y + _luck.randf_range(-0.5, 0.5) * unit * 0.7)
			var lean := _luck.randf_range(-0.03, 0.03)
			for part: String in (LETTERS[letter] as String).split("|"):
				var raw := PackedVector2Array()
				for word in part.trim_prefix("~").split(" ", false):
					var cell := Vector2(word.left(1).hex_to_int(), word.right(1).hex_to_int() - 11)
					raw.append(place * (hop + (cell * unit).rotated(lean) + Vector2(_luck.randf_range(-0.22, 0.22), _luck.randf_range(-0.22, 0.22)) * unit))
				ink(round_off(raw, false, 2.0) if part.begins_with("~") else raw, tint, width, twice)
		x += _advance(letter) * unit


func mesh() -> ArrayMesh:
	var out := ArrayMesh.new()
	if _spots.is_empty():
		return out
	var parts := []
	parts.resize(Mesh.ARRAY_MAX)
	parts[Mesh.ARRAY_VERTEX] = _spots
	parts[Mesh.ARRAY_TEX_UV] = _marks
	parts[Mesh.ARRAY_COLOR] = _tints
	parts[Mesh.ARRAY_INDEX] = _faces
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, parts)
	return out


## Kalemin ucu o an nerede (trace açıkken çizilenlerden).
func tip(moment: float) -> Vector2:
	if trail.is_empty():
		return Vector2.ZERO
	var low := 0
	var high := trail.size() - 1
	while low < high:
		var middle := (low + high + 1) / 2
		if trail[middle][0] <= moment:
			low = middle
		else:
			high = middle - 1
	if low + 1 >= trail.size():
		return trail[low][1]
	var a: Array = trail[low]
	var b: Array = trail[low + 1]
	return (a[1] as Vector2).lerp(b[1], clampf((moment - a[0]) / maxf(0.0001, b[0] - a[0]), 0.0, 1.0))
