#!/bin/bash
set +e
cd ~/nf-repo || exit 1
STAMP=a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4
git show ${STAMP}:builds/demo141/test3.mjs > /tmp/c1674_test3.mjs
git show origin/exo:builds/demo156/test3.mjs > /tmp/c1674_cur_test3.mjs
git show ${STAMP}:builds/demo141/game3.js > /tmp/c1674_game3.js
git show origin/exo:builds/demo156/game3.js > /tmp/c1674_cur_game3.js
echo "=== demo141 test3 F97 header region 13615-13950 ==="
sed -n '13615,13950p' /tmp/c1674_test3.mjs
echo "=== python F97 block analysis ==="
python3 - <<'PY'
import re
for label,path,gpath in [("demo141","/tmp/c1674_test3.mjs","/tmp/c1674_game3.js"),("demo156","/tmp/c1674_cur_test3.mjs","/tmp/c1674_cur_game3.js")]:
    text=open(path, errors="replace").read()
    lines=text.splitlines()
    # header is the // --- F-GAME-97 line
    starts=[i for i,l in enumerate(lines) if l.strip().startswith("// --- F-GAME-97")]
    print(label, "header starts 1-based:", [s+1 for s in starts])
    if not starts: continue
    start=starts[0]
    # block extends 700 lines or until next // --- F-GAME- (different) header
    end=min(len(lines), start+700)
    for j in range(start+1, end):
        if re.match(r'\s*// --- F-GAME-\d+', lines[j]) and "F-GAME-97" not in lines[j]:
            end=j; break
    block_lines=lines[start:end]
    print(label, "block window:", start+1, "to", end, "width", end-start)
    # Extract check names with full multi-line handling: join block, find check("...") possibly spanning? names are single-line in this codebase except apostrophes truncated earlier; use RAWCHECK lines instead
    raw=[]
    for i,l in enumerate(block_lines):
        if "check(" in l:
            raw.append((start+i+1, l.strip()))
    print(label, "RAWCHECK count in block:", len(raw))
    for ln,l in raw: print(f"RAWCHECK {ln}:", l[:500])
    # Also try regex on joined text allowing apostrophes inside double-quoted names: check("...") where ... may contain escaped? Use pattern check\("((?:[^"\\]|\\.)*)"
    joined="\n".join(block_lines)
    names=re.findall(r'check\(\s*"((?:[^"\\]|\\.)*)"', joined)
    print(label, "parsed double-quoted check names in block:", len(names))
    for n in names: print("BLOCKCHECK:", n)
    glines=open(gpath, errors="replace").read().splitlines()
    tilt=[i+1 for i,l in enumerate(glines) if "mesh.rotation.z = sfPose.tilt" in l]
    lean=[i+1 for i,l in enumerate(glines) if "mesh.rotation.z -= stance97.leanRad" in l]
    print(label, "tilt_lines:", tilt, "lean_lines:", lean, "tilt_before_lean:", bool(tilt and lean and tilt[0]<lean[0]))
PY
