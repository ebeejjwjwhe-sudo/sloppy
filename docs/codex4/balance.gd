extends SceneTree

const Rules = preload("res://rules.gd")
const MODES := ["Başlangıç dizilimi", "Hep taş", "Önce bir tur ev", "Doldur ve harca", "Aktif"]

func play(r: Rules, mode: int, a: int, b: int) -> void:
	r.running = true
	while not r.done() and r.steps < 250:
		if r.picking:
			r.pick(a if r.stage == 2 else b)
		for k in [2, 0, 1]:
			r.build(k)
		var i := r.steps % 6
		var house := r.up[i]
		match mode:
			1: house = false
			2: house = r.steps < 6
			3: house = r.stock[i] == 0
			4: house = r.stock[i] == 0 and r.stage != 4 and (r.stage != 1 or i % 3 != 0)
		if house != r.up[i]:
			r.flip(i)
		if mode != 4 or r.attack(i):
			r.burst()
		r.step()
	assert(r.done())

func _initialize() -> void:
	# Her eşya çifti aynı boş köyle başlar. Zaferden sonra da köy korunur.
	for mode in MODES.size():
		var wins := [0, 0, 0, 0, 0]
		var reached := [0, 0, 0, 0, 0]
		var results := PackedStringArray()
		for a in 3:
			for b in 3:
				var r := Rules.new()
				var first := "-"
				for run in 5:
					if run > 0:
						r.restart()
					play(r, mode, a, b)
					reached[run] = maxi(reached[run], r.stage + 1)
					if r.won:
						wins[run] += 1
						if first == "-":
							first = str(run + 1)
				results.append(first)
		print(MODES[mode], " | galibiyet /9 ", wins, " | en ileri rakip ", reached,
			" | ilk zafer (0-2 satır, 3-5 sütun) ", results)
	quit()
