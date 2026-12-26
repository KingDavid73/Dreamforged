## 0.12.0 — Encounters, equipment and ground loot

- Shifted pressure toward ordinary groups, capped random dungeon promotions at two and weighted rank by progression. Guardians retain their own schedule.
- Added family preferences to enemy powers, blocked overlapping drains or disables and added nearby boss warnings. Fixed Godmaker and Kingmaker calling an unavailable promotion handler.
- Reworked primary and secondary reward rolls, supplies, rarity limits and generated-record reuse. New generated rewards have zero sale value. Existing equipment and spell tome aliases stay valid.
- Added Emberwrit, Reedwake and Hushglass with new DDS icons, five more affixes, elemental pairings and per-item stat limits.
- Added configurable ground labels, terrain checks and unified colors. Reduced dynamic lights on ordinary drops. Protected named gear from automatic salvage, fixed repeated effect handling and guarded purchased and reforged equipment.
- Cached repeated selection, settings and inventory work. Bounded civilian scans, reused HUD elements and pruned expired combat timers.

[Upgrade and benchmark notes](UPGRADE-0.12.md) · [Test results](VALIDATION.md)

## 0.11.7 - Independent gameplay RNG streams

- Added a versioned, length-framed MurmurHash3 seed mixer for explicitly opted-in gameplay decisions. Legacy RNG and item-generation specifications remain unchanged.
- Separated density/equipment gates and promotion/World Boss/Unique/Elite gates. Supplies, tomes, reward budgets, new modifiers and dungeon species/placement also use named mixed streams.
- Fixes equal-length seed-label coupling and consecutive-ID clustering without retuning probability tables, enemy stats, depth curves, reward budgets or population/promotion caps.
- Existing items, inhabitants and committed promotion/reward decisions persist. New unresolved rolls use the repaired streams; no reset required.

## Development - Combat/reward measurement baseline

- Completed task 05 as a report/test milestone; installed gameplay remains 0.11.6.
- Added actual actor/reward cohorts, conditional budget-plan samples, sanitized current-character readout and scaling audit.
- Verified equal-length RNG stream coupling affecting ordinary reward and promotion/rank gates; queued task 05a before rate tuning. No probability or gameplay fix was applied in this measurement task.

## 0.11.6 - Dungeon patron narration

- Added original Fa-Nuit-Hen captions for descent, encounter buildup/peaks/recovery, reinforcement groups, guardian approach/victory, promotions and rewards. Existing world dialogue pools stay intact.
- Wilderness pressure polling and special-encounter captions no longer leak indoors. Actor-specific events require the player to remain in the originating cell.
- Guaranteed guardians announce their approach rather than remote generation. Their victory has one scheduler-owned caption; broker/recovery status remains a separate mechanical notice.
- Persistent per-floor milestone flags, prioritized expiring cues and a shared eight-second patron cooldown prevent repeated announcements and stacked chatter. Travel/load clears pending cues and the old voice card; old-cell payloads are rejected.
- Voice frequency zero mutes all patron captions and discards pending cues. Nonzero settings allow milestones; frequency also controls routine chatter. No audio assets, enemy stats, encounter budgets, rewards or camera behavior changed.

## 0.11.5 - Dense dungeon populations and adaptive pacing

- New floors receive 24–32 ordinary ambient enemies in broad connected pockets, with reserved entry/guardian space. Bounded staged validation requires hidden rendered-view positions, level ground, clearance, free space and reachable navigation.
- Added dungeon-only build, peak, fade and recovery phases driven by health/recent loss, nearby threats, incoming reinforcements, actual Combat-package reports and nearby deaths. Ordinary groups can arrive more frequently while depleted players get recovery.
- Separated nearby admission ceilings (8 build / 12 peak), six living reinforcement actors, 48 owned live actors and a 96-actor lifetime floor budget. Distant ambient population no longer consumes every reinforcement slot. Existing enemies remain during recovery.
- Guaranteed third-floor guardians retain four cumulative adds; depleted players receive no new adds. Guardian victory grants quiet recovery.
- Density safeguards: ordinary promotion rolls are at most 8%, with two ordinary promotions per floor; unpromoted generated-reward eligibility is sampled at 4/ambient-target before existing reward rules. Native inventory remains native; promoted/guardian rewards remain unchanged. Broader balance remains tasks 05–08.
- Dungeon HUD shows actual intensity/phase, nearby and incoming counts and recovery. Existing floors retain their inhabitants; adaptive reinforcement rules apply without filling visible gaps on load. New floors receive dense populations; no run reset required.

## 0.11.4 - Explicit encounter contexts

- Centralized wilderness, ordinary hostile/safe interior, generated-floor, and refuge policies. Generated floors use their dedicated scheduler; the refuge cannot inherit hostile-shrine progression, encounters, or resets. Offices join safe interior names.
- The director HUD reports the current context. Dungeon floors show actual depth, living owned population/cap, waves, guardian/add budget, placement status, and next check. Wilderness retains pressure/cycle/phase. Teleport/load discards stale displays and old-cell payloads.
- Interior kills no longer advance wilderness pressure or its boss cycle. Pending legacy placement/replacement replies recheck their context and originating cell.
- Existing runs persist; no reset required. Density/adaptive dungeon pacing is next (04c); promotion/loot tuning and native isometric controls remain in the backlog.

﻿# Ashen Loot changelog

## 0.11.3 - Dungeon reinforcement placement

- Fixed Isowind's rendered-FOV mismatch by capturing the request-time camera
  state and using its projection during physical validation.
- Added bounded alternative-point search, per-member formation checks, registered
  creature navigation, and a collision-checked generated-floor route fallback
  when navigation meshes are absent.
- Reinforcement groups actively pursue the player. Guardian adds use alternative
  positions, respect the eight-actor live cap and four-add cumulative budget,
  and no longer share the guardian's initial exit position with an ordinary mob.
- Added stale-response, load/travel cancellation, resume grace, disabled-setting,
  and zero-count reference handling. Existing saves require no reset.
- Baseline density/pacing is retained pending task 04c. See REINFORCEMENTS.md.

### Diagnostic foundation from task 03

- Added bounded per-floor gate histories, candidate range/occupancy information,
  and placement-response camera/ground/path details without changing spawn policy.
- Reproduced Isowind projection/frame-order failures and occupied fixed boss-add
  anchors. A same-suite control placed reinforcements indoors. See
  DIRECTOR-DIAGNOSIS.md and the updated backlog; task 04 implements the repairs above.
- Added the requested dense ambient population/adaptive encounter pacing task
  04c, with pressure peaks, recovery, nearby threat limits, and promotion/loot coordination.

## 0.11.2 - Depth-aware dungeon archetypes

- Expanded the authored dungeon roster to 32 combat archetypes. Absolute depth shifts selection toward stronger creatures and boss forms across palette cycles; exhausted themes retain strong fallback creatures rather than resetting to rats.
- Optional expansion/mod creatures can supplement ordinary encounters at a 25% chance when suitable candidates exist. Candidates must be walking, unscripted, nonessential, service-free population-list creatures with an identifiable theme; special actor tags and domestic/service creatures are excluded.
- Optional creatures receive cached, nonrespawning dungeon-owned records that retain their mod appearance, stats, spells, and inventory across save/load.
- Species selection uses its own depth band. Existing player/gear preparation, health/damage depth multipliers, promotion odds, and loot rules are unchanged.
- Existing 0.11.1 floors keep their inhabitants. New spawns use the new roster. The earlier fallback-guar migration remains available for older saves.

## 0.11.1 - Dungeon enemy selection

- Dungeon themes use private, script-free combat archetypes and explicit boss backups. Suite-added scripts cannot empty the pools or spawn untracked children.
- Corrected ancestor ghost and greater bonewalker IDs; removed the arbitrary Pack Guar fallback for ordinary enemies and bosses.
- Living old-selector enemies migrate when visited, preserving guardian role and health fraction. Corpses, completed bosses, depth, rewards, and carried loot persist.
- Private dungeon records stay out of world spawn pools. Depth-based archetypes and optional mod creatures remain task 02a; reinforcement issues remain tasks 03-04.

## 0.10.29 - World Boss tracker synchronization

- The outdoor director now stores and validates the actual living World Boss
  actor, not just its ID. Stale, dead, disabled, demoted, or unresolved bosses
  release the director pause instead of leaving the encounter stuck.
- The World Boss HUD receives that actor reference directly, so its name,
  health bar, and distance remain visible even when `nearby.actors` omits a
  boss that is still in the active world. The configured range remains the
  discovery radius for other nearby bosses.
- Added an isolated regression check for stale World Boss lock cleanup.

## 0.10.28 - paced Lua update work

- Reduced target-card raycasts to 4 Hz. World Boss discovery/HUD refresh runs
  at 2 Hz and only recreates the bar when its visible values change.
- Throttled chargen class sampling to 4 Hz.
- Mythic summon expiration is checked once per second; active actors are
  searched only when at least one summon expires, rather than every frame for
  every live summon.
- Includes the previously unshipped 0.10.27 director diagnostics and NPC
  scavenging changes.
- No per-frame world/inventory scans or tight retry loops were found. OpenMW
  does dispatch update callbacks each frame, but substantial work is gated to
  slower intervals.

## 0.10.27 - director diagnostics and NPC scavenging

- Added an optional, default-off HUD debug view for director pressure, boss
  cycle, phase, current major state, and the last notable action/result. The
  view is fed on a slow cadence and refreshes only when displayed values
  change.
- Idle NPC item scans are staggered to about once every ten seconds and reach
  roughly 2,000 units. They collect likely loose player drops, equip only
  better weapons/armor, and leave protected generated rewards alone until the
  player has collected them. Busy schedules and combat remain undisturbed.
- Corrected the NPC travel timeout to count elapsed seconds consistently.

## 0.10.26 - pressure milestones and skill-aware combat estimates

- Director voice odds are now event-specific: 25% per ordinary spawn pack;
  promoted spawn/kill captions start at 25% for Champions and rise by tier;
  Relic finds are 50%, while Mythic finds and World Boss arrivals/victories
  are guaranteed at the default voice setting. The voice-frequency option
  still scales these odds and can mute all captions.
- Rewrote the Daedric/Vivec encounter lines as distinct original voices
  grounded in their spheres and Morrowind religious roles. Prince encounters
  no longer get an unrelated Dagoth Ur pack/promotion caption layered over them.
- Combat inventory/spell damage profiling now refreshes at most once per
  minute instead of every ten seconds; combat telemetry can still invalidate
  it when a meaningful correction is needed.
- Added cryptic Dream status warnings at 25%, 50%, and 75% pressure. Dagoth
  Ur's optional chatter is now tied to successful groups, promotions, boss
  arrivals/victories, and Relic-or-better loot instead of periodic exploration
  messages or ordinary common kills.
- Special-encounter opportunities now occur at 15/30/45/60/75/90% of the
  World Boss cycle, defaulting to 33% each and capped at three successful
  interventions per cycle. A missed roll keeps the regular group and gives it
  a modest promotion/upper-rank nudge.
- Dungeon kills now add to the persistent overworld pressure and World Boss
  cycle. Ordinary fights and encounter lulls no longer reduce pressure; the
  World Boss climax resets it, while town-bed rest eases pressure by 15 points
  per game hour by default. Wilderness and dungeon beds do not qualify.
- Added a resettable town-rest pressure-decay setting. Safe-town sleep does not
  rewind World Boss-cycle progress or special-opportunity stages.
- Enemy combat-power estimates now scale weapon damage by the matching weapon
  skill and spell damage by Destruction, so an unused high-damage weapon does
  not outweigh a mage's practiced spells.

## 0.10.25 - Prince and Vivec director encounters

- Added a cycle-paced special-encounter bucket with one themed encounter and
  original in-world line for each of the 18 Daedric Princes and Vivec.
- Up to three opportunities occur at 15%, 45%, and 75% World Boss-cycle
  progress. The default 55% chance targets one or two specials per cycle; a
  special replaces the regular group selection and spends the same spawn
  budget, using the existing safe creature pool and promotion systems.
- Added a resettable encounter setting for special-event chance. The three
  Dunmer "Good Daedra" entries are labeled by religious tradition, not treated
  as morally benevolent by default.
- Azura can send one temporary Daedric follower as aid for her own purposes;
  other special events remain hostile challenges in this first pass.

## 0.10.24 - director voices

- Added 78 original, lore-flavored caption templates for the Dream and Dagoth Ur, selected from outdoor pressure, successful group/den spawns, dungeon travel, boss, kill, and reward states. Enemy/item names fill in at runtime.
- Added a tunable 0-100 voice frequency (0 disables it), per-category repeat spacing, and priority handling for World Boss events.
- Added a compact HUD caption above the World Boss bar; it hides in menus and expires automatically.

## 0.10.23 - Lua idle-path performance pass

- Attached actor scripts now cache availability/follower checks for one second
  and run their promotion/boss-wave update at a one-second cadence.
- Auto-salvage and spell-tome pickup now poll once per second, avoiding repeated
  full-inventory scans while the player is standing still.
- Periodic director maintenance removes expired consideration tokens, detached
  den state, and orphaned scheduler metadata from long-running sessions.

## 0.10.22 - responsive outdoor director and den fixes

- Outdoor director rolls now default to every 5 seconds. Terrain/navmesh
  placement gets two bounded retries, reducing dropped groups without creating
  a tight retry loop.
- Low-pressure wilderness rolls favor several ordinary enemies; pressure now
  gently increases promotion odds and higher promotion tiers for director
  groups instead of producing one strong enemy too early.
- Kwama-queen creature dens perform a prompt first wave, preserve unspent
  cycles when capacity is temporarily full, and remove their VFX reliably when
  the den dies.

## 0.10.21 - tuned promoted hit targets

- Raised the bounded pre-affix durability targets to approximately 4/6/9
  charged hits for Champion/Elite/Unique enemies. World Bosses remain at 18
  hits; promotion health affixes still apply afterward.

## 0.10.20 - bounded combat durability and adaptive pacing

- Replaced the promoted-enemy sustained-DPS durability timer with bounded
  charged-hit targets: approximately 4/6/9 base-health hits for
  Champion/Elite/Unique and 18 hits for World Bosses, with rank-specific safety
  ceilings. Promotion health affixes are applied afterward.
- Player combat profiling now uses the strongest high-end weapon or damaging
  spell at a two-second cadence and a modest reliability allowance. Enchanted
  weapons contribute only their strongest direct-damage proc instead of summing
  every effect; fatigue damage is not treated as lethal DPS.
- Removed gear-pressure multiplication from enemy HP. Pressure remains an
  encounter/loot pacing signal, while level/gear progression and the uncapped
  level curve continue to determine enemy power.
- Added slow persisted kill-time feedback to nudge later durability estimates;
  one outlier cannot thrash the director.

## 0.10.19 - World Boss preparation and outdoor climax lockout

- Added configurable World Boss preparation and approach distances. Outdoor
  director placements stay at least 1200 world units away by default, and the
  bottom boss bar shows a temporary distance suffix until the boss is within
  900 units.
- Added a saved active-boss lock. Outdoor World Boss promotion clears pressure
  immediately and pauses new director rolls while the living boss's existing
  reinforcement waves continue. Boss death releases the lock and starts the
  normal recovery window; invalid demotion also releases it.

## 0.10.18 - deliberate recovery and batched outdoor pacing

- Settlements now pause the outdoor director without clearing pressure or the
  World Boss arc. Only a deliberate safe sleep in a sleep-enabled interior (or
  a World Boss victory) resets the wilderness arc.
- Outdoor checks use a ten-second minimum batch cadence. Quiet rolls add the
  configured pressure gain; placement gets one bounded terrain/navmesh retry,
  and persistent failure adds a small pressure increment instead of looping.
- Pending director requests prevent overlapping batches, and peaceful native
  actors no longer count as hostile crowding when deciding whether to spawn.

## 0.10.17 - cadence correction

- Clamped physical and spell cadence in the player DPS estimator to the
  intended 1.25–2 second Morrowind window. Slow native weapons no longer make
  promoted health scale beyond the documented time-to-kill bands.

## 0.10.16 - paced pressure and DPS-aware promotion durability

- Added a saved Build/Peak/Relax outdoor cadence. Travel and ordinary kills keep
  building pressure; a successful director group gets a short peak lockout and
  the last generated member opens a 30–45 second lull without clearing pressure
  or World Boss progress. Settlements and World Boss victories remain full
  resets.
- Added a brief den-relax state when a creature den is destroyed.
- Promoted enemy health now targets roughly 6/11/22/90 seconds for Champion,
  Elite, Unique, and World Boss tiers using the player's strongest weapon or
  damaging spell. Weapon enchantment damage, staves/wands, and known damaging
  spells are included with a conservative 1.25–2 second Morrowind cadence.
- Ordinary unpromoted creatures retain their quick native time-to-kill profile;
  DPS-aware durability is applied to promoted encounters only.

## 0.10.15 - persistent outdoor pressure

- Kept outdoor encounter pressure and World Boss progress across all non-boss victories, including Unique/rank-3 promotions.
- Removed the pressure refund when the outdoor director successfully spawns a group; pressure now continues trending upward while the player remains in the wilderness.
- Made settlement entry reset both short-term pressure and the long World Boss arc; World Boss victories remain the other full reset point.
- Added a regression assertion for high-tier non-boss victories preserving the outdoor director arc.

## 0.10.14 - director-safe defaults reset

- Verified the global reset restores Director intensity and Target World Boss cadence to their shipped defaults.
- Changed fresh-character initialization to write only currently registered controls, preventing retired low-level director keys from being reintroduced or rejected by OpenMW.
- Added regression coverage for both new director controls and the absence of the retired check-interval control.

## 0.10.13 - unified action director

- Preserved outdoor pressure and recovery across exterior-cell boundaries.
- Made ordinary and lower-promoted wilderness victories build action pressure and World Boss progress; only major victories now create meaningful lulls.
- Added a saved ten-minute default World Boss arc with a rising late-arc chance and a guaranteed eligible boss encounter at its horizon.
- Relaxed ordinary-hostile suppression so isolated native creatures no longer starve generated encounters.
- Replaced seventeen low-level encounter/boss controls with Director intensity and Target World Boss cadence; the director now derives timing, group size, threat capacity, dens, and reinforcements cohesively.

## 0.10.12 - reliable all-settings reset

- Shortened the global action label to **Reset everything** so it remains fully visible in the native settings layout.
- Added a player-facing confirmation message after the deferred reset completes.
- Kept the reset scoped to registered Dreamforged groups and excluded internal/legacy keys and other mods' settings.

## 0.10.11 - stable settings reset layout

- Moved the all-settings reset into a dedicated top-of-page Dreamforged-wide section, above the General section's native Reset button.
- Deferred its global settings writes to the next global update tick, preventing native settings controls from disappearing or shifting during a section reset.
- Kept the den VFX cleanup from 0.10.10.

## 0.10.10 - den cleanup and settings reset

- Creature-den particle overlays are removed immediately when the den dies.
- Added a menu-context button that resets every Dreamforged setting group to its shipped defaults.

## 0.10.9 - adaptive reward pacing

- Added a persistent global reward reserve funded by defeated enemies, with strongly promotion-weighted contributions.
- Added frugal, steady, and spending-spree payout moods that feed saved credit into promoted-enemy loot budgets.
- Added reward hunger: merely expected promoted drops make later payouts likelier, while above-expected rewards and Mythics reduce it.
- Retained rank quality floors and hard item-count ceilings so generosity improves quality instead of inventory clutter.
- Added Loot settings for enabling adaptation, generosity, reserve capacity, and base spree chance.

## 0.10.8 - bounded loot budgets

- Replaced independent drop-count and rarity nudges with bounded per-enemy loot budgets.
- Promotion rank, enemy level, player overgear, and configured combat difficulty now increase the reward budget.
- Added promotion quality floors, low-tier caps, and a six-item hard ceiling; leftover budget upgrades existing drops instead of buying Common spam.
- World Boss Mythics now use one explicit roll per boss package, while the remainder of the package starts at Legendary quality.
- Ordinary wildlife and unpromoted enemies now primarily serve as supply-scavenging targets and only occasionally yield procedural equipment.

## 0.10.7 - experimental creature dens

- Added stationary, destructible Kwama Queen-based dens as an optional outdoor director encounter.
- Added beast, undead, Daedra, and construct identities with matching names, particles, and family-specific waves.
- Added three level-gated den tiers that scale durability and wave size.
- Added configurable den chance, wave interval, and minimum/maximum spawn cycles.
- Replaced raw outdoor headcount with a threat-cost budget based on enemy level versus combined character/gear power.
- Added a short pressure respite after destroying a den.

## 0.10.6 - outdoor pressure director

- Replaced exterior native-anchor packs with a player-centered timed director.
- Added forward-biased, navmesh/ground-validated outdoor placement and immediate pursuit.
- Added configurable interval, base chance, quiet-roll pressure gain, live-add cap, group size, and spawn range.
- Added automatic respite while health is low or the nearby battlefield is crowded.
- Added 20/45/90-second Champion/Elite/Unique victory pauses and a three-minute World Boss safe window.
- Kept interior encounter population and dungeon reruns unchanged.

## 0.10.5 - dedicated World Boss rewards

- Replaced the ordinary boss rarity roll with six independent rolls from a
  dedicated table: 1% Common, 2% Uncommon, 7% Rare, 20% Epic, 30% Legendary,
  20% Relic, and 20% Mythic. Level, overgear, and configured enemy difficulty
  can promote a result upward by one tier.
- Prevented spell tomes from replacing one of the six World Boss rewards.
- Renamed the saved cell population counter to `additionalCount`. Native
  actors and creature identity replacements do not consume it; World Boss
  adds remain governed by their separate cap.

## 0.10.4 - natural World Boss rewards

- Removed the forced World Boss Relic/curated-artifact fallback. World Bosses
  now use their normal six reward attempts and the shared Common-to-Relic
  ladder; rank and gear bonuses widen the Relic chance without percentile
  overflow.
- Kept Mythic artifacts as a separate 10% base World Boss roll, increasing with
  gear overage.

## 0.10.3 - rarity color and weighting fix

- Ground-drop lights now read the canonical rarity palette used by salvage and
  target-card text, removing the visible Rare/Epic/Legendary color drift.
- Fixed promoted rarity bonuses overflowing into a clamped percentile 100,
  which made Relic the most common result in large promoted battles. Relic now
  keeps its small natural slice; World Bosses retain their guaranteed Relic,
  and Mythic remains a separate rare roll.

## 0.10.2 - player-reserved ground loot and rarity polish

- Reserved fresh procedural ground rewards for the player until pickup. NPCs
  ignore these items during their scan, and the authoritative pickup handler
  rejects them as a second guard. Once a player picks one up, its reservation is
  removed; a later player drop is normal unowned gear and may be scavenged.
  Ordinary player-dropped equipment remains eligible immediately.
- Kept World Boss corpse cards alive after death, including their saved name,
  biography, modifiers, and an explicit `WORLD BOSS` label.
- Restored natural Relic rolls and made Legendary/Relic family selection equal,
  preventing the small high-tier armor pool from dominating those rewards.

## 0.10.1 - terrain-aware ground placement

- Added a local physics probe for generated ground rewards. Forward-spread
  items and their rarity lights now snap to nearby walkable terrain when
  possible, with the existing lifted position retained as a fallback for
  unusual geometry.

## 0.10.0 - layered, class-aware enemy loot

- Changed the reforging exchange default to F2, migrating old F9/F10 defaults while preserving other custom bindings. The exchange now visually separates instructions, forging/combining, and salvage, and sorts salvage candidates Common-to-Relic.
- Removed the reforging gold service fee; five matching forging coins are now the complete cost. Fixed duplicate rarity labels in generated-item and salvage displays.
- Changed the reforging exchange default to F7, removed debug-menu keys F2-F4 from the selector, and migrated the previous F2 default to F7.

- Rebalanced the equipment family roll to 50% Weapon, 40% Armor, 5% Clothing, and 5% rings/amulets/other Accessory. Mage tome rewards now use the Weapon branch beside staves and wands, and curated tomes are limited to early/mid encounter bands.

- Added Common no-affix gear and shifted Uncommon through Relic into a six-tier ordinary rarity ladder; Mythic artifacts remain protected special drops.
- Rebuilt reward selection as 50% Weapon, 40% Armor, 5% Clothing, and 5% rings/amulets/other Accessory, with class-aware melee/ranged/magic weighting and subtype-first base selection.
- Replaced guaranteed single equipment rewards with per-attempt rolls: ordinary/Champion/Elite/Unique/World Boss enemies receive 1/2/3/4/6 attempts plus rank-based rarity bonuses. Promoted attempts have a 97% success floor, leaving only a 0.09% chance that both Champion attempts miss.
- Promotions improve attempt count, success chance, and rarity weighting without forcing a trophy or minimum tier; every result can still span the full rarity gradient.
- Moved curated spell tomes into the mage Weapon-family branch and retained duplicate protection.
- Spread multiple ground rewards in a forward-biased fan toward the player; disabling ground drops sends generated rewards into the corpse.
- Added Common and Uncommon auto-salvage filters, six forging-coin balances, and migration for pre-0.10 generated items and coins.
- Added a compact top-center name/health display for ordinary and promoted hostile crosshair targets. Living promotions show power names only, promoted corpses show full descriptions, and World Bosses retain the separate bottom bar.
- Added persistent corpse biographies for Uniques and World Bosses. Modular Unique histories reflect creature family and powers; every creature World Boss title has a dedicated lore fragment augmented by one of its rolled powers.
- Fixed death rewards aborting with `Bad LiveCellRef cast to WEAP from Armor`: the pre-reward ammunition scan now rejects non-weapons before reading their weapon record, and forced/iconic reward-base probes are guarded. Both ordinary promoted drops and mixed weapon/armor World Boss relic pools proceed normally.
- Made living and corpse target cards mutually exclusive at top center, replaced the unsupported power separator glyph, and removed Dreamforged's duplicate ground-item crosshair box in favor of OpenMW's native activation box.
- Fixed the reforging exchange using an invalid custom OpenMW UI mode. It now opens in a valid, native-window-free Interface mode, and the F9 default migrates to F10 to avoid quick-load.
- Spell tomes now teach and consume themselves when activated on the ground, used from inventory, or picked up. Ordinary corpses receive the same bordered summary style as promoted corpses.

## 0.8.2 — catastrophic momentum

- Replaced the Boots of Reckless Speed's Boots-of-Blinding-Speed-like effect
  with the **Boots of Catastrophic Momentum**: +500 Speed and +500 Acrobatics,
  no compensating blindness, and essentially no prospect of precise steering.

## 0.8.3 - controller ability bindings

- Added configurable controller Modifier, Cycle, and Activate buttons for Ashen
  advancement abilities. Defaults are RB + D-pad Left to cycle and RB + D-pad
  Right to activate; targeted abilities continue to use the crosshair.
- Preserved the existing Shift/Ctrl plus loot-browser-key keyboard controls.

## 0.8.4 - optional unsafe chaos

- Added a default-off switch that appends normally protected actors and item
  records to Ashen processing pools, including scripted/essential/unique NPCs
  and artifact or quest-style equipment bases.
- Unsafe Godmaker can promote peaceful protected targets. Existing changes are
  intentionally not reversed when the setting is disabled.

## 0.8.5 - population anchors and Dreamforged branding

- Prevented unsafe-only actors from serving as reinforcement anchors. Unsafe
  Chaos now broadens identities and item bases without increasing the cell's
  configured population budget or causing an enrollment burst by itself.
- Admitted ordinary respawning scripted creatures in safe mode, so common
  creatures supplied by mods are less likely to be mistaken for quest actors.
- Changed player-facing menus, messages, generated record labels, metadata, and
  chargen class names to Morrowind: Dreamforged. Internal AshenLoot identifiers
  remain unchanged for compatibility with saves and integrations.

## 0.8.6 - proximity-triggered wilderness hordes

- Exterior encounter anchors now activate within a configurable player radius,
  default 1,800 units, instead of spending budgets around distant loaded actors.
- Random mode admits the full safe land-capable catalog at every player level,
  including expansions, Tamriel Rebuilt, and creature mods; spawned actors are
  scaled afterward into the configured encounter-level band.
- Maximum density uses more placement attempts and a conservative second-stage
  fallback. The isolated exterior test placed all 48 configured additions using
  42 distinct creature records with Unsafe Chaos disabled.

## 0.8.1 — world-boss mythics

- Added a 10% Mythic outcome to world-boss Relic drops: ten unusual staves and
  four deliberately broken/silly constant-effect wearables.
- Added Wabbajack transformation; Skull of Corruption dueling copies; Staff of
  Worms temporary revival; friendly and hostile random-creature callers;
  Sanguine Rose Daedra summons; Kingmaker NPC rerolls; and repeated Godmaker
  promotion through World Boss. Summons expire after two real-time minutes.
- Added Apotheosis, Hasedoki's Rebuke, Pants of the Unending Sky, Boots of
  Reckless Speed, Helm of Too Many Thoughts, and Ring of Being Elsewhere.
- Protected players, essential/scripted/service actors and non-respawning named
  NPCs from unsafe copy/resurrection operations.

## 0.8.0 — Ashen advancement

- Added skill milestones at 50/75/100 for all 27 skills: minor and medium
  passives, a signature active at 75, and a unique mastery at 100.
- Added Combat, Magic, and Stealth rewards every five levels from 5 through 50.
- Added flat/percentage Health, Magicka, and Fatigue costs, simulation/game-time
  cooldowns, and independently recovering charges. Health costs are nonlethal.
- Shift+the loot-browser key cycles actives; Ctrl+that key activates one.
  Targeted techniques use the crosshair. Conjuration and Mysticism include
  Health-powered necromancy techniques.

## 0.7.10 — named NPC bosses and caster/ranged loot

- Hostile NPC world bosses retain their authored name and receive a compact
  lore-styled title selected from race, specialization, and generic pools.
- Safe unenchanted staves and wands from loaded content can enter the caster
  loot pool. Six scalable scroll families add elemental, control, and warding
  choices; magic classes favor scroll and mana supply rolls.
- A runtime regression now proves equipped-bow custom procs trigger from
  successful ranged hits. Permanent curated spell tomes remain deferred.

## 0.7.9 — class-aware loot and encounter gear scaling

- Generated Ashen drops now use a light player-specialization bias. The five
  Ashen classes have explicit profiles; vanilla classes fall back to current
  combat/magic/stealth skill totals. The bias favors relevant categories while
  retaining the full eligible pool and does not alter forced relic bases.
- Generated items record and display the scaled encounter's **Drop level**;
  item stats and proc magnitudes use that same persisted level.
- The best equipable combination of generated gear in the player's inventory
  contributes a modest, configurable (`gearLevelInfluence`, default 0.5)
  gear-equivalent level to new encounter scaling. Native and ordinary items do
  not affect the score; ring/glove slot conflicts are accounted for.

## 0.7.8

- Renamed generated recovery consumables to a five-step Minor / normal / Major /
  Greater / Super Healing, Mana, and Stamina Potion ladder. Removed numeric band
  labels while retaining twenty underlying level-scaled power bands.
- Assigned consistent native warm-red, blue, and green bottle art to generated
  health, mana, and stamina potions.
- Added a default-on, separately adjustable 15% one-time gradient pass for loose
  items in ancestral tombs and Daedric/Dwemer ruins: 55% similar ordinary, 30%
  broader valuable, 10% native enchanted, and 5% Ashen for eligible equipment.
- Protected ownership, scripts, books, existing enchantments, quest-like/high-value
  records, player-dropped and dynamic objects. Replacements preserve placement,
  rotation, scale, and stack count; processed cells never reroll.

## 0.7.7

- Replaced automatic generated NPC loadouts with a level-aware three-tier gear
  gradient: same-type ordinary native gear, rarer native enchanted gear, and
  still-rarer Ashen-generated gear.
- Added **NPC generated gear chance (%)**, default 5%. Champion, Elite, Unique,
  world-boss, and guard ranks raise the per-piece chance to 10/17/25/35/15% at
  default settings. Zero disables generated NPC gear.
- Kept rolls independent and uncapped so exceptional full sets remain possible,
  while an ordinary three-piece generated set is about a 1-in-8,000 event at
  the default. Guaranteed death trophies remain a separate reward layer.
- Preserved weapon/armor/clothing subtype when remixing, level-banded native and
  generated power, processed carried items before queued equipment, and removed
  replaced originals so corpses do not contain duplicate loadouts.

## 0.7.6

- Replaced the invisible same-category-only dungeon remix with a native-loot
  gradient. Regular selected containers roll roughly 70% believable
  same-category replacements, 25% broader valuables (including curated gems,
  pearls, soul gems, and currency), and 5% native enchanted gear per existing
  stack. Chests and locks shift those odds upward; level-80 locked chests land
  near 29/45/26 ordinary/valuable/enchanted.
- Each selected container independently rolls for generated Ashen gear, with no
  per-dungeon cap. Ordinary selected urns have a 25% gear chance; chests and
  locks raise remix, gear, and minimum-rarity odds. The standard
  65/25/8/2 Magic/Rare/Epic/Legendary curve remains the baseline and Relics stay
  boss-only.
- Added per-cell diagnostic logging for eligible, selected, remixed, and rewarded
  container counts. Previously processed containers are not rerolled, protecting
  player-stashed contents.

## 0.7.5

- Replaced Random mode's narrow authored creature catalog with all safe walking
  and flying records referenced by loaded leveled-creature lists, plus ordinary
  respawning records. Expansion and integrated mod creatures participate
  automatically; swim-only and quest-specific records are excluded.
- Made generated additions hostile even when a peaceful land creature, fish, or
  NPC served as their anchor. Similar mode continues to preserve encounter
  family while Random mode samples the full eligible catalog uniformly.
- Exterior groups can now chain from newly placed members until the configured
  saved cell budget is filled. This preserves compact 1,000-unit groups but no
  longer leaves most slots unused when a cell has only one native creature.
  Existing 0.7.4 exterior pack members migrate once and can finish an unspent
  budget when they next become active.
- Added configurable creature encounter bounds, defaulting to four levels below
  through ten above the player. Creature level, health, magicka, and strength
  can now scale downward as well as upward; native power still influences the
  result and leaves room for deliberately dangerous encounters.
- Added optional rerunnable dungeons. A hostile interior observed as cleared and
  then left repopulates after 72 in-game hours by default, using remembered safe
  positions and fresh level-scaled randomized enemies. Native actors, quests,
  corpses, containers, and stored items are not reset.
- Added four settings for the encounter band, dungeon reruns, and reset delay;
  saved director state migrated to version 11.

## 0.7.4

- Added five weapon prefixes and two suffixes covering Bloodletter open wounds,
  one-second Dreambinding paralysis, safe Beast/Will Command, Storm-Branching
  chain lightning, Crushing Blow, and Arcane Echoes.
- Added wearable Briar Ward thorns and Warding Echo retaliation. Custom equipped
  gear can now produce level-scaled melee retaliation, 25% elemental on-hit
  bursts, 20% when-struck novas, capped 18% Crushing Blows, safe six-second
  Command, and 25% secondary chain shocks, all with individual cooldowns.
- Command excludes players, essential/scripted actors, and service providers.
  Crushing Blow is capped by item level and reduced to 35% effectiveness against
  world bosses. Proc state and generated spells persist across saves.
- Added reachability tests for every defined equipment proc and real-engine tests
  using equipped generated weapons and armor.

## 0.7.3

- Removed the stale eight-entry enemy-modifier roll allowlist. All fourteen
  non-fatigue modifiers in the rules table can now be selected and combined;
  the two fatigue-damage variants remain legacy-compatible but intentionally
  excluded from new rolls.
- Extended regression coverage so selection and real-engine combat tests fail
  if a defined modifier becomes unreachable or its passive/proc stops working.

## 0.7.2

- Restricted random world-boss rolls and dungeon leader guarantees to actors
  with genuinely aggressive AI. Existing peaceful world bosses are demoted and
  their old scale, health bonus, and powers are removed when they next activate.
- Peaceful, swimming, and flying creatures may still anchor wilderness packs,
  but their additional actors are selected exclusively from land-capable pools.
- Normalized boss scale by creature size: small actors grow much more than
  medium actors, while Ogrim-sized actors use conservative indoor caps and can
  reach roughly double size outdoors.
- Replaced the top debug-like boss readout with a bottom-centered name and long,
  dark-red health bar.
- Reworked boss naming into three stable given-name variants per creature type
  plus twelve lore-styled epithets per family. Common Vvardenfell creatures use
  authored names; unfamiliar mod creatures receive deterministic themed names.

## 0.7.1

- Made ground-drop rarity lights explicitly model-less; they no longer inherit a
  standing torch mesh from an arbitrary Light template. Old marker torches are
  removed while loading an earlier Ashen save.
- Rebuilt exterior group placement around reachable walk-navmesh points with
  ground, slope, water, overhead-clearance, player-distance, and crowding checks.
- Failed placements now refund their saved cell-budget slots instead of silently
  consuming them. Placement results are written to `openmw.log` for diagnosis.

## 0.7.0

- Added persistent random world bosses, enabled by default at a 3% per-cell roll
  from player level 5. They are 1.45x size, have six distinct powers, roughly
  4.5x base health, extra reinforcements, and an always-visible proximity HUD bar.
- Added the boss-only Relic tier. Relics copy a curated iconic Morrowind,
  Tribunal, or Bloodmoon weapon/armor template without changing the original,
  retain its native enchantment, and add six stronger Ashen effects/stats.
- Added settings for boss enablement, cell chance, minimum level, and HUD range.

## 0.6.4

- Replaced the skeleton/nix-hound-only NPC reinforcement fallback with varied,
  level-aware pools. Similar mode infers undead, Daedra, constructs, or beasts;
  Random mode draws from every creature family.
- Cliff-racer exclusion now also applies to NPC-anchored reinforcements.

## 0.6.3

- Fixed sparse wilderness encounters: peaceful native creatures such as scribs,
  kwama, and guars can now anchor additional hostile creature groups. Previously
  only actors with Fight 80+ could trigger the wilderness budget.
- Settlement suppression continues to prevent those packs in populated town cells.

## 0.6.2

- Enabled and correctly ordered the already-installed Protected Beasts core,
  vanilla/TR boot mappings, Argonian full helms, and Hist Helms integration.
- Added Protected Beasts interoperability for generated Ashen armor, preserving
  its enchantment and procedural stats when a beast-compatible base is swapped in.

## 0.6.1

- Fixed ground-drop rarity lights being effectively invisible because their
  object scale was set to 0.001; lights now use a visible 180-unit pulse.
- Deferred Ashen class skill bonuses and starting kits until chargen and NCGDMW
  initialization complete.
- Preserved the attribute values confirmed on the class review screen through
  NCGDMW's public stat interface.
- Made caster starter spell delivery deterministic after chargen.

## 0.6.0

- Added five optional, sharply specialized native chargen classes: Ashen Warrior,
  War Mage, Archer, Rogue, and Conjurer.
- Added a one-time, class-specific level-one cushion of +10 to each major skill
  and +5 to each minor skill (+75 total); miscellaneous skills remain untouched.
- Kept the vanilla class list intact and avoided bonus gear or bespoke abilities,
  so race, birthsign, loot, and normal advancement remain meaningful.
- Added a one-time basic starter kit tailored to each Ashen class. Kits are placed
  directly in inventory to avoid Census Office cell-edit conflicts.
- Added explicit low-level starter spellbooks for War Mage and Conjurer so their
  intended play styles function immediately after chargen.

## 0.5.3

- Tightened the default wilderness spread from 3,000 to 1,000 units so additional creatures read as encounter groups.
- Existing saves still set to the exact old 3,000 default migrate to 1,000; custom spread values are preserved.

## 0.5.2

- Added a settlement-suppression toggle; disabling it permits extra encounters in populated exterior cells.
- Added separately toggleable guard progression and a 1.0–2.5 guard-power multiplier. Guards target higher levels and Rare-or-better equipment but never become monster-spawn anchors.
- Scavenged equipment now gives civilians persistent proactive-defense confidence with 375/500/625-unit engagement radii after one/two/three upgrades.

## 0.5.1

- Added a 0.5–3.0 encounter-density multiplier, default 1.5. Effective new-cell budgets are approximately 9 exterior / 5 dungeon enemies, usually generated in groups of 3 / 2.
- Reworked level-added health to scale with native durability and increased strength growth per added level.
- Normalized healing and secondary-supply chances by the square root of density to prevent population and recovery from growing at the same rate.
- Documented the target curve and playtest signals in `BALANCE.md`.

## 0.5.0

- Added saved toggles for broad dungeon-container and hostile-NPC inventory remixing, with 30% and 45% defaults. Safe existing contents are replaced from loaded-content pools; eligible gear receives Ashen Loot stats and enchantments.
- Added Similar and Random curated additional-monster modes plus default-on exclusion of extra cliff racers.
- Added optional pulsing rarity-colored lights to generated ground equipment.
- Expanded scavenger awareness from 600 to 1,400 units and made idle-package handling compatible with more schedules.
- Added six equipment prefixes, six suffixes and six promoted-monster powers.
- Strengthened level scaling for magical effects, attributes and physical equipment stats.

# 0.4.0

Standalone dungeon-crawler first pass. New implementation does not depend on Fresh Loot, Pretty Loot or World Randomizer.

- Persistent level-aware actor progression and themed creature replacement, including eligible hostile NPCs. Additional small groups use navigation/clearance checks and saved per-cell budgets.
- Minimum elite in eligible dungeon interiors; Champion / Elite / Unique ranks with one/two/three powers and Rare / Epic / Legendary minimum trophies. No recursive add spawning.
- Actual NPC equipment upgrades, basic elemental caster loadouts, level-scaled recovery draughts and combat scrolls. Creatures can drop healing too. Optional supplemental dungeon-container healing.
- Level-based item strength and material bands, Quick/Balanced/Heavy weapon stat rolls, two to four magical effects, readable rarity labels in inventory names. Removed low-impact drain/repair/disintegration suffixes from new equipment.
- Melee on-strike effects; staff/bow ranged on-use casting; generated weapons have 10,000 charge at cost 1. Armor/clothing stay constant-effect.
- Idle NPC equipment scavenging and limited close-range civilian defense against creatures. Ownership, quest/service/follower protections and bounded scanning.
- Bottom-center target card with position selector; optional ground equipment drops with a scavenging grace period.
- 27 native Script Settings controls; Dungeon crawler defaults to 25% promotions / 35% equipment, 65% healing and 25% secondary supplies. Existing saved presets are retained.
- Isolated engine coverage for generated records, real combat effects, settings callbacks, NPC equipment, navigation spawns, creature replacement, supplies and save/reload, including standalone Tamriel Rebuilt + QuickLoot.

First-pass limitations and exact defaults are in README.md. Unique ranks are procedural rather than bespoke bosses. Spawn budgets do not reset, dungeon guarantees are per-cell, and no universal recoloring of native inventory rows is implemented.
# 0.3.0

- Ten enemy modifiers with effects tied to their epithets: elemental shields and strikes, poison, fatigue retaliation, pursuit, strength/fatigue pressure, lifesteal, brief silence and magicka theft.
- Native resistible hit spells with per-modifier cooldowns, caster attribution, impact effects and save persistence. Apply to NPC victims as well as player/creature victims. No proc on missed or magical hits.
- Six prefixes and eight suffixes with distinct weapon/wearable names. Replaced resistance-only equipment prefixes, strengthened offensive duration, added ranged on-use bow spells, useful stamina/agility rarity bonuses, and tier-gated metaphysical affixes.
- Elite trophy affix matches its primary modifier. New elite/champion health multipliers are 1.35/1.8.
- New-character default is Balanced (16% elites / 12% ordinary drops); saved settings remain unchanged. Testing remains 50% / 100%.
- Versioned item/ability caches; existing loot and pre-0.3 elite abilities/names remain intact, including accurate legacy target-card descriptions.
- Added sourced lore/design notes distinguishing published game lore, Tamriel Rebuilt writing and Kirkbride's non-canon supplemental texts.
- Retains the 0.2.0 settings UI initialization fix.

# 0.2.0

Settings hotfix (same version): initialize character defaults per key instead of resetting the entire global storage section. This avoids an OpenMW 0.51 menu rebuild bug that displayed No/nil values, routed clicks to player storage, and lost preset/key selector arguments. Verified native menu renderer values and setter callbacks in an isolated engine session.

- Replaced the vanilla creature allowlist with all-creature coverage, including Tamriel Data/Rebuilt and generated creature records. Optional scripted/essential protection, always-on companion/service-provider safeguards, optional respawning NPC coverage.
- Added a default two-second quiet period after activation, observed base-health changes and World Randomizer events. Replacement actors get their own roll; disabled originals and hidden parent proxies are excluded.
- Remember player hostility during the quiet period. Fast kills receive ordinary loot without a late corpse promotion.
- Track elite health using the dynamic-stat modifier, and update only the mod's contribution after a base-health reroll. Preserve older 0.1 promotions in their legacy form.
- Add character-specific Script Settings: Testing/Balanced/Custom presets, percentages, delay, actor protection, NPC opt-in, target cards and F6â€“F11 hotkey selection. Default Testing provides 50% elites and 100% ordinary drops.
- Use original creature names with family-specific epithets; simplify weapon affixes and distinguish resistance-item prefixes.
- Add combined engine tests using the user's installed Fresh Loot, World Randomizer, Tamriel Data and Tamriel Rebuilt, including save/reload.

# 0.1.0

Initial independent loot/elite prototype with Fresh Loot rarity presentation integration.

## 0.8.7 - bounded wilderness groups

- Replaced recursive exterior reinforcement chains with one roll per native creature anchor.
- Added configurable exterior anchor chance and minimum/maximum group size.
- Added a configurable minimum spawn distance; exterior additions now use a min/max ring around both player and anchor.
- Generated additional creatures can no longer become population anchors.
- Preserved density-scaled per-cell budgets, broad safe random pools, and post-selection level scaling.
## 0.8.8 - rarity-aware gear pressure

- Increased gear-score contribution by rarity: Common 0, Rare 4, Epic 10, Legendary 18, Relic/Mythic 28 effective levels.
- Added up to 3x enemy-health scaling when effective gear level exceeds character level.
- Kept the durability response tied to the existing gear-influence control and left enemy damage unchanged.
- Capped procedural weapon physical damage by drop level/style, with an absolute 120 maximum, while preserving higher native artifact damage where applicable.
## 0.8.9 - boss-focused gear pressure and rewards

- Removed the direct overgear health multiplier from ordinary enemies.
- Applied 25/50/75/100% of overgear durability pressure to Champion/Elite/Unique/World Boss health bonuses.
- Added overgear-based promoted rarity improvements and raised world-boss Mythic chance from 10% toward a 40% cap.
- Added world-boss combat reinforcements: 1–3 after 20 seconds and every 30 seconds, capped at six living adds and excluded from recursive anchor logic.
## 0.9.0 - uncapped progression and settings cleanup

- Removed player, effective-gear, generated encounter, and item-metadata level caps at 100.
- Added continuous post-100 prestige scaling to enemy health and physical strength (`level / 100`).
- Reorganized the monolithic settings list into eight ordered functional groups and migrated existing save values.
- Shifted ground equipment drops 110–360 units toward the player, with corpse-size adjustment, a small vertical lift, and synchronized rarity light placement.
## 0.9.1 - exterior encounter reliability

- Added configurable minimum and maximum player distance for exterior anchor activation (defaults 300–2200).
- Allowed visible active adjacent-cell creatures to trigger exterior encounters instead of requiring exact player-cell identity.
- Removed the redundant minimum-distance rejection around the native anchor; spawn safety now excludes only the player radius.
- Added optional wilderness-cell repopulation with a default 72-game-hour reset.
- Kept cliff racers eligible as native anchors while respecting their exclusion from generated reinforcements.
- Added maximum accepted values to every numeric setting label.

## 0.9.2 - promotion-based World Bosses

- Removed the persistent once-per-cell World Boss roll.
- Made World Boss the highest conditional result for each successfully promoted eligible aggressive actor.
- Added a configurable Elite-tier chance and expanded World Boss and Unique tier controls to 0–100%; Champion is the ladder fallback.
- Preserved per-native-actor proximity activation and the per-cell generated-population ceiling.
- Clarified activation-range, player-exclusion, anchor-placement, and cell-budget wording in settings.

## 0.9.3 - active World Boss cap

- Added a configurable living World Boss ceiling per active cell (default 1, maximum 10).
- Prevented a reinforcement group from independently promoting several World Bosses after the first fills the cell slot.
- Kept the cap dynamic: boss death or departure frees the slot without restoring a once-per-cell roll.

## 0.9.4 - configurable World Boss pressure

- Added settings for first boss-wave delay, repeat interval, minimum/maximum wave size, and maximum living adds.
- Preserved the former 20-second, 30-second, 1–3, and six-add behavior as defaults.
- Allowed a zero living-add cap to disable World Boss reinforcements without disabling ordinary encounter groups.

## 0.9.5 - dynamic base-quality tiers

- Added an independent eight-band base-material quality roll before procedural rarity, affixes, and weapon style.
- Gave level 1 a 1% top-band jackpot while applying a gentle uncapped-level logarithmic bonus that never excludes low bands.
- Replaced the hard-coded vanilla material-name pool with safe dynamically classified loaded equipment.
- Ranked comparable subtypes using native damage/armor, durability, enchant capacity, and value so mod-added gear joins automatically.
- Displayed base quality in item details and included it in effective gear score.

## 0.9.9 - archetype drops and curated spell tomes

- Replaced per-record class weighting with category-first selection, preventing large melee catalogs from drowning out staves, wands, bows, and crossbows.
- Strongly weighted Magic profiles toward cast-on-use staves/wands and Archers toward generated ranged weapons while preserving off-archetype possibilities.
- Added 24 permanent spells across four tiers as learn-on-use tome drops, with known/carried duplicate protection and stronger Magic/promoted-enemy weighting.
- Added a configurable 0–100 spell-tome base chance, default 5%.

## 0.9.8 - renewable ammunition supplies

- Added a configurable defeated-enemy ammunition roll, independent of potion/scroll supplies.
- Marksman skill and carrying/equipping a bow or crossbow substantially improve drop chance; the launcher selects arrows versus bolts.
- Bundles use safe ordinary ammunition from all loaded content, trend upward in material power with encounter level, and grow modestly with Marksman.

## 0.9.7 - automatic loot-filter salvage

- Added independent default-off acquisition filters for Magic, Rare, Epic, Legendary, and Relic/Mythic generated gear.
- Newly acquired filtered items become one same-tier forging coin without lingering in inventory or consuming carry weight.
- Existing inventory is baselined rather than swept; equipped records and freshly purchased reforges are protected.

## 0.9.6 - Dreamforged reforging exchange

- Added an F9 interactive salvage and reforging window with a configurable hotkey.
- Converted individual unequipped Dreamforged items into one same-rarity forging coin each.
- Added five-for-one same-rarity reforges with level-scaled gold fees and randomized replacement bases and affixes.
- Added three-for-one coin combining from Magic through Legendary, producing one coin of the next rarity up to Relic.
- Protected equipped items in both the displayed list and authoritative global transaction handler.
- Persisted coin balances per player and refunded currency if record generation fails.

## 0.11.0 — Unending Dream prototype

Added a generated dungeon plugin, NPC herald near Seyda Neen, introductory
journal quest, safe refuge, Dream Portal, three-floor theme bands, guaranteed
World Bosses every third depth, bounded dungeon director, depth scaling,
coin-only broker with boss-based stock refresh, and zero-gold newly generated
equipment. Twelve layouts cycle at increasing depth. Old gear is preserved.
See DELVE.md for operation, persistence limits, and validation.
