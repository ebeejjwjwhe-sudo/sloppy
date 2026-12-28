# World 5: ZEMİN KAT — Taktiksel Mikro-Roguelike Araştırması ve Derinleştirme Tasarımı

> **Amaç:** Mevcut `scripts/w5/w5_oda.gd` + `scripts/w5/w5_game.gd` prototipinin **"CAN YOK, ZEMİN VAR"** çekirdeğini ve `HUNGER = 18` anti-stall kuralını bozmadan, onu yüzlerce saat oynanabilen, türü kıran bir taktiksel mikro-roguelike seviyesine çıkaracak araştırma bulgularını ve eksiksiz teknik tasarım spesifikasyonunu ortaya koymak.
> **Kapsam:** Yalnızca tasarım ve araştırma belgesidir; canlı kod dosyalarına dokunulmamıştır.

---

## 1. Tek Ekranlı Taktiksel Mikro-Roguelike Kıyaslama Analizi

İncelenen 10 başyapıt (*Into the Breach*, *868-HACK*, *Cinco Paus*, *Imbroglio*, *Shogun Showdown*, *Hoplite*, *Slice & Dice*, *Crypt of the NecroDancer*, *Shotgun King*, *Isles of Sea and Sky / Fidel Dungeon Rescue / Pawnbarian*) tek bir ortak paydada buluşur: **Haritayı büyütmek derinlik değildir; alanı daraltıp her kareyi bir karara dönüştürmek derinliktir.**

### 1.1 Referans Oyunlar Matrisi

| Oyun | Tahta / Ölçek | Türü Kıran Çekirdek | Yüzlerce Saat Sardıran Motor | En Sık Oyuncu Şikâyeti |
| :--- | :--- | :--- | :--- | :--- |
| **Into the Breach** | 8×8 izometrik | Tam bilgi (telegraph) + hasar yerine **itme/yer değiştirme** + sivil bina koruması | Yatay takım çeşitliliği, dost ateşi (friendly fire), çevre zincirleri (buz, ateş, uçurum) | "Math-puzzler" yorgunluğu; dikey meta ilerleme yok; geç adalarda görsel efekt karmaşası; acımasız yan görevler |
| **868-HACK** | 6×6 sunucu ızgarası | **Siphon (Emme):** Kaynak toplamak düşman doğurur (açgözlülük = tehlike) | Program (prog) kombinasyonları, 0 boş tur, yüksek skor baskısı | Hata payı sıfıra yakın; tek yanlış adım koşuyu bitirir; yeni başlayan için kuru görsellik |
| **Imbroglio** | 4×4 sabit ızgara | **Zemin = Envanter:** Bastığın kare silahındır, kullandıkça o kare seviye atlar | Kendi 4×4 zindan tahtanı inşa etme, puan aldıkça duvarların dönmesi | Aşırı klostrofobik alan; geç oyunda tek bir kötü köşede sıkışma hissi |
| **Cinco Paus** | 5×5 ızgara | 5 rastgele asa, **sıfır metinle kural keşfi** (sembolik dil) | Keşif ve uzamsal etkileşim | Aşırı şifreli kurallar; deneme-yanılma duvarı mainstream oyuncuyu iter |
| **Shogun Showdown** | 1×7 tek satır | Sıra tabanlı **aksiyon sırası (queue)** + yön değiştirme, içinden geçme, yer değiştirme | 2-3 saldırı taşının ritmik kombosu, pürüzsüz telegraph, kısa koşular | Yanlış sıraya dizilen el yüzünden kilitlenme; bazı düşman kombinasyonlarında tek doğru çözüm |
| **Hoplite** | Küçük altıgen arena | Mızrak + kalkan itmesi + sıçrama + enerji yönetimi | Az sayıda duanın (prayer) hareket kurallarını kökten değiştirmesi | Geç katlarda düşman kalabalığı yüzünden "kaçacak kare kalmadı" duvarı |
| **Slice & Dice** | Parti + zar tahtası | 5 kahramanın zar yüzlerini değiştiren eşyalar ve lanet/lütuf dengesi | Devasa sinerji havuzu, her turun tamamen şeffaf çözümü, "geri al" (undo) konforu | Kötü seviye atlama teklifine (side-grade) kilitlenme; tek şanssız zarın koşuyu yakması |
| **Crypt of the NecroDancer** | Izgara + metronom | **Zaman = Kare:** Her hamle ritme bağlı; düşmanlar katı geometrik kurallarla yürür | Analiz felcini kıran tempo; kas hafızasına dönüşen desen ustalığı | Yüksek stres eşiği; ritmi kaçırınca cezalandırıcı tempo |
| **Shotgun King** | 8×8 satranç | Tek başına pompalı tüfekli Şah; her yükseltme **hem sana hem düşmana** kart verir | Asimetrik risk-ödül ("beyaz orduyu nasıl güçlendireceğim?" kararı) | Geç oyunda beyaz taş kalabalığı yüzünden dengesiz zorluk sıçramaları |
| **Pawnbarian / Fidel / Isles of Sea and Sky** | 5×5 / tek çizgi / Sokoban | Kartla satranç hareketi (*Pawnbarian*); kendi izini kesmeme (*Fidel*); sözsüz çevre fiziği (*Isles*) | Saf topolojik bulmaca zevki; 10-15 dakikalık "bir tur daha" döngüsü | *Pawnbarian:* çözülebilir bulmaca hissi ve zihinsel yorgunluk; uzun vadeli çeşitlilik sınırı |

### 1.2 Bu Türü Yüzlerce Saat Sardıran 4 Temel Sütun

1. **Küçük Tahta = Sıfır Boş Tur:** 11×7'lik bir çerçevede 20-35 karelik organik ada (`W5Oda`), yürüyüş koridoru olmayan saf gerilim üretir. Her kare gerçek bir kaynaktır.
2. **Tam Bilgi (Output Randomness > Input Randomness):** Oyuncu "yüzde 85 ıskaladım" diye değil, "şurayı silseydim ikisi birden düşerdi" diye kaybeder. Suç rastgelelikte değil oyuncudadır — bu da "hemen tekrar" refleksini doğurur.
3. **Alan Fiziği (İtme, Çarpıştırma, Uçurum):** 1 hasar vurmak sıkıcıdır; 4 canlı düşmanı 1 kare itip boşluğa düşürmek ya da başka bir düşmana çarpıştırıp ikisinin niyetini birden bozmak unutulmazdır.
4. **Kural Büken Küçük Sinerjiler:** 50 tane "+%5 hasar" pasifi değil; **2-3 mekaniğin birleşip oyunun temel kuralını bükmesi** (örn. "itme + buz + geri dönüşüm karesi") oyuncuyu dâhi gibi hissettirir.

### 1.3 Oyuncu Şikâyetlerinden ZEMİN KAT İçin Çıkarılan 6 Kesin Ders

| Yaygın Şikâyet | ZEMİN KAT'ta Nasıl Önlenir? |
| :--- | :--- |
| **1. "Rahat roguelike yerine stresli matematik sınavı"** | Saf ceza yerine **patlayıcı ödül anları** (Ada Koparma'da tek hamlede 3 düşman düşürüp zemin kazanma) ve net önizleme koy. Sloppy'nin oyuncu raporundaki (`RAPOR.md`) ana kural: *zorluk değil, karar ekle.* |
| **2. "Analiz felci ve görsel karmaşa"** | Aynı odada en fazla **2-3 farklı özel zemin tipi** çıksın. Fareyle SİL veya hareket üzerine gelince **sonuç anında tahtada önizlensin** (hangi ada kopacak, kim düşecek). |
| **3. "Kötü tohum / teklif duvarı"** | Yama seçiminde sadece rastgele 3 pasif değil, eldeki yamayla **kaynaşabilen (sinerji kuran)** yamaların çıkma ağırlığı artırılsın ve kartta doğrudan hangi kaynaşmayı açtığı yazsın. |
| **4. "Şifreli kurallar (*Cinco Paus* tuzağı)"** | Özel zeminlerin hepsi tek bakışta okunur sembol + `RetroUI` rengiyle çizilsin; fare üstüne gelince sağ panelde 1 satır net kuralı yazsın. |
| **5. "Sadece yatay meta = ilerleme hissi yok"** | *Into the Breach* gibi sadece yatay kilit açmak yerine hem **yatay** (farklı başlangıç Disket Modları / Katalog) hem hafif **hedef** (Derinlik Kademeleri + Kaynaşma Defteri) sunulsun. |
| **6. "Düşman kalabalığı + kaçacak yer yok duvarı"** | Ada Koparma ve Özel Zeminler (Yay, Buz, Çivi), kalabalık odaları saf HP duvarından çıkarıp tek hamlede temizlenebilen kombo fırsatlarına çevirsin. |

---

## 2. Mevcut W5 Prototipi (`w5_oda.gd` + `w5_game.gd`) Zayıflık Teşhisi

Mevcut prototipin çekirdeği olağanüstü güçlüdür: **"CAN YOK, ZEMİN VAR; darbe en uzak kareyi siler, SİL sağ tıkla kareyi ve üstündekini yok eder, kalan zemin sonraki odaya geçer."** `HUNGER := 18` anti-stall kuralı da robot testlerindeki sonsuz bekleme açığını başarıyla kapatmıştır.

Ancak kod incelemesinde 6 yapısal zayıflık öne çıkmaktadır:

| # | Mevcut Kodda Durum | Neden Zayıf Kalıyor? |
| :--- | :--- | :--- |
| **1. Tek Tip Zemin** | `cells: Dictionary[Vector2i, bool]` — tüm kareler aynı mor satranç tahtası karesi (`7a6ab8` / `6a5aa6`). | *Imbroglio* ve *Into the Breach*'teki "zemin = taktik araç" katmanı yok. Oyuncu nereye yürüyeceğini sadece "kırmızıdan kaç + kenara yaklaş" diye hesaplıyor; zemin türleri üzerinden pozisyon kurmuyor. |
| **2. Ada Koparma Ödülsüz** | `_eat()` kopuk kareleri uzaklık `99` ile önce yiyor ama oyuncu bir boğazı **SİL** ile kesince kopan ada **havada asılı kalıyor**! | Oyuncunun aklına ilk gelen dahice hamle ("şu köprüyü sileyim, 3 düşmanın durduğu ada kopsun!") çalışmıyor. Kopan ada havada kaldığı için oyuncu hayal kırıklığına uğruyor ve sadece tek tek düşman altını siliyor. |
| **3. Tekil Yamalar (Sinerji/Evrim Yok)** | `PATCHES` 12 bağımsız pasif (`yay`, `sadaka`, `kenar`...). Birbirleriyle birleşmiyor, evrilmiyor. | World 2'deki element kaynaşması ve World 3'teki bağlı tarif sistemi (kullanıcının *"aynen böyle ilham almaya devam"* dediği derinlik) burada yok. Her koşu benzer hissettiriyor. |
| **4. Oda İçi Risk-Ödül Objesi Yok** | Odada sadece oyuncu ve düşmanlar var; toplanacak/etkileşilecek hiçbir obje yok. | *868-HACK*'teki "açgözlü olup tehlikeli köşeye uzanayım mı, yoksa güvenli mi oynayayım?" gerilimi eksik. Oyuncu hep en güvenli kenarda pasif kalıyor. |
| **5. Önizleme (Telegraph) Eksikliği** | Düşman niyeti kırmızı kareyle görünüyor (iyi), ama oyuncunun kendi SİL veya itme hamlesinin sonucu önizlenmiyor. | Özellikle Ada Koparma ve Yay/Buz kareleri eklendiğinde, sonuç önceden gösterilmezse oyuncu yanlışlıkla kendi zeminini yarıya indirip sinirlenir. |
| **6. Oda 6 (BİRLEŞTİRİCİ) Duvarı & İnce Meta** | Robot 120 koşuda %43 bitirdi, ölümlerin **49'u 6. odada**. Kalıcı meta sadece `starter` (1 yama seç) + `wins` (+1 düşman). | BİRLEŞTİRİCİ 9 HP, itilmiyor; altını silmek hem SİL hem zemin harcıyor, tutunup başka kareye çıkıyor. Boss'a karşı taktiksel kaldıraç (çivi kare, ada koparma, düşman çarpıştırma) eksik. |

---

## 3. Özel Zemin Kareleri (Çevre = Taktik Envanter)

Zemin artık sadece "can puanı" değil, aynı zamanda **oyuncunun cephaneliğidir**. Görsel karmaşayı (*Into the Breach* şikâyeti) önlemek için odanın **%65-75'i normal mor kare**, geri kalanı ise **en fazla 2-3 farklı türde** özel kare olur.

### 3.1 Veri Yapısı Dönüşümü (`W5Oda`)
```gdscript
# Eskisi: var cells: Dictionary[Vector2i, bool] = {}
# Yenisi: her kare kendi türünü taşır (&"duz", &"yay", &"catlak", &"cop", &"buz", &"civi", &"pil")
var cells: Dictionary[Vector2i, StringName] = {}
```

### 3.2 Altı Özel Zemin Karesi

| Tür Kodu | Adı | Görsel & Renk (`RetroUI`) | Kural (Oyuncu + Düşman İçin Tutarlı) | Taktik Kullanım & Sinerji |
| :--- | :--- | :--- | :--- | :--- |
| **`yay`** | **YAYLI KARE** | Yeşil yay bobini (`ACCENT_GREEN`) | Üstüne **itilen** veya zıplayan birim, itildiği yönde anında **+2 kare daha** fırlar. Oyuncu üstünde durup vurursa +1 itme bonusu alır. | Düşmanı odanın ortasından tek yumrukla uçuruma fırlatır; `domino` ile bilardo zinciri kurar. |
| **`catlak`** | **ÇATLAK KARE** | Kırık çizgili koyu lila (`CHIP` + siyah çatlak) | Üstünden **ayrılan** birim (oyuncu veya düşman) kareyi kırar; üstüne **itilen** düşman kareyle birlikte anında boşluğa düşer. | Tek kullanımlık tuzak. Düşmanı kenara değil, çatlağa itmek bile anında öldürür. Köprü olarak kullanırken dikkat! |
| **`cop`** | **GERİ DÖNÜŞÜM** | Kehribar ok simgesi (`ACCENT_AMBER`) | Bu kare **SİL** ile silinirse (veya üstünde düşman ölürse) yok olmaz; odanın kenarından **+2 yeni normal kare** doğurur. | "Canımı harcadım" acısını tersine çevirir: SİL hakkını zemin üretmek için kullanırsın. |
| **`buz`** | **BUZ KARESİ** | Parlak buz mavisi (açık camgöbeği) | İtilen birim buz hattı bitene kadar (veya başka birime çarpıp durana kadar) **kayar**. Buz üstünde duran düşman çarpınca +1 hasar yer. | Uzun buz koridorları tek itmeyle tüm sırayı boşluğa süpürür; Boss'a düşman çarpıştırmak için idealdir. |
| **`civi`** | **ÇİVİLİ KARE** | Köşelerinde 4 metal perçin (`STEEL` / gri-mor) | **BOŞLUK bunu darbe (`_eat`) veya açlık (`HUNGER`) ile yiyemez.** Boss'un satır silmesi bu kareyi **durdurur** (silinmez). Yalnız oyuncu **SİL** ile kırabilir. | Güvenli ada çapası! Boss odalarında (özellikle BİRLEŞTİRİCİ) ayakta kalma ve köprü koruma noktası. |
| **`pil`** | **PİL KARESİ** | Parlayan sarı şimşek (`STICKER` + şimşek) | Oyuncu üstüne basıp turu bitirirse (veya üstünde düşman düşerse) kare normale döner ve **+1 SİL hakkı** verir. | *868-HACK* tarzı pozisyon ödülü: tehlikeli bölgedeki pile uzanıp SİL şarjı doldurursun. |

### 3.3 Özel Karelerin Odadan Odaya Taşınması
- Mevcut oyunda `floor_left()` kadar yeni kare doğuyordu.
- Yeni kural: Oda biterken hayatta kalan **özel karelerin tür envanteri** (örn. `2 yay, 1 civi, 2 buz`) sayılır ve yeni oda oluşturulurken **en fazla %35 oranında** bu türler yeni odaya dağıtılır; üstüne odanın derinliğine göre 1-2 yeni özel kare eklenir.
- **Sonuç:** Oyuncu sadece "kaç karem kaldı?" diye değil, **"Çivili ve Yaylı karelerimi kaybetmeyeyim"** diye de savaşır!

---

## 4. Ada Koparma — *Tectonic Cleave* Mekaniği (Türü Kıran İmza Hamle)

Bu mekanik, ZEMİN KAT'ı başka hiçbir roguelike'ta olmayan bir deneyime dönüştürür: **Tahtayı dar bir boğazdan tek bir SİL ile kes, kopan koca adayı üstündeki tüm düşmanlarla birlikte BOŞLUK'a yolla!**

### 4.1 Neden Gerekli?
- Mevcut `_open()` zaten damla damla büyüyen, girintili çıkıntılı organik adalar üretiyor. Doğal olarak 1-2 kare genişliğinde dar boğazlar (köprüler) oluşuyor.
- Oyuncu bir boğazı SİL ile kestiğinde, kendisinden kopan parçanın havada kalması yerine **yerçekimine yenilip çökmesi** hem fiziksel olarak sezgiseldir hem de muazzam bir taktik tatmin verir.

### 4.2 Tam Teknik Kural Seti

Herhangi bir kare silindiğinde (`_drop(at)` — SİL, Çatlak kırılması, Solucan yemesi veya Boss satır silmesi):
1. Oyuncunun (`me`) bulunduğu kareden BFS çalışır: `reachable := _distances(me)`.
2. `cells` içinde olup `reachable`'da olmayan tüm kareler `orphans` listesine alınır.
   - **İstisna:** Kopan parçada bir **`civi` (Çivili Kare)** varsa o parça **çökmez**, çivili çapa onu havada tutar! (Oyuncu o parçayı düşürmek isterse önce çiviyi kırmalı — ya da kendini çivili parçada güvende tutmalıdır.)
3. `orphans` boş değilse **ADA KOPAR (`&"cleave"` olayı)**:
   - `orphans` içindeki tüm kareler aynı anda `cells`'ten silinir ve düşüş animasyonuna (`_drops`) girer.
   - `orphans` üstündeki tüm düşmanlar anında `_fall()` yer:
     - Normal düşmanlar boşluğa düşüp ölür (`falls += 1`).
     - **Boss** kopan adadaysa tutunur, oyuncunun adasına atlar ve normal -3 yerine **-4 can kaybeder** (Ada Koparma'yı Boss'lara karşı ana silah yapar!).
4. **Ödül & Açgözlülük Dengesi (Kendi Canını Kesme Cezasını Ödüle Çevirme):**

| Kopan Adada Düşen Düşman Sayısı | Zemin İadesi (Odanın Kenarından) | Ekstra Ödül | BOŞLUK Tepkisi & Juice |
| :--- | :--- | :--- | :--- |
| **0 düşman** (boş ada koptu) | 0 kare (yanlışlıkla kestin!) | Yok | *"Boş parça. Yine de lokma lokmadır."* |
| **1 düşman** (KOPARMA!) | **+2 kare** (`sadaka` varsa +3) | Yok | Hafif sarsıntı + `"KOPARMA! +2"` |
| **2 düşman** (TEKTÖNİK!) | **+4 kare** (`sadaka` varsa +6) | **+1 SİL hakkı** | 70ms hitstop, güçlü sarsıntı, `"TEKTÖNİK!"` |
| **3+ düşman** (KITA GİTTİ!) | **Kopan karelerin TAMAMI iade** (en az +6) | **+1 SİL hakkı + 1 Rastgele Özel Kare** | 110ms hitstop, BOŞLUK **LOCK IN** repliği: *"İşte bu. Masayı devirdin."* |

### 4.3 Sıfır Tahmin Önizlemesi (`cleave_preview`)
Oyuncu fareyi SİL menzilindeki bir karenin üstüne getirdiğinde (sağ tık basmadan önce veya `_erase` modundayken):
- `W5Oda.preview_wipe(at: Vector2i) -> Dictionary` çağrılır (durumu değiştirmeden kopya/simülasyon BFS yapar).
- Dönen veri: `{"drop": [at, ...], "cleave": [orphan_cells...], "foes": [falling_foes...], "refund": int}`.
- `W5Game` kopacak tüm kareleri **titreyen kehribar çerçeveyle**, düşecek düşmanları **aşağı ok simgesiyle** işaretler ve imleç yanında küçük bir etiket yazar:
  - Örn: `KOPAR: -5 kare / 2 DÜŞMAN (+4 iade, +1 SİL)`
- Böylece oyuncu asla yanlışlıkla kendi altındaki büyük adayı kesmez (W2'deki *"parça koymadan önce sonucu göster"* kuralının birebir karşılığı).

### 4.4 `HUNGER = 18` Anti-Stall Kuralı ile Tam Uyum
- **Mevcut neden:** `HUNGER = 18` özellikle *"kopan adada sonsuza dek beklemeyi"* önlemek için konmuştu.
- **Yeni durum:** Ada Koparma sayesinde kopuk adalar (çivili çapa yoksa) zaten **anında** çöker. Çivili adada veya aynı adada düşmandan sonsuza dek kaçma (kiting) ihtimaline karşı **`HUNGER = 18` AYNEN KORUNUR**.
- Açlık tetiklendiğinde (`here >= 18`), BOŞLUK her 2 turda bir en uzak normal kareyi yer; Çivili kare dışındaki tüm kareler bitince çivili kareler de açlıktan paslanıp yenebilir hale gelir (`if only_nails_left: eat_any`). Böylece hiçbir koşulda 3000 tur kilitlenmesi yaşanmaz.

---

## 5. W2/W3 Tarzı Bağlı Yama Sinerji ve Kaynaşma Zinciri

Mevcut 12 yama korunur, ancak artık her yamanın bir **Ekolü** vardır ve uyumlu 2 temel yama birleştiğinde **Üst Yama (Kaynaşma)**, iki güçlü kombinasyon tamamlandığında ise **Son Yama** açılır.

### 5.1 Dört Yama Ekolü (Mevcut 12 Temel Yama)

| Ekol | Temel Yamalar (3'er adet) | Oyun Tarzı Kimliği |
| :--- | :--- | :--- |
| **FİZİK (İtme)** | `yay` (Yaylı Eldiven), `domino` (Domino), `kenar` (Uçurum Cesareti) | Düşmanları birbirine ve uçuruma fırlatarak zincirleme temizlik |
| **YIKIM (Silgi)** | `kol` (Uzun İmleç), `genis` (Kalın Silgi), `sarj` (Yedek Silgi) | Uzaktan boğaz kesme, seri SİL ve Ada Koparma odaklı |
| **MİMARİ (Zemin)** | `sadaka` (Geri Dönüşüm), `bant` (Koli Bandı), `dolgu` (Dolgu Macunu*) | Zemin büyütme, özel kare üretme, hayatta kalma ve çapa kurma |
| **AKROBASİ (Hareket)** | `atla` (Boşluk Basamağı), `uclu` (Üçüncü Tokat), `kopya` (Gölge Kopya) | Boşluk üstünden atlama, yüksek tekil vuruş ve son anda kurtuluş |

> *Not:* `dolgu` (Dolgu Macunu) şu an tek seferlik "+7 kare" veriyor ve `patches` listesine eklenmiyor. Yeni sistemde `dolgu` da `patches` listesine eklenir (+6 kare hemen + **her oda başında +1 Çivili Kare**), böylece Kaynaşma zincirine katılabilir!

### 5.2 Sekiz Kaynaşma (Üst Yama) Tarifi

Oyuncuda tarifin iki temel yaması da varsa, bir sonraki yama seçim ekranında (3 karttan 1'i olarak %65 ağırlıkla, veya ikincisi alınır alınmaz) **KAYNAŞMA KARTI** teklif edilir. Kaynaşma alındığında iki temel yamanın etkisini korur **ve** üstüne kural büken yeni bir mekanik ekler:

| # | Kaynaşma Adı | Tarif (2 Temel Yama) | Kural Büken Yeni Etki |
| :--- | :--- | :--- | :--- |
| **1** | **BİLARDOCU** | `yay` + `domino` | İtilen düşman başka düşmana çarparsa ikisi de **+2 hasar** yer ve çarpılan düşman da **2 kare** itilir (Boss dahil çarpışma hasarı işler!). |
| **2** | **FAY HATTI** | `kol` + `genis` | SİL artık tek yönde **3 karelik düz çizgi (yarık)** kesebilir (fare yönüne göre). Ada Koparma'nın baş tacı! |
| **3** | **DEVİRDAİM** | `sadaka` + `sarj` | Ada Koparma veya düşme ile geri kazanılan her **4. kare**, anında **+1 SİL hakkı** ve 1 **Geri Dönüşüm Karesi** üretir. |
| **4** | **UÇURUM DANSI** | `atla` + `kenar` | Boşluk üstünden atladıktan sonraki ilk vuruşun **+2 hasar** ve **2 kare itme** yapar; boşluk üstünden düşmanın arkasına geçebilirsin. |
| **5** | **YEDEK PARTİSYON** | `bant` + `kopya` | Gölge Kopya her 6 odada bir yenilenir; tetiklendiğinde gelen 10 karenin 3'ü **Çivili Kare** olur. |
| **6** | **VAKUM SİLGİ** | `kol` + `sadaka` | SİL ile sildiğin karenin 4 komşusundaki düşmanlar **boşalan kareye doğru 1 kare çekilir** (çekilen düşman boşluğa düşer!). |
| **7** | **DEPREM TOKADI** | `uclu` + `domino` | Her 3. vuruşun 3×3 alandaki tüm düşmanları senden uzağa **1 kare iter** ve altındaki kareleri **Çatlak Kare** yapar. |
| **8** | **ZIRHLI MACUN** | `bant` + `dolgu` | Darbe yediğinde en uzak kare silinmek yerine önce **Çatlak Kare**'ye dönüşür (ilk darbede zemin kaybetmezsin, ikinci darbede düşer). |

### 5.3 Üç Son Yama (Efsanevi Final Sinerjileri)

Bir koşuda **en az 2 Kaynaşma** açan (veya belirli 3'lü çekirdeği toplayan) oyuncuya 8-11. odalar arasında tek seferlik **SON YAMA** çıkar:

| # | Son Yama Adı | Gereken Çekirdek | Koşuyu Kıran Efsanevi Etki |
| :--- | :--- | :--- | :--- |
| **1** | **KITA KAYMASI** | `FAY HATTI` + herhangi 1 Fizik/Yıkım kaynaşması | Ada Koparma yaptığında düşmanlar düşer ama **kopan adadaki özel kareler senin adana yapışır** (hiç özel kare kaybetmezsin). |
| **2** | **BOŞLUK ORTAĞI** | `DEVİRDAİM` veya `VAKUM SİLGİ` + 10+ boşluğa düşürme | BOŞLUK açlıktan (`HUNGER`) kare yerken **önce düşmanların altındaki kareleri yer**. Ayrıca her oda başında 1 düşmanın altı rastgele çatlar. |
| **3** | **SIFIRINCI KAT** | `UÇURUM DANSI` veya `YEDEK PARTİSYON` + `atla` | Artık **boşluğun üstünde 1 tur havada durabilirsin** (ikinci turda kareye basmalısın). Boşluktan düşman itip geri atlamak mümkün olur! |

### 5.4 Katalog ve Seçim Ekranı Tasarımı
- Yama seçim ekranında (`_draw_offer`), elindeki yamayla kaynaşacak bir temel yama geldiyse kartın altında parlak kehribar şerit görünür:
  - Örn: `KAYNAŞIR: YAYLI ELDİVEN -> BİLARDOCU`
- Kalıcı kayıtta (`user://sloppy_world5.json`) `found_fusions: Array[String]` tutulur. Giriş ekranında küçük bir **KATALOG** düğmesiyle 12 Temel + 8 Kaynaşma + 3 Son Yama defteri (keşfedilmeyenler `???` silüet) görülür.

---

## 6. Oda İçi Risk-Ödül Olayları ve Objeleri (*868-HACK* Ruhu)

Mevcut odalarda oyuncu sadece "düşman temizle -> çık" yapıyor. Oda 1'den itibaren her normal odada **1-2 adet etkileşimli obje (`props: Dictionary[Vector2i, Dictionary]`)** doğar. Hepsi oyuncuya **"güvenli mi oynayayım, yoksa açgözlü olup buna uzanayım mı?"** ikilemi sunar.

| Obje Kodu | Adı | Nerede Doğar? | Ödül (Alınca / Tetikleyince) | Risk / Bedel |
| :--- | :--- | :--- | :--- | :--- |
| **`kup`** | **VERİ KÜPÜ** | Oyuncudan uzak bir kenar karesinde | Üstüne yürüyünce **+3 normal kare** ve **+1 SİL hakkı** verir. | Aldığın anda odanın karşı ucunda 1 adet **`tik` (Tıklayıcı)** doğar (*868-HACK* Siphon kuralı). |
| **`adak`** | **BOŞLUK ADAĞI** | Odanın merkezine yakın siyah sunak | Üstünde **Bekle `[Boşluk]`** yaparsan: mevcut yamalarından biriyle uyumlu **anında ekstra 1 yama/kaynaşma teklifi** açılır. | Anında **4 kare** BOŞLUK'a feda edilir (zemin 8'in altındaysa çalışmaz). |
| **`sandik`** | **ASILI KASA** | Tek karelik dar bir çıkıntının ucunda | Yürüyüp üstüne çıkarsan **2 adet rastgele Özel Zemin Karesi** odana eklenir + **+1 SİL**. | Çıkıntıyı koparırsan ya da darbe yersen en uzak kare olduğu için **ilk bu kasa düşüp yok olur!** Acele etmen gerekir. |
| **`yanki`** | **ÇEKİM DÜĞÜMÜ** | Oda ortasında mor girdap | İçine bir düşmanı itersen düşman **anında yutulur** (Boss -3 HP) ve oda sonu yama ekranında **3 yerine 4 kart** sunulur. | Her 3 turda bir, etrafındaki 4 komşu kareden 1'ini **Çatlak Kare**'ye çevirir (oyalamaya gelmez). |

> **Temizlik Kuralı:** Oda bittiğinde alınmamış objeler bir sonraki odaya taşınmaz. Bu da oyuncuyu *"son düşmanı öldürmeden önce şu Veri Küpünü kapayım"* diye tatlı bir hesap yapmaya iter.

---

## 7. Boss Dengelemesi (6. Oda Duvarı), Kalıcı Meta-Açılım ve Uygulama Planı

### 7.1 Oda 6 (BİRLEŞTİRİCİ) Duvarının Çözümü
`docs/notlar/world45.md` verisine göre robotun ölümlerinin **49'u 6. odada (BİRLEŞTİRİCİ)** gerçekleşiyor. Bunun 3 net sebebi ve yeni mekaniklerle doğal çözümü:

| 6. Oda Sorunu | Yeni Mekaniklerle Çözümü |
| :--- | :--- |
| 1. Boss itilmiyor, 9 HP'yi 1'er vurarak eritmek çok uzun sürüyor -> zemin eriyor. | **Ada Koparma** ile Boss'un bastığı adayı kesmek Boss'a **-4 HP** vurur. Ayrıca normal düşmanı Boss'a çarpıştırmak (`yay`/`buz`/`domino`) Boss'a **+2 çarpışma hasarı** verir! |
| 2. Boss tüm satırı 3 tur silince oyuncunun kaçacak koridoru kopuyor. | **Çivili Kare (`civi`)** Boss'un satır silmesini durdurur (silinmez). Oyuncu Çivili kareleri stratejik sığınak olarak kullanır. |
| 3. Oda 12 (FORMAT) yardımcı çağırıyor ama oyuncu zemini yenileyemiyor. | FORMAT'ın çağırdığı yardımcıları **Ada Koparma** veya **Çekim Düğümü** ile düşürmek hem zemin hem SİL şarjı kazandırır; Boss dövüşü pasif hayatta kalmadan aktif kombo şovuna döner. |

### 7.2 Kalıcı Meta-Açılım: Disket Modları (Yatay) + Derinlik Kademeleri

Giriş ekranında (`_draw_start`) tek yama seçmek yerine, *Into the Breach* takımları gibi oyun tarzını kökten değiştiren **4 Disket Modu** (başarılarla açılır) sunulur:

| Disket Modu | Açılış Şartı | Başlangıç Kiti | Oyun Tarzı |
| :--- | :--- | :--- | :--- |
| **1. BOŞ DİSKET** | Başlangıçtan açık | 28 kare, 1 SİL, 1 seçilen başlangıç yaması | Dengeli klasik ZEMİN KAT deneyimi |
| **2. FAY HATTI** | İlk kez 1 Ada Koparma ile 2+ düşman düşür | 22 kare (az can!), **3 SİL**, `kol` (Uzun İmleç), odalarda +2 Çatlak Kare | Cerrahi ada kesici; yüksek risk, yüksek ödül |
| **3. BUZ PATENCİ** | 15 düşmanı boşluğa iterek düşür | 26 kare, 1 SİL, `yay` (Yaylı Eldiven), odalarda +3 Buz & +2 Yay Karesi | Saf fizik ve bilardo zinciri ustası |
| **4. MİMAR** | İlk bitiriş (`wins >= 1`) | **34 kare**, 1 SİL, `dolgu`, odalarda +3 Çivili Kare; **ama yumruk itmesi 0** | Düşmanları itemezsin; tamamen zemin, SİL ve Çatlak/Çivi mimarisiyle oynarsın! |

**Derinlik Kademeleri (`wins` arttıkça sadece +1 düşman yerine):**
- **Kademe 1:** +1 düşman (mevcut).
- **Kademe 2:** Odalarda +1 Çatlak Kare, `HUNGER` 18 -> 16 (BOŞLUK daha çabuk acıkır).
- **Kademe 3:** +2 düşman, ilk Veri Küpü 2 düşman doğurur ama +5 kare verir.
- **Kademe 4 (SIFIRINCI DERİNLİK):** İki Boss da +3 HP ve her saldırıda 1 normal kareyi Çatlak yapar.

### 7.3 `W5Oda` / `W5Game` Uygulama Yol Haritası (Kodlama Fazları)

Tüm yeni kurallar mevcut mimariyi korur: **kural `scripts/w5/w5_oda.gd` (çizimsiz, `tools/w45_check.tscn` ile bot testli), çizim ve juice `scripts/w5/w5_game.gd` içinde kalır.**

| Faz | Kapsam | Etkilenen Dosyalar (İleride) | Doğrulama Kriteri |
| :--- | :--- | :--- | :--- |
| **Faz 1: Ada Koparma + Önizleme** | `_drop()` sonrası BFS `orphans` tespiti, `&"cleave"` olayı, iade/SİL ödülü, `preview_wipe()` ve kehribar önizleme çizimi | `w5_oda.gd`, `w5_game.gd` | `w45_check test` geçer; kopan adada 0 kilitlenme; `HUNGER = 18` hâlâ çalışır |
| **Faz 2: 6 Özel Zemin Karesi** | `cells` -> `Dictionary[Vector2i, StringName]`, Yay/Çatlak/Çöp/Buz/Çivi/Pil kuralları, oda arası tür taşıma, sağ panelde kare açıklaması | `w5_oda.gd`, `w5_game.gd` | Her özel kare için birim testi; oda 6 ölüm oranı %40+ düşer |
| **Faz 3: Kaynaşma & Son Yamalar** | `FUSIONS` (8) + `FINALS` (3) tabloları, `_offer()` sinerji ağırlığı, kartta `KAYNAŞIR:` etiketi, kalıcı Katalog | `w5_oda.gd`, `w5_game.gd` | 120 robot koşusunda kazanma oranı %45-58 bandında (ne imkânsız ne bedava) |
| **Faz 4: Oda Objeleri + 4 Disket Modu** | `props` (Küp, Adak, Kasa, Düğüm), 4 başlangıç modu, Derinlik Kademeleri, BOŞLUK yeni replikleri + F2 deneme kısayolları | `w5_oda.gd`, `w5_game.gd`, `w45_check.gd` | 40 robot koşusu + pencereli `resim` ekran görüntüsü kontrolü |

---

## 8. Özet: Bu Tasarım Neden Sloppy'ye Yakışır?

1. **Tek Cümlede Türü Kırar:** *"Canın zeminindir; düşmanları boşluğa it, dar boğazları SİL ile kesip koca adaları üstündekilerle birlikte BOŞLUK'a yolla."*
2. **W2 ve W3'ün En Sevilen Özelliğini Taşır:** Rastgele pasif yığmak yerine **2 yama -> Kaynaşma -> Son Yama** zinciriyle oyuncuya her koşuda yeni bir makine/kombo kurdurur.
3. **BOŞLUK Anlatıcısını Parlatır:** Kibar ama aç karanlık artık sadece "canın azaldı" demez; koca bir adayı ona ikram ettiğinde hayran kalır, boş parça kopardığında alay eder, BOŞLUK ADAĞI'nda pazarlık yapar.
4. **Sıfır Şişkinlik:** 11×7 tahta, 4 yön + Sağ Tık (SİL) + Boşluk (Bekle) kontrolleri değişmez; derinlik yeni düğmelerden değil, **karelerin, kopan adaların ve yamaların birbirine bağlanmasından** doğar.
