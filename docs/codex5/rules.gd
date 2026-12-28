extends RefCounted

const WAVES := [3, 3, 4, 4, 5]
const NAMES := ["İLK İLMEK", "MEKİK", "MAKAS", "KÖRDÜĞÜM", "SÖKÜCÜ"]
const TITLES := ["YAMA", "ÇİLİNGİR", "KEÇE", "ÇİFT DİKİŞ", "ZIRH SÖKEN", "ZİNCİR", "İPEK", "SON İPLİK", "DÜĞME"]
const DESCS := [
	"Şimdi en çok 4 kareyi onar.",
	"Anahtarı alınca 2 kare onar.",
	"Sana gelen isabetin ek hasarını önle.",
	"Tek hamlede 2 düşür, 2 kare onar.",
	"Ağır ve patron darbeleri 1 az söker.",
	"Üst üste düşürdüğün her tur 1 kare onar.",
	"İlk dalgada hiç zemin kaybetme.",
	"6 veya az kareyle başlarsan 1 az kaybet.",
	"Anahtardan sonra her düşüşte 1 kare onar."
]
const POOLS := [[1,2],[3,4],[5,6],[7,8]]
const WEAVE := ["Kenarlar birbirine bağlı.", "Karşı sıra ters yönde kayar.", "Yatayda iki kare kayarsın.", "Karşı sütun ters yönde kayar.", "Sökücü'yü iki kez düşür."]
var daily := false
var puzzle := false
const LEVELS = preload("res://puzzles.gd").LEVELS
var level := 0
var goal: Array[bool] = []
var history: Array = []
var budget := 0

func setup_puzzle(index:int) -> void:
	puzzle = true
	level = index
	var data: Dictionary = LEVELS[level]
	seal = -1
	marks.clear()
	kinds.clear()
	budget = data.moves
	for i in 28:
		tiles[i] = data.start[i] == "#"
		goal.append(data.goal[i] == "#")
	last = "Altın çerçeveli kareleri sağdaki hedefle eşleştir."

func matches(axis:int=-1,line:int=-1,dir:int=0) -> int:
	var count := 0
	for i in 28:
		count += int(tiles[i] == goal[offset(i,axis,line,dir)])
	return count

func _weave(axis:int,line:int,dir:int) -> void:
	var old := tiles.duplicate()
	history.append(old)
	for i in 28:
		tiles[offset(i,axis,line,dir)] = old[i]
	turns += 1
	last = "%d kare kaldı. Kenardan çıkan parça karşıdan gelir." % (28-matches())
	if tiles == goal:
		state = "won"
	elif turns >= budget:
		state = "lost"
var rewinds := 0

func points() -> int:
	return maxi(0,room*500 + score*35 + tiles.count(true)*10 + (1000 if state == "won" else 0) - turns*5 - rewinds*50)
var tiles: Array[bool] = []
var marks: Array[int] = []
var kinds: Array[int] = []
var hero := 10
var seal := 11
var knots := 0
var room := 0
var wave := 0
var score := 0
var turns := 0
var streak := 0
var state := "play"
var perks: Array[int] = []
var offers: Array[int] = []
var last := "İkinci sırayı sağa çek. Anahtarı kap, kırmızıyı deliğe düşür."
var rng := RandomNumberGenerator.new()
var rewound := false
var previous := {}

func rewind() -> bool:
	if puzzle:
		if history.is_empty() or state == "won":
			return false
		tiles = history.pop_back()
		turns -= 1
		state = "play"
		last = "Hamle geri alındı. Altın çerçeveleri takip et."
		return true
	if rewound or previous.is_empty() or state not in ["play","lost"]:
		return false
	for field in previous:
		if field == "random_state":
			rng.state = previous[field]
		else:
			set(field,previous[field])
	previous.clear()
	rewound = true
	rewinds += 1
	last = "Son hamleyi geri sardın. Yeni odada bir hakkın daha var."
	return true

func _init(seed_value: int = -1) -> void:
	if seed_value < 0:
		rng.randomize()
	else:
		rng.seed = seed_value
	for i in 28:
		tiles.append(not i in [4,9,15,26])
	marks.assign([10,24])
	kinds.assign([0,0])

func setup_daily() -> void:
	daily = true
	tiles.fill(true)
	for y in 4:
		var slot := y*7 + rng.randi_range(0,6)
		tiles[slot if slot != hero else slot+1] = false
	_place_key()
	_plan()
	last = "Günün koşusu. Düşüş +35, kalan kare +10, hamle −5, geri sarma −50 puan."

func shift(axis:int,line:int,dir:int,which:int) -> int:
	if line == which:
		return dir * (2 if room == 2 and axis == 0 else 1)
	if room == 1 and axis == 0 and line + which == 3:
		return -dir
	if room == 3 and axis == 1 and line + which == 6:
		return -dir
	return 0

func offset(i: int, axis: int, line: int, dir: int) -> int:
	var row := i / 7
	var col := i % 7
	if axis == 0:
		return row * 7 + posmod(col + shift(axis,line,dir,row), 7)
	if axis == 1:
		return posmod(row + shift(axis,line,dir,col), 4) * 7 + col
	return i

func _valid(axis: int, line: int, dir: int) -> bool:
	return state == "play" and axis in [0,1] and line >= 0 and line < (4 if axis == 0 else 7) and absi(dir) == 1

func unknots(axis:int,line:int,dir:int) -> bool:
	return knots > 0 and _valid(axis,line,dir) and not tiles[offset(marks[0],axis,line,-dir)]

func _distance(a: int, b: int) -> int:
	var dx := absi(a % 7 - b % 7)
	if room == 2:
		dx = posmod(dx*4,7) # İki karelik adımların 7 sütundaki uzaklığı.
	var dy := absi(a / 7 - b / 7)
	return mini(dx,7-dx) + mini(dy,4-dy)

func _choice(options: Array[int]) -> int:
	return options[rng.randi_range(0, options.size()-1)]

func _place_key() -> void:
	var candidates: Array[int] = []
	for i in 28:
		if _distance(hero, i) == [1,2,2,3,3][room]:
			candidates.append(i)
	seal = _choice(candidates)

func _plan() -> void:
	marks.clear()
	kinds.clear()
	var targets: Array[int] = []
	var edges: Array[int] = []
	for i in 28:
		if not tiles[i]:
			continue
		targets.append(i)
		for d: int in [-1,1]:
			if not tiles[offset(i,0,i/7,d)] or not tiles[offset(i,1,i%7,d)]:
				edges.append(i)
				break
	var count := mini(targets.size(), 2 if room < 2 else 3)
	for j in count:
		var spot := _choice(targets)
		if j == 0 and not edges.is_empty():
			spot = _choice(edges)
		elif j == 1 and wave % 2 and targets.has(hero):
			spot = hero
		targets.erase(spot)
		marks.append(spot)
		var kind := 0
		if j == 0 and room == 4:
			kind = 2
		elif room >= 1 and j == 0 and (room >= 3 or wave % 2 == 1):
			kind = 1
		elif room >= 3 and j == 2 and wave % 2 == 1:
			kind = 1
		kinds.append(kind)

# Önizleme rastgele sayı tüketmez. Yalnızca hedeflere gelecek kareleri okur.
func preview(axis:int, line:int, dir:int) -> Vector3i:
	if not _valid(axis,line,dir):
		return Vector3i.ZERO
	var next := offset(hero,axis,line,dir)
	var key := int(next == seal)
	var falls := 0
	var loss := 0
	for j in marks.size():
		var m := marks[j]
		if not tiles[offset(m,axis,line,-dir)]:
			falls += 1
			continue
		loss += 1 + maxi(0,kinds[j] - int(4 in perks))
		if m == next and 2 not in perks:
			loss += 2
	var left := tiles.count(true)
	if wave == 0 and 6 in perks:
		loss = 0
	if left <= 6 and 7 in perks:
		loss = maxi(0,loss-1)
	if key and 1 in perks:
		loss -= 2
	if falls >= 2 and 3 in perks:
		loss -= 2
	if falls and streak and 5 in perks:
		loss -= 1
	if seal == -1 and 8 in perks:
		loss -= falls
	# Anahtarsız ek dalgalar sonsuza dek beklemeyi engeller.
	loss += maxi(0,wave - WAVES[room] + 1)
	return Vector3i(falls,clampi(loss,left-24,left),key)

func _resize_floor(goal: int) -> void:
	while tiles.count(true) > goal:
		var far := hero
		for i in 28:
			if tiles[i] and _distance(hero,i) > _distance(hero,far):
				far = i
		tiles[far] = false
	while tiles.count(true) < goal:
		var holes: Array[int] = []
		for i in 28:
			if not tiles[i]:
				holes.append(i)
		tiles[_choice(holes)] = true

func pull(axis:int, line:int, dir:int) -> void:
	if not _valid(axis,line,dir):
		return
	if puzzle:
		_weave(axis,line,dir)
		return
	if not rewound:
		previous = {"tiles":tiles.duplicate(),"marks":marks.duplicate(),"kinds":kinds.duplicate(),
			"hero":hero,"seal":seal,"wave":wave,"score":score,"turns":turns,"streak":streak,
			"state":state,"knots":knots,"random_state":rng.state}
	var p := preview(axis,line,dir)
	var freed := unknots(axis,line,dir)
	if freed:
		knots -= 1
	var goal := tiles.count(true) - p.y
	var old := tiles.duplicate()
	for i in 28:
		tiles[offset(i,axis,line,dir)] = old[i]
	hero = offset(hero,axis,line,dir)
	if p.z:
		seal = -1
	for m in marks:
		if m != hero and tiles.count(true) > goal:
			tiles[m] = false
	_resize_floor(goal)
	score += p.x
	streak = streak + 1 if p.x else 0
	wave += 1
	turns += 1
	last = ("Anahtar sende!   " if p.z else "") + "%d düşüş    •    %+d kare" % [p.x,-p.y]
	if freed:
		last += "    •    Düğüm çözüldü!"
	if goal == 0:
		state = "lost"
	elif wave >= WAVES[room] and seal == -1 and knots == 0:
		if room == 4:
			state = "won"
		else:
			state = "pick"
			offers.assign([0,POOLS[room][0],POOLS[room][1]])
	else:
		if wave >= WAVES[room]:
			last = ("Sökücü'yü düşür!" if knots else "Anahtara ulaş!") + " Ek dalga %d kare daha söker." % (wave - WAVES[room] + 1)
		_plan()

func choose(index:int) -> void:
	if state != "pick" or index < 0 or index >= offers.size():
		return
	var item := offers[index]
	if item == 0:
		_resize_floor(mini(24,tiles.count(true)+4))
	else:
		perks.append(item)
	offers.clear()
	previous.clear()
	rewound = false
	room += 1
	knots = 2 if room == 4 else 0
	wave = 0
	streak = 0
	state = "play"
	_place_key()
	_plan()
	last = WEAVE[room] + " " + ["", "Turuncu yaratık 2 kare söker.", "Dikeyde tek kare ilerlersin.", "Ortadaki sütun tek başına kayar.", "Her isabeti 3 kare söker."][room]
