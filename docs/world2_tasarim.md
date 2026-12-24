# World 2: Buluta Çıkan Kule

Klasik kule savunma değildir: yol, soket ve menzil yoktur. Ortada tek bir ucube kule vardır, oyuncu onu yarım ucubelerden yapıştırarak diker. Neden böyle olduğu: `docs/research/yeni_mekanik/OZET.md`.

## Hikâye
Oyuncunun kim olduğunu World 1'in açılış filmi anlatır (scripts/opening_film.gd); World 2 yalnızca hatırlatır. World 1'in son Boss'u AGI kapanırken "bütün slop'ları çağır" yazdı. Çağrılanların başı **Ana Model** bulutta oturur. Buluta merdiven yok, kule lazım.

**Anlatıcı: HALİS NASYON, sürüm 0.1.** Ana Model'in çöpe atılmış ilk sürümü. Alnındaki sıcaklık düğmesi kırmızıyken kendinden çok emin biçimde yanlış konuşur, düğme sıfıra inince buz keser ve doğruyu söyler. Çok dürtülürse özür yağmuru başlatır. Kısa filmi SÜRÜM NOTLARI üçüncü diyardan önce oynar. Son diyarda onunla Ana Model'in fişi aynıdır. Bittekin yalnızca en sonda, kapıyı kırarak konuk gelir ve kırk yıldır aradığı terliği bulur.

## Bir tur
Defter (ağaç) → YENİ TUR → 10 dalga → mavi ekran ya da büyük slop'u sil → Hurda ile kart al → tekrar.

1. **Vinç** her dalga başında (ve MESAİ çubuğu dolunca) üç kat getirir, biri alınır.
2. Kat kulenin istenen arasına **yapıştırılır**. Aynı iki kat yan yana gelirse birleşip seviye atlar. Kattaki yer değiştirilebilir: tıkla, sök, taşı.
3. **PROMPT** kendiliğinden (1.5 sn) ve oyuncu boş yere tıkladıkça alttan girer. Uğradığı her katta büyür (+%12) ve o katı çalıştırır. Tepedeki Disket kalan şarjı **CEVAP** olarak imlecin olduğu yere yollar.
4. Sloplar iki yandan gelir, dipte birbirinin omzuna çıkar (**yığın**), eriştikleri katı ısırır. Kırılan katın üstü aşağı çöker.
5. Dibe varan ısırık Disket'i ısıtır. 100 derecede mavi ekran.

## Sıra neden önemli
Kombo sırası ile dayanma sırası aynı listedir. Büyüten (Token, Çaycı) en altta en iyidir ama ilk ısırılan da en alttakidir. Ağır vuran en üstte en iyidir ama uçanlar oraya dalar.

- **Çeteciler** (Token, Çaycı, Parmak, Yalaka, Kütük, Filtre, Kamyon) vurmaz, prompt'u hazırlar. Aynı destek üst üste binmez, en güçlüsü sayılır: iyi kule destek yığını değil, destek-vuran dizisidir.
- Vuran kat hazır olan övgüyü ve tekrarı harcar.
- Sıranın önemi `td_check -- sira <diyar> <Hurda>` ile ölçülür (iyi sıra, rastgele sıradan ortalama 0.8-1.2 dalga ileri gider).

## Katlar (18)
Sınıflar: HURDA, ÇİP, SLOP. Slop katları, silinen düşmanların taraf değiştirmiş halidir ("düşmanını katın yap"); kendi diyarından başlayarak vince girer.

## 5 diyar
| # | Diyar | Büyük slop | Oyunu | Göndermesi |
|---|---|---|---|---|
| 1 | Hurdalık Kapısı | Makarna Yiyen Adam | Katı makarnaya dolar, prompt orada takılır, tıklayınca çözülür | 2023'ün eriyen makarna videosu |
| 2 | Lehim Bataklığı | Karides Guru | Gönderi atar; gönderi durdukça zırhlıdır, tıkla kapat | "Bunu elimle yaptım" gönderileri |
| 3 | Çip Şehri | Unutan Küp | Dünyayı unutup ileri ışınlanır | Yapay zekânın ürettiği küp dünyası oyunu |
| 4 | GPU Çölü | Vayb Kodcu | Ajan sürüsü çağırır | 3 saatte kodlanan uçuş oyunu |
| 5 | Ana Model'in Tapınağı | Ana Model | Hepsinin huyu, canı azaldıkça eski Boss'ları üretir | Sohbet botları |

Kule tırmandıkça manzara da aşağı kayar; her diyarın dibi ve tepesi ayrı çizilmiştir. Beşincisi bitince **FAZLA MESAİ** (sonsuz dalga) açılır.

## Denk katlar
Bazı iki kat üst üste gelince denk düşer (Çaycı üstüne Dayı = Çay Molası) ve prompt aradan geçerken %20 daha büyür. 14 ikili vardır, ters sıra sayılmaz. Bulunmamış olan "DENK: ???" diye görünür; ilk bulunuş Hurda verir.

## Diyar olayları
4. ve 7. dalgada 14 saniyeliğine kural değişir.

| Diyar | Olay | Ne olur |
|---|---|---|
| 1 | Hurda Yağıyor | İmleçle toplanan Hurda düşer |
| 2 | Çamur Kabardı | Sloplar yavaşlar, en alttaki kat erir ama çökmez |
| 3 | Elektrik Kesildi | Prompt kendiliğinden gelmez, elle prompt 3 kat güçlüdür |
| 4 | Kum Fırtınası | Prompt sıklaşır, Disket ısınır |
| 5 | Güncelleme Yükleniyor | Prompt 1.6 kat güçlüdür, katların yeri karışır |

## Boss numaraları
Canı yarıya inince Boss her iki hamleden birinde kuleye karşı özel numarasını yapar.

| Boss | Numara | Karşılığı |
|---|---|---|
| Makarna Yiyen Adam | Bir katı yutar | Vur, tükürsün; 9 saniyede kendisi de verir |
| Karides Guru | Yanındakilere kalkan dağıtır | Çok ve sık vur |
| Unutan Küp | Kuleyi 7 saniye ters çevirir | İki yönde de çalışan sıra kur |
| Vayb Kodcu | Elektriği 6 saniye keser | Elle tıkla, prompt 3 kat güçlü |
| Ana Model | Hepsi | Hepsi |

## Yetenekler
- **DEVRİL [Q]:** Kuleyi imlecin olduğu yana devirir, altında kalanı ezer; katlar geri dizilir.
- **HIZ AŞIRTMA:** Prompt'lar kısa süre çok hızlı akar.
- **Yakala:** Silinen slop bazen bayılıp kalır; tıklanırsa kat olarak ele gelir.

## Para
- **Hurda:** kalıcı, kaybedince de kalır. **Çip:** yalnızca Boss'tan. Tur içi para yoktur; tur içi seçim vinçtir.

## Çizim nesli
World 1 birinci nesildir: düz çıkartma. World 2 ikinci nesildir: hacim, ışık yönü, ton kaydıran gölge, dither, 32x32 simge, kat kat manzara. Aracı `tools/pixel_lab.py` ve `tools/pixel_scene.py`. World 3-5 bunun üstüne koymalı.

## Kural
Bütün sayılar `tools/build_world2.py` tablolarındadır; `resources/td/` altındaki dosyalar oradan üretilir, elle düzenlenmez. Denge `tools/td_check.gd` ile ölçülür.
