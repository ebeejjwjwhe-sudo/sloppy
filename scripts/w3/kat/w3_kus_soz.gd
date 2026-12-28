extends RefCounted
## BENSİZ OYNAYIN'ın lafları. Üç form üç ruh hali: alıngan çocuk, işini ciddiye alan kurye, kibirli gece efendisi.
## Her formda olmayan söz ALL'dan gelir. Öfke ya da saygı ağır basınca "saldiri" yerine "kizgin" / "agabey" okunur.

const SONG := "BÜTÜN GÜN OYNASAM DOYMAM"
const BAITS: Array[String] = ["Kılıcı ters tutuyorsun galiba.", "Bunu telefondan geçmiştim ben.", "Zor mu geldi? Kolay moddasın.", "Ben izleyince daha iyi oynuyorsun sanki. Yok.", "Kuşa mı yeniliyorsun? KUŞA?", "Kalp ikonlarını süs mü sandın?", "Bir de sesini açıp oyna istersen.", "Dur dur kaydediyorum, komik oldu."]
const ALL := {
	"minik": ["Ben de oynayabilir miyim?", "Yanına geliyorum. Kaçma, tamam mı?"],
	"bensiz": ["TAMAM. BENSİZ OYNAYIN. TAMAM."],
	"sevindi": ["Oynadık! Gördün mü, oynadık!", "Bu sayılır. Bu kesin sayılır."],
	"ruya": ["Şu an aklımda biri var. Bekle.", "Kılıcını temizliyordur şimdi..."],
	"ruyabitti": ["...Neredeydik? Ha. Kavga."],
	"kiz": ["NE YAPTIĞINI SANIYORSUN SEN?!", "ONA DOKUNDUN. ONA. DOKUNDUN."],
	"tilki": ["Tilkilerim. Sakın birine vurma."],
	"tilkivur": ["ONA VURDUN!", "O DAHA YAVRUYDU!", "BUNU DEFTERE YAZDIM!"],
	"saygi": ["En azından biraz akıllısın.", "Vurmadın. Aferin evlat, öğreniyorsun."],
	"kizgin": ["DAHA HIZLIYIM. SEBEBİ SENSİN.", "TİLKİLER SANA SELAM SÖYLEDİ.", "UNUTMADIM."],
	"agabey": ["Omzunu düşür. Kılıç koldan değil, belden.", "Fena değil. Ben senin yaşındayken yumurtaydım.", "Şimdi bunu karşıla bakalım, evlat."],
	"uyku": ["Bu şarkı... beş dakika..."],
	"kedi": ["Ay. Kulağım. ...Güzelmiş."],
	"tutmadi": ["Az kaldı! Bir daha!", "Makine bozuk bence."],
	"jackpot": ["TUTTU! MÜZİĞİ AÇ!"],
	"sonpara": ["Dur! Cebimde son bir jeton var!"],
	"tukenmezyedi": ["Tükenmez! Bana mı çizdin?!"],
	"vurma": ["Vur. Alıştım.", "Oyun bitti zaten."],
	"kal": ["...Bir el daha oynar mıyız?"],
	"oyna": ["Sen ebesin!"],
	"gece": ["Çağırdın. Beni oyuna çağırdın."],
	"arama": ["Alo, BIG YAHU? Biri bizi oyuna almıyor.", "BIG YAHU! Aynı adres. Evet, yine."],
	"yahu": ["BIG YAHU'DAN ÖĞRENDİM BUNU!", "Yıldız çizmeyi biliyorum. Kafana."],
	"bakis": ["GÖZÜMÜN İÇİNE BAK."],
	"tutulma": ["Işığı kapattım. Ben görüyorum."],
	"hidoi": ["HİDOİ NAAA!"],
	"busenin": ["Bu senin! Bu da senin! Al, hepsi senin!"],
}
const LINES: Array[Dictionary] = [
	{
		"basla": ["Oyun mu oynuyorsunuz? Beni çağırmadınız."],
		"saldiri": ["Ben de oynuyorum işte!", "Kural koydum: ben kazanıyorum.", "Say bakalım, kaç tüyüm var?", "Bu benim çatım. Sen misafirsin.", "Mızıkçılık yapma!"],
		"vurdu": ["Dokundum! Ebesin!", "Ha! Bir sıfır!"],
		"sersem": ["Başım dönüyor. Mola. MOLA!"],
		"form": ["Tamam. Büyüyorum o zaman."],
	},
	{
		"basla": ["Artık işim var. Sana bir teslimat."],
		"saldiri": ["İmza at, darbe al.", "Yağmur, kar, sen... hiçbiri beni durduramaz.", "Geç kaldım. Senin yüzünden.", "Paketin hasarlı. Sen de olacaksın.", "Çocukken çatıda tek oynardım. Ne güzelmiş."],
		"vurdu": ["Teslim edildi.", "Kapıya bıraktım."],
		"sersem": ["Mesaim... bitti mi?"],
		"form": ["Mesai bitti. Gece vardiyası başlıyor."],
	},
	{
		"basla": ["Diz çök. Gece benim oyun alanım."],
		"saldiri": ["Bin gece bekledim. Kimse kapıyı çalmadı.", "Tacımı kendim aldım. Hediye eden olmadı.", "Koş. Koşanları izlemek eskiden hobimdi.", "Bu kadar yaklaşan son kişi de gitmişti.", "Oyun mu? Ben oyunu geçtim. Yalan."],
		"vurdu": ["Eğildin. Güzel.", "Gece ısırır."],
		"sersem": ["Mumlarım... söndü mü?"],
		"form": ["..."],
		"son": ["Herkes gitti mi? Yine mi?"],
	},
]


static func pick(kind: String, page: int, anger := 0, respect := 0) -> String:
	if kind == "saldiri" and randf() < 0.55:
		if anger >= 2 and anger > respect:
			kind = "kizgin"
		elif respect >= 1 and respect > anger:
			kind = "agabey"
	var list: Array = LINES[page].get(kind, ALL.get(kind, ["..."]))
	return list[randi() % list.size()]


static func bait() -> String:
	return BAITS[randi() % BAITS.size()]
