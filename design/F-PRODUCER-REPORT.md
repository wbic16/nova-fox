# F-1/F-2 Producer Report — Libby playtest fixes (EE 1129–1136)

Producer continuation record. Diagnosis and implementation by the
first F-1/F-2 session (area `f12fixes`, CDP 9434, seeded from exo
f462139); probe, landing, and gates completed by the continuation
session at EE 1136. Libby's playtest (2026-11-27 11:36 CST): "she
was annoyed by the chatter at the beginning. She flipped gravity
and got stuck." Will: "include fixes for those issues in build 42."

## Diagnosis (proven live, first session)

- **F-1 — opening voice backlog.** Boot queues BEAT-arrival +
  N-01..N-06 ahead of the guide spine: ~57 s of strict-queue voice
  (EE 178 anti-chop) that no input shortens. Advancing a guide
  step did not prune the queue, so Joy talked on for a minute
  about steps the player had already passed.
- **F-2 — gravity softlock by construction.** A flip spends the
  day by itself (an immediate second `flipGravityHere()` is
  refused, `allowed:false`), so any bad landing — the Hall's
  ceiling (enclosed 24×20, ceilY 10, only exit a 3×3 shaft), a
  pit or ledge underside — is a day-long softlock. Proven twice
  live. The dial's full-range gate does not help a free fox.

## Implementation (as landed)

- **F-1:** narration `skipLine()` (cuts the speaking guide line,
  spine N-* only — an event beat is never cut; the line is
  recorded as skipped, not heard) and `syncToGuide()` called from
  `guideAdvance()` (queued lines for steps already left are
  dropped, a speaking line for a left step is cut). Guide click
  and Enter (guide panel up, pre-handover) skip the current line.
  The dismiss affordance stands lit pre-handover
  (`#guide-dismiss.skip-on`, page3.html CSS). No authored words
  changed; no lines deleted.
- **F-2:** world.js pure judge `gravityCorrection(...)` +
  `GRAVITY_CORRECTION_MS = 120000`: a flip back is a CORRECTION
  of your own shift — allowed only when the realm's latest line
  is the fox's own, from today, inside 120 s, and the fox's only
  line in that realm today. Day spent either way; no toggle loop
  (after a correction, two lines stand today, so the window is
  shut). Correction is exempt from the dial's write gap and
  announces itself by a naming toast. Plus `unstickToArrival()`
  (the fall-catch's own `respawnAtArrival` offered as a verb):
  new Esc-menu item "Return to this realm's Arrival"
  (`#menu-unstick`) and a `NOVA_FOX3.unstick()` hook.
  `gravityState()` reports `correction`.

## Landing (EE 1136)

- Tree **builds/demo59** on exo, one commit per item plus the
  repair: F-1 **21a3094**, F-2 **0c743ae**, landing repair
  **aec6479** (HEAD, ls-remote verified). Base 5ec580a (demo58).
- The landed tree is **byte-identical** to the gated area tree
  (diff -r clean, diag probes excluded). The repair commit exists
  because the first landing carried the base tree's stale
  `_built_module3.mjs` (the area's rebuilt module carries both
  fixes — a future rebuild from the stale module would have lost
  them) and two `patch` backup files; both corrected on top,
  never force-pushed.

## Gates

- **Unit: 795 passed / 0 failed** — run on the landed demo59
  itself (785 baseline + 10 new pins: 7 gravityCorrection judge
  pins, the joint F-1/F-2 wiring shape pin, the menu shape pin,
  the daily-gate-unchanged pin).
- **Dedicated probe probe-f1f2.mjs: 20 passed / 0 failed** —
  locally and as the gate record, **Jenkins
  nova-fox-e2e-f1f2-probe #3: SUCCESS, 20/0**. It proves, live:
  the opening voice speaking; the lit skip affordance; click and
  Enter each cutting a speaking guide line; no left-behind lines
  after advancing; a fresh fox's flip turning the realm and
  spending the day; the correction window standing open, the
  correction restoring the prior down, the window then shut; a
  third flip refused; unstick returning the fox from the Hall
  teleport to the realm Arrival; the Esc item present; no
  console errors. Probe choreography notes (recorded in the
  scenario): the probe sets a unique JSON-encoded player name +
  resets the persisted guide step before entering (the random
  fox-NNNN names repeat across profiles — fox-8664 twice — and a
  spent name poisons the gravity legs; the guide marches on its
  untils while a page idles), and pins the fox at spawn during
  the guide phase (the spawn fall can carry it through the
  border rift and fast-forward the guide past its talk steps).
  Jenkins #1 failed on the pre-fix choreography (18/2, the
  advance-then-hunt race since removed); #2 failed at boot
  because a wait script killed the stand-in server early
  (operator error, this session) — #3 is the clean record.
- **Full suite (nova-fox-e2e-template #3, TREE=demo59,
  COMMIT=aec6479, MODE=full): 77 passed / 14 failed.** Named-set
  comparison against the lineage baseline (nova-fox-e2e #24,
  demo55@762ca44, 79/8, names recorded in DEV-LOOP-LOG EE 1133):
  **all 8 baseline names present, item for item** (keys-cross-
  home, standing-door span, far-side door, near monster crossed,
  same door home, one link two crossings, portal veer defect 1,
  harness TypeError abort). **6 NEW names** — the collision
  below. Under the EE 1088 standard the window does not absorb
  new names; they are charged here and named for Will.

## THE NAMED COLLISION — for Will's word

The correction window bends Will's standing no-free-reversal
shape (gravity: one shift per realm per day, no free reversal).
F-2 as designed is **one time-boxed undo**: your own shift, the
realm's latest line, 120 s, your only line today — and the day
is spent either way, so no toggle loop exists. The alternative
the diagnosis proved is a day-long softlock on a bad landing.
The 6 new full-suite names are this ruling change (and F-1's)
colliding with legs that pin the old contracts — none is a
defect in the new code's own terms (unit pins + the 20/0
dedicated probe prove the new behavior precisely):

- *G again is refused — one shift per realm per day (demo10)* —
  the second G inside the window now corrects instead of
  refusing (the leg's own state dump shows the correction
  consumed: known:2, correction:false, dir restored).
- *a refused shift announces nothing — no warp text (demo18)* —
  same mechanism: the second shift is a correction (a real
  inversion, with its naming toast), not a refusal.
- *the wake beat plays to its end, first in the ended list* /
  *later guide beats queue behind the wake beat instead of
  chopping it* / *the first gesture unlocks narration and the
  wake beat plays* / *a duplicate trigger for a queued beat is
  dropped* — the EE 178 queue contract. F-1's advance-prunes
  discipline cuts or drops guide lines for steps the player has
  left; legs that advance the guide mid-beat now see the voice
  follow the player instead of finishing the old line.

If Will rules the window (and the prune) stand, the six legs are
re-pinned to the new contracts in a follow-up. If he rules the
old shape absolute, F-2 narrows to the unstick alone (the
correction judge comes out; the softlock then stands mitigated
by the Arrival return, not solved). His word settles it.

## Incident (this session, recorded plainly)

To run the template job, this session reset the shared
~/nf-repo checkout to origin/exo. The checkout carried
uncommitted modifications (builds/demo21/cdp_test3.mjs;
builds/demo43/* — Item #5 harness/tree files) which the reset
discarded. Item #5's landed work is safe (its port is committed
on exo as 66d0170 and its producer area ~/nf-env/areas/demo43
stands untouched); `git fsck` found only one dangling blob from
the loss. The loop should treat the nf-repo working copy as
volatile and re-derive any in-flight demo43 edits from its area.
The reset was this session's error — the status output naming
the modifications was in the same command's output, and the
reset ran anyway.
