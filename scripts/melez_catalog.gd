class_name MelezCatalog
extends RefCounted
## KES-YAPIŞTIR: ikiye bölünebilen her şeyin tablosu. Üst yarı melezin nasıl vurduğunu, alt yarı nasıl yürüdüğünü belirler.
## Yeni kaynak eklemek = bir satır (kimlik CastArt sayfasının adıdır).

enum Bite { CHOMP, QUICK, STOMP, SPIT, ZAP, PUSH, TAX }
enum Legs { HOP, RUN, ROLL, CRAWL }

## id: [ön ad, arka ad, vuruş, yürüyüş, kademe]
const PARTS: Dictionary[String, Array] = {
	"orb_disket": ["Disk", "disket", Bite.CHOMP, Legs.HOP, 1],
	"orb_usb": ["Yusbi", "yusbi", Bite.QUICK, Legs.HOP, 1],
	"orb_cay": ["Çay", "çaydan", Bite.SPIT, Legs.CRAWL, 1],
	"orb_cd": ["Cızırtı", "sidi", Bite.QUICK, Legs.ROLL, 2],
	"orb_tost": ["Tost", "tostu", Bite.CHOMP, Legs.HOP, 2],
	"orb_kumanda": ["Kuman", "manda", Bite.PUSH, Legs.CRAWL, 2],
	"orb_mp3": ["Empe", "peüç", Bite.SPIT, Legs.HOP, 3],
	"orb_kaset": ["Kas", "kaset", Bite.PUSH, Legs.ROLL, 3],
	"orb_fare": ["Fare", "fare", Bite.QUICK, Legs.RUN, 3],
	"orb_ram": ["Ram", "rambo", Bite.ZAP, Legs.HOP, 4],
	"orb_modem": ["Mod", "modem", Bite.ZAP, Legs.HOP, 4],
	"orb_tup": ["Tüp", "tüplü", Bite.STOMP, Legs.CRAWL, 4],
	"orb_bsod": ["Mavi", "ekran", Bite.STOMP, Legs.HOP, 5],
	"orb_sunucu": ["Sunu", "sunucu", Bite.STOMP, Legs.CRAWL, 5],
	"orb_kavanoz": ["Kavan", "kavanoz", Bite.TAX, Legs.ROLL, 5],
	"roach_normal": ["Böcek", "böceği", Bite.CHOMP, Legs.RUN, 1],
	"roach_fast": ["Pır", "pırpır", Bite.QUICK, Legs.RUN, 2],
	"roach_tank": ["Dayı", "dayı", Bite.STOMP, Legs.CRAWL, 3],
	"roach_carrier": ["Dolmuş", "dolmuşu", Bite.TAX, Legs.RUN, 3],
	"roach_baby": ["Yavru", "yavrusu", Bite.QUICK, Legs.RUN, 1],
	"roach_sniper": ["Keskin", "nişancı", Bite.SPIT, Legs.RUN, 3],
}
const BITE_NAMES := ["ISIRIR", "HIZLI ISIRIR", "EZER", "TÜKÜRÜR", "ÇARPAR", "İTER", "HARAÇ KESER"]
const LEG_NAMES := ["ZIPLAR", "KOŞAR", "YUVARLANIR", "SÜRÜNÜR"]
## Vuruş: [hasar katı, bekleme (sn), menzil (px), alan (px)]
const BITES := [
	[1.5, 0.75, 0.0, 0.0], [0.7, 0.34, 0.0, 0.0], [1.1, 1.05, 0.0, 44.0], [1.0, 0.85, 120.0, 0.0],
	[0.8, 1.0, 40.0, 0.0], [0.9, 0.8, 0.0, 26.0], [0.8, 0.7, 0.0, 0.0],
]
## Yürüyüş: [hız katı, ömür katı]
const WALKS := [[1.0, 1.0], [1.45, 0.9], [1.2, 1.1], [0.72, 1.6]]


## Albüm ödülleri: [kaç ayrı ucube, etki (GameManager.stat), değer, ne verir]
const GIFTS := [
	[10, "melez_life", 0.3, "Ucubeler %30 uzun yaşar"],
	[30, "melez_dmg", 0.3, "Ucubeler +%30 vurur"],
	[60, "melez_max", 1.0, "Aynı anda +1 ucube"],
	[100, "melez_speed", 0.3, "Ucubeler %30 hızlı"],
	[150, "melez_dmg", 0.5, "Ucubeler +%50 vurur"],
	[200, "melez_max", 1.0, "Aynı anda +1 ucube"],
	[300, "melez_dmg", 1.0, "Ucubeler +%100 vurur"],
	[441, "melez_dmg", 2.0, "Albüm bitti: ucubeler +%200 vurur"],
]


## Sıradaki ödül, hepsi alındıysa boş.
static func next_gift(found: int) -> Array:
	for gift: Array in GIFTS:
		if found < gift[0]:
			return gift
	return []


## Tam bu sayıda açılan ödül, yoksa boş.
static func gift_at(found: int) -> Array:
	for gift: Array in GIFTS:
		if found == gift[0]:
			return gift
	return []


static func knows(id: String) -> bool:
	return PARTS.has(id)


## Bu orb kademesinde ortada dolaşabilecek parçalar.
static func pool(tier: int) -> Array[String]:
	var found: Array[String] = []
	for id: String in PARTS:
		if PARTS[id][4] <= tier + 1:
			found.append(id)
	return found


static func total() -> int:
	return PARTS.size() * PARTS.size()


static func key(top: String, bottom: String) -> String:
	return top + "+" + bottom


static func is_original(top: String, bottom: String) -> bool:
	return top == bottom


## "Tost" + "böceği" = Tostböceği. Aynı şeyin iki yarısı orijinaldir.
static func title(top: String, bottom: String) -> String:
	if is_original(top, bottom):
		return "ORİJİNAL " + upper(str(PARTS[top][0]))
	return str(PARTS[top][0]) + str(PARTS[bottom][1])


## Godot'un to_upper()'ı i harfini I yapar.
static func upper(text: String) -> String:
	return text.replace("i", "İ").to_upper()


static func habit(top: String, bottom: String) -> String:
	return "%s + %s" % [LEG_NAMES[PARTS[bottom][3]], BITE_NAMES[PARTS[top][2]]]


## Yarının sayfadaki yeri. Kesim çizgisi her zaman karenin ortasıdır.
static func region(id: String, frame: int, top: bool) -> Rect2:
	var page := CastArt.sheet(id).get_size()
	var plain := CastArt.grid(id)
	var phases := 1
	var row := 0
	if SkinCatalog.worn(id) != null:
		phases = SkinCatalog.PHASES
		row = SkinCatalog.beat()
	var cell := page / Vector2(plain * Vector2i(1, phases))
	var half := Vector2(cell.x, floorf(cell.y * 0.5))
	return Rect2(Vector2(frame * cell.x, row * cell.y + (0.0 if top else cell.y - half.y)), half)


## Yarımı kesim çizgisi (0,0) olacak biçimde basar: üst yarı yukarı, alt yarı aşağı uzanır.
static func stamp(canvas: CanvasItem, id: String, frame: int, top: bool, zoom := CastArt.PX, tint := Color.WHITE) -> void:
	var part := region(id, frame, top)
	var extent := part.size * zoom
	canvas.draw_texture_rect_region(CastArt.sheet(id), Rect2(Vector2(-extent.x * 0.5, -extent.y if top else 0.0), extent), part, tint)


## Makasla kesilmiş kâğıt kenarı.
static func seam(canvas: CanvasItem, width: float, tint := RetroUI.STICKER) -> void:
	var line := PackedVector2Array()
	var steps := maxi(4, int(width / 4.0))
	for i in steps + 1:
		line.append(Vector2(-width * 0.5 + width * i / steps, 1.3 if i % 2 == 0 else -1.3))
	canvas.draw_polyline(line, RetroUI.INK_BLACK, 3.6)
	canvas.draw_polyline(line, tint, 2.0)
