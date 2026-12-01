# Diagnosis EE 1434 — Jenkins #80 failure `console: slope probe crosses on a standable rise (the carve)` on THE UNDERCUT (demo85, commit d941342)

## Verdict: (a) HARNESS / CHECK-SHAPE ARTIFACT — ESTABLISHED; real undercut interaction EXCLUDED on evidence.

**Recommended next step: item returns to TEST for a re-run** (one Jenkins trigger, per TEST-stage discipline). No game-code BUILD item is warranted. The exclusion here does NOT rest on the EE 1426 byte-identity leg (which does not hold for demo85 — it carries the undercut delta); it rests on the delta audit in §3: every undercut hunk is kind-gated or Delta-gated, the probe runs in Nova where no undercut can exist in this run, and the crossing machinery the probe depends on is byte-unchanged.

Diagnosis only: no Jenkins trigger, no edits to any game tree, no commit/push, no stamp, no staging, no DEV-LOOP-LOG edit. Evidence class: read-back (hub files, saved Jenkins consoles, `diff` demo82 vs demo85 on the hub). Scripts/outputs alongside: `hub-diag.sh`…`hub-diag5.sh`, `run-diag*.sh`, `hub-diag.out`…`hub-diag5.out`.

## 0. Recon facts (hub-side, aletheia-core ~/nf-repo, this tick — hub-diag.out)
- HEAD == origin/exo == ls-remote == `d941342774b2769d79ab49fb76e247370370e5e8` ✓ (parent `d115c74` demo82 stamp NF_SHIP_EE:1427; branch exo)
- Tracked dirty count: **0** (untracked only, pre-existing: builds/demo28, demo74, demo75, demo76, hub-verify-ee1080-readonly.sh)
- REBASE-NEEDED grep count in hub ~/nf-repo top-level *.md: **0** (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md)
- demo85 `index.html` sha256: **a46482dcab148d58296dc2fe2dc787186d8b965e96e2cffaf0d5c9169bb99a46** ✓ (matches expected exactly)
- NF_SHIP_EE in demo85 index.html: **exactly 1 × NF_SHIP_EE:1427** (inherited stamp only)
- #80 console present at hub `/tmp/nf1432-console.txt` (312 lines, 27,058 bytes) ✓ — used directly.

## 1. Q1 — Check shape: EE 1426 analysis re-verified against demo85's own code
The harness is **byte-identical** to demo82: `diff builds/demo82/cdp_test3.mjs builds/demo85/cdp_test3.mjs` = **0 diff lines** (hub-diag2.out). The check shape in demo85:

- Harness (`builds/demo85/cdp_test3.mjs`): L2028 `const slopeOut = await conRun("rift-slope")`; **L2045–2047** the check asserts `/PASS\s+crossed/.test(slopeOut)` and its failure detail is **only the last line** of the probe output (`slopeOut.trim().split("\n").pop()`).
- In-page probe (`builds/demo85/game3.js`, `nfLegSlope` **L11848–11871**): on crossing (L11865–11867 region) it prints `PASS crossed to <realm> in …s up a …-block rise; closest approach …, |dy| there …` and returns `"pass"` — **no gates line on the pass path**. On non-crossing it prints `nfWalkFailLine(w, r.geo.disc)` (L11868) **then** the dim diagnostic `the two gates, measured: …` (L11869) and returns `"fail"`. So the gates line exists only on the failure path, and the harness detail discards the decisive `nfWalkFailLine` line (game3.js **L11782–11786**: fox dead / rift folded (leash) / no-crossing-in-time with commentary).
- Gates are sampled walk minima, not the crossing event: `nfWalkProbe` (game3.js **L11742–11821 region; sampling at L11762–11764**) tracks `minD`/`dyAtMin` per animation frame; it resolves `crossed` only on `state.realm !== startRealm || state.riftLink.crosses > crosses0` (L11765–11766) and terminates on crossed / folded / `state.dead` / 12,000 ms timeout (L11768–11770). `nfLegSlope` calls it with the 12 s window at **L11862**.
- Third conditions in `riftStep` (game3.js **L7284–7322**), none captured by the two printed gates:
  - **Leash fold** L7294–7299: `dist2 > RIFT_RANGE * RIFT_RANGE` (RIFT_RANGE = 30, L6723) folds the rift mid-walk.
  - **Arming gate** L7314–7317: `if (!r.armed) { if (dist2 > 4) r.armed = true; return; }` — while unarmed, riftStep returns before the crossing test runs at all.
  - **Disc trigger, not 1.118** L7320–7322: the live test is `dist2 < r.geo.disc * r.geo.disc && Math.abs(dy) < 2.4` → `beginTransit()`. The gates line's "trigger 1.118" is `sqrt(NF_TRIGGER2)`, NF_TRIGGER2 = 1.25 (L11578–11582, whose own comment describes the pre-carve test).
  - **Transit completion**: `beginTransit()` (L7093–7108) only *starts* the tunnel transit (`computeCarried`, tunnel, `state.transit`); the probe counts the crossing only if the realm change / crosses increment lands inside its 12 s frame-paced window.

Conclusion Q1: the EE 1426 check-shape analysis holds verbatim for demo85 (same harness bytes, same probe/rift code — see §3: none of these functions appear in the demo82→demo85 diff). "Both gates met" in the FAIL detail is the expected failure shape of this check, not a contradiction.

## 2. Q2 — Undercut interaction: the core question

### (a) Which realm does the slope probe run in? — **Nova Prime, not Delta Wood.**
- `nfLegSlope` runs "from where you stand": `nfFindSlope` (game3.js L11836–11847 region) samples `heightAt(state.realm, …)` and the rift opens in `state.realm`.
- The harness normalizes the fox to Nova before the slope leg: `cdp_test3.mjs` **L1995–2002** — if `state.realm !== "nova"`, `crossHomeToNova()` runs and the terrain search is re-run in Nova; only then `teleportTo(terrain.steep.x, terrain.steep.z)` (L2026) and `conRun("rift-slope")` (L2028). (Same normalization pattern for the veer leg L1874 and straight leg L1943.)
- The harness never enters Delta Wood anywhere: every realm wait in `cdp_test3.mjs` targets `nova` or `ashfall` only (grep, hub-diag4.out), and the only `delta` matches are `portalState().delta` (a subspace-delta property, L778) and comment words — no Delta travel, no Delta scroll creation by the fox.

### (b) Can an undercut spawn/rise in the probe's scroll/realm and interfere? — **No; no undercut instance can exist in this run at all.**
- The **only** code path that creates an undercut is `_createScroll`'s rise-kind selection, gated `realmId === "delta" && undercutRises(r.seed, sx, sy)` (world.js **L1208–1209**; `undercutRises` = `hash(seed|undercut|sx,sy) % 4 === 0`, world.js L3111–3115).
- All `spawnMonster` call sites (world.js): L1212 (the `_createScroll` rise above), L1215 (Dungeon guardian set-piece), L1790 (respawn, hard-coded `"surface"`). No other kind source exists.
- The rift-carry paths that *mention* undercut — `computeCarried` (game3.js L7029) and the blunder-cross loop inside `riftStep` (game3.js L7303) — only act on a monster that already exists with `realmId === state.realm`. An undercut could only reach Nova by rising in Delta and crossing — the harness never visits Delta, so the population of undercuts in Nova/Ashfall during #80 is necessarily zero. It cannot block the fox, strike it, distract it, or consume ticks in the probe.
- Console corroboration: `grep -i undercut` over the full #80 console = **0 lines**; the only monster checks are surface-kind (console L96–97, L112–115: "damage source: dwell contact with surface #1").

### (c) Did any shared function the probe depends on change behavior for non-undercut kinds / the fox? — **No.**
- `heightAt` / `deltaRiver` / carve: **unchanged**. The world.js diff has no hunk in the terrain region (L748–960); `deltaRiver` (L835–841, returns 0 unless `realmId === "delta"`) and `heightAt` (L936–938, `baseHeightAt + deltaH`) are verbatim baseline, including the channel carve `Math.round(3 * deltaRiver(...))` in `baseHeightAt`.
- `riftStep`, `beginTransit`, `nfWalkProbe`, `nfLegSlope`, `nfFindSlope`, `nfWalkFailLine`, `monsterWorldPos`: **none appear in the game3.js diff** (complete hunk list in §3).
- Every shared-list hunk is an added disjunct/filter term of the form `|| m.kind === "undercut"` / `&& m.kind !== "undercut"` — for any monster whose kind is not undercut, the boolean value is identical to baseline. The fight tables gain a new key (`undercut`) only; lookups for existing kinds read their own unchanged entries.

### Delta hunk-by-hunk interaction table (demo82 → demo85; hub-diag2.out)
Diff sizes: world.js 52 changed lines, game3.js 33, cdp_test3.mjs **0**, test3.mjs +250/−1 (unit only, not the e2e harness).

| File / hunk (demo85 lines) | What changed | Connects to slope-probe / carve legs? |
|---|---|---|
| world.js L444, L453, L462, L466 — FIGHT_STAGE_TICKS / FIGHT_STAGE_NAMES / FIGHT_ACTIONS / FIGHT_ACTION_BASE_TICKS | New `undercut` table keys only ([4,14], Scored/Carved/Hollowed, [spit,guard,lunge], base 5) | **No.** Per-kind lookups; other kinds' entries untouched. `_fightTick` reads these by the acting monster's own kind. |
| world.js L1208–1209 — `_createScroll` rise-kind | Adds `realmId === "delta" && undercutRises(...)` → `"undercut"` branch | **No.** Delta-gated; probe runs in Nova (§2a). Nova scrolls still rise surface/flicker exactly as baseline. |
| world.js L1598, L1611, L1636 — monster tick: re-engage hold, engage/familiar, disengage lists | Adds `undercut` to kind lists | **No.** Each term is gated on the monster's own kind; non-undercut monsters evaluate identically. No undercut exists in the probe realm regardless. |
| world.js L1723–1724 — contact `_noteSeen` call + cold-trail search branch | Undercut shares pack memory; cold-trail branch admits undercut | **No.** Fires only for an undercut monster (contact line) or an undercut hunter on a cold trail — none present; surface/flicker behavior unchanged. |
| world.js L1777 — local-rise count filter | Undercut counted as a local fighting kind | **No.** Filter widened by one kind that is absent from the run; counts for existing kinds unchanged. |
| world.js L1808 — reap/home list | Undercut added | **No.** Own-kind gated; absent kind. |
| world.js L1937 — `_realmSurfaceCount` | Undercut counts toward REALM_SURFACE_CAP | **No.** Only changes counts in realms containing undercuts (Delta); Nova/Ashfall counts identical. |
| world.js L1952 — `_noteSeen` recipients | Recipients may include undercut kin | **No.** Adds recipients of a kind absent from the run; surface/flicker recipients unchanged. |
| world.js L1994 — `armLoginGuard` disengage list | Undercut added | **No.** Own-kind gated; absent kind. |
| world.js L2080, L2089 — `spawnMonster` hp / role | `undercut → hp 3`, `undercut → "hunter"` branches | **No.** Reached only when kind is undercut; surface hp 3 / flicker hp 2 / etc. branches verbatim. |
| world.js L2157, L2194, L2206–2207, L2231 — `strikeMonster` guard/strike/scar log lines + `_fightTick` morph log line | Log-string ternaries gain an `"undercut"` label | **No.** Text only; for every pre-existing kind the ternary result is identical (undercut branch sits before the final fallback and matches only undercut). No damage, arc, guard, or tick logic touched. |
| world.js L2183–2184 — `strikeMonster` pack-share | Striker/recipient kind lists admit undercut | **No.** Requires an undercut striker or recipient; absent from the run. Surface↔flicker sharing unchanged. |
| world.js L3111–3115 — `undercutRises` (new function) | Deterministic scroll hash, 1-in-4 | **No.** Called only from the Delta-gated branch above. |
| game3.js L335–338 — `monsterHurt` audio | Undercut hurt sound branch | **No.** Audio only, kind-gated. |
| game3.js L354–355 — `monsterMorph` audio | Undercut tone/freq values in ternaries | **No.** Audio only; other kinds' values verbatim. |
| game3.js L4570–4571 — `buildMonsterMesh` eye material | Undercut eye color/intensity in ternaries | **No.** Rendering only; other kinds verbatim. |
| game3.js L4641–4653 — `buildMonsterMesh` undercut body block | `if (kind === "undercut")` mesh shaping | **No.** Kind-gated mesh code; the fox, terrain, and other meshes untouched. |
| game3.js L4677, L4705 — MONSTER_INTROS entry + `introKindKey` | Undercut intro card | **No.** Presentation only; other kinds return the same keys as baseline. |
| game3.js L7029 — `computeCarried` filter | Undercut monsters may be carried through a transit | **No (in this run).** Acts only on an existing undercut in the current realm; none can exist (§2b). Fox transit logic unchanged. |
| game3.js L7303 — `riftStep` blunder-cross filter | Undercut monsters may blunder-cross | **No (in this run).** Same reasoning: the loop body is unchanged and only runs for monsters present in `state.realm`; no undercut is present. The fox's own crossing test below it (arming L7314–7317, disc+height L7320–7322) is untouched. |

No hunk touches: movement/collision of the fox, `heightAt`/`deltaRiver`, `riftStep`'s fox path, `beginTransit`, or any probe function.

## 3. Q3 — Same-run counter-evidence in #80 (hub /tmp/nf1432-console.txt)
All other carve/slope/portal crossing checks **passed** in #80:
- L101–103: portal regression veer leg — rift opens / ~20° veer through the disc crosses / door takes the fox home — ok
- **L104: portal regression: the slope leg's ground really rises 3 to the ring — ok**
- **L105: portal regression: the slope rift opens on the ring's own ground — ok**
- **L106: portal regression: an uphill walk-through crosses (defect 2) — ok** ← the same uphill `riftStep`/`beginTransit` machinery, crossing successfully in this very run
- L107: portal regression: the slope door takes the fox home again — ok
- L222: `console: veer probe crosses to Ashfall Haven (the carve)` — ok
- L234: `console: straight probe crosses dead-center on flat ground` — ok
- L235: `console: slope probe runs on a real rise` — ok
- L236: `console: slope probe's ring stands on the ring's own ground (anchoring regression)` — ok
- **L237: the sole FAIL** (the check under diagnosis)
- L238: `console: slope probe tells no pre-carve story (height gate met, no anchoring story)` — ok
- L298: `no page console errors` — ok; L301: `E2E-SUMMARY: 264 passed, 1 failed`

## 4. Q4 — Failure-shape comparison #80 vs #78: **identical**
- #80 console L237: `FAIL console: slope probe crosses on a standable rise (the carve)   the two gates, measured: distance 0.010 vs trigger 1.118 — met · height |dy| 0.01 vs 2.4 — met.`
- #78 console L237 (`/tmp/e2e78-console.txt`): the same line, character-for-character in its measured values — **distance 0.010, |dy| 0.01**, same console line number, same 264/1 summary shape. The fox was measured at the ring's center at ring height in both failing runs.

## 5. Q5 — Prior pass history of this exact check on this lineage
- #75 (demo81): console L227 `ok` — 265/0 (`/tmp/e2e75-console.txt`)
- #76 (demo82): console L237 `ok` — 265/0 (`/tmp/nf1419-console.txt`)
- #77: console L241 `ok` — 264/1, the 1 being the unrelated monster-contact flake (`/tmp/e2e77-console.txt`)
- #78: console L237 **FAIL** — 264/1 (diagnosed EE 1426, harness/check-shape artifact)
- #79 (baseline, demo85 tree of the EE 1427 consumer build): console L237 `ok` — **265/0** (`/tmp/e2e79-console.txt`)
- #80 (demo85 + undercut): console L237 **FAIL** — 264/1
- Harness diff demo82 vs demo85: **none** — `cdp_test3.mjs` diff = 0 lines (§1). The in-page probe code (`nfLegSlope`/`nfWalkProbe`/`riftStep` in game3.js) likewise does not appear in the demo82→demo85 diff.

## 6. Q6 — Evidence limits (stated plainly)
- **Which termination branch fired in #80 cannot be established.** The harness detail keeps only the last line of `slopeOut`, discarding the `nfWalkFailLine` line (game3.js L11782–11786) that names the branch (fox dead / rift folded (leash) / no crossing in 12 s — including transit-fired-but-not-completed-in-window and arming never satisfied). No other #80 artifact records it. This is the same limit recorded at EE 1426; it does not block the verdict, because every candidate branch is a probe/walk-event outcome, and §2 excludes the only new variable in this run (the undercut delta) from every leg of the walk.
- Passing runs log no probe values, so per-check margins/timing in #75/#76/#77/#79 are not recoverable; the verdict does not depend on margin inference.
- The exclusion of an undercut presence in #80 is a code-path proof (sole Delta-gated creation path + harness never enters Delta + zero undercut mentions in the console), not a runtime monster census — the console does not print one. A runtime census would require re-running the e2e, which this diagnosis tick is forbidden to do.

## 7. Diagnosis summary
- **(b) Real undercut interaction — excluded.** The undercut can only be created in Delta Wood scrolls (world.js L1208–1209); the slope probe runs in Nova (harness normalization, cdp_test3.mjs L1995–2002) in a run that never enters Delta; every delta hunk is kind-gated or Delta-gated with baseline behavior preserved for all pre-existing kinds and for the fox; and the terrain/carve/crossing functions are byte-unchanged.
- **(a) Harness / check-shape artifact — established.** (i) The check asserts an event (`PASS crossed`) while its failure detail surfaces a failure-path-only diagnostic of sampled walk minima, discarding the branch-naming line (§1); (ii) the real crossing condition carries event-level terms the two gates do not capture — arming, disc trigger, transit completion inside a fixed 12 s frame-paced window, leash fold (§1); (iii) the failure shape is byte-identical in its measured values to #78's diagnosed artifact (distance 0.010, |dy| 0.01, §4), on a pass/pass/pass/fail/pass/fail history of the identical check and identical harness (§5); (iv) in #80 itself the same machinery crossed on the veer, straight, and portal-regression slope legs (§3).
- **Next tick: TEST re-run of THE UNDERCUT** (item returns to TEST). If that re-run fails on the same name again, that is the item's second TEST failure and the report-to-Will condition fires per the TEST tick's record; the harness-hardening shape named at EE 1426 §7 (make the check detail carry the full `slopeOut` / its `nfWalkFailLine` line) remains the standing remedy candidate for the coordinator's disposition.
