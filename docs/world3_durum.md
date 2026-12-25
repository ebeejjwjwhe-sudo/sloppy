# World 3 durum

Tasarım: docs/world3_tasarim.md. Kod: scripts/w3/, sahne: scenes/world3.tscn, veri: resources/w3/ (üretici tools/build_world3.py veri), manzara: tools/build_world3.py resim, karakter: tools/build_cast3.py.

## Oynanan
Film ve Buldok'un tanıtımı, merdiven, 4 oda ve avları, panolar, yavru, kapılar, FARKLI KAYDET (4 kural, 12 karışım, defter [I]), 27 kart [TAB], Boss (5 hamle, yarıda öfke, yenilgi, zafer ödülü), ayrı kayıt, F1, ESC.

## Kalan
- w3_ sesleri üretilmedi; W3Audio.STAND_IN ortak sesleri çalar. assets/audio/sfx/w3_<ad>.wav eklenince kendiliğinden o çalar.
- 27 kartın kendi simgesi yok; W3Tree STAND_IN oyun içi çizimleri kullanır. assets/sprites/w3/icons/<id>.png eklenince o basılır.
- Odaların ön (yakın) paralaks katmanı oda_<id>_on.png yok, kod hazır. Manzaraların yüzey yönü (_n) sayfası yok.
- "Devamı" kapısı yalnız Buldok'u konuşturur; 3. kat yok.
- Denge yalnız robotla ölçüldü.

## Deneme
- F6: res://scenes/world3.tscn
- Kurallar: --headless res://tools/w3_check.tscn -- test
- Denge: --headless res://tools/w3_check.tscn -- denge <tohum>   (W3_IZ=1 ortam değişkeni robotun izini basar)
- Canlı: res://tools/w3_shots.tscn -- <klasör> canli | karisim   (gerçek karelerle; silinmiş nesne hatalarını yalnız bu görür)
- Görüntü: res://tools/w3_shots.tscn -- <klasör> [sahne adları]