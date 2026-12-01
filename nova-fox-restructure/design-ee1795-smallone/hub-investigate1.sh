#!/bin/bash
set +e
C=e3e9c39227dff607d647d8ead59eddb3ef031f08
cd ~/nf-repo || { echo "NO nf-repo"; exit 1; }
echo "date=$(date -Is)"; NOW=$(date +%s); echo "EE=$(( (NOW - 1795327200) / 420 + 1 )) now_unix=$NOW"
echo "=== priority: exo head ==="
git fetch origin 2>&1 | tail -3
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "expected_is_ancestor:"; git merge-base --is-ancestor $C origin/exo; echo "rc=$?"
echo "rev_list_expected_to_exo=$(git rev-list --count $C..origin/exo)"
git log --oneline -4 origin/exo
echo "=== REBASE-NEEDED top-level *.md ==="
ls *.md
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "total_occurrences=$(grep -o 'REBASE-NEEDED' *.md 2>/dev/null | wc -l)"
echo "=== MR queue top-level *.md ==="
grep -n "MERGE REQUEST" *.md 2>/dev/null | head -n 40 || echo "none"
grep -l "PENDING" *.md 2>/dev/null || echo "no PENDING files"
echo "=== demo178 stamp basics ==="
for f in game3.js world.js test3.mjs; do git show $C:builds/demo178/$f 2>/dev/null | sha256sum | sed "s|-|$f|"; git show $C:builds/demo178/$f 2>/dev/null | wc -l | sed "s|^|$f lines: |"; done
git show $C:builds/demo178/game3.js | grep -n "NF_SHIP_EE" | head -3
mkdir -p /tmp/nf178 && cd /tmp/nf178
for f in game3.js world.js test3.mjs; do git -C ~/nf-repo show $C:builds/demo178/$f > $f; done
ls -la
echo "=== KIND TABLES world.js ==="
grep -n "FIGHT_STAGE_TICKS\s*=\|FIGHT_STAGE_NAMES\s*=\|MONSTER_ACTIONS\s*=\|FIGHT_ACTION_BASE_TICKS\s*=\|MONSTER_ACCEL\s*=" world.js | head
sed -n '490,520p' world.js
echo "--- fight tables block ---"
grep -n "bouncer" world.js | head -n 80
echo "=== monsterMaxHp ==="
grep -n "monsterMaxHp" world.js | head
sed -n '840,880p' world.js
echo "=== counts: kinds in tables ==="
grep -n "surface:\|husk:\|flicker:\|bracehold:\|undercut:\|stratum:\|thicket:\|withe:\|bloom:\|reach:\|pale:\|pillar:\|mesa:\|moss:\|guardian:\|wisp:\|bouncer:" world.js | sed -n '1,120p'
echo "=== SMALL ONE absence ==="
for pat in "smallOne" "small_one" "SmallOne" "piglet" "Piglet" "Small One" "syncSmallOne" "SMALLONE" "SMALL_ONE"; do printf "world_%s=" "$pat"; grep -c "$pat" world.js; printf "game3_%s=" "$pat"; grep -c "$pat" game3.js; printf "test3_%s=" "$pat"; grep -c "$pat" test3.mjs; done
printf "game3_small_i="; grep -c -i "small one" game3.js
printf "world_small_i="; grep -c -i "small one" world.js
printf "test3_check_total="; grep -c "check(" test3.mjs
printf "test3_bouncer_pins="; grep -c 'check("bouncer:' test3.mjs
printf "test3_small_pins="; grep -c 'check("small' test3.mjs
echo "=== END1 ==="
