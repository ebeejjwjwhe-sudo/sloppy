`GOREV_kat4b.md` kapsamındaki düzenlemeler dosya araçlarıyla tamamlandı (komut aracı hiç kullanılmadı; kodlar tarafımdan çalıştırılmadı).

### Değişen ve Eklenen Dosyalar

- [w3_tracks_kat4.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/kat4/scripts/w3/w3_tracks_kat4.gd)
  - `times` değerlerine dokunulmadı (`[42.0, 28.0]` ve `[44.0, 30.0]`).
  - **6 — GÜNCELLEME BANDI** (`far = 1780`, `top = 476`, `pit = -130`): Üç yol ayrımında `.dll` kararının yavaş yola göre ~5-7 sn fark açması için alt yollar küçük ve anlamlı engellerle (ters bant + çarpı, `.ZIP` presi, yay, donan pencere, `%100!` dış dönüşü, çember) uzatıldı; üst hat kısa ve yüksek hızlı raylarla korundu. Her ayrımda iki farklı kart sunulur ve yanlış kart da alternatif/ara geçişi açar (1. ayrımda `ROKET` kalın `82 px` güvenlik duvarını deler, `DON` orta raya çıkarır; 2. ayrımda `ZIPLA` doğrudan 3. kayda veya gizli altın tavanına çıkarır, `DON` yine üst rafa taşır, `ROKET` dış engelleri keser; 3. ayrımda `ROKET`/`ZIPLA`/`DON` üst hızlı raya ulaştırır).
  - **7 — ÇAKIŞMA ARENASI** (`far = 1600`, `top = 520`, `pit = -120`): Parkur 6'dan yapıca tamamen ayrıldı (ray yok, 3 katlı dikey kavga arenası). Kavga eden pencereler (`kavga`) hem yatay çarpışan köprüler hem dikey asansörler olarak doğrudan yolun kendisi oldu. Üç ayrımda `ZIPLA`, `DON` ve `ROKET` farklı en iyi/yedek çözümler verir; gizli altın gök halkası 2. kayıttan yukarı-sola çıkarak 3. kaydı atlar.
  - Her iki parkurun `way` ve `route(at, gold, slow)` durakları yeni ölçülere göre güncellendi.

- [w3_track_kat4.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/kat4/scripts/w3/w3_track_kat4.gd)
  - `swap_dll()` eklendi (yerde elde iki kart varken 0. ve 1. kartın sırasını değiştirir; `carry()` yerde swap, havada silme yapar). Aynı tür `.dll`'nin ikinci kez alınıp eli tek türe düşürmesi engellendi (`not (kind in hand)`). `ROCKET_TIME = 0.28` (`82 px` duvarlar için temiz pencere) ve `FREEZE_WORLD = 1.5` yapıldı.
  - Görünüş yalnız `RetroUI` renkleriyle yenilendi:
    - `.dll` kartları renk + ayrı dışbükey biçimle ayrıldı: `ROKET.DLL` (amber yatay roket + `>>`), `ZIPLA.DLL` (yeşil uzun yukarı ok + yay çizgileri), `DON.DLL` (buz mavisi altıgen kristal + `||`).
    - Basılan/binilen yerler (`ray`, `kavga`, `odak`, `frozen_pad`) düz beyaz çıkartma üst kenarlı (`RetroUI.STICKER`) ve kırmızısız çizildi; `odak` uyarıda kırmızı yerine sönük griye yanıp söner ve kalan süre çubuğu gösterir.
    - Öldüren `darbe` blokları dört yanı keskin dişli, çapraz kırmızı-siyah şeritli, düz üst kenarsız tehlike blokları olarak ayrıldı (`>= 72 px` duvarlarda `ROKET!` etiketi).

- [w3_player_kat4.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/kat4/scripts/w3/w3_player_kat4.gd)
  - `tick()` içinde yerde `delete_pressed` ile `swap_dll()`, havada `delete_dll()` çalışacak şekilde güncellendi.
  - `_tick_dash()` içinde havada yapılan `kaydir` sıçramasının havadaki yedek zıplama hakkını (`_spare`) tüketmesi sağlandı (yerde/coyote anında ücretsiz kalır).
  - Eldeki kart çizimi (`_draw()`): Sıradaki 0. kart büyük, beyaz çıkartma çerçeveli, kendi biçim simgeli, üst ok + `1. SİL` / `1. DEĞİŞ` etiketli; arkadaki 1. kart küçük ve sönük çizildi.

- [w3_track_bot_kat4.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/kat4/tools/w3_track_bot_kat4.gd)
  - Yerde elde 2 kart varken `action == 5` ile kart sırası değiştirme (`can_del`), altın arayışında `dondur`/`zipla` bonusu, `_reached()` içinde aynı tür `.dll` tekrarı kontrolü ve `WIDTH = 26`, `WAIT_KEEP = 8`, `stalled > 55` ayarları güncellendi.

- [w3_kat4_onizleme.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/kat4/tools/w3_kat4_onizleme.gd) ve [w3_kat4_onizleme.tscn](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/kat4/tools/w3_kat4_onizleme.tscn)
  - 6 ve 7. parkurları `640x360` `SubViewport` ile baştan sona (`alt` ve `ust` katmanlar, toplam 14 PNG) `teslim/` klasörüne (`kat4_<parkur>_<alt|ust>_<sıra>.png`) kaydedip çıkan önizleme sahnesi oluşturuldu (`RetroUI` renkleriyle tam parkur arka planı + gerçek `W3TrackKat4` ve elde iki kartlı `W3PlayerKat4` çizimi).
