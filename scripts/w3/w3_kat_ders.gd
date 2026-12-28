class_name W3KatDers
extends RefCounted
## Buldok'un kat dersleri: makineye ilk oturuşta adım adım oynatır, [H] ile yeniden açılır (gösterimi W3KatDersUI).
## Satır: "koşul|söz". Oyuncu söyleneni yapınca adım geçer. Koşullar: tap, hold (basılı tut), alt (sağ tık), move, jump, dash, fill, digit, feat (katın sayacı artsın),
## is:<iş> (o iş bir kez olsun), oku (okuma süresi). Tezgâh ve fiş adımları bütün katlarda sona kendiliğinden eklenir.
## Göl ile Dev Madeni'nin kendi oynatan dersi vardır; onlara yalnız sondaki ortak adımlar gelir.

const LINES: Dictionary[String, Array] = {
	"gol": [],
	"maden": [],
	"parkur": [
		"oku|Bu haritadaki her nokta bir PARKUR. Bitirdiğin her parkur sana yeni bir hareket öğretir. Zıpla, atıl, uç, ben bakarım.",
		"tap|Yanıp sönen parkura TIKLA, içine gir. Yeşil kapıdan geçince süre başlar.",
	],
	"poligon": [
		"feat|Fareyle nişan al, SOL TIK. Slop'u vur, paranı al. Beyaz bayraklıya vurma, o masum. Ben de masumdum.",
		"move|[A] [D] ile kay. Durana ateş ederler, kayana da ederler ama tutturamazlar.",
		"is:sekti|Sana gelen MERMİYİ havada vur! Geri seker, atanı bulur. En güzeli bu.",
		"alt|Kalabalığa SAĞ TIK: bomba. [SHIFT] takla. [F] silah değiştirir.",
	],
	"kuzu": [
		"move|[W][A][S][D] ile KAÇ. Silahların kendi vurur, sana düşen koşmak.",
		"is:seviye|Mavi KIRINTILARI topla. Seviye dolunca kart seçersin. İki silahı Sv.3 yaparsan kaynaşır.",
	],
	"piyango": [
		"tap|Topu nereye atacağına bak, SOL TIK. Her çivi topun değerini büyütür.",
		"move|Aşağıdaki kova senin. [A] [D] ile topun altına getir. Tutarsan iki kat öder, topu da geri verir.",
		"alt|SAĞ TIK: makineyi DÜRT. Top yan yana kayar. Yasak. Yap.",
		"is:cak|Sıra gelince çivi seçtirir. Seç, tahtaya kendin çak. Tahta zamanla senin makinen olur.",
	],
	"bufe": [
		"digit|Balondaki yığına bak. En ALTTAKİNDEN başla, rakam tuşlarıyla diz.",
		"feat|Aynısı olunca müşteriye TIKLA. Köfte ocağa girer, yeşil yanınca bir daha bas. Yanarsa bana ver.",
		"fill|Tabak giderken mutfak hattındaki aletlerden geçer. Kargo gelince [F]: alet seç, hatta koy.",
	],
	"etiket": [
		"hold|Etiketin KÖŞESİNDEN tut, basılı tutup YAVAŞÇA çek. Hızlı çekersen yırtılır.",
		"feat|Koptu mu? BIRAKMA! Arkası yapışkan. Öbür etiketlere sür, yumak büyüsün.",
		"is:yumak|Yumak büyüyünce bırak, rafa gider, parasını verir. Büyük yumak çok öder.",
		"alt|Raftaki rulo dolunca SAĞ TIK: eşyanın üstüne sal, senin yerine söksün.",
	],
	"beyan": [
		"feat|BELGEYE bas. Kâğıtta ne çizilmişse yolcu O olur. Fazla kollar yere düşer.",
		"is:tak|Tepsiye düşen parçayı SÜRÜKLE, sıradaki yolcuya tak. Hem o değişir hem kâğıdı.",
		"digit|[1]-[4] ile kaşe değiştir. Yeni mürekkep alttakiyle karışır, başka bir şey olur.",
		"alt|SAĞ TIK kararı duvara asar. Aynı dertle gelene kaşe kendi basar. Memurluk bu.",
	],
	"asfalt": [
		"hold|BASILI TUT: yol önünde akordiyon gibi katlanır, arabalar üstüne yığılır.",
		"feat|BIRAK! Yol açılır, hepsi havaya uçar. Çok katlarsan uzağa uçarlar.",
		"move|Fareyle ya da [A] [D] ile şerit değiştir. Farklı renkleri birlikte katlarsan KARIŞIRLAR.",
		"alt|SAĞ TIK: korna. Ne kadar araba varsa önüne toplanır.",
	],
	"hece": [
		"hold|Avı fareyle göster, BASILI TUT. KOOOL diye bağırır, kelime ağzından uzar.",
		"feat|Kelime ava DEĞİNCE bırak. Erken bırakırsan yetişmez, geç bırakırsan nefesin biter.",
		"is:bir|Nefesin kalırsa hemen ikinci sözü söyle: iki kelime BİRLEŞİR.",
		"oku|Sırtında kelime taşıyan avları kap. KİM, NEYİ, NE YAPTI dolunca haber stüdyoda gerçekten olur.",
	],
	"gulle": [
		"hold|Köpeği tut, geriye ÇEK. Ters yöne uçacak. Benim kopyam, canı yanmaz. Benimki yanar.",
		"feat|BIRAK! Gülle gibi gider, önüne geleni kırar.",
		"is:tur|Uçarken BASILI TUT: tasma en yakın direğe dolanır. Hızlanınca bırak, savrulsun.",
		"alt|SAĞ TIK: kemik at. Köpek uçarken o yana kıvrılır.",
	],
	"ust": [
		"hold|Bir PENCEREYİ tut, sürükle, öbürünün üstüne bindir. Kesiştikleri yer CANLANIR.",
		"feat|Balondaki iki renge bak: canlı o iki pencerenin kesiştiği yeri istiyor. Götür, sevinsin.",
		"oku|Azıcık bindirirsen ŞERİT olur, çok bindirirsen GENİŞ. Balonda biçimi de çiziyor.",
		"alt|SAĞ TIK: pencereyi kopyala. Kopyayı aslının üstüne bırak, bak ne oluyor.",
	],
	"ameliyat": [
		"oku|Hastanın içi eşya dolu. Organı eline alıp onunla çalışacaksın. Eldiven yok, sorma.",
		"tap|Bir organa ÇİFT TIKLA. Artık imlecin o.",
		"feat|Eşyaların yanında BASILI TUT, güç dolsun, BIRAK. Kenardan dışarı uçsunlar.",
		"is:karisim|Elinde organ varken BAŞKA organa çift tıkla: ikisini dikersin, yeni bir alet olur.",
	],
	"korku": [
		"hold|Bir yaratığı TUT. Görüntüsü eline gelir. O da kendini görmemiş hiç.",
		"feat|Görüntüsünü yanındaki odaya BIRAK. Kendini görünce ters yöne kaçar.",
		"is:tur|En uzak kapıya koştur: ne kadar çok oda koşarsa o kadar öder. Yolda ötekilere de çarpar.",
		"alt|SAĞ TIK: flaş. Herkes bir saniye donar.",
	],
	"nakliyat": [
		"hold|Yoldaki organı TUT, kamyona TAK. Alta takarsan teker, öne takarsan far, arkaya takarsan motor olur.",
		"feat|Yüzü eksik ev geliyor! Eksiği ne ise onu kamyondan sök, yüzüne bırak. Para onun.",
		"alt|SAĞ TIK: korna. Bütün organlar çalışır, yan yana iki organ KARIŞIR.",
		"oku|Yük artınca kamyon hızlanır ama teslim ettikçe parçan azalır. Şirketin bütün derdi bu.",
	],
	"kale": [
		"hold|Kalenin bir DİREĞİNİ tut, çek. File gerilir, üstünden geçtiğin adamı yutar.",
		"feat|Direği karşı kaleye çevir, BIRAK. Kale uçar, yuttukların şut olur. GOOOL!",
		"is:dolu|Tek şutta çok adam yolla: kaleci hepsine yetişemez.",
		"alt|SAĞ TIK: düdük. Herkes kaleye koşar, ağzını aç.",
	],
	"gures": [
		"hold|Bir güreşçiyi TUT. Boşta kalan eli artık senin.",
		"is:zincir|O eli başkasına DEĞDİR, onu da yakalasın. Zincir uzar.",
		"feat|SAVUR ve BIRAK. İpin üstünden çıkan ödüyor. İp yeşil yanıyorsa tam sırası.",
		"alt|SAĞ TIK yalnız en uçtakini atar. El ele her ikili ayrı bir karışımdır.",
	],
	"muze": [
		"is:kule|Hırsız fareye koşar. Eserlere DEĞ, başına yığılsın. Müze zaten doluydu.",
		"hold|Bekçi koşuyor! SOL TIKI TUT: heykel ol. Seni eser sanır.",
		"feat|IŞIĞI YANAN KAPIYA koş, hepsini kamyonete at. Para orada.",
		"oku|Bekçi burnuna gelince don: duramaz, arkadaşına çarpar. Buna SON ANDA derler. Ben dedim.",
	],
}


static func has(id: String) -> bool:
	return LINES.has(id)


## Dersin tamamı: katın adımları, sonra ortaklar. first: oyuncunun ilk katı.
static func steps(id: String, again := false) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for line: String in LINES[id]:
		result.append({"when": line.get_slice("|", 0), "text": line.get_slice("|", 1)})
	if again and id in ["gol", "maden"]:
		for words: String in W3Kats.fact(id, "HOW"):
			result.append({"when": "oku", "text": words})
	result.append({"when": "oku", "aim": "fis", "text": "Yukarıdaki kutular GEÇİŞ FİŞİ: yedi iş var. Beşi alttaki katın yolunu açar. Biten her iş sana bir de KART seçtirir."})
	result.append({"when": "shop", "aim": "shop", "text": "Paran yetti! [w3_act] bas, TEZGÂHI aç. Parlayan kart alınır, sen basmadan hiçbir şey satılmaz."})
	return result
