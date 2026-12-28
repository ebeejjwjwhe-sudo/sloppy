extends SceneTree
const Bot = preload("res://balance.gd")
const R = preload("res://rules.gd")

func _initialize() -> void:
	call_deferred("check")

func click(x:int,y:int,dy:int=0) -> void:
	for pressed in [true,false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = Vector2(x,y if pressed else y+dy)
		e.pressed = pressed
		root.push_input(e,true)

func shot(label:String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	assert(img.save_png("res://"+label+".png")==OK)

func check() -> void:
	var g := preload("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await shot("menu")
	click(290,518)
	assert(not g.menu.visible)
	var r:R = g.r
	r.rng.seed = 1400
	await process_frame
	await shot("oyun")
	if not g.sound.muted:
		click(1180,40)
	assert(g.sound.muted)
	click(848,310)
	assert(r.wave == 1 and r.seal == -1)
	var next := r.marks.duplicate()
	while g.hud.resolving:
		await process_frame
	click(1020,40)
	assert(r.wave == 0 and r.hero == 10 and r.rewound)
	click(848,310)
	assert(r.marks == next)
	while g.hud.resolving:
		await process_frame
	click(138,206,72)
	assert(r.wave == 2)
	Engine.time_scale = 4
	var shown := false
	var failed := false
	while r.state != "won" or g.hud.resolving:
		if g.hud.resolving:
			await process_frame
			continue
		if r.state == "lost":
			assert(not failed)
			failed = true
			click(640,489)
			r = g.r
			r.rng.seed = 1400
			assert(r.state == "play")
			continue
		if r.state == "pick":
			if r.room == 0:
				await shot("yama")
			click(640 if r.room in [0,2] else 990,370)
			assert(r.state=="play")
			continue
		if r.room == 4 and not shown:
			await shot("boss")
			shown = true
		var v := Bot.turn(r,2)
		var before := r.turns
		if v.x == 0:
			click(52 if v.z < 0 else 848,206+104*v.y)
		else:
			click(138+104*v.y,120 if v.z < 0 else 604)
		assert(r.turns == before+1)
	print("FİNAL ",r.state," ",r.turns)
	assert(r.state == "won")
	click(640,489)
	assert(g.r.room == 0 and g.r.turns == 0 and g.sound.muted)
	click(65,40)
	click(640,518)
	assert(g.r.daily)
	var first:int = g.r.rng.seed
	var initial: Array = g.r.tiles.duplicate()
	var marks: Array = g.r.marks.duplicate()
	click(65,40)
	click(640,518)
	assert(g.r.rng.seed == first and g.r.tiles == initial and g.r.marks == marks)
	while g.r.state == "play" or g.hud.resolving:
		if not g.hud.resolving:
			click(52,206)
		await process_frame
	assert(g.r.state == "lost")
	var daily_score:int = g.r.points()
	click(65,40)
	assert(g.menu.best >= daily_score)
	click(990,518)
	assert(g.r.puzzle)
	click(325,40)
	click(52,206)
	while g.hud.resolving:
		await process_frame
	assert(g.r.state == "lost")
	click(1010,40)
	assert(g.r.state == "play" and g.r.turns == 0)
	for level in R.LEVELS.size():
		assert(g.r.level == level)
		if level == 6:
			await shot("desen")
		for v:Vector3i in R.LEVELS[level].solution:
			if v.x == 0:
				click(52 if v.z < 0 else 848,206+104*v.y)
			else:
				click(138+104*v.y,120 if v.z < 0 else 604)
			while g.hud.resolving:
				await process_frame
		assert(g.r.state == "won")
		click(640,489)
	assert(g.menu.visible and g.menu.completed == 10)
	var saved := ConfigFile.new()
	assert(saved.load(g.PROFILE) == OK and saved.get_value("game","solved") == 1023)
	assert(saved.get_value("daily",g.day) >= daily_score and saved.get_value("game","wins") > 0)
	print("UI OK")
	quit()
