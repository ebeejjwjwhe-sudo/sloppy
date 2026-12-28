extends SceneTree

const Rules = preload("res://rules.gd")

func play(r: Rules, a: int, b: int) -> void:
	r.running = true
	for j in 200:
		if r.done():
			break
		if r.picking:
			r.pick(a if r.stage == 2 else b)
		for k in [2, 0, 1]:
			r.build(k)
		var i := r.steps % 6
		var house := r.stage != 4 and r.stock[i] == 0 and (r.stage != 1 or i % 3 != 0)
		if r.up[i] != house:
			r.flip(i)
		if r.attack(i):
			r.burst()
		r.step()

func check_rules() -> void:
	var auto := Rules.new()
	auto.clip(0)
	auto.running = true
	auto.step()
	assert(not auto.up[0] and auto.power(0) == 15)
	auto.clip(1)
	auto.clip(4)
	assert(auto.clips == [1,4])
	auto.clip(4)
	assert(auto.clips == [1])
	var r := Rules.new()
	r.running = true
	r.step()
	assert(r.coins == 1 and r.stock[0] == 1 and r.power(0) == 15)
	r.up.fill(true)
	for i in 40:
		r.step()
	assert(r.hp == 0 and not r.running)
	r.build(0)
	var coins := r.coins
	r.restart()
	assert(r.town[0] == 1 and r.coins == coins and r.stock[0] == 0)
	assert(r.energy == 0 and r.relics.is_empty() and not r.burst_ready)
	r.running = true
	r.stage = 1
	r.target = Rules.LIFE[1]
	assert(r.hit_at(0) == 13)
	r.flip(0)
	assert(r.hit_at(0) == 8)
	r.energy = 100
	r.burst()
	assert(r.burst_ready and r.power(0) == 18 and not r.attack(0))
	r.step()
	assert(r.hp == Rules.MAX_HP and r.coins == coins + 1 and r.damage == 20)
	r.target = 1
	r.step()
	assert(r.picking and not r.running and r.offers.size() == 3)
	r.pick(-1)
	r.step()
	assert(r.steps == 2 and r.picking)
	r.pick(1)
	assert(r.running and r.relics == [1] and r.offers.is_empty())
	r.steps = 1
	r.flip(1)
	r.shield = 20
	r.step()
	assert(r.damage == 8 and r.hurt == 2 and r.shield == 12)
	r.stage = 4
	r.flip(1)
	assert(r.attack(1))
	r.flip(1)
	assert(not r.attack(1))
	r.stage = 5
	assert(not r.attack(0) and r.attack(2))
	r.steps = 6
	assert(not r.attack(0) and r.attack(1))
	r.restart()
	assert(r.relics.is_empty() and not r.picking)

func _initialize() -> void:
	check_rules()
	var wins := 0
	for a in 3:
		for b in 3:
			var r := Rules.new()
			play(r, a, b)
			var first := r.won
			if first:
				wins += 1
			else:
				assert(r.done())
				r.restart()
				play(r, a, b)
			assert(r.won and r.relics == [a, b + 3] and not r.running)
			print(r.relics, "  koşu ", 1 if first else 2, "  adım ", r.steps, "  can ", r.hp)
	print("W4 OK  •  İlk koşuda ", wins, "/9")
	quit()
