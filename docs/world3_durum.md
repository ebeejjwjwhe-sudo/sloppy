# World 3 durum

Tasarım: docs/world3_tasarim.md. Kod: scripts/w3/, sahne: scenes/world3.tscn, veri: resources/w3/ (üretici tools/build_world3.py veri), manzara: tools/build_world3.py resim, karakter: tools/build_cast3.py.

## Oynanan
Film ve Buldok'un tanıtımı, merdiven, 4 oda ve avları, her odanın parkuru (4 pist, 4 hareket, kopyalar, madalya, gizli altın), basmalı tezgâhlar, yavru, kapılar, FARKLI KAYDET (4 kural, 12 karışım, defter [I]), 27 kart [TAB], Boss (5 hamle, yarıda öfke, yenilgi, zafer ödülü), sesler, kart simgeleri, SİNEMA (film ve konuşmaları yeniden izleme), ayrı kayıt, F1, ESC.

## Kalan
- Parkurun kendi sesleri yok, var olan w3_ seslerini kullanır.
- Odaların ön (yakın) paralaks katmanı oda_<id>_on.png yok, kod hazır. Manzaraların yüzey yönü (_n) sayfası yok.
- "Devamı" kapısı yalnız Buldok'u konuşturur; 3. kat yok.
- Denge yalnız robotla ölçüldü (27.5-29.5 dk). Parkurların zorluğunu insan denemedi: robot hepsini bitiriyor ama eli titremez.

## Deneme
- F6: res://scenes/world3.tscn
- Kurallar: --headless res://tools/w3_check.tscn -- test
- Denge: --headless res://tools/w3_check.tscn -- denge <tohum>   (W3_IZ=1 ortam değişkeni robotun izini basar)
- Parkur bitirilebilir mi: --headless res://tools/w3_track_bot.tscn -- <0-3> [altin]   (W3_IZ=1 durakları basar)
- Canlı: res://tools/w3_shots.tscn -- <klasör> canli | karisim | sinema   (gerçek karelerle; silinmiş nesne hatalarını yalnız bu görür)
- Görüntü: res://tools/w3_shots.tscn -- <klasör> [sahne adları]