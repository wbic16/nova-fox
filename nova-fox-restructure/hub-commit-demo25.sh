#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
echo "=== fetch ==="
git fetch origin
echo "HEAD before: $(git rev-parse HEAD)"
echo "origin/exo:  $(git rev-parse origin/exo)"
git log --oneline -3
echo "--- status (all) ---"
git status --porcelain | head -n 20
echo "--- demo25 diff vs demo23 (files) ---"
diff -rq builds/demo23 builds/demo25 || true
echo "=== stage demo25 only ==="
git add builds/demo25
echo "staged files: $(git diff --cached --name-only | wc -l)"
git diff --cached --name-only | grep -v '^builds/demo25/' && echo "ERROR: non-demo25 file staged" && exit 4 || true
git commit -m "demo25: Item #1 BUILD return — e2e harness completion fixes (EE 980 diagnoses)

Fresh tree copied from builds/demo23 (EE 974 lineage, ideas at
1.1.1/1.1.7/1.1.1); demo23 never edited, demo20 staged/never
edited. HARNESS ONLY (builds/demo25/cdp_test3.mjs) — no game code
changed, no rebuild: index.html byte-identical to demo23
(sha256 0c6ebfa8..., 5,075,105 B, NF_SHIP_EE:974 exactly once).

(a) Harness abort fixed: faceTheRing dereferenced state.rift.x
unguarded — after a failed crossing walk the rift folds, the
eval threw 'Cannot read properties of null (reading x)', and
the suite's single top-level try ended the EE 980 TEST run at
83 checks with zero idea-door checks run. faceTheRing, the
carryIds spawn eval and the slope feetY read are now
null-guarded: legs fail by name, the run completes.
(b) Crossing walks are poll-driven, not fixed 12 s holds
(dt-clamped game clock = slow motion under hub SwiftShader):
new walkUntilRealm/crossToRealm (face ring, walk until the
realm flips, re-face and walk back, 90 s cap) for the
gesture-home, standing-door and slope legs; walkVeer for the
veer leg (one straight veered pass, logs closest approach).
Assertions unchanged — same realm/link/crosses conditions.
(c) Veer (defect 1): the live riftStep already triggers on
the full visible disc (dist2 < disc^2, EE 954); the console's
NF_TRIGGER2=1.25 is a stale constant. With pace-proof walking
the veer leg PASSES, and the in-game veer probe now crosses
too (closest approach 1.832 vs disc 1.467) — its
expected-FAIL harness check is stale against this build.

Private CDP port 9385 (9377 is demo23's). Unit hub-side:
333 passed, 0 failed (22 idea). E2E via ranch Jenkins only
(Will, 2026-11-26 18:16 — no direct e2e): job
nova-fox-e2e-demo25 build #2, built-in node, Playwright
Chromium 159.0.8154.6: 192 passed, 22 failed, 522 s — the
first FULL completion on this lineage (all sections ran;
idea-door 15/15 in-suite; no page console errors). NOT GREEN:
crossing cascade persists on tune-opened home links (6) —
90 s of faced poll-walking failed both directions while
standing-link returns passed, so it is NOT pace; mechanism
unproven (next BUILD: log portalState target/pos in the
check detail); slope defect-2 crossing (1); economy purse
pair (2, probable run-duration cascade); touch cluster (7,
section's own crossing failed first — same family as
demo20's 134/25); console cluster (4: 'EE 950' expectation
stale vs this lineage's 974 stamp, veer-probe expected-FAIL
stale, straight-probe leash fold, slope probe NOT RUN from
cascade-displaced terrain search). No assertion weakened.
demo24 was already an active tree on the hub (menu work,
18:11 CST) — demo25 is the next free tree, deviation
recorded in DEV-LOOP-LOG."
echo "HEAD after commit: $(git rev-parse HEAD)"
echo "=== push ==="
git push origin exo 2>&1
echo "push exit: $?"
git rev-list --left-right --count HEAD...origin/exo
echo "--- status after ---"
git status --porcelain | head -n 10
echo "=== DONE ==="
