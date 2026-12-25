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
	],
	"otlak": ["s|Kısayol koyunları! Nereye gittiklerini bilmezler. Sen de sorma, kes.", "s|Yerdeki plakaların üstünde DUR. Paran varsa kendisi alır. Ben de öyle alışveriş yapıyorum."],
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
## Buldok'a masaüstünde yaklaşınca.
const IDLE: Array[String] = [
	"Büyüteci ters tuttuğumu söylüyorlar. Ben dünyayı ters tutuyorum.", "Aradığın şey en son baktığın yerdedir. Çünkü bulunca aramayı bırakırsın. FELSEFE!",
	"Bir gün kendi kuyruğumu bulacağım. Dosya boyutunu not ettim.", "Çöp kutusundan geldin ya, orada kemik var mıydı?",
	"Bu duvar kâğıdını Ana Model çizmiş. Altı bacaklı KEDİ! ...Neden senin kokun geliyor?", "Sana bir sır: 'yeni klasör' aslında eskidir.",
]


static func fill(words: String) -> String:
	var result := words
	for action: String in ["w3_down", "w3_copy", "w3_paste", "w3_strip", "attack", "tree", "slopdex"]:
		result = result.replace("[%s]" % action, "[%s]" % key_name(action))
	return result


static func key_name(action: String) -> String:
	if action.begins_with("w3_"):
		return OS.get_keycode_string(W3Input.KEYS[StringName(action)][0])
	return SettingsManager.key_name(StringName(action))