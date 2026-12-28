extends RefCounted
## Her satır bir ilmek sırası. Dış dikiş, kare hazırlanırken eklenir.

const PALETTE := {
	"#": Color("19152c"), ":": Color("443354"), "w": Color("fffbed"),
	"s": Color("bbe1ee"), "b": Color("7388a7"), "p": Color("ff9694"),
	"l": Color("ddff90"), "g": Color("8ed454"), "m": Color("42a960"),
	"t": Color("22615b"), "y": Color("fff292"), "a": Color("ffca38"),
	"o": Color("ef7825"), "d": Color("a63e22"), "r": Color("ef414e"),
	"f": Color("ff7a55"), "h": Color("a91d48"), "n": Color("622043"),
	"v": Color("a952e7"), "u": Color("6732ad"), "i": Color("382267"),
	"j": Color("eea4ff"), "c": Color("6bfffa"), "e": Color("19c7d6"),
	"k": Color("10708e")
}

const SPRITES := {
	"hero": [
		".......lg..gm",
		"........gmgm",
		".....llggggggm",
		"....llgggggggmm",
		"...llgmgmggggggm",
		"...lgmgmgggggggm",
		"...gggg##ggg##gm",
		"...ggggw#gggw#gm",
		"...mgppggg#ggppm",
		"....mmgggggggmm",
		"yaa..tyyyyyyaat",
		".oaaayaaaaoooot",
		".aoodmttttggmtmg",
		"....lgmtggggmtgm",
		"....gmtmgg#gmtmt",
		"......tmmm#mt",
		"......ggt..ggt",
		".....mmt...mmt"
	],
	"bug": [
		"....f........f",
		".....r......r",
		"......h....h",
		".....ffrrrrrh",
		"...fpffrrhrrrhh",
		"...fr#rrrhrr#rh",
		".r.rry##rr##yrh.r",
		"..h#ryyy##yyyr#h",
		"...hrraa##aarrh",
		".rhhhrh####hrhhhr",
		"r..h#a######a#h..r",
		"...#sww####wws#",
		"..h.bssw##wssb.h",
		".r...bbwwwwbb...r",
		".......wssw",
		"......ws..sw",
		".....w......w",
		""
	],
	"heavy": [
		"",
		".......ysyy",
		".....aayooyaa",
		"....yyoaooaooa",
		"...yaaodaadoooa",
		"..yaoodyaadooodd",
		".syyyyaaaaaaayyas",
		".aaooooddddooooad",
		".ddd##########ddd",
		"yao#::c####c::#aoa",
		"aoo#:ccc##ccc:#ood",
		"ood############ddd",
		"ddd#aya#yy#aya#ddh",
		":b:#aao#ao#aoo#:b:",
		".::#ood#od#odd#::",
		"...:##########:",
		"..aaao......aaoo",
		".ooodd......ooodd"
	],
	"boss": [
		"..w............w",
		".wy.....jj.....yw",
		"wya..j.jvvj.j..ayw",
		"yao..vjvvvvjv..oay",
		"aooy.vvujjuvv.yooa",
		".daajvujyyjuvjaad",
		"..dvjuvuaauvujvd",
		"...vvuiuuuuiuvv",
		"..jv##uiiiiu##vj",
		".jvu#c######c#uvj",
		".vu##ccc##ccc##uv",
		"juui##ee##ee##iuuj",
		"vui#j########j#iuv",
		"uij#vjwwwwwwjv#jiu",
		"ija#uv#wwww#vu#aji",
		".ao.iv#v##v#vi.oa",
		".d..ji#ujju#ij..d",
		"....v..i..i..v"
	],
	"key": [
		"",
		".........yyyyy",
		"........ywwyaaa",
		".......ywyyaaaoo",
		".......yyyo..dao",
		".......yao...dao",
		".......aad..daao",
		"........aaodaaod",
		".......yyaaaood",
		"......ywaodddd",
		".....ywaod",
		"....yyaao",
		"...yyaoaa",
		"..yyaoda",
		".yyaao",
		"..oaaa",
		"...do",
		""
	],
	"spool": [
		"",
		"....ssssssssss",
		"...wwwwwssssssb",
		"...bbssssssbbbb",
		".....keeeeeek",
		"....ccceeeekk",
		"....eekkkcccek",
		"....cwcccceeek",
		"....cceeekkcck",
		"....cekcccceek",
		"....cwceeeekkk",
		"....cekkccceek",
		".....ecceeeekk",
		".....kkkkkkkk.ek",
		"...wwwwsssssssb.e",
		"...ssssssbbbbb:.ck",
		"....bbbbbbbbbb...c",
		""
	]
}

static var _cache: Dictionary = {}


static func paint(c: CanvasItem, kind: String, center: Vector2, size: float, t: float) -> void:
	if size <= 0.0 or not SPRITES.has(kind):
		return
	var item := kind == "key" or kind == "spool"
	var phase := int(t * (6.0 if kind == "bug" else 3.0)) % 2
	if kind == "hero" and fposmod(t, 3.7) > 3.56:
		phase += 2
	var id := kind + str(phase)
	if not _cache.has(id):
		_cache[id] = _stitch(kind, phase)
	var lift := sin(t * (3.6 if item else 5.0)) * size * (0.054 if item else 0.021)
	var span := Vector2.ONE * size
	var pos := (center - span * 0.5 + Vector2(0, lift)).round()
	c.draw_rect(Rect2((center + Vector2(-0.33, 0.36) * size).round(),
			Vector2(0.66, 0.1) * size), Color("0b0a234d"))
	c.draw_texture_rect(_cache[id], Rect2(pos, span), false)
	if item:
		var sparkle := fposmod(t * 1.5, 1.0)
		if sparkle < 0.45:
			var tip := (pos + Vector2(0.76, 0.19) * size).round()
			var radius := roundf(size * 0.13 * sin(sparkle * PI / 0.45))
			if radius > 0.0:
				c.draw_rect(Rect2(tip - Vector2(radius, 1), Vector2(radius * 2, 2)), Color.WHITE)
				c.draw_rect(Rect2(tip - Vector2(1, radius), Vector2(2, radius * 2)), Color.WHITE)


static func _stitch(kind: String, phase: int) -> Texture2D:
	var rows: Array = SPRITES[kind].duplicate()
	if phase % 2 == 1:
		match kind:
			"hero":
				rows[9] = ".ya.mmgggggggmm"
				rows[10] = "aaoaatyyyyyyaat"
				rows[11] = "..ooayaaaaoooot"
				rows[12] = "....dmttttggmtmg"
			"bug":
				rows[12] = "..h.bssw..wssb.h"
				rows[13] = ".r..bsw....wsb..r"
				rows[14] = "....sw......ws"
				rows[15] = "...sw........ws"
				rows[16] = "...w..........w"
			"heavy":
				rows[9] = "yao#::e####e::#aoa"
				rows[10] = "aoo#:eee##eee:#ood"
				rows[16] = ".aaao........aaoo"
				rows[17] = "ooodd........ooodd"
			"boss":
				rows[5] = ".daajvujccjuvjaad"
				rows[6] = "..dvjuvueeuvujvd"
				rows[14] = "ija#uv#w##w#vu#aji"
				rows[15] = ".ao.iv######vi.oa"
				rows[16] = ".d..ji#ujju#ij..d"
				rows[17] = "...v..i....i..v"
			"key":
				rows[9] = "......yyaodddd"
				rows[10] = ".....yyaod"
				rows[13] = "..ywaoda"
				rows[14] = ".ywaao"
			"spool":
				rows[7] = "....cceccceeek"
				rows[8] = "....cwceekkcck"
				rows[16] = "....bbbbbbbbbb..c"
	if phase >= 2:
		rows[6] = "...ggggggggggggm"
		rows[7] = "...gggg##ggg##gm"
	var img := Image.create(20, 20, false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	for outline in [true, false]:
		for y in rows.size():
			var row: String = rows[y]
			for x in row.length():
				if row[x] == ".":
					continue
				if outline:
					img.fill_rect(Rect2i(x, y, 3, 3), PALETTE["#"])
				else:
					img.set_pixel(x + 1, y + 1, PALETTE[row[x]])
	img.resize(80, 80, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)
