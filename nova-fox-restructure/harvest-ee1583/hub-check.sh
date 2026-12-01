#!/bin/bash
set +e
cd ~/nf-repo || { echo "NO_NF_REPO"; exit 0; }
echo "===PWD==="; pwd
echo "===BRANCH==="; git rev-parse --abbrev-ref HEAD; git rev-parse HEAD
echo "===FETCH==="; git fetch origin; echo "fetch_exit=$?"
echo "===HEAD==="; git rev-parse HEAD
echo "===ORIGIN_EXO==="; git rev-parse origin/exo
echo "===LSREMOTE==="; git ls-remote origin refs/heads/exo
echo "===LOG1==="; git log -1 --oneline
echo "===DIRTY_TRACKED_COUNT==="; git status --porcelain | grep -v '^??' | wc -l; git status --porcelain | head -50
echo "===REBASE_NEEDED_MD==="; grep -l "REBASE-NEEDED" *.md 2>/dev/null; grep -c "REBASE-NEEDED" *.md 2>/dev/null; grep "REBASE-NEEDED" *.md 2>/dev/null | wc -l
echo "===DEMO_LIST==="; git ls-tree --name-only HEAD builds/ 2>/dev/null | sort -V | tail -20; ls -d builds/demo* 2>/dev/null | sort -V | tail -20
echo "===DEMO114_SHA==="; if [ -f builds/demo114/index.html ]; then sha256sum builds/demo114/index.html; wc -c builds/demo114/index.html; grep -o "NF_SHIP_EE[: ]*[0-9]*" builds/demo114/index.html | head -20; echo "NF_COUNT:"; grep -o "NF_SHIP_EE" builds/demo114/index.html | wc -l; grep -o "NF_SHIP_EE:[0-9]*" builds/demo114/index.html | sort | uniq -c; else echo "no demo114 index"; git ls-tree -r --name-only HEAD | grep demo114 | head; fi
echo "===IDEA_DOOR_DEMO114==="; grep -i -c "idea" builds/demo114/index.html 2>/dev/null; grep -o -i "idea-door\|ideaDoor\|#ideas\|ideaCoord\|1\.1\.1/1\.1\.7" builds/demo114/index.html 2>/dev/null | sort | uniq -c | head -40
echo "===EE_NOW==="; python3 -c "import time; n=int(time.time()); print(n, (n-1795327200)//420+1)"
echo "===JENKINS_BASE_DISCOVER==="; ls -l ~/hub-japi.sh /root/hub-japi.sh 2>/dev/null; find ~ -maxdepth 2 -name "hub-japi.sh" 2>/dev/null; cat ~/hub-japi.sh 2>/dev/null | head -60; sudo cat /root/ldap-credentials.txt 2>/dev/null | sed -E 's/(builders_api_token:).*/\1 REDACTED/' | head; echo "---token len via sudo---"; sudo grep builders_api_token /root/ldap-credentials.txt 2>/dev/null | awk -F: '{gsub(/ /,"",$2); print length($2)}'
