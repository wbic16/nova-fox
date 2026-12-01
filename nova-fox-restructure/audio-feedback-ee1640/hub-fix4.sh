#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
python3 - << 'PYEOF'
p = "game3.js"
src = open(p, encoding="utf-8").read()
def rep(old, new, label):
    global src
    assert src.count(old) == 1, f"{label}: {src.count(old)}x"
    src = src.replace(old, new)
rep("""  meet(semiA, semiB, first) {""",
"""  meet(semiA, semiB, first) {
    if (!this.ctx || this.muted) return;
    this.stats.meets = (this.stats.meets || 0) + 1;""", "meet counter")
rep("""  panel(open) {""",
"""  panel(open) {
    if (!this.ctx || this.muted) return;
    this.stats.panels = (this.stats.panels || 0) + 1;""", "panel counter")
open(p, "w", encoding="utf-8").write(src)
print("counters added")
PYEOF
python3 build3.py --lite > /tmp/build146.log 2>&1
echo "build exit: $?"
node test3.mjs > /tmp/unit146.log 2>&1
echo "unit exit: $?"
tail -2 /tmp/unit146.log
echo '--- baseline demo142 (build + unit, for the MR before/after) ---'
cd ~/nf-cadence-wt/builds/demo142 || exit 11
python3 build3.py --lite > /tmp/build142.log 2>&1
echo "baseline build exit: $?"
node test3.mjs > /tmp/unit142.log 2>&1
echo "baseline unit exit: $?"
tail -2 /tmp/unit142.log
cd ~/nf-audio-wt || exit 12
git status --short | head -30
