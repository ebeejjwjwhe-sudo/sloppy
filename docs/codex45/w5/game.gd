extends Control

const P := preload("res://palette.gd")
const R := preload("res://w5/rules.gd")
var r := R.new()
var clock := 0.0
var impact := 0.0
var sparks: Array[int] = []
var font := ThemeDB.fallback_font

func _process(delta: float) -> void:
	clock += delta
	impact = maxf(0, impact - delta)
	queue_redraw()

func box(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(x,y,w,h),c)

func label(x: float, y: float, w: float, s: String, size: int, c: Color) -> void:
	draw_string(font, Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER,w,size,c)

func arrow(row: int, dx: int) -> Rect2:
	var x := 87 if dx < 0 else 816
	if absi(dx) == 2:
		x += signi(dx)*51
	return Rect2(x,187+110*row,45,76)

func hover(pos: Vector2 = get_local_mouse_position()) -> Vector2i:
	if r.state == "play" and impact < 0.2:
		for row in 4:
			for dx: int in [-2,-1,1,2]:
				if absi(dx) == 2 and not r.perks.has(2):
					continue
				if arrow(row,dx).has_point(pos):
					return Vector2i(row,dx)
	return Vector2i(-1,0)

func choice(id: int) -> Rect2:
	return Rect2(320+330*id,365,310,100)

func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT or impact > 0.2:
		return
	var a := hover(event.position)
	if a.x >= 0:
		sparks.assign(r.marks)
		impact = 0.4
		r.pull(a.x,a.y)
	elif r.state == "pick":
		for id in 2:
			if choice(id).has_point(event.position):
				r.choose(id)
				break
	elif r.state in ["won","lost"] and Rect2(480,365,320,80).has_point(event.position):
		r = R.new()

func sprite(x: int,y: int,hero: bool) -> void:
	var c := P.MINT if hero else P.RED
	var art := [
		"..####..",".######.","##++++##","#..#..##","########",".######.","..#..#.."
	] if hero else [
		"#......#","##....##","########","#++##++#","########",".#....#."
	]
	for j in art.size():
		for i in 8:
			if art[j][i] != ".":
				box(x+5*i-20,y+j*5,5,5,P.INK if art[j][i] == "+" else c)
	if hero:
		box(x-24,y+22,30,6,P.GOLD)
		box(x-28,y+20+roundi(sin(clock*8)*3),10,6,P.GOLD)

func tile(i: int,a: Vector2i) -> void:
	var x := 151 + i%7*94
	var y := 168 + i/7*110
	var src := r.offset(i,a.x,-a.y)
	var marked := r.marks.has(i) and r.state == "play"
	var c := P.BLUE if a.x != i/7 else P.GOLD
	box(x,y+46,82,50,P.PANEL)
	if r.tiles[src]:
		box(x,y+46,82,40,c.darkened(0.55))
		box(x,y+46,82,28,c)
		for k in 6:
			box(x+4+k*13,y+77,7,10,c.darkened(0.25))
			box(x+4+k*13,y+52+(k%2)*9,7,4,c.lightened(0.25))
	else:
		label(x,y+77,82,"×",22,P.MUTED)

	if marked:
		var tint := P.RED if r.tiles[src] else P.MINT
		draw_rect(Rect2(x,y+43,82,47),tint,false,3)
		sprite(x+41,y-10+roundi(sin(clock*5+i)*3),false)
		for k in 2:
			var z := x+9+k*64
			box(z,y+20,4,17,tint)
			box(z-3,y+33,10,4,tint)
			box(z,y+37,4,4,tint)
	if src == r.hero and r.tiles[src]:
		sprite(x+41,y+23+roundi(sin(clock*4)*2),true)
	if impact > 0 and sparks.has(i):
		for k in 10:
			var dir := Vector2.RIGHT.rotated(k*TAU/10)
			var pos := Vector2(x+40,y+63)+dir*(0.4-impact)*150
			box(pos.x,pos.y,5,5,P.GOLD)

func _draw() -> void:
	box(0,60,1280,660,P.BG)
	var a := hover()
	label(35,114,490,"ODA %d / 4     ·     %s" % [r.room+1,r.NAMES[r.room]],26,P.INK)
	label(535,114,365,"DALGA  %d / %d" % [mini(r.wave+1,r.WAVES[r.room]),r.WAVES[r.room]],21,P.GOLD)
	for i in 28:
		tile(i,a)
	for row in 4:
		for dx: int in [-2,-1,1,2]:
			if absi(dx)==2 and not r.perks.has(2):
				continue
			var b := arrow(row,dx)
			var active := a == Vector2i(row,dx)
			draw_rect(b,P.GOLD if active else P.PANEL)
			if row == r.frayed:
				draw_rect(b,P.RED,false,3)
			label(b.position.x,b.position.y+47,45,("<" if dx<0 else ">").repeat(absi(dx)),21,P.BG if active else P.INK)
	box(934,86,316,592,P.PANEL)
	label(934,138,316,"KALAN ZEMİN",18,P.MUTED)
	label(934,195,316,"%02d / 24" % r.tiles.count(true),42,P.MINT)
	for i in 24:
		box(964+i%12*22,220+i/12*21,16,15,P.MINT if i<r.tiles.count(true) else P.BG)
	label(934,305,316,"BOŞLUK",19,P.GOLD)
	var lines := ["Okla halıyı çek.","Sen de kayarsın.","Kırmızılar düz iner.","Altlarına delik getir.","İsabet sana gelirse","%d kare söker." % (2 if r.perks.has(1) else 3)]
	if r.frayed >= 0:
		lines = ["Çektiğin sıra söküldü.","Kırmızı çerçeveli oka","tekrar basarsan","%d kare daha gider." % (1 if r.perks.has(1) else 2),"Başka sıra çekersen","eskisi düzelir."]
	for j in lines.size():
		label(934,341+j*31,316,lines[j],18,P.INK)
	label(934,552,316,"DÜŞEN   %02d" % r.score,19,P.RED)
	for k in r.perks.size():
		label(934,586+k*26,316,r.GIFTS[r.perks[k]],16,P.MINT)
	var msg := "Bir okun üzerine gel, sonucu gör."
	if a.x >= 0:
		var p := r.preview(a.x,a.y)
		msg = "%d düşer    /    %+d kare" % [p.x,-p.y] + ("    /    SANA İSABET" if p.z else "")
	elif r.last != "":
		msg = r.last
	label(35,660,875,msg,22,P.GOLD)
	if r.state == "play" or impact > 0.2:
		return
	box(0,60,1280,660,Color(P.BG,0.85))
	box(270,229,740,284,P.PANEL)
	var pick := r.state=="pick"
	var title := "ODA TEMİZ" if pick else ("HALI KURTULDU" if r.state=="won" else "ZEMİN BİTTİ")
	label(270,290,740,title,32,P.GOLD)
	label(270,331,740,"Bir ödül seç" if pick else "%d yaratık düştü" % r.score,20,P.INK)
	for id in (2 if pick else 1):
		var rect := choice(id) if pick else Rect2(480,365,320,80)
		draw_rect(rect,P.GOLD if rect.has_point(get_local_mouse_position()) else P.MINT)
		var t: String = ("YAMA" if id==0 else r.GIFTS[r.room]) if pick else "TEKRAR OYNA"
		label(rect.position.x,410,rect.size.x,t,21,P.BG)
		if pick:
			label(rect.position.x,440,310,"En çok 4 kare onar" if id==0 else r.DESCS[r.room],16,P.BG)

