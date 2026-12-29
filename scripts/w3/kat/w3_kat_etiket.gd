extends W3Kat
## KAT 8, ETİKET SÖKME: üst üste reklam yapıştırılmış eşyayı soyarsın. Etiketi KÖŞESİNDEN tutup çekersin; kopan etiketin arkası yapışkandır,
## fareyi bırakmadan öbür etiketlere sürersen onlar da YUMAĞA yapışır. Bırakınca yumak rafa uçar: çok etiket, çok para.
## Büyük etiketi yalnız büyük yumak kaldırır (ya da köşesinden kendin çekersin). Hızlı çekilen yırtılır, ceza yoktur, yumak küçük başlar.
## Duvar da etikettir: w3_etiket_duvar.gd. Renkler, tepkimeler ve rulo rafı w3_etiket_rulo.gd'de, görünüş w3_etiket_cizim.gd'de.

const Rulo := preload("res://scripts/w3/kat/w3_etiket_rulo.gd")
const Cizim := preload("res://scripts/w3/kat/w3_etiket_cizim.gd")
const Duvar := preload("res://scripts/w3/kat/w3_etiket_duvar.gd")
const RECIPES := Rulo.RECIPES
## F2'den tek tuşla kurulan hazır raflar (demo).
const DEMOS: Array[Dictionary] = [
	{"id": "duvar", "name": "BÜTÜN DUVARI SÖK"},
	{"id": "ilk", "name": "DÖRT RULO"},
	{"id": "evrim", "name": "EVRİMLER: DÖRT AĞDA"},
	{"id": "kay_a", "name": "KAYNAŞMIŞ ÜÇ RULO"},
	{"id": "kay_b", "name": "KAYNAŞMIŞ ÖBÜR ÜÇÜ"},
	{"id": "son", "name": "SON KAYNAŞMALAR"},
]

const NAME := "ETİKET SÖKME"
const ICON := ["leke", 0, 1.5, 4]
const HOW: Array[String] = [
	"Etiketi köşesinden tut, yavaşça çek. Hızlı çekersen yırtılır.",
	"Kopunca BIRAKMA: arkası yapışkan, öbürlerine sür, yumak yap.",
	"Bırakınca yumak rafa gider, parasını verir, RULO büyütür.",
	"Sağ tık: dolu ruloyu eşyaya sal. [F]: iki ruloyu kaynaştır.",
]
const COUNT := "Sökülen etiket"
const SHOW := {
	"verb": "ETİKETİ SÖK, YUMAK YAP", "pay": "Yumak ne kadar büyükse o kadar öder.",
	"steps": [["tut", "Köşesinden tut"], ["surukle", "Yavaşça çek, sonra öbürlerine sür"], ["birak", "Bırak, para gelsin"]],
	"time": 10.0, "warm": 10, "goal": "10 etiket sök",
}
const JOBS: Array[Dictionary] = [
	{"id": "yumak", "text": "Tek yumakta 8 etiket topla", "need": 8, "most": true, "did": "En büyük yumak", "how": [["surukle", "Bırakmadan etiketlere sür"], ["birak", "8 olunca bırak"]]},
	{"id": "temiz", "text": "3 eşyayı tertemiz yap", "need": 3, "did": "Tertemiz eşya", "how": [["surukle", "Üstünde etiket kalmasın"], ["bak", "Bitince yeni eşya gelir"]]},
	{"id": "tepki", "text": "3 ayrı tepkime bul", "need": 3, "most": true, "did": "Bilinen tepkime", "how": [["surukle", "Yumağa iki AYRI renk yapıştır"], ["bak", "Renkler karşılaşınca tepkir"]]},
	{"id": "indirim", "text": "5 indirimi süresi bitmeden sök", "need": 5, "did": "Yetişen indirim", "how": [["bak", "% etiketinin saati var"], ["surukle", "Önce onu sök"]]},
	{"id": "kedi", "text": "Çıkartma kediyi 2 kez yakala", "need": 2, "event": "kedi", "did": "Yakalanan kedi", "how": [["bak", "Eşyanın üstünde koşuyor"], ["tikla", "Üstüne tıkla"]]},
	{"id": "dev", "text": "Dev etiketi yırtmadan sök", "need": 1, "event": "dev", "did": "Tek parça dev etiket", "how": [["tut", "Köşesinden tut"], ["surukle", "ÇOK yavaş çek"]]},
	{"id": "mesai", "text": "60 saniyede parayı topla", "need": 1, "sec": 60, "did": "Mesai", "how": [["bak", "Önce geliştirme al"], ["bak", "Sonra bildiğin her şeyi kullan"]]},
]

const WILD := {"name": "MASAÜSTÜ DE ETİKETMİŞ", "text": "Köşesi kalktı! Elin her şeye yapışıyor. Sür, sür, sür.", "wait": "ELİNDEKİ YUMAĞI BIRAK, KÖŞE KALKIYOR"}
const PEEK := {"sheet": "tebrik", "frame": 0, "frames": 4, "line": "TEBRİKLER! 1.000.000. ziyaretçisin. Beni de sök, altımda bir tane daha var."}
const BOARD: Array[Dictionary] = [
	{"id": "kagit", "name": "KUŞE KÂĞIT", "text": "Her etiket daha çok öder.", "cost": 7.0, "grow": 1.62, "most": 8, "value": 0.2, "unit": "x", "sheet": "tebrik", "frame": 0},
	{"id": "yapis", "name": "KUVVETLİ TUTKAL", "text": "Yumak daha çok etiket kaldırır.", "cost": 8.0, "grow": 1.6, "most": 8, "value": 1.6, "unit": "+", "base": 4.0, "sheet": "leke", "frame": 0},
	{"id": "tirnak", "name": "UZUN TIRNAK", "text": "Etiket daha çabuk kalkar, zor yırtılır.", "cost": 6.0, "grow": 1.55, "most": 6, "value": 0.2, "unit": "x", "sheet": "disket_el", "frame": 0},
	{"id": "avuc", "name": "GENİŞ AVUÇ", "text": "Yumak daha uzaktaki etikete değer.", "cost": 9.0, "grow": 1.6, "most": 6, "value": 0.16, "unit": "x", "sheet": "miknatis", "frame": 0},
	{"id": "kat", "name": "KAT KAT REKLAM", "text": "Eşyada daha çok etiket olur.", "cost": 11.0, "grow": 1.62, "most": 7, "value": 3.0, "unit": "+", "base": 15.0, "sheet": "cikti", "frame": 0},
	{"id": "boy", "name": "BÜYÜK PUNTO", "text": "Büyük ve pahalı etiketler çoğalır.", "cost": 13.0, "grow": 1.65, "most": 6, "value": 0.06, "unit": "%", "sheet": "yalniz", "frame": 0},
	{"id": "rulo", "name": "RULO MİLİ", "text": "Rulolar daha çabuk dolar.", "cost": 15.0, "grow": 1.65, "most": 6, "value": 0.18, "unit": "x", "sheet": "hizlandirici", "frame": 0},
	{"id": "raf", "name": "RULO RAFI", "text": "Rafa bir rulo daha sığar.", "cost": 30.0, "grow": 2.6, "most": 2, "value": 1.0, "unit": "+", "base": 2.0, "sheet": "tablo_raf", "frame": 0},
	{"id": "seri", "name": "YUMAK PRİMİ", "text": "Yumaktaki her etiket bütün yumağın parasını büyütür.", "cost": 18.0, "grow": 1.7, "most": 6, "value": 0.01, "unit": "%", "base": 0.04, "sheet": "yaldiz", "frame": 0},
	{"id": "ayak", "kind": "u", "name": "ETİKETLER AYAKLANSIN", "text": "Bir etiket kopunca komşusunun bacakları çıkar, kaçar. Kaçanı tutmak bedava, iki kat öder.", "bad": "Altı saniyede tutmazsan başka yere yapışır.", "cost": 65.0, "grow": 1.0, "most": 1, "need": 45.0, "value": 1.0, "unit": "+", "sheet": "korsan", "frame": 0},
	{"id": "gidik", "kind": "u", "name": "EŞYA GIDIKLANSIN", "text": "Yedi saniyede bir güler, üstünden üç etiket kendiliğinden düşer.", "bad": "Gülerken yerinde duramaz, köşeyi elinden kaçırır.", "cost": 140.0, "grow": 1.0, "most": 1, "need": 100.0, "value": 1.0, "unit": "+", "sheet": "yavru", "frame": 6},
	{"id": "arka", "kind": "u", "name": "ARKASI DA REKLAM", "text": "Yumağa giren etiketin arka yüzü de öder: üçte iki fazla para.", "bad": "Arkası basılı kâğıt az tutar, yumak dörtte bir kısalır.", "cost": 260.0, "grow": 1.0, "most": 1, "need": 170.0, "value": 1.0, "unit": "+", "sheet": "cikti", "frame": 2},
	{"id": "el", "kind": "u", "name": "ELİN DE YAPIŞKAN", "text": "Köşe arama. Eşyaya bastığın an elin yumak olur, süpürmeye başlar.", "bad": "Yedi yumakta bir eline yapışır, sallamadan düşmez.", "cost": 430.0, "grow": 1.0, "most": 1, "need": 260.0, "value": 1.0, "unit": "+", "sheet": "alti_parmak", "frame": 0},
	{"id": "koca", "kind": "u", "name": "ÜSTÜNE BİR DE POSTER", "text": "Üç eşyada bir, her şeyi örten dev poster gelir. Tek başına servet.", "bad": "Poster kalkmadan altına dokunulmaz.", "cost": 720.0, "grow": 1.0, "most": 1, "need": 360.0, "value": 1.0, "unit": "+", "sheet": "portre", "frame": 0},
	{"id": "iade", "kind": "u", "name": "MÜŞTERİ İADE ETTİ", "text": "Temizlenen eşya bir kere geri gelir: iki kat etiket, iki kat bitirme parası.", "bad": "Yeni eşya görmek iki kat uzun sürer.", "cost": 1050.0, "grow": 1.0, "most": 1, "need": 480.0, "value": 1.0, "unit": "+", "sheet": "paket", "frame": 0},
]

const DEX: Array[Dictionary] = [
	{"id": "e_monitor", "name": "TÜPLÜ MONİTÖR", "text": "Ekranı görünce ağladı. Yirmi yıldır karanlıktaymış.", "rare": 0, "sheet": "etiket_esya_k", "frame": 0},
	{"id": "e_dolap", "name": "BUZDOLABI", "text": "Üstündeki pizza numaraları aranınca hâlâ açıyor.", "rare": 0, "sheet": "etiket_esya_k", "frame": 1},
	{"id": "e_yazici", "name": "YAZICI", "text": "Etiketleri kendi basmış. Suçunu itiraf etti.", "rare": 1, "sheet": "etiket_esya_k", "frame": 2},
	{"id": "e_disket", "name": "DEV DİSKET", "text": "1.44 megabayt. Üstündeki etiketler 3 gigabayt.", "rare": 1, "sheet": "etiket_esya_k", "frame": 3},
	{"id": "e_tost", "name": "TOST MAKİNESİ", "text": "İçinden bir etiket daha çıktı. Kızarmış.", "rare": 1, "sheet": "etiket_esya_k", "frame": 4},
	{"id": "e_kedi", "name": "KEDİYMİŞ", "text": "Mobilya sanmışlar. O da ses etmemiş.", "rare": 2, "sheet": "etiket_esya_k", "frame": 5},
	{"id": "e_kapi", "name": "KAPI", "text": "Arkasında ne var? Etiketin arkası var.", "rare": 2, "sheet": "etiket_esya_k", "frame": 6},
	{"id": "e_mezar", "name": "404 MEZARI", "text": "Burada yatan bulunamadı.", "rare": 3, "sheet": "etiket_esya_k", "frame": 7},
	{"id": "imzali", "name": "İMZALI EŞYA", "text": "Bütün etiketlerin altında senin imzan varmış.", "rare": 3, "sheet": "basyapit", "frame": 0},
	{"id": "indirim", "name": "SON İNDİRİM", "text": "Yüzde doksan dokuz. Kalan yüzde bir kargo.", "rare": 1, "sheet": "etiket_ozel", "frame": 0},
	{"id": "garanti", "name": "GARANTİ ETİKETİ", "text": "Sökülürse garanti biter. Söküldü. Bitti.", "rare": 2, "sheet": "etiket_ozel", "frame": 1},
	{"id": "kazan", "name": "KAZI KAZAN", "text": "Kazıdım, kazandım. Üçü de aynı yalan.", "rare": 2, "sheet": "etiket_ozel", "frame": 2},
	{"id": "dev", "name": "DEV ETİKET", "text": "Şartlar ve koşullar arka yüzde. Arka yüz yok.", "rare": 3, "sheet": "etiket_ozel", "frame": 3},
	{"id": "kedi", "name": "ÇIKARTMA KEDİ", "text": "Düz bir kedi. Yandan bakınca yok.", "rare": 2, "sheet": "etiket_ozel", "frame": 4},
	{"id": "kosan", "name": "BACAKLI ETİKET", "text": "Kampanyadan kaçıyor. Haklı.", "rare": 2, "sheet": "korsan", "frame": 0},
	{"id": "otuz", "name": "OTUZLUK YUMAK", "text": "Artık bir adı var: Süleyman.", "rare": 4, "sheet": "leke", "frame": 0},
	{"id": "d_tepe", "name": "DUVAR KÂĞIDI", "text": "Duvar kâğıdının altından masaüstü duvar kâğıdı çıktı.", "rare": 2, "sheet": "etiket_duvar_1_k", "frame": 0},
	{"id": "d_sari", "name": "SARI KORİDOR", "text": "Çıkış yok. Kapılar dürüst, üstünde yazıyor.", "rare": 2, "sheet": "etiket_duvar_2_k", "frame": 0},
	{"id": "d_uzay", "name": "UZAY", "text": "Ay sandığımız şey sürücüden çıkmamış bir disk.", "rare": 3, "sheet": "etiket_duvar_3_k", "frame": 0},
	{"id": "d_mavi", "name": "MAVİ EKRAN", "text": "Duvar çalışmayı durdurdu. Tuğlalar rapor gönderiyor.", "rare": 3, "sheet": "etiket_duvar_4_k", "frame": 0},
	{"id": "tep_seker", "name": "ŞEKERLEME", "text": "Dişe yapışır, vicdana yapışmaz.", "rare": 1, "sheet": "etiket_tepki", "frame": 4},
	{"id": "tep_balon", "name": "BALON PATLADI", "text": "Yüzüne yapıştı. O da sayılır.", "rare": 1, "sheet": "etiket_tepki", "frame": 5},
	{"id": "tep_lastik", "name": "LASTİK", "text": "Çekince uzuyor, bırakınca anlatıyor.", "rare": 1, "sheet": "etiket_tepki", "frame": 6},
	{"id": "tep_surup", "name": "ŞURUP", "text": "Günde üç etiket, tok karnına.", "rare": 1, "sheet": "etiket_tepki", "frame": 7},
	{"id": "tep_ari", "name": "ARI SOKTU", "text": "Etiketin canı yandı. Etiketin canı varmış.", "rare": 2, "sheet": "etiket_tepki", "frame": 8},
	{"id": "tep_kivilcim", "name": "KIVILCIM", "text": "Kazağını çıkarırken çıkanın aynısı.", "rare": 2, "sheet": "etiket_tepki", "frame": 9},
	{"id": "rulo_sakiz", "name": "SAKIZ TOPU", "text": "Çiğnenmiş. Kim çiğnedi, bilinmiyor.", "rare": 0, "sheet": "etiket_rulo", "frame": 0},
	{"id": "rulo_bal", "name": "BAL KAVANOZU", "text": "Kapağı bir kere açıldı, bir daha kapanmadı.", "rare": 0, "sheet": "etiket_rulo", "frame": 1},
	{"id": "rulo_sumuk", "name": "SÜMÜK YAĞMURU", "text": "Hava durumu: yer yer nezle.", "rare": 0, "sheet": "etiket_rulo", "frame": 2},
	{"id": "rulo_cirt", "name": "CIRT ŞERİDİ", "text": "Sessiz odada açmayın.", "rare": 0, "sheet": "etiket_rulo", "frame": 3},
	{"id": "evrim_sakiz", "name": "BALON SAKIZ", "text": "Dünya rekoru. Tanık yok, herkes yapıştı.", "rare": 3, "sheet": "etiket_rulo", "frame": 4},
	{"id": "evrim_bal", "name": "KOVAN", "text": "Arılar etiketten bal yapıyor. Tadı kâğıt.", "rare": 3, "sheet": "etiket_rulo", "frame": 5},
	{"id": "evrim_sumuk", "name": "DEV SALYANGOZ", "text": "Acelesi yok. Senin de olmasın.", "rare": 3, "sheet": "etiket_rulo", "frame": 6},
	{"id": "evrim_cirt", "name": "FERMUAR", "text": "Açıktı. Kimse söylemedi.", "rare": 3, "sheet": "etiket_rulo", "frame": 7},
	{"id": "kay_sakiz+bal", "name": "ŞEKER AĞDASI", "text": "Bir, iki... Üçü söylemezler.", "rare": 3, "sheet": "etiket_rulo", "frame": 8},
	{"id": "kay_sakiz+sumuk", "name": "SAKIZ CANAVARI", "text": "Masanın altından doğdu.", "rare": 3, "sheet": "etiket_rulo", "frame": 9},
	{"id": "kay_sakiz+cirt", "name": "LASTİK SAPAN", "text": "Camcı arkadaşımız sponsor oldu.", "rare": 3, "sheet": "etiket_rulo", "frame": 10},
	{"id": "kay_bal+sumuk", "name": "YAPIŞ YAPIŞ EL", "text": "Duvara fırlattık, beş yıldır aşağı iniyor.", "rare": 3, "sheet": "etiket_rulo", "frame": 11},
	{"id": "kay_bal+cirt", "name": "SİNEK KÂĞIDI", "text": "Sinek yok. Reklam var, o da vızıldıyor.", "rare": 3, "sheet": "etiket_rulo", "frame": 12},
	{"id": "kay_sumuk+cirt", "name": "KEDİ DİLİ", "text": "Zımpara 120 kum. Sevgi dolu.", "rare": 3, "sheet": "etiket_rulo", "frame": 13},
	{"id": "son_deri", "name": "DERİ DEĞİŞTİRME", "text": "Altından yeni bir eşya çıktı. Aynısı.", "rare": 5, "sheet": "etiket_rulo", "frame": 14},
	{"id": "son_delik", "name": "YAPIŞKAN DELİK", "text": "Yan bilgisayarın etiketleri de bizde artık.", "rare": 5, "sheet": "etiket_rulo", "frame": 15},
	{"id": "son_tirnak", "name": "DEV TIRNAK", "text": "Kime ait olduğunu sormadık.", "rare": 5, "sheet": "etiket_rulo", "frame": 16},
]

const RULES: Dictionary = {
	"yuvarla": {"name": "YUVARLANAN YUMAK", "text": "Bıraktığın yumak rafa uçmaz, eşyanın üstünde yuvarlanır, önüne çıkanı da toplar."},
	"buyume": {"name": "ŞİŞEN İLAN", "text": "Bekleyen etiket büyür, iki kata kadar çok öder."},
	"tekrar": {"name": "HAYALET EL", "text": "Yumağı bırakınca hayaleti aynı yolu bir daha gider, kalanları söker."},
	"bulasma": {"name": "RENK BULAŞTI", "text": "Yumağa giren etiket komşusunu kendi rengine boyar. Aynı renk yarım tutar."},
	"kavga": {"name": "REKLAM SAVAŞI", "text": "Üst üste iki ayrı renk dövüşür. Kazanan öbürünü yer, onun parasını da taşır."},
	"miknatis": {"name": "ÇEKİCİ TEKLİF", "text": "Etiketler yumağa doğru kendileri kayar."},
	"yercekimsiz": {"name": "HAVADA KALAN İLAN", "text": "Etiketler kendiliğinden kalkıp havada süzülür. Havadakini toplamak bedavadır."},
}

const COMBOS: Array[Dictionary] = [
	{"id": "onlu", "a": "arka", "b": "kagit", "name": "ARKALI ÖNLÜ", "text": "Arkası basılı etiket de tam tutar, yumak kısalmaz."},
	{"id": "kosu", "a": "ayak", "b": "gidik", "name": "SABAH KOŞUSU", "text": "Eşya gülünce düşen etiketler yerine altı etiket birden koşmaya başlar."},
	{"id": "duvar", "a": "koca", "b": "boy", "name": "DUVAR KÂĞIDI", "text": "Poster iki kat öder, altındaki bütün etiketleri gevşetir."},
	{"id": "temizcek", "a": "tirnak", "b": "yapis", "name": "TEMİZ ÇEKİŞ", "text": "Yırtılmadan kopan etiket üç etiketlik daha fazla tutar."},
	{"id": "yedek", "a": "raf", "b": "rulo", "name": "YEDEK RULO", "text": "Salınan her üç rulodan biri dolu kalır."},
	{"id": "zam", "a": "seri", "b": "kat", "name": "TOPLU ZAM", "text": "On etiketten büyük her yumak bütün ruloları üçte bir doldurur."},
	{"id": "vitrin", "a": "kagit", "b": "bufe:tabela", "name": "YANIP SÖNEN REKLAM", "text": "Eşyalar iki indirim etiketiyle gelir."},
]

const BAKI: Dictionary = {
	"istif": {"need": "raf", "name": "BİRAZI DURSUN", "text": "Rafa giden yumaktan bir parça elinde kalır: sıradaki yumak daha çok tutar."},
	"hinc": {"need": "tirnak", "name": "SİNİRLE YIRTTI", "text": "Yırtılan etiket çevresindekileri de söker, hepsi yumağa girer."},
	"uyku": {"need": "rulo", "name": "UYKUDA SÖKER", "text": "Birkaç saniyede bir uyurken bir etiketi tırnaklar, düşürür."},
	"kibir": {"need": "seri", "name": "KUSURSUZ İŞ", "text": "Hiç yırtmadan temizlenen eşya iki kat bitirme parası verir."},
	"obur": {"need": "yapis", "name": "TUTKAL SEVER", "text": "Yumağa giren her onuncu etiketi yer, onun parasını beş kat verir."},
}

const EVENTS: Array[Dictionary] = [
	{"id": "yagmur", "name": "REKLAM YAĞMURU", "text": "Gökten etiket yağıyor, hepsi gevşek", "time": 14.0, "tint": "6fd6ff"},
	{"id": "basici", "name": "ETİKETÇİ GELDİ", "text": "Söktüğünü geri yapıştırıyor. Üstüne sür ya da tıkla", "time": 18.0, "tint": "ff9a3c"},
	{"id": "dev", "name": "DEV ETİKET", "text": "Köşeden tut, YAVAŞ çek. Tek parça çıkarsa servet", "time": 26.0, "tint": "ff8fd0"},
	{"id": "songun", "name": "SON GÜN", "text": "Bütün yumaklar iki kat öder", "time": 15.0, "tint": "ffc93a"},
	{"id": "ruzgar", "name": "VANTİLATÖR AÇIK KALDI", "text": "Köşeler uçuşuyor, her etiket yarım tutar", "time": 15.0, "tint": "dfe8ee"},
	{"id": "kedi", "name": "ÇIKARTMA KEDİ", "text": "Eşyanın üstünde koşuyor. Yumağı değdir ya da tıkla", "time": 14.0, "tint": "ffb347"},
	{"id": "kazan", "name": "KAZI KAZAN", "text": "Üç gümüş etiketi AYNI yumağa topla", "time": 20.0, "tint": "d8dcea"},
	{"id": "kesinti", "name": "AMPUL PATLADI", "text": "Yalnız elinin çevresi görünür. Hepsi yarı kat fazla", "time": 15.0, "tint": "9a8cff"},
	{"id": "kampanya", "name": "KARIŞIK KAMPANYA", "text": "Tek yumakta 3 ayrı tepkime yap: rulolar +%50 dolar, dolu rulo büyür", "time": 14.0, "tint": "ff8fd0"},
]

const ESYA: Array[String] = ["monitor", "dolap", "yazici", "disket", "tost", "kedi", "kapi", "mezar"]
const ESYA_NAME: Array[String] = ["TÜPLÜ MONİTÖR", "BUZDOLABI", "YAZICI", "DEV DİSKET", "TOST MAKİNESİ", "KEDİYMİŞ", "KAPI", "404 MEZARI"]
## Etiket boyları: küçük, orta, büyük, dev (yarı ölçü). NEED: bu boyu kaldırmak için yumakta olması gereken etiket.
const HALF: Array[Vector2] = [Vector2(22, 15), Vector2(34, 23), Vector2(53, 36), Vector2(140, 98)]
const COST: Array[float] = [1.0, 1.6, 2.6, 4.0]
const WORTH: Array[float] = [1.0, 2.1, 4.6, 15.0]
const NEED: Array[int] = [0, 3, 7, 16]
const DESIGNS := 12
const GIANTS := 3
const HOME := Vector2(250, 190)
const SPAN := Vector2(142, 96)
const MOST_LABELS := 64

const PRICE := 0.05
const GRIP := 4.0
const FREE_AT := 0.7
const TEAR_WAIT := 0.16
## Temiz eşya bu kadar parlar, sonra sıradaki gelir.
const GLEAM := 0.85

var rulo := Rulo.new()
var art := Cizim.new()
var duvar := Duvar.new()

## Eşya: {n, x (kayma), state "gelir"/"durur"/"gider", total, torn, again, t, shine}
var thing: Dictionary = {}
## Tertemiz olup yana kayan eski eşya: {n, x, signed}
var gone: Dictionary = {}
## Etiket: {d, g, size, at, poly, uv, z, worth, share, loose, walk, air, tag, left, grow, cov, vel}
var labels: Array[Dictionary] = []
## Çekilen köşe: {of, corner, pull, late}
var peel: Dictionary = {}
## Eldeki yumak: {bits [{d, g, size, off, rot}], stick, sum, last, torn, silver, same}
var wad: Dictionary = {}
## Uçan yumaklar: {bits, from, at, to, t, sum, n, counts, roll}
var flying: Array[Dictionary] = []
## Sökülüp savrulanlar (yalnız gösteri).
var chips: Array[Dictionary] = []
var cats: Array[Dictionary] = []
var foes: Array[Dictionary] = []
var floor_count := 0

var _z := 0
var _stale := true
var _lift_wait := 0.0
var _path := PackedVector2Array()
var _path_wait := 0.0
var _stuck := 0
var _wads := 0
var _lifted := 0
var _keep := 0.0
var _laugh := 7.0
var _giggle := 0.0
var _nap := 3.0
var _shrug := 0.0
var _rule_wait := 1.0
var _react_wait := 0.0
var _done := 0
var _best_shown := 0.0
var _event := {}
var _event_left := 0.0
var _event_next := 30.0
var _event_tick := 0.0
var _event_last := ""
var _also := ""
var _dark := 0.0
## Coşku: masaüstünün kalkan köşesi (0-1) ve açılan göz.
var corner := 0.0
var _corner_to := 0.0
var _bot_wait := 0.0
var _bot_goal: Dictionary = {}


# ---------------------------------------------------------------- kuruluş

func begin() -> void:
	rulo.k = self
	art.k = self
	duvar.k = self
	rulo.unpack()
	_event_next *= rush()
	_done = int(game.progress.job_count(id, "temiz"))
	_bring()
	thing.x = 0.0
	thing.state = "durur"


func finish() -> void:
	if not wad.is_empty():
		_throw()
	rulo.clear()
	while not flying.is_empty():
		_land(flying[0], false)
	rulo.pack()


## Rulo rafı sorar: salınan rulo dolu kalsın mı, büyüyen rulo fişe yazılsın.
func spare_roll() -> bool:
	return combo("yedek") and randf() < 0.33


## İndirim avı: eldeki eşyaya hemen iki indirim yapışır.
func asked(name_id: String) -> void:
	if name_id == "indirim" and thing.get("state", "") == "durur":
		for i in 2:
			var tag := _stick(_spot(0), 1)
			tag.tag = "indirim"
			tag.left = 16.0
		_stale = true


func body() -> Rect2:
	return Rect2(HOME - SPAN, SPAN * 2.0)


func _bring(again := false) -> void:
	labels.clear()
	peel = {}
	_bot_goal = {}
	_shrug = 0.0
	var n := randi() % ESYA.size()
	if _done < ESYA.size() and not again:
		n = _done % ESYA.size()
	if again:
		n = thing.n
	var count := 9 if _done == 0 and game.progress.feat(id) < 12.0 else 15 + int(up("kat")) + mini(6, _done / 2)
	if again:
		count *= 2
	thing = {"n": n, "x": 420.0, "state": "gelir", "total": 0, "torn": 0, "again": again, "t": 0.0, "shine": 0.0, "wobble": 0.0}
	for i in mini(count, MOST_LABELS - 4):
		var size := _roll_size(i, count)
		_stick(_spot(size), size)
	for i in 3 if asks("indirim") else 2 if combo("vitrin") else 1:
		if _done >= 1:
			var tag := _stick(_spot(0), 1)
			tag.tag = "indirim"
			tag.left = 16.0
	if _done >= 3 and randf() < 0.45:
		_stick(_spot(1), 1).tag = "garanti"
	if has_up("koca") and _done % 3 == 2 and not again:
		_poster()
	_stale = true


## İlk etiketler büyük (altta), sonrakiler küçük (üstte): kat kat görünsün.
func _roll_size(i: int, count: int) -> int:
	var big := 0.12 + up("boy") * 0.6
	if i < count * 0.4:
		return 2 if randf() < 0.45 + up("boy") else 1
	return 2 if randf() < big else 1 if randf() < 0.42 else 0


func _spot(size: int) -> Vector2:
	var room_left := SPAN - HALF[size] * 0.75
	return HOME + Vector2(randf_range(-room_left.x, room_left.x), randf_range(-room_left.y, room_left.y))


func _stick(at: Vector2, size: int, glue := "") -> Dictionary:
	_z += 1
	var half := HALF[size]
	var turn := randf_range(-0.16, 0.16) if size < 3 else 0.0
	var poly := PackedVector2Array()
	if glue == "" and _is("kampanya"):
		glue = _check_glue(at)
	for side: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		poly.append(at + (side * half).rotated(turn))
	var label := {
		"d": randi() % (GIANTS if size == 3 else DESIGNS), "g": Rulo.ORDER.pick_random() if glue == "" else glue, "size": size, "at": at, "poly": poly,
		"uv": PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]), "z": _z, "worth": WORTH[size], "share": 1.0, "loose": 0.0,
		"walk": 0.0, "air": false, "tag": "", "left": 0.0, "grow": 1.0, "cov": false, "vel": Vector2.ZERO, "gone": false, "pop": 0.0,
	}
	labels.append(label)
	thing.total = int(thing.total) + 1
	_stale = true
	return label


## Karışık kampanya: eşyanın o karesine düşen yapışkan, dört renk dama gibi.
func _check_glue(at: Vector2) -> String:
	return Rulo.ORDER[posmod(floori((at.x - 100.0) / 48.0) + 2 * floori((at.y - 80.0) / 40.0), 4)]


func _poster() -> Dictionary:
	var label := _stick(HOME, 3)
	label.tag = "dev"
	label.pop = 1.0
	return label


## Başka bilgisayardan düşen etiket (Yapışkan Delik, yağmur, coşku).
func stray() -> void:
	if labels.size() < MOST_LABELS:
		var label := _stick(_spot(0), 0 if randf() < 0.6 else 1)
		label.loose = 1.0
		label.pop = 1.0


# ---------------------------------------------------------------- yardımcılar

func _is(event: String) -> bool:
	return not _event.is_empty() and (_event.id == event or _also == event)


## Yumağın kalabalık çarpanı.
func crowd(n: int) -> float:
	return 1.0 + n * (0.04 + up("seri"))


func _rate() -> float:
	var rate := PRICE * (1.0 + up("kagit")) * sqrt(strength())
	if _is("songun"):
		rate *= 2.0
	if _is("kesinti"):
		rate *= 1.5
	return rate


func worth_of(label: Dictionary) -> float:
	var worth: float = float(label.worth) * float(label.share) * lerpf(1.0, 2.0, (float(label.grow) - 1.0) / 0.5)
	if label.tag == "indirim" and float(label.left) > 0.0:
		worth *= 4.0
	elif label.tag == "garanti":
		worth *= 3.0
	elif label.tag == "dev" and combo("duvar"):
		worth *= 2.0
	if float(label.walk) > 0.0:
		worth *= 2.0
	return worth


func _area(poly: PackedVector2Array) -> float:
	var sum := 0.0
	for i in poly.size():
		sum += poly[i].cross(poly[(i + 1) % poly.size()])
	return absf(sum) * 0.5


func _middle(poly: PackedVector2Array) -> Vector2:
	var sum := Vector2.ZERO
	for point in poly:
		sum += point
	return sum / poly.size()


## Üstünde başka etiket olanlar "kapalı"dır; ancak üstü açılınca yumağa yapışır.
func _sort_out() -> void:
	_stale = false
	for i in labels.size():
		var low := labels[i]
		low.cov = false
		for j in range(i + 1, labels.size()):
			if Geometry2D.is_point_in_polygon(low.at, labels[j].poly):
				low.cov = true
				break


func _shift_label(label: Dictionary, by: Vector2) -> void:
	var poly: PackedVector2Array = label.poly
	for i in poly.size():
		poly[i] += by
	label.poly = poly
	label.at += by


func _gap(label: Dictionary, at: Vector2) -> float:
	var poly: PackedVector2Array = label.poly
	if Geometry2D.is_point_in_polygon(at, poly):
		return 0.0
	var best := 9999.0
	for i in poly.size():
		best = minf(best, at.distance_to(Geometry2D.get_closest_point_to_segment(at, poly[i], poly[(i + 1) % poly.size()])))
	return best


func _covered(label: Dictionary) -> bool:
	return bool(label.cov) and not bool(label.air) and float(label.walk) <= 0.0


func nearest(at: Vector2) -> Dictionary:
	var best := {}
	var gap := INF
	for label in labels:
		if not _covered(label) and label.at.distance_squared_to(at) < gap and not _held(label):
			gap = label.at.distance_squared_to(at)
			best = label
	return best


func biggest() -> Dictionary:
	var best := {}
	for label in labels:
		if not _covered(label) and not _held(label) and int(label.size) < 3 and (best.is_empty() or float(label.worth) * float(label.share) > float(best.worth) * float(best.share)):
			best = label
	return best


func any_label() -> Dictionary:
	var open := labels.filter(func(label: Dictionary) -> bool: return not _covered(label) and not _held(label))
	return open.pick_random() if not open.is_empty() else {}


func _held(label: Dictionary) -> bool:
	return not peel.is_empty() and is_same(peel.of, label)


## Yakındaki etiketleri bir noktaya kaydırır.
func pull(to: Vector2, reach_px: float, step_px: float) -> void:
	for label in labels:
		if int(label.size) == 3 or _held(label):
			continue
		var gap: float = label.at.distance_to(to)
		if gap < reach_px and gap > 4.0:
			_shift_label(label, (to - label.at).limit_length(step_px / (1.0 + 0.5 * int(label.size))))
			_stale = true


# ---------------------------------------------------------------- söküm (rulolar ve kendiliğinden düşenler)

## Rulo söker: para rulonun yumağına yazılır.
func rip(label: Dictionary, act: Dictionary) -> void:
	if bool(label.gone):
		return
	act.got = int(act.got) + 1
	act.sum = float(act.sum) + worth_of(label) * _rate() * 0.8
	_peeled(label, act.at)
	_remove(label)
	_chip(label, act.at)
	play("ret", minf(2.2, 0.9 + 0.05 * int(act.got)), 40, -3.0)


func rip_around(act: Dictionary, at: Vector2, reach_px: float, most: int, deep := false) -> int:
	if _stale:
		_sort_out()
	var got := 0
	for i in range(labels.size() - 1, -1, -1):
		if got >= most:
			break
		var label := labels[i]
		if _held(label) or (_covered(label) and not deep) or (int(label.size) == 3 and not deep):
			continue
		if label.at.distance_to(at) < reach_px or _gap(label, at) < reach_px * 0.35:
			rip(label, act)
			got += 1
	return got


## En üstteki kat: üstü açık ne varsa.
func rip_top(act: Dictionary) -> void:
	if _stale:
		_sort_out()
	for label: Dictionary in labels.filter(func(item: Dictionary) -> bool: return not _covered(item) and not _held(item)):
		rip(label, act)


## Her sökülen etiket buradan sayılır (yumak, rulo, kendiliğinden).
func _peeled(label: Dictionary, at: Vector2) -> void:
	_lifted += 1
	feat()
	score("etiket")
	if label.tag == "indirim" and float(label.left) > 0.0:
		job("indirim")
		note("indirim", at)
		_word(label.at, "İNDİRİM x4", Color("ff6a5a"), 11)
	elif label.tag == "garanti":
		note("garanti", at)
		_word(label.at, "GARANTİ BİTTİ", RetroUI.ACCENT_RED, 12)
		play("patla", 1.3)
		jolt(4.0, 0.25)
		for other in labels:
			if not is_same(other, label):
				other.loose = 1.0
	elif label.tag == "dev":
		note("dev", at)
		if combo("duvar"):
			for other in labels:
				other.loose = 1.0
	if float(label.walk) > 0.0:
		note("kosan", at)


func _remove(label: Dictionary) -> void:
	label.gone = true
	for i in labels.size():
		if is_same(labels[i], label):
			labels.remove_at(i)
			break
	_stale = true


## Savrulan kâğıt (yalnız gösteri).
func _chip(label: Dictionary, from: Vector2) -> void:
	floor_count += 1
	if quiet or chips.size() > 70:
		return
	var way: Vector2 = (label.at - from).normalized() if label.at.distance_to(from) > 2.0 else Vector2.UP.rotated(randf_range(-0.8, 0.8))
	chips.append({"d": label.d, "g": label.g, "size": label.size, "at": label.at, "vel": way * randf_range(40, 150) + Vector2(randf_range(-40, 40), -130), "rot": 0.0, "spin": randf_range(-7, 7), "left": 1.6})


func _word(at: Vector2, words: String, tint: Color, size := 10) -> void:
	if not quiet:
		fx.word(at, words, tint, size)


## Kendiliğinden düşen etiket: parası hemen ödenir.
func _drop(label: Dictionary) -> void:
	pay(label.at, worth_of(label) * _rate())
	_peeled(label, label.at)
	_remove(label)
	_chip(label, label.at + Vector2(0, 20))


# ---------------------------------------------------------------- köşe çekmek

## Kıvrılma: köşe "corner"dan "to"ya gelince kâğıdın düz kalan ve kalkan parçası. {flat, flat_uv, curl, curl_uv, line}
static func fold(poly: PackedVector2Array, uv: PackedVector2Array, from: Vector2, to: Vector2) -> Dictionary:
	var way := to - from
	var out := {"flat": PackedVector2Array(), "flat_uv": PackedVector2Array(), "curl": PackedVector2Array(), "curl_uv": PackedVector2Array(), "line": PackedVector2Array()}
	if way.length() < 0.5:
		out.flat = poly
		out.flat_uv = uv
		return out
	var n := way.normalized()
	var mid := (from + to) * 0.5
	for i in poly.size():
		var j := (i + 1) % poly.size()
		var a := (poly[i] - mid).dot(n)
		var b := (poly[j] - mid).dot(n)
		if a >= 0.0:
			out.flat.append(poly[i])
			out.flat_uv.append(uv[i])
		else:
			out.curl.append(poly[i] - n * a * 2.0)
			out.curl_uv.append(uv[i])
		if (a >= 0.0) != (b >= 0.0):
			var share := a / (a - b)
			var cut := poly[i].lerp(poly[j], share)
			var cut_uv := uv[i].lerp(uv[j], share)
			out.flat.append(cut)
			out.flat_uv.append(cut_uv)
			out.curl.append(cut)
			out.curl_uv.append(cut_uv)
			out.line.append(cut)
	return out


## Basılan yerdeki etiketin köşesini tutar.
func _grab(at: Vector2) -> bool:
	if _stale:
		_sort_out()
	var pick := {}
	for i in range(labels.size() - 1, -1, -1):
		if Geometry2D.is_point_in_polygon(at, labels[i].poly):
			pick = labels[i]
			break
	if pick.is_empty():
		var best := 16.0
		for label in labels:
			var gap := _gap(label, at)
			if gap < best and not _covered(label):
				best = gap
				pick = label
	if pick.is_empty():
		return false
	var poly: PackedVector2Array = pick.poly
	var corner_at := poly[0]
	for point in poly:
		if point.distance_to(at) < corner_at.distance_to(at):
			corner_at = point
	peel = {"of": pick, "corner": corner_at, "pull": Vector2.ZERO, "start": at, "late": 0.0, "share": 0.0}
	pick.walk = 0.0
	pick.air = false
	play("bant", 1.7, 60, -9.0)
	return true


func _step_peel(delta: float) -> void:
	var label: Dictionary = peel.of
	if bool(label.gone):
		peel = {}
		return
	if not pad.fire:
		# Bırakılan köşe geri yapışmaz: gevşek kalır, sonra yumağa bedava gelir.
		if float(peel.share) > 0.25:
			label.loose = 1.0
			_word(label.at, "gevşedi", RetroUI.TEXT_LIGHT, 9)
		peel = {}
		return
	var size := int(label.size)
	var hand := pad.aim - Vector2(peel.start)
	var inward: Vector2 = label.at - Vector2(peel.corner)
	# Hangi yana çekilirse çekilsin köşe etiketin üstüne doğru kıvrılır.
	if hand.length() > 1.0 and inward.length() > 1.0:
		var angle := inward.angle_to(hand)
		if absf(angle) > 1.2:
			hand = inward.normalized().rotated(signf(angle) * 1.2 * (1.0 - clampf((absf(angle) - 1.2) / 2.0, 0.0, 0.8))) * hand.length()
	var speed := (150.0 + 62.0 * size) * (1.0 + up("tirnak")) * swift() * (1.6 if float(label.loose) > 0.0 or _is("ruzgar") else 1.0)
	var was: Vector2 = peel.pull
	var lag := (hand - was).length()
	peel.pull = was + (hand - was).limit_length(speed * delta)
	# Elin köşeden çok ileri giderse kâğıt gerilir, sonra yırtılır.
	var slack := (78.0 + 30.0 * size) * (1.0 + 0.6 * up("tirnak")) * reach()
	peel.late = float(peel.late) + delta if lag > slack else maxf(0.0, float(peel.late) - delta * 2.0)
	var now := fold(label.poly, label.uv, peel.corner, Vector2(peel.corner) + Vector2(peel.pull))
	var all := _area(label.poly)
	peel.share = _area(now.curl) / maxf(1.0, all)
	peel.lag = clampf(lag / slack, 0.0, 1.0)
	if Vector2(peel.pull).distance_to(was) > 0.4:
		play("kay", 0.8 + 0.7 * float(peel.share), 90, 4.0)
	if float(peel.share) >= FREE_AT:
		_free(label, false)
	elif float(peel.late) > TEAR_WAIT and float(peel.share) > 0.08 and float(label.loose) <= 0.0:
		_tear(label, now)


## Etiket koptu: yumak başlar.
func _free(label: Dictionary, torn: bool) -> void:
	peel = {}
	_start_wad(int(label.size))
	if not torn:
		if combo("temizcek"):
			wad.stick = float(wad.stick) + 3.0
		if label.tag == "dev" or int(label.size) == 3:
			job("dev")
			shout("TEK PARÇA!", Color("ff8fd0"))
			jolt(6.0, 0.35)
			play("buyuk", 0.8)
			wad.stick = float(wad.stick) + 8.0
	_into(label, true)
	play("cirt", 1.35 - 0.2 * int(label.size), 30)
	jolt(1.0 + int(label.size), 0.1)
	_neighbours(label)


func _tear(label: Dictionary, now: Dictionary) -> void:
	thing.torn = int(thing.torn) + 1
	var share: float = peel.share
	var hand_at := Vector2(peel.corner) + Vector2(peel.pull)
	peel = {}
	_start_wad(0)
	wad.stick = maxf(1.0, float(wad.stick) * 0.6)
	wad.torn = true
	play("dilim", 1.3)
	_word(label.at, "YIRTILDI", RetroUI.ACCENT_RED, 11)
	jolt(2.0, 0.12)
	var part := label.duplicate()
	part.share = float(label.share) * share
	part.size = mini(int(label.size), 1)
	part.at = hand_at
	part.tag = ""
	_into(part, true)
	# Kalan parça küçükse o da düşer: kimse kırıntı aramasın.
	label.share = float(label.share) * (1.0 - share)
	if float(label.share) < 0.42 or now.flat.size() < 3:
		_drop(label)
	else:
		label.poly = now.flat
		label.uv = now.flat_uv
		label.at = _middle(now.flat)
		label.loose = 1.0
		_stale = true
	if baki("hinc"):
		for i in 3:
			var other := nearest(hand_at)
			if not other.is_empty() and other.at.distance_to(hand_at) < 90.0:
				_into(other, true)


func _neighbours(label: Dictionary) -> void:
	if has_up("ayak"):
		var other := nearest(label.at)
		if not other.is_empty() and other.at.distance_to(label.at) < 120.0 and int(other.size) < 3:
			_run(other)


func _run(label: Dictionary) -> void:
	label.walk = 6.0
	label.vel = Vector2.from_angle(randf() * TAU) * randf_range(45, 75)
	if not quiet:
		fx.dust(label.at)


# ---------------------------------------------------------------- yumak

func _start_wad(size: int) -> void:
	if not wad.is_empty():
		return
	var stick := GRIP + up("yapis") + 0.8 * size + _keep
	_keep = 0.0
	if has_up("arka") and not combo("onlu"):
		stick *= 0.75
	wad = {"bits": [], "stick": stick, "full": stick, "sum": 0.0, "last": "", "same": 0, "torn": false, "silver": 0, "counts": {}, "shake": 0.0, "n": 0, "big": 0.0}
	_path.clear()
	_wads += 1


func wad_reach() -> float:
	return (15.0 + minf(26.0, 2.4 * sqrt(float(wad.n) * 6.0))) * (1.0 + up("avuc")) * reach()


func cost_of(label: Dictionary) -> float:
	if wild() or float(label.loose) > 0.0 or bool(label.air) or float(label.walk) > 0.0:
		return 0.0
	var cost := COST[int(label.size)]
	if label.g == wad.last:
		cost *= 0.5
	if _is("ruzgar"):
		cost *= 0.5
	return cost


func _can_lift(label: Dictionary) -> bool:
	# Elin yapışkansa ilk etiket hangi boy olursa olsun kalkar (poster hariç).
	return int(wad.n) >= NEED[int(label.size)] or wild() or float(label.walk) > 0.0 or (int(wad.n) == 0 and has_up("el") and int(label.size) < 3)


## Etiket yumağa girer. free: bedelsiz, tepkime zinciri başlatmaz.
func _into(label: Dictionary, free := false) -> void:
	if wad.is_empty() or bool(label.gone) and label.share > 0.0 and not free:
		return
	var paid := 0.0 if free else cost_of(label)
	wad.stick = float(wad.stick) - paid
	wad.full = maxf(float(wad.full), float(wad.stick))
	wad.n = int(wad.n) + 1
	wad.big = 1.0
	var worth := worth_of(label) * (1.66 if has_up("arka") else 1.0)
	if baki("obur") and _lifted % 10 == 9:
		worth *= 5.0
		_word(pad.aim, "HAP", RetroUI.ACCENT_GREEN, 12)
		play("gol_ham", 1.2)
	wad.sum = float(wad.sum) + worth
	wad.counts[label.g] = int(wad.counts.get(label.g, 0)) + 1
	if label.tag == "gumus":
		wad.silver = int(wad.silver) + 1
		if int(wad.silver) == 3:
			wad.silver = 0
			wad.sum = float(wad.sum) + 40.0
			note("kazan", pad.aim)
			shout("ÜÇÜ DE AYNI: KAZANDIN", Color("d8dcea"))
			play("sandik")
			_event_left = 0.0
	var ring := 4.0 + 3.1 * sqrt(float(wad.n))
	wad.bits.append({"d": label.d, "g": label.g, "size": mini(2, int(label.size)), "off": Vector2.from_angle(randf() * TAU) * randf_range(ring * 0.5, ring), "rot": randf() * TAU, "from": label.at, "t": 0.0})
	if wad.bits.size() > 34:
		wad.bits.remove_at(0)
	_peeled(label, pad.aim)
	if not bool(label.gone):
		_remove(label)
	play("pit", minf(2.4, 0.8 + 0.06 * int(wad.n)), 25)
	var before: String = wad.last
	wad.last = label.g
	wad.same = int(wad.same) + 1 if before == label.g else 1
	if rule("bulasma"):
		var other := nearest(label.at)
		if not other.is_empty() and other.at.distance_to(label.at) < 90.0:
			other.g = label.g
	if before != "" and before != label.g and not free and _react_wait <= 0.0:
		_react(before, label)


func _react(before: String, label: Dictionary) -> void:
	var key := Rulo.pair(before, label.g)
	var row: Dictionary = Rulo.REACTS[key]
	_react_wait = 0.55
	var at: Vector2 = label.at
	note("tep_" + str(row.id), at)
	job_kind("tepki", row.id)
	_word(at - Vector2(0, 14), row.name, row.tint, 12)
	if _is("kampanya") and not wad.is_empty() and not wad.get("camp_done", false):
		var seen: Dictionary = wad.get_or_add("camp", {})
		seen[key] = true
		if seen.size() >= 3:
			wad["camp_done"] = true
			rulo.campaign()
			_word(at - Vector2(0, 28), "KAMPANYA: RAFLAR +%50!", RetroUI.ACCENT_AMBER, 13)
			play("yuzde", 1.3, 80)
	if not quiet:
		fx.ring(at, row.tint, 46.0, 0.35)
		fx.burst(at, row.tint, 14, 150.0)
	match str(row.id):
		"seker":
			wad.sum = float(wad.sum) + 2.0 + 0.25 * int(wad.n)
			play("para", 1.4)
		"balon":
			play("patla", 1.7, 60, -5.0)
			_bring_in(2, func() -> Dictionary: return nearest(at))
		"lastik":
			wad.stick = float(wad.stick) + 2.4
			play("zipla", 0.8)
		"surup":
			play("islak_boya", 1.3)
			for other in labels:
				if other.at.distance_to(at) < 85.0:
					other.loose = 1.0
		"ari":
			play("uyandi", 1.6, 60, -5.0)
			_bring_in(1, biggest)
		"kivilcim":
			play("sihir", 1.5, 60, -4.0)
			_bring_in(3, func() -> Dictionary:
				var same := labels.filter(func(other: Dictionary) -> bool: return other.g == label.g and not _covered(other) and int(other.size) < 3)
				return same.pick_random() if not same.is_empty() else {})


func _bring_in(count: int, pick: Callable) -> void:
	for i in count:
		if _stale:
			_sort_out()
		var other: Dictionary = pick.call()
		if other.is_empty() or int(other.size) == 3:
			return
		_into(other, true)


func _step_wad(delta: float) -> void:
	wad.shake = maxf(0.0, float(wad.shake) - delta)
	wad.big = maxf(0.0, float(wad.big) - delta * 6.0)
	for bit: Dictionary in wad.bits:
		bit.t = minf(1.0, float(bit.t) + delta * 7.0)
	_path_wait -= delta
	if _path_wait <= 0.0 and _path.size() < 90:
		_path_wait = 0.05
		_path.append(pad.aim)
	if not pad.fire and _stuck <= 0:
		_throw()
		return
	if _stuck > 0 and pad.tap:
		_stuck -= 1
		wad.shake = 0.3
		play("tokat", 1.0 + 0.2 * (3 - _stuck))
		_word(pad.aim - Vector2(0, 26), "SALLA x%d" % _stuck if _stuck > 0 else "DÜŞTÜ", RetroUI.ACCENT_AMBER, 12)
		if _stuck <= 0:
			_throw()
			return
	_lift_wait -= delta
	if rule("miknatis"):
		pull(pad.aim, 120.0, 46.0 * delta)
	if thing.state == "gelir" or _lift_wait > 0.0 or (float(wad.stick) <= 0.0 and not wild()):
		return
	if _stale:
		_sort_out()
	var reach_px := wad_reach()
	var best := {}
	var best_cost := INF
	for i in range(labels.size() - 1, -1, -1):
		var label := labels[i]
		if _covered(label) or _gap(label, pad.aim) > reach_px:
			continue
		if not _can_lift(label):
			label.no = 0.35
			continue
		var cost := cost_of(label)
		if cost < best_cost:
			best_cost = cost
			best = label
	if not best.is_empty():
		_lift_wait = 0.045 if wild() else 0.075
		var at: Vector2 = best.at
		_into(best)
		if has_up("ayak") and int(wad.n) % 4 == 0:
			_neighbours({"at": at})
		if float(wad.stick) <= 0.0 and not wild():
			wad.shake = 0.5
			_word(pad.aim - Vector2(0, 30), "DOLDU, BIRAK", RetroUI.ACCENT_AMBER, 11)
			play("kilit", 1.6, 200, -8.0)


func told_wad(n: int, at: Vector2, by_roll := false) -> void:
	if n >= 6:
		_word(at - Vector2(0, 26), "%d ETİKET" % n, Color("7affd8") if by_roll else RetroUI.ACCENT_AMBER, 11 + mini(8, n / 3))


func _throw() -> void:
	var n := int(wad.n)
	_stuck = 0
	if n == 0:
		wad = {}
		return
	# Duvarın topu hazır kalabalıktır, fişteki büyük yumaktan sayılmaz.
	if not wad.has("wall"):
		job("yumak", float(n))
	if n >= 30 and not wad.has("wall"):
		note("otuz", pad.aim)
	told_wad(n, pad.aim)
	if combo("zam") and n >= 10:
		for roll in rulo.shelf:
			roll.load = minf(1.0, float(roll.load) + 0.34)
	if baki("istif"):
		_keep = 2.5
	var to := rulo.home(wad.counts)
	flying.append({"bits": wad.bits, "at": pad.aim, "from": pad.aim, "to": rulo.slot_area(to).get_center() if to >= 0 else Vector2(560, 332), "t": 0.0, "sum": wad.sum, "n": n, "counts": wad.counts, "roll": rule("yuvarla"), "act": {}, "rate": _rate()})
	if rule("tekrar") and _path.size() > 3:
		rulo.acts.append({"kind": "hayalet", "evo": false, "lv": 1, "at": _path[0], "vel": Vector2.ZERO, "left": _path.size() * 0.05 + 0.45, "age": -0.45, "tick": 0.0, "got": 0, "sum": 0.0, "mult": 0.7, "big": 22.0 * (1.0 + up("avuc")), "bits": [], "shots": 0, "path": _path.duplicate()})
	play("firlat", clampf(1.4 - 0.02 * n, 0.7, 1.4))
	jolt(minf(6.0, 0.5 + n * 0.25), 0.15)
	wad = {}


func _step_flying(delta: float) -> void:
	for i in range(flying.size() - 1, -1, -1):
		var item := flying[i]
		if bool(item.roll):
			# YUVARLA: önce eşyayı bir baştan bir başa ezer.
			if item.act.is_empty():
				var left_side: bool = item.at.x < HOME.x
				item.act = {"at": item.at, "got": 0, "sum": 0.0, "way": 1.0 if left_side else -1.0, "tick": 0.0}
			var act: Dictionary = item.act
			act.at += Vector2(float(act.way) * 330.0 * delta, 0)
			item.at = act.at
			act.tick = float(act.tick) - delta
			if float(act.tick) <= 0.0:
				act.tick = 0.05
				rip_around(act, act.at, 20.0 + 2.0 * sqrt(float(item.n) * 4.0), 1)
			if act.at.x < 60.0 or act.at.x > 440.0:
				item.roll = false
				item.from = item.at
				item.sum = float(item.sum) + float(act.sum) / maxf(0.01, float(item.rate))
				item.n = int(item.n) + int(act.got)
			continue
		item.t = float(item.t) + delta * 2.6
		item.at = item.from.lerp(item.to, ease(float(item.t), 1.5)) - Vector2(0, sin(clampf(float(item.t), 0.0, 1.0) * PI) * 60.0)
		if float(item.t) >= 1.0:
			_land(item)


func _land(item: Dictionary, grow := true) -> void:
	for i in flying.size():
		if is_same(flying[i], item):
			flying.remove_at(i)
			break
	pay(item.to, float(item.sum) * float(item.rate) * crowd(int(item.n)), int(item.n) >= 8)
	play("kon", 1.2, 40)
	if grow:
		rulo.feed(item.counts, int(item.n))


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	_react_wait -= delta
	_giggle = maxf(0.0, _giggle - delta)
	_best_shown = maxf(0.0, _best_shown - delta)
	corner = move_toward(corner, _corner_to, delta * 0.7)
	_dark = move_toward(_dark, 1.0 if _is("kesinti") else 0.0, delta * 3.0)
	_step_thing(delta)
	_step_event(delta)
	_step_labels(delta)
	_step_creatures(delta)
	rulo.step(delta)
	for act in rulo.acts:
		if act.kind == "hayalet":
			_ghost(act)
	_step_flying(delta)
	for i in range(chips.size() - 1, -1, -1):
		var chip := chips[i]
		chip.left = float(chip.left) - delta
		chip.vel.y += 330.0 * delta
		chip.at += chip.vel * delta
		chip.rot = float(chip.rot) + float(chip.spin) * delta
		if float(chip.left) <= 0.0:
			chips.remove_at(i)
	if pad.digit > 0:
		rulo.use(pad.digit - 1, pad.aim)
	if pad.alt and not rulo.use_any(pad.aim) and not rulo.shelf.is_empty():
		_word(pad.aim, "rulo doluyor", RetroUI.TEXT_DIM, 9)
	if pad.fill:
		rulo.fuse()
	duvar.step(delta)
	if pad.tap and wad.is_empty() and peel.is_empty() and duvar.state in ["", "oda"]:
		_click()
	if not peel.is_empty():
		_step_peel(delta)
	elif not wad.is_empty() and duvar.hold.is_empty() and duvar.state != "soy":
		_step_wad(delta)


func _ghost(act: Dictionary) -> void:
	var at := int(float(act.age) / 0.05)
	if at < 0 or at >= act.path.size():
		return
	act.at = act.path[at]
	if float(act.tick) <= 0.0:
		act.tick = 0.09
		rip_around(act, act.at, act.big, 1)


func _click() -> void:
	for i in range(rulo.shelf.size()):
		if rulo.slot_area(i).has_point(pad.aim):
			# Raftaki ruloya tıklamak da salar, eşyanın ortasına.
			rulo.use(i, HOME + Vector2(randf_range(-60, 60), randf_range(-40, 40)))
			return
	if _hit_creature(pad.aim, 24.0):
		return
	if duvar.busy():
		_start_wad(0)
		return
	if wild() or has_up("el") and body().grow(14.0).has_point(pad.aim) and not labels.any(func(label: Dictionary) -> bool: return int(label.size) == 3 and not _covered(label)):
		_start_wad(0)
		if has_up("el") and _wads % 7 == 0 and not wild():
			_stuck = 3
		return
	_grab(pad.aim)


func _step_thing(delta: float) -> void:
	thing.t = float(thing.t) + delta
	thing.shine = maxf(0.0, float(thing.shine) - delta)
	thing.wobble = maxf(0.0, float(thing.wobble) - delta)
	match str(thing.state):
		"gelir":
			var was: float = thing.x
			thing.x = move_toward(was, 0.0, delta * maxf(120.0, absf(was) * 6.0))
			if float(thing.x) == 0.0:
				thing.state = "durur"
				play("kon", 0.8)
				jolt(1.5, 0.1)
		"durur":
			if labels.is_empty() and peel.is_empty() and not wild():
				_clean()
			elif labels.size() <= 2 and peel.is_empty() and wad.is_empty() and not wild() and int(thing.total) > 4 and labels.all(func(label: Dictionary) -> bool: return label.tag == "" and int(label.size) < 3):
				_shrug_off(delta)
		"gider":
			# Temiz eşya parlar, sonra yenisi onu yana iter: el boş beklemez.
			if float(thing.t) > GLEAM:
				gone = {"n": thing.n, "x": thing.x, "signed": thing.get("signed", false)}
				if has_up("iade") and not bool(thing.again):
					_word(HOME, "İADE", Color("ffb347"), 16)
					_bring(true)
				elif duvar.wants():
					thing.state = "duvar"
					_event = {}
					_also = ""
					_event_next = maxf(_event_next, 14.0)
					duvar.start()
				else:
					_bring()
		"duvar":
			if not duvar.busy():
				_bring()
	if not gone.is_empty():
		gone.x = float(gone.x) - delta * (260.0 + 5.0 * absf(float(gone.x)))
		if float(gone.x) < -460.0:
			gone = {}


## Son bir iki etiketi kimse aramaz: eşya silkinir, kendiliğinden düşerler.
func _shrug_off(delta: float) -> void:
	_shrug += delta
	thing.wobble = 0.1
	if _shrug < 0.45:
		return
	_shrug = 0.0
	_word(HOME - Vector2(0, 60), "SİLKELENDİ", RetroUI.ACCENT_GREEN, 13)
	play("zipla", 1.2)
	jolt(2.0, 0.15)
	for label: Dictionary in labels.duplicate():
		_drop(label)


## Eşya tertemiz: ödül, adı, varsa imza.
func _clean() -> void:
	thing.state = "gider"
	thing.t = 0.0
	thing.shine = 0.7
	_done += 1
	duvar.cleaned.erase(int(thing.n))
	duvar.cleaned.push_front(int(thing.n))
	job("temiz")
	var bonus := (3.0 + 0.35 * int(thing.total)) * (2.0 if bool(thing.again) else 1.0)
	if baki("kibir") and int(thing.torn) == 0:
		bonus *= 2.0
		_word(HOME - Vector2(0, 40), "KUSURSUZ", RetroUI.ACCENT_AMBER, 14)
	if not game.progress.imza.is_empty():
		thing.signed = true
		note("imzali", HOME)
	pay(HOME, bonus * _rate() * 1.4, true)
	note("e_" + ESYA[int(thing.n)], HOME)
	play("gol_son", 1.2)
	play("sandik", 1.3)
	jolt(3.0, 0.2)
	if not quiet:
		fx.burst(HOME, Color.WHITE, 40, 260.0)
		fx.ring(HOME, RetroUI.ACCENT_AMBER, 170.0, 0.6)


func _step_labels(delta: float) -> void:
	for i in range(labels.size() - 1, -1, -1):
		if i >= labels.size():
			continue
		var label := labels[i]
		label.pop = maxf(0.0, float(label.pop) - delta * 3.0)
		if label.has("no"):
			label.no = maxf(0.0, float(label.no) - delta)
		if float(label.left) > 0.0:
			label.left = float(label.left) - delta
		if float(label.walk) > 0.0:
			label.walk = float(label.walk) - delta
			_shift_label(label, label.vel * delta)
			var area := body().grow(26.0)
			if (label.at.x < area.position.x and label.vel.x < 0.0) or (label.at.x > area.end.x and label.vel.x > 0.0):
				label.vel.x *= -1.0
			if (label.at.y < area.position.y and label.vel.y < 0.0) or (label.at.y > area.end.y and label.vel.y > 0.0):
				label.vel.y *= -1.0
			_stale = true
		elif bool(label.air):
			_shift_label(label, Vector2(sin(clock * 1.3 + float(label.z)) * 16.0, cos(clock * 0.9 + float(label.z) * 2.0) * 12.0 - (10.0 if label.at.y > 80.0 else -10.0)) * delta)
	_rule_wait -= delta
	if _rule_wait <= 0.0:
		_rule_wait = 1.0
		_rule_beat()
	if has_up("gidik") and thing.state == "durur" and not labels.is_empty():
		_laugh -= delta
		if _laugh <= 0.0:
			_laugh = 7.0
			_giggle = 1.0
			play("me", 1.7)
			_word(HOME - Vector2(0, 100), "HİHİHİ", Color("ff8fd0"), 14)
			for n in 6 if combo("kosu") else 3:
				var label := any_label()
				if label.is_empty() or int(label.size) == 3:
					continue
				if combo("kosu"):
					_run(label)
				else:
					_drop(label)
			if not peel.is_empty():
				peel.of.loose = 1.0
				peel = {}
	if baki("uyku") and thing.state == "durur":
		_nap -= delta
		if _nap <= 0.0:
			_nap = 2.6
			var label := any_label()
			if not label.is_empty() and int(label.size) < 3:
				_word(label.at, "zzz", RetroUI.TEXT_DIM, 10)
				_drop(label)


func _rule_beat() -> void:
	if rule("buyume"):
		for label in labels:
			if float(label.grow) < 1.5 and not _held(label) and int(label.size) < 3:
				label.grow = float(label.grow) + 0.04
				var poly: PackedVector2Array = label.poly
				for i in poly.size():
					poly[i] = label.at + (poly[i] - label.at) * 1.03
				label.poly = poly
		_stale = true
	if rule("yercekimsiz") and labels.size() > 2:
		var label := any_label()
		if not label.is_empty() and int(label.size) < 2:
			label.air = true
			label.z = _z
	if rule("kavga") and labels.size() > 3:
		for i in range(labels.size() - 1, 0, -1):
			var top := labels[i]
			var low := labels[i - 1]
			if top.g != low.g and int(top.size) < 3 and int(low.size) < 3 and not _held(top) and not _held(low) and top.at.distance_to(low.at) < 70.0:
				top.worth = float(top.worth) + float(low.worth) * 1.25
				var poly: PackedVector2Array = top.poly
				for p in poly.size():
					poly[p] = top.at + (poly[p] - top.at) * 1.1
				top.poly = poly
				top.pop = 1.0
				_chip(low, top.at)
				_remove(low)
				play("dovus_ol", 1.4, 200, -6.0)
				break


# ---------------------------------------------------------------- kedi ve etiketçi

func _hit_creature(at: Vector2, reach_px: float) -> bool:
	for i in range(cats.size() - 1, -1, -1):
		if cats[i].at.distance_to(at) < reach_px + 8.0:
			var spot: Vector2 = cats[i].at
			cats.remove_at(i)
			job("kedi")
			note("kedi", spot)
			pay(spot, 9.0 * _rate() * 2.0, true)
			play("kedi_miyav")
			fx.burst(spot, Color("ffb347"), 20, 170.0)
			if _is("kedi") and not wild():
				_event_left = minf(_event_left, 0.8)
			return true
	for i in range(foes.size() - 1, -1, -1):
		if foes[i].at.distance_to(at) < reach_px + 6.0:
			var spot: Vector2 = foes[i].at
			foes.remove_at(i)
			pay(spot, 5.0 * _rate() * 2.0, true)
			play("carpi")
			_word(spot, "etiketlendi", RetroUI.TEXT_LIGHT, 10)
			fx.burst(spot, Color.WHITE, 16, 170.0)
			return true
	return false


func _step_creatures(delta: float) -> void:
	for i in range(cats.size() - 1, -1, -1):
		var cat := cats[i]
		cat.left = float(cat.left) - delta
		var away: Vector2 = cat.at - pad.aim
		if away.length() < 80.0:
			cat.vel = (cat.vel + away.normalized() * 260.0 * delta).limit_length(150.0)
		cat.at += cat.vel * delta
		var area := body().grow(10.0)
		if cat.at.x < area.position.x or cat.at.x > area.end.x:
			cat.vel.x = absf(cat.vel.x) * (1.0 if cat.at.x < HOME.x else -1.0)
		if cat.at.y < area.position.y or cat.at.y > area.end.y:
			cat.vel.y = absf(cat.vel.y) * (1.0 if cat.at.y < HOME.y else -1.0)
		if float(cat.left) <= 0.0:
			cats.remove_at(i)
	for i in range(foes.size() - 1, -1, -1):
		var foe := foes[i]
		foe.left = float(foe.left) - delta
		foe.wait = float(foe.wait) - delta
		foe.at += (foe.to - foe.at).limit_length(90.0 * delta)
		if float(foe.wait) <= 0.0 and foe.at.distance_to(foe.to) < 6.0:
			foe.wait = 0.9
			if labels.size() < MOST_LABELS and thing.state == "durur":
				var label := _stick(foe.at, randi() % 2)
				label.pop = 1.0
				play("pencere", 1.6, 80)
			foe.to = _spot(1)
		if float(foe.left) <= 0.0:
			foes.remove_at(i)
	if not wad.is_empty() and (not cats.is_empty() or not foes.is_empty()):
		_hit_creature(pad.aim, wad_reach())


# ---------------------------------------------------------------- olaylar

func _step_event(delta: float) -> void:
	if _event.is_empty():
		_event_next -= delta * event_pace()
		if _event_next <= 0.0 and _done >= 1 and thing.state == "durur" and peel.is_empty():
			var pool: Array = EVENTS.filter(func(item: Dictionary) -> bool: return item.id != _event_last and (item.id != "kampanya" or not rulo.shelf.is_empty()))
			var which := fresh(pool.map(func(item: Dictionary) -> String: return item.id))
			_start_event(pool.filter(func(item: Dictionary) -> bool: return item.id == which)[0])
		return
	_event_left -= delta
	_event_tick -= delta
	if _is("yagmur") and _event_tick <= 0.0 and thing.state == "durur":
		_event_tick = 0.22
		stray()
	if _event_left <= 0.0:
		_event = {}
		_also = ""
		_event_next = randf_range(26.0, 38.0) * rush()


func _start_event(what: Dictionary) -> void:
	_event = what
	_event_last = what.id
	_event_left = what.time
	_event_tick = 0.0
	shout(what.name, Color(str(what.tint)))
	play("cakis_uyari")
	match str(what.id):
		"basici":
			for n in 2 + mini(2, _done / 5):
				foes.append({"at": Vector2(-20.0 if n % 2 == 0 else 470.0, 90.0 + n * 50.0), "to": _spot(1), "wait": 0.6 * n, "left": 18.0})
		"dev":
			if not labels.any(func(label: Dictionary) -> bool: return int(label.size) == 3):
				_poster()
			play("yapis", 0.7)
		"kedi":
			cats.append({"at": _spot(1), "vel": Vector2.from_angle(randf() * TAU) * 110.0, "left": 14.0})
			play("kedi_miyav", 1.2)
		"kazan":
			for label in labels:
				if label.tag == "gumus":
					label.tag = ""
			for n in 3:
				var label := _stick(_spot(1), 1)
				label.tag = "gumus"
				label.loose = 1.0
				label.pop = 1.0
		"ruzgar":
			play("gol_dalis", 0.8)
		"kesinti":
			play("don")
		"kampanya":
			for label in labels:
				label.g = _check_glue(label.at)
			play("yuzde", 1.1)


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

const WILD_PAIRS: Array = [["yagmur", "songun"], ["kedi", "yagmur"], ["basici", "ruzgar"], ["kazan", "yagmur"], ["dev", "songun"], ["yagmur", "songun"]]


func wild_ready() -> bool:
	# Coşku başladıktan sonra saat durmaz: elde yumak hep vardır.
	# Eşya değişirken de başlayabilir: el o sırada boştur.
	return wild() or (wad.is_empty() and peel.is_empty() and not duvar.busy())


func wild_start() -> void:
	_corner_to = 0.12
	play("bant", 0.6)


func wild_beat(n: int) -> void:
	_also = ""
	for which: String in WILD_PAIRS[n % WILD_PAIRS.size()]:
		_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == which)[0])
	_also = WILD_PAIRS[n % WILD_PAIRS.size()][0]
	_corner_to = 0.14 + 0.13 * n if n < 5 else 1.0
	play("bant", 0.8 - 0.05 * n)
	jolt(2.0 + n, 0.3)


func wild_step(delta: float) -> void:
	_event_tick -= delta
	if labels.size() < 34 and _rule_wait > 0.0 and fmod(clock, 0.1) < delta:
		stray()


func wild_end() -> void:
	_corner_to = 0.0
	_also = ""
	_event = {}
	_event_next = 20.0
	foes.clear()
	if not wad.is_empty():
		_throw()
	# Masaüstü geri yapıştı: eşyanın üstünde makul sayıda etiket kalsın.
	while labels.size() > 14:
		labels.remove_at(0)
	_stale = true


func wild_skip() -> void:
	if not wad.is_empty():
		_throw()
	peel = {}
	duvar.skip()
	if thing.state != "durur":
		_bring()
		thing.x = 0.0
		thing.state = "durur"


func hands() -> PackedVector2Array:
	return PackedVector2Array([pad.aim])


# ---------------------------------------------------------------- robot

## Orta karar oyuncu: üstte duran bir etiketi köşesinden çeker, yumağı yakındakilere sürer, dolunca bırakır.
func bot(delta: float) -> void:
	_bot_wait -= delta
	if not rulo.plan().is_empty():
		pad.fill = true
	if duvar.busy():
		duvar.bot(delta)
		return
	if thing.state != "durur" and wad.is_empty():
		pad.fire = false
		return
	if randf() < delta * 0.9:
		var to := any_label()
		if not to.is_empty() and labels.size() > 6 and range(rulo.shelf.size()).any(func(i: int) -> bool: return rulo.ready(i)):
			pad.alt = true
	if _stuck > 0:
		pad.fire = false
		if _bot_wait <= 0.0:
			pad.tap = true
			_bot_wait = 0.15
		return
	if not peel.is_empty():
		var label: Dictionary = peel.of
		pad.fire = true
		_bot_aim(Vector2(peel.start) + (label.at - Vector2(peel.corner)) * 2.6, 190.0 + 60.0 * int(label.size), delta)
		return
	if not wad.is_empty():
		pad.fire = true
		if float(wad.stick) <= 0.0 and not wild() or labels.is_empty():
			if _bot_wait <= 0.0:
				pad.fire = false
				_bot_wait = 0.35
			return
		if _bot_goal.is_empty() or bool(_bot_goal.get("gone", false)) or _bot_wait <= 0.0:
			_bot_goal = _bot_pick(true)
			_bot_wait = 0.7
		if _bot_goal.is_empty():
			pad.fire = false
			return
		_bot_aim(_bot_goal.at, 300.0, delta)
		return
	pad.fire = false
	if _bot_wait > 0.0:
		return
	for spot: Dictionary in cats + foes:
		_bot_aim(spot.at, 330.0, delta)
		if pad.aim.distance_to(spot.at) < 20.0:
			pad.tap = true
			_bot_wait = 0.3
		return
	if _bot_goal.is_empty() or bool(_bot_goal.get("gone", false)) or _covered(_bot_goal):
		_bot_goal = _bot_pick(false)
	if _bot_goal.is_empty():
		return
	var poly: PackedVector2Array = _bot_goal.poly
	var spot := poly[0].lerp(_bot_goal.at, 0.12)
	_bot_aim(spot, 330.0, delta)
	if pad.aim.distance_to(spot) < 5.0:
		pad.tap = true
		pad.fire = true
		_bot_wait = 0.2


func _bot_aim(to: Vector2, speed: float, delta: float) -> void:
	pad.aim += (to - pad.aim).limit_length(speed * delta)


func _bot_pick(for_wad: bool) -> Dictionary:
	if _stale:
		_sort_out()
	var best := {}
	var least := INF
	for label in labels:
		if _covered(label) or (for_wad and not _can_lift(label)):
			continue
		var cost: float = label.at.distance_to(pad.aim)
		if for_wad:
			cost += cost_of(label) * 40.0
		else:
			cost -= 30.0 * int(label.size)
			if label.tag == "indirim" and float(label.left) > 0.0:
				cost -= 200.0
		if cost < least:
			least = cost
			best = label
	return best


## F2'nin hazır rafları.
func demo(what: String) -> void:
	wild_skip()
	rulo.acts.clear()
	var rows: Array = {
		"duvar": [["sakiz", 3, true], ["sumuk", 2], ["bal+cirt", 2]],
		"ilk": [["sakiz", 2], ["bal", 1], ["sumuk", 1], ["cirt", 2]],
		"evrim": [["sakiz", 3, true], ["bal", 3, true], ["sumuk", 3, true], ["cirt", 3, true]],
		"kay_a": [["sakiz+bal", 2], ["sakiz+sumuk", 2], ["sakiz+cirt", 2]],
		"kay_b": [["bal+sumuk", 2], ["bal+cirt", 2], ["sumuk+cirt", 2]],
		"son": [["deri", 2], ["delik", 2], ["tirnak", 2]],
	}[what]
	game.progress.boards["etiket:raf"] = 2
	rulo.shelf.clear()
	for row: Array in rows:
		rulo.shelf.append(Rulo.make(row[0], row[1], row.size() > 2))
		note(Rulo.entry_of(rulo.shelf[-1]), Vector2(560, 150))
	rulo.pack()
	if what == "duvar":
		for n in 5:
			if n not in duvar.cleaned:
				duvar.cleaned.append(n)
		thing.state = "duvar"
		_event = {}
		_event_next = 20.0
		duvar.start()
		return
	while labels.size() < 34:
		var size := randi() % 3
		_stick(_spot(size), size)


## W3_IZ=1 denemesinde: ne oluyor?
func trace() -> String:
	return duvar.state + " eşya %d  etiket %d  yumak %s  raf %s" % [_done, labels.size(), "-" if wad.is_empty() else str(wad.n), " ".join(PackedStringArray(rulo.shelf.map(func(roll: Dictionary) -> String: return "%s%s%d" % [roll.kind, "!" if roll.evo else "", roll.lv])))]


func _draw() -> void:
	art.draw()


func _small(at: Vector2, words: String, tint: Color, size := 8) -> void:
	at.x -= THIN.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5
	draw_string(THIN, at.round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)
