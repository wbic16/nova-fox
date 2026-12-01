# F-GAME-44 phantom fixes — RESULT (EE 1446–1448)

Item: the four phantom mechanisms from the EE 1445 recon
(~/workspace/nova-fox/FEEDBACK-PLAY-EE1440.md), built as a producer
item to MERGE-READY. Authorization: Will's plain go-ahead to work
inside the wbic16/nova-fox clone (EE ~1448). Producer discipline:
nothing staged, stamped, or touched on awsbox; no force-push;
e2e is the consumer's/Jenkins' step, not this item's.

## Stack (log order)

exo head (cb394e9, EE 1440 ship) → player-identity item
(`player-identity-build`, demo87, tip 500900f, unit 1569/0) →
ee1427 batch (`ee1427-fixes`, demo88, tip 1bc8826: F-GAME-60
f5511e3 → F-GAME-61 d28ccb5 → F-GAME-62 1bc8826, unit 1519/0) →
this item.

Worktree hub-side: ~/nf-phantom, branch `ee1440-phantom-f44`,
created from 500900f. Tree: builds/demo89, assembled as the
stamped demo86 copy (NF_SHIP_EE:1440 inherited, exactly once,
assets/1440) + the identity source delta (demo86→demo87: new
identity.js; patches to game3.js/test3.mjs/build3.py/page3.html)
+ the ee1427 delta (demo86→demo88: world.js copied wholesale,
byte-verified against the ee1427 worktree's demo88; game3.js and
test3.mjs diffs applied as patches, offsets only, no fuzz) +
`python3 build3.py --lite` regeneration (exit 0; assets/1440:
51 files + manifest).

## Baseline evidence (hub-side, this tree)

- Stacked baseline before any item work: 1584 passed / 1 failed.
  The one failure was the identity build's stamp pin hardcoding
  its own tree's inherited stamp (NF_SHIP_EE:1427); on this stack
  the inherited stamp is the base ship's 1440. Stacked expectation
  was 1569 + 16 = 1585 total — matched exactly.
- Resolution: a named stack re-pin (commit 1eb0e61) binds the pin
  to the game source's own token
  (`game.match(/NF_SHIP_EE:\d+/)[0]`); exactly-one assertions
  unchanged. Baseline after re-pin + fixes: **1585/0**.
- Final suite with the item's pins: **1605 passed, 0 failed**
  (exit 0; output hub-side at /tmp/demo89-pins.out).

## The four fixes (commit ed06e20)

(a) Vertical gate — game3.js stepFightEvents: fight damage is
applied only when `Math.abs(state.pos.y - p.y) <=
FIGHT_HEIGHT_TOLERANCE` (2.5). The brief's threshold choice: the
recon's ~2.5, which sits between the contact rule's own 2.1
(game3.js, dy refuse ≥ 2.1) and the slam's 2.6. Covers lunge,
spits, and shadow-spit uniformly at the event layer. The slam
does NOT travel this path — it is stepGuardianSlam, with its own
pre-existing gate (`state.pos.y < DUNGEON.floorY + 2.6`);
already vertical-gated, no change (recorded as the resolution
of the brief's "slam at the event layer" wording).

(b) Front-hemisphere contact — game3.js checkMonsterContact:
after the guardian-encounter marking, if the fox→monster offset
has dot ≤ 0 against the fox's facing (fx = −sin(yaw),
fz = −cos(yaw) — the game's own forward convention), the dwell
entry is deleted and the monster is skipped: no dwell, no damage
from behind, until the fox turns or the monster comes around.

(c) Render/sim height agreement — game3.js monsterWorldPos:
the non-guardian branch reads `sub.groundHeightAt(m.realmId,
bx, bz)` (the edited ground, as _monsterPassable reads) instead
of unedited `heightAt`. Guardian branch (DUNGEON.floorY + 1)
unchanged.

(d) Flicker disengage — world.js: "flicker" joins the disengage
kind list and the armLoginGuard clear, per the recon — PLUS one
named companion deviation: the REENGAGE hysteresis countdown
list. _disengage sets reengageTicks = REENGAGE_TICKS for every
kind, and the countdown lives only in that third list; adding
flicker to the disengage list without it would leave a
disengaged flicker permanently held off. Flicker joins all
three lists.

## Pins (commit 22dff5d, 20 new, all on real bodies)

- (a) ×6: gate present with band 2.5; shadow-spit refused across
  the Hall ceiling (guardian centre 5, fox feet 21); spit refused
  across the Hall floor (centre 25, fox 5); the Hall fight itself
  lands (dy 0); a same-stand lunge lands; band edge pinned
  (lands at TOL−0.5, refused at TOL+0.5). Real stepFightEvents
  body, extracted and driven with mocks.
- (b) ×4: gate present; front contact dwells and deals as before
  (350 ms telegraph respected); behind contact deals nothing and
  the dwell map stays empty over a full second; after the fox
  turns (yaw π), the same monster dwells and deals. Real
  checkMonsterContact body with a controllable clock.
- (c) ×4: source reads sub.groundHeightAt, not heightAt;
  unedited ground renders at generation + 1 (unchanged); after a
  5-block chisel carve at the monster's column, the real
  monsterWorldPos returns groundHeightAt + 1 = h − 5 + 1;
  guardian placement still floorY + 1. Real body + real
  Subspace.
- (d) ×6: a real-Subspace flicker engages; holds 9 ticks beyond
  the radius; disengages on the 10th with reengageTicks =
  REENGAGE_TICKS; the window counts down (20 after 10 ticks) and
  expires (0); armLoginGuard clears a staged flicker engagement
  at once (engaged false, fightTicks 0).

## Commits (branch ee1440-phantom-f44, pushed, ls-remote verified)

- 46d8aab — demo89 stacked tree (baseline 1584/1, cause named)
- 1eb0e61 — stack re-pin (stamp pin binds to the tree's own token)
- ed06e20 — the four fixes (game3.js + world.js)
- 22dff5d — the 20 pins (test3.mjs); tip, suite 1605/0

Build outputs in demo89 are the stacked tree's (regenerated at
assembly); the feature delta does not regenerate — regeneration
is the consumer's step at landing, per the ee1427 precedent.

## Played-path check (named for the ship leg, per the fixture)

F-GAME-44's own check (monster pursues to closest approach, 10
ticks: cell never shared, mesh on screen when faced, strike
lands) PLUS the phantom geometry on the played path: in the
Hall, stand on the surface above the guardian and take no damage
from it; stand inside the Hall and take no damage from a surface
monster above; let a monster sit at closest approach directly
behind and take no contact damage until turning to face it.
The fixture closes only on that played verdict.
