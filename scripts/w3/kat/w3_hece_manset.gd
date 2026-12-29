extends RefCounted
## HECE HACZİ'nin MANŞETİ: bazı avların sırtında kelime var. KİM + NEYİ + NE YAPTI dolunca haber stüdyoda gerçekten olur.
## 6 x 6 x 6 = 216 haber; hepsi eldeki resimler ve birkaç hareket kuralı. Üçüncü kelimeyi hangi sözle kaptıysan haber o huyu alır:
## KOL ikinci muhabir, BURUN köprü, DİL yapışkan zemin, HAP büyük boy. Haber bitince o söz iki deneyim kazanır ve yarım söz olarak ağızda kalır.

const EMPTY: Array[String] = ["KİM?", "NEYİ?", "NE YAPTI?"]
const TINT: Array[Color] = [RetroUI.ACCENT_AMBER, RetroUI.SHIELD_BLUE, RetroUI.ACCENT_RED]
## way: sahneye giriş ve duruş biçimi. face: resim hangi yana bakıyor.
const WHO: Array[Dictionary] = [
	{"word": "İNEK", "sheet": "inek", "rest": [0, 1, 2, 3], "work": [4, 5, 6], "way": "yuru", "face": 1, "high": 78.0},
	{"word": "BEBEK", "sheet": "gr_guresci", "rest": [18], "work": [18], "way": "dev", "face": 1, "high": 118.0},
	{"word": "VAMPİR", "sheet": "sb_yaratik", "rest": [3], "work": [4], "way": "uc", "face": 1, "high": 84.0},
	{"word": "BEKÇİ", "sheet": "mz_bekci", "rest": [0, 1], "work": [2, 3], "way": "kos", "face": 1, "high": 84.0},
	{"word": "KURBAĞA", "sheet": "sb_yaratik", "rest": [15], "work": [16], "way": "zipla", "face": 1, "high": 76.0},
	{"word": "SİHİRBAZ", "sheet": "sihirbaz", "rest": [0, 1, 2], "work": [4, 6, 7], "way": "belir", "face": 1, "high": 92.0},
]
const WHAT: Array[Dictionary] = [
	{"word": "KLOZETİ", "frame": 9}, {"word": "ÖRDEĞİ", "frame": 10}, {"word": "PİYANOYU", "frame": 25},
	{"word": "KOLTUĞU", "frame": 0}, {"word": "CÜCEYİ", "frame": 20}, {"word": "DOLABI", "frame": 4},
]
const DID: Array[String] = ["YUTTU", "UÇURDU", "PATLATTI", "ÇOĞALTTI", "ŞİŞİRDİ", "KAÇIRDI"]
const DEX: Array[Dictionary] = [
	{"id": "manset", "name": "SON DAKİKA", "text": "Önce manşeti attık. Olay sonra oldu.", "rare": 2, "sheet": "gulle_esya", "frame": 1},
	{"id": "did0", "name": "YUTMA HABERİ", "text": "Tanıklar da yutuldu.", "rare": 1, "sheet": "sb_yaratik", "frame": 16},
	{"id": "did1", "name": "UÇURMA HABERİ", "text": "Yukarıdan bildiriyoruz. İnemedik.", "rare": 1, "sheet": "gulle_esya", "frame": 10},
	{"id": "did2", "name": "PATLAMA HABERİ", "text": "Ses gelmedi, çünkü kulağımız da gitti.", "rare": 1, "sheet": "gulle_esya", "frame": 9},
	{"id": "did3", "name": "ÇOĞALMA HABERİ", "text": "Aynı haber on dört kere geçildi.", "rare": 1, "sheet": "gulle_esya", "frame": 20},
	{"id": "did4", "name": "ŞİŞME HABERİ", "text": "Haberi biraz büyüttük.", "rare": 1, "sheet": "gulle_esya", "frame": 4},
	{"id": "did5", "name": "KAÇIRMA HABERİ", "text": "Peşindekiler neden koştuğunu bilmiyor.", "rare": 1, "sheet": "gulle_esya", "frame": 0},
	{"id": "yazar", "name": "BAŞYAZAR", "text": "On ayrı haber. Hiçbiri doğru değildi, hepsi oldu.", "rare": 4, "sheet": "sihirbaz", "frame": 4},
]

const ENTER := 0.9
const LAST := 5.0
const TIME := 5.8
const FLOOR := 256.0
const REST := 26.0
## Haberin topladığı av: yeni haber tam sayfa, eskisi küçük ilan.
const PAY_NEW := 0.4
const PAY_OLD := 0.2
const MOST := 9

var k: Node2D
var slots: Array[int] = [-1, -1, -1]
var wait := 5.0
## Oynayan haber: {who, what, did, by, t, new, hits, beat, at, thing, size, turn}. Boşsa haber yok.
var show: Dictionary = {}
## Çoğalan, saçılan, düşen parçalar: {kind, at, go, turn, spin, size, left}
var bits: Array[Dictionary] = []
## Eski haberlerden kalan eşya: stüdyo haberlerle dolar.
var props: Array[int] = []
var trail := PackedVector2Array()
var _late := 0.0


func clear() -> void:
	show = {}
	bits.clear()
	trail.clear()
	for h: Dictionary in k.herd:
		h.news = {}
		h.line = -1
		h.pull = false


func words(who: int, what: int, did: int) -> String:
	return "%s %s %s" % [WHO[who].word, WHAT[what].word, DID[did]]


static func word_of(slot: int, n: int) -> String:
	return WHO[n].word if slot == 0 else WHAT[n].word if slot == 1 else DID[n]


func seen() -> int:
	return k.game.progress.shown.keys().filter(func(key: String) -> bool: return key.begins_with("hece:son_")).size()


func tick(delta: float) -> void:
	if k.wild():
		return
	if not show.is_empty():
		_play(delta)
		return
	wait -= delta * k.push("haber", 3.0)
	if wait > 0.0 or k.first or k.game.vardiya.calm() and not k.asks("haber"):
		return
	_late -= delta
	if _late <= 0.0:
		_late = 0.5
		_tag()


## Boş yerlerin kelimeleri avların sırtına biner: üç yer boşsa birer, az kaldıysa ikişer seçenek.
func _tag() -> void:
	var open: Array[int] = []
	for slot in 3:
		if slots[slot] < 0:
			open.append(slot)
	var each := 1 if open.size() == 3 else 2
	for slot in open:
		var out: Array = k.herd.filter(func(h: Dictionary) -> bool: return h.news.get("slot", -1) == slot).map(func(h: Dictionary) -> int: return h.news.n)
		while out.size() < each:
			var free: Array = k.herd.filter(func(h: Dictionary) -> bool: return h.news.is_empty() and not h.stuck and not h.glue and h.rail < 0 and h.at.x > 330.0 and not h.guest)
			if free.is_empty():
				return
			var keys: Array = range(6).filter(func(n: int) -> bool: return n not in out).map(func(n: int) -> String: return "kel_%d_%d" % [slot, n])
			var pick := int(k.fresh(keys).get_slice("_", 2))
			free.pick_random().news = {"slot": slot, "n": pick}
			out.append(pick)


## Kelimeli av yakalandı.
func got(news: Dictionary, at: Vector2) -> void:
	if news.is_empty() or not show.is_empty() or k.wild():
		return
	var slot: int = news.slot
	slots[slot] = news.n
	for h: Dictionary in k.herd:
		if h.news.get("slot", -1) == slot:
			h.news = {}
	if not k.quiet:
		k.fx.word(at - Vector2(0, 26), word_of(slot, news.n) + "!", TINT[slot].lightened(0.3), 15, 1.0)
		k.play("cakis_uyari", 0.9 + 0.2 * slots.count(-1))
	if -1 not in slots:
		start(slots[0], slots[1], slots[2], maxi(0, int(k.act.get("b", 0))))


func start(who: int, what: int, did: int, by: int) -> void:
	clear()
	slots.fill(-1)
	var key := "hece:son_%d_%d_%d" % [who, what, did]
	var shown: Dictionary = k.game.progress.shown
	var new: bool = not shown.has(key)
	shown[key] = int(shown.get(key, 0)) + 1
	var home := Vector2(476, FLOOR)
	show = {"who": who, "what": what, "did": did, "by": by, "t": 0.0, "new": new, "hits": 0, "beat": 0.0, "at": Vector2(720, FLOOR), "home": home, "thing": Vector2(350, -40), "size": 1.0, "turn": 0.0, "swell": 1.0, "spin": 0.0, "flip": -1}
	k.shout(words(who, what, did), TINT[2].lightened(0.35))
	k.play("duduk", 1.4)
	k.jolt(2.5, 0.25)
	k.note("manset", home)
	k.job("haber")
	k.note("did%d" % did, home)
	if seen() >= 10:
		k.note("yazar", home)
	if by == 1:
		k._bridge(Vector2(585, 138))
		k._bridge(Vector2(600, 236))


func big() -> float:
	return 1.35 if show.by == 3 else 1.0


func _finish() -> void:
	var by: int = show.by
	if show.what not in props:
		props.append(show.what)
		if props.size() > 4:
			props.pop_front()
	if by == 2:
		for h: Dictionary in k.herd:
			if h.rail < 0:
				h.glue = true
	clear()
	wait = REST
	k.agiz.reward(by)


## Haber avı kapar: ücretin bir bölümü, haber başına en çok MOST av.
func hit(h: Dictionary) -> bool:
	var i: int = k.herd.find_custom(func(other: Dictionary) -> bool: return is_same(other, h))
	if i < 0 or show.hits >= MOST:
		return false
	show.hits += 1
	k.note("manset", h.at)
	var at: Vector2 = h.at
	bits.append({"kind": "av", "frame": k.frame(h), "at": at, "go": Vector2(randf_range(-60, 60), -190), "turn": 0.0, "spin": randf_range(-9, 9), "size": 0.9, "left": 0.7})
	k._reward(at, k._take(i) * (PAY_NEW if show.new else PAY_OLD), false)
	if not k.quiet:
		k.fx.burst(at, TINT[show.hits % 3], 8, 160.0)
		k.play("top", 0.9 + 0.06 * show.hits, 40)
	return true


func _near(at: Vector2, reach: float) -> Dictionary:
	var best := {}
	var gap := reach
	for h: Dictionary in k.herd:
		if h.get("line", -1) >= 0 or h.stuck:
			continue
		var far: float = at.distance_to(h.at)
		if far < gap:
			gap = far
			best = h
	return best


func _play(delta: float) -> void:
	show.t += delta
	var t: float = show.t
	for i in range(bits.size() - 1, -1, -1):
		_bit(bits[i], delta)
		if bits[i].left <= 0.0:
			bits.remove_at(i)
	if t < ENTER:
		_enter(t / ENTER)
		return
	if t >= TIME:
		_finish()
		return
	var u := clampf((t - ENTER) / (LAST - ENTER), 0.0, 1.0)
	show.beat -= delta * (1.6 if show.by == 0 else 1.0)
	match int(show.did):
		0: _swallow(u, delta)
		1: _fly(u, delta)
		2: _blast(u, delta)
		3: _copy(u, delta)
		4: _swell(u, delta)
		5: _steal(u, delta)
	if t > LAST and show.did not in [1, 2]:
		show.at.x += 620.0 * delta


## Kahraman kendi huyuyla girer, eşya yukarıdan iner.
func _enter(u: float) -> void:
	var home: Vector2 = show.home
	var way: String = WHO[show.who].way
	var go := smoothstep(0.0, 1.0, u)
	show.at = Vector2(lerpf(720.0, home.x, go), home.y)
	match way:
		"uc": show.at.y = lerpf(60.0, home.y - 46.0, go)
		"zipla": show.at.y -= absf(sin(u * PI * 3.0)) * 60.0
		"belir": show.at = home
		"dev": show.at.y += 6.0 * absf(sin(u * PI * 4.0))
		"kos": show.at.x = lerpf(720.0, home.x, minf(1.0, u * 1.6))
	show.thing = Vector2(350, lerpf(-40.0, FLOOR, ease(u, 2.4)))
	if u > 0.95 and not show.has("landed"):
		show.landed = true
		k.jolt(2.5, 0.15)
		k.play("tokat", 0.7)


func _swallow(u: float, delta: float) -> void:
	var mouth: Vector2 = show.at - Vector2(10, 46)
	if u < 0.2:
		show.thing = show.thing.lerp(mouth, minf(1.0, delta * 7.0))
		show.turn += delta * 16.0
		show.size = 1.0 - u * 4.0
		return
	show.size = 0.0
	show.swell = 1.0 + 0.55 * u + 0.05 * sin(show.t * 22.0)
	if show.beat <= 0.0 and u < 0.85:
		show.beat = 0.3
		var prey := _near(mouth, 900.0)
		for h: Dictionary in k.herd:
			if not h.pull and not h.stuck and h.at.distance_to(mouth) < mouth.distance_to(prey.get("at", Vector2.ZERO)) + 1.0:
				prey = h
		if not prey.is_empty():
			prey.pull = true
	for h: Dictionary in k.herd.duplicate():
		if h.pull:
			h.at = h.at.move_toward(mouth, 460.0 * delta)
			h.base = h.at.y
			if h.at.distance_to(mouth) < 26.0 * big():
				h.pull = hit(h)
	if u >= 1.0 and not show.has("burp"):
		show.burp = true
		k.play("gol_gurk", 1.0)
		k.jolt(3.0, 0.25)
		if not k.quiet:
			k.fx.ring(mouth, TINT[0], 120.0, 0.5)


func _fly(u: float, delta: float) -> void:
	var from := Vector2(350, FLOOR)
	var loop := Vector2(375 + 190.0 * sin(u * TAU * 1.5), 176 - 76.0 * cos(u * TAU * 2.0 + 0.4))
	var old: Vector2 = show.thing
	show.thing = from.lerp(loop, minf(1.0, u * 7.0)) if show.t < LAST else show.thing + Vector2(120, -520) * delta
	show.turn = lerp_angle(show.turn, clampf((show.thing.x - old.x) * 0.12, -0.7, 0.7), minf(1.0, delta * 8.0))
	var prey := _near(show.thing, 44.0 * big())
	if not prey.is_empty() and show.t < LAST:
		hit(prey)
	# Kahraman elinde ipiyle aşağıdan çeker, sonunda o da uçar.
	if show.t < LAST:
		show.at.x = lerpf(show.at.x, clampf(show.thing.x + 60.0, 230.0, 570.0), minf(1.0, delta * 2.5))
		show.at.y = show.home.y - (46.0 if WHO[show.who].way == "uc" else 0.0)
	else:
		show.at += Vector2(100, -560) * delta
		show.spin += delta * 5.0


func _blast(u: float, delta: float) -> void:
	if not show.has("boom"):
		show.size = (1.0 + 4.0 * u) + 0.12 * sin(show.t * 50.0) * u
		if u < 0.4:
			return
		show.boom = true
		show.size = 0.0
		var from: Vector2 = show.thing - Vector2(0, 50)
		for i in 14:
			bits.append({"kind": "parca", "piece": i % 4, "at": from, "go": Vector2.from_angle(PI + PI * (i + 0.5) / 14.0) * randf_range(240, 400), "turn": 0.0, "spin": randf_range(-12, 12), "size": 1.0, "left": 2.3})
		k.jolt(7.0, 0.45)
		k.play("patla", 0.7)
		if not k.quiet:
			for tint in TINT:
				k.fx.burst(from, tint, 18, 340.0)
			k.fx.ring(from, RetroUI.ACCENT_AMBER, 170.0, 0.45)
	# Haberi yapan da haber olur.
	show.at += Vector2(90, -150 + 330.0 * (u - 0.4)) * delta
	show.spin += delta * 9.0


func _copy(u: float, _delta: float) -> void:
	show.turn = 0.12 * sin(show.t * 18.0)
	if show.beat > 0.0 or u > 0.88:
		return
	show.beat = 0.29
	var prey := _near(Vector2(randf_range(190, 600), 180), 900.0)
	var to: Vector2 = prey.get("at", Vector2(randf_range(190, 600), FLOOR))
	bits.append({"kind": "kopya", "at": Vector2(to.x - 12.0, 40), "go": Vector2(0, 150), "turn": randf_range(-0.4, 0.4), "spin": 0.0, "size": 1.0, "left": 3.4})
	k.play("pit", 0.8 + u, 40)


func _swell(u: float, delta: float) -> void:
	show.size = lerpf(show.size, 3.0, minf(1.0, delta * 2.2))
	var roll := clampf((u - 0.18) / 0.82, 0.0, 1.0)
	var x := 350.0 + (-150.0 * sin(roll * PI) if roll < 0.35 else 0.0)
	x = lerpf(350.0, 190.0, smoothstep(0.0, 0.4, roll)) if roll < 0.4 else lerpf(190.0, 590.0, smoothstep(0.4, 1.0, roll))
	show.turn += (x - show.thing.x) / (24.0 * show.size)
	show.thing.x = x
	# Kahraman topun üstünde koşar.
	var top: Vector2 = Vector2(x, FLOOR - 46.0 * show.size + 6.0)
	if show.t < LAST:
		show.at = show.at.lerp(top, minf(1.0, delta * 6.0))
		show.flip = 1 if roll > 0.4 else -1
	var mid: Vector2 = show.thing - Vector2(0, 23.0 * show.size)
	var prey := _near(mid, 26.0 * show.size * big())
	if not prey.is_empty() and u > 0.15 and show.beat <= 0.0:
		show.beat = 0.1
		hit(prey)
		k.jolt(1.5, 0.1)


func _steal(u: float, delta: float) -> void:
	var run := u * 3.0
	var lap := fposmod(run, 1.0)
	var x := lerpf(560.0, 190.0, lap) if int(run) % 2 == 0 else lerpf(190.0, 560.0, lap)
	if show.t < LAST:
		show.flip = -1 if int(run) % 2 == 0 else 1
		show.at = show.at.lerp(Vector2(x, FLOOR - 74.0 * (int(run) % 2) - 10.0 * absf(sin(show.t * 16.0))), minf(1.0, delta * 9.0))
	else:
		show.flip = 1
	show.thing = show.at - Vector2(0, WHO[show.who].high * 0.86)
	show.turn = 0.2 * sin(show.t * 16.0)
	trail.insert(0, show.at - Vector2(0, 24))
	if trail.size() > 90:
		trail.resize(90)
	var line: Array = k.herd.filter(func(h: Dictionary) -> bool: return h.get("line", -1) >= 0)
	var prey := _near(show.at - Vector2(0, 30), 66.0 * big())
	if not prey.is_empty() and line.size() < MOST and u < 0.95:
		prey.line = line.size()
		k.play("pit", 1.0 + 0.1 * line.size(), 40)
	for h: Dictionary in line:
		h.at = h.at.lerp(trail[mini(trail.size() - 1, 8 + h.line * 8)], minf(1.0, delta * 14.0))
		h.base = h.at.y
	if show.t >= LAST and show.beat <= 0.0 and not line.is_empty():
		show.beat = 0.07
		hit(line[-1])


func _bit(bit: Dictionary, delta: float) -> void:
	bit.left -= delta
	bit.turn += bit.spin * delta
	bit.go.y += 420.0 * delta
	bit.at += bit.go * delta
	if bit.kind == "av":
		return
	if bit.at.y > FLOOR and bit.go.y > 0.0:
		bit.at.y = FLOOR
		if bit.kind == "kopya" and bit.go.y > 120.0:
			k.play("tokat", randf_range(1.0, 1.5), 60)
		bit.go.y *= -0.45
		bit.go.x *= 0.8
	if bit.has("done"):
		return
	var prey := _near(bit.at - Vector2(0, 20), 32.0 * big())
	if not prey.is_empty():
		bit.done = true
		hit(prey)


# ---------------------------------------------------------------- çizim

func _put(sheet: String, frame: int, at: Vector2, high: float, turn := 0.0, squash := Vector2.ONE, tint := Color.WHITE, piece := -1) -> void:
	var page := W3Art.texture(sheet)
	if page == null or high < 1.0:
		return
	var from := W3Art.cell(sheet, frame)
	var size := high / from.size.y
	if piece >= 0:
		from = Rect2(from.position + Vector2(piece % 2, piece / 2) * from.size * 0.5, from.size * 0.5)
	k.draw_set_transform(at.round() + k.art.off, turn, squash * size)
	# Ayağı yerde durur; dönerken ortasından döner.
	k.draw_texture_rect_region(page, Rect2(-from.size * 0.5, from.size), from, tint)
	k.draw_set_transform(k.art.off)


## Avların arkasındaki eşya: eski haberler.
func draw_back() -> void:
	const SPOTS := [214.0, 602.0, 298.0, 520.0]
	for i in props.size():
		_put("gulle_esya", WHAT[props[i]].frame, Vector2(SPOTS[i], 262), 34.0, 0.0, Vector2.ONE, Color(0.62, 0.6, 0.78))


func draw_tags() -> void:
	for h: Dictionary in k.herd:
		if h.news.is_empty():
			continue
		var words_now := word_of(h.news.slot, h.news.n)
		var wide: float = k.BOLD.get_string_size(words_now, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 10.0
		var at: Vector2 = h.at + Vector2(0, -28 + 2.0 * sin(k.clock * 6.0 + h.n))
		at.x = clampf(at.x, 150.0 + wide * 0.5, 634.0 - wide * 0.5)
		k.box(Rect2(at.x - wide * 0.5, at.y - 8, wide, 16), TINT[h.news.slot])
		k.draw_colored_polygon(PackedVector2Array([at + Vector2(-5, 8), at + Vector2(5, 8), at + Vector2(0, 14)]), TINT[h.news.slot])
		k.text(at + Vector2(0, 4), words_now, 11, RetroUI.BEVEL_LIGHT)


## Üstteki bant: üç boş yer dolar, dolunca manşet olur.
func draw_band() -> void:
	var area := Rect2(136, 31, 306, 29)
	if not show.is_empty():
		var flash: bool = show.t < 1.0 and int(show.t * 12.0) % 2 == 0
		k.box(area, RetroUI.PEN_RED.lightened(0.18) if flash else RetroUI.PEN_RED)
		var line := words(show.who, show.what, show.did)
		var size := 15
		while size > 10 and k.BOLD.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > 292.0:
			size -= 1
		k.text(Vector2(289, 51), line, size)
		var tab := "YENİ HABER" if show.new else "BU HABER BAYAT"
		k.box(Rect2(136, 63, 92, 13), RetroUI.ACCENT_AMBER if show.new else RetroUI.TEXT_DIM)
		k.text(Vector2(182, 73), tab, 8, RetroUI.BEVEL_LIGHT)
		return
	k.box(area, RetroUI.HEADER_DARK)
	for slot in 3:
		var box := Rect2(140 + slot * 100, 34, 98, 23)
		if slots[slot] >= 0:
			k.box(box, TINT[slot], 1.0)
			k.text(box.get_center() + Vector2(0, 5), word_of(slot, slots[slot]), 12)
		else:
			var lit: bool = wait <= 0.0
			k.draw_rect(box, Color(TINT[slot], (0.75 + 0.25 * sin(k.clock * 5.0 + slot)) if lit else 0.25), false, 1.0)
			k.text(box.get_center() + Vector2(0, 5), EMPTY[slot], 11, Color(TINT[slot].lightened(0.2), 1.0 if lit else 0.4))


func _frame(work: bool) -> int:
	var list: Array = WHO[show.who].work if work else WHO[show.who].rest
	return list[int(k.clock * 9.0) % list.size()]


func draw_show() -> void:
	if show.is_empty():
		return
	var who: Dictionary = WHO[show.who]
	var t: float = show.t
	var high: float = who.high * big() * show.swell
	var pop := 1.0
	if who.way == "belir":
		pop = clampf(t / 0.5, 0.05, 1.0)
		if t < 0.8:
			for i in 8:
				k.draw_rect(Rect2(show.at + Vector2.from_angle(i * TAU / 8.0 + t * 6.0) * (70.0 - 60.0 * t) - Vector2(2, 42), Vector2(5, 5)), RetroUI.ACCENT_AMBER)
	var bob := Vector2(1.0 + 0.05 * sin(t * 14.0), 1.0 - 0.05 * sin(t * 14.0))
	if who.way == "uc":
		bob = Vector2(1.0 + 0.1 * sin(t * 9.0), 1.0)
	var face: float = show.flip * who.face
	k.draw_rect(Rect2(show.at.x - high * 0.3, 279, high * 0.6, 4), Color(RetroUI.INK_BLACK, 0.45))
	if show.size > 0.05:
		var tall: float = 46.0 * show.size * big()
		if show.did == 1 and t > ENTER:
			_strings(tall)
		_put("gulle_esya", WHAT[show.what].frame, show.thing - Vector2(0, tall * 0.5), tall, show.turn)
	_put(who.sheet, _frame(t > ENTER), show.at - Vector2(0, high * 0.5), high * pop, show.spin, Vector2(face * bob.x, bob.y))
	if show.by == 0 and t > 0.3:
		# KOL'un ikinci muhabiri: aynı kahraman aynalanmış, karşı köşede.
		var twin := Vector2(maxf(186.0, 760.0 - show.at.x), show.at.y)
		_put(who.sheet, _frame(t > ENTER), twin - Vector2(0, high * 0.36), high * 0.72 * pop, -show.spin, Vector2(-face * bob.x, bob.y), Color(0.85, 0.9, 1.0))
	for bit in bits:
		if bit.kind == "av":
			k.art._pic("av", bit.frame, bit.at, bit.size, bit.turn)
		elif bit.kind == "kopya":
			_put("gulle_esya", WHAT[show.what].frame, bit.at - Vector2(0, 19), 38.0 * big(), bit.turn)
		else:
			_put("gulle_esya", WHAT[show.what].frame, bit.at - Vector2(0, 12), 52.0 * big(), bit.turn, Vector2.ONE, Color.WHITE, bit.piece)


## Uçan eşyanın balonları ve ipi.
func _strings(tall: float) -> void:
	var top: Vector2 = show.thing - Vector2(0, tall)
	k.draw_line(show.thing, show.at - Vector2(0, 40), RetroUI.BEVEL_LIGHT, 1.5)
	for i in 3:
		var at := top + Vector2((i - 1) * 15, -18 - 5 * (i % 2) + 2.0 * sin(k.clock * 7.0 + i))
		k.draw_line(top, at, RetroUI.INK_BLACK, 1.5)
		k.draw_circle(at, 9.5, RetroUI.INK_BLACK)
		k.draw_circle(at, 8.0, TINT[i])
		k.draw_rect(Rect2(at + Vector2(-4, -5), Vector2(3, 3)), RetroUI.BEVEL_LIGHT)
