# Door Diagnosis EE 1641 — standing-door return leg (Jenkins #128/#129) — DIAGNOSIS ONLY

**Verdict: ROOT CAUSE FOUND, high confidence. The failure is a harness/game
contract break introduced by F-GAME-52, not a crossing-machinery regression
and not SwiftShader pacing.** F-GAME-52 Slice 1 changed via-link arrival so
the fox **arrives already facing the return ring** (`doCross`,
game3.js:8726). The e2e standing-door return leg — written before that
change, when the ring stood at the fox's back — still executes
`state.yaw += Math.PI` ("the door is at your back — turn for it",
cdp_test3.mjs:851). The π turn now points the fox **directly away** from
the ring; he walks away for the full 60 s hold, crosses the 30-block
RIFT_RANGE leash (the door folds), and can never return. Both failure
names are this one defect: the return crossing never happens
(`crosses` stays 1, and after the fold `linkId` no longer matches).

**Fix shape: HARNESS-ONLY** — replace the relative π turn in
cdp_test3.mjs:851 with the absolute face-the-ring aim the same file's
portal-regression section already uses (`faceTheRing`, cdp_test3.mjs:877),
or simply delete the turn and assert the F52 arrival facing. **Do NOT
revert the game-side yaw turn**: it is F-GAME-52's designed, unit-pinned
behavior ("Arrival faces the way home", test3.mjs:13898). No game code
change is indicated. Diagnosis-only tick: no code changed, no commits,
no pushes, no Jenkins triggered, no staging/stamping.

---

## 1. Recon facts (hub-side, aletheia-core, this tick — diag.out, verify.out, lines.out)

- EE at recon: 1641 (hub clock 2026-11-29T23:24:22-06:00).
- Fresh exo: `ls-remote origin exo` = **c443d5c6ed614e9a3d58d726ed7b4a103bd88669** (unchanged).
- Consumer worktree ~/nf-consumer-ee1638 @ **b32bf55519a54cf2659deba2ceb0e02f745e6f13**, status clean (0 lines) — carries demo145.
- Producer worktree ~/nf-producer-ee1640-f98fresh @ **1b6b167f938a6abf44723456de87b257dc2bcaf7** (branch ee1641-fgame98-rebase-fresh) — carries demo146.
- ~/nf-repo main checkout: HEAD b3de164 (ee1613-recoil-aggression), `git status --porcelain` = 5 lines this tick (observed, not touched or investigated by this tick; prior ticks recorded tracked-dirty 0 — the 5 lines were not classified here).
- Tree identity (sha256, hub-read):
  - demo145 index.html **97bbce6abf28eab82eb8fc96a1e07a3efa601b0dbe664593a8a6c102dac4c937**; demo146 index.html **671ebc1800b30882a150d9fb3be24fdf726cbac70159889057369c7cf3559821**; both NF_SHIP_EE:1630 ×1.
  - **cdp_test3.mjs sha256 ea1fa551581bb6a1b6ad9aba45c29c3c927e87a4f549bc3ac37bf556dbfcbb47 in demo145 AND demo146 AND demo126** (the EE 1603 / #127-lineage tree in ~/nf-repo/builds/demo126) — the harness is byte-identical across the passing baseline and both failing builds. demo145↔demo146 cdp diff rc=0.
  - world.js identical demo145/demo146 (4e23d698…); game3.js differs demo145→demo146 **only** by the F-GAME-98 delta (board pointer hand-back, #authprompt centering/guards, isTypingTarget) — nothing in the rift/transit/door path. A demo146 consumer rerun reproduces #129, as the EE 1640 tick predicted.
  - demo126 game3.js (00252e1c…) contains **0** occurrences of `yawFacing`; demo145 game3.js (da9144b5…) contains the F52 arrival turn. The game changed; the harness did not.

## 2. Failing-sequence extraction (console128-full.out, console129-full.out — identical)

Both consoles are line-for-line identical in this section (after timestamp stripping). Preceding steps all **ok**, in order (cleaned line numbers, #129):

```
87  ok  keys still cross home after the gesture (through the rift)
88  ok  the bridge rift opens as a standing link
89  ok  the standing door reports its subspace span: entry to corridor, 18
90  ok  the bridge ring is sized and faceted by its jump (~1.557, 36 facets)
91  ok  ring geometry tracks the difference: near pair smaller, far pair larger
92  ok  the door outlives the old 25-second fold — it stands in range
93  ok  crossing through the standing door reaches Ashfall
94  ok  the door still stands on the far side — the same link
95  ok  the near monster crossed and now lives in Ashfall, Nova-born
96  ok  the far monster stayed home
97  .. timeout waiting for: walk through rift to nova
98  .. timeout waiting for: link return
99  FAIL  the same door takes you home — no tune replayed ashfall
100 FAIL  one link, two crossings
101 ok  out of range, the rift folds
102-108 ok  portal regression: veer + slope legs, INCLUDING both return legs
        ("the veer door takes the fox home again", "the slope door takes the fox home again")
```
Totals: #128 and #129 both **263 passed / 2 failed**, duration 441,800 ms (#128) / 336,695 ms (#129).

Baseline comparison: **#127** (consumer-ee1628-window/console127-full.out, TREE=builds/demo141, pre-F52) — the same section reads `ok the same door takes you home` / `ok one link, two crossings`, 265/0 SUCCESS. F-GAME-52 first landed in the #128 window (demo143) — the failures appear in exactly the first build carrying F52 and every F52-carrying build since.

**State values available in the consoles: almost none — itself a finding.**
`walkThroughRift` (cdp_test3.mjs:150) logs nothing on timeout except the
`waitFor` label line; it has none of the snapshot logging `crossHomeToNova`
has (cdp_test3.mjs:158-168, 176-262). The only state value recorded at the
failure is the check's `extra` argument appended to the FAIL name:
**realm = "ashfall"** — the fox was still in Ashfall after both waits.
Established by the preceding ok checks: same `linkId` on both sides,
far-side `end === "b"`, outbound crossing counted, near monster carried.
No pos/yaw/rift/transit values exist in either console for this leg; the
hypothesis ranking below therefore rests on code reading + the
differential pattern inside the same runs, not on console state dumps.

**Exact harness sequence** (demo145 cdp_test3.mjs, "THE DOOR STANDS"
section starting :793; invuln set :800, `invulnUntil = now + 120000`):

1. Keys 1-4-9 → standing link opens; `linkId` captured (:806-810).
2. Span/ring checks (:811-833); near+far monsters spawned by the ring.
3. `sleep(26000)` — old-fold outlive check (:846-849).
4. `walkThroughRift("ashfall")` (:837) — holds W, polls realm up to **60,000 ms** (`walkThroughRift`, :150-160; `waitFor`, :280-289, 250 ms poll). **Crosses.**
5. Far-side checks: same link, `end==="b"`, monsters (:843-850; near crossed, far stayed).
6. **:851 `await evalJs("NOVA_FOX3.state.yaw += Math.PI"); // the door is at your back — turn for it`**
7. `walkThroughRift("nova")` (:852) — W held up to 60 s → **timeout "walk through rift to nova"**.
8. Check (:853-855): `waitFor(realm==='nova', 15000, "link return")` → **timeout**; extra = realm = "ashfall" → FAIL name suffix.
9. Check (:856-858): `portalState().linkId === linkId && portalState().crosses === 2` → FAIL (crosses never incremented a second time; if the fox walked >30 blocks the link has also folded, so linkId is null — either way false).
10. Next check (:859-861) teleports to (120,120) and passes "out of range, the rift folds" — trivially true if the return walk already folded it.

## 3. Code locations examined (hub-side, demo145 unless noted)

Harness (cdp_test3.mjs, 2640 lines, sha ea1fa551…):
- :150-160 `walkThroughRift(targetRealm)` — keyDown W → `waitFor(realm, 60000)` → keyUp. No diagnostics, no re-aim, no retry.
- :176-262 `crossHomeToNova()` — the robust sibling: teleportTo(8,8), fresh 1-4-9 tune (ring planted ahead by construction), 3 attempts × ~30 s, snap logging, folded/dead early exits. Its legs **pass** in #128/#129.
- :280-289 `waitFor(expr, timeoutMs, label)` — 250 ms poll; logs only the label on timeout.
- :793-865 standing-door section (sequence above); :851 the π turn.
- :877-885 `faceTheRing()` (portal-regression section) — **absolute** aim: `state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z))`. Used at :903 and :938 before the veer/slope return walks. Both returns **pass** in #128/#129.

Game (game3.js, 14318 lines, sha da9144b5…; world.js 5594 lines):
- :7804-7840 rift header rulings — one door, two ends; far ring stands at the landing's **back**; leash is RANGE, no clock.
- `RIFT_RANGE = 30` (game3.js, rift header block) — `riftStep` (:8451) calls `closeRift()` when dist² > 30² from the end the fox is at.
- `riftEnd` (game3.js ~:8045) — ring offset 3.4 blocks; `behind:true` end placed −3.4 along heading.
- `showRiftEnd` / `openRift` (:8052 / :8100s) — far end `b = riftEnd(target.realmId, dest…, state.yaw, undefined, true)`.
- `crossThroughRift` (:8204) — `link.crosses++`, then `doCross(..., {viaLink:true, land: other})`, then `showRiftEnd` for the return end.
- `beginTransit` (:8260) / `transitStep` (:8383) — TUNNEL_LEN = 15 (world.js:3619); crossing fires at `along >= TUNNEL_LEN - 3` (=12); walking back out (`along < -2`) or straying (`|lat| > 3`) aborts and disarms the ring.
- `riftStep` (:8451) — ring arms only once fox is >2 blocks from it (dist² > 4); trigger is dist² < disc² (~1.467²) and |dy| < 2.4 → `beginTransit()`.
- **`doCross` (:8669), via-link branch (:8710-8727) — THE F52 CHANGE:**
  ```js
  // Arrival faces the way home (F-GAME-52 slice 1, EE 1617):
  // the return ring stands at the far end of the link just
  // walked, 3.4 blocks behind the landing … Turn to face it —
  // the landing position above is untouched. The rescue's
  // crossing stays as it was (silent, F-GAME-56): no turn.
  if (!opts.silent) {
    state.yaw = yawFacing(land.landX, land.landZ, land.x, land.z);
  }
  ```
  `yawFacing` = world.js:140. The standing-door link is not silent, so every standing-door arrival now ends **facing the return ring**.
- test3.mjs:13898 + neighbours — F52 unit pins: "yawFacing faces the return ring within a small tolerance, for departure headings all around the compass" (dot > 0.999); source pins that the turn writes yaw only, from the ring's own position, and that the silent/rescue path is exempt. The game behavior is intentional and pinned — 2296/0 unit on demo145 includes these pins.

Mechanics of the failure, step by step: outbound arrival in Ashfall →
`doCross` sets yaw facing ring b (3.4 blocks away, at the landing's back
relative to the *departure* heading) → harness adds π → yaw now points
exactly opposite the ring → W walks the fox away from the ring →
distance grows past 30 → `riftStep` folds the link (`closeRift`) → no
ring exists to cross → 60 s `walkThroughRift` timeout, 15 s `link return`
timeout, `crosses` stays 1. Deterministic, direction-specific, and
independent of pace — matching two byte-identical builds failing
identically.

## 4. Ranked hypotheses

### H1 — Harness π-turn invalidated by F52's arrival-facing turn — **ROOT CAUSE (strong, convergent)**
Evidence for:
- Temporal coincidence is exact: #127 (demo141, pre-F52) passes this leg; #128 (demo143, first F52 land) and #129 (demo145, F52) fail it; nothing else in the leg changed — the harness file is **byte-identical** (sha ea1fa551…) across demo126/#127-lineage, demo145, demo146.
- The code arithmetic is exact: arrival yaw faces the ring (game3.js:8726, unit-pinned to ~2.6° at test3.mjs:13898); +π faces away. No other reading of the two lines is possible.
- Differential pattern inside the same failing runs: every other return/home leg passes, and each is immune for a structural reason — fresh-tune legs (crossHomeToNova, same-tune home, keys-cross-home) plant a new ring ahead of the fox; the veer/slope returns use `faceTheRing`'s absolute aim. The standing-door return is the **only** leg that (a) reuses the arrival link and (b) aims by a relative π assumption about arrival yaw. It is the only failure.
- Explains both names with one cause, the "out of range, the rift folds" pass immediately after (already folded), and why the failure is charged correctly to the build/harness surface rather than to F52's feature intent (F52's arrival behavior works as designed in every leg that doesn't fight it).
Evidence against: none found. (The one gap: no console state dump proves the fox's yaw/pos at timeout — see §2; the focused probe in §5 closes exactly this gap before any fix is trusted.)

### H2 — Harness pacing / timeout under hub SwiftShader — **REFUTED as primary; possible minor contributor only**
For: the harness's own history (A2-HARNESS comments at cdp :143-149) documents pace-dependent fixed holds under SwiftShader, and earlier ticks (EE 976, demo21) saw crossing-walk reliability issues under hub pace.
Against: this leg's walk is not a fixed hold — `walkThroughRift` polls for up to 60 s, the same helper and budget that crosses outbound in the same section, same run, over the same 3.4-block approach + 15-block bore. The veer/slope returns cross under identical pace minutes later. A pace failure would be intermittent and distance-shaped; this is deterministic, identical across two windows, two repo lineages, and durations differing by ~105 s (441.8 s vs 336.7 s). Pace cannot turn a fox around.

### H3 — Game-side regression in the crossing machinery (transit/riftStep/doCross landing) — **REFUTED, except as H1's contract change**
Against: the machinery demonstrably works in the same runs — outbound standing-door crossing, both portal-regression round trips, all fresh-tune crossings. Unit 2296/0 includes the F52 portal pins. The only game-side change in the return path is the arrival yaw, which is a *designed* F52 behavior with its own pins and player-facing rationale (the arrival toast even names it: "The ring home stands before you", arrivalLineFor via-link line, test3.mjs pins). The defect lives in the harness's stale assumption, not in the game change. **Consequence: do not "fix" this by reverting game3.js:8726** — that would break F52's pinned slice and its arrival line.

### H4 — Test-state inheritance / keys-cross-home cascade (fox left in Ashfall contaminating the section) — **REFUTED for #128/#129**
The EE 976/demo21 pattern (keys-cross-home walk leaves the fox in Ashfall; the standing-door section inherits the wrong realm) does **not** apply here: console line 87 is `ok keys still cross home after the gesture`, and lines 88-93 prove the section started in Nova (link opens, span check, outbound crossing to Ashfall all pass). The contamination direction is reversed in these runs: the section *starts* clean and its own return leg strands the fox in Ashfall — and the very next sections recover on their own (portal regression teleports and re-tunes; line 101+ all ok), so the stranding does not cascade further.

### H5 — Secondary watch item (not a cause of these failures): invuln window
The section sets `invulnUntil = now + 120000` at :800, then spends 26 s in the fold-outlive sleep plus two transit walks. Under slow pace the 120 s can expire before the return walk finishes, exposing the fox to the carried near monster now living in Ashfall. No console evidence implicates damage/death in #128/#129 (and H1 fully explains the timeouts), but a future probe should record `dead`/`hp` in its snaps so this stays excluded by evidence, not by assumption.

## 5. Recommended fix shape (next producer tick) + verification

**Harness-only, one leg, no game code, no assertion weakened:**
- File: `cdp_test3.mjs`, standing-door section, **line 851** (in the next tree — demo147 or whichever tree the producer rebases onto; the file is identical in demo145/demo146).
- Replace
  ```js
  await evalJs("NOVA_FOX3.state.yaw += Math.PI"); // the door is at your back — turn for it
  ```
  with the portal-regression section's own absolute aim, hoisted or duplicated from :877:
  ```js
  // F52 arrival already faces the ring; aim at it absolutely, as the
  // portal-regression legs do — never by a relative turn.
  await evalJs(`(() => { const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos;
    if (r) NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z)); return true; })()`);
  ```
  (Deleting the turn outright would also work while F52's arrival turn stands — the fox already faces the ring — but the absolute aim is robust to any future arrival-yaw change and matches the file's proven pattern at :903/:938. Prefer the aim.)
- Optional, same tick, cheap: add a `crossHomeSnap`-style state log (realm/pos/yaw/rift/transit/linkId/crosses) immediately before and ~5 s into this return walk, so any future failure in this leg carries state. This closes the §2 evidence gap permanently.
- The two check lines (:853-858) stay byte-identical — same conditions, same names; the Consumer Gate Standard comparison vs the #127 baseline remains apples-to-apples.

**Verification that would prove it (focused probe, NOT a full Jenkins run):**
A standalone CDP probe against the fixed tree's built page, reusing the harness's own boot/stub setup, executing **only** the standing-door section:
1. Boot, dismiss splash, keys 1-4-9 in Nova; capture `linkId`; assert span 18.
2. `walkThroughRift("ashfall")`; assert realm ashfall, `portalState().end === "b"`, same linkId.
3. **Snap before the return aim**: record `{realm, pos, yaw, rift:{x,z,end}, linkId, crosses}` and the fox's forward dot ring direction — expect dot > 0.999 **already** (proves the F52 arrival facing on the live build, the premise of H1). Also record the same snap **after the old π line** in a control run of the probe (pre-fix harness copy): expect dot < -0.999 and, after 10 s of W, distance-to-ring strictly increasing — a direct, falsifiable reproduction of the defect without Jenkins.
4. With the fix: face-the-ring aim, `walkThroughRift("nova")`; assert realm nova, `crosses === 2`, same linkId, and log the return walk duration (expect seconds, not the 60 s timeout).
5. Run the probe twice (SwiftShader pace varies); both runs green + the control run's negative dot product = fix proven at probe level. The full Jenkins gate remains the consumer window's job after the fix lands — this probe is the producer's evidence, not a ship gate.

## 6. Blockers / notes

- None for the diagnosis. No Jenkins trigger, staging, stamping, commit, or push was performed; DEV-LOOP-LOG.md was not edited (coordinator records the tick).
- Evidence gap honestly stated: neither Jenkins console records pos/yaw at the failure (the leg has no snap logging) — H1 rests on exact code arithmetic + byte-identical-harness differential + in-run leg comparisons, and §5's probe is designed to convert it to direct state evidence before the fix ships.
- Queue implication: F-GAME-98 (demo146, ee1641-fgame98-rebase-fresh @ 1b6b167) is merge-ready and its content does not touch this leg; the harness fix above is a separate small producer item (cdp_test3.mjs only) that should land in the same consumer window's tree before the e2e gate is re-run — a consumer rerun on unchanged harness is expected to reproduce #129 exactly.

## Evidence files (this directory)
RESULT.md (this file), diag.out (hub recon + hashes + function index), code.out (cdp walkThroughRift/crossHome/waitFor + standing-door section verbatim), game.out (rift/transit grep index), game2.out (game3.js rift header, openRift, crossThroughRift, beginTransit/transitStep/riftStep verbatim), game3.out (TUNNEL_LEN/tunnelEnd/doCross incl. the F52 arrival turn verbatim), verify.out (yawFacing pins in test3.mjs, demo126 comparison, faceTheRing legs verbatim), lines.out (exact line numbers), hub-*.sh + runner.sh (the hub scripts as run). Prior-window evidence relied on: ../consumer-ee1638-window/RESULT.md (§8), ../consumer-ee1638-window/console129-full.out, ../consumer-ee1633-window/console128-full.out, ../consumer-ee1628-window/console127-full.out, ../producer-ee1640-fgame98-rebase-fresh/RESULT.md.
