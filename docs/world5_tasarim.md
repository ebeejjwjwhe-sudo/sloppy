# World 5: ZEMİN KAT, SAYIN APARTMANI (tasarım, 29.12.2026)

Durum: RAFA KALKTI (29.12.2026). Kullanıcı bu fikri istemedi, Dead Cells'e daha yakın üç yeni fikir istedi: [world5_fikirler.md](world5_fikirler.md). Bu belge yalnız arşivdir, kodu yazılmadı. Şimdiki ZEMİN KAT (sıra tabanlı ada koparma) duruyor, silinmedi. Araştırması: [RAPOR.md](research/world5/RAPOR.md). Tempo hesabı: [sayi_robot.py](research/world5/sayi_robot.py). Kuralı gösteren oyuncak: [sayi_kilici.html](research/world5/sayi_kilici.html) (tarayıcıda aç).

## Tek cümle

**Kılıcın bir sayı. Sayını oku, ne diyorsa o olur.**

Yandan görünen, hızlı, kılıçlı bir koşu (Dead Cells tadı). Kılıç gerçekten rakamlardan yapılmış. Vurdukça sayı Türkçe okunur: her kelime bir vuruş, her vuruşun hasarı sayının tamamı.

| Sayın | Okunuşu | Ne olur |
|---|---|---|
| 1 | BİR | Tek kişiye saplar |
| 10 | ON | On numara şut: 1, yanındaki 0'a top gibi vurur |
| 47 | KIRK, YEDİ | Önce kırar, sonra yer |
| 74 | YETMİŞ, DÖRT | "Bu kadarı yetmiş" deyip bitirir, sonra sandalyeye oturtur |
| 100 | YÜZ | Dalga gelir: sen yüzersin, onlar sürüklenir |
| 1.000 | BİN | Sayına biner, ezersin. Üç sıfır üç tekerlek |
| 4.742 | DÖRT, BİN, YEDİ, YÜZ, KIRK, İKİ | Altı vuruşluk kombo |

## Neden incremental'a tam oturuyor

- Oyuncuların sık şikâyeti: yükseltme yalnız sayı, oyun aynı kalıyor. Burada **sayı büyüyünce kombo da uzar**: 1 hanede ortalama 1 kelime, 2'de 2, 3'te 4, 4'te 5, 5'te 6, 6'da 8, 7'de 10.
- Yeni hane hem 10 kat hasar hem yeni hareket demek: 2. hane ONLAR'ı, 3. hane YÜZ'ü, 4. hane BİN'i açar.
- Hesap yok, okuma var. Matematik dersi gibi durmaması için oyuncudan hiç toplama çıkarma istenmez.

## Altı kural

1. **Oku.** Sol tık basılı durdukça kelimeler sırayla vurur. Yarım saniye bırakırsan baştan okur. Kılıcın üstündeki şeritte sıradaki kelime yanar (karaoke gibi).
2. **Düşman da sayı.** Gövdesi canıdır. Kılıcın ondan büyükse tek vuruşta gider, değilse sayısı küçülür.
3. **Kopar.** Bir vuruşla basamağı düşerse o rakam yere düşer, kılıcına takarsın. Ufak ufak vurursan elinde 1 kalır.
4. **Sıfırı kap.** Ölen düşman 0 olur ve deliğe yuvarlanır. Kaparsan sayının sonuna takılır: 10 kat. Kapmazsan BOŞLUK yer.
5. **Can kelimedir.** Darbe yiyince sıfır olmayan son rakamın fırlar, yerinde 0 kalır, kombondan bir kelime eksilir. 4 saniyede geri kapabilirsin. Hepsi sıfırsa her şey ağırlaşır ve son 4 saniye başlar; onu da kaçırırsan **SIFIRLANDIN**.
6. **Diz.** Tab zamanı yavaşlatır, rakamları sürüklersin. R en büyük sayıyı yapar. Aynı rakamlar başka sırada başka kombodur.

Dizerken dört şey çekişir: sayının büyüklüğü, hangi kelimelerin çıktığı, kaç canın olduğu (sıfır olmayan rakam) ve kurduğun deyimler. Sıfırlı sayı tek kelimeyi tekrarlar: 40 hep KIRK der, hızlı kırar ama tek canlıdır.

## 20 kelime, 20 vuruş

| Birler | Vuruşu | Onlar | Vuruşu |
|---|---|---|---|
| BİR | Tek kişiye saplar, en hızlısı | ON | On numara şut, sıfır top olur |
| İKİ | İki kere vurur | YİRMİ | Yirmilik diş çıkar, ısırır |
| ÜÇ | Noktaları düşer, UÇ olur: gider, döner | OTUZ | Yerden ot biter, ayaklara dolanır |
| DÖRT | Dört ayaklı sandalye: oturtur, sersemletir | KIRK | KIRAR: kalkan, duvar, kilitli kapı |
| BEŞ | Beş parmak: şaplak, uçurur | ELLİ | EL-Lİ: bir elin daha olur, sonraki kelime iki kere okunur |
| ALTI | Yerin altından vurur, kalkana takılmaz | ALTMIŞ | ATMIŞ: tutup başkasının üstüne atar |
| YEDİ | Yedi: küçüğü yutar, rakamını sana getirir | YETMİŞ | "Yetmiş": canı üçte birin altındakini bitirir |
| SEKİZ | Seker: düşmandan düşmana | SEKSEN | Sek sek: kafalarının üstünde sekersin |
| DOKUZ | TOK diye ağır iner. Dokuz canlı: darbede düşmez, ters dönüp 6 olur | DOKSAN | Doksana takar: düşman üst köşeye, gol |

**YÜZ:** dalga. **BİN:** biner, ezersin. Sıfır okunmaz ama eşya olur: 10'da top, 100'de deniz gözlüğü, 1.000'de tekerlek.

## Düşmanlar aynı dili konuşur

Baş basamağı ne diyorsa öyle saldırır: 1 saplar, 2 iki kere vurur, 3 uçar, 4 önden darbe almaz (arkasına geç), 5 seni uçurur, 6 yerin altından çıkar, 7 yere düşen rakamını yer, 8 seker, 9 bir kez öldükten sonra 6 olup kalkar. Başı kopunca sıradaki rakam baş olur, davranışı değişir. Dokuz davranış öğrenen binlerce düşmanı tanır.

İşaretler: **VİRGÜL** sayının içine atlar (4742, 47,42 olur; komboya boş bir "virgül" girer), atılınca düşer, düşmana tekmelenir. **PARANTEZ** kalkandır, ALTI ve KIRK geçer. **YÜZDE** para çalıp kaçar. **ÇARPI** patlayan varildir.

## Bağlı sistem (World 2'deki zincir)

rakam > diziliş (kelime) > KALIN rakam (evrim) > DEYİM ve NUMARA (kaynaşma) > NUMARA DEFTERİ (katalog)

- **KALIN rakam:** aynı rakamdan ikisi üst üste biner, o rakamın iki kelimesi de evrilir. Örnek: 9 DOKUZ DOĞURDU (dokuz küçük 9 saçar), 7 YEDİ BİTİRDİ (kendi boyundakini de yutar), 5 ALKIŞ (iki el birden), 0 SİMİT (bir rakamını geri getirir).
- **ÇUBUK:** rakama bir çubuk ekle, başka rakam olsun (kibrit bulmacası): 1 > 7, 0 > 8, 5 > 6 ya da 9, 3 > 9, 6 ve 9 > 8. Kötü şansı düzeltir.
- **DEYİM:** yan yana gelen kelimeler bilinen bir sözü kurarsa kaynaşır. Uzun sayının içinde geçmesi yeter.

| Sayı | Söz | Ne yapar |
|---|---|---|
| 11 | İLK ON BİR | On bir küçük 1 sahaya çıkar |
| 12 | ON İKİDEN | Şaşmaz, en uzaktakini bulur |
| 21 | 21 PARE TOP | Yirmi bir top atışı |
| 24 | 24 AYAR | Değdiği altın olur, üç kat para |
| 32 | OTUZ İKİ DİŞ | Dev bir sırıtış, kapanır |
| 41 | KIRK BİR KERE | Nazar değmez: sonraki darbe boşa |
| 66 | ALTMIŞ ALTIYA BAĞLADI | Beş düşman bağlanır, birine vuran hepsine vurur |
| 99 | YÜZDE DOKSAN DOKUZ | Yüklenirken takılır: herkes donar |
| 200 | İKİYÜZLÜ | Düşmanlar birbirine döner |
| 10.000 | ON BİN | On kişi bin: dolmuş gelir, ezer |
| 100.000 | YÜZ BİN | Hem yüz hem bin: vapur |

- **NUMARA (2. bölümde açılan telefon):** sağ tık kılıçtaki sayıyı telefon gibi çevirir, kontör ister. 112 ambulans önce ezer sonra iyileştirir. 182 randevu verir, iyileşme 60 saniye sonra gelir. 444 düşmanları müşteri hizmetleri sırasına sokar. 404 "aradığınız düşman bulunamadı". 110 itfaiye hortumu. 144 Disket'in kendi numarası (1.44), bir kez ölümden döndürür. 3310 on saniye rakamın düşmez. 123456 en kötü şifre, her kilidi açar. Boş numara: "Aradığınız numara kullanılmamaktadır", yalnız öndeki düşmanı şaşırtır.
- **NUMARA DEFTERİ:** bulunanlar yazılır, bulunmayanlar "? ?" ve ipucuyla durur. Keşif tahminle olur: oyuncu bildiği bir sayıyı "acaba" diye dener.

Güç verilmeyecek sayılar: ayıp olanlar (BOŞLUK yalnız "Gördüm. Bir şey demiyorum." der), siyasi, dini, tarih ve kanun sayıları.

## Kaos: ENFLASYON

BOŞLUK'un karnı kaçırdığın sıfırlarla dolar. On sıfır yiyince geğirir ve hepsini herkese dağıtır. 30 saniye boyunca 5 saniyede bir herkese bir sıfır: 47 > 470 > 4.700 > 47.000 > 470.000. Rakamların yeri kaydığı için komban her seferinde değişir: KIRK YEDİ > DÖRT YÜZ YETMİŞ > DÖRT BİN YEDİ YÜZ > KIRK YEDİ BİN. Kılıç ekranı boydan boya geçer, duvarlar yıkılır, para yağar. Sonunda "SIFIRLAR ATILDI": herkes eski boyuna döner, para sende kalır.

Hanen dolunca fazla sıfır işine yaramaz; o zaman BOŞLUK'u bilerek beslersin. Her koşuda en az bir kez olur. Sonraki bölümlerin kaosu: TERS KAT (yerçekimi ters, 6 ile 9 yer değiştirir), ÇARPIM TABLOSU (iki sürü çarpışır, sayıları çarpılır).

## Incremental katmanları

1. **Vuruş:** kestiğin can kadar para. Her kat bir öncekinin 10 katını verir.
2. **Koşu:** 7 kat: birler, onlar, yüzler ... milyonlar. Her 3 katta bir o koşuluk +1 hane.
3. **KAPICI:** katlar arasında bekler. Ona bıraktığın rakam ölünce gitmez: şimdi zayıflarsın, sonra zengin olursun.
4. **APARTMAN:** eve gelen rakamlar kapı numarana yazılır. Kapında 742 yazıyorsa oynadığın her 10 saniyede 742 kira gelir. Oyun kapalıyken ya da beklerken gelmez.
5. **HANE:** yıldız geliştirme. 20 bin, 600 bin, 9 milyon. Kartı sonucu söyler: "+1 HANE: 10 kat hasar, kombona YÜZ girer".
6. **ASANSÖR:** tek vuruşta geçtiğin katları atlar, parasını yine verir.
7. **SIFIR ATMA:** aşağıda.

Öbür geliştirmeler de hareket ya da kural verir, düz yüzde yok: MIKNATIS (sıfırlar sana yuvarlanır), CEP (yedek rakam taşı), DALIŞ (tepeden inersen baş rakamı bütün koparırsın), KULP (1 yerine 2 ya da 3 ile başla), UZUN KOL (düşeni geri kapma süresi). Ölünce para kalır, hemen harcanır.

Dead Cells kapıları: SÜRELİ KAPI (hızlı gelene açık), LANETLİ KAPI (on düşman boyunca rakam düşürme, yoksa SIFIRLANDIN), DAİRE KAPISI (kapıda yazan rakam kılıcında varsa açılır). İstemeyen geçip gider.

## SIFIR ATMA (prestij) ve dört bölüm

Çatıya, yani 1.000.000'a varınca paradan altı sıfır atılır ([Türkiye 1 Ocak 2005'te gerçekten yaptı](https://uzmanpara.milliyet.com.tr/haber-detay/gundem/tlden-alti-sifir-atilali-10-yil-oldu/10589/)). Para ve haneler sıfırlanır, eski milyon yeni 1 olur; sayılar hiç okunmaz boya gelmez. Kazandığın bir sıfır ömür boyu yanında gezer: 10 kat ve F tuşunda yeni bir hareket.

| Bölüm | Binada yeni | Boss | Kazandığın |
|---|---|---|---|
| 1. ESKİ PARA | Okuma, dizme, ENFLASYON | YUVARLAK | 1. sıfır: HALKA, havaya at, içinden zıpla |
| 2. YENİ PARA | TELEFON, virgüller | NOKTALI VİRGÜL | 2. sıfır: iki teker, BİSİKLET |
| 3. YEPYENİ PARA | TERS KAT, eksi katlar | EŞİTTİR | 3. sıfır: DELİK, yere koy, BOŞLUK yesin |
| 4. SIFIR KİLOMETRE | Hepsi karışık | SONSUZ | 4. ve 5. sıfır; 6'ncısı BOŞLUK |

Hedef: bölüm 11-13 dakika, tamamı 1 saat kadar. Her bölüm yeni kural, yeni Boss ve yeni hareket verir; aynı şeyi yüzde 1 hızlı yapmak yok.

## Boss'lar (her biri üç hal, giderek kaos)

- **YUVARLAK:** küsurat sevmez. Değdiği sayını yuvarlar: 4.742, 5.000 olur, altı kelimelik komban iki kelimeye iner. Sonra ikiye bölünür (biri yukarı, biri aşağı yuvarlar), en son odayı tambur gibi döndürür. İade: tam değerken vur, kendi yuvarlanır (8.214 > 8.000 > 0).
- **NOKTALI VİRGÜL ;)** göz kırpıp laf sokar. Virgülünü sayına sokar, noktasını bomba bırakır, sonunda her yere virgül koyar (kat numarasına, paraya). İade: virgülü tekmele, onun sayısı 84.000 iken 8,4 olsun.
- **EŞİTTİR:** canı hep senin sayın, kombosu hep senin komban. Sonra EŞİT DEĞİL olur, seni tersten okur; en son YAKLAŞIK olur, bir rakamını değiştirir. Çözüm: rakamlarını yere bırakıp ikinizi de zayıflat, geri kapan kazanır. LOCK IN anı.
- **SONSUZ:** apartman yöneticisi, toplantısı hiç bitmez. Canı sonsuz, hasar işlemez. Yorulup yan yatınca dik çevir: 8 olur, canı 8'dir. Kesince iki sıfır düşer.

Dövüşte eksilen rakamlar dövüş bitince geri gelir.

## BOŞLUK ve hikâye (öneri, lore.md'ye işlenmedi)

Yer: HESAP MAKİNESİ'nin içindeki apartman. BOŞLUK kibar ve aç kalır; "Sayın Disket" diye konuşur. Sırrı: o da paradan atılan altı sıfırdan biri. Finalde kılıç kırılır. Önceki hayatında hiç beğeni alamayan Disket öne geçip 1 gibi durur, altı sıfır arkasına dizilir: **1.000.000**.

- İlk söz: "Hoş geldin Sayın Disket. Elin boş gelmişsin. Estağfurullah, benim her yerim boş."
- 1'i verirken: "Al, bu 1. Kimse istemedi. Ucu sivri, dikkat et."
- İlk sıfır: "Onu yiyecektim. Neyse. Arkana tak, on kat edersin."
- İlk darbe: "Rakamın düştü. Dört saniyen var. Beş desem yalan olur, acıktım."
- ENFLASYON: "Pardon. Çok yemişim. Herkese birer sıfır, benden!"
- Bitince: "Sıfırlar atıldı. Hep böyle yaparlar. Atılana kimse nereye gittiğini sormaz."
- Ölüm: "SIFIRLANDIN. Kötü bir şey değil. Bana bak, yıllardır sıfırım."
- Final (gülmeden): "Tek başıma hiçbir şeyim. Yanına geçebilir miyim?"

## İlk üç dakika (yazısız ders)

| An | Oyuncu ne yaşar |
|---|---|
| 0-5 sn | Yere saplı bir 1 bulur, alır. Önünde bir 3 yürüyor. Vurur: BİR! 3 > 2 > 1 > 0 |
| 8 sn | 0 deliğe yuvarlanır, kapar. Kılıç 10 olur: ON! İlk şut, 10 kat hasar |
| 20 sn | Tek rakamlılar tek vuruşta gider, 7'yi takar: 71, YETMİŞ BİR |
| 40 sn | İlk darbe: rakamı fırlar, koşup kapar |
| 60 sn | Çatlak duvar KIRK ister. Tab'la dizer, kırar. İçinden +1 hane çıkar: YÜZ! İlk dalga |
| 2. dk | BOŞLUK geğirir: ENFLASYON |
| 3-4. dk | SIFIRLANDIN. Kapıcı'da ilk alışveriş |

## Kontroller

A/D yürü, Space zıpla, Shift atıl, sol tık (basılı) oku, S + Space aşağı in, E al, Tab diz, R en büyük. Sonra açılanlar: sağ tık ara, F sıfırı kullan. Kılıcın değdiği mermi geri gider; ayrı karşılama tuşu yok.

## Kâğıt hesabı (gerçek oyun değil)

| | Acemi | Orta | İyi |
|---|---|---|---|
| İlk koşu | 1,9 dk, 3 kat | 3,5 dk, 4 kat | 3,9 dk, 4 kat |
| Yalnız sıfır biriktiren | 0,7 dk, 2 kat | 1,2 dk, 2-3 kat | 2,8 dk, 3-4 kat |
| Çatıya ilk varış | 12 dk, 4 koşu | 13 dk, 3 koşu | 11 dk, 3 koşu |

Vuruş süreleri ve darbe şansı varsayım. 4 haneyle başlayan robot yüzde 86-90, 5 haneyle başlayan yüzde 92-100 çatıya varıyor: bir hane çok büyük adım, fiyatı bu yüzden pahalı. Robotta dizilişi değiştirmek hızı pek değiştirmedi; diziliş farkını kalkan, duvar, para ve deyimler yaratmalı. İlk dilimde asıl buna bakılacak.

## İLK DİLİM (yapılacak en küçük şey)

- Üç oda, 3-4 dakika. On kelime tam: BİR, DÖRT, BEŞ, YEDİ, ON, KIRK, ELLİ, YETMİŞ, YÜZ, BİN. Öbür rakamlar düz vurur.
- Dört düşman davranışı (1, 4, 5, 7), yuvarlanan sıfır, düşen rakam, çatlak duvar, Tab ve R, ENFLASYON.
- Tek dükkân ekranı: HANE, MIKNATIS, ASANSÖR.
- F2: SAYI VER (47, 74, 100, 1.000, 4.742, 100.000), +1 HANE, ENFLASYON, DÜŞMAN YAĞDIR, ÖLÜMSÜZ, DÜKKÂN.
- Yok: Boss, telefon, deyim, apartman, SIFIR ATMA.
- Karar: kullanıcı oynayıp "bir daha" diyorsa devam. Demiyorsa burada durulur.

Sonraki adımlar: (2) 20 kelime, deyimler, defter, kapılar. (3) Kapıcı, apartman, kira. (4) YUVARLAK, SIFIR ATMA, 2. bölüm. (5) Kalan bölümler, Boss'lar, final.

Kod yolu: yürüme `scripts/w3/w3_player.gd`'den kopyalanır, sahne `scripts/bolum_sahne.gd` üstüne kurulur. Sayı kuralları (oku, diz, darbe, sıfır) çizimden ayrı bir dosyada durur ki robot oynayabilsin. Eski ZEMİN KAT yerinde kalır; yenisi önce F2'den açılır, beğenilirse yer değiştirir.

## Hangi fikir nereden

| Oyun | Aldığımız |
|---|---|
| Dead Cells | Hızlı hareket, kaybı geri alma, katlar arası Toplayıcı (KAPICI), süreli ve lanetli kapılar |
| Cryptmaster | Düşmandan aldığın parça hem ganimet hem güç |
| Stacked Foes | Alınan parça düşmanın huyunu taşır |
| Shatterfall | Kart sonucu söyler, ilk koşu kısa |
| Squeak!Squeak!!Squeak!!! | Her şey kırılır |
| Rogue Legacy | Her ölümde para harcanır |
| BALL x PIT, World 2 | Evrim, kaynaşma, katalog |
| IGTAP | Ne yapmamalı: bekletme, oyuncunun yerine oynayan kopya |
| Bizim | Sayının okunuşunun kombo olması |

## Riskler

1. **Eğitici oyun gibi görünebilir.** İlk on saniye şaka ve yıkım olmalı, hiç işlem sorusu olmamalı.
2. **Kelime şakası Türkçede çalışır.** İngilizce sürüm ayrı bir sözlük ister ("seven ate").
3. **Uzun sayı küçük ekranda zor okunur.** En çok 7 hane; şeritte tek kelime büyük yazılır.
4. **20 kelime ve "virgül" seslendirme ister.** ElevenLabs kredi harcar, yapmadan önce sorulur. İlk dilim yazı ve bip ile gider.
5. **Denenmeyi bekleyen çok iş var** (World 3 vardiyası, World 4, eski World 5). Bu yüzden ilk dilim küçük tutuldu.
