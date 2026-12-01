#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
echo "=== fetch ==="
git fetch origin
echo "HEAD before: $(git rev-parse HEAD)"
echo "origin/exo:  $(git rev-parse origin/exo)"
git log --oneline -3
echo "--- status ---"
git status --porcelain
echo "=== stage demo23 only ==="
git add builds/demo23
git status --porcelain -- builds/demo23 | head -n 25
echo "staged files: $(git diff --cached --name-only | wc -l)"
git diff --cached --name-only | grep -v '^builds/demo23/' && echo "ERROR: non-demo23 file staged" && exit 4 || true
git commit -m "demo23: telling door (Item #1) rebased onto the EE 974 lineage — ideas at registry coordinate 1.1.1/1.1.7/1.1.1

Fresh tree copied from builds/demo20 (EE 974 merged build, staged;
never edited). Ported from demo21: ideas.js (coordinate-free),
game3.js idea code (BACKEND.ideaCoord 1.1.7, ideaRows read-back,
nova-phox-idea-outbox flushed inside backendFlush under the shared
insertBudget, token-gated, 401 keeps queue, 429 retry, submit
cooldown, ideaState/ideaSubmit/ideaToggle/doorPos/doorAimed handles,
telling door scenery at blocks (13,10), renderIdeas at the flush
tail), page3.html #ideas hudpanel / #doorline / help / board
leave-an-idea button; build3.py inlines ideas.js like forms.js.
gravityCoord 1.1.5 and formCoord 1.1.6 kept exactly as demo20;
demo21's stale formCoord 1.1.5 NOT carried. Rulings untouched:
Lance dormant, token (n)/(o) draft, \$6 Gumroad only, no tier gating.
Player text via textContent only.

Tests ported: test3.mjs +22 idea: checks (unit 333 passed, 0 failed
hub-side); cdp_test3.mjs +15 idea-door checks with every idea pin
re-pinned 1.1.6 -> 1.1.7 (7 pins), plus the hub-portability the
EE 974 harness lacked (NF_CHROME/NF_URL/NF_PORT/NF_POLICY, private
port 9377, send() timeout + close/error hardening from demo21) and
demo21 round-B items demo20 lacked (viewport pin 1280x800,
walkThroughRift 12s, mouse triangle mid-edge start + pointer-lock
exit, form-animation polling, idea-flush polling with
coordinate-isolated assertions). Round-B touch worldPoint/mid-edge
NOT applied: demo20's harness already probes world points and
anchors its touch triangle on them (superseded). Index assembled
by splice per build3.py's pattern (hub lacks narration/film source
assets, EE 969 caution): demo20's built module with only the
ideas.js part inserted and the game part replaced — narration and
intro-film spans byte-identical, NF_SHIP_EE:974 unchanged, exactly
once. Builder's focused idea-door probe hub-side: 16/16.
Full e2e verdict belongs to the TEST stage."
echo "HEAD after commit: $(git rev-parse HEAD)"
echo "=== push ==="
git push origin exo 2>&1
echo "push exit: $?"
git rev-list --left-right --count HEAD...origin/exo
git status --porcelain
echo "=== DONE ==="
