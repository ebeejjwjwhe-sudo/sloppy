extends SceneTree

const Road = preload("res://w4/rules.gd")
const Rug = preload("res://w5/rules.gd")

func _initialize() -> void:
	for mode in 4:
		var road := Road.new()
		road.running = true
		if mode == 1:
			road.up.fill(true)
		if mode == 2:
			road.up.fill(false)
		for beat in 150:
			if mode == 3:
				var slot := road.steps % 6
				road.up[slot] = slot in [0, 1, 3, 4] and road.stock[slot] < 1
				if road.coins >= 4:
					road.build(2)
			road.step()
			if road.done():
				break
		print("W4 ", ["ilk dizilim", "köy", "yol", "yatırım"][mode], " / kazanma ", road.won, " / adım ", road.steps, " / can ", road.hp)
	for mode in 3:
		var wins := 0
		var floor_sum := 0
		for n in 200:
			seed(53100 + n)
			var rug := Rug.new()
			for turn in 20:
				if rug.state == "pick":
					rug.choose(1 if mode == 2 else 0)
				if rug.state != "play":
					break
				var moves := [1, -1, 2, -2] if rug.perks.has(2) else [1, -1]
				var row := randi_range(0, 3)
				var dx: int = moves.pick_random()
				if mode != 0:
					for y in 4:
						for shift in moves:
							if rug.preview(y, shift).y < rug.preview(row, dx).y:
								row = y
								dx = shift
				var before := rug.tiles.count(true)
				var loss := rug.preview(row, dx).y
				rug.pull(row, dx)
				assert(rug.tiles.count(true) == clampi(before - loss, 0, 24))
				assert(rug.state == "lost" or rug.tiles[rug.hero])
			assert(rug.state in ["won", "lost"])
			wins += int(rug.state == "won")
			floor_sum += rug.tiles.count(true)
		print("W5 ", ["rastgele + onarım", "az kayıp + onarım", "az kayıp + yama"][mode], " / bitiş ", wins, "/200 / kalan kare ", floor_sum / 200.0)
	quit()
