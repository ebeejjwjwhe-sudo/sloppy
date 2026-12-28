extends SceneTree

const Rules = preload("res://rules.gd")

func snapshot(r: Rules) -> Array:
	return [r.tiles, r.marks, r.kinds, r.hero, r.seal, r.room, r.wave, r.score,
		r.turns, r.streak, r.state, r.perks, r.offers, r.last, r.rng.state].duplicate(true)

func boundaries() -> bool:
	var r := Rules.new(1)
	assert(r.preview(0, 1, 1) == Vector3i(1, 1, 1))
	r.pull(0, 1, 1)
	assert(r.hero == 11 and r.seal == -1 and not r.tiles[10] and not r.tiles[24])
	assert(r.tiles.count(true) == 23 and r.score == 1)
	r.hero = 6
	r.marks.clear()
	r.kinds.clear()
	r.pull(0, 0, 1)
	assert(r.hero == 0)
	r.pull(1, 0, -1)
	assert(r.hero == 21 and r.state == "pick")
	var frozen := snapshot(r)
	r.choose(-1)
	r.choose(3)
	r.pull(0, 0, 1)
	assert(frozen == snapshot(r))
	r.choose(0)
	assert(r.tiles.count(true) == 24 and r.perks.is_empty() and r.room == 1)
	assert(r.wave == 0 and r.state == "play" and r.seal != -1)
	r = Rules.new(2)
	r.wave = Rules.WAVES[0] - 1
	r.pull(0, 0, 1)
	assert(r.state == "play" and r.seal == 11)
	for extra in [1, 2]:
		r.marks.clear()
		r.kinds.clear()
		assert(r.preview(0, 0, 1).y == extra)
		r.pull(0, 0, 1)
	r.pull(0, 1, 1)
	assert(r.state == "pick" and r.offers == [0, 1, 2])
	r.choose(2)
	assert(r.perks == [2] and r.offers.is_empty())
	r.room = 4
	r.wave = Rules.WAVES[4] - 1
	r.seal = -1
	r.pull(0, 0, 1)
	assert(r.state == "won")
	return true

func perk_checks() -> bool:
	# İki düşüş ve kahramana üç karelik isabet.
	var losses := [5, 3, 3, 3, 4, 4, 0, 4, 3]
	for id in losses.size():
		var r := Rules.new(id)
		r.tiles[14] = false
		r.tiles[27] = false
		r.marks.assign([10, 15, 11])
		r.kinds.assign([0, 0, 2])
		r.streak = 1
		if id == 7:
			r.tiles.fill(false)
			for i in [0, 1, 2, 3, 10, 11]:
				r.tiles[i] = true
		if id == 8:
			r.seal = -1
		if id:
			r.perks.append(id)
		assert(r.preview(0, 1, 1) == Vector3i(2, losses[id], int(id != 8)), Rules.TITLES[id])
	return true

func random_runs() -> bool:
	var dice := RandomNumberGenerator.new()
	dice.seed = 310
	var moves := 0
	for n in 400:
		var r := Rules.new(n)
		while r.state == "play" or r.state == "pick":
			assert(r.turns < 90, str(n))
			if r.state == "pick":
				r.choose(dice.randi_range(0, 2))
			var axis := dice.randi_range(0, 1)
			var line := dice.randi_range(0, 3 if axis == 0 else 6)
			var dir := 2 * dice.randi_range(0, 1) - 1
			var before := snapshot(r)
			var prediction := r.preview(axis, line, dir)
			assert(before == snapshot(r))
			var left := r.tiles.count(true) - prediction.y
			var score := r.score + prediction.x
			var seal := -1 if prediction.z else r.seal
			r.pull(axis, line, dir)
			assert(r.tiles.count(true) == left and left <= 24)
			assert(r.score == score and r.seal == seal)
			assert((r.state == "lost") == (left == 0))
			assert(left == 0 or r.tiles[r.hero])
			moves += 1
	print("400 koşu, ", moves, " hamle")
	return true

func final_lock() -> bool:
	var r := Rules.new(12)
	r.room = 3
	r.state = "pick"
	r.offers.assign([0,5,6])
	r.choose(1)
	assert(r.knots == 2 and r.kinds[0] == 2)
	r.seal = -1
	r.wave = 4
	r.marks.assign([10])
	r.kinds.assign([2])
	r.pull(0,1,1)
	assert(r.state == "play" and r.knots == 1)
	var next := r.marks.duplicate()
	assert(r.rewind() and r.knots == 2 and r.wave == 4)
	r.pull(0,1,1)
	assert(r.marks == next and not r.rewind())
	r.marks.assign([11])
	r.kinds.assign([2])
	r.pull(0,1,1)
	assert(r.state == "won" and r.knots == 0)
	var death := Rules.new(1)
	death.tiles.fill(false)
	death.tiles[death.hero] = true
	death.pull(0,0,1)
	assert(death.state == "lost" and death.rewind() and death.state == "play")
	return true

func weave_checks() -> bool:
	var r := Rules.new(20261228)
	for room in 5:
		r.room = room
		for axis in 2:
			for line in (4 if axis == 0 else 7):
				for i in 28:
					assert(r.offset(r.offset(i,axis,line,1),axis,line,-1) == i)
	r.room = 1
	assert(r.offset(21,0,0,1)==27)
	r.room = 2
	assert(r.offset(6,0,0,1)==1 and r._distance(6,1)==1)
	r.room = 3
	assert(r.offset(6,1,0,1)==27 and r.offset(3,1,3,1)==10)
	for n in 50:
		var a := Rules.new(n)
		var b := Rules.new(n)
		a.setup_daily()
		b.setup_daily()
		assert(a.tiles.count(true)==24 and a.tiles[a.hero])
		assert(snapshot(a)==snapshot(b))
		a.pull(1,2,1)
		b.pull(1,2,1)
		assert(snapshot(a)==snapshot(b))
	return true

func _initialize() -> void:
	if weave_checks() and boundaries() and perk_checks() and final_lock() and random_runs():
		print("W5 TEST OK")
		quit()
	else:
		quit(1)
