#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== FETCH ==="
git fetch origin exo 2>&1 | tail -3
echo "HEAD=$(git rev-parse HEAD)"
echo "origin/exo=$(git rev-parse origin/exo)"
git status --porcelain | head
echo "=== STAGE demo35 ONLY ==="
git add builds/demo35
git status --porcelain -- builds/demo35 | head -30
echo "staged_files=$(git diff --cached --name-only | wc -l)"
git diff --cached --name-only | grep -v '^builds/demo35/' && echo "WARNING: non-demo35 staged" || echo "only demo35 staged"
echo "=== COMMIT ==="
git commit -m "demo35: Item #1 BUILD return (EE 1041) — e2e harness fixes on the demo33 lineage; index.html byte-identical to demo33 (sha256 0c6ebfa8...), harness-only changes to cdp_test3.mjs: private port 9415, pulse walk in walkUntilRealm (EE 1038 #12 oscillation: crosses=3 standing-door return, crosses=103 slope ping-pong — a crossing deposits the fox 3.4 blocks from the far ring, armed, W held, and he walked back through before the realm poll released the key), slope tune bridge-door verification with fold+replay (EE 1038 #12: the slope tune opened a pocket link, far end (160.5,-92.1) in the failure detail), fox-vision cross-back premise repair (probe-proven: the touch section's Ashfall flip is realm-wide, a flipped fox teleported to floor height is deposited at y=0 under the world and walks under the ring, dy ~ -16 vs the 2.4 gate; restore Ashfall's down through the game's own gravityReadback chart path — the gravity section's Nova idiom — then the arrival-pad stance + verified bridge door), idea-flush backlog-measured sliding window (EE 1038 #12: 460 log inserts landed and the idea insert still had not — the loop now measures the persisted outbox backlog and polls across that many 115/min budget windows, assertion untouched); unit 333/0; Jenkins nova-fox-e2e-demo27 builds #13 207/7, #14 207/7, #15 (final code) 211 passed / 3 failed, idea door 15/15, fox vision green, portal trio green, 0 console errors — remaining 3 by name, all console game-probes: straight probe (rift folded on leash, closest 2.166) and slope probes x2 (the probe's own report CROSSED this run, PASS |dy| 2.01, while the harness checks assert its stale height-gate-unmet premise from when defect 2 was live; the probe outcome is stance-variant across runs — NOT met in #13/#14 — so no stable premise flip exists; game-probe internal walks are not harness-fixable)" 2>&1 | tail -3
echo "=== PUSH ==="
git push origin HEAD:exo 2>&1 | tail -5; echo "push_exit=$?"
git status --porcelain | head
git log --oneline -2
