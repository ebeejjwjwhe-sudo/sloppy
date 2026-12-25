[GOREV_ses2.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/GOREV_ses2.md) talimatlarına uygun olarak yalnızca dosya araçlarıyla [build_sfx_kat3.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/tools/build_sfx_kat3.py) dosyası güncellendi ve [AGENTS.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/AGENTS.md) ilerleme bölümü işlendi.

### Yapılan Değişiklikler
- **[basyapit_giris](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/tools/build_sfx_kat3.py#L317-L368)** (1,26 sn; yükselen arpej, ince süsleme, mikrotonal kayma ve vibrato kaldırıldı):
  - **Pes ve topallayan 3 adım (`0.00`, `0.27`, `0.43` sn):** Dengesiz aralık ve ağırlıkla ağır sol adım (`C2`), kısa aksak adım (`D2`) ve daha ağır basış (`C2`); `tri` gövde, yumuşatılmış `pulse` bas ve kuru `lfsr` sürtünmesiyle.
  - **Gıcırdayan ahşap çerçeve (`0.54–0.78` sn):** `pulse` kenarlarından üretilen çubuk-kayma (`stick-slip`, 24→48→20 Hz) darbe dizisi, iki ahşap rezonans (`360` / `710` Hz), 4-bit `crush`, kuru `lfsr` sürtünmesi ve `0.75` sn'de ufak oturma tıkı.
  - **Yanlış tuşlu kibirli tek pes akor (`0.82–1.26` sn):** 40 ms sessizliğin ardından `C2 + G2 + C3` güç akorunun içine aynı oktavda `D2` ve `D3` çakılarak (`8 Hz` ve `16 Hz` pes çarpışma) kuru 8-bit tek akor olarak kuruldu. Tüm ses boyunca yalnızca `{C, D, G}` (kök, büyük ikili, beşli) kullanıldı; yarım ses veya geniş aralık yok.
- **[basyapit_olum](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/tools/build_sfx_kat3.py#L410-L460)** (1,22 sn):
  - Düz tekdüze iç çekiş yerine, çerçeve çöküşünün ardından alınmış gibi yükselen kısa `"o"` soluması (`sigh_gasp`), abartılı 8-bit yalpalı sönen `"u"` iç çekişi (`sigh_deflate`) ve yere düşüşten hemen önce minik cıyaklama (`sigh_squeak`) eklendi.
- **[build_sfx_kat3.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/ses/tools/build_sfx_kat3.py#L12-L26):** `creak_imp` zarfı için `build_sfx3` içinden `ramp` içe aktarıldı; diğer ses işlevlerine dokunulmadı.

### Doğrulama Durumu
Komut aracı hiç kullanılmadığı için betik çalıştırılmadı ve WAV dosyaları üretilip dinlenmedi. Sesleri üretip denemek için şu komutu çalıştırabilirsiniz:
`python -X utf8 tools/build_sfx_kat3.py basyapit_giris basyapit_olum`
