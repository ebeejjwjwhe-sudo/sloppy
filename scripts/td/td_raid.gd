class_name TdRaid
extends RefCounted
## Önizleme ve gerçek baskın aynı planı okur. Yönler ilk gelen kanada göredir.
## Dizinin sonuna gelinince başa sarılır.

const FORMATIONS := [
	{"title": "KONVOY", "sides": [1, 1, 1, 1, -1, -1, -1, -1]},
	{"title": "KISKAÇ", "sides": [1, -1, 1, 1, -1, 1, -1, -1]},
	{"title": "YAN BASKIN", "sides": [1, 1, 1, -1, 1, 1, 1, -1, -1, -1]},
	{"title": "PUSU", "sides": [1, -1, -1, -1, -1, 1, 1, 1, 1, -1]},
	{"title": "HÜCUM", "sides": [1, 1, 1, 1, 1, -1, -1, 1, -1]},
]

# Hurdalıkta ilk iki dalga. [başlangıç saniyesi, kanat, diyarın dalga biçimi].
# İlk grup İADE için yan yana gelir. Karşı kanattaki hızlılar sonradan yetişir.
# Birinci dalga toplam 92-96 can, ikinci 138-146 can (diyar çarpanından önce).
const OPENINGS := [
	[
		{"title": "YAN BASKIN", "packs": [[0.0, 1, "parmak*4@.48"], [3.1, -1, "parmak*1@1.7 kopekbaligi*1@.8"]]},
		{"title": "KISKAÇ", "packs": [[0.0, 1, "parmak*3@.5"], [1.8, -1, "token*3@.32"], [3.1, 1, "parmak*3@.6"], [5.1, -1, "kopekbaligi*2@.76"]]},
	],
	[
		{"title": "SÜRÜ", "packs": [[0.0, 1, "parmak*4@.54"], [3.4, -1, "parmak*1@.86 token*2@.46"]]},
		{"title": "PUSU", "packs": [[0.0, 1, "parmak*2@.68"], [1.6, -1, "parmak*5@.48"], [4.9, 1, "kopekbaligi*2@.72"]]},
	],
	[
		{"title": "ÇİFTE BASKIN", "packs": [[0.0, 1, "parmak*3@.5"], [2.2, -1, "parmak*2@.7"], [4.9, 1, "parmak*1@.6"]]},
		{"title": "KONVOY", "packs": [[0.0, 1, "parmak*4@.48"], [2.1, -1, "parmak*4@.55"], [4.9, 1, "token*3@.38"]]},
	],
]


static func _formation(game: TdGame, at: int) -> Dictionary:
	if at < 0 or at >= TdGame.WAVES - 1 or game.run.get("overtime", false):
		return {}
	var runs := game.progress.runs
	if game.data.id == "hurdalik" and at < 2:
		return OPENINGS[runs % OPENINGS.size()][at]
	return FORMATIONS[(3 * at + runs + game.index) % FORMATIONS.size()]


static func title(game: TdGame, at: int) -> String:
	return _formation(game, at).get("title", "")


static func plan(game: TdGame, at: int) -> Array[Dictionary]:
	var queue: Array[Dictionary] = []
	if at < 0:
		return queue
	var formation := _formation(game, at)
	var lead := -1 if (game.progress.runs + game.index + at) % 2 == 0 else 1
	if formation.has("packs"):
		var last := 0.0
		for pack: Array in formation.packs:
			var start: float = pack[0]
			if not queue.is_empty():
				queue[-1].wait = start - last
			var first := queue.size()
			_append(game, queue, pack[2], lead * int(pack[1]))
			last = start
			for i in range(first, queue.size() - 1):
				last += queue[i].wait
		return queue

	_append(game, queue, game.wave_text(at), 0)
	if formation.is_empty():
		return queue
	var sides: Array = formation.sides
	for i in queue.size():
		queue[i].side = lead * int(sides[i % sides.size()])
	# Arka arkaya gelenleri biraz yaklaştır. Kazanılan zamanı karşı kanada
	# geçmeden önce kullan. Son grubun sonrasında beklenmediği için ekleme.
	var pause := 0.0
	for i in queue.size() - 1:
		if queue[i].side != queue[i + 1].side:
			queue[i].wait += pause
			pause = 0.0
		elif queue[i].wait > 0.52:
			var cut := minf(0.22, queue[i].wait - 0.52)
			queue[i].wait -= cut
			pause += cut
	return queue


static func _append(game: TdGame, queue: Array[Dictionary], text: String, side: int) -> void:
	for group in text.split(" ", false):
		var kind := TdProgress.enemy(group.get_slice("*", 0))
		var delay := float(group.get_slice("@", 1))
		for i in game._count_of(group):
			var flank := side if side != 0 else (-1 if queue.size() % 2 == 0 else 1)
			queue.append({"data": kind, "wait": delay, "side": flank})
