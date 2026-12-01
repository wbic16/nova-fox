#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
python3 - << 'PYEOF'
p = "test3.mjs"
src = open(p, encoding="utf-8").read()
def rep(old, new, label):
    global src
    assert src.count(old) == 1, f"{label}: {src.count(old)}x"
    src = src.replace(old, new)
# The collect harness's seam grows by the two names collectMeet now
# legitimately calls (the profile is the real one; sfx is a stub —
# the harness judges posts and beats, not sound).
rep('"collectBoardLine", "collectBookLines",',
    '"collectBoardLine", "collectBookLines", "meetProfile", "sfx",', "harness params")
rep('collectRequestBody, applyCollectAnswer, queueCollect, nearestMeeting, collectFnv1a64,\n      collectBoardLine, collectBookLines);',
    'collectRequestBody, applyCollectAnswer, queueCollect, nearestMeeting, collectFnv1a64,\n      collectBoardLine, collectBookLines, meetProfile, { meet() {} });', "harness args")
# Re-pins: the parts list and the game-part line grew by design.
rep("build.includes('\"shiplog\", \"mp\", \"music\", \"game\"')",
    "build.includes('\"shiplog\", \"mp\", \"music\", \"audiofx\", \"game\"')", "mp pin")
rep("mwBuild.includes('music_js + read(\"game3.js\")')",
    "mwBuild.includes('music_js + char_js + read(\"game3.js\")')", "MW-1 pin")
open(p, "w", encoding="utf-8").write(src)
print("harness + pins updated")
PYEOF
node test3.mjs > /tmp/unit146.log 2>&1
echo "unit exit: $?"
tail -4 /tmp/unit146.log
grep '^FAIL' /tmp/unit146.log | head -20
