#!/bin/bash
set +e
echo "=== HOST / DATE ==="
hostname; date -u; date +%s
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
STAMP=2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2
for p in page3.html game3.js test3.mjs variants-registry.json; do
  safe=$(echo "$p" | tr '.' '_')
  git show ${STAMP}:builds/demo154/$p > /tmp/close1670_$safe 2>/dev/null; echo "$p bytes:$(wc -c < /tmp/close1670_$safe)"
done
echo "=== REGISTRY normalized pairs ==="
python3 - <<'PY'
import json
d=json.load(open("/tmp/close1670_variants-registry_json"))
pins=d["pins"]
found=[(int(e["ee"]), e["tree"]) for e in pins]
expected=[(1405,"demo80"),(1458,"demo91"),(1562,"demo107"),(1578,"demo111"),(1581,"demo114"),(1598,"demo124"),(1603,"demo126"),(1616,"demo131"),(1621,"demo135"),(1630,"demo141")]
print("pins_count:", len(pins))
print("found_pairs_normalized:", found)
print("registry_order_newest_first:", found==list(reversed(expected)))
print("pairs_match_expected_as_set:", set(found)==set(expected))
print("all_pins_have_loadRoute_variants_ee:", all(e.get("loadRoute")==f"variants/{e['ee']}/index.html" for e in pins))
print("fixture_field:", d.get("fixture"))
PY
echo "=== page3.html variant-host markers ==="
for pat in "NF-VARIANT-HOST-BEGIN" "NF-VARIANT-HOST-END" "NF_VARIANT_HOST" "nfhost:" "nfhost" "variant-pick" "variant-go" "variant-delta" "Earlier Nova Foxes" "play this one"; do
  echo "page3 '$pat' count: $(grep -o -F "$pat" /tmp/close1670_page3_html | wc -l)"
done
grep -n 'NF-VARIANT-HOST\|NF_VARIANT_HOST\|nfhost' /tmp/close1670_page3_html | head -60
echo "=== game3.js variants carve-out markers ==="
for pat in '#variants' 'closest("#variants")' 'Earlier Nova Foxes' 'F-GAME-113'; do
  echo "game3 '$pat' count: $(grep -o -F "$pat" /tmp/close1670_game3_js | wc -l)"
done
grep -n -F '#variants' /tmp/close1670_game3_js
grep -n -F 'F-GAME-113' /tmp/close1670_game3_js
echo "=== test3.mjs F-GAME-113 pin count (strict) ==="
python3 - <<'PY'
import re
text=open("/tmp/close1670_test3_mjs", errors="replace").read()
names=re.findall(r'check\(\s*"((?:F-GAME-113)[^"]*)', text)
print("check_F-GAME-113_colon_count:", len([n for n in names if n.startswith("F-GAME-113:")]))
for n in names: print("PIN:", n[:130])
# block segment: from header line 14179 comment to EOF would include later blocks; instead count checks whose name starts F-GAME-113: anywhere = the block's pins plus re-pins?
# Also list the 3 re-pin checks outside the block that mention F-GAME-113 in their names:
others=re.findall(r'check\(\s*"([^"]*F-GAME-113[^"]*)', text)
print("all_check_names_mentioning_113:", len(others))
for n in others:
    if not n.startswith("F-GAME-113:"): print("REPIN:", n[:160])
print("arithmetic: 2319+11+6+9+7+11 =", 2319+11+6+9+7+11)
PY
