#!/bin/bash
set -u
cd ~/nf-build-ee1679/builds/demo157
echo "== lite.html before --lite build =="; sha256sum lite.html index.html
echo "== build3.py --lite =="
python3 build3.py --lite 2>&1 | tail -8; echo "build exit: ${PIPESTATUS[0]}"
echo "== after =="; sha256sum lite.html index.html; wc -c index.html lite.html
ls assets/1665/ | head -8; ls assets/1665/ | wc -l
python3 - <<'PY'
import re, json
new=open('index.html',encoding='utf-8').read()
print("token:", re.findall(r'NF_SHIP_EE:\d+', new), "| host blocks:", new.count('NF-VARIANT-HOST-BEGIN'), "| narration URIs:", new.count('data:audio'))
b=new.index('/* NF-VARIANT-HOST-BEGIN */'); e=new.index('/* NF-VARIANT-HOST-END */')
pins=json.loads(re.search(r'var PINS = (\[.*?\]);', new[b:e], re.S).group(1))
print("built pins:", len(pins), pins[0]['ee'], pins[0]['name'], pins[0]['route'])
PY
