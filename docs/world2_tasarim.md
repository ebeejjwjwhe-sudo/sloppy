# World 2: Çip Hurdalığı

## Hikâye
Oyuncu önceki hayatında her şeyi elle çizen, hiç beğeni alamayan biriydi; slop'lar milyonları toplarken o sıfırda kaldı. Bir gece SLOP kamyonu çarptı ve slop'ların dünyasında 1.44 MB'lık bir **Disket** olarak doğdu. Yemini: en iyi slop olmak, sonra da öbürlerinin kökünü kazımak. (Film: `dogus`, World 1'in ilk konuşmasında ve World 2 girişinde oynar.)

World 1'in son Boss'u AGI kapanırken "bütün slop'ları çağır" yazdı. World 2, kamyonun geldiği yerdir: atılan donanımın uyandığı hurdalık. Yolun sonunda Disket durur. Son düşman **Ana Model**, kahramanın eski çizimleriyle eğitilmiştir; çizimler son diyarın duvarlarında asılıdır. Bittekin'in kayıp terliği de buradadır.

## Döngü (World 1 ile aynı)
Defter (ağaç) → YENİ TUR → 10 dalga → kaybet ya da büyük slop'u sil → Hurda ile kart al → tekrar.

- **Lehim:** yalnızca tur içinde; kule takar ve seviye atlatır.
- **Hurda:** kalıcı; düşman ve dalgadan gelir, kaybedince de kalır.
- **Çip:** yalnızca Boss'tan; ağacın turkuaz kartlarını açar.
- **Sıcaklık:** can yerine geçer. Diskete ulaşan her slop ısıtır, 100 derecede mavi ekran gelir.

## Kule sınıfları
- **HURDA:** Dayı, Fan, Stajyer, Macun, Çaycı. **ÇİP:** Reply-All Botu, Yazıcı, PSU, RTX.
- Her diyar bir sınıfı sever: o kuleler +%15 hasar verir (son diyar ikisini de sever, +%10). Dükkânda yeşil ok görünür.

## 5 diyar
| # | Diyar | Yol | Sevdiği | Büyük slop | Oyunu | Göndermesi |
|---|---|---|---|---|---|---|
| 1 | Hurdalık Kapısı | tek, kıvrımlı | Hurda | Makarna Yiyen Adam | Kuleyi makarnaya dolar, tıklayınca çözülür | 2023'ün eriyen makarna videosu |
| 2 | Lehim Bataklığı | iki giriş, birleşir | Hurda | Karides Guru | Gönderi atar; gönderi durdukça zırhlıdır, tıkla kapat | "Bunu elimle yaptım" gönderileri |
| 3 | Çip Şehri | iki yandan | Çip | Unutan Küp | Dünyayı unutup ileri ışınlanır | Yapay zekânın ürettiği küp dünyası oyunu |
| 4 | GPU Çölü | uzun zikzak + kestirme | Çip | Vayb Kodcu | Ajan sürüsü çağırır | 3 saatte kodlanan uçuş oyunu |
| 5 | Ana Model'in Tapınağı | üç giriş | ikisi | Ana Model | Hepsinin huyu bir arada, canı azaldıkça eski Boss'ları üretir | Sohbet botları |

Beşincisi bitince **FAZLA MESAİ** (sonsuz dalga) açılır. Eski diyarlar tekrar oynanabilir.

## Düşmanlar
| Kimlik | Huyu | Kime zayıf |
|---|---|---|
| parmak, token, kopekbaligi | düz / kalabalık / hızlı | alan hasarı, yavaşlatma |
| yalaka | yanındakileri överek iyileştirir | önce onu vur |
| halu | ölünce 3 `kaynak`a bölünür | alan hasarı |
| kutuk | zırhlı | tek büyük vuruş |
| filtre | 5 vuruşluk kalkan | çok sayıda küçük vuruş |
| kamyon | içinden 6 slop çıkar | yolun başında sil |
| timsah | uçar, yolu izlemez | Stajyer yetişemez |

## Yerleşim neden önemli
- Kulelerin menzili kısa, yollar kıvrımlı: iki kolu birden gören soket daha değerli.
- Özel soketler: **altın** (hasar), **mavi** (hız), **mor** (menzil).
- Çaycı yalnızca yakınındaki kuleleri hızlandırır.

## Çizim nesli
Her dünya önceki dünyanın ucube çizgisini koruyup tekniğini bir adım ileri taşır. World 1 birinci nesildir: düz renkli çıkartma. World 2 ikinci nesildir: hacim, ışık yönü, ton kaydıran gölge, titrek geçiş (dither), 32x32 simge, elle dizilmiş harita dokusu. Aracı `tools/pixel_lab.py`'dir. World 3-5 bunun üstüne koymalı, geriye dönmemelidir.

## Ölçülen akış (simülasyon, x1 hız)
4 tohumda diyar başına 5-6 / 4-5 / 5 / 3-4 / 1-6 tur; toplam 19-25 tur, 63-79 dakika (hedef 20-25 tur, 65-80 dk). Bir tur 3-5 dakika. Son diyar, Çip kartları önceden alındıysa ilk denemede geçilebilir.

- Son slop indikten 9 saniye sonra, saha boşalmasa da sıradaki dalga hazırlanır. Boss dalgası beklenir.
- Son slop indikten 45 saniye sonra dalga hâlâ bitmediyse sabırları taşar: itilmez, donmaz, iyileşmez, hızlanırlar.
- Sersemleyen slop 1.1 saniye bağışıktır; yan yana yalakalar iyileştirmeyi katlamaz.

## Kural
Sayılar ve kartlar `tools/build_world2.py`, yollar ve dalgalar `tools/world2_boards.py` tablolarındadır; `.tres` dosyaları ve harita resimleri oradan üretilir, elle düzenlenmez. Denge `tools/td_check.gd` simülasyonuyla ölçülür.
