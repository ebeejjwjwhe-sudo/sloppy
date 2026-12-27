# HECE HACZİ • 11. kat teslimi

Kat kimliği `hece`. Oynanış ve çizim hazır. Ana oyuna, F2'ye ve kalıcı kayda bağlantıyı Claude yapacak. **Önce `W3Kaos.KATS` içine `hece` satırını ekle.** Misafir kat denemesinde beşinci işten sonra ortak dalga kodu bu satırı bulamıyor.

## Nasıl oynanıyor?

- Fareyle avı göster, sol tuşu basılı tut. KOOOOL uzar. Temas halkası yeşil olunca bırak. İlk avın yanında bir el işareti var. Üstteki şeritte sözcük elmasın altından geçerken bırakmak prim verir. Zamanlamayı kaçırmak avı geri almaz.
- İlk 30 saniye yalnız KOL var. BURUN 30, DİL 48, HAP 66. saniyede açılır. Yeni kelime ilk kez açıldığında seçilir. 1–4 veya sağ tık sıradakini seçer. Fare tekerleği ortak W3Pad'de yok.
- BURUN köprü bırakır. Avlar üstünde ağza kayar. DİL yere kıvrılır ve değenleri tutar. HAP'ın çenesi uzadıkça açılır. Basılı tutmak nefesi tüketir. Erken bırakırsan yeşil çizgi sönene dek yarım hece kalır. Farklı sözcükler birleşir, aynı sözcük çift uzuv çıkarır.
- 6 ve 16 başarılı kullanımda Sv.2 ve Sv.3 gelir. Sv.3'te sırasıyla GENİŞ AVUÇ, KEMER, SAKIZ ve KÖPEK DİŞİ evrim açar. İki farklı Sv.2 kaynaşınca ikili saklanır. Geriye kalan iki sözü kaynaştırmak ikisini de harcar.
- KOL + BURUN ile DİL + HAP → YAYIN KOPTU. KOL + DİL ile BURUN + HAP → ŞEKERLEME. KOL + HAP ile BURUN + DİL → SON LOKMA.
- COŞKU sırasında dil bütün stüdyoya yayılır. Altyazılar şeritten kopup yürür. Sol tuşla uzayan yazılar da av tutar. Nefes tükenmez.
- Katalogda 4 temel kelime, 6 birleşik, 4 kekeme, 4 evrim, 6 kaynaşma ve 3 son söz var. Kat ayrıca 7 iş, 8 olay, 8 sayısal ve 6 ucube geliştirme, 7 yapıştırma kuralı, 6 kombo ve 5 Baki kombosu içeriyor.

## Kaynaklar

- [Rhythm Heaven geliştirici söyleşisi, Nintendo](https://iwataasks.nintendo.com/interviews/ds/rhythm-heaven/0/5/) basılı tutmanın yarattığı gerilim ve bırakmanın hissi için örnek oldu. Burada eldiven kapanıyor, kol şaklayıp avı ağza taşıyor.
- [Trombone Champ, Holy Wow Studios](https://store.steampowered.com/app/1059990/Trombone_Champ/) fareyle yönlendirme ve istediğin anda üfleme fikrini verdi. Burada nişanı fare belirliyor, nefes süresi kelimeyi uzatıyor.
- [Patapon 1+2 Replay, Bandai Namco](https://www.bandainamcoent.com/games/patapon-1-plus-2-replay) dört temel girdiden farklı emirler kurmaya örnek oldu. Burada ikililer fiziksel bir nesne üretiyor. Örneğin ISIRAN EL'in avucunda dişler var.
- Stüdyo, spiker, avlar, uzuvlar, birleşik uçlar ve rozetler `python -X utf8 tools/build_hece.py` ile üretiliyor. Altı sayfa `w3_art.gd` içindeki FRAMES'e bir satırda eklendi. Godot içe aktarma işlemi yapıldı. Yeni ses veya müzik yok.

## Claude için bağlantı

1. `scripts/w3/w3_kaos.gd` içindeki `KATS` için önerilen satır aşağıda. Var olan dalgaları kullanıyor.

   ```gdscript
   "hece": {"waves": ["kagit", "reklam", "balik"], "dev": "kafa", "line": "SPİKERİN YEDEK KAFASI"},
   ```

2. Odayı Akordiyon Asfalt'ın altına ekle. Katın kendi kuralı boş. Oda resmi ve para birimi henüz yok. Oda için yayın stüdyosu, para için HECE uygun olur. Dosya yolu `scripts/w3/kat/w3_kat_hece.gd`. Ortak kütük sabitleri otomatik okuyor. `W3Progress` oda sırası, üretici, oda görünüşü, HUD, katalog, ders ve denetim listelerini Asfalt gibi bağla.
3. `W3Progress` içinde bir sözlük tut. Kayıttan okurken ve yazarken ekle. Katın `begin()` çağrısında `agiz_load(game.progress.agiz)`, başarılı veya boşa giden her bırakışta, yeni sözcük açıldığında ve `finish()` içinde `game.progress.agiz = agiz_state()` yeterli. Sözlük alanları `age`, `selected`, `xp[4]`, `ready[6]`. Yarım hece, mevcut avlar, köprüler, nefes ve olay geçici. Bozuk takım temizlenir.
4. F2 HIZLI DENEME'de NEWS başına ekle. Olaylar `_start_event(satır)` ile çalışıyor, süren olay `_event` içinde. 27 tarifin her biri kendi tarif kimliğiyle `demo(id)` kabul eder. İlk üçü `son0`, `son1`, `son2`. 16 düğmeye 8 olay ve ilk 8 demo sığıyor. Diğer 19 demo için F2'de sayfalama veya kaydırma gerekiyor. Test aracı hepsini doğrudan açabiliyor.
5. `PAY = 1.0` ayar noktası. Yakalama bedeli tabanda av başına 0,21 birim. Katın ödemesi `_reward()` üzerinden `pay()` çağırır. Ortak fiş, ilk keşif ve COŞKU ödülleri ayrıca işliyor. Tam oyundaki kartlar, kat çarpanları ve kapı bedeli bağlanınca `w3_check` ile tekrar ölç. Misafir odada 480 saniyede 5 geliştirme alındı.
6. Ortak notları ve F2 duyurusunu bağlantıyla birlikte güncelle. Görev dosyası bu teslimde o dosyaları kapsam dışında tutuyor.

## Buldok

`w3_lines.gd` için konuşmalar

```gdscript
"kapi_hece": ["s|İçeriden biri KOL diye bağırdı. Kapıyı içeriden açtı. Kendi hâlâ içeride."],
"hece": ["s|Canlı yayına bağlandık! Ben bir kere BURUN dedim, üç gündür üstümden geçiyorlar.", "l|Ne söylerse ağzından o çıkıyor. Ağzını sen tut."],
"kat_hece": ["s|Avı göster, sol tuşu BASILI TUT. KOOOOL uzasın. Değince BIRAK! Ben de tuttum. Şimdi mikrofonu nasıl bırakacağımı bilmiyorum."],
```

Kısa ders ve başlıklar

```gdscript
"kat_hece": "Avı göster. Basılı tut, kol değince bırak.",
```

```gdscript
"kapi_hece": "KAPI KOLU", "hece": "CANLI YAYIN", "kat_hece": "AĞZINI TUT",
```

## Godot 4.8 denetimi

- `hepsi` 29 satırın tamamında pozitif kazanç verdi. En düşük 74, en yüksek 486. SCRIPT ERROR yok. Her koşul 40 sn sürdüğünden sonraki kelimeleri ayrıca hazır ellerle denedim.
- `sim 480 1` son oda Asfalt'ın yerine çalıştı. Beşinci iş 207. saniyede (3 dk 27 sn), yedinci iş 226. saniyede (3 dk 46 sn) bitti. Kaydırma 71, av 89, dil 114, olay 189, son söz 207, birleşik 220, tam vuruş 226. saniyede tamamlandı.
- `hiz` boş / dolu ortanca 0,14 / 0,16 ms, yüzde 99 değeri 0,39 / 0,40 ms. Bunlar çizimsiz adım süreleri.
- Ek denetimde 27 hazır elde bir basış ve bırakış, 8 olay, JSON gidiş dönüşü ve 8 bozuk veri örneği denendi. İnce yazıyla 8 puntoda fiş satırları 44–62 piksel.
- Ortak açılış perdesi kalktıktan sonra ilk yönlendirmeyi, 5, 20, 60, 120. saniyeleri, birleşik uçları, üç son sözü ve COŞKU'dan iki anı görüntüleyip inceledim. Görüntülerin yeri `%TEMP%\sloppy_sim_hece\shots`.
- **Sınır** — `sim` ve `resim` sırasında ortak `W3Kaos.step` ve `W3Kaos.beat` eksik `KATS["hece"]` anahtarını bildirdi. Tam simülasyonda 115 hata bu iki çağrıdan geldi. Katın kendi dili ve yürüyen altyazıları çalıştı. Başka katların yaratık dalgaları, dev ve bunların gelir etkisi bağlantıdan sonra yeniden denenmeli. Ana oyundan giriş, gerçek kayıt ve F2 henüz sınanmadı.

Aynı denemeyi PowerShell'de proje kökünden çalıştırmak için

```powershell
$env:APPDATA = Join-Path $env:TEMP 'sloppy_sim_hece'
$godot = 'C:/Users/HP/Desktop/Godot_v4.8-stable_win64.exe'
& $godot --headless --path . --import
& $godot --headless --path . res://tools/w3_kat_test.tscn -- hece sim 480 1
& $godot --headless --path . res://tools/w3_kat_test.tscn -- hece hepsi
& $godot --headless --path . res://tools/w3_kat_test.tscn -- hece hiz
& $godot --path . res://tools/w3_kat_test.tscn -- hece resim "$env:APPDATA/shots" 0.2 0.55 1.23 5 20 60 120 cosku +8 +10
```
