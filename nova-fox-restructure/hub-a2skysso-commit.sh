#!/bin/bash
set -u
cd ~/nf-a2-skysso || exit 1
echo "=== portal/grav pin counts ==="
python3 - <<'PY'
import re
t=open("builds/demo69/test3.mjs").read()
print('check("A2-GRAV count:', len(re.findall(r'check\("A2-GRAV', t)))
for pat in [r'check\("[^"]*rift[^"]*"', r'check\("[^"]*transit[^"]*"', r'check\("[^"]*pocket[^"]*"', r'check\("[^"]*wormhole[^"]*"']:
    ms=re.findall(pat,t)
    print(pat, len(ms))
    for m in ms: print("   ", m)
PY
echo "=== commit ==="
git add builds/demo69
git status --porcelain
git commit -m "demo69: A2-SKYSSO sky atmosphere/stars/galaxies + load-time login-code/SSO prompt (Play 1 items) — rebased onto stack (a2-monster c166396)"
echo "=== verify ==="
git log --oneline -7
git merge-base --is-ancestor a2-monster a2-skysso; echo "ancestor exit=$?"
git status --porcelain; echo "clean-check done"
git rev-parse a2-skysso-pre-rebase-546f288
git diff --stat a2-monster a2-skysso
git diff --shortstat a2-monster a2-skysso
echo "=== consumer untouched ==="
git -C ~/nf-a2-consumer rev-parse HEAD
git rev-parse a2-consumer
