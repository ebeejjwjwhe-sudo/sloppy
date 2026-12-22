extends RefCounted

# Aday listesini saldıran taraf hazırlar. Zincir herhangi bir Node2D ile çalışır.
static func nearest(origin: Vector2, candidates: Array[Node2D], radius := INF) -> Node2D:
	var best := radius * radius
	var result: Node2D
	for candidate in candidates:
		var distance := origin.distance_squared_to(candidate.global_position)
		if distance <= best:
			result = candidate
			best = distance
	return result


static func build(first: Node2D, candidates: Array[Node2D], hops: int, radius: float) -> Array[Node2D]:
	var remaining := candidates.duplicate()
	var path: Array[Node2D] = [first]
	for i in hops:
		var last := path[-1]
		remaining.erase(last)
		var target := nearest(last.global_position, remaining, radius)
		if target == null:
			break
		path.append(target)
	return path
