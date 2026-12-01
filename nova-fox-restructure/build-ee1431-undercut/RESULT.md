# BUILD — THE UNDERCUT (monster stream, EE 1431 design) — RESULT

**Verdict: BUILD COMPLETE — unit fully green, committed and pushed to exo. Not staged, not stamped, no e2e run (TEST stage's Jenkins job, later tick).**

## Preconditions (verified hub-side, aletheia-core ~/nf-repo, before any edit)
- HEAD before == origin/exo == ls-remote == `d115c749dc85e56f16daef5686350e7c5c9846c1` (EE 1427 stamp, demo82) — exactly the design-time head; branch exo, tracked dirty 0.
- REBASE-NEEDED: 0 in all 5 top-level `*.md` on the hub — no open flag; build proceeded.
- demo85 did not exist in ~/nf-repo/builds/ (highest tree demo82) — verified free, then `cp -a builds/demo82 builds/demo85`. demo82 never edited.

## Implementation (per EE 1430–1431 design, bracehold/flicker precedents)
- **world.js** (+33/−19 lines vs demo82): `undercutRises` (deterministic scroll hash, `hash % 4 === 0`) beside `braceholdRises`; rise-kind selection in `_createScroll` for **delta only**; fight tables — stage ticks [4,14], names Scored → Carved → Hollowed, actions [spit, guard, lunge] (spit first), action base 5; spawnMonster hp 3, role hunter; counts toward REALM_SURFACE_CAP (`_realmSurfaceCount`); pack kind — strike-share lists in `strikeMonster` and `_noteSeen` recipients include undercut in both directions, plus a separate `_noteSeen` call-site line for undercut (the pinned surface/flicker line at the original call site was preserved verbatim so the bracehold source pin still passes); cold-trail search branch includes undercut (surface search path); engage / disengage / re-engage / armLoginGuard lists include undercut (shared haunt/disengage/re-engage discipline); local-rise count and reaping lists include undercut; guard glance on the shared guardTicks rule (no frontal-only exception — that stays bracehold's alone); snare-able at the standard factor (falls into the generic `snaredSteps` path; only the husk is deaf); spit range 11 via the generic range (guardian 12 / husk 9 / else 11); carriable (carryMonster excludes only wisp/guardian); scar-on-death naming extended — a carried undercut's scar line names Delta Wood; log naming ("undercut") in guard/strike/morph/scar lines. Visible phase 0 via the surface default (`phase === 0`) — no kind branch needed, pinned by test.
- **game3.js** (+27/−6): `MONSTER_INTROS.undercut` ("THE UNDERCUT") + `introKindKey` branch; `buildMonsterMesh` undercut branch (long low body sunk to the channel bed, pale scored flank line, pale eyes 0xd8e2c8 @ 1.6, no PointLight); `monsterHurt` branch (low scrape) and `monsterMorph` tone/freq entries following the bracehold pattern; rift-carry view lists (computeCarried + blunder-cross) include undercut.
- **test3.mjs** (+249/−1): `undercutRises` added to the world.js import list; new per-kind section "THE UNDERCUT" patterned on the bracehold/flicker sections — **36 new `undercut:` checks, all passing**, pinning: rise hash deterministic + exactly `hash("…|undercut|…") % 4 === 0` + ~1-in-4 rate; rises only in Delta Wood scrolls and only where the hash says so (none in Nova/Ashfall); realm-cap counting + full-realm rises nothing; hp 3 / hunter / sword ×3 / Lance ×2; tables [4,14] + names + actions + base 5 + stage/interval boundaries; first fight action is spit; morph Hollowed at 14 fight ticks; spit reaches at range 11 and not at 12 (direct `_fightTick` reads); pack-share in both directions (undercut↔surface and undercut↔undercut kin); pack memory in both directions via `_noteSeen`; guard glance on the shared rule including a REAR strike glancing (no frontal-only exception); normal pace (12 cells / 12 ticks on the P-4 stage restaged in Delta) and snare at the standard factor (6 cells / 12 ticks); flute body does not skip it; visible phase 0 only (hidden phases 1 and 2); carriable with nativeRealmId kept; scar on death, carried scar names Delta Wood; intro card source pins.
- Regenerated via demo85's `build3.py --lite`: `index.html`, `lite.html`, `_built_module3.mjs`, `assets/1427/` (manifest/phext differ from demo82's as rebuild products).

## Artifact integrity (EE 969 caution — NOT degraded)
- Build log: "narration: 35 beats embedded, 25 in manifest, 10 banter takes hooked as JOY-###" — narration present as in demo82. ("intro film: NOT EMBEDDED — video dropped per Play 1, EE1232" is the lineage's standing state, not missing assets.)
- demo85 index.html: **6,194,550 bytes** (demo82: 6,191,564 — same range, +2,986 for the new kind), sha256 **a46482dcab148d58296dc2fe2dc787186d8b965e96e2cffaf0d5c9169bb99a46**.
- NF_SHIP_EE: **1427, exactly once, unchanged** (producer tree — no stamp applied).
- `node --check`: OK on world.js, game3.js, test3.mjs, and the built `_built_module3.mjs`.

## Tests
- Unit hub-side in demo85 (`node test3.mjs`): **1446 passed, 0 failed**, exit 0 — fully green, including all 36 new undercut checks and every pre-existing pin (the bracehold `_noteSeen` source pin included).
- E2E: NOT run — by design; the TEST stage runs it via Jenkins only in a later tick.

## Git
- Commit: **d941342774b2769d79ab49fb76e247370370e5e8** — "demo85: THE UNDERCUT (monster stream) — build, unit 1446/0" (750 files, the new demo85 tree; 0 files outside builds/demo85/).
- Push: `d115c74..d941342 exo -> exo`, exit 0, never forced. ls-remote read-back == d941342774b2769d79ab49fb76e247370370e5e8. Tracked dirty after: 0.
- HEAD after: d941342774b2769d79ab49fb76e247370370e5e8.

## Deviations from the design
- None in behavior or numbers. Two implementation notes: (1) pack-memory sharing is wired via an additional `_noteSeen` call-site line for undercut rather than editing the existing surface/flicker line, because test3.mjs pins that line verbatim for the bracehold's solitariness — behavior identical. (2) The undercut was added to the disengage/re-engage/armLoginGuard kind lists (from which flicker is absent), per the design's explicit "shared haunt / disengage / re-engage rules, no special exemption" and its teaching that disengage hysteresis is the player's friend against the pack.
- Rulings untouched: Lance dormant/unruled, token (n)/(o) draft behavior, $6 Gumroad only. No staging, no NF_SHIP_EE stamp, no awsbox contact, no Jenkins trigger, no merge.

## Evidence files (this dir)
verify.out (preconditions), build.out (edits + syntax), test.out (build3 + unit), commit.out (commit/push), diffstat.out (per-file line counts + final hashes); hub-*.sh are the exact scripts run on the hub.
