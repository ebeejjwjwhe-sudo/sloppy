# Sloppy W5 • Zemin Kat

Yerel Windows sürümünde ZeminKat.exe dosyasını aç. Kaynak paketini indirdiysen klasörü açıp Godot 4.8'e project.godot dosyasını tanıt ve F5'e bas. Ana oyunun kayıtlarına erişmez. Kapatınca koşu sona erer.

![İlk oda](oyun.png)

![Mod seçimi](menu.png)

## Üç oyun modu

- **Macera** beş odadan oluşur. İkinci odada çektiğin sıranın karşısı ters kayar. Üçüncüde yatay adımlar iki kare ilerler. Dördüncüde karşı sütunlar bağlıdır. Ortadaki sütun tek başına hareket eder.
- **Günlük** bilgisayarın yerel tarihini kullanır. Aynı gün aynı hamleleri yaparsan aynı dağılım gelir. Her geçilen ara oda 500, zafer 1.000, düşüş 35 ve kalan kare 10 puan getirir. Hamle başına 5, geri sarma başına 50 puan düşülür. Rekor koşu sonunda güncellenir.
- **[Desen](desen.png)** modunda sağdaki şekli kumaşta kur. Altın çerçeveler hedefle uyuşmayan kareleri gösterir. Numaralardan bulmaca seçebilir ve sınırsız geri alabilirsin. Her bulmaca için verilen 1–5 hamle mümkün olan en kısa çözümdür.

Ses tercihi, macera zaferleri, günlük rekorlar ve çözülen desenler bu bağımsız projenin user://dokuma.cfg dosyasında tutulur. Devam eden koşu kapanınca silinir.

## Macera başlangıcı

1. İkinci sıranın sağındaki oka gel. Kahraman anahtara, delik de kırmızı yaratığın altına gider. Önizleme sana kaybı gösterir. Tıklayarak uygula.
2. Kumaşı yatay veya dikey sürükleyebilirsin. İlk odada her hamle bir kare kaydırır. Kenardan çıkan karşıdan gelir. Yaratıklar ve anahtar yerinde kalır.
3. Zemin senin canın. Kırmızı yaratık 1, turuncu 2, Sökücü 3 kare söker. Sana denk gelirse 2 kare daha kaybedersin. Boşluğa düşen hasar vermez.
4. Anahtarı topla ve dalgaları tamamla. Eksik hedefle beklersen ilk ek dalga 1, sonraki 2, ardından 3 ek kare söker. Her oda için bir geri sarma hakkın var. Zemin tükendiğinde de son hamleyi kurtarabilirsin.
5. [Oda sonunda](yama.png) en çok dört kare onar veya iki yetenekten birini al. Örneğin Çilingir her anahtarda iki kare kazandırır. Zırh Söken ağır darbeleri hafifletir.
6. [Sökücü](boss.png) çıkışı iki düğümle tutar. Beşinci odada mor yaratığı iki kez boşluğa düşür, anahtarı al ve dalgalardan sağ çık.

## Claude için aktarım

Bu sürüm bağımsız bir karşılaşma denemesidir. Ana oyundaki 12 odalı W5'in itme, silme, kayıt ve Boss sistemlerine bağlı değildir. Önce bir özel odada denemek uygun olur. Ana proje altındayken .gdignore dosyasını koru.

- rules.gd içindeki offset yalnız zemin ve kahramanı taşır. Önizleme hedefe hangi zeminin geleceğini ters yönde hesaplar. Hasarı değiştiren her kuralı preview içinde tut. pull aynı sonucu uygular.
- Asıl karar anahtara yaklaşmakla sağlam kareleri korumak arasında. Mevcut düşman yapısına uyarlarken önce inişleri sabitle. Kumaşı kaydırdıktan sonra aynı düşmanı bir kez daha yürütmek önizlemeyi bozar.
- rewind önceki dizilimle rastgele sayı üreticisini birlikte geri alır. Aynı hamleyi tekrarlayınca aynı dalga gelir. Ana oyuna aktarırken ödül ya da kayıt işlemini geri sarma sınırının dışında bırak.
- board.gd hareket ve çizim, hud.gd arayüz, actors.gd karakterler, main.gd sıra ve ses bağlantısı. sfx.gd önceki bağımsız W4 ses altyapısına düğüm ve geri sarma efektlerini ekler. Ana projeye alırken mevcut RetroUI ve ses ayarlarını kullan. Müzik yok.

## Denge ve doğrulama

Her hücre 1400–1499 tohumlarında 100 koşunun kaçının tamamlandığını gösterir. Robotlar geri sarma kullanmadı.

| Taktik | Sürekli onarım | Çilingir, Zırh Söken, Zincir, Düğme | Keçe, Çift Dikiş, İpek, Son İplik |
|---|---:|---:|---:|
| Anlık kaybı azalt | 0 | 3 | 0 |
| Önce anahtara yaklaş | 42 | 93 | 66 |
| Kalan dalgaya ve düğüme bak | 45 | 97 | 55 |

Çilingir ve Zırh Söken ile başlayan birleşim güçlü. Otomatik testler insan zorluğunu ölçmez. 400 rastgele koşuda 2.739 hamlenin önizlemesi ve zemin sayısı karşılaştırıldı. Pencereli test 1400 tohumu ile fare olayları kullanarak beş odayı 19 hamlede geçti, geri sarmayı ve tekrar oynamayı sınadı.

PowerShell'i bu klasörde aç. Son komut tek başına pencere açar ve beş görüntüyü yeniler.

~~~powershell
$env:APPDATA = "$env:TEMP\sloppy_sim_codex5"
New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
$god = "$HOME\Desktop\Godot_v4.8-stable_win64.exe"
& $god --headless --import | Out-String
foreach ($s in 'test','puzzle_test','balance','audio_test') {
    & $god --headless --script "res://$s.gd" --quit-after 240 | Out-String
}
& $god --script res://smoke.gd --quit-after 1800 | Out-String
~~~
