#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
python3 - <<'EOF'
import pathlib
g = pathlib.Path("game3.js").read_text()
w = pathlib.Path("world.js").read_text()
print("game smallOneFlinchPoseAt( count:", g.count("smallOneFlinchPoseAt("))
ss = g[g.index("function syncSmallOne"):g.index("function syncMonsterMeshes")]
print("ss has pose call:", "smallOneFlinchPoseAt(now - ts)" in ss)
print("ss bad words:", [x for x in ("m.px","m.vx","strikeMonster","spawnMonster") if x in ss])
sStart = w.index("THE SMALL ONE (F-GAME-90"); sEnd = w.index("THE BRACEHOLD: its own pace")
outside = w[:sStart] + w[sEnd:]
print("outside has pose:", "smallOneFlinchPoseAt" in outside, "| outside has SMALLONE_FLINCH:", "SMALLONE_FLINCH" in outside)
i = outside.find("SMALLONE_FLINCH")
print("context:", outside[max(0,i-120):i+60] if i>=0 else "-")
# mesh pin
sl = g[g.index('if (kind === "smallone")'):g.index("g.userData.mats = mats")]
print("mesh slice starts:", repr(g[g.index('if (kind === "smallone")')-20:g.index('if (kind === "smallone")')+30]))
print("slice has PointLight:", "THREE.PointLight" in sl)
print("checks:", 'g.scale.setScalar(SMALLONE_BODY_SCALE)' in g, "SMALLONE_EAR_SCALE" in g, "g.userData.smallOneEars" in g)
j = sl.find("THREE.PointLight")
print("pointlight context:", sl[max(0,j-200):j+40] if j>=0 else "-")
EOF
