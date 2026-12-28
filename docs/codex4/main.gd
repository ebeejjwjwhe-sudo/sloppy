extends Control

const R = preload("res://rules.gd")
const P = preload("res://palette.gd")
const Hud = preload("res://hud.gd")
const Sfx = preload("res://sfx.gd")
const Hero = preload("res://hero.gd")
const Foes = preload("res://foes.gd")
const Art = preload("res://icons.gd")
const L := Vector2(443, 365)
const F := Vector2(812, 365)
var r := R.new()
var hud := Hud.new()
var sound := Sfx.new()
var valley: Texture2D
var clock := 0.0
var travel := 0.0
var fraction := 0.0
var impact := 0.0
var entering := 0.0
var powered := false
var numbers: Array[Dictionary] = []

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists("res://valley.png"):
		valley = preload("res://valley.png")
	if valley == null:
		valley = ImageTexture.create_from_image(Image.load_from_file("res://valley.png"))
	add_child(sound)
	hud.r = r
	add_child(hud)
	hud.action.connect(_action)

func _action(kind: String, index: int) -> void:
	match kind:
		"clip":
			r.clip(index)
			sound.play("build")
			_float("OTO" if r.clips.has(index) else "ELLE", Vector2(119 + 208*index,352), P.MINT)
		"flip":
			r.flip(index)
			sound.play("flip")
		"build":
			r.build(index)
			sound.play("build")
			_float(R.NAMES[index] + "  +1", L + Vector2(-110,-130), P.GOLD)
		"run":
			if r.done():
				r.restart()
				numbers.clear()
				impact = 0
				entering = 0
				fraction = 0
			else:
				r.running = not r.running
			sound.play("start" if r.running else "flip")
		"burst":
			r.burst()
			sound.play("burst")
		"pick":
			r.pick(index)
			sound.play("pick")
		"speed":
			hud.speed = 3 - hud.speed
			sound.play("flip")
		"sound":
			sound.muted = not sound.muted
			hud.muted = sound.muted
			sound.play("pick")

func _float(text: String, at: Vector2, color: Color) -> void:
	numbers.append({"text":text,"pos":at,"color":color,"life":1.0})

func _advance() -> void:
	var i := r.steps % 6
	var old_stage := r.stage
	var old_hp := r.hp
	var hit := r.hit_at(i)
	powered = r.burst_ready
	var coins := r.coins
	r.step()
	impact = 1.0
	sound.play("step")
	_float("−%d" % r.damage, F + Vector2(20,-145), P.GOLD if r.damage > 2 else P.INK)
	if r.coins > coins:
		_float("+1 BAĞCIK", L + Vector2(-120,-112), P.GOLD)
		sound.play("coin")
	if r.hp > old_hp:
		_float("+%d" % (r.hp-old_hp), L + Vector2(18,-135), P.MINT)
		sound.play("heal")
	if r.hurt:
		_float("−%d" % r.hurt, L + Vector2(0,-133), P.RED.lightened(0.35))
		sound.play("hurt")
	elif hit and old_stage == r.stage and not r.done():
		_float("BLOK", L + Vector2(103,-85), P.BLUE.lightened(0.45))
		sound.play("block")
	if r.done():
		sound.play("win" if r.won else "lose")
	elif old_stage != r.stage:
		entering = 1
		sound.play("kill")
	elif powered or r.damage > 2:
		sound.play("burst" if powered else "strike")

func _process(delta: float) -> void:
	var dt := minf(delta,0.08) * hud.speed
	clock += dt
	impact = maxf(0, impact - dt * 2.6)
	entering = maxf(0, entering - dt * 1.5)
	for j in range(numbers.size()-1,-1,-1):
		numbers[j].life -= dt * 1.22
		if numbers[j].life <= 0:
			numbers.remove_at(j)
	if r.running:
		travel += dt
		fraction += dt / R.BEAT
		if fraction >= 1:
			fraction -= 1
			_advance()
	hud.fraction = fraction
	queue_redraw()

func _box(x:float, y:float, w:float, h:float, color:Color) -> void:
	draw_rect(Rect2(roundf(x), roundf(y), w, h), color)

func _scene() -> void:
	var width := 1360.0
	var offset := 40 + 38 * sin(travel * 0.13)
	var tint: Color = [Color.WHITE,Color("ffdfdf"),Color("bdd6ff"),Color("ffa2bf"),Color("afafff"),Color("df84a8")][r.stage]
	draw_texture_rect(valley, Rect2(-offset, 35, width, 378), false, tint)
	for j in 42:
		var x := fposmod(j * 477.0 - travel * 45 + 12 * cos(clock+j),1280)
		var y := 160 + (j * 71) % 190 + 14 * sin(j+clock)
		var c := Color(P.GOLD,0.5+0.45*sin(clock*2+j))
		_box(x-2,y-2,7,7,Color(c, c.a*0.22))
		_box(x,y,3,3,c)
	# Katmanlı taş köprü ve pirinç perçinler.
	_box(0,361,1280,53,Color("19152e"))
	for i in 23:
		var x := i*64 - int(travel * 94) % 64 - 64
		_box(x,361,62,11,Color("9f5275"))
		_box(x,361,62,4,Color("ffab77"))
		_box(x+4,366,21,3,Color("d07470"))
		_box(x+4,373,56,6,Color("532c54"))
		_box(x+16,382,60,27,Color("332042"))
		_box(x+16,382,60,5,Color("623253"))
		_box(x+20,387,5,18,Color("4b294b"))
		_box(x+40,391,8,8,Color("985365"))
		_box(x+40,391,6,4,Color("f79f69"))
	for i in 5:
		var x := i*336 - int(travel * 94) % 336 + 120
		_box(x,379,16,35,Color("18142b"))
		_box(x+4,384,7,27,Color("63608a"))
		_box(x-5,377,26,8,Color("31253d"))
		_box(x-3,377,22,3,Color("ffa364"))

func _draw() -> void:
	_scene()
	var punch := impact * impact
	var l := L + Vector2(138 * punch - 15 * sin(fraction * PI),0)
	var windup := smoothstep(0.66,1.0,fraction) if r.attack(r.steps % 6) else 0.0
	var f := F + Vector2(260 * entering * entering + 32 * punch - 86 * windup,-18 * windup)
	var flash := clampf(impact*4-3,0,1)
	for pos:Vector2 in [l,f]:
		_box(pos.x-67,360,134,7,Color(P.BG,0.68))
		_box(pos.x-49,357,98,5,Color(P.BG,0.8))
	Foes.paint(self,r.stage,f,clock,flash if entering == 0 else 0.0)
	if windup > 0:
		Art.paint(self,"bolt",f-Vector2(0,175),32)
	Hero.paint(self,l,clock,punch,flash if r.hurt else 0.0,r.running)
	if r.shield or r.burst_ready:
		var c := P.GOLD if r.burst_ready else P.BLUE.lightened(0.45)
		var center := l - Vector2(0,61)
		draw_arc(center,88,-1.14,1.14,10,Color(c,0.24),12)
		draw_arc(center,88,-1.14,1.14,10,c,3)
	if impact > 0:
		var c := P.GOLD if powered else P.INK
		var origin := F-Vector2(52,62)
		for j in 15:
			var dir := Vector2.RIGHT.rotated(2.4*j)
			var pos := origin + dir * (1-impact) * (80 + (j*17)%76)
			_box(pos.x,pos.y,5+3*(j%3),5,Color(c,impact))
		if impact > 0.4:
			for j in 5:
				draw_arc(L + Vector2(92,-34),220+j*5,-0.63,0.07,14,Color(c,impact*(1-j*0.17)),5)
	for n in numbers:
		var life: float = n.life
		var pos: Vector2 = (n.pos + Vector2(-88, -54*(1-life))).round()
		var font := ThemeDB.fallback_font
		draw_string_outline(font,pos,n.text,HORIZONTAL_ALIGNMENT_CENTER,176,24,7,Color(P.BG,minf(1,life*4)))
		draw_string(font,pos,n.text,HORIZONTAL_ALIGNMENT_CENTER,176,24,Color(n.color,minf(1,life*4)))
