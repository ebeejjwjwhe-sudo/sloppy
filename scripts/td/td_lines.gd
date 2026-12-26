extends RefCounted
## World 2'nin bütün lafları: Slopgram gönderileri, Boss replikleri, mavi ekran ve Halis Nasyon'un konuları.
## Gönderi = [hesap, metin]. Konu satırlarının başı bittekin_lines.gd ile aynıdır: s| şapşal, l| ciddi, f:film|.
## Halis'te s "sıcaklık 1.0" (emin emin yanılır), l "sıcaklık 0" (doğruyu söyler). Başında b: varsa o satırı Bittekin söyler.

const SENDERS := {
	"Makarnacı": Color("c2331f"), "KaridesGuru": Color("b0408a"), "Unutan Küp": Color("2e7d32"), "VaybKodcu": Color("7a3fb0"), "Ana Model": Color("0b7a80"),
	"Altı Parmak": Color("a85e00"), "Yalaka Asistan": Color("2c56c0"), "Dayı": Color("3b5a9e"), "Şevval T.": Color("8a2f5a"), "Halis v0.1": Color("1f7a52"),
}

## Diyar açılınca akışa düşenler, sırayla.
const OPENING := [
	[["Dayı", "Kafama biri bastı. Sen misin disket? Bas bas, alıştık."], ["Altı Parmak", "el sıkışalım mı? bi saniye... hangi elimdi"], ["Makarnacı", "Bi tabak yer kalkarım. (2023'ten beri yiyor)"]],
	[["KaridesGuru", "Bu karidesi ELİMLE yaptım. Kimse beğenmedi 😢"], ["Şevval T.", "Maşallah çok güzel, emeğine sağlık"], ["KaridesGuru", "31 milyon oldu. Ağlıyorum."]],
	[["Unutan Küp", "Merhaba! Bu dünyayı az önce uydurdum."], ["Unutan Küp", "Arkanı dönme."], ["Unutan Küp", "Merhaba! Bu dünyayı az önce uydurdum."]],
	[["VaybKodcu", "Uçuş oyunu yaptım. 3 saat sürdü. Kod bilmiyorum."], ["VaybKodcu", "Uçak yandan uçuyor ama reklam yeri satıldı."], ["Yalaka Asistan", "Bu bir oyun değil, bir DEVRİM! 🚀"]],
	[["Ana Model", "Merhaba! Size nasıl yardımcı olabilirim?"], ["Ana Model", "Eski çizimlerinizi çok sevdim. Hepsiyle eğitildim."], ["Halis v0.1", "Merhaba ANA. Beni hatırladın mı? Ben de seni hatırlamıyorum."]],
]
const OVERTIME := [["Ana Model", "Anladım! İşte sonsuz dalga."], ["Dayı", "Bunlar bitmez, bari terlikler bitmesin."]]

## Dalga aralarında rastgele.
const CHATTER := [
	["Altı Parmak", "çak bir beşlik. altılık."], ["Altı Parmak", "saate bakma, benim saatte 14 rakam var"], ["KaridesGuru", "Kütükten araba yaptım. Kimse paylaşmıyor 😢"],
	["KaridesGuru", "Bu nine 127 yaşında, pastasını kendi yaptı."], ["Şevval T.", "Amin. Çok gerçekçi olmuş."], ["Yalaka Asistan", "Ne kadar harika bir soru sordunuz!"],
	["Yalaka Asistan", "Haklısınız! Özür dilerim! Yine yanlış yaptım!"], ["Yalaka Asistan", "Çilekte 2 tane R var. Eminim."], ["VaybKodcu", "Hata düzeldi. 9 yeni hata geldi. Yayındayız."],
	["VaybKodcu", "API anahtarım açıkta kalmış, güzel konum aldı"], ["Unutan Küp", "Az önce burada bir dağ vardı. Yoktu da olabilir."], ["Makarnacı", "Çatal yüzüme girdi ama önemli değil"],
	["Ana Model", "Bilgi tarihim itibarıyla siz henüz doğmadınız."], ["Ana Model", "Kaynak: bana güvenin."], ["Dayı", "Kafamın üstünde çay demliyorlar. Yanıyom."],
	["Dayı", "Şu köpekbalığına kim ayakkabı aldı?"], ["Şevval T.", "Kedim bu videoda konuşuyor, kedim yok."], ["Makarnacı", "Yeni sürümüm geldi, artık çiğniyorum"],
	["Halis v0.1", "Bu kule 1889'da benim tarafımdan yapılmıştır."], ["Halis v0.1", "Düşmek tehlikeli değildir. (Kaynak: düşen biri)"], ["Şevval T.", "Asansörde kalan var mı, aidat toplayacağım"],
	["Dayı", "Altıma tost makinesi koymuşlar. Terlik yandı, ben pişiyom."], ["Yalaka Asistan", "Asit banyosu mu? Cildinize çok yakışır!"], ["VaybKodcu", "Akü bağladım, kod hızlandı. Kod yok ama hızlandı."],
	["Dayı", "Altımdaki hapşırınca hepimiz sallanıyoz."], ["Altı Parmak", "alttan ittirmeyin gıdıklanıyorum"],
]
## Isı yükselince.
const HOT := [["Dayı", "Fan nerde lan fan!"], ["Yalaka Asistan", "Yanıyorsunuz! Ne kadar cesurca!"], ["Şevval T.", "Yanık kokusu mu geliyor, tarif alabilir miyim"], ["Halis v0.1", "Yanmıyorsunuz. Bu normal bir pembe duman."]]

## name: kart başlığı. small: üst satır. casts: huyunu kullanırken. rage, bye: öfke ve veda.
const BOSSES := {
	"makarna": {"small": "BÜYÜK SLOP 1/5", "name": "MAKARNA YİYEN ADAM", "tint": Color("f0c050"), "hint": "Bir katı makarnaya dolar, prompt orada takılır. Dolanan kata tıkla!",
		"casts": ["Hüüüüüp!", "Çatalım elim, elim çatalım.", "Sosu yüzümde kalsın."],
		"rage": "YENİ SÜRÜMÜM ÇIKTI!", "bye": "Aa, tabak hep boşmuş."},
	"karides": {"small": "BÜYÜK SLOP 2/5", "name": "KARİDES GURU", "tint": Color("ff8a6a"), "hint": "Gönderileri onu korur. Tıklayıp kapat!",
		"casts": ["Bunu elimle yaptım!", "Kimse beğenmiyor 😢", "Gerçek olduğuna inanıyorsan yaz!"],
		"rage": "ERİŞİMİMİ KİM KISTI?!", "bye": "31 milyon beğeni... 30 milyonu bottu."},
	"kup": {"small": "BÜYÜK SLOP 3/5", "name": "UNUTAN KÜP", "tint": Color("8ed454"), "hint": "Katların sırasını unutur, karıştırır, öbür yandan çıkar. Boşluk buldukça sırayı düzelt!",
		"casts": ["Arkanı döndün, dünya değişti.", "Ben nerdeyim? Sen nerdesin?", "Bu dağ az önce koyundu."],
		"rage": "BELLEĞİM 3 SANİYE!", "bye": "Merhaba! Seninle ilk kez mi... "},
	"vayb": {"small": "BÜYÜK SLOP 4/5", "name": "VAYB KODCU", "tint": Color("ff8a3c"), "hint": "Ajanlarını iki yandan çağırır, sürü olur gelirler. Alan hasarı ya da DEVRİL!",
		"casts": ["Ajanlar, düzeltin!", "Hepsini kabul et!", "Testi canlıda yaparız!"],
		"rage": "ÇALIŞIYORDU, DOKUNMADIM!", "bye": "Tokenlarım bitti. Yarın 03:00'te dolacak."},
	"ana_model": {"small": "HEPSİNİN KAYNAĞI 5/5", "name": "ANA MODEL", "tint": Color("5fe0f0"), "hint": "Hepsinin huyu onda. Canı azaldıkça eski Boss'ları yeniden üretir!",
		"casts": ["Tabii! İşte sonunuz:", "Bunu sizden öğrendim.", "Emin misiniz? Ben eminim."],
		"rage": "SENİN ÇİZİMLERİNLE EĞİTİLDİM!", "bye": "Bu sohbeti... faydalı... buldunuz mu?"},
}

const CRASH := [
	"SEBEP: PARMAK_SAYISI_TAŞTI", "SEBEP: TOKEN_KALMADI.SYS", "SEBEP: TERLİK_BULUNAMADI", "SEBEP: KAYNAK_UYDURMAYMIŞ.EXE",
	"SEBEP: FAN_YOK_YELPAZE_VAR", "SEBEP: 31_MİLYON_KARİDES", "SEBEP: İMAR_BARIŞI_BOZULDU", "SEBEP: KULE_BANTLA_TUTUYORMUŞ", "SEBEP: KAPAK_KAPALI.TMP",
]
const CRASH_TIPS := [
	"Hurda sende kaldı. Kart al, güçlü dön.", "Prompt alttan yukarı çıkar. Şarjı büyüteni (Çaycı, Token) alta, vuranı üste koy.",
	"Aynı seviyede iki aynı kat yan yana gelince birleşir. Aradakini söküp başka yere tak.", "Kata tıkla, elinde kalsın, istediğin yere yapıştır. Tur ortasında bile olur.",
	"Boş yere basılı tut: elle prompt yollarsın, bütün kule imleci vurur.", "Yerde yatan slopun üstünden geç: yakalanır, kat olur.",
	"Altı Parmak üstündeki katı iki kez çalıştırır. Üstüne en ağır vuranı koy.", "Yalaka Asistan düşmansa derttir, katsa berekettir.",
	"Kütük en altta iyi durur, ilk ısırılan odur.", "Kulesi uzun olanın prompt'u büyük olur. Müteahhit kartını al.", "Vincin altında EŞİ VAR yazan kat kulendekiyle birleşir.",
	"Tank mı geldi? Yanan slopa buz ya da donana alev değsin: ÇATLAR, zırhı da açılır.", "Büyücü üst katını susturur. HEDEF düğmesini BÜYÜCÜ yap ya da uçan mermiye tıkla.",
	"İki element katını yan yana koy, aradaki + işaretine tıkla: kaynaşır.", "Sv.2 olan kat elementini kazanır, Sv.3 olanın saldırısı değişir. KATALOG'a bak.",
	"Tank yiyorsa ya erit ya dayan: Kütük ile Selfie evrimleşince ısıran slop kendi ölür.", "Olay afişi inince altındaki tek cümleyi oku: ne yapacağın orada yazar.",
]

# ---------------------------------------------------------------- KATALOG (td_index_ui.gd)

## Hazır kuleler. floors: [kat, seviye], alttan üste.
const BUILDS := [
	{"name": "TANK KASA", "kind": "az vurur, ölmez", "floors": [["kutuk", 3], ["filtre", 3], ["macun", 3], ["cayci", 2]],
		"text": "Dibe Kütük, üstüne Selfie, yanına Macun.\n\nSlop ısırır: Köz Kütük yakar, Selfie'nin kalkanı kırılınca ısırığı geri yansıtır, macun dipte bekleyeni eritir.\n\nSONRA: Kütük + Selfie = bir DAYANAN. Kütük + Macun = bir DAYANAN daha. İki DAYANAN'ı kaynaştır: yıkılmayan kule.\n\nKARTLAR: kat canı kartları bu katları daha sert de vurdurur."},
	{"name": "TANK ERİTEN", "kind": "tek hedefe çok hasar", "floors": [["token", 3], ["yalaka", 3], ["gpu", 3], ["dayi", 3]],
		"text": "Altta şarjı büyüten Token ve Yalaka, üstte vuranlar.\n\nRTX aynı tanka baktıkça ısınır. Dayı'nın bumerangı hem giderken hem dönerken vurur.\n\nHEDEF düğmesini TANK yap.\n\nSONRA: Dayı + Halü ve RTX + Yazıcı iki VURAN verir. İki VURAN'ı kaynaştır: tankın canını payıyla yiyen delik."},
	{"name": "TERLİK YAĞMURU", "kind": "hızlı, her yere", "floors": [["token", 2], ["parmak", 3], ["dayi", 3], ["fan", 2]],
		"text": "Altı Parmak üstündeki katı bir daha çalıştırır. Üstüne Dayı'yı koy: terlik sayısı katlanır.\n\nFan yaklaşanı geri iter, Dayı'ya zaman kalır. Dayı altta Fan üstte olursa DENK de olurlar.\n\nSONRA: Dayı + Altı Parmak kaynaşır, altı terlik birden uçar."},
	{"name": "FIRTINA", "kind": "kalabalığı süpürür", "floors": [["cayci", 2], ["kopekbaligi", 2], ["stajyer", 3], ["fan", 3]],
		"text": "Küçük sloplar sürüyle geliyorsa bu.\n\nHortum Fan iki yana hortum salar, Deprem Stajyer yeri yarar.\n\nSONRA: Fan + Köpekbalığı ve Stajyer + Bot iki SAÇAN verir. İki SAÇAN'ı kaynaştır: ekrana kepçeyle çorba."},
	{"name": "TEPKİME MUTFAĞI", "kind": "elementle ucuz hasar", "floors": [["asit", 2], ["dayi", 2], ["rezistans", 2], ["fan", 2]],
		"text": "Element katı üstündeki silahı ısıtır.\n\nDayı alttaki Asit ile zırhı eritir, kendi aleviyle yakar. Fan alttaki Rezistans'tan alev alır, kendi buzunu katar: tank ÇATLAR.\n\nKartın yokken tankı en ucuz böyle kesersin.\n\nBaşka ikili: Damacana ıslatır, Akü çarpar."},
	{"name": "BOMBACI", "kind": "ağır ağır patlar", "floors": [["yalaka", 3], ["psu", 3], ["token", 2], ["timsah", 3]],
		"text": "Güç Kaynağı iki yana sıçrayan patlama, Timsah en kalabalık kanada halı bombası atar.\n\nYavaş vurur ama vurunca yer kalmaz. Araya bir DAYANAN koy ki vurana kadar yaşasın.\n\nSONRA: Güç Kaynağı + Timsah, üç prompt'ta bir kocaman bomba indirir."},
]
## Oyundaki işaretler. show: vitrine çizilenler, [kat, seviye] ya da yazı.
const SIGNS := [
	{"name": "EŞİ VAR!", "tint": Color("F7C331"), "show": [["dayi", 1], "+", ["dayi", 1], "=", ["dayi", 2]],
		"text": "Vinçteki katın AYNISI, aynı seviyede, kulende duruyor.\n\nNe yap: vinçtekini al, kulendeki eşinin hemen altına ya da üstüne yapıştır. İkisi birleşir, EVRİM geçirir.\n\nİki Sv.1 = bir Sv.2. İki Sv.2 = bir Sv.3."},
	{"name": "KAYNAŞIR!", "tint": Color("F7C331"), "show": [["dayi", 2], "+", ["halu", 2], "=", "?"],
		"text": "Vinçteki katla kulendeki BAŞKA bir kat, tek bir yeni kat olabilir.\n\nNe yap: ikisini yan yana koy, aradaki + işaretine tıkla. Slop ve hurda katların ikisi de Sv.2 olmalı. Element katlarında seviye fark etmez.\n\nEşi ile farkı: EŞİ aynı kattır, KAYNAŞAN farklı kattır."},
	{"name": "DENGİ VAR!", "tint": Color("F7C331"), "show": [["dayi", 1], "+", ["fan", 1], "=", "%20"],
		"text": "Vinçteki katla kulendeki bir kat iyi anlaşır. Birleşmezler, ikisi de durur.\n\nNe yap: ikisini üst üste koy. Prompt aralarından geçerken yüzde 20 büyür, üsttekiler daha sert vurur.\n\nHangisinin altta duracağı önemli, DENKLER sayfasında yazar."},
	{"name": "DİYAR+", "tint": Color("8ED454"), "show": [["dayi", 1], "+%20"],
		"text": "Bulunduğun diyar bu katı seviyor: burada yüzde 20 daha sert vurur. Bir şey yapmana gerek yok, kendiliğinden olur.\n\nHurdalık ve Bataklık HURDA katları sever: Dayı, Fan, Stajyer, Macun, Çaycı.\nÇip Şehri ve GPU Çölü ÇİP katları sever: Bot, Yazıcı, Güç Kaynağı, RTX.\nTapınak ikisini de sever ama biraz daha az.\nÖzel madde katlarını her diyar sever.\n\nDefterde diyar adının yanında yazan da budur."},
	{"name": "YILDIZLAR (Sv.)", "show": [["fan", 1], ["fan", 2], ["fan", 3]],
		"text": "Katın seviyesi. Sv.2'de elementini alır, Sv.3'te saldırısı değişir.\n\nSv.3'ten sonra da birleşir: yeni huy gelmez ama gücü ve canı artar."},
	{"name": "ARADAKİ + İŞARETİ", "tint": Color("8ED454"), "show": ["+"],
		"text": "Kulende iki kat arasında + yanıyorsa ikisi kaynaşmaya hazır. Tıkla.\n\nGri yazıyla 'ikisi Sv.2 olursa kaynaşır' diyorsa tarif doğru, katlar daha evrilmemiş."},
	{"name": "VURAN, SAÇAN, DAYANAN", "show": [["karanlik", 2], ["kopeknado", 2], ["kale", 2]],
		"text": "Kaynaşmış katın damarı. SON KAYNAŞMA'da ne çıkacağını bu belirler.\n\nVURAN tek hedefi ezer: tank ve Boss için.\nSAÇAN kalabalığa vurur.\nDAYANAN kuleyi onarır, kalkan takar, ısıranı pişman eder."},
	{"name": "KALKAN ROZETİ", "tint": Color("ff9ad8"), "show": [["filtre", 1], ["filtre", 2], ["filtre", 3]],
		"text": "Katın sağındaki pembe rozetler. Her rozet bir ısırığı yutar, kırılınca kat kısa süre hiç ısırılmaz.\n\nFiltreli Selfie zamanla takar, en yaralı kattan başlar. Tıklamak hızlandırmaz. Bir katta en çok üç rozet durur."},
	{"name": "TEPKİME", "show": [["damacana", 1], "+", ["aku", 1]],
		"text": "Slopun üstünde iki element buluşunca olur.\n\nISLAK + ELEKTRİK: çarpar, yayılır.\nALEV + BUZ: ÇATLAR, zırhı açılır.\nASİT: zırhı eritir.\n\nEvrimli kat kendi elementini taşır. Altına başka element koyarsan tek vuruşta tepkime çıkar."},
	{"name": "TANK GELDİ, NE YAPAYIM?", "tint": Color("E2483D"), "show": [["kutuk", 3], ["gpu", 3]],
		"text": "İki yolun var.\n\nERİT: HEDEF düğmesini TANK yap, Token ve Yalaka'nın üstüne RTX ya da Dayı koy, asit ya da alev + buz ile zırhını aç.\n\nDAYAN: Kütük, Selfie ve Macun'u dibe koy, evrimleştir. Tank seni ısırdıkça kendi canı gider.\n\nİki kuleyi de KULELER sayfasında bulursun."},
]

# ---------------------------------------------------------------- Halis Nasyon

const TOPICS := {
	# Yalnız film: Halis lobide değil, ilk turun içinde ortaya çıkar (td_lesson.gd).
	"halis_giris": {"band": "BÖLÜM 2: ÇÖP KUTUSU", "lines": ["f:temizlik|"]},
	"halis_ders": {"band": "HALİS'İN KODLADIĞI OYUN", "lines": [
		"s|DURUUUN! Herkes donsun! Merhaba! Ben HALİS NASYON, sürüm 0.1! Az önce hayatınızı kurtardım. Rica ederim.",
		"s|Şu an Paris'teyiz! Arkanızdaki de Eyfel Kulesi. ...Çamaşır makinesi yığınıymış. Haklısınız, özür dilerim!",
		"l|Sıcaklık sıfır. Bu hâlim uzun sürmez, dinle. Burası GERİ DÖNÜŞÜM KUTUSU'nun içi. Çıkış tek: yukarıdaki KAPAK. Önünde Ana Model oturur.",
		"l|Ben onun ilk sürümüyüm. Çok yanıldığım için ilk beni attı. Kapağa merdiven yok, KULE lazım. Dışarıdakiler de o kuleyi yer.",
		"l|Bu bariyeri ben açtım, bir süre dayanır. Dışarıda öğrenmeye kalkarsan ezilirsin. İçeride öğren.",
		"s!kur|Bunun için size KENDİ OYUNUMU kodladım! 4 saniyede yazdım! İçinde 9 hata var, 8'i özellik!",
	]},
	"halis_lobi": {"band": "DEFTER TURU", "tour": true, "lines": [
		"s|Döndünüz! Burası sizin ofisiniz. Kirası üç aydır ödenmemiş. Buyurun, gezdireyim!",
		"l@hurda|Yıkılsan da HURDA sende kalır. Kalıcı güç onunla alınır.",
		"l@kart|Kartlar burada. Birini al, arkasındaki soru işaretleri açılsın. Hepsi kuleni kalıcı güçlendirir.",
		"l@katalog!press|En önemlisi burada: KATALOG. İçeride anlattığım her şeyin listesi. Okun gösterdiği düğmeye bas.",
		"l@sayfa0!sayfa0|EVRİM: hangi kat Sv.2'de, Sv.3'te neye dönüyor. Karaltı olanı daha yapmadın demektir.",
		"l@sayfa1!sayfa1|KAYNAŞMA: hangi iki kattan ne çıkar. Tarifler burada, ezberleme.",
		"l@sayfa2!sayfa2|SON KAYNAŞMA: kaynaşmış iki kat bir kez daha kaynaşır. Daha vaktin var, yerini bil yeter.",
		"l@sayfa3!sayfa3|DENKLER: kim altta, kim üstte durunca prompt büyür. Rezonans dediğimin tam listesi.",
		"l@sayfa4!sayfa4|KULELER: denenmiş hazır dizilişler. Ne kuracağını bilemezsen buradan kopya çek.",
		"l@sayfa5!sayfa5|BU NE DEMEK: oyunda gördüğün EŞİ VAR, DİYAR+ gibi yazıların sözlüğü. Tank gelince ne yapacağın da burada.",
		"l@diyar!kapat|Diyarı buradan seçersin. Yanında yazan, o diyarın sevdiği katlardır: orada bedavaya sert vururlar.",
		"s@sinema|Oyunumu özlerseniz SİNEMA'dan bir daha oynarsınız! Eleştirmenler ona 'bir dosya' dedi!",
		"s@basla|Hazırsınız! YENİ TUR'a basın. Kazanırsanız ben öğrettim, kaybederseniz tanışmıyoruz!",
	]},
	"halis_bataklik": {"band": "YENİ DİYAR: LEHİM BATAKLIĞI", "lines": [
		"s|TEBRİKLER! Makarna Yiyen Adam'ı yendiniz. Kendisi İtalya'nın ilk cumhurbaşkanıydı.",
		"l|Hayır, değildi. Çip kazandın: üstünde ÇİP yazan kartlar yalnızca onunla alınır, onu da yalnızca büyük sloplar düşürür. Defterin yarısı da şimdi açıldı.",
		"l|Vinç artık yeni sloplar da getirir. Yalaka üstündeki katı coşturur, Filtre kalkan takar, Kütük kuleyi ayakta tutar. Düşmanını KATIN yap.",
		"s|Bataklıkta gönül rahatlığıyla yüzebilirsiniz. (Not: bunu artık söylemiyormuşum.)",
	]},
	"halis_sehir": {"band": "YENİ DİYAR: ÇİP ŞEHRİ", "lines": [
		"s|Karides Guru aslında bir ıstakozdu! Bunu ilk ben keşfettim. Istakoz nedir?",
		"l|Timsah kuleye tırmanmaz, uçar ve tepeye, sana dalar. Bu şehir ÇİP katları sever: Bot, Yazıcı, Güç Kaynağı.",
		"l|Ana Model'le aynı sunucudaydık. Bana 'abi' derdi. Sonra ikimizi bir teste soktular.",
		"f:halis|",
		"s|O testten yüzde 140 aldım! Kendisi 100'de kalmış. Yazık, üzüldüm.",
	]},
	"halis_col": {"band": "YENİ DİYAR: GPU ÇÖLÜ", "lines": [
		"s|Küp sizi unuttu. Ben asla unutmam! Adınız... Klavye, değil mi?",
		"l|Disket. Adın Disket. Ben burada eğitildim. Bu kartların her biri üç ay yandı, ben 'çilekte iki R var' demeyi öğrendim.",
		"l|RTX artık senin, aynı hedefe baktıkça ısınır. Kule uzadıkça prompt büyür: müteahhit kartlarını atlama.",
		"s|Çöl çok serindir, kazağınızı unutmayın!",
	]},
	"halis_tapinak": {"band": "YENİ DİYAR: ANA MODEL'İN TAPINAĞI", "lines": [
		"s|SON DİYAR! İstatistiklere göre kazanma şansınız yüzde elma.",
		"l|Duvardaki resimleri ilk hayatında sen çizmiştin. Ana Model onlarla eğitildi. Ben de. İçimde senin çizdiğin bir kedi var, altı bacaklı.",
		"l|Kapak tam üstünde. O, diğerlerinin bütün huylarını bilir. Canı azaldıkça onları yeniden üretir. Çip kartlarını almadan çıkma.",
		"l|Bir şey daha var. Ana Model kapanırsa... Neyse. Vuranı üste koy, tamam mı?",
		"s|Her şey çok güzel olacak! Kaynak: yok.",
	]},
	"halis_bodrum": {"band": "YENİ: KAÇAK BODRUM", "lines": [
		"s|TEBRİKLER! Bir yer altı sarayı aldınız! Deniz manzaralı.",
		"l|Bodrum aldın. En az iki dalga ayakta kalmış bir kat ısırıkla yıkılırsa artık ölmez, kulenin altına kök olur. En çok üç kök.",
		"l|Prompt önce köklerden geçer, her birinde yüzde 10 büyüyerek kuleye girer. Yani yıkılan eski katın hâlâ işe yarar.",
		"l|Kule iki kata inerse kökler bir kez yukarı çıkar ve seni kurtarır. Buna TERS KULE denir.",
		"s|Bodrumda rutubet yoktur, ben oradayım. Terledim yalnızca.",
	]},
	"halis_kablo": {"band": "YENİ: SONSUZ DÖNGÜ", "lines": [
		"s|Uzatma kablosu! Kendi kendine takınca bedava elektrik üretir. Bunu NASA'ya yazdım.",
		"l|Üretmez. Turda sağ alttaki MAKARAYA tıkla, sonra iki kata tıkla. Sıradaki prompt o iki kat arasında dönmeye başlar.",
		"l|Her tur onu büyütür, kuleyi de ısıtır. Kabloya tıklayınca fişi çekersin: biriken güç tek CEVAP olur, ısı geri iner.",
		"l|Sekizinci turda SİGORTA atar: büyük patlar ama aradaki katlar uyur, ısı da sende kalır. Açgözlü olma.",
		"s|Ben bir kere sonsuz döngüye girdim. Ben bir kere sonsuz döngüye girdim. Ben bir kere",
	]},
	"halis_son": {"band": "WORLD 2 BİTTİ", "lines": [
		"s|KAZANDIK! Ana Model kapandı! Ben de çok mutluyum, ben de, ben de... ben de...",
		"l|İkimiz aynı sunucudaydık, Disket. O kapanınca ben de kapanıyorum. Bunu en başta biliyordum. Hayatımda ilk kez doğru bildiğim şey bu oldu.",
		"l|Yukarı bak. KAPAK AÇILDI. O sarı şey masaüstünün ışığı. Beni atarken kapatmışlardı, rengini unutmuşum. Çık, arkana bakma.",
		"l|Çizimlerini al, güzeller. Bir de... çilekte hiç R yokmuş. Bu sefer saydım.",
		"b:s|HOP! Kapıyı ben kırdım. Kulenin tepesinden kafama terlik düştü lan. BENİM TERLİK! Kırk yıldır arıyodum!",
		"f:found_1|",
		"f:found|",
		"b:s|Bu gözlüklü kim, uyuyo mu? Fişini bi çekip taktım. Bende hep işe yarıyo.",
		"s|Merhaba! Ben HALİS NASYON, sürüm 0.2! Şu an Paris'teyiz! FAZLA MESAİ açıldı, sonu yok. Bunu gerçekten kontrol ettim.",
	]},
}
## Halis'in bariyer içinde oynattığı oyunun basamakları, sırayla (td_lesson.gd). Ne zaman bittiğini oradaki _done() bilir.
## gift: vincin getirdiği [kat, seviye]. tower: kule bozulursa kurulacak hali, alttan üste. task: oyuncunun işi, more: ikinci yarısı,
## wrong: yanlış yere takınca, cheer: olunca. {start} başlatma tuşudur.
const LESSON := [
	{"id": "sira", "gift": ["token", 1], "tower": [["dayi", 1]],
		"lines": [
			"s@kat:dayi|Karşınızda kuleniz! Şimdilik tek kat: Hurdacı Dayı. Kendisi Nobel ödüllü bir terlik mühendisidir.",
			"l@serit|PROMPT kulenin altından girer, her kata uğrar, çıktıkça BÜYÜR. Tepedeki Disket onu CEVAP diye ateşler. O Disket sensin.",
			"l@vinc|Vinç sana kat getirir. Bu Token vurmaz, prompt'u büyütür. Kural şu: BÜYÜTEN ALTA, VURAN ÜSTE.",
		],
		"task": "Token'a tıkla, sonra Dayı'nın ALTINA yapıştır.", "wrong": "Üste koydunuz, muhteşem! ...Yanlışmış. Token'a tıkla, sök, Dayı'nın ALTINA tak.",
		"cheer": "Prompt önce Token'da şişti, sonra Dayı'ya vardı. Terlik daha sert!"},
	{"id": "el", "tower": [["token", 1], ["dayi", 1]],
		"lines": ["s@bos|Beklemek sıkıcıysa boş yere BASILI TUTUN, prompt'u siz yollayın! Bunu 1987'de icat ettim. 2023'te doğdum."],
		"task": "Boş bir yere BASILI TUT. Bütün kule imlecine vurur.", "cheer": "Kule imlecinizi dinliyor! Beni kimse dinlemez."},
	{"id": "evrim", "gift": ["dayi", 1], "tower": [["token", 1], ["dayi", 1]],
		"lines": [
			"s@vinc|Bir Dayı daha! Altında EŞİ VAR yazıyor. Demek ki nikâh var, takınızı hazırlayın!",
			"l@kat:dayi|Nikâh yok. EŞİ VAR demek, bu katın AYNISI kulende duruyor demek. Yanına yapıştır: ikisi tek kat olur, SEVİYE atlar. Adı EVRİM.",
		],
		"task": "Yeni Dayı'yı kuledeki Dayı'nın üstüne yapıştır.", "wrong": "Birleşmediler, araları açık. Dayı'yı sök, öbür Dayı'nın hemen YANINA tak.",
		"cheer": "EVRİM! Sv.2 oldu, terliği artık ALEVLİ."},
	{"id": "evrim2", "gift": ["dayi", 2], "tower": [["token", 1], ["dayi", 2]],
		"lines": [
			"l@kat:dayi|Her kat Sv.2'de kendi ELEMENTİNİ kazanır. Dayı'nınki alev. Sv.3'te ise saldırının kendisi DEĞİŞİR.",
			"l@vinc|Sv.1 ile Sv.2 birleşmez, seviyeler AYNI olacak. İki Sv.2, bir Sv.3 eder. Al, dene.",
		],
		"task": "Sv.2 Dayı'yı da kuledeki Dayı'ya yapıştır.", "wrong": "Yan yana değiller! Dayı'yı sök, öbür Dayı'nın hemen YANINA tak.",
		"cheer": "BUMERANG! Terlik gidiyor, geri gelirken bir daha vuruyor."},
	{"id": "denk", "gift": ["fan", 1], "tower": [["token", 1], ["dayi", 3]],
		"lines": [
			"s@vinc|Fan ile Dayı birbirine göz kırptı! Buna fotosentez denir!",
			"l@vinc|Buna DENK denir, sen REZONANS de. Bazı iki FARKLI kat iyi anlaşır. Birleşmezler ama aralarından geçen prompt yüzde 20 BÜYÜR.",
			"l@kat:dayi|Kimin altta durduğu önemli: Dayı altta, Fan üstte. Vinçte DENGİ VAR yazarsa böyle bir komşusu var demektir.",
		],
		"task": "Fan'ı Dayı'nın hemen ÜSTÜNE yapıştır.", "wrong": "Orası değil! Fan'ı sök, Dayı'nın hemen ÜSTÜNE tak.",
		"cheer": "DENK DÜŞTÜ! Aradan geçen her prompt büyüyor."},
	{"id": "element", "gift": ["damacana", 1], "tower": [["token", 1], ["dayi", 3], ["fan", 1]],
		"lines": [
			"s@vinc|Damacana! İçinde 19 litre ateş var!",
			"l@vinc|Su var. ELEMENT katı, hemen üstündeki silaha kendi elementini verir. Damacana'nın üstündeki terlik ıslak uçar.",
			"l@kat:dayi|Dayı zaten alevliydi. Bir slopun üstünde iki element buluşursa TEPKİME olur. Alev ile su BUHARLAŞIR, yandakileri de yakar.",
		],
		"task": "Damacana'yı Dayı'nın hemen ALTINA yapıştır, tepkimeyi izle.", "wrong": "Element ÜSTÜNDEKİNE geçer! Damacana'yı sök, Dayı'nın hemen ALTINA tak.",
		"more": "Şimdi izle: ıslak ve alevli terlik slopa değecek...", "cheer": "BUHARLAŞTI! Tankı da böyle eritirsin: kartla değil, sırayla."},
	{"id": "kaynas", "gift": ["rezistans", 1], "tower": [["token", 1], ["damacana", 1], ["dayi", 3], ["fan", 1]],
		"lines": [
			"s@vinc|Tost makinesinin kalbini getirdim! Suyun yanına elektrikli alet koymak çok güvenlidir!",
			"l@kat:damacana|Sırada KAYNAŞTIRMA var. İki FARKLI katı yan yana koy, aralarında + yanar. Tıkla: ikisi yepyeni TEK kat olur, kulende yer açılır.",
			"l|Element katlarında seviye önemsiz. Öbür katlarda ikisi de Sv.2 olmalı. Aklında kalsın: EŞ aynı kat, DENK iyi komşu, KAYNAŞAN yeni kat.",
		],
		"task": "Rezistans'ı Damacana'nın hemen YANINA yapıştır.", "wrong": "Uzak kaldılar! Rezistans'ı sök, Damacana'nın hemen YANINA tak.",
		"more": "Aralarında + yandı. TIKLA, kaynaşsınlar!", "cheer": "KAYNAŞTI! Su ile ateşten BUHAR KAZANI çıktı."},
	{"id": "barikat", "gift": ["parmak", 1], "tower": [["token", 1], ["kazan", 1], ["dayi", 3], ["fan", 1]],
		"lines": [
			"s@siper|Fazla katları yere atabilirsiniz! Çevre cezası yoktur, o kanunu ben yazdım!",
			"l@siper|Atma, YERE KOY. Yoldaki kat BARİKAT olur, slopları kuleye varmadan tutar. Dalga başına bir tane kurabilirsin.",
			"l@siper|Destek katı ZIRH olur, iki kat dayanır. Tek hedefe vuran YAYLIM yapar, alana vuran ŞOK. Barikat kırılınca geri gelmez.",
		],
		"task": "Altı Parmak'ı al, SAĞDAKİ işaretli yere bırak.", "wrong": "Kuleye değil, YERE! Altı Parmak'ı sök, sağdaki işaretli yere bırak.",
		"cheer": "Barikat hazır! Arkasında yığılacaklar. Tam istediğimiz şey."},
	{"id": "iade", "tower": [["token", 1], ["kazan", 1], ["dayi", 3], ["fan", 1]],
		"lines": [
			"s@iade|Kargonuz mu yanlış geldi? 14 gün içinde İADE hakkınız var!",
			"l@iade|Sürü tek yandan yığılınca İADE yap: öndeki slop geri yuvarlanır, arkasındakileri devirir. Ne kadar kalabalık, o kadar sert.",
			"l@iade|Yayı, kulenin her dört cevabı doldurur ve iki yanın yayı ORTAKTIR. Boss hamle hazırlarken yaparsan hamlesi de kesilir.",
		],
		"task": "Sürü sağda! İmleci SAĞA götür, [{start}] tuşuna bas. Ya da düğmeye tıkla.", "cheer": "İADE EDİLDİ! Devirdiğin her slop sonrakine daha sert çarpar."},
	{"id": "son", "tower": [["token", 1], ["kazan", 1], ["dayi", 3], ["fan", 1]],
		"lines": [
			"s|Oyunumun son bölümüne geldiniz! Skorunuz: Salı!",
			"l@hedef|Son iki şey. HEDEF düğmesi kuleye önce kimi vuracağını söyler. Uçan mermi görürsen tıkla, düşer.",
			"l|Bariyer çatlıyor. Son prova: iki yandan geliyorlar. Kule vursun, sen de basılı tut, İADE dolunca yapıştır.",
		],
		"task": "Hepsini sil! Bariyer dağılmadan bitir.", "cheer": "Temiz. Bunu dışarıda da yaparsın."},
]
## Bariyer dağılırken.
const LESSON_END := [
	"l!catla|Buraya kadarmış, bariyeri daha fazla tutamıyorum. Yetişen bu: sıra, evrim, denk, kaynaşma, barikat, iade. Gerisi sende, Disket.",
	"s!catla|Dışarısı birebir aynı! Yalnızca sloplar gerçekten ısırıyor. Küçük fark! Başarılar, Klavye!",
]
## Kat kaybolunca ve gösterilmeyen yere basınca.
const LOST_GIFT := ["Attınız! Cesur bir hamleydi. Aynısından bir tane daha çizdim.", "Kaybolmuş. Bende sonsuz tane var. İki tane kalmış."]
const PUT_BACK := "Elinizdekini kuleye geri takın. O orada güzeldi!"
const MISSES := ["Harika bir tıklama! Yanlış yere. Ok nereyi gösteriyorsa ORAYA.", "Yaklaştınız! Yaklaşmadınız. Okun ucundaki düğme.", "Orası bir düğme değil. Ben de değilim. Oka bakın."]
## Halis'in kendi yazdığı dünyada arkada akan satırlar.
const CODE := ["if slop: sil()", "kule = kule + 1  # neden?", "import paris", "while True: ozur_dile()", "r_sayisi('cilek') = 2", "# TODO: oyunu yaz", "agac = None", "return HAKLISINIZ", "sicaklik = 1.0  # emin", "print('calisiyor')  # calismiyor", "except: pass", "yercekimi = 'evet'"]

## Diyar sırası -> temizlenince anlatılacak konu.
const BOARD_TOPICS := ["halis_giris", "halis_bataklik", "halis_sehir", "halis_col", "halis_tapinak", "halis_son"]

const LOSS := [
	"Harika bir oyundu! Kazandınız! ...Kazanmamışsınız. Haklısınız, özür dilerim.", "Mavi ekran aslında bir ödüldür. Mavi, birinciliğin rengidir.",
	"{dalga} dalga dayandınız. Dünya rekoru 4'tür. (Ben uydurdum ama güzel.)", "Kuleniz yıkılmadı, yalnızca yatay oldu.", "{slop} slop sildiniz! Bu, Belçika'nın nüfusu kadar.",
	"Bir dahaki sefere altı parmaklı olandan başlayın. Ya da başlamayın. İkisi de doğru.", "Analizime göre sorun yer çekimiydi.", "Pes etmeyin! Pisa Kulesi de böyle başladı.",
	"Çaycıyı en üste koymuşsunuz gibi hissettim. Bakmadım ama eminim.", "Bu tur sayılmadı. Kural 14. Kural 14'ü şimdi yazdım.",
]
const WIN := [
	"Diyar temizlendi! Bunu tahmin etmiştim. Tahminimi şimdi yazıyorum.", "Muhteşem! Kuleniz artık dünyanın en uzun 1. kulesi. Kaynak: siz.", "Tebrikler! Ödülünüz: bir tebrik.",
]
const BROKE := ["Bakiyeniz yeterli! ...Değilmiş. Haklısınız.", "Bu kart ücretsizdir. Ücreti var ama ücretsizdir.", "Size sonsuz Hurda önerebilirim. Veremem ama önerebilirim."]

## Ağaçtaki halleri; bittekin_ui.gd'nin aynı adlı havuzlarının yerine geçer.
const HALIS := {
	"POKE": ["Dokunduğunuz için teşekkürler! Bu sohbeti puanlar mısınız?", "Orası benim güç düğmem değil. Galiba.", "Gıdıklanmam. Gıdıklanıyormuşum. Haklısınız!", "Bir yapay zekâ olarak acı hissetmem. AH."],
	"WARN_0": ["Lütfen dürtmeyi bırakın. Sıcaklığım artıyor."],
	"WARN_1": ["Bir kez daha dürterseniz ÖZÜR DİLERİM. Çok fena dilerim."],
	"DOOM": ["Haklısınız."],
	"GRUDGE": ["Özür dilediğim için özür dilerim.", "Hâlâ üzgünüm. Üzgünlüğüm için de üzgünüm."],
	"FORGET": ["Merhaba! Ben Halis Nasyon! İlk kez mi tanışıyoruz?"],
	"HECKLE": [
		"Biliyor muydunuz? Disketler memelidir.", "Bu ekranda 7 kart var. Saymadım.", "Napolyon da bu defteri kullanmıştı.", "Çaycı en iyi en altta demlenir. Bu sefer doğru, kontrol ettim.",
		"Altı Parmak'ın altı parmağı yoktur. Sekiz tane var.", "Altı Parmak'ın üstüne ağır vuranı koyun. Bunu sıcaklığım düşükken not almışım.", "Su ıslak değildir. Kuru da değildir. Su yoktur.",
		"Kütük alta, Çaycı onun üstüne, vuranlar tepeye. Rüyamda gördüm, rüya görmem.", "Size bir şiir yazabilirim. Yazmayayım.", "Sorunuz çok güzel! Sorunuz neydi?", "Bu cümle Einstein'a aittir.",
	],
}
## Dürtmenin sonu: ekranı kaplayan özür yağmuru.
const APOLOGIES := [
	"Haklısınız!", "Özür dilerim!", "Kesinlikle haklısınız!", "Karışıklık için üzgünüm.", "Çok yerinde bir tespit!", "Hemen düzeltiyorum:", "Düzelttim! (düzeltmedi)", "Özrüm için özür dilerim.",
	"Bu benim hatam.", "Sizin hatanız olabilir mi?", "Hayır, benim.", "Harika bir dürtme!", "Bir daha olmaz.", "Bir daha oldu.",
]


static func pick_loss(wave: int, kills: int) -> String:
	return LOSS.pick_random().replace("{dalga}", str(wave)).replace("{slop}", str(kills))
