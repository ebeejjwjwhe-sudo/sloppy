# World 3 durum

Tasarım: docs/world3_tasarim.md. Kurallar ve denetim komutları: docs/notlar/world3.md. Kod scripts/w3/ (kat oyunları scripts/w3/kat/), sahne scenes/world3.tscn, veri resources/w3/ (üretici tools/build_world3.py).

## Oynanan
- 7 kat, 7 ayrı oyun: İndirme Gölü (kancayı yutan balık ol, daha büyüğüne yutul), Parkur Salonu (4 klasörde 16 parkur), Slop Poligonu (arkadan nişancı), Dev Madeni (matkapla devin içinde yüz, kendi izini kapatıp koca parçalar kes), Boss, Kuzuların İntikamı (hayatta kalma), Sistem Piyangosu (top tahtası), Slop Büfe (aşçılık).
- Geliştirmeler [E] ile alınır, yanından geçmek almaz. Her katta 6 UCUBE geliştirme, kombolar, her form için bir BAKİ KOMBO.
- FARKLI KAYDET: 7 kural, 42 karışım; Buldok ikinci katta göstererek anlatır.
- KATALOG [I] her şeyi yazar. Defterde [TAB] 42 kart var. Gardıropta varsayılan Disket dışında 22 kostüm ve 9 iz var. Yine Şakir ve Saatçi, Baki'nin beş formuyla değişir. SİNEMA.
- İndirme Gölü'nde 4 derinlik, 24 balık (8 ayrı sürüş, 6 ayrı yutma huyu), 12 olay, 14 geliştirme, dev midesi ve gölün tıpası var. Tıpa çekilince daha pahalı yeni bir göl gelir.
- Dev Madeni'nde beş katman, 14 yutulmuş dev eşya, 5 yaratık, 8 olay, 16 geliştirme, Hapşu ve Taş Kalp var. Kalbi çalınca başka renkte, daha sert bir dev gelir.
- İlk Boss kurulum penceresi: attığı her şey sağ tıkla çizilip kesilir ve ona döner; kestikçe kombo uzar, makas hızlanır. Üç form, her formda pencere kesilir, sonunda deliren bir ekran kafa kalır. İlk girişte oynatarak öğretir.
- Her katın 7 işlik GEÇİŞ FİŞİ var: 5 iş yolu açar, her iş bir basamak, 7 iş bir yavru verir. Kapı parayla açılır.
- Kuzuların İntikamı'nda silah tarifleri var: 4 huy, 6 tepkime, 4 çift, 8 evrim, 6 kaynaşma, 3 son kaynaşma. Hepsi KATALOG'un TARİFLER sekmesinde.
- Sistem Piyangosu'nda çiviler topa iskambil kâğıdı takar: 4 takım, 7 el, 4 bağ, 12 evrim, 6 kaynaşma, 3 son çivi. Kurulan tahta kayda yazılır.
- Slop Büfe'de tabak müşteriye giderken tezgâhtaki 5 aletin üstünden geçer: 4 tat, 6 lezzet, 4 çift, 3 tabak, 8 evrim, 6 kaynaşma, 3 son alet. Aletlerin sırası önemlidir, kurulan hat kayda yazılır.
- Slop Poligonu'nda slop'u nasıl vurduğun önemlidir: 12 numara şarjöre 4 cins mermi koyar, iki mermi 10 özel atıştan birini açar. 8 silah balonla iner, 8 evrim, koli bandıyla 6 kaynaşma, 3 son silah var. Kılıf (3 silah) kayda yazılır.
- 5. işte kat bir kez 32 saniye çıldırır (COŞKU): ekran çatlar, başka katların yaratıkları basar, KAOS yükselir. Sonra alt katın yaratığı zeminden kafasını uzatır.
- Merdivende BAKİ.BAK: 5 form, 7 kart, ders.

## Kalan
- Kullanıcı baştan sona oynadı; sıralı iş listesi docs/notlar/yapilacaklar.md "World 3". Süre yalnız robotla ölçüldü.
- Maden ve göl dışındaki yeni katların kendi sesi yok, var olan w3_ sesleri çalıyor. Baki'nin de kendi sesi yok.
- İkinci kuyunun Boss'u BAŞYAPIT `main`'de yok (`origin/duet`'te bitmiş hali var, eski düzene göre yazılmış).
- RAY kuralı yapılmadı.
- Manzaraların yüzey yönü (_n) sayfası yok.
