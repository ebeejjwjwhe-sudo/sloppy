class_name W3Cizgi
extends RefCounted
## Fareyle çizilen tek çizgiyi okur ve bozar. Oyun kuralı içermez; BAŞYAPIT kullanır.
## read() her zaman bir şey döndürür: elle çizilen şekil bozuk da olsa en yakın türe sayılır, "olmadı" diye bir şey yoktur.

const DOTS := 32
const KINDS: Array[String] = ["cizgi", "daire", "ucgen", "zikzak", "sarmal"]


static func length(points: PackedVector2Array) -> float:
	var sum := 0.0
	for i in range(1, points.size()):
		sum += points[i].distance_to(points[i - 1])
	return sum


## Çizginin üstünde eşit aralıklı noktalar.
static func even(points: PackedVector2Array, count := DOTS) -> PackedVector2Array:
	var result := PackedVector2Array()
	if points.is_empty():
		return result
	var gap := length(points) / float(count - 1)
	if gap < 0.001:
		result.resize(count)
		result.fill(points[0])
		return result
	result.append(points[0])
	var due := gap
	for i in range(1, points.size()):
		var part := points[i].distance_to(points[i - 1])
		while part > 0.0 and due <= part and result.size() < count:
			result.append(points[i - 1].lerp(points[i], due / part))
			due += gap
		due -= part
	while result.size() < count:
		result.append(points[-1])
	return result


static func box(points: PackedVector2Array) -> Rect2:
	if points.is_empty():
		return Rect2()
	var area := Rect2(points[0], Vector2.ZERO)
	for point in points:
		area = area.expand(point)
	return area


static func area_of(points: PackedVector2Array) -> float:
	var sum := 0.0
	for i in points.size():
		sum += points[i].cross(points[(i + 1) % points.size()])
	return absf(sum) * 0.5


## Her noktayı komşularına yaklaştırır; uçlar yerinde kalır.
static func smooth(points: PackedVector2Array) -> PackedVector2Array:
	var result := points.duplicate()
	for i in range(1, points.size() - 1):
		result[i] = points[i - 1] * 0.25 + points[i] * 0.5 + points[i + 1] * 0.25
	return result


## {kind, pts (DOTS nokta), at (ortası), size (yarıçapı), long (boyu), way (baştan sona yön)}
static func read(points: PackedVector2Array) -> Dictionary:
	if points.is_empty():
		return {"kind": "nokta", "pts": PackedVector2Array(), "at": Vector2.ZERO, "size": 0.0, "long": 0.0, "way": Vector2.ZERO}
	var long := length(points)
	var pts := even(points)
	var area := box(pts)
	var result := {"kind": "cizgi", "pts": pts, "at": area.get_center(), "size": area.size.length() * 0.5, "long": long, "way": (pts[-1] - pts[0]).normalized()}
	if long < 24.0:
		result.kind = "nokta"
		return result
	# Elin titremesi boyu şişirir: tür, yumuşatılmış çizgiden okunur.
	var soft := smooth(smooth(pts))
	var straight := pts[0].distance_to(pts[-1]) / maxf(0.001, length(soft))
	if straight > 0.9:
		return result
	# Titreyen el dönüş sayılmasın diye yön ikişer noktadan okunur.
	var turn := 0.0
	var bend := 0.0
	for i in range(2, DOTS - 2, 2):
		var angle := (soft[i] - soft[i - 2]).angle_to(soft[i + 2] - soft[i])
		turn += angle
		bend += absf(angle)
	if absf(turn) > TAU * 1.4:
		result.kind = "sarmal"
	elif straight < 0.24 and absf(turn) > PI * 0.75:
		# Üçgen, kutusunun en çok yarısını doldurur; daire dörtte üçünü.
		result.kind = "ucgen" if area_of(pts) < area.get_area() * 0.63 else "daire"
	elif bend - absf(turn) > 1.1:
		result.kind = "zikzak"
	elif absf(turn) > PI * 1.1:
		result.kind = "daire"
	return result


## İki çizgi kesişiyor ya da birbirine bu kadar yakın mı?
static func crosses(one: PackedVector2Array, two: PackedVector2Array, near := 7.0) -> bool:
	if one.is_empty() or two.is_empty() or not box(one).grow(near).intersects(box(two).grow(near)):
		return false
	for i in range(1, one.size()):
		for k in range(1, two.size()):
			if Geometry2D.segment_intersects_segment(one[i - 1], one[i], two[k - 1], two[k]) != null:
				return true
	for point in one:
		if gap(two, point) < near:
			return true
	return false


## Noktanın çizgiye uzaklığı (from-to: çizginin yalnız o parçası, 0-1).
static func gap(points: PackedVector2Array, spot: Vector2, from := 0.0, to := 1.0) -> float:
	var best := INF
	var last := points.size() - 1
	for i in range(maxi(1, ceili(from * last)), floori(to * last) + 1):
		best = minf(best, Geometry2D.get_closest_point_to_segment(spot, points[i - 1], points[i]).distance_to(spot))
	return best


## Yapay zekânın kopyası: aynı çizgi, biraz büyük, titrek ve üstünde fazladan parmaklar.
static func slop(points: PackedVector2Array, power: float, dice: RandomNumberGenerator) -> PackedVector2Array:
	var result := PackedVector2Array()
	var middle := box(points).get_center()
	var stretch := Vector2(dice.randf_range(1.0, 1.35), dice.randf_range(0.9, 1.3))
	var wave := dice.randf() * TAU
	var fingers := 1 + int(power * 4.0)
	var spots: Array[int] = []
	for i in fingers:
		spots.append(dice.randi_range(3, points.size() - 4))
	for i in points.size():
		var side := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).orthogonal().normalized()
		var spot := (points[i] - middle) * stretch + middle + side * sin(wave + i * 1.7) * 3.5 * power
		result.append(spot)
		if i in spots:
			var tip := spot + side * dice.randf_range(12.0, 20.0) * (1.0 if dice.randf() < 0.5 else -1.0)
			result.append(tip)
			result.append(spot)
	return result


static func moved(points: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	return Transform2D(0.0, by) * points


## Örnek şekil (robot, ders ve alttaki tarif şeridi): ortası sıfırda, yarıçapı 1.
static func sample(kind: String) -> PackedVector2Array:
	var result := PackedVector2Array()
	match kind:
		"daire":
			for i in 33:
				result.append(Vector2.from_angle(TAU * i / 32.0 - PI * 0.5))
		"ucgen":
			result.append_array([Vector2(0, -1), Vector2(0.95, 0.8), Vector2(-0.95, 0.8), Vector2(0, -1)])
		"zikzak":
			result.append_array([Vector2(-1, -0.6), Vector2(-0.35, 0.65), Vector2(0.1, -0.65), Vector2(0.45, 0.65), Vector2(1, -0.6)])
		"sarmal":
			for i in 49:
				result.append(Vector2.from_angle(TAU * 2.25 * i / 48.0) * (0.12 + 0.88 * i / 48.0))
		_:
			result.append_array([Vector2(-1, 0.5), Vector2(1, -0.5)])
	return result
