extends SceneTree

const R := preload("res://w5/rules.gd")
const View := preload("res://w5/game.gd")

func _initialize() -> void:
	var wins := 0
	var losses := 0
	for n in 100:
		seed(n)
		var r := R.new()
		assert(r.preview(1,1).x >= 1)
		while r.state in ["play","pick"]:
			if r.state=="pick":
				r.choose(n%2)
				continue
			var action := Vector2i(0,1)
			var best := 10
			for row in 4:
				for dx: int in [-2,-1,1,2]:
					if absi(dx)==2 and not r.perks.has(2):
						continue
					var diff := r.preview(row,dx).y
					if diff < best and n<80:
						best = diff
						action = Vector2i(row,dx)
			var total := r.tiles.count(true) - r.preview(action.x,action.y).y
			r.pull(action.x,action.y)
			assert(r.tiles.count(true)==maxi(total,0))
			assert(r.state=="lost" or r.tiles[r.hero])
		if r.state=="won":
			wins += 1
		else:
			losses += 1
	print("W5: ",wins," kazandı, ",losses," düştü.")
	quit(0 if wins>0 and losses>0 else 1)
