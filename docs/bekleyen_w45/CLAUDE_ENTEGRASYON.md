# World 4 & World 5 — Araştırma, Fikir ve Bağımsız v2 Kod Paketi (Claude İçin Entegrasyon Rehberi)

Bu klasördeki hiçbir dosya canlı oyuna (`scripts/w4/`, `scripts/w5/`, `scenes/`, `tools/`) **bağlanmamıştır** ve `.gdignore` ile Godot'nun otomatik taramasından izole edilmiştir (`class_name` çakışması sıfırdır). Claude mevcut `KIRKAYAK` / W4 çalışmasıyla karşılaştırıp ister tamamını ister seçtiği modülleri doğrudan alabilir.

---

## Klasör İçeriği

| Dosya | Boyut / Satır | İçerik |
|---|---|---|
| `w4_walk_hero_arastirma.md` | ~27 KB | **Walk Hero** (Aralık 2026, TERNOX) ve benzeri auto-walker / sıra-dizilim oyunları (*Loop Hero, Shogun Showdown, Backpack Battles, He is Coming, One Way Heroics*) araştırması, oyuncu övgü/şikâyet analizi ve W4 mekanik alternatifleri. |
| `w5_roguelike_arastirma.md` | ~28 KB | Tek ekranlı taktiksel mikro-roguelike'lar (*Into the Breach, 868-HACK, Cinco Paus, Imbroglio, Hoplite, Slice & Dice, Pawnbarian*) araştırması ve **ZEMİN KAT** ("CAN = ZEMİN") derinleştirme tasarımı. |
| `w4/w4_yol_v2.gd` | 1.338 satır | `W4Yol` API'si ve eski v1 kayıtlarıyla `%100` geriye uyumlu çizimsiz W4 v2 kural motoru. |
| `w4/w4_game_v2.gd` | 934 satır | `BolumSahne` tabanlı cilalı W4 v2 görünümü, sürükleme çift/kaynaşma önizlemesi, düşman niyet telgrafları ve Tarif Defteri. |
| `w4/w4_self_test.gd` + `.tscn` | 309 satır | Godot 4.8 headless test sahnesi (**81/81 geçti, 0 hata** + 12 koşu robot denge ölçümü). |
| `w5/w5_oda_v2.gd` | 1.260 satır | `W5Oda` API'si ve `HUNGER = 18` kuralıyla `%100` uyumlu çizimsiz W5 v2 kural motoru. |
| `w5/w5_game_v2.gd` | 791 satır | `BolumSahne` tabanlı cilalı W5 v2 görünümü — *Into the Breach* tarzı tam itme/domino/`DÜŞER!` ve `BOĞAZ KESME` ada çöküş önizlemesi. |
| `w5/w5_self_test.gd` + `.tscn` | 295 satır | Godot 4.8 headless test sahnesi (**38/38 geçti, 0 hata** + 40 koşu robot denge ölçümü). |

---

## 1. World 4 (`w4/`): Neler Eklendi & Claude Kırkayak İle Nasıl Birleştirebilir?

1. **Bağlı Taş Evrim & Kaynaşma Zinciri (`EVOLUTIONS`, `FUSIONS`, `RECIPES`):**
   - 9 temel taş **Sv.3** olduğunda düz sayı artışı yerine otomatik **EVRİM** pasifi açar (örn. *Çelik Taban* kalkan kırılınca diken vurur, *Delici Ok* arkadakini deler).
   - Yan yana duran **Sv.2+** uyumlu iki taş kampta / taş örsünde **KAYNAŞMA TAŞI**na dönüşür (`ALEV KILICI`, `ROKET TEKME`, `ATEŞ YAĞMURU`, `KALE ÇORAP`, `SOYGUN BIÇAĞI`, `YANKI ÇANI`): tek yuvada iki işi kombolu yapar ve **1 yuvayı boşa çıkarır** (W2/W3 derinlik döngüsü).
   - *Kırkayak uyumu:* Eğer Claude yeni W4'te Kırkayak bacak/ayak sistemine geçtiyse, `EVOLUTIONS` + `FUSIONS` + `ROAD_EVENTS` tabloları ve `preview_swap()` önizleme mantığı doğrudan ayak yuvalarına taşınabilir.
2. **Walk Hero Esintili 5 Yol Olayı (`ROAD_EVENTS`) & 4 Yeni Düşman Arketipi:**
   - Yürüyüşün ortasında tek tıkla karar verilen *Kayıp Çorap Sandığı, Taş Örsü, Bozuk Otomat, Rüzgâr Yokuşu, Kaçak Tezgâh*.
   - Sıra dizilimini zorlayan yeni düşmanlar: `kalkanli` (zırhı `tekme` kırar), `itici` (geri iter), `hirsiz` (kombo/adım çalar), `bomba` (yakında patlar) + 0.8 sn önceden niyet telgraf simgeleri (`!`, `<<`, `~`, `*`).
3. **Kural Açan 4 Yeni Köy Binası & Taktiksel Adım Ritmi:**
   - Düz `+%` stat veren 5 binaya ek olarak: `tezgah` (kamp yenileme), `ors` (kampta kaynaşma ocağı), `yanki` (`MAKAS ADIM` yön değiştirme anında +%35 vuruş ve 6. adımda şok), `dolap` (başlangıç taşı seçimi).
   - Boss karşı-oyunları: `DÜĞÜM` ipi geri 3 adımda kopunca Boss kendisi sersemler; `SAKIZ` telgrafında geri yürüyen sakızı Boss'un suratına yapıştırır; `SOL TEK` 3. adımda `kalkan`/`zipla` kopyalarsa tökezler.

---

## 2. World 5 (`w5/`): ZEMİN KAT v2 Öne Çıkanlar

1. **BOĞAZ KESME / Ada Koparma (`Tectonic Cleave`):**
   - `SİL` (sağ tık) veya çatlak/yıkım sonucunda oda ikiye bölünürse, oyuncunun (`me`) bulunmadığı küçük kopuk ada (`<= 5` kare, `MAKAS BOĞAZI` sinerjisiyle `<= 7` kare) anında **"BOĞAZ KESİLDİ!"** olayıyla üstündeki tüm düşmanlarla birlikte boşluğa çöker (Boss varsa tutunup 5 hasar yer; düşen düşman başına zemin/şarj iadesi gelir).
   - `HUNGER := 18` kuralı aynen korunmuştur.
2. **4 Özel Zemin Karesi (`TILE_KINDS`):**
   - `yay` (üstüne basılan/itilen 1 kare daha kayar), `catlak` (üstünden çıkılınca boşluğa düşer), `geri` (üstünde düşman ölürse veya SİL ile silinirse +2 kare büyür), `sarj` (üstüne basınca +1 SİL hakkı verir).
3. **8 Bağlı Yama Sinerjisi (`SYNERGIES`) & Veri Küpü (`cube`):**
   - Uyumlu 2 yama birleşince otomatik açılan 8 üst sinerji: `BİLARDO` (`yay+domino`), `MAKAS BOĞAZI` (`kol+genis`), `UÇURUM DANSI` (`kenar+atla`), `ZEMİN FABRİKASI` (`sadaka+sarj`), `ÇELİK YEDEK` (`bant+kopya`), `BALYOZ TOKAT` (`yay+uclu`), `KENAR YANKISI` (`kenar+uclu`), `YAMA DEPOSU` (`kol+sarj`).
   - Odada 4 tur ömürlü **Veri Küpü** (kurtarılırsa +3 zemin, +1 SİL, +1 Yama Yenileme `[R]`) ve seni kenara itmeye çalışan **PİSTON** (`itici`) düşmanı.
4. **Tam *Into the Breach* Taktiksel Önizlemesi (`preview_action` & `preview_wipe`):**
   - Fare düşmanın üstündeyken vurunca nereye kayacağı, kime çarpacağı (domino) ve boşluğa düşüp düşmeyeceği (`DÜŞER!`) okla çizilir.
   - Fare SİL modundayken bir köprü karesinin üstüne gelince **kopup çökecek adanın tamamı** kehribar/kırmızı çerçeveyle canlı gösterilir.

---

## 3. Nasıl Test Edilir / Entegre Edilir?

### Bağımsız Testleri Koşturma (Canlı oyuna dokunmadan)
PowerShell'de `APPDATA` ve `LOCALAPPDATA`'yı `sloppy_sim` içeren geçici klasöre yönlendirerek:

```powershell
$sim = Join-Path $env:TEMP "sloppy_sim_w45_v2"
New-Item -ItemType Directory -Force -Path $sim | Out-Null
$env:APPDATA = $sim; $env:LOCALAPPDATA = $sim
& "C:\Users\HP\Desktop\Godot_v4.8-stable_win64.exe" --headless --path . res://docs/bekleyen_w45/w4/w4_self_test.tscn
& "C:\Users\HP\Desktop\Godot_v4.8-stable_win64.exe" --headless --path . res://docs/bekleyen_w45/w5/w5_self_test.tscn
```
*(Not: `.gdignore` varken Godot `--path .` dışarıdan verilen `.tscn` yolunu doğrudan çalıştırır; editörde görmek isterseniz `.gdignore` dosyasını geçici silebilirsiniz.)*

### Canlı Oyuna Entegrasyon Adımları (Claude İçin)
- **World 5'i doğrudan yükseltmek için:**
  1. `docs/bekleyen_w45/w5/w5_oda_v2.gd` başına `class_name W5Oda` ekleyip `scripts/w5/w5_oda.gd` üstüne koyun.
  2. `docs/bekleyen_w45/w5/w5_game_v2.gd` başına `class_name W5Game` ekleyip `const OdaV2 := preload(...)` satırını kaldırarak `var oda := W5Oda.new()` yapın (`OdaV2.` sabit başvurularını `W5Oda.` yapın) ve `scripts/w5/w5_game.gd` üstüne koyun.
  3. `tools/w45_check.tscn` testlerinin tamamı geriye uyumlu API sayesinde doğrudan çalışmaya devam eder.
- **World 4'ü yükseltmek veya Kırkayak ile birleştirmek için:**
  - Tam değiştirme yapılacaksa W5 ile aynı şekilde `class_name W4Yol` ve `class_name W4Game` ekleyip `scripts/w4/` içine taşıyın; Kırkayak sistemi korunacaksa `w4_yol_v2.gd` içindeki `EVOLUTIONS`, `FUSIONS`, `ROAD_EVENTS`, yeni `HOUSES`/`FOES` ve `w4_walk_hero_arastirma.md` içindeki Walk Hero bulgularını Kırkayak motoruna aktarın.
