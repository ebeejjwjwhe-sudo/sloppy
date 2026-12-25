class_name W3Lines
extends RefCounted
## BULDOK'un sözleri. "s|" salak hali (köşeden konuşur, oyunu durdurmaz), "l|" LOCK IN hali (oyun durur, tek cümle).
## [EYLEM] yazan yerler o anki tuşla doldurulur.

const TALKS: Dictionary[String, Array] = {
	"tanisma": [
		"s|HAV! Dur. Koku aldım. ...Kendi kokummuş.",
		"s|Ben Buldok. BUL artı .DOC. Aranan her şeyi bulurum. Bir kere doğrusunu bile buldum.",
		"l|Dinle, Disket. Bu deliğin altında slop kaynıyor.",
		"l|Dosyaların arasına saklanmışlar. İn. Bul. Kes.",
		"s|...Ne diyordum? Ha, büyüteç! Bunun ucu hangisi?",
		"s|Merdiven ortada. [w3_down] aşağı kaydırır, [attack] keser. Ben yukarıyı kollarım. Düşmesin diye.",
		"s|Her odanın öbür ucunda bir PARKUR var. Oradan zıplaya zıplaya geçeceksin. Ben denedim. İlk basamakta uyudum.",
	],
	"otlak": ["s|Kısayol koyunları! Nereye gittiklerini bilmezler. Sen de sorma, kes.", "s|Asıl iş odanın ÖBÜR ucunda: PARKUR. Tabelayı izle. Okun gösterdiği yön. Ok ne demek biliyorsun di mi?"],
	"parkur": ["s|Bak bunlar TEZGÂH. Yanına gel, ne sattığını kendi söyler. Düğmenin üstünde DUR, alırsın. ZIPLA, şak diye alırsın.", "s|Pati koyduğum en kârlısı. Burnumla hesapladım. Virgülden sonrasını yaladım.", "s|Yeşil BAŞLA kapısından geç, tur başlar. Düşersen son diskete dönersin. Düşmezsen de bana haber ver, inanmam."],
	"ilk_dusus": ["s|Düştün! Yer orada değildi, ben de fark ettim. Kapıda bekleyen disket seni geri veriyor."],
	"cok_dusus": ["s|Ensenden tutup taşıyayım mı? [w3_strip] bas. Süren sekiz saniye uzar, gururun biraz kısalır."],
	"tasindi": ["s|Hop! Annem de beni böyle taşırdı. Ağzında. Üç şehir."],
	"ilk_tur": [
		"l|Dur. Sistem o turu KAYDETTİ.",
		"l|Şu koşan şey sensin. Ama sen buradasın.",
		"s|SEN - Kopya! Bedava işçi! Turunu senin yerine koşar, parayı sana getirir. Daha hızlı koşarsan o da hızlanır.",
		"s|Tezgâhtan yenisini çıkar. Kopyanın kopyasının kopyası biraz... şey oluyor. Kafası filan. Bakma, alınıyorlar.",
	],
	"hareket_duvar": ["s|Artık DUVARDAN zıplıyorsun! Duvara yaslan, [w3_jump]. Ben duvara yaslanınca duvar yıkılıyor."],
	"hareket_cift": ["s|ÇİFT ZIPLAMA! Havadayken bir daha [w3_jump]. Neye basıyorsun orada, hava mı? Havaya basılmaz ki. Neyse."],
	"hareket_atil": ["s|ATILMA! [w3_dash] bas, fırla. Ateşin içinden bile geçersin. Kuyruğun yoksa tabii. Bende var, denemedim."],
	"hareket_turbo": ["s|TURBO tuşuna bastın! Eski bilgisayarlarda vardı bu. Ne işe yaradığını kimse bilmezdi. Koşturuyormuş."],
	"kopya_kafa": ["s|Kendi kafana bastın! Ve ZIPLADIN! Kopyaların merdiven gibi. Aile terbiyesi sıfır, faydası yüz."],
	"altin_yol": ["s|GİZLİ ALTIN KISAYOL! Bütün gelir kalıcı +%10! Her parkurda bir tane saklı. Kokusunu aldım ama yerini unuttum."],
	"altin_madalya": ["l|Altın süre. Kopyaların artık senden hızlı bir şeyi taklit ediyor.", "s|Yani seni! ...Ben de altın madalya aldım bir kere. Çikolataymış."],
	"kazi_kapali": ["s|İskele inmiyor! Usta dedi ki: önce bu odanın parkuru bitsin. Yeğen ama prensipli."],
	"basamak": ["s|İskelede dur, basamak dizsin. Ustası benim yeğen. Ölçü almaz."],
	"kapi_bahce": ["s|Kapı açıldı! Şimdi büyük numara geliyor: FARKLI KAYDET.", "s|Bu odanın dosyasını [w3_copy] ile kopyala, ÖBÜR odanın boş yuvasına [w3_paste] ile yapıştır. Kimseye söyleme, telif var."],
	"bahce": ["s|Pencereler saksıda yetişiyor. Beklersen semirir, çok beklersen patlar. Ben ikisini de denedim."],
	"kopya": ["s|Kopyaladın! Şimdi başka odaya koş, boş yuvaya [w3_paste]. Yol boyunca ıslatma."],
	"ilk_yapis": ["l|Güzel. Kural artık orada da yaşıyor.", "s|Yani koyunlar da... pencereler de... hepsi birbirine... BAŞIM DÖNDÜ. Harika!", "s|Yuvada [w3_strip] ile sökersin. RAM'in bitince karar vermen gerekecek. Ben kararı kuyruğuma sorarım."],
	"kapi_selale": ["s|Aşağıdan su sesi geliyor. Ya da 40 GB'lık bir şey iniyor."],
	"selale": ["s|İnen dosyayı %90'da kes, en semizi o. %100'ü yersen içi boş çıkıyor. Denedim. Üç kere."],
	"kapi_zip": ["s|Bu odadan soğuk geliyor. Klasörün adı 'yeni klasör (4)'. İlk üçüne ne oldu?"],
	"zip": ["l|Işığını kıs, nefesini tut. Tavanda uyuyorlar.", "s|Uykudayken kes, iki kat yer! Ben uykuda olsam kızardım ama."],
	"kapak": ["l|Kokusu buraya kadar geliyor. Bedava olan hiçbir şey bedava değildir.", "s|İçeride bir kurulum sihirbazı var. Simgeyi iki kere kes, açılır. Bir de arenanın yuvasına kural yapıştırabilirsin, orası RAM yemiyor!"],
	"boss": ["s|SAKIN İLERİ'YE BASMA! ...Kendisi basıyor. Zıpla o zaman!"],
	"takildi": ["s|%99'da takıldı! ŞİMDİ! Yumuşadı! Isır! Yani kes!"],
	"ofke": ["l|Yeniden başlatıyor. Artık oyun oynamıyor. Sen de oynama."],
	"kaybetti": ["s|Seni kaldırdım. Aslında başka bir şeyi arıyordum ama sen çıktın.", "s|Sözleşme gelince yüksek yere çık. İLERİ derken zıpla. %99'da vur. Sırayla. Ben sırayı karıştırırım, sen karıştırma."],
	"zafer": ["l|Bitti. Temiz iş.", "l|Ama şu kapıya bak. Arkasından gelen koku seninki.", "s|YÖNETİCİ İZNİ kazandın! Gelir iki katı, bir kopya daha. Ben izin almadan da giriyordum gerçi."],
	"devami": ["l|C:\\Resimlerim. İçeride senin bir kopyan var. Adı 'SEN - Kopya (2)'.", "s|Kapı henüz yüklenmedi. %3'te. Ben burada beklerim, sen otlağa dön."],
	"yavru": ["s|YAVRU ALDIN! Benim yeğen! Ya da kardeşim! Sen yokken de avlanır, mamasını kendi bulur."],
	"kart": ["s|[tree] ile defteri aç, orada kart var. Veresiye yazıyorlar. Ödeyen yok, bilgin olsun."],
	"carpti": ["s|Çarpınca cebinden para döktün. Topladım. Yedim. Metalmiş."],
	"karisim_6": ["s|Altı karışım! Yarısı! Matematiğim iyidir, parmağım yok ama."],
	"karisim_12": ["l|On iki karışım. Bütün izleri buldun.", "s|Bana bir şey bırakmadın. Gurur duyuyorum. Bir de açım."],
	"altin": ["s|ALTIN KISAYOL! Kovala! Ben de kovalardım ama nereye gideceğini bilmiyorum. O da bilmiyor."],
}
## Sinema penceresinde görünen adlar (replay_ui.gd).
const TITLES: Dictionary[String, String] = {
	"tanisma": "BULDOK: HAV!", "otlak": "KISAYOL OTLAĞI", "parkur": "PARKUR VE TEZGÂH", "ilk_dusus": "İLK DÜŞÜŞ", "cok_dusus": "TAŞIYAYIM MI?", "tasindi": "ENSEDEN TAŞIMA", "ilk_tur": "SEN - KOPYA",
	"hareket_duvar": "DUVAR ZIPLAMASI", "hareket_cift": "ÇİFT ZIPLAMA", "hareket_atil": "ATILMA", "hareket_turbo": "TURBO TUŞU", "kopya_kafa": "KENDİ KAFANA BASTIN", "altin_yol": "GİZLİ ALTIN KISAYOL",
	"altin_madalya": "ALTIN SÜRE", "kazi_kapali": "PRENSİPLİ YEĞEN", "basamak": "İSKELE", "kapi_bahce": "FARKLI KAYDET", "bahce": "PENCERE BAHÇESİ", "kopya": "KOPYALADIN", "ilk_yapis": "İLK YAPIŞTIRMA",
	"kapi_selale": "SU SESİ", "selale": "İNDİRME ŞELALESİ", "kapi_zip": "SOĞUK ODA", "zip": "ZIP MAĞARASI", "kapak": "BEDAVA KOKUSU", "boss": "KURULUM SİHİRBAZI", "takildi": "%99", "ofke": "YENİDEN BAŞLATIYOR",
	"kaybetti": "KALDIRDIM SENİ", "zafer": "TEMİZ İŞ", "devami": "SEN - KOPYA (2)", "yavru": "YEĞEN", "kart": "VERESİYE", "carpti": "METALMİŞ", "karisim_6": "ALTI KARIŞIM", "karisim_12": "ON İKİ KARIŞIM", "altin": "ALTIN KISAYOL",
}
## Buldok'a masaüstünde yaklaşınca.
const IDLE: Array[String] = [
	"Büyüteci ters tuttuğumu söylüyorlar. Ben dünyayı ters tutuyorum.", "Aradığın şey en son baktığın yerdedir. Çünkü bulunca aramayı bırakırsın. FELSEFE!",
	"Bir gün kendi kuyruğumu bulacağım. Dosya boyutunu not ettim.", "Çöp kutusundan geldin ya, orada kemik var mıydı?",
	"Bu duvar kâğıdını Ana Model çizmiş. Altı bacaklı KEDİ! ...Neden senin kokun geliyor?", "Sana bir sır: 'yeni klasör' aslında eskidir.",
]


static func fill(words: String) -> String:
	var result := words
	for action: String in ["w3_jump", "w3_dash", "w3_down", "w3_copy", "w3_paste", "w3_strip", "attack", "tree", "slopdex"]:
		result = result.replace("[%s]" % action, "[%s]" % key_name(action))
	return result


static func key_name(action: String) -> String:
	if action.begins_with("w3_"):
		return OS.get_keycode_string(W3Input.KEYS[StringName(action)][0])
	return SettingsManager.key_name(StringName(action))