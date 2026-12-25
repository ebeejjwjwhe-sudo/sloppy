[GOREV_iz.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/GOREV_iz.md) ve [izler.png](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/teslim/izler.png) incelenerek [w3_iz.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/scripts/w3/w3_iz.gd) güncellendi. Tüm mevcut işlev adları, imzalar, `NAMES`/`LINES` sözlükleri ve `canvas`/`paper` destekli `_box` çizim yolu korundu; yalnızca `path`'in en çok 13 noktası okunur ve çizimler oyuncunun arkasında kalır.

### Yapılan Değişiklikler ([w3_iz.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/scripts/w3/w3_iz.gd))
- **Opaklık ve Kontur:** `_fade()` başta tam renk (`1.0`), kuyrukta karesel solma (`0.28`) verecek şekilde düzenlendi. Aydınlık Kısayol Otlağı ve karanlık Zip Mağarası'nda eşit seçilebilirlik için tüm biçimlere `INK (#1b1420)` renginde 1 px'lik, içiyle çakışmayan dış çizgi (`_rect_out` ve satır tabanlı çizimler) eklendi.
- **`dondu` (Sürükle Bırakamadım):** Mavi başlıklı, kırmızı `[X]` düğmeli ve yarı saydam içli büyük pencereler (`16x12` + kontur). Gecikmeli dalga hâlinde titreyip `[X]` parlayarak başlık çubuğuna kapanır ve tekrar açılır.
- **`karinca` (Seçim Kaçtı):** Sarı köşe tutamaçlı, siyah-beyaz / açık mavi çerçeveli çift şeritli seçim kutusu. Kesik çizgiler yürürken aralardan bazı parçalar kopup bacaklı turuncu-sarı piksel karıncalar gibi şeritten dışarı kaçar.
- **`fis` (İptal Fişi):** Altı tırtıklı, yazı satırlı krem termal fişler ve kırmızı iptal damgası. Öndeki fiş yazıcı adımlarıyla çıkar, arkadakiler sağa sola eğilip salınarak düşer ve kırmızı damga anlık parlamayla basılır.
- **`pati` (Altı Pati):** Turuncu yastıklı, üç pembe parmaklı 6 kedi patisi iki sıra hâlinde dizilir; sırayla yere basarken yassılıp kenardan toz çıkarır.
- **`zip` (Sökük Arşiv):** Başta kenetli altın fermuar dişleri, sallanan metal sürgü ve tutamaçtan sonra Y biçiminde açılır; açılan aralıktan renkli minik dosya simgeleri aşağı dökülür.
- **`paket` (Paket Kaybı):** Yanıp sönen bit ışıklı yeşil veri paketleri gecikmeyle sararıp yatay titrer, ardından kırmızıya dönüp iki parçaya bölünerek düşer ve yerinde boş paket köşe izi kalır.
- **`uyku` (Uyku Modu):** Kalın konturlu, büyüyen `Z` harfleri (`7/9/11` px) horultu ritmiyle şişip süzülerek yükselir; aralarında büyüyüp küçülen uyku balonları yer alır.
- **`imlec` (İmleç Yavruları):** Hareket yönüne dönük, dolgulu beyaz ve koyu konturlu 4 imleç yavrusu geride tökezleyip aşağı düşer, ardından zıplayıp öne atılarak yetişir ve ucunda sarı çift-tık kıvılcımı çıkarır.

> Kural gereği komut çalıştırılmadı; değişiklikler derlenmedi ve görsel olarak çalıştırılıp doğrulanmadı. `w3_skin_shots` / oyun içinde çalıştırıp kontrol edebilirsiniz.
