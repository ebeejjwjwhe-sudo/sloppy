extends Node
## Bütün betikleri derler, bozuk olanı yazar ve hemen kapanır (birkaç saniye). Uzun testten önce çalıştır:
##   Godot --headless --path . res://tools/derle.tscn


func _ready() -> void:
	var bad := 0
	for root: String in ["res://scripts", "res://tools"]:
		bad += _folder(root)
	print("DERLEME: %d bozuk" % bad)
	get_tree().quit(int(bad > 0))


func _folder(path: String) -> int:
	var bad := 0
	for file in DirAccess.get_files_at(path):
		if file.ends_with(".gd"):
			var script := load(path + "/" + file) as GDScript
			if script == null or not script.can_instantiate() and not script.is_abstract():
				print("BOZUK ", path + "/" + file)
				bad += 1
	for folder in DirAccess.get_directories_at(path):
		bad += _folder(path + "/" + folder)
	return bad
