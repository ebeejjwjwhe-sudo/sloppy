extends Control
## Kayan dokuma. Hamle kararı ana sahnede, bu düğüm yalnız görüntü ve girişle ilgilenir.
signal pull(axis: int, line: int, dir: int)

const P := preload("res://palette.gd")
const Art := preload("res://actors.gd")
const NONE := Vector3i(-1,-1,0)
const FIELD := Rect2(86,154,728,416)
const STEP := 104
const SLIDE := 0.18
const END := 0.42
const FOES := ["bug","heavy","boss"]
const Rules = preload("res://rules.gd")
var r: Rules
var hover := NONE
var _action := NONE
var _drag := -1
var _start := Vector2.ZERO
var _age := END
var _time := 0.0
var _old_tiles: Array[bool] = []
var _old_marks: Array[int] = []
var _old_kinds: Array[int] = []
var _old_hero := -1
var _old_key := -1
var _night := P.BG.darkened(0.67)
var _rim := P.PANEL.lerp(P.BLUE,0.26)
var _aqua := P.BLUE.lerp(P.MINT,0.47).lightened(0.23)
var _violet := P.BLUE.lerp(P.RED,0.44).lightened(0.21)

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE

func busy() -> bool:
	return _age < END

func _center(i: int) -> Vector2:
	return Vector2(138 + (i % 7)*STEP, 206 + floori(i/7.0)*STEP)

func _button(axis: int, line: int, dir: int) -> Rect2:
	if axis == 0:
		return Rect2(424 + 398*dir,168 + STEP*line,52,76)
	return Rect2(100 + STEP*line,94 + 242*(dir+1),76,52)

func _aim(p: Vector2) -> Vector3i:
	if _drag >= 0:
		var d := p - _start
		if maxf(absf(d.x),absf(d.y)) < 16:
			return NONE
		if absf(d.x) >= absf(d.y):
			return Vector3i(0,floori(_drag/7.0),signf(d.x))
		return Vector3i(1,_drag%7,signf(d.y))
	for axis in 2:
		for line in (4 if axis == 0 else 7):
			for dir: int in [-1,1]:
				if _button(axis,line,dir).has_point(p):
					return Vector3i(axis,line,dir)
	return NONE

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or r == null or r.state != "play" or busy():
		return
	if not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
	if event.pressed:
		_drag = -1
		if FIELD.has_point(p):
			_start = p
			_drag = floori((p.x-86)/STEP) + 7*floori((p.y-154)/STEP)
			get_viewport().set_input_as_handled()
			return
	elif _drag < 0:
		return
	var move := _aim(p)
	_drag = -1
	if move == NONE:
		return
	get_viewport().set_input_as_handled()
	_old_tiles.assign(r.tiles)
	_old_marks.assign(r.marks)
	_old_kinds.assign(r.kinds)
	_old_hero = r.hero
	_old_key = r.seal
	_action = move
	_age = 0
	hover = NONE
	pull.emit(move.x,move.y,move.z)

func _process(delta: float) -> void:
	_time += delta
	_age = minf(END,_age+delta)
	if r == null or r.state != "play" or busy() or not is_visible_in_tree():
		_drag = -1
		hover = NONE
	else:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_drag = -1
		hover = _aim(get_local_mouse_position())
	queue_redraw()

func _box(p: Vector2, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(p.round(),Vector2(w,h)),color)

func _cut(rect: Rect2, color: Color, edge: int = 4) -> void:
	_box(rect.position+Vector2(edge,0),rect.size.x-2*edge,rect.size.y,color)
	_box(rect.position+Vector2(0,edge),edge,rect.size.y-2*edge,color)
	_box(rect.end-Vector2(edge,rect.size.y-edge),edge,rect.size.y-2*edge,color)

func _chevron(p: Vector2, dir: Vector2, color: Color, unit: int) -> void:
	for k in range(-2,3):
		var c := p + (dir*(1-absi(k))+dir.orthogonal()*k)*unit
		_box(c-Vector2.ONE*unit*0.5,unit,unit,color)

func _handle(axis: int, line: int, dir: int, move: Vector3i) -> void:
	var b := _button(axis,line,dir)
	var delta_line := r.shift(axis,move.y,move.z,line) if move.x == axis else 0
	var hot := signi(delta_line) == dir
	var along := delta_line != 0
	var tint := _aqua if axis == 0 else _violet.lightened(0.24)
	var arrow := Vector2(dir,0) if axis == 0 else Vector2(0,dir)
	_cut(b,_night,8)
	b.size.y -= 5
	if hot:
		b.position.y += 3
	_cut(b,P.GOLD if hot else tint.darkened(0.35 if along else 0.58),8)
	_cut(b.grow(-3),P.GOLD if hot else P.PANEL.lerp(tint,0.25 if along else 0.12),6)
	_box(b.position+Vector2(9,0),b.size.x-18,3,P.INK if hot else tint.darkened(0.23))
	var c := b.get_center()
	for sign_side: int in [-1,1]:
		var pin := c+arrow.orthogonal()*sign_side*26
		_box(pin-Vector2(2,2),4,4,P.PANEL if hot else tint.darkened(0.38))
	if hot:
		c += arrow*roundf(sin(_time*12)*3)
	_chevron(c+Vector2(0,3),arrow,P.GOLD.darkened(0.24) if hot else _night,6)
	_chevron(c,arrow,P.BG if hot else tint,6)

func _hole(c: Vector2, i: int) -> void:
	_cut(Rect2(c-Vector2(50,50),Vector2(100,100)),_rim.darkened(0.53))
	_cut(Rect2(c-Vector2(48,48),Vector2(96,96)),_night.darkened(0.44))
	for k in 8:
		var p := c+Vector2(-41+11*k,-48)
		_box(p,5,3+(i+k*3)%7,_rim.darkened(0.3))
		_box(p+Vector2(2,89),5,7,_rim.darkened(0.52))
	for k in 5:
		var dust := c+Vector2((i*31+k*13)%68-34,fposmod(_time*17+k*19+i*11,66)-33)
		_box(dust,2,2,_violet.darkened(0.4))
	for k in 2:
		_chevron(c+Vector2(0,13*k-6+roundf(3*sin(_time*3+i))),Vector2.DOWN,_violet.darkened(0.23+k*0.26),4)

func _cloth(c: Vector2, i: int, active: bool) -> void:
	var odd := i%2 == 1
	var yarn := _violet if odd else _aqua
	var thread := P.GOLD if active else yarn
	var face := P.PANEL.lerp(yarn,0.46 if odd else 0.36)
	var p := c - Vector2(50,51)
	var top := Rect2(p,Vector2(100,93))
	_cut(Rect2(p+Vector2(0,8),top.size),face.darkened(0.55))
	for k in 10:
		_box(p+Vector2(5+k*9,89),5,8+(k+i)%4,yarn.darkened(0.5))
	_cut(top,thread.darkened(0.24))
	_cut(top.grow(-3),face)
	_box(p+Vector2(5,0),90,3,thread)
	# Küçük atkı ipleri, köşe düğümleri ve baklava deseni.
	for j in 8:
		var row := p+Vector2(7,11+10*j)
		_box(row,86,3,face.darkened(0.09))
		for k in 4:
			_box(row+Vector2((j%2)*8+20*k,3),10,2,face.lightened(0.038))
	for side: int in [-1,1]:
		for k in 7:
			var u := k*11-34
			_box(c+Vector2(u,40*side-6),6,3,thread)
			_box(c+Vector2(43*side-2,u-7),3,6,thread)
		for k in range(-4,5):
			_box(c+Vector2(k*6-3,side*(5-absi(k))*5-7),6,5,face.lerp(yarn,0.34))
		for y: int in [-1,1]:
			_box(c+Vector2(43*side-3,40*y-8),6,6,thread.lightened(0.24))
	_box(c-Vector2(5,10),10,10,face.lerp(yarn,0.45))

func _target(c: Vector2, falls: bool) -> void:
	var tint := P.MINT if falls else P.RED.lightened(0.14)
	for x: int in [-1,1]:
		for y: int in [-1,1]:
			_box(c+Vector2(x*36-10,y*41-3),20,5,tint)
			_box(c+Vector2(x*43-2,y*34-3),5,19,tint)
	if falls:
		_chevron(c+Vector2(0,33+sin(_time*8)*2),Vector2.DOWN,tint,4)

func _next(i: int, move: Vector3i) -> int:
	if move == NONE:
		return i
	return r.offset(i,move.x,move.y,move.z)

func _draw() -> void:
	if r == null or r.tiles.size() != 28:
		return
	var move := _action if busy() else hover
	var travel := 1.0-pow(1.0-minf(_age/SLIDE,1.0),3)
	var fall := clampf((_age-SLIDE)/(END-SLIDE),0.0,1.0)
	var tiles: Array = _old_tiles if busy() else r.tiles
	var marks: Array = _old_marks if busy() else r.marks
	var kinds: Array = _old_kinds if busy() else r.kinds
	var hero: int = _old_hero if busy() else r.hero
	var key: int = _old_key if busy() else r.seal
	var dest := _next(hero,move)
	var hero_pos := _center(dest)
	var hero_scale := 1.0
	_cut(FIELD.grow(7),_rim,8)
	_cut(FIELD.grow(4),_night,6)
	for i in 28:
		var j := _next(i,move)
		var c := _center(j)
		var zoom := 1.0
		if i != j and travel < 1:
			var start := _center(i)
			if start.distance_to(c) > STEP * 2:
				# Kenardan çıkan parça öbür uçta açılır.
				zoom = absf(2*travel-1)
				if travel < 0.5:
					c = start
			else:
				c = start.lerp(c,travel).round()
		if i == hero:
			hero_pos = c
			hero_scale = zoom
		if zoom < 0.04:
			continue
		if zoom < 1:
			draw_set_transform(c*(1-zoom),0,Vector2.ONE*zoom)
		if tiles[i]:
			_cloth(c,j,i!=j)
		else:
			_hole(c,j)
		if zoom < 1:
			draw_set_transform(Vector2.ZERO)
		if i != j:
			var amount := r.shift(move.x,move.y,move.z,i/7 if move.x == 0 else i%7)
			var arrow := Vector2(signi(amount),0) if move.x == 0 else Vector2(0,signi(amount))
			_chevron(c+Vector2(0,32),arrow,P.GOLD,3)
			if absi(amount) == 2:
				_chevron(c+Vector2(0,32)+arrow*10,arrow,P.GOLD,3)
		if r.puzzle and not busy() and tiles[i] != r.goal[j]:
			draw_rect(Rect2(c-Vector2(46,46),Vector2(92,92)),P.GOLD,false,3)
	if key >= 0:
		var crowded := key==dest or marks.has(key)
		var kp := _center(key) + (Vector2(27,23) if crowded else Vector2.ZERO)
		var amount := 1.0-fall if busy() and key != r.seal else 1.0
		if amount > 0.12:
			Art.paint(self,"key",kp,(34 if crowded else 52)*amount,_time)
	if marks.has(dest):
		hero_pos += Vector2(-20,18)
	elif key == dest:
		hero_pos += Vector2(-12,-11)
	if hero_scale > 0.08 and not r.puzzle:
		Art.paint(self,"hero",hero_pos,(48 if marks.has(dest) else 62)*hero_scale,_time)
	for n in marks.size():
		var i: int = marks[n]
		var center := _center(i)
		var kind: int = kinds[n]
		var source := _next(i,Vector3i(move.x,move.y,-move.z))
		var drops := not bool(tiles[source])
		var crowded := dest==i or key==i
		var pos := center+Vector2(15 if dest==i else -10,-21) if crowded else center
		var size_px := 44.0 if crowded else 56.0+6*kind
		if busy() and fall > 0:
			if drops:
				pos += Vector2.DOWN*30*fall*fall
				size_px *= 1-fall
			else:
				pos.y -= 18*sin(fall*PI)
				size_px *= 1-fall*fall
			for k in 9:
				var bit := Vector2.RIGHT.rotated(k*TAU/9)*(14+fall*34)
				_box(center+bit,4,4,Color(P.MINT if drops else P.RED,1-fall))
		else:
			_target(center,drops and move!=NONE)
		if size_px > 7:
			Art.paint(self,FOES[kind],pos,size_px,_time)
	for axis in 2:
		for line in (4 if axis == 0 else 7):
			for dir: int in [-1,1]:
				_handle(axis,line,dir,move)
