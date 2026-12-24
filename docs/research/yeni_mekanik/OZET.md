# Yeni mekanikler: neye baktık, ne uydurduk

Ayrıntılı ham tarama yanındaki iki dosyadadır: `clicker_taramasi.md`, `kule_savunma_taramasi.md` (İngilizce, kaynak bağlantılı, 24.12.2026). "Bulunamadı" sözü bu taramada bulunamadı demektir, hiç yoktur demek değildir.

## World 1: KES-YAPIŞTIR
**Piyasada ne var:** Popüler clicker'lar ya tek düğmeye tıklatır ya da imleci gezdirtir (Nodebuster ve ardından gelenler). Gezdirme bileği yormaz ama en sık şikâyet "elimi daire çiziyorum, karar vermiyorum" olmuş.

**Bizim uydurduğumuz:** Kırılan şeyden bir YARIM düşer. İmleçle üstünden geçince ele yapışır, başka bir yarıma değince ŞLAK diye birleşir. Üst yarı nasıl vuracağını, alt yarı nasıl yürüyeceğini, ikisi birden adını belirler. Aynı şeyin iki gerçek yarısı ORİJİNAL olur. Gezdirme hareketi artık bir karardır: hangi yarım hangisine?

**Hikâyeyle bağı:** Yapay zekâ slopu tam olarak budur, birinin emeğini kesip başkasınınkine yapıştırmak. Oyuncu da açılış filminde böyle doğar.

**Uyarı:** "Masaüstünü böcekler bastı" teması başka oyunlarda da var (DESKTOP BUG KILLER, Kasım 2026). Kimliği tema değil bu mekanik taşımalı; fragman ve ilk dakika birleşmeyi göstermeli.

## World 2: BULUTA ÇIKAN KULE
**Piyasada ne var:** Yol + soket + kule düzeni herkeste aynı. Tek kule dikip savunma fikri de alınmış durumda: Salvo Spire (Mart 2027'de çıkacak), The Tower Must Fall (Kasım 2026), Oaken Tower. Onlarda katlar birbirini tetiklemiyor.

**Bizim uydurduğumuz:** PROMPT. Kulenin altından giren, kat kat tırmanıp büyüyen, her katı sırayla çalıştıran ve tepede oyuncunun ateşlediği bir nabız. Taramada bulunmayan parçalar:
1. Oyuncunun yolladığı, kuleyi görünür biçimde tırmanan nabız.
2. Kombo sırası ile ısırılma sırasının aynı liste olması: en iyi kombo dizilişi, en sağlam dizilişle çatışır.
3. Dövüşün ortasında kat kaybedince kombonun değişmesi.
4. Kuleyi bilerek düşmanın üstüne devirmek.

**Uyarı:** Oyun "kutu diz, yıkılsın" diye tanıtılırsa The Tower Must Fall'a benzer. Önce tırmanan ve büyüyen sayı gösterilmeli. "Totem" kelimesi kullanılmamalı (Totem Topple 2-4/10 almış, TOTEMYTH yeni çıktı).

## Taramadan alınıp uygulanan kurallar
| Kural | Nerede |
|---|---|
| Karar olmayan gezdirme sıkar | Yarım seçimi (World 1), kat sırası (World 2) |
| Sonsuz çarpan her şeyi bozar | Destek katları üst üste binmez, en güçlüsü sayılır (`GANG`, `MOST_AGAIN`) |
| Fizik kazananı belirlemesin | Kule sallanması yalnız görüntüdür |
| Yıkım turu değil katı götürsün | Isırılan kat kırılır, üstü bir kat iner |
| Büyük devrilme oyuncunun düğmesi olsun | DEVRİL [Q] |
| Parça koymadan önce sonucu göster | Kat eldeyken "güç 23 > 39" yazar |
| Her turdan sonra alınacak bir şey olsun | Kaybedince de Hurda kalır; simülasyon her turda kart alımını sayar |
