#!/bin/bash
set -u
cd ~/nf-repo || exit 1
echo "=== test3 conflict region ==="
awk '/^<<<<<<</{f=1} f{print NR": "$0} /^>>>>>>>/{c++; if(c>=1 && f) {f=0}}' ~/nf-a2-skysso/builds/demo69/test3.mjs | head -n 250
echo "=== build3 phext assembly refs ==="
git show 6931bc2:builds/demo68/build3.py | grep -n "phext\|scroll\|SCROLL\|\\\\x" | head -n 80
echo "=== source sizes/hashes per version vs manifest scroll entries ==="
python3 - <<'PY'
import subprocess, hashlib, json
def show(rev,path):
    return subprocess.check_output(["git","show",f"{rev}:{path}"])
for rev,dir_ in [("6931bc2","builds/demo68"),("c166396","builds/demo69"),("74bc378","builds/demo69")]:
    man=json.loads(show(rev,f"{dir_}/assets/1207/manifest.json"))
    entries={}
    pkg=man["package"]
    for coord,v in pkg["scrolls"].items(): entries[coord]=(v["bytes"],v["sha256"])
    print(f"--- {rev} moduleSha256={pkg['moduleSha256']}")
    for name in ["world.js","game3.js","economy.js","page3.html","index.html","lite.html","_built_module3.mjs","solver.js","banter.js","scheme.js","speedrun.js"]:
        try: data=show(rev,f"{dir_}/{name}")
        except Exception: continue
        h=hashlib.sha256(data).hexdigest()
        match=[c for c,(b,s) in entries.items() if s==h]
        print(f"  {name}: bytes={len(data)} sha={h[:12]} scroll-match={match} moduleMatch={h==pkg['moduleSha256']}")
PY
