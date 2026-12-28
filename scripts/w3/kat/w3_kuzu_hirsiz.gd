extends RefCounted
## HIRSIZ KOYUN: iri bir koyun silahlarından birini kapar, sırtına takar, huyuyla birlikte sana karşı kullanır. Katın kendisi w3_kat_kuzu.gd, burada "k".
## Akış: "gel" (sana koşar) -> kapar -> "kac" (çevrende, sürünün içinde koşar) -> dört ilmeği sökülünce ya da yorulunca silah geri gelir. Silah HER ZAMAN döner.
## İlmeği yalnız TEPKİME söker: hırsız çalınan silahın huyunu taşır, sende kalan başka huylu silah değince tepkir.
## Yakalayınca silah bir süre KUDURUR: iki kat hızlı çalışır ve iki huyu birden taşır, yani tek başına tepkime çıkarır.

const KNOTS := 4
const PATIENCE := 24.0
const FEVER := 18.0
const FIRST_WAIT := 24.0
const GAP := 80.0
## Hamlelerinin hepsi hafif dokunur; asıl derdi kaçmak.
const HARM := 3.0
## Kaynaşmış silah huylarını sırayla bu hamlelerle kullanır.
const STYLE_OF: Dictionary[String, String] = {"ates": "bicak", "buz": "pencere", "cereyan": "kirkma", "virus": "menu"}
const WAITS: Dictionary[String, float] = {"bicak": 1.9, "mayin": 0.9, "makas": 0.3, "pencere": 2.0, "kirkma": 2.6, "yun": 0.4, "menu": 2.4, "kopek": 2.6}
const BRAGS: Array[String] = ["BANA DAHA ÇOK YAKIŞTI!", "FİŞİ VAR MIYDI?", "YAKALA DA GÖREYİM!", "İKİNCİ EL ALDIM!", "SENDE ZATEN ÇOK VARDI!"]
const CRIES: Array[String] = ["ÇUVALIM!", "AY, ÇARPTI!", "BU SAYILMAZ!"]

var k: Node2D
var thief: Object = null
## "gel" ya da "kac".
var state := ""
## {key, rank, evo, copy}
var loot: Dictionary = {}
var huy := ""
var knots := 0
var left := 0.0
var wait := FIRST_WAIT
## Kudurmuş silah: {key, left, huys}
var fever: Dictionary = {}
var caught := 0
var steals := 0
## Hırsızın attıkları: {kind, at, vel, life, t, huy, spin, size}
var shots: Array[Dictionary] = []
var _rest := 0.0
var _attack := 0.0
var _turn := 1.0
var _flip := 0
var _brag := 0.0
var _fly := 0.0
var _fly_from := Vector2.ZERO
var _fly_key := ""
var _drip := 0.0
var _last_by := ""
## Kovalamacada biriken kartlar bir sonraki adımda açılır.
var _owed := 0.0


## Silah döndü ama biriken kart henüz açılmadı.
func owes() -> bool:
	return _owed > 0.0


func on() -> bool:
	return thief != null and state == "kac"


## Hırsız geliyor ya da kaçıyor: olay ve kart bekler.
func busy() -> bool:
	return thief != null


func clear() -> void:
	thief = null
	state = ""
	loot.clear()
	fever.clear()
	shots.clear()
	wait = FIRST_WAIT * k.rush() + 8.0
	_fly = 0.0
	_owed = 0.0
	_last_by = ""


## Hırsız sahneden silinir, silah önce döner (gece bitti, cümbüş başladı, F2).
func leave() -> void:
	var robber := thief
	give_back(false)
	_owed = 0.0
	if robber != null:
		robber.gone = true


# ---------------------------------------------------------------- kim, neyi çalar

## Çalınabilecekler: çalınınca elde onu tepkitecek başka huylu bir silah kalmalı. Tek silahın iki huyu varsa kopyasını çeker.
func targets() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	var keys: Array = k.arms.keys()
	for key: String in keys:
		var others: Array = []
		for other: String in keys:
			if other != key or keys.size() == 1:
				others.append_array(k.huy.huys_of(other))
		for one: String in k.huy.huys_of(key):
			if others.any(func(other: String) -> bool: return other != one):
				list.append({"key": key, "huy": one, "rank": k.arms[key], "copy": keys.size() == 1})
				break
	return list


func can_come() -> bool:
	return thief == null and fever.is_empty() and k.event < 0 and not k.boss_came and not k.wild() and k.costume <= 0.0 and k.time < k.NIGHT_LONG - 27.0 and not targets().is_empty()


func come() -> void:
	thief = k._spawn("hirsiz", k._edge(0.0 if k.facing > 0.0 else PI))
	thief.mark = ""
	thief.bite = 0.0
	state = "gel"
	left = 3.0
	_turn = 1.0 if randf() < 0.5 else -1.0
	k._say(thief.at.lerp(k.me, 0.45), "ŞŞŞT. BEN YOKUM.", 1.4)
	k.play("yavas", 1.4)


func _steal() -> void:
	var list := targets()
	if list.is_empty():
		_flee()
		return
	# En güçlüsünü ister; eşitlikte rastgele.
	list.shuffle()
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.rank > b.rank)
	loot = list[0]
	loot.evo = loot.key in k.evolved
	huy = loot.huy
	if not loot.copy:
		k.arms.erase(loot.key)
		k.evolved.erase(loot.key)
		k.timers.erase(loot.key)
		k.huy.refresh()
	state = "kac"
	steals += 1
	knots = KNOTS
	left = PATIENCE
	_attack = 1.4
	_brag = 3.0
	_rest = 0.6
	k.safe = maxf(k.safe, 0.8)
	k.shout(("FOTOKOPİSİ ÇEKİLDİ: " if loot.copy else "ÇALINDI: ") + title(loot.key), RetroUI.ACCENT_RED)
	k.play("tokat", 0.8)
	k.play("duduk", 0.8)
	k.jolt(5.0, 0.3)
	k.fx.burst(k._on(k.me), RetroUI.ACCENT_AMBER, 16, 190.0)
	k._say(thief.at + Vector2(0, -44), BRAGS.pick_random(), 1.8)


func title(key: String) -> String:
	return k.ARMS[key].evo if bool(loot.get("evo", false)) and k.ARMS.has(key) else str(k._gun(key).name)


# Çalacak bir şey kalmamış: eli boş gider.
func _flee() -> void:
	thief.gone = true
	k.fx.burst(k._on(thief.at), k.C_WOOL, 10)
	thief = null
	state = ""
	wait = GAP * 0.5


## Silah yerine döner. won: yakalandı, silah kudurur.
func give_back(won: bool) -> void:
	if loot.is_empty():
		thief = null
		state = ""
		return
	var from: Vector2 = thief.at if thief != null else k.me
	if not loot.copy:
		k.arms[loot.key] = maxi(int(loot.rank), int(k.arms.get(loot.key, 0)))
		if loot.evo and loot.key not in k.evolved:
			k.evolved.append(loot.key)
		k.huy.refresh()
	_fly = 0.5
	_fly_from = from
	_fly_key = loot.key
	if won:
		caught += 1
		fever = {"key": loot.key, "left": FEVER, "huys": [huy, _other_huy()]}
	loot = {}
	shots.clear()
	thief = null
	state = ""
	wait = GAP * lerpf(1.0, k.rush(), 0.5) * randf_range(0.9, 1.15)
	# Önce kudurmuş silah görünsün, sonra kart açılsın, olay da hemen üstüne binmesin.
	_owed = 2.4 if won else 0.8
	k.event_wait = maxf(k.event_wait, 7.0)


func _other_huy() -> String:
	if _last_by != "" and _last_by != huy:
		return _last_by
	return k.huy.ORDER[(k.huy.ORDER.find(huy) + 1) % 4]


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	_fly = maxf(0.0, _fly - delta)
	if not fever.is_empty():
		fever.left -= delta
		if fever.left <= 0.0 or not k.arms.has(fever.key):
			fever.clear()
	if thief == null:
		if _owed > 0.0:
			_owed -= delta
			if _owed <= 0.0 and k.picks > 0 and k.hand.is_empty() and k.hp > 0.0 and k.rest <= 0.0:
				k._deal()
				return
		_step_shots(delta)
		wait -= delta
		if wait <= 0.0 and can_come():
			come()
		return
	if thief.gone or thief not in k.herd:
		give_back(false)
		return
	_rest -= delta
	left -= delta
	thief.grown = 1.0
	thief.sick = 0.0
	if state == "gel":
		if thief.at.distance_to(k.me) < 24.0 or left <= 0.0:
			thief.at = k.me + (thief.at - k.me).limit_length(24.0)
			_steal()
		return
	thief.mark = huy
	thief.mark_left = 9.0
	thief.born = true
	_brag -= delta
	if _brag <= 0.0:
		_brag = randf_range(4.0, 6.0)
		k._say(thief.at + Vector2(0, -44), BRAGS.pick_random(), 1.6)
	# Çuvalın deliğinden kırıntı dökülür: kovalamak boşa gitmez.
	_drip -= delta
	if _drip <= 0.0:
		_drip = 1.1
		k._drop_crumb(thief.at, 1)
	for sheep: Object in k._near(thief.at, 26.0):
		if sheep != thief:
			sheep.push += (sheep.at - thief.at).normalized() * 60.0
	_attack -= delta
	if _attack <= 0.0 and thief.frozen <= 0.0 and thief.lift <= 0.0:
		_fire()
	_step_shots(delta)
	if left <= 0.0:
		k._say(thief.at + Vector2(0, -44), "YORULDUM. AL ŞUNU.", 1.8)
		k.fx.word(k._on(k.me) + Vector2(0, -34), "SİLAHIN DÖNDÜ", RetroUI.ACCENT_GREEN, 12, 1.2)
		thief.gone = true
		give_back(false)


## Hırsızın yönü; uzunluğu hız çarpanıdır.
func steer(to: Vector2, gap: float) -> Vector2:
	if state != "kac":
		return to / maxf(gap, 0.01) * 2.3
	# Çevrende koşar, arada dibinden geçip nispet yapar: her menzildeki silah yetişir.
	var want := 88.0 + 52.0 * sin(thief.age * 1.1)
	var in_way := to / maxf(gap, 0.01)
	return (in_way.orthogonal() * _turn + in_way * clampf((gap - want) / 40.0, -1.4, 1.6)).limit_length(1.35)


## Silahlar hırsıza böyle değer: yalnız başka huy tepkir, her tepkime bir ilmek söker.
func hit(by: String, silent: bool) -> void:
	if state != "kac":
		return
	if not silent:
		thief.flash = 0.6
	if by == "" or by == huy or _rest > 0.0:
		return
	thief.mark = huy
	k.huy._react(thief, k.huy.pair(huy, by))
	if state != "kac":
		return
	thief.mark = huy
	_rest = 1.6
	_last_by = by
	knots -= 1
	var at: Vector2 = k._on(thief.at)
	k.fx.ring(at, k.huy.HUYS[by].tint, 46.0, 0.35)
	k.fx.word(at + Vector2(0, -40), "İLMEK SÖKÜLDÜ" if knots > 0 else "ÇUVAL YIRTILDI", RetroUI.ACCENT_AMBER, 12, 1.0)
	k.play("cirt", 1.2, 60)
	k.jolt(2.0)
	_turn = -_turn
	if knots > 0:
		k._say(thief.at + Vector2(0, -44), CRIES.pick_random(), 1.0)
		return
	_caught()


func _caught() -> void:
	var robber := thief
	var at: Vector2 = robber.at
	var name_of := title(loot.key)
	k.shout("GERİ ALDIN: %s KUDURDU" % name_of, RetroUI.ACCENT_GREEN)
	k.play("buyuk_surum", 1.4)
	give_back(true)
	k.safe = maxf(k.safe, 1.0)
	k._kill(robber)
	for i in 8:
		k._drop_crumb(at + Vector2.from_angle(i * TAU / 8.0) * 16.0, 1)
	k._boom(at, 120.0 * k._wide(), 5.0 * k._force(), k.huy.HUYS[huy].tint, huy)


## Kudurmuş silah kaynaşırsa kuduruğu yeni silaha geçer.
func fused(a: String, b: String, key: String) -> void:
	if fever.get("key", "") in [a, b]:
		fever.key = key


## Kudurmuş silahın hız çarpanı.
func pace(key: String) -> float:
	return 2.0 if fever.get("key", "") == key else 1.0


## Kudurmuş silahın o anki huyu; öyle bir silah değilse boş.
func fever_huy(key: String) -> String:
	if fever.get("key", "") != key:
		return ""
	_flip += 1
	return fever.huys[(_flip / 3) % 2]


# ---------------------------------------------------------------- hırsızın hamleleri

func _style() -> String:
	if k.ARMS.has(loot.key):
		return loot.key
	var huys: Array = k.huy.huys_of(loot.key)
	_flip += 1
	return STYLE_OF[huys[_flip % huys.size()]]


func _fire() -> void:
	var style := _style()
	_attack = WAITS[style]
	var from: Vector2 = thief.at
	var way: Vector2 = (k.me - from).normalized()
	match style:
		"bicak":
			for i in 3:
				_shot("bicak", from, way.rotated((i - 1) * 0.28) * 165.0, 1.7)
			k.play("kes_1", 0.8, 90, -3.0)
		"mayin":
			if shots.size() < 14:
				_shot("mayin", from, Vector2.ZERO, 6.0)
		"makas":
			for blade in blades():
				if blade.distance_to(k.me) < 15.0:
					k._struck(HARM, blade)
				for sheep: Object in k._near(blade, 10.0):
					_graze(sheep, 1.5)
		"pencere":
			for i in 2:
				_shot("pencere", k.me + k.pad.move * 40.0 * i + Vector2(randf_range(-14, 14), randf_range(-14, 14)), Vector2.ZERO, 1.0)
		"kirkma":
			_shot("kirkma", from, way * 215.0, 2.3)
			k.play("cetvel", 0.7, 90, -4.0)
		"yun":
			for sheep: Object in k._near(from, 66.0):
				_graze(sheep, 0.7)
		"menu":
			_shot("menu", k.me + k.pad.move * 26.0, Vector2.ZERO, 1.0)
			k.play("pencere", 0.8, 90, -4.0)
		"kopek":
			_shot("kopek", from, way * 135.0, 2.4)
			k.play("hav", 1.0, 90, -4.0)


func _shot(kind: String, at: Vector2, vel: Vector2, life: float) -> void:
	shots.append({"kind": kind, "at": at, "vel": vel, "life": life, "t": 0.0, "spin": vel.angle(), "seen": []})


# Hırsızın silahı sürüyü de biçer: koyun huyu kapar, parası yine senin.
func _graze(sheep: Object, hit_of: float) -> void:
	if sheep == thief or sheep.gone:
		return
	k._hurt(sheep, hit_of * k._force(), false, huy)


## Çevresinde dönen çalıntı makaslar.
func blades() -> Array[Vector2]:
	var list: Array[Vector2] = []
	for i in 3:
		list.append(thief.at + Vector2.from_angle(k.clock * 4.0 + i * TAU / 3.0) * 38.0)
	return list


## Yün fırtınasını çaldıysa yanında ağır yürürsün.
func drag() -> float:
	return 0.6 if on() and loot.get("key", "") == "yun" and k.me.distance_to(thief.at) < 66.0 else 1.0


func _step_shots(delta: float) -> void:
	for i in range(shots.size() - 1, -1, -1):
		var shot := shots[i]
		shot.t += delta
		shot.life -= delta
		match str(shot.kind):
			"bicak", "kirkma", "kopek":
				if shot.kind == "kopek":
					shot.vel = (shot.vel as Vector2).lerp((k.me - shot.at).normalized() * 135.0, 1.0 - exp(-2.5 * delta))
				elif shot.kind == "kirkma" and shot.life < 1.2 and thief != null:
					shot.vel = (shot.vel as Vector2).lerp((thief.at - shot.at).normalized() * 230.0, 1.0 - exp(-4.0 * delta))
				shot.at += shot.vel * delta
				shot.spin += delta * 12.0
				var wide := 15.0 if shot.kind == "kirkma" else 8.0
				if (shot.at as Vector2).distance_to(k.me) < wide + 5.0:
					k._struck(HARM, shot.at)
					if shot.kind != "kirkma":
						shot.life = 0.0
				for sheep: Object in k._near(shot.at, wide):
					if sheep not in shot.seen:
						shot.seen.append(sheep)
						_graze(sheep, 2.0)
			"mayin":
				if shot.t > 0.7 and (shot.at as Vector2).distance_to(k.me) < 14.0:
					k._struck(HARM, shot.at)
					shot.life = 0.0
				if shot.life <= 0.0:
					k._boom(shot.at, 34.0, 2.5 * k._force(), RetroUI.ACCENT_RED, huy)
			"pencere", "menu":
				if shot.life <= 0.0:
					var area := area_of(shot)
					if area.has_point(k.me):
						k._struck(HARM, area.get_center())
					for sheep: Object in k._near(shot.at, 40.0):
						if area.has_point(sheep.at):
							_graze(sheep, 3.0)
					k.fx.burst(k._on(shot.at), k.C_SICK, 10, 150.0)
					k.play("carpi", 0.9, 90, -5.0)
		if shot.life <= 0.0:
			shots.remove_at(i)


func area_of(shot: Dictionary) -> Rect2:
	var size := Vector2(76, 56) if shot.kind == "menu" else Vector2(52, 40)
	return Rect2(shot.at - size * 0.5, size)


# ---------------------------------------------------------------- çizim

## Yerdekiler: düşecek pencerenin gölgesi, mayın.
func draw_low() -> void:
	for shot in shots:
		var at: Vector2 = k._on(shot.at)
		match str(shot.kind):
			"mayin":
				k.stamp("hata", int(k.clock * 6.0) % 4, at, 1.6, Color(1.0, 0.6, 0.6) if int(k.clock * 7.0) % 2 == 0 else Color.WHITE)
				k.draw_arc(at, 12.0, 0, TAU, 16, RetroUI.ACCENT_RED, 1.5)
			"pencere", "menu":
				var area := area_of(shot)
				area.position = k._on(area.position)
				var fill: float = clampf(shot.t / 1.0, 0.0, 1.0)
				k.draw_rect(area, Color(RetroUI.ACCENT_RED, 0.12 + 0.2 * fill))
				k.draw_rect(area, RetroUI.ACCENT_RED, false, 2.0)
				k.draw_rect(Rect2(area.get_center() - area.size * 0.5 * fill, area.size * fill), Color(RetroUI.ACCENT_RED, 0.25))
	if on() and loot.key == "yun":
		var at: Vector2 = k._on(thief.at)
		k.draw_circle(at, 66.0, Color(1, 1, 1, 0.1))
		for i in 7:
			var a: float = k.clock * 2.6 + i * TAU / 7.0
			k.draw_arc(at, 30.0 + i * 5.0, a, a + 1.6, 12, Color(k.C_WOOL, 0.7), 3.0)


## Hırsızın üstündekiler: maske, sırtındaki silah, ilmekler. at: sprite'ın yeri.
func draw_thief(at: Vector2, size: float, side: float) -> void:
	# Siyah maske, içinde beyaz göz.
	var face := at + Vector2(side * 11.0, -7.0) * size
	k.draw_rect(Rect2(face - Vector2(9, 4) * size, Vector2(17, 7.5) * size), RetroUI.INK_BLACK)
	k.draw_line(face - Vector2(side * 8.0, 0) * size, face - Vector2(side * 16.0, 4.0 + 2.0 * sin(k.clock * 9.0)) * size, RetroUI.INK_BLACK, 3.0)
	for i in 2:
		k.draw_rect(Rect2(face + Vector2(-5.5 + i * 6.5, -1.8) * size, Vector2(3.4, 3.2) * size), Color.WHITE)
		k.draw_rect(Rect2(face + Vector2(-4.6 + i * 6.5 + side * 0.8, -1.0) * size, Vector2(1.6, 1.8) * size), RetroUI.INK_BLACK)
	if state != "kac":
		return
	# Çuval ve içinden taşan silah.
	var sack := at + Vector2(-side * 9.0, -17.0) * size
	k.draw_circle(sack, 13.0 * size + 1.8, RetroUI.INK_BLACK)
	k.draw_circle(sack, 13.0 * size, RetroUI.CARDBOARD)
	k.draw_circle(sack + Vector2(-3, -3) * size, 8.0 * size, RetroUI.CARDBOARD.lightened(0.18))
	k.draw_circle(sack + Vector2(0, -13) * size, 20.0, Color(k.huy.HUYS[huy].tint, 0.28 + 0.12 * sin(k.clock * 8.0)))
	k.huy.icon(loot.key, sack + Vector2(0, -13) * size, 38.0)
	# İlmekler: kalan düğüm sayısı.
	for i in KNOTS:
		var spot := at + Vector2(-19.5 + i * 13.0, -64.0)
		k.draw_circle(spot, 5.2, RetroUI.INK_BLACK)
		k.draw_circle(spot, 3.8, RetroUI.ACCENT_AMBER if i < knots else RetroUI.HEADER_DARK)
	if loot.key == "makas":
		for blade in blades():
			k._draw_scissors(k._on(blade), k.clock * 14.0)


func draw_high() -> void:
	for shot in shots:
		var at: Vector2 = k._on(shot.at)
		if shot.kind in ["bicak", "kirkma", "kopek"]:
			k.draw_circle(at, 13.0, Color(RetroUI.ACCENT_RED, 0.3))
		match str(shot.kind):
			"bicak":
				k.stamp("disket_bicak", 0, at, 0.9, Color(1.4, 0.75, 0.75), shot.spin)
			"kirkma":
				k._draw_clipper(at, shot.spin, 0.8)
			"kopek":
				k.stamp("yavru", int(k.clock * 10.0) % 6, at, 0.9, Color(1.0, 0.75, 0.75), 0.0, shot.vel.x < 0.0)
	if _fly > 0.0:
		var t := 1.0 - _fly / 0.5
		var at: Vector2 = k._on(_fly_from.lerp(k.me, t)) - Vector2(0, sin(t * PI) * 46.0)
		k.draw_circle(at, 24.0, Color(RetroUI.ACCENT_AMBER, 0.35))
		k.huy.icon(_fly_key, at, lerpf(46.0, 22.0, t))
	if not fever.is_empty():
		# Kudurmuş silah başının üstünde titrer.
		var at: Vector2 = k._on(k.me) + Vector2(sin(k.clock * 50.0) * 1.5, -38.0 + cos(k.clock * 43.0) * 1.5)
		var one: Color = k.huy.HUYS[fever.huys[int(k.clock * 6.0) % 2]].tint
		k.draw_circle(at, 14.0, Color(one, 0.35))
		k.huy.icon(fever.key, at, 22.0)
		k.gauge(Rect2(at.x - 13, at.y + 14, 26, 2), fever.left / FEVER, one)


## Kovalamacanın ışığı: gökten iki projektör ve kenarlarda dönen çakar.
func draw_light() -> void:
	if thief == null:
		return
	var at: Vector2 = k._on(thief.at)
	for n in (2 if at.y > 90.0 else 0):
		var top := Vector2(150.0 + 340.0 * n + 60.0 * sin(k.clock * 0.9 + n * 2.0), 28.0)
		var off := (at - top).normalized().orthogonal() * 44.0
		k.draw_colored_polygon(PackedVector2Array([top - off * 0.12, top + off * 0.12, at + off, at - off]), Color(1.0, 0.96, 0.75, 0.13))
	k.draw_circle(at, 48.0, Color(1.0, 0.96, 0.75, 0.13))
	k.draw_arc(at, 48.0, 0, TAU, 30, Color(1.0, 0.96, 0.75, 0.45), 1.5)
	if state != "kac":
		return
	var beat := 0.5 + 0.5 * sin(k.clock * 7.0)
	for n in 2:
		var tint := Color(RetroUI.ACCENT_RED if n == 0 else RetroUI.SHIELD_BLUE, 0.34 * (beat if n == 0 else 1.0 - beat))
		var x := 0.0 if n == 0 else 640.0
		var deep := 120.0 if n == 0 else -120.0
		k.draw_polygon(PackedVector2Array([Vector2(x, 28), Vector2(x + deep, 28), Vector2(x + deep, 372), Vector2(x, 372)]), PackedColorArray([tint, Color(tint, 0.0), Color(tint, 0.0), tint]))
	# Ekrandan çıktıysa ok.
	if at.x < 20 or at.x > 620 or at.y < 60 or at.y > 330:
		var spot := Vector2(clampf(at.x, 26, 614), clampf(at.y, 72, 316))
		var way := (at - spot).normalized()
		k.draw_colored_polygon(PackedVector2Array([spot + way * 12.0, spot + way.orthogonal() * 9.0 - way * 5.0, spot - way.orthogonal() * 9.0 - way * 5.0]), RetroUI.ACCENT_AMBER)


## Solda: ne çalındı, hangi huy değmeli.
func draw_hud() -> void:
	if state != "kac":
		return
	var name_of := "HIRSIZ KOYUN: " + title(loot.key)
	var wide: float = maxf(k.BOLD.get_string_size(name_of, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x, 170.0) + 16.0
	var area := Rect2(8, 34, wide, 32)
	k.box(area, RetroUI.HEADER_DARK)
	k.draw_rect(Rect2(area.position, Vector2(3, 32)), RetroUI.ACCENT_RED)
	k.draw_string(k.BOLD, area.position + Vector2(8, 11), name_of, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, RetroUI.ACCENT_RED)
	k.draw_string(k.THIN, area.position + Vector2(8, 24), "Yaklaş, tepkimeyle söktür:", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.TEXT_LIGHT)
	var x: float = area.position.x + 14.0 + k.THIN.get_string_size("Yaklaş, tepkimeyle söktür:", HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
	for one: String in helpers():
		k.huy.sign_at(one, Vector2(x + 2.0, area.position.y + 21.0), 1.0)
		x += 15.0
	k.draw_rect(Rect2(area.position + Vector2(3, 30), Vector2((wide - 3) * clampf(left / PATIENCE, 0, 1), 2)), RetroUI.ACCENT_RED)


## Elindeki silahların hırsızı tepkiten huyları.
func helpers() -> Array:
	var list: Array = []
	for key: String in k.arms:
		for one: String in k.huy.huys_of(key):
			if one != huy and one not in list:
				list.append(one)
	return list
