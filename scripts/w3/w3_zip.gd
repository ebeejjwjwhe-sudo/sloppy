class_name W3Zip
extends W3Room
## Zip Mağarası: karanlık. Yarasalar tavanda uyur; uykuda kes, dökülen dosyaları kovala.

const PERCH := [176.0, 236.0, 296.0, 356.0, 416.0, 466.0, 206.0, 326.0]
const ROCKS := [[212.0, 52.0, 52.0], [300.0, 100.0, 60.0], [392.0, 56.0, 50.0], [456.0, 104.0, 48.0]]

## Bu kadar süre kimse uyanmazsa en yakın yarasa kendiliğinden uyanır; yerden tavana yetişilmez.
const CALM := 4.0

var _bats: Array = []
var _calm := 0.0


func _furnish() -> void:
	_bats.resize(PERCH.size())


func ledges() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for rock: Array in ROCKS:
		result.append(Rect2(data.inward(rock[0]) - rock[2] * 0.5, data.floor_y() - rock[1], rock[2], 6.0))
	return result


func _stir(delta: float) -> void:
	var near: W3Yarasa = null
	# KAVGA iki uyanık zip ister.
	var wanted := 2 if has_rule("kavga") else 1
	for item in prey:
		var bat := item as W3Yarasa
		if bat == null or bat.gone or bat.ghost:
			continue
		if bat.mood != W3Yarasa.Mood.SLEEP:
			wanted -= 1
			if wanted <= 0:
				_calm = 0.0
				return
			continue
		if near == null or bat.player_gap().length() < near.player_gap().length():
			near = bat
	_calm += delta
	if near != null and _calm > CALM:
		_calm = 0.0
		near._enter(W3Yarasa.Mood.STIR, 0.7)
		if has_rule("kavga"):
			_rouse_near(near)


## KAVGA: uyananın en yakın komşusu da uyanır, dövüşecek biri olsun.
func _rouse_near(first: W3Yarasa) -> void:
	var best: W3Yarasa = null
	for item in prey:
		var bat := item as W3Yarasa
		if bat == null or bat == first or bat.gone or bat.ghost or bat.mood != W3Yarasa.Mood.SLEEP:
			continue
		if best == null or bat.home.distance_to(first.home) < best.home.distance_to(first.home):
			best = bat
	if best != null:
		best._enter(W3Yarasa.Mood.STIR, 0.7)


func _spawn(delta: float) -> void:
	if has_player():
		_stir(delta)
	if _spawn_left > 0.0:
		return
	_spawn_left = 1.0
	var most := 5 + mini(3, game.progress.board_level("zip", 1))
	if count(["yarasa"]) >= most:
		return
	var free := []
	for i in PERCH.size():
		if not is_instance_valid(_bats[i]) or _bats[i].gone:
			free.append(i)
	if free.is_empty():
		return
	var at: int = free.pick_random()
	_bats[at] = add_prey("yarasa", Vector2(data.inward(PERCH[at]), data.area.position.y + 42.0))