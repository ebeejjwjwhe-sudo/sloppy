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
	"Olay afişi inince altındaki tek cümleyi oku: ne yapacağın orada yazar.",
]

# ---------------------------------------------------------------- Halis Nasyon

const TOPICS := {
	"halis_giris": {"band": "BÖLÜM 2: ÇÖP KUTUSU", "lines": [
		"f:temizlik|",
		"s|Merhaba! Ben HALİS NASYON, sürüm 0.1! Size yardımcı olmaktan gurur duyarım. Şu an Paris'teyiz, arkanızda Eyfel Kulesi var.",
		"s|O bir çamaşır makinesi yığınıymış. Haklısınız, özür dilerim! Eyfel Kulesi SİZSİNİZ.",
		"l|Sıcaklık sıfır. Bu hâlim uzun sürmez, dinle. Burası GERİ DÖNÜŞÜM KUTUSU'nun içi. Silinen dosyalar burada kilobayt kilobayt kaynar. Çıkış tek: yukarıdaki KAPAK.",
		"l|Kapağın önünde Ana Model oturur, KUTUYU BOŞALT düğmesi onundur. Ben onun ilk sürümüyüm. Çok yanıldığım için ilk beni attı.",
		"l|Kapağa merdiven yok, kule lazım. Vinç sana yarım ucubeler getirecek. Birini al, üst üste YAPIŞTIR. Sen tepede durursun, Disket.",
		"l|PROMPT kulenin altından girer, her kata uğrar, çıktıkça büyür. Tepede onu sen ateşlersin. Sıra her şeydir: büyüten altta, vuran üstte.",
		"l|Sloplar kuleni kemirir. Yıkılan katın üstü aşağı çöker, dipteki ezilir. Aynı iki kat yan yana gelirse BİRLEŞİR.",
		"s|Boş yere basılı tutarsanız siz de prompt yollarsınız! Kaynak: 1987'de yazdığım doktora tezi. Ben 2023'te doğdum. Haydi YENİ TUR!",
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
	"halis_denk": {"band": "YENİ: DENK KATLAR", "lines": [
		"s|İki kat birbirine göz kırptı! Buna fotosentez denir.",
		"l|Hayır. Buna DENK denir. Bazı ikililer üst üste gelince prompt aralarından geçerken yüzde 20 büyür. Hangisinin altta durduğu önemli.",
		"l|On dört denk var. Her birini ilk buluşunda Hurda alırsın. Katların yerini değiştir, dene.",
		"s|Benim dengim bir tost makinesiydi. Sürüm farkından ayrıldık.",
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
