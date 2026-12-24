class_name TdTower
extends Node2D
## Sokete takılan kule. Son değerlerini TdGame.refresh() yazar; saldırı türü TdTowerData.attack'tır.

const Attack := TdTowerData.Attack
const MAX_LEVEL := 3
const LEVEL_DAMAGE := [1.0, 1.9, 3.6]
const LEVEL_TEA := [1.0, 1.5, 2.1]
## Yükseltme fiyatı, kulenin ilk fiyatının katı.
const LEVEL_COST := [0.9, 1.9]
const RUN_SPEED := 190.0
## World 1 kozmetiği takılıysa kule o kılıkla görünür.
const SKINNED := {"w2_dayi": "guard", "w2_stajyer": "intern", "w2_bot": "reply_bot"}
## Kaide sprite ortasından bu kadar aşağıdadır; soketin üstüne otursun.
const LIFT := -17.0

var data: TdTowerData
var level := 1
var socket := 0
## Bu kuleye harcanan Lehim.
var spent := 0
var home := Vector2.ZERO

var damage := 0.0
var interval := 1.0
var reach := 0.0
## Çaycı'dan gelen hız payı.
var tea := 0.0
## Uyuyan ya da sıkışan kulenin kalan süresi; tıklayınca hemen biter.
var asleep := 0.0
## Makarnaya dolandı mı (yalnızca çizim).
var tangled := false
## Bu kulenin vurduğu toplam hasar.
var dealt := 0.0

var _wait := 0.2
var _count := 0
var _heat := 0.0
var _focus: Array[TdEnemy] = []
var _clock := randf() * TAU
var _swing := 0.0
var _facing := 1.0
var _moving := false


func setup(from: TdTowerData, index: int, at: Vector2) -> void:
	data = from
	socket = index
	home = at
	position = at
	z_index = 5


func is_master() -> bool:
	return level >= MAX_LEVEL


func tick(delta: float, game: TdGame) -> void:
	_clock += delta
	_swing = maxf(0.0, _swing - delta * 4.0)
	_moving = false
	if asleep > 0.0:
		asleep -= delta
		tangled = tangled and asleep > 0.0
		_focus.clear()
		return
	_wait -= delta * game.tempo() * (1.0 + tea)
	match data.attack:
		Attack.TEA:
			return
		Attack.SMASH:
			_run(delta, game)
			return
		Attack.BEAM:
			_beam(delta, game)
			return
	if _wait > 0.0:
		return
	var found := game.enemies_near(home, reach)
	if found.is_empty():
		_wait = 0.0
		return
	_strike(found[0].position)
	var p := game.progress
	match data.attack:
		Attack.SLIPPER:
			for i in 1 + int(is_master()) + int(p.total("ek_dayi")):
				var shot := game.shoot(self, found[i % found.size()], TdShot.Look.SLIPPER)
				shot.position += Vector2(_facing * 7, -12 - i * 5)
			_count += 1
			if p.has("dayi_hop") and _count % 5 == 0:
				for foe in found:
					foe.stun(0.7)
				game.puff(home + Vector2(0, -26), "HOP HEMŞERİM!", RetroUI.ACCENT_AMBER)
		Attack.GUST:
			for foe in found:
				foe.shove(data.power * p.mult("itme") * (2.0 if foe.is_flying() else 1.0))
				if is_master():
					foe.slow(0.3, 1.5)
				game.hit(foe, damage, data.id)
			game.wave_ring(home, reach, data.tint)
			game.cue("fan")
		Attack.CHAIN:
			game.chain(self, found[0], int(data.power) + int(p.total("ek_bot")) + (3 if is_master() else 0))
		Attack.PUDDLE:
			game.pour(self, found[0], 19.0 * (1.42 if is_master() else 1.0), data.power * p.mult("sure_macun"), 0.4 + p.total("yavas"))
			game.cue("splat")
		Attack.SNIPE:
			var target := found[0]
			for foe in found:
				if foe.hp > target.hp:
					target = foe
			_count += 1
			var shot := game.shoot(self, target, TdShot.Look.PAPER)
			shot.damage = damage * (3.0 if is_master() and _count % 3 == 0 else 1.0)
			game.cue("print")
			if not p.has("yazici_sikisma") and randf() < 0.07:
				asleep = 3.5
				game.puff(home + Vector2(0, -24), "KAĞIT SIKIŞTI!", RetroUI.ACCENT_RED)
		Attack.BLAST:
			var shot := game.shoot(self, found[0], TdShot.Look.FUSE)
			shot.blast = data.power * p.mult("alan_psu")
			shot.stuns = 0.6 if is_master() else 0.0


func _strike(at: Vector2) -> void:
	# Artan süre bir sonraki vuruşa kalır, hız kare hızına bağlı olmaz.
	_wait += interval
	_swing = 1.0
	if absf(at.x - position.x) > 1.0:
		_facing = signf(at.x - position.x)


# Stajyer yerinde durmaz: menzilindeki düşmana koşar, işi bitince soketine döner.
func _run(delta: float, game: TdGame) -> void:
	var found := game.enemies_near(home, reach, true)
	var spot := home
	if not found.is_empty():
		spot = found[0].position + Vector2(signf(position.x - found[0].position.x + 0.01) * (found[0].data.radius + 7.0), 2)
	if position.distance_to(spot) > 2.0:
		_moving = true
		_facing = signf(spot.x - position.x + 0.01)
		position = position.move_toward(spot, RUN_SPEED * game.tempo() * delta)
	if found.is_empty() or _wait > 0.0 or position.distance_to(spot) > 7.0:
		_wait = maxf(_wait, 0.0)
		return
	_strike(found[0].position)
	for foe in game.enemies_near(found[0].position, data.power * game.progress.mult("alan_stajyer"), true):
		if is_master():
			foe.stun(0.45)
		game.hit(foe, damage, data.id)


# Aynı hedefe baktıkça ısınır.
func _beam(delta: float, game: TdGame) -> void:
	var wanted := 2 if is_master() else 1
	if _drop_lost() or _focus.is_empty():
		_heat = 0.0
	if _focus.size() < wanted:
		for foe in game.enemies_near(home, reach):
			if foe not in _focus:
				_focus.append(foe)
				if _focus.size() >= wanted:
					break
	if _focus.is_empty():
		_wait = 0.0
		return
	_heat = minf(1.0, _heat + delta / 3.0)
	_facing = signf(_focus[0].position.x - position.x + 0.01)
	_swing = 1.0
	if _wait > 0.0:
		return
	_wait += interval
	var ramp := 1.0 + (data.power - 1.0) * game.progress.mult("rampa") * _heat
	for foe in _focus:
		game.hit(foe, damage * data.interval * ramp, data.id)


# Ölen düşman kare sonunda bellekten silinir. Silinmiş nesne tipli bir değişkene ya da lambda parametresine
# verilemez (oyun hata verip durur), bu yüzden önce sırasıyla ayıklanır.
func _drop_lost() -> bool:
	var before := _focus.size()
	for i in range(before - 1, -1, -1):
		if not is_instance_valid(_focus[i]) or not _focus[i].alive or _focus[i].position.distance_to(home) > reach + _focus[i].data.radius:
			_focus.remove_at(i)
	return _focus.size() < before


func rest() -> void:
	position = home
	_wait = 0.2
	_moving = false
	_focus.clear()


# ---------------------------------------------------------------- çizim

func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	_drop_lost()
	if asleep <= 0.0:
		var lens := Vector2(0, LIFT - 2.0)
		for foe in _focus:
			var hot := Color("7dff6a").lerp(Color("ff5a3c"), _heat)
			var to := foe.position - position
			draw_line(lens, to, Color(hot, 0.4), 4.0 + 4.0 * _heat)
			draw_line(lens, to, hot.lightened(0.6), 1.5 + _heat)
			draw_circle(to, 4.0 + 3.0 * _heat + sin(_clock * 40.0), Color(hot, 0.7))
	var old: String = SKINNED.get(data.sheet, "")
	if not old.is_empty() and SkinCatalog.worn(old) != null:
		_draw_skinned(old)
	else:
		_draw_body()
	draw_set_transform(Vector2.ZERO)
	for i in level:
		var at := Vector2((i - (level - 1) * 0.5) * 8.0, 21)
		draw_rect(Rect2(at - Vector2(3, 3), Vector2(6, 6)), RetroUI.INK_BLACK)
		draw_rect(Rect2(at - Vector2(2, 2), Vector2(4, 4)), RetroUI.ACCENT_AMBER)
	if tea > 0.0:
		for i in 2:
			var y := fposmod(_clock * 12.0 + i * 7.0, 14.0)
			draw_circle(Vector2(16 + 2.0 * sin(_clock * 3.0 + i * 2.0), -14 - y), 1.6, Color(1, 1, 1, 0.7 * (1.0 - y / 14.0)))
	if asleep > 0.0:
		if tangled:
			_draw_noodles()
		var bob := 2.0 * sin(_clock * 5.0)
		draw_circle(Vector2(0, -44 + bob), 8, RetroUI.INK_BLACK)
		draw_circle(Vector2(0, -44 + bob), 7, RetroUI.ACCENT_AMBER)
		draw_string(RetroUI.TITLE_FONT, Vector2(-8, -39 + bob), "!", HORIZONTAL_ALIGNMENT_CENTER, 16, 12, RetroUI.INK_BLACK)


func _draw_body() -> void:
	var runs := data.attack == Attack.SMASH
	var down := asleep > 0.0
	var frame := 3 if down else (2 if _swing > 0.4 else int(_clock * 2.4) % 2)
	if runs:
		frame = 6 if down else (5 if _swing > 0.4 else (int(_clock * 10.0) % 4 if _moving else 4))
		CastArt.shadow(self, 9, 26)
	var hop := absf(sin(_clock * 14.0)) * 3.0 if _moving else 0.0
	# Yalnızca koşan stajyer yüzünü hedefe döner; ötekilerin üstünde yazı ya da kaide vardır.
	var flip := _facing if runs else 1.0
	# Kaidesinden esner: ayağı yerinde kalır, tepesi zıplar.
	var squash := Vector2(1.0 + 0.08 * _swing, 1.0 - 0.08 * _swing)
	draw_set_transform(Vector2(0, LIFT * squash.y + 3.0 - hop), -0.12 * _swing * flip if runs else 0.0, Vector2(flip, 1) * squash)
	CastArt.stamp(self, data.sheet, frame, level - 1, CastArt.PX * 0.9, Color(0.78, 0.78, 0.86) if down else Color.WHITE)
	if data.sheet in SKINNED:
		CastArt.accessorize(self, "acc_bot", data.sheet, frame, CastArt.PX * 0.9)


# World 1 kılığı: eski sayfanın kare düzeni.
func _draw_skinned(sheet: String) -> void:
	CastArt.shadow(self, 13, 27)
	var frame := int(_clock * 1.6) % 2
	match sheet:
		"guard":
			frame = 5 if _swing > 0.35 else frame
		"intern":
			frame = 5 if _swing > 0.4 else (int(_clock * 10.0) % 4 if _moving else 0)
		"reply_bot":
			frame = 2 if _swing > 0.4 else int(_clock * 4.0) % 2
	draw_set_transform(Vector2(0, -8.0 - (absf(sin(_clock * 14.0)) * 3.0 if _moving else 0.0)), 0.0 if sheet == "reply_bot" else -0.12 * _swing * _facing, Vector2(_facing, 1) * Vector2(1.0 + 0.1 * _swing, 1.0 - 0.08 * _swing))
	CastArt.stamp(self, sheet, frame, level - 1 if sheet == "intern" else 0, CastArt.PX * 0.95, Color(0.75, 0.75, 0.82) if asleep > 0.0 else Color.WHITE)
	CastArt.accessorize(self, "acc_bot", sheet, frame)


# Makarna Yiyen Adam'ın işi: kulenin üstüne dolanan spagetti.
func _draw_noodles() -> void:
	for i in 6:
		var line := PackedVector2Array()
		for j in 13:
			var a := j / 12.0 * PI
			line.append(Vector2(cos(a) * (19.0 - i % 2 * 4), -26 + i * 7 + sin(a) * 7.0 + 1.6 * sin(_clock * 5.0 + j + i * 2.0)))
		draw_polyline(line, Color("8a4a1c"), 4.0)
		draw_polyline(line, Color("f7d878") if i % 2 == 0 else Color("e8b850"), 2.4)
	for spot: Vector2 in [Vector2(-10, -20), Vector2(9, 0)]:
		draw_circle(spot, 4.6, Color("5a1c1c"))
		draw_circle(spot, 3.6, Color("c4402c"))
