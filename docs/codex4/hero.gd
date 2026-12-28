extends RefCounted

const PAINT := {
	"x": Color("#160f2c"), "n": Color("#30274e"), "b": Color("#485384"),
	"s": Color("#809cc3"), "i": Color("#bdf4f5"), "w": Color("#fffceb"),
	"m": Color("#84ffdf"), "t": Color("#21ceba"), "e": Color("#138891"),
	"f": Color("#1d506b"), "p": Color("#ffa276"), "r": Color("#ff3949"),
	"d": Color("#be174a"), "v": Color("#701742"), "a": Color("#853849"),
	"o": Color("#d57431"), "g": Color("#ffbd40"), "y": Color("#fff291"),
}

const HEAD := [
	".xxxxxxxxxxxxxxxx..",
	"xibbxiiiiiiiiixiwx.",
	"xsbnswwwwxxiissbswx",
	"xbbnsiiiixxiissbsix",
	"xbnnsiiiixxiissbbix",
	"xbnnxsssssssssxnbix",
	"xbnnnxxxxxxxxxnnbix",
	"xnnnbbbbbbbbbbbbsix",
	"xnnnxxxxxxxxxxxxxbx",
	"xnnbxnnnxxxxxxxxxnx",
	"xnnbxnxxxxxxxxxxxnx",
	"xnnbxxxwwxxxxwwxxnx",
	"xnnbxxxwwxxxxwwxxnx",
	"xnbbxxxmmxxxxmmxxnx",
	"xnnnxexxxxxxxxxxenx",
	"xngnnxxxxxxxxxxxxgx",
	".xxxxxxxxxxxxxxxxx.",
]
const COAT := [
	"..xxxxxxxxxxxxxx.",
	".xprrrrpppppprrrx",
	"xrrddrrrrrrrrdddx",
	"xddrvvddddddvvvx.",
	"xvvxxrvvvvvvxgx..",
	".xxmtxxxxxxxygox.",
	".xteetxbiwsbxoxx.",
	".xefetxbsisbxex..",
	"xxfffxnbbsbnxtex.",
	"xnnsnxaaxxxaaoox.",
	"xbsisxnogygonxxx.",
	"xbbssxaaogoxnmex.",
	".xnnbxteffexxtex.",
	"..xxxxefnnnbnxxx.",
	"....xxxxxxxxx....",
]
const BOOT := [
	".xxxxxx..",
	"xsiwwwix.",
	"xnbsssbx.",
	".xnogox..",
	".xnbsbxx.",
	".xnbbsiix",
	"xnnnbbbbx",
	"xxxxxxxxx",
]
const GLOVE := [
	".xxxxx.",
	"xsiwiix",
	"xbsissx",
	"xnbbbbx",
	".xnnnx.",
	"..xxx..",
]
const GUARD := [
	"....xxx..",
	"....xygx.",
	"....xgox.",
	"....xgox.",
	"xxxxyggxx",
	"xooogmygx",
	"xxxxogoxx",
	"....xgox.",
	"....xogx.",
	"....xgyx.",
	"....xxx..",
]


static func _tile(c: CanvasItem, at: Vector2, rows: Array, ink: Dictionary) -> void:
	for j in rows.size():
		var row: String = rows[j]
		var i := 0
		while i < row.length():
			var k := i + 1
			while k < row.length() and row[k] == row[i]:
				k += 1
			if row[i] != ".":
				c.draw_rect(Rect2(at + Vector2(i, j) * 3, Vector2((k-i)*3, 3)), ink[row[i]])
			i = k


static func _strip(c: CanvasItem, at: Vector2, stripe: String, ink: Dictionary) -> void:
	for i in stripe.length():
		c.draw_rect(Rect2(at + Vector2(0, i * 3), Vector2(3, 3)), ink[stripe[i]])


static func paint(c: CanvasItem, feet: Vector2, t: float, swing: float, hurt: float, walking: bool) -> void:
	var ink := PAINT.duplicate()
	if hurt > 0.0:
		for key in ink:
			var tone: Color = ink[key]
			ink[key] = tone.lerp(Color.WHITE, hurt)
	var phase := t * 11.0
	var step := cos(phase) if walking else 0.0
	var lift := sin(phase) if walking else 0.0
	var bob := 1.6 * step * step if walking else 0.65 * sin(3.7 * t)
	var root := feet.round()
	var chest := root + Vector2(roundf(swing * 4 - hurt * 2), roundf(swing * 2 - bob)) * 3

	# Çift katlı pelerinin ucu adımların biraz gerisinden gelir.
	for i in 17:
		var fold := sin(t * 7 - i * 0.57)
		var edge := -6 - i - roundi(fold * i * 0.16) - roundi(swing * i * 0.25)
		var width := mini(17, 8 + i)
		var stripe := "xmttteeffeeeffffx".left(width - 1) + "x"
		if i == 15:
			stripe = "xtmmmmttttteeefxx"
		elif i == 16:
			stripe = "xxxxxxxxxxxxxxxx"
		_tile(c, chest + Vector2(edge, -22 + i) * 3, [stripe], ink)

	# İki farklı uzunlukta atkı ucu.
	for j in 2:
		for i in (15 if j == 0 else 23):
			var wave := sin(i * 0.37 - t * 7 + j) * i * 0.13
			var y := -23.0 + (0.19 if j == 0 else -0.34) * i + wave
			var stripe := "xdvvx" if j == 0 else "xprrrdx"
			if i >= (12 if j == 0 else 19):
				stripe = "xdx" if j == 0 else "xprdx"
			if i == (14 if j == 0 else 22):
				stripe = "xxx"
			_strip(c, chest + Vector2(-6 - i, roundf(y)) * 3, stripe, ink)

	for side in [1, -1]:
		var foot := root + Vector2(roundf(side * (3 + step * 4.4 + swing * 3)), -roundf(maxf(0, side * lift) * 3)) * 3
		for i in 6:
			var knee := (chest + Vector2(side * 6, -31)).lerp(foot - Vector2(0, 15), i * 0.2)
			_tile(c, knee.round() - Vector2(9, 3), ["xnnbbx", "xnnbbx"], ink)
		_tile(c, foot - Vector2(12, 24), BOOT, ink)

	var face := chest + Vector2(-24 + 3 * roundf(swing), -114)
	_tile(c, face, HEAD, ink)
	if fmod(t, 3.8) > 3.69:
		_tile(c, face + Vector2(21, 33), ["xxxxxxxx", "mmxxxxmm", "xxxxxxxx"], ink)
	_tile(c, chest + Vector2(-24, -69), COAT, ink)

	var hand := chest + Vector2(8 + roundf(swing * 6 - step * (1.0 - swing)), -13 - roundf(swing * 4 + sin(t * 5))) * 3
	for i in 6:
		var arm := (chest + Vector2(13, -44)).lerp(hand, i * 0.2)
		_strip(c, arm.round() - Vector2(0, 6), "xisbnx", ink)
		_strip(c, arm.round() - Vector2(3, 6), "xisbnx", ink)

	# Kılıç birer piksel sütunla döner. Uç ileri çıktıkça eğim azalır.
	var length := 12 + roundi(6 * swing)
	for i in length:
		var h := roundf((1.0 - swing) * (i + 1) * (1.14 + sin(t * 4) * 0.07))
		var steel := "xwisbx" if i % 7 > 1 else "xwwiix"
		if i >= length - 3:
			steel = ["xwibx", "xwix", "xxx"][i + 3 - length]
		_strip(c, hand + Vector2(5 + i, -3 - h) * 3, steel, ink)
	_tile(c, hand + Vector2(-6, -15), GUARD, ink)
	_tile(c, hand + Vector2(-12, -6), GLOVE, ink)
