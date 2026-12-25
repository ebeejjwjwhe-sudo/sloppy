class_name W3Menus
extends RefCounted
## World 3'ün pencerelerini kurar. Ayarlar ve imleç öbür dünyalarla aynı pencerelerdir.


static func build(game: W3Game) -> void:
	for part: Array in [["hud", 3], ["notebook", 9], ["tree", 8], ["guide", 6]]:
		var layer: CanvasLayer = load("res://scripts/w3/w3_%s_ui.gd" % part[0]).new()
		layer.name = str(part[0]).capitalize()
		layer.set("game", game)
		layer.layer = part[1]
		game.add_child(layer)
	var home := preload("res://scripts/td/td_home.gd").new()
	var admin := preload("res://scripts/w3/w3_admin_ui.gd").new()
	admin.game = game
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
	for node: CanvasLayer in [home, admin, cursor, pause, crt]:
		game.add_child(node)