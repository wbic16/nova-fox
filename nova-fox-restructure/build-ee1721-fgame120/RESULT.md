# Nova Fox BUILD — F-GAME-120 (engine stream) — EE 1721 tick

Item: F-GAME-120 — "a standing rift crosses from its own cell's ground".
Builder's own checks (not the TEST verdict). All execution hub-side on
aletheia-core (100.88.154.1, wbic16) via fleet-ssh.sh + scp'd hub-*.sh scripts
(kept in this directory with their .out logs). Nothing built on the hatch VM
except this RESULT.md. No e2e run and no Jenkins trigger (TEST tick's job),
no commit/push to exo, no staging to awsbox, no NF_SHIP_EE stamp.

## Starting-state verification (hub-probe.out, hub-create.out, hub-final.out)

- Hub `origin/exo` == `ls-remote origin exo` ==
  `a3457289e092ec2af9f1935e0d7ea0e0c58fe026` (EE 1717 stamp head) — exactly the
  briefed base; still unmoved at end of tick (hub-final.out re-check).
  The clone carrying it is ~/nf-ship-ee1717 (branch ship-ee1717);
  ~/nf-repo remains at b3de1649 (demo130 era) and was NOT based on.
- REBASE-NEEDED: **0** — no match in top-level *.md of ~/nf-repo,
  ~/nf-ship-ee1717, ~/nf-consumer-ee1715 (and the new worktree at final check).
- demo165 FREE hub-wide before use: no `~/nf*/builds/demo165`, no demo165
  anywhere in the hub-wide find; worktree path ~/nf-build-ee1721 also free.
- demo164 identity (~/nf-ship-ee1717/builds/demo164): index.html sha256
  `f5e996e66544cade…`, lite.html `d0ea43e76445c79d…`, game3.js `33b1a221eb30dc20…`,
  world.js `6449875c37a8cb0dc…`, test3.mjs `5c4010c731c99d2f…`,
  build3.py `821e5fba367b539a…`, page3.html `7b488b8a43c006c0…`,
  _built_module3.mjs `9bb7cd7eb583413e…`; NF_SHIP_EE:1717 exactly 1× in
  index.html, lite.html, game3.js. demo164 verified byte-identical at end of
  tick (hub-final.out hashes match start exactly) — never edited.

## Fresh tree demo165

- New hub worktree `~/nf-build-ee1721`, branch `ee1721-fgame120`, at exo head
  a3457289. Copied with the ship worktree's copy-tree.sh:
  `bash ~/nf-ship-ee1717/copy-tree.sh builds/demo164 builds/demo165`
  (rsync excluding `assets/[0-9]*/`; "left behind 0 generated snapshot dirs").
  Post-copy hashes byte-identical to demo164 (hub-create.out).

## What was built (demo165 ONLY)

### Part 1 — planting from the edited ground (game3.js)

- `standFeetY` (game3.js:8620 in demo164 numbering): the non-inverted branch
  now returns `sub.groundHeightAt(realmId, Math.floor(x), Math.floor(z))`
  (Subspace.groundHeightAt, world.js:2963) instead of
  `heightAt(...)`. Ring Y, riftStep's dy reference, tunnelEndSpec's floorY
  and the portal view anchor all derive from end.feetY, so all four now sit
  on the real (edited) ground by construction, where a ring cell's edited
  ground differs from generation.
- Preserved by construction: the inverted-gravity branch (`CEIL_Y - 1`)
  still returns first inside standFeetY; the F-GAME-60 Hall override
  ordering is untouched (openRift still passes `underHall ? foxFeetY :
  undefined`, and riftEnd still defaults to standFeetY). Option A was NOT
  taken: riftStep's `Math.abs(dy) < 2.4` entry bound is byte-untouched.
- `surfaceStandY` deliberately NOT changed — the brief's Part 1 names
  standFeetY's read only; surfaceStandY is a landing/respawn helper, not
  part of the planting path.

### Part 2 — completion on the approach line (world.js + game3.js)

Mechanism chosen (at the design's named sites — the transitStep /
tunnelProgress progress terms; tunnelEndSpec's axis choice untouched):

- **world.js** gains one pure export, `approachProgress(end, approach, x, z)`
  — a point's { along, lat } in the approach frame: `along` measured along
  the approach unit vector from the mouth plane, `lat` the signed offset
  from that line (same sign convention as tunnelProgress). Null approach →
  null.
- **game3.js `beginTransit`** captures the approach for the end entered:
  the unit vector of (end.x − end.landX, end.z − end.landZ) — the
  land→ring vector the player actually walked — stored on the transit
  object as `T.approach` (null only if the vector were zero-length).
  It derives from the LINK's ends, not the tunnel record, so it works
  identically for crafted and standing/served tunnels; tunnel records,
  tunnelLine/parseTunnelEnd and the carved bore geometry are unchanged.
- **game3.js `transitStep`** now reads both frames:
  - Crossed iff `p.along >= TUNNEL_LEN - 3 || a.along >= TUNNEL_LEN - 3`
    (bore frame OR approach frame).
  - Aborted iff `p.along < -2 || a.along < -2 ||
    (|p.lat| > 3 && |a.lat| > 3)` — walking back out aborts on either
    frame's along (the line he came in on, or the bore's); straying
    sideways aborts only when the walk has left BOTH corridors.

Composition / invariants statement:

- Axis-aligned plantings: the approach unit IS the bore axis, both frames
  read identically (pinned: a.along === p.along, a.lat === p.lat, verdicts
  equal to the shipped bore-only verdicts at six sampled points) — they
  cross exactly as today.
- The bore-walk counterpoint: following the bore ~12 blocks on a diagonal
  planting still crosses, on the bore frame (approach lat grows but the
  abort needs both frames out; bore lat stays 0) — pinned.
- Genuinely leaving: back out on the approach line aborts (a.along < -2);
  sideways beyond tolerance relative to the travelled path aborts when
  both frames read |lat| > 3 — pinned with a point 2 blocks along the
  approach and 4 blocks perpendicular (p.lat ≈ 4.24, a.lat = 4.0).
- The exactly-diagonal approach: in the bore frame lat grows 1:1 with
  along and the old rule aborted ≈4.2 blocks in; in the approach frame
  the same walk is straight (lat ≈ 0) and completes at along = 12 —
  pinned, including a pin that at 4.5 blocks the bore frame alone would
  already have aborted (the gap this closes).
- Entry gate unchanged (2.4 bound, disc trigger, arming, leash all
  untouched). Out of scope and untouched: monster self-crossing in
  riftStep, the standing-door subspace stitch (noteRiftLink), Workshop
  viewports, tunnelEndSpec's snap itself, and all tunnel record formats.

## Tests — new pins and re-pins

New `F-GAME-120:` pins in test3.mjs: **16 checks, all passing**
(hub-build.out / hub-build2.out):

(i) Edited ground: fixture ground numbers stand (heightAt nova (8,8)=17,
(6,10)=18); unedited groundHeightAt == heightAt at the ring cell; a
setOverride STONE at h+1 in the ring column reads groundHeightAt == h+1;
standFeetY source reads groundHeightAt and not heightAt; inverted branch
still first; Hall override ordering stands; entry gate 2.4 untouched.
(ii) Diagonal approach: the tune-168-style diagonal planting (mouth
(6,10), bore snapped dx −1/dz 0, approach (−√½, +√½)) walked on the
approach line completes at along ≤ 12 and never aborts; at 4.5 blocks
the bore frame alone would have aborted; bore-axis walk still crosses
at 12; back-out on the approach line aborts; sideways-out-of-both-frames
aborts.
(iii) Axis-aligned regression: frames identical, verdicts identical to
bore-only at sampled points; axis-aligned bore walk crosses at
TUNNEL_LEN − 3 as shipped. Plus source pins holding transitStep's
two-frame composition and beginTransit's approach capture.

**Re-pins: NONE.** No existing pin's literal changed. The IP-1 pins
(test3.mjs:3540–3542) and F-GAME-60 pins (:12811–12813) assert the
riftEnd literal `? feetY : standFeetY(realmId, x, z),` and the Hall
override — both stand byte-identical, and the full suite passing
unmodified outside the new block proves it. The design RESULT's
expectation that Part 1 would re-pin the standFeetY literals did not
materialize: no pin asserts standFeetY's heightAt return line.

## Build + builder's unit checks (hub-build2.out)

- `python3 build3.py` (full): exit 0 — NOT degraded (narration: 38 beats
  embedded, matching demo164 lineage behaviour); then
  `python3 build3.py --lite`: exit 0 (assets/1717 snapshot regenerated,
  54 files + manifest; git-guard rule 6 holds). "intro film: NOT EMBEDDED"
  is the shipped behaviour of this lineage, not a degradation.
- **Unit (builder's own check): `node test3.mjs` — 2457 passed, 0 failed,
  exit 0** — the demo164 baseline of 2441 plus the 16 new F-GAME-120
  checks, every pre-existing pin unweakened.
- Note on ordering: a pre-build unit run crashed on the missing
  assets/1717/manifest.json (copy-tree excludes snapshot dirs by design);
  after build3.py regenerated the snapshot the suite runs fully green.
  The 16 new checks themselves passed in both runs (hub-build.out).

## Build hashes (hub-final.out, hub-delta.out)

- demo165/index.html sha256 `29f16144ae970a6403504a336080c529a60534785a991e8887d60d6101c46cc2` (6,620,842 B)
- demo165/_built_module3.mjs sha256 `befca572fb5f90c1de84002493d905cf115ac58b404530017bef028fa69dd304` (6,542,180 B)
- demo165/lite.html sha256 `70d8c5026672abba291b682a040887526c59fba2fffd95402ba57ae595cb841a` (10,870 B)
- demo165/game3.js `f6e4ee10f5d17a17…`, world.js `a92e1c6eed89cd00…`,
  test3.mjs `42e5dcfdffab4fe1…`
- **NF_SHIP_EE:1717 exactly 1× in index.html, lite.html and game3.js** —
  producer never stamped.

## Delta footprint vs demo164 (hub-delta.out, `diff -rq`)

Exactly the intended files: **game3.js, world.js, test3.mjs** changed;
built outputs **index.html, _built_module3.mjs, lite.html** regenerated by
build3.py only (never hand-edited). **build3.py and page3.html
byte-identical** (cmp-verified). Inside assets/1717, 3 regenerated
snapshot files differ (manifest.json, nova-fox.phext, nova-fox.phext.gz)
— the tree's own build output, as in prior builds.

## Deviations named

1. **No re-pins were needed** (see Tests) — recorded because the brief
   expected knowing re-pins where Part 1 changes pinned literals; the
   literals the pins actually assert (riftEnd's standFeetY default, the
   Hall override, the 2.4 gate) are all unchanged by this build.
2. **surfaceStandY left on generation's heightAt** — outside Part 1's
   named site (standFeetY only); named here so the TEST tick does not
   read it as an oversight.
3. Part 2's mechanism is progress-terms only, per the design's
   "and/or": tunnelEndSpec's axis snap and the carved bore's geometry
   stand exactly as shipped; completion is judged in the two frames
   above. The played-path question of walking the diagonal through the
   carved bore's physical walls is the TEST tick's played/Jenkins
   surface, not something this unit-level build can settle.

## State left for the TEST tick

- Uncommitted, as producer practice requires: hub worktree
  `~/nf-build-ee1721` on branch `ee1721-fgame120` at HEAD
  `a3457289e092ec2af9f1935e0d7ea0e0c58fe026`; `git status --porcelain`
  shows only `?? builds/demo165/`. exo unmoved at a3457289. Nothing
  staged, stamped, pushed, or installed; demo164 and every staged/live
  tree untouched. Rulings preserved: the Lance stays unruled/dormant,
  token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad
  only.
- Evidence in this directory: hub-probe.sh/.out, hub-inspect.sh/.out,
  hub-inspect2.sh/.out, hub-inspect3.sh/.out, hub-inspect4.sh/.out,
  hub-inspect5.sh/.out, hub-inspect6.sh/.out, hub-create.sh/.out,
  hub-edit.py, hub-edit.sh/.out, hub-build.sh/.out, hub-build2.sh/.out,
  hub-final.sh/.out, hub-delta.sh/.out, runner.sh, runner2.sh.
