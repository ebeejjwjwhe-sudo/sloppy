extends SceneTree

const LEVELS := preload("res://puzzles.gd").LEVELS
var rules := preload("res://rules.gd").new(1)
var shifts: Dictionary[Vector3i, PackedInt32Array] = {}

func _init() -> void:
	for axis in 2:
		for line in (4 if axis == 0 else 7):
			for direction: int in [-1, 1]:
				var indices := PackedInt32Array()
				for i in 28:
					indices.append(rules.offset(i, axis, line, direction))
				shifts[Vector3i(axis, line, direction)] = indices
	var ok := LEVELS.size() == 10
	for level: Dictionary in LEVELS:
		if not verify(level):
			push_error("Hatalı desen veya daha kısa çözüm var " + level.name)
			ok = false
		else:
			print(level.name, " en az ", level.moves, " hamle")
	quit(0 if ok else 1)

func shift(board: String, move: Vector3i) -> String:
	var result := board
	var indices := shifts[move]
	for i in 28:
		result[indices[i]] = board[i]
	return result

func reachable(board: String, depth: int) -> Dictionary:
	var seen := {board: true}
	var queue: Array[String] = [board]
	var cursor := 0
	for step in depth:
		var end := queue.size()
		while cursor < end:
			for move in shifts:
				var next := shift(queue[cursor], move)
				if not seen.has(next):
					seen[next] = true
					queue.append(next)
			cursor += 1
	return seen

func verify(level: Dictionary) -> bool:
	for pattern: String in [level.start, level.goal]:
		if pattern.length() != 28 or pattern.count("#") + pattern.count(".") != 28:
			return false
	var board: String = level.start
	if level.moves != level.solution.size() or level.moves < 1 or level.moves > 5:
		return false
	for move: Vector3i in level.solution:
		if not shifts.has(move):
			return false
		board = shift(board, move)
	if board != level.goal:
		return false
	# Her hamle tersinir. Daha kısa bir yol varsa iki arama ortada kesişir.
	var limit: int = level.moves - 1
	var half := limit >> 1
	var starts := reachable(level.start, half)
	for pattern in reachable(level.goal, limit - half):
		if starts.has(pattern):
			return false
	return true
