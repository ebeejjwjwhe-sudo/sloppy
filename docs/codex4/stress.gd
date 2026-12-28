extends SceneTree

const Rules := preload("res://rules.gd")

func _initialize() -> void:
	var wins := 0
	for run in 800:
		seed(run)
		var game := Rules.new()
		if not _play(game):
			printerr("Hata: koşu %d, adım %d" % [run, game.steps])
			quit(1)
			return
		wins += int(game.won)
		var town := game.town.duplicate()
		var coins := game.coins
		game.restart()
		if game.town != town or game.coins != coins or game.hp != Rules.MAX_HP \
				or game.running or game.done() or game.picking or game.burst_ready \
				or game.steps + game.stage + game.energy + game.shield != 0 \
				or not game.relics.is_empty() or game.stock.max() != 0:
			printerr("Yeniden başlama hatası: ", run)
			quit(1)
			return
	print("800 koşu, %d zafer, %d yenilgi" % [wins, 800 - wins])
	quit(int(wins == 0 or wins == 800))

func _play(g: Rules) -> bool:
	for turn in 500:
		var before := g.steps
		if g.picking or g.done():
			if g.running:
				return false
			var tiles := g.up.duplicate()
			g.flip(0)
			g.pick(-1)
			g.pick(3)
			g.step()
			if g.steps != before or g.up != tiles or g.running:
				return false
			if g.done():
				return true
			g.pick(randi_range(0, 2))
			if not g.running or g.picking:
				return false
		g.running = false
		g.step()
		if g.steps != before:
			return false
		g.running = true
		g.flip(randi_range(-2, 7))
		g.clip(randi_range(-2, 7))
		if g.clips.size() > 2:
			return false
		g.build(randi_range(-1, 3))
		if randf() < 0.55:
			g.burst()
		g.step()
		if g.steps != before + 1 or g.hp < 0 or g.hp > Rules.MAX_HP \
				or g.energy < 0 or g.energy > 100 or g.coins < 0 \
				or g.shield < 0 or g.shield > Rules.SHIELD_CAP:
			return false
	return false
