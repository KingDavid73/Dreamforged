# Dreamforged 0.12.0 reward tuning

Ordinary enemies usually leave only their native inventory. When a Dreamforged reward appears, a potion, scroll or ammunition bundle is the most common result. A Champion or Elite earns one primary roll. A Unique or World Boss can also earn one supporting piece, capped at Rare. **Only the primary can be Legendary or higher.** The default ground option applies to all these rewards and spell tomes. Disable it to place new rewards on the corpse.

## Reference points

- [Jarulf’s Guide to Diablo and Hellfire, §3.8](https://wheybags.gitlab.io/jarulfs-guide/) reports 59% empty, 30.3% gold and 10.7% item outcomes for an ordinary monster, with exceptions by species. A unique monster drops an eligible item or book. The later 16% versus 2% unique check is conditional on reaching the magical-item step and finding a valid base and level. Directly copying those percentages into a per-kill table would greatly overstate the odds.
- In [Hrus’s Diablo II v1.11 Magic Find Guide](https://diablo2.diablowiki.net/Magic_Find_Guide_by_Hrus), the solo Act 1 Hell melee example assigns 100 of 160 weight to nothing and 16 to equipment. This gives 62.5% and 10% respectively. Other monster classes, party size and special boss tables change those numbers. The guide describes ordinary Unique bosses with one item and potions, standard Super Uniques with two items and potions, and separate Act boss rules.
- [Blizzard’s Arreat Summit](https://classic.battle.net/diablo2exp/items/magic/magicfind.shtml) distinguishes base selection from quality and describes diminishing returns for the highest qualities. In Dreamforged, level and depth increase quality within bounds. A big saved reserve can improve a roll without producing extra top-tier slots.

These are reference points for a single-player Morrowind mod. Dreamforged adds rewards on top of native loot, has a separate coin economy and generates dense reinforcement waves. Its rates below are design choices. The historical percentages refer to the named game versions and examples.

## Implemented rates

Crawler ordinary equipment starts at 10.5% of eligible kills and caps at 14% at actor level 101. Balanced spans 3.6–4.8%. Custom intensity zero disables ordinary equipment. The pre-existing dense-floor eligibility factor of 4 divided by the ambient target still applies to ordinary actors. At 24 ambient actors this gives about 1.75% equipment rolls per early ordinary kill, before any tome substitution. Promotions and scheduled guardians bypass that factor.

Healing, other supplies and ammunition share one additional stack roll. Their default weights are 65, 25 and 15. Marksman skill raises the ammo weight, and equipped or carried launchers set the projectile type. The chance for a stack starts around 26% on an eligible ordinary world kill and 45% on an eligible dense-floor kill at low Marksman skill and default intensity. The respective caps are 40% and 65%. Setting a category to zero disables it. Eligible weapon rolls up to Rare have a small chance to become an unknown spell tome. Boss rewards never convert.

The table gives cumulative chances for the **primary** roll at minimum and maximum reward power. Each range spans power 0 to 100. Ordinary enemies must first pass the equipment gate.

| Enemy | Rare or higher | Legendary or higher | Relic or higher | Mythic | Second piece |
| --- | ---: | ---: | ---: | ---: | ---: |
| Ordinary | 7–17% | 0.1–0.6% | 0.01–0.12% | 0 | 0 |
| Champion | 24–48% | 0.4–2.7% | 0.06–0.60% | 0 | 0 |
| Elite | 52–76% | 1.4–7% | 0.2–2% | 0 | 0 |
| Unique | 85–100% | 4.3–14% | 1.2–4% | 0 | 10–20% |
| World Boss | 100% | 19–39% | 7.5–16% | 2–6% | 35–50% |

Reward power adds 0.75 per actor level above one (maximum 70), 0.6 per depth beyond the first (maximum 18), up to eight points from configured enemy health and damage, and at most 15 points from adaptive reserve spending. The final value stops at 100. The actor’s stored level already reflects progression, so this calculation avoids another scan of player gear. Boss primary rewards start at Rare. Their supporting piece is Uncommon or Rare. A Unique primary starts at Uncommon. Increasing power closes the gap to a rarer primary while preserving low-probability exceptional results early on.

## Evidence

The [0.11.7 sample](tests/rng-kernel-results.json) and [0.12.0 sample](tests/rewards-012-kernel-results.json) each include 50 cohorts of 10,000 trials through production reward functions. The following cold-reserve rows show mean planned pieces per defeated actor of that rank. Plan counts precede tome conversion, record reuse and delivery. The simulated level-16, gear-34 profile uses fixed inputs from the historical [baseline](BALANCE-BASELINE.md).

| Scenario | 0.11.7 | 0.12.0 | New kills with Legendary or higher |
| --- | ---: | ---: | ---: |
| Early world ordinary | 0.1210 | 0.1047 | 0.02% |
| Early dense ordinary | 0.0240 | 0.0207 | 0 in sample |
| Early dense boss | 3.2432 | 1.3537 | 20.10% |
| Level 16, dense depth 6, Unique | 3.4281 | 1.1304 | 7.30% |
| Late dense Champion | 1.9996 | 1.0000 | 2.50% |
| Late dense Elite | 2.5099 | 1.0000 | 6.30% |
| Late dense Unique | 3.4904 | 1.1888 | 12.98% |
| Late dense boss | 4.5229 | 1.4932 | 36.49% |

No trial produced two Legendary-or-higher pieces, including the cohorts starting with 125.98 reserve. The early and late dense boss samples yielded 223 and 534 Mythics respectively per 10,000 plans. Zero observations of very rare events in a small cohort remain possible.

The [stock OpenMW 0.51 probe](tests/rewards-012-stock-pass.txt) also checked 250,000 packages at extreme and ordinary power values, then killed 400 real actors in a controlled arena. Among 240 ordinary kills without the dense-floor gate, 164 had no generated reward, 65 produced a supply stack and 21 produced equipment or a tome. Some kills produced both. The other 160 kills used forced ranks, including 40 World Bosses, and boosted selected weights to exercise each delivery route. The final 40 tested the corpse fallback. The probe verified no duplicated rewards, distinct fan indices, zero generated value and the tier/slot limits. The per-rank samples are scripted regression checks. Human combat feel, sell prices from external mods and long-run campaign rates require playtesting.

Run [rewards-012.omwscripts](tests/rewards-012.omwscripts) after the production scripts with repository test data in an isolated new-game profile. For the conditional sample, run `node tools/build_balance_overlay.cjs` and load the resulting test-only overlay with [rng-kernel.omwscripts](tests/rng-kernel.omwscripts). Test profiles and their user data stay outside the release.

## Save, economy and performance details

New generated potions, scrolls, ammo bundles and spell tomes carry zero gold value. Ammo uses cached copies of safe templates. Native records keep their original values. Existing saved tomes retain their spell mapping even when a new zero-value copy replaces the drop template. Existing items, forge coins, merchants and committed rewards persist.

At the procedural generation limit, reuse requires zero-value metadata and matching rarity. A saved Mythic cannot stand in for a Relic. Signature rolls prefer the same signature and may reuse regular gear of the same rarity. A missing compatible tier or required base can leave a slot empty at the cap. Failed reforges keep their refund path. Mythics use a separate definition-and-level cache. Generated NPC loadouts, pre-existing container rolls, broker exchanges and native loot are outside the enemy death plan.

Base items are indexed by quality, family and subtype on first use. Subsequent choices avoid two full catalog scans and temporary regrouping per item. The index rebuilds when the pool refreshes. Launcher inventory scans now happen only on successful ammunition rolls. The tests verify behavior rather than a specific frame-rate gain.
