extends SceneTree

const R = preload("res://rules.gd")

static func turn(r:R,mode:int) -> Vector3i:
	var best := Vector3i.ZERO
	var value := 10000
	for a in 2:
		for l in (4 if a == 0 else 7):
			for d in [-1,1]:
				var h := r.offset(r.hero,a,l,d)
				var p := r.preview(a,l,d)
				var dist := r._distance(h,r.seal) if r.seal >= 0 else 0
				var left: int = r.WAVES[r.room] - r.wave - 1
				var cost: int = 10*p.y - p.x
				if mode == 1:
					cost += 100*dist
				elif mode == 2:
					cost += 4*dist + 36*maxi(0,dist-left) - p.z*7
					if r.unknots(a,l,d):
						cost -= 22 if left > r.knots else 50
				if cost < value:
					value = cost
					best = Vector3i(a,l,d)
	return best

func _initialize() -> void:
	for mode in 3:
		for build in [[0,0,0,0],[1,4,5,8],[2,3,6,7]]:
			var ends := [0,0,0,0,0,0]
			for n in 100:
				var r := R.new(1400+n)
				while r.state == "play" or r.state == "pick":
					assert(r.turns < 90)
					if r.state == "pick":
						r.choose(r.offers.find(build[r.room]))
					var move := turn(r,mode)
					var p := r.preview(move.x,move.y,move.z)
					var left := r.tiles.count(true)
					var score := r.score
					r.pull(move.x,move.y,move.z)
					assert(r.tiles.count(true) == left - p.y and r.score == score + p.x)
					assert(r.state == "lost" or r.tiles[r.hero])
				ends[5 if r.state == "won" else r.room] += 1
			print(mode," ",build, " deaths / wins ",ends)
	print("BALANCE OK")
	quit()
