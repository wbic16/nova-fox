#!/bin/bash
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
echo "EE=$(( ($(date +%s) - 1795327200)/420 + 1 )) now=$(date -u +%FT%TZ) host=$(hostname)"
echo "--- processes demo73/consumer/stamp ---"
ps aux | grep -i -E 'demo73|consumer|nova-fox|build3|test3|cdp_test' | grep -v grep
echo "proc_count=$(ps aux | grep -i -E 'demo73|consumer' | grep -v grep | wc -l)"
echo "--- ls-remote exo ---"
git -C ~/nf-repo ls-remote origin exo 2>&1
echo "--- nf-repo HEAD/status ---"
git -C ~/nf-repo rev-parse HEAD; git -C ~/nf-repo log --oneline -6
git -C ~/nf-repo status --porcelain | head -20
echo "--- fetch ---"
git -C ~/nf-repo fetch origin exo 2>&1; echo fetch_exit=$?
git -C ~/nf-repo rev-parse origin/exo; git -C ~/nf-repo log --oneline bb9ee4902dcff0df5c4adbfb0254201eaca6bf75..origin/exo 2>&1 | head
echo "--- demo73 clean? ---"
git -C ~/nf-repo status --porcelain -- builds/demo73 | head -20; echo "demo73_dirty_count=$(git -C ~/nf-repo status --porcelain -- builds/demo73 | wc -l)"
grep -o 'NF_SHIP_EE:[0-9]*' ~/nf-repo/builds/demo73/game3.js | head; grep -o 'NF_SHIP_EE:[0-9]*' ~/nf-repo/builds/demo73/index.html | head
grep -o '<title>[^<]*</title>' ~/nf-repo/builds/demo73/page3.html | head
ls ~/nf-repo/builds/demo73/ | head -40
echo "--- jenkins on-disk ---"
cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>/dev/null; ls /var/lib/jenkins/jobs/nova-fox-e2e/builds 2>/dev/null | sort -n | tail
echo "--- hub-japi ---"
ls -l ~/hub-japi.sh /usr/local/bin/hub-japi.sh 2>/dev/null; find ~ -maxdepth 2 -name 'hub-japi*' 2>/dev/null; cat ~/hub-japi.sh 2>/dev/null | head -60
echo "--- prior jenkins params build51 ---"
grep -a -o 'TREE[^<]*' /var/lib/jenkins/jobs/nova-fox-e2e/builds/51/build.xml 2>/dev/null | head -20
grep -a -A2 -B2 'builds/demo' /var/lib/jenkins/jobs/nova-fox-e2e/builds/51/build.xml 2>/dev/null | head -80
