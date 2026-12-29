# World 4 ve World 5 notları (prototip)

Ayrıntı notlarıdır; kurallar ve güncel durum AGENTS.md'dedir. Yeni bilgi gelince günlük gibi sona ekleme, ilgili satırı güncelle.

İkisi de 28.12.2026'da yazıldı. İkisi de aynı gün yeni sistemle cilalandı. Ortak iskelet `scripts/bolum_sahne.gd` (çizim alanı, duraklat, imleç, baloncuk, parçalar, F2 listesi `_cheats()`). Kural ile pencere ayrıdır: kural dosyası çizim bilmez, robot onu oynatır.

## World 4: YÜRÜ BAKALIM (UCUBE YOLU)

- 28.12.2026'da üçüncü kez yazıldı, aynı gün derinleştirildi. Kullanıcı ilk hali için "oynanış kötü değil ama basit, tekrar ediyor; yalnız hasar kasıp ikinci oynayışta geçtim, öteki geliştirmeler anlamsız" dedi ve Walk Hero'yu örnek gösterdi. YOL AYRIMI, HAMİLER, KABUK, MAHALLE, kahramanlar ve YOKUŞ bunun cevabıdır. Kırkayak'ın kodu `docs/eski_w4/` içinde duruyor.
- Döngü Walk Hero'dan: kahraman kendi yürür, kendi vurur; seviye atlayınca üç karttan biri; düşen eşya rafa çıkar; yolda karşılaşmalar, azmanlar, zayıflığı önceden görünen Boss; ölünce kalan mahalle. Bilerek ALMADIKLARIMIZ: dolup taşan çanta (raf 4'tür, işe yaramayan eşya kendiliğinden yenir) ve Boss'ta seyirci kalmak (BAĞIR var).
- Türü kıran kural: güçlenme UCUBELİKTİR. Her kart kahramanın üstünden bir organ çıkarır ve beden gerçekten değişir. Anlatıcı kendisi.
- TEK ŞEY YIĞMAK KAZANDIRMAMALI: SİLAH, ORGAN ve DERT ayrı üç güçtür (`boost`), +%50'den sonrası yarım işler (`_piled`). Her birinin kabuğa, sürü huyuna ve havaya karşı ayrı işi vardır. Yeni bir geliştirme eklerken bu üçünden hangisine çalıştığını yaz.
- YOL AYRIMI (`_fork`, `pick_road`): ilk Boss'tan sonra ve ilk kazançtan sonraki her koşunun başında üç tabela. Her yolun havası (7), iki huyu (8 huydan), sonunda bekleyen Boss, onun korktuğu ve takmadığı dert ile bir vaadi (6) vardır. Üç tabelada o yerin iki Boss'u da görünür. İlk koşuda ayrım çıkmaz.
- HUYLAR (`HUYS`): ZIRHLI hafif vuruşu yutar, KALKANLI silahı sektirir, HAYALET dertsiz vurulmaz, SABUNLU dert tutmaz, HEMŞİRE iyileştirir, BÖLÜNEN ikiye ayrılır, ÖFKELİ yarı canda koşar, GAZLI dibinde ölürse yakar. Sürünün üçte biri huylu gelir.
- HAMİLER (`PATRONS`): 8 esnaf, her birinin 5 hediyesi (3 kademe), iki hami tanışınca 10 ORTAK İŞ. Üç seviyede bir uğrarlar. Her koşuda dükkânı mahallede olanlar ile dörde tamamlayan rastgele hamiler gezer (`_tour`). Sıra (`_who_comes`): önce en katlı dükkânların hamisi, sonra çoğunlukla tanıdıklar; dördü tanıyınca başkası gelmez. Eskiden sekiz dükkân kurmak hediyeleri sekize dağıtıp oyuncuyu zayıflatıyordu. Hepsi `scripts/w4/w4_bilgi.gd` tablolarında.
- BOSS KABUĞU: kapalıyken vuruşun %12'si işler. TEPKİME, korktuğu DERT ya da OLGUN organ 1, vuruşunu ağzına tıkamak 2 parça koparır. Kırılınca 8 saniye açık kalır, sonra yeniden kapanır.
- Bedenin derinliği: 16 organ, Sv.3'te olgun hali (16), 6 kaynaşma, 6 yer. 4 koku, 6 tepkime, 5 eşya yeri, 18 eşya, 6 silah (aynı silah YAPIŞIR, +3'te huy değiştirir). UCUBE eşyanın kendi HUYU vardır (12). Lanetli eşya, 6 hatıra, ucubelik rütbesi. DEFTER iki sayfadır, yalnız bulunanı gösterir.
- MAHALLE (`w4_mahalle.gd`): 15 arsa, 17 dükkân, üç kat. Dükkân tutulup arsaya bırakılır, aynısı üstüne konunca BÜYÜR. Sevdiği komşu 1.5 kat, kavgalısı yarım çalıştırır; aynı işin ikinci dükkânı yarım, üçüncüsü çeyrek çalışır (`mood`, `bigger`: beş DEMİRCİ dizmek yine yalnız hasar yığmaktı). SAT, arsa açma. Yeni dükkânlar Boss yendikçe tezgâha gelir, gelmeyenin izi yoktur.
- KAHRAMANLAR: 5 (SAĞ TEK, BOT KEMAL, TOPUKLU NERMİN, HAMAM TERLİĞİ, PATENCİ CEM), her birinin başlangıç silahı, huyu ve kendi bağırışı var. YOKUŞ: her kazanış bir basamak açar (8), her basamak yeni bir dert ekler ve bağcığı artırır.
- BAĞIR [Space]: tek savaş tuşu. Boss'un vuruş çubuğunun sonundaki yeşil payda (`PERFECT` 0.6 sn) bağırınca vuruş kendisine iade edilir; erken bağırınca vuruş sürer. SAKIZ'ın midesinden de çıkarır. Çubuk dolunca aynı tuş UCUBE ANI'nı başlatır.
- Yol olayları (17, `EVENTS`): slop kamyonu, berber, define arayan Halis, tefeci, beşik, geçen seferki kendi mezarın. Pembe seçenek yalnız doğru organ varsa görünür. Bazıları geri döner.
- Kaos: her yerin ortasında biri: DÜĞÜN KONVOYU, ELEKTRİK KESİK, YERÇEKİMİ İZİNDE, KARGO YAĞMURU, ORGANLAR GREVDE. Sonra azman, İZDİHAM, Boss.
- Boss'lar 3'er hâl, her yerde iki tane (`BOSSES`; ilk koşuda baştaki gelir):
  - DÜĞÜM organ bağlar. ÇEKECEK eşyanı rafa sıyırır (geri tıkla, giy), sürüyü üstüne kaşıklar, ikinci hâlinde vuruş çubuğu bir kez geri kaçar (`fake`).
  - SAKIZ silahı çalar, yutar ve balon şişirir. ÇAMAŞIR ANA dertleri yıkar, sürüyü sabunlar, yanındakileri yutup iyileşir. Yanı boşsa aç kalıp kendi kabuğunu yer, BOMBA yutarsa ağzında patlar. Son hâlinde tepene atlar.
  - SOL TEK sende hangi organ varsa onu çıkarır. SÜPÜRGE en güvendiğin haminin hediyelerini 9 saniye çeker (`sucked`, `gift()` 0 döner, `rank()` alınmış kademeyi verir), kabuğu kırılınca ya da vuruşu iade edilince geri gelir; torbası patlayınca silah yarım vurur (`dust`); TURBO'yu yalnız UCUBE ANI keser.
- Tuşlar: [Space] BAĞIR, [E] hız x1-x3, [1-5] yol, kart, hediye, seçenek ve raf, sol tık giy, sağ tık ye. Öğretici her şeyi ilk olduğunda tek cümleyle söyler (`LINES`, `_once`).
- Denge (29.12.2026, robotla, büyüyen mahalle, yokuş 0; satır başına 13-21 koşu, kabaca oku). Orta ustalık (vuruşların %60'ını iade eder): dert %30, karışık %21, organ %15, YALNIZ HASAR %9. İyi ustalık (%90, son Boss yumuşatılmadan önce): organ %38, dert %35, karışık %26, yalnız hasar %26. İlk kazanç çoğunlukla 1-5. koşuda, koşu 6-9 dk. Boss dövüşü sırayla 25, 60, 70 sn; her yerin iki Boss'u birbirine yakın zorluktadır.
  - Yeniden ölçmek için robot: `yol.skill` iade payı, `yol.style` yalniz | hasar | organ | dert | can (`LEAN`). `yalniz` çıktığı an hasar kartını alır, başka şeye bakmaz: en iyi sonuç onun olursa denge bozulmuş demektir.
- Kural `w4_yol.gd`, tablolar `w4_bilgi.gd`, pencere `w4_game.gd` ve `w4_mahalle.gd`, kayıt `user://sloppy_world4.json` (sürüm 4; eski köyün evleri dükkân olarak taşınır, sığmayanın parası bağcık olur). Çizim `tools/build_w4_ucube.py` (beden, organ, eşya, olay), `build_w4_hami.py` (hami, hediye, huy, hava, dükkân, kahraman kafası, kabuk), `build_w4.py` (zemin, düşman, Boss).

## World 5: yeni yön (29.12.2026, seçim bekliyor)

- Kullanıcı itch.io'daki incremental + roguelike oyunlarına, tırtsalar Dead Cells gibilere bakıp "bunu nasıl incremental yaparız"ın araştırılmasını istedi: [RAPOR.md](../research/world5/RAPOR.md). İlk öneri olan sayı kılıcını reddetti (arşiv: [world5_tasarim.md](../world5_tasarim.md)). Yazı, sayı ya da kelime üstüne kurulu bir silah önerme; elde hissedilen gerçek dövüş istiyor.
- Seçim bekleyen üç fikir [world5_fikirler.md](../world5_fikirler.md): DÖRT DUVAR (vurduğun yöne düşer; önerilen), DİLİM (kestiğin düşer), CEPTEKİ DELİK (sığarsa yutar).
- Oynanır oyuncaklar tek dosyada: `docs/research/world5/fikirler.html`. Tarayıcıda açılır, çizimler ve yazı tipi içine gömülüdür, sesler kodla üretilir. Godot'a bağlı değildir, yalnız fikrin tadını gösterir.
- Oyuncaklardan çıkan dersler, Godot'a geçerken unutma: (1) ilk hareket yapılana kadar düşman saldırmasın, oyuncu ipucunu okurken dövülüyordu; (2) havada çarpışan düşmanlar köşede birbirini sonsuza dek fırlatabiliyor, canı biteni yeniden fırlatma ve uçuşa süre sınırı koy; (3) DİLİM'de ulaşılamayan yerde düşman kalabiliyor, çıkış yolu BOŞLUK'un bağı kendi koparması; (4) DELİK'te lokmanın büyütmesi kat kat azalmazsa boy 30 saniyede 30 metreye fırlıyor.
- Seçilince önce yalnız İLK DİLİM yapılır. Aşağıdaki sıra tabanlı ZEMİN KAT çalışıyor ve duruyor, silinmez.

## World 5: ZEMİN KAT

- Kullanıcı roguelike istedi, esini bize bıraktı: Into the Breach (niyet önceden görünür, itmek vurmaktan iyidir) ve 868-HACK (küçük oda, az tuş).
- Türü kıran kural: CAN YOK, ZEMİN VAR. Darbe odanın en uzak karelerini siler, kalan kare sonraki odaya geçer, bitince düşersin. SİL [sağ tık / F] kareyi üstündekiyle birlikte yok eder; o kare de candır.
- KOPARMA (Neon'un "boğaz kesme"si, oyunun ana hareketi): köprü silinince oyuncudan kopan ada üstündekilerle düşer. Bir düşman 0, iki düşman 3 kare iade eder, üç ve fazlası bedavaya gelir. Boş ada masraftır. Boss'un adası koparsa 4 can kaybeder.
- Hamleden önce sonuç tahtada durur: `preview()` oyunun gerçek bir kopyasını oynatır. SİL'in götüreceği kareler turuncu, düşecek düşmanın üstünde yeşil ok vardır.
- Kırmızı kareler herkesi vurur. Boss'un üstüne düşman itilirse saldırısı yarıda kalır ve 1 kare iade gelir.
- 12 oda üç kattır: MASAÜSTÜ, KAYIT DEFTERİ, SIFIRINCI SEKTÖR. Kapıda BOŞLUK 2, 3, 4 kare kira keser. 7 düşman, 6 özel kare, Veri Küpü, sunak, 4 disk.
- SOFRA (4. ve 9. oda) kaos anıdır: üç ada, bol düşman, her tur bir SİL.
- TEZGÂH (3., 7. ve 11. oda; fikir Codex'in kayan halısı): zemin sıra sıra çekilir, düşman yerinde kalır, altı boşalan düşer, kenardan çıkan kare karşıdan gelir. Çerçevedeki ok ya da [Shift] + yön; bir tur harcar. 7. odada karşı sıra ters kayar, 11. odada yatay adım iki karedir. Büyüme çerçevenin içinde kalır.
- GÜNLÜK KOŞU (fikir Codex'in): `day` doluyken zar her odanın başında tarihe göre kurulur (`_reseed`). Herkes 1.44 MB diskle, günün yamasıyla başlar; bitiriş, disk ve ders karışmaz, macera ilerlemesi de değişmez. Aynı odaya farklı zeminle gelen aynı şeklin küçüğünü ya da büyüğünü görür. Puan `SCORES` tablosunda, rekorlar yalnız bu bilgisayarın kaydında (`days`, son 60 gün). Girişte 2. oda geçilince ya da ilk ada kopunca görünür. Hile kullanılan koşu rekor yazmaz (`clean`).
- Kurallar kendi zarını (`_rng`) kullanır, genel `randi()` KULLANMA: geri alma zarı da geri sarar, günlük koşu bozulmaz.
- Yamalar: 12 yama, 8 kaynaşma, 3 son kaynaşma. Uygun iki yama bulununca kendiliğinden kaynaşır. Yama yalnız `PATCH_ROOMS` odalarında çıkar, ötekiler kumanya verir; her odada çıkınca bütün koşular aynı bitiyordu.
- Boss'lar: BİRLEŞTİRİCİ 2 hâl, FORMAT 3 hâl (HIZLI FORMAT, TAM FORMAT, SIFIRLAMA), canı 18. FORMAT vurduğunda oyuncunun dört yanındaki kareyi bırakır: kullanıcı çapraz desende tek karede kalıp hep "bekle"ye basıyordu. Boss itilmez.
- Oda 18 turu geçerse BOŞLUK acıkır, iki turda bir kare yer: beklemeyi önler, KALDIRMA (robot 3000 tur takılıyordu). Acıkınca kare iadesi de durur ve Boss'un bastığı kareyi yemez: yoksa beklemek Boss'u bedavaya öldürüyordu.
- Ders 2. odadadır: üç düşman karşı adada, arada tek köprü. Oyuncu bir kez koparınca bir daha gelmez.
- Anlatıcı BOŞLUK: zeminin altındaki kibar karanlık.
- Robot 1.44 MB ile 360 koşunun yarısını bitirdi (FORMAT düzeltmesinden sonra); öbür disklerle, düzeltmeden önce, 60'ar koşuda BOZUK SEKTÖR %50, ÇİFT TARAFLI %43, SANAL BELLEK %47, günlük koşu %27 (orta puan 7955). Ölümlerin hepsi Boss odalarında. 60 koşu ±13 puan oynar, denge değiştirirken 300 koşu ölç. İnsanla ölçülmedi.
- Kural `scripts/w5/w5_oda.gd`, pencere `w5_game.gd`, kayıt `user://sloppy_world5.json`. Çizim `tools/build_w5.py`, ses `tools/build_sfx5.py`.

## Giriş ve denetim

- [Bağımsız W5](../codex5/README.md) için `docs/codex5/ZeminKat.exe`. Macera ve Günlük modunda beş oda, 19 dalga, ters bağlı sıralar ve sütunlar, çift yatay adım, iki düğümlü Sökücü. Desen modunda 10 bulmaca, 1–5 hamle. Rekor, zafer, çözüm ve ses tercihi ayrı `user://dokuma.cfg` içinde. Pencereli bitiriş, on çözüm ve 400 rastgele koşu geçti. 900 denge koşusunda anlık kaybı seçen 3/300, anahtara yönelen 201/300, dalga sayısını gözeten 197/300 bitirdi. İnsanla denenmedi.

- [Yeni bağımsız W4](../codex4/README.md) tek başına `docs/codex4/YuruBakalim.exe` ile açılır. Ana oyunun W4'ünü değiştirmez. İki sağ tık mandalı basılan kartı çevirir. Çift Adım aynı anda ev ve taş çalıştırır, darbeyi siler. Altı rakip, iki eşya seçimi, dokuz ikili, 14 ses. Köy yalnız oturum boyunca kalır. Godot 4.8'de 225 denge koşusu, 800 rastgele koşu, ses ve fare testleri yapıldı. Aktif robot dokuz çiftin tümüyle en geç ikinci koşuda kazandı. İnsanla denenmedi.

- Claude için ayrı proje [Codex Deneme Masası](../codex45/README.md). Klasördeki `.gdignore` ana projeden ayırır. W4 ev/taş dönüşümü, W5 kayan halı ve sökük sıra. Ana oyuna ve kayıtlara bağlı değil. Godot 4.8'de iki kural testi, 600 W5 koşusu ve pencereli tıklama testi geçti. Komutlar ve sınırlar paketin README dosyasında.

- Gerçek açılış şartı YOK. F1 panelindeki W4/W5 ya da World 3'ün F2'sindeki ilk iki satırla girilir. Bir kez girilince kayıt oluşur ve ana menüde düğmesi görünür. İçerideyken F2: Boss'lara atla, para/kare ver, öbür dünyaya geç.
- `tools/w45_check.tscn`: `test` (kurallar), `w4 14 1` ve `w5 40 1 [disk ya da gunluk]` (robot), `resim <klasör> [w4a, w4b, w4c ya da w5]` (gerçek pencere, fare ve klavye olaylarıyla), `gecis` (dünyalar arası sahne değişimi).

## Neon ve Codex'ten ne alındı

- 28.12.2026'da iki paket incelendi: Codex `docs/codex4`, `docs/codex45`; Neon (Antigravity'deki Gemini 4 Neon) `docs/bekleyen_w45`. İkisi de eski taş dizme W4'ünü geliştiriyordu; fikirleri Kırkayak sürümüne taşınmıştı, o sürüm bırakılınca (ayak tutma, iz) onlar da gitti.
- Alınmayanlar: Codex'in ev/taş çeviren kartları, Neon'un taş örsü, zemin bölgeleri ve rota çatalı. Hepsi dizme oyununa ait.
- World 5 için Neon'un `docs/bekleyen_w45/w5*` paketi ve dört ayrı git çalışma ağacındaki (`swarm-w5-*`) birleştirilmemiş `docs/sloppy5` işi okundu. Kod kopyalanmadı, fikirler oyunun kendi kurallarıyla yeniden yazıldı. O ağaçlar duruyor, silme.
- World 5'e alınanlar: ada koparma, kesin önizleme, özel kareler, kaynaşan yamalar, diskler, geri alma [Q], Veri Küpü, sunak, PİSTON ve MIKNATIS, üç katın renkleri, ciddileşen anlatıcı, hâl değiştiren Boss.
- World 5'e alınmayanlar: Neon'un hazır ses ve çizim kodu (oyunun kendi üreticileri kullanıldı) ve ayrı pencere düzeni.

- Codex'in yenilenen bağımsız W5'inden (`docs/codex5`) kayan zemin TEZGÂH odaları olarak alındı. Günlük modu da alındı. Alınmayanlar: 10 desen bulmacası, kahramanı ve arka planı.

## Eksikler

- World 4: adım ve yeni özelliklerin sesleri kendinin (`tools/build_sfx4.py`, 32 ses, kimse dinlemedi); Boss, kart ve para sesleri ile müzik World 3'ün.
- World 5: çizim ve 19 ses kendinin, sesleri kimse dinlemedi. Müzik World 3'ün.
- World 3'ten köprü (film, açılış şartı) ve son sahne yok.
