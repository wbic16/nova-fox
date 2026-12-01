#!/bin/bash
set -u
B=/tmp/b1679-broken
rm -rf "$B"; mkdir -p "$B/tree" "$B/archive"
cp ~/nf-variants/manifest.json "$B/archive/manifest.json"
cp ~/nf-variants/fragments.json "$B/archive/fragments.json"
cp ~/nf-build-ee1679/builds/demo157/{variants-registry.json,page3.html,game3.js,regen-variants.py} "$B/tree/"
SCRIPT="$B/tree/regen-variants.py"
run() { python3 "$SCRIPT" --manifest "$B/archive/manifest.json" --fragments "$B/archive/fragments.json" --tree "$B/tree" "$@" 2>&1; echo "exit=$?"; }
echo "== sanity: verify-only on the intact broken-copy base (expect OK) =="
run --verify-only
echo "== DEMO A: manifest pin missing from a surface (1659 removed from fragments copy) =="
python3 - <<'PY'
import json
p='/tmp/b1679-broken/archive/fragments.json'
d=json.load(open(p)); d['pins']=[x for x in d['pins'] if x['ee']!='1659']
json.dump(d, open(p,'w'), indent=1)
print("removed 1659 from fragments copy; pins now", len(d['pins']))
PY
run --verify-only
cp ~/nf-variants/fragments.json "$B/archive/fragments.json"
echo "== DEMO B: field drift (one hash character flipped in registry copy) =="
python3 - <<'PY'
import json
p='/tmp/b1679-broken/tree/variants-registry.json'
d=json.load(open(p)); h=d['pins'][0]['fullSha256']
d['pins'][0]['fullSha256']=('0' if h[0]!='0' else '1')+h[1:]
json.dump(d, open(p,'w'), indent=1, ensure_ascii=False)
print("flipped first char of pins[0].fullSha256 (ee", d['pins'][0]['ee']+")")
PY
run --verify-only
cp ~/nf-build-ee1679/builds/demo157/variants-registry.json "$B/tree/variants-registry.json"
echo "== DEMO C: pin ee == carrying build stamp (game3.js copy stamped 1659; regen mode must refuse) =="
sed -i 's/NF_SHIP_EE:1665/NF_SHIP_EE:1659/' "$B/tree/game3.js"
grep -o 'NF_SHIP_EE:[0-9]*' "$B/tree/game3.js" | head -1
run
echo "== real archive + real tree untouched by demos? =="
sha256sum ~/nf-variants/fragments.json ~/nf-variants/manifest.json ~/nf-build-ee1679/builds/demo157/{variants-registry.json,page3.html,game3.js}
rm -rf "$B"; echo "broken copy removed"
