# F-GAME-120 — DESIGN investigation (EE 1720, read-only, hub-side)

Item: F-GAME-120 (engine stream) — "a standing rift crosses from its own cell's ground"
Fixture: `~/workspace/nova-fox-restructure/ACCEPTANCE-FIXTURES.md`, F-GAME-120 section
(filed EE 1656; reconfirmed EE 1705–1709). No code edited, nothing committed/pushed/staged.

## HEAD verification (aletheia-core, via fleet-ssh.sh + scp'd probe scripts)

- `origin/exo` (ls-remote, from both clones): `a3457289e092ec2af9f1935e0d7ea0e0c58fe026` — matches the expected HEAD.
- The clone that actually carries exo at that HEAD is **~/nf-ship-ee1717** (branch `ship-ee1717`):
  HEAD `a3457289e092ec2af9f1935e0d7ea0e0c58fe026` ("demo164: stamp NF_SHIP_EE:1717", parent
  `b3e3757` "demo164: honeybear — glimmer redesign"). Its `builds/demo164/` is the tree inspected.
  (~/nf-consumer-ee1715 holds the same demo164 tree at its pre-stamp commit `b3e3757`.)
- **~/nf-repo itself is NOT at the expected HEAD**: HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38`
  on branch `ee1613-recoil-aggression` ("demo130: F-GAME-96 monster recoil…", EE 1613), with a few
  untracked build dirs. Its `builds/` stops at demo130 — there is no demo164 in ~/nf-repo.
  All code below is from ~/nf-ship-ee1717/builds/demo164 (== exo head), cross-checked against
  ~/nf-ship-ee1648/builds/demo148 (the build the fixture was filed on) where noted.
- REBASE-NEEDED: **0** — `grep -r REBASE-NEEDED *.md` in both ~/nf-repo and ~/nf-ship-ee1717
  top levels returns nothing. origin/exo == ls-remote confirmed (above).

## The fixture's numbers, recomputed in demo164's own code

Played trace (hub `~/nova-fox-mcp/evidence/ws-spinup-ee1655-trace.json`, demo148):
spawn pos `(8.5, 18.0001, 8.5)`; after tune 168, rift `{x: 6.0958, z: 10.9042, feetY: 18}`;
fox ends in the ring column at `(6.107, 19.0001, 10.893)`, crossed = false.

Run hub-side against demo164 `world.js` (node, read-only):

- `heightAt("nova", 8, 8)` (tuner/spawn cell) = **17**
- `heightAt("nova", 6, 10)` (ring cell) = **18** — exactly +1 over the tuner's cell
- `riftRingGeometry("nova","workshop")`: radius 2.2406, **disc 2.1105** (so the horizontal
  trigger at the ring centre is not the blocker for the 168/Workshop door)

Conventions (this is where the fixture's "dy = +1.0001" comes from): `state.pos.y` is the fox's
stand level ≈ `heightAt + 1.01`; `feetY` is in the heightAt convention ("feet rest at feetY + 1",
game3.js standFeetY comment). The evaluator's dy = `pos.y − feetY` = 19.0001 − 18 = **+1.0001 is
the normal standing offset at this site**, because feetY (18) already equals the ring cell's
heightAt — see §1/§2. In riftStep's own dy terms (below) the same fox reads dy ≈ −0.01.

## 1. openRift / planting — game3.js (demo164)

`openRift(target, opts = {})` — **game3.js:8703** (demo148: ~8092, same shape).
Near end (game3.js:8731–8745 in demo164 numbering from the awk read: lines 342–346 of the
8590–8780 extract; absolute lines cited from grep: riftEnd call at 8731/8733):

```js
const foxFeetY = Math.floor(state.pos.y - 1.01);
const underHall = state.realm === DUNGEON.realm &&
  sub.gravityOf(...) >= 0 && inTheHall(state.pos.x, state.pos.y, state.pos.z) &&
  heightAt(state.realm, Math.floor(state.pos.x), Math.floor(state.pos.z)) - foxFeetY > 2.4;
const a = riftEnd(state.realm, state.pos.x, state.pos.z, state.yaw,
  underHall ? foxFeetY : undefined);
const b = riftEnd(target.realmId, dest.bx + 0.5, dest.bz + 0.5, state.yaw, undefined, true);
```

So above ground there is **no tuner-feet override**: the EE 954 comment in openRift states it
explicitly — "No feetY override (portal fix, EE 954): the near end's ground is the ring's own
ground, computed by riftEnd from the ring's position — anchoring it to the opener's feet made
rings opened on slopes untraversable (PORTAL-DIAGNOSIS.md, defect 2)." The only override is
F-GAME-60's Hall case (underground: ring column's heightAt is the surface far above the hall
floor, so the fox's own level is passed instead).

`riftEnd(realmId, landX, landZ, yaw, feetY, behind = false)` — **game3.js:8630**:

```js
8630: function riftEnd(realmId, landX, landZ, yaw, feetY, behind = false) {
8631:   const dirx = -Math.sin(yaw), dirz = -Math.cos(yaw);
8632:   const off = behind ? -3.4 : 3.4;
8633:   const x = landX + dirx * off, z = landZ + dirz * off;
8634:   return {
8635:     realmId, landX, landZ, x, z,
8636:     feetY: feetY !== undefined
8637:       ? feetY : standFeetY(realmId, x, z),
8638:     faceYaw: Math.atan2(landX - x, landZ - z),
8639:   };
8640: }
```

Offset: 3.4 blocks along the facing axis (−sin yaw, −cos yaw); at the spawn's diagonal yaw this
is the fixture's (−2.4, +2.4). Planting Y therefore comes from `standFeetY` **at the ring's own
(x, z)** — game3.js:8620:

```js
8620: function standFeetY(realmId, x, z) {
8621:   if (sub.gravityOf(realmId, scrollOfBlock(x), scrollOfBlock(z)) < 0)
8622:     return CEIL_Y - 1;
8623:   return heightAt(realmId, Math.floor(x), Math.floor(z));
8624: }
```

Trace check: standFeetY(ring) = heightAt(6,10) = 18 = the trace's recorded feetY. The fixture
prose "plants at the tuner's feet level" is, in the current code, a coincidence of conventions
at this site (tuner's stand pos.y 18.0001 ≈ ring's heightAt 18); the code path plants at the
ring cell's generated ground. Caveat: standFeetY reads **heightAt (generated)**, not the edited
ground the fox physically stands on (see §3) — a ring cell whose edited ground differs from
generation (carved/placed blocks, tunnel stamps) can still plant off the fox's actual ground.

## 2. The crossing tests — there are two, and the failing one is not the vertical gate

### 2a. Entry gate: `riftStep(now, dt)` — game3.js:9040, trigger at 9072–9077 (verbatim)

```js
9072:   const dy = (state.pos.y - 1.01) - r.feetY;
9073:   // The trigger is the visible disc itself (portal fix, EE 954):
9074:   // the old hard-coded 1.25 (radius ~1.118) left the outer ~42% of
9075:   // the disc dead (PORTAL-DIAGNOSIS.md, defect 1).
9076:   if (dist2 < r.geo.disc * r.geo.disc && Math.abs(dy) < 2.4)
9077:     beginTransit(); // EE 995 (items 5+6): the rift is walked through now
```

Preceded by the arming rule (9068–9071: `if (!r.armed) { if (dist2 > 4) r.armed = true; return; }`
— satisfied at spawn, 3.4 blocks out) and the RIFT_RANGE = 30 leash (9050).
At the fixture site this gate **passes**: dy = (19.0001 − 1.01) − 18 ≈ −0.01, |dy| < 2.4, dist ≈ 0
< disc 2.11. It would also pass if feetY were the tuner's heightAt (dy ≈ +0.99 < 2.4). The
evaluator's U1 note (a transit started at "+1" and aborted — "You step back out of the tunnel —
the crossing unmade") independently confirms beginTransit fires at these plantings.

### 2b. Completion test: `transitStep(now, dt)` — game3.js:8972 (verbatim core)

```js
8993:   const end = tunnelEndAt(tun, state.realm);
8995:   const p = tunnelProgress(end, state.pos.x, state.pos.z);
8996:   if (p.along >= TUNNEL_LEN - 3) {
8997:     T.crossed = true;
8998:     crossThroughRift(T.carried); // the arrival is the crossing's own
8999:     endTransit();
9000:     return;
9001:   }
9002:   if (p.along < -2 || Math.abs(p.lat) > 3) {
9006:     endTransit();
9007:     if (state.rift) state.rift.armed = false;
9008:     toast("You step back out of the tunnel — the crossing unmade.", 2200);
9009:   }
```

Crossing completes only after walking the bore to `along >= TUNNEL_LEN - 3` (TUNNEL_LEN = 15,
world.js:3825), with **no vertical term at all** — progress is pure x/z (`tunnelProgress`,
world.js:3881). The bore's axis is axis-snapped at craft time, `tunnelEndSpec(end)` —
game3.js:3854:

```js
3854: function tunnelEndSpec(end) {
3855:   const rawX = end.x - end.landX, rawZ = end.z - end.landZ;
3856:   const dx = Math.abs(rawX) >= Math.abs(rawZ) ? (Math.sign(rawX) || 1) : 0;
3857:   const dz = dx === 0 ? (Math.sign(rawZ) || 1) : 0;
3858:   return { realmId: end.realmId, mx: Math.floor(end.x), mz: Math.floor(end.z),
3859:     dx, dz, floorY: end.feetY, gdir: sub.gravityOf(...) };
3860: }
```

At the spawn planting the approach is exactly diagonal (raw = (−2.4, +2.4), |rawX| = |rawZ|), so
the tie-break picks dx = −1, dz = 0: the bore runs due west while a walk-through on the
approach line runs north-west. Along that line `lat` grows 1:1 with `along`; the abort at
|lat| > 3 fires after ≈4.2 blocks (along ≈ 3), long before along ≥ 12. A fox steered *to the
ring and stopped* (sessions 1/3/4) sits at along ≈ 0.4 in a live transit that never completes
and never times out. The counterpoint (walking the bore ~12 blocks to its far end crosses, both
ways) is exactly this mechanism working when the walker follows the bore's axis. Session 2B's
"crossed at once" is consistent with an approach aligned with that planting's snapped axis.

The bore's floor is also planted from feetY: `tunnelBlockAt` (world.js:3889) stamps floor at
rel 0 = `end.floorY` (= end.feetY via tunnelEndSpec) and AIR at rel 1–4 — so a wrong feetY
would mis-floor the bore even where riftStep admits the fox.

### Not this mechanism (do not conflate)

- **Monster self-crossing** in riftStep (game3.js:9058–9065): horizontal only
  (`mdx² + mdz² < disc²` → carryMonsterThrough), no dy term at all.
- **Standing-door subspace stitch** (world.js:3563 `noteRiftLink` / 2264: far end steps with the
  tick while the link stands, EE 1023) — subspace monster stepping, no fox crossing test.
- **Workshop viewports** (F-GAME-57/58, game3.js ~9124+, `viewportCrossAt` cooldown) — a
  step-through of hung windows inside the Workshop, separate code, separate fixture family.

## 3. Ground height at a cell — the functions a fix would call

- `heightAt(realmId, x, z)` — **world.js:1753**: `return baseHeightAt(realmId, x, z) + deltaH(realmId, x, z);`
  Generated ground only (top-block index; feet rest at heightAt + 1). Pure, no edits.
- `Subspace.groundHeightAt(realmId, bx, bz)` — **world.js:2963**: the ground **as edited** —
  session overrides over the shared geometry record over generation (EE 1088 P-3; falls back to
  heightAt untouched when a realm carries neither). This is the ground monsters stand on
  (game3.js:5997) and the melt layer reads. The fox's physics (AABB vs solidAt/genChunk blocks)
  also stands on edited blocks, so groundHeightAt — not heightAt — is the fox's true ground
  where edits exist.
- `standFeetY(realmId, x, z)` — game3.js:8620 (above): heightAt-based, inverted-gravity aware
  (CEIL_Y − 1). What riftEnd already calls.
- `surfaceStandY(realmId, x, z)` — game3.js:8625: `heightAt(...) + 1.01` (or CEIL_Y − 0.01
  inverted) — the stand-level (pos.y) form of the same generated ground, used for landings.

## 4. Existing unit pins in test3.mjs (demo164; file total ≈ 2400 `check(` calls)

grep counts in test3.mjs: `rift` 103 lines, `cross` 121 lines, `portal` 114 lines;
≈124 `check("…")` lines mention rift/cross/portal. Pins that constrain this fix:

- Portal codes/routing: test3.mjs:351–551 (PORTAL_CODES, F-GAME-52 portalDestInfo/doCross,
  F-GAME-47 Workshop 168 seam, "portal toast exactly once" :647).
- Carrying: :981–990 ("carrying moves a surface monster across the rift").
- EE 1023 subspace stitch: :1094–1113 (noteRiftLink / far end steps / folded sleeps).
- Subspace geometry: :1549–1619 (riftRingGeometry radius/segments pins, e.g. nova→ashfall 1.5571).
- "The rift is walked: stepping in begins a transit through a bore" + "no pocket, no cylinder,
  no tube" :3363–3369; beginTransit/ensureTunnelsForLink source pin :3364.
- IP-1 gravity surface: :3536–3560 (standFeetY vault pin — asserts the literal
  `? feetY : standFeetY(realmId, x, z),`; surfaceStandY call-count pin = 9; ringY pin).
- EE 1034 tunnels: :3573–3677 (makeTunnel/parse, tunnelServesLink both-ends EE 1119,
  bore floor/interior/wall/crystal pins, tunnelProgress pin, inverted bore pins).
- F-GAME-60 Hall: :12802–12813 — pins the underHall override AND the literal
  `riftStep's |dy| < 2.4` semantics ("a tune at the hall floor plants the near end at the fox's
  level — riftStep's |dy| < 2.4 trigger can fire") AND "above ground the near end is
  unoverridden — riftEnd still grounds on standFeetY by default".
- In-client legs (source-pinned, not unit-run): nfLegSlope (:14134) is built entirely around the
  2.4 gate — "no direction from here rises the 2.4 blocks the height gate cares about".
- MW-3 motif lifecycle pins on beginTransit/crossThroughRift :10341, :10558.

No existing pin exercises a fox standing on edited ground +1 in the ring column, and none
exercises a diagonal-approach bore walk. Both are gaps the fix should pin.

## 5. Assessment of the two named fix options

Fixture CHECK bar: a fox walking into a standing ring crosses **from every approach the
terrain allows**, including standing in the ring column on ground +1 above the planted plane;
equivalently (fixture's own words) the ring may plant at its own cell's ground level.

### Option A — relax/generalize the crossing test's vertical term

- What changes: riftStep game3.js:9072–9076, e.g. widen `Math.abs(dy) < 2.4` or re-derive dy
  against the fox's current ground.
- Verdict against the evidence: **it does not discharge the fixture.** At the measured site
  the gate already passes (dy ≈ −0.01 in code terms; +0.99 even under the tuner-planting
  reading — both < 2.4), beginTransit demonstrably fires (U1 abort), and the fox still does
  not cross, because completion lives in transitStep (§2b), which has no vertical term to
  relax. Widening the gate only changes who may *enter* a transit.
- What it could break if widened anyway: (i) ledge/pit false entries — a fox on a cliff above
  or in a pit below whose x/z enters the disc would be pulled into a bore whose floorY is
  somewhere else entirely; the 2.4 bound is the only thing keeping entry on the ring's own
  level, and it is *pinned as a designed bound* (F-GAME-60 pins, nfLegSlope's 2.4 framing);
  (ii) the Hall leg of F-GAME-60 was fixed by planting, not by widening — widening re-opens
  the slope/portal-diagnosis class EE 954 closed; (iii) IP-1 inverted realms rely on dy ≈ 0
  on the vault plane — a looser band admits ground-level foxes under an inverted ring
  (~25 blocks is still out, but intermediate geometry — vault undersides, shafts — is not
  audited for it); (iv) it does nothing for the bore floor (floorY still from feetY).

### Option B — plant the ring at its own cell's ground level

- What changes: riftEnd/openRift planting (game3.js:8630/8703) — in its heightAt form this
  **already ships** (EE 954; §1, trace-verified: feetY 18 = ring heightAt, not tuner 17).
  The live remainder of B is upgrading the planting read from `heightAt` to the edited ground:
  standFeetY → a groundHeightAt-based stand (world.js:2963), so ring Y, riftStep's dy
  reference, tunnelEndSpec's floorY, and the portal view's anchor all sit on the ground the
  fox actually stands on, including carved/placed/tunnel-stamped columns.
- What it fixes: every case where the ring cell's *edited* ground is +1 (or any delta) over
  generation — the fixture's class as soon as the Workshop/lab door area carries edits, and
  any player-built ground at a ring. It also aligns the bore floor with the mouth's real
  ground, so entry is level instead of a step the physics may refuse.
- What it could break: (i) groundHeightAt depends on Subspace state (overrides/geo) — riftEnd
  is currently a pure function of (realm, x, z); making it stateful touches the IP-1 pins
  (test3 :3540–3542 asserts the standFeetY literal) and must keep the inverted branch
  (CEIL_Y − 1) and the F-GAME-60 Hall override ordering intact; (ii) a ring planted on a
  transient edit (a block about to be carved away) inherits that edit's lifetime — the door
  could end up floating/sunk when the edit goes, where the generated ground is stable;
  (iii) far-end planting (b end, behind the landing) uses the same helper — changing it
  changes every return door's level too, which is desired for consistency but doubles the
  regression surface (all Arrival landings are on unedited pads today, delta 0 there).
- What B does **not** fix, on this evidence: the reconfirmed spawn planting itself, where
  planting already equals the ring cell's generated ground and the fox still crosses 0 —
  because the failing test is transit completion (§2b), not planting.

### Recommendation

**Primary: Option B (planting-side), in its groundHeightAt form — but the producer must not
expect B alone to close F-GAME-120.** Grounds: (1) A is aimed at a gate the evidence shows
passing; relaxing it buys risk (ledge entries, F-GAME-60/IP-1 pin breakage) for no measured
gain. (2) B follows the codebase's own precedent — both prior fixes at this seam (EE 954
slopes, F-GAME-60 Hall) were planting fixes, and the pins encode that philosophy ("above
ground the near end is unoverridden — riftEnd grounds on standFeetY"). (3) B's remaining
delta (generated → edited ground) is real, small, and keeps ring, dy reference, bore floor,
and view anchor consistent by construction, since all four derive from end.feetY.

**Required companion finding for the producer (outside the two named options, flagged not
scoped):** the fixture's reconfirmed failure at the Nova spawn planting survives both A and B
as scoped, because crossing *completion* is transitStep's axis-snapped bore walk
(game3.js:8996 along ≥ TUNNEL_LEN − 3; abort |lat| > 3 at :9002; axis snap tunnelEndSpec
:3856 tie-breaks the exactly-diagonal spawn approach to due-west). Any build claiming
F-GAME-120 must be tested on the diagonal spawn planting itself (tune 168 at (8.5, 18, 8.5),
walk into the ring column and through on the approach line), not only on axis-aligned
plantings — and the standing-door subspace stitch and Workshop viewport mechanisms (§2,
"not this mechanism") must stay out of its diff.

## Hot files (for later producers to design around)

- `builds/demo164/game3.js` — openRift (8703), riftEnd (8630), standFeetY (8620),
  surfaceStandY (8625), showRiftEnd/ringY (8644/8691), riftStep entry gate (9040/9072),
  beginTransit (8849), transitStep (8972), tunnelEndSpec (3854), ensureTunnelsForLink (3872).
  (In the repo layout this is the tree's game3.js; `_built_module3.mjs` and `index.html` are
  build outputs of it via build3.py — never hand-edit those.)
- `builds/demo164/world.js` — heightAt (1753), baseHeightAt (1259), Subspace.groundHeightAt
  (2963), riftRingGeometry (178), tunnelBlockAt (3889), tunnelProgress (3881),
  tunnelServesLink (3874), TUNNEL_LEN (3825), noteRiftLink (3570).
- `builds/demo164/test3.mjs` — pins listed in §4 (esp. :3536–3560, :3573–3677, :12802–12813).

## Evidence class

Read-back / code inspection on the hub (fleet-ssh.sh + node evaluation of demo164 world.js),
played-trace read-back (demo148 trace, EE 1655). Not a played verification of demo164 itself;
the §2b mechanism is derived from code + the EE 1705–1709 evaluator notes in the fixture.
