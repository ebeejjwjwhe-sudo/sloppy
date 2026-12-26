class_name TdCellar
extends RefCounted
## KAÇAK BODRUM: ısırıkla yıkılan eski kat ölmez, kulenin altına kök olur. Prompt önce buradan geçer ve büyüyerek girer.
## Destek katı işinin %30'unu yapar; vuran vurmaz, yalnız "ben de varım" der.
## Kule iki kata inince kökler bir kez yukarı çıkar: TERS KULE. "Zemin Etüdü: Aşağısı Boş" kartı açar (etki: bodrum).

const Act := TdFloorData.Act
const ROOM := 3
## Bir katın kök tutması için ayakta geçirmesi gereken dalga.
const OLD := 2
const GROW := 0.10
const SHARE := 0.3
const RISE_AT := 2
const RISE_HP := 0.4
const SAY := ["BEN DE VARIM!", "BURASI RUTUBETLİ", "KİRA YOK DEDİLER", "KOMBİ BURADA"]

var game: TdGame
## Üstten alta: {data, level, count, swing}
var roots: Array[Dictionary] = []
var risen := false


func reset() -> void:
	roots.clear()
	risen = false


## Yıkılan kat bodruma iner. Doluysa en zayıf kökün yerini alır.
func bury(floor_: TdFloor) -> bool:
	if not game.has_cellar() or floor_.waves < OLD:
		return false
	if roots.size() >= ROOM:
		var weak := roots[0]
		for root in roots:
			if root.level < weak.level:
				weak = root
		if weak.level > floor_.level:
			return false
		roots.erase(weak)
	roots.append({"data": floor_.data, "level": floor_.level, "count": 0, "swing": 1.0})
	game.puff(Vector2(TdGame.CENTER, TdGame.GROUND + 4), "BODRUMA İNDİ: PROMPT +%%%d" % roundi(100.0 * (pow(1.0 + GROW, roots.size()) - 1.0)), RetroUI.ACCENT_AMBER, 1.4)
	game.run["kok"] = int(game.run.get("kok", 0)) + 1
	game.cue("bodrum")
	if game.run.kok == 1:
		game.said.emit("", "%s bodruma taşındı. Prompt artık oradan geçip büyüyerek çıkıyor. Tapusu yok." % floor_.data.title)
	return true


## Kule çok alçaldıysa kökler yukarı çıkar, turda bir kez.
func rise() -> bool:
	if risen or roots.is_empty() or game.floors.size() > RISE_AT:
		return false
	risen = true
	var up := roots.duplicate()
	roots.clear()
	for root: Dictionary in up:
		var before := game.floors.size()
		game.insert(0, root.data, root.level)
		if game.floors.size() > before:
			game.floors[0].hp = game.floors[0].max_hp * RISE_HP
	game.puff(Vector2(TdGame.CENTER, 120), "TERS KULE! BODRUM YUKARI ÇIKTI", RetroUI.ACCENT_GREEN, 1.8)
	game.shake(7.0, 0.4)
	game.cue("devril_dip")
	return true


## Prompt en dipten girer. Oyunun kendi hesabı (TdChain.power_of) ile aynı sırayı izler.
func prime(pulse: Dictionary) -> void:
	for i in range(roots.size() - 1, -1, -1):
		var root := roots[i]
		var who: TdFloorData = root.data
		root.count += 1
		root.swing = 1.0
		var gang := gang_of(root)
		match who.act:
			Act.TEA:
				var gain := maxf(pulse.brew, who.power * gang * game.progress.mult("cay"))
				pulse.charge *= (1.0 + gain) / (1.0 + pulse.brew)
				pulse.brew = gain
			Act.TOKEN:
				pulse.charge += game.base_charge() * who.power * gang * (game.click_share() if pulse.hand else 1.0)
			Act.PRAISE:
				pulse.boost = maxf(pulse.boost, 1.0 + who.power * gang)
			Act.AGAIN:
				if randf() < SHARE:
					pulse.again = maxi(pulse.again, 1)
			Act.WALL:
				if not game.floors.is_empty():
					var above := game.floors[0]
					above.hp = minf(above.max_hp, above.hp + above.max_hp * who.power * gang)
			Act.FILTER:
				if root.count % 17 == 0 and not pulse.hand and not game.floors.is_empty():
					game.matter.shield(game.floors[0], 1)
			_:
				if not pulse.hand and root.count % 12 == 1:
					game.puff(spot(i) + Vector2(0, 2), SAY[(root.count / 12 + i) % SAY.size()], Color("d9c6ff"), 0.9)
		pulse.charge *= 1.0 + GROW
	pulse.wait += TdGame.STEP * roots.size()


func gang_of(root: Dictionary) -> float:
	var who: TdFloorData = root.data
	return SHARE * (1.0 + TdFloor.LEVEL_SOFT * (int(root.level) - 1)) * (game.progress.mult("slop_guc") if who.is_slop() else 1.0)


func spot(i: int) -> Vector2:
	return Vector2(TdGame.CENTER + [0.0, -46.0, 46.0][i], TdGame.GROUND + 1.0)


func tick(delta: float) -> void:
	for root in roots:
		root.swing = maxf(0.0, root.swing - delta * 4.0)


# Kökler baş aşağı durur: toprağın üstünde yalnız on sekiz piksel yer vardır, o yüzden yan yana sarkarlar.
func draw(canvas: Node2D, clock: float) -> void:
	for i in roots.size():
		var root := roots[i]
		var at := spot(i)
		canvas.draw_rect(Rect2(at + Vector2(-21, 0), Vector2(42, 17)), Color("1a1020"))
		if i > 0:
			canvas.draw_line(at + Vector2(0, 5), spot(0) + Vector2(0, 5), RetroUI.INK_BLACK, 6.0)
			canvas.draw_line(at + Vector2(0, 5), spot(0) + Vector2(0, 5), Color("ffb53a") if root.swing > 0.3 else Color("6b4a34"), 3.0)
	for i in roots.size():
		var root := roots[i]
		canvas.draw_set_transform(spot(i), 0.06 * sin(clock * 2.0 + i), Vector2(0.72, -0.72 - 0.1 * root.swing))
		TdFloor.stamp(canvas, root.data, root.level, 0, 1.0, Color(0.72, 0.66, 0.85).lerp(Color(1.4, 1.2, 0.8), root.swing))
	canvas.draw_set_transform(Vector2.ZERO)
