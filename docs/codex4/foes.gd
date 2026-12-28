extends RefCounted

# Noktalar saydam. Dört ana ton, dört metal tonu, mühür ve ışıklar.
const KEYS := "#abcduvwxro!*"
const METAL := ["482349", "a3523c", "ffb43e", "fff4ae", "bb1747", "ff5452", "fff855", "ffffff"]
const HUES := [
	["602038","a63b2f","e57033","ffc457"],
	["273268","12638c","14b7be","84ffe3"],
	["352658","537c39","8cd832","ebff75"],
	["801855","db3175","ff74ac","ffcfda"],
	["342553","51488d","758ae3","94eafa"],
	["281e46","533570","7450a3","c393ee"],
]
const ART := [
[
"........w....w",
".......wxwwwwxv",
"....xwwvaaaaauvwwx",
"...xwvddddddccvwwwv",
"..xwvdccbcccbcvwccwv",
"..wwvcccbcccbbvwbccv",
"..wwvbbbabbbaavwbbav",
".xwwwwwwwwwwwwwwwwwwv",
".vvvvvvvvvvvvvvvvvvvu",
"..##xx########xx###a",
"..##o!!!###!!!oo###a",
"..#a#rro###orr##a##b",
"..#x##r#####r##x#a#b",
".wwwwwwwroorwwwwwwww",
".wvcbcbro*ooraawbcwv",
".wvbbbbrooooraawbawv",
".wvabaaarrrraauwabw",
".vwwwwwwrrwrwwwvwwv",
"..uvvvvvvvvvvvuvvu",
"....ba........ba",
"..ccba......ccba",
".cbbba.....cbbba",
],
[
"....ddc.........ddc",
"...dcbbc.......dcbba",
"...dca.bc.....dca.ca",
"...dc..bc....dca..ca",
"....cc.bca..dca..bca",
".....ccbcaddca..bca",
"......cdcddcccccba",
".....ddccdcaabbcaa",
"....dcbadca.cccbcc",
"...dcbadca..bcabcca",
"..dcbaddccccccaaaca",
"..dcadccbbbbbccdcca",
"..dca############ca",
"..bc##o########!#ba",
"..ab##!!o####!!!#ca",
"...bc##r######r#bca",
"....dcbbbbbbbbccba",
"...dcbccaaaadccbcc",
"..dca.abcccccba.abca",
".dca....aaaa......bcaa",
".wc.................wv",
".xwv................xwv",
"..vv.................vv",
],
[
"..........dcd",
"..........cba",
"...dd......c.....dd",
"..dccb.....c....dccb",
"...ba....ddcbb...ba",
".....bcddcccccccb",
"......dcccddcccbbc",
".....dcdccccccbcbbc",
".dc..dcbbccccccbbba..dc",
"dccbccca########abcbbccb",
".ba..bb#ro!!!!or#ba..ba",
".....cc#!!###!!!#ca",
".....bc#!!##*!!!#ba",
".....ab#ro!!!!or#ba",
"....ccbc########baac",
"..dc..abcccccbbba..dc",
".dccb...aaabaaab..dccb",
"..ba......bc..bc...ba",
".........bc....bc",
".......dccb....dccb",
"........ba......ba",
],
[
".............ddc",
"............d*cca",
"............dccba",
".............cba",
".......ddcc..cb",
".....dd*ccccccb",
"....d**cccccddcc",
"....ddccccccccccb",
"...dcccccccccbbcb",
"...dc#cccccc##bcb",
"...dc###bb###cbcb",
"...dc#!####!!#bccb",
"...bc#r####r##bcbc",
"..dccbbbcbcccccbbb",
"..dcb#######cccbbba",
"..cc##*#**##bcccbbba",
".dcb##ror##bccbccbcbb",
".dcbb###abcccbabcccbb",
"ddcbcccbaccbbbaabcccaa",
"cccbbbbbabbba..aabbbbba",
"bbaa..aaa..........aaa",
],
[
"....................x",
"...bcca.......bcca.xw",
"..cddccb.....cddccxw",
"..dcwbba.....dcwbxw",
"...caba.......baxw",
"....ddcccccccccxb",
"...ddcccccbcccwcb",
"...dcwcccbwbcccbba",
"...dcbwbcccbwbbbaa",
"...dcbb#####a####a",
"...dc###!!####!!#a",
"...bcb#o!##aa#!o#a",
".....abbbaawbaabb",
"..bccccbbbwabbccbcc",
".dcbbawccccccbcawcc",
".dcbaaabwbwbwbbaabb",
".bba...abbbcbba..aa",
".......bca..bca",
".......dca..dca",
"......cwcb..cwcb",
".....dccba.dccba",
".....bbba..bbba",
],
[
"...........o.....o.........o",
"...........wo...owo..o....ow",
"...........xwvvvxwwvowvvvxwv",
"..........xwwwwwwwwwwwwwwwwv",

"...........vccddcbbccccbbvu",
"..........vcccbbaaabbbbbaav",
".........vcca############av",
".........vba#o#######o!!#aw",
".........va##!!o###o!!!##aw",
"........vwa###or###roo##aawv",
".......xwwwwwwwwwwwwwwwwwvv",
"......xwvbbbbbaaabccbbbaavu",
".....xwbbxwwwaaabccwwwcbbvu",
"....xwvbaavvvabccwwvxvwcbvu",
"...xwvbaaxwwwabbcwvoxowbbvu",
"..xwwwwbaavvvbaabwvorowbavu",
".xwwvvwwbaaabbbbbwvvvwbbavu",
"xwwvccvvwvvbbbbbaabbbbaaavu",
"wwvccbbvvwwwwvvvvvvvvvvvwwv",
"vvbbbbbaavvvvwwwwwwwwwwwvvu",
"uuvvvvvvvvvvvvvvvvvvvvvvvuu",

"aaabbbbaaabbbbaaabbbbbbaaaa",
"aaa..aaaa..aaa....aaa..aaaa",
]
]

static func paint(c: CanvasItem, stage: int, feet: Vector2, t: float, flash: float) -> void:
	var k := clampi(stage, 0, ART.size() - 1)
	var art: Array = ART[k]
	var size := 5 if k in [0, 2] else 6
	var width := 0
	for row: String in art:
		width = maxi(width, row.length())
	var colors: Array[Color] = [Color("140e26")]
	for tone: String in HUES[k] + METAL:
		colors.append(Color(tone).lerp(Color.WHITE, clampf(flash, 0.0, 1.0)))
	var cycle := t * (5.3 if k != 5 else 3.7)
	var anchor := feet.round() - Vector2(width * size * 0.5, art.size() * size + size - 1).round()
	if k == 2:
		anchor.y -= 12 + roundf(8.0 * sin(cycle))
	# Birinci geçişte dış konturu, ikincide renkli satırları çiz.
	for outline in [true, false]:
		for y in art.size():
			var row: String = art[y]
			var h := 1.0 - float(y) / art.size()
			var offset := Vector2(roundf(sin(cycle) * h * 4), roundf(cos(cycle * 2) * h * 3))
			if k == 3:
				offset.y *= 2
			var x := 0
			while x < row.length():
				var ch := row[x]
				var end := x + 1
				while end < row.length() and (row[end] == ch or (outline and ch != "." and row[end] != ".")):
					end += 1
				if ch != ".":
					var p := anchor + Vector2(x, y) * size + offset
					if k in [0, 4] and y >= art.size() - 3:
						p.y -= roundf(maxf(0, sin(cycle * 2) * (1 if x < width / 2.0 else -1)) * 5)
					var rect := Rect2(p, Vector2((end - x) * size, size + int(y + 1 < art.size())))
					if outline:
						c.draw_rect(rect.grow(size - 1), colors[0])
					else:
						var idx := KEYS.find(ch)
						if ch == "!" and sin(t * 2.7 + k) > 0.993:
							idx = 0
						c.draw_rect(rect, colors[idx])
				x = end
