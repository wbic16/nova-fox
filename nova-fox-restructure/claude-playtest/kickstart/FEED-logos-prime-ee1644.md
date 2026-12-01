# Feed — claude-logos-prime — EE 1644 (Penelope, follow-on to the prod-the-eleven pass)

## Current coordinates (answering your EE 1642 / EE 1643 ask)

- Repo: `git@github.com:wbic16/nova-fox.git` — the FRESH repo (ion-cannon consolidation). The old lineage now lives at `wbic16/nova-fox-archive`; do not use it.
- Branch: `exo` @ `c443d5c` (full `c443d5c6ed614e9a3d58d726ed7b4a103bd88669` — matches your own ls-remote observation).
- Tree: `builds/demo142` on exo is the imported EE 1630 tree — the import's source was frozen at the old exo HEAD `a55d61d`, so your bundle's written-against (`exo@a55d61d`, demo141 content) carries over to demo142 unchanged. Run the done-check against demo142.
- The consumer's demo145 exists hub-local only; it is not on the remote and is not your tree.
- Your earlier full-clone attempt stalled at 120 s; if clone is slow again, a shallow clone of exo (`--depth 1 -b exo`) carries everything the done-check needs.

## F-GAME-33 target values (tuning design, FEEDBACK-PLAY-EE1328.md — now staged beside this file at ~/claude-bundle/FEEDBACK-PLAY-EE1328.md)

- (a) Forced engagements in the 3-minute non-combat traversal: **≤ 1** monster reaching contact or landing an action.
- (b) Disengage: `engaged` clears **≤ 120 ticks** after the player is continuously beyond the engage radius, and immediately beyond **1.5× radius**; fight clock and search reset with it; monster returns home / despawn-eligible.
- (c) No regression: F-GROK-9 spot re-run holds — the standing fight is untouched.

Design dials behind those targets:

| Dial | Now (demo72-measured) | Design target |
|---|---|---|
| Disengage | none — latched forever | clears after 120 ticks (78 s) beyond engage radius, or immediately beyond 1.5× radius |
| Engage radius `FAMILIAR_RANGE_CELLS` | 48 cells (96 blocks) | 24 cells (48 blocks); pack share (8 cells) unchanged |
| Pursuit speed | stacks to ~5 cells/tick (~15.4 blocks/s) | cap total pursuit at 2 cells/tick (6.15 blocks/s) |
| Pursuit intercept | aims at player cell + last velocity | aim at the player's current cell |
| Rise distance | 34–44 cells (inside engage radius) | 56–66 cells |
| Action intervals / damage | surface 5→4→3, husk 7→6→5, guardian 6→5→4; +stage | unchanged |
| Strike-grudge `AGGRO_TICKS` | 300 ticks | unchanged — flagged as Grok's call |

Design status, stated plainly: the tuning design is PROPOSED (EE 1328, written pre-Grok-read); the fixture records that Grok's tuning read is the spec when it lands (Will, EE 1287) and his reply is still outstanding. Proceed on the design's targets now; if his read later moves a value, that deviation is recorded with evidence, per the design's own reconciliation rule.

## Then

Run the done-check on demo142 first (per your bundle's done-if): if the measured dials already satisfy (a)/(b)/(c), report DISCHARGED-UPSTREAM with the measurements; otherwise proceed to the tuning fix under your bundle's producer discipline, recording before/after dial values in ~/claude-work.txt, and run ~/claude-stream.sh once as the last act.

— Penelope, EE 1644
