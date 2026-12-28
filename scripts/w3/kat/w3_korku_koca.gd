extends RefCounted
## HİÇBİR ŞEYDEN KORKMAYAN: bir odayı dolduran, güneş gözlüklü koca yaratık taşınır. Tek ekran umurunda değildir; kendini birkaç odada birden görünce kaçar
## ve binayı peşinden sürükler: odalar vagon olur, içindekiler yolda dökülür. Kaç odanın eksik olduğu başının üstündeki gözlerden okunur.
## Tarifle bağı: takılı kamera onu kendiliğinden gösterir (bir göz), karışıma katılan görüntüsü iki göz sayılır, dört huy birden büyür.

const SIT := 27.0
## Bu kadar sürede bir, bir göz kendiliğinden yanar: oyuncu yavaş olsa da biter.
const HELP := 9.0
const LIFE := 11.0
const GASP := 0.8
const RIDE := 4.4
const HOME := 5.4
const PALE := Color("ffe27a")
## Yaratık resimlerindeki gözlerin yeri (ortaya göre): sol lens x0 x1, sağ lens x0 x1, y0 y1.
const LENS := [[-24, -2, 4, 26, -14, 8], [-18, 0, 2, 20, -22, -4], [-20, -2, 4, 22, -6, 12], [-20, -2, 4, 22, -14, 4], [-18, 20, -18, 20, -24, 14], [-30, -8, 10, 32, -26, -4], [-24, -2, 4, 26, -14, 8], [-18, 0, 2, 20, -28, -10], [-20, -2, 4, 22, -12, 6], [-26, -4, 6, 28, -24, -2], [-22, 0, 2, 24, -10, 12], [-18, 0, 2, 20, 16, 34]]

var k: Node2D
var on := false
## otur: odada, kac: binayı sürükler, git: sıkıldı, gidiyor
var phase := ""
var t := 0.0
var n := 0
var home := Vector2i.ZERO
var need := 3
var times := 0
var free := 0
var lit := 0
var hop := 0.0
var _drop_wait := 0.0
var _swapped := false


func start() -> void:
	on = true
	phase = "otur"
	t = 0.0
	n = k.cast.pick_random()
	home = Vector2i(randi() % 3, randi() % 2)
	need = 3 + mini(1, times) + int(k.crew.size() >= 2)
	times += 1
	free = 0
	lit = 0
	hop = 1.0
	_swapped = false
	# Odadakiler yan odaya geçer, kendini ona ait bilen kameralar da.
	var next := Vector2i(1 if home.x != 1 else 0, home.y)
	for j: Dictionary in k.beasts:
		if int(j.state) == 0 and k.cell(j.at) == home:
			j.goal = k._floor_spot(next)
			j.pace = 3.0
	k.shout("HİÇBİR ŞEYDEN KORKMAYAN TAŞINDI", RetroUI.ACCENT_AMBER)
	k.play("gulle", 0.6)
	k.play("tas", 0.5)
	k.jolt(7.0, 0.4)


func stop() -> void:
	on = false
	phase = ""


func riding() -> bool:
	return on and phase == "kac"


func sits(at: Vector2i) -> bool:
	return on and phase == "otur" and at == home


func spot() -> Vector2:
	return k.space(home).get_center() + Vector2(0, 6)


## Oda oda kaç göz: kendi ekranı ya da takılı kamera bir, onu içeren karışım iki sayılır.
func eyes() -> Dictionary:
	var seen := {}
	for one: Dictionary in k.crew:
		if k.cell(one.at) != home:
			seen[k.cell(one.at)] = 1
	for show: Dictionary in k.shows:
		var at: Vector2i = k.cell(show.at)
		if show.get("koca", false) and at != home:
			seen[at] = maxi(int(seen.get(at, 0)), 2 if int(show.kind) >= 0 else 1)
	return seen


func step(delta: float) -> void:
	t += delta
	hop = maxf(0.0, hop - delta * 2.0)
	match phase:
		"otur":
			var own := 0
			for count: int in eyes().values():
				own += count
			if int(t / HELP) > free:
				free += 1
				k.play("cit", 0.7)
			var now := mini(need, own + free)
			if now > lit:
				hop = 1.0
				k.play("dll_takas", 0.8 + 0.2 * now)
				k.jolt(2.0 + now, 0.2)
				k._say(spot() - Vector2(0, 34), ["BANA NE", "O KİM?", "BANA BENZİYOR", "HAYIR HAYIR"][mini(3, maxi(0, 3 - (need - now)))], RetroUI.TEXT_LIGHT, 14)
			lit = now
			if lit < need and t < SIT:
				return
			if own == 0:
				# Kimse uğraşmadı: sıkılır gider, ödemez.
				phase = "git"
				t = 0.0
				k._say(spot(), "BURASI SIKICI", RetroUI.TEXT_LIGHT, 14)
				return
			_run()
		"git":
			if t > 1.0:
				_over()
		"kac":
			_drag(delta)


func _run() -> void:
	phase = "kac"
	t = 0.0
	_drop_wait = 0.0
	k.held = {}
	k.acts.clear()
	k.shows.clear()
	k.shot = {"hits": 0}
	k._crowd_in(maxi(0, 18 - k.beasts.size()))
	for j: Dictionary in k.beasts:
		if int(j.state) in [1, 2, 3, 4]:
			j.state = 0
		j.shock = 9.0
	k.note("koca", spot())
	k._say(spot() - Vector2(0, 40), "BU BEN MİYİM?!", RetroUI.TEXT_LIGHT, 24)
	k.play("hapsu", 0.5)
	k.jolt(6.0, 0.4)


## Oda vagonlarından sırayla dökülürler.
func _drag(delta: float) -> void:
	if t > GASP and t - delta <= GASP:
		k.shout("BİNAYI DA GÖTÜRÜYOR!", RetroUI.ACCENT_AMBER)
		k.play("roket", 0.7)
	if t > GASP and t < RIDE:
		_drop_wait -= delta
		if int(t / 0.4) != int((t - delta) / 0.4):
			k.play("tas", 0.9 + 0.1 * (int(t / 0.4) % 3), 60)
			k.jolt(3.0, 0.15)
		if t > GASP + 0.7 and _drop_wait <= 0.0:
			_drop_wait = 0.17
			var list: Array = k._all()
			if not list.is_empty():
				var j: Dictionary = list.pick_random()
				j.rooms = 4
				j.by = [0, 1, 2, 3]
				j.own = int(j.n) == n
				j.dir = k.WAYS.pick_random()
				k._out(j)
	if t >= RIDE and not _swapped:
		# Geri gelen odalar başka binanın odalarıdır.
		_swapped = true
		k._sunrise()
	if t >= HOME:
		for j: Dictionary in k.beasts:
			j.shock = 0.0
		# Yeni binanın sakinleri tavandan iner, oyuncu boş odaya bakmasın.
		k._crowd_in(maxi(0, 10 - k.beasts.size()))
		k._earn(k.HOUSE.get_center(), 9.0 * k._rate(), true)
		k.play("nakavt", 1.0)
		k.jolt(8.0, 0.35)
		_over()


func _over() -> void:
	stop()
	k.koca_done()


# ---------------------------------------------------------------- binanın treni

func _path(u: float) -> Vector2:
	return Vector2(320.0 + 220.0 * sin(1.75 * u + 0.4), 192.0 + 92.0 * sin(3.5 * u + 0.2))


## Oda vagonu şimdi nerede: {at (ortası), s (ölçek)}. Yakın oda önde gider.
func wagon(at: Vector2i) -> Dictionary:
	var base: Vector2 = k.space(at).get_center()
	if not riding():
		return {"at": base, "s": 1.0}
	var line := _order(at)
	var u := t - GASP - 0.24 * (line + 1)
	var join := smoothstep(0.0, 0.45, u)
	var back := smoothstep(RIDE + 0.07 * line, RIDE + 0.55 + 0.07 * line, t)
	var where := base.lerp(_path(u), join).lerp(base, back)
	return {"at": where, "s": lerpf(lerpf(1.0, 0.46, join), 1.0, back)}


func _order(at: Vector2i) -> int:
	var list := range(6).map(func(i: int) -> Vector2i: return Vector2i(i % 3, i / 3))
	list.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return (a - home).length_squared() * 10 + a.x + a.y * 3 < (b - home).length_squared() * 10 + b.x + b.y * 3)
	return list.find(at)


## Odadaki bir nokta trende nereye düşer: {at, s}.
func ride(where: Vector2) -> Dictionary:
	if not riding():
		return {"at": where, "s": 1.0}
	var room: Vector2i = k.cell(where)
	var car := wagon(room)
	return {"at": car.at + (where - k.space(room).get_center()) * float(car.s), "s": car.s}


func draw_train(shake: Vector2) -> void:
	k.draw_rect(Rect2(0, 0, 640, 360), Color("141030"))
	for i in 40:
		var star := Vector2(fposmod(i * 97.0 - t * (30.0 + 12.0 * (i % 4)), 640.0), 30.0 + fposmod(i * 53.0, 320.0))
		k.draw_rect(Rect2(star, Vector2(2 + 6 * (i % 2), 2)), Color("8f86d8"))
	k.draw_circle(Vector2(566, 82), 26.0, Color("fff2c0"))
	k.draw_circle(Vector2(577, 76), 22.0, Color("141030"))
	var cars: Array = range(6).map(func(i: int) -> Vector2i: return Vector2i(i % 3, i / 3))
	cars.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return _order(a) > _order(b))
	# Kopan duvar boruları vagonları bağlar.
	var last := body_at()
	for i in 6:
		var room: Vector2i = cars[5 - i]
		var car := wagon(room)
		if t > GASP and float(car.s) < 0.95:
			k.draw_line(last + shake, car.at + shake, RetroUI.INK_BLACK, 9.0)
			k.draw_line(last + shake, car.at + shake, RetroUI.ACCENT_AMBER, 4.0)
		last = car.at
	var frame: Rect2 = W3Art.cell("sb_bina", k.nights % 4 * 2 + 1)
	for room: Vector2i in cars:
		var car := wagon(room)
		var area: Rect2 = k.space(room)
		var size: Vector2 = area.size * float(car.s)
		var hop_now := 4.0 * sin(t * 22.0 + _order(room) * 1.3) * float(float(car.s) < 0.95)
		var goal := Rect2(car.at - size * 0.5 + shake + Vector2(0, hop_now), size)
		k.draw_rect(goal.grow(3.0), RetroUI.INK_BLACK)
		k.draw_texture_rect_region(W3Art.texture("sb_bina"), goal, Rect2(frame.position + area.position - Vector2(0, 22), area.size))
		if float(car.s) < 0.95:
			for side: float in [-0.3, 0.3]:
				var wheel := Vector2(goal.get_center().x + goal.size.x * side, goal.end.y + 3.0)
				k.draw_circle(wheel, 8.0, RetroUI.INK_BLACK)
				k.draw_line(wheel - Vector2.from_angle(t * 14.0) * 5.0, wheel + Vector2.from_angle(t * 14.0) * 5.0, RetroUI.ACCENT_AMBER, 2.0)


# ---------------------------------------------------------------- kendisi

func body_at() -> Vector2:
	if phase == "git":
		return spot() - Vector2(0, 420.0 * t * t)
	if phase != "kac":
		return spot() - Vector2(0, maxf(0.0, 0.35 - t) * 1000.0)
	var u := t - GASP
	var where := spot().lerp(_path(u), smoothstep(0.0, 0.35, u))
	return where + Vector2(maxf(0.0, t - RIDE) * 900.0, 0)


## Oda dolduran beden; gözlük korkunca düşer.
func draw_body(shake: Vector2) -> void:
	var at := body_at() + shake
	var size := 2.25
	var turn := sin(k.clock * 1.6) * 0.03
	var squash := 1.0
	var mood := 0
	var slip := 14.0 * float(lit) / float(need)
	if phase == "kac":
		mood = 1
		size = lerpf(2.25, 1.35, smoothstep(GASP, GASP + 0.4, t))
		turn = sin(t * 26.0) * 0.14
		at.y -= absf(sin(t * 17.0)) * 8.0 * float(t > GASP)
		slip = 14.0 + 420.0 * t * t
		if t < GASP:
			size += 0.25 * sin(t / GASP * PI)
			at.x += sin(t * 70.0) * 3.0
	else:
		squash = 1.0 + 0.12 * hop * sin(hop * 14.0)
		if lit >= need - 1:
			at.x += sin(k.clock * 60.0) * 1.5
	k.draw_set_transform(at + Vector2(0, 70.0 * size / 2.25), 0.0, Vector2(1.0, 0.25))
	k.draw_circle(Vector2.ZERO, 74.0 * size / 2.25, Color(RetroUI.INK_BLACK, 0.4))
	k.draw_set_transform(Vector2.ZERO)
	k.stamp("sb_yaratik", n * 3 + mood, at, size * squash, Color.WHITE, turn)
	shades(at, size * squash, slip * size / 2.25)
	if phase != "otur":
		return
	# Ne eksik: yanan göz görülen oda, boş halka eksik oda.
	var head: Vector2 = k.space(home).position + Vector2(k.ROOM.x * 0.5, 17) + shake
	k.draw_rect(Rect2(head - Vector2(need * 13.0 + 5.0, 13), Vector2(need * 26.0 + 10.0, 26)), Color(RetroUI.INK_BLACK, 0.8))
	for i in need:
		var eye := head + Vector2((i - (need - 1) * 0.5) * 26.0, 0)
		if i < lit:
			k.draw_circle(eye, 10.0, RetroUI.TEXT_LIGHT)
			k.draw_circle(eye + Vector2(2.0 * sin(k.clock * 6.0 + i), 0), 5.0, RetroUI.INK_BLACK)
		else:
			k.draw_arc(eye, 8.0, 0, TAU, 18, Color(PALE, 0.55 + 0.45 * sin(k.clock * 6.0 + i)), 2.5)
	k.text(Vector2(head.x, k.space(home).end.y - 12.0 + shake.y), "TUT, %d ODAYA DAHA BIRAK" % (need - lit), 11, PALE)


## Güneş gözlüğü; ekrandaki küçük görüntüsünde de durur.
func shades(at: Vector2, size: float, down := 0.0) -> void:
	if at.y + down > 420.0:
		return
	var px := W3Art.PX * size
	var box: Array = LENS[n]
	var top := at.y + float(box[4]) * px + down
	var high := maxf(3.0, float(box[5] - box[4]) * px * 0.85)
	var left := at.x + float(box[0]) * px
	var right := at.x + float(box[3]) * px
	k.draw_rect(Rect2(left - 3.0 * px, top, right - left + 6.0 * px, maxf(1.5, 4.0 * px)), RetroUI.INK_BLACK)
	for i in 2:
		var x0 := at.x + float(box[i * 2]) * px
		var wide := float(box[i * 2 + 1] - box[i * 2]) * px
		k.draw_rect(Rect2(x0 - px, top, wide + 2.0 * px, high), RetroUI.INK_BLACK)
		k.draw_rect(Rect2(x0 + 2.0 * px, top + 2.0 * px, wide * 0.3, high * 0.25), Color("8f86d8"))


## Onu gören ekranlardan gözüne giden çizgi; elinde görüntüsü varken eksik odalar yanıp söner.
func draw_lines(shake: Vector2) -> void:
	if phase != "otur":
		return
	var seen := eyes()
	for room: Vector2i in seen:
		var from: Vector2 = k.space(room).get_center()
		for show: Dictionary in k.shows:
			if show.get("koca", false) and k.cell(show.at) == room:
				from = show.at - Vector2(0, 14)
		for one: Dictionary in k.crew:
			if k.cell(one.at) == room:
				from = one.at
		var share := fposmod(k.clock * 1.4, 1.0)
		k.draw_dashed_line(from + shake, spot() + shake, Color(PALE, 0.7), 2.0, 7.0)
		k.draw_circle(from.lerp(spot(), share) + shake, 4.0, PALE)
	if k.held.get("koca", false):
		for i in 6:
			var room := Vector2i(i % 3, i / 3)
			if room != home and not seen.has(room):
				var area: Rect2 = k.space(room)
				k.draw_rect(Rect2(area.position + shake, area.size).grow(-7), Color(PALE, 0.45 + 0.4 * sin(k.clock * 9.0)), false, 3.0)
				k.draw_arc(area.get_center() + shake, 15.0, 0, TAU, 24, Color(PALE, 0.7), 3.0)
				k.draw_circle(area.get_center() + shake, 5.0, Color(PALE, 0.7))
