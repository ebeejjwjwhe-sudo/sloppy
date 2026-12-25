extends Control
# Mürekkep parçalarını tek tek görüntüler:  res://tools/ink_shots.tscn -- <klasor> <yakinlik> <x,y> ad[+ad...] [ad+ad ...]
# "+" ile yazılanlar üst üste basılır; ad@x,y,zoom,aci ile yeri verilir.

const Ink := preload("res://scripts/bittekin_ink.gd")

var _now: PackedStringArray = []
var _zoom := 1.0
var _spot := Vector2(320, 180)


func _ready() -> void:
	size = Vector2(640, 360)
	var args := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(args[0])
	_zoom = float(args[1])
	var cut := args[2].split(",")
	_spot = Vector2(float(cut[0]), float(cut[1]))
	for i in range(3, args.size()):
		_now = args[i].split("+")
		queue_redraw()
		await get_tree().create_timer(0.15).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%02d.png" % [args[0], i - 2])
	get_tree().quit()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color("1c2733"))
	draw_circle(_spot, 250.0, Color("2c4356"))
	var base := Transform2D(0.0, Vector2.ONE * _zoom, 0.0, _spot)
	for word in _now:
		var half := word.split("@")
		var own := Transform2D.IDENTITY
		if half.size() > 1:
			var n := half[1].split_floats(",")
			own = Transform2D(n[3] if n.size() > 3 else 0.0, Vector2.ONE * (n[2] if n.size() > 2 else 1.0), 0.0, Vector2(n[0], n[1]))
		Ink.stamp(self, half[0], base * own)
