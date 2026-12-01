#!/bin/bash
set +e
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
[ "$(git rev-parse origin/exo)" = "2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2" ] || { echo "EXO MOVED - ABORT"; exit 1; }
rm -rf ~/nf-consumer-ee1661
git worktree add -b consumer-ee1661 ~/nf-consumer-ee1661 origin/exo 2>&1 | tail -1
cd ~/nf-consumer-ee1661 || exit 1
bash ~/nf-telemetry/copy-tree.sh builds/demo154 builds/demo156 2>&1 | tail -2
ls builds/demo156 | head -3; echo "demo156 files=$(find builds/demo156 -type f | wc -l)"
mkdir -p /tmp/c1661/base /tmp/c1661/tel /tmp/c1661/mob
# bases: telemetry base = demo148@50a1987 ; mobile base = demo154@2bbf88d
for f in game3.js page3.html test3.mjs build3.py; do git show 50a198764a5ce7dd7d912435d7532966b8c742ec:builds/demo148/$f > /tmp/c1661/base/$f; done
for f in game3.js page3.html test3.mjs build3.py telemetry.js; do git show origin/ee1652-telemetry:builds/demo153/$f > /tmp/c1661/tel/$f; done
for f in page3.html test3.mjs; do git show 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2:builds/demo154/$f > /tmp/c1661/base/mob-$f; git show origin/ee1656-mobile-presentation:builds/demo155/$f > /tmp/c1661/mob/$f; done
echo "--- telemetry delta sizes vs demo148 base ---"
for f in game3.js page3.html test3.mjs build3.py; do echo "$f: $(diff /tmp/c1661/base/$f /tmp/c1661/tel/$f | wc -l) diff lines"; done
echo "telemetry.js lines: $(wc -l < /tmp/c1661/tel/telemetry.js)"
# resolver: only base-empty append hunks (current block + other block byte-verbatim)
cat > /tmp/c1661/resolve.py <<'PY'
import sys
path=sys.argv[1]
lines=open(path).read().split('\n')
out=[]; i=0; resolved=0
while i < len(lines):
    if lines[i].startswith('<<<<<<<'):
        cur=[]; base=[]; oth=[]; mode='cur'; i+=1
        while i < len(lines) and not lines[i].startswith('>>>>>>>'):
            if lines[i].startswith('|||||||'): mode='base'
            elif lines[i].startswith('======='): mode='oth'
            elif mode=='cur': cur.append(lines[i])
            elif mode=='base': base.append(lines[i])
            else: oth.append(lines[i])
            i+=1
        i+=1
        if base==[] and cur and oth:
            out.extend(cur); out.extend(oth); resolved+=1
        elif base==cur: out.extend(oth); resolved+=1
        elif base==oth: out.extend(cur); resolved+=1
        else:
            print(f"UNRESOLVABLE hunk base={len(base)} cur={len(cur)} oth={len(oth)}"); sys.exit(2)
    else:
        out.append(lines[i]); i+=1
open(path,'w').write('\n'.join(out))
print(f"resolved {resolved} hunk(s) by construction")
PY
merge_feature () { # name, file list with base/other prefixes already staged in $2 dir mapping
  :
}
echo "=== FEATURE 1: TELEMETRY ==="
mkdir -p /tmp/c1661/backup-tel; cp builds/demo156/game3.js builds/demo156/page3.html builds/demo156/test3.mjs builds/demo156/build3.py /tmp/c1661/backup-tel/
TEL_FAIL=0
for f in game3.js page3.html test3.mjs build3.py; do
  cp builds/demo156/$f /tmp/c1661/cur-$f
  git merge-file --diff3 -p /tmp/c1661/cur-$f /tmp/c1661/base/$f /tmp/c1661/tel/$f > /tmp/c1661/merged-$f; rc=$?
  markers=$(grep -c '^<<<<<<<' /tmp/c1661/merged-$f || true)
  echo "tel $f merge rc=$rc markers=$markers"
  if [ "$markers" -gt 0 ]; then
    cp /tmp/c1661/merged-$f /tmp/c1661/res-$f
    python3 /tmp/c1661/resolve.py /tmp/c1661/res-$f || { echo "tel $f UNRESOLVABLE"; TEL_FAIL=1; break; }
    cp /tmp/c1661/res-$f builds/demo156/$f
  elif [ $rc -eq 0 ]; then cp /tmp/c1661/merged-$f builds/demo156/$f
  else echo "tel $f merge error rc=$rc no markers"; TEL_FAIL=1; break; fi
done
if [ $TEL_FAIL -eq 1 ]; then cp /tmp/c1661/backup-tel/* builds/demo156/; echo "TELEMETRY: REBASE-NEEDED (rolled back)"; else cp /tmp/c1661/tel/telemetry.js builds/demo156/telemetry.js; echo "TELEMETRY: LANDED"; fi
echo "=== FEATURE 2: MOBILE F-GAME-119 ==="
mkdir -p /tmp/c1661/backup-mob; cp builds/demo156/page3.html builds/demo156/test3.mjs /tmp/c1661/backup-mob/
MOB_FAIL=0
for f in page3.html test3.mjs; do
  cp builds/demo156/$f /tmp/c1661/cur-mob-$f
  git merge-file --diff3 -p /tmp/c1661/cur-mob-$f /tmp/c1661/base/mob-$f /tmp/c1661/mob/$f > /tmp/c1661/merged-mob-$f; rc=$?
  markers=$(grep -c '^<<<<<<<' /tmp/c1661/merged-mob-$f || true)
  echo "mob $f merge rc=$rc markers=$markers"
  if [ "$markers" -gt 0 ]; then
    cp /tmp/c1661/merged-mob-$f /tmp/c1661/res-mob-$f
    python3 /tmp/c1661/resolve.py /tmp/c1661/res-mob-$f || { echo "mob $f UNRESOLVABLE"; MOB_FAIL=1; break; }
    cp /tmp/c1661/res-mob-$f builds/demo156/$f
  elif [ $rc -eq 0 ]; then cp /tmp/c1661/merged-mob-$f builds/demo156/$f
  else echo "mob $f merge error"; MOB_FAIL=1; break; fi
done
if [ $MOB_FAIL -eq 1 ]; then cp /tmp/c1661/backup-mob/* builds/demo156/; echo "MOBILE: REBASE-NEEDED (rolled back)"; else echo "MOBILE: LANDED"; fi
echo "--- post-land checks ---"
grep -c '<<<<<<<' builds/demo156/game3.js builds/demo156/page3.html builds/demo156/test3.mjs builds/demo156/build3.py || echo "0 markers everywhere"
node --check builds/demo156/game3.js && echo "game3 syntax OK"; node --check builds/demo156/test3.mjs && echo "test3 syntax OK"; node --check builds/demo156/telemetry.js && echo "telemetry syntax OK"
grep -c "NF_TELEM\|telemetry" builds/demo156/game3.js | head -1; ls -la builds/demo156/telemetry.js
diff builds/demo154/game3.js builds/demo156/game3.js | wc -l; echo "^ game3 diff lines vs demo154 (telemetry only expected)"
echo "=== LAND DONE ==="
