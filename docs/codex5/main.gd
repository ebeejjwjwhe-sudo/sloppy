extends Control

const R = preload("res://rules.gd")
const Board = preload("res://board.gd")
const Hud = preload("res://hud.gd")
const Sound = preload("res://sfx.gd")
const P = preload("res://palette.gd")
const MILL = preload("res://mill.png")
var r := R.new()
var board := Board.new()
var hud := Hud.new()
var sound := Sound.new()
var menu := preload("res://menu.gd").new()
var fx := preload("res://fx.gd").new()
const PROFILE := "user://dokuma.cfg"
var profile := ConfigFile.new()
var solved := 0
var mode := "story"
var day := ""
var age := 0.0
var quake := 0.0
var glow := 0.0
var pending := Vector3i.ZERO

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	board.r = r
	hud.r = r
	add_child(board)
	board.size = size
	add_child(fx)
	add_child(hud)
	add_child(sound)
	add_child(menu)
	menu.start.connect(_start)
	board.pull.connect(_pull)
	hud.action.connect(_action)
	if FileAccess.file_exists(PROFILE):
		profile.load(PROFILE)
	solved = int(profile.get_value("game","solved",0))
	sound.muted = bool(profile.get_value("game","mute",false))
	hud.muted = sound.muted
	_home()

func _save() -> void:
	if profile.save(PROFILE) != OK:
		push_warning("Deneme rekoru yazılamadı.")

func _home() -> void:
	menu.wins = profile.get_value("game","wins",0)
	menu.best = profile.get_value("daily",Time.get_date_string_from_system(),0)
	menu.completed = 0
	for i in R.LEVELS.size():
		menu.completed += (solved >> i) & 1
	menu.show()
	hud.hide()
	board.hide()
	fx.hide()

func _start(which:String,index:int=-1) -> void:
	mode = which
	day = Time.get_date_string_from_system()
	r = R.new(int(day.replace("-","")) if which == "daily" else -1)
	if which == "daily":
		r.setup_daily()
	if which == "puzzle":
		if index < 0:
			index = 0
			while index < R.LEVELS.size() and solved & (1 << index):
				index += 1
		r.setup_puzzle(index % R.LEVELS.size())
	menu.hide()
	hud.r = r
	hud.solved = solved
	board.r = r
	board.show()
	hud.show()
	fx.show()
	sound.play("start")

func _finish() -> void:
	if r.puzzle and r.state == "won":
		solved |= 1 << r.level
		hud.solved = solved
		profile.set_value("game","solved",solved)
	elif r.daily:
		var best:int = profile.get_value("daily",day,0)
		profile.set_value("daily",day,maxi(best,r.points()))
	elif r.state == "won":
		profile.set_value("game","wins",menu.wins+1)
	_save()

func _pull(axis:int,line:int,dir:int) -> void:
	var freed := r.unknots(axis,line,dir)
	var damaged := r.marks.has(r.offset(r.hero,axis,line,dir)) and not (6 in r.perks and r.wave == 0)
	pending = r.preview(axis,line,dir)
	r.pull(axis,line,dir)
	hud.resolving = true
	sound.play("flip")
	if r.puzzle:
		return
	await get_tree().create_timer(0.18).timeout
	fx.strike(pending,r.hero,freed,r.streak,damaged)
	if freed:
		sound.play("snap")
		glow = 1.0
	elif pending.x > 0:
		sound.play("kill" if pending.x > 1 else "step")
	if pending.z:
		sound.play("coin")
		glow = 1.0
	elif pending.y < 0:
		sound.play("heal")
	if pending.y >= 3:
		sound.play("hurt")
		quake = 1.0

func _action(kind:String,index:int) -> void:
	if kind == "sound":
		sound.muted = not sound.muted
		hud.muted = sound.muted
		profile.set_value("game","mute",sound.muted)
		_save()
		sound.play("pick")
		return
	if board.busy():
		return
	match kind:
		"menu":
			_home()
		"level":
			_start("puzzle",index)
		"pick":
			r.choose(index)
			sound.play("build" if index == 0 else "pick")
		"restart":
			if r.puzzle and r.state == "won" and r.level == R.LEVELS.size()-1:
				_home()
			else:
				_start(mode,r.level+int(r.state=="won"))
		"undo":
			if r.rewind():
				sound.play("rewind")

func _process(delta:float) -> void:
	age += delta
	glow = maxf(0,glow - delta * 1.8)
	quake = maxf(0,quake - delta * 5.5)
	board.position = Vector2(roundf(4*quake*sin(age*117)),roundf(3*quake*cos(age*86)))
	hud.hover = board.hover
	if hud.resolving and not board.busy():
		hud.resolving = false
		if r.state in ["won","lost"]:
			_finish()
		match r.state:
			"pick": sound.play("start")
			"won": sound.play("win")
			"lost": sound.play("lose")
	queue_redraw()

func _draw() -> void:
	draw_texture_rect(MILL,Rect2(0,0,1280,720),false,Color.WHITE.lerp(Color("d994f9"),0.0 if menu.visible else 0.10*r.room))
	for i in 75:
		var pos := Vector2(fposmod(i*197.0+sin(age+i)*16,1280),fposmod(i*89.0-age*(8+i%21),720))
		draw_rect(Rect2(pos.round(),Vector2.ONE*(2+i%3)),Color(P.GOLD,0.4+0.35*sin(age*2+i)))
	if glow > 0:
		draw_rect(Rect2(0,80,1280,570),Color(P.GOLD,glow*0.16))
