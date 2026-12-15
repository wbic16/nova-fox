# DIAGNOSIS — EXTRACT-3: tuning constants → one parameter file (EE 4877, claude-ni-knight)

Seat: Opus (claude-opus-5-5). Base: exo 448a64f (NF_SHIP_EE:4517). Branch: ee4877-extract-tuning.

## Constants of record: where each lived
| Of record | Found | Now |
|---|---|---|
| NOCTURNAL_SURGE 1.25 | world.js NOCTURNAL-WORLD (DERIVED) | tuning.json, DERIVED |
| NOCTURNAL_DAY_SLUG 0.5 | world.js NOCTURNAL-WORLD (DERIVED) | tuning.json, DERIVED |
| the day/night EE periods | world.js L6: EE_EPOCH_UNIX 1795327200, EE_SECONDS 420, and the literal `4` in `lightPhaseFor`'s `((e % 4) + 4) % 4`; DARK_BASE_DAY_EE 1 | tuning.json EE_EPOCH_UNIX / EE_SECONDS / L6_PHASE_CYCLE (new name for the bare 4) / DARK_BASE_DAY_EE, all RECORD |
| glow K=4 | game3.js L3-POOL-CORE `POOL_K = 4` ("DERIVED in the build") | tuning.json POOL_K, DERIVED |
| identityRenewalAt 20 s seam | **NOT-LOCATED by that name.** A search (grep `identityRenewalAt\|RenewalAt\|Renewal\|RENEW` over world.js, game3.js and identity.js) finds no such symbol on exo. Identity renewal (row26IdentityRenewal) exists only on my unmerged Row 26 branch, which is not exo. The 20 s seam it would ride is the standing poll: the `setInterval(…, 20000)` at game3.js's wiring foot, mirrored by ROW15/17/19_SEAM_MS, BA2_SEAM_MS ("the 20 s seam the renewal mark rides") and ROW62_FRESH_MS. | tuning.json POLL_SEAM_MS 20000 (KEPT); all six sites read it |

## Other tuning constants moved from the same seams (each named)
- **L6** (world.js): L6_MOON_FACTOR 0.18, L6_NIGHT_FOG_SCALE 0.8, L6_NIGHT_DARKEN 0.3 and L6_DUSK_SKY_MIX 0.5 (KEPT); L6_DUSK_FOG_MIX 0.6 (DERIVED).
- **Nocturnal** (world.js): NOCTURNAL_ACCEL_CEILING 2.0 (KEPT); NOCTURNAL_NIGHT_REGISTER 0.75 and NOCTURNAL_EYE_SHINE_FACTOR 1.5 (DERIVED).
- **L3 pool** (game3.js): DYNAMIC_LIGHT_CAP 9, HYSTERESIS_BLOCKS 1.5, RANGE_BLOCKS 40, MIN_CLUSTER 3, SPLIT_ABOVE 48 and SPLIT_CELL 4 (KEPT).
- **The EE tick** (game3.js): ROW69_TICK_MS and ROW75_TICK_MS were literal 420000, documented as EE_SECONDS × 1000. They now compute exactly that from the file.
- **The ee-pill epoch** (game3.js q4pill): its duplicate `1795327200` / `420` literals now read the file's clock.

## Left in place (named, not moved)
- **identity.js** `IDENTITY_EE_ORIGIN_UNIX = 1795327200` and its `/ 420`: the same clock, duplicated. identity.js is a standalone pure module with no imports, which test3 imports directly. Reading the file there would mean a second load seam, against the brief's one-seam rule. It is left as is and recorded for the seam owner.
- **The L6_PHASES rows** (sun, sky, lamp and glow factors per phase) and the colours (L6_DUSK_FOG / L6_DUSK_TEAL): these are a light-design table and palette, not scalar tuning, so they stay in source.
- **ROW62_FRESH_MS, ROW69_TICK_MS and ROW75_TICK_MS** were each marked DERIVED in source. Their derivation is that they equal the poll seam or one EE, and that is now structural: they read POLL_SEAM_MS (KEPT) and EE_SECONDS (RECORD). Their "DERIVED:" comments stay at the sites, and PIN-EX3-1 names them as the only exceptions.
- **The derivation rule:** every other literal marked DERIVED in the pre-item source is DERIVED in tuning.json. Nothing silently hardened.

## The seam (EXTRACT-1 model)
- world.js `TUNING-LOAD-BEGIN/END` sits at the top of the module, ahead of every consumer. It holds the JSON import, the fail-closed `tuningLoad()`, NF_TUNING and NF_TUNING_STATUS.
- build3.py bakes tuning.json in place of the import line, asserted exactly once.
- In the bundle, game3.js reads NF_TUNING from the world part's scope.

## Interaction with EXTRACT-1 / EXTRACT-2 (not stacked; named instead)
- **EXTRACT-1** (sense-vocab):
  - **No shared code:** no tuning constant sits inside the sense-vocab tables or their seam.
  - **Textual overlaps:**
    - both bake blocks follow the same build3.py line;
    - both test3.mjs globals sit at the same spot;
    - both branches edit the same guard read sites.
  - **Merging needs** composed restores and regenerated build3.py restore pairs (see the MR-ENTRY).
- **EXTRACT-2** (persistence): no shared code; only the test3.mjs tail block overlaps.

## Counts (my claim; the consumer re-runs)
- Pristine exo baseline: 4716 passed, 0 failed.
- This tree: 4724 passed, 0 failed, run twice. The 8 new checks are PIN-EX3-1 to 5, G, B and BG.
- First run before the re-pins: 4702/14, all byte or text guards on the old literals. The named re-pin is honest because PIN-EX3-2 proves every value equal.
- Fail-on-baseline: demo368 FAILS PIN-EX3-1 to 5 by name and HOLDS PIN-EX3-G.

## Baselines and discipline
- Baselines demo306 to demo368 were all present in the clone; the hub was not touched.
- No stamp, no staging, no awsbox. Jenkins and rung 4 were not fired. No browser automation.
- No MCP play server was available, so there was no live play-through. The bundle bake is pinned by PIN-EX3-4, and the Lite package carries NF_TUNING_DATA once.
- No permission prompt appeared. ENGINE-EXTRACTION.md is still not committed to exo; I worked from the brief.
