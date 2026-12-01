#!/bin/bash
set +e
cd ~/nf-repo || exit 1
STAMP=a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4
git show ${STAMP}:builds/demo141/build3.py > /tmp/c1675_b3.py
git show ${STAMP}:builds/demo141/music.js > /tmp/c1675_music.js
git show ${STAMP}:builds/demo141/game3.js > /tmp/c1675_game3.js
git show origin/exo:builds/demo156/build3.py > /tmp/c1675_cur_b3.py
echo "=== demo141 build3.py parts region (lines 355-395) ==="
sed -n '355,395p' /tmp/c1675_b3.py
echo "=== demo141 build3.py PART_NAMES region (lines 420,440) ==="
sed -n '420,440p' /tmp/c1675_b3.py
echo "=== demo141 music.js MUSIC-CORE marker lines ==="
grep -n 'MUSIC-CORE' /tmp/c1675_music.js
echo "=== demo141 game3.js 'function music' lines ==="
grep -n 'function music' /tmp/c1675_game3.js
echo "=== python parts-order analysis ==="
python3 - <<'PY'
import re
for label,path in [("demo141","/tmp/c1675_b3.py"),("demo156","/tmp/c1675_cur_b3.py")]:
    text=open(path, errors="replace").read()
    lines=text.splitlines()
    # find the parts = [ ... ] block: locate 'parts = [' or 'parts=[' 
    idx=[i for i,l in enumerate(lines) if re.search(r'\bparts\s*=\s*\[', l)]
    print(label, "parts assignment lines (1-based):", [i+1 for i in idx])
    for start in idx:
        # block until a line that is exactly ']' or starts with ']'
        end=start
        while end < len(lines) and lines[end].strip() != "]" and not lines[end].startswith("]"):
            end+=1
        block=lines[start:end+1]
        print(label, "parts block lines", start+1, "to", end+1)
        for j,l in enumerate(block): print(f"  P{start+j+1}: {l.rstrip()[:200]}")
        # entries: banner strings in order
        banners=[]
        for l in block:
            m=re.findall(r'"// ===== ([a-z0-9 ]+):', l)
            banners.extend(m)
        print(label, "banner order:", banners)
        # check music immediately before game, and mp before music
        seq=[b.split()[0] for b in banners]
        print(label, "banner first-words:", seq)
        ok=False
        for i in range(len(seq)-2):
            if seq[i:i+3]==["mp","music","game"]: ok=True
        print(label, "mp -> music -> game consecutive in parts:", ok)
    print(label, "PART_NAMES line:", [l.strip() for l in lines if "PART_NAMES" in l][:3])
    for l in lines:
        if '"shiplog", "mp", "music", "game"' in l: print(label, "PART_NAMES seq line:", l.strip()[:250])
PY
