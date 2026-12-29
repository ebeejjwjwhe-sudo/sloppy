# BEYAN ESASTIR · 10. kat teslimi

> 29.12.2026: katın ana hareketi değişti (duvardaki deliğe uydur; docs/notlar/world3.md "BEYAN ESASTIR"). Aşağıdaki "İlk deneme" ve tuş tablosu eski halidir; tarifler, olaylar ve kayıt aynı.

**Kat bağımsız çalışıyor.** Ana rotaya ekleme, F2 menüsü, Buldok satırları ve kalıcı kayıt bağlantısı Claude'a ait. Görev sınırı gereği ortak dosyalarda yalnız `w3_art.gd` içindeki `FRAMES` listesine Beyan satırını ekledim.

## İlk deneme

İlk yolcu sekiz kollu. Belgesinde iki kol var. Yeşil kaşeye basınca altı kol tepsiye zıplar. Birini tutup gişedeki yolcuya veya sağda sırada bekleyen iki yolcudan birine bırak. Bekleyenin üstüne bıraktığın renk, sıra ona gelince mürekkebe geçer.

| Girdi | Sonuç |
|---|---|
| Sol tık | Belgeyi ya da yolcuyu onaylar. Tepsideki parçayı tutup sürükler. Alt sırada kaşe seçer. |
| 1–4 | ONAY yedek kol verir, KOPYA sıradakine göz ekler, HARÇ fazlalıklardan para alır, BAVUL yolcuyu bir sonraki belgeye katar. |
| Sağ tık | O anki kusur ile seçili kaşeyi duvara asıp belgeyi onaylar. Aynı kusur gelince sayaç dolar ve emsal kendiliğinden basar. Duvardaki karara tıklayarak indir. |
| Zıplama eylemi | Seçilen kaşeyi basar. Varsayılan tuş Boşluk. |

Kol TUTKAL huyu verir ve tepsiye geri döner. Göz MERAKLI yapar, sıradakine göz çıkarır. Ayak ZIPZIP yapar, sıradakinin belgesine dört ayak yazar. Evrakın altındaki eski iz ile seçilen renk birleşir. Tekrarlanan renk çift, iki farklı renk tepkime verir. İki kaşe de en az Sv.2 iken aynı tepkimeyi iki kez yapınca kaynaşır. Dört rengi tamamlayan iki kaynaşma son kaşeyi çalıştırır. Renkleri bir kez daha kullanarak yeniden doldurabilirsin. Örneğin ONAY + KOPYA ile HARÇ + BAVUL kaynaşmaları TOPLU GEÇİŞ verir.

- 4 mürekkep, 6 tepkime, 4 çift, 4 evrim, 6 kaynaşma, 3 son kaşe. KATALOG için 27 tarif ve 26 buluntu var. Sv.3 evrimleri sırasıyla Kol Bandı, Mercek, Bozukluk ve Astar ister.
- 7 fiş işi, 8 olay, 8 sayısal geliştirme, 6 bedelli ucube, 6 kombo, 5 Baki etkisi ve 7 yapıştırma kuralı var.
- COŞKU sırasında slop binayı kişisel eşya olarak beyan eder. Kaşeyi basınca gişe küçülür. Cepte aynı kontrollerle devam edilir. Cepte ölçeğe göre imleç konumu düzeltilir. Bina onayı olmadan cep açılmaz.
- Yeni müzik veya ses yok. Sesler mevcut W3Audio listesinden. Darbe ve para cezası olmayan bir kat.

## Bağlantı notları

1. Oda kimliği `beyan`, başlık `Beyan Esastır`. Oda üretilince `W3Kats` dosyayı adıyla bulur. `w3_kaos.gd` içinde beyan dalgaları test sırasında zaten tanımlıydı. İkinci kez ekleme. Katın kendi kuralı için denemedeki gibi boş değer kullanılabilir. Yedi yapıştırma kuralı desteklenir.
2. `W3Progress` içinde yeni bir sözlük alanı aç. Yalnız `beyan` için `kat.setup(...)` sonrasında `kat.call("kase_load", veri)` çağır. Kattan çıkarken `kat.queue_free()` öncesinde ve kat açıkken otomatik kayıt alınmadan önce `kat.call("kase_state")` sonucunu o alana koy. Eski kayıtta varsayılan boş sözlük. F2 denemesindeki geçici kaydın geri alınmasını koru.
3. Durumda dört kaşenin deneyimi, altı çiftin birikimi, hazır eşler, son renk, seçilen kaşe ve emsal kararı var. Evrimler tahtadaki geliştirmelerden hesaplanır. Tepsi ve kuyruk her girişte yeniden kurulur. Bozuk veri yeni takımla başlar.
4. F2 için `DEMOS` ve `demo(id)` hazır. `tarif:emsal`, `tarif:evrim`, `tarif:bavul`, `tarif:son0`, `tarif:son1`, `tarif:son2`. Son üçünde tek onay yeter. Olaylarda `_start_event` satır sözlüğünü alır. `NEWS` başına önerilen iki satır aşağıda.
5. Oda eklendikten sonra gerçek kapı bedeli, para ölçeği ve Boss çarpanlarıyla dengeyi tekrar ölç. Deneme aracı son odayı geçici olarak ödünç aldı. Görüntüdeki LEKE bu yüzden var. Tam rotanın dengesi henüz ölçülmedi.

```gdscript
{"title": "BEYAN ESASTIR", "text": "Kaşeyi bas, altı kol düşsün. Birini sıradakine sürükle. Sağ tıkla kararı duvara as.", "kat": "beyan", "run": "oyna"},
{"title": "BEYAN / CEBİMDE GÜMRÜK", "text": "Yolcu binayı yanında götürüyor. Belgeyi onayla, cebinde çalış.", "kat": "beyan", "run": "cildir"},
```

### Buldok için önerilen satırlar

```gdscript
"kapi_beyan": ["s|DUR! Gümrük var. Bir şey saklıyorsan şimdi söyle. Ben dün burnumu unuttum, bugün iki tane verdiler."],
"beyan": ["s|Şunun sekiz kolu var. Kâğıda iki çizmiş. Bas bakalım.", "s|ALTI TANE DÜŞTÜ! Birini bana ver. Sırtımda yıllardır kaşıyamadığım bir yer var."],
"kat_beyan": ["s|Belgeye bas, kâğıtta ne varsa o olsun. Düşeni sıradakine tak. Aynı dertten çok gelirse sağ tıkla kararı as."],
```

Kısa oyun içi ipucu için `"kat_beyan": "Belgeye bas. Düşen kolu sıradakine sürükle."` kullanılabilir.

## Kaynaklar ve özgün tasarım

- Gişedeki yolcu ile belgesini aynı anda görme fikrini [Papers, Please](https://store.steampowered.com/app/239030/Papers_Please/) üzerinden aldım. Burada her damga beyanı gerçeğe dönüştürür.
- Yüzdeki ayırt edici ayrıntıyı ilk bakışta seçme fikrini [That's Not My Neighbor](https://nachogames.itch.io/thats-not-my-neighbor) üzerinden aldım. Oyuncu farkı yeni bir uzva veya emsale çevirebilir.
- Farklı renklerin farklı koşullarda etkiler üretmesi ve etkilerin birleşmesi için [Balatro](https://store.steampowered.com/app/2379780/Balatro/) ve [mühürlerin tetiklenme biçimleri](https://teemo.dev/game-design/balatro/systems/tarot-planet-and-spectral-cards-reference/) incelendi. Bu katta alttaki iz önceki yolcudan gelir, parçayla değişebilir ve dört renk iki ayrı kaynaşmada birleşir.

## Dosyalar

- `scripts/w3/kat/w3_kat_beyan.gd` oynanış, fiş, olay, bot, COŞKU ve kayıt girişleri.
- `scripts/w3/kat/w3_beyan_kase.gd` tarifler, deneyim, karışımlar, kayıt doğrulaması.
- `scripts/w3/kat/w3_beyan_cizim.gd` yolcu, gişe, belge, tepsi, mürekkep ve cep çizimi.
- `tools/build_beyan.py` ile `assets/sprites/w3/beyan_{gise,yolcu,parca,kase}.png`. Godot 4.8 içe aktarımı tamamlandı. Godot ayrıca ilgili .uid ve .import dosyalarını oluşturdu.

## Doğrulama

Testler ayrı `$env:TEMP/sloppy_sim_beyan` altında Godot 4.8 stable ile çalıştı. Oyuncu kaydı kullanılmadı. Dört tohumun son çalışmasında da 26 buluntunun tümü alındı.

| 480 saniyelik koşu | Beşinci iş | Yedinci iş |
|---|---:|---:|
| 1 | 196 sn | 225 sn |
| 2 | 198 sn | 227 sn |
| 3 | 210 sn | 236 sn |
| 4 | 208 sn | 228 sn |

- `hepsi` denemesindeki 29 satırın tamamında 40 saniyelik kazanç pozitif, en düşük 463. SCRIPT ERROR görülmedi.
- Normal adımın ortancası boş ve dolu hâlde 0,06 ms. COŞKU'da ikisi de 0,08 ms. Başsız ölçüm çizim süresini içermez.
- Ek kontrollerde ilk altı kol, sıraya takılan parça, bavul devri, altı hazır hâl, sekiz olay başlangıcı, JSON gidiş dönüşü ve altı bozuk veri örneği geçti. Fiş satırları 8 punto ince yazıda 48–68 piksel.
- İlk onay öncesi, parça düşüşü, 5, 20, 60, 120 saniye, cepte iki ayrı an ve COŞKU bitişi görsel olarak incelendi. Hareketler ortak test robotuyla yapıldı. İnsan oynanış denemesi yapılmadı.
- Çıkışta Godot kaynak uyarıları var. Aynı araçla Büfe'de de başsız çalışmada SubViewport, Node2D ve Camera2D uyarıları görüldü. Pencereli Beyan denemesinde yazı tipi ve CanvasItem uyarıları da var. Test aracına müdahale edilmedi.

```powershell
$env:APPDATA = Join-Path $env:TEMP 'sloppy_sim_beyan'
$gd = 'C:/Users/HP/Desktop/Godot_v4.8-stable_win64.exe'
python -X utf8 tools/build_beyan.py
& $gd --headless --path . --import
& $gd --headless --path . res://tools/w3_kat_test.tscn -- beyan sim 480 1
& $gd --headless --path . res://tools/w3_kat_test.tscn -- beyan hepsi
& $gd --headless --path . res://tools/w3_kat_test.tscn -- beyan hiz
& $gd --headless --path . res://tools/w3_kat_test.tscn -- beyan hiz cosku
& $gd --path . res://tools/w3_kat_test.tscn -- beyan resim $env:APPDATA 1 2.4 3.3 5 20 60 120 cosku +8 +10 cosku-son +2.5
```
