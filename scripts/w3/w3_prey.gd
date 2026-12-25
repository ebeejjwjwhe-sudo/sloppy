class_name W3Prey
extends Node2D
## Bir avın ortak yanı: can, darbe, savrulma, şişme, bulaşma, ölüm. Davranış alt sınıflardadır (_think).
## position: yerde yürüyende ayaklar, uçanda gövdenin ortası.

## Ad -> sayfa, boy (mantık pikseli), can, değer, ağırlık, dökülen baytların rengi.
const LOOKS: Dictionary[String, Dictionary] = {
	"koyun": {"sheet": "koyun", "size": Vector2(28, 28), "hp": 1.0, "worth": 1.0, "weight": 1.0, "spill": Color("f2eefc")},
	"pembe": {"sheet": "koyun_pembe", "size": Vector2(28, 28), "hp": 1.6, "worth": 2.0, "weight": 1.0, "spill": Color("ffc4dc")},
	"altin": {"sheet": "koyun_altin", "size": Vector2(28, 28), "hp": 2.4, "worth": 14.0, "weight": 1.3, "spill": Color("ffd84a")},
	"inek": {"sheet": "inek", "size": Vector2(50, 40), "hp": 7.0, "worth": 7.0, "weight": 5.0, "spill": Color("f7c93e"), "swell": 0.7},
	"tebrik": {"sheet": "tebrik", "size": Vector2(58, 46), "hp": 1.0, "worth": 1.0, "weight": 3.0, "spill": Color("f0a51e"), "fly": true},
	"yalniz": {"sheet": "yalniz", "size": Vector2(58, 46), "hp": 1.7, "worth": 1.9, "weight": 3.0, "spill": Color("e0528e"), "fly": true},
	"virus": {"sheet": "virus", "size": Vector2(58, 46), "hp": 1.3, "worth": 2.4, "weight": 2.0, "spill": Color("d8362e"), "fly": true},
	"mp3": {"sheet": "mp3", "size": Vector2(38, 22), "hp": 1.0, "worth": 1.0, "weight": 1.0, "spill": Color("ef8432"), "fly": true},
	"film": {"sheet": "film", "size": Vector2(54, 30), "hp": 3.6, "worth": 4.4, "weight": 2.4, "spill": Color("7a8cc8"), "fly": true},
	"korsan": {"sheet": "korsan", "size": Vector2(44, 28), "hp": 1.6, "worth": 3.0, "weight": 1.2, "spill": Color("8a5ad0"), "fly": true},
	"yarasa": {"sheet": "yarasa", "size": Vector2(34, 30), "hp": 1.0, "worth": 1.0, "weight": 1.4, "spill": Color("e8b83e"), "fly": true},
	"cikti": {"sheet": "cikti", "size": Vector2(16, 20), "hp": 0.22, "worth": 0.42, "weight": 0.6, "spill": Color("f4ecdc")},
	"portre": {"sheet": "portre", "size": Vector2(38, 42), "hp": 1.0, "worth": 1.0, "weight": 3.0, "spill": Color("ffc45a"), "fly": true},
	"alti_parmak": {"sheet": "alti_parmak", "size": Vector2(42, 37), "hp": 1.3, "worth": 1.4, "weight": 1.2, "spill": Color("f2a07c")},
	"altin_kedi": {"sheet": "altin_kedi", "size": Vector2(52, 41), "hp": 2.4, "worth": 14.0, "weight": 1.4, "spill": Color("ffd84a")},
	"taslak": {"sheet": "taslak", "size": Vector2(34, 48), "hp": 1.0, "worth": 1.0, "weight": 1.0, "spill": Color("f4ecdc")},
	"silgi": {"sheet": "silgi", "size": Vector2(48, 37), "hp": 3.2, "worth": 2.4, "weight": 2.6, "spill": Color("ff9ab8"), "swell": 0.6},
	"kova": {"sheet": "boya_damla", "size": Vector2(28, 28), "hp": 0.3, "worth": 0.4, "weight": 2.0, "spill": Color("6fb8ff"), "fly": true},
	"paket": {"sheet": "paket", "size": Vector2(28, 35), "hp": 1.0, "worth": 1.0, "weight": 1.6, "spill": Color("8fd0ff")},
	"beta_paket": {"sheet": "beta_paket", "size": Vector2(28, 35), "hp": 1.3, "worth": 3.0, "weight": 1.3, "spill": Color("d09cff")},
	"antivirus": {"sheet": "antivirus", "size": Vector2(32, 35), "hp": 1.4, "worth": 1.5, "weight": 1.8, "spill": Color("8ff0b0")},
	"hizlandirici": {"sheet": "hizlandirici", "size": Vector2(32, 35), "hp": 1.2, "worth": 1.5, "weight": 1.4, "spill": Color("ffc07a")},
	"cubuk": {"sheet": "cubuk", "size": Vector2(38, 18), "hp": 1.0, "worth": 0.0, "weight": 1.0, "spill": Color("c4cbe4")},
}
const GRAVITY := 900.0
const FLASH := 0.09

var game: W3Game
var room: W3Room
var kind := ""
var look: Dictionary
var hp := 1.0
var max_hp := 1.0
var worth := 1.0
## BÜYÜME: 0 = doğal boy, 1 = iki katına yakın.
var grow := 0.0
## BULAŞMA: işaretin kalan süresi.
var mark := 0.0
## Kuralların değer primleri (ad -> pay). W3Rules.basket toplar.
var perks: Dictionary[String, float] = {}
## KAVGA: galibiyet, yutulmuş ganimet, dinlenme ve şu anki rakip.
var wins := 0
var loot := 0.0
var rest := 0.0
var _rival: W3Prey
var _beat := 0.0
var _bout := 0.0
var ghost := false
var gone := false
var vel := Vector2.ZERO
var face := 1
var age := 0.0
var body: Sprite2D
var _flash := 0.0
var _squash := 0.0
var _touch := 0.0
var _rot_seen := 0.0


func setup(to_game: W3Game, to_room: W3Room, what: String, at: Vector2) -> void:
	game = to_game
	room = to_room
	kind = what
	look = LOOKS[what]
	position = at
	max_hp = room.base_hp() * look.hp
	hp = max_hp
	worth = look.worth
	age = randf() * 3.0
	body = W3Art.sprite(look.sheet)
	add_child(body)
	_born()


func _born() -> void:
	pass


## Alt sınıf hareketi burada yapar.
func _think(_delta: float) -> void:
	pass


func _on_hurt(_amount: float, _way: Vector2) -> void:
	pass


func flies() -> bool:
	return look.get("fly", false)


func bulk() -> float:
	return (1.0 + 0.85 * grow) * brawn()


## Kazandıkça irileşir.
func brawn() -> float:
	return 1.0 + 0.1 * mini(wins, W3Dovus.MOST_WINS)


func extent() -> Vector2:
	return look.size * bulk()


func center() -> Vector2:
	return position if flies() else position - Vector2(0, extent().y * 0.5)


func box() -> Rect2:
	var size := extent()
	return Rect2(center() - size * 0.5, size)


## Zayıf nokta (yoksa boş).
func weak_spot() -> Rect2:
	return Rect2()


func weak_bonus() -> float:
	return 3.0


func can_grow() -> bool:
	return not ghost


func set_grow(to: float) -> void:
	var before := 1.0 + 0.7 * grow
	grow = to
	var after := 1.0 + 0.7 * grow
	max_hp *= after / before
	hp *= after / before


## Odanın kendi oyunundan gelen çarpan (olgunluk, doluluk, sarkma, zincir...).
func deed() -> float:
	return 1.0


## Primsiz kendi değeri.
func core() -> float:
	return worth * deed()


## Primsiz toplam: kendi değeri + yutulmuş ganimet.
func raw() -> float:
	return core() + loot


## Ödül: (tür x davranış + ganimet) x prim sepeti.
func value() -> float:
	return raw() * game.rules.basket(self)


## Yutulmuş ganimet dışındaki ödül: ölmeden sızan paylar bundan hesaplanır.
func own_value() -> float:
	return core() * game.rules.basket(self)


func tick(delta: float) -> void:
	age += delta
	_flash = maxf(0.0, _flash - delta)
	_squash = maxf(0.0, _squash - delta * 5.0)
	_touch = maxf(0.0, _touch - delta)
	if foe() != null and not brawls_alone():
		_scuffle(delta)
	else:
		_think(delta)
	if gone:
		return
	if game.quiet:
		return
	var size := W3Art.PX * bulk() * (1.0 + (0.03 * sin(age * 9.0) if grow > 0.6 else 0.0))
	body.scale = Vector2(size * face * (1.0 + 0.28 * _squash), size * (1.0 - 0.24 * _squash))
	if not flies():
		body.position.y = -look.size.y * 0.5 * bulk() * (1.0 - 0.24 * _squash)
	var tone := Color.WHITE
	if mark > 0.0:
		tone = Color(0.86, 0.62, 1.12).lerp(Color.WHITE, 0.3 + 0.3 * sin(age * 12.0))
	elif grow > 0.5:
		tone = Color.WHITE.lerp(Color(1.25, 0.8, 0.74), (grow - 0.5) * 0.8)
	body.modulate = Color(6, 6, 6) if _flash > 0.0 else tone
	queue_redraw()


func _draw() -> void:
	W3Kavga.draw_on(self)
	if (hp < max_hp or foe() != null) and hp > 0.0:
		var wide := clampf(extent().x * 0.7, 18.0, 46.0)
		var spot := Vector2(-wide * 0.5, (-extent().y * 0.5 if flies() else -extent().y) - 7.0)
		draw_rect(Rect2(spot - Vector2.ONE, Vector2(wide + 2, 4)), RetroUI.INK_BLACK)
		draw_rect(Rect2(spot, Vector2(wide * hp / max_hp, 2)), RetroUI.ACCENT_GREEN if mark <= 0.0 else W3Rules.tint("bulasma"))


# ---------------------------------------------------------------- darbe

## way: savrulma yönü (birim), power: savrulma gücü.
func hurt(amount: float, way: Vector2, power := 1.0) -> void:
	if gone:
		return
	hp -= amount
	_flash = FLASH
	_squash = 1.0
	vel += way * 150.0 * power / (look.weight * bulk())
	_on_hurt(amount, way)
	# Görev Yöneticisi: canı eşiğin altına inenin görevi sonlanır.
	if hp > 0.0 and hp <= max_hp * game.progress.total("infaz"):
		hp = 0.0
		if room.has_player():
			game.fx.word(center() - Vector2(0, 20), "SONLANDIRILDI", RetroUI.PENCIL, 8, 0.5)
	room.fire("hurt", self, amount)
	if hp <= 0.0:
		die(way)


## Çürüme: savurmaz, vurulmuş saymaz.
func rot(amount: float) -> void:
	if gone:
		return
	hp -= amount
	_rot_seen += amount
	if _rot_seen > max_hp * 0.2 and not game.quiet:
		game.fx.word(center() - Vector2(0, extent().y * 0.4), str(maxi(1, roundi(_rot_seen))), W3Rules.tint("bulasma"), 8, 0.5)
		_rot_seen = 0.0
	if hp <= 0.0:
		die(Vector2.UP)


func die(way: Vector2) -> void:
	if gone:
		return
	gone = true
	room.caught(self, way)


# ---------------------------------------------------------------- kavga (kuralı W3Kavga'dadır)

## Şu an kapıştığı rakip (yoksa null).
func foe() -> W3Prey:
	if _rival != null and (not is_instance_valid(_rival) or _rival.gone):
		_rival = null
	return _rival


## Şu an kavga edebilir mi? (uyuyan, olgunlaşmamış, sırası gelmiş av edemez)
func can_fight() -> bool:
	return true


## Kavgasını kendi _think'inde yürüten av (arenanın dövüşçüsü).
func brawls_alone() -> bool:
	return false


## Kaybedenin ganimetinden yuttuğu pay.
func appetite() -> float:
	return W3Kavga.SHARE


## Kavgayı kazandı; kaybeden birazdan gidecek.
func _won(_loser: W3Prey) -> void:
	pass


## KAVGA söküldü: bu kuraldan kalan her şey silinir.
func calm() -> void:
	wins = 0
	loot = 0.0
	rest = 0.0


func meet(other: W3Prey, beat: float) -> void:
	_rival = other
	_beat = beat
	_bout = 0.0


func let_go() -> void:
	if _rival != null:
		_rival = null
		rest = W3Kavga.REST
		body.rotation = 0.0


func _scuffle(delta: float) -> void:
	_bout += delta
	face = 1 if _rival.center().x > center().x else -1
	_wrestle(delta)
	if gone or foe() == null:
		return
	var info := W3Kavga.ring(room)
	if not can_fight() or center().distance_to(_rival.center()) > W3Kavga.sight(info) * 2.2:
		W3Kavga.part(self)
		return
	# Uzaktan sözleşenler önce birbirine koşar.
	if info.has("seek") and absf(center().x - _rival.center().x) > maxf(W3Kavga.REACH, (extent().x + _rival.extent().x) * 0.5):
		return
	if not game.quiet:
		body.rotation = 0.12 * sin(age * 26.0)
		if fmod(age, 0.07) < delta:
			game.fx.dust((center() + _rival.center()) * 0.5 + Vector2(0, randf_range(-8, 12)), 0.0, 2)
	if info.has("time") and _bout >= info.time:
		if hp / max_hp >= _rival.hp / _rival.max_hp:
			W3Kavga.settle(self, _rival)
		else:
			W3Kavga.settle(_rival, self)
		return
	_beat -= delta
	if _beat > 0.0:
		return
	_beat = W3Kavga.BEAT
	W3Kavga.blow(self, _rival, randf_range(W3Kavga.BITE_LOW, W3Kavga.BITE_HIGH))
	if _rival.hp <= 0.0:
		W3Kavga.settle(self, _rival)


## Rakibiyle burun buruna durulacak yer.
func _clinch() -> Vector2:
	var side := -1.0 if center().x < _rival.center().x or (center().x == _rival.center().x and get_instance_id() < _rival.get_instance_id()) else 1.0
	return (center() + _rival.center()) * 0.5 + Vector2(side * (extent().x + _rival.extent().x) * 0.2, 0.0)


# Rakibin dibine sokulur. Uçan av havada asılı kalır.
func _wrestle(delta: float) -> void:
	if flies():
		vel = vel.lerp(Vector2.ZERO, minf(1.0, delta * 6.0))
		position = position.lerp(_clinch(), minf(1.0, delta * 8.0)) + vel * delta
		return
	vel.x = move_toward(vel.x, clampf((_clinch().x - position.x) * 8.0, -80.0, 80.0), 500.0 * delta)
	_walk(delta)


# ---------------------------------------------------------------- ortak hareket

## Yerçekimi ve odanın tabanı.
func _walk(delta: float) -> void:
	vel.y += GRAVITY * delta
	position += vel * delta
	var ground := room.data.floor_y()
	if position.y >= ground:
		position.y = ground
		vel.y = 0.0
	var half := extent().x * 0.5
	var span := room.span()
	if position.x < span.x + half or position.x > span.y - half:
		position.x = clampf(position.x, span.x + half, span.y - half)
		_at_wall()


func _at_wall() -> void:
	vel.x = 0.0


func on_floor() -> bool:
	return position.y >= room.data.floor_y() - 0.5


## Oyuncuya çarparsa iter.
func _bump(power := 1.0) -> bool:
	if _touch > 0.0 or ghost or not room.has_player():
		return false
	if not box().grow(-3.0).intersects(game.player.box()):
		return false
	_touch = 0.9
	game.shove(center(), power)
	return true


func player_gap() -> Vector2:
	return game.player.center() - center() if room.has_player() else Vector2(INF, INF)