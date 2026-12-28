extends RefCounted

const WAVES := [3, 4, 4, 5]
const NAMES := ["SAÇAK", "DÜĞÜM", "YIRTIK", "SON İPLİK"]
const GIFTS := ["ÇİFT DİKİŞ", "KEÇE", "MAKARA"]
const DESCS := ["İki düşüşte +1 kare", "İsabet ve sökük −1 hasar", "Her tur iki adım da çek"]
var tiles: Array[bool] = []
var marks: Array[int] = []
var frayed := -1
var hero := 10
var room := 0
var wave := 0
var state := "play"
var perks: Array[int] = []
var score := 0
var last := ""

func _init() -> void:
	for y in 4:
		var hole := randi_range(0, 6)
		if y == 1:
			hole = 2
		for x in 7:
			tiles.append(x != hole)
	plan()

func offset(i: int, row: int, dx: int) -> int:
	return i if i / 7 != row else row * 7 + posmod(i + dx, 7)

func plan() -> void:
	marks.clear()
	var dx: int = [-1, 1].pick_random()
	var candidates: Array[int] = []
	for i in 28:
		if not tiles[i] and tiles[offset(i, i / 7, dx)]:
			candidates.append(offset(i, i / 7, dx))
	if wave == 0 and room == 0:
		marks.append(hero)
	elif not candidates.is_empty():
		marks.append(candidates.pick_random())
	if wave % 2 == 1 and not marks.has(hero):
		marks.append(hero)
	var options: Array[int] = []
	for i in 28:
		if tiles[i] and not marks.has(i):
			options.append(i)
	options.shuffle()
	while marks.size() < (2 if room < 2 else 3) and not options.is_empty():
		marks.append(options.pop_back())

func preview(row: int, dx: int) -> Vector3i:
	var falls := 0
	var hit := 0
	for m in marks:
		if not tiles[offset(m, row, -dx)]:
			falls += 1
		elif m == offset(hero, row, dx):
			hit = 1
	var loss := marks.size() - falls + hit * (1 if perks.has(1) else 2)
	if row == frayed:
		loss += 1 if perks.has(1) else 2
	var gain := int(falls >= 2 and perks.has(0))
	return Vector3i(falls, maxi(loss - gain, tiles.count(true) - 24), hit)

func mend(count: int) -> void:
	for n in count:
		var holes: Array[int] = []
		for i in 28:
			if not tiles[i] and tiles.count(true) < 24:
				holes.append(i)
		if holes.is_empty():
			return
		tiles[holes.pick_random()] = true

func pull(row: int, dx: int) -> void:
	if state != "play" or row < 0 or row > 3 or absi(dx) < 1 or absi(dx) > (2 if perks.has(2) else 1):
		return
	var p := preview(row, dx)
	frayed = row if room >= 2 else -1
	var before := tiles.count(true)
	var old := tiles.duplicate()
	for i in 28:
		tiles[offset(i, row, dx)] = old[i]
	hero = offset(hero, row, dx)
	for m in marks:
		if m != hero:
			tiles[m] = false
	# Darbe kahramanın altı yerine en uzak iplikten söker.
	var remain := before - p.y
	while tiles.count(true) > maxi(1, remain):
		var far := -1
		var best := 0
		for i in 28:
			var dist := absi(hero / 7 - i / 7) + absi(hero % 7 - i % 7)
			if tiles[i] and dist > best:
				best = dist
				far = i
		tiles[far] = false
	if remain <= 0:
		tiles[hero] = false
	else:
		mend(remain - tiles.count(true))
	score += p.x
	last = "%d düştü    •    %+d kare" % [p.x, tiles.count(true) - before]
	wave += 1
	if remain <= 0:
		state = "lost"
	elif wave == WAVES[room]:
		state = "won" if room == 3 else "pick"
	else:
		plan()

func choose(which: int) -> void:
	if state != "pick" or which < 0 or which > 1:
		return
	if which == 0:
		mend(4)
	else:
		perks.append(room)
	frayed = -1
	room += 1
	wave = 0
	state = "play"
	plan()

