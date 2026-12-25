Kodlar hazırlandı; hiçbir komut çalıştırılmadığı için çalışma anı doğrulaması senin çalıştırmanı bekliyor.

---

### 1. Hata Avı ve Düzeltmeler

- [w3_skins.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/scripts/w3/w3_skins.gd)
  - **Alan adları ve kare sayıları doğrulandı:** `W3Player._body`, `_blade`, `_glove`, `_age` ve `position` alanları [w3_player.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/scripts/w3/w3_player.gd) içinde mevcut; gövde (`26` kare × `6` faz, `112×104`), bıçak (`3` kare, `76×40`) ve el (`3` kare, `24×24`) sayıları [build_skins3.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/tools/build_skins3.py) çıktılarıyla uyumlu.
  - **İz titreşimi (frame-skip) düzeltildi:** `STEP = 1/45` aralığına girmeyen karelerde `queue_redraw()` çağrılmadığı için, `W3Skins` oyuncunun çocuğu olduğundan iz her ikinci karede oyuncuyla birlikte sıçrayıp geri dönüyordu. Artık nokta eklenmeyen karelerde de `_points.size() >= 2` iken yeniden çizim isteniyor ve animasyon zamanı `_last` yerine akıcı `_clock` ile besleniyor. `_age` sıfırlanmasına karşı `clock < _last` koruması eklendi.
  - **İz ışıklandırması:** `W3Stage` altındaki `CanvasModulate` ve `PointLight2D` ışıklarının izi karanlık odalarda boğmaması / parlak yerlerde yakmaması için [w3_fx.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/scripts/w3/w3_fx.gd) ile aynı biçimde `material = W3Art.bright()` eklendi.
  - **Glow katmanı ve yön çevirme:** `process_priority = 10` ile `W3Skins._process()` her zaman `W3Game`/`W3Player` sonrasında çalışır; `glow` katmanının `frame`, `flip_h`, `flip_v` değerleri kostüm boş olsun ya da olmasın hem `_body` hem `_blade`/`_glove` için eşlenir; `_dress()` içinde `vframes = 1`, `region_enabled = false`, `clampi(frame, ...)` ve `flip_h/flip_v` korunur; satır hesabı `posmod` ile eksi zamana karşı güvenceye alındı.
  - **Ortak yardımcı:** Önizleme ve gardırop için `W3Skins.frame_rect(look, pose, phase)` eklendi.
- [w3_iz.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/scripts/w3/w3_iz.gd)
  - **`dondu` solma hatası düzeltildi:** Kapatma düğmesi sabit `Color("ffafc480")` yerine `_fade(i, n, Color("ffafc4"))` kullanacak şekilde güncellendi; pencere çerçevesi solarken pembe kutucuk kuyrukta parlak kalmıyor.
  - **`zip` tip temizliği:** `maxf(0.0, float(i - 5))` açıkça `float` yapıldı.
  - **İz şaka satırları:** `W3Iz.LINES` sözlüğü eklendi (8 iz için tek kaynak).

---

### 2. Yazılan / Düzenlenen Dosyalar

- **Düzenlenen (izinli 2 dosya):**
  - [scripts/w3/w3_skins.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/scripts/w3/w3_skins.gd)
  - [scripts/w3/w3_iz.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/scripts/w3/w3_iz.gd)
- **Yeni dosyalar:**
  - [tools/w3_skin_shots.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/tools/w3_skin_shots.gd) + [tools/w3_skin_shots.tscn](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/tools/w3_skin_shots.tscn):
    - `APPDATA` içinde `"sloppy_sim"` arar; varsayılan olarak proje kökündeki `teslim/` klasörüne (veya `-- <klasör>` verilirse oraya) kaydeder.
    - `kostum_otlak.png` (13 kostüm × 5 poz, aydınlık Kısayol Otlağı, sağa dönük), `kostum_zip.png` (13 kostüm × 5 poz, karanlık Zip Mağarası, sola dönük — `_e` ışıltısı ve `blade.flip_v` kontrolüyle), `izler.png` (8 iz × 2 oda, gerçek `W3Player.tick` koşusuyla), ayrıca `gardirop_kostum.png` ve `gardirop_iz.png` (gardırop önizlemesi ve `changed` sinyal denetimi) üretip çıkar.
  - [scripts/w3/w3_gardirop_ui.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/scripts/w3/w3_gardirop_ui.gd) (`class_name W3GardiropUI`):
    - `640×360` mantıksal ekrana sığar, yalnızca `RetroUI` renk ve stillerini kullanır.
    - Solda canlı oynayan podyum (`KOŞ`, `BEKLE`, `KES`, `ZIPLA`, `SIRT` poz düğmeleri; podyuma tıklayınca yön çevirme + konuşma balonu; kostüm + bıçak + `_e` ışıltısı + aktif iz canlı oynar), altında ad + şaka bilgi kartı ile `KARIŞTIR` / `VARSAYILAN` düğmeleri; sağda `KOSTÜMLER (13)` (kaydırmalı 3 sütun) ve `İZLER (9)` (tek ekrana sığan 3×3) sekmeleri.
    - Fiyat veya kilit yok; tıklayınca anında `W3Skins.wear(...)` (varsa `game.player` üzerinde) uygular ve `changed(skin_id: String, trail_id: String)` sinyali yayar, kayda kendisi yazmaz.

---

### 3. Mevcut Dosyalarda Bağlantı İçin Gereken Değişiklikler (Uygulanmadı)

Gardırobu ve kalıcı kostüm/iz kaydını World 3 oyun akışına bağlamak istersen şu değişiklikler gerekir:

1. **Dosya:** [scripts/w3/w3_progress.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/scripts/w3/w3_progress.gd)
   - **İşlev:** Sınıf alanları (`var seen: Array[String] = []` yanı)
   - **Eski:**
     ```gdscript
     var seen: Array[String] = []
     var on_disk := true
     ```
   - **Yeni:**
     ```gdscript
     var seen: Array[String] = []
     var skin := ""
     var trail := ""
     var on_disk := true
     ```
   - **İşlev:** `restore(state: Dictionary)`
   - **Eski:**
     ```gdscript
     	seen.clear()
     	for id: Variant in _list(state, "seen"):
     		seen.append(str(id))
     ```
   - **Yeni:**
     ```gdscript
     	seen.clear()
     	for id: Variant in _list(state, "seen"):
     		seen.append(str(id))
     	skin = W3Skins.by_id(str(state.get("skin", ""))).id
     	var saved_trail := str(state.get("trail", ""))
     	trail = saved_trail if W3Iz.NAMES.has(saved_trail) else ""
     ```
   - **İşlev:** `state()`
   - **Eski:**
     ```gdscript
     		"laps": laps, "best": best, "tapes": tapes, "clones": clones, "prizes": prizes, "golds": golds}
     ```
   - **Yeni:**
     ```gdscript
     		"laps": laps, "best": best, "tapes": tapes, "clones": clones, "prizes": prizes, "golds": golds, "skin": skin, "trail": trail}
     ```

2. **Dosya:** [scripts/w3/w3_menus.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/scripts/w3/w3_menus.gd)
   - **İşlev:** `build(game: W3Game)`
   - **Eski:**
     ```gdscript
     	for part: Array in [["hud", 3], ["notebook", 9], ["tree", 8], ["guide", 6]]:
     		var layer: CanvasLayer = load("res://scripts/w3/w3_%s_ui.gd" % part[0]).new()
     		layer.name = str(part[0]).capitalize()
     		layer.set("game", game)
     		layer.layer = part[1]
     		game.add_child(layer)
     ```
   - **Yeni:**
     ```gdscript
     	for part: Array in [["hud", 3], ["notebook", 9], ["tree", 8], ["guide", 6], ["gardirop", 10]]:
     		var layer: CanvasLayer = load("res://scripts/w3/w3_%s_ui.gd" % part[0]).new()
     		layer.name = str(part[0]).capitalize()
     		layer.set("game", game)
     		layer.layer = part[1]
     		game.add_child(layer)
     	var wardrobe := game.get_node("Gardirop") as W3GardiropUI
     	wardrobe.set_choice(game.progress.skin, game.progress.trail)
     	W3Skins.wear(game.player, game.progress.skin, game.progress.trail)
     	wardrobe.changed.connect(func(skin_id: String, trail_id: String) -> void:
     		game.progress.skin = skin_id
     		game.progress.trail = trail_id
     		game.progress.save()
     	)
     ```

3. **Dosya:** [scripts/w3/w3_tree_ui.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/scripts/w3/w3_tree_ui.gd) (veya tercih edilen başka bir açma noktası)
   - **İşlev:** `_ready()` (üst çubuğa gardırop düğmesi eklemek için)
   - **Eski:**
     ```gdscript
     	_nav(_top, Button.new(), "+", 556, 26, _zoom_center.bind(1))
     ```
   - **Yeni:**
     ```gdscript
     	_nav(_top, Button.new(), "+", 556, 26, _zoom_center.bind(1))
     	_nav(_top, Button.new(), "KILIK", 586, 36, func() -> void:
     		toggle()
     		game.get_node("Gardirop").open()
     	)
     ```
   *(Not: Üst çubuk genişliğine göre `586` + `36` sığmıyorsa `-` / `_zoom_label` / `+` düğmeleri ~40 px sola çekilebilir; bu düzenleme sahnede görsel olarak kontrol edilmelidir.)*

4. **İsteğe bağlı — Dosya:** [scripts/w3/w3_player.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/skin/scripts/w3/w3_player.gd)
   - **İşlev:** `_draw()` (Atılma / dash hayaletleri de giyili kostümü göstersin istenirse; şu an sabit `"disket"` çizer)
   - **Eski:**
     ```gdscript
     		var from := W3Art.cell("disket", ghost.frame)
     		draw_set_transform(ghost.at - position + Vector2(0, -44.0 * W3Art.PX), 0.0, Vector2(ghost.face, 1) * W3Art.PX)
     		draw_texture_rect_region(W3Art.texture("disket"), Rect2(-from.size * 0.5, from.size), from, Color(0.4, 0.8, 1.0, ghost.life * 2.2))
     ```
   - **Yeni:**
     ```gdscript
     		var outfit := get_node_or_null("W3Skins") as W3Skins
     		var look := outfit.skin if outfit != null and outfit.skin != null else W3Skins.original
     		var from := W3Skins.frame_rect(look, int(ghost.frame), posmod(int(floorf(_age / W3Skins.PERIOD)), W3Skins.PHASES))
     		draw_set_transform(ghost.at - position + Vector2(0, -44.0 * W3Art.PX), 0.0, Vector2(ghost.face, 1) * W3Art.PX)
     		draw_texture_rect_region(W3Art.texture(look.body), Rect2(-from.size * 0.5 + look.offset, from.size), from, Color(0.4, 0.8, 1.0, ghost.life * 2.2))
     ```
   *(Not: Yukarıdaki `get_node_or_null("W3Skins")` kullanılacaksa `W3Skins.wear()` içinde `outfit.name = "W3Skins"` verilmesi gerekir.)*

---

### 4. Çalıştırma Komutları

PowerShell'de (`APPDATA` içinde `sloppy_sim` olacak şekilde, proje klasöründen):

```powershell
$env:APPDATA = Join-Path $env:TEMP "sloppy_sim"
# Yeni sprite dosyaları henüz içe aktarılmadıysa önce bir kez:
godot --headless --path . --import
# Kostüm, iz ve gardırop tablolarını teslim/ içine çek:
godot --path . res://tools/w3_skin_shots.tscn
```

Farklı klasöre kaydetmek için:
```powershell
godot --path . res://tools/w3_skin_shots.tscn -- C:\yol\teslim
```

---

### 5. Emin Olmadığım / Çalıştırınca Kontrol Edilmesi Gereken Yerler

1. **`assets/sprites/w3/avci/*.png` import durumu:** `assets/sprites/w3/avci` altındaki PNG'ler Godot tarafından daha önce `--import` edilmediyse `ResourceLoader.exists(...)` veya `load(...)` ilk çalıştırmada `null` dönebilir; bu yüzden üstteki komutta önce `--import` önerildi.
2. **Godot 4.8 `Sprite2D` + `CanvasTexture` + `region_enabled` + `hframes` etkileşimi:** `W3Skins.sync()` normal haritalı (`CanvasTexture`) kostüm gövdesinde `region_enabled = true` ile satır, `hframes = 26` ile sütun seçiyor. Godot 4.8 GL Compatibility sürücüsünde bu birleşimde normal harita UV'si kayar ya da kesilirse `kostum_otlak.png` ve `kostum_zip.png` üzerinde hemen belli olur.
3. **`tools/w3_skin_shots.gd` toplam süresi ve `SubViewport` senkronu:** Her kare için 2 `process_frame` + `RenderingServer.frame_post_draw` bekleniyor (~310 kare). Vsync/GPU hızına bağlı olarak çok hızlı bitmeli; ancak `SubViewport` ilk yeniden boyutlandırmada (`POSE_VIEW` → `TRAIL_VIEW`) 2 kare yetmeyip eski çerçeve kalırsa `_shoot_trails()` başına 1–2 ekstra bekleme karesi gerekebilir.
4. **Gardırop metin sığması:** `w3_gardirop_ui.gd` içindeki 114 px genişlikli kart başlıkları (`"Sürükle Bırakamadım"`, `"İstenmeyen Pelikan"`) ve sol alttaki 2 satırlık şaka kutusu `sloppy.ttf` metriklerine göre hesaplandı; gerçek çıktıyı `teslim/gardirop_kostum.png` ve `teslim/gardirop_iz.png` dosyalarından gözle doğrulaman gerekir.
5. **Kısayol çakışması:** World 3'te `C` tuşu `w3_copy` (FARKLI KAYDET) için ayrıldığından `w3_gardirop_ui.gd` kendi başına bir açma kısayolu dinlemiyor; yalnız açıkken `ESC` (`pause` / `ui_cancel`) ile kapanıyor. Açma düğmesi veya tuşu üstteki bağlantı adımıyla verilmeli.
