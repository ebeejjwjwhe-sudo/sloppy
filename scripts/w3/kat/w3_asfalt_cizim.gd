extends RefCounted
## AKORDİYON ASFALT'ın görünüşü: yol gerçek 3B şerittir. Her karede uzaktan yakına dilim dilim yansıtılır; araçlar dilimlerin arasına kendi uzaklıklarında girer.
## Kat (ridge), tepe (hill), viraj (bend), göğe kıvrılma (curl) ve halka (loop) hep aynı spot() işlevinden geçer, araçlar da yolla birlikte kıvrılır.

const Yol := preload("res://scripts/w3/kat/w3_asfalt_yol.gd")
const HALF := 5.4
const FOCUS := 300.0
const BACK := 6.0
const NEAR := -3.2
const ASPHALT: Array[Color] = [Color("4b4666"), Color("433e5d")]
## Yolun geçtiği dört yer: ay ışığı, küf ve çöl araya girer, ufuk hep aynı kalmaz. {iki yer rengi, pus, gökyüzü boyası}
const PLACES: Array[Array] = [
	[Color("5b2f7e"), Color("522a74"), Color("e0607e"), Color(1, 1, 1)],
	[Color("205070"), Color("1b4766"), Color("4fa8b8"), Color(0.5, 0.86, 1.15)],
	[Color("9a5138"), Color("8b4832"), Color("f2a45c"), Color(1.25, 0.95, 0.6)],
	[Color("2f6a4e"), Color("295f46"), Color("9ccf86"), Color(0.72, 1.1, 0.72)],
]
const PLACE_LONG := 450.0
const KERB: Array[Color] = [Color("fff1dc"), Color("e8434f")]
const LINE := Color("fff1c8")
const CURL_AT := 15.0
const LOOP_AT := 34.0

var k: Node2D
var flash := 0.0
## Sıra kazanınca rakam zıplar.
var cheer := 0.0
var horizon := 150.0
var tall := 3.2
var eye := 0.0
var turn := 0.0
## Küvetin altındaki tümseğin yüksekliği: göz de onunla kalkar, yolun önü açıkta kalmaz.
var ground := 0.0
var GROUND: Array[Color] = [Color("5b2f7e"), Color("522a74")]
var HAZE := Color("e0607e")
var _air := Color.WHITE
## YOL AYAĞA KALKTI: duvarın dibine uzaklık, ne kadar kalktığı, gözün duvara dönüşü, tavana dönüş (1 yer, -1 tavan), göğün kayması.
var wall := INF
var bend_at := INF
var rise := 0.0
var cam := 0.0
var flip := 1.0
var sink := 0.0
var _shake := Vector2.ZERO
var _pts := PackedVector2Array()
var _tints := PackedColorArray()
var _index := PackedInt32Array()
var _sky_x := 0.0
var _lean := 0.0


func tick(delta: float) -> void:
	flash = maxf(0.0, flash - delta * 3.0)
	cheer = maxf(0.0, cheer - delta * 2.0)
	horizon = lerpf(150.0, 214.0, k.curl)
	tall = lerpf(3.2, 2.2, k.curl)
	eye = lerpf(eye, k.x * HALF * 0.72, minf(1.0, delta * 10.0))
	ground = _bump_up(0.0)
	turn = 0.9 * sin(k.s * TAU / 450.0) + 0.5 * sin(k.s * TAU / 300.0 + 1.0)
	_sky_x = fposmod(_sky_x + turn * k.v * delta * 0.7, 960.0)
	_lean = lerpf(_lean, k._bend_now * 0.05, minf(1.0, delta * 8.0))
	_tint_place()
	_look(delta)


func _tint_place() -> void:
	var at: float = fposmod(k.s / PLACE_LONG, PLACES.size())
	var here: Array = PLACES[int(at)]
	var next: Array = PLACES[(int(at) + 1) % PLACES.size()]
	var mix := clampf((fposmod(at, 1.0) - 0.85) / 0.15, 0.0, 1.0)
	GROUND[0] = here[0].lerp(next[0], mix)
	GROUND[1] = here[1].lerp(next[1], mix)
	HAZE = here[2].lerp(next[2], mix)
	_air = here[3].lerp(next[3], mix)


## Ayağa kalkan yola göre göz nerede durur.
func _look(delta: float) -> void:
	if k.stand.is_empty():
		wall = INF
		bend_at = INF
		rise = 0.0
		cam = move_toward(cam, 0.0, delta * 4.0)
		flip = move_toward(flip, 1.0, delta * 5.0)
		sink = lerpf(sink, 0.0, minf(1.0, delta * 5.0))
		return
	var t: float = k.stand.t
	match str(k.stand.phase):
		"kalk":
			wall = maxf(0.0, float(k.stand.from) - k.s)
			bend_at = wall
			rise = ease(clampf(t / 1.0, 0.0, 1.0), -2.2)
			cam = smoothstep(1.7, 2.8, t)
		"duvar":
			wall = -99.0
			bend_at = 0.0
			rise = 1.0
			cam = 1.0
			sink = 210.0 * pow(t / 8.5, 0.55)
		"ters":
			wall = -99.0
			cam = 1.0 - smoothstep(0.0, 0.7, t)
			flip = lerpf(1.0, -1.0, smoothstep(0.1, 0.8, t))
			horizon = lerpf(150.0, 218.0, smoothstep(0.0, 0.7, t))
			sink = lerpf(210.0, 176.0, minf(1.0, t))
			# Tavanın sonu yere doğru kıvrılır: iniş yaklaşıyor.
			rise = smoothstep(5.6, 7.0, t) if t > 0.8 else 0.0
			bend_at = lerpf(80.0, 0.0, clampf((t - 5.6) / 1.9, 0.0, 1.0))
		"in":
			wall = -99.0
			rise = 0.0
			cam = 0.0
			flip = lerpf(-1.0, 1.0, smoothstep(0.0, 0.7, t))
			horizon = lerpf(218.0, 150.0, smoothstep(0.0, 0.7, t))
			sink = 176.0 * (1.0 - t / 0.7)
	if absf(flip) < 0.06:
		flip = 0.06


## Yol ve üstündekiler için dönüşüm: tavandayken resim ufuktan aşağı katlanır.
func _xf(at: Vector2, spin := 0.0, size := Vector2.ONE) -> void:
	if flip >= 0.999:
		k.draw_set_transform(at, spin, size)
		return
	var base := Transform2D(Vector2(1, 0), Vector2(0, flip), Vector2(0, horizon * (1.0 - flip)))
	k.draw_set_transform_matrix(Transform2D(0.0, _shake) * base * Transform2D(0.0, -_shake) * Transform2D(spin, size, 0.0, at))


func _over(at: Vector2) -> Vector2:
	return Vector2(at.x, horizon + (at.y - horizon) * flip) if flip < 0.999 else at


func hill(at: float) -> float:
	return 1.9 * sin(at * TAU / 180.0) + 1.1 * sin(at * TAU / 100.0 + 0.7)


## Gözün gördüğü uzaklık + yolun enindeki yer (-1..1) + yükseklik -> ekran.
func spot(far: float, side: float, up: float) -> Vector2:
	var at := put(far, side * HALF, up)
	return _over(Vector2(at.x, at.y))


## x, y ekran; z ölçek (metre başına piksel; 0 ise görünmez).
func put(far: float, across: float, up: float) -> Vector3:
	var base: float = ground + hill(k.s) + 0.4 * (hill(k.s + 8.0) - hill(k.s))
	var high := (hill(k.s + far) - base + ground) * clampf(far / 30.0, 0.0, 1.0) * (1.0 - cam) - ground
	var deep := far
	var near: float = k.stand_near()
	if near > 0.0 and far > 50.0:
		high += near * near * 16.0 * pow((far - 50.0) / 60.0, 2.0)
	if far > bend_at and rise > 0.0 and cam < 1.0:
		var r := 7.0
		var a := minf((far - bend_at) / r, PI * 0.5 * rise * (1.0 - cam))
		var rest := far - bend_at - a * r
		deep = bend_at + (r - up) * sin(a) + rest * cos(a)
		high = high * (1.0 - rise) + (r - up) * (1.0 - cos(a)) + rest * sin(a)
	elif k.loop > 0.0 and far > LOOP_AT:
		var r: float = 9.5
		var lap := (far - LOOP_AT) / r
		if lap < TAU:
			var a: float = lap * k.loop
			deep = LOOP_AT + r * sin(a) + (far - LOOP_AT) * (1.0 - k.loop)
			high += (r - up) * (1.0 - cos(a)) + 0.0
			up *= 1.0
			across += a * 0.9
		else:
			deep = far - TAU * r * k.loop
			across += TAU * 0.9 * k.loop
	elif k.curl > 0.02 and far > CURL_AT:
		var r: float = 34.0 / k.curl
		var a := minf((far - CURL_AT) / r, 2.6)
		deep = CURL_AT + (r - up) * sin(a)
		high = high * (1.0 - k.curl) + (r - up) * (1.0 - cos(a))
	var lean := 0.698 * cam
	var back := lerpf(BACK, 5.73, cam)
	var drop := lerpf(tall, 8.73, cam) - high - up
	var z := (deep + back) * cos(lean) + drop * sin(lean)
	if z < 1.2:
		return Vector3(-900, -900, 0)
	var bend: float = turn * far * far * 0.0035 * (1.0 - k.curl * 0.7) * (1.0 - 0.7 * cam) * (1.0 - 0.8 * rise)
	var scale := FOCUS / z
	return Vector3(320.0 + (across + bend - eye) * scale, lerpf(horizon, 200.0, cam) + (drop * cos(lean) - (deep + back) * sin(lean)) * scale, scale)


## Yolun o yerdeki dikliği (radyan): araba yolla birlikte döner.
func tilt(far: float) -> float:
	if far > bend_at and rise > 0.0:
		return minf((far - bend_at) / 7.0, PI * 0.5 * rise) * (1.0 - cam)
	if k.curl > 0.02 and far > CURL_AT:
		return minf((far - CURL_AT) * k.curl / 34.0, 2.6)
	if k.loop > 0.0 and far > LOOP_AT and far < LOOP_AT + TAU * 9.5:
		return (far - LOOP_AT) / 9.5 * k.loop
	return 0.0


func at_car(car: Dictionary) -> Vector2:
	var rel: float = float(car.s) - k.s
	return spot(k.geo(rel), float(car.x), float(car.y) + 0.8 + k.ridge(rel))


func me() -> Vector2:
	var at := put(0.0, k.x * HALF, k.y + ground)
	return _over(Vector2(at.x, at.y - 40.0))


# ---------------------------------------------------------------- çizim

func draw() -> void:
	var shake: Vector2 = k.shift()
	_shake = shake
	k.draw_set_transform(shake)
	_sky()
	_xf(shake)
	_road(shake)
	_player(shake)
	k.draw_set_transform(shake)
	_front()
	k.draw_set_transform(Vector2.ZERO)
	_panel()


func _sky() -> void:
	var page := W3Art.texture("asfalt_gok")
	k.draw_rect(Rect2(-20, 0, 680, 380), Color("2a1a5e"))
	if page == null:
		return
	var top := (150.0 if sink > 0.5 else horizon) - 188.0 + sink
	k.draw_rect(Rect2(-20, 0, 680, 380), Color("2a1a5e") * _air)
	if sink > 4.0:
		for i in 46:
			var at := Vector2(fposmod(i * 137.5 - _sky_x * 0.2, 650.0), fposmod(i * 61.7 + sink * (0.4 + 0.1 * (i % 5)), 360.0))
			if at.y < top + 60.0:
				k.draw_rect(Rect2(at, Vector2.ONE * (1 + i % 3)), Color(1, 1, 0.9, minf(1.0, sink / 80.0) * (0.45 + 0.4 * sin(k.clock * 3.0 + i))))
	for i in 2:
		k.draw_texture(page, Vector2(-_sky_x + i * 960.0, top), _air)
	if cam > 0.5:
		# Tırmanırken yanlardan aşağı akan pamuklar: hız ve yükseklik buradan okunur.
		for i in 9:
			var deep := 0.6 + 0.2 * (i % 3)
			var at := Vector2((20.0 + 47.0 * (i / 2)) if i % 2 == 0 else (620.0 - 47.0 * (i / 2)), fposmod(i * 97.0 + k.s * 5.0 * deep, 460.0) - 50.0)
			for j in 3:
				k.draw_rect(Rect2(at + Vector2(-26 + 8 * j, -6 * j) * deep, Vector2(52 - 16 * j, 7) * deep), Color(HAZE.lightened(0.25 + 0.12 * j), 0.85))
	k.draw_rect(Rect2(-20, top + 198.0, 680, maxf(1.0, 380.0 - top)), GROUND[0].lerp(HAZE, 0.45))


func _quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, tint: Color) -> void:
	var n := _pts.size()
	_pts.append_array([a, b, c, d])
	_tints.append_array([tint, tint, tint, tint])
	_index.append_array([n, n + 1, n + 2, n, n + 2, n + 3])


func _flush() -> void:
	if _index.is_empty():
		return
	RenderingServer.canvas_item_add_triangle_array(k.get_canvas_item(), _index, _pts, _tints)
	_pts = PackedVector2Array()
	_tints = PackedColorArray()
	_index = PackedInt32Array()


## Uzaktan yakına: dilim, sonra o dilimde duran her şey.
func _road(shake: Vector2) -> void:
	var stops := PackedFloat32Array()
	var rel := NEAR
	var fold_end: float = k.ZONE + k.folds * k.FOLD if k.folds > 0.0 else -99.0
	while rel < k.FAR:
		stops.append(rel)
		if rel >= k.ZONE - 0.1 and rel < fold_end:
			rel += k.FOLD * 0.125
		else:
			rel += 1.0 if rel < 12.0 else 2.5 if rel < 50.0 else 5.0
	var items := _items()
	var next := 0
	var last := stops.size() - 1
	var far_l := _edge(stops[last], shake)
	for i in range(last - 1, -1, -1):
		var here := _edge(stops[i], shake)
		_slice(stops[i], stops[i + 1], here, far_l)
		far_l = here
		while next < items.size() and float(items[next].rel) >= stops[i]:
			_flush()
			_item(items[next], shake)
			next += 1
	_flush()
	_xf(shake)
	while next < items.size():
		_item(items[next], shake)
		next += 1


## Yolun bir kesiti: orta nokta, metre başına piksel, yükseklik.
func _edge(rel: float, _shake: Vector2) -> Vector3:
	var up: float = k.ridge(rel) + _bump_up(rel)
	return put(k.geo(rel), 0.0, up)


## Dalganın ve kasislerin yolda yaptığı tümsek.
func _bump_up(rel: float) -> float:
	var up := 0.0
	for wave: Dictionary in k.waves:
		var gap: float = (k.s + rel - float(wave.s)) / 3.4
		if absf(gap) < 2.5:
			up += exp(-gap * gap) * (0.9 + 0.45 * int(wave.power))
	for bump: Dictionary in k.yol.bumps:
		var gap: float = (_ahead(bump) - rel) / 2.0
		if absf(gap) < 2.5:
			up += exp(-gap * gap) * (0.35 + 0.22 * int(bump.lv))
	if k.jelly > 0.0 and rel > 3.0:
		up += 0.55 * minf(1.0, k.jelly) * (1.0 + sin(rel * 0.55 - k.clock * 14.0))
	return up


func _ahead(bump: Dictionary) -> float:
	return fposmod(float(bump.at) - k.s + 10.0, Yol.LAP) - 10.0


func _slice(rel: float, rel_far: float, a: Vector3, b: Vector3) -> void:
	if a.z <= 0.0 or b.z <= 0.0:
		return
	var at: float = k.s + rel
	var odd := int(floorf(at / 5.0)) % 2
	var haze := clampf((k.geo(rel) - 25.0) / 130.0, 0.0, 0.62)
	var climbing: float = tilt(k.geo(rel))
	# Eğim ışığı: bize bakan yüz açık, arkası koyu.
	var rise := (_edge_up(rel_far) - _edge_up(rel)) / maxf(0.4, k.geo(rel_far) - k.geo(rel))
	var light := clampf(rise * 0.3, -0.5, 0.36)
	# Katların dibi gölgeli, tepesi parlak: akordiyon gibi okunur.
	var up: float = k.ridge(rel)
	if k.folds > 0.0 and rel >= k.ZONE and rel < k.ZONE + k.folds * k.FOLD:
		light = lerpf(-0.42, 0.28, fposmod((rel - k.ZONE) / k.FOLD, 0.5) * 2.0) if rise >= 0.0 else -0.5
		if up <= 0.02:
			light = -0.55
	if k.geo(rel) < wall and (climbing < 0.06 and k.loop < 0.05 or k.geo(rel) < CURL_AT):
		var y0 := maxf(a.y, b.y)
		_quad(Vector2(-30, a.y + 1.0), Vector2(-30, b.y), Vector2(670, b.y), Vector2(670, a.y + 1.0), GROUND[int(floorf(at / 10.0)) % 2].lerp(HAZE, haze))
		if y0 > a.y + 0.01:
			return
	var wide_a := HALF * a.z
	var wide_b := HALF * b.z
	var over_warn: bool = k.holding and not k.wild() and k._over > k.OVER - 0.4 and k.folds > 0.0 and rel >= k.ZONE and rel < k.ZONE + k.folds * k.FOLD
	var over_mix := (0.35 + 0.35 * sin(k.clock * 38.0)) if over_warn else 0.0
	var jitter := (sin(k.clock * 65.0 + rel) * 3.0) if over_warn else 0.0
	for hole: Dictionary in k.holes:
		if at > float(hole.from) and at < float(hole.to):
			return
	if k.geo(rel) >= wall:
		# Ayaktaki yolun yanında kalınlığı ve demirleri görünür.
		for side: float in [-1.0, 1.0]:
			_quad(Vector2(a.x + side * wide_a * 1.1, a.y + 1.0), Vector2(b.x + side * wide_b * 1.1, b.y - 0.7), Vector2(b.x + side * (wide_b * 1.1 + b.z * 0.9), b.y - 0.7), Vector2(a.x + side * (wide_a * 1.1 + a.z * 0.9), a.y + 1.0), Color("2b2047") if odd else Color("6d5a94"))
	var kerb: Color = KERB[odd].lerp(HAZE, haze)
	if over_warn:
		kerb = kerb.lerp(RetroUI.ACCENT_RED, over_mix)
	_quad(Vector2(a.x + jitter - wide_a * 1.1, a.y + 1.0), Vector2(b.x + jitter - wide_b * 1.1, b.y - 0.7), Vector2(b.x + jitter + wide_b * 1.1, b.y - 0.7), Vector2(a.x + jitter + wide_a * 1.1, a.y + 1.0), _lit(kerb, light))
	var patch_edge := fposmod(at, 25.0) < 0.9
	for lane in 3:
		var l := -1.0 + lane * 2.0 / 3.0
		var r := l + 2.0 / 3.0
		var tint: Color = ASPHALT[odd]
		var m: int = _mat(rel, at, lane)
		if m >= 0:
			tint = Yol.TINT[m].darkened(0.08 + 0.1 * odd)
			if m == 3 and int(floorf(at / 2.5)) % 2 == 0:
				tint = Color("e08a1e")
			elif m == 1 and int(floorf(at / 5.0 + lane)) % 3 == 0:
				tint = tint.lightened(0.35)
			elif m == 0 and odd:
				tint = tint.lightened(0.18)
			if patch_edge:
				tint = tint.lightened(0.5)
		tint = _lit(tint.lerp(HAZE, haze), light)
		if over_warn:
			tint = tint.lerp(RetroUI.ACCENT_RED, over_mix)
		_quad(Vector2(a.x + jitter + wide_a * l, a.y + 1.0), Vector2(b.x + jitter + wide_b * l, b.y - 0.9), Vector2(b.x + jitter + wide_b * r, b.y - 0.9), Vector2(a.x + jitter + wide_a * r, a.y + 1.0), tint)
	if int(floorf(at / 4.0)) % 2 == 0:
		for l: float in [-1.0 / 3.0, 1.0 / 3.0]:
			_quad(Vector2(a.x + jitter + wide_a * (l - 0.012), a.y), Vector2(b.x + jitter + wide_b * (l - 0.012), b.y - 0.9), Vector2(b.x + jitter + wide_b * (l + 0.012), b.y - 0.9), Vector2(a.x + jitter + wide_a * (l + 0.012), a.y), (RetroUI.ACCENT_RED if over_warn else LINE).lerp(HAZE, haze))
	for wave: Dictionary in k.waves:
		if absf(at - float(wave.s)) < 1.6:
			_quad(Vector2(a.x - wide_a, a.y), Vector2(b.x - wide_b, b.y), Vector2(b.x + wide_b, b.y), Vector2(a.x + wide_a, a.y), Color(1, 1, 0.9, 0.5))


func _edge_up(rel: float) -> float:
	return k.ridge(rel) + _bump_up(rel)


func _lit(tint: Color, light: float) -> Color:
	return tint.lightened(light) if light > 0.0 else tint.darkened(-light)


## Katın içindeki renk katlandığı andaki renktir; dışarıdaki yolun kendi rengi.
func _mat(rel: float, at: float, lane: int) -> int:
	if k.folds > 0.0 and rel >= k.ZONE and rel < k.ZONE + k.folds * k.FOLD:
		var n := int((rel - k.ZONE) / k.FOLD)
		return k.mats[n] if n < k.mats.size() else k.mat_at(at, k.lane_of(k.x))
	for bump: Dictionary in k.yol.bumps:
		var gap := _ahead(bump) - rel
		if absf(gap) < 3.4:
			var kind := int(bump.kind)
			return kind - 6 if kind >= 6 else int(Yol.PAIRS[kind][0 if gap > 0.0 else 1])
	return k.mat_at(at, lane)


## Yolda duran, uçan her şey; uzaktan yakına.
func _items() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for car: Dictionary in k.cars:
		var rel: float = float(car.s) - k.s
		if rel > NEAR - 2.0 and rel < k.FAR:
			out.append({"rel": rel, "car": car})
	for i in 14:
		var gap := 12.0
		var rel: float = i * gap - fposmod(k.s, gap)
		var n := int((k.s + rel) / gap + 0.5)
		for side: float in [-1.0, 1.0]:
			out.append({"rel": rel, "deco": posmod(n * 7 + (3 if side > 0 else 0), 9), "side": side})
	for bump: Dictionary in k.yol.bumps:
		var rel := _ahead(bump)
		if rel > 0.0 and rel < k.FAR:
			out.append({"rel": rel, "bump": bump})
	for slab: Dictionary in k.slabs:
		out.append({"rel": float(slab.s) - k.s, "slab": slab})
	for item: Dictionary in k.things:
		out.append({"rel": float(item.s) - k.s, "thing": item})
	if not k.truck.is_empty():
		out.append({"rel": float(k.truck.s) - k.s, "truck": k.truck})
	if not k.zep.is_empty():
		out.append({"rel": float(k.zep.s) - k.s, "zep": k.zep})
	if not k.giant.is_empty():
		out.append({"rel": float(k.giant.s) - k.s, "giant": k.giant})
	if k.finale.get("kind", -1) == 0 and k.finale.has("front"):
		out.append({"rel": float(k.finale.front) - k.s, "roll": true})
	if k.curl > 0.5:
		out.append({"rel": 62.0, "twin": true})
	if k.asks("birinci"):
		out.append({"rel": k.race_left(), "gate": true})
	out = out.filter(func(item: Dictionary) -> bool: return float(item.rel) < k.FAR and float(item.rel) > -3.0)
	out.sort_custom(func(one: Dictionary, two: Dictionary) -> bool: return float(one.rel) > float(two.rel))
	return out


## Ayağı yere basan resim: at zemindeki nokta, high metre.
func _sprite(sheet: String, frame: int, rel: float, side: float, up: float, high: float, shake: Vector2, spin := 0.0, tint := Color.WHITE, squash := Vector2.ONE) -> Vector3:
	var far: float = k.geo(rel)
	var on: float = up + k.ridge(rel) + _bump_up(rel)
	var at := put(far, side * HALF, on)
	var page := W3Art.texture(sheet)
	if at.z <= 0.0 or page == null or at.y < -160.0:
		return at
	var from := W3Art.cell(sheet, frame)
	var size := high * at.z / from.size.y
	var lean := tilt(far)
	var flip := 1.0 if lean < PI * 0.55 else -1.0
	var haze := clampf((far - 30.0) / 150.0, 0.0, 0.5)
	_xf(Vector2(at.x, at.y) + shake + Vector2(0, -high * at.z * 0.5 * flip if spin != 0.0 else 0.0), spin, Vector2(size * squash.x, size * squash.y * flip * maxf(0.6, absf(cos(lean)))))
	var place := Rect2(-from.size.x * 0.5, -from.size.y * (0.5 if spin != 0.0 else 1.0), from.size.x, from.size.y)
	k.draw_texture_rect_region(page, place, from, tint * Color.WHITE.lerp(HAZE, haze))
	_xf(shake)
	return at


func _shadow(rel: float, side: float, wide: float, shake: Vector2) -> void:
	var at := put(k.geo(rel), side * HALF, k.ridge(rel) + _bump_up(rel))
	if at.z <= 0.0 or at.z * wide < 2.0:
		return
	_xf(Vector2(at.x, at.y) + shake, 0.0, Vector2(1.0, 0.22))
	k.draw_circle(Vector2.ZERO, wide * at.z * 0.5, Color(0.07, 0.04, 0.16, 0.5))
	_xf(shake)


func _item(item: Dictionary, shake: Vector2) -> void:
	_xf(shake)
	var rel: float = item.rel
	if item.has("car"):
		_car(item.car, rel, shake)
	elif item.has("slab"):
		_slab(item.slab, rel)
	elif item.has("deco"):
		if k.geo(rel) < wall and (k.geo(rel) < CURL_AT or k.curl < 0.05 and k.loop < 0.05):
			var n: int = item.deco
			var frame := [0, 1, 0, 3, 5, 0, 4, 2, 5][n] as int
			_sprite("asfalt_sey", frame, rel, float(item.side) * (1.45 + 0.12 * (n % 3)), 0.0, 5.2 if frame == 0 else 2.6, shake)
	elif item.has("bump"):
		_arch(item.bump, rel, shake)
	elif item.has("thing"):
		var it: Dictionary = item.thing
		if it.kind == "top":
			_shadow(rel, it.x, 3.4, shake)
			_sprite("asfalt_sey", 9, rel, it.x, 0.0, minf(4.4, 2.2 + 0.18 * it.ate.size()), shake, k.clock * 6.0)
		else:
			_sprite("asfalt_sey", 10, rel, it.x, -0.2, 2.6 if float(it.wait) > 0.0 else 3.8 + 0.5 * sin(k.clock * 40.0), shake)
	elif item.has("truck"):
		_shadow(rel, k.truck.x, 3.4, shake)
		var gulp: float = k.truck.gulp
		var at := _sprite("asfalt_araba", 22, rel, k.truck.x, 0.0, 4.4, shake, 0.0, Color.WHITE, Vector2(1.0 + gulp * 0.6, 1.0 - gulp * 0.5))
		if at.z > 0.0:
			_arrow(Vector2(at.x, at.y - 4.4 * at.z - 7.0), Color("9be36b"))
	elif item.has("zep"):
		var at := _sprite("asfalt_sey", 6, rel, k.zep.x, 6.6, 5.6, shake, 0.0, Color.WHITE if float(k.zep.hurt) <= 0.0 else Color("ff9a9a"))
		if at.z > 0.0:
			for i in int(k.zep.hp):
				k.draw_rect(Rect2(at.x - 14 + i * 6, at.y - 5.6 * at.z - 5.0, 4, 3), Color("ffc07a"))
	elif item.has("giant"):
		_shadow(rel, 0.0, 9.0, shake)
		var sore: float = k.giant.sore
		var at := _sprite("asfalt_araba", 10, rel, 0.0, 0.0, 10.5, shake, 0.0, Color.WHITE if sore <= 0.0 else Color("ffb0b0"), Vector2(1.0 + sore * 0.2, 1.0 - sore * 0.2))
		for i in int(k.giant.hp):
			k.draw_rect(Rect2(at.x - 22 + i * 16, at.y - 10.2 * at.z - 8.0, 13, 5), RetroUI.INK_BLACK)
			k.draw_rect(Rect2(at.x - 21 + i * 16, at.y - 10.2 * at.z - 7.0, 11, 3), Color("cbbcff"))
	elif item.has("gate"):
		_gate(rel)
	elif item.has("roll"):
		_roll(rel, shake)
	elif item.has("twin"):
		_sprite("asfalt_kuvet", 0, rel, -k.x, 0.0, 3.6, shake)


## Yoldan kopan parça: kendi renginde, dönerek uçan levha.
func _slab(slab: Dictionary, rel: float) -> void:
	var half := 2.3 * float(slab.size)
	var far: float = k.geo(rel)
	var turn: float = slab.turn
	var step := Vector2(cos(turn), sin(turn)) * half
	var mid: float = float(slab.x) * HALF
	var foot: float = float(slab.y) + 0.8
	var corners: Array[Vector3] = [put(far - step.x, mid - half, foot - step.y), put(far + step.x, mid - half, foot + step.y), put(far + step.x, mid + half, foot + step.y), put(far - step.x, mid + half, foot - step.y)]
	if corners.any(func(at: Vector3) -> bool: return at.z <= 0.0):
		return
	var tint: Color = Yol.TINT[int(slab.m)]
	var thick := Vector2(0, corners[0].z * 0.5)
	var p: Array[Vector2] = []
	for at in corners:
		p.append(Vector2(at.x, at.y))
	_quad(p[0] + thick, p[1] + thick, p[2] + thick, p[3] + thick, RetroUI.INK_BLACK)
	_quad(p[0], p[0] + thick, p[3] + thick, p[3], tint.darkened(0.5))
	_quad(p[0], p[1], p[2], p[3], tint.lightened(0.12 + 0.12 * sin(turn)))
	_quad(p[0].lerp(p[3], 0.46), p[1].lerp(p[2], 0.46), p[1].lerp(p[2], 0.54), p[0].lerp(p[3], 0.54), LINE)
	_flush()
	for i in 4:
		k.draw_line(p[i], p[(i + 1) % 4], RetroUI.INK_BLACK, 2.0)


func _car(car: Dictionary, rel: float, shake: Vector2) -> void:
	var high := 2.5 * float(car.size) * (1.0 + float(car.grow) * 0.7)
	# Uzaktaki uçuş nokta gibi kalmasın: havadaki araba en az avuç içi kadar görünür.
	var scale_here := put(k.geo(rel), 0.0, 0.0).z
	if scale_here > 0.0:
		high = maxf(high * 1.15, 19.0 / scale_here) if car.air else maxf(high, 8.0 / scale_here)
	var flat := float(car.flat) > 0.0
	if flat and rel < 1.0:
		return
	if not flat:
		_shadow(rel, car.x, 2.0 * float(car.size), shake)
	if car.fire and car.air:
		var at := put(k.geo(rel), float(car.x) * HALF, float(car.y))
		if at.z > 0.0:
			for i in 4:
				k.draw_circle(Vector2(at.x + sin(k.clock * 30.0 + i) * 2.0, at.y + i * at.z * 0.45), maxf(1.0, at.z * (0.5 - i * 0.1)), [Color("fff0a0"), Color("ffc52e"), Color("ff8a2c"), Color("e8434f")][i])
	var fade := Color.WHITE if not flat else Color(1, 1, 1, clampf(float(car.flat) * 2.0, 0.0, 1.0))
	var bob := 0.0 if car.air or flat else 0.05 * absf(sin(k.clock * 11.0 + float(car.worth) * 7.0))
	_sprite("asfalt_araba", int(car.n) * 2 + (1 if flat else 0), rel, car.x, float(car.y) + bob, high, shake, float(car.turn), fade)
	if float(car.ice) > 0.0:
		_sprite("asfalt_sey", 7, rel, car.x, 0.0, high * 1.05, shake, 0.0, Color(1, 1, 1, 0.75))
	if car.tar and car.air:
		var at := put(k.geo(rel), float(car.x) * HALF, float(car.y) + 0.8)
		var mid: Vector2 = car.wave.get("mid", Vector2(car.s, car.x))
		var to := put(k.geo(mid.x - k.s), mid.y * HALF, float(car.y) + 0.8)
		if at.z > 0.0 and to.z > 0.0:
			k.draw_line(Vector2(at.x, at.y), Vector2(to.x, to.y), Color(Yol.TINT[2], 0.8), maxf(1.5, at.z * 0.22))


## Kasisin tabelası; kaynaşmışsa yolun üstünde kemer.
func _arch(bump: Dictionary, rel: float, shake: Vector2) -> void:
	var tints := Yol.tints(bump.kind)
	if bump.fused:
		var foot := [put(k.geo(rel), -HALF * 1.12, 0.0), put(k.geo(rel), HALF * 1.12, 0.0), put(k.geo(rel), 0.0, 6.4)]
		if foot[0].z > 0.0 and k.geo(rel) > 1.0:
			var dots := PackedVector2Array()
			for i in 13:
				var a := PI - i * PI / 12.0
				dots.append(Vector2(foot[2].x + cos(a) * (foot[1].x - foot[0].x) * 0.5, foot[0].y - sin(a) * (foot[0].y - foot[2].y)))
			var thick := maxf(2.0, foot[0].z * 0.55)
			k.draw_polyline(dots, RetroUI.INK_BLACK, thick + 3.0)
			k.draw_polyline(dots.slice(0, 7), tints[0], thick)
			k.draw_polyline(dots.slice(6), tints[1], thick)
		_sprite("asfalt_yol", Yol.frame_of(bump.kind, true), rel, 0.0, 5.2, 2.6, shake)
		return
	if k.geo(rel) < 5.0:
		return
	for side: float in [-1.22, 1.22]:
		_sprite("asfalt_yol", Yol.frame_of(bump.kind), rel, side, 0.9, 1.6 + 0.25 * int(bump.lv), shake)


## Yarış işinin bitiş kapısı: iki direk, arasında damalı pano.
func _gate(rel: float) -> void:
	var l := put(k.geo(rel), -HALF * 1.15, k.ridge(rel) + _bump_up(rel))
	var r := put(k.geo(rel), HALF * 1.15, k.ridge(rel) + _bump_up(rel))
	if l.z <= 0.0 or k.geo(rel) < 1.5:
		return
	var thick := maxf(2.0, l.z * 0.3)
	var high := maxf(4.0, l.z * 1.3)
	var top := minf(l.y, r.y) - l.z * 6.2
	for post: Vector3 in [l, r]:
		k.draw_rect(Rect2(post.x - thick * 0.5 - 1.0, top, thick + 2.0, post.y - top), RetroUI.INK_BLACK)
		k.draw_rect(Rect2(post.x - thick * 0.5, top, thick, post.y - top), RetroUI.ACCENT_RED)
	k.draw_rect(Rect2(l.x - 1.0, top - 1.0, r.x - l.x + 2.0, high + 2.0), RetroUI.INK_BLACK)
	var cell := (r.x - l.x) / 14.0
	for i in 28:
		k.draw_rect(Rect2(l.x + cell * (i % 14), top + high * 0.5 * (i / 14), cell, high * 0.5), RetroUI.TEXT_LIGHT if (i + i / 14) % 2 == 0 else RetroUI.INK_BLACK)


## Yol rulosu: ufuktan gelen dev halı.
func _roll(rel: float, shake: Vector2) -> void:
	var at := put(k.geo(rel), 0.0, 0.0)
	if at.z <= 0.0:
		return
	var r := 3.6 * at.z
	var wide := HALF * 1.12 * at.z
	var mid := Vector2(at.x, at.y - r) + shake
	_xf(Vector2.ZERO)
	k.draw_rect(Rect2(mid.x - wide - 2, mid.y - r - 2, wide * 2 + 4, r * 2 + 4), RetroUI.INK_BLACK)
	for i in 8:
		var a := fposmod(k.clock * 5.0 + i * TAU / 8.0, TAU)
		if a < PI:
			var y0 := mid.y - cos(a) * r
			var y1 := mid.y - cos(minf(PI, a + TAU / 8.0)) * r
			k.draw_rect(Rect2(mid.x - wide, y0, wide * 2, maxf(1.0, y1 - y0)), ASPHALT[i % 2].lightened(0.25 * sin(a)))
			k.draw_rect(Rect2(mid.x - wide, y0, wide * 2, maxf(1.0, at.z * 0.15)), Yol.TINT[i % 4])
	k.draw_circle(Vector2(mid.x - wide, mid.y), r * 1.02, RetroUI.INK_BLACK)
	k.draw_circle(Vector2(mid.x + wide, mid.y), r * 1.02, RetroUI.INK_BLACK)
	for side: float in [-1.0, 1.0]:
		for i in 4:
			k.draw_arc(Vector2(mid.x + side * wide, mid.y), r * (0.9 - i * 0.22), k.clock * -5.0, k.clock * -5.0 + 5.4, 18, Yol.TINT[i], maxf(1.0, r * 0.1))
	_xf(shake)


func _player(shake: Vector2) -> void:
	for i in range(k.tail.size()):
		_sprite("asfalt_araba", int(k.tail[i]) * 2 + 1, -1.2 - 0.05 * i, k.x + sin(k.clock * 3.0 + i) * 0.06 + (i % 3 - 1) * 0.13, 0.28 * (i / 3), 0.95, shake)
	_shadow(0.0, k.x, 2.5, shake)
	var at := put(0.0, k.x * HALF, k.y + ground)
	var frame := 4 if k.y > 0.15 else 3 if k.holding else 1 if k._bend_now < -0.7 else 2 if k._bend_now > 0.7 else 0
	if k.turbo > 0.0:
		for side: float in [-20.0, 20.0]:
			var long := 16.0 + 9.0 * sin(k.clock * 50.0 + side)
			k.draw_colored_polygon(PackedVector2Array([Vector2(at.x + side - 7, at.y - 6), Vector2(at.x + side + 7, at.y - 6), Vector2(at.x + side, at.y - 6 + long)]), Color("ff8a2c"))
			k.draw_colored_polygon(PackedVector2Array([Vector2(at.x + side - 4, at.y - 6), Vector2(at.x + side + 4, at.y - 6), Vector2(at.x + side, at.y - 6 + long * 0.6)]), Color("fff0a0"))
	var bob := absf(sin(k.clock * 16.0)) * (1.5 if k.y <= 0.0 else 0.0)
	var page := W3Art.texture("asfalt_kuvet")
	var from := W3Art.cell("asfalt_kuvet", frame)
	_xf(Vector2(at.x, at.y - bob + 4.0).round() + shake, clampf(_lean, -0.16, 0.16), Vector2.ONE * (at.z / (FOCUS / BACK) if cam > 0.0 else 1.0))
	k.draw_texture_rect_region(page, Rect2(-from.size.x * 0.5, -from.size.y, from.size.x, from.size.y), from)
	_xf(shake)


## Yolun önündeki gösteriler: hız çizgileri, halkalar, ilk ders.
func _front() -> void:
	if k.turbo > 0.0:
		for i in 14:
			var a := i * 2.399 + floorf(k.clock * 20.0)
			var way := Vector2.from_angle(a)
			var from := Vector2(320, horizon + 10) + way * (190.0 + 50.0 * fposmod(a * 3.7, 1.0))
			k.draw_line(from, from + way * 60.0, Color(1, 1, 1, 0.45), 2.0)
	if k.finale.get("kind", -1) == 2 and float(k.finale.t) < 0.7:
		k.text(Vector2(320, 150), "HAAA...", 26 + int(float(k.finale.t) * 20.0), Color("ff9a86"))
	if not k.stand.is_empty() and k.stand.phase == "duvar" and float(k.stand.t) < 2.6:
		k.text(Vector2(320, 206), "KATLA, YOLDAN PARÇA KOPAR", 16, RetroUI.ACCENT_AMBER)
	_choice()
	if k.yol.runs < 3 and not k.wild():
		var words := "FREN: BASILI TUT, YOL KATLANSIN" if not k.holding else "BIRAK!" if k.folds >= 1.0 else "TUT..."
		var beat := 0.5 + 0.5 * sin(k.clock * 8.0)
		k.text(Vector2(320, 196), words, 16, RetroUI.ACCENT_AMBER.lerp(RetroUI.TEXT_LIGHT, beat))


## Kat sürerken üç şeridin her birinde, oraya geçersen çıkacak karışım durur: direksiyon tarifi seçer.
func _choice() -> void:
	if not k.holding or k.mats.is_empty() or k.full() < 1 or k.full() >= k.most_folds():
		return
	var last: int = k.mats[-1]
	if last < 0:
		return
	var late: float = (1.0 - fposmod(k.folds, 1.0)) * k.FOLD_TIME * k.v
	var here: int = k.lane_of(k.x)
	for lane in 3:
		var kind := Yol.pair(last, k.mat_at(k.s + late + k.ZONE + 5.0, lane))
		if kind < 0:
			continue
		var entry := Yol.entry_of(kind)
		var known: bool = k.game.progress.dex.has("asfalt:" + entry)
		var at := spot(k.ZONE + 6.0, k.LANES[lane], 3.4)
		at.y += 3.0 * sin(k.clock * 7.0 + lane)
		var picked := lane == here
		k.draw_circle(at, 17.0 if picked else 12.0, RetroUI.INK_BLACK)
		k.draw_circle(at, 15.0 if picked else 10.5, Yol.tints(kind)[1] if picked else RetroUI.HEADER_DARK)
		k.stamp("asfalt_yol", Yol.frame_of(kind), at, 0.95 if picked else 0.62)
		if not known:
			k.text(at + Vector2(11, -7), "?", 13, RetroUI.ACCENT_AMBER)
		if picked:
			k.text(at + Vector2(0, -23), Yol.name_of(entry) if known else "YENİ KARIŞIM", 10, Yol.tints(kind)[0].lightened(0.3) if known else RetroUI.ACCENT_AMBER)


func _arrow(at: Vector2, tint: Color) -> void:
	at.y += sin(k.clock * 6.0) * 2.0
	k.draw_colored_polygon(PackedVector2Array([at + Vector2(-7, -8), at + Vector2(7, -8), at + Vector2(0, 2)]), RetroUI.INK_BLACK)
	k.draw_colored_polygon(PackedVector2Array([at + Vector2(-5, -7), at + Vector2(5, -7), at + Vector2(0, 0)]), tint)


# ---------------------------------------------------------------- gösterge

func _panel() -> void:
	# Sol üst: tur haritası ve yarış sırası. Kasisler halkada durur.
	var mid := Vector2(52, 66)
	k.box(Rect2(8, 30, 88, 74), Color(RetroUI.HEADER_DARK, 0.85))
	k.draw_arc(mid, 25, 0, TAU, 32, RetroUI.INK_BLACK, 7.0)
	k.draw_arc(mid, 25, 0, TAU, 32, Color("6a6488"), 4.0)
	for bump: Dictionary in k.yol.bumps:
		var a := float(bump.at) / Yol.LAP * TAU - PI * 0.5
		var tints := Yol.tints(bump.kind)
		k.draw_circle(mid + Vector2.from_angle(a) * 25.0, 5.0 if bump.fused else 4.0, RetroUI.ACCENT_AMBER if bump.fused else RetroUI.INK_BLACK)
		k.draw_circle(mid + Vector2.from_angle(a) * 25.0, 3.0, tints[int(k.clock * 3.0) % 2])
	var here: Vector2 = mid + Vector2.from_angle(fposmod(k.s, Yol.LAP) / Yol.LAP * TAU - PI * 0.5) * 25.0
	k.draw_rect(Rect2(here - Vector2(3, 3), Vector2(6, 6)), RetroUI.INK_BLACK)
	k.draw_rect(Rect2(here - Vector2(2, 2), Vector2(4, 4)), RetroUI.TEXT_LIGHT)
	k.text(mid + Vector2(0, 5 + 3 * cheer), "%d." % k.place, 16 + int(10 * cheer), RetroUI.ACCENT_AMBER if k.place == 1 else RetroUI.TEXT_LIGHT)
	k.text(Vector2(52, 101), "BİTİŞ %d m" % ceili(k.race_left()) if k.asks("birinci") else "TUR %d/%d" % [mini(k.laps + 1, k.RACE_LAPS), k.RACE_LAPS], 8, RetroUI.TEXT_LIGHT)
	if k._is("boya"):
		var words: String = k._event.text
		var wide: float = k.THIN.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		var area := Rect2(roundf(276.0 - wide * 0.5 - 8.0), 28, wide + 16.0, 27)
		k.box(area, Color(RetroUI.HEADER_DARK, 0.9))
		k.draw_rect(Rect2(area.position + Vector2(0, 25), Vector2(area.size.x * clampf(k._event_left / float(k._event.time), 0.0, 1.0), 2)), Color(str(k._event.tint)))
		k.text(Vector2(276, 39), k._event.name, 10, Color(str(k._event.tint)))
		k.draw_string(k.THIN, Vector2(roundf(276.0 - wide * 0.5), 49), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.TEXT_LIGHT)
	# Sol alt: körüğün gözleri. Dolan gözde katlanan renk durur.
	var most: int = k.most_folds()
	var warn_hold: bool = k.holding and not k.wild() and k._over > k.OVER - 0.4
	for i in most:
		var at := Vector2(24 + i * 34, 334)
		k.box(Rect2(at - Vector2(15, 15), Vector2(30, 30)), Color(RetroUI.HEADER_DARK, 0.9))
		if warn_hold:
			k.draw_rect(Rect2(at - Vector2(16, 16), Vector2(32, 32)), RetroUI.ACCENT_RED if int(k.clock * 16.0) % 2 == 0 else RetroUI.ACCENT_AMBER, false, 2.0)
		if i < k.mats.size() and k.folds >= i + 1.0:
			if k.mats[i] >= 0:
				k.stamp("asfalt_yol", k.mats[i], at, 1.35)
			else:
				k.draw_rect(Rect2(at - Vector2(10, 8), Vector2(20, 16)), ASPHALT[0].lightened(0.2))
			if i > 0:
				var kind := Yol.pair(k.mats[i - 1], k.mats[i])
				if kind >= 0:
					k.text(at + Vector2(-17, -20 - 10 * (i % 2)), Yol.name_of(Yol.entry_of(kind)), 9, Yol.tints(kind)[1].lightened(0.3))
		elif i == k.full():
			k.draw_rect(Rect2(at + Vector2(-15, 15 - 30.0 * fposmod(k.folds, 1.0)), Vector2(30, 30.0 * fposmod(k.folds, 1.0))), Color(RetroUI.ACCENT_AMBER, 0.55))
	# Sağ alt: renklerin seviyesi, kaynaşmaya hazır olanlar ve korna.
	for m in k.yol.opened():
		var at := Vector2(518 + m * 34, 334)
		k.box(Rect2(at - Vector2(15, 15), Vector2(30, 30)), Color(RetroUI.HEADER_DARK, 0.9))
		k.stamp("asfalt_yol", 14 + m if k.yol.evolved[m] else m, at - Vector2(0, 3), 1.15)
		k.gauge(Rect2(at + Vector2(-13, 10), Vector2(26, 3)), k.yol.share(m), Yol.TINT[m])
		k.text(at + Vector2(9, -5), str(k.yol.rank(m)), 9)
	var at_ready := 0
	for i in 6:
		if k.yol.ready[i]:
			k.stamp("asfalt_yol", 18 + i, Vector2(620 - at_ready * 24, 304), 1.0)
			at_ready += 1
	if k.horn > 0.0:
		k.gauge(Rect2(470, 345, 24, 3), 1.0 - k.horn / 6.0, RetroUI.TEXT_LIGHT)
	else:
		k.text(Vector2(482, 348), "KORNA", 8, RetroUI.TEXT_LIGHT)
