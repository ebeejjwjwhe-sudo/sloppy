extends SceneTree

func _initialize() -> void:
	call_deferred("check")

func click(pos: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.position = pos
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		root.push_input(e, true)

func shot(id: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	if DisplayServer.get_name() != "headless":
		var im := root.get_texture().get_image()
		assert(im.save_png("res://" + id + ".png") == OK)

func check() -> void:
	seed(53100)
	var desk := preload("res://main.tscn").instantiate()
	root.add_child(desk)
	await process_frame
	await shot("w4")
	click(Vector2(120,400))
	assert(not desk.games[0].r.up[0])
	click(Vector2(1100,630))
	assert(desk.games[0].r.running)
	click(Vector2(701,30))
	assert(desk.active == 1)
	await shot("w5")
	var before: float = desk.games[0].beat
	await create_timer(0.1).timeout
	assert(desk.games[0].beat == before)
	click(Vector2(830,335))
	assert(desk.games[1].r.wave == 1 and desk.games[1].r.score >= 1)
	click(Vector2(500,31))
	assert(desk.active == 0)
	print("Sekmeler OK")
	quit()
