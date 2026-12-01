#!/bin/bash
set -u
echo "== host =="; hostname; date -u +%FT%TZ
echo "== ls-remote exo =="
git -C ~/nf-repo ls-remote origin exo 2>&1
echo "== ship worktree HEAD =="
git -C ~/nf-ship-ee1665 rev-parse HEAD 2>&1; git -C ~/nf-ship-ee1665 status --porcelain | head -20; echo "dirty-count: $(git -C ~/nf-ship-ee1665 status --porcelain | wc -l)"
echo "== demo157 free check =="
ls -d ~/nf*/builds/demo157 2>/dev/null || echo "demo157 absent in ~/nf*/builds"
find ~ -maxdepth 4 -type d -name demo157 2>/dev/null | head
echo "== manifest =="
python3 - <<'PY'
import json
m=json.load(open('/home/wbic16/nf-variants/manifest.json'))
print("keys",list(m.keys())); print("pins",len(m['pins']),[p['ee'] for p in m['pins']])
p=m['pins'][-1]; print(json.dumps(p,indent=1))
f=json.load(open('/home/wbic16/nf-variants/fragments.json'))
print("fragments keys",list(f.keys()),"pins",len(f['pins']),[x['ee'] for x in f['pins']])
PY
echo "== demo156 registry (ship wt) =="
python3 - <<'PY'
import json
r=json.load(open('/home/wbic16/nf-ship-ee1665/builds/demo156/variants-registry.json'))
print("keys",list(r.keys())); print("header fixture",r.get('fixture'),"pinnedAtEE",r.get('pinnedAtEE'),"currentAtPin",r.get('currentAtPin'),"archiveDir",r.get('archiveDir'))
print("criterion",r.get('criterion'))
print("pins",len(r['pins']),[p['ee'] for p in r['pins']])
PY
echo "== demo156 files =="
ls ~/nf-ship-ee1665/builds/demo156/ | head -40
echo "-- sizes/hashes --"
sha256sum ~/nf-ship-ee1665/builds/demo156/{index.html,page3.html,variants-registry.json,test3.mjs,game3.js} 2>&1
wc -c ~/nf-ship-ee1665/builds/demo156/{index.html,page3.html} 2>&1
echo "== NF_SHIP_EE demo156 =="
grep -o 'NF_SHIP_EE:[0-9]*' ~/nf-ship-ee1665/builds/demo156/game3.js | sort | uniq -c
grep -c 'NF_SHIP_EE' ~/nf-ship-ee1665/builds/demo156/index.html || true
grep -o 'NF_SHIP_EE:[0-9]*' ~/nf-ship-ee1665/builds/demo156/index.html | sort | uniq -c || true
echo "== test pin line =="
grep -n 'the registry pins the key-delta ships' ~/nf-ship-ee1665/builds/demo156/test3.mjs
echo "== build3.py head / asset refs =="
head -60 ~/nf-ship-ee1665/builds/demo156/build3.py
grep -n 'narration\|film\|assets/' ~/nf-ship-ee1665/builds/demo156/build3.py | head -30
echo "== snapshot/copy tooling search =="
ls ~/nf-variants/ ; find ~/nf-repo ~/nf-ship-ee1665 -maxdepth 2 -name '*copy*' -o -maxdepth 2 -name '*snapshot*' 2>/dev/null | grep -v '.git/' | head
ls ~/nf-ship-ee1665/builds/demo156/assets/ 2>/dev/null | head
echo "== page3 host block =="
python3 - <<'PY'
s=open('/home/wbic16/nf-ship-ee1665/builds/demo156/page3.html').read()
b=s.index('/* NF-VARIANT-HOST-BEGIN */'); e=s.index('/* NF-VARIANT-HOST-END */')
print("block chars",e-b); print(s[b:b+300]); print("..."); print(s[e-200:e+40])
import re
m=re.search(r'var PINS = (\[.*?\]);',s[b:e],re.S)
import json
pins=json.loads(m.group(1)); print("embedded pins",len(pins),[p['ee'] for p in pins]); print("first pin keys",list(pins[0].keys()))
PY
echo "== index.html narration/intro sanity =="
grep -c 'narration\|intro' ~/nf-ship-ee1665/builds/demo156/index.html || true
ls ~/nf-ship-ee1665/builds/demo156/assets/ | head -20
du -sh ~/nf-ship-ee1665/builds/demo156
