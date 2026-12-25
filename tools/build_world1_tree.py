# World 1 yetenek agacini uretir:  python tools/build_world1_tree.py
# Her satir: id | baslik | aciklama | para | fiyat | carpan | seviye | ebeveyn | etki | deger | surum
# para: b=Byte, j=JP, c=Cekirdek.  surum: kac Boss kesilince acilir (0 = bastan acik)
# Konumlar agactan otomatik hesaplanir; elle koordinat yazmaya gerek yok.
import math, os, glob, collections

ROWS = """
click_damage|6. Parmak|AI elleri cizemez. Fazla parmak = fazla hasar. (+3 hasar)|b|10|1.42|10||dmg_flat|3|0

attack_speed|TURBO Tusu|1995'ten beri ne ise yaradigini kimse bilmiyor. (+%8 hiz)|b|18|1.55|8|click_damage|attack_speed|0.08|0
hit_area|45 Numara Anne Terligi|Menzil disi diye bir sey yoktur. (+3 px vurus alani)|b|60|1.9|4|attack_speed|hit_area|3|0
roach_explode_chance|Mavi Ekran Patlamasi|Olen dusman BSOD verip patlar. (+%8 sans)|b|140|1.8|4|hit_area|bsod_chance|0.08|0
belt_area|Baba Kemeri|Terligin son formu. (+4 px vurus alani)|b|5200|2.0|3|hit_area|hit_area|4|2
double_hit|Deepfake El|O vurusu sen yapmadin, ama yaptin. (+%7 cift vurus)|b|520|1.7|5|attack_speed|double_hit|0.07|1
overclock|Overclock (Kizartma Modu)|Kasada yumurta pisiyor, sorun yok. (+%9 hiz)|b|4200|1.75|6|double_hit|attack_speed|0.09|2
finger_7|7. Parmak|AI bir tane daha ekledi. Kimse istemedi. (+8 hasar)|b|380|1.42|8|click_damage|dmg_flat|8|1
finger_27|27. Parmak|Artik el degil, tarak. (+24 hasar)|b|3300|1.45|7|finger_7|dmg_flat|24|2
finger_tensor|Parmak Tensoru|4 boyutlu el. Eldiven bulunamadi. (+70 hasar)|b|24000|1.5|6|finger_27|dmg_flat|70|3
finger_inf|Sonsuz Parmak|Model egitimi durdurulamiyor. (+200 hasar)|b|170000|1.55|5|finger_tensor|dmg_flat|200|4
prompt_engineer|Vayb Kodlama|Kodu okumadan kabul et. Sert vuruyor, sebebi bilinmiyor. (+%15 hasar)|b|450|1.5|8|finger_7|dmg_pct|0.15|1
gpu_loan|Ekran Karti Kredisi|36 ay vadeli hasar. (+%30 hasar)|b|21000|1.6|6|prompt_engineer|dmg_pct|0.30|3
crit_chance|Chat Gercek mi?|Bazen gercek. O zaman cok aciyor. (+%4 kritik)|b|45|1.55|6|click_damage|crit_chance|0.04|0
crit_damage|Unreal Prompt|'Ultra realistic, 8K, trending' (+0.30x kritik)|b|110|1.7|5|crit_chance|crit_damage|0.30|0
big_crit|Bir Dil Modeli Olarak...|Kritikler %6 sansla 4 kat vurup ozur diler.|b|3900|1.8|4|crit_damage|big_crit|0.06|2
first_strike|3 Saatte Ucus Oyunu|Tam canli hedefe +%35 hasar. Yandan ucuyor ama reklami satildi.|b|420|1.65|4|crit_chance|first_strike|0.35|1
execute|Makarna Testi|Cani %35 alti hedefe +%40 hasar. 2023'te yutamiyordu, artik cigniyor.|b|480|1.65|4|first_strike|execute|0.40|1
boss_dmg|@Boss Bi Bakar misin|Boss'a +%25 hasar. Toplantiya cagrildi.|b|360|1.7|6|crit_damage|boss_dmg|0.25|1
jp_rage_unlock|CAPS LOCK|BAGIRINCA HASAR X2, HIZ +%60, CAN AKISI YARIM. [Caps Lock]|j|1||1|click_damage|flag|1|0
jp_rage_duration|Yapiskan Caps|Tusa kola dokuldu. (+2 sn)|j|1,2,3||3|jp_rage_unlock|flag|1|0
jp_rage_power|Shift+Caps Patlamasi|Daha da BUYUK harf. (+%15 hasar, +%8 hiz)|j|2,3,4||3|jp_rage_unlock|flag|1|0
jp_rage_nova|Enter'a Yumruk|CAPS bitince butun ekrana 5 vurusluk patlama.|j|4||1|jp_rage_power|flag|1|1

storage_capacity|WinRAR|40 gunluk deneme, 27. yil. (Canta x2.2)|b|150|2.15|16|click_damage|storage|2.2|0
byte_mult|Clickbait Baslik|'BU ORB'U KIRDI, INANAMAYACAKSINIZ' (+%12 Byte)|b|40|1.55|8|storage_capacity|byte_pct|0.12|0
seo_spam|SEO Spam|En iyi orb kirma siteleri 2026 ucretsiz indir. (+%25 Byte)|b|3600|1.6|7|byte_mult|byte_pct|0.25|2
jp_winrar_omurluk|WinRAR Omurluk|Satin alan ilk insan sensin. (Tum Byte x1.25)|j|3||1|storage_capacity|byte_mult|1.25|0
bug_bounty|Bug Bounty|Dusmanlar +%30 Byte. Odeme 90 is gunu icinde.|b|75|1.6|6|byte_mult|bounty|0.30|0
xp_boost|LinkedIn Motivasyonu|'Bugun bir orb kirdim. Iste ogrendigim 7 sey.' (+%20 XP)|b|90|1.65|5|bug_bounty|xp_pct|0.20|0
slop_farm|Karides Ciftligi|31 milyon begeni, 0 karides. (+2 orb)|b|35|1.6|6|click_damage|orb_count|2|0
orb_respawn|Bir Tane Daha Uret|Begenmedim, tekrar. (Orb gelisi %14 hizli)|b|55|1.7|5|slop_farm|orb_respawn|0.14|0
orb_split_chance|Fork Bomb|:(){ :|:& };:  (+%9 bolunme sansi)|b|260|1.75|4|orb_respawn|flag|0.09|0
slop_farm_2|Icerik Fabrikasi|Gunde 400 video, 0 izleyici. (+2 orb)|b|4600|1.8|4|orb_respawn|orb_count|2|2
orb_tier_2|Cizik CD|Dis macunuyla tamir edildi. (90 HP orb, bol Byte)|b|130|1|1|slop_farm|unlock_orb|2|0
orb_tier_3|Korsan MP3|linkin_park_numb_REAL.mp3.exe|b|900|1|1|orb_tier_2|unlock_orb|3|1
orb_tier_4|Kacak RAM|İndirilebilir RAM. Sonunda oldu.|b|6500|1|1|orb_tier_3|unlock_orb|4|2
orb_tier_5|Mavi Ekran Cekirdegi|Kirarsan bilgisayar kapanabilir. Kir.|b|42000|1|1|orb_tier_4|unlock_orb|5|3
orb_kind_usb|Yerde Bulunan USB|Otoparkta buldun ve taktin. Cesur. (Yeni orb cesidi)|b|24|1|1|slop_farm|orb_kind|1|0
orb_kind_cay|Bayat Cay|Dunden kalma, monitor sicakliginda. (Yeni orb cesidi)|b|32|1|1|orb_kind_usb|orb_kind|2|0
orb_kind_tost|Klavye Tostu|Icinden A tusu cikti. (Yeni orb cesidi)|b|60|1|1|orb_tier_2|orb_kind|3|0
orb_kind_kumanda|Strecli Kumanda|Annen 2004'te sardi, hala sifir. (Yeni orb cesidi)|b|75|1|1|orb_kind_tost|orb_kind|4|0
orb_kind_kaset|Kalemli Kaset|Geri sarma suresi: bir kursun kalem. (Yeni orb cesidi)|b|110|1|1|orb_tier_3|orb_kind|5|1
orb_kind_fare|Toplu Fare|Topunu okulda caldilar, geri geldi. (Yeni orb cesidi)|b|140|1|1|orb_kind_kaset|orb_kind|6|1
orb_kind_modem|Gece Modemi|Isigi yanip sonuyor, bir sey biliyor. (Yeni orb cesidi)|b|700|1|1|orb_tier_4|orb_kind|7|2
orb_kind_tup|Tuplu Ekran|Yanina vurunca netlesiyor. (Yeni orb cesidi)|b|900|1|1|orb_kind_modem|orb_kind|8|2
orb_kind_sunucu|Garaj Sunucusu|'Bulut' dedikleri bu. (Yeni orb cesidi)|b|4500|1|1|orb_tier_5|orb_kind|9|3
orb_kind_kavanoz|Kavanozda AI|Tursu suyunda egitildi. (Yeni orb cesidi)|b|6000|1|1|orb_kind_sunucu|orb_kind|10|3
jp_altin_damar|Altin Damar|Yeni orblar %5 sansla altin olur. (Byte x5)|j|2||1|orb_tier_2|golden|0.05|0
nft_gold|NFT Yaldizi|Sag tiklayip kaydedilemez. (Altin orb +%3 sans)|b|2800|1.8|4|jp_altin_damar|golden|0.03|2
slop_luck|Algoritma Sansi|'Bunu elimle yaptim, kimse begenmedi.' Kesfete dustu. (Nadir esya sansi +%12)|b|120|1.8|4|slop_farm|slop_luck|0.12|0
gpu_mine|Kripto Madeni|Elektrik faturasi annende. (Turda saniyede +Byte)|b|420|1.6|8|bug_bounty|passive|0.35|1
pack_modem_selalesi|Modem Selalesi|Biiip-krrrr. 0101 seridi ve Bozuk RAM gelir. (Ac/Kapa)|b|650|1|1|orb_tier_2|unlock_chaos_pack|1|1
pack_arka_plan_isyani|Arka Plan Isyani|Chrome 47 sekme acti. Kapasitor + Null Pointer. (Ac/Kapa)|b|5200|1|1|pack_modem_selalesi|unlock_chaos_pack|1|2
pack_firewall_alti|Firewall Alti|ZIP Bombasi + Firewall Derleyici. Annen gormesin. (Ac/Kapa)|b|38000|1|1|pack_arka_plan_isyani|unlock_chaos_pack|1|3

swarm_bots|Stajyer|Maas yok, tecrube var. Klavyeyle orb kirar. (+1 stajyer)|b|85|2.0|4|click_damage|interns|1|0
intern_dmg|Maassiz Mesai|'Bu sana cok sey katacak.' (+%20 stajyer hasari)|b|110|1.6|7|swarm_bots|intern_dmg|0.20|0
intern_speed|Enerji Icecegi|Kalp atisi: evet. (+%15 stajyer hizi)|b|130|1.65|5|swarm_bots|intern_speed|0.15|0
intern_more|Yaz Donemi Alimlari|500 basvuru, 1 sandalye. (+1 stajyer)|b|5000|2.1|4|intern_dmg|interns|1|2
electric_bot_count|Reply-All Botu|Tum sirkete mail atar. Mail sekerek can yakar.|b|340|1|1|swarm_bots|reply_bots|1|0
bot_damage|Bilgilerinize Sunarim|Pasif agresif imza. (Mail hasari +%12 el hasari)|b|260|1.5|8|electric_bot_count|bot_damage|0.12|0
bot_speed|ACIL!!! (Kirmizi Unlem)|Her mail acil. (Mail hizi +%14)|b|300|1.6|6|electric_bot_count|bot_speed|0.14|0
chain_cc|CC: Herkes|Mail +1 kisiye daha seker. IK dahil.|b|1100|2.6|2|bot_damage|chain|1|1
jp_chain_overload|RE: RE: RE: RE:|Zincir 2 kisi daha uzar. Konu hala belli degil.|j|3||1|chain_cc|chain|2|1
jp_twin_bot|BCC Ikizi|Gizli kopya. +1 Reply-All Botu.|j|4||1|bot_speed|reply_bots|1|1
jp_rage_bots|Herkes Toplantiya!|CAPS LOCK sirasinda botlar %80 hizli.|j|3||1|bot_speed|flag|1|1
antivirus|Antivirus (Deneme)|Prizden otomatik imza atar. 30 gun kaldi, 9 yildir.|b|700|1|1|electric_bot_count|turret|1|1
antivirus_rate|Tam Tarama|%3'te takildi ama ates ediyor. (+%20 atis hizi)|b|760|1.6|6|antivirus|turret_rate|0.20|1
antivirus_count|Lisans Crack'i|keygen muzigi calarken +1 mermi.|b|6200|2.2|3|antivirus|turret|1|2
swarm_summit|SWARM IT! Zirvesi|Sahnede 3 saat 'agentic' dendi. (Tum botlar +%35 hasar)|b|22000|1.65|6|intern_more|bot_all|0.35|3

guard|Site Guvenligi Dayi|Plastik sandalyede oturur, prize yaklasana terlik atar. 'Hop hemserim nereye?'|b|20|1|1|click_damage|guard|1|0
guard_dmg|Ortopedik Terlik|Doktor tavsiyesi. Bocek icin degil. (+%25 terlik hasari)|b|60|1.6|7|guard|guard_dmg|0.25|0
guard_multi|Ciftli Atis|Terligin digeri de geldi. (+1 terlik)|b|620|2.6|2|guard_dmg|guard_multi|1|1
guard_speed|Cay Molasi Iptal|Sinirlendi, daha hizli atiyor. (+%15 atis hizi)|b|75|1.65|5|guard|guard_speed|0.15|0
guard_night|Gece Vardiyasi|Kayinbiraderini ise aldirdi. (+1 Dayi)|b|2600|1|1|guard_speed|guard|1|2
jp_guard_push|Megafon|Her 5. atista 'HOP!' diye bagirip herkesi geri iter.|j|2||1|guard|flag|1|0

max_hp|Kacak Wi-Fi|Sifre: 12345678. (+20 can)|b|14|1.45|10|click_damage|max_hp|20|0
max_hp_2|Komsunun Wi-Fi'si|'Baglanma_Virus_Var' agina baglandin. (+60 can)|b|420|1.45|8|max_hp|max_hp|60|1
max_hp_3|Fiber (Kazi Var)|Mahalle kazildi, internet yok, can var. (+200 can)|b|15000|1.5|7|max_hp_2|max_hp|200|3
run_duration|Unutkan Kup Dunyasi|Arkani donunce harita degisiyor. Can akmayi unutuyor. (Can akisi -%6)|b|30|1.6|6|max_hp|drain|0.06|0
drain_2|Strec Film|Kumandadan arta kalanla sarildi. (Can akisi -%5)|b|2600|1.8|4|run_duration|drain|0.05|2
heal_kill|Monitor Saplagi|Vurunca duzeliyor. (Dusman ezince +0.8 can)|b|48|1.6|6|run_duration|heal_kill|0.8|0
heal_kill_2|Teknik Servis Abi|'Buna format atmak lazim.' (Dusman ezince +3 can)|b|3200|1.6|6|heal_kill|heal_kill|3|2
heal_orb|Slop Suyu|Icindekiler: belirtilmemis. (Orb kirinca +1.5 can)|b|560|1.6|6|heal_kill|heal_orb|1.5|1
max_shield|20 TL Kirilmaz Cam|Kalkan sureyle AKMAZ; isirik ve Boss tepmesini emer. (+15)|b|55|1.5|6|max_hp|max_shield|15|0
nokia|Nokia 3310 Kasasi|Yer kirildi, telefon saglam. (+70 kalkan)|b|2900|1.6|6|max_shield|max_shield|70|2
shield_kill|Otomatik Onarim (%0)|Pencereyi kapatmayin. (Dusman ezince +1 kalkan)|b|480|1.7|5|max_shield|shield_kill|1|1
armor|Davulcu Kutuk|Kolu var, sopasi var, sebebi yok. Onune gecer. (Isirik hasari -%7)|b|80|1.65|5|max_shield|armor|0.07|0
recoil|Bulasik Eldiveni|Boss'a vururken elin daha az yanar. (Tepme -%11)|b|390|1.65|5|armor|recoil|0.11|1
swarm_armor_per_enemy|Ajan Surusu|12 ajan ayni dosyayi duzeltiyor. Kimse seni bulamaz. (Dusman basina +%1.2 zirh)|b|2400|1.75|4|armor|flag|0.012|2
jp_parry_unlock|Deflect.exe|Mermiye tikla, sahibine iade et. Kargo ucretsiz.|j|1||1|max_shield|flag|1|0
jp_parry_window|Hitbox Sisirme|'Lag vardi' garantili. (Parry +4 px, +0.04 sn)|j|1,2,3||3|jp_parry_unlock|flag|1|0
jp_parry_lightning|Simsekli Sekme|Iade edilen mermi 3 hedefe daha seker.|j|3||1|jp_parry_window|flag|3|1
jp_parry_explode|Ricochet Overclock|Iade paketi carpinca patlar.|j|3||1|jp_parry_window|flag|1|1
jp_parry_golden|Altin Refleks|Parry %20 sansla altin orb dogurur.|j|4||1|jp_parry_lightning|flag|0.2|2

kes_makas|Okul Makası|Ucu küt, niyeti keskin. Kırılan orb daha sık ikiye bölünür. (+%6 yarım şansı)|b|16|1.5|6|click_damage|half_chance|0.06|0
kes_tutkal|UHU Tüpü|Parmağına da yapıştı, artık ailedensin. (Melez ömrü +%15)|b|28|1.55|6|kes_makas|melez_life|0.15|0
kes_dmg|Diş Teli|Isırığı düzeldi, huyu düzelmedi. (Melez hasarı +%20)|b|40|1.5|8|kes_makas|melez_dmg|0.20|0
kes_hiz|Işıklı Ayakkabı|Her adımda yanıp sönüyor. Kimse saygı duymuyor. (Melez hızı +%10)|b|55|1.6|6|kes_dmg|melez_speed|0.10|0
kes_bant|Çift Taraflı Bant|Elin her şeye yapışıyor. (Yarımlar +6 px uzaktan ele gelir)|b|45|1.7|4|kes_makas|grab|6|0
kes_poset|Buzdolabı Poşeti|Yarımı ağzını kilitleyip sakla. (Yarımlar +2.5 sn bekler)|b|35|1.6|4|kes_bant|half_life|2.5|0
kes_kofte|Karma Köfte|İçinde ne olduğunu sorma. (Ezilen düşman +%8 şansla yarısını bırakır)|b|90|1.7|4|kes_makas|roach_half|0.08|0
kes_slak|ŞLAK (Ses Açık)|Yapışırken çevresini ezer. (ŞLAK hasarı +%60 el hasarı)|b|70|1.55|6|kes_tutkal|slak_dmg|0.6|0
kes_alkis|Kayıttan Alkış|Stüdyoda seyirci yok, alkış bantta. (ŞLAK alanı +9 px)|b|350|1.7|4|kes_slak|slak_area|9|1
kes_kafa|Kafa Üstüne Kafa|Elindeki üst yarıyı melezin tepesine de yapıştırırsın. Her kafa ayrıca ısırır. (+1 kafa)|j|2,4||2|kes_tutkal|extra_heads|1|0
kes_aile|Düğün Fotoğrafı|Arkada fazladan biri var, kimse tanımıyor. (Aynı anda +1 melez)|b|300|2.1|4|kes_hiz|melez_max|1|1
kes_dikis|Patlak Dikiş|Ömrü dolan melez patlar. (Kafa başına el hasarının +1.5 katı)|b|420|1.7|4|kes_alkis|melez_boom|1.5|1
kes_album|Aile Albümü|Kimse kimseye benzemiyor. (Albümdeki her ucube +%0.1 Byte daha verir)|b|500|1.8|4|kes_kofte|album|0.001|1
kes_es|Tek Kalan Çorap|Eşi makinede kayboldu, hâlâ bekliyor. (+%6 şansla elindekinin gerçek eşi düşer)|b|380|1.7|5|kes_poset|match_luck|0.06|1
kes_orijinal|Sahibinden Temiz|Boyasız, değişensiz, el yapımı. (Orijinal eser +6 orb parası)|b|600|1.7|5|kes_es|original_pay|6|1
kes_geri|Dönüşüm Kutusu|Dağılan melez %12 şansla yarımlarını geri bırakır.|b|3400|1.7|4|kes_dikis|melez_recycle|0.12|2
kes_oto|Yapıştırıcı Stajyer|Parmakları birbirine yapıştı, faydalı olsun dedik. (Yarımları kendi yapıştırır, seviye başına hızlanır)|b|4200|1.8|5|kes_aile|auto_glue|0.6|2
kes_dmg_2|Protez Diş|Dedenin bardağından çıktı. (Melez hasarı +%45)|b|5200|1.6|6|kes_dmg|melez_dmg|0.45|2
kes_dmg_3|64 Diş Gülümseme|Resmi çizen model diş saymayı bilmiyor. (Melez hasarı +%90)|b|26000|1.6|6|kes_dmg_2|melez_dmg|0.90|3
gece|Lambayı Kim Kapattı|Işığı kapat, toplansınlar. Aç, kaçışsınlar. Karanlık uzadıkça ezilen çok öder. (Tavandaki ampul)|b|30|1|1|guard|gece|1|0
arayuz|Makası Ekrana Sokma|Göstergeye 1 sn basılı tut, kes, masaya koy. Kestiğini göremezsin. (Can duvar, çanta çuval, saat bilezik olur)|b|80|1|1|kes_makas|arayuz|1|2
core_ikiz|CTRL+C, CTRL+V|Her ŞLAK %35 şansla aynı ucubeden iki tane doğurur.|c|3||1|kes_kafa|twin_melez|0.35|2

core_gpt|Garajda Egitilmis Model|Tek veri seti: amcanin Facebook'u. (Tum hasar x1.5)|c|2||1|jp_rage_unlock|dmg_mult|1.5|1
core_halu|Halusinasyon Muhasebesi|Kaynak: uydurdum. (Tum Byte x1.5)|c|3||1|jp_winrar_omurluk|byte_mult|1.5|1
core_undo|CTRL+Z|Turda bir kez olunce %40 canla geri alinir.|c|4||1|run_duration|revive|0.4|2
core_union|Stajyer Sendikasi|Greve gitmediler, sinirlendiler. (Tum botlar x2)|c|5||1|intern_speed|bot_mult|2|3
core_agi|AGI (Haftaya Geliyor)|2023'ten beri haftaya. (Hasar x2)|c|6||1|core_gpt|dmg_mult|2|4
""".strip().splitlines()

OUT = os.path.join(os.path.dirname(__file__), "..", "resources", "worlds", "world1_upgrades")
KEYS = "id title desc cur cost mult max parent type value ring".split()
nodes = collections.OrderedDict()
for row in ROWS:
    if row.strip():
        # Aciklamada '|' gecebilir (Fork Bomb): bastan 2, sondan 8 alan sabittir.
        p = row.split("|")
        p = p[:2] + ["|".join(p[2:-8])] + p[-8:]
        n = dict(zip(KEYS, p))
        assert n["id"] not in nodes, n["id"]
        nodes[n["id"]] = n
for n in nodes.values():
    assert not n["parent"] or n["parent"] in nodes, n["id"]
    if n["parent"]:
        assert int(n["ring"]) >= int(nodes[n["parent"]]["ring"]), n["id"]

kids = collections.defaultdict(list)
for n in nodes.values():
    kids[n["parent"]].append(n["id"])

def weight(i):
    return max(1.0, sum(weight(k) for k in kids[i]))

RING = 104
# Surume gore Byte fiyat carpani: denge ayari icin tek kol budur (tools/sim_world1.gd ile olculur).
PRICE = [6.0, 98.0, 370.0, 1250.0, 3300.0]
def place(i, a0, a1, depth):
    mid = (a0 + a1) / 2
    r = RING * depth
    nodes[i]["pos"] = (round(r * 1.35 * math.cos(mid)), round(r * 0.72 * math.sin(mid)))
    total = sum(weight(k) for k in kids[i])
    a = a0
    for k in kids[i]:
        b = a + (a1 - a0) * weight(k) / total
        place(k, a, b, depth + 1)
        a = b

root = kids[""][0]
# Sirayla: bati (saldiri), kuzey (ekonomi), dogu (bot), guney (savunma).
place(root, math.radians(118), math.radians(478), 0)

def under(card, a, b, gap=34):
    """Karti a-b cizgisinin altindan cikaracak itme; altinda degilse None."""
    (px, py), (ax, ay), (bx, by) = card, a, b
    dx, dy = bx - ax, by - ay
    size = dx * dx + dy * dy or 1
    t = ((px - ax) * dx + (py - ay) * dy) / size
    if not 0.05 < t < 0.95:
        return None
    ox, oy = px - ax - t * dx, py - ay - t * dy
    far = math.hypot(ox, oy)
    if far >= gap:
        return None
    if far < 0.01:
        ox, oy, far = -dy, dx, math.sqrt(size)
    return ox / far * (gap - far), oy / far * (gap - far)


def crossings():
    return [(i, k) for k, n in nodes.items() if n["parent"] for i in nodes
        if i not in (k, n["parent"]) and under(nodes[i]["pos"], n["pos"], nodes[n["parent"]]["pos"], 26)]


# Komsu kartlar ust uste binmesin, cizgiler yabanci kartin altindan gecmesin.
ids = list(nodes)
for _ in range(4000):
    moved = False
    for x in range(len(ids)):
        for y in range(x + 1, len(ids)):
            a, b = nodes[ids[x]], nodes[ids[y]]
            dx, dy = b["pos"][0] - a["pos"][0], b["pos"][1] - a["pos"][1]
            # Altindaki isimle birlikte bir masaustu ikonu 84x62 yer kaplar.
            ox, oy = 84 - abs(dx), 62 - abs(dy)
            if ox > 0 and oy > 0:
                push = min(ox, oy) / 2 + 0.5
                ux, uy = (math.copysign(1, dx), 0) if ox < oy else (0, math.copysign(1, dy))
                if ids[x] != root:
                    a["pos"] = (a["pos"][0] - ux * push, a["pos"][1] - uy * push)
                b["pos"] = (b["pos"][0] + ux * push, b["pos"][1] + uy * push)
                moved = True
    if _ < 1500:
        for k, n in nodes.items():
            if not n["parent"]:
                continue
            for i in ids:
                if i in (root, k, n["parent"]):
                    continue
                push = under(nodes[i]["pos"], n["pos"], nodes[n["parent"]]["pos"])
                if push:
                    x, y = nodes[i]["pos"]
                    nodes[i]["pos"] = (x + push[0] * 0.35, y + push[1] * 0.35)
                    moved = True
    if not moved:
        break

os.makedirs(OUT, exist_ok=True)
for f in glob.glob(os.path.join(OUT, "*.tres")):
    os.remove(f)
esc = lambda s: s.replace("\\", "\\\\").replace('"', '\\"')
for n in nodes.values():
    costs = [int(c) for c in n["cost"].split(",")]
    if n["cur"] == "b" and n["id"] not in ("click_damage", "max_hp", "storage_capacity"):
        costs = [round(costs[0] * PRICE[int(n["ring"])])]
    cur = {"b": "byte", "j": "jp", "c": "core"}[n["cur"]]
    lines = ['[gd_resource type="Resource" script_class="UpgradeData" format=3]', "",
        '[ext_resource type="Script" path="res://resources/upgrade_data.gd" id="1"]', "",
        "[resource]", 'script = ExtResource("1")',
        f'id = "{n["id"]}"', f'title = "{esc(n["title"])}"', f'description = "{esc(n["desc"])}"',
        f'currency_type = "{cur}"', f"base_cost = {costs[0]}.0",
        f'cost_multiplier = {float(n["mult"] or 1)}', f'max_level = {n["max"]}',
        f'required_upgrade_id = "{n["parent"]}"', f'effect_type = "{n["type"]}"',
        f'effect_value = {float(n["value"])}', f'min_prestige = {n["ring"]}',
        f'tree_position = Vector2({round(n["pos"][0])}, {round(n["pos"][1])})']
    if cur != "byte":
        lines.append(f"jp_costs = Array[int]({costs})")
    if n["type"] == "unlock_chaos_pack":
        lines.append("is_toggleable_feature = true")
    with open(os.path.join(OUT, n["id"] + ".tres"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")

xs, ys = [n["pos"][0] for n in nodes.values()], [n["pos"][1] for n in nodes.values()]
print("alan", min(xs), max(xs), min(ys), max(ys), "kaldi" if moved else "cakisma yok", "/ kart altindan gecen cizgi:", crossings())
levels = sum(int(n["max"]) for n in nodes.values())
rings = collections.Counter(n["ring"] for n in nodes.values())
print(len(nodes), "yetenek,", levels, "seviye, surume gore:", dict(rings))
for r in range(5):
    print("surum", r, "toplam Byte:", sum(round(float(n["cost"]) * (PRICE[r] if n["id"] not in ("click_damage", "max_hp", "storage_capacity") else 1) * sum(float(n["mult"]) ** l for l in range(int(n["max"])))) for n in nodes.values() if n["cur"] == "b" and int(n["ring"]) == r))