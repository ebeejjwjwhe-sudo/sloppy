# World 5 "sayı-kılıç" kâğıt hesabı: gerçek oyun değil, kuralların tempo ve dengesine kaba bakış.
# Kural: sayı Türkçe okunur, her kelime bir vuruştur, her vuruşun hasarı sayının tamamıdır.
# Vuruş süreleri, darbe yeme şansı ve yürüyüş süresi VARSAYIMDIR; oyunda yeniden ölçülecek.
# Kullanım: python -X utf8 sayi_robot.py [acemi|orta|iyi]   (birkaç saniye sürer)
import random, statistics as st, sys

ONES = ["", "bir", "iki", "üç", "dört", "beş", "altı", "yedi", "sekiz", "dokuz"]
TENS = ["", "on", "yirmi", "otuz", "kırk", "elli", "altmış", "yetmiş", "seksen", "doksan"]
# kelime: (savurma sn, hasar çarpanı, kaç hedefe değer)
MOVE = {"bir": (.22, 1.0, 1), "iki": (.34, 1.3, 1), "üç": (.36, 1.0, 2), "dört": (.36, 1.0, 1), "beş": (.32, 1.0, 1),
        "altı": (.36, 1.2, 1), "yedi": (.38, 1.0, 2), "sekiz": (.38, .8, 3), "dokuz": (.46, 1.6, 2),
        "on": (.32, 1.0, 2), "yirmi": (.36, 1.3, 1), "otuz": (.40, .7, 3), "kırk": (.40, 1.4, 1), "elli": (.30, 1.0, 1),
        "altmış": (.40, 1.0, 2), "yetmiş": (.36, 1.4, 1), "seksen": (.36, .9, 2), "doksan": (.38, 1.4, 1),
        "yüz": (.50, .7, 3), "bin": (.60, 1.0, 3), "milyon": (.80, 1.5, 3)}
SKILL = {"acemi": (.085, .55), "orta": (.055, .75), "iyi": (.030, .90)}  # saniyede darbe, düşen rakamı geri alma
PRICES = [2e4, 6e5, 9e6]   # kalıcı hane fiyatları
EVERY = 3                  # kaç katta bir geçici hane
FLOORS = 7                 # birler, onlar ... milyonlar
WALL = 45                  # bir grup bu kadar sn'de bitmiyorsa sayı yetmiyor demektir


def read(n):
    """1250 -> bin, iki, yüz, elli"""
    words = []
    for unit, name in ((10 ** 6, "milyon"), (1000, "bin"), (1, "")):
        part = n // unit % 1000
        if not part:
            continue
        hundred, ten, one = part // 100, part // 10 % 10, part % 10
        if hundred:
            words += [ONES[hundred]] * (hundred > 1) + ["yüz"]
        if ten:
            words.append(TENS[ten])
        if one and not (name == "bin" and part == 1):
            words.append(ONES[one])
        if name:
            words.append(name)
    return words


def value(slots):
    return int("".join(map(str, slots)))


def dps(n, crowd):
    moves = [MOVE[w] for w in read(n)]
    return n * sum(p * min(crowd, r) for _, p, r in moves) / sum(t for t, _, _ in moves)


def arrange(bag, size, style):
    bag = sorted(bag, reverse=True)
    if style == "sıfır":                      # bir büyük rakam, gerisi sıfır
        return bag[:1] + [0] * (size - 1)
    slots = (bag + [0] * size)[:size]         # en büyük sayı
    if style == "kelime":                     # baştaki dursun, arkayı daha iyi kelimeler için değiştir
        for i in range(1, size):
            for j in range(i + 1, size):
                other = slots[:]
                other[i], other[j] = other[j], other[i]
                if dps(value(other), 2) > dps(value(slots), 2):
                    slots = other
    return slots


def run(start, skill, style="en büyük"):
    """Bir koşu. Döner: süre (sn), çıkılan kat, para, çatıya vardı mı."""
    risk, grab = SKILL[skill]
    num, bag, clock, coins = [1], [1], 0.0, 0.0
    for floor in range(FLOORS):
        size, foes = start + floor // EVERY, 5 + min(9, 2 * floor)
        while foes > 0:
            crowd = min(foes, random.choice((1, 2, 2, 3)))
            foes -= crowd
            pack = [random.randrange(10 ** floor, 10 ** (floor + 1)) for _ in range(crowd)]
            clock += 1.6
            step, spent, words = 0, 0.0, read(value(num))
            while pack:
                time, power, reach = MOVE[words[step % len(words)]]
                step += 1
                clock += time
                spent += time
                blow, fresh = value(num) * power, False
                for i in range(min(reach, len(pack))):
                    was, now = pack[i], pack[i] - blow
                    coins += min(was, blow)
                    if now <= 0:
                        if len(num) < size and random.random() < .55:         # yuvarlanan sıfır yakalandı
                            num.append(0)
                            fresh = True
                        if random.random() < .5:
                            bag.append(int(str(was)[0]))
                            fresh = True
                    elif len(str(int(now))) < len(str(int(was))):             # baş basamak tek vuruşta koptu
                        bag.append(int(str(int(was))[0]))
                        fresh = True
                    pack[i] = now
                pack = [n for n in pack if n > 0]
                if pack and random.random() < risk * (1 + .1 * floor) * len(pack) ** .5 * time:
                    if random.random() < grab:
                        clock += .7
                    else:                                                     # sondaki rakam gitti, yerinde 0 kaldı
                        last = max(i for i, x in enumerate(num) if x)
                        if num[last] in bag:
                            bag.remove(num[last])
                        num[last] = 0
                        if not any(num):
                            return clock, floor, coins, False
                        words = read(value(num))
                if fresh:
                    bag = sorted(bag, reverse=True)[:12]
                    num = arrange(bag, len(num), style)
                    words = read(value(num))
                if spent > WALL:
                    return clock, floor, coins, False
        clock += 6
    return clock, FLOORS, coins, True


def chapter(skill, prices=PRICES):
    """Çatıya varana kadar koşular; kazanılan parayla hemen hane alınır."""
    slots, bank, clock, runs = 2, 0.0, 0.0, 0
    while runs < 14:
        runs += 1
        time, _, coins, won = run(slots, skill)
        clock += time + 25
        bank += coins
        if won:
            break
        while slots - 2 < len(prices) and bank >= prices[slots - 2]:
            bank -= prices[slots - 2]
            slots += 1
    return clock / 60, runs


if __name__ == "__main__":
    skill = sys.argv[1] if len(sys.argv) > 1 else "orta"
    random.seed(5)
    print("Hane büyüdükçe kombo (ortalama kelime):", ", ".join(
        f"{d} hane {st.mean(len(read(random.randrange(10 ** (d - 1), 10 ** d))) for _ in range(2000)):.1f}" for d in range(1, 8)))
    print("Saniyede hasar: sayı | tek hedef | üç kişi | can | okunuşu")
    for n in (9000, 1111, 7777, 9999, 9111, 4742):
        print(f"  {n}  {dps(n, 1):>8,.0f}  {dps(n, 3):>8,.0f}   {sum(c != '0' for c in str(n))}  {' '.join(read(n))}")
    print(f"Koşular ({skill}): başlangıç hanesi | dakika | kat | çatı")
    for slots in (2, 3, 4, 5):
        rows = [run(slots, skill) for _ in range(200)]
        print(f"  {slots}  {st.median(r[0] for r in rows) / 60:4.1f}  {st.mean(r[1] for r in rows):3.1f}  %{100 * st.mean(r[3] for r in rows):.0f}")
    for style in ("en büyük", "kelime", "sıfır"):
        rows = [run(2, skill, style) for _ in range(200)]
        print(f"  ilk koşu, {style}: {st.median(r[0] for r in rows) / 60:.1f} dk, kat {st.mean(r[1] for r in rows):.1f}, para {st.median(r[2] for r in rows):,.0f}")
    rows = [chapter(skill) for _ in range(80)]
    print(f"Bölüm: {st.median(r[0] for r in rows):.0f} dk, {st.median(r[1] for r in rows):.0f} koşu")
