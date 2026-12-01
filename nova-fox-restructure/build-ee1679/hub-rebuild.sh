#!/bin/bash
set -u
cd ~/nf-build-ee1679/builds/demo157
echo "== pre-build index (copied from demo156) =="
sha256sum index.html; wc -c index.html
echo "== build3.py (no --lite) =="
python3 build3.py 2>&1 | tail -15; echo "build exit: ${PIPESTATUS[0]}"
echo "== post-build index =="
sha256sum index.html; wc -c index.html
echo "== demo156 index for comparison =="
sha256sum ~/nf-ship-ee1665/builds/demo156/index.html; wc -c ~/nf-ship-ee1665/builds/demo156/index.html
echo "== degradation checks =="
python3 - <<'PY'
import re, json
new=open('index.html',encoding='utf-8').read()
old=open('/home/wbic16/nf-ship-ee1665/builds/demo156/index.html',encoding='utf-8').read()
for label,s in (("demo157",new),("demo156",old)):
    print(label,"bytes(chars)",len(s),
          "| NF-VARIANT-HOST blocks:",s.count('NF-VARIANT-HOST-BEGIN'),
          "| NF_SHIP_EE:<digits> tokens:",re.findall(r'NF_SHIP_EE:\d+',s),
          "| narration data URIs:",s.count('data:audio'),
          "| NARRATION_AUDIO present:", 'NARRATION_AUDIO' in s,
          "| intro marker present:", 'intro' in s.lower())
b=new.index('/* NF-VARIANT-HOST-BEGIN */'); e=new.index('/* NF-VARIANT-HOST-END */')
m=re.search(r'var PINS = (\[.*?\]);', new[b:e], re.S)
pins=json.loads(m.group(1))
print("built embedded pins:", len(pins), [p['ee'] for p in pins])
print("first pin:", pins[0]['name'], "|", pins[0]['delta'][:60], "| route:", pins[0]['route'])
reg=json.load(open('variants-registry.json'))
proj=[{"ee":p["ee"],"name":p["name"],"delta":p["delta"],"route":p["loadRoute"],"slotIndexSha256":p["slotIndexSha256"],"fullSha256":p["fullSha256"],"phextSha256":p["phextSha256"]} for p in reg["pins"]]
print("built embedded == registry projection:", json.dumps(pins)==json.dumps(proj))
print("size delta vs demo156:", len(new)-len(old), "chars")
PY
echo "== git status after build =="
git -C ~/nf-build-ee1679 status --porcelain | head
ls assets/
