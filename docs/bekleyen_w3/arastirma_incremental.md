# World 3 Parkur Incremental Araştırma ve Tasarım Raporu (3–5. Katlar)

> **Doğrulama ve Kaynak Şeffaflığı Notu:** Bu rapor, çalışma klasöründeki yerel tasarım/kod dosyaları ([lore.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/lore.md), [world3_tasarim.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/world3_tasarim.md), [OZET.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/OZET.md), [w3_tracks.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/w3_tracks.gd), [w3_rules.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/w3_rules.gd), [w3_lines.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/w3_lines.gd), [world3_durum.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/world3_durum.md), [build_world3.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/build_world3.py), [RAPOR.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/RAPOR.md)) ile canlı web araması özetlerine dayanmaktadır. Araç setinde harici web sayfalarının ham HTML'ini doğrudan açıp okuma olanağı bulunmadığından, dış web kaynaklarından aktarılan bilgiler **arama motoru özetlerine dayanmaktadır (sayfa doğrudan açılarak doğrulanmadı)**; arama özetinde dahi açıkça yer almayan alt ayrıntılar (ör. kesin dakika bazlı ilk 10 dakika açılışları, tam Steam inceleme sayıları veya tam URL slug'ları) ayrıca **`doğrulanmadı`** etiketiyle işaretlenmiştir. Hiçbir oyun adı veya sayı uydurulmamıştır.

---

## Mevcut World 3 Çerçevesi (Kısa Özet)

Yerel dosyalara göre World 3 (*Masaüstü Avı*), yandan kesitli (karınca yuvası benzeri) bir bilgisayar klasör şaftından aşağı inen **Avcı Disket**'i konu alır; anlatıcı **BULDOK**'tur (`s|` salak hâli + `l|` LOCK IN keskin hâli).

* **Hazır Olanlar (1. ve 2. Kat):**
  * **1. Kat (`C:\Masaüstü`):** *Kısayol Otlağı* (`YUVARLA`, parkur: `KISAYOL PARKURU`, ödül hareketi: **Duvar Zıplaması**) ve *Pencere Bahçesi* (`BÜYÜME`, parkur: `PENCERE TIRMANIŞI`, ödül hareketi: **Çift Zıplama**).
  * **2. Kat (`C:\İndirilenler`):** *İndirme Şelalesi* (`TEKRAR`, parkur: `YÜKLENİYOR...`, ödül hareketi: **Atılma [Shift]**) ve *Zip Mağarası* (`BULAŞMA`, parkur: `SIKIŞTIRILMIŞ.ZIP`, ödül hareketi: **Turbo Tuşu**), ardından Boss **ÜCRETSİZ_FULL_KURULUM.EXE**.
  * **Parkur Ekonomisi ([w3_tracks.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/w3_tracks.gd)):** Tur bitince **SEN - Kopya** hayalet işçisi açılır (en iyi tur hızını tekrarlar, kopya başına tur değerinin `%25`'i, en fazla 8 kopya, kopyanın kafasına basıp zıplama `kopya_kafa`, Bronz/Gümüş/Altın süre madalyaları `1.0x / 1.5x / 2.0x`, gizli altın kısayol `+%10` kalıcı gelir, `FARKLI KAYDET` ile yapıştırılan kuralların kopyalara ek etkisi).
* **Boş Olanlar (3–5. Katlar):**
  * **3. Kat (`C:\Resimlerim`):** Tasarım taslağında *Altı Parmak Galerisi* (`MIKNATIS`) ve *Boş Tuval* (`YERÇEKİMİ YOK`).
  * **4. Kat (`C:\Program Dosyaları`):** Tasarım taslağında *Güncelleme Bandı* (`RAY`) ve *Çakışma Arenası* (`KAVGA`).
  * **5. Kat (`C:\Sistem`):** İki kural birden kabul eden oda + son Boss **SEN - Kopya (2) SON**.
* **Uymamız Gereken Tasarım Kuralları ([OZET.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/OZET.md), [world3_tasarim.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/world3_tasarim.md), [RAPOR.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/RAPOR.md)):**
  * Karar olmayan hareket/gezdirme sıkar; hareketin kendisi bir seçim olmalı.
  * Sonsuz çarpımsal kombo ekonomiyi bozar (karışım çarpanları toplanır).
  * Fizik şansı kazananı rastgele belirlememeli.
  * Her turdan sonra satın alınabilecek somut bir hedef bulunmalı; saatlerce bekleten duvar, P2W, günlük seri ve gacha yok.

---

## Bölüm 1: Hareketi veya Beceriyi Gelire Çeviren 15 Oyun

Platform dağılımı: **Steam (7)**, **itch.io (3)**, **Roblox (3)**, **Web (3)** *(bazı oyunlar çoklu platformdadır)*.

### Karşılaştırma Özeti

| # | Oyun | Platform | Tür / Hareket Ekseni | Beceri / Bekleme Dengesi |
|---|---|---|---|---|
| 1 | **IGTAP** | Steam, itch.io, Web | 2D hassas parkur + klon otomasyonu | %60 Beceri / %40 Bekleme |
| 2 | **Depth Incremental** | Roblox | Aşağı merdiven inşa + katman keşfi | %25 Hareket-Keşif / %75 Bekleme |
| 3 | **Increformer** | itch.io, Web | 2D bloklara kafa atmalı zıplama | %50 Beceri / %50 Bekleme |
| 4 | **Johnny Upgrade** | Web | Süreli "öl-geliştir" platformer | %65 Beceri / %35 Tekrar |
| 5 | **Idle Slayer** | Steam, Web, Mobil | 2D koşu + zıplama/ok/bonus parkur | %70 Aktif Oyun / %30 Pasif |
| 6 | **Tap Ninja** | Steam, Mobil | 2D koşu + zamanlamalı kılıç/shuriken | %40 Aktif / %60 Pasif |
| 7 | **Chainbound Incremental** | Web (Galaxy.click) | Blok vuruş zamanlamalı zıplama | %45 Erken Beceri / %55 Otomasyon |
| 8 | **Climb and Jump Tower** | Roblox | Kule tırmanışı + serbest düşüş para toplama | %30 Hareket / %70 Simülatör Grind |
| 9 | **Roblox But Every Second You Get +1 Jump Power** | Roblox | Süreyle artan zıplama gücü + dikey obby | %25 Parkur / %75 Bekleme |
| 10 | **Hill Climber Incremental** | itch.io, Web | Dikleşen yokuş araç fiziği tırmanışı | %55 Fizik Becerisi / %45 Tekrar |
| 11 | **Grazed - Incremental Arcade** | Steam | Saldırı tuşsuz "sıyırma" kaçış arenası | %85 Beceri / %15 Meta-Geliştirme |
| 12 | **Astro Prospector** | Steam | Bullet-hell mermi kaçışlı uzay kazısı | %80 Beceri / %20 Meta-Ağaç |
| 13 | **Shelldiver** | Steam | 2D sualtı dalış ve denizanası avı | %65 Aktif Hareket / %35 Meta-Ağaç |
| 14 | **Learn to Fly 3** | Steam, Web | Dikey fırlatma + süzülme/itki fiziği | %50 İnşa-Kontrol / %50 Tekrar |
| 15 | **Burrito Bison: Launcha Libre** | Web, Mobil | Fırlatma + zamanlamalı yere çarpma ivmesi | %55 Zamanlama / %45 Grind |

---

### 1. IGTAP: an Incremental Game That's Also a Platformer
* **Platform:** Steam, itch.io, Web (Galaxy.click)
* **Ana Döngü:** Kısa ve hassas 2D parkur etaplarını manuel tamamla $\rightarrow$ bitiriş hızına göre enerji/kaynak üret $\rightarrow$ senin optimize ettiğin rotayı birebir tekrarlayan **klon orduları** çalıştır $\rightarrow$ üretim, hız ve hareket yetenekleri (dash, çift zıplama, renk değiştiren bloklar vb.) açıp eski parkurları daha hızlı ve gizli kısayollarla yeniden koş. *(Arama özetinden; sayfa doğrudan açılıp doğrulanmadı.)*
* **Beceri ile Bekleme Dengesi:** Oyunun ilk yarısında beceri odaklıdır; parkuru daha iyi koşmak klon gelirini doğrudan katlar. İkinci yarıda ise üretim çarpanları için bekleme ve küçük optimizasyon döngüleri ağırlaşır. *(Arama özetinden.)*
* **İlk 10 Dakikada Açılanlar:** 0–3. dk: 1. parkurun manuel bitirilmesi, ilk kaynak kazanımı ve ilk otomatik klonun rotaya bağlanması. 3–6. dk: Yükseltme ağacından üretim çarpanı, klon sayısı ve hız düğümleri. 6–10. dk: Daha sıkı zıplamalı 2. parkurun açılması, çift parkurlu klon ekonomisi ve sahte duvar/küçük boşluk arkasındaki ilk gizli çarpanın bulunması. *(Arama özetindeki rehbere göre; bizzat oynanıp doğrulanmadı.)*
* **Oyuncu Yorumlarında Övülenler:** Hassas platformer hissi ile incremental otomasyonun pürüzsüz birleşimi; yeni hareket yeteneklerinin (dash, çift zıplama, zip boost) eski parkurlara dönüp gizli yol bulmayı ödüllendirmesi; mekanik ustalığın somut gelire dönmesi. *(Arama özetinden.)*
* **Oyuncu Yorumlarında Şikâyet Edilenler:** İkinci yarıda temponun ağırlaşması ve bekleme süresinin artması; geç aşamada eski bölgelere erişimin beklenmedik biçimde kilitlenmesi ve haritanın fazla karanlıklaşması; saf idle oyuncularının "fazla platformer", saf platformer oyuncularının "fazla bekleme" diyerek ikiye bölünmesi. *(Arama özetinden.)*
* **Kaynak Bağlantıları:** https://store.steampowered.com/app/4364730/IGTAP_an_Incremental_Game_Thats_Also_a_Platformer/ , https://varii.itch.io/igtap

### 2. Depth Incremental
* **Platform:** Roblox (geliştirici: *Core Loop*)
* **Ana Döngü:** Yüzeyde pasif nakit kazan $\rightarrow$ aşağı inen sonsuz merdivenin basamaklarını tek tek satın al $\rightarrow$ belirli derinlik kapılarında yeni biyomlar/mekanikler (fosil kazısı, maden vagonu, ticaret noktası, katman boss'ları) aç $\rightarrow$ ekonomi yükseltmesi ile derinlik satın alma arasında denge kur $\rightarrow$ katman sonlarında Rebirth yapıp kalıcı çarpanla daha derine in. *(Arama özetinden; doğrudan açılıp doğrulanmadı.)*
* **Beceri ile Bekleme Dengesi:** Hareket becerisinden çok **mekânsal keşif ve yatırım önceliği** ağırlıklıdır (~%25 aktif yürüme/kazı/boss hazırlığı, %75 nakit biriktirme ve yeniden doğuş döngüsü). *(Arama özetinden.)*
* **İlk 10 Dakikada Açılanlar:** İlk dakikalarda yüzeyde temel pasif nakit (rehberlere göre 1 nakit/sn başlangıç — *doğrulanmadı*), ilk merdiven basamakları, temel yürüme hızı + nakit üretimi + çarpan yükseltmeleri ve **1. Katman (Dirt Layer, 0–110m)** içindeki ilk **Fosil** kazı alanları açılır. *(Arama özetindeki başlangıç rehberlerinden; doğrudan doğrulanmadı.)*
* **Oyuncu Yorumlarında Övülenler:** Sıradan Roblox "asset-flip" simülatörlerinden farklı olarak her katmanda yeni bir sistem sunan iyi tempo; fosil/shiny avı ile koleksiyon hissi; ışınlanma (teleport) gibi QoL çözümleri. *(Arama özetinde "~%96 olumlu, 100k+ oy" ifadesi yer aldı — ham Roblox sayfası açılmadığı için kesin sayı doğrulanmadı.)*
* **Oyuncu Yorumlarında Şikâyet Edilenler:** Geç oyunda yükseltme optimizasyonu ya da Rebirth yapılana kadar ilerlemenin sert duvarlara takılması ve tekrar hissi. *(Arama özetinden.)*
* **Kaynak Bağlantısı:** https://www.roblox.com/games/124326759606321/Depths

### 3. Increformer (*Incremental Platformer Demo*)
* **Platform:** itch.io, Web (Galaxy.click) — geliştirici: `t_aaron`
* **Ana Döngü:** WASD/ok tuşlarıyla dinamik fizikli bir kareyi kontrol edip yukarıdaki yüzen bloklara zıplayarak çarp $\rightarrow$ puan ve parça (shard) üret $\rightarrow$ zıplama yüksekliği, yerçekimi ayarı, çarpanlar ve otomatik klon/yardımcılar satın alarak daha yüksek platformlara ve renkli bölgelere ulaş. *(Arama özetinden.)*
* **Beceri ile Bekleme Dengesi:** Orta denge (~%50 aktif zıplama ve platform yerleştirme, %50 klon/çarpan biriktirme); zıplama fiziği güçlendikçe ulaşamadığın rafları kırma hissi verir. *(Arama özetinden.)*
* **İlk 10 Dakikada Açılanlar:** İlk bloklara zıplayarak temel puan üretimi, ilk zıplama yüksekliği / yerçekimi yükseltmeleri ve üst platformlara çıkış; ancak dakika bazlı tam açılış sırası kaynak açılmadığı için **doğrulanmadı**.
* **Oyuncu Yorumlarında Övülenler:** Aktif platformer hareketiyle "sayı büyüme" döngüsünün yaratıcı bileşimi; daha önce çıkılamayan bir platforma ilk kez ulaşmanın yüksek tatmini. *(Arama özetinden.)*
* **Oyuncu Yorumlarında Şikâyet Edilenler:** Dar aralıklı platformlarda fiziğin ve kontrollerin zaman zaman "dağınık/kaygan" hissettirmesi; turuncu/kırmızı ped gibi bölgelere ulaşma ve klon verimliliği dengesi; erken sürümlerde kayıt dışa/içe aktarma ve çevrimdışı ilerleme eksikliği. *(Arama özetinden.)*
* **Kaynak Bağlantısı:** https://t-aaron.itch.io/incremental-platformer-demo

### 4. Johnny Upgrade
* **Platform:** Web (Armor Games, Coolmath Games — klasik Flash/HTML5)
* **Ana Döngü:** Neredeyse hiçbir yeteneği olmayan (zıplayamayan, çok kısa ömür sayaçlı) karakterle bölüme fırlatıl $\rightarrow$ ölmeden toplayabildiğin kadar madeni para topla $\rightarrow$ otomatik olarak dükkâna dönüp hareket hızı, zıplama, ek süre, çift zıplama, silah ve cephane satın al $\rightarrow$ bölüm sonu boss'una kadar ilerle. *(Arama özetinden.)*
* **Beceri ile Bekleme Dengesi:** Saf "fail-forward" aktif döngü (~%65 platform/kaçış becerisi, %35 kısa tekrar); pasif bekleme yoktur, her 5–30 saniyelik tur yeni bir yükseltme aldırır. *(Arama özetinden.)*
* **İlk 10 Dakikada Açılanlar:** Zaten toplam süresi kısa (~10–20 dk — *doğrulanmadı*) olduğu için ilk 10 dakikada yürüme hızı, zıplama, süre uzatma (3 sn'den yukarı), çift zıplama/dash ve ilk silah-cephane yükseltmelerinin büyük bölümü açılır. *(Arama özetinden.)*
* **Oyuncu Yorumlarında Övülenler:** Çaresiz bir çöp adamdan güçlü bir kahramana dönüşmenin aşırı hızlı ve tatmin edici mikro-ilerlemesi; kısa ve zamanı suistimal etmeyen süresi; her başarısız turun bile bir alım sağlaması. *(Arama özetinden.)*
* **Oyuncu Yorumlarında Şikâyet Edilenler:** Hareket parametreleri (hız/zıplama) hızla arttıkça kontrolün bir süre kayganlaşması; beceri ile istatistik gerilimi (fazla kasınca platformer zorluğunun silinmesi veya boss mermilerinde yalnız refleks duvarına çarpılması). *(Arama özetinden.)*
* **Kaynak Bağlantıları:** https://armorgames.com/play/14844/johnny-upgrade , https://www.coolmathgames.com/0-johnny-upgrade

### 5. Idle Slayer
* **Platform:** Steam, Web, Mobil
* **Ana Döngü:** 2D yatay düzlemde otomatik koşan karakterle zıpla, para ve kutu topla, düşmanları kılıç/yayla kes $\rightarrow$ parayla saniye başı gelir (CpS) veren ekipman al $\rightarrow$ düşmanlardan gelen **Souls (Ruh)** ile Ascension (prestij) yapıp devasa yetenek ağacından kalıcı mekanikler (görevler, portallar, bonus parkur etapları) aç. *(Arama özetinden.)*
* **Beceri ile Bekleme Dengesi:** Adında "Idle" geçmesine karşın ilerleme ağır biçimde **aktif oyuna** yaslanır (~%70 aktif zıplama/yay/bonus parkur, %30 pasif gelir). *(Arama özetinden.)*
* **İlk 10 Dakikada Açılanlar:** Çok sade başlangıç: temel zıplama ve madeni para toplama, ilk temel ekipman (Kısa Kılıç vb.) ile CpS artışı, ilk canavar/ruh toplama ve ilk Ascension/görev hazırlığı. *(Kesin 10. dakika sınırı ve ilk ağaç düğüm fiyatları doğrudan doğrulanmadı.)*
* **Oyuncu Yorumlarında Övülenler:** Aktif katılım (zıplama, yay atışı, bonus etapları); temiz piksel sanat ve chiptune müzik; zorunlu olmayan, isteğe bağlı reklam/monetizasyon yapısı. *(Arama özetinden.)*
* **Oyuncu Yorumlarında Şikâyet Edilenler:** "Idle" adına rağmen çevrimdışı ilerlemenin aktif oyuna kıyasla çok yavaş kalması; orta-geç oyunda haftalar/aylar süren sert ilerleme duvarları; geç oyunda ağır RNG'li eşya/mini-oyun sistemleri ve tekrara düşen Ascension başlangıçları. *(Arama özetinden.)*
* **Kaynak Bağlantısı:** https://store.steampowered.com/app/1353300/Idle_Slayer/

### 6. Tap Ninja
* **Platform:** Steam, Mobil
* **Ana Döngü:** Yandan kayan koşucu ekranında üstüne gelen düşmanlara zamanlamalı katana darbesi/shuriken vur $\rightarrow$ düşen altınla Japon köyünde pasif gelir binaları kur $\rightarrow$ çağ atlayarak ve Ascension (Elixir) yaparak teknoloji ağacında ilerle. *(Arama özetinden.)*
* **Beceri ile Bekleme Dengesi:** Başta aktif zamanlama (saldırı/kombo) öne çıkar, köy binaları büyüdükçe ikinci ekran pasif oyununa kayar (~%40 aktif, %60 pasif). *(Arama özetinden.)*
* **İlk 10 Dakikada Açılanlar:** Manuel tıklama/darbeyle ilk düşman dalgaları, ilk katana/tıklama hasarı yükseltmeleri ve pasif altın üreten ilk köy binaları (Çiftlik, Ev, Kereste Atölyesi gibi temel yapılar) ile ilk başarımlar. *(Arama özetinden; kesin açılış sırası doğrudan doğrulanmadı.)*
* **Oyuncu Yorumlarında Övülenler:** Rahatlatıcı piksel sanat tarzı; agresif zorunlu reklamların olmaması; uzun soluklu ikinci monitör oyunu olarak temiz akışı. *(Arama özetinden.)*
* **Oyuncu Yorumlarında Şikâyet Edilenler:** Kale (fortress) aşamasından sonra geç oyun dengesinin sertçe yavaşlaması ve bir sonraki eşik için yüzlerce saatlik aynı tekrarın gerekmesi. *(Arama özetinden.)*
* **Kaynak Bağlantısı:** https://store.steampowered.com/app/1891700/Tap_Ninja__Idle_game/

### 7. Chainbound Incremental
* **Platform:** Web (Galaxy.click)
* **Ana Döngü:** Karakteri zıplatıp havada asılı bloğa çarptırarak puan üret (düşük zıplamada zamanlama/beceri ister, kritik vuruş şansı vardır) $\rightarrow$ birkaç dakikada bir gelen "frenzy" çarpanlarını değerlendir $\rightarrow$ üstel yükseltmeler ve kozmetikler al $\rightarrow$ Ascension ile puan başına kalıcı `+%1` çarpan kazan. *(Arama özetinden.)*
* **Beceri ile Bekleme Dengesi:** İlk dakikalarda zıplama yüksekliği düşük olduğu için vuruş zamanlaması beceri ister; yükseltmeler ve otomasyon açıldıkça bekleme/prestij ağırlığına kayar. *(Arama özetinden.)*
* **İlk 10 Dakikada Açılanlar:** Temel blok vuruşu, ilk kritik/frenzy tetiklenmesi ve ilk çift amaçlı yükseltmeler; ancak dakika bazlı tam düğüm listesi **doğrulanmadı**.
* **Oyuncu Yorumlarında Övülenler:** Otomasyon öncesi erken oyundaki aktif zamanlama hissi; 2026 sonundaki denge yamalarıyla hızlanan prestij akışı. *(Arama özetinden.)*
* **Oyuncu Yorumlarında Şikâyet Edilenler:** Erken sürümlerde yerel otomatik kayıt (autosave) bulunmaması ve `S`/`L` ile elle kayıt aktarımı gerektirdiği için sekme kapatan oyuncuların ilerleme kaybetmesi. *(Arama özetinden.)*
* **Kaynak Bağlantısı:** https://galaxy.click *(Arama özetinde `galaxy.click` platformunda yer aldığı doğrulandı; kesin oyun slug'ı doğrudan açılıp doğrulanmadı.)*

### 8. Climb and Jump Tower
* **Platform:** Roblox
* **Ana Döngü:** Ünlü kule/yapılara (Özgürlük Heykeli, Eyfel vb.) tırman $\rightarrow$ zirveden "Win" kazan $\rightarrow$ tepeden aşağı atlayıp havadaki paraları toplayarak düş (ne kadar yüksekten atladıysan o kadar çok para) $\rightarrow$ kanat (tırmanma hızı) ve evcil hayvan (çarpan) alıp yeni dünyalara geç. *(Arama özetinden.)*
* **Beceri ile Bekleme Dengesi:** Düşük mekanik beceri, yüksek simülatör tekrarı (~%30 aktif tırmanma ve düşüşte para toplama, %70 çarpan/pet grind). *(Arama özetinden.)*
* **İlk 10 Dakikada Açılanlar:** 0–2. dk: İlk kısa kuleye temel hızla tırmanış. 2–5. dk: İlk atlayış ve ilk para toplama. 5–10. dk: İlk **Kanat** (tırmanma hızı) ve ilk **Pet** (çarpan) alımı, 2–3. turda hız artışının hissedilmesi ve sıradaki dünya kapısına yönelim. *(Arama özetindeki incelemeden; bizzat oynanıp doğrulanmadı.)*
* **Oyuncu Yorumlarında Övülenler:** "Tırman $\rightarrow$ tepeden atla $\rightarrow$ para yağmuru" döngüsünün anlık dopamini; sık mevsimsel etkinlik/dünya güncellemeleri; kodlarla F2P başlangıcın kolaylığı. *(Arama özetinden.)*
* **Oyuncu Yorumlarında Şikâyet Edilenler:** İlerledikçe tipik Roblox simülatör yorgunluğuna ve ağır tekrar duvarına dönüşmesi; sık Robux/gamepass satın alma pencereleri. *(Arama özetinden.)*
* **Kaynak Bağlantısı:** https://www.roblox.com/games/123921593837160/Climb-and-Jump-Tower

### 9. Roblox But Every Second You Get +1 Jump Power
* **Platform:** Roblox (geliştirici: *PolarObby* — benzer klonları da yaygındır)
* **Ana Döngü:** Oyunda kaldığın her saniye zıplama gücün `+1` artar $\rightarrow$ büyüyen zıplamanla giderek devasalaşan dikey kuleleri ve obby engellerini aş $\rightarrow$ zirve ödülü/Win kazanıp Rebirth ile saniye başı kazanım çarpanını büyüt ve yeni dünyalara geç. *(Arama özetinden.)*
* **Beceri ile Bekleme Dengesi:** Çok yüksek bekleme ağırlığı (~%25 basit platform/obby yönlendirme, %75 süreyle güç biriktirme). Zor bir zıplamayı beceriyle geçemezsen birkaç dakika bekleyip tüm engelin üstünden uçabiliyorsun. *(Arama özetinden.)*
* **İlk 10 Dakikada Açılanlar:** İlk saniyelerde küçük basamakları aşma, ilk kısa kule/obby bitişi ve ilk Win/Rebirth döngüsü; ancak kesin ilk 10 dakikalık kule eşikleri ve yükseltme listesi **doğrulanmadı**.
* **Oyuncu Yorumlarında Övülenler:** Düşük giriş eşiği; tek bloktan dev kalelerin üstünden atlamaya geçmenin görsel tatmini; klasik obby'lerdeki düşme sinirini sabırla aşabilme rahatlığı. *(Arama özetinden.)*
* **Oyuncu Yorumlarında Şikâyet Edilenler:** Türdeki klon bolluğu ve kopyala-yapıştır arayüzler; statlar yükselince 3D parkurun anlamını yitirip yüzeysel bir gimmicke dönüşmesi; 2x güç/uçan halı gibi P2W gamepass baskısı. *(Arama özetinden.)*
* **Kaynak Bağlantısı:** https://www.roblox.com/games/10681346822/Roblox-but-every-second-you-get-1-Jump-Power

### 10. Hill Climber Incremental
* **Platform:** itch.io / Web (geliştirici: *Perpetual Learner*)
* **Ana Döngü:** Her denemede daha da dikleşen ve acımasızlaşan bir tepeye araçla tırmanmaya çalış $\rightarrow$ devrilince/kalınca ulaştığın yüksekliğe göre para kazan $\rightarrow$ araç fiziğini (motor, tutuş vb. — *kesin yükseltme adları doğrulanmadı*) geliştirip daha yükseğe tırman. *(Arama özetinden.)*
* **Beceri ile Bekleme Dengesi:** Aktif fizik dengesi ile tekrarın karışımı (~%55 araç kontrolü, %45 yükseltme tekrarı); pasif bekleme yerine deneme-yanılma odaklı. *(Arama özetinden.)*
* **İlk 10 Dakikada Açılanlar:** İlk kısa tırmanış denemeleri ve temel araç yükseltmeleri; dakika bazlı kesin açılış listesi **doğrulanmadı**.
* **Oyuncu Yorumlarında Övülenler:** Erken prototip olmasına karşın tırmanma fiziğini incremental döngüye uyarlayan ilham verici konsept. *(Arama özetinden.)*
* **Oyuncu Yorumlarında Şikâyet Edilenler:** Para kazanımı ile ilerleme hızı arasındaki denge sorunları, zorluk eğrisinin sertliği ve erken ulaşılan yükseltme sınırları (caps). *(Arama özetinden.)*
* **Kaynak Bağlantısı:** https://perpetual-learner.itch.io/hill-climber-incremental

### 11. Grazed - Incremental Arcade
* **Platform:** Steam (geliştirici: *Luciano Bercini*)
* **Ana Döngü:** Saldırı tuşu yoktur; dar bir arenada hareket edip düşmanları ve tehlikeleri **ölümcül yakınlıktan sıyırarak (graze)** kes $\rightarrow$ kesintisiz yakın geçişlerle kombo barını doldurup *Hyper Mode* ve *Supernova* kaosunu tetikle $\rightarrow$ ölünce (turlar saniyeler–birkaç dakika sürer) kazanılan Shard'larla kalıcı meta-ağaçtan yükseltme ve kural değiştiren Glyph/Relic aç. *(Arama özetinden.)*
* **Beceri ile Bekleme Dengesi:** Çok ağır beceri odaklı (~%85 refleks/konumlanma, %15 meta-yükseltme); güçlendikçe pasifleşmez, tersine yüksek kombo daha agresif hareket zorlar. *(Arama özetinden.)*
* **İlk 10 Dakikada Açılanlar:** Saniyelik ilk kısa denemeler, ilk Shard kazanımı, demo yamalarıyla ucuzlatılan ilk meta-ağaç düğümleri, ilk Flow Glyph mekaniği ve ilk Hyper Mode patlaması. *(Kesin ilk 10 düğüm adı doğrudan doğrulanmadı.)*
* **Oyuncu Yorumlarında Övülenler:** "Bir tur daha" dürtüsü yüksek, kısa seanslara (Steam Deck dahil) mükemmel uyan arcade-incremental dengesi; yavaş başlangıçtan neon kaosa tırmanan güç hissi. *(Arama özetinden.)*
* **Oyuncu Yorumlarında Şikâyet Edilenler:** Neon görsellerin ve yüksek hızın zaman zaman ekran okunabilirliğini bozması; hareket kısıtlarını yanlış tartınca erken oyunda ani ve sinir bozucu ölümler. *(Arama özetinden.)*
* **Kaynak Bağlantısı:** https://store.steampowered.com/app/5058280/Grazed__Incremental_Arcade/

### 12. Astro Prospector
* **Platform:** Steam
* **Ana Döngü:** Fare takibi veya WASD ile uzay maden gemisini sürerek düşman mermilerinden (bullet-hell) kaç ve "cofferoid" (kahve asteroitleri) kaz $\rightarrow$ pilotun **kafein sayacı** bitip gözleri kapanınca ya da ölünce tur biter $\rightarrow$ toplanan kahve çekirdeği/hurdayla büyük yetenek ağacından süre, silah, verim ve **Boost** hareketi aç. *(Arama özetinden.)*
* **Beceri ile Bekleme Dengesi:** Çok ağır aktif beceri (~%80 bullet-hell kaçış, %20 ağaç optimizasyonu); oyuncular stat basarak zorlukları pas geçemediklerini, kaçış becerisinin şart olduğunu vurguluyor. *(Arama özetinden.)*
* **İlk 10 Dakikada Açılanlar:** İlk kısa kafein süreli maden turları, yetenek ağacının sağ kanadındaki ilk verim/kaynak düğümleri, temel lazer hasarı/can düğümleri ve erken açılması önerilen **Boost** hareket yeteneği. *(Arama özetindeki Steam rehberlerinden; dakika bazlı kesin sıra doğrulanmadı.)*
* **Oyuncu Yorumlarında Övülenler:** Yükseltmelerin oyunu senin yerine oynamaması, hareket ve kaçış becerisinin sonuna kadar anlamlı kalması; sıkı kontrol ve tatmin edici ağaç. *(Arama özetinden.)*
* **Oyuncu Yorumlarında Şikâyet Edilenler:** "Durdurulamaz güç" bekleyen saf incremental oyuncularının sert bullet-hell beceri duvarına çarpması; erken aşamada yükseltme havuzunun sınırlı kalıp saf reflekse zorlaması; çıkış döneminde çözünürlük/fare sıfırlanması gibi teknik pürüzler. *(Arama özetinden.)*
* **Kaynak Bağlantısı:** https://store.steampowered.com/app/3503440/Astro_Prospector/

### 13. Shelldiver
* **Platform:** Steam *(yerel [RAPOR.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/RAPOR.md) verisine göre 18.277 inceleme, %98 olumlu — bu proje için doğrudan esin kaynaklarından biri)*
* **Ana Döngü:** Yaşlı kaplumbağa olarak 2D sualtı biyomlarına dal $\rightarrow$ oksijen bitmeden denizanası ve kaynak yakala $\rightarrow$ yüzeye çıkıp sat $\rightarrow$ derli toplu yetenek ağacından oksijen tankı, dalış derinliği ve yakalama verimi geliştirerek daha derin biyomlara in ve köy işini büyüt. *(Arama özetinden.)*
* **Beceri ile Bekleme Dengesi:** Orta-yüksek aktif hareket, düşük stres (~%65 aktif yüzme/rota/zaman yönetimi, %35 ağaç planlama); pasif bekleme duvarı yok. *(Arama özetinden.)*
* **İlk 10 Dakikada Açılanlar:** İlk kısa dalışlar, ilk denizanası satışları, ilk oksijen tankı, dalış derinliği ve ağ/yakalama verimliliği yükseltmeleriyle başlangıç biyomunun alt katmanına iniş. *(Arama özetinden; kesin düğüm adları ve fiyatları doğrulanmadı.)*
* **Oyuncu Yorumlarında Övülenler:** 3–5 saatte %100 bitirilebilen, oyuncunun zamanına saygılı, cilalı ve "rahatlatıcı" (cozy) kısa-form incremental tasarımı; gereksiz grind duvarı olmaması. *(Arama özetinden.)*
* **Oyuncu Yorumlarında Şikâyet Edilenler:** Aylarca sürecek sonsuz idle arayan oyuncular için tam ritme girmişken kısa sürede bitmesi *(çoğunlukla büyük bir kusur olarak değil beklenti farkı olarak anılıyor)*. *(Arama özetinden.)*
* **Kaynak Bağlantısı:** https://store.steampowered.com/app/3862670/Shelldiver/

### 14. Learn to Fly 3 *(ve serinin kökü Learn to Fly 2)*
* **Platform:** Steam, Web
* **Ana Döngü:** Parça parça (gövde, fırlatıcı, itici, kanat/denge) derme çatma bir uzay aracı inşa et $\rightarrow$ pengueni dikey fırlat ve havada denge/itki zamanlamasını yönet $\rightarrow$ ulaştığın irtifa ve hedeflere göre para kazan $\rightarrow$ yeni parçalar ve araştırma yükseltmeleriyle uzaya çık. *(Arama özetinden.)*
* **Beceri ile Bekleme Dengesi:** Dengeli (~%50 inşa stratejisi + uçuş sırasında açı/itki kontrolü, %50 para biriktirme turları); yanlış ağırlık/itki seçimi iyi pilotluğu bile aşağı çeker, iyi uçuş zayıf parçayla eşik geçtirir. *(Arama özetinden.)*
* **İlk 10 Dakikada Açılanlar:** İlk birkaç düşük irtifa fırlatması, ucuz başlangıç fırlatıcı/itici yükseltmeleri, temel ağırlık/dayanıklılık ayarı ve pasif başlangıç parası/yakıt verimliliği veren ilk araştırma düğümleri. *(Arama özetinden; kesin parça adları doğrulanmadı.)*
* **Oyuncu Yorumlarında Övülenler:** Ücretsiz (F2P) olmasına rağmen adil ve ödeme duvarı olmayan yapı; parça kombinasyonlarını denemenin bulmaca tadı; yüksek nostalji ve mizah. *(Arama özetinden.)*
* **Oyuncu Yorumlarında Şikâyet Edilenler:** Payload Mode gibi alternatif modlarda ani zorluk sıçramaları; son kademe uzay parçaları için tekrarlayan para turları. *(Arama özetinden.)*
* **Kaynak Bağlantısı:** https://store.steampowered.com/app/589870/Learn_to_Fly_3/

### 15. Burrito Bison: Launcha Libre
* **Platform:** Web (Kongregate), Mobil (Android/iOS)
* **Ana Döngü:** Güreş iplerinden karakteri fırlat $\rightarrow$ havadayken **zamanlamalı aşağı çarpma (slam)** ile özel jelibon ayıları ezerek ivmeni koru ve pasta/kurabiye kapılarını kır $\rightarrow$ durunca mesafe/ezilen düşman parasıyla hız, zıplama, kayganlık, yeni güreşçi ve özel jelibon yükseltmeleri al $\rightarrow$ Rift (prestij) döngüsüyle katla. *(Arama özetinden.)*
* **Beceri ile Bekleme Dengesi:** Orta-yüksek aktif zamanlama (~%55 doğru anda slam basma ve özel hedefleri vurma, %45 kapı kırmak için stat kasma). *(Arama özetinden.)*
* **İlk 10 Dakikada Açılanlar:** İlk fırlatmalar, temel fırlatma gücü / zıplama / kayganlık yükseltmeleri, ilk özel jelibonların görülmesi ve ilk pasta kapısına çarpıp geri dönme döngüsü. *(Kesin 10. dakika yükseltme tablosu doğrulanmadı.)*
* **Oyuncu Yorumlarında Övülenler:** Yüksek ivmeli, çok tatmin edici vuruş hissi ("juice"); canlı çizgi film sanatı; en kısa ve kötü turun bile mutlaka küçük bir geliştirme aldırması ("bir tur daha" etkisi). *(Arama özetinden.)*
* **Oyuncu Yorumlarında Şikâyet Edilenler:** İlk büyük pasta kapısını aşmak için erken oyunda onlarca tekrar gerektiren grind duvarı; piñata açmak için 30 saniyelik reklam izletme ve reklam sunucusu hatalarının arcade temposunu bölmesi. *(Arama özetinden.)*
* **Kaynak Bağlantısı:** https://www.kongregate.com/games/kongregate/burrito-bison-launcha-libre

---

### Bölüm 1'den World 3 İçin Çıkan 5 Altın Ders

1. **Kimlik Çatışmasını Önle (*IGTAP* + *Astro Prospector* + *Johnny Upgrade* dersi):** Saf idle oyuncusu geçilemeyen beceri duvarından, saf platformer oyuncusu ise statla kolaylaşan veya bekleten parkurdan şikâyet ediyor. World 3'teki **Madalya (`Bronz/Gümüş/Altın`) + `SEN - Kopya` hız kaydı + Buldok'un taşıma seçeneği (`cok_dusus`)** doğru yolda: *bitirmek erişilebilir, hızlı ve şık bitirmek üssel ödüllü* olmalı.
2. **Eski Parkurları Yeniden Anlamlı Kıl (*IGTAP* dersi):** Oyuncuların en sevdiği an, 3–5. katlarda açılan yeni mekanikle 1–2. kat parkurlarına dönüp eski rekoru paramparça etmek ve gizli `altin` kısayolları açmak. *IGTAP*'ın en çok eleştirilen hatasını (geç oyunda eski alanları kilitlemek) kesinlikle yapma.
3. **Kısa ve Dolu Tut (*Shelldiver* + *Johnny Upgrade* vs. *Idle Slayer* + *Tap Ninja* dersi):** 20–40 dakikalık sıkı tempolu World 3'te en büyük düşman "bekleme duvarı". Her 2–3 dakikada bir mekanik dönüşmeli; 3, 4 ve 5. katlar sadece "daha uzun ve dikenli parkur" olursa oyuncu kopar.
4. **Görsel Okunabilirliği Koru (*IGTAP* + *Grazed* dersi):** *IGTAP*'ta karanlık geç aşamalar, *Grazed*'de aşırı neon efektler şikâyet konusu. `C:\Sistem` karanlık olsa bile oyuncu silüeti, tehlike (`cember`, `x`, `ates`) ve hedef net parlamalı.
5. **Hareketin Kendisi Gelir Kararı Olsun (*OZET.md* + *Roblox +1 Jump* dersi):** Stat büyüyünce parkurun üstünden uçup geçmek (Roblox `+1 Jump` şikâyeti) oyunu yüzeysel yapar. 3–5. katlarda yükseltmeler parkuru **anlamsızlaştırmamalı**, parkur içinde **yeni risk/ödül kararları** açmalı.

---

## Bölüm 2: Incremental Olmayan 15 Popüler Oyunun Mekaniğini World 3'e Çevirme

Her fikir; mevcut 1–2. kat hareket setinin (**Duvar Zıplaması, Çift Zıplama, Atılma, Turbo**), **SEN - Kopya** hayalet işçilerinin ve **FARKLI KAYDET (`[C]`/`[V]`)** kural sisteminin üstüne oturacak şekilde tasarlanmıştır.

> **Öncel İş (Kim Yaptı?) Doğrulama Notu:** Aşağıda "taramada bulunamadı" yazan yerler, bu araştırmadaki web aramasında ticari/yaygın bir incremental uyarlamasına rastlanmadığı anlamına gelir; evrende hiç yoktur iddiası değildir (**doğrulanmadı**).

---

### Kat 3 (`C:\Resimlerim` — *Altı Parmak Galerisi* & *Boş Tuval*) Adayları

#### 1. Splatoon — Yüzey Boyama & Boyada Hızla Kayma
* **Hangi Kata Oturur:** **3. Kat — `C:\Resimlerim` (`Boş Tuval` / `Altı Parmak Galerisi`)**
* **Çevrilen Mekanik:** Zemin ve duvarları kendi mürekkebinle boyama; kendi boyanın üstünde hızla kayma/doldurma, rakip boyada yavaşlama ve harita kapsama yüzdesi üzerinden skor/avantaj üretme.
* **Bizde Ucube Hâli ("ELLE ÇİZİM / MS PAINT PARKURU"):** Disket önceki hayatında elle çizen sanatçıydı; `C:\Resimlerim` ise yapay zekâ slopunun ürettiği gri "gürültü (diffusion noise)" ile kaplı. Avcı Disket koştukça, zıpladıkça ve bıçak savurdukça platformları **kendi el çizimi mürekkebiyle** boyar! Boyalı blokta kayma hızı artar, boyalı duvardan zıplama daha yükseğe atar; arkadan sızan AI Slop pikselleri ise boyasız yerleri yeniden griye bulayıp yapışkan hâle getirir. `SEN - Kopya` hayaletleri sırtlarında taşma yapan dev boya rulolarıyla koşup senin yolunu taze tutar.
* **Para / Geliştirme Döngüsü:** Para birimi **PİKSEL** (veya **FİRÇA**). Tur sonu ödülü = `Taban Ödül × (Boyalı Yüzey % Çarpanı) × Madalya`. Yükseltmeler: Fırça Genişliği, Mürekkep Kuruma Direnci (AI gürültüsüne karşı), Boyalı Yüzey Hız Primi, Kopya Fırçası. `FARKLI KAYDET` sinerjisi: `BULAŞMA` yapıştırınca mürekkep komşu bloklara sıçrar; `YUVARLA` yapıştırınca ölen slop dev boya rulosuna döner.
* **Neden Daha Önce Yapılmamış / Kim Yaptı:** Web aramasında *Mini Splatoon* gibi itch.io hayran arcade prototipleri bulundu; ancak yüzey boyamayı parkur hızına ve klon ekonomisine bağlayan ticari bir incremental **taramada bulunamadı (doğrulanmadı)**. Nedeni: piksel tabanlı boya simülasyonu pahalıdır ve boya kalıcı kalırsa 2. turda karar ölür (AI gürültüsünün yavaşça geri sızması bu sorunu çözer).
* **Yapım Zorluğu:** **3 / 5** — Gerçek akışkan/piksel maskesi yerine her `blok`/`raf` 16–32 px'lik dilimlere bölünür (`PackedFloat32Array`), basit bir şerit shader'ı ile boyalı görünüm verilir. Mevcut `W3Tracks` verisine temiz oturur.

#### 2. Katamari Damacy — Yuvarlandıkça Nesne Yapıştırıp Büyüyen Top
* **Hangi Kata Oturur:** **3. Kat — `C:\Resimlerim` (`Altı Parmak Galerisi`)** *(1. kattaki `YUVARLA` kuralının parkur ölçeğine evrilmiş hâli)*
* **Çevrilen Mekanik:** Küçük bir yapışkan topu yuvarlayarak kendinden küçük nesneleri üstüne yapıştırma, top büyüdükçe daha iri nesneleri yutabilme.
* **Bizde Ucube Hâli ("KATMAN YUMAĞI / .PSD TOPU"):** Disket galerideki bozuk AI tablolarından kopan altıncı parmakları, yamuk dişleri ve `.png` çerçevelerini önünde yuvarlayıp **Katman Yumağı** yapar. Başta küçücük top dar borulardan geçer; büyüdükçe büyük tabloları yutar ama dar kısayollara sığmaz — oyuncu topu ne zaman **yarma/bırakma (sağ tık)** ve hangi yan yoldan geçeceğini seçer.
* **Para / Geliştirme Döngüsü:** Para birimi **KATMAN**. Tur sonunda topun kapıya çarptığında ağırlığı/yutulan parça sayısına göre paraya dönüşür. Yükseltmeler: Yapışkanlık Eşiği (daha büyük dosyaları erken yutma), İtme İvmesi, Top Çekirdek Değeri, Kopya Top Taşıyıcıları. `MIKNATIS` kuralıyla etraftaki parçalar topa kendiliğinden yapışır.
* **Neden Daha Önce Yapılmamış / Kim Yaptı:** itch.io'da *Grow Sphere - Absorb the World* gibi accretion (büyüyen küre) prototipleri ve *Hole.io* tarzı mobil oyunlar var; fakat 2D parkur mimarisi (top büyüyünce yolların kapanması/açılması) + incremental kopya döngüsü **taramada bulunamadı (doğrulanmadı)**. Nedeni: değişken çaplı fizik gövdesinin 2D platformlarda sıkışma (stuck) hatası üretme riski yüksektir.
* **Yapım Zorluğu:** **4 / 5** — Değişken yarıçaplı itilen topun `kay`, `don`, `yay` parçalarıyla etkileşimi ve `w3_track_bot.gd` doğrulaması epey fizik ayarı ister.

#### 3. Marvel's Spider-Man — Sarkaç Ağıyla Salınım ve Zirvede Bırakma İvmesi
* **Hangi Kata Oturur:** **3. Kat — `C:\Resimlerim` (`Boş Tuval` — `YERÇEKİMİ YOK` / düşük yerçekimli galeri)**
* **Çevrilen Mekanik:** Tavan/kanca noktasına ip atıp sarkaç hareketiyle ivme kazanma, yayın en alt-ileri noktasında ipi bırakarak yüksek teğetsel hızla fırlama.
* **Bizde Ucube Hâli ("VEKTÖR HALATI / BEZİER SALLANMA"):** Boş Tuval'de grafik tasarım programındaki **Kalem Aracı (Pen Tool)** çapa noktaları havada asılıdır. Avcı Disket imleç bıçağını bu çapa noktalarına fırlatıp Bezier eğrisi çizerek sallanır! Doğru anda bırakırsan "kusursuz eğri" parlar ve hızın paraya dönüşür; yanlış anda bırakırsan çirkin kırık poligona dönüp yere çakılırsın.
* **Para / Geliştirme Döngüsü:** Para birimi **VEKTÖR**. Havada yere değmeden zincirlenen her sallanma + bırakma anındaki hız (`vx`) ödülü katlar. Yükseltmeler: Halat Menzili, Teğetsel Fırlatma Çarpanı, Çapa Çekim Toleransı, Otomatik İp Kesme Penceresi.
* **Neden Daha Önce Yapılmamış / Kim Yaptı:** itch.io'da *Tower Hook* ve *Project Skyhook* gibi kanca hareket prototipleri var; ancak sarkaç fiziğini incremental yükseltme ve klon tekrarına bağlayan belirgin bir oyun **taramada bulunamadı (doğrulanmadı)**. Nedeni: sarkaç fiziğinin kontrol hissi zordur; stat artınca oyuncu kontrolsüzce duvarlara çarpabilir (*Johnny Upgrade* şikâyeti).
* **Yapım Zorluğu:** **3 / 5** — Godot 2D'de dairesel ip kısıtı (distance constraint) ~80 satır kodla deterministik yazılabilir, fakat parkur ölçülendirmesi ve bot testi dikkat ister.

#### 4. Getting Over It with Bennett Foddy — Tek Kaldıraç Tırmanışı & Düşünce Tüm Yüksekliği Kaybetme
* **Hangi Kata Oturur:** **3. Kat — `C:\Resimlerim` (Dikey *Kırpma / Çöp Tablo Kulesi*)**
* **Çevrilen Mekanik:** Zorlu bir dikey tırmanışta kayıt noktası (checkpoint) olmadan yükselme; tek hata seni alt katmanlara geri düşürür.
* **Bizde Ucube Hâli ("KIRPMA KULESİ / DÜŞÜŞ SİGORTASI"):** Çalınmış çizimlerin ve bozuk kırpılmış JPEG'lerin üst üste yığıldığı devasa bir dikey galeri şaftı! Disket yükseldikçe `Yükseklik Çarpanı` artar; ama bu parkurda otomatik `kayit` disketi yoktur — her an "Çık ve Parayı Al (Kaydet)" kapısına atlayıp elindekini cebe atabilir ya da bir kat daha tırmanıp **her şeyi riske atabilirsin**. Düşersen aşağıdaki çöp yığınına inip o turdaki katlanmış çarpanı yakarsın (taban hurda yine kalır, `OZET.md` kuralına uygun!).
* **Para / Geliştirme Döngüsü:** Para birimi **PİKSEL YIĞINI**. Yükseldikçe metre başı gelir artar; "Şimdi Bozdur vs. Bir Kat Daha Çık" (push-your-luck) kararı verirsin. Yükseltmeler: Düşüş Sigortası (düşerken paranın %X'ini koruma), Geçici Disket Çivisi (tur başına 1 manuel checkpoint), Tutunma Sürtünmesi, Kopya Halat Taşıyıcıları.
* **Neden Daha Önce Yapılmamış / Kim Yaptı:** itch.io'da *Gatting Over It* gibi klonlar ve Roblox'ta *Climb and Jump Tower* var; ancak gerçek "düşünce çarpan kaybetme" gerilimi ile incremental'ın konforlu ilerlemesini dengeleyen ticari oyun **taramada bulunamadı (doğrulanmadı)**. Nedeni: aşırı ceza idle oyuncusunu kaçırır; "bozdur ya da devam et" düğmesi bu gerilimi tatlıya bağlar.
* **Yapım Zorluğu:** **2 / 5** — Mevcut `PENCERE TIRMANIŞI` dikey parkur kodunun üstüne tek yeni mekanik: kademeli yükseklik çarpanı + tur içi "Bozdur" istasyonları.

#### 5. VVVVVV — Anlık Yerçekimi Tersine Çevirme (Tavan-Taban Koşusu)
* **Hangi Kata Oturur:** **3. Kat — `C:\Resimlerim` (`Boş Tuval` — tasarım dokümanındaki `YERÇEKİMİ YOK` kuralıyla doğrudan eşleşir)**
* **Çevrilen Mekanik:** Zıplama yerine tek tuşla yerçekimini anında aşağı/yukarı çevirerek tavanda ve tabanda koşma; düşerken yalnızca yatay yön verebilme.
* **Bizde Ucube Hâli ("DİKEY ÇEVİR / FLIP VERTICAL"):** Görüntü düzenleyicideki "Dikey Çevir (Flip Vertical)" komutu parkurun kendisine bulaşmış! Boş Tuval'de `[w3_jump]` zıplatmak yerine Disket'in (ve odadaki ganimetlerin) yerçekimini ters çevirir. Tavanda yürürken tabandaki kırmızı `X` dikenlerinden kaçar, havada süzülürken `bit` dizilerini toplar, tam tavan-taban geçişinde bıçak savurup havadaki slopları kesersin.
* **Para / Geliştirme Döngüsü:** Para birimi **TERS PİKSEL**. Her başarılı tavan-taban çevirişi (dikenlere değmeden) bir "Çevirme Zinciri" biriktirir; yere/tavana inerken tam hizalı geçiş (perfect flip) hız ve para bonusu verir. Yükseltmeler: Düşüş Hızı (hızlı geçiş = hızlı tur), Havada Yatay Kontrol, Çevirme Anı Mıknatıs Çapı, Kopya Ters-Yerçekimi Modu.
* **Neden Daha Önce Yapılmamış / Kim Yaptı:** Doğrudan *VVVVVV* yerçekimi çevirmesini temel alan ticari bir incremental **taramada bulunamadı (doğrulanmadı)**. Nedeni: tek başına yerçekimi çevirme birkaç turda ezberlenir; hızlanan düşüş + çevirme zinciri çarpanı + `FARKLI KAYDET` ile başka odaya yapıştırılabilmesi ("Kısayol Otlağı'nda koyunlar tavana yapışır!") mekaniği canlı tutar.
* **Yapım Zorluğu:** **1 / 5** — Mevcut `CharacterBody2D` fiziğinde yalnızca `gravity_sign = -gravity_sign` ve sprite `flip_v` değişir; Godot 2D'de en ucuz ve en temiz uygulanan mekaniktir.

---

### Kat 4 (`C:\Program Dosyaları` — *Güncelleme Bandı* & *Çakışma Arenası*) Adayları

#### 6. Neon White — Tek Kullanımlık Kartları Havada Yakarak Hareket Yeteneği Çıkarma
* **Hangi Kata Oturur:** **4. Kat — `C:\Program Dosyaları` (`Çakışma Arenası` / `Güncelleme Bandı`)**
* **Çevrilen Mekanik:** Parkur boyunca yerde duran kartları toplama; her kart hem birincil bir saldırı/araç olarak kullanılabilir hem de **yakılıp (discard)** tek kullanımlık özel bir hareket yeteneğine (çift zıplama, ileri atılma, yere çarpma, kanca) dönüşür. En hızlı speedrun rotası, hangi kartı nerede yakacağına bağlıdır.
* **Bizde Ucube Hâli ("KIRIK .DLL DESTESİ"):** `C:\Program Dosyaları` eksik `.dll` hatalarıyla dolu. Parkurun içine saçılmış `zipla.dll`, `dash.dll`, `ez.dll`, `sonlandir.dll` kartlarını koşarken kapıyorsun (elde en fazla 2 kart). Sol tıkla kartı normal saldırı/kalkan için kullanabilirsin; **Sağ Tık (Sil/Yak)** ile `.dll`'yi anında çöpe atıp çılgın bir hareket patlaması yaparsın (`zipla.dll` yak $\rightarrow$ süper yüksek sıçrama; `ez.dll` yak $\rightarrow$ aşağı roket dalışı ve yay sıçraması; `sonlandir.dll` yak $\rightarrow$ önündeki güvenlik duvarını delip ışınlanma)!
* **Para / Geliştirme Döngüsü:** Para birimi **PAKET** (veya **DLL**). Yakılan her `.dll` ile kırılan rekor tur süresi, tüm `SEN - Kopya` işçilerinin hızını kalıcı olarak artırır! Ayrıca parkur bitişinde "artırılan / yakılan kart" dengesine göre verimlilik bonusu verilir. Yükseltmeler: Parkura Ek `.dll` Yerleştirme (yeni kısayol rotaları açar!), Kart Yakma İtki Gücü, El Kapasitesi (`2 -> 3` kart), Çöp Kopya Kartı (kopyaların da kart yakıp hızlanması).
* **Neden Daha Önce Yapılmamış / Kim Yaptı:** Tek kullanımlık hareket kartlarını speedrun parkuru + incremental klon ekonomisiyle birleştiren bir oyun **taramada bulunamadı (doğrulanmadı)**. Nedeni: hem el yapımı parkur rota tasarımı hem kart ekonomisi hem de otomasyon dengesini aynı oyunda kurmak tasarım yükü gerektirir; ama bizde `w3_tracks.gd` zaten el yapımı rota + klon kaydı altyapısına sahip!
* **Yapım Zorluğu:** **3 / 5** — `w3_tracks.gd`'ye `["dll", a, v, "tur"]` parça tipi, 2–3 yuvalık basit FIFO kart kuyruğu ve 4 farklı tek-kullanımlık hareket impuls işlevi eklenir.

#### 7. Tony Hawk's Pro Skater — Rayda Kayma, Kombo Zincirleme ve Yere Basıp Kilitleme (Bail Riski)
* **Hangi Kata Oturur:** **4. Kat — `C:\Program Dosyaları` (`Güncelleme Bandı` — tasarım dokümanındaki `RAY` kuralıyla birebir örtüşür)**
* **Çevrilen Mekanik:** Raylarda kayma, duvar sekmesi ve zıplamaları yere düz basmadan tek bir kesintisiz **kombo** hâlinde birleştirme; temiz iniş skoru cebe indirir, çarpıp düşmek (bail) birikmiş komboyu yakar.
* **Bizde Ucube Hâli ("GÜNCELLEME RAYI & DERLEME KOMBOSU"):** Disket, dosya yollarının ve yükleme çubuğu raylarının üstünde metal sürgüsüyle kayar (`GRIND`). Havada duvar zıplaması $\rightarrow$ balon kesme $\rightarrow$ atılma $\rightarrow$ ray kayışı yaptıkça tepede **DERLENİYOR... x1 $\rightarrow$ x2 $\rightarrow$ x5 $\rightarrow$ x12** sayacı büyür. Yeşil kayıt disketine ya da parkur sonuna güvenle inersen `DERLEME BAŞARILI` diyerek tüm kombo paraya çevrilir; kırmızı `X` ya da pres'e çarparsan `MAVİ EKRAN (0x0000KOMBO)` çıkar ve o anki kilitsiz kombo sıfırlanır (taban tur parası yine korunur).
* **Para / Geliştirme Döngüsü:** Para birimi **YAMA**. Gelir = `Baz Kazanç + (Zincirlenen Hareket × Çeşitlilik)`. Yükseltmeler: Ray Kayış Hızı, Kombo Bozulma Affı (coyote/manual süresi), Sigortalı Önbellek (düşünce kombonun %30'unu kurtarma), Kopya Gösteri Payı.
* **Neden Daha Önce Yapılmamış / Kim Yaptı:** itch.io'da *Tony Hawk's Existential Nightmare*, *SK8-BIT* gibi arcade kaykay oyunları var; fakat "kombo kilitle / düşersen yak" risk döngüsünü incremental parkur ekonomisine bağlayan ticari oyun **taramada bulunamadı (doğrulanmadı)**. Nedeni: kombo çarpanı kontrolsüz büyürse ekonomiyi patlatır (`OZET.md`: üst sınır + toplanan çarpan şart).
* **Yapım Zorluğu:** **3 / 5** — Ray (`bant`/`raf` üstü grind durumu) + kombo sayacı + güvenli iniş/çarpma olayları mevcut duruma rahat eklenir.

#### 8. Ultrakill — Tekrarı Cezalandıran Stil Sayacı & Hareket Teknolojisi
* **Hangi Kata Oturur:** **4. Kat — `C:\Program Dosyaları` (`Çakışma Arenası`)**
* **Çevrilen Mekanik:** Aynı hamleyi üst üste yapmak "Tazelik (Freshness)" puanını düşürür; farklı hamleleri (zıplama, kayma, parry, havada vuruş, para sektirme) harmanlamak Stil Derecesini (`D -> C -> B -> A -> S -> SS -> SSS`) yükseltir.
* **Bizde Ucube Hâli ("SLOP CEZASI & ORİJİNALLİK SAYACI"):** Tema ile müthiş örtüşür! Aynı hareketi üst üste yapmak (sadece yürüyüp kesmek ya da düz zıplamak) sistem tarafından **"SLOP TESPİT EDİLDİ (%40 KOPYA)"** diye damgalanır ve kazanç düşer. Duvar zıplaması $\rightarrow$ havada kesme $\rightarrow$ kopya kafasına basma (`kopya_kafa`) $\rightarrow$ atılma $\rightarrow$ balon sektirme şeklinde hamle değiştirdikçe derece `KOPYA -> JPEG -> PNG -> RAW -> ELLE ÇİZİM!` diye tırmanır!
* **Para / Geliştirme Döngüsü:** Para birimi **ORİJİNAL**. Derece kademeleri doğrudan parkur bitiş ödülünü ve o turda kesilen slop ganimetini çarpar (`1.0x -> 1.3x -> 1.7x -> 2.2x -> 3.0x` gibi sınırlı basamaklarla). Yükseltmeler: Tazelik Unutma Süresi (hamlelerin daha hızlı "taze" sayılması), Yeni Stil Hareketleri (havada para fırlatıp bıçakla sektirme = `+1` kademe!), Kopya Stil Taklidi.
* **Neden Daha Önce Yapılmamış / Kim Yaptı:** *Grazed* kombo yükselişini kullanıyor ancak hamle tekrarını cezalandıran *Ultrakill* tarzı "Freshness / Style Rank" tabanlı bir incremental **taramada bulunamadı (doğrulanmadı)**. Nedeni: çoğu incremental oyunu tek bir optimal hamleyi spamlamaya izin verir; tekrarı cezalandırmak pasif oyuncuya sürtünme yaratabilir (yalnız bonus çarpanı etkileyip taban geliri kesmemek bu riski çözer).
* **Yapım Zorluğu:** **2 / 5** — Son 5 hareketin kaydını tutan küçük bir halka tampon (ring buffer) + stil çubuğu HUD'u yeterlidir; mevcut hareket setiyle anında çalışır.

#### 9. Portal — Momentum Koruyan İkili Geçitler ("Hızlı Giren Hızlı Çıkar")
* **Hangi Kata Oturur:** **4. Kat — `C:\Program Dosyaları` (`Güncelleme Bandı` / `Kısayol Tüneli`)**
* **Çevrilen Mekanik:** İki yüzeye giriş ve çıkış portalı açma; birinden hangi hızla girersen öbüründen o hızla çıkma, hatta iki portalı alt-üst koyup düşüş ivmesini biriktirme.
* **Bizde Ucube Hâli ("SYMLINK PORTALLARI / KISAYOL AÇ"):** Masaüstü kısayol oklarını parkur duvarlarına çakıyorsun: `[1]` ile **KAYNAK (`C:\...`)**, `[2]` ile **KISAYOL (`.lnk`)**! Bir çukurun dibine giriş, yüksek duvara çıkış koyup aşağı atlıyorsun — kazandığın düşüş hızıyla parkurun yarısını üstten uçarak geçiyorsun. En ucube yanı: **`SEN - Kopya` işçilerin de senin açık bıraktığın portallardan geçiyor!** Yani portal yerleştirme bir nevi fabrika borulamasına dönüşüyor.
* **Para / Geliştirme Döngüsü:** Para birimi **KISAYOL BAĞI**. Tur süresi kısaldıkça ve portaldan çıkış hızı yükseldikçe gelir artar. Yükseltmeler: Terminal Hız Sınırı (portaldan çıkış hız tavanı), Portal Sayısı (1 çift $\rightarrow$ 2 çift), Hızdan Para Üretme (hız göstergesi kırmızıya çıkınca ekstra `bit` dökülmesi), Kopya Portal Kullanımı.
* **Neden Daha Önce Yapılmamış / Kim Yaptı:** Reddit/itch.io'da küçük portal-bulmaca jam oyunları var ama momentum koruyan portalları incremental kopya ekonomisine bağlayan ticari oyun **taramada bulunamadı (doğrulanmadı)**. Nedeni: sınırsız düşüş hızı 2D fizikte duvardan geçme (collision tunneling) ve "iki portal arası sonsuz hız = sonsuz para" açığı üretir (kesin hız tavanı + portal başına soğuma şart).
* **Yapım Zorluğu:** **4 / 5** — 2D'de portal kenarı çarpışma aktarımı, hız vektör dönüşümü ve kopya rotalarının dinamik portallara uyumu özenli fizik kodu ister.

#### 10. Crypt of the NecroDancer — Ritim/Vuruş Senkronizasyonlu Hareket Çarpanı
* **Hangi Kata Oturur:** **4. Kat — `C:\Program Dosyaları` (`Güncelleme Bandı` / bozuk Ses Sürücüsü & Keygen Müziği)**
* **Çevrilen Mekanik:** Müziğin vuruşuna (beat) denk gelen her hareket/saldırı para çarpanını yükseltir; ritmi kaçırmak çarpanı sıfırlar.
* **Bizde Ucube Hâli ("HERTZ RİTMİ / KEYGEN.EXE"):** 2. kattaki `KEYGEN GRİBİ` şakasının devamı ("Arkada müzik çalıyor, kapanmıyor"): `C:\Program Dosyaları`'nda sistem saati ve korsan keygen chiptune'u ekranda atar! Zıplama, atılma veya kesme tuşuna vuruş anında basarsan Disket'in etrafında ses dalgası patlar ve `HERTZ ÇARPANI` yükselir (`x1 -> x2 -> x4`). Ritim kaçırırsan ölmezsin (platformer kontrolü bozulmaz!), sadece çarpan x1'e iner.
* **Para / Geliştirme Döngüsü:** Para birimi **HERTZ**. Ritimli zıplamalar hem daha uzak itki verir hem de yol boyu `bit` değerini çarpar. Yükseltmeler: Vuruş Tolerans Penceresi (`±90ms -> ±150ms`), Overclock BPM (müziği hızlandır = daha hızlı vuruş = daha yüksek gelir tavanı), İlk Hata Kalkanı, Kopya Metronomu.
* **Neden Daha Önce Yapılmamış / Kim Yaptı:** **Dance Dance Incremental** (Steam/itch.io — [Steam](https://store.steampowered.com/app/4658230/Dance_Dance_Incremental/), [itch.io](https://twinpixels.itch.io/dance-dance-incremental)) ritim + incremental birleşimini nota ızgarasıyla başarıyla yaptı; ancak bunu 2D parkur hareketine entegre eden yaygın oyun **taramada bulunamadı (doğrulanmadı)**. Nedeni: ses gecikmesi (audio latency) ve ritimsiz/sessiz oynayan oyuncular için görsel metronom kalibrasyonu zordur.
* **Yapım Zorluğu:** **3 / 5** — Godot'da `AudioServer.get_time_since_last_mix()` ile vuruş penceresi kurmak temizdir; asıl iş görsel kalibrasyon ve sessiz modda okunabilirliktir.

#### 11. Mirror's Edge — Kesintisiz Akış (Flow) İvmesi & Kırmızı Optimal Hat
* **Hangi Kata Oturur:** **4. Kat — `C:\Program Dosyaları` (`Güncelleme Bandı`)**
* **Çevrilen Mekanik:** Durmadan koşma, kayma, duvar koşusu ve engelden atlama zinciriyle hız/akış (Flow) barını doldurma; kırmızı "Runner Vision" görsel rehberiyle ideal hız çizgisini takip etme.
* **Bizde Ucube Hâli ("ÖNBELLEK AKIŞI / RAM CACHE FLOW"):** Disket durduğu an "Disk Okuma Hatası" verir gibi yavaşlar ve **Önbellek Barı** sıfırlanır. Hiç fren yapmadan `bant`, `kay`, `yay` ve duvarlardan aktıkça hız adım adım artar, arkada kırmızı sistem çizgisi (optimal rota) belirir ve CPU fan sesi yükselir! Yükseltmeler ivme tavanını ve virajda hız koruma oranını büyütür.
* **Para / Geliştirme Döngüsü:** Para birimi **ÖNBELLEK (MB/sn)**. Kazanılan para doğrudan `Anlık Hız × Mesafe` formülünden akar; duraksamadan bitirilen turlar "Kesintisiz Veri Akışı" bonusu verir. Yükseltmeler: İvme Kazanımı, Duvar Zıplamasında Hız Koruma, Kayma Sürtünme Azaltma, Termal Kısma (Throttle) Tavanı.
* **Neden Daha Önce Yapılmamış / Kim Yaptı:** itch.io'da WildKing67'nin **Exponential Speed Game** ([itch.io](https://wildking67.itch.io/exponential-speed-game)) oyunu slide-hop ile üssel hızlanan 3D parkur prototipi yaptı; ancak 2D ekonomi, kopya ve kural birleşimiyle tam bir incremental **taramada bulunamadı (doğrulanmadı)**. Nedeni: hız aşırı artınca 2D kamerada oyuncu önüne çıkacak engeli göremez hâle gelir (kamera ileri kaydırma ve hız tavanı şart).
* **Yapım Zorluğu:** **2 / 5** — Mevcut `turbo` ve yatay hız koduna akış barı + dinamik kamera ileri-bakışı (look-ahead) + hız-tabanlı gelir katsayısı eklenir.

---

### Kat 5 (`C:\Sistem` — *Çift Kural Odası* & Final Boss *`SEN - Kopya (2) SON`*) Adayları

#### 12. Braid — Zamanı Geri Sarma ve Geçmişteki Kendi Gölgenle Canlı İş Birliği
* **Hangi Kata Oturur:** **5. Kat — `C:\Sistem` (Final Katı + `SEN - Kopya (2) SON`)**
* **Çevrilen Mekanik:** (*Braid* 5. Dünya mekaniği) Bir eylem dizisini kaydedip zamanı geri sardığında, geçmişteki kendi eylemlerini birebir oynatan bir **Zaman Gölgesi** doğar; şimdiki sen ile geçmişteki gölgen aynı anda çalışıp tek kişinin çözemeyeceği kapıları, şalterleri ve yükseltileri aşar.
* **Bizde Ucube Hâli ("CTRL+Z ZAMAN GÖLGESİ / KO-OP KOPYA"):** 1. kattan beri arkada pasif para basan `SEN - Kopya` sonunda **aktif oyun ortağın** olur! `C:\Sistem`'de tek kişinin geçemeyeceği çift şalterli güvenlik duvarları, iki kuralı aynı anda besleyen yuvalar ve tek zıplamayla ulaşılamayan yüksek çekirdek kapıları vardır. Disket `[Z]` (`Ctrl+Z`) ile son 8–12 saniyeyi geri sarar; geçmişteki gölgen şaltere basılı tutarken ya da havada dururken, şimdiki sen gölgenin **kafasına basıp (`kopya_kafa`!)** çekirdek kısayoluna fırlar!
* **Para / Geliştirme Döngüsü:** Para birimi **GERİ YÜKLEME NOKTASI (SYS)**. Normal rota tek gölgesiz de geçilebilir (daha yavaş/düşük ödül), ama `Ctrl+Z` gölge iş birliğiyle açılan gizli çekirdek yolları tur süresini yarıya indirip ödülü katlar — ve bu ko-op ikili kayıt doğrudan otomatik `SEN - Kopya` çiftine dönüşüp pasif geliri de uçurur! Yükseltmeler: Geri Sarma Penceresi (`6 sn -> 14 sn`), Eşzamanlı Aktif Gölge Sayısı (`1 -> 2`), Gölge Kafa Sıçrama Gücü, Senkronizasyon Bonusu (gölgeyle aynı anda hedef kesme).
* **Neden Daha Önce Yapılmamış / Kim Yaptı:** *Chronotron* ve *Cursor\*10* bunu bulmaca-platformer olarak yaptı; *IGTAP* ise kaydedilen klonları pasif gelir işçisi olarak incremental'a taşıdı. İkisini birleştirip *aktif geri sarma + kendi gölgenle canlı parkur ko-op'u + bu ko-op kaydının otomasyona dönüşmesi* fikrini uygulayan bir incremental **taramada bulunamadı (doğrulanmadı)**. Nedeni: deterministik durum geri sarması + çoklu gölge çarpışması mühendislik olarak zahmetlidir.
* **Yapım Zorluğu:** **4 / 5** — `w3_tracks.gd` zaten hayalet/kopya kaydı mantığına sahip; ancak anlık `Ctrl+Z` zaman kaydı tamponu (ring buffer: konum, hız, saldırı, etkileşim) ve şalter/boss senkronizasyonu ciddi test ister.

#### 13. Baba Is You — Bölüm İçindeki Fiziksel Kural Bloklarını İterek Kuralları Yazma
* **Hangi Kata Oturur:** **5. Kat — `C:\Sistem` (`Çift Kural Odası` — `FARKLI KAYDET`'in nihai evrimi)**
* **Çevrilen Mekanik:** Bölüm içindeki metin bloklarını fiziksel olarak itip cümle kurarak (`WALL IS STOP`, `BABA IS YOU`) bölüm fiziğini ve kazanma kuralını anlık değiştirme.
* **Bizde Ucube Hâli ("REGEDIT BLOKLARI"):** 1–4. katta kuralları odaların duvarından `[C]/[V]` ile taşıyordun. `C:\Sistem`'de ise **Kayıt Defteri (Regedit)** açıkta duruyor: parkurun içinde fiziksel olarak itip/bıçakla vurup yerini değiştirebildiğin anahtar blokları var (`KOPYA = YAY`, `DİKEN = PARA`, `DUVAR = YOK`, `HIZ = GELİR`)! Ama aynı anda yalnızca **2 cümle** (Çift Kural Odası!) aktif olabiliyor: koşarken blokları itip "dikenleri paraya çevir", sonra geri dönüp "kopyaları yaya çevir" diyerek kendi parkurunun fiziğini hack'liyorsun!
* **Para / Geliştirme Döngüsü:** Para birimi **ANAHTAR (REG)**. Keşfedilen her yeni geçerli Regedit cümlesi tıpkı `MIXES` defteri gibi ilk bulunuş ödülü ve kalıcı çarpan verir; ayrıca kurduğun 2 cümle hem aktif parkuru hem otomatik kopya üretimini şekillendirir. Yükseltmeler: Yeni Regedit Kelime Blokları açma, Blok İtme Menzili (bıçakla uzaktan itme), Şablon Kayıt Yuvası (tek tuşla ön-ayarlı Regedit dizilimine geçiş).
* **Neden Daha Önce Yapılmamış / Kim Yaptı:** *Baba Is You* için hayran demake'leri var; fakat fiziksel kural bloklarını incremental parkur ekonomisine bağlayan ticari oyun **taramada bulunamadı (doğrulanmadı)**. Nedeni: kombinasyon patlaması çok kolay "sonsuz para açığı" veya "imkânsız kilitlenme (softlock)" yaratır; ayrıca her kural çiftinin parkur fiziğiyle test edilmesi ağır yük bindirir.
* **Yapım Zorluğu:** **5 / 5** — Kombinasyonel kural motoru + çarpışma/fizik değişimleri + softlock/exploit koruması + `w3_track_bot.gd` uyumluluğu en pahalı seçenektir.

#### 14. SUPERHOT — Zaman Yalnızca Sen Hareket Ettiğinde Akar
* **Hangi Kata Oturur:** **5. Kat — `C:\Sistem` (İşlemci Çekirdeği / Güvenlik Duvarı Tüneli)**
* **Çevrilen Mekanik:** Oyuncu durduğunda zaman neredeyse durur; oyuncu hareket ettiğinde veya ateş ettiğinde tüm mermiler ve düşmanlar gerçek hızında akar.
* **Bizde Ucube Hâli ("%0 CPU / YANIT VERMİYOR SAATİ"):** `C:\Sistem` aşırı yoğun lazerler, dönen `cember` sürüleri ve saniyede üç kez inen `pres` sıkıştırıcılarıyla doludur — gerçek zamanlı geçmek neredeyse imkânsızdır. Ama durduğun an **CPU %0'a düşer**, tüm sistem donar ("yanıt vermiyor") ve mermiler havada asılı kalır! Adım attığın an sistem yeniden akar. Mikro-adımlarla imkânsız mermi boşluklarından süzülürsün; tur bitince oyun senin koşunu **gerçek hızda (100% CPU)** oynatır ve `SEN - Kopya` o insanüstü refleksli çizgiyi tam hızda basıp para yağdırır!
* **Para / Geliştirme Döngüsü:** Para birimi **SAAT DÖNGÜSÜ (GHz)**. Ne kadar tehlikeye yakın (sıyrık mesafesi, *Grazed* esintili) ve ne kadar az duraksayarak bitirirsen **Verimlilik Çarpanı** o kadar büyür. Yükseltmeler: Dururken Minimum Akış (tam donma), Hareket Anı Yavaşlatma Oranı (Overclock/Underclock), Sıyrık Bonusu Yarıçapı, Gerçek-Zamanlı Kopya Hızı.
* **Neden Daha Önce Yapılmamış / Kim Yaptı:** itch.io'da *Katana Timetrial* gibi zaman-durdurma jam prototipleri var; ancak ticari incremental uyarlaması **taramada bulunamadı (doğrulanmadı)**. Nedeni: incremental oyunların özü olan "zaman geçtikçe pasif para akması" ile "durunca zaman dursun" kuralı felsefi olarak çatışır (çözüm: pasif kopya ekonomisi ayrı saatte akmaya devam eder, yalnızca aktif parkurun fizik saati `time_scale` ile yavaşlar!).
* **Yapım Zorluğu:** **2 / 5** — Yalnızca aktif parkur nesnelerinin `delta * motion_factor` ile güncellenmesi (global `Engine.time_scale` yerine yerel `track_delta`) Godot'da çok temiz uygulanır; pasif ekonomi ve müzik bozulmaz.

#### 15. Outer Wilds — Sabit Süreli Dönüşen Zaman Döngüsü & Bilgiyle Kestirme Açma
* **Hangi Kata Oturur:** **5. Kat — `C:\Sistem` (`Zorunlu Windows Güncellemesi` Döngüsü)**
* **Çevrilen Mekanik:** Her döngüde (ör. 22 dk, bizde 60 sn) dünya deterministik biçimde değişir (bir yer kumla dolar, başka bir köprü çöker, gizli bir kapı yalnızca son dakikalarda açılır); oyuncu fiziksel eşyadan çok **zamanlama bilgisiyle** kestirmeler bulur.
* **Bizde Ucube Hâli ("60 SANİYELİK ZORUNLU YENİDEN BAŞLATMA"):** `C:\Sistem` her 60 saniyede bir "Güncelleme için yeniden başlatılıyor..." geri sayımıyla başa sarar! Ama bu 60 saniye sabit değildir:
  * `00–20. sn`: Önbellek temiz, alt tünel açık ama üst köprü henüz yüklenmemiş.
  * `20–40. sn`: RAM köprüleri oluşur, alt tünel geçici dosyalarla (`.tmp` seli) dolarak kapanır.
  * `40–60. sn`: Çekirdek kapağı yalnız son 15 saniyede açılır ve devasa ödüllü `altin` kasası görünür!
  Oyuncu hangi saniyede nerede olacağını öğrenerek her yükseltmeyle döngünün daha geç ve kârlı bir kapısına yetişir.
* **Para / Geliştirme Döngüsü:** Para birimi **ÇALIŞMA SÜRESİ (UPTIME)**. Döngü bitmeden ulaştığın en derin zaman-penceresi ödülü belirler; kazandığın para ve yükseltmeler yeniden başlatmada kalıcıdır. Yükseltmeler: "Daha Sonra Hatırlat" (+10 sn döngü uzatma!), Ön-Yükleme (köprülerin daha erken açılması), Zaman Çizelgesi Haritası (hangi kapının kaçıncı saniyede açılacağını HUD'da gösterme), Kopya Zamanlayıcısı.
* **Neden Daha Önce Yapılmamış / Kim Yaptı:** **Idle Loops** ve **Stuck in Time** zaman döngüsü incremental türünü kurdu; fakat bunlar metin/eylem-kuyruğu tabanlıdır. Saniye saniye dönüşen fiziksel 2D parkur haritasıyla birleşen bir incremental **taramada bulunamadı (doğrulanmadı)**. Nedeni: bilgiye dayalı keşif tek seferliktir; döngüyü 3 kez çözen oyuncu artık bekleme yapmak zorunda kalabilir (yükseltmeyle kapı zamanlarını öne çekmek bunu azaltır).
* **Yapım Zorluğu:** **3 / 5** — `w3_tracks.gd` parçalarına `[baslangic_sn, bitis_sn]` aktif penceresi ve 60 saniyelik deterministik saat eklenir; bot testi sabit tohumlu zamanlamayla yapılabilir.

---

### Bölüm 2 Özet Tablosu

| # | Popüler Oyun | World 3 Katı | Bizde Ucube Adı | Öncel İş (Tarama) | Zorluk |
|---|---|---|---|---|---:|
| 1 | Splatoon | Kat 3 (`C:\Resimlerim`) | Elle Çizim / Mürekkep Parkuru | Hayran prototipleri; inc. bulunamadı | 3/5 |
| 2 | Katamari Damacy | Kat 3 (`C:\Resimlerim`) | Katman Yumağı (.PSD Topu) | *Grow Sphere* (itch); parkur inc. yok | 4/5 |
| 3 | Marvel's Spider-Man | Kat 3 (`C:\Resimlerim`) | Vektör Halatı (Bezier Sallanma) | *Tower Hook* vb.; inc. bulunamadı | 3/5 |
| 4 | Getting Over It | Kat 3 (`C:\Resimlerim`) | Kırpma Kulesi / Düşüş Sigortası | *Gatting Over It*, Roblox kule; risk-inc. yok | 2/5 |
| 5 | VVVVVV | Kat 3 (`C:\Resimlerim`) | Dikey Çevir (Flip Vertical) | Taramada bulunamadı | 1/5 |
| 6 | Neon White | Kat 4 (`C:\Program Dosyaları`) | Kırık .DLL Destesi | Taramada bulunamadı | 3/5 |
| 7 | Tony Hawk's Pro Skater | Kat 4 (`C:\Program Dosyaları`) | Güncelleme Rayı & Derleme Kombosu | Arcade kaykaylar; bail-inc. yok | 3/5 |
| 8 | Ultrakill | Kat 4 (`C:\Program Dosyaları`) | Slop Cezası & Orijinallik Sayacı | *Grazed* (kısmen kombo); tazelik-inc. yok | 2/5 |
| 9 | Portal | Kat 4 (`C:\Program Dosyaları`) | Symlink Portalları | Küçük jam denemeleri; inc. yok | 4/5 |
| 10 | Crypt of the NecroDancer | Kat 4 (`C:\Program Dosyaları`) | Hertz Ritmi (Keygen Beat) | *Dance Dance Incremental* (ızgara); parkur yok | 3/5 |
| 11 | Mirror's Edge | Kat 4 (`C:\Program Dosyaları`) | Önbellek Akışı (RAM Flow) | *Exponential Speed Game* (3D); 2D inc. yok | 2/5 |
| 12 | Braid | Kat 5 (`C:\Sistem`) | Ctrl+Z Zaman Gölgesi (Ko-op Kopya) | *Chronotron* + *IGTAP* (ayrı); birleşimi yok | 4/5 |
| 13 | Baba Is You | Kat 5 (`C:\Sistem`) | Regedit Kural Blokları | Demake'ler; inc. bulunamadı | 5/5 |
| 14 | SUPERHOT | Kat 5 (`C:\Sistem`) | %0 CPU / Yanıt Vermiyor Saati | *Katana Timetrial* vb.; inc. yok | 2/5 |
| 15 | Outer Wilds | Kat 5 (`C:\Sistem`) | 60 Sn Zorunlu Güncelleme | *Idle Loops*, *Stuck in Time* (metin); parkur yok | 3/5 |

---

## Bölüm 3: 3, 4 ve 5. Kat İçin En İyi Üç Seçim, İlk 60 Saniye ve En Zayıf Yanları

### Neden Bu Üçlü? (Bütüncül Yükseliş Eğrisi)

1. ve 2. katlar oyuncuya **temel platformer gramerini** (Duvar Zıplaması, Çift Zıplama, Atılma, Turbo) ve iki çekirdek sistemin temel hâlini (**pasif `SEN - Kopya`** + **duvardan duvara `FARKLI KAYDET`**) öğretti. 3, 4 ve 5. katlar aynı parkurun sadece daha dikenli kopyası olmamalı; her kat **farklı bir karar eksenini** açmalı:

* **3. Kat (`C:\Resimlerim`) $\rightarrow$ #1 Splatoon ("ELLE ÇİZİM / MÜREKKEP PARKURU"):** **Çevreyi** değiştirir. Hareketin yalnızca ilerlemek değil, AI gürültüsüne karşı kendi el çizimi zemininle yol açmak ve kopyalarını "boyacı ekip" olarak konumlandırmak olur. Lore'un kalbine ("elle çizen sanatçı") doğrudan vurur.
* **4. Kat (`C:\Program Dosyaları`) $\rightarrow$ #6 Neon White ("KIRIK .DLL DESTESİ"):** **Rota kararını** değiştirir. Her turda topladığın tek kullanımlık `.dll` kartlarını kullanmak mı yoksa havada yakıp yeni kısayol açmak mı sorusu, `OZET.md`'deki *"karar olmayan gezdirme sıkar"* sorununu kökünden çözer; kısalan rekor tur süresi tüm kopyaların üretimini fırlatır.
* **5. Kat (`C:\Sistem`) $\rightarrow$ #12 Braid ("CTRL+Z ZAMAN GÖLGESİ — KO-OP KOPYA"):** **Kopya kavramını** doruğa çıkarır. 1. kattan beri arkada para basan pasif `SEN - Kopya`, final katında `Ctrl+Z` ile zamanı sarıp **birlikte parkur ve final boss (`SEN - Kopya (2) SON`) çözdüğün canlı ortağa** evrilir.

---

### Seçim 1 — 3. Kat (`C:\Resimlerim`): Splatoon → *"ELLE ÇİZİM / MÜREKKEP PARKURU"*

#### İlk 60 Saniye (An An Akış)

* **0:00–0:06 (Kapı Açılışı & Görsel Şok):** 2. kat sonundaki kilitli `C:\Resimlerim` kapısı (`%3`'te bekleyen kapı, [w3_lines.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/w3_lines.gd)) açılır. Merdiven şaftından aşağı inince sıcak renkli eski pencereler yerini **soğuk, karıncalı gri bir "diffusion gürültüsü"** kaplı dev bir galeriye bırakır; arka planda Disket'in çalınmış altı bacaklı kedisinin yirmi farklı bozuk kopyası asılıdır.
  * **BULDOK (`l|` LOCK IN — ekran durur, tek cümle):** *"Buradaki her çizgi senden çalındı. Üstünü kapat."*
  * **BULDOK (`s|` salak hâl — oyun akar):** *"Bir de boya dökmüşler. Ya da ben döktüm. Kokusu... piksel?"*
* **0:06–0:15 (İlk Adım & Hissedilen Fark):** Oyuncu `Altı Parmak Galerisi` / `Boş Tuval` parkurunun yeşil `BAŞLA` kapısından geçer. İlk gri bloğa bastığı an ayakları hafifçe yapışır (hız `%80`, zemin karıncalı). Oyuncu `[attack]` (sol tık imleç bıçağı) savurduğunda veya yere sert indiğinde, bıçağın değdiği blok dilimi **parlak el çizimi kurşun kalem/mürekkep dokusuna** dönüşür!
* **0:15–0:24 (İlk "Aha!" Anı — Boyada Kayma):** Oyuncu boyadığı bloğun üstünde koştuğunda Disket'in pelerini geriye savrulur, hız `%135`'e fırlar ve ayak izinden küçük boya damlaları çıkar. İkinci blok boşluklu ve yüksektir: oyuncu boyasız bloktan zıpladığında ucu ucuna yetişemeyip kenara sürter; hemen geri dönüp duvara bıçak atarak duvarı boyar ve **boyalı duvardan ekstra yüksek Duvar Zıplaması** ile üste fırlar!
* **0:24–0:36 (Karşı Baskı — AI Gürültüsü):** Üst dönüş yoluna çıktığında arkasında bıraktığı ilk bloğun kenarlarından gri AI piksellerinin yavaşça geri sızdığını görür (duvar yazısı: *"OTOMATİK DÜZELTME AÇIK"*). Oyuncu havada çift zıplama + `[w3_dash]` yaparken aşağıya geniş bir yay çizerek hem önündeki dönen `cember` engelini atlar hem de 3 platformu birden tek hamlede boyar. Ekranın üst köşesinde canlı sayaç yükselir: **`TUVAL: %42 ELLE ÇİZİM (x1.42)`**.
* **0:36–0:48 (Tur Bitişi & İlk Tezgâh Kararı):** Bitiş kapısından geçer; taban ödül boyalı yüzey yüzdesiyle çarpılıp `PİKSEL` olarak dökülür. Tezgâhın yanında ilk **SEN - Kopya (Boyacı)** düğmesi yanar (Buldok'un patisi üstünde parlar). Oyuncu üstünde durup kopyayı satın alır.
* **0:48–0:60 (Döngünün Kilitlenmesi):** İlk `SEN - Kopya` sırtında komik derecede büyük bir boya rulosuyla fırlayıp oyuncunun koştuğu hattan geçer ve grileşmeye başlayan ilk blokları **yeniden boyar**! Oyuncu ikinci tura başlarken kendi kopyasının tazelediği boyalı zeminde doğrudan tam hızda kayarak daha önce ulaşamadığı üstteki gizli `altin` kısayolunun kenarını görür.
  * **BULDOK (`s|`):** *"Kopyan badana ustası çıktı! Fatura kesmeden koş, boya kurumadan!"*

#### En Zayıf Yanları (Acımasız Değerlendirme)

1. **Tekrar Edince "Çim Biçme" Yorgunluğu Riski:** Oyuncu her turda "%100 boya" kasmak için parkurda geri dönüp her köşeyi fırçalamaya zorlanırsa hız/parkur hissi ölür, yerini sıkıcı temizlik (chore) alır.
   * *Önlem:* Yüzde çarpanı `%70` civarında tavan yapmalı (veya sadece ana rota + 1 opsiyonel boya şeridi sayılmalı); kopya sayısı arttıkça temel rota zaten kopyalarca sürekli boyalı tutulmalı, oyuncu yalnızca yüksek değerli "yeni şeritleri" ve kısayolları boyamaya odaklanmalı.
2. **Görsel Gürültü Çatışması:** Arka planın zaten zengin katmanlı olduğu (`build_world3.py`: `oda_*_arka`, `oda_*_orta`, `CanvasModulate` + `PointLight2D`) bir sahnede boyalı vs. gri platform ayrımı net okunmazsa oyuncu neden yavaşladığını anlamaz.
   * *Önlem:* Boya yalnızca platformun üst/yan **çarpışma şeridinde** (6–8 px yüksek kontrastlı parlak kenar + ses efekti) gösterilmeli, tüm ekran dokusunu boğmamalı.
3. **`w3_track_bot.gd` Test Karmaşıklığı:** Platformun boyalı olup olmamasına göre hız ve duvar-zıplama yüksekliği değiştiğinden, otomatik fizik test botunun parkuru hem "boyasız en kötü durum" hem "boyalı hızlı durum" için geçebilirliği ayrı doğrulaması gerekir.
4. **Kural Etkileşimi Dengesizliği:** `BULAŞMA` gibi yayılan bir kural boyayı tüm haritaya anında bulaştırırsa Kat 3'ün ana gerilimi (AI gürültüsüne karşı boyayı canlı tutma) tek yapıştırmada tamamen sıfırlanabilir. `BULAŞMA` yalnızca komşu 1–2 dilime sıçramalı, sonsuz zincir yapmamalı.

---

### Seçim 2 — 4. Kat (`C:\Program Dosyaları`): Neon White → *"KIRIK .DLL DESTESİ"*

#### İlk 60 Saniye (An An Akış)

* **0:00–0:07 (Kat Girişi & Tema):** `C:\Program Dosyaları`'na inilir. Duvarlar yarım kalmış ilerleme çubukları, devasa "Güncelleme Gerekiyor" panoları ve yanıp sönen eksik dosya uyarılarıyla doludur. Sağ altta iki boş kart yuvası belirir: `[BOŞ .DLL] [BOŞ .DLL]`.
  * **BULDOK (`s|`):** *"Burada hiçbir şey çalışmıyor. Sürekli 'bilmemne.dll eksik' diyor. Yerde bulduklarını topla, ama ağzına sokma."*
  * **BULDOK (`l|` LOCK IN):** *"Kartı sakla ya da havada yak. İkisini birden yapamazsın."*
* **0:07–0:16 (İlk Kart Toplama):** Oyuncu `Güncelleme Bandı` parkuruna girer. İlk düz platformun üstünde parlayan mavi bir dosya simgesi döner: **`zipla.dll`**. Üstünden geçince şak diye 1. yuvaya oturur. Önünde normal çift zıplamayla bile ulaşılamayan yüksek bir üst raf ve altta uzun, yavaş, kırmızı `X` dikenli bir alt tünel vardır. Duvar yazısı: *"SAĞ TIK: .DLL'Yİ SİL (SÜPER ZIPLA)"*.
* **0:16–0:25 (İlk Kart Yakma & Hız Patlaması):** Oyuncu cesaret edip **Sağ Tık**'a basar! `zipla.dll` parçalanır ("*Uygulama beklendiği gibi çalışmayabilir!*"), Disket roket gibi yukarı fırlar ve tüm alt dikenli tüneli tek hamlede pas geçip üst rafa konar — 6 saniye birden kazanmıştır!
* **0:25–0:37 (İkilem Anı — İki Kart Arasında Karar):** Üst rafta iki kart art arda durur: **`kes.dll`** (normal kullanımda önündeki bariyer slop'u tek vuruşta siler; yakınca ileri ışınlanma `blink` verir) ve **`ez.dll`** (yakınca dikey aşağı roket dalışı). Önünde bir güvenlik duvarı (`ates`) + hemen arkasında geniş bir uçurum vardır. Oyuncu ilk denemede heyecanla ikisini de erken yakıp uçurumun kenarında kartsız kalır ve düşer $\rightarrow$ kayıt disketi anında geri koyar (kartlar kayıt noktasından itibaren yenilenir!).
  * **BULDOK (`s|`):** *"Önce yakıp sonra düşündün! Ben de kemikleri öyle gömüyorum."*
* **0:37–0:50 (Doğru Rota & Rekor Süre):** İkinci denemede kayıt noktasından çıkıp güvenlik duvarını normal `[w3_dash]` ile geçer, **`kes.dll`**'yi uçurumun ortasında yakıp direkt üst dönüş bandına ışınlanır, bitiş kapısına `19.4 sn` (Altın süre!) ile girer!
* **0:50–0:60 (Tezgâh & Kopya Ödülü):** Tezgâhta ilk özel yükseltme görünür: **`EK YAMA: BAŞLANGIÇTA +1 zipla.dll KOY`**. Oyuncu bunu satın aldığı an parkurun girişinde yeni bir kart belirir — artık en baştan bambaşka bir üst rota açılmıştır! Üstelik yeni aldığı `SEN - Kopya`, oyuncunun 19.4 saniyelik kart-yakmalı hız rekorunu taklit ederek eski katlara göre devasa bir hızda `PAKET` basmaya başlar.

#### En Zayıf Yanları (Acımasız Değerlendirme)

1. **Girdi ve Bilişsel Yük (Tuş Kalabalığı):** Oyuncunun elinde zaten `A/D`, `Zıpla`, `Atıl [Shift]`, `Kes [Sol Tık]`, `Kopyala [C]`, `Yapıştır [V]` var. Üstüne 2–3 kart yuvası + kart yakma + kart sırası yönetimi eklendiğinde klavye/fare karmaşası casual incremental oyuncusunu boğabilir.
   * *Önlem:* Kart seçme/değiştirme tuşu **olmamalı**. Daima sıradaki aktif kart (FIFO) **tek tuşla (Sağ Tık)** yakılır; en fazla 2 yuva (geliştirmeyle 3) bulunur ve sıradaki kartın simgesi doğrudan Disket'in yanında küçük ikon olarak yüzer.
2. **Bölüm Tasarımı Maliyeti Çok Yüksektir:** *Neon White* ancak haritada birden fazla anlamlı rota ("güvenli yavaş alt yol" vs. "kart yakmalı hızlı üst yol") varsa parlar. Tek koridorlu doğrusal bir parkurda kart yakmak karar değil, sadece "burada sağ tıkla" diye zorunlu bir QTE'ye dönüşür.
3. **Kartsız Kilitlenme (Softlock) Korkusu:** Oyuncu bir kartı yanlış yerde yakarsa parkuru bitiremeyecek duruma düşebilir.
   * *Önlem:* Ana yol (Bronz süre) daima **sıfır kart yakarak**, yalnızca Kat 1–2 hareketleriyle geçilebilir olmalı; `.dll` kartları yalnızca Gümüş/Altın kısayolları ve gizli `altin` yolları için kullanılmalı. Ayrıca kartlar kayıt disketine dönünce anında tazelenmeli.
4. **Kopya Kaydı ile Yükseltme Çakışması:** Oyuncu sonradan parkura yeni `.dll` yükseltmesi aldığında, eski kaydı tekrarlayan `SEN - Kopya` bunu otomatik kullanmaz — oyuncunun kopyaları hızlandırmak için parkuru tekrar koşması gerekir. Bu aslında harika bir "geri dön ve rekor kır" dürtüsüdür, ama oyuncuya açıkça söylenmezse ("YENİ KISAYOL AÇILDI — REKORU KIR, KOPYALARI HIZLANDIR!") oyuncu neden gelirin hemen artmadığını anlamayıp şikâyet edebilir.

---

### Seçim 3 — 5. Kat (`C:\Sistem`): Braid → *"CTRL+Z ZAMAN GÖLGESİ (KO-OP KOPYA)"*

#### İlk 60 Saniye (An An Akış)

* **0:00–0:08 (Son Kat Atmosferi & LOCK IN):** Merdiven şaftı en dibe, `C:\Sistem` çekirdeğine ulaşır. Klasör pencereleri artık rengârenk değil; keskin siyah-lacivert sistem kabuğu, iki yan yana parlayan **ÇİFT KURAL YUVASI** ve derinlikte hafifçe kıpırdayan kendi silüetin (`SEN - Kopya (2) SON`) görünür.
  * **BULDOK (`l|` LOCK IN — ciddi, gergin):** *"En dipteyiz. İçerideki senin kopyan. Tek başına yetişemezsin."*
  * **BULDOK (`l|` LOCK IN):** *"Kendini ikiye böl. [Z] ile zamanı geri al."*
* **0:08–0:18 (İmkânsız Kapı & İlk Geri Sarma):** Oyuncu `C:\Sistem` parkuruna girer. 5 adım sonra önünde kocaman kırmızı bir basınç plakası (`YÖNETİCİ ONAYI`) ve ondan 180 piksel ileride, plaka bırakıldığı an kapanan ağır bir sistem kapısı vardır. Tek başına koşup kapıya yetişmeyi dener — kapı suratına kapanır! Ekranda sakin ama net bir yönlendirme belirir: **`PLAKADA 2 SN DUR → [Z] İLE GERİ SAR`**.
* **0:18–0:30 (Büyüleyici "Aha!" Anı — Kendi Gölgenle Ko-op):** Oyuncu plakaya basıp 2 saniye bekler, sonra **`[Z]`** tuşuna basılı tutar! Ekran kaset gibi geri sarar, ses tersine döner, Disket başlangıç çizgisine geri çekilir — ancak `[Z]`'yi bıraktığı an **yarı saydam mavi bir `SEN - Gölge` yerinden fırlayıp senin az önce yaptığın gibi koşar ve kırmızı plakanın üstünde bekler!** Sistem kapısı açılır; şimdiki sen kendi gölgenin açtığı kapıdan kayarak geçersin!
* **0:30–0:44 (İkinci Sürpriz — `kopya_kafa` Zirvesi):** Kapının arkasında çok yüksek bir çekirdek duvarı ve tepede parlayan altın bir anahtar vardır (çift zıplama + duvar zıplaması bile yetişmiyor). Oyuncu duvarın dibinde zıplayıp havada 1 saniye asılı kalacak bir hareket kaydeder, `[Z]` ile geri sarar ve bu kez kendi gölgesi en tepedeyken **gölgesinin kafasına basıp (`kopya_kafa`)** çift kat yükseğe sıçrayarak çekirdek platformuna konar!
  * **BULDOK (`s|` — gerilimi anlık kıran tek espri):** *"Kendi kafana basıp yükseldin! İK departmanı buna 'kariyer basamağı' diyor."*
* **0:44–0:54 (Çift Kural Yuvası & Tur Bitişi):** Üst yoldan dönüşte iki kuralın aynı anda çalıştığı çekirdek odasının kilidini açar (ör. `YUVARLA` + `TEKRAR` aynı anda: gölgenin kestiği slop'un hayaleti yuvarlanan topa dönüşür!) ve ilk `C:\Sistem` turunu tamamlar.
* **0:54–0:60 (Ko-op Kopya Otomasyonu & Son Boss Vaadi):** Sistem, senin hem kendi rotanı hem de gölgenin rotanı **ikili senkronize kopya** olarak kaydeder; artık iki kopya arka planda birbirine kapı açıp birbirinin kafasından zıplayarak `SYS` üretmektedir! Tezgâhın ilerisindeki son kapı aralanır: içeride `SEN - Kopya (2) SON` aynen senin gibi kendi zaman gölgesini çağırarak seni beklemektedir.

#### En Zayıf Yanları (Acımasız Değerlendirme)

1. **En Yüksek Mühendislik ve Hata Riski (4/5):** Deterministik geri sarma, hareketli platformların (`kay`, `pres`, `cember`), kırılan blokların (`don`) ve şalterlerin zaman tamponuyla kusursuz senkronize olmasını gerektirir. 1 karelik (frame) kayma bile gölgenin şalteri ıskalamasına veya oyuncunun kendi gölgesinin kafasından düşmesine yol açar.
   * *Önlem:* Tüm dünyayı fiziksel olarak geri sarmak yerine **yalnızca "Kayıt / Gölge" modeli** kullanılmalı: `[Z]` bastığında haritadaki dönen nesneler sabit fazlı sinüs/saat fonksiyonu (`sin(t)`) ile `t`'yi geri çeker, oyuncu konumu tamponda geriye sarılır, kaydedilen gölge ise sabit 60 Hz kare dizisini (`PackedVector2Array`) oynatır. Bu sayede `w3_track_bot.gd` ile tamamen deterministik kalır.
2. **Incremental Akışını "Bulmaca Duvarına" Çevirme Tehlikesi:** *Braid* bir bulmaca oyunudur; oyuncu bir kapıyı nasıl çözeceğini 2 dakika boyunca bulamazsa incremental'ın akıcı dopamin temposu bir anda tıkanır (*Astro Prospector* / *IGTAP* "beklenti uyuşmazlığı" şikâyeti).
   * *Önlem:* Kat 5'teki gölge bulmacaları zekâ testi gibi karmaşık (3–4 adımlı) olmamalı; **tek adımlı, okunaklı ve fiziksel olarak havalı** olmalı ("şalterde dur $\rightarrow$ kapıdan geç", "havada gölge bırak $\rightarrow$ kafasından sıçra", "gölge kalkanı tutsun $\rightarrow$ sen arkadan kes"). Ayrıca 2 denemeden sonra Buldok'un net görsel/sözlü ipucu vermesi gerekir.
3. **Süre Baskısı ile Geri Sarma Gerilimi:** Parkurda `Gümüş/Altın` süre madalyası varken `[Z]` ile geri sarmak süreyi sıfırlayacak mı yoksa eklemeye devam mı edecek? Eğer geri sarma saati durdurmazsa oyuncu gölge kurarken süre kaybettiği için cezalandırılmış hisseder; eğer saat de geri sarılırsa oyuncu sonsuz denemeyle bedava Altın madalya alabilir.
   * *Önlem:* Geri sarma sırasında **tur saati de geri sarılmalı**, fakat her geri sarma başına `Kayıt Maliyeti` (ör. sabit `+2 sn` ya da en fazla `1` veya `2` geri sarma hakkı — yükseltmeyle artar) uygulanmalı. Böylece temiz, tek seferde kurulan ko-op rota ödüllendirilir.
4. **Düşük Tekrar Çeşitliliği Riski (Çözüldükten Sonra):** Bir şalter bulmacası bir kez çözüldüğünde sonraki turlarda heyecanı azalabilir.
   * *Önlem:* İlk turda şalterle açılan ana rota öğrenildikten sonra, yeni yükseltmelerle açılan **2. Gölge Yuvası** ve **Çift Kural (`FARKLI KAYDET`)** kombinasyonları (ör. gölgeye ayrı kural atama) sonraki turları "aynı bulmacayı tekrar etme" değil, "kendi 3 kişilik speedrun koreografini kurma" oyununa çevirmelidir.

---

## Genel Uygulama Öncelik Önerisi

Mevcut kod tabanının ([w3_tracks.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/w3_tracks.gd), [w3_rules.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/w3_rules.gd), [build_world3.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy1/build_world3.py)) üretim maliyeti göz önüne alındığında, en güvenli geliştirme sırası:

1. **Önce Kat 3 (*Elle Çizim / Mürekkep Parkuru*)** + dilim-tabanlı boya verisi (3/5 zorluk; mevcut `blok`/`raf` listesini kırmaz, hikâyeyi hemen ayağa kaldırır).
2. **Sonra Kat 4 (*Kırık .DLL Destesi*)** + `w3_tracks.gd`'ye `dll` parçası ve tek-tuş (Sağ Tık) kart yakma (3/5 zorluk; 1–2. katların eski parkurlarına da isteğe bağlı geri dönüp rekor kırma bağı eklenebilir).
3. **En son Kat 5 (*Ctrl+Z Zaman Gölgesi*)** + mevcut `SEN - Kopya` oynatıcısının canlı gölgeye yükseltilmesi, Çift Kural odası ve final Boss `SEN - Kopya (2) SON` (4/5 zorluk; zaman tamponu determinizmi için `tools/w3_track_bot.gd` test kapsamı genişletilerek).
