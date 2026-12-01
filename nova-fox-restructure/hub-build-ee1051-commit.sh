#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== fetch ==="; git fetch origin exo 2>&1 | tail -3
echo "HEAD=$(git rev-parse HEAD)"; echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
git status --porcelain | head
echo "=== demo21 edit intact check ==="; git diff --stat -- builds/demo21/cdp_test3.mjs
if [ "$(git rev-parse HEAD)" != "$(git rev-parse origin/exo)" ]; then
  echo "REBASE NEEDED - autostash demo21 by path"
  git stash push -- builds/demo21/cdp_test3.mjs || exit 4
  git rebase origin/exo || { echo REBASE_FAIL; git stash pop; exit 5; }
  git stash pop || echo "STASH_POP_ISSUE"
  git status --porcelain | head
fi
echo "=== final invariants before commit ==="
sha256sum builds/demo36/index.html; stat -c '%s' builds/demo36/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo36/index.html | sort | uniq -c
diff -rq builds/demo35 builds/demo36 || true
git add builds/demo36
git status --porcelain | head
git commit -m "demo36: Item #1 BUILD return (EE 1051) — console-probe realm premise repair; e2e GREEN 216/0" -m "Harness-only changes to builds/demo36/cdp_test3.mjs; index.html byte-identical to demo35 (sha256 0c6ebfa8841775581f78d5d3d83b76b7a9077656ca06cb6dfcff321c869eb86a, 5,075,105 bytes, NF_SHIP_EE:974 exactly once, no restamp). Private CDP port 9423.

Root cause of the last 3 failures (straight probe leash fold + slope probes x2), probe-proven hub-side (hub-probe-demo36-keys.mjs): while the in-game console is OPEN, its capture-phase keydown handler stopPropagation()s every keystroke (the typing-never-reaches-the-game discipline), so the harness's CDP keys never reach the game's bubble-phase keys listener — a 3 s CDP W hold moved the fox 13.17 blocks with the console closed, 0.00 with it open. Every cross-back inside the console section was therefore impotent: the veer crossing left the fox in Ashfall and the straight/slope legs ran there on Nova-measured stances (heightAt is a pure function of the realm seed, so a Nova flat is Ashfall-rugged — the straight probe missed laterally, walked past its ring to the 30-block leash and folded; the slope outcome flipped with the Ashfall ground at the Nova coordinates). The game probes were never broken: rift-straight crosses in 0.7 s from a measured stance in the measured realm.

Fixes: conCrossBack closes the console (Backquote) before crossToRealm and reopens it after, with new realm-premise checks after the veer and straight legs; measureTerrain's steep pick now requires every sampled step <= 1 block (monotonic alone admits a 3-block wall face the fox cannot climb — step-up is 1.02 — which was the slope stance variance within a realm); slope checks assert the crossed outcome with the probe's measured gates (rise >= 2.4, |dy| < 2.4) per the EE 992 veer precedent — defect-2's fix landed at EE 954 (feetY anchored to the ring's own ground). No assertion weakened, no game code changed.

Unit (hub-side): 333 passed, 0 failed, incl. all 22 idea: checks. E2E via Jenkins ONLY (job nova-fox-e2e-demo27, builders-token REST, no restarts/reloads/disk jobs/quiet-window waits): build #17 (round-1 code) 215 passed / 1 failed — the slope |dy| check failed on its own number parse (greedy [\\d.]+ swallowed the sentence-ending period; Number('1.01.') is NaN) while the probe itself reported PASS |dy| 1.01; build #18 (final code, strict number captures) 216 passed / 0 failed, SUCCESS, 335,953 ms, idea door 15/15, 0 page console errors. First fully green e2e on this lineage." 2>&1 | tail -3
echo "commit_exit=$?"
git log --oneline -2
echo "=== push ==="; git push origin exo 2>&1 | tail -3; echo "push_exit=$?"
echo "=== after ==="; git rev-parse HEAD; git status --porcelain | head
