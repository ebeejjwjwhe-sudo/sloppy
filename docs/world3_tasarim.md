# World 3: MASAÜSTÜ AVI

Önce docs/lore.md okunur. Çıkış noktası Roblox oyunu Depth Incremental'ın döngüsü ve hissidir (kullanıcının videosu, 25.12.2026); isim, oda, karakter ve çizim kopyalanmaz. Kullanıcı 2D'ye uyarlanmasını, karakterin o evrene yakışmasını ve AVCI mantığını istedi: aşağı in, dosyaların arasındaki slop'ları katlet.

## Referanstan aldığımız his
1. Sıradaki kapı hep görünür: "orada ne var?"
2. Eski oda çöpe gitmez, otomatikleşip arkada para basar.
3. Birkaç dakikada bir yapılan iş değişir. Her odanın kendi parası vardır ve o para üsttekileri de büyütür.

Almadıklarımız: gerçek parayla çarpan, saatlerce bekleten ödül, günlük seri, unvan çekilişi.

## Görünüş: yandan kesit
Ekran bilgisayarın **kesitidir**, karınca yuvası gibi. Ortada aşağı inen merdiven boşluğu, iki yanında odalar. Her oda bir **klasör penceresidir**: başlık çubuğu, X düğmesi, içinde kendi ışığı ve dekoru. Kilitli odanın camı buğuludur, içindekilerin karaltısı kıpırdar. Üstte derinlik göstergesi (`C:\Masaüstü\İndirilenler`).

**Oyuncu: Avcı Disket.** World 2'nin çöpünden çıkmış, artık MB'lık. Metal sürgüsü yüzünü örten siperlik, yırtık çöp poşetinden pelerin, elinde imleç okundan bir bıçak. Ucube ama havalı: siluetinden tanınmalı. Koşar, zıplar, keser, merdivende kayar.

**Çizim nesli 3:** World 2'nin hacmi üstüne gerçek zamanlı ışık ve gölge (PointLight2D, CanvasModulate), ön ve arka derinlik katmanları, akıcı kare animasyonu (koşu en az 6 kare).

## Güncel karar (26.12.2026)
Kullanıcı parkurun her katta tekrar etmesini sıkıcı buldu ve sevilen türlerin ucube halini istedi: balık tutma, tek katta parkur, arkadan nişancı; kalan dördünü bana bıraktı. Bu yüzden her kat ayrı bir oyundur (tablo: docs/notlar/world3.md "Yeni düzen"). İskelet aynı kaldı: merdiven, oda başına para, kural kopyalama, Boss, Baki.
- Kat = bilinen bir tür + o türü bozan tek kaotik fikir + 4-6 dakikalık ilerleme.
- Geliştirme yalnız sayı değildir: her katta 6 UCUBE geliştirme oyunun içine olay sokar ve bir bedeli vardır.
- İki geliştirme (KOMBO) ya da form + geliştirme (BAKİ KOMBO) yeni bir davranış açar.
- Hiçbir şey üstüne basınca alınmaz: oku, sonra [E].
- Göl (27.12.2026): klasik olta çubuğu kalktı. Kaotik fikir "büyük balık küçük balığı yutar, yutulan sensin"; bir turda üç ayrı hareket var (yüz, çek, havada aç).
- "Klasik" bölümler aşağıda yalnız kaynak için durur; çelişirse bu bölüm geçerlidir.

## Kontrol
A/D ya da ok tuşları yürür, W/S iner çıkar, fare yönü keser, sol tık bıçak (basılı tutunca sürer). Basamak, kapı, tezgâh ve kat makinesi [E] ile kullanılır.

## PARKUR (yalnız 2. kat; 25.12.2026 kararı, 26.12.2026'da daraltıldı)
Kullanıcı World 3'ün baştan sona kesmekten ibaret olmasını istemedi; IGTAP gibi parkurun incremental ile iç içe geçmesini istedi. Yalnız fikir alınır: isim, pist, karakter kopyalanmaz.
- On altı parkur Parkur Salonu'nun haritasından seçilir: MASAÜSTÜM, İNDİRİLENLER, RESİMLERİM, SYSTEM32, dörder parkur. Her parkur tek mekanik öğretir, son parkur hepsini karıştırır. Zeminler dosya pencereleri, tuzaklar kırmızı X, yükleniyor çemberi, ZIP presi, güvenlik duvarı, 99+ balonu. Düşen son disket noktasına döner, saat durmaz.
- İlk tur bir HAREKET verir; sıradaki parkur onsuz açılmaz: duvar zıplaması, çift zıplama, atılma, turbo, sonra cebe giren .dll'ler ve küçük güçler.
- İlk tur aynı zamanda **SEN - Kopya** doğurur: en iyi turunu senin yerine koşar ve para basar. Hızlanırsan kopyalar da hızlanır. Kopyanın kopyası gitgide bozulur (ters kafa, fazla göz). Son Boss "SEN - Kopya (2)"yi buradan duyururuz.
- Kopyanın kafasına basınca zıplarsın: satın aldığın kopya aynı zamanda merdivendir.
- Yapıştırılan kural kopyaları da etkiler (YUVARLA hızlandırır, BÜYÜME büyütür).
- Beş kez aynı yerde düşene Buldok taşımayı teklif eder (+8 sn). Kimse takılıp kalmaz.
- Her pistte bir gizli altın kısayol: bütün gelir kalıcı +%10.

## Tezgâhlar
Odadaki tezgâhta ve katın içinde [E] ile açılan pencere: resim, ad, fiyat, "şimdi > sonra", ucubenin bedeli. Buldok en uygununa pati koyar.

## İkinci mekanik: FARKLI KAYDET
Her odanın bir **KURALI** vardır. Disket odanın duvarındaki dosyadan kuralı KOPYALAR [C], başka odada YAPIŞTIRIR [V]. Kural orada da çalışır ve oda onun rengine bürünür.
- Başta bir kural taşır, bir yere yapıştırır. Kapasite (KB) geliştirmeyle artar.
- Yapıştırılan kural sökülene kadar o odada kalır; oda otomatikken de çalışır. Karar: az sayıdaki kopyayı nereye koymalı?
- Kural kendi odasına yapıştırılamaz. Her oda + kural ikilisinin ucube bir adı ve ilk bulunuş ödülü vardır.
- Karışım çarpanları TOPLANIR, birbirini çarpmaz.

| Kural | Ne yapar |
|---|---|
| YUVARLA | Ölen av yere yapışıp top olur; top yuvarlanıp öbürlerini ezer, büyüdükçe değerlenir |
| TEKRAR | Her ölüm bir saniye sonra hayalet olarak bir kez daha yaşanır ve ödülünü verir |
| BÜYÜME | Bekleyen av şişer; büyüğü çok daha değerli ama daha tehlikelidir |
| BULAŞMA | Vurulan av işaretlenir, ölünce işareti yanındakilere sıçrar |
| MIKNATIS | Ganimet ve küçük avlar sana çekilir |
| YERÇEKİMİ YOK | Her şey havada süzülür, vuruş savurur |
| KAVGA | Çarpışan iki av kapışır, kazanan ikisinin ganimetini taşır |


## Anlatıcı: BULDOK
BUL + .DOC. Sarkık yanaklı, gözleri ayrı yere bakan, büyüteci ters tutan arama köpeği. Aradığını değil yanındakini getirir. LOCK IN olunca gerçek bir av köpeği: gergin, keskin, tek cümle konuşur.

## Teknik
- Kendi sahnesi `scenes/world3.tscn`, kodu `scripts/w3/`, kaydı `user://sloppy_world3.json`, verisi `resources/w3/` (üreticisi `tools/build_world3.py`), çizimi `assets/sprites/w3/` (üreticisi `tools/build_cast3.py`).
- UI iskeleti ve renk anlamları `RetroUI`'dan gelir, burada olmayan renk kurulmaz.
- Denetim: `tools/w3_check.tscn` (başsız, test + denge robotu), `tools/w3_shots.tscn` (ekran görüntüsü).
