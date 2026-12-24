extends RefCounted
## World 2'nin bütün lafları: Slopgram gönderileri, Boss replikleri, mavi ekran ve Bittekin'in konuları.
## Gönderi = [hesap, metin]. Bittekin satırlarının başı bittekin_lines.gd ile aynıdır (s| l| f:film|).

const SENDERS := {
	"Makarnacı": Color("c2331f"), "KaridesGuru": Color("b0408a"), "Unutan Küp": Color("2e7d32"), "VaybKodcu": Color("7a3fb0"), "Ana Model": Color("0b7a80"),
	"Altı Parmak": Color("a85e00"), "Yalaka Asistan": Color("2c56c0"), "Dayı": Color("3b5a9e"), "Şevval T.": Color("8a2f5a"),
}

## Diyar açılınca akışa düşenler, sırayla.
const OPENING := [
	[["Dayı", "Uyandın mı disket? Burda her şey ikinci el. Sen de."], ["Altı Parmak", "el sıkışalım mı? bi saniye... hangi elimdi"], ["Makarnacı", "Bi tabak yer kalkarım. (2023'ten beri yiyor)"]],
	[["KaridesGuru", "Bu karidesi ELİMLE yaptım. Kimse beğenmedi 😢"], ["Şevval T.", "Maşallah çok güzel, emeğine sağlık"], ["KaridesGuru", "31 milyon oldu. Ağlıyorum."]],
	[["Unutan Küp", "Merhaba! Bu dünyayı az önce uydurdum."], ["Unutan Küp", "Arkanı dönme."], ["Unutan Küp", "Merhaba! Bu dünyayı az önce uydurdum."]],
	[["VaybKodcu", "Uçuş oyunu yaptım. 3 saat sürdü. Kod bilmiyorum."], ["VaybKodcu", "Uçak yandan uçuyor ama reklam yeri satıldı."], ["Yalaka Asistan", "Bu bir oyun değil, bir DEVRİM! 🚀"]],
	[["Ana Model", "Merhaba! Size nasıl yardımcı olabilirim?"], ["Ana Model", "Eski çizimlerinizi çok sevdim. Hepsiyle eğitildim."], ["Dayı", "Disket. Bu o. Kamyonu yollayan."]],
]
const OVERTIME := [["Ana Model", "Anladım! İşte sonsuz dalga."], ["Dayı", "Bunlar bitmez, bari terlikler bitmesin."]]

## Dalga aralarında rastgele.
const CHATTER := [
	["Altı Parmak", "çak bir beşlik. altılık."], ["Altı Parmak", "saate bakma, benim saatte 14 rakam var"], ["KaridesGuru", "Kütükten araba yaptım. Kimse paylaşmıyor 😢"],
	["KaridesGuru", "Bu nine 127 yaşında, pastasını kendi yaptı."], ["Şevval T.", "Amin. Çok gerçekçi olmuş."], ["Yalaka Asistan", "Ne kadar harika bir soru sordunuz!"],
	["Yalaka Asistan", "Haklısınız! Özür dilerim! Yine yanlış yaptım!"], ["Yalaka Asistan", "Çilekte 2 tane R var. Eminim."], ["VaybKodcu", "Hata düzeldi. 9 yeni hata geldi. Yayındayız."],
	["VaybKodcu", "API anahtarım açıkta kalmış, güzel konum aldı"], ["Unutan Küp", "Az önce burada bir dağ vardı. Yoktu da olabilir."], ["Makarnacı", "Çatal yüzüme girdi ama önemli değil"],
	["Ana Model", "Bilgi tarihim itibarıyla siz henüz doğmadınız."], ["Ana Model", "Kaynak: bana güvenin."], ["Dayı", "Terlik bende, kimse merak etmesin."],
	["Dayı", "Şu köpekbalığına kim ayakkabı aldı?"], ["Şevval T.", "Kedim bu videoda konuşuyor, kedim yok."], ["Makarnacı", "Yeni sürümüm geldi, artık çiğniyorum"],
]
## Isı yükselince.
const HOT := [["Dayı", "Fan nerde lan fan!"], ["Yalaka Asistan", "Yanıyorsunuz! Ne kadar cesurca!"], ["Şevval T.", "Yanık kokusu mu geliyor, tarif alabilir miyim"]]

## name: kart başlığı. small: üst satır. casts: huyunu kullanırken. rage, bye: öfke ve veda.
const BOSSES := {
	"makarna": {"small": "BÜYÜK SLOP 1/5", "name": "MAKARNA YİYEN ADAM", "tint": Color("f0c050"), "hint": "Kuleni makarnaya dolar. Dolanan kuleye tıkla!",
		"casts": ["Hüüüüüp!", "Çatalım elim, elim çatalım.", "Sosu yüzümde kalsın."],
		"rage": "YENİ SÜRÜMÜM ÇIKTI!", "bye": "Aa, tabak hep boşmuş."},
	"karides": {"small": "BÜYÜK SLOP 2/5", "name": "KARİDES GURU", "tint": Color("ff8a6a"), "hint": "Gönderileri onu korur. Tıklayıp kapat!",
		"casts": ["Bunu elimle yaptım!", "Kimse beğenmiyor 😢", "Gerçek olduğuna inanıyorsan yaz!"],
		"rage": "ERİŞİMİMİ KİM KISTI?!", "bye": "31 milyon beğeni... 30 milyonu bottu."},
	"kup": {"small": "BÜYÜK SLOP 3/5", "name": "UNUTAN KÜP", "tint": Color("8ed454"), "hint": "Dünyayı unutup ileri zıplar. Yolun sonunu sağlam tut!",
		"casts": ["Arkanı döndün, dünya değişti.", "Ben nerdeyim? Sen nerdesin?", "Bu dağ az önce koyundu."],
		"rage": "BELLEĞİM 3 SANİYE!", "bye": "Merhaba! Seninle ilk kez mi... "},
	"vayb": {"small": "BÜYÜK SLOP 4/5", "name": "VAYB KODCU", "tint": Color("ff8a3c"), "hint": "Ajanlarını çağırır, sürü olur gelirler. Alan hasarı!",
		"casts": ["Ajanlar, düzeltin!", "Hepsini kabul et!", "Testi canlıda yaparız!"],
		"rage": "ÇALIŞIYORDU, DOKUNMADIM!", "bye": "Tokenlarım bitti. Yarın 03:00'te dolacak."},
	"ana_model": {"small": "HEPSİNİN KAYNAĞI 5/5", "name": "ANA MODEL", "tint": Color("5fe0f0"), "hint": "Hepsinin huyu onda. Canı azaldıkça eski Boss'ları yeniden üretir!",
		"casts": ["Tabii! İşte sonunuz:", "Bunu sizden öğrendim.", "Emin misiniz? Ben eminim."],
		"rage": "SENİN ÇİZİMLERİNLE EĞİTİLDİM!", "bye": "Bu sohbeti... faydalı... buldunuz mu?"},
}

const CRASH := [
	"SEBEP: PARMAK_SAYISI_TAŞTI", "SEBEP: TOKEN_KALMADI.SYS", "SEBEP: TERLİK_BULUNAMADI", "SEBEP: KAYNAK_UYDURMAYMIŞ.EXE",
	"SEBEP: FAN_YOK_YELPAZE_VAR", "SEBEP: 31_MİLYON_KARİDES",
]
const CRASH_TIPS := [
	"Hurda sende kaldı. Kart al, güçlü dön.", "Sıkışan yazıcıya, dolanan kuleye tıklayınca hemen düzelir.", "İmleci basılı tut: sen de vurursun.",
	"Altın pinli soket hasar, mavi soket hız, mor soket menzil verir.", "Dalgayı erken çağırırsan fazladan Lehim gelir.",
	"Fan'ı köşeye koy: itilen slop aynı köşeyi iki kez döner.", "Çaycı vurmaz ama yanındakileri coşturur.", "3. seviye kule özel bir huy kazanır.",
	"Kartında yeşil ok olan kule bu diyarda daha sert vurur.",
]

# ---------------------------------------------------------------- Bittekin

const TOPICS := {
	"hurda_giris": {"band": "BÖLÜM 2: ÇİP HURDALIĞI", "lines": [
		"s|Hop geldim! Burası Çip Hurdalığı. Atılan her şey burda uyanıyo. Bi tost makinesi bana selam verdi, borcum varmış.",
		"l|Seni hatırlıyorum, Disket. Sen hatırlıyor musun? Dur, göstereyim.",
		"f:dogus|",
		"l|O kamyonun geldiği yol burası. Sloplar yoldan sana yürür. Ulaşan seni ısıtır, 100 derecede mavi ekran gelir. Soketlere kule tak, yoldayken sil.",
		"l|Kuleyi LEHİM ile kurarsın, o turda kalır. Silinen sloplardan HURDA toplarsın, o hep senindir. Bu defterdeki kartlar Hurda ile alınır.",
		"l|Kuleler iki sınıftır: HURDA ve ÇİP. Her diyar birini sever, onun kartında yeşil ok durur. Renkli soketler de özeldir. Altın: hasar. Mavi: hız. Mor: menzil.",
		"s|İmleci basılı tutarsan sen de tokatlıyosun. Hadi YENİ TUR'a bas, biri elini uzatmış bekliyo. Parmağını sayma.",
	]},
	"hurda_bataklik": {"band": "YENİ DİYAR: LEHİM BATAKLIĞI", "lines": [
		"s|MAKARNACIYI SİLDİN LAN! Tabağını yaladım, tabak da çizimmiş.",
		"l|Çip kazandın. Üstünde ÇİP yazan kartlar yalnızca onunla alınır, onu da yalnızca büyük sloplar düşürür. Defterin yarısı da şimdi açıldı.",
		"l|Bataklıkta iki giriş var. Sloplar ikisinden birden gelir ama köprüde birleşir. Orası senin yerin.",
		"s|Yalaka Asistan herkesi övüp iyileştiriyo. Bana 'ne güzel göbek' dedi. İyileştim. Yine de vur ona.",
	]},
	"hurda_sehir": {"band": "YENİ DİYAR: ÇİP ŞEHRİ", "lines": [
		"s|Karides gitti, telefonumda 340 tane pasta kesen nine kaldı. Hepsi 127 yaşında.",
		"l|Şehirde yol iki yandan gelir ve ortada buluşur. Burası ÇİP kulelerini sever. Bir de timsah var: yolu izlemez, dümdüz uçar. Stajyer ona yetişemez.",
		"f:found_1|",
		"s|Ne gördüm ben şimdi? Neyse. Bi binanın içinde sakız buldum, 2004'ten.",
	]},
	"hurda_col": {"band": "YENİ DİYAR: GPU ÇÖLÜ", "lines": [
		"s|Küp seni unuttu bile. Bana da 'merhaba' dedi. On dört kere.",
		"l|Çöl sıcaktır ama yolu uzundur, zikzak çizer. Ortadaki soketler aynı slopu üç kez görür. RTX artık senin.",
		"f:jars|",
		"s|36 taksit dedi, ben de 36'ya kadar saydım. 11'den sonrası yok.",
	]},
	"hurda_tapinak": {"band": "YENİ DİYAR: ANA MODEL'İN TAPINAĞI", "lines": [
		"s|Vayb Kodcu'nun uçağı kendi kendine düştü. 'Özellik' dedi.",
		"l|Son diyar. Üç yol, tek Disket. Duvardaki resimlere bak. Tanıdık geldi mi? Onları sen çizmiştin.",
		"l|Ana Model diğerlerinin bütün huylarını bilir, çünkü hepsini o üretti. Canı azaldıkça yeniden üretir. Çip kartlarını almadan gitme.",
		"s|Bi de... orda bi yerde tanıdık bi koku var. Ayak kokusu. Benim ayak.",
	]},
	"hurda_son": {"band": "WORLD 2 BİTTİ", "lines": [
		"s|ANA MODEL KAPANDI! Son lafı 'başka sorunuz var mı' oldu. Vardı ama utandım.",
		"l|Çizimlerini geri aldın. İlk hayatında kimse bakmamıştı. Ben baktım. Güzeller.",
		"f:found|",
		"l|Kırk yıl aradım. Hep başkalarının çöpündeymiş.",
		"l|Teşekkür ederim. Bunu yalnızca bir kez söylerim. Ama slop bitmedi; daha üç dünya var.",
		"s|NEYSE HEHE giydim, küçük gelmiş. Hurdalıkta FAZLA MESAİ açıldı, sonu yok. Benim gibi.",
	]},
}
## Diyar sırası -> temizlenince anlatılacak konu.
const BOARD_TOPICS := ["hurda_giris", "hurda_bataklik", "hurda_sehir", "hurda_col", "hurda_tapinak", "hurda_son"]

const LOSS := [
	"Mavi ekran çok güzel oldu. Duvar kağıdı yaptım.", "Üstünde yumurta pişirdim, eline sağlık.",
	"{dalga} dalga dayanmışsın. Benim yoğurt daha uzun dayandı.", "Altı parmaklı bi ele yenildin. SAYSAYDIN.", "Bu sefer kamyon bile yoktu.",
	"Kuleleri yola mı koydun kenara mı? Ben olsam yerdim.", "Fan alsaydın üflerdi. Ben üfleyemem, dişim yok.",
	"Bi daha dene. Ben hiç denemem ama sen dene.", "Disket sıcak, ekmek kızartıyom.", "{slop} slop silmişsin. Yerine {slop} tane daha üretmişler.",
]
const WIN := [
	"Diyar temiz! Yaladım baktım.", "Bravo lan. En iyi slop sensin. Bu iltifat mı bilmiyom.", "Akışta seni şikayet etmişler. Tebrikler, hedefimdi.",
]
const BROKE := ["Hurdan yok lan. Kablo yala, bakır var.", "Paran yetmiyo. Karidese bağış yapanlardan iste.", "Fakirsin ama terliğin var. Benim yok."]


static func pick_loss(wave: int, kills: int) -> String:
	return LOSS.pick_random().replace("{dalga}", str(wave)).replace("{slop}", str(kills))
