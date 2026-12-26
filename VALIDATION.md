# Dreamforged 0.12.0

We tested stock OpenMW 0.51 with the official masters and the full mod suite under Isowind. The installed checks read the release directory. Isowind inherited it from the main OpenMW configuration, with the Isowind mod and compatibility data above it. Temporary test profiles used separate user data. No personal save was written or converted.

## Release checks

| What we checked | Result |
| --- | --- |
| [Full-suite dungeon run](tests/density-012-installed-pass.txt) | Depths 1, 4, 7, 10 and 30 had 24, 24, 26, 26 and 33 live actors at measurement, including the guardian at 30. The engine checked actor bounds, rendered visibility, reinforcement scheduling and HUD output. |
| [Promotion and death regression](tests/encounter-012-installed-stock-pass.txt) | 500 actual ordinary deaths and 2,000 live promotion outcomes passed in the installed stock build. [Encounter report](ENCOUNTER-TUNING.md) covers both engines, traversal and 6,000 simulated floors. |
| [Stock rewards](tests/rewards-012-installed-stock-pass.txt) and [Isowind rewards](tests/rewards-012-full-pass.txt) | Each engine exercised 250,000 extreme and ordinary roll combinations, then 240 ordinary deaths without density gating and 160 promoted deaths including 40 forced bosses. Stock saw 165 empty ordinary kills, 57 supply stacks and 25 gear or tome drops. The full suite saw 153, 68 and 25. A kill can give both categories. The tests checked zero value, death deduplication, ground and corpse routing, the record limit and old tome aliases. |
| [Stock abilities](tests/affix-012-stock-pass.txt) and [Isowind abilities](tests/affix-012-full-pass.txt) | Each ran 5,000 six-power selections. The Godmaker handler advanced a real hostile through all four ranks. The broker rejected insufficient funds, charged eight coins once despite a repeated purchase, and delivered one item. |
| [Gear](tests/gear-012-installed-stock-pass.txt) and [Isowind gear](tests/gear-full-pass.txt) | All 1,444 affix pairs across four base types at level 351, named weapon variants and icon paths, native enchantments, equivalent-record reuse and duplicate retaliation passed. See [gear design](GEAR-DESIGN.md) for methods. |
| [Stock pickup](tests/pickup-012-stock-pass.txt) and [Isowind pickup](tests/pickup-012-full-pass.txt) | Eight separated physical items, including a supply and all seven equipment grades, survived save/load. The native potion was excluded. Six lights and at most six visible HUD elements were checked. Pickup, label toggle, an early pickup helper, salvage, reforge and recycling depth 1 at depth 13 passed. |
| [Supply pickup](tests/supplies-012-stock-pass.txt) | An ammunition stack, a potion and a scroll transferred with exact counts. Two tomes taught their respective spells. All five ground references left the tracker. |
| [Terrain probe](tests/terrain-012-stock-pass.txt) | A point outside the wall at x 544 returned to x 568.9. A real exterior slope changed height by 20.25 units. The landed point matched the expected surface offset. |
| [Scoring and cleanup](tests/scoring-012-pass.txt) | Two stacked rings, an improved ring, footwear, legacy level, quality, Mythic metadata and live influence worked. Expired timers were removed while active ones survived. |
| [Upgrade fixture](tests/upgrade-compat-pass.txt) | A save created by 0.11.6 retained recorded item IDs, counts, metadata, inhabitants, promotion outcomes and promotion budget. |
| [Native settings](tests/performance-012-pass.txt) | All 78 tested control setters and defaults passed, including a reset in the isolated profile. [Performance notes](UPGRADE-0.12.md) include baseline and candidate timings. |

## Reproduction and limits

Use a fresh disposable profile with the production release data and the repository's `tests` directory. Enable the usual masters, `Dreamforged-Delve.esp` and `AshenLoot.omwscripts`, then one test manifest. Run `gear`, `affix-012`, `rewards-012`, `settings-012`, `scoring-012`, `terrain-012`, `supplies-012`, `rng-live` or `density-installed` separately. The `pickup-012` manifest first creates its own save. Reload that save with the same manifest to exercise pickup and floor reuse. Do not add test manifests to a personal play profile. The release excludes all test scripts.

These are controlled tests, including protected players, forced categories and direct calls to handlers. They establish behavior under the tested conditions. They do not measure real-session kill pace, aim accuracy, label readability at every UI scale or long-session frame performance. The full-suite logs contained other mods' initialization errors in S3 Music on new game and Signpost Fast Travel on the test reload. These were outside Dreamforged. No unrelated mod was changed. The new checks passed without Dreamforged script errors.

## Earlier release validation

# 0.11.7 RNG stream independence (2026-10-30)

Task 05a passes on stock OpenMW and the actual configured Isowind/full-suite installation. See RNG-INDEPENDENCE.md for method, measured gate intersections and updated reward baseline. tests/rng-*-pass.txt and results JSON preserve evidence: 705 exact independent hash vectors, 20 framed-stream cases, legacy output identity, matching engine goldens/distributions, three 100k-ID joint tests and 13 x 50k namespace marginal tests per engine; 4,000 real actor death/promotion outcomes across both engines; 50 conditional cohorts totalling 500,000 plans. Independently checked sample, rank and item-tier totals.

The isolated upgrade fixture was saved by 0.11.6 and loaded by new code: existing item IDs/counts/metadata, inhabitants, named/rank/modifier outcomes and promotion budget are unchanged. Final installed native regression passes five palettes through depth30, actor clearance, rendered visibility, reinforcement wave and actual HUD. Personal saves were not reset or written for this upgrade check. Tests use isolated profiles, protected players and controlled samples; they are not human combat/visual acceptance. Known unrelated suite music/animation warnings remain. Gameplay probability tables, budgets, caps and stats were not tuned. Main configuration points to 0.11.7; test helpers and overlays are excluded from the archive.

# Task 05 measurement baseline (2026-10-30; no gameplay release)

BALANCE-BASELINE.md separates actual spawned actors/items from conditional reward plans and source-derived limits. tests/balance-validation.txt records all focused passes. The full-suite live probes observed 522 actors initially, then 336 in the refined reward probe;426 scripted kills total. The kernel executed110 ×10,000 conditional reward plans via a test-only ignored overlay exposing existing budget functions; the ordinary gate expression is extracted from source. RNG probes used the actual rules module, 100,000 seeds per condition, and verified affine offsets within 3e-16. JSON actor/tier/sample totals were independently checked.

The latest personal save was sampled only through a copy; both original-save hashes match pre-probe values. The older level 351 copy was stopped at missing disabled dependencies, so its gear/DPS is not reported. Test-only hooks, protected health and controlled ranks/pressure/phase distinguish these measurements from normal play. Mythic is classified by metadata flag, not stored tier 6; initial stored-tier output remains labelled separately. Known unrelated suite initialization/missing-model warnings persist. No production script, installed configuration or gameplay archive changed. New task 05a captures the RNG defect before tuning.

# 0.11.6 patron narration (2026-10-30)

The actual configured 0.11.6 full-suite/Isowind installation and stock OpenMW with the official masters both report [PATRON] ALL PASS: tests/patron-installed-pass.txt and tests/patron-stock-pass.txt. The installed profile adds only test/Isowind data, with no repository runtime override. Tests cover every original patron text pool and interpolation, unchanged world rendering and special-encounter speakers, milestone priority, actual descent/reward/peak/lull caption events, the actual player caption card, shared patron cooldown, remote-cell rejection, portal clearing/resume, save/load deduplication, silent remote guardian generation, approach once, actual guardian death/victory exactly once, zero-frequency mute with pending-cue discard, and restoration of Dagoth Ur outside. The earlier source/full-suite pass is tests/patron-full-pass.txt.

The test player is protected; selected pacing phases and voice cooldowns are advanced to exercise captions without retuning combat. Original dialogue is mod fiction, not canonical quotations or audio. The implementation changes narration fields/triggers and caption display only; no enemy selection/stat, phase duration, promotion/reward probability or camera change is included. The known unrelated full-suite music initialization/animation warnings remain; no Dreamforged Lua handler errors were reported in the final focused runs. UI event/card assertions are automated checks, not a manual visual or audio review.

A final configured-release refuge check passed safe-rest routing to Fa-Nuit-Hen, pressure suppression and the actual rendered card: tests/patron-refuge-pass.txt. All 61 installed files were hash-checked against source. The release archive excludes test helpers and test profiles.

# 0.11.5 dense dungeon pacing (2026-10-30)

Full-suite Isowind and base-content stock OpenMW both report [DENSITY] ALL PASS: tests/density-full-pass.txt and tests/density-stock-pass.txt. Protected automated players sampled stationary play, actual control-driven movement (~3,533/3,552 units), nearby scripted kills to represent a strong player, real health reduction to 20%, healing, threat clearance, recovery, portal return, save/load, all four palettes, and depths 25/30 with player/baseline level 50. Initial ambient counts reached 24, depths 7/10 reached 26, and depths 25/30 reached 32; guardian depths additionally held one guaranteed World Boss. Third-depth guardian adds reached their four-add cumulative bound and death granted recovery.

Stationary 45-second observation after generation: full suite one wave/one arriving reinforcement, peak nearby 9 and live owned 25; stock one wave/two arrivals, peak nearby 11 and live owned 26. Existing ambient aggro can exceed the admission ceiling, which prevents additional spawns rather than despawning enemies. Placement checks were independently compared with the rendered request-time view. Initial cold-control generation took 7 validation batches in the full suite and 16 in stock; measured batch means were about 0.48/0.26 ms and maxima 1.17/0.85 ms. Later themed/deep validation means remained below 0.50 ms, maximum about 1.38 ms. Timing includes navigation/physics checks for at most four candidates per batch, not complete rendering or all game AI.

The task-03 Isowind diagnosis had eight failed ordinary requests/zero placements; 0.11.4 repaired waves but retained four initial/eight maximum owned actors. This release demonstrates denser floor traversal and real arrivals with adaptive pauses. The source keeps bounded candidate retries, actual rendered-view exclusion, route/ground/clearance checks, late-reply guards, pursuit, and finite populations. Numeric density targets and primary reference notes are in DUNGEON-PACING.md. Broader promotion/drop measurement and tuning are not claimed complete. Health/movement/kill helpers are development-only. Automated checks do not establish manual visual quality or high-level human combat balance; the known unrelated suite music/animation warnings persist.

Actual configured 0.11.5 installation also passed all four palettes, depth30, independent rendered-view checks, actual creature-agent clearance, and the live pacing HUD: tests/density-installed-pass.txt. Source runtime was not added as a data override. Sampled half-bounds reached width 84/height113 units with zero static-clearance obstructions. The test now awaits the HUD response before changing cells; an initial driver iteration correctly encountered the cleared state when it requested the old HUD and teleported in the same update.

Sequential configured full-suite frame samples (tests/density-baseline-pass.txt versus density-installed-pass.txt) held the 60 FPS cap: mean 16.77 ms with six actors in 0.11.4 versus 16.81 ms with 25 in 0.11.5; p95 both 16.67 ms. Capped short samples and warm file caches limit conclusions; this is not an uncapped deep-combat benchmark.

An isolated stock-engine old-format save fixture also passed: four original actor identities and their old reward eligibility persisted, adaptive pacing initialized, no ambient top-up occurred, and expired/portal-late population replies were rejected. Evidence: tests/density-legacy-pass.txt. This final guard check exercises the last population-token expiry/travel cleanup changes. All 59 installed runtime/document files were hash-checked against source; test helpers stay outside the release. Installed themed validation peaked at about 1.69 ms per four-candidate batch.

# 0.11.4 encounter contexts (2026-10-30)

Full-suite Isowind and base-content stock OpenMW runs both report [CONTEXT FIX] ALL PASS: tests/context-full-pass.txt and tests/context-stock-pass.txt. The same global/PLAYER test scripts exercise exact floor membership, unknown lookalike names, explicit refuge safety with a real active creature, actual office/hostile-interior/exterior/dungeon transitions, context-specific rendered UI object/text state, scheduler population/wave metrics, ordinary interior pack placement, a real bounded dedicated reinforcement group, portal retreat/resume, rejection of a stale-cell payload, isolated wilderness kill feedback, and save/load provider/HUD recovery. Tests load context-test.omwscripts plus the tests data directory into isolated profiles; the stock control replaces suite content with the three official masters, Dreamforged plugin and scripts. Personal saves are not used.

The first test iterations exposed deferred engine operations in the driver (newly teleported/created references are not yet present in the same update) and unsuitable unloaded-cell fallback coordinates; final tests wait for actions and use authored floor positions. Testing also caught prohibited UI destruction inside onTeleported; production now defers that cleanup to onFrame. Final logs contain no Dreamforged Lua handler errors. The existing full-suite music initialization/animation warnings are unrelated. Automated UI-object/text assertions do not establish visual layout quality. Density, promotion/drop tuning, patron narration, and native camera integration are not acceptance claims of this release.

All 56 installed files were hash-checked against source. A final launch through the actual configured 0.11.4 installation (no repository runtime data override) passed dungeon metrics, the rendered dungeon HUD, portal return, and refuge HUD checks: tests/context-installed-pass.txt. The active data directory was updated with a timestamped configuration backup; no personal save reset.

# 0.11.3 reinforcement repair (2026-10-30)

Clean full-suite Isowind and base-content stock OpenMW runs both report [REINFORCEMENT FIX] ALL PASS. Evidence: tests/reinforcement-isowind-pass.txt and tests/reinforcement-stock-pass.txt. Covered natural placement, actual pursuit and decreasing distance, independent request-time rendered-FOV/point checks, first/third/isometric views, isometric zoom, portal grace and cancellation, pending-request save/load cleanup, stale/duplicate replies, toggles, alternate candidates, cleared-floor recovery, collision-checked graph fallback and off-floor rejection, guardian adds, eight-owned-actor live cap, four-add cumulative cap, ordinary-wave suppression near guardians, and successful-add interval. Test due times are accelerated for selected cap checks; player health/fatigue protection and isolated userdata are development-only. No visual QA or high-density/pacing acceptance is claimed.

A separate second-floor test exposed a player-only navmesh failure: player bounds (22,22,65) returned missing mesh=2; forager/worker/rat bounds returned success=0. Evidence: tests/reinforcement-navigation-proof.txt. Registered scene-agent checks fixed it. The authored graph fallback is used only when meshes are absent, and every route segment is physically checked; registered mesh path failures remain blocking. The builder exports its collision tile set and keeps plugin/mesh geometry and reference IDs stable. Metadata is regenerated deterministically.

REINFORCEMENTS.md describes behavior and save compatibility. The historical task 03 experiments below intentionally reproduced the now-repaired defects. All 53 installed files were hash-checked against source; plugin and layout rebuilds are deterministic. A separate launch through the actual configured 0.11.3 installation placed a bounded hidden group and independently checked its rendered view, 30-degree FOV, and navigation metadata. Evidence: tests/reinforcement-installed-pass.txt. No new density, promotion, loot, or combat-stat multipliers were introduced.

# Task 03 diagnostic experiments (unreleased, 2026-10-30)

Three isolated full-suite experiments completed with no diagnostic-driver errors: isometric natural-wave/boss observation, the same suite and engine with Isowind scripts disabled, and a focused camera-phase probe. Evidence: tests/director-iso-diagnosis.txt, tests/director-control-diagnosis.txt, tests/director-camera-diagnosis.txt. The experiment intentionally reproduces failures: zero isometric waves after eight visible-point rejections; zero boss adds after two occupied-anchor rejections. The control placed a two-enemy group indoors and both actors entered combat. The focused probe records actual/event FOV 30 degrees, validation-frame/base FOV 80 degrees, and viewport ray half-angle about 40 degrees; all six anchor classifications disagree with an independent actual-FOV projection. These findings justify task 04; they are not passing gameplay reinforcement acceptance tests. The early manual control path probe returned status 2 and a later wave returned success 0; production wave failures in this run were visibility rejections, not proven navigation-readiness failures. No personal settings or player saves changed. Runtime instrumentation records bounded diagnostic state without changing counts, timers, or placement gates. See DIRECTOR-DIAGNOSIS.md for setup and limits. Installed release stays 0.11.2.

# 0.11.2 depth-aware archetype validation (2026-10-30)

Full-suite Isowind and base-content stock OpenMW runs passed deterministic native/optional sampling, all twelve floor themes, guardians, actual nearby combat, and the existing saved-guar migration checks. Source: tests/scripts/ashenloot_test/enemy_fix.lua and enemy_depth_checks.lua; evidence: tests/enemy-depth-full-pass.txt and tests/enemy-depth-stock-pass.txt. Depth samples include 1, 13, 25, 49, 97, and 121, plus authored-roster coverage across depths 1-80. Each palette's next cycle advances archetypes; high-depth exhausted native pools retain strong forms. Optional rates remain bounded and native-only sampling supplies fallback coverage.

After adding nonrespawning optional snapshots, a focused full-suite depth13 run additionally checked actual new-floor generation, a mod-added kwama grubber spawn, the single existing preparation target, real combat, world-pool exclusion, snapshot reuse, and save/load identity/persistence. Evidence: tests/enemy-deep-pass.txt. The sample catalog contained 134 optional records in the full suite and 12 with only the base game plus official expansions. Synthetic checks reject quest/pet/corpse/summoned/service/essential/scripted and unplaced special actors. These filters are conservative heuristics, not a guarantee about every third-party author's quest semantics.

Scaling audit: the new selector changes species choice only. Existing preparation target baseline + 1.25 per depth, health +8% per depth, damage +4% per depth, loot-budget +5% per depth, and prestige remain unchanged. Native species stats/resistances naturally affect difficulty; their combined balance remains task 05. No promotion/drop tuning was performed. Automated in-engine checks do not constitute visual QA or certify dungeon reinforcements (tasks 03-04). Installed 0.11.2 runtime files were hash-checked against source. An additional launch through the normal content configuration verified the expanded roster, depth curve, and actual first-floor population; evidence: tests/enemy-depth-installed-pass.txt. Earlier validation follows.

# 0.11.1 enemy selection validation (2026-10-30)

Full-suite Isowind and base-content stock OpenMW tests report [ENEMY FIX] ALL PASS; evidence is in tests/enemy-fix-full-pass.txt and tests/enemy-fix-stock-pass.txt. Checks cover all twelve floors, every theme, explicit guardians at depths 3/6/9/12, actual combat aggression, private-record exclusion from world pools, save/load repair of surviving legacy guars, corpse preservation, guardian promotion, health fraction, and idempotence. The plugin rebuild is deterministic. Installed runtime files were hash-checked against source; an additional launch through the actual configured 0.11.1 install populated the first floor with combat records and reported [ENEMY INSTALLED] ALL PASS (tests/enemy-installed-pass.txt). These are automated in-engine checks, not visual QA. The unrelated suite music initialization warning remains. Reinforcement behavior is not certified by these tests and remains tasks 03-04. The first-task diagnosis and detailed resolution are in ENEMY-SELECTION-DIAGNOSIS.md.

# Ashen Loot validation

## 0.10.29 World Boss tracker synchronization (2026-09-25)

- The packaged build loaded in OpenMW 0.51. The focused world-profile
  regression passed: an unresolved saved World Boss ID clears the director
  lock and actor reference so wilderness rolls can resume.
- The world profile then stopped at its later `Scavenging transfer` assertion.
  That test path is outside the World Boss changes in this release; no
  Dreamforged Lua runtime error was reported before the assertion. The full
  world-profile suite therefore is not recorded as passing.
- `git diff --check` passed. Visual confirmation of the boss bar/distance
  while a real boss is distant remains an in-game playtest item.

## 0.10.28 Lua cadence and scan cleanup (2026-09-25)

- The OpenMW 0.51 Lua 5.1 parser accepted all 26 Lua source/test modules;
  `git diff --check` passed.
- Static cadence review: player crosshair raycast 4 Hz; World Boss discovery
  and HUD refresh 2 Hz, with card recreation only on visible-value changes;
  chargen sampling 4 Hz; actor promotion/boss maintenance 1 Hz; idle NPC
  scavenging 0.1 Hz (travel checks 1 Hz); inventory/tome scans 1 Hz; outdoor
  director processing 1 Hz with its own 5-second decision cadence; active
  actor scan for summon removal only on expiry, at a 1 Hz check cadence.
- One-shot ground alignment waits approximately 0.05 seconds for placement,
  then exits. No unbounded retry loops or per-frame collection scans were
  found. Runtime profiling and in-game hitch measurement remain playtest items.

## 0.10.27 director diagnostics and NPC scavenging (2026-09-25)

- The Lua 5.1 parser bundled with OpenMW 0.51 accepted all eight changed Lua
  modules; `git diff --check` passed.
- Static review confirmed the debug view defaults off, is registered in the
  Interface settings group, and reports director state on a two-second event
  cadence. NPC scanning is staggered to a ten-second idle cadence, with
  one-second travel checks and protected generated drops excluded.
- No OpenMW runtime session or in-game playtest was run for this working-tree
  change. Verify HUD placement/state updates and that player-dropped gear is
  collected without NPCs disturbing generated rewards.

## 0.10.26 pressure milestones and skill-aware combat estimates (2026-09-24)

- The Lua 5.1 parser bundled with OpenMW 0.50 accepted all seven changed Lua
  modules; `git diff --check` passed.
- Event-voice paths were checked against the shipped 60-point frequency
  default: ordinary packs 25%; promoted spawns/kills 25/40/60% by tier;
  Relic 50%; Mythic and World Boss arrivals/victories 100%. The shared voice
  control scales these chances and zero mutes them. Prince-origin groups keep
  their Prince caption instead of receiving overlapping Dagoth promotion text.
- Player inventory/spell damage profiling is cached for 60 seconds, with the
  existing combat telemetry invalidation retained.
- OpenMW 0.51 runtime integration and in-game playtesting were not run for this
  working-tree change. Verify town Rest detection, pressure carry-over from
  dungeon kills, milestone captions, and weapon/spell skill weighting in game.

## 0.10.25 Prince and Vivec director encounters (2026-09-24)

- The isolated OpenMW 0.51 v4 profile passed all 73 settings controls and the
  full v4 regression, including all 19 roster entries, the three cycle gates,
  default one-to-two pacing, caption delivery, and save/reload. The v4 settings
  test also verified the new chance resets to its shipped default.
- In-game cadence, actual follower behavior, regional feel of themed pools,
  and caption overlap still need playtesting.

## 0.10.24 Director voices (2026-09-24)

- Lua parser accepted narration, global, player, settings and config scripts.
- Fresh isolated OpenMW v4 run passed all 72 native settings controls and the director-voice template, ad-lib, off-setting, cooldown and live player HUD event checks. Existing item, encounter and save/reload checks passed; no Lua runtime errors were logged.
- In-game feel, caption placement with other HUD mods, and the chosen frequency remain player-playtest items.

## 0.10.23 Lua idle-path performance pass (2026-09-15)

- Lua parser validation passed for the modified actor, global, and progression
  scripts.
- The existing isolated OpenMW run loaded the updated scripts without Lua
  errors; its unrelated fixture assertion still reports the pre-existing
  `Bow spell is not ranged` failure.

## 0.10.22 responsive outdoor director and den fixes (2026-09-15)

- Lua parser validation passed for the modified actor, progression, global,
  player, and config scripts.
- OpenMW 0.51 isolated v4-world profile passed all WORLD4 checks, including
  real navmesh spawns, bounded director additions, dungeon reruns, and save /
  reload preservation after the director changes.

## 0.10.21 tuned promoted hit targets (2026-09-15)

- Source tuning raises the fixed promoted targets to 4/6/9/18 hits while
  preserving rank ceilings and pressure-independent durability.
- The prior isolated v4 and v4-world runs passed against the same 0.10.20
  combat-profile code; this patch changes only the hit-count constants.

## 0.10.20 bounded combat durability and adaptive pacing (2026-09-15)

- Isolated v4 and v4-world profiles pass after the combat-profile rewrite.
- Promoted durability uses fixed 4/6/9/18 charged-hit targets and rank
  ceilings; promotion health affixes apply afterward and gear pressure is no
  longer an HP multiplier.
- Weapon proc profiling uses the strongest single direct-damage effect, with a
  two-second cadence, and persists a low-weight kill-time correction signal.

## 0.10.19 World Boss preparation and climax lockout (2026-09-14)

- Source and isolated-profile checks cover the two new boss settings, their
  defaults/bounds, the temporary distance suffix, and save-state initialization
  for the active outdoor boss id.
- Promotion now clears outdoor pressure and blocks director batches while the
  boss is alive; the existing boss-add path remains available. Boss death (and
  invalid demotion) releases the lock before the ordinary recovery window.
- Outdoor placement continues to use walkable forward positions, with the new
  preparation minimum applied to player-centered director requests only.

## 0.10.18 deliberate recovery and batched outdoor pacing (2026-09-14)

- OpenMW 0.51 loaded the safe-sleep Rest UI handler, state-version migration,
  ten-second director cadence, hostile-only crowd check, pending-request guard,
  and bounded terrain retry without Lua initialization errors.
- The existing isolated v4 regression passed all settings, generated records,
  promotions, loot, pacing, UI, and save/reload assertions after the runtime
  copy was synchronized. The world-profile smoke remains suitable for a
  focused exterior placement check before the next full world run.
- Safe-sleep detection is intentionally conservative: the public Lua API has no
  sleep-completed event, so only a Rest UI close after meaningful game-time
  advance in a non-`NoSleep` interior clears the outdoor pressure arc.

## 0.10.17 cadence correction (2026-09-14)

- Re-ran the OpenMW world profile after clamping the weapon/spell cadence to
  1.25–2 seconds; the cached DPS check, pacing-state check, placement, loot,
  rerun, and save/reload assertions passed.

## 0.10.16 paced pressure and DPS-aware promotion durability (2026-09-14)

- Re-ran both isolated OpenMW 0.51 profiles after the director state-machine
  and DPS estimator changes; settings, world placement, navmesh, promotion,
  loot, dungeon rerun, scavenging, and save/reload checks passed.
- Verified ordinary and non-boss victories continue building pressure, while
  World Boss victories still clear the arc and grant recovery.
- Verified the DPS estimator includes a strongest usable weapon or damaging
  known spell without changing the quick native time-to-kill of unpromoted
  wildlife; promoted health uses the documented Champion/Elite/Unique/World
  Boss target bands.

## 0.10.15 persistent outdoor pressure (2026-09-14)

- Verified ordinary wilderness victories increase encounter pressure and World Boss progress.
- Verified a rank-3 non-World-Boss victory increases both values instead of clearing the outdoor arc.
- Verified World Boss victory clears pressure/progress and grants recovery; settlement reset remains the deliberate second full reset point.
- Re-ran the settings and world regression profiles, including generated records, promotions, loot, UI, navmesh placement, dungeon reruns, scavenging, and save/reload, with no Dreamforged Lua errors.

## 0.10.14 director-safe defaults reset (2026-09-14)

- Changed Director intensity, Target World Boss cadence, and a general setting, invoked the actual deferred global-reset event, and verified all three returned to shipped defaults.
- Verified all 69 registered controls retain non-nil defaults and working setters after the reset.
- Verified the retired outdoor check-interval key is absent from the registered encounter group and produces no unknown-content errors during initialization or reset.

## 0.10.13 unified action director (2026-09-14)

- Verified all 69 streamlined native settings controls register with non-nil defaults and working setters; the all-settings reset still restores a changed value.
- Verified ordinary exterior victories increase both encounter pressure and World Boss progress, while a World Boss victory clears both and grants recovery.
- Re-ran the full generated-record, promotion, loot, UI, save/reload, real-navmesh, container, encounter, dungeon-rerun, and scavenging suites without Dreamforged Lua errors.

## 0.10.12 reliable all-settings reset (2026-09-13)

- Verified the shorter **Reset everything** label is fully visible in the native settings renderer.
- Verified the deferred reset restores a changed setting, leaves other mods' groups untouched, and emits the normal Dreamforged confirmation event.
- Re-ran the complete OpenMW integration and save/reload suite with no Dreamforged Lua errors.

## 0.10.11 stable settings reset layout (2026-09-13)

- Verified the new Dreamforged-wide reset group registers before General and compatibility in the OpenMW 0.51 settings page.
- Verified the dedicated reset renderer loads in MENU context and its deferred `Dreamforged_ResetSettings` event is accepted by the GLOBAL script without startup errors.
- Re-ran the complete OpenMW integration and save/reload suite: all 82 ordinary settings controls retained non-nil defaults and working global setters, and all generated-record, encounter, loot, promotion, progression, UI, and save/reload assertions passed.

## 0.10.10 den cleanup and settings reset (2026-09-13)

- Verified the dedicated menu script and reset-button renderer load in the OpenMW 0.51 menu context.
- Verified all 82 ordinary controls continue to retain non-nil defaults and working global setters alongside the reset action.
- Verified den overlays use a stable VFX id accepted by the actor animation API and are removed on the first dead-actor update.
- Re-ran the complete integration and save/reload suite.

## 0.10.9 adaptive reward pacing (2026-09-13)

- Simulated 1,000 director decisions and verified that saving, steady payout, and spending-spree outcomes all occur without overspending the reserve.
- Verified all payouts remain inputs to the bounded package resolver rather than bypassing promotion floors or item-count ceilings.
- Verified all 82 settings controls, including the four new director controls, retain valid defaults and global setters.
- Re-ran the complete OpenMW 0.51 integration and save/reload suite.

## 0.10.8 bounded loot budgets (2026-09-13)

- Deterministically simulated 5,000 reward packages across all five enemy ranks.
- Verified per-rank minimum/maximum package sizes, promotion quality floors, low-tier caps, the six-drop ceiling, and the independent World Boss Mythic roll.
- Verified ordinary enemies remain supply-oriented while promoted rewards spend leftover budget on quality upgrades rather than cheap-item volume.
- Re-ran the complete OpenMW 0.51 integration suite after the reward resolver change.

## 0.10.7 experimental creature dens (2026-09-13)

- A targeted real-world run forced a den encounter, dynamically cloned and placed the stationary Kwama Queen record, then produced family-wave additions through the exterior navmesh with no creature-record or animation errors.
- Threat accounting now uses saved per-actor costs derived from requested encounter level versus combined character/gear power; dens cost two points and all child waves share the same live budget.
- The full isolated regression passed all visible settings, record generation, progression, encounters, inventories, UI initialization, and save/reload. Physical den combat, exact particle appearance, and long-session pacing remain live-playtest items.

## 0.10.6 outdoor pressure director (2026-09-13)

- Exterior population is now driven by timed player movement, accumulated quiet-roll pressure, a live nearby-add cap, health/threat respite, and forward-biased local placement.
- Promoted exterior deaths pause pressure for 20/45/90 seconds by tier; World Boss deaths create a three-minute safe window in that exterior cell.
- Interior anchor population and rerunnable dungeon behavior are unchanged.
- The complete isolated regression passed all 78 visible settings, generated records, progression, encounters, inventories, UI initialization, and save/reload. A targeted exterior run then moved the player through a real Ashlands navmesh and produced a bounded forward group containing three different loaded creature records. Expected test-harness quit warnings were the only script traceback.

## 0.10.5 World Boss table and addition budget (2026-09-13)

- Deterministic rules coverage verifies the exact 1/2/7/20/30/20/20
  Common-through-Mythic World Boss distribution before upward modifiers.
- World-placement coverage now reads the explicit `additionalCount` cell
  budget. Native actors, identity replacements, and separately capped boss
  adds are excluded from that counter.
- The full isolated OpenMW regression passed through save/reload. The
  world-placement run passed the updated additional-budget, navmesh, scaling,
  and inventory-transfer checks; its later fixture setting writes hit the
  profile's pre-existing `Unexpected content key` registration issue rather
  than a Dreamforged callback failure.

## 0.10.4 natural World Boss rewards (2026-09-13)

- Rules coverage confirms the World Boss rarity bonus widens the Relic slice
  without clamping overflow into Relic; normal six-attempt rewards remain
  independent of the separate Mythic roll.
- The isolated OpenMW regression should be rerun before packaging. Existing
  0.10.3 suites passed settings, generated records, promotions, loot, UI, and
  save/reload.

## 0.10.3 rarity color and weighting fix (2026-09-13)

- Deterministic rules coverage confirms rarity bonuses cannot collapse into a
  Relic overflow: a high promoted roll reaches Legendary, while the natural
  Relic percentile remains reachable.
- Ground-glow construction now consumes `R.rarities[tier].color`, the same
  table used by salvage and target-card text.
- Full isolated OpenMW regression should be rerun before packaging; the prior
  0.10.2 run passed all settings, item/effect generation, promotions, loot,
  UI, and save/reload checks.

## 0.10.2 player handoff and rarity polish (2026-09-13)

- The clean isolated OpenMW regression passed all settings, generated item and
  spell-tome records, promotions, inventory/container remix, ground rewards,
  UI, and save/reload checks after adding player-reserved ground rewards and
  World Boss corpse-card labeling. No Dreamforged `FAIL`, Lua callback error,
  or `onUpdate` failure was emitted.
- Fresh procedural rewards remain protected while loose; ordinary player-dropped
  gear remains eligible for NPC scavenging. The authoritative unowned-item
  transfer path remains covered by the world regression.
- Natural Relic rarity rolls and equal Legendary/Relic family weighting are
  covered by deterministic rules checks.
- Logs: `tests/v4-profile/openmw.log` (clean run at 00:25:30) and
  `tests/v4-world-profile/openmw.log` (clean run at 00:29:11).

## 0.10.1 terrain-aware ground placement (2026-09-12)

- The full isolated OpenMW regression passed all settings, generated item and
  spell-tome records, promotions, inventory/container remix, ground rewards,
  UI, and save/reload checks with the short-lived local ground-probe script
  enabled. No `FAIL`, `ERROR`, or Lua-error entries were emitted.
- Ground rewards retain their forward fan while the local helper returns a
  walkable height-map/world-collision position to the global script; unusual
  geometry keeps the original lifted fallback.
- Log: `tests/v4-profile/openmw.log` (run `ground-align-test-20260912d.log`).

## 0.8.1 world-boss mythics (2026-09-11)

- The full isolated regression created all ten mythic staff and four mythic
  wearable records, verified metadata, directly invoked a random friendly
  summon, and completed all advancement, loot, encounter, UI and save tests.
- Log: `tests/v4-profile/mythic2-stdout.log`.

## 0.8.0 Ashen advancement (2026-09-11)

- The full isolated regression created at least 115 advancement records: all 27
  skills' 50/75/100 passives, 27 signature actives, and ten specialization
  milestones. It verified cooldown rejection and three-charge game-time state.
- Effects and real-world suites passed prior proc, ranged, scaling, navmesh,
  container, dungeon-rerun, NPC equipment, and save/reload coverage.
- Logs: `tests/v4-profile/advancement3-stdout.log`,
  `tests/effects-profile/advancement-stdout.log`, and
  `tests/v4-world-profile/advancement-stdout.log`.

## 0.7.10 NPC boss names and caster/ranged pass (2026-09-11)

- The isolated full regression preserved authored NPC names across twenty
  deterministic race/specialization title rolls, verified six distinct scroll
  recipes, and passed all prior item, encounter, inventory, UI, and save/reload
  checks.
- The effects suite equipped a generated bow and proved its custom on-hit proc
  damages the target through the ranged physical-hit path. All enemy/equipment
  proc tests and cooldown persistence also passed.
- Test logs: `tests/v4-profile/run-new-stdout.log` and
  `tests/effects-profile/run-new-stdout.log`.

## 0.7.8 recovery potion and loose-item pass (2026-09-11)

- The full isolated regression passed all 50 settings; sampled every loose-item
  gradient tier; verified Minor, normal, and Super potion naming; checked the
  native red health and blue mana icons; and passed all prior item, NPC,
  encounter, UI, and save/reload cases.
- The real-world shrine fixture classified Assarnatamat correctly, enumerated
  two safe original placed items, selected and replaced one in position at the
  default 15% roll, and preserved its processed-cell state through save/reload.
- Test logs: `tests/v4-profile/openmw.log` (14:44) and
  `tests/v4-world-profile/openmw.log` (14:45).

## 0.7.7 NPC gear gradient (2026-09-11)

- The full isolated regression passed all 48 settings and verified default
  ordinary/Elite/world-boss Ashen chances of 5/17/35%, alongside the native
  enchanted tier. A real NPC's equipped weapon and cuirass were replaced with
  same-type level-aware gear, the originals were removed, repeated processing
  stayed stable, and save/reload preserved the result.
- The real-world suite passed NPC scavenging/equipment, ownership protection,
  container gradients, encounters, dungeon reruns, and save/reload unchanged.
- Test logs: `tests/v4-profile/openmw.log` (14:32) and
  `tests/v4-world-profile/openmw.log` (14:33).

## 0.7.6 container loot gradient (2026-09-11)

- The isolated full regression sampled the broad native pool, confirmed the
  curated miscellaneous valuables category, and exercised ordinary, valuable,
  and native-enchanted outcomes from the locked-chest gradient. All existing
  item, encounter, class, inventory, UI, death, and save/reload checks passed.
- The real-world fixture created and locked a safe dungeon container at level
  80, remixed its contents, independently added generated Ashen gear, and
  preserved the result through save/reload. Its cell summary reported 2/2
  selected containers, 12 remixed stacks, and 2 generated prizes.
- Test logs: `tests/v4-profile/openmw.log` (14:23) and
  `tests/v4-world-profile/openmw.log` (14:24).

## 0.7.5 broad encounter pool, level band, and dungeon reruns (2026-09-11)

- The isolated full regression passed all 47 settings, sampled 250 Random-mode
  selections, confirmed a broad catalog, land/flying locomotion, safe generic
  encounter membership, player-relative target levels, and swimming-anchor land
  packs. Existing item, boss, class, inventory, UI, death, and save/reload checks
  also passed.
- The real-world fixture placed navmesh-validated groups, replaced a distant rat
  with a safe loaded-list creature, directly verified a level-50-native creature
  downscales its actual level and health for a level-one target, generated a
  five-enemy dungeon rerun wave at remembered positions, and preserved the
  results through save/reload.
- The combat-effects profile re-passed all sixteen native enemy abilities, all
  fourteen real hit-handler procs, cooldown/non-stacking behavior, and native
  damage/drain behavior before the isolated harness stopped advancing at its
  later poison-immunity stage. The complete 0.7.4 effects run remains valid for
  the unchanged proc code; the 0.7.5 actor change is confined to level scaling.
- Test logs: `tests/v4-profile/openmw.log` (14:00),
  `tests/v4-world-profile/openmw.log` (13:56), and
  `tests/effects-profile/openmw.log` (13:50 partial rerun).

## 0.7.4 reactive equipment effects (2026-09-11)

- Rules/record regression constructed every new prefix and suffix and verified
  all six scripted proc definitions are reachable from generated equipment.
- The isolated real-engine effects profile equipped generated gear and verified
  melee thorns, elemental chance-on-hit, when-struck nova damage, safe creature
  Command, capped Crushing Blow, and a chain shock reaching a second hostile.
- The complete V4 regression also passed native open-wound/paralysis/Command
  record construction, every existing loot and enemy feature, and save/reload.
- Test logs: `tests/v4-profile/openmw.log` (09:28 run) and
  `tests/effects-profile/openmw.log` (09:29 run).

## 0.7.3 complete enemy-modifier selection (2026-09-11)

- The rules regression verifies that all fourteen supported modifiers are in the
  procedural selection pool and that only the two intentionally retired
  fatigue-damage variants are excluded.
- The isolated real-engine combat profile instantiated all sixteen definitions,
  applied all sixteen passive abilities, and triggered all fourteen defined
  attack/retaliation spells through actual combat-hit handlers. It also passed
  miss/magic-hit rejection, cooldown deduplication, native damage and resistance,
  caster attribution, disable behavior, and save/reload persistence.
- The full V4 regression passed all loot, Relic, boss, encounter, class,
  inventory-remix, progression, death-reward, UI, and save/reload checks.
- Test logs: `tests/v4-profile/openmw.log` and
  `tests/effects-profile/openmw.log` (09:16 and 09:17 runs).

## 0.7.2 world-boss eligibility, presentation, and names (2026-09-11)

- The full isolated OpenMW 0.51 regression passed all 43 settings, item/Relic
  creation, expanded boss-name diversity, land-only swimming-anchor packs,
  aggressive-versus-peaceful boss eligibility, indoor size classes, HUD
  creation, combat rewards, and save/reload without Ashen Lua errors.
- Eighteen deterministic Rat boss seeds produced at least eight distinct full
  names from the new three-given-name/twelve-epithet combination system.
- The bottom HUD uses a fixed 760-pixel dark-red bar and a full-width centered
  name row. Normal-play review at the user's UI scale and outdoor model-size
  extremes remains appropriate.
- Existing peaceful bosses are demoted when activated and their cell rolls are
  reopened. This migration was source-reviewed; it was not run against the
  user's real character save.

## 0.7.1 ground markers and exterior placement (2026-09-10)

- The full isolated OpenMW 0.51 regression passed all 43 settings, item and
  Relic generation, creature pools, starter kits, inventory remix, progression,
  ground rewards, world-boss state, and save/reload without Ashen Lua errors.
- Dynamic rarity markers were created from Morrowind's native model-less
  `yellow light` template; the rejected empty-model draft and visible torch
  inheritance are gone.
- The exterior smoke profile placed nine generated actors using the new walk-
  navmesh, ground, slope, water, clearance, distance, and crowding validation.
  Placement logs confirmed successful 3/3 groups and zero-result refunds.
- Existing saves migrate away old marker objects. Normal-play review of light
  color/strength and density in newly visited cells remains appropriate.

## 0.7.0 world bosses and Relics (2026-09-10)

- The isolated engine regression generated a Relic from the real Daedric
  Crescent template, verified tier 5 and expanded enchantment effects, created
  a six-modifier 4.5x-health world boss, and retained it through save/reload.
- All 43 native settings controls initialized and their setters passed.
- The remaining validation is normal-play boss frequency, HUD placement with the
  user's UI suite, physical scale by creature model, and long-term Relic balance.

## 0.6.3 wilderness anchor fix (2026-09-10)

- The full isolated 39-setting, item, encounter, death, and save/reload suite
  passed after allowing peaceful native creatures to anchor wilderness packs.
- The live OpenMW log showed Ashen Loot 0.6.2 loading without Lua/director errors;
  the sparse Pelagiad-Balmora result was traced to the Fight 80 anchor filter.
- Normal-play density on previously unvisited exterior cells remains the required
  visual/encounter validation.

## 0.6.1 lifecycle fix (2026-09-10)

- The isolated 39-setting/item/encounter/save-reload regression passed with no
  Lua errors after the class lifecycle and ground-light changes.
- Source review verified that Ashen class bonuses now wait for completed chargen
  and initialized NCGDMW state, then use NCGDMW's public Attribute/Skill API.
- Visual strength of the new 180-unit rarity pulse and the restored regional
  groundcover set still require normal in-game review.

## 0.6.0 focused validation (2026-09-10)

- Generated `AshenLoot-Classes.esp` from the checked-in builder and parsed it with
  OpenMW's `esmtool`.
- Confirmed all five CLAS records are playable and have the intended favored
  attributes, specialization, five major skills, and five minor skills.
- Confirmed the class bonus is persistent and bounded: +10 majors, +5 minors,
  capped at 100, and guarded by saved `classBoosted` state.
- Executed all five starter kits in the isolated OpenMW profile and verified every
  War Mage and Conjurer starter spell is present on the player.

## 0.5.3 focused validation (2026-09-10)

- The isolated OpenMW regression passed all 39 settings, encounter modes, inventory/effect generation, rewards and save/reload with the 1,000-unit default. Log: `tests/v4-profile/spread1000-stdout.log`; stderr was empty.
- Version-5 saves using exactly 3,000 are migrated once; other configured spread values are not changed.

## 0.5.2 focused validation (2026-09-10)

- The isolated OpenMW suite passed all 39 settings plus the existing item, effects, encounter, inventory, reward and save/reload regression. Log: `tests/v4-profile/guards-stdout.log`; stderr was empty.
- Guard recognition, higher scaling/equipment and the settlement bypass share the normal once-per-reference director path. Guards exit that path before promotion, supply supplementation or extra-group creation.
- Civilian scavenging count is saved in the NPC-local script. Proactive AI behavior and interaction with the user's guard-consistency mod still require normal-play observation.

## 0.5.1 balance validation (2026-09-10)

- The isolated base engine suite passed all 36 Script Settings, item/effect generation, Similar/Random pools, cliff-racer exclusion, broad inventory remix, NPC loadouts, ground rewards and save/reload under the 1.5 density default. Log: `tests/v4-profile/balance-stdout.log`; stderr was empty.
- Density arithmetic and group sizing are deterministic. Ordinary health/strength changes run through the existing once-per-reference local scaling guard, so saved actors do not compound the new formula.
- This is a cohesion pass, not a measured full-playthrough calibration. Average realized population, time-to-kill, potion surplus and economy value still require playtesting in newly visited cells.

## 0.5.0 focused validation (2026-09-10)

Isolated OpenMW 0.51 runs; no real character save was opened or modified.

- Base profile: all 35 native settings initialized and their global setters worked; 80 existing item combinations, all new equipment/monster effect records, Similar/Random creature modes, extra cliff-racer exclusion, broad inventory remix with Ashen affix layering, ground-light creation, NPC loadouts, rewards and save/reload passed. Log: `tests/v4-profile/v5-final-stdout.log`; stderr was empty.
- Tamriel Data / TR_Mainland / QuickLoot profile: expanded loaded-content pools, settings, effects, inventory remix, ground lights, loadouts and save/reload passed. Log: `tests/v4-tr-profile/v5-stdout.log`; stderr was empty.
- Scavenging behavior was corrected from normal-play feedback and retains earlier controlled transfer/equipment coverage. Its longer-range spontaneous walking still requires another normal-play observation.
- Inventory remix protects scripted records and limits containers to unowned, unscripted dungeon containers. This is an original level-aware implementation informed by World Randomizer's broad type/subtype pooling; it is not a bit-for-bit reproduction.

## 0.4.0 validation (2026-09-09)

Installed OpenMW 0.51, isolated temporary characters and save directories. No real character save was opened or overwritten.

- `tests/v4-profile`: 80 combinations across item levels 1/10/30/60, all four rarities and five base item types. Verified two/three/four magical effects, actual native staff/bow casting types, melee charge/cost, 12 generated potion/scroll variants, NPC wielded weapon/worn armor upgrades, promotion ranks, creature healing, ground equipment, duplicate-death protection, dynamic-record and director save/reload.
- `tests/v4-tr-profile`: the same suite with Tamriel_Data.esm, TR_Mainland.esm and QuickLoot, without Fresh Loot or World Randomizer. All 27 native Script Settings controls initialized with non-nil defaults and working global setters. Logs: stdout.log / stderr.log in that profile.
- `tests/v4-world-profile`: real walking-navmesh placement in Assarnatamat, saved cell budgets, level-30 creature scaling, guaranteed dungeon elite, distant rat replacement with an actual different creature tier, unowned weapon transfer/equip and rejection of owned equipment. Save/reload retained generated encounters and scavenged gear.
- `tests/effects-profile/v4-stdout.log`: existing real Combat handler regression, with director replacement/scaling disabled to keep controlled fixtures stable. All ten legacy-compatible passive abilities, nine attack/retaliation procs, missed/magical-hit rejection, duplicate-proc suppression, damage, lifesteal, magicka/fatigue changes, poison immunity, disable setting and saved cooldowns passed. This includes legacy modifiers retained for existing saves, although new procedural rolls exclude fatigue-damage modifiers. Missing optional postprocess shaders in this isolated profile are unrelated to Lua/combat behavior.

Final successful runs contain no Lua failures. Earlier failed runs informed fixes for armor slot names, test fixtures, simultaneous item moves, menu storage initialization and sphere-cast API limitations. Startup warnings for the test scripts' deliberate core.quit() are expected.

Limits: no full playthrough, whole-load-order compatibility claim, visual screenshot approval, long-term economy balance, proof of all NPC schedule-mod interactions, or migration test of real player saves. Pickup/equipment validation uses controlled requests; spontaneous walking/scavenging and civilian self-defense require normal-play observation. Dungeon grouping is per-cell and population budgets do not regenerate. Placement rejection may produce fewer extra enemies than the configured maximum. Northern/modded creature classification remains heuristic. Old saves can retain previous mods' baked changes after those mods are disabled.

## Historical validation
# Ashen Loot engine validation â€” 0.3.0 and historical 0.2.0 checks

Engine: installed OpenMW 0.51.0, revision f4bec41444; LuaJIT 2.1.

## 0.3.0 combat/lore pass

All profiles below are isolated from real character saves. The earlier 0.2 results below remain as historical coverage, not a description of the new effects.

- Item/UI regression: all 240 combinations of six prefixes and eight suffixes on five base items generated real engine records. Checked exact effect IDs against both weapon and wearable affixes, ranged bow enchantment range, natural tier gates, primary-effect names, thematic trophy matching, cache reuse, native settings menu defaults/setter callbacks, Fresh Loot recognition, rewards and save/reload. Log: `tests/settings-fix-stdout.log` (the filename is retained from the previous fix).
- Combat profile: all ten passive elite abilities applied through the real engine. All nine proc/retaliation spells triggered through actual `I.Combat.onHit` handlers, with correct caster attribution and no duplicate stacking from rapid hits. Misses and magic hits did not proc. Verified actual fire/frost/shock/poison health loss, Absorb Health caster healing, magicka drain and fatigue retaliation. Native poison immunity prevented damage. Disabling the mod suppressed new procs. Save/reload retained generated proc records, cooldown timestamps and rules identity. Log: `tests/effects-profile/engine-stdout.log`.
- Combined Fresh Loot 3.4.5 / World Randomizer 0.6.7 / Tamriel Data / TR_Mainland profile: Balanced defaults and live Testing/Custom settings, replacement creature `t_glb_fau_horkergrey_04`, real mainland creature `t_cyr_cre_dreu_01`, delayed promotion and later base-health reroll, fast ordinary kill/drop, native inventory randomization, and save/reload all passed. Log: `tests/compat-profile/engine-stdout.log`.

No Lua errors or stderr output appeared in these successful runs. Engine warnings for the test harness's deliberate `core.quit()` are expected. These are controlled combat events, not a manual full playthrough. Native shield reflection/retaliation, every resistance/absorption/reflect combination, long-term equipment stacking and the entire remaining user mod list were not exhaustively tested. Impact VFX use installed native assets; no visual screenshot review was performed.

The two supplemental metaphysical sources and the separation between lore evidence and invented mechanics are documented in `LORE-NOTES.md`.

## 0.2.0 settings hotfix

The original startup section reset exposed a bug in the installed engine's `scripts/omw/settings/menu.lua`: its whole-section change handler calls `renderGroup(group)` without the global flag. The resulting controls use player storage and lose global renderer arguments. Ashen Loot now initializes defaults with individual key writes. No engine files were changed.

The added `tests/scripts/ashenloot_test/settings_ui.lua` wraps the installed native renderers and exercises their actual menu setter callbacks. It verifies all nine initial values, changes every toggle, both percentages, the delay, the preset and the F8/F9 selector, checks global storage, then restores defaults. This tests the menu/storage integration; it does not simulate physical mouse clicks. The regression engine run also verifies loot, elite abilities, Fresh Loot integration and save/reload. Results: `tests/settings-fix-stdout.log`.

Actual OpenMW sessions, with isolated config/user-data/save directories under `tests`. No existing character saves were loaded or altered. The normal `openmw.cfg` was not edited. Runtime tests used Morrowind.esm, Tribunal.esm, Bloodmoon.esm and Ashen Loot. The final run also loaded the installed Fresh Loot 3.4.5 scripts and enchantment addon.

## World Randomizer and mainland coverage

An additional isolated profile loaded **Fresh Loot 3.4.5, World Randomizer 0.6.7, Tamriel_Data.esm and TR_Mainland.esm together**. Its final combined run completed successfully at 22:29 local time. It exercised the installed randomizer's actual creature replacement and actor event handlers, rather than a mock implementation. Combat AI was disabled in that test profile to prevent guild NPCs killing the fixtures; controlled Combat hit events established player hostility.

Passed:

- Testing defaults (50% elites / 100% ordinary drops), Balanced (16% / 12%), and live Custom percentages.
- Actual World Randomizer creature replacement. The disabled original was not promoted, and the replacement was eligible and subsequently promoted. The final run selected `tr_m1_lud_stcent_02`.
- A real Tamriel Data creature, `t_cyr_cre_dreu_01`, received an elite promotion after a delayed randomizer health update. No allowlist entry or custom patch for that record was required.
- No promotion before the configured quiet period. The generated name retained the source creature's name.
- Randomized base health 80 remained 80, with a separately tracked 40-point elite modifier and 120 current health. A later reroll to base 160 recalculated the bonus to 80 without changing the randomizer's base value or stacking the old bonus.
- A successful lethal player hit before the promotion delay produced ordinary loot at 100% chance, without promoting the corpse.
- Generated elite corpse loot was excluded from the randomizer's generated data pool and survived its actual inventory-randomization handler.
- Actual save/reload preserved a living replacement elite's ability and health modifier, the Testing settings, corpse loot and reward deduplication.

The full combined log is `tests/compat-profile/engine-stdout.log`; stderr was empty, with no Lua errors or layout warnings in the successful run. Earlier failing test runs exposed and led to fixes for event timing, settings leaking between characters, and the engine's base-stat behavior for native Fortify Health. Final elite health uses the separate dynamic-stat modifier instead.

## Item/UI regression suite

Passed checks:

1. Repeatable random sequence; all four rarity tiers reachable; 1,000 enemy rolls without repeated modifiers within a champion.
2. 120 actual item/enchantment combinations: every prefix/suffix combination on an iron longsword, iron cuirass, common ring, chitin short bow and iron war axe. Verified generated names/enchantments and nonempty effect lists through engine records.
3. Correct cast mode for axe (on strike) and bow (on use).
4. Forced generation of each rarity and reuse of an identical cached record.
5. Player exclusion, generic rat eligibility, and elite promotion on the original creature reference.
6. Elite ability present in the creature's actual spell list, with the expected active-effect magnitude.
7. Colored loot browser created in the player UI context; no Lua layout warnings in the final run.
8. Real Fresh Loot-generated item recognized by the rarity bridge and browser.
9. Corpse reward created, and duplicate death-event calls did not create additional loot.
10. Actual save and reload preserved generated item names, enchantment records, elite identity data and reward tracking; replaying the death event after reload did not duplicate loot.

Full regression console output is retained in the development source's `tests/engine-stdout.log`. The standard Script Settings page is registered using OpenMW's own number, checkbox and select renderers and the mod's localization resource.

Limitations of these checks: they establish API/runtime behavior, not long-term gameplay balance, full visual QA, full-mod-list compatibility, all combat interactions or UI compatibility with QuickLoot/Pretty Loot/Inventory Extender. The native engine save thumbnail omits HUD overlays, so it was not usable for visual inspection of the new UI. Existing stock UI was not replaced.

Test harness files remain in the source directory only and are intentionally omitted from the distributable package. Neither `smoke.omwscripts` nor `compat.omwscripts` should be enabled in normal play: the harnesses deliberately create actors and inventory, manipulate fixtures and test settings, save/reload and exit the engine.


## Simple wilderness spread follow-up
User requested minimal validation. One isolated engine smoke check passed: six extra exterior actors generated, with no Lua errors. Log: tests/v4-world-profile/spread-stdout.log. No balance, slope/water or placement-quality pass was performed.

## 0.8.2 catastrophic-momentum regression

The isolated v4 engine suite passed after replacing Reckless Speed with the Boots of Catastrophic Momentum. OpenMW successfully created all ten mythic staves and four mythic wearables, including the boots' constant-effect Fortify Speed 500 and Fortify Acrobatics 500 enchantment. The complete item, boss, advancement, encounter, inventory and save/reload regression also passed. Log: `tests/v4-profile/momentum-stdout.log`.

## 0.8.3 controller-settings regression

The isolated v4 engine suite loaded the controller handler without Lua errors and verified that all 54 Script Settings controls, including the new Modifier, Cycle, and Activate selectors, have non-nil defaults and working storage setters. The complete item, boss, advancement, encounter, inventory, and save/reload regression passed. Log: `tests/v4-profile/controller-stdout.log`. Physical controller button presses still require in-game playtesting.

## 0.8.4 unsafe-chaos regression

The isolated v4 engine suite verified safe-mode rejection and unsafe-mode admission using a protected active NPC and an artifact record. It also confirmed that the artifact enters the procedural Ashen base pool only while Unsafe Chaos is enabled. All 55 Script Settings controls and the complete item, boss, advancement, encounter, inventory, and save/reload regression passed. Log: `tests/v4-profile/unsafe-stdout.log`.

## 0.8.5 population-anchor and branding regression

The unsafe fixture remains eligible for promotion and item-pool expansion but is explicitly rejected as a reinforcement anchor. Ordinary safe encounter records retain the cell director's configured population path. The rebuilt class plugin reports Dreamforged names for all five classes and Dreamforged author metadata. All 55 settings and the complete engine/save-reload suite passed. Log: `tests/v4-profile/dreamforged-085-stdout.log`.

## 0.8.6 exterior horde and full-safe-pool regression

An isolated exterior test used Unsafe Chaos off, Random mode, density 3, and the 16-slot base exterior budget. Proximity activation plus progressive maximum-density placement produced all 48 allowed additional actors using 42 distinct creature records. The normal suite then passed all 56 settings and the complete item, boss, advancement, encounter, inventory, and save/reload checks. Logs: `tests/v4-world-profile/horde-stdout.log` and `tests/v4-profile/dreamforged-086-stdout.log`.
## 0.8.7 bounded exterior group regression

- Settings regression covers all 60 controls, including anchor chance, group bounds, and spawn-ring minimum.
- Exterior pack smoke test uses one native anchor with a forced 3–5 group and verifies that only 3–5 additions exist after processing settles, proving generated actors do not chain.
- Placement rejects candidates inside the configured minimum from either player or native anchor; the bounded test completed using the 450–1000 ring.
- Engine results: one forced native anchor produced four actors from its configured 3–5 range and remained bounded; the complete regression passed all 60 settings and all existing systems. Logs: `tests/v4-world-profile/bounded-087-stdout.log` and `tests/v4-profile/dreamforged-087-stdout.log`.
## 0.8.8 rarity-aware gear pressure regression

- Pure scaling checks verify no health increase at equal player/gear level, 2x health at ten effective levels over the player, and the 3x cap for extreme equipment.
- A low-level Relic generated from a Daedric battle axe is checked against its charged-damage ceiling, guarding against the former 200+ maximums.
- The complete engine regression continues to cover generated records, all settings, encounter scaling, bosses, inventories, progression, and save/reload.
- Full OpenMW 0.51 regression passed on 2026-09-12; log: `tests/v4-profile/dreamforged-088-stdout.log`.
## 0.8.9 boss escalation regression

- Forced promotions under maximum 3x gear pressure verify rank-specific health scaling, including a 13.5x world-boss profile (4.5x baseline times 3x gear pressure).
- Existing encounter tests verify generated actors remain excluded from population-anchor recursion; boss adds use the same marked generated-actor path and are capped independently at six living reinforcements.
- Full OpenMW 0.51 regression passed on 2026-09-12; log: `tests/v4-profile/dreamforged-089-stdout.log`.
## 0.9.0 uncapped scaling, grouped settings, and ground-drop regression

- Pure checks preserve the level-100 baseline, verify a 5x prestige multiplier at level 500, and confirm Random generated encounters retain target level 500.
- Settings validation covers all 60 controls across eight saved category groups and verifies each renderer callback writes to its mapped storage section.
- Ground-drop validation requires the generated equipment object to land more than 80 units from the dead actor instead of remaining inside its body.
- Full OpenMW 0.51 regression passed on 2026-09-12; log: `tests/v4-profile/dreamforged-090-stdout.log`.
## 0.9.1 exterior activation and settings regression

- Settings validation covers all 63 controls across eight groups, including activation minimum, wilderness reset toggle, and reset duration.
- Maximum-density exterior smoke uses Random mode, a 100–8000 activation band, 100% anchor chance, 3–5 additions per native anchor, and the 48-actor cell ceiling; it requires at least 24 visible additions across at least six creature records without exceeding the cap.
- Spawn placement retains the player-centered exclusion radius but no longer rejects otherwise-valid positions for proximity to the source anchor.
- Targeted OpenMW exterior test produced 51 bounded additions across active same/adjacent cells using 44 creature records; every individual cell remained within its 48-addition maximum. Generated actors receive a direct player-targeting Combat package. Log: `tests/v4-world-profile/exterior-091-stdout.log`.
- Complete OpenMW regression passed all 63 settings plus loot, promotion, progression, encounter, inventory, ground-drop, and save/reload checks. Log: `tests/v4-profile/dreamforged-091-stdout.log`.

## 0.9.2 promotion-ladder World Boss regression

- Source inspection confirms no runtime `worldBossRolled` or per-cell World Boss eligibility gate remains.
- World Boss eligibility is passed into the ordinary promotion call and rolled only inside the successful-promotion branch; forced dungeon leaders use the same conditional roll.
- Settings expose the complete descending ladder: promotion, World Boss, Unique, Elite, then Champion fallback (64 total controls).
- Exterior native actors remain independently proximity-processed, generated actors remain ineligible as anchors, and the cell count remains the sole population ceiling.
- OpenMW 0.51 loaded all modified scripts without Lua initialization errors. The legacy full-suite fixture currently stops on pre-existing unrelated defaults and bow-range assertions, so this release is marked for focused in-game validation.

## 0.9.3 active World Boss cap regression

- Promotion eligibility counts living World Boss metadata among actors currently in the candidate's cell immediately before every promotion.
- At the default cap of 1, the first successful World Boss closes that rung for subsequent actors while leaving Unique, Elite, and Champion outcomes available.
- The counter ignores dead bosses and actors outside the candidate cell, allowing the slot to reopen dynamically.
- Settings validation now enumerates 65 controls, including the 1–10 active-cell boss ceiling.

## 0.9.4 configurable World Boss reinforcement regression

- Settings validation enumerates 70 controls, adding initial delay, repeat interval, wave minimum/maximum, and living-add cap.
- Runtime scheduling reads the configured delays; wave generation orders reversed minimum/maximum values safely and clamps each wave to remaining capacity.
- A zero living-add cap prevents both scheduling and global wave creation.

## 0.9.5 dynamic base-quality regression

- OpenMW 0.51 loads the dynamic loaded-record classifier and revised item-record metadata without Dreamforged Lua initialization errors.
- Base-quality bands are computed independently within equipment subtype from native performance fields; selection chooses the nearest populated band after the level-influenced roll.
- Level 1 has exactly one top-band result on an unmodified d100 roll, while the logarithmic level bonus shifts odds rather than imposing a minimum tier.
- Safe mode excludes scripted, enchanted, quest/unique/artifact-labeled, test, and placeholder records; loaded ordinary expansion and mod records require no name allowlist.
- The legacy full-suite fixture still halts on its previously documented unrelated initial-settings and bow-range assertions before procedural drop checks, so live catalog distribution remains an in-game validation item.

## 0.9.6 reforging exchange regression

- OpenMW 0.51 loads the interactive player UI, global transaction handlers, configurable F9 selector, and persistent exchange state without Dreamforged Lua initialization errors.
- Salvage requires a valid player-owned generated item and rejects equipped objects globally even if a stale UI callback is invoked.
- Coin combining is server-authoritative, consumes three coins of one tier, and creates one coin of the next tier; Relic is the ceiling.
- Reforging requires five exact-rarity coins and the full level-scaled gold fee; failed item generation refunds both currencies.
- Settings enumeration covers 71 controls. Mouse interaction and custom-mode presentation remain explicit live-playtest items.
- The complete OpenMW regression passed all 71 settings plus loot, promotion, progression, encounters, inventory, UI initialization, and save/reload checks after coin combining was added. Log: `tests/v4-profile/dreamforged-096b-stdout.log`.

## 0.9.7 automatic salvage regression

- Five independent rarity settings default off and are included in native settings enumeration (76 controls total).
- The inventory-delta scan only converts newly acquired generated records. It refreshes its baseline while disabled and after a successful reforge, and it conservatively protects any record currently equipped.
- The complete OpenMW regression passed all 76 settings plus generated records, promotion, progression, encounters, inventory processing, UI initialization, and save/reload. Log: `tests/v4-profile/dreamforged-097-stdout.log`. Live pickup conversion and filter messaging remain explicit playtest items.

## 0.9.8 renewable ammunition regression

- A separate 0–100 ammunition setting defaults to 15%, raising settings enumeration to 77 controls.
- Supply selection distinguishes bows/arrows and crossbows/bolts, weights chance using Marksman and launcher possession, and selects safe unenchanted ammunition across loaded content by a level-influenced power ordering.
- The complete OpenMW regression passed all 77 settings plus generated records, progression, encounters, inventories, UI initialization, and save/reload. Log: `tests/v4-profile/dreamforged-098-stdout.log`.

## 0.9.9 archetype and spell-tome regression

- Base selection now performs deterministic category-first weighting before choosing a record within the selected category, so installed catalog size cannot erase class preferences.
- Twenty-four four-tier spell definitions create permanent Spell records and learn-on-use Book records. Selection excludes spells already known and tome records already carried.
- Spell-tome base chance is configurable and raises settings enumeration to 78 controls.
- The complete OpenMW regression passed all 78 settings, explicitly created and validated all 24 Spell/Book record pairs, and passed generated loot, progression, encounters, inventories, UI initialization, and save/reload. Log: `tests/v4-profile/dreamforged-099c-stdout.log`. Live inventory-use consumption remains a playtest item.
## 0.10.0 layered loot regression

- Validate all six ordinary rarity tiers: Common has no enchantment, Uncommon one affix, Rare two, and Epic/Legendary/Relic progressively expand effect counts.
- Validate family-first 55/35/10 selection, class-aware melee/ranged/magic weighting, and subtype-first base choice against the loaded catalog.
- Validate 1/2/3/4/6 reward attempts, promoted rarity pressure without a forced tier, Accessory-family spell tomes, and forward-fan ground placement.
- Validate six coin balances, Common/Uncommon filters, protected Mythics, and version-20 migration before release packaging.

## 0.11.0 prototype validation

- Isowind 0.51 full-suite regression: ALL PASS through depth 13. Includes
  quest/portal, zero-gold offers, coin transactions and duplicate purchase
  rejection, genuine World Boss promotion, boss stock refresh, save/load,
  theme changes and recycling. Evidence: tests/delve-full-suite-pass.log.
- Stock OpenMW 0.51: matching regression passed; final always-succeed portal
  flag is covered by the current test run. Evidence: tests/delve-stock-profile/openmw.log.
- All twelve generated floor graphs pass generator connectivity checks.
  Actual engine nav paths across twelve layouts passed across the regression
  and wave runs; startup nav generation can defer early reinforcements.
- Director wave test: ALL PASS. A reinforcement wave was committed from a
  validated offscreen anchor; live population remained within the cap.
- Full-suite herald test: ALL PASS. NPC-only placement, grounded actor,
  migration from the old gate, transport, and journal progression.
- Binary plugin record boundaries and all 212 reference IDs validated.
- git diff --check passed (only configured CRLF conversion notices).
- Visual screenshot capture failed. Initial oversized gate was rejected in
  user feedback, then replaced with NPC transport. Visual polish and combat
  balance are still playtest items, not automated-test claims.
- Final installed-release smoke check: ALL PASS. Actual main OpenMW load order
  resolved Dreamforged-0.11.0, the dungeon plugin and Isowind together; state
  version 35 and the reliable portal record initialized. No developer source
  directory was used as a mod override. Evidence:
  tests/delve-installed-profile/openmw.log.
