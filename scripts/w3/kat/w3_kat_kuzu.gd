extends W3Kat
## Kat 5: KUZULARIN İNTİKAMI. Üstten görünen gece çayırı; silahlar kendiliğinden vurur, kırıntı toplanır, üç karttan biri seçilir.
## Akış: gece (_step_night) -> seviye atlanınca _deal() kart açar, oyun durur -> DEV KOÇ devrilince ya da ölünce mola (_end_night) -> yeni gece.
## Araya HIRSIZ KOYUN girer (w3_kuzu_hirsiz.gd): silah çalar, tepkimeyle yakalanınca silah kudurmuş döner.
## Silahların altındaki sistem (HUY, TEPKİME, ÇİFT, KAYNAŞMA) w3_kuzu_huy.gd'dedir; tarif oradan değişir.
## Dünya sınırsızdır, kamera şövalyeyi izler; süs ve çimen karo numarasından türetilir. Yeni silah = ARMS satırı + _step_arms içinde bir dal.

const Huy := preload("res://scripts/w3/kat/w3_kuzu_huy.gd")
const Hirsiz := preload("res://scripts/w3/kat/w3_kuzu_hirsiz.gd")
const NAME := "KUZULARIN İNTİKAMI"
const ICON := ["koyun", 0, 0.6, 6]
const HOW: Array[String] = [
	"Kestiğin bütün koyunlar geri geldi. Sabaha kadar dayan.",
	"[WASD] yürü. Silahlar kendi vurur, fare yön verir.",
	"Kırıntı topla, kart seç [1-2-3]. Silahların huyu uyanır, evrimleşir, kaynaşır.",
	"[SHIFT] atılma. Gecenin sonunda DEV KOÇ gelir.",
]
const COUNT := "Yatıştırılan koyun"
const JOBS: Array[Dictionary] = [
	{"id": "sabah", "text": "Sabahı gör", "need": 3},
	{"id": "evrim", "text": "Evrimleştir ya da kaynaştır", "need": 2},
	{"id": "sandik", "text": "Otlak sandığı aç", "need": 8},
	{"id": "seri", "text": "400 koyunluk seri yap", "need": 400, "most": true},
	{"id": "altin", "text": "Altın koyun yakala", "need": 5},
	{"id": "seviye", "text": "Bir gecede 15. seviyeye çık", "need": 15, "most": true},
	{"id": "tus", "text": "Yerdeki DEL tuşuna bas", "need": 1},
]
const WILD := {"name": "SÜRÜ KUDURDU", "text": "Canın gitmez, silahların iki kat hızlı."}
const PEEK := {"sheet": "koyun", "frame": 0, "frames": 6, "line": "BENİ HATIRLADIN MI? Biz altı yüz kişiyiz. Bekliyoruz."}
const BOARD: Array[Dictionary] = [
	{"id": "guc", "name": "BİLENMİŞ ÖFKE", "text": "Bütün silahların her gece daha çok acıtır.", "cost": 3.5, "grow": 1.5, "most": 10, "value": 0.18, "unit": "x", "sheet": "disket_bicak", "frame": 0},
	{"id": "yama", "name": "YAMA DİKİŞİ", "text": "Yatıştırdığın koyun daha çok yama bırakır.", "cost": 6.0, "grow": 1.55, "most": 10, "value": 0.2, "unit": "x", "sheet": "yama", "frame": 0},
	{"id": "hiz", "name": "ÇABUK KURGU", "text": "Silahların daha sık çalışır.", "cost": 7.0, "grow": 1.55, "most": 8, "value": 0.05, "unit": "-%", "sheet": "hizlandirici", "frame": 0},
	{"id": "can", "name": "KALIN KILIF", "text": "Canın artar. Koyun dişi kılıfı zor geçer.", "cost": 10.0, "grow": 1.55, "most": 8, "value": 0.25, "unit": "x", "sheet": "disket", "frame": 0},
	{"id": "cekim", "name": "KIRINTI MIKNATISI", "text": "Kırıntılar sana daha uzaktan gelir.", "cost": 12.0, "grow": 1.6, "most": 6, "value": 0.3, "unit": "x", "sheet": "miknatis", "frame": 0},
	{"id": "bilgi", "name": "ÇABUK KAVRAYIŞ", "text": "Kırıntı daha çok öğretir, daha çok kart seçersin.", "cost": 14.0, "grow": 1.6, "most": 8, "value": 0.12, "unit": "x", "sheet": "dosya", "frame": 1},
	{"id": "ayak", "name": "KOŞU TABANI", "text": "Daha hızlı kaçarsın. Taktik geri çekilme.", "cost": 12.0, "grow": 1.6, "most": 6, "value": 0.06, "unit": "x", "sheet": "paket", "frame": 1},
	{"id": "hazir", "name": "HAZIRLIKLI GELEN", "text": "Her geceye bu kadar kart seçerek başlarsın.", "cost": 25.0, "grow": 1.75, "most": 5, "value": 1.0, "unit": "+", "sheet": "dosya", "frame": 4},
	{"id": "hayalet", "name": "VİCDAN AZABI", "text": "Her sekizinci koyun hayalet olur, senin için savaşır.", "bad": "Dibinden ayrılmaz, seni yavaşlatır.", "kind": "u", "need": 200.0, "cost": 30.0, "grow": 1.5, "most": 1, "value": 1.0, "unit": "+", "sheet": "koyun", "frame": 6},
	{"id": "kostum", "name": "KOYUN KOSTÜMÜ", "text": "Sağ tık: dört saniye koyunsun, kimse dokunmaz. Çıkarken patlarsın.", "bad": "Kostümdeyken silahların susar.", "kind": "u", "need": 420.0, "cost": 75.0, "grow": 1.5, "most": 1, "value": 1.0, "unit": "+", "sheet": "koyun", "frame": 0},
	{"id": "suru", "name": "SÜRÜ LİDERİ", "text": "Her 20 koyunda biri taraf değiştirir, arkana dizilir.", "bad": "Kuyruk uzadıkça merak edip gelen de artar.", "kind": "u", "need": 700.0, "cost": 140.0, "grow": 1.5, "most": 1, "value": 1.0, "unit": "+", "sheet": "koyun_pembe", "frame": 0},
	{"id": "ay", "name": "YÜN AY", "text": "Arada ay yerine dev bir yumak düşer, önüne geleni ezer.", "bad": "Önüne sen gelirsen seni de.", "kind": "u", "need": 1000.0, "cost": 240.0, "grow": 1.5, "most": 1, "value": 1.0, "unit": "+", "sheet": "tohum", "frame": 0},
	{"id": "kel", "name": "TERS KIRKIM", "text": "Bazı koyunlar kel kalıp kaçar. Dokunursan bir daha öder.", "bad": "Beş kel yan yana gelirse KIZGIN KEL olur.", "kind": "u", "need": 1400.0, "cost": 380.0, "grow": 1.5, "most": 1, "value": 1.0, "unit": "+", "sheet": "saksi", "frame": 0},
	{"id": "pazarlik", "name": "KOÇLA PAZARLIK", "text": "Seviye atlayınca bazen dördüncü bir kart gelir. Çok güçlüdür.", "bad": "O kartın bedeli bütün gece sürer.", "kind": "u", "need": 2000.0, "cost": 560.0, "grow": 1.5, "most": 1, "value": 1.0, "unit": "+", "sheet": "sihirbaz_el", "frame": 0},
]
const DEX: Array[Dictionary] = [
	{"id": "koyun", "name": "KISAYOL KOYUN", "text": "Seni hatırlıyor. Hem de iyi hatırlıyor.", "rare": 0, "sheet": "koyun", "frame": 0},
	{"id": "pembe", "name": "GERGİN PEMBE", "text": "Dokunma, patlar. Dokunmasan da patlar.", "rare": 1, "sheet": "koyun_pembe", "frame": 0},
	{"id": "altin", "name": "ALTIN KOYUN", "text": "İntikama değil, izlemeye gelmiş.", "rare": 3, "sheet": "koyun_altin", "frame": 0},
	{"id": "inek", "name": "KİRALIK İNEK", "text": "Koyunlar parasını peşin vermiş.", "rare": 2, "sheet": "inek", "frame": 0},
	{"id": "kara", "name": "KARA KOYUN", "text": "Ailesiyle konuşmuyor. Sana yün atıyor.", "rare": 2, "sheet": "koyun", "frame": 2},
	{"id": "kopya", "name": "KOPYA KOYUN", "text": "Birini yatıştır, ikisi kalksın.", "rare": 1, "sheet": "koyun", "frame": 3},
	{"id": "koc", "name": "DEV KOÇ", "text": "Boynuzları iki ayrı saat diliminde.", "rare": 3, "sheet": "koyun", "frame": 1},
	{"id": "hirsiz", "name": "HIRSIZ KOYUN", "text": "Silahını kapar, sırtına takar. Tepkimeyle söktür.", "rare": 3, "sheet": "koyun", "frame": 2},
	{"id": "kelkoyun", "name": "KEL KOYUN", "text": "Üşüyor. Utanıyor. Koşuyor.", "rare": 2, "sheet": "koyun", "frame": 5},
	{"id": "kizgin", "name": "KIZGIN KEL", "text": "Beş utanç birleşti, tek öfke oldu.", "rare": 4, "sheet": "koyun_pembe", "frame": 6},
	{"id": "hayalet", "name": "HAYALET KOYUN", "text": "Seni affetmedi ama iş arıyormuş.", "rare": 2, "sheet": "koyun", "frame": 6},
	{"id": "tren", "name": "KOYUN TRENİ", "text": "Zamanında kalktı. Şüphe çekici.", "rare": 2, "sheet": "koyun", "frame": 4},
	{"id": "sabah", "name": "İLK SABAH", "text": "Güneş doğdu. Koyunlar mesai bitti deyip gitti.", "rare": 1, "sheet": "buldok_k", "frame": 0},
	{"id": "sandik", "name": "OTLAK SANDIĞI", "text": "İçinden kart çıktı. Koyun kokuyor.", "rare": 1, "sheet": "paket", "frame": 0},
	{"id": "tus", "name": "DEL TUŞU", "text": "Klavyeden düşmüş. Hâlâ çalışıyor. Hem de nasıl.", "rare": 3, "sheet": "carpi", "frame": 0},
	{"id": "evrim_bicak", "name": "BIÇAK YAĞMURU", "text": "Hava raporu: keskin.", "rare": 3, "sheet": "disket_bicak", "frame": 2},
	{"id": "evrim_makas", "name": "MAKAS KASIRGASI", "text": "Berberler odası soruşturma açtı.", "rare": 3, "sheet": "carpi", "frame": 0},
	{"id": "evrim_kirkma", "name": "BİÇERDÖVER", "text": "Ehliyeti traktör için bile yetmiyor.", "rare": 4, "sheet": "hizlandirici", "frame": 6},
	{"id": "evrim_kopek", "name": "ÜÇ BAŞLI YAVRU", "text": "Üç baş, bir kemik. Sürekli toplantı.", "rare": 4, "sheet": "yavru", "frame": 0},
	{"id": "evrim_yun", "name": "YÜN KARA DELİK", "text": "İçinden kazak çıkıyor, koyun çıkmıyor.", "rare": 4, "sheet": "tohum", "frame": 1},
	{"id": "evrim_menu", "name": "TÜMÜNÜ SEÇ, SİL", "text": "Emin misin diye sormadı.", "rare": 5, "sheet": "dosya", "frame": 4},
	{"id": "evrim_pencere", "name": "OTUZ YEDİ PENCERE", "text": "Hepsi birden tebrik ediyor.", "rare": 3, "sheet": "tebrik", "frame": 2},
	{"id": "evrim_mayin", "name": "ZİNCİRLEME HATA", "text": "Hata, hata verirken hata verdi.", "rare": 4, "sheet": "hata", "frame": 0},
	{"id": "tepki_ates+buz", "name": "SAUNA", "text": "Ateş buza değdi. Yakındaki koyunlar havaya uçar.", "rare": 1, "sheet": "leke", "frame": 0},
	{"id": "tepki_ates+cereyan", "name": "KISA DEVRE", "text": "Ateş cereyana değdi. Koyun olduğu yerde patlar.", "rare": 1, "sheet": "hata", "frame": 0},
	{"id": "tepki_ates+virus", "name": "YANGIN ALARMI", "text": "Ateş virüse değdi. Çevredeki herkes tutuşur.", "rare": 1, "sheet": "boya_damla", "frame": 0},
	{"id": "tepki_buz+cereyan", "name": "ÇATLAK CAM", "text": "Cereyan buza değdi. Koyun kırılır, sekiz yana buz saçar.", "rare": 2, "sheet": "maden_dis", "frame": 2},
	{"id": "tepki_buz+virus", "name": "DONMUŞ EKRAN", "text": "Virüs buza değdi. Çevredeki sürü donar kalır.", "rare": 2, "sheet": "tebrik", "frame": 3},
	{"id": "tepki_cereyan+virus", "name": "TARAF DEĞİŞTİRDİ", "text": "Virüs cereyana değdi. Koyun artık seninle, sekiz saniyeliğine.", "rare": 2, "sheet": "koyun_pembe", "frame": 0},
	{"id": "cift_ates", "name": "KİBRİT KUTUSU", "text": "İki ATEŞ silahı: yanan koyun ölünce altı koyunu birden tutuşturur.", "rare": 2, "sheet": "yaldiz", "frame": 0},
	{"id": "cift_buz", "name": "BUZDOLABI", "text": "İki BUZ silahı: buzlu koyun ölünce çevresini dondurur.", "rare": 2, "sheet": "maden_esya", "frame": 3},
	{"id": "cift_cereyan", "name": "ÜÇLÜ PRİZ", "text": "İki CEREYAN silahı: kıvılcım bir yerine dört koyuna atlar.", "rare": 2, "sheet": "maden_esya", "frame": 2},
	{"id": "cift_virus", "name": "KIRINTI KORSANI", "text": "İki VİRÜS silahı: virüslü koyun fazladan kırıntı döker.", "rare": 2, "sheet": "gol_sey", "frame": 0},
	{"id": "kay_ates+buz", "name": "YANGIN TÜPÜ", "text": "Kalabalığın altından buhar fışkırır. Koyunlar uçar, yere çakılır.", "rare": 3, "sheet": "maden_esya", "frame": 8},
	{"id": "kay_ates+cereyan", "name": "KAÇAK ELEKTRİK", "text": "Şimşek koyundan koyuna atlar, sonuncusu patlar.", "rare": 3, "sheet": "gol_dekor", "frame": 5},
	{"id": "kay_ates+virus", "name": "KIZGIN YUMAK", "text": "Alevli yumak ekranda seker. Koyun yuttukça büyür.", "rare": 3, "sheet": "maden_esya", "frame": 24},
	{"id": "kay_buz+cereyan", "name": "BUZ AVİZESİ", "text": "Çevrende buz sivrilir. Dolunca dört yana fırlar.", "rare": 3, "sheet": "maden_dis", "frame": 6},
	{"id": "kay_buz+virus", "name": "MAVİ EKRAN", "text": "Mavi ekran çayırı baştan başa süpürür. Değdiği donar.", "rare": 3, "sheet": "gol_dekor", "frame": 1},
	{"id": "kay_cereyan+virus", "name": "UZAKTAN KUMANDA", "text": "Baktığın yerdeki koyunlar tarafına geçer, süresi dolunca patlar.", "rare": 3, "sheet": "gol_sey", "frame": 2},
	{"id": "son_dort", "name": "KIYAMET YUMAĞI", "text": "İpin ucunda ev kadar yumak. Dört huyu birden taşır, önüne geleni ezer.", "rare": 5, "sheet": "maden_esya", "frame": 15},
	{"id": "son_isik", "name": "GÜNEŞ KOYUNU", "text": "Tepende altın bir koyun parlar. Işınları çayırı tarar.", "rare": 5, "sheet": "koyun_altin", "frame": 0},
	{"id": "son_zaman", "name": "ZAMAN AŞIMI", "text": "Beş saniyede bir herkes donar, sonra hepsi birden kırılır.", "rare": 5, "sheet": "gol_dekor", "frame": 0},
]
const RULES: Dictionary = {
	"yuvarla": {"name": "YUMAK YUMAĞI", "text": "Yatışan koyun yumak olur, yuvarlanır, önüne geleni ezer."},
	"buyume": {"name": "BESİ GECESİ", "text": "Bekleyen koyun şişer. Hem canı hem yaması artar."},
	"tekrar": {"name": "İKİNCİ İNTİKAM", "text": "Yatışan koyun hayalet olup bir daha gelir, bir daha öder."},
	"bulasma": {"name": "MAVİ KIRÇIL", "text": "Yatışan koyun yanındakileri mavi ekrana boyar, onlar da erir."},
	"kavga": {"name": "SÜRÜ İÇİ MESELE", "text": "Dip dibe koyunlar kapışır. Galip şişer, ikisinin yamasını taşır."},
	"miknatis": {"name": "HER KIRINTI SENİN", "text": "Çayırdaki kırıntılar ve altın koyunlar sana sürüklenir."},
	"yercekimsiz": {"name": "HAVADA KOYUN", "text": "Vurulan koyun havalanır, süzülür. Yere inince canı yanar."},
}
const COMBOS: Array[Dictionary] = [
	{"id": "ritim", "a": "guc", "b": "hiz", "name": "KESKİN RİTİM", "text": "Her 25 vuruşta bir dört yana bıçak saçılır."},
	{"id": "yatirim", "a": "yama", "b": "cekim", "name": "KIRINTI YATIRIMI", "text": "Topladığın her 25 kırıntı yama öder."},
	{"id": "koro", "a": "hayalet", "b": "suru", "name": "KORO", "text": "Hayaletler ve sürün şarkı söyler, iki kat sert toslar."},
	{"id": "ajan", "a": "kostum", "b": "suru", "name": "GİZLİ GÖREV", "text": "Kostümü çıkarınca yakındaki dört koyun tarafına geçer."},
	{"id": "yorgan", "a": "ay", "b": "can", "name": "YUMAK YORGAN", "text": "Yün ay sana çarpmaz, üstünden geçerken canını doldurur."},
	{"id": "peruk", "a": "kel", "b": "yama", "name": "PERUK TİCARETİ", "text": "Kel koyun iki kat öder, yanında kırıntı da döker."},
	{"id": "pesin", "a": "pazarlik", "b": "hazir", "name": "PEŞİN PAZARLIK", "text": "Gecenin ilk pazarlık kartı bedelsizdir."},
	{"id": "tufek", "a": "guc", "b": "poligon:silah", "name": "TÜFEKLİ ÇOBAN", "text": "İki saniyede bir en iri koyuna zımba atarsın."},
]
const BAKI: Dictionary = {
	"istif": {"need": "cekim", "name": "YÜN YORGAN", "text": "Her 30 kırıntı bir kat yün olur, bir darbeyi yutar. En çok beş kat."},
	"hinc": {"need": "guc", "name": "KAN DAVASI", "text": "Darbe yiyince dört saniye öfkelenirsin: iki kat hasar, çevrendekiler savrulur."},
	"uyku": {"need": "hiz", "name": "KOYUN SAYMAK", "text": "Durursan yakındaki koyunlar uyuklar, uyuyan iki kat acı çeker."},
	"kibir": {"need": "yama", "name": "SAHNE IŞIĞI", "text": "Darbe yemeden 30 koyun: üstünde spot yanar, darbe yiyene dek iki kat yama."},
	"obur": {"need": "can", "name": "KUZU ÇEVİRME", "text": "Her 12 koyun bir lokma: canın dolar, irileşirsin, silahların genişler."},
}

## KATALOG'un TARİFLER sekmesi.
const RECIPES := Huy.RECIPES
## F2'den tek tuşla kurulan hazır eller (demo).
const DEMOS: Array[Dictionary] = [
	{"id": "ates+buz", "name": "YANGIN TÜPÜ"}, {"id": "ates+cereyan", "name": "KAÇAK ELEKTRİK"}, {"id": "ates+virus", "name": "KIZGIN YUMAK"},
	{"id": "buz+cereyan", "name": "BUZ AVİZESİ"}, {"id": "buz+virus", "name": "MAVİ EKRAN"}, {"id": "cereyan+virus", "name": "UZAKTAN KUMANDA"},
	{"id": "hirsiz", "name": "HIRSIZ KOYUN"},
	{"id": "son_dort", "name": "KIYAMET YUMAĞI"}, {"id": "son_isik", "name": "GÜNEŞ KOYUNU"}, {"id": "son_zaman", "name": "ZAMAN AŞIMI"},
]

## Bütün ödemelerin ortak katsayısı (denge buradan).
const PAY := 0.16
const MIDDLE := Vector2(320, 192)
const NIGHT_LONG := 78.0
const REST := 4.2
const MOST_SHEEP := 160
const MOST_CRUMBS := 110
const TILE := 56.0
const CELL := 34.0
const ARM_MOST := 4
## Gecede kaç kez kartlar yenilenebilir.
const ROLLS := 2
const ROLL_AREA := Rect2(520, 287, 104, 24)
const SLOTS := 5
const EVENT_TIME := 11.0
const COSTUME := 4.0
const COSTUME_WAIT := 16.0

const KINDS: Dictionary = {
	"koyun": {"sheet": "koyun", "hp": 2.0, "speed": 33.0, "size": 0.62, "value": 1.0, "bite": 6.0, "xp": 1, "from": 0.0, "odds": 10.0},
	"kopya": {"sheet": "koyun", "hp": 3.0, "speed": 29.0, "size": 0.74, "value": 1.4, "bite": 6.0, "xp": 1, "from": 20.0, "odds": 3.0},
	"pembe": {"sheet": "koyun_pembe", "hp": 2.6, "speed": 44.0, "size": 0.62, "value": 1.6, "bite": 11.0, "xp": 2, "from": 14.0, "odds": 3.5},
	"kara": {"sheet": "koyun", "hp": 4.0, "speed": 30.0, "size": 0.66, "value": 2.2, "bite": 6.0, "xp": 2, "from": 34.0, "odds": 2.0},
	"altin": {"sheet": "koyun_altin", "hp": 5.0, "speed": 86.0, "size": 0.62, "value": 11.0, "bite": 0.0, "xp": 5, "from": 10.0, "odds": 0.35},
	"inek": {"sheet": "inek", "hp": 20.0, "speed": 22.0, "size": 0.85, "value": 7.0, "bite": 14.0, "xp": 6, "from": 30.0, "odds": 1.0},
	"bekci": {"sheet": "beta_paket", "hp": 26.0, "speed": 27.0, "size": 0.95, "value": 6.0, "bite": 10.0, "xp": 4, "from": 9999.0, "odds": 0.0},
	"kel": {"sheet": "koyun", "hp": 1.0, "speed": 96.0, "size": 0.55, "value": 1.6, "bite": 0.0, "xp": 0, "from": 9999.0, "odds": 0.0},
	"kizgin": {"sheet": "koyun_pembe", "hp": 34.0, "speed": 58.0, "size": 1.2, "value": 22.0, "bite": 16.0, "xp": 12, "from": 9999.0, "odds": 0.0},
	"hirsiz": {"sheet": "koyun", "hp": 60.0, "speed": 88.0, "size": 1.3, "value": 16.0, "bite": 0.0, "xp": 6, "from": 9999.0, "odds": 0.0},
	"koc": {"sheet": "koyun", "hp": 130.0, "speed": 40.0, "size": 2.3, "value": 34.0, "bite": 20.0, "xp": 25, "from": 9999.0, "odds": 0.0},
}
## Kartla gelen silahlar. mate: evrim için gereken güç.
const ARMS: Dictionary = {
	"bicak": {"name": "FIRLATMA BIÇAĞI", "text": "Baktığın yöne bıçak atar. Seviye başına bıçak artar.", "sheet": "disket_bicak", "frame": 0, "size": 0.9, "mate": "bot", "evo": "BIÇAK YAĞMURU", "evo_text": "Bıçaklar artık her yöne gider."},
	"makas": {"name": "DÖNER MAKAS", "text": "Çevrende dönen makaslar. Kırkım başladı.", "sheet": "carpi", "frame": 0, "size": 1.3, "mate": "tetik", "evo": "MAKAS KASIRGASI", "evo_text": "Çift halka, iki kat hız."},
	"kirkma": {"name": "KIRKMA MAKİNESİ", "text": "Düz gider, biçer, geri döner. Vızıltısı bedava.", "sheet": "hizlandirici", "frame": 6, "size": 0.7, "mate": "guc", "evo": "BİÇERDÖVER", "evo_text": "Dev makine, ekranı baştan başa biçer."},
	"kopek": {"name": "ÇOBAN KÖPEĞİ", "text": "Bir yavru koyun kovalar, havlayınca sürü dağılır.", "sheet": "yavru", "frame": 0, "size": 0.9, "mate": "kalp", "evo": "ÜÇ BAŞLI YAVRU", "evo_text": "İri, üç başlı, hepsi aç."},
	"yun": {"name": "YÜN FIRTINASI", "text": "Çevrende yün döner. Yaklaşan yavaşlar, yıpranır.", "sheet": "tohum", "frame": 0, "size": 1.8, "mate": "cekim", "evo": "YÜN KARA DELİK", "evo_text": "Fırtına koyunları içine çeker."},
	"menu": {"name": "SAĞ TIK MENÜSÜ", "text": "Kalabalığın üstünde menü açılır. Seçenek belli: Sil.", "sheet": "dosya", "frame": 4, "size": 0.8, "mate": "sans", "evo": "TÜMÜNÜ SEÇ, SİL", "evo_text": "Menü ekranın yarısını seçer."},
	"pencere": {"name": "TEBRİK PENCERESİ", "text": "Koyunların kafasına tebrik düşer. Ağır bir tebrik.", "sheet": "tebrik", "frame": 0, "size": 0.55, "mate": "zirh", "evo": "OTUZ YEDİ PENCERE", "evo_text": "Pencereler art arda yağar."},
	"mayin": {"name": "HATA MAYINI", "text": "Yürürken arkana hata bırakırsın. Basan görür.", "sheet": "hata", "frame": 0, "size": 1.8, "mate": "kitap", "evo": "ZİNCİRLEME HATA", "evo_text": "Patlayan hata dört yeni hata saçar."},
}
const PERKS: Dictionary = {
	"bot": {"name": "ÇAMURLU ÇİZME", "text": "%10 hızlı yürürsün.", "sheet": "paket", "frame": 1, "size": 0.8},
	"tetik": {"name": "FAZLA KAHVE", "text": "Silahlar %9 daha sık çalışır.", "sheet": "cerez", "frame": 0, "size": 1.8},
	"guc": {"name": "KABA KUVVET", "text": "Hasar %18 artar.", "sheet": "disket_el", "frame": 0, "size": 1.5},
	"kalp": {"name": "YAMALI KALP", "text": "En çok can %20 artar, yarısı hemen dolar.", "sheet": "yama", "frame": 0, "size": 1.8},
	"cekim": {"name": "CEP MIKNATISI", "text": "Kırıntı menzili %35 artar.", "sheet": "miknatis", "frame": 0, "size": 0.7},
	"sans": {"name": "ŞANSLI TOYNAK", "text": "Altın koyun daha sık gelir, yama %8 artar.", "sheet": "koyun_altin", "frame": 0, "size": 0.7},
	"zirh": {"name": "KARTON ZIRH", "text": "Aldığın hasar %14 azalır.", "sheet": "antivirus", "frame": 0, "size": 0.7},
	"kitap": {"name": "KOYUN ANSİKLOPEDİSİ", "text": "Kırıntı %15 daha çok öğretir.", "sheet": "dosya", "frame": 1, "size": 0.8},
}
## Seviye atlayınca pazarlık kartının gelme şansı. Bonus ve başlangıç kartlarında hiç gelmez.
const DEAL_ODDS := 0.22
const DEALS: Array[Dictionary] = [
	{"id": "ikikat", "name": "KOÇUN ELİ", "text": "Hasarın iki katına çıkar.", "bad": "Canın yarıya iner."},
	{"id": "servet", "name": "YAMALI SENET", "text": "Bu gece bütün yama iki kat.", "bad": "%25 yavaş yürürsün."},
	{"id": "kartlar", "name": "ÇİFTE DESTE", "text": "Hemen iki kart daha seç.", "bad": "Dört inek yola çıktı."},
	{"id": "sel", "name": "SÜRÜ DAVETİ", "text": "Silahların %30 daha sık çalışır.", "bad": "Koyun iki kat hızlı gelir."},
]
const EVENTS: Array[Dictionary] = [
	{"id": "tren", "name": "KOYUN TRENİ", "text": "Raydan çekil. Ray her yerde."},
	{"id": "yagmur", "name": "YÜN YAĞMURU", "text": "Gölgeden çık. Koyun çıkmasın."},
	{"id": "altin", "name": "ALTIN SÜRÜ", "text": "Zenginler kaçıyor, kovala."},
	{"id": "sayim", "name": "SAYIM VAR", "text": "Koyunlar kıpırdamadan sayılıyor. İki kat öder."},
	{"id": "sis", "name": "SİS BASTI", "text": "Göz gözü görmez. Kırıntı iki kat."},
	{"id": "miting", "name": "İNEK MİTİNGİ", "text": "Otlak hakkımız diyorlar. Haklılar."},
	{"id": "cember", "name": "HALAY ÇEMBERİ", "text": "Çember daralıyor. Bir yerinden yar."},
	{"id": "paratoner", "name": "HUY PARATONERİ", "text": "Direk koyunlara huy yükler. Silahınla vur, tepkime patlasın."},
]
const EVENT_GAP := 20.0
const ROD_FAR := 110.0
const CRIES: Array[String] = ["BENİ HATIRLADIN MI?", "O KISAYOL BENDİM!", "YÜNÜMÜ GERİ VER!", "ANNEM DE BURADA!", "SIRA SENDE!"]

const C_GRASS_A := Color("28504a")
const C_GRASS_B := Color("2e5b4e")
const C_TUFT := Color("3c6b51")
const C_TUFT_LIT := Color("5b9466")
const C_PATH := Color("3a4648")
const C_NIGHT := Color("0c0a24")
const C_WOOL := Color("f1ecf6")
const C_WOOL_SHADE := Color("b7aecb")
const C_STEEL := Color("c9d2e2")
const C_HORN := Color("d8b27a")
const C_GHOST := Color(0.62, 0.95, 1.0, 0.62)
const C_SICK := Color("5a7dff")
const C_BLACK_SHEEP := Color(0.36, 0.32, 0.46)
const C_CRUMB: Array[Color] = [Color("7fe8ff"), Color("8ed454"), Color("f7c331")]
const C_YARN := Color("e86f9a")

class Sheep:
	var kind := "koyun"
	var sheet := "koyun"
	var at := Vector2.ZERO
	var push := Vector2.ZERO
	var hp := 1.0
	var full := 1.0
	var speed := 30.0
	var size := 0.6
	var value := 1.0
	var bite := 6.0
	var age := 0.0
	var flash := 0.0
	var bite_wait := 0.0
	## Sürekli kesen silahların ardışık vuruş arası.
	var cut := 0.0
	var slow := 0.0
	var sleep := false
	var sick := 0.0
	var lift := 0.0
	var climb := 0.0
	var fight := 0.0
	var rival: Sheep = null
	var ghost := false
	var gone := false
	var grown := 1.0
	## Taşıdığı huy (w3_kuzu_huy.gd). born: sürüye huylu geldi, kendisi yanmaz.
	var mark := ""
	var mark_left := 0.0
	var born := false
	var react_rest := 0.0
	var zap := 0.0
	var frozen := 0.0
	var wait := 0.0
	var state := 0
	var way := Vector2.ZERO
	var train := false

var herd: Array[Sheep] = []
var _grid: Dictionary[Vector2i, Array] = {}
## {at, vel, dmg, pierce, kind, life, spin, back, hit}
var darts: Array[Dictionary] = []
## {at, xp, vel, drawn}
var crumbs: Array[Dictionary] = []
## Yuvarlanan yumaklar: {at, vel, r, life, spin, big, seen, sheet}
var balls: Array[Dictionary] = []
var gang_wait := 0.0
var mines: Array[Dictionary] = []
## Gökten düşenler: {at, t, time, r, dmg, kind}
var drops: Array[Dictionary] = []
var menus: Array[Dictionary] = []
var dogs: Array[Dictionary] = []
## Hayalet müttefikler: {at, left, wait}
var souls: Array[Dictionary] = []
## Arkamızdaki sadık sürü: {at, wait}
var loyal: Array[Dictionary] = []
var wool_shots: Array[Dictionary] = []
var again: Array[Dictionary] = []
var talks: Array[Dictionary] = []
## Yerdeki eşyalar: {at, kind, age}; kind: sandik, corba, miknatis, tus.
var gifts: Array[Dictionary] = []
var guard_wait := 26.0
var wipe := 0.0

var me := Vector2.ZERO
var cam := Vector2.ZERO
var facing := 1.0
var hp := 60.0
var safe := 0.0
var dash_left := 0.0
var dash_wait := 0.0
var dash_way := Vector2.RIGHT
var still := 0.0
var trail: Array[Vector2] = []

var night := 1
var time := 0.0
var rest := 0.0
var won := false
var night_pay := 0.0
var night_kills := 0
var boss: Sheep = null
var boss_came := false
var xp := 0.0
var level := 1
var arms: Dictionary[String, int] = {}
var evolved: Array[String] = []
var perks: Dictionary[String, int] = {}
var timers: Dictionary[String, float] = {}
var deals: Array[String] = []
var picks := 0
## Atlanan seviyelerin henüz atılmamış pazarlık zarları ve bu elin pazarlık kartı (yoksa boş).
var chances := 0
var bargain := {}
var rolls := ROLLS
var huy := Huy.new()
var hirsiz := Hirsiz.new()
var hand: Array[Dictionary] = []
var hand_age := 0.0

var spawn_wait := 0.0
var event := -1
var event_last := -1
## Huy paratoneri: {at, huy}; olay yokken boş.
var rod := {}
var event_left := 0.0
var event_wait := 18.0
var event_tick := 0.0
var streak := 0
var streak_left := 0.0
var hits := 0
var gathered := 0
var layers := 0
var rage := 0.0
var spot := 0
var meals := 0
var belly := 0.0
var costume := 0.0
var costume_wait := 0.0
var moon_wait := 12.0
var soul_count := 0
var loyal_count := 0
var gun_wait := 2.0
var free_deal := true
var _bot_wait := 0.0
var _bot_turn := 1.0


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

const WILD_SETS: Array = [["altin"], ["tren", "tren"], ["cember", "yagmur"], ["miting", "altin"], ["tren", "cember"], ["tren", "tren", "miting", "altin"]]


func paused() -> bool:
	return not hand.is_empty() or huy.show_left > 0.0


func wild_ready() -> bool:
	return rest <= 0.0 and hand.is_empty() and huy.show_left <= 0.0


func hands() -> PackedVector2Array:
	return PackedVector2Array([_on(me), pad.aim])


## Gece başındaki kart seçimini ilk kartla geçer.
func wild_skip() -> void:
	for i in 9:
		if not hand.is_empty():
			_take(hand[0])
	rest = 0.0
	huy.show_left = 0.0


func wild_start() -> void:
	hirsiz.leave()
	hp = _most_hp()


func wild_beat(n: int) -> void:
	for which: String in WILD_SETS[n % WILD_SETS.size()]:
		event_last = -1
		_start_event(range(EVENTS.size()).filter(func(i: int) -> bool: return EVENTS[i].id == which)[0])


func begin() -> void:
	huy.k = self
	hirsiz.k = self
	var bought := 0
	for item in BOARD:
		bought += lv(item.id)
	night = 1 + int(bought / 9.0)
	_start_night()


# ---------------------------------------------------------------- gece

func _start_night() -> void:
	herd.clear()
	for list: Array in [darts, crumbs, balls, mines, drops, menus, dogs, souls, loyal, wool_shots, again, gifts]:
		list.clear()
	arms = {"bicak": 1}
	perks = {}
	evolved.clear()
	timers.clear()
	deals.clear()
	chances = 0
	bargain = {}
	huy.clear()
	hirsiz.clear()
	gang_wait = 5.0
	rolls = ROLLS
	hand.clear()
	time = 0.0
	rest = 0.0
	xp = 0.0
	level = 1
	night_pay = 0.0
	night_kills = 0
	boss = null
	boss_came = false
	event = -1
	rod = {}
	event_wait = randf_range(16.0, 22.0) * rush()
	streak = 0
	spot = 0
	belly = 0.0
	layers = 0
	costume = 0.0
	free_deal = true
	guard_wait = 24.0
	hp = _most_hp()
	safe = 1.5
	picks = lv("hazir")
	spawn_wait = 0.0
	for i in 7:
		_spawn("koyun", me + Vector2.from_angle(i * TAU / 7.0) * randf_range(150, 210))
	if picks > 0:
		_deal()


func _end_night(win: bool) -> void:
	if rest > 0.0:
		return
	won = win
	hirsiz.leave()
	if not won:
		game.tell(&"knocked_out")
	rest = REST
	event = -1
	rod = {}
	hand.clear()
	picks = 0
	var bonus := (9.0 if win else 2.5) * (1.0 + 0.02 * night_kills) * _night_mult() * (1.0 + up("yama"))
	night_pay += pay(MIDDLE + Vector2(0, -30), bonus * PAY * 4.0, true)
	if win:
		note("sabah")
		job("sabah")
		night += 1
		play("basyapit_olum")
		shout("SABAH OLDU", RetroUI.ACCENT_AMBER)
		for sheep in herd:
			sheep.gone = true
			fx.burst(_on(sheep.at), C_WOOL, 3)
	else:
		night = maxi(1, night - 1)
		play("kapi", 0.7)
		jolt(5.0, 0.3)
	_sweep()


func _night_mult() -> float:
	return 1.0 + 0.2 * (night - 1)


func _hard() -> float:
	return pow(1.26, night - 1) * (1.0 + time / 70.0)


# ---------------------------------------------------------------- güçler

func _most_hp() -> float:
	return 60.0 * (1.0 + up("can")) * (1.0 + 0.2 * _perk("kalp")) * (0.5 if "ikikat" in deals else 1.0)


func _perk(id_of: String) -> int:
	return perks.get(id_of, 0)


func _arm(id_of: String) -> int:
	return arms.get(id_of, 0)


func _force() -> float:
	var force := (1.0 + up("guc")) * strength() * (1.0 + 0.18 * _perk("guc"))
	if "ikikat" in deals:
		force *= 2.0
	if rage > 0.0:
		force *= 2.0
	return force


## Silah bekleme çarpanı.
func _haste() -> float:
	var haste := (1.0 - up("hiz")) * (1.0 - 0.09 * _perk("tetik")) / lerpf(1.0, swift(), 0.5)
	return haste * (0.7 if "sel" in deals else 1.0) * (0.5 if wild() else 1.0)


func _wide() -> float:
	return reach() * (1.0 + belly)


func _pull() -> float:
	return 40.0 * (1.0 + up("cekim")) * (1.0 + 0.35 * _perk("cekim"))


func _xp_need() -> float:
	return 3.0 + level * 2.2 + level * level * 0.24


func _pace() -> float:
	var pace := 92.0 * (1.0 + up("ayak")) * (1.0 + 0.1 * _perk("bot")) * lerpf(1.0, swift(), 0.5)
	if "servet" in deals:
		pace *= 0.75
	if not souls.is_empty():
		pace *= 1.0 - minf(0.16, 0.04 * souls.size())
	return pace


func _worth(base: float) -> float:
	var worth := base * PAY * _night_mult() * (1.0 + up("yama")) * _streak_mult() * (1.0 + 0.08 * _perk("sans"))
	if _event_id() == "sayim":
		worth *= 2.0
	if "servet" in deals:
		worth *= 2.0
	if spot >= 30 and baki("kibir"):
		worth *= 2.0
	return worth


## Darbe yemeden yatıştırdıkça artar, en çok x2.
func _streak_mult() -> float:
	return 1.0 + minf(1.0, streak / 90.0)


func _event_id() -> String:
	return EVENTS[event].id if event >= 0 else ""


func _on(at: Vector2) -> Vector2:
	return at - cam + MIDDLE


func _look() -> Vector2:
	var way := pad.aim - _on(me)
	return way.normalized() if way.length() > 4.0 else Vector2(facing, 0)


func _say(at: Vector2, words: String, life := 1.6) -> void:
	if quiet or talks.size() > 3:
		return
	talks.append({"at": at, "words": words, "life": life})


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	if not quiet:
		position = shift()
	for i in range(talks.size() - 1, -1, -1):
		talks[i].life -= delta
		if talks[i].life <= 0.0:
			talks.remove_at(i)
	if rest > 0.0:
		rest -= delta
		if pad.tap and rest < REST - 1.0:
			rest = 0.0
		if rest <= 0.0:
			_start_night()
		return
	if huy.show_left > 0.0:
		huy.show_left -= delta
		return
	if not hand.is_empty():
		_step_hand(delta)
		return
	time += delta
	_make_grid()
	_step_me(delta)
	_step_flow(delta)
	_step_event(delta)
	_step_herd(delta)
	if costume <= 0.0:
		_step_arms(delta)
	huy.step(delta)
	hirsiz.step(delta)
	if not hand.is_empty():
		_sweep()
		return
	_step_darts(delta)
	_step_world(delta)
	_step_friends(delta)
	_step_crumbs(delta)
	if hand.is_empty():
		_step_gifts(delta)
	_sweep()
	if hp <= 0.0:
		_end_night(false)
	elif boss_came and boss == null:
		_end_night(true)


func _sweep() -> void:
	for i in range(herd.size() - 1, -1, -1):
		if herd[i].gone:
			if herd[i] == boss:
				boss = null
			herd.remove_at(i)


func _make_grid() -> void:
	_grid.clear()
	for sheep in herd:
		var key := Vector2i((sheep.at / CELL).floor())
		if not _grid.has(key):
			_grid[key] = []
		_grid[key].append(sheep)


## Noktanın çevresindeki koyunlar (ızgaradan).
func _near(at: Vector2, far: float) -> Array[Sheep]:
	var found: Array[Sheep] = []
	var low := Vector2i(((at - Vector2.ONE * (far + 14.0)) / CELL).floor())
	var high := Vector2i(((at + Vector2.ONE * (far + 14.0)) / CELL).floor())
	for y in range(low.y, high.y + 1):
		for x in range(low.x, high.x + 1):
			var cell: Variant = _grid.get(Vector2i(x, y))
			if cell == null:
				continue
			for sheep: Sheep in cell:
				if not sheep.gone and sheep.at.distance_to(at) < far + 13.0 * sheep.size * sheep.grown:
					found.append(sheep)
	return found


func _nearest(at: Vector2, far := 260.0) -> Sheep:
	var best: Sheep = null
	for sheep in herd:
		if sheep.gone:
			continue
		var gap := sheep.at.distance_to(at)
		if gap < far:
			far = gap
			best = sheep
	return best


func _step_me(delta: float) -> void:
	safe = maxf(0.0, safe - delta)
	rage = maxf(0.0, rage - delta)
	dash_wait = maxf(0.0, dash_wait - delta)
	costume_wait = maxf(0.0, costume_wait - delta)
	streak_left -= delta
	belly = maxf(0.0, belly - delta * 0.012)
	var way := pad.move.limit_length(1.0)
	if absf(way.x) > 0.1:
		facing = signf(way.x)
	still = still + delta if way.length() < 0.1 else 0.0
	if pad.dash and dash_wait <= 0.0:
		dash_left = 0.2
		dash_wait = 2.2
		dash_way = way.normalized() if way.length() > 0.1 else _look()
		safe = maxf(safe, 0.35)
		play("atil")
		fx.dust(_on(me) + Vector2(0, 12), -dash_way.x, 7)
	if dash_left > 0.0:
		dash_left -= delta
		me += dash_way * 370.0 * delta
	else:
		me += way * _pace() * delta
	cam = cam.lerp(me, 1.0 - exp(-7.0 * delta))
	if trail.is_empty() or trail[0].distance_to(me) > 7.0:
		trail.push_front(me)
		if trail.size() > 90:
			trail.pop_back()
	if pad.alt and has_up("kostum") and costume_wait <= 0.0 and costume <= 0.0:
		costume = COSTUME
		costume_wait = COSTUME_WAIT
		play("me", 0.8)
		fx.burst(_on(me), C_WOOL, 16)
		_say(me + Vector2(0, -34), "ME. YANİ... MEEE.")
	if costume > 0.0:
		costume -= delta
		if costume <= 0.0:
			_costume_off()


func _costume_off() -> void:
	play("patla")
	jolt(4.0)
	fx.ring(_on(me), C_WOOL, 95.0 * _wide(), 0.4)
	fx.burst(_on(me), C_WOOL, 40, 220.0)
	var turned := 0
	for sheep in _near(me, 95.0 * _wide()):
		if combo("ajan") and turned < 4 and sheep != boss and sheep != hirsiz.thief and loyal.size() < 14:
			turned += 1
			sheep.gone = true
			loyal.append({"at": sheep.at, "wait": 0.0, "sheet": sheep.sheet})
			continue
		sheep.push += (sheep.at - me).normalized() * 260.0
		_hurt(sheep, 7.0 * _force())


func _struck(amount: float, from: Vector2) -> void:
	if safe > 0.0 or costume > 0.0 or rest > 0.0 or wild():
		return
	safe = 0.45
	if layers > 0 and baki("istif"):
		layers -= 1
		fx.burst(_on(me), C_WOOL, 12)
		fx.word(_on(me) + Vector2(0, -24), "YÜN TUTTU", C_WOOL, 10)
		play("siper")
		return
	hp -= amount * (1.0 - minf(0.7, 0.14 * _perk("zirh"))) * (1.0 + 0.05 * (night - 1))
	streak = int(streak * 0.4)
	spot = 0
	ouch(_on(me) + Vector2(0, -20), 0.01)
	fx.burst(_on(me), RetroUI.ACCENT_RED, 8)
	jolt(2.5)
	if baki("hinc"):
		rage = 4.0
		fx.ring(_on(me), RetroUI.ACCENT_RED, 80.0, 0.35)
		for sheep in _near(me, 80.0):
			sheep.push += (sheep.at - me).normalized() * 240.0
	else:
		me += (me - from).normalized() * 4.0


# ---------------------------------------------------------------- akın

func _step_flow(delta: float) -> void:
	if not boss_came and time >= NIGHT_LONG:
		boss_came = true
		boss = _spawn("koc", _edge(randf() * TAU))
		boss.wait = 2.5
		shout("DEV KOÇ", RetroUI.ACCENT_RED)
		play("ofke")
		jolt(5.0, 0.5)
	# KARIŞIK SÜRÜ: gecenin başında iki huylu küme gelir, biri ölünce ötekine sıçrar; tek bıçakla da zincir tepkime olur.
	gang_wait -= delta
	if gang_wait <= 0.0 and time < 30.0:
		gang_wait = 14.0
		_gang()
	guard_wait -= delta
	if guard_wait <= 0.0 and not boss_came:
		guard_wait = 26.0
		var guard := _spawn("bekci", _edge(randf() * TAU))
		_say(guard.at.lerp(me, 0.4), "SANDIK BENİM!")
	spawn_wait -= delta
	if spawn_wait > 0.0:
		return
	var calm := 1.9 if boss_came else 1.0
	var rate := maxf(0.34, 1.45 - time * 0.011 - 0.05 * night) * calm
	if "sel" in deals:
		rate *= 0.5
	rate /= 1.0 + 0.035 * loyal.size()
	spawn_wait = rate
	var side := randf() * TAU
	var pack := randi_range(2, 3 + int(time / 26.0) + mini(3, night / 3))
	for i in pack:
		_spawn(_pick_kind(), _edge(side + randf_range(-0.35, 0.35)))
	if randf() < 0.06:
		_say(_edge(side).lerp(me, 0.4), CRIES.pick_random())


func _gang() -> void:
	var pair_of: String = Huy.REACTS.keys().pick_random()
	var two := pair_of.split("+")
	var home := _edge(randf() * TAU).lerp(me, 0.2)
	for i in 9:
		var sheep := _spawn("koyun", home + Vector2.from_angle(i * 2.4) * 9.0 * sqrt(i))
		sheep.mark = two[i % 2]
		sheep.mark_left = 999.0
		sheep.born = true
		sheep.speed = 44.0
	_say(home.lerp(me, 0.2), "BİRBİRİMİZE DEĞMEYELİM.", 1.8)


func _edge(angle: float) -> Vector2:
	return me + Vector2(cos(angle) * 372.0, sin(angle) * 232.0)


func _pick_kind() -> String:
	var sum := 0.0
	var warm := time + (night - 1) * 9.0
	for key: String in KINDS:
		if KINDS[key].from <= warm:
			sum += _odds(key)
	var at := randf() * sum
	for key: String in KINDS:
		if KINDS[key].from <= warm:
			at -= _odds(key)
			if at <= 0.0:
				return key
	return "koyun"


func _odds(key: String) -> float:
	var odds: float = KINDS[key].odds
	return odds * luck() * (1.0 + 0.5 * _perk("sans")) if key == "altin" else odds


func _spawn(kind: String, at: Vector2) -> Sheep:
	var data: Dictionary = KINDS[kind]
	var sheep := Sheep.new()
	sheep.kind = kind
	sheep.sheet = data.sheet
	sheep.at = at
	sheep.full = data.hp * _hard()
	sheep.hp = sheep.full
	sheep.speed = data.speed * randf_range(0.88, 1.14) * (1.0 + 0.02 * night)
	sheep.size = data.size
	sheep.value = data.value
	sheep.bite = data.bite
	sheep.age = randf() * 6.0
	sheep.wait = randf_range(1.0, 3.0)
	# Sürünün kimisi huylu gelir: tek silahla da tepkime görülür.
	if kind in ["koyun", "kopya", "kara", "inek"] and time + night * 12.0 > 30.0 and randf() < 0.1:
		sheep.mark = Huy.ORDER.pick_random()
		sheep.mark_left = 999.0
		sheep.born = true
	if herd.size() >= MOST_SHEEP and kind != "koc":
		# Yer yoksa en uzaktaki gider.
		var far: Sheep = null
		var most := 0.0
		for other in herd:
			if other != boss and other != hirsiz.thief and other.at.distance_squared_to(me) > most:
				most = other.at.distance_squared_to(me)
				far = other
		if far != null:
			herd.erase(far)
	herd.append(sheep)
	return sheep


func _step_event(delta: float) -> void:
	if event < 0:
		if hirsiz.busy():
			return
		event_wait -= delta
		if event_wait <= 0.0:
			var ids := EVENTS.map(func(item: Dictionary) -> String: return item.id)
			_start_event(ids.find(fresh(ids.filter(func(what: String) -> bool: return ids.find(what) != event_last))))
		return
	event_left -= delta
	event_tick -= delta
	if event_tick <= 0.0:
		match _event_id():
			"yagmur":
				event_tick = 0.42
				var at := me + Vector2(randf_range(-230, 230), randf_range(-130, 130))
				if randf() < 0.25:
					at = me + pad.move * 30.0
				drops.append({"at": at, "t": 0.0, "time": 1.05, "r": 32.0, "dmg": 6.0 * _force(), "kind": "yun"})
			"altin":
				event_tick = 3.0
				for i in 3:
					_spawn("altin", _edge(randf() * TAU).lerp(me, 0.45))
			"paratoner":
				event_tick = 0.35
				for sheep: Sheep in _near(rod.at, ROD_FAR):
					if sheep.mark == "":
						huy.touch(sheep, rod.huy)
			_:
				event_tick = 1.0
	if event_left <= 0.0:
		event = -1
		rod = {}
		event_wait = EVENT_GAP * randf_range(0.8, 1.2) * rush()


func _start_event(pick: int) -> void:
	while pick == event_last:
		pick = randi() % EVENTS.size()
	event = pick
	rod = {}
	event_last = pick
	event_left = EVENT_TIME
	event_tick = 0.0
	shout(EVENTS[pick].name)
	play("duduk")
	match _event_id():
		"tren":
			var angle := randf() * TAU
			var way := Vector2.from_angle(angle)
			for row in 2:
				var side := way.orthogonal() * (row * 120.0 - 60.0)
				for i in 15:
					var sheep := _spawn("koyun", me + side - way * (380.0 + i * 24.0 + row * 160.0))
					sheep.train = true
					sheep.way = way
					sheep.speed = 165.0
					sheep.bite = 9.0
					sheep.state = 1 if i == 0 else 0
		"miting":
			for i in 4:
				_spawn("inek", _edge(randf_range(-0.5, 0.5)))
		"cember":
			for i in 34:
				var sheep := _spawn("koyun", me + Vector2.from_angle(i * TAU / 34.0) * 215.0)
				sheep.speed = 26.0
		"paratoner":
			event_left = 12.0
			# Direğin huyu, elindeki silahlardan en az birine yabancı olsun: tepkime hep mümkün.
			var odd: Array = Huy.ORDER.filter(func(one: String) -> bool: return arms.keys().any(func(key: String) -> bool: return Huy.huys_of(key).any(func(other: String) -> bool: return other != one)))
			rod = {"at": me + Vector2(facing * 90.0, -30.0), "huy": odd.pick_random()}


# ---------------------------------------------------------------- koyunlar

func _step_herd(delta: float) -> void:
	var counted := _event_id() == "sayim"
	var sleepy := baki("uyku") and still > 0.8
	var swell := rule("buyume")
	var fights := rule("kavga")
	var pull := rule("miknatis")
	var power := rule_power()
	var turn := int(clock * 60.0)
	for n in herd.size():
		var sheep := herd[n]
		if sheep.gone:
			continue
		sheep.age += delta
		sheep.flash = maxf(0.0, sheep.flash - delta * 7.0)
		sheep.cut -= delta
		sheep.bite_wait -= delta
		sheep.slow = maxf(0.0, sheep.slow - delta)
		sheep.zap -= delta
		sheep.react_rest -= delta
		if sheep.mark != "":
			sheep.mark_left -= delta
			if sheep.mark_left <= 0.0:
				sheep.mark = ""
			elif sheep.mark == "ates" and not sheep.born:
				_hurt(sheep, 1.1 * _force() * delta, true)
				if sheep.gone:
					continue
		if swell and sheep.grown < 2.3:
			var more := delta * 0.05 * power
			sheep.grown += more
			sheep.full *= 1.0 + more * 0.8
			sheep.hp *= 1.0 + more * 0.8
		if sheep.sick > 0.0:
			sheep.sick -= delta
			_hurt(sheep, 1.7 * _force() * power * delta, true)
			if sheep.gone:
				continue
		# Havada.
		if sheep.lift > 0.0 or sheep.climb > 0.0:
			sheep.climb -= 75.0 * delta
			sheep.lift += sheep.climb * delta
			sheep.at += sheep.push * delta
			if sheep.lift <= 0.0:
				sheep.lift = 0.0
				sheep.climb = 0.0
				sheep.push = Vector2.ZERO
				fx.dust(_on(sheep.at), 0.0, 3)
				_hurt(sheep, 1.6 * _force() * power, true)
			continue
		if sheep.frozen > 0.0:
			sheep.frozen -= delta
			continue
		if sheep.fight > 0.0:
			_step_fight(sheep, delta)
			continue
		var to := me - sheep.at
		var gap := to.length()
		var way := to / maxf(gap, 0.01)
		var speed := sheep.speed * (0.5 if sheep.slow > 0.0 or (sheep.mark == "buz" and not sheep.born) else 1.0)
		sheep.sleep = sleepy and gap < 120.0 and sheep != boss
		if sheep.sleep:
			speed *= 0.25
		if counted and sheep != boss:
			speed = 0.0
		if costume > 0.0 and not sheep.train:
			# Kostümlüyü tanımaz, aylak gezer.
			way = Vector2.from_angle(sheep.age * 0.7 + n)
			speed *= 0.4
		if sheep.train:
			sheep.at += sheep.way * speed * delta
			if sheep.at.distance_to(me) > 900.0:
				sheep.gone = true
		else:
			match sheep.kind:
				"altin", "kel":
					way = -way.rotated(sin(sheep.age * 1.9) * 0.9)
					if gap > 250.0:
						speed *= 0.3
					if pull:
						way = to / maxf(gap, 0.01)
						speed = 70.0 * power
				"kara":
					if gap < 150.0:
						way = way.orthogonal() * (1.0 if n % 2 == 0 else -1.0)
						sheep.wait -= delta
						if sheep.wait <= 0.0 and costume <= 0.0:
							sheep.wait = 2.6
							if wool_shots.size() < 24:
								wool_shots.append({"at": sheep.at, "vel": to.normalized() * 95.0, "life": 3.0})
								play("ret", 1.3, 120)
				"hirsiz":
					way = hirsiz.steer(to, gap)
					speed = way.length() * sheep.speed
					way = way.normalized() if way.length() > 0.01 else way
				"koc":
					way = _step_boss(sheep, delta, way)
					speed = way.length() * speed
					way = way.normalized() if way.length() > 0.01 else way
			sheep.at += way * speed * delta
		sheep.at += sheep.push * delta
		sheep.push *= exp(-6.0 * delta)
		if sheep.way == Vector2.ZERO or not sheep.train:
			sheep.way = way
		# Çok geride kalan öne taşınır.
		if gap > 520.0 and not sheep.train and sheep != boss:
			if sheep.kind in ["altin", "kel"]:
				sheep.gone = true
			else:
				sheep.at = _edge(randf() * TAU)
		# Ayrıştırma: aynı hücredekiler birbirini iter (her karede üçte biri).
		if (n + turn) % 3 == 0:
			var cell: Variant = _grid.get(Vector2i((sheep.at / CELL).floor()))
			if cell != null:
				var room_left := 5
				for other: Sheep in cell:
					if other == sheep or other.gone or other.train:
						continue
					var off := sheep.at - other.at
					var near := 15.0 * (sheep.size * sheep.grown + other.size * other.grown)
					if off.length() < near:
						if sheep != boss and sheep != hirsiz.thief:
							sheep.at += (off.normalized() if off.length() > 0.1 else Vector2.from_angle(n)) * (near - off.length()) * 0.35
						if fights and sheep.fight <= 0.0 and other.fight <= 0.0 and sheep != boss and other != boss and sheep != hirsiz.thief and other != hirsiz.thief and sheep.lift <= 0.0 and other.lift <= 0.0 and sheep.grown < 1.9 and randf() < 0.035 * power:
							sheep.fight = 1.8
							other.fight = 1.8
							sheep.rival = other
							other.rival = sheep
							other.at = sheep.at + Vector2(12, 0)
					room_left -= 1
					if room_left <= 0:
						break
		# Isırık.
		if gap < 13.0 + 11.0 * sheep.size * sheep.grown:
			if sheep.kind == "kel":
				_kill(sheep)
			elif sheep.kind == "pembe":
				_kill(sheep)
			elif sheep.bite > 0.0 and sheep.bite_wait <= 0.0 and costume <= 0.0:
				sheep.bite_wait = 0.7
				_struck(sheep.bite * 1.35, sheep.at)


## DEV KOÇ: yürür, çöker, dümdüz koşar. Dönen değer yön ve hız çarpanıdır.
func _step_boss(ram: Sheep, delta: float, way: Vector2) -> Vector2:
	ram.wait -= delta
	match ram.state:
		0:
			if ram.wait <= 0.0:
				ram.state = 1
				ram.wait = 0.85
				play("yuzde", 0.7)
				_say(ram.at + Vector2(0, -60), "MEEEEE!", 0.9)
			return way
		1:
			if ram.wait <= 0.0:
				ram.state = 2
				ram.wait = 0.95
				ram.push = Vector2.ZERO
				ram.set_meta(&"run", way)
				play("ileri", 0.8)
			return Vector2.ZERO
		2:
			var run: Vector2 = ram.get_meta(&"run", way)
			for sheep in _near(ram.at, 34.0):
				if sheep != ram:
					sheep.push += run.orthogonal() * 180.0 * (1.0 if randf() < 0.5 else -1.0)
			if ram.wait <= 0.0:
				ram.state = 0
				ram.wait = maxf(1.2, 2.8 - 0.08 * night)
				jolt(3.0)
				fx.dust(_on(ram.at) + Vector2(0, 20), 0.0, 10)
				for i in 8:
					wool_shots.append({"at": ram.at, "vel": Vector2.from_angle(i * TAU / 8.0) * 85.0, "life": 2.2})
			return run * 6.2
	return way


func _step_fight(sheep: Sheep, delta: float) -> void:
	sheep.fight -= delta
	if sheep.rival == null or sheep.rival.gone:
		sheep.rival = null
		sheep.fight = 0.0
		return
	if sheep.fight > 0.0:
		return
	var other := sheep.rival
	sheep.rival = null
	other.rival = null
	other.fight = 0.0
	other.gone = true
	sheep.fight = 0.0
	sheep.value = (sheep.value + other.value) * 1.25 * rule_power()
	sheep.grown = minf(2.3, sheep.grown + 0.3)
	sheep.full += other.full * 0.6
	sheep.hp = minf(sheep.full, sheep.hp + other.hp * 0.6)
	play("nakavt", 1.2, 200, -7.0)


func _hurt(sheep: Sheep, amount: float, silent := false, by := "") -> void:
	if sheep.gone:
		return
	if sheep == hirsiz.thief:
		hirsiz.hit(by, silent)
		return
	if by != "":
		huy.touch(sheep, by)
		if sheep.gone:
			return
	if sheep.mark == "virus" and not sheep.born:
		amount *= 1.35
	if sheep.frozen > 0.0:
		amount *= 1.25
	if not silent and sheep.mark == "cereyan" and not sheep.born and sheep.zap <= 0.0:
		huy.arc(sheep)
		if sheep.gone:
			return
	if sheep.sleep:
		amount *= 2.0
	sheep.hp -= amount
	# Görev Yöneticisi kartı
	if sheep != boss and sheep.hp < sheep.full * game.progress.total("infaz"):
		sheep.hp = 0.0
	if not silent:
		sheep.flash = 1.0
		hits += 1
		if rule("yercekimsiz") and sheep != boss and sheep.lift <= 0.0 and sheep.fight <= 0.0 and randf() < 0.6:
			sheep.climb = 62.0
			sheep.lift = 0.1
			sheep.push = (sheep.at - me).normalized() * 42.0
		if combo("ritim") and hits % 25 == 0:
			for i in 8:
				_dart(me, Vector2.from_angle(i * TAU / 8.0), 1.6, 2)
			fx.ring(_on(me), C_STEEL, 40.0, 0.25)
	if sheep.hp <= 0.0:
		_kill(sheep)


func _kill(sheep: Sheep) -> void:
	if sheep.gone:
		return
	sheep.gone = true
	var at := _on(sheep.at) + Vector2(0, -sheep.lift)
	var worth := sheep.value * (1.0 + (sheep.grown - 1.0) * 1.5 if rule("buyume") else 1.0)
	if sheep.ghost:
		worth *= 0.6
	if sheep.kind == "kel" and combo("peruk"):
		worth *= 2.0
		for i in 3:
			_drop_crumb(sheep.at + Vector2.from_angle(i * 2.1) * 10.0, 1)
	streak += 1
	streak_left = 5.0
	job("seri", streak)
	if sheep.kind == "altin":
		job("altin")
	spot += 1
	if spot == 30 and baki("kibir"):
		shout("SAHNE SENİN", W3Forms.tint("kibir"))
		play("duduk", 1.3)
	night_kills += 1
	night_pay += pay(at, _worth(worth), worth >= 5.0)
	score(sheep.kind)
	feat()
	if sheep.train:
		note("tren", at)
	note({"kel": "kelkoyun", "bekci": "sandik"}.get(sheep.kind, sheep.kind), at)
	fx.burst(at, C_WOOL if sheep.kind != "inek" else C_HORN, 5, 95.0)
	play("ol", randf_range(1.0, 1.35), 70, -4.0)
	var xp_left: int = KINDS[sheep.kind].xp
	if xp_left > 0 and not sheep.ghost:
		_drop_crumb(sheep.at, xp_left)
	if baki("obur"):
		meals += 1
		if meals % 12 == 0:
			hp = minf(_most_hp(), hp + _most_hp() * 0.12)
			belly = minf(0.45, belly + 0.08)
			fx.word(_on(me) + Vector2(0, -28), "HAM!", W3Forms.tint("obur"), 13)
	_aftermath(sheep, at)


## Ölümün ardı: türün özelliği, kurallar, ucube geliştirmeler.
func _aftermath(sheep: Sheep, at: Vector2) -> void:
	var power := rule_power()
	match sheep.kind:
		"pembe":
			fx.ring(at, C_YARN, 46.0, 0.3)
			fx.burst(at, C_YARN, 12, 170.0)
			play("patla", 1.3, 90, -5.0)
			if sheep.at.distance_to(me) < 34.0:
				_struck(sheep.bite, sheep.at)
			for other in _near(sheep.at, 42.0):
				other.push += (other.at - sheep.at).normalized() * 150.0
				_hurt(other, 3.0 * _force())
		"kopya":
			if sheep.size > 0.6:
				for side: float in [-1.0, 1.0]:
					var twin := _spawn("koyun", sheep.at + Vector2(side * 12.0, 0))
					twin.size = 0.46
					twin.hp *= 0.5
					twin.value = 0.6
					twin.push = Vector2(side * 110.0, -30)
		"koc":
			note("koc", at)
			jolt(8.0, 0.5)
			fx.ring(at, RetroUI.ACCENT_AMBER, 200.0, 0.7)
			fx.burst(at, C_WOOL, 60, 260.0)
		"bekci":
			gifts.append({"at": sheep.at, "kind": "sandik", "age": 0.0})
			fx.ring(at, RetroUI.ACCENT_AMBER, 50.0, 0.4)
	huy.spread(sheep)
	if sheep == boss:
		return
	if gifts.size() < 6 and randf() < 0.011 * luck():
		gifts.append({"at": sheep.at, "kind": ["corba", "miknatis", "corba", "tus"].pick_random(), "age": 0.0})
	if rule("yuvarla") and balls.size() < 12 and randf() < 0.45 * power:
		var way := (sheep.at - me).normalized()
		balls.append({"at": sheep.at, "vel": way * 185.0, "r": 11.0 * sheep.grown, "life": 1.5, "spin": 0.0, "big": false, "sheet": sheep.sheet, "dmg": 2.4 * _force() * power})
	if rule("bulasma"):
		var most := 5
		for other in _near(sheep.at, 48.0):
			if other.sick <= 0.0 and most > 0:
				most -= 1
				other.sick = 2.4
				fx.spores(at, _on(other.at), C_SICK)
	if rule("tekrar") and not sheep.ghost and again.size() < 40:
		again.append({"left": 1.8, "at": sheep.at, "kind": sheep.kind, "value": sheep.value * power})
	if has_up("hayalet") and not sheep.ghost:
		soul_count += 1
		if soul_count % 8 == 0 and souls.size() < 6:
			souls.append({"at": sheep.at, "left": 12.0, "wait": 0.0})
			note("hayalet", at)
	if has_up("suru") and sheep.kind != "kel":
		loyal_count += 1
		if loyal_count % 20 == 0 and loyal.size() < 14:
			loyal.append({"at": sheep.at, "wait": 0.0, "sheet": sheep.sheet})
			_say(sheep.at, "BEN SENDENİM!")
	if has_up("kel") and sheep.kind in ["koyun", "kopya", "pembe"] and randf() < 0.14:
		var bald := _spawn("kel", sheep.at)
		bald.push = (sheep.at - me).normalized() * 160.0


# ---------------------------------------------------------------- silahlar

func _ready_arm(id_of: String, wait: float, delta: float) -> bool:
	timers[id_of] = timers.get(id_of, wait * 0.4) - delta * (hirsiz.pace(id_of) if ARMS.has(id_of) else 1.0)
	if timers[id_of] > 0.0:
		return false
	timers[id_of] = wait * _haste()
	return true


func _dart(at: Vector2, way: Vector2, hit: float, pierce: int, kind := "bicak", speed := 300.0, life := 1.1, by := "") -> void:
	if darts.size() < 90:
		darts.append({"at": at, "vel": way * speed, "dmg": hit * _force(), "pierce": pierce, "kind": kind, "life": life, "spin": way.angle(), "hit": [], "by": by})


func _step_arms(delta: float) -> void:
	var rank := _arm("bicak")
	if rank > 0 and _ready_arm("bicak", 0.72, delta):
		var super_arm := "bicak" in evolved
		var many := 14 if super_arm else 1 + rank / 2
		# İlk bıçak baktığın yöne, yanında koyun varsa hafifçe ona döner.
		var way := _look()
		var mark := _nearest(me + way * 70.0, 110.0)
		if hirsiz.on() and hirsiz.thief.at.distance_to(me + way * 90.0) < 110.0:
			mark = hirsiz.thief
		if mark != null:
			way = (mark.at - me).normalized()
		for i in many:
			var turn := i * TAU / many if super_arm else (i - (many - 1) * 0.5) * 0.2
			_dart(me, way.rotated(turn), 1.5 + 0.35 * rank, 1 + rank / 2, "bicak", 300.0, 1.1, huy.wake("bicak"))
		play("kes_%d" % (randi() % 3), 1.2, 60, -4.0)
	rank = _arm("makas")
	if rank > 0:
		var super_arm := "makas" in evolved
		for blade in _blades():
			for sheep in _near(blade, 10.0):
				if sheep.cut <= 0.0:
					sheep.cut = (0.26 if not super_arm else 0.16) / hirsiz.pace("makas")
					sheep.push += (sheep.at - me).normalized() * 60.0
					_hurt(sheep, (1.0 + 0.3 * rank) * _force(), false, huy.wake("makas"))
					play("tirnak", 1.4, 90, -6.0)
	rank = _arm("kirkma")
	if rank > 0 and _ready_arm("kirkma", 2.5, delta):
		var super_arm := "kirkma" in evolved
		for i in (1 if rank < 4 else 2):
			_dart(me, _look().rotated(i * PI), 1.5 + 0.5 * rank, 9999, "bicer" if super_arm else "kirkma", 250.0, 1.7, huy.wake("kirkma"))
		play("cetvel", 0.8)
	rank = _arm("yun")
	if rank > 0 and _ready_arm("yun", 0.4, delta):
		var super_arm := "yun" in evolved
		for sheep in _near(me, _wool_reach()):
			sheep.slow = 0.6
			if super_arm and sheep != boss:
				sheep.push += (me + (sheep.at - me).normalized() * 40.0 - sheep.at) * 1.6
			_hurt(sheep, (0.42 + 0.2 * rank) * _force() * (1.8 if super_arm else 1.0), true, huy.wake("yun"))
	rank = _arm("menu")
	if rank > 0 and _ready_arm("menu", 3.3, delta):
		var super_arm := "menu" in evolved
		var mark := _nearest(me + Vector2(randf_range(-110, 110), randf_range(-70, 70)), 260.0)
		if hirsiz.on():
			mark = hirsiz.thief
		if mark != null:
			var size := Vector2(300, 170) if super_arm else Vector2(62 + 9 * rank, 46 + 7 * rank) * _wide()
			menus.append({"at": mark.at - size * 0.4, "size": size, "t": 0.0, "dmg": (3.4 + 1.5 * rank) * _force()})
			play("pencere")
	rank = _arm("pencere")
	if rank > 0 and _ready_arm("pencere", 2.3 if "pencere" not in evolved else 0.3, delta):
		for i in (1 + rank / 2 if "pencere" not in evolved else 1):
			var mark: Sheep = hirsiz.thief if hirsiz.on() else (herd.pick_random() if not herd.is_empty() else null)
			if mark != null and mark.at.distance_to(me) < 250.0:
				drops.append({"at": mark.at, "t": 0.0, "time": 0.5, "r": 27.0 * _wide(), "dmg": (3.0 + 1.1 * rank) * _force(), "kind": ["tebrik", "yalniz", "virus"].pick_random()})
	rank = _arm("mayin")
	if rank > 0 and _ready_arm("mayin", 1.25 - 0.1 * rank, delta) and mines.size() < 18:
		mines.append({"at": me, "age": 0.0, "dmg": (2.6 + 1.0 * rank) * _force(), "small": false})
	if combo("tufek"):
		gun_wait -= delta
		if gun_wait <= 0.0:
			gun_wait = 2.0
			var fat: Sheep = null
			for sheep in _near(me, 230.0):
				if fat == null or sheep.hp > fat.hp:
					fat = sheep
			if fat != null:
				_dart(me, (fat.at - me).normalized(), 5.0, 3, "zimba", 520.0, 0.6)
				play("tirnak", 0.8)


## Makasların dünya yerleri.
func _blades() -> Array[Vector2]:
	var list: Array[Vector2] = []
	var rank := _arm("makas")
	var super_arm := "makas" in evolved
	var many := (1 + rank) * int(hirsiz.pace("makas"))
	var far := (38.0 + 4.0 * rank) * _wide()
	for i in many:
		list.append(me + Vector2.from_angle(clock * (3.4 if not super_arm else 5.6) + i * TAU / many) * far)
	if super_arm:
		for i in many:
			list.append(me + Vector2.from_angle(-clock * 4.2 + i * TAU / many) * far * 1.7)
	return list


func _wool_reach() -> float:
	return (38.0 + 7.0 * _arm("yun")) * _wide() * (1.45 if "yun" in evolved else 1.0)


func _step_darts(delta: float) -> void:
	for i in range(darts.size() - 1, -1, -1):
		var dart := darts[i]
		dart.life -= delta
		var wide := 7.0
		var mower: bool = dart.kind in ["kirkma", "bicer"]
		if mower:
			wide = 15.0 if dart.kind == "kirkma" else 32.0
			# Gider, yavaşlar, geri döner.
			var home: Vector2 = me - dart.at
			if dart.life < 0.95:
				dart.vel = (dart.vel as Vector2).lerp(home.normalized() * 300.0, 1.0 - exp(-5.0 * delta))
				if home.length() < 16.0:
					dart.life = 0.0
		dart.at += dart.vel * delta
		for sheep in _near(dart.at, wide * _wide()):
			if mower:
				if sheep.cut > 0.0:
					continue
				sheep.cut = 0.22
			elif sheep in dart.hit:
				continue
			else:
				(dart.hit as Array).append(sheep)
			sheep.push += (dart.vel as Vector2).normalized() * 70.0
			_hurt(sheep, dart.dmg, false, dart.by)
			dart.pierce -= 1
			if dart.pierce <= 0:
				dart.life = 0.0
				break
		if dart.life <= 0.0:
			darts.remove_at(i)


func _step_world(delta: float) -> void:
	for i in range(balls.size() - 1, -1, -1):
		var ball := balls[i]
		ball.life -= delta
		ball.at += ball.vel * delta
		ball.spin += delta * 10.0 * signf(ball.vel.x + 0.01)
		for sheep in _near(ball.at, ball.r):
			if sheep.cut <= 0.0:
				sheep.cut = 0.2
				sheep.push += (ball.vel as Vector2).normalized() * 120.0
				_hurt(sheep, ball.dmg)
		if ball.big and (ball.at as Vector2).distance_to(me) < ball.r + 6.0:
			if combo("yorgan"):
				hp = minf(_most_hp(), hp + _most_hp() * 0.5 * delta)
			else:
				_struck(14.0, ball.at)
		if ball.life <= 0.0:
			balls.remove_at(i)
			fx.burst(_on(ball.at), C_WOOL if not ball.big else C_YARN, 4 if not ball.big else 30)
	if has_up("ay"):
		moon_wait -= delta
		if moon_wait <= 0.0:
			moon_wait = 17.0
			var side := 1.0 if randf() < 0.5 else -1.0
			var from := me + Vector2(-side * 390.0, randf_range(-90, 90))
			balls.append({"at": from, "vel": (me + Vector2(0, randf_range(-60, 60)) - from).normalized() * 175.0, "r": 44.0, "life": 4.6, "spin": 0.0, "big": true, "sheet": "", "dmg": 9.0 * _force()})
			_say(me + Vector2(0, -40), "AY DÜŞÜYOR! AY MI O?", 1.4)
			play("dll_zipla", 0.6)
	for i in range(mines.size() - 1, -1, -1):
		var mine := mines[i]
		mine.age += delta
		if mine.age > 0.25 and (not _near(mine.at, 5.0).is_empty() or mine.age > 14.0):
			mines.remove_at(i)
			var super_arm := "mayin" in evolved
			_boom(mine.at, (34.0 if not mine.small else 24.0) * _wide(), mine.dmg, RetroUI.ACCENT_RED, huy.wake("mayin"))
			if super_arm and not mine.small:
				for k in 4:
					if mines.size() < 60:
						mines.append({"at": mine.at + Vector2.from_angle(k * TAU / 4.0 + 0.4) * 34.0, "age": 0.0, "dmg": mine.dmg * 0.6, "small": true})
	for i in range(drops.size() - 1, -1, -1):
		var drop := drops[i]
		drop.t += delta / float(drop.time)
		if drop.t >= 1.0:
			drops.remove_at(i)
			_boom(drop.at, drop.r, drop.dmg, C_YARN if drop.kind == "yun" else RetroUI.ACCENT_AMBER, "" if drop.kind == "yun" else huy.wake("pencere"))
			if drop.kind == "yun" and me.distance_to(drop.at) < drop.r:
				_struck(9.0, drop.at)
	for i in range(menus.size() - 1, -1, -1):
		var menu := menus[i]
		var before: float = menu.t
		menu.t += delta
		if before < 0.55 and menu.t >= 0.55:
			var area := Rect2(menu.at, menu.size)
			for sheep in herd:
				if not sheep.gone and area.has_point(sheep.at):
					_hurt(sheep, menu.dmg, false, huy.wake("menu"))
			fx.burst(_on(area.get_center()), C_SICK, 14, 160.0)
			play("carpi", 1.0, 120, -4.0)
		if menu.t > 0.8:
			menus.remove_at(i)
	for i in range(wool_shots.size() - 1, -1, -1):
		var ball := wool_shots[i]
		ball.life -= delta
		ball.at += ball.vel * delta
		if (ball.at as Vector2).distance_to(me) < 11.0:
			_struck(6.0, ball.at)
			ball.life = 0.0
		if ball.life <= 0.0:
			wool_shots.remove_at(i)
	for i in range(again.size() - 1, -1, -1):
		again[i].left -= delta
		if again[i].left <= 0.0:
			var item := again[i]
			again.remove_at(i)
			var sheep := _spawn(item.kind, item.at)
			sheep.ghost = true
			sheep.hp = 0.6 * _hard()
			sheep.full = sheep.hp
			sheep.value = item.value


func _boom(at: Vector2, wide: float, hit: float, tint: Color, by := "") -> void:
	fx.ring(_on(at), tint, wide, 0.28)
	fx.burst(_on(at), tint, 7, 110.0)
	play("patla", randf_range(1.1, 1.4), 90, -7.0)
	for sheep in _near(at, wide):
		sheep.push += (sheep.at - at).normalized() * 90.0
		_hurt(sheep, hit, false, by)


## Köpekler, hayaletler, sadık sürü.
func _step_friends(delta: float) -> void:
	var rank := _arm("kopek")
	var super_dog := "kopek" in evolved
	var pack := 0 if rank == 0 else (1 if super_dog else (rank + 1) / 2) * int(hirsiz.pace("kopek"))
	while dogs.size() < pack:
		dogs.append({"at": me + Vector2(randf_range(-20, 20), 10), "wait": 0.0, "bark": 2.0, "way": 1.0, "mark": null})
	while dogs.size() > pack:
		dogs.pop_back()
	for dog in dogs:
		dog.wait -= delta
		dog.bark -= delta
		var mark: Sheep = dog.mark
		if mark == null or mark.gone or mark.at.distance_to(me) > 210.0:
			mark = hirsiz.thief if hirsiz.on() else _nearest(me + Vector2(randf_range(-80, 80), randf_range(-60, 60)), 190.0)
			dog.mark = mark
		var goal := mark.at if mark != null else me + Vector2(-20, 8)
		var way: Vector2 = goal - dog.at
		if absf(way.x) > 2.0:
			dog.way = signf(way.x)
		dog.at = (dog.at as Vector2).move_toward(goal, (175.0 if not super_dog else 230.0) * delta)
		if mark != null and way.length() < 16.0 and dog.wait <= 0.0:
			dog.wait = 0.34 * _haste()
			if super_dog:
				for sheep in _near(dog.at, 34.0):
					_hurt(sheep, (3.0 + 0.6 * rank) * _force(), false, huy.wake("kopek"))
			else:
				_hurt(mark, (1.5 + 0.45 * rank) * _force(), false, huy.wake("kopek"))
			dog.mark = null if randf() < 0.3 else mark
		if dog.bark <= 0.0:
			dog.bark = 4.0 * _haste()
			play("hav", 0.8 if super_dog else 1.3, 200, -5.0)
			fx.ring(_on(dog.at), RetroUI.ACCENT_AMBER, 58.0, 0.3)
			for sheep in _near(dog.at, 58.0):
				sheep.push += (sheep.at - dog.at).normalized() * 190.0
	var hum := 2.0 if combo("koro") else 1.0
	for i in range(souls.size() - 1, -1, -1):
		var soul := souls[i]
		soul.left -= delta
		soul.wait -= delta
		var mark := _nearest(soul.at, 130.0)
		var goal: Vector2 = mark.at if mark != null and mark.at.distance_to(me) < 110.0 else me + Vector2.from_angle(i * 1.3 + clock) * 26.0
		soul.at = (soul.at as Vector2).move_toward(goal, 95.0 * delta)
		if mark != null and mark.at.distance_to(soul.at) < 16.0 and soul.wait <= 0.0:
			soul.wait = 0.4
			_hurt(mark, 2.6 * _force() * hum)
		if soul.left <= 0.0:
			fx.burst(_on(soul.at), C_GHOST, 6)
			souls.remove_at(i)
	# Kumandayla ya da tepkimeyle gelen süreli koyun, vakti dolunca patlar.
	for i in range(loyal.size() - 1, -1, -1):
		if loyal[i].has("left"):
			loyal[i].left -= delta
			if loyal[i].left <= 0.0:
				var gone_at: Vector2 = loyal[i].at
				loyal.remove_at(i)
				_boom(gone_at, 40.0 * _wide(), 3.5 * _force(), Huy.HUYS.virus.tint)
	for i in loyal.size():
		var friend := loyal[i]
		friend.wait -= delta
		var spot_at := trail[mini(trail.size() - 1, 3 + i * 3)] if not trail.is_empty() else me
		friend.at = (friend.at as Vector2).lerp(spot_at, 1.0 - exp(-7.0 * delta))
		if friend.wait <= 0.0:
			for sheep in _near(friend.at, 11.0):
				friend.wait = 0.45
				sheep.push += (sheep.at - friend.at).normalized() * 130.0
				_hurt(sheep, float(friend.get("hit", 2.0)) * _force() * hum)
				break


# ---------------------------------------------------------------- kırıntı ve kart

func _drop_crumb(at: Vector2, amount: int) -> void:
	if _event_id() == "sis":
		amount *= 2
	if crumbs.size() >= MOST_CRUMBS:
		crumbs[randi() % crumbs.size()].xp += amount
		return
	crumbs.append({"at": at, "xp": amount, "drawn": false, "speed": 40.0})


func _step_crumbs(delta: float) -> void:
	var far := _pull()
	var all := rule("miknatis")
	for i in range(crumbs.size() - 1, -1, -1):
		var crumb := crumbs[i]
		var gap: float = (crumb.at as Vector2).distance_to(me)
		if gap < far:
			crumb.drawn = true
		if crumb.drawn:
			crumb.speed += 620.0 * delta
			crumb.at = (crumb.at as Vector2).move_toward(me, crumb.speed * delta)
		elif all:
			crumb.at = (crumb.at as Vector2).move_toward(me, 46.0 * rule_power() * delta)
		if gap < 11.0:
			crumbs.remove_at(i)
			_gather(crumb.xp)
		elif gap > 700.0:
			crumbs.remove_at(i)


## Yerdeki eşyayı alma.
func _step_gifts(delta: float) -> void:
	wipe = maxf(0.0, wipe - delta * 2.5)
	for i in range(gifts.size() - 1, -1, -1):
		var gift := gifts[i]
		gift.age += delta
		var gap: float = (gift.at as Vector2).distance_to(me)
		if gap > 800.0:
			gifts.remove_at(i)
		if gap > 17.0:
			continue
		gifts.remove_at(i)
		play("al", 1.1)
		match gift.kind:
			"sandik":
				picks += 1
				job("sandik")
				night_pay += pay(_on(me), _worth(6.0), true)
			"corba":
				hp = minf(_most_hp(), hp + _most_hp() * 0.35)
				fx.word(_on(me) + Vector2(0, -26), "ÇORBA", RetroUI.ACCENT_GREEN, 12)
			"miknatis":
				for crumb in crumbs:
					crumb.drawn = true
				fx.word(_on(me) + Vector2(0, -26), "HEPSİ BENİM", C_CRUMB[0], 12)
			"tus":
				note("tus", _on(me))
				job("tus")
				shout("DEL", RetroUI.ACCENT_RED)
				play("patla", 0.6)
				jolt(7.0, 0.4)
				wipe = 1.0
				for sheep in herd.duplicate():
					if sheep.at.distance_to(me) < 330.0:
						_hurt(sheep, 40.0 * _force() if sheep == boss else 9999.0)
		if picks > 0 and hand.is_empty():
			_deal()
			return


func _gather(amount: int) -> void:
	xp += amount * (1.0 + up("bilgi")) * (1.0 + 0.15 * _perk("kitap"))
	gathered += 1
	play("para", 1.5, 40, -3.0)
	if combo("yatirim") and gathered % 25 == 0:
		night_pay += pay(_on(me) + Vector2(0, -20), _worth(3.0), true)
	if baki("istif") and gathered % 30 == 0 and layers < 5:
		layers += 1
		fx.word(_on(me) + Vector2(0, -26), "+1 KAT YÜN", C_WOOL, 10)
	while xp >= _xp_need():
		xp -= _xp_need()
		level += 1
		picks += 1
		chances += 1
		job("seviye", level)
	if picks > 0 and hand.is_empty() and hp > 0.0:
		_deal()


## Üç kart açar; hazır kaynaşma ve evrim ilk sıradadır, en az bir düz kart kalır.
## again: [F] ile yenileme; pazarlık zarı yeniden atılmaz, masadaki pazarlık durur.
func _deal(again := false) -> void:
	# Kovalarken kart açılmaz, birikir; silah dönünce açılır.
	if hirsiz.on() or hirsiz.owes():
		return
	picks -= 1
	hand_age = 0.0
	hand.clear()
	var pool: Array[Dictionary] = []
	for key: String in ARMS:
		var rank := _arm(key)
		var data: Dictionary = ARMS[key]
		if rank >= ARM_MOST and key not in evolved and _perk(data.mate) > 0:
			hand.append({"what": "evo", "id": key, "name": data.evo, "text": data.evo_text, "tag": "EVRİM"})
		elif rank > 0 and rank < ARM_MOST:
			pool.append({"what": "arm", "id": key, "name": data.name, "text": data.text, "tag": "SEVİYE %d" % (rank + 1), "odds": 1.6})
		elif rank == 0 and arms.size() < SLOTS:
			pool.append({"what": "arm", "id": key, "name": data.name, "text": data.text, "tag": "YENİ SİLAH", "odds": 1.2})
	for key: String in PERKS:
		var rank := _perk(key)
		if rank < ARM_MOST and (rank > 0 or perks.size() < SLOTS):
			var data: Dictionary = PERKS[key]
			pool.append({"what": "perk", "id": key, "name": data.name, "text": data.text, "tag": "SEVİYE %d" % (rank + 1) if rank > 0 else "YENİ GÜÇ", "odds": 0.9})
	for key: String in arms:
		if not ARMS.has(key) and arms[key] < ARM_MOST:
			var data := _gun(key)
			pool.append({"what": "arm", "id": key, "name": data.name, "text": data.text, "tag": "SEVİYE %d" % (arms[key] + 1), "odds": 1.6})
	var ready := huy.offers()
	hand = ready.filter(func(card: Dictionary) -> bool: return card.tag == "SON KAYNAŞMA") + hand + ready.filter(func(card: Dictionary) -> bool: return card.tag != "SON KAYNAŞMA")
	while hand.size() > (3 if pool.is_empty() else 2):
		hand.pop_back()
	while hand.size() < 3 and not pool.is_empty():
		var sum := 0.0
		for card in pool:
			sum += card.odds
		var at := randf() * sum
		for i in pool.size():
			at -= pool[i].odds
			if at <= 0.0 or i == pool.size() - 1:
				hand.append(pool[i])
				pool.remove_at(i)
				break
	while hand.size() < 3:
		hand.append({"what": "food", "id": "", "name": "SOĞUK ÇORBA", "text": "Canının üçte biri dolar, biraz da yama gelir.", "tag": "İKRAM"})
	if not again:
		bargain = _offer_deal()
	if not bargain.is_empty():
		hand.append(bargain)
	play("sihir", 1.2)


## Seviye başına bir zar. Pazarlık alınınca bekleyen zarlar silinir: aynı kart yağmurunda ikincisi gelmez.
func _offer_deal() -> Dictionary:
	if chances <= 0:
		return {}
	chances -= 1
	if not has_up("pazarlik") or randf() >= DEAL_ODDS:
		return {}
	var left := DEALS.filter(func(deal: Dictionary) -> bool: return deal.id not in deals)
	if left.is_empty():
		return {}
	var deal: Dictionary = left.pick_random()
	return {"what": "deal", "id": deal.id, "name": deal.name, "text": deal.text, "bad": "" if combo("pesin") and free_deal else deal.bad, "tag": "PAZARLIK"}


func _step_hand(delta: float) -> void:
	hand_age += delta
	var choice := pad.digit - 1
	if rolls > 0 and hand_age > 0.25 and (pad.fill or pad.tap and ROLL_AREA.has_point(pad.aim)):
		rolls -= 1
		picks += 1
		play("ret", 1.2)
		_deal(true)
		return
	if pad.tap and hand_age > 0.25:
		for i in hand.size():
			if _card_rect(i).has_point(pad.aim):
				choice = i
	if choice >= 0 and choice < hand.size():
		_take(hand[choice])


func _take(card: Dictionary) -> void:
	hand.clear()
	play("al")
	fx.ring(_on(me), RetroUI.ACCENT_AMBER, 60.0, 0.4)
	safe = maxf(safe, 0.6)
	match card.what:
		"arm":
			arms[card.id] = _arm(card.id) + 1
			if arms[card.id] == Huy.WAKE and ARMS.has(card.id) and picks == 0:
				var woke: Dictionary = Huy.HUYS[Huy.OF_ARM[card.id]]
				shout("%s: %s UYANDI" % [card.name, woke.name], woke.tint)
		"evo":
			evolved.append(card.id)
			note("evrim_" + str(card.id), _on(me))
			job("evrim")
			shout(card.name, RetroUI.ACCENT_AMBER)
			play("buyuk_surum")
			jolt(4.0)
		"mix":
			huy.fuse(card.a, card.b, card.id)
		"perk":
			perks[card.id] = _perk(card.id) + 1
			if card.id == "kalp":
				hp = minf(_most_hp(), hp + _most_hp() * 0.5)
		"food":
			hp = minf(_most_hp(), hp + _most_hp() * 0.34)
			night_pay += pay(_on(me), _worth(5.0), true)
		"deal":
			_take_deal(card)
	huy.refresh()
	if picks > 0:
		_deal()


func _take_deal(card: Dictionary) -> void:
	var free: bool = str(card.bad).is_empty()
	free_deal = false
	chances = 0
	deals.append(card.id)
	match card.id:
		"kartlar":
			picks += 2
			if not free:
				for i in 4:
					_spawn("inek", _edge(randf() * TAU))
		"ikikat":
			if free:
				perks["kalp"] = _perk("kalp") + 5
		"servet":
			if free:
				perks["bot"] = _perk("bot") + 3
	hp = minf(hp, _most_hp())
	_say(me + Vector2(0, -40), "HAYIRLI OLSUN.", 1.4)


## Silahın satırı: kartla gelen ya da kaynaşmış.
func _gun(key: String) -> Dictionary:
	return ARMS[key] if ARMS.has(key) else (Huy.MIXES[key] if Huy.MIXES.has(key) else Huy.LASTS[key])


## F2'nin hazır elleri: kaynaşmış silah, "kart" (kaynaşma kartı hazır) ya da "tepki" (dört huy uyanık).
func demo(what: String) -> void:
	hirsiz.leave()
	hand.clear()
	picks = 0
	time = maxf(time, 34.0) if what != "hirsiz" else 34.0
	safe = 3.0
	match what:
		"kart":
			arms = {"bicak": 3, "makas": 3, "yun": 3, "menu": 2}
			picks = 1
		"tepki":
			arms = {"bicak": 2, "makas": 2, "yun": 2, "menu": 2}
		"hirsiz":
			arms = {"bicak": 2, "makas": 3, "kirkma": 2, "yun": 2}
		_:
			arms = {what: 3}
			note(what if Huy.LASTS.has(what) else "kay_" + what)
	evolved.clear()
	huy.refresh()
	for i in 34:
		_spawn(["koyun", "koyun", "pembe", "kopya", "inek"][i % 5], me + Vector2.from_angle(i * 2.4) * randf_range(130, 300))
	if picks > 0:
		_deal()
	if what == "hirsiz":
		event = -1
		rod = {}
		hirsiz.fever.clear()
		hirsiz.come()


func _card_rect(i: int) -> Rect2:
	var many := hand.size()
	var wide := 146.0 if many <= 3 else 136.0
	var gap := 10.0
	var left := 320.0 - (many * wide + (many - 1) * gap) * 0.5
	var rise := clampf(1.0 - hand_age * 5.0 + i * 0.25, 0.0, 1.0)
	return Rect2(left + i * (wide + gap), 108.0 + rise * rise * 160.0, wide, 158.0)


# ---------------------------------------------------------------- robot

## w3_kat_test sim W3_IZ=1: gecenin özeti.
func trace() -> String:
	return "gece %d  %.0f sn  sv %d  can %.0f  silah %s  evrim %s  sürü %d" % [night, time, level, hp, arms, evolved, herd.size()]

func bot(delta: float) -> void:
	pad.move = Vector2.ZERO
	if rest > 0.0:
		return
	if not hand.is_empty():
		if hand_age > 0.5:
			var best := 0
			var top := -1.0
			for i in hand.size():
				var want := randf()
				match hand[i].what:
					"evo":
						want = 9.0
					"mix":
						want = 8.0
					"arm":
						want += 1.0 + 0.5 * _arm(hand[i].id)
						if _arm(hand[i].id) in [1, 2]:
							want += 0.6
					"perk":
						for key in arms:
							if ARMS.has(key) and ARMS[key].mate == hand[i].id and _perk(hand[i].id) == 0:
								want += 1.2 + 0.4 * arms[key]
				if want > top:
					top = want
					best = i
			pad.digit = best + 1
		return
	_bot_wait -= delta
	if _bot_wait <= 0.0:
		_bot_wait = randf_range(1.5, 3.5)
		_bot_turn = -_bot_turn if randf() < 0.4 else _bot_turn
	var push := Vector2.ZERO
	var closest := 999.0
	for sheep in herd:
		if sheep.bite <= 0.0:
			continue
		var off := me - sheep.at
		var gap := off.length()
		closest = minf(closest, gap)
		if gap < 105.0:
			push += off / maxf(gap, 1.0) * pow(1.0 - gap / 105.0, 1.5) * (3.0 if sheep == boss else 1.0)
	for shot in wool_shots:
		var off: Vector2 = me - shot.at
		if off.length() < 50.0:
			push += off.normalized() * 0.8
	for drop in drops:
		if drop.kind == "yun" and me.distance_to(drop.at) < 40.0:
			push += (me - drop.at).normalized() * 1.5
	if hirsiz.on():
		# Hırsızı silah menzilinde tut.
		var chase: Vector2 = hirsiz.thief.at - me
		push += chase.normalized() * (0.55 if chase.length() > 60.0 else 0.0)
	var goal := push * 1.7 + push.orthogonal() * 0.6 * _bot_turn
	var near := 170.0
	var bait := Vector2.ZERO
	for crumb in crumbs:
		var gap: float = (crumb.at as Vector2).distance_to(me)
		if gap < near:
			near = gap
			bait = (crumb.at - me).normalized()
	for gift in gifts:
		var gap: float = (gift.at as Vector2).distance_to(me)
		if gap < 260.0:
			bait = (gift.at - me).normalized()
	goal += bait * 0.75
	pad.move = goal.limit_length(1.0) if goal.length() > 0.12 else Vector2.ZERO
	pad.dash = closest < 24.0 and randf() < delta * 5.0
	pad.alt = closest < 30.0 and hp < _most_hp() * 0.5
	var mark: Sheep = hirsiz.thief if hirsiz.on() else _nearest(me, 240.0)
	if mark != null:
		pad.aim = pad.aim.move_toward(_on(mark.at), 500.0 * delta)


# ---------------------------------------------------------------- çizim: çayır

func _draw() -> void:
	_draw_ground()
	_draw_marks()
	if _arm("yun") > 0 and costume <= 0.0:
		_draw_wool()
	huy.draw_low()
	hirsiz.draw_low()
	_draw_bodies()
	_draw_arms()
	huy.draw_high()
	hirsiz.draw_high()
	_draw_sky()
	hirsiz.draw_light()
	_draw_talks()
	if rest > 0.0:
		_draw_rest()
	else:
		_draw_hud()
		if huy.show_left > 0.0:
			huy.draw_show()
		elif not hand.is_empty():
			_draw_hand()


func _hash(x: int, y: int) -> int:
	return absi((x * 73856093) ^ (y * 19349663) ^ 0x5f3a)


func _draw_ground() -> void:
	draw_rect(Rect2(-12, -12, 664, 384), C_GRASS_A)
	var low := Vector2i(((cam - Vector2(340, 210)) / TILE).floor())
	for y in range(low.y, low.y + 9):
		for x in range(low.x, low.x + 14):
			var spot_at := _on(Vector2(x, y) * TILE)
			var code := _hash(x, y)
			if (x + y) % 2 == 0:
				draw_rect(Rect2(spot_at, Vector2(TILE, TILE)), C_GRASS_B)
			for i in 4:
				var tuft := spot_at + Vector2((code >> (i * 3)) % 50, (code >> (i * 4 + 2)) % 50)
				var tint := C_TUFT if i % 2 == 0 else C_TUFT_LIT
				var sway := sin(clock * 1.6 + x + i) * 1.0
				draw_line(tuft, tuft + Vector2(-2 + sway, -5), tint, 1.0)
				draw_line(tuft, tuft + Vector2(sway, -7), tint, 1.0)
				draw_line(tuft, tuft + Vector2(3 + sway, -4), tint, 1.0)
			if code % 5 == 0:
				var bloom := spot_at + Vector2(code % 40 + 6, (code >> 5) % 40 + 6)
				var tint: Color = [C_YARN, RetroUI.ACCENT_AMBER, C_WOOL, C_CRUMB[0]][(code >> 7) % 4]
				draw_rect(Rect2(bloom + Vector2(-2, 0), Vector2(5, 1)), tint)
				draw_rect(Rect2(bloom + Vector2(0, -2), Vector2(1, 5)), tint)
				draw_rect(Rect2(bloom, Vector2(1, 1)), RetroUI.INK_BLACK)
	# Büyük süsler: seyrek.
	for y in range(low.y - 1, low.y + 10):
		for x in range(low.x - 1, low.x + 15):
			var code := _hash(x + 991, y - 313)
			if code % 17 == 0:
				_draw_prop(code >> 4, _on(Vector2(x, y) * TILE + Vector2(28, 40)))


func _draw_prop(code: int, at: Vector2) -> void:
	_shade(at, 17.0)
	match code % 6:
		0:
			# Mezar taşı.
			draw_circle(at + Vector2(0, -17), 10.5, RetroUI.INK_BLACK)
			draw_rect(Rect2(at + Vector2(-10.5, -17), Vector2(21, 18)), RetroUI.INK_BLACK)
			draw_circle(at + Vector2(0, -17), 9.0, Color("8a8ca6"))
			draw_rect(Rect2(at + Vector2(-9, -17), Vector2(18, 17)), Color("8a8ca6"))
			draw_rect(Rect2(at + Vector2(5, -19), Vector2(4, 19)), Color("666a88"))
			stamp("koyun", 6, at + Vector2(-1, -13), 0.32, Color(0.4, 0.4, 0.55))
			draw_rect(Rect2(at + Vector2(-6, -6), Vector2(10, 1)), Color("4a4c66"))
			draw_rect(Rect2(at + Vector2(-5, -3), Vector2(8, 1)), Color("4a4c66"))
		1:
			# Saman balyası.
			box(Rect2(at + Vector2(-17, -20), Vector2(34, 20)), Color("c79a45"))
			draw_rect(Rect2(at + Vector2(-17, -20), Vector2(34, 5)), Color("e8c263"))
			for i in 6:
				draw_line(at + Vector2(-15 + i * 6, -14), at + Vector2(-13 + i * 6, -3), Color("9a7230"), 1.0)
			draw_rect(Rect2(at + Vector2(-8, -20), Vector2(2, 20)), RetroUI.WOOD)
			draw_rect(Rect2(at + Vector2(7, -20), Vector2(2, 20)), RetroUI.WOOD)
		2:
			# Çit.
			for i in 3:
				box(Rect2(at + Vector2(-26 + i * 24, -22), Vector2(5, 22)), RetroUI.WOOD)
			for k: float in [-17.0, -9.0]:
				box(Rect2(at + Vector2(-29, k), Vector2(60, 4)), RetroUI.WOOD.lightened(0.12), 1.0)
		3:
			# Kütük.
			box(Rect2(at + Vector2(-9, -12), Vector2(18, 12)), RetroUI.WOOD.darkened(0.2))
			draw_circle(at + Vector2(0, -12), 10.0, RetroUI.INK_BLACK)
			draw_circle(at + Vector2(0, -12), 8.6, RetroUI.CARDBOARD)
			draw_arc(at + Vector2(0, -12), 5.5, 0, TAU, 14, RetroUI.WOOD, 1.0)
			draw_arc(at + Vector2(0, -12), 2.5, 0, TAU, 10, RetroUI.WOOD, 1.0)
		4:
			# Tabela.
			box(Rect2(at + Vector2(-2, -18), Vector2(4, 18)), RetroUI.WOOD.darkened(0.2))
			box(Rect2(at + Vector2(-25, -31), Vector2(50, 14)), RetroUI.WOOD)
			draw_string(THIN, at + Vector2(-24, -21), ["OTLAMA!", "KIRKIM 5 DK", "ÇIKIŞ YOK", "AHIR KAPALI"][(code >> 5) % 4], HORIZONTAL_ALIGNMENT_CENTER, 48, 7, RetroUI.PANEL_BEIGE)
		_:
			# Çalı.
			for part: Vector3 in [Vector3(-9, -7, 9), Vector3(8, -7, 10), Vector3(0, -13, 10)]:
				draw_circle(at + Vector2(part.x, part.y), part.z + 1.5, RetroUI.INK_BLACK)
			for part: Vector3 in [Vector3(-9, -7, 9), Vector3(8, -7, 10), Vector3(0, -13, 10)]:
				draw_circle(at + Vector2(part.x, part.y), part.z, C_TUFT)
				draw_circle(at + Vector2(part.x - 2, part.y - 3), part.z * 0.55, C_TUFT_LIT)


func _shade(at: Vector2, wide: float, strong := 0.32) -> void:
	if wide < 1.0:
		return
	var spots := PackedVector2Array()
	for i in 12:
		spots.append(at + Vector2.from_angle(i * TAU / 12.0) * Vector2(wide, wide * 0.32))
	draw_colored_polygon(spots, Color(0.03, 0.02, 0.1, strong))


func _draw_marks() -> void:
	if _event_id() == "tren":
		for sheep in herd:
			if sheep.train and sheep.state == 1:
				var a := _on(sheep.at - sheep.way * 60.0)
				var b := _on(sheep.at + sheep.way * 700.0)
				var side := sheep.way.orthogonal() * 7.0
				draw_line(a + side, b + side, Color(0.1, 0.06, 0.12, 0.5), 2.0)
				draw_line(a - side, b - side, Color(0.1, 0.06, 0.12, 0.5), 2.0)
				for i in 30:
					var tie := a + (b - a) * (i / 30.0)
					draw_line(tie + side * 1.5, tie - side * 1.5, Color(0.35, 0.22, 0.2, 0.45), 3.0)
	if boss != null and boss.state == 1:
		var a := _on(boss.at)
		var way := (me - boss.at).normalized()
		draw_line(a, a + way * 230.0, Color(RetroUI.ACCENT_RED, 0.25 + 0.2 * sin(clock * 24.0)), 40.0)
	for drop in drops:
		var at := _on(drop.at)
		var k: float = drop.t
		_shade(at, float(drop.r) * (0.4 + 0.6 * k), 0.5)
		if drop.kind == "yun":
			draw_arc(at, float(drop.r), 0, TAU, 24, Color(RetroUI.ACCENT_RED, 0.7), 1.0)
	for mine in mines:
		var at := _on(mine.at)
		var size := 1.35 if not mine.small else 0.95
		_shade(at + Vector2(0, 5), 9.0 * size)
		stamp("hata", 0, at, size, Color.WHITE if int(clock * 6.0 + mine.age) % 2 == 0 else Color(1.0, 0.6, 0.6))
	for gift in gifts:
		_draw_gift(gift)
	for crumb in crumbs:
		var at := _on(crumb.at)
		if at.x < -8 or at.x > 648 or at.y < 10 or at.y > 368:
			continue
		var amount: int = crumb.xp
		var tint := C_CRUMB[0 if amount < 3 else (1 if amount < 8 else 2)]
		var size := 2.6 if amount < 3 else (3.4 if amount < 8 else 4.4)
		at.y += sin(clock * 5.0 + at.x) * 1.0
		draw_colored_polygon(PackedVector2Array([at + Vector2(0, -size - 1.5), at + Vector2(size + 1.5, 0), at + Vector2(0, size + 1.5), at + Vector2(-size - 1.5, 0)]), RetroUI.INK_BLACK)
		draw_colored_polygon(PackedVector2Array([at + Vector2(0, -size), at + Vector2(size, 0), at + Vector2(0, size), at + Vector2(-size, 0)]), tint)
		draw_rect(Rect2(at + Vector2(-1, -1.5), Vector2(1, 1)), Color.WHITE)


func _draw_gift(gift: Dictionary) -> void:
	var at := _on(gift.at)
	_shade(at + Vector2(0, 9), 12.0)
	draw_circle(at, 17.0 + sin(clock * 5.0) * 2.0, Color(RetroUI.ACCENT_AMBER, 0.18))
	at.y -= 3.0 + sin(clock * 4.0) * 2.0
	match gift.kind:
		"sandik":
			box(Rect2(at + Vector2(-11, -4), Vector2(22, 12)), RetroUI.WOOD)
			box(Rect2(at + Vector2(-12, -10), Vector2(24, 7)), RetroUI.WOOD.lightened(0.2))
			draw_rect(Rect2(at + Vector2(-3, -5), Vector2(6, 6)), RetroUI.ACCENT_AMBER)
			for x: float in [-9.0, 6.0]:
				draw_rect(Rect2(at + Vector2(x, -10), Vector2(3, 18)), RetroUI.ACCENT_AMBER.darkened(0.3))
		"corba":
			draw_circle(at, 9.5, RetroUI.INK_BLACK)
			draw_circle(at, 8.0, C_STEEL)
			draw_circle(at, 5.5, Color("c98a34"))
		"miknatis":
			stamp("miknatis", int(clock * 8.0) % 4, at, 0.42)
		_:
			box(Rect2(at + Vector2(-12, -9), Vector2(24, 18)), Color("b9b2a4"))
			draw_rect(Rect2(at + Vector2(-9, -8), Vector2(18, 13)), RetroUI.PANEL_BEIGE)
			text(at + Vector2(0, 3), "DEL", 9, RetroUI.PEN_RED, true, 0)
	# Ekran dışındaysa kenarda ok.
	if at.x < 0 or at.x > 640 or at.y < 24 or at.y > 360:
		var edge := Vector2(clampf(at.x, 16, 624), clampf(at.y, 62, 320))
		draw_circle(edge, 5.0, RetroUI.INK_BLACK)
		draw_circle(edge, 3.6, RetroUI.ACCENT_AMBER)
		draw_line(edge, edge + (at - edge).normalized() * 10.0, RetroUI.ACCENT_AMBER, 2.0)


func _draw_wool() -> void:
	var at := _on(me)
	var far := _wool_reach()
	var super_arm := "yun" in evolved
	var tint := C_WOOL if not super_arm else Color("6a4ab8")
	draw_circle(at, far, Color(tint, 0.10 if not super_arm else 0.28))
	for i in 18:
		var a := i * TAU / 18.0 + clock * (1.4 if i % 2 == 0 else 1.9)
		var wide := far * (0.72 + 0.24 * sin(i * 2.7 + clock * 2.0))
		var puff := at + Vector2.from_angle(a) * wide
		draw_circle(puff, 5.0 + i % 3 * 1.5, Color(tint, 0.35))
		draw_circle(puff + Vector2(-1, -2), 2.5, Color(1, 1, 1, 0.4))
	draw_arc(at, far, clock * 2.0, clock * 2.0 + 4.6, 30, Color(tint, 0.5), 1.5)


# ---------------------------------------------------------------- çizim: canlılar

func _draw_bodies() -> void:
	var order: Array[Dictionary] = [{"y": me.y, "what": 1, "item": null}]
	for sheep in herd:
		var at := _on(sheep.at)
		if at.x > -50 and at.x < 690 and at.y > -20 and at.y < 420:
			order.append({"y": sheep.at.y, "what": 0, "item": sheep})
	for dog in dogs:
		order.append({"y": dog.at.y, "what": 2, "item": dog})
	for soul in souls:
		order.append({"y": soul.at.y, "what": 3, "item": soul})
	for friend in loyal:
		order.append({"y": friend.at.y, "what": 4, "item": friend})
	for ball in balls:
		order.append({"y": ball.at.y, "what": 5, "item": ball})
	order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.y < b.y)
	for entry in order:
		match entry.what:
			0:
				_draw_sheep(entry.item)
			1:
				_draw_me()
			2:
				_draw_dog(entry.item)
			3:
				var at := _on(entry.item.at) + Vector2(0, -6 + sin(clock * 4.0) * 3.0)
				stamp("koyun", int(clock * 6.0) % 6, at, 0.6, C_GHOST)
				draw_arc(at + Vector2(0, -15), 6.0, 0, TAU, 12, Color(RetroUI.ACCENT_AMBER, 0.8), 1.5)
			4:
				var friend: Dictionary = entry.item
				var at := _on(friend.at)
				_shade(at + Vector2(0, 9), 13.0)
				stamp(friend.sheet, int(clock * 9.0) % 6, at + Vector2(0, -absf(sin(clock * 7.0 + at.x * 0.1)) * 4.0), 0.55, Color.WHITE, 0.0, friend.at.x > me.x)
				draw_rect(Rect2(at + Vector2(-7, -15), Vector2(14, 3)), Color("d8343c") if not friend.has("left") else Huy.HUYS.cereyan.tint)
				if friend.has("left") and friend.left < 1.5 and int(clock * 12.0) % 2 == 0:
					draw_circle(at, 12.0, Color(1, 0.4, 0.3, 0.4))
				if combo("koro") and int(clock * 3.0 + at.x) % 3 == 0:
					text(at + Vector2(6, -20), "LA", 8, C_CRUMB[0])
			5:
				var ball: Dictionary = entry.item
				_draw_yarn(_on(ball.at), ball.r, ball.spin, C_YARN if ball.big else C_WOOL, ball.sheet)


func _draw_yarn(at: Vector2, wide: float, spin: float, tint: Color, sheet: String) -> void:
	_shade(at + Vector2(0, wide * 0.8), wide)
	draw_circle(at, wide + 1.8, RetroUI.INK_BLACK)
	draw_circle(at, wide, tint)
	draw_circle(at + Vector2(wide * 0.22, wide * 0.25), wide * 0.72, tint.darkened(0.16))
	draw_circle(at - Vector2(wide * 0.12, wide * 0.15), wide * 0.7, tint)
	for i in 5:
		var a := spin + i * 1.26
		draw_arc(at + Vector2.from_angle(a) * wide * 0.35, wide * 0.6, a - 0.9, a + 0.9, 9, tint.darkened(0.35), maxf(1.0, wide * 0.05))
	if sheet != "":
		stamp(sheet, 6, at, wide / 26.0, Color(1, 1, 1, 0.85), spin)
	elif wide > 30.0:
		for i in 3:
			draw_circle(at + Vector2.from_angle(spin * 0.4 + i * 2.2) * wide * 0.5, wide * 0.13, tint.darkened(0.25))
	draw_arc(at, wide * 0.8, -2.5, -1.3, 8, Color(1, 1, 1, 0.55), 2.0)


func _draw_sheep(sheep: Sheep) -> void:
	var at := _on(sheep.at)
	var size := sheep.size * sheep.grown
	_shade(at + Vector2(0, 17.0 * size), 21.0 * size, 0.34 if sheep.lift <= 0.0 else 0.2)
	if sheep.fight > 0.0 and sheep.rival != null:
		if sheep.at.x < sheep.rival.at.x:
			_draw_brawl(sheep, at + Vector2(6, 0), size)
		return
	var tint := Color.WHITE
	if sheep.kind == "kara":
		tint = C_BLACK_SHEEP
	elif sheep.kind == "hirsiz":
		tint = Color(0.62, 0.62, 0.78)
	elif sheep.kind == "kopya":
		tint = Color(0.8, 0.9, 1.0)
	if sheep.ghost:
		tint = C_GHOST
	if sheep.mark != "":
		tint *= huy.tint_of(sheep)
	if sheep.sick > 0.0:
		tint = C_SICK.lerp(Color.WHITE, 0.25)
	if sheep.flash > 0.0:
		tint = tint.lerp(Color(2.4, 2.2, 2.2, tint.a), sheep.flash * 0.75)
	var counted := _event_id() == "sayim" and sheep != boss
	var frozen := counted or sheep.frozen > 0.0
	var frame := 0 if frozen else int(sheep.age * sheep.speed * 0.2) % 6
	var hop := 0.0 if frozen or sheep.sleep else absf(sin(sheep.age * 6.0)) * 2.0
	var spot_at := at + Vector2(0, -hop - sheep.lift)
	var flip := sheep.way.x < 0.0
	var turn := sin(sheep.age * 4.0) * 0.5 if sheep.lift > 0.0 else 0.0
	if sheep.kind == "kel":
		_draw_bald(spot_at, size, flip, frame)
		return
	stamp(sheep.sheet, frame, spot_at, size, tint, turn, flip)
	if sheep.mark != "" or sheep.frozen > 0.0:
		huy.draw_mark(sheep, spot_at, size)
	var side := -1.0 if flip else 1.0
	# Kızgın kaş: intikam yeminli.
	if sheep.kind in ["koyun", "pembe", "kara"] and size > 0.5 and not frozen and not sheep.sleep:
		var brow := spot_at + Vector2(side * 11.0, -9.0) * size
		draw_line(brow + Vector2(-side * 4, -3) * size, brow + Vector2(side * 4, 1) * size, RetroUI.INK_BLACK, 2.0)
	if sheep.kind == "kopya":
		stamp("dosya", 4, spot_at + Vector2(-side * 3, -2), 0.26, Color(0.7, 0.9, 1.0, 0.9))
	if sheep.kind == "altin" and int(sheep.age * 6.0) % 3 == 0:
		var glint := spot_at + Vector2.from_angle(sheep.age * 3.0) * 13.0
		draw_rect(Rect2(glint - Vector2(2, 0.5), Vector2(4, 1)), Color.WHITE)
		draw_rect(Rect2(glint - Vector2(0.5, 2), Vector2(1, 4)), Color.WHITE)
	if sheep.kind == "kizgin":
		text(spot_at + Vector2(0, -28), "KIZGIN KEL", 8, RetroUI.ACCENT_RED)
	if sheep.kind == "inek" and _event_id() == "miting":
		box(Rect2(spot_at + Vector2(-20, -44), Vector2(40, 12)), RetroUI.PANEL_BEIGE, 1.0)
		draw_line(spot_at + Vector2(0, -32), spot_at + Vector2(0, -18), RetroUI.WOOD, 2.0)
		draw_string(THIN, spot_at + Vector2(-19, -35), "OTLAK HAKTIR", HORIZONTAL_ALIGNMENT_CENTER, 38, 6, RetroUI.TEXT_DARK)
	if sheep == hirsiz.thief:
		hirsiz.draw_thief(spot_at, size, side)
	if sheep.kind == "koc":
		_draw_horns(sheep, spot_at, size, side)
	if sheep.train and sheep.state == 1:
		box(Rect2(spot_at + Vector2(-6, -26), Vector2(8, 11)), RetroUI.HEADER_DARK)
		for i in 3:
			draw_circle(spot_at + Vector2(-2, -30) - sheep.way * i * 9.0 + Vector2(0, -i * 4), 3.0 + i * 1.6, Color(0.9, 0.88, 0.95, 0.6 - i * 0.15))
	if counted:
		text(spot_at + Vector2(0, -14), str(int(sheep.age * 7.0) % 99), 8, C_CRUMB[0])
	elif sheep.sleep:
		text(spot_at + Vector2(8, -14 - fmod(clock * 6.0, 6.0)), "z", 9, W3Forms.tint("uyku"))
	if sheep != boss and sheep.full > 6.0 * _hard() and sheep.hp < sheep.full:
		gauge(Rect2(at.x - 12, at.y - 24 * size - 6, 24, 2), sheep.hp / sheep.full, RetroUI.ACCENT_RED)


func _draw_horns(ram: Sheep, at: Vector2, size: float, side: float) -> void:
	var head := at + Vector2(side * 12.0, -8.0) * size
	for k: float in [-1.0, 1.0]:
		var root := head + Vector2(k * 5.0 - side * 2.0, -5.0) * size
		for line: float in [5.0, 3.0]:
			var tint := RetroUI.INK_BLACK if line > 4.0 else C_HORN
			draw_arc(root + Vector2(k * 3.0, 4.0) * size, 4.6 * size, -PI * 0.5 - k * 1.7, -PI * 0.5 + k * 2.4, 16, tint, (line + 0.6) * size * 0.8)
	if ram.state == 1:
		for i in 3:
			var steam := head + Vector2(side * (10.0 + i * 6.0), 6.0 + sin(clock * 20.0 + i) * 2.0) * size * 0.7
			draw_circle(steam, 4.0 - i, Color(1, 1, 1, 0.7 - i * 0.2))
	draw_rect(Rect2(head + Vector2(side * 1.0 - 3.0, -3.0) * size * 0.8, Vector2(3, 3) * size * 0.6), RetroUI.ACCENT_RED)


func _draw_bald(at: Vector2, size: float, flip: bool, frame: int) -> void:
	# Kel koyun: pembe gövde, titreyen bacaklar, kareli don.
	var side := -1.0 if flip else 1.0
	for i in 4:
		var leg := at + Vector2(-9 + i * 5.5, 5) * size * 1.4
		draw_line(leg, leg + Vector2(sin(clock * 22.0 + i * 1.6 + frame) * 2.0, 7), RetroUI.INK_BLACK, 2.0)
	var body := Rect2(at + Vector2(-13, -7) * size * 1.4, Vector2(25, 13) * size * 1.4)
	box(body, Color("f2b8a8"))
	draw_rect(Rect2(body.position + Vector2(0 if not flip else body.size.x * 0.55, 0), Vector2(body.size.x * 0.45, body.size.y)), C_WOOL)
	for i in 3:
		draw_circle(body.position + Vector2((2.5 + i * 3.6) if not flip else body.size.x * 0.55 + 2.0 + i * 3.6, 4 + i % 2 * 4), 1.2, RetroUI.ACCENT_RED)
	var head := at + Vector2(side * 13.0, -8.0) * size * 1.4
	draw_circle(head, 5.6, RetroUI.INK_BLACK)
	draw_circle(head, 4.3, Color("6f8fd8"))
	draw_circle(head + Vector2(side * 1.6, -1), 1.8, Color.WHITE)
	draw_rect(Rect2(head + Vector2(side * 2.0 - 0.5, -1.5), Vector2(1.4, 1.4)), RetroUI.INK_BLACK)
	if int(clock * 3.0 + at.x) % 4 == 0:
		text(at + Vector2(0, -14), "BAKMA!", 7, C_YARN)


func _draw_brawl(sheep: Sheep, at: Vector2, size: float) -> void:
	var wide := 24.0 * size
	for i in 8:
		var puff := at + Vector2.from_angle(i * TAU / 8.0 + clock * 3.0) * wide * (0.62 + 0.15 * sin(clock * 10.0 + i * 2.0))
		draw_circle(puff, wide * 0.42 + 1.4, RetroUI.INK_BLACK)
	for i in 8:
		var puff := at + Vector2.from_angle(i * TAU / 8.0 + clock * 3.0) * wide * (0.62 + 0.15 * sin(clock * 10.0 + i * 2.0))
		draw_circle(puff, wide * 0.42, Color("ddd3e4"))
	draw_circle(at, wide * 0.6, Color("c9bdd4"))
	var flick := int(clock * 9.0)
	stamp(sheep.sheet, 6, at + Vector2(sin(flick * 2.0), cos(flick * 1.7)) * wide * 0.4, size * 0.7, Color.WHITE, flick * 1.3)
	draw_rect(Rect2(at + Vector2.from_angle(flick * 2.1) * wide * 1.15, Vector2(3, 3)), RetroUI.ACCENT_AMBER)


func _draw_dog(dog: Dictionary) -> void:
	var at := _on(dog.at)
	var super_dog := "kopek" in evolved
	var size := 1.5 if super_dog else 0.85
	_shade(at + Vector2(0, 14 * size), 15 * size)
	var flip: bool = dog.way < 0.0
	stamp("yavru", int(clock * 13.0) % 6, at, size, Color.WHITE, 0.0, flip)
	if super_dog:
		var page := W3Art.texture("yavru")
		if page != null:
			# İki kafa daha: yavrunun üst yarısı.
			var from := W3Art.cell("yavru", int(clock * 13.0 + 2) % 6)
			from.size.y *= 0.55
			from.position.x += from.size.x * 0.45
			from.size.x *= 0.55
			for k in 2:
				draw_set_transform(at + Vector2((-1.0 if flip else 1.0) * (8 + k * 7), -14 - k * 8 + sin(clock * 9.0 + k * 2.0) * 2.0), (0.25 - k * 0.6) * (-1.0 if flip else 1.0), Vector2(-1.0 if flip else 1.0, 1.0) * W3Art.PX * 1.25)
				draw_texture_rect_region(page, Rect2(-from.size * 0.5, from.size), from)
			draw_set_transform(Vector2.ZERO)


func _draw_me() -> void:
	var at := _on(me)
	_shade(at + Vector2(0, 17), 17.0, 0.45)
	# Kalabalıkta kaybolmasın: ayağının dibinde ışıklı halka.
	draw_set_transform(at + Vector2(0, 17), 0.0, Vector2(1.0, 0.45))
	draw_arc(Vector2.ZERO, 21.0, 0, TAU, 28, Color(RetroUI.ACCENT_AMBER, 0.75), 2.5)
	draw_set_transform(Vector2.ZERO)
	if spot >= 30 and baki("kibir"):
		draw_colored_polygon(PackedVector2Array([at + Vector2(-8, -220), at + Vector2(8, -220), at + Vector2(38, 18), at + Vector2(-38, 18)]), Color(1.0, 0.85, 0.95, 0.16))
		_shade(at + Vector2(0, 17), 1.0)
	if costume > 0.0:
		stamp("koyun", int(clock * 8.0) % 6, at + Vector2(0, -absf(sin(clock * 9.0)) * 3.0), 0.75, Color.WHITE, 0.0, facing < 0.0)
		draw_rect(Rect2(at + Vector2(-13, 9), Vector2(5, 7)), Color("2f63c4"))
		draw_rect(Rect2(at + Vector2(6, 9), Vector2(5, 7)), Color("2f63c4"))
		draw_rect(Rect2(at + Vector2(-9, -16), Vector2(18, 3)), Color("d8343c"))
		gauge(Rect2(at.x - 16, at.y + 22, 32, 3), costume / COSTUME, C_WOOL)
		return
	var moving := pad.move.length() > 0.1
	var frame := 4 + int(clock * 13.0) % 6 if moving else int(clock * 4.0) % 4
	var tint := Color.WHITE
	if safe > 0.0 and int(clock * 18.0) % 2 == 0:
		tint = Color(1, 1, 1, 0.6)
	if rage > 0.0:
		tint = Color(1.6, 0.6, 0.5)
		draw_arc(at, 24.0 + sin(clock * 20.0) * 2.0, 0, TAU, 22, Color(RetroUI.ACCENT_RED, 0.7), 2.0)
	if dash_left > 0.0:
		for i in 3:
			stamp("disket", frame, at - dash_way * (i + 1) * 13.0 + Vector2(0, -6), 0.72, Color(0.5, 0.8, 1.0, 0.35 - i * 0.1), 0.0, facing < 0.0)
	stamp("disket", frame, at + Vector2(0, -6), 0.72 * (1.0 + belly), tint, 0.0, facing < 0.0)
	for i in layers:
		draw_arc(at, 20.0 + i * 2.5, clock + i, clock + i + 5.0, 20, Color(C_WOOL, 0.7), 2.0)
	gauge(Rect2(at.x - 16, at.y + 21, 32, 3), hp / _most_hp(), RetroUI.ACCENT_GREEN if hp > _most_hp() * 0.35 else RetroUI.ACCENT_RED)
	# Nişan yönü.
	var way := _look()
	draw_colored_polygon(PackedVector2Array([at + way * 34.0, at + way * 27.0 + way.orthogonal() * 4.0, at + way * 27.0 - way.orthogonal() * 4.0]), Color(1, 1, 1, 0.55))


# ---------------------------------------------------------------- çizim: silahlar

func _draw_arms() -> void:
	if _arm("makas") > 0 and costume <= 0.0:
		var blades := _blades()
		for i in blades.size():
			if huy.awake("makas"):
				var angle := (blades[i] - me).angle()
				draw_arc(_on(me), blades[i].distance_to(me), angle - 0.42, angle - 0.1, 8, Color(Huy.HUYS.buz.tint, 0.5), 5.0)
			_draw_scissors(_on(blades[i]), clock * 9.0 + i * 1.7)
	for dart in darts:
		var at := _on(dart.at)
		if dart.by != "" and dart.by != "ates":
			# Huylu silah kendi renginde iz bırakır.
			var tail := (dart.vel as Vector2).normalized() * (18.0 if dart.kind != "bicer" else 44.0)
			draw_line(at, at - tail, Color(Huy.HUYS[dart.by].tint, 0.55), 6.0)
			draw_line(at, at - tail * 0.6, Color(Huy.HUYS[dart.by].tint.lightened(0.4), 0.8), 2.5)
		match dart.kind:
			"kirkma", "bicer":
				_draw_clipper(at, (dart.vel as Vector2).angle(), 1.0 if dart.kind == "kirkma" else 2.3)
			"buz":
				var way := (dart.vel as Vector2).normalized()
				draw_colored_polygon(PackedVector2Array([at + way * 11.0, at + way.orthogonal() * 4.5, at - way * 8.0, at - way.orthogonal() * 4.5]), RetroUI.INK_BLACK)
				draw_colored_polygon(PackedVector2Array([at + way * 9.0, at + way.orthogonal() * 3.0, at - way * 6.0, at - way.orthogonal() * 3.0]), Huy.HUYS.buz.tint)
			"zimba":
				draw_line(at, at - (dart.vel as Vector2).normalized() * 22.0, Color(C_STEEL, 0.5), 2.0)
				draw_rect(Rect2(at - Vector2(3, 2), Vector2(6, 4)), C_STEEL)
			_:
				if dart.by == "ates":
					draw_line(at, at - (dart.vel as Vector2).normalized() * 20.0, Color(1.0, 0.5, 0.15, 0.6), 6.0)
					draw_line(at, at - (dart.vel as Vector2).normalized() * 12.0, Color(1.0, 0.85, 0.35, 0.8), 3.0)
				stamp("disket_bicak", 0, at, 0.52, Color.WHITE, dart.spin)
	for ball in wool_shots:
		_draw_yarn(_on(ball.at), 6.0, clock * 8.0, C_BLACK_SHEEP.lightened(0.2), "")
	for drop in drops:
		var k: float = drop.t
		var at := _on(drop.at) + Vector2(0, -210.0 * (1.0 - k * k))
		if drop.kind == "yun":
			_draw_yarn(at, 17.0, clock * 5.0, C_YARN, "")
		else:
			stamp(drop.kind, 2, at, 0.72, Color.WHITE, (1.0 - k) * 0.6)
	for menu in menus:
		_draw_menu(menu)


func _draw_scissors(at: Vector2, turn: float, size := 1.0) -> void:
	draw_set_transform(at, turn, Vector2.ONE * size)
	var gape := 0.28 + 0.22 * sin(clock * 18.0)
	for side: float in [-1.0, 1.0]:
		var way := Vector2.from_angle(side * gape)
		draw_line(Vector2.ZERO, way * 14.0, RetroUI.INK_BLACK, 5.0)
		draw_line(Vector2.ZERO, way * 13.0, C_STEEL, 2.6)
		var grip := -way * 8.0
		draw_line(Vector2.ZERO, grip, RetroUI.INK_BLACK, 4.0)
		draw_arc(grip, 3.6, 0, TAU, 12, RetroUI.INK_BLACK, 4.0)
		draw_arc(grip, 3.6, 0, TAU, 12, RetroUI.ACCENT_RED, 2.0)
	draw_circle(Vector2.ZERO, 1.6, RetroUI.ACCENT_AMBER)
	draw_set_transform(Vector2.ZERO)


func _draw_clipper(at: Vector2, turn: float, size: float, shaded := true) -> void:
	if shaded:
		_shade(at + Vector2(0, 12 * size), 14 * size)
	draw_set_transform(at + (Vector2(randf_range(-1, 1), randf_range(-1, 1)) if shaded else Vector2.ZERO), turn, Vector2.ONE * size)
	draw_rect(Rect2(-14, -7, 22, 14).grow(1.4), RetroUI.INK_BLACK)
	draw_rect(Rect2(-14, -7, 22, 14), Color("e0a23c"))
	draw_rect(Rect2(-14, -7, 22, 4), Color("f7d27a"))
	draw_rect(Rect2(-10, -2, 9, 4), Color("d8343c"))
	draw_rect(Rect2(8, -10, 5, 20).grow(1.2), RetroUI.INK_BLACK)
	draw_rect(Rect2(8, -10, 5, 20), C_STEEL)
	var slide := 1.5 if int(clock * 30.0) % 2 == 0 else -1.5
	for i in 5:
		draw_colored_polygon(PackedVector2Array([Vector2(13, -10 + i * 4 + slide), Vector2(18, -8 + i * 4 + slide), Vector2(13, -6 + i * 4 + slide)]), Color.WHITE)
	draw_set_transform(Vector2.ZERO)


func _draw_menu(menu: Dictionary) -> void:
	var at := _on(menu.at)
	var size: Vector2 = menu.size
	var t: float = menu.t
	var fade := clampf((0.8 - t) * 6.0, 0.0, 1.0)
	draw_rect(Rect2(at, size), Color(0.25, 0.5, 1.0, 0.22 * fade))
	draw_rect(Rect2(at, size), Color(0.55, 0.8, 1.0, 0.9 * fade), false, 1.0)
	var area := Rect2(at + size * 0.4, Vector2(66, 44))
	draw_rect(area.grow(1.5), Color(RetroUI.INK_BLACK, fade))
	draw_rect(area, Color(RetroUI.PANEL_BEIGE, fade))
	var words: Array[String] = ["Aç", "Kopyala", "Affet", "Sil"]
	for i in 4:
		var row := Rect2(area.position + Vector2(0, i * 11), Vector2(66, 11))
		var picked := i == mini(3, int(t / 0.13))
		if picked:
			draw_rect(row, Color(RetroUI.ACCENT_RED if i == 3 else RetroUI.SHIELD_BLUE, fade))
		draw_string(THIN, row.position + Vector2(6, 8), words[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(RetroUI.TEXT_LIGHT if picked else RetroUI.TEXT_DARK, fade))


# ---------------------------------------------------------------- çizim: ışık ve gösterge

## Fener halkası, köşe karanlığı, sis.
func _draw_sky() -> void:
	var at := _on(me)
	var foggy := _event_id() == "sis"
	var near := 105.0 if not foggy else 52.0
	var far := 330.0 if not foggy else 125.0
	var shade := Color(C_NIGHT, 0.62) if not foggy else Color(0.46, 0.47, 0.6, 0.9)
	if rest > 0.0 and won:
		shade = Color(1.0, 0.7, 0.35, 0.25)
	var clear := Color(shade, 0.0)
	for i in 24:
		var a := Vector2.from_angle(i * TAU / 24.0)
		var b := Vector2.from_angle((i + 1) * TAU / 24.0)
		draw_polygon(PackedVector2Array([at + a * near, at + b * near, at + b * far, at + a * far]), PackedColorArray([clear, clear, shade, shade]))
		draw_colored_polygon(PackedVector2Array([at + a * far, at + b * far, at + b * 900.0, at + a * 900.0]), shade)
	if wipe > 0.0:
		draw_rect(Rect2(-12, 22, 664, 350), Color(1, 1, 1, wipe * 0.8))
	draw_circle(at, 92.0, Color(1.0, 0.86, 0.5, 0.035))
	draw_circle(at, 58.0, Color(1.0, 0.86, 0.5, 0.05))
	# Ateş böcekleri.
	for i in 12:
		var spot_at := Vector2(fposmod(i * 131.0 + sin(clock * 0.7 + i) * 40.0 - cam.x * 0.9, 660.0) - 10.0, fposmod(i * 77.0 + cos(clock * 0.9 + i * 2.0) * 30.0 - cam.y * 0.9, 370.0))
		var glow := 0.5 + 0.5 * sin(clock * 3.0 + i * 1.7)
		draw_circle(spot_at, 3.0, Color(0.8, 1.0, 0.5, 0.12 * glow))
		draw_rect(Rect2(spot_at, Vector2(1, 1)), Color(0.9, 1.0, 0.6, glow))
	# Karanlıkta kalan koyunun gözleri parlar.
	if not foggy:
		for sheep in herd:
			var spot_at := _on(sheep.at)
			if spot_at.distance_to(at) > 190.0 and spot_at.x > 0 and spot_at.x < 640 and spot_at.y > 24:
				var side := -1.0 if sheep.way.x < 0.0 else 1.0
				var eye := spot_at + Vector2(side * 11.0, -8.0) * sheep.size * sheep.grown
				draw_rect(Rect2(eye, Vector2(2, 2)), Color(1.0, 0.35, 0.3, 0.8))
				draw_rect(Rect2(eye + Vector2(side * 4.0, 0), Vector2(2, 2)), Color(1.0, 0.35, 0.3, 0.8))


func _draw_talks() -> void:
	for talk in talks:
		var at := _on(talk.at)
		var wide: float = THIN.get_string_size(talk.words, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 10.0
		at.x = clampf(at.x, wide * 0.5 + 6.0, 634.0 - wide * 0.5)
		at.y = clampf(at.y, 64.0, 320.0)
		var area := Rect2(at.x - wide * 0.5, at.y - 12, wide, 13)
		box(area, RetroUI.PANEL_BEIGE)
		draw_colored_polygon(PackedVector2Array([Vector2(at.x - 4, area.end.y), Vector2(at.x + 4, area.end.y), Vector2(at.x, area.end.y + 6)]), RetroUI.PANEL_BEIGE)
		draw_string(THIN, Vector2(area.position.x + 5, area.end.y - 3), talk.words, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.TEXT_DARK)


func _draw_hud() -> void:
	# Kırıntı çubuğu şeridin hemen altında.
	draw_rect(Rect2(0, 22, 640, 6), RetroUI.INK_BLACK)
	draw_rect(Rect2(0, 23, 640.0 * clampf(xp / _xp_need(), 0, 1), 4), C_CRUMB[0])
	draw_rect(Rect2(0, 23, 640.0 * clampf(xp / _xp_need(), 0, 1), 1), Color.WHITE)
	text(Vector2(616, 40), "SV %d" % level, 10, C_CRUMB[0])
	if boss != null:
		text(Vector2(320, 42), "DEV KOÇ", 11, RetroUI.ACCENT_RED)
		gauge(Rect2(210, 46, 220, 6), boss.hp / boss.full, RetroUI.ACCENT_RED)
	else:
		var left := maxf(0.0, NIGHT_LONG - time)
		text(Vector2(320, 43), "GECE %d" % night, 9, RetroUI.TEXT_DIM)
		text(Vector2(320, 59), "%d:%02d" % [int(left / 60.0), int(left) % 60], 16, RetroUI.TEXT_LIGHT if left > 10.0 else RetroUI.ACCENT_RED)
	if event >= 0:
		var title: String = EVENTS[event].name
		var words: String = EVENTS[event].text
		var wide := maxf(BOLD.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x, THIN.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x) + 16.0
		var area := Rect2(8, 34, wide, 28)
		box(area, RetroUI.HEADER_DARK)
		draw_rect(Rect2(area.position, Vector2(3, 28)), RetroUI.ACCENT_AMBER)
		draw_string(BOLD, area.position + Vector2(8, 11), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, RetroUI.ACCENT_AMBER)
		draw_string(THIN, area.position + Vector2(8, 21), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.TEXT_LIGHT)
		draw_rect(Rect2(area.position + Vector2(3, 26), Vector2((wide - 3) * clampf(event_left / EVENT_TIME, 0, 1), 2)), RetroUI.ACCENT_AMBER)
	hirsiz.draw_hud()
	# Silahlar ve güçler.
	var x := 8.0
	for key: String in arms:
		_slot(Vector2(x, 334), _gun(key), arms[key], key in evolved or not ARMS.has(key), key)
		if ARMS.has(key) and key not in evolved:
			var has_mate: bool = perks.has(ARMS[key].mate)
			if has_mate:
				var ready_evo: bool = int(arms[key]) >= 5
				var pulse := 0.5 + 0.5 * sin(clock * 10.0)
				if ready_evo:
					draw_rect(Rect2(x, 334, 20, 20).grow(1.5), RetroUI.ACCENT_AMBER.lerp(Color.WHITE, pulse), false, 1.5)
				draw_circle(Vector2(x + 18, 336), 2.5 if ready_evo else 1.8, RetroUI.ACCENT_AMBER if ready_evo else RetroUI.ACCENT_GREEN)
		var huys := Huy.huys_of(key)
		for i in huys.size():
			var wide := 20.0 / huys.size()
			draw_rect(Rect2(x + i * wide, 330, wide, 3), RetroUI.INK_BLACK)
			draw_rect(Rect2(x + i * wide, 330, wide - 0.5, 2.5), Huy.HUYS[huys[i]].tint if huy.awake(key) else RetroUI.CHIP)
		x += 23.0
	x += 5.0
	for key: String in perks:
		_slot(Vector2(x, 334), PERKS[key], perks[key], false)
		x += 23.0
	var mult := _streak_mult()
	if streak >= 5:
		var tint := RetroUI.TEXT_LIGHT.lerp(RetroUI.ACCENT_AMBER, mult - 1.0)
		text(Vector2(612, 338), "x%.1f" % mult, 16, tint)
		text(Vector2(612, 350), "SERİ %d" % streak, 8, tint)
	if has_up("kostum"):
		box(Rect2(560, 330, 24, 24), RetroUI.WOOD if costume_wait <= 0.0 else RetroUI.HEADER_DARK)
		stamp("koyun", 0, Vector2(572, 342), 0.42, Color.WHITE if costume_wait <= 0.0 else Color(0.5, 0.5, 0.6))
		if costume_wait > 0.0:
			draw_rect(Rect2(560, 330, 24, 24.0 * costume_wait / COSTUME_WAIT), Color(0, 0, 0, 0.55))
		text(Vector2(572, 327), "SAĞ TIK", 7)


func _slot(at: Vector2, data: Dictionary, rank: int, gold: bool, arm := "") -> void:
	box(Rect2(at, Vector2(20, 20)), RetroUI.HEADER_DARK if not gold else RetroUI.ACCENT_AMBER.darkened(0.35))
	if arm != "":
		huy.icon(arm, at + Vector2(10, 9), 17.0)
	else:
		var cell := W3Art.cell(data.sheet, data.frame).size
		stamp(data.sheet, data.frame, at + Vector2(10, 9), 17.0 / (maxf(cell.x, cell.y) * W3Art.PX))
	for i in mini(rank, 5):
		draw_rect(Rect2(at + Vector2(1 + i * 4, 17), Vector2(3, 2)), RetroUI.ACCENT_AMBER if gold else RetroUI.ACCENT_GREEN)


func _draw_hand() -> void:
	draw_rect(Rect2(-12, 22, 664, 350), Color(0.04, 0.02, 0.1, 0.62 * clampf(hand_age * 5.0, 0, 1)))
	text(Vector2(320, 82), "SEVİYE %d" % level, 18, RetroUI.ACCENT_AMBER)
	text(Vector2(320, 97), "Bir kart seç: [1] [2] [3]" + (" [4]" if hand.size() > 3 else ""), 10)
	for i in hand.size():
		var card := hand[i]
		var area := _card_rect(i)
		var over := area.has_point(pad.aim)
		if over:
			area.position.y -= 5.0
		var tint := RetroUI.PANEL_BEIGE
		var head := RetroUI.SHIELD_BLUE
		match card.what:
			"evo":
				tint = Color("fbe3a0")
				head = Color("c07a1a")
			"mix":
				tint = Color("e8d4ff")
				head = Color("7a3fc0")
			"perk":
				head = Color("4d8a3a")
			"deal":
				tint = Color("e6c3bd")
				head = Color("8c1f2c")
			"food":
				head = RetroUI.WOOD
		draw_rect(Rect2(area.position + Vector2(3, 4), area.size), Color(0, 0, 0, 0.45))
		if over or card.what in ["evo", "mix"]:
			draw_rect(area.grow(4.0), RetroUI.ACCENT_AMBER if card.what != "deal" else RetroUI.ACCENT_RED)
		box(area, tint, 2.0)
		draw_rect(Rect2(area.position, Vector2(area.size.x, 15)), head)
		draw_string(BOLD, area.position + Vector2(5, 11), "%d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
		draw_string(BOLD, area.position + Vector2(0, 11), str(card.tag), HORIZONTAL_ALIGNMENT_RIGHT, area.size.x - 5, 9, Color.WHITE)
		var art := Rect2(area.position + Vector2(8, 21), Vector2(area.size.x - 16, 54))
		box(art, C_GRASS_A if card.what != "deal" else Color("3a1420"), 1.0)
		for k in 6:
			draw_line(art.position + Vector2(8 + k * 21, 52), art.position + Vector2(6 + k * 21, 46), C_TUFT_LIT, 1.0)
		var mid := art.get_center() + Vector2(0, sin(hand_age * 4.0 + i) * 2.0)
		_card_art(card, mid)
		draw_string(BOLD, area.position + Vector2(0, 89), str(card.name), HORIZONTAL_ALIGNMENT_CENTER, area.size.x, 10, RetroUI.TEXT_DARK)
		draw_multiline_string(THIN, area.position + Vector2(8, 101), str(card.text), HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 16, 9, 3, RetroUI.TEXT_DARK)
		if card.what == "deal":
			draw_multiline_string(THIN, area.position + Vector2(8, 134), str(card.bad) if str(card.bad) != "" else "Bu seferlik bedelsiz.", HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 16, 9, 2, RetroUI.PEN_RED)
		else:
			var hint := _hint(card)
			if not hint.is_empty():
				draw_string(BOLD, area.position + Vector2(4, 143), hint[0], HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 8, _fit_size(hint[0], area.size.x - 8), hint[1])
			if card.what in ["arm", "evo"]:
				var huys := Huy.huys_of(card.id)
				for n in huys.size():
					huy.sign_at(huys[n], art.position + Vector2(9 + n * 13, 9), 1.0)
		if card.what in ["arm", "perk"]:
			var rank := _arm(card.id) if card.what == "arm" else _perk(card.id)
			for k in ARM_MOST:
				draw_rect(Rect2(area.position + Vector2(area.size.x * 0.5 - 19 + k * 10, 149), Vector2(8, 4)), RetroUI.INK_BLACK if k > rank else (head if k < rank else RetroUI.ACCENT_AMBER))
	huy.draw_plans(Rect2(18, 282, 450, 34))
	var on := rolls > 0
	box(ROLL_AREA, RetroUI.ACCENT_AMBER if on and ROLL_AREA.has_point(pad.aim) else (RetroUI.CARDBOARD if on else RetroUI.HEADER_DARK), 1.5)
	text(ROLL_AREA.get_center() + Vector2(0, 4), "[F] YENİLE (%d)" % rolls, 9, RetroUI.TEXT_DARK if on else RetroUI.TEXT_DIM, true, 0)


func _fit_size(words: String, room_wide: float) -> int:
	var size := 9
	while size > 7 and BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > room_wide:
		size -= 1
	return size


## Kartın altındaki tek satır: bu kart neyin parçası? Önce hemen olacak şey, sonra sıradaki hedef.
func _hint(card: Dictionary) -> Array:
	if card.what == "perk":
		for key: String in ARMS:
			if ARMS[key].mate == card.id and arms.has(key) and key not in evolved:
				return ["%s EVRİMİ İÇİN" % ARMS[key].name, RetroUI.PEN_GOLD]
		return []
	if card.what == "mix":
		return ["%s + %s" % [_gun(card.a).name, _gun(card.b).name], RetroUI.PEN_BLUE]
	if card.what != "arm" or not ARMS.has(card.id):
		return []
	var mine: String = Huy.OF_ARM[card.id]
	var rank := _arm(card.id) + 1
	if rank == Huy.WAKE:
		return ["%s UYANIR" % Huy.HUYS[mine].name, RetroUI.PEN_RED]
	if rank >= Huy.FUSE:
		for key: String in arms:
			if key != card.id and ARMS.has(key) and Huy.OF_ARM[key] != mine and arms[key] >= Huy.FUSE and rank == Huy.FUSE and not arms.has(Huy.pair(mine, Huy.OF_ARM[key])):
				return ["%s İLE KAYNAŞIR" % ARMS[key].name, RetroUI.PEN_BLUE]
	if rank >= ARM_MOST:
		return ["EVRİM: %s%s" % [PERKS[ARMS[card.id].mate].name, " VAR" if _perk(ARMS[card.id].mate) > 0 else " LAZIM"], RetroUI.PEN_GOLD]
	for key: String in arms:
		if key != card.id and Huy.OF_ARM.get(key, "") == mine:
			return ["%s ile ÇİFT olur" % ARMS[key].name, RetroUI.PEN_GREEN]
	for key: String in arms:
		if key != card.id and ARMS.has(key):
			return ["%s ile kaynaşabilir" % ARMS[key].name, RetroUI.PEN_BLUE]
	return []


func _card_art(card: Dictionary, at: Vector2) -> void:
	match card.what:
		"mix":
			var beat := absf(sin(hand_age * 3.0))
			for n in 2:
				var key: String = card.a if n == 0 else card.b
				var spot_at := at + Vector2((-1.0 if n == 0 else 1.0) * (34.0 - 14.0 * beat), 0)
				for one: String in Huy.huys_of(key):
					draw_circle(spot_at, 20.0, Color(Huy.HUYS[one].tint, 0.22))
				huy.icon(key, spot_at, 32.0)
			text(at + Vector2(0, 5), "+", 16, Color.WHITE)
		"deal":
			stamp("koyun", 0, at + Vector2(0, 2), 0.95, Color(0.5, 0.3, 0.4))
			var fake := Sheep.new()
			_draw_horns(fake, at + Vector2(0, 2), 0.95, 1.0)
		"food":
			draw_circle(at, 15.0, RetroUI.INK_BLACK)
			draw_circle(at, 13.0, C_STEEL)
			draw_circle(at, 9.0, Color("c98a34"))
			for k in 2:
				draw_arc(at + Vector2(-4 + k * 8, -16), 4.0, 1.6, 4.7, 8, Color(1, 1, 1, 0.6), 1.5)
		_:
			var data: Dictionary = _gun(card.id) if card.what != "perk" else PERKS[card.id]
			if card.id == "makas":
				_draw_scissors(at, -0.6 + sin(hand_age * 3.0) * 0.3)
			elif card.id == "kirkma":
				_draw_clipper(at, 0.0, 1.5)
			elif card.id == "menu":
				box(Rect2(at + Vector2(-24, -21), Vector2(48, 42)), RetroUI.STICKER)
				var words: Array[String] = ["Aç", "Affet", "Sil"]
				for k in 3:
					if k == 2:
						draw_rect(Rect2(at + Vector2(-24, 7), Vector2(48, 14)), RetroUI.ACCENT_RED)
					draw_string(THIN, at + Vector2(-18, -11 + k * 14), words[k], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.TEXT_LIGHT if k == 2 else RetroUI.TEXT_DARK)
			else:
				var cell := W3Art.cell(data.sheet, data.frame).size
				stamp(data.sheet, data.frame, at, 46.0 / (maxf(cell.x, cell.y) * W3Art.PX))
			if card.what == "evo":
				for k in 8:
					var ray := Vector2.from_angle(k * TAU / 8.0 + hand_age)
					draw_line(at + ray * 25.0, at + ray * 31.0, RetroUI.ACCENT_AMBER, 2.0)


func _draw_rest() -> void:
	var age := REST - rest
	var fade := clampf(age * 3.0, 0.0, 1.0)
	draw_rect(Rect2(-12, 22, 664, 350), Color(0.04, 0.02, 0.1, 0.55 * fade))
	var area := Rect2(170, 78 + (1.0 - fade) * 40.0, 300, 196)
	draw_rect(Rect2(area.position + Vector2(4, 5), area.size), Color(0, 0, 0, 0.5))
	box(area, RetroUI.PANEL_BEIGE, 2.5)
	var view := Rect2(area.position + Vector2(8, 8), Vector2(284, 92))
	var page := W3Art.texture("oda_otlak_arka")
	draw_rect(view.grow(1.5), RetroUI.INK_BLACK)
	if page != null:
		draw_texture_rect_region(page, view, Rect2(40.0 + age * 12.0, 50, 640, 207), Color(1.0, 0.86, 0.7) if won else Color(0.3, 0.32, 0.6))
	if won:
		draw_circle(view.position + Vector2(226, 26), 11.0, RetroUI.ACCENT_AMBER)
		draw_circle(view.position + Vector2(226, 26), 16.0, Color(RetroUI.ACCENT_AMBER, 0.3))
	for i in 4:
		stamp("koyun", int(clock * 8.0 + i) % 6, view.position + Vector2(40 + i * 40 + (age * 26.0 if won else 0.0), 76), 0.6, Color.WHITE if won else Color(0.6, 0.6, 0.9), 0.0, false)
	stamp("disket", int(clock * 5.0) % 4, view.position + Vector2(246, 68), 0.75, Color.WHITE, 0.0 if won else PI * 0.5, true)
	text(area.position + Vector2(150, 124), "GECE BİTTİ, SEN BİTMEDİN" if won else "KOYUNLAR SENİ ÇİĞNEDİ", 14, RetroUI.PEN_GREEN if won else RetroUI.PEN_RED, true, 0)
	text(area.position + Vector2(150, 142), "Yatıştırılan koyun: %d" % night_kills, 10, RetroUI.TEXT_DARK, true, 0)
	text(area.position + Vector2(150, 156), "Bu gecenin yaması: " + W3Progress.short(night_pay), 10, RetroUI.TEXT_DARK, true, 0)
	text(area.position + Vector2(150, 170), "Sıradaki: GECE %d" % night, 10, RetroUI.PEN_BLUE, true, 0)
	gauge(Rect2(area.position + Vector2(60, 180), Vector2(180, 5)), age / REST, RetroUI.ACCENT_AMBER)
