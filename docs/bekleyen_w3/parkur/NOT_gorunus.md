`GOREV.md` kapsamındaki iki iş tamamlandı; fiziğe, ölçülere ve parkur yollarına dokunulmadı. Komut aracı hiç kullanılmadığı için hiçbir dosya Godot'da çalıştırılıp denenmedi.

### Değişen / Oluşturulan Dosyalar
- [w3_resimler.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/parkur/scripts/w3/w3_resimler.gd): `static func decorate(track: W3Track)` altında `ResimlerGorunum` (`Kat3View`) çizim düğümünü ekler.
  - **Altı Parmak Galerisi:** Koyu müze duvar kâğıdı, sütunlar, yumuşak spot ışıkları ve soluk arka plan sergileri (`portre`, `alti_parmak`, `altin_kedi` + ukala etiketler). `blok` parçaları mermer/altın üst şeritli müze kaidesi (kırmızı kullanılmaz); `tirnak` aşağı bakan `miknatis` + eğime uyumlu `tablo_raf` rayı + asılı `portre` + yaldızlı çiviler ve mavi çekim perdesi; `citlat` 8 karelik `kapan_el` (boşta davet, tutuşta yumruk, dolunca titreşim, bırakınca ÇIT! hamlesi) ve yukarı fırlatma okları; `x` kırmızı güvenlik bariyeri ve beyaz çarpılar; `bit` dönen `yaldiz`; `altin`, `kayit`, `son`, başlangıç kapısı ve `W3Lines.fill` uygulanmış pirinç müze tabelaları (`yazi`).
  - **Boş Tuval:** Başlangıçta koyu atölye duvarı, `tuval` sınırında raptiyeli ahşap şase (`TUVAL BAŞI`) ve ardından krem çizim kâğıdı, ızgara, kurşun kalem kılavuzları ile soluk 24 karelik `taslak` eskizleri. `blok` parçaları ahşap şase + üstte mavi `firca_izi` şeridi (ince tavanlarda `CIRT` tırtıkları); `silgi` kesikli mavi şeffaf güvenli alan + yatay/dikey `silgi_blok`; `leke` doğrudan `box.grow(-2)` çarpışma çekirdeğine oturan parlak ıslak kırmızı boya + damlayan `boya_damla` (süs hiçbir tehlikeyi örtmez); `bit` dönen `leke`; `altin` (ince altın yaldız ipucu), `kayit`, `son`, yırtık sayfa sonu çukuru ve bantlı `yazi` etiketleri.
  - Tüm renkler `RetroUI` sabitlerinden türetildi; `Kat3View` `show_behind_parent = true` ile kurulduğu için `W3TrackKat3._draw()` (mıknatıs çizgisi, avuç halkası, mavi fırça izi) her zaman üstte kalır.
- [w3_kat3_onizleme.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/parkur/tools/w3_kat3_onizleme.gd) ve [w3_kat3_onizleme.tscn](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/parkur/tools/w3_kat3_onizleme.tscn): İki parkuru `640x360` mantıksal ekran (`1920x1080` 3x `SubViewport`, `NEAREST`) ile oynanış sırasına göre alt ve üst 4'er parça hâlinde (`galeri_01_alt.png`..`galeri_08_ust.png`, `tuval_01_alt.png`..`tuval_08_ust.png`) `teslim/` klasörüne kaydedip çıkar (pencereli çalışır; `on_disk = false` olduğu için kullanıcı kaydına dokunmaz).
- [AGENTS.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/parkur/AGENTS.md): `## Current Progress` bölümüne Görev 67 özeti eklendi.

### Denemediğim Yerler
- Godot derleyici/tip denetimi (`w3_resimler.gd` ve `w3_kat3_onizleme.gd` içinde olası GDScript 4.8 katı tip uyarıları veya çalışma zamanı hataları).
- `tools/w3_kat3_onizleme.tscn` sahnesinin gerçekte pencereli çalışıp `teslim/` altına 16 PNG üretmesi ve çıkış yapması.
- Görsel hizalama ve okunabilirlik kontrolleri:
  - `kapan_el` kaidesinin 3 `citlat` noktasında altındaki `blok` üstüne tam oturup oturmadığı (`center + Vector2(0, -3)`).
  - `tablo_raf` ve `miknatis` parçalarının sol yönlü (`side = -1`) eğimli `tirnak` raylarındaki açısı ve `portre` konumlarının `yazi` tabelalarıyla çakışıp çakışmadığı.
  - `silgi_blok` sprite'ının hem yatay (`154x26`) hem dikey (`32x78..114`) `silgi` kutularına sığışı ve `firca_izi` ölçeğinin `blok` üstünde görünüşü.
  - Gerçek `W3Stage` + `W3TrackView` ile birlikte kullanıldığında `track.z_index = -12` ve `show_behind_parent = true` katman sırasının `W3TrackKat3._draw()` ve tezgâhlarla (`W3Stand`) uyumu.

### Sprite Kare Sayıları ve Eminlik Durumu
Kullanılan 12 sprite sayfasının tamamı hem [build_kat3.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/parkur/tools/build_kat3.py) tanımlarından (`PARKUR`, `PARA`, `AV`) hem de `assets/sprites/w3/*.png` görselleri açılarak tek tek doğrulandı; **emin olmadığım kare sayısı yok**:
- `kapan_el`: **8** (`120x144`)
- `miknatis`: **4** (`70x72`)
- `tablo_raf`: **1** (`108x32`)
- `boya_damla`: **6** (`46x60`)
- `silgi_blok`: **3** (`94x40`)
- `firca_izi`: **4** (`120x36`)
- `leke`: **4** (`20x20`)
- `yaldiz`: **4** (`20x20`)
- `portre`: **7** (`92x80`)
- `taslak`: **25** (`76x78`, canlı eskiz döngüsü 0–23; 24. kare baygın poz)
- Arka plan müze sergileri için ek doğrulananlar: `alti_parmak`: **7** (`80x68`), `altin_kedi`: **7** (`96x76`).

> Not: `W3Art.FRAMES` dosyasına dokunulmadı; bu 12 sprite'ın kare sayısı `w3_resimler.gd` içindeki `FRAMES` / `SHEET_FRAMES` tablosundan okunur. Godot editörü açıksa yeni `.tscn` dosyası için projeyi yenilemen yeterlidir.
