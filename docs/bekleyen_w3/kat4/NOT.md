4. Kat **"Program Dosyaları"** için iki parkur (`6: GÜNCELLEME BANDI` ve `7: ÇAKIŞMA ARENASI`), **KIRIK .DLL DESTESİ** mekaniği, yeni hareket ödülleri, prova sahnesi ve ışın arama robotu yalnızca yeni dosyalarda yazıldı. Mevcut hiçbir dosya değiştirilmedi ve terminal/komut aracı kullanılmadı (kod çalıştırılmadığı için henüz doğrulanmamıştır).

### Yazılan Dosyalar
1. [w3_tracks_kat4.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/kat4/scripts/w3/w3_tracks_kat4.gd) — 6. ve 7. parkurun verileri (`LIST`), 3 kırık `.dll` tanımı (`DLLS`: `roket`, `zipla`, `dondur`), 2 yeni hareket ödülü (`MOVES`: `kaydir`, `gorev`) ve normal / gizli altın / `.dll`'siz yavaş yol tarifleri (`route`).
   - **GÜNCELLEME BANDI (`RAY`, indeks 6):** 4 kayıt, yükleme çubuğu rayları (`ray`, uçta `%100!` fırlatmalı ray dahil), 3 yol ayrımı (üstte `ROKET.DLL` / `DON.DLL` kestirmeleri, altta `.dll`'siz yavaş yollar), 2. kayıttan `ZIPLA.DLL` ile ulaşılan tavan üstü gizli altın, başlangıcın üstünde bitiş (`a=10, v=244`). Ödül: **KAYDIRMA** (`kaydir`).
   - **ÇAKIŞMA ARENASI (`KAVGA`, indeks 7):** 4 kayıt, birbirine giren Antivirüs ve Hızlandırıcı pencereleri (`kavga`), Alt+Tab odak yarışı (`odak`), kırmızı çakışma darbeleri (`darbe`), 3 yol ayrımı (üstte `DON.DLL` / `ROKET.DLL` / `cirt` kestirmeleri, altta `.dll`'siz odak yolları), 2. kayıttan `ZIPLA.DLL` ile ulaşılan gizli altın, başlangıcın üstünde bitiş (`a=10, v=250`). Ödül: **GÖREV YÖNETİCİSİ** (`gorev`).
2. [w3_track_kat4.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/kat4/scripts/w3/w3_track_kat4.gd) — `W3TrackKat4` (`W3Track` alt sınıfı):
   - **KIRIK .DLL DESTESİ:** En çok 2 `.dll` FIFO sırasıyla elde tutulur; kayıt noktasında elde kalan deste ve toplananlar yedeklenir. Havada silinince:
     - `roket` (`ROKET.DLL`): 0.26 sn yatay 520 px/sn fırlatma, ateş ve çakışma darbesinden geçirir, havadaki hakları yeniler.
     - `zipla` (`ZIPLA.DLL`): 156 px dikey fırlatma + çift zıplama/atılma yenileme.
     - `dondur` (`DON.DLL`): Ayak altında 3.8 sn duran `"YANIT VERMİYOR"` tek yönlü penceresi + 42 px sekme + 1.2 sn boyunca tüm çakışma/odak/darbe ve temel engelleri dondurma (`world_freeze`).
   - `ray` kayma fiziği (ileri hızlanma, geri fren, zıplama, `%100!` uç fırlatması), `kavga` çarpışma dalgası, `odak` 0.24 sn çakışmalı Alt+Tab geçişi, `darbe` çarpışması ve `RetroUI` renkleriyle prosedürel çizim.
   - `w3_tracks.gd` henüz güncellenmeden de tek başına çalışabilmesi için `setup()`, `is_unlocked()` ve `finish()` yedekli yazıldı.
3. [w3_player_kat4.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/kat4/scripts/w3/w3_player_kat4.gd) — `W3PlayerKat4` (`W3PlayerKat3` alt sınıfı): `cirt` ve `cetvel`'i korur; havada `.dll` silme (`[S]`/`[Aşağı]`, `[X]`, `[Del]` veya `delete_pressed`), `ROKET.DLL` uçuşu, ray hareketi, **KAYDIRMA** (atılırken zıplayıp hız koruma), **GÖREV YÖNETİCİSİ** (duvar zıplaması ve tavan tutunması atılmayı yeniler) ve Disket'in arkasında yüzen `.dll` deste göstergesi.
4. [w3_kat4_prova.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/kat4/tools/w3_kat4_prova.gd) — Prova ev sahibi (`W3Game` alt sınıfı): `W3PlayerKat4` kurar, 4-5. odalara `W3TrackKat3`, 6-7. odalara `W3TrackKat4` takar; `w3_tracks.gd` değişmeden gelir/hareket sorgusunu güvenli yapar.
5. [w3_track_bot_kat4.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/kat4/tools/w3_track_bot_kat4.gd) ve [w3_track_bot_kat4.tscn](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/kat4/tools/w3_track_bot_kat4.tscn) — Işın arama robotu (`-- 6|7 [altin|yavas]`, 105 sn sınırı). Arama durumuna ve anahtarına `.dll` eli, ray, roket, `world_freeze`, `frozen_pads`, `fight_clock`, `dll_mask` dahildir; sonucu sıfırdan gerçek `game.tick()` ile yeniden oynatıp doğrular.

---

### Mevcut Dosyalarda Gerekli Entegrasyon Değişiklikleri (Uygulanmadı)
Prova robotu bunlarsız da çalışacak şekilde yazıldı; ancak ana oyuna 4. kat bağlanırken şu değişiklikler gerekecektir:

1. **Dosya:** [w3_tracks.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/kat4/scripts/w3/w3_tracks.gd) — **İşlev/Alan:** `MOVES` ve `LIST` sabitleri
   - **Eski:**
     ```gdscript
     const RESIMLERIM := preload("res://scripts/w3/w3_tracks_kat3.gd")
     const MOVES: Dictionary[String, Dictionary] = {
     	"duvar": {"name": "DUVAR ZIPLAMASI", "text": "Duvara yaslan, bir daha zıpla."},
     	"cift": {"name": "ÇİFT ZIPLAMA", "text": "Havada bir kez daha zıpla."},
     	"atil": {"name": "ATILMA  [Shift]", "text": "İleri fırlarsın. Ateşten bile geçersin."},
     	"turbo": {"name": "TURBO TUŞU", "text": "Bacaklar %15 hızlandı. Fan sesi normal."},
     	"cirt": RESIMLERIM.MOVES.cirt, "cetvel": RESIMLERIM.MOVES.cetvel,
     }
     ```
     ve `LIST` sonu:
     ```gdscript
     	RESIMLERIM.LIST[0], RESIMLERIM.LIST[1],
     ]
     ```
   - **Yeni:**
     ```gdscript
     const RESIMLERIM := preload("res://scripts/w3/w3_tracks_kat3.gd")
     const PROGRAMLAR := preload("res://scripts/w3/w3_tracks_kat4.gd")
     const MOVES: Dictionary[String, Dictionary] = {
     	"duvar": {"name": "DUVAR ZIPLAMASI", "text": "Duvara yaslan, bir daha zıpla."},
     	"cift": {"name": "ÇİFT ZIPLAMA", "text": "Havada bir kez daha zıpla."},
     	"atil": {"name": "ATILMA  [Shift]", "text": "İleri fırlarsın. Ateşten bile geçersin."},
     	"turbo": {"name": "TURBO TUŞU", "text": "Bacaklar %15 hızlandı. Fan sesi normal."},
     	"cirt": RESIMLERIM.MOVES.cirt, "cetvel": RESIMLERIM.MOVES.cetvel,
     	"kaydir": PROGRAMLAR.MOVES.kaydir, "gorev": PROGRAMLAR.MOVES.gorev,
     }
     ```
     ve `LIST` sonu:
     ```gdscript
     	RESIMLERIM.LIST[0], RESIMLERIM.LIST[1],
     	PROGRAMLAR.LIST[0], PROGRAMLAR.LIST[1],
     ]
     ```

2. **Dosya:** [w3_game.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/kat4/scripts/w3/w3_game.gd) — **İşlev/Alan:** `player` tanımı ve `_ready()` içindeki parkur kurulumu (4. kat ana oyuna eklendiğinde)
   - **Eski:**
     ```gdscript
     var player := W3Player.new()
     ```
     ve `_ready()` içinde:
     ```gdscript
     		var track := W3Track.new()
     ```
   - **Yeni:**
     ```gdscript
     var player: W3Player = W3PlayerKat4.new()
     ```
     ve `_ready()` içinde:
     ```gdscript
     		var track: W3Track = W3TrackKat4.new() if i >= 6 else (W3TrackKat3.new() if i >= 4 else W3Track.new())
     ```

---

### Çalıştırma Komutları
(`APPDATA` içinde `sloppy_sim` geçen bir deneme klasörüne yönlendirilerek; örnek PowerShell komutu):

```powershell
$env:APPDATA = "$env:TEMP\sloppy_sim"
# 6. Parkur (GÜNCELLEME BANDI): normal tur, gizli altın kestirmesi, .dll'siz yavaş yol
godot --headless --path . res://tools/w3_track_bot_kat4.tscn -- 6
godot --headless --path . res://tools/w3_track_bot_kat4.tscn -- 6 altin
godot --headless --path . res://tools/w3_track_bot_kat4.tscn -- 6 yavas

# 7. Parkur (ÇAKIŞMA ARENASI): normal tur, gizli altın kestirmesi, .dll'siz yavaş yol
godot --headless --path . res://tools/w3_track_bot_kat4.tscn -- 7
godot --headless --path . res://tools/w3_track_bot_kat4.tscn -- 7 altin
godot --headless --path . res://tools/w3_track_bot_kat4.tscn -- 7 yavas
```
(Ayrıntılı durak izi görmek için `$env:W3_IZ = "1"` verilebilir.)

---

### Emin Olmadığım / Çalıştırılınca Kontrol Edilmesi Gereken Yerler
1. **Yeni `class_name` önbelleği (`W3TrackKat4`, `W3PlayerKat4`):** Godot'ta yeni `class_name` eklenen dosyalar ilk kez `--headless` ile açıldığında sınıf önbelleği (`.godot/global_script_class_cache.cfg`) tazelenmemişse önce bir kez `--headless --import` gerekebilir.
2. **Işın arama genişliği ve durak hizaları (`WIDTH = 22`, `WAIT_KEEP = 6`):** Zıplama yükseklikleri ve menzilleri `W3Player` sabitlerinden hesaplandı; ancak özellikle iki parkurdaki gizli altın bacası (`[1120] -> [1135, 220] -> [1142, 345]`) ve 7. parkurdaki 1. yol ayrımının üst balkonu (`[528, 12] -> [592, 118] -> [660, 124]`) gerçek 60 Hz ışın aramasında dar kalırsa `WIDTH`, `TICKS` veya ara durakların ince ayarı gerekebilir.
3. **Madalya süreleri (`times`):** 6. parkur için `[42.0, 28.0]`, 7. parkur için `[44.0, 30.0]` tahmini verildi; botun çıktıdaki `hedef gümüş / altın` satırına göre asıl süreler sonradan ayarlanabilir.
4. **Dondurma anında hareketli temel parçalar:** `world_freeze` sürerken `clock` geri sarıldığı için temel `cember` engelleri donar; bu parkurlarda `kay` olmadığı için sorun üretmez ama ileride aynı parkura `kay` eklenirse `world_freeze` sırasında `me.position` kayması ayrıca ele alınmalıdır.
