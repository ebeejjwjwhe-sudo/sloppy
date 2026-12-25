extends Control
# Bittekin, Halis ve geçiş filmlerini beklemeden görüntüler:
#   res://tools/film_shots.tscn -- <klasor> <film,film | hepsi> [oran,oran,oran]
# Her plan verilen oranlarda (0..1) durdurulur. Ad: film_plan_oran.png. "sure" yazılırsa kare süreleri ölçülür.


func _ready() -> void:
	size = Vector2(640, 360)
	var args := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(args[0])
	var source := load("res://scripts/bridge_film.gd") as GDScript
	if source == null or not source.can_instantiate():
		get_tree().quit(1)
		return
	var film: Control = source.new()
	add_child(film)
	film.set_process(false)
	film.show()
	film.playing = true
	var wanted := args[1].split(",")
	if args[1] == "hepsi":
		wanted = PackedStringArray(film.FILMS.keys() + film.FILMS_2.keys() + film.OWN.keys() + film.LINKS.keys())
	var spots := (args[2] if args.size() > 2 else "0.18,0.55,0.86").split_floats(",")
	var slow := 0.0
	for id in wanted:
		var data: Dictionary = film._film_data(id)
		film._title = data.title
		var shots: Array = [["title", film.TITLE_TIME, ""]] + (data.shots as Array)
		for i in shots.size():
			if i == 0 and id != wanted[0]:
				continue
			film._shot = i
			film._scene = shots[i][0]
			film._length = shots[i][1]
			film._caption = shots[i][2]
			film._kind = shots[i][3] if shots[i].size() > 3 else ""
			for part in spots:
				film._t = film._length * part
				film.queue_redraw()
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/%s_%d_%02d.png" % [args[0], id, i, int(part * 100)])
			var clock := Time.get_ticks_usec()
			for k in 5:
				film.queue_redraw()
				await RenderingServer.frame_post_draw
			var spent := (Time.get_ticks_usec() - clock) / 5000.0
			slow = maxf(slow, spent)
			if spent > 14.0:
				print("%s/%s kare %.1f ms" % [id, film._scene, spent])
	print("bitti, en yavaş kare %.1f ms" % slow)
	get_tree().quit()
