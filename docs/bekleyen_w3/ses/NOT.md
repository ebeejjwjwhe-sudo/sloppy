World 3'ün 3. katı (**Resimlerim**: Altı Parmak Galerisi, Boş Tuval ve Boss **BAŞYAPIT**) için 29 adet 8-bit ses efektini üreten yeni üreteç yazıldı. Hiçbir mevcut dosya değiştirilmedi ve hiçbir terminal komutu çalıştırılmadı; kod henüz çalıştırılıp kulağa dinletilmedi.

---

### Yazılan dosya
- [build_sfx_kat3.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/tools/build_sfx_kat3.py): [build_sfx3.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/tools/build_sfx3.py) içindeki `pulse`, `tri`, `lfsr`, `mouth`, `run`, `crush`, `note`, `mix`, `resonate`, `soften`, `RATE` ve `base` yardımcılarını içe aktarır. `w3_` önekiyle 29 ses üretir; her sesin yanında tek satır tarifi vardır. `w3_tavan_cek.wav` için son 90 örneği kısan standart `base.render` yerine kuyruk sönümsüz `render_loop` ile eşit güçlü sarma (`loop_wrap`) ve çevrimsel yumuşatma (`cyclic_soften`) kullanır. Hiçbir notalı/akorlu seste Hicaz veya doğu aralığı yoktur.

---

### `W3Audio.DB` için önerilen satırlar ([w3_audio.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_audio.gd#L6-L11))

Mevcut dosyalara dokunulmadı. Aşağıdaki satırlar `W3Audio.DB` sözlüğünün kapanan `}` parantezinden hemen önce eklenebilir:

```gdscript
	"tirnak": -13.0, "tavan_cek": -21.0, "avuc": -12.0, "birak": -9.0, "cit": -8.0, "firca_yukari": -17.0, "firca_asagi": -17.0, "cetvel": -12.0, "silgi": -11.0, "islak_boya": -9.0, "cirt": -11.0,
	"el_yuru": -21.0, "el_vur": -14.0, "el_ol": -12.0, "portre_homur": -15.0, "portre_ol": -11.0, "taslak_vur": -15.0, "taslak_ol": -13.0, "silgi_vur": -14.0, "silgi_ol": -12.0, "kedi_miyav": -13.0, "kedi_ol": -9.0,
	"para_galeri": -24.0, "para_tuval": -24.0,
	"basyapit_giris": -6.0, "basyapit_firca": -8.0, "basyapit_ofke": -5.0, "basyapit_darbe": -13.0, "basyapit_olum": -5.0,
```

---

### Mevcut dosyalarda önerilen değişiklikler (`dosya, işlev, eski, yeni`)

#### 1. [w3_track_kat3.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_track_kat3.gd) — mevcut `play` çağrılarının yeni adlara dönüşümü

| Dosya | İşlev / Satır | Eski | Yeni |
|---|---|---|---|
| [w3_track_kat3.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_track_kat3.gd#L98) | `move` (silgiye değme) | `game.audio.play("sok", 1.3)` | `game.audio.play("silgi")` |
| [w3_track_kat3.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_track_kat3.gd#L131) | `stroke` (fırça yönü) | `game.audio.play("zipla", 1.25 if pen < 0.0 else 0.85)` | `game.audio.play("firca_yukari" if pen < 0.0 else "firca_asagi")` |
| [w3_track_kat3.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_track_kat3.gd#L145) | `stroke` (ÇIT fırlatma) | `game.audio.play("pencere", 1.5)` | `game.audio.play("cit")` |
| [w3_track_kat3.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_track_kat3.gd#L153) | `stroke` ("BIRAK!" hazır) | `game.audio.play("kilit", 1.3)` | `game.audio.play("birak")` |
| [w3_track_kat3.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_track_kat3.gd#L162) | `stroke` (avuç kapanışı) | `game.audio.play("yapis")` | `game.audio.play("avuc")` |
| [w3_track_kat3.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_track_kat3.gd#L173) | `stroke` (tırnağa takılma) | `game.audio.play("yapis", 1.2)` | `game.audio.play("tirnak")` |

#### 2. [w3_track_kat3.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_track_kat3.gd) ve [w3_player_kat3.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_player_kat3.gd) — henüz sesi bağlanmamış olaylar

| Dosya | İşlev / Satır | Eski | Yeni |
|---|---|---|---|
| [w3_track_kat3.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_track_kat3.gd#L185-L187) | `touch` (ıslak boya) | `if me.box().grow(-2.0).intersects(stain.grow(-2.0)):`<br>`\tfail()` | `if me.box().grow(-2.0).intersects(stain.grow(-2.0)):`<br>`\tgame.audio.play("islak_boya")`<br>`\tfail()` |
| [w3_player_kat3.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_player_kat3.gd#L23-L25) | `_tick_dash` (cetvel) | `if not is_dashing() and jump_held and not grounded and _earned("cetvel"):`<br>`\truler = RULER_TIME` | `if not is_dashing() and jump_held and not grounded and _earned("cetvel"):`<br>`\truler = RULER_TIME`<br>`\tgame.audio.play("cetvel")` |
| [w3_player_kat3.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_player_kat3.gd#L35-L37) ve [w3_track_kat3.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_track_kat3.gd#L121-L126) | `_tick_run` / `stroke` (CIRT ilk yapışma ve `tavan_cek` döngüsü) | Şu an ses yok (`ceiling_speed` her kare çağrılıyor) | Önceki karede tavanda değilken ilk tutunmada `game.audio.play("cirt")`; `nail >= 0` veya tavanda çekilme sürerken `"tavan_cek"` döngü oynatıcısı açılıp bırakılınca kapatılabilir. |

#### 3. [w3_audio.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_audio.gd) — `W3Audio.DB` ve isteğe bağlı döngü / para desteği

| Dosya | İşlev | Eski | Yeni |
|---|---|---|---|
| [w3_audio.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_audio.gd#L6-L11) | `const DB` | 44 kayıt | Yukarıdaki 29 Kat 3 kaydını ekle (toplam 73 kayıt). |
| [w3_audio.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_audio.gd#L54-L59) | `coin` | Yalnız `"para"` çalar | İki yeni para için `coin(cue := "para")` parametresi eklenip Kat 3 odalarında `"para_galeri"` / `"para_tuval"` verilebilir. |
| [w3_audio.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_audio.gd#L13-L25) | `_ready` / döngü desteği | Yalnız 10'luk tek-atım `_pool` var | `tavan_cek` için ayrı bir `AudioStreamPlayer` (`loop_on(cue)` / `loop_off()`) eklenmesi ve `w3_tavan_cek.wav.import` içinde `edit/loop_mode=1` (Forward) seçilmesi önerilir. |

---

### Çalıştırma komutları
```powershell
# Tüm 29 Kat 3 sesini üret (assets/audio/sfx/w3_*.wav):
python -X utf8 tools/build_sfx_kat3.py

# Tek ya da birkaç sesi yeniden üret (w3_ öneki isteğe bağlı):
python -X utf8 tools/build_sfx_kat3.py tirnak tavan_cek cit basyapit_giris

# Yeni .wav dosyalarını Godot'ya içe aktar (editörde projeyi yeniden yüklemek de gerekir):
godot --headless --import

# W3Audio.DB eklendikten sonra eksik dosya denetimi (APPDATA içinde sloppy_sim olmalı):
godot --headless res://tools/w3_check.tscn -- test
```

---

### Emin olmadığım yerler
1. **Döngü oynatma ve `.import` ayarı (`w3_tavan_cek.wav`):** WAV dosyası 8820 örnekte (0,40 sn) tam periyotlu ve kuyruk sönümsüz yazılıyor; ancak Godot varsayılan WAV içe aktarımında `edit/loop_mode=0` (döngüsüz) gelir ve [w3_audio.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_audio.gd) içinde henüz kesintisiz döngü başlatıp durduran ayrı bir oynatıcı yoktur. `w3_tavan_cek.wav` ilk içe aktarmadan sonra Godot'da Loop = Forward (`edit/loop_mode=1`) yapılmalı ya da `AudioStreamWAV.loop_mode` koddan açılmalıdır.
2. **Kulağa göre tını ve dB ince ayarı:** Kod çalıştırılıp dinlenmediği için özellikle `kedi_miyav` (üç parçalı `mouth` geçişi), `portre_homur` (iki heceli `mouth`), `cirt` (9 kısa `lfsr` dişi) ve `basyapit_giris` / `basyapit_ofke` / `basyapit_olum` katmanlarının ses içi dengeleri ve `W3Audio.DB` değerleri dinleme sonrası ufak ayar isteyebilir.
3. **İki yeni para ve düşman/Boss dosya adları:** Bu yalıtılmış kopyada Kat 3'ün oda verisi, yeni para adları, düşman sınıfları ve Boss BAŞYAPIT kodu henüz olmadığı için ses adları açık ve çakışmasız seçildi (`para_galeri`, `para_tuval`, `el_*`, `portre_*`, `taslak_*`, `silgi_*`, `kedi_*`, `basyapit_*`). Kat 3'ün diğer kodları farklı anahtar adı bekliyorsa [build_sfx_kat3.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/tools/build_sfx_kat3.py) fonksiyon adları doğrudan ona göre eşleştirilebilir.
4. **Islak boyada çakışan ses:** [w3_track_kat3.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_track_kat3.gd#L186) içinde `fail()` çağrısı üst sınıfta ([w3_track.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/scripts/w3/w3_track.gd#L350)) otomatik olarak `game.audio.play("vur", 1.2)` çalar. `islak_boya` üst üste binip boğuk gelirse `fail()` için isteğe bağlı bir `sound := "vur"` parametresi düşünmek gerekebilir.
