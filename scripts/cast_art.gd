class_name CastArt
extends RefCounted
## Karakter kare sayfalarının tek kapısı. Sayfaları tools/build_cast.py (World 1) ve build_cast2.py (World 2) üretir.

const Art := preload("res://scripts/pixel_art.gd")
## Karakterler 2/3 ölçekle basılır: 1920 genişlikte her sprite pikseli tam 2 ekran pikselidir.
const PX := 2.0 / 3.0
## Sütun = kare, satır = kıyafet ya da sürüm.
const GRID: Dictionary[String, Vector2i] = {
	"roach_normal": Vector2i(6, 1), "roach_fast": Vector2i(6, 1), "roach_tank": Vector2i(6, 1),
	"roach_carrier": Vector2i(6, 1), "roach_baby": Vector2i(6, 1), "roach_sniper": Vector2i(6, 1),
	"captcha": Vector2i(5, 1), "clippy": Vector2i(5, 1), "popup": Vector2i(5, 1), "deepfake": Vector2i(5, 1),
	"capacitor": Vector2i(4, 1), "null_pointer": Vector2i(4, 1), "firewall": Vector2i(4, 1),
	"intern": Vector2i(7, 5), "reply_bot": Vector2i(4, 1), "guard": Vector2i(7, 1),
	"boss": Vector2i(6, 5), "boss_rage": Vector2i(6, 5), "guardian": Vector2i(4, 10), "boss_item": Vector2i(1, 5), "boss_prop": Vector2i(1, 3), "boss_icon": Vector2i(1, 5), "heart": Vector2i(2, 1),
	# World 2 (tools/build_cast2.py)
	"w2_parmak": Vector2i(7, 1), "w2_token": Vector2i(7, 1), "w2_kopekbaligi": Vector2i(7, 1), "w2_yalaka": Vector2i(7, 1), "w2_halu": Vector2i(7, 1),
	"w2_kaynak": Vector2i(7, 1), "w2_kutuk": Vector2i(7, 1), "w2_filtre": Vector2i(7, 1), "w2_kamyon": Vector2i(7, 1), "w2_timsah": Vector2i(7, 1),
	"w2_havan": Vector2i(7, 1), "w2_buyucu": Vector2i(7, 1), "w2_kaynakci": Vector2i(7, 1),
	"w2_ayna": Vector2i(7, 1), "w2_varil": Vector2i(7, 1), "w2_termos": Vector2i(7, 1),
	"w2_gonderi": Vector2i(5, 1), "w2_disket": Vector2i(5, 1),
	"w2_makarna": Vector2i(6, 1), "w2_karides": Vector2i(6, 1), "w2_kup": Vector2i(6, 1), "w2_vayb": Vector2i(6, 1), "w2_ana_model": Vector2i(6, 1),
	# Kulelerde satır = seviye.
	"w2_dayi": Vector2i(4, 3), "w2_fan": Vector2i(4, 3), "w2_bot": Vector2i(4, 3), "w2_macun": Vector2i(4, 3), "w2_yazici": Vector2i(4, 3), "w2_cayci": Vector2i(4, 3),
	"w2_psu": Vector2i(4, 3), "w2_gpu": Vector2i(4, 3), "w2_stajyer": Vector2i(7, 3),
	"w2_rezistans": Vector2i(4, 3), "w2_damacana": Vector2i(4, 3), "w2_aku": Vector2i(4, 3),
	"w2_dondurucu": Vector2i(4, 3), "w2_asit": Vector2i(4, 3), "w2_miknatis": Vector2i(4, 3),
	"w2_kazan": Vector2i(4, 3), "w2_bobin": Vector2i(4, 3), "w2_ark": Vector2i(4, 3),
	"w2_dolu": Vector2i(4, 3), "w2_termit": Vector2i(4, 3), "w2_ray": Vector2i(4, 3),
	"w2_pas": Vector2i(4, 3), "w2_azot": Vector2i(4, 3), "w2_sis": Vector2i(4, 3),
	# Slop katlar: düşmanın kareleri, satır = evrim. Altında özel maddeler ve son kaynaşmalar.
	"k2_token": Vector2i(7, 3), "k2_parmak": Vector2i(7, 3), "k2_halu": Vector2i(7, 3), "k2_kopekbaligi": Vector2i(7, 3), "k2_yalaka": Vector2i(7, 3),
	"k2_filtre": Vector2i(7, 3), "k2_kutuk": Vector2i(7, 3), "k2_kamyon": Vector2i(7, 3), "k2_timsah": Vector2i(7, 3),
	"w2_karanlik": Vector2i(4, 3), "w2_kirkayak": Vector2i(4, 3), "w2_gunes": Vector2i(4, 3), "w2_cuzdan": Vector2i(4, 3),
	"w2_haciz": Vector2i(4, 3), "w2_kopeknado": Vector2i(4, 3), "w2_toplanti": Vector2i(4, 3), "w2_recel": Vector2i(4, 3),
	"w2_ruya": Vector2i(4, 3), "w2_nukleer": Vector2i(4, 3), "w2_kutukguzeli": Vector2i(4, 3), "w2_demlik": Vector2i(4, 3),
	"w2_kale": Vector2i(4, 3), "w2_surat": Vector2i(4, 3), "w2_kiyamet": Vector2i(4, 3), "w2_kusan": Vector2i(4, 3),
	"w2_yumruk": Vector2i(4, 3), "w2_bulamac": Vector2i(4, 3), "w2_yosun": Vector2i(4, 3), "w2_muteahhit": Vector2i(4, 3),
}


## Aksesuar yerleri, kare merkezine göre sprite pikseli: başın üstü, gözlerin ortası, kafa genişliği.
const HEADS: Dictionary[String, Array] = {
	"roach_normal": [Vector2(0, -12), Vector2(0, -7), 22.0], "roach_fast": [Vector2(0, -10), Vector2(0, -6), 20.0],
	"roach_tank": [Vector2(0, -20), Vector2(0, -12), 28.0], "roach_carrier": [Vector2(-2, -20), Vector2(19, -4), 26.0],
	"roach_baby": [Vector2(0, -8), Vector2(0, -3), 16.0], "roach_sniper": [Vector2(0, -16), Vector2(0, -3), 22.0],
	"captcha": [Vector2(0, -23), Vector2(0, -17), 32.0], "clippy": [Vector2(1, -18), Vector2(0, -7), 24.0],
	"popup": [Vector2(0, -17), Vector2(-3, -5), 30.0], "deepfake": [Vector2(0, -24), Vector2(0, -5), 28.0],
	"capacitor": [Vector2(0, -12), Vector2(-1, -4), 21.0], "null_pointer": [Vector2(-8, -17), Vector2(-1, -4), 20.0],
	"firewall": [Vector2(0, -8), Vector2(0, -2), 34.0],
	"intern": [Vector2(-1, -19), Vector2(-1, -12), 24.0], "reply_bot": [Vector2(0, -17), Vector2(0, -10), 24.0],
	"guard": [Vector2(1, -32), Vector2(3, -21), 26.0],
	"w2_dayi": [Vector2(0, -32), Vector2(0, -13), 32.0], "w2_bot": [Vector2(2, -28), Vector2(2, -9), 38.0], "w2_stajyer": [Vector2(0, -31), Vector2(0, -17), 34.0],
}
## Kendi şapkası olan skinlerde aksesuar bu kadar yukarı biner.
const LIFTS: Dictionary[String, float] = {
	"roach_normal_zombi": 4.0, "roach_tank_kaplica": 7.0, "roach_baby_ordek": 5.0, "roach_sniper_korsan": 5.0,
	"captcha_ressam": 9.0, "popup_piyango": 14.0, "capacitor_mum": 14.0, "null_pointer_hayalet": 10.0,
	"intern_astronot": 6.0, "guard_plaj": 4.0, "guard_noel": 4.0,
	"intern_ahtapot": 11.0, "intern_tekgoz": 9.0, "intern_solucan": 6.0, "reply_bot_medusa": 8.0, "reply_bot_beyin": 5.0,
	"guard_mantar": 6.0, "roach_tank_sumuk": 3.0, "roach_carrier_salyangoz": 14.0, "roach_baby_kavanoz": 9.0,
	"roach_sniper_tekgoz": 6.0, "captcha_disli": 9.0,
}


## Oyuncunun taktığı skin varsa onun sayfası gelir.
static func sheet(id: String) -> Texture2D:
	var skin := SkinCatalog.worn(id)
	return Art.texture(skin.sprite_path if skin != null else _plain(id))


static func _plain(id: String) -> String:
	return "res://assets/sprites/cast/%s.png" % id


static func grid(id: String) -> Vector2i:
	return GRID.get(id, Vector2i(4, 1) if id.begins_with("orb_") else Vector2i.ONE)


## Skin sayfasında asıl satırlar her hareket karesi için alt alta tekrarlanır.
static func _phases(id: String) -> int:
	return SkinCatalog.PHASES if SkinCatalog.worn(id) != null else 1


## Yerleşim (gölge, can çubuğu) asıl sayfaya göredir; skin sayfaları şapka payı yüzünden daha büyüktür.
static func cell(id: String) -> Vector2:
	return Art.texture(_plain(id)).get_size() / Vector2(grid(id))


## Sayfanın ilk karesi, simge olarak.
static func portrait(id: String) -> AtlasTexture:
	var face := AtlasTexture.new()
	face.atlas = sheet(id)
	face.region = Rect2(Vector2.ZERO, face.atlas.get_size() / Vector2(grid(id) * Vector2i(1, _phases(id))))
	return face


static func dress(sprite: Sprite2D, id: String) -> void:
	sprite.frame = 0
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.texture = sheet(id)
	sprite.hframes = grid(id).x
	sprite.vframes = grid(id).y * _phases(id)
	sprite.scale = Vector2.ONE * PX


## Tek satırlı sayfada pozu seçer; skin takılıysa o anki hareket karesini de.
static func pose(sprite: Sprite2D, frame: int) -> void:
	sprite.frame = frame + (sprite.hframes * SkinCatalog.beat() if sprite.vframes == SkinCatalog.PHASES else 0)
	if SkinCatalog.worn("acc_enemy") != null:
		sprite.queue_redraw()


## Kareyi, çizim yapan düğümün o anki dönüşümüyle basar.
static func stamp(canvas: CanvasItem, id: String, frame := 0, row := 0, zoom := PX, tint := Color.WHITE, at := Vector2.ZERO) -> void:
	var page := sheet(id)
	var phases := _phases(id)
	var extent := page.get_size() / Vector2(grid(id) * Vector2i(1, phases))
	if phases > 1:
		row += grid(id).y * SkinCatalog.beat()
	canvas.draw_texture_rect_region(page, Rect2(at - extent * zoom * 0.5, extent * zoom), Rect2(Vector2(frame, row) * extent, extent), tint)


## Gruba takılı aksesuarı (acc_bot, acc_enemy) karakterin o anki dönüşümüyle basar.
static func accessorize(canvas: CanvasItem, group: String, id: String, frame := 0, zoom := PX, flip := false) -> void:
	var skin := SkinCatalog.worn(group)
	if skin == null or not HEADS.has(id):
		return
	# Ölü taklidinde kafa yerde, gizli Deepfake de kendini ele vermemeli.
	if (id == "roach_tank" and frame == 5) or (id == "deepfake" and frame == 0):
		return
	var texture := SkinCatalog.icon(skin)
	var spot: Array = HEADS[id]
	var size := clampf(spot[2] / 26.0, 0.65, 1.3)
	var extent := texture.get_size() * size
	var at: Vector2 = spot[0] - Vector2(0, extent.y * 0.5 - 2.0 * size + LIFTS.get(GameManager.equipped_skins.get(id, ""), 0.0))
	match skin.fit:
		"face":
			at = spot[1]
		"nose":
			at = spot[1] + Vector2(0, 4.0 * size)
		"float":
			at.y -= 5.0 + 1.5 * sin(Time.get_ticks_msec() * 0.004)
	at.y += _nod(id, frame)
	if flip:
		at.x = -at.x
	canvas.draw_texture_rect(texture, Rect2((at - extent * 0.5) * zoom, extent * zoom), false)


# build_cast.py karelerindeki kafa hareketi.
static func _nod(id: String, frame: int) -> float:
	match id:
		"intern":
			return [0.0, -1.0, 0.0, -1.0, -2.0, 2.0, 2.0][frame]
		"guard":
			return [0.0, 1.0, 0.0, 1.0, 0.0, -2.0, -2.0][frame]
		"reply_bot", "w2_dayi", "w2_bot", "w2_stajyer", "clippy", "deepfake", "null_pointer", "firewall":
			return 0.0
	return -1.0 if frame in [1, 3] else 0.0


## Düşman ezilince aksesuarı havaya fırlar.
static func toss_accessory(parent: Node, group: String, at: Vector2) -> void:
	var skin := SkinCatalog.worn(group)
	if skin == null:
		return
	var loose := Sprite2D.new()
	loose.texture = SkinCatalog.icon(skin)
	loose.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	loose.scale = Vector2.ONE * PX
	loose.z_index = 6
	parent.add_child(loose)
	loose.global_position = at + Vector2(0, -12)
	var side := randf_range(-34, 34)
	var tween := loose.create_tween().set_parallel()
	tween.tween_property(loose, "position:x", loose.position.x + side, 0.7)
	tween.tween_property(loose, "rotation", side * 0.25, 0.7)
	tween.tween_property(loose, "position:y", loose.position.y - 34.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(loose, "position:y", loose.position.y + 22.0, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(0.28)
	tween.tween_property(loose, "modulate:a", 0.0, 0.2).set_delay(0.5)
	tween.chain().tween_callback(loose.queue_free)


static func shadow(canvas: CanvasItem, y: float, width: float) -> void:
	canvas.draw_set_transform(Vector2(0, y), 0.0, Vector2(1, 0.28))
	canvas.draw_circle(Vector2.ZERO, width * 0.5, Color(0.08, 0.05, 0.11, 0.45))
	canvas.draw_set_transform(Vector2.ZERO)
