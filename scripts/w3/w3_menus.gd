class_name W3Menus
extends RefCounted
## World 3'ün pencerelerini kurar. Ayarlar ve imleç öbür dünyalarla aynı pencerelerdir.


static func build(game: W3Game) -> void:
	for part: Array in [["hud", 3], ["katalog", 9], ["tezgah", 9], ["tree", 8], ["guide", 6], ["gardirop", 10], ["baki", 11], ["ders", 12], ["tanisma", 13], ["kat_ders", 5], ["goster", 5], ["secim", 9], ["sonuc", 9]]:
		var layer: CanvasLayer = load("res://scripts/w3/w3_%s_ui.gd" % part[0]).new()
		layer.name = str(part[0]).capitalize()
		layer.set("game", game)
		layer.layer = part[1]
		game.add_child(layer)
	var wardrobe := game.get_node("Gardirop") as W3GardiropUI
	wardrobe.set_choice(game.progress.skin, game.progress.trail)
	W3Skins.refresh(game)
	wardrobe.changed.connect(func(skin_id: String, trail_id: String) -> void:
		game.progress.skin = skin_id
		game.progress.trail = trail_id
		W3Skins.refresh(game)
		game.progress.save())
	var home := preload("res://scripts/td/td_home.gd").new()
	var admin := preload("res://scripts/w3/w3_admin_ui.gd").new()
	admin.game = game
	var trial := preload("res://scripts/w3/w3_dene_ui.gd").new()
	trial.game = game
	trial.name = "Dene"
	var cursor := preload("res://scripts/glove_cursor.gd").new()
	cursor.layer = 120
	cursor.process_mode = Node.PROCESS_MODE_ALWAYS
	var pause := preload("res://scripts/w3/w3_pause_ui.gd").new()
	pause.layer = 95
	pause.process_mode = Node.PROCESS_MODE_ALWAYS
	pause.main_menu = home
	pause.cursor = cursor
	pause.admin = admin
	pause.case_menu = home
	var crt := preload("res://scripts/crt_overlay.gd").new()
	crt.layer = 115
	# Görülen filmler ve Buldok'un söyledikleri yeniden oynar.
	var cinema := preload("res://scripts/replay_ui.gd").new()
	var guide := game.get_node("Guide")
	var tree := game.get_node("Tree")
	cinema.host = "BULDOK"
	cinema.talks = guide.heard
	cinema.replay = func(id: String) -> void:
		# Defter açıkken oyun durur, Buldok konuşamaz.
		if tree.visible:
			tree.toggle()
		guide.retell(id)
	cinema.busy = guide.busy
	for node: CanvasLayer in [home, admin, trial, cursor, pause, crt, cinema]:
		game.add_child(node)