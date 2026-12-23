class_name SkinCatalog
extends RefCounted
## Kasadan çıkan bütün kozmetikler. Görselleri tools/build_skins.py üretir (ilk 15'i hariç).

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
const S := SkinData.Slot
const R := SkinData.Rarity
static var all: Array[SkinData] = [
	_make("eksik_cur", "Eksik .cur", "Texture bulunamadi, yine de vuruyor.", S.CURSOR, R.COMMON, "eksik_cur.png"),
	_make("terminal_satiri", ">_ Satiri", "sudo apt-get ye", S.CURSOR, R.RARE, "terminal_cursor.png"),
	_make("clr_cmos", "CLR_CMOS", "CMOS'u temizler. Hayati da.", S.CURSOR, R.RARE, "clr_cmos.png"),
	_make("yedi_parmak", "Yedi Parmak", "Training data'dan fazla parmak cikti.", S.CURSOR, R.EPIC, "yedi_parmak.png"),
	_make("end_task", "End Task", "Bu program yanit vermiyor. Sen de vermiyorsun.", S.CURSOR, R.LEGENDARY, "end_task.png"),
	_make("donmus_kum_saati", "Donmus Kum Saati", "Yukleme %99'da emekli oldu.", S.CURSOR, R.COMMON, "kum_saati"),
	_make("kacak_oem_ok", "Kacak OEM Ok", "Filigrani silmek icin Windows'u etkinlestir.", S.CURSOR, R.COMMON, "oem_ok"),
	_make("tekli_priz", "Tekli Priz", "Iki yuva bantla garanti altinda.", S.POWER_STRIP, R.COMMON, "tekli_priz"),
	_make("raid_damlasi", "Raid Damlasi Imlec", "Bocekler bu imleci engelledi.", S.CURSOR, R.RARE, "raid_ok"),
	_make("ibeam_kirigi", "I-Beam Kirigi", "Kalın yazıya dayanamadı.", S.CURSOR, R.RARE, "ibeam"),
	_make("pasli_priz", "Pasli Uclu Priz", "Topraklama yerine tetanos.", S.POWER_STRIP, R.RARE, "pasli_priz"),
	_make("bsod_kursor", "Mavi Ekran Kursori", "Bilgisayarin bir sorunla karsilasti. :)", S.CURSOR, R.EPIC, "bsod_ok"),
	_make("ups_prizi", "UPS Prizi", "Kesintisiz bip sesi garantili.", S.POWER_STRIP, R.EPIC, "ups_priz"),
	_make("missingno_ok", "Missingno Ok", "Dokunun. Garanti kapsamindan cikin.", S.CURSOR, R.LEGENDARY, "missingno"),
	_make("altin_priz", "Altin Kaplama Uclu Priz", "Faturasi da altinla geliyor.", S.POWER_STRIP, R.LEGENDARY, "altin_priz"),

	_make("lahmacun_ok", "Lahmacun Dilimi", "Limonu sag tikta.", S.CURSOR, R.COMMON, "lahmacun"),
	_make("sineklik", "Sineklik", "Debug'in atasi.", S.CURSOR, R.COMMON, "sineklik"),
	_make("erimis_ok", "Erimis Ok", "Laptopun ustunde unutulmus.", S.CURSOR, R.COMMON, "erimis"),
	_make("kontrol_kalemi", "Kontrol Kalemi", "Isigi yaniyorsa kacabilirsin.", S.CURSOR, R.RARE, "kontrol"),
	_make("hamsi_ok", "Hamsi Imlec", "Sola kaydir, saga yuzer.", S.CURSOR, R.RARE, "hamsi"),
	_make("kurdan_ok", "Kokteyl Kurdani", "Zeytin bizden, peynir demo surum.", S.CURSOR, R.RARE, "kurdan"),
	_make("protez_parmak", "Nisanli Uzayli Parmagi", "Yuzugu iade etmedi.", S.CURSOR, R.EPIC, "protez"),
	_make("bordro_ucagi", "Bordro Ucagi", "Maas bordrosu nihayet bir ise yaradi.", S.CURSOR, R.EPIC, "bordro"),
	_make("ucube_ok", "Ehlilesmis Ucube", "Isirmiyor. Cok isirmiyor.", S.CURSOR, R.LEGENDARY, "ucube"),
	_make("sardalya_priz", "Sardalya Prizi", "Son kullanma tarihi: dun.", S.POWER_STRIP, R.COMMON, "sardalya_priz"),
	_make("kaset_priz", "Kaset Priz", "Elektrik kesilince kalemle sar.", S.POWER_STRIP, R.RARE, "kaset_priz"),
	_make("tost_priz", "Tost Makinesi Priz", "Kasarli akim, 220 volt.", S.POWER_STRIP, R.RARE, "tost_priz"),
	_make("timsah_priz", "Timsah Priz", "Fisi takarken elini say.", S.POWER_STRIP, R.EPIC, "timsah_priz"),
	_make("ucube_priz", "Ucube Priz", "Uc yuva, uc goz, sifir garanti.", S.POWER_STRIP, R.LEGENDARY, "ucube_priz"),

	_make("intern_kolili", "Kolili Stajyer", "Isten cikarma kolisi ilk gun verildi.", S.BOT, R.COMMON, "intern"),
	_make("intern_ninja", "Ninja Stajyer", "Mesai bitince goren olmamis.", S.BOT, R.RARE, "intern"),
	_make("intern_astronot", "Uzay Stajyeri", "Yol ve yemek uzayda da yok.", S.BOT, R.EPIC, "intern"),
	_make("reply_bot_guvercin", "Posta Guvercini", "CC'ye butun meydani ekledi.", S.BOT, R.COMMON, "reply_bot"),
	_make("reply_bot_faks", "Faks Canavari", "Kagit sikisti, duygular da.", S.BOT, R.RARE, "reply_bot"),
	_make("reply_bot_ari", "Spam Arisi", "Vizir vizir abonelikten cikamazsin.", S.BOT, R.EPIC, "reply_bot"),
	_make("guard_plaj", "Plaj Dayisi", "Sezlonglar rezerve hemserim.", S.BOT, R.RARE, "guard"),
	_make("guard_noel", "Noel Dayi", "Bacadan girene terlik.", S.BOT, R.EPIC, "guard"),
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

	_make("acc_baret", "Baret", "Santiye sefi staj imzaladi.", S.ACC_BOT, R.COMMON, "acc_baret", "head"),
	_make("acc_parti", "Parti Sapkasi", "Fazla mesai kutlamasi.", S.ACC_BOT, R.COMMON, "acc_parti", "head"),
	_make("acc_pervane", "Pervaneli Sapka", "Ucmuyor ama havasi var.", S.ACC_BOT, R.RARE, "acc_pervane", "head"),
	_make("acc_bitki", "Masa Bitkisi", "Sulayan yok, buyuyor.", S.ACC_BOT, R.RARE, "acc_bitki", "head"),
	_make("acc_piksel_gozluk", "Piksel Gozluk", "Deploy cuma gunu yapildi.", S.ACC_BOT, R.EPIC, "acc_piksel_gozluk", "face"),
	_make("acc_hale", "Maassiz Melek Halesi", "Karsiligini ahirette alacak.", S.ACC_BOT, R.LEGENDARY, "acc_hale", "float"),
	_make("acc_burun", "Palyaco Burnu", "Sikinca tik sesi cikar.", S.ACC_ENEMY, R.COMMON, "acc_burun", "nose"),
	_make("acc_huni", "Trafik Hunisi", "Dikkat, bocek calismasi.", S.ACC_ENEMY, R.COMMON, "acc_huni", "head"),
	_make("acc_tencere", "Tencere Migfer", "Icinde dunku pilav var.", S.ACC_ENEMY, R.RARE, "acc_tencere", "head"),
	_make("acc_uc_d", "3D Gozluk", "Seni iki tane goruyor.", S.ACC_ENEMY, R.RARE, "acc_uc_d", "face"),
	_make("acc_kovboy", "Kovboy Sapkasi", "Bu priz ikimize dar.", S.ACC_ENEMY, R.EPIC, "acc_kovboy", "head"),
	_make("acc_hedef", "BANA VUR Tabelasi", "Kendi isteyerek yazdirdi.", S.ACC_ENEMY, R.LEGENDARY, "acc_hedef", "float"),
	_make("charm_nazar", "Nazar Boncugu", "Kem goze, kem lag'e.", S.ACC_CURSOR, R.COMMON, "charm_nazar", "hang"),
	_make("charm_cay", "Sallama Cay", "Sallandikca demlenir.", S.ACC_CURSOR, R.COMMON, "charm_cay", "hang"),
	_make("charm_balon", "Surat Asan Balon", "Birakirsan bir daha gelmez.", S.ACC_CURSOR, R.RARE, "charm_balon", "balloon"),
	_make("charm_silindir", "Mini Silindir Sapka", "Tiklamadan once selam verir.", S.ACC_CURSOR, R.RARE, "charm_silindir", "perch"),
	_make("charm_sinek", "Sadik Sinek", "Kovdukca baglandi.", S.ACC_CURSOR, R.EPIC, "charm_sinek", "orbit"),
	_make("charm_disko", "Disko Topu", "Her tik bir dugun.", S.ACC_CURSOR, R.LEGENDARY, "charm_disko", "hang"),
]
static var _index: Dictionary[String, SkinData] = {}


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
			skin.sprite_path = "res://assets/sprites/cursors/" + file if file.ends_with(".png") else "res://assets/sprites/skins/cursors/skin_%s.png" % file
		S.POWER_STRIP:
			skin.sprite_path = "res://assets/sprites/skins/base/skin_%s.png" % file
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


## Bir şey takılabilen bütün anahtarlar.
static func keys() -> Array[String]:
	var found: Array[String] = ["cursor", "power_strip", "acc_bot", "acc_enemy", "acc_cursor"]
	found.append_array(TARGETS.keys())
	return found


## O anahtarda takılı kozmetik, yoksa null.
static func worn(key: String) -> SkinData:
	return by_id(GameManager.equipped_skins.get(key, ""))


## Karakter skinlerinde kare numarası verilebilir, ötekiler tek karedir.
static func icon(skin: SkinData, frame := 1) -> Texture2D:
	var texture := Art.texture(skin.sprite_path)
	if skin.slot not in [S.BOT, S.ENEMY]:
		return texture
	var grid := CastArt.grid(skin.key)
	var face := AtlasTexture.new()
	face.atlas = texture
	var extent := texture.get_size() / Vector2(grid)
	face.region = Rect2(Vector2(extent.x * (frame % grid.x), 0), extent)
	return face
