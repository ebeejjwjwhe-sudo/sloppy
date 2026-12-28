# Sloppy W4 • Yürü Bakalım

**Oynamak için** yerel YuruBakalim.exe dosyasını aç. Kaynak paketini aldıysan Godot 4.8 ile bu klasörün project.godot dosyasını içe aktar ve F5'e bas. Ana oyundan ayrı çalışır. Oyun kayıtlarına erişmez. Kapatınca köy sıfırlanır.

![İlk karşılaşma](oyun.png)

## İlk dakika

1. YÜRÜ'ye bas. Kahraman kendi yürür ve her adımda 2 vurur. Yeşil çerçeve sıradaki kartı gösterir.
2. İlk demirciden geçince sol tıkla kılıca çevir. Sonraki tur 15 ek hasar verir. İki geçiş beklersen 25 olur. Aktif taş yükü bir kerede harcar.
3. Bir fırına sağ tıkla. OTO işaretli kart her geçişin sonunda kendi döner. İki mandalın var. Üçüncü kart en eski mandalı alır. Sağ tıkla geri sökebilirsin.
4. Evlerden dört bağcık toplayınca aşağıdan bir bina geliştir. Köy, bağcık, dizilim ve mandallar yenilgiden sonra kalır. Can, güç birikimi ve eşyalar sıfırlanır.
5. Kırmızı işaret tahmini saldırı gücünü gösterir. Kartı değiştirince tahmin de değişir. Enerji 100 olduğunda Çift Adım'ı kullan. Sıradaki kartın iki yüzü çalışır ve o adımın darbesi iptal olur. Duraklatıp plan yapabilirsin.
6. Düğüm ve Sakız'dan sonra üç eşyadan birini al. Örneğin Sert Kabuk ekmeği hasara dönüştürür. Sıcak Tepsi her evi ekmek kaynağı yapar. Sol Tek'in darbeleri her altı adımda yer değiştirir.

[Seçim ekranı](secim.png) · [Sol Tek](boss.png) · [Oyun araştırması](inceleme.md)

## Claude için aktarım

Bağımsız oynanış denemesi. Ana projedeki son W4 dosyalarını önce kontrol et. Bu paketin res:// yolları kendi köküne göre yazıldı. Proje klasörünü ana oyuna taşırken .gdignore dosyasını koru.

- İlk olarak rules.gd içindeki clip ve step sonundaki çevirme işlemini tek bir yuva üzerinde dene. Geçişin başında hangi yüz açıksa ödül ona ait. İkinci yüz yalnız Çift Adım'da tetiklenir. Geri adım üretim getiriyorsa aynı yuvayı ileri geri kullanarak sınırsız yük kazanılmasına dikkat et.
- hit_at hem ekrana hem savaşa aynı bilgiyi verir. Kart dönüşümü, Düğüm ve değişken saldırı gibi durumlarda sabit hasar tablosunu tek başına kullanma.
- main.gd zaman, efekt ve ses bağlantılarını yönetir. hud.gd çizim ve fareyi, hero.gd ve foes.gd hareketi, icons.gd simgeleri, sfx.gd özgün efektleri taşır. Ana oyunda RetroUI ve mevcut ses ayarlarına bağla. Müzik eklenmedi.
- Bu demoda ana oyunun geri yürüyüşü, sürüklemesi, taş çiftleri ve disk kaydı yok. Kalıcı entegrasyon kararı oyuncu denemesinden sonra verilebilir.

## Ölçüm

Beş taktik × dokuz eşya çifti × beş koşu. Başlangıç dizilimini değiştirmeyen robot dördüncü düşmana kadar geldi. Düşmana göre kart çeviren ve enerjiyi saldırıya saklayan robot ilk koşuda bir, ikinci koşuda dokuz çiftle kazandı. Başarılı ilk bitişler 49–73 adım sürdü. Bu taktikler mandalları elle çevirmeyle karşılaştırmıyor. 800 rastgele koşu durum sınırlarını denetliyor. Ses testi 14 efektin örneklerini ve kanal sınırını kontrol ediyor. İnsan zorluğu henüz ölçülmedi.

PowerShell'i proje klasöründe aç. Son komut pencereyi açar ve üç ekran görüntüsünü yeniler. Bazı oyun durumlarını doğrudan ayarlar.

~~~powershell
$env:APPDATA = "$env:TEMP\sloppy_sim_codex4"
New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
$god = "$HOME\Desktop\Godot_v4.8-stable_win64.exe"
& $god --headless --import | Out-String
foreach ($s in 'test','balance','stress','audio_test') {
    & $god --headless --script "res://$s.gd" --quit-after 60 | Out-String
}
& $god --script res://smoke.gd --quit-after 420 | Out-String
~~~
