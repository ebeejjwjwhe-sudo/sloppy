# World 3 durum

Tasarım: docs/world3_tasarim.md. Kod: scripts/w3/, sahne: scenes/world3.tscn, veri: resources/w3/ (üretici tools/build_world3.py veri), manzara: tools/build_world3.py resim, karakter: tools/build_cast3.py.

## Oynanan
Boss'tan sonra ikinci kuyu: Altı Parmak Galerisi, Boş Tuval, Güncelleme Bandı, Çakışma Arenası (4 yeni oda, para, parkur, hareket; 16 yeni karışım, 8 yeni kart). Gardırop: 13 kostüm, 8 iz (defterde KILIK). Odaların ön paralaks katmanı ve 3. kat parkur sesleri var.

İlk kuyu: 
Film ve Buldok'un tanıtımı, merdiven, 4 oda ve avları, her odanın parkuru (4 pist, 4 hareket, kopyalar, madalya, gizli altın), basmalı tezgâhlar, yavru, kapılar, FARKLI KAYDET (4 kural, 12 karışım, defter [I]), 27 kart [TAB], Boss (5 hamle, yarıda öfke, yenilgi, zafer ödülü), sesler, kart simgeleri, SİNEMA (film ve konuşmaları yeniden izleme), ayrı kayıt, F1, ESC.

Merdivende BAKİ.BAK: tanıtım filmi, hatıra biriktirme, 5 form ([R]) ve kılıkları, 7 kart (toplam 42), Buldok'un dersi. Ayrıntı: docs/notlar/world3.md.

## Kalan
- Baki'nin kendi sesleri yok; formların tadını insan denemedi.
- İlk 4 parkurun ve 4. katın kendi sesleri yok, var olan w3_ seslerini kullanır.
- 3. katın Boss'u BAŞYAPIT: resmi ve sesleri hazır, dövüş kodu yok.
- KAVGA beşinci yapıştırma kuralıdır, dosyası Çakışma Arenası'ndadır (toplam 36 karışım). Galeri, Tuval ve Bant odalarının kendi kuralı yok (MIKNATIS, YERÇEKİMİ YOK, RAY yapılmadı). Taslaktaki 36 karttan 8'i sadeleştirilip kodlandı.
- Manzaraların yüzey yönü (_n) sayfası yok.
- Arenanın sağ kapısı süstür, yol merdivenin altındadır. Çakışma Arenası şimdilik en diptir.
- Denge yalnız robotla ölçüldü (Boss'a kadar 27.5-28.8 dk, dip 52.4 dk). Parkurların zorluğunu insan denemedi: robot hepsini bitiriyor ama eli titremez.

## Deneme
- F6: res://scenes/world3.tscn
- Kurallar: --headless res://tools/w3_check.tscn -- test
- Denge: --headless res://tools/w3_check.tscn -- denge <tohum>   (W3_IZ=1 ortam değişkeni robotun izini basar)
- Parkur bitirilebilir mi: --headless res://tools/w3_track_bot.tscn -- <0-3> [altin]   (W3_IZ=1 durakları basar)
- Canlı: res://tools/w3_shots.tscn -- <klasör> canli | karisim | sinema   (gerçek karelerle; silinmiş nesne hatalarını yalnız bu görür)
- Görüntü: res://tools/w3_shots.tscn -- <klasör> [sahne adları]