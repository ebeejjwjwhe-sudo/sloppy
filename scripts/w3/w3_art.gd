class_name W3Art
extends RefCounted
## World 3 çizimlerinin tek kapısı. Karakterler tools/build_cast3.py, manzaralar tools/build_world3.py üretimidir.
## Her karakterin üç sayfası olabilir: renk, yüzey yönü (_n) ve ışıyan yerleri (_e). Işık bunlarla gerçek zamanlıdır.

const ROOT := "res://assets/sprites/w3/"
## 1920 genişlikte her sprite pikseli tam 2 ekran pikselidir.
const PX := 2.0 / 3.0
## Sayfadaki kare sayısı (hepsi tek sıra).
const FRAMES: Dictionary[String, int] = {
	"disket": 26, "disket_el": 3, "disket_bicak": 3,
	"koyun": 7, "koyun_pembe": 7, "koyun_altin": 7, "inek": 7,
	"tebrik": 4, "yalniz": 4, "virus": 4, "carpi": 2, "saksi": 2,
	"mp3": 7, "film": 7, "korsan": 7, "yarasa": 7, "cikti": 5, "yavru": 9, "cubuk": 5,
	"tik": 4, "cerez": 4, "tohum": 4, "dis": 4, "dosya": 8, "buldok": 8, "buldok_k": 4,
	"sihirbaz": 8, "sihirbaz_el": 4, "cop": 2,
	"portre": 7, "alti_parmak": 7, "altin_kedi": 7, "taslak": 25, "silgi": 9, "basyapit": 14, "duzelt_boss": 15, "duzelt_esya": 41, "acik_boss": 18, "acik_esya": 17, "ks_kus": 25, "ks_yan": 34, "ks_ofke": 3, "ks_alan": 3, "yaldiz": 4, "leke": 4,
	"paket": 7, "beta_paket": 7, "antivirus": 8, "hizlandirici": 8, "yama": 4, "hata": 4,
	"kapan_el": 8, "miknatis": 4, "tablo_raf": 1, "boya_damla": 6, "silgi_blok": 3, "firca_izi": 4,
	"maden_dis": 12, "maden_esya": 25, "maden_matkap": 4, "maden_yaratik": 15, "maden_yutulan": 14, "maden_kalp": 4,
	"gol_b1": 16, "gol_b2": 16, "gol_b3": 16, "gol_b4": 12, "gol_b5": 12, "gol_b6": 12, "gol_b7": 8, "gol_b8": 4, "gol_sey": 8, "gol_kanca": 4, "gol_kirinti": 6, "gol_dekor": 10,
	"piyango_kagit": 15, "piyango_civi": 21,
	"bufe_tat": 17, "bufe_alet": 25,
	"pul": 4, "beyan_yolcu": 8, "beyan_parca": 6, "beyan_kase": 27, "beyan_gise": 1,
	"jant": 4, "asfalt_araba": 24, "asfalt_kuvet": 5, "asfalt_sey": 12, "asfalt_yol": 27, "asfalt_gok": 1,
	"hece": 4, "hece_alet": 14, "hece_studyo": 1, "hece_spiker": 4, "hece_uc": 8, "hece_cift": 12, "hece_av": 24, "hece_rozet": 28,
	"muz": 4, "mz_hirsiz": 8, "mz_bekci": 21, "mz_eser": 20, "mz_sey": 12, "mz_simge": 27, "mz_salon": 4,
	"kemer": 4, "gr_guresci": 32, "gr_sey": 16, "gr_simge": 27, "gr_salon": 4,
	"kupa": 4, "kl_oyuncu": 28, "kl_sey": 16, "kl_simge": 27, "kl_saha": 4,
	"koli": 4, "nk_organ": 18, "nk_kamyon": 4, "nk_ev": 6, "nk_yol": 24, "nk_simge": 27, "nk_gok": 8,
	"pil": 4, "sb_bina": 8, "sb_yaratik": 57, "sb_simge": 27, "sb_sey": 16,
	"hap": 4, "am_ic": 7, "am_yuz": 21, "am_organ": 18, "am_esya": 24, "am_simge": 27, "am_sey": 12,
	"piksel": 4, "ust_dunya": 8, "ust_kesisim": 12, "ust_canli": 24, "ust_simge": 33, "ust_sey": 12, "ust_masa": 4,
	"kemik": 4, "gulle_kopek": 12, "gulle_esya": 30, "gulle_uzuv": 27, "gulle_yer": 6, "gulle_sey": 10,
	"poligon_silah": 25, "poligon_atis": 14,
	"etiket_s": 12, "etiket_m": 12, "etiket_l": 12, "etiket_dev": 3, "etiket_esya": 8, "etiket_esya_k": 8, "etiket_ozel": 5, "etiket_tepki": 10, "etiket_rulo": 17,
	"baki": 18, "baki_kart": 6, "baki_buyuk": 6,
	"w5_disket": 16, "w5_dusman": 28, "w5_boss": 20, "w5_kare": 6, "w5_sey": 2, "w5_yama": 26,
	"w4_govde": 2, "w4_kol": 1, "w4_ucube": 38, "w4_ikon": 38, "w4_esya": 15, "w4_olay": 12, "w4_yavru": 4,
	"w4_tek": 5, "w4_sok": 3, "w4_bacak": 2, "w4_ayakkabi": 23, "w4_taban": 4, "w4_hatira": 6, "w4_dusman": 52, "w4_boss": 12, "w4_boss2": 12, "w4_ev": 18, "w4_yolcu": 4, "w4_sey": 12,
	"w4_hami": 8, "w4_huy": 8, "w4_hediye": 50, "w4_dukkan": 51, "w4_kafa": 20, "w4_hava": 7, "w4_kabuk": 5, "w4_mahalle": 1,
	"boss_pencere": 3, "boss_yama": 6, "boss_ok": 2, "boss_cerez": 2, "boss_makas": 2, "boss_robot": 4, "boss_laf": 12, "boss_madde": 6, "boss_kopya": 1, "boss_kafa": 8,
}

static var _plain: Dictionary[String, Texture2D] = {}
static var _lit: Dictionary[String, Texture2D] = {}
static var _glow: CanvasItemMaterial
static var _halo: GradientTexture2D


static func texture(name: String) -> Texture2D:
	if not _plain.has(name):
		var path := ROOT + name + ".png"
		_plain[name] = load(path) if ResourceLoader.exists(path) else null
	return _plain[name]


## Yüzey yönü sayfası da varsa ışıkla uyumlu doku.
static func lit(name: String) -> Texture2D:
	if not _lit.has(name):
		var normal := texture(name + "_n")
		if normal == null:
			_lit[name] = texture(name)
		else:
			var both := CanvasTexture.new()
			both.diffuse_texture = texture(name)
			both.normal_texture = normal
			_lit[name] = both
	return _lit[name]


## Karanlıktan etkilenmeyen malzeme.
static func bright() -> CanvasItemMaterial:
	if _glow == null:
		_glow = CanvasItemMaterial.new()
		_glow.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return _glow


static func sprite(name: String) -> Sprite2D:
	var body := Sprite2D.new()
	dress(body, name)
	return body


## Var olan sprite'a başka bir sayfa giydirir.
static func dress(body: Sprite2D, name: String) -> void:
	body.texture = lit(name)
	body.hframes = FRAMES.get(name, 1)
	body.frame = 0
	body.scale = Vector2.ONE * PX
	var spark: Sprite2D = body.get_node_or_null("glow")
	var shine := texture(name + "_e")
	if shine == null:
		if spark != null:
			spark.free()
		return
	if spark == null:
		spark = Sprite2D.new()
		spark.name = "glow"
		spark.material = bright()
		body.add_child(spark)
	spark.texture = shine
	spark.hframes = body.hframes


static func show_frame(body: Sprite2D, at: int) -> void:
	if body.frame == at:
		return
	body.frame = at
	if body.get_child_count() > 0:
		var spark := body.get_node_or_null("glow") as Sprite2D
		if spark != null:
			spark.frame = at


## Bir karenin sayfadaki yeri.
static func cell(name: String, at: int) -> Rect2:
	var page := texture(name)
	var wide := page.get_width() / float(FRAMES.get(name, 1))
	return Rect2(wide * at, 0, wide, page.get_height())


## Kareyi ortası verilen noktada çizer.
static func stamp(canvas: CanvasItem, name: String, at: int, where: Vector2, size := PX, tint := Color.WHITE) -> void:
	var page := texture(name)
	if page == null:
		return
	var from := cell(name, at)
	canvas.draw_texture_rect_region(page, Rect2(where - from.size * size * 0.5, from.size * size), from, tint)


# ---------------------------------------------------------------- ışık

static func halo() -> Texture2D:
	if _halo == null:
		_halo = GradientTexture2D.new()
		_halo.width = 128
		_halo.height = 128
		_halo.fill = GradientTexture2D.FILL_RADIAL
		_halo.fill_from = Vector2(0.5, 0.5)
		_halo.fill_to = Vector2(0.5, 0.0)
		_halo.gradient = Gradient.new()
		_halo.gradient.offsets = PackedFloat32Array([0.0, 0.25, 0.6, 1.0])
		_halo.gradient.colors = PackedColorArray([Color.WHITE, Color(0.62, 0.62, 0.62), Color(0.18, 0.18, 0.18), Color.BLACK])
	return _halo


## reach: ışığın yarıçapı (mantık pikseli).
static func lamp(tint: Color, reach: float, power := 1.0, height := 26.0) -> PointLight2D:
	var light := PointLight2D.new()
	light.texture = halo()
	light.texture_scale = reach / 64.0
	light.color = tint
	light.energy = power
	light.height = height
	return light
