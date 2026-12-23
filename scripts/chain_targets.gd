extends RefCounted

const MAX_DEPTH := 4


# Aynı saldırıdan doğan lazer, patlama ve yıldırım ortak hedef kaydını taşır.
static func hit(target: Node2D, amount: float, origin: Vector2, depth: int, visited: Dictionary, electric := false, bot := false, parry := false) -> void:
	if electric and target is CodeBlock:
		target = target.lightning_target()
	if depth > MAX_DEPTH or visited.has(target) or not target.can_take_damage():
		return
	visited[target] = true
	if target is SlopObject:
		target.take_damage(amount, bot, electric, false, "", 1.0, origin)
	elif target is Cockroach:
		target.take_damage(amount, bot, electric, parry, depth, visited)
	elif target is CodeBlock:
		target.take_damage(amount, bot, electric, depth, visited)
	else:
		target.take_damage(amount, bot, electric)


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
	for i in mini(hops, MAX_DEPTH):
		var last := path[-1]
		remaining.erase(last)
		var target := nearest(last.global_position, remaining, radius)
		if target == null:
			break
		path.append(target)
	return path
