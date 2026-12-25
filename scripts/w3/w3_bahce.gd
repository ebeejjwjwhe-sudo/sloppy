class_name W3Bahce
extends W3Room
## Pencere Bahçesi: her saksıda bir pencere büyür. Erken kesersen ucuz, beklersen değerli, çok beklersen patlar.

const POTS := [210.0, 300.0, 390.0, 255.0, 345.0, 435.0, 172.0]

## Saksıdaki pencere ve yeni tohuma kalan süre.
var pots: Array[Dictionary] = []


func _furnish() -> void:
	for d: float in POTS:
		pots.append({"x": data.inward(d), "crop": null, "wait": randf_range(0.0, 1.2)})


func ledges() -> Array[Rect2]:
	return [Rect2(data.inward(322.0) - 34.0, data.floor_y() - 54.0, 68.0, 6.0)]


func pot_count() -> int:
	return mini(POTS.size(), 3 + game.progress.board_level("bahce", 0))


func _spawn(delta: float) -> void:
	for i in pot_count():
		var pot := pots[i]
		if pot.crop != null and is_instance_valid(pot.crop) and not pot.crop.gone and not pot.crop.loose:
			continue
		pot.crop = null
		pot.wait -= delta
		if pot.wait <= 0.0:
			pot.wait = randf_range(0.7, 1.4)
			var roll := randf()
			var kind := "virus" if roll < 0.16 else ("yalniz" if roll < 0.42 else "tebrik")
			pot.crop = add_prey(kind, Vector2(pot.x, data.floor_y() - 20.0))


func tick(delta: float) -> void:
	super(delta)
	if not game.quiet:
		queue_redraw()


# Saksılar ve pencereye uzanan saplar.
func _draw() -> void:
	for i in pot_count():
		var foot := Vector2(pots[i].x, data.floor_y())
		var crop: Variant = pots[i].crop
		if crop != null and is_instance_valid(crop) and not crop.gone and not crop.loose:
			draw_line(foot - Vector2(0, 26), crop.center(), Color("3f8a3a"), 3.0)
		W3Art.stamp(self, "saksi", i % 2, foot - Vector2(0, 15))
