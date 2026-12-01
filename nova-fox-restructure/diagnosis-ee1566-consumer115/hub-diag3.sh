#!/bin/bash
set +e
echo "=== DIAG3 SLOPE ANATOMY + COUNTS + TREE ==="
cd ~/nf-repo || exit 1
echo "--- cdp slope leg full demo108 L2090-2150 ---"
sed -n '2090,2150p' builds/demo108/cdp_test3.mjs | cat -n
echo "--- nfLegSlope full demo108 ---"
sed -n '12595,12630p' builds/demo108/game3.js
echo "--- nfWalkProbe ---"
grep -n "function nfWalkProbe\|async function nfWalkProbe" builds/demo108/game3.js
N=$(grep -n "nfWalkProbe" builds/demo108/game3.js | head -1 | cut -d: -f1); sed -n "$((N-2)),$((N+60))p" builds/demo108/game3.js
echo "--- hurtPlayer demo108 L6045-6100 ---"
sed -n '6045,6100p' builds/demo108/game3.js
echo "--- fall hurt call L5870-5895 ---"
sed -n '5870,5895p' builds/demo108/game3.js
echo "--- humTick call site context L12000-12020 demo108 ---"
sed -n '12000,12020p' builds/demo108/game3.js
echo "--- footstep seam L5845-5865 demo108 ---"
sed -n '5845,5865p' builds/demo108/game3.js
echo "--- python check-name sets from consoles ---"
python3 - <<'PY'
import re
for n in [107,112,113,114,115]:
    txt=open(f'/tmp/c{n}.txt',encoding='utf-8',errors='replace').read().splitlines()
    names=[]
    ok=fail=0
    for line in txt:
        m=re.search(r'\]\s+(ok|FAIL)\s+(.+)$',line)
        if m:
            status,name=m.group(1),m.group(2).strip()
            # detail separator for slope FAIL line
            name=name.split(' > ')[0].strip()
            names.append(name)
            if status=='ok': ok+=1
            else: fail+=1
    s=set(names)
    print(f"build{n} parsed_checks={len(names)} unique={len(s)} ok={ok} fail={fail}")
    open(f'/tmp/clean{n}.txt','w').write('\n'.join(sorted(s))+'\n')
for a,b in [(114,115),(107,114),(113,115),(112,115)]:
    A=set(open(f'/tmp/clean{a}.txt').read().splitlines()); B=set(open(f'/tmp/clean{b}.txt').read().splitlines())
    print(f"diff {a} vs {b}: only_{a}={sorted(A-B)} only_{b}={sorted(B-A)}")
PY
echo "--- next free tree proper ---"
echo "exo head max:"; git ls-tree --name-only HEAD builds/ | grep -E '^builds/demo[0-9]+$' | sed 's|builds/demo||' | sort -n | tail -5
echo "demo109 on exo head: $(git ls-tree HEAD builds/demo109 | wc -l) demo110: $(git ls-tree HEAD builds/demo110 | wc -l)"
git worktree list --porcelain | grep '^worktree ' | cut -d' ' -f2 | while read wt; do for num in 109 110 111; do if [ -e "$wt/builds/demo$num" ]; then echo "demo$num EXISTS in $wt"; fi; done; done; echo "worktree scan done"
for br in $(git for-each-ref --format='%(refname)' refs/remotes/origin/); do for num in 109 110; do if git ls-tree "$br" "builds/demo$num" | grep -q .; then echo "demo$num on $br"; fi; done; done; echo "branch scan done"
ls ~/nf-ee1555-hum/builds/ 2>/dev/null; ls ~/nf-consumer-ee1563/builds/ 2>/dev/null
echo "=== DIAG3 DONE ==="
