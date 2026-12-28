# Sloppy • Deneme Masası

Godot 4.8'de bu klasörün **project.godot** dosyasını içe aktar, F5'e bas. Üstteki iki sekme arasında geçerken bıraktığın oyun durur. Yalnızca fare gerekir. Ses, disk kaydı ve ana oyuna bağlantı yok. Kapatınca iki deneme de sıfırlanır.

## 04 • Köyü ne zaman yola yatırırsın?

![W4 başlangıcı](w4.png)

**YÜRÜ** düğmesine bas. Kahraman ilk evden geçince demirciyi tıkla. Bir sonraki turda 5 yerine 15 vuran bir kılıcın var. İki geçiş beklersen 25 vurur. Ev her geçişte bir bağcık üretir. Kılıcı tekrar tıklayıp evi kurabilirsin. Alttaki binalar dört bağcığa gelişir ve yenilince kalır. Kırmızı yazılı adımlarda düşman hayattaysa vurur. Düğüm dördüncü adımda da saldırır.

[Walk Hero](https://store.steampowered.com/app/1970220/Walk_Hero/) sefer arası kasaba gelişimini, [Loop Hero](https://store.steampowered.com/app/1282730/Loop_Hero/) yürüyüş rotasına yapı yerleştirmeyi kullanıyor. Buradaki deneyde aynı yuva hem ekonomiyi hem dövüşü taşıyor. Ev olarak bıraktığın her kılıç o tur saldırıdan vazgeçmek demek.

**Claude için öneri** — Önce tek bir demirciyle dene. Mevcut W4Yol._foot içinde taş tetiklenmeden önce yuva yükünü kontrol et. Ev açıkken üret ve çift zincirini kes. Taşa dönünce yükü bir kez tüket. Geri adımda üretimi kapatıp ileri geri para toplamayı önle. Mevcut sürükleme, çiftler ve Boss kuralları bu kısa demoda yok. Ana projedeki güncel W4 değişmişse sadece bu kararı taşı.

## 05 • Delik de seninle kayar

![W5 başlangıcı](w5.png)

İkinci sıranın sağ okuna gel. Yeşil kahramanın yanındaki boşluk, kırmızı yaratığın altına kayar. Önizlemeyi kontrol edip tıkla. Dört odada 16 dalga var. Oda sonunda en çok dört kare onarabilir veya bir yetenek alabilirsin. Üçüncü odadan itibaren aynı sırayı art arda çekmek iki kare daha söker. Keçe bunu bire indirir.

[Into the Breach](https://store.steampowered.com/app/590380/Into_the_Breach/) düşman saldırılarını önceden gösteriyor. Burada saldırının hedefi sabit. Hareket eden şey bütün sıra. Hasar aldıkça açılan delikler sonraki hamlelerde işe yarayabilir.

**Claude için öneri** — İlk denemeyi özel bir odada tut. W5Oda._plan sonrasında inişleri sabitle. preview ve pull aynı konum dönüşümünü kullansın. Oyuncuyu zeminle taşı. Mevcut düşmanları ayrıca hareket ettirmeden önce çakışma ve Boss tutunmasını çöz. Hamle bir kez tur bitirsin. Bu kesitte mevcut itme, silme, Boss ve uzun koşu sistemi yok.

## Ne ölçüldü?

Godot 4.8 stable. compare.gd, W4'te her stratejiyi sıfır köyle başlatır. W5'te her strateji için 53100–53299 tohumlarını kullanır. Hamleler değişince sonraki rastgele olaylar da değişebilir.

| Deneme | Sonuç |
|---|---|
| W4 ilk dizilim / tüm ev / tüm taş | 34 / 18 / 34. adımda yenilgi |
| W4 iki kalkanı açık tut, diğer evleri bir geçiş yükle, Tabancı geliştir | 41 adımda zafer, 4 can |
| W5 rastgele ok ve onarım | 0/200 |
| W5 en az anlık kayıp ve onarım | 200/200, ortalama 7 kare kaldı |
| W5 en az anlık kayıp ve yetenek | 192/200, ortalama 4,55 kare kaldı |

İnsanla ölçülmedi. W4 ilk koşuda dar bir hata payı bırakıyor. W5'te onarım çok güvenli. İlk oyuncu denemesinde evin tekrar kurulabildiğinin anlaşılıp anlaşılmadığına ve insanların hangi durumda onarımdan vazgeçtiğine bakın.

## Yeniden denetim

PowerShell'i bu klasörde aç. Aşağıdaki son komut tek başına pencereli çalışır, W4 taş tıklamasını, yürüyüşü, sekme değişimini, duraklamayı ve W5 okunu sınar. İki PNG'yi yeniler.

~~~powershell
$env:APPDATA = "$env:TEMP\sloppy_sim_codex45"
New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
$god = "$HOME\Desktop\Godot_v4.8-stable_win64.exe"
foreach ($s in 'w4/test','w5/test','compare') {
    & $god --headless --script "res://$s.gd" --quit-after 10 | Out-String
}
& $god --script res://smoke.gd --quit-after 120 | Out-String
~~~

Her klasörde rules.gd oyun kurallarını, game.gd çizim ve fareyi içerir. palette.gd ana oyunun RetroUI renklerini taşır. Entegrasyonda doğrudan RetroUI kullanın. res:// yolları yalnız bu bağımsız proje için geçerlidir. Ana projenin altına koyarsanız .gdignore dosyasını koruyun.
