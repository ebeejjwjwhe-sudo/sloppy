extends SceneTree

const Rules = preload("res://w4/rules.gd")

func _initialize() -> void:
	var r := Rules.new()
	r.running = true
	r.step()
	assert(r.stock[0] == 1 and r.power(0) == 15)
	r.flip(0)
	r.up.fill(true)
	for i in 40:
		r.step()
	assert(r.hp == 0)
	r.build(0)
	r.restart()
	assert(r.town[0] == 1 and r.stock[0] == 0)
	r.up.fill(false)
	r.running = true
	for i in 50:
		while r.coins >= 4 and r.town[2] < 3:
			r.build(2)
		r.build(0)
		r.step()
	assert(r.won)
	print("W4 OK")
	quit()


