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

## Kontrol
A/D ya da ok tuşları yürür, W/S iner çıkar, fare yönü keser, sol tık bıçak (basılı tutunca sürer). Merdivende basamak satın almak ve kapı açmak: üstüne yürü, otomatik öder.

## Ana mekanik: FARKLI KAYDET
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
| RAY | Avlar bir hatta dizilip kendiliğinden bıçağa gelir |
| KAVGA | Çarpışan iki av kapışır, kazanan ikisinin ganimetini taşır |

## Katlar
| # | Klasör | Odalar ve kuralları | Boss |
|---|---|---|---|
| 1 | Masaüstü | Kısayol Otlağı (YUVARLA), Pencere Bahçesi (BÜYÜME) | ÜCRETSİZ_FULL_KURULUM.EXE |
| 2 | İndirilenler | İndirme Şelalesi (TEKRAR), Zip Mağarası (BULAŞMA) | |
| 3 | Resimlerim | Altı Parmak Galerisi (MIKNATIS), Boş Tuval (YERÇEKİMİ YOK) | |
| 4 | Program Dosyaları | Güncelleme Bandı (RAY), Çakışma Arenası (KAVGA) | |
| 5 | Sistem | iki kural birden kabul eden oda | SEN - Kopya (2) SON |

Her katta ayrıca: geliştirme panosu (duvarda, üstüne yürünür), yürünerek alınan ağaç, YAVRU (otomatik avlanan köpek yavrusu), kat sonunda BİÇİMLENDİR (katı sil, kalıcı çarpan al).

## Anlatıcı: BULDOK
BUL + .DOC. Sarkık yanaklı, gözleri ayrı yere bakan, büyüteci ters tutan arama köpeği. Aradığını değil yanındakini getirir. LOCK IN olunca gerçek bir av köpeği: gergin, keskin, tek cümle konuşur.

## İlk oynanır parça (önce bu)
Masaüstü ve İndirilenler: merdiven, 4 oda, 4 kural (12 karışım, hepsinin adı var), her odanın parası ve 3'er geliştirmesi, YAVRU, ağaç (en az 20 kart), ilk Boss, Buldok'un tanıtımı. Yapıştırma ilk iki dakikada yaşanır. Hedef süre 20-30 dakika.

## Teknik
- Kendi sahnesi `scenes/world3.tscn`, kodu `scripts/w3/`, kaydı `user://sloppy_world3.json`, verisi `resources/w3/` (üreticisi `tools/build_world3.py`), çizimi `assets/sprites/w3/` (üreticisi `tools/build_cast3.py`).
- UI iskeleti ve renk anlamları `RetroUI`'dan gelir, burada olmayan renk kurulmaz.
- Denetim: `tools/w3_check.tscn` (başsız, test + denge robotu), `tools/w3_shots.tscn` (ekran görüntüsü).
