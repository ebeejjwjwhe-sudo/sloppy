class_name W3Tuval
extends W3Room
## Boş Tuval: taslaklar kendi kendini çizer, biten iki kat eder. Silgi canavarı onları bitmeden siler ve yediğiyle değerlenir.
## Karar hep aynıdır: taslağı erken mi keseceksin, silgiyi mi durduracaksın, yoksa semirsin diye bırakacak mısın?
## Tezgâhlar: 0 boya kovası, 1 lastik çerçeve (savrulan duvardan seker), 2 palet (gelir; dolunca biten taslak Galeri'ye de öder).

const LEDGES := [[205.0, 62.0, 62.0], [305.0, 72.0, 122.0], [402.0, 64.0, 70.0], [446.0, 56.0, 158.0]]
const HOOKS := [[252.0, 150.0], [372.0, 170.0], [160.0, 128.0]]

var _erasers_left := 5.0
## Kovalar: {bucket, wait}
var _buckets: Array[Dictionary] = []


func _furnish() -> void:
	for spot: Array in HOOKS:
		_buckets.append({"at": Vector2(data.inward(spot[0]), data.floor_y() - spot[1]), "bucket": null, "wait": 0.5})


func ledges() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for shelf: Array in LEDGES:
		result.append(Rect2(data.inward(shelf[0]) - shelf[1] * 0.5, data.floor_y() - shelf[2], shelf[1], 6.0))
	return result


func _spawn(delta: float) -> void:
	if _spawn_left <= 0.0 and count(["taslak"]) < 6:
		_spawn_left = randf_range(1.0, 1.7)
		var item := add_prey("taslak", Vector2(rand_x(190.0), data.floor_y()))
		game.fx.dust(item.position, 0.0, 4)
	_erasers_left -= delta
	if _erasers_left <= 0.0 and count(["silgi"]) < 1 + int(count(["taslak"]) >= 5):
		_erasers_left = randf_range(5.0, 8.0)
		add_prey("silgi", Vector2(data.inward(data.area.size.x - 40.0), data.floor_y()))
	for i in mini(_buckets.size(), game.progress.board_level("tuval", 0)):
		var hook := _buckets[i]
		if hook.bucket != null and is_instance_valid(hook.bucket) and not hook.bucket.gone:
			continue
		hook.bucket = null
		hook.wait -= delta
		if hook.wait <= 0.0:
			hook.wait = 7.0
			hook.bucket = add_prey("kova", hook.at)


## Biten taslak, palet dolunca Galeri'nin parasını da getirir.
func share(item: W3Prey) -> void:
	if game.progress.board_level("tuval", 2) < int(data.board_row(2)[4]):
		return
	game.earn(index - 1, item.own_value() * 0.5)
