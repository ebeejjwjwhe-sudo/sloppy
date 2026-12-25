extends "res://scripts/opening_pencil.gd"
## Mürekkep fırçası: ciddi sahnelerin çizim dili (LOCK IN, Bittekin'in geçmişi). Kurşun kalemin yol yazımını
## ("10,20 30,40 z") kullanır ama çizgi incelip kalınlaşır, gölge düz siyahtır, ışık ayrı bir renktir.
## Kaynama (boil): aynı parça iki ayrı tohumla kurulur, film ikisi arasında gidip gelir.

const NIGHT := Color("0b0910")
const BONE := Color("f1e4c6")
const BLOOD := Color("c22a20")


func _init(luck := 1) -> void:
	super(luck)
	shake = 0.0


## Yakın planda köşe göstermeyen yuvarlak (aynalı yerleşimde de).
func oval(center: Vector2, rx: float, ry: float, turn := 0.0, from := 0.0, sweep := TAU) -> PackedVector2Array:
	var out := PackedVector2Array()
	var bits := clampi(ceili((rx + ry) * absf(place.get_scale().y) * absf(sweep) / 5.0), 10, 72)
	for i in bits + 1:
		out.append(place * (center + (Vector2.from_angle(from + sweep * i / bits) * Vector2(rx, ry)).rotated(turn)))
	if absf(sweep) >= TAU:
		out[bits] = out[0]
	return out


## Sivrilen fırça çizgisi. head/tail: başta ve sonda sivrilen pay (0 küt).
func brush(source: Variant, width := 3.0, tint := NIGHT, head := 0.35, tail := 0.5) -> void:
	var way := path(source)
	if way.size() < 2:
		return
	var total := 0.0
	for i in way.size() - 1:
		total += way[i].distance_to(way[i + 1])
	var base := _spots.size()
	var gone := 0.0
	var a := _luck.randf() * TAU
	for i in way.size():
		if i > 0:
			gone += way[i - 1].distance_to(way[i])
		var on := gone / maxf(total, 0.01)
		var side := (way[mini(i + 1, way.size() - 1)] - way[maxi(i - 1, 0)]).normalized().orthogonal()
		var body := 1.0
		if head > 0.0:
			body = minf(body, sqrt(clampf(on / head, 0.0, 1.0)))
		if tail > 0.0:
			body = minf(body, sqrt(clampf((1.0 - on) / tail, 0.0, 1.0)))
		body = maxf(0.03, body) * width * 0.5 * fat * (0.94 + 0.1 * sin(gone * 0.13 + a))
		var spot := way[i] + side * 0.35 * sin(gone * 0.07 + a)
		_spots.append(spot + side * body)
		_spots.append(spot - side * body)
		for k in 2:
			_marks.append(Vector2(0, 9))
			_tints.append(tint)
		if i > 0:
			var k := base + i * 2
			_faces.append_array([k - 2, k - 1, k, k - 1, k + 1, k])


## Boya + dış çizgi.
func form(source: Variant, fill: Color, width := 2.6, tint := NIGHT) -> void:
	flat(source, fill)
	brush(source, width, tint, 0.0, 0.0)


## Düz renk geçişi: from noktasında a, to noktasında b.
func wash(source: Variant, a: Color, b: Color, from: Vector2, to: Vector2) -> void:
	var way := path(source)
	if way.size() > 1 and way[0].is_equal_approx(way[-1]):
		way = way.slice(0, -1)
	var corners := Geometry2D.triangulate_polygon(way)
	var base := _spots.size()
	var start := place * from
	var axis := place * to - start
	for spot in way:
		_spots.append(spot)
		_marks.append(Vector2(0, 9))
		_tints.append(a.lerp(b, clampf((spot - start).dot(axis) / axis.length_squared(), 0.0, 1.0)))
	for corner in corners:
		_faces.append(base + corner)


## Tüylenme: yol boyunca reach yönüne sivrilen kısa çizgiler (mangada gölgenin kenarı).
func feather(source: Variant, reach: Vector2, gap := 4.0, width := 2.0, tint := NIGHT, mess := 0.35) -> void:
	var way := path(source)
	var throw := place.basis_xform(reach)
	var left := 0.0
	for i in way.size() - 1:
		var span := way[i].distance_to(way[i + 1])
		while left < span:
			var spot := way[i].lerp(way[i + 1], left / span)
			var far := throw * (1.0 + _luck.randf_range(-mess, mess))
			var bow := far.orthogonal() * _luck.randf_range(0.02, 0.09)
			var keep := place
			place = Transform2D.IDENTITY
			brush(PackedVector2Array([spot, spot + far * 0.5 + bow, spot + far]), width, tint, 0.0, 0.9)
			place = keep
			left += gap * fat * _luck.randf_range(0.75, 1.3)
		left -= span


## Mürekkep sıçraması.
func splat(center: Vector2, reach: float, count: int, tint := NIGHT, aim := INF) -> void:
	for i in count:
		var turn := _luck.randf() * TAU if aim == INF else aim + _luck.randfn(0.0, 0.35)
		var far := reach * pow(_luck.randf(), 1.6)
		var r := maxf(0.5, (1.0 - far / reach) * _luck.randf_range(1.0, 4.5))
		flat(oval(center + Vector2.from_angle(turn) * far, r * _luck.randf_range(1.0, 1.9), r, turn), tint)


## Çizilenlerin yarısını atar: eğik bir hattın üstü (top) ya da altı kalır. Kesilen bitler için.
func cleave(top: bool) -> void:
	var low := INF
	var high := -INF
	for spot in _spots:
		low = minf(low, spot.y)
		high = maxf(high, spot.y)
	var middle := (low + high) * 0.5
	var kept := PackedInt32Array()
	for i in range(0, _faces.size(), 3):
		var heart := (_spots[_faces[i]] + _spots[_faces[i + 1]] + _spots[_faces[i + 2]]) / 3.0
		if (heart.y < middle - heart.x * 0.45) == top:
			kept.append_array([_faces[i], _faces[i + 1], _faces[i + 2]])
	_faces = kept
