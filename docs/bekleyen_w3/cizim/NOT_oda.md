[tools/build_kat3_oda.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/cizim/tools/build_kat3_oda.py) dosyası oluşturuldu; mevcut dosyalara dokunulmadı ve komut çalıştırılmadı.

### Yazılan Dosyalar
- [tools/build_kat3_oda.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/cizim/tools/build_kat3_oda.py): `build_world3` (`ART`, `AREAS`, `TITLES`, `LOOK`, `LEDGES`, `P`, `slab`, `write_on`, `frame`), `pixel_scene` (`Scene`, `field`), `pixel_lab` (`INK`, `mix`, `ramp`, `rgb`) ve `build_font` (`cells`) yardımcılarını kopyalamadan içe aktarır. Tek süreçte 12 görsel üretir:
  1. **`oda_galeri_arka` / `_orta` / `_cerceve`**: Soluk bordo damask duvar, spot ışık konileri, lambri, 4 yaldızlı barok çerçeve (8, 7+6, 13 ve 6 parmaklı portreler), her birinin yanında okunmayan sahte yazılı müze levhaları, tavan boyunca eriyip sarkan alçı/yaldız damlaları ve yan yatmış rozet; orta katmanda kadife/maun kural panosu, yivli mermer kaideler, asılı yaldızlı çerçeve-raf, `"ANLAMADIYSAN SANATTIR"` tabelası ve pirinç direkli kırmızı kadife ipler; çerçevede `world.frame("galeri")` üstüne parke derzleri ve pirinç perçinler.
  2. **`oda_tuval_arka` / `_orta` / `_cerceve`**: Ham keten dokulu ve arkadan şase gölgesi seçilen boyanmamış dev tuval; sol üst köşede mavi kurgu çizgileriyle altı bacaklı kedinin ilk taslağı (`kedi_v1 (6?)`), silinmiş el/yüz/kutu izleri ve silgi kırıntıları, yarım eskizler (`2. GÖZ (ZOR)`, `SONRA`, `IŞIK`), köşeleri yırtık maskeleme bantlı 3 referans kâğıdı; orta katmanda bantlı mantar kural panosu, taslak sandığı, havada bantlı cetvel, boya paleti, telli defter rafları ve `"BİTİNCE GÜZEL OLACAK"` tabelası; çerçevede `world.frame("tuval")` üstüne şase zımbaları ve köşe bandı.
  3. **`oda_<id>_on.png` (`galeri`, `tuval`, `otlak`, `bahce`, `selale`, `zip`)**: [scripts/w3/w3_room_view.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/cizim/scripts/w3/w3_room_view.gd#L96-L99) içindeki `_near.position = area.size * 0.5 - shift * Vector2(0.16, 0.05)` ve `shift` sınırı `(±240, ±140)` hesabına göre `P(w + 80) × P(h + 16)` boyutunda RGBA katmanlar (`otlak/bahce/selale`: `840×315/360/414`; `zip/galeri/tuval`: `870×360/384/414`). Orta `%70+` bant `_clear_middle` ile tamamen saydam bırakılır; kapı tarafındaki orta yükseklik kural dosyasını kapatmasın diye açık tutulur.

### Çalıştırma Komutları
```powershell
# Hepsini tek süreçte üret (12 resim):
python -X utf8 tools/build_kat3_oda.py

# Tek tek veya grup adıyla (arka_galeri, orta_tuval, on_zip, galeri, tuval, on, oda_galeri_arka gibi):
python -X utf8 tools/build_kat3_oda.py galeri
python -X utf8 tools/build_kat3_oda.py tuval
python -X utf8 tools/build_kat3_oda.py on
python -X utf8 tools/build_kat3_oda.py arka_galeri on_otlak
```

### Mevcut Dosyalarda İsteğe Bağlı / Sonraki Entegrasyon Değişiklikleri
Mevcut 4 odanın `_on` katmanları için mevcut dosyalarda zorunlu değişiklik gerekmez ([scripts/w3/w3_room_view.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/cizim/scripts/w3/w3_room_view.gd#L58) `oda_%s_on` yolunu zaten yükler). `galeri` ve `tuval` oyuna bağlandığında gerekecek kayıtlar (uygulanmadı):
- **dosya:** [scripts/w3/w3_room_view.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/cizim/scripts/w3/w3_room_view.gd#L13-L20), **işlev:** `LAMPS` sabiti, **eski:** yalnızca `otlak`, `bahce`, `selale`, `zip`, `kurulum` girişleri var, **yeni:** `galeri` ve `tuval` için lamba konumları eklenmesi (yoksa lamba olmadan yalnızca `ambient` ile görünür).
- **dosya:** [scripts/w3/w3_weather.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/cizim/scripts/w3/w3_weather.gd#L5-L11), **işlev:** `KINDS` sabiti, **eski:** `galeri` ve `tuval` yok (varsayılan olarak `zip` parçacıklarına düşer), **yeni:** `galeri` (toz/yaldız zerresi) ve `tuval` (silgi kırıntısı/kurşun kalem tozu) satırları eklenmesi.
- **dosya:** [AGENTS.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/cizim/AGENTS.md#L140-L150), **işlev:** `## Current Progress`, **eski:** ön paralaks ve 3. kat odalarının eksik olduğu notu, **yeni:** yeni görev maddesinin eklenmesi (mevcut dosyaya dokunma yasağı nedeniyle güncellenmedi).

### Emin Olmadığım Yerler
- **`galeri` ve `tuval` oda ölçüleri ve rafları:** Projede 3. katın `.tres` verisi henüz bulunmadığı için mevcut 4 odanın (`480–500 × 194–260`, sol/sağ dönüşümlü) düzenine bakılarak `KAT3_AREAS` (`galeri: (-552, 1240, 500, 240)`, `tuval: (52, 1440, 500, 260)`) ve `KAT3_LEDGES` değerleri belirlendi. 3. kat verisi yazılırken farklı genişlik/yükseklik veya raf konumu seçilirse [tools/build_kat3_oda.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/cizim/tools/build_kat3_oda.py#L27-L44) başındaki tablo güncellenip yeniden üretilmelidir; özellikle `arka_galeri` / `arka_tuval` içindeki tablo ve eskiz koordinatları `500×240` ve `500×260` ölçüsüne göre yerleştirilmiştir.
- **Görsel kontrast ve `CanvasModulate` altındaki parlaklık:** Kod çalıştırılamadığı için çıktı PNG'leri gözle denetlenemedi. Özellikle `oda_tuval_arka.png`'nin ham tuval tonu (`d4cbb8`–`aaa08a` + `settle`), oyundaki `ambient` çarpanı ve `taslak`/`silgi` karakterleriyle birlikte bakıldığında fazla parlak ya da fazla koyu gelirse `arka_tuval` içindeki `sky` tonları ve `settle` katsayısı (`0.12`) tek satırdan ayarlanabilir.
- **Mevcut `build_world3` modül sözlüklerinin güncellenmesi:** `world.frame(key)` kopyalanmadan doğrudan çağrılabilsin diye [tools/build_kat3_oda.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/cizim/tools/build_kat3_oda.py#L46-L49) içe aktarıldığında `world.AREAS/TITLES/LOOK/LEDGES` sözlüklerine `galeri` ve `tuval` ekler (`build_kat3.py`'nin `cast.PAGES3.update` kalıbıyla aynı). `build_world3.py` tek başına çalıştırıldığında bu etkilenmez, ancak aynı Python sürecinde ikisi birden içe aktarılıp `world.AREAS` taranırsa yeni iki oda da görünür.
