extends Control
## Dokuma durduğunda kahramanın çevresinde kalan kısa iplikler.
const Board := preload("res://board.gd")
const P := preload("res://palette.gd")
const LIFE := 0.64

var _age := LIFE
var _origin := Vector2.ZERO
var _result := Vector3i.ZERO
var _freed := false
var _chain := 0
var _damaged := false

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size = Vector2(1280,720)
	set_process(false)

func strike(result: Vector3i, at: int, freed: bool, chain: int, damaged: bool) -> void:
	_origin = Board.FIELD.position + Vector2(at % 7, floori(at / 7.0)) * Board.STEP + Vector2.ONE * Board.STEP * 0.5
	_result = result
	_freed = freed
	_chain = chain
	_damaged = damaged
	_age = 0.0
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	_age += delta
	queue_redraw()
	if _age >= LIFE:
		set_process(false)

func _number(label: String, offset: Vector2, tint: Color, t: float) -> void:
	var font := ThemeDB.fallback_font
	var pos := (_origin + offset - Vector2(60,23*t)).round()
	var fade := 1.0 - smoothstep(0.55,1.0,t)
	draw_string_outline(font,pos,label,HORIZONTAL_ALIGNMENT_CENTER,120,19,5,Color(P.BG,fade))
	draw_string(font,pos,label,HORIZONTAL_ALIGNMENT_CENTER,120,19,Color(tint,fade))

func _draw() -> void:
	if _age >= LIFE:
		return
	var t := _age / LIFE
	var hit := maxf(0.0,1.0-_age/0.29)
	var thread := P.RED if _damaged else (P.MINT if _result.x > 0 else P.INK)
	if hit > 0.0:
		if _damaged:
			draw_rect(Board.FIELD,Color(P.RED,0.13*hit*hit))
			draw_rect(Board.FIELD,Color(P.RED,hit),false,4.0)
		# İki dikiş sırası dışarı doğru açılır.
		for side: int in [-1,1]:
			for row in 4:
				var p := _origin + Vector2(side*(45-17*hit*hit),row*11-18)
				draw_line(p.round(),p.round()+Vector2(-4*side,6),Color(thread,hit),3)
	if _result.z > 0:
		var spread := 1.0 - (1.0-t)*(1.0-t)*(1.0-t)
		for i in 10:
			var dir := Vector2.RIGHT.rotated(TAU*i/10)
			var p := (_origin + dir*(20+spread*(28+i%3*9)) + Vector2.DOWN*24*t*t).round()
			var glow := Color(P.GOLD,1.0-t*t)
			draw_line(p-Vector2(0,5),p+Vector2(0,5),glow,2)
			draw_line(p-Vector2(4,0),p+Vector2(4,0),glow,2)
			draw_rect(Rect2(p-Vector2.ONE,Vector2.ONE*2),Color(P.INK,glow.a))
	if _freed:
		# Birbirine dolanan iki lif ayrılıp gerilir.
		for side: int in [-1,1]:
			var points := PackedVector2Array()
			for i in 25:
				var u := i/24.0
				var wave := sin(TAU*(u*1.5-t))*13*(1-t)
				points.append((_origin + Vector2(side*(u*56+42*t),wave*side+22*t*t)).round())
			draw_polyline(points,Color(P.BLUE if side < 0 else P.INK,1-t*t),3)
	if _result.x > 0:
		var combo := "  ×%d" % _chain if _chain > 1 else ""
		_number("↓ %d" % _result.x + combo,Vector2(0,-28),P.GOLD if _chain > 1 else P.MINT,t)
	if _result.y != 0:
		_number("%+d" % (-_result.y),Vector2(0,58),P.RED.lightened(0.24) if _result.y > 0 else P.MINT,t)
