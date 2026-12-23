extends RefCounted
## Yetenek ikonlari. PNG'leri tools/build_icons.py uretir; dosya adi yetenek id'sidir.

const Art := preload("res://scripts/pixel_art.gd")
const FOLDER := "res://assets/sprites/upgrades/%s.png"


static func texture(key: String) -> Texture2D:
	var path := FOLDER % key
	return Art.texture(path if ResourceLoader.exists(path) else FOLDER % "unknown")
