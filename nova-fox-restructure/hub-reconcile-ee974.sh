#!/bin/bash
set -u
cd /home/wbic16/nf-repo || { echo "NO_REPO"; exit 99; }
echo "===== 1. GIT STATE ====="
echo "--- branch ---"
git branch --show-current
git rev-parse HEAD
git rev-parse --abbrev-ref HEAD
echo "--- log last 15 ---"
git log --oneline --decorate -15 --date=iso --format='%h %ad %d %s' --date=iso 2>&1 | head -n 40
echo "--- log plain oneline 15 ---"
git log --oneline -15
echo "--- status porcelain ---"
git status --porcelain
echo "--- status porcelain demo20 demo21 ---"
git status --porcelain -- builds/demo20 builds/demo21
echo "--- status short branch ---"
git status -sb | head -n 60

echo ""
echo "===== 2. COMMITS 10c2dc4 e63664f ====="
for c in 10c2dc4 e63664f; do
  echo "--- commit $c ---"
  git log -1 --format='hash:%H%nshort:%h%ndate:%ad%nsubject:%s%nbody:%b' --date=iso "$c" 2>&1
  echo "--- stat $c ---"
  git show --stat --oneline "$c" 2>&1 | head -n 120
  echo "--- name-status $c (first 80) ---"
  git show --name-status --format='' "$c" 2>&1 | head -n 80
  echo ""
done
echo "--- does 10c2dc4 touch demo20? ---"
git show --name-only --format='' 10c2dc4 2>&1 | grep -E 'demo20|demo21' | head -n 40
echo "--- does e63664f touch demo20? ---"
git show --name-only --format='' e63664f 2>&1 | grep -E 'demo20|demo21' | head -n 40

echo ""
echo "===== 3. DEMO20 CURRENT ====="
ls -ld builds/demo20 2>&1
ls -l builds/demo20 2>&1 | head -n 60
echo "--- sha256 index ---"
sha256sum builds/demo20/index.html 2>&1
stat -c '%s %n' builds/demo20/index.html 2>&1
wc -c builds/demo20/index.html 2>&1
echo "--- NF_SHIP_EE in demo20 index ---"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo20/index.html 2>&1 | sort | uniq -c
grep -c 'NF_SHIP_EE' builds/demo20/index.html 2>&1
echo "--- ideas.js presence demo20 ---"
ls -l builds/demo20/ideas.js 2>&1
ls builds/demo20/*.js 2>&1
echo "--- grep idea in demo20 files (counts) ---"
grep -l -i 'idea' builds/demo20/*.js builds/demo20/*.html 2>&1 | head
grep -c -i 'ideaCoord' builds/demo20/game3.js 2>&1
grep -c -i 'ideas' builds/demo20/game3.js 2>&1
echo "--- game3.js coords demo20 ---"
grep -n 'formCoord\|ideaCoord\|1\.1\.1/1\.1\.6\|1\.1\.7\|1\.1\.1/1\.1\.7\|BACKEND\|coord' builds/demo20/game3.js 2>&1 | head -n 80
echo "--- grep coords all demo20 js ---"
grep -rn '1\.1\.1/1\.1\.6\|1\.1\.7\|1\.1\.1/1\.1\.7' builds/demo20/ --include='*.js' --include='*.html' 2>&1 | head -n 80

echo ""
echo "===== 4. DEMO21 CURRENT ====="
ls -ld builds/demo21 2>&1
ls -l builds/demo21 2>&1 | head -n 60
echo "--- sha256 index demo21 ---"
sha256sum builds/demo21/index.html 2>&1
stat -c '%s %n' builds/demo21/index.html 2>&1
echo "--- NF_SHIP_EE demo21 ---"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo21/index.html 2>&1 | sort | uniq -c
echo "--- ideas.js demo21 ---"
ls -l builds/demo21/ideas.js 2>&1
ls builds/demo21/*.js 2>&1
echo "--- game3.js coords demo21 ---"
grep -n 'formCoord\|ideaCoord\|1\.1\.1/1\.1\.6\|1\.1\.7\|1\.1\.1/1\.1\.7\|BACKEND\|coord' builds/demo21/game3.js 2>&1 | head -n 80
grep -rn '1\.1\.1/1\.1\.6\|1\.1\.7\|1\.1\.1/1\.1\.7' builds/demo21/ --include='*.js' --include='*.html' 2>&1 | head -n 80
echo "--- git status demo21 ---"
git status --porcelain -- builds/demo21
echo "--- diff stat HEAD demo21 ---"
git diff --stat HEAD -- builds/demo21 2>&1 | head -n 40
echo "--- diff stat demo21 cdp_test3 ---"
git diff --stat HEAD -- builds/demo21/cdp_test3.mjs 2>&1
git diff --numstat HEAD -- builds/demo21 2>&1 | head -n 40
echo "--- ls-files demo21 (tracked?) ---"
git ls-files builds/demo21 | head -n 60
echo "--- log for demo21 path ---"
git log --oneline -5 -- builds/demo21 2>&1
echo "--- log for demo20 path ---"
git log --oneline -5 -- builds/demo20 2>&1

echo ""
echo "===== 5. SCROLL REGISTRY ====="
echo "--- find registry-like files ---"
find . -path ./builds -prune -o -type f \( -iname '*registry*' -o -iname '*scroll*' -o -iname '*SCROLLS*' \) -print 2>&1 | head -n 60
ls -la . 2>&1 | head -n 60
echo "--- grep 1.1.7 excluding builds index.html ---"
grep -rn '1\.1\.7' . --exclude-dir=.git --exclude='index.html' 2>&1 | head -n 120
echo "--- grep registry excluding builds ---"
grep -rni 'registry' . --exclude-dir=.git --exclude='index.html' 2>&1 | head -n 120
echo "--- grep 1.1.1/1.1.6 excluding builds index ---"
grep -rn '1\.1\.1/1\.1\.6' . --exclude-dir=.git --exclude='index.html' 2>&1 | head -n 120
echo "--- top-level md/txt/phext files ---"
ls -l *.md *.txt *.phext 2>&1 | head -n 60
find . -maxdepth 2 -type f -name '*.md' 2>&1 | head -n 60

echo ""
echo "===== 6. SHIP EE 974 / NEWEST TREE ====="
echo "--- builds dirs ---"
ls -d builds/*/ 2>&1
ls -lt builds/ 2>&1 | head -n 40
echo "--- grep NF_SHIP_EE:974 anywhere ---"
grep -rn 'NF_SHIP_EE:974' builds/ 2>&1 | head -n 40
grep -rn 'NF_SHIP_EE' builds/*/index.html 2>&1 | head -n 60
echo "--- each demo index sha + ship ee ---"
for d in builds/demo*/; do echo "== $d =="; sha256sum "${d}index.html" 2>&1; grep -o 'NF_SHIP_EE:[0-9]*' "${d}index.html" 2>&1 | head -n 3; ls "${d}ideas.js" 2>&1; done
echo "--- ship log search ---"
find . -path ./.git -prune -o -type f \( -iname '*ship*' -o -iname '*log*' \) -print 2>&1 | head -n 40
grep -rn '974' . --exclude-dir=.git --exclude='index.html' 2>&1 | head -n 80

echo ""
echo "===== EXTRA: demo20 at HEAD vs parent ====="
git log --oneline --all -20 2>&1 | head -n 30
echo "--- HEAD commit stat ---"
git show --stat --oneline HEAD 2>&1 | head -n 80
echo "===== DONE ====="
