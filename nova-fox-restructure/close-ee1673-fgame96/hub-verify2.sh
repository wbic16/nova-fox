#!/bin/bash
set +e
cd ~/nf-repo || exit 1
STAMP=a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4
git show ${STAMP}:builds/demo141/test3.mjs > /tmp/c1673_test3.mjs
git show origin/exo:builds/demo156/test3.mjs > /tmp/c1673_cur_test3.mjs
echo "=== demo141 test3 lines 9140-9350 ==="
sed -n '9140,9350p' /tmp/c1673_test3.mjs | cat -n
echo "=== python analysis demo141 ==="
python3 - <<'PY'
import re
for label,path in [("demo141","/tmp/c1673_test3.mjs"),("demo156","/tmp/c1673_cur_test3.mjs")]:
    text=open(path, errors="replace").read()
    lines=text.splitlines()
    # find F-GAME-96 block start
    idx=[i for i,l in enumerate(lines) if "F-GAME-96" in l]
    print(label, "F96 line idx (0-based):", idx)
    # all check names in file: try multiple patterns
    pats={
      'check("': re.findall(r'check\(\s*"([^"]+)', text),
      "check('": re.findall(r"check\(\s*'([^']+)", text),
      'check(`': re.findall(r'check\(\s*`([^`]+)', text),
    }
    for k,v in pats.items(): print(label, k, len(v))
    allnames=pats['check("']+pats["check('"]+pats['check(`']
    print(label, "total distinct check names parsed:", len(allnames))
    # checks after the F96 comment block start, until next F-GAME- header or 250 lines
    if idx:
        start=idx[0]
        block="\n".join(lines[start:start+400])
        bnames=re.findall(r'check\(\s*["\'`]([^"\'`]+)', block)
        print(label, "check names in 400 lines after first F96 line:", len(bnames))
        for n in bnames: print("BLOCKCHECK:", n)
        # also print raw check lines in block
        for i,l in enumerate(lines[start:start+400]):
            if "check(" in l: print(f"RAWCHECK {start+i+1}:", l.strip()[:300])
PY
