# Dreamforged 0.12.0 play and performance notes

The goal is a denser fight, fewer interruptions to inspect loot and a reason to care about a named enemy. [Encounters](ENCOUNTER-TUNING.md), [rewards](LOOT-TUNING.md) and [equipment](GEAR-DESIGN.md) cover the reference games, rules, measurements and limitations. All probabilities in Dreamforged are our tuning choices.

## Read a fight

A new Champion has one power, an Elite two, a Unique three and a World Boss six. Each family favors four traits. For a first pick, each of those traits has triple the weight of another allowed trait. The same preference applies to the remaining compatible options on subsequent draws.

| Family | Favored traits |
| --- | --- |
| Beast | Venom-Weaver, Huntsman, Red Hunger, Mist-Stalker |
| Undead | Rimebound, Hush-Woven, Void-Warded, Life-Drinker |
| Construct | Storm-Crowned, Spellbreaker, Juggernaut, War-Blessed |
| Daedra | Ashbrand, Aether-Hungry, War-Blessed, Void-Warded |
| NPC | Huntsman, Spellbreaker, Juggernaut, War-Blessed |

A roll excludes duplicate primary effects, repeated on-hit effects, the combination of silence with blind and both fatigue-drain traits. The selection uses a finite pool. The two life-steal traits cannot occur together. Existing saved enemies keep their traits. Near a boss the health bar can flag two threats, prioritizing reflect, silence and blind, when space permits. At distance it retains the range. Aim at a promoted corpse for the complete list.

[Blizzard's monster guide](https://classic.battle.net/diablo2exp/monsters/basics.shtml) describes how rank, additional abilities and visual cues distinguish threats. We used conditional rank growth and concise warnings so a player can decide which enemy to target first. [Blizzard's Loot Reborn notes](https://news.blizzard.com/en-us/article/24077223/galvanize-your-legend-in-season-4-loot-reborn) discuss reducing sorting and making individual affixes easier to evaluate. This release limits duplicate powers and gives the three named weapon designs clear uses and costs.

## Find a drop

Use **Drop generated rewards on the ground**, **Show generated loot labels** and **Colored light on ground loot** in Dreamforged's loot settings. All default on. The first toggle can put new rewards back on corpses. The other two control labels and lights separately. No auto-pickup was added. Activate a physical item as usual. Generated spell tomes still teach their spell when used or picked up.

| What fell | Color | Light on new drops |
| --- | --- | --- |
| Supplies, ammunition or tome | Warm neutral | No |
| Common | Gray | No |
| Uncommon | Green | Yes |
| Rare | Blue | Yes |
| Epic | Purple | Yes |
| Legendary | Orange | Yes |
| Relic | Gold | Yes |
| Mythic | Rose | Yes |

Only unclaimed rewards tracked by Dreamforged receive labels. Native items, broker deliveries and reforges stay out of this system. The player receives up to twelve nearby candidates per scan, sorted by rarity then distance. The HUD shows up to six at once and stacks up to three rows at a spot. Move or pick up a stack to reveal others. Labels yield to menus. Aiming at generated equipment shows a short preview with target cards enabled. The [Last Epoch patch notes](https://forum.lastepoch.com/t/last-epoch-shattered-omens-patch-notes/80571/) informed the separation of loot text from other highlights.

The local helper tests the ground under each fan position, stepping back toward the corpse if a wall, ledge or steep face interferes. It also tests below airborne kills. It removes itself after alignment or early pickup. Unclaimed rewards on a recycled floor are removed. Carried and stored items survive. Once picked up, an item dropped by the player uses normal world rules.

## Where time was saved

| Warm operation, stock OpenMW | 0.11.7 median | 0.12.0 median |
| --- | ---: | ---: |
| 3,000 settings reads | 12.7463 ms | 0.5799 ms |
| 32 repeated gear scores within one simulation tick | 6.0882 ms | 0.0703 ms |
| 400 repeated wilderness creature picks at one level | 412.00 ms | 0.83 ms |
| 10,000 cave picks | 7.77 ms | 2.46 ms |

[Settings and gear measurements](tests/performance-012-pass.txt) use eleven batches per version with 96 weapon entries. A gear scan warms the score before timing repeated calls. Settings cache section handles while reading current values. Gear scores expire on simulation time, level, influence, player or saved-state changes. The result changed from 35 to 30 under the new scoring rules. The [selection benchmarks](ENCOUNTER-TUNING.md#selection-performance) use five batches. These are isolated operation costs. They cannot predict a change in frame rate.

The score uses the best available generated item per slot and up to two rings. Drop level, quality and rarity matter. The quality bonus is two levels per band above one, with a ceiling of fourteen. Common through Mythic add 0, 3, 7, 12, 18, 22 or 26. The influence setting blends the average with player level, which remains the minimum. Zero switches off the increase.

Other work limits civilian scavenging to a rotating sample, reuses unchanged target cards, skips dormant salvage scans, avoids repeated equipped effect rolls and prunes expired cooldowns. Selection and weapon generation cache filtered pools. Labels reuse handles and run at most two sight checks per update at up to 30 Hz while active. The player script uses [OpenMW camera vectors](https://openmw.readthedocs.io/en/openmw-0.51.0/reference/lua-scripting/openmw_camera.html), [local collision tests](https://openmw.readthedocs.io/en/stable/reference/lua-scripting/openmw_nearby.html) and [HUD elements](https://openmw.readthedocs.io/en/stable/reference/lua-scripting/openmw_ui.html). No engine patch or additional dependency is required.

## Upgrade limits

Keep a save from the previous version for rollback. Upgrading does not rewrite existing items, force a new run or reset settings. Already resolved outcomes stay committed. The new rates affect future rolls. Custom settings can override defaults. At the procedural record limit a missing matching tier or required base may leave the slot empty. A failed reforge refunds its coins. Examples and test scope are in [validation](VALIDATION.md).
