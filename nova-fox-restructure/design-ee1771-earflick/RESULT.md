# DESIGN EE 1771 — Prince dormant ear-flick trigger: read-only diagnostic

Item: wire the Prince's dormant `m._lastSoundAt` ear-flick trigger (engine stream).
Mode: read-only. No game code edited, nothing committed/pushed/staged.

## Tree / commit inspected (exact)

- Canonical stamp commit: `07369836a7a2ccac2c01de9a1aa102662d1c3018` ("demo174: stamp NF_SHIP_EE:1768", parent feature `2cc74b2`).
- Materialised tree inspected: hub worktree `~/nf-ship-ee1768` on aletheia-core, `git rev-parse HEAD` = that commit; files read at `~/nf-ship-ee1768/builds/demo174/game3.js`, `world.js`, `test3.mjs`.
- Cross-checked with `git grep` / `git show` at the commit in `~/nf-repo`.
- Evidence files in this directory: `hub-investigate*.sh` (scripts as run, scp'd to hub `/tmp/hub*.sh`), `out-01-state.txt`, `out-02-syncprince.txt`, `out-03-sync-full.txt`, `out-04-sfx.txt`, `out-05-callsites.txt`, `out-06-precedents.txt`.
- All line numbers below are `builds/demo174/game3.js` unless prefixed `world.js:` / `test3.mjs:`.

## 8. Current hub state

Command: `hub-investigate.sh` (`git ls-remote origin exo`, `git rev-parse origin/exo`, grep of top-level `*.md`, ls-tree/ls for demo175, `git show <stamp>:builds/demo174/game3.js | grep NF_SHIP_EE`) — `out-01-state.txt`, `out-06-precedents.txt`.

- `origin/exo` (ls-remote) = `07369836a7a2ccac2c01de9a1aa102662d1c3018`; local `origin/exo` in `~/nf-repo` = same. **Unmoved since EE 1768.**
- Note: `~/nf-repo`'s own checked-out HEAD is a different branch (`b3de164…`, branch `ee1613-recoil-aggression`, untracked `builds/demo28,74,75,76`) — the stamp lives in the `nf-ship-ee1768` worktree, not in nf-repo's working tree (nf-repo has no `builds/demo174` directory on disk).
- REBASE-NEEDED: **0** — `grep -c REBASE-NEEDED *.md` in `~/nf-repo` is 0 for every top-level `*.md` ("all zero" / "count0-all").
- demo175: **free everywhere checked** — absent from the stamp tree (`git ls-tree … builds/`), absent on disk in `~/nf-ship-ee1768/builds`, `~/nf-repo/builds`, and every `~/nf-*/builds/demo175` glob (no matches).
- NF_SHIP_EE in demo174: `game3.js:23: const NF_SHIP_EE = "NF_SHIP_EE:1768";` (`game3.js:24` derives `SHIP_EE`).

## 1. syncPrince — full ear-flick logic

`game3.js:6473: function syncPrince(m, mesh, now, dt)`; dispatched only for mesa at `game3.js:6685: if (m.kind === "mesa") syncPrince(m, mesh, now, dt);` from `syncMonsterMeshes`, whose clock is `game3.js:6509: const now = performance.now();`.

Ear-flick block, `game3.js:6484-6489` (verbatim, `out-03-sync-full.txt`):

```js
// Sound ledger: any strike/spit sound from this thing is a
// causing sound; the ears flick 0.5 s after it, never at it.
const snd = m._lastSoundAt || 0;                                              // 6486
if (snd && snd !== u.princeSoundSeen) { u.princeSoundSeen = snd; u.princeEarFlickAt = princeEarFlickAt(snd); } // 6487
const flick = princeEarFlickDue(u.princeSoundSeen === undefined ? null : u.princeSoundSeen, now) && now - (u.princeEarFlickAt || 0) < 220; // 6488
if (u.princeEars) { const f = flick ? 0.55 : 0; u.princeEars.left.rotation.x = f; u.princeEars.right.rotation.x = f; } // 6489
```

- Reads: only `m._lastSoundAt` (6486). Writes on the mesh: `u.princeSoundSeen`, `u.princeEarFlickAt` (mesh `userData`, 6487), and the ear rotations `u.princeEars.left/right.rotation.x = 0.55` while flicking, else `0` (6489). (Elsewhere in syncPrince: head yaw 6479-6480, shadow yaw 6483, breath 6491-6495.)
- Delay comparison: helpers in `world.js:4835-4840` — `PRINCE_EAR_FLICK_DELAY_MS = 500`; `princeEarFlickAt(soundAtMs) = soundAtMs + 500`; `princeEarFlickDue(soundAtMs, nowMs)` is `false` for null/undefined sound, else `nowMs >= soundAtMs + 500`. So the comparison is against the **`now` argument, which is `performance.now()` milliseconds** (6509) — not `Date.now()`, not a tick counter, not the audio clock.
- Once/per-sound guard: **yes, two layers.** (a) `u.princeSoundSeen` (6487): a given `_lastSoundAt` value is registered once; a new flick is only scheduled when the timestamp *changes*. (b) A 220 ms window (6488): `flick` is true only while `now - princeEarFlickAt < 220`, i.e. from +500 ms to +720 ms after the sound; after that the ears return to 0 and do **not** re-fire every frame for the same sound. A repeated sound must write a *new, different* timestamp value to re-trigger (two sounds within the same `performance.now()` millisecond would collapse to one — negligible).

## 2. Every occurrence of `_lastSoundAt` — zero writes confirmed

Command: `git grep -n _lastSoundAt 0736983… --` in `~/nf-repo`, plus `grep -rn` in the worktree (`out-02-syncprince.txt`). Whole stamp tree, exactly three source occurrences, all the **same read**:

- `builds/demo174/game3.js:6486` — `const snd = m._lastSoundAt || 0;`
- `builds/demo174/_built_module3.mjs:72312` — built copy of the same line.
- `builds/demo174/index.html:73775` — built copy of the same line.
- (Worktree only, additionally `builds/demo174/assets/1768/nova-fox.phext:73959` — archived copy of the same line.)

No assignment (`_lastSoundAt =`), no increment, no `Object.assign`/spawn initialisation anywhere. **Zero writes — the gap as reported at EE 1768 stands.**

## 3. The sfx object and the Prince/mesa-relevant sounds

`sfx` is defined `game3.js:205` (`const sfx = {`). Its primitive voices gate internally and return nothing: `tone` at 251-262 (`if (!this.ctx || this.muted) return;` at 252), `noise` at 288 ff. (same gate, in `out-06-precedents.txt` at its 263-264). Relevant methods:

| Method | Def line | What it is |
|---|---|---|
| `monsterHurt(kind)` | 341 (gate 342; stats 343) | The struck monster's hurt voice, per-kind. **Mesa branch 380-383**: tone 132 Hz sawtooth + noise 560 Hz highpass ("thin sandstone cap cracking"). |
| `monsterMorph(kind)` | 405 | Morph/roar-strain voice; mesa tone 136 Hz / noise 550 Hz selected by ternary at 407-408. |
| `strikeHit()` | 335 | Fox's landed-but-not-killing strike: `noise({peak:0.3, decay:0.12, freq:1400})`. No own ctx/muted gate — delegates to `noise`, which gates. |
| `strikeKill()` | 520 | Killing strike: tone 520 square + noise 700. No own gate — delegates to gated `tone`/`noise`. |
| `princeBranchSnap(trueBearingDeg)` | 494-519 | The Prince's only mesa-specific voice. Gate 500 (`if (!this.ctx \|\| this.muted) return;`), stats 501, pan via `princeBranchSnapPanDeg` 502, stereo-panned noise burst 504-518. Takes a bearing, **not** a monster — it cannot write `m._lastSoundAt` itself. |
| (no spit method) | — | There is **no `sfx.spit`** and no mesa spit voice. A monster spit is a bare inline `sfx.noise({peak:0.18, decay:0.14, freq:1500})` at the fight-event site (below). |

### Call sites, scope and gating

A. **Monster spit — `game3.js:7648`, in `stepFightEvents()` (7635)**
```js
const m = sub.monsters.find((mm) => mm.id === ev.monsterId);   // 7637
if (!m || !m.alive || ev.realmId !== state.realm) continue;    // 7638
…
if (ev.damage > 0 && Math.abs(state.pos.y - p.y) <= FIGHT_HEIGHT_TOLERANCE) {  // 7647
  if (ev.action === "spit" || ev.action === "shadow-spit") sfx.noise({ peak: 0.18, decay: 0.14, freq: 1500 }); // 7648
  hurtPlayer(…); // 7649
```
- `m` **in scope** (7637); kind known both as `m.kind` and `ev.kind`. A `m.kind === "mesa"` check is trivially available.
- Gating: fire-and-forget. The call fires only when the spit **connects** (damage > 0 and height band 7647) — a spit that misses or is out-of-band makes no sound here at all. Whether it is *audible* is decided inside `noise` (no ctx / muted ⇒ silent no-op); the caller is not told.
- This is the Prince's own offensive sound in the fight layer. (Lunge at 7650-7651 has no sound; guard/brace at 7646 has no sound.)

B. **Fox strike landing on a monster — `sfx.monsterHurt` + `strikeHit`/`strikeKill`**
- `applyStrikeHit(m, landed)` (8179): `monsterHitAt.set(m.id, performance.now())` 8183; `if ((m.hurtSeq || 0) > hurtBefore) sfx.monsterHurt(m.kind);` **8186**; killed ⇒ `sfx.strikeKill()` 8189, else `sfx.strikeHit()` **8210**.
- `tryStrike` path: `monsterHitAt.set(best.id, performance.now())` 8321; `if ((best.hurtSeq || 0) > hurtBefore) sfx.monsterHurt(best.kind);` **8322**; killed ⇒ `strikeKill()` 8325, else `strikeHit()` **8347**.
- `m` / `best` **in scope** at both; `m.kind === "mesa"` check trivially available.
- Gating: the `monsterHurt` call is gated on the strike **truly landing** (`hurtSeq` increased — "on a landed strike only", comments 8185/8322). `strikeHit`/`strikeKill` are gated on landed/killed outcome of the same blow. Audibility still decided inside sfx (monsterHurt gate 342; tone/noise gates); callers get no return value.
- These are sounds *caused by the fox hitting the Prince*, not sounds the Prince emits — see §7 on the ambiguity in the sync comment.

C. **Morph / roar — `game3.js:7641, 7645`, in `stepFightEvents()`**
- `ev.action === "morph"` ⇒ `sfx.monsterMorph(ev.kind)` (7641); `"roar"` for non-guardian ⇒ also `monsterMorph(ev.kind)` (7645). `m` in scope (7637), kind known. Unconditional at the call site (no damage/height gate); audibility internal to sfx. Not named in syncPrince's "strike/spit" comment, listed for completeness.

D. **Branch-snap — `game3.js:6501`, inside syncPrince itself**
```js
if ((m.engaged || m.aggro) && princeBranchSnapShouldFire(m)) { // 6497
  princeMarkBranchSnapFired(m); princeSnapAt.set(m.id, now);   // 6498-6499
  sfx.princeBranchSnap(bearingDeg);                            // 6501
}
```
- `m` and `now` (performance.now) both in scope — mechanically the easiest writer site in the game. Gated once-only by `world.js:4831-4832` (`m._princeSnapFired`). Audibility internal (gate 500); syncPrince cannot tell from the call whether the snap sounded (muted / no ctx ⇒ silent, but `_princeSnapFired` is already spent).

## 4. Precedents for "a sound actually played"

- **No sfx method returns success.** Every voice listed in §3 returns `undefined` in all paths; `tone`/`noise` early-return silently on `!this.ctx || this.muted` (252, and noise's gate in `out-06`). No caller anywhere checks an sfx return value. (The boolean-returning audio precedent in the file is *narration*, not sfx: `narration` speak/ready paths return true/false around `game3.js:1535-1543` — a different subsystem.)
- **The established pattern is the opposite of verifying playback: write the timestamp at the call site, unconditionally, next to the sfx call, and let sfx's internal gate decide audibility.** Precedents, all `performance.now()`:
  - `captainRoarAt.set(ev.monsterId, performance.now()); sfx.captainRoar();` — `game3.js:7645`, same line, in the same function as the spit site. `captainRoarAt` is a `Map` at 6272, read by syncCaptain at 6337 to open the mouth — i.e. a sound-timestamp driving a delayed/derived animation, the closest structural analogue to the ear-flick.
  - `monsterHitAt.set(m.id, performance.now())` — 8183 and 8321, adjacent to the `monsterHurt` calls; a `Map` at 5128, read in syncMonsterMeshes at 6596 for the red-hot visual. Written regardless of audio state (it is a visual ledger).
  - Voice-cycle Maps set before the sfx call, regardless of ctx/muted: `whistlerWhistleAt.set(m.id, bNow)` 6545 → `sfx.whistlerWhistle()` 6546; `honeybearHumAt.set(m.id, bNow)` 6551 → `sfx.honeybearHum()` 6552; `longearsTickAt.set(m.id, now)` 6455 → `sfx.longearsTick()` 6456; `princeSnapAt.set(m.id, now)` 6499 → `sfx.princeBranchSnap(…)` 6501.
- Audio-unlock gating exists only at the system level: `sfx.unlock()` (208-245) creates/resumes the AudioContext on user gestures (call sites e.g. 1735, 8645, 9930, 13249); voices no-op until then. No per-sound "did it play" check exists anywhere.
- Consequence for the design: a writer that *strictly* means "actually audible" would need a new check at the call site (e.g. `sfx.ctx && !sfx.muted`, or observing `sfx.stats.*` increments — monsterHurt increments `stats.monsterHurts` only after its gate, 343; the spit `noise` call increments no stat). No existing call site does either. A writer following house precedent records "the sound was emitted by the fight/strike layer", with audibility left to sfx — exactly as `captainRoarAt` already behaves (mouth opens even if the roar was muted).

## 5. Clock consistency

- syncPrince compares against `performance.now()` milliseconds: `syncMonsterMeshes` sets `now = performance.now()` (6509) and passes it to syncPrince (6685); `princeEarFlickDue(seen, now)` (6488) and the 220 ms window both consume that same `now`.
- **The writer must therefore write `performance.now()` milliseconds.** All candidate call sites already live in that clock: fight-event handler (captainRoarAt precedent, 7645), strike paths (monsterHitAt precedent, 8183/8321), syncPrince itself (`now` parameter, 6499 precedent).
- Mismatch risks, flagged:
  - `sfx.ctx.currentTime` — **seconds**, audio-clock epoch. Writing it (or `performance.now()/1000`) makes the flick due ~never / wildly late. The sfx methods themselves have no performance.now clock — another reason the writer belongs at call sites, not inside sfx voices.
  - `Date.now()` — epoch milliseconds, ~1.7e12 vs performance.now's page-relative ~1e5: `princeEarFlickAt` would land ~never-due in performance.now terms (flick never fires). `Date.now()` is used in game3.js for wall-clock/economy lines (e.g. 8143), so the wrong clock is within easy reach of an implementer.
  - A tick/frame counter — no such clock feeds syncPrince; do not use one.

## 6. Existing test pins (test3.mjs, Prince block 8900-8958)

- `test3.mjs:8934-8936` — "prince: ear flicks 0.5 s after their causing sound": **pure-helper pin only** — `PRINCE_EAR_FLICK_DELAY_MS === 500 && princeEarFlickAt(1000) === 1500 && princeEarFlickDue(1000,1499) === false && princeEarFlickDue(1000,1500) === true && princeEarFlickDue(null,9999) === false`. It never touches `_lastSoundAt`.
- `test3.mjs:8949-8952` — "prince: sync source — head at 12 deg/s, snap once, ear delay, cold breath": **source-string pin** — asserts `gameSrcP.includes("function syncPrince")`, `includes("princeHeadYaw(cur, targetYaw, dt)")`, `includes("princeEarFlickDue")`, `includes("princeBreathVisible(state.realm)")`, and the mesa dispatch line. It pins that syncPrince *reads* via the helper; it does **not** pin any writer (`_lastSoundAt` appears nowhere in test3.mjs — grep, `out-05`).
- `test3.mjs:8930-8933` — branch-snap pin: pure-helper once-only behaviour on a dummy object plus source strings `princeBranchSnapShouldFire` / `princeBranchSnapPanDeg`.
- What a live-writer pin would look like: the house style already supports it — source-string pins asserting an assignment/call-site string are common (e.g. `test3.mjs:532` includes `"state.realm = target.realmId;"`; `test3.mjs:2209` slice-includes `"state.realmSince = performance.now()"`; `test3.mjs:3437` includes `"monsterHitAt"`). A writer pin in that style would be e.g. `gameSrcP.includes("m._lastSoundAt = performance.now()")` (exact string depends on the chosen site/variable name — `best._lastSoundAt = …` at the tryStrike site would need its own string, or the pin scoped per site). No existing pin asserts a *sound-timestamp writer* specifically; the captainRoarAt writer (7645) itself is unpinned except indirectly via the `"monsterHitAt"` presence check at 3437.

## 7. Candidate writer points, ranked by fit to the stated design

Design text on record: `world.js:4833-4834` "ear flicks that arrive a HALF-SECOND after the sound that caused them"; syncPrince comment `game3.js:6484-6485` "any strike/spit sound **from this thing** is a causing sound; the ears flick 0.5 s after it". Branch-snap is treated in both the design comment (6460-6465) and the code as a **separate** feature ("and the single branch-snap, once") — it is not named as a causing sound.

| # | Site | Scope / clock / gating facts | Trade-offs |
|---|---|---|---|
| 1 | **Spit, `game3.js:7648`** (stepFightEvents) | `m` in scope (7637); `performance.now()` native (7645 precedent in same function); kind check `m.kind === "mesa"` (or `ev.kind`) available. Fires only on a *connecting* spit (7647). | Most literal match for "spit … from this thing": the Prince's own sound. Flick repeats per connecting spit — per-fight behaviour. Missed/out-of-band spits are silent in the game as shipped, so no flick for them is consistent. Writer must be placed at the call site (the `noise` voice knows no monster). Strict-audibility not verifiable (§4) — same caveat as captainRoarAt. |
| 2 | **Struck-by-fox strike, `game3.js:8186` + `8322`** (`monsterHurt`), optionally incl. `strikeHit` 8210/8347 / `strikeKill` 8189/8325 | `m`/`best` in scope; `performance.now()` already written on the adjacent line for monsterHitAt (8183/8321) — cheapest correct-clock writer. Gated on a truly landed strike (`hurtSeq` increase). Mesa check via `m.kind === "mesa"`. Two duplicate sites (applyStrikeHit and tryStrike) — a writer must land in **both**, or in one and accept the other path staying dormant; `monsterHurt` is common to both, its two call sites are the natural pair. | Matches "strike" if "strike sound" means the hurt/strike sounds a blow on the Prince makes (mesa hurt voice is the Prince's own voice, 380-383). But the sound's *cause* is the fox, not the Prince — "from this thing" reads less literally. Flick per landed blow — per-fight behaviour, and the Prince is designed to be finished in two strikes, so in practice ≤2 flicks per fight from this source. |
| 3 | **Branch-snap, `game3.js:6501`** (inside syncPrince) | `m` and `now` in scope; zero new plumbing (`m._lastSoundAt = now` beside `princeSnapAt.set`, 6499). Once-only by construction (`_princeSnapFired`, world.js:4831). | Easiest and safest mechanically, but it makes the flick fire **exactly once per Prince, ever** — and the snap is a *separate* designed feature, not named among strike/spit causing sounds. It would also flick 0.5 s after a sound that is itself the Prince's signature moment, conflating two features. Listed because the EE 1770 brief named `princeBranchSnap` as a suspected writer; the code facts argue it is the weakest semantic fit. |
| 4 | Morph/roar, `game3.js:7641/7645` | `m` in scope, performance.now native. | Not named in the design text ("strike/spit"); included only so the coordinator can rule it out on the record. |

Not viable as a writer: **inside any sfx method** — voices receive `kind`/bearing, never the monster instance, and speak on the audio clock (§5); wiring there would require a signature change across every caller.

## Summary

The dormant trigger is exactly as reported: syncPrince (game3.js:6486-6489) reads `m._lastSoundAt` on the performance.now() clock, schedules a 500 ms-delayed, 220 ms-wide ear flick per *new* timestamp value (world.js:4835-4840), and nothing in the EE 1768 stamp writes the field. The code offers two per-fight candidate writers that both have the monster in scope, the right clock already in hand, and a landed/connecting-sound gate — the Prince's own connecting spit at game3.js:7648 (the literal "spit from this thing", with captainRoarAt at 7645 in the same function as the house precedent for writing a performance.now() sound-timestamp beside an sfx call) and the fox's landed strike on the Prince via `sfx.monsterHurt(m.kind)` at 8186 and 8322 (the literal "strike", with monsterHitAt written by performance.now() on the adjacent lines 8183/8321, but needing the writer in both duplicate sites and reading "from this thing" as the hurt voice rather than the actor) — while the branch-snap site at 6501 is mechanically trivial but semantically the weakest, since it is once-per-Prince and a separately designed feature; in all cases "actually played" cannot be verified from sfx (all voices return undefined and gate audibility internally on ctx/muted), so any writer follows the codebase precedent of recording the emitted sound at its call site, and must write `performance.now()` — never `ctx.currentTime` or `Date.now()`.
