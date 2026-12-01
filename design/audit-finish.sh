#!/bin/bash
# Finish: mirror audit + tracker into repo, BUILD-QUEUE rule, commit, push, verify.
set -eu
cd ~/nf-repo
EE=$(python3 -c "import time; print((int(time.time())-1795327200)//420+1)")
echo "EE=$EE"
git fetch origin exo
# only proceed if our three files are the only ones we stage; dev-loop dirt stays untouched
cp /tmp/FEATURE-AUDIT.md docs/FEATURE-AUDIT.md
cp /tmp/FEATURE-STATUS.md docs/FEATURE-STATUS.md
if ! grep -q "Feature status — Will's standard" BUILD-QUEUE.md; then
cat >> BUILD-QUEUE.md <<'EOF'

## Feature status — Will's standard (2026-11-26)

A feature is not done when it is built. Its status in `docs/FEATURE-STATUS.md`
advances only on live evidence: BUILT (tree + tests) → SHIPPED (markers in the
shipped file) → LIVE-PLAYABLE (the core interaction exercised against
https://fox.phext.io/ itself). Every ship event updates
`docs/FEATURE-STATUS.md` in the same commit series, naming the probe or check
that earned each grade. Grades: SHIPPED-LIVE-PLAYABLE /
SHIPPED-LIVE-UNVERIFIED / BUILT-NOT-SHIPPED / IN-FLIGHT / FAILED. A feature
whose live check fails is FAILED with the failure stated — silence is not a
grade.
EOF
fi
git add docs/FEATURE-AUDIT.md docs/FEATURE-STATUS.md BUILD-QUEUE.md
git status --porcelain
git commit -m "Feature audit + status tracker: Will's standard — features aren't done until they ship and are playable live (EE $EE)

Deep audit of all 17 delivered features against the live build (EE 974,
sha256 5fbe7106): 4 SHIPPED-LIVE-PLAYABLE, 6 SHIPPED-LIVE-UNVERIFIED,
6 BUILT-NOT-SHIPPED, 1 IN-FLIGHT, 0 FAILED. Live bytes hash-identical
to builds/demo20. Tracker at docs/FEATURE-STATUS.md; standing rule in
BUILD-QUEUE.md."
git push origin exo
echo "=== ls-remote verify ==="
git ls-remote origin refs/heads/exo
git rev-parse HEAD
