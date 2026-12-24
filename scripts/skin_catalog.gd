class_name SkinCatalog
extends RefCounted
## Bütün kozmetikler. İmleçler Kusturmatik'ten çıkar, gerisi baştan bedavadır. Görselleri tools/build_skins.py üretir; hepsi PHASES karelik döngüyle hareket eder.

## Slot sırasıyla sekme adları.
const TABS := ["IMLEC", "PRIZ", "ROBOT", "DUSMAN", "AKS: ROBOT", "AKS: DUSMAN", "AKS: IMLEC"]
const KINDS := ["Imlec", "Uclu Priz", "Robot Skini", "Dusman Skini", "Robot Aksesuari", "Dusman Aksesuari", "Imlec Aksesuari"]
## BOT ve ENEMY dışındaki slotların takma anahtarı.
const SLOT_KEYS := ["cursor", "power_strip", "", "", "acc_bot", "acc_enemy", "acc_cursor"]
## Skin giyebilen karakterler (CastArt sayfası: ekrandaki adı).
const TARGETS: Dictionary[String, String] = {
	"intern": "Stajyer", "reply_bot": "Reply-All Botu", "guard": "Guvenlik Dayi",
	"roach_normal": "Kiraci", "roach_fast": "Psikopat", "roach_tank": "Raid Dayi", "roach_carrier": "Bocek Dolmusu",
	"roach_baby": "Yavru", "roach_sniper": "Raid Sniper", "captcha": "CAPTCHA", "clippy": "Clippy", "popup": "Popup",
	"deepfake": "Deepfake", "capacitor": "Kapasitor", "null_pointer": "Null Pointer", "firewall": "Firewall",
}
const NAMES := ["Crackli", "Orijinal OEM", "Kacak Beta", "0-Day Exploit"]
const COLORS := [Color("ADB5BD"), Color("339AF0"), Color("AE3EC9"), Color("FA5252")]
const Art := preload("res://scripts/pixel_art.gd")
## Hareket döngüsü: build_skins.py PHASES ile aynı olmalı.
const PHASES := 6
const PACE := 0.0085
const S := SkinData.Slot
const R := SkinData.Rarity
static var all: Array[SkinData] = [
	_make("eksik_cur", "Eksik .cur", "Texture bulunamadi, yine de vuruyor.", S.CURSOR, R.COMMON, "anim_eksik_cur"),
	_make("terminal_satiri", ">_ Satiri", "sudo apt-get ye", S.CURSOR, R.RARE, "anim_terminal_cursor"),
	_make("clr_cmos", "CLR_CMOS", "CMOS'u temizler. Hayati da.", S.CURSOR, R.RARE, "anim_clr_cmos"),
	_make("yedi_parmak", "Yedi Parmak", "Training data'dan fazla parmak cikti.", S.CURSOR, R.EPIC, "anim_yedi_parmak"),
	_make("end_task", "End Task", "Bu program yanit vermiyor. Sen de vermiyorsun.", S.CURSOR, R.LEGENDARY, "anim_end_task"),
	_make("donmus_kum_saati", "Donmus Kum Saati", "Yukleme %99'da emekli oldu.", S.CURSOR, R.COMMON, "anim_kum_saati"),
	_make("kacak_oem_ok", "Kacak OEM Ok", "Filigrani silmek icin Windows'u etkinlestir.", S.CURSOR, R.COMMON, "anim_oem_ok"),
	_make("tekli_priz", "Tekli Priz", "Iki yuva bantla garanti altinda.", S.POWER_STRIP, R.COMMON, "anim_tekli_priz"),
	_make("raid_damlasi", "Raid Damlasi Imlec", "Bocekler bu imleci engelledi.", S.CURSOR, R.RARE, "anim_raid_ok"),
	_make("ibeam_kirigi", "I-Beam Kirigi", "Kalın yazıya dayanamadı.", S.CURSOR, R.RARE, "anim_ibeam"),
	_make("pasli_priz", "Pasli Uclu Priz", "Topraklama yerine tetanos.", S.POWER_STRIP, R.RARE, "anim_pasli_priz"),
	_make("bsod_kursor", "Mavi Ekran Kursori", "Bilgisayarin bir sorunla karsilasti. :)", S.CURSOR, R.EPIC, "anim_bsod_ok"),
	_make("ups_prizi", "UPS Prizi", "Kesintisiz bip sesi garantili.", S.POWER_STRIP, R.EPIC, "anim_ups_priz"),
	_make("missingno_ok", "Missingno Ok", "Dokunun. Garanti kapsamindan cikin.", S.CURSOR, R.LEGENDARY, "anim_missingno"),
	_make("altin_priz", "Altin Kaplama Uclu Priz", "Faturasi da altinla geliyor.", S.POWER_STRIP, R.LEGENDARY, "anim_altin_priz"),

	_make("lahmacun_ok", "Lahmacun Dilimi", "Limonu sag tikta.", S.CURSOR, R.COMMON, "skin_lahmacun"),
	_make("sineklik", "Sineklik", "Debug'in atasi.", S.CURSOR, R.COMMON, "skin_sineklik"),
	_make("erimis_ok", "Erimis Ok", "Laptopun ustunde unutulmus.", S.CURSOR, R.COMMON, "skin_erimis"),
	_make("kontrol_kalemi", "Kontrol Kalemi", "Isigi yaniyorsa kacabilirsin.", S.CURSOR, R.RARE, "skin_kontrol"),
	_make("hamsi_ok", "Hamsi Imlec", "Sola kaydir, saga yuzer.", S.CURSOR, R.RARE, "skin_hamsi"),
	_make("kurdan_ok", "Kokteyl Kurdani", "Zeytin bizden, peynir demo surum.", S.CURSOR, R.RARE, "skin_kurdan"),
	_make("protez_parmak", "Nisanli Uzayli Parmagi", "Yuzugu iade etmedi.", S.CURSOR, R.EPIC, "skin_protez"),
	_make("bordro_ucagi", "Bordro Ucagi", "Maas bordrosu nihayet bir ise yaradi.", S.CURSOR, R.EPIC, "skin_bordro"),
	_make("ucube_ok", "Ehlilesmis Ucube", "Isirmiyor. Cok isirmiyor.", S.CURSOR, R.LEGENDARY, "skin_ucube"),
	_make("sardalya_priz", "Sardalya Prizi", "Son kullanma tarihi: dun.", S.POWER_STRIP, R.COMMON, "skin_sardalya_priz"),
	_make("kaset_priz", "Kaset Priz", "Elektrik kesilince kalemle sar.", S.POWER_STRIP, R.RARE, "skin_kaset_priz"),
	_make("tost_priz", "Tost Makinesi Priz", "Kasarli akim, 220 volt.", S.POWER_STRIP, R.RARE, "skin_tost_priz"),
	_make("timsah_priz", "Timsah Priz", "Fisi takarken elini say.", S.POWER_STRIP, R.EPIC, "skin_timsah_priz"),
	_make("ucube_priz", "Ucube Priz", "Uc yuva, uc goz, sifir garanti.", S.POWER_STRIP, R.LEGENDARY, "skin_ucube_priz"),

	_make("intern_kolili", "Kolili Stajyer", "Isten cikarma kolisi ilk gun verildi.", S.BOT, R.COMMON, "intern"),
	_make("intern_ninja", "Ninja Stajyer", "Mesai bitince goren olmamis.", S.BOT, R.RARE, "intern"),
	_make("intern_astronot", "Uzay Stajyeri", "Yol ve yemek uzayda da yok.", S.BOT, R.EPIC, "intern"),
	_make("intern_solucan", "Solucan Konservesi", "Icindekiler: stajyer, solucan, tuz.", S.BOT, R.COMMON, "intern"),
	_make("intern_tekgoz", "Tek Goz Stajyer", "Mesaiyi gozunu kirpmadan bitirir.", S.BOT, R.RARE, "intern"),
	_make("intern_ahtapot", "Ahtapot Kafa", "Sekiz kol, sifir sigorta.", S.BOT, R.LEGENDARY, "intern"),
	_make("reply_bot_guvercin", "Posta Guvercini", "CC'ye butun meydani ekledi.", S.BOT, R.COMMON, "reply_bot"),
	_make("reply_bot_faks", "Faks Canavari", "Kagit sikisti, duygular da.", S.BOT, R.RARE, "reply_bot"),
	_make("reply_bot_ari", "Spam Arisi", "Vizir vizir abonelikten cikamazsin.", S.BOT, R.EPIC, "reply_bot"),
	_make("reply_bot_beyin", "Kavanoz Beyin", "Tek basina dusunuyor, herkese gonderiyor.", S.BOT, R.COMMON, "reply_bot"),
	_make("reply_bot_medusa", "Deniz Anasi Mudur", "Dokundugu maili yakar.", S.BOT, R.EPIC, "reply_bot"),
	_make("reply_bot_melek", "Kutsal CC Melegi", "KORKMA. Seni de bilgiye ekledim.", S.BOT, R.LEGENDARY, "reply_bot"),
	_make("guard_plaj", "Plaj Dayisi", "Sezlonglar rezerve hemserim.", S.BOT, R.RARE, "guard"),
	_make("guard_noel", "Noel Dayi", "Bacadan girene terlik.", S.BOT, R.EPIC, "guard"),
	_make("guard_mantar", "Mantar Dayi", "Rutubetten degil, bilerek cikti.", S.BOT, R.COMMON, "guard"),
	_make("guard_kalamar", "Kalamar Dayi", "Biyiklari kendi cayini karistiriyor.", S.BOT, R.RARE, "guard"),
	_make("guard_ciftkafa", "Cift Kafali Dayi", "Biri uyur, oteki sikayet eder.", S.BOT, R.EPIC, "guard"),
	_make("guard_robodayi", "RoboDayi", "Yuzde 80 celik, yuzde 20 cay.", S.BOT, R.LEGENDARY, "guard"),

	_make("roach_normal_zombi", "Zombi Kiraci", "Oldu ama evi bosaltmadi.", S.ENEMY, R.COMMON, "roach_normal"),
	_make("roach_baby_ordek", "Ordek Yavru", "Vrak degil, crack.", S.ENEMY, R.COMMON, "roach_baby"),
	_make("clippy_yilan", "Yilan Clippy", "Sssana yardim edeyim mi?", S.ENEMY, R.COMMON, "clippy"),
	_make("capacitor_mum", "Dogum Gunu Mumu", "Ufleyince patlar, dilek tut.", S.ENEMY, R.COMMON, "capacitor"),
	_make("roach_fast_vampir", "Vampir Psikopat", "Sarimsakli cips yemez.", S.ENEMY, R.RARE, "roach_fast"),
	_make("roach_sniper_korsan", "Korsan Sniper", "Lisanssiz yazilim, lisanssiz tufek.", S.ENEMY, R.RARE, "roach_sniper"),
	_make("captcha_ressam", "Ressam CAPTCHA", "Trafik isigi iceren kareleri boya.", S.ENEMY, R.RARE, "captcha"),
	_make("popup_piyango", "Piyango Popup", "1.000.000. ziyaretci yine sensin.", S.ENEMY, R.RARE, "popup"),
	_make("null_pointer_hayalet", "Hayalet Pointer", "Serbest birakildi, hala geziyor.", S.ENEMY, R.RARE, "null_pointer"),
	_make("roach_tank_kaplica", "Kaplica Dayisi", "Ordek simit aile yadigari.", S.ENEMY, R.EPIC, "roach_tank"),
	_make("roach_carrier_dondurmaci", "Dondurma Dolmusu", "Iki top bocek, bir top fistik.", S.ENEMY, R.EPIC, "roach_carrier"),
	_make("deepfake_palyaco", "Palyaco Deepfake", "Burun gercek, gerisi render.", S.ENEMY, R.EPIC, "deepfake"),
	_make("firewall_buz", "Buz Duvari", "Atesi cikti, buz koydular.", S.ENEMY, R.LEGENDARY, "firewall"),

	_make("roach_baby_kavanoz", "Kavanoz Yavru", "Tursu suyunda buyutuldu.", S.ENEMY, R.COMMON, "roach_baby"),
	_make("null_pointer_parazit", "Parazitli Ok", "Isaret eden o degil, solucanlari.", S.ENEMY, R.COMMON, "null_pointer"),
	_make("captcha_disli", "Disli CAPTCHA", "Robot degilsen elini uzat.", S.ENEMY, R.COMMON, "captcha"),
	_make("roach_normal_karinagiz", "Karni Agizli Kiraci", "Kirayi degil, ev sahibini yedi.", S.ENEMY, R.RARE, "roach_normal"),
	_make("roach_fast_sapgoz", "Sap Gozlu Psikopat", "Uc gozu var, ucu de sende.", S.ENEMY, R.RARE, "roach_fast"),
	_make("clippy_kirkayak", "Kirkayak Clippy", "Kirk konuda yardim edebilir.", S.ENEMY, R.RARE, "clippy"),
	_make("capacitor_gozkulesi", "Goz Kulesi", "Voltaji gozunden anliyor.", S.ENEMY, R.RARE, "capacitor"),
	_make("roach_tank_sumuk", "Sumuk Dayi", "Icindeki balik hala konusuyor.", S.ENEMY, R.EPIC, "roach_tank"),
	_make("roach_sniper_tekgoz", "Goz Migferli Sniper", "Nisan almiyor, sadece bakiyor.", S.ENEMY, R.EPIC, "roach_sniper"),
	_make("popup_etten", "Etten Popup", "Kapat tusu da canli.", S.ENEMY, R.EPIC, "popup"),
	_make("roach_carrier_salyangoz", "Salyangoz Dolmus", "Son durak: hala yolda.", S.ENEMY, R.EPIC, "roach_carrier"),
	_make("deepfake_dokunac", "Dokunac Suratli", "Render yarida kaldi, dokunac cikti.", S.ENEMY, R.LEGENDARY, "deepfake"),
	_make("firewall_agiz", "Agizli Duvar", "Paketleri inceliyor. Cigneyerek.", S.ENEMY, R.LEGENDARY, "firewall"),

	_make("acc_baret", "Baret", "Santiye sefi staj imzaladi.", S.ACC_BOT, R.COMMON, "acc_baret", "head"),
	_make("acc_parti", "Parti Sapkasi", "Fazla mesai kutlamasi.", S.ACC_BOT, R.COMMON, "acc_parti", "head"),
	_make("acc_pervane", "Pervaneli Sapka", "Ucmuyor ama havasi var.", S.ACC_BOT, R.RARE, "acc_pervane", "head"),
	_make("acc_bitki", "Masa Bitkisi", "Sulayan yok, buyuyor.", S.ACC_BOT, R.RARE, "acc_bitki", "head"),
	_make("acc_piksel_gozluk", "Piksel Gozluk", "Deploy cuma gunu yapildi.", S.ACC_BOT, R.EPIC, "acc_piksel_gozluk", "face"),
	_make("acc_hale", "Maassiz Melek Halesi", "Karsiligini ahirette alacak.", S.ACC_BOT, R.LEGENDARY, "acc_hale", "float"),
	_make("acc_tirtil", "Kafa Tirtili", "Kelebek olunca haber verecek.", S.ACC_BOT, R.COMMON, "acc_tirtil", "head"),
	_make("acc_tavuk", "Kulucka Tavuk", "Yumurta sende, sorumluluk da.", S.ACC_BOT, R.COMMON, "acc_tavuk", "head"),
	_make("acc_yayli_goz", "Yayli Goz", "Maasi gorunce firladi.", S.ACC_BOT, R.RARE, "acc_yayli_goz", "face"),
	_make("acc_sapgoz", "Sap Gozler", "Arkandan is ceviren kalmaz.", S.ACC_BOT, R.RARE, "acc_sapgoz", "head"),
	_make("acc_beyin", "Acik Beyin", "Hava alsin diye actilar.", S.ACC_BOT, R.EPIC, "acc_beyin", "head"),
	_make("acc_ahtapot", "Kafadan Bacakli", "Sapka sandin, o seni giydi.", S.ACC_BOT, R.EPIC, "acc_ahtapot", "head"),
	_make("acc_mimik", "Isiran Sapka", "Beden: senin kafan kadar.", S.ACC_BOT, R.LEGENDARY, "acc_mimik", "head"),
	_make("acc_ufo", "Kisisel UFO", "Kacirmaya geldi, vazgecti.", S.ACC_BOT, R.LEGENDARY, "acc_ufo", "float"),
	_make("acc_burun", "Palyaco Burnu", "Sikinca tik sesi cikar.", S.ACC_ENEMY, R.COMMON, "acc_burun", "nose"),
	_make("acc_huni", "Trafik Hunisi", "Dikkat, bocek calismasi.", S.ACC_ENEMY, R.COMMON, "acc_huni", "head"),
	_make("acc_tencere", "Tencere Migfer", "Icinde dunku pilav var.", S.ACC_ENEMY, R.RARE, "acc_tencere", "head"),
	_make("acc_uc_d", "3D Gozluk", "Seni iki tane goruyor.", S.ACC_ENEMY, R.RARE, "acc_uc_d", "face"),
	_make("acc_kovboy", "Kovboy Sapkasi", "Bu priz ikimize dar.", S.ACC_ENEMY, R.EPIC, "acc_kovboy", "head"),
	_make("acc_hedef", "BANA VUR Tabelasi", "Kendi isteyerek yazdirdi.", S.ACC_ENEMY, R.LEGENDARY, "acc_hedef", "float"),
	_make("acc_dil", "Uzun Dil", "Terliginin tadina bakti.", S.ACC_ENEMY, R.COMMON, "acc_dil", "nose"),
	_make("acc_takma_dis", "Takir Takma Dis", "Sahibi hala ariyor.", S.ACC_ENEMY, R.COMMON, "acc_takma_dis", "float"),
	_make("acc_orumcek_goz", "Fazladan Gozler", "Alti goz, yine de terligi gormedi.", S.ACC_ENEMY, R.RARE, "acc_orumcek_goz", "face"),
	_make("acc_boynuz", "Yanan Boynuz", "Klimayi acan yok.", S.ACC_ENEMY, R.RARE, "acc_boynuz", "head"),
	_make("acc_fener", "Fener Baligi Lambasi", "Isiga gel. Gelme. Gel.", S.ACC_ENEMY, R.EPIC, "acc_fener", "head"),
	_make("acc_yilan_sac", "Yilan Peruk", "Kuafor istifa etti.", S.ACC_ENEMY, R.EPIC, "acc_yilan_sac", "head"),
	_make("acc_parazit", "Yuz Paraziti", "Sadece sarilmak istiyor.", S.ACC_ENEMY, R.LEGENDARY, "acc_parazit", "face"),
	_make("charm_nazar", "Nazar Boncugu", "Kem goze, kem lag'e.", S.ACC_CURSOR, R.COMMON, "charm_nazar", "hang"),
	_make("charm_cay", "Sallama Cay", "Sallandikca demlenir.", S.ACC_CURSOR, R.COMMON, "charm_cay", "hang"),
	_make("charm_balon", "Surat Asan Balon", "Birakirsan bir daha gelmez.", S.ACC_CURSOR, R.RARE, "charm_balon", "balloon"),
	_make("charm_silindir", "Mini Silindir Sapka", "Tiklamadan once selam verir.", S.ACC_CURSOR, R.RARE, "charm_silindir", "perch"),
	_make("charm_sinek", "Sadik Sinek", "Kovdukca baglandi.", S.ACC_CURSOR, R.EPIC, "charm_sinek", "orbit"),
	_make("charm_disko", "Disko Topu", "Her tik bir dugun.", S.ACC_CURSOR, R.LEGENDARY, "charm_disko", "hang"),
	_make("charm_solucan", "Masa Solucani", "Imlecin ucunda yasiyor, kira vermiyor.", S.ACC_CURSOR, R.COMMON, "charm_solucan", "perch"),
	_make("charm_takma_dis", "Sarkik Takma Dis", "Sallandikca dedikodu yapar.", S.ACC_CURSOR, R.COMMON, "charm_takma_dis", "hang"),
	_make("charm_goz", "Sarkik Goz", "Gozun arkada kalmasin.", S.ACC_CURSOR, R.RARE, "charm_goz", "hang"),
	_make("charm_pirana", "Ucan Pirana", "Parmagina yakin durma.", S.ACC_CURSOR, R.RARE, "charm_pirana", "orbit"),
	_make("charm_ahtapot", "Cep Ahtapotu", "Sekiz tik ayni anda.", S.ACC_CURSOR, R.EPIC, "charm_ahtapot", "hang"),
	_make("charm_yarasa", "Tek Goz Yarasa", "Gece mesaisine kaliyor.", S.ACC_CURSOR, R.EPIC, "charm_yarasa", "orbit"),
	_make("charm_beyin", "Beyin Balonu", "Fikirlerin ucup gitmesin.", S.ACC_CURSOR, R.LEGENDARY, "charm_beyin", "balloon"),
	_make("charm_el", "Avuctaki Goz", "Tiklamadan once sana danisir.", S.ACC_CURSOR, R.LEGENDARY, "charm_el", "perch"),
]
static var _index: Dictionary[String, SkinData] = {}
static var _trims: Dictionary[String, Rect2] = {}


## file: imleç ve prizde dosya adı, BOT ve ENEMY'de giyecek karakter, aksesuarda dosya adı.
static func _make(id: String, title: String, desc: String, slot: SkinData.Slot, rarity: SkinData.Rarity, file: String, fit := "") -> SkinData:
	var skin := SkinData.new()
	skin.id = id
	skin.display_name = title
	skin.desc = desc
	skin.slot = slot
	skin.rarity = rarity
	skin.fit = fit
	skin.key = SLOT_KEYS[slot]
	match slot:
		S.CURSOR:
			skin.sprite_path = "res://assets/sprites/skins/cursors/%s.png" % file
		S.POWER_STRIP:
			skin.sprite_path = "res://assets/sprites/skins/base/%s.png" % file
		S.BOT, S.ENEMY:
			skin.key = file
			skin.sprite_path = "res://assets/sprites/skins/cast/%s.png" % id
		_:
			skin.sprite_path = "res://assets/sprites/skins/acc/%s.png" % file
	skin.accent_color = COLORS[rarity]
	return skin


static func by_id(id: String) -> SkinData:
	if _index.is_empty():
		for skin in all:
			_index[skin.id] = skin
	return _index.get(id)


static func by_slot(slot: int) -> Array[SkinData]:
	return all.filter(func(skin: SkinData) -> bool: return skin.slot == slot)


## Kusturmatik'in verdiği skinler: yalnız imleçler.
static func prizes() -> Array[SkinData]:
	return by_slot(S.CURSOR)


## Bir şey takılabilen bütün anahtarlar.
static func keys() -> Array[String]:
	var found: Array[String] = ["cursor", "power_strip", "acc_bot", "acc_enemy", "acc_cursor"]
	found.append_array(TARGETS.keys())
	return found


## O anahtarda takılı kozmetik, yoksa null.
static func worn(key: String) -> SkinData:
	return by_id(GameManager.equipped_skins.get(key, ""))


## Şu anki hareket karesi; pozdan ve oyun hızından bağımsızdır.
static func beat() -> int:
	return int(Time.get_ticks_msec() * PACE) % PHASES


## Kozmetiğin o anki görüntüsü. frame karakterin pozudur, phase verilmezse zamandan gelir.
static func icon(skin: SkinData, frame := 0, phase := -1) -> Texture2D:
	var region := _region(skin, frame, beat() if phase < 0 else phase)
	return Art.cut(skin.sprite_path, region)


## Envanter simgesi: karakter yerinde yürür, çevresindeki boş pay kırpılır.
static func portrait(skin: SkinData, phase := -1) -> Texture2D:
	if phase < 0:
		phase = beat()
	if not _trims.has(skin.id):
		var sheet := Art.image(skin.sprite_path)
		var room := Rect2i()
		for i in PHASES:
			var used := sheet.get_region(_region(skin, _stride(skin, i), i)).get_used_rect()
			room = used if room.size == Vector2i.ZERO else room.merge(used)
		_trims[skin.id] = Rect2(room)
	var region := _region(skin, _stride(skin, phase), phase)
	var room: Rect2 = _trims[skin.id]
	return Art.cut(skin.sprite_path, Rect2i(Rect2(region.position + Vector2i(room.position), room.size)))


static func _stride(skin: SkinData, phase: int) -> int:
	if skin.key == "deepfake":
		return 1 + int(phase / 3.0)
	return 0 if skin.slot != S.BOT and skin.slot != S.ENEMY or skin.key in ["guard", "reply_bot"] else [0, 1, 2, 2, 3, 0][phase]


static func _region(skin: SkinData, frame: int, phase: int) -> Rect2i:
	var extent := Vector2i(Art.texture(skin.sprite_path).get_size())
	if skin.slot not in [S.BOT, S.ENEMY]:
		extent.x /= PHASES
		return Rect2i(Vector2i(extent.x * phase, 0), extent)
	var grid := CastArt.grid(skin.key)
	extent /= grid * Vector2i(1, PHASES)
	return Rect2i(extent * Vector2i(frame % grid.x, grid.y * phase), extent)
