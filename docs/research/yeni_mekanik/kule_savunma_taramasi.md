# Tower defense twists, and whether the "one wobbly tower + pulse" idea is free

Research date: 2026-12-24.

## How to read this

- **Ratings** are read from the Steam store page on 2026-12-24. They count **English-language reviews only**, so totals are lower than Steam's all-language numbers.
- **Praise and complaints** come from the ten or so top-rated positive and negative Steam reviews per game. That is a biased sample: it shows what people say loudest, not how many say it.
- **Paraphrased on purpose.** Review wording is summarised, not quoted. The one direct quote in this file is from a store page.
- Tags: **[S]** store page, **[R]** Steam reviews, **[W]** article or wiki, **[K]** my own background knowledge, not checked in this session, **[?]** looked for and could not verify, **[I]** my inference or advice.
- Scope of the hit scan: the first 1,193 Steam titles tagged Tower Defense sorted by review score, 154 tagged Tower Defense + Incremental, 800 tagged Incremental, plus about 965 titles from "tower / stack / totem / spire / babel" searches.

---

## 0. Bottom line

1. **The physical half of the idea is already taken, twice, and recently.**
   - [Salvo Spire](https://store.steampowered.com/app/5516990) (planned 26 Mar 2027) is one tower built floor by floor, where build order matters. Enemies attack the base, and when the bottom floor dies the floors above drop. Its page headline for this is "Lose the bottom floor, not the fight". [S]
   - [The Tower Must Fall](https://store.steampowered.com/app/4483900) (16 Nov 2026, 74% of 39) is an incremental with an upgrade tree where you stack one silly tower out of blocks, it collapses, and you rebuild stronger. [S][R]
2. **The pulse half is free.** I found no game where a visible pulse climbs one tower and fires the floors in order, and none where being eaten from below rewrites that chain. Close relatives exist off the tower: [The Loopler](https://store.steampowered.com/app/4150860), [Wireworks](https://store.steampowered.com/app/4206270), [Q-UP](https://store.steampowered.com/app/3730790), [TOTEMYTH](https://store.steampowered.com/app/5570430).
3. **So lead with the pulse, not with the stack.** Trailer, first ten seconds and tutorial should show a number riding up the tower and growing. If the first impression is "stack blocks, enemies knock it down", it reads as a The Tower Must Fall clone. [I]
4. **The closest direct ancestor failed badly.** [Totem Topple](https://www.nintendo-insider.com/totem-topple-review/) (Wii U, 2015) was a vertical totem TD and scored 2/10, 3/10 and 4/10. Reasons: pieces that made no noticeable difference, about a 10-level height cap, waiting around, and steep difficulty. Those are the four things to avoid.
5. **Physics must not decide who wins.** The physics TD [Tower Lab](https://store.steampowered.com/app/3084810) sits at 71%, with reviewers calling outcomes random and unresponsive. Make wobble a readout, not a dice roll. [R][I]

---

## 1. The candidate, part by part

### 1.1 Closest existing games

| Game | Status | What it shares | What it does not have |
|---|---|---|---|
| [Salvo Spire](https://store.steampowered.com/app/5516990) | Planned 26 Mar 2027, no demo listed | One tower, weapon floors, construction order matters, enemies hit the base, lost bottom floor drops the rest, endless mode [S] | No pulse or trigger chain, no click, no incremental tree or prestige mentioned; serious 3D sci-fi look |
| [The Tower Must Fall](https://store.steampowered.com/app/4483900) | Out 16 Nov 2026, $7.99, 74% of 39 | Incremental, upgrade tree, one tower from odd blocks, bird kamikazes from above, bosses, biomes, collapse is the theme [S][[W]](https://www.gamingonlinux.com/2026/11/the-tower-must-fall-review-build-up-a-ridiculous-tower-with-incremental-upgrades/) | Combat is fully automatic; blocks do not trigger each other; only the gate matters; the fall is defeat, not a weapon |
| [Oaken Tower](https://store.steampowered.com/app/3400960) | Early Access, 28 Apr 2026, 92% of 2,023 | Auto battler where your loadout is a stacked tower of items, exponential combos, multicast, adjacency [S][R] | Six slots in 2 columns x 3 rows [[W]](https://www.oakentowerbuildgenerator.com/); cooldown-driven, no traveling order; PvP; no waves, no height goal |
| [TOTEMYTH](https://store.steampowered.com/app/5570430) | Out 25 Nov 2026, $9.99, 1 review | Chain of totems resolved in a fixed order as base x mult; add first, multiply after; 150 totems [S] | Card duels. Left to right, not vertical. No defense, nothing eats the chain |
| [Tower Crush](https://gamepix.com/play/tower-crush) | Mobile 2015, web 2020 | One tower, up to six weapon floors; a destroyed floor loses its weapon and the owner drops a level [W] | Tower against tower duel, no order effects |
| [TDS - Tower Destiny Survive](https://www.levelwinner.com/tower-destiny-survive-guide-tips-tricks-strategies/) | Mobile, large audience | Up to six stacked sections with own HP and one weapon each, short range at the bottom, guns on top, zombies climb on each other, flyers, player taps abilities on energy [W] | No order chain. Whether sections drop when a lower one dies: **[?]** not stated in any page I could read |
| [Tower of Power](https://itch.io/jam/gmtk-2024/rate/2907428?after=0) | GMTK Jam 2024 | One tower built upward, failed sections fall while you keep those above, idle feel, a top floor (33) as goal [W] | One turret type, almost nobody loses |
| [Clockwork Spire](https://itch.io/jam/gmtk-2024/rate/2909820) | GMTK Jam 2024, #74 overall | Build up to extend the enemy path and gain turret slots; players loved the verticality [W] | Normal turret TD on a vertical path |
| [Toybox Tower](https://itch.io/jam/gmtk-2024/rate/2908235?after=0) | GMTK Jam 2024, #13 in style | Jenga-flavoured vertical defense of toys [W] | Players could not tell what modules did or why they lost |
| [Spire Siege](https://indelible-heart.itch.io/spire-siege) | GMTK Jam 2024 | Monsters try to topple your block tower; moving blocks to the top earns gold (real Jenga verb) [W] | No chain |
| [Totem Topple](https://www.nintendo-insider.com/totem-topple-review/) | Wii U 2015 | Vertical totem TD, heads with different bonuses, height score [W] | See failure notes in 1.3 |
| [Totem TD](https://store.steampowered.com/app/4499130) | Unreleased, no date | One totem built from cards, merge blocks, rotate shooting parts, waves [S] | No order trigger described |
| [Build a Cat Tower to reach the Fish](https://store.steampowered.com/app/4823810) | Unreleased, no date | **Short incremental**: stack creatures with abilities to a target height, boss at the top [S] | No defense from below, no chain |
| [Castle Back](https://store.steampowered.com/app/5459310) | Planned Q1 2027 | Stack a fortress on a beast; hitting a support drops a whole tower [S] | Auto battler, no chain |
| [Darklord's Tower](https://store.steampowered.com/app/3867080) | Unreleased | Floors reshape the climb; knock enemies down a floor [S] | Trap action game |
| [Heartspire](https://store.steampowered.com/app/5702450) | Coming soon | Creatures climb the outside of one tower; a filled ring sends a blast **up** the tower [S] | Falling-block puzzle. **The upward blast is the nearest visual to our pulse** |
| [Epic Auto Towers](https://store.steampowered.com/app/2116060) | 10 Dec 2026, 70% of 790 | Cat towers, frog towers; stack same type for stronger abilities [S] | Many towers in a row; complaints about RNG and a build-check boss |
| [Singularity Tower](https://dhseadev.itch.io/singularity-tower) | Browser idle | Each floor feeds the one above; prestige collapses the tower into permanent currency [W] | No combat |
| [Tower Wizard](https://store.steampowered.com/app/3372980) | 2025, 96% of 7,556 | Incremental about one tower that grows taller [S] | Resource idler, no order or defense of floors |
| [Grow Castle](https://m-s-y.com/en/app/review/grow-castle/) | Mobile | One building that gains hero slots as it levels; tap a hero to fire its skill [W] | No chain, no floor loss described |
| [BastionOS](https://store.steampowered.com/app/4090270) | Apr 2026, 96% of 184 | Short incremental, weapons piled onto one tower that "will fall" and rises stronger [S] | Aim-and-shoot core |
| [Rune Tower Incremental](https://store.steampowered.com/app/4432520) | Apr 2026, 7 reviews | One tower, 14 runes across 4 slots, prestige [S] | Combination matters; order effect not described |
| [Tricky Towers](https://store.steampowered.com/app/437920), Tower Bloxx, [Junk Tower Together](https://store.steampowered.com/app/5370260) | Released | Wobbly stacking, and in the last one, ridiculous junk [S][W] | No defense, no engine |

[The Tower of Five Hearts](https://www.gamegrin.com/reviews/tower-of-five-hearts-review) is a **visual novel**, not a tower builder with defense. Drop it from the comparison list.
Tower Tactics (Liberation, II) is a card-driven path TD, not one tower. [S]

### 1.2 Which part is taken

| Part of our idea | Verdict | Evidence |
|---|---|---|
| One tower only | **Taken, crowded** | The Tower, Rune Tower, BastionOS, The Perfect Tower II, One Turret Should Be Fine |
| You stack the tower yourself, floor by floor | **Taken** | Salvo Spire, The Tower Must Fall, TDS, Tower Crush |
| Made of ridiculous junk or creatures | **Partly taken** | Junk Tower Together (party game), Build a Cat Tower (unreleased), Epic Auto Towers |
| Bottom floor breaks, everything drops one | **Taken** | Salvo Spire (stated on page), Tower Crush, Tower of Power |
| Climbers outside, flyers on top | **Taken as pieces** | TDS, The Tower Must Fall (birds), Heartspire (climbers) |
| Floors resolve in order, add then multiply | **Taken off-tower** | Balatro, TOTEMYTH, The Loopler |
| **A visible pulse climbs the tower and fires floors in order** | **Not found** | Nearest: Heartspire's ring blast, The Loopler's car |
| **Player sends the pulse by click** | **Not found on a tower** | TDS and Grow Castle have tapped skills, not a chain start |
| **The chain and the hit order are the same list**, so the best combo order fights the best survival order | **Not found** | Salvo Spire has layout change, no chain |
| **Losing a floor edits your combo mid-fight** | **Not found** | - |
| Collapse as prestige | **Taken in small** | Singularity Tower (obscure), The Tower Must Fall (collapse opens the tree) |
| **Toppling the tower on the enemies on purpose, as weapon and prestige at once** | **Not found** | Castle Back and The Tower Must Fall have collapse as loss |
| Reach a height goal | **Taken** | Build a Cat Tower, Tower of Power, Babel idlers |
| "The Cloud" with a villain AI at the top | **Not found** | Fits the lore and the pun |

"Not found" means not found in this search, not proof of absence. Mobile stores are weakly covered.

### 1.3 Lessons from the three nearest games

**Totem Topple (2015): failed**
- Heads and wings promised bonuses, but players could not notice them. [[W]](https://www.nintendo-insider.com/totem-topple-review/)
- About ten levels of height, then near-invincible enemies. That removes the wish to go higher. [[W]](https://cubed3.com/review/2675/1/totem-topple-wii-u.html)
- You tore down your own levels to keep scoring and waited minutes doing nothing. [same source]
- One reviewer kept pausing to remember what the pieces did. [W, seen in a search excerpt; the Bonus Stage page itself returned 403]

**The Tower Must Fall (Nov 2026): lukewarm** [[R]](https://steamcommunity.com/app/4483900/negativereviews/?browsefilter=toprated)
- Each new level feels like starting from zero, so growth is not felt.
- The tree is gated by drops, and drops are gated by the tree. Some needed blocks may not appear.
- The tree is a line rather than a set of choices, and placement matters little.
- The demo was preferred because it gave tools earlier.
- What worked: novelty, silliness, and jokes about the tower falling.

**Oaken Tower (2026): a hit, with a warning** [[R]](https://steamcommunity.com/app/3400960/negativereviews/?browsefilter=toprated)
- Players love a small stack that explodes into absurd numbers.
- They complain that cooldown reduction plus multicast beats everything, so all builds converge.

### 1.4 Naming and look

- Avoid "Totem" as the product word: Totem Topple, Totem TD, TOTEMYTH, Totem Clash and Defend The Totem already exist. [I]
- Avoid "the tower must fall" phrasing. [I]
- Avoid "Tower Pulse": [TOWERPULSE](https://store.steampowered.com/app/5049040/) is a rhythm action roguelite about climbing a tower floor by floor, released 8 Sep 2026. [S]
- Our look (pixel art creatures) is different from both Salvo Spire (3D sci-fi) and Heartspire (gothic). [S][I]

---

## 2. Order-of-trigger engines

### 2.1 Comparison

| Game | Slots | How order is kept readable | Best combo types | Number growth | Main complaints |
|---|---|---|---|---|---|
| [Balatro](https://store.steampowered.com/app/2379780) (98% of 106,703) | [5 jokers](https://saschb2b.github.io/game-mechanics/games/balatro/), more only by exception | One row, one direction, drag to reorder | Add on the left, multiply on the right, copy-neighbour cards | Target [300 to 50,000 in 8 steps](https://saschb2b.github.io/game-mechanics/games/balatro/blinds-and-bosses), about 167x, step ratio 2.7x falling to 1.4x | High difficulty forces the same builds; luck |
| [Luck be a Landlord](https://store.steampowered.com/app/1404850) (94% of 5,368) | 20 squares per one review excerpt; sources differ [?] | Neighbours only; no global order | Adjacent pairs, destroy-for-payout | [12 rising rents](https://en.wikipedia.org/wiki/Luck_Be_a_Landlord) per most sources | Pool got too big, so combos stopped forming |
| [Super Auto Pets](https://store.steampowered.com/app/1714040) (91% of 25,139) | 5 [K] | Small line; ties go by [highest attack first](https://superautopets.wiki.gg/wiki/Glossary) | Faint, summon, start of battle | Small numbers | Luck, paid packs |
| [Backpack Battles](https://store.steampowered.com/app/2427700) (92% of 5,691) | [6-slot starter bag](https://vip-develop.dotesports.com/general/news/backpack-battles-tips-and-strategies-guide), then expands | [Star marks](https://casualgameguides.com/walkthroughs/backpack-battles/backpack-layout-item-positioning) show which neighbours count | Adjacency, faster-trigger bags | Mid-size | Same 1-2 builds per class |
| [Peglin](https://store.steampowered.com/app/1296610) (88% of 10,450) | Orb deck plus relics [K] | You see the ball | Many-hit triggers | Mid-size | Feels like a slot machine, too little control |
| [9 Kings](https://store.steampowered.com/app/2784470) (92% of 11,844) | [9 plots, up to 25](https://wiki.hoodedhorse.com/9_Kings/Plot) | Grid neighbours, one step per year | End-of-round buff to a neighbour, multiplicative | Explodes; players crash the game and love it | You must lock a build early; bad opening ends the run |
| [The Bazaar](https://store.steampowered.com/app/1617400) (80% of 7,019) | [10, items take 1-3](https://mobalytics.gg/blog/the-bazaar/the-bazaar-beginner-guide/) | One row, but cooldown-driven | Charge the neighbour, haste | Large | Balance and monetization; haste versus charge confuses newcomers |
| [Ballionaire](https://store.steampowered.com/app/2667120) (85% of 1,869) | Board pegs; count [?] | Follow the ball | Ball-hits-peg chains | Large | Unlocking more items makes runs worse; little information, players ask for a glossary |
| [Nubby's Number Factory](https://store.steampowered.com/app/3191030) (97% of 17,355) | Numbered slots, at least 7 [[W]](https://grindnstrat.com/nubbys-number-factory-items); total [?] | Numbered slots | Force-trigger slot N, retrigger | Extreme, absurd on purpose | A handful of items decide the run |
| [The Loopler](https://store.steampowered.com/app/4150860) (89% of 902) | Gate slots vary by track | A car physically drives through the gates in order | Gate order, trigger other cards | Extreme | Stats not explained; too few ways to scale, so a bad first three rounds kills the run |
| [Q-UP](https://store.steampowered.com/app/3730790) (93% of 1,157) | Geometric skill board; size [?] | Weak | Recursive triggers | Extreme | **No way to debug: players asked to step forward and backward through the chain** |
| [Wireworks](https://store.steampowered.com/app/4206270) (89% of 678) | Module board, several boards late | Wires, all the same colour | Splitters, mana loops | Large, tanks the frame rate | **Watching instead of playing during waves**; wires hard to follow; thin content |
| [Noita wands](https://noita.wiki.gg/wiki/Guide:_Wand_Mechanics) | Varies | Left to right; a modifier affects the next spell | Modifier + multicast + trigger | Large | Rules need a wiki [I] |

### 2.2 What this means for floors [I]

**Slot count.** Hits run on 5 to 10 active slots. Suggested: start with 3 floors, reach 6-8 in mid-game, cap near 10-12. Above that, the pulse takes too long to read and to travel. If the story needs hundreds of metres, make lower storeys "foundation" that adds height and a flat bonus but does not trigger.

**One rule for order.** Always bottom to top, one floor at a time, no exceptions and no hidden phases. Balatro's own exceptions (some jokers fire while cards score) are what its [forum threads](https://steamcommunity.com/app/2379780/discussions/0/4634862878162187094) argue about.

**The basic lesson players must feel.** Same two pieces, different order: 10 x 2 + 20 = 40, but (10 + 20) x 2 = 60 ([worked example](https://balatrocalculator-blog.pages.dev/blog/balatro-joker-order-guide/)). Teach exactly this with the first three floors.

**Trigger types ranked by combo value:**
1. *Add to the pulse* (charge). The base everything else needs.
2. *Multiply the pulse*. Wants to be high.
3. *Repeat the floor below*. Best single source of discovery, and cheap to understand.
4. *Do something when the pulse is at least N*. Gives a target.
5. *When damaged, or when dropped by one*. Uses our unique bottom-eaten rule.
6. *When toppled*. Feeds the prestige.
7. *Send the pulse back down once*. Late and rare. Must be limited to once per pulse, or it loops forever.

**The tension that is only ours.** A multiplier wants to sit on top, where flyers hit. Tough floors want to sit at the bottom, where the pulse is still weak. When the bottom floor dies, the chain loses its first step. That trade-off is the actual game, so show it in the UI: next floor to die, and what the pulse will be without it.

**Scaling guard.** Six x2 floors is 64x, and one "repeat below" on top makes 128x. Balatro's whole normal run is about 167x growth in target. So keep x2 rare or make it "+100% of base", and give enemies HP steps of roughly 2-2.7x early and 1.4-1.8x late.

**Avoid these reported failures:**
- Speed plus repeat beating everything (Oaken Tower). Put a hard floor on pulse interval.
- Unlocks that dilute the pool (Luck be a Landlord, Ballionaire, Monsters are Coming). Each unlock should be selectable, not shuffled in. Monsters are Coming regained goodwill after letting players remove items from the pool. [R]
- No explanation of the result (Q-UP, The Loopler, Ballionaire). Ship a **preview pulse** that steps floor by floor and prints the number at each floor. The code for the real pulse can drive it.
- Wasted input. Clicking divides people: a Tower Wizard reviewer calls repeated clicking dated, and Wireworks reviewers miss having something to do. Suggested: the tower sends a weak pulse by itself, and a click sends a strong one on a short recharge. Timing should matter, and mashing should not.

---

## 3. Making wobble fun, not frustrating

### Evidence
- **Tricky Towers**: the wobble at weak points is the selling point, but one critic says watching a careful tower fall never gets less annoying (search excerpt, outlet not confirmed [?]), and solo play is where frustration shows ([Steam reviews](https://steamcommunity.com/app/437920/negativereviews/?browsefilter=toprated)). Collapse is funnier when it happens to a friend.
- **Tower Lab**: a reviewer wants physics to be deterministic and puzzle-like instead of layered with luck; others report enemies thrown the wrong way. [[R]](https://steamcommunity.com/app/3084810/negativereviews/?browsefilter=toprated)
- **Toybox Tower**: polished art, but players did not know why they lost. [W]
- **Jenga writing**: the tension comes from the slow build and the wait to see if it holds, and the fall shapes the whole design ([discussion](https://www.enworld.org/forum/showthread.php?p=7592256)). Difficulty rises every turn with no way back, which suits a loser among friends better than a solo player. [I]
- **Tower of Power**: when a section fails, you keep everything above it. Players called it satisfying, though too easy. [W]
- **Stack / Tower Bloxx**: a perfect drop is rewarded with growth or a combo rather than only punishing misses ([Stack](https://gamedeveloper.com/design/admiring-the-game-design-in-hyper-casual-games), [Tower Bloxx](https://www.gamezebo.com/reviews/tower-bloxx-deluxe-review/)).
- **Cataclismo**: height gives strength, so building tall is a choice with a reason. [R]

### Rules to use [I]
1. **Fake the wobble.** Draw it with a spring curve per floor. Never let a random simulation decide a loss.
2. **Wobble is a health bar.** Small sway is healthy, lean toward the damaged side means trouble, creaks and dust come before a break.
3. **The fall is always announced** and always has a cause the player can name.
4. **A break costs one floor, never the run.** The drop itself should help: a landing shockwave that hurts whatever was chewing.
5. **Turn the big fall into the player's button.** You choose when to topple and which way. The taller the tower and the bigger the crowd, the better the payout. This is the one collapse idea I did not find anywhere.
6. **Reward good placement, do not punish bad placement.** A neat drop gives a small bonus; a sloppy one only looks funnier.
7. **Keep rebuilding fast.** After a topple, the player should be back at three floors and shooting within about ten seconds. Totem Topple's waiting is the counter-example.
8. **Offer reduced shake and reduced flashing.** Flashing drew complaints in Nodebuster and Booster Pack Heroes, including health problems. [R]

---

## 4. Session length, waves, difficulty

### Our numbers
60-80 minutes over 20-25 runs is **2.4 to 4 minutes per run including the skill tree**. That leaves roughly 90-150 seconds of combat plus 30-60 seconds in the tree. [I, arithmetic]

### What players complain about

| Complaint | Where | Rule for us [I] |
|---|---|---|
| Same few levels replayed for currency | Outhold (10 levels), Sir, We Have an Orc Problem (about 11), Infinitode 2, Tangy TD (8) | Climb one continuous height. Each run should show a new storey, enemy or floor type |
| New level feels like a reset | The Tower Must Fall | Start each run visibly stronger: a taller foundation or a free first floor |
| A run that is fine, then dies in seconds | Tower Dominion (around wave 30), Towers of Babble (one wave to the next) | HP rises smoothly. Announce each new threat type one wave early |
| Boss that needs one build | Tiny Fortress (third boss), Epic Auto Towers (first boss), Tangy TD (level 7) | Bosses test height and timing, not one specific floor |
| Tree looks like choice but is a line | Outhold, The Tower Must Fall, A Game About Feeding A Black Hole | At least two affordable, different buys after every run. New verbs before +10% nodes |
| Tree of plain percentages | Tangy TD, Rogue Tower, Tower Wizard | Tree unlocks floors and pulse rules |
| Won already, but must wait for the end | Creeper World 4 (first minutes interesting, long cleanup), The King is Watching | Allow early topple at full value |
| No save in the middle of a run | The King is Watching (later fixed), Monsters are Coming | Runs of about 2 minutes make this harmless |
| Game plays itself late | Nodebuster, Here Comes the Horde, Booster Pack Heroes | The strong pulse stays manual to the end |
| Too short | Almost every short incremental | Unavoidable. An honest ending plus an endless mode is received well (Booster Pack Heroes, Tower Wizard) |

### Useful reference lengths
Tower Wizard about 4-7 hours, Nodebuster about 3-4.5 hours, Outhold about 4 hours for the main levels, Sir, We Have an Orc Problem about 5-7 hours. All are from reviewers' own statements. [R] I found **no published per-run lengths**, so the 90-150 second target is my arithmetic, not a benchmark.

---

## 5. The catalogue

### 5.1 Which twists succeed

Read this as a pattern in a small sample, not proof. [I]

- **Borrow a building verb people already love.** Tetris walls: Emberward 96%. Spelling words: Towers of Babble 97%. Match-3: Titanium Court 94%. Opening card packs: Booster Pack Heroes 95%. Turn-based tiny tactics: Gnomes 94%.
- **Give the player a body or a gaze.** Thronefall 95%, The King is Watching 90%.
- **Break the numbers openly.** 9 Kings 92%, Nubby 97%.
- **Lower scores:** physics decides (Tower Lab 71%), stack-and-collapse with no engine (The Tower Must Fall 74%), one tower with no twist (One Tower Defense 44%, Tower Lords 41%).

For us: "stack" is the verb, but **the pulse is what makes the numbers break**. Without it we land in the low group.

The twist and decision columns below mix store text with background knowledge [K]. Praise and complaints are from the review sample unless linked otherwise.

### 5.2 Classics

| Game | Twist people name | Where decisions are | Praise | Common complaint |
|---|---|---|---|---|
| [Bloons TD 6](https://store.steampowered.com/app/960090) 97% of 235,596 | Deep upgrade paths under a silly theme | Tower mix, upgrade path, hero | Depth, endless updates | Microtransactions in a paid game |
| [Kingdom Rush 5](https://store.steampowered.com/app/2849080) 85% of 1,966; [KR6 Genesis](https://store.steampowered.com/app/4259190) 93% of 1,274 | Fixed sockets, blockers, heroes | Socket choice, ability timing | Craft, charm | KR5 short for its price; KR6 levels that demand certain builds |
| [Plants vs. Zombies](https://store.steampowered.com/app/3590) 98% of 43,994; [Replanted](https://store.steampowered.com/app/3654560) 65% of 3,422 | Lanes, characters as towers, sun economy | Seed choice, lane timing | Personality, clarity | Old version: low resolution. Replanted: AI upscaling, online requirement |
| [Defense Grid](https://store.steampowered.com/app/18500) 96% of 3,450 | Enemies steal cores and must walk back | Shaping the route | Tight levels | One right answer; the cannon dominates |
| [Orcs Must Die! 3](https://store.steampowered.com/app/1522820) 85% of 5,011; [Deathtrap](https://store.steampowered.com/app/2273980) 72% of 2,437 | You fight in third person among traps | Trap combos and aim | Slapstick, co-op | Traps feel weak; Deathtrap leans on four players and grind |
| [Dungeon Defenders](https://store.steampowered.com/app/65800) 92% of 8,899 | TD plus loot RPG | Hero build, tower stats | Co-op loot | Stretched grind, paid add-ons |
| [GemCraft Frostborn Wrath](https://store.steampowered.com/app/1106530) 87% of 2,031 | Combine gems, socket them anywhere | Gem recipe, risk for reward | Depth, big numbers | Grind and difficulty, eased by a patch |
| [Infinitode 2](https://store.steampowered.com/app/937310) 88% of 1,496 | Huge research tree | Tree and map mining | Systems depth | Replaying old levels for resources |
| [Mindustry](https://store.steampowered.com/app/1127400) 94% of 10,004 | Factory feeds the turrets | Logistics | Scope, price | Uneven difficulty, poor explanation |
| [Creeper World 4](https://store.steampowered.com/app/848480) 94% of 3,886 | The enemy is a fluid | Front line and supply | Unique enemy | Solved early, then long cleanup |
| [Legion TD 2](https://store.steampowered.com/app/469600) 87% of 6,598 | Towers are units; you send monsters to rivals | Economy versus defense | Competitive depth | Always online, settled meta |
| [Element TD 2](https://store.steampowered.com/app/1018830) 90% of 1,664 | Pick elements, combine them | Element order | Replay value | Unclear UI, forced respec |
| [Dungeon Warfare 2](https://store.steampowered.com/app/698540) 89% of 1,140 | Traps that throw enemies around | Trap placement | Physical comedy | Too many disrupting enemies |
| [Bad North](https://store.steampowered.com/app/688420) 94% of 5,795 | Tiny islands, few squads, no towers | Where to stand | Elegance, short battles | Little variety |
| [Anomaly: Warzone Earth](https://store.steampowered.com/app/91200) 85% of 1,018 | You are the attackers | Route and unit order | Fresh reversal | Becomes a slow escort mission |
| [Arknights](https://www.gamegrin.com/mobile/arknights-review/) (mobile) | Operators as towers with facing and block count [K] | Deploy timing | Puzzle quality, story | Stamina and gacha |
| [Random Dice](https://gamebrain.co/game/random-dice-defense) (mobile) | Merge random dice | Merge or keep | Quick matches | Pay to win |
| [The Tower](https://apps.apple.com/ie/app/id1575590830?l=en-gb) (mobile) | One tower, long idle growth | Upgrade order | Long-term growth [K] | Slow progress; only a weak source found |
| [Grow Castle](https://m-s-y.com/en/app/review/grow-castle/) (mobile) | A castle that gains hero slots | Team of heroes, tap skills | Visible growth | Grind from about level 400, lost saves |

### 5.3 2022-2026

| Game | Twist people name | Where decisions are | Praise | Common complaint |
|---|---|---|---|---|
| [Thronefall](https://store.steampowered.com/app/2239150) 95% of 11,312 | A king on a horse, one coin currency | What to build by day, where to ride at night | Minimalism | Fixed build spots; levels blur together |
| [Emberward](https://store.steampowered.com/app/2459550) 96% of 2,955 | Tetris walls build the maze | Wall shape | Polish, puzzle feel | Too many pieces, upgrades not felt |
| [Rogue Tower](https://store.steampowered.com/app/1843760) 80% of 4,402 | The path keeps growing | Where to extend | Escalation | Updates that punished strong builds; bland tree |
| [Isle of Arrows](https://store.steampowered.com/app/1946970) 80% of 943 | Tile-laying as TD | Tile placement | Calm puzzle | Losing to bad draws |
| [Nordhold](https://store.steampowered.com/app/3028310) 84% of 1,505 | City economy between waves | Workers, reroll, path | Depth | No room to experiment |
| [Tower Dominion](https://store.steampowered.com/app/3226530) 86% of 2,868 | You draw the terrain and the front | Tile direction, height | Replay value | Luck, sudden death near the end |
| [9 Kings](https://store.steampowered.com/app/2784470) 92% of 11,844 | Tiny grid, absurd scaling | Neighbour buffs | Breaking the game | Build locked early |
| [The King is Watching](https://store.steampowered.com/app/2753900) 90% of 3,630 | Buildings only work while you look at them | Moving the gaze | One brilliant rule | Slow meta-progress; no mid-run save at launch |
| [MINOS](https://store.steampowered.com/app/3181650) 88% of 578 | You are the Minotaur | Rebuild the maze every wave | Puzzle planning | Hidden rules, enemies that disarm everything |
| [Monsters are Coming!](https://store.steampowered.com/app/2934220) 81% of 1,407 (the "Rock & Road" subtitle was not on the page name I read) | The city walks | Escort, gather, attach towers | Moving-fortress idea | Difficulty spikes, diluted pool, early DLC |
| [Cataclismo](https://store.steampowered.com/app/1422440) 88% of 2,363 | Brick-by-brick castles, height is power | Architecture | Creativity | Late-game bugs and target selection |
| [Outhold](https://store.steampowered.com/app/3767740) 86% of 1,092 | Minimal TD where the tree is the game | Free respec builds | Clear effects, build saves | Ten levels; turns into find-the-solution |
| [Sir, We Have an Orc Problem](https://store.steampowered.com/app/4594150) 85% of 3,318 | Orcs flow like liquid | Placement against a flood | Spectacle | Few maps, repeat grind |
| [Booster Pack Heroes](https://store.steampowered.com/app/4618570) 95% of 2,812 | Units come from card packs | Little; pack and tree order | Always something new until it ends | Feels scripted, no real build |
| [Tangy TD](https://store.steampowered.com/app/2245620) 89% of 1,669 | Give items to towers | Item and class builds | Big damage, developer's story | Few levels; players say it was abandoned |
| [Tiny Fortress](https://store.steampowered.com/app/4352900) 94% of 391 | Compact TD with a clean tree | Placement, tree | Pace neither slow nor fast | Third boss wall |
| [Dome Keeper](https://store.steampowered.com/app/1637320) 93% of 12,233 | Dig, then run home | How long to stay out | Tension | Runs feel alike |
| [Heretic's Fork](https://store.steampowered.com/app/2181610) 85% of 1,882 | One Hell tower run from an office PC | Cards | Style | Shallow, narrow builds |

### 5.4 Late 2025-2026 hits not on the original list

| Game | Rating | Twist |
|---|---|---|
| [Towers of Babble](https://store.steampowered.com/app/4984400) (10 Nov 2026) | 97% of 1,095 | Spell words; each noun is a tower |
| [Zombies Aren't Real](https://store.steampowered.com/app/5185890) (13 Nov 2026) | 95% of 3,863 | Outbreak simulation on real maps |
| [Titanium Court](https://store.steampowered.com/app/2364580) (23 Apr 2026) | 94% of 1,370 | Match-3 shapes the battlefield |
| [We March as One](https://store.steampowered.com/app/5189160) (13 Nov 2026) | 94% of 533 | Paint an army; incremental |
| [Here Comes the Horde](https://store.steampowered.com/app/5066010) (16 Nov 2026) | 86% of 1,275 | Armies as towers; incremental |
| [Zero Stress King](https://store.steampowered.com/app/4271160) (30 Mar 2026) | 89% of 1,145 | TD you cannot lose; incremental |
| [Slotbound](https://store.steampowered.com/app/4459590) (12 Nov 2026) | 90% of 777 | Slot machine summons units |
| [Skewer Squad](https://store.steampowered.com/app/3926160) (1 Feb 2026) | 88% of 425 | Food threaded on a skewer is the tower. Worth a look for stack readability |
| [Water TD](https://store.steampowered.com/app/5295330) (13 Nov 2026) | 86% of 256 | The enemy is real water |
| [Gnomes](https://store.steampowered.com/app/3133060) (4 Apr 2025) | 94% of 1,815 | Turn-based TD with farming |

---

## 6. Recommendation [I]

**Go, with the pulse as the hero and four changes.**

1. **Pulse first.** Show the number on the pulse, raise the sound pitch per floor, and end at the top with a release. No other tower game does this.
2. **Make the bottom-eaten rule edit the combo.** Salvo Spire has the drop. It does not describe a chain that changes because of it.
3. **Topple is a move, not a loss.** Aim it, get paid for height and crowd, then buy from the tree. This also hides the prestige inside the fun part.
4. **Ship the preview pulse from day one.** It answers the loudest complaint about this kind of engine.

**Biggest risks**
- Someone compares it with The Tower Must Fall. The answer has to be visible in the first ten seconds.
- Salvo Spire releases in March 2027. If our build is public later than that, the bottom-floor drop will look borrowed.
- Repeat plus multiply breaks the balance. Cap both from the first prototype.

---

## 7. Not verified

- TDS - Tower Destiny Survive: whether sections fall when a lower one is destroyed.
- Salvo Spire: everything is from its store text. No demo or independent coverage found. It may slip or change.
- TOTEMYTH: one review, so nothing on quality.
- Exact active-slot counts for Super Auto Pets, Peglin, Ballionaire, Nubby and Q-UP. Luck be a Landlord sources disagree.
- How collapse works inside Toybox Tower and Spire Siege.
- The original Kingdom Rush was not looked up separately; KR5 and KR6 stand in for the series.
- The Tower (mobile), Random Dice and Arknights rest on articles and aggregators, not on a review sample.
- Pages that refused access: Nintendo Life and Bonus Stage on Totem Topple, Push Square on Tricky Towers, Goonhammer on Nubby. The 2/10 Nintendo Life score is from a search excerpt and [OpenCritic](https://opencritic.com/game/2033/-).
- No source gave per-run lengths for comparable incrementals.
