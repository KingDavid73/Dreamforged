# Gear in Dreamforged 0.12.0

Three named weapons can appear in place of a procedural Legendary or Relic weapon. They use original inventory artwork and the corresponding Morrowind equipment models. A full-strength swing, a bow shot and a staff cast have different uses.

| Weapon | How to use it | Tradeoff |
| --- | --- | --- |
| **Emberwrit** | Hit with the Dwarven claymore to burn the target, leave it vulnerable to the next fire attack and briefly gain a fire shield. | The two-handed blade swings 13% slower than its base. |
| **Reedwake** | Cast the chitin bow's enchantment to poison and slow a pursuer while gaining speed. Swap back to shooting once you have room. | The short bow fires quickly but has lower peak physical damage than Emberwrit. Its enchantment needs a separate cast. |
| **Hushglass** | Cast the ebony staff at a mage to silence it for three seconds, absorb magicka and inflict shock damage. | Physical strikes are relatively weak. The magicka drain is most useful against casters. |

Each weapon takes its place in the selected melee, ranged or staff family. An eligible Legendary weapon has a 20% chance of becoming its named variant. A Relic weapon has a 30% chance. This spends the same reward slot, with no extra rarity roll. Reforges and the broker use the same generator. A forced base or explicit trophy stays intact. A missing, scripted, enchanted or retyped signature template leaves the procedural weapon in place. At the generated-record limit an unavailable signature can fall back to ordinary equipment of the same tier.

These are recurring designs. You can find a stronger version as you descend. Every eight drop levels adds one step, with a maximum of twelve steps from level and three more for Relic quality. Peak physical damage ranges from 42 to 72 for Emberwrit, 22 to 52 for Reedwake and 17 to 32 for Hushglass. Each variant has zero sale value and skips automatic salvage. Manual salvage awards its usual tier coin.

## What informed the design

Blizzard's [Diablo II magic item reference](https://classic.battle.net/diablo2exp/items/magic.shtml) distinguishes slot-compatible prefixes and suffixes and describes triggered properties. Its [unique item guide](https://classic.battle.net/diablo2exp/items/uniquebasics.shtml) discusses special abilities and how base weapon speed interacts with bonuses. The [December 2020 itemization design update](https://news.blizzard.com/en-gb/article/23583664/diablo-iv-quarterly-updatedecember-2020) discusses fixed identities and room for strong random combinations. Dreamforged borrows those design principles. The numbers here are our tuning choices.

The implementation uses [OpenMW weapon record drafts](https://openmw.readthedocs.io/en/openmw-0.51.0/reference/lua-scripting/openmw_types.html#type-weaponrecord), native enchantments and the existing combat events. There is no new per-frame weapon script. Bows and staves use targeted casting. Melee enchantments trigger on strike.

## Affixes and stat limits

- Wind-Siphoning steals fatigue. Silt-Snaring drains speed. Their wearable forms add fatigue or resist poison.
- Three elemental suffixes create a follow-up opportunity for fire, frost or shock. On wearables they give the matching resistance. A Rare or better elemental prefix gets a 25% matching-suffix roll in addition to natural matches. You can still pair a different element with a favorite spell.
- New ordinary procedural pairs avoid duplicate prefix and suffix effect IDs for the selected item type. Quick melee weapons favor accuracy, other melee styles recover fatigue and ranged enchantments favor magicka. A duplicate resource bonus becomes a shield.
- New attribute affixes top out at 14 points. Each constant health recovery affix gives one point per second. Spell absorption, reflection and chameleon affixes on wearables reach at most eight points each. Armor improvement caps at 85% of base and peak physical weapon damage caps at 120. The inventory book reports actual peak damage after caps. These limits apply per affix or item, so multiple equipped pieces can still stack. Unique native enchantments on forced Relic bases and the separate Mythic catalog keep their own effects.
- New triggered properties scale through drop level 100. When several items share a trigger, the highest effective level wins, then tier and record ID break ties. A second copy previously compared a number with a missing field and could stop hit processing. Triggers on cooldown skip their random draw. Ranged hits no longer consume a melee thorns cooldown.

## Persistence and checks

Existing generated items retain their records and metadata. New rolls use separate random streams for base, affixes, repeated-pair replacement, signature and hit effects. New cache keys omit class and irrelevant rolls. This keeps equivalent Common items, named weapons and unused affix or style choices from consuming additional generated records. Saved items remain eligible for same-tier reuse when the generation limit is reached.

The [stock OpenMW test log](tests/gear-stock-pass.txt) and [Isowind full-suite test log](tests/gear-full-pass.txt) cover the following checks using [gear.omwscripts](tests/gear.omwscripts). Both runs used isolated profiles and the repository runtime. The full suite also logged its known S3 Music initialization error.

- All six named weapon variants resolved the correct native cast mode and icon through the virtual filesystem. The selection test returned 0 Epic, 1,945 Legendary and 2,937 Relic signatures for 10,000 eligible weapon seeds per tier. The actual loot handler produced all three designs and reused repeated records.
- All 19 prefixes and 19 suffixes appeared in 20,000 Rare equipment rolls. Matching primers appeared on 1,248 of 4,297 elemental prefixes. The test built and inspected 1,444 actual level-351 records covering all pairs on a sword, bow, cuirass and ring.
- A fixed Relic cuirass's Strength affix measured 8, 9, 12, 14 and 14 at levels 1, 16, 50, 100 and 351. Its passive health recovery stayed at one. Fifty-one equal Commons shared a single record.
- Equipping a ring and cuirass with the same retaliatory effect selected the stronger one and respected its cooldown.

The test forces tiers to exercise rare outcomes. It checks record fields, icon paths, cast delivery types and triggered-effect selection. A human playtest is still useful for judging combat feel and inventory readability.
