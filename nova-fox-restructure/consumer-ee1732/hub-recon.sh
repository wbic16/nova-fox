#!/bin/bash
set +e
echo "=== CONSUMER EE1732 RECON F-GAME-119 grid ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=341ed59537f0b131556f312548b47e42ff12cdde"
echo "--- producer worktree ---"
cd ~/nf-f119-grid || exit 1
echo "branch=$(git branch --show-current) head=$(git rev-parse HEAD)"
git status --porcelain
sha256sum builds/demo167/index.html builds/demo167/world.js builds/demo167/game3.js builds/demo167/test3.mjs builds/demo167/lite.html builds/demo167/_built_module3.mjs builds/demo167/build3.py builds/demo167/page3.html builds/demo167/verify-grid-119.mjs
grep -o "NF_SHIP_EE:[0-9]*" builds/demo167/index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" builds/demo167/lite.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" builds/demo167/game3.js | sort | uniq -c
echo "--- demo168 free check ---"
ls -d ~/nf-repo/builds/demo168 ~/nf-*/builds/demo168 2>/dev/null || echo "demo168_absent_worktrees"
git -C ~/nf-repo ls-tree -d --name-only origin/exo builds/ | grep demo168 || echo "demo168_absent_exo"
ls -d ~/nf-consumer-ee1732 2>/dev/null || echo "consumer_wt_absent"
echo "--- jenkins ---"
TOKEN=$(python3 -c "
raw=open('/root/ldap-credentials.txt').read() if __import__('os').access('/root/ldap-credentials.txt',4) else ''
import subprocess,sys
if not raw:
    try: raw=subprocess.run(['sudo','-n','cat','/root/ldap-credentials.txt'],capture_output=True,text=True).stdout
    except Exception: raw=''
for line in raw.splitlines():
    if 'builders_api_token:' in line:
        print(line.split('builders_api_token:',1)[1].strip()); break
")
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print('nextBuildNumber',json.load(sys.stdin).get('nextBuildNumber'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),d.get('result'),d.get('building'))"
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; break; fi; done
echo "--- stress/wiki ---"; ls -l ~/nova-fox-mcp/stress-run.mjs ~/wikibox-repo/nova-fox/wiki-sync.py 2>&1
echo "--- awsbox BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/*/nova-fox.phext ~/fox-phext-launch/site/assets/*/nova-fox.phext.gz ~/fox-phext-launch/site/assets/*/manifest.json ~/fox-phext-launch/site/assets/cover.jpg 2>/dev/null; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo SLOT_VARIANTS:; ls ~/fox-phext-launch/site/variants/ 2>/dev/null; for ee in 1405 1659; do echo "variant $ee files=$(find ~/fox-phext-launch/site/variants/$ee -type f 2>/dev/null | wc -l) index_sha=$(sha256sum ~/fox-phext-launch/site/variants/$ee/index.html 2>/dev/null | cut -d" " -f1) full_sha=$(sha256sum ~/fox-phext-launch/site/variants/$ee/nova-fox-full.html 2>/dev/null | cut -d" " -f1)"; done; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo
echo "=== RECON DONE ==="
