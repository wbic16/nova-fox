# BUILD EE 1453 — contact-noise fix (demo91) — RESULT

Producer BUILD tick per diagnosis EE 1452 (composed-stack interaction:
F-GAME-44(b) front-hemisphere dwell gate × e2e #24 exact-overlap setup).
Both recommended fixes implemented. Evidence class: read-back / run output
(hub-side on aletheia-core via fleet-ssh pattern; outputs recon.out,
recon2.out, patch.out, build.out, unit.out, commit.out in this directory).
No push, no stamp, no staging, no Jenkins trigger, no e2e run.

## 1. Recon verification (all match — no stop)
- Hub ~/nf-repo HEAD = `0b32d0268759ef8d4054c4ad4154c36001cd5a84` (expected
  hub-local demo90 landing head); origin/exo =
  `d80111da4e06dc61d92b0033f3c1f063c6542b24`; branch exo; tracked-dirty 0
  (untracked only the pre-existing builds/demo28/74/75/76 +
  hub-verify-ee1080-readonly.sh).
- demo91 verified ABSENT in ~/nf-repo/builds and in every ~/nf-* worktree
  (full `git worktree list` + per-worktree check) before copying.
- demo90 never edited (it is the consumer tree; post-work `diff -rq`
  demo90 vs demo91 shows differences only inside demo91's own files).

## 2. Fixes (demo91 only; copied `cp -a builds/demo90 builds/demo91` hub-side)

### (a) Game-side — builds/demo91/game3.js, checkMonsterContact, lines 6005–6013
The F-GAME-44(b) hemisphere gate now skips when the offset is near-zero:
```js
const _odx = p.x - state.pos.x, _odz = p.z - state.pos.z;
if (_odx * _odx + _odz * _odz >= 0.01 && fx * (p.x - state.pos.x) + fz * (p.z - state.pos.z) <= 0) {
```
- **Epsilon chosen: squared distance 0.01 (offset < 0.1 world units).**
  Rationale (also in the code comment): 0.1 units is inside the monster's
  own centre — an order of magnitude inside the 1.5 (squared) contact band
  and far below any real behind offset (the ruled behind case sits at
  distance ~1, squared 1.0) — so the behind-attack ruling and all existing
  pins are preserved while the degenerate (0,0) overlap counts as front.
- The original gate expression is preserved verbatim as the second clause,
  so the existing source pin (`src.includes("fx * (p.x - …) <= 0")`) stands.

### (b) Harness-side — builds/demo91/cdp_test3.mjs, feedback #24 leg, L965–985 (block at L971)
The leg no longer teleports onto the monster's centre. Following the
sibling wisp-leg pattern (cdp:558/592): teleport BESIDE the monster —
`teleportTo(m.gx * 2, m.gy * 2 + 1)`, which lands the fox at offset (1, 0)
from the monster's centre (inside the contact band, dist² 1 < 1.5) — then
set `state.yaw = Math.atan2(-dx, -dz)` toward the centre
(`m.gx*2+1.5, m.gy*2+1.5` vs `state.pos`) and `state.pitch = 0`.
The check's assertions are unchanged in meaning: the landed dwell hit must
sound contactNoise (same waitFor poll, same check line).

### (c) Unit coverage — builds/demo91/test3.mjs, F-GAME-44 (b) section, L9122–9146
Two new pins through the exact seam the existing (b) pins use (the real
`checkMonsterContact` body extracted and run via `new Function`):
- `F-GAME-44 (EE 1453) (b): exact overlap (offset 0,0) counts as front — the dwell runs and the hit lands`
- `F-GAME-44 (EE 1453) (b): near-zero behind offset (< 0.1 units) counts as front — the dwell runs`
  (monster a hair behind at yaw 0, offset z +0.05, squared 0.0025 < 0.01)
No existing pin or assertion weakened or removed.

## 3. Build regeneration (hub-side, builds/demo91)
`python3 build3.py --lite` — exit 0. Output evidence (build.out):
- `narration: 35 beats embedded, 25 in manifest, 10 banter takes hooked` — NOT degraded (>0 beats).
- `intro film: NOT EMBEDDED — video dropped per Play 1, EE1232` — the designed
  state (distinct from the EE 969 "NOT FOUND" degradation); same as the
  consumer EE 1450 --lite regen.
- Patched gate present in built output: `_odx * _odx` found once each in
  index.html and _built_module3.mjs.
- NF_SHIP_EE stamped token: exactly **1** occurrence, value **:1440**
  (inherited, NOT re-stamped). (The bare string `NF_SHIP_EE` appears on 3
  lines including un-stamped references — identical count in demo90.)
- **index.html: sha256 `50fb247b49b297c197646831ca6438442bec95d7cf3f3736f2767f363353c052`, size 6,256,402 bytes.**

## 4. Tests (hub-side, builds/demo91)
- `node --check` clean: game3.js, cdp_test3.mjs, test3.mjs.
- Unit suite `node test3.mjs`: exit 0 — **1607 passed, 0 failed**
  (baseline 1605/0 + the 2 new EE 1453 pins, both shown `ok` in unit.out).
- E2E: NOT run and Jenkins NOT triggered — TEST stage is the next tick
  (Jenkins-only per standing rule).

## 5. Commit
- Committed hub-local on exo: **`c6cd3b2cc183ea1c5d1d475af540444ef7c0081a`**
  ("demo91: contact-noise fix (EE 1453) — …"), parent 0b32d02, 804 files
  (the new demo91 tree). **NOT pushed** — origin/exo still
  `d80111da4e06dc61d92b0033f3c1f063c6542b24`. Tracked tree clean after commit.
- Diff demo90 → demo91: game3.js, cdp_test3.mjs, test3.mjs (the fixes) +
  regenerated _built_module3.mjs, index.html, lite.html, assets/1440
  manifest/phext (build3 --lite outputs). Nothing else.

## Deviations
- None from the brief. Two pins added instead of one (exact overlap +
  near-zero-behind) for epsilon-boundary coverage; counts reported exactly.
- Next tick: TEST — unit (expected 1607/0) + ONE Jenkins nova-fox-e2e
  trigger against builds/demo91, then a fresh consumer window; the six MRs
  remain landed hub-local under this fix (c6cd3b2 sits on top of 0b32d02).
- Rulings preserved: Lance dormant/unruled, token (n)/(o) draft behaviour,
  price $6 Gumroad only.
