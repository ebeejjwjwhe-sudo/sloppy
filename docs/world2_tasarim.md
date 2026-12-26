# World 2: Çöp Kutusu (Kapağa Çıkan Kule)

Ortada tek bir kule vardır. Oyuncu yarım ucubeleri üst üste yapıştırır, iki kanadı barikatlarla savunur. Tasarımın çıkış noktası `docs/research/yeni_mekanik/OZET.md` içinde.

## Hikâye
Oyuncunun kim olduğunu World 1'in açılış filmi anlatır (scripts/opening_film.gd); World 2 yalnızca hatırlatır. World 1'in son Boss'u AGI kapanırken "gereksiz dosyaları temizle" yazdı; 1 KB olan Disket bitlerle birlikte **GERİ DÖNÜŞÜM KUTUSU**'na atıldı. Silinen her şey burada kilobayt kilobayt kaynar. Kapağın önünde **Ana Model** oturur, "KUTUYU BOŞALT" düğmesi onundur. Kapağa merdiven yok, kule lazım. Ana Model silinince kapak açılır, içeri masaüstünün ışığı girer (td_result_ui.gd `_paint_lid`). Bütün hikâye: `docs/lore.md`.

İlk konuşmadan önce "temizlik" filmi oynar (scripts/bridge_film.gd).

**Anlatıcı: HALİS NASYON, sürüm 0.1.** Ana Model'in çöpe atılmış ilk sürümü. Alnındaki sıcaklık düğmesi kırmızıyken kendinden çok emin biçimde yanlış konuşur, düğme sıfıra inince buz keser ve doğruyu söyler. Çok dürtülürse özür yağmuru başlatır. Kısa filmi SÜRÜM NOTLARI üçüncü diyardan önce oynar. Son diyarda onunla Ana Model'in fişi aynıdır. Bittekin yalnızca en sonda, kapıyı kırarak konuk gelir ve kırk yıldır aradığı terliği bulur.

**Halis'le tanışma ve ilk dakikalar.** Oyuncu onunla lobide değil, ilk turda tanışır. Altından kalkılamayacak bir sürü basar, Halis düşer, bariyerini açar ve 4 saniyede kodladığı oyunu oynatır: sıra, elle prompt, evrim, Sv.3, denk, element, kaynaşma, barikat, İADE, son prova. Her basamakta önce emin emin yanılır, sonra sıcaklığı sıfıra inip doğrusunu söyler, sonra oyuncu yapar. Bariyer her basamakta biraz daha çatlar, sonunda dağılır ve asıl tur başlar. Deftere dönünce oklarla KATALOG'u gezdirir.

## Bir tur
Defter (ağaç) → YENİ TUR → 10 dalga → mavi ekran ya da büyük slop'u sil → Hurda ile kart al → tekrar.

1. **Vinç** her dalga başında (ve MESAİ çubuğu dolunca) üç kat getirir, biri alınır.
2. Kat kulenin istenen arasına **yapıştırılır**. Aynı iki kat yan yana gelirse birleşip seviye atlar. Kattaki yer değiştirilebilir: tıkla, sök, taşı.
3. **PROMPT** kendiliğinden (1.5 sn) ve oyuncu boş yere tıkladıkça alttan girer. Uğradığı her katta büyür (+%12) ve o katı çalıştırır. Tepedeki Disket kalan şarjı **CEVAP** olarak imlecin olduğu yere yollar.
4. Sloplar iki yandan gelir, dipte birbirinin omzuna çıkar (**yığın**), eriştikleri katı ısırır. Kırılan katın üstü aşağı çöker.
5. Dibe varan ısırık Disket'i ısıtır. 100 derecede mavi ekran.

## İlk dalgadan itibaren savunma

Tabelalar her kanattaki düşmanları ve ilk gelecek tarafı gösterir. Hurdalıkta ilk iki dalga için üç farklı açılış var. Örneğin ilk tur soldaki dört Altı Parmak'la başlar. Arkasından sağa gelen Köpekbalığı öndeki slopa yetişir. İki taraf da aynı İADE hakkını kullanır.

- **İlk vinç** ile Fan'ı üste koyup yığını dağıtabilir, Token'ı alta koyup şarjı büyütebilir veya Köpekbalığı'nı alta koyup atışları hızlandırabilirsin.
- **İADE** için savaşta imleci bir tarafa götürüp başlatma tuşuna bas (varsayılan Boşluk) veya yandaki İADE düğmesini tıkla. Öndeki hafif slop geriye yuvarlanır. Darbe sıralı kara hedeflerini vurdukça güçlenir. Boş tarafa basmak hakkı harcamaz. Otomatik cevaplar yayı tekrar kurar. Dalgalar arasında aynı tuş sonraki dalgayı erken çağırır.
- **Barikat** için ilk yerleştirmeden sonra eldeki katı yerde işaretli bölgeye bırak. Her dalgada bir tane kurabilirsin. Destek katı Zırh olur. Tek hedefe vuran kat Yaylım, alana vuran kat Şok olur. Düşmanlar barikatı ısırırken arkalarında birikir. Uçanlar üzerinden geçer, Boss ezip geçer.
- **Boss hamlesi** sırasında HAMLEYİ KES yazısı çıkınca o kanada İADE yap. Sonraki saldırı kesilemez. Bu sırada hakkını sıradan düşmanlara harcamakla Boss için saklamak arasında seçim yaparsın.

## Sıra neden önemli
Kombo sırası ile dayanma sırası aynı listedir. Büyüten (Token, Çaycı) en altta en iyidir ama ilk ısırılan da en alttakidir. Ağır vuran en üstte en iyidir ama uçanlar oraya dalar.

- **Çeteciler** (Token, Çaycı, Parmak, Yalaka, Kütük, Filtre, Kamyon) vurmaz, prompt'u hazırlar. Aynı destek üst üste binmez, en güçlüsü sayılır: iyi kule destek yığını değil, destek-vuran dizisidir.
- Vuran kat hazır olan övgüyü ve tekrarı harcar.
- Sıranın önemi `td_check -- sira <diyar> <Hurda>` ile ölçülür (iyi sıra, rastgele sıradan ortalama 0.8-1.2 dalga ileri gider).

## Katlar (18 + 6 element + 29 kaynaşma)
Sınıflar: HURDA, ÇİP, SLOP. Slop katları, silinen düşmanların taraf değiştirmiş halidir ("düşmanını katın yap"); kendi diyarından başlayarak vince girer.

## Elementler
Çöplükten element çıkar: Rezistans yakar, Damacana ıslatır, Akü çarpar, Derin Dondurucu dondurur, Asit Bidonu eritir, Mıknatıs çeker. Element katı üstündeki silahı da kendi elementiyle doldurur. Islak slopa elektrik ya da yanan slopa buz değince tepkime çıkar; tankın çaresi kart değil doğru sıradır.

Üst üste duran iki element elle KAYNAŞTIRILIR (9 kaynaşma: Buhar Kazanı, Tesla Bobini, Ark Ocağı...). Kaynaşma bir kat yer açar ama iki ayrı elementi tek kata indirir.

## Üç basamak: evrim, kaynaşma, son kaynaşma
1. Aynı iki kat birleşir. Sv.2'de element kazanır, Sv.3'te saldırısı değişir (Dayı'nın terliği bumerang olur).
2. İki farklı Sv.2 kat özel bir maddeye kaynaşır (Alevli Dayı + Şimşek Halü = Karanlık Terlik, 14 madde).
3. Kaynaşmış herhangi iki kat bir kez daha kaynaşır. Sonucu damarları belirler: VURAN, SAÇAN, DAYANAN (6 son).

Vinçteki kart sayısı artmaz, çeşitlilik eldeki katlardan doğar. Tanka iki cevap vardır: vuranları evrimleştirip eritmek ya da Kütük, Selfie ve Macun'u evrimleştirip dayanmak.

Havancı, büyücü ve kaynakçı uzaktan çalışır. Oyuncu HEDEF ile kuleye önce kimi vuracağını söyler, uçan mermiyi tıklayıp düşürür.

## 5 diyar
| # | Diyar | Büyük slop | Oyunu | Göndermesi |
|---|---|---|---|---|
| 1 | Hurdalık Kapısı | Makarna Yiyen Adam | Katı makarnaya dolar, prompt orada takılır, tıklayınca çözülür | 2023'ün eriyen makarna videosu |
| 2 | Lehim Bataklığı | Karides Guru | Gönderi atar; gönderi durdukça zırhlıdır, tıkla kapat | "Bunu elimle yaptım" gönderileri |
| 3 | Çip Şehri | Unutan Küp | Dünyayı unutup ileri ışınlanır | Yapay zekânın ürettiği küp dünyası oyunu |
| 4 | GPU Çölü | Vayb Kodcu | Ajan sürüsü çağırır | 3 saatte kodlanan uçuş oyunu |
| 5 | Ana Model'in Tapınağı | Ana Model | Hepsinin huyu, canı azaldıkça eski Boss'ları üretir | Sohbet botları |

Kule tırmandıkça manzara da aşağı kayar; her diyarın dibi ve tepesi ayrı çizilmiştir. Beşincisi bitince **FAZLA MESAİ** (sonsuz dalga) açılır.

## Denk katlar
Bazı iki kat üst üste gelince denk düşer (Çaycı üstüne Dayı = Çay Molası) ve prompt aradan geçerken %20 daha büyür. 24 ikili vardır, ters sıra sayılmaz. Bulunmamış olan "DENK: ???" diye görünür; ilk bulunuş Hurda verir.

## Diyar olayları
Turda üç olay olur: 3., 6. ve 8. dalgada (`TdGame.EVENT_WAVES`). Önce 2.4 sn afiş iner (ad ve ne yapılacağı), sonra olay oynanır, sonunda fiş "ne kazandın" der: HARİKA, İDARE EDER ya da OLMADI. Kule olay boyunca çalışır.

**Seçim (torba):** Diyara ilk girişte önce kendi olayı (tabloda ilk sıradaki) gelir. Turda aynı olay iki kez gelmez, tam bir tanesi ortak havuzdandır. Son turun üç olayı elenir, kalanlardan en uzun süredir görülmeyen seçilir. Geçmiş kayıttadır (`TdProgress.events`).

| Diyar | Olay | Oyuncu ne yapar |
|---|---|---|
| 1 | HURDA YAĞIYOR | İmleçle topla, kaçırmadıkça katlanır. Küflü tosta değme! |
| 1 | ÇÖP KAMYONU DÖKTÜ | Torbalara tıkla, yırt. Birinde altın var, birinde slop. |
| 1 | MIKNATIS ÇILDIRDI | Tıkla, arabayı bıraksın. Slopların tepesine, kulenin değil! |
| 1 | ZEMİN KAYIYOR | Kule eğildikçe prompt coşar. Devrilmesin: öbür yana tıkla! |
| 2 | ÇAMUR KABARDI | Baloncukları patlat, çamur insin. Azı slopu yavaşlatır, çoğu katını yer. |
| 2 | LEHİM DAMLIYOR | Kovayla yakala. Dolunca tıkla: slopa dök donsun, kuleye dök onarsın. |
| 2 | KÜTÜK KONSERİ | Halka davula oturunca tıkla. Ritim tutarsa sloplar oynamaya başlar. |
| 2 | KARİDES AVI | Tıkla, kanca çamura insin. Altın karidesi çek, altı parmağa dokunma! |
| 3 | ELEKTRİK KESİLDİ | Elle prompt 3 kat güçlü. Fenerle 3 sigortayı bul, ışık gelsin. |
| 3 | MÜŞTERİ REVİZYON İSTİYOR | Katı söküp müşterinin istediği yere tak. Süre dolmadan! |
| 3 | BUL ÇİPİ AL PARAYI | Altın çip hangi bardakta? Gözünü ayırma, durunca tıkla. |
| 3 | ZİNCİR MESAJ | Halka yeşilken tıkla, üst kata ilet. Tepeye varırsa slopların başına düşer. |
| 4 | KUM FIRTINASI | Kumlanan katın üstünü imleçle sil. Temiz kule rüzgarla uçar! |
| 4 | SLOPCOIN FIRLADI | Çıktıkça para artar. Çakılmadan SAT'a bas! |
| 4 | HEPSİNİ KABUL ET | Her basış prompt'u katlar, bir de hata getirir. Nerede duracaksın? |
| 4 | TİMSAH HAVA YOLLARI | Düşen bombaya tıkla, sektir. Kulenin yerine sloplar yesin. |
| 5 | GÜNCELLEME YÜKLENİYOR | ERTELE'ye yetiş, prompt güçlensin. Yetişemezsen katların yeri karışır! |
| 5 | ANA MODEL BAKIYOR | Göz kapalıyken tıkla: 4 kat güçlü. Göz açıkken sakın kıpırdama! |
| 5 | HANGİSİ İNSAN? | İkisi de "insanım" diyor. İnsan olanı tıkla. |
| 5 | ÇİZİMLERİN ÇALINIYOR | Ana Model eğitim verisi topluyor. Pençelere tıkla, çizimlerini bıraksın! |
| ortak | KUTUYU BOŞALT! | Ana Model kapağı indiriyor. Sayaç bitmeden düğmeyi tıkla, kır! |
| ortak | ALTI PARMAKLI HIRSIZ | Katını kaptı, kaçıyor! Eline vur, bıraksın. |
| ortak | REKLAM ARASI | Açık kaldıkça para akar ama kule durur. Bıkınca kaçan X'i yakala! |
| ortak | EFSANE CUMA | Kutulardan birini tıkla, al. Adı bozuk yazılan SAHTE! |
| ortak | BEN ROBOT DEĞİLİM | İçinde karides olan kareleri tıkla. Olmayana değme! |
| ortak | YAPAY MAHKEME | Haklı bulduğun kata tıkla: iki kat güçlenir. Öbürü küser. |

**Yeni olay eklemek:** 1) `tools/build_world2.py` EVENTS tablosuna satır, 2) `scripts/td/events/` altına `TdEvent`'ten türeyen sınıf (`_begin`, `_tick`, `click`, `robot`, `back/front/over`), 3) `TdEvents.KINDS`'e kayıt, 4) çizim gerekiyorsa `tools/build_events2.py`. `td_check -- test` her olayı üç biçimde (dokunmayan, oynayan, yarıda bırakan) dener: etkisi olmalı, temiz bitmeli, kuleyi değiştirmemeli. `td_check -- olay 20` sonuç dağılımını, `td_shots -- <klasör> olaylar <ad,ad>` görüntülerini verir.
## Boss numaraları
Canı yarıya inince Boss her iki hamleden birinde kuleye karşı özel numarasını yapar.

| Boss | Numara | Karşılığı |
|---|---|---|
| Makarna Yiyen Adam | Bir katı yutar | Vur, tükürsün; 9 saniyede kendisi de verir |
| Karides Guru | Yanındakilere kalkan dağıtır | Çok ve sık vur |
| Unutan Küp | Kuleyi 7 saniye ters çevirir | İki yönde de çalışan sıra kur |
| Vayb Kodcu | Elektriği 6 saniye keser | Elle tıkla, prompt 3 kat güçlü |
| Ana Model | Hepsi | Hepsi |

## Yetenekler
- **DEVRİL [Q]:** Kuleyi imlecin olduğu yana devirir, altında kalanı ezer; katlar geri dizilir.
- **HIZ AŞIRTMA:** Prompt'lar kısa süre çok hızlı akar.
- **Yakala:** Silinen slop bazen bayılıp kalır; tıklanırsa kat olarak ele gelir.

## Para
- **Hurda:** kalıcı, kaybedince de kalır. **Çip:** yalnızca Boss'tan. Tur içi para yoktur; tur içi seçim vinçtir.

## Çizim nesli
World 1 birinci nesildir: düz çıkartma. World 2 ikinci nesildir: hacim, ışık yönü, ton kaydıran gölge, dither, 32x32 simge, kat kat manzara. Aracı `tools/pixel_lab.py` ve `tools/pixel_scene.py`. World 3-5 bunun üstüne koymalı.

## Kural
Bütün sayılar `tools/build_world2.py` tablolarındadır; `resources/td/` altındaki dosyalar oradan üretilir, elle düzenlenmez. Denge `tools/td_check.gd` ile ölçülür.
