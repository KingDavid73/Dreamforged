# Dreamforged 0.12.0 encounters

At the Crawler preset, expect roughly one or two named enemies among the inhabitants of a generated floor. A floor can have none. The guardian on every third floor is a separate encounter. The director spends rising pressure on fuller groups, and deeper runs give each promoted enemy a better chance of having two or three powers.

## What the reference games do

In Diablo, a named enemy can depend on whether its underlying species was selected for that dungeon level. Multiple names can share one species. Quest encounters and authored areas have additional rules. [Jarulf’s Guide, sections 5.3.2, 5.4 and 5.6.2](https://wheybags.gitlab.io/jarulfs-guide/) gives the appearance probabilities and roster. The [DevilutionX implementation](https://github.com/diasurgical/DevilutionX/blob/master/Source/monster.cpp) also shows separate handling for quest monsters and special areas.

These estimates sum the guide's rounded species probabilities once per eligible name. For instance, floor 2 has two names tied to the same zombie roll. Expected counts add even when appearances are correlated. This calculation excludes separate quest bosses, minions and other scripted placements.

| Original Diablo level | Percentages summed for roster names | Estimated mean number of names |
| --- | --- | ---: |
| 2 | 5 × 20 + 28 + 2 × 18 | 1.64 |
| 3 | 15 + 24 + 20 + 13 + 14 + 13 + 24 + 11 | 1.34 |
| 7 | 20 + 20 + 20 + 15 | 0.75 |
| 11 | 14 + 19 | 0.33 |

The examples show why a universal count per floor would be misleading. For Dreamforged, the design target is an average of 1–1.5 ambient promotions, at most two across ambient enemies and reinforcements, and one additional guardian on its scheduled floor.

[Blizzard’s Arreat Summit](https://classic.battle.net/diablo2exp/monsters/bonus.shtml) describes Diablo II's separate Champion and Unique packs. The 20% Champion figure applies to special pack selection, and Champions appear in groups of two to four. Dreamforged uses individual rank rolls, so a direct per-enemy translation would make named enemies much too common. [Michael Booth’s Valve presentation](https://cdn.cloudflare.steamstatic.com/apps/valve/2009/ai_systems_of_l4d_mike_booth.pdf#page=91) shows the alternating build, peak, fade and rest phases. The dungeon keeps those phases and gives a depleted player recovery before the next wave.

## Playing the new build

| Setting or situation | Behavior |
| --- | --- |
| Crawler / Balanced | 8% / 5% base promotion chance for ordinary eligible actors. Testing keeps 50%. Custom keeps its explicit percentage, including zero. |
| Wilderness | Default 45% base roll every five seconds of eligible travel, rising to 95% with pressure. Groups request 3–5 enemies at low pressure and five at full pressure. A missed special requests a full ordinary group within budget. Terrain, danger, respite, nearby threats and the World Boss lock still constrain placement. |
| Encounter density and outdoor threat budget | Both controls are available in the settings menu. Density × intensity × base budget rounds to nine default outdoor threat points, capped at 27. Zero budget stops new pack and den requests. Nearby exterior cells share the live threat count. Normal hostile interiors use density × intensity × interior budget, up to 36 additions. Generated floors use their own caps. |
| Dense generated floor | Random promotion chance caps at 5.5%. Two random promotions may be committed over the lifetime of a floor. Existing saves keep committed decisions and inhabitants. |
| Rank after promotion | After any applicable World Boss roll, the default conditional Unique chance grows from 5% to 15%. The remaining enemies roll Elite at 25–50%, otherwise Champion. The stronger of prepared enemy level and depth drives this progression, reaching its maximum at level 51 or depth 31. Maximum outdoor pressure contributes up to 40% of the progression range. Zero disables the corresponding random rank. Forced bosses and fixed-rank encounters retain their own rules. |
| Reinforcements | Build requests up to two enemies, with nine seconds between successful groups. Peak requests up to three, with a six-second delay. Nearby limits of eight and twelve include incoming attackers. Six live reinforcements, 48 live floor actors and 96 lifetime actors remain the upper bounds. |
| Recovery | The 25-second quiet period starts when nearby threats fall to two or fewer with none incoming. Low health or heavy recent injury blocks further pressure. A guardian has at most four adds and grants 35 seconds of recovery on defeat. |

When only one ordinary native species fits a theme's strength band, the nearest alternative gets a 20% share of native choices. This gives early Dwemer and Daedric floors a second creature and keeps later cycles varied. Optional creatures still need to pass the original strict checks and compete for a separate 25% share when available. Guardians continue to draw from their curated tables. Ordinary wilderness packs reject identifiers for domestic, pack and dead creatures. Themed outdoor encounters retain the requested family when the player is the anchor.

## Measurements

The stock and full-suite runs produced identical deterministic samples. Each row below uses 20,000 otherwise eligible wilderness checks at fixed pressure. These samples compare the previous 0.11.7 group and promotion formulas against the new default policy with matched random inputs. They exclude den and special substitutions, capacity reductions, terrain, recovery and scheduled bosses. They predict requested composition. Actual encounters per minute will depend on movement and combat.

| Pressure | Old ordinary | New ordinary | Old promoted | New promoted |
| ---: | ---: | ---: | ---: | ---: |
| 0 | 23,295 | 33,054 | 4,585 | 2,921 |
| 50 | 39,534 | 78,539 | 19,861 | 6,782 |
| 100 | 28,399 | 87,286 | 28,620 | 7,484 |

The ambient simulation used 3,000 floors per depth with equal level inputs, isolating the effect of depth. Each sample uses the floor's ambient target and lifetime promotion cap before reinforcements or guardians.

| Depth | Initial population | Old mean names | New mean names | New Champions / Elites / Uniques | Elite or Unique among promotions |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 24 | 1.430 | 1.108 | 2,367 / 816 / 141 | 28.8% |
| 31 | 32 | 1.651 | 1.344 | 1,758 / 1,692 / 583 | 56.4% |

The [stock](tests/encounter-sample-stock-pass.txt) and [full-suite](tests/encounter-sample-full-pass.txt) logs include species variety checks for all four themes, repeated cycles and depth 121, safety filters, budgets and rank controls. The two catalogs admitted 12 and 134 optional archetypes respectively, including those from official expansions.

In separate live runs, each engine checked 500 actual ordinary deaths and 2,000 promotion decisions through the real encounter handler, in four controlled cohorts of 500. The [stock run](tests/encounter-live-stock-pass.txt) counted 47 and 41 promotions at low and high world pressure, then 19 and 19 in capped early and deep cohorts. [Full-suite Isowind](tests/encounter-live-full-pass.txt) counted 51, 41, 17 and 18. The small differences between these samples are expected. Each actor's observed decision matched its own deterministic gate and rank rolls.

The [moving wilderness probe](tests/encounter-travel-stock-pass.txt) on stock OpenMW held requests at zero budget, then placed five of five requested enemies at full pressure after restoring the default budget. It used a protected player, measured teleport steps and disabled settlement suppression and random World Bosses. The [stock dungeon traversal](tests/encounter-density-stock-pass.txt) recorded two waves, four arrivals, peak nearby population twelve and about 3,491 units walked. It verified low-health protection, recovery, portal return, save/load, four guardian adds, placement clearance and populated floors through depth 30. These automated probes leave subjective difficulty and long-session performance for playtesting.

## Selection performance

The wilderness selector reuses up to 64 lists keyed by family, level and filters. It uses the nearest same-family strength when no species fits the preferred range. Floor selection retains only the latest band and cumulative weights per theme and role. Pool refreshes or script rebinding clear the corresponding caches. Placement now reads live positions once per batch and only builds detailed candidate records when director debugging is on. Dens share one active-actor lookup per update.

On stock OpenMW, the same warm test measured the median of five batches, run sequentially on [installed 0.11.7](tests/encounter-bench-old-pass.txt) and the [0.12.0 development build](tests/encounter-bench-new-pass.txt).

| Repeated operation | 0.11.7 | 0.12.0 |
| --- | ---: | ---: |
| 400 wilderness choices, same level and filters | 412.00 ms | 0.83 ms |
| 10,000 cave choices at depth 13 | 7.77 ms | 2.46 ms |

The timing includes the settings lookup improvements. Repeated same-band choices favor the cache. A first catalog build, navigation, rendering, actor creation and overall frame rate are outside this measurement.

To reproduce, use an isolated new-game profile with the official masters, Dreamforged and the repository tests directory. Include one of `encounter-tuning.omwscripts`, `encounter-benchmark.omwscripts`, `encounter-travel.omwscripts`, `rng-live.omwscripts` or `density-test.omwscripts` after the mod. Start in `Seyda Neen, Shrine of the Unending Dream` with the menu skipped. The density test creates and reloads its own isolated fixture. For the benchmark comparison, change only the Dreamforged runtime directory between runs.
