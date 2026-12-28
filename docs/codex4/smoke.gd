extends SceneTree

func _initialize() -> void:
	call_deferred("check")

func click(x:int,y:int,button := MOUSE_BUTTON_LEFT) -> void:
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.position = Vector2(x,y)
		e.pressed = down
		e.button_index = button
		root.push_input(e,true)

func shot(name_:String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	assert(img.save_png("res://"+name_+".png") == OK)

func check() -> void:
	var g := preload("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await shot("oyun")
	click(327,534,MOUSE_BUTTON_RIGHT)
	assert(g.r.clips == [1])
	click(1158,50)
	assert(g.sound.muted)
	click(1226,50)
	assert(g.hud.speed == 2)
	click(1152,662)
	for frame in 240:
		if g.r.steps > 0:
			break
		await process_frame
	assert(g.r.steps == 1)
	click(119,534)
	assert(not g.r.up[0])
	click(1152,662)
	assert(not g.r.running)
	g.r.coins = 4
	click(273,662)
	assert(g.r.town[0] == 1)
	g.r.energy = 100
	click(916,662)
	assert(g.r.burst_ready)
	g.r.stage = 1
	g.r.target = 1
	click(1152,662)
	g._advance()
	assert(g.r.picking)
	await shot("secim")
	click(640,365)
	assert(g.r.running and g.r.relics == [1])
	g.r.stage = 5
	g.r.target = 150
	g.entering = 0.0
	g.impact = 0.0
	g.numbers.clear()
	g.fraction = 0.4
	g.r.shield = 15
	await shot("boss")
	g.r.target = 1
	g._advance()
	assert(g.r.won)
	click(1152,662)
	assert(not g.r.done() and g.r.town[0] == 1)
	print("UI OK")
	quit()
