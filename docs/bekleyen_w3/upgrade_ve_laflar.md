# World 3 (Kat 3–5) Tasarım Raporu: `C:\Resimlerim` → `C:\Program Dosyaları` → `C:\Sistem`

Bu rapor [lore.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/lore.md), [world3_tasarim.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/world3_tasarim.md), [w3_tracks.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/w3_tracks.gd), [w3_rules.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/w3_rules.gd), [w3_lines.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/w3_lines.gd), [build_world3.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/build_world3.py) ve [RAPOR.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/RAPOR.md) verileri üzerine kurulmuştur.

---

## 0. Yeni Katların İskeleti (Kat 3–5 Odaları ve 4 Yeni Kural)

Geliştirmelerin, karışımların ve 90 saniye denetiminin havada kalmaması için boş olan Kat 3–5 odaları [build_world3.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/build_world3.py) `ROOMS` şemasına doğrudan bağlanır:

```text
# id|ad|yol|para|kare sayfasi|para rengi|kural|x,y,g,y|kapi|basamak|ucret|buyume|deger|can|karartma|isik|muzik|yavru ucreti|buyume|hiz
galeri|Altı Parmak Galerisi|C:\Resimlerim\Altı Parmak|PİKSEL|piksel|ff7eb6|miknatis|-532,1260,500,236|450|9|24|1.24|1|95|7c6896|ffd8ec|run_0|130|2.0|.22
tuval|Boş Tuval|C:\Resimlerim\adsiz_katman.png|BOYA|boya|66f2d5|yercekimsiz|52,1470,500,250|360|9|30|1.24|1|190|6e849c|e6fff9|run_1|150|2.0|.20
bant|Güncelleme Bandı|C:\Program Dosyaları\Güncelleme|YAMA|yama|ffa94d|ray|-552,1710,520,234|480|10|36|1.25|1|380|5c6c90|ffe2b8|run_2|175|2.0|.20
cakisma|Çakışma Arenası|C:\Program Dosyaları\Çakışmalar|HATA|hata|ff5c5c|kavga|52,1930,520,248|640|10|44|1.25|1|740|6a4868|ffc8c8|run_1|200|2.0|.18
sistem|Sistem32 Salonu|C:\Sistem\System32|İMZA|imza|d9c2ff|cift|-572,2180,540,260|850|10|55|1.26|1|1400|464072|e6dcff|run_2|240|2.0|.16
```

- **Kat 3 (`C:\Resimlerim`):** `galeri` (*Altı Parmak Galerisi*, para: **PİKSEL**, kural: `miknatis` — kaçıp bulanıklaşan AI portrelerini çerçeveden söküp bıçağa çeker) ve `tuval` (*Boş Tuval*, para: **BOYA**, kural: `yercekimsiz` — PNG dama tahtası üstünde süzülen eskizleri bilardo gibi duvardan duvara savurur).
- **Kat 4 (`C:\Program Dosyaları`):** `bant` (*Güncelleme Bandı*, para: **YAMA**, kural: `ray` — sürüm paketlerini tek hatta bıçağa akıtır, sırayı bozmadan kesince sürüm zinciri büyür) ve `cakisma` (*Çakışma Arenası*, para: **HATA**, kural: `kavga` — çarpışan rakip `.dll` ve antivirüs avları kapışır, kazanan ikisinin ganimetini yutar).
- **Kat 5 (`C:\Sistem`):** `sistem` (*Sistem32 Salonu*, para: **İMZA**, kendi kuralı yok — duvarda **iki boş yuva** bulunur, 8 kuraldan ikisi aynı anda yapıştırılır; çarpanlar toplanır, fiziksel etkiler çarpışır). En dipte final boss: **`SEN - Kopya (2) SON`** (Disket'in çalınan çizimlerinden üretilmiş sahte kopya; arenasında RAM yemeyen iki yuva vardır, ancak yapıştırdığın kuralları Boss da taklit etmeye kalkar).

---

## 1. 51 Yeni Geliştirme (15 Yürünen Basmalı Tezgâh + 36 Ağaç Kartı)

- **Toplam:** **51 yeni geliştirme** (155 yeni seviye). Mevcut 27 `CARDS` ve 12 `BOARDS` kaydından **hiçbiri tekrar edilmemiştir**.
- **Oynanış / Sayı Oranı:** **41 / 51 (%80,4)** doğrudan oynanışı değiştiren mekanik geliştirme (hedef en az %66,7); kalan **10 / 51 (%19,6)** ise [RAPOR.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/RAPOR.md) önerilerine uygun **köprü kartları** ve **son seviye eşik ödüllü** oda ölçekleyicileridir.
- **Ağaç ve Şema Uyumluluğu:** 36 yeni kartın tamamı [build_world3.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/build_world3.py) içindeki 4 ana dala (`bileme`, `ram`, `mama`, `yagli`) bağlanır ve `layout()` fonksiyonuyla eski 27 + yeni 36 = 63 kart olarak hatasız yerleşir.

### 1A. Yürünen Basmalı Tezgâhlar (`BOARDS` — 15 Yeni Tezgâh)

Doğrudan [build_world3.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/build_world3.py) `BOARDS` bloğuna eklenebilir ham veri:

```text
# oda|ad|aciklama|ucret|buyume|en cok|deger
galeri|ÇERÇEVE TUZAĞI|Duvara altın çerçeveler asar; içine çekilen avlar donup sergilenir ve iki kat PİKSEL bırakır.|22|2.25|3|1
galeri|YEDİNCİ PARMAK|Portrelerin ekstra parmak çıkarmasını sağlar; her fazla parmak ayrı kesilebilir zayıf nokta olarak PİKSEL fışkırtır.|38|2.05|4|1
galeri|FLAŞLI ÇEKİM|Galerideki PİKSEL değerini artırır; son seviyede her beşinci kesimde flaş patlatıp bulanık avları netleştirir.|26|1.42|10|.35
tuval|BOYA KOVASI|Odaya havada süzülen kovalar koyar; kesilip patlayan kova değdiği avları ağırlaştırıp çift BOYA döker.|26|2.25|3|1
tuval|LASTİK ÇERÇEVE|Duvarları esnetir; savrulan avlar her sekmede hızlanıp +%30 ekstra hasar yer ve yere BOYA damlatır.|36|1.85|5|.30
tuval|CMYK PALETİ|Boş Tuval'deki BOYA gelirini artırır; son seviyede boyanan kareler üst odalara on saniyelik prim yollar.|30|1.42|10|.35
bant|15 DK ERTELE|Bandın ucuna tampon koyar; kaçırdığın avlar hızı düşürmek yerine geri sekip ikinci kesim şansı verir.|30|2.25|3|1
bant|BETA KANALI|Banda dengesiz üç kat değerli Beta paketleri sokar; kesersen zincir iki atlar, kaçırırsan bant ters döner.|44|2.00|4|1
bant|FİBER YAMA|Bant akışını ve YAMA değerini artırır; son seviyede on beşli zincirde Major Sürüm patlaması tetikler.|34|1.42|10|.32
cakisma|SİSTEM KAFESİ|Ortaya elektrikli halka kurar; halkanın içinde kavga eden avların kazananı iki kat şişer ve HATA kıvılcımı saçar.|34|2.20|3|1
cakisma|MAVİ EKRAN DÜDÜĞÜ|Kavga eden iki avın arasına dalış yaparsan ikisini de diskalifiye edip tek hamlede toplu HATA alırsın.|48|1.95|4|1
cakisma|HATA GÜNLÜĞÜ|Arenadaki HATA gelirini artırır; son seviyede her kavga ölümü sonraki merdiven basamağını kalıcı %1 ucuzlatır.|36|1.40|10|.35
sistem|KURAL KÖPRÜSÜ|İki kural yuvası arasına kıvılcım hattı çeker; hattan geçen avlar iki kuralı aynı anda fiziksel tetikler.|40|2.20|3|1
sistem|GÜVENLİ MOD ŞALTERİ|Duvara basmalı şalter ekler; açıkken zırhlar düşer, kapalıyken zırh sertleşir ama her kesim 2,5 kat İMZA öder.|58|2.35|2|1
sistem|KÖK SERTİFİKA|Sistem32 İMZA gelirini artırır; son seviyede üstteki sekiz odanın bütün yavruları %25 hızlanır.|42|1.41|10|.35
```

Tezgâhların kimlik, mekanik etki, önkoşul ve eski kart sinerji haritası:

| Kimlik | Kısa Komik Ad | Tür | Tek Cümlelik Açıklama | Etki (`effect`) | Svy | Para | Başlangıç / Artış | Önkoşul | Eski Kartla İlginç Birleşim |
|---|---|---|---:|---|---:|---|---|---|---|
| `galeri_cerceve` | ÇERÇEVE TUZAĞI | Oynanış | Duvara altın çerçeveler asar; içine çekilen avlar donup sergilenir ve iki kat PİKSEL bırakır. | `cerceve_tuzak` (seviye başına +1 çerçeve bölgesi) | 3 | `piksel` | `22` / `x2.25` | `galeri` açık | `uzun` (Uzun İmleç) çerçeve içinde donan bütün portreleri tek geniş savuruşta biçer. |
| `galeri_altiparmak` | YEDİNCİ PARMAK | Oynanış | Portrelerin ekstra parmak çıkarmasını sağlar; her fazla parmak ayrı kesilebilir zayıf nokta olarak PİKSEL fışkırtır. | `parmak_zayif` (av başına +1 kesilebilir zayıf nokta) | 4 | `piksel` | `38` / `x2.05` | `galeri` açık | `sagtik` (Sağ Tık) her ekstra parmak için ayrı kritik zar atıp art arda x2,5 patlatır. |
| `galeri_flas` | FLAŞLI ÇEKİM | Sayı+Eşik | Galerideki PİKSEL değerini artırır; son seviyede her beşinci kesimde flaş patlatıp bulanık avları netleştirir. | `oda_gelir` (`+.35`, svy 10: flaş sersemletme) | 10 | `piksel` | `26` / `x1.42` | `galeri` açık | `toptan` (Toptan Alım) 10 seviyelik tezgâhın toplam faturasını %30 kısar. |
| `tuval_kova` | BOYA KOVASI | Oynanış | Odaya havada süzülen kovalar koyar; kesilip patlayan kova değdiği avları ağırlaştırıp çift BOYA döker. | `boya_kova` (seviye başına +1 kova, 4 sn ıslatma) | 3 | `boya` | `26` / `x2.25` | `tuval` açık | `ucuncu` (Kes, Kes, Kes) kocaman 3. kesişle iki kovayı birden patlatıp bütün tuvali boyar. |
| `tuval_sekme` | LASTİK ÇERÇEVE | Oynanış | Duvarları esnetir; savrulan avlar her sekmede hızlanıp +%30 ekstra hasar yer ve yere BOYA damlatır. | `duvar_sekme` (seviye başına +1 hızlı sekme) | 5 | `boya` | `36` / `x1.85` | `tuval` açık | `cig` (Kartopu Etkisi) `YUVARLA` yapıştırıldığında topu yerçekimsiz pinball gülleye çevirir. |
| `tuval_palet` | CMYK PALETİ | Sayı+Eşik | Boş Tuval'deki BOYA gelirini artırır; son seviyede boyanan kareler üst odalara on saniyelik prim yollar. | `oda_gelir` (`+.35`, svy 10: üst oda dalgası) | 10 | `boya` | `30` / `x1.42` | `tuval` açık | `kemik` (Gömülü Kemik) ile birlikte Boş Tuval'i üst 5 odanın ana yakıtına dönüştürür. |
| `bant_ertele` | 15 DK ERTELE | Oynanış | Bandın ucuna tampon koyar; kaçırdığın avlar hızı düşürmek yerine geri sekip ikinci kesim şansı verir. | `bant_sekme` (seviye başına +1 geri sekme hakkı) | 3 | `yama` | `30` / `x2.25` | `bant` açık | `sinirsiz` (Sınırsız Büyüme) geri seken avların bekleme süresini uzatıp şişkinliğini tavan yaptırır. |
| `bant_beta` | BETA KANALI | Oynanış | Banda dengesiz üç kat değerli Beta paketleri sokar; kesersen zincir iki atlar, kaçırırsan bant ters döner. | `beta_av` (seviye başına +%8 Beta paket oranı) | 4 | `yama` | `44` / `x2.00` | `bant` açık | `iz` (İz Sürme) nadir Beta paketlerinin oranını yükselterek riskli-yüksek ritimli hat kurar. |
| `bant_hiz` | FİBER YAMA | Sayı+Eşik | Bant akışını ve YAMA değerini artırır; son seviyede on beşli zincirde Major Sürüm patlaması tetikler. | `oda_gelir` (`+.32`, svy 10: Major patlama) | 10 | `yama` | `34` / `x1.42` | `bant` açık | `cifttik` (Çift Tık) hızlanan fiber bandı kaçırmadan 15'li zincire taşımanı sağlar. |
| `cakisma_ring` | SİSTEM KAFESİ | Oynanış | Ortaya elektrikli halka kurar; halkanın içinde kavga eden avların kazananı iki kat şişer ve HATA kıvılcımı saçar. | `ring_alani` (seviye başına daha geniş/sık kıvılcım) | 3 | `hata` | `34` / `x2.20` | `cakisma` açık | `salgin` (Bağışıklık Yok) kafesin içine toplanan bütün dövüşçüleri aynı anda çürütür. |
| `cakisma_hakem` | MAVİ EKRAN DÜDÜĞÜ | Oynanış | Kavga eden iki avın arasına dalış yaparsan ikisini de diskalifiye edip tek hamlede toplu HATA alırsın. | `hakem_dalis` (infaz yarıçapı ve nakavt eşiği artar) | 4 | `hata` | `48` / `x1.95` | `cakisma` açık | `surukle` (Sürükle ve Bırak) dalış şokunu doğrudan hakem infazına bağlar. |
| `cakisma_log` | HATA GÜNLÜĞÜ | Sayı+Eşik | Arenadaki HATA gelirini artırır; son seviyede her kavga ölümü sonraki merdiven basamağını kalıcı %1 ucuzlatır. | `oda_gelir` (`+.35`, svy 10: en fazla %20 basamak indirimi) | 10 | `hata` | `36` / `x1.40` | `cakisma` açık | `kacak` (Kaçak İşçilik) ile birleşince Kat 5 merdiven masrafını yarıya yakın kırpar. |
| `sistem_kopru` | KURAL KÖPRÜSÜ | Oynanış | İki kural yuvası arasına kıvılcım hattı çeker; hattan geçen avlar iki kuralı aynı anda fiziksel tetikler. | `cift_hat` (seviye başına +1 paralel kıvılcım hattı) | 3 | `imza` | `40` / `x2.20` | `sistem` açık | `kalite` (Yüksek Kalite) köprü üstünde çakışan her iki kuralın çıktısını birden büyütür. |
| `sistem_guvenli` | GÜVENLİ MOD ŞALTERİ | Oynanış | Duvara basmalı şalter ekler; açıkken zırhlar düşer, kapalıyken zırh sertleşir ama her kesim 2,5 kat İMZA öder. | `guvenli_mod` (svy 2: kapalı mod 3,2x İMZA + zırhlı avlar yavaşlar) | 2 | `imza` | `58` / `x2.35` | `sistem` açık | `bileme` (Bileği Taşı) kapalı modun sert zırhını delip şalteri sürekli kâr konumunda tutar. |
| `sistem_sertifika` | KÖK SERTİFİKA | Sayı+Eşik | Sistem32 İMZA gelirini artırır; son seviyede üstteki sekiz odanın bütün yavruları %25 hızlanır. | `oda_gelir` (`+.35`, svy 10: küresel yavru hızı) | 10 | `imza` | `42` / `x1.41` | `sistem` açık | `mama` (Kuru Mama) ve `tasma` (Tasmayı Çöz) üst katları kendi kendine akan fabrikaya çevirir. |

---

### 1B. Yeni Ağaç Kartları (`CARDS` — 36 Yeni Kart)

Doğrudan [build_world3.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/build_world3.py) `CARDS` bloğunun altına eklenebilir ham veri (`11` sütun, `layout()` ile doğrulanmış):

```text
# id|ad|aciklama|para|ucret|buyume|en cok|onceki|etki|deger|kac oda acik
secimkutusu|Seçim Dikdörtgeni|Basılı tutup sürükleyerek çerçeve çiz; bırakınca içindeki bütün avlar merkeze toplanıp tek seferde kesilir.|piksel|28|1|1|uzun|cerceve|1|5
damlalik|Renk Damlalığı|Öldürdüğün avın odasının rengini bıçağa emer ve sonraki 2 savuruşta hedefe o odanın kuralını mini dozda uygular.|piksel|80|2|3|secimkutusu|damlalik|1|5
kirpma|Kırp ve Ayır|Havadaki avı kesince iki yarıya böler; üst yarı savrulurken alt yarı havada donup +%60 fazla ganimet bırakır.|boya|48|1|1|surukle|kirp|1|6
silgi|Sert Silgi|Dalış saldırısı zeminde 5 sn şeffaf PNG deliği açar; üstünden yürüyen avlar boşluğa saplanıp havada asılı kalır.|boya|135|2.1|2|kirpma|silgi|1|6
katmaniz|Hayalet Katman|Her savuruş havada 1,4 sn asılı çizgi bırakır; o çizgiye dokunan avlar bıçağı bir daha yemiş gibi kesilir.|boya|190|1.95|3|damlalik|katmaniz|1|6
kisayol_isin|Kısayol Işını|Son kestiğin avın yerinde 4 sn kısayol oku kalır; [Shift] basılı tutunca oraya ışınlanıp aradaki her şeyi biçersin.|yama|46|1|1|kesctrl|isinla|1|7
gorevyon|Görev Yöneticisi|Canı %25 altına inen av grileşip yanıt vermez; tek dokunuşla görevi sonlandırıp yakındaki zırhları patlatırsın.|yama|120|1|1|kisayol_isin|infaz|.25|7
ctrlz_vurus|Hızlı Geri Al|Darbe yediğin an 0,5 sn içinde kesersen hasarı geri alıp 3 katı şok dalgası olarak geri iade edersin.|hata|60|2.1|2|gorevyon|karsivurus|1|8
imza_bicagi|Sanatçının İmzası|Keşfettiğin her oda+kural karışımı bıçağa +%6 hasar verir; son seviyede her 6. vuruş zırhı yok sayar.|imza|70|1.75|4|ctrlz_vurus|kopru_karisim|.06|9
panogecmis|Pano Geçmişi|Aynı anda iki kuralı cebinde taşır, [Q] ile odaya dönmeden elindeki kuralı anında değiştirirsin.|piksel|45|1|1|ram|panogecmis|2|5
kutup|Ters Kutup|MIKNATIS bulunan odada atılınca çekim 2 sn itmeye döner ve toplanan sürüyü tek topak hâlinde duvara fırlatırsın.|piksel|95|1|1|kalite|terskutup|1|5
tavanyuru|Tavan Yürüyüşü|YERÇEKİMİ YOK odalarında tavana tutunup baş aşağı yürür ve yukarıdan aşağı çift menzille kesersin.|boya|65|1|1|kutup|tavan|1|6
sanalram|Sanal Bellek|RAM doluyken bile +1 kural daha yapıştırırsın, ama her fazla kural aktifken koşu hızın %12 düşer.|boya|175|2.25|2|panogecmis|swapram|1|6
raymakas|Ray Makası|RAY hattının ucuna vurunca akışı tersine çevirir; avlar 2 kat hızla ve +%50 ödülle sıkışık dalga hâlinde gelir.|yama|72|1|1|kalite|raymakas|1|7
kavgabahis|Kavga Bahsi|KAVGA başlamadan bir ava vurup favori seçersin; seçtiğin kazanırsa 3 kat ödül dökülür, kaybederse kazanan sana dalar.|hata|78|1|1|raymakas|bahis|1|8
cakistir|Üstüne Yaz|Dolu kural yuvasına yeni kural yapıştırınca eski kural patlar ve 6 sn boyunca iki kural birden odayı sallar.|yama|165|1|1|sanalram|ustuneyaz|1|7
saltokunur|Salt Okunur Mühür|Bir odaya yapıştırdığın kuralı RAM harcamayacak biçimde mühürlersin, ama BİÇİMLENDİR yapılana kadar sökemezsin.|hata|210|1|1|cakistir|saltokunur|1|8
kural_sira|Öncelik Sırası|Sistem32 yuvalarının sırasını [E] ile değiştirirsin; üst yuva hızı %40, alt yuva ödülü %40 büyütür.|imza|110|1|1|saltokunur|sira_degis|1|9
deneme_surum|30 Saniye Deneme|Bir odaya girdiğinde elindeki kural 6 saniyeliğine bedava deneme sürümü olarak duvara geçici yapışır.|piksel|135|1.85|3|kasif|deneme|6|5
kural_ekosu|Çift Çekirdek|Sistem32 çift kural etkileşim bonusunu +%18 artırır; son seviyede seçili iki kuralın kaynak odaları da +%20 hızlanır.|imza|175|1.68|4|kural_sira|cift_guc|.18|9
yavru_getir|Getir Oğlum!|Yavrular nadir av kesince ganimeti ağzında merdiven sahanlığına taşır; alınca 8 sn Sıcak İz hızı kazanırsın.|piksel|62|1|1|iz|getir|1|5
yavru_kurye|Sürü Göçü|Bir odaya yeni kural yapıştırdığında öbür odalardaki yavruların yarısı 12 sn o odaya koşup 2,5 kat hızla avlanır.|boya|98|1|1|kardes|goc|1|6
yavru_havla|Toplu Havlama|Yere sert indiğinde bütün odalardaki yavrular aynı anda havlayıp kendi odalarındaki en şişkin avı tek ısırıkta devirir.|yama|90|1.85|3|yavru_kurye|havla|1|7
altin_kopru|Altın Kısayol Ağı|Bulduğun her gizli altın kısayol yavrulara +%12 gelir katar; son seviyede odalardaki altın avlar kaçmayıp 3 sn sendeler.|piksel|150|1.68|4|yavru_getir|kopru_altin|.12|5
derin_kablo|Yüksek Gerilim|Her alt odadaki yavru üstteki odaların av doğma hızını +%15 artırır; son seviyede üst odalardan alta da +%10 prim akar.|yama|140|1.65|5|kemik|derin_hiz|.15|7
otomatik_topla|Çöpçü Yavru|Yavrular odadaki yapıştırılmış kuralları yalnız sayı olarak değil, top yuvarlayıp kavga başlatarak fiziksel de tetikler.|boya|145|1|1|kemik|yavru_kural|1|6
hata_primi|Hata Raporu Gönder|Odada av kaçırdığında "Rapor Gönder" kutusu düşer; kesersen kayıp ödülün %20 kadarını HATA parası olarak kurtarırsın.|hata|110|1.72|4|yavru_havla|hata_sigorta|.20|8
imza_mirasi|Orijinal Taslak|Her BİÇİMLENDİR çarpanı başlangıç yavru hızını +%18 büyütür; son seviyede biçimlendirme sonrası her katta 1 yavru hazır doğar.|imza|140|1.65|5|derin_kablo|kopru_bicim|.18|9
kopya_mesai|Kopya Mesaisi|Parkur kopyaların turu bitirince hemen kaybolmaz, 4 saniyeliğine odadaki gerçek avlara da bıçak sallar.|piksel|70|1|1|geri|mesai|4|5
kopya_takas|Beden Değiştir|Parkurda [R] ile en öndeki kopyanla anında yer değiştirir, zorlu engeli kopyana bırakıp uca ışınlanırsın.|boya|82|1|1|kopya_mesai|takas|1|6
geri_yukle|Geri Yükleme Noktası|Ağaçtaki bütün kart puanlarını bedava iade edip 2 farklı avcı dizilimi arasında tek tıkla geçiş yaparsın.|boya|115|1|1|kopya_takas|respec|2|6
ekspres_merdiven|Merdiven Şoku|Merdivende aşağı kayarken kesmeye basılı tutarsan 2 kat hızlanır ve geçtiğin her kapıdaki yavrulara 1 bedava av vurdurursun.|yama|95|1|1|parlak|ekspres|1|7
kanca_av|İmleç Kancası|Uzak avlara [E] ile kanca atarsın: küçük avlar bıçağına çekilir, büyük avlar seni kendi üstüne fırlatır.|piksel|110|1|1|yedek|avkanca|1|5
kucult|Görev Çubuğuna Küçült|Seçtiğin 1 odayı görev çubuğuna indirirsin; içine giremezsin ama pasif geliri 1,8 katına çıkar.|hata|155|1.9|2|ekspres_merdiven|kucult|1|8
kurtarma_diski|Kurtarma Bölümü|BİÇİMLENDİR yapmadan önce 1 odayı yedek seçersin; kat silinirken o odanın tezgâhları ve yavruları sıfırlanmaz.|hata|165|2.05|2|kask|kurtarma|1|8
boss_ayna|Sahte İmzayı Boz|SEN - Kopya (2) SON senin kuralını taklit ederken sahte simgesini kesebilirsin; kural ters tepip Boss canından %8 götürür.|imza|130|1.8|3|kurtarma_diski|aynaboz|1|9
```

36 ağaç kartının tam tasarım ve eski kart sinerji tablosu:

| # | Kimlik | Kısa Komik Ad | Tür | Tek Cümlelik Açıklama | Etki (`etki` / `deger`) | Svy | Para | Başlangıç / Artış | Önkoşul (`onceki` + oda) | Eski Kartla İlginç Birleşim |
|---:|---|---|---|---|---|---:|---|---|---|---|
| 1 | `secimkutusu` | Seçim Dikdörtgeni | Oynanış | Basılı tutup sürükleyerek çerçeve çiz; bırakınca içindeki bütün avlar merkeze toplanıp tek seferde kesilir. | `cerceve` (`1`) | 1 | `piksel` | `28` / `x1` | `uzun` + 5 oda | `ucuncu` (Kes, Kes, Kes) 3. seçim çerçevesini ekranı kaplayan x2 toplu biçmeye çevirir. |
| 2 | `damlalik` | Renk Damlalığı | Oynanış | Öldürdüğün avın odasının rengini bıçağa emer ve sonraki 2/3/4 savuruşta hedefe o odanın kuralını mini dozda uygular. | `damlalik` (`+1` yük) | 3 | `piksel` | `80` / `x2` | `secimkutusu` + 5 oda | `kalite` (Yüksek Kalite) damlalığın başka odaya taşıdığı mini kural etkisini güçlendirir. |
| 3 | `kirpma` | Kırp ve Ayır | Oynanış | Havadaki avı kesince iki yarıya böler; üst yarı savrulurken alt yarı havada donup +%60 fazla ganimet bırakır. | `kirp` (`1`) | 1 | `boya` | `48` / `x1` | `surukle` + 6 oda | `surukle` (Sürükle ve Bırak) yerdeki avları havaya kaldırıp her odada `kirpma` kombosu açar. |
| 4 | `silgi` | Sert Silgi | Oynanış | Dalış saldırısı zeminde 5 sn şeffaf PNG deliği açar; üstünden yürüyen avlar boşluğa saplanıp havada asılı kalır (svy 2: kapanırken kırpar). | `silgi` (`1`) | 2 | `boya` | `135` / `x2.1` | `kirpma` + 6 oda | `salgin` (Bağışıklık Yok) PNG deliğine saplanan sürüyü tek seferde topluca enfekte eder. |
| 5 | `katmaniz` | Hayalet Katman | Oynanış | Her savuruş havada 1,4 sn asılı çizgi bırakır; o çizgiye dokunan avlar bıçağı bir daha yemiş gibi kesilir (seviye başına +1 eşzamanlı iz). | `katmaniz` (`+1` iz) | 3 | `boya` | `190` / `x1.95` | `damlalik` + 6 oda | `yanki` (Yankının Yankısı) doğan hayalet avları asılı kesik izinin içinden geçirip kendiliğinden keser. |
| 6 | `kisayol_isin` | Kısayol Işını | Oynanış | Son kestiğin avın yerinde 4 sn kısayol oku kalır; `[Shift]` basılı tutunca oraya ışınlanıp aradaki her şeyi biçersin. | `isinla` (`1`) | 1 | `yama` | `46` / `x1` | `kesctrl` + 7 oda | `kesctrl` (Ctrl+X) atılma hasarını ışınlanma çizgisinin tamamına uygular. |
| 7 | `gorevyon` | Görev Yöneticisi | Oynanış | Canı %25 altına inen av grileşip yanıt vermez; tek dokunuşla görevi sonlandırıp yakındaki zırhları patlatırsın. | `infaz` (`.25`) | 1 | `yama` | `120` / `x1` | `kisayol_isin` + 7 oda | `sagtik` (Sağ Tık) ilk kritik darbede avları doğrudan %25 infaz eşiğine indirir. |
| 8 | `ctrlz_vurus` | Hızlı Geri Al | Oynanış | Darbe yediğin an 0,5 sn içinde kesersen hasarı geri alıp 3 katı şok dalgası olarak geri iade edersin (svy 2: Boss saldırısı da döner). | `karsivurus` (`1`) | 2 | `hata` | `60` / `x2.1` | `gorevyon` + 8 oda | `yedek` (Yedek Al) para dökülmesini engellediği için bilerek darbenin içine atlayıp karşı vuruş açtırır. |
| 9 | `imza_bicagi` | Sanatçının İmzası | Köprü+Eşik | Keşfettiğin her oda+kural karışımı bıçağa +%6 hasar verir; son seviyede her 6. vuruş zırhı yok sayar. | `kopru_karisim` (`.06`) | 4 | `imza` | `70` / `x1.75` | `ctrlz_vurus` + 9 oda | `kasif` (Meraklı Kopya) ile birleşip defter karışım avını doğrudan final hasarına bağlar. |
| 10 | `panogecmis` | Pano Geçmişi | Oynanış | Aynı anda iki kuralı cebinde taşır, `[Q]` ile odaya dönmeden elindeki kuralı anında değiştirirsin. | `panogecmis` (`2`) | 1 | `piksel` | `45` / `x1` | `ram` + 5 oda | `ram` (Ek RAM) yuva sayısını büyütürken `panogecmis` o yuvaları doldurma yürüyüşünü yarıya indirir. |
| 11 | `kutup` | Ters Kutup | Oynanış | `MIKNATIS` bulunan odada atılınca çekim 2 sn itmeye döner ve toplanan sürüyü tek topak hâlinde duvara fırlatırsın. | `terskutup` (`1`) | 1 | `piksel` | `95` / `x1` | `kalite` + 5 oda | `cig` (Kartopu Etkisi) duvara fırlatılan topağı `YUVARLA` topuyla çarpıştırıp zincirleme ezer. |
| 12 | `tavanyuru` | Tavan Yürüyüşü | Oynanış | `YERÇEKİMİ YOK` odalarında tavana tutunup baş aşağı yürür ve yukarıdan aşağı çift menzille kesersin. | `tavan` (`1`) | 1 | `boya` | `65` / `x1` | `kutup` + 6 oda | `geri` (Geri Al) çift zıplamayla tavana tutunmayı kolaylaştırır, `surukle` tavan dalışını 2x büyütür. |
| 13 | `sanalram` | Sanal Bellek | Oynanış | RAM doluyken bile +1 kural daha yapıştırırsın, ama her fazla kural aktifken koşu hızın %12 düşer. | `swapram` (`+1` swap) | 2 | `boya` | `175` / `x2.25` | `panogecmis` + 6 oda | `yagli` (Yağlı Merdiven) bu yavaşlama cezasını telafi ederek ağır ama bol kurallı yapı kurar. |
| 14 | `raymakas` | Ray Makası | Oynanış | `RAY` hattının ucuna vurunca akışı tersine çevirir; avlar 2 kat hızla ve +%50 ödülle sıkışık dalga hâlinde gelir. | `raymakas` (`1`) | 1 | `yama` | `72` / `x1` | `kalite` + 7 oda | `cifttik` (Çift Tık) sıkışık ters dalgayı kaçırmadan biçmeyi mümkün kılar. |
| 15 | `kavgabahis` | Kavga Bahsi | Oynanış | `KAVGA` başlamadan bir ava vurup favori seçersin; seçtiğin kazanırsa 3 kat ödül dökülür, kaybederse kazanan sana dalar. | `bahis` (`1`) | 1 | `hata` | `78` / `x1` | `raymakas` + 8 oda | `sinirsiz` (Sınırsız Büyüme) ile şişmiş bir avı favori seçmek kavgayı garantileyip 3x ödül kilitler. |
| 16 | `cakistir` | Üstüne Yaz | Oynanış | Dolu kural yuvasına yeni kural yapıştırınca eski kural patlar ve 6 sn boyunca iki kural birden odayı sallar. | `ustuneyaz` (`1`) | 1 | `yama` | `165` / `x1` | `sanalram` + 7 oda | `kasif` (Meraklı Kopya) ile sürekli kural değiştirerek oynayan aktif stili patlayıcı hâle getirir. |
| 17 | `saltokunur` | Salt Okunur Mühür | Oynanış | Bir odaya yapıştırdığın kuralı RAM harcamayacak biçimde mühürlersin, ama BİÇİMLENDİR yapılana kadar sökemezsin. | `saltokunur` (`1`) | 1 | `hata` | `210` / `x1` | `cakistir` + 8 oda | `ram` (Ek RAM) sınırını aşmak için kalıcı stratejik bir oda seçtirir. |
| 18 | `kural_sira` | Öncelik Sırası | Oynanış | Sistem32 yuvalarının sırasını `[E]` ile değiştirirsin; üst yuva hızı %40, alt yuva ödülü %40 büyütür. | `sira_degis` (`1`) | 1 | `imza` | `110` / `x1` | `saltokunur` + 9 oda | `kalite` (Yüksek Kalite) iki yuvanın tabanını büyütürken hangisinin motor hangisinin kasa olacağını seçtirir. |
| 19 | `deneme_surum` | 30 Saniye Deneme | Oynanış | Bir odaya girdiğinde elindeki kural 6/10/14 saniyeliğine bedava deneme sürümü olarak duvara geçici yapışır. | `deneme` (`6` sn başl.) | 3 | `piksel` | `135` / `x1.85` | `kasif` + 5 oda | `yagli` (Yağlı Merdiven) ile 3 oda arasında hızla koşup hepsini bedava kural altında tutarsın. |
| 20 | `kural_ekosu` | Çift Çekirdek | Köprü+Eşik | Sistem32 çift kural etkileşim bonusunu +%18 artırır; son seviyede seçili iki kuralın kaynak odaları da +%20 hızlanır. | `cift_guc` (`.18`) | 4 | `imza` | `175` / `x1.68` | `kural_sira` + 9 oda | `cig`/`sinirsiz`/`yanki`/`salgin` eski kural kartlarını Kat 5'te yeniden oyunun merkezine taşır. |
| 21 | `yavru_getir` | Getir Oğlum! | Oynanış | Yavrular nadir av kesince ganimeti ağzında merdiven sahanlığına taşır; alınca 8 sn Sıcak İz hızı kazanırsın. | `getir` (`1`) | 1 | `piksel` | `62` / `x1` | `iz` + 5 oda | `iz` (İz Sürme) nadir av oranını artırdıkça merdiven sahanlığı hız iksiri durağına döner. |
| 22 | `yavru_kurye` | Sürü Göçü | Oynanış | Bir odaya yeni kural yapıştırdığında öbür odalardaki yavruların yarısı 12 sn o odaya koşup 2,5 kat hızla avlanır. | `goc` (`1`) | 1 | `boya` | `98` / `x1` | `kardes` + 6 oda | `kardes` (Kardeşi de Gelsin) toplam yavru sayısını şişirdiği için kural yapıştırınca odayı sürü basar. |
| 23 | `yavru_havla` | Toplu Havlama | Oynanış | Yere sert indiğinde bütün odalardaki yavrular aynı anda havlayıp kendi odalarındaki en şişkin avı tek ısırıkta devirir (soğuma 12/9/6 sn). | `havla` (`1`) | 3 | `yama` | `90` / `x1.85` | `yavru_kurye` + 7 oda | `surukle` (Sürükle ve Bırak) her dalışında bütün binadan aynı anda ganimet toplar. |
| 24 | `altin_kopru` | Altın Kısayol Ağı | Köprü+Eşik | Bulduğun her gizli altın kısayol yavrulara +%12 gelir katar; son seviyede odalardaki altın avlar kaçmayıp 3 sn sendeler. | `kopru_altin` (`.12`) | 4 | `piksel` | `150` / `x1.68` | `yavru_getir` + 5 oda | `mama` (Kuru Mama) ile parkur keşfini pasif gelirin ana motoruna bağlar. |
| 25 | `derin_kablo` | Yüksek Gerilim | Köprü+Eşik | Her alt odadaki yavru üstteki odaların av doğma hızını +%15 artırır; son seviyede üst odalardan alta da +%10 prim akar. | `derin_hiz` (`.15`) | 5 | `yama` | `140` / `x1.65` | `kemik` + 7 oda | `kemik` (Gömülü Kemik) değer taşırken `derin_kablo` hız taşıyarak çift yönlü bina döngüsü kurar. |
| 26 | `otomatik_topla` | Çöpçü Yavru | Oynanış | Yavrular odadaki yapıştırılmış kuralları yalnız sayı olarak değil, top yuvarlayıp kavga başlatarak fiziksel de tetikler. | `yavru_kural` (`1`) | 1 | `boya` | `145` / `x1` | `kemik` + 6 oda | `tasma` (Tasmayı Çöz) yavruları hızlandırdıkça sen odada yokken bile kurallar kendi kendine zincirlenir. |
| 27 | `hata_primi` | Hata Raporu Gönder | Oynanış | Odada av kaçırdığında "Rapor Gönder" kutusu düşer; kesersen kayıp ödülün %20/40/60/80 kadarını HATA parası olarak kurtarırsın. | `hata_sigorta` (`.20`) | 4 | `hata` | `110` / `x1.72` | `yavru_havla` + 8 oda | `toptan` (Toptan Alım) ile erken açılan riskli tezgâhlarda (`BETA KANALI`) hatayı gelire çevirir. |
| 28 | `imza_mirasi` | Orijinal Taslak | Köprü+Eşik | Her BİÇİMLENDİR çarpanı başlangıç yavru hızını +%18 büyütür; son seviyede biçimlendirme sonrası her katta 1 yavru hazır doğar. | `kopru_bicim` (`.18`) | 5 | `imza` | `140` / `x1.65` | `derin_kablo` + 9 oda | `kardes` (Kardeşi de Gelsin) ile biçimlendirme sonrası ilk 30 saniyede eski tempoyu yakalatır. |
| 29 | `kopya_mesai` | Kopya Mesaisi | Oynanış | Parkur kopyaların turu bitirince hemen kaybolmaz, 4 saniyeliğine odadaki gerçek avlara da bıçak sallar. | `mesai` (`4` sn) | 1 | `piksel` | `70` / `x1` | `geri` + 5 oda | `bileme` (Bileği Taşı) kopyaların mesai hasarına da işleyip parkuru doğrudan oda temizliğine bağlar. |
| 30 | `kopya_takas` | Beden Değiştir | Oynanış | Parkurda `[R]` ile en öndeki kopyanla anında yer değiştirir, zorlu engeli kopyana bırakıp uca ışınlanırsın (tur başına 1 kez). | `takas` (`1`) | 1 | `boya` | `82` / `x1` | `kopya_mesai` + 6 oda | `geri` (Geri Al) takas sonrası havada kaldığın anda ikinci zıplamayla altın madalya kırar. |
| 31 | `geri_yukle` | Geri Yükleme Noktası | Oynanış | Ağaçtaki bütün kart puanlarını bedava iade edip 2 farklı avcı dizilimi arasında tek tıkla geçiş yaparsın. | `respec` (`2` dizilim) | 1 | `boya` | `115` / `x1` | `kopya_takas` + 6 oda | `kask` (Sektör Kalkanı) gibi Boss kartlarını normal avda başka karta kaydırıp Boss öncesi geri takarsın. |
| 32 | `ekspres_merdiven` | Merdiven Şoku | Oynanış | Merdivende aşağı kayarken kesmeye basılı tutarsan 2 kat hızlanır ve geçtiğin her kapıdaki yavrulara 1 bedava av vurdurursun. | `ekspres` (`1`) | 1 | `yama` | `95` / `x1` | `parlak` + 7 oda | `yagli` (Yağlı Merdiven) ile merdiven inişini aktif bir para toplama mini oyununa çevirir. |
| 33 | `kanca_av` | İmleç Kancası | Oynanış | Uzak avlara `[E]` ile kanca atarsın: küçük avlar bıçağına çekilir, büyük avlar seni kendi üstüne fırlatır. | `avkanca` (`1`) | 1 | `piksel` | `110` / `x1` | `yedek` + 5 oda | `sagtik` (Sağ Tık) kanca darbesinde kritik patlatıp yerçekimsiz `tuval` odasında uçan avcı stili verir. |
| 34 | `kucult` | Görev Çubuğuna Küçült | Oynanış | Seçtiğin 1 odayı (svy 2: 2 odayı) görev çubuğuna indirirsin; içine giremezsin ama pasif geliri 1,8 katına çıkar. | `kucult` (`+1` oda) | 2 | `hata` | `155` / `x1.9` | `ekspres_merdiven` + 8 oda | `tasma` (Tasmayı Çöz) ile dolu eski bir Kat 1–2 odasını küçültüp dev pasif santrale çevirir. |
| 35 | `kurtarma_diski` | Kurtarma Bölümü | Oynanış | BİÇİMLENDİR yapmadan önce 1 odayı (svy 2: 2 odayı) yedek seçersin; kat silinirken o odanın tezgâhları ve yavruları sıfırlanmaz. | `kurtarma` (`+1` oda) | 2 | `hata` | `165` / `x2.05` | `kask` + 8 oda | `toptan` (Toptan Alım) ile en pahalı tezgâhları doldurduğun odayı yeni tura sağlam geçirir. |
| 36 | `boss_ayna` | Sahte İmzayı Boz | Oynanış | `SEN - Kopya (2) SON` senin kuralını taklit ederken sahte simgesini kesebilirsin; kural ters tepip Boss canından %8 götürür (svy başına +1 sn sersemleme). | `aynaboz` (`1`) | 3 | `imza` | `130` / `x1.8` | `kurtarma_diski` + 9 oda | `kask` (Sektör Kalkanı) agresif kesme penceresine can sigortası vererek finali düelloya çevirir. |

---

## 2. Eksik Oda + Kural Karışımları (52 Yeni Karışım + Yeni Kurallar)

Mevcut [w3_rules.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/w3_rules.gd) içindeki 12 karışım (`otlak/bahce/selale/zip` kendi aralarında) **tekrar edilmemiştir**; hiçbir kural kendi odasına yapıştırılmaz.
- Eski 4 oda × yeni 4 kural = **16 karışım**
- Yeni 4 kural odası (`galeri`, `tuval`, `bant`, `cakisma`) × 7 yabancı kural = **28 karışım**
- Kat 5 `sistem` (kendi kuralı olmayan çift-yuvalı oda) × 8 kural = **8 karışım**
- **Toplam: 52 eksik `oda + kural` karışımı.**

### 2A. 4 Yeni Kural (`w3_rules.gd` `LIST`, `ARENA` ve `w3_tracks.gd` `COPY_RULES`)

```gdscript
# W3Rules.LIST eklentisi
"miknatis":    {"name": "MIKNATIS",       "file": "miknatis.psd",          "tint": Color("ff7eb6"), "icon": 4, "text": "Ganimet ve küçük avlar sana çekilir; yakında kümelenen avları tek savuruşta biçersin."},
"yercekimsiz": {"name": "YERÇEKİMİ YOK",  "file": "katman0.png",           "tint": Color("66f2d5"), "icon": 5, "text": "Her şey havada süzülür; bıçak vuruşu avı duvardan duvara savurup çarpışma hasarı verir."},
"ray":         {"name": "RAY",            "file": "otomatik_guncelle.exe", "tint": Color("ffa94d"), "icon": 6, "text": "Avlar tek hatta dizilip kendiliğinden bıçağına akar; sırayı bozmadan kestikçe zincir büyür."},
"kavga":       {"name": "KAVGA",          "file": "dll_cakismasi.err",     "tint": Color("ff5c5c"), "icon": 7, "text": "Çarpışan iki av birbirine girer; kazanan kaybedenin ganimetini yutup şişer."},

# W3Rules.ARENA eklentisi (Boss arenasında kural adları)
"miknatis":    "SAHTE İMZA ÇEKİMİ",     # Boss'un attığı sahte taslakları çekip keserek geri yansıtırsın.
"yercekimsiz": "SIFIR KATMAN DÜELLOSU", # Havada süzülüp zemin dalgalarından kaçar, Boss'u duvara savurursun.
"ray":         "ÇİZİM HATTI",           # Boss'un kopyaları tek raydan gelir; zincir kesim kalkanını düşürür.
"kavga":       "KOPYALAR ARASI İSYAN",  # Boss'un çağırdığı kopyalar birbirini döver, sağ kalan Boss'a çarpar.

# W3Tracks.COPY_RULES eklentisi (Parkur kopyalarına etkisi)
"miknatis":    {"text": "Kopyalar parayı uzaktan çeker",        "auto": 0.75},
"yercekimsiz": {"text": "Kopyalar havada süzülür",              "auto": 0.80},
"ray":         {"text": "Kopyalar rayda hızlanır",              "auto": 0.85},
"kavga":       {"text": "Kopyalar birbirini itip hızlanır",     "auto": 0.90},
```

### 2B. Eski 4 Oda × Yeni 4 Kural (16 Karışım)

| Anahtar (`oda+kural`) | Ucube Ad | Oyunda Ne Olur? (Somut Mekanik) | Defter Şakası (`joke`) | `auto` |
|---|---|---|---|---:|
| `otlak+miknatis` | ÇOBAN MIKNATISI | Kısayol koyunları sağa sola kaçmak yerine sürü hâlinde direkt bıçağına yapışır; tek savuruşta bütün sürü kırkılır. | "Koyunlar seni çoban sandı. Kırkılana kadar." | `1.0` |
| `otlak+yercekimsiz` | TAVAN OTLAĞI | Koyunlar havada pamuk gibi süzülür; vurduğun koyun öbürlerine ve tavana sekip her çarpışmada ekstra TIK döker. | "Koyunlar tavanda otluyor, düşerlerse dosya bozulur." | `1.1` |
| `otlak+ray` | KISAYOL TRENİ | Dağınık koyunlar ok gibi tek şeritten bıçağına yürür; aralıksız kesilen her 5 koyun sıradakini altın yünlü yapar. | "Hepsi aynı bozuk dosyaya gidiyor." | `1.2` |
| `otlak+kavga` | KOÇ TOKUŞMASI | Koyunlar kafa kafaya çarpışıp birbirinin kısayol okunu kırar; kazanan iki koyunun toplam TIK'ını taşır. | "Masaüstünde yer kalmadı, dövüşüyorlar." | `1.3` |
| `bahce+miknatis` | ÇEREZ SÜPÜRGESİ | Açılır pencerelerin kırmızı `X` düğmeleri sana doğru eğilip uzar; tek vuruşta yakındaki bütün pencerelerin X'ini kapatırsın. | "Reklam engelleyici değil, reklam emici." | `1.1` |
| `bahce+yercekimsiz` | UÇAN POP-UP | Saksıdan fırlayan pencereler ekranda serbest yüzer; vurduğun pencere öbürüne çarpınca iki X birbirini kapatıp zincirleme ÇEREZ patlatır. | "Biri kapandı, üçü tavana yapıştı." | `1.2` |
| `bahce+ray` | REKLAM KUŞAĞI | Pencereler "5 sn sonra atla" kuyruğuna dizilip sırayla önünden geçer; sıradakini kapatınca sonraki olgunlaşmış gelir. | "Reklamı geçmek için reklamı kes." | `1.3` |
| `bahce+kavga` | POP-UP SAVAŞI | İki reklam "ön planda ben olacağım" diye üst üste biner; üste çıkan alttakini yutup 3x ÇEREZ'lik Tam Ekran Reklam olur. | "Biri kredi satıyor, öbürü şampuan. İkisi de kaybetmesin." | `1.4` |
| `selale+miknatis` | ÖNCELİKLİ İNDİRME | Yukarıdan düşen dosyalar dağılmadan bulunduğun dikey hatta çekilir; %90'lık semiz dosyalar doğrudan kucağına iner. | "Komşunun Wi-Fi'ını da çekiyor." | `1.2` |
| `selale+yercekimsiz` | ASKIDA İNDİRME | İnen dosyalar %90'da havada donup yere çarpmaz (boşalmaz); istediğin kadar biriktirip toplu biçersin, çok birikirse seni iter. | "Kalan süre: 4 saniye. Sonra 9 yıl." | `1.3` |
| `selale+ray` | TORRENT KONVOYU | Dosyalar paralel düşmek yerine tek yatay rayda %85–%95 dolulukta arka arkaya akar; kaçırmadan kestikçe akış hızlanır. | "Biri bitmeden öbürü başlamıyor. Terbiyeli korsanlık." | `1.4` |
| `selale+kavga` | BANT GENİŞLİĞİ KAVGASI | Yan yana düşen dosyalar birbirinin internetini çalmak için çarpışır; kazanan anında %90'a şişip öbürünün TOHUM'unu sırtlar. | "Evde biri 4K açınca öbürünün pingi uçtu." | `1.5` |
| `zip+miknatis` | FERMUAR MIKNATISI | Tavanda uyuyan zip kozaları uyanmadan bıçak menziline doğru süzülür; uykudaki 2x gizli hasarı zıplamadan alırsın. | "Uyurgezer sıkıştırma." | `1.2` |
| `zip+yercekimsiz` | UZAY ARŞİVİ | Kesilen zip'ten dökülen küçük dosyalar yere düşmeyip etrafında yörüngeye girer; tek dönüşle bütün halkayı süpürürsün. | "Ağırlığı 0 KB, yer kaplaması sonsuz." | `1.3` |
| `zip+ray` | ŞİFRE KIRMA HATTI | Karanlıktaki zip'ler tek sıra ışıklı raydan sırayla açılıp gelir; her açılan zip arkadakinin kilidini gevşetip fazla DİŞ döker. | "Deneniyor: 1234... 1235... 1236..." | `1.4` |
| `zip+kavga` | WINRAR VS 7-ZIP | Sıkıştırılmış dosyalar birbirini kendi içine sıkıştırmaya çalışır; kazanan katmerli dev "Deneme Süresi (4000. Gün)" paketi olur. | "Deneme süresi 2003'te bitti, hâlâ dövüşüyorlar." | `1.6` |

### 2C. Yeni 4 Kural Odası (`galeri`, `tuval`, `bant`, `cakisma`) × 7 Yabancı Kural (28 Karışım)

| Anahtar (`oda+kural`) | Ucube Ad | Oyunda Ne Olur? (Somut Mekanik) | Defter Şakası (`joke`) | `auto` |
|---|---|---|---|---:|
| `galeri+yuvarla` | KOLAJ TOPAĞI | Kesilen AI portreler el, göz ve kulaktan oluşan ucube bir topa dönüşür; yuvarlandıkça duvardaki çerçevelerden yeni portreler söker. | "İçinde yirmi el, üç burun ve bir at ayağı var." | `1.3` |
| `galeri+buyume` | YÜKSEK ÇÖZÜNÜRLÜK (8K) | Bekleyen portreler şişip "Upscaled" olur; büyüdükçe 7, 8, 9. parmakları çıkar, her parmak ekstra PİKSEL öder ama sert savurur. | "Detay arttıkça korku da artıyor." | `1.4` |
| `galeri+tekrar` | SÜRÜM (2) SON_DUZELTME.JPG | Kesilen portre 1 sn sonra daha çamurlu sıkıştırılmış JPEG hayaleti olarak doğar; ikinci kesimde artefaktlı ekstra PİKSEL verir. | "Her kayıtta biraz daha çamurlaştı." | `1.3` |
| `galeri+bulasma` | STİL KOPYALAMA | Vurulan portrenin bozuk filtresi ölünce yan çerçevelere sıçrar; bulaşan her portre aynı çarpık surata dönüp savunmasız erir. | "Aynı prompt'la kırk resim çizmişler." | `1.4` |
| `galeri+yercekimsiz` | SOYUT SERGİ | Çerçeveler duvardan kopup havada ters düz döner; vurduğun portre öbür çerçeveye çarpınca iki resim birleşip "Modern Sanat" primi verir. | "Ters asmışlar, eleştirmen ağladı." | `1.5` |
| `galeri+ray` | SLAYT GÖSTERİSİ | Portreler kaçmak yerine perde üstünde slayt gibi sırayla önünden kayar; tam çerçeve ortasında kesince "Tam Kare" bonusu (1,5x) verir. | "Tatil fotoğrafları: 412 slayt, kaçış yok." | `1.5` |
| `galeri+kavga` | TELİF DAVASI | İki portre "bu çizgi benim!" diye çerçeveleriyle kapışır; kazanan öbürünün imzasını silip iki kat PİKSEL taşır. | "İkisi de başkasından çalmış ama çok öfkeliler." | `1.7` |
| `tuval+yuvarla` | BOYA KÜRESİ | Ölen eskizler yerçekimsiz havada süzülen yapışkan boya topuna döner; topa vurdukça duvardan duvara pinball gibi sekip avları yutar. | "Kova devrildi ama düşecek yer yok." | `1.4` |
| `tuval+buyume` | FIRÇA BOYUTU: 999 PX | Bekleyen eskizler dev fırça lekeleri gibi şişer; büyümüş lekeyi patlatınca tuvalin yarısını tek hamlede boyayıp BOYA dalgası açar. | "Yanlışlıkla Ctrl+Artı'ya bastın." | `1.5` |
| `tuval+tekrar` | KATMAN KOPYASI (17) | Kesilen eskiz 1 sn sonra %50 saydam hayalet katman olarak belirir; hayaleti kesince alttaki kareler iki kat koyu boyanıp çift BOYA öder. | "Hangi katmana çizdiğini kimse bilmiyor." | `1.4` |
| `tuval+bulasma` | BOYA KOVASI DOLDURMA | İşaretli eskiz ölünce taşma dolgusu (flood fill) gibi yakın bütün eskizlere aynı anda boya sıçratıp hepsini birden eritir. | "Çizgiyi 1 piksel açık bırakmışsın, her yer kırmızı oldu." | `1.6` |
| `tuval+miknatis` | KEMENT ARACI | Havada serbest yüzen eskizler ve boya damlaları etrafında kement halkası olur; tek dönüşte bütün sürüyü sarmal hâlinde biçersin. | "Elin titredi ama hepsini yakaladın." | `1.5` |
| `tuval+ray` | KARE KARE ANİMASYON | Eskizler 12 karelik zaman çizelgesine dizilip ritmik akar; 12 kareyi kaçırmadan kesince tam döngü bonusu patlar. | "24 FPS değil, 3 FPS ama ruhu var." | `1.6` |
| `tuval+kavga` | SİLGİ VS KALEM | Süzülen eskizlerle silgi kırıntıları havada çarpışıp birbirini silmeye çalışır; kazanan "Son Düzeltme" olup yoğun BOYA saçar. | "Çiziyor, siliyor, yine çiziyor. Gece üç oldu." | `1.7` |
| `bant+yuvarla` | TOPLU GÜNCELLEME PAKETİ | Rayda ölen güncellemeler "Service Pack" topuna döner; top ray boyunca ters yöne yuvarlanıp gelen bütün paketleri ezip geçer. | "47 güncelleme tek pakette. Bilgisayarı kapatmayın." | `1.5` |
| `bant+buyume` | İLK GÜN YAMASI | Bantta ilerleyen paketler sona yaklaştıkça 140 GB'a şişer; bandın son milimetresinde kesersen devasa YAMA bonusu bırakır. | "Oyunun kendisi 4 GB, yaması 140 GB." | `1.6` |
| `bant+tekrar` | BAŞARISIZ, GERİ ALINIYOR | Kestiğin paket 1 sn sonra "Güncelleme geri alınıyor" hayaleti olarak rayda geriye kayar; dönerken bir daha kesip çift YAMA alırsın. | "Lütfen bekleyin. %35... %34... %33..." | `1.6` |
| `bant+bulasma` | ZORUNLU BAĞIMLILIK | İşaretli paket ölünce arkasındaki 3 pakete "eksik bağımlılık" bulaşır; hepsi zırhsız ve yüksek ödüllü bozuk pakete döner. | "Bunu kurmak için 14 başka şey daha lazım." | `1.5` |
| `bant+miknatis` | OTOMATİK KURULUM | Raydaki paketler sana yaklaştıkça bıçağının ucuna kilitlenir; kaçırdığın paketler bile bandın ucundan geri çekilip eline gelir. | "Sormadan kurdu, masaüstüne de üç simge bıraktı." | `1.5` |
| `bant+yercekimsiz` | HAVADAN YAMA (OTA) | Ray havada süzülen dalgalı eğriye döner; vurduğun paket raydan fırlayıp tavandan sekerek üst sıradaki paketlere çarpıp zincir atlatır. | "Kablo yok, zemin yok, yine de %99'da duruyor." | `1.6` |
| `bant+kavga` | SÜRÜM ÇATIŞMASI | Raydaki eski ve yeni sürümler birbirini itip kapışır; kazanan "v9.9.9-FINAL" dev paketine dönüşüp 2,5x YAMA bırakır. | "v2.1 ile v2.1_yeni birbirini dövüyor." | `1.8` |
| `cakisma+yuvarla` | KAVGA YUMAĞI | Kavgada ölen av çizgi film toz bulutu topuna döner; yuvarlandıkça diğer dövüşçüleri de içine çekip dev "Toplu Çöküş" topu yapar. | "İçeriden tekme, kol ve 'DLL eksik' sesleri geliyor." | `1.6` |
| `cakisma+buyume` | BELLEK SIZINTISI | Kavga uzadıkça dövüşen avlar saniye başına şişer; arenayı dolduran dev şampiyon devasa HATA bırakır ama çarpınca duvara yapıştırır. | "Boşta dururken 32 GB RAM yiyor." | `1.7` |
| `cakisma+tekrar` | SONSUZ DÖNGÜ | Kavgayı kaybeden av 1 sn sonra "rövanş hayaleti" olarak geri doğup kazananla bir daha kapışır; ikisini bu rövanşta kesince çift HATA gelir. | "`while(true)` yazmış, çıkışı unutmuş." | `1.7` |
| `cakisma+bulasma` | ZİNCİRLEME ÇÖKÜŞ | İşaretli av kavgada darbe alınca hastalığı hem rakibine hem seyredenlere sıçrar; bütün arena aynı anda "Hata 0x0000" ile çürür. | "Bir program çöktü, görev çubuğu da gitti." | `1.6` |
| `cakisma+miknatis` | KAFES MAÇI | Arenanın her köşesindeki rakip yazılımlar etrafında dar bir çembere çekilir; kaçacak yer kalmadığı için kavga hızı ikiye katlanır. | "İki antivirüs aynı odada kilitli kaldı." | `1.6` |
| `cakisma+yercekimsiz` | HAVADA MEYDAN DAYAĞI | Kavga eden avlar birbirine vurdukça duvardan duvara fırlatır; duvara çarpan her av şok kıvılcımıyla ekstra HATA döker. | "Fizik motoru da çakıştı." | `1.7` |
| `cakisma+ray` | TURNUVA AĞACI | Dövüşçüler iki karşıt raydan birebir eşleşip ortaya akar; kazanan üst tura çıkıp "Final Çöküşü" olarak 3x HATA verir. | "Çeyrek finalde ikisi de yanıt vermeyi kesti." | `1.9` |

### 2D. Kat 5 Sistem32 Salonu (`sistem` — İki Kural Kabul Eden Oda) × 8 Tekil Kural (8 Karışım)

| Anahtar (`oda+kural`) | Ucube Ad | Oyunda Ne Olur? (Somut Mekanik) | Defter Şakası (`joke`) | `auto` |
|---|---|---|---|---:|
| `sistem+yuvarla` | ÇEKİRDEK PANİK TOPU | Zırhlı çekirdek avları ölünce ağır metal gülleye döner; gülle diğer zırhlı avların kalkanını tek darbede kırıp İMZA döker. | "System32 yuvarlanmaya başladı, tutabilen yok." | `1.8` |
| `sistem+buyume` | SİSTEM ŞİŞMESİ | Çekirdek hizmetleri bekledikçe şişip zırhları çatlar; tam çatlama anında kesince zırhsız 2x hasar vurup dev İMZA alırsın. | "Windows klasörü yine 80 GB olmuş." | `1.9` |
| `sistem+tekrar` | GÖLGE KOPYA | Kesilen çekirdek avı 1 sn sonra zırhsız "Geri Yükleme Hayaleti" olarak belirir; onu kesmek ikinci yuvadaki kuralı 4 sn +%30 güçlendirir. | "Sildin sanıyordun, yedeği varmış." | `1.9` |
| `sistem+bulasma` | ÇEKİRDEK ENFEKSİYONU | İşaretli çekirdek avının zırhı saniye başına erir ve ölünce zırh-eriten enfeksiyon yakındaki 3 sahte taslağa sıçrar. | "Antivirüs kendini karantinaya aldı." | `1.8` |
| `sistem+miknatis` | YÖNETİCİ ÇAĞRISI | Dağınık sertifikasız sürücüler tek bir onay penceresinde önünde toplanır; tek hamlede birden fazla zırhlı hedefi birden kırarsın. | "'Yönetici olarak çalıştır' dedin, hepsi koşarak geldi." | `1.8` |
| `sistem+yercekimsiz` | SANAL MAKİNE | Çekirdek avları havada süzülür; onları tavandaki "İMZA DOĞRULAMA" lazerine savurursan zırhları anında silinip 2x İMZA bırakır. | "Bilgisayarın içinde bilgisayar, onun içinde yerçekimi yok." | `1.9` |
| `sistem+ray` | BAŞLANGIÇ PROGRAMLARI | Çekirdek avları açılış sırasına dizilip tek hattan akar; sırayı bozmadan kesersen her 4. av "Kritik Hizmet" bonusuyla çift İMZA verir. | "Bilgisayar açılırken 38 şey birden sıraya girdi." | `2.0` |
| `sistem+kavga` | SÜRÜCÜ İSYANI | İki zırhlı çekirdek avı çarpışınca birbirinin zırhını parçalayıp kavgaya girer; kazanan zırhsız ve çift İMZA yüklü kalır. | "Ekran kartı ses kartıyla konuşmuyor." | `2.1` |

#### Sistem32 Çift-Yuva Sinerji Kuralı ve Öne Çıkan 8 Füzyon
`sistem` odasında iki yuvaya birden kural yapıştırıldığında sayısal çarpanlar [world3_tasarim.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/world3_tasarim.md) kuralı gereği **toplanır** (`auto_1 + auto_2 + 0.5` çift-yuva bonusu; sonsuz çarpım patlaması yok), ancak iki kuralın fiziksel olayı aynı sahnede çarpışır. Öne çıkan 8 ikili:
1. **`YUVARLA + YERÇEKİMİ YOK` → PİNBALL ÇEKİRDEĞİ:** Metal panik topu yere düşmez, bütün salonu sekerek süpürür.
2. **`RAY + KAVGA` → KAFA KAFAYA TREN KAZASI:** İki zıt raydaki başlangıç programları ortada çarpışıp anında zırhsız şampiyon üretir.
3. **`BÜYÜME + BULAŞMA` → DEV SALGIN:** Zırhı çatlayan dev av patladığında hastalığı odanın yarısına yayar.
4. **`TEKRAR + MIKNATIS` → HAYALET GİRDABI:** Gölge kopyalar doğduğu an doğrudan bıçağına çekilip ikinci yuva takviyesini kesintisiz besler.
5. **`YUVARLA + RAY` → BOWLİNG KULVARI:** Rayda sıraya dizilmiş avlar tek bir panik topuyla baştan sona devrilir.
6. **`BÜYÜME + KAVGA` → KAİJU ÇÖKÜŞÜ:** Şişmiş iki çekirdek devi arenanın yarısını kaplayan bir kavgaya tutuşur; kazanan 4x İMZA bırakır.
7. **`TEKRAR + KAVGA` → ÖLÜMSÜZ RÖVANŞ:** Kavgayı kaybeden sürücü zırhsız hayalet olarak geri dönüp kazananın zırhını da soyar.
8. **`MIKNATIS + BULAŞMA` → KARANTİNA TOPAĞI:** Bütün sürücüler tek noktaya toplanıp aynı anda zırh-eriten enfeksiyonu paylaşır.

---

## 3. Buldok'un Yeni Katlar İçin 60 Kısa Lafı (`w3_lines.gd` Sesinde)

[w3_lines.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/w3_lines.gd) biçimine birebir uygundur: `s|` köşeden konuşan salak hâli (oyunu durdurmaz), `l|` **LOCK IN** hâli (oyun durur, keskin, ciddi, tek/iki kısa cümle). [lore.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/lore.md) yasak listesine (`Akraba`, `Aile Grubu`, `kasa içi`) kesinlikle girilmez.

### 3A. Salak Hâli — 40 Kısa Laf (`s|`)

1. `[kapi_galeri]` `s|Kapı %3'ten %100'e atladı! Yükleme çubuğu yalan söylüyormuş, ben hep diyordum.`
2. `[galeri]` `s|C:\Resimlerim! Her tabloda altı parmak var. Bende dört pati var, acaba hangimiz bozuk?`
3. `[galeri_av]` `s|Şu portre az önce bana göz kırptı. Üçüncü gözüyle. Kes şunu, midem bulanıyor.`
4. `[kural_miknatis]` `s|MIKNATIS kuralı! Metali çeker, parayı çeker, az önce benim tasmayı da çekti. Bırak lan!`
5. `[tezgah_cerceve]` `s|Altın çerçeve astın! İçinden geçen av donup sanat oluyor. Ben de geçeyim mi? Hayır, sanat ağır.`
6. `[tezgah_parmak]` `s|Yedinci parmak çıktı! Matematik hocası görse ağlardı. Ben parmak sayamıyorum, burnumla dürtüyorum.`
7. `[kapi_tuval]` `s|Öbür odanın arka planı dama tahtası. Satranç mı oynayacağız? Ben atı yiyorum genelde.`
8. `[tuval]` `s|Boş Tuval! Yerde yerçekimi yok, tavanda da yok. Düşemiyorum ama yine de başım döndü.`
9. `[kural_yercekimsiz]` `s|YERÇEKİMİ YOK! Büyüteç havada yüzüyor! ŞİMDİ NASIL TERS TUTACAĞIM? Neyse, her yön ters.`
10. `[tuval_sekme]` `s|Vurduğun eskiz dört duvardan sekti! Bilardo bu! Masanın deliklerini kim yedi?`
11. `[tezgah_kova]` `s|Havada boya kovası patlattın! Üstüm camgöbeği oldu. Güzel renk, tadı biraz ekşi.`
12. `[kart_secimkutusu]` `s|Mavi kutu çizip hepsini içine aldın! Masaüstünde canı sıkılınca bunu yapan çocuk gibisin.`
13. `[kart_silgi]` `s|Zeminde şeffaf delik açtın! Orada hiçbir şey yok. Hiçbir şeye basınca düşülür mü? Bakma bana, bilmiyorum.`
14. `[kart_panogecmis]` `s|İki kuralı birden cebinde taşıyorsun! Ben bir kemiği bile gömdüğüm yeri unutuyorum.`
15. `[kart_kopya_takas]` `s|Kopyanla yer değiştirdin! Hanginiz gerçek? İkinizi de kokladım, ikiniz de eski plastik kokuyorsunuz.`
16. `[kart_geri_yukle]` `s|Bütün puanları geri aldın! Veresiye defteri sıfırlandı. Esnaf çok kızacak, bana ne.`
17. `[kapi_bant]` `s|Aşağıdan tıkır tıkır makine sesi geliyor. Ya fabrika var ya da biri sabaha kadar güncelleme kuruyor.`
18. `[bant]` `s|Güncelleme Bandı! Hepsi 'Şimdi Yeniden Başlat' diyor. Ben '15 dk ertele' dedim, dört yıl oldu.`
19. `[kural_ray]` `s|RAY kuralı! Avlar sıraya girip kendiliğinden bıçağına geliyor. Sonunda terbiyeli bir klasör!`
20. `[tezgah_beta]` `s|Beta kanalı açtın! Paketin üstünde 'denenmedi' yazıyor. En lezzetli yemekler de denenmemiş olandır.`
21. `[kart_raymakas]` `s|Rayı tersine çevirdin! Tren geri geri geliyor! Makinist uyuyor mu? Biri havlasın!`
22. `[kart_gorevyon]` `s|Av grileşti, 'YANIT VERMİYOR' yazıyor! Kulağına bağırdım, yine vermedi. Kapat gitsin.`
23. `[kapi_cakisma]` `s|Bu kapının arkasından kavga sesi geliyor. İki program aynı sandalyeye oturmaya çalışmış.`
24. `[cakisma]` `s|Çakışma Arenası! Biri öbürüne 'DLL eksik' diye vurdu, öbürü 'izin yok' diye tekme attı. Çekirdek getir!`
25. `[kural_kavga]` `s|KAVGA kuralı! Sen vurma, bırak birbirini dövsünler. Kazanan şişince yersin. Yani kesersin.`
26. `[kart_kavgabahis]` `s|Kavgada taraf tuttun! Favorin kaybederse sana koşuyormuş. Ben hep kazananı tutarım, maçtan sonra.`
27. `[kart_hata_primi]` `s|'Hata Raporu Gönder' düştü! Kimse okumuyor ama kesince para çıkıyormuş. Güzel sistem.`
28. `[kart_kucult]` `s|Koca odayı görev çubuğuna küçülttün! İçeridekiler sığıştı mı? Sesleri ince ince geliyor!`
29. `[bicimlendir]` `s|BİÇİMLENDİR düğmesi! Bütün katı silip daha güçlü başlıyorsun. Ben de hafızamı biçimlendirdim. ...Sen kimsin?`
30. `[kart_kurtarma]` `s|Bir odayı yedek disk yaptın! Akıllıca. Ben de bir kemiği masaüstüne yedekledim, kimse bulamasın diye adını 'ÖDEV' koydum.`
31. `[kapi_sistem]` `s|C:\Sistem! Uyarı yazıyor: 'Burayı silersen bilgisayar açılmaz.' Ben okuma bilmiyorum, devam edelim!`
32. `[sistem]` `s|Sistem32! Duvarda İKİ tane boş kural yuvası var! Aynı anda iki kural yapıştırırsan bilgisayar... ne olur? Dene bakalım!`
33. `[cift_kural]` `s|İKİ KURAL BİRDEN ÇALIŞIYOR! Top havada uçuyor, havadaki kavga ediyor, kavga eden şişiyor! Gözlerim ayrı yere bakmaya başladı! Zaten öyleydi!`
34. `[tezgah_guvenli]` `s|Güvenli Mod şalteri! Kapatınca düşmanlar taş gibi oluyor ama para yağıyor. Ben Güvenli Mod'u severim, yastık yumuşak.`
35. `[parkur_kat3]` `s|Bu parkurda kanca var! Kendini havaya çekiyorsun. Ben ipi görünce çiğniyorum, o yüzden girmedim.`
36. `[parkur_kat4]` `s|Bant parkurunda kayarak gidiyorsun! Bacaklarım yetişmedi, karnımın üstünde kaydım. Göbeğim parladı.`
37. `[final_giris_s]` `s|Şu karşıdaki sana çok benziyor! Pelerini daha parlak ama. ...Dur, ellerinde ALTI parmak var! Ucuz taklit!`
38. `[final_kaybetti]` `s|Seni yine kaldırdım! O sahte kopya senin hamleni taklit ediyor ama ritmi bozuk. Parlayınca kes, ben arkadan alkışlarım.`
39. `[karisim_40]` `s|Kırk karışım buldun! Defter şişti, kapanmıyor. Üstüne oturdum, şimdi de ben kalkamıyorum.`
40. `[idle_derin]` `s|Burada Wi-Fi yok, güneş yok, kemik yok. Bir tek senin çizimlerin var. Altı bacaklı kedi bile daha mantıklıydı.`

### 3B. LOCK IN Hâli — 20 Kısa Laf (`l|`)

41. `[kapi_galeri_l]` `l|C:\Resimlerim açıldı. İçerisi senin çizimlerinin parçalarıyla dolu.`
42. `[galeri_l]` `l|Ellerine bak. Sana benzemeye çalışmışlar ama parmak saymayı bile becerememişler.`
43. `[tuval_l]` `l|Burası kimsenin dokunmadığı son boş katman. İlk çizgiyi bıçağınla sen at.`
44. `[tuval_koku]` `l|Dur. Bu boyanın kokusu senin eski defterinden geliyor.`
45. `[kural_miknatis_l]` `l|Kaçmaları bitti. Bundan sonra av sana gelecek.`
46. `[kural_yercekimsiz_l]` `l|Yer yok, sığınak yok. Duvarları silah olarak kullan.`
47. `[kapi_bant_l]` `l|C:\Program Dosyaları. Burası sistemin dişlisi; durursan öğütülürsün.`
48. `[bant_l]` `l|Hat akıyor. Ritimden şaşma, sırayı kırma.`
49. `[cakisma_l]` `l|Bırak birbirlerini yesinler. Ayakta kalan en ağır ganimeti taşır.`
50. `[bicimlendir_l]` `l|Her şeyi sil, izini bırak. Temiz diskte bıçak iki kat hızlı gider.`
51. `[kapi_sistem_l]` `l|C:\Sistem. Yönetici izni yok, merhamet yok. En dibe geldik.`
52. `[sistem_l]` `l|İki yuva. İki kural. Sistemin kendi kanunlarını birbirine kırdır.`
53. `[cift_kural_l]` `l|Çift kural kilitlendi. Çekirdek zırhı artık seni tutamaz.`
54. `[boss_kapi]` `l|Kapının arkasındaki koku artık şüphe değil. Senin elinden çıkan her çizgi orada.`
55. `[final_boss_1]` `l|SEN - Kopya (2) SON. Senin emeğinden kesilip yapıştırılmış bir kabuk.`
56. `[final_boss_2]` `l|Kopyaladığın kuralı senden çalmaya çalışacak. Simgesi parladığı an elini kır.`
57. `[final_ofke]` `l|İkinci aşama. Sahte imza çatladı; şimdi gerçek olan ayakta kalır.`
58. `[final_son_darbe]` `l|Tek vuruş kaldı, Disket. Kendi imzanı geri al.`
59. `[final_zafer]` `l|Kopya silindi. Artık bu bilgisayarda senden yalnız bir tane var.`
60. `[karisim_tam]` `l|Bütün karışımlar tamamlandı. Bu sistemin bilmediği tek bir iz bırakmadın.`

---

## 4. Fiyat Eğrisi Denetimi (90 Saniye Kuralı)

### 4A. Varsayımlar ve Hesap Modeli

Her yeni oda kendi para birimini (`piksel`, `boya`, `yama`, `hata`, `imza`) **0'dan** başlattığı için, oyuncunun 90 saniyeden uzun hiçbir şey alamama riski iki yerde doğar: **(1) yeni odaya ilk girişte**, **(2) odanın son pahalı seviyelerinde**. Hesap [build_world3.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/build_world3.py), [w3_rules.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/w3_rules.gd) ve [w3_tracks.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/w3_tracks.gd) kurallarına göre yapılmıştır:

- **Toplamalı Çarpan Kuralı:** [world3_tasarim.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/world3_tasarim.md) gereği çarpanlar birbirini çarpmaz, toplanır:
  $$\text{Gelir/sn} = \left(\text{av/sn}_{\text{aktif}} \cdot (1 + \Delta_{\text{hız}}) + \text{av/sn}_{\text{yavru}}\right) \cdot M_{\text{küresel}} \cdot \left(1 + \Delta_{\text{gelir}} + B_{\text{kural}}\right) + G_{\text{parkur}}$$
- **Zorunlu Başlangıç Çarpanı ($M_{\text{küresel}}$):** Kat 3'ün kilidi Boss 1 (`ÜCRETSİZ_FULL_KURULUM.EXE`) zaferidir; [w3_lines.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/w3_lines.gd) gereği bu zafer kalıcı **YÖNETİCİ İZNİ (2x gelir)** verir. Normal oyuncuda Kat 1–2 kartlarıyla (`klasor`, `parlak`, `altin_yol`) $M_{\text{küresel}}$ `2,6x → 4,2x` bandındadır; en sert stres testinde bile $M_{\text{küresel}} = 2,0$ sabit alınmıştır.
- **Dürüst Etki Muhasebesi:** Saf mekanik/konfor/Boss kartları (`panogecmis`, `kopya_takas`, `geri_yukle`, `kurtarma_diski`, `boss_ayna`) doğrudan para çarpanına **`0,00`** ekler — böylece bekleme süresi yapay olarak düşürülmez.
- **Alım Kuralı:** "90 saniye boyunca hiçbir şey alamama" tanımı, o an cüzdandan alınabilir **en ucuz geçerli kaleme** (önkoşulu açılmış) ulaşma süresidir: $\Delta t = \max(0, \text{Fiyat}_{\min} - \text{Cüzdan}) / (\text{Gelir/sn})$.
- **Kapsam Sınırı:** World 3 aktif av + pasif yan oda oyunudur; oyuncunun yeni girdiği aktif odada elini klavyeden tamamen çekip tek yavruyla AFK beklemesi fiyat duvarı değil, aktif mekaniği oynamama durumudur.

### 4B. İlk Taslakta Yakalanan 90 Saniye İhlali ve Düzeltme

İlk fiyat taslağında yapılan stres testinde **tek bir gerçek >90 sn ihlali** yakalandı:
- **Sorun:** `cakisma` (`hata`) odasında yalnızca 5 ağaç kartı varken `cakisma_log` 10. seviye (`38 × 1,44^9 = 1.012 HATA`), kuralsız-parkursuz-yavrusuz stres testinde `9,12 HATA/sn` gelirle **`110,9 saniye`** bekletiyordu.
- **Düzeltme:**
  1. `kucult` kartı `yama` yerine `hata` parasına çekildi (kart dağılımı `9 / 9 / 7 / 6 / 5` olarak dengelendi).
  2. [RAPOR.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/RAPOR.md) 10+ seviye kuralı (`x1,35–1,45`) doğrultusunda 10 seviyelik oda tezgâhlarının artış çarpanları `x1,40–1,42` bandına indirildi (`cakisma_log` `36 × 1,40^9 = 744 HATA`).
  3. Sonuç: En sert stres testinde `cakisma_log` 10. seviye **`110,9 sn → 76,9 sn`**'ye indi.

### 4C. Düzeltilmiş Fiyatların Üç Senaryolu Denetim Tablosu

**Senaryo 1 — Normal Oyuncu** (`0,55 av/sn`, 60. sn'de 1 kural, 110. sn'den itibaren 1–2 parkur kopyası, yavru + merdiven + kapı dahil, $M_{\text{küresel}}: 2,6 \rightarrow 4,2$):

| Oda (Para) | Toplam Alım | İlk Alım Süresi | Sonraki Kapı Bekleme | En Uzun Bekleme (Kalem / Fiyat / Gelir) | Oda Süresi | >90 sn? |
|---|---:|---:|---:|---|---:|:---:|
| `galeri` (`piksel`) | 47 | `15,4 sn` (`galeri_cerceve`, 22) | `10,8 sn` (`kapi_tuval`, 360) | **`23,2 sn`** (`galeri_yavru` svy 4 / 1.040 / `44,84/sn`) | `8,1 dk` | **Hayır (0)** |
| `tuval` (`boya`) | 45 | `16,3 sn` (`tuval_kova`, 26) | `12,7 sn` (`kapi_bant`, 480) | **`24,2 sn`** (`tuval_yavru` svy 4 / 1.200 / `49,59/sn`) | `8,1 dk` | **Hayır (0)** |
| `bant` (`yama`) | 47 | `17,0 sn` (`bant_ertele`, 30) | `12,8 sn` (`kapi_cakisma`, 640) | **`22,9 sn`** (`bant_yavru` svy 4 / 1.400 / `61,22/sn`) | `7,5 dk` | **Hayır (0)** |
| `cakisma` (`hata`) | 42 | `17,2 sn` (`cakisma_ring`, 34) | `16,8 sn` (`kapi_sistem`, 850) | **`31,6 sn`** (`cakisma_yavru` svy 4 / 1.600 / `50,58/sn`) | `8,4 dk` | **Hayır (0)** |
| `sistem` (`imza`) | 46 | `17,3 sn` (`sistem_kopru`, 40) | Final Boss | **`23,0 sn`** (`sistem_yavru` svy 4 / 1.920 / `83,37/sn`) | `7,0 dk` | **Hayır (0)** |

*Toplam Kat 3–5 normal temposu ≈ **39,1 dakika** + Final Boss (Kat 1–2'nin 4 odada 20–30 dakikalık hedef temposuyla birebir orantılı).*

**Senaryo 2 — Sıkı Test: Yalnızca 51 Yeni Geliştirme** (basamak/yavru ara alımları yok, parkur yok, yalnızca 1 kural, `0,55 av/sn`, $M_{\text{küresel}}: 2,4 \rightarrow 3,8$):

| Oda (Para) | Yeni Seviye | İlk Alım | En Uzun Bekleme (Kalem / Fiyat / Gelir) | >90 sn? |
|---|---:|---:|---|:---:|
| `galeri` (`piksel`) | 33 | `16,7 sn` | **`33,8 sn`** (`altin_kopru` svy 4 / 711 / `21,04/sn`) | **Hayır (0)** |
| `tuval` (`boya`) | 31 | `17,5 sn` | **`30,7 sn`** (`tuval_palet` svy 10 / 704 / `22,96/sn`) | **Hayır (0)** |
| `bant` (`yama`) | 32 | `18,2 sn` | **`30,6 sn`** (`derin_kablo` svy 5 / 1.038 / `33,89/sn`) | **Hayır (0)** |
| `cakisma` (`hata`) | 27 | `18,7 sn` | **`33,8 sn`** (`cakisma_log` svy 10 / 744 / `21,98/sn`) | **Hayır (0)** |
| `sistem` (`imza`) | 32 | `19,1 sn` | **`23,9 sn`** (`imza_mirasi` svy 5 / 1.038 / `43,43/sn`) | **Hayır (0)** |

**Senaryo 3 — En Sert Stres Testi** (Yalnızca 51 yeni geliştirme, **KURAL YOK, PARKUR YOK, YAVRU YOK**, yavaş avcı `0,45 av/sn`, sabit $M_{\text{küresel}} = 2,0$):

| Oda (Para) | İlk Alım (`0,90 para/sn` taban) | En Uzun Bekleme (Kalem / Fiyat / Gelir) | 90 sn Sınırına Mesafe | >90 sn? |
|---|---:|---|---:|:---:|
| `galeri` (`piksel`) | `24,4 sn` (`22 / 0,90`) | **`55,6 sn`** (`altin_kopru` svy 4 / 711 / `12,79/sn`) | `-34,4 sn` | **Hayır (0)** |
| `tuval` (`boya`) | `28,9 sn` (`26 / 0,90`) | **`57,0 sn`** (`tuval_palet` svy 10 / 704 / `12,35/sn`) | `-33,0 sn` | **Hayır (0)** |
| `bant` (`yama`) | `33,3 sn` (`30 / 0,90`) | **`63,4 sn`** (`derin_kablo` svy 5 / 1.038 / `16,38/sn`) | `-26,6 sn` | **Hayır (0)** |
| `cakisma` (`hata`) | `37,8 sn` (`34 / 0,90`) | **`76,9 sn`** (`cakisma_log` svy 10 / 744 / `9,68/sn`) | `-13,1 sn` | **Hayır (0)** |
| `sistem` (`imza`) | `44,4 sn` (`40 / 0,90`) | **`67,1 sn`** (`imza_mirasi` svy 5 / 1.038 / `15,46/sn`) | `-22,9 sn` | **Hayır (0)** |

- **Kat 2 → Kat 3 Geçiş Kontrolü (`galeri` kapısı = `450 DİŞ`):** `zip` odasında son 8. basamak tek başına `30 × 1,36^7 = 257 DİŞ` tuttuğu ve Boss 1 sonrasında tüm gelir 2x olduğu için oyuncunun `DİŞ` geliri `15–35 DİŞ/sn` aralığındadır; `450 DİŞ` kapı bedeli **13–30 saniye** sürer.
- **Sonuç:** Normal oyunda maksimum bekleme **31,6 sn**, kuralsız-parkursuz-yavrusuz en sert stres testinde bile **76,9 sn**'dir. **Hiçbir odada 90 saniyeyi aşan ölü bölge yoktur.**

---

## 5. Sert Öz Eleştiri, Çöpe Atılanlar ve Kalan Gerçek Riskler

### Çöpe Atılan Sıradan veya Tekrar Taslaklar
1. **`ek_ram2` ("DDR2 Çıkma RAM") atıldı:** Mevcut `ram` kartının "+1 yuva" etkisini kopyalıyordu; yerine Sistem32'de yuva sırasının mekanik rolünü ters çeviren `kural_sira` (*Öncelik Sırası*) kondu.
2. **4 yeni kural için düz "+%25 güç" kartları atıldı:** Eski `cig`/`sinirsiz`/`yanki`/`salgin` şablonunu tekrarlamak yerine, her yeni kurala oynanışı kıran aktif kart yazıldı (`kutup`, `tavanyuru`, `raymakas`, `kavgabahis`).
3. **`kopya_kopru` ("Kafa Sekmesi") atıldı:** [w3_lines.gd](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/w3_lines.gd) içindeki `kopya_kafa` satırından kopya kafasına basıp zıplamanın temel oyunda zaten var olduğu fark edilince kart çöpe atıldı; yerine [RAPOR.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/RAPOR.md)'deki en büyük oyuncu talebi olan `geri_yukle` (*Geri Yükleme Noktası* — ücretsiz ağaç iadesi ve 2 kayıtlı dizilim) eklendi.
4. **`fener_tarama` atıldı:** Eski `parlak` kartının süslü hâliydi ve gizli bir "+%45 ödül" sayı kartına benziyordu; yerine odayı görev çubuğuna indirip giriş-çıkış karşılığında pasif santrale çeviren `kucult` (*Görev Çubuğuna Küçült*) kondu.
5. **İki karışım adı ("BULUT DEPOLAMA", "BULUT GÜNCELLEMESİ") atıldı:** [lore.md](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/lore.md) notundaki "bulut" yasağına yaklaşıp tekrar düşmemek için `TAVAN OTLAĞI` ve `HAVADAN YAMA (OTA)` ile değiştirildi.

### Hâlâ Dikkat İsteyen 4 Gerçek Tasarım Riski
1. **Ağaç Sıkışıklığı (63 Düğüm):** [build_world3.py](file:///C:/Users/HP/AppData/Local/Temp/claude/s/177061125585/scratchpad/agy2/build_world3.py) `layout()` 63 kartı hatasız yerleştirse de `r = 112 * (depth + 1)` yarıçapı 7–8 derinlikte haritayı çok genişletir; ağaç ekranında yakınlaştırma/uzaklaştırma veya kat sekmeleri (Kat 1–2 / Kat 3–5 odak düğmesi) gerekecektir.
2. **İki-Yuvalı `sistem` Odasında Görsel Karmaşa:** `YUVARLA + YERÇEKİMİ YOK` veya `TEKRAR + KAVGA` aynı anda çalıştığında parçacık sayısı okunurluğu bozabilir; ikinci yuvadaki kuralın görsel efekt bütçesi %50 kısılmalı, iki kuralın rengi arka plan tint'ini çamurlaştırmak yerine pencere çerçevesini iki yarıya bölerek göstermelidir.
3. **`ctrlz_vurus` + `yedek` İstismarı:** Para dökülmesi yokken oyuncu hasar yiyip `0,5 sn` penceresiyle sürekli 3x şok dalgası basabilir; `ctrlz_vurus` için 2,5 saniyelik iç soğuma (cooldown) zorunlu tutulmalıdır.
4. **`saltokunur` Mühür Tuzağı:** Bir oyuncu yanlışlıkla zayıf bir kuralı mühürleyip pişman olursa sıkışmaması için, mühürleme öncesi 1 saniyelik "basılı tutarak onayla" kilidi ve "BİÇİMLENDİR'e kadar sökülemez" uyarısı şarttır (ayrıca `geri_yukle` ile kart iade edildiğinde mührün açılmaması, sadece biçimlendirmeyle açılması gerekir ki sınırsız mühür sömürüsü oluşmasın).
